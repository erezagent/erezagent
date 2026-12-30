#!/usr/bin/env bash
##############################################################################
# compose-health.sh -- wait until the compose services are really up.
#
# The API answering /api/health says nothing about the other containers: a
# worker or connector that crash-loops after an upgrade would still leave the
# upgrade looking healthy. wait_for_compose_services reads
# `docker compose ps --format json` and waits until
#   - every CORE service is running and, when it has a healthcheck, healthy;
#   - everything else (the observability stack, optional profiles) is only
#     reported: a monitoring container that cannot start on a given host must
#     not roll back an otherwise healthy upgrade.
#
# Returns 0 when every core service is ready (or when `docker compose ps` gives
# no readable output at all, which is reported and never fatal; a host without
# python3 is read with awk instead of skipping the check),
# 1 when a core service is still not ready after the timeout.
#
# Requires: the sourcing script has already defined info(), warn() and fail().
# Usage: wait_for_compose_services [timeout_seconds]
##############################################################################

COMPOSE_HEALTH_CORE_SERVICES="${COMPOSE_HEALTH_CORE_SERVICES:-db redis api worker connector_service security_service frontend sandbox-executor doc-renderer data-gateway caddy}"

# compose_services_report -- reads `docker compose ps --format json` on stdin and
# prints one "core|optional <service> <state> <health>" line per service that is
# not ready. Exit 2 when the input cannot be parsed.
compose_services_report() {
    if ! command -v python3 >/dev/null 2>&1 || [ "${COMPOSE_HEALTH_NO_PYTHON:-0}" = "1" ]; then
        _compose_services_report_awk
        return $?
    fi
    COMPOSE_HEALTH_CORE="${COMPOSE_HEALTH_CORE_SERVICES}" python3 -c '
import json, os, sys
raw = sys.stdin.read().strip()
if not raw:
    sys.exit(2)
try:
    data = json.loads(raw)
    rows = data if isinstance(data, list) else [data]
except ValueError:
    try:
        rows = [json.loads(line) for line in raw.splitlines() if line.strip()]
    except ValueError:
        sys.exit(2)
core = set(os.environ.get("COMPOSE_HEALTH_CORE", "").split())
for row in rows:
    if not isinstance(row, dict):
        continue
    name = row.get("Service") or row.get("Name") or "?"
    state = (row.get("State") or "").lower()
    health = (row.get("Health") or "").lower()
    if state == "running" and health in ("", "healthy"):
        continue
    kind = "core" if name in core else "optional"
    print("%s %s %s %s" % (kind, name, state or "unknown", health or "-"))
'
}

# _compose_services_report_awk: the same report without python3 (a host without it used to skip
# the per-container check, which let a crash-looping service pass). Reads the JSON array or one
# object per line, splits the top-level objects by brace depth (nested Publishers objects stay
# inside their container) and reads the flat Service/Name, State and Health strings.
_compose_services_report_awk() {
    awk -v core=" ${COMPOSE_HEALTH_CORE_SERVICES} " '
        function field(o, k,   re, v) {
            re = "\"" k "\"[ \t]*:[ \t]*\"[^\"]*\""
            if (!match(o, re)) return ""
            v = substr(o, RSTART, RLENGTH)
            sub(/^"[^"]*"[ \t]*:[ \t]*"/, "", v)
            sub(/"$/, "", v)
            return v
        }
        function handle(o,   name, state, health, kind) {
            name = field(o, "Service"); if (name == "") name = field(o, "Name")
            if (name == "") return
            seen++
            state = tolower(field(o, "State")); health = tolower(field(o, "Health"))
            if (state == "running" && (health == "" || health == "healthy")) return
            kind = (index(core, " " name " ") > 0) ? "core" : "optional"
            printf "%s %s %s %s\n", kind, name, (state == "" ? "unknown" : state), (health == "" ? "-" : health)
        }
        { text = text $0 "\n" }
        END {
            depth = 0; instr = 0; esc = 0; start = 0
            n = length(text)
            for (i = 1; i <= n; i++) {
                c = substr(text, i, 1)
                if (instr) {
                    if (esc) esc = 0
                    else if (c == "\\") esc = 1
                    else if (c == "\"") instr = 0
                    continue
                }
                if (c == "\"") { instr = 1; continue }
                if (c == "{") { if (depth == 0) start = i; depth++ }
                else if (c == "}") { depth--; if (depth == 0 && start > 0) { handle(substr(text, start, i - start + 1)); start = 0 } }
            }
            if (seen == 0) exit 2
        }
    '
}

wait_for_compose_services() {
    local timeout="${1:-300}" interval="${COMPOSE_HEALTH_INTERVAL:-5}" waited=0
    local out rc report core_pending optional_pending
    while :; do
        rc=0
        out="$(docker compose ps --format json 2>/dev/null)" || rc=$?
        report=""
        if [ "$rc" -eq 0 ]; then
            report="$(printf '%s\n' "$out" | compose_services_report 2>/dev/null)" || rc=$?
        fi
        if [ "$rc" -ne 0 ]; then
            warn "Could not read the container states from 'docker compose ps' -- skipping the per-container check."
            return 0
        fi
        core_pending="$(printf '%s\n' "$report" | grep '^core ' || true)"
        if [ -z "$core_pending" ]; then
            optional_pending="$(printf '%s\n' "$report" | grep '^optional ' || true)"
            if [ -n "$optional_pending" ]; then
                warn "These optional containers are not running or healthy (the upgrade continues):"
                printf '%s\n' "$optional_pending" | awk '{printf "    %s (%s, health: %s)\n", $2, $3, $4}'
            fi
            return 0
        fi
        if [ "$waited" -ge "$timeout" ]; then
            fail "These services are not running and healthy after ${timeout} seconds:"
            printf '%s\n' "$core_pending" | awk '{printf "    %s (%s, health: %s)\n", $2, $3, $4}'
            return 1
        fi
        sleep "$interval"
        waited=$((waited + interval))
    done
}

# report_api_start_problem -- say why the api container is not starting, when its
# log holds the startup guard's own sentence ("Refusing to start: ..."). A
# crash-looping api otherwise shows only "dependency failed to start". Prints
# nothing when the log has no such sentence (a slow start logs none).
# Requires warn() from the sourcing script.
report_api_start_problem() {
    local line
    line="$(docker logs --tail 200 erezagent_api 2>&1 | grep 'Refusing to start' | tail -n 1 || true)"
    if [ -n "$line" ]; then
        warn "The API reported: Refusing to start${line#*Refusing to start}"
        warn "Fix this in .env, then run this script again."
    fi
}
