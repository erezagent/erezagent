# compose-health.ps1 -- wait until the compose services are really up.
#
# PowerShell counterpart to compose-health.sh. The API answering /api/health
# says nothing about the other containers: a worker or connector that
# crash-loops after an upgrade would still leave the upgrade looking healthy.
# Wait-ComposeServices reads `docker compose ps --format json` and waits until
#   - every CORE service is running and, when it has a healthcheck, healthy;
#   - everything else (the observability stack, optional profiles) is only
#     reported: a monitoring container that cannot start on a given host must
#     not roll back an otherwise healthy upgrade.
#
# Returns $true when every core service is ready (or when the state cannot be
# read at all, which is reported and never fatal), $false when a core service
# is still not ready after the timeout.
#
# $script:ComposePsRunner is a scriptblock returning the raw `docker compose ps`
# output; tests replace it with a stub.
#
# Requires Write-Warn / Write-Fail from the calling script.

$script:ComposeHealthCoreServices = @(
    "db", "redis", "api", "worker", "connector_service", "security_service",
    "frontend", "sandbox-executor", "doc-renderer", "data-gateway", "caddy"
)

$script:ComposePsRunner = {
    # Windows PowerShell 5.1 ends a script that runs under -ErrorAction Stop with NativeCommandError when a native
    # command with a redirected error stream writes to it, so the call runs with Continue.
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        docker compose ps --format json 2>$null
    } finally {
        $ErrorActionPreference = $previous
    }
}

# Returns the services that are not ready as objects with Kind (core|optional),
# Service, State and Health, or $null when the output cannot be parsed.
function Get-ComposeServiceReport {
    param([string]$Json)

    $text = ([string]$Json).Trim()
    if (-not $text) { return $null }
    $rows = @()
    try {
        $rows = @($text | ConvertFrom-Json)
    } catch {
        try {
            foreach ($line in ($text -split "`r?`n")) {
                if ($line.Trim()) { $rows += ($line | ConvertFrom-Json) }
            }
        } catch {
            return $null
        }
    }
    $pending = @()
    foreach ($row in $rows) {
        $name = if ($row.Service) { [string]$row.Service } elseif ($row.Name) { [string]$row.Name } else { "?" }
        $state = ([string]$row.State).ToLower()
        $health = ([string]$row.Health).ToLower()
        if ($state -eq "running" -and ($health -eq "" -or $health -eq "healthy")) { continue }
        $pending += [pscustomobject]@{
            Kind    = if ($script:ComposeHealthCoreServices -contains $name) { "core" } else { "optional" }
            Service = $name
            State   = if ($state) { $state } else { "unknown" }
            Health  = if ($health) { $health } else { "-" }
        }
    }
    return , $pending
}

function Wait-ComposeServices {
    param([int]$TimeoutSeconds = 300, [int]$IntervalSeconds = 5)

    $waited = 0
    while ($true) {
        $previous = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            $raw = (& $script:ComposePsRunner) -join "`n"
        } catch {
            $raw = ""
        }
        $ErrorActionPreference = $previous
        $report = Get-ComposeServiceReport -Json $raw
        if ($null -eq $report) {
            Write-Warn "Could not read the container states from 'docker compose ps' -- skipping the per-container check."
            return $true
        }
        $core = @($report | Where-Object { $_.Kind -eq "core" })
        if ($core.Count -eq 0) {
            $optional = @($report | Where-Object { $_.Kind -eq "optional" })
            if ($optional.Count -gt 0) {
                Write-Warn "These optional containers are not running or healthy (the upgrade continues):"
                foreach ($svc in $optional) { Write-Warn "    $($svc.Service) ($($svc.State), health: $($svc.Health))" }
            }
            return $true
        }
        if ($waited -ge $TimeoutSeconds) {
            Write-Fail "These services are not running and healthy after $TimeoutSeconds seconds:"
            foreach ($svc in $core) { Write-Fail "    $($svc.Service) ($($svc.State), health: $($svc.Health))" }
            return $false
        }
        Start-Sleep -Seconds $IntervalSeconds
        $waited += $IntervalSeconds
    }
}

# Write-ApiStartProblem -- say why the api container is not starting, when its
# log holds the startup guard's own sentence ("Refusing to start: ..."). A
# crash-looping api otherwise shows only "dependency failed to start". Prints
# nothing when the log has no such sentence (a slow start logs none).
function Write-ApiStartProblem {
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $logs = (docker logs --tail 200 erezagent_api 2>&1) -join "`n"
    } catch {
        $logs = ""
    }
    $ErrorActionPreference = $previous
    $line = $logs -split "`n" | Where-Object { $_ -match "Refusing to start" } | Select-Object -Last 1
    if ($line) {
        Write-Warn ("The API reported: " + $line.Substring($line.IndexOf("Refusing to start")).Trim())
        Write-Warn "Fix this in .env, then run this script again."
    }
}
