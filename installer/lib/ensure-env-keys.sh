# shellcheck shell=bash
# ensure-env-keys.sh -- append any missing known .env keys with a safe
# default, without ever touching a key that's already present.
#
# Upgrade scripts only ever rewrite the EREZAGENT_VERSION= line -- deliberately
# minimal, to avoid clobbering anything a customer has customized. That means
# a new optional key added in a later release (e.g. PAYPAL_WEBHOOK_ID in
# v3.85.0) never reaches an existing .env on upgrade. install.sh's own
# "keep existing .env" path (declining the overwrite prompt) had the exact
# same gap until v4.32.0 -- this file's functions are now called from both
# places against the shared list in known-env-keys.sh.
#
# Usage: ensure_env_keys <path> "KEY1=default1" "KEY2=default2" ...
# Idempotent -- safe to call on every upgrade, every release.
#
# This file also provides repair_env_secrets (below) for the handful of keys
# that need a real generated value rather than a static default.

# sed_inplace <expression> <file> -- (LC_ALL=C: a file that is not valid UTF-8 is edited byte by byte) edit a file in place on GNU sed (Linux, Git
# Bash) and BSD sed (macOS) alike: `sed -i "expr" file` is GNU-only, because BSD
# sed reads the expression as the backup suffix. The result is written back with
# `cat >`, so the file keeps its permissions and ownership. Where sed accepts -b
# (GNU sed, a no-op outside Windows), it is passed so Git Bash on Windows does
# not strip the CR of a CRLF file; BSD sed and BusyBox sed do not get it.
# A CRLF file stays CRLF: the CR is an ordinary character to sed, so an
# expression like s|^KEY=.*|KEY=value| replaces it together with the old value;
# when the original used CRLF, a second pass puts the CR back on every line.
sed_inplace() {
  local expr="${1:-}" file="${2:-}" tmp tmp2 binary="" cr="" restore=""
  [ -f "$file" ] || return 1
  tmp="$(mktemp)" || return 1
  if sed -b p /dev/null > /dev/null 2>&1; then binary="-b"; fi
  if [[ "$(head -c 8192 "$file")" == *$'\r'* ]]; then cr=$'\r'; fi
  # $binary is either empty or the single flag -b, so it is left unquoted.
  # shellcheck disable=SC2086
  if ! LC_ALL=C sed $binary "$expr" "$file" > "$tmp"; then
    rm -f "$tmp"
    return 1
  fi
  if [ -n "$cr" ]; then
    tmp2="$(mktemp)" || { rm -f "$tmp"; return 1; }
    restore="s/${cr}*\$/${cr}/"
    # A last line without a newline had no CR to begin with.
    if [ -n "$(tail -c 1 "$file")" ]; then restore="${restore};\$s/${cr}\$//"; fi
    # shellcheck disable=SC2086
    if ! LC_ALL=C sed $binary "$restore" "$tmp" > "$tmp2"; then
      rm -f "$tmp" "$tmp2"
      return 1
    fi
    mv -f "$tmp2" "$tmp"
  fi
  cat "$tmp" > "$file"
  rm -f "$tmp"
  return 0
}

_eek_impl_ensure_env_keys() {
  local target="${1:-.env}"
  shift || true
  if [ ! -f "$target" ]; then return 0; fi

  local added=0
  local pair key cr=""
  # A CRLF .env (edited on Windows) gets CRLF on the keys appended to it, so the
  # file never ends up with mixed line endings.
  if [[ "$(head -c 8192 "$target")" == *$'\r'* ]]; then cr=$'\r'; fi
  # A hand-edited .env may not end with a newline; appending straight after
  # it would glue the first new key onto the last existing line.
  if [ -s "$target" ] && [ -n "$(tail -c 1 "$target")" ]; then
    printf '%s\n' "$cr" >> "$target"
  fi
  # Read the file once and match in-shell: one grep per key is slow when the
  # list holds ~180 keys and forking is expensive (Git Bash on Windows).
  local content
  content=$'\n'"$(cat "$target" 2>/dev/null)"
  for pair in "$@"; do
    key="${pair%%=*}"
    if [[ "$content" != *$'\n'"${key}="* ]]; then
      printf '%s%s\n' "$pair" "$cr" >> "$target"
      added=$((added + 1))
    fi
  done

  if [ "$added" -gt 0 ]; then
    info "Added ${added} new key(s) to ${target} (defaults -- edit to configure)."
  fi
  return 0
}

# fill_blank_env_keys -- set a known key to its default only when the key is
# present but blank (KEY=, KEY="" or KEY='' with optional trailing spaces).
#
# ensure_env_keys above only ever ADDS missing keys, so a key an earlier
# installer wrote as a blank placeholder (for example LICENSE_PUBLIC_KEY=)
# would keep that blank forever. A key with ANY non-blank value is never
# touched, so an operator override always survives. CRLF line endings are
# preserved; the file is rewritten in place (cat >) so its permissions are
# unchanged, and only when something was actually filled. Values are written with printf, never
# echo or sed, so backslash sequences such as \n stay literal.
#
# Usage: fill_blank_env_keys <path> "KEY1=default1" "KEY2=default2" ...
# Idempotent -- once a key has a value, later runs change nothing.
_eek_impl_fill_blank_env_keys() {
  local target="${1:-.env}"
  shift || true
  if [ ! -f "$target" ] || [ "$#" -eq 0 ]; then return 0; fi

  local tmp filled=0 line body cr pair key value matched
  tmp="$(mktemp)"
  while IFS= read -r line || [ -n "$line" ]; do
    cr=""
    body="$line"
    if [[ "$body" == *$'\r' ]]; then
      cr=$'\r'
      body="${body%$'\r'}"
    fi
    matched=0
    for pair in "$@"; do
      key="${pair%%=*}"
      value="${pair#*=}"
      if [[ "$body" == "${key}="* ]]; then
        local current="${body#"${key}="}"
        # Blank = only whitespace, or an empty quoted pair.
        local trimmed="${current//[[:space:]]/}"
        if [ -z "$trimmed" ] || [ "$trimmed" = '""' ] || [ "$trimmed" = "''" ]; then
          printf '%s%s\n' "${key}=${value}" "$cr" >> "$tmp"
          filled=$((filled + 1))
          matched=1
        fi
        break
      fi
    done
    if [ "$matched" -eq 0 ]; then
      printf '%s%s\n' "$body" "$cr" >> "$tmp"
    fi
  done < "$target"

  if [ "$filled" -gt 0 ]; then
    cat "$tmp" > "$target"
    info "Filled ${filled} blank key(s) in ${target} with the shipped default."
  fi
  rm -f "$tmp"
  return 0
}

# _env_value <file> <key> -- the value of KEY in the file, without CR, quotes or
# surrounding spaces; empty when the key is absent. When the key appears more
# than once the last one counts, as it does for docker compose's env_file.
_eek_impl__env_value() {
  local raw
  raw="$(grep "^${2}=" "$1" 2>/dev/null | tail -n1 | cut -d= -f2- | tr -d $'\r' || true)"
  raw="$(printf '%s' "$raw" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  case "$raw" in
    \"*|\'*) ;;
    *) raw="$(printf '%s' "$raw" | sed 's/[[:space:]][[:space:]]*#.*$//;s/[[:space:]]*$//')" ;;
  esac
  printf '%s' "$raw" | tr -d '"'"'"''
}

# _env_key_is_blank <file> <key> -- true when the key is present and its value is empty: KEY=, KEY="" or KEY='',
# with optional spaces, and with a CRLF line ending (the CR is a space character to grep).
_eek_impl__env_key_is_blank() {
  grep -Eq "^${2}=[[:space:]]*(\"\"|'')?[[:space:]]*$" "$1" 2>/dev/null
}

# _env_key_is_blank_or_missing <file> <key> -- true when the key has no value: absent or blank.
_eek_impl__env_key_is_blank_or_missing() {
  if grep -q "^${2}=" "$1" 2>/dev/null; then
    _env_key_is_blank "$1" "$2"
  else
    return 0
  fi
}

# fill_env_from_template <target> <template> -- complete a .env from a complete one: a key the target sets to a
# value keeps it; a key the target has blank (KEY=, KEY="" or KEY='') takes the template's value; a key the target
# does not have is appended with the template's value. Comments and the order of the target are kept, and so are its
# line endings. Rewritten in place (cat >), so its permissions stay. Values pass through awk as text, never through a
# shell or sed.
_eek_impl_fill_env_from_template() {
  local target="${1:-}" template="${2:-}" cr="" merged
  [ -f "$target" ] && [ -f "$template" ] || return 1
  if [[ "$(head -c 8192 "$target")" == *$'\r'* ]]; then cr=$'\r'; fi
  merged="$(awk -v cr="$cr" '
    function is_blank(v) { return v ~ /^[ \t]*$/ || v ~ /^[ \t]*""[ \t]*$/ || v ~ /^[ \t]*'"''"'[ \t]*$/ }
    FNR == NR {
      line = $0; sub(/\r$/, "", line)
      if (line ~ /^[A-Za-z_][A-Za-z0-9_]*=/) {
        eq = index(line, "="); k = substr(line, 1, eq - 1)
        if (!(k in tv)) { tv[k] = substr(line, eq + 1); order[++n] = k }
      }
      next
    }
    {
      line = $0; sub(/\r$/, "", line)
      # A byte-order mark (a file saved by Windows Notepad) is dropped: the shell and Docker read the first key
      # without it.
      if (FNR == 1 && substr(line, 1, 3) == "\357\273\277") line = substr(line, 4)
      if (line ~ /^[A-Za-z_][A-Za-z0-9_]*=/) {
        eq = index(line, "="); k = substr(line, 1, eq - 1)
        v = substr(line, eq + 1)
        if (is_blank(v) && (k in tv) && !is_blank(tv[k]) && !(k in seen)) {
          seen[k] = 1; print substr(line, 1, eq) tv[k] cr; next
        }
        seen[k] = 1
      }
      print line cr
    }
    END { for (i = 1; i <= n; i++) { k = order[i]; if (!(k in seen)) print k "=" tv[k] cr } }
  ' "$template" "$target")" || return 1
  [ -n "$merged" ] || return 1
  printf '%s\n' "$merged" > "$target"
}

# _url_encode <text> -- percent-encodes every character that is not unreserved, so a password that holds @, : or /
# stays one piece of a database URL.
_url_encode() {
  local text="${1:-}" i char out=""
  for ((i = 0; i < ${#text}; i++)); do
    char="${text:i:1}"
    case "$char" in
      [A-Za-z0-9._~-]) out="${out}${char}" ;;
      *) out="${out}$(printf '%%%02X' "'${char}")" ;;
    esac
  done
  printf '%s' "$out"
}

# repair_env_startup_guards -- make an existing .env pass the API's and worker's
# startup checks (backend/api/startup_guards.py). Those checks refuse to start a
# production process with the licence gate switched off, authentication
# disabled, or a signing secret that is short or a placeholder. Older
# env.example files shipped LICENSE_MODE=dev as the default, so an .env that
# was kept from an older install crash-looped the api on every start. Nothing
# is touched when APP_ENV=development. Idempotent.
#
#   LICENSE_MODE=dev      -> local when LICENSE_FILE_PATH is set, else evaluation
#   DISABLE_AUTH=true     -> false
#   JWT_SECRET_KEY / EREZAGENT_API_KEY set but under 32 characters or a
#                         placeholder -> a freshly generated value
#   LICENSE_TEST_NOW set outside a test or demo installation -> blank (this one
#                         also when APP_ENV=development)
#   VENDOR_CONTACT_EMAIL / VENDOR_RENEWAL_URL still at the default of an earlier
#                         release -> the current default (also when
#                         APP_ENV=development; any other value is kept)
#
# Usage: repair_env_startup_guards <path>
_eek_impl_repair_env_startup_guards() {
  local env_file="${1:-.env}"
  [ -f "$env_file" ] || return 0

  # The API treats exactly "development" as development and an unset APP_ENV as
  # production. The licence and secret checks apply to production, prod and live
  # only; the authentication switch applies to every other value.
  local app_env production_like=0
  app_env="$(_env_value "$env_file" APP_ENV)"
  app_env="${app_env:-production}"

  # The licence test clock is for test and demo installations only; the API and
  # the worker refuse to start with it anywhere else, development included.
  local test_now
  test_now="$(_env_value "$env_file" LICENSE_TEST_NOW)"
  if [ -n "$test_now" ]; then
    case "$(printf '%s' "$app_env" | tr '[:upper:]' '[:lower:]')" in
      test|demo) ;;
      *)
        sed_inplace "s|^LICENSE_TEST_NOW=.*|LICENSE_TEST_NOW=|" "$env_file"
        harden_env_permissions "$env_file"
        info "LICENSE_TEST_NOW is only for test and demo installations; removed its value."
        ;;
    esac
  fi

  # The vendor contact defaults of earlier releases (a personal mailbox and a placeholder page)
  # become the current ones; the same pairs as startup_guard_repair.py and ensure-env-keys.ps1.
  local vendor_pair vendor_key vendor_retired vendor_current vendor_value
  for vendor_pair in \
    "VENDOR_CONTACT_EMAIL|erez.rozenbaum@gmail.com|billing@erezagent.com" \
    "VENDOR_RENEWAL_URL|https://www.erezagent.com|https://license.erezagent.com"; do
    IFS='|' read -r vendor_key vendor_retired vendor_current <<< "$vendor_pair"
    vendor_value="$(_env_value "$env_file" "$vendor_key" | tr '[:upper:]' '[:lower:]')"
    vendor_value="${vendor_value%/}"
    if [ "$vendor_value" = "$vendor_retired" ]; then
      sed_inplace "s|^${vendor_key}=.*|${vendor_key}=${vendor_current}|" "$env_file"
      harden_env_permissions "$env_file"
      info "${vendor_key} held the default of an earlier release; set ${vendor_key}=${vendor_current}."
    fi
  done

  if [ "$app_env" = "development" ]; then return 0; fi
  case "$(printf '%s' "$app_env" | tr '[:upper:]' '[:lower:]')" in
    production|prod|live) production_like=1 ;;
  esac

  local mode license_file new_mode
  mode="$(_env_value "$env_file" LICENSE_MODE | tr '[:upper:]' '[:lower:]')"
  if [ "$production_like" = "1" ] && [ "$mode" = "dev" ]; then
    license_file="$(_env_value "$env_file" LICENSE_FILE_PATH)"
    if [ -n "$license_file" ]; then new_mode="local"; else new_mode="evaluation"; fi
    sed_inplace "s|^LICENSE_MODE=.*|LICENSE_MODE=${new_mode}|" "$env_file"
    harden_env_permissions "$env_file"
    info "LICENSE_MODE=dev is not allowed outside development; set LICENSE_MODE=${new_mode}."
  fi

  local disable_auth
  disable_auth="$(_env_value "$env_file" DISABLE_AUTH | tr '[:upper:]' '[:lower:]')"
  case "$disable_auth" in
    true|1|yes|on|y|t) disable_auth="true" ;;
  esac
  if [ "$disable_auth" = "true" ]; then
    sed_inplace "s|^DISABLE_AUTH=.*|DISABLE_AUTH=false|" "$env_file"
    harden_env_permissions "$env_file"
    info "DISABLE_AUTH was on; set DISABLE_AUTH=false. Sign in with ADMIN_USERNAME and ADMIN_PASSWORD from .env."
  fi

  local key value lowered fragment weak new_secret
  for key in JWT_SECRET_KEY EREZAGENT_API_KEY; do
    [ "$production_like" = "1" ] || continue
    value="$(_env_value "$env_file" "$key")"
    [ -n "$value" ] || continue
    weak=0
    if [ "${#value}" -lt 32 ]; then weak=1; fi
    lowered="$(printf '%s' "$value" | tr '[:upper:]' '[:lower:]')"
    for fragment in change_me changeme change-me not_for_production your_secret your-secret placeholder replace_me replace-me; do
      case "$lowered" in *"$fragment"*) weak=1 ;; esac
    done
    if [ "$weak" = "1" ]; then
      new_secret="$(openssl rand -base64 48 | tr -d '=+/' | cut -c1-48)"
      sed_inplace "s|^${key}=.*|${key}=${new_secret}|" "$env_file"
      harden_env_permissions "$env_file"
      if [ "$key" = "JWT_SECRET_KEY" ]; then
        info "JWT_SECRET_KEY was too weak for production; generated a new one (everyone signs in again)."
      else
        info "EREZAGENT_API_KEY was too weak for production; generated a new one (update any script that uses the old key)."
      fi
    fi
  done
  return 0
}

# repair_env_secrets -- backfill a REAL secret for the handful of
# security-critical keys that ensure_env_keys above can only ever add with a
# blank default (a real value can't be a static default -- it must be
# generated). A blank value here means "never configured", not
# "intentionally empty": POSTGRES_APP_PASSWORD blank means RLS enforcement
# (migration 205) stays inert; SANDBOX_EXECUTOR_INTERNAL_TOKEN /
# DOC_RENDERER_INTERNAL_TOKEN blank means those services' own internal-auth
# check 401s every real call forever, silently. Requires harden-env.sh's
# harden_env_permissions and the calling script's own info/success functions
# to already be in scope. Idempotent -- only fills a key that's genuinely
# blank; calling it repeatedly is a no-op past the first real fix.
#
# Usage: repair_env_secrets <path>
_eek_impl_repair_env_secrets() {
  local env_file="${1:-.env}"
  [ -f "$env_file" ] || return 0

  repair_env_startup_guards "$env_file"

  # CREDENTIAL_ENCRYPTION_KEY must be a Fernet key (URL-safe base64 of 32 bytes,
  # 44 characters). Installers before v4.89.1 on Windows generated a key that is
  # not, which made the API restart in a loop. A malformed key cannot have
  # encrypted anything, so replacing it loses no data. A blank key is left alone
  # and a well-formed key is never touched.
  local enc_key
  enc_key="$(grep '^CREDENTIAL_ENCRYPTION_KEY=' "$env_file" | head -n1 | cut -d= -f2- | tr -d $'\r\'"' || true)"
  # A key written in standard base64 ('+' and '/') is the same key as its URL-safe spelling, the only one newer
  # cryptography releases accept. Rewriting the spelling keeps every stored credential readable.
  case "$enc_key" in
    *+*|*/*)
      enc_key="$(printf '%s' "$enc_key" | tr '+/' '-_')"
      sed_inplace "s|^CREDENTIAL_ENCRYPTION_KEY=.*|CREDENTIAL_ENCRYPTION_KEY=${enc_key}|" "$env_file"
      info "CREDENTIAL_ENCRYPTION_KEY is now written in its URL-safe form (the same key)."
      ;;
  esac
  if [ -n "$enc_key" ] && { [ "${#enc_key}" -ne 44 ]       || [ "$(printf '%s' "$enc_key" | tr '_-' '/+' | base64 -d 2>/dev/null | wc -c | tr -d ' ')" -ne 32 ]; }; then
    if [ "${EREZAGENT_RECOVER_MODE:-}" = "1" ]; then
      # A recovery restores data that this key encrypted. A made-up replacement would make every restored
      # credential unreadable for good, so recover mode never replaces it (docs/100 6.3).
      fail "CREDENTIAL_ENCRYPTION_KEY is not a valid key, and it is never replaced during a recovery: the restored credentials depend on it. Nothing was changed."
      return 0
    fi
    info "CREDENTIAL_ENCRYPTION_KEY is not a valid Fernet key; generating a valid one..."
    local new_enc_key
    new_enc_key="$(openssl rand -base64 32 | tr '+/' '-_')"
    sed_inplace "s|^CREDENTIAL_ENCRYPTION_KEY=.*|CREDENTIAL_ENCRYPTION_KEY=${new_enc_key}|" "$env_file"
    harden_env_permissions "$env_file"
    success "Credential encryption key replaced (the old value could not have encrypted anything)."
  fi

  if _env_key_is_blank "$env_file" POSTGRES_APP_PASSWORD; then
    info "Generating app-role database password (Release 2 RLS enforcement)..."
    local pg_app_pass
    pg_app_pass="$(openssl rand -base64 48 | tr -d '=+/' | cut -c1-48)"
    set_env_value "$env_file" POSTGRES_APP_PASSWORD "$pg_app_pass"
    harden_env_permissions "$env_file"
    success "App-role password generated. Migration will provision the role automatically."
  fi

  # The API refuses to start in production with APP_DATABASE_URL empty (startup_guards.py): it would connect as the
  # Postgres superuser and bypass row-level security. A password that is set while the URL is blank or missing (an
  # .env edited by hand, or one whose line ending hid the blank from the check above) gets the URL built from it.
  local app_pass app_user app_db
  app_pass="$(_env_value "$env_file" POSTGRES_APP_PASSWORD)"
  if [ -n "$app_pass" ] && _env_key_is_blank_or_missing "$env_file" APP_DATABASE_URL; then
    app_user="$(_env_value "$env_file" POSTGRES_APP_USER)"
    app_user="${app_user:-erezagent_app}"
    app_db="$(_env_value "$env_file" POSTGRES_DB)"
    app_db="${app_db:-erezagent}"
    set_env_value "$env_file" APP_DATABASE_URL "postgresql+asyncpg://$(_url_encode "$app_user"):$(_url_encode "$app_pass")@db:5432/${app_db}"
    harden_env_permissions "$env_file"
    info "APP_DATABASE_URL was empty while POSTGRES_APP_PASSWORD is set; rebuilt it from the password."
  fi

  if _env_key_is_blank "$env_file" SANDBOX_EXECUTOR_INTERNAL_TOKEN; then
    info "Generating sandbox-executor internal token (was undefined)..."
    local sandbox_token
    sandbox_token="$(openssl rand -base64 48 | tr -d '=+/' | cut -c1-48)"
    sed_inplace "s|^SANDBOX_EXECUTOR_INTERNAL_TOKEN=.*|SANDBOX_EXECUTOR_INTERNAL_TOKEN=${sandbox_token}|" "$env_file"
    harden_env_permissions "$env_file"
    success "Sandbox executor token generated."
  fi

  if _env_key_is_blank "$env_file" DOC_RENDERER_INTERNAL_TOKEN; then
    info "Generating doc-renderer internal token (was undefined)..."
    local doc_renderer_token
    doc_renderer_token="$(openssl rand -base64 48 | tr -d '=+/' | cut -c1-48)"
    sed_inplace "s|^DOC_RENDERER_INTERNAL_TOKEN=.*|DOC_RENDERER_INTERNAL_TOKEN=${doc_renderer_token}|" "$env_file"
    harden_env_permissions "$env_file"
    success "Doc renderer token generated."
  fi

  # v4.107.0: the shared secret of the optional built-in browser sidecar's front (blank refuses every call).
  if _env_key_is_blank "$env_file" PLAYWRIGHT_MCP_TOKEN; then
    info "Generating the built-in browser sidecar token (was undefined)..."
    local playwright_mcp_token
    playwright_mcp_token="$(openssl rand -base64 48 | tr -d '=+/' | cut -c1-48)"
    sed_inplace "s|^PLAYWRIGHT_MCP_TOKEN=.*|PLAYWRIGHT_MCP_TOKEN=${playwright_mcp_token}|" "$env_file"
    harden_env_permissions "$env_file"
    success "Browser sidecar token generated."
  fi

  # v4.121.0: the shared secret of monitoring alerts (blank: Grafana keeps its own Telegram contact point, if
  # the installation file has one, and the application refuses every alert).
  if _env_key_is_blank "$env_file" GRAFANA_ALERT_WEBHOOK_SECRET; then
    info "Generating the monitoring alert secret (was undefined)..."
    local grafana_alert_secret
    grafana_alert_secret="$(openssl rand -base64 48 | tr -d '=+/' | cut -c1-48)"
    sed_inplace "s|^GRAFANA_ALERT_WEBHOOK_SECRET=.*|GRAFANA_ALERT_WEBHOOK_SECRET=${grafana_alert_secret}|" "$env_file"
    harden_env_permissions "$env_file"
    success "Monitoring alert secret generated."
  fi

  # v4.117.0: the shared secret of the data gateway (blank refuses every call, and data sources
  # show as not available).
  if _env_key_is_blank "$env_file" DATA_GATEWAY_INTERNAL_TOKEN; then
    info "Generating the data gateway internal token (was undefined)..."
    local data_gateway_token
    data_gateway_token="$(openssl rand -base64 48 | tr -d '=+/' | cut -c1-48)"
    sed_inplace "s|^DATA_GATEWAY_INTERNAL_TOKEN=.*|DATA_GATEWAY_INTERNAL_TOKEN=${data_gateway_token}|" "$env_file"
    harden_env_permissions "$env_file"
    success "Data gateway token generated."
  fi

  # The three default passwords of the database, Redis and Grafana are rotated by rotate_default_passwords; a caller
  # that must not touch running services yet (the upgrade, before its point of no return) sets
  # EREZAGENT_SKIP_LIVE_ROTATION=1 and calls rotate_default_passwords itself later.
  if [ "${EREZAGENT_SKIP_LIVE_ROTATION:-0}" != "1" ]; then
    rotate_default_passwords "$env_file"
  fi
  return 0
}

# rotate_default_passwords <path> -- see the v4.50.0 note below. Changes a running service's own password, then
# rewrites .env to match, so call it only when changing running services is acceptable.
_eek_impl_rotate_default_passwords() {
  local env_file="${1:-.env}"
  [ -f "$env_file" ] || return 0

  # v4.50.0: rotate POSTGRES_PASSWORD / REDIS_PASSWORD / GRAFANA_ADMIN_PASSWORD
  # out of their known-default placeholder values. Real gap found live:
  # main.py's _refuse_default_credentials() (new in v4.49.0, A02-03) hard-
  # refuses to start the API whenever one of these still resolves to a
  # known placeholder -- but neither install.sh's "keep existing .env" path
  # nor upgrade.sh ever touched these 3 keys before, so a customer whose
  # .env predates this guard hit a startup crash with no remediation path
  # (confirmed live against the real published v4.49.0 image). Postgres and
  # Grafana only apply their admin password at first boot -- rewriting
  # .env alone would desync it from what's already baked into the running
  # service, trading this crash for a real authentication failure instead.
  # So when the service is currently running, its live credential is
  # rotated first (ALTER USER / grafana-cli admin reset-admin-password,
  # both routed through the service's own local trust-authenticated exec,
  # no old password needed); only then is .env rewritten to match. Redis
  # has no such first-boot-only behavior, but IS left running across most
  # of an upgrade -- so its live CONFIG SET requirepass is rotated the same
  # way, not left to a restart that may not happen this run.
  #
  # Real gap found by this release's own independent re-audit: checking
  # only `docker compose ps -q <service>` (running containers only) cannot
  # distinguish "never created" (safe to just rewrite .env -- first boot
  # will consume it) from "created earlier, currently stopped" (NOT safe --
  # Postgres/Grafana already baked a password into that container at its
  # own first boot, and .env alone would desync from it). `-aq` (any state)
  # resolves that: a stopped-but-existing container now fails loudly
  # instead of silently proceeding.
  local pg_pass
  pg_pass="$(_env_value "$env_file" POSTGRES_PASSWORD)"
  if [ "$pg_pass" = "erezagent_dev_change_me" ]; then
    info "Detected default POSTGRES_PASSWORD -- rotating to a real generated value..."
    local new_pg_pass pg_user pg_db rotate_ok
    new_pg_pass="$(openssl rand -base64 48 | tr -d '=+/' | cut -c1-48)"
    pg_user="$(_env_value "$env_file" POSTGRES_USER)"
    pg_user="${pg_user:-erezagent}"
    pg_db="$(_env_value "$env_file" POSTGRES_DB)"
    pg_db="${pg_db:-erezagent}"
    rotate_ok=1
    if [ -n "$(docker compose ps -q db 2>/dev/null)" ]; then
      if ! docker compose exec -T db psql -U "$pg_user" -d "$pg_db" -c "ALTER USER \"${pg_user}\" WITH PASSWORD '${new_pg_pass}';" >/dev/null 2>&1; then
        rotate_ok=0
      fi
    elif [ -n "$(docker compose ps -aq db 2>/dev/null)" ]; then
      # Stopped, not absent -- a live password is already baked in
      # somewhere we can't safely reach right now. Refuse rather than
      # silently desync .env from it.
      rotate_ok=0
    fi
    if [ "$rotate_ok" = "1" ]; then
      sed_inplace "s|^POSTGRES_PASSWORD=.*|POSTGRES_PASSWORD=${new_pg_pass}|" "$env_file"
      sed_inplace "s|^DATABASE_URL=.*|DATABASE_URL=postgresql+asyncpg://${pg_user}:${new_pg_pass}@db:5432/${pg_db}|" "$env_file"
      harden_env_permissions "$env_file"
      success "Postgres password rotated."
    else
      fail "Could not rotate the live Postgres password automatically -- POSTGRES_PASSWORD left unchanged. The API will refuse to start until this is fixed: connect to the db container and run ALTER USER, then update POSTGRES_PASSWORD/DATABASE_URL in .env to match."
    fi
  fi

  local redis_pass
  redis_pass="$(_env_value "$env_file" REDIS_PASSWORD)"
  if [ "$redis_pass" = "changeme_redis_password" ]; then
    info "Detected default REDIS_PASSWORD -- rotating to a real generated value..."
    local new_redis_pass rotate_ok
    new_redis_pass="$(openssl rand -base64 48 | tr -d '=+/' | cut -c1-48)"
    rotate_ok=1
    if [ -n "$(docker compose ps -q redis 2>/dev/null)" ]; then
      if ! docker compose exec -T redis redis-cli -a "$redis_pass" CONFIG SET requirepass "$new_redis_pass" >/dev/null 2>&1; then
        rotate_ok=0
      fi
    fi
    if [ "$rotate_ok" = "1" ]; then
      sed_inplace "s|^REDIS_PASSWORD=.*|REDIS_PASSWORD=${new_redis_pass}|" "$env_file"
      sed_inplace "s|^REDIS_URL=.*|REDIS_URL=redis://:${new_redis_pass}@redis:6379/0|" "$env_file"
      harden_env_permissions "$env_file"
      success "Redis password rotated."
    else
      fail "Could not rotate the live Redis password automatically -- REDIS_PASSWORD left unchanged. The API will refuse to start until this is fixed: connect to the redis container and run CONFIG SET requirepass, then update REDIS_PASSWORD/REDIS_URL in .env to match."
    fi
  fi

  local grafana_pass
  grafana_pass="$(_env_value "$env_file" GRAFANA_ADMIN_PASSWORD)"
  if [ "$grafana_pass" = "admin" ] || [ "$grafana_pass" = "change_me_in_production" ]; then
    info "Detected default GRAFANA_ADMIN_PASSWORD -- rotating to a real generated value..."
    local new_grafana_pass rotate_ok
    new_grafana_pass="$(openssl rand -base64 48 | tr -d '=+/' | cut -c1-48)"
    rotate_ok=1
    if [ -n "$(docker compose ps -q grafana 2>/dev/null)" ]; then
      if ! docker compose exec -T grafana grafana-cli admin reset-admin-password "$new_grafana_pass" >/dev/null 2>&1; then
        rotate_ok=0
      fi
    elif [ -n "$(docker compose ps -aq grafana 2>/dev/null)" ]; then
      # Stopped, not absent -- see the Postgres block above for why this
      # must refuse rather than silently desync .env.
      rotate_ok=0
    fi
    if [ "$rotate_ok" = "1" ]; then
      sed_inplace "s|^GRAFANA_ADMIN_PASSWORD=.*|GRAFANA_ADMIN_PASSWORD=${new_grafana_pass}|" "$env_file"
      harden_env_permissions "$env_file"
      success "Grafana admin password rotated."
    else
      fail "Could not rotate the live Grafana password automatically -- GRAFANA_ADMIN_PASSWORD left unchanged. Grafana will keep using its current password; the API's startup guard will keep refusing to start until this is fixed: connect to the grafana container and run grafana-cli admin reset-admin-password, then update GRAFANA_ADMIN_PASSWORD in .env to match."
    fi
  fi

  return 0
}

# set_env_value <file> <KEY> <value> -- set KEY in an .env file: every existing KEY= line is
# rewritten, and when the key is absent it is appended (a sed substitution alone changes nothing
# for a missing key). The file's own line ending is kept. Used for EREZAGENT_VERSION: an .env
# without that line makes docker compose fall back to the "latest" tag, so an upgrade pulled the
# new images but kept starting the old ones.
_eek_impl_set_env_value() {
  local file="${1:-.env}" key="${2:-}" value="${3:-}" cr="" escaped
  [ -f "$file" ] && [ -n "$key" ] || return 1
  if grep -q "^${key}=" "$file" 2>/dev/null; then
    # \, & and the | delimiter are literal characters of a value, not sed syntax.
    escaped="$(printf '%s' "$value" | sed -e 's/[\\&|]/\\&/g')"
    sed_inplace "s|^${key}=.*|${key}=${escaped}|" "$file"
    return $?
  fi
  if [[ "$(head -c 8192 "$file")" == *$'\r'* ]]; then cr=$'\r'; fi
  if [ -s "$file" ] && [ -n "$(tail -c 1 "$file")" ]; then
    printf '%s\n' "$cr" >> "$file"
  fi
  printf '%s%s\n' "${key}=${value}" "$cr" >> "$file"
}

# activation_code_normalise <text> -- a one-time activation code from the customer portal as it is written to the
# .env: spaces removed, upper case. Prints nothing and returns 1 when the text cannot be a code. The same rule as
# install.ps1 (ConvertTo-ActivationCode) and the web installer (activationCodeValue in envAnswers.ts); the
# application reads it as LICENSE_ACTIVATION_CODE, uses it once and ignores it afterwards.
_eek_impl_activation_code_normalise() {
  local code
  code="$(printf '%s' "${1:-}" | tr -d ' \t\r\n' | tr '[:lower:]' '[:upper:]')"
  [[ "$code" =~ ^[0-9A-Z][0-9A-Z-]{3,62}[0-9A-Z]$ ]] || return 1
  printf '%s' "$code"
}

# write_activation_code <file> <code> -- writes LICENSE_ACTIVATION_CODE (already normalised). The code itself is
# never printed or logged.
_eek_impl_write_activation_code() {
  [ -f "${1:-}" ] && [ -n "${2:-}" ] || return 1
  set_env_value "$1" LICENSE_ACTIVATION_CODE "$2" || return 1
  harden_env_permissions "$1"
}

# activation_code_handover_file <code> -- for a re-run of the installer under sudo: writes the code to a new
# file only this account can read and prints the file's path. The path, never the code, is what goes on the
# command line of the re-run, so the code is in no process list and no sudo log.
activation_code_handover_file() {
  local file
  [ -n "${1:-}" ] || return 1
  file="$(umask 077; mktemp "${TMPDIR:-/tmp}/activation-code.XXXXXXXX")" || return 1
  if ! ( umask 077; printf '%s\n' "$1" > "$file" ); then rm -f "$file"; return 1; fi
  printf '%s' "$file"
}

# activation_code_take_handover <file> -- prints the code a handover file holds and removes the file. Prints
# nothing when the file is not a plain file (a link is never followed) or cannot be read.
activation_code_take_handover() {
  local file="${1:-}" code=""
  [ -n "$file" ] && [ -f "$file" ] && [ ! -L "$file" ] || return 0
  IFS= read -r code < "$file" || true
  rm -f "$file"
  printf '%s' "${code%$'\r'}"
}

# activation_code_state -- one word from the running application about the LICENSE_ACTIVATION_CODE it was
# started with: none (nothing is set), waiting (set, not used yet), used (it can be removed), or unknown when
# the application did not answer. The code itself is never printed.
activation_code_state() {
  local word
  word="$(docker compose exec -T api python -m scripts.activation_code_state 2>/dev/null | tr -d '\r' | tail -n 1)" || word=""
  case "$word" in none|waiting|used) printf '%s' "$word" ;; *) printf 'unknown' ;; esac
}

# activation_code_held <file> -- true when the file carries a value for LICENSE_ACTIVATION_CODE.
activation_code_held() {
  [ -f "${1:-}" ] && grep -Eq '^LICENSE_ACTIVATION_CODE=[^[:space:]]' "$1" 2>/dev/null
}

# clear_used_activation_code [file] [tries] [pause-seconds] -- removes a used activation code from the .env.
# The application reads the code from its environment and cannot write the .env, so the scripts do it: once the
# application says the code was used, the value is blanked in the .env and in every .env.backup-* copy beside
# it that carries the same code. Returns 0 when no code is left in the file, 1 when the code is still waiting
# to be used (or the application did not answer) after <tries> questions. Nothing about the code is printed.
clear_used_activation_code() {
  local file="${1:-.env}" tries="${2:-1}" pause="${3:-0}" line="" copy="" asked=0
  [ -f "$file" ] || return 0
  activation_code_held "$file" || return 0
  while [ "$asked" -lt "$tries" ]; do
    asked=$((asked + 1))
    if [ "$(activation_code_state)" = "used" ]; then
      line="$(grep -m1 '^LICENSE_ACTIVATION_CODE=' "$file" | tr -d '\r')"
      for copy in "$(dirname "$file")"/.env.backup-*; do
        [ -f "$copy" ] && [ ! -L "$copy" ] || continue
        grep -q "^${line}" "$copy" 2>/dev/null || continue
        set_env_value "$copy" LICENSE_ACTIVATION_CODE "" || true
      done
      set_env_value "$file" LICENSE_ACTIVATION_CODE "" || return 1
      harden_env_permissions "$file"
      return 0
    fi
    activation_code_held "$file" || return 0
    [ "$asked" -ge "$tries" ] || sleep "$pause"
  done
  return 1
}

# clear_used_activation_code_later [file] -- for the end of an installation: the application uses the code at
# its first connection to the license server, a few minutes after it starts. This keeps asking in the
# background (every 30 seconds, for up to 25 minutes) and removes the code as soon as it was used; the
# installer itself does not wait. An upgrade asks again, so a code never outlives the next upgrade.
clear_used_activation_code_later() {
  local file="${1:-.env}"
  activation_code_held "$file" || return 0
  ( trap '' HUP; clear_used_activation_code "$file" 50 30 ) </dev/null >/dev/null 2>&1 &
  disown 2>/dev/null || true
}

# compose_resolves_version <version> -- true when docker compose, with the .env as it is now,
# resolves the api image to <version>. Catches an .env without EREZAGENT_VERSION, a shell variable
# of that name, and a tag pinned in docker-compose.yml or an override file.
compose_resolves_version() {
  docker compose config 2>/dev/null | grep -E "erezagent-api:${1}[[:space:]]*$" >/dev/null
}

# ensure_env_version <file> <version> -- a kept .env that has no EREZAGENT_VERSION line gets one,
# set to the version of the installer that is running. Without it docker compose uses the "latest"
# tag, which is whatever image the machine pulled last, not the version the installer is installing.
_eek_impl_ensure_env_version() {
  local file="${1:-.env}" version="${2:-}"
  [ -f "$file" ] && [ -n "$version" ] && [ "$version" != "latest" ] || return 0
  if ! grep -q '^EREZAGENT_VERSION=' "$file" 2>/dev/null; then
    set_env_value "$file" EREZAGENT_VERSION "$version"
    info "Added EREZAGENT_VERSION=${version} to ${file} (it had no version line)."
  fi
  return 0
}

# -- Byte-safe entry points ------------------------------------------------------------------------------------
# Every function above that reads or writes the .env is called through one of these, which runs it with LC_ALL=C: a
# file that is not valid UTF-8 (a comment or a value in another encoding) is then read and written byte by byte, so
# grep, sed and the shell's own pattern matching neither skip a line nor change a byte, whatever the locale is.
_eek_c_locale() {
  local had_lc=0 saved_lc="" status=0
  if [ -n "${LC_ALL+x}" ]; then had_lc=1; saved_lc="$LC_ALL"; fi
  LC_ALL=C
  # Not "cmd && ... || ...": that list would switch off set -e inside the function, and a failure there must still stop the script.
  "$@"
  status=$?
  if [ "$had_lc" = "1" ]; then LC_ALL="$saved_lc"; else unset LC_ALL; fi
  return "$status"
}
ensure_env_keys() { _eek_c_locale _eek_impl_ensure_env_keys "$@"; }
fill_blank_env_keys() { _eek_c_locale _eek_impl_fill_blank_env_keys "$@"; }
_env_value() { _eek_c_locale _eek_impl__env_value "$@"; }
_env_key_is_blank() { _eek_c_locale _eek_impl__env_key_is_blank "$@"; }
_env_key_is_blank_or_missing() { _eek_c_locale _eek_impl__env_key_is_blank_or_missing "$@"; }
repair_env_startup_guards() { _eek_c_locale _eek_impl_repair_env_startup_guards "$@"; }
repair_env_secrets() { _eek_c_locale _eek_impl_repair_env_secrets "$@"; }
rotate_default_passwords() { _eek_c_locale _eek_impl_rotate_default_passwords "$@"; }
set_env_value() { _eek_c_locale _eek_impl_set_env_value "$@"; }
activation_code_normalise() { _eek_c_locale _eek_impl_activation_code_normalise "$@"; }
write_activation_code() { _eek_c_locale _eek_impl_write_activation_code "$@"; }
fill_env_from_template() { _eek_c_locale _eek_impl_fill_env_from_template "$@"; }
ensure_env_version() { _eek_c_locale _eek_impl_ensure_env_version "$@"; }
