# wsl-resume.ps1 -- the Windows installation on WSL 2 continues after a restart of Windows.
#
# Turning on WSL in Windows needs a restart. Before it, the installer writes what it has done and what it was asked
# (setup-state.json in %ProgramData%\ErezAgent, a folder only administrators can change; never a password or a key)
# together with the License Agreement acceptance given before the restart (version, fingerprint, time, name, channel),
# and registers a one-time task "ErezAgent setup" that opens an administrator window at this account's next sign-in
# and continues the installation there (with -NonInteractive when the first run had it). The continued run reads the
# acceptance back before the agreement would be asked, so it is not asked again, and removes the task first, so it
# runs only once.
#
# Why a scheduled task and not a RunOnce entry: a RunOnce entry starts the program without administrator rights, so it
# would have to ask Windows for them again (a second prompt that is easy to miss after a restart). A task "at sign-in"
# with the highest rights of the same account starts elevated, in the person's own session where the window can be
# seen, and needs no password: it runs only while that account is signed in. Task Scheduler reports a task it could not
# create only when asked to stop on errors, so the task is read back after it is registered.
#
# Read-WslSetupState / Write-WslSetupState / Remove-WslSetupState
#   the state file: @{ version; releaseDir; scriptPath; installerVersion; account; options; eulaAcceptance; completed;
#   updated }
# Register-WslResumeTask -ScriptPath <install.ps1> -WorkingDirectory <folder> [-NonInteractive <bool>]
#   returns "" or a sentence why not
# Unregister-WslResumeTask
#
# $script:ErezAgentProgramData, $script:ResumeTaskRegistrar, $script:ResumeTaskReader and $script:ResumeTaskRemover are
# replaced by tests.

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

if ($null -eq (Get-Variable -Name ErezAgentProgramData -Scope Script -ErrorAction SilentlyContinue) -or -not $script:ErezAgentProgramData) {
    $script:ErezAgentProgramData = if ($env:ProgramData) { Join-Path $env:ProgramData "ErezAgent" } else { "" }
}
$script:WslResumeTaskName = "ErezAgent setup"
$script:WslSetupStateVersion = 1

function Get-WslSetupStatePath {
    return (Join-Path $script:ErezAgentProgramData "setup-state.json")
}

# Text written as UTF-8 without a byte-order mark, through a temporary file so a reader never sees half a file.
function Write-ErezAgentTextFile {
    param([Parameter(Mandatory = $true)][string]$Path, [Parameter(Mandatory = $true)][AllowEmptyString()][string]$Text)

    $folder = Split-Path -Parent $Path
    if ($folder -and -not (Test-Path -LiteralPath $folder -PathType Container)) { $null = New-Item -ItemType Directory -Force -Path $folder }
    $temporary = "$Path.tmp-$PID"
    [System.IO.File]::WriteAllText($temporary, $Text, (New-Object System.Text.UTF8Encoding($false)))
    try {
        if (Test-Path -LiteralPath $Path -PathType Leaf) {
            [System.IO.File]::Replace($temporary, $Path, [NullString]::Value)
        } else {
            [System.IO.File]::Move($temporary, $Path)
        }
    } catch {
        # No temporary file is left behind next to the record when it cannot be put in place.
        Remove-Item -LiteralPath $temporary -Force -ErrorAction SilentlyContinue
        throw
    }
}

# The state of an installation that is waiting to continue, or $null (none, or a file this installer cannot read).
function Read-WslSetupState {
    $path = Get-WslSetupStatePath
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $null }
    try {
        $state = ConvertFrom-Json ([System.IO.File]::ReadAllText($path))
    } catch {
        return $null
    }
    if ($null -eq $state -or [int]$state.version -ne $script:WslSetupStateVersion) { return $null }
    return $state
}

function Write-WslSetupState {
    param([Parameter(Mandatory = $true)]$State)

    $State.updated = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    Write-ErezAgentTextFile -Path (Get-WslSetupStatePath) -Text (ConvertTo-Json -InputObject $State -Depth 5)
}

function Remove-WslSetupState {
    $path = Get-WslSetupStatePath
    if (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path -Force }
}

# The PowerShell that runs this script: the continued installation uses the same one.
function Get-CurrentPowerShellPath {
    try {
        $path = (Get-Process -Id $PID -ErrorAction Stop).Path
        if ($path) { return [string]$path }
    } catch { }
    return (Join-Path $PSHOME "powershell.exe")
}

$script:ResumeTaskRegistrar = {
    param([string]$TaskName, [string]$Program, [string]$Arguments, [string]$WorkingDirectory, [string]$Account)
    $action = New-ScheduledTaskAction -Execute $Program -Argument $Arguments -WorkingDirectory $WorkingDirectory
    $trigger = New-ScheduledTaskTrigger -AtLogOn -User $Account
    $principal = New-ScheduledTaskPrincipal -UserId $Account -LogonType Interactive -RunLevel Highest
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -StartWhenAvailable
    $null = Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description "Continues the $($script:BrandName) installation once after a restart, then removes itself." -Force -ErrorAction Stop
}

$script:ResumeTaskReader = {
    param([string]$TaskName)
    $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    return ($null -ne $task)
}

$script:ResumeTaskRemover = {
    param([string]$TaskName)
    $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($null -ne $task) { Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction Stop }
}

# Registers the task and reads it back. Returns "" when it is there, otherwise one sentence for the person.
function Register-WslResumeTask {
    param(
        [Parameter(Mandatory = $true)][string]$ScriptPath,
        [Parameter(Mandatory = $true)][string]$WorkingDirectory,
        [bool]$NonInteractive = $false
    )

    $account = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
    $program = Get-CurrentPowerShellPath
    $arguments = "-NoProfile -ExecutionPolicy Bypass -File " + (ConvertTo-NativeArgument $ScriptPath) + " -ContinueSetup -InNewWindow"
    if ($NonInteractive) { $arguments += " -NonInteractive" }
    try {
        & $script:ResumeTaskRegistrar $script:WslResumeTaskName $program $arguments $WorkingDirectory $account
    } catch {
        return "Windows did not create the task that continues the installation after the restart ($($_.Exception.Message))."
    }
    if (-not (& $script:ResumeTaskReader $script:WslResumeTaskName)) {
        return "Windows did not create the task that continues the installation after the restart."
    }
    return ""
}

function Unregister-WslResumeTask {
    try {
        & $script:ResumeTaskRemover $script:WslResumeTaskName
    } catch {
        Write-Warn "The task '$($script:WslResumeTaskName)' could not be removed ($($_.Exception.Message)). Remove it in Task Scheduler."
    }
}
