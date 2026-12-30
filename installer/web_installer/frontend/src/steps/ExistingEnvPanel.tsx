import type { EnvMode, ExistingEnv } from '../types'
import { Spinner } from './DockerStep'
import { useBrand } from '../brand'

interface Props {
  // The folder is being looked at.
  checking: boolean
  existing: ExistingEnv | null
  mode: EnvMode
  // With mode 'keep': only review the settings and restart, without installing again.
  reviewOnly: boolean
  confirmProjectName: string
  onMode: (mode: EnvMode, reviewOnly: boolean) => void
  onConfirmProjectName: (name: string) => void
}

// Shown on the first step when the install folder already holds an .env: keep it and review it (the default),
// only review the settings and restart (an installation that is already there), or start over with a new file.
// Nothing is written by this screen.
export default function ExistingEnvPanel({ checking, existing, mode, reviewOnly, confirmProjectName, onMode, onConfirmProjectName }: Props) {
  const brand = useBrand()
  if (checking && !existing) {
    return (
      <div className="flex items-center gap-2 text-xs font-mono mt-2" style={{ color: 'rgba(0,212,255,0.5)' }}>
        <Spinner size="sm" /> Looking for an existing .env in this folder...
      </div>
    )
  }
  if (!existing || !existing.exists) return null

  const choice = (value: EnvMode, review: boolean, title: string, body: string, accent: 'cyan' | 'amber') => {
    const selected = mode === value && (value !== 'keep' || reviewOnly === review)
    return (
    <button
      key={`${value}-${review ? 'review' : 'install'}`}
      onClick={() => onMode(value, review)}
      className="w-full text-left rounded-lg px-4 py-3"
      style={{
        background: selected ? (accent === 'cyan' ? 'rgba(0,212,255,0.08)' : 'rgba(255,184,0,0.08)') : 'rgba(255,255,255,0.02)',
        border:
          selected
            ? accent === 'cyan'
              ? '1px solid rgba(0,212,255,0.4)'
              : '1px solid rgba(255,184,0,0.4)'
            : '1px solid rgba(255,255,255,0.06)',
      }}
    >
      <p className="font-mono text-sm" style={{ color: selected ? (accent === 'cyan' ? 'rgba(0,212,255,0.9)' : '#ffb800') : 'rgba(255,255,255,0.7)' }}>
        {title}
      </p>
      <p className="text-xs mt-0.5" style={{ color: 'rgba(255,255,255,0.4)' }}>{body}</p>
    </button>
    )
  }

  return (
    <div
      className="rounded-xl p-5 space-y-3 mt-2"
      style={{ background: 'rgba(0,212,255,0.04)', border: '1px solid rgba(0,212,255,0.2)' }}
    >
      <div>
        <h3 className="font-mono text-sm font-semibold" style={{ color: 'rgba(0,212,255,0.9)' }}>
          A .env file already exists in this folder
        </h3>
        <p className="text-xs mt-1" style={{ color: 'rgba(255,255,255,0.5)' }}>
          The installer will ask its questions with your current settings filled in. Choose what happens to the file.
        </p>
      </div>

      {existing.unreadable && (
        <p className="text-xs" style={{ color: '#ff6b6b' }}>{existing.unreadable}</p>
      )}

      {choice(
        'keep',
        false,
        'Keep my settings and review them (recommended)',
        'Your answers are applied to the file you have. Only the settings you change are written; your passwords, keys and every other setting stay exactly as they are. A copy of the file is saved first.',
        'cyan',
      )}
      {existing.compose_present &&
        choice(
          'keep',
          true,
          'Review settings and restart',
          `For an installation that is already running. You review the same questions, only the settings you change are written (a copy of the file is saved first), and the services are restarted with them. Nothing is downloaded or installed again. AI keys, the e-mail service and voice can also be set in the app by the administrator, under Settings.`,
          'cyan',
        )}
      {choice(
        'start_over',
        false,
        'Start over with a new file',
        'A new .env is written with new passwords and keys. The old file is saved next to it as .env.backup-<date>.',
        'amber',
      )}

      {existing.project_problem && (
        <p className="text-xs" style={{ color: '#ffb800' }}>{existing.project_problem}</p>
      )}

      {mode === 'start_over' && (
        <div className="space-y-2 pt-1">
          <p className="text-xs" style={{ color: '#ffb800' }}>
            Credentials that {brand.name} stored with the old encryption key (connected accounts, saved provider keys)
            cannot be read with a new key, and the API keys you entered before are not copied: keep the saved file to
            find them again.
          </p>
          {existing.database_volume_exists && (
            <div className="space-y-1">
              <p className="text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                The database of the Docker project <span className="font-mono">{existing.project_name}</span> exists on
                this computer. Your data is not deleted and the database keeps its passwords, so the new file carries
                the old database and admin passwords. To go on, type the project name.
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
    </div>
  )
}
