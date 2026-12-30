#!/usr/bin/env bash
##############################################################################
# migrate-volumes.sh -- one-time, idempotent legacy-volume safety net.
#
# The 3 docker-compose.yml variants in this repo (root, installer/, and
# installer/web_installer/bundled/) have historically declared 5 observability
# volumes under two different naming conventions (e.g. "caddydata" vs
# "caddy_data"). A customer refreshing their installer directory across that
# naming-convention boundary (see upgrade.sh's own version-print banner) hits
# this for real: if a volume under the OLD name exists but the NEW
# (currently-declared) name doesn't yet, the data is copied across before
# `docker compose up -d` attaches to what would otherwise be an empty new
# volume.
#
# Guarantees:
#   - Never deletes the old volume.
#   - Never touches an already-existing new volume (no overwrite).
#   - Never blocks install/upgrade -- any failure here is only ever a warning.
#   - Stops the volume's owning service before copying it (real gap found
#     live: that service is otherwise left running through the whole
#     upgrade, and a raw copy of its actively-written data -- grafana's
#     single-file SQLite DB in particular -- can capture a torn, corrupt
#     snapshot that crash-loops once recreated onto it).
#
# Requires: the sourcing script has already defined info() and warn().
# Usage: migrate_legacy_volumes <path-to-docker-compose.yml>
##############################################################################

# "<root/installer-style short name> <bundled-style short name> <owning compose service>"
_MIGRATE_VOLUME_PAIRS=(
  "caddydata caddy_data caddy"
  "caddyconfig caddy_config caddy"
  "prometheus_data prometheusdata prometheus"
  "grafana_data grafanadata grafana"
  "loki_data lokidata loki"
)

_migrate_resolve_project_name() {
  local compose_file="$1" dir base name=""
  dir=$(dirname "$compose_file")
  base=$(basename "$compose_file")
  name=$(cd "$dir" 2>/dev/null && docker compose -f "$base" config 2>/dev/null | grep '^name:' | awk '{print $2}') || true
  printf '%s' "$name"
}

_migrate_volume_exists() {
  docker volume inspect "$1" >/dev/null 2>&1
}

migrate_legacy_volumes() {
  local compose_file="${1:-docker-compose.yml}"

  if [ ! -f "$compose_file" ]; then
    return 0
  fi

  local project
  project=$(_migrate_resolve_project_name "$compose_file")
  if [ -z "$project" ]; then
    warn "Could not resolve Docker Compose project name -- skipping legacy volume check."
    return 0
  fi

  local compose_text
  compose_text=$(cat "$compose_file" 2>/dev/null) || {
    warn "Could not read ${compose_file} -- skipping legacy volume check."
    return 0
  }

  local pair short_a short_b service new_short old_short old_full new_full
  for pair in "${_MIGRATE_VOLUME_PAIRS[@]}"; do
    short_a=$(printf '%s' "$pair" | awk '{print $1}')
    short_b=$(printf '%s' "$pair" | awk '{print $2}')
    service=$(printf '%s' "$pair" | awk '{print $3}')

    if printf '%s\n' "$compose_text" | grep -q "^  ${short_a}:"; then
      new_short="$short_a"
      old_short="$short_b"
    elif printf '%s\n' "$compose_text" | grep -q "^  ${short_b}:"; then
      new_short="$short_b"
      old_short="$short_a"
    else
      continue
    fi

    old_full="${project}_${old_short}"
    new_full="${project}_${new_short}"

    if ! _migrate_volume_exists "$old_full"; then
      continue
    fi

    if _migrate_volume_exists "$new_full"; then
      info "Legacy volume ${old_full} present (already migrated to ${new_full}), safe to ignore."
      continue
    fi

    # Real gap found live on a customer upgrade: this volume's owning
    # service (grafana here) is deliberately left running through an
    # upgrade/rollback (only the app tier is stopped), so a raw `cp -a`
    # of its still-open, actively-written data directory (grafana's
    # single-file SQLite DB in particular) can copy a torn, inconsistent
    # snapshot. `docker compose up -d` then recreates the container onto
    # that corrupted new volume (its declared volume name changed),
    # crash-looping it. Stopping the owning service first, here, makes
    # this copy safe; the caller's own subsequent `docker compose up -d`
    # brings it back up on the now-correctly-migrated volume.
    docker compose -f "$compose_file" stop "$service" >/dev/null 2>&1 || true

    info "Migrating legacy volume ${old_full} -> ${new_full}..."
    if docker run --rm \
        -v "${old_full}:/from:ro" \
        -v "${new_full}:/to" \
        alpine:3.20 sh -c "cp -a /from/. /to/" >/dev/null 2>&1; then
      info "Migrated ${old_full} -> ${new_full}."
    else
      warn "Could not migrate ${old_full} -> ${new_full} (non-fatal, continuing). Data remains safe in ${old_full}."
    fi
  done

  return 0
}

##############################################################################
# fix_data_volume_ownership -- one-time, idempotent ownership repair for the
# application data volumes.
#
# The api and worker containers run as the unprivileged `appuser`. A named
# volume created before the images shipped these directories (or filled by a
# root-owned vault import) is owned by root, so the app cannot write
# uploaded documents or vault notes into it. This chowns each such volume to
# appuser from a one-off root container of the api image.
#
# Guarantees:
#   - Only touches a directory that still has a file not owned by appuser, so
#     repeated runs are a no-op.
#   - Skips cleanly when the compose file has no api service or no data volumes.
#   - Never blocks install/upgrade -- any failure is only ever a warning.
#
# Requires: the sourcing script has already defined info() and warn().
# Usage: fix_data_volume_ownership <path-to-docker-compose.yml>
##############################################################################

_DATA_VOLUME_FIX_SCRIPT='for d in /vault /repos /creative-assets /generated-documents /persona-assets /app/license; do
  [ -d "$d" ] || continue
  if [ -n "$(find "$d" ! -user appuser -print -quit 2>/dev/null)" ]; then
    chown -R appuser:appgroup "$d" && echo "fixed:$d"
  fi
done
# The external recovery folder (docs/100 7.2). Docker creates it as root, empty, when the host path is missing:
# only that folder (never what is inside it, which may be a mounted share) goes to the application user, and
# never recursively. A folder that is not empty and root-owned, or that belongs to the person who chose it (a
# synced folder, a USB drive), is not touched: when the application could not write there, a "warn:" line asks
# the caller to tell the owner the exact command.
if [ -d /backups-external ]; then
  o="$(stat -c %U /backups-external 2>/dev/null)"
  if [ "$o" != appuser ]; then
    if [ "$o" = root ] && [ -z "$(find /backups-external -mindepth 1 -print -quit 2>/dev/null)" ]; then
      chown appuser:appgroup /backups-external 2>/dev/null && echo "fixed:/backups-external"
    elif [ -z "$(find /backups-external -maxdepth 0 -perm -o+w 2>/dev/null)" ]; then
      echo "warn:/backups-external:$(id -u appuser):$(id -g appuser)"
    fi
  fi
fi
# The backup folder (BACKUP_HOST_PATH on the host, BACKUP_LOCAL_PATH in the container, /backups by default): recovery
# points are assembled in it and the local backups are written to it by the application user, so on a Linux host the
# folder itself (never what is inside it, never recursively) must belong to that user. Docker Desktop on Windows and
# macOS shows the folder to the container as writable, so there this changes nothing visible. A folder that is already
# owned by the application or open for writing is left alone. The folder is handed over only when the installer made
# it (the default ./backups, EREZAGENT_BACKUP_FOLDER_OWN=1) or when it is root-owned and empty; a folder the owner
# chose that belongs to someone else is never taken: a "warn:" line gives the caller the exact command instead, and
# the same line is given when the owner cannot be changed (a share that maps root away).
b="${BACKUP_LOCAL_PATH:-/backups}"
if [ -d "$b" ]; then
  o="$(stat -c %U "$b" 2>/dev/null)"
  if [ "$o" != appuser ] && [ -z "$(find "$b" -maxdepth 0 -perm -o+w 2>/dev/null)" ]; then
    if [ "${EREZAGENT_BACKUP_FOLDER_OWN:-0}" = 1 ] || { [ "$o" = root ] && [ -z "$(find "$b" -mindepth 1 -print -quit 2>/dev/null)" ]; }; then
      if chown appuser:appgroup "$b" 2>/dev/null; then
        echo "fixed:$b"
      else
        echo "warn:/backups:$(id -u appuser):$(id -g appuser)"
      fi
    else
      echo "warn:/backups:$(id -u appuser):$(id -g appuser)"
    fi
  fi
fi'

# recovery_folder_access_warning <env file> <warn line>: tells the owner, once per run, that the application may
# not be able to write to the folder they chose for recovery points, with the exact command. The installer never
# changes the owner of a folder that is not its own.
recovery_folder_access_warning() {
  local env_file="$1" line="$2" path uid gid key="RECOVERY_EXTERNAL_PATH" fallback="./backups-external" what="recovery folder"
  case "$line" in
    warn:/backups:*) key="BACKUP_HOST_PATH"; fallback="./backups"; what="backup folder" ;;
  esac
  uid="$(printf '%s' "$line" | cut -d: -f3)"
  gid="$(printf '%s' "$line" | cut -d: -f4)"
  path="$(grep -E "^${key}=" "$env_file" 2>/dev/null | head -n 1 | cut -d= -f2- | tr -d '\r"')"
  [ -n "$path" ] || path="$fallback"
  warn "The ${what} ${path} belongs to another account, so the application (user id ${uid}) may not be able to write recovery points there. Nothing was changed. If Backup Center > Recovery reports that the folder is not writable, run: sudo setfacl -m u:${uid}:rwx \"${path}\"   (or, to hand the folder itself to the application: sudo chown ${uid}:${gid} \"${path}\")"
}

fix_data_volume_ownership() {
  local compose_file="${1:-docker-compose.yml}"

  if [ ! -f "$compose_file" ]; then
    return 0
  fi
  if ! grep -q '^  api:' "$compose_file" || ! grep -q ':/vault' "$compose_file"; then
    return 0
  fi

  # The backup folder is the installer's own when BACKUP_HOST_PATH is unset or the default ./backups.
  local own_backup=0 host_backup
  host_backup="$(grep -E '^BACKUP_HOST_PATH=' "$(dirname "$compose_file")/.env" 2>/dev/null | head -n 1 | cut -d= -f2- | tr -d '\r"')"
  case "$host_backup" in "" | "./backups" | "backups" | "./backups/") own_backup=1 ;; esac
  # A folder the installer itself created in this run for the owner's chosen path (install.sh exports this).
  [ "${EREZAGENT_BACKUP_FOLDER_CREATED:-0}" = "1" ] && own_backup=1

  local out
  if out=$(docker compose -f "$compose_file" run --rm --no-deps -T --user root \
        -e "EREZAGENT_BACKUP_FOLDER_OWN=${own_backup}" \
        --entrypoint sh api -c "$_DATA_VOLUME_FIX_SCRIPT" 2>/dev/null); then
    local fixed warned
    fixed="$(printf '%s\n' "$out" | grep '^fixed:' | tr '\n' ' ' || true)"
    warned="$(printf '%s\n' "$out" | grep -E '^warn:/backups(-external)?:' || true)"
    if [ -n "$fixed" ]; then
      info "Updated ownership of application data volumes: ${fixed}"
    fi
    if [ -n "$warned" ]; then
      while IFS= read -r warned_line; do
        recovery_folder_access_warning "$(dirname "$compose_file")/.env" "$warned_line"
      done <<< "$warned"
    fi
  else
    warn "Could not verify ownership of the application data volumes (non-fatal, continuing)."
  fi
  return 0
}

##############################################################################
# capture_pasted_license / restore_pasted_license -- keep a licence that was
# pasted into the UI of the version being upgraded (v4.88 and earlier wrote it
# to the api container's writable layer, which is deleted when the container is
# recreated; from v4.89 it lives on the licensedata volume).
#
#   capture_pasted_license  runs BEFORE the application containers are removed
#     and prints the path of a temp copy of /app/license/local.json, or nothing.
#   restore_pasted_license  runs AFTER the data volumes exist and BEFORE the new
#     containers start; it writes the copy into the licence volume only when the
#     volume holds no licence yet, owned by appuser.
#
# Guarantees:
#   - Skipped when LICENSE_FILE_PATH in .env points somewhere other than the
#     default (the operator's own file is not touched).
#   - Never overwrites a licence already on the volume.
#   - Never blocks the upgrade -- any failure is only ever a warning.
#
# Requires: the sourcing script has already defined info() and warn().
##############################################################################

_RESTORE_LICENSE_SCRIPT='mkdir -p /app/license
if [ -s /app/license/local.json ]; then echo present; exit 0; fi
cat > /app/license/local.json.tmp && chown appuser:appgroup /app/license/local.json.tmp && chmod 644 /app/license/local.json.tmp && mv /app/license/local.json.tmp /app/license/local.json && echo restored'

capture_pasted_license() {
  local compose_file="${1:-docker-compose.yml}" env_file="${2:-.env}" configured cid tmp
  [ -f "$compose_file" ] || return 0
  configured="$(grep -E '^LICENSE_FILE_PATH=' "$env_file" 2>/dev/null | head -n 1 | cut -d= -f2- | tr -d '\r"' || true)"
  if [ -n "$configured" ] && [ "$configured" != "/app/license/local.json" ]; then
    return 0
  fi
  cid="$(docker compose -f "$compose_file" ps -a -q api 2>/dev/null | head -n 1 || true)"
  [ -n "$cid" ] || return 0
  tmp="$(mktemp 2>/dev/null)" || return 0
  if docker cp "${cid}:/app/license/local.json" "$tmp" >/dev/null 2>&1 && [ -s "$tmp" ]; then
    printf '%s' "$tmp"
  else
    rm -f "$tmp"
  fi
  return 0
}

restore_pasted_license() {
  local compose_file="${1:-docker-compose.yml}" captured="${2:-}" out
  [ -n "$captured" ] && [ -s "$captured" ] || return 0
  if out="$(docker compose -f "$compose_file" run --rm --no-deps -T --user root \
        --entrypoint sh api -c "$_RESTORE_LICENSE_SCRIPT" < "$captured" 2>/dev/null)"; then
    case "$out" in
      *restored*) info "Kept the license that was pasted into the previous version (copied to the license volume)." ;;
    esac
  else
    warn "Could not carry the previously pasted license over (non-fatal). If the license screen shows expired after the upgrade, paste your license again."
  fi
  rm -f "$captured"
  return 0
}
