#!/usr/bin/env bash
##############################################################################
# install-state.sh -- the install-state mirror (docs/100 5.2, defect B8).
#
# The application cannot see the host files that decide how this installation runs:
# docker-compose.override.yml, the infrastructure/ files an operator edited, VERSION.
# The install, upgrade and rollback scripts therefore keep a copy in ./install-state,
# which docker-compose.yml mounts read-only into the api and the worker at
# /install-state. Every recovery point carries it, so a replacement machine can see
# what the lost one was running.
#
#   ./install-state/VERSION                     the installed release
#   ./install-state/EREZAGENT_VERSION           the image tag docker compose starts (from .env)
#   ./install-state/docker-compose.override.yml when the host has one
#   ./install-state/infrastructure/**           the host's infrastructure tree
#   ./install-state/images-manifest.json        what the release ships (versions, digests)
#
# Never copied: .env or any other file with a secret. Only the names above are read. A compose override can carry
# tokens in its `environment:`, `labels:`, `args:` (build arguments), `command:`, `entrypoint:` and healthcheck
# `test:` entries (and in top-level `x-` extension blocks), so the mirrored copy keeps the keys and replaces every
# value with <redacted>, including the lines of a multi-line (| or >) value (recovery needs the structure, not the
# values; the original stays untouched on the host).
#
# infrastructure/: a file whose content is one that a release shipped (its sha256 is listed in
# infrastructure-known-hashes.txt next to this script) holds no secret and is copied as it is. Any other file is an
# operator's own edit (an extra Caddy site, a Grafana contact point with a webhook): it is copied with every
# secret-looking value replaced by <redacted> (a key named like a password, token, secret, key or webhook, a bcrypt
# hash, the user:password of a URL), and infrastructure/REDACTED-FILES.txt names those files.
#
# The folder is readable by the application user of the api container (a different account from the person who
# runs the installer, so owner-only modes would make the mirror unreadable and every recovery point would lack it).
# That is why it is not 0700/0600: nothing secret is written into it.
#
# The folder is a bind mount: it is updated in place (never replaced as a whole), so a
# running container keeps seeing it. Never fatal: a failure here is a warning, because
# the mirror is a record, not something the installation runs on.
#
# Requires: the sourcing script defines info() and warn().
# Usage: write_install_state_mirror [installer-dir] [version]
##############################################################################

write_install_state_mirror() {
    local installer_dir="${1:-}" version="${2:-}" target="install-state" manifest="" tmp
    if [ -z "$version" ]; then
        version="$(grep -E '^EREZAGENT_VERSION=' .env 2>/dev/null | tail -n 1 | cut -d= -f2- | tr -d '\r"[:space:]' || true)"
    fi
    mkdir -p "$target" || { warn "The install-state folder could not be created (continuing)."; return 0; }
    chmod 755 "$target" 2>/dev/null || true

    _install_state_put_text "$target/VERSION" "$(cat VERSION 2>/dev/null || true)"
    _install_state_put_text "$target/EREZAGENT_VERSION" "${version}"

    if [ -f docker-compose.override.yml ]; then
        tmp="$(mktemp "$target/.override.XXXXXX" 2>/dev/null)" || tmp=""
        if [ -n "$tmp" ] && redact_compose_environment docker-compose.override.yml > "$tmp" && mv -f "$tmp" "$target/docker-compose.override.yml"; then
            chmod 644 "$target/docker-compose.override.yml" 2>/dev/null || true
        else
            [ -z "$tmp" ] || rm -f "$tmp"
            warn "docker-compose.override.yml could not be copied to $target (continuing)."
        fi
    else
        rm -f "$target/docker-compose.override.yml"
    fi

    if [ -d infrastructure ]; then
        rm -rf "${target:?}/infrastructure"
        if _install_state_copy_infrastructure "$target/infrastructure"; then
            chmod -R a+rX "$target/infrastructure" 2>/dev/null || true
        else
            warn "The infrastructure folder could not be copied to $target (continuing)."
        fi
    fi

    for manifest in "${installer_dir:+$installer_dir/}images-manifest.json" "installer/images-manifest.json" "images-manifest.json"; do
        if [ -f "$manifest" ]; then
            tmp="$(mktemp "$target/.manifest.XXXXXX" 2>/dev/null)" || tmp=""
            if [ -n "$tmp" ] && cp "$manifest" "$tmp" && mv -f "$tmp" "$target/images-manifest.json"; then
                chmod 644 "$target/images-manifest.json" 2>/dev/null || true
            else
                [ -z "$tmp" ] || rm -f "$tmp"
            fi
            break
        fi
    done
    info "Install-state mirror updated in ./$target (read-only copy of the host files recovery points need)."
    return 0
}

INSTALL_STATE_HASH_LIST="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/infrastructure-known-hashes.txt"

# redact_compose_environment <file>: prints the file with the value of every secret-bearing compose entry replaced
# by <redacted>, keeping the keys and everything else:
#   environment: / labels: / args:   list form `- KEY=value` and map form `KEY: value` (and a multi-line value)
#   command: / entrypoint: / healthcheck test:   the whole value, or every item of a list
#   top-level x-* extension blocks   every entry
redact_compose_environment() {
    awk '
        function indent(s) { match(s, /^ */); return RLENGTH }
        function keyof(s) { return substr(s, 1, index(s, ":")) }
        BEGIN { skip = -1; hc = -1; mode = ""; kind = 0 }
        {
            line = $0
            blank = (line ~ /^[ \t\r]*$/)
            if (skip >= 0) {
                if (blank || indent(line) > skip) next
                skip = -1
            }
            if (blank) { print line; next }
            ind = indent(line)
            isdash = (line ~ /^[ ]*-([ ]|$)/)
            if (hc >= 0 && ind <= hc) hc = -1
            if (mode != "") {
                if (ind > kind || (isdash && ind == kind)) {
                    if (mode == "env") {
                        if (line ~ /^[ ]*-[ ]+["\047]?[A-Za-z_][A-Za-z0-9_.\/-]*=/) {
                            q = ""
                            if (line ~ /^[ ]*-[ ]+"/) q = "\""
                            else if (line ~ /^[ ]*-[ ]+\047/) q = "\047"
                            line = substr(line, 1, index(line, "=")) "<redacted>" q
                            skip = ind
                        } else if (line ~ /^[ ]*["\047]?[A-Za-z_][A-Za-z0-9_.\/-]*["\047]?:[ ]*[^ #]/) {
                            line = keyof(line) " \"<redacted>\""
                            skip = ind
                        }
                        print line
                        next
                    }
                    if (isdash) {
                        line = substr(line, 1, index(line, "-")) " \"<redacted>\""
                        skip = ind
                        print line
                    }
                    next
                }
                mode = ""
            }
            if (ind == 0 && line ~ /^x-[^:]*:/) {
                if (line ~ /^x-[^:]*:[ ]*(&[^ ]+[ ]*)?(#.*)?$/) { mode = "env"; kind = 0 }
                else line = keyof(line) " {}"
            } else if (line ~ /^[ ]*(environment|labels|args):[ ]*(&[^ ]+[ ]*)?(#.*)?$/) {
                mode = "env"; kind = ind
            } else if (line ~ /^[ ]*(environment|labels|args):[ ]*[^ #]/) {
                line = keyof(line) " {}"
            } else if (line ~ /^[ ]*(command|entrypoint):/ || (hc >= 0 && ind > hc && line ~ /^[ ]*test:/)) {
                rest = substr(line, index(line, ":") + 1)
                if (rest ~ /^[ ]*(#.*)?$/) { mode = "seq"; kind = ind }
                else {
                    line = keyof(line) " \"<redacted>\""
                    if (rest ~ /^[ ]*[|>]/) skip = ind
                }
            } else if (line ~ /^[ ]*healthcheck:/) {
                hc = ind
            }
            print line
        }
    ' "$1"
}

# _install_state_redact_text <file>: prints the file with every secret-looking value replaced by <redacted>. Used for
# an infrastructure file that is not one a release shipped. A line whose key names a password, token, secret,
# key, credential, authorization or webhook keeps the key and loses the rest; a bcrypt hash and the user:password of
# a URL are replaced wherever they appear.
_install_state_redact_text() {
    awk '
        {
            line = $0
            gsub(/\$2[abxy]\$[0-9][0-9]\$[A-Za-z0-9.\/]+/, "<redacted>", line)
            while (match(line, /:\/\/[^\/@ \t"\047]+:[^\/@ \t"\047]+@/)) {
                line = substr(line, 1, RSTART + 2) "<redacted>@" substr(line, RSTART + RLENGTH)
            }
            lower = tolower(line)
            if (match(lower, /(pass(word|wd|phrase)|secret|token|api[_-]?key|private[_-]?key|credential|authorization|bearer|basic_?auth|webhook|signing[_-]?key|salt)[a-z0-9_.-]*/)) {
                keyend = RSTART + RLENGTH - 1
                tail = substr(line, keyend + 1)
                if (match(tail, /[:= \t]/) && tail !~ /^[ \t]*$/) {
                    line = substr(line, 1, keyend + RSTART) " <redacted>"
                }
            }
            print line
        }
    ' "$1"
}

# _install_state_sha256 <file>: the sha256 of the file with carriage returns removed (the form the known-hashes
# list uses); prints nothing when no sha256 tool exists.
_install_state_sha256() {
    local out=""
    if command -v sha256sum >/dev/null 2>&1; then
        out="$(tr -d '\r' < "$1" | sha256sum 2>/dev/null)" || out=""
    elif command -v shasum >/dev/null 2>&1; then
        out="$(tr -d '\r' < "$1" | shasum -a 256 2>/dev/null)" || out=""
    elif command -v openssl >/dev/null 2>&1; then
        out="$(tr -d '\r' < "$1" | openssl dgst -sha256 -r 2>/dev/null)" || out=""
    fi
    printf '%s' "${out%% *}"
}

# _install_state_copy_infrastructure <destination>: copies ./infrastructure (regular files only, no links) to the
# destination. A file whose content a release shipped is copied as it is; any other file is copied with its secret
# looking values redacted, and REDACTED-FILES.txt lists those files. A file whose hash cannot be computed counts as
# not shipped.
_install_state_copy_infrastructure() {
    local dest="$1" file rel hash redacted="" tmp
    mkdir -p "$dest" || return 1
    while IFS= read -r file; do
        [ -n "$file" ] || continue
        rel="${file#infrastructure/}"
        mkdir -p "$dest/$(dirname "$rel")" || return 1
        hash="$(_install_state_sha256 "$file")"
        if [ -n "$hash" ] && [ -f "$INSTALL_STATE_HASH_LIST" ] \
            && tr -d '\r' < "$INSTALL_STATE_HASH_LIST" | grep -xF -- "${hash}  ${rel}" >/dev/null; then
            cp "$file" "$dest/$rel" || return 1
        else
            tmp="$dest/$rel.redact.$$"
            if _install_state_redact_text "$file" > "$tmp" && mv -f "$tmp" "$dest/$rel"; then
                redacted="${redacted}${rel}
"
            else
                rm -f "$tmp"
                return 1
            fi
        fi
    done < <(find infrastructure -type f ! -type l 2>/dev/null | LC_ALL=C sort)
    if [ -n "$redacted" ]; then
        {
            echo "These files differ from the content any release shipped (an operator's own edit). They were copied"
            echo "with secret-looking values replaced by <redacted>; the original files on the host are untouched."
            printf '%s' "$redacted"
        } > "$dest/REDACTED-FILES.txt"
    fi
    return 0
}

_install_state_put_text() {
    local path="$1" text="$2" tmp
    tmp="$(mktemp "${path%/*}/.state.XXXXXX" 2>/dev/null)" || return 0
    printf '%s\n' "$text" > "$tmp" && mv -f "$tmp" "$path" || { rm -f "$tmp"; return 0; }
    chmod 644 "$path" 2>/dev/null || true
}
