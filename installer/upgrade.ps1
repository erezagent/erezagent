# upgrade.ps1 -- ErezAgent Windows Upgrade Script
#
# Windows counterpart to installer/upgrade.sh. Same 8-step flow:
#   0. Validate upgrade path compatibility
#   1. Verify current API health
#   2. Take the safety recovery point (docs/100 section 10): a sealed, restorable copy of the data
#      before anything changes. Installations that have not set up protection yet fall back to the
#      Backup Center's local pre-upgrade backup. If neither can be made, nothing is changed.
#   3. Check free disk space, add missing .env keys and correct the values the API
#      refuses to start with (LICENSE_MODE=dev, DISABLE_AUTH=true, weak signing
#      secrets), then pull new images; say whether the upgrade holds a one-way database change
#   4. Stop application services (DB + Redis stay up) -- the point of no return:
#      keep docker-compose.yml and .\infrastructure, rewrite EREZAGENT_VERSION in .env, harden .env permissions;
#      the default database, Redis and Grafana passwords are rotated after the services stop
#   5. Run Alembic migrations
#   6. Bring the .\infrastructure configuration files in step with this release
#      (a copy of an earlier release is replaced, kept in
#      infrastructure.backup-<timestamp>\ first; a file you changed is kept and
#      this release's copy is written next to it as <file>.new),
#      start services (with legacy-volume migration safety net)
#   7. Wait for API health
#   8. Run platform diagnostics, then remove the images of older versions
#      (the current and the previous version are kept)
# A failure BEFORE step 4 (a failed or unaffordable image download, a failed
# signature check) stops the upgrade without touching the running system.
# A failure from step 4 on rolls back to the previous version automatically: the database schema is
# reverted first (it needs the new images), then docker-compose.yml, .\infrastructure and the installer
# files are put back and the previous images are started. A one-way database change stays; the rollback
# says which, and the safety copy is the way back for that data.
#
# Only one upgrade or rollback runs at a time (install-state\upgrade.lock). A closed window is handled as well as
# PowerShell allows (see lib\upgrade-marker.ps1): a small handler removes the marker of an upgrade that had not
# changed anything yet and the lock; Windows gives it only a few seconds, and a window killed from Task Manager or a
# power cut leave the marker and the lock for the next run to find.
#
# Usage (run from the ErezAgent install root -- same folder as .env and
# docker-compose.yml):
#   .\installer\upgrade.ps1 <target_version> [-Force] [-NoPrune] [-WithAndroid] [-SkipBackup] [-SkipSelfUpdate]
#                            [-SkipCompatibilityCheck] [-ContinueUpgrade | -RollbackUpgrade] [-NonInteractive]
#   (e.g. the value in installer\VERSION)
#
# This script keeps itself current: when it is older than <target_version> it first
# downloads that release of ErezAgent-Deploy, refreshes the installer folder and
# docker-compose.yml (the replaced files are kept in installer.backup-<timestamp>\)
# and continues with the new script. It also asks the running API which version is
# really installed instead of trusting the VERSION file, and checks after the upgrade
# that every core service runs the new version.
#
#   -Force         continue although the free-disk check says there is not enough room
#   -NoPrune       keep the images of older versions (no cleanup after the upgrade)
#   -WithAndroid   download the Android build image now (about 4 GB download, 11 GB disk);
#                  an install that already has it keeps it up to date without this switch
#   -SkipBackup    upgrade without the pre-upgrade backup (by default a running installation
#                  whose backup cannot be created is not upgraded)
#   -SkipSelfUpdate  do not refresh the installer folder from the release first (offline
#                  installs: set EREZAGENT_DEPLOY_ARCHIVE to a downloaded release zip instead)
#   -SkipCompatibilityCheck  continue although the upgrade path could not be checked (by default the upgrade
#                  stops when the running ErezAgent cannot answer the check)
#   -ContinueUpgrade an earlier upgrade was interrupted: continue it
#   -RollbackUpgrade an earlier upgrade was interrupted: roll back to the version before it
#   -NonInteractive  never ask a question (an interrupted upgrade then needs -ContinueUpgrade or -RollbackUpgrade)
#
# Safety: the upgrade stops, changing nothing, when Docker is not running, when the upgrade path cannot be
# checked although this installation holds data (-SkipCompatibilityCheck continues), when the application does
# not answer although this installation holds data, so no safety copy can be taken (-SkipBackup continues), and
# when a download still fails after three attempts. install-state\upgrade-in-progress.json records the step
# (lib\upgrade-marker.ps1); Ctrl-C prints what to do next, and a closed window, a restart or a power cut are found
# by the next run of upgrade.ps1, install.ps1, rollback.ps1 or start.ps1, which explains the state and offers to
# continue the upgrade or roll it back (exit code 3 when nothing was chosen). The computer is kept from sleeping
# while the upgrade runs (the request ends with this window).

param(
    # Real gap found live: PowerShell's own built-in [Parameter(Mandatory)]
    # prompt for a missing NewVersion has zero context -- an operator who
    # runs this with no argument sees a bare "Supply values for the
    # following parameters: NewVersion:" with no idea what they're
    # currently running, and (per the real report this fixes) reasonably
    # types back the version they already have, tripping the downgrade
    # guard below with an alarming-looking abort for what should be a
    # harmless no-op. Made optional here so the script body can print the
    # real currently-installed version first and prompt with real context
    # instead (see the block right after $PrevVersion is read).
    [Parameter(Position = 0)]
    [string]$NewVersion = "",
    [switch]$Force,
    [switch]$NoPrune,
    [switch]$WithAndroid,
    [switch]$SkipBackup,
    [switch]$SkipSelfUpdate,
    [switch]$SkipCompatibilityCheck,
    [switch]$ContinueUpgrade,
    [switch]$RollbackUpgrade,
    [switch]$NonInteractive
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

# Real gap found live: a customer's locally-cached installer folder can go
# stale (never refreshed before running an upgrade) while docker-compose.yml
# itself still pulls correctly for every declared service -- so the upgrade
# "succeeds" while silently missing whatever was added to THIS SCRIPT's own
# text since the customer's copy was taken (e.g. the cleanup of old images
# at the end). This has no way to detect that on its own, but
# printing it up front makes a stale copy visible immediately instead of
# only showing up as a missing feature days later. Bump on every release
# that touches this file -- part of the standard version-bump sweep.
$InstallerScriptVersion = "5.1.0"
Write-Host "  Installer script version: v$InstallerScriptVersion" -ForegroundColor DarkGray

function Write-Ok   { param($m) Write-Host "  [OK]  $m" -ForegroundColor Green }
function Write-Warn { param($m) Write-Host "  [!]   $m" -ForegroundColor Yellow }
function Write-Fail { param($m) Write-Host "  [ERR] $m" -ForegroundColor Red }
function Write-Info { param($m) Write-Host "  [->]  $m" -ForegroundColor Cyan }
# The product name the messages show: brand.env beside the installer, or the release folder (lib\brand.ps1).
if (Test-Path -LiteralPath "$PSScriptRoot\lib\brand.ps1" -PathType Leaf) { . "$PSScriptRoot\lib\brand.ps1" }
else { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }

# The HTTP status an Invoke-RestMethod failure carries, or 0 when the API did not answer at all.
function Get-HttpStatus { param($ErrorRecord)
    if ($ErrorRecord -and $ErrorRecord.Exception -and $ErrorRecord.Exception.Response) {
        return [int]$ErrorRecord.Exception.Response.StatusCode
    }
    return 0
}

. "$PSScriptRoot\lib\harden-env.ps1"
. "$PSScriptRoot\lib\ensure-env-keys.ps1"
. "$PSScriptRoot\lib\known-env-keys.ps1"
. "$PSScriptRoot\lib\data-volume-ownership.ps1"
. "$PSScriptRoot\lib\migrate-volumes.ps1"
. "$PSScriptRoot\lib\vault-mount.ps1"
. "$PSScriptRoot\lib\verify-image-signatures.ps1"
. "$PSScriptRoot\lib\alembic-rollback.ps1"
. "$PSScriptRoot\lib\compose-health.ps1"
. "$PSScriptRoot\lib\disk-preflight.ps1"
. "$PSScriptRoot\lib\android-image.ps1"
. "$PSScriptRoot\lib\prune-images.ps1"
. "$PSScriptRoot\lib\infrastructure-files.ps1"
. "$PSScriptRoot\lib\compose-version.ps1"
. "$PSScriptRoot\lib\self-update.ps1"
. "$PSScriptRoot\lib\install-state.ps1"
. "$PSScriptRoot\lib\pre-change-point.ps1"
. "$PSScriptRoot\lib\docker-prereq.ps1"
. "$PSScriptRoot\lib\host-preflight.ps1"
. "$PSScriptRoot\lib\upgrade-marker.ps1"
. "$PSScriptRoot\lib\upgrade-safety.ps1"
. "$PSScriptRoot\lib\compose-project.ps1"
. "$PSScriptRoot\lib\wsl-handover.ps1"

# ErezAgent inside its own WSL distribution (%ProgramData%\ErezAgent\install-location.json says so): the upgrade is
# upgrade.sh inside it, in this window, with the options of this script passed on (lib\wsl-handover.ps1). Without that
# record this is a Docker Desktop installation and the script below runs as it always did.
$WslHandoverExit = Invoke-WslHandover -Script "upgrade" -BoundParameters $PSBoundParameters -ExtraArguments $args -ReleaseRoot (Split-Path -Parent $PSScriptRoot)
if ($null -ne $WslHandoverExit) { exit $WslHandoverExit }

# Database revision recorded just before Step 5 applies migrations; the
# rollback reverts the schema only back to this revision, and only when the
# upgrade actually changed it.
$PreUpgradeRevision = ""
$PastedLicenseFile = ""
# True from the moment the migrations are started: a failed rollback can then not claim the schema is untouched.
$MigrationStarted = $false
# The EREZAGENT_VERSION line of .env before this upgrade rewrote it (put back when the upgrade stops before any
# service was touched).
$OriginalEnvVersion = ""
# True from the moment .env names the new version until the point of no return: a stop in between puts the old version
# back (Undo-PreChangeEffects), so a later `docker compose up -d` never starts new images on an old database.
$EnvVersionSwitched = $false
# Set when the run finished its work (an upgrade that completed, or "already up to date"): nothing is undone then.
$script:UpgradeSucceeded = $false

# The point of no return: set right before the first service is stopped. Until
# then the running installation is untouched, so a failure only stops the
# upgrade; from then on a failure rolls back to the previous version.
$PointOfNoReturn = $false
$UpgradeStep = "starting"
# Set when the run ended on purpose (success, a stop before any change, or the automatic rollback): the finally
# block below then has nothing to explain. Otherwise the script was interrupted (Ctrl-C).
$script:UpgradeSettled = $false
# The marker of an interrupted upgrade this run continues (lib\upgrade-marker.ps1), or $null; and whether that
# upgrade had already passed its point of no return (then nothing before it is repeated or undone).
$ResumeMarker = $null
$ResumeAfterChange = $false

if (-not (Test-Path ".env") -or -not (Test-Path "docker-compose.yml")) {
    Write-Fail "No .env / docker-compose.yml in the current directory."
    Write-Fail "Run this from your $($script:BrandName) install folder, e.g.:"
    Write-Fail "  cd C:\ErezAgent; .\installer\upgrade.ps1 $NewVersion"
    exit 1
}

# A version given on the command line is checked before anything else runs (it is used in API URLs and as an
# image tag): only a plain MAJOR.MINOR.PATCH value.
if ($NewVersion -and $NewVersion -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$') {
    Write-Fail "Invalid version '$NewVersion': expected MAJOR.MINOR.PATCH (for example 4.0.0)."
    exit 1
}

# Before any step: docker-compose.yml needs Docker Compose 2.17.0 or newer. An older Compose
# cannot read it, which would fail the upgrade after it had started.
if (-not (Test-ComposeVersion)) {
    Write-Fail $script:ComposeVersionFailMessage
    exit 1
}

# Real gap found live on a customer upgrade, in two parts:
#
# 1) install.ps1's "local Windows backup path" option used to write that
#    path's raw backslashes (e.g. "C:\Backups\ErezAgent") into
#    docker-compose.override.yml's `device:` field -- invalid YAML ("\B"/
#    "\E" aren't real escape sequences) that broke every `docker compose`
#    invocation from then on (install AND every later upgrade, since this
#    file sits on disk and auto-loads) with a confusing "service ... refers
#    to undefined volume ..." error.
# 2) Even escaped correctly, that override declared a second, entirely
#    unused "backupdata" named volume via a driver_opts.device bind trick
#    -- nothing anywhere in this codebase ever referenced it (the real
#    backup mount has only ever come from docker-compose.yml's own
#    `${BACKUP_HOST_PATH:-./backups}:/backups`) -- and that trick is a
#    Linux-native pattern Docker Desktop's Windows path-translation layer
#    does not apply to the way it does an ordinary bind mount, a further,
#    separate source of the same class of failure even once escaped.
#
# install.ps1 no longer generates this file at all (fixed at the source),
# but that does nothing for a customer who already has it on disk -- self-
# heal it here before Step 3 runs `docker compose pull`, which would
# otherwise keep failing on every affected install. Only ever removes a
# file matching install.ps1's own known-generated shape (the exact header
# comment it always wrote) -- never touches a customer's own hand-written
# override.yml for something unrelated.
if (Test-Path "docker-compose.override.yml") {
    $overrideContent = Get-Content -Raw "docker-compose.override.yml"
    if ($overrideContent -match [regex]::Escape("# docker-compose.override.yml -- generated by install.ps1") -and
        $overrideContent -match "backupdata") {
        Remove-Item "docker-compose.override.yml" -Force
        Write-Ok 'Removed an obsolete, unused docker-compose.override.yml (backup volume) left over from an earlier install -- it was never actually needed and could break docker compose commands.'
    } elseif ($overrideContent -match '(?m)^(\s*device:\s*")([^"]*\\[^"]*)(")') {
        Write-Warn "Found an invalid backup-volume path in docker-compose.override.yml (Windows backslashes inside a quoted YAML value) -- repairing it in place."
        $fixedContent = [regex]::Replace(
            $overrideContent,
            '(?m)^(\s*device:\s*")([^"]*)(")',
            { param($m) $m.Groups[1].Value + ($m.Groups[2].Value -replace "\\", "/") + $m.Groups[3].Value }
        )
        Set-Content -Path "docker-compose.override.yml" -Value $fixedContent -NoNewline
        Write-Ok "docker-compose.override.yml repaired."
    }
}

# One upgrade or rollback at a time (install-state\upgrade.lock). A script of this same process that takes over
# (the refreshed upgrade.ps1, rollback.ps1) keeps the lock. The rest of the script runs inside a try block whose
# finally releases it, whichever way the script ends.
if (-not (Enter-UpgradeLock -ScriptName "upgrade.ps1")) {
    exit 3
}
[void](Register-UpgradeCloseHandler)
try {

$PrevVersion = if (Test-Path "VERSION") { (Get-Content "VERSION" -Raw).Trim() } else { "unknown" }
# The version a failed upgrade is rolled back to. The VERSION file can lag behind
# what actually runs, so it is replaced below (before anything changes) by the
# running version; this is the fallback when that cannot be read.
$RollbackVersion = $PrevVersion

# An earlier upgrade here that did not finish (Ctrl-C, closed window, restart, power cut): say what state the
# installation may be in and let the person choose (an unattended run needs -ContinueUpgrade or -RollbackUpgrade).
if ($ContinueUpgrade -and $RollbackUpgrade) {
    Write-Fail "Use either -ContinueUpgrade or -RollbackUpgrade, not both."
    exit 1
}
$Interactive = Test-InteractiveSession -NonInteractive ([bool]$NonInteractive)
$markerFlag = if ($ContinueUpgrade) { "continue" } elseif ($RollbackUpgrade) { "rollback" } else { "" }
$interruptedChoice = Resolve-InterruptedUpgrade -Flag $markerFlag -NonInteractive ([bool]$NonInteractive)
switch ($interruptedChoice) {
    "rollback" {
        $leftover = Read-UpgradeMarker
        $rollbackArgs = @{ TargetVersion = $leftover.from_version }
        if (-not $Interactive) {
            $rollbackArgs["Yes"] = $true
            # The api of a half-upgraded installation is usually down, so no new recovery point can be taken; the one
            # the upgrade took (or its backup) is the safety copy, and rollback.ps1 still writes a database dump.
            if ($leftover.recovery_point_id -or ((Test-Path ".upgrade_backup_id") -and (Get-Content ".upgrade_backup_id" -Raw).Trim()) -or ((Test-Path $script:UpgradeDumpNote) -and (Get-Content $script:UpgradeDumpNote -Raw).Trim())) {
                $rollbackArgs["SkipRecoveryPoint"] = $true
            }
        }
        Write-Info "Rolling back to v$($leftover.from_version) with rollback.ps1..."
        & (Join-Path $PSScriptRoot "rollback.ps1") @rollbackArgs
        exit $LASTEXITCODE
    }
    "continue" {
        $ResumeMarker = Read-UpgradeMarker
        if ($NewVersion -and $NewVersion -ne $ResumeMarker.to_version) {
            Write-Warn "You asked for v$NewVersion; the interrupted upgrade to v$($ResumeMarker.to_version) is finished first. Run the upgrade to v$NewVersion again afterwards."
        }
        $NewVersion = $ResumeMarker.to_version
        $ResumeAfterChange = -not (Test-UpgradeMarkerStepBeforeChange -Step $ResumeMarker.step)
        if ($ResumeAfterChange) { Set-UpgradeCloseHandlerPastChange }
        Write-Info "Continuing the interrupted upgrade to v$NewVersion."
    }
    "none" {
        if ($markerFlag -eq "rollback") {
            Write-Fail "-RollbackUpgrade applies only to an interrupted upgrade, and none was found. To roll back, run: .\installer\rollback.ps1 <version>"
            exit 1
        } elseif ($markerFlag -eq "continue") {
            Write-Info "No interrupted upgrade was found; this is a normal upgrade."
        }
    }
    default { exit 3 }
}

if ([string]::IsNullOrWhiteSpace($NewVersion)) {
    Write-Info "Currently installed: v$PrevVersion"
    $NewVersion = Read-Host "  Enter the version to upgrade to (see installer/VERSION for the latest), or press Enter to cancel"
    if ([string]::IsNullOrWhiteSpace($NewVersion)) {
        Write-Info "No version given -- nothing to do."
        exit 0
    }
}

# The version is used in API URLs and as an image tag, so only a plain
# MAJOR.MINOR.PATCH value is accepted (the same rule rollback.ps1 applies).
if ($NewVersion -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$') {
    Write-Fail "Invalid version '$NewVersion': expected MAJOR.MINOR.PATCH (for example 4.0.0)."
    exit 1
}

# A version the vendor withdrew is never installed, whatever route its files came by (lib/self-update.ps1).
$withdrawnProblem = Get-ReleaseWithdrawnProblem -TargetVersion $NewVersion
if ($withdrawnProblem) {
    Write-Fail $withdrawnProblem
    exit 1
}

# An installer folder older than the version being installed is refreshed from that release
# before anything else, then the new script takes over (see lib/self-update.ps1).
if (-not $SkipSelfUpdate) {
    $selfUpdate = ""
    try {
        $selfUpdate = Invoke-InstallerSelfUpdate -ScriptVersion $InstallerScriptVersion -TargetVersion $NewVersion -ScriptDir $PSScriptRoot
    } catch {
        Write-Fail $_.Exception.Message
        exit 1
    }
    if ($selfUpdate -eq "updated") {
        # A hashtable, not an array: only a hashtable splat passes switches by name.
        $rerun = @{ NewVersion = $NewVersion; SkipSelfUpdate = $true }
        if ($Force) { $rerun["Force"] = $true }
        if ($SkipCompatibilityCheck) { $rerun["SkipCompatibilityCheck"] = $true }
        if ($NonInteractive) { $rerun["NonInteractive"] = $true }
        if ($ResumeMarker) { $rerun["ContinueUpgrade"] = $true }
        if ($NoPrune) { $rerun["NoPrune"] = $true }
        if ($WithAndroid) { $rerun["WithAndroid"] = $true }
        if ($SkipBackup) { $rerun["SkipBackup"] = $true }
        Write-Info "Continuing with the refreshed upgrade script..."
        & (Join-Path $PSScriptRoot "upgrade.ps1") @rerun
        exit $LASTEXITCODE
    }
}

# Docker itself must answer: otherwise every later step fails for a reason that is not this one. Checked after the
# refresh above (as upgrade.sh does), so an older script hands over to the new one before it runs any docker command.
if (-not (Test-DockerReady)) {
    Write-Fail $script:DockerPreflightMessage
    Write-Fail "Nothing was changed."
    exit 1
}

# The Docker project name this installation already uses is recorded in .env and used for every docker compose
# call (lib\compose-project.ps1): a renamed or moved folder never starts on new, empty volumes.
if (-not (Invoke-ComposeProjectPin -Mode existing -Interactive $Interactive)) {
    exit 1
}

$ApiKeyLine = Get-Content ".env" | Where-Object { $_ -match "^EREZAGENT_API_KEY=" } | Select-Object -First 1
$ApiKey = if ($ApiKeyLine) { ($ApiKeyLine -replace "^EREZAGENT_API_KEY=", "").Trim() } else { "" }
# The API port the operator configured in .env (default 8000).
$ApiPortLine = Get-Content ".env" | Where-Object { $_ -match "^API_PORT=" } | Select-Object -First 1
$ApiPort = if ($ApiPortLine) { ($ApiPortLine -replace "^API_PORT=", "").Trim().Trim('"') } else { "8000" }
if ($ApiPort -notmatch '^[0-9]+$') { $ApiPort = "8000" }
$ApiUrl = "http://localhost:$ApiPort"

# The VERSION file only records what the last upgrade wrote; the running API says what is
# installed. An upgrade that reported success while the old images kept running (an .env
# without EREZAGENT_VERSION in an earlier script) leaves the file ahead of the services.
$ApiReported = Get-ApiReportedVersion -ApiUrl $ApiUrl
if ($ResumeMarker) { $ApiReported = "" }
if ($ApiReported -and $ApiReported -ne $PrevVersion) {
    Write-Warn "The VERSION file says v$PrevVersion, but the running API reports v$ApiReported. Using the version that is actually running."
    $PrevVersion = $ApiReported
}

# A stop before the point of no return (a refusal, a failed check, Ctrl-C) leaves the running version as it was: .env
# names it again when this run had switched it to the new version, and the installer files and docker-compose.yml that a
# refresh of this run replaced are put back (so the folder never holds the new release's files while the old version
# runs). A closed window is handled by the close handler (libPgrade-marker.ps1). Nothing is done once services were
# touched, when continuing an upgrade that had touched them, or when the run finished.
function Undo-PreChangeEffects {
    if ($PointOfNoReturn -or $ResumeAfterChange -or $script:UpgradeSucceeded) { return }
    if ($EnvVersionSwitched) {
        $script:EnvVersionSwitched = $false
        if ($OriginalEnvVersion) {
            try {
                Set-EnvValue -Path ".env" -Key "EREZAGENT_VERSION" -Value $OriginalEnvVersion
                Write-Info "EREZAGENT_VERSION in .env is v$OriginalEnvVersion again, the version that is running."
            } catch {
                Write-Warn "EREZAGENT_VERSION in .env could not be set back to v$OriginalEnvVersion. Set it by hand before running docker compose up."
            }
        }
    }
    try { Undo-InstallerSelfUpdate -TargetVersion $NewVersion } catch { }
}

function Invoke-Rollback {
    Set-UpgradeMarkerStep -Step "rolling_back"
    # $RollbackVersion is "unknown" when neither the running containers, .env nor the
    # VERSION file named a plain x.y.z (Step 0 tolerates that). .env already names the
    # new version here (it is rewritten at the point of no return), so "leaving it
    # alone" would restart the NEW version and report it as a rollback, and the
    # literal "unknown" cannot be written (it would make the compose file pull an
    # image tagged ":unknown"). Nothing is restored automatically; the manual steps
    # are printed instead.
    if (-not $RollbackVersion -or $RollbackVersion -eq "unknown") {
        Set-UpgradeMarkerStep -Step "rollback_failed"
        Write-Fail "Upgrade failed, and the version that was running before it is not known, so it was not rolled back automatically. Nothing was restarted and the schema was not reverted; EREZAGENT_VERSION in .env now names v$NewVersion."
        Write-Fail "To go back: set EREZAGENT_VERSION in .env to the version you were running, then run: .\rollback.ps1 <that version>"
        Write-Fail "To try v$NewVersion again: read the error above and 'docker compose logs api', then run: docker compose up -d"
        $script:UpgradeSettled = $true
        return
    }
    Write-Warn "Upgrade failed -- rolling back to v$RollbackVersion..."
    # The new api and worker may still be running (a failure after Step 6): stop them before the schema is reverted, so
    # nothing writes to the database while its tables change (rollback.ps1 does the same).
    $stopPrevious = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        docker compose stop api worker connector_service security_service frontend
        $rollbackStop = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $stopPrevious
    }
    if ($rollbackStop -ne 0) { Write-Warn "Could not stop every application service before the database is reverted." }
    # Revert only what this upgrade applied, and do it first: .env still names the new version here, and the new
    # images are the only ones that contain the migration scripts being reverted. The version is put back only
    # afterwards.
    # A failed downgrade is reported (with alembic's own error) but must not stop this emergency path from
    # putting the previous images back; the result is said plainly at the end.
    [void](Invoke-GuardedAlembicDowngrade -RecordedRevision $PreUpgradeRevision -SchemaMayHaveChanged $MigrationStarted)
    $schemaResult = $script:AlembicDowngradeResult
    $oneWayKept = @()
    if ($schemaResult -eq "reverted" -or $schemaResult -eq "failed") {
        $between = Get-IrreversibleMigrationsBetween -Path (Join-Path $PSScriptRoot "irreversible-migrations.json") -Low $PreUpgradeRevision -High $script:AlembicDowngradeFrom
        if ($between.Known) { $oneWayKept = @($between.Revisions) }
    }
    $markerPoint = if ($RecoveryPointId) { $RecoveryPointId } else { "" }
    $schemaUnsure = ($schemaResult -eq "failed" -or $schemaResult -eq "unverified")
    $schemaWord = if ($schemaResult -eq "failed") { "reverted" } else { "verified or reverted" }
    if ($schemaUnsure) {
        Write-Warn "The database schema could not be $schemaWord`: it may still hold changes made by v$NewVersion. $(Get-SafetyCopyHint -Version $RollbackVersion -MarkerPoint $markerPoint)"
    }
    Set-EnvValue -Path ".env" -Key "EREZAGENT_VERSION" -Value $RollbackVersion
    # docker-compose.yml, .\infrastructure and the installer files this upgrade replaced go back as well, and the
    # vault mount follows the version being restored.
    [void](Restore-PreUpgradeFiles -TargetVersion $RollbackVersion)
    Set-VaultMountForRelease -ComposeFile "docker-compose.yml" -Release $RollbackVersion
    Protect-EnvFile -Path ".env"
    $ErrorActionPreference = "Continue"
    docker compose pull
    # A03-04: verify, but only warn (never block) here -- this is the
    # emergency rollback path; the priority is getting back to a known-good
    # state, not adding a new way for the rollback itself to fail. The main
    # upgrade path above and install.ps1 both hard-block on a real
    # verification failure.
    if (-not (Test-ImageSignatures -Version $RollbackVersion)) {
        Write-Warn "The images of the rollback could not be verified -- continuing the rollback anyway: it returns to a version this machine already ran (see lib/verify-image-signatures.ps1)."
    }
    Remove-ServicesNewerThanRelease -Version $RollbackVersion
    # Same fixed-container_name conflict this function's own caller was fixed
    # for above: whatever state the failed upgrade left api/worker/etc. in
    # (stopped, half-started, or running the new version), remove them first
    # so both the recreate below and the migration `run` after it always
    # start from a clean slate under the exact fixed container names.
    docker compose rm -f api worker connector_service security_service frontend
    docker compose up -d --force-recreate api worker connector_service security_service frontend
    $rollbackUp1 = $LASTEXITCODE
    docker compose up -d
    $rollbackUp2 = $LASTEXITCODE
    docker compose restart
    $rollbackUp3 = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    $script:UpgradeSettled = $true
    if ($rollbackUp1 -eq 0 -and $rollbackUp2 -eq 0 -and $rollbackUp3 -eq 0) {
        Remove-UpgradeMarker
        if (Test-Path ".upgrade_pre_revision") { Remove-Item ".upgrade_pre_revision" -Force }
        if ($schemaUnsure) {
            Write-Fail "Rollback finished: v$RollbackVersion was started again, but its database schema could NOT be $schemaWord. Check logs: docker compose logs api"
            Write-Fail "If v$RollbackVersion does not work properly, go back to the data as it was before the upgrade: $(Get-SafetyCopyHint -Version $RollbackVersion -MarkerPoint $markerPoint)"
        } elseif ($oneWayKept.Count -gt 0) {
            Write-Fail "Rollback finished: v$RollbackVersion is running again and the database schema was reverted, except for one-way change(s) that stay ($(Format-OneWayList -Revisions $oneWayKept)). The data they rewrote cannot be brought back by a rollback."
            Write-Fail (Get-SafetyCopyHint -Version $RollbackVersion -MarkerPoint $markerPoint)
        } else {
            Write-Fail "Rollback complete. System restored to v$RollbackVersion. Check logs: docker compose logs api"
        }
    } else {
        Set-UpgradeMarkerStep -Step "rollback_failed"
        Write-Fail "Rollback could not start every service. Run: docker compose up -d   and check: docker compose logs api"
        Write-Fail "If v$RollbackVersion still does not start, go back to the data as it was before the upgrade: $(Get-SafetyCopyHint -Version $RollbackVersion -MarkerPoint $markerPoint)"
        Write-Fail "Running this upgrade command again explains the state and offers to continue or roll back."
    }
}

try {
    Write-Info "Upgrading $($script:BrandName): v$PrevVersion -> v$NewVersion"
    Write-Warn "Keep this window open and the computer switched on until the upgrade says it has finished (usually 5 to 15 minutes). Closing the window or restarting in the middle leaves $($script:BrandName) stopped until the upgrade is run again."
    if (Enable-UpgradeStayAwake) { Write-Info "Sleep is paused while the upgrade runs." }
    Write-Host ""

    # The versions this installation is running right now (.env and the running
    # services), read before anything changes: the VERSION file can lag behind,
    # and the cleanup at the end must keep the real rollback target.
    $RunningVersions = @()
    try { $RunningVersions = @(Get-RunningImageVersions -EnvFile ".env") } catch { $RunningVersions = @() }
    # The rollback target: the running version (containers, then .env, then the VERSION file).
    $RunningNow = ""
    try { $RunningNow = [string](Get-RunningInstallVersion -EnvFile ".env" -VersionFile "VERSION") } catch { $RunningNow = "" }
    if ($ApiReported) { $RunningNow = $ApiReported }
    if ($RunningNow) { $RollbackVersion = $RunningNow }
    # Continuing an interrupted upgrade: .env (and perhaps the API) already name the new version; the version to go
    # back to is the one the marker recorded.
    if ($ResumeMarker -and $ResumeMarker.from_version -match '^[0-9]+\.[0-9]+\.[0-9]+$') {
        $RollbackVersion = $ResumeMarker.from_version
        $PrevVersion = $ResumeMarker.from_version
    }

    # Does this installation hold data? (A fresh install that never started has no database volume.)
    $InstallHasData = Test-ComposeProjectHasData -Project $env:COMPOSE_PROJECT_NAME

    # Step 0: Version compatibility validation
    $UpgradeStep = "validating the upgrade path"
    Write-Info "Step 0/8 -- Validating upgrade path compatibility..."
    # The release's own rule for the oldest version it can be installed over (the running application answers from its
    # own, older release below, so it cannot enforce this one). An answer that cannot be read is said, never taken
    # as yes.
    if (-not $ResumeAfterChange) {
        $minFrom = Test-UpgradeMinFrom -ManifestPath (Join-Path $PSScriptRoot "images-manifest.json") -NewVersion $NewVersion -RunningVersion $PrevVersion
        switch ($minFrom.State) {
            "refused" {
                Write-Fail "Upgrade path v$PrevVersion -> v$NewVersion is not supported: $($minFrom.Message)."
                Write-Fail "Aborting -- no changes made."
                $script:UpgradeSettled = $true
                exit 1
            }
            "unchecked" { Write-Warn "The oldest version this release can be installed over was not checked: $($minFrom.Message)." }
            default { Write-Info "$($minFrom.Message)." }
        }
    }
    # It fails closed: an answer that cannot be read is not taken as "compatible".
    $compat = $null
    $compatSkipped = ""
    $compatStatus = 0
    try {
        $compat = Invoke-RestMethod -Uri "$ApiUrl/api/platform/upgrade/validate?from_version=$PrevVersion&to_version=$NewVersion" `
            -Headers @{ "Authorization" = "Bearer $ApiKey" } -TimeoutSec 30
    } catch {
        $compatStatus = Get-HttpStatus $_
        $compat = $null
    }
    if (-not $compat) {
        if ($compatStatus -eq 401 -or $compatStatus -eq 403) {
            # Once a second workspace exists the install key is refused outside the health and system endpoints.
            $compatSkipped = "the install key is not accepted for this check (HTTP $compatStatus): this installation has more than one workspace"
        } elseif ($ResumeAfterChange) {
            $compatSkipped = "it was checked when the interrupted upgrade started, and the application is not answering now"
        } elseif ($SkipCompatibilityCheck) {
            $compatSkipped = "-SkipCompatibilityCheck was given"
        } elseif (-not $InstallHasData) {
            $compatSkipped = "this installation has no data yet (it never started)"
        } else {
            $shownStatus = if ($compatStatus -gt 0) { "HTTP $compatStatus" } else { "no answer" }
            Write-Fail "The upgrade path v$PrevVersion -> v$NewVersion could not be checked: the application at $ApiUrl did not give a readable answer ($shownStatus). Nothing was changed."
            Write-Fail "Start $($script:BrandName) (docker compose up -d), wait until it answers, and run the upgrade again. To upgrade without this check, add -SkipCompatibilityCheck."
            $script:UpgradeSettled = $true
            exit 1
        }
        Write-Warn "The upgrade path was not checked: $compatSkipped."
    } else {
        # The API says "already up to date" when its own version equals the target. The
        # services must run that version too: an image tagged latest, or another version, means
        # the upgrade was never completed.
        $imagesAtTarget = Test-ServiceImagesAtVersion -Version $NewVersion
        if ($compat.already_up_to_date -eq $true -and $imagesAtTarget -eq $false) {
            Write-Warn "The API reports v$NewVersion, but a core service does not run the v$NewVersion image. Completing the upgrade so that every service does."
        } elseif ($compat.already_up_to_date -eq $true) {
            # Real bug fixed: this used to fall into the same alarming
            # [ERR]/abort path as a genuine rejected downgrade. It's a
            # harmless no-op, not a failure -- exit cleanly.
            Write-Ok "You are already running v$NewVersion -- nothing to upgrade."
            if ($ResumeMarker) {
                # The interrupted upgrade had in fact completed: record it and remove what it left behind.
                [System.IO.File]::WriteAllText((Join-Path $PWD "VERSION"), [string]$NewVersion, (New-Object System.Text.UTF8Encoding($false)))
                if (Test-Path ".upgrade_pre_revision") { Remove-Item ".upgrade_pre_revision" -Force }
                Remove-UpgradeMarker
            }
            $script:UpgradeSettled = $true
            $script:UpgradeSucceeded = $true
            exit 0
        }
        if ($compat.compatible -eq $false) {
            Write-Fail "Upgrade path v$PrevVersion -> v$NewVersion is not supported."
            Write-Fail "Reason: $($compat.reason)"
            Write-Fail "Aborting -- no changes made."
            $script:UpgradeSettled = $true
            exit 1
        }
        Write-Ok "Upgrade path validated: $($compat.reason)"
        if ($compat.migration_required) { Write-Info "Database migration required for this release." }
    }

    # Step 1: Verify current state
    $UpgradeStep = "verifying the current system health"
    Write-Info "Step 1/8 -- Verifying current system health..."
    try {
        Invoke-RestMethod -Uri "$ApiUrl/api/platform/diagnostics" -Headers @{ "Authorization" = "Bearer $ApiKey" } -TimeoutSec 10 | Out-Null
        Write-Ok "Pre-upgrade check complete."
    } catch {
        $preStatus = Get-HttpStatus $_
        if ($preStatus -eq 401 -or $preStatus -eq 403) {
            Write-Warn "The pre-upgrade diagnostics cannot be read with the install key (HTTP $preStatus): this installation has more than one workspace. Proceeding."
        } else {
            Write-Warn "System health check failed before upgrade. Proceeding with caution."
        }
    }

    # Step 2: Create the safety checkpoint
    # First choice: a recovery point (sealed with the owner's recovery key, stored off this computer) taken in
    # the running api by scripts/pre_change_point.py. Exit 0 = taken, 3 = protection not set up yet (fall back
    # to the local backup below, saying so), anything else = stop: nothing has been changed.
    # Fallback: the Backup Center job runs inside the request and ends "completed" or
    # "failed"; a job still "running" is polled. A running installation whose
    # backup cannot be made is not upgraded (it would have no way back for its
    # data) unless -SkipBackup was passed. An API that is not running at all (a
    # fresh install that never started) has no data to back up.
    $UpgradeStep = "creating the backup checkpoint"
    Write-Info "Step 2/8 -- Creating backup checkpoint..."
    # From here on an interruption is recorded (lib\upgrade-marker.ps1), so the next run can explain it.
    if ($ResumeMarker) {
        Write-UpgradeMarker -FromVersion $RollbackVersion -ToVersion $NewVersion -Step $ResumeMarker.step -RecoveryPointId $ResumeMarker.recovery_point_id -StartedAt $ResumeMarker.started_at
    } else {
        Write-UpgradeMarker -FromVersion $RollbackVersion -ToVersion $NewVersion -Step "backup"
        Set-UpgradeCloseHandlerMarker
    }
    $legacyBackup = $false
    $RecoveryPointId = ""
    if ($ResumeAfterChange) {
        # The services were already changed by the interrupted run: a copy taken now would hold a half-upgraded
        # database. The safety copy that run took before it changed anything is the one to keep.
        $RecoveryPointId = [string]$ResumeMarker.recovery_point_id
        if ($RecoveryPointId) {
            Write-Info "The safety recovery point taken before the interrupted upgrade is kept: $RecoveryPointId."
        } elseif ((Test-Path ".upgrade_backup_id") -and (Get-Content ".upgrade_backup_id" -Raw).Trim()) {
            Write-Info "The safety backup taken before the interrupted upgrade is kept: $((Get-Content '.upgrade_backup_id' -Raw).Trim())."
        } elseif ((Test-Path $script:UpgradeDumpNote) -and (Get-Content $script:UpgradeDumpNote -Raw).Trim()) {
            Write-Info "The database copy taken before the interrupted upgrade is kept: $((Get-Content $script:UpgradeDumpNote -Raw).Trim())."
        } else {
            Write-Warn "The interrupted upgrade recorded no safety copy, and none can be taken now (the services are part-way through the upgrade). Continuing as you chose."
        }
    } elseif ($SkipBackup) {
        if (Test-Path ".upgrade_backup_id") { Remove-Item ".upgrade_backup_id" -Force }
        if (Test-Path ".upgrade_recovery_point_id") { Remove-Item ".upgrade_recovery_point_id" -Force }
        if (Test-Path $script:UpgradeDumpNote) { Remove-Item $script:UpgradeDumpNote -Force }
        Write-Warn "Pre-upgrade backup skipped (-SkipBackup). There is no backup to restore if the upgrade needs to be undone."
    } else {
        if (Test-Path ".upgrade_backup_id") { Remove-Item ".upgrade_backup_id" -Force }
        if (Test-Path ".upgrade_recovery_point_id") { Remove-Item ".upgrade_recovery_point_id" -Force }
        if (Test-Path $script:UpgradeDumpNote) { Remove-Item $script:UpgradeDumpNote -Force }
        # Only a connection that is refused or times out means "no API"; an HTTP error response means an API is there.
        $apiReachable = $true
        try {
            Invoke-WebRequest -Uri "$ApiUrl/api/health" -UseBasicParsing -TimeoutSec 10 | Out-Null
        } catch {
            if (-not $_.Exception.Response) { $apiReachable = $false }
        }
        if (-not $apiReachable -and $InstallHasData) {
            # Fail closed: an application that does not answer is not an installation without data.
            Write-Fail "The application is not answering at $ApiUrl, but this installation holds data (its database volume $($env:COMPOSE_PROJECT_NAME)_pgdata exists). A safety copy can only be taken while the application runs, so nothing was changed."
            Write-Fail "Start $($script:BrandName) (docker compose up -d), wait until it answers, and run the upgrade again. To upgrade without a safety copy anyway, add -SkipBackup."
            throw "The application is not answering, so no safety copy could be taken."
        } elseif (-not $apiReachable) {
            Write-Warn "The API is not running, so there is no data to back up -- this installation has no database yet. Continuing without a pre-upgrade backup."
        } else {
            $legacyBackup = $true
            $preChange = Invoke-PreChangePoint -Reason upgrade
            if (-not $preChange.Ok) {
                Write-Fail "The pre-upgrade recovery point could not be taken: $($preChange.Message)"
                Write-Fail "Nothing was changed. Check Backup Center > Recovery (the destination, the recovery key), or run the upgrade again with -SkipBackup to continue without a safety copy."
                throw "The pre-upgrade recovery point could not be taken."
            }
            switch ($preChange.Status) {
                "taken" {
                    $legacyBackup = $false
                    $shownPoint = if ($preChange.PointId) { $preChange.PointId } else { "recorded in the Backup Center" }
                    Write-Ok "Recovery point taken before the upgrade: $shownPoint"
                    if ($preChange.PointId) {
                        Set-Content -Path ".upgrade_recovery_point_id" -Value $preChange.PointId
                        $RecoveryPointId = [string]$preChange.PointId
                        Set-UpgradeMarkerStep -Step "backup" -RecoveryPointId $RecoveryPointId
                    }
                }
                "not_set_up" {
                    Write-Warn "Protection against losing this computer is not set up yet (Backup Center > Recovery), so this upgrade takes the older local pre-upgrade backup instead. Set protection up after the upgrade."
                }
                "unavailable" {
                    Write-Warn "The version running now predates recovery points, so this upgrade takes the older local pre-upgrade backup instead."
                }
                "api_down" {
                    Write-Warn "The api container is not running properly, so NO recovery point could be taken; this upgrade tries the older local pre-upgrade backup instead and stops if that cannot be made."
                }
            }
        }
        if ($legacyBackup) {
            $authHeader = @{ "Authorization" = "Bearer $ApiKey" }
            $backupFailure = ""
            $backupId = ""
            $backupStatus = ""
            $backupRefusal = -1
            try {
                $body = @{ backup_type = "full" } | ConvertTo-Json
                $backupResp = Invoke-RestMethod -Uri "$ApiUrl/api/backups/trigger" -Method Post `
                    -Headers $authHeader -ContentType "application/json" -Body $body -TimeoutSec 3700
                $backupId = [string]$backupResp.id
                $backupStatus = [string]$backupResp.status
                if (-not $backupId) { $backupFailure = "the Backup Center did not return a backup id" }
            } catch {
                $httpStatus = Get-UpgradeBackupHttpStatus -ErrorRecord $_
                if (Test-UpgradeBackupRefusalAllowsDump -Status $httpStatus) {
                    $backupRefusal = $httpStatus
                } else {
                    $backupFailure = "the backup request failed ($($_.Exception.Message))"
                }
            }
            if ($backupRefusal -ge 0) {
                # The Backup Center did not accept the installer's request (an installation with more than one
                # workspace accepts backups only from a signed-in owner; an older version may not have the route): the
                # upgrade writes a plain database copy into the backup folder itself, as rollback.ps1 does.
                if ($backupRefusal -eq 0) {
                    Write-Info "The Backup Center did not answer, so the installer takes a copy of the database itself."
                } else {
                    Write-Info "The Backup Center did not accept the installer's backup request (HTTP $backupRefusal; an installation with more than one workspace accepts backups only from a signed-in owner), so the installer takes a copy of the database itself."
                }
                $dump = New-UpgradeDump -FromVersion $RollbackVersion -ToVersion $NewVersion
                if (-not $dump.Ok) {
                    Write-Fail "The pre-upgrade backup could not be created: $($dump.Problem)."
                    Write-Fail "Nothing was changed. To upgrade without a safety copy anyway, add -SkipBackup."
                    throw "The pre-upgrade backup could not be created."
                }
                $dumpMb = [string]::Format([System.Globalization.CultureInfo]::InvariantCulture, "{0:0.0} MB", ((Get-Item -LiteralPath $dump.File).Length / 1MB))
                Write-Ok "Database copy written before the upgrade: $($dump.File) ($dumpMb)"
                Write-Host "  It holds the database only (your stored files are not changed by an upgrade). $(Get-UpgradeDumpRestoreHint -File $dump.File)"
                Write-Host "  To keep copies off this computer as well, set up protection in Backup Center > Recovery after the upgrade."
            } else {
                $pollTries = 0
                # The Backup Center queues the job ("pending") and a worker runs it ("running"):
                # both mean "not finished yet".
                while (-not $backupFailure -and ($backupStatus -eq "pending" -or $backupStatus -eq "running") -and $pollTries -lt 120) {
                    Start-Sleep -Seconds 5
                    $pollTries++
                    try {
                        $pollResp = Invoke-RestMethod -Uri "$ApiUrl/api/backups/$backupId" -Headers $authHeader -TimeoutSec 30
                        $backupStatus = [string]$pollResp.status
                    } catch {}
                }
                if (-not $backupFailure -and $backupStatus -ne "completed") {
                    $shown = if ($backupStatus) { $backupStatus } else { "unknown" }
                    $backupFailure = "the backup finished with status '$shown'"
                }
                if ($backupFailure) {
                    Write-Fail "The pre-upgrade backup could not be created: $backupFailure."
                    Write-Fail "Nothing was changed. Check the Backup Center (the backup folder must have free space), then run the upgrade again, or run it with -SkipBackup to continue without a backup."
                    throw "The pre-upgrade backup could not be created."
                }
                Write-Ok "Backup created: $backupId"
                Set-Content -Path ".upgrade_backup_id" -Value $backupId
            }
        }
    }

    # Step 3: Check disk space, then pull new images
    Write-Info "Step 3/8 -- Pulling v$NewVersion images..."
    # Decide about the Android image first: it counts towards the space needed.
    Get-AndroidPlan -Version $NewVersion -Requested ([bool]$WithAndroid)
    $UpgradeStep = "checking the free disk space"
    if (-not (Test-DiskPreflight -Version $NewVersion -WithAndroid ($script:AndroidPlan -eq "pull") -Force ([bool]$Force))) {
        throw $script:DiskFailMessage
    }
    # An upgrade never stops for the hardware floor; below it, the owner is told (lib\host-preflight.ps1).
    [void](Test-HardwareFloor -Mode upgrade -FreeMb $script:DiskFreeMb)
    $UpgradeStep = "downloading the v$NewVersion images"
    if (-not $ResumeAfterChange) { Set-UpgradeMarkerStep -Step "downloading" }
    Add-MissingEnvKeys -Path ".env" -Pairs $KnownEnvKeys
    # Keys an earlier installer wrote as a blank placeholder (LICENSE_PUBLIC_KEY)
    # get the shipped default; a key with any value, including an operator
    # override, is never changed.
    Set-BlankEnvKeys -Path ".env" -Pairs $FillIfBlankEnvKeys

    # Backfills real generated secrets for the handful of keys above that can
    # only ever be added with a blank default (POSTGRES_APP_PASSWORD,
    # SANDBOX_EXECUTOR_INTERNAL_TOKEN, DOC_RENDERER_INTERNAL_TOKEN, PLAYWRIGHT_MCP_TOKEN,
    # DATA_GATEWAY_INTERNAL_TOKEN) -- see
    # Repair-EnvSecrets in ensure-env-keys.ps1 for the full rationale. It also
    # replaces a CREDENTIAL_ENCRYPTION_KEY that is not a valid Fernet key (older
    # Windows and web installers generated one; the API will not start with it)
    # and never touches a valid key. It also corrects the values the API refuses
    # to start with (LICENSE_MODE=dev from an older template, DISABLE_AUTH=true, a
    # JWT_SECRET_KEY or EREZAGENT_API_KEY under 32 characters or a placeholder):
    # see Repair-EnvStartupGuards.
    # The three default passwords of the database, Redis and Grafana are NOT rotated here: that changes running
    # services, so it waits until the services are stopped (Step 4), after the point of no return, and this step
    # stays untouched until then.
    Repair-EnvSecrets -Path ".env" -SkipLiveRotation
    # The repair may have replaced a weak EREZAGENT_API_KEY: the diagnostics step below
    # must send the key the new containers will hold, not the one read at the top.
    $ApiKeyLine = Get-Content ".env" | Where-Object { $_ -match "^EREZAGENT_API_KEY=" } | Select-Object -Last 1
    $ApiKey = if ($ApiKeyLine) { ($ApiKeyLine -replace "^EREZAGENT_API_KEY=", "").Trim() } else { "" }

    # EREZAGENT_VERSION in .env still names the running version: it is only
    # rewritten at the point of no return below, so a download that fails leaves
    # .env pointing at the version that is running. The environment variable
    # takes precedence over .env for this one command.
    # A dropped connection is retried (three attempts, 15 and 45 seconds apart); a full disk is not.
    $previousVersionEnv = $env:EREZAGENT_VERSION
    $env:EREZAGENT_VERSION = $NewVersion
    try {
        $pull = Invoke-ComposePullWithRetry
    } finally {
        $env:EREZAGENT_VERSION = $previousVersionEnv
    }
    if (-not $pull.Ok) {
        throw (Get-PullFailureMessage -Kind $pull.Kind -Version $NewVersion -Upgrade $true)
    }
    Write-Ok "Images pulled."

    # The images just downloaded must be the ones the build server built for this release (the signed build
    # list), before this upgrade trusts and runs them -- see lib/verify-image-signatures.ps1.
    $UpgradeStep = "verifying the image signatures"
    if (-not $ResumeAfterChange) { Set-UpgradeMarkerStep -Step "verifying" }
    if (-not (Test-ImageSignatures -Version $NewVersion)) {
        throw "The downloaded images could not be verified (see the lines above), so the upgrade stopped before anything was started from them. Do not bypass this check."
    }

    # The optional Android build image (see lib/android-image.ps1): downloaded
    # only when it was asked for or is already in use here, and never when the
    # local image already carries the release's toolchain. Never fatal.
    Invoke-AndroidImageStep -Version $NewVersion

    # Real host-capability probe, not a filesystem guess: this asks the
    # Docker DAEMON itself whether /dev/kvm is passable to a container --
    # the exact same check sandbox_manager.py::_check_kvm_device_available()
    # makes at real build time. Purely informational -- never blocks the
    # upgrade.
    $ErrorActionPreference = "Continue"
    docker run --rm --device /dev/kvm alpine:3.20 true 2>$null | Out-Null
    $kvmAvailable = ($LASTEXITCODE -eq 0)
    $ErrorActionPreference = "Stop"
    if ($kvmAvailable) {
        Write-Ok "Hardware-accelerated Android emulation available (/dev/kvm detected)."
    } else {
        Write-Warn "/dev/kvm not available on this host -- Android builds will still work, but emulator verification will run in slower software-rendering mode."
    }

    # The install-state mirror (read-only copy of the host files recovery points carry) must exist before the
    # new containers mount it.
    Write-InstallStateMirror -InstallerDir $PSScriptRoot -Version $RollbackVersion

    # Step 4: Stop services (keep DB + Redis running)
    # From here on the running installation is changed: a failure rolls back.
    $OriginalEnvVersion = Get-EnvFileValue -Path ".env" -Key "EREZAGENT_VERSION" -Default ""
    # Set first: a stop while the file is being written also puts the running version back (Undo-PreChangeEffects, and
    # the close handler for a closed window).
    $EnvVersionSwitched = $true
    Set-UpgradeCloseHandlerEnv -Path ".env" -OriginalVersion $OriginalEnvVersion
    Set-EnvValue -Path ".env" -Key "EREZAGENT_VERSION" -Value $NewVersion
    Protect-EnvFile -Path ".env"
    # The new images only start if compose resolves them: an .env without this line used to fall
    # back to the "latest" tag (the images were pulled, the old ones kept running), and a tag
    # pinned in docker-compose.yml or an override file does the same. Stop here, before anything
    # is stopped, when that is the case.
    if (-not (Test-ComposeResolvesVersion -Version $NewVersion)) {
        $UpgradeStep = "checking which image version docker compose will start"
        # Nothing was stopped: .env goes back to the version that is running.
        if ($OriginalEnvVersion) { Set-EnvValue -Path ".env" -Key "EREZAGENT_VERSION" -Value $OriginalEnvVersion }
        throw "docker compose does not resolve the $($script:BrandName) images to v$NewVersion even though EREZAGENT_VERSION=$NewVersion is set in .env. An environment variable named EREZAGENT_VERSION, or an image tag written into docker-compose.yml or a docker-compose.override.yml, takes precedence. Run 'docker compose config | Select-String erezagent-api' to see which tag it uses."
    }
    # docker-compose.yml and .\infrastructure as they are now (the services still run on them), so a rollback can put
    # them back; and, before the point of no return, whether this upgrade holds a database change a rollback cannot undo.
    if (-not $ResumeAfterChange) {
        Save-PreUpgradeFiles -FromVersion $RollbackVersion -ToVersion $NewVersion
        if ((Compare-SemVer $InstallerScriptVersion $NewVersion) -lt 0) {
            Write-Info "This installer folder is older than v$NewVersion, so it is not known whether the upgrade holds one-way database changes. The safety copy of Step 2 is the way back if anything cannot be undone."
        } else {
            $oneWayFile = Join-Path $PSScriptRoot "irreversible-migrations.json"
            $earlyRevision = Get-AlembicCurrentRevision
            $oneWayHead = ""
            try { $oneWayHead = [string](Get-Content -LiteralPath $oneWayFile -Raw | ConvertFrom-Json).head } catch { $oneWayHead = "" }
            $oneWay = Get-IrreversibleMigrationsBetween -Path $oneWayFile -Low $earlyRevision -High $oneWayHead
            $hasSafetyCopy = ((Test-Path ".upgrade_recovery_point_id") -or (Test-Path ".upgrade_backup_id") -or (Test-Path $script:UpgradeDumpNote))
            if ($oneWay.Known -and @($oneWay.Revisions).Count -gt 0) {
                Write-OneWayUpgradeNotice -Revisions @($oneWay.Revisions) -HasSafetyCopy $hasSafetyCopy
            } elseif (-not $oneWay.Known -and $InstallHasData) {
                $copyText = if ($hasSafetyCopy) { "The safety copy of Step 2 is the way back if anything cannot be undone." } else { "No safety copy was taken for this upgrade." }
                Write-Info "It is not known whether this upgrade holds one-way database changes (the current database revision or the list could not be read). $copyText"
            }
        }
    }
    # The marker names this step BEFORE anything is stopped (and only after the copies above, so a continued run that
    # stopped while taking them still counts as "before any change"): an interruption from here on is reported as
    # "services may have been changed".
    Set-UpgradeMarkerStep -Step "stopping_services"
    $PointOfNoReturn = $true
    Set-UpgradeCloseHandlerPastChange
    $UpgradeStep = "stopping the application services"
    Write-Info "Step 4/8 -- Stopping application services..."
    $ErrorActionPreference = "Continue"
    docker compose stop api worker connector_service security_service frontend
    $stopExit = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    if ($stopExit -ne 0) { throw "docker compose stop failed with exit code $stopExit" }
    $ErrorActionPreference = "Continue"
    # A licence pasted into the UI of v4.88 or earlier lives only in the api
    # container's writable layer, which the `rm -f` below deletes. Copy it out
    # first; Step 6 puts it on the licence volume (see lib/migrate-volumes.ps1).
    $PastedLicenseFile = Get-PastedLicense -ComposeFile "docker-compose.yml" -EnvFile ".env"
    # Every service in docker-compose.yml has an explicit, fixed container_name
    # (erezagent_api, erezagent_worker, ...). `stop` leaves the stopped
    # container -- and its network endpoint under that fixed name -- in
    # place. Real bug found live on a customer upgrade: the Step 5 `docker
    # compose run` (which must attach to the network under the same "api"
    # service identity) and the Step 6 `docker compose up -d` recreate can
    # then fail with a container-name/network-endpoint conflict against that
    # still-present stopped container. Removing it now (image/data are
    # unaffected -- only the container object goes away) guarantees Step 5/6
    # always start from a clean slate.
    docker compose rm -f api worker connector_service security_service frontend
    $rmExit = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    if ($rmExit -ne 0) { throw "docker compose rm failed with exit code $rmExit" }
    Write-Ok "Services stopped."
    # The default database, Redis and Grafana passwords are replaced now that the services that use them are stopped
    # (see Step 3): a failure from here on rolls back like any other.
    Invoke-DefaultPasswordRotation -Path ".env"

    # Step 5: Run migrations
    Write-Info "Step 5/8 -- Running database migrations..."
    Set-UpgradeMarkerStep -Step "migrating"
    # The revision before this upgrade is kept in .upgrade_pre_revision, so that continuing an interrupted upgrade
    # still rolls the schema back to the right place if it then fails.
    if ($ResumeMarker -and (Test-Path ".upgrade_pre_revision") -and (Get-Content ".upgrade_pre_revision" -Raw).Trim()) {
        $PreUpgradeRevision = (Get-Content ".upgrade_pre_revision" -Raw).Trim()
    } else {
        $PreUpgradeRevision = Get-AlembicCurrentRevision
        if ($PreUpgradeRevision) { Set-Content -Path ".upgrade_pre_revision" -Value $PreUpgradeRevision }
    }
    $MigrationStarted = $true
    $ErrorActionPreference = "Continue"
    docker compose run --rm --no-deps api alembic upgrade head
    $migrateExit = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    if ($migrateExit -ne 0) { throw "Database migration failed with exit code $migrateExit" }
    Write-Ok "Migrations complete."

    # Step 6: Start services
    Write-Info "Step 6/8 -- Starting updated services..."
    Set-UpgradeMarkerStep -Step "starting"
    Set-VaultMountForRelease -ComposeFile "docker-compose.yml" -Release $NewVersion
    Write-Info "Checking for legacy data volumes..."
    Copy-LegacyDataVolumes
    Write-Info "Checking application data volume ownership..."
    Repair-DataVolumeOwnership -ComposeFile "docker-compose.yml"
    Restore-PastedLicense -ComposeFile "docker-compose.yml" -CapturedFile $PastedLicenseFile
    # The configuration files docker-compose.yml mounts from .\infrastructure must
    # be the ones of this release (see lib/infrastructure-files.ps1): a copy of an
    # earlier release is replaced (kept under infrastructure.backup-<timestamp>\
    # first); a file you changed is kept and this release's copy is written next to
    # it as <file>.new. Not fatal.
    Write-Info "Checking the infrastructure configuration files..."
    try {
        Update-InfrastructureFiles -ScriptDir $PSScriptRoot -Destination "infrastructure"
    } catch {
        Write-Warn "The infrastructure files could not be checked: $($_.Exception.Message)"
    }
    $ErrorActionPreference = "Continue"
    # --force-recreate, scoped to the same 5 services stopped/removed in Step
    # 4 -- belt-and-suspenders alongside the `rm -f` above, and deliberately
    # NOT applied unscoped: an unscoped `--force-recreate` would also
    # force-recreate db/redis/the observability stack, which this step's
    # whole point is to leave untouched. Followed by a bare `docker compose
    # up -d` (no args) to bring up anything else the compose file defines.
    docker compose up -d --force-recreate api worker connector_service security_service frontend
    $upExit1 = $LASTEXITCODE
    docker compose up -d
    $upExit = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    if ($upExit1 -ne 0 -or $upExit -ne 0) { Write-ApiStartProblem }
    if ($upExit1 -ne 0) { throw "docker compose up --force-recreate failed with exit code $upExit1" }
    if ($upExit -ne 0) { throw "docker compose up failed with exit code $upExit" }
    Write-Ok "Services started."
    # A container reads its configuration only when it starts: restart the ones
    # whose files were just replaced.
    Restart-RefreshedInfrastructure

    # Step 7: Health check
    # v4.32.0: real, live bug found -- this loop's 90-second budget
    # (30 x 3s) was never revisited when v4.30.0 found and fixed the same
    # root cause for docker-compose.yml's OWN Docker-level healthcheck
    # (bumped its start_period from 10s to 30s after reproducing live that
    # a cold-started api container under real resource contention can take
    # "well over 90s" to become healthy -- see that healthcheck's own
    # comment). This script's independent, hardcoded 90s cap was left
    # exactly as tight as before, so it kept throwing a premature,
    # no-real-diagnosis "API did not become healthy" failure and
    # triggering a rollback on an upgrade that would have finished
    # starting up moments later. Raised to a 5-minute budget, matching the
    # K8s chart's own startupProbe (30 x 10s = 5 min, values.yaml's
    # api.startupProbe) for the same real-world cold-start case.
    Write-Info "Step 7/8 -- Waiting for API health..."
    Set-UpgradeMarkerStep -Step "health_check"
    $healthy = $false
    # Test hook of the real-Docker upgrade drill (tools/upgrade_drill.py), inert unless EREZAGENT_UPGRADE_FAULT is
    # exactly "health": the wait is then reported as failed without waiting, so the automatic rollback runs after the
    # point of no return. It is not a customer option and is not documented for customers.
    if ($env:EREZAGENT_UPGRADE_FAULT -ceq "health") {
        Write-Warn "EREZAGENT_UPGRADE_FAULT=health is set: this run reports the API health wait as failed ON PURPOSE to test the automatic rollback. Unset it on a real installation."
    } else {
        for ($i = 1; $i -le 60; $i++) {
            try {
                $r = Invoke-WebRequest -Uri "$ApiUrl/api/health" -UseBasicParsing -TimeoutSec 5
                if ($r.StatusCode -eq 200) { $healthy = $true; break }
            } catch {}
            Start-Sleep -Seconds 5
        }
    }
    if ($healthy) { Write-Ok "API healthy." } else { Write-ApiStartProblem; throw "API did not become healthy in 5 minutes." }

    # The API being up says nothing about the other containers: wait until every
    # core service is running and (where it has a healthcheck) healthy before the
    # upgrade is declared good. Observability containers are reported, not required.
    if (-not (Wait-ComposeServices -TimeoutSeconds 300)) {
        throw "Not every service started after the upgrade."
    }

    # Healthy is not enough: the services must run the version that was just downloaded.
    $versionProblem = Test-RunningVersion -Version $NewVersion -ApiUrl $ApiUrl
    if ($versionProblem) {
        throw "$versionProblem The upgrade did not start v$NewVersion."
    }
    Write-Ok "Every core service runs v$NewVersion."

    # Step 8: Platform diagnostics
    # v4.32.0 fix #2: the earlier v4.32.0 comment here diagnosed this as a
    # transient startup race and added the retry loop below -- that retry
    # loop never actually had a chance to work. Every call in this script
    # sent an "X-API-Key" header, but verify_api_key() (backend/api/deps.py)
    # only ever reads "Authorization: Bearer <key>" (or the browser's
    # HttpOnly cookie) -- "X-API-Key" is not read anywhere in the auth
    # layer. Every one of these calls was silently 401ing on every attempt,
    # so $overall never left its initial "unknown" value and this step
    # failed -- rolling back a perfectly good upgrade -- 100% of the time,
    # not intermittently. Confirmed live: X-API-Key -> 401, Authorization:
    # Bearer -> 200. The same wrong header also silently broke Step 0
    # (compatibility check), Step 1 (pre-upgrade health check), and,
    # worse, Step 2 (backup checkpoint creation) -- all three are
    # non-fatal-on-failure by design, so every upgrade run through this
    # script had actually been proceeding without a real pre-upgrade
    # backup. Fixed at all 4 call sites.
    Write-Info "Step 8/8 -- Running platform diagnostics..."
    Set-UpgradeMarkerStep -Step "diagnostics"
    # Once a second workspace exists, the install key is accepted only for the
    # health and system endpoints (backend/api/services/static_key_policy.py), so
    # diagnostics answers 401/403: that is "not checkable with the install key",
    # not a failed upgrade. The health and core-service checks above have passed.
    # A diagnostics answer that reports a failure, or an API that is unreachable,
    # still rolls back.
    $overall = "unknown"
    $diagSkippedStatus = 0
    for ($i = 1; $i -le 6; $i++) {
        try {
            $diag = Invoke-RestMethod -Uri "$ApiUrl/api/platform/diagnostics" -Headers @{ "Authorization" = "Bearer $ApiKey" } -TimeoutSec 10
            $overall = $diag.overall
        } catch {
            $diagStatus = Get-HttpStatus $_
            if ($diagStatus -eq 401 -or $diagStatus -eq 403) { $diagSkippedStatus = $diagStatus; break }
        }
        if ($overall -eq "ok" -or $overall -eq "warning") { break }
        Start-Sleep -Seconds 5
    }
    if ($diagSkippedStatus -ne 0) {
        Write-Warn "Platform diagnostics could not be run with the install key (HTTP $diagSkippedStatus): this installation has more than one workspace. The API and every core service are healthy; open System Health in the app to review the diagnostics."
    } elseif ($overall -eq "ok" -or $overall -eq "warning") {
        Write-Ok "Diagnostics: $overall"
    } else {
        throw "Diagnostics returned: $overall -- triggering rollback."
    }

    Set-UpgradeMarkerStep -Step "finishing"
    # Exactly the bytes of the release's own VERSION file: the version, no line ending, no byte-order mark.
    [System.IO.File]::WriteAllText((Join-Path $PWD "VERSION"), [string]$NewVersion, (New-Object System.Text.UTF8Encoding($false)))
    if (Test-Path ".upgrade_pre_revision") { Remove-Item ".upgrade_pre_revision" -Force }
    # The safety copy of this upgrade stays recorded (.last_upgrade_backup_id / .last_upgrade_recovery_point_id)
    # for a later manual rollback, as upgrade.sh does; the in-progress records go.
    if ((Test-Path ".upgrade_backup_id") -and (Get-Content ".upgrade_backup_id" -Raw).Trim()) { Move-Item ".upgrade_backup_id" ".last_upgrade_backup_id" -Force } elseif (Test-Path ".upgrade_backup_id") { Remove-Item ".upgrade_backup_id" -Force }
    if ((Test-Path ".upgrade_recovery_point_id") -and (Get-Content ".upgrade_recovery_point_id" -Raw).Trim()) { Move-Item ".upgrade_recovery_point_id" ".last_upgrade_recovery_point_id" -Force } elseif (Test-Path ".upgrade_recovery_point_id") { Remove-Item ".upgrade_recovery_point_id" -Force }
    if ((Test-Path $script:UpgradeDumpNote) -and (Get-Content $script:UpgradeDumpNote -Raw).Trim()) { Move-Item $script:UpgradeDumpNote $script:LastUpgradeDumpNote -Force } elseif (Test-Path $script:UpgradeDumpNote) { Remove-Item $script:UpgradeDumpNote -Force }
    if ((Test-Path $script:InstallerBackupNote) -and (Get-Content $script:InstallerBackupNote -Raw).Trim()) { Move-Item $script:InstallerBackupNote $script:LastInstallerBackupNote -Force }
    # An activation code the application has already used is taken out of .env (and of the .env copies beside it).
    if ((Test-ActivationCodeHeld -Path ".env") -and (Clear-UsedActivationCode -Path ".env")) {
        Write-Info "The activation code in .env was used earlier and has been removed."
    }
    Write-InstallStateMirror -InstallerDir $PSScriptRoot -Version $NewVersion
    Remove-UpgradeMarker
    $script:UpgradeSettled = $true
    $script:UpgradeSucceeded = $true

    Write-Host ""
    Write-Host "  =====================================================" -ForegroundColor Green
    Write-Host "    $($script:BrandName) upgraded to v$NewVersion successfully!" -ForegroundColor Green
    Write-Host "  =====================================================" -ForegroundColor Green
    Write-AndroidSummary

    # The upgrade succeeded: from here on nothing may roll it back. Removing the
    # images of older versions is the last step and never fails the upgrade.
    if ($NoPrune) {
        Write-Info "Old images were kept (-NoPrune). Remove them later to free disk space; the current and the previous version are the ones worth keeping."
    } else {
        try {
            Invoke-PruneSupersededImages -Current $NewVersion -Previous $PrevVersion -AndroidPreviousId $script:AndroidPreviousId -RunningVersions $RunningVersions
        } catch {
            Write-Warn "Cleaning up old images failed (the upgrade itself is complete)."
        }
    }
    # The upgrade finished. A native command that ran earlier (docker run for the /dev/kvm probe, an image removal) can
    # leave a non-zero $LASTEXITCODE, which a script that started this one with `exit $LASTEXITCODE` would otherwise
    # report as a failure.
    exit 0
} catch {
    Write-Host ""
    Write-Fail "Upgrade step failed: $($_.Exception.Message)"
    if ($PointOfNoReturn) {
        Invoke-Rollback
    } elseif ($ResumeAfterChange) {
        # Continuing an upgrade that had already changed the services: nothing more was changed by this run, but the
        # installation is still where the interrupted upgrade left it.
        Write-Fail "Continuing the interrupted upgrade stopped while $UpgradeStep. This run changed nothing more, but the installation is still where the interrupted upgrade left it (between v$RollbackVersion and v$NewVersion)."
        Write-Fail "Fix the problem reported above and run the upgrade again; it offers to continue or to roll back to v$RollbackVersion."
        $script:UpgradeSettled = $true
    } else {
        # Nothing running was touched, so there is nothing to roll back and the
        # running containers must not be recreated.
        Remove-UpgradeMarker
        Undo-PreChangeEffects
        Write-Fail "The upgrade stopped while $UpgradeStep. Your running services were not touched: v$RollbackVersion is still installed and running. Settings the upgrade had already added to or corrected in .env, and the pre-upgrade backup if one was created, remain."
        Write-Fail "Fix the problem reported above and run the upgrade again."
        $script:UpgradeSettled = $true
    }
    exit 1
} finally {
    Disable-UpgradeStayAwake
    # A stop before any service was touched (a refusal that ends the script, a failed check, Ctrl-C) leaves the running
    # version as it was. Idempotent: the catch block above may have done it already.
    Undo-PreChangeEffects
    # Ctrl-C ends the script here, without the rollback: a rollback is NOT started behind the person's back (a
    # closing window or a shutting-down computer would cut it short anyway). A closed window, a restart or a power
    # cut end the process without running even this; the marker on disk covers those. (The PowerShell.Exiting
    # engine event is not used: it fires only when PowerShell exits normally, which this block already covers,
    # and not when the window is closed.)
    if (-not $script:UpgradeSettled) {
        Write-Host ""
        if ($PointOfNoReturn -or $ResumeAfterChange) {
            Write-Warn "The upgrade was interrupted while $UpgradeStep."
            Write-Warn "The installation may be part-way between v$RollbackVersion and v$NewVersion; some services may be stopped. Your data is still on this computer."
            Write-Warn "Run the same command again: .\installer\upgrade.ps1 $NewVersion  -- it explains what happened and offers to continue the upgrade or to roll back to v$RollbackVersion."
        } else {
            Remove-UpgradeMarker
            Write-Warn "The upgrade was stopped while $UpgradeStep, before your running services were changed. v$RollbackVersion is still installed. Run the upgrade again when you are ready."
        }
    }
}

# End of the block that holds the upgrade lock (see Enter-UpgradeLock above).
} finally {
    Exit-UpgradeLock
}
