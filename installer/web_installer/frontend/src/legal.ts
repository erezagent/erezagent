// The License Agreement box of the first step and of the recovery screen (5.0.2). The installer's server answers
// /api/wizard/legal with the agreement version it records and the address of the published agreement (pinned to that
// version since 5.0.4); the launch and
// the recovery refuse to change anything unless the box is ticked, a name is typed and the version matches.
import { useEffect, useState } from 'react'

export interface LegalInfo {
  eula_version: string
  eula_url: string
}

export const DEFAULT_EULA_URL = 'https://erezagent.com/docs/eula/'

const VERSION = /^\d{4}-\d{2}-\d{2}$/

// The published agreement pinned to the version accepted (https://erezagent.com/docs/eula/2026-12-27/); the general
// address only while the version is not known.
export function eulaUrlFor(version: string): string {
  return VERSION.test(version) ? `${DEFAULT_EULA_URL}${version}/` : DEFAULT_EULA_URL
}

export interface EulaAcceptance {
  accepted: boolean
  name: string
  version: string
}

export const NO_ACCEPTANCE: EulaAcceptance = { accepted: false, name: '', version: '' }

const NAME_MAX_CODE_POINTS = 120
const INVISIBLE = /\p{Cc}|\p{Cf}|\p{Cs}|\p{Co}|\p{Zl}|\p{Zp}/gu

// The name as the server writes it to .env (the same rule as legal_acceptance.accepted_name and the command-line
// installers): control, format, surrogate, private-use and line or paragraph separator characters are left out,
// runs of whitespace become one space, the ends are trimmed, at most 120 characters (code points) are kept and the end is trimmed again.
// Quotes, $, #, backticks and backslashes are kept: the server quotes the value in .env.
export function acceptedName(raw: string): string {
  const joined = raw.replace(INVISIBLE, '').replace(/\s+/gu, ' ').trim()
  return Array.from(joined).slice(0, NAME_MAX_CODE_POINTS).join('').trimEnd()
}

export function acceptanceReady(acceptance: EulaAcceptance): boolean {
  return acceptance.accepted && acceptance.version !== '' && acceptedName(acceptance.name) !== ''
}

// The fields every launch and recovery request carries.
export function acceptanceFields(acceptance: EulaAcceptance): {
  accept_eula: boolean
  eula_version: string
  accepted_by: string
} {
  return {
    accept_eula: acceptance.accepted,
    eula_version: acceptance.version,
    accepted_by: acceptedName(acceptance.name),
  }
}

export async function loadLegal(fetcher: typeof fetch = fetch): Promise<LegalInfo> {
  try {
    const response = await fetcher('/api/wizard/legal')
    if (!response.ok) return { eula_version: '', eula_url: DEFAULT_EULA_URL }
    const found = (await response.json()) as Partial<LegalInfo>
    const version = typeof found.eula_version === 'string' ? found.eula_version : ''
    return {
      eula_version: version,
      eula_url: typeof found.eula_url === 'string' && found.eula_url.startsWith('https://') ? found.eula_url : eulaUrlFor(version),
    }
  } catch {
    return { eula_version: '', eula_url: DEFAULT_EULA_URL }
  }
}

export function useLegal(): LegalInfo | null {
  const [info, setInfo] = useState<LegalInfo | null>(null)
  useEffect(() => {
    let cancelled = false
    void loadLegal().then(found => {
      if (!cancelled) setInfo(found)
    })
    return () => {
      cancelled = true
    }
  }, [])
  return info
}
