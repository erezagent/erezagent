#!/usr/bin/env bash
##############################################################################
# Keep the vault volume's mount path in docker-compose.yml in step with the
# release that is about to run.
#
# Releases from 4.98.0 mount the volume `vaultdata` at /vault. Earlier releases
# mount it at the path their old name implied and cannot find their data at
# /vault. The volume itself is never touched, only the mount path in the compose
# file, so an upgrade or a rollback finds every file where its release looks.
#
#   align_vault_mount <compose-file> <release>
#
# A release that is not a plain x.y.z (for example "latest") is treated as new.
# Also warns about an override file or an .env path that names the old mount,
# because those are the customer's own files and are never rewritten.
#
# Requires: info() and warn() from the sourcing script.
##############################################################################

VAULT_MOUNT_RELEASE="4.98.0"
VAULT_MOUNT_NEW="vaultdata:/vault"
VAULT_MOUNT_OLD="vaultdata:/obsidian-vault"

# True when the release is older than VAULT_MOUNT_RELEASE. Pure bash (no sort -V, which an older macOS sort lacks).
_vault_mount_wants_old() {
    local release="$1" r1 r2 r3 n1 n2 n3
    [[ "$release" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || return 1
    IFS=. read -r r1 r2 r3 <<< "$release"
    IFS=. read -r n1 n2 n3 <<< "$VAULT_MOUNT_RELEASE"
    [ "$((10#$r1))" -ne "$((10#$n1))" ] && { [ "$((10#$r1))" -lt "$((10#$n1))" ]; return; }
    [ "$((10#$r2))" -ne "$((10#$n2))" ] && { [ "$((10#$r2))" -lt "$((10#$n2))" ]; return; }
    [ "$((10#$r3))" -lt "$((10#$n3))" ]
}

align_vault_mount() {
    local compose_file="${1:-docker-compose.yml}" release="${2:-}"
    [ -f "$compose_file" ] || return 0

    local from to
    if _vault_mount_wants_old "$release"; then
        from="$VAULT_MOUNT_NEW"; to="$VAULT_MOUNT_OLD"
    else
        from="$VAULT_MOUNT_OLD"; to="$VAULT_MOUNT_NEW"
    fi

    if grep -q "$from" "$compose_file"; then
        local tmp="${compose_file}.vault-mount.tmp"
        sed "s#${from}#${to}#g" "$compose_file" > "$tmp" && mv "$tmp" "$compose_file"
        info "Set the vault mount in ${compose_file} for v${release}: ${to}"
    fi

    if ! _vault_mount_wants_old "$release"; then
        if [ -f docker-compose.override.yml ] && grep -q ':/obsidian-vault' docker-compose.override.yml; then
            warn "docker-compose.override.yml still mounts a folder at the old vault path; change it to /vault, or the application will not see those files."
        fi
        if [ -f .env ] && grep -Eq '^OBSIDIAN_VAULT_PATH=' .env \
            && ! grep -Eq '^OBSIDIAN_VAULT_PATH=/obsidian-vault[[:space:]]*$' .env; then
            warn ".env sets a custom vault path that this release ignores; the vault is mounted at /vault."
        fi
    fi
}
