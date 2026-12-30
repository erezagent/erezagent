import { describe, expect, it } from 'vitest'
import { acceptanceFields, acceptanceReady, acceptedName, DEFAULT_EULA_URL, eulaUrlFor, loadLegal, NO_ACCEPTANCE } from '../src/legal'

function answering(body: unknown, ok = true): typeof fetch {
  return (async () => ({ ok, json: async () => body })) as unknown as typeof fetch
}

describe('License Agreement box', () => {
  it('cleans the name the way the server writes it to .env', () => {
    expect(acceptedName('  Dana   "Cohen" $HOME #1 `x` \\ \'q\'  ')).toBe('Dana "Cohen" $HOME #1 `x` \\ \'q\'')
    expect(acceptedName('a'.repeat(200))).toHaveLength(120)
  })

  it('keeps quotes and every printable character of real names', () => {
    expect(acceptedName('בע"מ')).toBe('בע"מ')
    expect(acceptedName("O'Brien")).toBe("O'Brien")
    expect(acceptedName('ACME "Ltd" O\'Brien $x `id` back\\slash #1 a=b')).toBe('ACME "Ltd" O\'Brien $x `id` back\\slash #1 a=b')
    expect(acceptedName('  شركة   الأمل  ')).toBe('شركة الأمل')
  })

  it('drops invisible, control and separator characters and joins whitespace', () => {
    expect(acceptedName('Dana\u2028Levi\u2029x\u0085y')).toBe('DanaLevixy')
    expect(acceptedName('\u202eDana\u200b \u200fLevi\ufeff')).toBe('Dana Levi')
    expect(acceptedName('a\ue000b\u0000c\u007fd')).toBe('abcd')
    expect(acceptedName('  Dana \t\u00a0\u3000 Levi  ')).toBe('Dana Levi')
    expect(acceptedName('\ud800x')).toBe('x')
  })

  it('cuts at 120 code points and never splits a surrogate pair', () => {
    const cut = acceptedName('\u{1F600}'.repeat(130))
    expect(Array.from(cut)).toHaveLength(120)
    expect(cut).toBe('\u{1F600}'.repeat(120))
    expect(acceptedName('a' + '\u{1F600}'.repeat(130)).endsWith('\u{1F600}')).toBe(true)
    expect(acceptedName('a'.repeat(119) + ' bcd')).toBe('a'.repeat(119))
  })

  it('links the agreement pinned to its version', () => {
    expect(eulaUrlFor('2026-12-27')).toBe('https://erezagent.com/docs/eula/2026-12-27/')
    expect(eulaUrlFor('')).toBe(DEFAULT_EULA_URL)
  })

  it('is ready only when ticked, named and the version is known', () => {
    expect(acceptanceReady(NO_ACCEPTANCE)).toBe(false)
    expect(acceptanceReady({ accepted: true, name: 'Dana', version: '' })).toBe(false)
    expect(acceptanceReady({ accepted: true, name: ' \u200b\t ', version: '2026-12-27' })).toBe(false)
    expect(acceptanceReady({ accepted: false, name: 'Dana', version: '2026-12-27' })).toBe(false)
    expect(acceptanceReady({ accepted: true, name: 'Dana', version: '2026-12-27' })).toBe(true)
  })

  it('sends the three fields the launch and the recovery check', () => {
    expect(acceptanceFields({ accepted: true, name: ' Dana  Cohen ', version: '2026-12-27' })).toEqual({
      accept_eula: true,
      eula_version: '2026-12-27',
      accepted_by: 'Dana Cohen',
    })
  })

  it('reads the version and address from the server, and keeps the public address when the answer fails', async () => {
    expect(await loadLegal(answering({ eula_version: '2026-12-27', eula_url: 'https://erezagent.com/docs/eula/2026-12-27/' }))).toEqual({
      eula_version: '2026-12-27',
      eula_url: 'https://erezagent.com/docs/eula/2026-12-27/',
    })
    expect(await loadLegal(answering({}, false))).toEqual({ eula_version: '', eula_url: DEFAULT_EULA_URL })
    expect(await loadLegal(answering({ eula_version: '2026-12-27', eula_url: 'javascript:alert(1)' }))).toEqual({
      eula_version: '2026-12-27',
      eula_url: 'https://erezagent.com/docs/eula/2026-12-27/',
    })
  })
})
