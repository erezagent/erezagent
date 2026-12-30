// The wizard's answers as .env settings, for the path that keeps an .env that already exists.
//
// The installer asks the same questions whether or not a file exists. With a file, the questions start from the
// file's own values (prefillFromExisting), and only what the person changed (changedAnswers) is sent to the
// installer, which writes just those settings and leaves every other line alone. A secret is never read back:
// the screens show "[set]" and the last four characters, an empty field keeps the stored one, and "-" clears it.
//
// The formats below are the same ones the installer's backend enforces (env_apply.py): a value is written on one
// line without quoting, so characters that Docker Compose or a shell would read as more than the value are refused.

import type { ApiKeys, BackupConfig, ExistingEnv, SecretState } from './types'
import type { PlanCode } from './steps/TrialStep'

// The company's main market, written to .env as COMPANY_MARKET and applied on the first start while no market was
// chosen in the app. Some skills are made for one country and run only where the market is that country.
export type CompanyMarket = 'global' | 'il' | 'us' | 'uk' | 'eu'
export const COMPANY_MARKETS: { id: CompanyMarket; label: string }[] = [
  { id: 'global', label: 'Global (no specific country)' },
  { id: 'il', label: 'Israel' },
  { id: 'us', label: 'United States' },
  { id: 'uk', label: 'United Kingdom' },
  { id: 'eu', label: 'European Union' },
]

// A browser set to Hebrew suggests Israel; anything else suggests Global.
export function suggestedMarket(languages: readonly string[]): CompanyMarket {
  return languages.some(l => /^(he|iw)\b/i.test(l)) ? 'il' : 'global'
}

export const CLEAR = '-'

export type AiProvider = 'anthropic' | 'openai' | 'google' | 'deepseek' | 'xai' | 'mistral' | 'ollama' | 'mock'
export type VoiceProvider = 'elevenlabs' | 'openai' | 'voicebox' | 'none'

// What the questions ask. WizardState carries these fields and more.
export interface AnswerSource {
  ownerName: string
  ownerEmail: string
  domain: string
  frontendPort: string
  planCode: PlanCode
  aiProvider: AiProvider
  ollamaUrl: string
  ollamaModel: string
  apiKeys: ApiKeys
  emailProvider: 'none' | 'sendgrid'
  emailFromAddress: string
  voiceProvider: VoiceProvider
  voiceboxUrl: string
  backup: BackupConfig
  // The one-time code from the customer portal (the plan step); optional.
  activationCode?: string
}

export interface Answers {
  // Setting -> value, for the settings that are not secret.
  values: Record<string, string>
  // Setting -> the secret the person typed ("-" clears). A secret left empty is not listed: it stays as it is.
  secrets: Record<string, string>
}

export const DEFAULT_FRONTEND_PORT = '3000'
const DEFAULT_BACKUP_PATH = './backups'
const DEFAULT_RECOVERY_PATH = './backups-external'

// The same shapes as env_apply.py.
export const NAME_PATTERN = /^[^\u0000-\u001f\u007f$#"`\\]{1,80}$/
export const NAME_HELP = "Use letters, digits, spaces and . , - ' ( ) & only (no $, #, quotes or backslashes)."
export const OWNER_EMAIL_PATTERN = /^[A-Za-z0-9._%+'-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$/
const SENDER_ADDRESS_PATTERN = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$/
const SENDGRID_KEY_SHAPE = /^[A-Za-z0-9._-]+$/
const HOST_PATTERN = /^(localhost|[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+)$/
const URL_PATTERN = /^https?:\/\/[A-Za-z0-9._~:/-]{1,200}$/
const MODEL_PATTERN = /^[A-Za-z0-9._:/-]{1,100}$/
const VOICE_ID_PATTERN = /^[A-Za-z0-9_-]{0,64}$/
const BUCKET_PATTERN = /^[A-Za-z0-9.-]{0,63}$/
const REGION_PATTERN = /^[a-z0-9-]{0,30}$/
const FOLDER_PATTERN = /^[A-Za-z0-9 ._/\\:-]{1,260}$/
const DRIVE_PATTERN = /^[A-Za-z]:[\\/]/
export const SECRET_VALUE_PATTERN = /^[A-Za-z0-9._~+/=:@-]{6,400}$/
// Passwords and signing keys the installer writes into connection addresses and the file itself.
export const PASSWORD_PATTERN = /^[A-Za-z0-9._~-]{8,200}$/
export const LONG_SECRET_PATTERN = /^[A-Za-z0-9._~-]{32,200}$/
export const FERNET_PATTERN = /^[A-Za-z0-9_-]{43}=$/

// The name as it is written to .env: unsafe characters removed, and quoted when it holds an apostrophe.
export function ownerNameForEnv(name: string): string {
  const cleaned = (name || '').replace(/[\u0000-\u001f\u007f$#"`\\]/g, '').replace(/\s+/g, ' ').trim().slice(0, 80)
  const value = cleaned || 'Owner'
  return value.includes("'") ? `"${value}"` : value
}

export function ownerNameValue(name: string): string {
  const cleaned = (name || '').replace(/\s+/g, ' ').trim()
  return cleaned || 'Owner'
}

export function secretHint(kept: SecretState | undefined): string {
  if (!kept?.set) return ''
  return kept.last4 ? `[set] ····${kept.last4}` : '[set]'
}

// A key is "known" when a usable one will exist after the launch: one was typed, or one is stored and not being cleared.
export function keyKnown(typed: string, kept: SecretState | undefined): boolean {
  const value = typed.trim()
  if (value === CLEAR) return false
  return value !== '' || Boolean(kept?.set)
}

// A one-time activation code from the customer portal as it is written to .env: spaces removed, upper case; '' when
// the text cannot be a code. The same rule as install.sh (activation_code_normalise) and install.ps1
// (ConvertTo-ActivationCode); the application uses LICENSE_ACTIVATION_CODE once and ignores it afterwards.
const ACTIVATION_CODE_PATTERN = /^[0-9A-Z][0-9A-Z-]{3,62}[0-9A-Z]$/
export const ACTIVATION_CODE_HELP =
  'Paste the code exactly as the customer portal shows it: letters, digits and dashes, for example 7KQ2M-9X4TD-HB3RW-0PZ6C.'

export function activationCodeValue(typed: string): string {
  const code = (typed || '').replace(/\s+/g, '').toUpperCase()
  return ACTIVATION_CODE_PATTERN.test(code) ? code : ''
}

export function activationCodeProblem(typed: string): string {
  const value = (typed || '').trim()
  if (!value || value === CLEAR) return ''
  return activationCodeValue(value) ? '' : ACTIVATION_CODE_HELP
}

function folderProblem(value: string): string {
  if (!value) return ''
  if (!FOLDER_PATTERN.test(value)) return 'Only letters, digits, spaces and . _ - / and backslash are allowed (no $, # or quotes).'
  if (value.includes(':') && !DRIVE_PATTERN.test(value)) return 'A colon is allowed only after a drive letter (for example D:\\Backups).'
  return ''
}

function typedSecretProblem(value: string): string {
  const typed = value.trim()
  if (!typed || typed === CLEAR) return ''
  return SECRET_VALUE_PATTERN.test(typed)
    ? ''
    : 'This key has characters that cannot be stored in the .env file (spaces, quotes, $, # or a backslash), or is too short. Paste it exactly as the provider shows it.'
}

// A problem in words per field; an empty object means every answer can be written.
export function answerProblems(source: Omit<AnswerSource, 'planCode'>): Record<string, string> {
  const problems: Record<string, string> = {}
  const name = (source.ownerName || '').trim()
  if (name && !NAME_PATTERN.test(name)) problems.ownerName = NAME_HELP
  const email = (source.ownerEmail || '').trim()
  if (email && !OWNER_EMAIL_PATTERN.test(email)) problems.ownerEmail = 'Enter one plain e-mail address, or leave it empty.'
  const domain = (source.domain || '').trim()
  if (domain && !HOST_PATTERN.test(domain)) problems.domain = 'Enter a host name such as ai.example.com, without https:// or a path.'
  const port = (source.frontendPort || '').trim()
  if (port && !(/^[0-9]{1,5}$/.test(port) && Number(port) >= 1 && Number(port) <= 65535)) {
    problems.frontendPort = 'The port must be a number between 1 and 65535.'
  }
  if (source.aiProvider === 'ollama') {
    if (source.ollamaUrl && !URL_PATTERN.test(source.ollamaUrl.trim())) problems.ollamaUrl = 'Enter an address that starts with http:// or https://.'
    if (source.ollamaModel && !MODEL_PATTERN.test(source.ollamaModel.trim())) problems.ollamaModel = 'The model name has characters that cannot be used.'
  }
  if (source.emailProvider === 'sendgrid' && source.emailFromAddress.trim() && !SENDER_ADDRESS_PATTERN.test(source.emailFromAddress.trim())) {
    problems.emailFromAddress = 'Enter one plain sender address.'
  }
  if (source.voiceProvider === 'voicebox' && source.voiceboxUrl && !URL_PATTERN.test(source.voiceboxUrl.trim())) {
    problems.voiceboxUrl = 'Enter an address that starts with http:// or https://.'
  }
  if (source.voiceProvider === 'elevenlabs' && !VOICE_ID_PATTERN.test(source.apiKeys.elevenlabsVoiceId.trim())) {
    problems.elevenlabsVoiceId = 'The voice id has characters that cannot be used.'
  }
  const activation = activationCodeProblem(source.activationCode ?? '')
  if (activation) problems.activationCode = activation
  const backup = source.backup
  if (backup.type === 'local') {
    const problem = folderProblem(backup.localPath.trim())
    if (problem) problems.localPath = problem
  }
  if (backup.type === 'external') {
    const problem = folderProblem(backup.externalPath.trim())
    if (problem) problems.externalPath = problem
  }
  if (backup.type === 's3') {
    if (!BUCKET_PATTERN.test(backup.s3Bucket.trim())) problems.s3Bucket = 'The bucket name has characters that cannot be used.'
    if (!REGION_PATTERN.test(backup.s3Region.trim())) problems.s3Region = 'The region has characters that cannot be used.'
    const access = typedSecretProblem(backup.s3AccessKey)
    if (access) problems.s3AccessKey = access
    const secret = typedSecretProblem(backup.s3SecretKey)
    if (secret) problems.s3SecretKey = secret
  }
  for (const field of ['anthropic', 'google', 'openai', 'deepseek', 'xai', 'mistral', 'telegram', 'perplexity', 'sendgrid', 'elevenlabs'] as const) {
    const problem = field === 'sendgrid' ? '' : typedSecretProblem(source.apiKeys[field])
    if (problem) problems[field] = problem
  }
  return problems
}

const SECRET_SETTINGS: Array<{ setting: string; read: (s: AnswerSource) => string }> = [
  { setting: 'ANTHROPIC_API_KEY', read: s => s.apiKeys.anthropic },
  { setting: 'GOOGLE_API_KEY', read: s => s.apiKeys.google },
  { setting: 'OPENAI_API_KEY', read: s => s.apiKeys.openai },
  { setting: 'DEEPSEEK_API_KEY', read: s => s.apiKeys.deepseek },
  { setting: 'XAI_API_KEY', read: s => s.apiKeys.xai },
  { setting: 'MISTRAL_API_KEY', read: s => s.apiKeys.mistral },
  { setting: 'TELEGRAM_BOT_TOKEN', read: s => s.apiKeys.telegram },
  { setting: 'PERPLEXITY_API_KEY', read: s => s.apiKeys.perplexity },
  { setting: 'SENDGRID_API_KEY', read: s => s.apiKeys.sendgrid },
  { setting: 'ELEVENLABS_API_KEY', read: s => s.apiKeys.elevenlabs },
]

// The answers as .env settings. ``kept`` says which secrets are already stored (so a stored key counts when the
// e-mail and voice choices are checked) and is empty for a new file.
export function answersFromState(source: AnswerSource, kept: Record<string, SecretState> = {}): Answers {
  const values: Record<string, string> = {}
  const secrets: Record<string, string> = {}
  const name = ownerNameValue(source.ownerName)
  values.OWNER_NAME = name
  values.VITE_OWNER_NAME = name
  const ownerEmail = source.ownerEmail.trim()
  values.OWNER_EMAIL = OWNER_EMAIL_PATTERN.test(ownerEmail) ? ownerEmail : ''
  values.DOMAIN = source.domain.trim() || 'localhost'
  values.FRONTEND_PORT = source.frontendPort.trim() || DEFAULT_FRONTEND_PORT
  values.INITIAL_PLAN_CODE = source.planCode
  values.MODEL_PROVIDER_OVERRIDE = source.aiProvider === 'anthropic' ? '' : source.aiProvider
  if (source.aiProvider === 'ollama') {
    values.OLLAMA_BASE_URL = source.ollamaUrl.trim() || 'http://host.docker.internal:11434'
    values.OLLAMA_DEFAULT_MODEL = source.ollamaModel.trim() || 'llama3.2'
  }

  const known = (typed: string, setting: string) => keyKnown(typed, kept[setting])
  const sender = source.emailFromAddress.trim()
  const emailReady =
    source.emailProvider === 'sendgrid' &&
    SENDER_ADDRESS_PATTERN.test(sender) &&
    (source.apiKeys.sendgrid.trim() === ''
      ? Boolean(kept.SENDGRID_API_KEY?.set)
      : SENDGRID_KEY_SHAPE.test(source.apiKeys.sendgrid.trim()))
  values.EMAIL_PROVIDER = emailReady ? 'sendgrid' : 'mock'
  values.EMAIL_FROM_ADDRESS = emailReady ? sender : ''

  const openaiKnown = known(source.apiKeys.openai, 'OPENAI_API_KEY')
  if (source.voiceProvider === 'elevenlabs' && known(source.apiKeys.elevenlabs, 'ELEVENLABS_API_KEY')) {
    values.TTS_PROVIDER = 'elevenlabs'
    values.STT_PROVIDER = openaiKnown ? 'openai' : 'mock'
    values.ELEVENLABS_VOICE_ID = source.apiKeys.elevenlabsVoiceId.trim()
  } else if (source.voiceProvider === 'openai' && openaiKnown) {
    values.TTS_PROVIDER = 'openai'
    values.STT_PROVIDER = 'openai'
  } else if (source.voiceProvider === 'voicebox') {
    values.TTS_PROVIDER = 'voicebox'
    values.STT_PROVIDER = 'voicebox'
    values.VOICEBOX_API_URL = source.voiceboxUrl.trim() || 'http://voicebox:17493'
  } else {
    values.TTS_PROVIDER = 'mock'
    values.STT_PROVIDER = 'mock'
  }

  const backup = source.backup
  if (backup.type === 'local') values.BACKUP_HOST_PATH = backup.localPath.trim() || DEFAULT_BACKUP_PATH
  if (backup.type === 'external') values.RECOVERY_EXTERNAL_PATH = backup.externalPath.trim() || DEFAULT_RECOVERY_PATH
  if (backup.type === 's3') {
    values.BACKUP_S3_BUCKET = backup.s3Bucket.trim()
    values.BACKUP_S3_REGION = backup.s3Region.trim() || 'us-east-1'
    if (backup.s3AccessKey.trim()) secrets.BACKUP_S3_ACCESS_KEY = backup.s3AccessKey.trim()
    if (backup.s3SecretKey.trim()) secrets.BACKUP_S3_SECRET_KEY = backup.s3SecretKey.trim()
  }

  // The activation code is a secret like a typed key: left empty it keeps what the file holds, "-" clears it.
  const activation = (source.activationCode ?? '').trim()
  if (activation === CLEAR) secrets.LICENSE_ACTIVATION_CODE = CLEAR
  else if (activationCodeValue(activation)) secrets.LICENSE_ACTIVATION_CODE = activationCodeValue(activation)

  for (const { setting, read } of SECRET_SETTINGS) {
    // A key for a choice that is not selected is not written (an e-mail key without the e-mail choice, and so on).
    if (setting === 'SENDGRID_API_KEY' && source.emailProvider !== 'sendgrid') continue
    if (setting === 'ELEVENLABS_API_KEY' && source.voiceProvider !== 'elevenlabs') continue
    const typed = read(source).trim()
    if (typed) secrets[setting] = typed
  }
  return { values, secrets }
}

// What differs from the answers the prefilled screens started with: these are the only settings that are written.
// A secret is listed when something was typed (a new value, or "-" to clear it).
export function changedAnswers(current: Answers, baseline: Answers | null): Answers {
  const values: Record<string, string> = {}
  for (const [key, value] of Object.entries(current.values)) {
    if (baseline === null || baseline.values[key] !== value) values[key] = value
  }
  return { values, secrets: { ...current.secrets } }
}

// The screens' fields, filled from the settings of the .env that is kept.
export interface Prefill {
  ownerName: string
  ownerEmail: string
  domain: string
  frontendPort: string
  planCode: PlanCode
  // The kept file's main market when it names a known one; absent otherwise (the screen keeps its suggestion).
  companyMarket?: CompanyMarket
  aiProvider: AiProvider
  ollamaUrl: string
  ollamaModel: string
  emailProvider: 'none' | 'sendgrid'
  emailFromAddress: string
  voiceProvider: VoiceProvider
  voiceboxUrl: string
  elevenlabsVoiceId: string
  backup: Pick<BackupConfig, 'type' | 'localPath' | 'externalPath' | 's3Bucket' | 's3Region'>
}

const PLAN_CODES: PlanCode[] = ['starter', 'builder', 'agency', 'business', 'business_plus', 'enterprise']
const AI_PROVIDERS: AiProvider[] = ['openai', 'google', 'deepseek', 'xai', 'mistral', 'ollama', 'mock']

export function prefillFromExisting(existing: ExistingEnv): Prefill {
  const v = existing.values
  const override = (v.MODEL_PROVIDER_OVERRIDE || '').trim().toLowerCase()
  const aiProvider: AiProvider = (AI_PROVIDERS as string[]).includes(override) ? (override as AiProvider) : 'anthropic'
  const plan = (v.INITIAL_PLAN_CODE || '').trim()
  const tts = (v.TTS_PROVIDER || '').trim().toLowerCase()
  const voiceProvider: VoiceProvider = tts === 'elevenlabs' || tts === 'openai' || tts === 'voicebox' ? tts : 'none'
  const domain = (v.DOMAIN || '').trim()
  const hostPath = (v.BACKUP_HOST_PATH || '').trim()
  const recoveryPath = (v.RECOVERY_EXTERNAL_PATH || '').trim()
  const bucket = (v.BACKUP_S3_BUCKET || '').trim()
  const localPath = hostPath && hostPath !== DEFAULT_BACKUP_PATH && hostPath !== 'backups' ? hostPath : ''
  const externalPath = recoveryPath && recoveryPath !== DEFAULT_RECOVERY_PATH ? recoveryPath : ''
  const type: BackupConfig['type'] = bucket ? 's3' : externalPath ? 'external' : localPath ? 'local' : 'docker'
  return {
    ownerName: (v.OWNER_NAME || '').trim() === 'Owner' ? '' : (v.OWNER_NAME || '').trim(),
    ownerEmail: (v.OWNER_EMAIL || '').trim(),
    domain: domain === 'localhost' ? '' : domain,
    frontendPort: (v.FRONTEND_PORT || '').trim() || DEFAULT_FRONTEND_PORT,
    planCode: (PLAN_CODES as string[]).includes(plan) ? (plan as PlanCode) : 'starter',
    companyMarket: COMPANY_MARKETS.find(m => m.id === (v.COMPANY_MARKET || '').trim().toLowerCase())?.id,
    aiProvider,
    ollamaUrl: (v.OLLAMA_BASE_URL || '').trim() || 'http://host.docker.internal:11434',
    ollamaModel: (v.OLLAMA_DEFAULT_MODEL || '').trim() || 'llama3.2',
    emailProvider: (v.EMAIL_PROVIDER || '').trim().toLowerCase() === 'sendgrid' ? 'sendgrid' : 'none',
    emailFromAddress: (v.EMAIL_FROM_ADDRESS || '').trim(),
    voiceProvider,
    voiceboxUrl: (v.VOICEBOX_API_URL || '').trim() || 'http://voicebox:17493',
    elevenlabsVoiceId: (v.ELEVENLABS_VOICE_ID || '').trim(),
    backup: {
      type,
      localPath,
      externalPath,
      s3Bucket: bucket,
      s3Region: (v.BACKUP_S3_REGION || '').trim() || 'us-east-1',
    },
  }
}

export function keptSecrets(existing: ExistingEnv | null): Record<string, SecretState> {
  return existing?.secrets ?? {}
}
