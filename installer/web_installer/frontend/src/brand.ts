// The product name the installer pages show. A partner package can set it with a brand.env beside the installer
// (BRAND_NAME, BRAND_SHORT_NAME); the installer's server reads that file and answers /api/wizard/brand. Until that
// answer arrives, or when it fails, the default name is shown.
import { useEffect, useState } from 'react'

export interface Brand {
  name: string
  short_name: string
}

export const DEFAULT_BRAND: Brand = { name: 'ErezAgent', short_name: 'ErezAgent' }

let current: Brand = DEFAULT_BRAND
let loading: Promise<Brand> | null = null
const listeners = new Set<(brand: Brand) => void>()

function usable(value: unknown): value is string {
  return typeof value === 'string' && value.trim().length > 0 && value.length <= 40
}

// The name to show now.
export function brandName(): string {
  return current.name
}

export function brandShortName(): string {
  return current.short_name
}

// Sets the brand (from the server's answer) and tells every page that shows it.
export function setBrand(found: Partial<Brand> | null | undefined): Brand {
  const name = usable(found?.name) ? found!.name!.trim() : DEFAULT_BRAND.name
  const short = usable(found?.short_name) ? found!.short_name!.trim() : name
  current = { name, short_name: short }
  if (typeof document !== 'undefined') document.title = `${name} Installer`
  listeners.forEach(listener => listener(current))
  return current
}

// Asks the installer's server once; a failure keeps the default name.
export function loadBrand(fetcher: typeof fetch = fetch): Promise<Brand> {
  if (!loading) {
    loading = fetcher('/api/wizard/brand')
      .then(response => (response.ok ? (response.json() as Promise<Partial<Brand>>) : null))
      .catch(() => null)
      .then(found => setBrand(found))
  }
  return loading
}

// For tests: forget the brand and the request.
export function resetBrand(): void {
  current = DEFAULT_BRAND
  loading = null
  listeners.clear()
}

// The brand for a page: re-renders when the server's answer arrives.
export function useBrand(): Brand {
  const [brand, setState] = useState<Brand>(current)
  useEffect(() => {
    listeners.add(setState)
    setState(current)
    return () => {
      listeners.delete(setState)
    }
  }, [])
  return brand
}
