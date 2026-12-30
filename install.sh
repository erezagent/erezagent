#!/usr/bin/env bash
##############################################################################
# ErezAgent Installer
#
# Interactive installer for ErezAgent on a fresh Linux/macOS server.
# Requires: Docker 24+, Docker Compose v2, curl, openssl
#
# Usage:
#   bash install.sh
#   bash install.sh --non-interactive  # uses existing .env
#   bash install.sh --with-android     # also download the Android build image (about 4 GB download, 11 GB disk)
#   bash install.sh --force            # continue although the free-disk check says there is not enough room
#   bash install.sh --recover          # rebuild an existing environment on this machine from a recovery point
#                                      # (see lib/recover.sh for the options and the unattended variables)
#   bash install.sh --check            # read-only report: is this computer ready? (exit 0 ready, 1 not ready,
#                                      # 2 ready with notes); nothing is changed
#   bash install.sh --install-docker   # Linux: install Docker Engine from Docker's official repository if it is
#                                      # missing, without asking (--yes also agrees to it)
#   bash install.sh --add-docker-group # Linux: add this account to the 'docker' group (root-equivalent) instead of
#                                      # only running this installation with sudo
#   bash install.sh --skip-port-check      # continue although a port ErezAgent publishes is in use
#   bash install.sh --skip-hardware-check  # continue below 8 GB memory / 4 CPU cores (support use only);
#                                          # --force also continues below 60 GB free disk
#   bash install.sh --prepare-host     # Linux, and Linux inside WSL on Windows: only prepare this computer (Docker
#                                      # Engine and the tools the installer needs; inside WSL also the settings of the
#                                      # distribution), without asking, then stop. It can be repeated. Exit 0 ready,
#                                      # 1 not possible (the message says why), 10 the WSL distribution must be
#                                      # restarted from Windows, then run the same command again
#   bash install.sh --env-file <file>  # inside WSL on Windows: start from a .env (an earlier installation's or one prepared for this one) on
#                                      # Windows. The file is copied and the copy is adapted; it is never changed.
#                                      # With --prepare-host the copy is placed and nothing else of ErezAgent is done
#   bash install.sh --reconfigure      # review settings and restart, on an installation that already exists: asks
#                                      # the same questions as "Keep my settings and review them" (Enter keeps a
#                                      # value; the previous file is saved as .env.backup-<time>), then applies the
#                                      # answers with docker compose up -d. Nothing is downloaded or reinstalled.
#                                      # Exit 0 applied, 1 not applied (the message says why)
#   bash install.sh --continue-upgrade | --rollback-upgrade   # an earlier upgrade did not finish: continue or undo it
#   bash install.sh --activation-code <code>  # a one-time code from the customer portal: written to .env as
#                                      # LICENSE_ACTIVATION_CODE (never shown or logged); ErezAgent connects to the
#                                      # subscription when it first starts. EREZAGENT_ACTIVATION_CODE in the environment
#                                      # does the same (install.ps1 hands the code over that way, never on a command line)
#   bash install.sh --accept-eula --accepted-by "<name>"
#                                      # unattended: accept the License Agreement (https://erezagent.com/docs/eula/)
#                                      # for the person or company named. Without it, an installation or a recovery
#                                      # asks "Type yes to accept" before anything is changed, and a run with no one to
#                                      # ask stops with exit 2, changing nothing (lib/legal-acceptance.sh)
##############################################################################

set -euo pipefail

# Reads the sibling VERSION file rather than a hardcoded string -- a prior
# hardcoded "3.68.0" here silently went stale for 16+ releases (docker-
# compose.yml's image tags are ${EREZAGENT_VERSION}, so a hardcoded,
# non-empty value here meant every fresh install via this script pulled that
# exact old version, never "latest", and never anything released since).
EREZAGENT_VERSION="$(cat "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/VERSION" 2>/dev/null || echo "latest")"
REGISTRY="ghcr.io/erezrozenbaum"

# Real gap found live (production-readiness audit, v4.47.0): install.ps1,
# upgrade.ps1, and upgrade.sh each already print their own hardcoded script
# version so a stale locally-cached copy is visible immediately instead of
# only showing up as a missing feature days later (see upgrade.sh's own
# comment on this exact mechanism) -- install.sh was the one CLI installer
# script that never got it. Bump on every release that touches this file,
# same as the other three.
INSTALLER_SCRIPT_VERSION="5.1.0"
# The product name the messages show (lib/brand.sh). A release folder without it shows the default name.
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/brand.sh"
# shellcheck source=lib/brand.sh
if [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib
echo "  Installer script version: v${INSTALLER_SCRIPT_VERSION}"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
info()    { echo -e "${CYAN}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
fail()    { echo -e "${RED}[FAIL]${NC}  $*"; exit 1; }

# shellcheck source=lib/harden-env.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/harden-env.sh"
# shellcheck source=lib/ensure-env-keys.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/ensure-env-keys.sh"
# shellcheck source=lib/known-env-keys.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/known-env-keys.sh"
# shellcheck source=lib/migrate-volumes.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/migrate-volumes.sh"
# shellcheck source=lib/verify-image-signatures.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/verify-image-signatures.sh"
# shellcheck source=lib/disk-preflight.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/disk-preflight.sh"
# shellcheck source=lib/android-image.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/android-image.sh"
# shellcheck source=lib/compose-health.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/compose-health.sh"
# shellcheck source=lib/infrastructure-files.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/infrastructure-files.sh"
# shellcheck source=lib/compose-version.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/compose-version.sh"
# shellcheck source=lib/docker-prereq.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/docker-prereq.sh"
# Inside WSL, never Windows programs (Docker Desktop's docker command among them): see lib/docker-prereq.sh.
wsl_drop_windows_path
# shellcheck source=lib/install-state.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/install-state.sh"
# shellcheck source=lib/recover.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/recover.sh"
# shellcheck source=lib/upgrade-marker.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/upgrade-marker.sh"
# shellcheck source=lib/compose-project.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/compose-project.sh"
# shellcheck source=lib/pull-images.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/pull-images.sh"
# shellcheck source=lib/host-preflight.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/host-preflight.sh"
# shellcheck source=lib/docker-install.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/docker-install.sh"
# shellcheck source=lib/backup-folder.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/backup-folder.sh"
# shellcheck source=lib/env-questions.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/env-questions.sh"
# shellcheck source=lib/wsl-guest.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/wsl-guest.sh"
# shellcheck source=lib/local-ai.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/local-ai.sh"
# shellcheck source=lib/legal-acceptance.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/legal-acceptance.sh"
INSTALLER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Checks ────────────────────────────────────────────────────────────────────

# nothing_changed: the sentence that ends a message about a stop. It is true until this run installed Docker.
nothing_changed() {
    if [ "${DOCKER_INSTALLED_THIS_RUN:-0}" = "1" ]; then
        echo "Docker was installed earlier in this run; nothing else was changed."
    else
        echo "Nothing was changed."
    fi
}

# Linux on a processor ErezAgent has no images for: said before anything is installed.
check_architecture() {
    if [ "$(host_kernel)" = "Linux" ]; then
        case "$(host_arch)" in
            x86_64|amd64) ;;
            *) fail "This computer's processor architecture is $(host_arch). ${BRAND_NAME}'s images are built for x86_64 (Intel or AMD) only; ARM computers (arm64) are not supported yet. Nothing was changed." ;;
        esac
    fi
}

# prepare_host: install.sh --prepare-host. Docker Engine and the tools, nothing of ErezAgent itself.
prepare_host() {
    local rc=0
    [ "$(host_kernel)" = "Linux" ] || fail "--prepare-host sets up Docker Engine on Linux (or Linux inside WSL on Windows). On this computer install Docker Desktop. Nothing was changed."
    check_architecture
    if host_is_wsl; then
        if docker_is_desktop_integration; then
            fail "The docker command in this WSL distribution is Docker Desktop's, so Docker Engine was not set up here. In Docker Desktop open Settings > Resources > WSL integration, turn it off for this distribution, then run the same command again. Nothing was changed."
        fi
        # Below the minimum (memory, processor cores, disk, a port in use): stop before any setting is written.
        check_host_before_docker
        wsl_guest_setup || rc=$?
        if [ "$rc" = "10" ]; then
            warn "$WSL_GUEST_MESSAGE"
            exit 10
        fi
        [ "$rc" = "0" ] || fail "$WSL_GUEST_MESSAGE"
    fi
    check_dependencies
    # With --env-file (the web installer on Windows): the adapted copy of the settings is placed here too, so the
    # installer that continues in this folder finds them. The original file is only read.
    take_env_file
    success "This computer is prepared: Docker Engine runs here. ${BRAND_NAME} itself was not installed. Next: bash ${INSTALLER_DIR}/install.sh"
    exit 0
}

# take_env_file: install.sh --env-file. The .env of this folder starts as an adapted copy of a file on Windows.
take_env_file() {
    [ -n "$INSTALL_ENV_FILE" ] || return 0
    wsl_take_env_file "$INSTALL_ENV_FILE" "${EREZAGENT_VERSION}" || fail "$WSL_GUEST_MESSAGE"
    # The first upgrade reads the installed version from this file, as after a new .env.
    if [ ! -f VERSION ] && [ "${EREZAGENT_VERSION}" != "latest" ]; then printf '%s' "${EREZAGENT_VERSION}" > VERSION; fi
    return 0
}

# check_host_before_docker: the read-only checks, once, when Docker or its Compose plugin still has to be installed.
# "missing": the caller already found that the Compose plugin is not there, so Docker is not asked again.
check_host_before_docker() {
    [ "${HOST_CHECKED_EARLY:-0}" = "0" ] || return 0
    if [ "${1:-}" != "missing" ] && docker compose version >/dev/null 2>&1; then return 0; fi
    check_host early
    HOST_CHECKED_EARLY=1
}

check_dependencies() {
    info "Checking dependencies..."
    check_architecture
    # The read-only checks of this computer (memory, CPU cores, free disk, the ports ErezAgent publishes) run before
    # Docker or anything else is installed, so a computer below the minimum ends here with nothing installed. Sudo
    # and the distribution are checked by the Docker offer itself before it shows its plan.
    local docker_found=0 compose_found=0
    if command -v docker >/dev/null 2>&1; then
        docker_found=1
        if docker compose version >/dev/null 2>&1; then compose_found=1; fi
    fi
    if [ "$compose_found" = "0" ]; then check_host_before_docker missing; fi
    if [ "$docker_found" = "0" ]; then
        # Linux: offered from Docker's official repository, with consent (lib/docker-install.sh).
        docker_install_offer "$INSTALL_INTERACTIVE" "$INSTALL_DOCKER_CONSENT" 0 || fail "$DOCKER_INSTALL_MESSAGE"
        command -v docker >/dev/null 2>&1 || fail "$(docker_missing_message)"
        if docker compose version >/dev/null 2>&1; then compose_found=1; fi
    fi
    if [ "$compose_found" = "0" ]; then
        # Only the Compose plugin is missing: the same offer, for that plugin only.
        docker_install_offer "$INSTALL_INTERACTIVE" "$INSTALL_DOCKER_CONSENT" 1 || fail "$(compose_missing_message) ${DOCKER_INSTALL_MESSAGE}"
        docker compose version >/dev/null 2>&1 || fail "$(compose_missing_message)"
    fi
    compose_version_preflight || fail "${COMPOSE_VERSION_FAIL_MESSAGE} $(compose_update_hint)"
    # This account may not use Docker: offer to run this installation with sudo (or, when asked for, to join the
    # docker group); any other answer from the daemon stops below with its own message.
    docker_daemon_preflight || offer_docker_access
    docker_daemon_preflight || fail "$DOCKER_PREFLIGHT_MESSAGE"
    preflight_docker_supported || fail "${DOCKER_KIND_MESSAGE:-$(docker_missing_message)} $(nothing_changed)"
    if [ "$(host_kernel)" = "Darwin" ] && [ "$(host_arch)" = "arm64" ]; then
        warn "This Mac has an Apple processor: ${BRAND_NAME}'s images run through Docker Desktop's x86_64 emulation, which is slower."
    fi
    command -v curl    >/dev/null 2>&1 || fail "curl not found. Install it with your system's package manager (for example: sudo apt-get install curl), then run the installer again."
    command -v openssl >/dev/null 2>&1 || fail "openssl not found. Install it with your system's package manager (for example: sudo apt-get install openssl), then run the installer again."
    # Docker should come back by itself after a restart (offered with consent on Linux).
    docker_enable_at_boot_offer "$INSTALL_INTERACTIVE" "$INSTALL_ASSUME_YES"
    success "All dependencies present."
}

# offer_docker_access: when the daemon refused this account, continue with sudo (re-runs this script) if the person
# agrees (lib/docker-install.sh docker_access_offer). Returns normally otherwise; the caller then stops.
offer_docker_access() {
    if [ "$(id -u 2>/dev/null)" != "0" ] && [ "$INSTALL_SUDO_SESSION" != "1" ] && [[ "$DOCKER_PREFLIGHT_MESSAGE" == *"may not use it"* ]]; then
        docker_access_offer "$INSTALL_INTERACTIVE" "$INSTALL_ASSUME_YES" "$INSTALL_ADD_DOCKER_GROUP"
        if [ "$DOCKER_ACCESS_ACTION" = "sudo" ]; then
            info "Continuing this installation with sudo..."
            # sudo drops the environment, so what the new run needs is handed over on its command line: the free
            # space measured by the Windows script as it is, and the activation code as the PATH OF A FILE only
            # this account can read. The code itself is never an argument of any command, so it appears neither
            # in the process list nor in the sudo log; the new run reads the file and removes it at once.
            local handed=() code_file=""
            if [ -n "${EREZAGENT_HOST_FREE_MB:-}" ]; then
                handed+=("EREZAGENT_HOST_FREE_MB=${EREZAGENT_HOST_FREE_MB}" "EREZAGENT_HOST_DISK_FLOOR_REPORTED=${EREZAGENT_HOST_DISK_FLOOR_REPORTED:-}")
            fi
            [ -z "${EREZAGENT_HOST_MEM_MB:-}" ] || handed+=("EREZAGENT_HOST_MEM_MB=${EREZAGENT_HOST_MEM_MB}")
            [ -z "${EREZAGENT_WINDOWS_INSTALLER:-}" ] || handed+=("EREZAGENT_WINDOWS_INSTALLER=${EREZAGENT_WINDOWS_INSTALLER}")
            # The License Agreement accepted above is not asked again in the new run.
            if [ -n "${LEGAL_ACCEPTED_VERSION:-}" ] && [ "${LEGAL_ACCEPTED_KEPT:-0}" != "1" ]; then
                handed+=("EREZAGENT_EULA_HANDOVER_VERSION=${LEGAL_ACCEPTED_VERSION}" "EREZAGENT_EULA_HANDOVER_AT=${LEGAL_ACCEPTED_AT}"
                    "EREZAGENT_EULA_HANDOVER_BY=${LEGAL_ACCEPTED_BY}" "EREZAGENT_EULA_HANDOVER_CHANNEL=${LEGAL_ACCEPTED_CHANNEL}")
            fi
            if [ -n "${INSTALL_ACTIVATION_CODE:-}" ]; then
                # Ask for the sudo password first: the file is written only once sudo is known to start, so a
                # mistyped password leaves no file behind.
                sudo -v || fail "sudo did not start, so the installation cannot continue with it. $(nothing_changed)"
                code_file="$(activation_code_handover_file "$INSTALL_ACTIVATION_CODE")" \
                    || fail "The activation code could not be handed to the sudo session. Run the installer with sudo yourself, or enter the code in Settings > Platform License after the installation. $(nothing_changed)"
                handed+=("EREZAGENT_ACTIVATION_CODE_FILE=${code_file}")
            fi
            if [ "${#handed[@]}" -gt 0 ]; then
                exec sudo env "${handed[@]}" bash "${INSTALLER_DIR}/install.sh" --sudo-session ${INSTALL_ARGS[@]+"${INSTALL_ARGS[@]}"}
            fi
            exec sudo bash "${INSTALLER_DIR}/install.sh" --sudo-session ${INSTALL_ARGS[@]+"${INSTALL_ARGS[@]}"}
        fi
    fi
    return 0
}

# compose_update_hint: the next step when Docker Compose is too old.
compose_update_hint() {
    case "$(host_kernel)" in
        Darwin) echo "Update Docker Desktop to the current version, then run the installer again." ;;
        Linux)
            case "$(docker_distro_family)" in
                apt) echo "Update it with: sudo apt-get update && sudo apt-get install --only-upgrade docker-compose-plugin" ;;
                dnf) echo "Update it with: sudo dnf upgrade docker-compose-plugin" ;;
                *) echo "Update the docker-compose-plugin package from Docker's repository (https://docs.docker.com/compose/install/linux/)." ;;
            esac
            ;;
    esac
}

# Runs before anything is configured: memory, CPU, free disk and the ports ErezAgent publishes.
# Stops early with a plain message (each has its override flag). `check_host early` is the first run, before Docker
# is installed: it only stops (the full run prints the warnings, with Docker's own storage measured).
check_host() {
    local line mode="${1:-full}" force_disk="$FORCE"
    # Set by the Windows installer when ErezAgent's distribution was already there (it only reported the floor too).
    if [ "$FORCE" != "1" ] && [ "${EREZAGENT_HOST_DISK_FLOOR_REPORTED:-}" = "1" ]; then force_disk="existing"; fi
    if ! preflight_hardware install "$SKIP_HARDWARE" "$force_disk"; then
        while IFS= read -r line; do [ -z "$line" ] || warn "$line"; done <<EOF
$PREFLIGHT_PROBLEMS
EOF
        fail "This computer is below what ${BRAND_NAME} needs (see above). $(nothing_changed) Use a larger machine; ${BRAND_NAME} support can tell you whether $(host_option_name skip-hardware-check) (memory, CPU) or $(host_option_name force) (disk) is safe for your case."
    fi
    if [ "$mode" != "early" ]; then
        while IFS= read -r line; do [ -z "$line" ] || warn "$line"; done <<EOF
$PREFLIGHT_WARNINGS
EOF
    fi
    if ! preflight_ports install "$SKIP_PORTS" docker-compose.yml .env; then
        while IFS= read -r line; do [ -z "$line" ] || warn "$line"; done <<EOF
$PREFLIGHT_PROBLEMS
EOF
        fail "A port ${BRAND_NAME} needs is in use (see above). $(nothing_changed) Free the port and run the installer again (to continue anyway: --skip-port-check)."
    fi
    if [ "$mode" != "early" ]; then
        while IFS= read -r line; do [ -z "$line" ] || warn "$line"; done <<EOF
$PREFLIGHT_WARNINGS
EOF
    fi
    return 0
}

# docker-compose.yml bind-mounts ./infrastructure/* (Caddyfile, Prometheus, Loki,
# Promtail, Tempo, Grafana, the docker-socket-proxy template). A missing file makes Docker create an empty directory
# in its place and the container crash-loops, so fail up front instead. These files
# ship in the release folder (the ErezAgent-Deploy repo's infrastructure/ directory).
check_infrastructure_files() {
    local f
    local required=(
        infrastructure/caddy/Caddyfile
        infrastructure/prometheus/prometheus.yml
        infrastructure/loki/loki-config.yml
        infrastructure/promtail/promtail-config.yml
        infrastructure/tempo/tempo.yml
        infrastructure/docker-socket-proxy/haproxy.cfg.template
        infrastructure/grafana/provisioning
    )
    for f in "${required[@]}"; do
        [ -e "$f" ] || fail "$f not found in $(pwd). Use the complete ${BRAND_NAME} release folder (including its infrastructure/ directory)."
    done
}

# ── Secret generation ─────────────────────────────────────────────────────────

generate_secret()  { openssl rand -base64 48 | tr -d '=+/' | cut -c1-48; }
generate_fernet()  {
    python3 -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())" 2>/dev/null \
        || openssl rand -base64 32 | tr '+/' '-_'
}

# is_safe_recovery_path <path>: the external recovery folder is written unquoted into .env and used in a compose
# volume spec ("<path>:/backups-external"), so a path with " #", "$", ":" or a quote would be cut off or
# mis-read. Only letters, digits, dot, slash, space, underscore and hyphen are accepted, with no space at either end.
is_safe_recovery_path() {
    local value="$1" pattern='^[A-Za-z0-9._/ -]+$'
    [[ "$value" =~ $pattern ]] || return 1
    case "$value" in " "*|*" ") return 1 ;; esac
    return 0
}

# ── License tier selection ────────────────────────────────────────────────────

select_tier() {
    print_plan_menu
    read -rp "  Select plan [1-6, default 1]: " TIER_CHOICE
    case "${TIER_CHOICE:-1}" in
        2) INITIAL_PLAN_CODE="builder"       ;;
        3) INITIAL_PLAN_CODE="agency"        ;;
        4) INITIAL_PLAN_CODE="business"      ;;
        5) INITIAL_PLAN_CODE="business_plus" ;;
        6) INITIAL_PLAN_CODE="enterprise"    ;;
        *) INITIAL_PLAN_CODE="starter"       ;;
    esac
    info "Selected plan: ${INITIAL_PLAN_CODE}"
}

# ── Company's main market ─────────────────────────────────────────────────────

# Some skills are made for one country (Israeli tax and payroll, for example) and run only where the market is
# that country. The answer is written to .env as COMPANY_MARKET and becomes the company's main market on the first
# start; the owner changes it later in Platform Management > Localization. A Hebrew system locale suggests Israel.
select_market() {
    local suggested=1
    case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in he*|iw*) suggested=2 ;; esac
    echo ""
    echo -e "${CYAN}  Company's main market${NC}"
    echo "  Some skills are made for one country (for example Israeli tax and payroll) and run"
    echo "  only where the market is that country. A venture can still have its own market,"
    echo "  and you can change this later in Platform Management > Localization."
    echo ""
    echo "  1) Global (no specific country)"
    echo "  2) Israel"
    echo "  3) United States"
    echo "  4) United Kingdom"
    echo "  5) European Union"
    read -rp "  Select market [1-5, default ${suggested}]: " MARKET_CHOICE
    case "${MARKET_CHOICE:-$suggested}" in
        2) COMPANY_MARKET="il"     ;;
        3) COMPANY_MARKET="us"     ;;
        4) COMPANY_MARKET="uk"     ;;
        5) COMPANY_MARKET="eu"     ;;
        *) COMPANY_MARKET="global" ;;
    esac
    info "Main market: ${COMPANY_MARKET}"
}

# The plan list shown by a new installation and by the review of a kept .env (lib/env-questions.sh).
print_plan_menu() {
    # Real gap found live (v4.51.0, Commercial layer release, reported by
    # the user directly): this prompt used to show a made-up four-tier
    # scheme (Personal/Professional/Business/Enterprise) whose only effect
    # was writing LICENSE_TIER into .env -- a variable nothing in the
    # codebase has ever read (confirmed by a whole-repo grep). Replaced
    # with the real commercial plan catalog (migration 420's seeded price
    # book) so the choice is both accurate and meaningful: it's recorded as
    # INITIAL_PLAN_CODE and, when the trial first activates, stored as a
    # cosmetic preference on platform_trial_activations.preferred_plan_code
    # (migration 424) -- never a binding subscription, so it can never
    # conflict with a later free/comped grant you issue directly (see
    # docs/66_COMMERCIAL_LICENSING_AND_BILLING.md, §K discounts).
    echo ""
    echo -e "${CYAN}  Initial Plan${NC}"
    echo "  Every plan includes the personal assistant, My Day, reminders, your own mail,"
    echo "  calendar and Drive, the phone app, Telegram and voice. Plans differ by usage"
    echo "  limits, and the Canva connector is included from Builder up. This is just a"
    echo "  starting preference: your trial gets Business Plus limits regardless, and you"
    echo "  can change plans (or get a free/custom grant) at any time afterward."
    echo ""
    echo "  1) Starter        — \$49/mo   — 1 business, 5 projects, 3 users"
    echo "                                  5 routines, 5 browser tasks a month, 3 MCP servers"
    echo "  2) Builder        — \$149/mo  — 3 businesses, 20 projects, 8 users"
    echo "                                  20 routines, 60 browser tasks a month, 10 MCP servers, Canva"
    echo "  3) Agency         — \$399/mo  — 5 businesses, 50 projects, 15 users, 5 client workspaces"
    echo "                                  75 routines, 200 browser tasks a month, 30 MCP servers, Canva"
    echo "  4) Business       — \$799/mo  — 10 businesses, 100 projects, 25 users, 15 client workspaces"
    echo "                                  200 routines, 600 browser tasks a month, unlimited MCP servers, Canva"
    echo "  5) Business Plus  — \$1499/mo — 25 businesses, 250 projects, 50 users, 40 client workspaces"
    echo "                                  unlimited routines, browser tasks and MCP servers, Canva"
    echo "  6) Enterprise     — Custom    — unlimited, negotiated terms"
    echo ""
    echo "  Add-ons: +10 routines (\$19/mo), +50 browser tasks a month (\$39/mo)."
    echo ""
    echo "  Prices are in US dollars. Customers in Israel see the price in shekels with VAT at checkout."
    echo ""
    echo "  Prices above are current as of this installer's own release -- if you've"
    echo "  changed pricing since via Platform Licenses, check Settings -> Plan & Billing"
    echo "  after install for what's actually live; this choice never binds you to a price."
    echo ""
}

# ── .env generation from template ────────────────────────────────────────────

# complete_supplied_env: a new installation that starts from a .env someone brought (a file prepared for this
# installation, or the settings of an earlier one whose data is not on this computer). Every value the file sets is
# kept; a setting the file leaves out or blank is taken from the complete .env this installer writes for a new
# installation, with newly created passwords and keys. Only for a first installation (Docker answered and no database
# volume of this installation exists): the keys of an installation that holds data are never replaced.
complete_supplied_env() {
    [ -f .env ] || return 0
    compose_project_is_fresh "${COMPOSE_PROJECT_NAME:-}" || return 0
    # A byte-order mark (a file saved by Windows Notepad) would hide the first setting from the reads below.
    if [ "$(head -c 3 .env | od -An -tx1 | tr -d ' \n')" = "efbbbf" ]; then
        tail -c +4 .env > .env.nobom && cat .env.nobom > .env && rm -f .env.nobom
    fi
    # The answers a new installation would get, taken from the file where it has them.
    OWNER_NAME="$(_env_value .env OWNER_NAME)"; OWNER_NAME="${OWNER_NAME:-Owner}"
    OWNER_EMAIL="$(_env_value .env OWNER_EMAIL)"
    DOMAIN="$(_env_value .env DOMAIN)"; DOMAIN="${DOMAIN:-localhost}"
    FE_PORT="$(_env_value .env FRONTEND_PORT)"; FE_PORT="${FE_PORT:-3000}"
    if [ "$DOMAIN" != "localhost" ]; then
        API_BASE_URL_DERIVED="https://${DOMAIN}"
        ALLOWED_ORIGINS_DERIVED="https://${DOMAIN}"
    else
        API_BASE_URL_DERIVED="http://localhost:8000"
        ALLOWED_ORIGINS_DERIVED="http://localhost:${FE_PORT}"
    fi
    ANTHROPIC_KEY=""; OPENAI_KEY=""; GOOGLE_KEY=""; DEEPSEEK_KEY=""; XAI_KEY=""; MISTRAL_KEY=""; PERPLEXITY_KEY=""
    EMAIL_PROVIDER_VAL="mock"; EMAIL_FROM_VAL=""; SENDGRID_KEY=""
    TTS_PROVIDER="mock"; STT_PROVIDER="mock"; ELEVENLABS_KEY=""; ELEVENLABS_VOICE_ID_VAL=""; VOICEBOX_URL="http://voicebox:17493"
    BACKUP_DIR="./backups"; RECOVERY_EXTERNAL_PATH_VAL="./backups-external"; INITIAL_PLAN_CODE="starter"
    COMPANY_MARKET="$(_env_value .env COMPANY_MARKET)"
    # A file with no AI key starts in test mode, like a new installation without one.
    MODEL_OVERRIDE_VAL=""
    local key ai_found=0
    for key in ANTHROPIC_API_KEY OPENAI_API_KEY GOOGLE_API_KEY DEEPSEEK_API_KEY XAI_API_KEY MISTRAL_API_KEY; do
        if [ -n "$(_env_value .env "$key")" ]; then ai_found=1; fi
    done
    [ "$ai_found" = "1" ] || MODEL_OVERRIDE_VAL="mock"
    # The passwords the file already has are used in the addresses built from them.
    PG_PASS="$(_env_value .env POSTGRES_PASSWORD)"
    REDIS_PASS="$(_env_value .env REDIS_PASSWORD)"
    PG_APP_PASS="$(_env_value .env POSTGRES_APP_PASSWORD)"
    rm -f .env.complete
    write_env_template .env.complete
    fill_env_from_template .env .env.complete || { rm -f .env.complete; fail "Your settings file could not be completed. Nothing was changed."; }
    rm -f .env.complete
    harden_env_permissions .env
    if [ "$ai_found" = "0" ]; then
        warn "Your settings file has no AI key, so the AI runs in test mode (no real answers) for now. To turn it on later, run: bash installer/install.sh --reconfigure   and enter your AI key (test mode is then switched off)."
    fi
    if [ ! -f VERSION ] && [ "${EREZAGENT_VERSION}" != "latest" ]; then printf '%s' "${EREZAGENT_VERSION}" > VERSION; fi
    return 0
}

# write_env_template <path>: the complete .env of a new installation. The answers come from the variables the
# questions set (generate_env) or from a file someone brought (complete_supplied_env); a password, key or token that
# is not set yet is generated here.
write_env_template() {
    local target="$1"
    PG_PASS="${PG_PASS:-$(generate_secret)}"
    REDIS_PASS="${REDIS_PASS:-$(generate_secret)}"
    ENC_KEY="${ENC_KEY:-$(generate_fernet)}"
    API_KEY="${API_KEY:-$(generate_secret)}"
    JWT_KEY="${JWT_KEY:-$(generate_secret)}"
    ADMIN_PASS="${ADMIN_PASS:-$(generate_secret)}"
    GRAFANA_PASS="${GRAFANA_PASS:-$(generate_secret)}"
    PG_APP_PASS="${PG_APP_PASS:-$(generate_secret)}"
    SANDBOX_TOKEN="${SANDBOX_TOKEN:-$(generate_secret)}"
    DOC_RENDERER_TOKEN="${DOC_RENDERER_TOKEN:-$(generate_secret)}"
    PLAYWRIGHT_MCP_TOKEN_VALUE="${PLAYWRIGHT_MCP_TOKEN_VALUE:-$(generate_secret)}"
    DATA_GATEWAY_TOKEN_VALUE="${DATA_GATEWAY_TOKEN_VALUE:-$(generate_secret)}"
    GRAFANA_ALERT_TOKEN_VALUE="${GRAFANA_ALERT_TOKEN_VALUE:-$(generate_secret)}"

    info "Writing .env from full template..."
    # Created owner-only from the first byte: the file holds every secret below.
    local previous_umask
    previous_umask="$(umask)"
    umask 077
    cat > "$target" <<ENVEOF
# ErezAgent Configuration — generated by install.sh v${EREZAGENT_VERSION}
# ============================================================
# NEVER commit this file to git.
# ============================================================

# Application
APP_ENV=production
APP_NAME=ErezAgent
LOG_LEVEL=INFO
API_BASE_URL=${API_BASE_URL_DERIVED}

# Frontend (Vite)
VITE_API_BASE_URL=
VITE_OWNER_NAME=${OWNER_NAME}
OWNER_NAME=${OWNER_NAME}
OWNER_EMAIL=${OWNER_EMAIL}

# Authentication
EREZAGENT_API_KEY=${API_KEY}
CREDENTIAL_ENCRYPTION_KEY=${ENC_KEY}
ADMIN_USERNAME=admin
ADMIN_PASSWORD=${ADMIN_PASS}
JWT_SECRET_KEY=${JWT_KEY}
JWT_TTL_HOURS=168
DISABLE_AUTH=false
ALLOWED_ORIGINS=${ALLOWED_ORIGINS_DERIVED}

# Database
DATABASE_URL=postgresql+asyncpg://erezagent:${PG_PASS}@db:5432/erezagent
POSTGRES_DB=erezagent
POSTGRES_USER=erezagent
POSTGRES_PASSWORD=${PG_PASS}

# Release 2 (v3.106.0): non-superuser role the running app connects as, so
# Row-Level Security is actually enforced. Provisioned automatically by
# migration 205 on first start. See docs/46_PERSONAL_CHIEF_OF_STAFF.md 6.3.
POSTGRES_APP_USER=erezagent_app
POSTGRES_APP_PASSWORD=${PG_APP_PASS}
APP_DATABASE_URL=postgresql+asyncpg://erezagent_app:${PG_APP_PASS}@db:5432/erezagent

# Redis
REDIS_PASSWORD=${REDIS_PASS}
REDIS_URL=redis://:${REDIS_PASS}@redis:6379/0

# Container Resource Limits (v4.47.0)
API_CPU_LIMIT=2
API_MEM_LIMIT_MB=2048
WORKER_CPU_LIMIT=2
WORKER_MEM_LIMIT_MB=2048
POSTGRES_CPU_LIMIT=2
POSTGRES_MEM_LIMIT_MB=2048
REDIS_CPU_LIMIT=1
REDIS_MEM_LIMIT_MB=512

# AI Model Providers
ANTHROPIC_API_KEY=${ANTHROPIC_KEY}
OPENAI_API_KEY=${OPENAI_KEY}
GOOGLE_API_KEY=${GOOGLE_KEY}
# DeepSeek, xAI Grok, Mistral (v4.29.0) -- optional, real provider code ships
# regardless; each stays unverified until a real key is set here.
DEEPSEEK_API_KEY=${DEEPSEEK_KEY}
XAI_API_KEY=${XAI_KEY}
MISTRAL_API_KEY=${MISTRAL_KEY}
# LLM Usage Transparency (v4.77.0) -- separate Admin/Management keys, never
# the inference keys above; optional, left blank here. Set later in .env if
# you want real provider spend/balance visibility on the AI Resources page.
ANTHROPIC_ADMIN_API_KEY=
OPENAI_ADMIN_API_KEY=
XAI_MANAGEMENT_API_KEY=
XAI_TEAM_ID=
EMBEDDING_MODEL=text-embedding-3-small
MODEL_PROVIDER_OVERRIDE=${MODEL_OVERRIDE_VAL}
RESOURCE_CHALLENGER_ENABLED=false
OLLAMA_BASE_URL=http://host.docker.internal:11434
OLLAMA_DEFAULT_MODEL=llama3.2

# Approval Timeouts
APPROVAL_TIMEOUT_LOW_HOURS=72
APPROVAL_TIMEOUT_HIGH_HOURS=24
APPROVAL_COST_THRESHOLD_USD=5.0
APPROVAL_TIMEOUT_MEDIUM_HOURS=48
APPROVAL_TIMEOUT_CRITICAL_HOURS=12

# Email Delivery
# Set EMAIL_PROVIDER=gmail or sendgrid to enable email notifications.
# gmail requires GMAIL_CLIENT_ID and GMAIL_CLIENT_SECRET (OAuth 2.0).
EMAIL_PROVIDER=${EMAIL_PROVIDER_VAL}
EMAIL_FROM_ADDRESS=${EMAIL_FROM_VAL}
EMAIL_FROM_NAME=ErezAgent
GMAIL_CLIENT_ID=
GMAIL_CLIENT_SECRET=
SENDGRID_API_KEY=${SENDGRID_KEY}
SENDGRID_API_URL=https://api.sendgrid.com/v3/mail/send

# Connectors — Messaging
TELEGRAM_BOT_TOKEN=
TELEGRAM_OWNER_CHAT_ID=
TELEGRAM_WEBHOOK_SECRET=

# Connectors — Google
GOOGLE_CALENDAR_CLIENT_ID=
GOOGLE_CALENDAR_CLIENT_SECRET=
GOOGLE_DRIVE_CLIENT_ID=
GOOGLE_DRIVE_CLIENT_SECRET=

# Connectors — Social
LINKEDIN_CLIENT_ID=
LINKEDIN_CLIENT_SECRET=
TWITTER_CLIENT_ID=
TWITTER_CLIENT_SECRET=
DISCORD_WEBHOOK_URL=
TWITCH_CLIENT_ID=

# Connectors — Collaboration
SLACK_CLIENT_ID=
SLACK_CLIENT_SECRET=
SLACK_BOT_TOKEN=
# Microsoft app: the Outlook connector and personal Outlook mail, Outlook calendar and OneDrive connections.
# Delegated Graph permissions: offline_access, User.Read, Mail.Read, Mail.Send, Calendars.Read,
# Calendars.ReadWrite, Contacts.Read, Files.Read. Allow personal Microsoft accounts if people connect Outlook.com accounts.
MICROSOFT_CLIENT_ID=
MICROSOFT_CLIENT_SECRET=
MICROSOFT_TENANT=common
ZOOM_CLIENT_ID=
ZOOM_CLIENT_SECRET=

# Connectors — Development
GITHUB_TOKEN=

# Document vault (the application's own file store)
VAULT_PATH=/vault

# Connectors — Automation
N8N_BASE_URL=http://n8n:5678
N8N_API_KEY=
N8N_WEBHOOK_SECRET=

# Executive Office
PERPLEXITY_API_KEY=${PERPLEXITY_KEY}
OPENWEATHERMAP_API_KEY=
EXECUTIVE_LOCATION=Tel Aviv

# Voice
ELEVENLABS_API_KEY=${ELEVENLABS_KEY}
ELEVENLABS_VOICE_ID=${ELEVENLABS_VOICE_ID_VAL}
TTS_PROVIDER=${TTS_PROVIDER}
STT_PROVIDER=${STT_PROVIDER}
# Voicebox (v4.8.0) -- local, self-hosted voice (https://github.com/jamiepine/voicebox).
# No official container image exists -- point at an instance you run yourself
# (your own Voicebox desktop app, or your own separate deployment), then set
# TTS_PROVIDER/STT_PROVIDER=voicebox above.
VOICEBOX_API_URL=${VOICEBOX_URL}

# Rate Limiting
RATE_LIMIT_ENABLED=true
RATE_LIMIT_GLOBAL_PER_MINUTE=300
RATE_LIMIT_GLOBAL_PER_HOUR=5000
RATE_LIMIT_AGENT_EXECUTE_PER_MINUTE=10

# Backup
# The folder on this computer where backups and recovery points are written (mounted at BACKUP_LOCAL_PATH).
BACKUP_HOST_PATH=${BACKUP_DIR}
BACKUP_LOCAL_PATH=/backups
BACKUP_S3_BUCKET=
BACKUP_S3_REGION=us-east-1
BACKUP_S3_ACCESS_KEY=
BACKUP_S3_SECRET_KEY=
RECOVERY_EXTERNAL_PATH=${RECOVERY_EXTERNAL_PATH_VAL}
RECOVERY_RESTORE_TEST_INTERVAL_DAYS=7
RECOVERY_REQUIRE_OFFDEVICE=true
RECOVERY_PRE_CHANGE_KEEP_DAYS=14

# Observability
GRAFANA_ADMIN_PASSWORD=${GRAFANA_PASS}
PROMETHEUS_RETENTION_DAYS=15
LOKI_RETENTION_HOURS=168

# SSL / Domain
DOMAIN=${DOMAIN}
ACME_EMAIL=${OWNER_EMAIL:-admin@example.com}
# Public base URL for emailed links -- leave blank, auto-derived from DOMAIN
FRONTEND_URL=

# Push Notifications
VAPID_PUBLIC_KEY=
VAPID_PRIVATE_KEY=
VAPID_EMAIL=mailto:${OWNER_EMAIL:-admin@example.com}

# Revenue / Payment
PAYMENT_PROVIDER=rapyd
RAPYD_ENABLED=false
RAPYD_ACCESS_KEY=
RAPYD_SECRET_KEY=
RAPYD_BASE_URL=https://sandboxapi.rapyd.net
STRIPE_ENABLED=false
STRIPE_SECRET_KEY=
STRIPE_WEBHOOK_SECRET=
PAYPAL_ENABLED=false
PAYPAL_CLIENT_ID=
PAYPAL_CLIENT_SECRET=
PAYPAL_SANDBOX=true
PAYPAL_WEBHOOK_ID=
PELECARD_ENABLED=false
PELECARD_USER=
PELECARD_PASSWORD=
PELECARD_TERMINAL=
PELECARD_BASE_URL=https://gateway20.pelecard.biz/PaymentGW

# Revenue OS Phase 3 (optional -- not required to install)
REVENUE_AUTO_RENEWAL_ENABLED=true
HUBSPOT_ENABLED=false
HUBSPOT_API_KEY=
PIPEDRIVE_ENABLED=false
PIPEDRIVE_API_TOKEN=
PIPEDRIVE_COMPANY_DOMAIN=
SALESFORCE_ENABLED=false
SALESFORCE_CLIENT_ID=
SALESFORCE_CLIENT_SECRET=
SALESFORCE_REFRESH_TOKEN=
SALESFORCE_LOGIN_URL=https://login.salesforce.com
META_LEADS_ENABLED=false
META_LEADS_VERIFY_TOKEN=
META_LEADS_APP_SECRET=
META_LEADS_ACCESS_TOKEN=
GOOGLE_LEADS_ENABLED=false
GOOGLE_LEADS_SHARED_SECRET=
META_ENGAGEMENT_ENABLED=false
META_ENGAGEMENT_VERIFY_TOKEN=
META_ENGAGEMENT_APP_SECRET=
WHATSAPP_VERIFY_TOKEN=
WHATSAPP_APP_SECRET=
CREATIVE_ASSETS_PATH=/creative-assets
STABILITY_API_KEY=
LINKEDIN_LEADS_ENABLED=false
LINKEDIN_LEADS_APP_SECRET=
TWILIO_ENABLED=false
TWILIO_ACCOUNT_SID=
TWILIO_AUTH_TOKEN=

# Connector Completeness (v3.96.0, optional -- add via Connectors page)
YOUTUBE_CLIENT_ID=
YOUTUBE_CLIENT_SECRET=
GOOGLE_ANALYTICS_CLIENT_ID=
GOOGLE_ANALYTICS_CLIENT_SECRET=
GOOGLE_ANALYTICS_PROPERTY_ID=
FACEBOOK_CLIENT_ID=
FACEBOOK_CLIENT_SECRET=
TIKTOK_CLIENT_KEY=
TIKTOK_CLIENT_SECRET=
TIKTOK_APP_AUDITED=false
DOCUSIGN_CLIENT_ID=
DOCUSIGN_CLIENT_SECRET=
DOCUSIGN_ENV=demo
DOCUSIGN_WEBHOOK_SECRET=

# Memory & Retrieval (v3.97.0)
MEMORY_STALE_AFTER_DAYS=180

# AI Resource Manager
RESOURCE_MANAGER_ROUTING_STRATEGY=balanced
RESOURCE_MANAGER_AUTO_REGISTER=true

# Capability Acquisition
TWENTY_FIRST_API_KEY=
EXA_API_KEY=
PLAYWRIGHT_MCP_ENABLED=false
PLAYWRIGHT_MCP_URL=http://playwright-mcp:3100
PLAYWRIGHT_MCP_TOKEN=${PLAYWRIGHT_MCP_TOKEN_VALUE}

# Browser tasks (v4.107.0). Off unless allowed here; the owner then turns them on in the web app.
BROWSER_ACTION_ENABLED=false
BROWSER_ACTION_MAX_STEPS=20

# Execution Engine
REPOS_BASE_PATH=/repos
DEPLOY_ENABLED=false

# Sandbox Executor (v4.4.0) -- isolated project build/run/test boundary
SANDBOX_EXECUTOR_URL=http://sandbox-executor:8080
SANDBOX_EXECUTOR_INTERNAL_TOKEN=${SANDBOX_TOKEN}
SANDBOX_CPU_LIMIT=2
SANDBOX_MEMORY_LIMIT_MB=2048
SANDBOX_PIDS_LIMIT=256

# Doc Renderer (v4.32.0) -- DOCX/PPTX/PDF rendering boundary
DOC_RENDERER_URL=http://doc-renderer:8080
DOC_RENDERER_INTERNAL_TOKEN=${DOC_RENDERER_TOKEN}

# Monitoring alerts (v4.121.0): the shared secret Grafana sends with an alert to the application, which tells the
# owner on the stored Telegram connection and linked chat. Generated; never shown or typed.
GRAFANA_ALERT_WEBHOOK_SECRET=${GRAFANA_ALERT_TOKEN_VALUE}

# Data gateway -- the only service that connects to a customer database (data sources)
DATA_GATEWAY_URL=http://data-gateway:8080
DATA_GATEWAY_INTERNAL_TOKEN=${DATA_GATEWAY_TOKEN_VALUE}

# External Publish -- Cloudflare Tunnel + Direct DNS (v4.5.0). Off by default.
# Tunnel: solves NAT, bundles DNS+TLS, Cloudflare only -- set
# CLOUDFLARE_TUNNEL_ENABLED=true + CLOUDFLARE_ACCOUNT_ID, publish a project
# with mode="tunnel" once to get a token, then:
#   docker compose --profile tunnel up -d cloudflared
CLOUDFLARE_TUNNEL_ENABLED=false
CLOUDFLARE_ACCOUNT_ID=
CLOUDFLARE_TUNNEL_TOKEN=
# Direct DNS (Cloudflare or Namecheap, whichever is configured above). Optional:
# this server's address is derived from DOMAIN. Set it only as an override, for
# example when DOMAIN is behind a proxy and does not resolve to this server.
PUBLIC_SERVER_IP=

# Product Assurance
PRODUCT_ASSURANCE_API_URL=http://api:8000

# Licensing
LICENSE_MODE=evaluation
LICENSE_FILE_PATH=
# The vendor's license verification key (also compiled into the release). Leave
# as is: a signed license file is verified against it. Replace it only to
# trust a different issuer.
LICENSE_PUBLIC_KEY=-----BEGIN PUBLIC KEY-----\nMCowBQYDK2VwAyEAS5CbGRunNAFxh+nlNMBuNkuu+2aedhBXvGaKcr4HguA=\n-----END PUBLIC KEY-----
INITIAL_PLAN_CODE=${INITIAL_PLAN_CODE}
TRIAL_TYPE=trial_30

# Company's main market (global, il, us, uk or eu): applied on the first start while no market was chosen in the app.
COMPANY_MARKET=${COMPANY_MARKET:-}

# Version
EREZAGENT_VERSION=${EREZAGENT_VERSION}

# Docker project name: keeps the data volumes attached if this folder is renamed or moved.
COMPOSE_PROJECT_NAME=${COMPOSE_PROJECT_NAME:-erezagent}

# Ports
API_PORT=8000
FRONTEND_PORT=${FE_PORT}
ENVEOF
    umask "$previous_umask"
    # A later call (start over after completing a file) generates its own secrets.
    unset PG_PASS REDIS_PASS ENC_KEY API_KEY JWT_KEY ADMIN_PASS GRAFANA_PASS PG_APP_PASS SANDBOX_TOKEN DOC_RENDERER_TOKEN \
        PLAYWRIGHT_MCP_TOKEN_VALUE DATA_GATEWAY_TOKEN_VALUE GRAFANA_ALERT_TOKEN_VALUE
}

generate_env() {
    info "Collecting configuration..."

    read -rp "  Owner name [Owner]: " OWNER_NAME
    OWNER_NAME="${OWNER_NAME:-Owner}"

    read -rp "  Owner email (for briefings and alerts): " OWNER_EMAIL

    read -rsp "  Anthropic API key (needed for the AI; Enter to add it later) (input hidden): " ANTHROPIC_KEY
    echo ""

    # Real gap found live (a customer's install wizard never asked about
    # these at all): every other supported LLM provider, Perplexity, and
    # every voice key were entirely absent here -- install.ps1's wizard has
    # since learned to ask for all of these; this brings install.sh to the
    # same real coverage, in this script's own plain read -rp style rather
    # than install.ps1's boxed step-by-step menus (a full parity rewrite of
    # this script's whole flow -- Telegram/backup-destination menus
    # -- is a separate, larger effort).
    read -rsp "  OpenAI API key (optional -- also used for embeddings, ElevenLabs-paired STT, or as primary AI) (input hidden): " OPENAI_KEY
    echo ""
    read -rsp "  Google Gemini API key (optional, alternate AI provider) (input hidden): " GOOGLE_KEY
    echo ""
    read -rsp "  DeepSeek API key (optional, alternate AI provider) (input hidden): " DEEPSEEK_KEY
    echo ""
    read -rsp "  xAI (Grok) API key (optional, alternate AI provider) (input hidden): " XAI_KEY
    echo ""
    read -rsp "  Mistral API key (optional, alternate AI provider) (input hidden): " MISTRAL_KEY
    echo ""
    read -rsp "  Perplexity API key (optional, real-time web research) (input hidden): " PERPLEXITY_KEY
    echo ""

    echo ""
    echo "  Email delivery (trial and license reminders, approval alerts, briefings):"
    echo "  1) Skip -- reminders appear in the app and via Telegram only"
    echo "  2) SendGrid (needs an API key and a sender address verified in SendGrid)"
    read -rp "  Select email option [1-2, default 1]: " EMAIL_CHOICE
    EMAIL_PROVIDER_VAL="mock"
    SENDGRID_KEY=""
    EMAIL_FROM_VAL=""
    case "$EMAIL_CHOICE" in
        2)
            # Input is hidden; the key is never echoed or logged.
            read -rsp "  SendGrid API key (input hidden): " SENDGRID_KEY
            echo ""
            read -rp "  Sender address verified in SendGrid: " EMAIL_FROM_VAL
            if [[ "$SENDGRID_KEY" =~ ^[A-Za-z0-9._-]+$ ]] && [[ "$EMAIL_FROM_VAL" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$ ]]; then
                EMAIL_PROVIDER_VAL="sendgrid"
            else
                warn "A valid SendGrid API key and sender address are both needed -- email stays off."
                SENDGRID_KEY=""
                EMAIL_FROM_VAL=""
            fi
            ;;
        *) info "Email skipped -- reminders appear in the app and via Telegram only. To add email later, the administrator sets the e-mail service in the app under Settings, or run: bash installer/install.sh --reconfigure" ;;
    esac

    echo ""
    echo "  Voice (speech-to-text + spoken responses):"
    echo "  1) ElevenLabs (best quality speech, needs an API key)"
    echo "  2) OpenAI (speech-to-text and spoken responses, needs your OpenAI API key)"
    echo "  3) Voicebox (local/self-hosted, free, needs a URL to your own instance)"
    echo "  4) Skip -- no voice for now"
    read -rp "  Select voice option [1-4, default 4]: " VOICE_CHOICE
    TTS_PROVIDER="mock"
    STT_PROVIDER="mock"
    ELEVENLABS_KEY=""
    ELEVENLABS_VOICE_ID_VAL=""
    VOICEBOX_URL="http://voicebox:17493"
    case "$VOICE_CHOICE" in
        1)
            read -rsp "  ElevenLabs API key (input hidden): " ELEVENLABS_KEY
            echo ""
            if [ -n "$ELEVENLABS_KEY" ]; then
                read -rp "  ElevenLabs voice ID (leave blank to use their default voice): " ELEVENLABS_VOICE_ID_VAL
                TTS_PROVIDER="elevenlabs"
                if [ -n "$OPENAI_KEY" ]; then STT_PROVIDER="openai"; fi
            else
                warn "No ElevenLabs key entered -- voice stays off."
            fi
            ;;
        2)
            if [ -z "$OPENAI_KEY" ]; then
                read -rsp "  OpenAI API key (used for both speech-to-text and spoken responses) (input hidden): " OPENAI_KEY
                echo ""
            fi
            if [ -n "$OPENAI_KEY" ]; then
                TTS_PROVIDER="openai"
                STT_PROVIDER="openai"
            else
                warn "No OpenAI key entered -- voice stays off."
            fi
            ;;
        3)
            read -rp "  Voicebox URL [http://voicebox:17493]: " VOICEBOX_URL_INPUT
            VOICEBOX_URL="${VOICEBOX_URL_INPUT:-http://voicebox:17493}"
            TTS_PROVIDER="voicebox"
            STT_PROVIDER="voicebox"
            ;;
        *) info "Voice skipped -- to turn it on later, the administrator sets voice in the app under Settings, or run: bash installer/install.sh --reconfigure" ;;
    esac

    # No AI key at all: a first installation starts in test mode (like install.ps1) instead of failing every AI call.
    # An installation that already holds data is never switched: its keys may have been entered in the application.
    MODEL_OVERRIDE_VAL=""
    if [ -z "${ANTHROPIC_KEY}${OPENAI_KEY}${GOOGLE_KEY}${DEEPSEEK_KEY}${XAI_KEY}${MISTRAL_KEY}" ]; then
        if compose_project_is_fresh "${COMPOSE_PROJECT_NAME:-}"; then
            MODEL_OVERRIDE_VAL="mock"
            warn "No AI key was entered, so the AI runs in test mode (no real answers) for now. To turn it on later, run: bash installer/install.sh --reconfigure   and enter your AI key (test mode is then switched off)."
        else
            warn "No AI key was entered. This computer already holds ${BRAND_NAME} data, so nothing was switched to test mode: keys added in the application are used as they are. To add a key here, run: bash installer/install.sh --reconfigure"
        fi
    fi

    read -rp "  Frontend port [3000]: " FE_PORT
    FE_PORT="${FE_PORT:-3000}"

    read -rp "  Domain (leave blank for localhost): " DOMAIN
    DOMAIN="${DOMAIN:-localhost}"

    # Operational Readiness Audit (v4.25.0): API_BASE_URL/ALLOWED_ORIGINS used
    # to be hardcoded to localhost regardless of the domain just entered above
    # -- every OAuth connector callback built an unreachable localhost URL on
    # any real-domain deployment. Derive both from the same $DOMAIN, mirroring
    # FRONTEND_URL's own "leave blank, auto-derived" convention below.
    if [ "$DOMAIN" != "localhost" ] && [ -n "$DOMAIN" ]; then
        API_BASE_URL_DERIVED="https://${DOMAIN}"
        ALLOWED_ORIGINS_DERIVED="https://${DOMAIN}"
    else
        API_BASE_URL_DERIVED="http://localhost:8000"
        ALLOWED_ORIGINS_DERIVED="http://localhost:${FE_PORT}"
    fi

    # The answer is written to BACKUP_HOST_PATH (the folder docker-compose.yml mounts for backups and
    # recovery points), after it is checked: see lib/backup-folder.sh.
    while :; do
        read -rp "  Backup folder on this computer (Enter for ./backups, or a full path such as $(backup_folder_example)): " BACKUP_DIR || BACKUP_DIR=""
        # Inside WSL a Windows path is used, and saved, as the path Linux has for it.
        BACKUP_DIR="$(backup_folder_local_path "${BACKUP_DIR:-./backups}")"
        if backup_folder_validate "$BACKUP_DIR"; then
            [ -z "$BACKUP_FOLDER_WARNING" ] || warn "$BACKUP_FOLDER_WARNING"
            [ "$BACKUP_FOLDER_CREATED" != "1" ] || export EREZAGENT_BACKUP_FOLDER_CREATED=1
            break
        fi
        warn "$BACKUP_FOLDER_PROBLEM"
    done

    # Protection against losing this machine is set up in the application, not here: after you sign in,
    # the Guided Journey step "Protect your business" creates your recovery key and takes the first
    # recovery point, and Backup Center > Recovery tests the destination. The one optional answer below only
    # saves typing later; no connection is tested here. An S3-compatible bucket and its credentials are entered in the application (they are
    # stored encrypted per destination); they are NOT written to .env, whose BACKUP_S3_* keys belong to the older
    # Backup Center archive target and mean something else.
    echo ""
    echo -e "${CYAN}  Protect your business${NC}"
    echo "  After you sign in, finish the 'Protect your business' step: it creates your recovery key and"
    echo "  stores encrypted recovery points somewhere other than this machine. You can enter the details"
    echo "  now or leave the question blank and do it all in the application."
    while :; do
        read -rp "  External folder for recovery points (a second disk, USB drive or mounted share; blank to skip): " RECOVERY_EXTERNAL_INPUT
        RECOVERY_EXTERNAL_INPUT="$(backup_folder_local_path "$RECOVERY_EXTERNAL_INPUT")"
        if [ -z "$RECOVERY_EXTERNAL_INPUT" ]; then break; fi
        if is_safe_recovery_path "$RECOVERY_EXTERNAL_INPUT"; then
            if backup_folder_on_windows "$RECOVERY_EXTERNAL_INPUT"; then break; fi
            warn "$BACKUP_FOLDER_PROBLEM"
            continue
        fi
        warn "That folder name cannot be used: only letters, digits, space and . _ - / are allowed (no :, \$, # or quotes). Enter another folder, or leave it blank to decide later in the application."
    done
    RECOVERY_EXTERNAL_PATH_VAL="${RECOVERY_EXTERNAL_INPUT:-./backups-external}"
    if [ -n "$RECOVERY_EXTERNAL_INPUT" ]; then mkdir -p -- "$RECOVERY_EXTERNAL_INPUT" || warn "Could not create ${RECOVERY_EXTERNAL_INPUT}; it must exist before recovery points can be stored there."; fi

    select_tier
    select_market

    write_env_template .env

    # The template above writes the keys that need install-time values; every
    # other reconcilable key (see lib/known-env-keys.sh) is appended here with
    # its safe default so a fresh .env carries the same keys an upgraded one does.
    ensure_env_keys .env "${_KNOWN_ENV_KEYS[@]}"

    harden_env_permissions .env
    success ".env created with full configuration."

    # Real bug found live: this installer never wrote a root-level VERSION
    # file into the install directory (only upgrade.sh does, at the very
    # end of a successful run). Every fresh install's first-ever upgrade
    # attempt read that missing file as "unknown", which the compatibility
    # endpoint then hard-rejected -- permanently blocking the first upgrade
    # for every customer on every platform. Seed it here so upgrade.sh's
    # Step 0 has a real version to validate against from day one.
    if [ "${EREZAGENT_VERSION}" != "latest" ]; then
        # Exactly the bytes of the release's own VERSION file: the version and nothing after it.
        printf '%s' "${EREZAGENT_VERSION}" > VERSION
        success "VERSION file written (${EREZAGENT_VERSION})."
    fi
}

# ── Disk space and the optional Android image ────────────────────────────────

# Runs before anything is configured or downloaded: asks about the optional
# Android build image (interactive installs only), then checks that the images
# fit on Docker's disk. Stops without having changed anything when they do not.
check_disk_and_android() {
    local answer=""
    DISK_NOTHING_CHANGED="$(nothing_changed)"
    android_plan "${EREZAGENT_VERSION}" "$WITH_ANDROID"
    if [ "$ANDROID_PLAN" = "skip" ] && [ "$NON_INTERACTIVE" != "--non-interactive" ]; then
        read -rp "  Pre-download the Android build image (~4 GB download, ~11 GB disk) now? [y/N]: " answer || answer=""
        case "$answer" in
            y|Y|yes|YES) WITH_ANDROID=1; android_plan "${EREZAGENT_VERSION}" "$WITH_ANDROID" ;;
        esac
    fi
    local android_planned=0
    [ "$ANDROID_PLAN" = "pull" ] && android_planned=1
    if ! disk_preflight_check "${EREZAGENT_VERSION}" "$android_planned" "$FORCE"; then
        local with_android_message="$DISK_FAIL_MESSAGE"
        # The Android image is optional and large. When everything else fits,
        # install without it instead of stopping: the sandbox downloads it when
        # an Android app is first built.
        if [ "$android_planned" = "1" ] && disk_preflight_check "${EREZAGENT_VERSION}" 0 0; then
            warn "There is not enough free disk space for the Android build image as well. Installing without it."
            warn "It is downloaded automatically the first time an Android app is built (about 4 GB download, 11 GB disk), or later with --with-android once there is room."
            ANDROID_PLAN="skip"
        else
            fail "$with_android_message"
        fi
    fi
}

# ── Backup directory ──────────────────────────────────────────────────────────

ensure_backup_dir() {
    local dir="${1:-./backups}"
    mkdir -p "$dir"
    success "Backup directory ready: $dir"
}

# ── Main ──────────────────────────────────────────────────────────────────────

# reconfigure_main: "review settings and restart" on an installation that already exists (--reconfigure).
# Only the review questions of lib/env-questions.sh run (the same .env.backup-<time> copy is kept when a value
# changes), then `docker compose up -d` creates again the containers whose settings changed. Nothing is
# downloaded, no host check runs and no migration is started here; a container does on start what it always does.
reconfigure_main() {
    if [ ! -f .env ] || [ ! -f docker-compose.yml ]; then
        echo ""
        warn "No ${BRAND_NAME} installation was found in this folder ($(pwd)), so there are no settings to review. Nothing was changed."
        echo "  What to do:"
        echo "    1. Go to the folder ${BRAND_NAME} is installed in (it holds .env and docker-compose.yml) and run:"
        echo "         bash installer/install.sh --reconfigure"
        echo "    2. To install ${BRAND_NAME} in this folder instead, run:  bash installer/install.sh"
        exit 1
    fi
    if [ "$INSTALL_INTERACTIVE" != "1" ]; then
        fail "--reconfigure asks questions, so it needs a terminal a person can answer on. Nothing was changed. (After editing .env by hand, apply it with: docker compose up -d)"
    fi
    command -v docker >/dev/null 2>&1 || fail "$(docker_missing_message) Nothing was changed."
    docker compose version >/dev/null 2>&1 || fail "$(compose_missing_message) Nothing was changed."
    docker_daemon_preflight || offer_docker_access
    docker_daemon_preflight || fail "${DOCKER_PREFLIGHT_MESSAGE} Nothing was changed."
    # An upgrade that did not finish comes first: its settings and images are between two versions.
    local marker_rc=0
    upgrade_marker_read || marker_rc=$?
    if [ "$marker_rc" -eq 2 ]; then
        upgrade_marker_unreadable_message
        exit 3
    fi
    if [ "$marker_rc" -eq 0 ]; then
        fail "An earlier upgrade of this installation did not finish. Finish it first (bash installer/install.sh --continue-upgrade, or --rollback-upgrade to undo it), then review your settings. Nothing was changed."
    fi

    echo ""
    info "Review settings and restart. Passwords and keys the installer generated are never asked and never replaced."
    env_questions_reconfigure

    info "Applying your settings (docker compose up -d)..."
    if ! docker compose up -d; then
        report_api_start_problem
        fail "The services could not be started with these settings. Your previous settings file is the newest .env.backup-<date and time> in this folder: to go back, copy it over .env and run: docker compose up -d   To see why: docker compose logs api"
    fi
    info "Waiting for ${BRAND_NAME} to answer (up to 5 minutes)..."
    local api_port i
    api_port="$(configured_port .env API_PORT 8000)"
    for i in $(seq 1 60); do
        if curl -sf "http://localhost:${api_port}/api/health" >/dev/null 2>&1; then
            echo ""
            success "Your settings are applied and ${BRAND_NAME} is running."
            echo "  Open: http://localhost:$(configured_port .env FRONTEND_PORT 3000)"
            echo "  AI keys, the e-mail service and voice can also be set in the app by the administrator, under Settings."
            return 0
        fi
        sleep 5
    done
    report_api_start_problem
    warn "Your settings were saved and the services were started, but ${BRAND_NAME} did not answer within 5 minutes."
    warn "It may still be starting: wait a few minutes and open http://localhost:$(configured_port .env FRONTEND_PORT 3000). To see why: docker compose logs api"
    exit 1
}

main() {
    echo ""
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}  ${BRAND_NAME} Installer — v${EREZAGENT_VERSION}${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    NON_INTERACTIVE=""
    WITH_ANDROID=0
    FORCE=0
    RECOVER=0
    RECONFIGURE=0
    CHECK_ONLY=0
    PREPARE_ONLY=0
    INSTALL_ENV_FILE=""
    SKIP_PORTS=0
    SKIP_HARDWARE=0
    INSTALL_DOCKER_CONSENT=0
    INSTALL_ASSUME_YES=0
    INSTALL_ADD_DOCKER_GROUP=0
    INSTALL_SUDO_SESSION=0
    INSTALL_MARKER_FLAG=""
    INSTALL_ARGS=()
    # The one-time activation code (--activation-code, or EREZAGENT_ACTIVATION_CODE from install.ps1 or a sudo
    # re-run). It is kept out of INSTALL_ARGS so a re-run never shows it on a command line.
    INSTALL_ACTIVATION_CODE="${EREZAGENT_ACTIVATION_CODE:-}"
    unset EREZAGENT_ACTIVATION_CODE
    if [ -n "${EREZAGENT_ACTIVATION_CODE_FILE:-}" ]; then
        # A sudo re-run: the code is in a private file, read here and removed at once.
        INSTALL_ACTIVATION_CODE="$(activation_code_take_handover "$EREZAGENT_ACTIVATION_CODE_FILE")"
        unset EREZAGENT_ACTIVATION_CODE_FILE
    fi
    LEGAL_FLAG_ACCEPT=0
    LEGAL_FLAG_BY=""
    LEGAL_HANDOVER_TRUSTED=0
    LEGAL_HANDOVER_SOURCE=""
    local want_point=0 want_env_file=0 want_activation_code=0 want_accepted_by=0
    for arg in "$@"; do
        if [ "$want_accepted_by" = "1" ]; then
            LEGAL_FLAG_BY="$arg"; want_accepted_by=0; INSTALL_ARGS+=("$arg"); continue
        fi
        if [ "$want_activation_code" = "1" ]; then
            INSTALL_ACTIVATION_CODE="$arg"; want_activation_code=0; continue
        fi
        if [ "$want_env_file" = "1" ]; then
            [ -n "$arg" ] || fail "--env-file needs the path of a file."
            INSTALL_ENV_FILE="$arg"; want_env_file=0; INSTALL_ARGS+=("$arg"); continue
        fi
        if [ "$want_point" = "1" ]; then RECOVER_POINT_WANTED="$arg"; want_point=0; INSTALL_ARGS+=("$arg"); continue; fi
        case "$arg" in
            --sudo-session) INSTALL_SUDO_SESSION=1; continue ;;
            --activation-code) want_activation_code=1; continue ;;
            --activation-code=*) INSTALL_ACTIVATION_CODE="${arg#--activation-code=}"; continue ;;
        esac
        INSTALL_ARGS+=("$arg")
        case "$arg" in
            --non-interactive) NON_INTERACTIVE="--non-interactive"; RECOVER_NON_INTERACTIVE=1 ;;
            --with-android) WITH_ANDROID=1 ;;
            --force) FORCE=1; RECOVER_FORCE=1 ;;
            --recover) RECOVER=1 ;;
            --reconfigure) RECONFIGURE=1 ;;
            --yes) RECOVER_ASSUME_YES=1; INSTALL_ASSUME_YES=1; INSTALL_DOCKER_CONSENT=1 ;;
            --resume) RECOVER_RESUME=1 ;;
            --keep-work) RECOVER_KEEP_WORK=1 ;;
            --replace-existing-volumes) RECOVER_REPLACE_VOLUMES=1 ;;
            --use-installer-version) RECOVER_USE_INSTALLER_VERSION=1 ;;
            --point) want_point=1 ;;
            --check) CHECK_ONLY=1 ;;
            --prepare-host) PREPARE_ONLY=1; INSTALL_DOCKER_CONSENT=1 ;;
            --env-file) want_env_file=1 ;;
            --install-docker) INSTALL_DOCKER_CONSENT=1 ;;
            --add-docker-group) INSTALL_ADD_DOCKER_GROUP=1 ;;
            --skip-port-check) SKIP_PORTS=1 ;;
            --skip-hardware-check) SKIP_HARDWARE=1 ;;
            --continue-upgrade) INSTALL_MARKER_FLAG="continue" ;;
            --rollback-upgrade) INSTALL_MARKER_FLAG="rollback" ;;
            --accept-eula) LEGAL_FLAG_ACCEPT=1 ;;
            --accepted-by) want_accepted_by=1 ;;
            --accepted-by=*) LEGAL_FLAG_BY="${arg#--accepted-by=}" ;;
            *) fail "Unknown option '${arg}'. Usage: bash install.sh [--non-interactive] [--accept-eula --accepted-by NAME] [--with-android] [--force] [--yes] [--install-docker] [--add-docker-group] [--skip-port-check] [--skip-hardware-check] [--env-file FILE] [--activation-code CODE] [--continue-upgrade | --rollback-upgrade] | bash install.sh --reconfigure | bash install.sh --check | bash install.sh --prepare-host [--env-file FILE] | bash install.sh --recover [--non-interactive] [--accept-eula --accepted-by NAME] [--yes] [--point ID] [--resume] [--use-installer-version] [--keep-work] [--replace-existing-volumes] [--force]" ;;
        esac
    done
    [ "$want_point" = "0" ] || fail "--point needs a recovery point id."
    [ "$want_env_file" = "0" ] || fail "--env-file needs the path of a file."
    [ "$want_activation_code" = "0" ] || fail "--activation-code needs the code from the customer portal."
    if [ "$want_accepted_by" = "1" ]; then
        echo -e "${RED}[FAIL]${NC}  --accepted-by needs the name of the person or company that accepts the License Agreement. Nothing was changed."
        exit 2
    fi
    if [ -n "$INSTALL_ACTIVATION_CODE" ]; then
        [ "${RECOVER}${CHECK_ONLY}${PREPARE_ONLY}" = "000" ] || fail "--activation-code is used with an installation only, not with --recover, --check or --prepare-host. Nothing was changed."
        local normalised_code
        normalised_code="$(activation_code_normalise "$INSTALL_ACTIVATION_CODE")" || fail "The activation code is not in the form the customer portal shows (letters, digits and dashes, for example 7KQ2M-9X4TD-HB3RW-0PZ6C). Copy it again from the portal. Nothing was changed."
        INSTALL_ACTIVATION_CODE="$normalised_code"
    fi
    if [ -n "$INSTALL_ENV_FILE" ]; then
        host_is_wsl || fail "--env-file is for ${BRAND_NAME} inside WSL on Windows. On this computer, copy your .env into this folder and run the installer again. Nothing was changed."
        [ "${RECOVER}${CHECK_ONLY}" = "00" ] || fail "--env-file is used with an installation or --prepare-host only, not with --recover or --check."
    fi
    if [ "$PREPARE_ONLY" = "1" ] && [ "${RECOVER}${CHECK_ONLY}" != "00" ]; then fail "--prepare-host is used on its own, not with --recover or --check."; fi
    if [ "$RECONFIGURE" = "1" ]; then
        if [ "${RECOVER}${CHECK_ONLY}${PREPARE_ONLY}" != "000" ] || [ -n "$INSTALL_ENV_FILE" ] || [ -n "$INSTALL_ACTIVATION_CODE" ] || [ -n "$NON_INTERACTIVE" ] || [ -n "$INSTALL_MARKER_FLAG" ] || [ "${FORCE}${WITH_ANDROID}" != "00" ]; then
            fail "--reconfigure is used on its own: it reviews the settings of an installation that already exists and restarts it. Nothing was changed."
        fi
    fi
    INSTALL_INTERACTIVE=0
    if [ -z "$NON_INTERACTIVE" ] && installer_is_interactive 0; then INSTALL_INTERACTIVE=1; fi
    LEGAL_INTERACTIVE="$INSTALL_INTERACTIVE"
    # A License Agreement acceptance handed over by this installer's own earlier step is used only from the Windows
    # installer inside WSL or from this script continuing with sudo (lib/legal-acceptance.sh).
    if [ "${EREZAGENT_WINDOWS_INSTALLER:-}" = "1" ] && host_is_wsl; then
        LEGAL_HANDOVER_TRUSTED=1
        LEGAL_HANDOVER_SOURCE="windows"
    elif [ "$INSTALL_SUDO_SESSION" = "1" ]; then
        LEGAL_HANDOVER_TRUSTED=1
        LEGAL_HANDOVER_SOURCE="sudo"
    fi

    # The read-only report: changes nothing, exit 0 ready / 1 not ready / 2 ready with notes.
    if [ "$CHECK_ONLY" = "1" ]; then
        local check_compose="docker-compose.yml"
        [ -f "$check_compose" ] || check_compose="${INSTALLER_DIR}/docker-compose.yml"
        local check_rc=0
        install_check_report "$check_compose" .env || check_rc=$?
        exit "$check_rc"
    fi

    if [ "$PREPARE_ONLY" = "1" ]; then prepare_host; fi

    if [ "$RECOVER" = "1" ]; then
        # The License Agreement, before the recovery changes anything (recorded when the .env is built).
        legal_acceptance_obtain recover
        recover_main
        return 0
    fi

    if [ "$RECONFIGURE" = "1" ]; then
        reconfigure_main
        return 0
    fi

    # An earlier upgrade did not finish: a new install over it would hide that. Offer the same three
    # choices as upgrade.sh (an unattended run needs --continue-upgrade or --rollback-upgrade).
    local marker_rc=0
    upgrade_marker_read || marker_rc=$?
    if [ "$marker_rc" -eq 2 ]; then
        upgrade_marker_unreadable_message
        exit 3
    fi
    if [ "$marker_rc" -eq 0 ]; then
        upgrade_marker_describe
        upgrade_marker_choose "$INSTALL_INTERACTIVE" "$INSTALL_MARKER_FLAG" || exit 3
        case "$UPGRADE_MARKER_CHOICE" in
            continue)
                info "Continuing the interrupted upgrade with upgrade.sh..."
                if [ "$INSTALL_INTERACTIVE" = "1" ]; then
                    exec bash "${INSTALLER_DIR}/upgrade.sh" "$MARKER_TO" --continue-upgrade
                fi
                exec bash "${INSTALLER_DIR}/upgrade.sh" "$MARKER_TO" --continue-upgrade --non-interactive
                ;;
            rollback)
                info "Rolling back with upgrade.sh..."
                if [ "$INSTALL_INTERACTIVE" = "1" ]; then
                    exec bash "${INSTALLER_DIR}/upgrade.sh" --rollback-upgrade
                fi
                exec bash "${INSTALLER_DIR}/upgrade.sh" --rollback-upgrade --non-interactive
                ;;
            *)
                info "Nothing was changed."
                exit 3
                ;;
        esac
    elif [ -n "$INSTALL_MARKER_FLAG" ]; then
        fail "--${INSTALL_MARKER_FLAG}-upgrade applies only to an upgrade that did not finish, and none was found."
    fi

    # The License Agreement is accepted before anything is installed or changed (lib/legal-acceptance.sh); the
    # acceptance is written to .env once the file exists.
    legal_acceptance_obtain install

    check_dependencies
    # A version the vendor withdrew is never installed (lib/self-update.sh).
    local withdrawn_problem
    withdrawn_problem="$(release_withdrawn_problem "${EREZAGENT_VERSION}")"
    [ -z "$withdrawn_problem" ] || fail "$withdrawn_problem"
    check_infrastructure_files
    # The files exist; make them the ones of this release (a copy of an earlier release
    # is replaced, kept under infrastructure.backup-<timestamp>/ first; a file you
    # changed is kept and this release's copy is written next to it as <file>.new).
    # See lib/infrastructure-files.sh.
    refresh_infrastructure_files "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" infrastructure
    check_disk_and_android
    take_env_file
    check_host

    # The Docker project name (lib/compose-project.sh): a new .env gets erezagent; an existing
    # installation keeps the name it already uses, recorded in .env when it is missing.
    if [ -f .env ]; then
        compose_project_pin existing "$INSTALL_INTERACTIVE" || fail "The installation was not changed (see above)."
        # A first installation from a .env someone brought: what the file leaves out is filled in (passwords and
        # keys newly created); the questions below then start from the completed file.
        complete_supplied_env
    else
        compose_project_pin new "$INSTALL_INTERACTIVE" || fail "The installation was not changed (see above)."
    fi
    # One Docker engine holds one ErezAgent installation (its containers have fixed names): stop here, before
    # anything is written or started, when another one is on this engine.
    compose_project_refuse_foreign "${COMPOSE_PROJECT_NAME:-}" || fail "The installation was not changed (see above)."

    if [ "$NON_INTERACTIVE" = "--non-interactive" ]; then
        if [ ! -f .env ]; then
            fail ".env not found. Run without --non-interactive or create .env first."
        fi
        info "Non-interactive mode: using existing .env"
        ensure_env_keys .env "${_KNOWN_ENV_KEYS[@]}"
        ensure_env_version .env "${EREZAGENT_VERSION}"
        fill_blank_env_keys .env "${_FILL_IF_BLANK_ENV_KEYS[@]}"
        # Same repair as the interactive keep-existing path below: an .env from an
        # older install (a development licence mode, weak signing secrets) would
        # otherwise make the api refuse to start.
        repair_env_secrets .env
    else
        EQ_RESULT="kept"
        if [ -f .env ] && [ "$INSTALL_INTERACTIVE" = "1" ]; then
            # An existing .env is kept: the questions are asked again with its values as the defaults and the
            # answers are applied to it in place (lib/env-questions.sh), or the person starts over with a new file.
            env_questions_existing
        elif [ -f .env ]; then
            # Nobody can answer (input is not a terminal): the questions are not asked and the file stays as it is.
            info "No terminal to ask questions on: the existing .env is kept and no questions are asked."
        fi
        if [ ! -f .env ] || [ "$EQ_RESULT" = "restart" ]; then
            generate_env
        else
            # v4.32.0 fix: this branch used to do nothing else, so any key a
            # later release added (most importantly SANDBOX_EXECUTOR_INTERNAL_TOKEN
            # and DOC_RENDERER_INTERNAL_TOKEN, both introduced after many real
            # installs already existed) never reached a kept .env at all --
            # only a brand-new one got every key. Those two blank tokens mean
            # sandbox-executor/doc-renderer 401 their own internal auth check
            # on every call, forever, with no visible error outside their own
            # container logs. Same reconciliation upgrade.sh already runs on
            # every version bump, now also run here.
            ensure_env_keys .env "${_KNOWN_ENV_KEYS[@]}"
            ensure_env_version .env "${EREZAGENT_VERSION}"
            # A blank LICENSE_PUBLIC_KEY written by an earlier installer gets the
            # shipped default; any value an operator set is kept.
            fill_blank_env_keys .env "${_FILL_IF_BLANK_ENV_KEYS[@]}"
            repair_env_secrets .env
        fi
    fi

    legal_acceptance_record .env || fail "The License Agreement acceptance could not be written to .env. Check that the file can be written, then run the installer again."

    # The one-time activation code from the customer portal: the application uses it once at its first start.
    if [ -n "$INSTALL_ACTIVATION_CODE" ]; then
        write_activation_code .env "$INSTALL_ACTIVATION_CODE" || fail "The activation code could not be written to .env. Enter it in Settings > Platform License after the installation."
        success "Activation code saved: ${BRAND_NAME} connects to your subscription when it starts."
    fi

    info "Creating backups directory..."
    # The folder BACKUP_HOST_PATH names (./backups unless the owner chose another one).
    local backup_dir
    backup_dir="$(backup_folder_configured)"
    if [ ! -d "$backup_dir" ]; then
        ensure_backup_dir "$backup_dir"
        export EREZAGENT_BACKUP_FOLDER_CREATED=1
    else
        success "Backup directory ready: $backup_dir"
    fi
    # The read-only copy of the host files the application cannot see (mounted at /install-state).
    write_install_state_mirror "$INSTALLER_DIR" "${EREZAGENT_VERSION}"

    info "Pulling Docker images (version ${EREZAGENT_VERSION})..."
    # A dropped connection is retried with a growing pause; a full disk is not (lib/pull-images.sh).
    pull_images_with_retry "" || fail "The ${BRAND_NAME} images could not be downloaded, so nothing was started. ${PULL_FAIL_MESSAGE}"

    # The images just downloaded must be the ones the build server built for this release (the signed build
    # list), before this install trusts and runs them -- see lib/verify-image-signatures.sh.
    verify_pulled_images "${EREZAGENT_VERSION}" \
        || fail "The downloaded images could not be verified (see the lines above), so nothing was started. Do not bypass this check."

    # The optional Android build image (see lib/android-image.sh): downloaded
    # only when it was asked for or is already in use here. Never fatal: the
    # sandbox downloads it the first time an Android app is built.
    android_image_step "${EREZAGENT_VERSION}"

    # Real host-capability probe, not a filesystem guess: this asks the
    # Docker DAEMON itself whether /dev/kvm is passable to a container --
    # the exact same check sandbox_manager.py::_check_kvm_device_available()
    # makes at real build time, so this reports the real, honest answer
    # for this host (works the same way whether the daemon's host is bare-
    # metal Linux, a cloud VM, or Docker Desktop's own WSL2/Hyper-V backend
    # on Windows/Mac). Purely informational -- never blocks install; Android
    # builds work either way, this only affects how fast emulator
    # verification runs.
    if docker run --rm --device /dev/kvm alpine:3.20 true >/dev/null 2>&1; then
        success "Hardware-accelerated Android emulation available (/dev/kvm detected)."
    else
        warn "/dev/kvm not available on this host -- Android builds will still work, but emulator verification will run in slower software-rendering mode."
    fi

    info "Starting database and Redis..."
    docker compose up -d db redis

    info "Waiting for database to be healthy..."
    for i in $(seq 1 20); do
        if docker compose exec -T db pg_isready -U erezagent >/dev/null 2>&1; then
            success "Database ready."
            break
        fi
        sleep 3
        [ "$i" -eq 20 ] && fail "Database did not become healthy. Check: docker compose logs db"
    done

    info "Running database migrations..."
    docker compose run --rm --no-deps api alembic upgrade head

    info "Starting all services..."
    if ! docker compose up -d; then
        report_api_start_problem
        fail "docker compose up failed. Check logs: docker compose logs"
    fi
    # A re-run over a running install: a container reads its configuration only
    # when it starts.
    restart_refreshed_infrastructure

    # A re-run over an existing install (or a vault copied into the named
    # volume as root) can leave the app data volumes owned by root, which the
    # unprivileged api/worker user cannot write. Idempotent; never blocks.
    fix_data_volume_ownership docker-compose.yml

    # v4.32.0: same real, live cold-start timing bug found and fixed in
    # upgrade.sh/upgrade.ps1 -- 60s undershoots how long a cold-started api
    # container can genuinely take under real resource contention (see
    # docker-compose.yml's api healthcheck comment). Non-fatal here either
    # way (just a warn, doesn't abort the install), but a 5-minute budget
    # avoids a misleading premature warning on a brand-new customer's very
    # first run.
    info "Waiting for API health check (up to 5 minutes)..."
    API_PORT_CONFIGURED="$(configured_port .env API_PORT 8000)"
    local api_healthy=0
    for i in $(seq 1 60); do
        if curl -sf "http://localhost:${API_PORT_CONFIGURED}/api/health" >/dev/null 2>&1; then
            success "API is healthy."
            api_healthy=1
            break
        fi
        sleep 5
        if [ "$i" -eq 60 ]; then
            warn "API health check timed out. Check: docker compose logs api"
            report_api_start_problem
        fi
    done
    if [ "$api_healthy" != "1" ]; then
        # Not "installed successfully": the services were started, but the application did not answer.
        echo ""
        warn "${BRAND_NAME} v${EREZAGENT_VERSION} is installed and its services were started, but the application did not answer within 5 minutes."
        warn "It may still be starting: wait a few minutes and open http://localhost:$(configured_port .env FRONTEND_PORT 3000). If it does not open, see why with: docker compose logs api"
        warn "Running this installer again is safe; it keeps your settings and data."
        echo "  $(backup_folder_summary_line)"
        echo "  $(host_boot_readiness_line docker-compose.yml)"
        exit 1
    fi

    # Read the port from .env: a fresh install wrote the chosen port there, and a
    # kept .env may hold a different one. FRONTEND_PORT is not a shell variable here.
    FE_PORT_DISPLAY="$(grep -m1 '^FRONTEND_PORT=' .env 2>/dev/null | cut -d= -f2- | tr -d '\r')" || FE_PORT_DISPLAY=""
    FE_PORT_DISPLAY="${FE_PORT_DISPLAY:-3000}"
    echo ""
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}  ${BRAND_NAME} v${EREZAGENT_VERSION} installed successfully!${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "  Frontend:   ${CYAN}http://localhost:${FE_PORT_DISPLAY}${NC}"
    echo -e "  API:        ${CYAN}http://localhost:${API_PORT_CONFIGURED}${NC}"
    echo -e "  Grafana:    ${CYAN}http://localhost:3001${NC} (admin / see GRAFANA_ADMIN_PASSWORD in .env)"
    echo -e "  API Docs:   ${CYAN}http://localhost:${API_PORT_CONFIGURED}/docs${NC}"
    echo ""
    ADMIN_USER_DISPLAY="$(_env_value .env ADMIN_USERNAME)" || ADMIN_USER_DISPLAY=""
    echo -e "  Next step: open ${CYAN}http://localhost:${FE_PORT_DISPLAY}${NC} and log in as ${ADMIN_USER_DISPLAY:-admin} (the password is ADMIN_PASSWORD in .env; it is never shown here)."
    echo -e "  The first start can take a couple of minutes while the API prepares the database."
    echo -e "  A purchased license is a signed file: paste it in Settings > Platform License (it is verified before it is accepted)."
    EMAIL_PROVIDER_DISPLAY="$(grep -m1 '^EMAIL_PROVIDER=' .env 2>/dev/null | cut -d= -f2- | tr -d '\r' | tr -d '[:space:]')" || EMAIL_PROVIDER_DISPLAY=""
    if [ "$EMAIL_PROVIDER_DISPLAY" = "sendgrid" ] || [ "$EMAIL_PROVIDER_DISPLAY" = "gmail" ]; then
        echo -e "  Trial and license reminders (14, 7, 3 and 1 days before the end) are emailed through ${EMAIL_PROVIDER_DISPLAY}."
    else
        echo -e "  Trial and license reminders appear in the app and via Telegram only. To email them too, the administrator sets the e-mail service in the app under Settings, or run: bash installer/install.sh --reconfigure"
    fi
    # A used activation code has no further purpose and is taken out of .env; one that is still waiting is
    # taken out in the background as soon as the application has used it.
    if activation_code_held .env; then
        if clear_used_activation_code .env; then
            echo -e "  The activation code was used and has been removed from .env."
        else
            clear_used_activation_code_later .env
            echo -e "  The activation code is removed from .env by itself once ${BRAND_NAME} has connected to your subscription (usually within 20 minutes)."
        fi
    fi
    echo -e "  $(backup_folder_summary_line)"
    if [ "$INSTALL_SUDO_SESSION" = "1" ]; then
        echo -e "  This installation was run with sudo. Run upgrades the same way: sudo bash installer/upgrade.sh <version>"
    fi
    echo -e "  $(host_boot_readiness_line docker-compose.yml)"
    LOCAL_AI_NOTE="$(local_ai_note .env)" || LOCAL_AI_NOTE=""
    if [ -n "$LOCAL_AI_NOTE" ]; then warn "$LOCAL_AI_NOTE"; fi
    echo ""
    android_summary
    echo ""
}

main "$@"
