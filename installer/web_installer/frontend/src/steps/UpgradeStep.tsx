import { useCallback, useEffect, useRef, useState } from 'react'
import { Card, BottomBar, Spinner } from './DockerStep'
import { useBrand } from '../brand'

// What the installer found in the chosen folder (GET /api/wizard/upgrade/detect).
interface Detection {
  found: boolean
  install_dir: string
  target_version: string
  installed_version: string
  running_version: string
  env_version: string
  recorded_version: string
  scripts_present: boolean
  // 'interrupted': an earlier upgrade did not finish (install-state/upgrade-in-progress.json).
  state: 'none' | 'upgrade' | 'repair' | 'current' | 'newer' | 'unknown' | 'unreadable' | 'interrupted'
  message: string
  interrupted_from?: string
  interrupted_to?: string
}

// For an interrupted upgrade: finish it, or roll back to the version that ran before.
type InterruptedChoice = 'continue' | 'rollback' | ''

interface Props {
  installDir: string
  onInstallDirChange: (dir: string) => void
  // No installation here, or the operator chose a fresh install: go on with the wizard.
  onContinue: () => void
  // Rebuild an environment from a recovery point instead (a lost computer).
  onRecover?: () => void
}

type Phase = 'checking' | 'ready' | 'running' | 'done' | 'error'

const ACCENT_BUTTON = { background: 'rgba(0,212,255,0.15)', border: '1px solid rgba(0,212,255,0.4)', color: '#00d4ff' }

function Row({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex justify-between gap-4 text-xs py-1 border-b" style={{ borderColor: 'rgba(255,255,255,0.05)' }}>
      <span style={{ color: 'rgba(255,255,255,0.4)' }}>{label}</span>
      <span className="font-mono text-right break-all" style={{ color: 'rgba(255,255,255,0.8)' }}>{value || '—'}</span>
    </div>
  )
}

export default function UpgradeStep({ installDir, onInstallDirChange, onContinue, onRecover }: Props) {
  const brand = useBrand()
  const [phase, setPhase] = useState<Phase>('checking')
  const [detection, setDetection] = useState<Detection | null>(null)
  const [lines, setLines] = useState<string[]>([])
  const [skipBackup, setSkipBackup] = useState(false)
  const [force, setForce] = useState(false)
  const [folder, setFolder] = useState(installDir)
  const [problem, setProblem] = useState('')
  const [choice, setChoice] = useState<InterruptedChoice>('')
  const termRef = useRef<HTMLDivElement>(null)

  const check = useCallback(
    async (dir: string, autoContinue: boolean) => {
      setPhase('checking')
      setProblem('')
      try {
        const resp = await fetch(`/api/wizard/upgrade/detect?install_dir=${encodeURIComponent(dir)}`)
        if (!resp.ok) {
          const body: { detail?: string } = await resp.json().catch(() => ({}))
          setProblem(body.detail ?? 'The folder could not be checked.')
          setPhase('ready')
          setDetection(null)
          return
        }
        const data: Detection = await resp.json()
        if (!data.found && autoContinue) {
          onContinue()
          return
        }
        setDetection(data)
        setPhase('ready')
      } catch {
        // The check is a convenience: without it the wizard installs as before.
        if (autoContinue) onContinue()
        else setPhase('ready')
      }
    },
    [onContinue],
  )

  useEffect(() => {
    void check(installDir, true)
    // Only on first show: the operator drives later checks.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])

  useEffect(() => {
    if (termRef.current) termRef.current.scrollTop = termRef.current.scrollHeight
  }, [lines])

  async function upgrade(forceNow: boolean = force, interrupted: InterruptedChoice = choice) {
    if (!detection) return
    setChoice(interrupted)
    setPhase('running')
    setLines([])
    let failed = false
    try {
      const resp = await fetch('/api/wizard/upgrade/start', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          install_dir: detection.install_dir,
          force: forceNow,
          skip_backup: skipBackup,
          interrupted_upgrade: interrupted,
        }),
      })
      if (!resp.body) {
        setLines(l => [...l, 'ERROR: No response body'])
        setPhase('error')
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
          const line = part.replace(/^data: /, '').trimEnd()
          if (!line.trim()) continue
          if (line === 'DONE') {
            setPhase('done')
            return
          }
          if (line.startsWith('ERROR:')) failed = true
          setLines(l => [...l, line])
        }
      }
      // The stream ended without the DONE line: the connection was cut or the run failed, so
      // this is never reported as a success. The upgrade itself keeps running; start again to
      // attach to it and see its progress.
      if (!failed) {
        setLines(l => [
          ...l,
          'ERROR: The connection ended before the upgrade reported that it finished. If it is still running, press Retry to follow it.',
        ])
      }
      setPhase('error')
    } catch (e) {
      setLines(l => [...l, `ERROR: ${String(e)}`])
      setPhase('error')
    }
  }

  const needsUpgrade = detection !== null && ['upgrade', 'repair', 'unknown'].includes(detection.state)
  const actionLabel = detection?.state === 'repair' ? 'Repair and upgrade' : `Upgrade to v${detection?.target_version ?? ''}`
  const diskShortfall = lines.some(l => l.includes('free disk space') || l.includes('Not enough free disk'))

  return (
    <Card
      title={`${brand.name} is already installed here`}
      subtitle="Upgrade the installation in place. Your settings, data and credentials are kept, and a backup is taken first."
    >
      <div className="space-y-4">
        {phase === 'checking' && (
          <div className="flex flex-col items-center gap-3 py-10">
            <Spinner />
            <p className="text-sm" style={{ color: 'rgba(255,255,255,0.4)' }}>Looking for an existing installation...</p>
          </div>
        )}

        {phase === 'ready' && (
          <>
            <div>
              <label className="text-xs block mb-1" style={{ color: 'rgba(255,255,255,0.4)' }} htmlFor="upgrade-folder">
                Install folder
              </label>
              <div className="flex gap-2">
                <input
                  id="upgrade-folder"
                  value={folder}
                  onChange={e => setFolder(e.target.value)}
                  className="flex-1 px-3 py-2 rounded-lg font-mono text-xs"
                  style={{ background: '#0d1117', border: '1px solid rgba(0,212,255,0.15)', color: 'rgba(255,255,255,0.8)' }}
                />
                <button
                  onClick={() => {
                    onInstallDirChange(folder)
                    void check(folder, false)
                  }}
                  className="px-3 py-2 rounded-lg font-mono text-xs"
                  style={{ border: '1px solid rgba(0,212,255,0.3)', color: '#00d4ff' }}
                >
                  Check this folder
                </button>
              </div>
              {problem && <p className="text-xs mt-2" style={{ color: '#ff6b6b' }}>{problem}</p>}
            </div>

            {detection && detection.found && (
              <>
                <div className="rounded-lg p-4" style={{ background: 'rgba(255,255,255,0.03)', border: '1px solid rgba(0,212,255,0.12)' }}>
                  <Row label="Installed and running" value={detection.installed_version ? `v${detection.installed_version}` : ''} />
                  <Row label="This installer" value={`v${detection.target_version}`} />
                  <Row label="Version written in .env" value={detection.env_version} />
                  <Row label="Version recorded by the last upgrade" value={detection.recorded_version} />
                  <p className="text-xs pt-3" style={{ color: 'rgba(255,255,255,0.6)' }}>{detection.message}</p>
                </div>

                {detection.state === 'interrupted' ? (
                  <div className="space-y-3">
                    <p className="text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                      Choose what to do. Both run the release's own upgrade script; your data stays on this computer.
                    </p>
                    {detection.interrupted_to && (
                      <button
                        onClick={() => void upgrade(force, 'continue')}
                        className="w-full px-4 py-3 rounded-xl font-mono text-sm font-semibold"
                        style={ACCENT_BUTTON}
                      >
                        Finish the upgrade to v{detection.interrupted_to}
                      </button>
                    )}
                    {detection.interrupted_from && (
                      <button
                        onClick={() => void upgrade(force, 'rollback')}
                        className="w-full px-4 py-3 rounded-xl font-mono text-sm"
                        style={{ border: '1px solid rgba(255,184,0,0.3)', color: '#ffb800' }}
                      >
                        Roll back to v{detection.interrupted_from}
                        <div className="text-xs font-normal mt-1 opacity-70">
                          Undoes the database changes of the upgrade and starts v{detection.interrupted_from} again
                        </div>
                      </button>
                    )}
                  </div>
                ) : needsUpgrade ? (
                  <div className="space-y-3">
                    <div className="space-y-1">
                      <label className="flex items-center gap-2 text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                        <input type="checkbox" checked={skipBackup} onChange={e => setSkipBackup(e.target.checked)} />
                        Continue without the pre-upgrade backup (not recommended)
                      </label>
                      <label className="flex items-center gap-2 text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                        <input type="checkbox" checked={force} onChange={e => setForce(e.target.checked)} />
                        Continue even if the free-disk check says there is not enough room
                      </label>
                    </div>
                    <button
                      onClick={() => void upgrade()}
                      className="w-full px-4 py-3 rounded-xl font-mono text-sm font-semibold"
                      style={ACCENT_BUTTON}
                    >
                      {actionLabel}
                      <div className="text-xs font-normal mt-1 opacity-70">
                        Takes a backup, updates the images and the database, checks every service, and rolls back if anything fails
                      </div>
                    </button>
                  </div>
                ) : (
                  <p className="text-xs" style={{ color: 'rgba(255,255,255,0.5)' }}>Nothing to upgrade in this folder.</p>
                )}
              </>
            )}
          </>
        )}

        {(phase === 'running' || phase === 'done' || phase === 'error') && (
          <>
            <div
              ref={termRef}
              className="rounded-lg p-4 font-mono text-xs space-y-0.5 overflow-y-auto"
              style={{ background: '#0d1117', border: '1px solid rgba(0,212,255,0.1)', height: '320px', color: 'rgba(200,240,200,0.85)', lineHeight: '1.5' }}
            >
              {lines.map((line, i) => (
                <div
                  key={i}
                  style={{
                    color: line.startsWith('ERROR:') || line.includes('[ERR]') || line.includes('[FAIL]')
                      ? '#ff6b6b'
                      : line.includes('[!]') || line.includes('[WARN]')
                      ? '#ffb800'
                      : 'rgba(200,240,200,0.85)',
                  }}
                >
                  <span style={{ color: 'rgba(0,212,255,0.3)' }}>&gt; </span>
                  {line}
                </div>
              ))}
              {phase === 'running' && (
                <div className="flex items-center gap-2 mt-1" style={{ color: 'rgba(0,212,255,0.5)' }}>
                  <Spinner size="sm" /> <span>Upgrading — this can take several minutes. Do not close this window.</span>
                </div>
              )}
            </div>

            {phase === 'done' && (
              <div className="rounded-lg p-3" style={{ background: 'rgba(0,212,255,0.08)', border: '1px solid rgba(0,212,255,0.25)' }}>
                <p className="font-mono text-sm font-semibold" style={{ color: '#00d4ff' }}>Upgrade complete</p>
                <p className="text-xs mt-0.5" style={{ color: 'rgba(255,255,255,0.5)' }}>
                  Open {brand.name} and refresh the page (Ctrl+F5) to load the new version. You can close this installer.
                </p>
              </div>
            )}

            {phase === 'error' && (
              <div className="flex gap-3">
                <button onClick={() => void upgrade()} className="px-4 py-2 rounded-lg font-mono text-sm" style={{ border: '1px solid rgba(255,100,100,0.3)', color: '#ff6b6b' }}>
                  Retry
                </button>
                {diskShortfall && (
                  <button
                    onClick={() => {
                      setForce(true)
                      void upgrade(true)
                    }}
                    className="px-4 py-2 rounded-lg font-mono text-sm"
                    style={{ border: '1px solid rgba(255,184,0,0.3)', color: '#ffb800' }}
                  >
                    Continue anyway
                  </button>
                )}
              </div>
            )}
          </>
        )}
      </div>

      <BottomBar>
        {onRecover && phase !== 'running' && phase !== 'done' ? (
          <button
            onClick={onRecover}
            className="px-4 py-2 rounded-lg font-mono text-xs"
            style={{ border: '1px solid rgba(255,255,255,0.15)', color: 'rgba(255,255,255,0.6)' }}
          >
            Recover an existing environment
          </button>
        ) : (
          <span />
        )}
        {phase !== 'done' && (
        <button
          onClick={() => {
            onInstallDirChange(folder)
            onContinue()
          }}
          disabled={phase === 'running'}
          className="px-5 py-2 rounded-lg font-mono text-sm"
          style={{ border: '1px solid rgba(255,255,255,0.15)', color: phase === 'running' ? 'rgba(255,255,255,0.2)' : 'rgba(255,255,255,0.6)' }}
        >
          Install into a different folder instead →
        </button>
        )}
      </BottomBar>
    </Card>
  )
}
