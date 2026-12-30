#!/usr/bin/env bash
##############################################################################
# pull-images.sh -- download the images with retries and a plain-language
# answer when it does not work.
#
# `docker compose pull` used to run once: a dropped connection, a slow registry or
# a full disk ended the install or upgrade with Docker's own message. Now:
#   - a network problem (timeout, reset, name resolution, rate limit, an unknown
#     error) is retried with a growing pause (15 s, 30 s, 60 s, ...). Docker keeps
#     the layers already downloaded, so a retry continues where it stopped;
#   - "no space left on device" is not retried: the disk is full;
#   - an image that does not exist or may not be read is not retried either.
# Nothing the running installation uses is changed by a failed download.
#
# Usage: pull_images_with_retry <version or ""> [service...]
#   With a version, EREZAGENT_VERSION=<version> is set for that command only (the
#   upgrade downloads the new images while .env still names the running version).
# Sets PULL_FAIL_KIND (disk | missing | network) and PULL_FAIL_MESSAGE when it
# returns 1. EREZAGENT_PULL_ATTEMPTS changes the number of attempts (default 4).
#
# bash 3.2 compatible. Requires: info(), warn() from the sourcing script.
##############################################################################

PULL_FAIL_KIND=""
PULL_FAIL_MESSAGE=""

_pull_classify() {
    if grep -qiE 'no space left on device|disk quota exceeded|not enough space' "$1" 2>/dev/null; then
        echo disk
    elif grep -qiE 'manifest unknown|manifest for .* not found|not found: manifest|unauthorized|denied: |access denied|repository does not exist' "$1" 2>/dev/null; then
        echo missing
    else
        echo network
    fi
}

pull_images_with_retry() {
    local version="$1" attempts="${EREZAGENT_PULL_ATTEMPTS:-4}" attempt=1 delay=15 log rc kind
    shift
    PULL_FAIL_KIND=""
    PULL_FAIL_MESSAGE=""
    case "$attempts" in ''|*[!0-9]*) attempts=4 ;; esac
    [ "$attempts" -ge 1 ] || attempts=1
    log="$(mktemp 2>/dev/null)" || log="/tmp/erezagent-pull.$$"
    while :; do
        rc=0
        if [ -n "$version" ]; then
            EREZAGENT_VERSION="$version" docker compose pull "$@" 2>&1 | tee "$log" || rc=$?
        else
            docker compose pull "$@" 2>&1 | tee "$log" || rc=$?
        fi
        if [ "$rc" -eq 0 ]; then
            rm -f "$log"
            return 0
        fi
        kind="$(_pull_classify "$log")"
        if [ "$kind" != "network" ] || [ "$attempt" -ge "$attempts" ]; then
            break
        fi
        warn "The download did not complete (attempt ${attempt} of ${attempts}). The connection may have dropped; trying again in ${delay} seconds. What was already downloaded is kept."
        sleep "$delay"
        attempt=$((attempt + 1))
        delay=$((delay * 2))
        [ "$delay" -le 240 ] || delay=240
    done
    rm -f "$log"
    PULL_FAIL_KIND="$kind"
    case "$kind" in
        disk)
            PULL_FAIL_MESSAGE="Docker ran out of disk space during the download. Free some space (docker system df shows what Docker uses; remove images and containers you no longer need), then run the same command again. What was already downloaded is kept."
            ;;
        missing)
            PULL_FAIL_MESSAGE="The images could not be found or may not be read from the registry. Check the version number and that this computer may reach ghcr.io, then run the same command again."
            ;;
        *)
            PULL_FAIL_MESSAGE="The download did not complete after ${attempt} attempt(s). The internet connection may have dropped or the registry (ghcr.io) may not be reachable from this computer. Check the connection (and a proxy or firewall, if there is one), then run the same command again; it continues where it stopped."
            ;;
    esac
    return 1
}
