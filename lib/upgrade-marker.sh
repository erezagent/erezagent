#!/usr/bin/env bash
##############################################################################
# upgrade-marker.sh -- the "upgrade in progress" marker and keeping the machine
# awake while an upgrade runs.
#
# An upgrade that is interrupted (Ctrl-C, a closed window, a restart, a power
# cut, a laptop going to sleep) used to leave no trace: the next run had no way
# to say what state the installation was in. Every upgrade now writes
#
#   install-state/upgrade-in-progress.json
#
# before the point of no return and keeps its "step" current. It is removed when
# the upgrade succeeds or a rollback completes. The same file is written by the
# PowerShell scripts (upgrade.ps1), so the contract is fixed:
#
#   {"schema":1,"from_version":"x","to_version":"y","started_at":"ISO8601Z",
#    "step":"<name>","recovery_point_id":"<id or empty>","host":"<hostname>"}
#
# Step names (shared with upgrade.ps1). Before the point of no return (the
# running services are untouched): preparing, backup, downloading, verifying.
# From the point of no return on: stopping_services, migrating, starting,
# health_check, diagnostics, finishing, rolling_back, rollback_failed. A step name
# this file does not know counts as "services may have been changed".
#
# A leftover marker is found by the next run of upgrade.sh, install.sh, rollback.sh
# or start.sh, which says in plain words what state the installation may be in and
# offers three choices: continue the same upgrade, roll back, or stop.
#
# The folder is the install-state mirror (mounted read-only into the containers);
# the marker holds no secret.
#
# bash 3.2 compatible (macOS). Requires: info(), warn() from the sourcing script.
##############################################################################
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/brand.sh"
# shellcheck source=brand.sh
if [ -z "${BRAND_LOADED:-}" ] && [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib

UPGRADE_MARKER_FILE="${UPGRADE_MARKER_FILE:-install-state/upgrade-in-progress.json}"
UPGRADE_MARKER_PRE_CHANGE_STEPS=" preparing backup downloading verifying "

MARKER_SCHEMA=""
MARKER_FROM=""
MARKER_TO=""
MARKER_STARTED=""
MARKER_STEP=""
MARKER_RP=""
MARKER_HOST=""
UPGRADE_MARKER_CHOICE=""

_marker_json_escape() {
    printf '%s' "$1" | LC_ALL=C tr -d '\000-\037' | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'
}

marker_hostname() {
    local h=""
    h="$(hostname 2>/dev/null)" || h=""
    [ -n "$h" ] || h="$(uname -n 2>/dev/null)" || h=""
    printf '%s' "$h"
}

marker_now_utc() {
    date -u +%Y-%m-%dT%H:%M:%SZ
}

# upgrade_marker_write <from> <to> <step> [recovery_point_id] [started_at]
upgrade_marker_write() {
    local from="$1" to="$2" step="$3" rp="${4:-}" started="${5:-}" dir tmp
    [ -n "$started" ] || started="$(marker_now_utc)"
    dir="$(dirname "$UPGRADE_MARKER_FILE")"
    mkdir -p "$dir" 2>/dev/null || { warn "The upgrade progress file could not be written in ${dir} (continuing)."; return 0; }
    chmod 755 "$dir" 2>/dev/null || true
    tmp="${UPGRADE_MARKER_FILE}.tmp.$$"
    {
        printf '{\n'
        printf '  "schema": 1,\n'
        printf '  "from_version": "%s",\n' "$(_marker_json_escape "$from")"
        printf '  "to_version": "%s",\n' "$(_marker_json_escape "$to")"
        printf '  "started_at": "%s",\n' "$(_marker_json_escape "$started")"
        printf '  "step": "%s",\n' "$(_marker_json_escape "$step")"
        printf '  "recovery_point_id": "%s",\n' "$(_marker_json_escape "$rp")"
        printf '  "host": "%s"\n' "$(_marker_json_escape "$(marker_hostname)")"
        printf '}\n'
    } > "$tmp" 2>/dev/null && mv -f "$tmp" "$UPGRADE_MARKER_FILE" 2>/dev/null \
        || { rm -f "$tmp" 2>/dev/null; warn "The upgrade progress file could not be written (continuing)."; return 0; }
    chmod 644 "$UPGRADE_MARKER_FILE" 2>/dev/null || true
    MARKER_SCHEMA=1; MARKER_FROM="$from"; MARKER_TO="$to"; MARKER_STARTED="$started"
    MARKER_STEP="$step"; MARKER_RP="$rp"; MARKER_HOST="$(marker_hostname)"
    return 0
}

# upgrade_marker_set_step <step>: rewrites the marker with a new step (no-op when there is none).
upgrade_marker_set_step() {
    [ -f "$UPGRADE_MARKER_FILE" ] || return 0
    upgrade_marker_read >/dev/null 2>&1 || return 0
    upgrade_marker_write "$MARKER_FROM" "$MARKER_TO" "$1" "$MARKER_RP" "$MARKER_STARTED"
}

# upgrade_marker_set_recovery_point <id>
upgrade_marker_set_recovery_point() {
    [ -f "$UPGRADE_MARKER_FILE" ] || return 0
    upgrade_marker_read >/dev/null 2>&1 || return 0
    upgrade_marker_write "$MARKER_FROM" "$MARKER_TO" "$MARKER_STEP" "$1" "$MARKER_STARTED"
}

upgrade_marker_clear() {
    rm -f "$UPGRADE_MARKER_FILE" "${UPGRADE_MARKER_FILE}".tmp.* 2>/dev/null || true
    return 0
}

_marker_field() {
    printf '%s' "$1" | sed -nE 's/.*"'"$2"'"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' | sed -e 's/\\"/"/g' -e 's/\\\\/\\/g'
}

# upgrade_marker_read: 1 = no marker, 2 = a marker that cannot be read, 0 = read (MARKER_* set).
upgrade_marker_read() {
    local content
    MARKER_SCHEMA=""; MARKER_FROM=""; MARKER_TO=""; MARKER_STARTED=""; MARKER_STEP=""; MARKER_RP=""; MARKER_HOST=""
    [ -f "$UPGRADE_MARKER_FILE" ] || return 1
    # One line, without carriage returns or a UTF-8 byte order mark (a PowerShell-written file may carry one).
    content="$(tr -d '\r\n' < "$UPGRADE_MARKER_FILE" 2>/dev/null | LC_ALL=C sed $'s/^\357\273\277//')" || content=""
    MARKER_SCHEMA="$(printf '%s' "$content" | sed -nE 's/.*"schema"[[:space:]]*:[[:space:]]*"?([0-9]+)"?.*/\1/p')"
    MARKER_FROM="$(_marker_field "$content" from_version)"
    MARKER_TO="$(_marker_field "$content" to_version)"
    MARKER_STARTED="$(_marker_field "$content" started_at)"
    MARKER_STEP="$(_marker_field "$content" step)"
    MARKER_RP="$(_marker_field "$content" recovery_point_id)"
    MARKER_HOST="$(_marker_field "$content" host)"
    if [ "$MARKER_SCHEMA" != "1" ] || [ -z "$MARKER_TO" ] || [ -z "$MARKER_STEP" ]; then
        return 2
    fi
    return 0
}

# upgrade_marker_step_before_change <step>: true for the steps before the point of no return.
upgrade_marker_step_before_change() {
    case "$UPGRADE_MARKER_PRE_CHANGE_STEPS" in *" ${1:-unknown} "*) return 0 ;; esac
    return 1
}

_marker_step_text() {
    case "$1" in
        preparing) echo "preparing" ;;
        backup) echo "taking the safety copy of your data" ;;
        downloading) echo "downloading the new version" ;;
        verifying) echo "checking the downloaded images" ;;
        stopping_services) echo "stopping the application services" ;;
        migrating) echo "updating the database" ;;
        starting) echo "starting the new version" ;;
        health_check) echo "waiting for the new version to answer" ;;
        diagnostics) echo "running the final checks" ;;
        finishing) echo "finishing" ;;
        rolling_back) echo "rolling back to the previous version" ;;
        rollback_failed) echo "rolling back (the rollback did not complete)" ;;
        *) echo "step '${1}'" ;;
    esac
}

# upgrade_marker_describe: prints, in plain words, what the leftover marker means.
upgrade_marker_describe() {
    local here
    here="$(marker_hostname)"
    echo ""
    warn "An earlier upgrade did not finish."
    echo "  It was an upgrade from v${MARKER_FROM:-unknown} to v${MARKER_TO}, started ${MARKER_STARTED:-at an unknown time} (UTC),"
    echo "  and it stopped while $(_marker_step_text "$MARKER_STEP")."
    if upgrade_marker_step_before_change "$MARKER_STEP"; then
        echo "  It stopped before your running services were changed, so v${MARKER_FROM:-unknown} should still be installed."
        echo "  Nothing needs to be undone."
    else
        echo "  Your installation may be part-way between the two versions: some services may be stopped, and the"
        echo "  database may already be partly updated to v${MARKER_TO}. Your data is still on this computer."
    fi
    if [ -n "$MARKER_RP" ]; then
        echo "  A safety recovery point was taken before the upgrade: ${MARKER_RP} (Backup Center > Recovery)."
    elif [ -s .upgrade_backup_id ]; then
        echo "  A safety backup was taken before the upgrade: $(head -n 1 .upgrade_backup_id | tr -d '[:space:]') (Backup Center)."
    fi
    if [ -n "$MARKER_HOST" ] && [ -n "$here" ] && [ "$MARKER_HOST" != "$here" ]; then
        echo "  Note: the upgrade was started on another computer (${MARKER_HOST})."
    fi
    echo ""
    echo "  What would you like to do?"
    echo "    1) Continue the same upgrade to v${MARKER_TO}"
    if [[ "${MARKER_FROM:-}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo "    2) Roll back to v${MARKER_FROM} (undoes the database changes of the upgrade and starts v${MARKER_FROM} again)"
    else
        echo "    2) Roll back (not available: the version that ran before the upgrade was not recorded)"
    fi
    echo "    3) Stop now and change nothing"
    echo ""
    return 0
}

# upgrade_marker_choose <interactive 0|1> <flag choice: continue|rollback|"">
# Sets UPGRADE_MARKER_CHOICE to continue, rollback or stop. Returns 1 when an
# unattended run has no explicit choice (the caller must stop, changing nothing).
upgrade_marker_choose() {
    local interactive="$1" flag="${2:-}" answer=""
    UPGRADE_MARKER_CHOICE=""
    if [ -n "$flag" ]; then
        UPGRADE_MARKER_CHOICE="$flag"
    elif [ "$interactive" = "1" ]; then
        read -rp "  Choose 1, 2 or 3 [3]: " answer || answer=""
        case "$answer" in
            1) UPGRADE_MARKER_CHOICE="continue" ;;
            2) UPGRADE_MARKER_CHOICE="rollback" ;;
            *) UPGRADE_MARKER_CHOICE="stop" ;;
        esac
    else
        warn "This run is unattended, so it does not choose for you. Nothing was changed."
        warn "Run it again with --continue-upgrade (continue the upgrade to v${MARKER_TO}) or --rollback-upgrade (go back to v${MARKER_FROM:-the previous version}), or run it in a terminal to choose."
        return 1
    fi
    if [ "$UPGRADE_MARKER_CHOICE" = "rollback" ] && ! [[ "${MARKER_FROM:-}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        warn "The version that ran before the upgrade was not recorded, so an automatic rollback is not possible. Nothing was changed. Run: bash installer/rollback.sh <the version you ran before>"
        UPGRADE_MARKER_CHOICE="stop"
    fi
    return 0
}

# upgrade_marker_unreadable_message: a marker exists but cannot be read.
upgrade_marker_unreadable_message() {
    warn "A file left by an earlier upgrade (${UPGRADE_MARKER_FILE}) exists but cannot be read, so it is not known whether that upgrade finished. Nothing was changed."
    warn "Check that ${BRAND_NAME} works (docker compose ps). If it does, delete that file and run the command again. If it does not, run the upgrade again with the version you were upgrading to, or roll back with: bash installer/rollback.sh <the version you ran before>"
}

# ── keeping the machine awake ────────────────────────────────────────────────

KEEP_AWAKE_PID=""

# keep_awake_start <why>: asks the operating system not to sleep while this script
# runs (macOS caffeinate, Linux systemd-inhibit). Best effort: it never fails.
keep_awake_start() {
    local why="${1:-${BRAND_NAME} upgrade}" parent="$$"
    [ "${EREZAGENT_NO_KEEP_AWAKE:-0}" = "1" ] && return 0
    if [ "$(uname -s 2>/dev/null)" = "Darwin" ] && command -v caffeinate >/dev/null 2>&1; then
        caffeinate -i -s -w "$parent" >/dev/null 2>&1 &
        KEEP_AWAKE_PID=$!
    elif command -v systemd-inhibit >/dev/null 2>&1 && [ -d "${EREZAGENT_SYSTEMD_RUN_DIR:-/run/systemd/system}" ]; then
        systemd-inhibit --what=sleep:idle --who="${BRAND_SHORT_NAME}" --why="$why" --mode=block \
            sh -c "while kill -0 ${parent} 2>/dev/null; do sleep 15; done" >/dev/null 2>&1 &
        KEEP_AWAKE_PID=$!
    fi
    return 0
}

keep_awake_stop() {
    if [ -n "$KEEP_AWAKE_PID" ]; then
        kill "$KEEP_AWAKE_PID" >/dev/null 2>&1 || true
        KEEP_AWAKE_PID=""
    fi
    return 0
}

# installer_is_interactive <non-interactive flag 0|1>: a person can answer questions
# (stdin is a terminal), unless the run is marked unattended. EREZAGENT_INSTALLER_INTERACTIVE=1
# treats piped answers as a person's (for automation that feeds answers on stdin).
installer_is_interactive() {
    [ "${1:-0}" = "1" ] && return 1
    [ "${EREZAGENT_INSTALLER_INTERACTIVE:-}" = "1" ] && return 0
    [ "${EREZAGENT_INSTALLER_INTERACTIVE:-}" = "0" ] && return 1
    [ -t 0 ]
}

# ── one upgrade or rollback at a time ────────────────────────────────────────

# install-state/upgrade.lock holds the process that is upgrading or rolling back this installation:
#   pid=<number>
#   host=<computer name>
#   started_at=<ISO 8601 UTC>
#   script=<upgrade.sh | rollback.sh | upgrade.ps1 | rollback.ps1>
# The PowerShell scripts write and read the same file. Two upgrades started from two terminals (or one from the web
# installer) would stop and recreate the same containers and run the migrations twice, so the second one stops
# before it changes anything. A lock whose process no longer exists on this computer is left over from an upgrade
# that was killed (a power cut, a closed window): it is removed and the run goes on. A script that replaces itself
# (exec) or hands over to rollback.sh keeps the same process id, so it finds its own lock and keeps it.
UPGRADE_LOCK_FILE="${UPGRADE_LOCK_FILE:-install-state/upgrade.lock}"

_lock_field() {
    sed -n "s/^${2}=//p" "$1" 2>/dev/null | head -n 1 | tr -d '\r'
}

_lock_process_alive() {
    kill -0 "$1" 2>/dev/null || ps -p "$1" >/dev/null 2>&1
}

# upgrade_lock_acquire <script name>: 0 = this process holds the lock, 1 = another upgrade or rollback is running.
upgrade_lock_acquire() {
    local name="${1:-upgrade.sh}" dir pid host here started
    dir="$(dirname "$UPGRADE_LOCK_FILE")"
    mkdir -p "$dir" 2>/dev/null || { warn "The upgrade lock could not be created in ${dir} (continuing without it)."; return 0; }
    here="$(marker_hostname)"
    if [ -f "$UPGRADE_LOCK_FILE" ]; then
        pid="$(_lock_field "$UPGRADE_LOCK_FILE" pid)"
        host="$(_lock_field "$UPGRADE_LOCK_FILE" host)"
        started="$(_lock_field "$UPGRADE_LOCK_FILE" started_at)"
        if [ "$pid" = "$$" ]; then
            rm -f "$UPGRADE_LOCK_FILE"
        elif [ -n "$pid" ] && { [ "$host" != "$here" ] || _lock_process_alive "$pid"; }; then
            warn "Another upgrade or rollback of this installation is running (process ${pid}${host:+ on ${host}}, started ${started:-at an unknown time} UTC). Nothing was changed."
            warn "Wait until it finishes, then run this command again. If you are sure none is running (for example the computer was restarted during one), delete ${UPGRADE_LOCK_FILE} and run it again."
            return 1
        else
            info "Removing the lock left by an upgrade that no longer runs (process ${pid:-unknown}, started ${started:-at an unknown time} UTC)."
            rm -f "$UPGRADE_LOCK_FILE"
        fi
    fi
    if ! ( set -C; printf 'pid=%s\nhost=%s\nstarted_at=%s\nscript=%s\n' "$$" "$here" "$(marker_now_utc)" "$name" > "$UPGRADE_LOCK_FILE" ) 2>/dev/null; then
        warn "Another upgrade or rollback of this installation has just started. Nothing was changed. Wait until it finishes, then run this command again."
        return 1
    fi
    chmod 644 "$UPGRADE_LOCK_FILE" 2>/dev/null || true
    return 0
}

# upgrade_lock_release: removes the lock when this process holds it.
upgrade_lock_release() {
    [ -f "$UPGRADE_LOCK_FILE" ] || return 0
    [ "$(_lock_field "$UPGRADE_LOCK_FILE" pid)" = "$$" ] && rm -f "$UPGRADE_LOCK_FILE"
    return 0
}
