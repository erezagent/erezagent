# wsl-run.ps1 -- run wsl.exe and commands inside the ErezAgent distribution, and translate Windows paths for it.
#
# Why a wrapper:
#   - wsl.exe writes its own messages as UTF-16 when the output is captured, while a Linux command writes UTF-8. Read
#     as plain text the first kind arrives with a NUL between the letters ("W S L"). Each stream is read as bytes
#     here and decoded by what it holds (ConvertFrom-WslBytes), so the text is right in either case.
#   - Windows PowerShell 5.1 ends a script that runs under -ErrorAction Stop as soon as a native command with a
#     redirected error stream writes to it, and it loses quotes inside arguments. The process is started directly, so
#     neither happens, and an error is an exit code, never an exception.
#   - wsl.exe can wait for a key or for a service that does not answer: the captured calls get a closed input and can
#     have a time limit.
#
# Invoke-Wsl -Arguments @("--version") [-TimeoutSeconds 20]
#   returns @{ ExitCode; Text; Output; ErrorText; TimedOut }. Text is both streams. ExitCode is 127 when wsl.exe is
#   missing or could not be started and 124 when the time limit ended it.
# Invoke-WslCommand -Distribution ErezAgent -Command @("bash", "-c", "...") [-WorkingDirectory /opt/erezagent]
#   the same for a command inside a distribution, started without a shell: nothing in the arguments is expanded.
# -InputText sends text to the command's standard input (a script for `bash -s`, or a value that must not stand on a
#   command line). -Variables passes environment variables into the distribution through WSLENV, also not on a command
#   line. -Console leaves the command connected to this window (questions, progress); its text is not returned.
#
# ConvertTo-WslPath -Path "D:\My Data"   returns @{ Path = "/mnt/d/My Data"; Reason = "" }, or an empty Path and the
#   reason in one plain sentence.
#
# $script:WslRunner is replaced by tests; $script:WslExePath names another wsl.exe.

$script:WslExePath = ""

# The wsl.exe to run, or "" when this computer has none.
function Get-WslExePath {
    if ($script:WslExePath) { return $script:WslExePath }
    $command = Get-Command "wsl.exe" -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) { return [string]$command.Path }
    $candidates = New-Object System.Collections.Generic.List[string]
    if ($env:ProgramW6432) { $candidates.Add("$($env:ProgramW6432)\WSL\wsl.exe") }
    # A 32-bit PowerShell does not see the 64-bit System32 under its own name.
    if ($env:SystemRoot) { $candidates.Add("$($env:SystemRoot)\Sysnative\wsl.exe") }
    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
    }
    return ""
}

# The bytes of one captured stream as text. UTF-16 (with or without its mark) is recognised by the NUL bytes, which
# UTF-8 text does not have; a message in a script without any ASCII letter still has its spaces and line ends.
function ConvertFrom-WslBytes {
    param([byte[]]$Bytes)

    if ($null -eq $Bytes -or $Bytes.Length -eq 0) { return "" }
    $isUtf16 = ($Bytes.Length -ge 2 -and $Bytes[0] -eq 0xFF -and $Bytes[1] -eq 0xFE) -or ([Array]::IndexOf($Bytes, [byte]0) -ge 0)
    $encoding = if ($isUtf16) { [System.Text.Encoding]::Unicode } else { [System.Text.Encoding]::UTF8 }
    $text = $encoding.GetString($Bytes)
    return $text.Replace([string][char]0xFEFF, "").Replace([string][char]0, "").Replace("`r`n", "`n").TrimEnd("`r", "`n")
}

# One argument as Windows programs read it from a command line (quotes and the backslashes before them escaped).
function ConvertTo-NativeArgument {
    param([string]$Value)

    if ($Value -and $Value -notmatch '[\s"]') { return $Value }
    $escaped = [regex]::Replace($Value, '(\\*)"', '$1$1\"')
    $escaped = [regex]::Replace($escaped, '(\\+)$', '$1$1')
    return '"' + $escaped + '"'
}

$script:WslRunner = {
    param([string[]]$Arguments, $InputText, [int]$TimeoutSeconds, [hashtable]$Variables, [bool]$Console)

    $result = [ordered]@{ ExitCode = 127; Text = ""; Output = ""; ErrorText = ""; TimedOut = $false }
    $process = $null
    $previousEncoding = $null
    $previousOutputEncoding = $null
    try {
        $exe = Get-WslExePath
        if (-not $exe) { throw "The wsl.exe command was not found on this computer." }
        $start = New-Object System.Diagnostics.ProcessStartInfo
        $start.FileName = $exe
        $start.Arguments = (@($Arguments | ForEach-Object { ConvertTo-NativeArgument $_ }) -join " ")
        $start.UseShellExecute = $false
        if ($Variables -and $Variables.Count -gt 0) {
            $names = New-Object System.Collections.Generic.List[string]
            if ($env:WSLENV) { $names.Add($env:WSLENV) }
            foreach ($name in $Variables.Keys) {
                $start.EnvironmentVariables[[string]$name] = [string]$Variables[$name]
                # /u: from Windows into the distribution only.
                $names.Add("$name/u")
            }
            $start.EnvironmentVariables["WSLENV"] = ($names -join ":")
        }
        $sendInput = ($null -ne $InputText)
        $start.RedirectStandardInput = ($sendInput -or -not $Console)
        $start.RedirectStandardOutput = (-not $Console)
        $start.RedirectStandardError = (-not $Console)
        if ($start.RedirectStandardInput) {
            # Windows PowerShell 5.1 starts the input with a byte-order mark when the console is set to UTF-8.
            try {
                if ([Console]::InputEncoding.GetPreamble().Length -gt 0) {
                    $previousEncoding = [Console]::InputEncoding
                    [Console]::InputEncoding = New-Object System.Text.UTF8Encoding($false)
                }
            } catch { $previousEncoding = $null }
        }
        if ($Console) {
            # The scripts in the distribution write UTF-8 straight into this window. A window still on an older code
            # page (437, 850, 862) would show every line, dash or Hebrew letter as two or three wrong characters.
            try {
                if ([Console]::OutputEncoding.CodePage -ne 65001) {
                    $previousOutputEncoding = [Console]::OutputEncoding
                    [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
                }
            } catch { $previousOutputEncoding = $null }
        }
        $process = New-Object System.Diagnostics.Process
        $process.StartInfo = $start
        $null = $process.Start()
        $outBytes = New-Object System.IO.MemoryStream
        $errBytes = New-Object System.IO.MemoryStream
        $readers = @()
        if (-not $Console) {
            $readers = @($process.StandardOutput.BaseStream.CopyToAsync($outBytes), $process.StandardError.BaseStream.CopyToAsync($errBytes))
        }
        if ($start.RedirectStandardInput) {
            # A command that ends without reading its input closes the pipe; its exit code says what happened.
            try {
                if ($sendInput) {
                    $bytes = (New-Object System.Text.UTF8Encoding($false)).GetBytes(([string]$InputText).Replace("`r`n", "`n"))
                    $process.StandardInput.BaseStream.Write($bytes, 0, $bytes.Length)
                    $process.StandardInput.BaseStream.Flush()
                }
                $process.StandardInput.Close()
            } catch { }
        }
        if ($TimeoutSeconds -gt 0 -and -not $process.WaitForExit($TimeoutSeconds * 1000)) {
            $result.TimedOut = $true
            try { $process.Kill() } catch { }
        }
        $process.WaitForExit()
        # A program left running in the background can hold the streams open: what arrived by then is used.
        foreach ($reader in $readers) { try { $null = $reader.Wait(5000) } catch { } }
        $result.ExitCode = if ($result.TimedOut) { 124 } else { $process.ExitCode }
        $result.Output = ConvertFrom-WslBytes $outBytes.ToArray()
        $result.ErrorText = ConvertFrom-WslBytes $errBytes.ToArray()
    } catch {
        $result.ExitCode = 127
        $result.ErrorText = "$($_.Exception.Message)"
    } finally {
        if ($null -ne $previousEncoding) { try { [Console]::InputEncoding = $previousEncoding } catch { } }
        if ($null -ne $previousOutputEncoding) { try { [Console]::OutputEncoding = $previousOutputEncoding } catch { } }
        if ($null -ne $process) { $process.Dispose() }
    }
    $result.Text = (@($result.Output, $result.ErrorText) | Where-Object { $_ }) -join "`n"
    return [pscustomobject]$result
}

function Invoke-Wsl {
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string[]]$Arguments,
        $InputText = $null,
        [int]$TimeoutSeconds = 0,
        [hashtable]$Variables = @{},
        [switch]$Console
    )
    return (& $script:WslRunner -Arguments $Arguments -InputText $InputText -TimeoutSeconds $TimeoutSeconds -Variables $Variables -Console ([bool]$Console))
}

function Invoke-WslCommand {
    param(
        [Parameter(Mandatory = $true)][string]$Distribution,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string[]]$Command,
        [string]$WorkingDirectory = "",
        [string]$User = "",
        $InputText = $null,
        [int]$TimeoutSeconds = 0,
        [hashtable]$Variables = @{},
        [switch]$Console
    )
    $arguments = @("--distribution", $Distribution)
    if ($User) { $arguments += @("--user", $User) }
    if ($WorkingDirectory) { $arguments += @("--cd", $WorkingDirectory) }
    $arguments += @("--exec") + $Command
    return (Invoke-Wsl -Arguments $arguments -InputText $InputText -TimeoutSeconds $TimeoutSeconds -Variables $Variables -Console:$Console)
}

# -- Paths ---------------------------------------------------------------------

# A full Windows path as the distribution sees it (pure: the folder does not have to exist). DriveType is optional:
# "Network" for a drive letter that stands for a network folder, which the distribution does not have.
function ConvertTo-WslPath {
    param([string]$Path, [string]$DriveType = "")

    $value = "$Path".Trim()
    $reason = ""
    if (-not $value) {
        $reason = "No folder was given. Use a full path with a drive letter, for example D:\ErezAgent."
    } elseif ($value -match '^[\\/]{2}') {
        $reason = "$value is a network path. Use a folder on a drive of this computer, for example D:\ErezAgent."
    } elseif ($value -notmatch '^[A-Za-z]:[\\/]') {
        $reason = "$value is not a full path. Use a full path with a drive letter, for example D:\ErezAgent."
    } elseif ($DriveType -eq "Network") {
        $reason = "$($value.Substring(0, 2).ToUpperInvariant()) is a network drive. Use a folder on a drive of this computer, for example D:\ErezAgent."
    } elseif ($value.Substring(2) -match '[<>:"|?*\x00-\x1f]') {
        $reason = "$value contains a character that Windows does not allow in a folder name."
    }
    if ($reason) { return [pscustomobject]@{ Path = ""; Reason = $reason } }

    $parts = @($value.Substring(3) -split '[\\/]+' | Where-Object { $_ })
    if ($parts -contains "." -or $parts -contains "..") {
        return [pscustomobject]@{ Path = ""; Reason = "$value contains '.' or '..'. Use the full path of the folder, for example D:\ErezAgent." }
    }
    $translated = (@("/mnt/" + $value.Substring(0, 1).ToLowerInvariant()) + $parts) -join "/"
    return [pscustomobject]@{ Path = $translated; Reason = "" }
}
