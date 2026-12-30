import { useEffect, useState } from 'react'
import { activationCodeProblem, COMPANY_MARKETS, secretHint } from '../envAnswers'
import type { CompanyMarket } from '../envAnswers'
import { builtInCatalog, loadPlanCatalog } from '../planCatalog'
import type { PlanCatalogView } from '../planCatalog'
import type { SecretState } from '../types'
import { useBrand } from '../brand'

// Real gap found live (v4.51.0, Commercial layer release, reported by the
// user directly): this used to show a made-up four-tier scheme (Personal/
// Professional/Business/Enterprise) whose only effect was writing
// LICENSE_TIER into .env -- a variable nothing in the codebase has ever
// read (confirmed by a whole-repo grep). Replaced with the real commercial
// plan catalog (migration 420's seeded price book) so the choice is both
// accurate and meaningful: it's recorded as INITIAL_PLAN_CODE and, when the
// trial first activates, stored as a cosmetic preference on
// platform_trial_activations.preferred_plan_code (migration 424) -- never a
// binding subscription, so it can never conflict with a later free/comped
// grant the owner issues directly (see
// docs/66_COMMERCIAL_LICENSING_AND_BILLING.md, section K discounts).
export type PlanCode = 'starter' | 'builder' | 'agency' | 'business' | 'business_plus' | 'enterprise'

interface Props {
  planCode: PlanCode
  companyMarket: CompanyMarket
  // An older installation's machine value, kept from its .env; empty for a new installation.
  machineFingerprint: string
  // The install folder: an .env already there may hold an older installation's machine value.
  installDir?: string
  activationCode: string
  // Whether the .env that is kept already holds an activation code.
  keptActivationCode?: SecretState
  onPlanCode: (t: PlanCode) => void
  onCompanyMarket: (m: CompanyMarket) => void
  onFingerprint: (f: string) => void
  onActivationCode: (code: string) => void
  onNext: () => void
  onBack: () => void
}

// What every plan includes.
const INCLUDED_IN_EVERY_PLAN =
  'Every plan includes the personal assistant, My Day, reminders, your own mail, calendar and Drive, the phone app, Telegram, voice, the autonomy dial and learned preferences.'
const PRICE_CURRENCY_NOTE =
  'Prices are in US dollars. Customers in Israel see the price in shekels with VAT at checkout.'
const PORTAL_ADDRESS = 'license.erezagent.com'

export default function TrialStep({
  planCode,
  companyMarket,
  machineFingerprint,
  installDir = '',
  activationCode,
  keptActivationCode,
  onPlanCode,
  onCompanyMarket,
  onFingerprint,
  onActivationCode,
  onNext,
  onBack,
}: Props) {
  const brand = useBrand()
  // The built-in prices are shown at once; the current price list replaces them when it answers in time.
  const [catalog, setCatalog] = useState<PlanCatalogView>(() => builtInCatalog())

  useEffect(() => {
    let active = true
    void loadPlanCatalog().then(view => {
      if (active) setCatalog(view)
    })
    return () => {
      active = false
    }
  }, [])

  // An older installation in this folder keeps its machine value (its trial is bound to it). A new installation
  // gets none: it makes its own identity at its first start.
  useEffect(() => {
    if (machineFingerprint || !installDir) return
    fetch(`/api/wizard/fingerprint?install_dir=${encodeURIComponent(installDir)}`)
      .then(r => (r.ok ? r.json() : null))
      .then((d: { fingerprint?: string } | null) => {
        if (d?.fingerprint) onFingerprint(d.fingerprint)
      })
      .catch(() => undefined)
  }, [installDir])

  const codeProblem = activationCodeProblem(activationCode)
  const keptHint = secretHint(keptActivationCode)
  const plans = catalog.plans
  const chosen = plans.find(p => p.id === planCode)?.label ?? planCode

  return (
    <div className="pt-8 space-y-7">
      <div>
        <h2 className="text-xl font-mono font-semibold mb-1" style={{ color: '#00d4ff' }}>
          Step 2 — Initial Plan
        </h2>
        <p className="text-sm" style={{ color: 'rgba(255,255,255,0.45)' }}>
          {INCLUDED_IN_EVERY_PLAN} Plans differ by usage limits, and the Canva connector is included
          from Builder up. This is just a starting preference: your trial gets Business Plus limits
          regardless, and you can change plans (or get a free/custom grant) at any time afterward.
        </p>
      </div>

      {/* Plan selection */}
      <div>
        <p className="font-mono text-xs tracking-widest uppercase mb-3" style={{ color: 'rgba(0,212,255,0.5)' }}>
          Select your plan
        </p>
        <div className="grid grid-cols-2 gap-3">
          {plans.map(plan => (
            <button
              key={plan.id}
              onClick={() => onPlanCode(plan.id)}
              className="text-left p-4 rounded-lg border transition-all duration-200"
              style={{
                background: planCode === plan.id ? 'rgba(0,212,255,0.08)' : 'rgba(255,255,255,0.02)',
                borderColor: planCode === plan.id ? 'rgba(0,212,255,0.6)' : 'rgba(255,255,255,0.08)',
                boxShadow: planCode === plan.id ? '0 0 16px rgba(0,212,255,0.1)' : 'none',
              }}
            >
              <div className="flex items-center justify-between mb-1.5">
                <span className="font-mono font-semibold text-sm" style={{ color: planCode === plan.id ? '#00d4ff' : 'rgba(255,255,255,0.8)' }}>
                  {plan.label}
                </span>
                {plan.recommended && (
                  <span className="text-xs font-mono px-1.5 py-0.5 rounded-sm" style={{ background: 'rgba(0,212,255,0.15)', color: '#00d4ff' }}>
                    Recommended
                  </span>
                )}
              </div>
              <p className="text-xs font-mono" style={{ color: 'rgba(0,212,255,0.7)' }}>{plan.price}</p>
              {plan.lines.map(line => (
                <p key={line} className="text-xs mt-0.5" style={{ color: 'rgba(255,255,255,0.35)' }}>{line}</p>
              ))}
            </button>
          ))}
        </div>
        {catalog.addons && <p className="mt-3 text-xs" style={{ color: 'rgba(255,255,255,0.35)' }}>{catalog.addons}</p>}
        <p className="mt-3 text-xs" style={{ color: 'rgba(255,255,255,0.35)' }}>{PRICE_CURRENCY_NOTE}</p>
        <p className="mt-3 text-xs" style={{ color: 'rgba(255,255,255,0.25)' }}>
          {catalog.source === 'catalog'
            ? `Prices from the current price list${catalog.publishedOn ? ` (published ${catalog.publishedOn})` : ''}.`
            : 'Prices as of this installer\'s release: the current price list could not be read just now. The customer portal shows the current prices.'}{' '}
          This choice never binds you to a price.
        </p>
      </div>

      {/* The company's main market */}
      <div>
        <label htmlFor="company-market" className="font-mono text-xs tracking-widest uppercase mb-3 block" style={{ color: 'rgba(0,212,255,0.5)' }}>
          Company's main market
        </label>
        <select
          id="company-market"
          value={companyMarket}
          onChange={e => onCompanyMarket(e.target.value as CompanyMarket)}
          className="w-full px-3 py-2 rounded-md font-mono text-sm"
          style={{ background: 'rgba(0,0,0,0.3)', color: 'rgba(255,255,255,0.85)', border: '1px solid rgba(255,255,255,0.1)' }}
        >
          {COMPANY_MARKETS.map(m => (
            <option key={m.id} value={m.id}>{m.label}</option>
          ))}
        </select>
        <p className="text-xs mt-2" style={{ color: 'rgba(255,255,255,0.35)' }}>
          Some skills are made for one country (for example Israeli tax and payroll) and run only where the market is
          that country. A venture can still have its own market, and you can change this later in Platform Management
          → Localization.
        </p>
      </div>

      {/* Trial period: the product starts a 30-day trial (the only length it offers) on first login. */}
      <div>
        <p className="font-mono text-xs tracking-widest uppercase mb-3" style={{ color: 'rgba(0,212,255,0.5)' }}>
          Trial period
        </p>
        <div className="p-3 rounded-lg border" style={{ background: 'rgba(0,212,255,0.08)', borderColor: 'rgba(0,212,255,0.6)' }}>
          <span className="font-mono text-sm font-semibold" style={{ color: '#00d4ff' }}>30-Day Free Trial</span>
          <p className="text-xs mt-0.5" style={{ color: 'rgba(255,255,255,0.4)' }}>
            Full access, no feature limits, no credit card required. It starts when you first log in.
          </p>
        </div>
      </div>

      {/* Activation code from the customer portal (optional). */}
      <div className="p-4 rounded-lg" style={{ background: 'rgba(255,255,255,0.02)', border: '1px solid rgba(255,255,255,0.07)' }}>
        <label htmlFor="activation-code" className="text-xs font-mono" style={{ color: 'rgba(255,255,255,0.4)' }}>
          Activation code (optional)
        </label>
        <input
          id="activation-code"
          type="text"
          autoComplete="off"
          spellCheck={false}
          value={activationCode}
          placeholder={keptHint || 'XXXXX-XXXXX-XXXXX-XXXXX'}
          onChange={e => onActivationCode(e.target.value)}
          className="mt-2 w-full px-3 py-2 rounded-md font-mono text-sm"
          style={{ background: 'rgba(0,0,0,0.3)', color: 'rgba(255,255,255,0.85)', border: `1px solid ${codeProblem ? 'rgba(255,80,80,0.6)' : 'rgba(255,255,255,0.1)'}` }}
        />
        {codeProblem && (
          <p className="text-xs mt-1" style={{ color: 'rgba(255,80,80,0.75)' }}>{codeProblem}</p>
        )}
        <p className="text-xs mt-2" style={{ color: 'rgba(255,255,255,0.25)' }}>
          Bought a license in the customer portal ({PORTAL_ADDRESS})? Paste its one-time activation code here:
          {brand.name} connects to your subscription when it first starts and keeps its license current by itself. You can
          also enter the code later in Settings → Platform License. Leave it empty to start with the trial.
        </p>
        {keptHint && (
          <p className="text-xs mt-1" style={{ color: 'rgba(255,255,255,0.25)' }}>
            Your settings already hold a code; leave the field empty to keep it, or type - to remove it.
          </p>
        )}
        <p className="text-xs mt-1" style={{ color: 'rgba(255,255,255,0.25)' }}>
          A site without internet uses a signed file instead: after install, paste it in Settings → Platform License.
          The signature is checked against the vendor key this installer already writes to your configuration, and a file
          that does not verify is rejected.
        </p>
        <p className="text-xs mt-1" style={{ color: 'rgba(255,255,255,0.25)' }}>
          Reminders start 14 days before the trial ends (then at 7, 3 and 1 days): in the app, via Telegram, and by
          email when you set up an email provider in step 4.
        </p>
        {machineFingerprint && (
          <p className="text-xs mt-1 break-all" style={{ color: 'rgba(255,255,255,0.25)' }}>
            This installation keeps the machine value of its earlier setup ({machineFingerprint}), so its trial stays as it is.
          </p>
        )}
      </div>

      <div className="flex gap-3 pt-1">
        <button
          onClick={onBack}
          className="px-5 py-2.5 rounded-lg font-mono text-sm transition-colors"
          style={{ background: 'rgba(255,255,255,0.04)', color: 'rgba(255,255,255,0.5)', border: '1px solid rgba(255,255,255,0.1)' }}
        >
          Back
        </button>
        <button
          onClick={onNext}
          disabled={Boolean(codeProblem)}
          className="flex-1 py-2.5 rounded-lg font-mono text-sm font-semibold transition-all"
          style={{ background: 'rgba(0,212,255,0.15)', color: '#00d4ff', border: '1px solid rgba(0,212,255,0.4)', opacity: codeProblem ? 0.5 : 1 }}
        >
          Continue — {chosen} / 30-Day Trial
        </button>
      </div>
    </div>
  )
}
