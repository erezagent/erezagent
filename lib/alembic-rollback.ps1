# alembic-rollback.ps1 -- guarded schema rollback for a failed upgrade.
#
# PowerShell counterpart to alembic-rollback.sh. A failed upgrade must only
# revert migrations the upgrade itself applied: the caller records the database
# revision just before `alembic upgrade head` (Get-AlembicCurrentRevision) and,
# on failure, calls Invoke-GuardedAlembicDowngrade with that recorded revision.
# The downgrade runs only when the revision really changed and always targets
# the recorded revision, never "-1". It must run while the NEW images are still
# configured (.env still names the new version), because only they contain the applied
# migration scripts: the version in .env is put back AFTER it.
#
# $script:AlembicRunner (read queries, stderr dropped) and
# $script:AlembicDowngradeRunner (stderr kept) are scriptblocks taking the
# alembic arguments; tests replace them with stubs.
#
# Requires Write-Info / Write-Warn from the calling script.

$script:AlembicRunner = {
    param([string[]]$AlembicArgs)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        docker compose run -T --rm --no-deps api alembic @AlembicArgs 2>$null
    } finally {
        $ErrorActionPreference = $previous
    }
}
# The downgrade keeps stderr: it is where alembic reports why a migration failed.
$script:AlembicDowngradeRunner = {
    param([string[]]$AlembicArgs)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        docker compose run -T --rm --no-deps api alembic @AlembicArgs 2>&1
    } finally {
        $ErrorActionPreference = $previous
    }
}

# Returns the database's current revision id, or "" when it cannot be read.
function Get-AlembicCurrentRevision {
    $previous = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $lines = @(& $script:AlembicRunner @("current"))
        $ErrorActionPreference = $previous
        foreach ($line in $lines) {
            $text = ([string]$line).Trim()
            if ($text -match '^([A-Za-z0-9_]+)( \(head\))?$') { return $Matches[1] }
        }
    } catch {
        $ErrorActionPreference = $previous
    }
    return ""
}

# Returns the single head revision id of the migrations shipped in the images of
# the given version (the revision a rollback to that version must leave the
# database at), or "" when it cannot be read. The images must already be pulled:
# `alembic heads` only reads the migration scripts, not the database.
function Get-AlembicTargetHead {
    param([string]$Version = "")

    if ([string]::IsNullOrWhiteSpace($Version)) { return "" }
    $previous = $ErrorActionPreference
    $previousVersion = $env:EREZAGENT_VERSION
    try {
        $ErrorActionPreference = "Continue"
        $env:EREZAGENT_VERSION = $Version
        $lines = @(& $script:AlembicRunner @("heads"))
        foreach ($line in $lines) {
            $text = ([string]$line).Trim()
            if ($text -match '^([A-Za-z0-9_]+)( \(head\))?$') { return $Matches[1] }
        }
    } catch {
        return ""
    } finally {
        $ErrorActionPreference = $previous
        $env:EREZAGENT_VERSION = $previousVersion
    }
    return ""
}

# Never throws. Sets $script:AlembicDowngradeResult to what is known about the schema afterwards, and
# $script:AlembicDowngradeFrom to the revision the database was at before (when it could be read):
#   unchanged   the schema was already at the recorded revision
#   reverted    the schema was reverted to the recorded revision
#   not_needed  nothing recorded and the caller says the schema cannot have changed (-SchemaMayHaveChanged $false)
#   unverified  the schema could NOT be verified or reverted: no revision was recorded, or the current revision
#               could not be read, so it may still hold what the upgrade applied
#   failed      the downgrade itself failed; the schema may be partly reverted
# Returns $true for unchanged, reverted and not_needed; $false for unverified and failed (after printing alembic's
# own error for a failed one). The caller must stop and point the user at the backup after a failure; a caller
# that must keep going regardless (the upgrade's emergency rollback) reads the result and tells the truth about
# it, never "restored".
$script:AlembicDowngradeResult = ""
$script:AlembicDowngradeFrom = ""
function Invoke-GuardedAlembicDowngrade {
    param([string]$RecordedRevision = "", [bool]$SchemaMayHaveChanged = $true)

    $script:AlembicDowngradeResult = ""
    $script:AlembicDowngradeFrom = ""
    if ([string]::IsNullOrWhiteSpace($RecordedRevision)) {
        if (-not $SchemaMayHaveChanged) {
            $script:AlembicDowngradeResult = "not_needed"
            Write-Info "The database schema was not changed by this upgrade -- nothing to revert."
            return $true
        }
        $script:AlembicDowngradeResult = "unverified"
        Write-Warn "No database revision was recorded before the migrations ran, so the schema could NOT be verified or reverted."
        return $false
    }
    $now = Get-AlembicCurrentRevision
    if ([string]::IsNullOrWhiteSpace($now)) {
        $script:AlembicDowngradeResult = "unverified"
        Write-Warn "Could not read the current database revision, so the schema could NOT be verified or reverted."
        return $false
    }
    $script:AlembicDowngradeFrom = $now
    if ($now -eq $RecordedRevision) {
        $script:AlembicDowngradeResult = "unchanged"
        Write-Info "The database is already at revision $RecordedRevision -- leaving the schema unchanged."
        return $true
    }
    Write-Info "Reverting the database schema from revision $now to $RecordedRevision..."
    $previous = $ErrorActionPreference
    $failed = $false
    $output = @()
    try {
        $ErrorActionPreference = "Continue"
        $global:LASTEXITCODE = 0
        $output = @(& $script:AlembicDowngradeRunner @("downgrade", $RecordedRevision) 2>&1 | ForEach-Object { [string]$_ })
        $exit = $LASTEXITCODE
        if ($null -ne $exit -and $exit -ne 0) { $failed = $true }
    } catch {
        $failed = $true
        $output += [string]$_
    } finally {
        $ErrorActionPreference = $previous
    }
    if ($failed) {
        $script:AlembicDowngradeResult = "failed"
        Write-Warn "Schema downgrade to $RecordedRevision FAILED. alembic reported:"
        $output | Select-Object -Last 25 | ForEach-Object { Write-Host "      $_" }
        return $false
    }
    $script:AlembicDowngradeResult = "reverted"
    return $true
}

# -- Rollback safety (rollback.ps1) --------------------------------------------
#
# A rollback to an older version reverts the schema, which DELETES every table
# and column that newer migrations added together with the data in them. These
# helpers support the plan, the named warning and the automatic backup.

# Scriptblocks that run a command inside the database container / copy a file
# out of it. Tests replace them with stubs.
$script:DbExecRunner = {
    param([string[]]$DbArgs)
    docker compose exec -T db @DbArgs
}
$script:DbCopyRunner = {
    param([string]$ContainerPath, [string]$HostPath)
    docker compose cp "db:$ContainerPath" $HostPath
}

# Returns one line per migration a downgrade from the current revision to the
# target head reverts ("541 -> 542 (head), message"), or nothing when the
# history cannot be read. Run it with the images of the version being left.
function Get-AlembicRevertedMigrations {
    param([string]$TargetHead = "", [string]$CurrentRevision = "")

    if ([string]::IsNullOrWhiteSpace($TargetHead) -or [string]::IsNullOrWhiteSpace($CurrentRevision)) { return @() }
    $previous = $ErrorActionPreference
    $found = @()
    try {
        $ErrorActionPreference = "Continue"
        foreach ($line in @(& $script:AlembicRunner @("history", "-r", "${TargetHead}:${CurrentRevision}"))) {
            $text = ([string]$line).Trim()
            if ($text -match '^[A-Za-z0-9_<>]+ -> [A-Za-z0-9_]+') { $found += $text }
        }
    } catch {
        $found = @()
    } finally {
        $ErrorActionPreference = $previous
    }
    return $found
}

# A plain KEY=value from an env file (surrounding quotes removed).
function Get-EnvFileValue {
    param([string]$Path, [string]$Key, [string]$Default = "")

    if (Test-Path $Path) {
        $line = Get-Content $Path | Where-Object { $_ -match "^$([regex]::Escape($Key))=" } | Select-Object -First 1
        if ($line) {
            $value = (($line -replace "^$([regex]::Escape($Key))=", "").Trim()).Trim('"')
            if ($value) { return $value }
        }
    }
    return $Default
}

# Writes a custom-format pg_dump to $Destination and checks that it is a
# readable archive. The dump is made inside the database container and copied
# out, so no shell redirection can alter the bytes. Results the data engine keeps
# for a few minutes (bi_result_cache) hold rows of the customer's own databases:
# the table is in the dump, its rows are not, as in every Backup Center backup.
# Returns $false -- leaving no partial file -- when the dump cannot be taken, so
# the caller can stop before anything is changed.
function New-PreRollbackDump {
    param([string]$Destination, [string]$DbUser, [string]$DbName)

    if ([string]::IsNullOrWhiteSpace($Destination) -or [string]::IsNullOrWhiteSpace($DbUser) -or [string]::IsNullOrWhiteSpace($DbName)) { return $false }
    $remote = "/tmp/erezagent-pre-rollback.dump"
    $previous = $ErrorActionPreference
    $ok = $false
    try {
        $ErrorActionPreference = "Continue"
        $parent = Split-Path -Parent $Destination
        if ($parent -and -not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
        $global:LASTEXITCODE = 0
        & $script:DbExecRunner @("pg_dump", "-U", $DbUser, "-d", $DbName, "-Fc", "--exclude-table-data=bi_result_cache", "-f", $remote) | Out-Null
        if ($LASTEXITCODE -eq 0) {
            & $script:DbExecRunner @("pg_restore", "-l", $remote) | Out-Null
        }
        if ($LASTEXITCODE -eq 0) {
            & $script:DbCopyRunner $remote $Destination | Out-Null
        }
        if ($LASTEXITCODE -eq 0 -and (Test-Path $Destination) -and ((Get-Item $Destination).Length -gt 0)) { $ok = $true }
        & $script:DbExecRunner @("rm", "-f", $remote) | Out-Null
    } catch {
        $ok = $false
    } finally {
        $ErrorActionPreference = $previous
    }
    if (-not $ok -and (Test-Path $Destination)) { Remove-Item $Destination -Force -ErrorAction SilentlyContinue }
    return $ok
}

# The exact commands, in order, that put a database copy back, run in the installation folder (the twin of
# database_copy_restore_steps in alembic-rollback.sh). The copy goes into a clean database: every service but the
# database is stopped, the database is dropped and created again, and pg_restore brings back every table, the
# pgvector extension, the row-level security policies, the grants and the default privileges. The roles (the
# application's own role included) live outside the database and stay. Restoring over the existing tables would keep
# tables a newer version added, and the next upgrade would meet a table its migration creates.
function Get-DatabaseCopyRestoreSteps {
    param([string]$File, [string]$DbUser = "erezagent", [string]$DbName = "erezagent")

    return @(
        "docker compose stop @(docker compose config --services | Where-Object { `$_ -ne 'db' })",
        "docker compose cp `"$File`" db:/tmp/restore.dump",
        "docker compose exec -T db psql -U $DbUser -d postgres -v ON_ERROR_STOP=1 -c 'DROP DATABASE IF EXISTS $DbName WITH (FORCE)' -c 'CREATE DATABASE $DbName OWNER $DbUser'",
        "docker compose exec -T db pg_restore -U $DbUser -d $DbName --exit-on-error /tmp/restore.dump",
        "docker compose up -d"
    )
}

# The same steps as one sentence for a message.
function Get-DatabaseCopyRestoreText {
    param([string]$File, [string]$DbUser = "erezagent", [string]$DbName = "erezagent")

    return ((Get-DatabaseCopyRestoreSteps -File $File -DbUser $DbUser -DbName $DbName) -join " ; then ")
}

# -- Recovery state guard (rollback.ps1; docs/100 sections 9 and 15.1) ------------
#
# Migration 612 added the business continuity tables. Rolling back below it drops them: a recovered
# installation that is on hold or fenced would lose the hold and the fence (external effects would
# resume), and the recovery key, copy and point records the Backup Center knows about would be forgotten.

# True when the downgrade from the current revision to the target head removes migration 612.
function Test-RollbackCrossesRecoveryMigration {
    param([string]$TargetHead = "", [string]$CurrentRevision = "", [string[]]$RevertedLines = @())

    if ($TargetHead -match '^[0-9]+$' -and $CurrentRevision -match '^[0-9]+$') {
        return ([int]$TargetHead -lt 612 -and [int]$CurrentRevision -ge 612)
    }
    return [bool](@($RevertedLines) | Where-Object { "$_" -match '^611 -> 612' })
}

# Returns the recovery state as an object (State, Points, Copies, Keys), or $null when the database cannot be
# read. Points counts the backup_jobs rows that are recovery points.
function Get-RecoveryStateSummary {
    param([string]$DbUser = "", [string]$DbName = "")

    if ([string]::IsNullOrWhiteSpace($DbUser) -or [string]::IsNullOrWhiteSpace($DbName)) { return $null }
    $sql = "SELECT COALESCE((SELECT state FROM recovery_state WHERE id = 1), 'none') || '|' || (SELECT count(*) FROM backup_jobs WHERE recovery_point_id IS NOT NULL) || '|' || (SELECT count(*) FROM backup_copies) || '|' || (SELECT count(*) FROM recovery_keys)"
    $previous = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $global:LASTEXITCODE = 0
        $lines = @(& $script:DbExecRunner @("psql", "-U", $DbUser, "-d", $DbName, "-tA", "-c", $sql) 2>$null)
        if ($LASTEXITCODE -ne 0) { return $null }
        foreach ($line in $lines) {
            $text = ([string]$line).Trim()
            if ($text -match '^([a-z]+)\|([0-9]+)\|([0-9]+)\|([0-9]+)$') {
                return [pscustomobject]@{ State = $Matches[1]; Points = [int]$Matches[2]; Copies = [int]$Matches[3]; Keys = [int]$Matches[4] }
            }
        }
    } catch {
        return $null
    } finally {
        $ErrorActionPreference = $previous
    }
    return $null
}

# The plain statements of what leaving migration 612 discards (empty when there is nothing to lose).
function Get-RecoveryLossLines {
    param($Summary)

    $lines = @()
    if ($null -eq $Summary) { return $lines }
    if ($Summary.State -ne "none") { $lines += "the recovery hold (state: $($Summary.State)) -- external effects such as e-mail, payments and posts would resume with no review" }
    if ($Summary.Points -gt 0) { $lines += "the record of $($Summary.Points) recovery point(s) -- the copies stay where they were stored, but this installation would no longer list them" }
    if ($Summary.Copies -gt 0) { $lines += "the record of $($Summary.Copies) stored copy(ies) and their verification history" }
    if ($Summary.Keys -gt 0) { $lines += "the recovery key record (fingerprint and key check); the key itself is never stored here" }
    return $lines
}
