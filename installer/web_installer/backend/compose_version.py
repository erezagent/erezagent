"""Docker Compose version preflight for the web installer and setup.py.

Python counterpart to installer/lib/compose-version.sh and .ps1; the three behave
the same. docker-compose.yml uses ``depends_on: <service>: restart: true``, a key
Docker Compose 2.17.0 introduced; an older Compose rejects the file, which would
stop an installation half way. The check runs BEFORE anything is written or
changed.

The version is read from ``docker compose version --short``. Forms such as
2.29.1, v2.29.1, 2.17.0-desktop.1 and 5.0.0 are accepted and compared
numerically as major.minor.patch (2.9 is older than 2.17). A version that cannot
be read (no output, an unknown format) is a warning, never a block.
"""

from __future__ import annotations

import re
import subprocess
from collections.abc import Callable
from dataclasses import dataclass

MIN_VERSION: tuple[int, int, int] = (2, 17, 0)
_VERSION_RE = re.compile(r"^\s*[vV]?(\d{1,9})\.(\d{1,9})(?:\.(\d{1,9}))?")


@dataclass(frozen=True)
class ComposeVersionResult:
    """``ok`` is False only when Compose is older than MIN_VERSION."""

    ok: bool
    found: str
    message: str


def parse_version(text: str) -> tuple[int, int, int] | None:
    """(major, minor, patch) of a version string, or None when it is not one."""
    match = _VERSION_RE.match(text or "")
    if match is None:
        return None
    return int(match.group(1)), int(match.group(2)), int(match.group(3) or 0)


def read_compose_version() -> str:
    """The first line ``docker compose version --short`` prints, or ''."""
    try:
        result = subprocess.run(
            ["docker", "compose", "version", "--short"],
            capture_output=True,
            text=True,
            timeout=30,
            check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return ""
    if result.returncode != 0:
        return ""
    lines = [line.strip() for line in result.stdout.splitlines() if line.strip()]
    return lines[0] if lines else ""


def check(reader: Callable[[], str] | None = None) -> ComposeVersionResult:
    """Is the Docker Compose plugin at least MIN_VERSION?

    Unreadable versions pass with a warning in ``message``; an older one fails
    with the message to show before anything is changed.
    """
    needed = ".".join(str(part) for part in MIN_VERSION)
    raw = (reader or read_compose_version)()
    parsed = parse_version(raw)
    if parsed is None:
        got = f" (got '{raw}')" if raw else ""
        return ComposeVersionResult(
            ok=True,
            found="",
            message=(
                f"Could not read the Docker Compose version{got}; continuing. "
                f"Docker Compose {needed} or newer is required."
            ),
        )
    found = ".".join(str(part) for part in parsed)
    if parsed >= MIN_VERSION:
        return ComposeVersionResult(ok=True, found=found, message="")
    return ComposeVersionResult(
        ok=False,
        found=found,
        message=(
            f"Docker Compose {needed} or newer is required (found {found}). "
            "Update Docker Desktop or the docker-compose-plugin package. "
            "Nothing was changed."
        ),
    )
