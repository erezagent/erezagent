# compose-version.ps1 -- is the Docker Compose plugin new enough?
#
# PowerShell counterpart to compose-version.sh; the two behave the same.
#
# docker-compose.yml uses `depends_on: <service>: restart: true`, a key that
# Docker Compose 2.17.0 introduced. An older Compose rejects the file
# (`docker compose config` fails validation), which would stop an install or an
# upgrade half way. The check runs BEFORE anything is changed (install and
# upgrade) and stops with a clear message.
#
# The version is read from `docker compose version --short`. Forms such as
# 2.29.1, v2.29.1, 2.17.0-desktop.1 and 5.0.0 are accepted and compared
# numerically as major.minor.patch (2.9 is older than 2.17). A version that
# cannot be read (no output, an unknown format) warns and continues: a parsing
# problem never blocks an install. There is no bypass switch: -Force only
# overrides the free-disk check.
#
# $script:ComposeVersionRunner returns the output lines of
# `docker compose version --short`; tests replace it.
#
# Requires Write-Warn from the calling script.

$script:ComposeMinVersion = "2.17.0"
$script:ComposeVersionFound = ""
$script:ComposeVersionFailMessage = ""

$script:ComposeVersionRunner = {
    # Windows PowerShell 5.1 ends a script that runs under -ErrorAction Stop with NativeCommandError when a native
    # command with a redirected error stream writes to it, so the call runs with Continue.
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        docker compose version --short 2>$null
    } finally {
        $ErrorActionPreference = $previous
    }
}

# ConvertTo-ComposeVersionTriplet <text>
# Returns @(major, minor, patch) as [long] (patch 0 when the text has none), or
# $null when the text does not start with a version.
function ConvertTo-ComposeVersionTriplet {
    param([string]$Text)
    if ($Text -match '^\s*[vV]?(\d{1,9})\.(\d{1,9})(?:\.(\d{1,9}))?') {
        $patch = if ($Matches[3]) { [long]$Matches[3] } else { [long]0 }
        return @([long]$Matches[1], [long]$Matches[2], $patch)
    }
    return $null
}

# Test-ComposeVersion
# Returns $true when Compose is at least $script:ComposeMinVersion or its
# version cannot be read (a warning is written in that case). Returns $false
# with $script:ComposeVersionFailMessage set when it is older; the caller
# prints the message and stops BEFORE changing anything.
function Test-ComposeVersion {
    $script:ComposeVersionFound = ""
    $script:ComposeVersionFailMessage = ""
    $raw = ""
    try {
        $lines = @(& $script:ComposeVersionRunner)
        $first = $lines | Where-Object { "$_".Trim() } | Select-Object -First 1
        if ($null -ne $first) { $raw = "$first".Trim() }
    } catch {
        $raw = ""
    }
    $have = ConvertTo-ComposeVersionTriplet $raw
    if ($null -eq $have) {
        $got = if ($raw) { " (got '$raw')" } else { "" }
        Write-Warn "Could not read the Docker Compose version$got; continuing. Docker Compose $($script:ComposeMinVersion) or newer is required."
        return $true
    }
    $script:ComposeVersionFound = "$($have[0]).$($have[1]).$($have[2])"
    $need = ConvertTo-ComposeVersionTriplet $script:ComposeMinVersion
    for ($i = 0; $i -lt 3; $i++) {
        if ($have[$i] -gt $need[$i]) { return $true }
        if ($have[$i] -lt $need[$i]) {
            $script:ComposeVersionFailMessage = "Docker Compose $($script:ComposeMinVersion) or newer is required (found $($script:ComposeVersionFound)). Update Docker Desktop or the docker-compose-plugin package. Nothing was changed."
            return $false
        }
    }
    return $true
}
