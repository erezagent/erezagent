#!/usr/bin/env bash
##############################################################################
# docker-prereq.sh -- is Docker really usable on this machine? (docs/100 9.2 step 1, defect I4)
#
# `docker --version` succeeds on a machine whose Docker daemon is stopped (Docker
# Desktop not started, the service not running, no permission for the socket); the
# install then fails minutes later in `docker compose pull` with a message that
# does not say why. docker_daemon_preflight asks the daemon itself.
#
# Usage:  docker_daemon_preflight || fail "$DOCKER_PREFLIGHT_MESSAGE"
# Sets:   DOCKER_PREFLIGHT_MESSAGE (plain English, one paragraph) when it returns 1.
#
# configured_port <env-file> <KEY> <default>
#   the port an installation was configured with, for health checks and the final
#   addresses: a fixed 3000/8000 was wrong for every installation with other ports.
##############################################################################

DOCKER_PREFLIGHT_MESSAGE=""

# host_is_wsl: this Linux runs inside Windows Subsystem for Linux (WSL_DISTRO_NAME is set by WSL; /proc/version names
# Microsoft). EREZAGENT_PROC_VERSION_FILE lets a test stand in for /proc/version.
host_is_wsl() {
    [ "$(uname -s 2>/dev/null)" = "Linux" ] || return 1
    [ -z "${WSL_DISTRO_NAME:-}" ] || return 0
    grep -i microsoft "${EREZAGENT_PROC_VERSION_FILE:-/proc/version}" >/dev/null 2>&1
}

# wsl_drop_windows_path: inside WSL, removes the folders of the Windows drives (/mnt/c/..., as WSL adds them until
# appendWindowsPath=false takes effect at the next start) from PATH for this script. Otherwise Docker Desktop's Windows
# docker command is found there and taken for a Docker of this Linux. Docker Desktop's WSL integration (under
# /mnt/wsl or /usr/bin) keeps PATH as it is: its credential helper (docker-credential-desktop.exe) lives on Windows.
# EREZAGENT_WSL_MOUNT_ROOT lets a test stand in for /mnt.
wsl_drop_windows_path() {
    host_is_wsl || return 0
    ! docker_is_desktop_integration || return 0
    local root="${EREZAGENT_WSL_MOUNT_ROOT:-/mnt}" kept="" entry rest="${PATH}:"
    while [ -n "$rest" ]; do
        entry="${rest%%:*}"
        rest="${rest#*:}"
        case "$entry" in
            "${root}"/[A-Za-z] | "${root}"/[A-Za-z]/*) continue ;;
        esac
        kept="${kept:+${kept}:}${entry}"
    done
    PATH="$kept"
    export PATH
    hash -r 2>/dev/null || true
}

# host_systemd_running: systemd is the init system of this computer (the folder systemd creates while it runs).
host_systemd_running() {
    [ -d "${EREZAGENT_SYSTEMD_RUN_DIR:-/run/systemd/system}" ]
}

# docker_is_desktop_integration: the docker command in this WSL distribution is Docker Desktop's (its WSL integration
# links it from Docker Desktop's own folder), so the daemon is Docker Desktop on Windows.
docker_is_desktop_integration() {
    local path real
    path="$(command -v docker 2>/dev/null)" || return 1
    real="$path"
    if command -v readlink >/dev/null 2>&1; then
        real="$(readlink "$path" 2>/dev/null || echo "$path")"
    fi
    case "$path $real" in
        *docker-desktop*) return 0 ;;
    esac
    return 1
}

# wsl_systemd_message <docker is already installed 0|1>: what is missing and the exact setting to turn on.
wsl_systemd_message() {
    local installed="${1:-0}" lead
    if [ "$installed" = "1" ]; then
        lead="Docker is installed, but its service cannot start: this is Linux inside WSL and systemd is not running."
    else
        lead="Docker was not installed: this is Linux inside WSL and systemd is not running, so Docker's service could not start."
    fi
    printf '%s Turn systemd on: add these two lines to /etc/wsl.conf (sudo nano /etc/wsl.conf):\n    [boot]\n    systemd=true\n  Then, in Windows PowerShell, run: wsl --shutdown   Open this Linux distribution again and run this installer again. If you use Docker Desktop on Windows, you can instead turn on its WSL integration for this distribution (Docker Desktop > Settings > Resources > WSL integration): the docker command is then available here and this installer uses it as it is.' "$lead"
}

docker_daemon_preflight() {
    local output
    DOCKER_PREFLIGHT_MESSAGE=""
    if output="$(docker info 2>&1 >/dev/null)"; then
        return 0
    fi
    case "$output" in
        *"ermission denied"*)
            DOCKER_PREFLIGHT_MESSAGE="Docker is installed but this user may not use it. Run this script with sudo (recommended), or add the user to the 'docker' group (sudo usermod -aG docker \$USER, then sign in again). Note that membership of the 'docker' group gives an account full control of this computer, the same as root."
            ;;
        *)
            case "$(uname -s 2>/dev/null)" in
                Darwin)
                    DOCKER_PREFLIGHT_MESSAGE="Docker is installed but the Docker daemon is not answering. Start Docker Desktop, wait until it says it is running, then run this script again."
                    ;;
                MINGW*|MSYS*|CYGWIN*)
                    DOCKER_PREFLIGHT_MESSAGE="Docker is installed but the Docker daemon is not answering. Start Docker Desktop (it needs WSL 2 and CPU virtualization turned on in the BIOS), wait until it says it is running, then run this script again. Use install.ps1 on Windows."
                    ;;
                *)
                    if host_is_wsl && docker_is_desktop_integration; then
                        DOCKER_PREFLIGHT_MESSAGE="Docker is installed but the Docker daemon is not answering. The docker command in this WSL distribution is Docker Desktop's: start Docker Desktop on Windows, wait until it says it is running, and make sure WSL integration is on for this distribution (Docker Desktop > Settings > Resources > WSL integration), then run this script again."
                    elif host_is_wsl && ! host_systemd_running; then
                        DOCKER_PREFLIGHT_MESSAGE="$(wsl_systemd_message 1)"
                    else
                        DOCKER_PREFLIGHT_MESSAGE="Docker is installed but the Docker daemon is not answering. Start it (sudo systemctl start docker) and have it start with the computer (sudo systemctl enable docker containerd), then run this script again. If it does not start, 'sudo journalctl -u docker --no-pager | tail -n 30' shows why."
                    fi
                    ;;
            esac
            ;;
    esac
    return 1
}

# docker_missing_message / compose_missing_message: what to do when the docker command or the
# Compose plugin is not installed, in plain words with the next step for this kind of computer.
docker_missing_message() {
    case "$(uname -s 2>/dev/null)" in
        Darwin) echo "Docker is not installed. Install Docker Desktop for Mac (https://docs.docker.com/desktop/setup/install/mac-install/), start it and wait until it says it is running, then run this script again." ;;
        Linux) echo "Docker is not installed. This installer can install Docker Engine from Docker's official repository: run it again with --install-docker (or answer yes when asked). Instructions for doing it yourself: https://docs.docker.com/engine/install/" ;;
        *) echo "Docker is not installed. Install Docker Engine 24 or newer (https://docs.docker.com/engine/install/), then run this script again." ;;
    esac
}

# docker_distro_family: "apt" for Ubuntu, Debian and their derivatives (ID or ID_LIKE of /etc/os-release), "dnf" for the
# RHEL family (RHEL, Rocky Linux, AlmaLinux, CentOS Stream, Fedora and derivatives that say so), else nothing.
docker_distro_family() {
    local file="${EREZAGENT_OS_RELEASE_FILE:-/etc/os-release}" id="" like="" word
    [ -f "$file" ] || return 0
    id="$(grep -E '^ID=' "$file" 2>/dev/null | head -n 1 | cut -d= -f2- | tr -d '"' | tr '[:upper:]' '[:lower:]')" || id=""
    like="$(grep -E '^ID_LIKE=' "$file" 2>/dev/null | head -n 1 | cut -d= -f2- | tr -d '"' | tr '[:upper:]' '[:lower:]')" || like=""
    for word in $id $like; do
        case "$word" in
            ubuntu|debian) echo apt; return 0 ;;
            rhel|rocky|almalinux|centos|fedora) echo dnf; return 0 ;;
        esac
    done
    return 0
}

compose_missing_message() {
    case "$(uname -s 2>/dev/null)" in
        Darwin) echo "Docker Compose was not found. It is part of Docker Desktop: install or update Docker Desktop, then run this script again." ;;
        Linux)
            case "$(docker_distro_family)" in
                apt) echo "Docker Compose (the docker-compose-plugin package) was not found. Run this installer with --install-docker to add it from Docker's official repository, or install it yourself: sudo apt-get install docker-compose-plugin" ;;
                dnf) echo "Docker Compose (the docker-compose-plugin package) was not found. Run this installer with --install-docker to add it from Docker's official repository, or install it yourself: sudo dnf install docker-compose-plugin" ;;
                *) echo "Docker Compose (the docker-compose-plugin package) was not found. Install it from Docker's repository for your distribution (https://docs.docker.com/compose/install/linux/), then run this script again." ;;
            esac
            ;;
        *) echo "Docker Compose v2 was not found. Install the Docker Compose plugin (https://docs.docker.com/compose/install/), then run this script again." ;;
    esac
}

configured_port() {
    local file="${1:-.env}" key="${2:-}" fallback="${3:-}" value=""
    if [ -f "$file" ]; then
        value="$(grep -E "^${key}=" "$file" 2>/dev/null | tail -n 1 | cut -d= -f2- | tr -d '\r"' | tr -d '[:space:]' || true)"
    fi
    case "$value" in
        ''|*[!0-9]*) value="" ;;
    esac
    if [ -n "$value" ] && [ "$value" -ge 1 ] && [ "$value" -le 65535 ]; then
        printf '%s\n' "$value"
    else
        printf '%s\n' "$fallback"
    fi
}
