import { afterEach, describe, expect, it } from 'vitest'
import { brandName, brandShortName, DEFAULT_BRAND, loadBrand, resetBrand, setBrand } from '../src/brand'
import { dockerHelp, overrideLabel } from '../src/preflight'
import { exposeLabel, handoverNote, outcomeText, prepareIntro } from '../src/windowsPrepare'

function answering(body: unknown, ok = true): typeof fetch {
  return (async () => ({ ok, json: async () => body })) as unknown as typeof fetch
}

afterEach(() => resetBrand())

describe('brand', () => {
  it('shows the default name until the server answers', () => {
    expect(brandName()).toBe(DEFAULT_BRAND.name)
    expect(prepareIntro()).toContain(`On Windows, ${DEFAULT_BRAND.name} runs in WSL 2`)
  })

  it('takes the name from /api/wizard/brand', async () => {
    const brand = await loadBrand(answering({ name: 'Acme Operations', short_name: 'Acme' }))
    expect(brand).toEqual({ name: 'Acme Operations', short_name: 'Acme' })
    expect(brandName()).toBe('Acme Operations')
    expect(brandShortName()).toBe('Acme')
  })

  it('keeps the default when the request fails or the answer is not usable', async () => {
    await loadBrand((async () => {
      throw new Error('offline')
    }) as unknown as typeof fetch)
    expect(brandName()).toBe(DEFAULT_BRAND.name)
    resetBrand()
    await loadBrand(answering({}, false))
    expect(brandName()).toBe(DEFAULT_BRAND.name)
    expect(setBrand({ name: '  ', short_name: 'x'.repeat(41) })).toEqual(DEFAULT_BRAND)
  })

  it('uses the name as the short name when none is given', () => {
    expect(setBrand({ name: 'Acme' })).toEqual({ name: 'Acme', short_name: 'Acme' })
  })

  it('asks the server only once', async () => {
    let calls = 0
    const fetcher = (async () => {
      calls += 1
      return { ok: true, json: async () => ({ name: 'Acme' }) }
    }) as unknown as typeof fetch
    await Promise.all([loadBrand(fetcher), loadBrand(fetcher)])
    expect(calls).toBe(1)
  })

  it('puts the brand into the texts of the first step and the Windows preparation', () => {
    setBrand({ name: 'Acme Operations' })
    expect(dockerHelp('linux', 'not_installed').lines.join(' ')).toContain('On Linux, Acme Operations runs on Docker Engine')
    expect(overrideLabel('hardware')).toContain('Acme Operations support only')
    expect(handoverNote()).toContain('Acme Operations starts')
    expect(exposeLabel()).toContain('Reach Acme Operations from other devices')
    expect(outcomeText('done', null)).toBe('Acme Operations runs in WSL on this computer and starts when Windows starts.')
    const texts = [prepareIntro(), handoverNote(), exposeLabel(), ...dockerHelp('windows', 'not_installed').lines]
    expect(texts.join(' ')).not.toContain('ErezAgent')
  })
})
