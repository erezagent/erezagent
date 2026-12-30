import { useState, useCallback, useEffect, useRef } from 'react'
import type { WizardState, ApiKeys, Secrets, FoundationData, BackupConfig, ExistingEnv, InternalSecrets } from './types'
import { activationCodeValue, answersFromState, changedAnswers, keptSecrets, ownerNameForEnv, prefillFromExisting, suggestedMarket } from './envAnswers'
import type { CompanyMarket } from './envAnswers'
import DockerStep from './steps/DockerStep'
import TrialStep, { PlanCode } from './steps/TrialStep'
import ApiKeysStep from './steps/ApiKeysStep'
import SecretsStep from './steps/SecretsStep'
import EnvPreviewStep from './steps/EnvPreviewStep'
import LaunchStep from './steps/LaunchStep'
import SuccessStep from './steps/SuccessStep'
import CompanyFoundationStep from './steps/CompanyFoundationStep'
import ExistingEnvPanel from './steps/ExistingEnvPanel'
import UpgradeStep from './steps/UpgradeStep'
import RecoverStep from './steps/RecoverStep'
import EulaAcceptanceBox from './steps/EulaAcceptanceBox'
import { acceptanceReady, NO_ACCEPTANCE, type EulaAcceptance } from './legal'
import WindowsPrepareStep from './steps/WindowsPrepareStep'
import { FALLBACK_DEFAULTS } from './windowsPrepare'
import type { InstallerDefaults } from './windowsPrepare'
import { NO_OVERRIDES } from './preflight'
import type { HostOverrides } from './preflight'
import { brandName, loadBrand } from './brand'

// Fixed for real (v4.49.0): this used to be a hand-maintained string, correct
// only as of v4.5.0 and silently stale on every release since -- and it feeds
// EREZAGENT_VERSION into every fresh installer .env, which is what
// docker-compose.yml's image tags (${EREZAGENT_VERSION}) actually
// pull, so a stale value here meant a brand-new install could silently run a
// version many releases old. Now injected at build time from the single
// source of truth, installer/VERSION (see vite.config.ts's `define` block),
// so it can never drift out of sync with the rest of the release again.
declare const __EREZAGENT_INSTALLER_VERSION__: string
const VERSION = __EREZAGENT_INSTALLER_VERSION__

const STEPS = [
  { label: 'Docker' },
  { label: 'License' },
  { label: 'AI & Owner' },
  { label: 'Secrets' },
  { label: '.env' },
  { label: 'Launch' },
  { label: 'Health' },
  { label: 'Foundation' },
]

// Used only until the installer says which folder to offer (/api/wizard/defaults): the folder depends on the
// computer the installer runs on, which is not always the one the browser runs on (inside WSL on Windows).
const DEFAULT_INSTALL_DIR =
  typeof window !== 'undefined' && navigator.platform.startsWith('Win')
    ? 'C:\\erezagent'
    : '~/erezagent'

function newInternalSecrets(): InternalSecrets {
  return {
    appDbPassword: randomAlphanumeric(24),
    sandboxToken: randomAlphanumeric(48),
    docRendererToken: randomAlphanumeric(48),
    playwrightMcpToken: randomAlphanumeric(48),
    dataGatewayToken: randomAlphanumeric(48),
    grafanaAlertToken: randomAlphanumeric(48),
  }
}

function randomAlphanumeric(len: number): string {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'
  const arr = new Uint8Array(len)
  crypto.getRandomValues(arr)
  return Array.from(arr).map(b => chars[b % chars.length]).join('')
}

// A plain address only: it is written into .env as a single line, so anything
// with whitespace or a second @ is dropped instead of being passed through.
const EMAIL_PATTERN = /^[^@\s]+@[^@\s]+\.[^@\s]+$/
// A SendGrid key is letters, digits and ". _ -" only; anything else is not written.
const SENDGRID_KEY_PATTERN = /^[A-Za-z0-9._-]+$/
// The sender is written into .env unquoted, so it is held to a conservative shape: letters, digits and
// "._%+-" before the @, a dotted domain of letters, digits and "-" after it (no quotes, "$", "\\" or "#").
const SENDER_PATTERN = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$/

function buildEnvContent(state: WizardState & { planCode?: PlanCode; companyMarket?: CompanyMarket }): string {
  const modelOverride =
    state.aiProvider === 'mock' ? 'mock'
    : state.aiProvider === 'google' ? 'google'
    : state.aiProvider === 'ollama' ? 'ollama'
    : state.aiProvider === 'openai' ? 'openai'
    : state.aiProvider === 'deepseek' ? 'deepseek'
    : state.aiProvider === 'xai' ? 'xai'
    : state.aiProvider === 'mistral' ? 'mistral'
    : ''  // anthropic: auto-detect

  const ownerEmail = EMAIL_PATTERN.test((state.ownerEmail || '').trim()) ? state.ownerEmail.trim() : ''

  // Email is only switched on when both the key and the sender address are valid;
  // otherwise the install keeps the mock provider and reminders stay in the app and Telegram.
  const sendgridKey = (state.apiKeys.sendgrid || '').trim()
  const emailFrom = (state.emailFromAddress || '').trim()
  const sendgridReady =
    state.emailProvider === 'sendgrid' && SENDGRID_KEY_PATTERN.test(sendgridKey) && SENDER_PATTERN.test(emailFrom)

  const dbUrl = `postgresql+asyncpg://erezagent:${state.secrets.dbPassword}@db:5432/erezagent`
  const redisUrl = `redis://:${state.secrets.redisPassword}@redis:6379/0`
  // Non-superuser role the running app connects as, so Row-Level Security is
  // actually enforced. Provisioned automatically by migration 205 on first
  // start -- see docs/46_PERSONAL_CHIEF_OF_STAFF.md 6.3. Generated here
  // (not in SecretsStep) since it's an internal role the customer never
  // needs to see or edit, matching install.sh's auto-generated PG_APP_PASS.
  // The value is generated once, with the other secrets, and lives in the wizard's state: building the text
  // again (stepping back and forward) never changes it.
  const appDbPassword = state.internalSecrets.appDbPassword
  const appDbUrl = `postgresql+asyncpg://erezagent_app:${appDbPassword}@db:5432/erezagent`
  // Internal shared token between api/worker and the new sandbox-executor
  // service (v4.4.0) -- same "customer never needs to see or edit it" case
  // as appDbPassword above.
  const sandboxToken = state.internalSecrets.sandboxToken
  // Internal shared token between api/worker and the doc-renderer service
  // (v4.32.0) -- same case as sandboxToken above.
  const docRendererToken = state.internalSecrets.docRendererToken
  // The optional built-in browser sidecar's shared secret (v4.107.0).
  const playwrightMcpToken = state.internalSecrets.playwrightMcpToken
  // The data gateway's shared secret (v4.117.0): the only service that connects to a customer database.
  const dataGatewayToken = state.internalSecrets.dataGatewayToken
  // The shared secret Grafana sends with a monitoring alert to the application (v4.121.0).
  const grafanaAlertToken = state.internalSecrets.grafanaAlertToken

  const lines: string[] = [
    `# ${brandName()} Configuration`,
    `# Generated by ${brandName()} Installer v${VERSION}`,
    `# Generated: ${new Date().toISOString().slice(0, 10)}`,
    '',
    '# -- Owner Identity -------------------------------------------------------',
    `OWNER_NAME=${ownerNameForEnv(state.ownerName)}`,
    `OWNER_EMAIL=${ownerEmail}`,
    `VITE_OWNER_NAME=${ownerNameForEnv(state.ownerName)}`,
    '',
    '# -- Security -------------------------------------------------------------',
    'ADMIN_USERNAME=admin',
    `ADMIN_PASSWORD=${state.secrets.adminPassword}`,
    `EREZAGENT_API_KEY=${state.secrets.apiKey}`,
    `CREDENTIAL_ENCRYPTION_KEY=${state.secrets.encryptionKey}`,
    `JWT_SECRET_KEY=${state.secrets.jwtSecret}`,
    'DISABLE_AUTH=false',
    '',
    '# -- Database -------------------------------------------------------------',
    'POSTGRES_USER=erezagent',
    `POSTGRES_PASSWORD=${state.secrets.dbPassword}`,
    'POSTGRES_DB=erezagent',
    `DATABASE_URL=${dbUrl}`,
    'POSTGRES_APP_USER=erezagent_app',
    `POSTGRES_APP_PASSWORD=${appDbPassword}`,
    `APP_DATABASE_URL=${appDbUrl}`,
    '',
    '# -- Redis ----------------------------------------------------------------',
    `REDIS_PASSWORD=${state.secrets.redisPassword}`,
    `REDIS_URL=${redisUrl}`,
    '',
    '# -- Container Resource Limits (v4.47.0) -----------------------------------',
    'API_CPU_LIMIT=2',
    'API_MEM_LIMIT_MB=2048',
    'WORKER_CPU_LIMIT=2',
    'WORKER_MEM_LIMIT_MB=2048',
    'POSTGRES_CPU_LIMIT=2',
    'POSTGRES_MEM_LIMIT_MB=2048',
    'REDIS_CPU_LIMIT=1',
    'REDIS_MEM_LIMIT_MB=512',
    '',
    '# -- AI Provider ----------------------------------------------------------',
  ]

  if (state.apiKeys.anthropic) lines.push(`ANTHROPIC_API_KEY=${state.apiKeys.anthropic}`)
  else lines.push('# ANTHROPIC_API_KEY=')

  if (state.apiKeys.google) lines.push(`GOOGLE_API_KEY=${state.apiKeys.google}`)
  else lines.push('# GOOGLE_API_KEY=')

  if (state.apiKeys.openai) lines.push(`OPENAI_API_KEY=${state.apiKeys.openai}`)
  else lines.push('# OPENAI_API_KEY=')

  // DeepSeek, xAI Grok, Mistral (v4.29.0) -- real provider code ships
  // regardless, each stays unverified until a real key is set.
  if (state.apiKeys.deepseek) lines.push(`DEEPSEEK_API_KEY=${state.apiKeys.deepseek}`)
  else lines.push('# DEEPSEEK_API_KEY=')
  if (state.apiKeys.xai) lines.push(`XAI_API_KEY=${state.apiKeys.xai}`)
  else lines.push('# XAI_API_KEY=')
  if (state.apiKeys.mistral) lines.push(`MISTRAL_API_KEY=${state.apiKeys.mistral}`)
  else lines.push('# MISTRAL_API_KEY=')

  lines.push(`MODEL_PROVIDER_OVERRIDE=${modelOverride}`)
  lines.push('RESOURCE_CHALLENGER_ENABLED=false')
  lines.push('TWIN_MAX_FILES_PER_BUNDLE=25')
  lines.push('TWIN_MAX_BUNDLE_MB=200')
  lines.push('TWIN_ANALYSIS_COST_CONFIRM_USD=5.00')
  lines.push('TWIN_SOURCE_RETENTION_DAYS=90')

  if (state.aiProvider === 'ollama') {
    lines.push(`OLLAMA_BASE_URL=${state.ollamaUrl || 'http://host.docker.internal:11434'}`)
    lines.push(`OLLAMA_DEFAULT_MODEL=${state.ollamaModel || 'llama3.2'}`)
  } else {
    lines.push('OLLAMA_BASE_URL=http://host.docker.internal:11434')
    lines.push('OLLAMA_DEFAULT_MODEL=llama3.2')
  }

  // Operational Readiness Audit (v4.25.0): API_BASE_URL/ALLOWED_ORIGINS used
  // to be hardcoded to localhost regardless of the domain the owner intends
  // to use -- every OAuth connector callback built an unreachable localhost
  // URL on any real-domain deployment. Derive both from state.domain,
  // mirroring install.sh/install.ps1's own convention.
  const domain = (state.domain || '').trim() || 'localhost'
  const apiBaseUrlDerived = domain !== 'localhost' ? `https://${domain}` : 'http://localhost:8000'
  const frontendPort = (state.frontendPort || '3000').trim()
  const allowedOriginsDerived = domain !== 'localhost' ? `https://${domain}` : `http://localhost:${frontendPort}`

  lines.push(
    // v4.71.0 fix: was DEFAULT_EMBEDDING_MODEL, a dead var -- Settings
    // reads EMBEDDING_MODEL. EMBEDDING_PROVIDER removed, zero consumers.
    'EMBEDDING_MODEL=text-embedding-3-small',
    '',
    '# -- Application ----------------------------------------------------------',
    'APP_ENV=production',
    'APP_NAME=ErezAgent',
    'LOG_LEVEL=INFO',
    `API_BASE_URL=${apiBaseUrlDerived}`,
    'API_PORT=8000',
    `FRONTEND_PORT=${frontendPort}`,
    'VITE_API_BASE_URL=',
    `ALLOWED_ORIGINS=${allowedOriginsDerived}`,
    '',
    '# -- SSL / Domain (for Caddy HTTPS) ----------------------------------------',
    '# Set DOMAIN to your public hostname to enable Let\'s Encrypt SSL via Caddy.',
    '# Leave as localhost for HTTP-only local access.',
    `DOMAIN=${domain}`,
    // Let's Encrypt rejects an example.com contact, so a real domain uses the owner's email.
    `ACME_EMAIL=${domain !== 'localhost' && ownerEmail ? ownerEmail : 'admin@example.com'}`,
    '# Public base URL for emailed links -- leave blank, auto-derived from DOMAIN',
    'FRONTEND_URL=',
    '',
    '# -- Backup ---------------------------------------------------------------',
  )

  // The folder docker-compose.yml mounts at /backups: the one chosen (checked again by the installer before it is
  // written), or the installation's own ./backups.
  if (state.backup.type === 'local' && state.backup.localPath) {
    lines.push(`BACKUP_HOST_PATH=${state.backup.localPath}`)
  } else {
    lines.push('BACKUP_HOST_PATH=./backups')
  }

  lines.push('BACKUP_LOCAL_PATH=/backups')

  // The older Backup Center archive target (read by the application as a fallback). Recovery points to an
  // S3-compatible bucket, including Cloudflare R2, are set up in the application after sign-in and are stored there.
  if (state.backup.type === 's3') {
    lines.push(`BACKUP_S3_BUCKET=${state.backup.s3Bucket}`)
    lines.push(`BACKUP_S3_REGION=${state.backup.s3Region || 'us-east-1'}`)
    lines.push(`BACKUP_S3_ACCESS_KEY=${state.backup.s3AccessKey}`)
    lines.push(`BACKUP_S3_SECRET_KEY=${state.backup.s3SecretKey}`)
  } else {
    lines.push('BACKUP_S3_BUCKET=')
    lines.push('BACKUP_S3_REGION=us-east-1')
  }

  // The folder Compose mounts at /backups-external for recovery points (an external drive or a mounted share).
  lines.push(
    state.backup.type === 'external' && state.backup.externalPath
      ? `RECOVERY_EXTERNAL_PATH=${state.backup.externalPath}`
      : 'RECOVERY_EXTERNAL_PATH=./backups-external',
  )
  // Rules for recovery points (restore-test cadence, off-device requirement, safety-snapshot retention); the schedule itself is set in Backup Center > Recovery.
  lines.push(
    'RECOVERY_RESTORE_TEST_INTERVAL_DAYS=7',
    'RECOVERY_REQUIRE_OFFDEVICE=true',
    'RECOVERY_PRE_CHANGE_KEEP_DAYS=14',
  )

  lines.push(
    '',
    '# -- Email Delivery -------------------------------------------------------',
    '# EMAIL_PROVIDER=sendgrid (with SENDGRID_API_KEY and EMAIL_FROM_ADDRESS) or gmail emails trial and',
    '# license reminders, approval alerts and briefings. With mock nothing is emailed: reminders',
    '# appear in the app and via Telegram only.',
    '# gmail requires GMAIL_CLIENT_ID + GMAIL_CLIENT_SECRET (configure after install).',
    `EMAIL_PROVIDER=${sendgridReady ? 'sendgrid' : 'mock'}`,
    `EMAIL_FROM_ADDRESS=${sendgridReady ? emailFrom : ''}`,
    'EMAIL_FROM_NAME=ErezAgent',
    '# GMAIL_CLIENT_ID=',
    '# GMAIL_CLIENT_SECRET=',
    sendgridReady ? `SENDGRID_API_KEY=${sendgridKey}` : '# SENDGRID_API_KEY=',
    'SENDGRID_API_URL=https://api.sendgrid.com/v3/mail/send',
    '',
    '# -- Connectors -- Messaging -----------------------------------------------',
  )

  if (state.apiKeys.telegram) lines.push(`TELEGRAM_BOT_TOKEN=${state.apiKeys.telegram}`)
  else lines.push('# TELEGRAM_BOT_TOKEN=')
  lines.push('# TELEGRAM_OWNER_CHAT_ID=')
  lines.push('# TELEGRAM_WEBHOOK_SECRET=')

  lines.push(
    '',
    '# -- Connectors -- Email --------------------------------------------------',
    '# Gmail / Google Calendar / Google Drive (OAuth 2.0)',
    '# Create OAuth app at console.cloud.google.com',
    '# GMAIL_CLIENT_ID=',
    '# GMAIL_CLIENT_SECRET=',
    '# GOOGLE_CALENDAR_CLIENT_ID=',
    '# GOOGLE_CALENDAR_CLIENT_SECRET=',
    '# GOOGLE_DRIVE_CLIENT_ID=',
    '# GOOGLE_DRIVE_CLIENT_SECRET=',
    '',
    // The Outlook connector's app (MICROSOFT_CLIENT_ID / MICROSOFT_CLIENT_SECRET / MICROSOFT_TENANT,
    // v4.107.2) is listed with Slack and Zoom under Collaboration below. Since v4.120.1 the same app also
    // serves each person's own Outlook mail, Outlook calendar and OneDrive connections (delegated Graph
    // permissions: offline_access, User.Read, Mail.Read, Mail.Send, Calendars.Read, Calendars.ReadWrite,
    // Contacts.Read, Files.Read; allow personal Microsoft accounts if people connect Outlook.com accounts).
    '# -- Connectors -- Social -------------------------------------------------',
    '# LINKEDIN_CLIENT_ID=',
    '# LINKEDIN_CLIENT_SECRET=',
    '# TWITTER_CLIENT_ID=',
    '# TWITTER_CLIENT_SECRET=',
    '# DISCORD_WEBHOOK_URL=',
    '# TWITCH_CLIENT_ID=',
    '',
    '# -- Connectors -- Collaboration ------------------------------------------',
    '# SLACK_CLIENT_ID=',
    '# SLACK_CLIENT_SECRET=',
    '# SLACK_BOT_TOKEN=',
    '# MICROSOFT_CLIENT_ID=',
    '# MICROSOFT_CLIENT_SECRET=',
    '# MICROSOFT_TENANT=common',
    '# ZOOM_CLIENT_ID=',
    '# ZOOM_CLIENT_SECRET=',
    '',
    '# -- Connectors -- Development --------------------------------------------',
    '# GITHUB_TOKEN=',
    '',
    '# -- Document vault (the application\'s own file store) --------------------',
    'VAULT_PATH=/vault',
    '',
  )

  lines.push(
    '# -- Executive Office -----------------------------------------------------',
  )

  if (state.apiKeys.perplexity) lines.push(`PERPLEXITY_API_KEY=${state.apiKeys.perplexity}`)
  else lines.push('# PERPLEXITY_API_KEY=')

  lines.push(
    '# OPENWEATHERMAP_API_KEY=',
    'EXECUTIVE_LOCATION=Tel Aviv',
    '',
    '# -- Revenue OS / Payment Provider (optional -- not required to install) --',
    '# Choose which provider Revenue OS uses for quote/renewal payment links:',
    '# rapyd (default), stripe, paypal, or pelecard. See docs/45_REVENUE_OPERATING_SYSTEM.md.',
    'PAYMENT_PROVIDER=rapyd',
    'RAPYD_ENABLED=false',
    '# RAPYD_ACCESS_KEY=',
    '# RAPYD_SECRET_KEY=',
    'RAPYD_BASE_URL=https://sandboxapi.rapyd.net',
    'STRIPE_ENABLED=false',
    '# STRIPE_SECRET_KEY=',
    '# STRIPE_WEBHOOK_SECRET=',
    'PAYPAL_ENABLED=false',
    '# PAYPAL_CLIENT_ID=',
    '# PAYPAL_CLIENT_SECRET=',
    'PAYPAL_SANDBOX=true',
    '# PAYPAL_WEBHOOK_ID=',
    'PELECARD_ENABLED=false',
    '# PELECARD_USER=',
    '# PELECARD_PASSWORD=',
    '# PELECARD_TERMINAL=',
    'PELECARD_BASE_URL=https://gateway20.pelecard.biz/PaymentGW',
    '',
    '# -- Revenue OS Phase 3 (optional -- not required to install) -------------',
    'REVENUE_AUTO_RENEWAL_ENABLED=true',
    'HUBSPOT_ENABLED=false',
    '# HUBSPOT_API_KEY=',
    'PIPEDRIVE_ENABLED=false',
    '# PIPEDRIVE_API_TOKEN=',
    '# PIPEDRIVE_COMPANY_DOMAIN=',
    'SALESFORCE_ENABLED=false',
    '# SALESFORCE_CLIENT_ID=',
    '# SALESFORCE_CLIENT_SECRET=',
    '# SALESFORCE_REFRESH_TOKEN=',
    'SALESFORCE_LOGIN_URL=https://login.salesforce.com',
    'META_LEADS_ENABLED=false',
    '# META_LEADS_VERIFY_TOKEN=',
    '# META_LEADS_APP_SECRET=',
    '# META_LEADS_ACCESS_TOKEN=',
    'GOOGLE_LEADS_ENABLED=false',
    '# GOOGLE_LEADS_SHARED_SECRET=',
    'META_ENGAGEMENT_ENABLED=false',
    '# META_ENGAGEMENT_VERIFY_TOKEN=',
    '# META_ENGAGEMENT_APP_SECRET=',
    '# WHATSAPP_VERIFY_TOKEN=',
    '# WHATSAPP_APP_SECRET=',
    'CREATIVE_ASSETS_PATH=/creative-assets',
    '# STABILITY_API_KEY=',
    'LINKEDIN_LEADS_ENABLED=false',
    '# LINKEDIN_LEADS_APP_SECRET=',
    'TWILIO_ENABLED=false',
    '# TWILIO_ACCOUNT_SID=',
    '# TWILIO_AUTH_TOKEN=',
    '',
    '# -- Voice (optional) -----------------------------------------------------',
  )

  // Real gap found live: this section always shipped hardcoded to mock/
  // commented-out regardless of what the customer wanted -- this wizard
  // never actually asked. See install.ps1's Step 3 for the same choice.
  if (state.voiceProvider === 'elevenlabs' && state.apiKeys.elevenlabs) {
    lines.push(`ELEVENLABS_API_KEY=${state.apiKeys.elevenlabs}`)
    lines.push(`ELEVENLABS_VOICE_ID=${state.apiKeys.elevenlabsVoiceId}`)
    lines.push('TTS_PROVIDER=elevenlabs')
    lines.push(`STT_PROVIDER=${state.apiKeys.openai ? 'openai' : 'mock'}`)
  } else if (state.voiceProvider === 'openai' && state.apiKeys.openai) {
    lines.push('# ELEVENLABS_API_KEY=')
    lines.push('# ELEVENLABS_VOICE_ID=')
    lines.push('TTS_PROVIDER=openai')
    lines.push('STT_PROVIDER=openai')
  } else if (state.voiceProvider === 'voicebox') {
    lines.push('# ELEVENLABS_API_KEY=')
    lines.push('# ELEVENLABS_VOICE_ID=')
    lines.push('TTS_PROVIDER=voicebox')
    lines.push('STT_PROVIDER=voicebox')
  } else {
    lines.push('# ELEVENLABS_API_KEY=')
    lines.push('# ELEVENLABS_VOICE_ID=')
    lines.push('TTS_PROVIDER=mock')
    lines.push('STT_PROVIDER=mock')
  }
  lines.push(
    '# Voicebox (v4.8.0) -- local, self-hosted voice (https://github.com/jamiepine/voicebox).',
    '# No official container image exists -- point this at an instance you run',
    '# yourself (your own Voicebox desktop app, or your own separate deployment).',
    state.voiceProvider === 'voicebox'
      ? `VOICEBOX_API_URL=${state.voiceboxUrl || 'http://voicebox:17493'}`
      : '# VOICEBOX_API_URL=http://voicebox:17493',
    '',
    '# -- Observability --------------------------------------------------------',
    `GRAFANA_ADMIN_PASSWORD=${state.secrets.grafanaPassword}`,
    'PROMETHEUS_RETENTION_DAYS=15',
    'LOKI_RETENTION_HOURS=168',
    '',
    '# -- Approval Timeouts ----------------------------------------------------',
    'APPROVAL_TIMEOUT_LOW_HOURS=72',
    'APPROVAL_TIMEOUT_HIGH_HOURS=24',
    'APPROVAL_COST_THRESHOLD_USD=5.0',
    'APPROVAL_TIMEOUT_MEDIUM_HOURS=48',
    'APPROVAL_TIMEOUT_CRITICAL_HOURS=12',
    '',
    '# -- Rate Limiting --------------------------------------------------------',
    'RATE_LIMIT_ENABLED=true',
    'RATE_LIMIT_GLOBAL_PER_MINUTE=300',
    'RATE_LIMIT_GLOBAL_PER_HOUR=5000',
    'RATE_LIMIT_AGENT_EXECUTE_PER_MINUTE=10',
    '',
    '# -- Data Retention -------------------------------------------------------',
    'EVENT_RETENTION_DAYS=90',
    'AUDIT_LOG_RETENTION_DAYS=730',
    'RETENTION_REQUIRE_BACKUP_WITHIN_HOURS=48',
    '',
    '# -- Push Notifications ---------------------------------------------------',
    '# VAPID_PUBLIC_KEY=',
    '# VAPID_PRIVATE_KEY=',
    '# VAPID_EMAIL=mailto:admin@example.com',
    '',
    '# -- Licensing ------------------------------------------------------------',
    'LICENSE_MODE=evaluation',
    'LICENSE_FILE_PATH=',
    // The vendor's license verification key (also compiled into the release); a signed
    // license file is verified against it.
    'LICENSE_PUBLIC_KEY=-----BEGIN PUBLIC KEY-----\\nMCowBQYDK2VwAyEAS5CbGRunNAFxh+nlNMBuNkuu+2aedhBXvGaKcr4HguA=\\n-----END PUBLIC KEY-----',
    `INITIAL_PLAN_CODE=${state.planCode || 'starter'}`,
    `TRIAL_TYPE=${state.trialType}`,
    // The company's main market, applied on the first start while no market was chosen in the app.
    `COMPANY_MARKET=${state.companyMarket || ''}`,
    // Online license checks; the one-time code from the customer portal is used once at the first start.
    'LICENSE_SYNC=on',
    `LICENSE_ACTIVATION_CODE=${activationCodeValue(state.activationCode)}`,
    // Only an older installation keeps a machine value; a new one is identified by its own identity.
    ...(state.machineFingerprint ? [`MACHINE_FINGERPRINT=${state.machineFingerprint}`] : []),
    '',
    '# -- Capability Acquisition -----------------------------------------------',
    '# TWENTY_FIRST_API_KEY=',
    '# EXA_API_KEY=',
    'PLAYWRIGHT_MCP_ENABLED=false',
    'PLAYWRIGHT_MCP_URL=http://playwright-mcp:3100',
    `PLAYWRIGHT_MCP_TOKEN=${playwrightMcpToken}`,
    '# Browser tasks: off unless allowed here; the owner turns them on in the web app.',
    'BROWSER_ACTION_ENABLED=false',
    'BROWSER_ACTION_MAX_STEPS=20',
    '',
    '# -- Sandbox Executor (v4.4.0) -- isolated project build/run/test --------',
    'SANDBOX_EXECUTOR_URL=http://sandbox-executor:8080',
    `SANDBOX_EXECUTOR_INTERNAL_TOKEN=${sandboxToken}`,
    'SANDBOX_CPU_LIMIT=2',
    'SANDBOX_MEMORY_LIMIT_MB=2048',
    'SANDBOX_PIDS_LIMIT=256',
    '',
    '# -- Doc Renderer (v4.32.0) -- DOCX/PPTX/PDF rendering boundary -----------',
    'DOC_RENDERER_URL=http://doc-renderer:8080',
    `DOC_RENDERER_INTERNAL_TOKEN=${docRendererToken}`,
    '',
    '# -- Data gateway -- the only service that connects to a customer database (data sources) --',
    'DATA_GATEWAY_URL=http://data-gateway:8080',
    `DATA_GATEWAY_INTERNAL_TOKEN=${dataGatewayToken}`,
    '',
    '# -- Monitoring alerts (v4.121.0) -- the shared secret Grafana sends with an alert to the application --',
    `GRAFANA_ALERT_WEBHOOK_SECRET=${grafanaAlertToken}`,
    '',
    '# -- External Publish -- Cloudflare Tunnel + Direct DNS (v4.5.0) ----------',
    '# Off by default. Tunnel: solves NAT, bundles DNS+TLS, Cloudflare only --',
    '# set CLOUDFLARE_TUNNEL_ENABLED=true + CLOUDFLARE_ACCOUNT_ID, publish a',
    '# project with mode="tunnel" once to get a CLOUDFLARE_TUNNEL_TOKEN, then',
    '# start: docker compose --profile tunnel up -d cloudflared',
    'CLOUDFLARE_TUNNEL_ENABLED=false',
    '# CLOUDFLARE_ACCOUNT_ID=',
    '# CLOUDFLARE_TUNNEL_TOKEN=',
    '# Direct DNS (Cloudflare or Namecheap, whichever is configured above). Optional:',
    '# this server\'s address is derived from DOMAIN. Set it only as an override, for',
    '# example when DOMAIN is behind a proxy and does not resolve to this server.',
    '# PUBLIC_SERVER_IP=',
    '',
    '# -- Feature Flags --------------------------------------------------------',
    'DEPLOY_ENABLED=false',
    'RESOURCE_MANAGER_AUTO_REGISTER=true',
    'RESOURCE_MANAGER_ROUTING_STRATEGY=balanced',
    'PRODUCT_ASSURANCE_API_URL=http://api:8000',
    `EREZAGENT_VERSION=${VERSION}`,
    '# The Docker Compose project name: the data volumes are named after it, so it never changes. A folder that',
    `# already holds ${brandName()} data keeps the name it uses (the installer sets it before writing).`,
    'COMPOSE_PROJECT_NAME=erezagent',
  )

  return lines.join('\n')
}

export default function App() {
  // 'detect' first: an installation found in the install folder is offered an upgrade; with none
  // (or after the operator chooses another folder) the wizard starts as before. 'recover' is the third
  // mode: rebuild an existing environment on this machine from a recovery point.
  // 'windows' comes first on Windows, where ErezAgent runs inside WSL 2: prepare this computer, then the installer
  // inside WSL asks the usual questions (WindowsPrepareStep).
  const [mode, setMode] = useState<'detect' | 'wizard' | 'recover' | 'windows'>('detect')
  // The installer's own defaults for this computer; null until they are read.
  const [defaults, setDefaults] = useState<InstallerDefaults | null>(null)
  // The owner's explicit choices to continue past a stop of the first step's computer check.
  const [overrides, setOverrides] = useState<HostOverrides>(NO_OVERRIDES)
  // The License Agreement box of the first step and of the recovery screen (one acceptance for this run).
  const [eula, setEula] = useState<EulaAcceptance>(NO_ACCEPTANCE)
  // Where this run's log is written (secrets are never written to it), and the Quit button's state.
  const [logPath, setLogPath] = useState('')
  const [quitState, setQuitState] = useState<'idle' | 'stopping' | 'stopped' | 'refused'>('idle')
  const [quitMessage, setQuitMessage] = useState('')


  async function quitInstaller() {
    setQuitState('stopping')
    try {
      const resp = await fetch('/api/wizard/quit', { method: 'POST' })
      const data: { detail?: string; log?: string } = await resp.json().catch(() => ({}))
      if (!resp.ok) {
        setQuitState('refused')
        setQuitMessage(data.detail ?? 'The installer cannot be closed right now.')
        return
      }
      if (data.log) setLogPath(data.log)
      setQuitState('stopped')
    } catch {
      setQuitState('stopped')
    }
  }
  const [state, setState] = useState<WizardState & { planCode: PlanCode; companyMarket: CompanyMarket }>(() => ({
    step: 0,
    dockerStatus: null,
    trialType: 'trial_30',
    planCode: 'starter',
    companyMarket: suggestedMarket(typeof navigator === 'undefined' ? [] : navigator.languages ?? [navigator.language]),
    machineFingerprint: '',
    activationCode: '',
    ownerName: '',
    ownerEmail: '',
    domain: '',
    frontendPort: '3000',
    aiProvider: 'anthropic',
    ollamaUrl: 'http://host.docker.internal:11434',
    ollamaModel: 'llama3.2',
    apiKeys: { anthropic: '', google: '', openai: '', deepseek: '', xai: '', mistral: '', telegram: '', perplexity: '', sendgrid: '', elevenlabs: '', elevenlabsVoiceId: '' },
    emailProvider: 'none',
    emailFromAddress: '',
    voiceProvider: 'none',
    voiceboxUrl: 'http://voicebox:17493',
    secrets: { jwtSecret: '', encryptionKey: '', apiKey: '', adminPassword: '', dbPassword: '', redisPassword: '', grafanaPassword: '' },
    internalSecrets: newInternalSecrets(),
    backup: { type: 'docker', localPath: '', externalPath: '', s3Bucket: '', s3Region: 'us-east-1', s3AccessKey: '', s3SecretKey: '' },
    envContent: '',
    envEdited: false,
    existing: null,
    envMode: 'new',
    reviewOnly: false,
    baseline: null,
    confirmProjectName: '',
    installDir: DEFAULT_INSTALL_DIR,
    launchComplete: false,
    healthStatus: null,
    foundation: {
      company_name: '',
      company_identity: '',
      tagline: '',
      long_term_vision: '',
      target_market: '',
      value_proposition: '',
      business_model: '',
      core_values: [],
      non_negotiables: [],
      mission_headline: '',
      mission_context: '',
      mission_primary_metric: '',
      mission_target_value: '',
      mission_deadline: '',
      mission_key_results: [],
      skipped: false,
    },
  }))

  // The product name the pages show (a brand.env beside the installer can set it); also the window title.
  useEffect(() => {
    void loadBrand()
  }, [])

  useEffect(() => {
    fetch('/api/wizard/defaults')
      .then(r => (r.ok ? (r.json() as Promise<InstallerDefaults>) : null))
      .catch(() => null)
      .then(found => {
        const read = found ?? FALLBACK_DEFAULTS
        if (read.install_dir) setState(s => ({ ...s, installDir: read.install_dir }))
        if (read.windows_route === 'wsl') setMode('windows')
        setDefaults(read)
      })
  }, [])

  // The log moves into the install folder once an installation starts there, so it is asked for again per step.
  useEffect(() => {
    fetch('/api/wizard/log')
      .then(r => (r.ok ? r.json() : null))
      .then((d: { path?: string } | null) => {
        if (d?.path) setLogPath(d.path)
      })
      .catch(() => undefined)
  }, [state.step, mode])

  // An .env that already exists in the install folder: looked up once per folder (and again when the folder
  // changes). The answer fills the question screens with its values and selects "keep my settings".
  const stateRef = useRef(state)
  stateRef.current = state
  const existingRequest = useRef<{ dir: string; promise: Promise<ExistingEnv | null> } | null>(null)
  const [existingChecking, setExistingChecking] = useState(false)

  const applyExisting = useCallback((dir: string, data: ExistingEnv | null) => {
    setState(s => {
      if (s.installDir !== dir) return s
      if (!data || !data.exists) {
        return { ...s, existing: null, envMode: 'new', reviewOnly: false, baseline: null, confirmProjectName: '' }
      }
      const pre = prefillFromExisting(data)
      const filled = {
        ...s,
        existing: data,
        envMode: 'keep' as const,
        confirmProjectName: '',
        ownerName: pre.ownerName,
        ownerEmail: pre.ownerEmail,
        domain: pre.domain,
        frontendPort: pre.frontendPort,
        planCode: pre.planCode,
        companyMarket: pre.companyMarket ?? s.companyMarket,
        aiProvider: pre.aiProvider,
        ollamaUrl: pre.ollamaUrl,
        ollamaModel: pre.ollamaModel,
        emailProvider: pre.emailProvider,
        emailFromAddress: pre.emailFromAddress,
        voiceProvider: pre.voiceProvider,
        voiceboxUrl: pre.voiceboxUrl,
        apiKeys: {
          anthropic: '', google: '', openai: '', deepseek: '', xai: '', mistral: '', telegram: '', perplexity: '',
          sendgrid: '', elevenlabs: '', elevenlabsVoiceId: pre.elevenlabsVoiceId,
        },
        backup: { ...s.backup, ...pre.backup, s3AccessKey: '', s3SecretKey: '' },
      }
      return { ...filled, baseline: answersFromState(filled, data.secrets) }
    })
  }, [])

  const loadExisting = useCallback(
    (dir: string): Promise<ExistingEnv | null> => {
      if (existingRequest.current?.dir === dir) return existingRequest.current.promise
      setExistingChecking(true)
      const promise = fetch(`/api/wizard/existing-env?install_dir=${encodeURIComponent(dir)}`)
        .then(r => (r.ok ? (r.json() as Promise<ExistingEnv>) : null))
        .catch(() => null)
        .then(data => {
          if (existingRequest.current?.dir === dir) {
            applyExisting(dir, data)
            setExistingChecking(false)
          }
          return data
        })
      existingRequest.current = { dir, promise }
      return promise
    },
    [applyExisting],
  )

  useEffect(() => {
    if (mode !== 'wizard') return
    const dir = state.installDir
    const handle = setTimeout(() => {
      void loadExisting(dir)
    }, 400)
    return () => clearTimeout(handle)
  }, [mode, state.installDir, loadExisting])

  // Leaving the first step waits for the look at the folder, so the screens that follow start from its answers.
  const goNextFromFolder = useCallback(async () => {
    await loadExisting(stateRef.current.installDir)
    setState(s => ({ ...s, step: s.step + 1 }))
  }, [loadExisting])

  const goNext = useCallback(() => {
    setState(s => {
      const next = s.step + 1
      // The text is built from the answers when the preview opens, unless it was edited by hand; a file that is
      // kept is not shown as text (the preview lists the settings that change).
      if (next === 4 && s.envMode !== 'keep' && !s.envEdited) {
        return { ...s, step: next, envContent: buildEnvContent(s) }
      }
      return { ...s, step: next }
    })
  }, [])

  const goBack = useCallback(() => {
    setState(s => ({ ...s, step: Math.max(0, s.step - 1) }))
  }, [])

  const update = useCallback(<K extends keyof WizardState>(key: K, value: WizardState[K]) => {
    setState(s => ({ ...s, [key]: value }))
  }, [])

  const updateApiKeys = useCallback((keys: Partial<ApiKeys>) => {
    setState(s => ({ ...s, apiKeys: { ...s.apiKeys, ...keys } }))
  }, [])

  const updateSecrets = useCallback((secrets: Partial<Secrets>) => {
    setState(s => ({ ...s, secrets: { ...s.secrets, ...secrets } }))
  }, [])

  const updateBackup = useCallback((backup: Partial<BackupConfig>) => {
    setState(s => ({ ...s, backup: { ...s.backup, ...backup } }))
  }, [])

  const rebuildEnv = useCallback(() => {
    setState(s => ({ ...s, envContent: buildEnvContent(s), envEdited: false }))
  }, [])

  const updateFoundation = useCallback((data: Partial<FoundationData>) => {
    setState(s => ({ ...s, foundation: { ...s.foundation, ...data } }))
  }, [])

  return (
    <div className="min-h-screen flex flex-col" style={{ background: '#0a0f1e' }}>
      {/* Header */}
      <div
        className="flex items-center justify-between px-8 py-4 border-b"
        style={{ borderColor: 'rgba(0,212,255,0.1)', background: 'rgba(0,0,0,0.3)' }}
      >
        <div className="flex items-center gap-3">
          <img
            src="/assets/logo.png"
            alt=""
            width={40}
            height={40}
            className="h-10 w-10 shrink-0 object-contain"
          />
          <span className="font-mono text-sm tracking-widest" style={{ color: 'rgba(0,212,255,0.9)' }}>
            EREZAGENT INSTALLER
          </span>
          <span className="font-mono text-xs" style={{ color: 'rgba(255,255,255,0.2)' }}>
            v{VERSION}
          </span>
        </div>
        <div className="flex items-center gap-4">
          <div className="font-mono text-xs" style={{ color: 'rgba(255,255,255,0.25)' }}>
            {mode === 'wizard'
              ? `Step ${state.step + 1} / ${STEPS.length}`
              : mode === 'recover'
                ? 'Recover an existing environment'
                : mode === 'windows'
                  ? 'Prepare this computer'
                  : 'Existing installation'}
          </div>
          {/* Stops this installer and frees its port: the Windows build has no window of its own to close. */}
          <button
            onClick={() => void quitInstaller()}
            disabled={quitState === 'stopping' || quitState === 'stopped'}
            className="px-3 py-1 rounded-lg font-mono text-xs"
            style={{ border: '1px solid rgba(255,255,255,0.15)', color: 'rgba(255,255,255,0.6)' }}
          >
            Quit installer
          </button>
        </div>
      </div>

      {quitState === 'stopped' && (
        <div className="px-8 py-3 text-xs" style={{ background: 'rgba(0,212,255,0.06)', color: 'rgba(255,255,255,0.7)' }}>
          The installer has stopped. You can close this browser tab. To start it again, open the installer program again.
        </div>
      )}
      {quitState === 'refused' && (
        <div className="px-8 py-3 text-xs" style={{ background: 'rgba(255,184,0,0.08)', color: '#ffb800' }}>
          {quitMessage}
        </div>
      )}

      {defaults === null && (
        <div className="flex-1 px-8 py-8 text-sm" style={{ color: 'rgba(255,255,255,0.5)' }}>
          Checking this computer...
        </div>
      )}

      {/* Windows: prepare WSL 2, then the installer inside WSL continues in a new tab. */}
      {defaults !== null && mode === 'windows' && (
        <div className="flex-1 overflow-y-auto px-8 py-8 flex flex-col items-center">
          <div className="w-full max-w-2xl">
            <WindowsPrepareStep envFileBeside={defaults.env_file_beside} />
          </div>
        </div>
      )}

      {/* ErezAgent already runs on Docker Desktop on this computer (or support chose Docker Desktop): said once. */}
      {defaults !== null && defaults.windows_route === 'desktop' && defaults.windows_route_reason && mode === 'detect' && (
        <div className="px-8 py-3 text-xs" style={{ background: 'rgba(0,212,255,0.06)', color: 'rgba(255,255,255,0.7)' }}>
          {defaults.windows_route_reason}
        </div>
      )}

      {/* An installation in the default folder is offered an upgrade before the wizard starts. */}
      {defaults !== null && mode === 'detect' && (
        <div className="flex-1 overflow-y-auto px-8 py-8 flex flex-col items-center">
          <div className="w-full max-w-2xl">
            <UpgradeStep
              installDir={state.installDir}
              onInstallDirChange={d => update('installDir', d)}
              onContinue={() => setMode('wizard')}
              onRecover={() => setMode('recover')}
            />
          </div>
        </div>
      )}

      {/* Recover an existing environment: only the destination of the recovery points and the recovery key. */}
      {mode === 'recover' && (
        <div className="flex-1 overflow-y-auto px-8 py-8 flex flex-col items-center">
          <div className="w-full max-w-2xl">
            <RecoverStep
              installDir={state.installDir}
              onInstallDirChange={d => update('installDir', d)}
              eula={eula}
              onEula={setEula}
              onBack={() => setMode('detect')}
            />
          </div>
        </div>
      )}

      {/* Step indicators */}
      {mode === 'wizard' && (
      <div className="flex items-center px-8 py-5 gap-0 overflow-x-auto">
        {STEPS.map((s, i) => (
          <div key={i} className="flex items-center shrink-0">
            <div className="flex items-center gap-2">
              <div
                className="w-7 h-7 rounded-full flex items-center justify-center font-mono text-xs font-bold transition-all duration-300"
                style={
                  i < state.step
                    ? { background: 'rgba(0,212,255,0.2)', border: '1px solid rgba(0,212,255,0.5)', color: 'rgba(0,212,255,0.9)' }
                    : i === state.step
                    ? { background: 'rgba(0,212,255,0.15)', border: '1px solid rgba(0,212,255,0.8)', color: '#00d4ff', boxShadow: '0 0 12px rgba(0,212,255,0.25)' }
                    : { background: 'rgba(255,255,255,0.03)', border: '1px solid rgba(255,255,255,0.1)', color: 'rgba(255,255,255,0.25)' }
                }
              >
                {i < state.step ? '✓' : i + 1}
              </div>
              <span
                className="text-xs font-mono tracking-wide hidden sm:block"
                style={{
                  color: i === state.step ? 'rgba(0,212,255,0.9)' : i < state.step ? 'rgba(255,255,255,0.5)' : 'rgba(255,255,255,0.2)',
                }}
              >
                {s.label}
              </span>
            </div>
            {i < STEPS.length - 1 && (
              <div
                className="w-8 h-px mx-3 shrink-0"
                style={{ background: i < state.step ? 'rgba(0,212,255,0.3)' : 'rgba(255,255,255,0.07)' }}
              />
            )}
          </div>
        ))}
      </div>
      )}

      {/* Step content */}
      {mode === 'wizard' && (
      <div className="flex-1 overflow-y-auto px-8 pb-8 flex flex-col items-center">
        <div className="w-full max-w-2xl">
          {state.step === 0 && (
            <ExistingEnvPanel
              checking={existingChecking}
              existing={state.existing}
              mode={state.envMode}
              confirmProjectName={state.confirmProjectName}
              reviewOnly={state.reviewOnly}
              onMode={(m, reviewOnly) => setState(s => ({ ...s, envMode: m, reviewOnly: m === 'keep' && reviewOnly, confirmProjectName: '' }))}
              onConfirmProjectName={n => update('confirmProjectName', n)}
            />
          )}
          {state.step === 0 && !(state.envMode === 'keep' && state.reviewOnly) && (
            <EulaAcceptanceBox value={eula} onChange={setEula} />
          )}
          {state.step === 0 && (
            <DockerStep
              status={state.dockerStatus}
              onStatus={s => update('dockerStatus', s)}
              installDir={state.installDir}
              onInstallDirChange={d => update('installDir', d)}
              overrides={overrides}
              onOverrides={setOverrides}
              onNext={() => void goNextFromFolder()}
              blocked={!(state.envMode === 'keep' && state.reviewOnly) && !acceptanceReady(eula)}
              onRecover={() => setMode('recover')}
            />
          )}
          {state.step === 1 && (
            <TrialStep
              planCode={state.planCode}
              companyMarket={state.companyMarket}
              machineFingerprint={state.machineFingerprint}
              installDir={state.installDir}
              activationCode={state.activationCode}
              keptActivationCode={keptSecrets(state.existing).LICENSE_ACTIVATION_CODE}
              onPlanCode={t => setState(s => ({ ...s, planCode: t }))}
              onCompanyMarket={m => setState(s => ({ ...s, companyMarket: m }))}
              onFingerprint={f => update('machineFingerprint', f)}
              onActivationCode={c => update('activationCode', c)}
              onNext={goNext}
              onBack={goBack}
            />
          )}
          {state.step === 2 && (
            <ApiKeysStep
              ownerName={state.ownerName}
              ownerEmail={state.ownerEmail}
              domain={state.domain}
              frontendPort={state.frontendPort}
              keepMode={state.envMode === 'keep'}
              kept={keptSecrets(state.existing)}
              aiProvider={state.aiProvider}
              ollamaUrl={state.ollamaUrl}
              ollamaModel={state.ollamaModel}
              apiKeys={state.apiKeys}
              emailProvider={state.emailProvider}
              emailFromAddress={state.emailFromAddress}
              voiceProvider={state.voiceProvider}
              voiceboxUrl={state.voiceboxUrl}
              backup={state.backup}
              onOwnerName={n => update('ownerName', n)}
              onOwnerEmail={e => update('ownerEmail', e)}
              onDomain={d => update('domain', d)}
              onFrontendPort={p => update('frontendPort', p)}
              onAiProvider={p => update('aiProvider', p)}
              onOllamaUrl={u => update('ollamaUrl', u)}
              onOllamaModel={m => update('ollamaModel', m)}
              onUpdate={updateApiKeys}
              onEmailProvider={p => update('emailProvider', p)}
              onEmailFromAddress={a => update('emailFromAddress', a)}
              onVoiceProvider={p => update('voiceProvider', p)}
              onVoiceboxUrl={u => update('voiceboxUrl', u)}
              onBackup={updateBackup}
              onNext={goNext}
              onBack={goBack}
            />
          )}
          {state.step === 3 && (
            <SecretsStep
              keepMode={state.envMode === 'keep'}
              existingAccountKept={state.envMode === 'start_over' && Boolean(state.existing?.database_volume_exists)}
              generated={state.existing?.generated ?? null}
              secrets={state.secrets}
              onUpdate={updateSecrets}
              onNext={goNext}
              onBack={goBack}
            />
          )}
          {state.step === 4 && (
            <EnvPreviewStep
              envContent={state.envContent}
              envEdited={state.envEdited}
              keepMode={state.envMode === 'keep'}
              installDir={state.installDir}
              answers={changedAnswers(answersFromState(state, keptSecrets(state.existing)), state.baseline)}
              onEnvChange={c => setState(s => ({ ...s, envContent: c, envEdited: true }))}
              onRebuild={rebuildEnv}
              onNext={goNext}
              onBack={goBack}
            />
          )}
          {state.step === 5 && (
            <LaunchStep
              envContent={state.envMode === 'keep' ? `EREZAGENT_VERSION=${VERSION}\n` : state.envContent}
              installDir={state.installDir}
              envMode={state.envMode}
              reviewOnly={state.envMode === 'keep' && state.reviewOnly}
              existing={state.existing}
              answers={changedAnswers(answersFromState(state, keptSecrets(state.existing)), state.baseline)}
              confirmProjectName={state.confirmProjectName}
              onConfirmProjectName={n => update('confirmProjectName', n)}
              backupHostPath={state.backup.type === 'local' ? state.backup.localPath : ''}
              recoveryExternalPath={state.backup.type === 'external' ? state.backup.externalPath : ''}
              overrides={overrides}
              eula={eula}
              onDone={() => { update('launchComplete', true); goNext() }}
              onBack={goBack}
            />
          )}
          {state.step === 6 && (
            <SuccessStep
              keptEnv={state.envMode === 'keep'}
              existingAccountKept={state.envMode === 'start_over' && Boolean(state.existing?.database_volume_exists)}
              healthStatus={state.healthStatus}
              onHealthStatus={s => update('healthStatus', s)}
              onNext={goNext}
            />
          )}
          {state.step === 7 && (
            <CompanyFoundationStep
              foundation={state.foundation}
              installDir={state.installDir}
              onUpdate={updateFoundation}
              onNext={goNext}
              onBack={goBack}
            />
          )}
        </div>
      </div>
      )}

      {/* Where this run's log is (secrets are never written to it): the first thing support asks for. */}
      {logPath && (
        <div className="px-8 py-3 font-mono text-xs border-t" style={{ borderColor: 'rgba(255,255,255,0.06)', color: 'rgba(255,255,255,0.3)' }}>
          Installer log: <span className="select-all">{logPath}</span>
        </div>
      )}
    </div>
  )
}
