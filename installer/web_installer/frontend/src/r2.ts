// Cloudflare R2 destination rules for the Recover step. The same rules as services/recovery_destinations.py,
// installer/lib/recover.sh, installer/lib/recover.ps1 and installer/web_installer/backend/recover_mode.py (a test
// compares all four). The address is worked out from the account ID and the jurisdiction, never typed: a jurisdictional
// bucket is reachable only through its own address, and no typo or hostile text can change where the request goes.

export type R2Jurisdiction = 'default' | 'eu' | 'fedramp'

export const R2_JURISDICTIONS: readonly R2Jurisdiction[] = ['default', 'eu', 'fedramp']

const ACCOUNT_ID = /^[0-9a-f]{32}$/
const BUCKET = /^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$/

/** Strip a space, tab, CR or LF from both ends (the one whitespace rule of every R2 input in the application, the
 * installers and the helpers). Any other whitespace stays and fails the match; `String.trim` would strip it. */
export function stripEdge(value: string): string {
  return value.replace(/^[ \t\r\n]+/, '').replace(/[ \t\r\n]+$/, '')
}

export function r2Endpoint(accountId: string, jurisdiction: string = 'default'): string | null {
  const account = stripEdge(accountId).toLowerCase()
  const area = (stripEdge(jurisdiction).toLowerCase() || 'default') as R2Jurisdiction
  if (!ACCOUNT_ID.test(account) || !R2_JURISDICTIONS.includes(area)) return null
  const infix = area === 'default' ? '' : `${area}.`
  return `https://${account}.${infix}r2.cloudflarestorage.com`
}

export function validR2Bucket(name: string): boolean {
  return BUCKET.test(stripEdge(name))
}
