// The first step's Docker guidance and computer check (src/preflight.ts). The web installer has no test runner of
// its own; run with the main frontend's Vitest from frontend/:
//   npx vitest run --root ../installer/web_installer/frontend --globals --environment node tests/preflight.test.ts
import {
  dockerHelp,
  hostVerdict,
  INSTALL_FOLDER_NOTE,
  LINUX_INSTALL_DOCKER_COMMAND,
  NO_OVERRIDES,
  overrideLabel,
} from '../src/preflight'
import type { HostReport } from '../src/preflight'

const CLEAN: HostReport = {
  hardware_problems: [],
  hardware_warnings: [],
  hardware_blocking: false,
  windows_supported: true,
  windows_message: '',
  docker_backend_note: '',
  port_problems: [],
  port_warnings: [],
  interrupted_upgrade: '',
}

describe('dockerHelp', () => {
  it('sends a Linux server to Docker Engine and the install script, never to Docker Desktop', () => {
    const help = dockerHelp('linux', 'not_installed')
    expect(help.command).toBe(LINUX_INSTALL_DOCKER_COMMAND)
    expect(LINUX_INSTALL_DOCKER_COMMAND).toBe('bash install.sh --install-docker')
    expect(help.links.map(l => l.url)).toEqual(['https://docs.docker.com/engine/install/'])
    expect(JSON.stringify(help)).not.toContain('Docker Desktop for Linux')
    expect(help.lines.join(' ')).toContain('asks before it changes anything')
  })

  it('tells a stopped Linux Docker how to start it', () => {
    expect(dockerHelp('linux', 'not_running').command).toBe('sudo systemctl start docker')
  })

  it('keeps Docker Desktop for Windows and macOS', () => {
    expect(dockerHelp('windows', 'not_installed').links[0].url).toContain('/desktop/setup/install/windows-install/')
    expect(dockerHelp('mac', 'not_installed').links[0].url).toContain('/desktop/setup/install/mac-install/')
  })

  it('names both Windows routes, the same on every edition, and never calls a Windows Server setup unsupported', () => {
    const missing = dockerHelp('windows', 'not_installed')
    const text = missing.lines.join(' ').toLowerCase()
    expect(missing.lines).toHaveLength(2)
    expect(text).toContain('docker desktop with the wsl 2 engine')
    expect(text).toContain('docker engine installed inside wsl 2')
    expect(text).not.toContain('officially support')
    expect(text).not.toContain('test environment')
    expect(text).not.toContain('not supported')
    // A new installation on Windows never needs Docker Desktop: the installer prepares WSL 2 itself.
    expect(text).toContain('a new installation does not need it')
    expect(text).toContain('prepares wsl 2')
    expect(text).not.toContain('install docker desktop for windows')
    expect(missing.links.map(l => l.url)).toEqual([
      'https://docs.docker.com/desktop/setup/install/windows-install/',
      'https://docs.docker.com/engine/install/',
    ])
  })

  it('tells a stopped Windows Docker how to start it and how to switch to Linux containers', () => {
    const stopped = dockerHelp('windows', 'not_running').lines.join(' ')
    expect(stopped).toContain('Start Docker Desktop')
    expect(stopped).toContain('Switch to Linux containers')
  })
})

describe('INSTALL_FOLDER_NOTE', () => {
  it('does not claim the Docker volumes live in the install folder', () => {
    expect(INSTALL_FOLDER_NOTE).toContain("Docker's own storage")
    expect(INSTALL_FOLDER_NOTE).not.toContain('Docker volumes will be created in this directory')
  })
})

describe('hostVerdict', () => {
  it('lets a clean computer continue', () => {
    expect(hostVerdict(CLEAN, NO_OVERRIDES)).toEqual({ stops: [], notes: [], canContinue: true })
    expect(hostVerdict(null, NO_OVERRIDES).canContinue).toBe(true)
  })

  it('stops below the hardware floor until the owner chooses to continue', () => {
    const report = { ...CLEAN, hardware_problems: ['This computer has 6.0 GB of memory.'], hardware_blocking: true }
    expect(hostVerdict(report, NO_OVERRIDES).canContinue).toBe(false)
    expect(hostVerdict(report, { ...NO_OVERRIDES, allowLowHardware: true }).canContinue).toBe(true)
  })

  it('stops on a port another program holds until the owner chooses to continue', () => {
    const report = { ...CLEAN, port_problems: ['Port 443 is already used by httpd (process 4) on this computer.'] }
    const verdict = hostVerdict(report, NO_OVERRIDES)
    expect(verdict.stops).toEqual([{ kind: 'ports', text: report.port_problems[0] }])
    expect(verdict.canContinue).toBe(false)
    expect(hostVerdict(report, { ...NO_OVERRIDES, allowPortConflicts: true }).canContinue).toBe(true)
  })

  it('stops on a Windows version that is not supported yet, and only notes a supported server', () => {
    const unsupported = { ...CLEAN, windows_supported: false, windows_message: 'Windows Server 2019 is not supported yet.' }
    expect(hostVerdict(unsupported, NO_OVERRIDES).canContinue).toBe(false)
    expect(hostVerdict(unsupported, { ...NO_OVERRIDES, allowUnsupportedOs: true }).canContinue).toBe(true)
    const server = { ...CLEAN, windows_message: 'Windows Server 2022 (supported).' }
    expect(hostVerdict(server, NO_OVERRIDES)).toEqual({ stops: [], notes: [server.windows_message], canContinue: true })
  })

  it('never lets an interrupted upgrade be skipped from this step', () => {
    const report = { ...CLEAN, interrupted_upgrade: 'An earlier upgrade from v4.110.0 to v4.111.0 did not finish.' }
    const all = { allowLowHardware: true, allowPortConflicts: true, allowUnsupportedOs: true }
    expect(hostVerdict(report, all).canContinue).toBe(false)
    expect(overrideLabel('upgrade')).toBeNull()
  })

  it('shows warnings without stopping', () => {
    const report = { ...CLEAN, hardware_warnings: ['16 GB is recommended.'], docker_backend_note: 'Hyper-V engine.' }
    expect(hostVerdict(report, NO_OVERRIDES)).toEqual({
      stops: [],
      notes: ['16 GB is recommended.', 'Hyper-V engine.'],
      canContinue: true,
    })
  })
})
