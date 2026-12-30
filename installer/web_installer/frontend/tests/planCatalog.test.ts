// The plan step's prices (src/planCatalog.ts) and the activation code (src/envAnswers.ts). The web installer has no
// test runner of its own; run with the main frontend's Vitest from frontend/:
//   npx vitest run --root ../installer/web_installer/frontend --globals --environment node tests/planCatalog.test.ts
import {
  BUILT_IN_ADDONS,
  BUILT_IN_PLANS,
  CATALOG_TIMEOUT_MS,
  PUBLIC_CATALOG_FORMAT,
  PUBLIC_CATALOG_URL,
  formatAmount,
  loadPlanCatalog,
  planCatalogFromPublic,
} from '../src/planCatalog'
import { activationCodeProblem, activationCodeValue, answersFromState, CLEAR } from '../src/envAnswers'
import type { AnswerSource } from '../src/envAnswers'

const texts = (name: string, headline = '', highlights: string[] = []) => {
  const one = { name, headline, description: '', highlights }
  return { en: one, he: one, ar: one }
}

const prices = (monthly: number | null, extra: Record<string, number> = {}) => ({
  currency: 'USD',
  monthly_minor: monthly,
  annual_minor: monthly === null ? null : monthly * 10,
  one_time_minor: null,
  ...extra,
})

const CATALOG = {
  format: PUBLIC_CATALOG_FORMAT,
  catalog_version: 7,
  published_at: '2026-12-20T09:00:00Z',
  plans: [
    { plan_key: 'builder', plan_version: 2, provider_plan: false, prices: prices(15900), addons: [], texts: texts('Builder', 'For a small team', ['3 businesses', '20 projects', '8 users', 'one more']) },
    { plan_key: 'starter', plan_version: 3, provider_plan: false, prices: prices(5900), addons: [], texts: texts('Starter', '', ['1 business']) },
    { plan_key: 'provider', plan_version: 1, provider_plan: true, prices: prices(99900), addons: [], texts: texts('Provider') },
    { plan_key: 'enterprise', plan_version: 1, provider_plan: false, prices: prices(null), addons: [], texts: texts('Enterprise', 'Negotiated terms') },
    { plan_key: 'something_new', plan_version: 1, provider_plan: false, prices: prices(100), addons: [], texts: texts('New') },
  ],
  addons: [
    { addon_key: 'routines_10', addon_version: 1, max_quantity: 10, prices: prices(1900), texts: texts('+10 routines') },
    { addon_key: 'partner_app', addon_version: 1, max_quantity: 1, prices: prices(9900, { setup_fee_minor: 150000 }), texts: texts('Partner phone app') },
  ],
  currencies: { base: 'USD', by_country: { IL: 'ILS' } },
  tax: { rates: [] },
  exchange: { rates: [] },
}

function answer(body: unknown, ok = true): Response {
  return { ok, json: async () => body } as unknown as Response
}

describe('planCatalogFromPublic', () => {
  it('shows the plans of the price list in their usual order, without provider or unknown plans', () => {
    const view = planCatalogFromPublic(CATALOG)
    expect(view).not.toBeNull()
    expect(view!.source).toBe('catalog')
    expect(view!.plans.map(p => p.id)).toEqual(['starter', 'builder', 'enterprise'])
    expect(view!.plans[0]).toMatchObject({ label: 'Starter', price: '$59/mo', lines: ['1 business'], recommended: true })
    expect(view!.plans[1].lines).toEqual(['For a small team', '3 businesses', '20 projects'])
    expect(view!.plans[2].price).toBe('Custom')
    expect(view!.publishedOn).toBe('2026-12-20')
    expect(view!.addons).toBe('Add-ons: +10 routines ($19/mo), Partner phone app ($99/mo + $1,500 setup).')
  })

  it('refuses an answer that is not a public price list', () => {
    expect(planCatalogFromPublic(null)).toBeNull()
    expect(planCatalogFromPublic({ ...CATALOG, format: 'something-else' })).toBeNull()
    expect(planCatalogFromPublic({ ...CATALOG, plans: 'x' })).toBeNull()
    expect(planCatalogFromPublic({ ...CATALOG, plans: [{ plan_key: 'provider', provider_plan: true }] })).toBeNull()
  })

  it('keeps hostile or odd values as short plain text and ignores bad amounts', () => {
    const view = planCatalogFromPublic({
      ...CATALOG,
      plans: [
        {
          plan_key: 'agency',
          provider_plan: false,
          prices: { currency: 'USD', monthly_minor: -5, annual_minor: 1.5, one_time_minor: null },
          texts: texts('<img src=x onerror=alert(1)>\u0007' + 'x'.repeat(400)),
        },
      ],
    })
    expect(view!.plans[0].price).toBe('Custom')
    expect(view!.plans[0].label.length).toBeLessThanOrEqual(160)
    expect(view!.plans[0].label).not.toContain('\u0007')
    // A plan with no lines of its own keeps the built-in ones.
    expect(view!.plans[0].lines).toEqual(BUILT_IN_PLANS.find(p => p.id === 'agency')!.lines)
  })
})

describe('formatAmount', () => {
  it('groups thousands and shows cents only when there are some', () => {
    expect(formatAmount(149900, 'USD')).toBe('$1,499')
    expect(formatAmount(1950, 'USD')).toBe('$19.50')
    expect(formatAmount(500000, 'EUR')).toBe('5,000 EUR')
  })
})

describe('loadPlanCatalog', () => {
  it('reads the public price list without sending anything about the customer', async () => {
    let seen: { url: string; init?: RequestInit } | null = null
    const view = await loadPlanCatalog(async (url, init) => {
      seen = { url, init }
      return answer(CATALOG)
    })
    expect(view.source).toBe('catalog')
    expect(seen!.url).toBe(PUBLIC_CATALOG_URL)
    expect(seen!.init?.credentials).toBe('omit')
    expect(seen!.init?.referrerPolicy).toBe('no-referrer')
    expect(seen!.init?.signal).toBeDefined()
  })

  it('falls back to the built-in prices on an error, a refusal or a strange answer', async () => {
    const failing = await loadPlanCatalog(async () => {
      throw new TypeError('offline')
    })
    expect(failing.source).toBe('built_in')
    expect(failing.plans).toEqual(BUILT_IN_PLANS)
    expect(failing.addons).toBe(BUILT_IN_ADDONS)
    expect((await loadPlanCatalog(async () => answer({ error: 'catalog.not_published' }, false))).source).toBe('built_in')
    expect((await loadPlanCatalog(async () => answer({ hello: 'world' }))).source).toBe('built_in')
  })

  it('gives up after the time limit and never waits longer', async () => {
    const started = Date.now()
    const view = await loadPlanCatalog(
      (_url, init) =>
        new Promise((_resolve, reject) => {
          init?.signal?.addEventListener('abort', () => reject(new DOMException('aborted', 'AbortError')))
        }),
      30,
    )
    expect(view.source).toBe('built_in')
    expect(Date.now() - started).toBeLessThan(2000)
    expect(CATALOG_TIMEOUT_MS).toBeLessThanOrEqual(5000)
  })
})

describe('activation code', () => {
  it('is written without spaces, in upper case, and refused when it cannot be a code', () => {
    expect(activationCodeValue(' 7kq2m-9x4td-hb3rw-0pz6c ')).toBe('7KQ2M-9X4TD-HB3RW-0PZ6C')
    expect(activationCodeValue('7KQ2M 9X4TD HB3RW 0PZ6C')).toBe('7KQ2M9X4TDHB3RW0PZ6C')
    expect(activationCodeValue('abc')).toBe('')
    expect(activationCodeValue('ABCDE$FGH')).toBe('')
    expect(activationCodeValue('-ABCDE')).toBe('')
    expect(activationCodeProblem('')).toBe('')
    expect(activationCodeProblem(CLEAR)).toBe('')
    expect(activationCodeProblem('no$way')).not.toBe('')
    expect(activationCodeProblem('ab')).not.toBe('')
  })

  it('is sent as a secret: typed, cleared with "-", or left alone', () => {
    const source = {
      ownerName: '', ownerEmail: '', domain: '', frontendPort: '3000', planCode: 'starter', aiProvider: 'anthropic',
      ollamaUrl: '', ollamaModel: '', emailProvider: 'none', emailFromAddress: '', voiceProvider: 'none', voiceboxUrl: '',
      apiKeys: { anthropic: '', google: '', openai: '', deepseek: '', xai: '', mistral: '', telegram: '', perplexity: '', sendgrid: '', elevenlabs: '', elevenlabsVoiceId: '' },
      backup: { type: 'docker', localPath: '', externalPath: '', s3Bucket: '', s3Region: 'us-east-1', s3AccessKey: '', s3SecretKey: '' },
    } as AnswerSource
    expect(answersFromState({ ...source, activationCode: '7kq2m-9x4td' }).secrets.LICENSE_ACTIVATION_CODE).toBe('7KQ2M-9X4TD')
    expect(answersFromState({ ...source, activationCode: CLEAR }).secrets.LICENSE_ACTIVATION_CODE).toBe(CLEAR)
    expect('LICENSE_ACTIVATION_CODE' in answersFromState(source).secrets).toBe(false)
    expect('LICENSE_ACTIVATION_CODE' in answersFromState(source).values).toBe(false)
  })
})
