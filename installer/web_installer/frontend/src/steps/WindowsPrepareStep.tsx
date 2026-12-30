import { useCallback, useEffect, useState } from 'react'
import { BottomBar, Card, NextButton, Spinner } from './DockerStep'
import {
  dataLocationNote,
  ENV_FILE_NOTE,
  exposeLabel,
  handoverNote,
  HOST_COMMANDS_NOTE,
  PENDING_NOTE,
  prepareIntro,
  PREPARE_WINDOW_NOTE,
  canPrepare,
  outcomeText,
  stageOf,
} from '../windowsPrepare'
import type { LinuxInstallerStatus, WindowsJob, WindowsPlan } from '../windowsPrepare'
import { useBrand } from '../brand'

interface Props {
  // The .env found next to this installer (a reinstall), offered as the settings to keep.
  envFileBeside: string
}

async function readJson<T>(resp: Response): Promise<T> {
  const data = (await resp.json().catch(() => ({}))) as T & { detail?: string }
  if (!resp.ok) throw new Error(data.detail ?? `The installer answered HTTP ${resp.status}.`)
  return data
}

const fieldStyle = {
  background: 'rgba(255,255,255,0.04)',
  border: '1px solid rgba(0,212,255,0.12)',
  color: 'rgba(255,255,255,0.85)',
}

export default function WindowsPrepareStep({ envFileBeside }: Props) {
  const brand = useBrand()
  const [plan, setPlan] = useState<WindowsPlan | null>(null)
  const [checking, setChecking] = useState(false)
  const [problem, setProblem] = useState('')
  const [envFile, setEnvFile] = useState(envFileBeside)
  const [dataLocation, setDataLocation] = useState('')
  const [warningsRead, setWarningsRead] = useState(false)
  const [job, setJob] = useState<WindowsJob | null>(null)
  const [url, setUrl] = useState('')
  const [opening, setOpening] = useState(false)
  const [linux, setLinux] = useState<LinuxInstallerStatus | null>(null)
  const [expose, setExpose] = useState(true)

  const check = useCallback(async (location: string, settings: string) => {
    setChecking(true)
    setProblem('')
    // A finished step is not shown again: the plan says where the computer is now.
    setJob(current => (current && !current.running ? null : current))
    try {
      const query = `data_location=${encodeURIComponent(location)}&env_file=${encodeURIComponent(settings)}`
      const data = await readJson<WindowsPlan>(await fetch(`/api/wizard/windows/plan?${query}`))
      setPlan(data)
      setWarningsRead(false)
      if (!location) setDataLocation(data.dataLocation)
    } catch (err) {
      setProblem(err instanceof Error ? err.message : 'The installer could not read what this computer needs.')
    } finally {
      setChecking(false)
    }
  }, [])

  useEffect(() => {
    void check('', envFileBeside)
  }, [check, envFileBeside])

  // The administrator step that runs: its progress every two seconds until it ends.
  useEffect(() => {
    if (!job?.running) return
    const handle = setInterval(() => {
      fetch('/api/wizard/windows/progress')
        .then(r => readJson<WindowsJob>(r))
        .then(next => {
          setJob(next)
          if (!next.running && next.kind === 'prepare' && next.exit_code === 0) void check(dataLocation, envFile)
        })
        .catch(() => undefined)
    }, 2000)
    return () => clearInterval(handle)
  }, [job?.running, check, dataLocation, envFile])

  // After the hand-over: whether ErezAgent answers yet.
  useEffect(() => {
    if (!url) return
    const look = () =>
      fetch('/api/wizard/windows/linux')
        .then(r => readJson<LinuxInstallerStatus>(r))
        .then(setLinux)
        .catch(() => undefined)
    void look()
    const handle = setInterval(look, 5000)
    return () => clearInterval(handle)
  }, [url])

  async function startJob(path: string, body: object) {
    setProblem('')
    try {
      setJob(await readJson<WindowsJob>(await fetch(path, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) })))
    } catch (err) {
      setProblem(err instanceof Error ? err.message : 'The step could not be started.')
    }
  }

  async function openInstaller() {
    setOpening(true)
    setProblem('')
    try {
      const data = await readJson<{ url: string }>(
        await fetch('/api/wizard/windows/open', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ data_location: dataLocation, env_file: '' }),
        }),
      )
      setUrl(data.url)
    } catch (err) {
      setProblem(err instanceof Error ? err.message : 'The installer inside WSL could not be opened.')
    } finally {
      setOpening(false)
    }
  }

  const stage = stageOf(plan, job, Boolean(url))
  const outcome = outcomeText(stage, job)
  const showLog = job !== null && job.lines.length > 0

  return (
    <Card title="Prepare this computer" subtitle={prepareIntro()}>
      {plan?.installed && (
        <p className="text-sm" style={{ color: 'rgba(255,255,255,0.6)' }}>
          {brand.name} {plan.installed.version} is installed in WSL on this computer. Open the installer to upgrade it,
          change its settings or recover it.
        </p>
      )}

      {(stage === 'checking' || checking) && (
        <div className="flex items-center gap-2 text-sm" style={{ color: 'rgba(255,255,255,0.5)' }}>
          <Spinner size="sm" /> Checking this computer...
        </div>
      )}

      {plan && !plan.installed && (stage === 'ready' || stage === 'blocked' || stage === 'prepare_failed') && (
        <div className="space-y-4">
          <div className="space-y-1.5">
            <label className="font-mono text-xs tracking-widest uppercase" style={{ color: 'rgba(0,212,255,0.5)' }}>
              Settings file to start from (optional)
            </label>
            <input type="text" value={envFile} onChange={e => setEnvFile(e.target.value)} placeholder="C:\saved\.env" className="w-full px-3 py-2 rounded-lg font-mono text-sm outline-hidden" style={fieldStyle} />
            <p className="text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>{ENV_FILE_NOTE}</p>
          </div>
          {!plan.distribution && (
            <div className="space-y-1.5">
              <label className="font-mono text-xs tracking-widest uppercase" style={{ color: 'rgba(0,212,255,0.5)' }}>
                Data folder
              </label>
              <input type="text" value={dataLocation} onChange={e => setDataLocation(e.target.value)} className="w-full px-3 py-2 rounded-lg font-mono text-sm outline-hidden" style={fieldStyle} />
              <p className="text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>{dataLocationNote()}</p>
            </div>
          )}
        </div>
      )}

      {plan && plan.pending && stage === 'ready' && (
        <p className="text-sm" style={{ color: '#ffb800' }}>{PENDING_NOTE}</p>
      )}

      {plan && plan.refusals.length > 0 && (
        <div className="space-y-2">
          {plan.refusals.map(line => (
            <p key={line} className="text-sm p-3 rounded-lg" style={{ background: 'rgba(255,77,77,0.08)', color: '#ff8080' }}>
              {line}
            </p>
          ))}
        </div>
      )}

      {plan && (stage === 'ready' || stage === 'prepare_failed') && plan.steps.length > 0 && (
        <div className="space-y-2">
          <p className="font-mono text-xs tracking-widest uppercase" style={{ color: 'rgba(0,212,255,0.5)' }}>
            What happens on this computer
          </p>
          <ul className="space-y-1 text-sm" style={{ color: 'rgba(255,255,255,0.7)' }}>
            {plan.steps.map(step => (
              <li key={step.id}>
                {step.done ? '✓ ' : '• '}
                {step.text}
              </li>
            ))}
          </ul>
          <p className="text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>
            Where {brand.name} keeps its data: {plan.dataLocation}. {PREPARE_WINDOW_NOTE}
          </p>
        </div>
      )}

      {/* Shown before the person agrees: updating WSL stops what runs in WSL now, Docker Desktop's containers too. */}
      {plan && plan.warnings.length > 0 && (stage === 'ready' || stage === 'prepare_failed') && (
        <div className="space-y-2 p-3 rounded-lg" style={{ background: 'rgba(255,184,0,0.08)', border: '1px solid rgba(255,184,0,0.25)' }}>
          {plan.warnings.map(line => (
            <p key={line} className="text-sm" style={{ color: '#ffb800' }}>
              {line}
            </p>
          ))}
          <label className="flex items-center gap-2 text-sm" style={{ color: 'rgba(255,255,255,0.7)' }}>
            <input type="checkbox" checked={warningsRead} onChange={e => setWarningsRead(e.target.checked)} />
            I have read this and want to continue now
          </label>
        </div>
      )}

      {(stage === 'preparing' || stage === 'finishing') && (
        <div className="flex items-center gap-2 text-sm" style={{ color: 'rgba(255,255,255,0.6)' }}>
          <Spinner size="sm" />
          {stage === 'preparing'
            ? 'Preparing this computer in the PowerShell window...'
            : `Setting ${brand.name} to start with Windows...`}
        </div>
      )}

      {outcome && (
        <p className="text-sm" style={{ color: stage === 'done' ? '#00ff88' : '#ffb800' }}>
          {outcome}
        </p>
      )}

      {showLog && (
        <pre
          className="text-xs font-mono p-3 rounded-lg overflow-auto max-h-64 whitespace-pre-wrap"
          style={{ background: 'rgba(0,0,0,0.3)', color: 'rgba(255,255,255,0.6)' }}
        >
          {job?.lines.join('\n')}
        </pre>
      )}

      {stage === 'prepared' && (
        <p className="text-sm" style={{ color: '#00ff88' }}>
          This computer is prepared: WSL 2 and the Linux distribution "ErezAgent" with Docker Engine are ready.
        </p>
      )}

      {(stage === 'handed_over' || stage === 'finish_failed') && (
        <div className="space-y-3">
          <p className="text-sm" style={{ color: 'rgba(255,255,255,0.6)' }}>{handoverNote()}</p>
          <a
            href={url}
            target="_blank"
            rel="noopener"
            className="inline-block px-5 py-2 rounded-lg font-mono text-sm font-semibold"
            style={{ background: 'rgba(0,212,255,0.15)', border: '1px solid rgba(0,212,255,0.4)', color: '#00d4ff' }}
          >
            Continue in the installer ↗
          </a>
          <p className="text-xs" style={{ color: 'rgba(255,255,255,0.4)' }}>
            {linux?.api
              ? `${brand.name} is running. Select Finish.`
              : linux && !linux.running
                ? 'The installer inside WSL has stopped. Select Open the installer again.'
                : `Waiting for ${brand.name} to start...`}
          </p>
          <label className="flex items-center gap-2 text-sm" style={{ color: 'rgba(255,255,255,0.7)' }}>
            <input type="checkbox" checked={expose} onChange={e => setExpose(e.target.checked)} />
            {exposeLabel()}
          </label>
        </div>
      )}

      {stage === 'done' && (
        <p className="text-xs" style={{ color: 'rgba(255,255,255,0.4)' }}>{HOST_COMMANDS_NOTE}</p>
      )}

      {problem && (
        <p className="text-sm" style={{ color: '#ff8080' }}>
          {problem}
        </p>
      )}

      <BottomBar>
        <button
          onClick={() => void check(dataLocation, envFile)}
          disabled={checking || stage === 'preparing' || stage === 'finishing' || stage === 'done'}
          className="px-4 py-2 rounded-lg font-mono text-xs"
          style={{ border: '1px solid rgba(255,255,255,0.15)', color: 'rgba(255,255,255,0.6)' }}
        >
          Check again
        </button>
        {(stage === 'ready' || stage === 'prepare_failed') && (
          <NextButton
            label="Prepare this computer"
            disabled={checking || !canPrepare(plan, warningsRead)}
            onClick={() => void startJob('/api/wizard/windows/prepare', { data_location: dataLocation, env_file: envFile })}
          />
        )}
        {stage === 'prepared' && (
          <NextButton label={opening ? 'Opening...' : 'Open the installer'} disabled={opening} onClick={() => void openInstaller()} />
        )}
        {(stage === 'handed_over' || stage === 'finish_failed') && (
          <div className="flex items-center gap-3">
            {linux && !linux.running && (
              <NextButton label="Open the installer again" disabled={opening} onClick={() => void openInstaller()} />
            )}
            <NextButton
              label="Finish"
              disabled={!linux?.api}
              onClick={() => void startJob('/api/wizard/windows/finish', { expose })}
            />
          </div>
        )}
      </BottomBar>
    </Card>
  )
}
