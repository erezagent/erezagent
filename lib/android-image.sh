#!/usr/bin/env bash
##############################################################################
# android-image.sh -- the optional Android build image.
#
# The image (about 4 GB to download, about 11 GB on disk) is not a compose
# service: the sandbox executor starts it on demand through the Docker socket
# under the local tag erezagent-sandbox-android:latest. It is NOT downloaded
# by every install and upgrade any more. The sandbox downloads the published
# image the first time an Android app is built. The scripts download it only
# when
#   (a) the customer asked for it (--with-android, or "y" at the install
#       prompt) or already uses Android builds (the local
#       erezagent-sandbox-android:latest image exists, so an upgrade keeps it
#       fresh), AND
#   (b) the local image does not already carry the same
#       com.erezagent.android-toolchain label as the release: an image with
#       the same toolchain is never downloaded again.
# The registry tag is the toolchain name from images-manifest.json
# (android_toolchain, for example expo-sdk-57); a release series without it
# falls back to the legacy tag that equals the product version.
#
# android_plan sets ANDROID_PLAN to skip | current | pull and records the ID of
# the image the local tag points at right now (ANDROID_PREVIOUS_ID), so that
# prune-images.sh can remove it once the tag has moved on.
#
# Requires: disk-preflight.sh sourced first; info()/success()/warn().
##############################################################################

ANDROID_LOCAL_IMAGE="erezagent-sandbox-android:latest"
ANDROID_TOOLCHAIN_LABEL="com.erezagent.android-toolchain"
ANDROID_PLAN="skip"
ANDROID_TOOLCHAIN=""
ANDROID_PREVIOUS_ID=""
ANDROID_STATUS="skip"

# android_plan <version> <requested 0|1>
android_plan() {
    local version="$1" requested="$2" manifest label
    manifest="$(installer_manifest_path)"
    ANDROID_TOOLCHAIN="$(installer_manifest_toolchain "$manifest" "$version")"
    ANDROID_PREVIOUS_ID="$(docker image inspect --format '{{.Id}}' "$ANDROID_LOCAL_IMAGE" 2>/dev/null)" || ANDROID_PREVIOUS_ID=""
    ANDROID_PLAN="pull"
    if [ "$requested" != "1" ] && [ -z "$ANDROID_PREVIOUS_ID" ]; then
        ANDROID_PLAN="skip"
        return 0
    fi
    if [ -n "$ANDROID_PREVIOUS_ID" ] && [ -n "$ANDROID_TOOLCHAIN" ]; then
        label="$(docker image inspect --format '{{ index .Config.Labels "'"$ANDROID_TOOLCHAIN_LABEL"'" }}' "$ANDROID_LOCAL_IMAGE" 2>/dev/null)" || label=""
        if [ "$label" = "$ANDROID_TOOLCHAIN" ]; then
            ANDROID_PLAN="current"
        fi
    fi
    return 0
}

# Downloads the image for ANDROID_TOOLCHAIN (legacy version tag as the
# fallback) and points the local tag at it. Returns 1 when that failed.
_android_pull() {
    local version="$1" ref legacy="${DISK_REGISTRY}/erezagent-sandbox-android:${1}"
    if [ -n "$ANDROID_TOOLCHAIN" ]; then
        ref="${DISK_REGISTRY}/erezagent-sandbox-android:${ANDROID_TOOLCHAIN}"
        if ! docker pull "$ref"; then
            info "The Android build image tagged ${ANDROID_TOOLCHAIN} was not found -- trying the v${version} tag."
            ref="$legacy"
            docker pull "$ref" || return 1
        fi
    else
        ref="$legacy"
        docker pull "$ref" || return 1
    fi
    docker tag "$ref" "$ANDROID_LOCAL_IMAGE" || return 1
    return 0
}

# android_image_step <version> -- acts on the plan from android_plan. A failed
# download is never fatal: the sandbox downloads the image on first use.
android_image_step() {
    local version="$1"
    case "$ANDROID_PLAN" in
        current)
            ANDROID_STATUS="current"
            info "Android build image: already up to date (toolchain ${ANDROID_TOOLCHAIN}), not downloading it again."
            ;;
        pull)
            info "Downloading the Android build image (about 4 GB, this may take a while)..."
            if _android_pull "$version"; then
                ANDROID_STATUS="ready"
                success "Android build image ready."
            else
                ANDROID_STATUS="failed"
                warn "Could not download the Android build image -- it is downloaded automatically the first time an Android app is built."
            fi
            ;;
        *)
            ANDROID_STATUS="skip"
            info "Android build image: not downloaded now -- it is downloaded automatically the first time an Android app is built (about 4 GB download, 11 GB disk). To download it now: add --with-android."
            ;;
    esac
    return 0
}

# One line for the closing summary.
android_summary() {
    case "$ANDROID_STATUS" in
        ready) success "Android build image: ready." ;;
        current) success "Android build image: up to date." ;;
        failed) warn "Android build image: not downloaded -- it is downloaded automatically the first time an Android app is built." ;;
        *) info "Android build image: downloaded automatically the first time an Android app is built." ;;
    esac
    return 0
}
