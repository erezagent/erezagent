import { useEffect, useRef, useState } from 'react'
import type { Answers } from '../envAnswers'
import { Card, BottomBar, NextButton, BackButton, Spinner } from './DockerStep'
import { useBrand } from '../brand'

interface Props {
  envContent: string
  // The text was edited by hand: it is not rebuilt from the answers unless the person asks.
  envEdited: boolean
  // An existing .env is kept: the settings that change are listed instead of the whole file.
  keepMode: boolean
  installDir: string
  answers: Answers
  onEnvChange: (c: string) => void
  onRebuild: () => void
  onNext: () => void
  onBack: () => void
}

// What the installer would change in the kept file (POST /api/wizard/env-preview).
interface Preview {
  changes: Array<{ key: string; action: 'set' | 'cleared' | 'derived' }>
  added_defaults: number
  notes: string[]
  errors: string[]
}

const ACTION_TEXT: Record<string, string> = {
  set: 'changed',
  cleared: 'removed',
  derived: 'recomputed from your answers',
}

export default function EnvPreviewStep({
  envContent, envEdited, keepMode, installDir, answers, onEnvChange, onRebuild, onNext, onBack,
}: Props) {
  const brand = useBrand()
  const textareaRef = useRef<HTMLTextAreaElement>(null)
  const [preview, setPreview] = useState<Preview | null>(null)
  const [previewError, setPreviewError] = useState('')
  // Show what the .env will actually contain: the textarea is editable.
  const trialType = /^TRIAL_TYPE=(\S*)/m.exec(envContent)?.[1] || 'trial_30'

  useEffect(() => {
    if (!keepMode) return
    let cancelled = false
    setPreview(null)
    setPreviewError('')
    fetch('/api/wizard/env-preview', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ install_dir: installDir, answers: answers.values, secret_answers: answers.secrets }),
    })
      .then(async resp => {
        if (!resp.ok) {
          const body: { detail?: string } = await resp.json().catch(() => ({}))
          throw new Error(body.detail ?? 'The settings could not be checked.')
        }
        return (await resp.json()) as Preview
      })
      .then(data => {
        if (!cancelled) setPreview(data)
      })
      .catch((e: unknown) => {
        if (!cancelled) setPreviewError(e instanceof Error ? e.message : 'The settings could not be checked.')
      })
    return () => {
      cancelled = true
    }
    // The answers are plain data rebuilt on every render: key the request on their content.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [keepMode, installDir, JSON.stringify(answers)])

  function download() {
    const blob = new Blob([envContent], { type: 'text/plain' })
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = '.env'
    a.click()
    URL.revokeObjectURL(url)
  }

  if (keepMode) {
    const blocked = Boolean(previewError) || (preview?.errors.length ?? 0) > 0
    return (
      <Card
        title="Step 5 — Configuration Preview"
        subtitle="Your existing .env is kept. These are the settings your answers would change."
      >
        <div className="space-y-4">
          {!preview && !previewError && (
            <div className="flex items-center gap-2 text-xs font-mono" style={{ color: 'rgba(0,212,255,0.5)' }}>
              <Spinner size="sm" /> Checking your answers against the file...
            </div>
          )}
          {previewError && <p className="text-xs" style={{ color: '#ff6b6b' }}>{previewError}</p>}
          {preview && preview.errors.length > 0 && (
            <div className="rounded-lg p-3 space-y-1" style={{ background: 'rgba(255,107,107,0.08)', border: '1px solid rgba(255,107,107,0.3)' }}>
              {preview.errors.map(line => (
                <p key={line} className="text-xs" style={{ color: '#ff6b6b' }}>{line}</p>
              ))}
              <p className="text-xs" style={{ color: 'rgba(255,255,255,0.5)' }}>Go back and correct the answer. Nothing was written.</p>
            </div>
          )}
          {preview && preview.errors.length === 0 && (
            <div className="space-y-3">
              {preview.changes.length === 0 ? (
                <p className="text-sm" style={{ color: 'rgba(255,255,255,0.6)' }}>
                  None of your answers differ from the file, so no existing setting changes.
                </p>
              ) : (
                <div className="rounded-lg p-3 space-y-1" style={{ background: 'rgba(0,212,255,0.05)', border: '1px solid rgba(0,212,255,0.15)' }}>
                  <p className="text-xs" style={{ color: 'rgba(255,255,255,0.6)' }}>
                    {preview.changes.length} setting{preview.changes.length === 1 ? '' : 's'} will change. A copy of the
                    file is saved first.
                  </p>
                  {preview.changes.map(change => (
                    <p key={change.key} className="font-mono text-xs" style={{ color: 'rgba(0,212,255,0.8)' }}>
                      {change.key}
                      <span style={{ color: 'rgba(255,255,255,0.35)' }}> — {ACTION_TEXT[change.action] ?? change.action}</span>
                    </p>
                  ))}
                </div>
              )}
              {preview.notes.map(note => (
                <p key={note} className="text-xs" style={{ color: '#ffb800' }}>{note}</p>
              ))}
              <p className="text-xs" style={{ color: 'rgba(255,255,255,0.4)' }}>
                {preview.added_defaults > 0
                  ? `${preview.added_defaults} setting${preview.added_defaults === 1 ? '' : 's'} this version of ${brand.name} uses and the file does not have yet will be added with their default values. `
                  : ''}
                Every other line, your comments and the order of the file stay as they are. Your passwords and keys are
                not changed or shown.
              </p>
            </div>
          )}
        </div>

        <BottomBar>
          <BackButton onClick={onBack} />
          <NextButton onClick={onNext} disabled={blocked || !preview} label="Continue →" />
        </BottomBar>
      </Card>
    )
  }

  return (
    <Card
      title="Step 5 — Configuration Preview"
      subtitle="Review your .env file before launch. You can edit it directly below."
    >
      <div className="space-y-4">
        {/* Env file editor */}
        <div className="space-y-1.5">
          <div className="flex items-center justify-between">
            <label className="font-mono text-xs tracking-wide" style={{ color: 'rgba(255,255,255,0.45)' }}>
              .env file
            </label>
            <div className="flex gap-2">
              {envEdited && (
                <button
                  onClick={onRebuild}
                  className="font-mono text-xs px-3 py-1 rounded-sm transition-all"
                  style={{ border: '1px solid rgba(255,184,0,0.3)', color: '#ffb800' }}
                >
                  Rebuild from my answers
                </button>
              )}
              <button
                onClick={download}
                className="font-mono text-xs px-3 py-1 rounded-sm transition-all"
                style={{ border: '1px solid rgba(0,212,255,0.2)', color: 'rgba(0,212,255,0.7)' }}
              >
                Download
              </button>
            </div>
          </div>
          <textarea
            ref={textareaRef}
            value={envContent}
            onChange={e => onEnvChange(e.target.value)}
            rows={14}
            spellCheck={false}
            className="w-full px-3 py-3 rounded-lg font-mono text-xs outline-hidden resize-none"
            style={{
              background: 'rgba(0,0,0,0.4)',
              border: '1px solid rgba(0,212,255,0.1)',
              color: 'rgba(255,255,255,0.75)',
              lineHeight: '1.6',
            }}
          />
          {envEdited && (
            <p className="text-xs" style={{ color: '#ffb800' }}>
              You edited this text by hand. It is kept as you wrote it: answers you change on earlier screens are not
              added to it unless you press Rebuild from my answers (which discards your edits).
            </p>
          )}
        </div>

        <div
          className="rounded-sm p-3 text-xs"
          style={{ background: 'rgba(0,212,255,0.05)', border: '1px solid rgba(0,212,255,0.1)' }}
        >
          <span style={{ color: 'rgba(0,212,255,0.7)' }}>TRIAL_TYPE={trialType}</span>
          <span className="ml-2" style={{ color: 'rgba(255,255,255,0.3)' }}>
            — Your trial starts when you first log in to {brand.name}. A purchased license can be installed any
            time from Settings → Platform License.
          </span>
        </div>
      </div>

      <BottomBar>
        <BackButton onClick={onBack} />
        <NextButton onClick={onNext} label="Launch →" />
      </BottomBar>
    </Card>
  )
}
