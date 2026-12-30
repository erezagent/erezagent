// What the first step tells the owner about Docker and about this computer. Pure functions (no React) so the
// wording and the decisions are tested on their own (tests/preflight.test.ts).
import { brandName } from './brand'

export type HostOs = 'windows' | 'mac' | 'linux'

export interface DockerHelp {
  // Plain sentences, in order.
  lines: string[]
  // The exact command to run, when there is one.
  command?: string
  links: { label: string; url: string }[]
}

// Docker Desktop is the runtime on macOS. On Windows a new installation never reaches this step: the installer prepares
// WSL 2 with its own Docker Engine first (windowsPrepare.ts); this step appears there only for an installation that
// already runs on Docker Desktop (or on Docker Engine installed inside WSL 2 by hand). A Linux server uses Docker
// Engine, which the Linux install script can install from Docker's official repository after asking first.
export const LINUX_INSTALL_DOCKER_COMMAND = 'bash install.sh --install-docker'

export function dockerHelp(os: HostOs, status: 'running' | 'not_running' | 'not_installed'): DockerHelp {
  if (os === 'linux') {
    const lines =
      status === 'not_installed'
        ? [
            `On Linux, ${brandName()} runs on Docker Engine (Docker Desktop is not needed).`,
            `The ${brandName()} Linux install script can install Docker Engine for you from Docker's official repository. ` +
              `It shows what it will install and asks before it changes anything. In the ${brandName()} release folder, run:`,
          ]
        : [
            'Docker Engine is installed but not answering. Start it, then select Re-check:',
          ]
    return {
      lines,
      command: status === 'not_installed' ? LINUX_INSTALL_DOCKER_COMMAND : 'sudo systemctl start docker',
      links: [{ label: 'Install Docker Engine yourself', url: 'https://docs.docker.com/engine/install/' }],
    }
  }
  if (os === 'mac') {
    return {
      lines:
        status === 'not_installed'
          ? ['Install Docker Desktop for Mac, start it once and wait until it says it is running, then select Re-check.']
          : ['Start Docker Desktop and wait until it says it is running, then select Re-check.'],
      links: [{ label: 'Docker Desktop for Mac', url: 'https://docs.docker.com/desktop/setup/install/mac-install/' }],
    }
  }
  // The same words on every edition of Windows (Windows 10, Windows 11, Windows Server 2022 and 2025): an installation
  // that already runs on Docker, on one of two routes.
  return {
    lines:
      status === 'not_installed'
        ? [
            'Docker is not answering on this computer. A new installation does not need it: close this installer and ' +
              `start it again, and it prepares WSL 2 with its own Docker for ${brandName()}. An installation that already runs ` +
              'here uses Docker Desktop with the WSL 2 engine, or Docker Engine installed inside WSL 2.',
            'For that installation, start Docker Desktop (or install it again) and wait until it says it is running, then ' +
              'select Re-check. If it uses Docker Engine inside WSL 2, open that Linux distribution and run the Linux ' +
              'install script there instead.',
          ]
        : [
            'Start Docker Desktop and wait until it says it is running, then select Re-check. ' +
              'If Docker is set to Windows containers, switch it to Linux containers: right-click the Docker Desktop icon and select ' +
              "'Switch to Linux containers'.",
          ],
    links: [
      { label: 'Docker Desktop for Windows', url: 'https://docs.docker.com/desktop/setup/install/windows-install/' },
      { label: 'Docker Engine (inside WSL 2)', url: 'https://docs.docker.com/engine/install/' },
    ],
  }
}

// The install folder holds the configuration; the data lives in Docker's own storage.
export const INSTALL_FOLDER_NOTE =
  "The .env and docker-compose.yml are written here. Your data is kept in Docker's own storage (Docker volumes), not " +
  'in this folder. Backups go to the backups folder here unless you choose another one.'

// GET /api/wizard/preflight
export interface HostReport {
  hardware_problems: string[]
  hardware_warnings: string[]
  hardware_blocking: boolean
  windows_supported: boolean
  windows_message: string
  docker_backend_note: string
  port_problems: string[]
  port_warnings: string[]
  interrupted_upgrade: string
}

// The owner's explicit choices to continue past a stop (support cases).
export interface HostOverrides {
  allowLowHardware: boolean
  allowPortConflicts: boolean
  allowUnsupportedOs: boolean
}

export const NO_OVERRIDES: HostOverrides = { allowLowHardware: false, allowPortConflicts: false, allowUnsupportedOs: false }

export interface HostVerdict {
  // Messages that stop the installation unless the owner chose to continue.
  stops: { kind: 'hardware' | 'ports' | 'windows' | 'upgrade'; text: string }[]
  // Messages that are shown and never stop.
  notes: string[]
  // True when the installation may go on.
  canContinue: boolean
}

export function hostVerdict(report: HostReport | null, overrides: HostOverrides): HostVerdict {
  if (!report) return { stops: [], notes: [], canContinue: true }
  const stops: HostVerdict['stops'] = []
  const notes: string[] = [...report.hardware_warnings, ...report.port_warnings]
  if (report.docker_backend_note) notes.push(report.docker_backend_note)
  if (report.windows_supported && report.windows_message) notes.push(report.windows_message)
  if (report.interrupted_upgrade) stops.push({ kind: 'upgrade', text: report.interrupted_upgrade })
  if (report.hardware_blocking) report.hardware_problems.forEach(text => stops.push({ kind: 'hardware', text }))
  report.port_problems.forEach(text => stops.push({ kind: 'ports', text }))
  if (!report.windows_supported && report.windows_message) stops.push({ kind: 'windows', text: report.windows_message })
  const allowed = (kind: HostVerdict['stops'][number]['kind']) =>
    (kind === 'hardware' && overrides.allowLowHardware) ||
    (kind === 'ports' && overrides.allowPortConflicts) ||
    (kind === 'windows' && overrides.allowUnsupportedOs)
  return { stops, notes, canContinue: stops.every(stop => allowed(stop.kind)) }
}

// The label of the "continue anyway" choice for a kind of stop (an interrupted upgrade has none: it is resolved in
// Upgrade mode).
export function overrideLabel(kind: HostVerdict['stops'][number]['kind']): string | null {
  switch (kind) {
    case 'hardware':
      return `Continue below the minimum memory and CPU (for use with ${brandName()} support only)`
    case 'ports':
      return `Continue although a port is in use (${brandName()} will not start until it is free)`
    case 'windows':
      return 'Continue on this Windows version anyway'
    default:
      return null
  }
}
