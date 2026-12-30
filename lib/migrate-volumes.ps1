# migrate-volumes.ps1 -- one-time, idempotent copy of legacy-named data volumes to
# the names the current compose file declares (PowerShell counterpart to
# migrate-volumes.sh). Shared by upgrade.ps1 and rollback.ps1.
#
# Requires Write-Info / Write-Warn from the calling script.
#
# Usage: Copy-LegacyDataVolumes -ComposeFile docker-compose.yml

$LegacyVolumePairs = @(
    @{ RootStyle = "caddydata";       BundledStyle = "caddy_data";     Service = "caddy" }
    @{ RootStyle = "caddyconfig";     BundledStyle = "caddy_config";   Service = "caddy" }
    @{ RootStyle = "prometheus_data"; BundledStyle = "prometheusdata"; Service = "prometheus" }
    @{ RootStyle = "grafana_data";    BundledStyle = "grafanadata";    Service = "grafana" }
    @{ RootStyle = "loki_data";       BundledStyle = "lokidata";       Service = "loki" }
)

function Test-DockerVolumeExists {
    param([string]$Name)
    $ErrorActionPreference = "Continue"
    docker volume inspect $Name 2>$null | Out-Null
    $exists = ($LASTEXITCODE -eq 0)
    $ErrorActionPreference = "Stop"
    return $exists
}

function Copy-LegacyDataVolumes {
    param([string]$ComposeFile = "docker-compose.yml")
    if (-not (Test-Path $ComposeFile)) { return }
    try {
        $ErrorActionPreference = "Continue"
        $configOutput = docker compose -f $ComposeFile config 2>$null
        $configExit = $LASTEXITCODE
        $ErrorActionPreference = "Stop"
        $configText = ($configOutput -join "`n")
        if ($configExit -ne 0 -or $configText -notmatch '(?m)^name:\s*(\S+)') {
            Write-Warn "Could not resolve Docker Compose project name -- skipping legacy volume check."
            return
        }
        $project = $Matches[1]
        $composeText = Get-Content -Raw $ComposeFile
        foreach ($pair in $LegacyVolumePairs) {
            $rootStyle = $pair.RootStyle
            $bundledStyle = $pair.BundledStyle
            if ($composeText -match "(?m)^  $([regex]::Escape($rootStyle)):") {
                $newShort = $rootStyle; $oldShort = $bundledStyle
            } elseif ($composeText -match "(?m)^  $([regex]::Escape($bundledStyle)):") {
                $newShort = $bundledStyle; $oldShort = $rootStyle
            } else {
                continue
            }
            $oldFull = "${project}_${oldShort}"
            $newFull = "${project}_${newShort}"
            if (-not (Test-DockerVolumeExists $oldFull)) { continue }
            if (Test-DockerVolumeExists $newFull) {
                Write-Info "Legacy volume $oldFull present (already migrated to $newFull), safe to ignore."
                continue
            }
            # Real gap found live on a customer upgrade: this volume's owning
            # service (grafana here) is deliberately left running through the
            # upgrade (only the app tier is stopped in Step 4), so a raw
            # volume-to-volume copy of its still-open, actively-written data
            # directory -- grafana's single-file SQLite DB in particular --
            # can copy a torn, inconsistent snapshot. `docker compose up -d`
            # then recreates the container onto that corrupted new volume
            # (its declared volume name changed), crash-looping it. Stopping
            # the owning service first makes this copy safe; Step 6's own
            # later bare `docker compose up -d` brings it back up on the
            # now-correctly-migrated volume.
            $ErrorActionPreference = "Continue"
            docker compose -f $ComposeFile stop $pair.Service 2>$null | Out-Null
            $ErrorActionPreference = "Stop"

            Write-Info "Migrating legacy volume $oldFull -> $newFull..."
            $ErrorActionPreference = "Continue"
            docker run --rm -v "${oldFull}:/from:ro" -v "${newFull}:/to" alpine:3.20 sh -c "cp -a /from/. /to/" 2>$null | Out-Null
            $migrateExit = $LASTEXITCODE
            $ErrorActionPreference = "Stop"
            if ($migrateExit -eq 0) {
                Write-Info "Migrated $oldFull -> $newFull."
            } else {
                Write-Warn "Could not migrate $oldFull -> $newFull (non-fatal, continuing). Data remains safe in $oldFull."
            }
        }
    } catch {
        $ErrorActionPreference = "Stop"
        Write-Warn "Legacy volume check failed unexpectedly (non-fatal, continuing): $_"
    }
}

# -- Keep a licence pasted into the UI of the version being upgraded ----------
#
# v4.88 and earlier wrote a pasted licence to the api container's writable
# layer, which is deleted when the container is recreated; from v4.89 it lives
# on the licensedata volume. Get-PastedLicense runs BEFORE the application
# containers are removed and copies /app/license/local.json to a temp file
# (returns its path, or ""). Restore-PastedLicense runs AFTER the data volumes
# exist and BEFORE the new containers start; it writes the copy to the licence
# volume only when the volume holds no licence yet, owned by appuser.
#
# Skipped when LICENSE_FILE_PATH in .env points somewhere other than the
# default. Never overwrites a licence already on the volume. Never blocks the
# upgrade: any failure is only ever a warning.

$script:RestoreLicenseScript = 'mkdir -p /app/license; if [ -s /app/license/local.json ]; then echo present; exit 0; fi; cat /incoming/local.json > /app/license/local.json.tmp && chown appuser:appgroup /app/license/local.json.tmp && chmod 644 /app/license/local.json.tmp && mv /app/license/local.json.tmp /app/license/local.json && echo restored'

function Get-PastedLicense {
    param([string]$ComposeFile = "docker-compose.yml", [string]$EnvFile = ".env")

    if (-not (Test-Path $ComposeFile)) { return "" }
    $previous = $ErrorActionPreference
    try {
        if (Test-Path $EnvFile) {
            $line = Get-Content $EnvFile | Where-Object { $_ -match '^LICENSE_FILE_PATH=' } | Select-Object -First 1
            if ($line) {
                $configured = (($line -replace '^LICENSE_FILE_PATH=', '').Trim()).Trim('"')
                if ($configured -and $configured -ne "/app/license/local.json") { return "" }
            }
        }
        $ErrorActionPreference = "Continue"
        $cid = (docker compose -f $ComposeFile ps -a -q api 2>$null | Select-Object -First 1)
        if (-not $cid) { return "" }
        $tmp = [System.IO.Path]::GetTempFileName()
        docker cp "${cid}:/app/license/local.json" $tmp 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0 -and (Test-Path $tmp) -and ((Get-Item $tmp).Length -gt 0)) { return $tmp }
        Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    } catch {
        return ""
    } finally {
        $ErrorActionPreference = $previous
    }
    return ""
}

function Restore-PastedLicense {
    param([string]$ComposeFile = "docker-compose.yml", [string]$CapturedFile = "")

    if ([string]::IsNullOrWhiteSpace($CapturedFile) -or -not (Test-Path $CapturedFile)) { return }
    $previous = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $out = docker compose -f $ComposeFile run --rm --no-deps -T --user root -v "${CapturedFile}:/incoming/local.json:ro" --entrypoint sh api -c $script:RestoreLicenseScript 2>$null
        $exit = $LASTEXITCODE
        $ErrorActionPreference = $previous
        if ($exit -eq 0) {
            if (@($out) -contains "restored") {
                Write-Info "Kept the license that was pasted into the previous version (copied to the license volume)."
            }
        } else {
            Write-Warn "Could not carry the previously pasted license over (non-fatal). If the license screen shows expired after the upgrade, paste your license again."
        }
    } catch {
        $ErrorActionPreference = $previous
        Write-Warn "Could not carry the previously pasted license over (non-fatal): $_"
    } finally {
        Remove-Item $CapturedFile -Force -ErrorAction SilentlyContinue
    }
}
