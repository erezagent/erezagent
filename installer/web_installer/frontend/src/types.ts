import type { Answers } from './envAnswers'

export interface DockerStatus {
  status: 'running' | 'not_running' | 'not_installed'
  version: string | null
  os: 'windows' | 'mac' | 'linux'
  // Why the daemon does not answer (stopped, WSL 2 missing, virtualization off), in plain English.
  reason?: string
  // Why Docker cannot be used: not_running, permission, arch, podman, snap, rootless, old, windows_containers.
  kind?: string
}

export interface ApiKeys {
  anthropic: string
  google: string
  openai: string
  deepseek: string
  xai: string
  mistral: string
  telegram: string
  perplexity: string
  sendgrid: string
  elevenlabs: string
  elevenlabsVoiceId: string
}

export interface Secrets {
  jwtSecret: string
  encryptionKey: string
  apiKey: string
  adminPassword: string
  dbPassword: string
  redisPassword: string
  grafanaPassword: string
}

// A secret of an .env that already exists, as far as it may be shown: set or not, and the last four characters.
export interface SecretState {
  set: boolean
  last4: string
}

// What the installer found in an .env that already exists (GET /api/wizard/existing-env).
export interface ExistingEnv {
  exists: boolean
  unreadable?: string
  // The settings the questions own, in clear.
  values: Record<string, string>
  // Secrets the person typed in an earlier run, and secrets the installer generated: never their values.
  secrets: Record<string, SecretState>
  generated: Record<string, SecretState>
  project_name: string
  project_problem: string
  database_volume_exists: boolean
  compose_present: boolean
}

// 'keep': the .env stays and the answers are applied to it. 'start_over': a new file replaces it (the old one is
// saved). 'new': there is no .env yet.
export type EnvMode = 'new' | 'keep' | 'start_over'

// Generated once and kept in the wizard's state, so stepping back and forth never changes them.
export interface InternalSecrets {
  appDbPassword: string
  sandboxToken: string
  docRendererToken: string
  playwrightMcpToken: string
  dataGatewayToken: string
  grafanaAlertToken: string
}

export interface BackupConfig {
  // 'external' is a folder for recovery points (a second disk, a USB drive, a mounted share).
  type: 'docker' | 'local' | 'external' | 's3'
  localPath: string
  externalPath: string
  s3Bucket: string
  s3Region: string
  s3AccessKey: string
  s3SecretKey: string
}

export interface HealthStatus {
  api: boolean
  db: boolean
  redis: boolean
  worker: boolean
  // Set while the API is down and its log says why it refused to start.
  detail?: string
  // The port the web application listens on (FRONTEND_PORT of the installation).
  frontend_port?: string
}

export interface FoundationData {
  company_name: string
  company_identity: string
  tagline: string
  long_term_vision: string
  target_market: string
  value_proposition: string
  business_model: string
  core_values: string[]
  non_negotiables: string[]
  mission_headline: string
  mission_context: string
  mission_primary_metric: string
  mission_target_value: string
  mission_deadline: string
  mission_key_results: string[]
  skipped: boolean
}

export interface WizardState {
  step: number
  dockerStatus: DockerStatus | null
  trialType: 'trial_14' | 'trial_30'
  // The machine value of an older installation whose .env holds one (kept so its trial stays bound to it); empty
  // for a new installation, which makes its own identity at its first start.
  machineFingerprint: string
  // The one-time code from the customer portal (optional).
  activationCode: string
  ownerName: string
  ownerEmail: string
  domain: string
  frontendPort: string
  aiProvider: 'anthropic' | 'openai' | 'google' | 'deepseek' | 'xai' | 'mistral' | 'ollama' | 'mock'
  ollamaUrl: string
  ollamaModel: string
  apiKeys: ApiKeys
  emailProvider: 'none' | 'sendgrid'
  emailFromAddress: string
  voiceProvider: 'elevenlabs' | 'openai' | 'voicebox' | 'none'
  voiceboxUrl: string
  secrets: Secrets
  internalSecrets: InternalSecrets
  backup: BackupConfig
  envContent: string
  // True once the .env text was edited by hand on the preview step: it is then not rebuilt from the answers.
  envEdited: boolean
  // An .env that already exists in the install folder, and what to do with it.
  existing: ExistingEnv | null
  envMode: EnvMode
  // "Review settings and restart": with a kept .env, only the settings are written and the services restarted;
  // nothing is downloaded or reinstalled.
  reviewOnly: boolean
  // The answers the screens started with when the existing .env filled them in; only differences are written.
  baseline: Answers | null
  // Typed by the person to confirm starting over while a database volume of the project exists.
  confirmProjectName: string
  installDir: string
  launchComplete: boolean
  healthStatus: HealthStatus | null
  foundation: FoundationData
}
