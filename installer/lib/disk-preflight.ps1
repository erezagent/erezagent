# disk-preflight.ps1 -- is there enough free disk space for the images that are
# about to be downloaded? Also the image-manifest readers the Android and the
# cleanup helpers share.
#
# PowerShell counterpart to disk-preflight.sh; the two behave the same.
#
# The check runs BEFORE anything is changed (install, upgrade, rollback) and
# fails with a clear message instead of letting `docker compose pull` run out
# of space half way. It never blocks when the free space cannot be measured,
# and -Force always overrides it.
#
# What is measured: the free space of the disk Docker stores its images on, as
# the Docker daemon sees it. Docker Desktop: the free space inside Docker's
# disk, read by running `df` in a running ErezAgent container or in an image
# that is already on this host (nothing is downloaded), and also the drive that
# holds Docker Desktop's data when its default folder exists; the smaller value
# wins. Any other daemon: the same `df` inside a container.
#
# What is needed: the sum of disk_mb from images-manifest.json for the images
# that are NOT already on this host, plus a 25% margin. A manifest without those
# fields (an older release) falls back to constants: about 12 GB for the compose
# images, 11 GB for the Android image (only when it is going to be downloaded).
# The Android figure is an estimate: that image was never pulled to measure its
# size on disk (tools/measure_image_sizes.py).
# Images of older versions are not subtracted: they are removed only after a
# successful upgrade (see prune-images.ps1).
#
# An image whose new tag is not on this host is still not downloaded when the
# release re-tags an unchanged image: if an older image of the same name is on
# this host, the registry is asked for the digest of the new tag
# (docker buildx imagetools inspect <image>:<version> --format
# '{{.Manifest.Digest}}', 30 seconds at most), and the image counts as present
# when that digest is one of the local image's repo digests. Any error, a
# timeout or being offline keeps the full estimate for that image; after the
# first failed question the registry is not asked again in the same run.
#
# $script:DiskDockerRunner runs `docker <args>` and returns its output lines
# (it must leave the exit code in $LASTEXITCODE); $script:DiskRegistryRunner does
# the same for a registry question with a time limit in seconds;
# $script:DiskHostFreeBytes returns the free bytes of the drive a path is on.
# Tests replace all three.
#
# Requires Write-Info / Write-Warn from the calling script.

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

$script:InstallerLibDir = $PSScriptRoot
$script:DiskRegistry = "ghcr.io/erezrozenbaum"
# Key in images-manifest.json and image name of every docker-compose.yml image
# that is pulled from the ErezAgent registry.
$script:DiskComposeImages = @(
    @{ Key = "api"; Name = "api" },
    @{ Key = "worker"; Name = "worker" },
    @{ Key = "connector_service"; Name = "connector" },
    @{ Key = "security_service"; Name = "security" },
    @{ Key = "frontend"; Name = "frontend" },
    @{ Key = "sandbox_executor"; Name = "sandbox-executor" },
    @{ Key = "doc_renderer"; Name = "doc-renderer" },
    @{ Key = "data_gateway"; Name = "data-gateway" }
)
$script:DiskComposeFallbackMb = 1756   # per image, 8 images are about 14 GB
$script:DiskAndroidFallbackMb = 10995
$script:DiskMarginPercent = 125

$script:DiskRegistryTimeoutSeconds = 30
$script:DiskMissingImages = @()
$script:DiskUnchangedImages = @()
$script:DiskRegistryFailed = $false
$script:DiskRequiredMb = 0
$script:DiskFreeMb = $null
$script:DiskFreeSource = ""
$script:DiskFailMessage = ""

$script:DiskDockerRunner = {
    param([string[]]$DockerArgs)
    # Windows PowerShell 5.1 ends a script that runs under -ErrorAction Stop with NativeCommandError when a native
    # command with a redirected error stream writes to it, so the call runs with Continue.
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        docker @DockerArgs 2>$null
    } finally {
        $ErrorActionPreference = $previous
    }
}
$script:DiskRegistryRunner = {
    param([string[]]$DockerArgs, [int]$TimeoutSeconds)
    $job = Start-Job -ScriptBlock {
        param($DockerArgs)
        $ErrorActionPreference = "Continue"
        $output = @(docker @DockerArgs 2>$null)
        [pscustomobject]@{ Exit = $LASTEXITCODE; Lines = $output }
    } -ArgumentList (, $DockerArgs)
    try {
        if (-not (Wait-Job -Job $job -Timeout $TimeoutSeconds)) {
            $global:LASTEXITCODE = 1
            return
        }
        $answer = Receive-Job -Job $job
        $global:LASTEXITCODE = [int]$answer.Exit
        return $answer.Lines
    } finally {
        Remove-Job -Job $job -Force -ErrorAction SilentlyContinue
    }
}
$script:DiskHostFreeBytes = {
    param([string]$Path)
    try {
        $root = [System.IO.Path]::GetPathRoot($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path))
        return ([System.IO.DriveInfo]::new($root)).AvailableFreeSpace
    } catch {
        return $null
    }
}

# Runs docker through the runner; never throws. Ok is $true when the exit code was 0.
# -Registry uses the registry runner (with its time limit) instead.
function Invoke-DiskDocker {
    param([string[]]$DockerArgs, [switch]$Registry)

    $previous = $ErrorActionPreference
    $lines = @()
    $exit = 1
    try {
        $ErrorActionPreference = "Continue"
        $global:LASTEXITCODE = 0
        if ($Registry) {
            $lines = @(& $script:DiskRegistryRunner $DockerArgs $script:DiskRegistryTimeoutSeconds)
        } else {
            $lines = @(& $script:DiskDockerRunner $DockerArgs)
        }
        $exit = $LASTEXITCODE
    } catch {
        $exit = 1
    } finally {
        $ErrorActionPreference = $previous
    }
    return [pscustomobject]@{ Ok = ($exit -eq 0); Lines = @($lines | ForEach-Object { [string]$_ }) }
}

# The parsed images-manifest.json that belongs to this installer folder (next to
# the scripts, in an installer\ folder beside them, or in .\installer), or $null.
function Get-InstallerManifest {
    $base = Split-Path -Parent $script:InstallerLibDir
    foreach ($candidate in @(
            (Join-Path $base "images-manifest.json"),
            (Join-Path (Join-Path $base "installer") "images-manifest.json"),
            (Join-Path (Join-Path "." "installer") "images-manifest.json"))) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            try {
                return (Get-Content -LiteralPath $candidate -Raw -Encoding UTF8 | ConvertFrom-Json)
            } catch {
                return $null
            }
        }
    }
    return $null
}

# A positive integer field of an image entry (by manifest key, then by image
# name), or $null.
function Get-ManifestImageMb {
    param($Manifest, [string]$Key, [string]$Name, [string]$Field)

    if ($null -eq $Manifest -or $null -eq $Manifest.images) { return $null }
    $entry = $null
    foreach ($candidate in @($Key, $Name)) {
        $property = $Manifest.images.PSObject.Properties[$candidate]
        if ($property -and $property.Value) { $entry = $property.Value; break }
    }
    if ($null -eq $entry) { return $null }
    $value = $entry.PSObject.Properties[$Field]
    if ($null -eq $value) { return $null }
    $number = 0
    if ([int]::TryParse([string]$value.Value, [ref]$number) -and $number -gt 0) { return $number }
    return $null
}

# The Android toolchain tag, but only when the manifest describes exactly this
# version (a stale manifest from another release must not pick the toolchain)
# and the value is a plain docker tag. Otherwise "".
function Get-ManifestToolchain {
    param($Manifest, [string]$Version)

    if ($null -eq $Manifest -or [string]$Manifest.version -ne $Version) { return "" }
    $toolchain = [string]$Manifest.android_toolchain
    if ($toolchain -match '^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$') { return $toolchain }
    return ""
}

# The compose images of this version that are not on this host yet, as objects
# with Key and Name. An optional list of image names restricts the check.
function Get-MissingComposeImages {
    param([string]$Version, [string[]]$Only = @())

    $missing = @()
    # The data gateway image exists from 4.117.0 on: an older release has no such image to download.
    $olderRelease = ($Version -match '^[0-9]+[.][0-9]+[.][0-9]+$') -and (([version]$Version) -lt ([version]"4.117.0"))
    foreach ($image in $script:DiskComposeImages) {
        if ($Only.Count -gt 0 -and $Only -notcontains $image.Name) { continue }
        if ($olderRelease -and $image.Name -eq "data-gateway") { continue }
        $result = Invoke-DiskDocker @("image", "inspect", "$($script:DiskRegistry)/erezagent-$($image.Name):$Version")
        if (-not $result.Ok) { $missing += [pscustomobject]@{ Key = $image.Key; Name = $image.Name } }
    }
    return $missing
}

# True when an older image of this name is on this host and the registry says
# the new tag is the very same image (the digest equals one of the local image's
# repo digests), so nothing has to be downloaded for it. False on any doubt: no
# local image, offline, an error, an unreadable answer.
function Test-ImageUnchanged {
    param([string]$Version, [string]$Name)

    if ($script:DiskRegistryFailed) { return $false }
    $repo = "$($script:DiskRegistry)/erezagent-$Name"
    $list = Invoke-DiskDocker @("image", "ls", "--format", "{{.Repository}}:{{.Tag}}", "--filter", "reference=$repo")
    if (-not $list.Ok) { return $false }
    $candidates = @($list.Lines | ForEach-Object { $_.Trim() } | Where-Object {
            $_.StartsWith("${repo}:") -and $_.Length -gt ($repo.Length + 1) -and
            $_ -ne "${repo}:<none>" -and $_ -ne "${repo}:$Version" })
    if ($candidates.Count -eq 0) { return $false }
    $inspect = Invoke-DiskDocker (@("image", "inspect", "--format", "{{range .RepoDigests}}{{println .}}{{end}}") + $candidates)
    if (-not $inspect.Ok) { return $false }
    $local = @($inspect.Lines | Where-Object { $_ -match '@' } | ForEach-Object { ($_.Trim() -split '@', 2)[1] })
    if ($local.Count -eq 0) { return $false }
    $remote = Invoke-DiskDocker -Registry @("buildx", "imagetools", "inspect", "${repo}:$Version", "--format", "{{.Manifest.Digest}}")
    $digest = if ($remote.Ok) { (($remote.Lines -join "").Trim()) } else { "" }
    if ($digest -notmatch '^sha256:[0-9a-f]{64}$') {
        $script:DiskRegistryFailed = $true
        return $false
    }
    return ($local -contains $digest)
}

# Sets $script:DiskMissingImages (the images that have to be downloaded),
# $script:DiskUnchangedImages (new tag not local, but the same image as one that
# is) and $script:DiskRequiredMb (the size of the first list plus the margin; 0
# when there is nothing to download).
function Get-DiskPlan {
    param([string]$Version, [bool]$WithAndroid = $false, [string[]]$Only = @())

    $manifest = Get-InstallerManifest
    $script:DiskRegistryFailed = $false
    $script:DiskUnchangedImages = @()
    $script:DiskMissingImages = @()
    foreach ($image in @(Get-MissingComposeImages -Version $Version -Only $Only)) {
        if (Test-ImageUnchanged -Version $Version -Name $image.Name) {
            $script:DiskUnchangedImages += $image
        } else {
            $script:DiskMissingImages += $image
        }
    }
    $total = 0
    foreach ($image in $script:DiskMissingImages) {
        $size = Get-ManifestImageMb -Manifest $manifest -Key $image.Key -Name $image.Name -Field "disk_mb"
        if ($null -eq $size) { $size = $script:DiskComposeFallbackMb }
        $total += $size
    }
    if ($WithAndroid) {
        $size = Get-ManifestImageMb -Manifest $manifest -Key "sandbox_android" -Name "sandbox-android" -Field "disk_mb"
        if ($null -eq $size) { $size = $script:DiskAndroidFallbackMb }
        $total += $size
    }
    $script:DiskRequiredMb = [int][math]::Floor($total * $script:DiskMarginPercent / 100)
}

# Free megabytes from `df -Pk` output lines, or $null.
function ConvertFrom-DfOutput {
    param([string[]]$Lines)

    $data = @($Lines | Where-Object { $_ -and $_.Trim() })
    if ($data.Count -lt 2) { return $null }
    $fields = $data[1].Trim() -split '\s+'
    $kb = 0L
    if ($fields.Count -ge 4 -and [long]::TryParse($fields[3], [ref]$kb)) { return [long][math]::Floor($kb / 1024) }
    return $null
}

# True when the daemon is Docker Desktop.
function Test-DockerDesktop {
    $result = Invoke-DiskDocker @("info", "--format", "{{.OperatingSystem}}")
    return ($result.Ok -and (($result.Lines -join " ") -like "*Docker Desktop*"))
}

# Free megabytes inside Docker's disk, read from a running ErezAgent container
# or, failing that, from a container of an image that is already on this host
# (--pull=never: nothing is downloaded). $null when neither works.
function Get-DiskFreeInDaemon {
    $result = Invoke-DiskDocker @("compose", "exec", "-T", "api", "df", "-Pk", "/")
    $value = $null
    if ($result.Ok) { $value = ConvertFrom-DfOutput -Lines $result.Lines }
    if ($null -ne $value) { return $value }
    $images = Invoke-DiskDocker @("image", "ls", "--format", "{{.Repository}}:{{.Tag}}")
    if (-not $images.Ok) { return $null }
    $image = $images.Lines | Where-Object { $_ -match '^(alpine|busybox|redis|debian|ubuntu):[^<]' } | Select-Object -First 1
    if (-not $image) { return $null }
    $run = Invoke-DiskDocker @("run", "--rm", "--pull=never", "--network", "none", "--entrypoint", "df", $image, "-Pk", "/")
    if ($run.Ok) { return (ConvertFrom-DfOutput -Lines $run.Lines) }
    return $null
}

# The folder that holds Docker Desktop's disk image on this computer when it is
# in its default place (so the drive it sits on can be measured), else "".
function Get-DockerDesktopDataDir {
    if ($env:LOCALAPPDATA) {
        foreach ($sub in @("Docker\wsl", "Docker")) {
            $path = Join-Path $env:LOCALAPPDATA $sub
            if (Test-Path -LiteralPath $path -PathType Container) { return $path }
        }
    }
    return ""
}

# Sets $script:DiskFreeMb ($null when it cannot be measured) and
# $script:DiskFreeSource (what was measured, for the messages).
function Get-DockerFreeMb {
    $script:DiskFreeMb = $null
    $script:DiskFreeSource = ""
    $inDaemon = Get-DiskFreeInDaemon
    if (-not (Test-DockerDesktop)) {
        if ($null -ne $inDaemon) {
            $script:DiskFreeMb = $inDaemon
            $script:DiskFreeSource = "Docker's storage"
        }
        return
    }
    if ($null -ne $inDaemon) {
        $script:DiskFreeMb = $inDaemon
        $script:DiskFreeSource = "Docker Desktop's disk"
    }
    $dataDir = Get-DockerDesktopDataDir
    if ($dataDir) {
        $bytes = & $script:DiskHostFreeBytes $dataDir
        if ($null -ne $bytes) {
            $hostMb = [long][math]::Floor([double]$bytes / 1MB)
            if ($null -eq $script:DiskFreeMb -or $hostMb -lt $script:DiskFreeMb) {
                $script:DiskFreeMb = $hostMb
                $script:DiskFreeSource = "the drive that holds Docker Desktop's data ($dataDir)"
            }
        }
    }
}

function Format-DiskGb {
    param([double]$Mb)

    return (($Mb / 1024).ToString("F1", [System.Globalization.CultureInfo]::InvariantCulture)) + " GB"
}

# Returns $true when the download fits, when nothing has to be downloaded, when
# the free space cannot be measured, or when -Force was given. Returns $false
# with $script:DiskFailMessage set when there is not enough room; the caller
# prints the message and stops BEFORE changing anything.
function Test-DiskPreflight {
    param([string]$Version, [bool]$WithAndroid = $false, [bool]$Force = $false, [string[]]$Only = @())

    $script:DiskFailMessage = ""
    Get-DiskPlan -Version $Version -WithAndroid $WithAndroid -Only $Only
    if ($script:DiskUnchangedImages.Count -gt 0) {
        Write-Info "Disk space: $($script:DiskUnchangedImages.Count) image(s) of v$Version are identical to the ones already on this host and are not downloaded again."
    }
    if ($script:DiskRequiredMb -eq 0) {
        Write-Info "Disk space: every image for v$Version is already on this host, nothing to download."
        return $true
    }
    $need = Format-DiskGb $script:DiskRequiredMb
    Get-DockerFreeMb
    if ($null -eq $script:DiskFreeMb) {
        Write-Warn "Disk space: could not measure the free space Docker has. About $need is needed for the download; continuing."
        return $true
    }
    $free = Format-DiskGb $script:DiskFreeMb
    if ($script:DiskFreeMb -ge $script:DiskRequiredMb) {
        Write-Info "Disk space: $free free on $($script:DiskFreeSource), about $need needed for the download."
        return $true
    }
    if ($Force) {
        Write-Warn "Disk space: only $free is free on $($script:DiskFreeSource) and about $need is needed. Continuing because -Force was given."
        return $true
    }
    $script:DiskFailMessage = "Not enough free disk space: about $need is needed for the download, but only $free is free on $($script:DiskFreeSource). Nothing was changed.`n" +
        "  To see what Docker uses: docker system df`n" +
        "  Free some space (remove containers and images you no longer need, or move Docker's data to a larger disk) and run this again. After a successful upgrade $($script:BrandName) removes its own images of older versions and keeps the current and the previous version.`n" +
        "  To continue anyway: add -Force."
    return $false
}
