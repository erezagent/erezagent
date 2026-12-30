#!/usr/bin/env bash
##############################################################################
# env-questions.sh -- install over an existing .env: keep it, ask the questions
# again with the file's values as the defaults, and apply only what changed.
#
# What the person sees when a .env already exists:
#   1) Keep my settings and review them (default). Every question shows the value
#      the file holds; Enter keeps it. Keys and tokens are never printed (shown as
#      "[set]"); typing a new value replaces one and a single "-" removes one.
#      Passwords and keys the installer generated (database, Redis, JWT, API key,
#      credential encryption key, admin password, internal tokens, Grafana) are
#      never asked and never replaced.
#   2) Start over with a new file. The old file is saved as .env.backup-<time>. When
#      the Docker project already holds a database volume, the person must type the
#      project name first: PostgreSQL keeps the password it was created with, so a
#      new database password would not match it.
#
# The answers are applied to the file in place (eq_write_file): only the keys a
# question owns are changed, unknown keys, comments, ordering and the file's own line
# endings stay, the new file is written beside the old one and renamed over it, a
# .env.backup-<time> copy is kept, and a summary names the keys that change (never
# their values). A value derived from another answer (API_BASE_URL, ALLOWED_ORIGINS,
# VITE_OWNER_NAME, VAPID_EMAIL, ACME_EMAIL) is recomputed only when the answer it comes
# from changed and the file still holds the old derivation; a value edited by hand is
# kept and mentioned.
#
# Entry point: env_questions_existing  (sets EQ_RESULT to "kept" or "restart"; on
# "restart" the old file is already saved and the caller writes a fresh one).
# install.sh --reconfigure uses env_questions_reconfigure: the review questions only.
#
# Requires, from the sourcing script: info, warn, success, fail, _env_value and
# harden_env_permissions (ensure-env-keys.sh, harden-env.sh), backup_folder_validate, backup_folder_local_path
# and backup_folder_on_windows (backup-folder.sh), compose_project_has_data (compose-project.sh), is_safe_recovery_path
# and print_plan_menu (install.sh). bash 3.2 compatible.
##############################################################################
_brand_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/brand.sh"
# shellcheck source=brand.sh
if [ -z "${BRAND_LOADED:-}" ] && [ -f "$_brand_lib" ]; then source "$_brand_lib"; fi
: "${BRAND_NAME:="ErezAgent"}" "${BRAND_SHORT_NAME:="ErezAgent"}"
unset _brand_lib

EQ_FILE=".env"
EQ_KEYS=()
EQ_VALS=()
EQ_WRITTEN=()
EQ_MANUAL=()
EQ_EOF=0
EQ_ASKED_TLS=0
EQ_PROBLEM=""
EQ_RESULT="kept"
EQ_AI_KEYS="ANTHROPIC_API_KEY OPENAI_API_KEY GOOGLE_API_KEY DEEPSEEK_API_KEY XAI_API_KEY MISTRAL_API_KEY"
# A question that gets an answer it cannot use asks again this many times, then keeps the current value. A closed
# input or an endless stream of unusable answers (a pipe of "y" lines) therefore never holds the installer.
EQ_MAX_TRIES=5

# ── Reading answers ───────────────────────────────────────────────────────────

# eq_prompt <var> <prompt> <secret 0|1>: prints the prompt itself (so it is also visible when the answers are
# piped) and reads one line. A closed input counts as Enter and sets EQ_EOF.
eq_prompt() {
    local __var="$1" __text="$2" __secret="${3:-0}" __line=""
    printf '%s' "$__text"
    if [ "$__secret" = "1" ]; then
        IFS= read -rs __line || { EQ_EOF=1; __line=""; }
        echo ""
    else
        IFS= read -r __line || { EQ_EOF=1; __line=""; }
    fi
    __line="${__line%$'\r'}"
    printf -v "$__var" '%s' "$__line"
    return 0
}

# eq_trim <text>: the text without leading and trailing blanks.
eq_trim() {
    local value="$1"
    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"
    printf '%s' "$value"
}

# ── Current values and queued changes ─────────────────────────────────────────

# eq_has_key <KEY>: the file has a line KEY=...
eq_has_key() {
    LC_ALL=C grep -q "^${1}=" "$EQ_FILE" 2>/dev/null
}

# eq_file_value <KEY>: the value in the file (empty when absent or blank).
eq_file_value() {
    # LC_ALL=C: a file that is not valid UTF-8 is read byte by byte instead of being refused by the locale.
    LC_ALL=C _env_value "$EQ_FILE" "$1"
}

# eq_pending <KEY>: the queued value, when one was queued (returns 1 otherwise).
eq_pending() {
    local i=0
    while [ "$i" -lt "${#EQ_KEYS[@]}" ]; do
        if [ "${EQ_KEYS[$i]}" = "$1" ]; then
            printf '%s' "${EQ_VALS[$i]}"
            return 0
        fi
        i=$((i + 1))
    done
    return 1
}

# eq_current <KEY> [default]: what the setting is now (a queued answer, else the file's value, else the default).
eq_current() {
    local pending
    if pending="$(eq_pending "$1")"; then
        printf '%s' "$pending"
        return 0
    fi
    local value
    value="$(eq_file_value "$1")"
    printf '%s' "${value:-${2:-}}"
    return 0
}

# eq_queue <KEY> <value>: remember a change (the last one for a key wins).
eq_queue() {
    local i=0
    while [ "$i" -lt "${#EQ_KEYS[@]}" ]; do
        if [ "${EQ_KEYS[$i]}" = "$1" ]; then
            EQ_VALS[$i]="$2"
            return 0
        fi
        i=$((i + 1))
    done
    EQ_KEYS[${#EQ_KEYS[@]}]="$1"
    EQ_VALS[${#EQ_VALS[@]}]="$2"
    EQ_WRITTEN[${#EQ_WRITTEN[@]}]=0
    return 0
}

# eq_set <KEY> <new> [default]: queue the new value only when it differs from what the setting is now.
eq_set() {
    local current
    current="$(eq_current "$1" "${3:-}")"
    if [ "$2" != "$current" ]; then eq_queue "$1" "$2"; fi
    return 0
}

# eq_format_value <value>: the text written after KEY= (quoted when .env would otherwise read it differently);
# returns 1 for a value that cannot be written on one line.
eq_format_value() {
    local value="$1"
    case "$value" in
        *$'\n'*|*$'\r'*) return 1 ;;
    esac
    if [[ "$value" == *" #"* || "$value" == *'$'* || "$value" == [\"\']* || "$value" == " "* || "$value" == *" " ]]; then
        case "$value" in
            *"'"*) return 1 ;;
        esac
        printf "'%s'" "$value"
        return 0
    fi
    printf '%s' "$value"
    return 0
}

# ── Questions ─────────────────────────────────────────────────────────────────

# eq_ask_text <var> <label> <current> <clear_to> [validator]: shows the current value as the default. Enter keeps it,
# "-" sets <clear_to>, anything else is the new value (checked by the validator function when one is named).
eq_ask_text() {
    local __var="$1" label="$2" current="$3" clear_to="$4" validator="${5:-}" shown answer="" tries=0
    if [ -n "$current" ]; then shown="[${current}]"; else shown="[not set]"; fi
    while :; do
        eq_prompt answer "  ${label} ${shown} (Enter keeps it, - clears it): " 0
        answer="$(eq_trim "$answer")"
        case "$answer" in
            "") answer="$current"; break ;;
            "-") answer="$clear_to"; break ;;
        esac
        if ! eq_format_value "$answer" >/dev/null; then
            warn "That value cannot be saved in .env (no line breaks, and not both kinds of quote). Enter another value."
        elif [ -n "$validator" ] && ! "$validator" "$answer"; then
            warn "$EQ_PROBLEM"
        else
            break
        fi
        if [ "$EQ_EOF" = "1" ]; then answer="$current"; break; fi
        tries=$((tries + 1))
        if [ "$tries" -ge "$EQ_MAX_TRIES" ]; then
            warn "No usable answer was given, so the current value is kept."
            answer="$current"
            break
        fi
    done
    printf -v "$__var" '%s' "$answer"
    return 0
}

# eq_ask_secret <var> <label> <current>: a key or token. It is never printed, only "[set]" (and the last four
# characters of a long one). Enter keeps it, "-" removes it, anything else replaces it.
eq_ask_secret() {
    local __var="$1" label="$2" current="$3" shown answer="" tries=0
    if [ -z "$current" ]; then
        shown="[not set]"
    elif [ "${#current}" -ge 12 ]; then
        shown="[set, ends in ${current: -4}]"
    else
        shown="[set]"
    fi
    while :; do
        eq_prompt answer "  ${label} ${shown} (input hidden; Enter keeps it, - removes it): " 1
        case "$answer" in
            "") answer="$current"; break ;;
            "-") answer=""; break ;;
        esac
        if [[ "$answer" =~ [[:space:]] ]] || ! eq_format_value "$answer" >/dev/null; then
            warn "A key cannot contain spaces or line breaks. Enter it again, or press Enter to keep the current one."
            if [ "$EQ_EOF" = "1" ]; then answer="$current"; break; fi
            tries=$((tries + 1))
            if [ "$tries" -ge "$EQ_MAX_TRIES" ]; then
                warn "No usable answer was given, so the current value is kept."
                answer="$current"
                break
            fi
            continue
        fi
        break
    done
    printf -v "$__var" '%s' "$answer"
    return 0
}

# eq_ask_choice <var> <label> <current> <max>: a numbered choice; Enter keeps the current number.
eq_ask_choice() {
    local __var="$1" label="$2" current="$3" max="$4" answer="" tries=0
    while :; do
        eq_prompt answer "  ${label} [1-${max}, default ${current}]: " 0
        answer="$(eq_trim "$answer")"
        if [ -z "$answer" ]; then answer="$current"; break; fi
        if [[ "$answer" =~ ^[0-9]+$ ]] && [ "$answer" -ge 1 ] && [ "$answer" -le "$max" ]; then break; fi
        warn "Enter a number from 1 to ${max}, or press Enter to keep ${current}."
        if [ "$EQ_EOF" = "1" ]; then answer="$current"; break; fi
        tries=$((tries + 1))
        if [ "$tries" -ge "$EQ_MAX_TRIES" ]; then
            warn "No usable answer was given, so the current value is kept."
            answer="$current"
            break
        fi
    done
    printf -v "$__var" '%s' "$answer"
    return 0
}

# ── Checks of a typed value (each sets EQ_PROBLEM and returns 1 when it cannot be used) ──

eq_valid_email() {
    EQ_PROBLEM="That does not look like an email address. Enter one like name@yourcompany.com, or press Enter to keep the current value."
    [[ "$1" =~ ^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$ ]]
}

eq_valid_port() {
    EQ_PROBLEM="Enter a port number from 1 to 65535, or press Enter to keep the current one."
    [[ "$1" =~ ^[0-9]+$ ]] && [ "${#1}" -le 5 ] && [ "$1" -ge 1 ] && [ "$1" -le 65535 ]
}

eq_valid_backup_folder() {
    if backup_folder_validate "$1"; then
        [ -z "$BACKUP_FOLDER_WARNING" ] || warn "$BACKUP_FOLDER_WARNING"
        if [ "$BACKUP_FOLDER_CREATED" = "1" ]; then export EREZAGENT_BACKUP_FOLDER_CREATED=1; fi
        return 0
    fi
    EQ_PROBLEM="$BACKUP_FOLDER_PROBLEM"
    return 1
}

eq_valid_recovery_folder() {
    EQ_PROBLEM="That folder name cannot be used: only letters, digits, space and . _ - / are allowed (no :, \$, # or quotes). Enter another folder, or press Enter to keep the current one."
    local path
    path="$(backup_folder_local_path "$1")"
    is_safe_recovery_path "$path" || return 1
    if ! backup_folder_on_windows "$path"; then EQ_PROBLEM="$BACKUP_FOLDER_PROBLEM"; return 1; fi
    mkdir -p -- "$path" || warn "Could not create ${path}; it must exist before recovery points can be stored there."
    return 0
}

# ── The plan, a choice with a number ──────────────────────────────────────────

eq_plan_number() {
    case "$1" in
        builder) echo 2 ;;
        agency) echo 3 ;;
        business) echo 4 ;;
        business_plus) echo 5 ;;
        enterprise) echo 6 ;;
        *) echo 1 ;;
    esac
    return 0
}

eq_plan_code() {
    case "$1" in
        2) echo builder ;;
        3) echo agency ;;
        4) echo business ;;
        5) echo business_plus ;;
        6) echo enterprise ;;
        *) echo starter ;;
    esac
    return 0
}

eq_question_plan() {
    local current choice
    current="$(eq_current INITIAL_PLAN_CODE starter)"
    print_plan_menu
    eq_ask_choice choice "Initial plan" "$(eq_plan_number "$current")" 6
    eq_set INITIAL_PLAN_CODE "$(eq_plan_code "$choice")" starter
    return 0
}

# ── Owner, address and certificate ────────────────────────────────────────────

eq_question_owner() {
    local name email
    eq_ask_text name "Your name (shown in greetings)" "$(eq_current OWNER_NAME Owner)" "Owner"
    eq_set OWNER_NAME "${name:-Owner}" Owner
    eq_ask_text email "Owner email (for briefings and alerts)" "$(eq_current OWNER_EMAIL)" "" eq_valid_email
    eq_set OWNER_EMAIL "$email" ""
    return 0
}

eq_question_address() {
    local domain tls
    eq_ask_text domain "Domain (localhost for this computer only)" "$(eq_current DOMAIN localhost)" "localhost"
    domain="${domain:-localhost}"
    eq_set DOMAIN "$domain" localhost
    EQ_ASKED_TLS=0
    if [ "$domain" != "localhost" ]; then
        EQ_ASKED_TLS=1
        eq_ask_text tls "Email for the TLS certificate (Let's Encrypt expiry notices)" "$(eq_current ACME_EMAIL)" "" eq_valid_email
        if [ -z "$tls" ] || [[ "$tls" =~ @example\.(com|org|net)$ ]]; then
            warn "No usable email for the certificate. Set ACME_EMAIL in .env before the first HTTPS start, or the certificate request will fail."
        fi
        eq_set ACME_EMAIL "$tls" ""
    fi
    return 0
}

# ── AI providers ──────────────────────────────────────────────────────────────

# eq_fresh_install: true only when Docker answered and this project's database volume is not there (a first
# installation; see compose_project_is_fresh). A volume that exists, or any doubt (Docker not answering), is false: an
# installation that may hold data, with keys entered in the application, is never switched to test mode.
eq_fresh_install() {
    local project
    project="$(compose_project_env_value "$EQ_FILE")"
    project="${project:-${COMPOSE_PROJECT_NAME:-}}"
    compose_project_is_fresh "$project"
}

eq_question_ai() {
    local key value current label
    for key in ANTHROPIC_API_KEY OPENAI_API_KEY GOOGLE_API_KEY DEEPSEEK_API_KEY XAI_API_KEY MISTRAL_API_KEY PERPLEXITY_API_KEY; do
        case "$key" in
            ANTHROPIC_API_KEY) label="Anthropic API key (needed for the AI)" ;;
            OPENAI_API_KEY) label="OpenAI API key (also used for embeddings and voice)" ;;
            GOOGLE_API_KEY) label="Google Gemini API key" ;;
            DEEPSEEK_API_KEY) label="DeepSeek API key" ;;
            XAI_API_KEY) label="xAI (Grok) API key" ;;
            MISTRAL_API_KEY) label="Mistral API key" ;;
            *) label="Perplexity API key (real-time web research)" ;;
        esac
        current="$(eq_current "$key")"
        eq_ask_secret value "$label" "$current"
        eq_set "$key" "$value" ""
    done
    current="$(eq_current MODEL_PROVIDER_OVERRIDE)"
    if [ "$current" = "ollama" ]; then
        eq_ask_text value "Ollama URL" "$(eq_current OLLAMA_BASE_URL http://host.docker.internal:11434)" "http://host.docker.internal:11434"
        eq_set OLLAMA_BASE_URL "$value" http://host.docker.internal:11434
        eq_ask_text value "Ollama model" "$(eq_current OLLAMA_DEFAULT_MODEL llama3.2)" "llama3.2"
        eq_set OLLAMA_DEFAULT_MODEL "$value" llama3.2
    fi
    # A first installation with no AI key at all starts in test mode; an installation that may hold keys entered in
    # the application is left as it is. A key newly added switches test mode off.
    local any_key=0 new_key=0 final
    for key in $EQ_AI_KEYS; do
        final="$(eq_current "$key")"
        if [ -n "$final" ]; then any_key=1; fi
        if [ -n "$final" ] && [ -z "$(eq_file_value "$key")" ]; then new_key=1; fi
    done
    if [ "$any_key" = "0" ] && [ -z "$current" ]; then
        if eq_fresh_install; then
            eq_queue MODEL_PROVIDER_OVERRIDE mock
            warn "No AI key is set, so the AI runs in test mode (no real answers) for now. To add a key later, run: bash installer/install.sh --reconfigure"
        else
            warn "This file holds no AI key. Keys added in the application are used as they are, and nothing was switched to test mode. If you have not added a key there either, add one here or in the application."
        fi
    elif [ "$any_key" = "1" ] && [ "$new_key" = "1" ] && [ "$current" = "mock" ]; then
        eq_queue MODEL_PROVIDER_OVERRIDE ""
        info "An AI key was added, so test mode (MODEL_PROVIDER_OVERRIDE=mock) is switched off."
    fi
    return 0
}

# ── Email delivery ────────────────────────────────────────────────────────────

eq_question_email() {
    local provider choice key sender current_key current_sender final_key final_sender
    provider="$(eq_current EMAIL_PROVIDER mock)"
    echo ""
    echo "  Email delivery (trial and license reminders, approval alerts, briefings):"
    case "$provider" in
        mock|sendgrid|"") ;;
        *)
            info "Email is set up through ${provider}; it is kept as it is."
            return 0
            ;;
    esac
    echo "  1) Skip -- reminders appear in the app and via Telegram only"
    echo "  2) SendGrid (needs an API key and a sender address verified in SendGrid)"
    if [ "$provider" = "sendgrid" ]; then choice=2; else choice=1; fi
    eq_ask_choice choice "Email option" "$choice" 2
    if [ "$choice" = "1" ]; then
        eq_set EMAIL_PROVIDER mock mock
        return 0
    fi
    current_key="$(eq_current SENDGRID_API_KEY)"
    current_sender="$(eq_current EMAIL_FROM_ADDRESS)"
    eq_ask_secret key "SendGrid API key" "$current_key"
    eq_ask_text sender "Sender address verified in SendGrid" "$current_sender" "" eq_valid_email
    final_key="$key"
    final_sender="$sender"
    if [ "$final_key" != "$current_key" ] && ! [[ "$final_key" =~ ^[A-Za-z0-9._-]*$ ]]; then
        warn "That SendGrid key has characters it cannot have, so the current one is kept."
        final_key="$current_key"
    fi
    if [ -n "$final_key" ] && [ -n "$final_sender" ]; then
        eq_set SENDGRID_API_KEY "$final_key" ""
        eq_set EMAIL_FROM_ADDRESS "$final_sender" ""
        eq_set EMAIL_PROVIDER sendgrid mock
    else
        warn "A SendGrid API key and a sender address are both needed -- email stays off."
        eq_set EMAIL_PROVIDER mock mock
    fi
    return 0
}

# ── Voice ─────────────────────────────────────────────────────────────────────

eq_voice_number() {
    case "$1" in
        elevenlabs) echo 1 ;;
        openai) echo 2 ;;
        voicebox) echo 3 ;;
        *) echo 4 ;;
    esac
    return 0
}

eq_question_voice() {
    local now choice key voice_id url openai_key changed
    now="$(eq_voice_number "$(eq_current TTS_PROVIDER mock)")"
    echo ""
    echo "  Voice (speech-to-text + spoken responses):"
    echo "  1) ElevenLabs (best quality speech, needs an API key)"
    echo "  2) OpenAI (speech-to-text and spoken responses, needs your OpenAI API key)"
    echo "  3) Voicebox (local/self-hosted, free, needs a URL to your own instance)"
    echo "  4) Skip -- no voice for now"
    eq_ask_choice choice "Voice option" "$now" 4
    # The voice settings are written only for a choice that differs from the file: Enter never replaces a provider
    # (for example a speech-to-text provider set by hand) with the one the choice implies.
    if [ "$choice" != "$now" ]; then changed=1; else changed=0; fi
    case "$choice" in
        1)
            eq_ask_secret key "ElevenLabs API key" "$(eq_current ELEVENLABS_API_KEY)"
            if [ -z "$key" ]; then
                if [ "$changed" = "1" ]; then
                    warn "No ElevenLabs key is set -- voice stays off."
                    eq_set TTS_PROVIDER mock mock
                    eq_set STT_PROVIDER mock mock
                else
                    warn "No ElevenLabs key is stored in this file. The voice settings are left as they are."
                fi
            else
                eq_set ELEVENLABS_API_KEY "$key" ""
                eq_ask_text voice_id "ElevenLabs voice ID (blank uses their default voice)" "$(eq_current ELEVENLABS_VOICE_ID)" ""
                eq_set ELEVENLABS_VOICE_ID "$voice_id" ""
                if [ "$changed" = "1" ]; then
                    eq_set TTS_PROVIDER elevenlabs mock
                    openai_key="$(eq_current OPENAI_API_KEY)"
                    if [ -n "$openai_key" ]; then eq_set STT_PROVIDER openai mock; else eq_set STT_PROVIDER mock mock; fi
                fi
            fi
            ;;
        2)
            openai_key="$(eq_current OPENAI_API_KEY)"
            if [ -z "$openai_key" ]; then
                eq_ask_secret openai_key "OpenAI API key (used for both speech-to-text and spoken responses)" ""
                eq_set OPENAI_API_KEY "$openai_key" ""
            fi
            if [ -z "$openai_key" ] && [ "$changed" = "1" ]; then
                warn "No OpenAI key is set -- voice stays off."
                eq_set TTS_PROVIDER mock mock
                eq_set STT_PROVIDER mock mock
            elif [ -z "$openai_key" ]; then
                warn "No OpenAI key is stored in this file. The voice settings are left as they are."
            elif [ "$changed" = "1" ]; then
                eq_set TTS_PROVIDER openai mock
                eq_set STT_PROVIDER openai mock
            fi
            ;;
        3)
            eq_ask_text url "Voicebox URL" "$(eq_current VOICEBOX_API_URL http://voicebox:17493)" "http://voicebox:17493"
            eq_set VOICEBOX_API_URL "$url" http://voicebox:17493
            if [ "$changed" = "1" ]; then
                eq_set TTS_PROVIDER voicebox mock
                eq_set STT_PROVIDER voicebox mock
            fi
            ;;
        *)
            if [ "$changed" = "1" ]; then
                eq_set TTS_PROVIDER mock mock
                eq_set STT_PROVIDER mock mock
            fi
            ;;
    esac
    return 0
}

# ── Port, folders, Telegram ───────────────────────────────────────────────────

eq_question_port() {
    local port
    eq_ask_text port "Frontend port" "$(eq_current FRONTEND_PORT 3000)" "3000" eq_valid_port
    eq_set FRONTEND_PORT "${port:-3000}" 3000
    return 0
}

eq_question_folders() {
    local folder external token chat
    echo ""
    echo "  Backups and recovery: protection against losing this computer is finished in the application"
    echo "  ('Protect your business'). The two folders below are optional."
    eq_ask_text folder "Backup folder on this computer" "$(eq_current BACKUP_HOST_PATH ./backups)" "./backups" eq_valid_backup_folder
    # Inside WSL a Windows path is saved as the path Linux uses for it.
    folder="$(backup_folder_local_path "${folder:-./backups}")"
    eq_set BACKUP_HOST_PATH "$folder" ./backups
    eq_ask_text external "External folder for recovery points (second disk, USB drive or mounted share)" "$(eq_current RECOVERY_EXTERNAL_PATH ./backups-external)" "./backups-external" eq_valid_recovery_folder
    external="$(backup_folder_local_path "${external:-./backups-external}")"
    eq_set RECOVERY_EXTERNAL_PATH "$external" ./backups-external
    echo ""
    eq_ask_secret token "Telegram bot token (optional, for mobile approvals)" "$(eq_current TELEGRAM_BOT_TOKEN)"
    eq_set TELEGRAM_BOT_TOKEN "$token" ""
    eq_ask_text chat "Telegram owner chat ID (optional)" "$(eq_current TELEGRAM_OWNER_CHAT_ID)" ""
    eq_set TELEGRAM_OWNER_CHAT_ID "$chat" ""
    return 0
}

# ── Values derived from an answer ─────────────────────────────────────────────

# eq_derive <KEY> <old derived> <new derived> [require_present]: when the answer a value comes from changed, the
# value follows it only if the file still holds the old derivation (or nothing); a value edited by hand is kept and
# mentioned. require_present=1 leaves a key the file does not have alone.
eq_derive() {
    local key="$1" old="$2" new="$3" require="${4:-0}" current
    if [ "$old" = "$new" ]; then return 0; fi
    if [ "$require" = "1" ] && ! eq_has_key "$key"; then return 0; fi
    current="$(eq_file_value "$key")"
    if [ -n "$(eq_pending "$key")" ]; then return 0; fi
    if [ -z "$current" ] || [ "$current" = "$old" ]; then
        eq_queue "$key" "$new"
    else
        EQ_MANUAL[${#EQ_MANUAL[@]}]="$key"
    fi
    return 0
}

# eq_origin_for <domain> <port> <what 'api'|'origin'>: the value install.sh derives from the address.
eq_origin_for() {
    if [ "$1" != "localhost" ] && [ -n "$1" ]; then
        printf 'https://%s' "$1"
    elif [ "$3" = "api" ]; then
        printf 'http://localhost:8000'
    else
        printf 'http://localhost:%s' "$2"
    fi
    return 0
}

eq_apply_derived() {
    local old_domain="$1" old_port="$2" old_owner="$3" old_email="$4"
    local new_domain new_port new_owner new_email
    new_domain="$(eq_current DOMAIN localhost)"
    new_port="$(eq_current FRONTEND_PORT 3000)"
    new_owner="$(eq_current OWNER_NAME Owner)"
    new_email="$(eq_current OWNER_EMAIL)"
    eq_derive API_BASE_URL "$(eq_origin_for "$old_domain" "$old_port" api)" "$(eq_origin_for "$new_domain" "$new_port" api)"
    eq_derive ALLOWED_ORIGINS "$(eq_origin_for "$old_domain" "$old_port" origin)" "$(eq_origin_for "$new_domain" "$new_port" origin)"
    eq_derive VITE_OWNER_NAME "$old_owner" "$new_owner" 1
    eq_derive VAPID_EMAIL "mailto:${old_email:-admin@example.com}" "mailto:${new_email:-admin@example.com}" 1
    if [ "$EQ_ASKED_TLS" = "0" ]; then
        eq_derive ACME_EMAIL "${old_email:-admin@example.com}" "${new_email:-admin@example.com}"
    fi
    return 0
}

# ── Writing the file ──────────────────────────────────────────────────────────

# eq_backup_env: copies .env to .env.backup-<time> (owner only) and prints the path.
eq_backup_env() {
    local stamp backup count=1 previous_umask
    stamp="$(date +%Y%m%d-%H%M%S)"
    backup="${EQ_FILE}.backup-${stamp}"
    while [ -e "$backup" ]; do
        backup="${EQ_FILE}.backup-${stamp}-${count}"
        count=$((count + 1))
    done
    previous_umask="$(umask)"
    umask 077
    if ! cp -p "$EQ_FILE" "$backup" 2>/dev/null; then
        umask "$previous_umask"
        return 1
    fi
    umask "$previous_umask"
    harden_env_permissions "$backup" >/dev/null 2>&1 || true
    printf '%s' "$backup"
    return 0
}

# eq_restore_locale <had LC_ALL 0|1> <value>: puts LC_ALL back the way eq_write_file found it.
eq_restore_locale() {
    if [ "$1" = "1" ]; then LC_ALL="$2"; else unset LC_ALL; fi
    return 0
}

# eq_write_file: rewrites the file with the queued changes through a temporary file beside it, then renames it over
# the original. Unknown keys, comments, ordering and the line endings stay.
eq_write_file() {
    local file="$EQ_FILE" tmp line body cr="" eol="" i key matched previous_umask had_lc=0 saved_lc="" status=0
    # The file is copied byte by byte (LC_ALL=C), so a line that is not valid UTF-8 comes out as it went in.
    if [ -n "${LC_ALL+x}" ]; then had_lc=1; saved_lc="$LC_ALL"; fi
    LC_ALL=C
    previous_umask="$(umask)"
    umask 077
    tmp="$(mktemp "${file}.tmp.XXXXXX")" || { umask "$previous_umask"; eq_restore_locale "$had_lc" "$saved_lc"; return 1; }
    umask "$previous_umask"
    chmod 600 "$tmp" 2>/dev/null || true
    if [[ "$(head -c 8192 "$file")" == *$'\r'* ]]; then eol=$'\r'; fi
    while IFS= read -r line || [ -n "$line" ]; do
        cr=""
        body="$line"
        if [[ "$body" == *$'\r' ]]; then
            cr=$'\r'
            body="${body%$'\r'}"
        fi
        matched=0
        i=0
        while [ "$i" -lt "${#EQ_KEYS[@]}" ]; do
            key="${EQ_KEYS[$i]}"
            if [[ "$body" == "${key}="* ]]; then
                printf '%s%s\n' "${key}=$(eq_format_value "${EQ_VALS[$i]}")" "$cr" >> "$tmp"
                EQ_WRITTEN[$i]=1
                matched=1
                break
            fi
            i=$((i + 1))
        done
        if [ "$matched" = "0" ]; then printf '%s\n' "$line" >> "$tmp"; fi
    done < "$file"
    i=0
    while [ "$i" -lt "${#EQ_KEYS[@]}" ]; do
        if [ "${EQ_WRITTEN[$i]}" = "0" ]; then
            printf '%s%s\n' "${EQ_KEYS[$i]}=$(eq_format_value "${EQ_VALS[$i]}")" "$eol" >> "$tmp"
            EQ_WRITTEN[$i]=1
        fi
        i=$((i + 1))
    done
    if ! mv -f "$tmp" "$file"; then
        rm -f "$tmp"
        status=1
    else
        harden_env_permissions "$file" >/dev/null 2>&1 || true
    fi
    eq_restore_locale "$had_lc" "$saved_lc"
    return "$status"
}

eq_apply() {
    local names="" i=0 backup
    if [ "${#EQ_KEYS[@]}" -eq 0 ]; then
        info "No settings changed: your .env stays exactly as it is."
    else
        while [ "$i" -lt "${#EQ_KEYS[@]}" ]; do
            names="${names:+${names}, }${EQ_KEYS[$i]}"
            i=$((i + 1))
        done
        info "These settings will change in .env: ${names}"
        backup="$(eq_backup_env)" || fail "Your .env could not be copied to a backup, so it was not changed. Copy it somewhere safe, then run the installer again."
        eq_write_file || fail "Your .env could not be updated, so it was left as it was. The copy ${backup} is unchanged."
        success ".env updated. The previous file is saved as ${backup}."
    fi
    i=0
    while [ "$i" -lt "${#EQ_MANUAL[@]}" ]; do
        warn "${EQ_MANUAL[$i]} was set by hand, so it was not changed to follow your new answers. Edit it in .env if the address or name changed."
        i=$((i + 1))
    done
    return 0
}

# ── The choice between keeping and starting over ──────────────────────────────

# eq_confirm_start_over: a database volume of this Docker project is still there, so new database and Redis
# passwords would not match it. The person types the project name to go on; anything else keeps the settings.
eq_confirm_start_over() {
    local project typed=""
    project="$(compose_project_env_value "$EQ_FILE")"
    project="${project:-${COMPOSE_PROJECT_NAME:-}}"
    if [ -z "$project" ] || ! compose_project_has_data "$project"; then return 0; fi
    warn "This computer already holds the database of the Docker project '${project}'. A new file would get new database and Redis passwords, but the database keeps the password it was created with, so ${BRAND_NAME} could not connect to it."
    warn "Your data would stay where it is. To really start empty you would also have to remove the volume ${project}_pgdata (this deletes the data)."
    eq_prompt typed "  Type the project name (${project}) to start over anyway, or press Enter to keep your settings: " 0
    typed="$(eq_trim "$typed")"
    [ "$typed" = "$project" ]
}

env_questions_existing() {
    local choice backup
    EQ_FILE=".env"
    EQ_RESULT="kept"
    EQ_KEYS=()
    EQ_VALS=()
    EQ_WRITTEN=()
    EQ_MANUAL=()
    EQ_EOF=0
    EQ_ASKED_TLS=0
    echo ""
    echo "  A settings file (.env) already exists in this folder."
    echo "  1) Keep my settings and review them (recommended)"
    echo "     Every question below shows the value from your file. Press Enter to keep it."
    echo "     Passwords and keys the installer generated are never asked and never replaced."
    echo "  2) Start over with a new file"
    echo "     The old file is saved as .env.backup-<date and time>. Credentials stored under its"
    echo "     CREDENTIAL_ENCRYPTION_KEY cannot be read with a new key."
    eq_ask_choice choice "Select" 1 2
    if [ "$choice" = "2" ]; then
        if eq_confirm_start_over; then
            backup="$(eq_backup_env)" || fail "Your .env could not be copied to a backup, so it was not replaced. Copy it somewhere safe, then run the installer again."
            warn "The previous .env was saved as ${backup}. Keep it: credentials stored under its CREDENTIAL_ENCRYPTION_KEY cannot be read with the new key."
            EQ_RESULT="restart"
            return 0
        fi
        info "Keeping your settings and reviewing them instead."
    fi
    env_questions_review
    return 0
}

# env_questions_review: the review questions on the existing file, then the answers are applied to it in place
# (eq_apply keeps the .env.backup-<time> copy when anything changes). The caller has reset the EQ_* state.
env_questions_review() {
    local old_domain old_port old_owner old_email
    old_domain="$(eq_current DOMAIN localhost)"
    old_port="$(eq_current FRONTEND_PORT 3000)"
    old_owner="$(eq_current OWNER_NAME Owner)"
    old_email="$(eq_current OWNER_EMAIL)"
    echo ""
    info "Reviewing your settings. Press Enter to keep a value."
    eq_question_plan
    eq_question_owner
    eq_question_address
    eq_question_ai
    eq_question_email
    eq_question_voice
    eq_question_port
    eq_question_folders
    eq_apply_derived "$old_domain" "$old_port" "$old_owner" "$old_email"
    eq_apply
    return 0
}

# env_questions_reconfigure: "review settings and restart" (install.sh --reconfigure). Only the review questions
# run: there is no choice to start over, and nothing but the keys a question owns is written.
env_questions_reconfigure() {
    EQ_FILE=".env"
    EQ_RESULT="kept"
    EQ_KEYS=()
    EQ_VALS=()
    EQ_WRITTEN=()
    EQ_MANUAL=()
    EQ_EOF=0
    EQ_ASKED_TLS=0
    env_questions_review
    return 0
}
