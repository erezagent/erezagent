# unknown-arguments.ps1 -- refuses an option a Windows script does not know, instead of ignoring it.
#
# The Windows scripts declare their options in a plain param() block. PowerShell then takes a word it does not know as
# the value of the first text option (or puts it in $args), and the script would run as if it had not been typed. The usual case is the Linux spelling (--force,
# --skip-hardware-check): the message then names the Windows option it matches (-Force, -SkipHardwareCheck).
#
# Get-UnknownArgumentMessage -Arguments <$args> -Known <option names>   pure: "" when there is nothing unknown
# Assert-NoUnknownArguments -Arguments $args -Bound $PSBoundParameters -ScriptPath $PSCommandPath
#     prints the message and ends the script (code 2); a text option whose value starts with a dash and a letter counts
#     as a typed option (no value of these scripts starts that way)

function Get-UnknownArgumentMessage {
    param([object[]]$Arguments = @(), [string[]]$Known = @())
    if ($null -eq $Arguments -or $Arguments.Count -eq 0) { return "" }
    $first = [string]$Arguments[0]
    $parts = @(($first.TrimStart('-', '/')) -split '[-_]' | Where-Object { $_ })
    $candidate = ($parts | ForEach-Object { $_.Substring(0, 1).ToUpperInvariant() + $_.Substring(1) }) -join ''
    $match = $null
    if ($candidate) { $match = $Known | Where-Object { $_ -ieq $candidate } | Select-Object -First 1 }
    if ($match) { return "Unknown option '$first'. On Windows it is written -$match (one dash). Nothing was changed." }
    return "Unknown option '$first'. Nothing was changed. The options this script accepts are listed at the top of the script."
}

function Assert-NoUnknownArguments {
    param([object[]]$Arguments = @(), [System.Collections.IDictionary]$Bound = @{}, [string]$ScriptPath = "")
    $words = @(@($Arguments) | Where-Object { $null -ne $_ })
    if ($null -ne $Bound) {
        $words += @($Bound.Values | Where-Object { $_ -is [string] -and $_ -match '^-{1,2}[A-Za-z]' })
    }
    if ($words.Count -eq 0) { return }
    $known = @()
    if ($ScriptPath) {
        try { $known = @((Get-Command -Name $ScriptPath -CommandType ExternalScript -ErrorAction Stop).Parameters.Keys) } catch { $known = @() }
    }
    Write-Host ""
    Write-Host "  [FAIL] $(Get-UnknownArgumentMessage -Arguments $words -Known $known)" -ForegroundColor Red
    exit 2
}
