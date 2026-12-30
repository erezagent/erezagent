# docker-prereq.ps1 -- is Docker really usable on this machine? (docs/100 9.2 step 1, defect I4)
#
# PowerShell counterpart to docker-prereq.sh. `docker --version` succeeds on a machine whose Docker daemon is stopped,
# whose WSL 2 is missing or whose CPU virtualization is off in the BIOS; the install then fails minutes later in
# `docker compose pull` with a message that does not say why. Test-DockerReady asks the daemon itself (`docker info`)
# and, only when it does not answer, looks for the reason. When the daemon answers it also checks what it is: a daemon
# that runs Windows containers, or an engine older than 24, would fail later at the download.
#
# Used on Windows for an installation that already runs on Docker (a new installation goes into WSL 2 with its own
# Docker Engine, lib/wsl-setup.ps1). Two routes are named, the same on every edition of Windows (Windows 10, Windows 11,
# Windows Server 2022 and 2025): Docker Desktop with the WSL 2 engine, or Docker Engine installed inside WSL 2.
#
# Usage:  if (-not (Test-DockerReady)) { Write-Fail $script:DockerPreflightMessage; exit 1 }
# Sets:   $script:DockerPreflightMessage (plain English, one paragraph) when it returns $false.
#
# Get-ConfiguredPort -EnvFile .env -Key API_PORT -Default 8000
#   the port an installation was configured with, for health checks and the final addresses.
#
# $script:DockerInfoRunner / $script:HostFactsRunner / $script:DockerDesktopRegistryRunner are replaced by tests.
#
# Requires Write-Warn from the calling script.

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

$script:DockerPreflightMessage = ""
$script:DockerMinEngineMajor = 24

$script:DockerRoutesSentence = "$($script:BrandName) runs on Docker Desktop with the WSL 2 engine (https://docs.docker.com/desktop/setup/install/windows-install/), or on Docker Engine installed inside WSL 2 (open that Linux distribution and run install.sh there; https://docs.docker.com/engine/install/)."

# `docker info`, with its error stream. Windows PowerShell 5.1 ends a script that runs under -ErrorAction Stop with
# NativeCommandError when a native command with a redirected error stream writes to it, and a stopped daemon always
# does, so the call runs with Continue and the old preference is put back.
$script:DockerInfoRunner = {
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $exit = 1
    $lines = @()
    try {
        $lines = @(docker info 2>&1)
        $exit = $LASTEXITCODE
    } catch {
        $exit = 127
        $lines = @("$($_.Exception.Message)")
    } finally {
        $ErrorActionPreference = $previous
    }
    return [pscustomobject]@{ ExitCode = $exit; Text = (@($lines | ForEach-Object { "$_" }) -join "`n") }
}

# The folders Docker Desktop's own uninstall entries name: the computer's entry first, then this account's.
$script:DockerDesktopRegistryRunner = {
    $folders = New-Object System.Collections.Generic.List[string]
    foreach ($hive in @("LocalMachine", "CurrentUser")) {
        foreach ($view in @("Registry64", "Registry32")) {
            try {
                $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]$hive, [Microsoft.Win32.RegistryView]$view)
                $key = $base.OpenSubKey("Software\Microsoft\Windows\CurrentVersion\Uninstall\Docker Desktop")
                if ($null -ne $key) {
                    $folder = ([string]$key.GetValue("InstallLocation")).Trim().Trim('"')
                    if ($folder -and -not $folders.Contains($folder)) { $folders.Add($folder) }
                    $key.Dispose()
                }
                $base.Dispose()
            } catch { }
        }
    }
    return $folders.ToArray()
}

# The full path of "Docker Desktop.exe", or "". It is installed for the whole computer or for one account
# (%LOCALAPPDATA%\Programs\DockerDesktop), in a folder the person may have chosen.
function Find-DockerDesktop {
    $folders = @(& $script:DockerDesktopRegistryRunner)
    if ($env:ProgramFiles) { $folders += [System.IO.Path]::Combine($env:ProgramFiles, "Docker", "Docker") }
    if ($env:LOCALAPPDATA) { $folders += [System.IO.Path]::Combine($env:LOCALAPPDATA, "Programs", "DockerDesktop") }
    foreach ($folder in $folders) {
        if (-not $folder) { continue }
        $program = [System.IO.Path]::Combine($folder, "Docker Desktop.exe")
        if (Test-Path -LiteralPath $program -PathType Leaf) { return $program }
    }
    return ""
}

# What Windows says about the pieces Docker Desktop needs. Each value is $true, $false or $null (unknown).
$script:HostFactsRunner = {
    $facts = [ordered]@{ Virtualization = $null; Wsl = $null; DockerDesktopInstalled = $null; ExecutionPolicy = ""; PathHasSpaces = $false; WslEngine = $null; IsServer = $false; IsAdministrator = $null }
    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $facts.IsServer = ([int]$os.ProductType -ne 1)
    } catch { }
    try {
        $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1
        $computer = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop
        if ($computer.HypervisorPresent) { $facts.Virtualization = $true }
        elseif ($null -ne $cpu.VirtualizationFirmwareEnabled) { $facts.Virtualization = [bool]$cpu.VirtualizationFirmwareEnabled }
    } catch { }
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $null = & wsl.exe --status 2>&1
        $facts.Wsl = ($LASTEXITCODE -eq 0)
    } catch {
        $facts.Wsl = $false
    } finally {
        $ErrorActionPreference = $previous
    }
    $facts.DockerDesktopInstalled = [bool](Find-DockerDesktop)
    # Docker Desktop's own setting "Use the WSL 2 based engine" (settings-store.json since Docker Desktop 4.35,
    # settings.json before). $null when neither file says.
    foreach ($settingsName in @("settings-store.json", "settings.json")) {
        if (-not $env:APPDATA) { break }
        $settingsPath = Join-Path $env:APPDATA "Docker\$settingsName"
        if (Test-Path -LiteralPath $settingsPath) {
            try {
                $settingsText = [System.IO.File]::ReadAllText($settingsPath)
                $engine = [regex]::Match($settingsText, '(?i)"wslEngineEnabled"\s*:\s*(true|false)')
                if ($engine.Success) { $facts.WslEngine = ($engine.Groups[1].Value -eq "true"); break }
            } catch { }
        }
    }
    try {
        $principal = New-Object System.Security.Principal.WindowsPrincipal([System.Security.Principal.WindowsIdentity]::GetCurrent())
        $facts.IsAdministrator = [bool]$principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { }
    try { $facts.ExecutionPolicy = [string](Get-ExecutionPolicy) } catch { }
    $facts.PathHasSpaces = ($PWD.Path -match '\s')
    return [pscustomobject]$facts
}

# The message for a machine where the `docker` command is not found. The same words on every edition of Windows.
function Get-DockerMissingMessage {
    return "Docker is not installed on this computer, or its 'docker' command is not on the path. A new installation on Windows does not need it: install.ps1 and the web installer prepare WSL 2 with Docker for $($script:BrandName) by themselves. For an installation that already runs on Docker: $($script:DockerRoutesSentence) Start that Docker and wait until it says it is running, then run this installer again."
}

# What a daemon that answers is, read from the text of `docker info`: @{ OsType; Version; Major } (empty when the text
# does not say, for example in a test).
function Get-DockerEngineFacts {
    param([string]$Text)

    $facts = @{ OsType = ""; Version = ""; Major = $null }
    $osType = [regex]::Match($Text, '(?m)^\s*OSType:\s*(\S+)')
    if ($osType.Success) { $facts.OsType = $osType.Groups[1].Value.Trim().ToLowerInvariant() }
    $version = [regex]::Match($Text, '(?m)^\s*Server Version:\s*(\S+)')
    if ($version.Success) {
        $facts.Version = $version.Groups[1].Value.Trim()
        $major = [regex]::Match($facts.Version, '^[vV]?(\d+)\.')
        if ($major.Success) { $facts.Major = [int]$major.Groups[1].Value }
    }
    return $facts
}

# "" when the daemon is one ErezAgent can use; otherwise the one step that fixes it. The words match
# host-preflight.sh and docker_prereq.py.
function Get-DockerEngineProblem {
    param([string]$Text)

    $facts = Get-DockerEngineFacts -Text $Text
    if ($facts.OsType -eq "windows") {
        return "Docker is set to run Windows containers, but $($script:BrandName) runs Linux containers. In Docker Desktop, right-click its icon in the notification area and select 'Switch to Linux containers...', then run this installer again. If your Docker can only run Windows containers (for example Docker Engine installed directly on Windows Server), install $($script:BrandName) with install.ps1 or the web installer instead: they prepare WSL 2 with Docker for $($script:BrandName) by themselves."
    }
    if ($null -ne $facts.Major -and $facts.Major -lt $script:DockerMinEngineMajor) {
        return "Docker Engine $($facts.Version) is too old: $($script:BrandName) needs Docker Engine $($script:DockerMinEngineMajor) or newer. Update Docker (Docker Desktop: install the current version; Linux: https://docs.docker.com/engine/install/), then run the installer again."
    }
    return ""
}

# The message when Docker refuses this account (a named pipe or socket that says access is denied).
function Get-DockerPermissionMessage {
    param($IsAdministrator = $null)

    $who = if ($IsAdministrator -eq $false) { "PowerShell is not running as Administrator, and this account is not allowed to use Docker. " } else { "This account is not allowed to use Docker. " }
    return "Docker is installed but it refused this account. $who" + "Run PowerShell as Administrator (right-click Windows PowerShell and select 'Run as administrator'), or add this account to the 'docker-users' group (Computer Management > Local Users and Groups > Groups > docker-users) and sign in again. Then run this installer again."
}

function Test-DockerReady {
    $script:DockerPreflightMessage = ""
    $info = & $script:DockerInfoRunner
    $text = [string]$info.Text
    if ($info.ExitCode -eq 0) {
        $problem = Get-DockerEngineProblem -Text $text
        if ($problem) {
            $script:DockerPreflightMessage = $problem
            return $false
        }
        return $true
    }
    $onWindows = ($env:OS -eq "Windows_NT")
    if ($text -match '(?i)permission denied|access is denied') {
        if ($onWindows) {
            $facts = & $script:HostFactsRunner
            $script:DockerPreflightMessage = Get-DockerPermissionMessage -IsAdministrator $facts.IsAdministrator
        } else {
            $script:DockerPreflightMessage = "Docker is installed but this user may not use it. Run PowerShell as Administrator, or add the user to the 'docker' group and sign in again."
        }
        return $false
    }
    if (-not $onWindows) {
        $script:DockerPreflightMessage = "Docker is installed but the Docker daemon is not answering. Start it (sudo systemctl start docker), then run this script again."
        return $false
    }
    $facts = & $script:HostFactsRunner
    $reasons = New-Object System.Collections.Generic.List[string]
    if ($facts.DockerDesktopInstalled -eq $false) {
        $reasons.Add("Docker Desktop was not found in its usual folder. If you use it, install it from https://docs.docker.com/desktop/setup/install/windows-install/; if you use another Docker (for example Docker Engine inside WSL 2), start it and make sure the 'docker' command reaches it.")
    }
    if ($facts.Virtualization -eq $false) {
        $reasons.Add("CPU virtualization is turned off. Turn on Intel VT-x / AMD-V (SVM) in the BIOS or UEFI settings. On a virtual machine, the host must pass virtualization through to it (nested virtualization).")
    }
    if ($facts.Wsl -eq $false) {
        $reasons.Add("WSL 2 is not installed or not working. Open PowerShell as Administrator, run 'wsl --install', then restart the computer.")
    }
    if ($facts.WslEngine -eq $false) {
        $reasons.Add("Docker Desktop is set to its Hyper-V engine. $($script:BrandName) is tested with the WSL 2 based engine: in Docker Desktop open Settings > General, turn on 'Use the WSL 2 based engine' and select 'Apply & restart'.")
    }
    if ($reasons.Count -eq 0) {
        $reasons.Add("Start Docker Desktop and wait until it says it is running (or, if you use Docker Engine, start its service).")
    }
    $script:DockerPreflightMessage = "The Docker daemon is not answering. " + ($reasons -join " ") + " Then run this script again."
    return $false
}

# Warnings that never stop an install: a Restricted execution policy cannot be what is running this
# script, and a folder name with spaces works but is the usual cause of path mistakes.
function Write-HostPrereqNotes {
    if ($env:OS -ne "Windows_NT") { return }
    $facts = & $script:HostFactsRunner
    if ($facts.PathHasSpaces) {
        Write-Warn "The folder $($PWD.Path) contains a space. That works, but if a step fails with a path error, move the installation to a folder such as C:\erezagent."
    }
    if ($facts.ExecutionPolicy -eq "Restricted") {
        Write-Warn "The PowerShell execution policy is Restricted. Other $($script:BrandName) scripts (upgrade, rollback) need: Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass"
    }
}

function Get-ConfiguredPort {
    param(
        [string]$EnvFile = ".env",
        [Parameter(Mandatory = $true)][string]$Key,
        [Parameter(Mandatory = $true)][int]$Default
    )
    if (Test-Path $EnvFile) {
        $line = Select-String -Path $EnvFile -Pattern ("^" + [regex]::Escape($Key) + "=") | Select-Object -Last 1
        if ($line) {
            $value = ($line.Line -replace ("^" + [regex]::Escape($Key) + "="), "").Trim().Trim('"')
            $port = 0
            if ([int]::TryParse($value, [ref]$port) -and $port -ge 1 -and $port -le 65535) { return $port }
        }
    }
    return $Default
}
