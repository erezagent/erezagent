#!/usr/bin/env bash
##############################################################################
# legal-acceptance.sh -- the License Agreement is accepted before an installation or a recovery changes anything.
#
# The person installing reads the agreement (a link to the published document of that version) and types yes; the
# acceptance is recorded in .env, and the application keeps it as the installation's acceptance record when it first
# starts:
#   EREZAGENT_EULA_ACCEPTED_VERSION   the agreement version (installer/legal-versions.json, "eula")
#   EREZAGENT_EULA_ACCEPTED_SHA256    the fingerprint of that version's text (legal-versions.json, "sha256"."eula")
#   EREZAGENT_EULA_ACCEPTED_AT        UTC, 2026-12-27T10:00:00Z
#   EREZAGENT_EULA_ACCEPTED_BY        the name as typed, written as a .env value (see legal_env_quote)
#   EREZAGENT_EULA_ACCEPTED_CHANNEL   installer | recover | unattended_provider
#
# legal_eula_version                print the current agreement version (legal-versions.json beside the installer, or in
#                                   installer/ of the release); nothing when the file is missing or unreadable
# legal_eula_sha256                 print the fingerprint of the current version's text; nothing when it is not known
# legal_eula_url [version]          print the address of the published agreement of that version
# legal_accepted_name <text>        print the name as it is written to .env: control, format, private-use, surrogate,
#                                   line and paragraph separator characters left out (Unicode categories Cc, Cf, Cs,
#                                   Co, Zl, Zp), every run of spaces made one space, trimmed, at most 120 characters --
#                                   counted as characters in any locale, never cutting a character in half. Every other
#                                   character is kept, quotes and $ among them.
# legal_env_quote <value>           print the value as a .env value that docker compose, bash and python-dotenv read
#                                   back as the value itself:
#                                     1. letters, digits and _ . : @ + / , - only: as it is;
#                                     2. with a ` and no ': in single quotes, as it is;
#                                     3. with a ` and a ': each ` becomes ' (compose keeps the backslash of \` in
#                                        double quotes), then 4.;
#                                     4. otherwise in double quotes with \ " $ written as \\ \" \$.
# legal_env_unquote <value>         the reverse: a bare value as it is, a single-quoted one literally, a double-quoted
#                                   one with \\ \" \$ (and \` of an earlier file) undone
# legal_acceptance_obtain <kind>    kind: install | recover. Sets LEGAL_ACCEPTED_{VERSION,SHA256,AT,BY,CHANNEL} once, from
#     1. the .env of this folder when it already records the current version (nothing is asked or rewritten),
#     2. the hand-over of this installer's own earlier step (EREZAGENT_EULA_HANDOVER_{VERSION,AT,BY,CHANNEL}): install.ps1
#        on Windows, or this script before it continued with sudo. Accepted only when install.sh says the hand-over
#        is its own (LEGAL_HANDOVER_TRUSTED=1: --sudo-session, or the Windows installer inside WSL), for the current
#        version, at a time that is not in the future; after sudo also not older than one day,
#     3. --accept-eula with --accepted-by (LEGAL_FLAG_ACCEPT=1, LEGAL_FLAG_BY): channel unattended_provider,
#     4. the person typing yes here: channel installer (or recover).
#   Without 1 to 3 and with no one to ask (LEGAL_INTERACTIVE != 1): [FAIL] and exit 2, nothing changed. A hand-over that
#   cannot be used is refused the same way.
# legal_acceptance_record <file>    write the five keys into the .env (nothing when 1. applied)
#
# Requires set_env_value (ensure-env-keys.sh); BRAND_NAME from brand.sh. bash 3.2 compatible.
##############################################################################

LEGAL_EULA_BASE_URL="https://erezagent.com/docs/eula/"
LEGAL_ACCEPTED_VERSION=""
LEGAL_ACCEPTED_SHA256=""
LEGAL_ACCEPTED_AT=""
LEGAL_ACCEPTED_BY=""
LEGAL_ACCEPTED_CHANNEL=""
LEGAL_ACCEPTED_KEPT=0
LEGAL_FLAG_ACCEPT="${LEGAL_FLAG_ACCEPT:-0}"
LEGAL_FLAG_BY="${LEGAL_FLAG_BY:-}"
LEGAL_HANDOVER_TRUSTED="${LEGAL_HANDOVER_TRUSTED:-0}"
LEGAL_HANDOVER_SOURCE="${LEGAL_HANDOVER_SOURCE:-}"

_legal_lib_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Characters left out of a name (Cc, Cf, Cs, Co, Zl, Zp), as inclusive code point ranges. The same table is in
# legal-acceptance.ps1; a test compares both with Python's unicodedata.
LEGAL_NAME_DROPPED="0 31 127 159 173 173 1536 1541 1564 1564 1757 1757 1807 1807 2192 2193 2274 2274 6158 6158 8203 8207 8232 8238 8288 8292 8294 8303 55296 63743 65279 65279 65529 65531 69821 69821 69837 69837 78896 78911 113824 113827 119155 119162 917505 917505 917536 917631 983040 1048573 1048576 1114109"
# Spaces (Zs): a run of them becomes one space.
LEGAL_NAME_SPACES="32 32 160 160 5760 5760 8192 8202 8239 8239 8287 8287 12288 12288"

_legal_fail() {
    echo ""
    echo "[FAIL]  $*"
    exit 2
}

_legal_versions_file() {
    local candidate
    for candidate in "${_legal_lib_dir}/../legal-versions.json" "${_legal_lib_dir}/../installer/legal-versions.json"; do
        if [ -f "$candidate" ]; then printf '%s' "$candidate"; return 0; fi
    done
    return 0
}

legal_eula_version() {
    local file version=""
    file="$(_legal_versions_file)"
    [ -n "$file" ] || return 0
    version="$(sed -n 's/^[[:space:]]*"eula":[[:space:]]*"\([0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\)".*/\1/p' "$file" | head -n 1)"
    printf '%s' "$version"
}

legal_eula_sha256() {
    local file sha=""
    file="$(_legal_versions_file)"
    [ -n "$file" ] || return 0
    sha="$(LC_ALL=C sed -n 's/^[[:space:]]*"eula":[[:space:]]*"\([0-9a-f]\{64\}\)".*/\1/p' "$file" | head -n 1)"
    printf '%s' "$sha"
}

legal_eula_url() {
    local version="${1:-}"
    [ -n "$version" ] || version="$(legal_eula_version)"
    if [ -n "$version" ]; then printf '%s%s/' "$LEGAL_EULA_BASE_URL" "$version"; else printf '%s' "$LEGAL_EULA_BASE_URL"; fi
}

_legal_in_ranges() {
    local cp="$1" low high
    set -- $2
    while [ "$#" -ge 2 ]; do
        low="$1"; high="$2"; shift 2
        if [ "$cp" -lt "$low" ]; then return 1; fi
        if [ "$cp" -le "$high" ]; then return 0; fi
    done
    return 1
}

# Sets _LEGAL_BYTE to the value of one byte (no subshell: this runs for every byte of a name).
_legal_byte() {
    printf -v _LEGAL_BYTE '%d' "'$1"
    if [ "$_LEGAL_BYTE" -lt 0 ]; then _LEGAL_BYTE=$((_LEGAL_BYTE + 256)); fi
}

# Runs with LC_ALL=C, so ${#text} and ${text:i:1} count bytes; UTF-8 is decoded here, and a byte that is not part of
# a valid sequence is left out (the result is always valid UTF-8). At most the first 16384 bytes are read.
_legal_clean_name_bytes() {
    local text="$1" length index=0 byte next need step cp sequence out="" count=0 pending=0 valid
    length=${#text}
    if [ "$length" -gt 16384 ]; then length=16384; fi
    while [ "$index" -lt "$length" ] && [ "$count" -lt 120 ]; do
        sequence="${text:index:1}"
        _legal_byte "$sequence"
        byte=$_LEGAL_BYTE
        if [ "$byte" -lt 128 ]; then need=0; cp=$byte
        elif [ "$byte" -ge 194 ] && [ "$byte" -le 223 ]; then need=1; cp=$((byte & 31))
        elif [ "$byte" -ge 224 ] && [ "$byte" -le 239 ]; then need=2; cp=$((byte & 15))
        elif [ "$byte" -ge 240 ] && [ "$byte" -le 244 ]; then need=3; cp=$((byte & 7))
        else index=$((index + 1)); continue
        fi
        valid=1
        step=1
        while [ "$step" -le "$need" ]; do
            if [ $((index + step)) -ge "$length" ]; then valid=0; break; fi
            _legal_byte "${text:index+step:1}"
            next=$_LEGAL_BYTE
            if [ "$next" -lt 128 ] || [ "$next" -gt 191 ]; then valid=0; break; fi
            cp=$(((cp << 6) | (next & 63)))
            sequence="${sequence}${text:index+step:1}"
            step=$((step + 1))
        done
        if [ "$valid" = "1" ]; then
            if [ "$need" = "2" ] && [ "$cp" -lt 2048 ]; then valid=0; fi
            if [ "$need" = "3" ] && { [ "$cp" -lt 65536 ] || [ "$cp" -gt 1114111 ]; }; then valid=0; fi
        fi
        if [ "$valid" != "1" ]; then index=$((index + 1)); continue; fi
        index=$((index + 1 + need))
        if _legal_in_ranges "$cp" "$LEGAL_NAME_DROPPED"; then continue; fi
        if _legal_in_ranges "$cp" "$LEGAL_NAME_SPACES"; then
            if [ -n "$out" ]; then pending=1; fi
            continue
        fi
        if [ "$pending" = "1" ]; then
            out="${out} "
            count=$((count + 1))
            pending=0
            if [ "$count" -ge 120 ]; then break; fi
        fi
        out="${out}${sequence}"
        count=$((count + 1))
    done
    out="${out% }"
    printf '%s' "$out"
}

legal_accepted_name() {
    (
        export LC_ALL=C
        _legal_clean_name_bytes "${1:-}"
    )
}

legal_env_quote() {
    (
        export LC_ALL=C
        value="${1:-}"
        if [[ "$value" =~ ^[A-Za-z0-9_.:@+/,-]+$ ]]; then printf '%s' "$value"; exit 0; fi
        case "$value" in
            *'`'*)
                case "$value" in
                    *"'"*) value="$(printf '%s' "$value" | tr '`' "'")" ;;
                    *) printf "'%s'" "$value"; exit 0 ;;
                esac
                ;;
        esac
        printf '"%s"' "$(printf '%s' "$value" | sed -e 's/[\\"$]/\\&/g')"
    )
}

legal_env_unquote() {
    local value="${1:-}" inner
    if [ "${#value}" -ge 2 ] && [ "${value:0:1}" = "'" ] && [ "${value: -1}" = "'" ]; then
        printf '%s' "${value:1:${#value}-2}"
        return 0
    fi
    if [ "${#value}" -ge 2 ] && [ "${value:0:1}" = '"' ] && [ "${value: -1}" = '"' ]; then
        inner="${value:1:${#value}-2}"
        printf '%s' "$inner" | LC_ALL=C sed -e 's/\\\([\\"$`]\)/\1/g'
        return 0
    fi
    printf '%s' "$value"
}

_legal_env_value() {
    local file="$1" key="$2" line
    [ -f "$file" ] || return 0
    line="$(LC_ALL=C grep -E "^${key}=" "$file" 2>/dev/null | tail -n 1)" || line=""
    line="${line#*=}"
    line="${line%$'\r'}"
    legal_env_unquote "$line"
}

_legal_now() { date -u +%Y-%m-%dT%H:%M:%SZ; }

# Seconds since 1970 of a UTC time written 2026-12-27T10:00:00Z (computed here: date options differ between systems).
_legal_epoch() {
    local value="$1" y m d hh mm ss era yoe doy doe
    [[ "$value" =~ ^([0-9]{4})-([0-9]{2})-([0-9]{2})T([0-9]{2}):([0-9]{2}):([0-9]{2})Z$ ]] || return 1
    y=$((10#${BASH_REMATCH[1]})); m=$((10#${BASH_REMATCH[2]})); d=$((10#${BASH_REMATCH[3]}))
    hh=$((10#${BASH_REMATCH[4]})); mm=$((10#${BASH_REMATCH[5]})); ss=$((10#${BASH_REMATCH[6]}))
    if [ "$m" -lt 1 ] || [ "$m" -gt 12 ] || [ "$d" -lt 1 ] || [ "$d" -gt 31 ] || [ "$hh" -gt 23 ] || [ "$mm" -gt 59 ] || [ "$ss" -gt 59 ]; then return 1; fi
    if [ "$m" -le 2 ]; then y=$((y - 1)); fi
    era=$((y / 400)); yoe=$((y - era * 400))
    if [ "$m" -gt 2 ]; then doy=$(((153 * (m - 3) + 2) / 5 + d - 1)); else doy=$(((153 * (m + 9) + 2) / 5 + d - 1)); fi
    doe=$((yoe * 365 + yoe / 4 - yoe / 100 + doy))
    printf '%s' $(((era * 146097 + doe - 719468) * 86400 + hh * 3600 + mm * 60 + ss))
}

legal_acceptance_obtain() {
    local kind="${1:-install}" current sha name answer channel tries handed_version at_epoch now_epoch
    [ -z "$LEGAL_ACCEPTED_VERSION" ] || return 0
    current="$(legal_eula_version)"
    sha="$(legal_eula_sha256)"
    { [ -n "$current" ] && [ -n "$sha" ]; } || _legal_fail "This release folder is missing legal-versions.json, so the License Agreement version is not known. Download the release again. Nothing was changed."

    # 1. This folder's .env already records the current version (a run again after an interruption).
    if [ "$kind" = "install" ] && [ -f .env ] && [ "$(_legal_env_value .env EREZAGENT_EULA_ACCEPTED_VERSION)" = "$current" ] \
        && [ "${LEGAL_FLAG_ACCEPT}" != "1" ] && [ -z "${EREZAGENT_EULA_HANDOVER_VERSION:-}" ]; then
        LEGAL_ACCEPTED_VERSION="$current"
        LEGAL_ACCEPTED_SHA256="$sha"
        LEGAL_ACCEPTED_KEPT=1
        return 0
    fi

    # 2. Accepted in this installer's earlier step (install.ps1 on Windows, or before sudo), handed over.
    if [ -n "${EREZAGENT_EULA_HANDOVER_VERSION:-}" ]; then
        handed_version="${EREZAGENT_EULA_HANDOVER_VERSION}"
        name="$(legal_accepted_name "${EREZAGENT_EULA_HANDOVER_BY:-}")"
        channel="${EREZAGENT_EULA_HANDOVER_CHANNEL:-}"
        answer="${EREZAGENT_EULA_HANDOVER_AT:-}"
        unset EREZAGENT_EULA_HANDOVER_VERSION EREZAGENT_EULA_HANDOVER_BY EREZAGENT_EULA_HANDOVER_CHANNEL EREZAGENT_EULA_HANDOVER_AT
        if [ "${LEGAL_HANDOVER_TRUSTED}" != "1" ]; then
            _legal_fail "An acceptance of the License Agreement can only be handed over by the installer itself. Run the installer again without the EREZAGENT_EULA_HANDOVER settings to accept it. Nothing was changed."
        fi
        if [ "$handed_version" != "$current" ]; then
            _legal_fail "The License Agreement accepted before (version ${handed_version}) is not the version of this release (${current}). Run the installer again to accept the current version. Nothing was changed."
        fi
        case "$channel" in installer|recover|unattended_provider) ;; *) channel="" ;; esac
        at_epoch="$(_legal_epoch "$answer")" || at_epoch=""
        if [ -z "$name" ] || [ -z "$channel" ] || [ -z "$at_epoch" ]; then
            _legal_fail "The License Agreement acceptance handed over by the installer is incomplete. Run the installer again to accept it. Nothing was changed."
        fi
        now_epoch="$(date -u +%s)"
        if [ "$at_epoch" -gt $((now_epoch + 300)) ]; then
            _legal_fail "The time of the License Agreement acceptance (${answer}) is later than the clock of this computer. Check the date and time, then run the installer again. Nothing was changed."
        fi
        if [ "${LEGAL_HANDOVER_SOURCE}" = "sudo" ] && [ "$at_epoch" -lt $((now_epoch - 86400)) ]; then
            _legal_fail "The License Agreement acceptance handed over is older than one day. Run the installer again to accept it. Nothing was changed."
        fi
        LEGAL_ACCEPTED_VERSION="$current"
        LEGAL_ACCEPTED_SHA256="$sha"
        LEGAL_ACCEPTED_AT="$answer"
        LEGAL_ACCEPTED_BY="$name"
        LEGAL_ACCEPTED_CHANNEL="$channel"
        return 0
    fi

    # 3. Unattended: --accept-eula --accepted-by "<name>".
    if [ "${LEGAL_FLAG_ACCEPT}" = "1" ]; then
        name="$(legal_accepted_name "$LEGAL_FLAG_BY")"
        [ -n "$name" ] || _legal_fail "--accept-eula needs --accepted-by \"<name>\": the name of the person or company that accepts the License Agreement. Nothing was changed."
        LEGAL_ACCEPTED_VERSION="$current"
        LEGAL_ACCEPTED_SHA256="$sha"
        LEGAL_ACCEPTED_AT="$(_legal_now)"
        LEGAL_ACCEPTED_BY="$name"
        LEGAL_ACCEPTED_CHANNEL="unattended_provider"
        info "License Agreement version ${current} accepted by ${name} (--accept-eula)."
        return 0
    fi

    # 4. A person answers here.
    if [ "${LEGAL_INTERACTIVE:-0}" != "1" ]; then
        _legal_fail "The License Agreement must be accepted before ${BRAND_NAME} is installed. Read it at $(legal_eula_url "$current") and run the installer again in a terminal to accept it, or add --accept-eula --accepted-by \"<name>\" to accept it for an unattended installation. Nothing was changed."
    fi
    echo ""
    echo "  Before ${BRAND_NAME} is installed, please read the License Agreement (version ${current}):"
    echo "  $(legal_eula_url "$current")"
    echo "  By typing yes you accept it for yourself, or for the organization you install ${BRAND_NAME} for and"
    echo "  on whose behalf you may accept it. Nothing has been changed on this computer yet."
    echo ""
    name=""
    tries=0
    while [ -z "$name" ]; do
        [ "$tries" -lt 3 ] || _legal_fail "No name was given. Nothing was changed."
        tries=$((tries + 1))
        read -rp "  Your name (or your organization's name): " answer || _legal_fail "No answer was given. Nothing was changed."
        name="$(legal_accepted_name "${answer%$'\r'}")"
    done
    read -rp "  Type yes to accept the License Agreement: " answer || answer=""
    answer="${answer%$'\r'}"
    case "$answer" in
        yes|YES|Yes) ;;
        *) _legal_fail "The License Agreement was not accepted, so ${BRAND_NAME} was not installed. Nothing was changed." ;;
    esac
    channel="installer"
    [ "$kind" = "recover" ] && channel="recover"
    LEGAL_ACCEPTED_VERSION="$current"
    LEGAL_ACCEPTED_SHA256="$sha"
    LEGAL_ACCEPTED_AT="$(_legal_now)"
    LEGAL_ACCEPTED_BY="$name"
    LEGAL_ACCEPTED_CHANNEL="$channel"
    return 0
}

legal_acceptance_record() {
    local file="${1:-.env}"
    [ "$LEGAL_ACCEPTED_KEPT" = "1" ] && return 0
    [ -n "$LEGAL_ACCEPTED_VERSION" ] && [ -f "$file" ] || return 0
    set_env_value "$file" EREZAGENT_EULA_ACCEPTED_VERSION "$LEGAL_ACCEPTED_VERSION" || return 1
    set_env_value "$file" EREZAGENT_EULA_ACCEPTED_SHA256 "$LEGAL_ACCEPTED_SHA256" || return 1
    set_env_value "$file" EREZAGENT_EULA_ACCEPTED_AT "$LEGAL_ACCEPTED_AT" || return 1
    set_env_value "$file" EREZAGENT_EULA_ACCEPTED_BY "$(legal_env_quote "$LEGAL_ACCEPTED_BY")" || return 1
    set_env_value "$file" EREZAGENT_EULA_ACCEPTED_CHANNEL "$LEGAL_ACCEPTED_CHANNEL" || return 1
}
