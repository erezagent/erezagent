#!/usr/bin/env bash
# brand.sh -- the product name the installer shows, read from an optional brand.env.
#
# A partner package can place a file named brand.env in the release folder (beside install.sh, install.ps1 and
# docker-compose.yml) or in its installer folder to show its own product name in the installer's messages:
#
#   BRAND_NAME=Acme Operations
#   BRAND_SHORT_NAME=Acme
#
# Only the text people read changes. Technical names stay as they are: the WSL distribution, /opt/erezagent, the
# Docker project and volume names, the .env keys, the service and file names, the download address and the signing
# names.
#
# The file is read as plain text, line by line, and is never sourced or evaluated: a line is KEY=value, '#' starts a
# comment line, surrounding quotes are removed. A value is at most 40 characters of letters, digits, spaces and
# . _ + & - (starting with a letter or digit); any other value is ignored with one warning and the default is kept.
# Unknown keys are ignored. A file larger than 4 KB is ignored. The PowerShell twin is brand.ps1 and the web
# installer's is web_installer/backend/brand.py; the three accept exactly the same files (a test keeps them equal).
#
# Sourcing this file sets BRAND_NAME and BRAND_SHORT_NAME once (default ErezAgent); a caller that already loaded the
# brand keeps it.

BRAND_DEFAULT_NAME="ErezAgent"
BRAND_FILE_MAX_BYTES=4096
BRAND_VALUE_MAX_CHARS=40

# brand_value_ok VALUE: true for a value the installer may show.
brand_value_ok() {
    local value="$1" LC_ALL=C re='^[A-Za-z0-9][A-Za-z0-9 ._+&-]*$'
    [ "${#value}" -ge 1 ] && [ "${#value}" -le "$BRAND_VALUE_MAX_CHARS" ] || return 1
    [[ "$value" =~ $re ]]
}

# brand_read_file FILE: sets BRAND_NAME / BRAND_SHORT_NAME from FILE; prints a warning for each value it ignores.
brand_read_file() {
    local file="$1" line key value size name="" short=""
    size="$(wc -c < "$file" 2>/dev/null | tr -d '[:space:]')"
    if [ -z "$size" ] || [ "$size" -gt "$BRAND_FILE_MAX_BYTES" ]; then
        echo "  [WARN] ${file} is larger than 4 KB or cannot be read, so the installer keeps its own product name." >&2
        return 0
    fi
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$'\r'}"
        line="${line#$'\xef\xbb\xbf'}"
        line="${line#"${line%%[![:space:]]*}"}"
        case "$line" in ''|'#'*) continue ;; esac
        case "$line" in *=*) ;; *) continue ;; esac
        key="${line%%=*}"
        key="${key%"${key##*[![:space:]]}"}"
        value="${line#*=}"
        value="${value#"${value%%[![:space:]]*}"}"
        value="${value%"${value##*[![:space:]]}"}"
        if [ "${#value}" -ge 2 ]; then
            case "$value" in
                \"*\") value="${value:1:${#value}-2}" ;;
                \'*\') value="${value:1:${#value}-2}" ;;
            esac
        fi
        case "$key" in
            BRAND_NAME|BRAND_SHORT_NAME) ;;
            *) continue ;;
        esac
        if ! brand_value_ok "$value"; then
            echo "  [WARN] ${key} in ${file} is not used: use at most ${BRAND_VALUE_MAX_CHARS} letters, digits, spaces and . _ + & - characters." >&2
            continue
        fi
        if [ "$key" = "BRAND_NAME" ]; then name="$value"; else short="$value"; fi
    done < "$file"
    [ -n "$name" ] && BRAND_NAME="$name"
    if [ -n "$short" ]; then BRAND_SHORT_NAME="$short"; elif [ -n "$name" ]; then BRAND_SHORT_NAME="$name"; fi
    return 0
}

# brand_load DIR...: the first brand.env found in the folders given, in order; the default name otherwise.
brand_load() {
    local dir
    BRAND_NAME="$BRAND_DEFAULT_NAME"
    BRAND_SHORT_NAME="$BRAND_DEFAULT_NAME"
    BRAND_FILE=""
    for dir in "$@"; do
        if [ -n "$dir" ] && [ -f "${dir}/brand.env" ] && [ ! -L "${dir}/brand.env" ]; then
            BRAND_FILE="${dir}/brand.env"
            brand_read_file "$BRAND_FILE"
            break
        fi
    done
    BRAND_LOADED=1
}

if [ -z "${BRAND_LOADED:-}" ]; then
    _brand_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
    _brand_parent="$(dirname "$_brand_here")"
    # This file is in <release>/lib (beside the release's install.sh) or in <release>/installer/lib: brand.env beside
    # the installer first, then, for installer/lib only, in the release folder above it. Never above the release.
    if [ "$(basename "$_brand_parent")" = "installer" ]; then
        brand_load "$_brand_parent" "$(dirname "$_brand_parent")"
    else
        brand_load "$_brand_parent"
    fi
    unset _brand_here _brand_parent
fi
