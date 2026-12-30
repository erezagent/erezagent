#!/usr/bin/env bash
# self-update.sh -- keep the installer folder as new as the version being installed, and
# read which version is really running. Sourced by upgrade.sh; the PowerShell twin is
# self-update.ps1.
#
# Two ways an upgrade used to report success while the old version kept running:
#
# 1. The installer folder was older than the version being installed (a copy kept from an
#    earlier install): the old script did not know about steps added since.
#    installer_self_update compares the script's own version with the target version and,
#    when it is older, downloads the installer archive of that release from the vendor's
#    download address, checked against the SHA-256 of the release manifest the founder signed
#    (v4.120.0; the signature is checked with the release keys below), keeps what it replaces
#    in installer.backup-<timestamp>/ and lets the caller start the new script.
# 2. The VERSION file was treated as the truth about what runs. It only records what the
#    last upgrade wrote. api_reported_version asks the running API instead, and
#    running_version_problem checks the API and every core service after the upgrade.
#
# Nothing here touches .env, docker-compose.override.yml, backups, licences or data.
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/brand.sh"
# shellcheck source=brand.sh
if [ -z "${BRAND_LOADED:-}" ] && [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib

DEPLOY_REPO="erezrozenbaum/ErezAgent-Deploy"
# Where each release keeps its installer archive and its signed manifest (v4.120.0).
RELEASE_DOWNLOAD_BASE="https://downloads.erezagent.com/releases"
# The release public keys (Ed25519), newest first; the same list as RELEASE_PUBLIC_KEYS in
# backend/api/services/signed_release.py and self-update.ps1 (a test keeps them equal).
RELEASE_PUBLIC_KEYS="
-----BEGIN PUBLIC KEY-----
MCowBQYDK2VwAyEAoi0ndegv8m9LQlVzMiCkC4W5s+5FHHksx9B0jA4Ig34=
-----END PUBLIC KEY-----
"
CORE_SERVICES="api worker connector_service security_service frontend"

# semver_cmp A B: prints -1, 0 or 1 for two plain x.y.z versions; 0 when either is not one.
semver_cmp() {
    local re='^([0-9]+)\.([0-9]+)\.([0-9]+)$' i a b
    local -a l r
    if ! [[ "$1" =~ $re ]]; then echo 0; return 0; fi
    l=("${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}" "${BASH_REMATCH[3]}")
    if ! [[ "$2" =~ $re ]]; then echo 0; return 0; fi
    r=("${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}" "${BASH_REMATCH[3]}")
    for i in 0 1 2; do
        a=$((10#${l[$i]})); b=$((10#${r[$i]}))
        if [ "$a" -lt "$b" ]; then echo -1; return 0; fi
        if [ "$a" -gt "$b" ]; then echo 1; return 0; fi
    done
    echo 0
}

# api_reported_version API_URL: the version the running API reports in /api/health, or
# nothing when it does not answer or the answer is not a plain x.y.z version.
api_reported_version() {
    local body version
    body="$(curl -sf --connect-timeout 3 --max-time 5 "${1}/api/health" 2>/dev/null)" || return 0
    # A flat JSON answer: read with sed, so a host without python3 still knows what runs.
    version="$(printf '%s' "$body" | tr -d '\r\n' | sed -nE 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p')" || return 0
    if [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then echo "$version"; fi
    return 0
}

# service_images_at_version VERSION: prints "yes" when every running core service uses the
# image of this version, "no" when one does not (an image tagged latest, or another version),
# "unknown" when nothing could be read.
service_images_at_version() {
    local service tag seen=0
    for service in $CORE_SERVICES; do
        while IFS= read -r tag; do
            [ -n "$tag" ] || continue
            seen=$((seen + 1))
            if [ "$tag" != "$1" ]; then echo no; return 0; fi
        done < <(_compose_image_versions "$service")
    done
    if [ "$seen" -eq 0 ]; then echo unknown; else echo yes; fi
}

# running_version_problem VERSION API_URL: prints nothing when the API and every core service
# run VERSION, otherwise a sentence that says what runs instead. A version that cannot be
# read is not a problem.
running_version_problem() {
    local version="$1" api_url="$2" reported="" tries=0 service tag
    while [ -z "$reported" ] && [ "$tries" -lt 6 ]; do
        reported="$(api_reported_version "$api_url")"
        [ -n "$reported" ] || sleep 5
        tries=$((tries + 1))
    done
    if [ -n "$reported" ] && [ "$reported" != "$version" ]; then
        echo "The API reports v${reported} although v${version} was started."
        return 0
    fi
    for service in $CORE_SERVICES; do
        while IFS= read -r tag; do
            [ -n "$tag" ] || continue
            if [ "$tag" != "$version" ]; then
                echo "The ${service} service runs an image tagged '${tag}' instead of v${version}."
                return 0
            fi
        done < <(_compose_image_versions "$service")
    done
    return 0
}

# installer_self_update SCRIPT_VERSION TARGET_VERSION INSTALL_ROOT: refreshes the installer
# folder from the release being installed when this script is older than it. Prints "current"
# (nothing to do) or "updated" (files replaced; the caller starts the new script); returns 1
# with a message on stderr when it cannot refresh, and then nothing has been replaced.
# By default the archive comes from RELEASE_DOWNLOAD_BASE/<version>/: the signed manifest
# (manifest.json) is read first and believed only when its signature holds under one of
# RELEASE_PUBLIC_KEYS (openssl 3 and python3), then the archive it names is downloaded and must
# have the SHA-256 the manifest carries.
# A version the manifest itself lists as withdrawn is refused.
# EREZAGENT_DEPLOY_ARCHIVE names a .zip or .tar.gz of that release already on this machine
# (offline installs); EREZAGENT_DEPLOY_ARCHIVE_URL replaces the download address (an https
# address you host; no manifest is read); EREZAGENT_DEPLOY_TOKEN, when set, is a read-only
# GitHub token for the ErezAgent-Deploy repository (the release is then fetched through the
# GitHub API with that token, which curl reads from a private file, never from its argument list).
installer_self_update() {
    local work result status=0
    if [ "$(semver_cmp "$1" "$2")" -ge 0 ]; then echo current; return 0; fi
    work="$(mktemp -d)" || { echo "a temporary folder could not be created" >&2; return 1; }
    chmod 700 "$work" 2>/dev/null || true
    result="$(_installer_self_update_in "$work" "$@")" || status=$?
    rm -rf "$work"
    if [ "$status" -eq 0 ]; then echo "$result"; fi
    return "$status"
}

# _replace_tree FROM TO: copies every file of FROM into TO in two quick phases, so a failure never leaves a mix:
# first every file is copied next to its target under a temporary name (a failure here removes them all again and
# replaces nothing), then each is renamed over its target (a rename of a finished copy, so a script that is running
# right now keeps reading its old, untouched file). Then the upgrade scripts, and VERSION strictly last: if anything
# interrupts the second phase, the script on disk still looks older than the release and a new run refreshes again.
# Returns 1 when a file cannot be written; the caller then restores from its backup.
_replace_tree() {
    local from="$1" to="$2" file base
    local staged=() scripts=() marker=()
    while IFS= read -r -d '' file; do
        if ! { mkdir -p "${to}/$(dirname "$file")" && cp "${from}/${file}" "${to}/${file}.self-update"; }; then
            _discard_staged "$to"
            return 1
        fi
        base="$(basename "$file")"
        case "$base" in
            upgrade.sh|upgrade.ps1) scripts+=("$file") ;;
            VERSION) marker+=("$file") ;;
            *) staged+=("$file") ;;
        esac
    done < <(cd "$from" && find . -type f -print0)
    for file in ${staged[@]+"${staged[@]}"} ${scripts[@]+"${scripts[@]}"} ${marker[@]+"${marker[@]}"}; do
        mv -f "${to}/${file}.self-update" "${to}/${file}" || { _discard_staged "$to"; return 1; }
    done
}

# _discard_staged DIR: removes the temporary copies _replace_tree made.
_discard_staged() {
    find "$1" -type f -name '*.self-update' -exec rm -f {} + 2>/dev/null || true
}

# _archive_size FILE: the size in bytes.
_archive_size() {
    wc -c < "$1" | tr -d ' '
}

# _extract_archive ARCHIVE DESTINATION: a .zip (python3, which the upgrade script needs anyway)
# or a .tar.gz, told apart by the first two bytes.
_extract_archive() {
    local archive="$1" destination="$2"
    if [ "$(head -c 2 "$archive")" = "PK" ]; then
        if command -v unzip >/dev/null 2>&1; then
            unzip -q "$archive" -d "$destination" 2>/dev/null
        else
            python3 -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$archive" "$destination" 2>/dev/null
        fi
    else
        tar -xf "$archive" -C "$destination" 2>/dev/null
    fi
}

# _sha256_of FILE: the SHA-256 of a file in lower-case hex.
_sha256_of() {
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1" | cut -d ' ' -f 1
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | cut -d ' ' -f 1
    else
        python3 -c "import hashlib, sys; print(hashlib.sha256(open(sys.argv[1], 'rb').read()).hexdigest())" "$1"
    fi
}

# openssl3_command: prints the OpenSSL 3 command of this machine -- `openssl` when it is version 3 or later, otherwise
# `openssl3` (Rocky Linux, AlmaLinux and RHEL 8 keep OpenSSL 1.1.1 as `openssl` and install OpenSSL 3 from EPEL as
# `openssl3`, beside it). Returns 1 and prints nothing when neither is there.
openssl3_command() {
    local candidate
    for candidate in openssl openssl3; do
        if command -v "$candidate" >/dev/null 2>&1 \
            && "$candidate" version 2>/dev/null | grep -E '^OpenSSL [3-9]' >/dev/null; then
            printf '%s' "$candidate"
            return 0
        fi
    done
    return 1
}

# _signed_release_source WORK TARGET: reads RELEASE_DOWNLOAD_BASE/TARGET/manifest.json, checks its
# signature against RELEASE_PUBLIC_KEYS and prints "<archive address> <sha256>" of the release's
# installer archive. On failure writes the reason to WORK/why and returns 1. The envelope is
# {"manifest":<canonical JSON>,"signature":"<base64url>"}; the signature covers the canonical bytes
# exactly as they stand, so they are cut out of the answer and checked without being rewritten.
_signed_release_source() {
    local work="$1" target="$2" base="${RELEASE_DOWNLOAD_BASE}/${2}" pem="" line verified=0 n=0
    if ! command -v python3 >/dev/null 2>&1; then
        echo "python3 is needed to read the signed release manifest" > "${work}/why"; return 1
    fi
    local ossl
    if ! ossl="$(openssl3_command)"; then
        echo "OpenSSL 3 is needed to check the signature of the release manifest (on Rocky Linux, AlmaLinux or RHEL 8: sudo dnf install epel-release openssl3); or download erezagent-deploy-${target}.zip from ${base}/ and set EREZAGENT_DEPLOY_ARCHIVE to its path" > "${work}/why"; return 1
    fi
    if ! curl -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 15 --max-time 60 --max-filesize 65536 -o "${work}/manifest.json" "${base}/manifest.json"; then
        echo "the signed release manifest could not be downloaded from ${base}/manifest.json; on a machine without access download erezagent-deploy-${target}.zip from there and set EREZAGENT_DEPLOY_ARCHIVE to its path" > "${work}/why"; return 1
    fi
    if ! python3 - "${work}" <<'PY'
import base64, json, re, sys
work = sys.argv[1]
raw = open(f"{work}/manifest.json", "rb").read().strip()
match = re.fullmatch(rb'\{"manifest":(\{.*\}),"signature":"([A-Za-z0-9_-]{86})"\}', raw, re.S)
if not match:
    sys.exit(1)
body, signature = match.group(1), match.group(2)
manifest = json.loads(body)
if json.dumps(manifest, sort_keys=True, separators=(",", ":")).encode() != body:
    sys.exit(1)
open(f"{work}/manifest.body", "wb").write(body)
open(f"{work}/manifest.sig", "wb").write(base64.urlsafe_b64decode(signature + b"=="))
PY
    then
        echo "the release manifest at ${base}/manifest.json is not a signed manifest" > "${work}/why"; return 1
    fi
    while IFS= read -r line; do
        pem="${pem:-}${line}"$'\n'
        if [ "$line" = "-----END PUBLIC KEY-----" ]; then
            n=$((n + 1))
            printf '%s' "$pem" > "${work}/release-key-${n}.pem"
            if "$ossl" pkeyutl -verify -pubin -inkey "${work}/release-key-${n}.pem" -rawin \
                -in "${work}/manifest.body" -sigfile "${work}/manifest.sig" >/dev/null 2>&1; then
                verified=1
            fi
            pem=""
        fi
    done <<< "$RELEASE_PUBLIC_KEYS"
    if [ "$verified" -ne 1 ]; then
        echo "the release manifest at ${base}/manifest.json is not signed by a release key this installer trusts" > "${work}/why"; return 1
    fi
    local listed=0
    python3 - "${work}" "$target" <<'PY' || listed=$?
import json, re, sys
work, target = sys.argv[1], sys.argv[2]
manifest = json.loads(open(f"{work}/manifest.body", "rb").read())
if manifest.get("format") != "erezagent-release-manifest/1" or manifest.get("version") != target:
    sys.exit(1)
if target in (manifest.get("withdrawn_versions") or []):
    sys.exit(3)
name = f"erezagent-deploy-{target}.zip"
for item in manifest.get("artifacts") or []:
    if item.get("name") == name and str(item.get("url", "")).startswith("https://") \
            and re.fullmatch(r"[0-9a-f]{64}", str(item.get("sha256", ""))) \
            and not any(c.isspace() for c in item["url"]):
        print(item["url"], item["sha256"])
        sys.exit(0)
sys.exit(1)
PY
    if [ "$listed" -eq 3 ]; then
        echo "v${target} was withdrawn and is no longer installed; choose a later version" > "${work}/why"; return 1
    fi
    if [ "$listed" -ne 0 ]; then
        echo "the signed release manifest does not list the v${target} installer archive" > "${work}/why"; return 1
    fi
}

# signed_document_body WORK NAME SOURCE KEYS: reads a signed document -- the envelope
# {"manifest":<canonical JSON>,"signature":"<base64url>"} -- from SOURCE (an https address, or a file on this
# machine) and writes its canonical JSON to WORK/NAME.body, but only when the signature holds under one of KEYS
# (public keys in PEM form, one after the other). The signature covers the bytes exactly as they stand, so they are
# cut out of the answer and never rewritten. Needs openssl 3 and nothing else (no python3). Returns 0 when the
# document can be believed; otherwise writes the reason to WORK/why and returns 2 when the document could not be
# read at all (no connection, no such file, no OpenSSL 3) and 1 when it was read and cannot be believed.
signed_document_body() {
    local work="$1" name="$2" source="$3" keys="$4" raw body signature pem="" line n=0 verified=0
    local ossl
    if ! ossl="$(openssl3_command)"; then
        echo "OpenSSL 3 is needed to check a signature and was not found on this machine (on Rocky Linux, AlmaLinux or RHEL 8: sudo dnf install epel-release openssl3)" > "${work}/why"; return 2
    fi
    case "$source" in
        https://*)
            if ! curl -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 15 --max-time 60 --max-filesize 65536 -o "${work}/${name}.json" "$source"; then
                echo "it could not be downloaded from ${source}" > "${work}/why"; return 2
            fi
            ;;
        *)
            if [ ! -f "$source" ] || ! cp "$source" "${work}/${name}.json"; then
                echo "the file ${source} could not be read" > "${work}/why"; return 2
            fi
            ;;
    esac
    if [ "$(_archive_size "${work}/${name}.json")" -gt 65536 ]; then
        echo "the answer from ${source} is larger than a signed document is" > "${work}/why"; return 1
    fi
    raw="$(tr -d '\r\n' < "${work}/${name}.json")"
    signature="${raw##*,\"signature\":\"}"
    signature="${signature%\"\}}"
    body="${raw#\{\"manifest\":}"
    body="${body%,\"signature\":\"*}"
    if [[ ! "$signature" =~ ^[A-Za-z0-9_-]{86}$ ]] || [ "{\"manifest\":${body},\"signature\":\"${signature}\"}" != "$raw" ] \
        || [ "${body:0:1}" != "{" ] || [ "${body: -1}" != "}" ]; then
        echo "the answer from ${source} is not a signed document" > "${work}/why"; return 1
    fi
    printf '%s' "$body" > "${work}/${name}.body"
    if ! printf '%s==' "$signature" | tr '_-' '/+' | "$ossl" base64 -d -A > "${work}/${name}.sig" 2>/dev/null; then
        echo "the answer from ${source} is not a signed document" > "${work}/why"; return 1
    fi
    while IFS= read -r line; do
        [ -n "$line" ] || continue
        pem="${pem:-}${line}"$'\n'
        if [ "$line" = "-----END PUBLIC KEY-----" ]; then
            n=$((n + 1))
            printf '%s' "$pem" > "${work}/${name}-key-${n}.pem"
            if "$ossl" pkeyutl -verify -pubin -inkey "${work}/${name}-key-${n}.pem" -rawin \
                -in "${work}/${name}.body" -sigfile "${work}/${name}.sig" >/dev/null 2>&1; then
                verified=1
            fi
            pem=""
        fi
    done <<< "$keys"
    if [ "$verified" -ne 1 ]; then
        rm -f "${work}/${name}.body"
        echo "the document at ${source} is not signed by a key this installer trusts" > "${work}/why"; return 1
    fi
    return 0
}

# release_support_route: true when this run was told to take the release files from somewhere other than the
# signed download (EREZAGENT_DEPLOY_ARCHIVE, EREZAGENT_DEPLOY_ARCHIVE_URL or EREZAGENT_DEPLOY_TOKEN). Read from the
# environment of the process only, never from .env.
release_support_route() {
    [ -n "${EREZAGENT_DEPLOY_ARCHIVE:-}" ] || [ -n "${EREZAGENT_DEPLOY_ARCHIVE_URL:-}" ] \
        || [ -n "${EREZAGENT_DEPLOY_TOKEN:-}" ]
}

# release_withdrawn_problem TARGET_VERSION: prints nothing when TARGET_VERSION may be installed, otherwise one
# sentence that says why not. The vendor keeps a list of withdrawn versions at RELEASE_DOWNLOAD_BASE/withdrawn.json,
# signed with the release key; a version on it is never installed, whatever route the release files came by. A list
# that cannot be read or believed stops the installation as well (nothing has been changed at that point), except on
# the support routes (release_support_route), where it is a warning on stderr: those are told where the release
# comes from and are used on machines that cannot reach the download address.
release_withdrawn_problem() {
    local target="$1" work status=0 why
    [[ "$target" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || return 0
    # Vendor and test use: a build that was never published is on no list, and nothing is downloaded for it.
    [ "${EREZAGENT_DEPLOY_UNSIGNED:-}" != "1" ] || return 0
    work="$(mktemp -d)" || { echo "A temporary folder could not be created, so the list of withdrawn versions was not checked. Nothing was changed."; return 0; }
    chmod 700 "$work" 2>/dev/null || true
    signed_document_body "$work" withdrawn "${RELEASE_DOWNLOAD_BASE}/withdrawn.json" "$RELEASE_PUBLIC_KEYS" || status=$?
    if [ "$status" -eq 0 ] && ! grep -qF '"format":"erezagent-release-withdrawn/1"' "${work}/withdrawn.body"; then
        status=1; echo "the document at ${RELEASE_DOWNLOAD_BASE}/withdrawn.json is not a list of withdrawn versions" > "${work}/why"
    fi
    if [ "$status" -eq 0 ]; then
        if grep -qF "\"${target}\"" "${work}/withdrawn.body"; then
            echo "Version ${target} was withdrawn and is no longer installed. Choose a later version. Nothing was changed."
        fi
    else
        why="$(cat "${work}/why" 2>/dev/null || echo "it could not be read")"
        if release_support_route; then
            echo "  [WARN] The list of withdrawn versions was not checked (${why})." >&2
        else
            echo "The list of withdrawn versions could not be checked (${why}), so nothing was changed. Check that this machine can reach ${RELEASE_DOWNLOAD_BASE%/releases} and run the same command again."
        fi
    fi
    rm -rf "$work"
    return 0
}

_installer_self_update_in() {
    local work="$1" script_version="$2" target="$3" root="$4" archive url extracted source found stamp backup name from cfg="" size
    local max_bytes=$((200 * 1024 * 1024))

    # Only an install folder is refreshed: the one that holds .env and docker-compose.yml and
    # whose installer/ folder is this script's own. Anywhere else it would write files that
    # nothing uses, and then start the old script again.
    if [ ! -f "${root}/.env" ] || [ ! -f "${root}/docker-compose.yml" ] \
        || { [ -n "${INSTALLER_DIR:-}" ] && [ "$(cd "${INSTALLER_DIR}/.." && pwd -P)" != "$(cd "$root" && pwd -P)" ]; }; then
        _self_update_failure "$script_version" "$target" "this is not the install folder (the one that holds .env, docker-compose.yml and this installer folder); run the script from there, for example: cd /opt/erezagent && bash installer/upgrade.sh ${target}"
        return 1
    fi

    echo "  [WARN] This installer folder is v${script_version}, older than the v${target} being installed. Refreshing it from the v${target} release first." >&2
    archive="${EREZAGENT_DEPLOY_ARCHIVE:-}"
    if [ -z "$archive" ]; then
        local expected=""
        if [ -n "${EREZAGENT_DEPLOY_ARCHIVE_URL:-}" ]; then
            url="$EREZAGENT_DEPLOY_ARCHIVE_URL"
            case "$url" in
                https://*) ;;
                *)
                    _self_update_failure "$script_version" "$target" "EREZAGENT_DEPLOY_ARCHIVE_URL must be an https address"
                    return 1
                    ;;
            esac
        elif [ -n "${EREZAGENT_DEPLOY_TOKEN:-}" ]; then
            url="https://api.github.com/repos/${DEPLOY_REPO}/tarball/v${target}"
            cfg="${work}/curl.cfg"
            ( umask 077; printf 'header = "Authorization: Bearer %s"\nheader = "Accept: application/vnd.github+json"\n' "$EREZAGENT_DEPLOY_TOKEN" > "$cfg" )
        else
            local signed
            if ! signed="$(_signed_release_source "$work" "$target")"; then
                _self_update_failure "$script_version" "$target" "$(cat "${work}/why" 2>/dev/null || echo "the signed release manifest could not be read")"
                return 1
            fi
            url="${signed%% *}"
            expected="${signed##* }"
        fi
        archive="${work}/release.archive"
        local ok=0
        if [ -n "$cfg" ]; then
            curl -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 15 --max-time 180 --max-filesize "$max_bytes" -K "$cfg" -o "$archive" "$url" && ok=1
            rm -f "$cfg"
        else
            curl -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 15 --max-time 180 --max-filesize "$max_bytes" -o "$archive" "$url" && ok=1
        fi
        if [ "$ok" -ne 1 ]; then
            _self_update_failure "$script_version" "$target" "the release could not be downloaded from ${url}"
            return 1
        fi
        if [ -n "$expected" ] && [ "$(_sha256_of "$archive")" != "$expected" ]; then
            _self_update_failure "$script_version" "$target" "the downloaded archive does not match the signed release manifest"
            return 1
        fi
    elif [ ! -f "$archive" ]; then
        _self_update_failure "$script_version" "$target" "EREZAGENT_DEPLOY_ARCHIVE names a file that does not exist: ${archive}"
        return 1
    fi
    size="$(_archive_size "$archive")"
    if [ "${size:-0}" -gt "$max_bytes" ]; then
        _self_update_failure "$script_version" "$target" "the archive is larger than expected"
        return 1
    fi
    extracted="${work}/release"
    mkdir -p "$extracted"
    if ! _extract_archive "$archive" "$extracted"; then
        _self_update_failure "$script_version" "$target" "the downloaded file is not a readable archive"
        return 1
    fi
    # A release holds plain files; a link inside it could point outside the folder.
    if [ -n "$(find "$extracted" -type l -print -quit)" ]; then
        _self_update_failure "$script_version" "$target" "the download contains a symbolic link, which a release never does"
        return 1
    fi
    found="$(find "$extracted" -maxdepth 3 -path '*/installer/VERSION' -type f | head -n 1)"
    if [ -z "$found" ]; then
        _self_update_failure "$script_version" "$target" "the download is not a release of ${BRAND_NAME} (installer/VERSION is missing)"
        return 1
    fi
    if [ "$(tr -d '[:space:]' < "$found")" != "$target" ]; then
        _self_update_failure "$script_version" "$target" "the download is v$(tr -d '[:space:]' < "$found"), not v${target}"
        return 1
    fi
    source="$(dirname "$(dirname "$found")")"
    if [ ! -f "${source}/installer/upgrade.sh" ]; then
        _self_update_failure "$script_version" "$target" "the download has no installer/upgrade.sh"
        return 1
    fi

    # Keep what is replaced, and replace nothing unless the whole backup is in place.
    stamp="$(date -u +%Y%m%d%H%M%S)"
    backup="${root}/installer.backup-${stamp}"
    if ! mkdir -p "$backup"; then
        _self_update_failure "$script_version" "$target" "the backup folder ${backup} could not be created"
        return 1
    fi
    for name in installer lib docker-compose.yml install.sh install.ps1; do
        if [ -e "${root}/${name}" ] && ! cp -R "${root}/${name}" "${backup}/${name}"; then
            _self_update_failure "$script_version" "$target" "${name} could not be copied to ${backup}; nothing was replaced"
            return 1
        fi
    done
    # The upgrade that follows keeps docker-compose.yml and the installer files as they were (line 1: this folder,
    # line 2: the version this refresh is for), so a rollback of that upgrade can put them back.
    printf '%s\n%s\n' "$backup" "$target" > "${root}/.upgrade_installer_backup" 2>/dev/null \
        || echo "  [WARN] The record of ${backup} could not be written; a rollback will not put the installer files back by itself." >&2
    for name in installer lib; do
        from="${source}/${name}"
        if [ -d "$from" ] && ! { mkdir -p "${root}/${name}" && _replace_tree "$from" "${root}/${name}"; }; then
            _self_update_restore "$backup" "$root"
            _self_update_failure "$script_version" "$target" "${root}/${name} could not be written (is it owned by another user?); the original files were put back (a copy is also in ${backup})"
            return 1
        fi
    done
    for name in docker-compose.yml install.sh install.ps1; do
        from="${source}/${name}"
        if [ -f "$from" ] && ! { cp "$from" "${root}/${name}.new" && mv -f "${root}/${name}.new" "${root}/${name}"; }; then
            rm -f "${root}/${name}.new"
            _self_update_restore "$backup" "$root"
            _self_update_failure "$script_version" "$target" "${root}/${name} could not be written; the original files were put back (a copy is also in ${backup})"
            return 1
        fi
    done
    echo "  [OK]   Installer files refreshed to v${target}. The files they replaced are kept in ${backup} (customize compose settings in docker-compose.override.yml, which is never replaced)." >&2
    echo updated
}

# _self_update_restore BACKUP ROOT: puts the files a failed refresh had begun to replace back from the backup, so the
# folder is never left half old and half new. Prints nothing; a file that cannot be put back stays in the backup.
_self_update_restore() {
    local backup="$1" root="$2" name
    for name in installer lib; do
        if [ -d "${backup}/${name}" ]; then
            mkdir -p "${root}/${name}" && _replace_tree "${backup}/${name}" "${root}/${name}" || true
        fi
    done
    for name in docker-compose.yml install.sh install.ps1; do
        if [ -f "${backup}/${name}" ]; then
            cp "${backup}/${name}" "${root}/${name}.restore" 2>/dev/null && mv -f "${root}/${name}.restore" "${root}/${name}" || rm -f "${root}/${name}.restore"
        fi
    done
    rm -f "${root}/.upgrade_installer_backup"
}

# installer_self_update_undo TARGET_VERSION INSTALL_ROOT: when this run (or the run that handed over to it) refreshed
# the installer folder for TARGET_VERSION and the upgrade then stopped before any service was touched, puts the
# previous installer files, lib folder, docker-compose.yml, install.sh and install.ps1 back from the
# installer.backup-<timestamp> folder the refresh recorded in .upgrade_installer_backup (line 1: the folder, line 2:
# the version the refresh was for). A note for another version is left alone. Prints one line when it put files back;
# returns 0 either way.
installer_self_update_undo() {
    local target="${1:-}" root="${2:-.}" note backup
    note="${root}/.upgrade_installer_backup"
    [ -s "$note" ] || return 0
    [ "$(sed -n '2p' "$note" | tr -d '\r[:space:]')" = "$target" ] || return 0
    backup="$(head -n 1 "$note" | tr -d '\r')"
    [ -d "$backup" ] || return 0
    _self_update_restore "$backup" "$root"
    echo "  [INFO] The upgrade stopped before anything was changed, so the installer files and docker-compose.yml were put back as they were before it started (a copy is in ${backup}). The next upgrade refreshes them again." >&2
    return 0
}

_self_update_failure() {
    echo "  [FAIL] This installer folder is v${1} and the v${2} release could not be fetched: ${3}. You can download erezagent-deploy-${2}.zip from ${RELEASE_DOWNLOAD_BASE}/${2}/ yourself and run the upgrade again with EREZAGENT_DEPLOY_ARCHIVE set to its path (keep .env and docker-compose.override.yml as they are). To continue with this older script anyway, add --skip-self-update." >&2
}
