# recover.ps1 -- "Recover an existing environment" for Windows (docs/100 section 9).
#
#   .\install.ps1 -Recover [-NonInteractive] [-Yes] [-Point <id>] [-Resume] [-UseInstallerVersion] [-KeepWork] [-ReplaceExistingVolumes] [-Force]
#                          [-SkipHardwareCheck] [-SkipPortCheck] [-AllowUnsupportedWindows] [-AcceptEula -AcceptedBy <name>]
#
# The License Agreement is accepted first (install.ps1, lib\legal-acceptance.ps1); the acceptance is written into the .env
# this recovery builds, in place of any record the recovery point carried.
#
# PowerShell counterpart to recover.sh: the same 13 steps, the same one-shot containers
# (backend/api/scripts/recover.py), the same JSON lines. Inputs, nothing else: where the recovery points
# are (an S3-compatible bucket with its credentials, or a folder) and the recovery key.
#
# Every stop is safe and resumable: nothing is written to a database that already holds data, the work
# folder .\.recover-work is reused on the next run (-Resume), the recovery key and the bucket secret are asked
# for again and are never written to disk, and are placed in this window's environment only while a recovery
# container is started. The decrypted point is removed whenever the run stops; only the key-check record and the
# project-data result stay (in .\.recover-work\kept) so that a resumed run checks the credential key and keeps
# its report. A recovery that finishes with steps still to do ends with exit code 2. The .env is written UTF-8
# WITHOUT a byte-order mark, with CRLF line endings, by the engine itself (the container), so the encoding does
# not depend on the PowerShell version.
#
# Environment variables for unattended use (same names as recover.sh):
#   EREZAGENT_RECOVER_DEST_KIND (s3|r2|folder; r2 is Cloudflare R2), EREZAGENT_RECOVER_S3_ENDPOINT / _BUCKET / _REGION /
#   _PREFIX / _PATH_STYLE / _ACCESS_KEY / _SECRET_KEY, EREZAGENT_RECOVER_FOLDER, EREZAGENT_RECOVER_KEY,
#   Cloudflare R2 (DEST_KIND=r2): EREZAGENT_RECOVER_R2_ACCOUNT_ID (32 lowercase hex characters) and
#   EREZAGENT_RECOVER_R2_JURISDICTION (default | eu | fedramp); the bucket, the folder and the R2 token's Access Key ID and
#   Secret Access Key use the _S3_ variables; the endpoint is worked out from the account and the jurisdiction, the
#   region is "auto" and the addressing is path-style,
#   EREZAGENT_RECOVER_POINT, EREZAGENT_RECOVER_DOMAIN / _API_PORT / _FRONTEND_PORT / _BACKUP_PATH / _ACME_EMAIL (the
#   e-mail of the HTTPS certificate, asked only for a real domain),
#   EREZAGENT_RECOVER_ALLOW_INSECURE_S3=1 (the drill's local container only), EREZAGENT_RECOVER_DOCKER_NETWORK.
#
# $script:RecoverDockerRunner runs `docker <args>` and returns the stdout lines (exit code in $LASTEXITCODE);
# tests replace it. Requires Write-Info / Write-Ok / Write-Warn / Write-Fail, Protect-EnvFile, Add-MissingEnvKeys,
# Set-BlankEnvKeys, Test-DockerReady, Test-ComposeVersion, Test-ImageSignatures, Write-InstallStateMirror,
# Wait-Healthy (optional), Get-ConfiguredPort from the calling script and its libraries.

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

# The libraries the preflight needs. install.ps1's Recover block does not load them, so they are loaded here, at file
# level (a function would keep them to itself).
foreach ($recoverLib in @("host-preflight.ps1", "disk-preflight.ps1", "compose-project.ps1")) {
    $recoverLibPath = Join-Path $PSScriptRoot $recoverLib
    if (Test-Path -LiteralPath $recoverLibPath) { . $recoverLibPath }
}

$script:RecoverWorkDir = ".recover-work"
$script:RecoverRegistry = "ghcr.io/erezrozenbaum"
$script:RecoverNonInteractive = $false
$script:RecoverYes = $false
$script:RecoverResume = $false
$script:RecoverKeepWork = $false
# True: a Docker volume of a deployed project that already holds data on this machine is replaced by the point's
# data; the default leaves it as it is and lists it for the owner's decision (docs/100 section 22.6).
$script:RecoverReplaceVolumes = $false
# What the summary says about project data; a failure or an unrestored volume replaces it (docs/100 section 22.6).
$script:RecoverVolumesNote = "put back into Docker volumes where the point held it; no project is started"
$script:RecoverVolumesWarn = ""
$script:RecoverForce = $false
$script:RecoverUseInstallerVersion = $false
$script:RecoverPointWanted = ""
$script:RecoverLastError = ""
$script:RecoverLastCode = ""
$script:RecoverOut = @()
$script:RecoverWorkAbs = ""
$script:RecoverFolderAbs = ""
$script:RecoverLog = ""
$script:RecoverImage = ""
$script:RecoverStartedAt = $null
$script:RecoverInstallerVersion = ""
$script:RecoverTargetVersion = ""
# The recovery key and the bucket credentials live in this table, never in this window's environment: they are put there
# only while a recovery container is started (Invoke-RecoverDocker) and put back as they were afterwards.
$script:RecoverSecrets = @{}
$script:RecoverSecretNames = @("EREZAGENT_RECOVER_KEY", "EREZAGENT_RECOVER_S3_ACCESS_KEY", "EREZAGENT_RECOVER_S3_SECRET_KEY")
# What this window held for the variables the recovery sets, so that every way out restores it.
$script:RecoverScopedNames = @("EREZAGENT_RECOVER_KEY", "EREZAGENT_RECOVER_S3_ACCESS_KEY", "EREZAGENT_RECOVER_S3_SECRET_KEY", "EREZAGENT_RECOVER_MODE", "COMPOSE_PROJECT_NAME")
$script:RecoverEnvOriginal = @{}
$script:RecoverProject = ""
$script:RecoverOwnerHint = ""
$script:RecoverDomain = "localhost"
# Steps that did not finish although the data is back: what is missing, and the command that finishes it.
$script:RecoverPendingWhat = @()
$script:RecoverPendingFix = @()

# Windows PowerShell 5.1 ends a script that runs under $ErrorActionPreference = "Stop" with NativeCommandError when a
# native command whose error stream is redirected writes one line to it, even at exit code 0; docker compose prints its
# progress there. The runner therefore sets "Continue" itself, so every caller is safe, and puts the old value back.
$script:RecoverDockerRunner = {
    param([string[]]$DockerArgs)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        # The error stream is appended to the log as UTF-8 text: `2>>` would write UTF-16 on Windows PowerShell 5.1.
        & docker @DockerArgs 2>&1 | ForEach-Object {
            if ($_ -is [System.Management.Automation.ErrorRecord]) {
                if ($script:RecoverLog) {
                    [System.IO.File]::AppendAllText($script:RecoverLog, ([string]$_.Exception.Message + "`n"), (New-Object System.Text.UTF8Encoding($false)))
                }
            } else {
                $_
            }
        }
    } finally {
        $ErrorActionPreference = $previous
    }
}

# A stop the recovery itself chose (plain English message, nothing half-written). Thrown as an ordinary
# exception whose message carries this prefix, so it does not depend on a PowerShell class living across
# dot-sourcing.
$script:RecoverStopPrefix = "RecoverStop::"

function Stop-Recovery {
    param([string]$Message)
    throw [System.Exception]::new($script:RecoverStopPrefix + $Message)
}

# -- small helpers ------------------------------------------------------------

function ConvertFrom-RecoverLine {
    param([string]$Line)
    try { return ($Line | ConvertFrom-Json -ErrorAction Stop) } catch { return $null }
}

function Get-RecoverState {
    param([string]$Key)
    $file = Join-Path $script:RecoverWorkDir "state"
    if (-not (Test-Path $file)) { return "" }
    # The state file is UTF-8 (Set-RecoverState writes it so); Windows PowerShell 5.1 reads a file without a BOM as the
    # ANSI code page unless told otherwise, which turns a Hebrew folder name into garbage.
    $line = Select-String -Path $file -Encoding UTF8 -Pattern ("^" + [regex]::Escape($Key) + "=") | Select-Object -Last 1
    if ($line) { return ($line.Line -replace ("^" + [regex]::Escape($Key) + "="), "").Trim() }
    return ""
}

function Set-RecoverState {
    param([string]$Key, [string]$Value)
    if (-not (Test-Path $script:RecoverWorkDir)) { return }
    $file = Join-Path $script:RecoverWorkDir "state"
    $kept = @()
    if (Test-Path $file) { $kept = @(Get-Content $file -Encoding UTF8 | Where-Object { $_ -notmatch ("^" + [regex]::Escape($Key) + "=") }) }
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path $PWD $file), ((@($kept) + "$Key=$Value") -join "`n") + "`n", $utf8)
}

function Test-RecoverStepDone { param([string]$Step) return ((Get-RecoverState "done_$Step") -eq "1") }
function Set-RecoverStepDone { param([string]$Step) Set-RecoverState "done_$Step" "1" }

function Test-SemverText { param([string]$Text) return [bool]($Text -match '^\d+\.\d+\.\d+$') }

function Test-VersionGreater {
    param([string]$A, [string]$B)
    if (-not (Test-SemverText $A) -or -not (Test-SemverText $B)) { return $false }
    return ([version]$A -gt [version]$B)
}

function Get-HumanAge {
    param([double]$Seconds)
    if ($Seconds -lt 0) { return "an unknown time" }
    $span = [TimeSpan]::FromSeconds($Seconds)
    if ($span.Days -gt 0) { return "$($span.Days) day(s) $($span.Hours) hour(s)" }
    if ($span.Hours -gt 0) { return "$($span.Hours) hour(s) $($span.Minutes) minute(s)" }
    return "$([int]$span.TotalMinutes) minute(s)"
}

function Write-Utf8NoBom {
    param([string]$Path, [string]$Text)
    $full = if ([System.IO.Path]::IsPathRooted($Path)) { $Path } else { Join-Path $PWD $Path }
    [System.IO.File]::WriteAllText($full, $Text, (New-Object System.Text.UTF8Encoding($false)))
}

function Get-RecoverSwitch {
    param([string]$Name)
    $variable = Get-Variable -Name $Name -ErrorAction SilentlyContinue
    if ($null -eq $variable) { return $false }
    return [bool]$variable.Value
}

# The command that continues this recovery.
function Get-RecoverResumeCommand {
    if (Test-Path -LiteralPath "installer\install.ps1") { return ".\installer\install.ps1 -Recover -Resume" }
    return ".\install.ps1 -Recover -Resume"
}

function Add-RecoverPending {
    param([string]$What, [string]$Fix)
    $script:RecoverPendingWhat += $What
    $script:RecoverPendingFix += $Fix
}

function Set-RecoverSecret {
    param([string]$Name, [string]$Value)
    $script:RecoverSecrets[$Name] = $Value
}

function Remove-RecoverSecret {
    param([string]$Name)
    $script:RecoverSecrets.Remove($Name)
}

function Get-RecoverSecret {
    param([string]$Name)
    if ($script:RecoverSecrets.ContainsKey($Name)) { return [string]$script:RecoverSecrets[$Name] }
    return ""
}

# Remembers what this window held before the recovery set anything (a caller that supplied the unattended variables
# gets them back exactly as they were).
function Save-RecoverEnvironment {
    $script:RecoverEnvOriginal = @{}
    foreach ($name in $script:RecoverScopedNames) {
        $script:RecoverEnvOriginal[$name] = [Environment]::GetEnvironmentVariable($name)
    }
}

function Restore-RecoverEnvironment {
    param([string[]]$Names)
    foreach ($name in $Names) {
        $original = $null
        if ($script:RecoverEnvOriginal.ContainsKey($name)) { $original = $script:RecoverEnvOriginal[$name] }
        [Environment]::SetEnvironmentVariable($name, $original, "Process")
    }
}

# The instant a recovery point was made, whatever PowerShell made of the text: PowerShell 7 turns an ISO date in JSON
# into a local DateTime, Windows PowerShell 5.1 leaves a string. Returns a DateTimeOffset (UTC) or $null.
function ConvertTo-RecoverUtc {
    param($Value)
    if ($null -eq $Value) { return $null }
    if ($Value -is [datetime]) { return [datetimeoffset]::new($Value.ToUniversalTime()) }
    $parsed = [datetimeoffset]::MinValue
    $styles = [System.Globalization.DateTimeStyles]::AssumeUniversal
    if ([datetimeoffset]::TryParse([string]$Value, [System.Globalization.CultureInfo]::InvariantCulture, $styles, [ref]$parsed)) { return $parsed.ToUniversalTime() }
    return $null
}

# "2026-11-25 08:30:00" (UTC), or the text as given when it cannot be read.
function Format-RecoverTime {
    param($Value)
    $moment = ConvertTo-RecoverUtc $Value
    if ($null -eq $moment) { return [string]$Value }
    return $moment.ToString("yyyy-MM-dd HH:mm:ss", [System.Globalization.CultureInfo]::InvariantCulture)
}

# The ISO form that is kept in the state file and the summary.
function Get-RecoverPointCreated {
    param($Point)
    $moment = ConvertTo-RecoverUtc $Point.created_at
    if ($null -eq $moment) { return [string]$Point.created_at }
    return $moment.ToString("yyyy-MM-ddTHH:mm:ssZ", [System.Globalization.CultureInfo]::InvariantCulture)
}

# The recovery folder becomes RECOVERY_EXTERNAL_PATH in the .env and a volume of docker-compose.yml, written without
# quotes. Same rule as install.ps1: letters, digits, dot, slash, backslash, space, underscore and hyphen, an optional
# drive letter, no space at either end. Returns the path with forward slashes (compose accepts C:/folder), or $null.
# A network path (\\server\share) is refused too: Docker cannot use it as a volume.
function ConvertTo-RecoverSafePath {
    param([string]$Path)
    if ($Path -match '^(\\\\|//)') { return $null }
    if ($Path -ne $Path.Trim()) { return $null }
    $normalised = $Path -replace '\\', '/'
    if ($normalised -notmatch '^([A-Za-z]:)?[A-Za-z0-9._/ -]+$') { return $null }
    return $normalised
}

function Assert-RecoverExternalPath {
    param([string]$Path)
    if ($Path -match '^(\\\\|//)') {
        Stop-Recovery "The folder '$Path' is a network path (\\server\share). Docker cannot use it directly: map the share to a drive letter (for example Z:) and give that drive. Nothing was changed."
    }
    if ($null -eq (ConvertTo-RecoverSafePath -Path $Path)) {
        Stop-Recovery "The folder '$Path' cannot be used as the recovery folder: only letters, digits, space and . _ - / \ are allowed in its path (no `$, #, quotes, or a colon other than after a drive letter, and no space at either end). Copy the recovery points to a folder whose path uses only those characters and run the recovery again. Nothing was changed."
    }
}

# -- asking -------------------------------------------------------------------

function Read-RecoverAnswer {
    param([string]$Prompt, [string]$Default = "", [string]$EnvName = "")
    if ($EnvName) {
        $fromEnv = [Environment]::GetEnvironmentVariable($EnvName)
        if ($fromEnv) { return $fromEnv }
    }
    if ($script:RecoverNonInteractive) { return $Default }
    $suffix = if ($Default) { " [$Default]" } else { "" }
    $answer = Read-Host "  $Prompt$suffix"
    if ($answer) { return $answer }
    return $Default
}

function Read-RecoverSecret {
    param([string]$Prompt, [string]$EnvName)
    $fromEnv = [Environment]::GetEnvironmentVariable($EnvName)
    if ($fromEnv) { return $fromEnv }
    if ($script:RecoverNonInteractive) { Stop-Recovery "Unattended recovery needs $Prompt. Set $EnvName and run again." }
    $plain = $null
    try {
        $secure = Read-Host "  $Prompt (input hidden)" -AsSecureString
        $plain = [System.Net.NetworkCredential]::new("", $secure).Password
    } catch {
        $plain = Read-Host "  $Prompt"
    }
    return $plain
}

function Confirm-Recover {
    param([string]$Prompt)
    if ($script:RecoverYes -or $script:RecoverNonInteractive) { return $true }
    $answer = Read-Host "  $Prompt [y/N]"
    return ($answer -match '^(y|yes)$')
}

# -- running the recovery container -------------------------------------------

function Show-RecoverEvent {
    param($Record)
    if ($null -eq $Record) { return }
    switch ($Record.event) {
        "component_started" { Write-Info "  downloading $($Record.component) ..." }
        "component_verified" { Write-Info "  $($Record.component) verified ($($Record.seconds) s)" }
        "db_step" { Write-Info "  database: $($Record.step)" }
        "volume_restored" { Write-Info "  project data: $($Record.project) / $($Record.volume): $($Record.state)" }
        "files_restored" { Write-Info "  files: $($Record.component) ($($Record.files) file(s))" }
        "ownership_fixed" { Write-Info "  ownership fixed: $($Record.component)" }
        "check" {
            if ($Record.state -eq "failed") { Write-Warn "  check $($Record.name): FAILED -- $($Record.detail)" }
            else { Write-Info "  check $($Record.name): $($Record.state)" }
        }
        "epoch_written" { Write-Info "  destination epoch: $($Record.epoch)" }
        "review_items_created" { Write-Info "  records to review: $($Record.count)" }
        "report_failed" { Write-Warn "  the Recovery Report could not be stored ($($Record.error)); the application can build it later" }
        "sentinel_ok" { Write-Ok "  the credential encryption key opens the restored data" }
        "sentinel_absent" { Write-Warn "  $($Record.note)" }
        "owner_hint" { $script:RecoverOwnerHint = [string]$Record.email }
        "error" { $script:RecoverLastError = [string]$Record.message; $script:RecoverLastCode = [string]$Record.code }
    }
}

# Runs docker with the given arguments and shows each progress event as the container prints it; keeps every event in
# $script:RecoverOut and returns the exit code. The recovery key and the bucket credentials are in this process's
# environment only while the command runs (the container reads them by name), and are put back as they were afterwards.
function Invoke-RecoverDocker {
    param([string[]]$DockerArgs)
    $script:RecoverOut = @()
    $script:RecoverLastError = ""
    $script:RecoverLastCode = ""
    $exit = 1
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        foreach ($name in @($script:RecoverSecrets.Keys)) {
            [Environment]::SetEnvironmentVariable($name, [string]$script:RecoverSecrets[$name], "Process")
        }
        & $script:RecoverDockerRunner $DockerArgs | ForEach-Object {
            $text = "$_".Trim()
            if ($text) {
                $record = ConvertFrom-RecoverLine $text
                if ($null -ne $record) {
                    $script:RecoverOut += $record
                    Show-RecoverEvent $record
                }
            }
        }
        $exit = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previous
        Restore-RecoverEnvironment -Names $script:RecoverSecretNames
    }
    return $exit
}

function Get-RecoverPassEnvArgs {
    $args2 = @()
    foreach ($name in $script:RecoverSecretNames) {
        if (Get-RecoverSecret $name) { $args2 += @("-e", $name) }
    }
    if ([Environment]::GetEnvironmentVariable("EREZAGENT_RECOVER_ALLOW_INSECURE_S3")) { $args2 += @("-e", "EREZAGENT_RECOVER_ALLOW_INSECURE_S3") }
    return $args2
}

# Before the .env exists: a plain container of the api image.
function Invoke-RecoverPlain {
    param([string[]]$RecoverArgs)
    $dockerArgs = @("run", "--rm", "--entrypoint", "python")
    if ($env:EREZAGENT_RECOVER_DOCKER_NETWORK) { $dockerArgs += @("--network", $env:EREZAGENT_RECOVER_DOCKER_NETWORK) }
    if ($env:EREZAGENT_RECOVER_CA_BUNDLE) {
        if (-not (Test-Path -LiteralPath $env:EREZAGENT_RECOVER_CA_BUNDLE)) { Write-Fail "The CA bundle '$($env:EREZAGENT_RECOVER_CA_BUNDLE)' does not exist." }
        $dockerArgs += @("-v", "$((Resolve-Path -LiteralPath $env:EREZAGENT_RECOVER_CA_BUNDLE).ProviderPath):/recover-ca.pem:ro", "-e", "AWS_CA_BUNDLE=/recover-ca.pem")
    }
    $dockerArgs += @("-v", "$($script:RecoverWorkAbs):/work")
    if ($script:RecoverFolderAbs) { $dockerArgs += @("-v", "$($script:RecoverFolderAbs):/backups-external") }
    $dockerArgs += (Get-RecoverPassEnvArgs)
    $dockerArgs += @($script:RecoverImage, "/app/scripts/recover.py")
    $dockerArgs += $RecoverArgs
    return (Invoke-RecoverDocker $dockerArgs)
}

# After the .env exists: the compose project's api service, as root (the volumes belong to the application user).
function Invoke-RecoverCompose {
    param([string[]]$RecoverArgs, [string[]]$ExtraMounts = @())
    $dockerArgs = @("compose", "run", "--rm", "--no-deps", "-T", "--user", "root", "--entrypoint", "python")
    $dockerArgs += @("-v", "$($script:RecoverWorkAbs):/work")
    foreach ($mount in $ExtraMounts) { $dockerArgs += @("-v", $mount) }
    $dockerArgs += (Get-RecoverPassEnvArgs)
    $dockerArgs += @("api", "/app/scripts/recover.py")
    $dockerArgs += $RecoverArgs
    return (Invoke-RecoverDocker $dockerArgs)
}

function Stop-RecoverStep {
    param([string]$Step, [int]$ExitCode)
    $message = if ($script:RecoverLastError) { $script:RecoverLastError } else { "the recovery container stopped without saying why (see $($script:RecoverLog))" }
    switch ($ExitCode) {
        10 { Stop-Recovery "${Step}: the destination could not be reached. $message Check the address, the credentials and the network, then run again with -Resume." }
        12 { Stop-Recovery "${Step}: the recovery key is wrong for this recovery point. Nothing was downloaded or changed." }
        13 { Stop-Recovery "${Step}: $message The recovery point may be damaged; choose an earlier one with -Point." }
        15 { Stop-Recovery "${Step}: $message A part of the recovery point is missing at the destination; choose another one with -Point." }
        { $_ -in 11, 14, 16, 17 } { Stop-Recovery "${Step}: $message" }
        20 { Stop-Recovery "${Step}: $message Nothing was written. If this database is a leftover of an earlier attempt that is not this recovery, remove the 'pgdata' volume yourself (docker compose down, then docker volume rm <project>_pgdata) and run again." }
        default { Stop-Recovery "${Step}: $message Run again with -Resume to continue from here; the log is $($script:RecoverLog)." }
    }
}

# -- step 1: prerequisites ----------------------------------------------------

# The work folder holds the decrypted data of the recovery point until the recovery ends: on Windows only the
# current user, Administrators and SYSTEM may read it (the same three principals as the .env). Never fatal.
function Protect-RecoverWorkFolder {
    param([string]$Path)
    if ($env:OS -ne "Windows_NT") { return }
    try {
        $user = "$($env:USERDOMAIN)\$($env:USERNAME)"
        $previous = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        & icacls.exe $Path /inheritance:r /grant:r "${user}:(OI)(CI)F" "*S-1-5-32-544:(OI)(CI)F" "*S-1-5-18:(OI)(CI)F" 2>&1 | Out-Null
        $ErrorActionPreference = $previous
    } catch {
        Write-Warn "Could not restrict $Path to the current user (continuing): $($_.Exception.Message)"
    }
}

function Get-RecoverDockerMissingMessage {
    if (Get-Command Get-DockerMissingMessage -ErrorAction SilentlyContinue) { return (Get-DockerMissingMessage) }
    return "Docker is not installed on this computer. Install Docker Desktop (https://docs.docker.com/desktop/setup/install/windows-install/), start it once and wait until it says it is running, then run the recovery again."
}

# Containers with one of ErezAgent's fixed names (erezagent_*) that belong to another Docker project than $Project (or
# to none): Compose cannot create a second set of them. One text per container.
function Get-RecoverNameConflicts {
    param([string]$Project)
    $rows = @(& $script:RecoverDockerRunner @("ps", "-a", "--filter", "name=^erezagent_", "--format", '{{.Names}}|{{.Label "com.docker.compose.project"}}'))
    $found = @()
    foreach ($row in $rows) {
        $text = "$row".Trim()
        if (-not $text) { continue }
        $parts = $text -split '\|', 2
        $label = if ($parts.Count -gt 1) { $parts[1].Trim() } else { "" }
        if ($label -ne $Project) {
            $shown = if ($label) { $label } else { "not started by Docker Compose" }
            $found += "$($parts[0]) ($shown)"
        }
    }
    return $found
}

function Get-RecoverConflictMessage {
    param([string]$Shown)
    return "Another $($script:BrandName) installation (or a leftover of one) is on this computer: containers with $($script:BrandName)'s fixed names exist and belong to another Docker project ($Shown). Two installations cannot run side by side here, because the containers have fixed names. Stop and remove the other one first (in its folder: docker compose down), or run the recovery on another computer. Nothing was changed."
}

# The Docker project name this recovery runs under, by the one rule of lib\compose-project.ps1: a recovery on a computer
# with no ErezAgent containers and no ErezAgent data volumes is a new installation and gets "erezagent"; data of another
# name stops it with the reason. Containers with ErezAgent's fixed names that belong to another project stop it too.
function Select-RecoverProject {
    $script:RecoverProject = ""
    if ((Test-Path ".env") -and ((Get-RecoverState "done_env") -eq "1")) {
        $name = ""
        if (Get-Command Get-ComposeProjectEnvValue -ErrorAction SilentlyContinue) { $name = Get-ComposeProjectEnvValue -EnvFile ".env" }
        if (-not $name -and (Get-Command Get-ComposeProjectFolderName -ErrorAction SilentlyContinue)) { $name = Get-ComposeProjectFolderName }
        $script:RecoverProject = $name
    } elseif (Get-Command Resolve-ComposeProjectName -ErrorAction SilentlyContinue) {
        if (Resolve-ComposeProjectName -Mode new) {
            $script:RecoverProject = $script:ComposeProjectChosen
        } else {
            Stop-Recovery "$($script:ComposeProjectProblem) A recovery needs a Docker environment with no $($script:BrandName) in it: remove that installation first (in its folder: docker compose down, and docker volume rm for its volumes if you no longer need them), or run the recovery on another computer. Nothing was changed."
        }
    } else {
        $script:RecoverProject = "erezagent"
    }
    $clash = @(Get-RecoverNameConflicts $script:RecoverProject)
    if ($clash.Count -gt 0) { Stop-Recovery (Get-RecoverConflictMessage ($clash -join ", ")) }
    if ($script:RecoverProject) { $env:COMPOSE_PROJECT_NAME = $script:RecoverProject }
}

# Memory, processor cores, free disk where Docker keeps its data, and the ports the stack publishes, so a computer that
# cannot run ErezAgent is found before the key is asked for and before anything is restored (-SkipHardwareCheck, -Force
# and -SkipPortCheck are the same overrides as for an installation).
function Test-RecoverHost {
    if (Get-Command Test-PublishedPorts -ErrorAction SilentlyContinue) {
        if (-not (Test-PublishedPorts -ComposeFile "docker-compose.yml" -EnvFile ".env" -Skip (Get-RecoverSwitch "SkipPortCheck"))) {
            Stop-Recovery "A port $($script:BrandName) needs is in use (see above). Nothing was changed. Free the port and run the recovery again (to continue anyway: -SkipPortCheck)."
        }
    }
    if (Get-Command Test-HardwareFloor -ErrorAction SilentlyContinue) {
        $freeMb = $null
        $source = "the drive that holds Docker's data"
        if (Get-Command Get-DockerFreeMb -ErrorAction SilentlyContinue) {
            Get-DockerFreeMb
            $freeMb = $script:DiskFreeMb
            if ($script:DiskFreeSource) { $source = $script:DiskFreeSource }
        }
        if ($null -eq $freeMb) {
            try {
                $freeMb = ([System.IO.DriveInfo]::new([System.IO.Path]::GetPathRoot((Get-Location).ProviderPath))).AvailableFreeSpace / 1MB
                $source = "the drive of $((Get-Location).Path)"
            } catch { $freeMb = $null }
        }
        if (-not (Test-HardwareFloor -Mode install -DiskFreeMb $freeMb -DiskSource $source -Skip (Get-RecoverSwitch "SkipHardwareCheck") -ForceDisk $script:RecoverForce)) {
            Stop-Recovery "This computer is below what $($script:BrandName) needs (see above). Nothing was changed."
        }
    }
}

function Step-RecoverPrerequisites {
    Write-Info "Step 1/13 -- Checking prerequisites..."
    if (Get-Command Test-WindowsSupported -ErrorAction SilentlyContinue) {
        if (-not (Test-WindowsSupported -Override (Get-RecoverSwitch "AllowUnsupportedWindows"))) {
            Stop-Recovery "This version of Windows is not supported (see above). Nothing was changed."
        }
    }
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
        Stop-Recovery (Get-RecoverDockerMissingMessage)
    }
    if (-not (Test-ComposeVersion)) { Stop-Recovery $script:ComposeVersionFailMessage }
    if (-not (Test-DockerReady)) { Stop-Recovery $script:DockerPreflightMessage }
    Write-HostPrereqNotes
    if (-not (Test-Path (Join-Path $PWD "docker-compose.yml"))) {
        Stop-Recovery "docker-compose.yml not found in $PWD. Run this from the complete $($script:BrandName) release folder."
    }
    Write-Ok "Docker and Docker Compose answer."
    New-Item -ItemType Directory -Force -Path $script:RecoverWorkDir | Out-Null
    $script:RecoverWorkAbs = (Resolve-Path $script:RecoverWorkDir).ProviderPath
    Protect-RecoverWorkFolder -Path $script:RecoverWorkAbs
    $script:RecoverLog = Join-Path $script:RecoverWorkAbs "recover.log"
    if (-not (Test-Path $script:RecoverLog)) { New-Item -ItemType File -Path $script:RecoverLog -Force | Out-Null }
    if ((Test-Path ".env") -and ((Get-RecoverState "done_env") -ne "1")) {
        Stop-Recovery "This folder already holds an installation (.env). Recovery needs a folder with no .env; to continue an interrupted recovery here, run it again with -Resume."
    }
    Test-RecoverHost
    Select-RecoverProject
}

# -- step 2: destination ------------------------------------------------------

function Step-RecoverPullTool {
    Write-Info "Pulling the recovery tool ($($script:RecoverImage))..."
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $null = & $script:RecoverDockerRunner @("pull", $script:RecoverImage)
        $pulled = ($LASTEXITCODE -eq 0)
        if (-not $pulled) {
            $null = & $script:RecoverDockerRunner @("image", "inspect", $script:RecoverImage)
            $pulled = ($LASTEXITCODE -eq 0)
        }
    } finally {
        $ErrorActionPreference = $previous
    }
    if (-not $pulled) {
        Stop-Recovery "The recovery tool image $($script:RecoverImage) could not be downloaded. Check the internet connection."
    }
    Test-RecoverToolImage
}

# The digest recorded for a service image, or the manifest's own version, from the images-manifest.json that ships
# with this installer ("" when there is none).
function Get-RecoverManifestValue {
    param([string]$What)
    foreach ($candidate in @((Join-Path $PSScriptRoot "..\images-manifest.json"), "installer\images-manifest.json", "images-manifest.json")) {
        if (-not (Test-Path -LiteralPath $candidate)) { continue }
        try {
            $manifest = Get-Content -LiteralPath $candidate -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($What -eq "version") { return [string]$manifest.version }
            return [string]$manifest.images.$What.digest
        } catch {
            return ""
        }
    }
    return ""
}

# The recovery tool is the first image that receives the recovery key and the bucket secret, so it is verified
# before any container runs: against the signed build list of this release (Test-ImageSignatures; also cosign
# when installer/cosign.pub is published), and the image must carry the digest this installer's manifest records
# for it, when the manifest records one.
function Test-RecoverToolImage {
    if (-not (Test-ImageSignatures -Version $script:RecoverInstallerVersion -Services @("api"))) {
        Stop-Recovery "The recovery tool image $($script:RecoverImage) could not be verified (see the lines above), so the recovery key and the bucket secret are not given to it. Do not bypass this check."
    }
    $digest = Get-RecoverManifestValue "api"
    if ($digest -and (Get-RecoverManifestValue "version") -eq $script:RecoverInstallerVersion) {
        $previous = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            $actual = @(& $script:RecoverDockerRunner @("image", "inspect", "--format", "{{join .RepoDigests ' '}}", $script:RecoverImage)) -join " "
        } finally {
            $ErrorActionPreference = $previous
        }
        if ($actual -notlike "*$digest*") {
            Stop-Recovery "The recovery tool image $($script:RecoverImage) on this machine does not match the digest this installer records for it ($digest). It may have been replaced; nothing was started and the recovery key was not used."
        }
        Write-Info "  recovery tool digest verified"
    } else {
        Write-Warn "This installer's manifest records no digest for the recovery tool image, so it is trusted only as far as the signature check above."
    }
}

# Strip a space, tab, CR or LF from both ends: the one whitespace rule of every R2 input in the application, install.sh,
# install.ps1 and the web installer. Any other whitespace (a no-break space, an em space) stays and fails the match, as
# does a newline or tab inside the value. ([string]::Trim() would also strip Unicode whitespace; this does not.)
function Format-RecoverEdge {
    param([string]$Value)
    if ($null -eq $Value) { return "" }
    return $Value.Trim([char[]]@(32, 9, 13, 10))
}

# The S3 address of a Cloudflare R2 account, or $null when the account ID or the jurisdiction is not valid. The same rule
# as services/recovery_destinations.r2_endpoint, recover.sh and the web installer: 32 lowercase hex characters, jurisdiction
# default, eu or fedramp (a jurisdictional bucket is reachable only through its own address).
function Get-RecoverR2Endpoint {
    param([string]$AccountId, [string]$Jurisdiction = "default")
    $account = (Format-RecoverEdge "$AccountId").ToLowerInvariant()
    if ($account -cnotmatch '^[0-9a-f]{32}\z') { return $null }
    $area = if ($Jurisdiction) { (Format-RecoverEdge $Jurisdiction).ToLowerInvariant() } else { "default" }
    if (-not $area) { $area = "default" }
    switch ($area) {
        "default" { $infix = "" }
        "eu" { $infix = "eu." }
        "fedramp" { $infix = "fedramp." }
        default { return $null }
    }
    return "https://$account.${infix}r2.cloudflarestorage.com"
}

function Step-RecoverDestination {
    Write-Info "Step 2/13 -- Where are the recovery points?"
    $script:RecoverImage = "$($script:RecoverRegistry)/erezagent-api:$($script:RecoverInstallerVersion)"
    $destinationFile = Join-Path $script:RecoverWorkAbs "destination.json"
    if ($script:RecoverResume -and (Test-Path $destinationFile) -and (Get-RecoverState "dest_kind")) {
        # The destination file holds no secret: only the bucket credentials are asked for again.
        if ((Get-RecoverState "dest_kind") -eq "folder") {
            $script:RecoverFolderAbs = Get-RecoverState "dest_folder"
            if (-not (Test-Path $script:RecoverFolderAbs)) { Stop-Recovery "The folder '$($script:RecoverFolderAbs)' is not reachable." }
            Assert-RecoverExternalPath $script:RecoverFolderAbs
        } else {
            Set-RecoverSecret "EREZAGENT_RECOVER_S3_ACCESS_KEY" (Read-RecoverAnswer "Access key ID" "" "EREZAGENT_RECOVER_S3_ACCESS_KEY")
            Set-RecoverSecret "EREZAGENT_RECOVER_S3_SECRET_KEY" (Read-RecoverSecret "Secret access key" "EREZAGENT_RECOVER_S3_SECRET_KEY")
        }
        Write-Info "Using the destination from the interrupted recovery."
        Step-RecoverPullTool
        return
    }
    $kind = $env:EREZAGENT_RECOVER_DEST_KIND
    if (-not $kind) {
        if ($script:RecoverNonInteractive) { Stop-Recovery "Unattended recovery needs the destination kind. Set EREZAGENT_RECOVER_DEST_KIND and run again." }
        Write-Host "  1) S3-compatible bucket (AWS S3, Backblaze B2, Wasabi, MinIO...)" -ForegroundColor Cyan
        Write-Host "  2) Cloudflare R2" -ForegroundColor Cyan
        Write-Host "  3) A folder (external drive, USB stick, network share)" -ForegroundColor Cyan
        $choice = Read-Host "  Select [1-3, default 1]"
        $kind = switch ($choice) { "2" { "r2" } "3" { "folder" } default { "s3" } }
    }
    if ($kind -eq "folder") {
        $folder = Read-RecoverAnswer "Folder that holds the recovery points" "" "EREZAGENT_RECOVER_FOLDER"
        if (-not $folder) { Stop-Recovery "A folder is needed." }
        Assert-RecoverExternalPath $folder
        if (-not (Test-Path -LiteralPath $folder -PathType Container)) { Stop-Recovery "The folder '$folder' does not exist or is not reachable." }
        $script:RecoverFolderAbs = (Resolve-Path -LiteralPath $folder).ProviderPath
        Assert-RecoverExternalPath $script:RecoverFolderAbs
        Write-Utf8NoBom $destinationFile ((@{ kind = "folder"; path = "/backups-external" } | ConvertTo-Json -Compress) + "`n")
        Set-RecoverState "dest_kind" "folder"
        Set-RecoverState "dest_folder" $script:RecoverFolderAbs
    } elseif ($kind -eq "s3") {
        $endpoint = Read-RecoverAnswer "S3 endpoint address (blank for AWS S3)" "" "EREZAGENT_RECOVER_S3_ENDPOINT"
        $bucket = Read-RecoverAnswer "Bucket name" "" "EREZAGENT_RECOVER_S3_BUCKET"
        $region = Read-RecoverAnswer "Region" "us-east-1" "EREZAGENT_RECOVER_S3_REGION"
        $prefix = Read-RecoverAnswer "Folder inside the bucket (blank for none)" "" "EREZAGENT_RECOVER_S3_PREFIX"
        $pathStyle = Read-RecoverAnswer "Path-style addresses (true for MinIO and most self-hosted)" "false" "EREZAGENT_RECOVER_S3_PATH_STYLE"
        if (-not $bucket) { Stop-Recovery "A bucket name is needed." }
        foreach ($field in @($endpoint, $bucket, $region, $prefix)) {
            if ($field -notmatch '^[A-Za-z0-9._:/@-]*$') { Stop-Recovery "The destination details may only hold letters, digits and . _ : / @ -." }
        }
        Set-RecoverSecret "EREZAGENT_RECOVER_S3_ACCESS_KEY" (Read-RecoverAnswer "Access key ID" "" "EREZAGENT_RECOVER_S3_ACCESS_KEY")
        Set-RecoverSecret "EREZAGENT_RECOVER_S3_SECRET_KEY" (Read-RecoverSecret "Secret access key" "EREZAGENT_RECOVER_S3_SECRET_KEY")
        $destination = [ordered]@{
            kind = "s3"; bucket = $bucket; region = $region; prefix = $prefix
            path_style = ($pathStyle -eq "true")
            access_key_env = "EREZAGENT_RECOVER_S3_ACCESS_KEY"; secret_key_env = "EREZAGENT_RECOVER_S3_SECRET_KEY"
        }
        if ($endpoint) { $destination["endpoint_url"] = $endpoint }
        if ($env:EREZAGENT_RECOVER_ALLOW_INSECURE_S3 -eq "1") { $destination["allow_insecure"] = $true }
        Write-Utf8NoBom $destinationFile (($destination | ConvertTo-Json -Compress) + "`n")
        Set-RecoverState "dest_kind" "s3"
    } elseif ($kind -eq "r2") {
        $account = (Format-RecoverEdge (Read-RecoverAnswer "Cloudflare account ID (32 letters and digits, from the Cloudflare dashboard)" "" "EREZAGENT_RECOVER_R2_ACCOUNT_ID")).ToLowerInvariant()
        $jurisdiction = (Format-RecoverEdge (Read-RecoverAnswer "Jurisdiction of the bucket (default, eu or fedramp)" "default" "EREZAGENT_RECOVER_R2_JURISDICTION")).ToLowerInvariant()
        if (-not $jurisdiction) { $jurisdiction = "default" }
        $bucket = Format-RecoverEdge (Read-RecoverAnswer "Bucket name" "" "EREZAGENT_RECOVER_S3_BUCKET")
        $prefix = Format-RecoverEdge (Read-RecoverAnswer "Folder inside the bucket (blank for none)" "" "EREZAGENT_RECOVER_S3_PREFIX")
        $endpoint = Get-RecoverR2Endpoint $account $jurisdiction
        if (-not $endpoint) { Stop-Recovery "The Cloudflare account ID is 32 letters and digits (0-9, a-f) and the jurisdiction is default, eu or fedramp." }
        if ($bucket -cnotmatch '^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]\z') { Stop-Recovery "A Cloudflare R2 bucket name is 3 to 63 characters: lowercase letters, digits and hyphens." }
        if ($prefix -cnotmatch '^[A-Za-z0-9._:/@-]*\z') { Stop-Recovery "The destination details may only hold letters, digits and . _ : / @ -." }
        Set-RecoverSecret "EREZAGENT_RECOVER_S3_ACCESS_KEY" (Read-RecoverAnswer "R2 Access Key ID" "" "EREZAGENT_RECOVER_S3_ACCESS_KEY")
        Set-RecoverSecret "EREZAGENT_RECOVER_S3_SECRET_KEY" (Read-RecoverSecret "R2 Secret Access Key" "EREZAGENT_RECOVER_S3_SECRET_KEY")
        $destination = [ordered]@{
            kind = "s3"; provider = "cloudflare_r2"; account_id = $account; jurisdiction = $jurisdiction
            bucket = $bucket; region = "auto"; prefix = $prefix; path_style = $true; endpoint_url = $endpoint
            access_key_env = "EREZAGENT_RECOVER_S3_ACCESS_KEY"; secret_key_env = "EREZAGENT_RECOVER_S3_SECRET_KEY"
        }
        Write-Utf8NoBom $destinationFile (($destination | ConvertTo-Json -Compress) + "`n")
        Set-RecoverState "dest_kind" "s3"
    } else {
        Stop-Recovery "Unknown destination kind '$kind': use s3, r2 or folder."
    }
    Step-RecoverPullTool
}

# -- steps 3-5: list, key, choose ---------------------------------------------

function Step-RecoverListPoints {
    Write-Info "Step 3/13 -- Looking for recovery points..."
    $exit = Invoke-RecoverPlain @("list", "--destination", "/work/destination.json")
    if ($exit -ne 0) { Stop-RecoverStep "Listing the recovery points" $exit }
    $points = @($script:RecoverOut | Where-Object { $_.event -eq "point" })
    if ($points.Count -eq 0) {
        Stop-Recovery "No recovery points were found at this destination. Check the bucket, the folder inside it and the credentials."
    }
    $script:RecoverPoints = @($points | Sort-Object -Property { ConvertTo-RecoverUtc $_.created_at } -Descending)
    Write-Host ""
    Write-Host "  Recovery points (newest first):"
    $index = 0
    foreach ($point in $script:RecoverPoints) {
        $index++
        $megabytes = if ($point.total_bytes) { [int]($point.total_bytes / 1048576) } else { 0 }
        $note = if ($point.damaged) { "  [unreadable: $($point.damaged)]" } else { "" }
        $when = Format-RecoverTime $point.created_at
        Write-Host ("   {0,2}) {1}  v{2}  {3} MB  installation {4}{5}" -f $index, $when, $point.app_version, $megabytes, ([string]$point.installation_id).Substring(0, [Math]::Min(8, ([string]$point.installation_id).Length)), $note)
    }
    Write-Host ""
}

function Step-RecoverChoosePoint {
    $wanted = $script:RecoverPointWanted
    $chosen = $null
    if ($wanted -and $wanted -ne "latest") {
        $chosen = $script:RecoverPoints | Where-Object { $_.point_id -eq $wanted } | Select-Object -First 1
        if (-not $chosen) { Stop-Recovery "There is no recovery point '$wanted' at this destination." }
    } else {
        $chosen = $script:RecoverPoints | Where-Object { -not $_.damaged } | Select-Object -First 1
        if (-not $chosen) { Stop-Recovery "Every recovery point at this destination is unreadable." }
        if (-not $script:RecoverNonInteractive -and $script:RecoverPoints.Count -gt 1) {
            $answer = Read-Host "  Which one? Enter the number [1 = the newest readable one]"
            $number = 0
            if ([int]::TryParse($answer, [ref]$number) -and $number -ge 1 -and $number -le $script:RecoverPoints.Count) {
                $chosen = $script:RecoverPoints[$number - 1]
            }
        }
    }
    $script:RecoverPoint = $chosen
    if (-not $chosen.point_id) { Stop-Recovery "That recovery point cannot be used." }
}

function Step-RecoverCheckKey {
    Write-Info "Step 4/13 -- Checking the recovery key..."
    $attempts = 0
    while ($true) {
        Set-RecoverSecret "EREZAGENT_RECOVER_KEY" (Read-RecoverSecret "Recovery key" "EREZAGENT_RECOVER_KEY")
        $exit = Invoke-RecoverPlain @("verify-key", "--destination", "/work/destination.json", "--installation", [string]$script:RecoverPoint.installation_id, "--point", [string]$script:RecoverPoint.point_id, "--key-env", "EREZAGENT_RECOVER_KEY")
        if ($exit -eq 0) { break }
        $attempts++
        if ($exit -eq 12 -and -not $script:RecoverNonInteractive -and $attempts -lt 3) {
            Write-Warn "That recovery key does not open this recovery point. Check the characters and try again."
            # A key that did not open the point is not offered again from a variable: the person is asked.
            Remove-RecoverSecret "EREZAGENT_RECOVER_KEY"
            $script:RecoverEnvOriginal["EREZAGENT_RECOVER_KEY"] = $null
            [Environment]::SetEnvironmentVariable("EREZAGENT_RECOVER_KEY", $null, "Process")
            continue
        }
        Stop-RecoverStep "Checking the recovery key" $exit
    }
    Write-Ok "The recovery key opens recovery point $($script:RecoverPoint.point_id)."
    $made = ConvertTo-RecoverUtc $script:RecoverPoint.created_at
    $age = if ($null -ne $made) { Get-HumanAge (([datetimeoffset]::UtcNow - $made).TotalSeconds) } else { "an unknown time" }
    Write-Host ""
    Write-Host "  Step 5/13 -- Recovery point $($script:RecoverPoint.point_id)"
    Write-Host "    Made:          $(Format-RecoverTime $script:RecoverPoint.created_at) UTC ($age ago)"
    Write-Host "    Release:       v$($script:RecoverPoint.app_version)"
    Write-Host "    Potential data loss: everything entered after that time is not in this recovery point (about $age)." -ForegroundColor Yellow
    Write-Host ""
    if (-not (Confirm-Recover "Recover this point?")) { Stop-Recovery "Recovery cancelled -- nothing was changed." }
}

# -- step 6-7: compatibility and download -------------------------------------

function Step-RecoverCompatibility {
    Write-Info "Step 6/13 -- Checking that this installer can restore the point..."
    $pointVersion = [string]$script:RecoverPoint.app_version
    if (Test-VersionGreater $pointVersion $script:RecoverInstallerVersion) {
        Stop-Recovery "This recovery point was made by $($script:BrandName) $pointVersion, but this installer only knows $($script:RecoverInstallerVersion). Download the $($script:BrandName) $pointVersion (or newer) installer and run the recovery from it. Nothing was changed."
    }
    # The release's own images-manifest.json names the database revision it ships (tools/fill_image_digests.py):
    # a point whose database is newer cannot be opened by this release, whatever its version string says.
    $manifestHead = ""
    foreach ($candidate in @((Join-Path $PSScriptRoot "..\images-manifest.json"), "installer\images-manifest.json", "images-manifest.json")) {
        if (Test-Path -LiteralPath $candidate) {
            try { $manifestHead = [string]((Get-Content -LiteralPath $candidate -Raw -Encoding UTF8 | ConvertFrom-Json).alembic_head) } catch { $manifestHead = "" }
            break
        }
    }
    $pointHead = [string]$script:RecoverPoint.alembic_head
    if ($manifestHead -match '^\d+$' -and $pointHead -match '^\d+$' -and [int]$pointHead -gt [int]$manifestHead) {
        Stop-Recovery "The database in this recovery point is at revision $pointHead, newer than revision $manifestHead, the newest this installer's release ships. Download the $($script:BrandName) $pointVersion (or newer) installer and run the recovery from it. Nothing was changed."
    }
    $bytes = 0
    if ($script:RecoverPoint.total_bytes) { $bytes = [double]$script:RecoverPoint.total_bytes }
    $neededMb = [int]((($bytes / 1MB) * 2.2) + 200)
    $freeMb = -1
    try {
        $drive = (Get-Item (Get-Location).Path).PSDrive
        $freeMb = [int]($drive.Free / 1MB)
    } catch { }
    if ($freeMb -ge 0 -and $freeMb -lt $neededMb -and -not $script:RecoverForce) {
        Stop-Recovery "There is not enough free disk space here: about $neededMb MB are needed for the download and the restore, $freeMb MB are free. Free some space, or run again with -Force."
    }
    # The images of the release the point was made on are downloaded to Docker's own disk, which can be another drive
    # than this folder: their size comes from this release's manifest (lib\disk-preflight.ps1).
    if (Get-Command Test-DiskPreflight -ErrorAction SilentlyContinue) {
        $imageVersion = $pointVersion
        if ($script:RecoverUseInstallerVersion -or -not (Test-SemverText $imageVersion)) { $imageVersion = $script:RecoverInstallerVersion }
        if (-not (Test-DiskPreflight -Version $imageVersion -WithAndroid $false -Force $script:RecoverForce)) {
            Stop-Recovery $script:DiskFailMessage
        }
    }
    Write-Ok "The point can be restored by this installer."
}

# The work folder remembers which recovery point it holds. Choosing another point on a later run drops the point that
# was already downloaded (and its kept key-check record), so the chosen one is the one that is downloaded; once the .env
# or the database came from the earlier point it is too late to switch.
function Resolve-RecoverPointChange {
    $previous = Get-RecoverState "point_id"
    $chosen = [string]$script:RecoverPoint.point_id
    if (-not $previous -or $previous -eq $chosen) { return }
    foreach ($step in @("env", "db", "files", "started")) {
        if (Test-RecoverStepDone $step) {
            Stop-Recovery "An earlier recovery in this folder already built its .env and database from recovery point $previous. Continue it with -Point $previous, or start again with ${chosen}: remove .\$($script:RecoverWorkDir), .\.env and the Docker volumes of this installation (docker compose down -v), then run the recovery again."
        }
    }
    foreach ($leftover in @("point", "kept")) {
        Remove-Item -LiteralPath (Join-Path $script:RecoverWorkDir $leftover) -Recurse -Force -ErrorAction SilentlyContinue
    }
    Remove-RecoverStateKey "done_downloaded"
    Write-Info "Recovery point $chosen was chosen instead of ${previous}: the earlier download was removed."
}

function Remove-RecoverStateKey {
    param([string]$Key)
    $file = Join-Path $script:RecoverWorkDir "state"
    if (-not (Test-Path -LiteralPath $file)) { return }
    $kept = @(Get-Content -LiteralPath $file -Encoding UTF8 | Where-Object { $_ -notmatch ("^" + [regex]::Escape($Key) + "=") })
    $text = if ($kept.Count -gt 0) { ($kept -join "`n") + "`n" } else { "" }
    [System.IO.File]::WriteAllText((Join-Path $PWD $file), $text, (New-Object System.Text.UTF8Encoding($false)))
}

# The two small results a stopped run keeps (Save-RecoverKeptResults): put back into a point that was downloaded again,
# so the credential key is still checked and the project-data result still reaches the report.
function Restore-RecoverKeptResults {
    $kept = Join-Path $script:RecoverWorkDir "kept"
    $point = Join-Path $script:RecoverWorkDir "point"
    if (-not (Test-Path -LiteralPath $kept) -or -not (Test-Path -LiteralPath $point)) { return }
    foreach ($file in @("sentinel.json", "project-volumes-result.json")) {
        $from = Join-Path $kept $file
        $to = Join-Path $point $file
        if ((Test-Path -LiteralPath $from) -and -not (Test-Path -LiteralPath $to)) { Copy-Item -LiteralPath $from -Destination $to -Force }
    }
}

# The key-check record is written by the step that builds the .env. A resumed run whose .env was built earlier, with no
# record kept, must obtain it again from the point (the bundle is downloaded again), or the credential encryption key
# would not be checked at all. The .env this makes is discarded unread.
function Confirm-RecoverSentinel {
    if (-not (Test-RecoverStepDone "env")) { return }
    if (Test-Path -LiteralPath (Join-Path $script:RecoverWorkDir "point\sentinel.json")) { return }
    Write-Info "  preparing the credential key check again (the earlier run did not keep it)..."
    $scratch = Join-Path $script:RecoverWorkAbs "env.sentinel"
    Remove-Item -LiteralPath $scratch -ErrorAction SilentlyContinue
    $exit = Invoke-RecoverPlain @("env-bootstrap", "--from", "/work/point", "--out", "/work/env.sentinel", "--eol", "lf")
    Remove-Item -LiteralPath $scratch -ErrorAction SilentlyContinue
    if ($exit -ne 0) { Stop-RecoverStep "Preparing the credential key check" $exit }
}

# Before the decrypted point is removed, the two small results that are not secrets and that a resumed run needs are put
# aside in .\.recover-work\kept: the key-check record (hashes only, written once, when the .env is built) and the result
# of the project-data step.
function Save-RecoverKeptResults {
    $point = Join-Path $script:RecoverWorkDir "point"
    if (-not (Test-Path -LiteralPath $point)) { return }
    $kept = Join-Path $script:RecoverWorkDir "kept"
    New-Item -ItemType Directory -Force -Path $kept | Out-Null
    foreach ($file in @("sentinel.json", "project-volumes-result.json")) {
        $from = Join-Path $point $file
        if (Test-Path -LiteralPath $from) { Copy-Item -LiteralPath $from -Destination (Join-Path $kept $file) -Force }
    }
}

# Removes the decrypted recovery point, the files built from it, and the mark that says it was downloaded, so a resumed
# run downloads it again and asks for the key again.
function Remove-RecoverDecrypted {
    if (-not (Test-Path -LiteralPath $script:RecoverWorkDir)) { return }
    Save-RecoverKeptResults
    foreach ($leftover in @("point", "env.new", "env.sentinel", "machine.json")) {
        Remove-Item -LiteralPath (Join-Path $script:RecoverWorkDir $leftover) -Recurse -Force -ErrorAction SilentlyContinue
    }
    Remove-RecoverStateKey "done_downloaded"
}

function Step-RecoverDownload {
    Write-Info "Step 7/13 -- Downloading and verifying the recovery point (this can take a while)..."
    if ((Test-RecoverStepDone "downloaded") -and (Test-Path (Join-Path $script:RecoverWorkDir "point\download.complete"))) {
        Write-Info "  already downloaded and verified (resuming)."
    } else {
        $exit = Invoke-RecoverPlain @("download", "--destination", "/work/destination.json", "--installation", [string]$script:RecoverPoint.installation_id, "--point", [string]$script:RecoverPoint.point_id, "--key-env", "EREZAGENT_RECOVER_KEY", "--out", "/work/point")
        if ($exit -ne 0) { Stop-RecoverStep "Downloading the recovery point" $exit }
        Set-RecoverStepDone "downloaded"
    }
    Set-RecoverState "point_id" ([string]$script:RecoverPoint.point_id)
    Set-RecoverState "installation_id" ([string]$script:RecoverPoint.installation_id)
    Set-RecoverState "point_created" (Get-RecoverPointCreated $script:RecoverPoint)
    Remove-RecoverSecret "EREZAGENT_RECOVER_KEY"
    Restore-RecoverKeptResults
    Confirm-RecoverSentinel
    Read-RecoverDescription
}

function Read-RecoverDescription {
    $script:RecoverOwnerHint = ""
    $exit = Invoke-RecoverPlain @("describe", "--from", "/work/point")
    if ($exit -ne 0) { Stop-RecoverStep "Reading the recovery point" $exit }
    $script:RecoverImages = @($script:RecoverOut | Where-Object { $_.event -eq "image" })
    $summary = $script:RecoverOut | Where-Object { $_.event -eq "manifest_summary" } | Select-Object -First 1
    $target = if ($summary) { [string]$summary.erezagent_version } else { "" }
    if ($script:RecoverUseInstallerVersion -or -not (Test-SemverText $target)) { $target = $script:RecoverInstallerVersion }
    $script:RecoverTargetVersion = $target
    $pointPg = ""
    if ($summary -and ([string]$summary.postgres_version) -match '^(\d+)') { $pointPg = $Matches[1] }
    $herePg = ""
    $imageLine = Select-String -Path "docker-compose.yml" -Pattern '^\s*image:\s*pgvector/pgvector:.*-pg(\d+)' | Select-Object -First 1
    if ($imageLine -and $imageLine.Matches.Count -gt 0) { $herePg = $imageLine.Matches[0].Groups[1].Value }
    if ($pointPg -and $herePg -and $pointPg -ne $herePg) {
        Stop-Recovery "This recovery point was written by PostgreSQL $pointPg; this release runs PostgreSQL $herePg. A different major version is not restored. Use the $($script:BrandName) release that ships PostgreSQL $pointPg. Nothing was changed."
    }
    Set-RecoverState "target_version" $target
}

# -- step 8: the .env ---------------------------------------------------------

# The two ports this machine's answers choose, when they are not the defaults already checked in step 1 (the stack's own
# containers, on a resumed run, are not "in use").
function Test-RecoverAnsweredPorts {
    param([int]$ApiPort, [int]$FrontendPort)
    if (Get-RecoverSwitch "SkipPortCheck") { return }
    if (-not (Get-Command Get-OwnPublishedPorts -ErrorAction SilentlyContinue)) { return }
    $own = Get-OwnPublishedPorts
    foreach ($port in @($ApiPort, $FrontendPort)) {
        if (@(80, 443, 8000, 3000) -contains $port) { continue }
        if ($own.Contains([int]$port)) { continue }
        $state = & $script:HostPreflightPortProbe $port
        if ($state.InUse -eq $true) {
            $who = if ($state.Who) { [string]$state.Who } else { "another program" }
            Stop-Recovery "Port $port is already used by $who on this computer. Choose another port, or stop that program, then run the recovery again (to continue anyway: -SkipPortCheck)."
        }
    }
}

function Step-RecoverBuildEnv {
    if ((Test-RecoverStepDone "env") -and (Test-Path ".env")) {
        Write-Info "  the .env was already built (resuming)."
        # The License Agreement accepted for this run (install.ps1, lib\legal-acceptance.ps1) replaces any earlier record.
        if ((Get-Command Set-LegalAcceptanceEnv -ErrorAction SilentlyContinue) -and $null -ne $script:LegalAcceptance) { Set-LegalAcceptanceEnv -Path ".env" -Acceptance $script:LegalAcceptance }
        return
    }
    Write-Info "Step 8/13 -- Building the .env for this machine..."
    $domain = Read-RecoverAnswer "Domain (blank for localhost)" "localhost" "EREZAGENT_RECOVER_DOMAIN"
    $apiPort = Read-RecoverAnswer "API port" "8000" "EREZAGENT_RECOVER_API_PORT"
    $frontendPort = Read-RecoverAnswer "Frontend port" "3000" "EREZAGENT_RECOVER_FRONTEND_PORT"
    $backupPath = Read-RecoverAnswer "Local backup folder" "./backups" "EREZAGENT_RECOVER_BACKUP_PATH"
    if ($domain -notmatch '^[A-Za-z0-9.-]+$') { Stop-Recovery "The domain may only hold letters, digits, dots and hyphens." }
    if ($apiPort -notmatch '^\d+$' -or $frontendPort -notmatch '^\d+$') { Stop-Recovery "The ports must be numbers." }
    if ($backupPath -notmatch '^([A-Za-z]:)?[A-Za-z0-9._/\\ -]+$' -or $backupPath -ne $backupPath.Trim() -or (("/" + ($backupPath -replace '\\', '/') + "/") -like '*/../*')) {
        Stop-Recovery "The backup folder may only hold letters, digits, spaces and . _ - / \ characters, and may not contain '..'."
    }
    $acme = ""
    if ($domain -ne "localhost") {
        # The HTTPS certificate is requested for this address; the recovery point's owner e-mail is the default.
        $acme = (Format-RecoverEdge (Read-RecoverAnswer "Certificate e-mail (the contact for the HTTPS certificate; blank to set it later)" $script:RecoverOwnerHint "EREZAGENT_RECOVER_ACME_EMAIL"))
        if ($acme -and $acme -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$') {
            Stop-Recovery "'$acme' is not an e-mail address. Give an address such as name@example.com for the HTTPS certificate."
        }
    }
    $script:RecoverDomain = $domain
    Test-RecoverAnsweredPorts -ApiPort ([int]$apiPort) -FrontendPort ([int]$frontendPort)
    New-Item -ItemType Directory -Force -Path $backupPath | Out-Null
    $machine = [ordered]@{ domain = $domain; api_port = $apiPort; frontend_port = $frontendPort; backup_host_path = $backupPath }
    if ($script:RecoverFolderAbs) { $machine["recovery_external_path"] = (ConvertTo-RecoverSafePath -Path $script:RecoverFolderAbs) }
    if ($acme) { $machine["acme_email"] = $acme }
    Write-Utf8NoBom (Join-Path $script:RecoverWorkAbs "machine.json") (($machine | ConvertTo-Json -Compress) + "`n")

    $arguments = @("env-bootstrap", "--from", "/work/point", "--out", "/work/env.new", "--machine", "/work/machine.json", "--version", $script:RecoverTargetVersion, "--eol", "crlf")
    if (Test-Path "env.example") {
        Copy-Item -LiteralPath "env.example" -Destination (Join-Path $script:RecoverWorkAbs "env.example") -Force
        $arguments += @("--env-example", "/work/env.example")
    }
    Remove-Item (Join-Path $script:RecoverWorkAbs "env.new") -ErrorAction SilentlyContinue
    $exit = Invoke-RecoverPlain $arguments
    if ($exit -ne 0) { Stop-RecoverStep "Building the .env" $exit }
    $built = Join-Path $script:RecoverWorkAbs "env.new"
    if (-not (Test-Path $built) -or (Get-Item $built).Length -eq 0) { Stop-Recovery "The .env was not produced." }
    $written = $script:RecoverOut | Where-Object { $_.event -eq "env_written" } | Select-Object -First 1
    if ($written) {
        Write-Info "  .env: $($written.from_bundle) key(s) from the secrets bundle, $($written.regenerated) generated here."
        if (@($written.skipped).Count -gt 0) { Write-Warn "  Some bundle values could not be written to a .env (they hold line breaks); enter them again in the application." }
    }
    # Restricted first, then moved into place: the engine already wrote it UTF-8 without a byte-order mark.
    Move-Item -LiteralPath $built -Destination ".env" -Force
    Protect-EnvFile -Path ".env"
    if ($script:RecoverDomain -ne "localhost" -and -not (Select-String -Path ".env" -Pattern '^ACME_EMAIL=.' -Quiet)) {
        Write-Warn "No certificate e-mail is known for this domain: set ACME_EMAIL in .env before the first HTTPS start, or the certificate request will fail."
    }
    # Recover mode: these two only ever ADD missing keys with a static default. Repair-EnvSecrets is not called
    # here, and lib/ensure-env-keys.ps1 refuses to replace CREDENTIAL_ENCRYPTION_KEY while this is set.
    $env:EREZAGENT_RECOVER_MODE = "1"
    try {
        Add-MissingEnvKeys -Path ".env" -Pairs $KnownEnvKeys
        Set-BlankEnvKeys -Path ".env" -Pairs $FillIfBlankEnvKeys
    } finally {
        Restore-RecoverEnvironment -Names @("EREZAGENT_RECOVER_MODE")
    }
    # The Docker project name, recorded so that renaming or moving this folder later never starts on new, empty volumes
    # (lib\compose-project.ps1). The one rule: a new installation is "erezagent" (chosen in step 1).
    if ((Get-Command Set-ComposeProjectRecord -ErrorAction SilentlyContinue) -and -not (Get-ComposeProjectEnvValue -EnvFile ".env")) {
        $projectName = $script:RecoverProject
        if (-not $projectName) { $projectName = Get-ComposeProjectFolderName }
        $script:ComposeProjectFresh = $true
        Set-ComposeProjectRecord -Name $projectName
    }
    # The License Agreement accepted for this recovery (install.ps1, lib\legal-acceptance.ps1): any record the recovery
    # point carried is replaced by this one.
    if ((Get-Command Set-LegalAcceptanceEnv -ErrorAction SilentlyContinue) -and $null -ne $script:LegalAcceptance) { Set-LegalAcceptanceEnv -Path ".env" -Acceptance $script:LegalAcceptance }
    Write-Utf8NoBom "VERSION" $script:RecoverTargetVersion
    Set-RecoverStepDone "env"
    Write-Ok ".env written (new database, cache and dashboard passwords; every earlier session is signed out)."
}

# -- step 9: images -----------------------------------------------------------

function Step-RecoverPullImages {
    Write-Info "Step 9/13 -- Downloading the $($script:BrandName) $($script:RecoverTargetVersion) images..."
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $null = & $script:RecoverDockerRunner @("compose", "pull")
        $pullExit = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previous
    }
    if ($pullExit -ne 0) {
        Stop-Recovery "The $($script:RecoverTargetVersion) images could not be downloaded. Check the internet connection and the free disk space, then run again with -Resume. (If that release's images are no longer published, run with -UseInstallerVersion to recover onto $($script:RecoverInstallerVersion); the database is upgraded after it is restored.)"
    }
    if (-not (Test-ImageSignatures -Version $script:RecoverTargetVersion)) {
        Stop-Recovery "The downloaded images could not be verified (see the lines above), so nothing was started. Do not bypass this check."
    }
    foreach ($image in @($script:RecoverImages)) {
        if (-not $image.digest -or [string]$image.tag -ne $script:RecoverTargetVersion) { continue }
        $previous = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            $actual = @(& $script:RecoverDockerRunner @("image", "inspect", "--format", "{{join .RepoDigests ' '}}", [string]$image.image)) -join " "
        } finally {
            $ErrorActionPreference = $previous
        }
        if ($actual -notlike "*$($image.digest)*") {
            Stop-Recovery "The image $($image.image) on this machine does not match the digest recorded in the recovery point ($($image.digest)). It may have been replaced; nothing was started."
        }
        Write-Info "  digest verified: $($image.service)"
    }
    Set-RecoverStepDone "images"
}

# -- steps 10-11: database, key check, files ----------------------------------

function Wait-RecoverDatabase {
    $user = "erezagent"
    $line = Select-String -Path ".env" -Pattern '^POSTGRES_USER=' | Select-Object -Last 1
    if ($line) { $user = ($line.Line -replace '^POSTGRES_USER=', '').Trim().Trim('"') }
    for ($i = 0; $i -lt 40; $i++) {
        $previous = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            $null = & $script:RecoverDockerRunner @("compose", "exec", "-T", "db", "pg_isready", "-U", $user)
            $ready = ($LASTEXITCODE -eq 0)
        } finally {
            $ErrorActionPreference = $previous
        }
        if ($ready) { return }
        Start-Sleep -Seconds 3
    }
    Stop-Recovery "The database did not become healthy. Check: docker compose logs db"
}

function Step-RecoverRestoreDatabase {
    Write-Info "Step 10/13 -- Restoring the database (nothing else is running)..."
    if (Test-RecoverStepDone "db") {
        Write-Info "  the database was already restored (resuming)."
        return
    }
    $null = & $script:RecoverDockerRunner @("compose", "up", "-d", "db")
    if ($LASTEXITCODE -ne 0) {
        $clash = @(Get-RecoverNameConflicts $script:RecoverProject)
        if ($clash.Count -gt 0) { Stop-Recovery (Get-RecoverConflictMessage ($clash -join ", ")) }
        Stop-Recovery "The database container could not be started. Check: docker compose logs db"
    }
    Wait-RecoverDatabase
    $exit = Invoke-RecoverCompose @("restore-db", "--from", "/work/point")
    if ($exit -ne 0) { Stop-RecoverStep "Restoring the database" $exit }
    Set-RecoverStepDone "db"
    Write-Ok "Database restored and held: no e-mail, charge or publication leaves this installation until you release the hold."
}

function Step-RecoverRestoreFiles {
    Write-Info "Step 11/13 -- Checking the credential key and restoring the files..."
    $exit = Invoke-RecoverCompose @("verify-sentinel", "--from", "/work/point")
    if ($exit -ne 0) { Stop-RecoverStep "Checking the credential encryption key" $exit }
    if (Test-RecoverStepDone "files") {
        Write-Info "  the files were already restored (resuming)."
        return
    }
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $uid = (@(& $script:RecoverDockerRunner @("compose", "run", "--rm", "--no-deps", "-T", "--entrypoint", "id", "api", "-u", "appuser")) -join "").Trim()
        $gid = (@(& $script:RecoverDockerRunner @("compose", "run", "--rm", "--no-deps", "-T", "--entrypoint", "id", "api", "-g", "appuser")) -join "").Trim()
    } finally {
        $ErrorActionPreference = $previous
    }
    New-Item -ItemType Directory -Force -Path "install-state-recovered" | Out-Null
    $arguments = @("restore-files", "--from", "/work/point", "--install-state-dir", "/install-state-recovered")
    if ($uid -match '^\d+$' -and $gid -match '^\d+$') { $arguments += @("--chown", "${uid}:${gid}") }
    $exit = Invoke-RecoverCompose $arguments @("$((Resolve-Path 'install-state-recovered').ProviderPath):/install-state-recovered")
    if ($exit -ne 0) { Stop-RecoverStep "Restoring the files" $exit }
    Set-RecoverStepDone "files"
    Write-Ok "Files restored. The host files of the lost machine are in .\install-state-recovered (review them; nothing was applied)."
}

# -- steps 12-13: start, verify, report ---------------------------------------

function Step-RecoverStartStack {
    Write-Info "Step 12/13 -- Starting $($script:BrandName) (the hold keeps every external effect off)..."
    Write-InstallStateMirror -InstallerDir (Split-Path -Parent $PSScriptRoot) -Version $script:RecoverTargetVersion
    $null = & $script:RecoverDockerRunner @("compose", "up", "-d")
    if ($LASTEXITCODE -ne 0) {
        if (Get-Command Write-ApiStartProblem -ErrorAction SilentlyContinue) { Write-ApiStartProblem }
        Stop-Recovery "docker compose up failed. Check logs: docker compose logs. Run this again with -Resume to continue."
    }
    if (Get-Command Repair-DataVolumeOwnership -ErrorAction SilentlyContinue) { Repair-DataVolumeOwnership -ComposeFile "docker-compose.yml" }
    $apiPort = Get-ConfiguredPort -EnvFile ".env" -Key "API_PORT" -Default 8000
    Write-Info "Waiting for the API (up to 5 minutes)..."
    $healthy = $false
    $deadline = [DateTime]::UtcNow.AddMinutes(5)
    for ($i = 0; $i -lt 60 -and [DateTime]::UtcNow -lt $deadline; $i++) {
        try {
            $reply = Invoke-WebRequest -Uri "http://localhost:$apiPort/api/health" -UseBasicParsing -TimeoutSec 8
            if ($reply.StatusCode -eq 200) { $healthy = $true; break }
        } catch { }
        Start-Sleep -Seconds 5
    }
    if (-not $healthy) {
        if (Get-Command Write-ApiStartProblem -ErrorAction SilentlyContinue) { Write-ApiStartProblem }
        Stop-Recovery "The API did not become healthy in 5 minutes. Check: docker compose logs api. The data is restored; run this again with -Resume."
    }
    Write-Ok "API is healthy."
    if (Get-Command Wait-ComposeServices -ErrorAction SilentlyContinue) {
        if (-not (Wait-ComposeServices -TimeoutSeconds 300)) {
            Write-Warn "Not every service is healthy yet; the Recovery tab in the application shows the state."
        }
    }
    Set-RecoverStepDone "started"
}

# The data of deployed projects goes back into their Docker volumes through the sandbox executor, which is up by
# now (docs/100 section 22.6). A volume that could not be restored does not stop the recovery: the project stays
# stopped, a record to review is made, and the report says so. No project is started here.
function Step-RecoverProjectVolumes {
    if (Test-RecoverStepDone "volumes") {
        Write-Info "  the project data was already handled (resuming)."
        return
    }
    $arguments = @("restore-volumes", "--from", "/work/point")
    if ($script:RecoverReplaceVolumes) { $arguments += @("--existing", "replace") }
    $exit = Invoke-RecoverCompose $arguments
    if ($exit -ne 0) {
        $script:RecoverVolumesWarn = "Project data was NOT confirmed as put back ($($script:RecoverLastError)). Do not start any deployed project until you have checked its data (Backup Center > Recovery > Recovery Report); then run this recovery again with -Resume to repeat this step."
        $script:RecoverVolumesNote = "NOT CONFIRMED -- $($script:RecoverLastError). Do not start any deployed project until you have checked its data; run the recovery again with -Resume."
        Write-Warn $script:RecoverVolumesWarn
        Add-RecoverPending "project data was not confirmed as put back ($($script:RecoverLastError))" (Get-RecoverResumeCommand)
        return
    }
    $done = $script:RecoverOut | Where-Object { $_.event -eq "done" } | Select-Object -Last 1
    if ($done -and $done.restored -and [int]$done.restored -gt 0) {
        Write-Ok "Project data restored into $($done.restored) Docker volume(s). The projects are not started: start each one yourself when you are ready."
    }
    if ($done -and $done.needs_attention) {
        $script:RecoverVolumesWarn = "Some project data was not put back, or was not in the recovery point (see the records to review in the application and the Recovery Report). Those projects stay stopped; do not start one before you have decided what to do with its data."
        $script:RecoverVolumesNote = "some volumes were NOT put back or were not in the recovery point; see the records to review. Those projects stay stopped."
        Write-Warn $script:RecoverVolumesWarn
    }
    Set-RecoverStepDone "volumes"
}

function Step-RecoverVerifyAndReport {
    Write-Info "Step 13/13 -- Verifying the recovered installation..."
    $exit = Invoke-RecoverCompose @("post-verify", "--from", "/work/point")
    $failed = @($script:RecoverOut | Where-Object { $_.event -eq "check" -and $_.state -eq "failed" } | ForEach-Object { $_.name })
    if ($exit -ne 0) {
        Write-Warn "Some checks failed: $($failed -join ' '). The system stays on hold; open Backup Center > Recovery in the application."
        $failedText = if ($failed.Count -gt 0) { $failed -join " " } else { "(see the log)" }
        Add-RecoverPending "the final checks reported problems: $failedText" "open Backup Center > Recovery in the application and look at each check; the system stays on hold until you release it"
    }
    $reviewItems = 0
    Step-RecoverProjectVolumes
    if (-not (Test-RecoverStepDone "finalized")) {
        $destinationArgs = @()
        $kind = Get-RecoverState "dest_kind"
        if ($kind -eq "s3" -and -not (Get-RecoverSecret "EREZAGENT_RECOVER_S3_SECRET_KEY") -and -not $script:RecoverNonInteractive) {
            Set-RecoverSecret "EREZAGENT_RECOVER_S3_ACCESS_KEY" (Read-RecoverAnswer "Access key ID (to record this recovery at the destination)" "" "EREZAGENT_RECOVER_S3_ACCESS_KEY")
            Set-RecoverSecret "EREZAGENT_RECOVER_S3_SECRET_KEY" (Read-RecoverSecret "Secret access key" "EREZAGENT_RECOVER_S3_SECRET_KEY")
        }
        if ($kind -eq "folder" -or (Get-RecoverSecret "EREZAGENT_RECOVER_S3_SECRET_KEY")) {
            $destinationArgs = @("--destination", "/work/destination.json")
        } else {
            Write-Warn "The destination was not told about this recovery, so a still-running old machine cannot be detected from there. Run this again with -Resume and the bucket credentials to record it."
        }
        $exit = Invoke-RecoverCompose (@("finalize", "--from", "/work/point") + $destinationArgs)
        if ($exit -eq 0) {
            if ($destinationArgs.Count -gt 0) {
                Set-RecoverStepDone "finalized"
            } else {
                # The records to review are made, but the destination was not told about this recovery (no epoch was
                # written): not finished. Finalizing again with the bucket credentials is safe and writes it.
                Add-RecoverPending "the destination was not told about this recovery, so a still-running old machine cannot be detected from there (no epoch was written)" "$(Get-RecoverResumeCommand), and give the bucket credentials when asked"
            }
            $done = $script:RecoverOut | Where-Object { $_.event -eq "done" } | Select-Object -Last 1
            if ($done -and $null -ne $done.review_items) { $reviewItems = [int]$done.review_items }
        } else {
            Write-Warn "The reconciler did not finish ($($script:RecoverLastError)). The system stays on hold; run this again with -Resume."
            Add-RecoverPending "the records to review were not made ($($script:RecoverLastError))" (Get-RecoverResumeCommand)
        }
    }
    $apiPort = Get-ConfiguredPort -EnvFile ".env" -Key "API_PORT" -Default 8000
    $key = ""
    $keyLine = Select-String -Path ".env" -Pattern '^EREZAGENT_API_KEY=' | Select-Object -Last 1
    if ($keyLine) { $key = ($keyLine.Line -replace '^EREZAGENT_API_KEY=', '').Trim().Trim('"') }
    $rls = "not reachable"
    try {
        $reply = Invoke-WebRequest -Uri "http://localhost:$apiPort/api/tenants/rls-status" -UseBasicParsing -TimeoutSec 15 -Headers @{ Authorization = "Bearer $key" }
        $rls = "answered (HTTP $($reply.StatusCode))"
    } catch {
        $status = 0
        if ($_.Exception.Response) { $status = [int]$_.Exception.Response.StatusCode }
        if ($status -eq 401 -or $status -eq 403) { $rls = "needs a signed-in owner (HTTP $status); the database check above already covers it" }
        elseif ($status) { $rls = "not reachable (HTTP $status)" }
    }
    Write-RecoverSummary -Failed $failed -ReviewItems $reviewItems -Rls $rls
}

function Write-RecoverSummary {
    param($Failed, [int]$ReviewItems, [string]$Rls)
    $elapsed = [int](([datetimeoffset]::UtcNow - $script:RecoverStartedAt).TotalMinutes)
    $failedText = if (@($Failed).Count -gt 0) { @($Failed) -join " " } else { "none" }
    $pendingLines = @()
    if ($script:RecoverPendingWhat.Count -gt 0) {
        $pendingLines += ""
        $pendingLines += "Steps still to do (the data is back, these did not finish):"
        for ($i = 0; $i -lt $script:RecoverPendingWhat.Count; $i++) {
            $pendingLines += "  - $($script:RecoverPendingWhat[$i])"
            $pendingLines += "      to finish it: $($script:RecoverPendingFix[$i])"
        }
    }
    $lines = @(
        "$($script:BrandName) recovery summary",
        "==========================",
        "Recovery point:      $($script:RecoverPoint.point_id)",
        "Made:                $(Get-RecoverPointCreated $script:RecoverPoint)",
        "Release restored:    v$($script:RecoverTargetVersion)  (installer v$($script:RecoverInstallerVersion))",
        "Measured time:       $elapsed minute(s)",
        "Failed checks:       $failedText",
        "Records to review:   $ReviewItems",
        "Project data:        $($script:RecoverVolumesNote)",
        "Row-level security:  $Rls"
    ) + $pendingLines + @(
        "",
        "The system is on hold: nothing is sent, charged or published until you release the hold.",
        "Machine-bound items to redo (they are never restored silently):",
        "  - re-enrol this installation with the provider (the provider link is paused)",
        "  - the Cloudflare tunnel, the domain and DNS, the certificates (they are issued again)",
        "  - connector sign-ins and registered webhooks that follow the public address",
        "  - the license or trial state is read from the restored files",
        "Switch the old machine off if it is still running.",
        "",
        "Next: open the application, sign in with your own (restored) account, open Backup Center >",
        "Recovery, work through the records to review, then release the hold.",
        "The full Recovery Report is stored in the application: Backup Center > Recovery > Recovery Report."
    )
    Write-Utf8NoBom "recovery-summary.txt" (($lines -join "`r`n") + "`r`n")
}

# -- the whole thing ----------------------------------------------------------

# What a stopped run leaves behind: the decrypted point goes (unless -KeepWork), the work folder and its state stay for
# -Resume.
function Stop-RecoverCleanup {
    if (-not (Test-Path -LiteralPath $script:RecoverWorkDir)) { return }
    if ($script:RecoverKeepWork) {
        Write-Warn "The recovery stopped. .\$($script:RecoverWorkDir) was kept (-KeepWork) and holds the decrypted data of the recovery point. Remove it when you are done: Remove-Item -Recurse -Force .\$($script:RecoverWorkDir)"
        return
    }
    Remove-RecoverDecrypted
    Write-Warn "The recovery stopped. The decrypted copy of the recovery point was removed from .\$($script:RecoverWorkDir). Run it again with -Resume to continue (the point is downloaded again and the recovery key is asked for again). To remove everything it kept: Remove-Item -Recurse -Force .\$($script:RecoverWorkDir)"
}

function Invoke-Recovery {
    param([string]$InstallerVersion)

    $script:RecoverInstallerVersion = $InstallerVersion
    $script:RecoverStartedAt = [datetimeoffset]::UtcNow
    $script:RecoverPendingWhat = @()
    $script:RecoverPendingFix = @()
    if ($env:EREZAGENT_RECOVER_POINT -and -not $script:RecoverPointWanted) { $script:RecoverPointWanted = $env:EREZAGENT_RECOVER_POINT }
    Save-RecoverEnvironment
    $finished = $false
    try {
        if ((Test-Path (Join-Path $script:RecoverWorkDir "state")) -and -not $script:RecoverResume) {
            if ($script:RecoverNonInteractive) {
                Stop-Recovery "An earlier recovery was interrupted in this folder. Run again with -Resume to continue it, or delete .\$($script:RecoverWorkDir) to start over."
            }
            $answer = Read-Host "  An earlier recovery was interrupted in this folder. Continue it? [Y/n]"
            if ($answer -match '^(n|no)$') { Remove-Item -LiteralPath $script:RecoverWorkDir -Recurse -Force } else { $script:RecoverResume = $true }
        }
        Step-RecoverPrerequisites
        Step-RecoverDestination
        Step-RecoverListPoints
        if ($script:RecoverResume -and (Get-RecoverState "point_id") -and -not $script:RecoverPointWanted) {
            $script:RecoverPointWanted = Get-RecoverState "point_id"
            Write-Info "Resuming with recovery point $($script:RecoverPointWanted)."
        }
        Step-RecoverChoosePoint
        Resolve-RecoverPointChange
        if ((Test-RecoverStepDone "downloaded") -and (Test-RecoverStepDone "env")) {
            Write-Info "The point is already downloaded and the .env built; skipping the key check."
            $script:RecoverTargetVersion = Get-RecoverState "target_version"
            Step-RecoverCompatibility
            Read-RecoverDescription
            if (-not $script:RecoverTargetVersion) { $script:RecoverTargetVersion = $script:RecoverInstallerVersion }
        } else {
            Step-RecoverCompatibility
            Step-RecoverCheckKey
            Step-RecoverDownload
        }
        Step-RecoverBuildEnv
        Step-RecoverPullImages
        Step-RecoverRestoreDatabase
        Step-RecoverRestoreFiles
        Step-RecoverStartStack
        Step-RecoverVerifyAndReport
        $finished = $true
    } catch {
        $message = $_.Exception.Message
        if (-not $message.StartsWith($script:RecoverStopPrefix)) { throw }
        Write-Host ""
        Write-Fail $message.Substring($script:RecoverStopPrefix.Length)
        Write-Fail "Recovery stopped. Nothing is half-written: run it again with -Resume to continue."
        return $false
    } finally {
        # Every way out: the secrets leave this window's environment, the variables the run set are put back, and a run
        # that did not finish does not leave the decrypted point behind.
        $script:RecoverSecrets = @{}
        Restore-RecoverEnvironment -Names $script:RecoverScopedNames
        if (-not $finished) { Stop-RecoverCleanup }
    }

    $frontendPort = Get-ConfiguredPort -EnvFile ".env" -Key "FRONTEND_PORT" -Default 3000
    if ($script:RecoverPendingWhat.Count -gt 0) {
        Write-Host ""
        Write-Host "  =====================================================" -ForegroundColor Yellow
        Write-Host "    $($script:BrandName) is recovered from point $($script:RecoverPoint.point_id), with steps still to do" -ForegroundColor Yellow
        Write-Host "  =====================================================" -ForegroundColor Yellow
        Write-Host "  Open:       http://localhost:$frontendPort  and sign in with your own, restored account" -ForegroundColor Cyan
        Write-Host "  On hold:    nothing is sent, charged or published until you release the hold"
        Write-Host "  Still to do:"
        for ($i = 0; $i -lt $script:RecoverPendingWhat.Count; $i++) {
            Write-Host "    - $($script:RecoverPendingWhat[$i])"
            Write-Host "        to finish it: $($script:RecoverPendingFix[$i])"
        }
        if ($script:RecoverVolumesWarn) { Write-Warn $script:RecoverVolumesWarn }
        Write-Host "  Summary:    .\recovery-summary.txt   (the full Recovery Report is in the application)"
        if ($script:RecoverKeepWork) {
            Write-Info ".\$($script:RecoverWorkDir) was kept (-KeepWork) and holds the decrypted data of the recovery point. To finish the steps above: $(Get-RecoverResumeCommand). Remove it when you are done: Remove-Item -Recurse -Force .\$($script:RecoverWorkDir)"
        } else {
            Remove-RecoverDecrypted
            Write-Info "The decrypted copy of the recovery point was removed from .\$($script:RecoverWorkDir). To finish the steps above: $(Get-RecoverResumeCommand) (the point is downloaded again and the recovery key is asked for again). When everything is done: Remove-Item -Recurse -Force .\$($script:RecoverWorkDir)"
        }
        Write-Host ""
        exit 2
    }

    if (-not $script:RecoverKeepWork) {
        Remove-Item -LiteralPath $script:RecoverWorkDir -Recurse -Force -ErrorAction SilentlyContinue
    } else {
        Write-Info "The work folder .\$($script:RecoverWorkDir) was kept (-KeepWork). It holds the decrypted data of the recovery point: delete it when you no longer need it."
    }
    Write-Host ""
    Write-Host "  =====================================================" -ForegroundColor Green
    Write-Host "    $($script:BrandName) recovered from point $($script:RecoverPoint.point_id)" -ForegroundColor Green
    Write-Host "  =====================================================" -ForegroundColor Green
    Write-Host "  Open:       http://localhost:$frontendPort  and sign in with your own, restored account" -ForegroundColor Cyan
    Write-Host "  On hold:    nothing is sent, charged or published until you release the hold"
    if ($script:RecoverVolumesWarn) { Write-Warn $script:RecoverVolumesWarn }
    Write-Host "  Summary:    .\recovery-summary.txt   (the full Recovery Report is in the application)"
    if (Test-VersionGreater $script:RecoverInstallerVersion $script:RecoverTargetVersion) {
        Write-Host "  Newer release available: .\installer\upgrade.ps1 $($script:RecoverInstallerVersion)  (it takes its own safety recovery point first)"
    }
    Write-Host ""
    return $true
}
