// The session token the installer sends on every /api/ request (src/installerSession.ts). Run with the main
// frontend's Vitest from frontend/:
//   npx vitest run --root ../installer/web_installer/frontend --globals --environment node tests/installerSession.test.ts
import { readToken } from '../src/installerSession'

function memoryStorage(initial: Record<string, string> = {}) {
  const values = { ...initial }
  return {
    getItem: (key: string) => values[key] ?? null,
    setItem: (key: string, value: string) => {
      values[key] = value
    },
    values,
  }
}

describe('readToken', () => {
  it('takes the token from the address fragment and keeps it for the tab', () => {
    const storage = memoryStorage()
    expect(readToken('#token=abc_DEF-123', storage)).toBe('abc_DEF-123')
    expect(Object.values(storage.values)).toEqual(['abc_DEF-123'])
  })

  it('reads the kept token after the address has been cleaned', () => {
    const storage = memoryStorage()
    readToken('#token=kept-token', storage)
    expect(readToken('', storage)).toBe('kept-token')
  })

  it('ignores a fragment that is not a token and an unreadable storage', () => {
    expect(readToken('#step=2', memoryStorage())).toBe('')
    const broken = {
      getItem: () => {
        throw new Error('blocked')
      },
      setItem: () => {
        throw new Error('blocked')
      },
    }
    expect(readToken('', broken)).toBe('')
    expect(readToken('#token=still-works', broken)).toBe('still-works')
  })
})
