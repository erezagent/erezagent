# host-preflight.ps1 -- is this computer suitable, before anything is changed?
#
# PowerShell counterpart to host-preflight.sh and to host_preflight.py in the web installer (same floors, same
# port list, same wording; test_installer_host_preflight.py keeps them in step).
#
#   Hardware floor   a new installation stops below 8 GB of memory or 4 CPU cores, and below 60 GB free on the
#                    drive that holds Docker's data; it warns below 16 GB of memory and when Docker itself may use
#                    less than 8 GB. An upgrade only warns (its own disk check covers the download).
#                    -SkipHardwareCheck covers memory and CPU (support cases); the disk floor is overridden by -Force.
#   Windows version  Windows 10 22H2, Windows 11, Windows Server 2022 and 2025 are supported. Any other version
#                    gets a plain "not supported yet" and stops unless -AllowUnsupportedWindows is given.
#   Docker backend   Docker Desktop should use its WSL 2 based engine; the Hyper-V engine gets a plain warning.
#   Processor        x64 (Intel or AMD) only: Windows on ARM stops with a plain message (Test-WindowsArchitecture), because
#                    the images are built for x86_64 and the download would stop there.
#   Ports            the ports docker-compose.yml really publishes (80 and 443 on every interface; the API,
#                    front-end and monitoring ports on 127.0.0.1), read from the compose file and .env. A port
#                    held by another program is reported with that program's name and stops the installation
#                    early (unless -SkipPortCheck). Ports this installation's own containers publish are fine.
#   Backup folder    Test-BackupHostPath: ./backups or a full path, creatable and writable, returned in the form
#                    .env and compose accept; less than 20 GB free is a warning.
#   Downloads        Get-PullFailureKind tells a full disk from a dropped connection in `docker compose pull` output.
#
# The functions named Get-...Verdict take plain values and print nothing, so they are tested without a real host.
# $script:HostPreflightCim, $script:HostPreflightPortProbe and $script:HostPreflightDocker are replaced by tests.
#
# Requires Write-Ok / Write-Info / Write-Warn / Write-Fail from the calling script.

# The same floors as host-preflight.sh, in MB: an "8 GB" machine reports a little less than 8192 MB.
# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

$script:HostMinMemMb = 7600
$script:HostRecommendedMemMb = 15200
$script:HostMinCpus = 4
$script:HostMinDiskMb = 61440

# -- Hardware ------------------------------------------------------------------

$script:HostPreflightCim = {
    $facts = @{ MemMb = $null; Cpus = $null; Caption = ""; Build = 0; ProductType = 0; Arch = "" }
    try {
        $computer = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop
        $facts.MemMb = [int]([double]$computer.TotalPhysicalMemory / 1MB)
        $facts.Cpus = [int]$computer.NumberOfLogicalProcessors
    } catch { }
    # The processor itself (an x64 program running on Windows on ARM still reports ARM64 here): 12 = ARM64, 9 = x64.
    try {
        $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1
        switch ([int]$cpu.Architecture) {
            12 { $facts.Arch = "arm64" }
            9 { $facts.Arch = "x64" }
            5 { $facts.Arch = "arm" }
            0 { $facts.Arch = "x86" }
        }
    } catch { }
    if (-not $facts.Arch) {
        $archName = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
        if ($archName -match '^(?i)ARM64$') { $facts.Arch = "arm64" } elseif ($archName -match '^(?i)(AMD64|x64)$') { $facts.Arch = "x64" }
    }
    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $facts.Caption = [string]$os.Caption
        $facts.Build = [int]$os.BuildNumber
        $facts.ProductType = [int]$os.ProductType
    } catch { }
    if ($null -eq $facts.Cpus) { $facts.Cpus = [Environment]::ProcessorCount }
    return [pscustomobject]$facts
}

function Format-HostGb {
    param([double]$Mb)
    return [string]::Format([System.Globalization.CultureInfo]::InvariantCulture, "{0:0.0} GB", ($Mb / 1024))
}

# The decision (pure). Mode install | upgrade. A value that could not be read is $null and is a warning, never a
# failure. DiskSource names where the free space was measured. Returns @{ Problems; Warnings; Blocking } where
# Blocking is $false when only -SkipHardwareCheck-able problems (memory, CPU) were found and Skip is set.
function Get-HardwareVerdict {
    param(
        [ValidateSet("install", "upgrade")][string]$Mode = "install",
        $MemMb = $null,
        $Cpus = $null,
        $DiskFreeMb = $null,
        [string]$DiskSource = "the drive that holds Docker's data",
        $DockerMemMb = $null,
        [bool]$Skip = $false,
        [bool]$ForceDisk = $false
    )

    $problems = New-Object System.Collections.Generic.List[string]
    $warnings = New-Object System.Collections.Generic.List[string]
    $kinds = New-Object System.Collections.Generic.List[string]
    if ($null -eq $MemMb) {
        $warnings.Add("The memory of this computer could not be measured. $($script:BrandName) needs at least 8 GB (16 GB recommended).")
    } elseif ([int]$MemMb -lt $script:HostMinMemMb) {
        $kinds.Add("memory")
        $problems.Add("This computer has $(Format-HostGb $MemMb) of memory. $($script:BrandName) needs at least 8 GB (16 GB recommended); with less, its services are slow or are stopped by the system.")
    } elseif ([int]$MemMb -lt $script:HostRecommendedMemMb) {
        $warnings.Add("This computer has $(Format-HostGb $MemMb) of memory. $($script:BrandName) runs with 8 GB, but 16 GB is recommended.")
    }
    if ($null -eq $Cpus) {
        $warnings.Add("The number of CPU cores could not be read. $($script:BrandName) needs at least 4.")
    } elseif ([int]$Cpus -lt $script:HostMinCpus) {
        $kinds.Add("cpu")
        $problems.Add("This computer has $Cpus CPU core(s). $($script:BrandName) needs at least 4.")
    }
    if ($Mode -eq "install") {
        if ($null -eq $DiskFreeMb) {
            $warnings.Add("The free disk space for Docker's data could not be measured. $($script:BrandName) needs at least 60 GB free.")
        } elseif ([double]$DiskFreeMb -lt $script:HostMinDiskMb) {
            if ($ForceDisk) {
                $warnings.Add("Only $(Format-HostGb $DiskFreeMb) is free on $DiskSource; $($script:BrandName) needs at least 60 GB free for its images, data and backups. Continuing because -Force was given.")
            } else {
                $kinds.Add("disk")
                $problems.Add("Only $(Format-HostGb $DiskFreeMb) is free on $DiskSource. $($script:BrandName) needs at least 60 GB free there for its images, data and backups.")
            }
        }
    }
    if ($null -ne $DockerMemMb -and [int]$DockerMemMb -gt 0 -and [int]$DockerMemMb -lt $script:HostMinMemMb -and ($null -eq $MemMb -or [int]$DockerMemMb -lt [int]$MemMb)) {
        $warnings.Add("Docker may use only $(Format-HostGb $DockerMemMb) of memory. Give it at least 8 GB (Docker Desktop: Settings > Resources).")
    }
    if ($Mode -ne "install") {
        # An upgrade only reports.
        $all = @($problems.ToArray()) + @($warnings.ToArray())
        return @{ Problems = @(); Warnings = $all; Blocking = $false }
    }
    if ($problems.Count -eq 0) { return @{ Problems = @(); Warnings = $warnings.ToArray(); Blocking = $false } }
    # -SkipHardwareCheck covers memory and CPU; the disk floor is overridden by -Force (handled above).
    if (-not $kinds.Contains("disk") -and $Skip) {
        $all = @($problems.ToArray()) + @($warnings.ToArray()) + @("Continuing below the minimum because -SkipHardwareCheck was given (for use with $($script:BrandName) support only).")
        return @{ Problems = @(); Warnings = $all; Blocking = $false }
    }
    return @{ Problems = $problems.ToArray(); Warnings = $warnings.ToArray(); Blocking = $true }
}

# Prints the hardware verdict. Returns $false when a new installation must stop.
function Test-HardwareFloor {
    param(
        [ValidateSet("install", "upgrade")][string]$Mode = "install",
        $DiskFreeMb = $null,
        [string]$DiskSource = "the drive that holds Docker's data",
        [bool]$Skip = $false,
        [bool]$ForceDisk = $false
    )

    $facts = & $script:HostPreflightCim
    $dockerMem = $null
    $info = & $script:HostPreflightDocker @("info", "--format", "{{.MemTotal}}")
    if ($info.ExitCode -eq 0 -and $info.Lines) {
        $raw = ([string]@($info.Lines)[0]).Trim()
        $bytes = 0L
        if ([long]::TryParse($raw, [ref]$bytes)) { $dockerMem = [int]($bytes / 1MB) }
    }
    $verdict = Get-HardwareVerdict -Mode $Mode -MemMb $facts.MemMb -Cpus $facts.Cpus -DiskFreeMb $DiskFreeMb -DiskSource $DiskSource -DockerMemMb $dockerMem -Skip $Skip -ForceDisk $ForceDisk
    foreach ($line in $verdict.Warnings) { Write-Warn $line }
    if (-not $verdict.Blocking) {
        if ($null -ne $facts.MemMb -and $verdict.Warnings.Count -eq 0) { Write-Ok "Memory $(Format-HostGb $facts.MemMb), $($facts.Cpus) CPU cores" }
        return $true
    }
    foreach ($line in $verdict.Problems) { Write-Fail $line }
    Write-Fail "Nothing was changed. Use a computer that meets the minimum. For memory and CPU, $($script:BrandName) support can continue with -SkipHardwareCheck; for disk space, free some space or use -Force."
    return $false
}

# -- Windows version -----------------------------------------------------------

# ProductType 1 = workstation, 2 = domain controller, 3 = server. Returns @{ Supported; IsServer; Label; Message }.
function Get-WindowsSupportVerdict {
    param([int]$Build = 0, [int]$ProductType = 1, [string]$Caption = "")

    $isServer = ($ProductType -eq 2 -or $ProductType -eq 3)
    $label = if ($Caption) { $Caption.Trim() } else { "Windows build $Build" }
    if ($Build -le 0) {
        return @{ Supported = $true; IsServer = $isServer; Label = $label; Message = "" }
    }
    if ($isServer) {
        if ($Build -eq 20348 -or $Build -ge 26100) {
            return @{ Supported = $true; IsServer = $true; Label = $label; Message = "$label (supported)." }
        }
        return @{ Supported = $false; IsServer = $true; Label = $label; Message = "$label is not supported yet. Supported: Windows 10 22H2, Windows 11, Windows Server 2022 and 2025." }
    }
    if ($Build -ge 19045) {
        return @{ Supported = $true; IsServer = $false; Label = $label; Message = "" }
    }
    return @{ Supported = $false; IsServer = $false; Label = $label; Message = "$label is not supported yet. Supported: Windows 10 version 22H2 (update Windows to the latest version), Windows 11, Windows Server 2022 and 2025." }
}

# Prints the Windows verdict. Returns $false when the installation must stop.
function Test-WindowsSupported {
    param([bool]$Override = $false)

    if ($env:OS -ne "Windows_NT") { return $true }
    $facts = & $script:HostPreflightCim
    $verdict = Get-WindowsSupportVerdict -Build $facts.Build -ProductType $facts.ProductType -Caption $facts.Caption
    if ($verdict.Supported) {
        if ($verdict.Message) { Write-Warn $verdict.Message } elseif ($verdict.Label) { Write-Ok $verdict.Label }
        return $true
    }
    if ($Override) {
        Write-Warn "$($verdict.Message) Continuing because -AllowUnsupportedWindows was given."
        return $true
    }
    Write-Fail "$($verdict.Message) Nothing was changed. Support can continue with -AllowUnsupportedWindows."
    return $false
}

# The processor. ErezAgent's images are built for x86_64 (Intel or AMD) only, so Windows on ARM would stop at the
# download; the message says so before anything is changed. The words match host-preflight.sh and
# host_preflight.py. Returns @{ Supported; Message }.
function Get-WindowsArchVerdict {
    param([string]$Architecture = "")

    if ($Architecture -eq "arm64" -or $Architecture -eq "arm") {
        return @{ Supported = $false; Message = "This computer has an ARM processor (Windows on ARM). $($script:BrandName)'s images are built for x86_64 (Intel or AMD) only, so Docker cannot download them here and the installation cannot continue. Nothing was changed. Install $($script:BrandName) on a computer with an Intel or AMD processor." }
    }
    return @{ Supported = $true; Message = "" }
}

# Prints the processor verdict. Returns $false when the installation must stop.
function Test-WindowsArchitecture {
    if ($env:OS -ne "Windows_NT") { return $true }
    $facts = & $script:HostPreflightCim
    $verdict = Get-WindowsArchVerdict -Architecture ([string]$facts.Arch)
    if ($verdict.Supported) { return $true }
    Write-Fail $verdict.Message
    return $false
}

# Docker Desktop's engine: "wsl2", "hyperv", or "" when it cannot be told (not Docker Desktop, daemon not answering).
function Get-DockerDesktopBackend {
    param([string]$OperatingSystem = "", [string]$KernelVersion = "")

    if ($OperatingSystem -notmatch 'Docker Desktop') { return "" }
    if ($KernelVersion -match '(?i)WSL2|microsoft-standard') { return "wsl2" }
    if ($KernelVersion) { return "hyperv" }
    return ""
}

$script:HostPreflightDocker = {
    param([string[]]$Arguments)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $lines = @(& docker @Arguments 2>$null)
        return @{ ExitCode = $LASTEXITCODE; Lines = $lines }
    } catch {
        return @{ ExitCode = 1; Lines = @() }
    } finally {
        $ErrorActionPreference = $previous
    }
}

function Write-DockerBackendNote {
    if ($env:OS -ne "Windows_NT") { return }
    $info = & $script:HostPreflightDocker @("info", "--format", "{{.OperatingSystem}}|{{.KernelVersion}}")
    if ($info.ExitCode -ne 0 -or -not $info.Lines) { return }
    $parts = ([string]$info.Lines[0]).Split('|', 2)
    $backend = Get-DockerDesktopBackend -OperatingSystem $parts[0] -KernelVersion ($(if ($parts.Count -gt 1) { $parts[1] } else { "" }))
    if ($backend -eq "hyperv") {
        Write-Warn "Docker Desktop is using its Hyper-V engine, not the WSL 2 based engine $($script:BrandName) is tested with. In Docker Desktop open Settings > General, turn on 'Use the WSL 2 based engine', select 'Apply & restart', then run this again."
    } elseif ($backend -eq "wsl2") {
        Write-Ok "Docker Desktop uses the WSL 2 based engine"
    }
}

# -- Ports ---------------------------------------------------------------------

# The host ports docker-compose.yml publishes for the services that start by default (services with a
# `profiles:` entry are optional and skipped). ${VAR:-default} is read from .env, else its default.
# Returns objects with Port, Address ("" = every interface, or 127.0.0.1) and Service.
function Get-ComposePublishedPorts {
    param(
        [string]$ComposeFile = "docker-compose.yml",
        [string]$EnvFile = ".env"
    )

    $envValues = @{}
    if ($EnvFile -and (Test-Path -LiteralPath $EnvFile)) {
        foreach ($line in [System.IO.File]::ReadAllLines((Resolve-Path -LiteralPath $EnvFile).ProviderPath)) {
            if ($line -match '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$') { $envValues[$Matches[1]] = $Matches[2].Trim().Trim('"').Trim("'") }
        }
    }
    $result = New-Object System.Collections.Generic.List[object]
    if (-not (Test-Path -LiteralPath $ComposeFile)) { return $result.ToArray() }
    $lines = [System.IO.File]::ReadAllLines((Resolve-Path -LiteralPath $ComposeFile).ProviderPath)
    $inServices = $false
    $service = ""
    $optional = $false
    $inPorts = $false
    $pending = New-Object System.Collections.Generic.List[object]
    $flush = {
        if ($service -and -not $optional) { foreach ($entry in $pending) { $result.Add($entry) } }
        $pending.Clear()
    }
    foreach ($raw in $lines) {
        $line = $raw.TrimEnd()
        if ($line -match '^\S') {
            . $flush
            $inServices = ($line -match '^services:\s*$')
            $service = ""
            continue
        }
        if (-not $inServices -or $line -match '^\s*(#|$)') { continue }
        if ($line -match '^  ([A-Za-z0-9_.-]+):\s*$') {
            . $flush
            $service = $Matches[1]
            $optional = $false
            $inPorts = $false
            continue
        }
        if ($line -match '^    profiles:') { $optional = $true; continue }
        if ($line -match '^    ports:\s*$') { $inPorts = $true; continue }
        if ($line -match '^    \S') { $inPorts = $false; continue }
        if ($inPorts -and $line -match '^\s+-\s*"?([^"]+)"?\s*$') {
            $spec = $Matches[1]
            $spec = [regex]::Replace($spec, '\$\{([A-Za-z_][A-Za-z0-9_]*)(:?-([^}]*))?\}', {
                param($m)
                $name = $m.Groups[1].Value
                if ($envValues.ContainsKey($name) -and $envValues[$name] -ne "") { return $envValues[$name] }
                return $m.Groups[3].Value
            })
            $parts = $spec.Split(':')
            $address = ""
            $hostPort = ""
            if ($parts.Count -eq 3) { $address = $parts[0]; $hostPort = $parts[1] }
            elseif ($parts.Count -eq 2) { $hostPort = $parts[0] }
            $hostPort = ($hostPort -split '/')[0]
            $number = 0
            if ([int]::TryParse($hostPort, [ref]$number) -and $number -gt 0 -and $number -le 65535) {
                $pending.Add([pscustomobject]@{ Port = $number; Address = $address; Service = $service })
            }
        }
    }
    . $flush
    return $result.ToArray()
}

# Who listens on a TCP port: @{ InUse = $true / $false / $null (cannot tell); Who = "<name> (process <id>)" or "" }.
$script:HostPreflightPortProbe = {
    param([int]$Port)
    $connections = $null
    try { $connections = @(Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction Stop) } catch { $connections = $null }
    if ($null -ne $connections) {
        if ($connections.Count -eq 0) { return @{ InUse = $false; Who = "" } }
        $owner = $connections[0].OwningProcess
        $who = ""
        try { $who = "$((Get-Process -Id $owner -ErrorAction Stop).ProcessName) (process $owner)" } catch { $who = "" }
        return @{ InUse = $true; Who = $who }
    }
    # No Get-NetTCPConnection (older systems, PowerShell on Linux or macOS): try to listen on the port ourselves.
    $listener = $null
    try {
        $listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Any, $Port)
        $listener.Start()
        return @{ InUse = $false; Who = "" }
    } catch {
        # Only "address in use" is a conflict; a port this account may not open (below 1024 without administrator
        # rights on Linux) cannot be told.
        $socketError = $_.Exception.InnerException
        if (-not $socketError) { $socketError = $_.Exception }
        if ($socketError -is [System.Net.Sockets.SocketException] -and $socketError.SocketErrorCode -eq [System.Net.Sockets.SocketError]::AddressAlreadyInUse) {
            return @{ InUse = $true; Who = "" }
        }
        return @{ InUse = $null; Who = "" }
    } finally {
        if ($listener) { try { $listener.Stop() } catch { } }
    }
}

# The host ports this installation's own containers (erezagent_*) publish: a re-run over a running installation
# finds them in use, and that is not a conflict.
function Get-OwnPublishedPorts {
    $result = & $script:HostPreflightDocker @("ps", "--filter", "name=^erezagent_", "--format", "{{.Ports}}")
    $ports = New-Object System.Collections.Generic.HashSet[int]
    if ($result.ExitCode -eq 0) {
        foreach ($line in @($result.Lines)) {
            foreach ($match in [regex]::Matches([string]$line, ':([0-9]+)->')) { [void]$ports.Add([int]$match.Groups[1].Value) }
        }
    }
    # The comma keeps the set whole: a plain return would unroll it into nothing (no ports) or a bare number.
    return , $ports
}

function Get-PortPurpose {
    param([int]$Port)
    if ($Port -eq 80 -or $Port -eq 443) { return "the $($script:BrandName) web server" }
    return "a service of $($script:BrandName)"
}

# The verdict for the probed ports (pure). Each entry: Port, InUse ($true/$false/$null), Who, Own, Key (the .env key
# that moves this port: API_PORT, FRONTEND_PORT or ""). Returns @{ Problems; Warnings }.
function Get-PortConflictVerdict {
    param([object[]]$Ports = @())

    $problems = New-Object System.Collections.Generic.List[string]
    $warnings = New-Object System.Collections.Generic.List[string]
    foreach ($entry in $Ports) {
        if ($entry.Own) { continue }
        if ($null -eq $entry.InUse) {
            $warnings.Add("Could not check whether port $($entry.Port) is free.")
            continue
        }
        if (-not $entry.InUse) { continue }
        $who = if ($entry.Who) { $entry.Who } else { "another program" }
        $key = if ($entry.Key) { " (or choose another port with $($entry.Key) in .env)" } else { "" }
        $problems.Add("Port $($entry.Port) is already used by $who on this computer. It is needed by $(Get-PortPurpose -Port $entry.Port). Stop or move that program$key, then run the installer again.")
    }
    return @{ Problems = $problems.ToArray(); Warnings = $warnings.ToArray() }
}

# Probes the published ports and prints the result. Returns $false when the installation must stop.
function Test-PublishedPorts {
    param(
        [string]$ComposeFile = "docker-compose.yml",
        [string]$EnvFile = ".env",
        [bool]$Skip = $false
    )

    $apiPort = Get-ConfiguredPort -EnvFile $EnvFile -Key "API_PORT" -Default 8000
    $frontendPort = Get-ConfiguredPort -EnvFile $EnvFile -Key "FRONTEND_PORT" -Default 3000
    $own = Get-OwnPublishedPorts
    $probed = New-Object System.Collections.Generic.List[object]
    $seen = @{}
    foreach ($published in (Get-ComposePublishedPorts -ComposeFile $ComposeFile -EnvFile $EnvFile)) {
        if ($seen.ContainsKey($published.Port)) { continue }
        $seen[$published.Port] = $true
        $isOwn = $own.Contains([int]$published.Port)
        $state = if ($isOwn) { @{ InUse = $true; Who = "" } } else { & $script:HostPreflightPortProbe $published.Port }
        $key = if ($published.Port -eq $apiPort) { "API_PORT" } elseif ($published.Port -eq $frontendPort) { "FRONTEND_PORT" } else { "" }
        $probed.Add([pscustomobject]@{ Port = $published.Port; InUse = $state.InUse; Who = [string]$state.Who; Own = $isOwn; Key = $key })
    }
    $verdict = Get-PortConflictVerdict -Ports $probed.ToArray()
    foreach ($line in $verdict.Warnings) { Write-Warn $line }
    if ($verdict.Problems.Count -eq 0) {
        Write-Ok ("Ports available: " + (($probed | ForEach-Object { $_.Port }) -join ", "))
        return $true
    }
    if ($Skip) {
        foreach ($line in $verdict.Problems) { Write-Warn $line }
        Write-Warn "Continuing although a port is in use because -SkipPortCheck was given: starting $($script:BrandName) will fail until the port is free."
        return $true
    }
    foreach ($line in $verdict.Problems) { Write-Fail $line }
    return $false
}

# -- Backup folder -------------------------------------------------------------

# Checks a backup folder the owner typed (the same rules as backup-folder.sh, plus Windows drive letters). Returns
# @{ Ok; Path (forward slashes, as .env and compose take it); Message (why it cannot be used); Warning }.
# The folder must be the default ./backups or a full path, use only letters, digits, space and . _ - / \ (it is
# written unquoted into .env and used in a compose volume), not be a system folder, and be creatable and writable
# by the person installing. Less than 20 GB free is a warning.
$script:BackupFolderDefault = "./backups"
$script:BackupFolderMinFreeMb = 20480

function Test-BackupHostPath {
    param([string]$Path)

    $fail = { param($m) return @{ Ok = $false; Path = ""; Message = $m; Warning = "" } }
    if (-not $Path) { return (& $fail "Enter a folder, or press Enter for the default ($($script:BackupFolderDefault)).") }
    if ($Path -notmatch '^([A-Za-z]:)?[A-Za-z0-9._/\\ -]+$') {
        return (& $fail "That folder name cannot be used: only letters, digits, space and . _ - / \ are allowed (no `$, #, quotes, or a colon other than after a drive letter).")
    }
    if ($Path -ne $Path.Trim()) { return (& $fail "The folder name may not start or end with a space.") }
    $normalised = $Path -replace '\\', '/'
    if ($normalised -eq $script:BackupFolderDefault -or $normalised -eq "$($script:BackupFolderDefault)/") {
        return @{ Ok = $true; Path = $script:BackupFolderDefault; Message = ""; Warning = "" }
    }
    if ($normalised -notmatch '^([A-Za-z]:/|/)') {
        return (& $fail "Enter the full path of the folder, for example D:\ErezAgent\backups, or press Enter for the default ($($script:BackupFolderDefault), inside this installation folder).")
    }
    $trimmed = $normalised.TrimEnd('/')
    $systemRoots = @("$($env:SystemRoot)", "$($env:ProgramFiles)", "$(${env:ProgramFiles(x86)})", "$($env:ProgramData)") | Where-Object { $_ } | ForEach-Object { ($_ -replace '\\', '/').TrimEnd('/').ToLowerInvariant() }
    $lower = $trimmed.ToLowerInvariant()
    $isSystem = ($lower -match '^[a-z]:$') -or ($lower -eq "")
    foreach ($root in $systemRoots) { if ($lower -eq $root -or $lower.StartsWith("$root/")) { $isSystem = $true } }
    foreach ($unix in @("/bin", "/boot", "/dev", "/etc", "/lib", "/lib64", "/proc", "/run", "/sbin", "/sys", "/usr", "/var", "/tmp")) {
        if ($lower -eq $unix) { $isSystem = $true }
    }
    if ($isSystem) { return (& $fail "$Path is a system folder. Choose a folder of its own, for example D:\ErezAgent\backups.") }
    if (-not (Test-Path -LiteralPath $Path)) {
        try { New-Item -ItemType Directory -Force -Path $Path -ErrorAction Stop | Out-Null }
        catch { return (& $fail "The folder $Path could not be created (no permission, or the disk or share is not available). Create it yourself or choose another folder.") }
    }
    $probe = Join-Path $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path) (".erezagent-write-test-" + [guid]::NewGuid().ToString("N"))
    try {
        [System.IO.File]::WriteAllText($probe, "ok")
        Remove-Item -LiteralPath $probe -Force
    } catch {
        return (& $fail "This account cannot write to $Path. Choose a folder you can write to, or give this account access first.")
    }
    $warning = ""
    try {
        $root = [System.IO.Path]::GetPathRoot((Resolve-Path -LiteralPath $Path).ProviderPath)
        $freeMb = ([System.IO.DriveInfo]::new($root)).AvailableFreeSpace / 1MB
        if ($freeMb -lt $script:BackupFolderMinFreeMb) {
            $warning = "Only $(Format-HostGb $freeMb) is free where $Path is. Backups and recovery points need room for about twice the size of your data; 20 GB or more is recommended."
        }
    } catch { }
    return @{ Ok = $true; Path = $trimmed; Message = ""; Warning = $warning }
}

# -- Downloads -----------------------------------------------------------------

# What a failed `docker compose pull` says: "disk_full", "network" or "other".
function Get-PullFailureKind {
    param([string[]]$Output = @())

    $text = ($Output -join "`n")
    if ($text -match '(?i)no space left on device|not enough space on the disk|disk quota exceeded') { return "disk_full" }
    if ($text -match '(?i)i/o timeout|TLS handshake timeout|connection reset|connection refused|no such host|temporary failure in name resolution|network is unreachable|unexpected EOF|dial tcp|context deadline exceeded|net/http') { return "network" }
    return "other"
}

# The plain message for a download that still failed after the retries.
function Get-PullFailureMessage {
    param([string]$Kind, [string]$Version, [bool]$Upgrade = $false)

    $unchanged = if ($Upgrade) { "Nothing was changed: the version you have keeps running." } else { "Nothing was started." }
    switch ($Kind) {
        "disk_full" { return "Could not download the v$Version images: the disk Docker uses is full. $unchanged Free some space (docker system df shows what Docker uses), then run this again." }
        "network" { return "Could not download the v$Version images: the internet connection dropped or is too slow. $unchanged Check the connection, then run this again; parts already downloaded are kept." }
        default { return "Could not download the v$Version images (see Docker's message above). $unchanged Run this again; if it keeps failing, send the message above to your provider. If the disk is full, free some space (docker system df shows what Docker uses)." }
    }
}

# `docker compose pull` with up to three attempts (waits 15 s and 45 s between them) for a dropped connection.
# A full disk is not retried. The environment variable EREZAGENT_VERSION may be set by the caller for this call.
# Returns @{ Ok; Kind; Output }.
$script:PullRunner = {
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $lines = @(& docker compose pull 2>&1 | ForEach-Object { $text = "$_"; Write-Host $text; $text })
        return @{ ExitCode = $LASTEXITCODE; Lines = $lines }
    } finally {
        $ErrorActionPreference = $previous
    }
}
$script:PullRetryDelays = @(15, 45)

function Invoke-ComposePullWithRetry {
    $attempt = 0
    $kind = "other"
    $output = @()
    while ($true) {
        $run = & $script:PullRunner
        if ($run.ExitCode -eq 0) { return @{ Ok = $true; Kind = ""; Output = $run.Lines } }
        $output = $run.Lines
        $kind = Get-PullFailureKind -Output $output
        if ($kind -eq "disk_full" -or $attempt -ge $script:PullRetryDelays.Count) { break }
        $wait = $script:PullRetryDelays[$attempt]
        $attempt++
        Write-Warn "The download did not finish. Trying again in $wait seconds (attempt $($attempt + 1) of $($script:PullRetryDelays.Count + 1))..."
        Start-Sleep -Seconds $wait
    }
    return @{ Ok = $false; Kind = $kind; Output = $output }
}
