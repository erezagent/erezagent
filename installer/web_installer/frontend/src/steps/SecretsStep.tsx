import { useEffect } from 'react'
import type { Secrets, SecretState } from '../types'
import { FERNET_PATTERN, LONG_SECRET_PATTERN, PASSWORD_PATTERN, secretHint } from '../envAnswers'
import { Card, BottomBar, NextButton, BackButton } from './DockerStep'
import { brandName } from '../brand'

interface Props {
  // An existing .env is kept: its generated keys stay as they are and are not shown or edited here.
  keepMode: boolean
  // A new file over an existing database: the database keeps its admin account and passwords, so the new Admin
  // Password and Database Password below are not used for it.
  existingAccountKept?: boolean
  generated: Record<string, SecretState> | null
  secrets: Secrets
  onUpdate: (s: Partial<Secrets>) => void
  onNext: () => void
  onBack: () => void
}

function hex(bytes: number): string {
  const arr = new Uint8Array(bytes)
  crypto.getRandomValues(arr)
  return Array.from(arr).map(b => b.toString(16).padStart(2, '0')).join('')
}

function b64(bytes: number): string {
  const arr = new Uint8Array(bytes)
  crypto.getRandomValues(arr)
  return btoa(String.fromCharCode(...arr))
}

// A Fernet key is URL-safe base64 of 32 random bytes ("+" -> "-", "/" -> "_");
// standard base64 is rejected by the API whenever it contains "+" or "/".
function fernetKey(): string {
  return b64(32).replace(/\+/g, '-').replace(/\//g, '_')
}

function alphanumeric(len: number): string {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'
  const arr = new Uint8Array(len)
  crypto.getRandomValues(arr)
  return Array.from(arr).map(b => chars[b % chars.length]).join('')
}

function generateAll(): Secrets {
  return {
    jwtSecret: hex(32),
    encryptionKey: fernetKey(),
    apiKey: alphanumeric(32),
    adminPassword: alphanumeric(24),
    dbPassword: alphanumeric(24),
    redisPassword: alphanumeric(24),
    grafanaPassword: alphanumeric(16),
  }
}

// The generated secrets of an existing .env, shown only as set / last four characters.
const KEPT_FIELDS: Array<{ setting: string; label: string }> = [
  { setting: 'JWT_SECRET_KEY', label: 'JWT Secret Key' },
  { setting: 'CREDENTIAL_ENCRYPTION_KEY', label: 'Credential Encryption Key' },
  { setting: 'EREZAGENT_API_KEY', get label() { return `${brandName()} API Key` } },
  { setting: 'ADMIN_PASSWORD', label: 'Admin Password' },
  { setting: 'POSTGRES_PASSWORD', label: 'Database Password' },
  { setting: 'REDIS_PASSWORD', label: 'Redis Password' },
  { setting: 'GRAFANA_ADMIN_PASSWORD', label: 'Grafana Admin Password' },
]

// What each key must look like so ErezAgent starts and the .env file reads back unchanged.
function problemFor(key: keyof Secrets, value: string): string {
  if (!value) return ''
  if (key === 'encryptionKey') return FERNET_PATTERN.test(value) ? '' : 'Must be a 44-character URL-safe key ending in = (use the generated one).'
  if (key === 'jwtSecret' || key === 'apiKey') {
    return LONG_SECRET_PATTERN.test(value) ? '' : 'Use at least 32 letters, digits or . _ ~ - (no spaces or symbols).'
  }
  return PASSWORD_PATTERN.test(value) ? '' : 'Use at least 8 letters, digits or . _ ~ - (no spaces or symbols).'
}

const FIELDS: Array<{ key: keyof Secrets; label: string; desc: string }> = [
  { key: 'jwtSecret',       label: 'JWT Secret Key',                desc: '64-char hex — signs authentication tokens' },
  { key: 'encryptionKey',   label: 'Credential Encryption Key',     desc: '32-byte base64 — encrypts stored credentials (Fernet)' },
  { key: 'apiKey',          get label() { return `${brandName()} API Key` }, desc: '32-char alphanumeric — authenticates internal calls' },
  { key: 'adminPassword',   label: 'Admin Password',                desc: 'Web UI login password' },
  { key: 'dbPassword',      label: 'Database Password',             desc: 'PostgreSQL password (used in DATABASE_URL)' },
  { key: 'redisPassword',   label: 'Redis Password',                desc: 'Redis auth password (used in REDIS_URL)' },
  { key: 'grafanaPassword', label: 'Grafana Admin Password',        desc: 'Log into Grafana at :3001' },
]

export default function SecretsStep({ keepMode, existingAccountKept = false, generated, secrets, onUpdate, onBack, onNext }: Props) {
  const hasAll = FIELDS.every(f => !!secrets[f.key])
  const problems = FIELDS.filter(f => problemFor(f.key, secrets[f.key]))

  useEffect(() => {
    if (!keepMode && !hasAll) {
      onUpdate(generateAll())
    }
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])

  function regenerate() {
    onUpdate(generateAll())
  }

  function copyAll() {
    const text = [
      `JWT_SECRET_KEY=${secrets.jwtSecret}`,
      `CREDENTIAL_ENCRYPTION_KEY=${secrets.encryptionKey}`,
      `EREZAGENT_API_KEY=${secrets.apiKey}`,
      `ADMIN_PASSWORD=${secrets.adminPassword}`,
      `POSTGRES_PASSWORD=${secrets.dbPassword}`,
      `REDIS_PASSWORD=${secrets.redisPassword}`,
      `GRAFANA_ADMIN_PASSWORD=${secrets.grafanaPassword}`,
    ].join('\n')
    void navigator.clipboard.writeText(text)
  }

  if (keepMode) {
    return (
      <Card
        title="Step 4 — Security Keys"
        subtitle="Your existing keys and passwords stay exactly as they are. They are not shown, changed or replaced."
      >
        <div className="space-y-3">
          <div className="rounded-lg p-3 text-xs" style={{ background: 'rgba(0,212,255,0.05)', border: '1px solid rgba(0,212,255,0.15)', color: 'rgba(255,255,255,0.6)' }}>
            Replacing the database password, the encryption key or the signing key would break the installation you
            have: the database would reject the new password, and every connected account would become unreadable.
            To start with new keys instead, go back to the first step and choose Start over with a new file.
          </div>
          {KEPT_FIELDS.map(f => (
            <div key={f.setting} className="flex items-center justify-between rounded-lg px-3 py-2" style={{ background: 'rgba(255,255,255,0.02)', border: '1px solid rgba(255,255,255,0.05)' }}>
              <span className="font-mono text-xs" style={{ color: 'rgba(255,255,255,0.55)' }}>{f.label}</span>
              <span className="font-mono text-xs" style={{ color: generated?.[f.setting]?.set ? 'rgba(0,212,255,0.7)' : '#ffb800' }}>
                {generated?.[f.setting]?.set ? secretHint(generated[f.setting]) : 'not set: it is generated when the installation starts'}
              </span>
            </div>
          ))}
        </div>
        <BottomBar>
          <BackButton onClick={onBack} />
          <NextButton onClick={onNext} />
        </BottomBar>
      </Card>
    )
  }

  return (
    <Card
      title="Step 4 — Security Keys"
      subtitle="All keys are generated locally in your browser — never sent to any server. You can edit any field before continuing. Save them somewhere safe."
    >
      <div className="space-y-4">
        <div
          className="rounded-lg p-3 flex items-start gap-2 text-xs"
          style={{ background: 'rgba(255,180,0,0.06)', border: '1px solid rgba(255,180,0,0.2)' }}
        >
          <span style={{ color: '#ffb800' }}>⚠</span>
          <span style={{ color: 'rgba(255,255,255,0.55)' }}>
            Save these keys before continuing. If you lose them, you will need to reset your installation.
          </span>
        </div>

        {existingAccountKept && (
          <div className="rounded-lg p-3 text-xs" style={{ background: 'rgba(0,212,255,0.05)', border: '1px solid rgba(0,212,255,0.15)', color: 'rgba(255,255,255,0.6)' }}>
            Your existing database already holds the admin account and its password, so it keeps them: the earlier Admin
            Password and Database Password are carried into the new file, and the two values below are not used for it.
          </div>
        )}

        {FIELDS.map(f => (
          <div key={f.key} className="space-y-1">
            <div className="flex items-center justify-between">
              <label className="font-mono text-xs" style={{ color: 'rgba(255,255,255,0.45)' }}>{f.label}</label>
              <span className="text-[10px]" style={{ color: 'rgba(255,255,255,0.2)' }}>{f.desc}</span>
            </div>
            <div className="relative">
              <input
                value={secrets[f.key]}
                onChange={e => onUpdate({ [f.key]: e.target.value } as Partial<Secrets>)}
                className="w-full px-3 py-2 pr-16 rounded-lg font-mono text-xs outline-hidden"
                style={{
                  background: 'rgba(0,212,255,0.04)',
                  border: '1px solid rgba(0,212,255,0.12)',
                  color: 'rgba(255,255,255,0.7)',
                  letterSpacing: '0.05em',
                }}
                placeholder="Enter custom value or use generated"
                autoComplete="off"
              />
              <button
                onClick={() => void navigator.clipboard.writeText(secrets[f.key])}
                className="absolute right-2 top-1/2 -translate-y-1/2 font-mono text-[10px] px-2 py-1 rounded-sm"
                style={{ color: 'rgba(0,212,255,0.6)', background: 'rgba(0,212,255,0.08)' }}
              >
                Copy
              </button>
            </div>
            {problemFor(f.key, secrets[f.key]) && (
              <p className="text-xs" style={{ color: '#ff6b6b' }}>{problemFor(f.key, secrets[f.key])}</p>
            )}
          </div>
        ))}

        <div className="flex gap-3">
          <button
            onClick={regenerate}
            className="px-4 py-2 rounded-lg font-mono text-sm transition-all"
            style={{ border: '1px solid rgba(255,255,255,0.1)', color: 'rgba(255,255,255,0.45)' }}
          >
            Regenerate all
          </button>
          <button
            onClick={copyAll}
            className="px-4 py-2 rounded-lg font-mono text-sm transition-all"
            style={{ border: '1px solid rgba(0,212,255,0.2)', color: 'rgba(0,212,255,0.7)' }}
          >
            Copy all
          </button>
        </div>
      </div>

      <BottomBar>
        <BackButton onClick={onBack} />
        <NextButton disabled={!hasAll || problems.length > 0} onClick={onNext} />
      </BottomBar>
    </Card>
  )
}
