import { useState, useEffect, useRef } from 'react'
import type { HealthStatus } from '../types'
import { Card, Spinner } from './DockerStep'
import { useBrand } from '../brand'

interface Props {
  // The existing .env was kept: the admin password is the one already in it, not a new one.
  keptEnv: boolean
  // A new .env was written over an existing database: the admin account in it keeps its earlier password.
  existingAccountKept?: boolean
  healthStatus: HealthStatus | null
  onHealthStatus: (s: HealthStatus) => void
  onNext?: () => void
}

const CHECKS: Array<{ key: keyof HealthStatus; label: string; desc: string }> = [
  { key: 'api', label: 'API Server', desc: 'FastAPI backend responding on :8000' },
  { key: 'db', label: 'Database', desc: 'PostgreSQL with pgvector extension' },
  { key: 'redis', label: 'Redis', desc: 'In-memory cache and task queue' },
  { key: 'worker', label: 'Background Worker', desc: 'ARQ async task processor' },
]

export default function SuccessStep({ keptEnv, existingAccountKept = false, healthStatus, onHealthStatus, onNext }: Props) {
  const brand = useBrand()
  const [polling, setPolling] = useState(true)
  const [attempt, setAttempt] = useState(0)
  const intervalRef = useRef<ReturnType<typeof setInterval> | null>(null)

  async function check() {
    try {
      const resp = await fetch('/api/wizard/health')
      const data: HealthStatus = await resp.json()
      onHealthStatus(data)
      setAttempt(a => a + 1)
      if (data.api && data.db && data.redis && data.worker) {
        setPolling(false)
        if (intervalRef.current) clearInterval(intervalRef.current)
      }
    } catch {
      setAttempt(a => a + 1)
    }
  }

  useEffect(() => {
    void check()
    intervalRef.current = setInterval(() => { void check() }, 4000)
    return () => { if (intervalRef.current) clearInterval(intervalRef.current) }
  }, [])

  const allHealthy = healthStatus?.api && healthStatus.db && healthStatus.redis && healthStatus.worker
  // The web application's port is the one in the installation's .env (3000 unless it was changed).
  const appUrl = `http://localhost:${healthStatus?.frontend_port || '3000'}`

  return (
    <Card
      title="Step 7 — Health Check"
      subtitle={`Verifying all ${brand.name} services are running correctly.`}
    >
      <div className="space-y-5">
        {/* Service checklist */}
        <div className="space-y-2">
          {CHECKS.map(c => {
            const ok = healthStatus ? healthStatus[c.key] : null
            return (
              <div
                key={c.key}
                className="flex items-center gap-3 p-3 rounded-lg"
                style={{ background: 'rgba(255,255,255,0.02)', border: '1px solid rgba(255,255,255,0.05)' }}
              >
                <div className="w-5 flex items-center justify-center shrink-0">
                  {ok === null ? (
                    <Spinner size="sm" />
                  ) : ok ? (
                    <span style={{ color: '#00d4ff', fontSize: 14 }}>✓</span>
                  ) : (
                    <span style={{ color: '#ff6b6b', fontSize: 14 }}>○</span>
                  )}
                </div>
                <div className="flex-1">
                  <div className="font-mono text-sm" style={{ color: ok ? 'rgba(0,212,255,0.9)' : 'rgba(255,255,255,0.45)' }}>
                    {c.label}
                  </div>
                  <div className="text-xs mt-0.5" style={{ color: 'rgba(255,255,255,0.25)' }}>
                    {c.desc}
                  </div>
                </div>
              </div>
            )
          })}
        </div>

        {polling && (
          <div className="flex items-center gap-2 text-xs font-mono" style={{ color: 'rgba(0,212,255,0.45)' }}>
            <Spinner size="sm" />
            Checking... (attempt {attempt}) — the first start can take a few minutes while the API prepares the database
          </div>
        )}

        {!allHealthy && healthStatus?.detail && (
          <div
            className="rounded-lg p-4 space-y-1"
            style={{ background: 'rgba(255,107,107,0.08)', border: '1px solid rgba(255,107,107,0.3)' }}
          >
            <p className="text-sm font-semibold" style={{ color: '#ff6b6b' }}>The API did not start</p>
            <p className="text-xs font-mono break-words" style={{ color: 'rgba(255,255,255,0.6)' }}>{healthStatus.detail}</p>
            <p className="text-xs" style={{ color: 'rgba(255,255,255,0.4)' }}>
              Correct the setting it names: run the installer again and choose "Review settings and restart".
            </p>
          </div>
        )}

        {allHealthy && (
          <div className="space-y-5">
            <div
              className="rounded-xl p-5 text-center space-y-3"
              style={{ background: 'rgba(0,212,255,0.06)', border: '1px solid rgba(0,212,255,0.2)' }}
            >
              <div className="text-5xl">🎉</div>
              <div>
                <p className="font-mono text-base font-semibold" style={{ color: '#00d4ff' }}>
                  {brand.name} is ready!
                </p>
                <p className="text-sm mt-1" style={{ color: 'rgba(255,255,255,0.45)' }}>
                  All services are healthy and running.
                </p>
              </div>
              <a
                href={appUrl}
                target="_blank"
                rel="noreferrer"
                className="inline-block px-8 py-3 rounded-xl font-mono text-sm font-semibold transition-all"
                style={{ background: 'rgba(0,212,255,0.2)', border: '1px solid rgba(0,212,255,0.5)', color: '#00d4ff' }}
              >
                Open {brand.name} ↗
              </a>
            </div>

            <div
              className="rounded-lg p-4 space-y-2"
              style={{ background: 'rgba(255,255,255,0.02)', border: '1px solid rgba(255,255,255,0.06)' }}
            >
              <p className="font-mono text-xs tracking-widest uppercase mb-2" style={{ color: 'rgba(0,212,255,0.4)' }}>
                First Login Instructions
              </p>
              {[
                `Open ${brand.name} at ${appUrl}`,
                keptEnv
                  ? 'Sign in as admin with the Admin Password you already had: it is the ADMIN_PASSWORD line of your existing .env file. Keeping your settings did not change it'
                  : existingAccountKept
                    ? 'Sign in with the admin name and password you used before: your database already holds that account, so its password was kept and is the ADMIN_PASSWORD line of your .env file. The new Admin Password from the Secrets step was not used'
                    : 'Sign in as admin with the Admin Password from the Secrets step (also ADMIN_PASSWORD in your .env file)',
                'On first login, you will be prompted to start your 30-day trial',
                'Click "Start Trial" to activate — no credit card required',
                'You can install a purchased license at any time from Settings → Platform License (paste the signed file; it is verified before it is accepted)',
                'Trial and license reminders arrive 14, 7, 3 and 1 days before the end, in the app and via Telegram, and by email if you set up SendGrid in step 4 (otherwise set EMAIL_PROVIDER, SENDGRID_API_KEY and EMAIL_FROM_ADDRESS in .env and restart)',
              ].map((step, i) => (
                <div key={i} className="flex gap-2 text-sm" style={{ color: 'rgba(255,255,255,0.5)' }}>
                  <span className="font-mono text-xs shrink-0 mt-0.5" style={{ color: 'rgba(0,212,255,0.4)' }}>
                    {i + 1}.
                  </span>
                  {step}
                </div>
              ))}
            </div>

            {onNext && (
              <button
                onClick={onNext}
                className="w-full mt-4 py-3 rounded-xl font-mono text-sm font-semibold"
                style={{ background: 'rgba(124,58,237,0.2)', border: '1px solid rgba(124,58,237,0.5)', color: '#a78bfa', cursor: 'pointer' }}
              >
                Next: Set Company Foundation →
              </button>
            )}
          </div>
        )}
      </div>
    </Card>
  )
}
