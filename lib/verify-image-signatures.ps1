# verify-image-signatures.ps1 -- checks the images an install, upgrade or recovery has just downloaded before
# anything is started from them. The PowerShell twin of verify-image-signatures.sh.
#
# 1. THE SIGNED BUILD LIST (v4.120.0 and later). The build server writes the digest of every image of a release
#    into a build list, signs it with the build key and publishes it at <download address>/<version>/build.json
#    (tools/release_manifest.py build-list). The public half of the build key is pinned below; this file is part of
#    the installer archive the founder signs, so the chain is: the founder's release key -> these installer files
#    -> the build key -> the images. After a pull every image on this machine must carry the digest the list names
#    for it. For such a release a list that cannot be read, a signature that cannot be checked, or an image with
#    another digest returns $false and the caller stops; nothing has been started at that point.
#      EREZAGENT_DEPLOY_BUILD_LIST   a signed build list already on this machine (a machine that cannot reach the
#                                    download address); it is checked exactly like the downloaded one
#      EREZAGENT_DEPLOY_UNSIGNED=1   vendor and test use: a build that was never published (images built on this
#                                    machine, a release candidate); the list is not read and a warning says so
#    Both are read from the environment of the process only, never from .env.
#    A release older than 4.120.0 has no build list; its images are trusted as before (HTTPS from the registry).
#
# 2. COSIGN (optional, on top). When installer/cosign.pub is present and cosign is installed, every image is also
#    verified with `cosign verify --key`. The key is the public half of the COSIGN_PRIVATE_KEY release secret
#    (ci.yml sign-images); nothing in this repository invents a key. A configured key that does not verify an image
#    returns $false.
#
# Usage: Test-ImageSignatures -Version <version> [-Services <string[]>]
# Returns $true when the images may be used, $false when they must not be. A rollback keeps going with a warning:
# it returns to images this machine already ran.

if (-not (Get-Command Read-SignedDocument -ErrorAction SilentlyContinue)) {
    . (Join-Path $PSScriptRoot "self-update.ps1")
}

# The first release whose images are listed in a signed build list.
$script:ImageListFirstRelease = "4.120.0"
# The build public keys (Ed25519), newest first: the keys a build list may be signed with. The same list as
# RELEASE_BUILD_PUBLIC_KEYS in tools/release_manifest.py, verify-image-signatures.sh and the web installer's
# image_signatures.py (`py tools/release_manifest.py build-keygen` writes all four; a test keeps them equal).
# BEGIN RELEASE_BUILD_PUBLIC_KEYS
$script:ReleaseBuildPublicKeys = @(
    "-----BEGIN PUBLIC KEY-----`nMCowBQYDK2VwAyEAuVQCE8yXABsKfOA5T8nQJoScyqLmBW9UbHCBW2hb1BE=`n-----END PUBLIC KEY-----`n"
)
# END RELEASE_BUILD_PUBLIC_KEYS

# Every image of Version that is on this machine carries the digest the signed build list of Version names for
# it. Returns $false, after a warning that says what is wrong, when the list cannot be read or believed or an
# image differs.
function Test-ImageBuildList {
    param(
        [Parameter(Mandatory = $true)][string]$Version,
        [Parameter(Mandatory = $true)][string[]]$Services
    )
    $say = { param($kind, $text) if (Get-Command $kind -ErrorAction SilentlyContinue) { & $kind $text } }
    if ($env:EREZAGENT_DEPLOY_UNSIGNED -eq "1") {
        & $say "Write-Warn" "The images were NOT checked against the signed build list of v${Version}: EREZAGENT_DEPLOY_UNSIGNED=1 is set (vendor and test use, for a build that was not published)."
        return $true
    }
    $folder = "$($script:ReleaseDownloadBase)/$Version"
    if (@($script:ReleaseBuildPublicKeys).Count -eq 0) {
        & $say "Write-Warn" "The images of v$Version cannot be checked: this installer folder carries no build key. Download the installer files of v$Version again from $folder/ and run the same command."
        return $false
    }
    $source = "$folder/build.json"
    if ($env:EREZAGENT_DEPLOY_BUILD_LIST) { $source = $env:EREZAGENT_DEPLOY_BUILD_LIST }
    $read = Read-SignedDocument -Source $source -Keys $script:ReleaseBuildPublicKeys -Name "build"
    if ($read.Status -eq 0 -and -not ($read.Body.Contains('"format":"erezagent-release-build/1"') -and $read.Body.Contains('"version":"' + $Version + '"'))) {
        $read = @{ Status = 1; Body = ""; Why = "the document at $source is not the build list of v$Version" }
    }
    if ($read.Status -ne 0) {
        $site = $script:ReleaseDownloadBase -replace '/releases$', ''
        & $say "Write-Warn" "The signed build list of v$Version could not be used ($($read.Why)), so the images were not checked and nothing was started. Check that this computer can reach $site and run the same command again; on a computer without access, download build.json from $folder/ on a computer that has it, copy it here and set EREZAGENT_DEPLOY_BUILD_LIST to its path."
        return $false
    }
    & $say "Write-Info" "Checking the images against the signed build list of v$Version..."
    $registry = "ghcr.io/erezrozenbaum"
    $allOk = $true
    $checked = 0
    foreach ($service in $Services) {
        $imageName = switch ($service) { "connector_service" { "connector" } "security_service" { "security" } default { $service } }
        $repo = "${registry}/erezagent-${imageName}"
        $image = "${repo}:${Version}"
        $previous = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            $digests = @(docker image inspect --format "{{range .RepoDigests}}{{println .}}{{end}}" $image 2>$null)
            $inspectExit = $LASTEXITCODE
        } finally {
            $ErrorActionPreference = $previous
        }
        $global:LASTEXITCODE = 0
        # Not downloaded on this machine (a service this installation does not run), so nothing starts from it.
        if ($inspectExit -ne 0) { continue }
        $found = $false
        foreach ($line in $digests) {
            $digest = "$line".Trim()
            if (-not $digest.StartsWith("${repo}@sha256:")) { continue }
            $candidate = '"' + $image + "@" + $digest.Substring($repo.Length + 1) + '"'
            if ($read.Body.Contains($candidate)) { $found = $true }
        }
        if ($found) {
            & $say "Write-Info" "  matches the build list: $image"
            $checked++
        } else {
            & $say "Write-Warn" "  DOES NOT match the build list: $image. The image on this machine is not the one that was built for v$Version; it may have been replaced."
            $allOk = $false
        }
    }
    if ($allOk -and $checked -eq 0) {
        & $say "Write-Warn" "No image of v$Version was found on this machine, so nothing could be checked."
        return $false
    }
    return $allOk
}

# Remove-ServicesNewerThanRelease -Version <version> -- after going back to an older release, remove the
# container of a service that release's compose file does not name (it would stay behind, idle).
function Remove-ServicesNewerThanRelease {
    param([Parameter(Mandatory = $true)][string]$Version)
    $olderRelease = ($Version -match '^[0-9]+[.][0-9]+[.][0-9]+$') -and (([version]$Version) -lt ([version]"4.117.0"))
    if (-not $olderRelease) { return }
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    docker rm -f erezagent_data_gateway *> $null
    $global:LASTEXITCODE = 0
    $ErrorActionPreference = $previousPreference
}

function Test-ImageSignatures {
    param(
        [Parameter(Mandatory = $true)][string]$Version,
        [string[]]$Services = @()
    )

    if ($Services.Count -eq 0) {
        $Services = @("api", "worker", "frontend", "connector_service", "security_service", "sandbox-executor", "doc-renderer")
        # The data gateway image exists from 4.117.0 on. An older release (a rollback, or a recovery onto
        # the release a recovery point was made with) has no such image to verify.
        $olderRelease = ($Version -match '^[0-9]+\.[0-9]+\.[0-9]+$') -and (([version]$Version) -lt ([version]"4.117.0"))
        if (-not $olderRelease) { $Services += "data-gateway" }
    }

    $registry = "ghcr.io/erezrozenbaum"
    $pubKeyPath = Join-Path (Split-Path -Parent $PSScriptRoot) "cosign.pub"

    $listed = $false
    $hasBuildList = ($Version -notmatch '^[0-9]+[.][0-9]+[.][0-9]+$') -or (([version]$Version) -ge ([version]$script:ImageListFirstRelease))
    if ($hasBuildList) {
        if (-not (Test-ImageBuildList -Version $Version -Services $Services)) { return $false }
        $listed = $true
    }

    # cosign is an additional check. Without a published key or without cosign there is nothing more to do when
    # the build list was checked; for a release that has no build list it must never pass silently (docs/100
    # defect I2): a loud warning every time, and the recovery path still checks the digests the point recorded.
    if (-not (Test-Path $pubKeyPath)) {
        if (-not $listed -and (Get-Command Write-Warn -ErrorAction SilentlyContinue)) {
            Write-Warn "The images were NOT verified: v$Version was published before releases carried a signed build list, so its images are trusted only because they come over HTTPS from ghcr.io/erezrozenbaum."
        }
        return $true
    }
    if (-not (Get-Command cosign -ErrorAction SilentlyContinue)) {
        if (-not $listed -and (Get-Command Write-Warn -ErrorAction SilentlyContinue)) {
            Write-Warn "Image signatures were NOT verified: cosign is not installed. Install cosign (https://docs.sigstore.dev/cosign/installation/) to verify image provenance before trusting a pulled image."
        }
        return $true
    }

    if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
        Write-Info "Verifying image signatures against $pubKeyPath..."
    }
    $allOk = $true
    foreach ($service in $Services) {
        # Compose service names differ from image names for these two.
        $imageName = switch ($service) { "connector_service" { "connector" } "security_service" { "security" } default { $service } }
        $image = "${registry}/erezagent-${imageName}:${Version}"
        $ErrorActionPreference = "Continue"
        cosign verify --key $pubKeyPath $image *> $null
        $verifyExit = $LASTEXITCODE
        $ErrorActionPreference = "Stop"
        if ($verifyExit -eq 0) {
            if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
                Write-Info "  signature OK: $image"
            }
        } else {
            if (Get-Command Write-Warn -ErrorAction SilentlyContinue) {
                Write-Warn "  signature FAILED: $image"
            }
            $allOk = $false
        }
    }

    return $allOk
}
