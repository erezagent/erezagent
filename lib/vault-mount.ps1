# Keep the vault volume's mount path in docker-compose.yml in step with the release that is about
# to run.
#
# Releases from 4.98.0 mount the volume `vaultdata` at /vault. Earlier releases mount it at the path
# their old name implied and cannot find their data at /vault. The volume itself is never touched,
# only the mount path in the compose file, so an upgrade or a rollback finds every file where its
# release looks.
#
#   Set-VaultMountForRelease -ComposeFile docker-compose.yml -Release 4.98.0
#
# A release that is not a plain x.y.z (for example "latest") is treated as new. Also warns about an
# override file or an .env path that names the old mount, because those are the customer's own
# files and are never rewritten.
#
# Requires Write-Info / Write-Warn from the calling script.

$script:VaultMountRelease = [version]"4.98.0"
$script:VaultMountNew = "vaultdata:/vault"
$script:VaultMountOld = "vaultdata:/obsidian-vault"

function Test-VaultMountWantsOld {
    param([string]$Release)
    if ($Release -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$') { return $false }
    return ([version]$Release) -lt $script:VaultMountRelease
}

function Set-VaultMountForRelease {
    param([string]$ComposeFile = "docker-compose.yml", [string]$Release = "")

    if (-not (Test-Path $ComposeFile)) { return }
    $wantsOld = Test-VaultMountWantsOld -Release $Release
    if ($wantsOld) { $from = $script:VaultMountNew; $to = $script:VaultMountOld }
    else { $from = $script:VaultMountOld; $to = $script:VaultMountNew }

    $raw = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $ComposeFile).ProviderPath)
    if ($raw.Contains($from)) {
        $raw = $raw.Replace($from, $to)
        [System.IO.File]::WriteAllText((Resolve-Path -LiteralPath $ComposeFile).ProviderPath, $raw, (New-Object System.Text.UTF8Encoding($false)))
        Write-Info "Set the vault mount in $ComposeFile for v${Release}: $to"
    }

    if (-not $wantsOld) {
        if ((Test-Path "docker-compose.override.yml") -and ((Get-Content "docker-compose.override.yml" -Raw) -match ':/obsidian-vault')) {
            Write-Warn "docker-compose.override.yml still mounts a folder at the old vault path; change it to /vault, or the application will not see those files."
        }
        if (Test-Path ".env") {
            $line = Get-Content ".env" | Where-Object { $_ -match '^OBSIDIAN_VAULT_PATH=' } | Select-Object -First 1
            if ($line -and $line.Trim() -ne "OBSIDIAN_VAULT_PATH=/obsidian-vault") {
                Write-Warn ".env sets a custom vault path that this release ignores; the vault is mounted at /vault."
            }
        }
    }
}
