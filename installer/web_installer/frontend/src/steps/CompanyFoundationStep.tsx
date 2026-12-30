/**
 * CompanyFoundationStep — Step 8 of the installer wizard.
 *
 * Runs AFTER the health check passes (SuccessStep is step 8).
 * This step is step 8 (index 7 in the 8-step array).
 *
 * Collects Company Constitution + Active Mission and hands them to the installer, which sends them to the
 * installed ErezAgent itself (POST /api/wizard/company-foundation): the installer reads the port and the API key
 * from the installation's own .env, so this works the same for a new file and for a kept one. A problem is
 * shown as a calm message and never stops a finished installation.
 *
 * Multi-business note: this seeds the FIRST tenant's foundation.
 * Additional businesses (tenants) set their own foundation through
 * the Company Foundation page in the main app.
 *
 * The step can be skipped — the user can set up foundation later
 * from the Company Foundation page in the main app.
 */

import { useState } from 'react'
import type { FoundationData } from '../types'
import { useBrand, brandName } from '../brand'

interface Props {
  foundation: FoundationData
  installDir: string
  onUpdate: (data: Partial<FoundationData>) => void
  onNext: () => void
  onBack: () => void
}

type SeedStatus = 'idle' | 'seeding' | 'done' | 'skipped' | 'error'

// The installer's answer: ok is false when ErezAgent could not be reached or refused the values.
interface SeedAnswer {
  ok: boolean
  seeded: boolean
  message: string
}

const CARD: React.CSSProperties = {
  background: 'rgba(255,255,255,0.03)',
  border: '1px solid rgba(255,255,255,0.08)',
  borderRadius: '12px',
  padding: '20px',
  marginBottom: '16px',
}

const INPUT: React.CSSProperties = {
  width: '100%',
  background: 'rgba(0,0,0,0.3)',
  border: '1px solid rgba(255,255,255,0.1)',
  borderRadius: '8px',
  padding: '8px 12px',
  color: '#fff',
  fontSize: '13px',
  outline: 'none',
  boxSizing: 'border-box',
}

const TEXTAREA: React.CSSProperties = {
  ...INPUT,
  resize: 'vertical',
  fontFamily: 'inherit',
}

const LABEL: React.CSSProperties = {
  display: 'block',
  fontSize: '11px',
  color: 'rgba(255,255,255,0.45)',
  marginBottom: '6px',
  fontFamily: 'monospace',
  textTransform: 'uppercase',
  letterSpacing: '0.04em',
}

function Field({
  label,
  value,
  onChange,
  rows,
  placeholder,
}: {
  label: string
  value: string
  onChange: (v: string) => void
  rows?: number
  placeholder?: string
}) {
  return (
    <div style={{ marginBottom: '14px' }}>
      <label style={LABEL}>{label}</label>
      {rows ? (
        <textarea
          rows={rows}
          style={TEXTAREA}
          value={value}
          placeholder={placeholder}
          onChange={e => onChange(e.target.value)}
        />
      ) : (
        <input
          type="text"
          style={INPUT}
          value={value}
          placeholder={placeholder}
          onChange={e => onChange(e.target.value)}
        />
      )}
    </div>
  )
}

export default function CompanyFoundationStep({ foundation, installDir, onUpdate, onNext, onBack }: Props) {
  const brand = useBrand()
  const [status, setStatus] = useState<SeedStatus>('idle')
  const [error, setError] = useState<string | null>(null)
  // The installer's message when the foundation was accepted but nothing needed saving (one exists already).
  const [doneMessage, setDoneMessage] = useState<string>('')
  const [section, setSection] = useState<'constitution' | 'mission'>('constitution')

  const handleSeed = async () => {
    setStatus('seeding')
    setError(null)
    try {
      const payload = {
        constitution: {
          company_name: foundation.company_name,
          company_identity: foundation.company_identity,
          tagline: foundation.tagline,
          long_term_vision: foundation.long_term_vision,
          target_market: foundation.target_market,
          value_proposition: foundation.value_proposition,
          business_model: foundation.business_model,
          core_values: foundation.core_values.filter(Boolean),
          non_negotiables: foundation.non_negotiables.filter(Boolean),
        },
        mission: {
          headline: foundation.mission_headline,
          context: foundation.mission_context,
          primary_metric: foundation.mission_primary_metric,
          target_value: foundation.mission_target_value,
          deadline: foundation.mission_deadline || undefined,
          key_results: foundation.mission_key_results.filter(Boolean),
        },
      }

      const res = await fetch('/api/wizard/company-foundation', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ install_dir: installDir, ...payload }),
      })
      if (!res.ok) throw new Error(`The installer could not send the Company Foundation to ${brandName()}.`)
      const answer = (await res.json()) as SeedAnswer
      if (!answer.ok) {
        setError(answer.message)
        setStatus('error')
        return
      }
      setDoneMessage(answer.seeded ? '' : answer.message)
      setStatus('done')
    } catch (e) {
      setError(e instanceof Error ? e.message : 'The Company Foundation could not be sent.')
      setStatus('error')
    }
  }

  const handleSkip = () => {
    onUpdate({ skipped: true })
    setStatus('skipped')
  }

  if (status === 'done' || status === 'skipped') {
    return (
      <div style={{ textAlign: 'center', padding: '40px 0' }}>
        <div style={{ fontSize: '48px', marginBottom: '16px' }}>
          {status === 'done' ? '🏛️' : '⏭️'}
        </div>
        <h2 style={{ color: '#fff', fontSize: '20px', marginBottom: '8px', fontWeight: 600 }}>
          {status === 'done' ? 'Company Foundation Set!' : 'Foundation skipped'}
        </h2>
        <p style={{ color: 'rgba(255,255,255,0.5)', fontSize: '14px', maxWidth: '400px', margin: '0 auto 32px' }}>
          {status === 'done'
            ? doneMessage || 'Your Constitution and Mission are now active. The Executive Board will use them in every deliberation.'
            : 'You can set up your Company Foundation later from the Company Foundation page in the main app.'}
        </p>
        <button
          onClick={onNext}
          style={{
            padding: '10px 28px',
            background: 'linear-gradient(135deg, #00d4ff22, #7c3aed22)',
            border: '1px solid rgba(0,212,255,0.4)',
            borderRadius: '8px',
            color: '#00d4ff',
            fontSize: '14px',
            cursor: 'pointer',
            fontFamily: 'monospace',
          }}
        >
          Complete Installation →
        </button>
      </div>
    )
  }

  return (
    <div>
      <h2 style={{ color: '#fff', fontSize: '20px', marginBottom: '6px', fontWeight: 600 }}>
        Company Foundation
      </h2>
      <p style={{ color: 'rgba(255,255,255,0.5)', fontSize: '14px', marginBottom: '24px', lineHeight: 1.6 }}>
        Set your Company Constitution and Active Mission. These are injected into every Executive
        Board deliberation so the AI always knows who you are and what you're trying to achieve.
      </p>

      <div style={{
        background: 'rgba(0,212,255,0.05)',
        border: '1px solid rgba(0,212,255,0.2)',
        borderRadius: '10px',
        padding: '12px 16px',
        marginBottom: '20px',
        fontSize: '13px',
        color: 'rgba(0,212,255,0.8)',
        lineHeight: 1.6,
      }}>
        <strong>Multi-business note:</strong> This seeds the foundation for your first
        business/tenant. If you run multiple businesses, each one sets its own Constitution and
        Mission from the Company Foundation page inside the app.
      </div>

      {/* Section tabs */}
      <div style={{ display: 'flex', gap: '8px', marginBottom: '20px' }}>
        {(['constitution', 'mission'] as const).map(s => (
          <button
            key={s}
            onClick={() => setSection(s)}
            style={{
              padding: '6px 18px',
              border: `1px solid ${section === s ? 'rgba(0,212,255,0.5)' : 'rgba(255,255,255,0.1)'}`,
              borderRadius: '6px',
              background: section === s ? 'rgba(0,212,255,0.1)' : 'transparent',
              color: section === s ? '#00d4ff' : 'rgba(255,255,255,0.4)',
              fontSize: '13px',
              cursor: 'pointer',
              fontFamily: 'monospace',
              textTransform: 'capitalize',
            }}
          >
            {s === 'constitution' ? '🏛️ Constitution' : '🎯 Mission'}
          </button>
        ))}
      </div>

      {section === 'constitution' && (
        <div style={CARD}>
          <Field
            label="Company Name"
            value={foundation.company_name}
            onChange={v => onUpdate({ company_name: v })}
            placeholder={brand.name}
          />
          <Field
            label="Company Identity (one sentence — appears first in every board deliberation)"
            value={foundation.company_identity}
            onChange={v => onUpdate({ company_identity: v })}
            rows={2}
            placeholder={`${brand.name} is an AI Company Operating System that enables organizations to think, decide, execute, learn, and grow through coordinated artificial intelligence.`}
          />
          <Field
            label="Tagline"
            value={foundation.tagline}
            onChange={v => onUpdate({ tagline: v })}
            placeholder="The AI Company Operating System"
          />
          <Field
            label="Long-Term Vision"
            value={foundation.long_term_vision}
            onChange={v => onUpdate({ long_term_vision: v })}
            rows={2}
            placeholder="To build the world's most intelligent AI Company Operating System..."
          />
          <Field
            label="Target Market"
            value={foundation.target_market}
            onChange={v => onUpdate({ target_market: v })}
            placeholder="Solo founders, startups, SMBs..."
          />
          <Field
            label="Value Proposition"
            value={foundation.value_proposition}
            onChange={v => onUpdate({ value_proposition: v })}
            rows={2}
          />
          <Field
            label="Business Model"
            value={foundation.business_model}
            onChange={v => onUpdate({ business_model: v })}
            placeholder="SaaS subscription + usage-based AI costs"
          />
          <Field
            label="Core Values (one per line)"
            value={foundation.core_values.join('\n')}
            onChange={v => onUpdate({ core_values: v.split('\n') })}
            rows={4}
            placeholder={'Truth Before Confidence\nContinuous Learning\nCustomer Success'}
          />
          <Field
            label="Non-Negotiables (one per line — the board must never violate these)"
            value={foundation.non_negotiables.join('\n')}
            onChange={v => onUpdate({ non_negotiables: v.split('\n') })}
            rows={4}
            placeholder={'Never execute high-risk actions without approval\nNever expose customer data across tenant boundaries'}
          />
        </div>
      )}

      {section === 'mission' && (
        <div style={CARD}>
          <Field
            label="Mission Headline"
            value={foundation.mission_headline}
            onChange={v => onUpdate({ mission_headline: v })}
            placeholder="Reach $60k ARR by end of Q3 2026"
          />
          <Field
            label="Context"
            value={foundation.mission_context}
            onChange={v => onUpdate({ mission_context: v })}
            rows={3}
            placeholder="Why this mission matters and what success looks like..."
          />
          <Field
            label="Primary Metric"
            value={foundation.mission_primary_metric}
            onChange={v => onUpdate({ mission_primary_metric: v })}
            placeholder="ARR"
          />
          <Field
            label="Target Value"
            value={foundation.mission_target_value}
            onChange={v => onUpdate({ mission_target_value: v })}
            placeholder="$60,000"
          />
          <Field
            label="Deadline (YYYY-MM-DD)"
            value={foundation.mission_deadline}
            onChange={v => onUpdate({ mission_deadline: v })}
            placeholder="2026-09-30"
          />
          <Field
            label="Key Results (one per line)"
            value={foundation.mission_key_results.join('\n')}
            onChange={v => onUpdate({ mission_key_results: v.split('\n') })}
            rows={4}
            placeholder={'10 paying customers at $500/month\nConversion rate ≥ 15%'}
          />
        </div>
      )}

      {error && (
        <div style={{
          color: '#f87171',
          background: 'rgba(239,68,68,0.1)',
          border: '1px solid rgba(239,68,68,0.3)',
          borderRadius: '8px',
          padding: '10px 14px',
          fontSize: '13px',
          marginBottom: '16px',
        }}>
          {error}
        </div>
      )}

      <div style={{ display: 'flex', gap: '12px', marginTop: '8px' }}>
        <button
          onClick={goBack}
          disabled={status === 'seeding'}
          style={{
            padding: '10px 20px',
            border: '1px solid rgba(255,255,255,0.1)',
            borderRadius: '8px',
            background: 'transparent',
            color: 'rgba(255,255,255,0.5)',
            fontSize: '13px',
            cursor: 'pointer',
          }}
        >
          ← Back
        </button>
        <button
          onClick={handleSeed}
          disabled={status === 'seeding' || !foundation.company_name || !foundation.mission_headline}
          style={{
            flex: 1,
            padding: '10px 20px',
            background: 'linear-gradient(135deg, rgba(0,212,255,0.15), rgba(124,58,237,0.15))',
            border: '1px solid rgba(0,212,255,0.4)',
            borderRadius: '8px',
            color: '#00d4ff',
            fontSize: '13px',
            cursor: 'pointer',
            fontFamily: 'monospace',
            opacity: (status === 'seeding' || !foundation.company_name || !foundation.mission_headline) ? 0.5 : 1,
          }}
        >
          {status === 'seeding' ? '⏳ Saving Foundation...' : '🏛️ Save Foundation & Complete'}
        </button>
        <button
          onClick={handleSkip}
          disabled={status === 'seeding'}
          style={{
            padding: '10px 16px',
            border: '1px solid rgba(255,255,255,0.08)',
            borderRadius: '8px',
            background: 'transparent',
            color: 'rgba(255,255,255,0.3)',
            fontSize: '12px',
            cursor: 'pointer',
          }}
        >
          {status === 'error' ? 'Finish without it' : 'Skip'}
        </button>
      </div>

      <p style={{ color: 'rgba(255,255,255,0.2)', fontSize: '11px', marginTop: '12px', textAlign: 'center' }}>
        Minimum required: Company Name + Mission Headline. All other fields improve board quality.
      </p>
    </div>
  )

  function goBack() {
    onBack()
  }
}
