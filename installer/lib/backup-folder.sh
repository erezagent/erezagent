#!/usr/bin/env bash
##############################################################################
# backup-folder.sh -- the folder on this computer where backups and recovery
# points are written (BACKUP_HOST_PATH in .env).
#
# docker-compose.yml mounts "${BACKUP_HOST_PATH:-./backups}" into the api and the
# worker at BACKUP_LOCAL_PATH (/backups); recovery points are assembled there and
# the local destination of Backup Center > Recovery writes there. install.sh used to
# ask for the folder and then discard the answer; now the answer is checked and
# written to BACKUP_HOST_PATH.
#
#   backup_folder_validate <path>   0 = usable (BACKUP_FOLDER_PROBLEM empty, BACKUP_FOLDER_WARNING may be
#                                   set, BACKUP_FOLDER_CREATED=1 when this call made the folder); 1 = not usable
#   backup_folder_configured        the BACKUP_HOST_PATH of .env, or ./backups
#   backup_folder_summary_line      "Backups and recovery points are stored in: <absolute path>"
#
# The folder must be the default ./backups or an absolute path, use only letters,
# digits, space and . _ - / (it is written unquoted into .env and used in a compose
# volume spec), be creatable and writable by the person installing. Giving it to the
# application's own user is done afterwards from inside a container
# (fix_data_volume_ownership in migrate-volumes.sh): a folder this installer created
# is handed over; a folder someone else owns is never taken, and the exact command
# is printed instead.
#
# Inside WSL on Windows a Windows path (D:\ErezAgent\backups) is accepted too. It is used as
# /mnt/d/ErezAgent/backups, and a folder on a Windows drive is accepted only when the drive is
# connected and the application's own user can write a file there (backup_folder_on_windows).
# Outside WSL nothing of this applies.
#
#   backup_folder_local_path <answer>   the path to use and to save for an answer (inside WSL a Windows
#                                       path is translated; everything else is printed as it is)
#
# bash 3.2 compatible. Requires: info(), warn(); host_is_wsl (docker-prereq.sh) for the WSL part.
##############################################################################

BACKUP_FOLDER_DEFAULT="./backups"
BACKUP_FOLDER_MIN_FREE_MB=20480
BACKUP_FOLDER_PROBLEM=""
BACKUP_FOLDER_WARNING=""
BACKUP_FOLDER_CREATED=0
# The user and group the application runs as inside its containers (appuser and appgroup of the api image).
BACKUP_FOLDER_APP_UID=100
BACKUP_FOLDER_APP_GID=101

backup_folder_in_wsl() {
    command -v host_is_wsl >/dev/null 2>&1 && host_is_wsl
}

# windows_path_to_wsl <path>: prints /mnt/<drive>/... for a full path on a Windows drive (D:\a\b or D:/a/b).
# Returns 1 for anything that is not one, 2 for a network path (\\server\share). A pure text function.
windows_path_to_wsl() {
    local path="$1" drive rest
    path="$(printf '%s' "$path" | tr '\\' '/')"
    case "$path" in
        //[?.]/[A-Za-z]:/*) path="${path#//?/}" ;;
        //*) return 2 ;;
    esac
    case "$path" in
        [A-Za-z]:/*) ;;
        *) return 1 ;;
    esac
    drive="$(printf '%s' "${path%%:*}" | tr '[:upper:]' '[:lower:]')"
    rest="$(printf '%s' "${path#*:}" | sed -e 's|//*|/|g' -e 's|/$||')"
    printf '%s/%s%s\n' "${EREZAGENT_WSL_MOUNT_ROOT:-/mnt}" "$drive" "$rest"
}

backup_folder_local_path() {
    local translated
    if backup_folder_in_wsl && translated="$(windows_path_to_wsl "$1")"; then
        printf '%s\n' "$translated"
    else
        printf '%s\n' "$1"
    fi
}

# backup_folder_example: a full path to show in a question or a message.
backup_folder_example() {
    if backup_folder_in_wsl; then echo "D:/ErezAgent/backups"; else echo "/var/backups/erezagent"; fi
}

# _backup_folder_windows_rest <path>: inside WSL, prints "<drive letter> <path below the drive>" for a path on a
# Windows drive; returns 1 otherwise.
_backup_folder_windows_rest() {
    local path="$1" root="${EREZAGENT_WSL_MOUNT_ROOT:-/mnt}" below
    backup_folder_in_wsl || return 1
    case "$path" in "$root"/?|"$root"/?/*) ;; *) return 1 ;; esac
    below="${path#"$root"/}"
    case "$below" in [a-z]|[a-z]/*) ;; *) return 1 ;; esac
    printf '%s %s\n' "${below%%/*}" "${below#?}"
}

# backup_folder_on_windows <path>: the rules for a folder on a Windows drive: the drive is connected, the folder is
# one of its own, it exists or can be created, and the application's user can write there. Returns 0 at once for any
# other path; 1 with BACKUP_FOLDER_PROBLEM when the folder cannot be used.
backup_folder_on_windows() {
    local path="$1" parts drive rest lower mounts="${EREZAGENT_PROC_MOUNTS_FILE:-/proc/mounts}"
    parts="$(_backup_folder_windows_rest "$path")" || return 0
    drive="${parts%% *}"
    rest="${parts#* }"
    # Without this check mkdir would make the folder on the Linux disk when the drive is not connected.
    if ! awk -v want="${EREZAGENT_WSL_MOUNT_ROOT:-/mnt}/${drive}" '$2 == want { found = 1 } END { exit !found }' "$mounts" 2>/dev/null; then
        BACKUP_FOLDER_PROBLEM="Drive $(printf '%s' "$drive" | tr '[:lower:]' '[:upper:]'): of Windows is not available here. Connect the drive and restart this Linux distribution, or choose a folder on another drive."
        return 1
    fi
    lower="$(printf '%s/' "$rest" | tr '[:upper:]' '[:lower:]')"
    case "$lower" in
        *"/../"*|*"/./"*)
            BACKUP_FOLDER_PROBLEM="Enter the full path of the folder without . or .. parts, for example $(backup_folder_example)."
            return 1
            ;;
        /|//|/windows/*|"/program files/"*|/programdata/*)
            BACKUP_FOLDER_PROBLEM="That is the top of a drive or a Windows system folder. Choose a folder of its own, for example $(backup_folder_example)."
            return 1
            ;;
    esac
    if [ ! -d "$path" ]; then
        if ! mkdir -p -- "$path" 2>/dev/null; then
            BACKUP_FOLDER_PROBLEM="The folder ${path} could not be created (no permission, or the drive is read-only). Create it in Windows or choose another folder."
            return 1
        fi
        BACKUP_FOLDER_CREATED=1
        # A folder made here belongs to the application; where Windows keeps no Linux owner this changes nothing.
        chown "${BACKUP_FOLDER_APP_UID}:${BACKUP_FOLDER_APP_GID}" "$path" 2>/dev/null || true
    fi
    # With Docker Desktop's integration the containers see the folder through Docker Desktop, not through this Linux.
    if docker_is_desktop_integration; then return 0; fi
    backup_folder_app_can_write "$path"
}

# backup_folder_app_can_write <path>: writes and removes a small file as the user the containers run as.
backup_folder_app_can_write() {
    local path="$1" as=""
    if [ "$(id -u 2>/dev/null)" != "0" ]; then
        if command -v sudo >/dev/null 2>&1 && sudo -n true >/dev/null 2>&1; then as="sudo -n"; else as="none"; fi
    fi
    if [ "$as" = "none" ] || ! command -v setpriv >/dev/null 2>&1; then
        BACKUP_FOLDER_WARNING="Whether the application can write to ${path} could not be tested here. Check it after the installation in Backup Center > Recovery."
        return 0
    fi
    # $as is empty or the two fixed words "sudo -n".
    # shellcheck disable=SC2086
    if $as setpriv --reuid "$BACKUP_FOLDER_APP_UID" --regid "$BACKUP_FOLDER_APP_GID" --clear-groups \
        sh -c 'f="$1/.erezagent-write-test-$$"; echo ok > "$f" && rm -f "$f"' sh "$path" >/dev/null 2>&1; then
        return 0
    fi
    BACKUP_FOLDER_PROBLEM="The application could not write a test file to ${path}. Give your Windows account permission to change that folder, check that the drive is not read-only or full, or choose another folder."
    return 1
}

backup_folder_validate() {
    local path pattern='^[A-Za-z0-9._/ -]+$' free
    BACKUP_FOLDER_PROBLEM=""
    BACKUP_FOLDER_WARNING=""
    BACKUP_FOLDER_CREATED=0
    path="$(backup_folder_local_path "$1")"
    if [ -z "$path" ]; then
        BACKUP_FOLDER_PROBLEM="Enter a folder, or press Enter for the default (${BACKUP_FOLDER_DEFAULT})."
        return 1
    fi
    if backup_folder_in_wsl; then
        case "$path" in
            \\\\*|//*)
                BACKUP_FOLDER_PROBLEM="That is a network path. Choose a folder on a drive of this computer, for example $(backup_folder_example)."
                return 1
                ;;
        esac
    fi
    if ! [[ "$path" =~ $pattern ]]; then
        BACKUP_FOLDER_PROBLEM="That folder name cannot be used: only letters, digits, space and . _ - / are allowed (no :, \$, # or quotes)."
        return 1
    fi
    case "$path" in " "*|*" ") BACKUP_FOLDER_PROBLEM="The folder name may not start or end with a space."; return 1 ;; esac
    case "$path" in
        "$BACKUP_FOLDER_DEFAULT"|"${BACKUP_FOLDER_DEFAULT}/"|/*) ;;
        *) BACKUP_FOLDER_PROBLEM="Enter the full path of the folder, $(backup_folder_in_wsl || echo "starting with / ")(for example $(backup_folder_example)), or press Enter for the default (${BACKUP_FOLDER_DEFAULT}, inside this installation folder)."; return 1 ;;
    esac
    case "$path" in
        /|/bin|/boot|/dev|/etc|/lib|/lib64|/proc|/run|/sbin|/sys|/usr|/var|/tmp|/bin/*|/boot/*|/dev/*|/etc/*|/proc/*|/sys/*|/usr/*|/sbin/*|/lib/*)
            BACKUP_FOLDER_PROBLEM="${path} is a system folder. Choose a folder of its own, for example /var/backups/erezagent."
            return 1
            ;;
    esac
    backup_folder_on_windows "$path" || return 1
    if [ ! -d "$path" ]; then
        if ! mkdir -p -- "$path" 2>/dev/null; then
            BACKUP_FOLDER_PROBLEM="The folder ${path} could not be created (no permission, or the disk or share is not available). Create it yourself or choose another folder."
            return 1
        fi
        BACKUP_FOLDER_CREATED=1
    fi
    if [ ! -w "$path" ]; then
        BACKUP_FOLDER_PROBLEM="This account cannot write to ${path}. Choose a folder you can write to, or give this account access first."
        return 1
    fi
    free="$(df -Pk "$path" 2>/dev/null | awk 'NR == 2 && $4 ~ /^[0-9]+$/ { print int($4 / 1024) }')" || free=""
    if [ -n "$free" ] && [ "$free" -lt "$BACKUP_FOLDER_MIN_FREE_MB" ]; then
        BACKUP_FOLDER_WARNING="Only $(LC_ALL=C awk -v mb="$free" 'BEGIN { printf "%.1f GB", mb / 1024 }') is free where ${path} is. Backups and recovery points need room for about twice the size of your data; 20 GB or more is recommended."
    fi
    return 0
}

backup_folder_configured() {
    local value=""
    if [ -f .env ]; then
        value="$(grep -E '^BACKUP_HOST_PATH=' .env 2>/dev/null | tail -n 1 | cut -d= -f2- | tr -d '\r"')" || value=""
    fi
    printf '%s\n' "${value:-$BACKUP_FOLDER_DEFAULT}"
}

backup_folder_absolute() {
    local path="$1"
    case "$path" in
        /*) printf '%s\n' "$path" ;;
        *) printf '%s/%s\n' "$PWD" "${path#./}" ;;
    esac
}

backup_folder_summary_line() {
    echo "Backups and recovery points are stored in: $(backup_folder_absolute "$(backup_folder_configured)")"
}
