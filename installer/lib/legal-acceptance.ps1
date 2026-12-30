# legal-acceptance.ps1 -- the License Agreement is accepted before an installation or a recovery changes anything.
#
# PowerShell counterpart to legal-acceptance.sh; the two behave the same. The acceptance is recorded in .env:
#   EREZAGENT_EULA_ACCEPTED_VERSION   the agreement version (legal-versions.json, "eula")
#   EREZAGENT_EULA_ACCEPTED_SHA256    the fingerprint of that version's text (legal-versions.json, "sha256"."eula")
#   EREZAGENT_EULA_ACCEPTED_AT        UTC, 2026-12-27T10:00:00Z
#   EREZAGENT_EULA_ACCEPTED_BY        the name as typed, written as a .env value (ConvertTo-LegalEnvValue)
#   EREZAGENT_EULA_ACCEPTED_CHANNEL   installer | recover | unattended_provider
#
# Get-LegalEulaVersion -ScriptDir <folder>   the current version: legal-versions.json beside the installer or in its
#                                            installer\ folder; "" when the file is missing or unreadable
# Get-LegalEulaSha256 -ScriptDir <folder>    the fingerprint of the current version's text; "" when it is not known
# Get-LegalEulaUrl -Version <version>        the address of the published agreement of that version
# ConvertTo-LegalAcceptedName -Text <text>   the name as it is written to .env: control, format, private-use, surrogate,
#                                            line and paragraph separator characters left out (Unicode categories Cc,
#                                            Cf, Cs, Co, Zl, Zp), every run of spaces made one space, trimmed, at most
#                                            120 characters (counted as characters, never cutting one in half). Every
#                                            other character is kept, quotes and $ among them.
# ConvertTo-LegalEnvValue -Value <text>      the value as docker compose, bash and python-dotenv read it back: letters,
#                                            digits and _ . : @ + / , - only as it is; with a ` and no ' in single
#                                            quotes as it is; with a ` and a ' each ` becomes ' first; otherwise in
#                                            double quotes with \ " $ written as \\ \" \$ (legal_env_quote)
# ConvertFrom-LegalEnvValue -Value <text>    the reverse: bare as it is, single-quoted literally, double-quoted with
#                                            \\ \" \$ (and \` of an earlier file) undone
# Get-LegalAcceptance -ScriptDir <folder> -Kind install|recover -AcceptEula <bool> -AcceptedBy <name>
#                     -Interactive <bool> [-Continued <bool>] [-Saved <hashtable>] [-AcceptedChannel <channel>
#                     -AcceptedAt <time>]
#     a hashtable Version, Sha256, At, By, Channel:
#       -Saved (the acceptance kept in the setup state of an installation that continues after a restart of Windows,
#        read from the locked %ProgramData% folder): used as it is when it holds the current version;
#       -AcceptedChannel/-AcceptedAt (set by this installer when it opens an administrator window, together with
#        -InNewWindow): kept as given; refused without -Continued, and refused when the time is in the future (more
#        than five minutes) or older than one day;
#       -AcceptEula with -AcceptedBy: channel unattended_provider;
#       otherwise the person types yes: channel installer (or recover).
#     With none of these and no one to ask: [FAIL] and exit 2, nothing changed.
# Set-LegalAcceptanceEnv -Path <.env> -Acceptance <hashtable>   writes the five keys (needs Set-EnvValue)
# Get-LegalHandoverVariables -Acceptance <hashtable>            EREZAGENT_EULA_HANDOVER_* for install.sh in WSL
# ConvertTo-LegalStateRecord / ConvertFrom-LegalStateRecord     the acceptance as kept in the setup state file

$script:LegalEulaBaseUrl = "https://erezagent.com/docs/eula/"

# Characters left out of a name (Cc, Cf, Cs, Co, Zl, Zp), as inclusive code point ranges: the same table as
# legal-acceptance.sh. Spaces (Zs): a run of them becomes one space.
$script:LegalNameDropped = [int[]]@(0, 31, 127, 159, 173, 173, 1536, 1541, 1564, 1564, 1757, 1757, 1807, 1807, 2192, 2193, 2274, 2274, 6158, 6158, 8203, 8207, 8232, 8238, 8288, 8292, 8294, 8303, 55296, 63743, 65279, 65279, 65529, 65531, 69821, 69821, 69837, 69837, 78896, 78911, 113824, 113827, 119155, 119162, 917505, 917505, 917536, 917631, 983040, 1048573, 1048576, 1114109)
$script:LegalNameSpaces = [int[]]@(32, 32, 160, 160, 5760, 5760, 8192, 8202, 8239, 8239, 8287, 8287, 12288, 12288)

function Get-LegalVersionsText {
    param([string]$ScriptDir)
    foreach ($candidate in @((Join-Path $ScriptDir "legal-versions.json"), (Join-Path (Join-Path $ScriptDir "installer") "legal-versions.json"))) {
        if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) { continue }
        try { return [System.IO.File]::ReadAllText($candidate) } catch { return "" }
    }
    return ""
}

function Get-LegalEulaVersion {
    param([string]$ScriptDir)
    $match = [regex]::Match((Get-LegalVersionsText -ScriptDir $ScriptDir), '"eula"\s*:\s*"(\d{4}-\d{2}-\d{2})"')
    if ($match.Success) { return $match.Groups[1].Value }
    return ""
}

function Get-LegalEulaSha256 {
    param([string]$ScriptDir)
    $match = [regex]::Match((Get-LegalVersionsText -ScriptDir $ScriptDir), '"eula"\s*:\s*"([0-9a-f]{64})"')
    if ($match.Success) { return $match.Groups[1].Value }
    return ""
}

function Get-LegalEulaUrl {
    param([string]$Version)
    if ($Version) { return "$($script:LegalEulaBaseUrl)$Version/" }
    return $script:LegalEulaBaseUrl
}

function Test-LegalCodePointIn {
    param([int]$CodePoint, [int[]]$Ranges)
    for ($i = 0; $i -lt $Ranges.Length; $i += 2) {
        if ($CodePoint -lt $Ranges[$i]) { return $false }
        if ($CodePoint -le $Ranges[$i + 1]) { return $true }
    }
    return $false
}

function ConvertTo-LegalAcceptedName {
    param([string]$Text)
    $source = [string]$Text
    $kept = New-Object System.Text.StringBuilder
    $count = 0
    $pending = $false
    $i = 0
    while ($i -lt $source.Length -and $count -lt 120) {
        $unit = $source[$i]
        if ([char]::IsHighSurrogate($unit) -and ($i + 1) -lt $source.Length -and [char]::IsLowSurrogate($source[$i + 1])) {
            $codePoint = [char]::ConvertToUtf32($unit, $source[$i + 1])
            $piece = $source.Substring($i, 2)
            $i += 2
        } else {
            $codePoint = [int]$unit
            $piece = [string]$unit
            $i += 1
        }
        if (Test-LegalCodePointIn -CodePoint $codePoint -Ranges $script:LegalNameDropped) { continue }
        if (Test-LegalCodePointIn -CodePoint $codePoint -Ranges $script:LegalNameSpaces) {
            if ($kept.Length -gt 0) { $pending = $true }
            continue
        }
        if ($pending) {
            $null = $kept.Append(' ')
            $count++
            $pending = $false
            if ($count -ge 120) { break }
        }
        $null = $kept.Append($piece)
        $count++
    }
    return $kept.ToString().TrimEnd([char]' ')
}

function ConvertTo-LegalEnvValue {
    param([AllowEmptyString()][string]$Value)
    $text = [string]$Value
    if ($text -cmatch '^[A-Za-z0-9_.:@+/,-]+$') { return $text }
    if ($text.Contains('`')) {
        if (-not $text.Contains("'")) { return "'" + $text + "'" }
        $text = $text.Replace('`', "'")
    }
    $evaluator = [System.Text.RegularExpressions.MatchEvaluator]{ param($m) '\' + $m.Value }
    return '"' + [regex]::Replace($text, '[\\"$]', $evaluator) + '"'
}

function ConvertFrom-LegalEnvValue {
    param([AllowEmptyString()][string]$Value)
    $text = [string]$Value
    if ($text.Length -ge 2 -and $text.StartsWith("'") -and $text.EndsWith("'")) {
        return $text.Substring(1, $text.Length - 2)
    }
    if ($text.Length -ge 2 -and $text.StartsWith('"') -and $text.EndsWith('"')) {
        return [regex]::Replace($text.Substring(1, $text.Length - 2), '\\([\\"$`])', '$1')
    }
    return $text
}

function Stop-LegalAcceptance {
    param([string]$Message)
    Write-Host ""
    Write-Host "  [FAIL] $Message" -ForegroundColor Red
    exit 2
}

function Get-LegalUtcNow {
    return [DateTime]::UtcNow.ToString("yyyy-MM-ddTHH:mm:ssZ", [System.Globalization.CultureInfo]::InvariantCulture)
}

# The acceptance as kept in the setup state (setup-state.json) of an installation that continues after a restart.
function ConvertTo-LegalStateRecord {
    param($Acceptance)
    if ($null -eq $Acceptance -or -not $Acceptance.Version) { return $null }
    return [ordered]@{
        version = [string]$Acceptance.Version
        sha256 = [string]$Acceptance.Sha256
        at = [string]$Acceptance.At
        by = [string]$Acceptance.By
        channel = [string]$Acceptance.Channel
    }
}

function ConvertFrom-LegalStateRecord {
    param($Record)
    if ($null -eq $Record) { return $null }
    # PowerShell 7 reads a date in JSON as a DateTime; it is written back in the form it was saved in.
    $invariant = [System.Globalization.CultureInfo]::InvariantCulture
    $version = if ($Record.version -is [DateTime]) { $Record.version.ToString("yyyy-MM-dd", $invariant) } else { [string]$Record.version }
    $sha = [string]$Record.sha256
    $at = if ($Record.at -is [DateTime]) { $Record.at.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ", $invariant) } else { [string]$Record.at }
    $by = ConvertTo-LegalAcceptedName -Text ([string]$Record.by)
    $channel = [string]$Record.channel
    if ($version -notmatch '^\d{4}-\d{2}-\d{2}$' -or $sha -notmatch '^[0-9a-f]{64}$' -or $at -notmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$' -or -not $by -or $channel -notin @("installer", "recover", "unattended_provider")) {
        return $null
    }
    return @{ Version = $version; Sha256 = $sha; At = $at; By = $by; Channel = $channel }
}

function Get-LegalAcceptance {
    param(
        [string]$ScriptDir,
        [string]$Kind = "install",
        [bool]$AcceptEula = $false,
        [string]$AcceptedBy = "",
        [bool]$Interactive = $false,
        [bool]$Continued = $false,
        [hashtable]$Saved = $null,
        [string]$AcceptedChannel = "",
        [string]$AcceptedAt = ""
    )
    $current = Get-LegalEulaVersion -ScriptDir $ScriptDir
    $sha = Get-LegalEulaSha256 -ScriptDir $ScriptDir
    if (-not $current -or -not $sha) {
        Stop-LegalAcceptance "This release folder is missing legal-versions.json, so the License Agreement version is not known. Download the release again. Nothing was changed."
    }
    if (($AcceptedChannel -or $AcceptedAt) -and -not $Continued) {
        Stop-LegalAcceptance "-AcceptedChannel and -AcceptedAt are set by the installer itself. To accept the License Agreement for an unattended installation, use -AcceptEula -AcceptedBy `"<name>`". Nothing was changed."
    }
    $name = ConvertTo-LegalAcceptedName -Text $AcceptedBy

    # Accepted before the restart of Windows this installation continues after (kept in its setup state).
    if ($null -ne $Saved -and [string]$Saved.Version -eq $current -and [string]$Saved.Sha256 -eq $sha -and $Saved.By -and $Saved.At -and $Saved.Channel) {
        return @{ Version = $current; Sha256 = $sha; At = [string]$Saved.At; By = [string]$Saved.By; Channel = [string]$Saved.Channel }
    }

    # Accepted in the window that opened this administrator window a moment ago.
    if ($AcceptEula -and $name -and ($AcceptedChannel -in @("installer", "recover", "unattended_provider")) -and ($AcceptedAt -match '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$')) {
        $when = [DateTime]::MinValue
        $parsed = [DateTime]::TryParseExact($AcceptedAt, "yyyy-MM-ddTHH:mm:ssZ", [System.Globalization.CultureInfo]::InvariantCulture, ([System.Globalization.DateTimeStyles]::AdjustToUniversal -bor [System.Globalization.DateTimeStyles]::AssumeUniversal), [ref]$when)
        $now = [DateTime]::UtcNow
        if (-not $parsed -or $when -gt $now.AddMinutes(5) -or $when -lt $now.AddDays(-1)) {
            Stop-LegalAcceptance "The time of the License Agreement acceptance ($AcceptedAt) is not within the last day. Run the installer again to accept it. Nothing was changed."
        }
        return @{ Version = $current; Sha256 = $sha; At = $AcceptedAt; By = $name; Channel = $AcceptedChannel }
    }

    # Unattended: -AcceptEula -AcceptedBy "<name>".
    if ($AcceptEula) {
        if (-not $name) {
            Stop-LegalAcceptance "-AcceptEula needs -AcceptedBy `"<name>`": the name of the person or company that accepts the License Agreement. Nothing was changed."
        }
        Write-Host "  [->]  License Agreement version $current accepted by $name (-AcceptEula)." -ForegroundColor Cyan
        return @{ Version = $current; Sha256 = $sha; At = (Get-LegalUtcNow); By = $name; Channel = "unattended_provider" }
    }

    $url = Get-LegalEulaUrl -Version $current
    if (-not $Interactive) {
        Stop-LegalAcceptance "The License Agreement must be accepted before $($script:BrandName) is installed. Read it at $url and run the installer again in a PowerShell window to accept it, or add -AcceptEula -AcceptedBy `"<name>`" to accept it for an unattended installation. Nothing was changed."
    }
    Write-Host ""
    Write-Host "  Before $($script:BrandName) is installed, please read the License Agreement (version $current):" -ForegroundColor White
    Write-Host "  $url" -ForegroundColor Cyan
    Write-Host "  By typing yes you accept it for yourself, or for the organization you install $($script:BrandName) for and" -ForegroundColor White
    Write-Host "  on whose behalf you may accept it. Nothing has been changed on this computer yet." -ForegroundColor White
    Write-Host ""
    $name = ""
    $tries = 0
    while (-not $name) {
        if ($tries -ge 3) { Stop-LegalAcceptance "No name was given. Nothing was changed." }
        $tries++
        $typed = Read-Host "  Your name (or your organization's name)"
        if ($null -eq $typed) { Stop-LegalAcceptance "No answer was given. Nothing was changed." }
        $name = ConvertTo-LegalAcceptedName -Text $typed
    }
    $answer = [string](Read-Host "  Type yes to accept the License Agreement")
    if ($answer.Trim() -notin @("yes", "YES", "Yes")) {
        Stop-LegalAcceptance "The License Agreement was not accepted, so $($script:BrandName) was not installed. Nothing was changed."
    }
    $channel = if ($Kind -eq "recover") { "recover" } else { "installer" }
    return @{ Version = $current; Sha256 = $sha; At = (Get-LegalUtcNow); By = $name; Channel = $channel }
}

function Set-LegalAcceptanceEnv {
    param([string]$Path, [hashtable]$Acceptance)
    if ($null -eq $Acceptance -or -not $Acceptance.Version) { return }
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return }
    Set-EnvValue -Path $Path -Key "EREZAGENT_EULA_ACCEPTED_VERSION" -Value $Acceptance.Version
    Set-EnvValue -Path $Path -Key "EREZAGENT_EULA_ACCEPTED_SHA256" -Value ([string]$Acceptance.Sha256)
    Set-EnvValue -Path $Path -Key "EREZAGENT_EULA_ACCEPTED_AT" -Value $Acceptance.At
    Set-EnvValue -Path $Path -Key "EREZAGENT_EULA_ACCEPTED_BY" -Value (ConvertTo-LegalEnvValue -Value ([string]$Acceptance.By))
    Set-EnvValue -Path $Path -Key "EREZAGENT_EULA_ACCEPTED_CHANNEL" -Value $Acceptance.Channel
}

function Get-LegalHandoverVariables {
    param([hashtable]$Acceptance)
    $variables = @{}
    if ($null -eq $Acceptance -or -not $Acceptance.Version) { return $variables }
    $variables["EREZAGENT_EULA_HANDOVER_VERSION"] = [string]$Acceptance.Version
    $variables["EREZAGENT_EULA_HANDOVER_AT"] = [string]$Acceptance.At
    $variables["EREZAGENT_EULA_HANDOVER_BY"] = [string]$Acceptance.By
    $variables["EREZAGENT_EULA_HANDOVER_CHANNEL"] = [string]$Acceptance.Channel
    return $variables
}
