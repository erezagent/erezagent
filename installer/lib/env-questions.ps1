# env-questions.ps1 -- install over an existing .env: keep it, ask the questions again with the file's values as
# the defaults, and apply only what changed. The same behaviour as lib/env-questions.sh.
#
#   1) Keep my settings and review them (default). Every question shows the value the file holds; Enter keeps it.
#      Keys and tokens are never printed (shown as "[set]"); typing a new value replaces one and a single "-" removes
#      one. Passwords and keys the installer generated (database, Redis, JWT, API key, credential encryption key,
#      admin password, internal tokens, Grafana) are never asked and never replaced.
#   2) Start over with a new file. The old file is saved as .env.backup-<time>. When the Docker project already holds
#      a database volume, the person must type the project name first: PostgreSQL keeps the password it was created
#      with, so a new database password would not match it.
#
# The answers are applied to the file in place (Write-EqFile): only the keys a question owns change, unknown keys,
# comments, ordering and the line endings stay, the new file is written beside the old one and renamed over it, a
# .env.backup-<time> copy is kept, and a summary names the keys that change (never their values). A value derived from
# another answer (API_BASE_URL, ALLOWED_ORIGINS, VITE_OWNER_NAME, VAPID_EMAIL, ACME_EMAIL) is recomputed only when the
# answer it comes from changed and the file still holds the old derivation; a value edited by hand is kept and mentioned.
#
# Entry points: Read-EqMode (the choice between keeping and starting over: "kept" or "restart") and
# Invoke-EnvReview (the questions and the write).
#
# Requires, from the calling script: Write-Ok / Write-Info / Write-Warn / Write-Fail, Protect-EnvFile,
# Backup-ExistingEnvFile, Read-SecretHost, Write-PlanMenu, Test-BackupHostPath (lib/host-preflight.ps1) and
# Test-ComposeProjectHasData / Get-ComposeProjectEnvValue (lib/compose-project.ps1).

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

$script:EqPath = ".env"
$script:EqChanges = New-Object System.Collections.Specialized.OrderedDictionary
$script:EqManual = New-Object System.Collections.Generic.List[string]
$script:EqAskedTls = $false
$script:EqEof = $false
$script:EqPlanPreset = ""
$script:EqAiKeys = @("ANTHROPIC_API_KEY", "OPENAI_API_KEY", "GOOGLE_API_KEY", "DEEPSEEK_API_KEY", "XAI_API_KEY", "MISTRAL_API_KEY")
# A question that gets an answer it cannot use asks again this many times, then keeps the current value. A closed
# input or an endless stream of unusable answers therefore never holds the installer.
$script:EqMaxTries = 5

# -- Reading answers --------------------------------------------------------------

# One line from the person. A closed input counts as Enter and sets EqEof.
function Read-EqLine {
    param([string]$Prompt, [bool]$Secret = $false)

    $text = $null
    try {
        if ($Secret -and (Get-Command Read-SecretHost -ErrorAction SilentlyContinue)) {
            $text = Read-SecretHost -Prompt $Prompt
        } else {
            $text = Read-Host $Prompt
        }
    } catch {
        $script:EqEof = $true
    }
    if ($null -eq $text) {
        $script:EqEof = $true
        return ""
    }
    return ([string]$text).Trim()
}

# -- The file ---------------------------------------------------------------------

function Get-EqFullPath {
    return $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($script:EqPath)
}

# The file as lines of bytes, each with its own line ending. A line that is not valid UTF-8 never raises: its text is
# read as Latin-1 (so its key can still be recognised) and its bytes are written back exactly as they were.
function Get-EqLines {
    $bytes = [System.IO.File]::ReadAllBytes((Get-EqFullPath))
    $offset = 0
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { $offset = 3 }
    $strict = New-Object System.Text.UTF8Encoding($false, $true)
    $latin1 = [System.Text.Encoding]::GetEncoding(28591)
    $lines = New-Object System.Collections.Generic.List[object]
    $start = $offset
    while ($start -lt $bytes.Length) {
        $newline = [Array]::IndexOf($bytes, [byte]10, $start)
        $end = if ($newline -lt 0) { $bytes.Length } else { $newline + 1 }
        $chunk = New-Object byte[] ($end - $start)
        [Array]::Copy($bytes, $start, $chunk, 0, $end - $start)
        try {
            $text = $strict.GetString($chunk)
        } catch {
            $text = $latin1.GetString($chunk)
        }
        $lines.Add(@{ Bytes = $chunk; Text = $text })
        $start = $end
    }
    return @{ Lines = $lines; Bom = ($offset -eq 3) }
}

function Get-EqText {
    $read = Get-EqLines
    $builder = New-Object System.Text.StringBuilder
    foreach ($line in $read.Lines) { [void]$builder.Append($line.Text) }
    return @{ Text = $builder.ToString(); Bom = $read.Bom }
}

# The value of KEY in the file (the last line wins, as for docker compose), without CR, quotes or an inline comment;
# "" when the key is absent or blank.
function Get-EqFileValue {
    param([string]$Key)

    if (-not (Test-Path -LiteralPath $script:EqPath)) { return "" }
    $value = ""
    foreach ($line in ((Get-EqText).Text -split "\r?\n")) {
        if ($line.StartsWith("$Key=", [System.StringComparison]::Ordinal)) { $value = $line.Substring($Key.Length + 1) }
    }
    $value = $value.Trim()
    if ($value -notmatch '^["'']') { $value = ($value -replace '\s+#.*$', '').Trim() }
    return ($value -replace '["'']', '')
}

function Test-EqFileHasKey {
    param([string]$Key)

    foreach ($line in ((Get-EqText).Text -split "\r?\n")) {
        if ($line.StartsWith("$Key=", [System.StringComparison]::Ordinal)) { return $true }
    }
    return $false
}

# What the setting is now: a queued answer, else the file's value, else the default.
function Get-EqCurrent {
    param([string]$Key, [string]$Default = "")

    if ($script:EqChanges.Contains($Key)) { return [string]$script:EqChanges[$Key] }
    $value = Get-EqFileValue -Key $Key
    if ($value) { return $value }
    return $Default
}

# Queue a change only when it differs from what the setting is now.
function Set-EqAnswer {
    param([string]$Key, [string]$New, [string]$Default = "")

    if ($New -ne (Get-EqCurrent -Key $Key -Default $Default)) { $script:EqChanges[$Key] = $New }
}

# The text written after KEY= (quoted when .env would otherwise read it differently); $null for a value that cannot
# be written on one line.
function Format-EqValue {
    param([string]$Value)

    if ($Value -match "[\r\n]") { return $null }
    if ($Value -match ' #' -or $Value.Contains('$') -or $Value -match '^["'']' -or $Value.StartsWith(" ") -or $Value.EndsWith(" ")) {
        if ($Value.Contains("'")) { return $null }
        return "'$Value'"
    }
    return $Value
}

# -- Questions --------------------------------------------------------------------

# Enter keeps the current value, "-" sets ClearTo, anything else is the new value (checked by Validator, a script
# block returning $true or a problem text).
function Read-EqText {
    param([string]$Label, [string]$Current, [string]$ClearTo, [scriptblock]$Validator = $null)

    $shown = if ($Current) { "[$Current]" } else { "[not set]" }
    for ($attempt = 0; $attempt -lt $script:EqMaxTries; $attempt++) {
        $answer = Read-EqLine -Prompt "  $Label $shown (Enter keeps it, - clears it)"
        if ($answer -eq "") { return $Current }
        if ($answer -eq "-") { return $ClearTo }
        $problem = ""
        if ($null -eq (Format-EqValue -Value $answer)) {
            $problem = "That value cannot be saved in .env (no line breaks, and not both kinds of quote). Enter another value."
        } elseif ($Validator) {
            $verdict = & $Validator $answer
            if ($verdict -ne $true) { $problem = [string]$verdict }
        }
        if (-not $problem) { return $answer }
        Write-Warn $problem
        if ($script:EqEof) { return $Current }
    }
    Write-Warn "No usable answer was given, so the current value is kept."
    return $Current
}

# A key or token: never printed, only "[set]" (and the last four characters of a long one).
function Read-EqSecret {
    param([string]$Label, [string]$Current)

    $shown = "[not set]"
    if ($Current) {
        $shown = if ($Current.Length -ge 12) { "[set, ends in $($Current.Substring($Current.Length - 4))]" } else { "[set]" }
    }
    for ($attempt = 0; $attempt -lt $script:EqMaxTries; $attempt++) {
        $answer = Read-EqLine -Prompt "  $Label $shown (input hidden; Enter keeps it, - removes it)" -Secret $true
        if ($answer -eq "") { return $Current }
        if ($answer -eq "-") { return "" }
        if ($answer -notmatch '\s' -and $null -ne (Format-EqValue -Value $answer)) { return $answer }
        Write-Warn "A key cannot contain spaces or line breaks. Enter it again, or press Enter to keep the current one."
        if ($script:EqEof) { return $Current }
    }
    Write-Warn "No usable answer was given, so the current value is kept."
    return $Current
}

# A numbered choice; Enter keeps the current number.
function Read-EqChoice {
    param([string]$Label, [int]$Current, [int]$Max)

    for ($attempt = 0; $attempt -lt $script:EqMaxTries; $attempt++) {
        $answer = Read-EqLine -Prompt "  $Label [1-$Max, default $Current]"
        if ($answer -eq "") { return $Current }
        $number = 0
        if ([int]::TryParse($answer, [ref]$number) -and $number -ge 1 -and $number -le $Max) { return $number }
        Write-Warn "Enter a number from 1 to $Max, or press Enter to keep $Current."
        if ($script:EqEof) { return $Current }
    }
    Write-Warn "No usable answer was given, so the current value is kept."
    return $Current
}

# -- Checks of a typed value (a script block returns $true, or the problem text) ----

$script:EqEmailCheck = {
    param($Value)
    if ($Value -match '^[^@\s]+@[^@\s]+\.[^@\s]+$') { return $true }
    return "That does not look like an email address. Enter one like name@yourcompany.com, or press Enter to keep the current value."
}

$script:EqPortCheck = {
    param($Value)
    $number = 0
    if ($Value.Length -le 5 -and [int]::TryParse($Value, [ref]$number) -and $number -ge 1 -and $number -le 65535) { return $true }
    return "Enter a port number from 1 to 65535, or press Enter to keep the current one."
}

$script:EqBackupFolderCheck = {
    param($Value)
    $check = Test-BackupHostPath -Path $Value
    if ($check.Ok) {
        if ($check.Warning) { Write-Warn $check.Warning }
        $script:EqBackupFolderResult = $check.Path
        return $true
    }
    return "$($check.Message) Enter another folder, or press Enter to keep the current one."
}

$script:EqRecoveryFolderCheck = {
    param($Value)
    if ($Value -ne $Value.Trim()) {
        return "That folder name cannot be used: it may not start or end with a space. Enter another folder, or press Enter to keep the current one."
    }
    $normalised = $Value -replace '\\', '/'
    if ($normalised -notmatch '^([A-Za-z]:)?[A-Za-z0-9._/ -]+$') {
        return "That folder name cannot be used: only letters, digits, space and . _ - / \ are allowed (no `$, #, quotes, or a colon other than after a drive letter). Enter another folder, or press Enter to keep the current one."
    }
    $script:EqRecoveryFolderResult = $normalised
    return $true
}

# -- The plan ---------------------------------------------------------------------

$script:EqPlanCodes = @("starter", "builder", "agency", "business", "business_plus", "enterprise")

function Invoke-EqPlan {
    if ($script:EqPlanPreset) {
        Set-EqAnswer -Key "INITIAL_PLAN_CODE" -New $script:EqPlanPreset -Default "starter"
        Write-Ok "Plan: $($script:EqPlanPreset) (given on the command line)"
        return
    }
    $current = Get-EqCurrent -Key "INITIAL_PLAN_CODE" -Default "starter"
    $number = [Array]::IndexOf($script:EqPlanCodes, $current) + 1
    if ($number -lt 1) { $number = 1 }
    Write-PlanMenu
    $choice = Read-EqChoice -Label "Initial plan" -Current $number -Max 6
    Set-EqAnswer -Key "INITIAL_PLAN_CODE" -New $script:EqPlanCodes[$choice - 1] -Default "starter"
}

# -- Owner, address and certificate -----------------------------------------------

function Invoke-EqOwner {
    $name = Read-EqText -Label "Your name (shown in greetings)" -Current (Get-EqCurrent -Key "OWNER_NAME" -Default "Owner") -ClearTo "Owner"
    if (-not $name) { $name = "Owner" }
    Set-EqAnswer -Key "OWNER_NAME" -New $name -Default "Owner"
    $email = Read-EqText -Label "Owner email (for briefings and alerts)" -Current (Get-EqCurrent -Key "OWNER_EMAIL") -ClearTo "" -Validator $script:EqEmailCheck
    Set-EqAnswer -Key "OWNER_EMAIL" -New $email
}

function Invoke-EqAddress {
    $domain = Read-EqText -Label "Domain (localhost for this computer only)" -Current (Get-EqCurrent -Key "DOMAIN" -Default "localhost") -ClearTo "localhost"
    if (-not $domain) { $domain = "localhost" }
    Set-EqAnswer -Key "DOMAIN" -New $domain -Default "localhost"
    $script:EqAskedTls = $false
    if ($domain -ne "localhost") {
        $script:EqAskedTls = $true
        $tls = Read-EqText -Label "Email for the TLS certificate (Let's Encrypt expiry notices)" -Current (Get-EqCurrent -Key "ACME_EMAIL") -ClearTo "" -Validator $script:EqEmailCheck
        if (-not $tls -or $tls -match '@example\.(com|org|net)$') {
            Write-Warn "No usable email for the certificate. Set ACME_EMAIL in .env before the first HTTPS start, or the certificate request will fail."
        }
        Set-EqAnswer -Key "ACME_EMAIL" -New $tls
    }
}

# -- AI providers -----------------------------------------------------------------

# True only when Docker answered and this project's database volume is not there (a first installation; see
# Test-ComposeProjectIsFresh). A volume that exists, or any doubt (Docker not answering), is false: an installation that may hold data, with
# keys entered in the application, is never switched to test mode.
function Test-EqFreshInstall {
    $project = Get-ComposeProjectEnvValue -EnvFile ".env"
    if (-not $project) { $project = $env:COMPOSE_PROJECT_NAME }
    return (Test-ComposeProjectIsFresh -Project $project)
}

function Invoke-EqAi {
    $labels = [ordered]@{
        "ANTHROPIC_API_KEY"  = "Anthropic API key (needed for the AI)"
        "OPENAI_API_KEY"     = "OpenAI API key (also used for embeddings and voice)"
        "GOOGLE_API_KEY"     = "Google Gemini API key"
        "DEEPSEEK_API_KEY"   = "DeepSeek API key"
        "XAI_API_KEY"        = "xAI (Grok) API key"
        "MISTRAL_API_KEY"    = "Mistral API key"
        "PERPLEXITY_API_KEY" = "Perplexity API key (real-time web research)"
    }
    foreach ($key in $labels.Keys) {
        $value = Read-EqSecret -Label $labels[$key] -Current (Get-EqCurrent -Key $key)
        Set-EqAnswer -Key $key -New $value
    }
    $override = Get-EqCurrent -Key "MODEL_PROVIDER_OVERRIDE"
    if ($override -eq "ollama") {
        $url = Read-EqText -Label "Ollama URL" -Current (Get-EqCurrent -Key "OLLAMA_BASE_URL" -Default "http://host.docker.internal:11434") -ClearTo "http://host.docker.internal:11434"
        Set-EqAnswer -Key "OLLAMA_BASE_URL" -New $url -Default "http://host.docker.internal:11434"
        $model = Read-EqText -Label "Ollama model" -Current (Get-EqCurrent -Key "OLLAMA_DEFAULT_MODEL" -Default "llama3.2") -ClearTo "llama3.2"
        Set-EqAnswer -Key "OLLAMA_DEFAULT_MODEL" -New $model -Default "llama3.2"
    }
    # A first installation with no AI key at all starts in test mode; an installation that may hold keys entered in the
    # application is left as it is. A key newly added switches test mode off.
    $anyKey = $false
    $newKey = $false
    foreach ($key in $script:EqAiKeys) {
        $final = Get-EqCurrent -Key $key
        if ($final) { $anyKey = $true }
        if ($final -and -not (Get-EqFileValue -Key $key)) { $newKey = $true }
    }
    if (-not $anyKey -and -not $override) {
        if (Test-EqFreshInstall) {
            $script:EqChanges["MODEL_PROVIDER_OVERRIDE"] = "mock"
            Write-Warn "No AI key is set, so the AI runs in test mode (no real answers) for now. To add a key later, run: .\installer\install.ps1 -Reconfigure"
        } else {
            Write-Warn "This file holds no AI key. Keys added in the application are used as they are, and nothing was switched to test mode. If you have not added a key there either, add one here or in the application."
        }
    } elseif ($anyKey -and $newKey -and $override -eq "mock") {
        $script:EqChanges["MODEL_PROVIDER_OVERRIDE"] = ""
        Write-Info "An AI key was added, so test mode (MODEL_PROVIDER_OVERRIDE=mock) is switched off."
    }
}

# -- Email delivery ---------------------------------------------------------------

function Invoke-EqEmail {
    $provider = Get-EqCurrent -Key "EMAIL_PROVIDER" -Default "mock"
    Write-Host ""
    Write-Host "  Email delivery (trial and license reminders, approval alerts, briefings):" -ForegroundColor White
    if ($provider -ne "mock" -and $provider -ne "sendgrid") {
        Write-Info "Email is set up through $provider; it is kept as it is."
        return
    }
    Write-Host "  1) Skip -- reminders appear in the app and via Telegram only" -ForegroundColor Cyan
    Write-Host "  2) SendGrid (needs an API key and a sender address verified in SendGrid)" -ForegroundColor Cyan
    $now = if ($provider -eq "sendgrid") { 2 } else { 1 }
    $choice = Read-EqChoice -Label "Email option" -Current $now -Max 2
    if ($choice -eq 1) {
        Set-EqAnswer -Key "EMAIL_PROVIDER" -New "mock" -Default "mock"
        return
    }
    $currentKey = Get-EqCurrent -Key "SENDGRID_API_KEY"
    $currentSender = Get-EqCurrent -Key "EMAIL_FROM_ADDRESS"
    $key = Read-EqSecret -Label "SendGrid API key" -Current $currentKey
    $sender = Read-EqText -Label "Sender address verified in SendGrid" -Current $currentSender -ClearTo "" -Validator $script:EqEmailCheck
    if ($key -ne $currentKey -and $key -notmatch '^[A-Za-z0-9._-]*$') {
        Write-Warn "That SendGrid key has characters it cannot have, so the current one is kept."
        $key = $currentKey
    }
    if ($key -and $sender) {
        Set-EqAnswer -Key "SENDGRID_API_KEY" -New $key
        Set-EqAnswer -Key "EMAIL_FROM_ADDRESS" -New $sender
        Set-EqAnswer -Key "EMAIL_PROVIDER" -New "sendgrid" -Default "mock"
    } else {
        Write-Warn "A SendGrid API key and a sender address are both needed -- email stays off."
        Set-EqAnswer -Key "EMAIL_PROVIDER" -New "mock" -Default "mock"
    }
}

# -- Voice ------------------------------------------------------------------------

function Invoke-EqVoice {
    $now = switch (Get-EqCurrent -Key "TTS_PROVIDER" -Default "mock") {
        "elevenlabs" { 1 }
        "openai" { 2 }
        "voicebox" { 3 }
        default { 4 }
    }
    Write-Host ""
    Write-Host "  Voice (speech-to-text + spoken responses):" -ForegroundColor White
    Write-Host "  1) ElevenLabs (best quality speech, needs an API key)" -ForegroundColor Cyan
    Write-Host "  2) OpenAI (speech-to-text and spoken responses, needs your OpenAI API key)" -ForegroundColor Cyan
    Write-Host "  3) Voicebox (local/self-hosted, free, needs a URL to your own instance)" -ForegroundColor Cyan
    Write-Host "  4) Skip -- no voice for now" -ForegroundColor Cyan
    $choice = Read-EqChoice -Label "Voice option" -Current $now -Max 4
    # The voice settings are written only for a choice that differs from the file: Enter never replaces a provider (for
    # example a speech-to-text provider set by hand) with the one the choice implies.
    $changed = ($choice -ne $now)
    switch ($choice) {
        1 {
            $key = Read-EqSecret -Label "ElevenLabs API key" -Current (Get-EqCurrent -Key "ELEVENLABS_API_KEY")
            if (-not $key) {
                if ($changed) {
                    Write-Warn "No ElevenLabs key is set -- voice stays off."
                    Set-EqAnswer -Key "TTS_PROVIDER" -New "mock" -Default "mock"
                    Set-EqAnswer -Key "STT_PROVIDER" -New "mock" -Default "mock"
                } else {
                    Write-Warn "No ElevenLabs key is stored in this file. The voice settings are left as they are."
                }
            } else {
                Set-EqAnswer -Key "ELEVENLABS_API_KEY" -New $key
                $voiceId = Read-EqText -Label "ElevenLabs voice ID (blank uses their default voice)" -Current (Get-EqCurrent -Key "ELEVENLABS_VOICE_ID") -ClearTo ""
                Set-EqAnswer -Key "ELEVENLABS_VOICE_ID" -New $voiceId
                if ($changed) {
                    Set-EqAnswer -Key "TTS_PROVIDER" -New "elevenlabs" -Default "mock"
                    $stt = if (Get-EqCurrent -Key "OPENAI_API_KEY") { "openai" } else { "mock" }
                    Set-EqAnswer -Key "STT_PROVIDER" -New $stt -Default "mock"
                }
            }
        }
        2 {
            $openai = Get-EqCurrent -Key "OPENAI_API_KEY"
            if (-not $openai) {
                $openai = Read-EqSecret -Label "OpenAI API key (used for both speech-to-text and spoken responses)" -Current ""
                Set-EqAnswer -Key "OPENAI_API_KEY" -New $openai
            }
            if (-not $openai -and $changed) {
                Write-Warn "No OpenAI key is set -- voice stays off."
                Set-EqAnswer -Key "TTS_PROVIDER" -New "mock" -Default "mock"
                Set-EqAnswer -Key "STT_PROVIDER" -New "mock" -Default "mock"
            } elseif (-not $openai) {
                Write-Warn "No OpenAI key is stored in this file. The voice settings are left as they are."
            } elseif ($changed) {
                Set-EqAnswer -Key "TTS_PROVIDER" -New "openai" -Default "mock"
                Set-EqAnswer -Key "STT_PROVIDER" -New "openai" -Default "mock"
            }
        }
        3 {
            $url = Read-EqText -Label "Voicebox URL" -Current (Get-EqCurrent -Key "VOICEBOX_API_URL" -Default "http://voicebox:17493") -ClearTo "http://voicebox:17493"
            Set-EqAnswer -Key "VOICEBOX_API_URL" -New $url -Default "http://voicebox:17493"
            if ($changed) {
                Set-EqAnswer -Key "TTS_PROVIDER" -New "voicebox" -Default "mock"
                Set-EqAnswer -Key "STT_PROVIDER" -New "voicebox" -Default "mock"
            }
        }
        default {
            if ($changed) {
                Set-EqAnswer -Key "TTS_PROVIDER" -New "mock" -Default "mock"
                Set-EqAnswer -Key "STT_PROVIDER" -New "mock" -Default "mock"
            }
        }
    }
}

# -- Port, folders, Telegram ------------------------------------------------------

function Invoke-EqPort {
    $port = Read-EqText -Label "Frontend port" -Current (Get-EqCurrent -Key "FRONTEND_PORT" -Default "3000") -ClearTo "3000" -Validator $script:EqPortCheck
    if (-not $port) { $port = "3000" }
    Set-EqAnswer -Key "FRONTEND_PORT" -New $port -Default "3000"
}

function Invoke-EqFolders {
    Write-Host ""
    Write-Host "  Backups and recovery: protection against losing this computer is finished in the application" -ForegroundColor White
    Write-Host "  ('Protect your business'). The two folders below are optional." -ForegroundColor White
    $script:EqBackupFolderResult = ""
    $folder = Read-EqText -Label "Backup folder on this computer" -Current (Get-EqCurrent -Key "BACKUP_HOST_PATH" -Default "./backups") -ClearTo "./backups" -Validator $script:EqBackupFolderCheck
    if ($script:EqBackupFolderResult -and $folder -ne (Get-EqCurrent -Key "BACKUP_HOST_PATH" -Default "./backups")) { $folder = $script:EqBackupFolderResult }
    if (-not $folder) { $folder = "./backups" }
    Set-EqAnswer -Key "BACKUP_HOST_PATH" -New $folder -Default "./backups"
    $script:EqRecoveryFolderResult = ""
    $external = Read-EqText -Label "External folder for recovery points (second disk, USB drive or mounted share)" -Current (Get-EqCurrent -Key "RECOVERY_EXTERNAL_PATH" -Default "./backups-external") -ClearTo "./backups-external" -Validator $script:EqRecoveryFolderCheck
    if ($script:EqRecoveryFolderResult -and $external -ne (Get-EqCurrent -Key "RECOVERY_EXTERNAL_PATH" -Default "./backups-external")) {
        $external = $script:EqRecoveryFolderResult
        if (-not (Test-Path -LiteralPath $external)) {
            try { New-Item -ItemType Directory -Force -Path $external | Out-Null }
            catch { Write-Warn "Could not create directory: $external -- it must exist before recovery points can be stored there." }
        }
    }
    if (-not $external) { $external = "./backups-external" }
    Set-EqAnswer -Key "RECOVERY_EXTERNAL_PATH" -New $external -Default "./backups-external"
    Write-Host ""
    $token = Read-EqSecret -Label "Telegram bot token (optional, for mobile approvals)" -Current (Get-EqCurrent -Key "TELEGRAM_BOT_TOKEN")
    Set-EqAnswer -Key "TELEGRAM_BOT_TOKEN" -New $token
    $chat = Read-EqText -Label "Telegram owner chat ID (optional)" -Current (Get-EqCurrent -Key "TELEGRAM_OWNER_CHAT_ID") -ClearTo ""
    Set-EqAnswer -Key "TELEGRAM_OWNER_CHAT_ID" -New $chat
}

# -- Values derived from an answer ------------------------------------------------

# When the answer a value comes from changed, the value follows it only if the file still holds the old derivation
# (or nothing); a value edited by hand is kept and mentioned. RequirePresent leaves a key the file does not have alone.
function Set-EqDerived {
    param([string]$Key, [string]$Old, [string]$New, [bool]$RequirePresent = $false)

    if ($Old -eq $New) { return }
    if ($RequirePresent -and -not (Test-EqFileHasKey -Key $Key)) { return }
    if ($script:EqChanges.Contains($Key)) { return }
    $current = Get-EqFileValue -Key $Key
    if (-not $current -or $current -eq $Old) {
        $script:EqChanges[$Key] = $New
    } else {
        $script:EqManual.Add($Key)
    }
}

# The value the installer derives from the address: "api" for API_BASE_URL, anything else for ALLOWED_ORIGINS.
function Get-EqOrigin {
    param([string]$Domain, [string]$Port, [string]$What)

    if ($Domain -and $Domain -ne "localhost") { return "https://$Domain" }
    if ($What -eq "api") { return "http://localhost:8000" }
    return "http://localhost:$Port"
}

function Set-EqDerivedValues {
    param([string]$OldDomain, [string]$OldPort, [string]$OldOwner, [string]$OldEmail)

    $newDomain = Get-EqCurrent -Key "DOMAIN" -Default "localhost"
    $newPort = Get-EqCurrent -Key "FRONTEND_PORT" -Default "3000"
    $newOwner = Get-EqCurrent -Key "OWNER_NAME" -Default "Owner"
    $newEmail = Get-EqCurrent -Key "OWNER_EMAIL"
    Set-EqDerived -Key "API_BASE_URL" -Old (Get-EqOrigin $OldDomain $OldPort "api") -New (Get-EqOrigin $newDomain $newPort "api")
    Set-EqDerived -Key "ALLOWED_ORIGINS" -Old (Get-EqOrigin $OldDomain $OldPort "origin") -New (Get-EqOrigin $newDomain $newPort "origin")
    Set-EqDerived -Key "VITE_OWNER_NAME" -Old $OldOwner -New $newOwner -RequirePresent $true
    $oldMail = if ($OldEmail) { $OldEmail } else { "admin@example.com" }
    $newMail = if ($newEmail) { $newEmail } else { "admin@example.com" }
    Set-EqDerived -Key "VAPID_EMAIL" -Old "mailto:$oldMail" -New "mailto:$newMail" -RequirePresent $true
    if (-not $script:EqAskedTls) {
        Set-EqDerived -Key "ACME_EMAIL" -Old $oldMail -New $newMail
    }
}

# -- Writing the file -------------------------------------------------------------

# Rewrites the file with the queued changes through a temporary file beside it, then renames it over the original.
# Unknown keys, comments, ordering, the line endings, a byte-order mark and the bytes of a line that is not valid UTF-8
# stay exactly as they were: only a line a question owns is written again.
function Write-EqFile {
    $full = Get-EqFullPath
    $read = Get-EqLines
    $eol = "`n"
    foreach ($line in $read.Lines) { if ($line.Text.EndsWith("`r`n")) { $eol = "`r`n"; break } }
    $encoding = New-Object System.Text.UTF8Encoding($false)
    $written = @{}
    $stream = New-Object System.IO.MemoryStream
    if ($read.Bom) { $stream.Write([byte[]](0xEF, 0xBB, 0xBF), 0, 3) }
    $endsWithNewline = $true
    foreach ($line in $read.Lines) {
        $body = $line.Text -replace '\r?\n$', ''
        $lineEnd = $line.Text.Substring($body.Length)
        $replacement = $null
        foreach ($key in $script:EqChanges.Keys) {
            if ($body.StartsWith("$key=", [System.StringComparison]::Ordinal)) {
                $replacement = "$key=$(Format-EqValue -Value ([string]$script:EqChanges[$key]))"
                $written[$key] = $true
                break
            }
        }
        $chunk = if ($null -ne $replacement) { $encoding.GetBytes($replacement + $lineEnd) } else { $line.Bytes }
        $stream.Write($chunk, 0, $chunk.Length)
        $endsWithNewline = ($chunk.Length -gt 0 -and $chunk[$chunk.Length - 1] -eq 10)
    }
    $appended = $false
    foreach ($key in $script:EqChanges.Keys) {
        if ($written.ContainsKey($key)) { continue }
        if (-not $appended -and -not $endsWithNewline) {
            $chunk = $encoding.GetBytes($eol)
            $stream.Write($chunk, 0, $chunk.Length)
        }
        $appended = $true
        $chunk = $encoding.GetBytes("$key=$(Format-EqValue -Value ([string]$script:EqChanges[$key]))" + $eol)
        $stream.Write($chunk, 0, $chunk.Length)
    }
    $payload = $stream.ToArray()
    $temporary = "$full.tmp-$([guid]::NewGuid().ToString('N').Substring(0, 8))"
    try {
        New-Item -ItemType File -Path $temporary -Force | Out-Null
        Protect-EnvFile -Path $temporary -Quiet
        [System.IO.File]::WriteAllBytes($temporary, $payload)
        try {
            [System.IO.File]::Replace($temporary, $full, [NullString]::Value)
        } catch {
            Move-Item -LiteralPath $temporary -Destination $full -Force
        }
    } finally {
        if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force -ErrorAction SilentlyContinue }
    }
    Protect-EnvFile -Path $full -Quiet
}

function Complete-EnvReview {
    if ($script:EqChanges.Count -eq 0) {
        Write-Info "No settings changed: your .env stays exactly as it is."
    } else {
        $names = @($script:EqChanges.Keys) -join ", "
        Write-Info "These settings will change in .env: $names"
        $backup = Backup-ExistingEnvFile -Path ".env"
        if (-not $backup) {
            Write-Fail "Your .env could not be copied to a backup, so it was not changed. Copy it somewhere safe, then run the installer again."
            exit 1
        }
        try {
            Write-EqFile
        } catch {
            Write-Fail "Your .env could not be updated, so it was left as it was. The copy $backup is unchanged. $($_.Exception.Message)"
            exit 1
        }
        Write-Ok ".env updated. The previous file is saved as $backup."
    }
    foreach ($key in $script:EqManual) {
        Write-Warn "$key was set by hand, so it was not changed to follow your new answers. Edit it in .env if the address or name changed."
    }
}

# -- The choice between keeping and starting over ---------------------------------

# A database volume of this Docker project is still there, so new database and Redis passwords would not match it.
# The person types the project name to go on; anything else keeps the settings.
function Confirm-EqStartOver {
    $project = Get-ComposeProjectEnvValue -EnvFile ".env"
    if (-not $project) { $project = $env:COMPOSE_PROJECT_NAME }
    if (-not $project) {
        if (-not (Invoke-ComposeProjectPin -Mode "existing" -Interactive $true)) {
            Write-Fail "The installation was not changed (see above)."
            exit 1
        }
        $project = $env:COMPOSE_PROJECT_NAME
    }
    if (-not $project -or -not (Test-ComposeProjectHasData -Project $project)) { return $true }
    Write-Warn "This computer already holds the database of the Docker project '$project'. A new file would get new database and Redis passwords, but the database keeps the password it was created with, so $($script:BrandName) could not connect to it."
    Write-Warn "Your data would stay where it is. To really start empty you would also have to remove the volume ${project}_pgdata (this deletes the data)."
    $typed = Read-EqLine -Prompt "  Type the project name ($project) to start over anyway, or press Enter to keep your settings"
    return ($typed -eq $project)
}

# Asks whether to keep the existing .env or start over. Returns "kept" or "restart"; on "restart" the old file is
# already saved and the caller writes a fresh one.
function Read-EqMode {
    $script:EqPath = ".env"
    $script:EqEof = $false
    Write-Host ""
    Write-Host "  A settings file (.env) already exists in this folder." -ForegroundColor White
    Write-Host "  1) Keep my settings and review them (recommended)" -ForegroundColor Cyan
    Write-Host "     Every question below shows the value from your file. Press Enter to keep it." -ForegroundColor DarkGray
    Write-Host "     Passwords and keys the installer generated are never asked and never replaced." -ForegroundColor DarkGray
    Write-Host "  2) Start over with a new file" -ForegroundColor Cyan
    Write-Host "     The old file is saved as .env.backup-<date and time>. Credentials stored under its" -ForegroundColor DarkGray
    Write-Host "     CREDENTIAL_ENCRYPTION_KEY cannot be read with a new key." -ForegroundColor DarkGray
    $choice = Read-EqChoice -Label "Select" -Current 1 -Max 2
    if ($choice -ne 2) { return "kept" }
    if (Confirm-EqStartOver) {
        $backup = Backup-ExistingEnvFile -Path ".env"
        if (-not $backup) {
            Write-Fail "Your .env could not be copied to a backup, so it was not replaced. Copy it somewhere safe, then run the installer again."
            exit 1
        }
        Write-Warn "The previous .env was saved as $backup. Keep it: credentials stored under its CREDENTIAL_ENCRYPTION_KEY cannot be read with the new key."
        return "restart"
    }
    Write-Info "Keeping your settings and reviewing them instead."
    return "kept"
}

# The review of a kept .env: every question with the file's values as the defaults, then the write.
function Invoke-EnvReview {
    $script:EqPath = ".env"
    $script:EqChanges = New-Object System.Collections.Specialized.OrderedDictionary
    $script:EqManual = New-Object System.Collections.Generic.List[string]
    $script:EqAskedTls = $false
    $oldDomain = Get-EqCurrent -Key "DOMAIN" -Default "localhost"
    $oldPort = Get-EqCurrent -Key "FRONTEND_PORT" -Default "3000"
    $oldOwner = Get-EqCurrent -Key "OWNER_NAME" -Default "Owner"
    $oldEmail = Get-EqCurrent -Key "OWNER_EMAIL"
    Write-Host ""
    Write-Info "Reviewing your settings. Press Enter to keep a value."
    Invoke-EqPlan
    Invoke-EqOwner
    Invoke-EqAddress
    Invoke-EqAi
    Invoke-EqEmail
    Invoke-EqVoice
    Invoke-EqPort
    Invoke-EqFolders
    Set-EqDerivedValues -OldDomain $oldDomain -OldPort $oldPort -OldOwner $oldOwner -OldEmail $oldEmail
    Complete-EnvReview
}
