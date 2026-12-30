# ErezAgent -- Windows Installer
# Run in PowerShell as administrator (a normal window asks Windows for administrator rights and continues in a new one):
#   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#   .\install.ps1
#
# On Windows, ErezAgent runs inside WSL 2: this script turns on WSL, creates a Linux distribution named "ErezAgent",
# installs Docker Engine in it and runs install.sh there, in this window (the same questions as on Linux). Docker
# Desktop is not needed. Turning on WSL can need one restart of Windows; the installation then continues by itself in a
# new window after you sign in.
#   .\install.ps1 -DataLocation D:\ErezAgent   # where the distribution's disk is kept (default %ProgramData%\ErezAgent\wsl)
#   .\install.ps1 -EnvFile C:\saved\.env       # start from a .env, an earlier installation's or one prepared for this one (also used when a .env is
#                                               # next to this script); a copy is used, the file itself is never changed
#   .\install.ps1 -PrepareOnly                  # prepare WSL and the distribution with Docker Engine, then stop
#                                               # (with -EnvFile a copy of that .env is placed in the distribution too)
#   .\install.ps1 -NoExpose                     # do not make ErezAgent reachable from other devices on the network
#                                               # (asked in the window otherwise; unattended the default is to make it reachable)
#   .\install.ps1 -RestartWhenNeeded            # unattended: restart Windows by itself when turning on WSL needs it
#   .\install.ps1 -WithAndroid   # also download the Android build image (about 4 GB download, 11 GB disk)
#   .\install.ps1 -Force         # continue although the free-disk check says there is not enough room
#   .\install.ps1 -Recover       # rebuild an existing environment on this machine from a recovery point
#                                # (-NonInteractive -Yes -Point <id> -Resume -UseInstallerVersion -KeepWork -ReplaceExistingVolumes;
#                                #  the unattended EREZAGENT_RECOVER_* variables are passed into the distribution)
#   .\install.ps1 -Upgrade       # ErezAgent is already installed: run upgrade.ps1 to this release
#   .\install.ps1 -Reconfigure   # review settings and restart, on an installation that already exists: asks the same
#                                # questions as "Keep my settings and review them" (Enter keeps a value; the previous
#                                # file is saved as .env.backup-<time>), then applies the answers with
#                                # docker compose up -d. Nothing is downloaded or reinstalled. Inside WSL this is
#                                # install.sh --reconfigure in the distribution, in this window
#   .\install.ps1 -SkipHardwareCheck        # continue below 8 GB memory / 4 CPU cores (ErezAgent support only;
#                                           # the 60 GB disk floor is overridden by -Force)
#   .\install.ps1 -SkipPortCheck            # continue although a port ErezAgent publishes is used by another program
#   .\install.ps1 -AllowUnsupportedWindows  # continue on a Windows version that is not supported yet
#   .\install.ps1 -ContinueUpgrade | -RollbackUpgrade
#                                # an earlier upgrade did not finish: continue it, or roll it back
#                                # (asked in the window when neither is given; required with -NonInteractive)
#   -NonInteractive -Yes         # unattended: ask nothing and agree to the changes
#   .\install.ps1 -AcceptEula -AcceptedBy "<name>"   # unattended: accept the License Agreement
#                                           # (https://erezagent.com/docs/eula/) for the person or company named. Without
#                                           # it, an installation or a recovery asks "Type yes to accept" before anything
#                                           # is changed, and a run with no one to ask stops with exit 2, changing nothing
#   .\install.ps1 -ActivationCode <code>   # a one-time code from the customer portal: written to .env as
#                                           # LICENSE_ACTIVATION_CODE (never shown or logged; handed into WSL through
#                                           # the environment, never on a command line). ErezAgent connects to the
#                                           # subscription when it first starts. Not kept over a restart of Windows.
# Exit codes: 0 done, 1 stopped with a message (nothing more was changed), 3010 Windows must restart first (the
# installation continues after the next sign-in), any other code is the one install.sh ended with.
#
# An installation that already runs on Docker Desktop keeps it: running this script in its folder reviews its settings
# as before, and upgrade.ps1 upgrades it in place. A new installation is not made next to it: remove it first (keep its
# .env and pass it with -EnvFile). ErezAgent support can keep the earlier way of installing on Docker Desktop.
#
# Requirements: Windows 10 22H2, Windows 11, or Windows Server 2022/2025 on an x64 (Intel or AMD) processor with
# virtualization turned on (in a virtual machine: nested virtualization); PowerShell 5.1+. At least 8 GB of memory
# (16 GB recommended), 4 processor cores and 60 GB free on the drive that holds ErezAgent's data. All of this is
# checked first, before anything is changed.

param(
    [ValidateSet("starter","builder","agency","business","business_plus","enterprise")]
    [string]$DeployProfile = "",
    [switch]$Upgrade,
    [switch]$Reconfigure,
    [switch]$SkipHardwareCheck,
    [switch]$SkipPortCheck,
    [switch]$AllowUnsupportedWindows,
    [switch]$ContinueUpgrade,
    [switch]$RollbackUpgrade,
    [switch]$WithAndroid,
    [switch]$Force,
    [switch]$Recover,
    [switch]$NonInteractive,
    [switch]$Yes,
    [string]$Point = "",
    [switch]$Resume,
    [switch]$UseInstallerVersion,
    [switch]$KeepWork,
    [switch]$ReplaceExistingVolumes,
    [string]$DataLocation = "",
    [string]$EnvFile = "",
    [switch]$PrepareOnly,
    [switch]$NoExpose,
    [switch]$RestartWhenNeeded,
    [string]$ActivationCode = "",
    [switch]$AcceptEula,
    [string]$AcceptedBy = "",
    # Used by the installer itself: -ContinueSetup continues a confirmed installation (after a restart; the License
    # Agreement acceptance comes from the saved setup state), -InNewWindow waits for Enter before the window it opened
    # closes, -AcceptedChannel and -AcceptedAt carry the acceptance of the first window into the administrator window
    # it opens (refused without -ContinueSetup or -InNewWindow, and when the time is not within the last day).
    [switch]$ContinueSetup,
    [switch]$InNewWindow,
    [string]$AcceptedChannel = "",
    [string]$AcceptedAt = ""
)

$ErrorActionPreference = "Stop"

# An option this script does not know (for example the Linux spelling --force) stops it instead of being ignored.
. "$PSScriptRoot\lib\unknown-arguments.ps1"
Assert-NoUnknownArguments -Arguments $args -Bound $PSBoundParameters -ScriptPath $PSCommandPath

# `cd` / Set-Location moves PowerShell's location only. .NET file calls resolve a relative path against the process
# directory, which in an administrator window stays C:\Windows\System32, so it is kept equal to this script's location
# (and set again after every change of location).
function Sync-ProcessDirectory {
    $here = (Get-Location -PSProvider FileSystem).ProviderPath
    if ($here) { [Environment]::CurrentDirectory = $here }
}
Sync-ProcessDirectory

# Real bug found live (reported directly by the user): the banner below
# used to hardcode a version string in the script text itself, and drifted
# stale for many releases (last correct at v3.81.2) because it isn't part
# of any file this project's own release checklist tracks. Reads the real
# VERSION file next to this script instead -- same fix install.sh already
# had (it reads VERSION dynamically), just missing here.
$erezagentVersion = "latest"
$versionFile = Join-Path $PSScriptRoot "VERSION"
if (Test-Path $versionFile) {
    $erezagentVersion = (Get-Content $versionFile -Raw).Trim()
}

# Real gap found live, repeatedly: $erezagentVersion above reads an
# EXTERNAL file next to this script -- if a customer's copy of this exact
# install.ps1 FILE is stale (an old download, a partial file-transfer that
# only refreshed some files) while VERSION happens to be current, the
# banner below confidently prints the current product version while
# running old script logic, with zero visible signal anything is wrong.
# upgrade.ps1 has had a hardcoded, manually-bumped-every-release
# $InstallerScriptVersion for exactly this reason (it can only ever say
# what THIS file was shipped with, unlike a value read from elsewhere) --
# install.ps1 never had the same safety net. Bump on every release that
# touches this file, same as upgrade.ps1 -- part of the standard
# version-bump sweep.
$InstallerScriptVersion = "5.1.0"

# -- Colours --------------------------------------------------------------------
function Write-Ok   { param($m) Write-Host "  [OK]  $m" -ForegroundColor Green }
function Write-Warn { param($m) Write-Host "  [!]   $m" -ForegroundColor Yellow }
function Write-Fail { param($m) Write-Host "  [ERR] $m" -ForegroundColor Red }
function Write-Info { param($m) Write-Host "  [->]  $m" -ForegroundColor Cyan }
# The product name the messages show: brand.env beside the installer, or the release folder (lib\brand.ps1).
if (Test-Path -LiteralPath "$PSScriptRoot\lib\brand.ps1" -PathType Leaf) { . "$PSScriptRoot\lib\brand.ps1" }
else { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
function Write-Hr   { Write-Host ("-" * 60) -ForegroundColor DarkGray }

# -- Legacy volume migration (safety net) ----------------------------------------
# The 3 docker-compose.yml variants across this repo have historically declared
# 5 observability volumes under two different naming conventions (e.g.
# "caddydata" vs "caddy_data"). No current install/upgrade path rewrites an
# existing customer's docker-compose.yml, so this is inert today -- but if that
# ever changes, this makes sure nobody's data is silently orphaned: if a volume
# under the OLD name exists but the NEW (currently-declared) name doesn't yet,
# the data is copied across before "docker compose up -d" attaches to what
# would otherwise be an empty new volume. Never deletes the old volume, never
# touches an already-existing new volume, never blocks the install.
$LegacyVolumePairs = @(
    @{ RootStyle = "caddydata";       BundledStyle = "caddy_data";     Service = "caddy" }
    @{ RootStyle = "caddyconfig";     BundledStyle = "caddy_config";   Service = "caddy" }
    @{ RootStyle = "prometheus_data"; BundledStyle = "prometheusdata"; Service = "prometheus" }
    @{ RootStyle = "grafana_data";    BundledStyle = "grafanadata";    Service = "grafana" }
    @{ RootStyle = "loki_data";       BundledStyle = "lokidata";       Service = "loki" }
)

function Test-DockerVolumeExists {
    param([string]$Name)
    $ErrorActionPreference = "Continue"
    docker volume inspect $Name 2>$null | Out-Null
    $exists = ($LASTEXITCODE -eq 0)
    $ErrorActionPreference = "Stop"
    return $exists
}

function Copy-LegacyDataVolumes {
    param([string]$ComposeFile = "docker-compose.yml")

    if (-not (Test-Path $ComposeFile)) { return }

    try {
        $ErrorActionPreference = "Continue"
        $configOutput = docker compose -f $ComposeFile config 2>$null
        $configExit = $LASTEXITCODE
        $ErrorActionPreference = "Stop"

        $configText = ($configOutput -join "`n")
        if ($configExit -ne 0 -or $configText -notmatch '(?m)^name:\s*(\S+)') {
            Write-Warn "Could not resolve Docker Compose project name -- skipping legacy volume check."
            return
        }
        $project = $Matches[1]

        $composeText = Get-Content -Raw $ComposeFile

        foreach ($pair in $LegacyVolumePairs) {
            $rootStyle = $pair.RootStyle
            $bundledStyle = $pair.BundledStyle

            if ($composeText -match "(?m)^  $([regex]::Escape($rootStyle)):") {
                $newShort = $rootStyle
                $oldShort = $bundledStyle
            } elseif ($composeText -match "(?m)^  $([regex]::Escape($bundledStyle)):") {
                $newShort = $bundledStyle
                $oldShort = $rootStyle
            } else {
                continue
            }

            $oldFull = "${project}_${oldShort}"
            $newFull = "${project}_${newShort}"

            if (-not (Test-DockerVolumeExists $oldFull)) { continue }

            if (Test-DockerVolumeExists $newFull) {
                Write-Info "Legacy volume $oldFull present (already migrated to $newFull), safe to ignore."
                continue
            }

            # Real gap found live on a customer upgrade (same fix applied to
            # upgrade.ps1 / migrate-volumes.sh): if this volume's owning
            # service is already running against the legacy volume (a repair
            # install over an existing deployment), a raw volume-to-volume
            # copy of its still-open data -- grafana's single-file SQLite DB
            # in particular -- can copy a torn, inconsistent snapshot, which
            # then crash-loops once the container is recreated onto the
            # corrupted new volume. Stopping the owning service first makes
            # this copy safe; the `docker compose up -d` right after this
            # function returns brings it back up on the migrated volume.
            $ErrorActionPreference = "Continue"
            docker compose -f $ComposeFile stop $pair.Service 2>$null | Out-Null
            $ErrorActionPreference = "Stop"

            Write-Info "Migrating legacy volume $oldFull -> $newFull..."
            $ErrorActionPreference = "Continue"
            docker run --rm -v "${oldFull}:/from:ro" -v "${newFull}:/to" alpine:3.20 sh -c "cp -a /from/. /to/" 2>$null | Out-Null
            $migrateExit = $LASTEXITCODE
            $ErrorActionPreference = "Stop"

            if ($migrateExit -eq 0) {
                Write-Info "Migrated $oldFull -> $newFull."
            } else {
                Write-Warn "Could not migrate $oldFull -> $newFull (non-fatal, continuing). Data remains safe in $oldFull."
            }
        }
    } catch {
        $ErrorActionPreference = "Stop"
        Write-Warn "Legacy volume check failed unexpectedly (non-fatal, continuing): $_"
    }
}

# -- Secret generator -----------------------------------------------------------
function New-Secret {
    param([int]$Length = 32)
    $bytes = New-Object byte[] $Length
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $b64 = [Convert]::ToBase64String($bytes) -replace "[+/=]", "x"
    return $b64.Substring(0, [Math]::Min($Length, $b64.Length))
}

# A Fernet key is URL-safe base64 of exactly 32 random bytes (44 characters,
# padded with "="). New-Secret's alphanumeric output is NOT a valid Fernet key:
# the API refuses to start with it.
function New-FernetKey {
    $bytes = New-Object byte[] 32
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    return ([Convert]::ToBase64String($bytes)).Replace("+", "-").Replace("/", "_")
}

function New-AlphaSecret {
    param([int]$Length = 32)
    $chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
    $bytes = New-Object byte[] $Length
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    return -join ($bytes | ForEach-Object { $chars[$_ % $chars.Length] })
}

# -- .env permission hardening ---------------------------------------------------
# .env holds 30+ plaintext secrets (DB/Redis passwords, JWT signing key,
# CREDENTIAL_ENCRYPTION_KEY -- which is also what encrypts connector
# credentials and mfa_secret at rest -- LLM provider keys, connector OAuth
# secrets). By default it inherits its parent directory's permissions, which
# on a shared or internet-facing box is a real exposure. This breaks
# inheritance and grants Full Control to exactly three principals: the
# current user, BUILTIN\Administrators, and NT AUTHORITY\SYSTEM (SYSTEM is
# included so a future auto-start scheduled task isn't locked out). Never
# throws -- a failure here is a warning, not a reason to abort setup.
function Protect-EnvFile {
    param([Parameter(Mandatory = $true)][string]$Path, [switch]$Quiet)

    if (-not (Test-Path $Path)) { return }

    try {
        $acl = Get-Acl $Path
        $acl.SetAccessRuleProtection($true, $false)
        foreach ($rule in @($acl.Access)) {
            $acl.RemoveAccessRule($rule) | Out-Null
        }
        $currentUser = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
        foreach ($principal in @($currentUser, "BUILTIN\Administrators", "NT AUTHORITY\SYSTEM")) {
            $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
                $principal, "FullControl", "Allow"
            )
            $acl.AddAccessRule($rule)
        }
        Set-Acl -Path $Path -AclObject $acl
        if (-not $Quiet) {
            Write-Ok "Restricted $Path permissions to the current user, Administrators, and SYSTEM."
        }
    } catch {
        Write-Warn "Could not fully harden permissions on $Path -- $($_.Exception.Message)"
    }
}

# Copies an .env that is about to be replaced to a timestamped file next to it
# (restricted to the same three principals) and returns the backup path. A new
# CREDENTIAL_ENCRYPTION_KEY makes every credential stored under the old one
# unreadable, so the old file must stay recoverable. Returns "" when there was
# nothing to back up or the copy failed.
function Backup-ExistingEnvFile {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path $Path)) { return "" }
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backup = "$Path.backup-$stamp"
    $suffix = 1
    while (Test-Path $backup) { $backup = "$Path.backup-$stamp-$suffix"; $suffix++ }
    try {
        New-Item -ItemType File -Path $backup -Force | Out-Null
        Protect-EnvFile -Path $backup -Quiet
        Copy-Item -LiteralPath $Path -Destination $backup -Force
        return $backup
    } catch {
        Write-Warn "Could not back up $Path -- $($_.Exception.Message)"
        return ""
    }
}

# Reads a secret (an API key, a token) without echoing it to the terminal.
# Falls back to a plain prompt when the host cannot hide input.
function Read-SecretHost {
    param([Parameter(Mandatory = $true)][string]$Prompt)

    try {
        $secure = Read-Host $Prompt -AsSecureString
        return [System.Net.NetworkCredential]::new("", $secure).Password
    } catch {
        return (Read-Host $Prompt)
    }
}

# -- Banner ---------------------------------------------------------------------
Clear-Host
Write-Host ""
Write-Host "  =====================================================================" -ForegroundColor Cyan
Write-Host "                    E R E Z A G E N T  v$erezagentVersion" -ForegroundColor Cyan
Write-Host "  =====================================================================" -ForegroundColor Cyan
Write-Host "  AI Company Operating System -- Windows Installer" -ForegroundColor White
Write-Host "  https://erezagent.com" -ForegroundColor DarkGray
Write-Host "  Installer script version: v$InstallerScriptVersion" -ForegroundColor DarkGray
Write-Host ""

# -- ErezAgent in WSL 2 (lib\wsl-setup.ps1) ------------------------------------
# A new installation, -Recover and -PrepareOnly run inside WSL 2; so does a run on a computer where ErezAgent is
# already installed there. Only an installation that already runs on Docker Desktop in this folder (or the support
# setting for Docker Desktop) continues below, as before.
# upgrade.ps1 is next to this script in the installer folder, and in installer\ when this script is the one at the top
# of the downloaded release.
$script:UpgradeScript = Join-Path $PSScriptRoot "upgrade.ps1"
if (-not (Test-Path -LiteralPath $script:UpgradeScript -PathType Leaf)) { $script:UpgradeScript = Join-Path $PSScriptRoot "installer\upgrade.ps1" }
. "$PSScriptRoot\lib\wsl-setup.ps1"
# The one-time activation code from the customer portal, checked before anything is changed.
$script:InstallActivationCode = ""
if ($ActivationCode) {
    . "$PSScriptRoot\lib\ensure-env-keys.ps1"
    if ($Recover -or $PrepareOnly -or $Upgrade) {
        Write-Host "  [ERR] -ActivationCode is used with an installation only, not with -Recover, -PrepareOnly or -Upgrade. Enter the code in Settings > Platform License instead." -ForegroundColor Red
        Write-Host "  [->]  Nothing was changed." -ForegroundColor Cyan
        exit 1
    }
    $script:InstallActivationCode = ConvertTo-ActivationCode -Text $ActivationCode
    if (-not $script:InstallActivationCode) {
        Write-Host "  [ERR] The activation code is not in the form the customer portal shows (letters, digits and dashes, for example 7KQ2M-9X4TD-HB3RW-0PZ6C). Copy it again from the portal." -ForegroundColor Red
        Write-Host "  [->]  Nothing was changed." -ForegroundColor Cyan
        exit 1
    }
}
# The plan list shown by a new installation and by the review of a kept .env.
function Write-PlanMenu {
    Write-Host ""
    Write-Host "  Every plan includes the personal assistant, My Day, reminders, your own mail," -ForegroundColor DarkGray
    Write-Host "  calendar and Drive, the phone app, Telegram and voice. Plans differ by usage" -ForegroundColor DarkGray
    Write-Host "  limits, and the Canva connector is included from Builder up. This is just a" -ForegroundColor DarkGray
    Write-Host "  starting preference: your trial gets Business Plus limits regardless, and you" -ForegroundColor DarkGray
    Write-Host "  can change plans (or get a free/custom grant) at any time afterward." -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  1) Starter        - `$49/mo   - 1 business, 5 projects, 3 users" -ForegroundColor Green
    Write-Host "                                  5 routines, 5 browser tasks a month, 3 MCP servers" -ForegroundColor DarkGray
    Write-Host "  2) Builder        - `$149/mo  - 3 businesses, 20 projects, 8 users" -ForegroundColor Cyan
    Write-Host "                                  20 routines, 60 browser tasks a month, 10 MCP servers, Canva" -ForegroundColor DarkGray
    Write-Host "  3) Agency         - `$399/mo  - 5 businesses, 50 projects, 15 users, 5 client workspaces" -ForegroundColor Cyan
    Write-Host "                                  75 routines, 200 browser tasks a month, 30 MCP servers, Canva" -ForegroundColor DarkGray
    Write-Host "  4) Business       - `$799/mo  - 10 businesses, 100 projects, 25 users, 15 client workspaces" -ForegroundColor Cyan
    Write-Host "                                  200 routines, 600 browser tasks a month, unlimited MCP servers, Canva" -ForegroundColor DarkGray
    Write-Host "  5) Business Plus  - `$1499/mo - 25 businesses, 250 projects, 50 users, 40 client workspaces" -ForegroundColor Cyan
    Write-Host "                                  unlimited routines, browser tasks and MCP servers, Canva" -ForegroundColor DarkGray
    Write-Host "  6) Enterprise     - Custom    - unlimited, negotiated terms" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Add-ons: +10 routines (`$19/mo), +50 browser tasks a month (`$39/mo)." -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  Prices are in US dollars. Customers in Israel see the price in shekels with VAT at checkout." -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  Prices above are current as of this installer's own release -- if you've" -ForegroundColor DarkGray
    Write-Host "  changed pricing since via Platform Licenses, check Settings -> Plan & Billing" -ForegroundColor DarkGray
    Write-Host "  after install for what's actually live; this choice never binds you to a price." -ForegroundColor DarkGray
    Write-Host ""
}

# -- -Reconfigure: review settings and restart, on an installation that already exists ----------------------------
# Only the review questions run (lib\env-questions.ps1; the previous .env is saved as .env.backup-<time> when a value
# changes), then the answers are applied with "docker compose up -d", which creates again the containers whose
# settings changed. Nothing is downloaded, no check of this computer runs and nothing is reinstalled. An installation
# inside WSL is handed to install.sh --reconfigure there, the way upgrade.ps1 hands an upgrade over
# (lib\wsl-handover.ps1); an installation on Docker Desktop is reviewed here, in its folder.
if ($Reconfigure) {
    $reconfigureAlone = @("Upgrade", "Recover", "PrepareOnly", "EnvFile", "DataLocation", "ActivationCode", "NonInteractive", "ContinueUpgrade", "RollbackUpgrade", "ContinueSetup", "WithAndroid", "Force", "Point", "Resume")
    foreach ($name in $reconfigureAlone) {
        if ($PSBoundParameters.ContainsKey($name) -and [bool]$PSBoundParameters[$name]) {
            Write-Fail "-Reconfigure is used on its own, not with -${name}: it reviews the settings of an installation that already exists and restarts it."
            Write-Info "Nothing was changed."
            exit 1
        }
    }
    . "$PSScriptRoot\lib\wsl-handover.ps1"
    $reconfigureExit = Invoke-WslReconfigure
    if ($null -ne $reconfigureExit) { exit $reconfigureExit }

    if (-not (Test-Path -LiteralPath ".env" -PathType Leaf) -or -not (Test-Path -LiteralPath "docker-compose.yml" -PathType Leaf)) {
        Write-Warn "No $($script:BrandName) installation was found on this computer or in $PWD, so there are no settings to review. Nothing was changed."
        Write-Host "  What to do:"
        Write-Host "    1. If $($script:BrandName) is installed in another folder (it holds .env and docker-compose.yml), open"
        Write-Host "       PowerShell in that folder and run:  .\installer\install.ps1 -Reconfigure"
        Write-Host "    2. To install $($script:BrandName) on this computer instead, run:  .\install.ps1"
        exit 1
    }
    if (-not (Test-InteractiveSession -NonInteractive $false)) {
        Write-Fail "-Reconfigure asks questions, so it needs a window a person can answer in. Nothing was changed. (After editing .env by hand, apply it with: docker compose up -d)"
        exit 1
    }
    . "$PSScriptRoot\lib\upgrade-marker.ps1"
    . "$PSScriptRoot\lib\host-preflight.ps1"
    . "$PSScriptRoot\lib\docker-prereq.ps1"
    . "$PSScriptRoot\lib\compose-health.ps1"
    . "$PSScriptRoot\lib\compose-project.ps1"
    . "$PSScriptRoot\lib\env-questions.ps1"
    if (-not (Test-DockerReady)) {
        Write-Fail $script:DockerPreflightMessage
        Write-Info "Nothing was changed."
        exit 1
    }
    # An upgrade that did not finish comes first: its settings and images are between two versions.
    if ($null -ne (Read-UpgradeMarker)) {
        Write-Fail "An earlier upgrade of this installation did not finish. Finish it first (.\installer\install.ps1 -ContinueUpgrade, or -RollbackUpgrade to undo it), then review your settings."
        Write-Info "Nothing was changed."
        exit 1
    }

    Write-Host "Review settings and restart" -ForegroundColor White
    Write-Hr
    Write-Info "Passwords and keys the installer generated are never asked and never replaced."
    $script:EqPlanPreset = $DeployProfile
    Invoke-EnvReview
    Write-Host ""
    Write-Info "Applying your settings (docker compose up -d)..."
    $ErrorActionPreference = "Continue"
    docker compose up -d
    $reconfigureUpCode = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    if ($reconfigureUpCode -ne 0) {
        Write-ApiStartProblem
        Write-Fail "The services could not be started with these settings. Your previous settings file is the newest .env.backup-<date and time> in this folder: to go back, copy it over .env and run: docker compose up -d   To see why: docker compose logs api"
        exit 1
    }
    $reconfigureApiPort = Get-ConfiguredPort -EnvFile ".env" -Key "API_PORT" -Default 8000
    $reconfigureWebPort = Get-ConfiguredPort -EnvFile ".env" -Key "FRONTEND_PORT" -Default 3000
    Write-Info "Waiting for $($script:BrandName) to answer (up to 5 minutes)..."
    $reconfigureAnswered = $false
    for ($i = 0; $i -lt 60 -and -not $reconfigureAnswered; $i++) {
        try {
            $health = Invoke-WebRequest -Uri "http://localhost:$reconfigureApiPort/api/health" -UseBasicParsing -TimeoutSec 5
            if ($health.StatusCode -eq 200) { $reconfigureAnswered = $true }
        } catch {
            $reconfigureAnswered = $false
        }
        if (-not $reconfigureAnswered) { Start-Sleep -Seconds 5 }
    }
    if (-not $reconfigureAnswered) {
        Write-ApiStartProblem
        Write-Warn "Your settings were saved and the services were started, but $($script:BrandName) did not answer within 5 minutes."
        Write-Warn "It may still be starting: wait a few minutes and open http://localhost:$reconfigureWebPort. To see why: docker compose logs api"
        exit 1
    }
    Write-Host ""
    Write-Ok "Your settings are applied and $($script:BrandName) is running."
    Write-Host "  Open: http://localhost:$reconfigureWebPort"
    Write-Host "  AI keys, the e-mail service and voice can also be set in the app by the administrator, under Settings."
    exit 0
}

$wslOnly = [bool]($Recover -or $PrepareOnly -or $EnvFile -or $DataLocation -or $ContinueSetup)
$windowsRoute = Get-WindowsInstallRoute -ReleaseDir $PWD.ProviderPath -Upgrade ([bool]$Upgrade) -MarkerFlag ([bool]($ContinueUpgrade -or $RollbackUpgrade)) -WslOnly $wslOnly
if ($windowsRoute -eq "wsl-upgrade") {
    & $script:UpgradeScript $erezagentVersion
    exit $LASTEXITCODE
}
# -- The License Agreement (lib\legal-acceptance.ps1) ----------------------------
# Accepted before an installation or a recovery changes anything; an upgrade, a finished or rolled-back upgrade and
# -PrepareOnly (which prepares Windows and installs nothing of the product) are not asked.
. "$PSScriptRoot\lib\legal-acceptance.ps1"
$script:LegalAcceptance = $null
if (-not ($Upgrade -or $ContinueUpgrade -or $RollbackUpgrade -or $PrepareOnly)) {
    # An installation that continues after a restart of Windows: the acceptance given before the restart, and
    # -NonInteractive of the first run, come from its setup state (lib\wsl-setup.ps1 Read-WslContinuedSetup).
    $legalSaved = $null
    $legalNonInteractive = [bool]$NonInteractive
    if ($ContinueSetup -and $windowsRoute -eq "wsl") {
        $continued = Read-WslContinuedSetup
        $legalSaved = $continued.Acceptance
        if ($continued.NonInteractive) { $legalNonInteractive = $true }
    }
    $script:LegalAcceptance = Get-LegalAcceptance -ScriptDir $PSScriptRoot -Kind $(if ($Recover) { "recover" } else { "install" }) -AcceptEula ([bool]$AcceptEula) -AcceptedBy $AcceptedBy -Interactive (Test-InteractiveSession -NonInteractive $legalNonInteractive) -Continued ([bool]($ContinueSetup -or $InNewWindow)) -Saved $legalSaved -AcceptedChannel $AcceptedChannel -AcceptedAt $AcceptedAt
}
if ($windowsRoute -eq "wsl") {
    $relaunch = New-Object System.Collections.Generic.List[string]
    foreach ($name in $PSBoundParameters.Keys) {
        if ($name -in @("ContinueSetup", "InNewWindow", "AcceptEula", "AcceptedBy", "AcceptedChannel", "AcceptedAt")) { continue }
        $value = $PSBoundParameters[$name]
        if ($value -is [System.Management.Automation.SwitchParameter]) {
            if ($value.IsPresent) { $relaunch.Add("-$name") }
        } else {
            $relaunch.Add("-$name")
            $relaunch.Add([string]$value)
        }
    }
    # The administrator window this run may open (Invoke-WslSetup, without administrator rights) keeps the acceptance
    # given here, with its channel and time. After a restart of Windows the acceptance comes from the setup state.
    if ($null -ne $script:LegalAcceptance) {
        foreach ($item in @("-AcceptEula", "-AcceptedBy", $script:LegalAcceptance.By, "-AcceptedChannel", $script:LegalAcceptance.Channel, "-AcceptedAt", $script:LegalAcceptance.At)) { $relaunch.Add([string]$item) }
    }
    $wslCode = Invoke-WslSetup -Options @{
        ScriptPath = $PSCommandPath
        ScriptDir = $PSScriptRoot
        ReleaseDir = $PWD.ProviderPath
        Version = $erezagentVersion
        RelaunchArguments = $relaunch.ToArray()
        DataLocation = $DataLocation
        EnvFile = $EnvFile
        PrepareOnly = [bool]$PrepareOnly
        Recover = [bool]$Recover
        NonInteractive = [bool]$NonInteractive
        Yes = [bool]$Yes
        Force = [bool]$Force
        SkipHardwareCheck = [bool]$SkipHardwareCheck
        SkipPortCheck = [bool]$SkipPortCheck
        AllowUnsupportedWindows = [bool]$AllowUnsupportedWindows
        WithAndroid = [bool]$WithAndroid
        DeployProfile = $DeployProfile
        Point = $Point
        Resume = [bool]$Resume
        UseInstallerVersion = [bool]$UseInstallerVersion
        KeepWork = [bool]$KeepWork
        ReplaceExistingVolumes = [bool]$ReplaceExistingVolumes
        ContinueUpgrade = [bool]$ContinueUpgrade
        RollbackUpgrade = [bool]$RollbackUpgrade
        RestartWhenNeeded = [bool]$RestartWhenNeeded
        NoExpose = [bool]$NoExpose
        ContinueSetup = [bool]$ContinueSetup
        ActivationCode = $script:InstallActivationCode
        EulaAcceptance = $script:LegalAcceptance
    }
    if ($InNewWindow -and (Test-InteractiveSession -NonInteractive ([bool]$NonInteractive))) {
        $null = Read-Host "  Press Enter to close this window"
    }
    exit $wslCode
}
Write-Info "This installation runs on Docker Desktop and keeps doing so. New installations of this release run in WSL 2."
Write-Host ""

# -- Recover an existing environment (docs/100 section 9) -----------------------
# Third mode next to a new installation and an upgrade: it rebuilds a lost installation on this machine from
# an encrypted recovery point, using only the destination and the recovery key. Nothing below this block runs.
if ($Recover) {
    . (Join-Path $PSScriptRoot "lib\compose-version.ps1")
    . "$PSScriptRoot\lib\docker-prereq.ps1"
    . "$PSScriptRoot\lib\ensure-env-keys.ps1"
    . "$PSScriptRoot\lib\known-env-keys.ps1"
    . "$PSScriptRoot\lib\data-volume-ownership.ps1"
    . "$PSScriptRoot\lib\verify-image-signatures.ps1"
    . "$PSScriptRoot\lib\compose-health.ps1"
    . "$PSScriptRoot\lib\install-state.ps1"
    . "$PSScriptRoot\lib\recover.ps1"
    $script:RecoverNonInteractive = [bool]$NonInteractive
    $script:RecoverYes = [bool]$Yes
    $script:RecoverResume = [bool]$Resume
    $script:RecoverKeepWork = [bool]$KeepWork
    $script:RecoverReplaceVolumes = [bool]$ReplaceExistingVolumes
    $script:RecoverForce = [bool]$Force
    $script:RecoverUseInstallerVersion = [bool]$UseInstallerVersion
    $script:RecoverPointWanted = $Point
    $recoverResult = @(Invoke-Recovery -InstallerVersion $erezagentVersion)
    if ($recoverResult.Count -gt 0 -and $recoverResult[-1] -eq $true) { exit 0 }
    exit 1
}

# -- An earlier upgrade in this folder that did not finish ----------------------
# Installing over it would start a half-upgraded system. The owner chooses: finish it, roll it back, or stop
# (lib\upgrade-marker.ps1).
. "$PSScriptRoot\lib\upgrade-marker.ps1"
if ($ContinueUpgrade -and $RollbackUpgrade) {
    Write-Fail "Use either -ContinueUpgrade or -RollbackUpgrade, not both."
    exit 1
}
$markerFlag = if ($ContinueUpgrade) { "continue" } elseif ($RollbackUpgrade) { "rollback" } else { "" }
$interruptedChoice = Resolve-InterruptedUpgrade -Flag $markerFlag -NonInteractive ([bool]$NonInteractive)
$handOver = @{}
if ($NonInteractive -or -not (Test-InteractiveSession -NonInteractive ([bool]$NonInteractive))) { $handOver["NonInteractive"] = $true }
switch ($interruptedChoice) {
    "continue" {
        $leftover = Read-UpgradeMarker
        Write-Info "Continuing the interrupted upgrade with upgrade.ps1..."
        & $script:UpgradeScript $leftover.to_version -ContinueUpgrade @handOver
        exit $LASTEXITCODE
    }
    "rollback" {
        Write-Info "Rolling back with upgrade.ps1..."
        & $script:UpgradeScript -RollbackUpgrade @handOver
        exit $LASTEXITCODE
    }
    "none" {
        if ($markerFlag) {
            Write-Fail "-$(if ($ContinueUpgrade) { 'ContinueUpgrade' } else { 'RollbackUpgrade' }) applies only to an upgrade that did not finish, and none was found."
            exit 1
        }
    }
    default { exit 3 }
}

# -Upgrade: this folder already holds an installation; the upgrade script does the work (safety copy, migrations,
# automatic rollback), not a second installation over it.
if ($Upgrade) {
    if (-not (Test-Path ".env")) {
        Write-Fail "There is no installation in $PWD to upgrade (no .env). Run install.ps1 without -Upgrade to install."
        exit 1
    }
    & $script:UpgradeScript $erezagentVersion
    exit $LASTEXITCODE
}

# -- Step 1: Prerequisites ------------------------------------------------------
Write-Host "Step 1/7  Checking prerequisites" -ForegroundColor White
Write-Hr

$prereqOk = $true

# Windows version, processor, hardware floor, Docker engine and ports (lib\host-preflight.ps1). Every check that
# reads this computer runs here, before the first question, so that a computer that cannot run ErezAgent stops with
# nothing changed and with all of its problems listed.
. "$PSScriptRoot\lib\host-preflight.ps1"
. "$PSScriptRoot\lib\docker-prereq.ps1"
. "$PSScriptRoot\lib\disk-preflight.ps1"
if (-not (Test-WindowsSupported -Override ([bool]$AllowUnsupportedWindows))) {
    $prereqOk = $false
}
# x64 is supported; Windows on ARM would stop at the image download, so it stops here with a plain message.
if (-not (Test-WindowsArchitecture)) {
    $prereqOk = $false
}

# Bundle location -- this script must be run from inside the extracted
# ErezAgent release folder (docker-compose.yml and env.example sit next to it).
# Without this check, a customer running install.ps1 from the wrong directory
# (e.g. Desktop, after only downloading the script) gets a confusing raw error
# deep into Step 6/7 instead of a clear message up front.
if (-not (Test-Path (Join-Path $PWD "docker-compose.yml"))) {
    Write-Fail "docker-compose.yml not found in $PWD"
    Write-Fail "Run install.ps1 from inside the extracted $($script:BrandName) release folder."
    $prereqOk = $false
}
if (-not (Test-Path (Join-Path $PWD "env.example"))) {
    Write-Fail "env.example not found in $PWD"
    Write-Fail "Run install.ps1 from inside the extracted $($script:BrandName) release folder."
    $prereqOk = $false
}
# docker-compose.yml bind-mounts ./infrastructure/* (Caddyfile, Prometheus, Loki,
# Promtail, Tempo, Grafana). A missing file makes Docker create an empty directory
# in its place and the container crash-loops, so fail up front instead. These files
# ship in the release folder (the ErezAgent-Deploy repo's infrastructure/ directory).
foreach ($infraPath in @("infrastructure/caddy/Caddyfile", "infrastructure/prometheus/prometheus.yml", "infrastructure/loki/loki-config.yml", "infrastructure/promtail/promtail-config.yml", "infrastructure/tempo/tempo.yml", "infrastructure/docker-socket-proxy/haproxy.cfg.template", "infrastructure/grafana/provisioning")) {
    if (-not (Test-Path (Join-Path $PWD $infraPath))) {
        Write-Fail "$infraPath not found in $PWD"
        Write-Fail "Use the complete $($script:BrandName) release folder (including its infrastructure/ directory)."
        $prereqOk = $false
    }
}

# Docker: the command, Docker Compose, then the daemon itself. Used only for an installation that already runs on
# Docker: Docker Desktop with the WSL 2 engine, or Docker Engine installed inside WSL 2 (install.sh is run there). The messages below say which piece is missing and the one step that fixes it.
. "$PSScriptRoot\lib\compose-version.ps1"

$dockerVer = $null
$previousPreference = $ErrorActionPreference
$ErrorActionPreference = "Continue"
try {
    $dockerVersionText = docker --version 2>$null
    if ($dockerVersionText -and $dockerVersionText -match "Docker version") {
        $dockerVer = ($dockerVersionText -replace "Docker version ", "") -replace ",.*", ""
    }
} catch {
    $dockerVer = $null
} finally {
    $ErrorActionPreference = $previousPreference
}

if ($dockerVer) {
    Write-Ok "Docker $dockerVer"
    # Docker Compose v2
    $dcVer = $null
    $ErrorActionPreference = "Continue"
    try {
        $dcVer = docker compose version --short 2>$null
    } catch {
        $dcVer = $null
    } finally {
        $ErrorActionPreference = $previousPreference
    }
    if ($dcVer) {
        $dcVer = $dcVer -replace "^v", ""
        Write-Ok "Docker Compose $dcVer"
        # docker-compose.yml needs Docker Compose 2.17.0 or newer (see lib/compose-version.ps1).
        if (-not (Test-ComposeVersion)) {
            Write-Fail $script:ComposeVersionFailMessage
            $prereqOk = $false
        }
    } else {
        Write-Fail "Docker Compose v2 was not found. Docker Desktop includes it: update Docker Desktop to the current version. With Docker Engine, install the Docker Compose plugin (https://docs.docker.com/compose/install/)."
        $prereqOk = $false
    }
} else {
    # Only the true message: without Docker there is no Compose to look for.
    Write-Fail (Get-DockerMissingMessage)
    $prereqOk = $false
}

# `docker --version` succeeds with the daemon stopped, WSL 2 missing or virtualization off (defect I4): ask the
# daemon itself, and name the reason when it does not answer. It also says when the daemon runs Windows containers
# (ErezAgent needs Linux containers) or is older than Docker Engine 24.
$dockerAnswers = $false
if ($dockerVer) {
    if (Test-DockerReady) {
        Write-Ok "Docker daemon answers"
        $dockerAnswers = $true
        Write-DockerBackendNote
    } else {
        Write-Fail $script:DockerPreflightMessage
        $prereqOk = $false
    }
}
Write-HostPrereqNotes

# PowerShell version
if ($PSVersionTable.PSVersion -lt [System.Version]"5.1") {
    Write-Fail "PowerShell 5.1+ required (current: $($PSVersionTable.PSVersion))"
    $prereqOk = $false
} else {
    Write-Ok "PowerShell $($PSVersionTable.PSVersion)"
}

# The ports docker-compose.yml really publishes: 80 and 443 on every interface (the web server), the API,
# front-end and monitoring ports on 127.0.0.1. 80/443 held by another program stop the installation here,
# before anything is configured or downloaded; the others are reported.
if ($dockerAnswers -and (Test-Path (Join-Path $PWD "docker-compose.yml"))) {
    if (-not (Test-PublishedPorts -ComposeFile "docker-compose.yml" -EnvFile ".env" -Skip ([bool]$SkipPortCheck))) {
        $prereqOk = $false
    }
}

# Memory, processor cores and free space on the drive that holds Docker's data. Measured with the other checks above
# (not after the questions) so that a computer below the minimum stops here, before anything is asked or changed.
$hardwareFreeMb = $null
$hardwareDiskSource = "the drive that holds Docker's data"
if ($dockerAnswers) {
    Get-DockerFreeMb
    $hardwareFreeMb = $script:DiskFreeMb
    if ($script:DiskFreeSource) { $hardwareDiskSource = $script:DiskFreeSource }
}
if ($null -eq $hardwareFreeMb) {
    try {
        $hardwareFreeMb = ([System.IO.DriveInfo]::new([System.IO.Path]::GetPathRoot($PWD.ProviderPath))).AvailableFreeSpace / 1MB
        $hardwareDiskSource = "the drive of $($PWD.Path)"
    } catch { $hardwareFreeMb = $null }
}
if (-not (Test-HardwareFloor -Mode install -DiskFreeMb $hardwareFreeMb -DiskSource $hardwareDiskSource -Skip ([bool]$SkipHardwareCheck) -ForceDisk ([bool]$Force))) {
    $prereqOk = $false
}

if (-not $prereqOk) {
    Write-Host ""
    Write-Fail "Prerequisites not met. Fix the issues above and re-run install.ps1."
    exit 1
}

# Disk space and the optional Android image. Runs before anything is configured
# or downloaded: asks about the optional Android build image, then checks that
# the images fit on Docker's disk. Stops without having changed anything when
# they do not.
. "$PSScriptRoot\lib\android-image.ps1"
. "$PSScriptRoot\lib\compose-health.ps1"
. "$PSScriptRoot\lib\infrastructure-files.ps1"
# The files exist (checked above); make them the ones of this release (a copy of an
# earlier release is replaced, kept under infrastructure.backup-<timestamp>\ first;
# a file you changed is kept and this release's copy is written next to it as
# <file>.new). See lib/infrastructure-files.ps1.
try {
    Update-InfrastructureFiles -ScriptDir $PSScriptRoot -Destination "infrastructure"
} catch {
    Write-Warn "The infrastructure files could not be checked: $($_.Exception.Message)"
}
Get-AndroidPlan -Version $erezagentVersion -Requested ([bool]$WithAndroid)
if ($script:AndroidPlan -eq "skip") {
    $androidAnswer = Read-Host "  Pre-download the Android build image (~4 GB download, ~11 GB disk) now? [y/N]"
    if ($androidAnswer -match '^(y|yes)$') {
        Get-AndroidPlan -Version $erezagentVersion -Requested $true
    }
}
$androidPlanned = ($script:AndroidPlan -eq "pull")
$diskOk = Test-DiskPreflight -Version $erezagentVersion -WithAndroid $androidPlanned -Force ([bool]$Force)
if (-not $diskOk -and $androidPlanned) {
    # The Android image is optional and large. When everything else fits, install
    # without it instead of stopping: the sandbox downloads it when an Android
    # app is first built.
    $withAndroidMessage = $script:DiskFailMessage
    if (Test-DiskPreflight -Version $erezagentVersion -WithAndroid $false -Force $false) {
        Write-Warn "There is not enough free disk space for the Android build image as well. Installing without it."
        Write-Warn "It is downloaded automatically the first time an Android app is built (about 4 GB download, 11 GB disk), or later with -WithAndroid once there is room."
        $script:AndroidPlan = "skip"
        $diskOk = $true
    } else {
        $script:DiskFailMessage = $withAndroidMessage
    }
}
if (-not $diskOk) {
    Write-Fail $script:DiskFailMessage
    exit 1
}

Write-Host ""

# -- An existing .env: keep it and review it, or start over -------------------------
# When a settings file is already here, the questions are still asked, with the file's values as the defaults, and the
# answers are applied to it in place (lib\env-questions.ps1). Starting over saves the old file first. An unattended
# run asks nothing and keeps the file.
. "$PSScriptRoot\lib\env-questions.ps1"
. "$PSScriptRoot\lib\compose-project.ps1"

# The external recovery folder is written unquoted into .env and used in a compose volume spec
# ("<path>:/backups-external"), so a path with " #", "$", a quote or a second ":" would be cut off or mis-read.
# Returns the path with forward slashes (compose accepts C:/backups-external), or $null when it cannot be used.
# Allowed: letters, digits, dot, slash, backslash, space, underscore and hyphen, an optional drive letter, no
# space at either end.
function ConvertTo-SafeRecoveryPath {
    param([string]$Path)

    if ($Path -ne $Path.Trim()) { return $null }
    $normalised = $Path -replace '\\', '/'
    if ($normalised -notmatch '^([A-Za-z]:)?[A-Za-z0-9._/ -]+$') { return $null }
    return $normalised
}

# An empty key switches a first installation to test mode (so the AI does not fail every call). An installation that
# already holds data is never switched: its keys may have been entered in the application. Returns the override to write.
function Get-ImplicitModelOverride {
    param([string]$Provider)

    $project = Get-ComposeProjectEnvValue -EnvFile ".env"
    if (-not $project) { $project = $env:COMPOSE_PROJECT_NAME }
    if (Test-ComposeProjectIsFresh -Project $project) {
        Write-Warn "No $Provider key entered -- switching to mock mode."
        return "mock"
    }
    Write-Warn "No $Provider key entered. This computer already holds $($script:BrandName) data, so nothing was switched to test mode: keys added in the application are used as they are."
    return ""
}

# Select-CompanyMarket: the company's main market for a new installation (global, il, us, uk or eu). In an
# unattended run (-DeployProfile) the suggestion is taken without a question.
function Select-CompanyMarket {
    $suggested = "1"
    try {
        $culture = (Get-Culture).Name
        if ($culture -like "he*" -or $culture -like "iw*") { $suggested = "2" }
    } catch {
        $suggested = "1"
    }
    Write-Host "  Company's main market" -ForegroundColor Cyan
    Write-Host "  Some skills are made for one country (for example Israeli tax and payroll) and run"
    Write-Host "  only where the market is that country. A venture can still have its own market,"
    Write-Host "  and you can change this later in Platform Management > Localization."
    Write-Host ""
    Write-Host "  1) Global (no specific country)"
    Write-Host "  2) Israel"
    Write-Host "  3) United States"
    Write-Host "  4) United Kingdom"
    Write-Host "  5) European Union"
    $choice = $suggested
    if ($DeployProfile -eq "") {
        $answer = Read-Host "  Select market [1-5] (default: $suggested)"
        if ($answer -ne "") { $choice = $answer }
    }
    $market = switch ($choice) {
        "2" { "il" }
        "3" { "us" }
        "4" { "uk" }
        "5" { "eu" }
        default { "global" }
    }
    Write-Ok "Main market: $market"
    return $market
}

# New-EnvTemplateLines: the complete .env of a new installation, one line per element. The answers come from the
# questions (a new .env) or from a file someone brought (Complete-SuppliedEnv); an answer left out is the one a new
# installation's questions give, and a password, key or token left blank is generated here.
function New-EnvTemplateLines {
    param(
        [string]$planLabel = "Starter",
        [string]$planCode = "starter",
        [string]$companyMarket = "",
        [string]$ownerName = "Owner",
        [string]$domain = "localhost",
        [string]$acmeEmail = "admin@example.com",
        [string]$frontendPort = "3000",
        [string]$anthropicKey = "",
        [string]$googleKey = "",
        [string]$openaiKey = "",
        [string]$deepseekKey = "",
        [string]$xaiKey = "",
        [string]$mistralKey = "",
        [string]$modelOverride = "",
        [string]$ollamaUrl = "http://host.docker.internal:11434",
        [string]$ollamaModel = "llama3.2",
        [string]$perplexityKey = "",
        [string]$backupHostPath = "./backups",
        [string]$recoveryExternalPath = "./backups-external",
        [string]$emailProvider = "mock",
        [string]$emailFromAddress = "",
        [string]$sendgridKey = "",
        [string]$telegramToken = "",
        [string]$telegramChatId = "",
        [string]$elevenLabsKey = "",
        [string]$elevenLabsVoiceId = "",
        [string]$ttsProvider = "mock",
        [string]$sttProvider = "mock",
        [string]$voiceboxApiUrl = "http://voicebox:17493",
        [string]$composeProjectName = "erezagent",
        [string]$erezagentVersion = "latest",
        [string]$adminPassword = "",
        [string]$apiKey = "",
        [string]$encryptKey = "",
        [string]$jwtSecret = "",
        [string]$dbPassword = "",
        [string]$redisPassword = "",
        [string]$grafanaPass = "",
        [string]$appDbPassword = "",
        [string]$sandboxToken = "",
        [string]$docRendererToken = "",
        [string]$playwrightMcpToken = "",
        [string]$dataGatewayToken = ""
    )

    if (-not $adminPassword) { $adminPassword = New-AlphaSecret 24 }
    if (-not $apiKey) { $apiKey = New-AlphaSecret 48 }
    if (-not $encryptKey) { $encryptKey = New-FernetKey }
    if (-not $jwtSecret) { $jwtSecret = New-AlphaSecret 64 }
    if (-not $dbPassword) { $dbPassword = New-AlphaSecret 28 }
    if (-not $redisPassword) { $redisPassword = New-AlphaSecret 24 }
    if (-not $grafanaPass) { $grafanaPass = New-AlphaSecret 20 }
    if (-not $appDbPassword) { $appDbPassword = New-AlphaSecret 28 }
    if (-not $sandboxToken) { $sandboxToken = New-AlphaSecret 48 }
    if (-not $docRendererToken) { $docRendererToken = New-AlphaSecret 48 }
    if (-not $playwrightMcpToken) { $playwrightMcpToken = New-AlphaSecret 48 }
    if (-not $dataGatewayToken) { $dataGatewayToken = New-AlphaSecret 48 }
    if (-not $planLabel) { $planLabel = "Starter" }
    if (-not $planCode) { $planCode = "starter" }
    if (-not $domain) { $domain = "localhost" }
    if (-not $frontendPort) { $frontendPort = "3000" }

    $dbUrl    = "postgresql+asyncpg://erezagent:$([uri]::EscapeDataString($dbPassword))@db:5432/erezagent"
    $appDbUrl = "postgresql+asyncpg://erezagent_app:$([uri]::EscapeDataString($appDbPassword))@db:5432/erezagent"
    $redisUrl = "redis://:$([uri]::EscapeDataString($redisPassword))@redis:6379/0"

    # API_BASE_URL and ALLOWED_ORIGINS follow the domain, so every OAuth connector callback is reachable on a
    # real-domain deployment (install.sh uses the same convention).
    if ($domain -ne "localhost") {
        $apiBaseUrlDerived = "https://$domain"
        $allowedOriginsDerived = "https://$domain"
    } else {
        $apiBaseUrlDerived = "http://localhost:8000"
        $allowedOriginsDerived = "http://localhost:$frontendPort"
    }

    return @(
        "# ErezAgent Environment -- generated by install.ps1 on Windows $(Get-Date -Format 'yyyy-MM-dd')",
        "# Plan: $planLabel",
        "",
        "# -- Owner Identity ---------------------------------------------------",
        "OWNER_NAME=$ownerName",
        "",
        "# -- Security ---------------------------------------------------------",
        "ADMIN_USERNAME=admin",
        "ADMIN_PASSWORD=$adminPassword",
        "EREZAGENT_API_KEY=$apiKey",
        "CREDENTIAL_ENCRYPTION_KEY=$encryptKey",
        "JWT_SECRET_KEY=$jwtSecret",
        "DISABLE_AUTH=false",
        "",
        "# -- AI Provider ------------------------------------------------------",
        "ANTHROPIC_API_KEY=$anthropicKey",
        "GOOGLE_API_KEY=$googleKey",
        "OPENAI_API_KEY=$openaiKey",
        "# DeepSeek, xAI Grok, Mistral (v4.29.0) -- optional, real provider code",
        "# ships regardless; each stays unverified until a real key is set here.",
        "DEEPSEEK_API_KEY=$deepseekKey",
        "XAI_API_KEY=$xaiKey",
        "MISTRAL_API_KEY=$mistralKey",
        "# LLM Usage Transparency (v4.77.0) -- separate Admin/Management keys,",
        "# never the inference keys above; optional, left blank here. Set later",
        "# in .env for real provider spend/balance visibility on AI Resources.",
        "ANTHROPIC_ADMIN_API_KEY=",
        "OPENAI_ADMIN_API_KEY=",
        "XAI_MANAGEMENT_API_KEY=",
        "XAI_TEAM_ID=",
        "MODEL_PROVIDER_OVERRIDE=$modelOverride",
        "OLLAMA_BASE_URL=$ollamaUrl",
        "OLLAMA_DEFAULT_MODEL=$ollamaModel",
        "RESOURCE_CHALLENGER_ENABLED=false",
        "",
        "# -- Database ---------------------------------------------------------",
        "POSTGRES_USER=erezagent",
        "POSTGRES_PASSWORD=$dbPassword",
        "POSTGRES_DB=erezagent",
        "DATABASE_URL=$dbUrl",
        "POSTGRES_APP_USER=erezagent_app",
        "POSTGRES_APP_PASSWORD=$appDbPassword",
        "APP_DATABASE_URL=$appDbUrl",
        "",
        "# -- Redis ------------------------------------------------------------",
        "REDIS_PASSWORD=$redisPassword",
        "REDIS_URL=$redisUrl",
        "",
        "# -- Container Resource Limits (v4.47.0) -------------------------------",
        "API_CPU_LIMIT=2",
        "API_MEM_LIMIT_MB=2048",
        "WORKER_CPU_LIMIT=2",
        "WORKER_MEM_LIMIT_MB=2048",
        "POSTGRES_CPU_LIMIT=2",
        "POSTGRES_MEM_LIMIT_MB=2048",
        "REDIS_CPU_LIMIT=1",
        "REDIS_MEM_LIMIT_MB=512",
        "",
        "# -- Application ------------------------------------------------------",
        "APP_ENV=production",
        "APP_NAME=ErezAgent",
        "LOG_LEVEL=INFO",
        "API_BASE_URL=$apiBaseUrlDerived",
        "API_PORT=8000",
        "FRONTEND_PORT=3000",
        "VITE_API_BASE_URL=",
        "ALLOWED_ORIGINS=$allowedOriginsDerived",
        "",
        "# -- Backup -----------------------------------------------------------",
        "BACKUP_HOST_PATH=$backupHostPath",
        "BACKUP_LOCAL_PATH=/backups",
        "BACKUP_S3_BUCKET=",
        "BACKUP_S3_REGION=us-east-1",
        "BACKUP_S3_ACCESS_KEY=",
        "BACKUP_S3_SECRET_KEY=",
        "RECOVERY_EXTERNAL_PATH=$recoveryExternalPath",
        "RECOVERY_RESTORE_TEST_INTERVAL_DAYS=7",
        "RECOVERY_REQUIRE_OFFDEVICE=true",
        "RECOVERY_PRE_CHANGE_KEEP_DAYS=14",
        "",
        "# -- Email Delivery ---------------------------------------------------",
        "EMAIL_PROVIDER=$emailProvider",
        "EMAIL_FROM_ADDRESS=$emailFromAddress",
        "EMAIL_FROM_NAME=ErezAgent",
        "SENDGRID_API_KEY=$sendgridKey",
        "SENDGRID_API_URL=https://api.sendgrid.com/v3/mail/send",
        "",
        "# -- Document vault (the application's own file store) -----------------",
        "VAULT_PATH=/vault",
        "",
        "# -- Connectors -------------------------------------------------------",
        "TELEGRAM_BOT_TOKEN=$telegramToken",
        "TELEGRAM_OWNER_CHAT_ID=$telegramChatId",
        "TELEGRAM_WEBHOOK_SECRET=",
        "GMAIL_CLIENT_ID=",
        "GMAIL_CLIENT_SECRET=",
        "SLACK_BOT_TOKEN=",
        "SLACK_CLIENT_ID=",
        "SLACK_CLIENT_SECRET=",
        "# Microsoft app: the Outlook connector and personal Outlook mail, Outlook calendar and OneDrive connections.",
        "# Delegated Graph permissions: offline_access, User.Read, Mail.Read, Mail.Send, Calendars.Read,",
        "# Calendars.ReadWrite, Contacts.Read, Files.Read. Allow personal Microsoft accounts if people connect Outlook.com accounts.",
        "MICROSOFT_CLIENT_ID=",
        "MICROSOFT_CLIENT_SECRET=",
        "MICROSOFT_TENANT=common",
        "ZOOM_CLIENT_ID=",
        "ZOOM_CLIENT_SECRET=",
        "",
        "# -- Observability ----------------------------------------------------",
        "GRAFANA_ADMIN_PASSWORD=$grafanaPass",
        "PROMETHEUS_RETENTION_DAYS=15",
        "LOKI_RETENTION_HOURS=168",
        "",
        "# -- Executive Office -------------------------------------------------",
        "EXECUTIVE_LOCATION=Tel Aviv",
        "PERPLEXITY_API_KEY=$perplexityKey",
        "OPENWEATHERMAP_API_KEY=",
        "",
        "# -- Voice --------------------------------------------------------------",
        "ELEVENLABS_API_KEY=$elevenLabsKey",
        "ELEVENLABS_VOICE_ID=$elevenLabsVoiceId",
        "TTS_PROVIDER=$ttsProvider",
        "STT_PROVIDER=$sttProvider",
        "VOICEBOX_API_URL=$voiceboxApiUrl",
        "",
        "# -- Revenue OS / Payment Provider (optional -- not required to install) --",
        "PAYMENT_PROVIDER=rapyd",
        "RAPYD_ENABLED=false",
        "RAPYD_ACCESS_KEY=",
        "RAPYD_SECRET_KEY=",
        "RAPYD_BASE_URL=https://sandboxapi.rapyd.net",
        "STRIPE_ENABLED=false",
        "STRIPE_SECRET_KEY=",
        "STRIPE_WEBHOOK_SECRET=",
        "PAYPAL_ENABLED=false",
        "PAYPAL_CLIENT_ID=",
        "PAYPAL_CLIENT_SECRET=",
        "PAYPAL_SANDBOX=true",
        "PAYPAL_WEBHOOK_ID=",
        "PELECARD_ENABLED=false",
        "PELECARD_USER=",
        "PELECARD_PASSWORD=",
        "PELECARD_TERMINAL=",
        "PELECARD_BASE_URL=https://gateway20.pelecard.biz/PaymentGW",
        "",
        "# -- Revenue OS Phase 3 (optional -- not required to install) ---------",
        "REVENUE_AUTO_RENEWAL_ENABLED=true",
        "HUBSPOT_ENABLED=false",
        "HUBSPOT_API_KEY=",
        "PIPEDRIVE_ENABLED=false",
        "PIPEDRIVE_API_TOKEN=",
        "PIPEDRIVE_COMPANY_DOMAIN=",
        "SALESFORCE_ENABLED=false",
        "SALESFORCE_CLIENT_ID=",
        "SALESFORCE_CLIENT_SECRET=",
        "SALESFORCE_REFRESH_TOKEN=",
        "SALESFORCE_LOGIN_URL=https://login.salesforce.com",
        "META_LEADS_ENABLED=false",
        "META_LEADS_VERIFY_TOKEN=",
        "META_LEADS_APP_SECRET=",
        "META_LEADS_ACCESS_TOKEN=",
        "GOOGLE_LEADS_ENABLED=false",
        "GOOGLE_LEADS_SHARED_SECRET=",
        "META_ENGAGEMENT_ENABLED=false",
        "META_ENGAGEMENT_VERIFY_TOKEN=",
        "META_ENGAGEMENT_APP_SECRET=",
        "WHATSAPP_VERIFY_TOKEN=",
        "WHATSAPP_APP_SECRET=",
        "CREATIVE_ASSETS_PATH=/creative-assets",
        "STABILITY_API_KEY=",
        "LINKEDIN_LEADS_ENABLED=false",
        "LINKEDIN_LEADS_APP_SECRET=",
        "TWILIO_ENABLED=false",
        "TWILIO_ACCOUNT_SID=",
        "TWILIO_AUTH_TOKEN=",
        "",
        "# -- Product Assurance ------------------------------------------------",
        "PRODUCT_ASSURANCE_API_URL=http://api:8000",
        "",
        "# -- Licensing --------------------------------------------------------",
        "LICENSE_MODE=evaluation",
        "INITIAL_PLAN_CODE=$planCode",
        "LICENSE_FILE_PATH=",
        "# The vendor's license verification key (also compiled into the release). Leave as is:",
        "# a signed license file is verified against it. Replace it only to trust a different issuer.",
        "LICENSE_PUBLIC_KEY=-----BEGIN PUBLIC KEY-----\nMCowBQYDK2VwAyEAS5CbGRunNAFxh+nlNMBuNkuu+2aedhBXvGaKcr4HguA=\n-----END PUBLIC KEY-----",
        "TRIAL_TYPE=trial_30",
        "",
        "# -- Company's main market (global, il, us, uk or eu): applied on the first start while no market was chosen in the app",
        "COMPANY_MARKET=$companyMarket",
        "",
        "# -- Sandbox Executor (v4.4.0) -- isolated project build/run/test -----",
        "SANDBOX_EXECUTOR_URL=http://sandbox-executor:8080",
        "SANDBOX_EXECUTOR_INTERNAL_TOKEN=$sandboxToken",
        "SANDBOX_CPU_LIMIT=2",
        "SANDBOX_MEMORY_LIMIT_MB=2048",
        "SANDBOX_PIDS_LIMIT=256",
        "",
        "# -- Doc Renderer (v4.32.0) -- DOCX/PPTX/PDF rendering boundary --------",
        "DOC_RENDERER_URL=http://doc-renderer:8080",
        "DOC_RENDERER_INTERNAL_TOKEN=$docRendererToken",
        "",
        "# -- Data gateway -- the only service that connects to a customer database (data sources) --",
        "DATA_GATEWAY_URL=http://data-gateway:8080",
        "DATA_GATEWAY_INTERNAL_TOKEN=$dataGatewayToken",
        "",
        "# -- Monitoring alerts (v4.121.0) -- the shared secret Grafana sends with an alert to the application",
        "GRAFANA_ALERT_WEBHOOK_SECRET=$(New-AlphaSecret 48)",
        "",
        "# -- Browser tasks (v4.107.0) -- off unless allowed here; the owner turns them on in the web app",
        "BROWSER_ACTION_ENABLED=false",
        "BROWSER_ACTION_MAX_STEPS=20",
        "# -- Built-in browser sidecar (optional, docker compose --profile mcp) --",
        "PLAYWRIGHT_MCP_ENABLED=false",
        "PLAYWRIGHT_MCP_URL=http://playwright-mcp:3100",
        "PLAYWRIGHT_MCP_TOKEN=$playwrightMcpToken",
        "",
        "# -- External Publish -- Cloudflare Tunnel + Direct DNS (v4.5.0) ------",
        "# Off by default. Tunnel: solves NAT, bundles DNS+TLS, Cloudflare only --",
        "# set CLOUDFLARE_TUNNEL_ENABLED=true + CLOUDFLARE_ACCOUNT_ID, publish a",
        "# project with mode=`"tunnel`" once to get a token, then:",
        "#   docker compose --profile tunnel up -d cloudflared",
        "CLOUDFLARE_TUNNEL_ENABLED=false",
        "CLOUDFLARE_ACCOUNT_ID=",
        "CLOUDFLARE_TUNNEL_TOKEN=",
        "# Direct DNS (Cloudflare or Namecheap, whichever is configured above). Optional:",
        "# this server's address is derived from DOMAIN. Set it only as an override, for",
        "# example when DOMAIN is behind a proxy and does not resolve to this server.",
        "PUBLIC_SERVER_IP=",
        "",
        "# -- Feature Flags ----------------------------------------------------",
        "DEPLOY_ENABLED=false",
        "RESOURCE_MANAGER_AUTO_REGISTER=true",
        "RESOURCE_MANAGER_ROUTING_STRATEGY=balanced",
        "EREZAGENT_VERSION=$erezagentVersion",
        "# The Docker Compose project name: the data volumes are named after it, so it never changes.",
        "COMPOSE_PROJECT_NAME=$composeProjectName",
        "",
        "# -- Domain / SSL (Caddy) ---------------------------------------------",
        "DOMAIN=$domain",
        "ACME_EMAIL=$acmeEmail",
        "# Public base URL for emailed links -- leave blank, auto-derived from DOMAIN",
        "FRONTEND_URL="
    )
}

# Merge-EnvFromTemplate: complete an .env from a complete one. A key the file sets to a value keeps it; a key the file
# has blank (KEY=, KEY="" or KEY='') takes the template's value; a key the file does not have is appended with the
# template's value. Comments, the order of the file and its line endings are kept; a byte-order mark is dropped (the
# readers that do not strip it would miss the first setting). Returns the keys that were taken from the template.
function Merge-EnvFromTemplate {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string[]]$TemplateLines
    )

    $keyLine = '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$'
    $blank = '^[ \t]*(""|'''')?[ \t]*$'
    $template = New-Object 'System.Collections.Generic.Dictionary[string,string]'
    $order = New-Object 'System.Collections.Generic.List[string]'
    foreach ($line in $TemplateLines) {
        $match = [regex]::Match([string]$line, $keyLine)
        if ($match.Success -and -not $template.ContainsKey($match.Groups[1].Value)) {
            $template[$match.Groups[1].Value] = ConvertTo-EnvByteText $match.Groups[2].Value
            $order.Add($match.Groups[1].Value)
        }
    }

    $read = Read-EnvBytesText -Path $Path
    $eol = if ($read.Text.Contains("`r")) { "`r`n" } else { "`n" }
    $lines = [regex]::Split($read.Text, "\r?\n")
    $count = $lines.Count
    if ($count -gt 0 -and $lines[$count - 1] -eq "") { $count-- }
    $seen = New-Object 'System.Collections.Generic.HashSet[string]'
    $taken = New-Object 'System.Collections.Generic.List[string]'
    $out = New-Object System.Text.StringBuilder
    for ($i = 0; $i -lt $count; $i++) {
        $line = $lines[$i]
        $match = [regex]::Match($line, $keyLine)
        if ($match.Success) {
            $key = $match.Groups[1].Value
            $fill = (-not $seen.Contains($key)) -and ($match.Groups[2].Value -match $blank) -and
                $template.ContainsKey($key) -and ($template[$key] -notmatch $blank)
            if ($fill) {
                $line = "$key=" + $template[$key]
                $taken.Add($key)
            }
            [void]$seen.Add($key)
        }
        [void]$out.Append($line).Append($eol)
    }
    foreach ($key in $order) {
        if (-not $seen.Contains($key)) {
            [void]$out.Append("$key=" + $template[$key]).Append($eol)
            $taken.Add($key)
            [void]$seen.Add($key)
        }
    }

    if (($taken.Count -gt 0 -or $read.Bom) -and $out.Length -gt 0) {
        Write-EnvBytesText -Path $Path -Text $out.ToString() -Bom $false
    }
    return $taken.ToArray()
}

# The lines of an .env as text (a byte-order mark dropped, the UTF-8 decoded), for reading values.
function Get-SuppliedEnvLines {
    param([Parameter(Mandatory = $true)][string]$Path)

    $text = (Read-EnvBytesText -Path $Path).Text
    $decoded = (New-Object System.Text.UTF8Encoding($false)).GetString([System.Text.Encoding]::GetEncoding(28591).GetBytes($text))
    return [regex]::Split($decoded, "\r?\n")
}

# The value of KEY (the last line wins, as for docker compose), without quotes or an inline comment; "" when the key
# is absent or blank.
function Get-SuppliedEnvValue {
    param([string[]]$Lines, [string]$Key)

    $value = ""
    foreach ($line in $Lines) {
        if ($line.StartsWith("$Key=", [System.StringComparison]::Ordinal)) { $value = $line.Substring($Key.Length + 1) }
    }
    $value = $value.Trim()
    if ($value -notmatch '^["'']') { $value = ($value -replace '\s+#.*$', '').Trim() }
    return ($value -replace '["'']', '')
}

# Complete-SuppliedEnv: a new installation that starts from a .env someone brought (a file prepared for this
# installation, or the settings of an earlier one whose data is not on this computer). Every value the file sets is
# kept; a setting the file leaves out or blank is taken from the complete .env a new installation gets
# (New-EnvTemplateLines), with newly created passwords and keys. Only for a first installation (Docker answered and no
# database volume of this installation exists): the keys of an installation that holds data are never replaced. No
# value is ever shown.
function Complete-SuppliedEnv {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [string]$Project = "",
        [string]$Version = "latest"
    )

    if (-not (Test-Path -LiteralPath $Path)) { return }
    if (-not (Test-ComposeProjectIsFresh -Project $Project)) { return }

    # The answers a new installation would get, taken from the file where it has them.
    $lines = Get-SuppliedEnvLines -Path $Path
    $hasAiKey = $false
    foreach ($key in @("ANTHROPIC_API_KEY", "OPENAI_API_KEY", "GOOGLE_API_KEY", "DEEPSEEK_API_KEY", "XAI_API_KEY", "MISTRAL_API_KEY")) {
        if (Get-SuppliedEnvValue -Lines $lines -Key $key) { $hasAiKey = $true }
    }
    $answers = @{
        ownerName          = Get-SuppliedEnvValue -Lines $lines -Key "OWNER_NAME"
        domain             = Get-SuppliedEnvValue -Lines $lines -Key "DOMAIN"
        frontendPort       = Get-SuppliedEnvValue -Lines $lines -Key "FRONTEND_PORT"
        composeProjectName = $(if ($Project) { $Project } else { "erezagent" })
        erezagentVersion   = $Version
        # A file with no AI key starts in test mode, like a new installation without one.
        modelOverride      = $(if ($hasAiKey) { "" } else { "mock" })
    }
    if (-not $answers.ownerName) { $answers.ownerName = "Owner" }

    $template = @(New-EnvTemplateLines @answers)
    $taken = @(Merge-EnvFromTemplate -Path $Path -TemplateLines $template)

    # The addresses built from a password use the password the file now holds (its own, or the new one).
    $lines = Get-SuppliedEnvLines -Path $Path
    $database = Get-SuppliedEnvValue -Lines $lines -Key "POSTGRES_DB"
    if (-not $database) { $database = "erezagent" }
    $password = Get-SuppliedEnvValue -Lines $lines -Key "POSTGRES_PASSWORD"
    if (($taken -contains "DATABASE_URL") -and $password) {
        $user = Get-SuppliedEnvValue -Lines $lines -Key "POSTGRES_USER"
        if (-not $user) { $user = "erezagent" }
        Set-EnvValue -Path $Path -Key "DATABASE_URL" -Value "postgresql+asyncpg://$([uri]::EscapeDataString($user)):$([uri]::EscapeDataString($password))@db:5432/$database"
    }
    $password = Get-SuppliedEnvValue -Lines $lines -Key "POSTGRES_APP_PASSWORD"
    if (($taken -contains "APP_DATABASE_URL") -and $password) {
        $user = Get-SuppliedEnvValue -Lines $lines -Key "POSTGRES_APP_USER"
        if (-not $user) { $user = "erezagent_app" }
        Set-EnvValue -Path $Path -Key "APP_DATABASE_URL" -Value "postgresql+asyncpg://$([uri]::EscapeDataString($user)):$([uri]::EscapeDataString($password))@db:5432/$database"
    }
    $password = Get-SuppliedEnvValue -Lines $lines -Key "REDIS_PASSWORD"
    if (($taken -contains "REDIS_URL") -and $password) {
        Set-EnvValue -Path $Path -Key "REDIS_URL" -Value "redis://:$([uri]::EscapeDataString($password))@redis:6379/0"
    }

    if ($taken.Count -gt 0) { Protect-EnvFile -Path $Path -Quiet }
    $filled = @($taken | Where-Object { $_ -cne "MODEL_PROVIDER_OVERRIDE" }).Count
    if ($filled -gt 0) {
        Write-Ok "New installation: $filled setting(s) your file left out or blank were filled in, with new passwords and keys where needed. Every value your file sets was kept."
    }
    if (-not $hasAiKey -and ($taken -contains "MODEL_PROVIDER_OVERRIDE")) {
        Write-Warn "Your settings file has no AI key, so the AI runs in test mode (no real answers) for now. To turn it on later, run: .\installer\install.ps1 -Reconfigure   and enter your AI key (test mode is then switched off)."
    }

    if ($Version -ne "latest") {
        $full = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
        $versionPath = Join-Path (Split-Path -Parent $full) "VERSION"
        if (-not (Test-Path -LiteralPath $versionPath)) {
            # Exactly the bytes of the release's own VERSION file, as a new .env gets it.
            [System.IO.File]::WriteAllText($versionPath, $Version, (New-Object System.Text.UTF8Encoding($false)))
        }
    }
}

$envMode = "new"
if (Test-Path ".env") {
    if (Test-InteractiveSession -NonInteractive ([bool]$NonInteractive)) {
        $envMode = Read-EqMode
    } else {
        $envMode = "unattended"
    }
}

if ($envMode -eq "kept") {
    Write-Host "Step 2/7  Review your settings" -ForegroundColor White
    Write-Hr
    $script:EqPlanPreset = $DeployProfile
    Invoke-EnvReview
    Write-Host ""
} elseif ($envMode -eq "unattended") {
    Write-Info "Unattended run: the existing .env is kept and no questions are asked."
    Write-Host ""
} else {
    # -- Step 2: Initial plan selection ----------------------------------------------
    # Real gap found live (v4.51.0, Commercial layer release, reported by the
    # user directly): this used to show a made-up four-tier scheme (Personal/
    # Professional/Business/Enterprise) whose only effect was writing
    # LICENSE_TIER into .env -- a variable nothing in the codebase has ever
    # read (confirmed by a whole-repo grep). Replaced with the real commercial
    # plan catalog (migration 420's seeded price book) so the choice is both
    # accurate and meaningful: it's recorded as INITIAL_PLAN_CODE and, when the
    # trial first activates, stored as a cosmetic preference on
    # platform_trial_activations.preferred_plan_code (migration 424) -- never a
    # binding subscription, so it can never conflict with a later free/comped
    # grant you issue directly (see docs/66_COMMERCIAL_LICENSING_AND_BILLING.md,
    # section K discounts).
    Write-Host "Step 2/7  Initial plan" -ForegroundColor White
    Write-Hr
    Write-PlanMenu

    if ($DeployProfile -eq "") {
        $choice = Read-Host "  Select plan [1-6] (default: 1)"
        if ($choice -eq "") { $choice = "1" }
    } else {
        $choice = switch ($DeployProfile) {
            "starter"       { "1" }
            "builder"       { "2" }
            "agency"        { "3" }
            "business"      { "4" }
            "business_plus" { "5" }
            "enterprise"    { "6" }
            default         { "1" }
        }
    }

    switch ($choice) {
        "2" { $planCode = "builder";       $planLabel = "Builder" }
        "3" { $planCode = "agency";        $planLabel = "Agency" }
        "4" { $planCode = "business";      $planLabel = "Business" }
        "5" { $planCode = "business_plus"; $planLabel = "Business Plus" }
        "6" { $planCode = "enterprise";    $planLabel = "Enterprise" }
        default { $planCode = "starter";   $planLabel = "Starter" }
    }

    Write-Ok "Plan: $planLabel"
    Write-Host ""

    # Company's main market: some skills are made for one country (Israeli tax and payroll, for example) and run
    # only where the market is that country. Written to .env as COMPANY_MARKET and applied on the first start; the
    # owner changes it later in Platform Management > Localization. A Hebrew Windows culture suggests Israel.
    $companyMarket = Select-CompanyMarket
    Write-Host ""

    # -- Step 3: Owner + AI Provider ------------------------------------------------
    Write-Host "Step 3/7  Identity and AI provider" -ForegroundColor White
    Write-Hr
    Write-Host ""

    $ownerName = Read-Host "  Your name (shown in greetings, e.g. David)"
    if ($ownerName -eq "") { $ownerName = "Owner" }

    $domain = Read-Host "  Domain (leave blank for localhost)"
    if ($domain -eq "") { $domain = "localhost" }

    # Let's Encrypt rejects an example.com contact address, so a real domain needs a
    # real email for the certificate. localhost never requests a certificate.
    $acmeEmail = "admin@example.com"
    if ($domain -ne "localhost") {
        $acmeEmailInput = Read-Host "  Email for the TLS certificate (Let's Encrypt expiry notices)"
        if ($acmeEmailInput -match '^[^@\s]+@[^@\s]+\.[^@\s]+$' -and $acmeEmailInput -notmatch '@example\.(com|org|net)$') {
            $acmeEmail = $acmeEmailInput
        } else {
            Write-Warn "No valid email entered -- set ACME_EMAIL in .env before the first HTTPS start, or the certificate request will fail."
        }
    }

    Write-Host ""
    Write-Host "  Primary AI provider:" -ForegroundColor White
    Write-Host "  1) Anthropic Claude (recommended -- best performance)" -ForegroundColor Cyan
    Write-Host "  2) OpenAI" -ForegroundColor Cyan
    Write-Host "  3) Google Gemini" -ForegroundColor Cyan
    Write-Host "  4) DeepSeek" -ForegroundColor Cyan
    Write-Host "  5) xAI (Grok)" -ForegroundColor Cyan
    Write-Host "  6) Mistral" -ForegroundColor Cyan
    Write-Host "  7) Ollama (local, no API key needed)" -ForegroundColor Cyan
    Write-Host "  8) Mock mode (no real AI -- for testing only)" -ForegroundColor Cyan
    Write-Host ""
    $aiChoice = Read-Host "  Select AI provider [1-8] (default: 1)"
    if ($aiChoice -eq "") { $aiChoice = "1" }

    $anthropicKey    = ""
    $googleKey       = ""
    $openaiKey       = ""
    $deepseekKey     = ""
    $xaiKey          = ""
    $mistralKey      = ""
    $ollamaUrl       = "http://host.docker.internal:11434"
    $ollamaModel     = "llama3.2"
    $modelOverride   = ""

    switch ($aiChoice) {
        "1" {
            $anthropicKey = Read-SecretHost "  Anthropic API key (sk-ant-...)"
            if ($anthropicKey -eq "") {
                $modelOverride = Get-ImplicitModelOverride -Provider "Anthropic"
            }
        }
        "2" {
            $openaiKey = Read-SecretHost "  OpenAI API key"
            if ($openaiKey -eq "") {
                $modelOverride = Get-ImplicitModelOverride -Provider "OpenAI"
            } else {
                $modelOverride = "openai"
            }
        }
        "3" {
            $googleKey = Read-SecretHost "  Google Gemini API key"
            if ($googleKey -eq "") {
                $modelOverride = Get-ImplicitModelOverride -Provider "Google"
            } else {
                $modelOverride = "google"
            }
        }
        "4" {
            $deepseekKey = Read-SecretHost "  DeepSeek API key"
            if ($deepseekKey -eq "") {
                $modelOverride = Get-ImplicitModelOverride -Provider "DeepSeek"
            } else {
                $modelOverride = "deepseek"
            }
        }
        "5" {
            $xaiKey = Read-SecretHost "  xAI (Grok) API key"
            if ($xaiKey -eq "") {
                $modelOverride = Get-ImplicitModelOverride -Provider "xAI"
            } else {
                $modelOverride = "xai"
            }
        }
        "6" {
            $mistralKey = Read-SecretHost "  Mistral API key"
            if ($mistralKey -eq "") {
                $modelOverride = Get-ImplicitModelOverride -Provider "Mistral"
            } else {
                $modelOverride = "mistral"
            }
        }
        "7" {
            $ollamaPrompt = Read-Host "  Ollama URL (default: http://host.docker.internal:11434)"
            if ($ollamaPrompt -ne "") { $ollamaUrl = $ollamaPrompt }
            $ollamaModelPrompt = Read-Host "  Ollama model (default: llama3.2)"
            if ($ollamaModelPrompt -ne "") { $ollamaModel = $ollamaModelPrompt }
            $modelOverride = "ollama"
            Write-Ok "Ollama mode -- no API key required"
        }
        default {
            $modelOverride = "mock"
            Write-Warn "Mock mode -- $($script:BrandName) runs without real AI. Add a key to .env later."
        }
    }

    # OpenAI for embeddings (optional regardless of primary provider) -- skip
    # asking again if OpenAI was already entered above as the primary provider.
    if ($openaiKey -eq "") {
        Write-Host ""
        $openaiKey = Read-SecretHost "  OpenAI API key for embeddings (optional, improves memory search)"
    }

    # Perplexity (optional) -- real-time web search grounding for research/
    # fact-checking skills. Independent of the primary LLM provider.
    Write-Host ""
    $perplexityKey = Read-SecretHost "  Perplexity API key (optional, real-time web research)"

    # Email delivery (optional). Without a real provider, trial and licence
    # reminders, approval alerts and briefings are only written to the log; they
    # still appear in the app and, when set up, on Telegram.
    Write-Host ""
    Write-Host "  Email delivery (trial and license reminders, approval alerts, briefings):" -ForegroundColor White
    Write-Host "  1) Skip -- reminders appear in the app and via Telegram only" -ForegroundColor Cyan
    Write-Host "  2) SendGrid (needs an API key and a sender address verified in SendGrid)" -ForegroundColor Cyan
    Write-Host ""
    $emailChoice = Read-Host "  Select email option [1-2] (default: 1)"
    $emailProvider    = "mock"
    $sendgridKey      = ""
    $emailFromAddress = ""
    if ($emailChoice -eq "2") {
        # Input is hidden; the key is never echoed or logged.
        $sendgridSecure = Read-Host "  SendGrid API key (input hidden)" -AsSecureString
        $sendgridKey = [System.Net.NetworkCredential]::new("", $sendgridSecure).Password
        $emailFromAddress = (Read-Host "  Sender address verified in SendGrid").Trim()
        if ($sendgridKey -match '^[A-Za-z0-9._-]+$' -and $emailFromAddress -match '^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$') {
            $emailProvider = "sendgrid"
            Write-Ok "Email: SendGrid for reminders, approval alerts and briefings"
        } else {
            Write-Warn "A valid SendGrid API key and sender address are both needed -- email stays off."
            $sendgridKey = ""
            $emailFromAddress = ""
        }
    } else {
        Write-Info "Email skipped -- reminders appear in the app and via Telegram only. To add email later, the administrator sets the e-mail service in the app under Settings, or run: .\installer\install.ps1 -Reconfigure"
    }

    # Voice: STT (speech-to-text) + TTS (spoken responses). Both default to
    # "mock" (voice silently disabled) unless configured here -- real gap found
    # live: this step didn't exist at all, so every fresh install shipped with
    # voice off even after the v4.52.0 Voice Operating Layer made it a real,
    # central way to operate ErezAgent, not just a chat window.
    Write-Host ""
    Write-Host "  Voice (speech-to-text + spoken responses):" -ForegroundColor White
    Write-Host "  1) ElevenLabs (best quality speech, needs an API key)" -ForegroundColor Cyan
    Write-Host "  2) OpenAI (speech-to-text and spoken responses, needs your OpenAI API key)" -ForegroundColor Cyan
    Write-Host "  3) Voicebox (local/self-hosted, free, needs a URL to your own instance)" -ForegroundColor Cyan
    Write-Host "  4) Skip -- no voice for now" -ForegroundColor Cyan
    Write-Host ""
    $voiceChoice = Read-Host "  Select voice option [1-4] (default: 4)"
    if ($voiceChoice -eq "") { $voiceChoice = "4" }

    $ttsProvider        = "mock"
    $sttProvider        = "mock"
    $elevenLabsKey      = ""
    $elevenLabsVoiceId  = ""
    $voiceboxApiUrl     = "http://voicebox:17493"

    switch ($voiceChoice) {
        "1" {
            $elevenLabsKey = Read-SecretHost "  ElevenLabs API key"
            if ($elevenLabsKey -eq "") {
                Write-Warn "No ElevenLabs key entered -- voice stays off."
            } else {
                $elevenLabsVoiceId = Read-Host "  ElevenLabs voice ID (leave blank to use their default voice)"
                $ttsProvider = "elevenlabs"
                $sttProvider = if ($openaiKey -ne "") { "openai" } else { "mock" }
                if ($sttProvider -eq "mock") {
                    Write-Warn "No OpenAI key on file -- spoken responses will work, but speech-to-text (the mic) won't until you add one."
                }
                Write-Ok "Voice: ElevenLabs for speech$(if ($sttProvider -eq 'openai') { ', OpenAI for the mic' })"
            }
        }
        "2" {
            if ($openaiKey -eq "") {
                $openaiKey = Read-SecretHost "  OpenAI API key (used for both speech-to-text and spoken responses)"
            }
            if ($openaiKey -eq "") {
                Write-Warn "No OpenAI key entered -- voice stays off."
            } else {
                $ttsProvider = "openai"
                $sttProvider = "openai"
                Write-Ok "Voice: OpenAI for both the mic and spoken responses"
            }
        }
        "3" {
            $voiceboxPrompt = Read-Host "  Voicebox URL (default: http://voicebox:17493)"
            if ($voiceboxPrompt -ne "") { $voiceboxApiUrl = $voiceboxPrompt }
            $ttsProvider = "voicebox"
            $sttProvider = "voicebox"
            Write-Ok "Voice: Voicebox ($voiceboxApiUrl) for both the mic and spoken responses"
        }
        default {
            Write-Info "Voice skipped -- to turn it on later, the administrator sets voice in the app under Settings, or run: .\installer\install.ps1 -Reconfigure"
        }
    }

    Write-Host ""

    # -- Step 4: Backup destination ------------------------------------------------
    Write-Host "Step 4/7  Backup and recovery" -ForegroundColor White
    Write-Hr
    Write-Host ""
    Write-Host "  Protection against losing this computer is set up in the application, not here:" -ForegroundColor White
    Write-Host "  after you sign in, finish the 'Protect your business' step. It creates your recovery key and" -ForegroundColor White
    Write-Host "  stores encrypted recovery points somewhere other than this computer. Everything below is optional" -ForegroundColor White
    Write-Host "  and only saves typing later; no connection is tested here (the application tests it on first start)." -ForegroundColor White
    Write-Host ""
    # The answer becomes BACKUP_HOST_PATH (the folder docker-compose.yml mounts at /backups, where recovery points are
    # assembled). It must be a full path that can be created and written to and that has room (Test-BackupHostPath);
    # blank keeps the installation's own .\backups folder.
    do {
        $backupHostPath = Read-Host "  Local folder for backup archives (blank for the default .\backups)"
        $backupHostValid = ($backupHostPath -eq "")
        if (-not $backupHostValid) {
            $backupCheck = Test-BackupHostPath -Path $backupHostPath
            if ($backupCheck.Ok) {
                $backupHostPath = $backupCheck.Path
                $backupHostValid = $true
                if ($backupCheck.Warning) { Write-Warn $backupCheck.Warning }
                Write-Ok "Backup archives will be stored at $backupHostPath"
            } else {
                Write-Warn "$($backupCheck.Message) Enter another folder, or leave it blank for the default .\backups."
            }
        }
    } until ($backupHostValid)
    if ($backupHostPath -eq "") { $backupHostPath = "./backups" }

    do {
        $recoveryExternalPath = Read-Host "  External folder for recovery points (a second disk, USB drive or mounted share; blank to skip)"
        $recoveryExternalValid = ($recoveryExternalPath -eq "")
        if (-not $recoveryExternalValid) {
            $safeRecoveryPath = ConvertTo-SafeRecoveryPath -Path $recoveryExternalPath
            if ($null -ne $safeRecoveryPath) {
                $recoveryExternalPath = $safeRecoveryPath
                $recoveryExternalValid = $true
            } else {
                Write-Warn "That folder name cannot be used: only letters, digits, space and . _ - / \ are allowed (no `$, #, quotes, or a colon other than after a drive letter). Enter another folder, or leave it blank to decide later in the application."
            }
        }
    } until ($recoveryExternalValid)
    if ($recoveryExternalPath -eq "") {
        $recoveryExternalPath = "./backups-external"
    } else {
        if (-not (Test-Path $recoveryExternalPath)) {
            try { New-Item -ItemType Directory -Force -Path $recoveryExternalPath | Out-Null }
            catch { Write-Warn "Could not create directory: $recoveryExternalPath -- it must exist before recovery points can be stored there." }
        }
        Write-Ok "Recovery points can be stored at $recoveryExternalPath"
    }
    # An S3-compatible bucket and its credentials are entered in the application (stored encrypted per destination),
    # not written to .env: the BACKUP_S3_* keys belong to the older Backup Center archive target and mean something else.

    # Optional connectors
    Write-Host ""
    $telegramToken  = Read-SecretHost "  Telegram bot token (optional -- for mobile approvals)"
    $telegramChatId = Read-Host "  Telegram owner chat ID (optional)"
    Write-Host ""
}

# -- Step 5: Configure .env -----------------------------------------------------
Write-Host "Step 5/7  Generating configuration" -ForegroundColor White
Write-Hr

. "$PSScriptRoot\lib\ensure-env-keys.ps1"
. "$PSScriptRoot\lib\known-env-keys.ps1"
. "$PSScriptRoot\lib\data-volume-ownership.ps1"
. "$PSScriptRoot\lib\verify-image-signatures.ps1"
. "$PSScriptRoot\lib\install-state.ps1"
. "$PSScriptRoot\lib\compose-project.ps1"

# A version the vendor withdrew is never installed (lib\self-update.ps1, loaded by verify-image-signatures.ps1).
$withdrawnProblem = Get-ReleaseWithdrawnProblem -TargetVersion $erezagentVersion
if ($withdrawnProblem) {
    Write-Fail $withdrawnProblem
    exit 1
}

# The Docker project name (lib\compose-project.ps1): a new .env gets erezagent; an existing installation keeps the
# name it already uses, recorded in .env when it is missing. When the folder and the data disagree (a renamed or
# moved folder), nothing is changed and the exact line to add is shown.
$pinMode = if (Test-Path ".env") { "existing" } else { "new" }
if (-not (Invoke-ComposeProjectPin -Mode $pinMode -Interactive (Test-InteractiveSession -NonInteractive ([bool]$NonInteractive)))) {
    Write-Fail "The installation was not changed (see above)."
    exit 1
}
# One Docker engine holds one ErezAgent installation (its containers have fixed names): stop here, before anything
# is written or started, when another one is on this engine.
if (-not (Test-ComposeProjectNoForeign -Project ([string]$env:COMPOSE_PROJECT_NAME))) {
    Write-Fail "The installation was not changed (see above)."
    exit 1
}

$redisPassword = ""   # initialised here; overwritten below if .env is generated
$adminPassword = ""
$skipEnv = $false
if ($envMode -eq "kept" -or $envMode -eq "unattended") {
    Write-Info "Keeping existing .env"
    $skipEnv = $true
    # A first installation from a .env someone brought: what the file leaves out or blank is filled in, with new
    # passwords and keys. An installation that holds data is never completed this way.
    Complete-SuppliedEnv -Path ".env" -Project ([string]$env:COMPOSE_PROJECT_NAME) -Version $erezagentVersion
    $ownerName = Get-EqCurrent -Key "OWNER_NAME" -Default "Owner"
    $modelOverride = Get-EqCurrent -Key "MODEL_PROVIDER_OVERRIDE"
    # v4.32.0 fix: this branch used to do nothing else, so any key a
    # later release added (most importantly SANDBOX_EXECUTOR_INTERNAL_TOKEN
    # and DOC_RENDERER_INTERNAL_TOKEN, both introduced after many real
    # installs already existed) never reached a kept .env at all -- only
    # a brand-new one got every key. Those two blank tokens mean
    # sandbox-executor/doc-renderer 401 their own internal auth check on
    # every call, forever, with no visible error outside their own
    # container logs. Same reconciliation upgrade.ps1 already runs on
    # every version bump, now also run here.
    Add-MissingEnvKeys -Path ".env" -Pairs $KnownEnvKeys
    Add-EnvVersionIfMissing -Path ".env" -Version $erezagentVersion
    # A blank LICENSE_PUBLIC_KEY written by an earlier installer gets the
    # shipped default; any value an operator set is kept.
    Set-BlankEnvKeys -Path ".env" -Pairs $FillIfBlankEnvKeys
    Repair-EnvSecrets -Path ".env"
    # The health check at the end signs in to Redis with the password the file holds.
    $redisPassword = Get-EqFileValue -Key "REDIS_PASSWORD"
}

if (-not $skipEnv) {
    if ((Test-Path ".env") -and $envMode -ne "restart") {
        $envBackup = Backup-ExistingEnvFile -Path ".env"
        if ($envBackup) {
            Write-Warn "The previous .env was saved as $envBackup. Keep it: credentials stored under its CREDENTIAL_ENCRYPTION_KEY cannot be read with the new key."
        } else {
            Write-Fail "The existing .env could not be backed up, so it was not replaced. Copy it somewhere safe, then run the installer again."
            exit 1
        }
    }
    Write-Info "Generating secure secrets..."
    $adminPassword  = New-AlphaSecret 24
    $apiKey         = New-AlphaSecret 48
    $encryptKey     = New-FernetKey
    $jwtSecret      = New-AlphaSecret 64
    $dbPassword     = New-AlphaSecret 28
    $redisPassword  = New-AlphaSecret 24
    $grafanaPass    = New-AlphaSecret 20
    # v4.0.1: was never generated on Windows installs, unlike install.sh --
    # meant every Windows customer's RLS enforcement (migration 205) silently
    # stayed inert (safe, but not the real per-tenant isolation v3.106.0 added)
    # unless an operator added these three lines by hand -- which is exactly
    # how a real customer ended up with a malformed, hand-typed value that
    # crashed the api container on the next `docker compose up`.
    $appDbPassword  = New-AlphaSecret 28
    $sandboxToken   = New-AlphaSecret 48
    $docRendererToken = New-AlphaSecret 48
    $playwrightMcpToken = New-AlphaSecret 48
    $dataGatewayToken = New-AlphaSecret 48

    # The Docker project name chosen before this .env was written (lib\compose-project.ps1): erezagent for a new
    # installation, or the name of the data found here.
    $composeProjectName = if ($env:COMPOSE_PROJECT_NAME) { $env:COMPOSE_PROJECT_NAME } else { "erezagent" }

    $envPath = Join-Path $PWD ".env"
    $templateAnswers = @{
        planLabel = $planLabel; planCode = $planCode; ownerName = $ownerName; domain = $domain; acmeEmail = $acmeEmail
        companyMarket = $companyMarket
        anthropicKey = $anthropicKey; googleKey = $googleKey; openaiKey = $openaiKey; deepseekKey = $deepseekKey
        xaiKey = $xaiKey; mistralKey = $mistralKey; modelOverride = $modelOverride; ollamaUrl = $ollamaUrl
        ollamaModel = $ollamaModel; perplexityKey = $perplexityKey; backupHostPath = $backupHostPath
        recoveryExternalPath = $recoveryExternalPath; emailProvider = $emailProvider
        emailFromAddress = $emailFromAddress; sendgridKey = $sendgridKey; telegramToken = $telegramToken
        telegramChatId = $telegramChatId; elevenLabsKey = $elevenLabsKey; elevenLabsVoiceId = $elevenLabsVoiceId
        ttsProvider = $ttsProvider; sttProvider = $sttProvider; voiceboxApiUrl = $voiceboxApiUrl
        composeProjectName = $composeProjectName; erezagentVersion = $erezagentVersion
        adminPassword = $adminPassword; apiKey = $apiKey; encryptKey = $encryptKey; jwtSecret = $jwtSecret
        dbPassword = $dbPassword; redisPassword = $redisPassword; grafanaPass = $grafanaPass
        appDbPassword = $appDbPassword; sandboxToken = $sandboxToken; docRendererToken = $docRendererToken
        playwrightMcpToken = $playwrightMcpToken; dataGatewayToken = $dataGatewayToken
    }
    $envLines = @(New-EnvTemplateLines @templateAnswers)

    # Created empty and restricted first, so the secrets are never in a file
    # that inherits the folder's permissions.
    if (-not (Test-Path $envPath)) { New-Item -ItemType File -Path $envPath -Force | Out-Null }
    Protect-EnvFile -Path $envPath -Quiet
    # UTF-8 WITHOUT a byte-order mark: [System.Text.Encoding]::UTF8 writes one on Windows PowerShell 5.1, which
    # becomes part of the first key's name for the readers that do not strip it (defect I6).
    [System.IO.File]::WriteAllLines($envPath, $envLines, (New-Object System.Text.UTF8Encoding($false)))
    # Append every reconcilable key (lib/known-env-keys.ps1) the list above does
    # not write, with its safe default, so a fresh .env carries the same keys an
    # upgraded one does.
    Add-MissingEnvKeys -Path $envPath -Pairs $KnownEnvKeys
    Protect-EnvFile -Path $envPath
    Write-Ok ".env written to $envPath"

    # Real bug found live: this installer never wrote a root-level VERSION
    # file into the install directory (only upgrade.ps1 does, at the very
    # end of a successful run). Every fresh install's first-ever upgrade
    # attempt read that missing file as "unknown", which the compatibility
    # endpoint then hard-rejected -- permanently blocking the first upgrade
    # for every customer on every platform. Seed it here so upgrade.ps1's
    # Step 0 has a real version to validate against from day one.
    if ($erezagentVersion -ne "latest") {
        # Exactly the bytes of the release's own VERSION file: the version, no line ending, no byte-order mark.
        [System.IO.File]::WriteAllText((Join-Path $PWD "VERSION"), [string]$erezagentVersion, (New-Object System.Text.UTF8Encoding($false)))
        Write-Ok "VERSION file written ($erezagentVersion)"
    }

    # Real gap found live: this used to also generate docker-compose.override.yml
    # declaring a second, entirely unused "backupdata" named volume backed by a
    # driver_opts.device pointing at the raw Windows path -- but the actual
    # backup mount for both api and worker has only ever come from
    # docker-compose.yml's own `${BACKUP_HOST_PATH:-./backups}:/backups` bind
    # mount (BACKUP_HOST_PATH is written into .env a few steps above), which
    # already handles a Windows path correctly on its own. Nothing anywhere in
    # this codebase ever referenced "backupdata" -- confirmed by search -- so
    # this override file was pure dead weight, and a genuinely dangerous kind:
    # writing a raw Windows path into a double-quoted YAML string is invalid
    # YAML ("\B"/"\E" aren't real escape sequences), and even once escaped
    # correctly, a driver_opts.device bind trick is a Linux-native pattern that
    # Docker Desktop's Windows path-translation layer does not apply to the
    # way it does for an ordinary bind mount -- a real, live source of
    # "service ... refers to undefined volume ..." failures on both install
    # and every later upgrade (the file sits on disk and auto-loads). Removed
    # entirely rather than re-escaped again: the one working mechanism is
    # simpler, already correct, and needs no separate file.
}

# The License Agreement accepted at the start of this run (lib\legal-acceptance.ps1).
if ($null -ne $script:LegalAcceptance) {
    if (-not (Get-Command Set-EnvValue -ErrorAction SilentlyContinue)) { . "$PSScriptRoot\lib\ensure-env-keys.ps1" }
    Set-LegalAcceptanceEnv -Path ".env" -Acceptance $script:LegalAcceptance
}

# The one-time activation code from the customer portal: the application uses it once at its first start.
if ($script:InstallActivationCode) {
    Set-EnvActivationCode -Path ".env" -Code $script:InstallActivationCode
    Write-Ok "Activation code saved: $($script:BrandName) connects to your subscription when it starts."
}

# Real gap found live: removing the generator above (and upgrade.ps1's
# matching self-heal) does nothing for someone re-running install.ps1 over
# an install directory that already has a broken docker-compose.override.yml
# on disk from an earlier attempt -- confirmed live: a customer kept their
# existing .env (answered "N" to overwrite) and hit the exact same "service
# worker refers to undefined volume ..." failure at Step 6's `docker compose
# pull`, because this install run never touched the stale file at all. Same
# self-heal as upgrade.ps1: only ever removes a file matching install.ps1's
# own known-generated shape (its exact header comment), never a customer's
# own hand-written override.yml for something unrelated.
if (Test-Path "docker-compose.override.yml") {
    $overrideContent = Get-Content -Raw "docker-compose.override.yml"
    if ($overrideContent -match [regex]::Escape("# docker-compose.override.yml -- generated by install.ps1") -and
        $overrideContent -match "backupdata") {
        Remove-Item "docker-compose.override.yml" -Force
        Write-Ok 'Removed an obsolete, unused docker-compose.override.yml (backup volume) left over from an earlier install attempt -- it was never actually needed and could break docker compose commands.'
    }
}

# The read-only copy of the host files the application cannot see (mounted at /install-state).
Write-InstallStateMirror -InstallerDir $PSScriptRoot -Version $erezagentVersion

Write-Host ""

# -- Step 6: Pull images and start ---------------------------------------------
Write-Host "Step 6/7  Starting $($script:BrandName)" -ForegroundColor White
Write-Hr
Write-Host ""
Write-Info "Pulling Docker images from GHCR (this may take several minutes on first run)..."
Write-Host ""

# A dropped connection is retried (three attempts); a download that still fails stops the installation here
# instead of starting with images missing.
$pull = Invoke-ComposePullWithRetry
if (-not $pull.Ok) {
    Write-Fail (Get-PullFailureMessage -Kind $pull.Kind -Version $erezagentVersion -Upgrade $false)
    Write-Fail "Your settings were saved in .env. Run .\installer\install.ps1 again and choose 1 (keep my settings and review them)."
    exit 1
}
Write-Ok "Images downloaded."

# The images just downloaded must be the ones the build server built for this release (the signed build
# list), before this install trusts and runs them -- see lib/verify-image-signatures.ps1.
if (-not (Test-ImageSignatures -Version $erezagentVersion)) {
    Write-Fail "The downloaded images could not be verified (see the lines above), so nothing was started. Do not bypass this check."
    exit 1
}

# The optional Android build image (see lib/android-image.ps1): downloaded
# only when it was asked for or is already in use here. Never fatal: the
# sandbox downloads it the first time an Android app is built.
Invoke-AndroidImageStep -Version $erezagentVersion

# Real host-capability probe, not a filesystem guess: this asks the Docker
# DAEMON itself whether /dev/kvm is passable to a container -- the exact
# same check sandbox_manager.py::_check_kvm_device_available() makes at
# real build time, so this reports the real, honest answer for this host
# (works the same way whether the daemon's host is bare-metal Linux, a
# cloud VM, or Docker Desktop's own WSL2/Hyper-V backend on Windows).
# Purely informational -- never blocks install.
$ErrorActionPreference = "Continue"
docker run --rm --device /dev/kvm alpine:3.20 true 2>$null | Out-Null
$kvmAvailable = ($LASTEXITCODE -eq 0)
$ErrorActionPreference = "Stop"
if ($kvmAvailable) {
    Write-Ok "Hardware-accelerated Android emulation available (/dev/kvm detected)."
} else {
    Write-Warn "/dev/kvm not available on this host -- Android builds will still work, but emulator verification will run in slower software-rendering mode."
}

Write-Host ""
Write-Info "Checking for legacy data volumes..."
Copy-LegacyDataVolumes

Write-Host ""
Write-Info "Starting database and Redis..."
$ErrorActionPreference = "Continue"
docker compose up -d db redis
$upExitCode = $LASTEXITCODE
$ErrorActionPreference = "Stop"

if ($upExitCode -ne 0) {
    Write-Fail "docker compose up failed. Check logs: docker compose logs"
    exit 1
}

Repair-DataVolumeOwnership -ComposeFile "docker-compose.yml"

function Wait-Healthy {
    # v4.32.0: same real, live cold-start timing bug found and fixed in
    # upgrade.ps1/upgrade.sh -- 90s undershoots how long a cold-started api
    # container can genuinely take under real resource contention (see
    # docker-compose.yml's api healthcheck comment, and upgrade.ps1's
    # matching Step 7 fix). This loop's own result is discarded by its
    # caller (`| Out-Null`), so a timeout here was never fatal to the
    # install -- but it printed a misleading yellow "TIMEOUT" on a
    # first-time customer's very first run for a container that was
    # actually still starting normally, not failing.
    param([string]$ServiceName, [int]$MaxSeconds = 300)
    $attempts = [Math]::Ceiling($MaxSeconds / 3)
    Write-Host "  $ServiceName " -NoNewline
    for ($i = 0; $i -lt $attempts; $i++) {
        $ErrorActionPreference = "Continue"
        $cid = docker compose ps -q $ServiceName 2>$null
        if ($cid) {
            $status = docker inspect --format="{{.State.Health.Status}}" $cid 2>$null
            if ($status -eq "healthy") {
                $ErrorActionPreference = "Stop"
                Write-Host " OK" -ForegroundColor Green
                return $true
            }
            if ($status -eq "unhealthy") {
                $ErrorActionPreference = "Stop"
                Write-Host " UNHEALTHY" -ForegroundColor Red
                return $false
            }
        }
        $ErrorActionPreference = "Stop"
        Write-Host "." -NoNewline
        Start-Sleep 3
    }
    Write-Host " TIMEOUT" -ForegroundColor Yellow
    return $false
}

Write-Host ""
Write-Info "Waiting for database and Redis to become healthy..."
foreach ($svc in @("db", "redis")) {
    Wait-Healthy $svc | Out-Null
}

# v4.71.0: reconciled with install.sh's ordering -- migrations now run via a
# throwaway container BEFORE the full stack starts, not after api is already
# up. Fails fast with a real error instead of starting every other service
# first and only then discovering migrations are broken. entrypoint.sh's own
# automatic migration-on-boot stays as the defense-in-depth backstop either
# way (see backend/api/entrypoint.sh).
Write-Host ""
Write-Info "Running database migrations..."
$ErrorActionPreference = "Continue"
docker compose run --rm --no-deps api alembic upgrade head
$migrateCode = $LASTEXITCODE
$ErrorActionPreference = "Stop"
if ($migrateCode -eq 0) {
    Write-Ok "Migrations applied"
} else {
    Write-Fail "Migration command returned exit code $migrateCode. Check: docker compose logs api"
    exit 1
}

Write-Host ""
Write-Info "Starting all services..."
$ErrorActionPreference = "Continue"
docker compose up -d
$upExitCode2 = $LASTEXITCODE
$ErrorActionPreference = "Stop"

if ($upExitCode2 -ne 0) {
    Write-ApiStartProblem
    Write-Fail "docker compose up failed. Check logs: docker compose logs"
    exit 1
}

# A re-run over a running install: a container reads its configuration only when
# it starts.
Restart-RefreshedInfrastructure

Write-Host ""
Write-Info "Waiting for services to become healthy (up to 5 minutes)..."
foreach ($svc in @("db", "redis", "api")) {
    if (-not (Wait-Healthy $svc)) {
        if ($svc -eq "api") { Write-ApiStartProblem }
    }
}

Write-Host ""

# -- Step 7: Health check ------------------------------------------------------
Write-Host "Step 7/7  Health check" -ForegroundColor White
Write-Hr
Write-Host ""
Write-Info "Testing system health..."
Start-Sleep 5

$apiPortConfigured = Get-ConfiguredPort -EnvFile ".env" -Key "API_PORT" -Default 8000
$frontendPortConfigured = Get-ConfiguredPort -EnvFile ".env" -Key "FRONTEND_PORT" -Default 3000
$ErrorActionPreference = "Continue"
$apiOnline = $false
try {
    $r = Invoke-WebRequest -Uri "http://localhost:$apiPortConfigured/api/health" -UseBasicParsing -TimeoutSec 8
    if ($r.StatusCode -eq 200) { Write-Ok "API Backend         Online"; $apiOnline = $true }
    else { Write-Warn "API Backend         HTTP $($r.StatusCode)" }
} catch { Write-Warn "API Backend         not reachable yet (may still be starting)" }

try {
    $r = Invoke-WebRequest -Uri "http://localhost:$frontendPortConfigured" -UseBasicParsing -TimeoutSec 8
    if ($r.StatusCode -eq 200) { Write-Ok "Frontend            Online" }
    else { Write-Warn "Frontend            HTTP $($r.StatusCode)" }
} catch { Write-Warn "Frontend            not reachable yet" }

docker compose exec -T db pg_isready -U erezagent 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) { Write-Ok "PostgreSQL          Ready" } else { Write-Warn "PostgreSQL          not ready" }

$redisPing = if ($redisPassword -ne "") {
    docker compose exec -T redis redis-cli -a $redisPassword ping 2>$null
} else {
    docker compose exec -T redis redis-cli ping 2>$null
}
if ($redisPing -eq "PONG") { Write-Ok "Redis               Ready" } else { Write-Warn "Redis               not ready" }
$ErrorActionPreference = "Stop"

# -- Summary -------------------------------------------------------------------
Write-Host ""
Write-Hr
Write-Host ""
if ($apiOnline) {
    Write-Host "  $($script:BrandName) is running. Welcome, $ownerName!" -ForegroundColor Green
} else {
    # Not a success message while the API has not answered: say what to check instead.
    Write-Host "  $($script:BrandName) is installed but has not finished starting yet. Wait a few minutes, then open the dashboard below." -ForegroundColor Yellow
    Write-Host "  If it still does not open, run: docker compose ps   and   docker compose logs api" -ForegroundColor Yellow
}
Write-Host ""
Write-Host "  Dashboard:    " -NoNewline; Write-Host "http://localhost:$frontendPortConfigured" -ForegroundColor Cyan
Write-Host "  API Docs:     " -NoNewline; Write-Host "http://localhost:$apiPortConfigured/docs" -ForegroundColor Cyan
Write-Host "  Grafana:      " -NoNewline; Write-Host "http://localhost:3001  (admin / see GRAFANA_ADMIN_PASSWORD in .env)" -ForegroundColor Cyan
# The password is never printed: it stays in .env (readable only by this account and Administrators).
$adminUserShown = Get-EqFileValue -Key "ADMIN_USERNAME"
Write-Host "  Login:        " -NoNewline; Write-Host "$(if ($adminUserShown) { $adminUserShown } else { 'admin' }) / the ADMIN_PASSWORD value in .env (in this folder; it is never shown here)" -ForegroundColor Cyan
Write-Host "  First start:  the API can take a couple of minutes to prepare the database" -ForegroundColor DarkGray
Write-Host "  License:      a purchased license is a signed file; paste it in Settings > Platform License (it is verified before it is accepted)" -ForegroundColor DarkGray
$emailProviderShown = ""
if (Test-Path ".env") {
    $emailLine = Select-String -Path ".env" -Pattern '^EMAIL_PROVIDER=' | Select-Object -First 1
    if ($emailLine) { $emailProviderShown = ($emailLine.Line -replace '^EMAIL_PROVIDER=', '').Trim() }
}
if ($emailProviderShown -eq "sendgrid" -or $emailProviderShown -eq "gmail") {
    Write-Host "  Reminders:    trial and license reminders (14, 7, 3 and 1 days before the end) are emailed through $emailProviderShown" -ForegroundColor DarkGray
} else {
    Write-Host "  Reminders:    trial and license reminders appear in the app and via Telegram only; to email them too, the administrator sets the e-mail service in the app under Settings, or run: .\installer\install.ps1 -Reconfigure" -ForegroundColor DarkGray
}
Write-Host ""
Write-Host "  IMPORTANT: Your admin password is ADMIN_PASSWORD in .env. Keep a copy of .env somewhere safe: it also holds" -ForegroundColor Yellow
Write-Host "  the key that protects your stored connections, until you finish 'Protect your business' in the application." -ForegroundColor Yellow
Write-Host ""

if ($modelOverride -eq "mock") {
    Write-Host "  Next steps (the AI runs in test mode, with no real answers):" -ForegroundColor Yellow
    Write-Host "  1. Run: .\installer\install.ps1 -Reconfigure   and enter your AI key at the AI question" -ForegroundColor White
    Write-Host "  2. It saves your settings and restarts the services; test mode is then switched off" -ForegroundColor White
    Write-Host "  3. The administrator can also add AI keys in the app, under Settings" -ForegroundColor White
} else {
    Write-Host "  Next steps:" -ForegroundColor Cyan
    Write-Host "  1. Open http://localhost:$frontendPortConfigured and log in" -ForegroundColor White
    Write-Host "  2. Complete the Setup Wizard (Getting Started -> Setup Wizard)" -ForegroundColor White
    Write-Host "  3. Connect Telegram for mobile approvals (Platform -> Connectors)" -ForegroundColor White
}
# A used activation code has no further purpose and is taken out of .env; one that is still waiting is taken out by
# the next upgrade (the Linux installer, which also runs inside WSL, takes it out in the background instead).
if (Test-ActivationCodeHeld -Path ".env") {
    if (Clear-UsedActivationCode -Path ".env") {
        Write-Host "  The activation code was used and has been removed from .env." -ForegroundColor White
    } else {
        Write-Host "  The activation code stays in .env until $($script:BrandName) has connected to your subscription (usually within 20 minutes)." -ForegroundColor White
        Write-Host "  The next upgrade removes it. To remove it sooner, clear the value of LICENSE_ACTIVATION_CODE in .env once Settings > Platform License shows your subscription." -ForegroundColor White
    }
}
Write-Host ""
Write-AndroidSummary
Write-Host ""
Write-Host "  Logs:  docker compose logs -f api" -ForegroundColor DarkGray
Write-Host "  Stop:  docker compose down" -ForegroundColor DarkGray
Write-Host "  Start: docker compose up -d" -ForegroundColor DarkGray
Write-Host ""
