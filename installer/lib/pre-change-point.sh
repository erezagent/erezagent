#!/usr/bin/env bash
##############################################################################
# pre-change-point.sh -- the safety recovery point before an upgrade or a rollback
# (docs/100 10 and 18; contract of backend/api/scripts/pre_change_point.py).
#
#   take_pre_change_point <upgrade|rollback>
#
# Sets PRE_CHANGE_STATUS and PRE_CHANGE_POINT_ID, and returns:
#   0  the change may go ahead. PRE_CHANGE_STATUS says which case it was:
#        taken         a recovery point was stored (PRE_CHANGE_POINT_ID names it)
#        not_set_up    protection (recovery key, destination) is not set up: the caller falls
#                      back to its older local pre-change backup and says so
#        unavailable   the running version predates recovery points (no script in its image)
#        api_down      the api container is not running (absent, crash-looping or restarting): no recovery point
#                      could be taken, and the caller must say so and ask before it goes on
#   1  the point could not be completed (PRE_CHANGE_STATUS=failed, PRE_CHANGE_MESSAGE says why).
#      The caller must stop before it changes anything.
#
# Requires: the sourcing script defines info(), warn() and fail() (fail may only print).
##############################################################################

PRE_CHANGE_STATUS=""
PRE_CHANGE_POINT_ID=""
PRE_CHANGE_MESSAGE=""

_pre_change_field() {
    printf '%s' "$1" | sed -nE 's/.*"'"$2"'": *"(([^"\\]|\\.)*)".*/\1/p' | tail -n 1
}

# A progress line of the script ({"event": "progress", "line": "step N of M: ..."}) shown as it arrives, on stderr
# because stdout is being collected.
_pre_change_progress() {
    local text
    text="$(_pre_change_field "$1" line)"
    [ -n "$text" ] && printf '  Safety recovery point, %s\n' "$text" >&2
    return 0
}

take_pre_change_point() {
    local reason="${1:-upgrade}" output rc=0 line
    PRE_CHANGE_STATUS=""
    PRE_CHANGE_POINT_ID=""
    PRE_CHANGE_MESSAGE=""
    if [ -z "$(docker compose ps -q api 2>/dev/null)" ]; then
        PRE_CHANGE_STATUS="api_down"
        return 0
    fi
    if ! docker compose exec -T api test -f /app/scripts/pre_change_point.py >/dev/null 2>&1; then
        # A container that exists but is not running (a crash loop, a restart in progress) fails every exec;
        # that is "the api is down", not "this version has no script".
        if ! docker compose exec -T api true >/dev/null 2>&1; then
            PRE_CHANGE_STATUS="api_down"
        else
            PRE_CHANGE_STATUS="unavailable"
        fi
        return 0
    fi
    # Read line by line, so the steps of the point are shown while it is being taken; the exit code is carried
    # through the pipe as the last line.
    output="$(
        { docker compose exec -T api python -I /app/scripts/pre_change_point.py --reason "$reason" 2>&1; printf '__pre_change_rc=%s\n' "$?"; } |
            while IFS= read -r line || [ -n "$line" ]; do
                case "$line" in
                    *'"event": "progress"'*) _pre_change_progress "$line" ;;
                esac
                printf '%s\n' "$line"
            done
    )"
    rc="$(printf '%s\n' "$output" | sed -n 's/^__pre_change_rc=//p' | tail -n 1)"
    rc="${rc:-1}"
    case "$rc" in
        0)
            line="$(printf '%s\n' "$output" | grep '"event": *"done"' | tail -n 1 || true)"
            PRE_CHANGE_STATUS="taken"
            PRE_CHANGE_POINT_ID="$(_pre_change_field "$line" recovery_point_id)"
            return 0
            ;;
        3)
            PRE_CHANGE_STATUS="not_set_up"
            return 0
            ;;
    esac
    line="$(printf '%s\n' "$output" | grep '"event": *"error"' | tail -n 1 || true)"
    PRE_CHANGE_MESSAGE="$(_pre_change_field "$line" message)"
    # Versions 4.106.0 to 4.113.0 report "protection not set up" as a failed snapshot (exit 1). The script runs
    # inside the version being upgraded from, so its exact message is read as what it means.
    case "$PRE_CHANGE_MESSAGE" in
        *"There is no recovery key yet."*|*"No backup destination is set up."*)
            PRE_CHANGE_STATUS="not_set_up"
            PRE_CHANGE_MESSAGE=""
            return 0
            ;;
    esac
    PRE_CHANGE_STATUS="failed"
    [ -n "$PRE_CHANGE_MESSAGE" ] || PRE_CHANGE_MESSAGE="the recovery point could not be completed (exit ${rc})"
    return 1
}
