#!/usr/bin/env bash
##############################################################################
# ErezAgent Rollback Script
#
# Rolls back to a previous version using a backup created by the Backup Center.
# If a backup job ID is provided (from upgrade.sh), restores from that checkpoint.
# Otherwise restores from the most recent full backup.
#
# A rollback to an older version also reverts the database schema: every table
# and column that newer migrations added, and the data in them, is DELETED.
# Before anything is changed the script prints that plan, asks for confirmation
# (or takes --yes), and writes a pg_dump of the database into the backups folder.
#
# The images of the target version are downloaded first. When the registry cannot
# be reached (or the disk is too full) and every image of that version is already
# on this host - the previous version is kept by the upgrade cleanup - the rollback
# uses those copies; it stops, changing nothing, only when an image is missing.
#
# Usage:
#   bash rollback.sh <target_version> [backup_job_id] [--yes] [--dry-run] [--force] [--allow-unverified]
#   bash rollback.sh 2.95.0
#   bash rollback.sh 2.95.0 <backup-job-uuid>
#   bash rollback.sh 2.95.0 --dry-run     # print the plan, change nothing
#   bash rollback.sh 2.95.0 --yes         # no prompt (unattended use)
#   bash rollback.sh 2.95.0 --force       # skip the free-disk check before a download
#   bash rollback.sh 2.95.0 <job> --allow-unverified   # restore a backup that has no stored checksum
#   bash rollback.sh 2.95.0 --skip-recovery-point      # do not take the safety recovery point first
#   bash rollback.sh 2.95.0 --force-discard-recovery-state   # allow leaving a release that has recovery data
#
# When protection is set up (Backup Center > Recovery), a safety recovery point of the current data is taken
# before anything changes (docs/100 section 10); if it cannot be taken the rollback stops, changing nothing.
# When the api is not running, no recovery point can be taken: the script says so and asks for a second
# confirmation (typing 'continue'); an unattended run (--yes) must then also pass --skip-recovery-point.
#
# A rollback below migration 612 (the first release with recovery points) removes the recovery hold, the
# fence and the records of the recovery keys, points and copies. While any of them exists the script refuses,
# unless --force-discard-recovery-state is given, in which case it prints exactly what will be lost first.
#
# A rollback right after an upgrade also puts back docker-compose.yml, ./infrastructure and the installer files
# that upgrade replaced (kept before it changed anything). Some database changes cannot be undone (a migration
# that rewrites data for good): the plan names them, they stay, and the safety copy taken before the upgrade is the
# way back for that data; the final message says so instead of claiming a full restore. Only one upgrade or
# rollback runs at a time (install-state/upgrade.lock).
#
# Exit codes: 0 finished and the schema matches the target version (or was reverted to it); 1 stopped with an
# error; 3 another upgrade or rollback is running; 4 finished, but the database schema could not be read or compared, so it is not verified.
##############################################################################

set -euo pipefail

# Printed up front so a stale locally-cached copy of this folder is visible
# immediately. Bumped on every release (part of the version-bump sweep).
INSTALLER_SCRIPT_VERSION="5.1.0"
# The product name the messages show (lib/brand.sh). A release folder without it shows the default name.
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/brand.sh"
# shellcheck source=lib/brand.sh
if [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib
echo "  Installer script version: v${INSTALLER_SCRIPT_VERSION}"

TARGET_VERSION=""
BACKUP_JOB_ID=""
ASSUME_YES=0
DRY_RUN=0
FORCE=0
ALLOW_UNVERIFIED=0
SKIP_RECOVERY_POINT=0
FORCE_DISCARD_RECOVERY=0
USAGE="Usage: bash rollback.sh <version> [backup_job_id] [--yes] [--dry-run] [--force] [--allow-unverified] [--skip-recovery-point] [--force-discard-recovery-state]"
for arg in "$@"; do
    case "$arg" in
        --yes|-y) ASSUME_YES=1 ;;
        --force-discard-recovery-state) FORCE_DISCARD_RECOVERY=1 ;;
        --dry-run) DRY_RUN=1 ;;
        --force) FORCE=1 ;;
        --allow-unverified) ALLOW_UNVERIFIED=1 ;;
        --skip-recovery-point) SKIP_RECOVERY_POINT=1 ;;
        -h|--help) echo "$USAGE"; exit 0 ;;
        -*) echo "Unknown option '${arg}'."; echo "$USAGE"; exit 1 ;;
        *)
            if [ -z "$TARGET_VERSION" ]; then TARGET_VERSION="$arg"
            elif [ -z "$BACKUP_JOB_ID" ]; then BACKUP_JOB_ID="$arg"
            else echo "Too many arguments."; echo "$USAGE"; exit 1
            fi
            ;;
    esac
done

[ -z "$TARGET_VERSION" ] && { echo "$USAGE"; exit 1; }
# The version is written into .env with sed and used as an image tag, so only
# a plain MAJOR.MINOR.PATCH value is accepted.
if ! [[ "$TARGET_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Invalid version '${TARGET_VERSION}': expected MAJOR.MINOR.PATCH (for example 4.0.0)."
    exit 1
fi

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
info()    { echo -e "${CYAN}[INFO]${NC} $*"; }
success() { echo -e "${GREEN}[OK]${NC}   $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
fail()    { echo -e "${RED}[FAIL]${NC} $*"; exit 1; }

# rollback_version_gt a b: release a is newer than release b. Pure bash (no sort -V, which an older macOS sort
# lacks); a value that is not x.y.z (for example "unknown") is never newer.
rollback_version_gt() {
    [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] && [[ "$2" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || return 1
    local a1 a2 a3 b1 b2 b3
    IFS=. read -r a1 a2 a3 <<< "$1"
    IFS=. read -r b1 b2 b3 <<< "$2"
    [ "$((10#$a1))" -ne "$((10#$b1))" ] && { [ "$((10#$a1))" -gt "$((10#$b1))" ]; return; }
    [ "$((10#$a2))" -ne "$((10#$b2))" ] && { [ "$((10#$a2))" -gt "$((10#$b2))" ]; return; }
    [ "$((10#$a3))" -gt "$((10#$b3))" ]
}

# shellcheck source=lib/migrate-volumes.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/migrate-volumes.sh"
# shellcheck source=lib/vault-mount.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/vault-mount.sh"
# shellcheck source=lib/harden-env.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/harden-env.sh"
# shellcheck source=lib/alembic-rollback.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/alembic-rollback.sh"
# shellcheck source=lib/verify-image-signatures.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/verify-image-signatures.sh"
# shellcheck source=lib/ensure-env-keys.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/ensure-env-keys.sh"
# shellcheck source=lib/disk-preflight.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/disk-preflight.sh"
# shellcheck source=lib/prune-images.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/prune-images.sh"
# shellcheck source=lib/install-state.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/install-state.sh"
# shellcheck source=lib/pre-change-point.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/pre-change-point.sh"
# shellcheck source=lib/docker-prereq.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/docker-prereq.sh"
# Inside WSL, never Windows programs (Docker Desktop's docker command among them): see lib/docker-prereq.sh.
wsl_drop_windows_path
# shellcheck source=lib/upgrade-marker.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/upgrade-marker.sh"
# shellcheck source=lib/compose-project.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/compose-project.sh"
# shellcheck source=lib/self-update.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/self-update.sh"
# shellcheck source=lib/upgrade-safety.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/upgrade-safety.sh"
INSTALLER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Docker must answer before anything is planned or changed.
docker_daemon_preflight || fail "${DOCKER_PREFLIGHT_MESSAGE} Nothing was changed."
# The Docker project name this installation already uses (lib/compose-project.sh).
ROLLBACK_INTERACTIVE=0
[ "$ASSUME_YES" = "1" ] || ROLLBACK_INTERACTIVE=1
compose_project_pin existing "$ROLLBACK_INTERACTIVE" || exit 1

# One upgrade or rollback at a time (install-state/upgrade.lock). An upgrade that hands over to this script keeps
# the same process id and so keeps its lock.
if ! upgrade_lock_acquire rollback.sh; then
    exit 3
fi
trap 'upgrade_lock_release' EXIT

# An upgrade that was interrupted: this rollback is how it is undone.
if upgrade_marker_read; then
    info "An earlier upgrade from v${MARKER_FROM:-unknown} to v${MARKER_TO} did not finish (it stopped while $(_marker_step_text "$MARKER_STEP")). This rollback undoes it."
    if [ -n "$MARKER_FROM" ] && [ "$MARKER_FROM" != "$TARGET_VERSION" ]; then
        warn "That upgrade started from v${MARKER_FROM}, and this rollback goes to v${TARGET_VERSION}."
    fi
    [ -z "$MARKER_RP" ] || info "The safety recovery point taken before that upgrade: ${MARKER_RP} (Backup Center > Recovery)."
fi

# Ctrl-C, a closed window or a stop request. Nothing is undone behind the person's back; the
# message says where it stopped and that running the same command again continues.
ROLLBACK_STAGE="planning"
ROLLBACK_CHANGED=0
rollback_on_signal() {
    trap '' INT TERM HUP
    set +e
    echo ""
    if [ "$ROLLBACK_CHANGED" = "1" ]; then
        [ ! -f "$UPGRADE_MARKER_FILE" ] || upgrade_marker_set_step rolling_back
        warn "The rollback was interrupted while ${ROLLBACK_STAGE}. Some services may be stopped. Your data is still on this computer (and in the database dump, if one was written above)."
        warn "Run the same command again to finish it: bash installer/rollback.sh ${TARGET_VERSION}${BACKUP_JOB_ID:+ ${BACKUP_JOB_ID}}"
    else
        warn "The rollback was stopped while ${ROLLBACK_STAGE}, before anything was changed."
    fi
    exit 130
}
trap rollback_on_signal INT TERM HUP

# The first KEY= line only (a hand-edited .env can hold the key twice, which made
# the Authorization header malformed), and the API port the operator configured.
API_KEY="$(rollback_env_value .env EREZAGENT_API_KEY "")"
API_PORT="$(rollback_env_value .env API_PORT 8000)"
[[ "$API_PORT" =~ ^[0-9]+$ ]] || API_PORT=8000
API_URL="http://localhost:${API_PORT}"

# The version running now: the running api image, then .env, then the VERSION file
# (which can lag behind what runs). Read before anything changes.
CURRENT_VERSION="$(running_install_version .env VERSION)" || CURRENT_VERSION=""
[ -n "$CURRENT_VERSION" ] || CURRENT_VERSION="unknown"
warn "Rolling back: v${CURRENT_VERSION} → v${TARGET_VERSION}"
BACKUP_DIR="$(rollback_env_value .env BACKUP_HOST_PATH ./backups)"
PG_USER="$(rollback_env_value .env POSTGRES_USER erezagent)"
PG_DB="$(rollback_env_value .env POSTGRES_DB erezagent)"

# Plan first, changes later. Reading the target version's migration head needs
# its API image, so that one image is pulled; nothing else is touched. When the
# download fails but the image is already on this host, that copy is used.
info "Reading the database revisions..."
REVISION_NOW="$(alembic_current_revision)"
TARGET_HEAD=""
API_PULLED=0   # 1 = the target API image is available here (downloaded or already local)
disk_preflight_check "${TARGET_VERSION}" 0 "$FORCE" api || fail "$DISK_FAIL_MESSAGE"
if EREZAGENT_VERSION="${TARGET_VERSION}" docker compose pull api; then
    API_PULLED=1
elif docker image inspect "${DISK_REGISTRY}/erezagent-api:${TARGET_VERSION}" >/dev/null 2>&1; then
    warn "Could not download the v${TARGET_VERSION} API image -- using the copy already on this host."
    API_PULLED=1
else
    warn "Could not pull the v${TARGET_VERSION} API image -- the database schema will be left unchanged."
fi
if [ "$API_PULLED" = "1" ]; then
    TARGET_HEAD="$(alembic_target_head "${TARGET_VERSION}")"
fi

DOWNGRADE=0
ROLLBACK_ONEWAY=""
ROLLBACK_ONEWAY_RC=0
SCHEMA_UNVERIFIED=0
if [ "$API_PULLED" = "1" ] && [ -n "$REVISION_NOW" ] && [ -n "$TARGET_HEAD" ] && [ "$REVISION_NOW" != "$TARGET_HEAD" ]; then
    DOWNGRADE=1
fi
# The schema counts as verified only when both revisions were read and are equal, or when the downgrade below ran
# successfully. Anything else (the database could not be read, or the target API image is not available to read its
# migration head) leaves it unverified, and the final message and the exit code say so.
if [ "$DOWNGRADE" != "1" ] && ! { [ -n "$REVISION_NOW" ] && [ -n "$TARGET_HEAD" ] && [ "$REVISION_NOW" = "$TARGET_HEAD" ]; }; then
    SCHEMA_UNVERIFIED=1
fi
TOUCHES_DB=0
{ [ "$DOWNGRADE" = "1" ] || [ -n "$BACKUP_JOB_ID" ]; } && TOUCHES_DB=1

echo ""
echo "  Rollback plan"
echo "    Version:   v${CURRENT_VERSION} -> v${TARGET_VERSION}"
if [ "$DOWNGRADE" = "1" ]; then
    echo "    Schema:    revision ${REVISION_NOW} -> ${TARGET_HEAD} (migrations are reverted)"
elif [ -n "$REVISION_NOW" ] && [ "$REVISION_NOW" = "$TARGET_HEAD" ]; then
    echo "    Schema:    already at revision ${TARGET_HEAD} -- left unchanged"
else
    echo "    Schema:    revision could not be compared -- left unchanged (the end of the run reports that it was not verified)"
fi
if [ -n "$BACKUP_JOB_ID" ]; then
    echo "    Restore:   database + vault from backup job ${BACKUP_JOB_ID}"
else
    echo "    Restore:   none (no backup job ID given)"
    if [ -s .upgrade_backup_id ]; then
        RECORDED_BACKUP_ID="$(head -n 1 .upgrade_backup_id | tr -d '[:space:]')"
        echo "    Note:      the pre-upgrade backup is job ${RECORDED_BACKUP_ID}; to restore it too, run: bash rollback.sh ${TARGET_VERSION} ${RECORDED_BACKUP_ID}"
    elif [ -s .last_upgrade_backup_id ]; then
        RECORDED_BACKUP_ID="$(head -n 1 .last_upgrade_backup_id | tr -d '[:space:]')"
        echo "    Note:      the backup taken before the last upgrade is job ${RECORDED_BACKUP_ID}; to restore it too, run: bash rollback.sh ${TARGET_VERSION} ${RECORDED_BACKUP_ID}"
    fi
    if [ -s .last_upgrade_recovery_point_id ]; then
        echo "    Note:      the recovery point taken before the last upgrade is $(head -n 1 .last_upgrade_recovery_point_id | tr -d '[:space:]') (Backup Center > Recovery)"
    fi
fi
if [ "$TOUCHES_DB" = "1" ]; then
    echo "    Backup:    a database dump is written to ${BACKUP_DIR%/}/ before anything is changed"
else
    echo "    Backup:    not needed (the database is not changed)"
fi
echo "    Images:    switched to v${TARGET_VERSION}, services restarted"
if [ "$DOWNGRADE" = "1" ]; then
    echo ""
    echo -e "${RED}  These database migrations are reverted. Every table and column they added, and ALL"
    echo -e "  the data in them, is DELETED:${NC}"
    REVERTED="$(alembic_reverted_migrations "$TARGET_HEAD" "$REVISION_NOW")"
    if [ -n "$REVERTED" ]; then
        echo "$REVERTED" | head -n 40 | sed 's/^/      /'
        REVERTED_COUNT="$(echo "$REVERTED" | wc -l | tr -d ' ')"
        [ "$REVERTED_COUNT" -gt 40 ] && echo "      ... and $((REVERTED_COUNT - 40)) more"
    else
        echo "      (the list of migrations could not be read)"
    fi
    if rollback_version_gt "4.89.0" "$TARGET_VERSION"; then
        echo "  Leaving v4.89.0 deletes, among others, the usage ledger, usage statements, invoices,"
        echo "  payments, billing events and billing API tokens, and the rendered billing documents."
    fi
    if rollback_version_gt "4.92.1" "$TARGET_VERSION" && ! rollback_version_gt "4.92.1" "$CURRENT_VERSION"; then
        echo "  Leaving v4.92.1 gives each agent a single policy again: the agent policies saved by"
        echo "  additional workspaces are removed (the oldest one per agent is kept), and the Google"
        echo "  model catalog entries still holding the v4.92.1 values return to the previous ones."
    fi
    if rollback_version_gt "4.107.1" "$TARGET_VERSION" && ! rollback_version_gt "4.107.1" "$CURRENT_VERSION"; then
        echo "  Leaving v4.107.1 removes the Israeli VAT setting and the currency fields of plan purchases."
        echo "  Shekel amounts of purchases already made are kept only in those fields (their dollar"
        echo "  equivalents stay on the invoices), so go back only if no shekel purchase was made."
    fi
    # Some migrations rewrite data for good (their downgrade does nothing): the schema is reverted around them, the
    # data stays as it is now.
    ROLLBACK_ONEWAY="$(irreversible_migrations_between "${INSTALLER_DIR}/irreversible-migrations.json" "$TARGET_HEAD" "$REVISION_NOW")" || ROLLBACK_ONEWAY_RC=$?
    if [ -n "$ROLLBACK_ONEWAY" ]; then
        echo ""
        echo -e "${RED}  Some of these changes are one-way ($(oneway_list "$ROLLBACK_ONEWAY")): they rewrote data for good, so the${NC}"
        echo -e "${RED}  rollback cannot bring that data back. The schema is reverted around them and they stay.${NC}"
        echo "  To get that data back, $(safety_copy_hint "${TARGET_VERSION}")"
    elif [ "$ROLLBACK_ONEWAY_RC" -ne 0 ]; then
        echo "  It is not known whether any of these changes are one-way. $(safety_copy_hint "${TARGET_VERSION}")"
    fi
fi

# Leaving the release that introduced recovery points deletes the recovery tables. A hold or a fence that is
# still set would silently disappear (external effects resume), so this is refused unless the owner insists.
if [ "$DOWNGRADE" = "1" ] && rollback_crosses_recovery_migration "$TARGET_HEAD" "$REVISION_NOW" "${REVERTED:-}"; then
    RECOVERY_SUMMARY="$(recovery_state_summary "$PG_USER" "$PG_DB")"
    RECOVERY_LOSS=""
    [ -n "$RECOVERY_SUMMARY" ] && RECOVERY_LOSS="$(recovery_loss_lines "$RECOVERY_SUMMARY")"
    if [ -z "$RECOVERY_SUMMARY" ] || [ -n "$RECOVERY_LOSS" ]; then
        echo ""
        echo -e "${RED}  This rollback goes below migration 612, which holds the recovery state of this installation.${NC}"
        if [ -z "$RECOVERY_SUMMARY" ]; then
            echo "  The recovery state could not be read, so it cannot be shown to be empty. Leaving it would discard:"
            echo "      the recovery hold or fence, if one is set, and the records of recovery keys, points and copies"
        else
            echo "  Leaving it discards:"
            echo "$RECOVERY_LOSS" | sed 's/^/      /'
        fi
        if [ "$FORCE_DISCARD_RECOVERY" = "1" ]; then
            warn "--force-discard-recovery-state given: the recovery state above is discarded by this rollback."
        else
            fail "Rollback refused, nothing was changed. Release the recovery hold and finish the review in the Backup Center first, or roll back only to a version that includes migration 612 (v4.106.0 or later), or run this again with --force-discard-recovery-state to accept the loss."
        fi
    fi
fi
echo ""

if [ "$DRY_RUN" = "1" ]; then
    success "Dry run: nothing was changed (only the v${TARGET_VERSION} API image was pulled to read its migration head)."
    exit 0
fi

echo -e "${RED}This will replace the database and vault with the backup when a backup job ID is given,${NC}"
echo -e "${RED}revert the schema as listed above, and switch the running version.${NC}"
if [ "$ASSUME_YES" = "1" ]; then
    info "--yes given: continuing without the confirmation prompt."
else
    read -rp "  Type 'confirm' to proceed: " CONFIRM || CONFIRM=""
    [ "$CONFIRM" != "confirm" ] && fail "Rollback cancelled -- nothing was changed."
fi

# The safety recovery point comes first: if it cannot be taken, nothing has been changed yet.
if [ "$SKIP_RECOVERY_POINT" = "1" ]; then
    warn "The safety recovery point was skipped (--skip-recovery-point). Only the database dump below protects the data."
else
    if ! take_pre_change_point rollback; then
        fail "The recovery point before the rollback could not be taken: ${PRE_CHANGE_MESSAGE} Nothing was changed. Check Backup Center > Recovery, or run the rollback again with --skip-recovery-point."
    fi
    case "$PRE_CHANGE_STATUS" in
        taken) success "Recovery point taken before the rollback: ${PRE_CHANGE_POINT_ID:-recorded in the Backup Center}" ;;
        not_set_up) warn "Protection against losing this machine is not set up yet (Backup Center > Recovery), so only the database dump below protects the data." ;;
        unavailable) warn "The version running now predates recovery points, so only the database dump below protects the data." ;;
        api_down)
            # The api is the only thing that can seal a recovery point. A crash-looping api is the usual reason
            # for a rollback, so this must not pass silently.
            warn "The api is not running, so NO recovery point of the current data could be taken before this rollback. Only the database dump below protects the data."
            if [ "$ASSUME_YES" = "1" ]; then
                fail "Unattended rollback (--yes) with the api down: start the api first (docker compose up -d api), or add --skip-recovery-point to accept that no recovery point is taken. Nothing was changed."
            fi
            read -rp "  Type 'continue' to roll back without a recovery point: " CONTINUE_NO_POINT || CONTINUE_NO_POINT=""
            [ "$CONTINUE_NO_POINT" = "continue" ] || fail "Rollback cancelled -- nothing was changed."
            ;;
    esac
fi

APP_SERVICES="api worker connector_service security_service frontend"
DUMP_FILE=""
RESTORE_HINT=""

# Order of the changes, so that any failure before the schema downgrade leaves
# the running v${CURRENT_VERSION} installation up and untouched:
#   1. pull the target images and verify them (nothing stopped yet)
#   2. stop the application services (db and redis stay up)
#   3. write the pre-rollback database dump
#   4. restore from a backup job and/or revert the schema
#   5. switch the version and start the target services
# A restore from a backup job goes through the running API, so with a job ID the
# dump is written first, the restore runs, and only then are the services stopped.

stop_app_services() {
    ROLLBACK_CHANGED=1
    ROLLBACK_STAGE="stopping the application services"
    info "Stopping the application services (the database and Redis keep running)..."
    docker compose stop $APP_SERVICES
    # Removed too, so the one-off alembic container below never meets a stopped
    # container still holding the fixed service name (see upgrade.sh Step 4).
    docker compose rm -f $APP_SERVICES
}

take_pre_rollback_dump() {
    DUMP_FILE="${BACKUP_DIR%/}/pre-rollback-v${CURRENT_VERSION}-to-v${TARGET_VERSION}-$(date -u +%Y%m%dT%H%M%SZ).dump"
    info "Backing up the database before any change..."
    if pre_rollback_dump "$DUMP_FILE" "$PG_USER" "$PG_DB"; then
        RESTORE_HINT="in $(pwd), into a clean database, run in order: $(database_copy_restore_text "$DUMP_FILE" "$PG_USER" "$PG_DB")"
        success "Backup written: ${DUMP_FILE}"
        echo "  To restore it later: ${RESTORE_HINT}"
        return 0
    fi
    return 1
}

# Starts the services of the version being left (.env still names it and its
# images are still local) and ends the script with an error.
abort_keeping_current_version() {
    local reason="$1"
    warn "Starting the v${CURRENT_VERSION} services again..."
    docker compose up -d $APP_SERVICES || warn "Could not start the v${CURRENT_VERSION} services -- run: docker compose up -d"
    if [ -n "$RESTORE_HINT" ]; then
        fail "${reason} The rollback was stopped before any image or version was changed and the v${CURRENT_VERSION} services were started again. If they do not start, or the data looks wrong, restore the backup taken before the rollback: ${RESTORE_HINT}"
    fi
    fail "${reason} The rollback was stopped before any image or version was changed and the v${CURRENT_VERSION} services were started again."
}

backup_failed_message="Could not back up the database -- nothing was changed. Check that the database container is running and the backups folder (${BACKUP_DIR}) is writable, then run the rollback again."

# 1. Pull and verify the target images while the current version keeps running.
# EREZAGENT_VERSION in the environment overrides .env, which still names the
# running version until the schema has been reverted.
disk_preflight_check "${TARGET_VERSION}" 0 "$FORCE" || fail "$DISK_FAIL_MESSAGE"
info "Pulling the v${TARGET_VERSION} images (the running services are not touched)..."
if ! EREZAGENT_VERSION="${TARGET_VERSION}" docker compose pull; then
    MISSING_IMAGES=""
    while IFS= read -r entry; do
        [ -n "$entry" ] && MISSING_IMAGES="${MISSING_IMAGES:+${MISSING_IMAGES}, }erezagent-${entry#*:}:${TARGET_VERSION}"
    done < <(disk_missing_compose_images "${TARGET_VERSION}")
    if [ -n "$MISSING_IMAGES" ]; then
        fail "Could not pull the v${TARGET_VERSION} images and these are not on this host: ${MISSING_IMAGES}. Nothing was changed. Check the internet connection and the registry (and the free disk space), then run the rollback again."
    fi
    warn "Could not download the v${TARGET_VERSION} images (the registry cannot be reached or the disk is full) -- using the copies already on this host."
fi
# Warn only, as in the upgrade script's own emergency rollback: an older release
# may predate image signing.
verify_pulled_images "${TARGET_VERSION}" || warn "The images of the rollback could not be verified -- continuing: a rollback returns to a version this machine already ran (see lib/verify-image-signatures.sh)."
remove_services_newer_than_release "${TARGET_VERSION}"

# 2-4. Back up, then restore and/or revert the schema.
if [ "$TOUCHES_DB" = "1" ]; then
    if [ -n "$BACKUP_JOB_ID" ]; then
        take_pre_rollback_dump || fail "$backup_failed_message"
    else
        stop_app_services
        take_pre_rollback_dump || abort_keeping_current_version "$backup_failed_message"
    fi
fi

# Restore from backup if job ID is known
if [ -n "$BACKUP_JOB_ID" ]; then
    ROLLBACK_CHANGED=1
    ROLLBACK_STAGE="restoring backup job ${BACKUP_JOB_ID}"
    info "Restoring from backup job ${BACKUP_JOB_ID}..."
    # v4.32.0 fix: verify_api_key() (backend/api/deps.py) only ever reads
    # "Authorization: Bearer <key>", never "X-API-Key" -- this call was
    # silently 401ing every time, so a rollback with a backup job ID never
    # actually restored the database/vault (curl -f made it fail loudly with
    # a misleading "Restore failed" instead of authenticating). See
    # upgrade.ps1/upgrade.sh for the full write-up of this bug.
    # The script's own confirmation above already warned that the restore replaces the
    # database, so the API's confirmation step (force) is answered here. A backup with
    # no stored checksum is restored only with --allow-unverified.
    RESTORE_BODY='{"dry_run":false,"force":true}'
    [ "$ALLOW_UNVERIFIED" = "1" ] && RESTORE_BODY='{"dry_run":false,"force":true,"allow_unverified":true}'
    RESTORE_RAW=$(curl -s --connect-timeout 5 --max-time 3700 -w '\n%{http_code}' -X POST -H "Authorization: Bearer ${API_KEY}" \
        "${API_URL}/api/backups/${BACKUP_JOB_ID}/restore" \
        -H "Content-Type: application/json" \
        -d "$RESTORE_BODY" 2>/dev/null) || RESTORE_RAW=""
    RESTORE_CODE=$(printf '%s\n' "$RESTORE_RAW" | tail -n 1)
    RESTORE_RESP=$(printf '%s\n' "$RESTORE_RAW" | sed '$d')
    ERROR=$(printf '%s' "$RESTORE_RESP" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('error') or d.get('detail') or '')" 2>/dev/null) || ERROR=""
    [ -n "$ERROR" ] || ERROR=$(printf '%s' "$RESTORE_RESP" | sed -En 's/.*"(error|detail)"[[:space:]]*:[[:space:]]*"([^"]*)".*/\2/p' | head -n 1)
    UNVERIFIED_HINT=""
    case "$ERROR" in
        *"no stored checksum"*) UNVERIFIED_HINT=" To restore it anyway, run the rollback again with --allow-unverified." ;;
    esac
    case "$RESTORE_CODE" in
        2??) ;;
        401|403) fail "Restore refused (HTTP ${RESTORE_CODE}): the install API key is not accepted for restores once the installation has more than one workspace. Restore the backup from the Backup Center, then run this rollback without a backup job ID." ;;
        *) fail "Restore failed: ${ERROR:-the API did not accept the request (HTTP ${RESTORE_CODE:-no answer})}.${UNVERIFIED_HINT} Nothing was restored." ;;
    esac
    # A restore the API declines answers 200 with restored=false and an error.
    [ -z "$ERROR" ] || fail "Restore failed: ${ERROR}${UNVERIFIED_HINT}"
    printf '%s' "$RESTORE_RESP" | grep -Eq '"restored"[[:space:]]*:[[:space:]]*true' \
        || fail "Restore failed: the API did not report a completed restore."
    success "Database + vault restored."
    stop_app_services
else
    warn "No backup job ID provided. DB/vault restoration skipped — only the images and the schema are rolled back."
    warn "To restore data, run: bash rollback.sh ${TARGET_VERSION} <backup_job_id>"
fi

# The images of the version being left (still configured in .env) are the only
# ones that contain the migrations to revert, so the schema is aligned first.
# Without this the older API cannot start: it does not know the newer revision.
# The downgrade only runs when the database revision differs from the target's
# (the guard re-reads it, because a backup restore above may have changed it).
# When it fails the script stops here: the version in .env and the images are
# still the current ones, so the current services are started again.
if [ "$TOUCHES_DB" = "1" ] && [ "$API_PULLED" = "1" ]; then
    ROLLBACK_STAGE="reverting the database schema"
    info "Aligning the database schema with v${TARGET_VERSION}..."
    DOWNGRADE_RC=0
    alembic_guarded_downgrade "$TARGET_HEAD" || DOWNGRADE_RC=$?
    case "$DOWNGRADE_RC" in
        0) SCHEMA_UNVERIFIED=0 ;;   # re-read after any restore and now known to match v${TARGET_VERSION}
        2)
            # The schema could not be read, so it could not be verified or reverted. The services are not stopped
            # for that: the version is switched as asked, and the final message says what is not known.
            SCHEMA_UNVERIFIED=1
            ;;
        *) abort_keeping_current_version "The database schema could not be reverted to revision ${TARGET_HEAD}." ;;
    esac
fi

ROLLBACK_CHANGED=1
ROLLBACK_STAGE="switching to v${TARGET_VERSION} and starting it"
info "Switching to image version ${TARGET_VERSION}..."
set_env_value .env EREZAGENT_VERSION "${TARGET_VERSION}"
harden_env_permissions .env
docker compose stop $APP_SERVICES
# docker-compose.yml, ./infrastructure and the installer files the upgrade replaced go back as well (only when they
# were kept for exactly this version); the vault mount follows the version being restored.
restore_pre_upgrade_files "${TARGET_VERSION}" || true
align_vault_mount docker-compose.yml "${TARGET_VERSION}"
info "Checking for legacy data volumes..."
migrate_legacy_volumes docker-compose.yml
fix_data_volume_ownership docker-compose.yml
write_install_state_mirror "$INSTALLER_DIR" "${TARGET_VERSION}"
docker compose up -d

# A cold-started API takes about two minutes (see docker-compose.yml's api
# healthcheck), so wait up to 5 minutes like the upgrade script does.
info "Waiting for API health (up to 5 minutes)..."
for i in $(seq 1 60); do
    if curl -sf --connect-timeout 5 --max-time 10 "${API_URL}/api/health" >/dev/null 2>&1; then
        success "API healthy."
        break
    fi
    sleep 5
    [ "$i" -eq 60 ] && fail "API did not become healthy in 5 minutes. Check: docker compose logs api"
done

# Exactly the bytes of the release's own VERSION file: the version and nothing after it.
printf '%s' "$TARGET_VERSION" > VERSION
write_install_state_mirror "$INSTALLER_DIR" "${TARGET_VERSION}"
# A completed rollback ends an interrupted upgrade, if there was one.
upgrade_marker_clear
rm -f .upgrade_pre_revision
echo ""
if [ "$SCHEMA_UNVERIFIED" = "1" ]; then
    warn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    warn "  Rollback to v${TARGET_VERSION} finished, but the database schema could NOT be verified or reverted."
    warn "  v${TARGET_VERSION} was started again, but the database may still hold changes made by v${CURRENT_VERSION}."
    warn "  Next step: check that v${TARGET_VERSION} works properly. If it does not, go back to the data as it was before the upgrade: $(safety_copy_hint "${TARGET_VERSION}")"
    warn "  This run ends with exit code 4 so that a script or scheduled task does not read it as a verified rollback."
    warn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    exit 4
elif [ -n "$ROLLBACK_ONEWAY" ]; then
    warn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    warn "  Rollback to v${TARGET_VERSION} finished. v${TARGET_VERSION} is running again."
    warn "  The database schema was reverted, except for one-way change(s) that stay ($(oneway_list "$ROLLBACK_ONEWAY"))."
    warn "  The data they rewrote cannot be brought back by a rollback: $(safety_copy_hint "${TARGET_VERSION}")"
    warn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
else
    success "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    success "  Rollback to v${TARGET_VERSION} complete."
    success "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
fi
