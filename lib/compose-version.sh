#!/usr/bin/env bash
##############################################################################
# compose-version.sh -- is the Docker Compose plugin new enough?
#
# docker-compose.yml uses `depends_on: <service>: restart: true`, a key that
# Docker Compose 2.17.0 introduced. An older Compose rejects the file
# (`docker compose config` fails validation), which would stop an install or an
# upgrade half way. The check runs BEFORE anything is changed (install and
# upgrade) and stops with a clear message.
#
# The version is read from `docker compose version --short`. Forms such as
# 2.29.1, v2.29.1, 2.17.0-desktop.1 and 5.0.0 are accepted and compared
# numerically as major.minor.patch (2.9 is older than 2.17). A version that
# cannot be read (no output, an unknown format) warns and continues: a parsing
# problem never blocks an install. There is no bypass flag: --force only
# overrides the free-disk check.
#
# PowerShell counterpart: compose-version.ps1 (the two behave the same). The
# web installer and setup.py use web_installer/backend/compose_version.py.
#
# Every function returns 0 or 1 only; results are left in global variables, so
# the callers' `set -e` / ERR trap is never tripped by a probe that finds nothing.
#
# Requires: the sourcing script has already defined warn().
##############################################################################

COMPOSE_MIN_VERSION="2.17.0"
COMPOSE_VERSION_FOUND=""
COMPOSE_VERSION_FAIL_MESSAGE=""

# compose_version_raw -- the first line `docker compose version --short`
# prints, or nothing. Tests replace this function.
compose_version_raw() {
    local output
    output="$(docker compose version --short 2>/dev/null)" || output=""
    printf '%s\n' "$output" | sed -n '1p'
    return 0
}

# compose_version_triplet <text>
# Prints "<major> <minor> <patch>" (patch 0 when the text has none), or
# nothing when the text does not start with a version.
compose_version_triplet() {
    local text="$1"
    if [[ "$text" =~ ^[[:space:]]*[vV]?([0-9]{1,9})\.([0-9]{1,9})(\.([0-9]{1,9}))? ]]; then
        echo "$((10#${BASH_REMATCH[1]})) $((10#${BASH_REMATCH[2]})) $((10#${BASH_REMATCH[4]:-0}))"
    fi
    return 0
}

# compose_version_preflight
# Returns 0 when Compose is at least COMPOSE_MIN_VERSION or its version cannot
# be read (a warning is printed in that case). Returns 1 with
# COMPOSE_VERSION_FAIL_MESSAGE set when it is older; the caller prints the
# message and stops BEFORE changing anything.
compose_version_preflight() {
    local raw triplet major minor patch min_major min_minor min_patch
    COMPOSE_VERSION_FOUND=""
    COMPOSE_VERSION_FAIL_MESSAGE=""
    raw="$(compose_version_raw)" || raw=""
    raw="$(printf '%s' "$raw" | tr -d '\r')"
    triplet="$(compose_version_triplet "$raw")"
    if [ -z "$triplet" ]; then
        warn "Could not read the Docker Compose version${raw:+ (got '${raw}')}; continuing. Docker Compose ${COMPOSE_MIN_VERSION} or newer is required."
        return 0
    fi
    read -r major minor patch <<< "$triplet"
    COMPOSE_VERSION_FOUND="${major}.${minor}.${patch}"
    IFS=. read -r min_major min_minor min_patch <<< "$COMPOSE_MIN_VERSION"
    if [ "$major" -gt "$min_major" ] \
        || { [ "$major" -eq "$min_major" ] && [ "$minor" -gt "$min_minor" ]; } \
        || { [ "$major" -eq "$min_major" ] && [ "$minor" -eq "$min_minor" ] && [ "$patch" -ge "$min_patch" ]; }; then
        return 0
    fi
    COMPOSE_VERSION_FAIL_MESSAGE="Docker Compose ${COMPOSE_MIN_VERSION} or newer is required (found ${COMPOSE_VERSION_FOUND}). Update Docker Desktop or the docker-compose-plugin package. Nothing was changed."
    return 1
}
