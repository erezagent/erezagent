# data-volume-ownership.ps1 -- one-time, idempotent ownership repair for the
# application data volumes.
#
# The api and worker containers run as the unprivileged `appuser`. A named
# volume created before the images shipped these directories (or filled by a
# root-owned vault import) is owned by root, so the app cannot write uploaded
# documents or vault notes into it. This chowns each such volume to appuser
# from a one-off root container of the api image.
#
# Only touches a directory that still has a file not owned by appuser, so
# repeated runs are a no-op. Skips cleanly when the compose file has no api
# service or no data volumes. Never blocks install/upgrade: any failure is
# only ever a warning.
#
# Requires Write-Info / Write-Warn from the calling script.
# Usage: Repair-DataVolumeOwnership -ComposeFile docker-compose.yml

$script:DataVolumeFixScript = 'for d in /vault /repos /creative-assets /generated-documents /persona-assets /app/license; do [ -d "$d" ] || continue; if [ -n "$(find "$d" ! -user appuser -print -quit 2>/dev/null)" ]; then chown -R appuser:appgroup "$d" && echo "fixed:$d"; fi; done; if [ -d /backups-external ]; then o="$(stat -c %U /backups-external 2>/dev/null)"; if [ "$o" != appuser ]; then if [ "$o" = root ] && [ -z "$(find /backups-external -mindepth 1 -print -quit 2>/dev/null)" ]; then chown appuser:appgroup /backups-external 2>/dev/null && echo "fixed:/backups-external"; elif [ -z "$(find /backups-external -maxdepth 0 -perm -o+w 2>/dev/null)" ]; then echo "warn:/backups-external:$(id -u appuser):$(id -g appuser)"; fi; fi; fi; b="${BACKUP_LOCAL_PATH:-/backups}"; if [ -d "$b" ]; then o="$(stat -c %U "$b" 2>/dev/null)"; if [ "$o" != appuser ] && [ -z "$(find "$b" -maxdepth 0 -perm -o+w 2>/dev/null)" ]; then if [ "${EREZAGENT_BACKUP_FOLDER_OWN:-0}" = 1 ] || { [ "$o" = root ] && [ -z "$(find "$b" -mindepth 1 -print -quit 2>/dev/null)" ]; }; then if chown appuser:appgroup "$b" 2>/dev/null; then echo "fixed:$b"; else echo "warn:/backups:$(id -u appuser):$(id -g appuser)"; fi; else echo "warn:/backups:$(id -u appuser):$(id -g appuser)"; fi; fi; fi'

# Tells the owner that the application may not be able to write to the folder they chose for recovery points, with
# the exact command. The installer never changes the owner of a folder that is not its own: on Windows the folder
# is normally shared with Docker Desktop and needs no change, so this message appears for Linux hosts only in practice.
function Write-RecoveryFolderAccessWarning {
    param([string]$ComposeFile, [string]$Line)

    $parts = $Line -split ":"
    $uid = if ($parts.Count -gt 2) { $parts[2] } else { "the application user" }
    $gid = if ($parts.Count -gt 3) { $parts[3] } else { $uid }
    $key = "RECOVERY_EXTERNAL_PATH"; $path = "./backups-external"; $what = "recovery folder"
    if ($Line -like "warn:/backups:*") { $key = "BACKUP_HOST_PATH"; $path = "./backups"; $what = "backup folder" }
    $envFile = Join-Path (Split-Path -Parent (Resolve-Path $ComposeFile).ProviderPath) ".env"
    if (Test-Path $envFile) {
        $entry = Select-String -Path $envFile -Encoding UTF8 -Pattern "^$key=" | Select-Object -First 1
        if ($entry) { $value = ($entry.Line -replace "^$key=", '').Trim().Trim('"'); if ($value) { $path = $value } }
    }
    Write-Warn "The $what $path belongs to another account, so the application (user id $uid) may not be able to write recovery points there. Nothing was changed. If Backup Center > Recovery reports that the folder is not writable, run: sudo setfacl -m u:${uid}:rwx `"$path`"   (or, to hand the folder itself to the application: sudo chown ${uid}:${gid} `"$path`")"
}

function Repair-DataVolumeOwnership {
    param([string]$ComposeFile = "docker-compose.yml")

    if (-not (Test-Path $ComposeFile)) { return }
    $composeText = Get-Content $ComposeFile -Raw
    if ($composeText -notmatch '(?m)^  api:' -or $composeText -notmatch ':/vault') { return }

    $previous = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        # The backup folder is the installer's own when BACKUP_HOST_PATH is unset or the default ./backups.
        $ownBackup = 1
        $envFile = Join-Path (Split-Path -Parent (Resolve-Path $ComposeFile).ProviderPath) ".env"
        if (Test-Path $envFile) {
            $entry = Select-String -Path $envFile -Encoding UTF8 -Pattern '^BACKUP_HOST_PATH=' | Select-Object -First 1
            if ($entry) {
                $hostBackup = ($entry.Line -replace '^BACKUP_HOST_PATH=', '').Trim().Trim('"')
                if ($hostBackup -and $hostBackup -notin @('./backups', 'backups', './backups/')) { $ownBackup = 0 }
            }
        }
        $out = docker compose -f $ComposeFile run --rm --no-deps -T --user root -e "EREZAGENT_BACKUP_FOLDER_OWN=$ownBackup" --entrypoint sh api -c $script:DataVolumeFixScript 2>$null
        $exit = $LASTEXITCODE
        $ErrorActionPreference = $previous
        if ($exit -eq 0) {
            $fixed = @($out | Where-Object { $_ -like "fixed:*" })
            if ($fixed.Count -gt 0) {
                Write-Info "Updated ownership of application data volumes: $($fixed -join ' ')"
            }
            $warned = @($out | Where-Object { $_ -like "warn:/backups-external:*" -or $_ -like "warn:/backups:*" })
            foreach ($warnedLine in $warned) { Write-RecoveryFolderAccessWarning -ComposeFile $ComposeFile -Line ([string]$warnedLine) }
        } else {
            Write-Warn "Could not verify ownership of the application data volumes (non-fatal, continuing)."
        }
    } catch {
        $ErrorActionPreference = $previous
        Write-Warn "Data volume ownership check failed unexpectedly (non-fatal, continuing): $_"
    }
}
