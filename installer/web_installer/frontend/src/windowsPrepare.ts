// On Windows ErezAgent runs inside WSL 2. Before the usual questions, this installer prepares the computer with the
// same scripts as install.ps1 (an administrator window the person can read), then opens the installer that runs
// inside WSL, and at the end sets ErezAgent to start with Windows. The decisions and the wording are here, so they
// are tested on their own (tests/windowsPrepare.test.ts); the screen is steps/WindowsPrepareStep.tsx.
import { brandName } from './brand'

export interface WindowsPlanStep {
  id: string
  text: string
  done: boolean
}

export interface WindowsPlan {
  route: 'wsl' | 'desktop'
  routeReason: string
  installed: { version: string; account: string } | null
  pending: boolean
  pendingSteps: string[]
  distribution: boolean
  prepared: boolean
  dataLocation: string
  steps: WindowsPlanStep[]
  warnings: string[]
  refusals: string[]
}

export interface WindowsJob {
  kind: '' | 'prepare' | 'finish'
  running: boolean
  exit_code: number | null
  lines: string[]
  restart: boolean
  declined?: boolean
  reopen: boolean
  log?: string
}

export interface LinuxInstallerStatus {
  open: boolean
  running: boolean
  api: boolean
  url?: string
}

export interface InstallerDefaults {
  install_dir: string
  inside_wsl: boolean
  windows_route: 'none' | 'wsl' | 'desktop'
  windows_route_reason: string
  env_file_beside: string
}

export const FALLBACK_DEFAULTS: InstallerDefaults = {
  install_dir: '',
  inside_wsl: false,
  windows_route: 'none',
  windows_route_reason: '',
  env_file_beside: '',
}

export type Stage =
  | 'checking'
  | 'blocked'
  | 'ready'
  | 'preparing'
  | 'restart'
  | 'prepare_failed'
  | 'prepared'
  | 'handed_over'
  | 'finishing'
  | 'finish_failed'
  | 'done'

// Where the person is: from the plan, the last administrator step and whether the installer inside WSL is open.
export function stageOf(plan: WindowsPlan | null, job: WindowsJob | null, handedOver: boolean): Stage {
  if (job?.kind === 'finish') {
    if (job.running) return 'finishing'
    return job.exit_code === 0 ? 'done' : 'finish_failed'
  }
  if (job?.kind === 'prepare') {
    if (job.running) return 'preparing'
    if (job.exit_code === 3010) return 'restart'
    if (job.exit_code !== 0) return 'prepare_failed'
  }
  if (handedOver) return 'handed_over'
  if (!plan) return 'checking'
  if (plan.refusals.length > 0) return 'blocked'
  if (plan.prepared) return 'prepared'
  return 'ready'
}

// The plan may go ahead only when nothing is in the way, and a warning has been read.
export function canPrepare(plan: WindowsPlan | null, warningsRead: boolean): boolean {
  if (!plan || plan.refusals.length > 0 || plan.route !== 'wsl') return false
  return plan.warnings.length === 0 || warningsRead
}

export function prepareIntro(): string {
  return (
    `On Windows, ${brandName()} runs in WSL 2, the Linux that is part of Windows. Docker Desktop is not needed. ` +
    'This installer first prepares this computer, then continues with the usual questions.'
  )
}

export const PREPARE_WINDOW_NOTE =
  'Windows asks for administrator rights, then the preparation runs in a PowerShell window you can watch. ' +
  'Its progress is also shown here.'

export const ENV_FILE_NOTE =
  'Do you have a .env settings file, from an earlier installation or prepared for this one? Enter its full path to ' +
  'start from its settings. A copy is used; the file itself is not changed. For a new installation, anything the ' +
  'file leaves out is filled in, with new passwords and keys where needed.'

export function dataLocationNote(): string {
  return `Where ${brandName()} keeps its data on this computer. Choose a folder on a drive with at least 60 GB free.`
}

export function outcomeText(stage: Stage, job: WindowsJob | null): string {
  switch (stage) {
    case 'restart':
      return (
        'Windows must restart to finish turning on WSL 2. Answer the question in the PowerShell window, or restart ' +
        'when you are ready. After you sign in again, the preparation continues by itself in a new window' +
        (job?.reopen ? ' and this installer opens again.' : '. Then start this installer again.')
      )
    case 'prepare_failed':
      if (job?.declined) {
        return 'Windows did not give administrator rights, so nothing was changed. Select Prepare this computer again and allow the change when Windows asks.'
      }
      return 'The preparation stopped. The PowerShell window stays open until you press Enter: read what it says, fix it, then select Check again.'
    case 'finish_failed':
      if (job?.declined) {
        return 'Windows did not give administrator rights, so starting with Windows is not set up yet. Select Finish again and allow the change when Windows asks.'
      }
      return 'Starting with Windows could not be set up. Read the messages in the PowerShell window, then select Finish again.'
    case 'done':
      return `${brandName()} runs in WSL on this computer and starts when Windows starts.`
    default:
      return ''
  }
}

export const PENDING_NOTE =
  'An earlier preparation of this computer has not finished. After a restart it continues by itself in its own ' +
  'window. When that window says this computer is prepared, select Check again. You can also continue it here.'

export function handoverNote(): string {
  return (
    `The installer continues in a new browser tab, where you answer the usual questions and ${brandName()} starts. ` +
    `Keep this tab open: when ${brandName()} is running, come back here and select Finish to set it to start with Windows.`
  )
}

export function exposeLabel(): string {
  return `Reach ${brandName()} from other devices on your network (the phone app, other computers)`
}

export const HOST_COMMANDS_NOTE =
  'To see its status later, open PowerShell as administrator and run: & "$env:ProgramData\\ErezAgent\\bin\\erezagent-host.ps1" status'
