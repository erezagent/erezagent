#!/usr/bin/env bash
##############################################################################
# ErezAgent Upgrade Script
#
# Upgrade workflow:
#   1. Validate current state (API health)
#   2. Take the safety recovery point (docs/100 section 10): a sealed, restorable copy of the data
#      before anything changes. Installations that have not set up protection yet fall back to the
#      Backup Center's local pre-upgrade backup. If neither can be made, nothing is changed.
#   3. Check free disk space, add missing .env keys and correct the values the API
#      refuses to start with (LICENSE_MODE=dev, DISABLE_AUTH=true, weak signing
#      secrets), then pull new images; say whether the upgrade holds a one-way database change
#   4. Stop services                      <- point of no return (docker-compose.yml and ./infrastructure are
#      kept first; the default database, Redis and Grafana passwords are rotated after the services stop)
#   5. Run Alembic migrations
#   6. Bring the ./infrastructure configuration files in step with this release
#      (a copy of an earlier release is replaced, kept in
#      infrastructure.backup-<timestamp>/ first; a file you changed is kept and
#      this release's copy is written next to it as <file>.new),
#      start services and wait until every core service is healthy
#   7. Run diagnostics health check
#   8. Remove the images of older versions (current and previous are kept)
#
# A failure BEFORE step 4 (a failed or unaffordable image download, a failed
# signature check) stops the upgrade without touching the running system.
# A failure from step 4 on rolls back to the previous version automatically: the database schema is
# reverted first (it needs the new images), then docker-compose.yml, ./infrastructure and the installer
# files are put back and the previous images are started. A one-way database change stays; the rollback
# says which, and the safety copy is the way back for that data.
#
# Only one upgrade or rollback runs at a time (install-state/upgrade.lock).
#
# Usage:
#   bash upgrade.sh <new_version> [--force] [--no-prune] [--with-android] [--skip-backup] [--skip-self-update]
#                   [--skip-compat-check] [--continue-upgrade | --rollback-upgrade] [--non-interactive]
#   bash upgrade.sh <target_version>   (e.g. the value in installer/VERSION)
#
# An interrupted upgrade (Ctrl-C, a closed window, a restart, a power cut) leaves
# install-state/upgrade-in-progress.json behind (see lib/upgrade-marker.sh). The next
# run explains what state the installation may be in and offers: continue the same
# upgrade, roll back to the version before it, or stop. An unattended run (no terminal,
# or --non-interactive) does not choose by itself: it needs --continue-upgrade or
# --rollback-upgrade.
#
# Nothing is concluded from silence: when the application does not answer, an
# installation that holds data is not upgraded without a safety copy (it stops and
# says so; --skip-backup accepts that), and the upgrade path is not assumed to be
# compatible (it stops; --skip-compat-check accepts that). A fresh installation that
# never started has no data and is upgraded as before.
#
# This script keeps itself current: when it is older than <target_version> it first
# downloads that release of ErezAgent-Deploy, refreshes the installer folder and
# docker-compose.yml (the replaced files are kept in installer.backup-<timestamp>/)
# and continues with the new script. It also asks the running API which version is
# really installed instead of trusting the VERSION file, and checks after the upgrade
# that every core service runs the new version.
#
#   --force         continue although the free-disk check says there is not enough room
#   --no-prune      keep the images of older versions (no cleanup after the upgrade)
#   --with-android  download the Android build image now (about 4 GB download, 11 GB disk);
#                   an install that already has it keeps it up to date without this flag
#   --skip-backup   upgrade without the pre-upgrade backup (by default a running installation
#                   whose backup cannot be created is not upgraded)
#   --skip-self-update  do not refresh the installer folder from the release first (offline
#                   installs: set EREZAGENT_DEPLOY_ARCHIVE to a downloaded release .tar.gz instead)
#   --skip-compat-check  continue although the upgrade path could not be checked (the
#                   application does not answer)
#   --continue-upgrade   an earlier upgrade was interrupted: continue it
#   --rollback-upgrade   an earlier upgrade was interrupted: roll back to the version before it
#   --non-interactive    never ask a question (also when stdin is not a terminal)
##############################################################################

set -euo pipefail
# -E: functions and command substitutions inherit the ERR trap below, so a
# failure inside a helper (ensure_env_keys, the migration helpers, ...) rolls
# back exactly like a failure at the top level.
set -E

# Real gap found live: a customer's locally-cached installer folder can go
# stale (never refreshed before running an upgrade) while docker-compose.yml
# itself still pulls correctly for every declared service -- so the upgrade
# "succeeds" while silently missing whatever was added to THIS SCRIPT's own
# text since the customer's copy was taken (e.g. the cleanup of old images
# at the end). This has no way to detect that on its own, but
# printing it up front makes a stale copy visible immediately instead of
# only showing up as a missing feature days later. Bump on every release
# that touches this file -- part of the standard version-bump sweep.
INSTALLER_SCRIPT_VERSION="5.1.0"
# The product name the messages show (lib/brand.sh). A release folder without it shows the default name.
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/brand.sh"
# shellcheck source=lib/brand.sh
if [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib
echo "  Installer script version: v${INSTALLER_SCRIPT_VERSION}"

USAGE="Usage: bash upgrade.sh <version> [--force] [--no-prune] [--with-android] [--skip-backup] [--skip-self-update] [--skip-compat-check] [--continue-upgrade | --rollback-upgrade] [--non-interactive]"
NEW_VERSION=""
FORCE=0
NO_PRUNE=0
WITH_ANDROID=0
SKIP_BACKUP=0
SKIP_SELF_UPDATE=0
SKIP_COMPAT=0
NON_INTERACTIVE=0
MARKER_FLAG=""
for arg in "$@"; do
    case "$arg" in
        --force) FORCE=1 ;;
        --no-prune) NO_PRUNE=1 ;;
        --with-android) WITH_ANDROID=1 ;;
        --skip-backup) SKIP_BACKUP=1 ;;
        --skip-self-update) SKIP_SELF_UPDATE=1 ;;
        --skip-compat-check) SKIP_COMPAT=1 ;;
        --non-interactive) NON_INTERACTIVE=1 ;;
        --continue-upgrade)
            [ "$MARKER_FLAG" != "rollback" ] || { echo "--continue-upgrade and --rollback-upgrade cannot be used together."; exit 1; }
            MARKER_FLAG="continue" ;;
        --rollback-upgrade)
            [ "$MARKER_FLAG" != "continue" ] || { echo "--continue-upgrade and --rollback-upgrade cannot be used together."; exit 1; }
            MARKER_FLAG="rollback" ;;
        -h|--help) echo "$USAGE"; exit 0 ;;
        -*) echo "Unknown option '${arg}'."; echo "$USAGE"; exit 1 ;;
        *)
            if [ -z "$NEW_VERSION" ]; then NEW_VERSION="$arg"
            else echo "Too many arguments."; echo "$USAGE"; exit 1
            fi
            ;;
    esac
done
PREV_VERSION=$(cat VERSION 2>/dev/null || echo "unknown")
# The version a failed upgrade is rolled back to. The VERSION file can lag behind
# what actually runs, so it is replaced below (before anything changes) by the
# running version; this is the fallback when that cannot be read.
ROLLBACK_VERSION="${PREV_VERSION}"
# Real gap found live (same report as upgrade.ps1's fix): a bare "Usage:"
# message with no context makes it easy to type back the version already
# installed, tripping the downgrade guard below for what should be a
# harmless no-op. Show what's actually installed right in the usage message.
# Without a version the script still runs when an interrupted upgrade left its marker:
# that marker names the version it was upgrading to.
if [ -z "$NEW_VERSION" ] && [ ! -f install-state/upgrade-in-progress.json ]; then
    echo "Currently installed: v${PREV_VERSION}"; echo "$USAGE"; exit 1
fi
# The version is used in API URLs and as an image tag, so only a plain
# MAJOR.MINOR.PATCH value is accepted (the same rule rollback.sh applies).
if [ -n "$NEW_VERSION" ] && ! [[ "$NEW_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Invalid version '${NEW_VERSION}': expected MAJOR.MINOR.PATCH (for example 4.0.0)."
    exit 1
fi

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
info()    { echo -e "${CYAN}[INFO]${NC} $*"; }
success() { echo -e "${GREEN}[OK]${NC}   $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
fail()    { echo -e "${RED}[FAIL]${NC} $*"; }

# The install folder is the one that holds .env and docker-compose.yml.
if [ ! -f .env ] || [ ! -f docker-compose.yml ]; then
    fail "No .env / docker-compose.yml in the current directory."
    fail "Run this from your ${BRAND_NAME} install folder, e.g.:"
    fail "  cd /opt/erezagent && bash installer/upgrade.sh ${NEW_VERSION:-<version>}"
    exit 1
fi

# shellcheck source=lib/migrate-volumes.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/migrate-volumes.sh"
# shellcheck source=lib/vault-mount.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/vault-mount.sh"
# shellcheck source=lib/harden-env.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/harden-env.sh"
# shellcheck source=lib/ensure-env-keys.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/ensure-env-keys.sh"
# shellcheck source=lib/known-env-keys.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/known-env-keys.sh"
# shellcheck source=lib/verify-image-signatures.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/verify-image-signatures.sh"
# shellcheck source=lib/alembic-rollback.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/alembic-rollback.sh"
# shellcheck source=lib/compose-health.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/compose-health.sh"
# shellcheck source=lib/disk-preflight.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/disk-preflight.sh"
# shellcheck source=lib/android-image.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/android-image.sh"
# shellcheck source=lib/prune-images.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/prune-images.sh"
# shellcheck source=lib/infrastructure-files.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/infrastructure-files.sh"
# shellcheck source=lib/compose-version.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/compose-version.sh"
# shellcheck source=lib/self-update.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/self-update.sh"
# shellcheck source=lib/upgrade-safety.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/upgrade-safety.sh"
# shellcheck source=lib/install-state.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/install-state.sh"
# shellcheck source=lib/pre-change-point.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/pre-change-point.sh"
# shellcheck source=lib/docker-prereq.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/docker-prereq.sh"
# Inside WSL, never Windows programs (Docker Desktop's docker command among them): see lib/docker-prereq.sh.
wsl_drop_windows_path
# shellcheck source=lib/wsl-guest.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/wsl-guest.sh"
# shellcheck source=lib/local-ai.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/local-ai.sh"
# shellcheck source=lib/upgrade-marker.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/upgrade-marker.sh"
# shellcheck source=lib/compose-project.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/compose-project.sh"
# shellcheck source=lib/pull-images.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/pull-images.sh"
# shellcheck source=lib/host-preflight.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/host-preflight.sh"
INSTALLER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# On Windows, ErezAgent runs inside its own WSL distribution, and a small service points host.docker.internal of the
# containers at Windows at every start of it. That service runs a copy of lib/wsl-guest.sh outside this folder
# (install.sh --prepare-host put it there), so the upgrade brings the copy and the service in step with this release.
# Only where that service was set up; anywhere else nothing happens. It never fails the upgrade.
refresh_wsl_host_gateway() {
    host_is_wsl || return 0
    ! docker_is_desktop_integration || return 0
    [ -f "${WSL_UNIT_DIR}/${WSL_UNIT_NAME}" ] || return 0
    if ! wsl_guest_gateway_unit; then
        warn "The service that points host.docker.internal at Windows could not be brought up to date. ${BRAND_NAME} works without it; a local AI or voice server on Windows may not be reachable after the next restart. To set it up again, run: bash installer/install.sh --prepare-host"
    fi
    return 0
}

INTERACTIVE=0
installer_is_interactive "$NON_INTERACTIVE" && INTERACTIVE=1

# docker-compose.yml needs Docker Compose 2.17.0 or newer. An older Compose cannot read it, which would fail the
# upgrade after it had started: checked before the marker, the refresh of the installer folder or any other step.
if ! compose_version_preflight; then
    fail "${COMPOSE_VERSION_FAIL_MESSAGE}"
    exit 1
fi
# An obsolete docker-compose.override.yml written by an earlier Windows installer breaks every docker compose
# command, including the Step 3 download: repaired before anything runs.
heal_obsolete_compose_override

# One upgrade or rollback at a time (install-state/upgrade.lock). A script that replaces itself or hands over to
# rollback.sh keeps the same process id and so keeps its lock.
if ! upgrade_lock_acquire upgrade.sh; then
    exit 3
fi
trap 'upgrade_lock_release' EXIT

# An earlier upgrade that did not finish: say what state the installation may be in and let
# the person choose (an unattended run needs --continue-upgrade or --rollback-upgrade).
RESUMING=0
RESUME_AFTER_CHANGE=0
MARKER_RC=0
upgrade_marker_read || MARKER_RC=$?
if [ "$MARKER_RC" -eq 2 ]; then
    upgrade_marker_unreadable_message
    exit 3
fi
if [ "$MARKER_RC" -eq 0 ]; then
    upgrade_marker_describe
    upgrade_marker_choose "$INTERACTIVE" "$MARKER_FLAG" || exit 3
    case "$UPGRADE_MARKER_CHOICE" in
        continue)
            if [ -n "$NEW_VERSION" ] && [ "$NEW_VERSION" != "$MARKER_TO" ]; then
                warn "You asked for v${NEW_VERSION}; the interrupted upgrade to v${MARKER_TO} is finished first. Run the upgrade to v${NEW_VERSION} again afterwards."
            fi
            NEW_VERSION="$MARKER_TO"
            RESUMING=1
            upgrade_marker_step_before_change "$MARKER_STEP" || RESUME_AFTER_CHANGE=1
            info "Continuing the interrupted upgrade to v${NEW_VERSION}."
            ;;
        rollback)
            ROLLBACK_ARGS=("$MARKER_FROM")
            if [ "$INTERACTIVE" -eq 0 ]; then
                ROLLBACK_ARGS+=(--yes)
                # The api of a half-upgraded installation is usually down, so no new recovery point can be taken; the
                # one the upgrade took (or its backup) is the safety copy, and rollback.sh still writes a database dump.
                if [ -n "$MARKER_RP" ] || [ -s .upgrade_backup_id ] || [ -s "$UPGRADE_DUMP_NOTE" ]; then ROLLBACK_ARGS+=(--skip-recovery-point); fi
            fi
            info "Rolling back to v${MARKER_FROM} with rollback.sh..."
            exec bash "${INSTALLER_DIR}/rollback.sh" "${ROLLBACK_ARGS[@]}"
            ;;
        *)
            info "Nothing was changed. Run the same command again when you are ready to choose."
            exit 3
            ;;
    esac
elif [ "$MARKER_FLAG" = "rollback" ]; then
    echo "--rollback-upgrade applies only to an interrupted upgrade, and none was found. To roll back, run: bash installer/rollback.sh <version>"
    exit 1
elif [ "$MARKER_FLAG" = "continue" ]; then
    info "No interrupted upgrade was found; this is a normal upgrade."
fi
if [ -z "$NEW_VERSION" ]; then
    echo "Currently installed: v${PREV_VERSION}"; echo "$USAGE"; exit 1
fi

# A version the vendor withdrew is never installed, whatever route its files came by (lib/self-update.sh).
WITHDRAWN_PROBLEM="$(release_withdrawn_problem "$NEW_VERSION")"
if [ -n "$WITHDRAWN_PROBLEM" ]; then
    fail "$WITHDRAWN_PROBLEM"
    exit 1
fi

# An installer folder older than the version being installed is refreshed from that release
# before anything else, then the new script takes over (see lib/self-update.sh).
if [ "$SKIP_SELF_UPDATE" -eq 0 ]; then
    SELF_UPDATE="$(installer_self_update "$INSTALLER_SCRIPT_VERSION" "$NEW_VERSION" "$(pwd)")" || exit 1
    if [ "$SELF_UPDATE" = "updated" ]; then
        RERUN=("$NEW_VERSION" --skip-self-update)
        [ "$FORCE" -eq 0 ] || RERUN+=(--force)
        [ "$NO_PRUNE" -eq 0 ] || RERUN+=(--no-prune)
        [ "$WITH_ANDROID" -eq 0 ] || RERUN+=(--with-android)
        [ "$SKIP_BACKUP" -eq 0 ] || RERUN+=(--skip-backup)
        [ "$SKIP_COMPAT" -eq 0 ] || RERUN+=(--skip-compat-check)
        [ "$NON_INTERACTIVE" -eq 0 ] || RERUN+=(--non-interactive)
        # The choice already made about an interrupted upgrade is passed on, so it is not asked twice.
        [ "$RESUMING" -eq 0 ] || RERUN+=(--continue-upgrade)
        info "Continuing with the refreshed upgrade script..."
        exec bash "${INSTALLER_DIR}/upgrade.sh" "${RERUN[@]}"
    fi
fi

# The first KEY= line only (a hand-edited .env can hold the key twice, which made
# the Authorization header malformed), and the API port the operator configured.
API_KEY="$(rollback_env_value .env EREZAGENT_API_KEY "")"
API_PORT="$(rollback_env_value .env API_PORT 8000)"
[[ "$API_PORT" =~ ^[0-9]+$ ]] || API_PORT=8000
API_URL="http://localhost:${API_PORT}"

# Database revision recorded just before Step 5 applies migrations; the
# rollback below reverts the schema only back to this revision, and only when
# the upgrade actually changed it.
PRE_UPGRADE_REVISION=""
PASTED_LICENSE_FILE=""
# True from the moment the migrations are started: a failed rollback can then not claim the schema is untouched.
MIGRATION_STARTED=false
# The EREZAGENT_VERSION line of .env before this upgrade rewrote it (put back when the upgrade stops before any
# service was touched).
ORIGINAL_ENV_VERSION=""
# True from the moment .env names the new version until the point of no return: a stop in between puts the old
# version back (undo_pre_change_effects), so a later `docker compose up -d` never starts new images on an old database.
ENV_VERSION_SWITCHED=false

# The point of no return: set right before the first service is stopped. Until
# then the running installation is untouched, so a failure only stops the
# upgrade; from then on a failure rolls back to the previous version.
POINT_OF_NO_RETURN=false
UPGRADE_STEP="starting"

rollback() {
    # Disarm the trap first: this routine runs once, and a failing command in it
    # must not start it again. Every step below is attempted even if one fails.
    trap - ERR
    # A second Ctrl-C or a closed window must not cut the rollback short half way.
    trap '' INT HUP
    set +e
    upgrade_marker_set_step rolling_back
    # ROLLBACK_VERSION is "unknown" when neither the running containers, .env nor
    # the VERSION file named a plain x.y.z (Step 0 tolerates that). .env already
    # names the new version here (it is rewritten at the point of no return), so
    # "leaving it alone" would restart the NEW version and report it as a
    # rollback, and the literal "unknown" cannot be written (it would make the
    # compose file pull an image tagged ":unknown"). Nothing is restored
    # automatically; the manual steps are printed instead.
    if [ -z "${ROLLBACK_VERSION}" ] || [ "${ROLLBACK_VERSION}" = "unknown" ]; then
        upgrade_marker_set_step rollback_failed
        fail "Upgrade failed, and the version that was running before it is not known, so it was not rolled back automatically. Nothing was restarted and the schema was not reverted; EREZAGENT_VERSION in .env now names v${NEW_VERSION}."
        fail "To go back: set EREZAGENT_VERSION in .env to the version you were running, then run: bash rollback.sh <that version>"
        fail "To try v${NEW_VERSION} again: read the error above and 'docker compose logs api', then run: docker compose up -d"
        exit 1
    fi
    warn "Upgrade failed — rolling back to ${ROLLBACK_VERSION}..."
    # The new api and worker may still be running (a failure after Step 6): stop them before the schema is reverted, so
    # nothing writes to the database while its tables change (rollback.sh does the same).
    docker compose stop api worker connector_service security_service frontend \
        || warn "Could not stop every application service before the database is reverted."
    # Revert only what this upgrade applied, and do it first: .env still names the new version here, and the
    # new images are the only ones that contain the migration scripts being reverted. The version is put back
    # only afterwards.
    # A failed downgrade is reported (with alembic's own error) but must not stop this emergency path from
    # putting the previous images back; the result is said plainly at the end.
    local schema_may_change=0
    [ "$MIGRATION_STARTED" != true ] || schema_may_change=1
    alembic_guarded_downgrade "${PRE_UPGRADE_REVISION}" "$schema_may_change"
    local schema_result="$ALEMBIC_DOWNGRADE_RESULT" oneway_kept="" oneway_rc=0
    if [ "$schema_result" = "reverted" ] || [ "$schema_result" = "failed" ] || [ "$schema_result" = "unchanged" ]; then
        oneway_kept="$(irreversible_migrations_between "${INSTALLER_DIR}/irreversible-migrations.json" "${PRE_UPGRADE_REVISION}" "${ALEMBIC_DOWNGRADE_FROM}")" || oneway_rc=$?
        [ "$schema_result" != "unchanged" ] || oneway_kept=""
    fi
    if [ "$schema_result" = "failed" ] || [ "$schema_result" = "unverified" ]; then
        warn "The database schema could not be $([ "$schema_result" = "failed" ] && echo reverted || echo verified or reverted): it may still hold changes made by v${NEW_VERSION}. $(safety_copy_hint "${ROLLBACK_VERSION}")"
    fi
    set_env_value .env EREZAGENT_VERSION "${ROLLBACK_VERSION}"
    # docker-compose.yml, ./infrastructure and the installer files this upgrade replaced go back as well, and
    # the vault mount follows the version being restored.
    restore_pre_upgrade_files "${ROLLBACK_VERSION}" || true
    align_vault_mount docker-compose.yml "${ROLLBACK_VERSION}"
    harden_env_permissions .env
    docker compose pull \
        || warn "Could not pull the v${ROLLBACK_VERSION} images -- using the copies already on this host."
    # A03-04: verify, but only warn (never block) here -- this is the
    # emergency rollback path, already running inside the ERR trap; the
    # priority is getting back to a known-good state, not adding a new way
    # for the rollback itself to fail. The main upgrade path above (Step 3)
    # and install.sh both hard-block on a real verification failure.
    verify_pulled_images "${ROLLBACK_VERSION}" \
        || warn "The images of the rollback could not be verified -- continuing the rollback anyway: it returns to a version this machine already ran (see lib/verify-image-signatures.sh)."
    remove_services_newer_than_release "${ROLLBACK_VERSION}"
    # Same fixed-container_name conflict the main upgrade flow above was
    # fixed for: whatever state the failed upgrade left api/worker/etc. in
    # (stopped, half-started, or running the new version), remove them first
    # so both the recreate below and the migration `run` after it always
    # start from a clean slate under the exact fixed container names.
    docker compose rm -f api worker connector_service security_service frontend || true
    if docker compose up -d --force-recreate api worker connector_service security_service frontend \
        && docker compose up -d \
        && docker compose restart; then
        upgrade_marker_clear
        rm -f .upgrade_pre_revision
        if [ "$schema_result" = "failed" ] || [ "$schema_result" = "unverified" ]; then
            fail "Rollback finished: v${ROLLBACK_VERSION} was started again, but its database schema could NOT be $([ "$schema_result" = "failed" ] && echo reverted || echo verified or reverted). Check logs: docker compose logs api"
            fail "If v${ROLLBACK_VERSION} does not work properly, go back to the data as it was before the upgrade: $(safety_copy_hint "${ROLLBACK_VERSION}")"
        elif [ -n "$oneway_kept" ]; then
            fail "Rollback finished: v${ROLLBACK_VERSION} is running again and the database schema was reverted, except for one-way change(s) that stay ($(oneway_list "$oneway_kept")). The data they rewrote cannot be brought back by a rollback."
            fail "$(safety_copy_hint "${ROLLBACK_VERSION}")"
        else
            fail "Rollback complete. System restored to v${ROLLBACK_VERSION}. Check logs: docker compose logs api"
        fi
    else
        upgrade_marker_set_step rollback_failed
        fail "Rollback could not start every service. Run: docker compose up -d   and check: docker compose logs api"
        fail "If v${ROLLBACK_VERSION} still does not start, go back to the data as it was before the upgrade: $(safety_copy_hint "${ROLLBACK_VERSION}")"
        fail "Running this upgrade command again explains the state and offers to continue or roll back."
    fi
    exit 1
}

# A failure before the point of no return: nothing running was touched, so
# there is nothing to roll back and the running containers must not be
# recreated. Says what failed and how to try again.
abort_before_changes() {
    trap - ERR
    set +e
    if [ "$RESUME_AFTER_CHANGE" -eq 1 ]; then
        # Continuing an upgrade that had already changed the services: nothing more was changed by this run, but the
        # installation is still where the interrupted upgrade left it.
        fail "Continuing the interrupted upgrade stopped while ${UPGRADE_STEP}. This run changed nothing more, but the installation is still where the interrupted upgrade left it (between v${ROLLBACK_VERSION} and v${NEW_VERSION})."
        fail "Fix the problem reported above and run the upgrade again; it offers to continue or to roll back to v${ROLLBACK_VERSION}."
        exit 1
    fi
    upgrade_marker_clear
    fail "The upgrade stopped while ${UPGRADE_STEP}. Your running services were not touched: v${ROLLBACK_VERSION} is still installed and running. Settings the upgrade had already added to or corrected in .env, and the pre-upgrade backup if one was created, remain."
    fail "Fix the problem reported above and run the upgrade again."
    exit 1
}

# Ctrl-C (INT), a closed terminal window (HUP) or a stop request (TERM). Before the point of
# no return nothing was changed: the marker is removed. After it, a rollback is NOT started
# behind the person's back (a closing window or a shutting-down computer would cut it short
# anyway): the marker keeps the step, and the next run explains the state and offers to
# continue or roll back.
on_signal() {
    local name="$1" code="$2"
    trap '' INT TERM HUP
    trap - ERR
    set +e
    echo ""
    if [ "$POINT_OF_NO_RETURN" = true ] || [ "$RESUME_AFTER_CHANGE" -eq 1 ]; then
        UPGRADE_INTERRUPTED_AFTER_CHANGE=1
        warn "The upgrade was interrupted (${name}) while ${UPGRADE_STEP}."
        warn "The installation may be part-way between v${ROLLBACK_VERSION} and v${NEW_VERSION}; some services may be stopped. Your data is still on this computer."
        warn "Run the same command again: bash installer/upgrade.sh ${NEW_VERSION}  -- it explains what happened and offers to continue the upgrade or to roll back to v${ROLLBACK_VERSION}."
    else
        upgrade_marker_clear
        warn "The upgrade was stopped (${name}) while ${UPGRADE_STEP}, before your running services were changed. v${ROLLBACK_VERSION} is still installed. Run the upgrade again when you are ready."
    fi
    exit "$code"
}

# A stop before the point of no return (a refusal, a failed check, Ctrl-C, a closed window) leaves the running version as
# it was: .env names it again if this run had switched it to the new version, and the installer files and
# docker-compose.yml a refresh of this run replaced are put back (so the folder never holds the new release's files while
# the old version runs). Nothing is done once services were touched, or when continuing an upgrade that had.
undo_pre_change_effects() {
    trap - ERR
    [ "$POINT_OF_NO_RETURN" != true ] || return 0
    [ "$RESUME_AFTER_CHANGE" -eq 0 ] || return 0
    if [ "$ENV_VERSION_SWITCHED" = true ]; then
        ENV_VERSION_SWITCHED=false
        if [ -n "$ORIGINAL_ENV_VERSION" ]; then
            if set_env_value .env EREZAGENT_VERSION "${ORIGINAL_ENV_VERSION}"; then
                info "EREZAGENT_VERSION in .env is v${ORIGINAL_ENV_VERSION} again, the version that is running."
            else
                warn "EREZAGENT_VERSION in .env could not be set back to v${ORIGINAL_ENV_VERSION}. Set it by hand before running docker compose up."
            fi
        fi
    fi
    installer_self_update_undo "$NEW_VERSION" "$(pwd)" || true
    return 0
}

UPGRADE_INTERRUPTED_AFTER_CHANGE=0
on_exit() {
    local rc=$?
    keep_awake_stop
    upgrade_lock_release
    # A failure that ended the script before the point of no return (and not while continuing an upgrade that had
    # changed things) leaves nothing half done: no marker may stay behind.
    if [ "$rc" -ne 0 ] && [ "$POINT_OF_NO_RETURN" != true ] && [ "$RESUME_AFTER_CHANGE" -eq 0 ] && [ "$UPGRADE_INTERRUPTED_AFTER_CHANGE" -eq 0 ]; then
        undo_pre_change_effects || true
        upgrade_marker_clear
    fi
    return "$rc"
}

# Every failure ends here: it rolls back only once services have been touched.
upgrade_failed() {
    if [ "$POINT_OF_NO_RETURN" = true ]; then
        rollback
    else
        abort_before_changes
    fi
}

# A failure inside a command substitution or subshell only marks that
# substitution as failed; the main shell then fails on the assignment and
# handles it from there, so the handler runs in the main shell only.
on_error() {
    [ "${BASH_SUBSHELL:-0}" -eq 0 ] || return 0
    upgrade_failed
}

trap on_error ERR
trap 'on_signal "Ctrl-C" 130' INT
trap 'on_signal "the stop request" 143' TERM
trap 'on_signal "the terminal window was closed" 129' HUP
trap on_exit EXIT

# Docker itself must answer: otherwise every later check would only see "nothing is running".
if ! docker_daemon_preflight; then
    fail "${DOCKER_PREFLIGHT_MESSAGE} Nothing was changed."
    exit 1
fi
# The Docker project name this installation already uses is recorded in .env and used for
# every docker compose call (see lib/compose-project.sh): a renamed or moved folder never
# starts on new, empty volumes.
if ! compose_project_pin existing "$INTERACTIVE"; then
    exit 1
fi
# An upgrade only warns about a small machine (it already runs here).
preflight_hardware upgrade 0 0 || true
while IFS= read -r HW_LINE; do
    [ -z "$HW_LINE" ] || warn "$HW_LINE"
done <<EOF
$PREFLIGHT_WARNINGS
EOF
keep_awake_start "An upgrade of ${BRAND_NAME} is running"
warn "Keep this computer awake and this window open until the upgrade finishes (usually 5 to 15 minutes). If it is interrupted anyway, run the same command again: it explains what happened and offers to continue or roll back."

# The VERSION file only records what the last upgrade wrote; the running API says what is
# installed. An upgrade that reported success while the old images kept running (an .env
# without EREZAGENT_VERSION in an earlier script) leaves the file ahead of the services.
API_REPORTED="$(api_reported_version "$API_URL")"
if [ -n "$API_REPORTED" ] && [ "$API_REPORTED" != "$PREV_VERSION" ]; then
    warn "The VERSION file says v${PREV_VERSION}, but the running API reports v${API_REPORTED}. Using the version that is actually running."
    PREV_VERSION="$API_REPORTED"
fi

info "Upgrading ${BRAND_NAME}: v${PREV_VERSION} → v${NEW_VERSION}"
echo ""

# The versions this installation is running right now (.env and the running
# services), read before anything changes: the VERSION file can lag behind, and
# the cleanup at the end must keep the real rollback target.
RUNNING_VERSIONS="$(prune_running_versions .env)" || RUNNING_VERSIONS=""
# The rollback target: the running version (containers, then .env, then the VERSION file).
RUNNING_NOW="$(running_install_version .env VERSION)" || RUNNING_NOW=""
[ -z "$API_REPORTED" ] || RUNNING_NOW="$API_REPORTED"
[ -z "$RUNNING_NOW" ] || ROLLBACK_VERSION="$RUNNING_NOW"
# Continuing an interrupted upgrade: .env (and perhaps the API) already name the new version;
# the version to go back to is the one the marker recorded.
if [ "$RESUMING" -eq 1 ] && [[ "$MARKER_FROM" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    ROLLBACK_VERSION="$MARKER_FROM"
    PREV_VERSION="$MARKER_FROM"
fi

# Does this installation hold data? (A fresh install that never started has no database volume.)
INSTALL_HAS_DATA=0
compose_project_has_data "${COMPOSE_PROJECT_NAME:-}" && INSTALL_HAS_DATA=1

# upgrade_json_field <json> <key>: a flat field of the API's JSON answer (string or true/false),
# read with sed so that a host without python3 reads it too. Nothing when it is not there.
upgrade_json_field() {
    local flat value
    flat="$(printf '%s' "$1" | tr -d '\r\n')"
    value="$(printf '%s' "$flat" | sed -nE 's/.*"'"$2"'"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p')"
    [ -n "$value" ] || value="$(printf '%s' "$flat" | sed -nE 's/.*"'"$2"'"[[:space:]]*:[[:space:]]*(true|false|True|False|null|[0-9.]+).*/\1/p')"
    printf '%s' "$value"
}

# Step 0: Version compatibility validation. It fails closed: an answer that cannot be read is
# not taken as "compatible".
UPGRADE_STEP="validating the upgrade path"
info "Step 0/8 — Validating upgrade path compatibility..."
# The release's own rule for the oldest version it can be installed over (the running application answers from its
# own, older release below, so it cannot enforce this one). An answer that cannot be read is said, never taken as yes.
if [ "$RESUME_AFTER_CHANGE" -eq 0 ]; then
    upgrade_min_from_check "${INSTALLER_DIR}/images-manifest.json" "$NEW_VERSION" "$PREV_VERSION"
    case "$UPGRADE_MIN_FROM_STATE" in
        refused)
            fail "Upgrade path v${PREV_VERSION} → v${NEW_VERSION} is not supported: ${UPGRADE_MIN_FROM_MESSAGE}."
            fail "Aborting — no changes made."
            exit 1
            ;;
        unchecked)
            warn "The oldest version this release can be installed over was not checked: ${UPGRADE_MIN_FROM_MESSAGE}."
            ;;
        *)
            info "${UPGRADE_MIN_FROM_MESSAGE}."
            ;;
    esac
fi
COMPAT_RC=0
COMPAT_RAW=$(curl -s --connect-timeout 5 --max-time 30 -w '\n%{http_code}' -H "Authorization: Bearer ${API_KEY}" \
    "${API_URL}/api/platform/upgrade/validate?from_version=${PREV_VERSION}&to_version=${NEW_VERSION}" \
    2>/dev/null) || COMPAT_RC=$?
COMPAT_CODE=$(printf '%s\n' "$COMPAT_RAW" | tail -n 1)
COMPAT=$(printf '%s\n' "$COMPAT_RAW" | sed '$d')
if ! [[ "$COMPAT_CODE" =~ ^[0-9][0-9][0-9]$ ]]; then
    # No status line (an answer that ended without one): read whatever came as the body.
    COMPAT="$COMPAT_RAW"
    COMPAT_CODE=""
    [ -z "$COMPAT" ] || COMPAT_CODE="200"
fi
IS_COMPAT="$(upgrade_json_field "$COMPAT" compatible)"
ALREADY_UP_TO_DATE="$(upgrade_json_field "$COMPAT" already_up_to_date)"
COMPAT_REASON="$(upgrade_json_field "$COMPAT" reason)"
MIGRATION_REQ="$(upgrade_json_field "$COMPAT" migration_required)"
[ -n "$ALREADY_UP_TO_DATE" ] || ALREADY_UP_TO_DATE=false
[ -n "$MIGRATION_REQ" ] || MIGRATION_REQ=false
COMPAT_SKIPPED=""
case "$COMPAT_CODE" in
    2??) ;;
    401|403)
        # Once a second workspace exists the install key is refused outside the health and system endpoints.
        COMPAT_SKIPPED="the install key is not accepted for this check (HTTP ${COMPAT_CODE}): this installation has more than one workspace"
        ;;
    *)
        IS_COMPAT=""
        ;;
esac
if [ -z "$COMPAT_SKIPPED" ] && [ -z "$IS_COMPAT" ]; then
    if [ "$RESUME_AFTER_CHANGE" -eq 1 ]; then
        COMPAT_SKIPPED="it was checked when the interrupted upgrade started, and the application is not answering now"
    elif [ "$SKIP_COMPAT" = "1" ]; then
        COMPAT_SKIPPED="--skip-compat-check was given"
    elif [ "$INSTALL_HAS_DATA" -eq 0 ]; then
        COMPAT_SKIPPED="this installation has no data yet (it never started)"
    else
        fail "The upgrade path v${PREV_VERSION} → v${NEW_VERSION} could not be checked: the application at ${API_URL} did not give a readable answer (curl exit ${COMPAT_RC}, HTTP ${COMPAT_CODE:-none}). Nothing was changed."
        fail "Start ${BRAND_NAME} (docker compose up -d), wait until it answers, and run the upgrade again. To upgrade without this check, add --skip-compat-check."
        exit 1
    fi
fi
if [ -n "$COMPAT_SKIPPED" ]; then
    warn "The upgrade path was not checked: ${COMPAT_SKIPPED}."
    IS_COMPAT=true
    COMPAT_REASON="not checked"
fi

# The API says "already up to date" when its own version equals the target. The services must
# run that version too: an image tagged latest, or another version, means the upgrade was
# never completed.
if { [ "$ALREADY_UP_TO_DATE" = "True" ] || [ "$ALREADY_UP_TO_DATE" = "true" ]; } \
    && [ "$(service_images_at_version "$NEW_VERSION")" = "no" ]; then
    warn "The API reports v${NEW_VERSION}, but a core service does not run the v${NEW_VERSION} image. Completing the upgrade so that every service does."
    ALREADY_UP_TO_DATE=false
fi
if [ "$ALREADY_UP_TO_DATE" = "True" ] || [ "$ALREADY_UP_TO_DATE" = "true" ]; then
    # Real bug fixed: this used to fall into the same alarming fail/abort
    # path as a genuine rejected downgrade. It's a harmless no-op, not a
    # failure -- exit 0 cleanly (the ERR trap only fires on a non-zero
    # exit, so a real rollback is never triggered here; nothing was
    # started yet anyway).
    success "You are already running v${NEW_VERSION} — nothing to upgrade."
    refresh_wsl_host_gateway
    if [ "$RESUMING" -eq 1 ]; then
        # The interrupted upgrade had in fact completed: record it and remove what it left behind.
        printf '%s' "$NEW_VERSION" > VERSION
        rm -f .upgrade_pre_revision
        upgrade_marker_clear
    fi
    exit 0
fi
if [ "$IS_COMPAT" = "False" ] || [ "$IS_COMPAT" = "false" ]; then
    fail "Upgrade path v${PREV_VERSION} → v${NEW_VERSION} is not supported."
    fail "Reason: ${COMPAT_REASON}"
    fail "Aborting — no changes made."
    exit 1
fi
success "Upgrade path validated: ${COMPAT_REASON}"
[ -n "$MIGRATION_REQ" ] && [ "$MIGRATION_REQ" != "false" ] && [ "$MIGRATION_REQ" != "False" ] && \
    info "Database migration required for this release."

# Step 1: Verify current state
UPGRADE_STEP="verifying the current system health"
info "Step 1/8 — Verifying current system health..."
PRE_CODE=$(curl -s --connect-timeout 5 --max-time 30 -o /dev/null -w '%{http_code}' -H "Authorization: Bearer ${API_KEY}" "${API_URL}/api/platform/diagnostics" 2>/dev/null) || PRE_CODE=""
case "$PRE_CODE" in
    2??) success "Pre-upgrade check complete." ;;
    401|403) warn "The pre-upgrade diagnostics cannot be read with the install key (HTTP ${PRE_CODE}): this installation has more than one workspace. Proceeding." ;;
    *) warn "System health check failed before upgrade. Proceeding with caution." ;;
esac

# Step 2: Create the safety checkpoint
# First choice: a recovery point (sealed with the owner's recovery key, stored off this machine) taken
# in the running api by scripts/pre_change_point.py. Exit 0 = taken, 3 = protection not set up yet
# (fall back to the local backup below, saying so), anything else = stop: nothing has been changed.
# Fallback: the Backup Center job runs inside the request and ends "completed" or "failed";
# a job still "running" is polled. A running installation whose backup cannot be
# made is not upgraded (it would have no way back for its data) unless the
# operator passed --skip-backup. An API that is not running at all (a fresh
# install that never started) has no data to back up.
UPGRADE_STEP="creating the backup checkpoint"
info "Step 2/8 — Creating backup checkpoint..."
# From here on an interruption is recorded (lib/upgrade-marker.sh), so the next run can explain it.
if [ "$RESUMING" -eq 1 ]; then
    upgrade_marker_write "$ROLLBACK_VERSION" "$NEW_VERSION" "$MARKER_STEP" "$MARKER_RP" "$MARKER_STARTED"
else
    upgrade_marker_write "$ROLLBACK_VERSION" "$NEW_VERSION" backup ""
fi
backup_json_field() {
    printf '%s' "$1" | sed -n 's/.*"'"$2"'"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1
}
BACKUP_FAILURE=""
LEGACY_BACKUP=0
if [ "$RESUME_AFTER_CHANGE" -eq 1 ]; then
    # The services were already changed by the interrupted run: a copy taken now would hold a half-upgraded
    # database. The safety copy that run took before it changed anything is the one to keep.
    if [ -n "$MARKER_RP" ]; then
        info "The safety recovery point taken before the interrupted upgrade is kept: ${MARKER_RP}."
    elif [ -s .upgrade_backup_id ]; then
        info "The safety backup taken before the interrupted upgrade is kept: $(head -n 1 .upgrade_backup_id | tr -d '[:space:]')."
    elif [ -s "$UPGRADE_DUMP_NOTE" ]; then
        info "The database copy taken before the interrupted upgrade is kept: $(head -n 1 "$UPGRADE_DUMP_NOTE" | tr -d '\r')."
    else
        warn "The interrupted upgrade recorded no safety copy, and none can be taken now (the services are part-way through the upgrade). Continuing as you chose."
    fi
elif [ "$SKIP_BACKUP" = "1" ]; then
    rm -f .upgrade_backup_id .upgrade_recovery_point_id "$UPGRADE_DUMP_NOTE"
    warn "Pre-upgrade backup skipped (--skip-backup). There is no backup to restore if the upgrade needs to be undone."
else
    rm -f .upgrade_backup_id .upgrade_recovery_point_id "$UPGRADE_DUMP_NOTE"
    API_REACHABLE=1
    API_PROBE_RC=0
    curl -s -o /dev/null --connect-timeout 5 --max-time 10 "${API_URL}/api/health" || API_PROBE_RC=$?
    # curl exit 7 (could not connect) and 28 (timed out) mean no API is listening.
    if [ "$API_PROBE_RC" = "7" ] || [ "$API_PROBE_RC" = "28" ]; then API_REACHABLE=0; fi
    if [ "$API_REACHABLE" = "0" ] && [ "$INSTALL_HAS_DATA" -eq 1 ]; then
        # Fail closed: an application that does not answer is not an installation without data.
        fail "The application is not answering at ${API_URL}, but this installation holds data (its database volume ${COMPOSE_PROJECT_NAME}_pgdata exists). A safety copy can only be taken while the application runs, so nothing was changed."
        fail "Start ${BRAND_NAME} (docker compose up -d), wait until it answers, and run the upgrade again. To upgrade without a safety copy anyway, add --skip-backup."
        abort_before_changes
    elif [ "$API_REACHABLE" = "0" ]; then
        warn "The API is not running, so there is no data to back up — this installation has no database yet. Continuing without a pre-upgrade backup."
    else
        LEGACY_BACKUP=1
        if ! take_pre_change_point upgrade; then
            fail "The pre-upgrade recovery point could not be taken: ${PRE_CHANGE_MESSAGE}"
            fail "Nothing was changed. Check Backup Center > Recovery (the destination, the recovery key), or run the upgrade again with --skip-backup to continue without a safety copy."
            abort_before_changes
        fi
        case "$PRE_CHANGE_STATUS" in
            taken)
                LEGACY_BACKUP=0
                success "Recovery point taken before the upgrade: ${PRE_CHANGE_POINT_ID:-recorded in the Backup Center}"
                if [ -n "$PRE_CHANGE_POINT_ID" ]; then
                    echo "$PRE_CHANGE_POINT_ID" > .upgrade_recovery_point_id
                    chmod 600 .upgrade_recovery_point_id 2>/dev/null || true
                    upgrade_marker_set_recovery_point "$PRE_CHANGE_POINT_ID"
                fi
                ;;
            not_set_up)
                warn "Protection against losing this machine is not set up yet (Backup Center > Recovery), so this upgrade takes the older local pre-upgrade backup instead. Set protection up after the upgrade."
                ;;
            unavailable)
                warn "The version running now predates recovery points, so this upgrade takes the older local pre-upgrade backup instead."
                ;;
            api_down)
                warn "The api container is not running properly, so NO recovery point could be taken; this upgrade tries the older local pre-upgrade backup instead and stops if that cannot be made."
                ;;
        esac
    fi
    if [ "$LEGACY_BACKUP" = "1" ]; then
        BACKUP_RC=0
        BACKUP_RAW=$(curl -s --connect-timeout 5 --max-time 3700 -w '\n%{http_code}' -X POST -H "Authorization: Bearer ${API_KEY}" \
            -H "Content-Type: application/json" -d '{"backup_type":"full"}' \
            "${API_URL}/api/backups/trigger" 2>/dev/null) || BACKUP_RC=$?
        BACKUP_CODE="$(printf '%s\n' "$BACKUP_RAW" | tail -n 1 | tr -d '[:space:]')"
        BACKUP_RESP="$(printf '%s\n' "$BACKUP_RAW" | sed '$d')"
        BACKUP_ID=""
        BACKUP_STATUS=""
        BACKUP_TAKE_DUMP=0
        if upgrade_backup_refusal_allows_dump "$BACKUP_RC" "$BACKUP_CODE"; then
            BACKUP_TAKE_DUMP=1
        elif [ "$BACKUP_RC" != "0" ]; then
            BACKUP_FAILURE="the backup request did not finish (curl exit ${BACKUP_RC})"
        elif ! [[ "$BACKUP_CODE" =~ ^2[0-9][0-9]$ ]]; then
            BACKUP_FAILURE="the Backup Center answered the backup request with HTTP ${BACKUP_CODE:-000}"
        else
            BACKUP_ID="$(backup_json_field "$BACKUP_RESP" id)"
            BACKUP_STATUS="$(backup_json_field "$BACKUP_RESP" status)"
            [ -n "$BACKUP_ID" ] || BACKUP_FAILURE="the Backup Center did not return a backup id"
        fi
        if [ "$BACKUP_TAKE_DUMP" = "1" ]; then
            # The Backup Center did not accept the installer's request (an installation with more than one workspace
            # accepts backups only from a signed-in owner; an older version may not have the route): the upgrade writes
            # a plain database copy into the backup folder itself, as rollback.sh does before a rollback.
            if [ "$BACKUP_RC" = "7" ]; then
                info "The Backup Center did not answer, so the installer takes a copy of the database itself."
            else
                info "The Backup Center did not accept the installer's backup request (HTTP ${BACKUP_CODE}; an installation with more than one workspace accepts backups only from a signed-in owner), so the installer takes a copy of the database itself."
            fi
            if ! take_upgrade_dump "$ROLLBACK_VERSION" "$NEW_VERSION"; then
                fail "The pre-upgrade backup could not be created: ${UPGRADE_DUMP_PROBLEM}."
                fail "Nothing was changed. To upgrade without a safety copy anyway, add --skip-backup."
                abort_before_changes
            fi
            success "Database copy written before the upgrade: ${UPGRADE_DUMP_FILE} ($(upgrade_dump_size "$UPGRADE_DUMP_FILE"))"
            WINDOWS_DUMP_PATH="$(_upgrade_dump_windows_path "$UPGRADE_DUMP_FILE" || true)"
            [ -z "$WINDOWS_DUMP_PATH" ] || echo "  On Windows this file is: ${WINDOWS_DUMP_PATH}"
            echo "  It holds the database only (your stored files are not changed by an upgrade). $(upgrade_dump_restore_hint "$UPGRADE_DUMP_FILE")"
            echo "  To keep copies off this machine as well, set up protection in Backup Center > Recovery after the upgrade."
        else
            POLL_TRIES=0
            # The Backup Center queues the job ("pending") and a worker runs it ("running"):
            # both mean "not finished yet".
            while [ -z "$BACKUP_FAILURE" ] && { [ "$BACKUP_STATUS" = "pending" ] || [ "$BACKUP_STATUS" = "running" ]; } && [ "$POLL_TRIES" -lt 120 ]; do
                sleep 5
                POLL_TRIES=$((POLL_TRIES + 1))
                POLL_RESP=$(curl -sf --connect-timeout 5 --max-time 30 -H "Authorization: Bearer ${API_KEY}" \
                    "${API_URL}/api/backups/${BACKUP_ID}" 2>/dev/null) || POLL_RESP=""
                [ -z "$POLL_RESP" ] || BACKUP_STATUS="$(backup_json_field "$POLL_RESP" status)"
            done
            if [ -z "$BACKUP_FAILURE" ] && [ "$BACKUP_STATUS" != "completed" ]; then
                BACKUP_FAILURE="the backup finished with status '${BACKUP_STATUS:-unknown}'"
            fi
            if [ -n "$BACKUP_FAILURE" ]; then
                fail "The pre-upgrade backup could not be created: ${BACKUP_FAILURE}."
                fail "Nothing was changed. Check the Backup Center (the backup folder must have free space), then run the upgrade again, or run it with --skip-backup to continue without a backup."
                abort_before_changes
            fi
            success "Backup created: ${BACKUP_ID}"
            echo "$BACKUP_ID" > .upgrade_backup_id
            chmod 600 .upgrade_backup_id 2>/dev/null || true
        fi
    fi
fi

# Step 3: Check disk space, then pull new images
info "Step 3/8 — Pulling v${NEW_VERSION} images..."
[ "$RESUME_AFTER_CHANGE" -eq 1 ] || upgrade_marker_set_step downloading
# Decide about the Android image first: it counts towards the space needed.
android_plan "$NEW_VERSION" "$WITH_ANDROID"
ANDROID_PULL_PLANNED=0
[ "$ANDROID_PLAN" = "pull" ] && ANDROID_PULL_PLANNED=1
UPGRADE_STEP="checking the free disk space"
if ! disk_preflight_check "$NEW_VERSION" "$ANDROID_PULL_PLANNED" "$FORCE"; then
    fail "$DISK_FAIL_MESSAGE"
    abort_before_changes
fi
UPGRADE_STEP="downloading the v${NEW_VERSION} images"
ensure_env_keys .env "${_KNOWN_ENV_KEYS[@]}"
# Keys an earlier installer wrote as a blank placeholder (LICENSE_PUBLIC_KEY)
# get the shipped default; a key with any value, including an operator
# override, is never changed.
fill_blank_env_keys .env "${_FILL_IF_BLANK_ENV_KEYS[@]}"

# Backfills real generated secrets for the handful of keys above that can
# only ever be added with a blank default (POSTGRES_APP_PASSWORD,
# SANDBOX_EXECUTOR_INTERNAL_TOKEN, DOC_RENDERER_INTERNAL_TOKEN, PLAYWRIGHT_MCP_TOKEN,
# DATA_GATEWAY_INTERNAL_TOKEN) -- see
# repair_env_secrets in ensure-env-keys.sh for the full rationale. It also
# replaces a CREDENTIAL_ENCRYPTION_KEY that is not a valid Fernet key (older
# Windows and web installers generated one; the API will not start with it) and
# never touches a valid key. It also corrects the values the API refuses to
# start with (LICENSE_MODE=dev from an older template, DISABLE_AUTH=true, a
# JWT_SECRET_KEY or EREZAGENT_API_KEY under 32 characters or a placeholder): see
# repair_env_startup_guards.
# The three default passwords of the database, Redis and Grafana are NOT rotated here: that changes running services,
# so it waits until the services are stopped (Step 4), after the point of no return, and this step stays untouched
# until then.
EREZAGENT_SKIP_LIVE_ROTATION=1 repair_env_secrets .env
# The repair may have replaced a weak EREZAGENT_API_KEY: the diagnostics step below
# must send the key the new containers will hold, not the one read at the top.
API_KEY="$(rollback_env_value .env EREZAGENT_API_KEY "")"

# EREZAGENT_VERSION in .env still names the running version: it is only
# rewritten at the point of no return below, so a download that fails leaves
# .env pointing at the version that is running. The environment variable on
# this one command takes precedence over .env.
# A dropped connection is retried with a growing pause; a full disk is not (lib/pull-images.sh).
if ! pull_images_with_retry "${NEW_VERSION}"; then
    fail "Could not download the v${NEW_VERSION} images (see the Docker message above). ${PULL_FAIL_MESSAGE}"
    abort_before_changes
fi
success "Images pulled."

# The images just downloaded must be the ones the build server built for this release (the signed build
# list), before this upgrade trusts and runs them -- see lib/verify-image-signatures.sh.
UPGRADE_STEP="verifying the image signatures"
[ "$RESUME_AFTER_CHANGE" -eq 1 ] || upgrade_marker_set_step verifying
verify_pulled_images "${NEW_VERSION}" \
    || { fail "The downloaded images could not be verified (see the lines above), so the upgrade stopped before anything was started from them. Do not bypass this check."; upgrade_failed; }

# The optional Android build image (see lib/android-image.sh): downloaded only
# when it was asked for or is already in use here, and never when the local
# image already carries the release's toolchain. Never fatal.
android_image_step "$NEW_VERSION"

# Real host-capability probe, not a filesystem guess: this asks the Docker
# DAEMON itself whether /dev/kvm is passable to a container -- the exact
# same check sandbox_manager.py::_check_kvm_device_available() makes at
# real build time. Purely informational -- never blocks the upgrade.
if docker run --rm --device /dev/kvm alpine:3.20 true >/dev/null 2>&1; then
    success "Hardware-accelerated Android emulation available (/dev/kvm detected)."
else
    warn "/dev/kvm not available on this host -- Android builds will still work, but emulator verification will run in slower software-rendering mode."
fi

# The install-state mirror (read-only copy of the host files recovery points carry) must exist before the
# new containers mount it.
write_install_state_mirror "$INSTALLER_DIR" "${ROLLBACK_VERSION}"

# Step 4: Stop services (keep DB + Redis running)
# From here on the running installation is changed: a failure rolls back.
ORIGINAL_ENV_VERSION="$(rollback_env_value .env EREZAGENT_VERSION "")"
# Set first: a stop while the file is being written also puts the running version back (undo_pre_change_effects).
ENV_VERSION_SWITCHED=true
set_env_value .env EREZAGENT_VERSION "${NEW_VERSION}"
harden_env_permissions .env
# The new images only start if compose resolves them: an .env without this line used to fall
# back to the "latest" tag (the images were pulled, the old ones kept running), and a tag
# pinned in docker-compose.yml or an override file does the same. Stop here, before anything is
# stopped, when that is the case.
if ! compose_resolves_version "${NEW_VERSION}"; then
    UPGRADE_STEP="checking which image version docker compose will start"
    fail "docker compose does not resolve the ${BRAND_NAME} images to v${NEW_VERSION} even though EREZAGENT_VERSION=${NEW_VERSION} is set in .env. A shell variable named EREZAGENT_VERSION, or an image tag written into docker-compose.yml or a docker-compose.override.yml, takes precedence. Run 'docker compose config | grep erezagent-api' to see which tag it uses."
    # Nothing was stopped: .env goes back to the version that is running.
    [ -z "$ORIGINAL_ENV_VERSION" ] || set_env_value .env EREZAGENT_VERSION "${ORIGINAL_ENV_VERSION}"
    abort_before_changes
fi
# docker-compose.yml and ./infrastructure as they are now (the services still run on them), so a rollback can put them
# back; and, before the point of no return, whether this upgrade holds a database change a rollback cannot undo.
if [ "$RESUME_AFTER_CHANGE" -eq 0 ]; then
    save_pre_upgrade_files "${ROLLBACK_VERSION}" "${NEW_VERSION}"
    ONEWAY_FILE="${INSTALLER_DIR}/irreversible-migrations.json"
    if [ "$(semver_cmp "$INSTALLER_SCRIPT_VERSION" "$NEW_VERSION")" -lt 0 ]; then
        info "This installer folder is older than v${NEW_VERSION}, so it is not known whether the upgrade holds one-way database changes. The safety copy of Step 2 is the way back if anything cannot be undone."
    else
        EARLY_REVISION="$(alembic_current_revision)"
        ONEWAY_RC=0
        ONEWAY_REVS=""
        if [ -n "$EARLY_REVISION" ]; then
            ONEWAY_REVS="$(irreversible_migrations_between "$ONEWAY_FILE" "$EARLY_REVISION" "$(manifest_field "$ONEWAY_FILE" head)")" || ONEWAY_RC=$?
        else
            ONEWAY_RC=3
        fi
        HAS_SAFETY_COPY=0
        { [ -s .upgrade_recovery_point_id ] || [ -s .upgrade_backup_id ] || [ -s "$UPGRADE_DUMP_NOTE" ]; } && HAS_SAFETY_COPY=1
        if [ "$ONEWAY_RC" -eq 0 ] && [ -n "$ONEWAY_REVS" ]; then
            oneway_upgrade_notice "$ONEWAY_REVS" "$HAS_SAFETY_COPY"
        elif [ "$ONEWAY_RC" -ne 0 ] && [ "$INSTALL_HAS_DATA" -eq 1 ]; then
            info "It is not known whether this upgrade holds one-way database changes (the current database revision or the list could not be read). $([ "$HAS_SAFETY_COPY" = "1" ] && echo 'The safety copy of Step 2 is the way back if anything cannot be undone.' || echo 'No safety copy was taken for this upgrade.')"
        fi
    fi
fi
# The marker names this step BEFORE anything is stopped: an interruption from here on is
# reported as "services may have been changed".
upgrade_marker_set_step stopping_services
POINT_OF_NO_RETURN=true
UPGRADE_STEP="stopping the application services"
info "Step 4/8 — Stopping application services..."
docker compose stop api worker connector_service security_service frontend
# A licence pasted into the UI of v4.88 or earlier lives only in the api
# container's writable layer, which the `rm -f` below deletes. Copy it out first;
# Step 6 puts it on the licence volume (see lib/migrate-volumes.sh).
PASTED_LICENSE_FILE="$(capture_pasted_license docker-compose.yml .env)"
# Every service in docker-compose.yml has an explicit, fixed container_name
# (erezagent_api, erezagent_worker, ...). `stop` leaves the stopped container
# -- and its network endpoint under that fixed name -- in place. Real bug
# found live on a customer upgrade: the Step 5 `docker compose run` (which
# must attach to the network under the same "api" service identity) and the
# Step 6 `docker compose up -d` recreate can then fail with a container-name/
# network-endpoint conflict against that still-present stopped container.
# Removing it now (image/data are unaffected -- only the container object
# goes away) guarantees Step 5/6 always start from a clean slate.
docker compose rm -f api worker connector_service security_service frontend
success "Services stopped."
# The default database, Redis and Grafana passwords are replaced now that the services that use them are stopped
# (see Step 3): a failure from here on rolls back like any other.
rotate_default_passwords .env

# Step 5: Run migrations
info "Step 5/8 — Running database migrations..."
UPGRADE_STEP="updating the database"
upgrade_marker_set_step migrating
# The revision before this upgrade is kept in .upgrade_pre_revision, so that continuing an
# interrupted upgrade still rolls the schema back to the right place if it then fails.
if [ "$RESUMING" -eq 1 ] && [ -s .upgrade_pre_revision ]; then
    PRE_UPGRADE_REVISION="$(head -n 1 .upgrade_pre_revision | tr -d '[:space:]')"
else
    PRE_UPGRADE_REVISION="$(alembic_current_revision)"
    if [ -n "$PRE_UPGRADE_REVISION" ]; then
        echo "$PRE_UPGRADE_REVISION" > .upgrade_pre_revision
        chmod 600 .upgrade_pre_revision 2>/dev/null || true
    fi
fi
MIGRATION_STARTED=true
docker compose run --rm --no-deps api alembic upgrade head
success "Migrations complete."

# Step 6: Start services
info "Step 6/8 — Starting updated services..."
UPGRADE_STEP="starting the new version"
upgrade_marker_set_step starting
align_vault_mount docker-compose.yml "${NEW_VERSION}"
info "Checking for legacy data volumes..."
migrate_legacy_volumes docker-compose.yml
info "Checking application data volume ownership..."
fix_data_volume_ownership docker-compose.yml
restore_pasted_license docker-compose.yml "${PASTED_LICENSE_FILE:-}"
# The configuration files docker-compose.yml mounts from ./infrastructure must be
# the ones of this release (see lib/infrastructure-files.sh): a copy of an earlier
# release is replaced (kept under infrastructure.backup-<timestamp>/ first); a file you
# changed is kept and this release's copy is written next to it as <file>.new. Not fatal.
info "Checking the infrastructure configuration files..."
refresh_infrastructure_files "$INSTALLER_DIR" infrastructure
# --force-recreate, scoped to the same 5 services Step 4 stopped -- belt-
# and-suspenders alongside the `rm -f` above, and deliberately NOT applied
# unscoped: an unscoped `--force-recreate` would also force-recreate db/
# redis/the observability stack, which this step's whole point is to leave
# untouched. Still followed by a bare `docker compose up -d` (no args) to
# bring up anything else the compose file defines that isn't already running.
if ! { docker compose up -d --force-recreate api worker connector_service security_service frontend \
    && docker compose up -d; }; then
    report_api_start_problem
    fail "docker compose up failed after the upgrade."
    rollback
fi
success "Services started."
# A container reads its configuration only when it starts: restart the ones whose
# files were just replaced.
restart_refreshed_infrastructure

# Step 7: Health check
# v4.32.0: real, live bug found (reported directly by the user, reproduced
# on two separate upgrades) -- this loop's 90-second budget (30 x 3s) was
# never revisited when v4.30.0 found and fixed the same root cause for
# docker-compose.yml's OWN Docker-level healthcheck (bumped its
# start_period from 10s to 30s after reproducing live that a cold-started
# api container under real resource contention can take "well over 90s"
# to become healthy -- see that healthcheck's own comment). This script's
# independent, hardcoded 90s cap was left exactly as tight as before, so
# it kept printing a premature "API did not become healthy" failure and
# (via the two real bugs below) rolling back an upgrade that would have
# finished starting up moments later. Raised to a 5-minute budget,
# matching the K8s chart's own startupProbe (30 x 10s = 5 min,
# values.yaml's api.startupProbe) for the same real-world cold-start case.
#
# `fail()` only echoes, and a plain `exit 1` does not fire the ERR trap
# either, so both checks below call rollback directly: it restores the previous
# version, reverts the schema and ends the script with a non-zero status.
info "Step 7/8 — Waiting for API health..."
UPGRADE_STEP="waiting for the new version to answer"
upgrade_marker_set_step health_check
API_HEALTHY=false
# Test hook of the real-Docker upgrade drill (tools/upgrade_drill.py), inert unless EREZAGENT_UPGRADE_FAULT is exactly
# "health": the wait is then reported as failed without waiting, so the automatic rollback runs after the point of
# no return. It is not a customer option and is not documented for customers.
if [ "${EREZAGENT_UPGRADE_FAULT:-}" = "health" ]; then
    warn "EREZAGENT_UPGRADE_FAULT=health is set: this run reports the API health wait as failed ON PURPOSE to test the automatic rollback. Unset it on a real installation."
else
    for i in $(seq 1 60); do
        if curl -sf --connect-timeout 5 --max-time 10 "${API_URL}/api/health" >/dev/null 2>&1; then
            API_HEALTHY=true
            break
        fi
        sleep 5
    done
fi
if [ "$API_HEALTHY" = true ]; then
    success "API healthy."
else
    report_api_start_problem
    fail "API did not become healthy in 5 minutes."
    rollback
fi

# The API being up says nothing about the other containers: wait until every
# core service is running and (where it has a healthcheck) healthy before the
# upgrade is declared good. Observability containers are reported, not required.
wait_for_compose_services 300 \
    || { fail "Not every service started after the upgrade."; rollback; }

# Healthy is not enough: the services must run the version that was just downloaded.
VERSION_PROBLEM="$(running_version_problem "$NEW_VERSION" "$API_URL")"
if [ -n "$VERSION_PROBLEM" ]; then
    fail "${VERSION_PROBLEM} The upgrade did not start v${NEW_VERSION}."
    rollback
fi
success "Every core service runs v${NEW_VERSION}."

# Step 8: Platform diagnostics -- retries with backoff instead of failing
# (and rolling back a perfectly good upgrade) on one unlucky sample taken
# right as the API starts responding, before background subsystems (worker
# connection, cache warmup, etc.) finish initializing.
#
# v4.32.0 fix #2: the retry loop above never actually had a chance to work.
# Every call in this script sent an "X-API-Key" header, but verify_api_key()
# (backend/api/deps.py) only ever reads "Authorization: Bearer <key>" (or the
# browser's HttpOnly cookie) -- "X-API-Key" is not read anywhere in the auth
# layer. Every one of these calls was silently 401ing on every attempt, so
# $OVERALL never left "unknown" and this step failed -- rolling back a
# perfectly good upgrade -- 100% of the time, not intermittently. Confirmed
# live: X-API-Key -> 401, Authorization: Bearer -> 200. The same wrong header
# also silently broke Step 0 (compatibility check), Step 1 (pre-upgrade
# health check), and, worse, Step 2 (backup checkpoint creation) -- all three
# are non-fatal-on-failure by design, so every upgrade run through this
# script had actually been proceeding without a real pre-upgrade backup.
# Fixed at all 4 call sites.
info "Step 8/8 — Running platform diagnostics..."
UPGRADE_STEP="running the final checks"
upgrade_marker_set_step diagnostics
# Once a second workspace exists, the install key is accepted only for the
# health and system endpoints (backend/api/services/static_key_policy.py), so
# diagnostics answers 401/403: that is "not checkable with the install key",
# not a failed upgrade. The health and core-service checks above have passed.
# A diagnostics answer that reports a failure, or an API that is unreachable,
# still rolls back.
OVERALL="unknown"
DIAG_SKIPPED=false
for i in $(seq 1 6); do
    DIAG_RAW=$(curl -s --connect-timeout 5 --max-time 30 -w '\n%{http_code}' -H "Authorization: Bearer ${API_KEY}" "${API_URL}/api/platform/diagnostics" 2>/dev/null) || DIAG_RAW=""
    DIAG_CODE=$(printf '%s\n' "$DIAG_RAW" | tail -n 1)
    DIAG=$(printf '%s\n' "$DIAG_RAW" | sed '$d')
    if [ "$DIAG_CODE" = "401" ] || [ "$DIAG_CODE" = "403" ]; then
        DIAG_SKIPPED=true
        break
    fi
    case "$DIAG_CODE" in 2??) ;; *) DIAG='{"overall":"unknown"}' ;; esac
    OVERALL=$(echo "$DIAG" | python3 -c "import sys,json; print(json.load(sys.stdin).get('overall','unknown'))" 2>/dev/null) || OVERALL=""
    # A host without a working python3 still reads the answer (the response is one flat JSON field).
    [ -n "$OVERALL" ] || OVERALL=$(echo "$DIAG" | sed -n 's/.*"overall"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)
    [ -n "$OVERALL" ] || OVERALL="unknown"
    [ "$OVERALL" = "ok" ] || [ "$OVERALL" = "warning" ] && break
    sleep 5
done
if [ "$DIAG_SKIPPED" = true ]; then
    warn "Platform diagnostics could not be run with the install key (HTTP ${DIAG_CODE}): this installation has more than one workspace. The API and every core service are healthy; open System Health in the app to review the diagnostics."
elif [ "$OVERALL" = "ok" ] || [ "$OVERALL" = "warning" ]; then
    success "Diagnostics: ${OVERALL}"
else
    fail "Diagnostics returned: ${OVERALL} — triggering rollback."
    rollback
fi

# Update VERSION file: exactly the bytes of the release's own VERSION file (the version and nothing after it), so the
# file an upgrade leaves is the same file a new installation of this release has.
upgrade_marker_set_step finishing
printf '%s' "$NEW_VERSION" > VERSION
# The safety copy of this upgrade stays recorded (.last_upgrade_backup_id /
# .last_upgrade_recovery_point_id) for a later manual rollback; the in-progress records go.
[ ! -s .upgrade_backup_id ] || { mv -f .upgrade_backup_id .last_upgrade_backup_id; chmod 600 .last_upgrade_backup_id 2>/dev/null || true; }
[ ! -s .upgrade_recovery_point_id ] || { mv -f .upgrade_recovery_point_id .last_upgrade_recovery_point_id; chmod 600 .last_upgrade_recovery_point_id 2>/dev/null || true; }
[ ! -s "$UPGRADE_DUMP_NOTE" ] || { mv -f "$UPGRADE_DUMP_NOTE" "$LAST_UPGRADE_DUMP_NOTE"; chmod 600 "$LAST_UPGRADE_DUMP_NOTE" 2>/dev/null || true; }
rm -f .upgrade_backup_id .upgrade_recovery_point_id .upgrade_pre_revision "$UPGRADE_DUMP_NOTE"
[ ! -s "$INSTALLER_BACKUP_NOTE" ] || mv -f "$INSTALLER_BACKUP_NOTE" "$LAST_INSTALLER_BACKUP_NOTE"
# An activation code the application has already used is taken out of .env (and of the .env copies beside it).
if activation_code_held .env && clear_used_activation_code .env; then
    info "The activation code in .env was used earlier and has been removed."
fi
write_install_state_mirror "$INSTALLER_DIR" "${NEW_VERSION}"
upgrade_marker_clear

echo ""
success "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
success "  ${BRAND_NAME} upgraded to v${NEW_VERSION} successfully!"
success "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
android_summary
info "$(host_boot_readiness_line docker-compose.yml)"
LOCAL_AI_NOTE="$(local_ai_note .env)" || LOCAL_AI_NOTE=""
if [ -n "$LOCAL_AI_NOTE" ]; then warn "$LOCAL_AI_NOTE"; fi

# The upgrade succeeded: from here on nothing may roll it back. Removing the
# images of older versions is the last step and never fails the upgrade.
trap - ERR
refresh_wsl_host_gateway
if [ "$NO_PRUNE" = "1" ]; then
    info "Old images were kept (--no-prune). Remove them later to free disk space; the current and the previous version are the ones worth keeping."
else
    # RUNNING_VERSIONS is a list of plain x.y.z versions, split on purpose.
    # shellcheck disable=SC2086
    prune_superseded_images "$NEW_VERSION" "$PREV_VERSION" "$ANDROID_PREVIOUS_ID" $RUNNING_VERSIONS || warn "Cleaning up old images failed (the upgrade itself is complete)."
fi
