# brand.ps1 -- the product name the installer shows, read from an optional brand.env.
#
# A partner package can place a file named brand.env in the release folder (beside install.sh, install.ps1 and
# docker-compose.yml) or in its installer folder to show its own product name in the installer's messages:
#
#   BRAND_NAME=Acme Operations
#   BRAND_SHORT_NAME=Acme
#
# Only the text people read changes. Technical names stay as they are: the WSL distribution, /opt/erezagent,
# %LOCALAPPDATA%\ErezAgent and %ProgramData%\ErezAgent, the scheduled task and firewall rule names, the Docker project
# and volume names, the .env keys, the service and file names, the download address and the signing names.
#
# The file is read as plain text, line by line, and is never dot-sourced or evaluated: a line is KEY=value, '#' starts
# a comment line, surrounding quotes are removed. A value is at most 40 characters of letters, digits, spaces and
# . _ + & - (starting with a letter or digit); any other value is ignored with one warning and the default is kept.
# Unknown keys are ignored. A file larger than 4 KB is ignored. The bash twin is brand.sh and the web installer's is
# web_installer/backend/brand.py; the three accept exactly the same files (a test keeps them equal).
#
# Dot-sourcing this file sets $script:BrandName and $script:BrandShortName once (default ErezAgent); a caller that
# already loaded the brand keeps it.

$script:BrandDefaultName = "ErezAgent"
$script:BrandFileMaxBytes = 4096
$script:BrandValueMaxChars = 40
# The whitespace the bash and Python twins trim (ASCII only, so the three agree).
$script:BrandSpace = [char[]]@(32, 9, 11, 12, 13)

# True for a value the installer may show.
function Test-BrandValue {
    param([string]$Value)
    if ($null -eq $Value -or $Value.Length -lt 1 -or $Value.Length -gt $script:BrandValueMaxChars) { return $false }
    return ($Value -cmatch '^[A-Za-z0-9][A-Za-z0-9 ._+&-]*\z')
}

# Reads one brand.env. Returns @{ Name; ShortName; Warnings } (Name/ShortName empty when not set or not usable).
function Read-BrandFile {
    param([string]$Path)
    $result = @{ Name = ""; ShortName = ""; Warnings = @() }
    try {
        $info = Get-Item -LiteralPath $Path -Force -ErrorAction Stop
        if ($info.Length -gt $script:BrandFileMaxBytes) { throw "too large" }
        $text = [System.Text.Encoding]::UTF8.GetString([System.IO.File]::ReadAllBytes($info.FullName))
    } catch {
        $result.Warnings += "$Path is larger than 4 KB or cannot be read, so the installer keeps its own product name."
        return $result
    }
    if ($text.Length -gt 0 -and $text[0] -eq [char]0xFEFF) { $text = $text.Substring(1) }
    foreach ($raw in ($text -split "`n")) {
        $line = $raw.TrimEnd("`r").Trim($script:BrandSpace)
        if ($line.Length -eq 0 -or $line.StartsWith("#")) { continue }
        $eq = $line.IndexOf("=")
        if ($eq -lt 0) { continue }
        $key = $line.Substring(0, $eq).Trim($script:BrandSpace)
        $value = $line.Substring($eq + 1).Trim($script:BrandSpace)
        if ($value.Length -ge 2 -and (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'")))) {
            $value = $value.Substring(1, $value.Length - 2)
        }
        if ($key -cne "BRAND_NAME" -and $key -cne "BRAND_SHORT_NAME") { continue }
        if (-not (Test-BrandValue -Value $value)) {
            $result.Warnings += "$key in $Path is not used: use at most $($script:BrandValueMaxChars) letters, digits, spaces and . _ + & - characters."
            continue
        }
        if ($key -ceq "BRAND_NAME") { $result.Name = $value } else { $result.ShortName = $value }
    }
    return $result
}

# The folders searched for brand.env, never above the release folder. From <release>\lib (beside the release's
# install.ps1): the release folder. From <release>\installer\lib: installer\, then the release folder. From
# %ProgramData%\ErezAgent\bin (the start-up task's copy): bin\ itself.
function Get-BrandFolders {
    param([string]$Here)
    if (-not $Here) { return @() }
    if ((Split-Path -Path $Here -Leaf) -ine "lib") { return @($Here) }
    $parent = Split-Path -Path $Here -Parent
    if (-not $parent) { return @() }
    if ((Split-Path -Path $parent -Leaf) -ieq "installer") {
        return @($parent, (Split-Path -Path $parent -Parent)) | Where-Object { $_ }
    }
    return @($parent)
}

# Sets $script:BrandName / $script:BrandShortName from the first brand.env in the folders given.
function Import-Brand {
    param([string[]]$Folders)
    $script:BrandName = $script:BrandDefaultName
    $script:BrandShortName = $script:BrandDefaultName
    $script:BrandFile = ""
    foreach ($folder in @($Folders)) {
        if (-not $folder) { continue }
        $candidate = Join-Path $folder "brand.env"
        $item = Get-Item -LiteralPath $candidate -Force -ErrorAction SilentlyContinue
        if ($null -eq $item -or $item.PSIsContainer) { continue }
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { continue }
        $script:BrandFile = $candidate
        $read = Read-BrandFile -Path $candidate
        # On the error stream, like brand.sh: a caller that reads this script's output (the web installer) sees no extra line.
        foreach ($warning in $read.Warnings) { [Console]::Error.WriteLine("  [!]   $warning") }
        if ($read.Name) { $script:BrandName = $read.Name }
        if ($read.ShortName) { $script:BrandShortName = $read.ShortName } elseif ($read.Name) { $script:BrandShortName = $read.Name }
        break
    }
    $script:BrandLoaded = $true
}

if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    Import-Brand -Folders (Get-BrandFolders -Here $PSScriptRoot)
}
