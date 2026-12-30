#!/usr/bin/env bash
##############################################################################
# recover.sh -- "Recover an existing environment" for Linux and macOS (docs/100 section 9).
#
#   bash install.sh --recover [--non-interactive] [--yes] [--point ID] [--resume]
#                             [--use-installer-version] [--keep-work] [--replace-existing-volumes] [--force]
#                             [--install-docker] [--skip-port-check] [--skip-hardware-check]
#                             [--accept-eula --accepted-by NAME]
#
# The License Agreement is accepted first (install.sh, lib/legal-acceptance.sh: typed yes, or --accept-eula unattended);
# the acceptance is written into the .env this recovery builds, in place of any record the recovery point carried.
#
# Inputs, nothing else: where the recovery points are (an S3-compatible bucket with its
# credentials, or a folder) and the recovery key. Nothing from the lost machine is needed.
#
# This file is the shell front end of one engine. Everything that touches recovery data
# runs inside a one-shot container of the api image (backend/api/scripts/recover.py) and
# talks back in JSON lines; this file only asks questions, runs the containers in the order
# of docs/100 9.2, and says plainly where it stopped.
#
#   1 prerequisites          Docker (offered on Linux when missing), Compose, curl, openssl, the processor, the
#                            memory/CPU/disk floors, the ports, the Docker project name, no clash of container names
#   2 destination            S3-compatible or folder
#   3 list the points        from their plaintext headers, no key needed
#   4 recovery key           checked against the point before any large download
#   5 choose a point         newest by default; the data that would be lost is shown
#   6 compatibility          the point's own release is installed; a newer one is refused
#   7 download and verify    into ./.recover-work (resumable)
#   8 .env                   built from the secrets bundle + this machine's answers
#   9 images                 the release the point was made on, digests checked when recorded
#  10 database               restored by a one-shot container before the api ever starts
#  11 key check, files       the credential key opens the restored data; volumes are filled
#  12 start the stack        the hold in the database keeps every external effect off
#  13 verify and report      live checks, the reconciler, recovery-summary.txt
#
# Every stop is safe and resumable: nothing is written to a database that already holds
# data, the work folder is reused on the next run (--resume), the recovery key and the
# bucket secret are asked for again and are never written to disk. The decrypted point is
# removed whenever the run stops; only the key-check record and the project-data result
# stay (in ./.recover-work/kept) so that a resumed run checks the credential key and keeps
# its report. A recovery that finishes with steps still to do ends with exit code 2.
#
# Environment variables for unattended use (the recovery drill uses them):
#   EREZAGENT_RECOVER_DEST_KIND        s3 | r2 | folder   (r2: Cloudflare R2)
#   EREZAGENT_RECOVER_S3_ENDPOINT      https://... (empty for AWS)   EREZAGENT_RECOVER_S3_BUCKET
#   EREZAGENT_RECOVER_S3_REGION        (default us-east-1)           EREZAGENT_RECOVER_S3_PREFIX
#   EREZAGENT_RECOVER_S3_PATH_STYLE    true | false                  EREZAGENT_RECOVER_S3_ACCESS_KEY
#   EREZAGENT_RECOVER_S3_SECRET_KEY    EREZAGENT_RECOVER_FOLDER
#   Cloudflare R2 (DEST_KIND=r2): EREZAGENT_RECOVER_R2_ACCOUNT_ID (32 lowercase hex characters),
#   EREZAGENT_RECOVER_R2_JURISDICTION (default | eu | fedramp, default "default"), and the same _S3_BUCKET / _S3_PREFIX /
#   _S3_ACCESS_KEY / _S3_SECRET_KEY as above (the R2 API token's Access Key ID and Secret Access Key). The endpoint is worked
#   out from the account and the jurisdiction, the region is "auto", the addressing is path-style; none of them is asked.
#   EREZAGENT_RECOVER_KEY              the recovery key              EREZAGENT_RECOVER_POINT (id or latest)
#   EREZAGENT_RECOVER_DOMAIN / _API_PORT / _FRONTEND_PORT / _BACKUP_PATH / _ACME_EMAIL   this machine's answers
#                                      (_ACME_EMAIL, the e-mail of the HTTPS certificate, is asked only for a real domain)
#   EREZAGENT_RECOVER_ALLOW_INSECURE_S3=1   plain http to an S3 endpoint (the drill's local container only)
#   EREZAGENT_RECOVER_DOCKER_NETWORK   docker network the one-shot containers join
#   EREZAGENT_RECOVER_SHARED_HOST=1    with COMPOSE_PROJECT_NAME set: keep that project name and do not treat other
#                                      ErezAgent containers or volumes on this Docker host as a clash (the drill only)
#   EREZAGENT_RECOVER_CA_BUNDLE        a PEM file of the certificate authority an HTTPS S3 endpoint with a private
#                                      certificate uses (the drill's store, or a company-internal store)
#
# Requires: the sourcing script defines info(), success(), warn() and fail() (fail exits),
# and has sourced harden-env.sh, ensure-env-keys.sh, known-env-keys.sh, disk-preflight.sh,
# compose-health.sh, migrate-volumes.sh, verify-image-signatures.sh and docker-prereq.sh.
##############################################################################
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/brand.sh"
# shellcheck source=brand.sh
if [ -z "${BRAND_LOADED:-}" ] && [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib

RECOVER_WORK_DIR=".recover-work"
RECOVER_REGISTRY="${RECOVER_REGISTRY:-ghcr.io/erezrozenbaum}"
RECOVER_OUT=()
RECOVER_LAST_ERROR=""
RECOVER_LAST_CODE=""
RECOVER_LOG=""
RECOVER_WORK_ABS=""
RECOVER_FOLDER_ABS=""
RECOVER_IMAGE=""
RECOVER_NON_INTERACTIVE="${RECOVER_NON_INTERACTIVE:-0}"
RECOVER_ASSUME_YES="${RECOVER_ASSUME_YES:-0}"
RECOVER_RESUME="${RECOVER_RESUME:-0}"
RECOVER_KEEP_WORK="${RECOVER_KEEP_WORK:-0}"
# 1: a Docker volume of a deployed project that already holds data on this machine is replaced by the point's data
# (the default leaves it as it is and lists it for the owner's decision; docs/100 section 22.6).
RECOVER_REPLACE_VOLUMES="${RECOVER_REPLACE_VOLUMES:-0}"
# What the summary says about project data; a failure or an unrestored volume replaces it (docs/100 section 22.6).
RECOVER_VOLUMES_NOTE="put back into Docker volumes where the point held it; no project is started"
RECOVER_VOLUMES_WARN=""
RECOVER_FORCE="${RECOVER_FORCE:-0}"
RECOVER_USE_INSTALLER_VERSION="${RECOVER_USE_INSTALLER_VERSION:-0}"
RECOVER_POINT_WANTED="${EREZAGENT_RECOVER_POINT:-}"
RECOVER_STARTED_AT=0
# The Docker project name this recovery runs under (lib/compose-project.sh), and the e-mail the recovery point's
# secrets bundle names for its owner (a default for the certificate e-mail question).
RECOVER_PROJECT=""
RECOVER_OWNER_HINT=""
RECOVER_DOMAIN="localhost"
# Steps that did not finish although the data is back: what is missing, and the command that finishes it.
RECOVER_PENDING_WHAT=()
RECOVER_PENDING_FIX=()
RECOVER_PARTIAL=0

# ── small helpers ────────────────────────────────────────────────────────────

# recover_json_field <json line> <key>: the value of a flat field (a string without its quotes, or a
# bare number, true, false or null). The last occurrence wins; strings are unescaped.
recover_json_field() {
    local line="$1" key="$2" value
    value="$(printf '%s' "$line" | sed -nE 's/.*"'"$key"'": *"(([^"\\]|\\.)*)".*/\1/p' | tail -n 1)"
    if [ -n "$value" ]; then
        printf '%s' "$value" | sed 's/\\"/"/g; s/\\\\/\\/g'
        return 0
    fi
    printf '%s' "$line" | sed -nE 's/.*"'"$key"'": *(-?[0-9][0-9.]*|true|false|null).*/\1/p' | tail -n 1
}

recover_json_escape() {
    printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

recover_state_set() {
    local key="$1" value="$2" file="$RECOVER_WORK_DIR/state"
    [ -d "$RECOVER_WORK_DIR" ] || return 0
    if [ -f "$file" ]; then
        grep -v "^${key}=" "$file" > "${file}.tmp" 2>/dev/null || true
        mv -f "${file}.tmp" "$file"
    fi
    printf '%s=%s\n' "$key" "$value" >> "$file"
    chmod 600 "$file" 2>/dev/null || true
}

recover_state_get() {
    local key="$1" file="$RECOVER_WORK_DIR/state"
    [ -f "$file" ] || return 0
    grep "^${key}=" "$file" 2>/dev/null | tail -n 1 | cut -d= -f2- | tr -d '\r' || true
}

recover_step_done() { [ "$(recover_state_get "done_$1")" = "1" ]; }
recover_mark_done() { recover_state_set "done_$1" 1; }

recover_epoch() {
    local ts="${1%%.*}"
    ts="${ts%+*}"; ts="${ts%Z}"; ts="${ts/T/ }"
    date -u -d "$ts UTC" +%s 2>/dev/null || date -u -j -f '%Y-%m-%d %H:%M:%S' "$ts" +%s 2>/dev/null || true
}

recover_human_age() {
    local seconds="$1" days hours minutes
    [ -n "$seconds" ] && [ "$seconds" -ge 0 ] 2>/dev/null || { printf 'an unknown time'; return 0; }
    days=$((seconds / 86400)); hours=$(((seconds % 86400) / 3600)); minutes=$(((seconds % 3600) / 60))
    if [ "$days" -gt 0 ]; then printf '%s day(s) %s hour(s)' "$days" "$hours"
    elif [ "$hours" -gt 0 ]; then printf '%s hour(s) %s minute(s)' "$hours" "$minutes"
    else printf '%s minute(s)' "$minutes"; fi
}

# recover_env_value <file> <KEY> <default>: the value of the last KEY= line, quotes and CR removed.
recover_env_value() {
    local file="${1:-}" key="${2:-}" fallback="${3:-}" value=""
    if [ -f "$file" ]; then
        value="$(grep -E "^${key}=" "$file" 2>/dev/null | tail -n 1 | cut -d= -f2- | tr -d '\r' || true)"
        value="${value%\"}"; value="${value#\"}"
    fi
    printf '%s\n' "${value:-$fallback}"
}

# recover_manifest_alembic_head: the database revision this release ships, from images-manifest.json ("" when unknown).
recover_manifest_alembic_head() {
    local candidate
    for candidate in "${INSTALLER_DIR:+$INSTALLER_DIR/}images-manifest.json" installer/images-manifest.json images-manifest.json; do
        if [ -f "$candidate" ]; then
            sed -n 's/.*"alembic_head": *"\([^"]*\)".*/\1/p' "$candidate" | head -n 1
            return 0
        fi
    done
}

recover_semver_valid() { [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; }

# recover_version_gt a b: a is a newer release than b.
# Pure bash (no sort -V, which an older macOS sort lacks); a value that is not x.y.z is never newer.
recover_version_gt() {
    { recover_semver_valid "$1" && recover_semver_valid "$2"; } || return 1
    local a1 a2 a3 b1 b2 b3
    IFS=. read -r a1 a2 a3 <<< "$1"
    IFS=. read -r b1 b2 b3 <<< "$2"
    [ "$((10#$a1))" -ne "$((10#$b1))" ] && { [ "$((10#$a1))" -gt "$((10#$b1))" ]; return; }
    [ "$((10#$a2))" -ne "$((10#$b2))" ] && { [ "$((10#$a2))" -gt "$((10#$b2))" ]; return; }
    [ "$((10#$a3))" -gt "$((10#$b3))" ]
}

# ── asking ───────────────────────────────────────────────────────────────────

# recover_need <description> <env var name>: an unattended run that lacks a value stops and names it.
recover_need() {
    fail "Unattended recovery needs ${1}. Set ${2} and run again."
}

# recover_ask <var> <prompt> <default> [env var]: fills <var> from the env var, else asks.
recover_ask() {
    local var="$1" prompt="$2" default="${3:-}" envname="${4:-}" answer=""
    if [ -n "$envname" ] && [ -n "${!envname:-}" ]; then
        printf -v "$var" '%s' "${!envname}"
        return 0
    fi
    if [ "$RECOVER_NON_INTERACTIVE" = "1" ]; then
        printf -v "$var" '%s' "$default"
        return 0
    fi
    read -rp "  ${prompt}${default:+ [${default}]}: " answer || answer=""
    printf -v "$var" '%s' "${answer:-$default}"
}

# recover_ask_secret <var> <prompt> <env var>
recover_ask_secret() {
    local var="$1" prompt="$2" envname="$3" answer=""
    if [ -n "${!envname:-}" ]; then
        printf -v "$var" '%s' "${!envname}"
        return 0
    fi
    [ "$RECOVER_NON_INTERACTIVE" != "1" ] || recover_need "$prompt" "$envname"
    read -rsp "  ${prompt} (input hidden): " answer || answer=""
    echo ""
    printf -v "$var" '%s' "$answer"
}

recover_confirm() {
    local prompt="$1" answer=""
    [ "$RECOVER_ASSUME_YES" = "1" ] && return 0
    [ "$RECOVER_NON_INTERACTIVE" != "1" ] || return 0
    read -rp "  ${prompt} [y/N]: " answer || answer=""
    case "$answer" in y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

# ── running the recovery container ───────────────────────────────────────────

recover_show_event() {
    local line="$1" event
    event="$(recover_json_field "$line" event)"
    case "$event" in
        component_started) info "  downloading $(recover_json_field "$line" component) ..." ;;
        component_verified) info "  $(recover_json_field "$line" component) verified ($(recover_json_field "$line" seconds) s)" ;;
        db_step) info "  database: $(recover_json_field "$line" step)" ;;
        volume_restored) info "  project data: $(recover_json_field "$line" project) / $(recover_json_field "$line" volume): $(recover_json_field "$line" state)" ;;
        files_restored) info "  files: $(recover_json_field "$line" component) ($(recover_json_field "$line" files) file(s))" ;;
        ownership_fixed) info "  ownership fixed: $(recover_json_field "$line" component)" ;;
        check)
            case "$(recover_json_field "$line" state)" in
                failed) warn "  check $(recover_json_field "$line" name): FAILED -- $(recover_json_field "$line" detail)" ;;
                *) info "  check $(recover_json_field "$line" name): $(recover_json_field "$line" state)" ;;
            esac
            ;;
        epoch_written) info "  destination epoch: $(recover_json_field "$line" epoch)" ;;
        review_items_created) info "  records to review: $(recover_json_field "$line" count)" ;;
        report_failed) warn "  the Recovery Report could not be stored ($(recover_json_field "$line" error)); the application can build it later" ;;
        sentinel_ok) success "  the credential encryption key opens the restored data" ;;
        sentinel_absent) warn "  $(recover_json_field "$line" note)" ;;
        owner_hint) RECOVER_OWNER_HINT="$(recover_json_field "$line" email)" ;;
        error) RECOVER_LAST_ERROR="$(recover_json_field "$line" message)"; RECOVER_LAST_CODE="$(recover_json_field "$line" code)" ;;
    esac
}

# recover_exec <command...>: runs it with stdin closed, shows the progress events, keeps every stdout
# line in RECOVER_OUT, returns the exit code. stderr goes to the work log (engine log lines, no secrets).
recover_exec() {
    local line rc=0
    RECOVER_OUT=()
    RECOVER_LAST_ERROR=""
    RECOVER_LAST_CODE=""
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$'\r'}"
        case "$line" in
            __RC__*) rc="${line#__RC__}"; continue ;;
        esac
        [ -n "$line" ] || continue
        RECOVER_OUT+=("$line")
        recover_show_event "$line"
    done < <(set +e; MSYS_NO_PATHCONV=1 "$@" 2>>"$RECOVER_LOG" </dev/null; printf '__RC__%s\n' "$?")
    return "$rc"
}

recover_pass_env() {
    local name
    for name in EREZAGENT_RECOVER_KEY EREZAGENT_RECOVER_S3_ACCESS_KEY EREZAGENT_RECOVER_S3_SECRET_KEY EREZAGENT_RECOVER_ALLOW_INSECURE_S3; do
        if [ -n "${!name:-}" ]; then
            printf '%s\n' "-e" "$name"
        fi
    done
}

# Before the .env exists: a plain container of the api image.
recover_run_plain() {
    local -a args=(run --rm --entrypoint python)
    local item
    case "$(uname -s 2>/dev/null)" in
        Linux) args+=(--user "$(id -u):$(id -g)") ;;
    esac
    [ -z "${EREZAGENT_RECOVER_DOCKER_NETWORK:-}" ] || args+=(--network "$EREZAGENT_RECOVER_DOCKER_NETWORK")
    if [ -n "${EREZAGENT_RECOVER_CA_BUNDLE:-}" ]; then
        [ -f "$EREZAGENT_RECOVER_CA_BUNDLE" ] || fail "The CA bundle '${EREZAGENT_RECOVER_CA_BUNDLE}' does not exist."
        args+=(-v "$(cd "$(dirname "$EREZAGENT_RECOVER_CA_BUNDLE")" && pwd)/$(basename "$EREZAGENT_RECOVER_CA_BUNDLE"):/recover-ca.pem:ro" -e AWS_CA_BUNDLE=/recover-ca.pem)
    fi
    args+=(-v "${RECOVER_WORK_ABS}:/work")
    [ -z "$RECOVER_FOLDER_ABS" ] || args+=(-v "${RECOVER_FOLDER_ABS}:/backups-external")
    while IFS= read -r item; do args+=("$item"); done < <(recover_pass_env)
    args+=("$RECOVER_IMAGE" /app/scripts/recover.py "$@")
    recover_exec docker "${args[@]}"
}

# After the .env exists: the compose project's api service, as root (the volumes belong to the application user).
recover_run_compose() {
    local -a args=(compose run --rm --no-deps -T --user root --entrypoint python)
    local item
    args+=(-v "${RECOVER_WORK_ABS}:/work")
    while IFS= read -r item; do args+=("$item"); done < <(recover_pass_env)
    args+=(api /app/scripts/recover.py "$@")
    recover_exec docker "${args[@]}"
}

# recover_explain <step> <rc>: the engine's own plain sentence, plus what to do.
recover_explain() {
    local step="$1" rc="$2"
    local message="${RECOVER_LAST_ERROR:-the recovery container stopped without saying why (see ${RECOVER_LOG})}"
    case "$rc" in
        10) fail "${step}: the destination could not be reached. ${message} Check the address, the credentials and the network, then run again with --resume." ;;
        11) fail "${step}: ${message}" ;;
        12) fail "${step}: the recovery key is wrong for this recovery point. Nothing was downloaded or changed." ;;
        13) fail "${step}: ${message} The recovery point may be damaged; choose an earlier one with --point." ;;
        14) fail "${step}: ${message}" ;;
        15) fail "${step}: ${message} A part of the recovery point is missing at the destination; choose another one with --point." ;;
        16) fail "${step}: ${message}" ;;
        17) fail "${step}: ${message}" ;;
        20) fail "${step}: ${message} Nothing was written. If this database is a leftover of an earlier attempt that is not this recovery, remove the 'pgdata' volume yourself (docker compose down, then docker volume rm <project>_pgdata) and run again." ;;
        *) fail "${step}: ${message} Run again with --resume to continue from here; the log is ${RECOVER_LOG}." ;;
    esac
}

# ── step 1: prerequisites ────────────────────────────────────────────────────

# recover_is_interactive: a person is at the keyboard (install.sh decides; a sourced use falls back to the terminal).
recover_is_interactive() {
    [ "$RECOVER_NON_INTERACTIVE" != "1" ] || return 1
    if [ -n "${INSTALL_INTERACTIVE:-}" ]; then
        [ "${INSTALL_INTERACTIVE}" = "1" ]
        return
    fi
    [ -t 0 ]
}

# recover_resume_command: the exact command that continues this recovery.
recover_resume_command() {
    if [ -f installer/install.sh ]; then
        printf 'bash installer/install.sh --recover --resume'
    else
        printf 'bash install.sh --recover --resume'
    fi
}

recover_check_architecture() {
    command -v host_kernel >/dev/null 2>&1 || return 0
    [ "$(host_kernel)" = "Linux" ] || return 0
    case "$(host_arch)" in
        x86_64|amd64) ;;
        *) fail "This computer's processor architecture is $(host_arch). ${BRAND_NAME}'s images are built for x86_64 (Intel or AMD) only; ARM computers (arm64) are not supported yet. Run the recovery on an x86_64 computer. Nothing was changed." ;;
    esac
}

# recover_ensure_docker: the same prerequisite steps install.sh takes. On Linux a missing Docker (or Compose
# plugin) is offered from Docker's official repository, with consent (--install-docker or --yes, or the answer).
recover_ensure_docker() {
    local interactive=0 consent=0
    recover_is_interactive && interactive=1
    if [ "${INSTALL_DOCKER_CONSENT:-0}" = "1" ] || [ "$RECOVER_ASSUME_YES" = "1" ]; then consent=1; fi
    if ! command -v docker >/dev/null 2>&1; then
        if command -v docker_install_offer >/dev/null 2>&1; then
            docker_install_offer "$interactive" "$consent" 0 || fail "${DOCKER_INSTALL_MESSAGE:-$(docker_missing_message)}"
        fi
        command -v docker >/dev/null 2>&1 || fail "$(docker_missing_message)"
    fi
    if ! docker compose version >/dev/null 2>&1; then
        if command -v docker_install_offer >/dev/null 2>&1; then
            docker_install_offer "$interactive" "$consent" 1 || fail "$(compose_missing_message) ${DOCKER_INSTALL_MESSAGE:-}"
        fi
        docker compose version >/dev/null 2>&1 || fail "$(compose_missing_message)"
    fi
    compose_version_preflight || fail "${COMPOSE_VERSION_FAIL_MESSAGE}"
    docker_daemon_preflight || fail "$DOCKER_PREFLIGHT_MESSAGE"
    if command -v preflight_docker_supported >/dev/null 2>&1; then
        preflight_docker_supported || fail "${DOCKER_KIND_MESSAGE:-$(docker_missing_message)} Nothing was changed."
    fi
    command -v curl >/dev/null 2>&1 || fail "curl not found. Install it with your system's package manager (for example: sudo apt-get install curl), then run the recovery again."
    command -v openssl >/dev/null 2>&1 || fail "openssl not found. Install it with your system's package manager (for example: sudo apt-get install openssl), then run the recovery again."
    if command -v docker_enable_at_boot_offer >/dev/null 2>&1; then
        docker_enable_at_boot_offer "$interactive" "$RECOVER_ASSUME_YES"
    fi
}

# recover_print_lines <text>: one warning per non-empty line.
recover_print_lines() {
    local line
    while IFS= read -r line; do
        [ -z "$line" ] || warn "$line"
    done <<LINES
$1
LINES
}

# recover_host_checks: memory, processor cores, free disk where Docker keeps its data, and the ports the stack
# publishes, so a computer that cannot run ErezAgent is found before the key is asked for and before anything is
# restored (--skip-hardware-check, --force and --skip-port-check are the same overrides as for an installation).
recover_host_checks() {
    if command -v preflight_hardware >/dev/null 2>&1; then
        if ! preflight_hardware install "${SKIP_HARDWARE:-0}" "$RECOVER_FORCE"; then
            recover_print_lines "$PREFLIGHT_PROBLEMS"
            fail "This computer is below what ${BRAND_NAME} needs (see above). Nothing was changed. Use a larger machine; ${BRAND_NAME} support can tell you whether $(host_option_name skip-hardware-check) (memory, CPU) or $(host_option_name force) (disk) is safe for your case."
        fi
        recover_print_lines "$PREFLIGHT_WARNINGS"
    fi
    if command -v preflight_ports >/dev/null 2>&1; then
        if ! preflight_ports install "${SKIP_PORTS:-0}" docker-compose.yml .env; then
            recover_print_lines "$PREFLIGHT_PROBLEMS"
            fail "A port ${BRAND_NAME} needs is in use (see above). Nothing was changed. Free the port and run the recovery again (to continue anyway: --skip-port-check)."
        fi
        recover_print_lines "$PREFLIGHT_WARNINGS"
    fi
}

# recover_name_conflicts <project>: one line per container with one of ErezAgent's fixed names (erezagent_*) that
# belongs to another Docker project than <project> (or to none). Compose cannot create a second set of them.
recover_name_conflicts() {
    local project="$1" row name label tab=$'\t'
    docker ps -a --filter "name=^erezagent_" --format '{{.Names}}'"$tab"'{{.Label "com.docker.compose.project"}}' 2>/dev/null | tr -d '\r' | while IFS= read -r row; do
        [ -n "$row" ] || continue
        name="${row%%"$tab"*}"
        label=""
        [ "$row" = "$name" ] || label="${row#*"$tab"}"
        [ "$label" = "$project" ] || printf '%s (%s)\n' "$name" "${label:-not started by Docker Compose}"
    done || true
    return 0
}

recover_conflict_message() {
    printf '%s' "Another ${BRAND_NAME} installation (or a leftover of one) is on this computer: containers with ${BRAND_NAME}'s fixed names exist and belong to another Docker project ($1). Two installations cannot run side by side here, because the containers have fixed names. Stop and remove the other one first (in its folder: docker compose down), or run the recovery on another computer. Nothing was changed."
}

# recover_pick_project: the Docker project name this recovery runs under, by the one rule of lib/compose-project.sh:
# a recovery on a computer with no ErezAgent containers and no ErezAgent data volumes is a new installation and gets
# "erezagent"; data of another name stops it with the reason. Containers with ErezAgent's fixed names that belong to
# another project stop it too.
recover_pick_project() {
    local conflicts shown
    RECOVER_PROJECT=""
    # The recovery drill (tools/recovery_drill.py) names its project itself and shares the host with other stacks
    # whose container names its compose override resets: nothing else on the host is a clash.
    if [ "${EREZAGENT_RECOVER_SHARED_HOST:-}" = "1" ] && [ -n "${COMPOSE_PROJECT_SHELL_VALUE:-${COMPOSE_PROJECT_NAME:-}}" ]; then
        RECOVER_PROJECT="${COMPOSE_PROJECT_SHELL_VALUE:-$COMPOSE_PROJECT_NAME}"
        export COMPOSE_PROJECT_NAME="$RECOVER_PROJECT"
        return 0
    fi
    if [ -f .env ] && [ "$(recover_state_get done_env)" = "1" ]; then
        RECOVER_PROJECT="$(compose_project_env_value .env 2>/dev/null || true)"
        [ -n "$RECOVER_PROJECT" ] || RECOVER_PROJECT="$(compose_project_folder_name 2>/dev/null || true)"
    elif command -v compose_project_resolve >/dev/null 2>&1; then
        if compose_project_resolve new; then
            RECOVER_PROJECT="$COMPOSE_PROJECT_CHOSEN"
        else
            fail "${COMPOSE_PROJECT_PROBLEM} A recovery needs a Docker environment with no ${BRAND_NAME} in it: remove that installation first (in its folder: docker compose down, and docker volume rm for its volumes if you no longer need them), or run the recovery on another computer. Nothing was changed."
        fi
    else
        RECOVER_PROJECT="erezagent"
    fi
    conflicts="$(recover_name_conflicts "$RECOVER_PROJECT")"
    if [ -n "$conflicts" ]; then
        shown="$(printf '%s' "$conflicts" | tr '\n' ',' | sed 's/,$//; s/,/, /g')"
        fail "$(recover_conflict_message "$shown")"
    fi
    export COMPOSE_PROJECT_NAME="$RECOVER_PROJECT"
}

recover_prerequisites() {
    info "Step 1/13 -- Checking prerequisites..."
    recover_check_architecture
    recover_ensure_docker
    [ -f docker-compose.yml ] || fail "docker-compose.yml not found in $(pwd). Run this from the complete ${BRAND_NAME} release folder."
    success "Docker and Docker Compose answer."
    mkdir -p "$RECOVER_WORK_DIR"
    chmod 700 "$RECOVER_WORK_DIR" 2>/dev/null || true
    RECOVER_WORK_ABS="$(cd "$RECOVER_WORK_DIR" && pwd)"
    RECOVER_LOG="$RECOVER_WORK_ABS/recover.log"
    : >> "$RECOVER_LOG"
    chmod 600 "$RECOVER_LOG" 2>/dev/null || true
    # Resuming: an .env here is fine only when it is the one this recovery wrote.
    if [ -f .env ] && [ "$(recover_state_get done_env)" != "1" ]; then
        fail "This folder already holds an installation (.env). Recovery needs a folder with no .env; to continue an interrupted recovery here, run it again with --resume."
    fi
    recover_host_checks
    recover_pick_project
}

# ── step 2: destination ──────────────────────────────────────────────────────

# recover_trim <value>: strip a space, tab, CR or LF from both ends (the one whitespace rule of every R2 input in
# the application, install.sh, install.ps1 and the web installer). Any other whitespace stays and fails the match,
# as does a newline or tab inside the value. Pure bash: no locale-dependent character class.
recover_trim() {
    local v="${1:-}" edge=$' \t\r\n'
    while [ -n "$v" ] && [[ "$edge" == *"${v:0:1}"* ]]; do v="${v:1}"; done
    while [ -n "$v" ] && [[ "$edge" == *"${v: -1}"* ]]; do v="${v%?}"; done
    printf '%s' "$v"
}

# recover_r2_endpoint <account id> <jurisdiction>: the S3 address of a Cloudflare R2 account, or nothing (return 1) when
# either value is not valid. The same rule as services/recovery_destinations.r2_endpoint, the web installer and the
# application: 32 lowercase hex characters, jurisdiction default, eu or fedramp (a jurisdictional bucket is reachable only
# through its own address).
recover_r2_endpoint() {
    local account area infix=""
    account="$(recover_trim "${1:-}")"
    account="$(printf '%s' "$account" | tr 'A-F' 'a-f')"
    [[ "$account" =~ ^[0-9a-f]{32}$ ]] || return 1
    area="$(recover_trim "${2:-default}")"
    area="$(printf '%s' "$area" | tr 'A-Z' 'a-z')"
    [ -n "$area" ] || area=default
    case "$area" in
        default) infix="" ;;
        eu|fedramp) infix="${area}." ;;
        *) return 1 ;;
    esac
    printf 'https://%s.%sr2.cloudflarestorage.com' "$account" "$infix"
}

# recover_check_external_path <absolute folder>: the recovery folder becomes RECOVERY_EXTERNAL_PATH in the .env and a
# volume of docker-compose.yml, written without quotes, so it may hold only letters, digits, space and . _ - /
# (no space at either end), and a network path (//server/share) cannot be a volume of the containers. The same rule as
# install.sh. Checked before anything is downloaded.
recover_check_external_path() {
    local path="$1" pattern='^[A-Za-z0-9._/ -]+$'
    case "$path" in
        //*) fail "The folder '${path}' is a network path (//server/share). Docker cannot use it directly: mount the share on this computer (for example under /mnt/recovery) and give that mounted folder. Nothing was changed." ;;
    esac
    if ! [[ "$path" =~ $pattern ]]; then
        fail "The folder '${path}' cannot be used as the recovery folder: only letters, digits, space and . _ - / are allowed in its path (no \$, #, quotes or a colon). Copy the recovery points to a folder whose path uses only those characters and run the recovery again. Nothing was changed."
    fi
    case "$path" in
        " "*|*" ") fail "The folder '${path}' cannot be used as the recovery folder: its path may not start or end with a space. Nothing was changed." ;;
    esac
}

recover_destination() {
    local kind="${EREZAGENT_RECOVER_DEST_KIND:-}" endpoint bucket region prefix path_style folder
    info "Step 2/13 -- Where are the recovery points?"
    RECOVER_IMAGE="${RECOVER_REGISTRY}/erezagent-api:${EREZAGENT_VERSION}"
    if [ "$RECOVER_RESUME" = "1" ] && [ -f "$RECOVER_WORK_ABS/destination.json" ] && [ -n "$(recover_state_get dest_kind)" ]; then
        # The destination file holds no secret: only the bucket credentials are asked for again.
        if [ "$(recover_state_get dest_kind)" = "folder" ]; then
            RECOVER_FOLDER_ABS="$(recover_state_get dest_folder)"
            [ -d "$RECOVER_FOLDER_ABS" ] || fail "The folder '${RECOVER_FOLDER_ABS}' is not reachable."
            recover_check_external_path "$RECOVER_FOLDER_ABS"
        else
            recover_ask EREZAGENT_RECOVER_S3_ACCESS_KEY "Access key ID" "" EREZAGENT_RECOVER_S3_ACCESS_KEY
            recover_ask_secret EREZAGENT_RECOVER_S3_SECRET_KEY "Secret access key" EREZAGENT_RECOVER_S3_SECRET_KEY
            export EREZAGENT_RECOVER_S3_ACCESS_KEY EREZAGENT_RECOVER_S3_SECRET_KEY
        fi
        info "Using the destination from the interrupted recovery."
        recover_pull_tool_image
        return 0
    fi
    if [ -z "$kind" ]; then
        if [ "$RECOVER_NON_INTERACTIVE" = "1" ]; then recover_need "the destination kind" EREZAGENT_RECOVER_DEST_KIND; fi
        echo "  1) S3-compatible bucket (AWS S3, Backblaze B2, Wasabi, MinIO...)"
        echo "  2) Cloudflare R2"
        echo "  3) A folder (external drive, USB stick, network share)"
        read -rp "  Select [1-3, default 1]: " kind || kind=""
        case "${kind:-1}" in 2) kind=r2 ;; 3) kind=folder ;; *) kind=s3 ;; esac
    fi
    case "$kind" in
        folder)
            recover_ask folder "Folder that holds the recovery points" "" EREZAGENT_RECOVER_FOLDER
            [ -n "$folder" ] || fail "A folder is needed."
            # Inside WSL a folder on a Windows drive may be given as Windows writes it (D:\...).
            if command -v backup_folder_local_path >/dev/null 2>&1; then folder="$(backup_folder_local_path "$folder")"; fi
            case "$folder" in //*) recover_check_external_path "$folder" ;; esac
            [ -d "$folder" ] || fail "The folder '${folder}' does not exist or is not reachable."
            RECOVER_FOLDER_ABS="$(cd "$folder" && pwd)"
            recover_check_external_path "$RECOVER_FOLDER_ABS"
            printf '{"kind":"folder","path":"/backups-external"}\n' > "$RECOVER_WORK_ABS/destination.json"
            recover_state_set dest_kind folder
            recover_state_set dest_folder "$RECOVER_FOLDER_ABS"
            ;;
        s3)
            recover_ask endpoint "S3 endpoint address (blank for AWS S3)" "" EREZAGENT_RECOVER_S3_ENDPOINT
            recover_ask bucket "Bucket name" "" EREZAGENT_RECOVER_S3_BUCKET
            recover_ask region "Region" "us-east-1" EREZAGENT_RECOVER_S3_REGION
            recover_ask prefix "Folder inside the bucket (blank for none)" "" EREZAGENT_RECOVER_S3_PREFIX
            recover_ask path_style "Path-style addresses (true for MinIO and most self-hosted)" "false" EREZAGENT_RECOVER_S3_PATH_STYLE
            [ -n "$bucket" ] || fail "A bucket name is needed."
            local field
            for field in "$endpoint" "$bucket" "$region" "$prefix"; do
                [[ "$field" =~ ^[A-Za-z0-9._:/@-]*$ ]] || fail "The destination details may only hold letters, digits and . _ : / @ -."
            done
            [[ "$path_style" == "true" ]] || path_style=false
            if [ -z "${EREZAGENT_RECOVER_S3_ACCESS_KEY:-}" ]; then
                recover_ask EREZAGENT_RECOVER_S3_ACCESS_KEY "Access key ID" "" EREZAGENT_RECOVER_S3_ACCESS_KEY
            fi
            recover_ask_secret EREZAGENT_RECOVER_S3_SECRET_KEY "Secret access key" EREZAGENT_RECOVER_S3_SECRET_KEY
            export EREZAGENT_RECOVER_S3_ACCESS_KEY EREZAGENT_RECOVER_S3_SECRET_KEY
            local insecure=""
            [ "${EREZAGENT_RECOVER_ALLOW_INSECURE_S3:-}" != "1" ] || insecure=',"allow_insecure":true'
            {
                printf '{"kind":"s3","bucket":"%s","region":"%s","prefix":"%s","path_style":%s' \
                    "$bucket" "$region" "$prefix" "$path_style"
                [ -z "$endpoint" ] || printf ',"endpoint_url":"%s"' "$endpoint"
                printf ',"access_key_env":"EREZAGENT_RECOVER_S3_ACCESS_KEY","secret_key_env":"EREZAGENT_RECOVER_S3_SECRET_KEY"%s}\n' "$insecure"
            } > "$RECOVER_WORK_ABS/destination.json"
            recover_state_set dest_kind s3
            ;;
        r2)
            local account jurisdiction r2_endpoint
            recover_ask account "Cloudflare account ID (32 letters and digits, from the Cloudflare dashboard)" "" EREZAGENT_RECOVER_R2_ACCOUNT_ID
            recover_ask jurisdiction "Jurisdiction of the bucket (default, eu or fedramp)" "default" EREZAGENT_RECOVER_R2_JURISDICTION
            recover_ask bucket "Bucket name" "" EREZAGENT_RECOVER_S3_BUCKET
            recover_ask prefix "Folder inside the bucket (blank for none)" "" EREZAGENT_RECOVER_S3_PREFIX
            account="$(recover_trim "$account")"
            account="$(printf '%s' "$account" | tr 'A-F' 'a-f')"
            jurisdiction="$(recover_trim "${jurisdiction:-default}")"
            jurisdiction="$(printf '%s' "$jurisdiction" | tr 'A-Z' 'a-z')"
            [ -n "$jurisdiction" ] || jurisdiction=default
            bucket="$(recover_trim "$bucket")"
            prefix="$(recover_trim "$prefix")"
            r2_endpoint="$(recover_r2_endpoint "$account" "$jurisdiction")" \
                || fail "The Cloudflare account ID is 32 letters and digits (0-9, a-f) and the jurisdiction is default, eu or fedramp."
            [[ "$bucket" =~ ^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$ ]] || fail "A Cloudflare R2 bucket name is 3 to 63 characters: lowercase letters, digits and hyphens."
            [[ "$prefix" =~ ^[A-Za-z0-9._:/@-]*$ ]] || fail "The destination details may only hold letters, digits and . _ : / @ -."
            if [ -z "${EREZAGENT_RECOVER_S3_ACCESS_KEY:-}" ]; then
                recover_ask EREZAGENT_RECOVER_S3_ACCESS_KEY "R2 Access Key ID" "" EREZAGENT_RECOVER_S3_ACCESS_KEY
            fi
            recover_ask_secret EREZAGENT_RECOVER_S3_SECRET_KEY "R2 Secret Access Key" EREZAGENT_RECOVER_S3_SECRET_KEY
            export EREZAGENT_RECOVER_S3_ACCESS_KEY EREZAGENT_RECOVER_S3_SECRET_KEY
            printf '{"kind":"s3","provider":"cloudflare_r2","account_id":"%s","jurisdiction":"%s","bucket":"%s","region":"auto","prefix":"%s","path_style":true,"endpoint_url":"%s","access_key_env":"EREZAGENT_RECOVER_S3_ACCESS_KEY","secret_key_env":"EREZAGENT_RECOVER_S3_SECRET_KEY"}\n' \
                "$account" "$jurisdiction" "$bucket" "$prefix" "$r2_endpoint" > "$RECOVER_WORK_ABS/destination.json"
            recover_state_set dest_kind s3
            ;;
        *) fail "Unknown destination kind '${kind}': use s3, r2 or folder." ;;
    esac
    chmod 600 "$RECOVER_WORK_ABS/destination.json" 2>/dev/null || true

    recover_pull_tool_image
}

recover_pull_tool_image() {
    info "Pulling the recovery tool (${RECOVER_IMAGE})..."
    docker pull "$RECOVER_IMAGE" >>"$RECOVER_LOG" 2>&1 \
        || { docker image inspect "$RECOVER_IMAGE" >/dev/null 2>&1 || fail "The recovery tool image ${RECOVER_IMAGE} could not be downloaded. Check the internet connection."; }
    recover_verify_tool_image
}

# recover_manifest_value <service|version>: the digest recorded for a service image, or the manifest's own
# version, from the images-manifest.json that ships with this installer ("" when there is none).
recover_manifest_value() {
    local what="$1" candidate
    for candidate in "${INSTALLER_DIR:+$INSTALLER_DIR/}images-manifest.json" installer/images-manifest.json images-manifest.json; do
        [ -f "$candidate" ] || continue
        if [ "$what" = "version" ]; then
            sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' "$candidate" | head -n 1
        else
            awk -v svc="$what" 'index($0, "\"" svc "\":") > 0 { f = 1 } f && index($0, "\"digest\"") > 0 { v = $0; sub(/.*"digest": *"/, "", v); sub(/".*/, "", v); print v; exit }' "$candidate"
        fi
        return 0
    done
}

# recover_verify_tool_image: the recovery tool is the first image that receives the recovery key and the bucket
# secret, so it is verified before any container runs: against the signed build list of this release
# (verify_pulled_images; also cosign when installer/cosign.pub is published), and the image must carry the
# digest this installer's manifest records for it, when the manifest records one.
recover_verify_tool_image() {
    local digest manifest_version actual
    verify_pulled_images "$EREZAGENT_VERSION" api \
        || fail "The recovery tool image ${RECOVER_IMAGE} could not be verified (see the lines above), so the recovery key and the bucket secret are not given to it. Do not bypass this check."
    digest="$(recover_manifest_value api)"
    manifest_version="$(recover_manifest_value version)"
    if [ -n "$digest" ] && [ "$digest" != "null" ] && [ "$manifest_version" = "$EREZAGENT_VERSION" ]; then
        actual="$(docker image inspect --format '{{join .RepoDigests " "}}' "$RECOVER_IMAGE" 2>/dev/null || true)"
        case "$actual" in
            *"$digest"*) info "  recovery tool digest verified" ;;
            *) fail "The recovery tool image ${RECOVER_IMAGE} on this machine does not match the digest this installer records for it (${digest}). It may have been replaced; nothing was started and the recovery key was not used." ;;
        esac
    else
        warn "This installer's manifest records no digest for the recovery tool image, so it is trusted only as far as the signature check above."
    fi
}

# ── steps 3-5: list, key, choose ─────────────────────────────────────────────

recover_list_points() {
    local rc=0 line count=0
    info "Step 3/13 -- Looking for recovery points..."
    recover_run_plain list --destination /work/destination.json || rc=$?
    [ "$rc" -eq 0 ] || recover_explain "Listing the recovery points" "$rc"
    RECOVER_POINT_LINES=()
    for line in ${RECOVER_OUT[@]+"${RECOVER_OUT[@]}"}; do
        [ "$(recover_json_field "$line" event)" = "point" ] || continue
        RECOVER_POINT_LINES+=("$line")
        count=$((count + 1))
    done
    [ "$count" -gt 0 ] || fail "No recovery points were found at this destination. Check the bucket, the folder inside it and the credentials."
    # Newest first.
    local sorted
    sorted="$(for line in ${RECOVER_POINT_LINES[@]+"${RECOVER_POINT_LINES[@]}"}; do printf '%s\t%s\n' "$(recover_json_field "$line" created_at)" "$line"; done | sort -r | cut -f2-)"
    RECOVER_POINT_LINES=()
    while IFS= read -r line; do [ -z "$line" ] || RECOVER_POINT_LINES+=("$line"); done <<< "$sorted"
    echo ""
    echo "  Recovery points (newest first):"
    local index=0 damaged
    for line in ${RECOVER_POINT_LINES[@]+"${RECOVER_POINT_LINES[@]}"}; do
        index=$((index + 1))
        damaged="$(recover_json_field "$line" damaged)"
        printf '   %2s) %s  v%s  %s MB  installation %s%s\n' "$index" \
            "$(recover_json_field "$line" created_at | cut -c1-19)" \
            "$(recover_json_field "$line" app_version)" \
            "$(( $(recover_json_field "$line" total_bytes | sed 's/null/0/;s/^$/0/') / 1048576 ))" \
            "$(recover_json_field "$line" installation_id | cut -c1-8)" \
            "$([ -z "$damaged" ] || [ "$damaged" = "null" ] || printf '  [unreadable: %s]' "$damaged")"
    done
    echo ""
}

# Picks RECOVER_POINT_LINE: the --point id, else the newest readable one (asked when interactive).
recover_choose_point() {
    local line wanted="$RECOVER_POINT_WANTED" choice="" damaged
    RECOVER_POINT_LINE=""
    if [ -n "$wanted" ] && [ "$wanted" != "latest" ]; then
        for line in ${RECOVER_POINT_LINES[@]+"${RECOVER_POINT_LINES[@]}"}; do
            if [ "$(recover_json_field "$line" point_id)" = "$wanted" ]; then RECOVER_POINT_LINE="$line"; fi
        done
        [ -n "$RECOVER_POINT_LINE" ] || fail "There is no recovery point '${wanted}' at this destination."
    else
        for line in ${RECOVER_POINT_LINES[@]+"${RECOVER_POINT_LINES[@]}"}; do
            damaged="$(recover_json_field "$line" damaged)"
            if [ -z "$damaged" ] || [ "$damaged" = "null" ]; then RECOVER_POINT_LINE="$line"; break; fi
        done
        [ -n "$RECOVER_POINT_LINE" ] || fail "Every recovery point at this destination is unreadable."
        if [ "$RECOVER_NON_INTERACTIVE" != "1" ] && [ "${#RECOVER_POINT_LINES[@]}" -gt 1 ]; then
            read -rp "  Which one? Enter the number [1 = the newest readable one]: " choice || choice=""
            if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#RECOVER_POINT_LINES[@]}" ]; then
                RECOVER_POINT_LINE="${RECOVER_POINT_LINES[$((choice - 1))]}"
            fi
        fi
    fi
    RECOVER_POINT_ID="$(recover_json_field "$RECOVER_POINT_LINE" point_id)"
    RECOVER_POINT_CREATED="$(recover_json_field "$RECOVER_POINT_LINE" created_at)"
    RECOVER_POINT_VERSION="$(recover_json_field "$RECOVER_POINT_LINE" app_version)"
    RECOVER_POINT_BYTES="$(recover_json_field "$RECOVER_POINT_LINE" total_bytes)"
    RECOVER_INSTALLATION="$(recover_json_field "$RECOVER_POINT_LINE" installation_id)"
    [ -n "$RECOVER_POINT_ID" ] || fail "That recovery point cannot be used."
}

recover_check_key() {
    local attempts=0 rc epoch_point epoch_now age
    info "Step 4/13 -- Checking the recovery key..."
    while :; do
        recover_ask_secret EREZAGENT_RECOVER_KEY "Recovery key" EREZAGENT_RECOVER_KEY
        export EREZAGENT_RECOVER_KEY
        rc=0
        recover_run_plain verify-key --destination /work/destination.json --installation "$RECOVER_INSTALLATION" \
            --point "$RECOVER_POINT_ID" --key-env EREZAGENT_RECOVER_KEY || rc=$?
        [ "$rc" -ne 0 ] || break
        attempts=$((attempts + 1))
        if [ "$rc" -eq 12 ] && [ "$RECOVER_NON_INTERACTIVE" != "1" ] && [ "$attempts" -lt 3 ]; then
            warn "That recovery key does not open this recovery point. Check the characters and try again."
            unset EREZAGENT_RECOVER_KEY
            continue
        fi
        recover_explain "Checking the recovery key" "$rc"
    done
    success "The recovery key opens recovery point ${RECOVER_POINT_ID}."
    epoch_point="$(recover_epoch "$RECOVER_POINT_CREATED")"
    epoch_now="$(date -u +%s)"
    if [ -n "$epoch_point" ]; then
        age="$(recover_human_age $((epoch_now - epoch_point)))"
    else
        age="an unknown time"
    fi
    echo ""
    echo "  Step 5/13 -- Recovery point ${RECOVER_POINT_ID}"
    echo "    Made:          ${RECOVER_POINT_CREATED} (${age} ago)"
    echo "    Release:       v${RECOVER_POINT_VERSION}"
    echo -e "    ${YELLOW:-}Potential data loss: everything entered after that time is not in this recovery point (about ${age}).${NC:-}"
    echo ""
    recover_confirm "Recover this point?" || fail "Recovery cancelled -- nothing was changed."
}

# ── step 6-7: compatibility and download ─────────────────────────────────────

recover_compatibility() {
    info "Step 6/13 -- Checking that this installer can restore the point..."
    if recover_version_gt "$RECOVER_POINT_VERSION" "$EREZAGENT_VERSION"; then
        fail "This recovery point was made by ${BRAND_NAME} ${RECOVER_POINT_VERSION}, but this installer only knows ${EREZAGENT_VERSION}. Download the ${BRAND_NAME} ${RECOVER_POINT_VERSION} (or newer) installer and run the recovery from it. Nothing was changed."
    fi
    # The release's own images-manifest.json names the database revision it ships (tools/fill_image_digests.py):
    # a point whose database is newer cannot be opened by this release, whatever its version string says.
    local manifest_head point_head
    manifest_head="$(recover_manifest_alembic_head)"
    point_head="$(recover_json_field "$RECOVER_POINT_LINE" alembic_head)"
    if [[ "$manifest_head" =~ ^[0-9]+$ ]] && [[ "$point_head" =~ ^[0-9]+$ ]] && [ "$point_head" -gt "$manifest_head" ]; then
        fail "The database in this recovery point is at revision ${point_head}, newer than revision ${manifest_head}, the newest this installer's release ships. Download the ${BRAND_NAME} ${RECOVER_POINT_VERSION} (or newer) installer and run the recovery from it. Nothing was changed."
    fi
    local needed_kb free_kb
    needed_kb=$(( (${RECOVER_POINT_BYTES:-0} / 1024) * 22 / 10 + 204800 ))
    free_kb="$(df -Pk . 2>/dev/null | awk 'NR==2 {print $4}')"
    if [ -n "$free_kb" ] && [ "$free_kb" -lt "$needed_kb" ] 2>/dev/null && [ "$RECOVER_FORCE" != "1" ]; then
        fail "There is not enough free disk space here: about $((needed_kb / 1024)) MB are needed for the download and the restore, $((free_kb / 1024)) MB are free. Free some space, or run again with --force."
    fi
    # The images of the release the point was made on are downloaded to Docker's own disk, which can be another
    # drive than this folder: their size comes from this release's manifest (lib/disk-preflight.sh).
    if command -v disk_preflight_check >/dev/null 2>&1; then
        local image_version="$RECOVER_POINT_VERSION"
        if [ "$RECOVER_USE_INSTALLER_VERSION" = "1" ] || ! recover_semver_valid "$image_version"; then image_version="$EREZAGENT_VERSION"; fi
        disk_preflight_check "$image_version" 0 "$RECOVER_FORCE" || fail "${DISK_FAIL_MESSAGE}"
    fi
    success "The point can be restored by this installer."
}

# recover_reconcile_point_change: the work folder remembers which recovery point it holds. Choosing another point on a
# later run drops the point that was already downloaded (and its kept key-check record), so the chosen one is the
# one that is downloaded; once the .env or the database came from the earlier point it is too late to switch.
recover_reconcile_point_change() {
    local previous step
    previous="$(recover_state_get point_id)"
    [ -n "$previous" ] && [ "$previous" != "$RECOVER_POINT_ID" ] || return 0
    for step in env db files started; do
        if recover_step_done "$step"; then
            fail "An earlier recovery in this folder already built its .env and database from recovery point ${previous}. Continue it with --point ${previous}, or start again with ${RECOVER_POINT_ID}: remove ./${RECOVER_WORK_DIR}, ./.env and the Docker volumes of this installation (docker compose down -v), then run the recovery again."
        fi
    done
    rm -rf "${RECOVER_WORK_DIR:?}/point" "${RECOVER_WORK_DIR:?}/kept" 2>/dev/null || true
    if [ -f "$RECOVER_WORK_DIR/state" ]; then
        grep -v '^done_downloaded=' "$RECOVER_WORK_DIR/state" > "$RECOVER_WORK_DIR/state.tmp" 2>/dev/null || true
        mv -f "$RECOVER_WORK_DIR/state.tmp" "$RECOVER_WORK_DIR/state" 2>/dev/null || true
    fi
    info "Recovery point ${RECOVER_POINT_ID} was chosen instead of ${previous}: the earlier download was removed."
}

recover_download() {
    local rc=0
    info "Step 7/13 -- Downloading and verifying the recovery point (this can take a while)..."
    if recover_step_done downloaded && [ -f "$RECOVER_WORK_DIR/point/download.complete" ]; then
        info "  already downloaded and verified (resuming)."
    else
        recover_run_plain download --destination /work/destination.json --installation "$RECOVER_INSTALLATION" \
            --point "$RECOVER_POINT_ID" --key-env EREZAGENT_RECOVER_KEY --out /work/point || rc=$?
        [ "$rc" -eq 0 ] || recover_explain "Downloading the recovery point" "$rc"
        recover_mark_done downloaded
    fi
    recover_state_set point_id "$RECOVER_POINT_ID"
    recover_state_set installation_id "$RECOVER_INSTALLATION"
    recover_state_set point_created "$RECOVER_POINT_CREATED"
    unset EREZAGENT_RECOVER_KEY
    recover_restore_kept
    recover_ensure_sentinel

    rc=0
    RECOVER_OWNER_HINT=""
    recover_run_plain describe --from /work/point || rc=$?
    [ "$rc" -eq 0 ] || recover_explain "Reading the recovery point" "$rc"
    RECOVER_IMAGE_LINES=()
    local line
    for line in ${RECOVER_OUT[@]+"${RECOVER_OUT[@]}"}; do
        case "$(recover_json_field "$line" event)" in
            manifest_summary)
                RECOVER_TARGET_VERSION="$(recover_json_field "$line" erezagent_version)"
                RECOVER_POSTGRES_VERSION="$(recover_json_field "$line" postgres_version)"
                RECOVER_SUMMARY_LINE="$line"
                ;;
            image) RECOVER_IMAGE_LINES+=("$line") ;;
        esac
    done
    if [ "$RECOVER_USE_INSTALLER_VERSION" = "1" ] || ! recover_semver_valid "${RECOVER_TARGET_VERSION:-}"; then
        RECOVER_TARGET_VERSION="$EREZAGENT_VERSION"
    fi
    recover_check_postgres_major
    recover_state_set target_version "$RECOVER_TARGET_VERSION"
}

# The two small results a stopped run keeps (see recover_keep_results): put back into a point that was downloaded
# again, so the credential key is still checked and the project-data result still reaches the report.
recover_restore_kept() {
    local file
    [ -d "$RECOVER_WORK_DIR/kept" ] || return 0
    [ -d "$RECOVER_WORK_DIR/point" ] || return 0
    for file in sentinel.json project-volumes-result.json; do
        if [ -f "$RECOVER_WORK_DIR/kept/$file" ] && [ ! -f "$RECOVER_WORK_DIR/point/$file" ]; then
            cp -p "$RECOVER_WORK_DIR/kept/$file" "$RECOVER_WORK_DIR/point/$file" 2>/dev/null || true
            chmod 600 "$RECOVER_WORK_DIR/point/$file" 2>/dev/null || true
        fi
    done
}

# recover_ensure_sentinel: the key-check record is written by the step that builds the .env. A resumed run whose .env
# was built earlier, with no record kept, must obtain it again from the point (the bundle is downloaded again), or
# the credential encryption key would not be checked at all. The .env this makes is discarded unread.
recover_ensure_sentinel() {
    local rc=0
    recover_step_done env || return 0
    [ ! -f "$RECOVER_WORK_DIR/point/sentinel.json" ] || return 0
    info "  preparing the credential key check again (the earlier run did not keep it)..."
    rm -f "$RECOVER_WORK_ABS/env.sentinel"
    recover_run_plain env-bootstrap --from /work/point --out /work/env.sentinel --eol lf || rc=$?
    rm -f "$RECOVER_WORK_ABS/env.sentinel"
    [ "$rc" -eq 0 ] || recover_explain "Preparing the credential key check" "$rc"
}

# The Postgres major version of the point must be the one this release's compose file starts (docs/100 9.3).
recover_check_postgres_major() {
    local here point
    point="$(printf '%s' "${RECOVER_POSTGRES_VERSION:-}" | sed -n 's/^\([0-9][0-9]*\).*/\1/p')"
    here="$(grep -E '^\s*image:\s*pgvector/pgvector:' docker-compose.yml | head -n 1 | sed -n 's/.*-pg\([0-9][0-9]*\).*/\1/p')"
    if [ -n "$point" ] && [ -n "$here" ] && [ "$point" != "$here" ]; then
        fail "This recovery point was written by PostgreSQL ${point}; this release runs PostgreSQL ${here}. A different major version is not restored. Use the ${BRAND_NAME} release that ships PostgreSQL ${point}. Nothing was changed."
    fi
}

# ── step 8: the .env ─────────────────────────────────────────────────────────

# recover_valid_email <text>: something@something.something, no spaces.
recover_valid_email() {
    [[ "$1" =~ ^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$ ]]
}

# recover_check_answered_ports <api port> <frontend port>: the two ports this machine's answers choose, when they are
# not the defaults already checked in step 1 (the stack's own containers, on a resumed run, are not "in use").
recover_check_answered_ports() {
    local port ours who rc
    [ "${SKIP_PORTS:-0}" != "1" ] || return 0
    command -v port_listener >/dev/null 2>&1 || return 0
    ours=" $(host_ports_ours 2>/dev/null | tr '
' ' ') "
    for port in "$1" "$2"; do
        case "$port" in 80|443|8000|3000) continue ;; esac
        case "$ours" in *" ${port} "*) continue ;; esac
        rc=0
        who="$(port_listener "$port")" || rc=$?
        if [ "$rc" -eq 0 ]; then
            fail "Port ${port} is already used by ${who:-another program} on this computer. Choose another port, or stop that program, then run the recovery again (to continue anyway: --skip-port-check)."
        fi
    done
}

recover_machine_answers() {
    local domain api_port fe_port backup_path acme="" safe_path='^[A-Za-z0-9._/ -]+$'
    info "Step 8/13 -- Building the .env for this machine..."
    recover_ask domain "Domain (blank for localhost)" "localhost" EREZAGENT_RECOVER_DOMAIN
    recover_ask api_port "API port" "8000" EREZAGENT_RECOVER_API_PORT
    recover_ask fe_port "Frontend port" "3000" EREZAGENT_RECOVER_FRONTEND_PORT
    recover_ask backup_path "Local backup folder" "./backups" EREZAGENT_RECOVER_BACKUP_PATH
    [[ "$domain" =~ ^[A-Za-z0-9.-]+$ ]] || fail "The domain may only hold letters, digits, dots and hyphens."
    [[ "$api_port" =~ ^[0-9]+$ ]] && [[ "$fe_port" =~ ^[0-9]+$ ]] || fail "The ports must be numbers."
    [[ "$backup_path" =~ $safe_path ]] && [[ "$backup_path" != " "* ]] && [[ "$backup_path" != *" " ]] && [[ "/${backup_path}/" != *"/../"* ]] \
        || fail "The backup folder may only hold letters, digits, spaces and . _ - / characters, and may not contain '..'."
    if [ "$domain" != "localhost" ]; then
        # The HTTPS certificate is requested for this address; the recovery point's owner e-mail is the default.
        recover_ask acme "Certificate e-mail (the contact for the HTTPS certificate; blank to set it later)" "$RECOVER_OWNER_HINT" EREZAGENT_RECOVER_ACME_EMAIL
        acme="$(recover_trim "$acme")"
        if [ -n "$acme" ] && ! recover_valid_email "$acme"; then
            fail "'${acme}' is not an e-mail address. Give an address such as name@example.com for the HTTPS certificate."
        fi
    fi
    RECOVER_DOMAIN="$domain"
    recover_check_answered_ports "$api_port" "$fe_port"
    mkdir -p "$backup_path"
    local external=""
    [ -z "$RECOVER_FOLDER_ABS" ] || external="$RECOVER_FOLDER_ABS"
    {
        printf '{"domain":"%s","api_port":"%s","frontend_port":"%s","backup_host_path":"%s"'             "$domain" "$api_port" "$fe_port" "$(recover_json_escape "$backup_path")"
        [ -z "$external" ] || printf ',"recovery_external_path":"%s"' "$(recover_json_escape "$external")"
        [ -z "$acme" ] || printf ',"acme_email":"%s"' "$(recover_json_escape "$acme")"
        printf '}
'
    } > "$RECOVER_WORK_ABS/machine.json"
    chmod 600 "$RECOVER_WORK_ABS/machine.json" 2>/dev/null || true
}

recover_build_env() {
    local rc=0 example_arg=()
    if recover_step_done env && [ -f .env ]; then
        info "  the .env was already built (resuming)."
        # The License Agreement accepted for this run (lib/legal-acceptance.sh) replaces any earlier record.
        if command -v legal_acceptance_record >/dev/null 2>&1; then legal_acceptance_record .env || fail "The License Agreement acceptance could not be written to .env."; fi
        command -v compose_project_export_from_env >/dev/null 2>&1 && compose_project_export_from_env
        return 0
    fi
    recover_machine_answers
    if [ -f env.example ]; then
        cp env.example "$RECOVER_WORK_ABS/env.example"
        example_arg=(--env-example /work/env.example)
    fi
    rm -f "$RECOVER_WORK_ABS/env.new"
    recover_run_plain env-bootstrap --from /work/point --out /work/env.new --machine /work/machine.json \
        --version "$RECOVER_TARGET_VERSION" --eol lf ${example_arg[@]+"${example_arg[@]}"} || rc=$?
    [ "$rc" -eq 0 ] || recover_explain "Building the .env" "$rc"
    [ -s "$RECOVER_WORK_ABS/env.new" ] || fail "The .env was not produced."
    local line skipped=""
    for line in ${RECOVER_OUT[@]+"${RECOVER_OUT[@]}"}; do
        if [ "$(recover_json_field "$line" event)" = "env_written" ]; then
            info "  .env: $(recover_json_field "$line" from_bundle) key(s) from the secrets bundle, $(recover_json_field "$line" regenerated) generated here."
            skipped="$line"
        fi
    done
    case "$skipped" in *'"skipped": []'*|'') ;; *) warn "  Some bundle values could not be written to a .env (they hold line breaks); enter them again in the application." ;; esac
    # Created owner-only from the first byte: a rename would keep the mode (and owner) of the container's
    # output file, so the content is copied into a new file made under umask 077 and the output file removed.
    ( umask 077; cat "$RECOVER_WORK_ABS/env.new" > .env )
    rm -f "$RECOVER_WORK_ABS/env.new"
    harden_env_permissions .env
    if [ "${RECOVER_DOMAIN:-localhost}" != "localhost" ] && ! grep -Eq '^ACME_EMAIL=.' .env; then
        warn "No certificate e-mail is known for this domain: set ACME_EMAIL in .env before the first HTTPS start, or the certificate request will fail."
    fi
    # Recover mode: these two only ever ADD missing keys with a static default. repair_env_secrets is not
    # called here, and ensure-env-keys.sh refuses to replace CREDENTIAL_ENCRYPTION_KEY while this is set.
    export EREZAGENT_RECOVER_MODE=1
    ensure_env_keys .env "${_KNOWN_ENV_KEYS[@]}"
    fill_blank_env_keys .env "${_FILL_IF_BLANK_ENV_KEYS[@]}"
    # The Docker project name, recorded so that renaming or moving this folder later never starts on new, empty
    # volumes (lib/compose-project.sh). The one rule: a new installation is "erezagent" (chosen in step 1).
    if command -v compose_project_env_value >/dev/null 2>&1 && [ -z "$(compose_project_env_value .env)" ]; then
        set_env_value .env COMPOSE_PROJECT_NAME "${RECOVER_PROJECT:-$(compose_project_folder_name)}"
    fi
    command -v compose_project_export_from_env >/dev/null 2>&1 && compose_project_export_from_env
    # The License Agreement accepted for this recovery (lib/legal-acceptance.sh): the record from the recovery
    # point, if any, is replaced by this one.
    if command -v legal_acceptance_record >/dev/null 2>&1; then legal_acceptance_record .env || fail "The License Agreement acceptance could not be written to .env."; fi
    printf '%s' "$RECOVER_TARGET_VERSION" > VERSION
    recover_mark_done env
    success ".env written (new database, cache and dashboard passwords; every earlier session is signed out)."
}

# ── step 9: images ───────────────────────────────────────────────────────────

recover_pull_images() {
    local line image digest actual
    info "Step 9/13 -- Downloading the ${BRAND_NAME} ${RECOVER_TARGET_VERSION} images..."
    if ! docker compose pull; then
        fail "The ${RECOVER_TARGET_VERSION} images could not be downloaded. Check the internet connection and the free disk space, then run again with --resume. (If that release's images are no longer published, run with --use-installer-version to recover onto ${EREZAGENT_VERSION}; the database is upgraded after it is restored.)"
    fi
    verify_pulled_images "${RECOVER_TARGET_VERSION}" \
        || fail "The downloaded images could not be verified (see the lines above), so nothing was started. Do not bypass this check."
    for line in "${RECOVER_IMAGE_LINES[@]:-}"; do
        [ -n "$line" ] || continue
        image="$(recover_json_field "$line" image)"
        digest="$(recover_json_field "$line" digest)"
        [ -n "$digest" ] && [ "$digest" != "null" ] || continue
        [ "$RECOVER_TARGET_VERSION" = "$(recover_json_field "$line" tag)" ] || continue
        actual="$(docker image inspect --format '{{join .RepoDigests " "}}' "$image" 2>/dev/null || true)"
        case "$actual" in
            *"$digest"*) info "  digest verified: $(recover_json_field "$line" service)" ;;
            *) fail "The image ${image} on this machine does not match the digest recorded in the recovery point (${digest}). It may have been replaced; nothing was started." ;;
        esac
    done
    recover_mark_done images
}

# ── steps 10-11: database, key check, files ──────────────────────────────────

recover_wait_db() {
    local user i
    user="$(recover_env_value .env POSTGRES_USER erezagent)"
    for i in $(seq 1 40); do
        if docker compose exec -T db pg_isready -U "$user" >/dev/null 2>&1; then return 0; fi
        sleep 3
    done
    fail "The database did not become healthy. Check: docker compose logs db"
}

recover_restore_database() {
    local rc=0
    info "Step 10/13 -- Restoring the database (nothing else is running)..."
    if recover_step_done db; then
        info "  the database was already restored (resuming)."
        return 0
    fi
    if ! docker compose up -d db; then
        local clash
        clash="$(recover_name_conflicts "${RECOVER_PROJECT:-erezagent}" | tr '
' ',' | sed 's/,$//; s/,/, /g')"
        [ -z "$clash" ] || fail "$(recover_conflict_message "$clash")"
        fail "The database container could not be started. Check: docker compose logs db"
    fi
    recover_wait_db
    recover_run_compose restore-db --from /work/point || rc=$?
    [ "$rc" -eq 0 ] || recover_explain "Restoring the database" "$rc"
    recover_mark_done db
    success "Database restored and held: no e-mail, charge or publication leaves this installation until you release the hold."
}

recover_restore_files() {
    local rc=0 app_uid app_gid
    info "Step 11/13 -- Checking the credential key and restoring the files..."
    recover_run_compose verify-sentinel --from /work/point || rc=$?
    [ "$rc" -eq 0 ] || recover_explain "Checking the credential encryption key" "$rc"
    if recover_step_done files; then
        info "  the files were already restored (resuming)."
        return 0
    fi
    app_uid="$(docker compose run --rm --no-deps -T --entrypoint id api -u appuser 2>/dev/null | tr -d '\r\n' || true)"
    app_gid="$(docker compose run --rm --no-deps -T --entrypoint id api -g appuser 2>/dev/null | tr -d '\r\n' || true)"
    mkdir -p install-state-recovered
    local -a chown_args=()
    if [[ "$app_uid" =~ ^[0-9]+$ ]] && [[ "$app_gid" =~ ^[0-9]+$ ]]; then chown_args=(--chown "${app_uid}:${app_gid}"); fi
    rc=0
    recover_run_compose_with_install_state restore-files --from /work/point --install-state-dir /install-state-recovered ${chown_args[@]+"${chown_args[@]}"} || rc=$?
    [ "$rc" -eq 0 ] || recover_explain "Restoring the files" "$rc"
    if [ "$(uname -s 2>/dev/null)" = "Linux" ]; then
        docker compose run --rm --no-deps -T --user root -v "$(pwd)/install-state-recovered:/d" --entrypoint chown api -R "$(id -u):$(id -g)" /d >>"$RECOVER_LOG" 2>&1 || true
    fi
    recover_mark_done files
    success "Files restored. The host files of the lost machine are in ./install-state-recovered (review them; nothing was applied)."
}

# The data of deployed projects goes back into their Docker volumes through the sandbox executor, which is up
# by now (docs/100 section 22.6). A volume that could not be restored does not stop the recovery: the project
# stays stopped, a record to review is made, and the report says so. No project is started here.
recover_restore_project_volumes() {
    local rc=0 line restored=0 attention=""
    if recover_step_done volumes; then
        info "  the project data was already handled (resuming)."
        return 0
    fi
    local -a extra=()
    [ "$RECOVER_REPLACE_VOLUMES" != "1" ] || extra=(--existing replace)
    recover_run_compose restore-volumes --from /work/point ${extra[@]+"${extra[@]}"} || rc=$?
    if [ "$rc" -ne 0 ]; then
        RECOVER_VOLUMES_WARN="Project data was NOT confirmed as put back (${RECOVER_LAST_ERROR:-no message}). Do not start any deployed project until you have checked its data (Backup Center > Recovery > Recovery Report); then run this recovery again with --resume to repeat this step."
        RECOVER_VOLUMES_NOTE="NOT CONFIRMED -- ${RECOVER_LAST_ERROR:-the step failed}. Do not start any deployed project until you have checked its data; run the recovery again with --resume."
        warn "$RECOVER_VOLUMES_WARN"
        recover_pending_add "project data was not confirmed as put back (${RECOVER_LAST_ERROR:-no message})" "$(recover_resume_command)"
        return 0
    fi
    for line in ${RECOVER_OUT[@]+"${RECOVER_OUT[@]}"}; do
        if [ "$(recover_json_field "$line" event)" = "done" ]; then
            restored="$(recover_json_field "$line" restored)"
            attention="$(recover_json_field "$line" needs_attention)"
        fi
    done
    if [ "${restored:-0}" != "0" ] && [ "${restored:-0}" != "null" ]; then
        success "Project data restored into ${restored} Docker volume(s). The projects are not started: start each one yourself when you are ready."
    fi
    if [ "$attention" = "true" ]; then
        RECOVER_VOLUMES_WARN="Some project data was not put back, or was not in the recovery point (see the records to review in the application and the Recovery Report). Those projects stay stopped; do not start one before you have decided what to do with its data."
        RECOVER_VOLUMES_NOTE="some volumes were NOT put back or were not in the recovery point; see the records to review. Those projects stay stopped."
        warn "$RECOVER_VOLUMES_WARN"
    fi
    recover_mark_done volumes
}

recover_run_compose_with_install_state() {
    local -a args=(compose run --rm --no-deps -T --user root --entrypoint python)
    local item
    args+=(-v "${RECOVER_WORK_ABS}:/work" -v "$(pwd)/install-state-recovered:/install-state-recovered")
    while IFS= read -r item; do args+=("$item"); done < <(recover_pass_env)
    args+=(api /app/scripts/recover.py "$@")
    recover_exec docker "${args[@]}"
}

# ── steps 12-13: start, verify, report ───────────────────────────────────────

recover_start_stack() {
    local api_port i
    info "Step 12/13 -- Starting ${BRAND_NAME} (the hold keeps every external effect off)..."
    write_install_state_mirror "${INSTALLER_DIR:-}" "$RECOVER_TARGET_VERSION"
    if ! docker compose up -d; then
        report_api_start_problem
        fail "docker compose up failed. Check logs: docker compose logs. Run this again with --resume to continue."
    fi
    fix_data_volume_ownership docker-compose.yml
    api_port="$(configured_port .env API_PORT 8000)"
    info "Waiting for the API (up to 5 minutes)..."
    local deadline=$((SECONDS + 300))
    for i in $(seq 1 60); do
        # Every request has its own time limit, and the wait has a deadline: an API that accepts the connection
        # and never answers cannot hold the recovery.
        if curl -sf --connect-timeout 3 --max-time 8 "http://localhost:${api_port}/api/health" >/dev/null 2>&1; then
            success "API is healthy."
            break
        fi
        sleep 5
        if [ "$i" -eq 60 ] || [ "$SECONDS" -ge "$deadline" ]; then
            report_api_start_problem
            fail "The API did not become healthy in 5 minutes. Check: docker compose logs api. The data is restored; run this again with --resume."
        fi
    done
    if command -v wait_for_compose_services >/dev/null 2>&1; then
        # In a sub-shell: its own failure message must not end a recovery whose data is already back.
        ( wait_for_compose_services 300 ) || warn "Not every service is healthy yet; the Recovery tab in the application shows the state."
    fi
    recover_mark_done started
}

recover_verify_and_report() {
    local rc=0 line failed="" api_port key code review_items=0 rls="not checked"
    info "Step 13/13 -- Verifying the recovered installation..."
    recover_run_compose post-verify --from /work/point || rc=$?
    for line in ${RECOVER_OUT[@]+"${RECOVER_OUT[@]}"}; do
        [ "$(recover_json_field "$line" event)" = "check" ] && [ "$(recover_json_field "$line" state)" = "failed" ] \
            && failed="${failed} $(recover_json_field "$line" name)"
    done
    if [ "$rc" -ne 0 ]; then
        warn "Some checks failed:${failed}. The system stays on hold; open Backup Center > Recovery in the application."
        recover_pending_add "the final checks reported problems:${failed:- (see the log)}" "open Backup Center > Recovery in the application and look at each check; the system stays on hold until you release it"
    fi
    recover_restore_project_volumes
    if ! recover_step_done finalized; then
        local -a destination_arg=()
        if [ "$(recover_state_get dest_kind)" = "s3" ] && [ -z "${EREZAGENT_RECOVER_S3_SECRET_KEY:-}" ]; then
            if [ "$RECOVER_NON_INTERACTIVE" != "1" ]; then
                recover_ask EREZAGENT_RECOVER_S3_ACCESS_KEY "Access key ID (to record this recovery at the destination)" "" EREZAGENT_RECOVER_S3_ACCESS_KEY
                recover_ask_secret EREZAGENT_RECOVER_S3_SECRET_KEY "Secret access key" EREZAGENT_RECOVER_S3_SECRET_KEY
                export EREZAGENT_RECOVER_S3_ACCESS_KEY EREZAGENT_RECOVER_S3_SECRET_KEY
            fi
        fi
        [ -n "${EREZAGENT_RECOVER_S3_SECRET_KEY:-}" ] || [ "$(recover_state_get dest_kind)" = "folder" ] \
            && destination_arg=(--destination /work/destination.json)
        if [ ${#destination_arg[@]} -eq 0 ]; then
            warn "The destination was not told about this recovery, so a still-running old machine cannot be detected from there. Run this again with --resume and the bucket credentials to record it."
        fi
        rc=0
        recover_run_compose finalize --from /work/point ${destination_arg[@]+"${destination_arg[@]}"} || rc=$?
        if [ "$rc" -eq 0 ]; then
            if [ ${#destination_arg[@]} -gt 0 ]; then
                recover_mark_done finalized
            else
                # The records to review are made, but the destination was not told about this recovery (no epoch
                # was written): not finished. Finalizing again with the bucket credentials is safe and writes it.
                recover_pending_add "the destination was not told about this recovery, so a still-running old machine cannot be detected from there (no epoch was written)" "$(recover_resume_command), and give the bucket credentials when asked"
            fi
            for line in ${RECOVER_OUT[@]+"${RECOVER_OUT[@]}"}; do
                [ "$(recover_json_field "$line" event)" = "done" ] && review_items="$(recover_json_field "$line" review_items)"
            done
        else
            warn "The reconciler did not finish (${RECOVER_LAST_ERROR:-no message}). The system stays on hold; run this again with --resume."
            recover_pending_add "the records to review were not made (${RECOVER_LAST_ERROR:-no message})" "$(recover_resume_command)"
        fi
    fi
    api_port="$(configured_port .env API_PORT 8000)"
    key="$(recover_env_value .env EREZAGENT_API_KEY "")"
    # The key goes to curl on its standard input as a config line: a -H argument would show it to every user
    # of this machine in the process list.
    code="$(recover_curl_authorized "$key" "http://localhost:${api_port}/api/tenants/rls-status" 2>/dev/null || true)"
    case "$code" in
        2??) rls="answered (HTTP ${code})" ;;
        401|403) rls="needs a signed-in owner (HTTP ${code}); the database check above already covers it" ;;
        *) rls="not reachable (HTTP ${code:-none})" ;;
    esac
    recover_write_summary "$failed" "${review_items:-0}" "$rls"
}

# Print the HTTP status of a GET that needs the API key, without the key ever being a command-line argument:
# curl reads its configuration from standard input (printf is a shell builtin, so no process is started with the
# key either). A key that cannot be written safely into a curl config line is not sent.
recover_curl_authorized() {
    local key="$1" url="$2" nl=$'\n' cr=$'\r'
    case "$key" in
        *"$nl"*|*"$cr"*) return 1 ;;
    esac
    key="${key//\\/\\\\}"
    key="${key//\"/\\\"}"
    printf 'header = "Authorization: Bearer %s"\n' "$key" |
        curl -s --connect-timeout 3 --max-time 15 -o /dev/null -w '%{http_code}' --config - "$url"
}

recover_pending_add() {
    RECOVER_PENDING_WHAT+=("$1")
    RECOVER_PENDING_FIX+=("$2")
}

recover_write_summary() {
    local failed="$1" review_items="$2" rls="$3" now elapsed i
    now="$(date -u +%s)"
    elapsed=$((now - RECOVER_STARTED_AT))
    {
        echo "${BRAND_NAME} recovery summary"
        echo "=========================="
        echo "Recovery point:      ${RECOVER_POINT_ID}"
        echo "Made:                ${RECOVER_POINT_CREATED}"
        echo "Release restored:    v${RECOVER_TARGET_VERSION}  (installer v${EREZAGENT_VERSION})"
        echo "Measured time:       $((elapsed / 60)) minute(s)"
        echo "Failed checks:       ${failed:-none}"
        echo "Records to review:   ${review_items}"
        echo "Project data:        ${RECOVER_VOLUMES_NOTE}"
        echo "Row-level security:  ${rls}"
        if [ "${#RECOVER_PENDING_WHAT[@]}" -gt 0 ]; then
            echo ""
            echo "Steps still to do (the data is back, these did not finish):"
            for i in "${!RECOVER_PENDING_WHAT[@]}"; do
                echo "  - ${RECOVER_PENDING_WHAT[$i]}"
                echo "      to finish it: ${RECOVER_PENDING_FIX[$i]}"
            done
        fi
        echo ""
        echo "The system is on hold: nothing is sent, charged or published until you release the hold."
        echo "Machine-bound items to redo (they are never restored silently):"
        echo "  - re-enrol this installation with the provider (the provider link is paused)"
        echo "  - the Cloudflare tunnel, the domain and DNS, the certificates (they are issued again)"
        echo "  - connector sign-ins and registered webhooks that follow the public address"
        echo "  - the license or trial state is read from the restored files"
        echo "Switch the old machine off if it is still running."
        echo ""
        echo "Next: open the application, sign in with your own (restored) account, open Backup Center >"
        echo "Recovery, work through the records to review, then release the hold."
        echo "The full Recovery Report is stored in the application: Backup Center > Recovery > Recovery Report."
    } > recovery-summary.txt
    chmod 600 recovery-summary.txt 2>/dev/null || true
}

# ── the whole thing ──────────────────────────────────────────────────────────

# recover_keep_results: before the decrypted point is removed, the two small results that are not secrets and that a
# resumed run needs are put aside in ./.recover-work/kept: the key-check record (hashes only, written once, when the
# .env is built) and the result of the project-data step.
recover_keep_results() {
    local file
    [ -d "$RECOVER_WORK_DIR/point" ] || return 0
    mkdir -p "$RECOVER_WORK_DIR/kept" 2>/dev/null || return 0
    chmod 700 "$RECOVER_WORK_DIR/kept" 2>/dev/null || true
    for file in sentinel.json project-volumes-result.json; do
        if [ -f "$RECOVER_WORK_DIR/point/$file" ]; then
            cp -p "$RECOVER_WORK_DIR/point/$file" "$RECOVER_WORK_DIR/kept/$file" 2>/dev/null || true
            chmod 600 "$RECOVER_WORK_DIR/kept/$file" 2>/dev/null || true
        fi
    done
}

# recover_drop_decrypted: removes the decrypted recovery point, the files built from it, and the mark that says it was
# downloaded, so a resumed run downloads it again and asks for the key again.
recover_drop_decrypted() {
    recover_keep_results
    rm -rf "${RECOVER_WORK_DIR:?}/point" "${RECOVER_WORK_DIR:?}/env.new" "${RECOVER_WORK_DIR:?}/env.sentinel" "${RECOVER_WORK_DIR:?}/machine.json" 2>/dev/null || true
    if [ -f "$RECOVER_WORK_DIR/state" ]; then
        grep -v '^done_downloaded=' "$RECOVER_WORK_DIR/state" > "$RECOVER_WORK_DIR/state.tmp" 2>/dev/null || true
        mv -f "$RECOVER_WORK_DIR/state.tmp" "$RECOVER_WORK_DIR/state" 2>/dev/null || true
    fi
}

# recover_on_exit: a recovery that stops (a failed step, a wrong key, Ctrl-C) must not leave the decrypted recovery
# point and the secrets bundle lying in ./.recover-work. They are removed unless --keep-work was given, and the
# step that downloaded them is marked undone, so --resume downloads the point again and asks for the key again.
recover_on_exit() {
    local rc=$?
    trap - EXIT
    if [ "$rc" -ne 0 ] && [ -d "$RECOVER_WORK_DIR" ]; then
        if [ "$RECOVER_KEEP_WORK" = "1" ]; then
            if [ "$RECOVER_PARTIAL" = "1" ]; then
                info "./${RECOVER_WORK_DIR} was kept (--keep-work) and holds the decrypted data of the recovery point. To finish the steps above: $(recover_resume_command). Remove it when you are done: rm -rf ./${RECOVER_WORK_DIR}"
            else
                warn "The recovery stopped. ./${RECOVER_WORK_DIR} was kept (--keep-work) and holds the decrypted data of the recovery point. Remove it when you are done: rm -rf ./${RECOVER_WORK_DIR}"
            fi
        else
            recover_drop_decrypted
            if [ "$RECOVER_PARTIAL" = "1" ]; then
                info "The decrypted copy of the recovery point was removed from ./${RECOVER_WORK_DIR}. To finish the steps above: $(recover_resume_command) (the point is downloaded again and the recovery key is asked for again). When everything is done: rm -rf ./${RECOVER_WORK_DIR}"
            else
                warn "The recovery stopped. The decrypted copy of the recovery point was removed from ./${RECOVER_WORK_DIR}. Run it again with --resume to continue (the point is downloaded again and the recovery key is asked for again). To remove everything it kept: rm -rf ./${RECOVER_WORK_DIR}"
            fi
        fi
    fi
    exit "$rc"
}

recover_cleanup_work() {
    if [ "$RECOVER_KEEP_WORK" = "1" ]; then
        info "The work folder ./${RECOVER_WORK_DIR} was kept (--keep-work). It holds the decrypted data of the recovery point: delete it when you no longer need it."
        return 0
    fi
    rm -rf "$RECOVER_WORK_DIR"
}

recover_main() {
    trap recover_on_exit EXIT
    RECOVER_STARTED_AT="$(date -u +%s)"
    RECOVER_POINT_LINES=()
    RECOVER_IMAGE_LINES=()
    RECOVER_TARGET_VERSION=""
    if [ -d "$RECOVER_WORK_DIR" ] && [ -f "$RECOVER_WORK_DIR/state" ] && [ "$RECOVER_RESUME" != "1" ]; then
        if [ "$RECOVER_NON_INTERACTIVE" = "1" ]; then
            fail "An earlier recovery was interrupted in this folder. Run again with --resume to continue it, or delete ./${RECOVER_WORK_DIR} to start over."
        fi
        read -rp "  An earlier recovery was interrupted in this folder. Continue it? [Y/n]: " answer || answer=""
        case "$answer" in n|N|no|NO) rm -rf "$RECOVER_WORK_DIR" ;; *) RECOVER_RESUME=1 ;; esac
    fi
    recover_prerequisites
    recover_destination
    recover_list_points
    if [ "$RECOVER_RESUME" = "1" ] && [ -n "$(recover_state_get point_id)" ] && [ -z "$RECOVER_POINT_WANTED" ]; then
        RECOVER_POINT_WANTED="$(recover_state_get point_id)"
        info "Resuming with recovery point ${RECOVER_POINT_WANTED}."
    fi
    recover_choose_point
    recover_reconcile_point_change
    if recover_step_done downloaded && recover_step_done env; then
        info "The point is already downloaded and the .env built; skipping the key check."
        RECOVER_TARGET_VERSION="$(recover_state_get target_version)"
        recover_compatibility
        RECOVER_IMAGE_LINES=()
        local desc_line
        recover_run_plain describe --from /work/point || true
        for desc_line in ${RECOVER_OUT[@]+"${RECOVER_OUT[@]}"}; do
            [ "$(recover_json_field "$desc_line" event)" = "image" ] && RECOVER_IMAGE_LINES+=("$desc_line")
        done
        [ -n "$RECOVER_TARGET_VERSION" ] || RECOVER_TARGET_VERSION="$EREZAGENT_VERSION"
    else
        recover_compatibility
        recover_check_key
        recover_download
    fi
    recover_build_env
    recover_pull_images
    recover_restore_database
    recover_restore_files
    recover_start_stack
    recover_verify_and_report
    local fe_port i
    fe_port="$(configured_port .env FRONTEND_PORT 3000)"
    if [ "${#RECOVER_PENDING_WHAT[@]}" -gt 0 ]; then
        RECOVER_PARTIAL=1
        echo ""
        echo -e "${YELLOW:-}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC:-}"
        echo -e "${YELLOW:-}  ${BRAND_NAME} is recovered from point ${RECOVER_POINT_ID}, with steps still to do${NC:-}"
        echo -e "${YELLOW:-}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC:-}"
        echo -e "  Open:       ${CYAN:-}http://localhost:${fe_port}${NC:-}  and sign in with your own, restored account"
        echo "  On hold:    nothing is sent, charged or published until you release the hold"
        echo "  Still to do:"
        for i in "${!RECOVER_PENDING_WHAT[@]}"; do
            echo "    - ${RECOVER_PENDING_WHAT[$i]}"
            echo "        to finish it: ${RECOVER_PENDING_FIX[$i]}"
        done
        [ -z "$RECOVER_VOLUMES_WARN" ] || warn "$RECOVER_VOLUMES_WARN"
        echo "  Summary:    ./recovery-summary.txt   (the full Recovery Report is in the application)"
        echo ""
        exit 2
    fi
    recover_cleanup_work
    echo ""
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}  ${BRAND_NAME} recovered from point ${RECOVER_POINT_ID}${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "  Open:       ${CYAN}http://localhost:${fe_port}${NC}  and sign in with your own, restored account"
    echo "  On hold:    nothing is sent, charged or published until you release the hold"
    [ -z "$RECOVER_VOLUMES_WARN" ] || warn "$RECOVER_VOLUMES_WARN"
    echo "  Summary:    ./recovery-summary.txt   (the full Recovery Report is in the application)"
    if recover_version_gt "$EREZAGENT_VERSION" "$RECOVER_TARGET_VERSION"; then
        echo "  Newer release available: bash installer/upgrade.sh ${EREZAGENT_VERSION}  (it takes its own safety recovery point first)"
    fi
    echo ""
}
