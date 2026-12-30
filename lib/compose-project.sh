#!/usr/bin/env bash
##############################################################################
# compose-project.sh -- keep the Docker Compose project name of an installation
# fixed, so that renaming or moving the install folder never starts the stack on
# new, empty volumes.
#
# docker-compose.yml has no top-level `name:`. Without COMPOSE_PROJECT_NAME,
# Docker Compose names the project after the install folder (lowercase, only
# a-z 0-9 _ -), and every volume is called <project>_<volume>: a folder renamed
# from "erezagent" to "erezagent-prod" would start with an empty database while
# the real data stays in erezagent_pgdata.
#
# The rule:
#   - a NEW installation (no ErezAgent container and no ErezAgent data volumes on
#     this Docker host, whatever the folder is called and even with an .env left by
#     an unfinished attempt) gets COMPOSE_PROJECT_NAME=erezagent; a name set in the
#     shell is kept;
#   - an EXISTING installation keeps the name it uses today. The name is written
#     into .env only when the key is absent or blank, and it is always the name
#     the installation already runs under: the project label of its containers or
#     the prefix of its data volumes. The effective name is never changed silently;
#   - when the folder name and the data disagree (the folder was renamed or moved),
#     nothing is written: the person is told plainly and asked (interactive), or
#     the script stops with the exact line to add (unattended).
#
# The chosen name is exported as COMPOSE_PROJECT_NAME for every `docker compose`
# call the scripts make afterwards (the same effect as `docker compose -p <name>`
# on each call, including the calls inside the shared helpers and sub-shells).
#
# A blank COMPOSE_PROJECT_NAME line is ignored by Docker Compose (it falls back to
# the folder name), which is why known-env-keys.sh lists the key with a blank
# default: an upgrade path that reconciles keys before this file runs never
# invents a name.
#
# bash 3.2 compatible (macOS). Requires: the sourcing script defines info() and
# warn(). Every function returns 0 or 1 only.
##############################################################################
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/brand.sh"
# shellcheck source=brand.sh
if [ -z "${BRAND_LOADED:-}" ] && [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib

# The value the calling shell had before any script exported one (Docker Compose
# reads the environment variable before .env, so it was the effective name).
COMPOSE_PROJECT_SHELL_VALUE="${COMPOSE_PROJECT_SHELL_VALUE-${COMPOSE_PROJECT_NAME:-}}"
COMPOSE_PROJECT_DEFAULT_NAME="erezagent"
COMPOSE_PROJECT_CHOSEN=""
COMPOSE_PROJECT_PROBLEM=""
COMPOSE_PROJECT_CANDIDATE=""
COMPOSE_PROJECT_FRESH=0

# compose_project_normalize <text>: Docker Compose's own rule for a derived name
# (lowercase; only a-z, 0-9, _ and -; no leading _ or -).
compose_project_normalize() {
    printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | LC_ALL=C tr -cd 'a-z0-9_-' | sed 's/^[-_]*//'
    return 0
}

# compose_project_folder_name [dir]: the name Docker Compose derives from the
# install folder (the folder that holds docker-compose.yml, by default the
# current one; the logical path, as Compose uses it).
compose_project_folder_name() {
    local dir="${1:-$PWD}"
    compose_project_normalize "$(basename "$dir")"
    return 0
}

# compose_project_env_value [env-file]: the non-blank COMPOSE_PROJECT_NAME of the
# .env (the last line wins, as for Docker Compose), or nothing.
compose_project_env_value() {
    local file="${1:-.env}" value=""
    [ -f "$file" ] || return 0
    value="$(grep -E '^COMPOSE_PROJECT_NAME=' "$file" 2>/dev/null | tail -n 1 | cut -d= -f2- | tr -d '\r"' | tr -d "'" | tr -d '[:space:]' || true)"
    printf '%s' "$value"
    return 0
}

# compose_project_container_label: the project an existing ErezAgent container
# was created by (its com.docker.compose.project label), or nothing.
compose_project_container_label() {
    local name label=""
    for name in erezagent_db erezagent_api erezagent_worker; do
        label="$(docker ps -a --filter "name=^${name}\$" --format '{{.Label "com.docker.compose.project"}}' 2>/dev/null | sed -n '1p' | tr -d '\r[:space:]')" || label=""
        if [ -n "$label" ]; then
            printf '%s' "$label"
            return 0
        fi
    done
    return 0
}

# compose_project_data_projects: one project name per line for every set of
# ErezAgent data volumes on this Docker host (<p>_pgdata together with
# <p>_licensedata or <p>_vaultdata, so another application's "pgdata" volume is
# not mistaken for ours).
compose_project_data_projects() {
    local volumes p
    volumes="$(docker volume ls -q 2>/dev/null | tr -d '\r')" || volumes=""
    [ -n "$volumes" ] || return 0
    printf '%s\n' "$volumes" | sed -n 's/_pgdata$//p' | while IFS= read -r p; do
        [ -n "$p" ] || continue
        if printf '%s\n' "$volumes" | grep -qxF "${p}_licensedata" \
            || printf '%s\n' "$volumes" | grep -qxF "${p}_vaultdata"; then
            printf '%s\n' "$p"
        fi
    done
    return 0
}

# compose_project_has_data <project>: true when the ErezAgent database volume of
# that project exists (the installation holds data).
compose_project_has_data() {
    [ -n "${1:-}" ] || return 1
    # grep reads every line (no -q): with pipefail, a grep -q that stops at the first match can leave
    # the writer with SIGPIPE, and the pipeline then fails although the volume exists.
    docker volume ls -q 2>/dev/null | tr -d '\r' | grep -xF -- "${1}_pgdata" >/dev/null
}

# compose_project_is_fresh [project]: true only when Docker answered and no database volume of this installation is
# there (a first installation): the project's own <project>_pgdata, or when the project is not known yet, any
# *_pgdata volume. A volume that exists, or any doubt (Docker not answering), is false. Test mode is only ever switched
# on by an installer for a first installation: an installation that holds data may have its AI keys in the application.
compose_project_is_fresh() {
    local project="${1:-}" listing
    listing="$(docker volume ls -q 2>/dev/null)" || return 1
    listing="$(printf '%s\n' "$listing" | tr -d '\r')"
    if [ -n "$project" ]; then
        if printf '%s\n' "$listing" | grep -xF -- "${project}_pgdata" >/dev/null; then return 1; fi
    else
        if printf '%s\n' "$listing" | grep '_pgdata$' >/dev/null; then return 1; fi
    fi
    return 0
}

# compose_project_resolve <mode>
#   mode: new      a .env is about to be written for the first time
#         existing an install, upgrade, rollback or start over an existing .env
# Sets COMPOSE_PROJECT_CHOSEN and returns 0, or sets COMPOSE_PROJECT_PROBLEM (and
# COMPOSE_PROJECT_CANDIDATE, the project that holds the data) and returns 1 when
# the folder and the data disagree and a person has to decide.
compose_project_resolve() {
    local mode="${1:-existing}" from_env derived label datasets count first
    COMPOSE_PROJECT_CHOSEN=""
    COMPOSE_PROJECT_PROBLEM=""
    COMPOSE_PROJECT_CANDIDATE=""
    COMPOSE_PROJECT_FRESH=0
    from_env="$(compose_project_env_value .env)"
    if [ "$mode" != "new" ] && [ -n "$from_env" ]; then
        COMPOSE_PROJECT_CHOSEN="$from_env"
        return 0
    fi
    derived="${COMPOSE_PROJECT_SHELL_VALUE:-}"
    [ -n "$derived" ] || derived="$(compose_project_folder_name)"
    [ -n "$derived" ] || derived="$COMPOSE_PROJECT_DEFAULT_NAME"
    label="$(compose_project_container_label)"
    datasets="$(compose_project_data_projects)"
    count="$(printf '%s\n' "$datasets" | grep -c . || true)"
    first="$(printf '%s\n' "$datasets" | sed -n '1p')"

    # The name in use already owns the data: keep it.
    if printf '%s\n' "$datasets" | grep -qxF "$derived"; then
        COMPOSE_PROJECT_CHOSEN="$derived"
        return 0
    fi
    # No ErezAgent data and no ErezAgent container anywhere on this Docker host: a new installation. Nothing has to
    # stay attached, so the folder name (a release zip unpacks into ErezAgent-Deploy-main) does not matter; a name
    # set in the shell is kept.
    if [ -z "$label" ] && [ "${count:-0}" -eq 0 ]; then
        COMPOSE_PROJECT_FRESH=1
        if [ -n "${COMPOSE_PROJECT_SHELL_VALUE:-}" ]; then
            COMPOSE_PROJECT_CHOSEN="$derived"
        else
            COMPOSE_PROJECT_CHOSEN="$COMPOSE_PROJECT_DEFAULT_NAME"
        fi
        return 0
    fi
    # The containers were created under the same name, but the data volumes have another name pattern or none yet.
    if [ -n "$label" ] && [ "$label" = "$derived" ]; then
        COMPOSE_PROJECT_CHOSEN="$derived"
        return 0
    fi
    # The data (or the containers) belong to another project name than this folder gives.
    if [ -n "$label" ]; then
        COMPOSE_PROJECT_CANDIDATE="$label"
    elif [ "${count:-0}" -eq 1 ]; then
        COMPOSE_PROJECT_CANDIDATE="$first"
    fi
    if [ -n "$COMPOSE_PROJECT_CANDIDATE" ]; then
        COMPOSE_PROJECT_PROBLEM="${BRAND_NAME} data on this computer belongs to the Docker project '${COMPOSE_PROJECT_CANDIDATE}', but this folder's name would make Docker use '${derived}', which has no ${BRAND_NAME} data. This happens when the install folder was renamed or moved. If '${derived}' were used, ${BRAND_NAME} would start empty (your data stays where it is, untouched)."
    else
        COMPOSE_PROJECT_PROBLEM="This computer holds ${BRAND_NAME} data under more than one Docker project name ($(printf '%s\n' "$datasets" | tr '\n' ' ' | sed 's/ *$//')), and none of them matches this folder ('${derived}'). Which one belongs to this installation cannot be decided automatically."
    fi
    return 1
}

# compose_project_find_foreign <project>
#   Another ErezAgent installation on this Docker engine. The containers have fixed
#   names (erezagent_*), so one engine holds one installation: an erezagent_* container
#   whose Docker project is not <project> is a conflict (a stopped one too), and so are
#   data volumes of another project when <project> has no data and no container of its
#   own. An installation run again over its own project finds nothing. A Docker that
#   cannot be asked finds nothing. Returns 1 when something was found (the details are
#   in COMPOSE_PROJECT_FOREIGN_*), 0 otherwise.
COMPOSE_PROJECT_FOREIGN_CONTAINERS=""
COMPOSE_PROJECT_FOREIGN_PROJECTS=""
COMPOSE_PROJECT_FOREIGN_FOLDER=""
COMPOSE_PROJECT_FOREIGN_VOLUMES=""
compose_project_find_foreign() {
    local project="${1:-}" listing name rest label folder own_container=0 held other
    COMPOSE_PROJECT_FOREIGN_CONTAINERS=""
    COMPOSE_PROJECT_FOREIGN_PROJECTS=""
    COMPOSE_PROJECT_FOREIGN_FOLDER=""
    COMPOSE_PROJECT_FOREIGN_VOLUMES=""
    [ -n "$project" ] || return 0
    listing="$(docker ps -a --filter 'name=^erezagent_' --format '{{.Names}}|{{.Label "com.docker.compose.project"}}|{{.Label "com.docker.compose.project.working_dir"}}' 2>/dev/null | tr -d '\r')" || listing=""
    while IFS= read -r name; do
        [ -n "$name" ] || continue
        rest="${name#*|}"
        name="${name%%|*}"
        label="${rest%%|*}"
        folder=""
        case "$rest" in *"|"*) folder="${rest#*|}" ;; esac
        if [ "$label" = "$project" ]; then
            own_container=1
            continue
        fi
        COMPOSE_PROJECT_FOREIGN_CONTAINERS="${COMPOSE_PROJECT_FOREIGN_CONTAINERS:+${COMPOSE_PROJECT_FOREIGN_CONTAINERS}, }${name}"
        if [ -n "$label" ]; then
            case ", ${COMPOSE_PROJECT_FOREIGN_PROJECTS}, " in
                *", '${label}', "*) ;;
                *) COMPOSE_PROJECT_FOREIGN_PROJECTS="${COMPOSE_PROJECT_FOREIGN_PROJECTS:+${COMPOSE_PROJECT_FOREIGN_PROJECTS}, }'${label}'" ;;
            esac
        fi
        [ -z "$COMPOSE_PROJECT_FOREIGN_FOLDER" ] && [ -n "$folder" ] && COMPOSE_PROJECT_FOREIGN_FOLDER="$folder"
    done <<< "$listing"
    if [ "$own_container" -eq 0 ] && ! compose_project_has_data "$project"; then
        held="$(compose_project_data_projects)"
        while IFS= read -r other; do
            [ -n "$other" ] && [ "$other" != "$project" ] || continue
            case ", ${COMPOSE_PROJECT_FOREIGN_PROJECTS}, " in *", '${other}', "*) continue ;; esac
            COMPOSE_PROJECT_FOREIGN_VOLUMES="${COMPOSE_PROJECT_FOREIGN_VOLUMES:+${COMPOSE_PROJECT_FOREIGN_VOLUMES}, }'${other}'"
        done <<< "$held"
    fi
    [ -z "$COMPOSE_PROJECT_FOREIGN_CONTAINERS" ] && [ -z "$COMPOSE_PROJECT_FOREIGN_VOLUMES" ] && return 0
    return 1
}

# compose_project_refuse_foreign <project>
#   Stops before anything is changed when another ErezAgent installation is on this
#   Docker engine: prints what was found, why one engine cannot hold two, and the
#   choices. Returns 1 when the script must stop, 0 otherwise.
compose_project_refuse_foreign() {
    local project="${1:-}" found="" where="" at_choice=""
    if compose_project_find_foreign "$project"; then
        return 0
    fi
    if [ -n "$COMPOSE_PROJECT_FOREIGN_CONTAINERS" ]; then
        found="the containers ${COMPOSE_PROJECT_FOREIGN_CONTAINERS}"
        [ -z "$COMPOSE_PROJECT_FOREIGN_PROJECTS" ] || found="${found} (Docker project ${COMPOSE_PROJECT_FOREIGN_PROJECTS})"
    fi
    if [ -n "$COMPOSE_PROJECT_FOREIGN_VOLUMES" ]; then
        found="${found:+${found} and }the ${BRAND_NAME} data of the Docker project ${COMPOSE_PROJECT_FOREIGN_VOLUMES}"
    fi
    if [ -n "$COMPOSE_PROJECT_FOREIGN_FOLDER" ]; then
        where=" in the folder ${COMPOSE_PROJECT_FOREIGN_FOLDER}"
        at_choice=" (${COMPOSE_PROJECT_FOREIGN_FOLDER})"
    fi
    warn "Another ${BRAND_NAME} installation is already on this Docker engine: ${found}${where}."
    warn "One Docker engine holds one ${BRAND_NAME} installation, because its containers have fixed names, so this installation (Docker project '${project}') cannot be started next to it. Nothing was changed."
    warn "Choose one: (1) run the installer from the folder of the existing installation${at_choice}; (2) remove the existing installation first: in its folder run 'docker compose down' and, only if you no longer need its data, remove its volumes ('docker volume ls' lists them); or (3) install on another computer or another Docker engine."
    return 1
}

# compose_project_record <name>: writes COMPOSE_PROJECT_NAME=<name> into .env when
# the key is absent or blank (never replaces a value) and exports it.
compose_project_record() {
    local name="$1" folder
    [ -n "$name" ] || return 1
    if [ -f .env ] && [ -z "$(compose_project_env_value .env)" ]; then
        # set_env_value rewrites a blank line or appends the key.
        set_env_value .env COMPOSE_PROJECT_NAME "$name" || return 1
        if [ "${COMPOSE_PROJECT_FRESH:-0}" = "1" ]; then
            info "New installation: the Docker project name is ${name} (recorded in .env as COMPOSE_PROJECT_NAME=${name})."
        else
            info "Docker project name recorded in .env: COMPOSE_PROJECT_NAME=${name} (the name this installation already uses; it keeps your data attached if this folder is ever renamed or moved)."
        fi
    fi
    folder="$(compose_project_folder_name)"
    if [ "${COMPOSE_PROJECT_FRESH:-0}" != "1" ] && [ -n "$folder" ] && [ "$folder" != "$name" ]; then
        info "This folder's name would give the Docker project name '${folder}'; this installation keeps using '${name}'."
    fi
    export COMPOSE_PROJECT_NAME="$name"
    return 0
}

# compose_project_pin <mode> <interactive 0|1>
#   The one call the scripts make (mode as for compose_project_resolve; "new" is
#   used by install.sh just before it writes a new .env, then the name goes into
#   the template). Returns 1 (with COMPOSE_PROJECT_PROBLEM printed) when a person
#   has to decide and the script must stop before changing anything.
compose_project_pin() {
    local mode="${1:-existing}" interactive="${2:-0}" answer="" from_env
    from_env="$(compose_project_env_value .env)"
    if [ "$mode" != "new" ] && [ -n "$from_env" ]; then
        if [ -n "${COMPOSE_PROJECT_SHELL_VALUE:-}" ] && [ "$COMPOSE_PROJECT_SHELL_VALUE" != "$from_env" ]; then
            warn "This shell sets COMPOSE_PROJECT_NAME=${COMPOSE_PROJECT_SHELL_VALUE}, but this installation's .env names '${from_env}'. The scripts use '${from_env}'."
        fi
        COMPOSE_PROJECT_CHOSEN="$from_env"
        export COMPOSE_PROJECT_NAME="$from_env"
        return 0
    fi
    if compose_project_resolve "$mode"; then
        if [ "$mode" = "new" ]; then
            export COMPOSE_PROJECT_NAME="$COMPOSE_PROJECT_CHOSEN"
            return 0
        fi
        compose_project_record "$COMPOSE_PROJECT_CHOSEN"
        return $?
    fi
    warn "$COMPOSE_PROJECT_PROBLEM"
    if [ "$interactive" = "1" ] && [ -n "$COMPOSE_PROJECT_CANDIDATE" ]; then
        read -rp "  Use the existing data (records COMPOSE_PROJECT_NAME=${COMPOSE_PROJECT_CANDIDATE} in .env)? [y/N]: " answer || answer=""
        case "$answer" in
            y|Y|yes|YES)
                COMPOSE_PROJECT_CHOSEN="$COMPOSE_PROJECT_CANDIDATE"
                if [ "$mode" = "new" ]; then
                    export COMPOSE_PROJECT_NAME="$COMPOSE_PROJECT_CHOSEN"
                    return 0
                fi
                compose_project_record "$COMPOSE_PROJECT_CHOSEN"
                return $?
                ;;
        esac
    fi
    if [ -n "$COMPOSE_PROJECT_CANDIDATE" ]; then
        warn "Nothing was changed. To keep using your existing data, add this line to .env and run the same command again:  COMPOSE_PROJECT_NAME=${COMPOSE_PROJECT_CANDIDATE}"
        warn "To use this folder as a separate installation instead, first remove the existing one from this Docker engine (one engine holds one ${BRAND_NAME} installation, because its containers have fixed names), then add:  COMPOSE_PROJECT_NAME=$(compose_project_folder_name)"
    else
        warn "Nothing was changed. Add the line COMPOSE_PROJECT_NAME=<name> for this installation's data to .env, then run the same command again."
    fi
    return 1
}

# compose_project_export_from_env: exports a recorded name without any Docker
# call (used where .env was just written for a brand-new folder, and on resume).
compose_project_export_from_env() {
    local value
    value="$(compose_project_env_value .env)"
    [ -n "$value" ] || return 0
    export COMPOSE_PROJECT_NAME="$value"
    return 0
}
