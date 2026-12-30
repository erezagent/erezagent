import { useState, useRef, useEffect } from 'react'
import { Card, BottomBar, BackButton, Spinner } from './DockerStep'
import { NO_OVERRIDES } from '../preflight'
import type { HostOverrides } from '../preflight'
import type { EnvMode, ExistingEnv } from '../types'
import type { Answers } from '../envAnswers'
import { useBrand } from '../brand'
import { acceptanceFields, NO_ACCEPTANCE, type EulaAcceptance } from '../legal'

interface Props {
  // The new .env text; with a kept .env only the version line is used (the file itself is never replaced).
  envContent: string
  installDir: string
  // What happens to an .env that already exists: kept (the answers are applied to it) or replaced by a new one.
  envMode: EnvMode
  // "Review settings and restart": only the reviewed settings are written and the services restarted.
  reviewOnly?: boolean
  existing: ExistingEnv | null
  // The answers that differ from the existing file (written only with envMode 'keep').
  answers: Answers
  // Typed to confirm starting over while the database volume of the Docker project exists.
  confirmProjectName: string
  onConfirmProjectName: (name: string) => void
  backupHostPath: string
  recoveryExternalPath?: string
  // The owner's choices on the first step to continue past a computer check (support cases).
  overrides?: HostOverrides
  // The License Agreement box of the first step; the launch refuses to change anything without it.
  eula?: EulaAcceptance
  onDone: () => void
  onBack: () => void
}

// The launch stops when cosign (the image signature checker) is missing; the owner may then continue explicitly.
export const COSIGN_MISSING_TEXT = 'cosign is not installed'


// An .env that already exists is decided on the first step (keep it and review it, or start over). Here the
// choice is shown again before anything is written. 'checking' is only for a new installation: if a file
// has appeared in the folder since the first step, the launch stops and the person goes back to choose.
type LaunchState = 'checking' | 'existing-found' | 'idle' | 'running' | 'done' | 'error'

// The free-disk check that runs before anything is downloaded. Not enough room
// is a warning here and an error in the launch itself, unless the operator chose
// to continue anyway.
interface DiskPreflight {
  ok: boolean
  lines: string[]
}

function imageVersion(envContent: string): string {
  const match = /^EREZAGENT_VERSION=(.+)$/m.exec(envContent)
  return match ? match[1].trim().replace(/^["']|["']$/g, '') : 'latest'
}

export default function LaunchStep({ envContent, installDir, envMode, reviewOnly = false, existing, answers, confirmProjectName, onConfirmProjectName, backupHostPath, recoveryExternalPath, overrides = NO_OVERRIDES, eula = NO_ACCEPTANCE, onDone, onBack }: Props) {
  const brand = useBrand()
  const keeping = envMode === 'keep'
  const [state, setState] = useState<LaunchState>(envMode === 'new' ? 'checking' : 'idle')
  const [lines, setLines] = useState<string[]>([])
  const [disk, setDisk] = useState<DiskPreflight | null>(null)
  const [skipDiskCheck, setSkipDiskCheck] = useState(false)
  const [allowUnverified, setAllowUnverified] = useState(false)
  const termRef = useRef<HTMLDivElement>(null)

  function scrollBottom() {
    if (termRef.current) {
      termRef.current.scrollTop = termRef.current.scrollHeight
    }
  }

  useEffect(() => {
    let cancelled = false
    async function check() {
      if (envMode !== 'new') return
      try {
        const resp = await fetch(`/api/wizard/check-existing-env?install_dir=${encodeURIComponent(installDir)}`)
        const data: { exists: boolean } = await resp.json()
        if (cancelled) return
        setState(data.exists ? 'existing-found' : 'idle')
      } catch {
        if (!cancelled) setState('idle')
      }
    }
    async function checkDisk() {
      try {
        const resp = await fetch(`/api/wizard/disk-preflight?version=${encodeURIComponent(imageVersion(envContent))}`)
        if (!resp.ok) return
        const data: DiskPreflight = await resp.json()
        if (!cancelled) setDisk(data)
      } catch {
        // The launch repeats the check; the preview is only a convenience.
      }
    }
    void check()
    void checkDisk()
    return () => {
      cancelled = true
    }
  }, [installDir, envContent, envMode])

  async function launch(force: boolean = skipDiskCheck, unverified: boolean = allowUnverified) {
    setSkipDiskCheck(force)
    setAllowUnverified(unverified)
    setState('running')
    setLines([])
    let failed = false

    try {
      const resp = await fetch(reviewOnly ? '/api/wizard/reconfigure' : '/api/wizard/launch', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(reviewOnly ? {
          install_dir: installDir,
          answers: answers.values,
          secret_answers: answers.secrets,
        } : {
          env_content: envContent,
          install_dir: installDir,
          backup_host_path: keeping ? null : backupHostPath || null,
          recovery_external_path: keeping ? answers.values.RECOVERY_EXTERNAL_PATH || null : recoveryExternalPath || null,
          keep_existing_env: keeping,
          answers: keeping ? answers.values : {},
          secret_answers: keeping ? answers.secrets : {},
          confirm_project_name: envMode === 'start_over' ? confirmProjectName.trim() : '',
          force,
          allow_low_hardware: overrides.allowLowHardware,
          allow_port_conflicts: overrides.allowPortConflicts,
          allow_unsupported_os: overrides.allowUnsupportedOs,
          allow_unverified_images: unverified,
          ...acceptanceFields(eula),
        }),
      })

      if (!resp.body) {
        setLines(l => [...l, 'ERROR: No response body'])
        setState('error')
        return
      }

      const reader = resp.body.getReader()
      const decoder = new TextDecoder()
      let buffer = ''

      while (true) {
        const { done, value } = await reader.read()
        if (done) break
        buffer += decoder.decode(value, { stream: true })

        const parts = buffer.split('\n\n')
        buffer = parts.pop() ?? ''

        for (const part of parts) {
          const line = part.replace(/^data: /, '').trim()
          if (!line) continue
          if (line === 'DONE') {
            setState('done')
            return
          }
          if (line.startsWith('ERROR:')) failed = true
          setLines(l => [...l, line])
          setTimeout(scrollBottom, 50)
        }
      }

      // A stream that ended after an ERROR line stopped early: it never sent DONE.
      setState(failed ? 'error' : 'done')
    } catch (e) {
      setLines(l => [...l, `ERROR: ${String(e)}`])
      setState('error')
    }
  }

  useEffect(() => {
    scrollBottom()
  }, [lines])

  const needsProjectName =
    envMode === 'start_over' && Boolean(existing?.database_volume_exists) && confirmProjectName.trim() !== (existing?.project_name ?? '')
  const diskShortfall = lines.some(l => l.startsWith('ERROR: Not enough free disk space'))
  const cosignMissing = lines.some(l => l.startsWith('ERROR:') && l.includes(COSIGN_MISSING_TEXT))
  const diskWarning = disk !== null && !disk.ok && (
    <div
      className="rounded-lg p-4 flex items-start gap-3"
      style={{ background: 'rgba(255,184,0,0.08)', border: '1px solid rgba(255,184,0,0.3)' }}
    >
      <span className="text-xl">⚠️</span>
      <div className="space-y-1">
        {disk.lines.map((line, i) => (
          <p key={i} className="text-xs" style={{ color: i === 0 ? '#ffb800' : 'rgba(255,255,255,0.5)' }}>
            {line.trim()}
          </p>
        ))}
        <label className="flex items-center gap-2 text-xs pt-1" style={{ color: 'rgba(255,255,255,0.6)' }}>
          <input type="checkbox" checked={skipDiskCheck} onChange={e => setSkipDiskCheck(e.target.checked)} />
          Continue anyway, without the disk check
        </label>
      </div>
    </div>
  )

  return (
    <Card
      title="Step 6 — Docker Pull & Launch"
      subtitle={`${brand.name} will pull Docker images and start all services. This may take a few minutes on first run.`}
    >
      <div className="space-y-4">
        {state === 'checking' && (
          <div className="flex flex-col items-center gap-3 py-10">
            <Spinner />
            <p className="text-sm" style={{ color: 'rgba(255,255,255,0.4)' }}>Checking install directory...</p>
          </div>
        )}

        {state === 'existing-found' && (
          <div className="flex flex-col gap-4 py-4">
            {diskWarning}
            <div
              className="rounded-lg p-4 flex items-start gap-3"
              style={{ background: 'rgba(255,184,0,0.08)', border: '1px solid rgba(255,184,0,0.3)' }}
            >
              <span className="text-xl">⚠️</span>
              <div>
                <p className="text-sm font-semibold" style={{ color: '#ffb800' }}>
                  A .env file appeared in this folder
                </p>
                <p className="text-xs mt-1" style={{ color: 'rgba(255,255,255,0.5)' }}>
                  <span className="font-mono">{installDir}/.env</span> was not there when you started. Go back to the
                  first step: the installer will then offer to keep it and fill the questions with its values, or to
                  start over with a new file.
                </p>
              </div>
            </div>
          </div>
        )}

        {state === 'idle' && (
          <div className="flex flex-col items-center gap-4 py-8">
            {!reviewOnly && diskWarning}
            <div className="text-4xl">🚀</div>
            <p className="text-sm text-center" style={{ color: 'rgba(255,255,255,0.45)' }}>
              {reviewOnly ? 'Ready to apply your settings to' : `Ready to install ${brand.name} to`} <span className="font-mono" style={{ color: 'rgba(0,212,255,0.7)' }}>{installDir}</span>
            </p>
            {reviewOnly && (
              <p className="text-xs text-center max-w-md" style={{ color: 'rgba(255,255,255,0.5)' }}>
                A copy of your .env is saved, only the settings you changed are written, and the services are
                restarted with them. Nothing is downloaded or installed again, and your passwords and keys are not
                changed.
              </p>
            )}
            {keeping && !reviewOnly && (
              <p className="text-xs text-center max-w-md" style={{ color: 'rgba(255,255,255,0.5)' }}>
                Your existing .env is kept. A copy is saved, your answers are applied to it, settings this version
                needs are added, and your passwords and keys are not changed.
              </p>
            )}
            {envMode === 'start_over' && (
              <div className="rounded-lg p-3 max-w-md space-y-2" style={{ background: 'rgba(255,184,0,0.08)', border: '1px solid rgba(255,184,0,0.3)' }}>
                <p className="text-xs" style={{ color: '#ffb800' }}>
                  A new .env replaces the existing one; the old one is saved as .env.backup-&lt;date&gt;. Credentials
                  stored with the old encryption key cannot be read with the new key.
                </p>
                {existing?.database_volume_exists && (
                  <div className="space-y-1">
                    <p className="text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                      The database of the Docker project <span className="font-mono">{existing.project_name}</span> exists
                      here. Your data is not deleted, and the new file carries the old database passwords and the old admin
                      password, because the database keeps them. Type the
                      project name to continue.
                    </p>
                    <input
                      value={confirmProjectName}
                      onChange={e => onConfirmProjectName(e.target.value)}
                      placeholder={existing.project_name}
                      aria-label="Project name"
                      className="w-full px-3 py-2 rounded-lg font-mono text-xs outline-hidden"
                      style={{ background: 'rgba(255,255,255,0.04)', border: '1px solid rgba(255,184,0,0.3)', color: 'rgba(255,255,255,0.85)' }}
                    />
                  </div>
                )}
              </div>
            )}
            <button
              onClick={() => launch()}
              disabled={needsProjectName}
              className="px-8 py-3 rounded-xl font-mono text-sm font-semibold transition-all"
              style={
                needsProjectName
                  ? { background: 'rgba(255,255,255,0.03)', color: 'rgba(255,255,255,0.2)', cursor: 'not-allowed' }
                  : { background: 'rgba(0,212,255,0.15)', border: '1px solid rgba(0,212,255,0.4)', color: '#00d4ff' }
              }
            >
              {reviewOnly ? 'Apply my settings and restart' : keeping ? 'Apply my answers and start' : envMode === 'start_over' ? 'Start over and install' : 'Start Installation'}
            </button>
          </div>
        )}

        {(state === 'running' || state === 'done' || state === 'error') && (
          <>
            <div
              ref={termRef}
              className="rounded-lg p-4 font-mono text-xs space-y-0.5 overflow-y-auto"
              style={{
                background: '#0d1117',
                border: '1px solid rgba(0,212,255,0.1)',
                height: '280px',
                color: 'rgba(200,240,200,0.85)',
                lineHeight: '1.5',
              }}
            >
              {lines.map((line, i) => (
                <div
                  key={i}
                  style={{
                    color: line.startsWith('ERROR:')
                      ? '#ff6b6b'
                      : line.includes('...')
                      ? 'rgba(0,212,255,0.7)'
                      : 'rgba(200,240,200,0.85)',
                  }}
                >
                  <span style={{ color: 'rgba(0,212,255,0.3)' }}>&gt; </span>
                  {line}
                </div>
              ))}
              {state === 'running' && (
                <div className="flex items-center gap-2 mt-1" style={{ color: 'rgba(0,212,255,0.5)' }}>
                  <Spinner size="sm" /> <span>Working...</span>
                </div>
              )}
            </div>

            {state === 'done' && (
              <div
                className="rounded-lg p-3 flex items-center gap-3"
                style={{ background: 'rgba(0,212,255,0.08)', border: '1px solid rgba(0,212,255,0.25)' }}
              >
                <span className="text-xl">✓</span>
                <div>
                  <p className="font-mono text-sm font-semibold" style={{ color: '#00d4ff' }}>
                    Installation complete!
                  </p>
                  <p className="text-xs mt-0.5" style={{ color: 'rgba(255,255,255,0.4)' }}>
                    Services are starting — proceed to verify they are healthy.
                  </p>
                </div>
              </div>
            )}

            {state === 'error' && (
              <div className="flex gap-3">
                <button
                  onClick={() => launch()}
                  className="px-4 py-2 rounded-lg font-mono text-sm"
                  style={{ border: '1px solid rgba(255,100,100,0.3)', color: '#ff6b6b' }}
                >
                  Retry
                </button>
                {diskShortfall && (
                  <button
                    onClick={() => launch(true)}
                    className="px-4 py-2 rounded-lg font-mono text-sm"
                    style={{ border: '1px solid rgba(255,184,0,0.3)', color: '#ffb800' }}
                  >
                    Continue anyway
                  </button>
                )}
                {cosignMissing && (
                  <button
                    onClick={() => launch(skipDiskCheck, true)}
                    className="px-4 py-2 rounded-lg font-mono text-sm"
                    style={{ border: '1px solid rgba(255,184,0,0.3)', color: '#ffb800' }}
                  >
                    Continue without the signature check
                  </button>
                )}
              </div>
            )}
          </>
        )}
      </div>

      <BottomBar>
        <BackButton onClick={onBack} />
        <button
          onClick={onDone}
          disabled={state !== 'done'}
          className="px-5 py-2 rounded-lg font-mono text-sm font-semibold transition-all"
          style={
            state === 'done'
              ? { background: 'rgba(0,212,255,0.15)', border: '1px solid rgba(0,212,255,0.4)', color: '#00d4ff' }
              : { background: 'rgba(255,255,255,0.03)', color: 'rgba(255,255,255,0.2)', cursor: 'not-allowed' }
          }
        >
          Check Health →
        </button>
      </BottomBar>
    </Card>
  )
}
