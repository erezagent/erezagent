# harden-env.ps1 -- restrict .env file permissions to the current user,
# Administrators, and SYSTEM only.
#
# .env holds 30+ plaintext secrets (DB/Redis passwords, JWT signing key,
# CREDENTIAL_ENCRYPTION_KEY -- which is also what encrypts connector
# credentials and mfa_secret at rest -- LLM provider keys, connector OAuth
# secrets). By default it inherits whatever permissions its parent directory
# has, which on a shared or internet-facing box is a real exposure. This
# breaks inheritance and grants Full Control to exactly three principals:
# the current user, BUILTIN\Administrators, and NT AUTHORITY\SYSTEM (SYSTEM
# is included so a future auto-start scheduled task isn't locked out).
#
# Never throws -- a failure here is a warning, not a blocker for install/
# upgrade. Idempotent -- safe to call repeatedly, including standalone
# against an already-deployed .env at any time.
#
# Usage: Protect-EnvFile -Path <path-to-.env>

function Protect-EnvFile {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path $Path)) {
        return
    }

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
        if (Get-Command Write-Ok -ErrorAction SilentlyContinue) {
            Write-Ok "Restricted $Path permissions to the current user, Administrators, and SYSTEM."
        }
    } catch {
        if (Get-Command Write-Warn -ErrorAction SilentlyContinue) {
            Write-Warn "Could not fully harden permissions on $Path -- $($_.Exception.Message)"
        }
    }
}
