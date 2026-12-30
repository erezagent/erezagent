# shellcheck shell=bash
# alembic-rollback.sh -- guarded schema rollback for a failed upgrade.
#
# A failed upgrade must only revert migrations that the upgrade itself applied.
# The caller records the database revision just before `alembic upgrade head`
# (alembic_current_revision) and, on failure, calls alembic_guarded_downgrade
# with that recorded revision. The downgrade runs only when the revision really
# changed, and always targets the recorded revision, never "-1".
#
# It must run while the NEW images are still configured (.env still names the new version): only they
# contain the migration scripts that were applied, so the version in .env is put back AFTER it.
#
# ALEMBIC_CMD is the command that runs alembic against the database. Tests
# replace it with a stub; it is never taken from user input.
#
# Usage: source this file, then
#   PRE_UPGRADE_REVISION="$(alembic_current_revision)"
#   alembic_guarded_downgrade "$PRE_UPGRADE_REVISION"

ALEMBIC_CMD="${ALEMBIC_CMD:-docker compose run -T --rm --no-deps api alembic}"

declare -F info >/dev/null 2>&1 || info() { echo "[INFO] $*"; }
declare -F warn >/dev/null 2>&1 || warn() { echo "[WARN] $*"; }

# Prints the database's current revision id, or nothing when it cannot be read.
alembic_current_revision() {
    local out
    # shellcheck disable=SC2086
    out="$($ALEMBIC_CMD current 2>/dev/null | tr -d '\r' || true)"
    printf '%s\n' "$out" | grep -E '^[A-Za-z0-9_]+( \(head\))?$' | head -n 1 | awk '{print $1}' || true
}

# Prints the single head revision id of the migrations shipped in the images of
# the given version (the revision a rollback to that version must leave the
# database at), or nothing when it cannot be read. The images must already be
# pulled: `alembic heads` only reads the migration scripts, not the database.
alembic_target_head() {
    local version="${1:-}" out
    [ -n "$version" ] || return 0
    # shellcheck disable=SC2086
    out="$(EREZAGENT_VERSION="$version" $ALEMBIC_CMD heads 2>/dev/null | tr -d '\r' || true)"
    printf '%s\n' "$out" | grep -E '^[A-Za-z0-9_]+( \(head\))?$' | head -n 1 | awk '{print $1}' || true
}

# alembic_guarded_downgrade <recorded_revision> [<schema_may_have_changed 1|0>]
# Sets ALEMBIC_DOWNGRADE_RESULT to what is known about the schema afterwards, and ALEMBIC_DOWNGRADE_FROM to the
# revision the database was at before (when it could be read):
#   unchanged   the schema was already at the recorded revision
#   reverted    the schema was reverted to the recorded revision
#   not_needed  nothing recorded and the caller says the schema cannot have changed (<schema_may_have_changed> 0)
#   unverified  the schema could NOT be verified or reverted: no revision was recorded, or the current revision
#               could not be read, so it may still hold what the upgrade applied
#   failed      the downgrade itself failed; the schema may be partly reverted
# Returns 0 for unchanged, reverted and not_needed; 2 for unverified; 1 for failed (after printing alembic's own
# error). The caller must stop and point the user at the backup after 1; a caller that must keep going regardless
# (the upgrade's emergency rollback) reads the result and tells the truth about it, never "restored".
ALEMBIC_DOWNGRADE_RESULT=""
ALEMBIC_DOWNGRADE_FROM=""
alembic_guarded_downgrade() {
    local recorded="${1:-}" may_have_changed="${2:-1}" now out
    ALEMBIC_DOWNGRADE_RESULT=""
    ALEMBIC_DOWNGRADE_FROM=""
    if [ -z "$recorded" ]; then
        if [ "$may_have_changed" = "0" ]; then
            ALEMBIC_DOWNGRADE_RESULT="not_needed"
            info "The database schema was not changed by this upgrade -- nothing to revert."
            return 0
        fi
        ALEMBIC_DOWNGRADE_RESULT="unverified"
        warn "No database revision was recorded before the migrations ran, so the schema could NOT be verified or reverted."
        return 2
    fi
    now="$(alembic_current_revision)"
    if [ -z "$now" ]; then
        ALEMBIC_DOWNGRADE_RESULT="unverified"
        warn "Could not read the current database revision, so the schema could NOT be verified or reverted."
        return 2
    fi
    ALEMBIC_DOWNGRADE_FROM="$now"
    if [ "$now" = "$recorded" ]; then
        ALEMBIC_DOWNGRADE_RESULT="unchanged"
        info "The database is already at revision ${recorded} -- leaving the schema unchanged."
        return 0
    fi
    info "Reverting the database schema from revision ${now} to ${recorded}..."
    # shellcheck disable=SC2086
    if ! out="$($ALEMBIC_CMD downgrade "$recorded" 2>&1)"; then
        ALEMBIC_DOWNGRADE_RESULT="failed"
        warn "Schema downgrade to ${recorded} FAILED. alembic reported:"
        printf '%s\n' "$out" | tr -d '\r' | tail -n 25 | sed 's/^/    /' >&2
        return 1
    fi
    ALEMBIC_DOWNGRADE_RESULT="reverted"
    return 0
}

# -- Rollback safety (rollback.sh) ------------------------------
#
# A rollback to an older version reverts the schema, which DELETES every table
# and column that newer migrations added together with the data in them. These
# helpers support the plan, the named warning and the automatic backup.

# DB_EXEC_CMD runs a command inside the database container. Tests replace it
# with a stub; it is never taken from user input.
DB_EXEC_CMD="${DB_EXEC_CMD:-docker compose exec -T db}"

# alembic_reverted_migrations <target_head> <current_revision>
# Prints one line per migration a downgrade from the current revision to the
# target head reverts ("541 -> 542 (head), message"), or nothing when the
# history cannot be read. Run it with the images of the version being left.
alembic_reverted_migrations() {
    local target="${1:-}" now="${2:-}" out
    [ -n "$target" ] && [ -n "$now" ] || return 0
    # shellcheck disable=SC2086
    out="$($ALEMBIC_CMD history -r "${target}:${now}" 2>/dev/null | tr -d '\r' || true)"
    printf '%s\n' "$out" | grep -E '^[A-Za-z0-9_<>]+ -> [A-Za-z0-9_]+' || true
}

# rollback_env_value <file> <key> <default>: a plain KEY=value from an env file.
rollback_env_value() {
    local file="${1:-}" key="${2:-}" fallback="${3:-}" value=""
    if [ -f "$file" ]; then
        value="$(grep -E "^${key}=" "$file" 2>/dev/null | head -n 1 | cut -d= -f2- | tr -d '\r' || true)"
        value="${value%\"}"; value="${value#\"}"
    fi
    printf '%s\n' "${value:-$fallback}"
}

# pre_rollback_dump <dest_file> <db_user> <db_name>
# Writes a custom-format pg_dump to <dest_file> (owner-readable only) and checks
# that it is a readable archive. Returns 1 -- leaving no partial file -- when
# the dump cannot be taken, so the caller can stop before anything is changed.
# Results the data engine keeps for a few minutes (bi_result_cache) hold rows of
# the customer's own databases: the table is in the dump, its rows are not, as in
# every backup the Backup Center takes.
pre_rollback_dump() {
    local dest="${1:-}" user="${2:-}" name="${3:-}"
    [ -n "$dest" ] && [ -n "$user" ] && [ -n "$name" ] || return 1
    mkdir -p "$(dirname "$dest")" 2>/dev/null || return 1
    # shellcheck disable=SC2086
    if ! ( umask 077; $DB_EXEC_CMD pg_dump -U "$user" -d "$name" -Fc --exclude-table-data=bi_result_cache > "$dest" ) 2>/dev/null; then
        rm -f "$dest"; return 1
    fi
    if [ ! -s "$dest" ]; then
        rm -f "$dest"; return 1
    fi
    # shellcheck disable=SC2086
    if ! $DB_EXEC_CMD pg_restore -l < "$dest" >/dev/null 2>&1; then
        rm -f "$dest"; return 1
    fi
    return 0
}

# database_copy_restore_steps <dump file> <db user> <db name>
# The exact commands, one per line and in order, that put a database copy back, run in the installation folder.
# The copy goes into a clean database: every service but the database is stopped, the database is dropped and created
# again, and pg_restore brings back every table, the pgvector extension, the row-level security policies, the grants
# and the default privileges the copy holds. The roles (the application's own role included) live outside the
# database, so they and their passwords stay. Restoring over the existing tables instead would keep tables a newer
# version added, and the next upgrade would then meet a table its migration creates.
database_copy_restore_steps() {
    local file="${1:-}" user="${2:-erezagent}" name="${3:-erezagent}"
    # shellcheck disable=SC2016
    printf '%s\n' 'docker compose stop $(docker compose config --services | grep -vx db)'
    printf '%s\n' "docker compose exec -T db psql -U ${user} -d postgres -v ON_ERROR_STOP=1 -c 'DROP DATABASE IF EXISTS ${name} WITH (FORCE)' -c 'CREATE DATABASE ${name} OWNER ${user}'"
    printf '%s\n' "docker compose exec -T db pg_restore -U ${user} -d ${name} --exit-on-error < \"${file}\""
    printf '%s\n' 'docker compose up -d'
}

# database_copy_restore_text <dump file> <db user> <db name>: the same steps as one sentence for a message.
database_copy_restore_text() {
    local steps
    steps="$(database_copy_restore_steps "$@" | awk 'NR > 1 { printf " ; then " } { printf "%s", $0 }')"
    printf '%s' "$steps"
}

# -- Recovery state guard (rollback.sh; docs/100 sections 9 and 15.1) ------------
#
# Migration 612 added the business continuity tables. Rolling back below it drops them: a recovered
# installation that is on hold or fenced would lose the hold and the fence (external effects would
# resume), and the recovery key, copy and point records the Backup Center knows about would be forgotten.

# rollback_crosses_recovery_migration <target_head> <current_revision> [<reverted_lines>]
# Returns 0 when the downgrade from the current revision to the target head removes migration 612.
rollback_crosses_recovery_migration() {
    local target="${1:-}" now="${2:-}" reverted="${3:-}"
    if [[ "$target" =~ ^[0-9]+$ ]] && [[ "$now" =~ ^[0-9]+$ ]]; then
        [ "$((10#$target))" -lt 612 ] && [ "$((10#$now))" -ge 612 ] && return 0
        return 1
    fi
    printf '%s\n' "$reverted" | grep -Eq '^611 -> 612' && return 0
    return 1
}

# recovery_state_summary <db_user> <db_name>
# Prints "state|points|copies|keys" (state is none, held, reconciling or fenced; points counts the
# backup_jobs rows that are recovery points), or nothing when the database cannot be read.
recovery_state_summary() {
    local user="${1:-}" name="${2:-}" out sql
    [ -n "$user" ] && [ -n "$name" ] || return 0
    sql="SELECT COALESCE((SELECT state FROM recovery_state WHERE id = 1), 'none') || '|' || (SELECT count(*) FROM backup_jobs WHERE recovery_point_id IS NOT NULL) || '|' || (SELECT count(*) FROM backup_copies) || '|' || (SELECT count(*) FROM recovery_keys)"
    # shellcheck disable=SC2086
    out="$($DB_EXEC_CMD psql -U "$user" -d "$name" -tA -c "$sql" 2>/dev/null | tr -d '\r' | head -n 1 || true)"
    printf '%s\n' "$out" | grep -E '^[a-z]+[|][0-9]+[|][0-9]+[|][0-9]+$' | head -n 1 || true
}

# recovery_loss_lines <summary>: the plain statements of what leaving migration 612 discards.
recovery_loss_lines() {
    local summary="${1:-}" state points copies keys
    IFS='|' read -r state points copies keys <<< "$summary"
    [ -n "$state" ] || return 0
    [ "$state" = "none" ] || echo "the recovery hold (state: ${state}) -- external effects such as e-mail, payments and posts would resume with no review"
    [ "${points:-0}" = "0" ] || echo "the record of ${points} recovery point(s) -- the copies stay where they were stored, but this installation would no longer list them"
    [ "${copies:-0}" = "0" ] || echo "the record of ${copies} stored copy(ies) and their verification history"
    [ "${keys:-0}" = "0" ] || echo "the recovery key record (fingerprint and key check); the key itself is never stored here"
    return 0
}
