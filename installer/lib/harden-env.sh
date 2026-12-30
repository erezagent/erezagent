#!/usr/bin/env bash
##############################################################################
# harden-env.sh -- restrict .env file permissions to the current user,
# Administrators/root, and SYSTEM only.
#
# .env holds 30+ plaintext secrets (DB/Redis passwords, JWT signing key,
# CREDENTIAL_ENCRYPTION_KEY -- which is also what encrypts connector
# credentials and mfa_secret at rest -- LLM provider keys, connector OAuth
# secrets). By default it inherits whatever broad permissions its parent
# directory has, which on a shared or internet-facing box is a real exposure.
#
# On real POSIX systems this is a plain `chmod 600`. On Windows (detected via
# `uname -s`, since this script may run under Git Bash/MSYS where `chmod`
# does NOT reliably enforce anything on NTFS -- verified empirically, chmod
# is a silent no-op there) this shells out to icacls.exe instead, using
# well-known SIDs (S-1-5-32-544 = BUILTIN\Administrators, S-1-5-18 =
# NT AUTHORITY\SYSTEM) so it works regardless of Windows display-language.
#
# Guarantees:
#   - Never blocks install/upgrade -- any failure here is only ever a warning.
#   - Idempotent -- safe to call on every install/upgrade run, and safe to
#     re-run standalone against an already-deployed .env at any time.
#
# Requires: the sourcing script has already defined info() and warn().
# Usage: harden_env_permissions <path-to-.env>
##############################################################################

harden_env_permissions() {
  local target="${1:-.env}"

  if [ ! -f "$target" ]; then
    return 0
  fi

  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      if ! command -v icacls >/dev/null 2>&1; then
        warn "icacls not found -- could not harden permissions on ${target}."
        return 0
      fi
      # icacls needs a Windows-style path; cygpath is always present alongside
      # MSYS/Git Bash. %USERNAME%-style env expansion is a cmd.exe behavior,
      # not something icacls.exe or bash does on its own -- resolve the
      # current user explicitly instead of relying on it (verified: passing
      # the literal string "%USERNAME%" to icacls directly from bash fails
      # with "no mapping between account names and security IDs").
      local win_path current_user
      win_path=$(cygpath -w "$target" 2>/dev/null) || win_path="$target"
      current_user="${USERDOMAIN}"'\'"${USERNAME}"
      if icacls "$win_path" /inheritance:r >/dev/null 2>&1 \
          && icacls "$win_path" /grant:r "${current_user}:F" >/dev/null 2>&1 \
          && icacls "$win_path" /grant:r "*S-1-5-32-544:F" >/dev/null 2>&1 \
          && icacls "$win_path" /grant:r "*S-1-5-18:F" >/dev/null 2>&1; then
        info "Restricted ${target} permissions to the current user, Administrators, and SYSTEM."
      else
        warn "Could not fully harden permissions on ${target} (non-fatal, continuing)."
      fi
      ;;
    *)
      if chmod 600 "$target" 2>/dev/null; then
        info "Restricted ${target} permissions to owner-only (chmod 600)."
      else
        warn "Could not chmod ${target} (non-fatal, continuing)."
      fi
      ;;
  esac

  return 0
}
