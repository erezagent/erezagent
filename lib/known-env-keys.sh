# shellcheck shell=bash
# known-env-keys.sh -- canonical list of every optional/reconcilable .env key
# with its safe default.
#
# Single source of truth shared by upgrade.sh (reconciles an existing .env on
# every version bump) and install.sh's "keep existing .env" path (which, until
# this file existed, reconciled nothing at all -- ensure-env-keys.sh's own
# original comment assumed a new key always reaches an existing .env "on a
# fresh install," which is false the moment an operator declines to overwrite
# an existing .env; that path silently kept whatever the old .env had,
# forever). A new key added in one release now reaches an existing .env from
# either path, not just upgrade.sh.
#
# Usage: source this file, then pass "${_KNOWN_ENV_KEYS[@]}" to ensure_env_keys.
#
# Keys that are deliberately NOT listed here: secrets that must be generated
# (JWT_SECRET_KEY, CREDENTIAL_ENCRYPTION_KEY, database/Redis passwords), values
# an operator is asked for at install time (domain, owner details, admin login,
# provider API keys), and settings whose built-in default differs between the
# API and the worker (OTEL_TRACES_ENABLED). Every other env.example key that has
# a built-in default belongs in this list; backend/api/tests/test_env_key_parity.py
# keeps this file, known-env-keys.ps1 and the web installer identical.

_KNOWN_ENV_KEYS=(
    "PAYPAL_ENABLED=false"
    "PAYPAL_CLIENT_ID="
    "PAYPAL_CLIENT_SECRET="
    "PAYPAL_SANDBOX=true"
    "PAYPAL_WEBHOOK_ID="
    "PELECARD_ENABLED=false"
    "PELECARD_USER="
    "PELECARD_PASSWORD="
    "PELECARD_TERMINAL="
    "PELECARD_BASE_URL=https://gateway20.pelecard.biz/PaymentGW"
    "RAPYD_ENABLED=false"
    "RAPYD_ACCESS_KEY="
    "RAPYD_SECRET_KEY="
    "RAPYD_BASE_URL=https://sandboxapi.rapyd.net"
    "REVENUE_AUTO_RENEWAL_ENABLED=true"
    "HUBSPOT_ENABLED=false"
    "HUBSPOT_API_KEY="
    "PIPEDRIVE_ENABLED=false"
    "PIPEDRIVE_API_TOKEN="
    "PIPEDRIVE_COMPANY_DOMAIN="
    "SALESFORCE_ENABLED=false"
    "SALESFORCE_CLIENT_ID="
    "SALESFORCE_CLIENT_SECRET="
    "SALESFORCE_REFRESH_TOKEN="
    "SALESFORCE_LOGIN_URL=https://login.salesforce.com"
    "META_LEADS_ENABLED=false"
    "META_LEADS_VERIFY_TOKEN="
    "META_LEADS_APP_SECRET="
    "META_LEADS_ACCESS_TOKEN="
    "GOOGLE_LEADS_ENABLED=false"
    "GOOGLE_LEADS_SHARED_SECRET="
    "META_ENGAGEMENT_ENABLED=false"
    "META_ENGAGEMENT_VERIFY_TOKEN="
    "META_ENGAGEMENT_APP_SECRET="
    "WHATSAPP_VERIFY_TOKEN="
    "WHATSAPP_APP_SECRET="
    "CREATIVE_ASSETS_PATH=/creative-assets"
    "STABILITY_API_KEY="
    "LINKEDIN_LEADS_ENABLED=false"
    "LINKEDIN_LEADS_APP_SECRET="
    "CANVA_CLIENT_ID="
    "CANVA_CLIENT_SECRET="
    "MICROSOFT_CLIENT_ID="
    "MICROSOFT_CLIENT_SECRET="
    "MICROSOFT_TENANT=common"
    "ZOOM_CLIENT_ID="
    "ZOOM_CLIENT_SECRET="
    "TWILIO_ENABLED=false"
    "TWILIO_ACCOUNT_SID="
    "TWILIO_AUTH_TOKEN="
    "YOUTUBE_CLIENT_ID="
    "YOUTUBE_CLIENT_SECRET="
    "GOOGLE_ANALYTICS_CLIENT_ID="
    "GOOGLE_ANALYTICS_CLIENT_SECRET="
    "GOOGLE_ANALYTICS_PROPERTY_ID="
    "TWITTER_CLIENT_ID="
    "TWITTER_CLIENT_SECRET="
    "FACEBOOK_CLIENT_ID="
    "FACEBOOK_CLIENT_SECRET="
    "TIKTOK_CLIENT_KEY="
    "TIKTOK_CLIENT_SECRET="
    "TIKTOK_APP_AUDITED=false"
    "DOCUSIGN_CLIENT_ID="
    "DOCUSIGN_CLIENT_SECRET="
    "DOCUSIGN_ENV=demo"
    "MEMORY_STALE_AFTER_DAYS=180"
    "POSTGRES_APP_USER=erezagent_app"
    "POSTGRES_APP_PASSWORD="
    "APP_DATABASE_URL="
    "FRONTEND_URL="
    "DEEPSEEK_API_KEY="
    "XAI_API_KEY="
    "MISTRAL_API_KEY="
    "RESOURCE_CHALLENGER_ENABLED=false"
    # v4.4.0's Sandbox Executor keys were never added to this reconciliation
    # list until v4.32.0 -- a real, live gap found while verifying v4.32.0's
    # own new internal-service token: any deployment that installed before
    # v4.4.0 and has only ever run upgrade.sh/upgrade.ps1 since would have
    # SANDBOX_EXECUTOR_INTERNAL_TOKEN undefined (docker-compose substitutes
    # it as empty), so sandbox-executor's own auth check (empty
    # settings.internal_token) 401s every real call forever -- silently
    # breaking the entire Sandbox Executor feature (project builds, browser
    # scans, exec commands) with no error visible anywhere except
    # sandbox-executor's own container logs. Real-secret generation is in
    # repair_env_secrets (ensure-env-keys.sh), same as POSTGRES_APP_PASSWORD.
    "SANDBOX_EXECUTOR_URL=http://sandbox-executor:8080"
    "SANDBOX_EXECUTOR_INTERNAL_TOKEN="
    "SANDBOX_CPU_LIMIT=2"
    "SANDBOX_MEMORY_LIMIT_MB=2048"
    "SANDBOX_PIDS_LIMIT=256"
    # Cyber Defense & Secure Delivery (v4.40.0), GPS-07 fix (2026-09-17
    # security audit) -- SANDBOX_NETWORK_MODE defaults to "scoped" for new
    # installs: egress restricted to git hosting + package registries via
    # a per-container iptables allowlist (see sandbox_executor/settings.py
    # and sandbox_manager.py::run_in_workspace). "default" (unrestricted)
    # and "isolated" (--network none) both remain available; any existing
    # deployment with this already set explicitly is unaffected -- only
    # the fallback used when the variable is absent changed.
    # COSIGN_PRIVATE_KEY defaults to empty, which sign_and_record_
    # provenance() already reports honestly as artifact_signature_
    # status='unknown' rather than a fake "signed".
    "SANDBOX_NETWORK_MODE=scoped"
    "COSIGN_PRIVATE_KEY="
    # Doc Renderer (v4.32.0) -- same real-secret-generation treatment.
    "DOC_RENDERER_URL=http://doc-renderer:8080"
    # v4.107.0: the Prometheus HTTP API the System Health metrics view reads (was hardcoded).
    "PROMETHEUS_URL=http://prometheus:9090"
    # v4.107.0: browser tasks. Off unless the installation allows them; the owner then turns them on in
    # the web app. The sidecar token is a generated secret (repair_env_secrets fills a blank one).
    "BROWSER_ACTION_ENABLED=false"
    "BROWSER_ACTION_MAX_STEPS=20"
    "PLAYWRIGHT_MCP_TOKEN="
    # v4.117.0: the data gateway (data sources). The token is a generated secret
    # (repair_env_secrets fills a blank one); blank means data sources are not available.
    "DATA_GATEWAY_URL=http://data-gateway:8080"
    "DATA_GATEWAY_INTERNAL_TOKEN="
    "DOC_RENDERER_INTERNAL_TOKEN="
    # v4.121.0: the shared secret of monitoring alerts (repair_env_secrets fills a blank one).
    "GRAFANA_ALERT_WEBHOOK_SECRET="
    # Real pre-existing gap found and fixed while wiring PUBLIC_SERVER_IP into
    # self-service venture domains (v4.42.0): these have existed since
    # project_publish_service.py's direct-DNS path (v4.5.0) but were never
    # added to this reconciliation list, so an upgrading install never
    # actually gained them in its .env. Fixed now since PUBLIC_SERVER_IP is
    # newly load-bearing for a second, larger feature.
    "PUBLIC_SERVER_IP="
    "CLOUDFLARE_API_TOKEN="
    "CLOUDFLARE_ZONE_ID="
    "CLOUDFLARE_ENABLED=false"
    "CLOUDFLARE_TUNNEL_ENABLED=false"
    "CLOUDFLARE_ACCOUNT_ID="
    "CLOUDFLARE_TUNNEL_TOKEN="
    "NAMECHEAP_API_USER="
    "NAMECHEAP_API_KEY="
    "NAMECHEAP_USERNAME="
    "NAMECHEAP_ENABLED=false"
    # Container Resource Limits (production-readiness audit, v4.47.0): no
    # core service had a resource ceiling at all until this release -- see
    # the identical comment on API_CPU_LIMIT in env.example. Applied by
    # Compose v2 as real cgroup limits, same mechanism as SANDBOX_CPU_LIMIT
    # above, just for the api/worker/postgres/redis containers themselves.
    "API_CPU_LIMIT=2"
    "API_MEM_LIMIT_MB=2048"
    "WORKER_CPU_LIMIT=2"
    "WORKER_MEM_LIMIT_MB=2048"
    "POSTGRES_CPU_LIMIT=2"
    "POSTGRES_MEM_LIMIT_MB=2048"
    "REDIS_CPU_LIMIT=1"
    "REDIS_MEM_LIMIT_MB=512"
    # Real pre-existing gap found during the Commercial layer release
    # (docs/66_COMMERCIAL_LICENSING_AND_BILLING.md): these Platform
    # Licensing (Phase 113) keys have existed since before this
    # reconciliation list did, but were never added to it -- an upgrading
    # install never actually gained them in its .env, only a fresh
    # install's own install.sh/.ps1 wrote them (see install.sh's
    # LICENSE_MODE/LICENSE_TIER block). PLATFORM_OWNER_MODE/
    # LICENSE_PRIVATE_KEY/MARKETING_SITE_WEBHOOK_SECRET are deliberately
    # NOT reconciled here -- those are owner-internal-only (Erez's own
    # production install only), never something a customer install's .env
    # should gain automatically on upgrade.
    "LICENSE_MODE=evaluation"
    "LICENSE_FILE_PATH="
    # Licence sync (v4.120.0): the daily licence check, a one-time activation code, and the test clock
    # (blank on every installation that is not a test or demo one).
    "LICENSE_SYNC=on"
    "LICENSE_ACTIVATION_CODE="
    "LICENSE_TEST_NOW="
    # The License Agreement acceptance (5.0.2): added empty; only an installer that asked fills it in.
    "EREZAGENT_EULA_ACCEPTED_VERSION="
    "EREZAGENT_EULA_ACCEPTED_SHA256="
    "EREZAGENT_EULA_ACCEPTED_AT="
    "EREZAGENT_EULA_ACCEPTED_BY="
    "EREZAGENT_EULA_ACCEPTED_CHANNEL="
    "LICENSE_PUBLIC_KEY=-----BEGIN PUBLIC KEY-----\nMCowBQYDK2VwAyEAS5CbGRunNAFxh+nlNMBuNkuu+2aedhBXvGaKcr4HguA=\n-----END PUBLIC KEY-----"
    "TRIAL_TYPE=trial_30"
    # Commercial layer (migration 424): purely a cosmetic preference the
    # Plan & Billing UI can highlight once a trial converts -- never a
    # binding subscription, so a safe 'starter' default here can never
    # conflict with a later free/comped grant the owner issues directly.
    # An install upgrading from before this key existed had no interactive
    # prompt to set it, so it never had a chance to reflect a real choice
    # anyway -- 'starter' is the same safe default trial_service.py itself
    # falls back to.
    "INITIAL_PLAN_CODE=starter"
    # The company's main market the installer asked for (global, il, us, uk or eu). Blank on an upgrade: the
    # market an installation already has stays as it is, and the owner is offered the choice in the app.
    "COMPANY_MARKET="
    # Vendor contact shown in trial reminders and on the licence screens
    # (docs/40_WEB_INSTALLER.md). Blank on purpose: a blank value means "use the
    # built-in vendor contact", so a later release that changes the contact or
    # the renewal page reaches installs that never set their own, instead of
    # leaving a copy of today's value pinned in every .env.
    "VENDOR_CONTACT_EMAIL="
    "VENDOR_RENEWAL_URL="
    # The in-app update check's read-only token for a private ErezAgent-Deploy repository
    # (v4.114.0, vendor use). Blank: the check reads the signed release information only.
    "EREZAGENT_DEPLOY_TOKEN="
    # How many days after the sign-in a phone session with two-step sign-in may be extended (v4.114.0).
    "MOBILE_SESSION_MAX_DAYS=90"
    # Real gap found live (a customer's install wizard never asked about
    # these at all): Perplexity and every voice key (v4.8.0 Voicebox,
    # ElevenLabs, TTS_PROVIDER/STT_PROVIDER) were entirely absent from this
    # reconciliation list -- an existing install upgrading (or a fresh
    # install choosing to keep its own .env) never got them backfilled even
    # after install.sh/.ps1's wizards learned to ask for them.
    # (DEEPSEEK_API_KEY/XAI_API_KEY/MISTRAL_API_KEY already existed above,
    # from v4.29.0.) Safe defaults match env.example exactly (voice
    # off/mock until the owner configures a real provider).
    "PERPLEXITY_API_KEY="
    "ELEVENLABS_API_KEY="
    "ELEVENLABS_VOICE_ID="
    # Daily characters of spoken replies per person (v4.114.0); 0 = no daily limit.
    "VOICE_DAILY_CHARS_PER_USER=0"
    "TTS_PROVIDER=mock"
    "STT_PROVIDER=mock"
    "VOICEBOX_API_URL=http://voicebox:17493"
    # LLM Usage Transparency (v4.77.0) -- separate Admin/Management keys,
    # never the inference keys above (ANTHROPIC_API_KEY/OPENAI_API_KEY/
    # XAI_API_KEY, already reconciled above). Safe default: blank, same as
    # every other optional provider key here -- an upgrading install shows
    # confidence="unavailable" on GET /api/resources/provider-usage until
    # the owner sets a real one.
    "ANTHROPIC_ADMIN_API_KEY="
    "OPENAI_ADMIN_API_KEY="
    "XAI_MANAGEMENT_API_KEY="
    "XAI_TEAM_ID="
    # Data Capture & Documents Layer (v4.82.0) -- DocuSign Connect webhook
    # HMAC key. Safe default: blank, same as every other optional provider
    # key here -- the webhook endpoint stays disabled until the owner
    # configures a real one on their DocuSign Connect subscription.
    "DOCUSIGN_WEBHOOK_SECRET="
    # Data retention job (v4.87.0)
    "RETENTION_REQUIRE_BACKUP_WITHIN_HOURS=48"
    "EVENT_RETENTION_DAYS=90"
    "AUDIT_LOG_RETENTION_DAYS=730"
    # LEON.AI connector and embeddings (previously missing from this list)
    "LEON_API_KEY="
    "LEON_API_BASE_URL=https://api.leon.ai"
    "EMBEDDING_MODEL=text-embedding-3-small"
    "PERSONA_ASSETS_PATH=/persona-assets"
    # Optional integrations with built-in defaults (previously missing from this list); defaults match env.example and the Settings classes
    "DEPLOY_SSH_HOST="
    "DEPLOY_SSH_PORT=22"
    "DEPLOY_SSH_USER=root"
    "DEPLOY_SSH_KEY_PATH="
    "DEPLOY_VENTURES_BASE_DIR=/ventures"
    "LOCAL_DEPLOYMENT_BASE_PORT=4000"
    "GOOGLE_PAGESPEED_API_KEY="
    "SERPAPI_KEY="
    "HETZNER_ENABLED=false"
    "HETZNER_API_TOKEN="
    "HETZNER_DEFAULT_SERVER_TYPE=cx22"
    "HETZNER_SHARED_SERVER_IP="
    "VERCEL_ENABLED=false"
    "VERCEL_API_TOKEN="
    "VERCEL_TEAM_ID="
    "OTEL_EXPORTER_OTLP_ENDPOINT="
    "APPROVAL_TIMEOUT_LOW_HOURS=72"
    "APPROVAL_TIMEOUT_MEDIUM_HOURS=48"
    "APPROVAL_TIMEOUT_HIGH_HOURS=24"
    "APPROVAL_COST_THRESHOLD_USD=5.0"
    "APPROVAL_TIMEOUT_CRITICAL_HOURS=12"
    "POSTHOG_ENABLED=false"
    "POSTHOG_API_KEY="
    "POSTHOG_HOST=https://app.posthog.com"
    "RESEND_ENABLED=false"
    "RESEND_API_KEY="
    "RESEND_FROM_DOMAIN="
    "SENDGRID_API_URL=https://api.sendgrid.com/v3/mail/send"
    "SENDGRID_WEBHOOK_SECRET="
    "VENTURE_GLOBAL_MONTHLY_CAP_USD=500.0"
    "VENTURE_NEW_SERVER_APPROVAL_REQUIRED=true"
    "VENTURE_RECURRING_APPROVAL_THRESHOLD_USD=10.0"
    "TWIN_MAX_FILES_PER_BUNDLE=25"
    "TWIN_MAX_BUNDLE_MB=200"
    "TWIN_ANALYSIS_COST_CONFIRM_USD=5.00"
    "TWIN_SOURCE_RETENTION_DAYS=90"
    "BACKUP_MANUAL_KEEP_MIN=10"
    "BACKUP_MANUAL_KEEP_DAYS=30"
    "RECOVERY_RESTORE_TEST_INTERVAL_DAYS=7"
    "RECOVERY_REQUIRE_OFFDEVICE=true"
    "RECOVERY_PRE_CHANGE_KEEP_DAYS=14"
    "RECOVERY_EXTERNAL_PATH=./backups-external"
    # The host folder mounted at /backups (compose default ./backups). A missing key gets the same value compose
    # already uses, so an existing installation keeps writing to the same folder.
    "BACKUP_HOST_PATH=./backups"
    # The Docker Compose project name. Blank on purpose: Docker Compose ignores a blank value and keeps
    # deriving the name from the install folder, so adding the key never moves an installation to new,
    # empty volumes. The install and upgrade scripts then fill in the name the installation already uses
    # (lib/compose-project.sh); a new install writes erezagent.
    "COMPOSE_PROJECT_NAME="
)

# Keys whose shipped default must also replace a blank placeholder that an
# earlier installer wrote (ensure_env_keys only adds MISSING keys). A key with
# any non-blank value is never touched. LICENSE_PUBLIC_KEY: earlier installers
# wrote "LICENSE_PUBLIC_KEY=" (blank); the default is the vendor's trust
# anchor (also compiled into the release), so a blank is filled and an
# operator-supplied key is kept.
_FILL_IF_BLANK_ENV_KEY_NAMES=(
    "LICENSE_PUBLIC_KEY"
)
_FILL_IF_BLANK_ENV_KEYS=()
for _pair in "${_KNOWN_ENV_KEYS[@]}"; do
    for _name in "${_FILL_IF_BLANK_ENV_KEY_NAMES[@]}"; do
        if [ "${_pair%%=*}" = "$_name" ]; then
            _FILL_IF_BLANK_ENV_KEYS+=("$_pair")
        fi
    done
done
unset _pair _name
