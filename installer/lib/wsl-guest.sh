#!/usr/bin/env bash
##############################################################################
# wsl-guest.sh -- the Linux side of ErezAgent on Windows: Docker Engine inside
# its own WSL 2 distribution. Nothing here runs on a plain Linux computer, and
# nothing here runs when the docker command is Docker Desktop's WSL integration.
#
#   wsl_guest_setup            (install.sh --prepare-host) the settings of the distribution:
#       - /etc/wsl.conf: systemd on, root as the account, no Windows programs on the
#         PATH (the Windows docker.exe must never be found here), ownership kept on
#         Windows folders. Other sections and keys stay; the first version of the file
#         is kept as wsl.conf.erezagent-backup;
#       - systemd-timesyncd off: WSL itself keeps the clock, two of them disagree;
#       - erezagent-host-gateway.service, which runs wsl_guest_host_gateway before every
#         start of Docker.
#       Returns 0 (done), 10 (systemd is not running yet: Windows must restart the
#       distribution, then run the same command again) or 1 (WSL_GUEST_MESSAGE says why).
#   wsl_guest_host_gateway     writes the address of Windows on the WSL network into Docker's
#       host-gateway-ip (/etc/docker/daemon.json), so host.docker.internal inside the
#       containers is Windows. The address can change at every start of the distribution.
#       Other settings of the file stay; a file that is not valid JSON is left alone.
#   wsl_adapt_env_copy <file> <version>   makes a COPY of an .env from a Docker Desktop
#       installation on Windows usable here (line endings, version, project name, drive
#       paths). Every other line keeps its bytes. Values are never printed.
#   wsl_check_env_folders <file>          tests the two backup folders of that copy.
#   wsl_take_env_file <source> <version>  install.sh --env-file: copy, adapt, test, put in place.
#
# Run as a program (by the systemd unit, from its own copy in /usr/local/lib/erezagent):
#   bash wsl-guest.sh host-gateway
#
# Every path can be replaced by the environment (tests never touch the real /etc).
# bash 3.2 compatible. When sourced it requires: info(), warn(); docker-prereq.sh; the .env
# functions also need ensure-env-keys.sh and backup-folder.sh.
##############################################################################
# The copy in ${WSL_LIB_DIR} (run by the systemd unit) has no brand.sh beside it and prints nothing a person reads.
_wsl_brand="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/brand.sh"
# shellcheck source=brand.sh
if [ -z "${BRAND_LOADED:-}" ] && [ -f "$_wsl_brand" ]; then source "$_wsl_brand"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _wsl_brand

WSL_CONF_FILE="${EREZAGENT_WSL_CONF_FILE:-/etc/wsl.conf}"
WSL_DOCKER_DAEMON_FILE="${EREZAGENT_DOCKER_DAEMON_FILE:-/etc/docker/daemon.json}"
WSL_UNIT_DIR="${EREZAGENT_SYSTEMD_UNIT_DIR:-/etc/systemd/system}"
WSL_LIB_DIR="${EREZAGENT_WSL_LIB_DIR:-/usr/local/lib/erezagent}"
WSL_NET_CLASS_DIR="${EREZAGENT_NET_CLASS_DIR:-/sys/class/net}"
WSL_UNIT_NAME="erezagent-host-gateway.service"
WSL_DISTRIBUTION_NAME="ErezAgent"

WSL_GUEST_MESSAGE=""
WSL_GUEST_CONF_CHANGED=0
WSL_GATEWAY_CHANGED=0

# _wsl_install_file <new content file> <target> <mode>: replaces the target in one step, only when the content
# differs. Returns 0 when it was replaced, 3 when it was already the same, 1 on an error.
_wsl_install_file() {
    local from="$1" target="$2" mode="$3" tmp
    if [ -f "$target" ] && cmp -s "$from" "$target"; then return 3; fi
    mkdir -p "$(dirname "$target")" 2>/dev/null || return 1
    tmp="${target}.erezagent-new"
    if cat "$from" > "$tmp" 2>/dev/null && chmod "$mode" "$tmp" 2>/dev/null && mv -f "$tmp" "$target" 2>/dev/null; then
        return 0
    fi
    rm -f "$tmp" 2>/dev/null
    return 1
}

# ── /etc/wsl.conf ─────────────────────────────────────────────────────────────

# _wsl_ini_get <file> <section> <key>: the value (the last one counts), without surrounding quotes.
_wsl_ini_get() {
    [ -f "$1" ] || return 0
    LC_ALL=C awk -v want_section="$2" -v want_key="$3" '
        function trim(x) { gsub(/^[ \t\r]+|[ \t\r]+$/, "", x); return x }
        { t = trim($0) }
        t ~ /^\[/ { inside = (tolower(t) == "[" tolower(want_section) "]"); next }
        inside && t !~ /^[#;]/ && index(t, "=") {
            if (tolower(trim(substr(t, 1, index(t, "=") - 1))) == tolower(want_key)) value = trim(substr(t, index(t, "=") + 1))
        }
        END { gsub(/^"|"$/, "", value); print value }
    ' "$1"
}

# _wsl_ini_set <section> <key> <value>: copies an ini text from stdin to stdout with that one key set. A key that
# exists is replaced where it stands, a missing key goes to the end of its section, a missing section to the end.
_wsl_ini_set() {
    WSL_INI_VALUE="$3" LC_ALL=C awk -v want_section="$1" -v want_key="$2" '
        function trim(x) { gsub(/^[ \t\r]+|[ \t\r]+$/, "", x); return x }
        function blanks() { while (held > 0) { print ""; held-- } }
        function put() { print want_key "=" ENVIRON["WSL_INI_VALUE"]; done = 1 }
        {
            sub(/\r$/, "")
            t = trim($0)
            if (t == "") { held++; next }
            if (t ~ /^\[/) {
                if (inside && !done) put()
                inside = (tolower(t) == "[" tolower(want_section) "]")
            } else if (inside && t !~ /^[#;]/ && index(t, "=") && tolower(trim(substr(t, 1, index(t, "=") - 1))) == tolower(want_key)) {
                blanks()
                if (!done) put()
                next
            }
            blanks()
            print
            any = 1
        }
        END {
            if (!done) {
                if (!inside) { if (any) print ""; print "[" want_section "]" }
                put()
            }
        }
    '
}

# wsl_guest_conf: the settings of /etc/wsl.conf. Sets WSL_GUEST_CONF_CHANGED=1 when the file changed.
wsl_guest_conf() {
    local work options account rc=0
    WSL_GUEST_CONF_CHANGED=0
    work="$(mktemp -d 2>/dev/null)" || return 1
    if [ -f "$WSL_CONF_FILE" ]; then
        cat "$WSL_CONF_FILE" > "${work}/a" || { rm -rf "$work"; return 1; }
    else
        : > "${work}/a"
    fi

    # Windows folders keep Linux ownership with "metadata"; options someone set stay.
    options="$(_wsl_ini_get "${work}/a" automount options)"
    case ",${options}," in
        *,metadata,*) ;;
        ,,) options="metadata" ;;
        *) options="${options},metadata" ;;
    esac
    # The distribution made for ErezAgent has no account of its own. Another distribution keeps the one it names.
    account="$(_wsl_ini_get "${work}/a" user default)"
    if [ -z "$account" ] || [ "${WSL_DISTRO_NAME:-}" = "$WSL_DISTRIBUTION_NAME" ]; then account="root"; fi

    if _wsl_ini_set boot systemd true < "${work}/a" > "${work}/b" \
        && _wsl_ini_set user default "$account" < "${work}/b" > "${work}/a" \
        && _wsl_ini_set interop appendWindowsPath false < "${work}/a" > "${work}/b" \
        && _wsl_ini_set automount options "\"${options}\"" < "${work}/b" > "${work}/a"; then
        if [ -f "$WSL_CONF_FILE" ] && [ ! -f "${WSL_CONF_FILE}.erezagent-backup" ] && ! cmp -s "${work}/a" "$WSL_CONF_FILE"; then
            cp "$WSL_CONF_FILE" "${WSL_CONF_FILE}.erezagent-backup" 2>/dev/null || rc=1
        fi
        if [ "$rc" = "0" ]; then _wsl_install_file "${work}/a" "$WSL_CONF_FILE" 644 || rc=$?; fi
    else
        rc=1
    fi
    rm -rf "$work"
    case "$rc" in
        0) WSL_GUEST_CONF_CHANGED=1 ;;
        3) rc=0 ;;
    esac
    return "$rc"
}

# ── The clock ─────────────────────────────────────────────────────────────────

wsl_guest_time_sync() {
    local state
    command -v systemctl >/dev/null 2>&1 || return 0
    state="$(systemctl is-enabled systemd-timesyncd.service 2>/dev/null | sed -n '1p')" || state=""
    case "$state" in
        enabled|enabled-runtime)
            systemctl disable --now systemd-timesyncd.service >/dev/null 2>&1 \
                || warn "The time service systemd-timesyncd could not be turned off. WSL keeps the clock itself; to turn the other one off: sudo systemctl disable --now systemd-timesyncd"
            ;;
    esac
    return 0
}

# ── host.docker.internal is Windows ───────────────────────────────────────────

# wsl_windows_address: prints the address of Windows on the WSL network: the default gateway, in NAT mode (the
# default). Returns 1 when it cannot be read, 2 in another networking mode (there the gateway is the router).
wsl_windows_address() {
    local mode="" address="" pattern='^([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})$' part
    if command -v wslinfo >/dev/null 2>&1; then
        mode="$(wslinfo --networking-mode 2>/dev/null | tr -d '\r[:space:]')" || mode=""
    fi
    case "$mode" in nat|"") ;; *) return 2 ;; esac
    # Mirrored mode has this extra interface; it also answers when wslinfo cannot.
    [ ! -e "${WSL_NET_CLASS_DIR}/loopback0" ] || return 2
    address="$(ip -4 route show default 2>/dev/null | awk '{ for (i = 1; i < NF; i++) if ($i == "via") { print $(i + 1); exit } }')" || address=""
    [[ "$address" =~ $pattern ]] || return 1
    for part in "${BASH_REMATCH[@]:1}"; do [ "$part" -le 255 ] || return 1; done
    printf '%s\n' "$address"
}

# _wsl_daemon_json_set <file> <address>: sets host-gateway-ip in an existing file. Exit code 0 changed, 3 already so,
# 4 not valid JSON (untouched), 5 the person set host-gateway-ips (untouched), 1 any other error.
_wsl_daemon_json_set() {
    python3 - "$1" "$2" <<'PY' 2>/dev/null
import json
import os
import sys

path, address = os.path.realpath(sys.argv[1]), sys.argv[2]
try:
    with open(path, encoding="utf-8-sig") as handle:
        data = json.load(handle)
except ValueError:
    sys.exit(4)
if not isinstance(data, dict):
    sys.exit(4)
if "host-gateway-ips" in data:
    sys.exit(5)
if data.get("host-gateway-ip") == address:
    sys.exit(3)
data["host-gateway-ip"] = address
temporary = path + ".erezagent-new"
with open(temporary, "w", encoding="utf-8", newline="\n") as handle:
    json.dump(data, handle, indent=2, ensure_ascii=False)
    handle.write("\n")
os.chmod(temporary, os.stat(path).st_mode & 0o777)
os.replace(temporary, path)
PY
}

# wsl_guest_host_gateway: see the top of this file. Always returns 0: Docker must start whatever happens here.
# Sets WSL_GATEWAY_CHANGED=1 when daemon.json was written.
wsl_guest_host_gateway() {
    local address="" rc=1 tries="${EREZAGENT_WSL_ROUTE_TRIES:-10}" try=1 tmp
    WSL_GATEWAY_CHANGED=0
    while [ "$try" -le "$tries" ]; do
        rc=0
        address="$(wsl_windows_address)" || rc=$?
        [ "$rc" = "1" ] || break
        [ "$try" -ge "$tries" ] || sleep 1
        try=$((try + 1))
    done
    case "$rc" in
        0) ;;
        2)
            info "WSL uses another networking mode than NAT, so Docker's address for host.docker.internal was left as it is."
            return 0
            ;;
        *)
            warn "The address of Windows on the WSL network could not be read, so Docker's address for host.docker.internal was left as it is. Everything else works; a local AI or voice server on Windows may not be reachable."
            return 0
            ;;
    esac
    rc=0
    if [ ! -s "$WSL_DOCKER_DAEMON_FILE" ]; then
        tmp="$(mktemp 2>/dev/null)" || return 0
        printf '{\n  "host-gateway-ip": "%s"\n}\n' "$address" > "$tmp"
        _wsl_install_file "$tmp" "$WSL_DOCKER_DAEMON_FILE" 644 || rc=$?
        rm -f "$tmp"
    elif ! command -v python3 >/dev/null 2>&1; then
        rc=6
    else
        _wsl_daemon_json_set "$WSL_DOCKER_DAEMON_FILE" "$address" || rc=$?
    fi
    case "$rc" in
        0)
            WSL_GATEWAY_CHANGED=1
            info "host.docker.internal is now Windows (${address}) for the containers."
            ;;
        3) ;;
        4) warn "${WSL_DOCKER_DAEMON_FILE} is not valid JSON, so it was left as it is. Docker may not start with it: correct or remove the file, then restart this Linux distribution." ;;
        5) info "${WSL_DOCKER_DAEMON_FILE} already sets host-gateway-ips, so it was left as it is." ;;
        6) warn "${WSL_DOCKER_DAEMON_FILE} has settings of its own and python3 is not installed, so the file was left as it is. Install python3 (sudo apt-get install python3) and restart this Linux distribution." ;;
        *) warn "${WSL_DOCKER_DAEMON_FILE} could not be written, so host.docker.internal may not be Windows for the containers." ;;
    esac
    return 0
}

# wsl_guest_gateway_unit: the systemd unit and the copy of this file it runs (the installation folder may move).
wsl_guest_gateway_unit() {
    local work rc=0 one
    work="$(mktemp 2>/dev/null)" || return 1
    cat > "$work" <<UNIT
[Unit]
Description=Point host.docker.internal of the ${BRAND_NAME} containers at Windows
Before=docker.service

[Service]
Type=oneshot
ExecStart=/bin/bash ${WSL_LIB_DIR}/wsl-guest.sh host-gateway
TimeoutStartSec=30

[Install]
WantedBy=docker.service
UNIT
    _wsl_install_file "${BASH_SOURCE[0]}" "${WSL_LIB_DIR}/wsl-guest.sh" 755 || { one=$?; [ "$one" = "3" ] || rc=1; }
    _wsl_install_file "$work" "${WSL_UNIT_DIR}/${WSL_UNIT_NAME}" 644 || { one=$?; [ "$one" = "3" ] || rc=1; }
    rm -f "$work"
    [ "$rc" = "0" ] || return 1
    command -v systemctl >/dev/null 2>&1 || return 0
    systemctl daemon-reload >/dev/null 2>&1 || true
    systemctl enable "$WSL_UNIT_NAME" >/dev/null 2>&1 || return 1
    return 0
}

# _wsl_docker_takes_setting: a Docker that already runs reads daemon.json only when it starts. It is restarted here
# only when no container runs; otherwise the person is told.
_wsl_docker_takes_setting() {
    [ "$WSL_GATEWAY_CHANGED" = "1" ] || return 0
    command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1 || return 0
    if [ -z "$(docker ps -q 2>/dev/null)" ]; then
        systemctl restart docker >/dev/null 2>&1 || warn "Docker could not be restarted. The new setting is used after the next start of this Linux distribution."
    else
        info "Containers are running, so Docker was not restarted. The new setting is used after the next start of this Linux distribution."
    fi
    return 0
}

wsl_guest_setup() {
    WSL_GUEST_MESSAGE=""
    if [ "$(id -u 2>/dev/null)" != "0" ]; then
        WSL_GUEST_MESSAGE="Preparing this Linux distribution needs administrator rights. Run the same command with sudo. Nothing was changed."
        return 1
    fi
    if ! wsl_guest_conf; then
        WSL_GUEST_MESSAGE="The settings file ${WSL_CONF_FILE} could not be written. Check that it is not read-only, then run the same command again."
        return 1
    fi
    if ! host_systemd_running; then
        WSL_GUEST_MESSAGE="The settings of this Linux distribution were saved and take effect when it starts again. In Windows PowerShell run: wsl --terminate ${WSL_DISTRO_NAME:-<name of this distribution>}   Then run the same command again."
        return 10
    fi
    [ "$WSL_GUEST_CONF_CHANGED" = "0" ] || info "The settings of this Linux distribution were saved in ${WSL_CONF_FILE}; all of them are used after its next start."
    wsl_guest_time_sync
    wsl_guest_host_gateway
    if ! wsl_guest_gateway_unit; then
        warn "The service that keeps host.docker.internal pointing at Windows could not be set up. ${BRAND_NAME} works without it; a local AI or voice server on Windows may not be reachable after a restart."
    fi
    _wsl_docker_takes_setting
    return 0
}

# ── An .env from a Docker Desktop installation on Windows ─────────────────────

# _wsl_env_plain_value <raw>: the value as it is used: without blanks around it, quotes or a trailing comment.
_wsl_env_plain_value() {
    local value="$1"
    value="${value#"${value%%[![:space:]]*}"}"
    case "$value" in
        \"*) value="${value#\"}"; value="${value%%\"*}" ;;
        \'*) value="${value#\'}"; value="${value%%\'*}" ;;
        \#*) value="" ;;
        *) value="${value%%[[:space:]]#*}" ;;
    esac
    value="${value%"${value##*[![:space:]]}"}"
    printf '%s' "$value"
}

# _wsl_env_folder <value>: prints the folder for this Linux. Returns 0 (translated), 1 (leave the line as it is) or
# 2 (no folder this Linux can use: ask again).
_wsl_env_folder() {
    local value="$1" path pattern='^[A-Za-z0-9._/ -]+$' rc=0
    case "$value" in
        ""|"${EREZAGENT_WSL_MOUNT_ROOT:-/mnt}"/*) return 1 ;;
        # /d/folder: the way Git Bash writes a drive.
        /[A-Za-z]/*) value="$(printf '%s' "$value" | cut -c2):/${value#/?/}" ;;
    esac
    path="$(windows_path_to_wsl "$value")" || rc=$?
    if [ "$rc" = "0" ]; then
        [[ "$path" =~ $pattern ]] || return 2
        printf '%s' "$path"
        return 0
    fi
    [ "$rc" != "2" ] || return 2
    case "$value" in
        .\\*)
            path="$(printf '%s' "$value" | tr '\\' '/')"
            [[ "$path" =~ $pattern ]] || return 2
            printf '%s' "$path"
            return 0
            ;;
        *\\*|[A-Za-z]:*) return 2 ;;
    esac
    return 1
}

_wsl_impl_adapt_env_copy() {
    local file="$1" version="$2" tmp line key raw folder rc first=1 has_version=0 has_project=0 semver='^[0-9]+\.[0-9]+\.[0-9]+$'
    [ -f "$file" ] || { WSL_GUEST_MESSAGE="The settings file was not found."; return 1; }
    if [ "$(tr -d '\000' < "$file" | wc -c | tr -d ' ')" != "$(wc -c < "$file" | tr -d ' ')" ]; then
        WSL_GUEST_MESSAGE="The settings file is not plain text in UTF-8 (it may be saved as UTF-16). Open it in Notepad, choose Save as with the encoding UTF-8, and run the installer again."
        return 1
    fi
    [[ "$version" =~ $semver ]] || version=""
    tmp="$(mktemp "${file}.XXXXXX")" || { WSL_GUEST_MESSAGE="A temporary file could not be created beside the settings file."; return 1; }
    while IFS= read -r line || [ -n "$line" ]; do
        if [ "$first" = "1" ]; then line="${line#$'\xef\xbb\xbf'}"; first=0; fi
        line="${line%$'\r'}"
        case "$line" in
            EREZAGENT_VERSION=*)
                has_version=1
                [ -z "$version" ] || line="EREZAGENT_VERSION=${version}"
                ;;
            COMPOSE_PROJECT_NAME=*)
                has_project=1
                [ -n "$(_wsl_env_plain_value "${line#*=}")" ] || line="COMPOSE_PROJECT_NAME=erezagent"
                ;;
            BACKUP_HOST_PATH=*|RECOVERY_EXTERNAL_PATH=*)
                key="${line%%=*}"
                raw="$(_wsl_env_plain_value "${line#*=}")"
                rc=0
                folder="$(_wsl_env_folder "$raw")" || rc=$?
                case "$rc" in
                    0) line="${key}=${folder}" ;;
                    2)
                        line="${key}="
                        warn "${key} in the settings file is not a folder this installation can use (a network path, or characters that are not allowed), so it was left empty. You can choose the folder again in the questions, or set ${key} in .env."
                        ;;
                esac
                ;;
        esac
        printf '%s\n' "$line" >&3
    done < "$file" 3> "$tmp"
    if [ "$has_version" = "0" ] && [ -n "$version" ]; then printf 'EREZAGENT_VERSION=%s\n' "$version" >> "$tmp"; fi
    if [ "$has_project" = "0" ]; then printf 'COMPOSE_PROJECT_NAME=erezagent\n' >> "$tmp"; fi
    if ! cat "$tmp" > "$file"; then
        rm -f "$tmp"
        WSL_GUEST_MESSAGE="The copy of the settings file could not be written."
        return 1
    fi
    rm -f "$tmp"
    return 0
}

# Byte by byte, whatever the locale is (see the end of ensure-env-keys.sh).
wsl_adapt_env_copy() { WSL_GUEST_MESSAGE=""; _eek_c_locale _wsl_impl_adapt_env_copy "$@"; }

# wsl_check_env_folders <file>: a backup folder on a Windows drive that cannot be used is left empty, with a message,
# so that it is asked again and the installation starts with its default folder instead of failing.
wsl_check_env_folders() {
    local file="$1" key value
    for key in BACKUP_HOST_PATH RECOVERY_EXTERNAL_PATH; do
        value="$(_env_value "$file" "$key")"
        [ -n "$value" ] || continue
        BACKUP_FOLDER_CREATED=0
        if backup_folder_on_windows "$value"; then
            if [ "$key" = "BACKUP_HOST_PATH" ] && [ "$BACKUP_FOLDER_CREATED" = "1" ]; then export EREZAGENT_BACKUP_FOLDER_CREATED=1; fi
            continue
        fi
        set_env_value "$file" "$key" "" || return 1
        warn "The folder that ${key} names in the settings file cannot be used from here (its drive is not connected, or the application cannot write there), so it was left empty. You can choose the folder again in the questions, or set ${key} in .env."
    done
    return 0
}

# wsl_take_env_file <source> <version>: the .env of this folder from a file on Windows. The source is only read. An
# .env that is already here is never replaced.
wsl_take_env_file() {
    local source="$1" version="$2" new=".env.from-windows"
    WSL_GUEST_MESSAGE=""
    if [ -f .env ]; then
        warn "This folder already has a .env, so that file is used and the one given with --env-file was not read. To start from the other file, rename this .env first."
        return 0
    fi
    source="$(backup_folder_local_path "$source")"
    if [ ! -f "$source" ] || [ ! -r "$source" ]; then
        WSL_GUEST_MESSAGE="The settings file given with --env-file was not found or cannot be read: ${source}"
        return 1
    fi
    # Owner-only from the first byte: the file holds secrets.
    if ! (umask 077; rm -f "$new"; cat "$source" > "$new"); then
        rm -f "$new"
        WSL_GUEST_MESSAGE="The settings file could not be copied into this folder."
        return 1
    fi
    if ! wsl_adapt_env_copy "$new" "$version" || ! wsl_check_env_folders "$new" || ! mv -f "$new" .env; then
        rm -f "$new"
        [ -n "$WSL_GUEST_MESSAGE" ] || WSL_GUEST_MESSAGE="The settings file could not be prepared for this installation."
        return 1
    fi
    info "Your settings file was copied into this installation. The original was not changed."
    return 0
}

# ── Run as a program ──────────────────────────────────────────────────────────

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    info() { echo "$*"; }
    warn() { echo "$*" >&2; }
    case "${1:-}" in
        host-gateway) wsl_guest_host_gateway ;;
        *) echo "Usage: bash wsl-guest.sh host-gateway" >&2; exit 2 ;;
    esac
fi
