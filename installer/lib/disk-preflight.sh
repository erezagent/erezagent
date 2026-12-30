#!/usr/bin/env bash
##############################################################################
# disk-preflight.sh -- is there enough free disk space for the images that are
# about to be downloaded? Also the image-manifest readers the Android and the
# cleanup helpers share.
#
# The check runs BEFORE anything is changed (install, upgrade, rollback) and
# fails with a clear message instead of letting `docker compose pull` run out
# of space half way. It never blocks when the free space cannot be measured,
# and --force always overrides it.
#
# What is measured: the free space of the disk Docker stores its images on, as
# the Docker daemon sees it.
#   - A Linux daemon on this host: `df` of the Docker data root
#     (`docker info --format '{{.DockerRootDir}}'`).
#   - Docker Desktop (Windows, macOS, Linux): the free space inside Docker's
#     disk, read by running `df` in a container of an image that is already on
#     this host (nothing is pulled), and also the drive that holds Docker
#     Desktop's data when its default folder exists; the smaller value wins.
#   - A remote daemon, or a data root that is not visible here: the same
#     `df` inside a running ErezAgent container or an already-present image.
#
# What is needed: the sum of `disk_mb` from images-manifest.json for the
# images that are NOT already on this host, plus a 25% margin. A manifest
# without those fields (an older release) falls back to constants: about 12 GB
# for the compose images, 11 GB for the Android image (only when it is going
# to be downloaded). The Android figure is an estimate: that image was never
# pulled to measure its size on disk (tools/measure_image_sizes.py). Images of older versions are not subtracted: they are
# removed only after a successful upgrade (see prune-images.sh).
#
# An image whose new tag is not on this host is still not downloaded when the
# release re-tags an unchanged image: if an older image of the same name is on
# this host, the registry is asked for the digest of the new tag
# (`docker buildx imagetools inspect <image>:<version> --format
# '{{.Manifest.Digest}}'`, 30 seconds at most), and the image counts as present
# when that digest is one of the local image's repo digests. Any error, a
# timeout or being offline keeps the full estimate for that image; after the
# first failed question the registry is not asked again in the same run.
#
# Inside WSL on Windows Docker's storage is a virtual disk whose size says nothing about the
# room on the Windows drive it lives on. The Windows script measures that drive and passes the
# figure in the process variable EREZAGENT_HOST_FREE_MB (megabytes; never an .env key); the
# smaller of the two figures counts. Without it the check works as on any Linux and says so.
#
# Every function returns 0; results are left in global variables, so the
# callers' `set -e` / ERR trap is never tripped by a probe that finds nothing.
#
# Requires: the sourcing script has already defined info() and warn().
##############################################################################
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/brand.sh"
# shellcheck source=brand.sh
if [ -z "${BRAND_LOADED:-}" ] && [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib

DISK_REGISTRY="ghcr.io/erezrozenbaum"
# "<key in images-manifest.json>:<image name>" for every docker-compose.yml
# image that is pulled from the ErezAgent registry.
DISK_COMPOSE_IMAGES=(
    api:api
    worker:worker
    connector_service:connector
    security_service:security
    frontend:frontend
    sandbox_executor:sandbox-executor
    doc_renderer:doc-renderer
    data_gateway:data-gateway
)
DISK_COMPOSE_FALLBACK_MB=1756   # per image, 8 images are about 14 GB
DISK_ANDROID_FALLBACK_MB=10995
DISK_MARGIN_PERCENT=125

DISK_REGISTRY_TIMEOUT_SECONDS=30
DISK_MISSING_IMAGES=()
DISK_UNCHANGED_IMAGES=()
DISK_REGISTRY_FAILED=0
DISK_REQUIRED_MB=0
DISK_FREE_MB=""
DISK_FREE_SOURCE=""
DISK_FAIL_MESSAGE=""
DISK_WINDOWS_SOURCE="the Windows drive that holds ${BRAND_NAME}'s data"

# Prints the path of images-manifest.json that belongs to this installer
# folder (next to the scripts, in an installer/ folder beside them, or in
# ./installer), or nothing when there is none.
installer_manifest_path() {
    local base candidate
    base="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
    for candidate in "${base}/images-manifest.json" "${base}/installer/images-manifest.json" "./installer/images-manifest.json"; do
        if [ -f "$candidate" ]; then
            echo "$candidate"
            return 0
        fi
    done
    return 0
}

# _disk_manifest_query <manifest> top <key>
# _disk_manifest_query <manifest> image <key> <name> <field>
# Prints the value (integer or string) or nothing. A missing file, a missing
# python3 or any parse problem all mean "nothing": the callers have fallbacks.
_disk_manifest_query() {
    [ -n "${1:-}" ] || return 0
    command -v python3 >/dev/null 2>&1 || return 0
    python3 - "$@" <<'PY' 2>/dev/null || true
import json
import sys

try:
    with open(sys.argv[1], encoding="utf-8-sig") as handle:
        data = json.load(handle)
    if sys.argv[2] == "top":
        value = data.get(sys.argv[3])
    else:
        images = data.get("images") or {}
        entry = images.get(sys.argv[3]) or images.get(sys.argv[4]) or {}
        value = entry.get(sys.argv[5])
    if isinstance(value, (int, str)) and not isinstance(value, bool):
        print(value)
except Exception:
    pass
PY
    return 0
}

# installer_manifest_image_mb <manifest> <key> <name> <field>
# A positive integer from the manifest, or nothing.
installer_manifest_image_mb() {
    local value
    value="$(_disk_manifest_query "$1" image "$2" "$3" "$4")" || value=""
    if [[ "$value" =~ ^[0-9]+$ ]] && [ "$value" -gt 0 ]; then
        echo "$value"
    fi
    return 0
}

# installer_manifest_toolchain <manifest> <version>
# The Android toolchain tag, but only when the manifest describes exactly this
# version (a stale manifest from another release must not pick the toolchain)
# and the value is a plain docker tag.
installer_manifest_toolchain() {
    local manifest="$1" version="$2" manifest_version toolchain
    manifest_version="$(_disk_manifest_query "$manifest" top version)" || manifest_version=""
    [ -n "$manifest_version" ] && [ "$manifest_version" = "$version" ] || return 0
    toolchain="$(_disk_manifest_query "$manifest" top android_toolchain)" || toolchain=""
    if [[ "$toolchain" =~ ^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$ ]]; then
        echo "$toolchain"
    fi
    return 0
}

# Prints "<key>:<name>" for every compose image of this version that is not on
# this host yet. An optional list of image names restricts the check to them.
# The data gateway image exists from this release on: an older release (a rollback, a recovery
# onto the release a recovery point was made with) has no such image to download.
DISK_DATA_GATEWAY_FIRST_RELEASE="4.117.0"

# True when the release is older than the floor. Pure bash (no sort -V, which an older macOS sort
# lacks); a value that is not x.y.z is never older.
_disk_release_older_than() {
    local release="$1" floor="$2" r1 r2 r3 n1 n2 n3
    [[ "$release" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || return 1
    IFS=. read -r r1 r2 r3 <<< "$release"
    IFS=. read -r n1 n2 n3 <<< "$floor"
    [ "$((10#$r1))" -ne "$((10#$n1))" ] && { [ "$((10#$r1))" -lt "$((10#$n1))" ]; return; }
    [ "$((10#$r2))" -ne "$((10#$n2))" ] && { [ "$((10#$r2))" -lt "$((10#$n2))" ]; return; }
    [ "$((10#$r3))" -lt "$((10#$n3))" ]
}

disk_missing_compose_images() {
    local version="$1"
    shift
    local only=" $* " entry key name
    for entry in "${DISK_COMPOSE_IMAGES[@]}"; do
        key="${entry%%:*}"
        name="${entry#*:}"
        if [ "$name" = "data-gateway" ] && _disk_release_older_than "$version" "$DISK_DATA_GATEWAY_FIRST_RELEASE"; then
            continue
        fi
        if [ "$#" -gt 0 ] && [[ "$only" != *" ${name} "* ]]; then
            continue
        fi
        if docker image inspect "${DISK_REGISTRY}/erezagent-${name}:${version}" >/dev/null 2>&1; then
            continue
        fi
        echo "${key}:${name}"
    done
    return 0
}

# _disk_run_limited <seconds> <command...> -- runs the command, stopped after
# the given time (`timeout` when there is one, else a watcher). Returns its
# exit code, or non-zero when it was stopped.
_disk_run_limited() {
    local seconds="$1" pid watcher rc
    shift
    if command -v timeout >/dev/null 2>&1; then
        timeout "$seconds" "$@"
        return $?
    fi
    "$@" &
    pid=$!
    ( sleep "$seconds"; kill "$pid" 2>/dev/null ) >/dev/null 2>&1 &
    watcher=$!
    wait "$pid" 2>/dev/null
    rc=$?
    kill "$watcher" 2>/dev/null
    return "$rc"
}

# disk_image_unchanged <version> <image name>
# True when an older image of this name is on this host and the registry says
# the new tag is the very same image (the digest equals one of the local
# image's repo digests), so nothing has to be downloaded for it. False on any
# doubt: no local image, offline, an error, an unreadable answer.
disk_image_unchanged() {
    local version="$1" name="$2" repo refs ref digests remote
    repo="${DISK_REGISTRY}/erezagent-${name}"
    [ "$DISK_REGISTRY_FAILED" = "0" ] || return 1
    refs="$(docker image ls --format '{{.Repository}}:{{.Tag}}' --filter "reference=${repo}" 2>/dev/null)" || refs=""
    local candidates=()
    while IFS= read -r ref; do
        case "$ref" in
            "${repo}:<none>"|"${repo}:${version}") continue ;;
            "${repo}:"?*) candidates+=("$ref") ;;
        esac
    done <<< "$refs"
    [ "${#candidates[@]}" -gt 0 ] || return 1
    digests="$(docker image inspect --format '{{range .RepoDigests}}{{println .}}{{end}}' "${candidates[@]}" 2>/dev/null)" || digests=""
    digests="$(printf '%s\n' "$digests" | sed -n 's/^[^@]*@//p')"
    [ -n "$digests" ] || return 1
    remote="$(_disk_run_limited "$DISK_REGISTRY_TIMEOUT_SECONDS" docker buildx imagetools inspect "${repo}:${version}" --format '{{.Manifest.Digest}}' 2>/dev/null </dev/null)" || remote=""
    remote="$(printf '%s' "$remote" | tr -d '[:space:]')"
    if ! [[ "$remote" =~ ^sha256:[0-9a-f]{64}$ ]]; then
        DISK_REGISTRY_FAILED=1
        return 1
    fi
    printf '%s\n' "$digests" | grep -Fxq "$remote"
}

# disk_plan <version> <with_android 0|1> [image name...]
# Sets DISK_MISSING_IMAGES (the "<key>:<name>" entries that have to be
# downloaded), DISK_UNCHANGED_IMAGES (new tag not local, but the same image as
# one that is) and DISK_REQUIRED_MB (the size of the first list plus the margin;
# 0 when there is nothing to download).
disk_plan() {
    local version="$1" with_android="$2"
    shift 2
    local manifest total=0 entry size line
    manifest="$(installer_manifest_path)"
    DISK_MISSING_IMAGES=()
    DISK_UNCHANGED_IMAGES=()
    DISK_REGISTRY_FAILED=0
    while IFS= read -r line; do
        [ -n "$line" ] || continue
        if disk_image_unchanged "$version" "${line#*:}"; then
            DISK_UNCHANGED_IMAGES+=("$line")
        else
            DISK_MISSING_IMAGES+=("$line")
        fi
    done < <(disk_missing_compose_images "$version" "$@")
    for entry in "${DISK_MISSING_IMAGES[@]+"${DISK_MISSING_IMAGES[@]}"}"; do
        size="$(installer_manifest_image_mb "$manifest" "${entry%%:*}" "${entry#*:}" disk_mb)"
        total=$((total + ${size:-$DISK_COMPOSE_FALLBACK_MB}))
    done
    if [ "$with_android" = "1" ]; then
        size="$(installer_manifest_image_mb "$manifest" sandbox_android sandbox-android disk_mb)"
        total=$((total + ${size:-$DISK_ANDROID_FALLBACK_MB}))
    fi
    DISK_REQUIRED_MB=$((total * DISK_MARGIN_PERCENT / 100))
    return 0
}

# Reads `df -Pk` output on stdin and prints the available megabytes.
_disk_df_mb() {
    awk 'NR == 2 && $4 ~ /^[0-9]+$/ { print int($4 / 1024) }'
    return 0
}

# True when the daemon is Docker Desktop.
disk_is_docker_desktop() {
    local os
    os="$(docker info --format '{{.OperatingSystem}}' 2>/dev/null)" || os=""
    [[ "$os" == *"Docker Desktop"* ]]
}

# Free megabytes inside Docker's disk, read from a running ErezAgent container
# or, failing that, from a container of an image that is already on this host
# (`--pull=never`: nothing is downloaded). Prints nothing when neither works.
_disk_free_in_daemon() {
    local value image
    value="$(docker compose exec -T api df -Pk / 2>/dev/null | _disk_df_mb)" || value=""
    if [ -z "$value" ]; then
        image="$(docker image ls --format '{{.Repository}}:{{.Tag}}' 2>/dev/null | grep -E '^(alpine|busybox|redis|debian|ubuntu):[^<]' | sed -n '1p')" || image=""
        if [ -n "$image" ]; then
            value="$(docker run --rm --pull=never --network none --entrypoint df "$image" -Pk / 2>/dev/null | _disk_df_mb)" || value=""
        fi
    fi
    echo "$value"
    return 0
}

# The folder that holds Docker Desktop's disk image on this computer when it is
# in its default place (so the drive it sits on can be measured), else nothing.
_disk_desktop_data_dir() {
    local candidate
    for candidate in \
        "${HOME:-/nonexistent}/Library/Containers/com.docker.docker/Data/vms/0/data" \
        "${HOME:-/nonexistent}/.docker/desktop/vms/0/data"; do
        if [ -d "$candidate" ]; then
            echo "$candidate"
            return 0
        fi
    done
    return 0
}

# disk_free_mb -- sets DISK_FREE_MB (empty when it cannot be measured) and
# DISK_FREE_SOURCE (what was measured, for the messages).
disk_free_mb() {
    local value="" root data_dir host_value
    DISK_FREE_MB=""
    DISK_FREE_SOURCE=""
    if disk_is_docker_desktop; then
        value="$(_disk_free_in_daemon)"
        if [ -n "$value" ]; then
            DISK_FREE_MB="$value"
            DISK_FREE_SOURCE="Docker Desktop's disk"
        fi
        data_dir="$(_disk_desktop_data_dir)"
        if [ -n "$data_dir" ]; then
            host_value="$(df -Pk "$data_dir" 2>/dev/null | _disk_df_mb)" || host_value=""
            if [ -n "$host_value" ] && { [ -z "$DISK_FREE_MB" ] || [ "$host_value" -lt "$DISK_FREE_MB" ]; }; then
                DISK_FREE_MB="$host_value"
                DISK_FREE_SOURCE="the drive that holds Docker Desktop's data (${data_dir})"
            fi
        fi
        return 0
    fi
    root="$(docker info --format '{{.DockerRootDir}}' 2>/dev/null)" || root=""
    if [ -n "$root" ] && [ -d "$root" ]; then
        value="$(df -Pk "$root" 2>/dev/null | _disk_df_mb)" || value=""
        if [ -n "$value" ]; then
            DISK_FREE_MB="$value"
            DISK_FREE_SOURCE="Docker's storage, ${root}"
            return 0
        fi
    fi
    value="$(_disk_free_in_daemon)"
    if [ -n "$value" ]; then
        DISK_FREE_MB="$value"
        DISK_FREE_SOURCE="Docker's storage"
    fi
    return 0
}

# True inside a WSL distribution that runs its own Docker Engine (not Docker Desktop's integration).
_disk_in_wsl() {
    command -v host_is_wsl >/dev/null 2>&1 && host_is_wsl && ! docker_is_desktop_integration
}

# disk_windows_free_mb: prints the free megabytes of the Windows drive as the Windows script measured them, or
# nothing (not inside WSL, no figure, or not a plain number).
disk_windows_free_mb() {
    local value="${EREZAGENT_HOST_FREE_MB:-}" pattern='^[0-9]{1,12}$'
    if _disk_in_wsl && [[ "$value" =~ $pattern ]]; then
        echo "$((10#$value))"
    fi
    return 0
}

# disk_windows_note: one sentence when this is WSL and the Windows figure is missing or unusable, else nothing.
disk_windows_note() {
    if _disk_in_wsl && [ -z "$(disk_windows_free_mb)" ]; then
        echo "This is Linux inside WSL: the free space shown is that of its virtual disk. Check in Windows that the drive that holds it has as much room."
    fi
    return 0
}

# disk_limit_to_windows: DISK_FREE_MB / DISK_FREE_SOURCE become the Windows figure when that is the smaller one
# (or the only one). Not part of disk_free_mb, which the cleanup uses to compare Docker's storage before and after.
disk_limit_to_windows() {
    local windows
    windows="$(disk_windows_free_mb)"
    [ -n "$windows" ] || return 0
    if [ -z "$DISK_FREE_MB" ] || [ "$windows" -lt "$DISK_FREE_MB" ]; then
        DISK_FREE_MB="$windows"
        DISK_FREE_SOURCE="$DISK_WINDOWS_SOURCE"
    fi
    return 0
}

disk_format_gb() {
    LC_ALL=C awk -v mb="$1" 'BEGIN { printf "%.1f GB", mb / 1024 }'
    return 0
}

# disk_preflight_check <version> <with_android 0|1> <force 0|1> [image name...]
# Returns 0 when the download fits, when nothing has to be downloaded, when the
# free space cannot be measured, or when --force was given. Returns 1 with
# DISK_FAIL_MESSAGE set when there is not enough room; the caller prints the
# message and stops BEFORE changing anything.
disk_preflight_check() {
    local version="$1" with_android="$2" force="$3"
    shift 3
    local need free note advice
    DISK_FAIL_MESSAGE=""
    disk_plan "$version" "$with_android" "$@"
    if [ "${#DISK_UNCHANGED_IMAGES[@]}" -gt 0 ]; then
        info "Disk space: ${#DISK_UNCHANGED_IMAGES[@]} image(s) of v${version} are identical to the ones already on this host and are not downloaded again."
    fi
    if [ "$DISK_REQUIRED_MB" -eq 0 ]; then
        info "Disk space: every image for v${version} is already on this host, nothing to download."
        return 0
    fi
    need="$(disk_format_gb "$DISK_REQUIRED_MB")"
    disk_free_mb
    disk_limit_to_windows
    note="$(disk_windows_note)"
    [ -z "$note" ] || info "Disk space: ${note}"
    if [ -z "$DISK_FREE_MB" ]; then
        warn "Disk space: could not measure the free space Docker has. About ${need} is needed for the download; continuing."
        return 0
    fi
    free="$(disk_format_gb "$DISK_FREE_MB")"
    if [ "$DISK_FREE_MB" -ge "$DISK_REQUIRED_MB" ]; then
        info "Disk space: ${free} free on ${DISK_FREE_SOURCE}, about ${need} needed for the download."
        return 0
    fi
    if [ "$force" = "1" ]; then
        warn "Disk space: only ${free} is free on ${DISK_FREE_SOURCE} and about ${need} is needed. Continuing because --force was given."
        return 0
    fi
    advice="Free some space (remove containers and images you no longer need, or move Docker's data to a larger disk) and run this again."
    if [ "$DISK_FREE_SOURCE" = "$DISK_WINDOWS_SOURCE" ]; then
        advice="Free some space on that drive in Windows and run this again. Removing images here does not give space back to Windows by itself."
    fi
    DISK_FAIL_MESSAGE="Not enough free disk space: about ${need} is needed for the download, but only ${free} is free on ${DISK_FREE_SOURCE}. ${DISK_NOTHING_CHANGED:-Nothing was changed.}"$'\n'"  To see what Docker uses: docker system df"$'\n'"  ${advice} After a successful upgrade ${BRAND_NAME} removes its own images of older versions and keeps the current and the previous version."$'\n'"  To continue anyway: add --force."
    return 1
}
