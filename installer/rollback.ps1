# rollback.ps1 -- ErezAgent Windows Rollback Script
#
# Windows counterpart to installer/rollback.sh. Rolls back to a previous
# version using a backup created by the Backup Center. If a backup job ID is
# provided (saved by upgrade.ps1 in .upgrade_backup_id), restores the database
# and vault from that checkpoint; otherwise only the images are switched back.
#
# A rollback to an older version also reverts the database schema: every table
# and column that newer migrations added, and the data in them, is DELETED.
# Before anything is changed the script prints that plan, asks for confirmation
# (or takes -Yes), and writes a pg_dump of the database into the backups folder.
#
# The images of the target version are downloaded first. When the registry cannot
# be reached (or the disk is too full) and every image of that version is already
# on this host - the previous version is kept by the upgrade cleanup - the rollback
# uses those copies; it stops, changing nothing, only when an image is missing.
#
# Usage (run from the ErezAgent install root -- same folder as .env and
# docker-compose.yml):
#   .\installer\rollback.ps1 <target_version> [backup_job_id] [-Yes] [-DryRun] [-Force] [-AllowUnverified]
#   .\installer\rollback.ps1 <previous-version>
#   .\installer\rollback.ps1 <previous-version> <backup-job-uuid>
#   .\installer\rollback.ps1 <previous-version> -DryRun   # print the plan, change nothing
#   .\installer\rollback.ps1 <previous-version> -Yes      # no prompt (unattended use)
#   .\installer\rollback.ps1 <previous-version> -Force    # skip the free-disk check before a download
#   .\installer\rollback.ps1 <previous-version> -SkipRecoveryPoint   # do not take the safety recovery point first
#   .\installer\rollback.ps1 <previous-version> -ForceDiscardRecoveryState   # allow leaving a release that has recovery data
#
# When protection is set up (Backup Center > Recovery), a safety recovery point of the current data is taken
# before anything changes (docs/100 section 10); if it cannot be taken the rollback stops, changing nothing.
# When the api is not running, no recovery point can be taken: the script says so and asks for a second
# confirmation (typing 'continue'); an unattended run (-Yes) must then also pass -SkipRecoveryPoint.
#
# A rollback below migration 612 (the first release with recovery points) removes the recovery hold, the
# fence and the records of the recovery keys, points and copies. While any of them exists the script refuses,
# unless -ForceDiscardRecoveryState is given, in which case it prints exactly what will be lost first.
#
# A rollback right after an upgrade also puts back docker-compose.yml, .\infrastructure and the installer files
# that upgrade replaced (kept before it changed anything). Some database changes cannot be undone (a migration
# that rewrites data for good): the plan names them, they stay, and the safety copy taken before the upgrade is the
# way back for that data; the final message says so instead of claiming a full restore. Only one upgrade or
# rollback runs at a time (install-state\upgrade.lock).
#
# Exit codes: 0 finished and the schema matches the target version (or was reverted to it); 1 stopped with an
# error; 3 another upgrade or rollback is running; 4 finished, but the database schema could not be read or
# compared, so it is not verified.

param(
    [Parameter(Position = 0)]
    [string]$TargetVersion = "",
    [Parameter(Position = 1)]
    [string]$BackupJobId = "",
    [switch]$Yes,
    [switch]$DryRun,
    [switch]$Force,
    [switch]$AllowUnverified,
    [switch]$SkipRecoveryPoint,
    [switch]$ForceDiscardRecoveryState
)

$ErrorActionPreference = "Stop"

# An option this script does not know (for example the Linux spelling --force) stops it instead of being ignored.
. "$PSScriptRoot\lib\unknown-arguments.ps1"
Assert-NoUnknownArguments -Arguments $args -Bound $PSBoundParameters -ScriptPath $PSCommandPath

# `cd` / Set-Location moves PowerShell's location only. .NET file calls resolve a relative path against the process
# directory, which in an administrator window stays C:\Windows\System32, so it is kept equal to this script's location
# (and set again after every change of location).
function Sync-ProcessDirectory {
    $here = (Get-Location -PSProvider FileSystem).ProviderPath
    if ($here) { [Environment]::CurrentDirectory = $here }
}
Sync-ProcessDirectory

# Printed up front so a stale locally-cached copy of this folder is visible
# immediately. Bumped on every release (part of the version-bump sweep).
$InstallerScriptVersion = "5.1.0"
Write-Host "  Installer script version: v$InstallerScriptVersion" -ForegroundColor DarkGray

function Write-Ok   { param($m) Write-Host "  [OK]  $m" -ForegroundColor Green }
function Write-Warn { param($m) Write-Host "  [!]   $m" -ForegroundColor Yellow }
function Write-Fail { param($m) Write-Host "  [ERR] $m" -ForegroundColor Red }
function Write-Info { param($m) Write-Host "  [->]  $m" -ForegroundColor Cyan }
# The product name the messages show: brand.env beside the installer, or the release folder (lib\brand.ps1).
if (Test-Path -LiteralPath "$PSScriptRoot\lib\brand.ps1" -PathType Leaf) { . "$PSScriptRoot\lib\brand.ps1" }
else { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }

. "$PSScriptRoot\lib\harden-env.ps1"
. "$PSScriptRoot\lib\ensure-env-keys.ps1"
. "$PSScriptRoot\lib\data-volume-ownership.ps1"
. "$PSScriptRoot\lib\migrate-volumes.ps1"
. "$PSScriptRoot\lib\vault-mount.ps1"
. "$PSScriptRoot\lib\alembic-rollback.ps1"
. "$PSScriptRoot\lib\verify-image-signatures.ps1"
. "$PSScriptRoot\lib\disk-preflight.ps1"
. "$PSScriptRoot\lib\prune-images.ps1"
. "$PSScriptRoot\lib\install-state.ps1"
. "$PSScriptRoot\lib\pre-change-point.ps1"
. "$PSScriptRoot\lib\docker-prereq.ps1"
. "$PSScriptRoot\lib\upgrade-marker.ps1"
. "$PSScriptRoot\lib\upgrade-safety.ps1"
. "$PSScriptRoot\lib\compose-project.ps1"
. "$PSScriptRoot\lib\wsl-handover.ps1"

# ErezAgent inside its own WSL distribution (%ProgramData%\ErezAgent\install-location.json says so): the rollback is
# rollback.sh inside it, in this window, with the options of this script passed on (lib\wsl-handover.ps1). Without that
# record this is a Docker Desktop installation and the script below runs as it always did.
$WslHandoverExit = Invoke-WslHandover -Script "rollback" -BoundParameters $PSBoundParameters -ExtraArguments $args -ReleaseRoot (Split-Path -Parent $PSScriptRoot)
if ($null -ne $WslHandoverExit) { exit $WslHandoverExit }

if ([string]::IsNullOrWhiteSpace($TargetVersion)) {
    Write-Host "Usage: .\installer\rollback.ps1 <version> [backup_job_id] [-Yes] [-DryRun] [-Force] [-AllowUnverified] [-SkipRecoveryPoint] [-ForceDiscardRecoveryState]"
    exit 1
}
# The version is written into .env and used as an image tag, so only a plain
# MAJOR.MINOR.PATCH value is accepted.
if ($TargetVersion -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$') {
    Write-Fail "Invalid version '$TargetVersion': expected MAJOR.MINOR.PATCH (for example 4.0.0)."
    exit 1
}

if (-not (Test-Path ".env") -or -not (Test-Path "docker-compose.yml")) {
    Write-Fail "No .env / docker-compose.yml in the current directory."
    Write-Fail "Run this from your $($script:BrandName) install folder, e.g.:"
    Write-Fail "  cd C:\ErezAgent; .\installer\rollback.ps1 $TargetVersion"
    exit 1
}

# Docker itself must answer before anything is read or changed.
if (-not (Test-DockerReady)) {
    Write-Fail $script:DockerPreflightMessage
    Write-Fail "Nothing was changed."
    exit 1
}
# The Docker project name this installation already uses (lib\compose-project.ps1).
if (-not (Invoke-ComposeProjectPin -Mode existing -Interactive (-not $Yes -and (Test-InteractiveSession)))) {
    exit 1
}

# One upgrade or rollback at a time (install-state\upgrade.lock). An upgrade that hands over to this script runs in
# the same process and keeps its lock. The rest of the script runs inside a try block whose finally releases it.
if (-not (Enter-UpgradeLock -ScriptName "rollback.ps1")) {
    exit 3
}
try {

# An upgrade that was interrupted: this rollback is how it is undone.
$leftoverMarker = Read-UpgradeMarker
if ($leftoverMarker -and -not $leftoverMarker.Invalid) {
    $markerFrom = if ($leftoverMarker.from_version) { $leftoverMarker.from_version } else { "unknown" }
    Write-Info "An earlier upgrade from v$markerFrom to v$($leftoverMarker.to_version) did not finish (it stopped while $(Get-UpgradeMarkerStepText -Step $leftoverMarker.step)). This rollback undoes it."
    if ($leftoverMarker.from_version -and $leftoverMarker.from_version -ne $TargetVersion) {
        Write-Warn "That upgrade started from v$($leftoverMarker.from_version), and this rollback goes to v$TargetVersion."
    }
    if ($leftoverMarker.recovery_point_id) {
        Write-Info "The safety recovery point taken before that upgrade: $($leftoverMarker.recovery_point_id) (Backup Center > Recovery)."
    }
}

$ApiKeyLine = Get-Content ".env" | Where-Object { $_ -match "^EREZAGENT_API_KEY=" } | Select-Object -First 1
$ApiKey = if ($ApiKeyLine) { ($ApiKeyLine -replace "^EREZAGENT_API_KEY=", "").Trim() } else { "" }
# The API port the operator configured in .env (default 8000).
$ApiPortLine = Get-Content ".env" | Where-Object { $_ -match "^API_PORT=" } | Select-Object -First 1
$ApiPort = if ($ApiPortLine) { ($ApiPortLine -replace "^API_PORT=", "").Trim().Trim('"') } else { "8000" }
if ($ApiPort -notmatch '^[0-9]+$') { $ApiPort = "8000" }
$ApiUrl = "http://localhost:$ApiPort"
# The version running now: the running api image, then .env, then the VERSION file
# (which can lag behind what runs). Read before anything changes.
$CurrentVersion = ""
try { $CurrentVersion = [string](Get-RunningInstallVersion -EnvFile ".env" -VersionFile "VERSION") } catch { $CurrentVersion = "" }
if (-not $CurrentVersion) { $CurrentVersion = "unknown" }

Write-Warn "Rolling back: v$CurrentVersion -> v$TargetVersion"
$BackupDir = Get-EnvFileValue -Path ".env" -Key "BACKUP_HOST_PATH" -Default "./backups"
$PgUser = Get-EnvFileValue -Path ".env" -Key "POSTGRES_USER" -Default "erezagent"
$PgDb = Get-EnvFileValue -Path ".env" -Key "POSTGRES_DB" -Default "erezagent"

# Plan first, changes later. Reading the target version's migration head needs
# its API image, so that one image is pulled; nothing else is touched. When the
# download fails but the image is already on this host, that copy is used.
Write-Info "Reading the database revisions..."
$RevisionNow = Get-AlembicCurrentRevision
$TargetHead = ""
if (-not (Test-DiskPreflight -Version $TargetVersion -WithAndroid $false -Force ([bool]$Force) -Only @("api"))) {
    Write-Fail $script:DiskFailMessage
    exit 1
}
$previousVersionEnv = $env:EREZAGENT_VERSION
$env:EREZAGENT_VERSION = $TargetVersion
$ErrorActionPreference = "Continue"
docker compose pull api
$apiPullExit = $LASTEXITCODE
$ErrorActionPreference = "Stop"
$env:EREZAGENT_VERSION = $previousVersionEnv
# True = the target API image is available here (downloaded or already local).
$ApiPulled = ($apiPullExit -eq 0)
if (-not $ApiPulled -and (Invoke-DiskDocker @("image", "inspect", "$($script:DiskRegistry)/erezagent-api:$TargetVersion")).Ok) {
    Write-Warn "Could not download the v$TargetVersion API image -- using the copy already on this host."
    $ApiPulled = $true
}
if ($ApiPulled) {
    $TargetHead = Get-AlembicTargetHead -Version $TargetVersion
} else {
    Write-Warn "Could not pull the v$TargetVersion API image -- the database schema will be left unchanged."
}

$Downgrade = $ApiPulled -and $RevisionNow -and $TargetHead -and ($RevisionNow -ne $TargetHead)
$RollbackOneWay = @()
$SchemaUnverified = $false
# The schema counts as verified only when both revisions were read and are equal, or when the downgrade below ran
# successfully. Anything else (the database could not be read, or the target API image is not available to read its
# migration head) leaves it unverified, and the final message and the exit code say so.
if (-not $Downgrade -and -not ($RevisionNow -and $TargetHead -and ($RevisionNow -eq $TargetHead))) {
    $SchemaUnverified = $true
}
$TouchesDb = $Downgrade -or (-not [string]::IsNullOrWhiteSpace($BackupJobId))

Write-Host ""
Write-Host "  Rollback plan"
Write-Host "    Version:   v$CurrentVersion -> v$TargetVersion"
if ($Downgrade) {
    Write-Host "    Schema:    revision $RevisionNow -> $TargetHead (migrations are reverted)"
} elseif ($RevisionNow -and $RevisionNow -eq $TargetHead) {
    Write-Host "    Schema:    already at revision $TargetHead -- left unchanged"
} else {
    Write-Host "    Schema:    revision could not be compared -- left unchanged (the end of the run reports that it was not verified)"
}
if (-not [string]::IsNullOrWhiteSpace($BackupJobId)) {
    Write-Host "    Restore:   database + vault from backup job $BackupJobId"
} else {
    Write-Host "    Restore:   none (no backup job ID given)"
    if ((Test-Path ".upgrade_backup_id") -and ((Get-Content ".upgrade_backup_id" -Raw).Trim())) {
        $recordedBackupId = (Get-Content ".upgrade_backup_id" -Raw).Trim()
        Write-Host "    Note:      the pre-upgrade backup is job $recordedBackupId; to restore it too, run: .\rollback.ps1 $TargetVersion $recordedBackupId"
    } elseif ((Test-Path ".last_upgrade_backup_id") -and ((Get-Content ".last_upgrade_backup_id" -Raw).Trim())) {
        $recordedBackupId = (Get-Content ".last_upgrade_backup_id" -Raw).Trim()
        Write-Host "    Note:      the backup taken before the last upgrade is job $recordedBackupId; to restore it too, run: .\rollback.ps1 $TargetVersion $recordedBackupId"
    }
    if ((Test-Path ".last_upgrade_recovery_point_id") -and ((Get-Content ".last_upgrade_recovery_point_id" -Raw).Trim())) {
        Write-Host "    Note:      the recovery point taken before the last upgrade is $((Get-Content '.last_upgrade_recovery_point_id' -Raw).Trim()) (Backup Center)"
    }
}
if ($TouchesDb) {
    Write-Host "    Backup:    a database dump is written to $BackupDir before anything is changed"
} else {
    Write-Host "    Backup:    not needed (the database is not changed)"
}
Write-Host "    Images:    switched to v$TargetVersion, services restarted"
if ($Downgrade) {
    Write-Host ""
    Write-Host "  These database migrations are reverted. Every table and column they added, and ALL" -ForegroundColor Red
    Write-Host "  the data in them, is DELETED:" -ForegroundColor Red
    $reverted = @(Get-AlembicRevertedMigrations -TargetHead $TargetHead -CurrentRevision $RevisionNow)
    if ($reverted.Count -gt 0) {
        $reverted | Select-Object -First 40 | ForEach-Object { Write-Host "      $_" }
        if ($reverted.Count -gt 40) { Write-Host "      ... and $($reverted.Count - 40) more" }
    } else {
        Write-Host "      (the list of migrations could not be read)"
    }
    if ([version]$TargetVersion -lt [version]"4.89.0") {
        Write-Host "  Leaving v4.89.0 deletes, among others, the usage ledger, usage statements, invoices,"
        Write-Host "  payments, billing events and billing API tokens, and the rendered billing documents."
    }
    $currentIsNew = $false
    try { $currentIsNew = ([version]$CurrentVersion -ge [version]"4.92.1") } catch { $currentIsNew = $true }
    if ($currentIsNew -and [version]$TargetVersion -lt [version]"4.92.1") {
        Write-Host "  Leaving v4.92.1 gives each agent a single policy again: the agent policies saved by"
        Write-Host "  additional workspaces are removed (the oldest one per agent is kept), and the Google"
        Write-Host "  model catalog entries still holding the v4.92.1 values return to the previous ones."
    }
    $currentHasShekels = $false
    try { $currentHasShekels = ([version]$CurrentVersion -ge [version]"4.107.1") } catch { $currentHasShekels = $true }
    if ($currentHasShekels -and [version]$TargetVersion -lt [version]"4.107.1") {
        Write-Host "  Leaving v4.107.1 removes the Israeli VAT setting and the currency fields of plan purchases."
        Write-Host "  Shekel amounts of purchases already made are kept only in those fields (their dollar"
        Write-Host "  equivalents stay on the invoices), so go back only if no shekel purchase was made."
    }
    # Some migrations rewrite data for good (their downgrade does nothing): the schema is reverted around them, the
    # data stays as it is now.
    $oneWay = Get-IrreversibleMigrationsBetween -Path (Join-Path $PSScriptRoot "irreversible-migrations.json") -Low $TargetHead -High $RevisionNow
    if ($oneWay.Known -and @($oneWay.Revisions).Count -gt 0) {
        $RollbackOneWay = @($oneWay.Revisions)
        Write-Host ""
        Write-Host "  Some of these changes are one-way ($(Format-OneWayList -Revisions $RollbackOneWay)): they rewrote data for good, so the" -ForegroundColor Red
        Write-Host "  rollback cannot bring that data back. The schema is reverted around them and they stay." -ForegroundColor Red
        Write-Host "  To get that data back, $(Get-SafetyCopyHint -Version $TargetVersion)"
    } elseif (-not $oneWay.Known) {
        Write-Host "  It is not known whether any of these changes are one-way. $(Get-SafetyCopyHint -Version $TargetVersion)"
    }
}

# Leaving the release that introduced recovery points deletes the recovery tables. A hold or a fence that is
# still set would silently disappear (external effects resume), so this is refused unless the owner insists.
if ($Downgrade -and (Test-RollbackCrossesRecoveryMigration -TargetHead $TargetHead -CurrentRevision $RevisionNow -RevertedLines @($reverted))) {
    $recoverySummary = Get-RecoveryStateSummary -DbUser $PgUser -DbName $PgDb
    $recoveryLoss = @(Get-RecoveryLossLines -Summary $recoverySummary)
    if ($null -eq $recoverySummary -or $recoveryLoss.Count -gt 0) {
        Write-Host ""
        Write-Host "  This rollback goes below migration 612, which holds the recovery state of this installation." -ForegroundColor Red
        if ($null -eq $recoverySummary) {
            Write-Host "  The recovery state could not be read, so it cannot be shown to be empty. Leaving it would discard:"
            Write-Host "      the recovery hold or fence, if one is set, and the records of recovery keys, points and copies"
        } else {
            Write-Host "  Leaving it discards:"
            $recoveryLoss | ForEach-Object { Write-Host "      $_" }
        }
        if ($ForceDiscardRecoveryState) {
            Write-Warn "-ForceDiscardRecoveryState given: the recovery state above is discarded by this rollback."
        } else {
            Write-Fail "Rollback refused, nothing was changed. Release the recovery hold and finish the review in the Backup Center first, or roll back only to a version that includes migration 612 (v4.106.0 or later), or run this again with -ForceDiscardRecoveryState to accept the loss."
            exit 1
        }
    }
}
Write-Host ""

if ($DryRun) {
    Write-Ok "Dry run: nothing was changed (only the v$TargetVersion API image was pulled to read its migration head)."
    exit 0
}

Write-Host "This will replace the database and vault with the backup when a backup job ID is given," -ForegroundColor Red
Write-Host "revert the schema as listed above, and switch the running version." -ForegroundColor Red
if ($Yes) {
    Write-Info "-Yes given: continuing without the confirmation prompt."
} else {
    $confirm = Read-Host "  Type 'confirm' to proceed"
    if ($confirm -ne "confirm") {
        Write-Fail "Rollback cancelled -- nothing was changed."
        exit 1
    }
}

# The safety recovery point comes first: if it cannot be taken, nothing has been changed yet.
if ($SkipRecoveryPoint) {
    Write-Warn "The safety recovery point was skipped (-SkipRecoveryPoint). Only the database dump below protects the data."
} else {
    $preChange = Invoke-PreChangePoint -Reason rollback
    if (-not $preChange.Ok) {
        Write-Fail "The recovery point before the rollback could not be taken: $($preChange.Message) Nothing was changed. Check Backup Center > Recovery, or run the rollback again with -SkipRecoveryPoint."
        exit 1
    }
    switch ($preChange.Status) {
        "taken" {
            $shownPoint = if ($preChange.PointId) { $preChange.PointId } else { "recorded in the Backup Center" }
            Write-Ok "Recovery point taken before the rollback: $shownPoint"
        }
        "not_set_up" { Write-Warn "Protection against losing this computer is not set up yet (Backup Center > Recovery), so only the database dump below protects the data." }
        "unavailable" { Write-Warn "The version running now predates recovery points, so only the database dump below protects the data." }
        "api_down" {
            # The api is the only thing that can seal a recovery point. A crash-looping api is the usual reason
            # for a rollback, so this must not pass silently.
            Write-Warn "The api is not running, so NO recovery point of the current data could be taken before this rollback. Only the database dump below protects the data."
            if ($Yes) {
                Write-Fail "Unattended rollback (-Yes) with the api down: start the api first (docker compose up -d api), or add -SkipRecoveryPoint to accept that no recovery point is taken. Nothing was changed."
                exit 1
            }
            $continueNoPoint = Read-Host "  Type 'continue' to roll back without a recovery point"
            if ($continueNoPoint -ne "continue") {
                Write-Fail "Rollback cancelled -- nothing was changed."
                exit 1
            }
        }
    }
}

$AppServices = @("api", "worker", "connector_service", "security_service", "frontend")
$script:RestoreHint = ""

# Order of the changes, so that any failure before the schema downgrade leaves
# the running v$CurrentVersion installation up and untouched:
#   1. pull the target images and verify them (nothing stopped yet)
#   2. stop the application services (db and redis stay up)
#   3. write the pre-rollback database dump
#   4. restore from a backup job and/or revert the schema
#   5. switch the version and start the target services
# A restore from a backup job goes through the running API, so with a job ID the
# dump is written first, the restore runs, and only then are the services stopped.

function Stop-AppServices {
    Write-Info "Stopping the application services (the database and Redis keep running)..."
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    docker compose stop @AppServices
    # Removed too, so the one-off alembic container below never meets a stopped
    # container still holding the fixed service name (see upgrade.ps1 Step 4).
    docker compose rm -f @AppServices
    $ErrorActionPreference = $previous
}

function Invoke-PreRollbackDump {
    $stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
    $script:DumpFile = Join-Path $BackupDir "pre-rollback-v$CurrentVersion-to-v$TargetVersion-$stamp.dump"
    Write-Info "Backing up the database before any change..."
    if (New-PreRollbackDump -Destination $script:DumpFile -DbUser $PgUser -DbName $PgDb) {
        $script:RestoreHint = "in $((Get-Location).Path), into a clean database, run in order: $(Get-DatabaseCopyRestoreText -File $script:DumpFile -DbUser $PgUser -DbName $PgDb)"
        Write-Ok "Backup written: $($script:DumpFile)"
        Write-Host "  To restore it later: $($script:RestoreHint)"
        return $true
    }
    return $false
}

# Starts the services of the version being left (.env still names it and its
# images are still local) and ends the script with an error.
function Stop-KeepingCurrentVersion {
    param([string]$Reason)

    Write-Warn "Starting the v$CurrentVersion services again..."
    $ErrorActionPreference = "Continue"
    docker compose up -d @AppServices
    if ($LASTEXITCODE -ne 0) { Write-Warn "Could not start the v$CurrentVersion services -- run: docker compose up -d" }
    $ErrorActionPreference = "Stop"
    $message = "$Reason The rollback was stopped before any image or version was changed and the v$CurrentVersion services were started again."
    if ($script:RestoreHint) {
        $message += " If they do not start, or the data looks wrong, restore the backup taken before the rollback: $($script:RestoreHint)"
    }
    Write-Fail $message
    exit 1
}

$BackupFailedMessage = "Could not back up the database -- nothing was changed. Check that the database container is running and the backups folder ($BackupDir) is writable, then run the rollback again."

# From here on the installation is changed: an interrupted upgrade's record says a rollback is under way.
Set-UpgradeMarkerStep -Step "rolling_back"

# 1. Pull and verify the target images while the current version keeps running.
# EREZAGENT_VERSION in the environment overrides .env, which still names the
# running version until the schema has been reverted.
if (-not (Test-DiskPreflight -Version $TargetVersion -WithAndroid $false -Force ([bool]$Force))) {
    Write-Fail $script:DiskFailMessage
    exit 1
}
Write-Info "Pulling the v$TargetVersion images (the running services are not touched)..."
$previousVersionEnv = $env:EREZAGENT_VERSION
$env:EREZAGENT_VERSION = $TargetVersion
$ErrorActionPreference = "Continue"
docker compose pull
$pullExit = $LASTEXITCODE
$ErrorActionPreference = "Stop"
$env:EREZAGENT_VERSION = $previousVersionEnv
if ($pullExit -ne 0) {
    $missingImages = @(Get-MissingComposeImages -Version $TargetVersion | ForEach-Object { "erezagent-$($_.Name):$TargetVersion" })
    if ($missingImages.Count -gt 0) {
        Write-Fail "Could not pull the v$TargetVersion images (docker compose pull exit code $pullExit) and these are not on this host: $($missingImages -join ', '). Nothing was changed. Check the internet connection and the registry (and the free disk space), then run the rollback again."
        exit 1
    }
    Write-Warn "Could not download the v$TargetVersion images (the registry cannot be reached or the disk is full) -- using the copies already on this host."
}
# Warn only, as in the upgrade script's own emergency rollback: an older release
# may predate image signing.
if (-not (Test-ImageSignatures -Version $TargetVersion)) {
    Write-Warn "The images of the rollback could not be verified -- continuing: a rollback returns to a version this machine already ran (see lib/verify-image-signatures.ps1)."
}
Remove-ServicesNewerThanRelease -Version $TargetVersion

# 2-4. Back up, then restore and/or revert the schema.
if ($TouchesDb) {
    if (-not [string]::IsNullOrWhiteSpace($BackupJobId)) {
        if (-not (Invoke-PreRollbackDump)) {
            Write-Fail $BackupFailedMessage
            exit 1
        }
    } else {
        Stop-AppServices
        if (-not (Invoke-PreRollbackDump)) {
            Stop-KeepingCurrentVersion -Reason $BackupFailedMessage
        }
    }
}

# Restore from backup if a job ID is known
if (-not [string]::IsNullOrWhiteSpace($BackupJobId)) {
    Write-Info "Restoring from backup job $BackupJobId..."
    # The script's own confirmation above already warned that the restore replaces the
    # database, so the API's confirmation step (force) is answered here. A backup with
    # no stored checksum is restored only with -AllowUnverified.
    $restoreBody = @{ dry_run = $false; force = $true }
    if ($AllowUnverified) { $restoreBody.allow_unverified = $true }
    $restore = $null
    try {
        $restore = Invoke-RestMethod -Uri "$ApiUrl/api/backups/$BackupJobId/restore" -Method Post `
            -Headers @{ "Authorization" = "Bearer $ApiKey" } -ContentType "application/json" `
            -Body ($restoreBody | ConvertTo-Json -Compress) -TimeoutSec 600
    } catch {
        $restoreStatus = 0
        if ($_.Exception.Response) { $restoreStatus = [int]$_.Exception.Response.StatusCode }
        if ($restoreStatus -eq 401 -or $restoreStatus -eq 403) {
            Write-Fail "Restore refused (HTTP $restoreStatus): the install API key is not accepted for restores once the installation has more than one workspace. Restore the backup from the Backup Center, then run this rollback without a backup job ID."
            exit 1
        }
        $restoreDetail = $_.Exception.Message
        if ($_.ErrorDetails -and $_.ErrorDetails.Message) {
            try {
                $parsed = $_.ErrorDetails.Message | ConvertFrom-Json
                if ($parsed.detail) { $restoreDetail = [string]$parsed.detail }
            } catch {}
        }
        $restoreHint = ""
        if ($restoreDetail -like "*no stored checksum*") { $restoreHint = " To restore it anyway, run the rollback again with -AllowUnverified." }
        Write-Fail "Restore failed: $restoreDetail$restoreHint"
        exit 1
    }
    if ($restore -and $restore.error) {
        $unverifiedHint = ""
        if ($restore.checksum_verified -eq $false -or "$($restore.error)" -like "*no stored checksum*") { $unverifiedHint = " To restore it anyway, run the rollback again with -AllowUnverified." }
        Write-Fail "Restore failed: $($restore.error)$unverifiedHint"
        exit 1
    }
    if (-not $restore -or $restore.restored -ne $true) {
        Write-Fail "Restore failed: the API did not report a completed restore."
        exit 1
    }
    Write-Ok "Database + vault restored."
    Stop-AppServices
} else {
    Write-Warn "No backup job ID provided. DB/vault restoration skipped -- only the images and the schema are rolled back."
    Write-Warn "To restore data, run: .\installer\rollback.ps1 $TargetVersion <backup_job_id>"
}

# The images of the version being left (still configured in .env) are the only
# ones that contain the migrations to revert, so the schema is aligned first.
# Without this the older API cannot start: it does not know the newer revision.
# The downgrade only runs when the database revision differs from the target's
# (the guard re-reads it, because a backup restore above may have changed it).
# When it fails the script stops here: the version in .env and the images are
# still the current ones, so the current services are started again.
if ($TouchesDb -and $ApiPulled) {
    Write-Info "Aligning the database schema with v$TargetVersion..."
    if (Invoke-GuardedAlembicDowngrade -RecordedRevision $TargetHead) {
        # Re-read after any restore and now known to match the target version.
        $SchemaUnverified = $false
    } else {
        if ($script:AlembicDowngradeResult -eq "unverified") {
            # The schema could not be read, so it could not be verified or reverted. The services are not stopped for
            # that: the version is switched as asked, and the final message says what is not known.
            $SchemaUnverified = $true
        } else {
            Stop-KeepingCurrentVersion -Reason "The database schema could not be reverted to revision $TargetHead."
        }
    }
}

Write-Info "Switching to image version $TargetVersion..."
Set-EnvValue -Path ".env" -Key "EREZAGENT_VERSION" -Value $TargetVersion
Protect-EnvFile -Path ".env"

$ErrorActionPreference = "Continue"
docker compose stop @AppServices
$ErrorActionPreference = "Stop"
# docker-compose.yml, .\infrastructure and the installer files the upgrade replaced go back as well (only when they
# were kept for exactly this version); the vault mount follows the version being restored.
[void](Restore-PreUpgradeFiles -TargetVersion $TargetVersion)
Set-VaultMountForRelease -ComposeFile "docker-compose.yml" -Release $TargetVersion
Write-Info "Checking for legacy data volumes..."
Copy-LegacyDataVolumes
Repair-DataVolumeOwnership -ComposeFile "docker-compose.yml"
Write-InstallStateMirror -InstallerDir $PSScriptRoot -Version $TargetVersion
$ErrorActionPreference = "Continue"
docker compose up -d
$upExit = $LASTEXITCODE
$ErrorActionPreference = "Stop"
if ($upExit -ne 0) {
    Write-Fail "docker compose up failed with exit code $upExit"
    exit 1
}

# A cold-started API takes about two minutes (see docker-compose.yml's api
# healthcheck), so wait up to 5 minutes like the upgrade script does.
Write-Info "Waiting for API health (up to 5 minutes)..."
$healthy = $false
for ($i = 1; $i -le 60; $i++) {
    try {
        $r = Invoke-WebRequest -Uri "$ApiUrl/api/health" -UseBasicParsing -TimeoutSec 5
        if ($r.StatusCode -eq 200) { $healthy = $true; break }
    } catch {}
    Start-Sleep -Seconds 5
}
if ($healthy) {
    Write-Ok "API healthy."
} else {
    Write-Fail "API did not become healthy in 5 minutes. Check: docker compose logs api"
    exit 1
}

# Exactly the bytes of the release's own VERSION file: the version, no line ending, no byte-order mark.
[System.IO.File]::WriteAllText((Join-Path $PWD "VERSION"), [string]$TargetVersion, (New-Object System.Text.UTF8Encoding($false)))
Write-InstallStateMirror -InstallerDir $PSScriptRoot -Version $TargetVersion
# A completed rollback ends an interrupted upgrade, if there was one.
Remove-UpgradeMarker
if (Test-Path ".upgrade_pre_revision") { Remove-Item ".upgrade_pre_revision" -Force }
Write-Host ""
if ($SchemaUnverified) {
    Write-Host "  =====================================================" -ForegroundColor Yellow
    Write-Host "    Rollback to v$TargetVersion finished, but the database schema could NOT be verified or reverted." -ForegroundColor Yellow
    Write-Host "    v$TargetVersion was started again, but the database may still hold changes made by v$CurrentVersion." -ForegroundColor Yellow
    Write-Host "    Next step: check that v$TargetVersion works properly. If it does not, go back to the data as it was before the upgrade: $(Get-SafetyCopyHint -Version $TargetVersion)" -ForegroundColor Yellow
    Write-Host "    This run ends with exit code 4 so that a script or scheduled task does not read it as a verified rollback." -ForegroundColor Yellow
    Write-Host "  =====================================================" -ForegroundColor Yellow
    exit 4
} elseif ($RollbackOneWay.Count -gt 0) {
    Write-Host "  =====================================================" -ForegroundColor Yellow
    Write-Host "    Rollback to v$TargetVersion finished. v$TargetVersion is running again." -ForegroundColor Yellow
    Write-Host "    The database schema was reverted, except for one-way change(s) that stay ($(Format-OneWayList -Revisions $RollbackOneWay))." -ForegroundColor Yellow
    Write-Host "    The data they rewrote cannot be brought back by a rollback: $(Get-SafetyCopyHint -Version $TargetVersion)" -ForegroundColor Yellow
    Write-Host "  =====================================================" -ForegroundColor Yellow
} else {
    Write-Host "  =====================================================" -ForegroundColor Green
    Write-Host "    Rollback to v$TargetVersion complete." -ForegroundColor Green
    Write-Host "  =====================================================" -ForegroundColor Green
}

# End of the block that holds the upgrade lock (see Enter-UpgradeLock above).
} finally {
    Exit-UpgradeLock
}
