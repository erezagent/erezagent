// "Prepare this computer" on Windows (src/windowsPrepare.ts). The web installer has no test runner of its own; run
// with the main frontend's Vitest from frontend/:
//   npx vitest run --root ../installer/web_installer/frontend --globals --environment node tests/windowsPrepare.test.ts
import { canPrepare, outcomeText, stageOf } from '../src/windowsPrepare'
import type { WindowsJob, WindowsPlan } from '../src/windowsPrepare'

const PLAN: WindowsPlan = {
  route: 'wsl',
  routeReason: '',
  installed: null,
  pending: false,
  pendingSteps: [],
  distribution: false,
  prepared: false,
  dataLocation: 'C:\\ProgramData\\ErezAgent\\wsl',
  steps: [{ id: 'enable-wsl', text: 'Install WSL 2', done: false }],
  warnings: [],
  refusals: [],
}

function job(kind: 'prepare' | 'finish', exit: number | null, extra: Partial<WindowsJob> = {}): WindowsJob {
  return { kind, running: exit === null, exit_code: exit, lines: [], restart: exit === 3010, reopen: false, ...extra }
}

describe('stageOf', () => {
  it('follows the plan before anything runs', () => {
    expect(stageOf(null, null, false)).toBe('checking')
    expect(stageOf(PLAN, null, false)).toBe('ready')
    expect(stageOf({ ...PLAN, refusals: ['in the way'] }, null, false)).toBe('blocked')
    expect(stageOf({ ...PLAN, distribution: true, prepared: true }, null, false)).toBe('prepared')
  })

  it('follows the administrator step while and after it runs', () => {
    expect(stageOf(PLAN, job('prepare', null), false)).toBe('preparing')
    expect(stageOf(PLAN, job('prepare', 3010), false)).toBe('restart')
    expect(stageOf(PLAN, job('prepare', 1), false)).toBe('prepare_failed')
    expect(stageOf({ ...PLAN, prepared: true }, job('prepare', 0), false)).toBe('prepared')
    expect(stageOf(PLAN, null, true)).toBe('handed_over')
    expect(stageOf(PLAN, job('finish', null), true)).toBe('finishing')
    expect(stageOf(PLAN, job('finish', 0), true)).toBe('done')
    expect(stageOf(PLAN, job('finish', 1), true)).toBe('finish_failed')
  })
})

describe('canPrepare', () => {
  it('waits until a warning has been read, and never goes past a refusal', () => {
    const warned = { ...PLAN, warnings: ['Updating WSL stops everything that runs in WSL now (docker-desktop)'] }
    expect(canPrepare(PLAN, false)).toBe(true)
    expect(canPrepare(warned, false)).toBe(false)
    expect(canPrepare(warned, true)).toBe(true)
    expect(canPrepare({ ...PLAN, refusals: ['x'] }, true)).toBe(false)
    expect(canPrepare({ ...PLAN, route: 'desktop' }, true)).toBe(false)
    expect(canPrepare(null, true)).toBe(false)
  })
})

describe('outcomeText', () => {
  it('says what happens after a restart, and whether the installer opens again by itself', () => {
    expect(outcomeText('restart', job('prepare', 3010, { reopen: true }))).toContain('this installer opens again')
    expect(outcomeText('restart', job('prepare', 3010))).toContain('start this installer again')
  })

  it('names a refused administrator prompt as nothing changed', () => {
    expect(outcomeText('prepare_failed', job('prepare', 1223, { declined: true }))).toContain('nothing was changed')
    expect(outcomeText('prepare_failed', job('prepare', 1))).toContain('PowerShell window')
    expect(outcomeText('done', job('finish', 0))).toContain('starts when Windows starts')
  })
})
