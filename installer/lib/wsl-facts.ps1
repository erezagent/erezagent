# wsl-facts.ps1 -- what this Windows computer is, and what has to happen before ErezAgent can run on it inside WSL 2.
#
# Get-WslFacts [-DataLocation D:\ErezAgent]
#   reads the computer and changes nothing. A value that could not be read is $null ("unknown"), never a guess.
# Get-WslPlan -Facts $facts [-Unattended] [-UpdateTried] [...]
#   turns those facts into a plan. It is pure: no call to Windows, so every kind of computer is tested from a table.
#   returns @{ CanContinue; NeedsElevation; RestartNeeded; CreateMethod; Steps; Refusals; Warnings }
#     Steps         in order, each @{ Id; Text; Restart }; empty when there is a refusal, because nothing is changed
#     Refusals      one or two plain sentences each: what is in the way and what to do about it
#     CreateMethod  "install" (wsl --install), "import" (an older WSL that cannot be updated), "" (it exists already)
#
# The decisions follow state, never the words wsl.exe prints: those are in the language of Windows. A WSL that came
# with Windows has no `wsl --version`; that is the fact "no version" and leads to the update step.
#
# Whether WSL 2 can really start in a virtual machine is only known by starting it: inside a virtual machine the
# processor flags can read "off" while nested virtualization works. That is reported as unknown and is never a refusal.
#
# $script:HostPreflightCim, $script:WslMachineProbe, $script:WslStateProbe and $script:WslRunner are replaced by tests.
#
# Loads host-preflight.ps1 (hardware floor, Windows versions, processor) and wsl-run.ps1 when they are not loaded yet.

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

if (-not (Get-Command Get-HardwareVerdict -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot "host-preflight.ps1") }
if (-not (Get-Command Invoke-Wsl -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot "wsl-run.ps1") }

$script:WslDistributionName = "ErezAgent"
# The WSL that has systemd, --name, --location and the idle setting; and the oldest one a distribution can be imported
# into and still run systemd.
$script:WslMinVersion = "2.5.4"
$script:WslImportMinVersion = "0.67.6"
# Windows Server 2022 can install WSL 2 from this revision of build 20348 (update KB5014678).
$script:WslServer2022MinRevision = 768

# -- Reading the computer ------------------------------------------------------

$script:WslMachineProbe = {
    $facts = @{ Manufacturer = ""; Model = ""; HypervisorPresent = $null; FirmwareEnabled = $null; VirtualMachinePlatform = $null; LinuxSubsystem = $null; Elevated = $null }
    try {
        $computer = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop
        $facts.Manufacturer = [string]$computer.Manufacturer
        $facts.Model = [string]$computer.Model
        if ($null -ne $computer.HypervisorPresent) { $facts.HypervisorPresent = [bool]$computer.HypervisorPresent }
    } catch { }
    try {
        $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1
        if ($null -ne $cpu.VirtualizationFirmwareEnabled) { $facts.FirmwareEnabled = [bool]$cpu.VirtualizationFirmwareEnabled }
    } catch { }
    # Win32_OptionalFeature answers without administrator rights. InstallState: 1 on, 2 off, 3 not available.
    try {
        $features = @(Get-CimInstance Win32_OptionalFeature -Filter "Name='VirtualMachinePlatform' OR Name='Microsoft-Windows-Subsystem-Linux'" -ErrorAction Stop)
        foreach ($feature in $features) {
            $state = [int]$feature.InstallState
            if ($state -lt 1 -or $state -gt 3) { continue }
            if ($feature.Name -eq "VirtualMachinePlatform") { $facts.VirtualMachinePlatform = ($state -eq 1) } else { $facts.LinuxSubsystem = ($state -eq 1) }
        }
    } catch { }
    try {
        $principal = New-Object System.Security.Principal.WindowsPrincipal([System.Security.Principal.WindowsIdentity]::GetCurrent())
        $facts.Elevated = [bool]$principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { }
    return $facts
}

# What the registry says about Windows updates and WSL (the 64-bit view, also from a 32-bit PowerShell).
$script:WslStateProbe = {
    $facts = @{ Revision = $null; PendingRestart = $null; PackageVersion = ""; Distributions = @() }
    $machine = $null
    $user = $null
    try {
        $view = [Microsoft.Win32.RegistryView]::Registry64
        $machine = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, $view)
        $user = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::CurrentUser, $view)
        $read = {
            param($Base, [string]$Path, [string]$Name)
            $key = $Base.OpenSubKey($Path)
            if ($null -eq $key) { return $null }
            try { return $key.GetValue($Name) } finally { $key.Dispose() }
        }
        $revision = & $read $machine "SOFTWARE\Microsoft\Windows NT\CurrentVersion" "UBR"
        if ($null -ne $revision) { $facts.Revision = [int]$revision }
        $facts.PackageVersion = [string](& $read $machine "SOFTWARE\Microsoft\Windows\CurrentVersion\Lxss\MSI" "Version")
        # Files waiting to be renamed are not counted: ordinary programs leave them behind all the time.
        $pending = $false
        foreach ($path in @("SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending", "SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired")) {
            $key = $machine.OpenSubKey($path)
            if ($null -ne $key) { $pending = $true; $key.Dispose() }
        }
        $facts.PendingRestart = $pending
        $lxssPath = "Software\Microsoft\Windows\CurrentVersion\Lxss"
        $lxss = $user.OpenSubKey($lxssPath)
        if ($null -ne $lxss) {
            $ids = @($lxss.GetSubKeyNames() | Where-Object { $_ -like "{*" })
            $lxss.Dispose()
            $facts.Distributions = @(foreach ($id in $ids) {
                $name = [string](& $read $user "$lxssPath\$id" "DistributionName")
                if (-not $name) { continue }
                # Bit 8 of Flags is WSL 2. The value called Version is the format of the files, not the WSL version.
                $flags = & $read $user "$lxssPath\$id" "Flags"
                $wslVersion = if ($null -eq $flags) { $null } elseif (([int]$flags -band 8) -ne 0) { 2 } else { 1 }
                [pscustomobject]@{ Name = $name; WslVersion = $wslVersion }
            })
        }
    } catch {
    } finally {
        if ($null -ne $machine) { $machine.Dispose() }
        if ($null -ne $user) { $user.Dispose() }
    }
    return $facts
}

# $true, $false or $null (the maker and model say nothing).
function Get-VirtualMachineVerdict {
    param([string]$Manufacturer = "", [string]$Model = "")

    $text = "$Manufacturer $Model".Trim()
    if (-not $text) { return $null }
    return [bool]($text -match '(?i)virtual machine|virtualbox|vmware|\bkvm\b|qemu|\bxen\b|hvm domu|bochs|bhyve|parallels|openstack|nutanix|google compute engine|amazon ec2|alibaba cloud|droplet|vserver|standard pc|ovirt|\brhev\b|proxmox')
}

# Can WSL 2 use the processor's virtualization? $true, $false or $null (unknown: a real start decides).
function Get-VirtualizationVerdict {
    param($HypervisorPresent = $null, $FirmwareEnabled = $null, $IsVirtualMachine = $null)

    if ($FirmwareEnabled -eq $true) { return $true }
    if ($HypervisorPresent -eq $true) {
        # On a physical computer it is Windows' own hypervisor, and it hides the processor flag. In a virtual machine
        # it is the host's, which says nothing about nested virtualization.
        if ($IsVirtualMachine -eq $false) { return $true }
        return $null
    }
    if ($HypervisorPresent -eq $false -and $FirmwareEnabled -eq $false) { return $false }
    return $null
}

# The version in the output of `wsl --version` (its first line, in any language), or "".
function Get-WslVersionFromText {
    param([string]$Text)

    $first = @("$Text" -split "`n" | Where-Object { $_.Trim() }) | Select-Object -First 1
    return [regex]::Match("$first", '[0-9]+\.[0-9]+\.[0-9]+(\.[0-9]+)?').Value
}

function Test-WslVersionAtLeast {
    param([string]$Version, [string]$Minimum)

    $parsed = [version]"0.0"
    if (-not [version]::TryParse($Version, [ref]$parsed)) { return $false }
    return ($parsed -ge [version]$Minimum)
}

function Get-WslFacts {
    param([string]$DataLocation = "")

    $hardware = & $script:HostPreflightCim
    $machine = & $script:WslMachineProbe
    $state = & $script:WslStateProbe

    $version = [string]$state.PackageVersion
    $distributions = @($state.Distributions)
    $exe = Get-WslExePath
    # With both Windows features off there is no WSL: its wsl.exe would only offer to install it, so it is not asked.
    $featuresOff = ($machine.VirtualMachinePlatform -eq $false -and $machine.LinuxSubsystem -eq $false)
    if ($exe -and -not $version -and -not $featuresOff) {
        $answer = Invoke-Wsl -Arguments @("--version") -TimeoutSeconds 30
        if ($answer.ExitCode -eq 0) { $version = Get-WslVersionFromText $answer.Output }
    }
    $present = [bool]($exe -and ($version -or $machine.LinuxSubsystem -eq $true))
    $running = @()
    if ($present) {
        $answer = Invoke-Wsl -Arguments @("--list", "--quiet") -TimeoutSeconds 30
        if ($answer.ExitCode -eq 0) {
            foreach ($name in @($answer.Output -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
                if (@($distributions | Where-Object { $_.Name -eq $name }).Count -eq 0) {
                    $distributions += [pscustomobject]@{ Name = $name; WslVersion = $null }
                }
            }
        }
        # The distributions running now (Docker Desktop's among them). Only known names count: with none running,
        # wsl.exe prints a sentence in the language of Windows, which is no name.
        $answer = Invoke-Wsl -Arguments @("--list", "--running", "--quiet") -TimeoutSeconds 30
        if ($answer.ExitCode -eq 0) {
            foreach ($name in @($answer.Output -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
                if (@($distributions | Where-Object { $_.Name -eq $name }).Count -gt 0 -and $running -notcontains $name) { $running += $name }
            }
        }
    }

    if (-not $DataLocation -and $env:ProgramData) { $DataLocation = "$($env:ProgramData)\ErezAgent\wsl" }
    $dataDrive = ""
    $dataDriveType = ""
    $dataFreeMb = $null
    if ($DataLocation -match '^[A-Za-z]:') {
        $dataDrive = $DataLocation.Substring(0, 2).ToUpperInvariant()
        try {
            $drive = New-Object System.IO.DriveInfo("$dataDrive\")
            $dataDriveType = [string]$drive.DriveType
            if ($drive.IsReady) { $dataFreeMb = [long][math]::Floor($drive.AvailableFreeSpace / 1MB) }
        } catch { }
    }

    $isVirtualMachine = Get-VirtualMachineVerdict -Manufacturer $machine.Manufacturer -Model $machine.Model
    return [pscustomobject][ordered]@{
        Caption = [string]$hardware.Caption
        Build = [int]$hardware.Build
        Revision = $state.Revision
        ProductType = [int]$hardware.ProductType
        IsServer = ([int]$hardware.ProductType -eq 2 -or [int]$hardware.ProductType -eq 3)
        Arch = [string]$hardware.Arch
        Elevated = $machine.Elevated
        IsVirtualMachine = $isVirtualMachine
        Virtualization = (Get-VirtualizationVerdict -HypervisorPresent $machine.HypervisorPresent -FirmwareEnabled $machine.FirmwareEnabled -IsVirtualMachine $isVirtualMachine)
        VirtualMachinePlatform = $machine.VirtualMachinePlatform
        WslPresent = $present
        WslVersion = $version
        Distributions = $distributions
        RunningDistributions = $running
        ErezAgentDistribution = (@($distributions | Where-Object { $_.Name -eq $script:WslDistributionName }).Count -gt 0)
        PendingRestart = $state.PendingRestart
        MemMb = $hardware.MemMb
        Cpus = $hardware.Cpus
        DataLocation = $DataLocation
        DataDrive = $dataDrive
        DataDriveType = $dataDriveType
        DataFreeMb = $dataFreeMb
    }
}

# -- The plan (pure) -----------------------------------------------------------

# Unattended: nobody can answer the Windows prompt for administrator rights, so a window without them is a refusal.
# UpdateTried: the update step ran and the facts were read again; a WSL that is still too old is used through import,
# or refused. SkipHardware, ForceDisk and AllowUnsupportedWindows are the installer's existing switches.
function Get-WslPlan {
    param(
        [Parameter(Mandatory = $true)]$Facts,
        [switch]$Unattended,
        [switch]$UpdateTried,
        [switch]$SkipHardware,
        [switch]$ForceDisk,
        [switch]$AllowUnsupportedWindows
    )

    $refusals = New-Object System.Collections.Generic.List[string]
    $warnings = New-Object System.Collections.Generic.List[string]
    $steps = New-Object System.Collections.Generic.List[object]
    $distributions = @($Facts.Distributions | Where-Object { $_ })
    $own = @($distributions | Where-Object { $_.Name -eq $script:WslDistributionName }) | Select-Object -First 1
    $exists = ($null -ne $own -or $Facts.ErezAgentDistribution -eq $true)

    # Windows and the processor.
    $windows = Get-WindowsSupportVerdict -Build ([int]$Facts.Build) -ProductType ([int]$Facts.ProductType) -Caption ([string]$Facts.Caption)
    if (-not $windows.Supported) {
        if ($AllowUnsupportedWindows) { $warnings.Add("$($windows.Message) Continuing because -AllowUnsupportedWindows was given.") } else { $refusals.Add($windows.Message) }
    }
    $processor = Get-WindowsArchVerdict -Architecture ([string]$Facts.Arch)
    if (-not $processor.Supported) {
        $refusals.Add($processor.Message)
    } elseif ($Facts.Arch -eq "x86") {
        $refusals.Add("This computer has a 32-bit processor. $($script:BrandName) needs a 64-bit Intel or AMD processor.")
    }
    if ($Facts.Virtualization -eq $false) {
        if ($Facts.IsVirtualMachine -eq $true) {
            $refusals.Add("Virtualization is not available in this virtual machine. Turn on nested virtualization for it on its host (Hyper-V: Set-VMProcessor -VMName <name> -ExposeVirtualizationExtensions `$true, with the virtual machine turned off), or choose a size that supports it at your cloud provider. Then run this installer again.")
        } else {
            $refusals.Add("CPU virtualization is turned off. Turn on Intel VT-x / AMD-V (SVM) in the BIOS or UEFI settings, then run this installer again.")
        }
    } elseif ($null -eq $Facts.Virtualization) {
        $warnings.Add("Windows does not say whether virtualization is available here. The installer finds out when it starts WSL. If that does not work in a virtual machine, turn on nested virtualization for it on its host.")
    }

    # Memory, processor cores and the drive that will hold the data. A distribution that exists already holds part of
    # what the floor asks for, so the disk space is then only reported.
    $location = ConvertTo-WslPath -Path ([string]$Facts.DataLocation) -DriveType ([string]$Facts.DataDriveType)
    if ($location.Reason) {
        $refusals.Add("The data folder cannot be used. $($location.Reason)")
    } elseif ($Facts.DataDriveType -eq "NoRootDirectory") {
        $refusals.Add("The data folder cannot be used: this computer has no drive $($Facts.DataDrive) Choose a folder on another drive.")
    } else {
        $hardware = Get-HardwareVerdict -Mode "install" -MemMb $Facts.MemMb -Cpus $Facts.Cpus -DiskFreeMb $Facts.DataFreeMb -DiskSource "drive $($Facts.DataDrive)" -Skip ([bool]$SkipHardware) -ForceDisk ([bool]$ForceDisk -or $exists)
        foreach ($line in $hardware.Problems) { $refusals.Add($line) }
        foreach ($line in $hardware.Warnings) {
            $warnings.Add($(if ($exists -and -not $ForceDisk) { $line.Replace("Continuing because -Force was given.", "Continuing because $($script:BrandName)'s distribution is already on this computer.") } else { $line }))
        }
    }

    # WSL itself.
    $hasWsl2 = (@($distributions | Where-Object { $_.WslVersion -eq 2 }).Count -gt 0)
    $platformOn = ($Facts.VirtualMachinePlatform -eq $true -or ($null -eq $Facts.VirtualMachinePlatform -and $hasWsl2))
    $turnOn = (-not $Facts.WslPresent -or -not $platformOn)
    $current = Test-WslVersionAtLeast -Version ([string]$Facts.WslVersion) -Minimum $script:WslMinVersion
    $createMethod = if ($exists) { "" } else { "install" }
    if ($turnOn -and [int]$Facts.Build -eq 20348 -and $null -ne $Facts.Revision -and [int]$Facts.Revision -lt $script:WslServer2022MinRevision) {
        $refusals.Add("This Windows Server 2022 needs its updates before WSL 2 can be installed (update KB5014678 or a later one). Install all Windows updates, restart, then run this installer again.")
    }
    if ($UpdateTried -and -not $turnOn -and -not $current) {
        if (Test-WslVersionAtLeast -Version ([string]$Facts.WslVersion) -Minimum $script:WslImportMinVersion) {
            if (-not $exists) { $createMethod = "import" }
        } else {
            $refusals.Add("WSL on this computer could not be updated to version $($script:WslMinVersion) or newer. Install all Windows updates, open PowerShell as Administrator and run 'wsl --update --web-download', then run this installer again.")
        }
    }
    if ($null -ne $own -and $own.WslVersion -eq 1) {
        $refusals.Add("The '$($script:WslDistributionName)' distribution on this computer uses WSL 1, and $($script:BrandName) needs WSL 2. Run 'wsl --set-version $($script:WslDistributionName) 2', then run this installer again.")
    }
    if ($Facts.PendingRestart -eq $true) {
        $refusals.Add("Windows is waiting for a restart to finish earlier changes. Restart the computer, then run this installer again.")
    }

    # Updating WSL stops every distribution that runs now, Docker Desktop's and its containers among them. Somebody
    # who can answer is told before agreeing; an unattended run never stops them.
    $updateWsl = (-not $current -and ($turnOn -or -not $UpdateTried))
    $others = @(@($Facts.RunningDistributions | Where-Object { $_ }) | Where-Object { $_ -ne $script:WslDistributionName })
    if ($updateWsl -and $others.Count -gt 0) {
        $names = $others -join ", "
        if ($Unattended) {
            $refusals.Add("WSL on this computer has to be updated to version $($script:WslMinVersion) or newer, and updating it stops everything that runs in WSL now ($names), for example Docker Desktop's containers. At a time that suits you, open PowerShell as Administrator and run 'wsl --update --web-download', start those programs again if they do not start by themselves, then run this installer again.")
        } else {
            $warnings.Add("Updating WSL stops everything that runs in WSL now ($names), for example Docker Desktop's containers. They are stopped for a moment; start them again afterwards if they do not start by themselves. To choose the moment yourself, answer no, run 'wsl --update --web-download' as Administrator later, then run this installer again.")
        }
    }

    $needsElevation = ($Facts.Elevated -ne $true)
    if ($needsElevation -and $Unattended) {
        $refusals.Add("This window does not have administrator rights. Right-click Windows PowerShell, select 'Run as administrator', then run this installer again.")
    }

    $restart = $false
    if ($refusals.Count -eq 0) {
        $add = {
            param([string]$Id, [string]$Text, [bool]$Restart = $false)
            $steps.Add([pscustomobject]@{ Id = $Id; Text = $Text; Restart = $Restart })
        }
        if ($needsElevation) { & $add "elevate" "Ask Windows for administrator rights and continue in a new window" }
        if ($turnOn) {
            $restart = (-not $platformOn)
            & $add "enable-wsl" $(if ($restart) { "Turn on WSL 2 in Windows, then restart the computer" } else { "Install WSL 2" }) $restart
        }
        if ($updateWsl) { & $add "update-wsl" "Update WSL to version $($script:WslMinVersion) or newer" }
        & $add "configure-wsl" "Set the memory and idle settings of WSL for this Windows account"
        if (-not $exists) { & $add "create-distribution" "Create the Linux distribution '$($script:WslDistributionName)' in $($Facts.DataLocation)" }
        & $add "prepare-distribution" "Prepare the distribution '$($script:WslDistributionName)'"
        & $add "copy-release" "Copy the $($script:BrandName) release into the distribution"
        & $add "run-install" "Install Docker Engine and $($script:BrandName) inside the distribution"
        & $add "register-host" "Set up starting with Windows and the network access"
    }

    return [pscustomobject][ordered]@{
        CanContinue = ($refusals.Count -eq 0)
        NeedsElevation = $needsElevation
        RestartNeeded = $restart
        CreateMethod = $createMethod
        Steps = $steps.ToArray()
        Refusals = $refusals.ToArray()
        Warnings = $warnings.ToArray()
    }
}
