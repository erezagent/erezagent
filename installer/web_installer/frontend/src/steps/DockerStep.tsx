import { useState, useEffect } from 'react'
import type { DockerStatus } from '../types'
import { dockerHelp, hostVerdict, INSTALL_FOLDER_NOTE, overrideLabel } from '../preflight'
import type { HostOverrides, HostReport } from '../preflight'
import { useBrand } from '../brand'

interface Props {
  status: DockerStatus | null
  onStatus: (s: DockerStatus) => void
  installDir: string
  onInstallDirChange: (d: string) => void
  // The owner's explicit choices to continue past a preflight stop (passed on to the launch).
  overrides: HostOverrides
  onOverrides: (o: HostOverrides) => void
  onNext: () => void
  // True while something else on this step must be done first (the License Agreement box).
  blocked?: boolean
  // Already have recovery points from a lost computer: rebuild it here instead of installing from scratch.
  onRecover?: () => void
}

export default function DockerStep({ status, onStatus, installDir, onInstallDirChange, overrides, onOverrides, onNext, blocked = false, onRecover }: Props) {
  const brand = useBrand()
  const [checking, setChecking] = useState(false)
  // What the installation checks about this computer (memory, CPU, ports, Windows version), in plain words.
  const [report, setReport] = useState<HostReport | null>(null)

  async function checkHost() {
    try {
      const resp = await fetch(`/api/wizard/preflight?install_dir=${encodeURIComponent(installDir)}`)
      if (!resp.ok) {
        setReport(null)
        return
      }
      setReport((await resp.json()) as HostReport)
    } catch {
      // The launch repeats every check; this preview is a convenience.
      setReport(null)
    }
  }

  async function check() {
    setChecking(true)
    try {
      const resp = await fetch('/api/wizard/docker-status')
      const data: DockerStatus = await resp.json()
      onStatus(data)
      if (data.status === 'running') await checkHost()
    } finally {
      setChecking(false)
    }
  }

  useEffect(() => {
    void check()
  }, [])

  const help = status ? dockerHelp(status.os, status.status) : null
  const verdict = hostVerdict(report, overrides)

  function setOverride(kind: 'hardware' | 'ports' | 'windows' | 'upgrade', value: boolean) {
    if (kind === 'hardware') onOverrides({ ...overrides, allowLowHardware: value })
    if (kind === 'ports') onOverrides({ ...overrides, allowPortConflicts: value })
    if (kind === 'windows') onOverrides({ ...overrides, allowUnsupportedOs: value })
  }

  function overrideChecked(kind: 'hardware' | 'ports' | 'windows' | 'upgrade'): boolean {
    if (kind === 'hardware') return overrides.allowLowHardware
    if (kind === 'ports') return overrides.allowPortConflicts
    if (kind === 'windows') return overrides.allowUnsupportedOs
    return false
  }

  return (
    <Card title="Step 1 — Docker and this computer" subtitle={`${brand.name} runs as Docker containers. Docker must be installed and running, and this computer must meet the minimum.`}>
      <div className="space-y-4">
        {/* Status display */}
        {status && (
          <div
            className="p-4 rounded-lg flex items-center gap-4"
            style={{
              background:
                status.status === 'running'
                  ? 'rgba(0,212,255,0.06)'
                  : 'rgba(255,60,60,0.06)',
              border:
                status.status === 'running'
                  ? '1px solid rgba(0,212,255,0.2)'
                  : '1px solid rgba(255,60,60,0.2)',
            }}
          >
            <div
              className="w-10 h-10 rounded-full flex items-center justify-center text-xl shrink-0"
              style={{ background: status.status === 'running' ? 'rgba(0,212,255,0.15)' : 'rgba(255,60,60,0.15)' }}
            >
              {status.status === 'running' ? '✓' : status.status === 'not_installed' ? '✗' : '⚠'}
            </div>
            <div>
              <div className="font-mono text-sm font-semibold mb-0.5" style={{ color: status.status === 'running' ? '#00d4ff' : '#ff6b6b' }}>
                {status.status === 'running'
                  ? `Docker ${status.version} — Running`
                  : status.status === 'not_installed'
                  ? 'Docker is not installed'
                  : status.kind && status.kind !== 'not_running'
                  ? 'Docker cannot be used yet'
                  : 'Docker is installed but not running'}
              </div>
              <div className="text-xs" style={{ color: 'rgba(255,255,255,0.45)' }}>
                {status.status === 'running'
                  ? 'All good — you can proceed to the next step.'
                  : status.status === 'not_installed'
                  ? help?.lines[0]
                  : status.reason || help?.lines[0]}
              </div>
            </div>
          </div>
        )}

        {/* What to do next when Docker is missing or stopped */}
        {status && status.status !== 'running' && help && (
          <div className="space-y-2 text-xs" style={{ color: 'rgba(255,255,255,0.55)' }}>
            {help.lines.slice(1).map((line, i) => (
              <p key={i}>{line}</p>
            ))}
            {help.command && (
              <pre
                className="px-3 py-2 rounded-lg font-mono text-xs select-all"
                style={{ background: '#0d1117', border: '1px solid rgba(0,212,255,0.15)', color: 'rgba(200,240,200,0.9)' }}
              >
                {help.command}
              </pre>
            )}
          </div>
        )}

        {/* What this computer looks like to the installation: stops (with the explicit way to continue) and notes */}
        {status?.status === 'running' && report && (verdict.stops.length > 0 || verdict.notes.length > 0) && (
          <div className="space-y-2">
            {verdict.stops.map((stop, i) => {
              const label = overrideLabel(stop.kind)
              return (
                <div
                  key={`stop-${i}`}
                  className="rounded-lg p-3 text-xs space-y-2"
                  style={{ background: 'rgba(255,60,60,0.06)', border: '1px solid rgba(255,60,60,0.25)', color: 'rgba(255,255,255,0.75)' }}
                >
                  <p>{stop.text}</p>
                  {label && (
                    <label className="flex items-center gap-2" style={{ color: 'rgba(255,255,255,0.6)' }}>
                      <input type="checkbox" checked={overrideChecked(stop.kind)} onChange={e => setOverride(stop.kind, e.target.checked)} />
                      {label}
                    </label>
                  )}
                </div>
              )
            })}
            {verdict.notes.map((note, i) => (
              <div
                key={`note-${i}`}
                className="rounded-lg p-3 text-xs"
                style={{ background: 'rgba(255,184,0,0.06)', border: '1px solid rgba(255,184,0,0.25)', color: 'rgba(255,255,255,0.7)' }}
              >
                {note}
              </div>
            ))}
          </div>
        )}

        {checking && !status && (
          <div className="flex items-center gap-3 py-6 justify-center" style={{ color: 'rgba(0,212,255,0.5)' }}>
            <Spinner /> <span className="font-mono text-sm">Checking Docker...</span>
          </div>
        )}

        {/* Actions */}
        <div className="flex gap-3 flex-wrap">
          <button
            onClick={check}
            disabled={checking}
            className="flex items-center gap-2 px-4 py-2 rounded-lg font-mono text-sm transition-all"
            style={{ border: '1px solid rgba(0,212,255,0.25)', color: 'rgba(0,212,255,0.7)', background: checking ? 'rgba(0,212,255,0.05)' : 'transparent' }}
          >
            {checking ? <><Spinner size="sm" /> Checking...</> : 'Re-check'}
          </button>

          {status && status.status !== 'running' && help && help.links.map(link => (
            <a
              key={link.url}
              href={link.url}
              target="_blank"
              rel="noreferrer"
              className="flex items-center gap-2 px-4 py-2 rounded-lg font-mono text-sm transition-all"
              style={{ border: '1px solid rgba(255,180,0,0.3)', color: 'rgba(255,180,0,0.85)', background: 'rgba(255,180,0,0.05)' }}
            >
              {link.label} ↗
            </a>
          ))}
        </div>

        {/* Install directory */}
        <div className="space-y-1.5">
          <label className="font-mono text-xs tracking-wide" style={{ color: 'rgba(255,255,255,0.45)' }}>
            Installation Directory
          </label>
          <input
            type="text"
            value={installDir}
            onChange={e => onInstallDirChange(e.target.value)}
            className="w-full px-3 py-2 rounded-lg font-mono text-sm outline-hidden"
            style={{
              background: 'rgba(255,255,255,0.04)',
              border: '1px solid rgba(0,212,255,0.12)',
              color: 'rgba(255,255,255,0.85)',
            }}
          />
          <p className="text-xs" style={{ color: 'rgba(255,255,255,0.25)' }}>
            {INSTALL_FOLDER_NOTE} You can change this folder at any time before launch.
          </p>
        </div>

        {/* Note */}
        <div className="text-xs font-mono" style={{ color: 'rgba(255,255,255,0.25)' }}>
          Platform detected: {status?.os ?? '…'}
        </div>
      </div>

      <BottomBar>
        {onRecover ? (
          <button
            onClick={onRecover}
            className="px-4 py-2 rounded-lg font-mono text-xs"
            style={{ border: '1px solid rgba(255,255,255,0.15)', color: 'rgba(255,255,255,0.6)' }}
          >
            Recover an existing environment instead
          </button>
        ) : (
          <div />
        )}
        <NextButton disabled={blocked || status?.status !== 'running' || !verdict.canContinue} onClick={onNext} />
      </BottomBar>
    </Card>
  )
}

// ── Shared sub-components ─────────────────────────────────────────────────────

export function Card({ title, subtitle, children }: { title: string; subtitle?: string; children: React.ReactNode }) {
  return (
    <div
      className="rounded-xl p-6 space-y-5 mt-2"
      style={{ background: 'rgba(255,255,255,0.02)', border: '1px solid rgba(0,212,255,0.1)' }}
    >
      <div>
        <h2 className="font-mono text-base font-semibold tracking-wide mb-1" style={{ color: 'rgba(0,212,255,0.9)' }}>
          {title}
        </h2>
        {subtitle && (
          <p className="text-sm" style={{ color: 'rgba(255,255,255,0.45)' }}>
            {subtitle}
          </p>
        )}
      </div>
      {children}
    </div>
  )
}

export function BottomBar({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex items-center justify-between pt-4 mt-2 border-t" style={{ borderColor: 'rgba(255,255,255,0.06)' }}>
      {children}
    </div>
  )
}

export function NextButton({ disabled, onClick, label = 'Next →' }: { disabled?: boolean; onClick: () => void; label?: string }) {
  return (
    <button
      onClick={onClick}
      disabled={disabled}
      className="px-5 py-2 rounded-lg font-mono text-sm font-semibold transition-all"
      style={
        disabled
          ? { background: 'rgba(255,255,255,0.05)', color: 'rgba(255,255,255,0.2)', cursor: 'not-allowed' }
          : { background: 'rgba(0,212,255,0.15)', border: '1px solid rgba(0,212,255,0.4)', color: '#00d4ff', cursor: 'pointer' }
      }
    >
      {label}
    </button>
  )
}

export function BackButton({ onClick }: { onClick: () => void }) {
  return (
    <button
      onClick={onClick}
      className="px-4 py-2 rounded-lg font-mono text-sm transition-all"
      style={{ color: 'rgba(255,255,255,0.4)', background: 'transparent' }}
    >
      ← Back
    </button>
  )
}

export function Spinner({ size = 'md' }: { size?: 'sm' | 'md' }) {
  const s = size === 'sm' ? 'w-3 h-3' : 'w-4 h-4'
  return (
    <div
      className={`${s} rounded-full border-2 animate-spin shrink-0`}
      style={{ borderColor: 'rgba(0,212,255,0.2)', borderTopColor: '#00d4ff' }}
    />
  )
}
