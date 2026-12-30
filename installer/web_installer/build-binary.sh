#!/usr/bin/env bash
# Build the ErezAgent installer as a standalone binary via PyInstaller. This is the one build script: the release
# pipeline (.github/workflows/ci.yml, job build-installers) calls it too, so the binary a customer downloads is built
# the way this script builds it, with the same options on every operating system.
#
# Run it from anywhere after build.sh has copied the React build into backend/static/ and the bundled/ folder is
# current (CI does both before it calls this script).
#
#   build-binary.sh [<version>]              build; the version defaults to installer/VERSION
#   build-binary.sh --print-name [<version>] print the file name the build produces, and build nothing
#
# File names (the release carries all four; tools/ci_release.py lists the same names):
#   Windows                  ErezAgent-Setup-<version>.exe
#   macOS, Apple Silicon     ErezAgent-Setup-<version>-macos-apple-silicon
#   macOS, Intel             ErezAgent-Setup-<version>-macos-intel
#   Linux (x86_64)           ErezAgent-Setup-<version>-linux
# A binary runs on the kind of computer it was built on, so each name is built on its own kind of runner.
#
# Environment: EREZAGENT_BUILD_OS / EREZAGENT_BUILD_ARCH replace `uname -s` / `uname -m` (the tests use them),
# EREZAGENT_BUILD_SKIP_PIP=1 skips installing the dependencies, PYTHON names the interpreter.
#
# Requires: PyInstaller 6.22.3 (installed below unless EREZAGENT_BUILD_SKIP_PIP=1)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$SCRIPT_DIR/backend"
PYINSTALLER_VERSION="6.22.3"

PRINT_NAME=0
if [ "${1:-}" = "--print-name" ]; then
  PRINT_NAME=1
  shift
fi
# Reads installer/VERSION, the real source of truth install.sh reads too, so a build started with no argument is
# never tagged with a stale version.
VERSION="${1:-$(cat "$SCRIPT_DIR/../VERSION" 2>/dev/null || echo "0.0.0-unknown")}"

OS="${EREZAGENT_BUILD_OS:-$(uname -s)}"
ARCH="${EREZAGENT_BUILD_ARCH:-$(uname -m)}"
WINDOWED=""
case "$OS" in
  Darwin)
    DATA_SEP=":"
    SUFFIX=""
    case "$ARCH" in
      arm64|aarch64) NAME="ErezAgent-Setup-$VERSION-macos-apple-silicon" ;;
      x86_64|amd64)  NAME="ErezAgent-Setup-$VERSION-macos-intel" ;;
      *) echo "Unsupported Mac processor: $ARCH" >&2; exit 1 ;;
    esac
    ;;
  Linux)
    DATA_SEP=":"
    SUFFIX=""
    case "$ARCH" in
      x86_64|amd64) NAME="ErezAgent-Setup-$VERSION-linux" ;;
      *) echo "Unsupported Linux processor: $ARCH (the installer supports x86_64)" >&2; exit 1 ;;
    esac
    ;;
  MINGW*|MSYS*|CYGWIN*|Windows_NT)
    # No console window: the wizard opens in the browser, and Quit in the wizard stops it. Windows separates the
    # source and the destination of --add-data with a semicolon.
    DATA_SEP=";"
    SUFFIX=".exe"
    WINDOWED="--windowed"
    NAME="ErezAgent-Setup-$VERSION"
    ;;
  *)
    echo "Unsupported operating system: $OS" >&2
    exit 1
    ;;
esac

if [ "$PRINT_NAME" = "1" ]; then
  echo "$NAME$SUFFIX"
  exit 0
fi

PY="${PYTHON:-$(command -v python || command -v python3 || true)}"
if [ -z "$PY" ]; then
  echo "Python was not found. Install Python 3.12 and run this script again." >&2
  exit 1
fi

if [ "${EREZAGENT_BUILD_SKIP_PIP:-0}" != "1" ]; then
  echo "==> Installing Python dependencies..."
  "$PY" -m pip install -r "$BACKEND_DIR/requirements.txt" "pyinstaller==$PYINSTALLER_VERSION"
fi

echo "==> Running PyInstaller..."
cd "$BACKEND_DIR"
# shellcheck disable=SC2086
"$PY" -m PyInstaller \
  --noconfirm \
  --onefile \
  $WINDOWED \
  --name "$NAME" \
  --add-data "static${DATA_SEP}static" \
  --add-data "../bundled${DATA_SEP}bundled" \
  --hidden-import uvicorn.logging \
  --hidden-import uvicorn.loops \
  --hidden-import uvicorn.loops.auto \
  --hidden-import uvicorn.protocols \
  --hidden-import uvicorn.protocols.http \
  --hidden-import uvicorn.protocols.http.auto \
  --hidden-import uvicorn.protocols.websockets \
  --hidden-import uvicorn.protocols.websockets.auto \
  --hidden-import uvicorn.lifespan \
  --hidden-import uvicorn.lifespan.on \
  main.py

echo "==> Binary created:"
ls -lh "dist/$NAME$SUFFIX"
echo ""
echo "Output: $BACKEND_DIR/dist/$NAME$SUFFIX"
