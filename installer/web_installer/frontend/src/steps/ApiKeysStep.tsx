import React, { useState } from 'react'
import type { ApiKeys, BackupConfig, SecretState } from '../types'
import { answerProblems, keyKnown, secretHint } from '../envAnswers'
import { Card, BottomBar, NextButton, BackButton } from './DockerStep'
import { useBrand, brandName } from '../brand'

type AiProvider = 'anthropic' | 'openai' | 'google' | 'deepseek' | 'xai' | 'mistral' | 'ollama' | 'mock'
type VoiceProvider = 'elevenlabs' | 'openai' | 'voicebox' | 'none'
type EmailProvider = 'none' | 'sendgrid'

interface Props {
  ownerName: string
  ownerEmail: string
  domain: string
  frontendPort: string
  // An existing .env is kept: the fields start from its values, and a stored secret shows as [set].
  keepMode: boolean
  kept: Record<string, SecretState>
  aiProvider: AiProvider
  ollamaUrl: string
  ollamaModel: string
  apiKeys: ApiKeys
  emailProvider: EmailProvider
  emailFromAddress: string
  voiceProvider: VoiceProvider
  voiceboxUrl: string
  backup: BackupConfig
  onOwnerName: (n: string) => void
  onOwnerEmail: (e: string) => void
  onDomain: (d: string) => void
  onFrontendPort: (p: string) => void
  onAiProvider: (p: AiProvider) => void
  onOllamaUrl: (u: string) => void
  onOllamaModel: (m: string) => void
  onUpdate: (k: Partial<ApiKeys>) => void
  onEmailProvider: (p: EmailProvider) => void
  onEmailFromAddress: (a: string) => void
  onVoiceProvider: (p: VoiceProvider) => void
  onVoiceboxUrl: (u: string) => void
  onBackup: (b: Partial<BackupConfig>) => void
  onNext: () => void
  onBack: () => void
}

const PROVIDERS: Array<{ id: AiProvider; label: string; hint: string }> = [
  { id: 'anthropic', label: 'Anthropic Claude', hint: 'Recommended — powers all AI agents. Requires an API key.' },
  { id: 'openai', label: 'OpenAI', hint: 'GPT models. Requires an OpenAI API key.' },
  { id: 'google', label: 'Google Gemini', hint: 'Gemini Pro / Flash models. Requires a Google AI Studio key.' },
  { id: 'deepseek', label: 'DeepSeek', hint: 'Requires a DeepSeek API key.' },
  { id: 'xai', label: 'xAI (Grok)', hint: 'Requires an xAI API key.' },
  { id: 'mistral', label: 'Mistral', hint: 'Requires a Mistral API key.' },
  { id: 'ollama', label: 'Ollama (local)', hint: 'Run models locally on this machine — no API key, no cloud.' },
  { id: 'mock', label: 'Mock (no AI)', hint: 'UI testing only — agents return placeholder responses.' },
]

const EMAIL_OPTIONS: Array<{ id: EmailProvider; label: string; hint: string }> = [
  { id: 'none', label: 'Skip for now', hint: 'Trial and license reminders appear in the app and via Telegram only. You can add email later in .env.' },
  { id: 'sendgrid', label: 'SendGrid', hint: 'Emails trial and license reminders, approval alerts and briefings. Needs an API key and a sender address verified in SendGrid.' },
]

// Same shapes App.tsx writes into .env: a key is letters, digits and ". _ -"; a sender is one plain address.
const SENDGRID_KEY_PATTERN = /^[A-Za-z0-9._-]+$/
const SENDER_PATTERN = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$/

const VOICE_OPTIONS: Array<{ id: VoiceProvider; label: string; hint: string }> = [
  { id: 'elevenlabs', label: 'ElevenLabs', hint: 'Best quality speech. Requires an API key.' },
  { id: 'openai', label: 'OpenAI', hint: 'Speech-to-text and spoken responses, using your OpenAI key.' },
  { id: 'voicebox', label: 'Voicebox (local)', hint: 'Free, self-hosted — needs a URL to your own instance.' },
  { id: 'none', label: 'Skip for now', hint: 'No voice. You can turn it on later by editing .env.' },
]

const BACKUP_TYPES = [
  { id: 'docker' as const, label: 'Set it up in the application (recommended)', hint: 'After you sign in, the "Protect your business" step creates your recovery key and stores encrypted recovery points off this computer.' },
  { id: 'local' as const, label: 'Local folder for backups and recovery points', get hint() { return `A folder on this machine or a mapped drive, mounted into ${brandName()} as its backup folder.` } },
  { id: 'external' as const, label: 'External folder for recovery points', hint: 'A second disk, a USB drive or a mounted network share.' },
  { id: 's3' as const, label: 'S3-compatible bucket (older backup archive target)', hint: 'Writes the bucket and its keys to the .env file. Recovery points to S3-compatible storage, including Cloudflare R2, are set up in the application after you sign in, with their keys stored encrypted there: prefer that.' },
]

function KeyField({
  label,
  keyName,
  value,
  placeholder,
  hint,
  link,
  kept,
  problem,
  onChange,
}: {
  label: string
  keyName: string
  value: string
  placeholder: string
  hint: string
  link: string
  // The key is already stored in the kept .env: leave the field empty to keep it, type - to remove it.
  kept?: SecretState
  problem?: string
  onChange: (v: string) => void
}) {
  const [visible, setVisible] = useState(false)
  const [expanded, setExpanded] = useState(false)
  return (
    <div className="space-y-1.5">
      <div className="flex items-center justify-between">
        <label className="font-mono text-xs tracking-wide" style={{ color: 'rgba(255,255,255,0.55)' }}>
          {label}
        </label>
        <button
          onClick={() => setExpanded(e => !e)}
          className="font-mono text-[10px]"
          style={{ color: 'rgba(0,212,255,0.5)' }}
        >
          {expanded ? 'Hide hint ▲' : 'How to get this ▼'}
        </button>
      </div>
      {expanded && (
        <div className="rounded-sm p-3 flex items-center justify-between gap-3" style={{ background: 'rgba(0,212,255,0.05)', border: '1px solid rgba(0,212,255,0.1)' }}>
          <p className="text-xs" style={{ color: 'rgba(255,255,255,0.5)' }}>{hint}</p>
          <a href={link} target="_blank" rel="noreferrer" className="font-mono text-xs shrink-0" style={{ color: 'rgba(0,212,255,0.7)' }}>
            Open ↗
          </a>
        </div>
      )}
      <div className="relative">
        <input
          id={keyName}
          type={visible ? 'text' : 'password'}
          value={value}
          onChange={e => onChange(e.target.value)}
          placeholder={kept?.set ? secretHint(kept) : placeholder}
          autoComplete="off"
          className="w-full px-3 py-2 pr-16 rounded-lg font-mono text-sm outline-hidden"
          style={{ background: 'rgba(255,255,255,0.04)', border: '1px solid rgba(0,212,255,0.12)', color: 'rgba(255,255,255,0.85)' }}
        />
        {value && (
          <button
            onClick={() => setVisible(v => !v)}
            className="absolute right-2.5 top-1/2 -translate-y-1/2 font-mono text-xs"
            style={{ color: 'rgba(255,255,255,0.3)' }}
          >
            {visible ? 'hide' : 'show'}
          </button>
        )}
      </div>
      {kept?.set && (
        <p className="text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>
          A key is already stored. Leave this empty to keep it, paste a new one to replace it, or type - to remove it.
        </p>
      )}
      {problem && <p className="text-xs" style={{ color: '#ff6b6b' }}>{problem}</p>}
    </div>
  )
}

function SectionTitle({ children }: { children: React.ReactNode }) {
  return (
    <p className="font-mono text-xs tracking-widest uppercase mb-3" style={{ color: 'rgba(0,212,255,0.5)' }}>
      {children}
    </p>
  )
}

function RadioGroup<T extends string>({
  options,
  value,
  onChange,
}: {
  options: Array<{ id: T; label: string; hint: string }>
  value: T
  onChange: (v: T) => void
}) {
  return (
    <div className="space-y-2">
      {options.map(o => (
        <button
          key={o.id}
          onClick={() => onChange(o.id)}
          className="w-full text-left rounded-lg px-4 py-3 transition-all"
          style={{
            background: value === o.id ? 'rgba(0,212,255,0.08)' : 'rgba(255,255,255,0.02)',
            border: value === o.id ? '1px solid rgba(0,212,255,0.4)' : '1px solid rgba(255,255,255,0.06)',
          }}
        >
          <div className="flex items-center gap-3">
            <div
              className="w-3.5 h-3.5 rounded-full shrink-0 flex items-center justify-center"
              style={{ border: value === o.id ? '1px solid rgba(0,212,255,0.8)' : '1px solid rgba(255,255,255,0.2)' }}
            >
              {value === o.id && (
                <div className="w-2 h-2 rounded-full" style={{ background: '#00d4ff' }} />
              )}
            </div>
            <div>
              <p className="font-mono text-sm" style={{ color: value === o.id ? 'rgba(0,212,255,0.9)' : 'rgba(255,255,255,0.7)' }}>
                {o.label}
              </p>
              <p className="text-xs mt-0.5" style={{ color: 'rgba(255,255,255,0.3)' }}>
                {o.hint}
              </p>
            </div>
          </div>
        </button>
      ))}
    </div>
  )
}

function TextInput({ label, value, onChange, placeholder, type = 'text', problem, kept }: { label: string; value: string; onChange: (v: string) => void; placeholder?: string; type?: string; problem?: string; kept?: SecretState }) {
  return (
    <div className="space-y-1.5">
      <label className="font-mono text-xs tracking-wide" style={{ color: 'rgba(255,255,255,0.55)' }}>{label}</label>
      <input
        type={type}
        value={value}
        onChange={e => onChange(e.target.value)}
        placeholder={kept?.set ? `${secretHint(kept)} (leave empty to keep, - removes it)` : placeholder}
        className="w-full px-3 py-2 rounded-lg font-mono text-sm outline-hidden"
        style={{ background: 'rgba(255,255,255,0.04)', border: `1px solid ${problem ? 'rgba(255,107,107,0.5)' : 'rgba(0,212,255,0.12)'}`, color: 'rgba(255,255,255,0.85)' }}
      />
      {problem && <p className="text-xs" style={{ color: '#ff6b6b' }}>{problem}</p>}
    </div>
  )
}

export default function ApiKeysStep({ ownerName, ownerEmail, domain, frontendPort, keepMode, kept, aiProvider, ollamaUrl, ollamaModel, apiKeys, emailProvider, emailFromAddress, voiceProvider, voiceboxUrl, backup, onOwnerName, onOwnerEmail, onDomain, onFrontendPort, onAiProvider, onOllamaUrl, onOllamaModel, onUpdate, onEmailProvider, onEmailFromAddress, onVoiceProvider, onVoiceboxUrl, onBackup, onNext, onBack }: Props) {
  const brand = useBrand()
  // Any provider works, including mock; what blocks the step is a value the .env file cannot hold.
  const problems = answerProblems({
    ownerName, ownerEmail, domain, frontendPort, aiProvider, ollamaUrl, ollamaModel, apiKeys, emailProvider,
    emailFromAddress, voiceProvider, voiceboxUrl, backup,
  })
  const canProceed = Object.keys(problems).length === 0
  const sendgridKeyOk = apiKeys.sendgrid.trim()
    ? SENDGRID_KEY_PATTERN.test(apiKeys.sendgrid.trim())
    : Boolean(kept.SENDGRID_API_KEY?.set) && apiKeys.sendgrid.trim() !== '-'
  const openaiKnown = keyKnown(apiKeys.openai, kept.OPENAI_API_KEY)

  return (
    <Card
      title="Step 3 — Identity, AI Provider & Backup"
      subtitle="Configure your name, which AI powers the agents, and where backups are stored."
    >
      <div className="space-y-8">

        {keepMode && (
          <div className="rounded-lg p-3 text-xs" style={{ background: 'rgba(0,212,255,0.05)', border: '1px solid rgba(0,212,255,0.15)', color: 'rgba(255,255,255,0.6)' }}>
            Your current settings are filled in. Only what you change is written to your .env file. A key that is
            already stored shows as [set]: leave it empty to keep it.
          </div>
        )}

        {/* Owner name */}
        <div>
          <SectionTitle>Your name</SectionTitle>
          <TextInput
            label="Owner name (shown in greetings)"
            value={ownerName}
            onChange={onOwnerName}
            placeholder="e.g. David"
            problem={problems.ownerName}
          />
          <p className="mt-1.5 text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>
            How {brand.name} addresses you — "Good morning, David." Leave blank to use the default.
          </p>
        </div>

        {/* Domain / access */}
        <div>
          <SectionTitle>Domain</SectionTitle>
          <TextInput
            label="Public domain (leave blank for localhost-only access)"
            value={domain}
            onChange={onDomain}
            placeholder="ai.yourcompany.com"
            problem={problems.domain}
          />
          <p className="mt-1.5 text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>
            Leave blank for local/private access only. Set a real domain to enable automatic
            HTTPS via Caddy and correct OAuth connector callbacks (Gmail, Slack, and others) —
            these are built from this value and break silently if it's wrong.
          </p>
          <div className="mt-3">
            <TextInput
              label="Web application port (default 3000)"
              value={frontendPort}
              onChange={onFrontendPort}
              placeholder="3000"
              problem={problems.frontendPort}
            />
            <p className="mt-1.5 text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>
              The port on this computer where you open {brand.name}, for example http://localhost:3000. Change it only
              if another program already uses 3000.
            </p>
          </div>
          {domain.trim() !== '' && (
            <div className="mt-3">
              <TextInput
                label="Email for the HTTPS certificate"
                value={ownerEmail}
                onChange={onOwnerEmail}
                placeholder="you@yourcompany.com"
                problem={problems.ownerEmail}
              />
              <p className="mt-1.5 text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>
                Let's Encrypt sends certificate expiry notices here and rejects placeholder
                addresses such as example.com, so use a real one.
              </p>
            </div>
          )}
        </div>

        {/* AI provider */}
        <div>
          <SectionTitle>AI provider</SectionTitle>
          <RadioGroup options={PROVIDERS} value={aiProvider} onChange={onAiProvider} />
        </div>

        {/* Provider-specific key fields */}
        {aiProvider === 'anthropic' && (
          <div className="space-y-4">
            <SectionTitle>Anthropic API key</SectionTitle>
            <KeyField
              label="Anthropic API Key"
              keyName="anthropic"
                kept={kept.ANTHROPIC_API_KEY}
                problem={problems.anthropic}
              value={apiKeys.anthropic}
              placeholder="sk-ant-..."
              hint="Create a key at console.anthropic.com. New accounts get free credits."
              link="https://console.anthropic.com/settings/keys"
              onChange={v => onUpdate({ anthropic: v })}
            />
            {apiKeys.anthropic && !apiKeys.anthropic.startsWith('sk-ant-') && (
              <p className="font-mono text-xs" style={{ color: '#ff6b6b' }}>Anthropic keys start with sk-ant-</p>
            )}
          </div>
        )}

        {aiProvider === 'google' && (
          <div className="space-y-4">
            <SectionTitle>Google AI Studio key</SectionTitle>
            <KeyField
              label="Google API Key"
              keyName="google"
                kept={kept.GOOGLE_API_KEY}
                problem={problems.google}
              value={apiKeys.google}
              placeholder="AIza..."
              hint="Create a key at aistudio.google.com. Free tier available."
              link="https://aistudio.google.com/apikey"
              onChange={v => onUpdate({ google: v })}
            />
          </div>
        )}

        {aiProvider === 'openai' && (
          <div className="space-y-4">
            <SectionTitle>OpenAI key</SectionTitle>
            <KeyField
              label="OpenAI API Key"
              keyName="openai-primary"
                kept={kept.OPENAI_API_KEY}
                problem={problems.openai}
              value={apiKeys.openai}
              placeholder="sk-..."
              hint="Create a key at platform.openai.com. This same key is also used for embeddings."
              link="https://platform.openai.com/api-keys"
              onChange={v => onUpdate({ openai: v })}
            />
          </div>
        )}

        {aiProvider === 'deepseek' && (
          <div className="space-y-4">
            <SectionTitle>DeepSeek key</SectionTitle>
            <KeyField
              label="DeepSeek API Key"
              keyName="deepseek"
                kept={kept.DEEPSEEK_API_KEY}
                problem={problems.deepseek}
              value={apiKeys.deepseek}
              placeholder="sk-..."
              hint="Create a key at platform.deepseek.com."
              link="https://platform.deepseek.com/api_keys"
              onChange={v => onUpdate({ deepseek: v })}
            />
          </div>
        )}

        {aiProvider === 'xai' && (
          <div className="space-y-4">
            <SectionTitle>xAI key</SectionTitle>
            <KeyField
              label="xAI API Key"
              keyName="xai"
                kept={kept.XAI_API_KEY}
                problem={problems.xai}
              value={apiKeys.xai}
              placeholder="xai-..."
              hint="Create a key at console.x.ai."
              link="https://console.x.ai"
              onChange={v => onUpdate({ xai: v })}
            />
          </div>
        )}

        {aiProvider === 'mistral' && (
          <div className="space-y-4">
            <SectionTitle>Mistral key</SectionTitle>
            <KeyField
              label="Mistral API Key"
              keyName="mistral"
                kept={kept.MISTRAL_API_KEY}
                problem={problems.mistral}
              value={apiKeys.mistral}
              placeholder=""
              hint="Create a key at console.mistral.ai."
              link="https://console.mistral.ai/api-keys"
              onChange={v => onUpdate({ mistral: v })}
            />
          </div>
        )}

        {aiProvider === 'ollama' && (
          <div className="space-y-4">
            <SectionTitle>Ollama settings</SectionTitle>
            <TextInput
              label="Ollama base URL"
              value={ollamaUrl}
              onChange={onOllamaUrl}
              placeholder="http://host.docker.internal:11434"
              problem={problems.ollamaUrl}
            />
            <TextInput
              label="Default model"
              value={ollamaModel}
              onChange={onOllamaModel}
              placeholder="llama3.2"
              problem={problems.ollamaModel}
            />
            <p className="text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>
              Ollama must be running on this host before {brand.name} starts.
              Use <span className="font-mono">host.docker.internal</span> to reach the host from inside Docker.
            </p>
          </div>
        )}

        {aiProvider === 'mock' && (
          <div className="rounded-lg p-4" style={{ background: 'rgba(255,200,0,0.06)', border: '1px solid rgba(255,200,0,0.2)' }}>
            <p className="text-sm" style={{ color: 'rgba(255,200,0,0.8)' }}>
              Mock mode — no real AI. Agents return placeholder responses. Use only for UI testing.
            </p>
          </div>
        )}

        {/* Optional extra keys */}
        <div>
          <SectionTitle>Optional integrations</SectionTitle>
          <div className="space-y-4">
            {aiProvider !== 'openai' && (
              <KeyField
                label="OpenAI API Key (optional — used for embeddings)"
                keyName="openai"
                kept={kept.OPENAI_API_KEY}
                problem={problems.openai}
                value={apiKeys.openai}
                placeholder="sk-..."
                hint="Used for text embeddings and memory search. Not required if using Anthropic or Google."
                link="https://platform.openai.com/api-keys"
                onChange={v => onUpdate({ openai: v })}
              />
            )}
            <KeyField
              label="Telegram Bot Token (optional — phone notifications)"
              keyName="telegram"
                kept={kept.TELEGRAM_BOT_TOKEN}
                problem={problems.telegram}
              value={apiKeys.telegram}
              placeholder="123456:ABC-..."
              hint="Get approval notifications on your phone via Telegram. Create a bot at @BotFather."
              link="https://core.telegram.org/bots#how-do-i-create-a-bot"
              onChange={v => onUpdate({ telegram: v })}
            />
            <KeyField
              label="Perplexity API Key (optional — live web search in briefings)"
              keyName="perplexity"
                kept={kept.PERPLEXITY_API_KEY}
                problem={problems.perplexity}
              value={apiKeys.perplexity}
              placeholder="pplx-..."
              hint="Adds real-time news and web search to your morning executive briefing."
              link="https://www.perplexity.ai/settings/api"
              onChange={v => onUpdate({ perplexity: v })}
            />
          </div>
        </div>

        {/* Email delivery (trial and license reminders, approval alerts, briefings) */}
        <div>
          <SectionTitle>Email delivery (reminders and alerts)</SectionTitle>
          <RadioGroup options={EMAIL_OPTIONS} value={emailProvider} onChange={onEmailProvider} />

          {emailProvider === 'sendgrid' && (
            <div className="mt-4 space-y-4">
              <KeyField
                label="SendGrid API Key"
                keyName="sendgrid"
                kept={kept.SENDGRID_API_KEY}
                value={apiKeys.sendgrid}
                placeholder="SG...."
                hint="Create a key with Mail Send permission at app.sendgrid.com."
                link="https://app.sendgrid.com/settings/api_keys"
                onChange={v => onUpdate({ sendgrid: v })}
              />
              <TextInput
                label="Sender address (verified in SendGrid)"
                value={emailFromAddress}
                onChange={onEmailFromAddress}
                placeholder="you@yourcompany.com"
              />
              {problems.emailFromAddress && <p className="text-xs" style={{ color: '#ff6b6b' }}>{problems.emailFromAddress}</p>}
              {(!sendgridKeyOk || !SENDER_PATTERN.test(emailFromAddress.trim())) && (
                <p className="text-xs" style={{ color: 'rgba(255,200,0,0.7)' }}>
                  Both a valid API key and a sender address are needed. Until then email stays off and
                  reminders appear in the app and via Telegram only.
                </p>
              )}
            </div>
          )}
        </div>

        {/* Voice (speech-to-text + spoken responses) */}
        <div>
          <SectionTitle>Voice (speech-to-text + spoken responses)</SectionTitle>
          <RadioGroup options={VOICE_OPTIONS} value={voiceProvider} onChange={onVoiceProvider} />

          {voiceProvider === 'elevenlabs' && (
            <div className="mt-4 space-y-4">
              <KeyField
                label="ElevenLabs API Key"
                keyName="elevenlabs"
                kept={kept.ELEVENLABS_API_KEY}
                problem={problems.elevenlabs}
                value={apiKeys.elevenlabs}
                placeholder=""
                hint="Create a key at elevenlabs.io."
                link="https://elevenlabs.io/app/settings/api-keys"
                onChange={v => onUpdate({ elevenlabs: v })}
              />
              <TextInput
                label="ElevenLabs voice ID (leave blank to use their default voice)"
                value={apiKeys.elevenlabsVoiceId}
                onChange={v => onUpdate({ elevenlabsVoiceId: v })}
                problem={problems.elevenlabsVoiceId}
              />
              {!openaiKnown && (
                <p className="text-xs" style={{ color: 'rgba(255,200,0,0.7)' }}>
                  Spoken responses will work, but speech-to-text (the mic) needs an OpenAI key too — add one above.
                </p>
              )}
            </div>
          )}

          {voiceProvider === 'openai' && !openaiKnown && (
            <p className="mt-3 text-xs" style={{ color: 'rgba(255,200,0,0.7)' }}>
              This needs an OpenAI API key — add one under Optional integrations above.
            </p>
          )}

          {voiceProvider === 'voicebox' && (
            <div className="mt-4">
              <TextInput
                label="Voicebox URL"
                value={voiceboxUrl}
                onChange={onVoiceboxUrl}
                placeholder="http://voicebox:17493"
                problem={problems.voiceboxUrl}
              />
              <p className="mt-1.5 text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>
                No official container image exists — point this at an instance you run yourself
                (your own Voicebox desktop app, or your own separate deployment).
              </p>
            </div>
          )}
        </div>

        {/* Backup destination */}
        <div>
          <SectionTitle>Backup and recovery</SectionTitle>
          <RadioGroup options={BACKUP_TYPES} value={backup.type} onChange={t => onBackup({ type: t })} />

          {backup.type === 'local' && (
            <div className="mt-4">
              <TextInput
                label="Backup folder"
                value={backup.localPath}
                onChange={v => onBackup({ localPath: v })}
                placeholder="D:\Backups\ErezAgent"
                problem={problems.localPath}
              />
              <p className="mt-1.5 text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>
                Use the full path of a folder, for example D:\Backups\ErezAgent or /var/backups/erezagent. The
                installer checks that it can be created and written to. It is written to BACKUP_HOST_PATH in the .env
                file and mounted into {brand.name}.
              </p>
            </div>
          )}

          {backup.type === 'external' && (
            <div className="mt-4">
              <TextInput
                label="External folder"
                value={backup.externalPath}
                onChange={v => onBackup({ externalPath: v })}
                placeholder="E:\ErezAgentRecovery"
                problem={problems.externalPath}
              />
              <p className="mt-1.5 text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>
                Use a folder on another disk, a USB drive or a mounted share. The installer does not test it; the
                application does on first start. A network share must be mounted on this computer first.
              </p>
            </div>
          )}

          {backup.type === 's3' && (
            <div className="mt-4 space-y-3">
              <p className="text-xs" style={{ color: 'rgba(255,200,0,0.7)' }}>
                These four values are written to the .env file as the older backup archive target (BACKUP_S3_*). They
                are not the recovery destination: after you sign in, the Protect your business step sets up recovery
                points to S3-compatible storage (including Cloudflare R2) and stores those keys encrypted. Use this
                only if you need the older target.
              </p>
              <TextInput label="S3 bucket name" value={backup.s3Bucket} onChange={v => onBackup({ s3Bucket: v })} placeholder="my-erezagent-backups" problem={problems.s3Bucket} />
              <TextInput label="Region" value={backup.s3Region} onChange={v => onBackup({ s3Region: v })} placeholder="us-east-1" problem={problems.s3Region} />
              <TextInput label="Access key ID" value={backup.s3AccessKey} onChange={v => onBackup({ s3AccessKey: v })} type="password" placeholder="AKIA..." problem={problems.s3AccessKey} kept={kept.BACKUP_S3_ACCESS_KEY} />
              <TextInput label="Secret access key" value={backup.s3SecretKey} onChange={v => onBackup({ s3SecretKey: v })} type="password" placeholder="••••••••" problem={problems.s3SecretKey} kept={kept.BACKUP_S3_SECRET_KEY} />
            </div>
          )}
        </div>

      </div>

      <BottomBar>
        <BackButton onClick={onBack} />
        <NextButton disabled={!canProceed} onClick={onNext} />
      </BottomBar>
    </Card>
  )
}
