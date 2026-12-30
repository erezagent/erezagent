# erezagent-host.ps1 -- keeps ErezAgent running on Windows, where it lives in the WSL 2 distribution "ErezAgent".
#
# The installer copies this file and wsl-run.ps1 to %ProgramData%\ErezAgent\bin. It also works from the release folder
# (installer\windows), where it finds wsl-run.ps1 in installer\lib.
#
# Usage: erezagent-host.ps1 <action> [options]
#   register [-Distribution ErezAgent] [-LinuxDir /opt/erezagent] [-Expose:$true|$false] [-PublicNetworks:$true|$false]
#            ErezAgent starts with Windows: one scheduled task "ErezAgent", started at system start and at sign-in, run
#            as the installing account without a stored password (S4U), with the highest privileges.
#   unregister   removes the task, the port forwarding and the firewall rules this script made (only its own).
#   run          what the task runs: starts the distribution and keeps it running, waits for Docker, refreshes the
#                port forwarding, and starts the distribution again when it ends.
#   refresh      port forwarding of 80 and 443 for other devices (when on) and the bridge to a local AI server on Windows.
#   status       read only: the distribution, Docker, the services, the task, the ports, the last line of host.log.
#   start | stop | restart
#   expose on|off [-PublicNetworks:$true|$false]
# Exit code: 0 done, 1 not done (the reason is printed in one plain sentence).
#
# Every action except status changes Windows and needs an administrator window and the Windows account that installed
# ErezAgent. No value of the installation's .env file is ever printed or written to the log: only key names and ports.
#
# Tests dot-source this file (nothing runs then) and replace the $script:Host* hooks and $script:WslRunner.

[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$Action = "",
    [Parameter(Position = 1)][string]$Value = "",
    [string]$Distribution = "",
    [string]$LinuxDir = "",
    [object]$Expose = $null,
    [object]$PublicNetworks = $null
)

# The product name the messages show: brand.ps1 beside this file in %ProgramData%\ErezAgent\bin (with the brand.env the
# installer copied there), or installer\lib\brand.ps1 in the release folder.
$script:HostBrandPath = Join-Path $PSScriptRoot "brand.ps1"
if (-not (Test-Path -LiteralPath $script:HostBrandPath -PathType Leaf)) { $script:HostBrandPath = Join-Path (Split-Path $PSScriptRoot -Parent) "lib\brand.ps1" }
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath $script:HostBrandPath -PathType Leaf) { . $script:HostBrandPath } else { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

$script:HostTaskName = "ErezAgent"
$script:HostRuleGroup = "ErezAgent"
$script:HostRuleDescription = "Created by $($script:BrandName). Removed by erezagent-host.ps1 unregister."
$script:HostPortsRuleName = "ErezAgent-Ports"
$script:HostBridgeRulePrefix = "ErezAgent-LocalAI-"
$script:HostMutexName = "Global\ErezAgentHost"
$script:HostDataRoot = if ($env:ProgramData) { Join-Path $env:ProgramData "ErezAgent" } else { "" }
$script:HostLogLimitBytes = 512KB
$script:HostDockerWaitSeconds = 300
$script:HostHealthWaitSeconds = 600
$script:HostWatchSeconds = 15
# Outer cycles of `run`; 0 is without end. Tests set a number.
$script:HostRunMaxCycles = 0
# Keys of features that no longer exist: their address is never bridged.
$script:HostIgnoredKeys = @("OBSIDIAN_API_URL")
# The port a key uses when its address names none.
$script:HostDefaultPorts = @{ OLLAMA_BASE_URL = 11434; OLLAMA_ENDPOINT = 11434; VOICEBOX_API_URL = 17493 }

# Beside this file in %ProgramData%\ErezAgent\bin; in the release folder it is in installer\lib.
$script:HostHelperPath = Join-Path $PSScriptRoot "wsl-run.ps1"
if (-not (Test-Path -LiteralPath $script:HostHelperPath -PathType Leaf)) { $script:HostHelperPath = Join-Path (Split-Path $PSScriptRoot -Parent) "lib\wsl-run.ps1" }
# Also when the installer runs this script in its own window: its Invoke-Wsl looks up $script:WslRunner in this script's
# scope, where it does not exist until the helper is loaded here.
if (-not (Get-Command Invoke-Wsl -ErrorAction SilentlyContinue) -or $null -eq $script:WslRunner) { . $script:HostHelperPath }

# -- Hooks (tests replace them) ------------------------------------------------

$script:HostIsElevated = {
    $principal = New-Object System.Security.Principal.WindowsPrincipal([System.Security.Principal.WindowsIdentity]::GetCurrent())
    return [bool]$principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
}

$script:HostCurrentAccount = { return [string][System.Security.Principal.WindowsIdentity]::GetCurrent().Name }

$script:HostIsServer = {
    try { return ([int](Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).ProductType -ne 1) } catch { return $false }
}

$script:HostBootTime = {
    # Digits only: PowerShell 7 would read an ISO date in JSON back as a date, not as the same text.
    try { return (Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).LastBootUpTime.ToUniversalTime().ToString("yyyyMMddHHmmss") } catch { return "" }
}

$script:HostSleep = { param([int]$Seconds) Start-Sleep -Seconds $Seconds }

$script:HostNow = { return (Get-Date).ToUniversalTime() }

# Runs netsh or icacls. Returns @{ ExitCode; Text }.
$script:HostNative = {
    param([string]$Program, [string[]]$Arguments)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $text = (& $Program @Arguments 2>&1 | Out-String).Trim()
        $code = $LASTEXITCODE
    } catch {
        $text = "$($_.Exception.Message)"
        $code = 1
    } finally {
        $ErrorActionPreference = $previous
    }
    return [pscustomobject]@{ ExitCode = $code; Text = $text }
}

# The port forwarding entries Windows has, read from the registry (the same in every language of Windows).
$script:HostPortProxyRead = {
    $entries = @()
    $key = $null
    try {
        $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryView]::Registry64)
        $key = $base.OpenSubKey("SYSTEM\CurrentControlSet\Services\PortProxy\v4tov4\tcp")
        if ($null -ne $key) {
            foreach ($name in $key.GetValueNames()) {
                $listen = "$name" -split "/"
                $connect = "$($key.GetValue($name))" -split "/"
                if ($listen.Count -ne 2 -or $connect.Count -ne 2) { continue }
                $entries += [pscustomobject]@{ ListenAddress = $listen[0]; ListenPort = [int]$listen[1]; ConnectAddress = $connect[0]; ConnectPort = [int]$connect[1] }
            }
        }
    } catch { } finally { if ($null -ne $key) { $key.Dispose() } }
    return $entries
}

# The IPv4 addresses of this computer.
$script:HostLocalAddresses = {
    try { return @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop | ForEach-Object { [string]$_.IPAddress }) } catch { return @() }
}

# The local addresses a program listens on for one TCP port.
$script:HostListeners = {
    param([int]$Port)
    try { return @(Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction Stop | ForEach-Object { [string]$_.LocalAddress }) } catch { return @() }
}

# Port forwarding needs the IP Helper service of Windows. Returns "" or one sentence.
$script:HostEnsureIpHelper = {
    try {
        $service = Get-Service -Name "iphlpsvc" -ErrorAction Stop
        if ($service.Status -eq "Running") { return "" }
        if ("$($service.StartType)" -eq "Disabled") { return "The Windows service IP Helper is turned off, so other devices cannot reach $($script:BrandName). Set it to start automatically in Services and run this again." }
        Start-Service -Name "iphlpsvc" -ErrorAction Stop
        return ""
    } catch {
        return "The Windows service IP Helper could not be started, so other devices may not reach $($script:BrandName)."
    }
}

# The category (Public, Private, DomainAuthenticated) of each network this computer is on.
$script:HostNetworkCategories = {
    try { return @(Get-NetConnectionProfile -ErrorAction Stop | ForEach-Object { "$($_.NetworkCategory)" }) } catch { return @() }
}

# Starts the process that keeps the distribution running.
$script:HostHoldStarter = {
    param([string]$Distribution)
    $exe = Get-WslExePath
    if (-not $exe) { return $null }
    $start = New-Object System.Diagnostics.ProcessStartInfo
    $start.FileName = $exe
    $start.Arguments = "--distribution $Distribution --user root --exec /bin/sleep infinity"
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    return [System.Diagnostics.Process]::Start($start)
}

# Starts `run` in the background when there is no task (used by `start`).
$script:HostStartDetached = {
    param([string]$Script)
    $arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Script`" run"
    Start-Process -FilePath (Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe") -ArgumentList $arguments -WindowStyle Hidden | Out-Null
}

# -- Small helpers -------------------------------------------------------------

function Write-HostMessage {
    param([string]$Text, [string]$Kind = "info")
    $color = switch ($Kind) { "ok" { "Green" } "warn" { "Yellow" } "error" { "Red" } default { "Gray" } }
    Write-Host $Text -ForegroundColor $color
}

function Get-HostPath {
    param([string]$Name)
    return (Join-Path $script:HostDataRoot $Name)
}

function Write-HostLog {
    param([string]$Text)
    try {
        $folder = Get-HostPath "logs"
        if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Force -Path $folder | Out-Null }
        $file = Join-Path $folder "host.log"
        if ((Test-Path -LiteralPath $file) -and (Get-Item -LiteralPath $file).Length -gt $script:HostLogLimitBytes) {
            Move-Item -LiteralPath $file -Destination (Join-Path $folder "host.log.1") -Force
        }
        $stamp = (& $script:HostNow).ToString("yyyy-MM-ddTHH:mm:ssZ")
        [System.IO.File]::AppendAllText($file, "$stamp $Text`r`n", (New-Object System.Text.UTF8Encoding($false)))
    } catch { }
}

function Get-HostLastLogLine {
    $file = Join-Path (Get-HostPath "logs") "host.log"
    if (-not (Test-Path -LiteralPath $file)) { return "" }
    $last = Get-Content -LiteralPath $file -Tail 1 -ErrorAction SilentlyContinue
    return [string]$last
}

function Read-HostJson {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    try { return (ConvertFrom-Json ([System.IO.File]::ReadAllText($Path))) } catch { return $null }
}

function Write-HostJson {
    param([string]$Path, $Data)
    $folder = Split-Path $Path -Parent
    if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Force -Path $folder | Out-Null }
    $temporary = "$Path.tmp"
    [System.IO.File]::WriteAllText($temporary, (ConvertTo-Json -InputObject $Data -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
    Move-Item -LiteralPath $temporary -Destination $Path -Force
}

# $true, $false or $null for a value given as a switch, a bool or a word (on/off, yes/no, true/false, 1/0).
function ConvertTo-HostBool {
    param($Value)
    if ($null -eq $Value) { return $null }
    if ($Value -is [bool]) { return $Value }
    if ($Value -is [System.Management.Automation.SwitchParameter]) { return [bool]$Value }
    $word = "$Value".Trim().TrimStart('$').ToLowerInvariant()
    if (@("on", "yes", "true", "1", "y") -contains $word) { return $true }
    if (@("off", "no", "false", "0", "n") -contains $word) { return $false }
    return $null
}

function Get-HostProperty {
    param($Object, [string]$Name, $Default = $null)
    if ($null -eq $Object) { return $Default }
    $property = $Object.PSObject.Properties[$Name]
    if ($null -eq $property -or $null -eq $property.Value -or "$($property.Value)" -eq "") { return $Default }
    return $property.Value
}

# -- Installation, settings and state ------------------------------------------

function Read-InstallLocation { return (Read-HostJson (Get-HostPath "install-location.json")) }

# The settings of the host script, with defaults for what is not saved yet.
function Get-HostSettings {
    $saved = Read-HostJson (Get-HostPath "host-settings.json")
    $location = Read-InstallLocation
    $exposeSaved = Get-HostProperty $saved "expose"
    $publicSaved = Get-HostProperty $saved "publicNetworks"
    return [pscustomobject][ordered]@{
        distribution = [string](Get-HostProperty $saved "distribution" (Get-HostProperty $location "distribution" "ErezAgent"))
        linuxDir = [string](Get-HostProperty $saved "linuxDir" (Get-HostProperty $location "linuxDir" "/opt/erezagent"))
        expose = if ($null -ne $exposeSaved) { [bool]$exposeSaved } else { $true }
        # Servers keep their network and are often on a network Windows calls Public; a laptop moves between networks.
        publicNetworks = if ($null -ne $publicSaved) { [bool]$publicSaved } else { [bool](& $script:HostIsServer) }
    }
}

function Save-HostSettings {
    param($Settings)
    Write-HostJson (Get-HostPath "host-settings.json") $Settings
}

function Get-HostState {
    $saved = Read-HostJson (Get-HostPath "host-state.json")
    $state = @{ proxies = @(); rules = @{}; address = "" }
    if ($null -ne $saved) {
        $state.proxies = @(Get-HostProperty $saved "proxies" @() | ForEach-Object { [pscustomobject]@{ listenAddress = [string]$_.listenAddress; listenPort = [int]$_.listenPort } })
        $rules = Get-HostProperty $saved "rules"
        if ($null -ne $rules) { foreach ($p in $rules.PSObject.Properties) { $state.rules[$p.Name] = [string]$p.Value } }
        $state.address = [string](Get-HostProperty $saved "address" "")
    }
    return $state
}

function Save-HostState {
    param([hashtable]$State)
    Write-HostJson (Get-HostPath "host-state.json") ([ordered]@{ proxies = @($State.proxies); rules = $State.rules; address = $State.address })
}

function Test-HostName {
    param([string]$Distribution, [string]$LinuxDir)
    if ($Distribution -notmatch '^[A-Za-z0-9._-]+$') { return "The distribution name '$Distribution' is not valid." }
    if ($LinuxDir -notmatch '^/[A-Za-z0-9._/-]+$') { return "The folder '$LinuxDir' is not a valid Linux folder." }
    return ""
}

# "" when this window may change ErezAgent; otherwise the one sentence that says why not.
function Test-HostMayChange {
    $location = Read-InstallLocation
    if ($null -eq $location) {
        return "$($script:BrandName) is not installed on this computer yet. Run the installer first."
    }
    $owner = [string](Get-HostProperty $location "account" "")
    $current = [string](& $script:HostCurrentAccount)
    if ($owner -and $current -and ($owner -ne $current)) {
        return "$($script:BrandName) on this computer was installed by $owner. Sign in as that account to upgrade or change it."
    }
    if (-not (& $script:HostIsElevated)) {
        return "This needs an administrator window. Right-click Windows PowerShell, choose Run as administrator, and run the same command again."
    }
    return ""
}

# -- The distribution ----------------------------------------------------------

function Get-RunningDistributions {
    $answer = Invoke-Wsl -Arguments @("--list", "--running", "--quiet") -TimeoutSeconds 30
    if ($answer.ExitCode -ne 0) { return @() }
    return @($answer.Output -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}

function Test-DistributionRunning {
    param([string]$Distribution)
    return (@(Get-RunningDistributions) -contains $Distribution)
}

function Test-DockerActive {
    param([string]$Distribution)
    $answer = Invoke-WslCommand -Distribution $Distribution -User "root" -Command @("systemctl", "is-active", "docker") -TimeoutSeconds 30
    return ($answer.ExitCode -eq 0 -and $answer.Output.Trim() -eq "active")
}

function Wait-DockerActive {
    param([string]$Distribution, [int]$Seconds = $script:HostDockerWaitSeconds)
    $waited = 0
    while ($true) {
        if (Test-DockerActive -Distribution $Distribution) { return $waited }
        if ($waited -ge $Seconds) { return -1 }
        & $script:HostSleep 3
        $waited += 3
    }
}

# Address, prefix, gateway and networking mode of the distribution.
function Get-DistributionNetwork {
    param([string]$Distribution)
    $network = [ordered]@{ Mode = ""; Address = ""; Prefix = 0; Gateway = ""; Subnet = "" }
    $answer = Invoke-WslCommand -Distribution $Distribution -User "root" -TimeoutSeconds 60 -Command @("/bin/sh", "-c", "wslinfo --networking-mode 2>/dev/null; echo; ip -4 -o addr show dev eth0 2>/dev/null; ip -4 route show default 2>/dev/null")
    foreach ($line in @($answer.Output -split "`n")) {
        $text = $line.Trim()
        if ($text -match '^(nat|mirrored|virtioproxy|bridged|none)$') { $network.Mode = $Matches[1] }
        elseif (-not $network.Address -and $text -match '\binet (\d{1,3}(?:\.\d{1,3}){3})/(\d{1,2})\b') { $network.Address = $Matches[1]; $network.Prefix = [int]$Matches[2] }
        elseif (-not $network.Gateway -and $text -match '^default via (\d{1,3}(?:\.\d{1,3}){3})\b') { $network.Gateway = $Matches[1] }
    }
    if (-not $network.Mode -and $network.Address) { $network.Mode = "nat" }
    if ($network.Address -and $network.Prefix -ge 1 -and $network.Prefix -le 32) {
        $network.Subnet = (Get-HostSubnet -Address $network.Address -Prefix $network.Prefix)
    }
    return [pscustomobject]$network
}

function Get-HostSubnet {
    param([string]$Address, [int]$Prefix)
    $bytes = ([System.Net.IPAddress]::Parse($Address)).GetAddressBytes()
    [Array]::Reverse($bytes)
    $value = [BitConverter]::ToUInt32($bytes, 0)
    $all = [uint64]4294967295
    $mask = [uint64](($all -shl (32 - $Prefix)) -band $all)
    $network = [BitConverter]::GetBytes([uint32]([uint64]$value -band $mask))
    [Array]::Reverse($network)
    return ("{0}/{1}" -f ([System.Net.IPAddress]::new($network)).ToString(), $Prefix)
}

# The ports of programs on Windows that ErezAgent's .env reaches through host.docker.internal. The .env is read inside
# the distribution and only key names and ports come out of it. Returns @{ Ports = @(@{ Key; Port }); Notes = @() }.
$script:HostBridgeScript = @'
f="$1"
[ -r "$f" ] || exit 3
exec awk '
BEGIN { q = sprintf("%c", 39) }
/^[ \t]*#/ { next }
{
  line = $0; sub(/\r$/, "", line)
  i = index(line, "="); if (i == 0) next
  key = substr(line, 1, i - 1)
  sub(/^[ \t]*export[ \t]+/, "", key); gsub(/[ \t]/, "", key)
  if (key !~ /^[A-Za-z_][A-Za-z0-9_]*$/) next
  val = tolower(substr(line, i + 1))
  gsub(/"/, "", val); gsub(q, "", val)
  p = index(val, "host.docker.internal"); if (p == 0) next
  rest = substr(val, p + 20)
  port = ""
  if (substr(rest, 1, 1) == ":") { rest = substr(rest, 2); if (match(rest, /^[0-9]+/)) port = substr(rest, 1, RLENGTH) }
  print key " " port
}' "$f"
'@

function Get-BridgePorts {
    param([string]$Distribution, [string]$LinuxDir)
    $result = @{ Ports = @(); Notes = @(); Read = $false }
    $answer = Invoke-WslCommand -Distribution $Distribution -User "root" -TimeoutSeconds 60 -Command @("/bin/sh", "-s", "--", "$LinuxDir/.env") -InputText $script:HostBridgeScript
    if ($answer.ExitCode -ne 0) {
        $result.Notes += "The settings file of the installation could not be read, so no local AI bridge was set up."
        return $result
    }
    $result.Read = $true
    $seen = @{}
    foreach ($line in @($answer.Output -split "`n")) {
        $parts = @($line.Trim() -split '\s+')
        $key = $parts[0]
        if ($key -notmatch '^[A-Za-z_][A-Za-z0-9_]*$') { continue }
        if ($script:HostIgnoredKeys -contains $key) { continue }
        $port = 0
        if ($parts.Count -ge 2 -and $parts[1] -match '^\d{1,5}$') { $port = [int]$parts[1] }
        elseif ($script:HostDefaultPorts.ContainsKey($key)) { $port = [int]$script:HostDefaultPorts[$key] }
        if ($port -lt 1 -or $port -gt 65535) {
            $result.Notes += "$key names host.docker.internal without a port, so it is not bridged."
            continue
        }
        if ($port -eq 80 -or $port -eq 443) {
            $result.Notes += "$key uses port $port, which $($script:BrandName) itself uses, so it is not bridged."
            continue
        }
        if ($seen.ContainsKey($port)) { continue }
        $seen[$port] = $true
        $result.Ports += [pscustomobject]@{ Key = $key; Port = $port }
    }
    return $result
}

# -- Port forwarding and firewall ----------------------------------------------

function Get-ProxyKey { param([string]$Address, [int]$Port) return "$Address/$Port" }

# Makes the port forwarding entries of this script equal to $Desired (each @{ ListenAddress; ListenPort; ConnectAddress;
# ConnectPort }). Ours: 0.0.0.0:80 and 0.0.0.0:443, and every entry recorded in the state. Others are never touched.
function Set-HostPortProxies {
    param([hashtable]$State, [object[]]$Desired)
    $messages = @()
    $current = @(& $script:HostPortProxyRead)
    $ours = @{}
    foreach ($port in 80, 443) { $ours[(Get-ProxyKey "0.0.0.0" $port)] = $true }
    foreach ($entry in @($State.proxies)) { $ours[(Get-ProxyKey $entry.listenAddress $entry.listenPort)] = $true }
    $want = @{}
    foreach ($entry in @($Desired)) { $want[(Get-ProxyKey $entry.ListenAddress $entry.ListenPort)] = $entry }

    foreach ($entry in $current) {
        $key = Get-ProxyKey $entry.ListenAddress $entry.ListenPort
        if (-not $ours.ContainsKey($key)) { continue }
        $target = $want[$key]
        if ($null -ne $target -and $target.ConnectAddress -eq $entry.ConnectAddress -and [int]$target.ConnectPort -eq [int]$entry.ConnectPort) { continue }
        $null = & $script:HostNative "netsh" @("interface", "portproxy", "delete", "v4tov4", "listenaddress=$($entry.ListenAddress)", "listenport=$($entry.ListenPort)")
    }
    $present = @{}
    foreach ($entry in @(& $script:HostPortProxyRead)) { $present[(Get-ProxyKey $entry.ListenAddress $entry.ListenPort)] = $entry }
    $recorded = @()
    foreach ($key in $want.Keys) {
        $target = $want[$key]
        $have = $present[$key]
        if ($null -eq $have -or $have.ConnectAddress -ne $target.ConnectAddress -or [int]$have.ConnectPort -ne [int]$target.ConnectPort) {
            $answer = & $script:HostNative "netsh" @("interface", "portproxy", "add", "v4tov4", "listenaddress=$($target.ListenAddress)", "listenport=$($target.ListenPort)", "connectaddress=$($target.ConnectAddress)", "connectport=$($target.ConnectPort)")
            if ($answer.ExitCode -ne 0) {
                $messages += "Windows did not accept the port forwarding of port $($target.ListenPort)."
                continue
            }
        }
        $recorded += [pscustomobject]@{ listenAddress = [string]$target.ListenAddress; listenPort = [int]$target.ListenPort }
    }
    $State.proxies = @($recorded | Sort-Object listenAddress, listenPort)
    return $messages
}

# Creates the inbound rule $Name as described, replaces it when it differs, and records what it is.
function Set-HostFirewallRule {
    param([hashtable]$State, [string]$Name, [string]$DisplayName, [string[]]$Ports, [string[]]$Profiles, [string]$LocalAddress = "Any", [string]$RemoteAddress = "Any")
    $fingerprint = "tcp " + ($Ports -join ",") + " profiles=" + ($Profiles -join ",") + " local=" + $LocalAddress + " remote=" + $RemoteAddress
    $existing = @(Get-NetFirewallRule -Name $Name -ErrorAction SilentlyContinue)
    if ($existing.Count -gt 0 -and $State.rules[$Name] -eq $fingerprint) { return "" }
    try {
        if ($existing.Count -gt 0) { Remove-NetFirewallRule -Name $Name -ErrorAction Stop }
        New-NetFirewallRule -Name $Name -DisplayName $DisplayName -Group $script:HostRuleGroup -Description $script:HostRuleDescription `
            -Direction Inbound -Protocol TCP -LocalPort $Ports -LocalAddress $LocalAddress -RemoteAddress $RemoteAddress `
            -Profile $Profiles -Action Allow -ErrorAction Stop | Out-Null
        $State.rules[$Name] = $fingerprint
        return ""
    } catch {
        $State.rules.Remove($Name)
        return "Windows Firewall did not accept the rule '$DisplayName'."
    }
}

function Remove-HostFirewallRule {
    param([hashtable]$State, [string]$Name)
    if (@(Get-NetFirewallRule -Name $Name -ErrorAction SilentlyContinue).Count -gt 0) {
        Remove-NetFirewallRule -Name $Name -ErrorAction SilentlyContinue
    }
    $State.rules.Remove($Name)
}

function Get-ExposeProfiles {
    param($Settings)
    if ($Settings.publicNetworks) { return @("Domain", "Private", "Public") }
    return @("Domain", "Private")
}

# Brings the port forwarding and the firewall rules in line with the settings and the distribution's address now.
# Returns @{ Ok; Messages; Address; Exposed; BridgePorts; Mode }.
function Invoke-HostRefresh {
    $settings = Get-HostSettings
    $state = Get-HostState
    $messages = @()
    $network = Get-DistributionNetwork -Distribution $settings.distribution
    $result = [ordered]@{ Ok = $true; Messages = @(); Address = $network.Address; Exposed = $false; BridgePorts = @(); Mode = $network.Mode }
    $desired = @()
    $bridgeRules = @()
    $mirrored = ($network.Mode -and $network.Mode -ne "nat")

    if ($mirrored) {
        $messages += "WSL on this computer uses the '$($network.Mode)' network mode, so $($script:BrandName) does not set up port forwarding. Other devices and a local AI server are reached without it, or not at all, depending on that mode."
    } elseif (-not $network.Address) {
        $result.Ok = $false
        $messages += "The address of the $($script:BrandName) distribution could not be read, so the port forwarding was left as it was."
        $result.Messages = $messages
        return [pscustomobject]$result
    } elseif ($settings.expose) {
        foreach ($port in 80, 443) { $desired += [pscustomobject]@{ ListenAddress = "0.0.0.0"; ListenPort = $port; ConnectAddress = $network.Address; ConnectPort = $port } }
    }

    # The bridge to programs on Windows (a local AI server) that the installation reaches as host.docker.internal.
    if (-not $mirrored) {
        $bridge = Get-BridgePorts -Distribution $settings.distribution -LinuxDir $settings.linuxDir
        $messages += $bridge.Notes
        if ($bridge.Ports.Count -gt 0) {
            $local = @(& $script:HostLocalAddresses)
            if (-not $network.Gateway -or -not $network.Subnet -or ($local -notcontains $network.Gateway)) {
                $messages += "The address of Windows on the WSL network could not be found, so a local AI server on Windows is not bridged."
            } else {
                $recorded = @{}
                foreach ($entry in @($state.proxies)) { $recorded[(Get-ProxyKey $entry.listenAddress $entry.listenPort)] = $true }
                foreach ($item in $bridge.Ports) {
                    $listeners = @(& $script:HostListeners $item.Port)
                    $own = $recorded.ContainsKey((Get-ProxyKey $network.Gateway $item.Port))
                    $direct = (-not $own) -and (@($listeners | Where-Object { $_ -eq "0.0.0.0" -or $_ -eq "::" -or $_ -eq $network.Gateway }).Count -gt 0)
                    if (-not $direct) {
                        $desired += [pscustomobject]@{ ListenAddress = $network.Gateway; ListenPort = $item.Port; ConnectAddress = "127.0.0.1"; ConnectPort = $item.Port }
                    }
                    $bridgeRules += $item.Port
                    $result.BridgePorts += $item.Port
                }
            }
        }
    }

    if ($desired.Count -gt 0) {
        $problem = & $script:HostEnsureIpHelper
        if ($problem) { $messages += $problem; $result.Ok = $false }
    }
    $proxyMessages = @(Set-HostPortProxies -State $state -Desired $desired)
    if ($proxyMessages.Count -gt 0) { $messages += $proxyMessages; $result.Ok = $false }

    if ($settings.expose) {
        $problem = Set-HostFirewallRule -State $state -Name $script:HostPortsRuleName -DisplayName "$($script:BrandName) (80, 443)" -Ports @("80", "443") -Profiles (Get-ExposeProfiles $settings)
        if ($problem) { $messages += $problem; $result.Ok = $false } else { $result.Exposed = $true }
    } else {
        Remove-HostFirewallRule -State $state -Name $script:HostPortsRuleName
    }
    foreach ($port in $bridgeRules) {
        $problem = Set-HostFirewallRule -State $state -Name "$($script:HostBridgeRulePrefix)$port" -DisplayName "$($script:BrandName) local AI bridge ($port)" -Ports @("$port") -Profiles @("Any") -LocalAddress $network.Gateway -RemoteAddress $network.Subnet
        if ($problem) { $messages += $problem; $result.Ok = $false }
    }
    foreach ($name in @($state.rules.Keys)) {
        if ($name -like "$($script:HostBridgeRulePrefix)*" -and $bridgeRules -notcontains [int]($name.Substring($script:HostBridgeRulePrefix.Length))) {
            Remove-HostFirewallRule -State $state -Name $name
        }
    }
    $state.address = $network.Address
    Save-HostState $state
    $result.Messages = $messages
    return [pscustomobject]$result
}

function Format-RefreshLine {
    param($Refresh, $Settings)
    $parts = @("address " + $(if ($Refresh.Address) { $Refresh.Address } else { "unknown" }))
    if ($Settings.expose) { $parts += "ports 80 and 443 open to other devices (" + ((Get-ExposeProfiles $Settings) -join ", ") + " networks)" }
    else { $parts += "ports 80 and 443 only on this computer" }
    if (@($Refresh.BridgePorts).Count -gt 0) { $parts += "local AI bridge " + (@($Refresh.BridgePorts) -join ", ") }
    return ($parts -join "; ")
}

# -- The scheduled task --------------------------------------------------------

function Get-HostTask {
    try { return (Get-ScheduledTask -TaskName $script:HostTaskName -ErrorAction Stop) } catch { return $null }
}

function Get-HostBinScript { return (Join-Path (Get-HostPath "bin") "erezagent-host.ps1") }

# Copies this script and wsl-run.ps1 into %ProgramData%\ErezAgent\bin when it runs from somewhere else, and lets only
# Administrators and SYSTEM change that folder: the task runs what is there with the highest privileges.
function Install-HostFiles {
    $bin = Get-HostPath "bin"
    if (-not (Test-Path -LiteralPath $bin)) { New-Item -ItemType Directory -Force -Path $bin | Out-Null }
    $self = $PSCommandPath
    if (-not $self) { $self = Join-Path $PSScriptRoot "erezagent-host.ps1" }
    $here = (Resolve-Path -LiteralPath (Split-Path $self -Parent)).Path.TrimEnd("\")
    $there = (Resolve-Path -LiteralPath $bin).Path.TrimEnd("\")
    if ($here -ne $there) {
        Copy-Item -LiteralPath $self -Destination (Join-Path $bin "erezagent-host.ps1") -Force
        Copy-Item -LiteralPath $script:HostHelperPath -Destination (Join-Path $bin "wsl-run.ps1") -Force
        if (Test-Path -LiteralPath $script:HostBrandPath -PathType Leaf) { Copy-Item -LiteralPath $script:HostBrandPath -Destination (Join-Path $bin "brand.ps1") -Force }
        if ($script:BrandFile -and (Test-Path -LiteralPath $script:BrandFile -PathType Leaf) -and (Split-Path $script:BrandFile -Parent).TrimEnd("\") -ne $there) {
            Copy-Item -LiteralPath $script:BrandFile -Destination (Join-Path $bin "brand.env") -Force
        }
    }
    foreach ($folder in @($bin, (Get-HostPath "logs"))) {
        if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Force -Path $folder | Out-Null }
        # SYSTEM and Administrators full control, Users read; nothing inherited; owner Administrators. The grants go on the
        # folder only (on a file they are refused after /inheritance:r, which leaves a file nobody can open); the files
        # inside are reset to inherit them.
        $null = & $script:HostNative "icacls" @($folder, "/inheritance:r", "/grant:r", "*S-1-5-18:(OI)(CI)F", "*S-1-5-32-544:(OI)(CI)F", "*S-1-5-32-545:(OI)(CI)RX", "/C", "/Q")
        if (@(Get-ChildItem -LiteralPath $folder -Force -ErrorAction SilentlyContinue).Count -gt 0) { $null = & $script:HostNative "icacls" @((Join-Path $folder "*"), "/reset", "/T", "/C", "/Q") }
        $null = & $script:HostNative "icacls" @($folder, "/setowner", "*S-1-5-32-544", "/T", "/C", "/Q")
    }
}

function Register-HostTask {
    param([string]$Account)
    $script = Get-HostBinScript
    $powershell = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"
    $action = New-ScheduledTaskAction -Execute $powershell -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$script`" run"
    $triggers = @((New-ScheduledTaskTrigger -AtStartup), (New-ScheduledTaskTrigger -AtLogOn -User $Account))
    $settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1) `
        -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -DontStopOnIdleEnd -MultipleInstances IgnoreNew
    # S4U: Windows keeps no password for the task, and it still runs with nobody signed in.
    $principal = New-ScheduledTaskPrincipal -UserId $Account -LogonType S4U -RunLevel Highest
    try {
        Register-ScheduledTask -TaskName $script:HostTaskName -TaskPath "\" -Action $action -Trigger $triggers -Settings $settings -Principal $principal `
            -Description "Starts $($script:BrandName) when Windows starts and keeps it running." -Force -ErrorAction Stop | Out-Null
    } catch {
        return "Windows did not accept the start-up task: $($_.Exception.Message)"
    }
    # A registration that failed can still return without an error: the task is read back.
    $task = Get-HostTask
    if ($null -eq $task) { return "Windows did not keep the start-up task, so $($script:BrandName) will not start with Windows." }
    $logon = "$(Get-HostProperty $task.Principal 'LogonType' '')"
    $user = "$(Get-HostProperty $task.Principal 'UserId' '')"
    $first = @($task.Actions) | Select-Object -First 1
    $arguments = "$(Get-HostProperty $first 'Arguments' '')"
    $accountName = ($Account -split '\\')[-1]
    if ($logon -ne "S4U" -or -not $user -or ($user -ne $Account -and $user -ne $accountName) -or $arguments -notlike "*erezagent-host.ps1*run") {
        return "Windows registered the start-up task differently than asked, so $($script:BrandName) may not start with Windows."
    }
    return ""
}

# -- Docker compose inside the distribution ------------------------------------

function Invoke-Compose {
    param($Settings, [string[]]$Arguments, [int]$TimeoutSeconds = 300)
    return (Invoke-WslCommand -Distribution $Settings.distribution -User "root" -WorkingDirectory $Settings.linuxDir -Command (@("docker", "compose") + $Arguments) -TimeoutSeconds $TimeoutSeconds)
}

# @{ Total; Running; Healthy; Starting; Unhealthy; Stopped; Read }
function Get-ServiceHealth {
    param($Settings)
    $summary = [ordered]@{ Total = 0; Running = 0; Healthy = 0; Starting = 0; Unhealthy = 0; Stopped = 0; Read = $false }
    $answer = Invoke-Compose -Settings $Settings -Arguments @("ps", "--all", "--format", "json") -TimeoutSeconds 60
    if ($answer.ExitCode -ne 0) { return [pscustomobject]$summary }
    $summary.Read = $true
    $text = $answer.Output.Trim()
    $items = @()
    try {
        if ($text.StartsWith("[")) { $items = @(ConvertFrom-Json $text) }
        else { $items = @($text -split "`n" | Where-Object { $_.Trim() } | ForEach-Object { ConvertFrom-Json $_ }) }
    } catch { $summary.Read = $false; return [pscustomobject]$summary }
    foreach ($item in $items) {
        if ($null -eq $item) { continue }
        $summary.Total++
        $stateValue = "$(Get-HostProperty $item 'State' '')".ToLowerInvariant()
        $health = "$(Get-HostProperty $item 'Health' '')".ToLowerInvariant()
        if ($stateValue -ne "running") { $summary.Stopped++; continue }
        $summary.Running++
        if ($health -eq "healthy") { $summary.Healthy++ }
        elseif ($health -eq "starting") { $summary.Starting++ }
        elseif ($health -eq "unhealthy") { $summary.Unhealthy++ }
    }
    return [pscustomobject]$summary
}

function Format-ServiceHealth {
    param($Health)
    if (-not $Health.Read) { return "could not be read" }
    if ($Health.Total -eq 0) { return "none created yet" }
    return "$($Health.Running) of $($Health.Total) running, $($Health.Healthy) healthy, $($Health.Starting) starting, $($Health.Unhealthy) not healthy"
}

# Services in the order they are stopped: everything else first, the database last.
function Stop-HostServices {
    param($Settings)
    $listed = Invoke-Compose -Settings $Settings -Arguments @("config", "--services") -TimeoutSeconds 60
    $services = @()
    if ($listed.ExitCode -eq 0) { $services = @($listed.Output -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^[A-Za-z0-9._-]+$' }) }
    $others = @($services | Where-Object { $_ -ne "db" })
    if ($others.Count -gt 0) {
        $answer = Invoke-Compose -Settings $Settings -Arguments (@("stop") + $others) -TimeoutSeconds 600
        if ($answer.ExitCode -ne 0) { return "The services of $($script:BrandName) did not all stop." }
    }
    $answer = Invoke-Compose -Settings $Settings -Arguments @("stop", "db") -TimeoutSeconds 300
    if ($answer.ExitCode -ne 0) { return "The database of $($script:BrandName) did not stop." }
    return ""
}

# -- Stop marker: `stop` holds until `start` or the next Windows start ------------

function Get-StopMarker { return (Read-HostJson (Get-HostPath "host-stop.json")) }

function Set-StopMarker {
    param([string]$BootTime, [bool]$Resume = $false)
    Write-HostJson (Get-HostPath "host-stop.json") ([ordered]@{ bootTime = $BootTime; resume = $Resume })
}

function Clear-StopMarker {
    $path = Get-HostPath "host-stop.json"
    if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force }
}

# "hold" when ErezAgent was stopped since this Windows start; "resume" when its services were stopped and must be
# started again; "" otherwise.
function Get-StopVerdict {
    $marker = Get-StopMarker
    if ($null -eq $marker) { return "" }
    if ((Get-HostProperty $marker "resume" $false) -eq $true) { return "resume" }
    $boot = [string](& $script:HostBootTime)
    if ([string](Get-HostProperty $marker "bootTime" "") -eq $boot -and $boot) { return "hold" }
    return "resume"
}

# -- Actions -------------------------------------------------------------------

function Invoke-HostRegister {
    param([string]$Distribution, [string]$LinuxDir, $Expose, $PublicNetworks)
    $refusal = Test-HostMayChange
    if ($refusal) { Write-HostMessage $refusal "error"; return 1 }
    $settings = Get-HostSettings
    if ($Distribution) { $settings.distribution = $Distribution }
    if ($LinuxDir) { $settings.linuxDir = $LinuxDir }
    $exposeValue = ConvertTo-HostBool $Expose
    if ($null -ne $Expose -and $null -eq $exposeValue) { Write-HostMessage "Use -Expose:`$true or -Expose:`$false." "error"; return 1 }
    if ($null -ne $exposeValue) { $settings.expose = $exposeValue }
    $publicValue = ConvertTo-HostBool $PublicNetworks
    if ($null -ne $PublicNetworks -and $null -eq $publicValue) { Write-HostMessage "Use -PublicNetworks:`$true or -PublicNetworks:`$false." "error"; return 1 }
    if ($null -ne $publicValue) { $settings.publicNetworks = $publicValue }
    $invalid = Test-HostName -Distribution $settings.distribution -LinuxDir $settings.linuxDir
    if ($invalid) { Write-HostMessage $invalid "error"; return 1 }

    try { Install-HostFiles } catch { Write-HostMessage "The $($script:BrandName) program folder could not be prepared: $($_.Exception.Message)" "error"; return 1 }
    Save-HostSettings $settings
    $account = [string](Get-HostProperty (Read-InstallLocation) "account" (& $script:HostCurrentAccount))
    $problem = Register-HostTask -Account $account
    if ($problem) { Write-HostMessage $problem "error"; return 1 }
    Write-HostMessage "$($script:BrandName) now starts when Windows starts, also before anyone signs in." "ok"
    # The task also keeps the distribution running (WSL stops a distribution soon after the last program that uses it
    # ends), so it is started now and not only at the next start of Windows. Not when an administrator stopped ErezAgent.
    if ($null -eq (Get-StopMarker)) {
        try { Start-ScheduledTask -TaskName $script:HostTaskName -ErrorAction Stop } catch {
            Write-HostMessage "Windows did not start the $($script:BrandName) task now ($($_.Exception.Message)). It starts with the next start of Windows, or run: erezagent-host.ps1 start" "warn"
        }
    }

    $refresh = Invoke-HostRefresh
    foreach ($message in $refresh.Messages) { Write-HostMessage $message "warn" }
    Write-HostLog ("registered; " + (Format-RefreshLine $refresh $settings))
    if ($settings.expose) {
        Write-HostMessage ("Other devices on your network can reach $($script:BrandName) on ports 80 and 443 (" + ((Get-ExposeProfiles $settings) -join ", ") + " networks).") "ok"
        if (-not $settings.publicNetworks -and (@(& $script:HostNetworkCategories) -contains "Public")) {
            Write-HostMessage "This computer's network is set to Public, where Windows keeps $($script:BrandName) closed to other devices. Set the network to Private in Windows Settings, or run: erezagent-host.ps1 expose on -PublicNetworks:`$true" "warn"
        }
    } else {
        Write-HostMessage "$($script:BrandName) is reachable on this computer only. To open it to other devices later: erezagent-host.ps1 expose on" "ok"
    }
    if (-not $refresh.Ok) { return 1 }
    return 0
}

function Invoke-HostUnregister {
    $refusal = Test-HostMayChange
    if ($refusal) { Write-HostMessage $refusal "error"; return 1 }
    $failed = $false
    if ($null -ne (Get-HostTask)) {
        try {
            Stop-ScheduledTask -TaskName $script:HostTaskName -ErrorAction SilentlyContinue
            Unregister-ScheduledTask -TaskName $script:HostTaskName -Confirm:$false -ErrorAction Stop
        } catch {
            Write-HostMessage "Windows did not remove the start-up task: $($_.Exception.Message)" "error"
            $failed = $true
        }
    }
    $state = Get-HostState
    $null = Set-HostPortProxies -State $state -Desired @()
    foreach ($rule in @(Get-NetFirewallRule -Group $script:HostRuleGroup -ErrorAction SilentlyContinue)) {
        if ("$($rule.Name)" -like "ErezAgent-*") { Remove-NetFirewallRule -Name $rule.Name -ErrorAction SilentlyContinue }
    }
    $state.rules = @{}
    $state.proxies = @()
    Save-HostState $state
    Clear-StopMarker
    Write-HostLog "unregistered"
    if ($failed) { return 1 }
    Write-HostMessage "$($script:BrandName) no longer starts with Windows, and the port forwarding and firewall rules it made are removed." "ok"
    return 0
}

function Invoke-HostRun {
    $refusal = Test-HostMayChange
    if ($refusal) { Write-HostLog "not started: $refusal"; Write-HostMessage $refusal "error"; return 1 }
    $settings = Get-HostSettings
    $invalid = Test-HostName -Distribution $settings.distribution -LinuxDir $settings.linuxDir
    if ($invalid) { Write-HostLog "not started: $invalid"; Write-HostMessage $invalid "error"; return 1 }

    $created = $false
    $mutex = New-Object System.Threading.Mutex($false, $script:HostMutexName, [ref]$created)
    $owned = $false
    try {
        try { $owned = $mutex.WaitOne(0) } catch [System.Threading.AbandonedMutexException] { $owned = $true }
        if (-not $owned) { Write-HostMessage "$($script:BrandName)'s start-up task is already running." "ok"; return 0 }

        $failures = 0
        $cycle = 0
        while ($true) {
            $cycle++
            if ($script:HostRunMaxCycles -gt 0 -and $cycle -gt $script:HostRunMaxCycles) { return 0 }
            $verdict = Get-StopVerdict
            if ($verdict -eq "hold") { Write-HostLog "stopped by an administrator; not started"; return 0 }

            $started = & $script:HostNow
            $held = & $script:HostHoldStarter $settings.distribution
            if ($null -eq $held) {
                Write-HostLog "wsl.exe was not found; $($script:BrandName) cannot start"
                $failures++
            } else {
                $waited = Wait-DockerActive -Distribution $settings.distribution
                if ($verdict -eq "resume") {
                    $answer = Invoke-Compose -Settings $settings -Arguments @("start") -TimeoutSeconds 600
                    if ($answer.ExitCode -eq 0) { Clear-StopMarker }
                }
                $refresh = Invoke-HostRefresh
                $dockerText = if ($waited -ge 0) { "Docker active after $waited s" } else { "Docker not active after $($script:HostDockerWaitSeconds) s" }
                $line = "distribution $($settings.distribution) running; $dockerText; " + (Format-RefreshLine $refresh $settings)
                if ($refresh.Messages.Count -gt 0) { $line += "; " + ($refresh.Messages -join " ") }
                Write-HostLog $line
                $address = $refresh.Address
                $ticks = 0
                while (-not $held.HasExited) {
                    & $script:HostSleep $script:HostWatchSeconds
                    $ticks++
                    # The address changes only when WSL starts again; a check every 5 minutes covers a restart this
                    # process did not see.
                    if ($ticks % 20 -eq 0 -and -not $held.HasExited) {
                        $now = (Get-DistributionNetwork -Distribution $settings.distribution).Address
                        if ($now -and $now -ne $address) {
                            $refresh = Invoke-HostRefresh
                            $address = $refresh.Address
                            Write-HostLog ("address changed; " + (Format-RefreshLine $refresh $settings))
                        }
                    }
                }
                $lived = ((& $script:HostNow) - $started).TotalSeconds
                if ($lived -ge 120) { $failures = 0 } else { $failures++ }
                if ((Get-StopVerdict) -eq "hold") { Write-HostLog "stopped by an administrator"; return 0 }
            }
            # Repeated failures wait longer each time (15 s up to 5 minutes), so a broken distribution never spins.
            $delay = 0
            if ($failures -gt 0) { $delay = [int][math]::Min(300, 15 * [math]::Pow(2, $failures - 1)) }
            Write-HostLog ("the distribution ended; starting it again" + $(if ($delay -gt 0) { " in $delay s" } else { "" }))
            if ($delay -gt 0) { & $script:HostSleep $delay }
        }
    } finally {
        if ($owned) { try { $mutex.ReleaseMutex() } catch { } }
        $mutex.Dispose()
    }
}

function Invoke-HostRefreshAction {
    $refusal = Test-HostMayChange
    if ($refusal) { Write-HostMessage $refusal "error"; return 1 }
    $settings = Get-HostSettings
    $refresh = Invoke-HostRefresh
    foreach ($message in $refresh.Messages) { Write-HostMessage $message "warn" }
    Write-HostLog ("refreshed; " + (Format-RefreshLine $refresh $settings))
    if (-not $refresh.Ok) { return 1 }
    Write-HostMessage ("Port forwarding is up to date: " + (Format-RefreshLine $refresh $settings) + ".") "ok"
    return 0
}

function Invoke-HostStatus {
    $settings = Get-HostSettings
    $location = Read-InstallLocation
    Write-Host "$($script:BrandName) on this computer"
    if ($null -eq $location) { Write-Host "  Installation:       not found (the installer has not finished on this computer)" }
    else { Write-Host ("  Installed by:       " + [string](Get-HostProperty $location "account" "unknown")) }
    $running = Test-DistributionRunning -Distribution $settings.distribution
    Write-Host ("  Distribution:       $($settings.distribution), " + $(if ($running) { "running" } else { "not running" }))
    if ($running) {
        $docker = Test-DockerActive -Distribution $settings.distribution
        Write-Host ("  Docker:             " + $(if ($docker) { "active" } else { "not active" }))
        if ($docker) { Write-Host ("  Services:           " + (Format-ServiceHealth (Get-ServiceHealth -Settings $settings))) }
    }
    $task = Get-HostTask
    $taskText = if ($null -eq $task) { "off (no start-up task)" } else { "on, task " + "$($task.State)".ToLowerInvariant() }
    if ($null -ne $task -and (Get-StopVerdict) -eq "hold") { $taskText += ", stopped by an administrator until the next start" }
    Write-Host ("  Start with Windows: " + $taskText)
    $state = Get-HostState
    $proxies = @(& $script:HostPortProxyRead | Where-Object { $_.ListenAddress -eq "0.0.0.0" -and (80, 443) -contains $_.ListenPort })
    if ($settings.expose -and $proxies.Count -gt 0) {
        Write-Host ("  Other devices:      can reach ports 80 and 443 (" + ((Get-ExposeProfiles $settings) -join ", ") + " networks), forwarded to " + $proxies[0].ConnectAddress)
    } elseif ($settings.expose) {
        Write-Host "  Other devices:      on, but the port forwarding is not set up yet (it is set up when $($script:BrandName) starts)"
    } else {
        Write-Host "  Other devices:      off (this computer only)"
    }
    $bridge = @($state.rules.Keys | Where-Object { $_ -like "$($script:HostBridgeRulePrefix)*" } | ForEach-Object { $_.Substring($script:HostBridgeRulePrefix.Length) } | Sort-Object)
    if ($bridge.Count -gt 0) { Write-Host ("  Local AI bridge:    port " + ($bridge -join ", ")) }
    $last = Get-HostLastLogLine
    if ($last) { Write-Host ("  Last host event:    " + $last) }
    return 0
}

function Wait-HostHealthy {
    param($Settings)
    $waited = 0
    while ($true) {
        if (Test-DistributionRunning -Distribution $Settings.distribution) {
            $health = Get-ServiceHealth -Settings $Settings
            if ($health.Read -and $health.Total -gt 0 -and $health.Starting -eq 0 -and $health.Unhealthy -eq 0 -and $health.Stopped -eq 0) { return $health }
        }
        if ($waited -ge $script:HostHealthWaitSeconds) { return $null }
        & $script:HostSleep 5
        $waited += 5
    }
}

function Invoke-HostStart {
    $refusal = Test-HostMayChange
    if ($refusal) { Write-HostMessage $refusal "error"; return 1 }
    $settings = Get-HostSettings
    if ($null -ne (Get-StopMarker)) { Set-StopMarker -BootTime "" -Resume $true }
    $task = Get-HostTask
    if ($null -ne $task) {
        try { Start-ScheduledTask -TaskName $script:HostTaskName -ErrorAction Stop } catch { Write-HostMessage "Windows did not start the $($script:BrandName) task: $($_.Exception.Message)" "error"; return 1 }
    } else {
        Write-HostMessage "$($script:BrandName) does not start with Windows yet (run: erezagent-host.ps1 register). It is started now for this session." "warn"
        & $script:HostStartDetached (Get-HostBinScript)
    }
    Write-HostMessage "Starting $($script:BrandName). This can take a few minutes." "info"
    $health = Wait-HostHealthy -Settings $settings
    if ($null -eq $health) {
        Write-HostMessage "$($script:BrandName) did not become healthy within $([int]($script:HostHealthWaitSeconds / 60)) minutes. Run erezagent-host.ps1 status to see which part is not ready." "error"
        return 1
    }
    Write-HostMessage ("$($script:BrandName) is running: " + (Format-ServiceHealth $health) + ".") "ok"
    return 0
}

function Invoke-HostStop {
    $refusal = Test-HostMayChange
    if ($refusal) { Write-HostMessage $refusal "error"; return 1 }
    $settings = Get-HostSettings
    Set-StopMarker -BootTime ([string](& $script:HostBootTime))
    $failed = ""
    if (Test-DistributionRunning -Distribution $settings.distribution) {
        Write-HostMessage "Stopping the services of $($script:BrandName), the database last." "info"
        $failed = Stop-HostServices -Settings $settings
    }
    if ($null -ne (Get-HostTask)) { Stop-ScheduledTask -TaskName $script:HostTaskName -ErrorAction SilentlyContinue }
    # Only this distribution: never every WSL distribution of the computer.
    $answer = Invoke-Wsl -Arguments @("--terminate", $settings.distribution) -TimeoutSeconds 120
    Write-HostLog "stopped by an administrator"
    if ($failed) { Write-HostMessage $failed "error"; return 1 }
    if ($answer.ExitCode -ne 0 -and (Test-DistributionRunning -Distribution $settings.distribution)) {
        Write-HostMessage "The $($script:BrandName) distribution did not stop." "error"
        return 1
    }
    Write-HostMessage "$($script:BrandName) is stopped. It starts again with erezagent-host.ps1 start, or when Windows starts." "ok"
    return 0
}

function Invoke-HostExpose {
    param([string]$Value, $PublicNetworks)
    $wanted = ConvertTo-HostBool $Value
    if ($null -eq $wanted) { Write-HostMessage "Use: erezagent-host.ps1 expose on, or erezagent-host.ps1 expose off" "error"; return 1 }
    $refusal = Test-HostMayChange
    if ($refusal) { Write-HostMessage $refusal "error"; return 1 }
    $settings = Get-HostSettings
    $settings.expose = $wanted
    $publicValue = ConvertTo-HostBool $PublicNetworks
    if ($null -ne $PublicNetworks -and $null -eq $publicValue) { Write-HostMessage "Use -PublicNetworks:`$true or -PublicNetworks:`$false." "error"; return 1 }
    if ($null -ne $publicValue) { $settings.publicNetworks = $publicValue }
    Save-HostSettings $settings
    $refresh = Invoke-HostRefresh
    foreach ($message in $refresh.Messages) { Write-HostMessage $message "warn" }
    Write-HostLog ("expose " + $(if ($wanted) { "on" } else { "off" }) + "; " + (Format-RefreshLine $refresh $settings))
    if ($wanted) { Write-HostMessage ("Other devices on your network can reach $($script:BrandName) on ports 80 and 443 (" + ((Get-ExposeProfiles $settings) -join ", ") + " networks).") "ok" }
    else { Write-HostMessage "$($script:BrandName) is reachable on this computer only." "ok" }
    if (-not $refresh.Ok) { return 1 }
    return 0
}

function Invoke-HostMain {
    param([string]$Action, [string]$Value, [string]$Distribution, [string]$LinuxDir, $Expose, $PublicNetworks)
    if (-not $script:HostDataRoot) { Write-HostMessage "This script runs on Windows only." "error"; return 1 }
    switch ($Action.ToLowerInvariant()) {
        "register" { return (Invoke-HostRegister -Distribution $Distribution -LinuxDir $LinuxDir -Expose $Expose -PublicNetworks $PublicNetworks) }
        "unregister" { return (Invoke-HostUnregister) }
        "run" { return (Invoke-HostRun) }
        "refresh" { return (Invoke-HostRefreshAction) }
        "status" { return (Invoke-HostStatus) }
        "start" { return (Invoke-HostStart) }
        "stop" { return (Invoke-HostStop) }
        "restart" {
            $code = Invoke-HostStop
            if ($code -ne 0) { return $code }
            return (Invoke-HostStart)
        }
        "expose" { return (Invoke-HostExpose -Value $Value -PublicNetworks $PublicNetworks) }
        default {
            Write-Host "Usage: erezagent-host.ps1 status | start | stop | restart | expose on|off | refresh | register | unregister"
            return 1
        }
    }
}

if ($MyInvocation.InvocationName -ne ".") {
    $env:WSL_UTF8 = "1"
    $code = Invoke-HostMain -Action $Action -Value $Value -Distribution $Distribution -LinuxDir $LinuxDir -Expose $Expose -PublicNetworks $PublicNetworks
    exit ([int]$code)
}
