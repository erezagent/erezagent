# wsl-handover.ps1 -- upgrade.ps1 and rollback.ps1 on a computer where ErezAgent runs inside its own WSL distribution.
# install.ps1 -Reconfigure ("review settings and restart") is handed over the same way (Invoke-WslReconfigure, at the
# end of this file): it is installer/install.sh --reconfigure inside the distribution.
#
# Such an installation is a Linux installation: its upgrade and rollback are installer/upgrade.sh and
# installer/rollback.sh inside the distribution, the same scripts a Linux server runs. The Windows scripts only hand
# over to them, in the same window, and return their exit code. All upgrade logic (the lock, the marker of an
# interrupted upgrade, the safety copy, the refresh of the installer folder, migrations, health checks, the automatic
# rollback) stays in the Linux script.
#
# %ProgramData%\ErezAgent\install-location.json says what is installed (UTF-8 without a byte-order mark):
#   {"engine":"wsl","distribution":"ErezAgent","linuxDir":"/opt/erezagent","dataLocation":"...",
#    "account":"DOMAIN\\user","version":"x.y.z","wrapperVersion":"x.y.z"}
# No file, or an engine other than wsl: the installation is a Docker Desktop one and the Windows scripts run as they
# always did (Invoke-WslHandover returns $null). A file that cannot be read stops the script and changes nothing.
#
# How the new release reaches the distribution: the Linux upgrade.sh refreshes its own installer folder from the
# release it upgrades to when it is older (lib/self-update.sh: it keeps what it replaces, puts it back when the
# upgrade stops before any change, and a rollback of the upgrade puts it back too). It downloads that release, or
# takes an archive named by EREZAGENT_DEPLOY_ARCHIVE. When the folder this upgrade.ps1 was started from is that same
# release (its installer\VERSION is the version asked for), it is packed inside the distribution into
# <linuxDir>/installer-new/release.tar.gz and handed to upgrade.sh as EREZAGENT_DEPLOY_ARCHIVE: the files the person
# extracted are the files installed, no second download is needed, and the proven refresh is used unchanged. The
# folder is removed when upgrade.sh ends. A release folder the distribution cannot see (a network path) is not packed:
# upgrade.sh then downloads the release as it does on Linux.
#
# After the Linux script finished: the Windows tools in %ProgramData%\ErezAgent\bin are refreshed from
# <linuxDir>/installer/windows when that copy is newer (its VERSION file, or the installer's, compared with
# "wrapperVersion"), the start with Windows and the network settings are applied again by
# bin\erezagent-host.ps1 register (it can be run any number of times; the saved choice whether ErezAgent is reachable
# from other computers is kept), and "version" and "wrapperVersion" are updated. None of this changes the exit code:
# a step that fails is named with what to do.
#
# Needs wsl-run.ps1 (loaded here when missing) and the Write-Ok/Write-Warn/Write-Fail/Write-Info functions of the
# calling script. $script:WslHandoverHome, $script:WslHandoverIdentity, $script:WslHandoverElevated,
# $script:WslShareRoots and $script:WslHostScriptRunner are replaced by tests.

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

if (-not (Get-Command Invoke-WslCommand -ErrorAction SilentlyContinue)) {
    . (Join-Path $PSScriptRoot "wsl-run.ps1")
}

# The folder of install-location.json, host-settings.json and bin; "" when Windows names no ProgramData folder.
$script:WslHandoverHome = ""
$script:WslHandoverIdentity = { [System.Security.Principal.WindowsIdentity]::GetCurrent().Name }
$script:WslHandoverElevated = {
    $principal = New-Object System.Security.Principal.WindowsPrincipal([System.Security.Principal.WindowsIdentity]::GetCurrent())
    $principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
}
# How Windows shows the files of a distribution; the first one that has it is used.
$script:WslShareRoots = @("\\wsl.localhost", "\\wsl$")
$script:WslHostScriptRunner = {
    param([string]$Path, [string]$Distribution, [string]$LinuxDir, [bool]$Expose)
    $global:LASTEXITCODE = 0
    & $Path register -Distribution $Distribution -LinuxDir $LinuxDir -Expose:$Expose | Out-Host
    return $LASTEXITCODE
}

# Every option of the Windows script and the option of the Linux script it stands for. A parameter of the Windows
# script that is in neither list is refused, so a new option cannot be dropped silently.
$script:WslHandoverOptions = @{
    upgrade  = [ordered]@{
        Force                  = "--force"
        NoPrune                = "--no-prune"
        WithAndroid            = "--with-android"
        SkipBackup             = "--skip-backup"
        SkipSelfUpdate         = "--skip-self-update"
        SkipCompatibilityCheck = "--skip-compat-check"
        ContinueUpgrade        = "--continue-upgrade"
        RollbackUpgrade        = "--rollback-upgrade"
        NonInteractive         = "--non-interactive"
    }
    rollback = [ordered]@{
        Yes                       = "--yes"
        DryRun                    = "--dry-run"
        Force                     = "--force"
        AllowUnverified           = "--allow-unverified"
        SkipRecoveryPoint         = "--skip-recovery-point"
        ForceDiscardRecoveryState = "--force-discard-recovery-state"
    }
}
# The values given by position, in the order the Linux script reads them.
$script:WslHandoverPositional = @{
    upgrade  = @("NewVersion")
    rollback = @("TargetVersion", "BackupJobId")
}
# Settings of the Windows window the Linux script reads too. They travel through WSLENV, never on a command line.
$script:WslHandoverPassThrough = @("EREZAGENT_DEPLOY_ARCHIVE_URL", "EREZAGENT_DEPLOY_TOKEN", "EREZAGENT_DEPLOY_UNSIGNED", "EREZAGENT_INSTALLER_INTERACTIVE", "EREZAGENT_NO_KEEP_AWAKE")

# Packs the release folder (argument 2) into <linuxDir>/installer-new/release.tar.gz (argument 1): the parts that the
# Linux refresh of the installer folder takes.
$script:WslStageScript = @'
set -eu
dest="$1/installer-new"
rm -rf "$dest"
mkdir -p "$dest"
chmod 700 "$dest"
cd "$2"
set -- installer
for name in lib docker-compose.yml install.sh install.ps1; do
    if [ -e "$name" ]; then set -- "$@" "$name"; fi
done
tar --exclude=__pycache__ --exclude=node_modules -czf "$dest/release.tar.gz" "$@"
'@

function Get-WslHandoverHome {
    if ($script:WslHandoverHome) { return $script:WslHandoverHome }
    if (-not $env:ProgramData) { return "" }
    return (Join-Path $env:ProgramData "ErezAgent")
}

# A plain x.y.z version as a [version], or 0.0.0.
function ConvertTo-WslHandoverVersion {
    param([string]$Value)
    $text = "$Value".Trim()
    if ($text -match '^[0-9]+\.[0-9]+\.[0-9]+$') { return [version]$text }
    return [version]"0.0.0"
}

# install-location.json as an object, or $null when there is none (a Docker Desktop installation, or none).
# Returns @{ Invalid; Reason; Engine; Distribution; LinuxDir; Account; Version; WrapperVersion; Data }.
function Read-WslHandoverLocation {
    param([string]$Path)

    if (-not $Path -or -not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    $result = [ordered]@{ Invalid = $true; Reason = ""; Engine = ""; Distribution = ""; LinuxDir = ""; Account = ""; Version = ""; WrapperVersion = ""; Data = $null }
    $data = $null
    try {
        $text = [System.IO.File]::ReadAllText($Path, (New-Object System.Text.UTF8Encoding($false)))
        $text = $text.TrimStart([char]0xFEFF)
        if ($text.Trim()) { $data = ConvertFrom-Json -InputObject $text -ErrorAction Stop }
    } catch {
        $data = $null
    }
    if ($null -eq $data -or $data -isnot [System.Management.Automation.PSCustomObject] -or -not ($data.PSObject.Properties.Name -contains "engine")) {
        $result.Reason = "$Path cannot be read: it is not the record an installation of $($script:BrandName) writes."
        return [pscustomobject]$result
    }
    $result.Data = $data
    $result.Engine = "$($data.engine)".Trim()
    if ($result.Engine -ne "wsl") {
        $result.Invalid = $false
        return [pscustomobject]$result
    }
    $result.Distribution = "$($data.distribution)".Trim()
    $result.LinuxDir = "$($data.linuxDir)".Trim()
    $result.Account = "$($data.account)".Trim()
    $result.Version = "$($data.version)".Trim()
    $result.WrapperVersion = "$($data.wrapperVersion)".Trim()
    if ($result.Distribution -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') {
        $result.Reason = "$Path names no usable WSL distribution."
    } elseif ($result.LinuxDir -notmatch '^/[A-Za-z0-9._/-]*$' -or $result.LinuxDir -match '(^|/)\.\.?(/|$)') {
        $result.Reason = "$Path names no usable installation folder."
    } elseif (-not $result.Account) {
        $result.Reason = "$Path does not say which Windows account installed $($script:BrandName)."
    } else {
        $result.LinuxDir = $result.LinuxDir.TrimEnd("/")
        if (-not $result.LinuxDir) { $result.LinuxDir = "/" }
        $result.Invalid = $false
    }
    return [pscustomobject]$result
}

# The arguments for the Linux script from the parameters the Windows script was given.
# Returns @{ Arguments = [string[]]; Error = "" }.
function ConvertTo-WslHandoverArguments {
    param(
        [ValidateSet("upgrade", "rollback")][string]$Script,
        [System.Collections.IDictionary]$BoundParameters = @{},
        [object[]]$ExtraArguments = @()
    )

    $options = $script:WslHandoverOptions[$Script]
    $positional = $script:WslHandoverPositional[$Script]
    $known = @(@($positional) + @($options.Keys) | ForEach-Object { "-$_" }) -join ", "
    $extra = @($ExtraArguments | Where-Object { $null -ne $_ -and "$_" -ne "" })
    if ($extra.Count -gt 0) {
        return [pscustomobject]@{ Arguments = @(); Error = "'$($extra[0])' is not an option of $Script.ps1. The options are: $known." }
    }
    # -Verbose, -ErrorAction and the other common parameters of PowerShell belong to this window only.
    $common = @([System.Management.Automation.PSCmdlet]::CommonParameters) + @([System.Management.Automation.PSCmdlet]::OptionalCommonParameters)
    foreach ($name in $BoundParameters.Keys) {
        if ($common -contains $name) { continue }
        if (-not ($positional -contains $name) -and -not $options.Contains($name)) {
            return [pscustomobject]@{ Arguments = @(); Error = "-$name cannot be passed on to the upgrade inside WSL. The options are: $known." }
        }
    }
    $arguments = New-Object System.Collections.Generic.List[string]
    $skipped = ""
    foreach ($name in $positional) {
        $value = if ($BoundParameters.ContainsKey($name)) { "$($BoundParameters[$name])".Trim() } else { "" }
        if (-not $value) {
            if (-not $skipped) { $skipped = $name }
            continue
        }
        if ($skipped) {
            return [pscustomobject]@{ Arguments = @(); Error = "-$name needs -$skipped as well: give the version first." }
        }
        if ($name -eq "BackupJobId") {
            if ($value -notmatch '^[A-Za-z0-9][A-Za-z0-9-]*$') {
                return [pscustomobject]@{ Arguments = @(); Error = "'$value' is not a backup id: it has only letters, digits and dashes." }
            }
        } elseif ($value -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$') {
            return [pscustomobject]@{ Arguments = @(); Error = "Invalid version '$value': expected MAJOR.MINOR.PATCH (for example 4.0.0)." }
        }
        $arguments.Add($value)
    }
    foreach ($name in $options.Keys) {
        if ($BoundParameters.ContainsKey($name) -and [bool]$BoundParameters[$name]) { $arguments.Add($options[$name]) }
    }
    return [pscustomobject]@{ Arguments = [string[]]$arguments.ToArray(); Error = "" }
}

# The account check: the installation belongs to the Windows account that installed it.
function Test-WslHandoverAccount {
    param([string]$Account)

    $me = "$(& $script:WslHandoverIdentity)".Trim()
    if (-not $me) { return $false }
    if ($Account -match '\\') { return ($me -ieq $Account) }
    return (($me -split '\\')[-1] -ieq $Account)
}

# Where Windows shows a folder of the distribution, or "" when it cannot be reached that way.
function Get-WslHandoverSharePath {
    param([string]$Distribution, [string]$LinuxPath)

    $relative = ($LinuxPath.Trim("/") -replace '/', '\')
    foreach ($root in @($script:WslShareRoots)) {
        $base = Join-Path $root $Distribution
        try {
            if (Test-Path -LiteralPath $base -PathType Container) {
                if ($relative) { return (Join-Path $base $relative) }
                return $base
            }
        } catch { }
    }
    return ""
}

# The first line of a small text file of the distribution, or "".
function Read-WslHandoverText {
    param([string]$Distribution, [string]$LinuxPath)

    $share = Get-WslHandoverSharePath -Distribution $Distribution -LinuxPath $LinuxPath
    if ($share) {
        try {
            if (Test-Path -LiteralPath $share -PathType Leaf) {
                return ([System.IO.File]::ReadAllText($share)).Trim()
            }
            return ""
        } catch { }
    }
    $read = Invoke-WslCommand -Distribution $Distribution -User root -Command @("cat", $LinuxPath) -TimeoutSeconds 60
    if ($read.ExitCode -eq 0) { return "$($read.Output)".Trim() }
    return ""
}

# The saved choice whether ErezAgent is reachable from other computers (host-settings.json "expose"); yes when
# nothing was saved.
function Get-WslHandoverExpose {
    param([string]$HomeDir)

    $path = Join-Path $HomeDir "host-settings.json"
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $true }
    try {
        $settings = ConvertFrom-Json -InputObject ([System.IO.File]::ReadAllText($path).TrimStart([char]0xFEFF)) -ErrorAction Stop
        if ($settings -and ($settings.PSObject.Properties.Name -contains "expose") -and $settings.expose -is [bool]) {
            return [bool]$settings.expose
        }
    } catch { }
    return $true
}

# Copies every file of the folder From into the folder To (sub-folders included), first into To.new, so a source that
# cannot be read in full changes nothing in To.
function Copy-WslHandoverTree {
    param([string]$From, [string]$To)

    $staging = "$To.new"
    if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Recurse -Force }
    $null = New-Item -ItemType Directory -Path $staging -Force
    $root = (Get-Item -LiteralPath $From).FullName.TrimEnd("\", "/")
    $files = @(Get-ChildItem -LiteralPath $root -Recurse -Force -File)
    foreach ($file in $files) {
        $relative = $file.FullName.Substring($root.Length).TrimStart("\", "/")
        $target = Join-Path $staging $relative
        $null = New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force
        Copy-Item -LiteralPath $file.FullName -Destination $target -Force
    }
    $null = New-Item -ItemType Directory -Path $To -Force
    foreach ($file in $files) {
        $relative = $file.FullName.Substring($root.Length).TrimStart("\", "/")
        $target = Join-Path $To $relative
        $null = New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force
        Copy-Item -LiteralPath (Join-Path $staging $relative) -Destination $target -Force
    }
    Remove-Item -LiteralPath $staging -Recurse -Force
    return $files.Count
}

# The product name of the host task's messages: brand.ps1 of the installed release and its brand.env (installer\ first,
# then the install folder), copied next to the Windows tools. Nothing is copied when the release has none.
function Copy-WslHandoverBrand {
    param([string]$Distribution, [string]$LinuxDir, [string]$Bin)

    $brandScript = Get-WslHandoverSharePath -Distribution $Distribution -LinuxPath "$LinuxDir/installer/lib/brand.ps1"
    if ($brandScript -and (Test-Path -LiteralPath $brandScript -PathType Leaf)) { Copy-Item -LiteralPath $brandScript -Destination (Join-Path $Bin "brand.ps1") -Force }
    $copied = $false
    foreach ($candidate in @("$LinuxDir/installer/brand.env", "$LinuxDir/brand.env")) {
        $brandFile = Get-WslHandoverSharePath -Distribution $Distribution -LinuxPath $candidate
        if ($brandFile -and (Test-Path -LiteralPath $brandFile -PathType Leaf)) {
            Copy-Item -LiteralPath $brandFile -Destination (Join-Path $Bin "brand.env") -Force
            $copied = $true
            break
        }
    }
    # A release without a brand.env shows the default name again: an earlier copy is removed.
    if (-not $copied) { Remove-Item -LiteralPath (Join-Path $Bin "brand.env") -Force -ErrorAction SilentlyContinue }
}

# Writes install-location.json again with these values changed; every other key stays.
function Update-WslHandoverLocation {
    param([string]$Path, $Data, [hashtable]$Values)

    foreach ($key in $Values.Keys) {
        if ($Data.PSObject.Properties.Name -contains $key) { $Data.$key = $Values[$key] }
        else { $Data | Add-Member -NotePropertyName $key -NotePropertyValue $Values[$key] }
    }
    $json = ConvertTo-Json -InputObject $Data -Depth 6
    $temporary = "$Path.new"
    [System.IO.File]::WriteAllText($temporary, $json, (New-Object System.Text.UTF8Encoding($false)))
    Move-Item -LiteralPath $temporary -Destination $Path -Force
}

# The release folder this script came from, packed inside the distribution for the Linux refresh of the installer
# folder. Returns the Linux path of the archive, or "" when the release is fetched by upgrade.sh itself.
function New-WslHandoverReleaseArchive {
    param($Location, [string]$ReleaseRoot, [string]$TargetVersion)

    if (-not $TargetVersion -or -not $ReleaseRoot) { return "" }
    $versionFile = Join-Path $ReleaseRoot "installer\VERSION"
    if (-not (Test-Path -LiteralPath $versionFile -PathType Leaf) -or -not (Test-Path -LiteralPath (Join-Path $ReleaseRoot "installer\upgrade.sh") -PathType Leaf)) {
        return ""
    }
    if (([System.IO.File]::ReadAllText($versionFile)).Trim() -ne $TargetVersion) { return "" }
    $full = (Resolve-Path -LiteralPath $ReleaseRoot).ProviderPath
    $translated = ConvertTo-WslPath -Path $full
    if (-not $translated.Path) {
        Write-Info "The release in $full cannot be read from inside WSL, so the upgrade downloads v$TargetVersion itself."
        return ""
    }
    $stageScript = $script:WslStageScript.Replace("`r", "")
    $staged = Invoke-WslCommand -Distribution $Location.Distribution -User root -Command @("bash", "-c", $stageScript, "stage-release", $Location.LinuxDir, $translated.Path) -TimeoutSeconds 600
    if ($staged.ExitCode -ne 0) {
        Write-Warn "The release in $full could not be copied into WSL, so the upgrade downloads v$TargetVersion itself."
        return ""
    }
    return "$($Location.LinuxDir.TrimEnd('/'))/installer-new/release.tar.gz"
}

# After the Linux script finished: the Windows tools, the start with Windows and the network settings, the record.
function Complete-WslHandover {
    param($Location, [string]$LocationPath, [string]$HomeDir)

    $dist = $Location.Distribution
    $dir = $Location.LinuxDir.TrimEnd("/")
    $bin = Join-Path $HomeDir "bin"
    $values = @{}

    $installed = Read-WslHandoverText -Distribution $dist -LinuxPath "$dir/VERSION"
    if ($installed -match '^[0-9]+\.[0-9]+\.[0-9]+$') { $values["version"] = $installed }

    $windowsDir = Get-WslHandoverSharePath -Distribution $dist -LinuxPath "$dir/installer/windows"
    if (-not $windowsDir) {
        Write-Warn "The Windows tools of $($script:BrandName) could not be compared with this release, because Windows cannot open the files of WSL right now. They keep working; run the same command again later to bring them up to date."
    } elseif (Test-Path -LiteralPath $windowsDir -PathType Container) {
        $offered = Read-WslHandoverText -Distribution $dist -LinuxPath "$dir/installer/windows/VERSION"
        if (-not $offered) { $offered = Read-WslHandoverText -Distribution $dist -LinuxPath "$dir/installer/VERSION" }
        if ((ConvertTo-WslHandoverVersion $offered) -gt (ConvertTo-WslHandoverVersion $Location.WrapperVersion)) {
            try {
                $count = Copy-WslHandoverTree -From $windowsDir -To $bin
                Copy-WslHandoverBrand -Distribution $dist -LinuxDir $dir -Bin $bin
                $values["wrapperVersion"] = $offered
                Write-Ok "The Windows tools of $($script:BrandName) were brought up to v$offered ($count files in $bin)."
            } catch {
                Write-Warn "The Windows tools of $($script:BrandName) in $bin could not be brought up to date: $($_.Exception.Message) They keep working as they are; run the same command again to try once more."
            }
        }
    }

    $hostScript = Join-Path $bin "erezagent-host.ps1"
    if (-not (Test-Path -LiteralPath $hostScript -PathType Leaf)) {
        Write-Warn "$hostScript is missing, so the start with Windows and the network settings were not checked. Run the installer again to put it back."
    } else {
        $expose = Get-WslHandoverExpose -HomeDir $HomeDir
        $code = 1
        try {
            $code = & $script:WslHostScriptRunner -Path $hostScript -Distribution $dist -LinuxDir $dir -Expose $expose
        } catch {
            $code = 1
        }
        if ("$code" -eq "0" -or $null -eq $code) {
            Write-Ok "The start with Windows and the network settings are in place."
        } else {
            Write-Warn "The start with Windows and the network settings could not be applied again. $($script:BrandName) runs; to apply them, run in this window: & '$hostScript' register -Distribution $dist -LinuxDir $dir -Expose:`$$expose"
        }
    }

    if ($values.Count -gt 0) {
        try {
            Update-WslHandoverLocation -Path $LocationPath -Data $Location.Data -Values $values
        } catch {
            Write-Warn "$LocationPath could not be updated: $($_.Exception.Message) The next upgrade compares the Windows tools again."
        }
    }
}

# The whole hand-over. Returns $null when this is not an installation inside WSL (the Windows script then continues as
# it always did), otherwise the exit code the Windows script ends with.
# Free megabytes of the Windows drive that holds the distribution's virtual disk (the data location in the record), or
# $null when it cannot be measured. The virtual disk only grows, so the Linux disk check counts this drive as well.
function Get-WslHandoverHostFreeMb {
    param($Location)

    $dataLocation = ""
    if ($null -ne $Location -and $null -ne $Location.Data -and ($Location.Data.PSObject.Properties.Name -contains "dataLocation")) {
        $dataLocation = "$($Location.Data.dataLocation)".Trim()
    }
    if (-not $dataLocation) { return $null }
    try {
        $root = [System.IO.Path]::GetPathRoot($dataLocation)
        if (-not $root -or $root.StartsWith("\\")) { return $null }
        $drive = New-Object System.IO.DriveInfo($root)
        if (-not $drive.IsReady) { return $null }
        return [long][math]::Floor($drive.AvailableFreeSpace / 1MB)
    } catch {
        return $null
    }
}

function Invoke-WslHandover {
    param(
        [ValidateSet("upgrade", "rollback")][string]$Script,
        [System.Collections.IDictionary]$BoundParameters = @{},
        [object[]]$ExtraArguments = @(),
        [string]$ReleaseRoot = ""
    )

    $homeDir = Get-WslHandoverHome
    if (-not $homeDir) { return $null }
    $locationPath = Join-Path $homeDir "install-location.json"
    $location = Read-WslHandoverLocation -Path $locationPath
    if ($null -eq $location) { return $null }
    if ($location.Invalid) {
        Write-Fail $location.Reason
        Write-Fail "Nothing was changed. Run the installer again to repair the installation, or restore that file from a copy."
        return 1
    }
    if ($location.Engine -ne "wsl") { return $null }

    $dist = $location.Distribution
    Write-Info "$($script:BrandName) on this computer runs inside WSL (the '$dist' distribution). The $Script runs there, in this window."

    $mapped = ConvertTo-WslHandoverArguments -Script $Script -BoundParameters $BoundParameters -ExtraArguments $ExtraArguments
    if ($mapped.Error) {
        Write-Fail $mapped.Error
        Write-Fail "Nothing was changed."
        return 1
    }
    if (-not (Test-WslHandoverAccount -Account $location.Account)) {
        Write-Fail "$($script:BrandName) on this computer was installed by $($location.Account). Sign in as that account to upgrade or change it."
        return 1
    }
    if (-not [bool](& $script:WslHandoverElevated)) {
        Write-Fail "This needs administrator rights. Open PowerShell with 'Run as administrator' and run the same command again. Nothing was changed."
        return 1
    }

    $linuxScript = "installer/$Script.sh"
    $probe = Invoke-WslCommand -Distribution $dist -User root -Command @("test", "-f", "$($location.LinuxDir.TrimEnd('/'))/$linuxScript") -TimeoutSeconds 180
    if ($probe.ExitCode -ne 0) {
        if ($probe.ExitCode -eq 127 -and -not (Get-WslExePath)) {
            Write-Fail "WSL is not available on this computer, so $($script:BrandName) cannot be reached. Nothing was changed."
        } else {
            Write-Fail "The '$dist' distribution could not be started, or the $($script:BrandName) folder $($location.LinuxDir) in it is incomplete. Nothing was changed. In PowerShell, 'wsl --list --verbose' shows the distributions of this computer."
        }
        return 1
    }

    $variables = @{}
    foreach ($name in $script:WslHandoverPassThrough) {
        $value = [Environment]::GetEnvironmentVariable($name)
        if ($value) { $variables[$name] = $value }
    }
    $hostFreeMb = Get-WslHandoverHostFreeMb -Location $location
    if ($null -ne $hostFreeMb) { $variables["EREZAGENT_HOST_FREE_MB"] = [string]$hostFreeMb }
    $staged = $false
    $code = 1
    $awake = $false
    try {
        if ($Script -eq "upgrade" -and -not ($BoundParameters.ContainsKey("SkipSelfUpdate") -and [bool]$BoundParameters["SkipSelfUpdate"])) {
            if ($env:EREZAGENT_DEPLOY_ARCHIVE) {
                $translated = ConvertTo-WslPath -Path $env:EREZAGENT_DEPLOY_ARCHIVE
                if (-not $translated.Path) {
                    Write-Fail "EREZAGENT_DEPLOY_ARCHIVE: $($translated.Reason)"
                    Write-Fail "Nothing was changed."
                    return 1
                }
                $variables["EREZAGENT_DEPLOY_ARCHIVE"] = $translated.Path
            } else {
                $target = if ($BoundParameters.ContainsKey("NewVersion")) { "$($BoundParameters['NewVersion'])".Trim() } else { "" }
                $archive = New-WslHandoverReleaseArchive -Location $location -ReleaseRoot $ReleaseRoot -TargetVersion $target
                if ($archive) {
                    $variables["EREZAGENT_DEPLOY_ARCHIVE"] = $archive
                    $staged = $true
                }
            }
        }
        if (Get-Command Enable-UpgradeStayAwake -ErrorAction SilentlyContinue) { $awake = [bool](Enable-UpgradeStayAwake) }
        $run = Invoke-WslCommand -Distribution $dist -User root -WorkingDirectory $location.LinuxDir -Command (@("bash", $linuxScript) + $mapped.Arguments) -Variables $variables -Console
        $code = [int]$run.ExitCode
    } finally {
        if ($awake -and (Get-Command Disable-UpgradeStayAwake -ErrorAction SilentlyContinue)) { Disable-UpgradeStayAwake }
        if ($staged) {
            $null = Invoke-WslCommand -Distribution $dist -User root -Command @("rm", "-rf", "$($location.LinuxDir.TrimEnd('/'))/installer-new") -TimeoutSeconds 120
        }
    }

    # rollback.sh ends with 4 when it finished but could not compare the database schema: it did finish.
    $finished = ($code -eq 0) -or ($Script -eq "rollback" -and $code -eq 4)
    if ($finished) {
        Complete-WslHandover -Location $location -LocationPath $locationPath -HomeDir $homeDir
    }
    return $code
}

# install.ps1 -Reconfigure on a computer where the product runs inside its own WSL distribution: "review settings and
# restart" is installer/install.sh --reconfigure inside it, in this window (the review questions, the
# .env.backup-<time> copy, then docker compose up -d). Returns $null when this is not an installation inside WSL (the
# Windows script then looks at this folder), otherwise the exit code the Windows script ends with. After a review that
# was applied, the start with Windows and the network settings are applied again, because the port may have changed.
function Invoke-WslReconfigure {
    $homeDir = Get-WslHandoverHome
    if (-not $homeDir) { return $null }
    $locationPath = Join-Path $homeDir "install-location.json"
    $location = Read-WslHandoverLocation -Path $locationPath
    if ($null -eq $location) { return $null }
    if ($location.Invalid) {
        Write-Fail $location.Reason
        Write-Fail "Nothing was changed. Run the installer again to repair the installation, or restore that file from a copy."
        return 1
    }
    if ($location.Engine -ne "wsl") { return $null }

    $dist = $location.Distribution
    $dir = $location.LinuxDir.TrimEnd("/")
    Write-Info "$($script:BrandName) on this computer runs inside WSL (the '$dist' distribution). Your settings are reviewed there, in this window."
    if (-not (Test-WslHandoverAccount -Account $location.Account)) {
        Write-Fail "$($script:BrandName) on this computer was installed by $($location.Account). Sign in as that account to upgrade or change it."
        return 1
    }
    if (-not [bool](& $script:WslHandoverElevated)) {
        Write-Fail "This needs administrator rights. Open PowerShell with 'Run as administrator' and run the same command again. Nothing was changed."
        return 1
    }

    $linuxScript = "installer/install.sh"
    $probe = Invoke-WslCommand -Distribution $dist -User root -Command @("test", "-f", "$dir/$linuxScript") -TimeoutSeconds 180
    if ($probe.ExitCode -ne 0) {
        if ($probe.ExitCode -eq 127 -and -not (Get-WslExePath)) {
            Write-Fail "WSL is not available on this computer, so $($script:BrandName) cannot be reached. Nothing was changed."
        } else {
            Write-Fail "The '$dist' distribution could not be started, or the $($script:BrandName) folder $($location.LinuxDir) in it is incomplete. Nothing was changed. In PowerShell, 'wsl --list --verbose' shows the distributions of this computer."
        }
        return 1
    }
    # An installation made by an earlier release has an install.sh without this mode.
    $known = Invoke-WslCommand -Distribution $dist -User root -Command @("grep", "-q", "-F", "-e", "--reconfigure)", "$dir/$linuxScript") -TimeoutSeconds 180
    if ($known.ExitCode -ne 0) {
        Write-Fail "This installation of $($script:BrandName) is from an earlier release, which cannot review settings this way yet. Upgrade it first (.\installer\upgrade.ps1 <version>), then run the same command again. Nothing was changed."
        return 1
    }

    $variables = @{}
    foreach ($name in @("EREZAGENT_INSTALLER_INTERACTIVE", "EREZAGENT_NO_KEEP_AWAKE")) {
        $value = [Environment]::GetEnvironmentVariable($name)
        if ($value) { $variables[$name] = $value }
    }
    $run = Invoke-WslCommand -Distribution $dist -User root -WorkingDirectory $location.LinuxDir -Command @("bash", $linuxScript, "--reconfigure") -Variables $variables -Console
    $code = [int]$run.ExitCode
    if ($code -eq 0) {
        Complete-WslHandover -Location $location -LocationPath $locationPath -HomeDir $homeDir
    }
    return $code
}
