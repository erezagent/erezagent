#!/usr/bin/env bash
##############################################################################
# verify-image-signatures.sh -- checks the images an install, upgrade or
# recovery has just downloaded before anything is started from them.
#
# 1. THE SIGNED BUILD LIST (v4.120.0 and later). The build server writes the digest of every image of a release
#    into a build list, signs it with the build key and publishes it at <download address>/<version>/build.json
#    (tools/release_manifest.py build-list). The public half of the build key is pinned below; this file is part of
#    the installer archive the founder signs, so the chain is: the founder's release key -> these installer files
#    -> the build key -> the images. After a pull every image on this machine must carry the digest the list names
#    for it. For such a release a list that cannot be read, a signature that cannot be checked, or an image with
#    another digest stops the caller; nothing has been started at that point.
#      EREZAGENT_DEPLOY_BUILD_LIST   a signed build list already on this machine (a machine that cannot reach the
#                                    download address); it is checked exactly like the downloaded one
#      EREZAGENT_DEPLOY_UNSIGNED=1   vendor and test use: a build that was never published (images built on this
#                                    machine, a release candidate); the list is not read and a warning says so
#    Both are read from the environment of the process only, never from .env.
#    A release older than 4.120.0 has no build list; its images are trusted as before (HTTPS from the registry).
#
# 2. COSIGN (optional, on top). When installer/cosign.pub is present and cosign is installed, every image is also
#    verified with `cosign verify --key`. The key is the public half of the COSIGN_PRIVATE_KEY release secret
#    (ci.yml sign-images); nothing in this repository invents a key. A configured key that does not verify an image
#    stops the caller.
#
# Requires: the sourcing script has already defined info() and warn().
# Returns 0 when the images may be used, 1 when they must not be -- the caller decides how to stop (install.sh's
# fail() exits on its own; upgrade.sh pairs this with its own explicit `fail "..."; exit 1`). A rollback keeps
# going with a warning: it returns to images this machine already ran.
# Usage: verify_pulled_images <version> [service...] || fail "..."
##############################################################################

if ! declare -F signed_document_body >/dev/null 2>&1; then
    # shellcheck source=self-update.sh
    source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/self-update.sh"
fi

# The first release whose images are listed in a signed build list.
IMAGE_LIST_FIRST_RELEASE="4.120.0"
# The build public keys (Ed25519), newest first: the keys a build list may be signed with. The same list as
# RELEASE_BUILD_PUBLIC_KEYS in tools/release_manifest.py, verify-image-signatures.ps1 and the web installer's
# image_signatures.py (`py tools/release_manifest.py build-keygen` writes all four; a test keeps them equal).
# BEGIN RELEASE_BUILD_PUBLIC_KEYS
RELEASE_BUILD_PUBLIC_KEYS="
-----BEGIN PUBLIC KEY-----
MCowBQYDK2VwAyEAuVQCE8yXABsKfOA5T8nQJoScyqLmBW9UbHCBW2hb1BE=
-----END PUBLIC KEY-----
"
# END RELEASE_BUILD_PUBLIC_KEYS

# The data gateway image exists from this release on. An older release (a rollback, or a recovery
# onto the release a recovery point was made with) has no such image to verify.
DATA_GATEWAY_FIRST_RELEASE="4.117.0"

# True when the release is older than the floor. Pure bash (no sort -V, which an older macOS sort
# lacks); a value that is not x.y.z is never older.
_vis_release_older_than() {
    local release="$1" floor="$2" r1 r2 r3 n1 n2 n3
    [[ "$release" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || return 1
    IFS=. read -r r1 r2 r3 <<< "$release"
    IFS=. read -r n1 n2 n3 <<< "$floor"
    [ "$((10#$r1))" -ne "$((10#$n1))" ] && { [ "$((10#$r1))" -lt "$((10#$n1))" ]; return; }
    [ "$((10#$r2))" -ne "$((10#$n2))" ] && { [ "$((10#$r2))" -lt "$((10#$n2))" ]; return; }
    [ "$((10#$r3))" -lt "$((10#$n3))" ]
}

# remove_services_newer_than_release <version> -- after going back to an older release, remove the
# container of a service that release's compose file does not name (it would stay behind, idle).
remove_services_newer_than_release() {
    _vis_release_older_than "$1" "$DATA_GATEWAY_FIRST_RELEASE" || return 0
    docker rm -f erezagent_data_gateway >/dev/null 2>&1 || true
}

# _vis_check_build_list VERSION SERVICE...: every image of VERSION that is on this machine carries the digest the
# signed build list of VERSION names for it. Returns 1, after a warning that says what is wrong, when the list
# cannot be read or believed or an image differs.
_vis_check_build_list() {
    local version="$1" registry="ghcr.io/erezrozenbaum" work source status=0 failed=0 checked=0
    local service name repo digests digest found
    shift
    if [ "${EREZAGENT_DEPLOY_UNSIGNED:-}" = "1" ]; then
        warn "The images were NOT checked against the signed build list of v${version}: EREZAGENT_DEPLOY_UNSIGNED=1 is set (vendor and test use, for a build that was not published)."
        return 0
    fi
    if [ -z "$(printf '%s' "$RELEASE_BUILD_PUBLIC_KEYS" | tr -d '[:space:]')" ]; then
        warn "The images of v${version} cannot be checked: this installer folder carries no build key. Download the installer files of v${version} again from ${RELEASE_DOWNLOAD_BASE}/${version}/ and run the same command."
        return 1
    fi
    work="$(mktemp -d)" || { warn "A temporary folder could not be created, so the images were not checked."; return 1; }
    chmod 700 "$work" 2>/dev/null || true
    source="${EREZAGENT_DEPLOY_BUILD_LIST:-${RELEASE_DOWNLOAD_BASE}/${version}/build.json}"
    signed_document_body "$work" build "$source" "$RELEASE_BUILD_PUBLIC_KEYS" || status=$?
    if [ "$status" -eq 0 ] && ! { grep -qF '"format":"erezagent-release-build/1"' "${work}/build.body" && grep -qF "\"version\":\"${version}\"" "${work}/build.body"; }; then
        status=1; echo "the document at ${source} is not the build list of v${version}" > "${work}/why"
    fi
    if [ "$status" -ne 0 ]; then
        warn "The signed build list of v${version} could not be used ($(cat "${work}/why" 2>/dev/null || echo "it could not be read")), so the images were not checked and nothing was started. Check that this machine can reach ${RELEASE_DOWNLOAD_BASE%/releases} and run the same command again; on a machine without access, download build.json from ${RELEASE_DOWNLOAD_BASE}/${version}/ on a computer that has it, copy it here and set EREZAGENT_DEPLOY_BUILD_LIST to its path."
        rm -rf "$work"
        return 1
    fi
    info "Checking the images against the signed build list of v${version}..."
    for service in "$@"; do
        name="$service"
        case "$service" in
            connector_service) name="connector" ;;
            security_service) name="security" ;;
        esac
        repo="${registry}/erezagent-${name}"
        digests="$(docker image inspect --format '{{range .RepoDigests}}{{println .}}{{end}}' "${repo}:${version}" 2>/dev/null)" || digests=""
        if [ -z "$digests" ] && ! docker image inspect "${repo}:${version}" >/dev/null 2>&1; then
            # Not downloaded on this machine (a service this installation does not run), so nothing starts from it.
            continue
        fi
        found=0
        while IFS= read -r digest; do
            digest="${digest%$'\r'}"
            case "$digest" in
                "${repo}@sha256:"*)
                    if grep -qF "\"${repo}:${version}@${digest#*@}\"" "${work}/build.body"; then found=1; fi
                    ;;
            esac
        done <<< "$digests"
        if [ "$found" -eq 1 ]; then
            info "  matches the build list: ${repo}:${version}"
            checked=$((checked + 1))
        else
            warn "  DOES NOT match the build list: ${repo}:${version}. The image on this machine is not the one that was built for v${version}; it may have been replaced."
            failed=1
        fi
    done
    rm -rf "$work"
    if [ "$failed" -eq 0 ] && [ "$checked" -eq 0 ]; then
        warn "No image of v${version} was found on this machine, so nothing could be checked."
        return 1
    fi
    return "$failed"
}

verify_pulled_images() {
    local version="$1"
    shift
    local services=("$@")
    if [ "${#services[@]}" -eq 0 ]; then
        services=(api worker frontend connector_service security_service sandbox-executor doc-renderer)
        _vis_release_older_than "$version" "$DATA_GATEWAY_FIRST_RELEASE" || services+=(data-gateway)
    fi

    local registry="ghcr.io/erezrozenbaum"
    local pubkey listed=0
    pubkey="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/cosign.pub"

    if ! _vis_release_older_than "$version" "$IMAGE_LIST_FIRST_RELEASE"; then
        _vis_check_build_list "$version" "${services[@]}" || return 1
        listed=1
    fi

    # cosign is an additional check. Without a published key or without cosign there is nothing more to do when
    # the build list was checked; for a release that has no build list it must never pass silently (docs/100
    # defect I2): a loud warning every time, and the recovery path still checks the digests the point recorded.
    if [ ! -f "$pubkey" ]; then
        [ "$listed" -eq 1 ] || warn "The images were NOT verified: v${version} was published before releases carried a signed build list, so its images are trusted only because they come over HTTPS from ghcr.io/erezrozenbaum."
        return 0
    fi
    if ! command -v cosign >/dev/null 2>&1; then
        [ "$listed" -eq 1 ] || warn "Image signatures were NOT verified: cosign is not installed. Install cosign (https://docs.sigstore.dev/cosign/installation/) to verify image provenance before trusting a pulled image."
        return 0
    fi

    info "Verifying image signatures against ${pubkey}..."
    local failed=0
    for service in "${services[@]}"; do
        # Compose service names differ from image names for these two.
        local name="$service"
        case "$service" in
            connector_service) name="connector" ;;
            security_service) name="security" ;;
        esac
        local image="${registry}/erezagent-${name}:${version}"
        if cosign verify --key "$pubkey" "$image" >/dev/null 2>&1; then
            info "  signature OK: ${image}"
        else
            warn "  signature FAILED: ${image}"
            failed=1
        fi
    done

    if [ "$failed" -ne 0 ]; then
        return 1
    fi
    return 0
}
