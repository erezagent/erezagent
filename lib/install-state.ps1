# install-state.ps1 -- the install-state mirror (docs/100 5.2, defect B8). PowerShell counterpart to
# install-state.sh; see that file for the full explanation.
#
#   .\install-state\VERSION, EREZAGENT_VERSION, docker-compose.override.yml (when the host has one),
#   .\install-state\infrastructure\**, images-manifest.json
#
# Never copied: .env or any other file with a secret. A compose override can carry tokens in its `environment:`,
# `labels:`, `args:` (build arguments), `command:`, `entrypoint:` and healthcheck `test:` entries (and in top-level
# `x-` extension blocks), so the mirrored copy keeps the keys and replaces every value with <redacted>, including the
# lines of a multi-line (| or >) value. infrastructure\: a file whose content a release shipped (its sha256 is in
# infrastructure-known-hashes.txt next to this script) is copied as it is; any other file is an operator's own edit
# and is copied with secret-looking values replaced by <redacted>, and infrastructure\REDACTED-FILES.txt names
# those files. The folder is a bind mount, so it is updated in place (never replaced as a whole). Never fatal: a
# failure is a warning.
#
# Requires Write-Info / Write-Warn from the calling script.
# Usage: Write-InstallStateMirror -InstallerDir <dir> -Version <version>

$script:InstallStateHashList = Join-Path $PSScriptRoot "infrastructure-known-hashes.txt"
$script:InstallStateRedacted = '"<redacted>"'

# Returns the file's lines with the value of every secret-bearing compose entry replaced by <redacted>, keeping the
# keys and everything else: environment: / labels: / args: (list form `- KEY=value` and map form `KEY: value`, and a
# multi-line value), command: / entrypoint: / healthcheck test: (the whole value, or every item of a list) and every
# entry of a top-level x-* extension block.
function Get-RedactedComposeEnvironment {
    param([string]$Path)

    $out = New-Object System.Collections.Generic.List[string]
    $mode = ""
    $kind = 0
    $skip = -1
    $hc = -1
    foreach ($line in [System.IO.File]::ReadAllLines((Resolve-Path -LiteralPath $Path).ProviderPath)) {
        $blank = ($line -match '^[ \t\r]*$')
        $indent = $line.Length - $line.TrimStart(" ").Length
        if ($skip -ge 0) {
            if ($blank -or $indent -gt $skip) { continue }
            $skip = -1
        }
        if ($blank) { $out.Add($line); continue }
        $isDash = ($line -match '^[ ]*-([ ]|$)')
        if ($hc -ge 0 -and $indent -le $hc) { $hc = -1 }
        if ($mode -ne "") {
            if ($indent -gt $kind -or ($isDash -and $indent -eq $kind)) {
                if ($mode -eq "env") {
                    if ($line -match '^([ ]*-[ ]+)(["'']?)([A-Za-z_][A-Za-z0-9_./-]*)=') {
                        $line = "$($Matches[1])$($Matches[2])$($Matches[3])=<redacted>$($Matches[2])"
                        $skip = $indent
                    } elseif ($line -match '^([ ]*["'']?[A-Za-z_][A-Za-z0-9_./-]*["'']?:)[ ]*[^ #]') {
                        $line = "$($Matches[1]) $script:InstallStateRedacted"
                        $skip = $indent
                    }
                    $out.Add($line)
                    continue
                }
                if ($isDash) {
                    $line = ($line.Substring(0, $line.IndexOf("-") + 1)) + " $script:InstallStateRedacted"
                    $skip = $indent
                    $out.Add($line)
                }
                continue
            }
            $mode = ""
        }
        if ($indent -eq 0 -and $line -match '^x-[^:]*:') {
            if ($line -match '^x-[^:]*:[ ]*(&[^ ]+[ ]*)?(#.*)?$') {
                $mode = "env"; $kind = 0
            } else {
                $line = $line.Substring(0, $line.IndexOf(":") + 1) + " {}"
            }
        } elseif ($line -match '^[ ]*(environment|labels|args):[ ]*(&[^ ]+[ ]*)?(#.*)?$') {
            $mode = "env"; $kind = $indent
        } elseif ($line -match '^[ ]*(environment|labels|args):[ ]*[^ #]') {
            $line = $line.Substring(0, $line.IndexOf(":") + 1) + " {}"
        } elseif ($line -match '^[ ]*(command|entrypoint):' -or ($hc -ge 0 -and $indent -gt $hc -and $line -match '^[ ]*test:')) {
            $rest = $line.Substring($line.IndexOf(":") + 1)
            if ($rest -match '^[ ]*(#.*)?$') {
                $mode = "seq"; $kind = $indent
            } else {
                $line = $line.Substring(0, $line.IndexOf(":") + 1) + " $script:InstallStateRedacted"
                if ($rest -match '^[ ]*[|>]') { $skip = $indent }
            }
        } elseif ($line -match '^[ ]*healthcheck:') {
            $hc = $indent
        }
        $out.Add($line)
    }
    return $out.ToArray()
}

# Returns the file's lines with every secret-looking value replaced by <redacted>. Used for an infrastructure file
# that is not one a release shipped. A line whose key names a password, token, secret, key, credential,
# authorization or webhook keeps the key and loses the rest; a bcrypt hash and the user:password of a URL are
# replaced wherever they appear.
function Get-RedactedInfrastructureText {
    param([string]$Path)

    $out = New-Object System.Collections.Generic.List[string]
    $keyPattern = '(pass(word|wd|phrase)|secret|token|api[_-]?key|private[_-]?key|credential|authorization|bearer|basic_?auth|webhook|signing[_-]?key|salt)[a-z0-9_.-]*'
    foreach ($line in [System.IO.File]::ReadAllLines((Resolve-Path -LiteralPath $Path).ProviderPath)) {
        $text = [regex]::Replace($line, '\$2[abxy]\$[0-9][0-9]\$[A-Za-z0-9./]+', '<redacted>')
        $text = [regex]::Replace($text, '://[^/@ \t"'']+:[^/@ \t"'']+@', '://<redacted>@')
        $key = [regex]::Match($text, $keyPattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($key.Success) {
            $keyEnd = $key.Index + $key.Length
            $tail = $text.Substring($keyEnd)
            $separator = [regex]::Match($tail, '[:= \t]')
            if ($separator.Success -and $tail.Trim() -ne "") {
                $text = $text.Substring(0, $keyEnd + $separator.Index + 1) + " <redacted>"
            }
        }
        $out.Add($text)
    }
    return $out.ToArray()
}

# The sha256 (lower case hex) of a file with CR characters removed, the form the known-hashes list uses.
function Get-InstallStateFileHash {
    param([string]$Path)

    $bytes = [System.IO.File]::ReadAllBytes($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path))
    $kept = New-Object System.Collections.Generic.List[byte]
    foreach ($b in $bytes) { if ($b -ne 13) { $kept.Add($b) } }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        return ([System.BitConverter]::ToString($sha.ComputeHash($kept.ToArray())) -replace '-', '').ToLowerInvariant()
    } finally {
        $sha.Dispose()
    }
}

# Copies .\infrastructure (regular files only, no links) to $Destination: a file whose content a release shipped is
# copied as it is, any other file is copied with its secret-looking values redacted, and REDACTED-FILES.txt lists
# those files.
function Copy-InstallStateInfrastructure {
    param([string]$Destination)

    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $known = New-Object 'System.Collections.Generic.HashSet[string]'
    if (Test-Path -LiteralPath $script:InstallStateHashList -PathType Leaf) {
        foreach ($entry in [System.IO.File]::ReadAllLines($script:InstallStateHashList)) {
            $text = $entry.Trim()
            if ($text -and -not $text.StartsWith("#")) { [void]$known.Add($text) }
        }
    }
    $root = (Resolve-Path -LiteralPath "infrastructure").ProviderPath.TrimEnd('\', '/')
    New-Item -ItemType Directory -Force -Path $Destination | Out-Null
    $redacted = New-Object System.Collections.Generic.List[string]
    $files = Get-ChildItem -LiteralPath $root -Recurse -File -Force | Where-Object { -not $_.Attributes.HasFlag([System.IO.FileAttributes]::ReparsePoint) } | Sort-Object FullName
    foreach ($file in $files) {
        $relative = ($file.FullName.Substring($root.Length + 1)) -replace '\\', '/'
        $target = Join-Path $Destination ($relative -replace '/', '\')
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
        $hash = Get-InstallStateFileHash -Path $file.FullName
        if ($known.Contains("$hash  $relative")) {
            Copy-Item -LiteralPath $file.FullName -Destination $target -Force
        } else {
            [System.IO.File]::WriteAllText($target, ((Get-RedactedInfrastructureText -Path $file.FullName) -join "`n") + "`n", $utf8)
            $redacted.Add($relative)
        }
    }
    if ($redacted.Count -gt 0) {
        $note = @(
            "These files differ from the content any release shipped (an operator's own edit). They were copied",
            "with secret-looking values replaced by <redacted>; the original files on the host are untouched."
        ) + $redacted.ToArray()
        [System.IO.File]::WriteAllText((Join-Path $Destination "REDACTED-FILES.txt"), ($note -join "`n") + "`n", $utf8)
    }
}

function Write-InstallStateMirror {
    param(
        [string]$InstallerDir = "",
        [string]$Version = ""
    )

    $target = "install-state"
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    try {
        if (-not $Version -and (Test-Path ".env")) {
            $line = Select-String -Path ".env" -Pattern '^EREZAGENT_VERSION=' | Select-Object -Last 1
            if ($line) { $Version = ($line.Line -replace '^EREZAGENT_VERSION=', '').Trim().Trim('"') }
        }
        New-Item -ItemType Directory -Force -Path $target | Out-Null

        $recorded = ""
        if (Test-Path "VERSION") { $recorded = ([System.IO.File]::ReadAllText((Resolve-Path "VERSION").ProviderPath)).Trim() }
        [System.IO.File]::WriteAllText((Join-Path $PWD "$target\VERSION"), $recorded + "`n", $utf8)
        [System.IO.File]::WriteAllText((Join-Path $PWD "$target\EREZAGENT_VERSION"), $Version + "`n", $utf8)

        $override = Join-Path $target "docker-compose.override.yml"
        if (Test-Path "docker-compose.override.yml") {
            [System.IO.File]::WriteAllText((Join-Path $PWD $override), ((Get-RedactedComposeEnvironment -Path "docker-compose.override.yml") -join "`n") + "`n", $utf8)
        } elseif (Test-Path $override) {
            Remove-Item -LiteralPath $override -Force
        }

        if (Test-Path "infrastructure") {
            $infraTarget = Join-Path $target "infrastructure"
            if (Test-Path $infraTarget) { Remove-Item -LiteralPath $infraTarget -Recurse -Force }
            Copy-InstallStateInfrastructure -Destination $infraTarget
        }

        $candidates = @()
        if ($InstallerDir) { $candidates += (Join-Path $InstallerDir "images-manifest.json") }
        $candidates += @("installer\images-manifest.json", "images-manifest.json")
        foreach ($candidate in $candidates) {
            if (Test-Path $candidate) {
                Copy-Item -LiteralPath $candidate -Destination (Join-Path $target "images-manifest.json") -Force
                break
            }
        }
        if (Get-Command Write-Info -ErrorAction SilentlyContinue) {
            Write-Info "Install-state mirror updated in .\$target (read-only copy of the host files recovery points need)."
        }
    } catch {
        if (Get-Command Write-Warn -ErrorAction SilentlyContinue) {
            Write-Warn "The install-state mirror could not be updated (continuing): $($_.Exception.Message)"
        }
    }
}
