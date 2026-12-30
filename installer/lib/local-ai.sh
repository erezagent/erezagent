#!/usr/bin/env bash
# local-ai.sh -- a local AI server (Ollama) on this Linux, as ErezAgent's containers see it.
#
# local_ai_note [env file]
#   prints one sentence when the local AI server ErezAgent is set to use (OLLAMA_BASE_URL, by default
#   http://host.docker.internal:11434) runs on this computer but listens only on 127.0.0.1 or ::1: the containers reach
#   this computer through host.docker.internal, never through its loopback address. Prints nothing when no server
#   listens on that port, when it listens on another address too, when the address is not host.docker.internal, or
#   when `ss` is not there. It reads and changes nothing else; the caller shows the sentence as a warning.
#
# On Windows with WSL the local AI server runs on Windows and the start-with-Windows script forwards it, so a server
# found here is one inside the distribution itself and the same rule applies.
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/brand.sh"
# shellcheck source=brand.sh
if [ -z "${BRAND_LOADED:-}" ] && [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib

local_ai_note() {
    local file="${1:-.env}" url rest host port listeners address reachable=0
    url=""
    if [ -f "$file" ]; then
        url="$(grep -m1 '^OLLAMA_BASE_URL=' "$file" 2>/dev/null | cut -d= -f2- | tr -d '\r"' | tr -d "'")" || url=""
    fi
    url="${url:-http://host.docker.internal:11434}"
    rest="${url#*://}"
    rest="${rest%%/*}"
    host="${rest%%:*}"
    port="11434"
    case "$rest" in *:*) port="${rest##*:}" ;; esac
    [ "$host" = "host.docker.internal" ] || return 0
    case "$port" in '' | *[!0-9]*) return 0 ;; esac
    command -v ss >/dev/null 2>&1 || return 0

    listeners="$(ss -ltnH 2>/dev/null | awk -v p=":${port}" '{ a = $4; if (substr(a, length(a) - length(p) + 1) == p) print a }')" || return 0
    [ -n "$listeners" ] || return 0
    while IFS= read -r address; do
        [ -n "$address" ] || continue
        case "$address" in
            127.* | "[::1]":* | ::1:*) ;;
            *) reachable=1 ;;
        esac
    done <<EOF
$listeners
EOF
    [ "$reachable" = "0" ] || return 0
    echo "A local AI server on this computer (port ${port}) listens only on 127.0.0.1, so ${BRAND_NAME} cannot reach it. To use it, let it listen on all addresses: run 'sudo systemctl edit ollama', add the two lines '[Service]' and 'Environment=OLLAMA_HOST=0.0.0.0', then run 'sudo systemctl restart ollama'. If a firewall runs on this computer, allow port ${port} from Docker's networks and keep it closed to other computers."
}
