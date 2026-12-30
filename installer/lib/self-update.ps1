# self-update.ps1 -- keep the installer folder as new as the version being installed, and
# read which version is really running.
#
# Two ways an upgrade used to report success while the old version kept running:
#
# 1. The installer folder was older than the version being installed (a copy kept from an
#    earlier install): the old script did not know about steps added since. Invoke-InstallerSelfUpdate
#    compares the script's own version with the target version and, when it is older,
#    downloads the installer archive of that release from the vendor's download address, checked
#    against the SHA-256 of the release manifest the founder signed (v4.120.0; the signature is
#    checked with the release keys below), keeps what it replaces in installer.backup-<timestamp>\
#    and starts the new script.
# 2. The VERSION file was treated as the truth about what runs. It only records what the
#    last upgrade wrote. Get-ApiReportedVersion asks the running API instead, and
#    Test-RunningVersion checks the API and every core service after the upgrade.
#
# Nothing here touches .env, docker-compose.override.yml, backups, licences or data.

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

$script:DeployRepo = "erezrozenbaum/ErezAgent-Deploy"
# Where each release keeps its installer archive and its signed manifest (v4.120.0).
$script:ReleaseDownloadBase = "https://downloads.erezagent.com/releases"
# The release public keys (Ed25519), newest first; the same list as RELEASE_PUBLIC_KEYS in
# backend/api/services/signed_release.py and self-update.sh (a test keeps them equal).
$script:ReleasePublicKeys = @(
    "-----BEGIN PUBLIC KEY-----`nMCowBQYDK2VwAyEAoi0ndegv8m9LQlVzMiCkC4W5s+5FHHksx9B0jA4Ig34=`n-----END PUBLIC KEY-----`n"
)

# The openssl program of this machine (PATH, or the copy Git for Windows ships), or $null. Only
# OpenSSL 3 or later can check an Ed25519 signature over raw bytes.
function Find-OpenSsl {
    $candidates = @()
    $onPath = Get-Command openssl -ErrorAction SilentlyContinue
    if ($onPath) { $candidates += $onPath.Source }
    foreach ($root in @($env:ProgramFiles, ${env:ProgramFiles(x86)})) {
        if ($root) { $candidates += (Join-Path $root "Git\usr\bin\openssl.exe"); $candidates += (Join-Path $root "Git\mingw64\bin\openssl.exe") }
    }
    foreach ($candidate in $candidates) {
        if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) { continue }
        $previous = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try { $banner = (& $candidate version 2>$null | Out-String) } finally { $ErrorActionPreference = $previous }
        if ($banner -match '^OpenSSL [3-9]') { return $candidate }
    }
    return $null
}

# The address and SHA-256 of the installer archive of TargetVersion, read from the signed manifest
# under $script:ReleaseDownloadBase and believed only when its signature holds under one of
# $script:ReleasePublicKeys. The envelope is {"manifest":<canonical JSON>,"signature":"<base64url>"};
# the signature covers the canonical bytes exactly as they stand. Throws with the reason otherwise.
function Get-SignedReleaseSource {
    param([string]$TargetVersion, [string]$Work)
    $base = "$($script:ReleaseDownloadBase)/$TargetVersion"
    $manifestFile = Join-Path $Work "manifest.json"
    try {
        Invoke-WebRequest -Uri "$base/manifest.json" -OutFile $manifestFile -UseBasicParsing -TimeoutSec 60 -Headers @{ "User-Agent" = "erezagent-installer" }
    } catch {
        throw "the signed release manifest could not be downloaded from $base/manifest.json ($($_.Exception.Message)); on a machine without access download erezagent-deploy-$TargetVersion.zip from there and set EREZAGENT_DEPLOY_ARCHIVE to its path"
    }
    if ((Get-Item -LiteralPath $manifestFile).Length -gt 65536) { throw "the release manifest is larger than expected" }
    $text = [System.IO.File]::ReadAllText($manifestFile, [System.Text.Encoding]::UTF8).Trim()
    $match = [regex]::Match($text, '^\{"manifest":(\{.*\}),"signature":"([A-Za-z0-9_-]{86})"\}$', [System.Text.RegularExpressions.RegexOptions]::Singleline)
    if (-not $match.Success) { throw "the release manifest at $base/manifest.json is not a signed manifest" }
    $openssl = Find-OpenSsl
    if (-not $openssl) { throw "OpenSSL 3 is needed to check the signature of the release manifest (Git for Windows includes it); or download erezagent-deploy-$TargetVersion.zip from $base/ and set EREZAGENT_DEPLOY_ARCHIVE to its path" }
    $body = $match.Groups[1].Value
    $bodyFile = Join-Path $Work "manifest.body"
    $sigFile = Join-Path $Work "manifest.sig"
    [System.IO.File]::WriteAllBytes($bodyFile, [System.Text.Encoding]::ASCII.GetBytes($body))
    $b64 = $match.Groups[2].Value.Replace("-", "+").Replace("_", "/") + "=="
    [System.IO.File]::WriteAllBytes($sigFile, [System.Convert]::FromBase64String($b64))
    $verified = $false
    $n = 0
    foreach ($pem in $script:ReleasePublicKeys) {
        $n++
        $keyFile = Join-Path $Work "release-key-$n.pem"
        [System.IO.File]::WriteAllText($keyFile, $pem, (New-Object System.Text.UTF8Encoding($false)))
        $previous = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            & $openssl pkeyutl -verify -pubin -inkey $keyFile -rawin -in $bodyFile -sigfile $sigFile *> $null
            $exitCode = $LASTEXITCODE
        } finally { $ErrorActionPreference = $previous }
        if ($exitCode -eq 0) { $verified = $true; break }
    }
    if (-not $verified) { throw "the release manifest at $base/manifest.json is not signed by a release key this installer trusts" }
    $manifest = $body | ConvertFrom-Json
    if ($manifest.format -ne "erezagent-release-manifest/1" -or $manifest.version -ne $TargetVersion) {
        throw "the signed release manifest is not the one of v$TargetVersion"
    }
    if (@($manifest.withdrawn_versions) -contains $TargetVersion) {
        throw "v$TargetVersion was withdrawn and is no longer installed; choose a later version"
    }
    $name = "erezagent-deploy-$TargetVersion.zip"
    foreach ($item in @($manifest.artifacts)) {
        if ($item.name -eq $name -and "$($item.url)".StartsWith("https://") -and "$($item.sha256)" -match '^[0-9a-f]{64}$' -and "$($item.url)" -notmatch '\s') {
            return @{ Url = "$($item.url)"; Sha256 = "$($item.sha256)" }
        }
    }
    throw "the signed release manifest does not list the v$TargetVersion installer archive"
}

# Reads a signed document -- the envelope {"manifest":<canonical JSON>,"signature":"<base64url>"} -- from Source
# (an https address, or a file on this machine) and believes it only when its signature holds under one of Keys
# (public keys in PEM form). The signature covers the bytes exactly as they stand, so they are cut out of the
# answer and never rewritten. Returns @{ Status; Body; Why }: Status 0 with the canonical JSON in Body, 2 when the
# document could not be read at all (no connection, no such file, no OpenSSL 3), 1 when it was read and cannot be
# believed; Why says which. Never throws.
function Read-SignedDocument {
    param([string]$Source, [string[]]$Keys, [string]$Name = "document")
    $work = Join-Path ([System.IO.Path]::GetTempPath()) ("erezagent-signed-" + [System.Guid]::NewGuid().ToString("N"))
    try {
        New-Item -ItemType Directory -Path $work -Force | Out-Null
        $openssl = Find-OpenSsl
        if (-not $openssl) { return @{ Status = 2; Body = ""; Why = "OpenSSL 3 is needed to check a signature and was not found on this computer (Git for Windows includes it)" } }
        $file = Join-Path $work "$Name.json"
        if ($Source.StartsWith("https://")) {
            try {
                Invoke-WebRequest -Uri $Source -OutFile $file -UseBasicParsing -TimeoutSec 60 -Headers @{ "User-Agent" = "erezagent-installer" }
            } catch {
                return @{ Status = 2; Body = ""; Why = "it could not be downloaded from $Source" }
            }
        } else {
            if (-not (Test-Path -LiteralPath $Source -PathType Leaf)) { return @{ Status = 2; Body = ""; Why = "the file $Source could not be read" } }
            Copy-Item -LiteralPath $Source -Destination $file -Force
        }
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { return @{ Status = 2; Body = ""; Why = "it could not be downloaded from $Source" } }
        if ((Get-Item -LiteralPath $file).Length -gt 65536) { return @{ Status = 1; Body = ""; Why = "the answer from $Source is larger than a signed document is" } }
        $text = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8).Trim()
        $match = [regex]::Match($text, '^\{"manifest":(\{.*\}),"signature":"([A-Za-z0-9_-]{86})"\}$', [System.Text.RegularExpressions.RegexOptions]::Singleline)
        if (-not $match.Success) { return @{ Status = 1; Body = ""; Why = "the answer from $Source is not a signed document" } }
        $body = $match.Groups[1].Value
        $bodyFile = Join-Path $work "$Name.body"
        $sigFile = Join-Path $work "$Name.sig"
        [System.IO.File]::WriteAllBytes($bodyFile, [System.Text.Encoding]::UTF8.GetBytes($body))
        $b64 = $match.Groups[2].Value.Replace("-", "+").Replace("_", "/") + "=="
        [System.IO.File]::WriteAllBytes($sigFile, [System.Convert]::FromBase64String($b64))
        $n = 0
        foreach ($pem in @($Keys)) {
            if (-not $pem) { continue }
            $n++
            $keyFile = Join-Path $work "$Name-key-$n.pem"
            [System.IO.File]::WriteAllText($keyFile, $pem, (New-Object System.Text.UTF8Encoding($false)))
            $previous = $ErrorActionPreference
            $ErrorActionPreference = "Continue"
            try {
                & $openssl pkeyutl -verify -pubin -inkey $keyFile -rawin -in $bodyFile -sigfile $sigFile *> $null
                $exitCode = $LASTEXITCODE
            } finally { $ErrorActionPreference = $previous }
            $global:LASTEXITCODE = 0
            if ($exitCode -eq 0) { return @{ Status = 0; Body = $body; Why = "" } }
        }
        return @{ Status = 1; Body = ""; Why = "the document at $Source is not signed by a key this installer trusts" }
    } catch {
        return @{ Status = 1; Body = ""; Why = "the answer from $Source could not be read as a signed document" }
    } finally {
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# True when this run was told to take the release files from somewhere other than the signed download
# (EREZAGENT_DEPLOY_ARCHIVE, EREZAGENT_DEPLOY_ARCHIVE_URL or EREZAGENT_DEPLOY_TOKEN). Read from the environment of
# the process only, never from .env.
function Test-ReleaseSupportRoute {
    return [bool]($env:EREZAGENT_DEPLOY_ARCHIVE -or $env:EREZAGENT_DEPLOY_ARCHIVE_URL -or $env:EREZAGENT_DEPLOY_TOKEN)
}

# "" when TargetVersion may be installed, otherwise one sentence that says why not. The vendor keeps a list of
# withdrawn versions at <download address>/withdrawn.json, signed with the release key; a version on it is never
# installed, whatever route the release files came by. A list that cannot be read or believed stops the
# installation as well (nothing has been changed at that point), except on the support routes
# (Test-ReleaseSupportRoute), where it is a warning: those are told where the release comes from and are used on
# machines that cannot reach the download address.
function Get-ReleaseWithdrawnProblem {
    param([string]$TargetVersion)
    if ($TargetVersion -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$') { return "" }
    # Vendor and test use: a build that was never published is on no list, and nothing is downloaded for it.
    if ($env:EREZAGENT_DEPLOY_UNSIGNED -eq "1") { return "" }
    $source = "$($script:ReleaseDownloadBase)/withdrawn.json"
    $read = Read-SignedDocument -Source $source -Keys $script:ReleasePublicKeys -Name "withdrawn"
    if ($read.Status -eq 0 -and -not $read.Body.Contains('"format":"erezagent-release-withdrawn/1"')) {
        $read = @{ Status = 1; Body = ""; Why = "the document at $source is not a list of withdrawn versions" }
    }
    if ($read.Status -eq 0) {
        if ($read.Body.Contains('"' + $TargetVersion + '"')) {
            return "Version $TargetVersion was withdrawn and is no longer installed. Choose a later version. Nothing was changed."
        }
        return ""
    }
    if (Test-ReleaseSupportRoute) {
        if (Get-Command Write-Warn -ErrorAction SilentlyContinue) { Write-Warn "The list of withdrawn versions was not checked ($($read.Why))." }
        return ""
    }
    $site = $script:ReleaseDownloadBase -replace '/releases$', ''
    return "The list of withdrawn versions could not be checked ($($read.Why)), so nothing was changed. Check that this computer can reach $site and run the same command again."
}
$script:CoreServices = @("api", "worker", "connector_service", "security_service", "frontend")

# -1, 0 or 1 for two plain x.y.z versions; 0 when either is not one (nothing to compare).
function Compare-SemVer {
    param([string]$Left, [string]$Right)

    $pattern = '^([0-9]+)\.([0-9]+)\.([0-9]+)$'
    $l = [regex]::Match($Left, $pattern)
    $r = [regex]::Match($Right, $pattern)
    if (-not $l.Success -or -not $r.Success) { return 0 }
    for ($i = 1; $i -le 3; $i++) {
        $a = [int]$l.Groups[$i].Value
        $b = [int]$r.Groups[$i].Value
        if ($a -lt $b) { return -1 }
        if ($a -gt $b) { return 1 }
    }
    return 0
}

# The version the running API reports in /api/health, or "" when it does not answer or
# the answer is not a plain x.y.z version. Never throws.
function Get-ApiReportedVersion {
    param([string]$ApiUrl)

    try {
        $health = Invoke-RestMethod -Uri "$ApiUrl/api/health" -TimeoutSec 5
        $reported = [string]$health.version
        if ($reported -match '^[0-9]+\.[0-9]+\.[0-9]+$') { return $reported }
    } catch {}
    return ""
}

# $true when every running core service uses the image of this version, $false when one
# does not (an image tagged latest, or another version), $null when nothing could be read.
function Test-ServiceImagesAtVersion {
    param([string]$Version)

    $seen = 0
    foreach ($service in $script:CoreServices) {
        foreach ($tag in @(Get-ComposeImageVersions -Service $service)) {
            $seen++
            if ($tag -ne $Version) { return $false }
        }
    }
    if ($seen -eq 0) { return $null }
    return $true
}

# An empty string when the API and every core service run $Version, otherwise a sentence
# that says what runs instead. A version that cannot be read is not a failure.
function Test-RunningVersion {
    param([string]$Version, [string]$ApiUrl)

    $reported = ""
    for ($i = 0; $i -lt 6 -and -not $reported; $i++) {
        $reported = Get-ApiReportedVersion -ApiUrl $ApiUrl
        if (-not $reported) { Start-Sleep -Seconds 5 }
    }
    if ($reported -and $reported -ne $Version) {
        return "The API reports v$reported although v$Version was started."
    }
    foreach ($service in $script:CoreServices) {
        foreach ($tag in @(Get-ComposeImageVersions -Service $service)) {
            if ($tag -ne $Version) { return "The $service service runs an image tagged '$tag' instead of v$Version." }
        }
    }
    return ""
}

# Replaces the files of $Destination with those of $Source in two quick phases, so a failure never leaves a mix: every
# file is first copied into a staging folder next to the destination (a failure there replaces nothing), then each
# file is moved over its target (a rename on the same volume). The upgrade scripts are moved next to last and VERSION strictly last: if
# anything interrupts the second phase, the script on disk still looks older than the release and a new run
# refreshes again. Throws when a file cannot be written; the caller restores from its backup.
function Copy-ReleaseTree {
    param([string]$Source, [string]$Destination, [string]$StagingRoot)

    $sourceRoot = (Resolve-Path -LiteralPath $Source).ProviderPath.TrimEnd("\", "/")
    $files = @(Get-ChildItem -LiteralPath $sourceRoot -Recurse -File -Force)
    $staging = Join-Path $StagingRoot ([guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $staging -Force -ErrorAction Stop | Out-Null
    try {
        foreach ($file in $files) {
            $relative = $file.FullName.Substring($sourceRoot.Length).TrimStart("\", "/")
            $stagedPath = Join-Path $staging $relative
            New-Item -ItemType Directory -Path (Split-Path -Parent $stagedPath) -Force -ErrorAction Stop | Out-Null
            Copy-Item -LiteralPath $file.FullName -Destination $stagedPath -Force -ErrorAction Stop
        }
        $ordered = @($files | Where-Object { $_.Name -notin @("upgrade.sh", "upgrade.ps1", "VERSION") }) +
            @($files | Where-Object { $_.Name -in @("upgrade.sh", "upgrade.ps1") }) +
            @($files | Where-Object { $_.Name -eq "VERSION" })
        foreach ($file in $ordered) {
            $relative = $file.FullName.Substring($sourceRoot.Length).TrimStart("\", "/")
            $target = Join-Path $Destination $relative
            New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force -ErrorAction Stop | Out-Null
            Move-Item -LiteralPath (Join-Path $staging $relative) -Destination $target -Force -ErrorAction Stop
        }
    } finally {
        Remove-Item -LiteralPath $staging -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Puts the files a failed refresh had begun to replace back from the backup, so the folder is never left half old and
# half new. A file that cannot be put back stays in the backup.
function Restore-InstallerFromBackup {
    param([string]$Backup, [string]$InstallRoot)

    foreach ($name in @("installer", "lib")) {
        $from = Join-Path $Backup $name
        if (Test-Path -LiteralPath $from) {
            try { Copy-ReleaseTree -Source $from -Destination (Join-Path $InstallRoot $name) -StagingRoot $InstallRoot } catch { }
        }
    }
    foreach ($name in @("docker-compose.yml", "install.sh", "install.ps1")) {
        $from = Join-Path $Backup $name
        if (Test-Path -LiteralPath $from) {
            try { Copy-Item -LiteralPath $from -Destination (Join-Path $InstallRoot $name) -Force } catch { }
        }
    }
    Remove-Item -LiteralPath (Join-Path $InstallRoot ".upgrade_installer_backup") -Force -ErrorAction SilentlyContinue
}

# When this run (or the run that handed over to it) refreshed the installer folder for TargetVersion and the upgrade then
# stopped before any service was touched, puts the previous installer files, lib folder, docker-compose.yml, install.sh
# and install.ps1 back from the installer.backup-<timestamp> folder the refresh recorded in .upgrade_installer_backup
# (line 1: the folder, line 2: the version the refresh was for). A note for another version is left alone. Says so in
# one line when it put files back. Never throws.
function Undo-InstallerSelfUpdate {
    param([string]$TargetVersion, [string]$InstallRoot = (Get-Location).ProviderPath)

    try {
        $note = Join-Path $InstallRoot ".upgrade_installer_backup"
        if (-not (Test-Path -LiteralPath $note -PathType Leaf)) { return }
        $lines = @([System.IO.File]::ReadAllLines($note))
        if ($lines.Count -lt 2 -or $lines[1].Trim() -ne $TargetVersion) { return }
        $backup = $lines[0].Trim()
        if (-not $backup -or -not (Test-Path -LiteralPath $backup -PathType Container)) { return }
        Restore-InstallerFromBackup -Backup $backup -InstallRoot $InstallRoot
        Write-Info "The upgrade stopped before anything was changed, so the installer files and docker-compose.yml were put back as they were before it started (a copy is in $backup). The next upgrade refreshes them again."
    } catch { }
}

# Refreshes the installer folder from the release being installed when this script is older
# than it. Returns "current" (nothing to do) or "updated" (files replaced; the caller starts
# the new script). Throws with a message that says what to do when it cannot refresh.
# By default the archive comes from $script:ReleaseDownloadBase/<version>/, checked against the signed
# manifest there (Get-SignedReleaseSource). EREZAGENT_DEPLOY_ARCHIVE names a zip of that release
# already on this machine (offline installs); EREZAGENT_DEPLOY_ARCHIVE_URL replaces the download
# address (an internal mirror; no manifest is read); EREZAGENT_DEPLOY_TOKEN, when set, is a read-only
# GitHub token for the ErezAgent-Deploy repository (the release is then fetched through the GitHub
# API with that token).
function Invoke-InstallerSelfUpdate {
    param(
        [string]$ScriptVersion,
        [string]$TargetVersion,
        [string]$InstallRoot = (Get-Location).ProviderPath,
        # The folder this script runs from (installer\). When given, its parent must be the install root.
        [string]$ScriptDir = ""
    )

    if ((Compare-SemVer $ScriptVersion $TargetVersion) -ge 0) { return "current" }

    # Only an install folder is refreshed: the one that holds .env and docker-compose.yml and whose
    # installer\ folder is this script's own. Anywhere else it would write files that nothing uses
    # and then start the old script again.
    $notRoot = -not (Test-Path -LiteralPath (Join-Path $InstallRoot ".env")) -or -not (Test-Path -LiteralPath (Join-Path $InstallRoot "docker-compose.yml"))
    if (-not $notRoot -and $ScriptDir) {
        $parent = (Resolve-Path -LiteralPath (Join-Path $ScriptDir "..")).ProviderPath.TrimEnd("\", "/")
        $notRoot = $parent -ne (Resolve-Path -LiteralPath $InstallRoot).ProviderPath.TrimEnd("\", "/")
    }
    if ($notRoot) {
        throw "this is not the install folder (the one that holds .env, docker-compose.yml and this installer folder); run the script from there, for example: cd C:\erezagent; .\installer\upgrade.ps1 $TargetVersion"
    }

    Write-Warn "This installer folder is v$ScriptVersion, older than the v$TargetVersion being installed. Refreshing it from the v$TargetVersion release first."
    # Windows PowerShell 5.1 draws a progress bar that makes a large download many times slower.
    $ProgressPreference = "SilentlyContinue"
    $writing = $false
    $work = Join-Path ([System.IO.Path]::GetTempPath()) ("erezagent-installer-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $work | Out-Null
    try {
        $archive = $env:EREZAGENT_DEPLOY_ARCHIVE
        if (-not $archive) {
            $url = $env:EREZAGENT_DEPLOY_ARCHIVE_URL
            if ($url -and -not $url.StartsWith("https://")) { throw "EREZAGENT_DEPLOY_ARCHIVE_URL must be an https address" }
            $headers = @{ "User-Agent" = "erezagent-installer" }
            if (-not $url -and $env:EREZAGENT_DEPLOY_TOKEN) {
                $url = "https://api.github.com/repos/$($script:DeployRepo)/zipball/v$TargetVersion"
                $headers["Authorization"] = "Bearer $($env:EREZAGENT_DEPLOY_TOKEN)"
                $headers["Accept"] = "application/vnd.github+json"
            }
            $expected = $null
            if (-not $url) {
                $signed = Get-SignedReleaseSource -TargetVersion $TargetVersion -Work $work
                $url = $signed.Url
                $expected = $signed.Sha256
            }
            $archive = Join-Path $work "release.zip"
            try {
                $response = Invoke-WebRequest -Uri $url -OutFile $archive -UseBasicParsing -TimeoutSec 180 -Headers $headers -PassThru
                # A mirror that redirects to plain http is refused; the file is not used.
                $finalUri = $null
                if ($response -and $response.BaseResponse) {
                    $finalUri = $response.BaseResponse.ResponseUri
                    if (-not $finalUri -and $response.BaseResponse.RequestMessage) { $finalUri = $response.BaseResponse.RequestMessage.RequestUri }
                }
                if ($finalUri -and $finalUri.Scheme -ne "https") { throw "the download was redirected to an address that is not https" }
            } catch {
                throw "the release could not be downloaded from $url ($($_.Exception.Message))"
            }
            if ($expected -and ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant() -ne $expected)) {
                throw "the downloaded archive does not match the signed release manifest"
            }
        } elseif (-not (Test-Path -LiteralPath $archive -PathType Leaf)) {
            throw "EREZAGENT_DEPLOY_ARCHIVE names a file that does not exist: $archive"
        }
        if ((Get-Item -LiteralPath $archive).Length -gt 200MB) { throw "the archive is larger than expected" }
        $extract = Join-Path $work "release"
        try {
            Expand-Archive -LiteralPath $archive -DestinationPath $extract -Force
        } catch {
            throw "the downloaded file is not a readable zip ($($_.Exception.Message))"
        }
        $versionFile = Get-ChildItem -Path $extract -Recurse -Filter VERSION -File |
            Where-Object { $_.Directory.Name -eq "installer" } | Select-Object -First 1
        if (-not $versionFile) { throw "the download is not a release of $($script:BrandName) (installer\VERSION is missing)" }
        $found = (Get-Content -LiteralPath $versionFile.FullName -Raw).Trim()
        if ($found -ne $TargetVersion) { throw "the download is v$found, not v$TargetVersion" }
        $source = $versionFile.Directory.Parent.FullName
        if (-not (Test-Path (Join-Path $source "installer\upgrade.ps1"))) { throw "the download has no installer\upgrade.ps1" }

        # Keep what is replaced, then replace it. Only release files are touched.
        $writing = $true
        $stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddHHmmss")
        $backup = Join-Path $InstallRoot "installer.backup-$stamp"
        New-Item -ItemType Directory -Path $backup | Out-Null
        foreach ($name in @("installer", "lib", "docker-compose.yml", "install.sh", "install.ps1")) {
            $existing = Join-Path $InstallRoot $name
            if (Test-Path -LiteralPath $existing) { Copy-Item -LiteralPath $existing -Destination (Join-Path $backup $name) -Recurse -Force }
        }
        # The upgrade that follows keeps docker-compose.yml and the installer files as they were (line 1: this folder,
        # line 2: the version this refresh is for), so a rollback of that upgrade can put them back.
        try {
            [System.IO.File]::WriteAllText($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath((Join-Path $InstallRoot ".upgrade_installer_backup")), "$backup`n$TargetVersion`n", (New-Object System.Text.UTF8Encoding($false)))
        } catch {
            Write-Warn "The record of $backup could not be written; a rollback will not put the installer files back by itself."
        }
        try {
            foreach ($name in @("installer", "lib")) {
                $from = Join-Path $source $name
                if (Test-Path -LiteralPath $from) {
                    New-Item -ItemType Directory -Path (Join-Path $InstallRoot $name) -Force | Out-Null
                    Copy-ReleaseTree -Source $from -Destination (Join-Path $InstallRoot $name) -StagingRoot $InstallRoot
                }
            }
            foreach ($name in @("docker-compose.yml", "install.sh", "install.ps1")) {
                $from = Join-Path $source $name
                if (Test-Path -LiteralPath $from) { Copy-Item -LiteralPath $from -Destination (Join-Path $InstallRoot $name) -Force }
            }
        } catch {
            $writeError = $_.Exception.Message
            Restore-InstallerFromBackup -Backup $backup -InstallRoot $InstallRoot
            throw "$writeError (the original files were put back)"
        }
        Write-Ok "Installer files refreshed to v$TargetVersion. The files they replaced are kept in $backup (customize compose settings in docker-compose.override.yml, which is never replaced)."
        return "updated"
    } catch {
        $what = if ($writing) { "the installer files could not be replaced (the originals are kept in installer.backup-*)" } else { "the release could not be fetched" }
        throw "This installer folder is v$ScriptVersion and v$TargetVersion could not be installed: ${what}: $($_.Exception.Message). You can download erezagent-deploy-$TargetVersion.zip from $($script:ReleaseDownloadBase)/$TargetVersion/ yourself and run the upgrade again with EREZAGENT_DEPLOY_ARCHIVE set to its path (keep .env and docker-compose.override.yml as they are). To continue with this older script anyway, add -SkipSelfUpdate."
    } finally {
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
    }
}
