"""Takes a used activation code out of the .env.

The one-time code from the customer portal is written to the .env as LICENSE_ACTIVATION_CODE; the application
reads it from its environment, uses it at its first connection to the license server and cannot write the .env
itself. Once it was used it has no further purpose, so the installer removes the value: at the end of an
installation it asks the application once, and keeps asking in the background while the wizard stays open. The
upgrade scripts ask again, so a code never outlives the next upgrade.

The twin of ``clear_used_activation_code`` in installer/lib/ensure-env-keys.sh and ``Clear-UsedActivationCode``
in installer/lib/ensure-env-keys.ps1. The code is never returned, shown or logged.
"""

from __future__ import annotations

import os
import re
import subprocess
import tempfile
import threading
import time
from collections.abc import Sequence
from pathlib import Path

KEY = "LICENSE_ACTIVATION_CODE"
STATES = ("none", "waiting", "used")
BACKGROUND_TRIES = 50
BACKGROUND_PAUSE_SECONDS = 30
STATE_TIMEOUT_SECONDS = 60

_LINE = re.compile(rb"(?m)^([ \t]*(?:export[ \t]+)?LICENSE_ACTIVATION_CODE=)([^\r\n]*)")


def _value(data: bytes) -> bytes:
    found = _LINE.findall(data)
    return found[-1][1].strip().strip(b"'\"") if found else b""


def held(env_path: Path) -> bool:
    """True when the file carries a value for the activation code."""
    try:
        return bool(_value(env_path.read_bytes()))
    except OSError:
        return False


def state(compose_cmd: Sequence[str], cwd: Path) -> str:
    """One word from the running application: none, waiting, used, or unknown when it did not answer."""
    try:
        done = subprocess.run(  # noqa: S603 -- a fixed command; the compose program was located by the wizard
            [
                *compose_cmd,
                "exec",
                "-T",
                "api",
                "python",
                "-m",
                "scripts.activation_code_state",
            ],
            cwd=str(cwd),
            capture_output=True,
            text=True,
            timeout=STATE_TIMEOUT_SECONDS,
            check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return "unknown"
    lines = [line.strip() for line in (done.stdout or "").splitlines() if line.strip()]
    word = lines[-1] if done.returncode == 0 and lines else ""
    return word if word in STATES else "unknown"


def _blank(path: Path, only_value: bytes | None = None) -> bool:
    """Blanks the value in one file, every other byte kept. With ``only_value`` the file is changed only when it
    carries that same value."""
    data = path.read_bytes()
    current = _value(data)
    if not current or (only_value is not None and current != only_value):
        return False
    changed = _LINE.sub(lambda match: match.group(1), data)
    handle, name = tempfile.mkstemp(prefix=".env-", suffix=".tmp", dir=str(path.parent))
    try:
        with os.fdopen(handle, "wb") as out:
            out.write(changed)
        try:
            os.chmod(name, path.stat().st_mode & 0o777)
        except OSError:
            pass
        os.replace(name, path)
    except OSError:
        try:
            os.unlink(name)
        except OSError:
            pass
        raise
    return True


def clear_if_used(
    env_path: Path, compose_cmd: Sequence[str], *, tries: int = 1, pause: float = 0
) -> bool:
    """True when no code is left in the file; False when the code is still waiting to be used (or the application
    did not answer) after ``tries`` questions. A used code is blanked in the .env and in every ``.env.backup-*``
    copy beside it that carries the same code."""
    for asked in range(1, max(tries, 1) + 1):
        if not held(env_path):
            return True
        if state(compose_cmd, env_path.parent) == "used":
            try:
                code = _value(env_path.read_bytes())
                for copy in sorted(env_path.parent.glob(".env.backup-*")):
                    if copy.is_file() and not copy.is_symlink():
                        _blank(copy, only_value=code)
                _blank(env_path)
            except OSError:
                return False
            return True
        if asked < tries and pause > 0:
            time.sleep(pause)
    return not held(env_path)


def clear_later(env_path: Path, compose_cmd: Sequence[str]) -> threading.Thread:
    """Keeps asking in the background (every 30 seconds, for up to 25 minutes) while the wizard stays open."""
    worker = threading.Thread(
        target=clear_if_used,
        args=(env_path, list(compose_cmd)),
        kwargs={"tries": BACKGROUND_TRIES, "pause": BACKGROUND_PAUSE_SECONDS},
        name="activation-code-cleanup",
        daemon=True,
    )
    worker.start()
    return worker
