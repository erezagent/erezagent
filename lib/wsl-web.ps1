# wsl-web.ps1 -- the Windows web installer takes the same way into WSL 2 as install.ps1 does.
#
# The web installer (ErezAgent-Setup-<version>.exe) carries the release scripts. It calls this script to read the
# plan, to prepare the computer (install.ps1 -PrepareOnly, in an administrator window the person can read) and, after
# the installer inside the distribution has finished, to record the installation and set up starting with Windows
# (the last step of install.ps1). There is one implementation of the Windows side: install.ps1 and lib\wsl-*.ps1.
#
# Usage: powershell.exe -NoProfile -ExecutionPolicy Bypass -File wsl-web.ps1 <action> -ReleaseDir <folder> [...]
#   plan     [-DataLocation <folder>] [-EnvFile <file>] [-Force]
#            read only, no administrator rights needed. Prints one line: "EREZAGENT-WEB-PLAN " and a JSON object:
#              route        "wsl" (this way), or "desktop" (ErezAgent already runs on Docker Desktop on this computer,
#                           or EREZAGENT_WINDOWS_ENGINE=docker-desktop): the web installer keeps its earlier way then
#              routeReason  one sentence for "desktop"
#              installed    $null, or @{ version; account } of the installation in WSL on this computer
#              pending      an installation waiting to continue (after a restart), and the steps it has done
#              distribution the distribution "ErezAgent" exists; prepared: it exists, nothing is pending and its
#                           Docker Engine answers
#              steps, warnings, refusals   the plan of lib\wsl-facts.ps1 for -PrepareOnly, and the checks of
#                           install.ps1 before it changes anything (Docker Desktop installation, ports, data folder,
#                           the settings file)
#   prepare  -LogPath <file> [-DataLocation <folder>] [-EnvFile <file>] [-Force]
#            runs install.ps1 -PrepareOnly -Yes in this window (it must have administrator rights; the person agreed
#            to the plan on the web page), with a transcript in LogPath. Exit code: install.ps1's (0, 1, 3010).
#   finish   -LogPath <file> [-Expose 1|0]
#            records the installation in install-location.json and sets up starting with Windows and the network
#            access (erezagent-host.ps1 register). Needs administrator rights. Exit 0 done, 1 not done.
#
# Tests run this script with $global:ErezAgentWslTestHooks set (see lib\wsl-setup.ps1); $script:WslWebBasePathProbe and
# $script:WslWebWaitForEnter are replaced there too.

[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$Action = "",
    [string]$ReleaseDir = "",
    [string]$DataLocation = "",
    [string]$EnvFile = "",
    [string]$LogPath = "",
    [string]$Expose = "1",
    # Support use only, as install.ps1 -Force: continue although the free-disk check says there is not enough room.
    [switch]$Force
)

$ErrorActionPreference = "Stop"

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

$script:WslWebMarker = "EREZAGENT-WEB-PLAN "

# Where Windows keeps the disk of the distribution "ErezAgent" (the registry of this account), or "".
$script:WslWebBasePathProbe = {
    param([string]$Name)
    try {
        $root = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss"
        foreach ($key in @(Get-ChildItem -LiteralPath $root -ErrorAction Stop)) {
            $item = Get-ItemProperty -LiteralPath $key.PSPath -ErrorAction SilentlyContinue
            if ($null -ne $item -and [string]$item.DistributionName -eq $Name) { return [string]$item.BasePath }
        }
    } catch { }
    return ""
}

# A window that stopped with a problem stays open until Enter is pressed, so its messages can be read.
$script:WslWebWaitForEnter = {
    if (Test-InteractiveSession) { $null = Read-Host "  Press Enter to close this window" }
}

# install.ps1 runs in its own PowerShell process: it loads the same libraries, and in this process they are loaded
# already, so its own settings would be missing. Its output is passed on line by line, into the transcript as well.
$script:WslWebInstallRunner = {
    param([string]$Script, [string[]]$Arguments)
    $ErrorActionPreference = "Continue"
    $shell = (Get-Process -Id $PID).Path
    $global:LASTEXITCODE = 0
    & $shell -NoProfile -ExecutionPolicy Bypass -File $Script @Arguments 2>&1 | ForEach-Object { Write-Host ([string]$_) }
    return [int]$LASTEXITCODE
}

. (Join-Path $PSScriptRoot "wsl-setup.ps1")
if (-not (Get-Command Get-PortConflictVerdict -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot "host-preflight.ps1") }

# install.ps1 of the release folder: at its top (the published release) or in installer\ (the repository).
function Get-WslWebInstallScript {
    param([string]$Folder)
    foreach ($candidate in @((Join-Path $Folder "install.ps1"), (Join-Path (Join-Path $Folder "installer") "install.ps1"))) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
    }
    return ""
}

function Get-WslWebVersion {
    param([string]$Folder)
    $script = Get-WslWebInstallScript -Folder $Folder
    if (-not $script) { return "" }
    $file = Join-Path (Split-Path -Parent $script) "VERSION"
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { return "" }
    return ([System.IO.File]::ReadAllText($file)).Trim()
}

function Get-WslWebDefaultDataLocation {
    if ($script:ErezAgentProgramData) { return (Join-Path $script:ErezAgentProgramData "wsl") }
    return ""
}

function Get-WslWebDriveType {
    param([string]$Path)
    if ($Path -notmatch '^[A-Za-z]:') { return "" }
    try { return [string](New-Object System.IO.DriveInfo($Path.Substring(0, 2) + "\")).DriveType } catch { return "" }
}

# The ports ErezAgent publishes that another program on Windows holds: the sentences, or none.
function Get-WslWebPortProblems {
    param([string]$ComposeFile, [string]$EnvFilePath)
    if (-not (Test-Path -LiteralPath $ComposeFile -PathType Leaf)) { return @() }
    $apiPort = Get-ConfiguredPort -EnvFile $EnvFilePath -Key "API_PORT" -Default 8000
    $frontendPort = Get-ConfiguredPort -EnvFile $EnvFilePath -Key "FRONTEND_PORT" -Default 3000
    $probed = New-Object System.Collections.Generic.List[object]
    $seen = @{}
    foreach ($published in (Get-ComposePublishedPorts -ComposeFile $ComposeFile -EnvFile $EnvFilePath)) {
        if ($seen.ContainsKey($published.Port)) { continue }
        $seen[$published.Port] = $true
        $state = & $script:HostPreflightPortProbe $published.Port
        $key = if ($published.Port -eq $apiPort) { "API_PORT" } elseif ($published.Port -eq $frontendPort) { "FRONTEND_PORT" } else { "" }
        $probed.Add([pscustomobject]@{ Port = $published.Port; InUse = $state.InUse; Who = [string]$state.Who; Own = $false; Key = $key })
    }
    return @((Get-PortConflictVerdict -Ports $probed.ToArray()).Problems)
}

# The distribution answers: its Docker Engine runs and the release is in it.
function Test-WslWebPrepared {
    $docker = Invoke-WslCommand -Distribution $script:WslDistributionName -User "root" -Command @("docker", "info", "--format", "{{.ServerVersion}}") -TimeoutSeconds 90
    if ($docker.ExitCode -ne 0 -or -not "$($docker.Output)".Trim()) { return $false }
    $release = Invoke-WslCommand -Distribution $script:WslDistributionName -User "root" -Command @("test", "-f", "$($script:WslLinuxDir)/docker-compose.yml") -TimeoutSeconds 60
    return ($release.ExitCode -eq 0)
}

function Get-WslWebPlan {
    param([string]$Folder, [string]$Location, [string]$Settings)

    $result = [ordered]@{
        route = "wsl"; routeReason = ""; installed = $null; pending = $false; pendingSteps = @(); distribution = $false
        prepared = $false; dataLocation = ""; steps = @(); warnings = @(); refusals = @()
    }
    $refusals = New-Object System.Collections.Generic.List[string]
    if ("$($env:EREZAGENT_WINDOWS_ENGINE)".Trim() -ieq "docker-desktop") {
        $result.route = "desktop"
        $result.routeReason = "This installer is set to install on Docker Desktop on this computer (a setting used by $($script:BrandName) support)."
        return $result
    }
    $account = Get-WslSetupAccount
    $installed = Read-WslInstallLocation
    if ($null -ne $installed) {
        $result.installed = [ordered]@{ version = [string]$installed.version; account = [string]$installed.account }
        if ([string]$installed.account -and -not [string]::Equals([string]$installed.account, $account, [System.StringComparison]::OrdinalIgnoreCase)) {
            $refusals.Add("$($script:BrandName) on this computer was installed by $($installed.account). Sign in as that account to upgrade or change it.")
        }
        if ($Location -and -not (Test-SameFolder $Location ([string]$installed.dataLocation))) {
            $result.warnings += "$($script:BrandName)'s data is already in $($installed.dataLocation); that folder stays in use."
        }
        $Location = [string]$installed.dataLocation
    } else {
        $stack = @(Get-DesktopErezAgentStack)
        if ($stack.Count -gt 0) {
            $folders = @($stack | ForEach-Object { $_.Folder } | Where-Object { $_ } | Select-Object -Unique)
            $where = if ($folders.Count -gt 0) { " (folder $($folders -join ', '))" } else { "" }
            $result.route = "desktop"
            $result.routeReason = "$($script:BrandName) already runs on Docker Desktop on this computer$where, so this installer upgrades it there. To install this release in WSL instead, keep a copy of its .env, run 'docker compose down' in its folder (its data stays), then start this installer again and choose that copy of .env."
            return $result
        }
    }
    if (-not $Location) { $Location = Get-WslWebDefaultDataLocation }
    $Location = $Location.Trim().TrimEnd("\", "/")
    if ($Location -match '^[A-Za-z]:$') { $Location += "\" }
    $result.dataLocation = $Location

    $state = Read-WslSetupState
    $completed = @()
    if ($null -ne $state) {
        $result.pending = $true
        $completed = @($state.completed | Where-Object { $_ })
        $result.pendingSteps = $completed
    }

    if ($Settings) {
        if ($null -ne $installed) {
            $refusals.Add("$($script:BrandName) is already installed on this computer and keeps its settings, so no settings file is used. Leave the settings file empty.")
        } elseif (-not (Test-Path -LiteralPath $Settings -PathType Leaf)) {
            $refusals.Add("The settings file $Settings was not found.")
        } else {
            $translated = ConvertTo-WslPath -Path $Settings -DriveType (Get-WslWebDriveType $Settings)
            if ($translated.Reason) { $refusals.Add("The settings file cannot be read inside WSL. $($translated.Reason) Copy it to a folder on a drive of this computer.") }
        }
    }

    $options = @{ DataLocation = $Location; Interactive = $true; SkipHardwareCheck = $false; Force = [bool]$Force; AllowUnsupportedWindows = $false }
    $read = Get-WslFactsAndPlan -Options $options -UpdateTried ($completed -contains "update-wsl")
    foreach ($line in $read.Refusals) { $refusals.Add($line) }
    $facts = $read.Facts
    $result.distribution = [bool]$facts.ErezAgentDistribution
    if (-not $facts.ErezAgentDistribution -and $refusals.Count -eq 0) {
        $envForPorts = if ($Settings) { $Settings } else { Join-Path $Folder ".env" }
        foreach ($line in @(Get-WslWebPortProblems -ComposeFile (Join-Path $Folder "docker-compose.yml") -EnvFilePath $envForPorts)) { $refusals.Add($line) }
        if (Test-Path -LiteralPath (Join-Path $Location "ext4.vhdx") -PathType Leaf) {
            $refusals.Add("The folder $Location already holds a WSL disk (ext4.vhdx) that belongs to no distribution. Choose another folder, or move that file away, then check again.")
        }
    }
    $result.warnings = @(@($result.warnings) + @($read.Plan.Warnings) | Where-Object { $_ })
    $result.steps = @(foreach ($step in @($read.Plan.Steps)) {
        if ($step.Id -in @("elevate", "run-install", "register-host")) { continue }
        [ordered]@{ id = [string]$step.Id; text = [string]$step.Text; done = ($completed -contains $step.Id) }
    })
    $result.refusals = $refusals.ToArray()
    if ($facts.ErezAgentDistribution -and -not $result.pending -and $refusals.Count -eq 0) { $result.prepared = (Test-WslWebPrepared) }
    return $result
}

function Invoke-WslWebPrepare {
    param([string]$Folder, [string]$Location, [string]$Settings, [string]$Log)

    $script = Get-WslWebInstallScript -Folder $Folder
    if (-not $script) {
        Write-Fail "install.ps1 is missing from $Folder. Start the installer again."
        return 1
    }
    Set-Location -LiteralPath $Folder
    [Environment]::CurrentDirectory = $Folder
    $arguments = @("-PrepareOnly", "-Yes")
    if ($Location) { $arguments += @("-DataLocation", $Location) }
    if ($Settings) { $arguments += @("-EnvFile", $Settings) }
    if ($Force) { $arguments += "-Force" }
    return [int](& $script:WslWebInstallRunner $script $arguments)
}

function Invoke-WslWebFinish {
    param([string]$Folder, [string]$ExposeValue)

    $account = Get-WslSetupAccount
    $elevated = $true
    try {
        $principal = New-Object System.Security.Principal.WindowsPrincipal([System.Security.Principal.WindowsIdentity]::GetCurrent())
        $elevated = $principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { $elevated = $true }
    $machine = & $script:WslMachineProbe
    if ($null -ne $machine.Elevated) { $elevated = [bool]$machine.Elevated }
    if (-not $elevated) {
        Write-Fail "This step needs administrator rights. Select Finish in the installer again and allow the change when Windows asks."
        return 1
    }
    $installed = Read-WslInstallLocation
    if ($null -ne $installed -and [string]$installed.account -and -not [string]::Equals([string]$installed.account, $account, [System.StringComparison]::OrdinalIgnoreCase)) {
        Write-Fail "$($script:BrandName) on this computer was installed by $($installed.account). Sign in as that account to upgrade or change it."
        return 1
    }
    if (-not (Test-WslDistributionPresent)) {
        Write-Fail "The Linux distribution '$($script:WslDistributionName)' is not on this computer. Prepare this computer in the installer first."
        return 1
    }
    $location = ""
    if ($null -ne $installed) { $location = [string]$installed.dataLocation }
    if (-not $location) { $location = ([string](& $script:WslWebBasePathProbe $script:WslDistributionName)) -replace '^\\\\\?\\', '' }
    if (-not $location) { $location = Get-WslWebDefaultDataLocation }
    if (-not (Lock-ErezAgentFolder -Path $script:ErezAgentProgramData)) { return 1 }
    $script = Get-WslWebInstallScript -Folder $Folder
    $options = @{
        ScriptDir = $(if ($script) { Split-Path -Parent $script } else { $Folder })
        ReleaseDir = $Folder
        Version = (Get-WslWebVersion -Folder $Folder)
        DataLocation = $location
        NoExpose = ("$ExposeValue".Trim() -in @("0", "false", "no"))
        Interactive = $false
    }
    if (-not (Write-WslSetupLocation -Options $options -Account $account)) { return 1 }
    $register = Invoke-WslStepRegister -Options $options
    if (-not $register.Ok) { return 1 }
    Write-Ok "$($script:BrandName) runs in WSL on this computer (distribution '$($script:WslDistributionName)', data in $location) and starts when Windows starts."
    return 0
}

function Invoke-WslWebAction {
    param([string]$Name)

    $folder = if ($ReleaseDir) { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ReleaseDir) } else { Split-Path -Parent $PSScriptRoot }
    $settings = if ($EnvFile) { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($EnvFile) } else { "" }
    switch ($Name) {
        "plan" {
            try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }
            $plan = Get-WslWebPlan -Folder $folder -Location $DataLocation -Settings $settings
            [Console]::Out.WriteLine($script:WslWebMarker + (ConvertTo-Json -InputObject $plan -Depth 6 -Compress))
            return 0
        }
        { $_ -in @("prepare", "finish") } {
            $transcript = $false
            if ($LogPath) {
                try { $null = Start-Transcript -LiteralPath $LogPath -Force; $transcript = $true } catch { $transcript = $false }
            }
            $code = 1
            try {
                if ($Name -eq "prepare") {
                    $code = Invoke-WslWebPrepare -Folder $folder -Location $DataLocation -Settings $settings -Log $LogPath
                } else {
                    $code = Invoke-WslWebFinish -Folder $folder -ExposeValue $Expose
                }
            } catch {
                Write-Fail "The installer stopped: $($_.Exception.Message)"
                $code = 1
            } finally {
                if ($transcript) { try { $null = Stop-Transcript } catch { } }
            }
            if ($code -ne 0 -and $code -ne 3010) { & $script:WslWebWaitForEnter }
            return $code
        }
        default {
            Write-Fail "Unknown action '$Name'. Use plan, prepare or finish."
            return 2
        }
    }
}

if ($Action) { exit (Invoke-WslWebAction -Name $Action) }
