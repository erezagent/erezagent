# ensure-env-keys.ps1 -- append any missing known .env keys with a safe
# default, without ever touching a key that's already present.
#
# See ensure-env-keys.sh for the full rationale: upgrade scripts only ever
# rewrite EREZAGENT_VERSION=, so a new optional key added in a later release
# never reaches an existing .env on upgrade. install.ps1's own "keep existing
# .env" path (declining the overwrite prompt) had the exact same gap until
# v4.32.0 -- this file's functions are now called from both places against
# the shared list in known-env-keys.ps1.
#
# Usage: Add-MissingEnvKeys -Path .env -Pairs @("KEY1=default1", "KEY2=default2")
# Idempotent -- safe to call on every upgrade, every release.
#
# This file also provides Repair-EnvSecrets (below) for the handful of keys
# that need a real generated value rather than a static default.

# Read-EnvBytesText / Write-EnvBytesText / ConvertTo-EnvByteText -- read and write an .env without changing a byte
# nobody meant to change. The file is read as one character per byte (Latin-1), so a line that is not valid UTF-8, a
# comment in another encoding or a byte-order mark comes back out exactly as it went in; a ReadAllText/WriteAllText
# round trip would replace such bytes. Text that is put into the file (a default, a generated secret) goes through
# ConvertTo-EnvByteText first, which turns its UTF-8 bytes into the same one-character-per-byte form.
function Read-EnvBytesText {
    param([Parameter(Mandatory = $true)][string]$Path)

    $bytes = [System.IO.File]::ReadAllBytes($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path))
    $offset = 0
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { $offset = 3 }
    $latin1 = [System.Text.Encoding]::GetEncoding(28591)
    return @{ Text = $latin1.GetString($bytes, $offset, $bytes.Length - $offset); Bom = ($offset -eq 3) }
}

function ConvertTo-EnvByteText {
    param([string]$Value)

    return [System.Text.Encoding]::GetEncoding(28591).GetString((New-Object System.Text.UTF8Encoding($false)).GetBytes($Value))
}

function Write-EnvBytesText {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Text,
        [bool]$Bom = $false
    )

    $payload = [System.Text.Encoding]::GetEncoding(28591).GetBytes($Text)
    if ($Bom) { $payload = [byte[]](@(0xEF, 0xBB, 0xBF) + $payload) }
    [System.IO.File]::WriteAllBytes($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path), $payload)
}

function Add-MissingEnvKeys {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string[]]$Pairs
    )

    if (-not (Test-Path $Path)) { return }

    $existing = Get-Content $Path -Raw
    # Keep the file's own line ending (Add-Content would use the platform's, which
    # mixes endings in a CRLF .env when PowerShell runs on Linux or macOS).
    $eol = if ($existing -and $existing.Contains("`r`n")) { "`r`n" } else { "`n" }
    $toAdd = New-Object System.Collections.Generic.List[string]
    foreach ($pair in $Pairs) {
        $key = $pair.Split('=')[0]
        if ($existing -notmatch "(?m)^$([regex]::Escape($key))=") {
            $toAdd.Add($pair)
        }
    }
    $added = $toAdd.Count
    if ($added -gt 0) {
        # A hand-edited .env may not end with a newline; appending straight after
        # it would glue the first new key onto the last existing line.
        $lead = if ($existing -and -not $existing.EndsWith("`n")) { $eol } else { "" }
        $payload = $lead + (($toAdd -join $eol) + $eol)
        [System.IO.File]::AppendAllText($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path), $payload, (New-Object System.Text.UTF8Encoding($false)))
    }

    if ($added -gt 0 -and (Get-Command Write-Info -ErrorAction SilentlyContinue)) {
        Write-Info "Added $added new key(s) to $Path (defaults -- edit to configure)."
    }
}

# Set-BlankEnvKeys -- set a known key to its default only when the key is
# present but blank (KEY=, KEY="" or KEY='' with optional trailing spaces).
#
# See fill_blank_env_keys in ensure-env-keys.sh: Add-MissingEnvKeys above only
# ever ADDS missing keys, so a key an earlier installer wrote as a blank
# placeholder (for example LICENSE_PUBLIC_KEY=) would stay blank forever. A key
# with ANY non-blank value is never touched, so an operator override always
# survives. Line endings, a byte-order mark and every other byte are preserved
# (the file is read and written byte for byte), only when something was actually filled. The default is
# inserted through a match evaluator, so backslashes and dollar signs in it
# are literal.
#
# Usage: Set-BlankEnvKeys -Path .env -Pairs @("KEY1=default1", "KEY2=default2")
# Idempotent -- once a key has a value, later runs change nothing.
function Set-BlankEnvKeys {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string[]]$Pairs
    )

    if (-not (Test-Path $Path)) { return }

    $read = Read-EnvBytesText -Path $Path
    $text = $read.Text
    $filled = 0
    foreach ($pair in $Pairs) {
        $idx = $pair.IndexOf('=')
        $key = $pair.Substring(0, $idx)
        $value = $pair.Substring($idx + 1)
        $pattern = "(?m)^$([regex]::Escape($key))=(?:[ \t]*|`"`"|'')(?=\r?$)"
        $replacement = ConvertTo-EnvByteText "$key=$value"
        $evaluator = [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $replacement }.GetNewClosure()
        $newText = [regex]::Replace($text, $pattern, $evaluator)
        if ($newText -ne $text) {
            $filled++
            $text = $newText
        }
    }

    if ($filled -gt 0) {
        Write-EnvBytesText -Path $Path -Text $text -Bom $read.Bom
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Filled $filled blank key(s) in $Path with the shipped default."
        }
    }
}

# New-EnvSecret -- a random alphanumeric secret of the given length.
function New-EnvSecret([int]$Length) {
    # Cryptographically secure bytes (Get-Random is not): a byte at or above
    # 248 (4 x 62) is dropped so each of the 62 characters is equally likely.
    $alphabet = [char[]]'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $buffer = New-Object byte[] 1
    $secret = New-Object System.Text.StringBuilder
    try {
        while ($secret.Length -lt $Length) {
            $rng.GetBytes($buffer)
            if ($buffer[0] -lt 248) { [void]$secret.Append($alphabet[$buffer[0] % 62]) }
        }
    } finally {
        $rng.Dispose()
    }
    $secret.ToString()
}

# Test-EnvKeyBlank -- $true when the key is present and its value is empty: KEY=, KEY="" or KEY='' with optional
# spaces (the lines come from Get-Content, so a CRLF file reads like an LF one). $MissingCounts makes an absent
# key count as blank too.
function Test-EnvKeyBlank {
    param([string[]]$Lines, [string]$Key, [bool]$MissingCounts = $false)

    $found = $false
    foreach ($line in $Lines) {
        if ($line -match "^$([regex]::Escape($Key))=(.*)$") {
            $found = $true
            $value = $Matches[1].Trim()
            if ($value -eq "" -or $value -eq '""' -or $value -eq "''") { return $true }
        }
    }
    if (-not $found) { return $MissingCounts }
    return $false
}

# Get-EnvLineValue -- the value of the last KEY= line, trimmed and without quotes; "" when the key is absent.
function Get-EnvLineValue {
    param([string[]]$Lines, [string]$Key)

    $value = ""
    foreach ($line in $Lines) {
        if ($line -match "^$([regex]::Escape($Key))=(.*)$") { $value = $Matches[1].Trim().Trim('"').Trim("'") }
    }
    return $value
}

# Repair-EnvStartupGuards -- make an existing .env pass the API's and worker's
# startup checks (backend/api/startup_guards.py). Those checks refuse to start a
# production process with the licence gate switched off, authentication
# disabled, or a signing secret that is short or a placeholder. Older
# env.example files shipped LICENSE_MODE=dev as the default, so an .env that
# was kept from an older install crash-looped the api on every start. Nothing
# is touched when APP_ENV=development. Idempotent.
#
#   LICENSE_MODE=dev      -> local when LICENSE_FILE_PATH is set, else evaluation
#   DISABLE_AUTH=true     -> false
#   JWT_SECRET_KEY / EREZAGENT_API_KEY set but under 32 characters or a
#                         placeholder -> a freshly generated value
#   LICENSE_TEST_NOW set outside a test or demo installation -> blank (this one
#                         also when APP_ENV=development)
#   VENDOR_CONTACT_EMAIL / VENDOR_RENEWAL_URL still at the default of an earlier
#                         release -> the current default (also when
#                         APP_ENV=development; any other value is kept)
#
# Line endings, a byte-order mark and every other byte are preserved (the file is
# read and written byte for byte), only when something changed.
#
# Usage: Repair-EnvStartupGuards -Path .env
function Repair-EnvStartupGuards {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path $Path)) { return }

    $read = Read-EnvBytesText -Path $Path
    $text = $read.Text
    $changes = New-Object System.Collections.Generic.List[string]

    # When a key appears more than once the last one counts, as it does for
    # docker compose's env_file; Set-EnvText rewrites every occurrence.
    function Get-EnvText([string]$Body, [string]$Key) {
        $all = [regex]::Matches($Body, "(?m)^$([regex]::Escape($Key))=(.*?)\r?$")
        if ($all.Count -eq 0) { return "" }
        $value = $all[$all.Count - 1].Groups[1].Value.Trim()
        # An inline comment (" #...") on an unquoted value is not part of the value.
        if ($value.Length -gt 0 -and $value[0] -ne '"' -and $value[0] -ne "'") {
            $value = ([regex]::Split($value, "\s+#", 2))[0].Trim()
        }
        return $value.Trim('"').Trim("'").Trim()
    }
    function Set-EnvText([string]$Body, [string]$Key, [string]$Value) {
        $pattern = "(?m)^$([regex]::Escape($Key))=.*?(?=\r?$)"
        $replacement = ConvertTo-EnvByteText "$Key=$Value"
        $evaluator = [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $replacement }.GetNewClosure()
        return [regex]::Replace($Body, $pattern, $evaluator)
    }

    # The API treats exactly "development" as development and an unset APP_ENV as
    # production. The licence and secret checks apply to production, prod and live
    # only; the authentication switch applies to every other value.
    $appEnv = Get-EnvText $text "APP_ENV"
    if (-not $appEnv) { $appEnv = "production" }

    # The licence test clock is for test and demo installations only; the API and the
    # worker refuse to start with it anywhere else, development included.
    if ((Get-EnvText $text "LICENSE_TEST_NOW") -and -not (@("test", "demo") -contains $appEnv.ToLower())) {
        $text = Set-EnvText $text "LICENSE_TEST_NOW" ""
        $changes.Add("LICENSE_TEST_NOW is only for test and demo installations; removed its value.")
    }

    # The vendor contact defaults of earlier releases (a personal mailbox and a placeholder page) become the current
    # ones; the same pairs as startup_guard_repair.py and ensure-env-keys.sh.
    foreach ($vendor in @(
            @("VENDOR_CONTACT_EMAIL", "erez.rozenbaum@gmail.com", "billing@erezagent.com"),
            @("VENDOR_RENEWAL_URL", "https://www.erezagent.com", "https://license.erezagent.com"))) {
        if ((Get-EnvText $text $vendor[0]).ToLower().TrimEnd("/") -ceq $vendor[1]) {
            $text = Set-EnvText $text $vendor[0] $vendor[2]
            $changes.Add("$($vendor[0]) held the default of an earlier release; set $($vendor[0])=$($vendor[2]).")
        }
    }

    if ($appEnv -ceq "development") {
        if ($changes.Count -gt 0) {
            Write-EnvBytesText -Path $Path -Text $text -Bom $read.Bom
            if (Get-Command Protect-EnvFile -ErrorAction SilentlyContinue) { Protect-EnvFile -Path $Path }
            foreach ($message in $changes) {
                if (Get-Command Write-Info -ErrorAction SilentlyContinue) { Write-Info $message }
            }
        }
        return
    }
    $productionLike = @("production", "prod", "live") -contains $appEnv.ToLower()

    if ($productionLike -and (Get-EnvText $text "LICENSE_MODE").ToLower() -eq "dev") {
        $newMode = if (Get-EnvText $text "LICENSE_FILE_PATH") { "local" } else { "evaluation" }
        $text = Set-EnvText $text "LICENSE_MODE" $newMode
        $changes.Add("LICENSE_MODE=dev is not allowed outside development; set LICENSE_MODE=$newMode.")
    }

    if (@("true", "1", "yes", "on", "y", "t") -contains (Get-EnvText $text "DISABLE_AUTH").ToLower()) {
        $text = Set-EnvText $text "DISABLE_AUTH" "false"
        $changes.Add("DISABLE_AUTH was on; set DISABLE_AUTH=false. Sign in with ADMIN_USERNAME and ADMIN_PASSWORD from .env.")
    }

    $placeholders = @("change_me", "changeme", "change-me", "not_for_production", "your_secret", "your-secret", "placeholder", "replace_me", "replace-me")
    foreach ($key in @("JWT_SECRET_KEY", "EREZAGENT_API_KEY")) {
        $value = Get-EnvText $text $key
        if (-not $productionLike -or -not $value) { continue }
        $lowered = $value.ToLower()
        $weak = $value.Length -lt 32
        foreach ($fragment in $placeholders) {
            if ($lowered.Contains($fragment)) { $weak = $true }
        }
        if ($weak) {
            $text = Set-EnvText $text $key (New-EnvSecret 48)
            if ($key -eq "JWT_SECRET_KEY") {
                $changes.Add("JWT_SECRET_KEY was too weak for production; generated a new one (everyone signs in again).")
            } else {
                $changes.Add("EREZAGENT_API_KEY was too weak for production; generated a new one (update any script that uses the old key).")
            }
        }
    }

    if ($changes.Count -eq 0) { return }
    Write-EnvBytesText -Path $Path -Text $text -Bom $read.Bom
    if (Get-Command Protect-EnvFile -ErrorAction SilentlyContinue) { Protect-EnvFile -Path $Path }
    foreach ($message in $changes) {
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) { Write-Info $message }
    }
}

# Repair-EnvSecrets -- backfill a REAL secret for the handful of
# security-critical keys that Add-MissingEnvKeys above can only ever add with
# a blank default (a real value can't be a static default -- it must be
# generated). A blank value here means "never configured", not
# "intentionally empty": POSTGRES_APP_PASSWORD blank means RLS enforcement
# (migration 205) stays inert; SANDBOX_EXECUTOR_INTERNAL_TOKEN /
# DOC_RENDERER_INTERNAL_TOKEN blank means those services' own internal-auth
# check 401s every real call forever, silently. Requires harden-env.ps1's
# Protect-EnvFile to already be dot-sourced. Idempotent -- only fills a key
# that's genuinely blank; calling it repeatedly is a no-op past the first
# real fix.
#
# -SkipLiveRotation leaves the three default passwords of the database, Redis and Grafana alone: changing them
# changes running services, so the upgrade calls Invoke-DefaultPasswordRotation itself once it is past its
# point of no return.
#
# Usage: Repair-EnvSecrets -Path .env [-SkipLiveRotation]
function Repair-EnvSecrets {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [switch]$SkipLiveRotation
    )

    if (-not (Test-Path $Path)) { return }

    Repair-EnvStartupGuards -Path $Path

    $envLines = Get-Content $Path

    # CREDENTIAL_ENCRYPTION_KEY must be a Fernet key (URL-safe base64 of 32 bytes,
    # 44 characters). install.ps1 before v4.89.1 generated a key that is not, which
    # made the API restart in a loop. A malformed key cannot have encrypted
    # anything, so replacing it loses no data. A blank key is left alone and a
    # well-formed key is never touched.
    $encLine = $envLines | Where-Object { $_ -match "^CREDENTIAL_ENCRYPTION_KEY=" } | Select-Object -First 1
    $encKey = if ($encLine) { (($encLine -split "=", 2)[1]).Trim().Trim('"').Trim("'") } else { "" }
    if ($encKey -and ($encKey.Contains("+") -or $encKey.Contains("/"))) {
        # A key written in standard base64 ('+' and '/') is the same key as its URL-safe spelling, the only one
        # newer cryptography releases accept. Rewriting the spelling keeps every stored credential readable.
        $encKey = $encKey.Replace("+", "-").Replace("/", "_")
        Set-EnvValue -Path $Path -Key "CREDENTIAL_ENCRYPTION_KEY" -Value "$encKey"
        Protect-EnvFile -Path $Path
        $envLines = Get-Content $Path
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "CREDENTIAL_ENCRYPTION_KEY is now written in its URL-safe form (the same key)."
        }
    }
    if ($encKey) {
        $encValid = $false
        if ($encKey.Length -eq 44) {
            try {
                $encValid = ([Convert]::FromBase64String($encKey.Replace("-", "+").Replace("_", "/"))).Length -eq 32
            } catch { $encValid = $false }
        }
        if (-not $encValid -and $env:EREZAGENT_RECOVER_MODE -eq "1") {
            # A recovery restores data that this key encrypted. A made-up replacement would make every restored
            # credential unreadable for good, so recover mode never replaces it (docs/100 6.3).
            if (Get-Command Write-Fail -ErrorAction SilentlyContinue) {
                Write-Fail "CREDENTIAL_ENCRYPTION_KEY is not a valid key, and it is never replaced during a recovery: the restored credentials depend on it. Nothing was changed."
            }
            return
        }
        if (-not $encValid) {
            if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
                Write-Info "CREDENTIAL_ENCRYPTION_KEY is not a valid Fernet key; generating a valid one..."
            }
            $newBytes = New-Object byte[] 32
            [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($newBytes)
            $newEncKey = ([Convert]::ToBase64String($newBytes)).Replace("+", "-").Replace("/", "_")
            Set-EnvValue -Path $Path -Key "CREDENTIAL_ENCRYPTION_KEY" -Value "$newEncKey"
            Protect-EnvFile -Path $Path
            $envLines = Get-Content $Path
            if (Get-Command Write-Ok -ErrorAction SilentlyContinue) {
                Write-Ok "Credential encryption key replaced (the old value could not have encrypted anything)."
            }
        }
    }

    if (Test-EnvKeyBlank -Lines $envLines -Key "POSTGRES_APP_PASSWORD") {
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Generating app-role database password (Release 2 RLS enforcement)..."
        }
        $pgAppPass = New-EnvSecret 48
        Set-EnvValue -Path $Path -Key "POSTGRES_APP_PASSWORD" -Value "$pgAppPass"
        Protect-EnvFile -Path $Path
        if (Get-Command Write-Ok -ErrorAction SilentlyContinue) {
            Write-Ok "App-role password generated. Migration will provision the role automatically."
        }
    }

    # The API refuses to start in production with APP_DATABASE_URL empty (startup_guards.py): it would connect as the
    # Postgres superuser and bypass row-level security. A password that is set while the URL is blank or missing gets
    # the URL built from it.
    $envLines = Get-Content $Path
    $appPass = Get-EnvLineValue -Lines $envLines -Key "POSTGRES_APP_PASSWORD"
    if ($appPass -and (Test-EnvKeyBlank -Lines $envLines -Key "APP_DATABASE_URL" -MissingCounts $true)) {
        $pgAppUser = Get-EnvLineValue -Lines $envLines -Key "POSTGRES_APP_USER"
        if ([string]::IsNullOrWhiteSpace($pgAppUser)) { $pgAppUser = "erezagent_app" }
        $pgDb = Get-EnvLineValue -Lines $envLines -Key "POSTGRES_DB"
        if ([string]::IsNullOrWhiteSpace($pgDb)) { $pgDb = "erezagent" }
        $encodedUser = [System.Uri]::EscapeDataString($pgAppUser)
        $encodedPass = [System.Uri]::EscapeDataString($appPass)
        Set-EnvValue -Path $Path -Key "APP_DATABASE_URL" -Value "postgresql+asyncpg://${encodedUser}:${encodedPass}@db:5432/${pgDb}"
        Protect-EnvFile -Path $Path
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "APP_DATABASE_URL was empty while POSTGRES_APP_PASSWORD is set; rebuilt it from the password."
        }
    }

    $envLines = Get-Content $Path
    if (Test-EnvKeyBlank -Lines $envLines -Key "SANDBOX_EXECUTOR_INTERNAL_TOKEN") {
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Generating sandbox-executor internal token (was undefined)..."
        }
        $sandboxToken = New-EnvSecret 48
        Set-EnvValue -Path $Path -Key "SANDBOX_EXECUTOR_INTERNAL_TOKEN" -Value "$sandboxToken"
        Protect-EnvFile -Path $Path
        if (Get-Command Write-Ok -ErrorAction SilentlyContinue) {
            Write-Ok "Sandbox executor token generated."
        }
    }

    $envLines = Get-Content $Path
    if (Test-EnvKeyBlank -Lines $envLines -Key "DOC_RENDERER_INTERNAL_TOKEN") {
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Generating doc-renderer internal token (was undefined)..."
        }
        $docRendererToken = New-EnvSecret 48
        Set-EnvValue -Path $Path -Key "DOC_RENDERER_INTERNAL_TOKEN" -Value "$docRendererToken"
        Protect-EnvFile -Path $Path
        if (Get-Command Write-Ok -ErrorAction SilentlyContinue) {
            Write-Ok "Doc renderer token generated."
        }
    }

    # v4.107.0: the shared secret of the optional built-in browser sidecar's front (blank refuses every call).
    $envLines = Get-Content $Path
    if (Test-EnvKeyBlank -Lines $envLines -Key "PLAYWRIGHT_MCP_TOKEN") {
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Generating the built-in browser sidecar token (was undefined)..."
        }
        $playwrightMcpToken = New-EnvSecret 48
        Set-EnvValue -Path $Path -Key "PLAYWRIGHT_MCP_TOKEN" -Value "$playwrightMcpToken"
        Protect-EnvFile -Path $Path
        if (Get-Command Write-Ok -ErrorAction SilentlyContinue) {
            Write-Ok "Browser sidecar token generated."
        }
    }

    # v4.121.0: the shared secret of monitoring alerts (blank: Grafana keeps its own Telegram contact point, if
    # the installation file has one, and the application refuses every alert).
    $envLines = Get-Content $Path
    if (Test-EnvKeyBlank -Lines $envLines -Key "GRAFANA_ALERT_WEBHOOK_SECRET") {
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Generating the monitoring alert secret (was undefined)..."
        }
        $grafanaAlertSecret = New-EnvSecret 48
        Set-EnvValue -Path $Path -Key "GRAFANA_ALERT_WEBHOOK_SECRET" -Value "$grafanaAlertSecret"
        Protect-EnvFile -Path $Path
        if (Get-Command Write-Ok -ErrorAction SilentlyContinue) {
            Write-Ok "Monitoring alert secret generated."
        }
    }

    # v4.117.0: the shared secret of the data gateway (blank refuses every call, and data sources
    # show as not available).
    $envLines = Get-Content $Path
    if (Test-EnvKeyBlank -Lines $envLines -Key "DATA_GATEWAY_INTERNAL_TOKEN") {
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Generating the data gateway internal token (was undefined)..."
        }
        $dataGatewayToken = New-EnvSecret 48
        Set-EnvValue -Path $Path -Key "DATA_GATEWAY_INTERNAL_TOKEN" -Value "$dataGatewayToken"
        Protect-EnvFile -Path $Path
        if (Get-Command Write-Ok -ErrorAction SilentlyContinue) {
            Write-Ok "Data gateway token generated."
        }
    }

    if (-not $SkipLiveRotation) { Invoke-DefaultPasswordRotation -Path $Path }
}

# Invoke-DefaultPasswordRotation -- see the v4.50.0 note below. Changes a running service's own password, then
# rewrites .env to match, so call it only when changing running services is acceptable.
function Invoke-DefaultPasswordRotation {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path $Path)) { return }

    # v4.50.0: rotate POSTGRES_PASSWORD / REDIS_PASSWORD / GRAFANA_ADMIN_PASSWORD
    # out of their known-default placeholder values. Real gap found live:
    # main.py's _refuse_default_credentials() (new in v4.49.0, A02-03) hard-
    # refuses to start the API whenever one of these still resolves to a
    # known placeholder -- but neither install.ps1's "keep existing .env"
    # path nor upgrade.ps1 ever touched these 3 keys before, so a customer
    # whose .env predates this guard hit a startup crash with no
    # remediation path (confirmed live against the real published v4.49.0
    # image). Postgres and Grafana only apply their admin password at first
    # boot -- rewriting .env alone would desync it from what's already
    # baked into the running service, trading this crash for a real
    # authentication failure instead. So when the service is currently
    # running, its live credential is rotated first (confirmed working via
    # `ALTER USER`/`grafana-cli admin reset-admin-password`, both routed
    # through the service's own local trust-authenticated exec, no old
    # password needed); only then is .env rewritten to match. Redis has no
    # such first-boot-only behavior, but IS left running across most of an
    # upgrade ("DB + Redis stay up") -- so its live `CONFIG SET requirepass`
    # is rotated the same way, not left to a restart that may not happen
    # this run.
    #
    # Real gap found by this release's own independent re-audit: checking
    # only `docker compose ps -q <service>` (running containers only)
    # cannot distinguish "never created" (safe to just rewrite .env -- first
    # boot will consume it) from "created earlier, currently stopped" (NOT
    # safe -- Postgres/Grafana already baked a password into that container
    # at its own first boot, and .env alone would desync from it). `-aq`
    # (any state) resolves that: a stopped-but-existing container now fails
    # loudly instead of silently proceeding.
    $envLines = Get-Content $Path
    $pgPassLine = $envLines | Where-Object { $_ -match "^POSTGRES_PASSWORD=" }
    $pgPass = if ($pgPassLine) { (($pgPassLine -split "=", 2)[1]).Trim().Trim('"').Trim("'") } else { "" }
    if ($pgPass -eq "erezagent_dev_change_me") {
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Detected default POSTGRES_PASSWORD -- rotating to a real generated value..."
        }
        $newPgPass = New-EnvSecret 48
        $pgUserLine = $envLines | Where-Object { $_ -match "^POSTGRES_USER=" }
        $pgUser = if ($pgUserLine) { ($pgUserLine -split "=", 2)[1] } else { "" }
        if ([string]::IsNullOrWhiteSpace($pgUser)) { $pgUser = "erezagent" }
        $pgDbLine = $envLines | Where-Object { $_ -match "^POSTGRES_DB=" }
        $pgDb = if ($pgDbLine) { ($pgDbLine -split "=", 2)[1] } else { "" }
        if ([string]::IsNullOrWhiteSpace($pgDb)) { $pgDb = "erezagent" }

        $rotateOk = $true
        $previousPreference = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            $dbRunning = (docker compose ps -q db 2>$null)
            $dbExists = (docker compose ps -aq db 2>$null)
            if ($dbRunning) {
                docker compose exec -T db psql -U $pgUser -d $pgDb -c "ALTER USER `"$pgUser`" WITH PASSWORD '$newPgPass';" 2>$null | Out-Null
                if ($LASTEXITCODE -ne 0) { $rotateOk = $false }
            }
        } finally {
            $ErrorActionPreference = $previousPreference
        }
        if (-not $dbRunning -and $dbExists) {
            # Stopped, not absent -- a live password is already baked in
            # somewhere we can't safely reach right now. Refuse rather than
            # silently desync .env from it.
            $rotateOk = $false
        }
        if ($rotateOk) {
            Set-EnvValue -Path $Path -Key "POSTGRES_PASSWORD" -Value "$newPgPass"
            Set-EnvValue -Path $Path -Key "DATABASE_URL" -Value "postgresql+asyncpg://${pgUser}:${newPgPass}@db:5432/${pgDb}"
            Protect-EnvFile -Path $Path
            if (Get-Command Write-Ok -ErrorAction SilentlyContinue) {
                Write-Ok "Postgres password rotated."
            }
        } elseif (Get-Command Write-Fail -ErrorAction SilentlyContinue) {
            Write-Fail "Could not rotate the live Postgres password automatically -- POSTGRES_PASSWORD left unchanged. The API will refuse to start until this is fixed: connect to the db container and run ALTER USER, then update POSTGRES_PASSWORD/DATABASE_URL in .env to match."
        }
    }

    $envLines = Get-Content $Path
    $redisPassLine = $envLines | Where-Object { $_ -match "^REDIS_PASSWORD=" }
    $redisPass = if ($redisPassLine) { (($redisPassLine -split "=", 2)[1]).Trim().Trim('"').Trim("'") } else { "" }
    if ($redisPass -eq "changeme_redis_password") {
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Detected default REDIS_PASSWORD -- rotating to a real generated value..."
        }
        $newRedisPass = New-EnvSecret 48
        $rotateOk = $true
        $previousPreference = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            $redisContainer = (docker compose ps -q redis 2>$null)
            if ($redisContainer) {
                docker compose exec -T redis redis-cli -a $redisPass CONFIG SET requirepass $newRedisPass 2>$null | Out-Null
                if ($LASTEXITCODE -ne 0) { $rotateOk = $false }
            }
        } finally {
            $ErrorActionPreference = $previousPreference
        }
        if ($rotateOk) {
            Set-EnvValue -Path $Path -Key "REDIS_PASSWORD" -Value "$newRedisPass"
            Set-EnvValue -Path $Path -Key "REDIS_URL" -Value "redis://:$newRedisPass@redis:6379/0"
            Protect-EnvFile -Path $Path
            if (Get-Command Write-Ok -ErrorAction SilentlyContinue) {
                Write-Ok "Redis password rotated."
            }
        } elseif (Get-Command Write-Fail -ErrorAction SilentlyContinue) {
            Write-Fail "Could not rotate the live Redis password automatically -- REDIS_PASSWORD left unchanged. The API will refuse to start until this is fixed: connect to the redis container and run CONFIG SET requirepass, then update REDIS_PASSWORD/REDIS_URL in .env to match."
        }
    }

    $envLines = Get-Content $Path
    $grafanaPassLine = $envLines | Where-Object { $_ -match "^GRAFANA_ADMIN_PASSWORD=" }
    $grafanaPass = if ($grafanaPassLine) { (($grafanaPassLine -split "=", 2)[1]).Trim().Trim('"').Trim("'") } else { "" }
    if ($grafanaPass -eq "admin" -or $grafanaPass -eq "change_me_in_production") {
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Detected default GRAFANA_ADMIN_PASSWORD -- rotating to a real generated value..."
        }
        $newGrafanaPass = New-EnvSecret 48
        $rotateOk = $true
        $previousPreference = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            $grafanaRunning = (docker compose ps -q grafana 2>$null)
            $grafanaExists = (docker compose ps -aq grafana 2>$null)
            if ($grafanaRunning) {
                docker compose exec -T grafana grafana-cli admin reset-admin-password $newGrafanaPass 2>$null | Out-Null
                if ($LASTEXITCODE -ne 0) { $rotateOk = $false }
            }
        } finally {
            $ErrorActionPreference = $previousPreference
        }
        if (-not $grafanaRunning -and $grafanaExists) {
            # Stopped, not absent -- see the Postgres block above for why
            # this must refuse rather than silently desync .env.
            $rotateOk = $false
        }
        if ($rotateOk) {
            Set-EnvValue -Path $Path -Key "GRAFANA_ADMIN_PASSWORD" -Value "$newGrafanaPass"
            Protect-EnvFile -Path $Path
            if (Get-Command Write-Ok -ErrorAction SilentlyContinue) {
                Write-Ok "Grafana admin password rotated."
            }
        } elseif (Get-Command Write-Fail -ErrorAction SilentlyContinue) {
            Write-Fail "Could not rotate the live Grafana password automatically -- GRAFANA_ADMIN_PASSWORD left unchanged. Grafana will keep using its current password; the API's startup guard will keep refusing to start until this is fixed: connect to the grafana container and run grafana-cli admin reset-admin-password, then update GRAFANA_ADMIN_PASSWORD in .env to match."
        }
    }
}

# Set-EnvValue -- set KEY in an .env file: every existing KEY= line is rewritten, and when the key
# is absent it is appended (a -replace alone changes nothing for a missing key). The file's own
# line ending, a byte-order mark and every other byte are kept (read and written byte for byte). Used for EREZAGENT_VERSION: an
# .env without that line makes docker compose fall back to the "latest" tag, so an upgrade pulled
# the new images but kept starting the old ones.
function Set-EnvValue {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Key,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$Value
    )

    if (-not (Test-Path $Path)) { return }
    $read = Read-EnvBytesText -Path $Path
    $text = $read.Text
    $pattern = "(?m)^$([regex]::Escape($Key))=.*?(?=\r?$)"
    if ([regex]::IsMatch($text, $pattern)) {
        $replacement = ConvertTo-EnvByteText "$Key=$Value"
        $evaluator = [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $replacement }.GetNewClosure()
        $text = [regex]::Replace($text, $pattern, $evaluator)
    } else {
        $eol = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
        $lead = if ($text -and -not $text.EndsWith("`n")) { $eol } else { "" }
        $text = $text + $lead + (ConvertTo-EnvByteText "$Key=$Value") + $eol
    }
    Write-EnvBytesText -Path $Path -Text $text -Bom $read.Bom
}

# ConvertTo-ActivationCode -- a one-time activation code from the customer portal as it is written to the .env:
# spaces removed, upper case. Returns "" when the text cannot be a code. The same rule as install.sh
# (activation_code_normalise) and the web installer (activationCodeValue in envAnswers.ts); the application reads it
# as LICENSE_ACTIVATION_CODE, uses it once and ignores it afterwards.
function ConvertTo-ActivationCode {
    param([string]$Text)
    $code = ([string]$Text -replace '[\s]', '').ToUpperInvariant()
    if ($code -cmatch '^[0-9A-Z][0-9A-Z-]{3,62}[0-9A-Z]$') { return $code }
    return ""
}

# Set-EnvActivationCode -- writes LICENSE_ACTIVATION_CODE (already converted). The code itself is never printed.
function Set-EnvActivationCode {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Code
    )
    Set-EnvValue -Path $Path -Key "LICENSE_ACTIVATION_CODE" -Value $Code
    if (Get-Command Protect-EnvFile -ErrorAction SilentlyContinue) { Protect-EnvFile -Path $Path }
}

# Get-ActivationCodeState -- one word from the running application about the LICENSE_ACTIVATION_CODE it was started
# with: none (nothing is set), waiting (set, not used yet), used (it can be removed), or unknown when the application
# did not answer. The code itself is never printed. The twin of activation_code_state in ensure-env-keys.sh.
function Get-ActivationCodeState {
    $word = ""
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $lines = @(docker compose exec -T api python -m scripts.activation_code_state 2>$null)
        if ($LASTEXITCODE -eq 0 -and $lines.Count -gt 0) { $word = ([string]$lines[-1]).Trim() }
    } catch {
        $word = ""
    } finally {
        $ErrorActionPreference = $previous
    }
    if ($word -ceq "none" -or $word -ceq "waiting" -or $word -ceq "used") { return $word }
    return "unknown"
}

# Test-ActivationCodeHeld -- true when the file carries a value for LICENSE_ACTIVATION_CODE.
function Test-ActivationCodeHeld {
    param([string]$Path = ".env")
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    $read = Read-EnvBytesText -Path $Path
    return [regex]::IsMatch([string]$read.Text, '(?m)^LICENSE_ACTIVATION_CODE=\S')
}

# Clear-UsedActivationCode -- removes a used activation code from the .env. The application reads the code from its
# environment and cannot write the .env, so the scripts do it: once the application says the code was used, the value
# is blanked in the .env and in every .env.backup-* copy beside it that carries the same code. Returns $true when no
# code is left in the file, $false when the code is still waiting to be used (or the application did not answer)
# after -Tries questions. Nothing about the code is printed. The twin of clear_used_activation_code.
function Clear-UsedActivationCode {
    param(
        [string]$Path = ".env",
        [int]$Tries = 1,
        [int]$PauseSeconds = 0
    )
    if (-not (Test-ActivationCodeHeld -Path $Path)) { return $true }
    for ($asked = 1; $asked -le $Tries; $asked++) {
        if ((Get-ActivationCodeState) -ceq "used") {
            $read = Read-EnvBytesText -Path $Path
            $line = [regex]::Match([string]$read.Text, '(?m)^LICENSE_ACTIVATION_CODE=\S+').Value
            $folder = Split-Path -Parent ([System.IO.Path]::GetFullPath($Path))
            foreach ($copy in @(Get-ChildItem -LiteralPath $folder -Filter ".env.backup-*" -File -Force -ErrorAction SilentlyContinue)) {
                $copyText = [string](Read-EnvBytesText -Path $copy.FullName).Text
                if ($line -and [regex]::IsMatch($copyText, "(?m)^$([regex]::Escape($line))\r?$")) {
                    Set-EnvValue -Path $copy.FullName -Key "LICENSE_ACTIVATION_CODE" -Value ""
                }
            }
            Set-EnvValue -Path $Path -Key "LICENSE_ACTIVATION_CODE" -Value ""
            if (Get-Command Protect-EnvFile -ErrorAction SilentlyContinue) { Protect-EnvFile -Path $Path }
            return $true
        }
        if (-not (Test-ActivationCodeHeld -Path $Path)) { return $true }
        if ($asked -lt $Tries -and $PauseSeconds -gt 0) { Start-Sleep -Seconds $PauseSeconds }
    }
    return $false
}

# Test-ComposeResolvesVersion -- true when docker compose, with the .env as it is now, resolves
# the api image to the given version. Catches an .env without EREZAGENT_VERSION, an environment
# variable of that name, and a tag pinned in docker-compose.yml or an override file.
function Test-ComposeResolvesVersion {
    param([Parameter(Mandatory = $true)][string]$Version)

    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $lines = @(docker compose config 2>$null)
    } finally {
        $ErrorActionPreference = $previous
    }
    return [bool]($lines | Select-String -Pattern ("erezagent-api:" + [regex]::Escape($Version) + "\s*$"))
}

# Add-EnvVersionIfMissing -- a kept .env that has no EREZAGENT_VERSION line gets one, set to the
# version of the installer that is running. Without it docker compose uses the "latest" tag, which
# is whatever image the machine pulled last, not the version the installer is installing.
function Add-EnvVersionIfMissing {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Version
    )

    if (-not (Test-Path $Path) -or $Version -eq "latest") { return }
    $text = (Read-EnvBytesText -Path $Path).Text
    if ($text -notmatch "(?m)^EREZAGENT_VERSION=") {
        Set-EnvValue -Path $Path -Key "EREZAGENT_VERSION" -Value $Version
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Added EREZAGENT_VERSION=$Version to $Path (it had no version line)."
        }
    }
}
