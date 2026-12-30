#!/usr/bin/env bash
##############################################################################
# prune-images.sh -- remove the ErezAgent images an upgrade leaves behind.
#
# Every upgrade downloads the new images and used to leave all older versions
# on disk. After a SUCCESSFUL upgrade this removes, and only this:
#   1. ghcr.io/erezrozenbaum/erezagent-<name>:<x.y.z> for the seven service
#      images, when x.y.z is neither the version just installed, nor the
#      version it replaced (the VERSION file), nor a version the installation
#      was actually running before the upgrade (EREZAGENT_VERSION in .env and
#      the image tags of the running services; the VERSION file can lag behind
#      what runs, and the real rollback target must survive). Moving tags (latest and the like) and anything that
#      is not a plain x.y.z tag are never touched.
#   2. The Android image (erezagent-sandbox-android) that the local
#      erezagent-sandbox-android:latest tag pointed at before a newer one was
#      downloaded: its remaining registry tags, and the image itself by ID once
#      no tag refers to it. A running or stopped container that still uses an
#      image keeps it (docker refuses to remove it; `-f` is never used).
# It never runs `docker system prune` or `docker image prune`, never removes
# third-party images, the erezagent-sandbox-* tool images other than the
# superseded Android one, erezagent-project-* images, volumes or containers.
# The service images carry no ErezAgent source label, so untagged leftovers
# cannot be told apart from other people's images and are left alone.
#
# The cleanup is the last step of an upgrade and never fails it. The first
# cleanup after installing this script also removes everything earlier
# upgrades left behind, which can be a lot of space.
#
# Requires: disk-preflight.sh and android-image.sh sourced first; info(),
# success() and warn().
##############################################################################
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/brand.sh"
# shellcheck source=brand.sh
if [ -z "${BRAND_LOADED:-}" ] && [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib

PRUNE_SERVICE_NAMES=(api worker connector security frontend sandbox-executor doc-renderer data-gateway)
PRUNE_REMOVED=0
PRUNE_KEPT=0

# _prune_remove <image ref or ID> <label>
_prune_remove() {
    if docker image rm "$1" </dev/null >/dev/null 2>&1; then
        PRUNE_REMOVED=$((PRUNE_REMOVED + 1))
        echo "    removed: $2"
    else
        PRUNE_KEPT=$((PRUNE_KEPT + 1))
        echo "    kept (still in use or shared): $2"
    fi
    return 0
}

# _compose_image_versions [service]
# The tag of the ErezAgent image of each running compose service (only the
# given service when one is named), one per line, in the order docker lists
# them. Images of other projects are ignored. Never fails.
_compose_image_versions() {
    local service="${1:-}" ref
    {
        if [ -n "$service" ]; then
            docker compose ps --format json 2>/dev/null </dev/null | grep -E "\"Service\" ?: ?\"${service}\"" || true
        else
            docker compose ps --format json 2>/dev/null </dev/null || true
        fi
    } | grep -oE '"Image" ?: ?"[^"]*"' | sed -E 's/^.*: ?"([^"]*)"$/\1/' | while IFS= read -r ref; do
        case "$ref" in
            "${DISK_REGISTRY}/erezagent-"*:*) echo "${ref##*:}" ;;
        esac
    done || true
    return 0
}

# _env_file_version [env file]: EREZAGENT_VERSION from the env file (may be empty).
_env_file_version() {
    local value
    value="$(sed -n 's/^EREZAGENT_VERSION=//p' "${1:-.env}" 2>/dev/null | head -n 1 | tr -d "\"' "$'\r')" || value=""
    echo "$value"
}

# _first_plain_version: the first plain x.y.z line of stdin (nothing when none).
_first_plain_version() {
    local line semver='^[0-9]+\.[0-9]+\.[0-9]+$'
    while IFS= read -r line; do
        if [[ "$line" =~ $semver ]]; then
            echo "$line"
            return 0
        fi
    done
    return 0
}

# prune_running_versions [env file]
# Prints, one per line, the plain x.y.z versions this installation is using
# right now: EREZAGENT_VERSION in the env file and the tag of the ErezAgent
# image of every running compose service. Call it BEFORE an upgrade changes
# anything; the result is the 4th argument of prune_superseded_images.
prune_running_versions() {
    local env_file="${1:-.env}" ref
    local semver='^[0-9]+\.[0-9]+\.[0-9]+$'
    {
        _env_file_version "$env_file"
        _compose_image_versions
    } | while IFS= read -r ref; do
        [[ "$ref" =~ $semver ]] && echo "$ref"
    done | sort -u
    return 0
}

# running_install_version [env file] [version file]
# The single version this installation is running right now, for the rollback
# target and the messages around it. In order: the tag of the running api
# image (any running ErezAgent service when api is not listed), EREZAGENT_VERSION
# in the env file, then the VERSION file. The first two must be a plain x.y.z;
# the VERSION file is used as it is (nothing is printed for a missing file or
# "unknown"). The VERSION file can lag behind what runs, so it comes last. Call
# it BEFORE an upgrade or rollback changes anything.
running_install_version() {
    local env_file="${1:-.env}" version_file="${2:-VERSION}" found="" listed
    listed="$(_compose_image_versions api)" || listed=""
    found="$(_first_plain_version <<< "$listed")"
    if [ -z "$found" ]; then
        listed="$(_compose_image_versions)" || listed=""
        found="$(_first_plain_version <<< "$listed")"
    fi
    if [ -z "$found" ]; then
        listed="$(_env_file_version "$env_file")"
        found="$(_first_plain_version <<< "$listed")"
    fi
    if [ -z "$found" ] && [ -f "$version_file" ]; then
        found="$(tr -d '\r\n ' < "$version_file" 2>/dev/null)" || found=""
        [ "$found" != "unknown" ] || found=""
    fi
    echo "$found"
    return 0
}

# prune_superseded_images <current version> <previous version> <android previous image ID> [running version...]
prune_superseded_images() {
    local current="$1" previous="$2" android_prev_id="${3:-}"
    shift $(($# < 3 ? $# : 3))
    local semver='^[0-9]+\.[0-9]+\.[0-9]+$'
    local refs ref repo tag name id active_id tags before="" after="" extra="" kept_text version
    for version in "$@"; do
        if [[ "$version" =~ $semver ]] && [ "$version" != "$current" ] && [ "$version" != "$previous" ]; then
            case " ${extra} " in *" ${version} "*) ;; *) extra="${extra:+${extra} }${version}" ;; esac
        fi
    done
    if ! [[ "$current" =~ $semver ]] || ! [[ "$previous" =~ $semver ]]; then
        info "Old images were not cleaned up: the version this upgrade replaced (${previous}) is not a plain x.y.z version, so the images to keep cannot be told apart."
        return 0
    fi
    PRUNE_REMOVED=0
    PRUNE_KEPT=0
    disk_free_mb
    before="$DISK_FREE_MB"
    if [ -n "$extra" ]; then
        kept_text="v${current}, v${previous} and the version this installation was running (v${extra// /, v})"
        info "Removing ${BRAND_NAME} images of other versions (${kept_text} are kept)..."
    else
        info "Removing ${BRAND_NAME} images older than v${previous} (v${current} and v${previous} are kept)..."
    fi
    refs="$(docker image ls --format '{{.Repository}}:{{.Tag}}' --filter "reference=${DISK_REGISTRY}/erezagent-*" 2>/dev/null)" || refs=""
    active_id="$(docker image inspect --format '{{.Id}}' "$ANDROID_LOCAL_IMAGE" 2>/dev/null)" || active_id=""
    while IFS= read -r ref; do
        [ -n "$ref" ] || continue
        repo="${ref%:*}"
        tag="${ref##*:}"
        name="${repo#"${DISK_REGISTRY}/erezagent-"}"
        [ "$name" != "$repo" ] || continue
        if [ "$name" = "sandbox-android" ]; then
            # Superseded Android images only: everything that is not the image
            # the local tag points at. Without a local tag nothing is touched.
            [ -n "$active_id" ] || continue
            id="$(docker image inspect --format '{{.Id}}' "$ref" </dev/null 2>/dev/null)" || id=""
            if [ -n "$id" ] && [ "$id" != "$active_id" ]; then
                _prune_remove "$ref" "$ref"
            fi
            continue
        fi
        case " ${PRUNE_SERVICE_NAMES[*]} " in
            *" ${name} "*) ;;
            *) continue ;;
        esac
        [[ "$tag" =~ $semver ]] || continue
        if [ "$tag" = "$current" ] || [ "$tag" = "$previous" ]; then
            continue
        fi
        case " ${extra} " in *" ${tag} "*) continue ;; esac
        _prune_remove "$ref" "$ref"
    done <<< "$refs"
    # The Android image the local tag used to point at: removed by its ID once
    # no tag refers to it any more (a tag someone else added keeps it).
    if [ -n "$android_prev_id" ] && [ "$android_prev_id" != "$active_id" ]; then
        tags="$(docker image inspect --format '{{len .RepoTags}}' "$android_prev_id" 2>/dev/null)" || tags=""
        if [ "$tags" = "0" ]; then
            _prune_remove "$android_prev_id" "previous Android build image (${android_prev_id#sha256:})"
        fi
    fi
    disk_free_mb
    after="$DISK_FREE_MB"
    if [ "$PRUNE_REMOVED" -eq 0 ]; then
        info "No older ${BRAND_NAME} images were found to remove."
    else
        success "Removed ${PRUNE_REMOVED} old image(s). Images left behind by earlier upgrades are included, so the first cleanup can free a lot of space."
        if [[ "$before" =~ ^[0-9]+$ ]] && [[ "$after" =~ ^[0-9]+$ ]] && [ "$after" -gt "$before" ]; then
            info "Free space for Docker: $(disk_format_gb "$before") -> $(disk_format_gb "$after") (about $(disk_format_gb $((after - before))) freed)."
        else
            info "To see how much space Docker uses now: docker system df"
        fi
        if disk_is_docker_desktop; then
            info "Docker Desktop: the freed space is available to Docker again, but the disk image file on your computer does not shrink by itself."
        elif _disk_in_wsl; then
            info "The freed space is available to Docker again, but the virtual disk file on your Windows drive does not shrink by itself."
        fi
    fi
    [ "$PRUNE_KEPT" -eq 0 ] || info "${PRUNE_KEPT} image(s) were kept because a container still uses them or another tag points at them."
    return 0
}
