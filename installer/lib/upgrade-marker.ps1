# upgrade-marker.ps1 -- the "upgrade in progress" marker, what the next run does with a leftover one, and keeping
# the computer awake while an upgrade runs.
#
# PowerShell counterpart to upgrade-marker.sh and to upgrade_marker.py in the web installer. The file and its
# fields are a shared contract (test_installer_upgrade_marker.py keeps the three in step):
#
#   <install folder>\install-state\upgrade-in-progress.json
#   {"schema":1,"from_version":"x","to_version":"y","started_at":"2026-11-23T10:00:00Z","step":"<name>",
#    "recovery_point_id":"<id or empty>","host":"<computer name>"}
#
# Step names (shared with upgrade.sh). Before the point of no return (the running services are untouched):
# preparing, backup, downloading, verifying. From the point of no return on: stopping_services, migrating,
# starting, health_check, diagnostics, finishing, rolling_back, rollback_failed. A step name this file does not
# know counts as "services may have been changed".
#
# upgrade.ps1 writes the marker when it starts, keeps "step" current, and removes it when the upgrade succeeds or a
# rollback completes. A marker that is still there on the next run of upgrade.ps1, install.ps1, rollback.ps1 or
# start.ps1 means the earlier upgrade was interrupted (Ctrl-C, the window closed, a restart, a power cut). The next
# run says in plain words what state the installation may be in and offers: continue the same upgrade / roll back
# to the version that ran before / stop. An unattended run (-NonInteractive, no console to ask, or
# EREZAGENT_INSTALLER_INTERACTIVE=0) does not choose by itself: it needs -ContinueUpgrade or -RollbackUpgrade and
# otherwise stops with exit code 3, changing nothing.
#
# What PowerShell can and cannot catch: Ctrl-C stops the script and runs its `finally` blocks, so the upgrade
# prints what to do next. Closing the window, signing out, a restart, sleep that never resumes and a power cut end
# the process without running anything; for those the marker already on disk is what the next run finds. While an
# upgrade runs, Enable-UpgradeStayAwake asks Windows not to sleep (SetThreadExecutionState); the request ends with
# the process, and Disable-UpgradeStayAwake ends it earlier. EREZAGENT_NO_KEEP_AWAKE=1 turns this off.
# Register-UpgradeCloseHandler goes one step further for a closed window, a sign-out and a shutdown: Windows gives
# the process a few seconds after those, and a small compiled handler removes the marker of an upgrade that had
# not yet changed anything (as upgrade.sh does on SIGHUP) and the upgrade lock. It cannot run a PowerShell
# scriptblock (the event arrives on another thread), cannot catch a window that is force-closed from Task Manager,
# and does nothing on a power cut; for those the marker and the lock on disk are what the next run finds.
#
# Requires Write-Info / Write-Warn / Write-Fail from the calling script.

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

$script:UpgradeMarkerSchema = 1
$script:UpgradeMarkerFields = @("schema", "from_version", "to_version", "started_at", "step", "recovery_point_id", "host")
$script:UpgradeMarkerPreChangeSteps = @("preparing", "backup", "downloading", "verifying")

function Get-UpgradeMarkerPath {
    param([string]$InstallDir = "")

    if (-not $InstallDir) { $InstallDir = "." }
    # A full path: the marker is written and read with .NET calls, which resolve a relative path against the process
    # directory (C:\Windows\System32 in an administrator window), not against PowerShell's location.
    $InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
    return (Join-Path (Join-Path $InstallDir "install-state") "upgrade-in-progress.json")
}

# The marker as one line of JSON, fields in the contract's order.
function ConvertTo-UpgradeMarkerJson {
    param(
        [string]$FromVersion,
        [string]$ToVersion,
        [string]$StartedAt,
        [string]$Step,
        [string]$RecoveryPointId = "",
        [string]$HostName = ""
    )

    $data = [ordered]@{
        schema            = $script:UpgradeMarkerSchema
        from_version      = [string]$FromVersion
        to_version        = [string]$ToVersion
        started_at        = [string]$StartedAt
        step              = [string]$Step
        recovery_point_id = [string]$RecoveryPointId
        host              = [string]$HostName
    }
    return ($data | ConvertTo-Json -Compress)
}

function Get-UpgradeMarkerTimestamp {
    return (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [System.Globalization.CultureInfo]::InvariantCulture)
}

function Get-UpgradeMarkerHost {
    if ($env:COMPUTERNAME) { return $env:COMPUTERNAME }
    try { return [System.Net.Dns]::GetHostName() } catch { return "" }
}

# Writes the marker through a temporary file and a rename, so a reader never sees half a file. Never fatal.
function Write-UpgradeMarker {
    param(
        [Parameter(Mandatory = $true)][string]$FromVersion,
        [Parameter(Mandatory = $true)][string]$ToVersion,
        [Parameter(Mandatory = $true)][string]$Step,
        [string]$RecoveryPointId = "",
        [string]$StartedAt = "",
        [string]$InstallDir = ""
    )

    $path = Get-UpgradeMarkerPath -InstallDir $InstallDir
    try {
        if (-not $StartedAt) {
            $current = Read-UpgradeMarker -InstallDir $InstallDir
            if ($current -and -not $current.Invalid -and $current.to_version -eq $ToVersion -and $current.started_at) {
                $StartedAt = [string]$current.started_at
            } else {
                $StartedAt = Get-UpgradeMarkerTimestamp
            }
        }
        $json = ConvertTo-UpgradeMarkerJson -FromVersion $FromVersion -ToVersion $ToVersion -StartedAt $StartedAt -Step $Step -RecoveryPointId $RecoveryPointId -HostName (Get-UpgradeMarkerHost)
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $path) | Out-Null
        $temporary = "$path.tmp.$PID"
        [System.IO.File]::WriteAllText($temporary, $json + "`n", (New-Object System.Text.UTF8Encoding($false)))
        Move-Item -LiteralPath $temporary -Destination $path -Force
    } catch {
        if (Get-Command Write-Warn -ErrorAction SilentlyContinue) {
            Write-Warn "The upgrade progress file could not be written in $(Split-Path -Parent $path) (continuing): $($_.Exception.Message)"
        }
    }
}

# Changes only the step (and the recovery point when one is given) of the marker that is there.
function Set-UpgradeMarkerStep {
    param(
        [Parameter(Mandatory = $true)][string]$Step,
        [string]$RecoveryPointId = $null,
        [string]$InstallDir = ""
    )

    $current = Read-UpgradeMarker -InstallDir $InstallDir
    if (-not $current -or $current.Invalid) { return }
    $point = if ($PSBoundParameters.ContainsKey("RecoveryPointId")) { $RecoveryPointId } else { [string]$current.recovery_point_id }
    Write-UpgradeMarker -FromVersion ([string]$current.from_version) -ToVersion ([string]$current.to_version) -Step $Step -RecoveryPointId $point -StartedAt ([string]$current.started_at) -InstallDir $InstallDir
}

# $null when there is no marker; an object with Invalid = $true when the file cannot be read as the contract
# (schema 1, a target version and a step are required; the version before may be unknown).
function Read-UpgradeMarker {
    param([string]$InstallDir = "")

    $path = Get-UpgradeMarkerPath -InstallDir $InstallDir
    if (-not (Test-Path -LiteralPath $path)) { return $null }
    $invalid = [pscustomobject]@{ Invalid = $true; Path = $path }
    try {
        # A byte order mark (another editor) is not part of the JSON.
        $raw = ([System.IO.File]::ReadAllText($path)).TrimStart([char]0xFEFF)
    } catch {
        return $invalid
    }
    $values = @{}
    foreach ($field in $script:UpgradeMarkerFields) {
        # The same reading as upgrade-marker.sh: one value per field, whatever the layout (one line or pretty-printed).
        $match = [regex]::Match($raw, '"' + $field + '"\s*:\s*("((?:[^"\\]|\\.)*)"|([0-9]+))')
        if ($match.Success) {
            $values[$field] = if ($match.Groups[2].Success) { ($match.Groups[2].Value -replace '\\"', '"') -replace '\\\\', '\' } else { $match.Groups[3].Value }
        } else {
            $values[$field] = ""
        }
    }
    if ($values["schema"] -ne "1" -or -not $values["to_version"] -or -not $values["step"]) { return $invalid }
    $marker = [pscustomobject]@{
        Invalid           = $false
        Path              = $path
        schema            = 1
        from_version      = [string]$values["from_version"]
        to_version        = [string]$values["to_version"]
        started_at        = [string]$values["started_at"]
        step              = [string]$values["step"]
        recovery_point_id = [string]$values["recovery_point_id"]
        host              = [string]$values["host"]
    }
    return $marker
}

function Remove-UpgradeMarker {
    param([string]$InstallDir = "")

    $path = Get-UpgradeMarkerPath -InstallDir $InstallDir
    Get-ChildItem -LiteralPath (Split-Path -Parent $path) -Filter "upgrade-in-progress.json*" -ErrorAction SilentlyContinue |
        ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue }
}

# True for the steps before the point of no return (nothing running was changed).
function Test-UpgradeMarkerStepBeforeChange {
    param([string]$Step)

    return ($script:UpgradeMarkerPreChangeSteps -contains $Step)
}

function Get-UpgradeMarkerStepText {
    param([string]$Step)

    switch ($Step) {
        "preparing" { return "preparing" }
        "backup" { return "taking the safety copy of your data" }
        "downloading" { return "downloading the new version" }
        "verifying" { return "checking the downloaded images" }
        "stopping_services" { return "stopping the application services" }
        "migrating" { return "updating the database" }
        "starting" { return "starting the new version" }
        "health_check" { return "waiting for the new version to answer" }
        "diagnostics" { return "running the final checks" }
        "finishing" { return "finishing" }
        "rolling_back" { return "rolling back to the previous version" }
        "rollback_failed" { return "rolling back (the rollback did not complete)" }
        default { return "step '$Step'" }
    }
}

# True when someone can answer a question in this window.
function Test-InteractiveSession {
    param([bool]$NonInteractive = $false)

    if ($NonInteractive) { return $false }
    if ($env:EREZAGENT_INSTALLER_INTERACTIVE -eq "1") { return $true }
    if ($env:EREZAGENT_INSTALLER_INTERACTIVE -eq "0") { return $false }
    if (-not [Environment]::UserInteractive) { return $false }
    try { if ([Console]::IsInputRedirected) { return $false } } catch { }
    foreach ($argument in [Environment]::GetCommandLineArgs()) {
        if ($argument -match '^-noni') { return $false }
    }
    return $true
}

# The decision for a leftover marker (pure: no input, no output).
#   Flag        continue | rollback | ""   (-ContinueUpgrade / -RollbackUpgrade)
#   Interactive whether a question may be asked
#   Answer      the answer when one was asked: 1 (continue), 2 (roll back), anything else (stop)
#   FromVersion the version before the upgrade (a rollback needs a plain x.y.z)
# Returns "continue", "rollback", "stop", "ask" (ask first) or "refuse" (unattended, no choice given).
function Get-UpgradeMarkerDecision {
    param(
        [string]$Flag = "",
        [bool]$Interactive = $false,
        $Answer = $null,
        [string]$FromVersion = ""
    )

    $choice = ""
    if ($Flag) {
        $choice = $Flag.ToLowerInvariant()
    } elseif (-not $Interactive) {
        return "refuse"
    } elseif ($null -eq $Answer) {
        return "ask"
    } else {
        $choice = switch (([string]$Answer).Trim()) { "1" { "continue" } "2" { "rollback" } default { "stop" } }
    }
    if ($choice -eq "rollback" -and $FromVersion -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$') { return "stop" }
    return $choice
}

# Prints, in plain words, what the leftover marker means, and the choices.
function Write-UpgradeMarkerDescription {
    param([Parameter(Mandatory = $true)]$Marker)

    $from = if ($Marker.from_version) { $Marker.from_version } else { "unknown" }
    $started = if ($Marker.started_at) { $Marker.started_at } else { "at an unknown time" }
    Write-Host ""
    Write-Warn "An earlier upgrade did not finish."
    Write-Host "  It was an upgrade from v$from to v$($Marker.to_version), started $started (UTC),"
    Write-Host "  and it stopped while $(Get-UpgradeMarkerStepText -Step $Marker.step)."
    if (Test-UpgradeMarkerStepBeforeChange -Step $Marker.step) {
        Write-Host "  It stopped before your running services were changed, so v$from should still be installed."
        Write-Host "  Nothing needs to be undone."
    } else {
        Write-Host "  Your installation may be part-way between the two versions: some services may be stopped, and the"
        Write-Host "  database may already be partly updated to v$($Marker.to_version). Your data is still on this computer."
    }
    if ($Marker.recovery_point_id) {
        Write-Host "  A safety recovery point was taken before the upgrade: $($Marker.recovery_point_id) (Backup Center > Recovery)."
    } elseif ((Test-Path ".upgrade_backup_id") -and ((Get-Content ".upgrade_backup_id" -Raw).Trim())) {
        Write-Host "  A safety backup was taken before the upgrade: $((Get-Content '.upgrade_backup_id' -Raw).Trim()) (Backup Center)."
    }
    $here = Get-UpgradeMarkerHost
    if ($Marker.host -and $here -and $Marker.host -ne $here) {
        Write-Host "  Note: the upgrade was started on another computer ($($Marker.host))."
    }
    Write-Host ""
    Write-Host "  What would you like to do?"
    Write-Host "    1) Continue the same upgrade to v$($Marker.to_version)"
    if ($Marker.from_version -match '^[0-9]+\.[0-9]+\.[0-9]+$') {
        Write-Host "    2) Roll back to v$($Marker.from_version) (undoes the database changes of the upgrade and starts v$($Marker.from_version) again)"
    } else {
        Write-Host "    2) Roll back (not available: the version that ran before the upgrade was not recorded)"
    }
    Write-Host "    3) Stop now and change nothing"
    Write-Host ""
}

function Write-UpgradeMarkerUnreadable {
    param([string]$Path)

    Write-Warn "A file left by an earlier upgrade ($Path) exists but cannot be read, so it is not known whether that upgrade finished. Nothing was changed."
    Write-Warn "Check that $($script:BrandName) works (docker compose ps). If it does, delete that file and run the command again. If it does not, run the upgrade again with the version you were upgrading to, or roll back with: .\installer\rollback.ps1 <the version you ran before>"
}

# For install.ps1 and upgrade.ps1: when a leftover marker exists, describe it and decide. Returns "none" (no
# marker), "continue", "rollback", "stop" (the person chose to stop, or a rollback is not possible) or "refuse"
# (unattended without -ContinueUpgrade / -RollbackUpgrade, or a marker that cannot be read). The caller exits
# with code 3 for "stop" and "refuse".
function Resolve-InterruptedUpgrade {
    param(
        [string]$Flag = "",
        [bool]$NonInteractive = $false,
        [string]$InstallDir = ""
    )

    $marker = Read-UpgradeMarker -InstallDir $InstallDir
    if ($null -eq $marker) { return "none" }
    if ($marker.Invalid) {
        Write-UpgradeMarkerUnreadable -Path $marker.Path
        return "refuse"
    }
    Write-UpgradeMarkerDescription -Marker $marker
    $interactive = Test-InteractiveSession -NonInteractive $NonInteractive
    $decision = Get-UpgradeMarkerDecision -Flag $Flag -Interactive $interactive -FromVersion $marker.from_version
    $answer = $null
    if ($decision -eq "ask") {
        $answer = Read-Host "  Choose 1, 2 or 3 [3]"
        $decision = Get-UpgradeMarkerDecision -Interactive $true -Answer ([string]$answer) -FromVersion $marker.from_version
    }
    switch ($decision) {
        "refuse" {
            Write-Warn "This run is unattended, so it does not choose for you. Nothing was changed."
            Write-Warn "Run it again with -ContinueUpgrade (continue the upgrade to v$($marker.to_version)) or -RollbackUpgrade (go back to v$(if ($marker.from_version) { $marker.from_version } else { 'the previous version' })), or run it in a PowerShell window to choose."
        }
        "stop" {
            $wantedRollback = ($Flag -eq "rollback" -or ([string]$answer).Trim() -eq "2")
            if ($wantedRollback -and $marker.from_version -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$') {
                Write-Warn "The version that ran before the upgrade was not recorded, so an automatic rollback is not possible. Nothing was changed. Run: .\installer\rollback.ps1 <the version you ran before>"
            } else {
                Write-Info "Nothing was changed. Run the same command again when you are ready to choose."
            }
        }
    }
    return $decision
}

# -- Keeping the computer awake while an upgrade runs ----------------------------------------------------------

$script:UpgradeStayAwakeOn = $false

function Enable-UpgradeStayAwake {
    if ($env:OS -ne "Windows_NT" -or $env:EREZAGENT_NO_KEEP_AWAKE -eq "1") { return $false }
    try {
        if (-not ("ErezAgentInstaller.Power" -as [type])) {
            Add-Type -Namespace ErezAgentInstaller -Name Power -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint esFlags);' -ErrorAction Stop
        }
        # ES_CONTINUOUS | ES_SYSTEM_REQUIRED: no automatic sleep while this process runs. The display may still turn off.
        $previous = [ErezAgentInstaller.Power]::SetThreadExecutionState([uint32]2147483649)
        $script:UpgradeStayAwakeOn = ($previous -ne 0)
        return $script:UpgradeStayAwakeOn
    } catch {
        return $false
    }
}

function Disable-UpgradeStayAwake {
    if (-not $script:UpgradeStayAwakeOn) { return }
    try {
        # ES_CONTINUOUS alone: back to the normal power settings.
        [void][ErezAgentInstaller.Power]::SetThreadExecutionState([uint32]2147483648)
    } catch { }
    $script:UpgradeStayAwakeOn = $false
}

# -- One upgrade or rollback at a time ---------------------------------------------------------------------------

# install-state\upgrade.lock holds the process that is upgrading or rolling back this installation; the format is
# shared with upgrade-marker.sh (pid=, host=, started_at=, script= lines). A lock whose process no longer exists on
# this computer (or whose process id was reused after the lock was written) is left over from an upgrade that was
# killed: it is removed and the run goes on. A script that starts another script of the same process (the refreshed
# upgrade.ps1, rollback.ps1) finds its own lock and keeps it.
function Get-UpgradeLockPath {
    param([string]$InstallDir = "")

    if (-not $InstallDir) { $InstallDir = "." }
    $InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
    return (Join-Path (Join-Path $InstallDir "install-state") "upgrade.lock")
}

function Read-UpgradeLock {
    param([string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    $fields = @{}
    try {
        foreach ($line in [System.IO.File]::ReadAllLines($Path)) {
            if ($line -match '^([a-z_]+)=(.*)$') { $fields[$Matches[1]] = $Matches[2].Trim() }
        }
    } catch { return $null }
    return $fields
}

# $true when this process holds the lock; $false (after saying why) when another upgrade or rollback is running.
function Enter-UpgradeLock {
    param([string]$ScriptName = "upgrade.ps1", [string]$InstallDir = "")

    $path = Get-UpgradeLockPath -InstallDir $InstallDir
    try {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $path) | Out-Null
    } catch {
        Write-Warn "The upgrade lock could not be created in $(Split-Path -Parent $path) (continuing without it)."
        return $true
    }
    $hostName = Get-UpgradeMarkerHost
    $existing = Read-UpgradeLock -Path $path
    if ($null -ne $existing) {
        $lockPid = 0
        [void][int]::TryParse([string]$existing["pid"], [ref]$lockPid)
        $started = [string]$existing["started_at"]
        $alive = $false
        if ($lockPid -eq $PID) {
            $alive = $false
        } elseif ($lockPid -gt 0 -and $existing["host"] -and $existing["host"] -ne $hostName) {
            $alive = $true
        } elseif ($lockPid -gt 0) {
            $process = Get-Process -Id $lockPid -ErrorAction SilentlyContinue
            if ($process) {
                $alive = $true
                $lockStart = [datetime]::MinValue
                $styles = [System.Globalization.DateTimeStyles]::AdjustToUniversal -bor [System.Globalization.DateTimeStyles]::AssumeUniversal
                if ($started -and [datetime]::TryParse($started, [System.Globalization.CultureInfo]::InvariantCulture, $styles, [ref]$lockStart)) {
                    try {
                        # A process that started after the lock was written cannot be the one that wrote it.
                        if ($process.StartTime.ToUniversalTime() -gt $lockStart.AddSeconds(5)) { $alive = $false }
                    } catch { }
                }
            }
        }
        if ($alive) {
            $shownHost = if ($existing["host"]) { " on $($existing["host"])" } else { "" }
            $shownStart = if ($started) { $started } else { "at an unknown time" }
            Write-Warn "Another upgrade or rollback of this installation is running (process $lockPid$shownHost, started $shownStart UTC). Nothing was changed."
            Write-Warn "Wait until it finishes, then run this command again. If you are sure none is running (for example the computer was restarted during one), delete $path and run it again."
            return $false
        }
        if ($lockPid -ne $PID) {
            Write-Info "Removing the lock left by an upgrade that no longer runs (process $lockPid, started $started UTC)."
        }
        Remove-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
    }
    $content = "pid=$PID`n" + "host=$hostName`n" + "started_at=$(Get-UpgradeMarkerTimestamp)`n" + "script=$ScriptName`n"
    try {
        $stream = [System.IO.File]::Open($path, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::Read)
        try {
            $bytes = (New-Object System.Text.UTF8Encoding($false)).GetBytes($content)
            $stream.Write($bytes, 0, $bytes.Length)
        } finally {
            $stream.Dispose()
        }
    } catch [System.IO.IOException] {
        Write-Warn "Another upgrade or rollback of this installation has just started. Nothing was changed. Wait until it finishes, then run this command again."
        return $false
    } catch {
        Write-Warn "The upgrade lock could not be written (continuing without it): $($_.Exception.Message)"
    }
    return $true
}

# Removes the lock when this process holds it.
function Exit-UpgradeLock {
    param([string]$InstallDir = "")

    $path = Get-UpgradeLockPath -InstallDir $InstallDir
    $existing = Read-UpgradeLock -Path $path
    if ($null -ne $existing -and [string]$existing["pid"] -eq [string]$PID) {
        Remove-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
    }
}

# -- A closed window ---------------------------------------------------------------------------------------------

$script:CloseHandlerOn = $false

# Installs the console close handler described at the top of this file. Never fatal: a host without a console
# (the ISE, a scheduled task) or a locked-down PowerShell simply has no handler. Returns $true when it is installed.
function Register-UpgradeCloseHandler {
    param([string]$InstallDir = "")

    if ($env:OS -ne "Windows_NT" -or $script:CloseHandlerOn) { return $false }
    try {
        if (-not ("ErezAgentInstaller.CloseGuard" -as [type])) {
            Add-Type -ErrorAction Stop -TypeDefinition @'
using System;
using System.IO;
using System.Runtime.InteropServices;

namespace ErezAgentInstaller {
    public static class CloseGuard {
        private delegate bool HandlerRoutine(uint ctrlType);

        [DllImport("kernel32.dll")]
        private static extern bool SetConsoleCtrlHandler(HandlerRoutine handler, bool add);

        private static HandlerRoutine keep;
        public static string MarkerPath = "";
        public static string LockPath = "";
        public static string EnvPath = "";
        public static string EnvOriginalVersion = "";
        public static volatile bool PastPointOfNoReturn = false;

        // Once per process: a second call (the refreshed upgrade script is started by the first one) must not replace
        // the delegate that is already registered, or the first could be collected while Windows still calls it.
        public static bool Install() {
            if (keep != null) return true;
            // Held in the static field before it is registered, so it stays alive for as long as Windows can call it.
            keep = new HandlerRoutine(OnEvent);
            if (SetConsoleCtrlHandler(keep, true)) return true;
            keep = null;
            return false;
        }

        private static bool OnEvent(uint ctrlType) {
            // 2 = the window was closed, 5 = the user signs out, 6 = the computer shuts down.
            if (ctrlType == 2 || ctrlType == 5 || ctrlType == 6) {
                try {
                    if (!PastPointOfNoReturn && EnvPath.Length > 0 && EnvOriginalVersion.Length > 0 && File.Exists(EnvPath)) {
                        // One character per byte (Latin-1): a line that is not valid UTF-8 comes back out unchanged.
                        System.Text.Encoding latin1 = System.Text.Encoding.GetEncoding(28591);
                        string text = latin1.GetString(File.ReadAllBytes(EnvPath));
                        string line = "EREZAGENT_VERSION=" + EnvOriginalVersion;
                        string restored = System.Text.RegularExpressions.Regex.Replace(text, "(?m)^EREZAGENT_VERSION=[^\r\n]*", line.Replace("$", "$$"));
                        if (restored != text) File.WriteAllBytes(EnvPath, latin1.GetBytes(restored));
                    }
                } catch (Exception) { }
                try {
                    if (!PastPointOfNoReturn && MarkerPath.Length > 0 && File.Exists(MarkerPath)) File.Delete(MarkerPath);
                } catch (Exception) { }
                try {
                    if (LockPath.Length > 0 && File.Exists(LockPath)) {
                        string text = File.ReadAllText(LockPath);
                        if (text.StartsWith("pid=" + System.Diagnostics.Process.GetCurrentProcess().Id.ToString() + "\n")) File.Delete(LockPath);
                    }
                } catch (Exception) { }
            }
            return false;
        }
    }
}
'@
        }
        [ErezAgentInstaller.CloseGuard]::LockPath = (Get-UpgradeLockPath -InstallDir $InstallDir)
        $script:CloseHandlerOn = [ErezAgentInstaller.CloseGuard]::Install()
        return $script:CloseHandlerOn
    } catch {
        return $false
    }
}

# Tells the close handler which marker THIS run wrote (call it right after the run's own Write-UpgradeMarker): a window
# closed before the services were touched removes that marker, as upgrade.sh does on SIGHUP. A marker left by an
# earlier, interrupted upgrade is never named here, so it is never removed.
function Set-UpgradeCloseHandlerMarker {
    param([string]$InstallDir = "")

    if (-not $script:CloseHandlerOn) { return }
    try { [ErezAgentInstaller.CloseGuard]::MarkerPath = (Get-UpgradeMarkerPath -InstallDir $InstallDir) } catch { }
}

# Tells the close handler which .env line to put back when the window is closed before the services were touched: the
# upgrade names the new version in .env a little before the point of no return, and a closed window must not leave that
# behind (the next docker compose up would start new images on an old database). Call it right before .env is changed.
function Set-UpgradeCloseHandlerEnv {
    param([string]$Path, [string]$OriginalVersion)

    if (-not $script:CloseHandlerOn -or -not $OriginalVersion) { return }
    try {
        [ErezAgentInstaller.CloseGuard]::EnvPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
        [ErezAgentInstaller.CloseGuard]::EnvOriginalVersion = $OriginalVersion
    } catch { }
}

# Tells the close handler that services were changed: from then on the marker stays, whatever happens to the window.
function Set-UpgradeCloseHandlerPastChange {
    if (-not $script:CloseHandlerOn) { return }
    try { [ErezAgentInstaller.CloseGuard]::PastPointOfNoReturn = $true } catch { }
}
