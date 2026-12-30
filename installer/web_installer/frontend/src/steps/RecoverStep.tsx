import { useCallback, useEffect, useRef, useState } from 'react'
import { Card, BottomBar, Spinner } from './DockerStep'
import { r2Endpoint, validR2Bucket, type R2Jurisdiction } from '../r2'
import { useBrand } from '../brand'
import { acceptanceFields, acceptanceReady, type EulaAcceptance } from '../legal'
import EulaAcceptanceBox from './EulaAcceptanceBox'

// "Recover an existing environment" (docs/100 section 9): rebuild a lost installation on this machine from an
// encrypted recovery point, using only the destination of the points and the recovery key. The key and the bucket
// secret stay in this page and in the installer process; neither is stored or written to a log.

interface RecoveryPoint {
  point_id: string
  installation_id: string
  created_at: string | null
  app_version: string | null
  alembic_head: string | null
  total_bytes: number | null
  key_fingerprint: string | null
  damaged: string | null
}

interface KeyResult {
  ok: boolean
  point_id: string
  created_at: string
  app_version: string
  installer_version: string
  potential_data_loss: string
  potential_data_loss_seconds: number
}

interface FolderStatus {
  env_present: boolean
  resumable: boolean
  blocked: boolean
  point_id: string
  steps_done: string[]
  installer_version: string
  message: string
}

type Phase = 'destination' | 'connecting' | 'points' | 'confirm' | 'running' | 'done' | 'error'
type Kind = 's3' | 'r2' | 'folder'

interface Props {
  installDir: string
  onInstallDirChange: (dir: string) => void
  // The License Agreement box: the recovery changes nothing until it is ticked and a name is typed.
  eula: EulaAcceptance
  onEula: (value: EulaAcceptance) => void
  onBack: () => void
}

const ACCENT = { background: 'rgba(0,212,255,0.15)', border: '1px solid rgba(0,212,255,0.4)', color: '#00d4ff' }
const INPUT_STYLE = { background: '#0d1117', border: '1px solid rgba(0,212,255,0.15)', color: 'rgba(255,255,255,0.8)' }

function Field({
  label,
  value,
  onChange,
  type = 'text',
  placeholder,
}: {
  label: string
  value: string
  onChange: (v: string) => void
  type?: string
  placeholder?: string
}) {
  return (
    <div>
      <label className="text-xs block mb-1" style={{ color: 'rgba(255,255,255,0.4)' }}>
        {label}
      </label>
      <input
        type={type}
        value={value}
        placeholder={placeholder}
        autoComplete="off"
        spellCheck={false}
        onChange={e => onChange(e.target.value)}
        className="w-full px-3 py-2 rounded-lg font-mono text-xs"
        style={INPUT_STYLE}
      />
    </div>
  )
}

// Reads one server-sent-event run until it ends. Resolves 'done' on DONE, 'error' on an ERROR line or a cut stream.
async function follow(
  url: string,
  body: unknown,
  onLine: (line: string) => void,
): Promise<'done' | 'error'> {
  let failed = false
  const resp = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  })
  if (!resp.body) {
    onLine('ERROR: No response body')
    return 'error'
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
      if (line === 'DONE') return failed ? 'error' : 'done'
      if (line.startsWith('ERROR:')) failed = true
      onLine(line)
    }
  }
  if (!failed) onLine('ERROR: The connection ended before the installer reported that it finished. Start again to follow it.')
  return 'error'
}

export default function RecoverStep({ installDir, onInstallDirChange, eula, onEula, onBack }: Props) {
  const brand = useBrand()
  const [phase, setPhase] = useState<Phase>('destination')
  const [folder, setFolder] = useState(installDir)
  const [kind, setKind] = useState<Kind>('s3')
  const [endpoint, setEndpoint] = useState('')
  const [bucket, setBucket] = useState('')
  const [region, setRegion] = useState('us-east-1')
  const [prefix, setPrefix] = useState('')
  const [pathStyle, setPathStyle] = useState(false)
  const [accountId, setAccountId] = useState('')
  const [jurisdiction, setJurisdiction] = useState<R2Jurisdiction>('default')
  const [accessKey, setAccessKey] = useState('')
  const [secretKey, setSecretKey] = useState('')
  const [sourceFolder, setSourceFolder] = useState('')
  const [points, setPoints] = useState<RecoveryPoint[]>([])
  const [chosen, setChosen] = useState('')
  const [recoveryKey, setRecoveryKey] = useState('')
  const [keyProblem, setKeyProblem] = useState('')
  const [keyResult, setKeyResult] = useState<KeyResult | null>(null)
  const [domain, setDomain] = useState('localhost')
  const [apiPort, setApiPort] = useState('8000')
  const [frontendPort, setFrontendPort] = useState('3000')
  const [backupPath, setBackupPath] = useState('./backups')
  const [acmeEmail, setAcmeEmail] = useState('')
  const [skipHardware, setSkipHardware] = useState(false)
  const [skipPorts, setSkipPorts] = useState(false)
  const [pending, setPending] = useState<string[]>([])
  const [useInstallerVersion, setUseInstallerVersion] = useState(false)
  const [force, setForce] = useState(false)
  const [keepWork, setKeepWork] = useState(false)
  const [replaceVolumes, setReplaceVolumes] = useState(false)
  const [lines, setLines] = useState<string[]>([])
  const [folderStatus, setFolderStatus] = useState<FolderStatus | null>(null)
  const [summary, setSummary] = useState('')
  const [busy, setBusy] = useState(false)
  const termRef = useRef<HTMLDivElement>(null)

  const addLine = useCallback((line: string) => setLines(l => [...l, line]), [])

  const refreshFolder = useCallback(async (dir: string) => {
    try {
      const resp = await fetch(`/api/wizard/recover/status?install_dir=${encodeURIComponent(dir)}`)
      if (resp.ok) setFolderStatus(await resp.json())
      else setFolderStatus(null)
    } catch {
      setFolderStatus(null)
    }
  }, [])

  useEffect(() => {
    void refreshFolder(folder)
    // Only on first show: the operator drives later checks.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])

  useEffect(() => {
    if (termRef.current) termRef.current.scrollTop = termRef.current.scrollHeight
  }, [lines])

  const derivedEndpoint = r2Endpoint(accountId, jurisdiction)
  const destinationReady =
    kind === 'folder'
      ? sourceFolder.trim() !== ''
      : kind === 'r2'
        ? derivedEndpoint !== null && validR2Bucket(bucket) && accessKey.trim() !== '' && secretKey !== ''
        : bucket.trim() !== '' && accessKey.trim() !== '' && secretKey !== ''

  async function connect() {
    onInstallDirChange(folder)
    setPhase('connecting')
    setLines([])
    setBusy(true)
    let result: RecoveryPoint[] = []
    const outcome = await follow(
      '/api/wizard/recover/connect',
      {
        install_dir: folder,
        kind,
        endpoint,
        bucket,
        region,
        prefix,
        path_style: pathStyle,
        account_id: accountId.trim().toLowerCase(),
        jurisdiction,
        access_key: accessKey,
        secret_key: secretKey,
        folder: sourceFolder,
        skip_hardware_check: skipHardware,
        skip_port_check: skipPorts,
        force,
        ...acceptanceFields(eula),
      },
      line => {
        if (line.startsWith('RESULT: ')) {
          try {
            result = (JSON.parse(line.slice(8)) as { points: RecoveryPoint[] }).points
          } catch {
            addLine('ERROR: The list of recovery points could not be read.')
          }
          return
        }
        addLine(line)
      },
    ).catch(e => {
      addLine(`ERROR: ${String(e)}`)
      return 'error' as const
    })
    setBusy(false)
    if (outcome === 'done' && result.length > 0) {
      setPoints(result)
      const newestReadable = result.find(p => !p.damaged)
      setChosen(newestReadable?.point_id ?? '')
      setPhase('points')
    } else {
      setPhase('error')
    }
  }

  async function checkKey() {
    setKeyProblem('')
    setBusy(true)
    const point = points.find(p => p.point_id === chosen)
    try {
      const resp = await fetch('/api/wizard/recover/check-key', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          install_dir: folder,
          point_id: chosen,
          installation_id: point?.installation_id ?? '',
          recovery_key: recoveryKey,
        }),
      })
      if (resp.ok) {
        setKeyResult(await resp.json())
        setPhase('confirm')
      } else {
        const body: { detail?: string | { message?: string } } = await resp.json().catch(() => ({}))
        const detail = body.detail
        setKeyProblem(typeof detail === 'string' ? detail : (detail?.message ?? 'The recovery key could not be checked.'))
      }
    } catch (e) {
      setKeyProblem(String(e))
    }
    setBusy(false)
  }

  async function start(forceNow: boolean = force) {
    setPhase('running')
    setLines([])
    setPending([])
    setBusy(true)
    const stillToDo: string[] = []
    const outcome = await follow(
      '/api/wizard/recover/start',
      {
        install_dir: folder,
        point_id: chosen,
        domain: domain.trim() || 'localhost',
        api_port: apiPort,
        frontend_port: frontendPort,
        backup_path: backupPath,
        acme_email: acmeEmail,
        use_installer_version: useInstallerVersion,
        force: forceNow,
        keep_work: keepWork,
        replace_existing_volumes: replaceVolumes,
        ...acceptanceFields(eula),
      },
      line => {
        if (line.startsWith('PARTIAL: ')) stillToDo.push(line.slice('PARTIAL: '.length))
        addLine(line)
      },
    ).catch(e => {
      addLine(`ERROR: ${String(e)}`)
      return 'error' as const
    })
    setBusy(false)
    if (outcome === 'done') {
      setPending(stillToDo)
      try {
        const resp = await fetch(`/api/wizard/recover/summary?install_dir=${encodeURIComponent(folder)}`)
        if (resp.ok) setSummary(((await resp.json()) as { summary: string }).summary)
      } catch {
        setSummary('')
      }
      setRecoveryKey('')
      setSecretKey('')
      setPhase('done')
    } else {
      // The recovery key is not kept after a stop: it is asked for again.
      setRecoveryKey('')
      setKeyResult(null)
      setPhase('error')
    }
  }

  const diskShortfall = lines.some(l => l.includes('free disk space'))
  const loss = keyResult ? keyResult.potential_data_loss : ''

  return (
    <Card
      title="Recover an existing environment"
      subtitle={`Rebuild a lost ${brand.name} installation on this computer from an encrypted recovery point. You need only where the recovery points are kept and your recovery key.`}
    >
      <div className="space-y-4">
        {phase === 'destination' && (
          <>
            <EulaAcceptanceBox value={eula} onChange={onEula} />
            <Field label="Install folder (an empty folder for the recovered installation)" value={folder} onChange={setFolder} />
            {folderStatus?.blocked && (
              <p className="text-xs" style={{ color: '#ff6b6b' }}>
                {folderStatus.message}
              </p>
            )}
            {folderStatus?.resumable && (
              <p className="text-xs" style={{ color: '#ffb800' }}>
                An earlier recovery was interrupted in this folder{folderStatus.point_id ? ` (recovery point ${folderStatus.point_id})` : ''}. Enter the destination
                again and it continues from where it stopped; nothing already restored is written twice.
              </p>
            )}
            <div className="flex gap-4 text-xs" style={{ color: 'rgba(255,255,255,0.7)' }}>
              <label className="flex items-center gap-2">
                <input type="radio" checked={kind === 's3'} onChange={() => setKind('s3')} /> S3-compatible bucket
              </label>
              <label className="flex items-center gap-2">
                <input type="radio" checked={kind === 'r2'} onChange={() => setKind('r2')} /> Cloudflare R2
              </label>
              <label className="flex items-center gap-2">
                <input type="radio" checked={kind === 'folder'} onChange={() => setKind('folder')} /> A folder (external drive, USB stick, network share)
              </label>
            </div>
            {kind === 'r2' && (
              <div className="space-y-3">
                <Field label="Cloudflare account ID (32 letters and digits, from the Cloudflare dashboard)" value={accountId} onChange={setAccountId} placeholder="0123456789abcdef0123456789abcdef" />
                <div>
                  <label className="text-xs block mb-1" style={{ color: 'rgba(255,255,255,0.4)' }}>
                    Jurisdiction of the bucket
                  </label>
                  <select
                    value={jurisdiction}
                    onChange={e => setJurisdiction(e.target.value as R2Jurisdiction)}
                    className="w-full px-3 py-2 rounded-lg font-mono text-xs"
                    style={INPUT_STYLE}
                  >
                    <option value="default">Default</option>
                    <option value="eu">EU</option>
                    <option value="fedramp">FedRAMP</option>
                  </select>
                </div>
                <p className="text-xs font-mono" style={{ color: derivedEndpoint ? 'rgba(255,255,255,0.5)' : '#ffb800' }}>
                  {derivedEndpoint ? `Address: ${derivedEndpoint}` : 'The account ID is 32 letters and digits (0-9, a-f).'}
                </p>
                <Field label="Bucket name" value={bucket} onChange={setBucket} />
                {bucket !== '' && !validR2Bucket(bucket) && (
                  <p className="text-xs" style={{ color: '#ffb800' }}>
                    A Cloudflare R2 bucket name is 3 to 63 characters: lowercase letters, digits and hyphens.
                  </p>
                )}
                <Field label="Folder inside the bucket (blank for none)" value={prefix} onChange={setPrefix} />
                <Field label="R2 Access Key ID" value={accessKey} onChange={setAccessKey} />
                <Field label="R2 Secret Access Key" value={secretKey} onChange={setSecretKey} type="password" />
              </div>
            )}
            {kind === 's3' && (
              <div className="space-y-3">
                <Field label="Endpoint address (blank for AWS S3)" value={endpoint} onChange={setEndpoint} placeholder="https://s3.eu-central-003.backblazeb2.com" />
                <Field label="Bucket name" value={bucket} onChange={setBucket} />
                <div className="grid grid-cols-2 gap-3">
                  <Field label="Region" value={region} onChange={setRegion} />
                  <Field label="Folder inside the bucket (blank for none)" value={prefix} onChange={setPrefix} />
                </div>
                <label className="flex items-center gap-2 text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                  <input type="checkbox" checked={pathStyle} onChange={e => setPathStyle(e.target.checked)} />
                  Path-style addresses (MinIO and most self-hosted servers)
                </label>
                <Field label="Access key ID" value={accessKey} onChange={setAccessKey} />
                <Field label="Secret access key" value={secretKey} onChange={setSecretKey} type="password" />
              </div>
            )}
            {kind === 'folder' && (
              <Field label="Folder that holds the recovery points" value={sourceFolder} onChange={setSourceFolder} placeholder="E:\ErezAgentRecovery" />
            )}
            <div className="space-y-1">
              <label className="flex items-center gap-2 text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                <input type="checkbox" checked={skipHardware} onChange={e => setSkipHardware(e.target.checked)} />
                Continue even if this computer has less memory or fewer processor cores than {brand.name} needs (support cases only)
              </label>
              <label className="flex items-center gap-2 text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                <input type="checkbox" checked={skipPorts} onChange={e => setSkipPorts(e.target.checked)} />
                Continue although a port {brand.name} uses is already in use
              </label>
            </div>
            <button
              onClick={() => void connect()}
              disabled={!destinationReady || !acceptanceReady(eula) || busy || folderStatus?.blocked === true}
              className="w-full px-4 py-3 rounded-xl font-mono text-sm font-semibold"
              style={destinationReady && acceptanceReady(eula) && !folderStatus?.blocked ? ACCENT : { background: 'rgba(255,255,255,0.05)', color: 'rgba(255,255,255,0.2)' }}
            >
              Find my recovery points
              <div className="text-xs font-normal mt-1 opacity-70">Reads only the plain header of each point. Nothing is downloaded and nothing is changed yet.</div>
            </button>
          </>
        )}

        {phase === 'points' && (
          <>
            <p className="text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
              Choose a recovery point (the newest readable one is selected). Then enter your recovery key; it is checked before anything large is downloaded.
            </p>
            <div className="space-y-2">
              {points.map(p => (
                <label
                  key={p.point_id}
                  className="flex items-start gap-3 p-3 rounded-lg text-xs cursor-pointer"
                  style={{ background: 'rgba(255,255,255,0.03)', border: `1px solid ${chosen === p.point_id ? 'rgba(0,212,255,0.4)' : 'rgba(255,255,255,0.08)'}` }}
                >
                  <input type="radio" disabled={!!p.damaged} checked={chosen === p.point_id} onChange={() => setChosen(p.point_id)} />
                  <span style={{ color: 'rgba(255,255,255,0.8)' }}>
                    <span className="font-mono">{(p.created_at ?? '').slice(0, 19).replace('T', ' ')} UTC</span> — release v{p.app_version ?? '?'} —{' '}
                    {Math.round((p.total_bytes ?? 0) / 1048576)} MB — installation {p.installation_id.slice(0, 8)}
                    {p.damaged && <span style={{ color: '#ff6b6b' }}> — unreadable: {p.damaged}</span>}
                  </span>
                </label>
              ))}
            </div>
            <Field label="Recovery key" value={recoveryKey} onChange={setRecoveryKey} type="password" placeholder="XXXX-XXXX-XXXX-..." />
            {keyProblem && <p className="text-xs" style={{ color: '#ff6b6b' }}>{keyProblem}</p>}
            <button
              onClick={() => void checkKey()}
              disabled={busy || !chosen || recoveryKey.trim() === ''}
              className="w-full px-4 py-3 rounded-xl font-mono text-sm font-semibold"
              style={chosen && recoveryKey.trim() ? ACCENT : { background: 'rgba(255,255,255,0.05)', color: 'rgba(255,255,255,0.2)' }}
            >
              {busy ? 'Checking the key...' : 'Check my recovery key'}
            </button>
          </>
        )}

        {phase === 'confirm' && keyResult && (
          <>
            <div className="rounded-lg p-4 space-y-1" style={{ background: 'rgba(255,255,255,0.03)', border: '1px solid rgba(0,212,255,0.12)' }}>
              <p className="text-sm font-mono" style={{ color: '#00d4ff' }}>Your recovery key opens this recovery point.</p>
              <p className="text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                Made {keyResult.created_at} — release v{keyResult.app_version}. This installer carries v{keyResult.installer_version}.
              </p>
              <p className="text-xs" style={{ color: '#ffb800' }}>
                Potential data loss: everything entered after that time is not in this recovery point (about {loss}).
              </p>
            </div>
            <div className="grid grid-cols-2 gap-3">
              <Field label="Domain (blank for localhost)" value={domain} onChange={setDomain} />
              <Field label="Local backup folder" value={backupPath} onChange={setBackupPath} />
              {domain.trim() !== '' && domain.trim() !== 'localhost' && (
                <Field
                  label="Certificate e-mail (blank: the owner's e-mail from the recovery point)"
                  value={acmeEmail}
                  onChange={setAcmeEmail}
                  placeholder="name@example.com"
                />
              )}
              <Field label="API port" value={apiPort} onChange={setApiPort} />
              <Field label="Frontend port" value={frontendPort} onChange={setFrontendPort} />
            </div>
            <div className="space-y-1">
              <label className="flex items-center gap-2 text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                <input type="checkbox" checked={useInstallerVersion} onChange={e => setUseInstallerVersion(e.target.checked)} />
                Recover onto this installer's release (v{keyResult.installer_version}) instead of the release the point was made on; the database is upgraded after it is restored
              </label>
              <label className="flex items-center gap-2 text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                <input type="checkbox" checked={force} onChange={e => setForce(e.target.checked)} />
                Continue even if the free-disk check says there is not enough room
              </label>
              <label className="flex items-center gap-2 text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                <input type="checkbox" checked={keepWork} onChange={e => setKeepWork(e.target.checked)} />
                Keep the work folder afterwards (it holds the decrypted data of the point in readable form)
              </label>
              <label className="flex items-center gap-2 text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                <input type="checkbox" checked={replaceVolumes} onChange={e => setReplaceVolumes(e.target.checked)} />
                Replace project data volumes that already hold data on this computer (by default they are left as they are)
              </label>
            </div>
            <button onClick={() => void start()} className="w-full px-4 py-3 rounded-xl font-mono text-sm font-semibold" style={ACCENT}>
              Recover this point
              <div className="text-xs font-normal mt-1 opacity-70">
                Downloads and verifies the point, builds the .env, restores the database before anything starts, then starts {brand.name} on hold
              </div>
            </button>
          </>
        )}

        {(phase === 'connecting' || phase === 'running' || phase === 'done' || phase === 'error') && (
          <div
            ref={termRef}
            className="rounded-lg p-4 font-mono text-xs space-y-0.5 overflow-y-auto"
            style={{ background: '#0d1117', border: '1px solid rgba(0,212,255,0.1)', height: '320px', color: 'rgba(200,240,200,0.85)', lineHeight: '1.5' }}
          >
            {lines.map((line, i) => (
              <div
                key={i}
                style={{
                  color: line.startsWith('ERROR:') ? '#ff6b6b' : line.startsWith('WARNING:') ? '#ffb800' : 'rgba(200,240,200,0.85)',
                }}
              >
                <span style={{ color: 'rgba(0,212,255,0.3)' }}>&gt; </span>
                {line}
              </div>
            ))}
            {busy && (
              <div className="flex items-center gap-2 mt-1" style={{ color: 'rgba(0,212,255,0.5)' }}>
                <Spinner size="sm" /> <span>Working — this can take a long time. Do not close this window.</span>
              </div>
            )}
          </div>
        )}

        {phase === 'done' && (
          <div className="rounded-lg p-3 space-y-2" style={{ background: 'rgba(0,212,255,0.08)', border: '1px solid rgba(0,212,255,0.25)' }}>
            <p className="font-mono text-sm font-semibold" style={{ color: pending.length > 0 ? '#ffb800' : '#00d4ff' }}>
              {pending.length > 0 ? 'Recovered, with steps still to do — the system is on hold' : 'Recovery complete — the system is on hold'}
            </p>
            {pending.length > 0 && (
              <div className="text-xs space-y-1" style={{ color: '#ffb800' }}>
                <p>The data is back, but these steps did not finish:</p>
                <ul className="list-disc ps-5">
                  {pending.map(item => (
                    <li key={item}>{item}</li>
                  ))}
                </ul>
                <p>To finish them, go back, connect to the destination again, enter the recovery key and run the recovery with the same recovery point.</p>
              </div>
            )}
            <p className="text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
              Open {brand.name} and sign in with your own, restored account (the password in the new .env is not used). Nothing is sent, charged or
              published until you work through the records to review in Backup Center &gt; Recovery and release the hold. Switch the old computer off if it is
              still running.
            </p>
            {summary && (
              <pre className="text-xs whitespace-pre-wrap" style={{ color: 'rgba(255,255,255,0.7)' }}>
                {summary}
              </pre>
            )}
          </div>
        )}

        {phase === 'error' && (
          <div className="flex gap-3 flex-wrap">
            <button
              onClick={() => {
                setPhase(points.length > 0 ? 'points' : 'destination')
                void refreshFolder(folder)
              }}
              className="px-4 py-2 rounded-lg font-mono text-sm"
              style={{ border: '1px solid rgba(255,100,100,0.3)', color: '#ff6b6b' }}
            >
              Back to try again
            </button>
            {diskShortfall && (
              <button
                onClick={() => {
                  setForce(true)
                  setPhase('points')
                }}
                className="px-4 py-2 rounded-lg font-mono text-sm"
                style={{ border: '1px solid rgba(255,184,0,0.3)', color: '#ffb800' }}
              >
                Continue anyway (enter the key again)
              </button>
            )}
          </div>
        )}
      </div>

      <BottomBar>
        <button
          onClick={onBack}
          disabled={busy}
          className="px-4 py-2 rounded-lg font-mono text-xs"
          style={{ border: '1px solid rgba(255,255,255,0.15)', color: busy ? 'rgba(255,255,255,0.2)' : 'rgba(255,255,255,0.6)' }}
        >
          ← Back
        </button>
        <span />
      </BottomBar>
    </Card>
  )
}
