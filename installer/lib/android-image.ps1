# android-image.ps1 -- the optional Android build image.
#
# PowerShell counterpart to android-image.sh; the two behave the same.
#
# The image (about 4 GB to download, about 11 GB on disk) is not a compose
# service: the sandbox executor starts it on demand through the Docker socket
# under the local tag erezagent-sandbox-android:latest. It is NOT downloaded
# by every install and upgrade any more. The sandbox downloads the published
# image the first time an Android app is built. The scripts download it only
# when
#   (a) the customer asked for it (-WithAndroid, or "y" at the install
#       prompt) or already uses Android builds (the local
#       erezagent-sandbox-android:latest image exists, so an upgrade keeps it
#       fresh), AND
#   (b) the local image does not already carry the same
#       com.erezagent.android-toolchain label as the release: an image with
#       the same toolchain is never downloaded again.
# The registry tag is the toolchain name from images-manifest.json
# (android_toolchain, for example expo-sdk-57); a release series without it
# falls back to the legacy tag that equals the product version.
#
# Get-AndroidPlan sets $script:AndroidPlan to skip | current | pull and records
# the ID of the image the local tag points at right now
# ($script:AndroidPreviousId), so that prune-images.ps1 can remove it once the
# tag has moved on.
#
# Requires disk-preflight.ps1 first; Write-Info / Write-Ok / Write-Warn.

$script:AndroidLocalImage = "erezagent-sandbox-android:latest"
$script:AndroidToolchainLabel = "com.erezagent.android-toolchain"
$script:AndroidPlan = "skip"
$script:AndroidToolchain = ""
$script:AndroidPreviousId = ""
$script:AndroidStatus = "skip"

function Get-AndroidPlan {
    param([string]$Version, [bool]$Requested = $false)

    $manifest = Get-InstallerManifest
    $script:AndroidToolchain = Get-ManifestToolchain -Manifest $manifest -Version $Version
    $script:AndroidPreviousId = ""
    $id = Invoke-DiskDocker @("image", "inspect", "--format", "{{.Id}}", $script:AndroidLocalImage)
    if ($id.Ok -and $id.Lines.Count -gt 0) { $script:AndroidPreviousId = $id.Lines[0].Trim() }
    $script:AndroidPlan = "pull"
    if (-not $Requested -and -not $script:AndroidPreviousId) {
        $script:AndroidPlan = "skip"
        return
    }
    if ($script:AndroidPreviousId -and $script:AndroidToolchain) {
        # The labels are read as JSON: a quoted Go-template argument does not
        # survive Windows PowerShell 5.1's native argument passing.
        $labels = Invoke-DiskDocker @("image", "inspect", "--format", "{{json .Config.Labels}}", $script:AndroidLocalImage)
        if ($labels.Ok) {
            try {
                $parsed = ($labels.Lines -join "") | ConvertFrom-Json
                $property = if ($parsed) { $parsed.PSObject.Properties[$script:AndroidToolchainLabel] } else { $null }
                if ($property -and [string]$property.Value -eq $script:AndroidToolchain) { $script:AndroidPlan = "current" }
            } catch {
                $script:AndroidPlan = "pull"
            }
        }
    }
}

# Downloads the image for $script:AndroidToolchain (legacy version tag as the
# fallback) and points the local tag at it. Returns $false when that failed.
function Invoke-AndroidPull {
    param([string]$Version)

    $legacy = "$($script:DiskRegistry)/erezagent-sandbox-android:$Version"
    $ref = $legacy
    if ($script:AndroidToolchain) {
        $ref = "$($script:DiskRegistry)/erezagent-sandbox-android:$($script:AndroidToolchain)"
        if (-not (Invoke-AndroidDocker @("pull", $ref))) {
            Write-Info "The Android build image tagged $($script:AndroidToolchain) was not found -- trying the v$Version tag."
            $ref = $legacy
            if (-not (Invoke-AndroidDocker @("pull", $ref))) { return $false }
        }
    } elseif (-not (Invoke-AndroidDocker @("pull", $ref))) {
        return $false
    }
    return (Invoke-AndroidDocker @("tag", $ref, $script:AndroidLocalImage))
}

# Runs docker with its output visible (a download shows its progress); $true on exit code 0.
function Invoke-AndroidDocker {
    param([string[]]$DockerArgs)

    $previous = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $global:LASTEXITCODE = 0
        & $script:AndroidDockerRunner $DockerArgs | Out-Host
        return ($LASTEXITCODE -eq 0)
    } catch {
        return $false
    } finally {
        $ErrorActionPreference = $previous
    }
}

$script:AndroidDockerRunner = {
    param([string[]]$DockerArgs)
    docker @DockerArgs
}

# Acts on the plan from Get-AndroidPlan. A failed download is never fatal: the
# sandbox downloads the image on first use.
function Invoke-AndroidImageStep {
    param([string]$Version)

    switch ($script:AndroidPlan) {
        "current" {
            $script:AndroidStatus = "current"
            Write-Info "Android build image: already up to date (toolchain $($script:AndroidToolchain)), not downloading it again."
        }
        "pull" {
            Write-Info "Downloading the Android build image (about 4 GB, this may take a while)..."
            if (Invoke-AndroidPull -Version $Version) {
                $script:AndroidStatus = "ready"
                Write-Ok "Android build image ready."
            } else {
                $script:AndroidStatus = "failed"
                Write-Warn "Could not download the Android build image -- it is downloaded automatically the first time an Android app is built."
            }
        }
        default {
            $script:AndroidStatus = "skip"
            Write-Info "Android build image: not downloaded now -- it is downloaded automatically the first time an Android app is built (about 4 GB download, 11 GB disk). To download it now: add -WithAndroid."
        }
    }
}

# One line for the closing summary.
function Write-AndroidSummary {
    switch ($script:AndroidStatus) {
        "ready" { Write-Ok "Android build image: ready." }
        "current" { Write-Ok "Android build image: up to date." }
        "failed" { Write-Warn "Android build image: not downloaded -- it is downloaded automatically the first time an Android app is built." }
        default { Write-Info "Android build image: downloaded automatically the first time an Android app is built." }
    }
}
