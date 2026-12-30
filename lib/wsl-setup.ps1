# wsl-setup.ps1 -- ErezAgent on Windows runs inside WSL 2: install.ps1 prepares Windows and WSL, then hands over to
# install.sh inside the distribution, in the same window. Docker Desktop is not needed.
#
# Invoke-WslSetup -Options <hashtable>     the whole installation; returns the exit code for install.ps1
#   0 done, 1 stopped (the message says why), 3010 Windows must restart first (the installation continues by itself
#   after the next sign-in), any other code is the one install.sh ended with.
# Get-WindowsInstallRoute -ReleaseDir <folder> ...   "wsl", "wsl-upgrade", "desktop" or "refuse" (see the function)
# Read-WslInstallLocation / Write-WslInstallLocation  %ProgramData%\ErezAgent\install-location.json, the record of a
#   WSL installation that upgrade.ps1 and rollback.ps1 read. Read-WslInstallLocation returns $null when there is none.
# Get-WslConfigMerge -Text <.wslconfig> -MemMb <memory of this computer>   pure: the merged text and what changed
#
# The steps follow the plan of lib\wsl-facts.ps1 (Get-WslPlan). Every step looks at what is already there first, so the
# installer can be run again at any point; what was done is kept in setup-state.json (lib\wsl-resume.ps1).
#
# The runners below ($script:...Runner, $script:...Probe) are replaced by tests, together with those of wsl-facts.ps1,
# wsl-run.ps1 and wsl-resume.ps1. A test that runs install.ps1 itself sets $global:ErezAgentWslTestHooks to a script
# block, which is run here after the runners are defined.

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

if (-not (Get-Command Write-Ok -ErrorAction SilentlyContinue)) {
    function Write-Ok   { param($m) Write-Host "  [OK]  $m" -ForegroundColor Green }
    function Write-Warn { param($m) Write-Host "  [!]   $m" -ForegroundColor Yellow }
    function Write-Fail { param($m) Write-Host "  [ERR] $m" -ForegroundColor Red }
    function Write-Info { param($m) Write-Host "  [->]  $m" -ForegroundColor Cyan }
    function Write-Hr   { Write-Host ("-" * 60) -ForegroundColor DarkGray }
}
if (-not (Get-Command Get-ConfiguredPort -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot "docker-prereq.ps1") }
if (-not (Get-Command Get-WslPlan -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot "wsl-facts.ps1") }
if (-not (Get-Command Test-InteractiveSession -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot "upgrade-marker.ps1") }
if (-not (Get-Command Read-WslSetupState -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot "wsl-resume.ps1") }

$script:WslLinuxDir = "/opt/erezagent"
$script:WslDistributionImage = "Ubuntu-24.04"
# ErezAgent's memory floor inside WSL (lib\host-preflight.ps1 checks the computer itself).
$script:WslMemoryNeedMb = 8192
# install.sh --prepare-host: 10 means "restart the distribution and run me again"; that is done at most twice.
$script:WslPrepareRestartExit = 10
$script:WslPrepareRestartsMax = 2
if (-not $script:WslConfigPath) {
    $script:WslConfigPath = if ($env:USERPROFILE) { Join-Path $env:USERPROFILE ".wslconfig" } else { "" }
}

# -- The record of a WSL installation ----------------------------------------------

function Get-WslInstallLocationPath {
    return (Join-Path $script:ErezAgentProgramData "install-location.json")
}

# The record, or $null when this computer has no ErezAgent installation in WSL (or the file cannot be read).
function Read-WslInstallLocation {
    $path = Get-WslInstallLocationPath
    if (-not $script:ErezAgentProgramData -or -not (Test-Path -LiteralPath $path -PathType Leaf)) { return $null }
    try {
        $record = ConvertFrom-Json ([System.IO.File]::ReadAllText($path))
    } catch {
        return $null
    }
    if ($null -eq $record -or [string]$record.engine -ne "wsl" -or -not [string]$record.distribution -or -not [string]$record.linuxDir) { return $null }
    return $record
}

function Write-WslInstallLocation {
    param(
        [string]$Distribution = "ErezAgent",
        [string]$LinuxDir = "/opt/erezagent",
        [Parameter(Mandatory = $true)][string]$DataLocation,
        [Parameter(Mandatory = $true)][string]$Account,
        [Parameter(Mandatory = $true)][string]$Version,
        [Parameter(Mandatory = $true)][string]$WrapperVersion
    )

    $record = [ordered]@{
        engine = "wsl"
        distribution = $Distribution
        linuxDir = $LinuxDir
        dataLocation = $DataLocation
        account = $Account
        version = $Version
        wrapperVersion = $WrapperVersion
    }
    Write-ErezAgentTextFile -Path (Get-WslInstallLocationPath) -Text (ConvertTo-Json -InputObject $record)
}

# -- Which way install.ps1 goes ------------------------------------------------------

# Runs a program with its output captured and a time limit. Returns @{ ExitCode; Output }; ExitCode 127 when it could
# not be started, 124 when the time limit ended it.
function Invoke-CapturedProgram {
    param([Parameter(Mandatory = $true)][string]$FilePath, [string[]]$Arguments = @(), [int]$TimeoutSeconds = 60)

    $result = @{ ExitCode = 127; Output = "" }
    $process = $null
    try {
        $start = New-Object System.Diagnostics.ProcessStartInfo
        $start.FileName = $FilePath
        $start.Arguments = (@($Arguments | ForEach-Object { ConvertTo-NativeArgument $_ }) -join " ")
        $start.UseShellExecute = $false
        $start.RedirectStandardOutput = $true
        $start.RedirectStandardError = $true
        $start.RedirectStandardInput = $true
        $process = New-Object System.Diagnostics.Process
        $process.StartInfo = $start
        $null = $process.Start()
        $process.StandardInput.Close()
        $output = $process.StandardOutput.ReadToEndAsync()
        $null = $process.StandardError.ReadToEndAsync()
        if (-not $process.WaitForExit($TimeoutSeconds * 1000)) {
            try { $process.Kill() } catch { }
            $result.ExitCode = 124
            return $result
        }
        $process.WaitForExit()
        $result.ExitCode = $process.ExitCode
        $result.Output = [string]$output.Result
    } catch {
        $result.ExitCode = 127
    } finally {
        if ($null -ne $process) { $process.Dispose() }
    }
    return $result
}

# The ErezAgent containers on Docker Desktop (running or stopped): objects with Name, State, Project and Folder (the
# folder the installation was started from). Empty when Docker Desktop is not installed or does not answer.
$script:DesktopStackProbe = {
    $docker = ""
    $command = Get-Command "docker.exe" -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) { $docker = [string]$command.Path }
    if (-not $docker) {
        $desktop = Find-DockerDesktop
        if ($desktop) {
            $candidate = Join-Path (Split-Path -Parent $desktop) "resources\bin\docker.exe"
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { $docker = $candidate }
        }
    }
    if (-not $docker) { return @() }
    $answer = Invoke-CapturedProgram -FilePath $docker -Arguments @("ps", "--all", "--filter", "name=^erezagent_", "--format", '{{.Names}}|{{.State}}|{{.Label "com.docker.compose.project"}}|{{.Label "com.docker.compose.project.working_dir"}}') -TimeoutSeconds 30
    if ($answer.ExitCode -ne 0) { return @() }
    return @(foreach ($line in @($answer.Output -split "`r?`n" | Where-Object { $_.Trim() })) {
        $parts = $line.Trim().Split("|")
        [pscustomobject]@{
            Name = $parts[0]
            State = $(if ($parts.Count -gt 1) { $parts[1] } else { "" })
            Project = $(if ($parts.Count -gt 2) { $parts[2] } else { "" })
            Folder = $(if ($parts.Count -gt 3) { $parts[3] } else { "" })
        }
    })
}

function Get-DesktopErezAgentStack {
    return @(& $script:DesktopStackProbe | Where-Object { $_ -and $_.Name })
}

function Test-SameFolder {
    param([string]$First, [string]$Second)
    if (-not $First -or -not $Second) { return $false }
    $a = $First.Replace("/", "\").TrimEnd("\")
    $b = $Second.Replace("/", "\").TrimEnd("\")
    return [string]::Equals($a, $b, [System.StringComparison]::OrdinalIgnoreCase)
}

# Which way install.ps1 goes on Windows:
#   "desktop"      today's installation on Docker Desktop: this folder already holds an installation that runs there
#                  (its .env and its containers, or an upgrade of it that did not finish), or EREZAGENT_WINDOWS_ENGINE
#                  is docker-desktop (kept for installations made before this release, and for support)
#   "wsl-upgrade"  -Upgrade on a computer that has ErezAgent in WSL: upgrade.ps1 does it
#   "wsl"          everything else: a new installation, -Recover, -PrepareOnly, or a run over a WSL installation
function Get-WindowsInstallRoute {
    param(
        [Parameter(Mandatory = $true)][string]$ReleaseDir,
        [bool]$Upgrade = $false,
        [bool]$MarkerFlag = $false,
        [bool]$WslOnly = $false
    )

    if ("$($env:EREZAGENT_WINDOWS_ENGINE)".Trim() -ieq "docker-desktop") { return "desktop" }
    if ($null -ne (Read-WslInstallLocation)) {
        if ($Upgrade) { return "wsl-upgrade" }
        return "wsl"
    }
    if ($WslOnly) { return "wsl" }
    if ($Upgrade -or $MarkerFlag) { return "desktop" }
    if (Test-Path -LiteralPath (Join-Path (Join-Path $ReleaseDir "install-state") "upgrade-in-progress.json") -PathType Leaf) { return "desktop" }
    if (Test-Path -LiteralPath (Join-Path $ReleaseDir ".env") -PathType Leaf) {
        foreach ($container in (Get-DesktopErezAgentStack)) {
            if (Test-SameFolder $container.Folder $ReleaseDir) { return "desktop" }
        }
    }
    return "wsl"
}

# -- .wslconfig -----------------------------------------------------------------------

# A size from .wslconfig ("8GB", "8192MB", "16G") in MB, or $null when it cannot be read.
function ConvertFrom-WslSize {
    param([string]$Value)
    $match = [regex]::Match("$Value".Trim(), '^(?i)([0-9]+)\s*(GB|G|MB|M|KB|K|TB|T)?$')
    if (-not $match.Success) { return $null }
    $number = [double]$match.Groups[1].Value
    switch -Regex ($match.Groups[2].Value.ToUpperInvariant()) {
        '^T' { return [long]($number * 1024 * 1024) }
        '^G' { return [long]($number * 1024) }
        '^M' { return [long]$number }
        '^K' { return [long][math]::Floor($number / 1024) }
        default { return [long][math]::Floor($number / 1024 / 1024) }
    }
}

# Sets key=value in [section] of an ini text (a list of lines): replaces the key's value, or adds it at the end of the
# section, or adds the section. Returns the new list.
function Set-IniValue {
    param([System.Collections.Generic.List[string]]$Lines, [string]$Section, [string]$Key, [string]$Value)

    $inSection = $false
    $sectionEnd = -1
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        $line = $Lines[$i]
        $header = [regex]::Match($line, '^\s*\[([^\]]+)\]\s*$')
        if ($header.Success) {
            $inSection = ($header.Groups[1].Value.Trim() -ieq $Section)
            if ($inSection) { $sectionEnd = $i }
            continue
        }
        if (-not $inSection) { continue }
        if ($line.Trim()) { $sectionEnd = $i }
        if ($line -match ('^\s*' + [regex]::Escape($Key) + '\s*=')) {
            $Lines[$i] = "$Key=$Value"
            return $Lines
        }
    }
    if ($sectionEnd -ge 0) {
        $Lines.Insert($sectionEnd + 1, "$Key=$Value")
        return $Lines
    }
    while ($Lines.Count -gt 0 -and -not $Lines[$Lines.Count - 1].Trim()) { $Lines.RemoveAt($Lines.Count - 1) }
    if ($Lines.Count -gt 0) { $Lines.Add("") }
    $Lines.Add("[$Section]")
    $Lines.Add("$Key=$Value")
    return $Lines
}

function Get-IniValue {
    param([string[]]$Lines, [string]$Section, [string]$Key)
    $inSection = $false
    foreach ($line in $Lines) {
        $header = [regex]::Match($line, '^\s*\[([^\]]+)\]\s*$')
        if ($header.Success) { $inSection = ($header.Groups[1].Value.Trim() -ieq $Section); continue }
        if ($inSection) {
            $match = [regex]::Match($line, '^\s*' + [regex]::Escape($Key) + '\s*=\s*(.*?)\s*$')
            if ($match.Success) { return $match.Groups[1].Value }
        }
    }
    return $null
}

# The merged .wslconfig (pure). Never replaces the file's other settings. [general] instanceIdleTimeout=-1 keeps the
# distribution running when no window is open. [wsl2] memory is set only when half of this computer's memory (WSL's
# own default) is below what ErezAgent needs: the larger of 8 GB and 60% of the memory, never more than the memory less
# 4 GB (2 GB on a computer with less than 12 GB), and never lower than a value that is already there.
# Returns @{ Text; Changed; Memory ("" or the value written); Note (a sentence when an existing value was kept) }.
function Get-WslConfigMerge {
    param([AllowEmptyString()][string]$Text = "", $MemMb = $null)

    $eol = if ($Text -match "`r`n" -or -not $Text) { "`r`n" } else { "`n" }
    $lines = New-Object System.Collections.Generic.List[string]
    if ($Text) {
        foreach ($line in ($Text -split "`r?`n")) { $lines.Add($line) }
        if ($lines.Count -gt 0 -and $lines[$lines.Count - 1] -eq "") { $lines.RemoveAt($lines.Count - 1) }
    }
    $original = @($lines)
    $memory = ""
    $note = ""

    if ((Get-IniValue -Lines $original -Section "general" -Key "instanceIdleTimeout") -ne "-1") {
        $lines = Set-IniValue -Lines $lines -Section "general" -Key "instanceIdleTimeout" -Value "-1"
    }
    if ($null -ne $MemMb -and [long]$MemMb -gt 0) {
        $total = [long]$MemMb
        if (($total / 2) -lt $script:WslMemoryNeedMb) {
            $target = [math]::Max([double]$script:WslMemoryNeedMb, [math]::Floor($total * 0.6))
            # Windows keeps 4 GB; below 12 GB in the computer it keeps 2 GB, so an 8 GB computer still gives most of it.
            $keep = if ($total -lt 12288) { 2048 } else { 4096 }
            $target = [math]::Min($target, [double]($total - $keep))
            $targetGb = [long][math]::Floor($target / 1024)
            if ($targetGb * 1024 -gt ($total / 2)) {
                $existingText = Get-IniValue -Lines $original -Section "wsl2" -Key "memory"
                $existing = if ($null -ne $existingText) { ConvertFrom-WslSize $existingText } else { $null }
                if ($null -ne $existingText -and $null -eq $existing) {
                    $note = "The memory setting '$existingText' in .wslconfig was kept: it is not a size this installer reads."
                } elseif ($null -ne $existing -and $existing -ge ($targetGb * 1024)) {
                    $note = ""
                } else {
                    $memory = "$($targetGb)GB"
                    $lines = Set-IniValue -Lines $lines -Section "wsl2" -Key "memory" -Value $memory
                }
            }
        }
    }
    $changed = (($lines -join "`n") -ne ($original -join "`n"))
    $merged = if ($lines.Count -gt 0) { ($lines -join $eol) + $eol } else { "" }
    return [pscustomobject]@{ Text = $merged; Changed = $changed; Memory = $memory; Note = $note }
}

# Merges this account's .wslconfig, after a copy of the old file next to it. Returns the merge result.
function Update-WslConfigFile {
    param($MemMb = $null)

    $path = $script:WslConfigPath
    $text = ""
    if (Test-Path -LiteralPath $path -PathType Leaf) { $text = [System.IO.File]::ReadAllText($path) }
    $merge = Get-WslConfigMerge -Text $text -MemMb $MemMb
    if ($merge.Changed) {
        if (Test-Path -LiteralPath $path -PathType Leaf) {
            Copy-Item -LiteralPath $path -Destination ("$path.erezagent-backup-" + (Get-Date -Format "yyyyMMdd-HHmmss")) -Force
        }
        [System.IO.File]::WriteAllText($path, $merge.Text, (New-Object System.Text.UTF8Encoding($false)))
    }
    return $merge
}

# -- Folders on Windows -----------------------------------------------------------------

# Folder permissions, set with icacls by well-known SIDs (the same in every language of Windows): SYSTEM and
# Administrators full control, Users read only, nothing inherited, owner Administrators. The data folder also gives
# the installing account full control (WSL opens the distribution's disk on its behalf). Returns "" or the reason.
$script:FolderLockRunner = {
    param([string]$Path, [string]$AccountSid)
    $icacls = if ($env:SystemRoot) { Join-Path $env:SystemRoot "System32\icacls.exe" } else { "icacls.exe" }
    $grants = @("*S-1-5-18:(OI)(CI)F", "*S-1-5-32-544:(OI)(CI)F", "*S-1-5-32-545:(OI)(CI)RX")
    if ($AccountSid) { $grants += "*$($AccountSid):(OI)(CI)F" }
    # The grants go on the folder only: on a file a container-inherit grant is refused after /inheritance:r has removed
    # everything, which leaves a file nobody can open. The files directly in it are reset to inherit them (this also
    # repairs a file an earlier installer left that way). Subfolders keep their own permissions: the data folder holds
    # the distribution's disk, which WSL grants to its virtual machine, and bin\ and logs\ are locked by the host script.
    $answer = Invoke-CapturedProgram -FilePath $icacls -Arguments (@($Path, "/inheritance:r", "/grant:r") + $grants + @("/C", "/Q")) -TimeoutSeconds 300
    if ($answer.ExitCode -ne 0) { return "icacls ended with code $($answer.ExitCode)" }
    $files = if (Test-Path -LiteralPath $Path -PathType Container) { @(Get-ChildItem -LiteralPath $Path -Force | Where-Object { -not $_.PSIsContainer }) } else { @() }
    foreach ($file in $files) {
        $answer = Invoke-CapturedProgram -FilePath $icacls -Arguments @($file.FullName, "/reset", "/C", "/Q") -TimeoutSeconds 300
        if ($answer.ExitCode -ne 0) { return "icacls ended with code $($answer.ExitCode)" }
    }
    $answer = Invoke-CapturedProgram -FilePath $icacls -Arguments @($Path, "/setowner", "*S-1-5-32-544", "/T", "/C", "/Q") -TimeoutSeconds 300
    if ($answer.ExitCode -ne 0) { return "icacls ended with code $($answer.ExitCode)" }
    return ""
}

# Creates the folder when needed and limits who may change it. Returns $true when it is locked.
function Lock-ErezAgentFolder {
    param([Parameter(Mandatory = $true)][string]$Path, [bool]$AccountFull = $false)
    try {
        if (-not (Test-Path -LiteralPath $Path -PathType Container)) { $null = New-Item -ItemType Directory -Force -Path $Path }
        $sid = if ($AccountFull) { [System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value } else { "" }
        $problem = [string](& $script:FolderLockRunner $Path $sid)
    } catch {
        $problem = $_.Exception.Message
    }
    if ($problem) {
        Write-Fail "The permissions of $Path could not be set so that only administrators can change it ($problem)."
        return $false
    }
    return $true
}

# -- Running things -----------------------------------------------------------------------

$script:DismRunner = {
    param([string]$Feature)
    $dism = if ($env:SystemRoot) { Join-Path $env:SystemRoot "System32\dism.exe" } else { "dism.exe" }
    return (Invoke-CapturedProgram -FilePath $dism -Arguments @("/online", "/enable-feature", "/featurename:$Feature", "/all", "/norestart") -TimeoutSeconds 1800).ExitCode
}

$script:RestartRunner = { Restart-Computer -Force }

$script:ElevateRunner = {
    param([string]$Program, [string]$Arguments, [string]$WorkingDirectory)
    $process = Start-Process -FilePath $Program -ArgumentList $Arguments -WorkingDirectory $WorkingDirectory -Verb RunAs -Wait -PassThru
    return $process.ExitCode
}

$script:HostScriptRunner = {
    param([string]$Path, [string]$Distribution, [string]$LinuxDir, [bool]$Expose)
    $global:LASTEXITCODE = 0
    & $Path register -Distribution $Distribution -LinuxDir $LinuxDir -Expose:$Expose | Out-Host
    return $LASTEXITCODE
}

$script:WslNoWindowsDocker = { param([string[]]$Arguments) return @{ ExitCode = 1; Lines = @() } }

# -- Questions ------------------------------------------------------------------------------

function Read-WslYesNo {
    param([string]$Prompt, [bool]$Default = $true)
    $answer = "$(Read-Host $Prompt)".Trim()
    if (-not $answer) { return $Default }
    return ($answer -match '^(?i)(y|yes)$')
}

# -- The steps ---------------------------------------------------------------------------------

function Get-WslSetupAccount {
    return [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
}

# Turns on WSL 2: WSL's own installer first, then the two Windows features directly where they are still off (an
# older wsl.exe that does not know --no-distribution). Judged by what Windows reports afterwards, never by the words
# or the exit code of wsl.exe. Returns @{ Ok; Restart }.
function Invoke-WslStepEnable {
    param($Step)

    Write-Info "Turning on WSL 2 (this can take a few minutes)..."
    $null = Invoke-Wsl -Arguments @("--install", "--no-distribution", "--web-download") -Console
    $restart = [bool]$Step.Restart
    $machine = & $script:WslMachineProbe
    $features = @()
    if ($machine.VirtualMachinePlatform -ne $true) { $features += "VirtualMachinePlatform" }
    if ($machine.LinuxSubsystem -ne $true -and -not (Get-WslExePath)) { $features += "Microsoft-Windows-Subsystem-Linux" }
    foreach ($feature in $features) {
        Write-Info "Turning on the Windows feature $feature..."
        $code = & $script:DismRunner $feature
        if ($code -eq 3010) { $restart = $true; continue }
        if ($code -ne 0) {
            Write-Fail "Windows could not turn on the feature $feature (code $code). Install all Windows updates, restart the computer, then run this installer again."
            return @{ Ok = $false; Restart = $false }
        }
        $restart = $true
    }
    return @{ Ok = $true; Restart = $restart }
}

function Invoke-WslStepUpdate {
    Write-Info "Updating WSL (this downloads it from Microsoft)..."
    $null = Invoke-Wsl -Arguments @("--update", "--web-download") -Console
    return @{ Ok = $true; Restart = $false }
}

# The memory setting applies from the next start of WSL. When nothing but this installer's own distribution runs, WSL
# is stopped now so the checks inside the distribution see the new share; when another distribution runs (Docker
# Desktop, for example), it is not stopped and the person is told how to apply the setting.
function Restart-WslForMemory {
    $answer = Invoke-Wsl -Arguments @("--list", "--running", "--quiet") -TimeoutSeconds 60
    if ($answer.ExitCode -ne 0) { return }
    $running = @($answer.Output -split "`n" | ForEach-Object { ($_ -replace "`0", "").Trim() } | Where-Object { $_ })
    if ($running.Count -eq 0) { return }
    $others = @($running | Where-Object { $_ -ne $script:WslDistributionName })
    if ($others.Count -gt 0) {
        Write-Warn "The new memory setting applies the next time WSL starts. Other WSL distributions are running now ($($others -join ', ')); to apply it now, close them, run wsl --shutdown and start this installer again."
        return
    }
    $stop = Invoke-Wsl -Arguments @("--shutdown") -TimeoutSeconds 120
    if ($stop.ExitCode -eq 0) { Write-Ok "WSL was restarted so the new memory setting applies" }
}

function Invoke-WslStepConfigure {
    param($Facts)

    if (-not $script:WslConfigPath) {
        Write-Warn "This account has no profile folder, so .wslconfig was not changed."
        return @{ Ok = $true; Restart = $false }
    }
    try {
        $merge = Update-WslConfigFile -MemMb $Facts.MemMb
    } catch {
        Write-Fail "The WSL settings file $($script:WslConfigPath) could not be written ($($_.Exception.Message))."
        return @{ Ok = $false; Restart = $false }
    }
    if ($merge.Note) { Write-Warn $merge.Note }
    if ($merge.Changed) {
        $what = "keep the distribution running when no window is open"
        if ($merge.Memory) { $what += ", and give WSL $($merge.Memory) of memory" }
        Write-Ok "WSL settings for this Windows account updated in $($script:WslConfigPath) ($what). A copy of the earlier file is next to it."
        Write-Info "These settings apply to every WSL distribution of this account, Docker Desktop included, from the next time WSL starts."
        if ($merge.Memory) { Restart-WslForMemory }
    } else {
        Write-Ok "WSL settings for this Windows account are already in place"
    }
    return @{ Ok = $true; Restart = $false }
}

function Test-WslDistributionPresent {
    $answer = Invoke-Wsl -Arguments @("--list", "--quiet") -TimeoutSeconds 60
    if ($answer.ExitCode -ne 0) { return $false }
    return (@($answer.Output -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -eq $script:WslDistributionName }).Count -gt 0)
}

function Invoke-WslStepCreate {
    param([string]$DataLocation)

    if (-not (Lock-ErezAgentFolder -Path $DataLocation -AccountFull $true)) { return @{ Ok = $false; Restart = $false } }
    Write-Info "Creating the Linux distribution '$($script:WslDistributionName)' (Ubuntu 24.04, downloaded from Microsoft)..."
    $null = Invoke-Wsl -Arguments @("--install", $script:WslDistributionImage, "--name", $script:WslDistributionName, "--location", $DataLocation, "--no-launch") -Console
    if (-not (Test-WslDistributionPresent)) {
        Write-Fail "The Linux distribution '$($script:WslDistributionName)' could not be created. Check the internet connection of this computer, then run this installer again."
        return @{ Ok = $false; Restart = $false }
    }
    Write-Ok "Linux distribution '$($script:WslDistributionName)' created in $DataLocation"
    return @{ Ok = $true; Restart = $false }
}

# The bash script that copies the release folder into the distribution. A folder that already holds an installation
# (.env) is left as it is: install.sh and upgrade.sh look after its files from then on.
$script:WslCopyScript = @'
set -eu
src="$EREZAGENT_COPY_SOURCE"
dest="$EREZAGENT_COPY_DEST"
rel="$EREZAGENT_COPY_SCRIPT"
if [ -f "$dest/.env" ] && [ -f "$dest/$rel" ]; then echo "kept"; exit 3; fi
if [ ! -f "$src/$rel" ]; then echo "missing $rel"; exit 2; fi
parent="$(dirname "$dest")"
mkdir -p "$parent"
staging="$(mktemp -d "$parent/.erezagent-release.XXXXXX")"
trap 'rm -rf "$staging"' EXIT
tar -C "$src" --exclude=./.env --exclude='./.env.*' --exclude=./.git --exclude=./backups --exclude=./backups-external \
    --exclude=./install-state --exclude='./*.backup-*' --exclude=./docker-compose.override.yml --exclude=./vault \
    --exclude=./repos --exclude=./licenses -cf - . | tar -C "$staging" --no-same-owner -xf -
find "$staging" -type d -exec chmod 755 {} +
find "$staging" -type f -exec chmod 644 {} +
find "$staging" -type f -print0 | while IFS= read -r -d '' file; do
    case "$file" in
        *.sh|*/env.example|*/VERSION) sed -i 's/\r$//' "$file" ;;
    esac
    if [ "$(head -c 2 "$file")" = '#!' ]; then
        sed -i 's/\r$//' "$file"
        chmod 755 "$file"
    fi
done
chown -R 0:0 "$staging"
mkdir -p "$dest"
chmod 755 "$dest"
cp -a "$staging/." "$dest/"
echo "copied"
'@

# Copies the release folder into the distribution (modes set for the scripts, line ends made Linux ones). Returns
# @{ Ok; Kept }.
function Copy-WslRelease {
    param([Parameter(Mandatory = $true)][string]$SourcePath, [Parameter(Mandatory = $true)][string]$ScriptRelative)

    $answer = Invoke-WslCommand -Distribution $script:WslDistributionName -User "root" -Command @("bash", "-s") -InputText $script:WslCopyScript -TimeoutSeconds 1800 -Variables @{ EREZAGENT_COPY_SOURCE = $SourcePath; EREZAGENT_COPY_DEST = $script:WslLinuxDir; EREZAGENT_COPY_SCRIPT = $ScriptRelative }
    if ($answer.ExitCode -eq 3) {
        Write-Ok "The installation in $($script:WslLinuxDir) is kept as it is"
        return @{ Ok = $true; Kept = $true }
    }
    if ($answer.ExitCode -ne 0) {
        Write-Fail "The $($script:BrandName) release could not be copied into the distribution."
        foreach ($line in @("$($answer.Text)" -split "`n" | Where-Object { $_.Trim() } | Select-Object -Last 5)) { Write-Host "        $line" }
        return @{ Ok = $false; Kept = $false }
    }
    Write-Ok "$($script:BrandName) release copied to $($script:WslLinuxDir) in the distribution"
    return @{ Ok = $true; Kept = $false }
}

# install.sh --prepare-host inside the distribution, in this window. Exit 10 asks for a restart of the distribution
# (its new settings apply then): it is restarted and the same command runs again, at most twice.
function Invoke-WslPrepareHost {
    param([string]$ScriptRelative, [string[]]$Flags = @(), [hashtable]$Variables = @{})

    # No switches given: the flags arrive as $null, which an array addition would turn into one empty argument.
    $command = @("bash", $ScriptRelative, "--prepare-host") + @($Flags | Where-Object { $null -ne $_ -and "$_" -ne "" })
    $restarts = 0
    while ($true) {
        $answer = Invoke-WslCommand -Distribution $script:WslDistributionName -User "root" -WorkingDirectory $script:WslLinuxDir -Command $command -Variables $Variables -Console
        if ($answer.ExitCode -eq 0) { return $true }
        if ($answer.ExitCode -eq $script:WslPrepareRestartExit -and $restarts -lt $script:WslPrepareRestartsMax) {
            $restarts++
            Write-Info "Restarting the distribution '$($script:WslDistributionName)' so its new settings apply..."
            $null = Invoke-Wsl -Arguments @("--terminate", $script:WslDistributionName) -TimeoutSeconds 120
            continue
        }
        if ($answer.ExitCode -eq $script:WslPrepareRestartExit) {
            Write-Fail "The distribution '$($script:WslDistributionName)' still asks for a restart. Restart Windows, then run this installer again."
        } else {
            Write-Fail "The distribution '$($script:WslDistributionName)' could not be prepared (see the messages above). Fix what they name, then run this installer again."
        }
        return $false
    }
}

# The installed version, from the installation's .env (only that one line is read), or "".
function Get-WslInstalledVersion {
    $answer = Invoke-WslCommand -Distribution $script:WslDistributionName -User "root" -Command @("sed", "-n", "s/^EREZAGENT_VERSION=//p", "$($script:WslLinuxDir)/.env") -TimeoutSeconds 60
    if ($answer.ExitCode -ne 0) { return "" }
    $value = @("$($answer.Output)" -split "`n" | ForEach-Object { $_.Trim().Trim('"').Trim("'") } | Where-Object { $_ }) | Select-Object -First 1
    if ($value -match '^[0-9]+\.[0-9]+\.[0-9]+$') { return $value }
    return ""
}

# The folder that holds installer\windows\*.ps1 of this release, or "".
function Get-WslWindowsScriptsFolder {
    param([string]$ScriptDir, [string]$ReleaseDir)
    foreach ($candidate in @((Join-Path $ScriptDir "windows"), (Join-Path (Join-Path $ReleaseDir "installer") "windows"))) {
        if (Test-Path -LiteralPath (Join-Path $candidate "erezagent-host.ps1") -PathType Leaf) { return $candidate }
    }
    return ""
}

function Invoke-WslStepRegister {
    param($Options)

    $bin = Join-Path $script:ErezAgentProgramData "bin"
    $source = Get-WslWindowsScriptsFolder -ScriptDir $Options.ScriptDir -ReleaseDir $Options.ReleaseDir
    if (-not $source) {
        Write-Fail "The file erezagent-host.ps1 is missing from this release folder (installer\windows). Download the complete release again, then run this installer again."
        return @{ Ok = $false; Restart = $false }
    }
    # The host script runs from bin\ and loads wsl-run.ps1 next to it; it locks bin\ itself.
    if (-not (Test-Path -LiteralPath $bin -PathType Container)) { $null = New-Item -ItemType Directory -Force -Path $bin }
    foreach ($file in @(Get-ChildItem -LiteralPath $source -Filter "*.ps1" -File)) {
        Copy-Item -LiteralPath $file.FullName -Destination (Join-Path $bin $file.Name) -Force
    }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "wsl-run.ps1") -Destination (Join-Path $bin "wsl-run.ps1") -Force
    # The product name of the host task's messages: brand.ps1 and the brand.env this installer uses (brand.ps1).
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -Destination (Join-Path $bin "brand.ps1") -Force
    if ($script:BrandFile -and (Test-Path -LiteralPath $script:BrandFile -PathType Leaf)) { Copy-Item -LiteralPath $script:BrandFile -Destination (Join-Path $bin "brand.env") -Force }
    else { Remove-Item -LiteralPath (Join-Path $bin "brand.env") -Force -ErrorAction SilentlyContinue }
    $expose = -not [bool]$Options.NoExpose
    if (-not $Options.NoExpose -and $Options.Interactive) {
        $expose = Read-WslYesNo -Prompt "  Reach $($script:BrandName) from other devices on your network (the phone app, other computers)? [Y/n]" -Default $true
    }
    $hostScript = Join-Path $bin "erezagent-host.ps1"
    Write-Info "Setting up starting with Windows$(if ($expose) { ' and access from your network' })..."
    $code = 1
    try {
        $code = & $script:HostScriptRunner $hostScript $script:WslDistributionName $script:WslLinuxDir $expose
    } catch {
        Write-Fail "Starting with Windows could not be set up ($($_.Exception.Message))."
        $code = 1
    }
    if ($code -ne 0) {
        Write-Fail "$($script:BrandName) is installed in WSL, but starting with Windows is not set up yet. Run this installer again to finish it."
        return @{ Ok = $false; Restart = $false }
    }
    $script:WslSetupExposed = $expose
    return @{ Ok = $true; Restart = $false }
}

# -- Arguments for install.sh ----------------------------------------------------------------

function Get-WslInstallShFlags {
    param($Options, [string]$EnvFileLinux = "")

    $flags = New-Object System.Collections.Generic.List[string]
    if ($Options.Recover) {
        $flags.Add("--recover")
        if ($Options.NonInteractive) { $flags.Add("--non-interactive") }
        if ($Options.Yes) { $flags.Add("--yes") }
        if ($Options.Point) { $flags.Add("--point"); $flags.Add([string]$Options.Point) }
        if ($Options.Resume) { $flags.Add("--resume") }
        if ($Options.UseInstallerVersion) { $flags.Add("--use-installer-version") }
        if ($Options.KeepWork) { $flags.Add("--keep-work") }
        if ($Options.ReplaceExistingVolumes) { $flags.Add("--replace-existing-volumes") }
        if ($Options.Force) { $flags.Add("--force") }
        return $flags.ToArray()
    }
    $flags.Add("--install-docker")
    if ($Options.NonInteractive) { $flags.Add("--non-interactive") }
    if ($Options.Yes) { $flags.Add("--yes") }
    if ($Options.Force) { $flags.Add("--force") }
    if ($Options.WithAndroid) { $flags.Add("--with-android") }
    if ($Options.SkipHardwareCheck) { $flags.Add("--skip-hardware-check") }
    if ($Options.SkipPortCheck) { $flags.Add("--skip-port-check") }
    if ($Options.ContinueUpgrade) { $flags.Add("--continue-upgrade") }
    if ($Options.RollbackUpgrade) { $flags.Add("--rollback-upgrade") }
    if ($EnvFileLinux) { $flags.Add("--env-file"); $flags.Add($EnvFileLinux) }
    return $flags.ToArray()
}

# The checks of this computer that install.sh --prepare-host repeats inside the distribution. With -PrepareOnly and
# -EnvFile (the web installer) the adapted copy of the settings file is placed in the distribution at the same time.
function Get-WslPrepareFlags {
    param($Options, [string]$EnvFileLinux = "")
    $flags = @()
    if ($Options.SkipHardwareCheck) { $flags += "--skip-hardware-check" }
    if ($Options.SkipPortCheck) { $flags += "--skip-port-check" }
    if ($Options.Force) { $flags += "--force" }
    if ($Options.PrepareOnly -and $EnvFileLinux) { $flags += @("--env-file", $EnvFileLinux) }
    return $flags
}

# The EREZAGENT_RECOVER_* values of an unattended recovery, for the distribution (never on a command line). A folder
# on a drive of this computer becomes its /mnt/<drive>/... path. Returns @{ Variables; Problem }.
function Get-WslRecoverVariables {
    $variables = @{}
    foreach ($item in @(Get-ChildItem Env: | Where-Object { $_.Name -like "EREZAGENT_RECOVER_*" })) {
        $value = [string]$item.Value
        if ($item.Name -in @("EREZAGENT_RECOVER_FOLDER", "EREZAGENT_RECOVER_BACKUP_PATH", "EREZAGENT_RECOVER_CA_BUNDLE") -and ($value -match '^[A-Za-z]:[\\/]' -or $value -match '^[\\/]{2}')) {
            $translated = ConvertTo-WslPath -Path $value
            if ($translated.Reason) { return @{ Variables = @{}; Problem = "$($item.Name): $($translated.Reason)" } }
            $value = $translated.Path
        }
        $variables[$item.Name] = $value
    }
    return @{ Variables = $variables; Problem = "" }
}

# -- Checks before anything is changed ----------------------------------------------------------

# The release folder (where install.ps1 is started, with docker-compose.yml) and the folder of install.ps1 inside it.
# Returns @{ Problems; Source (/mnt path of the release folder); ScriptRelative (install.sh, relative to it) }.
function Test-WslReleaseFolder {
    param([string]$ReleaseDir, [string]$ScriptDir)

    $problems = New-Object System.Collections.Generic.List[string]
    foreach ($name in @("docker-compose.yml", "env.example", "infrastructure/caddy/Caddyfile", "infrastructure/prometheus/prometheus.yml", "infrastructure/loki/loki-config.yml", "infrastructure/promtail/promtail-config.yml", "infrastructure/tempo/tempo.yml", "infrastructure/docker-socket-proxy/haproxy.cfg.template", "infrastructure/grafana/provisioning")) {
        if (-not (Test-Path -LiteralPath (Join-Path $ReleaseDir $name))) { $problems.Add("$name is missing from $ReleaseDir. Run install.ps1 from inside the complete, extracted $($script:BrandName) release folder.") }
    }
    # The release's own docker-compose.yml names the database service "db". A folder whose file does not (a copy of the
    # source code, for example) would be copied into the distribution as it is and could not start.
    $composePath = Join-Path $ReleaseDir "docker-compose.yml"
    if ((Test-Path -LiteralPath $composePath -PathType Leaf) -and -not ([System.IO.File]::ReadAllText($composePath) -match '(?m)^  db:\s*$')) {
        $problems.Add("$ReleaseDir is not a downloaded $($script:BrandName) release: its docker-compose.yml is not the release's own. Run install.ps1 from inside the extracted release folder.")
    }
    foreach ($name in @("install.sh", "lib/wsl-guest.sh")) {
        if (-not (Test-Path -LiteralPath (Join-Path $ScriptDir $name) -PathType Leaf)) { $problems.Add("$name is missing next to install.ps1. Use the complete $($script:BrandName) release folder.") }
    }
    $release = $ReleaseDir.TrimEnd("\", "/")
    $script = $ScriptDir.TrimEnd("\", "/")
    $relative = ""
    if (Test-SameFolder $release $script) {
        $relative = "install.sh"
    } elseif ($script.StartsWith($release + "\", [System.StringComparison]::OrdinalIgnoreCase)) {
        $relative = ($script.Substring($release.Length + 1).Replace("\", "/")) + "/install.sh"
    } else {
        $problems.Add("install.ps1 must be inside the release folder it is started from ($ReleaseDir). Open PowerShell in the extracted release folder and run .\install.ps1 there.")
    }
    $driveType = ""
    if ($release -match '^[A-Za-z]:') {
        try { $driveType = [string](New-Object System.IO.DriveInfo($release.Substring(0, 2) + "\")).DriveType } catch { $driveType = "" }
    }
    $source = ConvertTo-WslPath -Path $release -DriveType $driveType
    if ($source.Reason) { $problems.Add("The release folder cannot be read inside WSL. $($source.Reason) Extract the release to a folder on a drive of this computer.") }
    return [pscustomobject]@{ Problems = $problems.ToArray(); Source = $source.Path; ScriptRelative = $relative }
}

# -- Restart and resume ------------------------------------------------------------------------------

function Request-WslRestart {
    param($Options, $State)

    Write-WslSetupState -State $State
    $problem = Register-WslResumeTask -ScriptPath $Options.ScriptPath -WorkingDirectory $Options.ReleaseDir -NonInteractive ([bool]$Options.NonInteractive)
    Write-Host ""
    Write-Warn "Windows must restart to finish turning on WSL 2."
    if ($Options.ActivationCode) {
        Write-Info "The activation code is not stored on this computer: after the installation, enter it in Settings > Platform License."
    }
    if ($problem) {
        Write-Warn "$problem After the restart, open PowerShell as administrator in $($Options.ReleaseDir) and run .\install.ps1 again: it continues where it stopped."
    } else {
        Write-Info "After the restart, sign in as $(Get-WslSetupAccount): the installation continues by itself in a new window."
    }
    $restartNow = $false
    if ($Options.Interactive) {
        $restartNow = Read-WslYesNo -Prompt "  Restart now? [Y/n]" -Default $true
    } elseif ($Options.RestartWhenNeeded) {
        $restartNow = $true
    }
    if ($restartNow) {
        Write-Info "Restarting Windows..."
        & $script:RestartRunner
    } else {
        Write-Info "Restart the computer when you are ready."
    }
    return 3010
}

# -- The options ----------------------------------------------------------------------------------------

# Switches and values that are kept in setup-state.json for a run after a restart. No secret is among them (the
# activation code is not: it is used in this run only).
$script:WslSetupKeptOptions = @("DataLocation", "EnvFile", "PrepareOnly", "Recover", "NonInteractive", "Yes", "Force", "SkipHardwareCheck", "SkipPortCheck", "AllowUnsupportedWindows", "WithAndroid", "Point", "Resume", "UseInstallerVersion", "KeepWork", "ReplaceExistingVolumes", "ContinueUpgrade", "RollbackUpgrade", "RestartWhenNeeded", "NoExpose")

function New-WslSetupState {
    param($Options, [string[]]$Completed = @())
    $kept = [ordered]@{}
    foreach ($name in $script:WslSetupKeptOptions) {
        $value = $Options[$name]
        if ($value -is [bool] -or $value -is [System.Management.Automation.SwitchParameter]) { $kept[$name] = [bool]$value } else { $kept[$name] = [string]$value }
    }
    # The License Agreement acceptance of this installation, so the run after a restart does not ask again.
    $acceptance = $null
    if ($Options.EulaAcceptance -and (Get-Command ConvertTo-LegalStateRecord -ErrorAction SilentlyContinue)) {
        $acceptance = ConvertTo-LegalStateRecord -Acceptance $Options.EulaAcceptance
    }
    return [ordered]@{
        version = $script:WslSetupStateVersion
        releaseDir = [string]$Options.ReleaseDir
        scriptPath = [string]$Options.ScriptPath
        installerVersion = [string]$Options.Version
        account = (Get-WslSetupAccount)
        options = $kept
        eulaAcceptance = $acceptance
        completed = @($Completed)
        updated = ""
    }
}

# The options of a saved state, over the ones of this run.
function Merge-WslSetupOptions {
    param($Options, $State, [bool]$KeepInteractive)
    $merged = @{}
    foreach ($key in $Options.Keys) { $merged[$key] = $Options[$key] }
    if ($null -ne $State.options) {
        foreach ($name in $script:WslSetupKeptOptions) {
            $property = $State.options.PSObject.Properties[$name]
            if ($null -eq $property) { continue }
            if ($KeepInteractive -and $name -in @("NonInteractive", "Yes")) { continue }
            $merged[$name] = $property.Value
        }
    }
    return $merged
}

# Whether this window has administrator rights (the machine probe answers in tests).
function Test-WslSetupElevated {
    $elevated = $true
    try {
        $principal = New-Object System.Security.Principal.WindowsPrincipal([System.Security.Principal.WindowsIdentity]::GetCurrent())
        $elevated = $principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { $elevated = $true }
    $machine = & $script:WslMachineProbe
    if ($null -ne $machine.Elevated) { $elevated = [bool]$machine.Elevated }
    return $elevated
}

# What an installation continuing after a restart of Windows (-ContinueSetup) needs before the License Agreement is
# asked: the acceptance kept in its setup state and whether it runs without questions. Read only in a window with
# administrator rights, after %ProgramData%\ErezAgent is locked, so no other account can place an acceptance there.
# Returns @{ Acceptance = <hashtable or $null>; NonInteractive = <bool> }.
function Read-WslContinuedSetup {
    $none = @{ Acceptance = $null; NonInteractive = $false }
    if (-not (Test-WslSetupElevated)) { return $none }
    if (-not (Test-Path -LiteralPath $script:ErezAgentProgramData -PathType Container)) { return $none }
    if (-not (Lock-ErezAgentFolder -Path $script:ErezAgentProgramData)) { return $none }
    $state = Read-WslSetupState
    if ($null -eq $state) { return $none }
    $acceptance = $null
    if ((Get-Command ConvertFrom-LegalStateRecord -ErrorAction SilentlyContinue) -and $null -ne $state.PSObject.Properties["eulaAcceptance"]) {
        $acceptance = ConvertFrom-LegalStateRecord -Record $state.eulaAcceptance
    }
    $nonInteractive = $false
    if ($null -ne $state.options -and $null -ne $state.options.PSObject.Properties["NonInteractive"]) { $nonInteractive = [bool]$state.options.NonInteractive }
    return @{ Acceptance = $acceptance; NonInteractive = $nonInteractive }
}

# -- The whole installation ------------------------------------------------------------------------------

function Write-WslRefusals {
    param([string[]]$Lines, [bool]$Changed = $false)
    foreach ($line in $Lines) { Write-Fail $line }
    if (-not $Changed) { Write-Info "Nothing was changed." }
}

function Get-WslFactsAndPlan {
    param($Options, [bool]$UpdateTried)
    $facts = Get-WslFacts -DataLocation $Options.DataLocation
    $plan = Get-WslPlan -Facts $facts -Unattended:(-not $Options.Interactive) -UpdateTried:$UpdateTried -SkipHardware:([bool]$Options.SkipHardwareCheck) -ForceDisk:([bool]$Options.Force) -AllowUnsupportedWindows:([bool]$Options.AllowUnsupportedWindows)
    $refusals = New-Object System.Collections.Generic.List[string]
    foreach ($line in $plan.Refusals) { $refusals.Add($line) }
    if ($plan.CanContinue -and $plan.CreateMethod -eq "import") {
        $refusals.Add("WSL on this computer (version $($facts.WslVersion)) could not be updated to version $($script:WslMinVersion) or newer. Install all Windows updates, open PowerShell as administrator and run 'wsl --update --web-download', then run this installer again.")
    }
    return [pscustomobject]@{ Facts = $facts; Plan = $plan; Refusals = $refusals.ToArray() }
}

# Writes install-location.json with the installed version (read from the installation's .env). Returns $true when done.
function Write-WslSetupLocation {
    param($Options, [string]$Account)
    $installed = Get-WslInstalledVersion
    if (-not $installed) { $installed = [string]$Options.Version }
    try {
        Write-WslInstallLocation -Distribution $script:WslDistributionName -LinuxDir $script:WslLinuxDir -DataLocation $Options.DataLocation -Account $Account -Version $installed -WrapperVersion ([string]$Options.Version)
    } catch {
        Write-Fail "The record of this installation could not be written to $(Get-WslInstallLocationPath) ($($_.Exception.Message)). Run this installer again."
        return $false
    }
    return $true
}

function Invoke-WslSetup {
    param([Parameter(Mandatory = $true)][hashtable]$Options)

    $o = @{}
    foreach ($key in $Options.Keys) { $o[$key] = $Options[$key] }
    $o.Interactive = Test-InteractiveSession -NonInteractive ([bool]$o.NonInteractive)
    $script:HostPreflightDocker = $script:WslNoWindowsDocker
    $account = Get-WslSetupAccount

    Write-Host "Preparing Windows for $($script:BrandName) ($($script:BrandName) runs in WSL 2; Docker Desktop is not needed)" -ForegroundColor White
    Write-Hr

    # Administrator rights first: a window without them starts this installer again in one that has them, and waits.
    $elevated = Test-WslSetupElevated
    if (-not $elevated -and $o.Interactive) {
        $arguments = "-NoProfile -ExecutionPolicy Bypass -File " + (ConvertTo-NativeArgument $o.ScriptPath)
        foreach ($argument in @($o.RelaunchArguments)) { if ($null -ne $argument) { $arguments += " " + (ConvertTo-NativeArgument ([string]$argument)) } }
        $arguments += " -InNewWindow"
        Write-Info "Windows asks for administrator rights now. The installation continues in a new window."
        try {
            $code = & $script:ElevateRunner (Get-CurrentPowerShellPath) $arguments $o.ReleaseDir
        } catch {
            Write-Fail "Windows did not give administrator rights. Right-click Windows PowerShell, select 'Run as administrator', then run this installer again."
            Write-Info "Nothing was changed."
            return 1
        }
        if ($code -eq 0) { Write-Ok "The installation in the administrator window finished." } else { Write-Info "The installation in the administrator window ended with code $code." }
        return [int]$code
    }

    # %ProgramData%\ErezAgent is locked before anything in it is read or written, so an account without administrator
    # rights cannot place a record or a waiting installation there for this installer to follow.
    if ($elevated -and (Test-Path -LiteralPath $script:ErezAgentProgramData -PathType Container)) {
        if (-not (Lock-ErezAgentFolder -Path $script:ErezAgentProgramData)) { Write-Info "Nothing was changed."; return 1 }
    }

    # An installation that is waiting to continue (after a restart, or stopped earlier).
    $completed = @()
    $state = Read-WslSetupState
    if ($o.ContinueSetup) { Unregister-WslResumeTask }
    if ($null -ne $state) {
        $continue = $true
        if (-not $o.ContinueSetup -and $o.Interactive) {
            Write-Info "An installation of $($script:BrandName) started on this computer on $($state.updated) has not finished."
            Write-Host "    1) Continue it (default)"
            Write-Host "    2) Start again (the steps already done are checked again; nothing is undone)"
            $answer = "$(Read-Host '  Choose 1 or 2')".Trim()
            $continue = ($answer -ne "2")
        }
        if ($continue) {
            $o = Merge-WslSetupOptions -Options $o -State $state -KeepInteractive (-not $o.ContinueSetup)
            $o.Interactive = Test-InteractiveSession -NonInteractive ([bool]$o.NonInteractive)
            $completed = @($state.completed | Where-Object { $_ })
            if (-not $o.ContinueSetup) { Unregister-WslResumeTask }
        } else {
            Unregister-WslResumeTask
            Remove-WslSetupState
        }
    }

    # What was asked for.
    $problems = New-Object System.Collections.Generic.List[string]
    if ($o.Recover -and ($o.EnvFile -or $o.PrepareOnly)) { $problems.Add("-Recover is used on its own, not with -EnvFile or -PrepareOnly.") }
    if ($o.ContinueUpgrade -and $o.RollbackUpgrade) { $problems.Add("Use either -ContinueUpgrade or -RollbackUpgrade, not both.") }
    if ($o.DeployProfile) { Write-Warn "-DeployProfile is not used here: the installer asks for the plan in its questions." }

    $location = Read-WslInstallLocation
    if ($null -ne $location) {
        if ([string]$location.account -and -not [string]::Equals([string]$location.account, $account, [System.StringComparison]::OrdinalIgnoreCase)) {
            $problems.Add("$($script:BrandName) on this computer was installed by $($location.account). Sign in as that account to upgrade or change it.")
        } elseif (-not $o.Recover -and -not $o.ContinueUpgrade -and -not $o.RollbackUpgrade -and [string]$location.version -and [string]$location.version -ne [string]$o.Version) {
            $problems.Add("$($script:BrandName) $($location.version) is installed on this computer. To move it to $($o.Version), run .\installer\upgrade.ps1 $($o.Version) in this folder.")
        }
        if ($o.EnvFile) { $problems.Add("-EnvFile is used for a new installation. $($script:BrandName) is already installed on this computer and keeps its settings.") }
        if ($o.DataLocation -and -not (Test-SameFolder $o.DataLocation ([string]$location.dataLocation))) {
            Write-Warn "$($script:BrandName)'s data is already in $($location.dataLocation); -DataLocation is not used."
        }
        $o.DataLocation = [string]$location.dataLocation
    }
    if (-not $o.DataLocation) { $o.DataLocation = Join-Path $script:ErezAgentProgramData "wsl" }
    $o.DataLocation = ([string]$o.DataLocation).Trim().TrimEnd("\", "/")
    if ($o.DataLocation -match '^[A-Za-z]:$') { $o.DataLocation += "\" }

    # A .env to start from (an earlier installation's, or one prepared for this one): given with -EnvFile, or found next
    # to this script. The original is never changed; install.sh adapts a copy inside the distribution and, for a new
    # installation, fills in what the file leaves out.
    $envFileLinux = ""
    if (-not $o.EnvFile -and $null -eq $location -and -not $o.Recover -and -not $o.PrepareOnly -and (Test-Path -LiteralPath (Join-Path $o.ReleaseDir ".env") -PathType Leaf)) {
        $o.EnvFile = Join-Path $o.ReleaseDir ".env"
        Write-Info "Using the settings of the .env file in this folder. A copy is used; this file is not changed."
    }
    if ($o.EnvFile) {
        $envPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath([string]$o.EnvFile)
        $o.EnvFile = $envPath
        if (-not (Test-Path -LiteralPath $envPath -PathType Leaf)) {
            $problems.Add("The settings file $envPath was not found.")
        } else {
            $driveType = ""
            if ($envPath -match '^[A-Za-z]:') { try { $driveType = [string](New-Object System.IO.DriveInfo($envPath.Substring(0, 2) + "\")).DriveType } catch { $driveType = "" } }
            $translated = ConvertTo-WslPath -Path $envPath -DriveType $driveType
            if ($translated.Reason) { $problems.Add("The settings file cannot be read inside WSL. $($translated.Reason) Copy it to a folder on a drive of this computer.") } else { $envFileLinux = $translated.Path }
        }
    }
    $recoverVariables = @{}
    if ($o.Recover) {
        $recover = Get-WslRecoverVariables
        if ($recover.Problem) { $problems.Add("A recovery setting cannot be used inside WSL. $($recover.Problem)") }
        $recoverVariables = $recover.Variables
    }
    $release = Test-WslReleaseFolder -ReleaseDir $o.ReleaseDir -ScriptDir $o.ScriptDir
    foreach ($line in $release.Problems) { $problems.Add($line) }

    # Windows itself, and what to do.
    $updateTried = ($completed -contains "update-wsl")
    $read = Get-WslFactsAndPlan -Options $o -UpdateTried $updateTried
    foreach ($line in $read.Refusals) { $problems.Add($line) }
    $facts = $read.Facts
    $plan = $read.Plan

    # ErezAgent on Docker Desktop on this computer would hold the same ports and start again with Docker Desktop.
    # Support only, never in the guides: EREZAGENT_PREPARE_BESIDE_DESKTOP=1 together with -PrepareOnly prepares WSL while
    # that installation still runs, before it is moved; a preparation starts nothing of ErezAgent in WSL.
    $besideDesktop = ($o.PrepareOnly -and "$($env:EREZAGENT_PREPARE_BESIDE_DESKTOP)".Trim() -eq "1")
    if ($besideDesktop) { Write-Warn "$($script:BrandName) on Docker Desktop is left as it is: only this computer is prepared." }
    if ($null -eq $location -and -not $besideDesktop) {
        $stack = @(Get-DesktopErezAgentStack)
        if ($stack.Count -gt 0) {
            $folders = @($stack | ForEach-Object { $_.Folder } | Where-Object { $_ } | Select-Object -Unique)
            $where = if ($folders.Count -gt 0) { " (folder $($folders -join ', '))" } else { "" }
            $problems.Add("$($script:BrandName) is already installed on Docker Desktop on this computer$where. A new installation runs in WSL and cannot run next to it. To keep it, upgrade it where it is with .\installer\upgrade.ps1 in its folder. To install this release in WSL instead, keep a copy of its .env, run 'docker compose down' in its folder (its data volumes stay), then run this installer again with -EnvFile <the copy of .env>.")
        }
    }
    # The ports ErezAgent publishes, on Windows (a program such as IIS on port 80 or 443). Not on a run over an
    # existing distribution: ErezAgent's own forwarding holds them then, and install.sh checks inside.
    if (-not $facts.ErezAgentDistribution -and $problems.Count -eq 0) {
        $envForPorts = if ($o.EnvFile) { $o.EnvFile } else { Join-Path $o.ReleaseDir ".env" }
        if (-not (Test-PublishedPorts -ComposeFile (Join-Path $o.ReleaseDir "docker-compose.yml") -EnvFile $envForPorts -Skip ([bool]$o.SkipPortCheck))) {
            $problems.Add("A port $($script:BrandName) needs is used by another program on this computer (see above).")
        }
    }
    if (-not $facts.ErezAgentDistribution -and (Test-Path -LiteralPath (Join-Path $o.DataLocation "ext4.vhdx") -PathType Leaf)) {
        $problems.Add("The folder $($o.DataLocation) already holds a WSL disk (ext4.vhdx) that belongs to no distribution. Choose another folder with -DataLocation, or move that file away, then run this installer again.")
    }

    if ($problems.Count -gt 0) {
        Write-WslRefusals -Lines $problems.ToArray() -Changed ($completed.Count -gt 0)
        return 1
    }
    foreach ($line in $plan.Warnings) { Write-Warn $line }

    # The plan, confirmed once.
    $steps = @($plan.Steps | Where-Object { $_.Id -ne "elevate" })
    if ($o.PrepareOnly) { $steps = @($steps | Where-Object { $_.Id -notin @("run-install", "register-host") }) }
    Write-Host ""
    Write-Host "  What happens on this computer:" -ForegroundColor White
    foreach ($step in $steps) {
        $done = if ($completed -contains $step.Id) { " (done)" } else { "" }
        Write-Host "    - $($step.Text)$done"
    }
    Write-Host "    $($script:BrandName)'s data: $($o.DataLocation)"
    Write-Host ""
    if (-not $o.ContinueSetup -and -not $o.Yes) {
        if (-not $o.Interactive) {
            Write-Fail "These steps change Windows. Run the installer again with -Yes to agree to them, or without -NonInteractive to be asked."
            Write-Info "Nothing was changed."
            return 1
        }
        if (-not (Read-WslYesNo -Prompt "  Continue? [Y/n]" -Default $true)) {
            Write-Info "Nothing was changed."
            return 1
        }
    }

    # From here Windows is changed.
    if (-not (Lock-ErezAgentFolder -Path $script:ErezAgentProgramData)) { Write-Info "Nothing was changed."; return 1 }
    $stateRecord = New-WslSetupState -Options $o -Completed $completed
    Write-WslSetupState -State $stateRecord
    $ranThisRun = @{}
    $releaseCopied = $false
    $variables = @{}
    if ($null -ne $facts.DataFreeMb) { $variables["EREZAGENT_HOST_FREE_MB"] = [string]$facts.DataFreeMb }
    # Vendor and test use (a build that was not published): the Linux installer reads the same setting.
    if ($env:EREZAGENT_DEPLOY_UNSIGNED -eq "1") { $variables["EREZAGENT_DEPLOY_UNSIGNED"] = "1" }
    # The distribution was already there when this run started, so it holds part of what the 60 GB floor reserves: the
    # checks here only reported the floor, and install.sh does the same (the space a download needs is still checked).
    # Not after a distribution created by this run: the facts read again then do not change this.
    if ($facts.ErezAgentDistribution -eq $true) { $variables["EREZAGENT_HOST_DISK_FLOOR_REPORTED"] = "1" }
    # The computer's own memory, already checked above: the Linux check then accepts the smaller share WSL gives the
    # distribution with a warning, and names the options as they are written here (-SkipHardwareCheck, -Force).
    if ($null -ne $facts.MemMb) { $variables["EREZAGENT_HOST_MEM_MB"] = [string]$facts.MemMb }
    $variables["EREZAGENT_WINDOWS_INSTALLER"] = "1"
    $skippable = @("configure-wsl", "prepare-distribution", "copy-release", "run-install", "register-host")
    $installCode = 0

    while ($true) {
        $next = $null
        foreach ($step in @($plan.Steps)) {
            if ($step.Id -eq "elevate") { continue }
            if ($o.PrepareOnly -and $step.Id -in @("run-install", "register-host")) { continue }
            if ($step.Id -in $skippable -and $stateRecord.completed -contains $step.Id) { continue }
            $next = $step
            break
        }
        if ($null -eq $next) { break }
        if ($ranThisRun.ContainsKey($next.Id)) {
            Write-Fail "The step '$($next.Text)' did not reach its result. Restart the computer, then run this installer again."
            Write-WslSetupState -State $stateRecord
            return 1
        }
        $ranThisRun[$next.Id] = $true
        Write-Host ""
        Write-Host "  $($next.Text)" -ForegroundColor White
        $result = @{ Ok = $true; Restart = $false }
        switch ($next.Id) {
            "enable-wsl" { $result = Invoke-WslStepEnable -Step $next }
            "update-wsl" { $result = Invoke-WslStepUpdate }
            "configure-wsl" { $result = Invoke-WslStepConfigure -Facts $facts }
            "create-distribution" { $result = Invoke-WslStepCreate -DataLocation $o.DataLocation }
            "prepare-distribution" {
                $copy = Copy-WslRelease -SourcePath $release.Source -ScriptRelative $release.ScriptRelative
                $releaseCopied = $copy.Ok
                $result = @{ Ok = ($copy.Ok -and (Invoke-WslPrepareHost -ScriptRelative $release.ScriptRelative -Flags (Get-WslPrepareFlags -Options $o -EnvFileLinux $envFileLinux) -Variables $variables)); Restart = $false }
            }
            "copy-release" {
                if ($releaseCopied) {
                    Write-Ok "The $($script:BrandName) release is already in the distribution"
                } else {
                    $releaseCopied = (Copy-WslRelease -SourcePath $release.Source -ScriptRelative $release.ScriptRelative).Ok
                }
                $result = @{ Ok = $releaseCopied; Restart = $false }
            }
            "run-install" {
                $installVariables = @{}
                foreach ($key in $variables.Keys) { $installVariables[$key] = $variables[$key] }
                foreach ($key in $recoverVariables.Keys) { $installVariables[$key] = $recoverVariables[$key] }
                # The one-time activation code goes in through the environment (WSLENV), never on a command line.
                if ($o.ActivationCode) { $installVariables["EREZAGENT_ACTIVATION_CODE"] = [string]$o.ActivationCode }
                # The License Agreement accepted in this window: install.sh records it and does not ask again.
                if ($o.EulaAcceptance -and (Get-Command Get-LegalHandoverVariables -ErrorAction SilentlyContinue)) {
                    $handover = Get-LegalHandoverVariables -Acceptance $o.EulaAcceptance
                    foreach ($key in $handover.Keys) { $installVariables[$key] = $handover[$key] }
                }
                $flags = Get-WslInstallShFlags -Options $o -EnvFileLinux $envFileLinux
                Write-Info "The installer continues inside the distribution."
                $answer = Invoke-WslCommand -Distribution $script:WslDistributionName -User "root" -WorkingDirectory $script:WslLinuxDir -Command (@("bash", $release.ScriptRelative) + $flags) -Variables $installVariables -Console
                $installCode = [int]$answer.ExitCode
                $result = @{ Ok = ($installCode -eq 0); Restart = $false }
                if ($installCode -ne 0) {
                    Write-Fail "The installation inside the distribution ended with code $installCode (see the messages above). Run this installer again after fixing what they name."
                }
            }
            "register-host" {
                # The host script reads the record of the installation, so it is written first.
                if (Write-WslSetupLocation -Options $o -Account $account) { $result = Invoke-WslStepRegister -Options $o } else { $result = @{ Ok = $false; Restart = $false } }
            }
        }
        if (-not $result.Ok) {
            Write-WslSetupState -State $stateRecord
            if ($next.Id -eq "run-install" -and $installCode -ne 0) { return $installCode }
            return 1
        }
        $stateRecord.completed = @(@($stateRecord.completed) + $next.Id | Select-Object -Unique)
        Write-WslSetupState -State $stateRecord
        if ($result.Restart) { return (Request-WslRestart -Options $o -State $stateRecord) }
        if ($next.Id -in @("enable-wsl", "update-wsl", "create-distribution")) {
            $read = Get-WslFactsAndPlan -Options $o -UpdateTried ($stateRecord.completed -contains "update-wsl")
            if ($read.Refusals.Count -gt 0) {
                Write-WslRefusals -Lines $read.Refusals -Changed $true
                return 1
            }
            $facts = $read.Facts
            $plan = $read.Plan
            if ($null -ne $facts.DataFreeMb) { $variables["EREZAGENT_HOST_FREE_MB"] = [string]$facts.DataFreeMb }
        }
    }

    Write-Host ""
    if ($o.PrepareOnly) {
        Remove-WslSetupState
        Write-Ok "This computer is prepared: WSL 2 and the distribution '$($script:WslDistributionName)' with Docker Engine are ready. $($script:BrandName) itself is not installed yet."
        if ($o.EnvFile) { Write-Info "A copy of your settings file is in the distribution; the file itself was not changed." }
        return 0
    }

    Remove-WslSetupState

    $hostScript = Join-Path (Join-Path $script:ErezAgentProgramData "bin") "erezagent-host.ps1"
    Write-Hr
    Write-Ok "$($script:BrandName) runs in WSL on this computer (distribution '$($script:WslDistributionName)', data in $($o.DataLocation))."
    Write-Info "It is set to start when Windows starts.$(if ($script:WslSetupExposed) { ' Other devices on your network reach it at this computer''s address.' })"
    Write-Host "  On this computer, in PowerShell as administrator:" -ForegroundColor White
    Write-Host "    Status:    & '$hostScript' status"
    Write-Host "    Upgrade:   .\installer\upgrade.ps1 <version>   (in the folder of the new release)"
    Write-Host "    Rollback:  .\rollback.ps1 <version>"
    return 0
}

if ($global:ErezAgentWslTestHooks -is [scriptblock]) { . $global:ErezAgentWslTestHooks }
