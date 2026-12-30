import { useEffect } from 'react'
import { useBrand } from '../brand'
import { eulaUrlFor, useLegal, type EulaAcceptance } from '../legal'

// The License Agreement box: shown on the first step of an installation and on the recovery screen. Nothing is
// installed or changed until it is ticked and a name is typed; the server checks the same and records the acceptance
// in .env (EREZAGENT_EULA_ACCEPTED_*).
interface Props {
  value: EulaAcceptance
  onChange: (value: EulaAcceptance) => void
}

export default function EulaAcceptanceBox({ value, onChange }: Props) {
  const brand = useBrand()
  const legal = useLegal()

  useEffect(() => {
    if (legal && legal.eula_version !== value.version) onChange({ ...value, version: legal.eula_version })
  }, [legal, value, onChange])

  const missing = legal !== null && legal.eula_version === ''
  return (
    <div
      className="rounded-xl p-4 mb-4 space-y-3"
      style={{ background: 'rgba(0,212,255,0.04)', border: '1px solid rgba(0,212,255,0.2)' }}
    >
      <p className="text-sm font-semibold" style={{ color: 'rgba(255,255,255,0.85)' }}>
        License Agreement
      </p>
      <p className="text-xs leading-relaxed" style={{ color: 'rgba(255,255,255,0.6)' }}>
        Before {brand.name} is installed, please read the{' '}
        <a href={legal?.eula_url ?? eulaUrlFor(value.version)} target="_blank" rel="noreferrer" style={{ color: '#00d4ff' }}>
          License Agreement
        </a>
        {value.version ? ` (version ${value.version})` : ''}. By ticking the box you accept it for yourself, or for the
        organization you install {brand.name} for and on whose behalf you may accept it. Nothing has been changed on
        this computer yet.
      </p>
      {missing && (
        <p className="text-xs" style={{ color: '#ff6b6b' }}>
          This installer is missing its License Agreement version file. Download the installer again.
        </p>
      )}
      <div>
        <label className="text-xs block mb-1" style={{ color: 'rgba(255,255,255,0.4)' }} htmlFor="eula-accepted-by">
          Your name (or your organization's name)
        </label>
        <input
          id="eula-accepted-by"
          value={value.name}
          maxLength={120}
          onChange={e => onChange({ ...value, name: e.target.value })}
          className="w-full px-3 py-2 rounded-lg font-mono text-xs"
          style={{ background: 'rgba(255,255,255,0.04)', border: '1px solid rgba(255,255,255,0.1)', color: 'rgba(255,255,255,0.85)' }}
        />
      </div>
      <label className="flex items-center gap-2 text-xs" style={{ color: 'rgba(255,255,255,0.75)' }}>
        <input
          type="checkbox"
          checked={value.accepted}
          disabled={missing}
          onChange={e => onChange({ ...value, accepted: e.target.checked })}
        />
        I accept the License Agreement
      </label>
    </div>
  )
}
