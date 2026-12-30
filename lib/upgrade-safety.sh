#!/usr/bin/env bash
##############################################################################
# upgrade-safety.sh -- the checks and the safety copies around an upgrade or a rollback.
# Sourced by upgrade.sh and rollback.sh; the PowerShell twin is upgrade-safety.ps1.
#
#   upgrade_min_from_check       the oldest version this release can be installed over (the release's own
#                                images-manifest.json, read from the installer folder that was just refreshed)
#   irreversible_migrations_between
#                                the one-way database changes between two revisions
#                                (installer/irreversible-migrations.json, written by
#                                tools/gen_irreversible_migrations.py)
#   safety_copy_hint             the working way back to the data as it was before an upgrade, in plain words
#   upgrade_backup_refusal_allows_dump / take_upgrade_dump / upgrade_dump_restore_hint
#                                the database copy an upgrade writes itself when the Backup Center does not accept
#                                the installer's backup request (pattern of rollback.sh's pre-rollback dump)
#   save_pre_upgrade_files / restore_pre_upgrade_files
#                                docker-compose.yml, ./infrastructure and the installer folder as they were
#                                before an upgrade replaced them, and putting them back on a rollback
#   heal_obsolete_compose_override
#                                removes the backup-volume override an earlier Windows installer wrote
#
# Requires: info(), warn() from the sourcing script; semver_cmp from self-update.sh (min-from check only);
# _replace_tree from self-update.sh (restore of the installer folder only); rollback_env_value and
# pre_rollback_dump from alembic-rollback.sh (the upgrade's own database copy only).
##############################################################################

# manifest_field <file> <key>: the first string value of "key" in a JSON file, without CR; nothing when absent.
manifest_field() {
    [ -f "$1" ] || return 0
    tr -d '\r' < "$1" | sed -nE 's/.*"'"$2"'"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' | head -n 1
}

UPGRADE_MIN_FROM_STATE=""
UPGRADE_MIN_FROM_MESSAGE=""

# upgrade_min_from_check <manifest-file> <new-version> <running-version>
# Sets UPGRADE_MIN_FROM_STATE to ok, refused or unchecked and UPGRADE_MIN_FROM_MESSAGE to the sentence that says
# why. "unchecked" is never read as "compatible": the caller says so. The answer of the running application is
# the old release's; this is the new release's own rule.
upgrade_min_from_check() {
    local manifest="${1:-}" new="${2:-}" running="${3:-}" manifest_version min_from
    UPGRADE_MIN_FROM_STATE="unchecked"
    UPGRADE_MIN_FROM_MESSAGE=""
    if [ ! -f "$manifest" ]; then
        UPGRADE_MIN_FROM_MESSAGE="this installer folder carries no release manifest, so the oldest version that v${new} can be installed over is not known here"
        return 0
    fi
    manifest_version="$(manifest_field "$manifest" version)"
    if [ "$manifest_version" != "$new" ]; then
        UPGRADE_MIN_FROM_MESSAGE="the release manifest in this installer folder is for v${manifest_version:-unknown}, not v${new}, so the oldest version that v${new} can be installed over is not known here"
        return 0
    fi
    min_from="$(manifest_field "$manifest" min_upgrade_from)"
    if ! [[ "$min_from" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        UPGRADE_MIN_FROM_MESSAGE="the release manifest of v${new} names no oldest version to upgrade from"
        return 0
    fi
    if ! [[ "$running" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        UPGRADE_MIN_FROM_MESSAGE="the version running now (${running:-unknown}) could not be read, so it could not be compared with v${min_from}, the oldest version that v${new} can be installed over"
        return 0
    fi
    if [ "$(semver_cmp "$running" "$min_from")" -lt 0 ]; then
        UPGRADE_MIN_FROM_STATE="refused"
        UPGRADE_MIN_FROM_MESSAGE="v${new} can be installed over v${min_from} or newer, and this installation runs v${running}. Upgrade to v${min_from} (or a later version) first, then to v${new}"
        return 0
    fi
    UPGRADE_MIN_FROM_STATE="ok"
    UPGRADE_MIN_FROM_MESSAGE="v${running} is new enough for v${new} (the oldest version it can be installed over is v${min_from})"
    return 0
}

# _um_json_list <file> <key>: the strings of one array of the migrations file, one per line.
_um_json_list() {
    tr -d '\r\n' < "$1" | sed -nE 's/.*"'"$2"'"[[:space:]]*:[[:space:]]*\[([^]]*)\].*/\1/p' | tr -d ' "' | tr ',' '\n'
}

# irreversible_migrations_between <migrations-file> <low-revision> <high-revision>
# Prints the one-way migrations that come after <low> up to and including <high> (one revision per line, nothing
# when there is none). Returns 3, printing nothing, when that cannot be told: the file is missing, or a revision is
# not in it (a database newer than this installer folder knows).
irreversible_migrations_between() {
    local file="${1:-}" low="${2:-}" high="${3:-}" revs irr out rc=0
    [ -f "$file" ] && [ -n "$low" ] && [ -n "$high" ] || return 3
    revs="$(_um_json_list "$file" revisions)"
    [ -n "$revs" ] || return 3
    irr="$(_um_json_list "$file" irreversible | tr '\n' ',')"
    out="$(printf '%s\n' "$revs" | awk -v lo="$low" -v hi="$high" -v irr=",${irr}," '
        { n++; r[n] = $0; if ($0 == lo) li = n; if ($0 == hi) hi_i = n }
        END {
            if (!li || !hi_i) exit 3
            for (i = li + 1; i <= hi_i; i++) if (index(irr, "," r[i] ",")) print r[i]
        }')" || rc=$?
    [ "$rc" -eq 0 ] || return 3
    [ -z "$out" ] || printf '%s\n' "$out"
    return 0
}

# oneway_list <revisions, one per line>: "migration 190, migration 639" for a message.
oneway_list() {
    printf '%s\n' "$1" | grep -v '^$' | sed 's/^/migration /' | paste -sd, - | sed 's/,/, /g'
}

# oneway_upgrade_notice <revisions> <safety copy present 0|1>: said before the point of no return.
oneway_upgrade_notice() {
    local revs="$1" has_copy="${2:-0}" count
    count="$(printf '%s\n' "$revs" | grep -vc '^$' || true)"
    warn "This upgrade contains ${count} one-way database change(s) ($(oneway_list "$revs")). They rewrite data for good, so a rollback to the previous version cannot bring that data back."
    if [ "$has_copy" = "1" ]; then
        info "The safety copy taken in Step 2 is the way back: restoring it returns the data as it was before the upgrade."
    else
        warn "No safety copy was taken for this upgrade, so these changes cannot be undone at all. Stop now if you want one first (run the upgrade again without --skip-backup)."
    fi
}

# safety_copy_hint <version>: the working way back to the data as it was before the upgrade, in plain words. A
# recovery point is restored with install.sh --recover, which does not need the application to be running; a
# Backup Center backup is restored through the application (rollback.sh with its job id), so it needs it running.
safety_copy_hint() {
    local rp backup dump
    rp="$(head -n 1 .upgrade_recovery_point_id 2>/dev/null | tr -d '[:space:]')"
    [ -n "$rp" ] || rp="$(head -n 1 .last_upgrade_recovery_point_id 2>/dev/null | tr -d '[:space:]')"
    [ -n "$rp" ] || rp="${MARKER_RP:-}"
    backup="$(head -n 1 .upgrade_backup_id 2>/dev/null | tr -d '[:space:]')"
    [ -n "$backup" ] || backup="$(head -n 1 .last_upgrade_backup_id 2>/dev/null | tr -d '[:space:]')"
    dump="$(head -n 1 "$UPGRADE_DUMP_NOTE" 2>/dev/null | tr -d '\r')"
    [ -n "$dump" ] || dump="$(head -n 1 "$LAST_UPGRADE_DUMP_NOTE" 2>/dev/null | tr -d '\r')"
    if [ -n "$rp" ]; then
        printf 'restore the recovery point %s. First make sure it is stored outside this installation (another disk or your bucket), then stop and remove this installation (in its folder: docker compose down -v), unpack the release into a new empty folder with no .env and run there: bash install.sh --recover. It needs only the recovery point location and your recovery key, not the running application; recovery refuses to run while this installation and its data still exist.' "$rp"
        [ -z "$backup" ] || printf ' The backup %s can be restored with: bash installer/rollback.sh %s %s, but only while the application answers.' "$backup" "$1" "$backup"
    elif [ -n "$backup" ]; then
        printf 'restore the pre-upgrade backup %s with: bash installer/rollback.sh %s %s (this needs the application to answer; if it does not, restore it from the Backup Center once it does).' "$backup" "$1" "$backup"
    elif [ -n "$dump" ]; then
        printf 'restore the database copy taken before the upgrade. %s' "$(upgrade_dump_restore_hint "$dump")"
    else
        printf 'no safety copy was recorded for this upgrade; use the most recent recovery point or backup in the Backup Center.'
    fi
}

# -- the database copy an upgrade takes itself ----------------------------------------------------------------------
#
# The Backup Center does not accept the installer's key on an installation with more than one workspace, and an
# older version may not have the backup route at all. The upgrade then writes a plain database dump into the backup
# folder itself, the way rollback.sh does before a rollback, and records its path. A dump that cannot be written
# (a full disk, a database that does not answer) still stops the upgrade before anything is changed.

UPGRADE_DUMP_NOTE=".upgrade_dump_file"
LAST_UPGRADE_DUMP_NOTE=".last_upgrade_dump_file"
UPGRADE_DUMP_FILE=""
UPGRADE_DUMP_DIR=""
UPGRADE_DUMP_PROBLEM=""

# upgrade_backup_refusal_allows_dump <curl exit code> <HTTP status>
# 0 when the installer's backup request was refused in a way a database copy replaces: the key is not accepted
# (401, 403), the running version has no such route (404, 405), or nothing answered (curl exit 7). A server error,
# a timeout or a backup job that failed is a real failure and returns 1.
upgrade_backup_refusal_allows_dump() {
    local rc="${1:-0}" code="${2:-}"
    [ "$rc" = "7" ] && return 0
    [ "$rc" = "0" ] || return 1
    case "$code" in
        401|403|404|405) return 0 ;;
    esac
    return 1
}

# _upgrade_dump_windows_path <path>: inside WSL, the Windows form of a path on a Windows drive (/mnt/d/x -> D:\x).
_upgrade_dump_windows_path() {
    local path="$1" drive rest
    [ -n "${WSL_DISTRO_NAME:-}" ] || return 1
    [[ "$path" =~ ^/mnt/([a-zA-Z])(/.*)?$ ]] || return 1
    drive="${BASH_REMATCH[1]}"
    rest="${BASH_REMATCH[2]:-/}"
    printf '%s:%s\n' "$(printf '%s' "$drive" | tr '[:lower:]' '[:upper:]')" "$(printf '%s' "$rest" | tr '/' '\\')"
}

# upgrade_dump_restore_hint <file>: the exact steps that put a database copy back, run in the installation folder.
upgrade_dump_restore_hint() {
    local file="$1" user name where
    user="$(rollback_env_value .env POSTGRES_USER erezagent)"
    name="$(rollback_env_value .env POSTGRES_DB erezagent)"
    where="in ${PWD}"
    [ -z "${WSL_DISTRO_NAME:-}" ] || where="in ${PWD} inside the ${WSL_DISTRO_NAME} distribution (open it with: wsl -d ${WSL_DISTRO_NAME})"
    printf 'To restore it into a clean database (the database is created again, so nothing a later version added stays), %s, run in order: %s.' \
        "$where" "$(database_copy_restore_text "$file" "$user" "$name")"
}

# upgrade_dump_size <file>: the size of a file for a message ("12.3 MB").
upgrade_dump_size() {
    local bytes
    bytes="$(wc -c < "$1" 2>/dev/null | tr -d '[:space:]')" || bytes=""
    [[ "$bytes" =~ ^[0-9]+$ ]] || bytes=0
    LC_ALL=C awk -v b="$bytes" 'BEGIN { printf "%.1f MB", b / 1048576 }'
}

# take_upgrade_dump <from-version> <to-version>
# Writes the database copy into the backup folder (BACKUP_HOST_PATH of .env, or ./backups) and records its path in
# .upgrade_dump_file. Returns 0 with UPGRADE_DUMP_FILE set, or 1 with UPGRADE_DUMP_PROBLEM saying why, leaving no
# partial file.
take_upgrade_dump() {
    local from="${1:-unknown}" to="${2:-unknown}" dir user name free
    UPGRADE_DUMP_FILE=""
    UPGRADE_DUMP_PROBLEM=""
    dir="$(rollback_env_value .env BACKUP_HOST_PATH ./backups)"
    case "$dir" in
        /*) ;;
        *) dir="${PWD}/${dir#./}" ;;
    esac
    UPGRADE_DUMP_DIR="${dir%/}"
    user="$(rollback_env_value .env POSTGRES_USER erezagent)"
    name="$(rollback_env_value .env POSTGRES_DB erezagent)"
    local file="${UPGRADE_DUMP_DIR}/pre-upgrade-v${from}-to-v${to}-$(date -u +%Y%m%dT%H%M%SZ).dump"
    if pre_rollback_dump "$file" "$user" "$name"; then
        UPGRADE_DUMP_FILE="$file"
        ( umask 077; printf '%s\n' "$file" > "$UPGRADE_DUMP_NOTE" ) 2>/dev/null || true
        return 0
    fi
    free="$(df -Pk "$UPGRADE_DUMP_DIR" 2>/dev/null | awk 'NR == 2 && $4 ~ /^[0-9]+$/ { print int($4 / 1024) }')" || free=""
    if [ -n "$free" ] && [ "$free" -lt 1024 ]; then
        UPGRADE_DUMP_PROBLEM="the backup folder ${UPGRADE_DUMP_DIR} has only ${free} MB free. Free some space there (or set BACKUP_HOST_PATH in .env to a folder with more room), then run the upgrade again"
    else
        UPGRADE_DUMP_PROBLEM="the database copy could not be written to ${UPGRADE_DUMP_DIR}. Check that the database is running (docker compose ps db) and that the folder exists, can be written and has free space (df -h ${UPGRADE_DUMP_DIR}), then run the upgrade again"
    fi
    return 1
}

# -- the files an upgrade replaces ---------------------------------------------------------------------------------

PRE_UPGRADE_FILES_DIR="${PRE_UPGRADE_FILES_DIR:-install-state/pre-upgrade-files}"
INSTALLER_BACKUP_NOTE=".upgrade_installer_backup"
LAST_INSTALLER_BACKUP_NOTE=".last_upgrade_installer_backup"

# save_pre_upgrade_files <from-version> <to-version>
# Copies docker-compose.yml and ./infrastructure as they are right before the services are stopped. When the
# installer folder was refreshed by this upgrade, docker-compose.yml was already replaced then: the original is in the
# installer.backup-<timestamp> folder the refresh recorded in .upgrade_installer_backup (line 1: the folder, line 2:
# the version that refresh was for; a note left by a different upgrade is ignored). The folder is readable by
# the person who runs the installer only (an operator's own infrastructure files can hold a secret). Not fatal.
save_pre_upgrade_files() {
    local from="${1:-}" to="${2:-}" dir="$PRE_UPGRADE_FILES_DIR" backup="" source_compose="docker-compose.yml" compose_from="current"
    if [ -s "$INSTALLER_BACKUP_NOTE" ] && [ "$(sed -n '2p' "$INSTALLER_BACKUP_NOTE" | tr -d '\r[:space:]')" = "$to" ]; then
        backup="$(head -n 1 "$INSTALLER_BACKUP_NOTE" | tr -d '\r')"
    fi
    if [ -n "$backup" ] && [ -f "${backup}/docker-compose.yml" ]; then
        source_compose="${backup}/docker-compose.yml"
        compose_from="installer backup"
    fi
    rm -rf "$dir" 2>/dev/null || true
    if ! { mkdir -p "$dir" && chmod 700 "$dir" 2>/dev/null; true; } \
        || ! cp -p "$source_compose" "${dir}/docker-compose.yml" 2>/dev/null \
        || { [ -d infrastructure ] && ! cp -R infrastructure "${dir}/infrastructure" 2>/dev/null; }; then
        rm -rf "$dir" 2>/dev/null || true
        warn "The current docker-compose.yml and infrastructure files could not be copied to ${dir}. A rollback will then not put them back; the rest of the upgrade is not affected."
        return 0
    fi
    {
        printf 'from_version=%s\n' "$from"
        printf 'saved_at=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
        printf 'compose_from=%s\n' "$compose_from"
    } > "${dir}/manifest" 2>/dev/null || true
    info "Kept docker-compose.yml and the infrastructure files of v${from} in ${dir} (a rollback puts them back)."
    return 0
}

# _replace_file <from-file> <to-file>: replaces one file by renaming a finished copy over it.
_replace_file() {
    cp -p "$1" "${2}.restore-tmp" 2>/dev/null && mv -f "${2}.restore-tmp" "$2"
}

# restore_pre_upgrade_files <target-version>
# Puts back what save_pre_upgrade_files kept (only when it was kept for exactly this version), and the installer
# folder from the installer.backup-<timestamp> of the upgrade (when that backup holds this version). Prints one
# line per thing restored; returns 1 when nothing was recorded for this version.
restore_pre_upgrade_files() {
    local target="${1:-}" dir="$PRE_UPGRADE_FILES_DIR" from backup="" name restored=0 note
    from="$(sed -n 's/^from_version=//p' "${dir}/manifest" 2>/dev/null | head -n 1 | tr -d '\r')"
    if [ -n "$from" ] && [ "$from" = "$target" ]; then
        if [ -f "${dir}/docker-compose.yml" ] && ! cmp -s "${dir}/docker-compose.yml" docker-compose.yml; then
            if _replace_file "${dir}/docker-compose.yml" docker-compose.yml; then
                info "docker-compose.yml put back as it was for v${target}."
                restored=1
            else
                warn "docker-compose.yml could not be put back as it was for v${target}; the copy is in ${dir}."
            fi
        fi
        if [ -d "${dir}/infrastructure" ]; then
            if mkdir -p infrastructure && cp -R "${dir}/infrastructure/." infrastructure/ 2>/dev/null; then
                info "The infrastructure files put back as they were for v${target}."
                restored=1
            else
                warn "The infrastructure files could not be put back as they were for v${target}; the copy is in ${dir}."
            fi
        fi
    fi
    for note in "$INSTALLER_BACKUP_NOTE" "$LAST_INSTALLER_BACKUP_NOTE"; do
        [ -s "$note" ] || continue
        backup="$(head -n 1 "$note" | tr -d '\r')"
        if [ -d "${backup}/installer" ] && [ "$(tr -d '[:space:]' < "${backup}/installer/VERSION" 2>/dev/null)" = "$target" ]; then
            for name in installer lib; do
                if [ -d "${backup}/${name}" ]; then
                    if mkdir -p "$name" && _replace_tree "${backup}/${name}" "$name"; then restored=1
                    else warn "The ${name} folder could not be put back as it was for v${target}; the copy is in ${backup}."
                    fi
                fi
            done
            for name in install.sh install.ps1; do
                [ -f "${backup}/${name}" ] && _replace_file "${backup}/${name}" "$name" || true
            done
            info "The installer files put back as they were for v${target} (from ${backup})."
            rm -f "$note"
            break
        fi
    done
    [ "$restored" -eq 1 ]
}

# -- an obsolete override file -------------------------------------------------------------------------------------

# heal_obsolete_compose_override
# An earlier Windows installer wrote a docker-compose.override.yml with an unused backup volume and raw Windows
# backslashes: invalid YAML that breaks every docker compose command. Only a file with the installer's own header is
# removed; an invalid backslash path in a quoted device: value is repaired in place. A hand-written override is
# never touched.
heal_obsolete_compose_override() {
    local file="docker-compose.override.yml"
    [ -f "$file" ] || return 0
    if grep -qF '# docker-compose.override.yml -- generated by install.ps1' "$file" && grep -q 'backupdata' "$file"; then
        rm -f "$file"
        success "Removed an obsolete, unused docker-compose.override.yml (backup volume) left over from an earlier install -- it was never actually needed and could break docker compose commands."
    elif grep -Eq '^[[:space:]]*device:[[:space:]]*"[^"]*\\[^"]*"' "$file"; then
        warn "Found an invalid backup-volume path in docker-compose.override.yml (Windows backslashes inside a quoted YAML value) -- repairing it in place."
        sed_inplace '/^[[:space:]]*device:[[:space:]]*"/ s#\\#/#g' "$file" \
            && success "docker-compose.override.yml repaired." \
            || warn "docker-compose.override.yml could not be repaired; fix the device: path by hand."
    fi
    return 0
}
