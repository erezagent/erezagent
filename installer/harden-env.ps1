# harden-env.ps1 -- standalone remediation for an already-deployed .env file.
#
# Restricts .env permissions to the current user, Administrators, and SYSTEM
# only. Safe to run against a live deployment at any time: this is a pure
# filesystem permission change, it never touches file contents, and it does
# not require stopping or restarting any container (Docker Compose's
# `env_file:` mechanism means only the `docker compose` CLI ever reads this
# file from disk -- the running containers never touch it directly).
#
# Usage:
#   .\harden-env.ps1                    # hardens .\.env
#   .\harden-env.ps1 -Path C:\path\.env

param(
    [string]$Path = ".env"
)

$ErrorActionPreference = "Stop"

# An option this script does not know (for example the Linux spelling --force) stops it instead of being ignored.
. "$PSScriptRoot\lib\unknown-arguments.ps1"
Assert-NoUnknownArguments -Arguments $args -Bound $PSBoundParameters -ScriptPath $PSCommandPath

function Write-Ok   { param($m) Write-Host "  [OK]  $m" -ForegroundColor Green }
function Write-Warn { param($m) Write-Host "  [!]   $m" -ForegroundColor Yellow }
function Write-Fail { param($m) Write-Host "  [ERR] $m" -ForegroundColor Red }
function Write-Info { param($m) Write-Host "  [->]  $m" -ForegroundColor Cyan }

. "$PSScriptRoot\lib\harden-env.ps1"

if (-not (Test-Path $Path)) {
    Write-Fail "No file found at $Path. Pass the path to your .env: .\harden-env.ps1 -Path C:\path\.env"
    exit 1
}

Write-Info "Current permissions on ${Path}:"
(Get-Acl $Path).Access | Format-Table IdentityReference, FileSystemRights, IsInherited -AutoSize

Protect-EnvFile -Path $Path

Write-Info "New permissions on ${Path}:"
(Get-Acl $Path).Access | Format-Table IdentityReference, FileSystemRights, IsInherited -AutoSize

Write-Ok "Done. No containers were touched -- this only changed file permissions."
