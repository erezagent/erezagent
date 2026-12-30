#!/usr/bin/env bash
##############################################################################
# host-preflight.sh -- what this computer offers, read before anything changes.
#
#   host_os_name / host_os_id / host_arch / host_mem_mb / host_cpu_count
#   host_data_disk_free_mb      the free space where Docker keeps its data
#   preflight_hardware <mode> <skip-hardware 0|1> <force-disk 0|1>
#       install: refuses below 8 GB memory, 4 CPU cores or 60 GB free on Docker's
#       data drive, warns below 16 GB memory. upgrade: warns only.
#   preflight_ports <mode> <skip 0|1>
#       every port docker-compose.yml publishes (80 and 443 on every interface,
#       the loopback ports of the API, the web app and the monitoring stack),
#       with the program that holds a busy port when it can be found.
#   preflight_docker_supported  refuses rootless Docker, Docker from snap, the
#       podman "docker" command, a non-x86_64 Linux machine and Docker Engine
#       older than 24.
#   host_boot_readiness         will ErezAgent start by itself after a restart?
#   host_firewall_notes         ufw / firewalld / SELinux notes.
#   install_check_report        the read-only report of `install.sh --check`.
#
# Measurements read portably on Linux and macOS (bash 3.2): /proc/meminfo or
# `sysctl hw.memsize`, `nproc` / `getconf` / `sysctl hw.ncpu`, `df -Pk`. Nothing
# here changes the machine. A value that cannot be measured is reported, never
# guessed, and never blocks.
#
# Requires: info(), warn() from the sourcing script; disk-preflight.sh for the
# free space of Docker's storage; compose-version.sh for the Compose version.
##############################################################################
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/brand.sh"
# shellcheck source=brand.sh
if [ -z "${BRAND_LOADED:-}" ] && [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib

HOST_MIN_MEM_MB=7600          # an "8 GB" machine reports a little less than 8192 MB
HOST_RECOMMENDED_MEM_MB=15200 # "16 GB"
HOST_MIN_CPUS=4
HOST_MIN_DISK_MB=61440        # 60 GB
# Inside WSL the distribution gets a share of the computer's memory. When the Windows installer has already checked
# the computer itself (EREZAGENT_HOST_MEM_MB, at least HOST_MIN_MEM_MB), a smaller share is a warning down to this
# floor: an 8 GB computer cannot give 8 GB to Linux and keep Windows running.
HOST_WSL_MIN_SHARE_MB=3500
DOCKER_MIN_ENGINE_MAJOR=24
HOST_OS_RELEASE_FILE="${EREZAGENT_OS_RELEASE_FILE:-/etc/os-release}"
HOST_MEMINFO_FILE="${EREZAGENT_MEMINFO_FILE:-/proc/meminfo}"
HOST_DEFAULT_PORTS="80 443 8000 3000 3001 9090 3100 3200 4318 8080 9100"

PREFLIGHT_PROBLEMS=""
PREFLIGHT_WARNINGS=""
BOOT_READY=""
BOOT_REASON=""
DOCKER_KIND=""
DOCKER_KIND_MESSAGE=""

_preflight_add_problem() { PREFLIGHT_PROBLEMS="${PREFLIGHT_PROBLEMS}${1}
"; }
_preflight_add_warning() { PREFLIGHT_WARNINGS="${PREFLIGHT_WARNINGS}${1}
"; }

host_kernel() { uname -s 2>/dev/null || echo unknown; }

_os_release_value() {
    [ -f "$HOST_OS_RELEASE_FILE" ] || return 0
    grep -E "^${1}=" "$HOST_OS_RELEASE_FILE" 2>/dev/null | head -n 1 | cut -d= -f2- | tr -d '"' | tr -d "'"
    return 0
}

host_os_id() {
    if [ "$(host_kernel)" = "Darwin" ]; then echo macos; return 0; fi
    _os_release_value ID | tr '[:upper:]' '[:lower:]'
    return 0
}

host_os_version_id() { _os_release_value VERSION_ID; return 0; }

host_os_name() {
    local name=""
    if [ "$(host_kernel)" = "Darwin" ]; then
        name="macOS $(sw_vers -productVersion 2>/dev/null)"
    else
        name="$(_os_release_value PRETTY_NAME)"
        [ -n "$name" ] || name="$(host_kernel) $(uname -r 2>/dev/null)"
    fi
    printf '%s\n' "$name"
    return 0
}

host_arch() {
    uname -m 2>/dev/null || echo unknown
    return 0
}

host_mem_mb() {
    local value=""
    if [ "$(host_kernel)" = "Darwin" ]; then
        value="$(sysctl -n hw.memsize 2>/dev/null)" || value=""
        case "$value" in ''|*[!0-9]*) value="" ;; *) value=$((value / 1048576)) ;; esac
    elif [ -r "$HOST_MEMINFO_FILE" ]; then
        value="$(awk '/^MemTotal:/ { print int($2 / 1024); exit }' "$HOST_MEMINFO_FILE" 2>/dev/null)" || value=""
    fi
    printf '%s\n' "$value"
    return 0
}

host_cpu_count() {
    local value=""
    value="$(nproc 2>/dev/null)" || value=""
    case "$value" in ''|*[!0-9]*) value="$(getconf _NPROCESSORS_ONLN 2>/dev/null)" || value="" ;; esac
    case "$value" in ''|*[!0-9]*) value="$(sysctl -n hw.ncpu 2>/dev/null)" || value="" ;; esac
    case "$value" in ''|*[!0-9]*) value="" ;; esac
    printf '%s\n' "$value"
    return 0
}

# host_data_disk_free_mb: sets HOST_DISK_FREE_MB and HOST_DISK_SOURCE. With a working Docker
# the free space of Docker's own storage (disk-preflight.sh); without one, the disk Docker
# would use (/var/lib/docker on Linux) or the root disk. Inside WSL the free space of the Windows
# drive counts when it is smaller (disk_limit_to_windows).
HOST_DISK_FREE_MB=""
HOST_DISK_SOURCE=""
host_data_disk_free_mb() {
    local path
    HOST_DISK_FREE_MB=""
    HOST_DISK_SOURCE=""
    if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1 && command -v disk_free_mb >/dev/null 2>&1; then
        disk_free_mb
        disk_limit_to_windows
        HOST_DISK_FREE_MB="$DISK_FREE_MB"
        HOST_DISK_SOURCE="$DISK_FREE_SOURCE"
        [ -z "$HOST_DISK_FREE_MB" ] || return 0
    fi
    for path in /var/lib/docker /var/lib /; do
        if [ -d "$path" ]; then
            HOST_DISK_FREE_MB="$(df -Pk "$path" 2>/dev/null | awk 'NR == 2 && $4 ~ /^[0-9]+$/ { print int($4 / 1024) }')" || HOST_DISK_FREE_MB=""
            if [ -n "$HOST_DISK_FREE_MB" ]; then
                HOST_DISK_SOURCE="$path"
                break
            fi
        fi
    done
    if command -v disk_limit_to_windows >/dev/null 2>&1; then
        DISK_FREE_MB="$HOST_DISK_FREE_MB"
        DISK_FREE_SOURCE="$HOST_DISK_SOURCE"
        disk_limit_to_windows
        HOST_DISK_FREE_MB="$DISK_FREE_MB"
        HOST_DISK_SOURCE="$DISK_FREE_SOURCE"
    fi
    return 0
}

# _host_memory_owner: the start of a sentence about this computer's memory. Windows gives WSL a part of its memory
# (half, unless .wslconfig says otherwise), so inside WSL the figure is not the computer's.
_host_memory_owner() {
    if command -v host_is_wsl >/dev/null 2>&1 && host_is_wsl; then echo "Windows gives this Linux distribution"; else echo "This computer has"; fi
}

# _host_memory_advice: the sentence that follows a low figure inside WSL; nothing elsewhere.
_host_memory_advice() {
    if command -v host_is_wsl >/dev/null 2>&1 && host_is_wsl; then
        echo " To give it more, when the computer has more: set memory=8GB or higher under [wsl2] in the file .wslconfig in your Windows user folder, then run wsl --shutdown in Windows PowerShell (it stops every WSL distribution and Docker Desktop) and start again."
    fi
    return 0
}

# _host_windows_checked_memory: true inside WSL when the Windows installer measured the computer's own memory and it
# meets the minimum (EREZAGENT_HOST_MEM_MB, handed over by install.ps1 and the web installer).
_host_windows_checked_memory() {
    local computer="${EREZAGENT_HOST_MEM_MB:-}"
    case "$computer" in ''|*[!0-9]*) return 1 ;; esac
    [ "$computer" -ge "$HOST_MIN_MEM_MB" ] || return 1
    command -v host_is_wsl >/dev/null 2>&1 && host_is_wsl
}

# host_option_name <skip-hardware-check|force>: the option as the person typed the command that started this run:
# -SkipHardwareCheck / -Force when the Windows installer started it, the Linux spelling otherwise.
host_option_name() {
    if [ "${EREZAGENT_WINDOWS_INSTALLER:-}" = "1" ]; then
        case "$1" in skip-hardware-check) echo "-SkipHardwareCheck" ;; force) echo "-Force" ;; *) echo "-$1" ;; esac
    else
        echo "--$1"
    fi
}

_gb() { LC_ALL=C awk -v mb="$1" 'BEGIN { printf "%.1f GB", mb / 1024 }'; }

# preflight_hardware <install|upgrade|check> <skip-hardware 0|1> <force-disk 0|1>
# Fills PREFLIGHT_PROBLEMS / PREFLIGHT_WARNINGS. Returns 1 when an install must stop.
preflight_hardware() {
    local mode="$1" skip="${2:-0}" force_disk="${3:-0}" mem cpu problems=""
    PREFLIGHT_PROBLEMS=""
    PREFLIGHT_WARNINGS=""
    mem="$(host_mem_mb)"
    cpu="$(host_cpu_count)"
    HOST_DISK_FREE_MB=""
    HOST_DISK_SOURCE=""
    # An upgrade measures the space it downloads into with its own check (disk-preflight.sh).
    [ "$mode" = "upgrade" ] || host_data_disk_free_mb
    if [ -z "$mem" ]; then
        _preflight_add_warning "The memory of this computer could not be measured. ${BRAND_NAME} needs at least 8 GB (16 GB recommended)."
    elif [ "$mem" -lt "$HOST_MIN_MEM_MB" ] && [ "$mem" -ge "$HOST_WSL_MIN_SHARE_MB" ] && _host_windows_checked_memory; then
        _preflight_add_warning "Windows gives this Linux distribution $(_gb "$mem") of the computer's $(_gb "$EREZAGENT_HOST_MEM_MB") and keeps the rest for itself. ${BRAND_NAME} runs, but with 16 GB in the computer its services have more room."
    elif [ "$mem" -lt "$HOST_MIN_MEM_MB" ]; then
        problems="memory"
        _preflight_add_problem "$(_host_memory_owner) $(_gb "$mem") of memory. ${BRAND_NAME} needs at least 8 GB (16 GB recommended); with less, its services are slow or are stopped by the system.$(_host_memory_advice)"
    elif [ "$mem" -lt "$HOST_RECOMMENDED_MEM_MB" ]; then
        _preflight_add_warning "$(_host_memory_owner) $(_gb "$mem") of memory. ${BRAND_NAME} runs with 8 GB, but 16 GB is recommended.$(_host_memory_advice)"
    fi
    if [ -z "$cpu" ]; then
        _preflight_add_warning "The number of CPU cores could not be read. ${BRAND_NAME} needs at least 4."
    elif [ "$cpu" -lt "$HOST_MIN_CPUS" ]; then
        problems="${problems} cpu"
        _preflight_add_problem "This computer has ${cpu} CPU core(s). ${BRAND_NAME} needs at least 4."
    fi
    if [ "$mode" = "upgrade" ]; then
        :
    elif [ -z "$HOST_DISK_FREE_MB" ]; then
        _preflight_add_warning "The free disk space for Docker's data could not be measured. ${BRAND_NAME} needs at least 60 GB free."
    elif [ "$HOST_DISK_FREE_MB" -lt "$HOST_MIN_DISK_MB" ]; then
        if [ "$mode" = "install" ] && [ "$force_disk" = "1" ]; then
            _preflight_add_warning "Only $(_gb "$HOST_DISK_FREE_MB") is free on ${HOST_DISK_SOURCE}; ${BRAND_NAME} needs at least 60 GB free for its images, data and backups. Continuing because $(host_option_name force) was given."
        elif [ "$mode" = "install" ] && [ "$force_disk" = "existing" ]; then
            # Windows: ErezAgent's distribution is already on the computer and holds part of what the floor reserves.
            _preflight_add_warning "Only $(_gb "$HOST_DISK_FREE_MB") is free on ${HOST_DISK_SOURCE}; ${BRAND_NAME} needs at least 60 GB free for its images, data and backups. Continuing because ${BRAND_NAME}'s distribution is already on this computer."
        else
            problems="${problems} disk"
            _preflight_add_problem "Only $(_gb "$HOST_DISK_FREE_MB") is free on ${HOST_DISK_SOURCE}. ${BRAND_NAME} needs at least 60 GB free there for its images, data and backups."
        fi
    fi
    if command -v docker >/dev/null 2>&1; then
        local docker_mem
        docker_mem="$(docker info --format '{{.MemTotal}}' 2>/dev/null | tr -d '\r[:space:]')" || docker_mem=""
        case "$docker_mem" in ''|*[!0-9]*) ;; *)
            docker_mem=$((docker_mem / 1048576))
            if [ "$docker_mem" -gt 0 ] && [ "$docker_mem" -lt "$HOST_MIN_MEM_MB" ] && { [ -z "$mem" ] || [ "$docker_mem" -lt "$mem" ]; }; then
                _preflight_add_warning "Docker may use only $(_gb "$docker_mem") of memory. Give it at least 8 GB (Docker Desktop: Settings > Resources)."
            fi
            ;;
        esac
    fi
    if [ "$mode" != "install" ]; then
        # An upgrade or a check only reports: move the problems to the warnings.
        if [ -n "$PREFLIGHT_PROBLEMS" ]; then
            PREFLIGHT_WARNINGS="${PREFLIGHT_PROBLEMS}${PREFLIGHT_WARNINGS}"
            [ "$mode" = "check" ] || PREFLIGHT_PROBLEMS=""
        fi
        return 0
    fi
    [ -n "$PREFLIGHT_PROBLEMS" ] || return 0
    # --skip-hardware-check covers memory and CPU; the disk floor is overridden by --force (handled above).
    case "$problems" in *disk*) return 1 ;; esac
    [ "$skip" = "1" ] || return 1
    PREFLIGHT_WARNINGS="${PREFLIGHT_PROBLEMS}${PREFLIGHT_WARNINGS}"
    PREFLIGHT_PROBLEMS=""
    _preflight_add_warning "Continuing below the minimum because $(host_option_name skip-hardware-check) was given (for use with ${BRAND_NAME} support only)."
    return 0
}

# ── ports ────────────────────────────────────────────────────────────────────

# _compose_port_specs <compose-file>: every item listed under a `ports:` key.
_compose_port_specs() {
    awk '
        function indent(s) { match(s, /^ */); return RLENGTH }
        {
            if (inports) {
                if ($0 ~ /^[ \t]*(#.*)?$/) next
                if (indent($0) > pind && $0 ~ /^[ ]*-[ ]/) {
                    v = $0
                    sub(/^[ ]*-[ ]*/, "", v)
                    sub(/[ ]+#.*$/, "", v)
                    gsub(/["\047]/, "", v)
                    print v
                    next
                }
                if (indent($0) > pind) next
                inports = 0
            }
            if ($0 ~ /^[ ]*ports:[ ]*$/) { inports = 1; pind = indent($0) }
        }
    ' "$1" 2>/dev/null
    return 0
}

_env_file_value() {
    local file="$1" key="$2"
    [ -f "$file" ] || return 0
    grep -E "^${key}=" "$file" 2>/dev/null | tail -n 1 | cut -d= -f2- | tr -d '\r"' | tr -d "'" | tr -d '[:space:]'
    return 0
}

# _resolve_compose_vars <spec> <env-file>: replaces ${VAR:-default} / ${VAR} with the .env value or the default.
_resolve_compose_vars() {
    local spec="$1" env_file="$2" before inner after name def value
    while :; do
        case "$spec" in *'${'*'}'*) ;; *) break ;; esac
        before="${spec%%\$\{*}"
        inner="${spec#*\$\{}"
        after="${inner#*\}}"
        inner="${inner%%\}*}"
        name="${inner%%[:-]*}"
        def=""
        case "$inner" in *:-*) def="${inner#*:-}" ;; *-*) def="${inner#*-}" ;; esac
        value="$(_env_file_value "$env_file" "$name")"
        [ -n "$value" ] || value="$def"
        spec="${before}${value}${after}"
    done
    printf '%s' "$spec"
}

# compose_published_ports <compose-file> <env-file>: "<host port> <bind address>" per published port.
compose_published_ports() {
    local compose="$1" env_file="$2" spec a b c rest
    [ -f "$compose" ] || return 0
    _compose_port_specs "$compose" | while IFS= read -r spec; do
        [ -n "$spec" ] || continue
        spec="$(_resolve_compose_vars "$spec" "$env_file")"
        spec="${spec%%/*}"
        case "$spec" in *'['*) continue ;; esac
        a="${spec%%:*}"; rest="${spec#*:}"
        if [ "$rest" = "$spec" ]; then continue; fi
        b="${rest%%:*}"; c="${rest#*:}"
        if [ "$c" != "$rest" ]; then
            # address:host:container
            printf '%s %s\n' "${b%%-*}" "$a"
        else
            # host:container
            printf '%s %s\n' "${a%%-*}" "0.0.0.0"
        fi
    done
    return 0
}

# host_ports_ours: the host ports ErezAgent's own containers publish now (re-running over a running install).
host_ports_ours() {
    command -v docker >/dev/null 2>&1 || return 0
    docker ps --filter "name=^erezagent_" --format '{{.Ports}}' 2>/dev/null \
        | tr ',' '\n' | sed -n 's/.*:\([0-9][0-9]*\)->.*/\1/p' | sort -u
    return 0
}

# port_listener <port>: 0 = in use (prints who holds it, when that can be read), 1 = free, 2 = cannot tell.
port_listener() {
    local port="$1" out who=""
    if command -v ss >/dev/null 2>&1; then
        out="$(ss -ltnp 2>/dev/null | awk -v p=":${port}" '$4 ~ p"$" { print; exit }')" || out=""
        if [ -n "$out" ]; then
            who="$(printf '%s' "$out" | sed -n 's/.*users:(("\([^"]*\)",pid=\([0-9]*\).*/\1 (process \2)/p')"
            printf '%s\n' "$who"
            return 0
        fi
        return 1
    fi
    if command -v lsof >/dev/null 2>&1; then
        out="$(lsof -nP -iTCP:"${port}" -sTCP:LISTEN 2>/dev/null | awk 'NR == 2 { print $1 " (process " $2 ")"; exit }')" || out=""
        if [ -n "$out" ]; then printf '%s\n' "$out"; return 0; fi
        # lsof shows only this user's processes without sudo: fall through to a connection test.
    fi
    if command -v netstat >/dev/null 2>&1; then
        if netstat -an 2>/dev/null | grep -i 'listen' | grep -E "[.:]${port}[[:space:]]" >/dev/null; then
            return 0
        fi
        return 1
    fi
    if (exec 3<>"/dev/tcp/127.0.0.1/${port}") >/dev/null 2>&1; then
        return 0
    fi
    return 2
}

_port_purpose() {
    case "$1" in
        80|443) echo "the ${BRAND_NAME} web server" ;;
        *) echo "a service of ${BRAND_NAME}" ;;
    esac
}

# preflight_ports <install|check> <skip 0|1> [compose-file] [env-file]
# Returns 1 when a published port is in use by another program (install stops early).
preflight_ports() {
    local mode="$1" skip="${2:-0}" compose="${3:-docker-compose.yml}" env_file="${4:-.env}" ours list port addr who rc key
    PREFLIGHT_PROBLEMS=""
    PREFLIGHT_WARNINGS=""
    ours=" $(host_ports_ours | tr '\n' ' ') "
    if [ -f "$compose" ]; then
        list="$(compose_published_ports "$compose" "$env_file")"
    else
        list="$(for port in $HOST_DEFAULT_PORTS; do echo "$port 127.0.0.1"; done)"
    fi
    [ -n "$list" ] || return 0
    while read -r port addr; do
        [ -n "$port" ] || continue
        case "$ours" in *" ${port} "*) continue ;; esac
        rc=0
        who="$(port_listener "$port")" || rc=$?
        case "$rc" in
            0)
                key=""
                case "$port" in
                    "$(_env_file_value "$env_file" API_PORT)") key=" (or choose another port with API_PORT in .env)" ;;
                    "$(_env_file_value "$env_file" FRONTEND_PORT)") key=" (or choose another port with FRONTEND_PORT in .env)" ;;
                esac
                _preflight_add_problem "Port ${port} is already used by ${who:-another program} on this computer. It is needed by $(_port_purpose "$port"). Stop or move that program${key}, then run the installer again."
                ;;
            2)
                _preflight_add_warning "Could not check whether port ${port} is free (no ss, lsof or netstat on this computer)."
                ;;
        esac
    done <<EOF
$list
EOF
    [ -n "$PREFLIGHT_PROBLEMS" ] || return 0
    if [ "$skip" = "1" ] && [ "$mode" = "install" ]; then
        PREFLIGHT_WARNINGS="${PREFLIGHT_PROBLEMS}${PREFLIGHT_WARNINGS}"
        PREFLIGHT_PROBLEMS=""
        _preflight_add_warning "Continuing although a port is in use because --skip-port-check was given: starting ${BRAND_NAME} will fail until the port is free."
        return 0
    fi
    return 1
}

# ── Docker itself ────────────────────────────────────────────────────────────

# docker_engine_version: the server (daemon) version, or nothing.
docker_engine_version() {
    docker version --format '{{.Server.Version}}' 2>/dev/null | tr -d '\r[:space:]' | sed -n '1p'
    return 0
}

# preflight_docker_supported: sets DOCKER_KIND (missing | podman | snap | rootless | old | arch | ok)
# and DOCKER_KIND_MESSAGE. Returns 1 for a setup ErezAgent does not support.
preflight_docker_supported() {
    local path real version major arch kernel security
    DOCKER_KIND="ok"
    DOCKER_KIND_MESSAGE=""
    kernel="$(host_kernel)"
    arch="$(host_arch)"
    if [ "$kernel" = "Linux" ]; then
        case "$arch" in
            x86_64|amd64) ;;
            *)
                DOCKER_KIND="arch"
                DOCKER_KIND_MESSAGE="This computer's processor architecture is ${arch}. ${BRAND_NAME}'s images are built for x86_64 (Intel or AMD) only; ARM computers (arm64) are not supported yet. Install ${BRAND_NAME} on an x86_64 machine."
                return 1
                ;;
        esac
    fi
    if ! command -v docker >/dev/null 2>&1; then
        DOCKER_KIND="missing"
        return 1
    fi
    path="$(command -v docker)"
    real="$path"
    if command -v readlink >/dev/null 2>&1; then
        # One level of link is enough for /usr/bin/docker -> podman or -> /snap/bin/... (BSD readlink has no -f before macOS 12.3).
        real="$(readlink "$path" 2>/dev/null || echo "$path")"
        [ -n "$real" ] || real="$path"
    fi
    if docker --version 2>&1 | grep -i podman >/dev/null || [ -f /etc/containers/nodocker ] || case "$real" in *podman*) true ;; *) false ;; esac; then
        DOCKER_KIND="podman"
        DOCKER_KIND_MESSAGE="The 'docker' command on this computer is Podman's Docker emulation (podman-docker), not Docker. ${BRAND_NAME} needs Docker Engine. Remove the podman-docker package and install Docker Engine (see https://docs.docker.com/engine/install/), or let this installer install it (--install-docker)."
        return 1
    fi
    case "$path$real" in
        */snap/*)
            DOCKER_KIND="snap"
            DOCKER_KIND_MESSAGE="Docker on this computer was installed as a snap package. ${BRAND_NAME} does not support the snap version of Docker (it cannot reach folders such as /opt and is updated outside your control). Remove it (sudo snap remove docker) and install Docker Engine from Docker's own repository (https://docs.docker.com/engine/install/), or let this installer do it (--install-docker)."
            return 1
            ;;
    esac
    security="$(docker info --format '{{json .SecurityOptions}}' 2>/dev/null)" || security=""
    case "${security}|${DOCKER_HOST:-}" in
        *rootless*|*"|unix:///run/user/"*|*"|unix:///var/run/user/"*)
            DOCKER_KIND="rootless"
            DOCKER_KIND_MESSAGE="Docker on this computer runs in rootless mode. ${BRAND_NAME} does not support rootless Docker yet (its web server needs ports 80 and 443, and two of its services need the standard Docker socket). Use the standard Docker Engine service (https://docs.docker.com/engine/install/)."
            return 1
            ;;
    esac
    version="$(docker_engine_version)"
    major="${version%%.*}"
    case "$major" in
        ''|*[!0-9]*) ;;
        *)
            if [ "$major" -lt "$DOCKER_MIN_ENGINE_MAJOR" ]; then
                DOCKER_KIND="old"
                DOCKER_KIND_MESSAGE="Docker Engine ${version} is too old: ${BRAND_NAME} needs Docker Engine ${DOCKER_MIN_ENGINE_MAJOR} or newer. Update Docker (Docker Desktop: install the current version; Linux: https://docs.docker.com/engine/install/), then run the installer again."
                return 1
            fi
            ;;
    esac
    return 0
}

# ── start after a restart ────────────────────────────────────────────────────

# compose_services_without_restart <compose-file>: services that have no
# `restart: unless-stopped` / `restart: always` (one per line).
compose_services_without_restart() {
    [ -f "$1" ] || return 0
    awk '
        /^services:[ ]*$/ { insvc = 1; next }
        /^[^ #]/ { if (name != "" && !ok) print name; name = ""; insvc = 0; next }
        insvc && /^  [A-Za-z0-9_.-]+:[ ]*$/ {
            if (name != "" && !ok) print name
            name = $1; sub(/:$/, "", name); ok = 0; next
        }
        insvc && /^    restart:[ ]*["\047]?(unless-stopped|always)["\047]?[ ]*$/ { ok = 1 }
        END { if (name != "" && !ok) print name }
    ' "$1"
    return 0
}

# host_boot_readiness [compose-file]: sets BOOT_READY (yes | no | after_sign_in | with_wsl | unknown) and BOOT_REASON.
# with_wsl: Linux inside WSL with its own Docker Engine. Windows does not start a distribution with the computer by
# itself, and nothing in here can tell whether something in Windows does, so this is never reported as "yes".
host_boot_readiness() {
    local compose="${1:-docker-compose.yml}" state missing
    BOOT_READY="unknown"
    BOOT_REASON=""
    missing="$(compose_services_without_restart "$compose" | tr '\n' ' ' | sed 's/ *$//')"
    if [ "$(host_kernel)" = "Darwin" ] || { command -v docker >/dev/null 2>&1 && docker info --format '{{.OperatingSystem}}' 2>/dev/null | grep 'Docker Desktop' >/dev/null; }; then
        BOOT_READY="after_sign_in"
        BOOT_REASON="Docker Desktop starts only after you sign in to this computer, and only when its setting 'Start Docker Desktop when you sign in' is on (Docker Desktop > Settings > General)."
    elif command -v systemctl >/dev/null 2>&1 && [ -d "${EREZAGENT_SYSTEMD_RUN_DIR:-/run/systemd/system}" ]; then
        state="$(systemctl is-enabled docker.service 2>/dev/null | sed -n '1p')" || state=""
        case "$state" in
            enabled|enabled-runtime)
                if command -v host_is_wsl >/dev/null 2>&1 && host_is_wsl; then
                    BOOT_READY="with_wsl"
                    BOOT_REASON="Docker and every ${BRAND_NAME} service start together with this Linux distribution. The distribution itself starts only when Windows starts it, not with the computer alone."
                else
                    BOOT_READY="yes"
                    BOOT_REASON="Docker starts when the computer starts, and every ${BRAND_NAME} service is set to start again with it."
                fi
                ;;
            *)
                BOOT_READY="no"
                BOOT_REASON="Docker is not set to start when the computer starts (systemctl reports '${state:-unknown}'). To fix it: sudo systemctl enable docker containerd"
                ;;
        esac
    else
        BOOT_REASON="This computer does not use systemd, so whether Docker starts at boot could not be checked. Make sure the Docker service starts with the computer."
    fi
    if [ -n "$missing" ] && [ "$BOOT_READY" != "no" ]; then
        BOOT_READY="no"
        BOOT_REASON="These services are not set to restart by themselves: ${missing}. Use the docker-compose.yml of the release (docker-compose.override.yml may change it)."
    fi
    return 0
}

host_boot_readiness_line() {
    host_boot_readiness "${1:-docker-compose.yml}"
    case "$BOOT_READY" in
        yes) echo "${BRAND_NAME} will start automatically after a restart: yes. ${BOOT_REASON}" ;;
        after_sign_in) echo "${BRAND_NAME} will start automatically after a restart: after you sign in. ${BOOT_REASON}" ;;
        with_wsl) echo "${BRAND_NAME} will start automatically after a restart: when Windows starts this Linux distribution. ${BOOT_REASON}" ;;
        no) echo "${BRAND_NAME} will start automatically after a restart: no. ${BOOT_REASON}" ;;
        *) echo "${BRAND_NAME} will start automatically after a restart: not verified. ${BOOT_REASON}" ;;
    esac
}

# host_firewall_notes: prints plain notes (nothing when there is nothing to say).
host_firewall_notes() {
    local mode
    if command -v systemctl >/dev/null 2>&1; then
        if command -v ufw >/dev/null 2>&1 && [ "$(systemctl is-active ufw 2>/dev/null)" = "active" ]; then
            echo "ufw is active. Docker publishes ${BRAND_NAME}'s ports 80 and 443 directly, so they are reachable from other computers even where ufw would block them; ${BRAND_NAME}'s other ports listen on this computer only."
        fi
        if [ "$(systemctl is-active firewalld 2>/dev/null)" = "active" ]; then
            echo "firewalld is active. Docker manages its own rules for ports 80 and 443; ${BRAND_NAME}'s other ports listen on this computer only."
        fi
    fi
    if command -v getenforce >/dev/null 2>&1; then
        mode="$(getenforce 2>/dev/null)" || mode=""
        if [ "$mode" = "Enforcing" ]; then
            echo "SELinux is enforcing. If a service reports 'permission denied' on a folder it uses (backups, the external recovery folder), give that folder the container label: sudo chcon -Rt svirt_sandbox_file_t <folder>"
        fi
    fi
    return 0
}

# ── the read-only report: install.sh --check ─────────────────────────────────

# install_check_report <compose-file> <env-file>: prints the report. Returns 0 (ready),
# 1 (something would stop the installation) or 2 (ready, with warnings). Changes nothing.
install_check_report() {
    local compose="${1:-docker-compose.yml}" env_file="${2:-.env}" problems=0 warnings=0 line version state
    _ok() { echo "  [OK]    $*"; }
    _no() { echo "  [STOP]  $*"; problems=$((problems + 1)); }
    _note() { echo "  [NOTE]  $*"; warnings=$((warnings + 1)); }
    _lines() {
        local kind="$1" text="$2" l
        while IFS= read -r l; do
            [ -n "$l" ] || continue
            if [ "$kind" = "no" ]; then _no "$l"; else _note "$l"; fi
        done <<EOF
$text
EOF
    }

    echo ""
    echo "  ${BRAND_NAME} readiness check (nothing is changed)"
    echo ""
    _ok "Operating system: $(host_os_name)"
    preflight_docker_supported || true
    if [ "$DOCKER_KIND" = "arch" ]; then
        _no "$DOCKER_KIND_MESSAGE"
    elif [ "$(host_kernel)" = "Darwin" ] && [ "$(host_arch)" = "arm64" ]; then
        _note "This Mac has an Apple processor: ${BRAND_NAME}'s images run through Docker Desktop's x86_64 emulation, which is slower."
    else
        _ok "Processor: $(host_arch)"
    fi

    preflight_hardware check 0 0 || true
    line="$(host_mem_mb)"; [ -z "$line" ] || _ok "Memory: $(_gb "$line")"
    line="$(host_cpu_count)"; [ -z "$line" ] || _ok "CPU cores: ${line}"
    [ -z "$HOST_DISK_FREE_MB" ] || _ok "Free disk for Docker's data: $(_gb "$HOST_DISK_FREE_MB") (${HOST_DISK_SOURCE})"
    line="$(disk_windows_note)"; [ -z "$line" ] || echo "  [INFO]  ${line}"
    _lines no "$PREFLIGHT_PROBLEMS"
    # The warnings list repeats the problems for the check mode; keep only the rest.
    while IFS= read -r line; do
        [ -n "$line" ] || continue
        case "$PREFLIGHT_PROBLEMS" in *"$line"*) continue ;; esac
        _note "$line"
    done <<EOF
$PREFLIGHT_WARNINGS
EOF

    if ! command -v docker >/dev/null 2>&1; then
        if [ "$(host_kernel)" = "Linux" ]; then
            _no "Docker is not installed. The installer can install Docker Engine from Docker's official repository: bash installer/install.sh --install-docker"
        else
            _no "Docker is not installed. Install Docker Desktop (https://docs.docker.com/desktop/), start it, then run the installer."
        fi
    else
        if [ "$DOCKER_KIND" != "ok" ] && [ "$DOCKER_KIND" != "arch" ] && [ -n "$DOCKER_KIND_MESSAGE" ]; then
            _no "$DOCKER_KIND_MESSAGE"
        fi
        version="$(docker --version 2>/dev/null | sed -n '1p')"
        _ok "Docker command: ${version:-present}"
        if docker info >/dev/null 2>&1; then
            _ok "Docker is running (engine $(docker_engine_version))"
        else
            docker_daemon_preflight >/dev/null 2>&1 || true
            _no "${DOCKER_PREFLIGHT_MESSAGE:-Docker is installed but not running.}"
        fi
        if docker compose version >/dev/null 2>&1; then
            if compose_version_preflight >/dev/null 2>&1; then
                _ok "Docker Compose: ${COMPOSE_VERSION_FOUND:-present}"
            else
                _no "${COMPOSE_VERSION_FAIL_MESSAGE}"
            fi
        else
            _no "$(compose_missing_message)"
        fi
    fi

    if command -v systemctl >/dev/null 2>&1 && [ -d "${EREZAGENT_SYSTEMD_RUN_DIR:-/run/systemd/system}" ]; then
        state="$(systemctl is-enabled docker.service 2>/dev/null | sed -n '1p')" || state=""
        echo "  [INFO]  docker.service at boot: ${state:-not installed}; containerd.service at boot: $(systemctl is-enabled containerd.service 2>/dev/null | sed -n '1p')"
    fi

    # Inside WSL: Docker Desktop's integration is used as it is; Docker's own service needs systemd.
    if host_is_wsl; then
        if docker_is_desktop_integration; then
            _note "This is Linux inside WSL and its docker command is Docker Desktop's: Docker Desktop on Windows must be running whenever ${BRAND_NAME} is used."
        elif ! host_systemd_running; then
            _note "$(wsl_systemd_message "$(command -v docker >/dev/null 2>&1 && echo 1 || echo 0)")"
        fi
    fi

    if preflight_ports check 0 "$compose" "$env_file"; then
        _ok "The ports ${BRAND_NAME} publishes are free (or already used by ${BRAND_NAME} itself)."
    fi
    _lines no "$PREFLIGHT_PROBLEMS"
    _lines note "$PREFLIGHT_WARNINGS"

    while IFS= read -r line; do
        [ -n "$line" ] && _note "$line"
    done <<EOF
$(host_firewall_notes)
EOF

    if [ -f "$UPGRADE_MARKER_FILE" ]; then
        _no "An earlier upgrade did not finish (${UPGRADE_MARKER_FILE}). Run bash installer/upgrade.sh to see what happened and choose how to continue."
    fi

    echo ""
    echo "  $(host_boot_readiness_line "$compose")"
    # The line above ran in a sub-shell: read the verdict again here.
    host_boot_readiness "$compose"
    case "$BOOT_READY" in yes|after_sign_in|with_wsl) ;; *) warnings=$((warnings + 1)) ;; esac
    echo ""
    if [ "$problems" -gt 0 ]; then
        echo "  Result: not ready. ${problems} item(s) marked STOP must be fixed before ${BRAND_NAME} can be installed."
        return 1
    fi
    if [ "$warnings" -gt 0 ]; then
        echo "  Result: ready, with ${warnings} note(s) worth reading."
        return 2
    fi
    echo "  Result: ready."
    return 0
}
