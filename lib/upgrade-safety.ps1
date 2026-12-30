# upgrade-safety.ps1 -- the checks and the safety copies around an upgrade or a rollback.
# Dot-sourced by upgrade.ps1 and rollback.ps1; the shell twin is upgrade-safety.sh.
#
#   Test-UpgradeMinFrom                the oldest version this release can be installed over (the release's own
#                                      images-manifest.json, read from the installer folder that was just refreshed)
#   Get-IrreversibleMigrationsBetween  the one-way database changes between two revisions
#                                      (installer\irreversible-migrations.json, written by
#                                      tools/gen_irreversible_migrations.py)
#   Save-PreUpgradeFiles / Restore-PreUpgradeFiles
#                                      docker-compose.yml, .\infrastructure and the installer folder as they were
#                                      before an upgrade replaced them, and putting them back on a rollback
#   Get-UpgradeBackupHttpStatus / Test-UpgradeBackupRefusalAllowsDump / New-UpgradeDump / Get-UpgradeDumpRestoreHint
#                                      the database copy an upgrade writes itself when the Backup Center does not
#                                      accept the installer's backup request (pattern of rollback.ps1's dump)
#
# Requires Write-Info / Write-Warn / Write-Ok from the calling script; Compare-SemVer from self-update.ps1 (the
# min-from check only); Get-EnvFileValue and New-PreRollbackDump from alembic-rollback.ps1 (the upgrade's own
# database copy only).

$script:PreUpgradeFilesDir = "install-state\pre-upgrade-files"
$script:InstallerBackupNote = ".upgrade_installer_backup"
$script:LastInstallerBackupNote = ".last_upgrade_installer_backup"
$script:UpgradeDumpNote = ".upgrade_dump_file"
$script:LastUpgradeDumpNote = ".last_upgrade_dump_file"

# The manifest as an object, or $null when it is missing or not JSON.
function Read-ReleaseManifest {
    param([string]$Path)

    if (-not $Path -or -not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    try {
        return (Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json)
    } catch {
        return $null
    }
}

# Returns an object with State (ok, refused or unchecked) and Message. "unchecked" is never read as "compatible": the
# caller says so. The answer of the running application is the old release's; this is the new release's own rule.
function Test-UpgradeMinFrom {
    param([string]$ManifestPath, [string]$NewVersion, [string]$RunningVersion)

    $result = [pscustomobject]@{ State = "unchecked"; Message = "" }
    $manifest = Read-ReleaseManifest -Path $ManifestPath
    if ($null -eq $manifest) {
        $result.Message = "this installer folder carries no readable release manifest, so the oldest version that v$NewVersion can be installed over is not known here"
        return $result
    }
    $manifestVersion = [string]$manifest.version
    if ($manifestVersion -ne $NewVersion) {
        $shown = if ($manifestVersion) { $manifestVersion } else { "unknown" }
        $result.Message = "the release manifest in this installer folder is for v$shown, not v$NewVersion, so the oldest version that v$NewVersion can be installed over is not known here"
        return $result
    }
    $minFrom = [string]$manifest.min_upgrade_from
    if ($minFrom -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$') {
        $result.Message = "the release manifest of v$NewVersion names no oldest version to upgrade from"
        return $result
    }
    if ($RunningVersion -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$') {
        $shownRunning = if ($RunningVersion) { $RunningVersion } else { "unknown" }
        $result.Message = "the version running now ($shownRunning) could not be read, so it could not be compared with v$minFrom, the oldest version that v$NewVersion can be installed over"
        return $result
    }
    if ((Compare-SemVer $RunningVersion $minFrom) -lt 0) {
        $result.State = "refused"
        $result.Message = "v$NewVersion can be installed over v$minFrom or newer, and this installation runs v$RunningVersion. Upgrade to v$minFrom (or a later version) first, then to v$NewVersion"
        return $result
    }
    $result.State = "ok"
    $result.Message = "v$RunningVersion is new enough for v$NewVersion (the oldest version it can be installed over is v$minFrom)"
    return $result
}

# The one-way migrations that come after $Low up to and including $High. Known is $false when that cannot be told:
# the file is missing, or a revision is not in it (a database newer than this installer folder knows).
function Get-IrreversibleMigrationsBetween {
    param([string]$Path, [string]$Low, [string]$High)

    $result = [pscustomobject]@{ Known = $false; Revisions = @() }
    if (-not $Low -or -not $High -or -not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $result }
    $data = $null
    try { $data = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json } catch { return $result }
    $order = @($data.revisions | ForEach-Object { [string]$_ })
    $oneWay = @($data.irreversible | ForEach-Object { [string]$_ })
    $lowIndex = [array]::IndexOf($order, $Low)
    $highIndex = [array]::IndexOf($order, $High)
    if ($order.Count -eq 0 -or $lowIndex -lt 0 -or $highIndex -lt 0) { return $result }
    $result.Known = $true
    $found = @()
    for ($i = $lowIndex + 1; $i -le $highIndex; $i++) {
        if ($oneWay -contains $order[$i]) { $found += $order[$i] }
    }
    $result.Revisions = $found
    return $result
}

# "migration 190, migration 639" for a message.
function Format-OneWayList {
    param([string[]]$Revisions)

    return ((@($Revisions) | ForEach-Object { "migration $_" }) -join ", ")
}

# Said before the point of no return.
function Write-OneWayUpgradeNotice {
    param([string[]]$Revisions, [bool]$HasSafetyCopy)

    Write-Warn "This upgrade contains $(@($Revisions).Count) one-way database change(s) ($(Format-OneWayList -Revisions $Revisions)). They rewrite data for good, so a rollback to the previous version cannot bring that data back."
    if ($HasSafetyCopy) {
        Write-Info "The safety copy taken in Step 2 is the way back: restoring it returns the data as it was before the upgrade."
    } else {
        Write-Warn "No safety copy was taken for this upgrade, so these changes cannot be undone at all. Stop now if you want one first (run the upgrade again without -SkipBackup)."
    }
}

# The working way back to the data as it was before the upgrade, in plain words. A recovery point is restored with
# install.ps1 -Recover, which does not need the application to be running; a Backup Center backup is restored through
# the application (rollback.ps1 with its job id), so it needs it running.
function Get-SafetyCopyHint {
    param([string]$Version, [string]$MarkerPoint = "")

    $point = ""
    $backup = ""
    foreach ($name in @(".upgrade_recovery_point_id", ".last_upgrade_recovery_point_id")) {
        if (-not $point -and (Test-Path -LiteralPath $name)) { $point = (Get-Content -LiteralPath $name -Raw).Trim() }
    }
    if (-not $point) { $point = $MarkerPoint }
    foreach ($name in @(".upgrade_backup_id", ".last_upgrade_backup_id")) {
        if (-not $backup -and (Test-Path -LiteralPath $name)) { $backup = (Get-Content -LiteralPath $name -Raw).Trim() }
    }
    $dump = ""
    foreach ($name in @($script:UpgradeDumpNote, $script:LastUpgradeDumpNote)) {
        if (-not $dump -and (Test-Path -LiteralPath $name)) { $dump = ([string](Get-Content -LiteralPath $name -Raw)).Trim() }
    }
    if ($point) {
        $text = "restore the recovery point $point. First make sure it is stored outside this installation (another disk or your bucket), then stop and remove this installation (in its folder: docker compose down -v), unpack the release into a new empty folder with no .env and run there: .\install.ps1 -Recover. It needs only the recovery point location and your recovery key, not the running application; recovery refuses to run while this installation and its data still exist."
        if ($backup) { $text += " The backup $backup can be restored with: .\installer\rollback.ps1 $Version $backup, but only while the application answers." }
        return $text
    }
    if ($backup) {
        return "restore the pre-upgrade backup $backup with: .\installer\rollback.ps1 $Version $backup (this needs the application to answer; if it does not, restore it from the Backup Center once it does)."
    }
    if ($dump) {
        return "restore the database copy taken before the upgrade. $(Get-UpgradeDumpRestoreHint -File $dump)"
    }
    return "no safety copy was recorded for this upgrade; use the most recent recovery point or backup in the Backup Center."
}

# -- The database copy an upgrade takes itself ---------------------------------------------------------------------
#
# The Backup Center does not accept the installer's key on an installation with more than one workspace, and an
# older version may not have the backup route at all. The upgrade then writes a plain database dump into the backup
# folder itself, the way rollback.ps1 does before a rollback, and records its path. A dump that cannot be written
# (a full disk, a database that does not answer) still stops the upgrade before anything is changed.

# The HTTP status of a failed web request (Windows PowerShell 5.1 and PowerShell 7), or 0 when nothing answered.
function Get-UpgradeBackupHttpStatus {
    param($ErrorRecord)

    $exception = $ErrorRecord
    if ($ErrorRecord -is [System.Management.Automation.ErrorRecord]) { $exception = $ErrorRecord.Exception }
    $response = $null
    try { $response = $exception.Response } catch { $response = $null }
    if ($response) {
        try { return [int]$response.StatusCode } catch { }
    }
    $text = [string]$exception
    try { if ($exception.Message) { $text = [string]$exception.Message } } catch { }
    if ($text -match '\((\d{3})\)') { return [int]$Matches[1] }
    return 0
}

# True when the installer's backup request was refused in a way a database copy replaces: the key is not accepted
# (401, 403), the running version has no such route (404, 405), or nothing answered (0). A server error, a timeout
# or a backup job that failed is a real failure.
function Test-UpgradeBackupRefusalAllowsDump {
    param([int]$Status)

    return (@(0, 401, 403, 404, 405) -contains $Status)
}

# The exact steps that put a database copy back, run in the installation folder.
function Get-UpgradeDumpRestoreHint {
    param([string]$File)

    $user = Get-EnvFileValue -Path ".env" -Key "POSTGRES_USER" -Default "erezagent"
    $name = Get-EnvFileValue -Path ".env" -Key "POSTGRES_DB" -Default "erezagent"
    return "To restore it into a clean database (the database is created again, so nothing a later version added stays), in $((Get-Location).Path), run in order: $(Get-DatabaseCopyRestoreText -File $File -DbUser $user -DbName $name)."
}

# Writes the database copy into the backup folder (BACKUP_HOST_PATH of .env, or .\backups) and records its path in
# .upgrade_dump_file. Returns an object: Ok, File (the full path) and Problem (why it could not be written).
function New-UpgradeDump {
    param([string]$FromVersion = "unknown", [string]$ToVersion = "unknown")

    $dir = Get-EnvFileValue -Path ".env" -Key "BACKUP_HOST_PATH" -Default "./backups"
    if (-not [System.IO.Path]::IsPathRooted($dir)) { $dir = Join-Path (Get-Location).Path ($dir -replace '^\.[\\/]', '') }
    $dir = [System.IO.Path]::GetFullPath($dir).TrimEnd('\', '/')
    $user = Get-EnvFileValue -Path ".env" -Key "POSTGRES_USER" -Default "erezagent"
    $name = Get-EnvFileValue -Path ".env" -Key "POSTGRES_DB" -Default "erezagent"
    $stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
    $file = Join-Path $dir "pre-upgrade-v$FromVersion-to-v$ToVersion-$stamp.dump"
    if (New-PreRollbackDump -Destination $file -DbUser $user -DbName $name) {
        Set-Content -LiteralPath $script:UpgradeDumpNote -Value $file -Encoding ASCII
        # Readable by the person who runs the installer, Administrators and SYSTEM only, like .env.
        if (Get-Command Protect-EnvFile -ErrorAction SilentlyContinue) { Protect-EnvFile -Path $file }
        return [pscustomobject]@{ Ok = $true; File = $file; Folder = $dir; Problem = "" }
    }
    $freeMb = -1
    try {
        $root = [System.IO.Path]::GetPathRoot($dir)
        if ($root) { $freeMb = [int64]([System.IO.DriveInfo]::new($root).AvailableFreeSpace / 1MB) }
    } catch { $freeMb = -1 }
    if ($freeMb -ge 0 -and $freeMb -lt 1024) {
        $problem = "the backup folder $dir has only $freeMb MB free. Free some space there (or set BACKUP_HOST_PATH in .env to a folder with more room), then run the upgrade again"
    } else {
        $problem = "the database copy could not be written to $dir. Check that the database is running (docker compose ps db) and that the folder exists, can be written and has free space, then run the upgrade again"
    }
    return [pscustomobject]@{ Ok = $false; File = ""; Folder = $dir; Problem = $problem }
}

# -- The files an upgrade replaces ---------------------------------------------------------------------------------

function Read-InstallerBackupNote {
    param([string]$NotePath)

    if (-not (Test-Path -LiteralPath $NotePath -PathType Leaf)) { return $null }
    $lines = @(Get-Content -LiteralPath $NotePath | Where-Object { $_ -ne "" })
    if ($lines.Count -eq 0) { return $null }
    return [pscustomobject]@{ Folder = ([string]$lines[0]).Trim(); Version = $(if ($lines.Count -gt 1) { ([string]$lines[1]).Trim() } else { "" }) }
}

# Copies docker-compose.yml and .\infrastructure as they are right before the services are stopped. When the installer
# folder was refreshed by this upgrade, docker-compose.yml was already replaced then: the original is in the
# installer.backup-<timestamp> folder the refresh recorded in .upgrade_installer_backup (line 1: the folder, line 2:
# the version that refresh was for; a note left by a different upgrade is ignored). Not fatal.
function Save-PreUpgradeFiles {
    param([string]$FromVersion, [string]$ToVersion)

    $dir = $script:PreUpgradeFilesDir
    $sourceCompose = "docker-compose.yml"
    $composeFrom = "current"
    $note = Read-InstallerBackupNote -NotePath $script:InstallerBackupNote
    if ($note -and $note.Version -eq $ToVersion -and (Test-Path -LiteralPath (Join-Path $note.Folder "docker-compose.yml"))) {
        $sourceCompose = Join-Path $note.Folder "docker-compose.yml"
        $composeFrom = "installer backup"
    }
    try {
        if (Test-Path -LiteralPath $dir) { Remove-Item -LiteralPath $dir -Recurse -Force }
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        Copy-Item -LiteralPath $sourceCompose -Destination (Join-Path $dir "docker-compose.yml") -Force
        if (Test-Path -LiteralPath "infrastructure") {
            Copy-Item -LiteralPath "infrastructure" -Destination (Join-Path $dir "infrastructure") -Recurse -Force
        }
        $savedAt = Get-UpgradeMarkerTimestamp
        $lines = @("from_version=$FromVersion", "saved_at=$savedAt", "compose_from=$composeFrom")
        [System.IO.File]::WriteAllText($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath((Join-Path $dir "manifest")), (($lines -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding($false)))
        Write-Info "Kept docker-compose.yml and the infrastructure files of v$FromVersion in $dir (a rollback puts them back)."
    } catch {
        try { if (Test-Path -LiteralPath $dir) { Remove-Item -LiteralPath $dir -Recurse -Force } } catch { }
        Write-Warn "The current docker-compose.yml and infrastructure files could not be copied to $dir ($($_.Exception.Message)). A rollback will then not put them back; the rest of the upgrade is not affected."
    }
}

# Puts back what Save-PreUpgradeFiles kept (only when it was kept for exactly this version), and the installer folder
# from the installer.backup-<timestamp> of the upgrade (when that backup holds this version). Returns $true when
# something was put back.
function Restore-PreUpgradeFiles {
    param([string]$TargetVersion)

    $dir = $script:PreUpgradeFilesDir
    $restored = $false
    $manifestPath = Join-Path $dir "manifest"
    $from = ""
    if (Test-Path -LiteralPath $manifestPath) {
        foreach ($line in (Get-Content -LiteralPath $manifestPath)) {
            if ($line -match '^from_version=(.*)$') { $from = $Matches[1].Trim() }
        }
    }
    if ($from -and $from -eq $TargetVersion) {
        $savedCompose = Join-Path $dir "docker-compose.yml"
        if (Test-Path -LiteralPath $savedCompose) {
            try {
                $same = ((Get-FileHash -LiteralPath $savedCompose).Hash -eq (Get-FileHash -LiteralPath "docker-compose.yml").Hash)
                if (-not $same) {
                    Copy-Item -LiteralPath $savedCompose -Destination "docker-compose.yml" -Force
                    Write-Info "docker-compose.yml put back as it was for v$TargetVersion."
                    $restored = $true
                }
            } catch {
                Write-Warn "docker-compose.yml could not be put back as it was for v$TargetVersion; the copy is in $dir."
            }
        }
        $savedInfra = Join-Path $dir "infrastructure"
        if (Test-Path -LiteralPath $savedInfra) {
            try {
                New-Item -ItemType Directory -Force -Path "infrastructure" | Out-Null
                Copy-Item -Path (Join-Path $savedInfra "*") -Destination "infrastructure" -Recurse -Force
                Write-Info "The infrastructure files put back as they were for v$TargetVersion."
                $restored = $true
            } catch {
                Write-Warn "The infrastructure files could not be put back as they were for v$TargetVersion; the copy is in $dir."
            }
        }
    }
    foreach ($notePath in @($script:InstallerBackupNote, $script:LastInstallerBackupNote)) {
        $note = Read-InstallerBackupNote -NotePath $notePath
        if (-not $note) { continue }
        $versionFile = Join-Path $note.Folder "installer\VERSION"
        if (-not (Test-Path -LiteralPath $versionFile)) { continue }
        if ((Get-Content -LiteralPath $versionFile -Raw).Trim() -ne $TargetVersion) { continue }
        try {
            foreach ($name in @("installer", "lib")) {
                $from = Join-Path $note.Folder $name
                if (Test-Path -LiteralPath $from) {
                    New-Item -ItemType Directory -Force -Path $name | Out-Null
                    Copy-Item -Path (Join-Path $from "*") -Destination $name -Recurse -Force
                }
            }
            foreach ($name in @("install.sh", "install.ps1")) {
                $from = Join-Path $note.Folder $name
                if (Test-Path -LiteralPath $from) { Copy-Item -LiteralPath $from -Destination $name -Force }
            }
            Write-Info "The installer files put back as they were for v$TargetVersion (from $($note.Folder))."
            Remove-Item -LiteralPath $notePath -Force -ErrorAction SilentlyContinue
            $restored = $true
        } catch {
            Write-Warn "The installer files could not be put back as they were for v$TargetVersion; the copy is in $($note.Folder)."
        }
        break
    }
    return $restored
}
