// The installer opens the browser at an address that carries this run's token after the "#" (a browser never sends
// the part after "#" to a server). The page keeps the token for its tab, removes it from the address bar, and sends it
// as the X-Installer-Token header on every request to /api/, so another program or user on this computer cannot drive
// the installer. Static files need no token.

const STORAGE_KEY = 'erezagent-installer-token'
const HEADER = 'X-Installer-Token'
const FRAGMENT_PATTERN = /(?:^#|&)token=([A-Za-z0-9_-]+)/

export function readToken(hash: string, storage: Pick<Storage, 'getItem' | 'setItem'> | null): string {
  const found = FRAGMENT_PATTERN.exec(hash)
  if (found) {
    try {
      storage?.setItem(STORAGE_KEY, found[1])
    } catch {
      // A browser that refuses storage still works for this page load: the token stays in memory below.
    }
    return found[1]
  }
  try {
    return storage?.getItem(STORAGE_KEY) ?? ''
  } catch {
    return ''
  }
}

function isApiRequest(url: string): boolean {
  const base = window.location.origin
  try {
    const parsed = new URL(url, base)
    return parsed.origin === base && parsed.pathname.startsWith('/api/')
  } catch {
    return false
  }
}

export function installSession(): void {
  let storage: Storage | null = null
  try {
    storage = window.sessionStorage
  } catch {
    storage = null
  }
  const token = readToken(window.location.hash, storage)
  if (FRAGMENT_PATTERN.test(window.location.hash)) {
    window.history.replaceState(null, '', window.location.pathname + window.location.search)
  }
  const original = window.fetch.bind(window)
  window.fetch = (input: RequestInfo | URL, init?: RequestInit): Promise<Response> => {
    const url = input instanceof Request ? input.url : String(input)
    if (!token || !isApiRequest(url)) return original(input, init)
    const headers = new Headers(init?.headers ?? (input instanceof Request ? input.headers : undefined))
    headers.set(HEADER, token)
    return original(input, { ...init, headers })
  }
}
