#!/usr/bin/env bash
##############################################################################
# harden-env.sh -- standalone remediation for an already-deployed .env file.
#
# Restricts .env permissions to the current user, Administrators/root, and
# SYSTEM only. Safe to run against a live deployment at any time: this is a
# pure filesystem permission change, it never touches file contents, and it
# does not require stopping or restarting any container (Docker Compose's
# `env_file:` mechanism means only the `docker compose` CLI ever reads this
# file from disk -- the running containers never touch it directly).
#
# Usage:
#   ./harden-env.sh              # hardens ./.env
#   ./harden-env.sh /path/to/.env
##############################################################################

set -euo pipefail

CYAN='\033[0;36m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
info() { echo -e "  ${CYAN}[INFO]${NC} $*"; }
ok()   { echo -e "  ${GREEN}[ OK ]${NC} $*"; }
warn() { echo -e "  ${YELLOW}[WARN]${NC} $*"; }
fail() { echo -e "  ${RED}[FAIL]${NC} $*"; exit 1; }

# shellcheck source=lib/harden-env.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/harden-env.sh"

TARGET="${1:-.env}"

if [ ! -f "$TARGET" ]; then
  fail "No file found at ${TARGET}. Pass the path to your .env: ./harden-env.sh /path/to/.env"
fi

info "Current permissions on ${TARGET}:"
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) icacls "$(cygpath -w "$TARGET")" 2>/dev/null || true ;;
  *) ls -l "$TARGET" ;;
esac

harden_env_permissions "$TARGET"

echo ""
info "New permissions on ${TARGET}:"
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) icacls "$(cygpath -w "$TARGET")" 2>/dev/null || true ;;
  *) ls -l "$TARGET" ;;
esac

echo ""
ok "Done. No containers were touched -- this only changed file permissions."
