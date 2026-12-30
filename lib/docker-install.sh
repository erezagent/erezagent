#!/usr/bin/env bash
##############################################################################
# docker-install.sh -- install Docker Engine on Linux from Docker's official
# package repository, only with the person's consent.
#
# Supported: Debian and Ubuntu (apt), RHEL, Rocky Linux, AlmaLinux, CentOS Stream
# and Fedora (dnf), and distributions that say they are based on one of them (ID_LIKE
# in /etc/os-release, for example Linux Mint or Pop!_OS on Ubuntu). Version floors:
# Ubuntu 22.04, Debian 12, RHEL and its relatives 9, Fedora 40. Below a floor, or on
# anything else: the official instructions link, and stop; nothing is installed.
#
# What it does (each command is shown before it runs and logged, with secrets
# redacted, to install-state/install.log):
#   1. the tools it needs (ca-certificates, curl, gnupg, openssl) from the distribution;
#   2. downloads Docker's repository signing key and checks its fingerprint
#      against the value Docker publishes. A different key stops everything:
#      nothing is installed (fail closed). A remote script is never piped into a
#      shell, and the "get.docker.com" convenience script is not used (Docker
#      itself says it is not meant for production);
#   3. adds Docker's repository with that key, installs docker-ce, docker-ce-cli,
#      containerd.io, docker-buildx-plugin and docker-compose-plugin (only
#      docker-compose-plugin and docker-buildx-plugin when Docker itself is already
#      there and only Compose is missing);
#   4. systemctl enable --now docker containerd: Docker runs now and starts with
#      the computer.
# Running it again is safe: every step checks or overwrites with the same content.
#
# Before anything is installed the plan checks, without changing anything: that the
# distribution and its version are supported, that sudo works without a password prompt
# the run cannot answer, and, inside WSL, that systemd is running (Docker's service
# cannot start without it). The package manager runs without questions and waits for
# another package manager that is running (an automatic update after a first start).
#
# Key fingerprints (both read 2026-11-23):
#   apt (Debian/Ubuntu) key https://download.docker.com/linux/{debian,ubuntu}/gpg:
#     9DC8 5822 9FC7 DD38 854A E2D8 8D81 803C 0EBF CD88 -- Docker's own install
#     documentation (docker/docs, engine/install/debian.md and ubuntu.md, "Verify that
#     you now have the key with the fingerprint ..."; https://github.com/docker/docs/pull/11990
#     shows those lines). The current pages no longer print it; the key is unchanged.
#   rpm (RHEL/CentOS/Fedora) key https://download.docker.com/linux/{rhel,centos,fedora}/gpg:
#     060A 61C5 1B55 8A7F 742B 77AA C52F EB6B 621E 9F35 -- "If prompted to accept the GPG
#     key, verify that the fingerprint matches ..." on
#     https://docs.docker.com/engine/install/rhel/ , /centos/ and /fedora/.
#
# bash 3.2 compatible syntax (it only runs on Linux). Requires: info(), warn().
##############################################################################
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/brand.sh"
# shellcheck source=brand.sh
if [ -z "${BRAND_LOADED:-}" ] && [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib

# The fingerprints of Docker's public package-signing keys (published by Docker, not secrets).
DOCKER_APT_KEY_FINGERPRINT="9DC858229FC7DD38854AE2D88D81803C0EBFCD88"  # gitleaks:allow
DOCKER_RPM_KEY_FINGERPRINT="060A61C51B558A7F742B77AAC52FEB6B621E9F35"  # gitleaks:allow
DOCKER_DOWNLOAD_BASE="https://download.docker.com/linux"
DOCKER_INSTALL_DOCS_URL="https://docs.docker.com/engine/install/"
INSTALL_LOG_FILE="${INSTALL_LOG_FILE:-install-state/install.log}"

DOCKER_INSTALL_FAMILY=""   # apt | dnf | unsupported
DOCKER_INSTALL_DISTRO=""   # the folder under download.docker.com/linux/
DOCKER_INSTALL_SUITE=""    # apt: the release code name
DOCKER_INSTALL_PACKAGES=""
DOCKER_INSTALL_MESSAGE=""
DOCKER_SUDO=""
DOCKER_INSTALLED_THIS_RUN=0   # set to 1 when this run installed Docker (the later messages must stay truthful)

# Version floors (the first release Docker's repository and this installer are used with).
DOCKER_FLOOR_UBUNTU="22.04"
DOCKER_FLOOR_DEBIAN="12"
DOCKER_FLOOR_RHEL="9"
DOCKER_FLOOR_FEDORA="40"
# Release code names older than the floors (a derivative names the release it is built on, not its own version).
DOCKER_UBUNTU_BELOW_FLOOR="trusty xenial bionic focal groovy hirsute impish"
DOCKER_DEBIAN_BELOW_FLOOR="wheezy jessie stretch buster bullseye"

# install_log <text>: appends one line to the install log, with anything that looks like a secret redacted.
install_log() {
    local dir
    dir="$(dirname "$INSTALL_LOG_FILE")"
    mkdir -p "$dir" 2>/dev/null || return 0
    printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$1" \
        | sed -E 's/(([Pp][Aa][Ss][Ss]([Ww][Oo][Rr][Dd])?|[Tt][Oo][Kk][Ee][Nn]|[Ss][Ee][Cc][Rr][Ee][Tt]|[Aa][Pp][Ii]_?[Kk][Ee][Yy]|[Aa][Uu][Tt][Hh][Oo][Rr][Ii][Zz][Aa][Tt][Ii][Oo][Nn]|[Bb][Ee][Aa][Rr][Ee][Rr])[A-Za-z_]*[=: ]+)[^ ]+/\1<redacted>/g' \
        >> "$INSTALL_LOG_FILE" 2>/dev/null || true
    return 0
}

# _di_run <command...>: shows, logs and runs one command. Returns its exit code.
_di_run() {
    local rc=0
    echo "    + $*"
    install_log "run: $*"
    "$@" || rc=$?
    install_log "exit ${rc}: $*"
    return "$rc"
}

# docker_install_sudo: "" as root, "sudo" otherwise. Returns 1 when neither is possible.
docker_install_sudo() {
    if [ "$(id -u 2>/dev/null)" = "0" ]; then
        DOCKER_SUDO=""
        return 0
    fi
    if command -v sudo >/dev/null 2>&1; then
        DOCKER_SUDO="sudo"
        return 0
    fi
    return 1
}

_di_sudo() {
    if [ -n "$DOCKER_SUDO" ]; then
        _di_run "$DOCKER_SUDO" "$@"
    else
        _di_run "$@"
    fi
}

# _di_version_ge <version> <floor>: true when the version (major.minor) is at or above the floor. A version that is
# empty or not numeric is never below a floor (what cannot be read does not stop an installation).
_di_version_ge() {
    local have="$1" floor="$2" hmaj hmin fmaj fmin
    hmaj="${have%%.*}"
    hmin="${have#*.}"
    [ "$hmin" != "$have" ] || hmin=0
    hmin="${hmin%%.*}"
    fmaj="${floor%%.*}"
    fmin="${floor#*.}"
    [ "$fmin" != "$floor" ] || fmin=0
    case "$hmaj" in ''|*[!0-9]*) return 0 ;; esac
    case "$hmin" in ''|*[!0-9]*) hmin=0 ;; esac
    # Plain decimal numbers: a leading zero (22.04) must not be read as octal.
    hmaj=$((10#$hmaj)); hmin=$((10#$hmin)); fmaj=$((10#$fmaj)); fmin=$((10#$fmin))
    if [ "$hmaj" -gt "$fmaj" ]; then return 0; fi
    if [ "$hmaj" -lt "$fmaj" ]; then return 1; fi
    [ "$hmin" -ge "$fmin" ]
}

# _di_word_in <word> <space separated list>
_di_word_in() {
    case " $2 " in *" $1 "*) return 0 ;; esac
    return 1
}

# docker_install_plan <only_compose 0|1>: sets DOCKER_INSTALL_FAMILY/DISTRO/SUITE/PACKAGES.
# The distribution is matched by ID, then by ID_LIKE (a derivative such as Linux Mint names the distribution it is
# built on). DOCKER_INSTALL_FAMILY ends as apt, dnf, below_floor (a supported distribution older than the floor) or
# unsupported; the last two return 1 with DOCKER_INSTALL_MESSAGE.
docker_install_plan() {
    local only_compose="${1:-0}" id like version base="" word below=0
    id="$(host_os_id)"
    like="$(_os_release_value ID_LIKE | tr '[:upper:]' '[:lower:]')"
    version="$(host_os_version_id)"
    DOCKER_INSTALL_FAMILY="unsupported"
    DOCKER_INSTALL_DISTRO=""
    DOCKER_INSTALL_SUITE=""
    DOCKER_INSTALL_MESSAGE=""
    case "$id" in
        ubuntu|debian|rhel|rocky|almalinux|centos|fedora) base="$id" ;;
        *)
            for word in $like; do
                case "$word" in
                    ubuntu|debian) base="$word"; break ;;
                    rhel|centos) base="rhel"; break ;;
                esac
            done
            ;;
    esac
    case "$base" in
        ubuntu)
            DOCKER_INSTALL_FAMILY="apt"; DOCKER_INSTALL_DISTRO="ubuntu"
            DOCKER_INSTALL_SUITE="$(_os_release_value UBUNTU_CODENAME)"
            if [ "$id" = "ubuntu" ]; then
                [ -n "$DOCKER_INSTALL_SUITE" ] || DOCKER_INSTALL_SUITE="$(_os_release_value VERSION_CODENAME)"
                _di_version_ge "$version" "$DOCKER_FLOOR_UBUNTU" || below=1
            elif _di_word_in "$DOCKER_INSTALL_SUITE" "$DOCKER_UBUNTU_BELOW_FLOOR"; then
                below=1
            fi
            ;;
        debian)
            DOCKER_INSTALL_FAMILY="apt"; DOCKER_INSTALL_DISTRO="debian"
            if [ "$id" = "debian" ]; then
                DOCKER_INSTALL_SUITE="$(_os_release_value VERSION_CODENAME)"
                _di_version_ge "$version" "$DOCKER_FLOOR_DEBIAN" || below=1
            else
                # A Debian derivative has release names of its own: only the name of the Debian release it is built on
                # (DEBIAN_CODENAME) or a Debian name itself can pick Docker's repository.
                DOCKER_INSTALL_SUITE="$(_os_release_value DEBIAN_CODENAME)"
                if [ -z "$DOCKER_INSTALL_SUITE" ]; then
                    DOCKER_INSTALL_SUITE="$(_os_release_value VERSION_CODENAME)"
                    _di_word_in "$DOCKER_INSTALL_SUITE" "bullseye bookworm trixie" || DOCKER_INSTALL_SUITE=""
                fi
                if _di_word_in "$DOCKER_INSTALL_SUITE" "$DOCKER_DEBIAN_BELOW_FLOOR"; then below=1; fi
            fi
            ;;
        rhel|rocky|almalinux)
            # Docker publishes packages for RHEL; Rocky Linux and AlmaLinux are binary compatible with it.
            DOCKER_INSTALL_FAMILY="dnf"; DOCKER_INSTALL_DISTRO="rhel"
            _di_version_ge "$version" "$DOCKER_FLOOR_RHEL" || below=1
            ;;
        centos)
            DOCKER_INSTALL_FAMILY="dnf"; DOCKER_INSTALL_DISTRO="centos"
            _di_version_ge "$version" "$DOCKER_FLOOR_RHEL" || below=1
            ;;
        fedora)
            DOCKER_INSTALL_FAMILY="dnf"; DOCKER_INSTALL_DISTRO="fedora"
            _di_version_ge "$version" "$DOCKER_FLOOR_FEDORA" || below=1
            ;;
    esac
    if [ "$DOCKER_INSTALL_FAMILY" = "apt" ] && [ -z "$DOCKER_INSTALL_SUITE" ]; then
        DOCKER_INSTALL_FAMILY="unsupported"
    fi
    if [ "$DOCKER_INSTALL_FAMILY" != "unsupported" ] && [ "$below" = "1" ]; then
        DOCKER_INSTALL_FAMILY="below_floor"
        DOCKER_INSTALL_MESSAGE="This computer runs $(host_os_name)${version:+, version ${version}}. This installer sets up Docker on Ubuntu ${DOCKER_FLOOR_UBUNTU} or newer, Debian ${DOCKER_FLOOR_DEBIAN} or newer, RHEL, Rocky Linux, AlmaLinux and CentOS Stream ${DOCKER_FLOOR_RHEL} or newer, and Fedora ${DOCKER_FLOOR_FEDORA} or newer; it does not set it up on older versions. Update this computer to a supported version, or install Docker Engine 24 or newer and the Docker Compose plugin yourself by following Docker's official instructions for your distribution (${DOCKER_INSTALL_DOCS_URL}), then run this installer again. Nothing was installed."
        return 1
    fi
    if [ "$DOCKER_INSTALL_FAMILY" = "unsupported" ]; then
        DOCKER_INSTALL_MESSAGE="This installer can install Docker on Ubuntu, Debian, RHEL, Rocky Linux, AlmaLinux, CentOS Stream and Fedora. This computer runs $(host_os_name)${like:+ (similar to ${like})}${version:+, version ${version}}. Install Docker Engine 24 or newer and the Docker Compose plugin by following Docker's official instructions for your distribution (${DOCKER_INSTALL_DOCS_URL}), then run this installer again."
        return 1
    fi
    if [ "$only_compose" = "1" ]; then
        DOCKER_INSTALL_PACKAGES="docker-buildx-plugin docker-compose-plugin"
    else
        DOCKER_INSTALL_PACKAGES="docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin"
    fi
    return 0
}

docker_install_print_plan() {
    local prefix="${DOCKER_SUDO:+sudo }" starts="the computer"
    if host_is_wsl; then starts="this Linux distribution"; fi
    echo ""
    echo "  This installer can set up Docker on this computer from Docker's official package repository."
    echo "  It will:"
    if [ "$DOCKER_INSTALL_FAMILY" = "apt" ]; then
        echo "    - install the tools it needs: ca-certificates, curl, gnupg, openssl"
        echo "    - download Docker's signing key and check that its fingerprint is ${DOCKER_APT_KEY_FINGERPRINT}"
        echo "    - add Docker's repository: /etc/apt/sources.list.d/docker.sources (key: /etc/apt/keyrings/docker.asc)"
        echo "    - install: ${DOCKER_INSTALL_PACKAGES}"
    else
        echo "    - install the tools it needs: ca-certificates, curl, gnupg2, openssl"
        echo "    - download Docker's signing key and check that its fingerprint is ${DOCKER_RPM_KEY_FINGERPRINT}"
        echo "    - add Docker's repository: /etc/yum.repos.d/docker-ce.repo (key: /etc/pki/rpm-gpg/docker-ce.gpg)"
        echo "    - install: ${DOCKER_INSTALL_PACKAGES}"
    fi
    echo "    - turn Docker on now and at every start of ${starts}: ${prefix}systemctl enable --now docker containerd"
    echo "  Every command is shown before it runs and written to ${INSTALL_LOG_FILE}."
    if [ -n "$DOCKER_SUDO" ] && [ "${DOCKER_SUDO_NEEDS_PASSWORD:-0}" = "1" ]; then
        echo "  sudo will ask for your password."
    fi
    echo ""
}

# _di_key_fingerprints <key-file>: the primary-key fingerprints in the file, one per line (uppercase).
_di_key_fingerprints() {
    local out
    out="$(gpg --batch --show-keys --with-colons "$1" 2>/dev/null)" \
        || out="$(gpg --batch --with-colons --import-options show-only --import "$1" 2>/dev/null)" \
        || out=""
    printf '%s\n' "$out" | awk -F: '$1 == "pub" { want = 1; next } $1 == "fpr" && want { print toupper($10); want = 0 }'
    return 0
}

# _di_fetch_verified_key <url> <expected-fingerprint> <destination>
_di_fetch_verified_key() {
    local url="$1" expected="$2" dest="$3" found
    _di_run curl -fsSL --proto '=https' --tlsv1.2 --max-time 120 -o "$dest" "$url" || {
        DOCKER_INSTALL_MESSAGE="Docker's signing key could not be downloaded from ${url}. Check the internet connection (and a proxy, if there is one). Nothing was installed."
        return 1
    }
    found="$(_di_key_fingerprints "$dest")"
    install_log "key fingerprint(s) found: $(printf '%s' "$found" | tr '\n' ' ')"
    if [ -z "$found" ] || ! printf '%s\n' "$found" | grep -qxF "$expected"; then
        DOCKER_INSTALL_MESSAGE="The key downloaded from ${url} does not have the fingerprint Docker publishes (${expected}; found: $(printf '%s' "${found:-none}" | tr '\n' ' ')). It was not trusted and nothing was installed. This can mean the download was changed on its way; try again later or from another network, and contact support if it persists."
        return 1
    fi
    echo "    Key fingerprint verified: ${expected}"
    return 0
}

# The package manager must never wait for an answer: DEBIAN_FRONTEND=noninteractive, and it waits (up to five minutes)
# for another package manager that holds the lock (the automatic update of a freshly started machine).
_di_apt_get() {
    _di_sudo env DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 "$@"
}

_di_apt() {
    local work="$1" arch sources
    _di_apt_get update || return 1
    _di_apt_get install -y ca-certificates curl gnupg openssl || return 1
    _di_fetch_verified_key "${DOCKER_DOWNLOAD_BASE}/${DOCKER_INSTALL_DISTRO}/gpg" "$DOCKER_APT_KEY_FINGERPRINT" "${work}/docker.asc" || return 2
    _di_sudo install -m 0755 -d /etc/apt/keyrings || return 1
    _di_sudo install -m 0644 "${work}/docker.asc" /etc/apt/keyrings/docker.asc || return 1
    arch="$(dpkg --print-architecture 2>/dev/null)" || arch="amd64"
    sources="${work}/docker.sources"
    {
        echo "Types: deb"
        echo "URIs: ${DOCKER_DOWNLOAD_BASE}/${DOCKER_INSTALL_DISTRO}"
        echo "Suites: ${DOCKER_INSTALL_SUITE}"
        echo "Components: stable"
        echo "Architectures: ${arch}"
        echo "Signed-By: /etc/apt/keyrings/docker.asc"
    } > "$sources"
    _di_sudo install -m 0644 "$sources" /etc/apt/sources.list.d/docker.sources || return 1
    _di_apt_get update || return 1
    # A fixed list of package names, split on purpose.
    # shellcheck disable=SC2086
    _di_apt_get install -y $DOCKER_INSTALL_PACKAGES || return 1
    return 0
}

_di_dnf() {
    local work="$1" repo
    _di_sudo dnf -y install ca-certificates curl gnupg2 openssl || return 1
    _di_fetch_verified_key "${DOCKER_DOWNLOAD_BASE}/${DOCKER_INSTALL_DISTRO}/gpg" "$DOCKER_RPM_KEY_FINGERPRINT" "${work}/docker-ce.gpg" || return 2
    _di_sudo install -m 0755 -d /etc/pki/rpm-gpg || return 1
    _di_sudo install -m 0644 "${work}/docker-ce.gpg" /etc/pki/rpm-gpg/docker-ce.gpg || return 1
    _di_sudo rpm --import /etc/pki/rpm-gpg/docker-ce.gpg || return 1
    repo="${work}/docker-ce.repo"
    {
        echo "[docker-ce-stable]"
        echo "name=Docker CE Stable - \$basearch"
        echo "baseurl=${DOCKER_DOWNLOAD_BASE}/${DOCKER_INSTALL_DISTRO}/\$releasever/\$basearch/stable"
        echo "enabled=1"
        echo "gpgcheck=1"
        echo "gpgkey=file:///etc/pki/rpm-gpg/docker-ce.gpg"
    } > "$repo"
    if [ -f /etc/yum.repos.d/docker-ce.repo ] && ! cmp -s "$repo" /etc/yum.repos.d/docker-ce.repo; then
        _di_sudo cp /etc/yum.repos.d/docker-ce.repo /etc/yum.repos.d/docker-ce.repo.erezagent-backup || return 1
    fi
    _di_sudo install -m 0644 "$repo" /etc/yum.repos.d/docker-ce.repo || return 1
    # A fixed list of package names, split on purpose.
    # shellcheck disable=SC2086
    _di_sudo dnf -y install $DOCKER_INSTALL_PACKAGES || return 1
    return 0
}

# docker_install_run: runs the plan. Returns 0 when Docker is installed and running.
docker_install_run() {
    local work rc=0
    work="$(mktemp -d 2>/dev/null)" || { DOCKER_INSTALL_MESSAGE="A temporary folder could not be created. Nothing was installed."; return 1; }
    install_log "Docker installation started on $(host_os_name) ($(host_arch)); packages: ${DOCKER_INSTALL_PACKAGES}"
    if [ "$DOCKER_INSTALL_FAMILY" = "apt" ]; then
        _di_apt "$work" || rc=$?
    else
        _di_dnf "$work" || rc=$?
    fi
    rm -rf "$work"
    if [ "$rc" -eq 2 ]; then
        install_log "stopped: ${DOCKER_INSTALL_MESSAGE}"
        return 1
    fi
    if [ "$rc" -ne 0 ]; then
        DOCKER_INSTALL_MESSAGE="Installing Docker did not complete (see the messages above and ${INSTALL_LOG_FILE}). If the package manager reports a conflict with packages such as docker.io, podman, buildah or runc, remove those first (Docker's instructions: ${DOCKER_INSTALL_DOCS_URL}), then run this installer again."
        install_log "stopped: installation failed"
        return 1
    fi
    DOCKER_INSTALLED_THIS_RUN=1
    if command -v systemctl >/dev/null 2>&1; then
        _di_sudo systemctl enable --now docker containerd || {
            if host_is_wsl && ! host_systemd_running; then
                DOCKER_INSTALL_MESSAGE="$(wsl_systemd_message 1)"
            else
                DOCKER_INSTALL_MESSAGE="Docker was installed but could not be started (sudo systemctl status docker shows why)."
            fi
            return 1
        }
    fi
    install_log "Docker installation finished"
    return 0
}

# docker_install_sudo_ready <interactive 0|1>: sudo (when it is needed) works here. `sudo -n true` asks without a
# password prompt: when that fails, an interactive run gets a note in the plan (sudo will ask for the password) and an
# unattended run, which cannot answer a prompt, stops with the way out. Returns 1 with DOCKER_INSTALL_MESSAGE.
DOCKER_SUDO_NEEDS_PASSWORD=0
docker_install_sudo_ready() {
    local interactive="${1:-0}"
    DOCKER_SUDO_NEEDS_PASSWORD=0
    [ -n "$DOCKER_SUDO" ] || return 0
    if "$DOCKER_SUDO" -n true >/dev/null 2>&1; then
        return 0
    fi
    if [ "$interactive" = "1" ]; then
        DOCKER_SUDO_NEEDS_PASSWORD=1
        return 0
    fi
    DOCKER_INSTALL_MESSAGE="Installing Docker needs administrator rights, and sudo asks for a password here, which an unattended run cannot give. Run this installer as root (sudo bash install.sh ...), or give this account sudo without a password, or run it in a terminal. Nothing was installed."
    return 1
}

# docker_install_offer <interactive 0|1> <consent 0|1> <only_compose 0|1>
# Checks first (supported distribution and version, systemd inside WSL, an unattended run without consent, sudo), then
# shows the plan, asks (or uses the consent given by --install-docker / --yes) and installs. Nothing is changed
# before the person agrees. Returns 0 when Docker was installed, 1 when it was not (DOCKER_INSTALL_MESSAGE says why).
docker_install_offer() {
    local interactive="$1" consent="$2" only_compose="${3:-0}" answer=""
    if [ "$(host_kernel)" != "Linux" ]; then
        DOCKER_INSTALL_MESSAGE="$(docker_missing_message)"
        return 1
    fi
    docker_install_plan "$only_compose" || return 1
    if host_is_wsl && ! host_systemd_running; then
        DOCKER_INSTALL_MESSAGE="$(wsl_systemd_message 0) Nothing was installed."
        return 1
    fi
    if [ "$consent" != "1" ] && [ "$interactive" != "1" ]; then
        DOCKER_INSTALL_MESSAGE="Docker is needed and was not installed, because this run is unattended and did not give permission. To let the installer install it, add --install-docker (or --yes). Nothing was installed."
        return 1
    fi
    if ! docker_install_sudo; then
        DOCKER_INSTALL_MESSAGE="Installing Docker needs administrator rights: run this installer as root or install sudo. Nothing was installed."
        return 1
    fi
    docker_install_sudo_ready "$interactive" || return 1
    docker_install_print_plan
    if [ "$consent" != "1" ]; then
        read -rp "  Install Docker now? [y/N]: " answer || answer=""
        case "$answer" in
            y|Y|yes|YES) ;;
            *)
                DOCKER_INSTALL_MESSAGE="Docker was not installed (you chose not to). Install it yourself (${DOCKER_INSTALL_DOCS_URL}), then run this installer again."
                return 1
                ;;
        esac
    fi
    docker_install_run
}

# docker_enable_at_boot_offer <interactive 0|1> <consent 0|1>: on a systemd Linux host where
# docker.service is not enabled, offers to turn on starting Docker with the computer.
docker_enable_at_boot_offer() {
    local interactive="$1" consent="$2" state answer=""
    [ "$(host_kernel)" = "Linux" ] || return 0
    command -v systemctl >/dev/null 2>&1 && [ -d "${EREZAGENT_SYSTEMD_RUN_DIR:-/run/systemd/system}" ] || return 0
    # Docker Desktop's WSL integration: the daemon is Docker Desktop on Windows, which has its own start-up setting;
    # there is no docker.service in this distribution to turn on.
    if host_is_wsl && docker_is_desktop_integration; then return 0; fi
    state="$(systemctl is-enabled docker.service 2>/dev/null | sed -n '1p')" || state=""
    case "$state" in enabled|enabled-runtime) return 0 ;; esac
    local with="the computer"
    if host_is_wsl; then with="this Linux distribution"; fi
    warn "Docker is not set to start with ${with}, so ${BRAND_NAME} would stay off after a restart."
    if [ "$consent" != "1" ]; then
        if [ "$interactive" != "1" ]; then
            warn "To fix it: sudo systemctl enable docker containerd   (or run the installer with --yes)."
            return 0
        fi
        read -rp "  Turn on starting Docker with ${with} (systemctl enable docker containerd)? [Y/n]: " answer || answer=""
        case "$answer" in n|N|no|NO) warn "Left as it is. To change it later: sudo systemctl enable docker containerd"; return 0 ;; esac
    fi
    docker_install_sudo || { warn "Run as root to change it: systemctl enable docker containerd"; return 0; }
    _di_sudo systemctl enable docker containerd || warn "Could not change it. Run: sudo systemctl enable docker containerd"
    return 0
}

# docker_access_offer <interactive 0|1> <assume_yes 0|1> <add_group 0|1>
# This account may not use Docker (and is not root). Explains the two ways and sets
# DOCKER_ACCESS_ACTION to "sudo" (run this installation with sudo) or "stop".
# Adding the account to the 'docker' group happens only when asked for explicitly
# (--add-docker-group, or choice 2), because that group is equivalent to root.
DOCKER_ACCESS_ACTION=""
docker_access_offer() {
    local interactive="$1" assume_yes="$2" add_group="$3" answer="" who
    who="${USER:-$(id -un 2>/dev/null)}"
    DOCKER_ACCESS_ACTION="stop"
    if ! command -v sudo >/dev/null 2>&1; then
        warn "This account (${who}) may not use Docker, and sudo is not available. Run the installer as root. Nothing was changed."
        return 0
    fi
    echo ""
    echo "  This account (${who}) may not use Docker yet. Two ways to continue:"
    echo "    1) Run this installation with sudo (recommended). Upgrades are then run the same way:"
    echo "       sudo bash installer/upgrade.sh <version>"
    echo "    2) Add ${who} to the 'docker' group, then continue with sudo for this session."
    echo "       Warning: membership of the 'docker' group gives the account full control of this"
    echo "       computer, the same as root. It takes effect after the next sign-in."
    echo "    3) Stop"
    echo ""
    if [ "$add_group" = "1" ]; then
        answer=2
    elif [ "$interactive" = "1" ]; then
        read -rp "  Choose 1, 2 or 3 [1]: " answer || answer=""
        [ -n "$answer" ] || answer=1
    elif [ "$assume_yes" = "1" ]; then
        answer=1
    else
        warn "This run is unattended: run it with sudo, or add --yes to let it restart itself with sudo. Nothing was changed."
        return 0
    fi
    case "$answer" in
        1) DOCKER_ACCESS_ACTION="sudo" ;;
        2)
            DOCKER_SUDO="sudo"
            if _di_sudo usermod -aG docker "$who"; then
                info "${who} was added to the 'docker' group (effective after the next sign-in)."
                DOCKER_ACCESS_ACTION="sudo"
            else
                warn "${who} could not be added to the 'docker' group. Nothing else was changed."
            fi
            ;;
        *) ;;
    esac
    return 0
}
