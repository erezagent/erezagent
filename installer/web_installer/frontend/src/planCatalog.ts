// The plans and prices the plan step shows. They come from the license server's public price list, the same one the
// customer portal and the website read, so the installer never shows a price that has changed since its release. The
// request has a short time limit and never holds up the installation: without an answer (no internet, a proxy that
// refuses it, a slow line) the plan step shows the prices this installer was released with, and says so.
//
// The price list is public and carries no customer data; nothing is sent with the request. Every value read from it is
// checked and shortened here, and React prints it as text. Tested in tests/planCatalog.test.ts.

import type { PlanCode } from './steps/TrialStep'

export const PUBLIC_CATALOG_URL = 'https://license.erezagent.com/v1/catalog/public'
export const PUBLIC_CATALOG_FORMAT = 'erezagent-public-catalog/1'
// Long enough for a slow line, short enough that nobody waits for it: the built-in prices are shown meanwhile.
export const CATALOG_TIMEOUT_MS = 4000

export const PLAN_CODES: readonly PlanCode[] = ['starter', 'builder', 'agency', 'business', 'business_plus', 'enterprise']

export interface PlanCard {
  id: PlanCode
  label: string
  price: string
  lines: string[]
  recommended?: boolean
}

export interface PlanCatalogView {
  // 'catalog': read from the current price list; 'built_in': the prices of this installer's release.
  source: 'catalog' | 'built_in'
  plans: PlanCard[]
  addons: string
  // The day the price list was published (YYYY-MM-DD), for a catalog answer.
  publishedOn?: string
}

// The prices of this installer's release, shown when the current price list cannot be read.
export const BUILT_IN_PLANS: PlanCard[] = [
  { id: 'starter', label: 'Starter', price: '$49/mo', lines: ['1 business, 5 projects, 3 users', '5 routines, 5 browser tasks a month, 3 MCP servers'], recommended: true },
  { id: 'builder', label: 'Builder', price: '$149/mo', lines: ['3 businesses, 20 projects, 8 users', '20 routines, 60 browser tasks a month, 10 MCP servers, Canva'] },
  { id: 'agency', label: 'Agency', price: '$399/mo', lines: ['5 businesses, 50 projects, 15 users, 5 client workspaces', '75 routines, 200 browser tasks a month, 30 MCP servers, Canva'] },
  { id: 'business', label: 'Business', price: '$799/mo', lines: ['10 businesses, 100 projects, 25 users, 15 client workspaces', '200 routines, 600 browser tasks a month, unlimited MCP servers, Canva'] },
  { id: 'business_plus', label: 'Business Plus', price: '$1,499/mo', lines: ['25 businesses, 250 projects, 50 users, 40 client workspaces', 'Unlimited routines, browser tasks and MCP servers, Canva'] },
  { id: 'enterprise', label: 'Enterprise', price: 'Custom', lines: ['Unlimited, negotiated terms', 'Limits set in your contract'] },
]
export const BUILT_IN_ADDONS = 'Add-ons: +10 routines ($19/mo), +50 browser tasks a month ($39/mo).'

export function builtInCatalog(): PlanCatalogView {
  return { source: 'built_in', plans: BUILT_IN_PLANS.map(plan => ({ ...plan, lines: [...plan.lines] })), addons: BUILT_IN_ADDONS }
}

const MAX_TEXT = 160
const MAX_LINES = 3

function text(value: unknown): string {
  if (typeof value !== 'string') return ''
  // Control characters are dropped; the rest is printed as text, never as markup.
  return value.replace(/[\u0000-\u001f\u007f]/g, ' ').replace(/\s+/g, ' ').trim().slice(0, MAX_TEXT)
}

function minorUnits(value: unknown): number | null {
  return typeof value === 'number' && Number.isSafeInteger(value) && value >= 0 ? value : null
}

function groupThousands(whole: number): string {
  return String(whole).replace(/\B(?=(\d{3})+(?!\d))/g, ',')
}

// An amount in minor units as the plan step shows it: "$1,499" for US dollars, "1,499 EUR" otherwise.
export function formatAmount(minor: number, currency: string): string {
  const whole = Math.floor(minor / 100)
  const cents = minor % 100
  const number = groupThousands(whole) + (cents ? `.${String(cents).padStart(2, '0')}` : '')
  return currency === 'USD' ? `$${number}` : `${number} ${currency}`
}

function priceOf(prices: unknown): string {
  if (!prices || typeof prices !== 'object') return 'Custom'
  const p = prices as Record<string, unknown>
  const currency = /^[A-Z]{3}$/.test(String(p.currency)) ? String(p.currency) : 'USD'
  const monthly = minorUnits(p.monthly_minor)
  if (monthly !== null) return `${formatAmount(monthly, currency)}/mo`
  const annual = minorUnits(p.annual_minor)
  if (annual !== null) return `${formatAmount(annual, currency)}/yr`
  const once = minorUnits(p.one_time_minor)
  if (once !== null) return `${formatAmount(once, currency)} once`
  return 'Custom'
}

function englishTexts(texts: unknown): { name: string; headline: string; highlights: string[] } {
  const en = texts && typeof texts === 'object' ? (texts as Record<string, unknown>).en : null
  if (!en || typeof en !== 'object') return { name: '', headline: '', highlights: [] }
  const t = en as Record<string, unknown>
  const highlights = Array.isArray(t.highlights) ? t.highlights.map(text).filter(Boolean) : []
  return { name: text(t.name), headline: text(t.headline), highlights }
}

function addonLine(addon: Record<string, unknown>): string {
  const name = englishTexts(addon.texts).name
  if (!name) return ''
  const prices = addon.prices && typeof addon.prices === 'object' ? (addon.prices as Record<string, unknown>) : {}
  const currency = /^[A-Z]{3}$/.test(String(prices.currency)) ? String(prices.currency) : 'USD'
  const setup = minorUnits(prices.setup_fee_minor)
  const price = priceOf(prices)
  const parts = [price === 'Custom' ? '' : price, setup ? `+ ${formatAmount(setup, currency)} setup` : ''].filter(Boolean)
  return parts.length ? `${name} (${parts.join(' ')})` : name
}

// The plan step's view of a public price list, or null when the answer is not one (the built-in prices are used then).
// Only the plans this installer can record as INITIAL_PLAN_CODE are shown, in their usual order; provider plans are
// bought in the portal, not chosen here.
export function planCatalogFromPublic(answer: unknown): PlanCatalogView | null {
  if (!answer || typeof answer !== 'object') return null
  const catalog = answer as Record<string, unknown>
  if (catalog.format !== PUBLIC_CATALOG_FORMAT || !Array.isArray(catalog.plans)) return null
  const byCode = new Map<PlanCode, PlanCard>()
  for (const item of catalog.plans) {
    if (!item || typeof item !== 'object') continue
    const plan = item as Record<string, unknown>
    const code = plan.plan_key as PlanCode
    if (!PLAN_CODES.includes(code) || plan.provider_plan === true || byCode.has(code)) continue
    const builtIn = BUILT_IN_PLANS.find(card => card.id === code)
    const texts = englishTexts(plan.texts)
    const lines = [texts.headline, ...texts.highlights].filter(Boolean).slice(0, MAX_LINES)
    byCode.set(code, {
      id: code,
      label: texts.name || builtIn?.label || code,
      price: priceOf(plan.prices),
      lines: lines.length ? lines : [...(builtIn?.lines ?? [])],
      recommended: builtIn?.recommended,
    })
  }
  const plans = PLAN_CODES.map(code => byCode.get(code)).filter((card): card is PlanCard => card !== undefined)
  if (plans.length === 0) return null
  const addonItems = Array.isArray(catalog.addons) ? catalog.addons : []
  const addonLines = addonItems
    .filter((item): item is Record<string, unknown> => Boolean(item) && typeof item === 'object')
    .map(addonLine)
    .filter(Boolean)
  const published = typeof catalog.published_at === 'string' && /^\d{4}-\d{2}-\d{2}/.test(catalog.published_at)
    ? catalog.published_at.slice(0, 10)
    : undefined
  return {
    source: 'catalog',
    plans,
    addons: addonLines.length ? `Add-ons: ${addonLines.join(', ')}.` : '',
    publishedOn: published,
  }
}

type Fetcher = (input: string, init?: RequestInit) => Promise<Response>

// The current price list, or the built-in prices. Never throws and never takes longer than the time limit.
export async function loadPlanCatalog(fetcher: Fetcher = fetch, timeoutMs: number = CATALOG_TIMEOUT_MS): Promise<PlanCatalogView> {
  const controller = new AbortController()
  const timer = setTimeout(() => controller.abort(), timeoutMs)
  try {
    const response = await fetcher(PUBLIC_CATALOG_URL, {
      signal: controller.signal,
      credentials: 'omit',
      referrerPolicy: 'no-referrer',
      headers: { Accept: 'application/json' },
    })
    if (!response.ok) return builtInCatalog()
    return planCatalogFromPublic(await response.json()) ?? builtInCatalog()
  } catch {
    return builtInCatalog()
  } finally {
    clearTimeout(timer)
  }
}
