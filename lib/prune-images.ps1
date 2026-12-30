# prune-images.ps1 -- remove the ErezAgent images an upgrade leaves behind.
#
# PowerShell counterpart to prune-images.sh; the two behave the same.
#
# Every upgrade downloads the new images and used to leave all older versions
# on disk. After a SUCCESSFUL upgrade this removes, and only this:
#   1. ghcr.io/erezrozenbaum/erezagent-<name>:<x.y.z> for the seven service
#      images, when x.y.z is neither the version just installed, nor the
#      version it replaced (the VERSION file), nor a version the installation
#      was actually running before the upgrade (EREZAGENT_VERSION in .env and
#      the image tags of the running services; the VERSION file can lag behind
#      what runs, and the real rollback target must survive). Moving tags (latest and the like) and anything that
#      is not a plain x.y.z tag are never touched.
#   2. The Android image (erezagent-sandbox-android) that the local
#      erezagent-sandbox-android:latest tag pointed at before a newer one was
#      downloaded: its remaining registry tags, and the image itself by ID once
#      no tag refers to it. A running or stopped container that still uses an
#      image keeps it (docker refuses to remove it; -f is never used).
# It never runs `docker system prune` or `docker image prune`, never removes
# third-party images, the erezagent-sandbox-* tool images other than the
# superseded Android one, erezagent-project-* images, volumes or containers.
# The service images carry no ErezAgent source label, so untagged leftovers
# cannot be told apart from other people's images and are left alone.
#
# The cleanup is the last step of an upgrade and never fails it. The first
# cleanup after installing this script also removes everything earlier
# upgrades left behind, which can be a lot of space.
#
# Requires disk-preflight.ps1 and android-image.ps1 first; Write-Info /
# Write-Ok.

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

$script:PruneServiceNames = @("api", "worker", "connector", "security", "frontend", "sandbox-executor", "doc-renderer", "data-gateway")
$script:PruneRemoved = 0
$script:PruneKept = 0

# Removes one image reference or ID and counts the outcome; never throws.
function Remove-PrunedImage {
    param([string]$Target, [string]$Label)

    $result = Invoke-DiskDocker @("image", "rm", $Target)
    if ($result.Ok) {
        $script:PruneRemoved++
        Write-Host "    removed: $Label"
    } else {
        $script:PruneKept++
        Write-Host "    kept (still in use or shared): $Label"
    }
}

function Get-ImageId {
    param([string]$Reference)

    $result = Invoke-DiskDocker @("image", "inspect", "--format", "{{.Id}}", $Reference)
    if ($result.Ok -and $result.Lines.Count -gt 0) { return $result.Lines[0].Trim() }
    return ""
}

# The tag of the ErezAgent image of each running compose service (only the given
# service when one is named), in the order docker lists them. Images of other
# projects are ignored. Never throws.
function Get-ComposeImageVersions {
    param([string]$Service = "")

    $found = @()
    $result = Invoke-DiskDocker @("compose", "ps", "--format", "json")
    if ($result.Ok) {
        $prefix = "$($script:DiskRegistry)/erezagent-"
        $lines = @($result.Lines)
        if ($Service) {
            $lines = @($lines | Where-Object { $_ -match ('"Service"\s*:\s*"' + [regex]::Escape($Service) + '"') })
        }
        foreach ($match in [regex]::Matches(($lines -join "`n"), '"Image"\s*:\s*"([^"]*)"')) {
            $reference = $match.Groups[1].Value
            if ($reference.StartsWith($prefix) -and $reference.Contains(":")) {
                $found += $reference.Substring($reference.LastIndexOf(":") + 1)
            }
        }
    }
    return $found
}

# EREZAGENT_VERSION from the env file (empty when not set).
function Get-EnvFileVersion {
    param([string]$EnvFile = ".env")

    if (Test-Path -LiteralPath $EnvFile -PathType Leaf) {
        $line = Get-Content -LiteralPath $EnvFile | Where-Object { $_ -match '^EREZAGENT_VERSION=' } | Select-Object -First 1
        if ($line) { return (($line -replace '^EREZAGENT_VERSION=', '').Trim().Trim('"').Trim("'")) }
    }
    return ""
}

# The plain x.y.z versions this installation is using right now:
# EREZAGENT_VERSION in the env file and the tag of the ErezAgent image of every
# running compose service. Call it BEFORE an upgrade changes anything; the
# result is the -RunningVersions argument of Invoke-PruneSupersededImages.
function Get-RunningImageVersions {
    param([string]$EnvFile = ".env")

    $semver = '^[0-9]+\.[0-9]+\.[0-9]+$'
    $found = @(Get-EnvFileVersion -EnvFile $EnvFile) + @(Get-ComposeImageVersions)
    return @($found | Where-Object { $_ -match $semver } | Select-Object -Unique)
}

# The single version this installation is running right now, for the rollback
# target and the messages around it. In order: the tag of the running api image
# (any running ErezAgent service when api is not listed), EREZAGENT_VERSION in
# the env file, then the VERSION file. The first two must be a plain x.y.z; the
# VERSION file is used as it is ("" for a missing file or "unknown"). The
# VERSION file can lag behind what runs, so it comes last. Call it BEFORE an
# upgrade or rollback changes anything.
function Get-RunningInstallVersion {
    param([string]$EnvFile = ".env", [string]$VersionFile = "VERSION")

    $semver = '^[0-9]+\.[0-9]+\.[0-9]+$'
    $candidates = @(
        @(Get-ComposeImageVersions -Service "api"),
        @(Get-ComposeImageVersions),
        @(Get-EnvFileVersion -EnvFile $EnvFile)
    )
    foreach ($group in $candidates) {
        $first = $group | Where-Object { $_ -match $semver } | Select-Object -First 1
        if ($first) { return [string]$first }
    }
    if (Test-Path -LiteralPath $VersionFile -PathType Leaf) {
        $text = (Get-Content -LiteralPath $VersionFile -Raw)
        if ($null -ne $text) {
            $text = $text.Trim()
            if ($text -and $text -ne "unknown") { return $text }
        }
    }
    return ""
}

function Invoke-PruneSupersededImages {
    param([string]$Current, [string]$Previous, [string]$AndroidPreviousId = "", [string[]]$RunningVersions = @())

    $semver = '^[0-9]+\.[0-9]+\.[0-9]+$'
    $extra = @($RunningVersions | Where-Object { $_ -match $semver -and $_ -ne $Current -and $_ -ne $Previous } | Select-Object -Unique)
    if ($Current -notmatch $semver -or $Previous -notmatch $semver) {
        Write-Info "Old images were not cleaned up: the version this upgrade replaced ($Previous) is not a plain x.y.z version, so the images to keep cannot be told apart."
        return
    }
    $script:PruneRemoved = 0
    $script:PruneKept = 0
    Get-DockerFreeMb
    $before = $script:DiskFreeMb
    if ($extra.Count -gt 0) {
        $keptText = "v$Current, v$Previous and the version this installation was running (v$($extra -join ', v'))"
        Write-Info "Removing $($script:BrandName) images of other versions ($keptText are kept)..."
    } else {
        Write-Info "Removing $($script:BrandName) images older than v$Previous (v$Current and v$Previous are kept)..."
    }
    $list = Invoke-DiskDocker @("image", "ls", "--format", "{{.Repository}}:{{.Tag}}", "--filter", "reference=$($script:DiskRegistry)/erezagent-*")
    $refs = if ($list.Ok) { $list.Lines } else { @() }
    $activeId = Get-ImageId $script:AndroidLocalImage
    $prefix = "$($script:DiskRegistry)/erezagent-"
    foreach ($ref in $refs) {
        $separator = $ref.LastIndexOf(":")
        if ($separator -lt 1) { continue }
        $repo = $ref.Substring(0, $separator)
        $tag = $ref.Substring($separator + 1)
        if (-not $repo.StartsWith($prefix)) { continue }
        $name = $repo.Substring($prefix.Length)
        if ($name -eq "sandbox-android") {
            # Superseded Android images only: everything that is not the image
            # the local tag points at. Without a local tag nothing is touched.
            if (-not $activeId) { continue }
            $id = Get-ImageId $ref
            if ($id -and $id -ne $activeId) { Remove-PrunedImage -Target $ref -Label $ref }
            continue
        }
        if ($script:PruneServiceNames -notcontains $name) { continue }
        if ($tag -notmatch $semver) { continue }
        if ($tag -eq $Current -or $tag -eq $Previous -or $extra -contains $tag) { continue }
        Remove-PrunedImage -Target $ref -Label $ref
    }
    # The Android image the local tag used to point at: removed by its ID once
    # no tag refers to it any more (a tag someone else added keeps it).
    if ($AndroidPreviousId -and $AndroidPreviousId -ne $activeId) {
        $tags = Invoke-DiskDocker @("image", "inspect", "--format", "{{len .RepoTags}}", $AndroidPreviousId)
        if ($tags.Ok -and $tags.Lines.Count -gt 0 -and $tags.Lines[0].Trim() -eq "0") {
            Remove-PrunedImage -Target $AndroidPreviousId -Label "previous Android build image ($($AndroidPreviousId -replace '^sha256:', ''))"
        }
    }
    Get-DockerFreeMb
    $after = $script:DiskFreeMb
    if ($script:PruneRemoved -eq 0) {
        Write-Info "No older $($script:BrandName) images were found to remove."
    } else {
        Write-Ok "Removed $($script:PruneRemoved) old image(s). Images left behind by earlier upgrades are included, so the first cleanup can free a lot of space."
        if ($null -ne $before -and $null -ne $after -and $after -gt $before) {
            Write-Info "Free space for Docker: $(Format-DiskGb $before) -> $(Format-DiskGb $after) (about $(Format-DiskGb ($after - $before)) freed)."
        } else {
            Write-Info "To see how much space Docker uses now: docker system df"
        }
        if (Test-DockerDesktop) {
            Write-Info "Docker Desktop: the freed space is available to Docker again, but the disk image file on your computer does not shrink by itself."
        }
    }
    if ($script:PruneKept -gt 0) {
        Write-Info "$($script:PruneKept) image(s) were kept because a container still uses them or another tag points at them."
    }
}
