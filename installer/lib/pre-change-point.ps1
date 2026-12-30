# pre-change-point.ps1 -- the safety recovery point before an upgrade or a rollback (docs/100 10 and 18;
# contract of backend/api/scripts/pre_change_point.py). PowerShell counterpart to pre-change-point.sh.
#
#   $result = Invoke-PreChangePoint -Reason upgrade   # or rollback
#
# Returns an object: Ok ($false = the caller must stop before it changes anything), Status, PointId, Message.
#   taken        a recovery point was stored (PointId names it)
#   not_set_up   protection (recovery key, destination) is not set up: fall back to the older local backup
#   unavailable  the running version predates recovery points (no script in its image)
#   api_down     the api container is not running (absent, crash-looping or restarting): no recovery point could
#                be taken, and the caller must say so and ask before it goes on
#   failed       the point could not be completed; Message says why
#
# $script:PreChangeRunner takes the docker arguments and returns an object with ExitCode and Lines; tests
# replace it. Requires nothing else from the calling script.

$script:PreChangeRunner = {
    param([string[]]$DockerArgs)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        # Each line is read as it arrives, so the steps of the recovery point are shown while it is being taken.
        $lines = @(& docker @DockerArgs 2>&1 | ForEach-Object {
                $text = "$_"
                if ($text -match '"event":\s*"progress"') { Write-PreChangeProgress $text }
                $text
            })
        return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Lines = $lines }
    } finally {
        $ErrorActionPreference = $previous
    }
}

function Write-PreChangeProgress {
    param([string]$Line)
    $text = Get-PreChangeField $Line "line"
    if ($text) { Write-Host "  Safety recovery point, $text" }
}

function Get-PreChangeField {
    param([string]$Line, [string]$Key)
    if (-not $Line) { return "" }
    try {
        $object = $Line | ConvertFrom-Json -ErrorAction Stop
        $value = $object.$Key
        if ($null -ne $value) { return [string]$value }
    } catch { }
    return ""
}

function Invoke-PreChangePoint {
    param([ValidateSet("upgrade", "rollback")][string]$Reason = "upgrade")

    $ps = & $script:PreChangeRunner @("compose", "ps", "-q", "api")
    if (-not (@($ps.Lines) | Where-Object { "$_".Trim() })) {
        return [pscustomobject]@{ Ok = $true; Status = "api_down"; PointId = ""; Message = "" }
    }
    $probe = & $script:PreChangeRunner @("compose", "exec", "-T", "api", "test", "-f", "/app/scripts/pre_change_point.py")
    if ($probe.ExitCode -ne 0) {
        # A container that exists but is not running (a crash loop, a restart in progress) fails every exec;
        # that is "the api is down", not "this version has no script".
        $alive = & $script:PreChangeRunner @("compose", "exec", "-T", "api", "true")
        if ($alive.ExitCode -ne 0) {
            return [pscustomobject]@{ Ok = $true; Status = "api_down"; PointId = ""; Message = "" }
        }
        return [pscustomobject]@{ Ok = $true; Status = "unavailable"; PointId = ""; Message = "" }
    }
    $run = & $script:PreChangeRunner @("compose", "exec", "-T", "api", "python", "-I", "/app/scripts/pre_change_point.py", "--reason", $Reason)
    if ($run.ExitCode -eq 0) {
        $done = @($run.Lines) | Where-Object { $_ -match '"event":\s*"done"' } | Select-Object -Last 1
        return [pscustomobject]@{ Ok = $true; Status = "taken"; PointId = (Get-PreChangeField $done "recovery_point_id"); Message = "" }
    }
    if ($run.ExitCode -eq 3) {
        return [pscustomobject]@{ Ok = $true; Status = "not_set_up"; PointId = ""; Message = "" }
    }
    $err = @($run.Lines) | Where-Object { $_ -match '"event":\s*"error"' } | Select-Object -Last 1
    $message = Get-PreChangeField $err "message"
    # Versions 4.106.0 to 4.113.0 report "protection not set up" as a failed snapshot (exit 1). The script runs
    # inside the version being upgraded from, so its exact message is read as what it means.
    if ($message -and ($message.Contains("There is no recovery key yet.") -or $message.Contains("No backup destination is set up."))) {
        return [pscustomobject]@{ Ok = $true; Status = "not_set_up"; PointId = ""; Message = "" }
    }
    if (-not $message) { $message = "the recovery point could not be completed (exit $($run.ExitCode))" }
    return [pscustomobject]@{ Ok = $false; Status = "failed"; PointId = ""; Message = $message }
}
