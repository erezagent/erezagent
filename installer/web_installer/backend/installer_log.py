"""The web installer's own log file.

Every run writes one log (``web-installer-YYYYMMDD-HHMMSS.log``). Until an install folder is chosen it lives in this
account's local application data (Windows: %LOCALAPPDATA%\\ErezAgent\\installer-logs, macOS:
~/Library/Logs/ErezAgent, Linux: ~/.local/state/erezagent/installer-logs). When a launch, upgrade or recovery
starts in an install folder, the log moves to ``<install folder>/install-state/logs/`` (what was written so far is
copied over) and continues there. The path is shown in the wizard.

Secrets never reach the file: a ``KEY=value`` whose name says password, secret, token or key, the user:password of a
URL, a bearer token, a bcrypt hash and an activation code are replaced with ``<redacted>`` before a line is written. The .env content
itself is never logged.
"""

from __future__ import annotations

import logging
import os
import re
import sys
import threading
from datetime import datetime
from pathlib import Path

_ENV_SECRET = re.compile(
    r"(?i)\b([A-Z0-9_]*(?:PASSWORD|PASSWD|PASSPHRASE|SECRET|TOKEN|API_KEY|PRIVATE_KEY|ENCRYPTION_KEY|ACCESS_KEY|"
    r"CREDENTIAL|RECOVER_KEY|ACTIVATION_CODE|_KEY)[A-Z0-9_]*)=([^\s\"']+|\"[^\"]*\"|'[^']*')"
)
_URL_PASSWORD = re.compile(r"://[^/@ \t\"']+:[^/@ \t\"']+@")
_BEARER = re.compile(r"(?i)\bbearer\s+[A-Za-z0-9._~+/=-]+")
_BCRYPT = re.compile(r"\$2[abxy]\$[0-9][0-9]\$[A-Za-z0-9./]+")

_LOCK = threading.Lock()
_STAMP = datetime.now().strftime("%Y%m%d-%H%M%S")
_FILE_NAME = f"web-installer-{_STAMP}.log"
_current: Path | None = None


def redact(line: str) -> str:
    text = _BCRYPT.sub("<redacted>", line)
    text = _URL_PASSWORD.sub("://<redacted>@", text)
    text = _BEARER.sub("Bearer <redacted>", text)
    return _ENV_SECRET.sub(lambda m: f"{m.group(1)}=<redacted>", text)


def default_dir() -> Path:
    override = os.environ.get("EREZAGENT_INSTALLER_LOG_DIR")
    if override:
        return Path(override)
    if sys.platform == "win32":
        base = os.environ.get("LOCALAPPDATA") or str(Path.home() / "AppData" / "Local")
        return Path(base) / "ErezAgent" / "installer-logs"
    if sys.platform == "darwin":
        return Path.home() / "Library" / "Logs" / "ErezAgent"
    state = os.environ.get("XDG_STATE_HOME") or str(Path.home() / ".local" / "state")
    return Path(state) / "erezagent" / "installer-logs"


def current_path() -> Path:
    """The file this run writes to (created on first use)."""
    global _current
    with _LOCK:
        if _current is None:
            _current = default_dir() / _FILE_NAME
        return _current


def _restrict(path: Path) -> None:
    if sys.platform != "win32":
        try:
            os.chmod(path, 0o600)
        except OSError:
            pass


def write(line: str) -> None:
    """Appends one redacted, time-stamped line. Never raises: the log is a help, not a step."""
    path = current_path()
    stamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    try:
        path.parent.mkdir(parents=True, exist_ok=True)
        new = not path.exists()
        with _LOCK, path.open("a", encoding="utf-8") as handle:
            for part in str(line).splitlines() or [""]:
                handle.write(f"{stamp} {redact(part)}\n")
        if new:
            _restrict(path)
    except OSError:
        pass


def attach_install_dir(install_dir: Path) -> Path:
    """Continue the log in ``<install folder>/install-state/logs/``, carrying over what was written so far."""
    global _current
    target = install_dir / "install-state" / "logs" / _FILE_NAME
    with _LOCK:
        previous = _current
        if previous == target:
            return target
        try:
            target.parent.mkdir(parents=True, exist_ok=True)
            if previous is not None and previous.is_file():
                with target.open("a", encoding="utf-8") as handle:
                    handle.write(previous.read_text(encoding="utf-8"))
            _current = target
        except OSError:
            return previous or default_dir() / _FILE_NAME
    _restrict(target)
    return target


class LogHandler(logging.Handler):
    """A logging handler that writes to the installer log (redacted like every other line).

    The server's own messages (a port that could not be opened, an unexpected error in a request) go here: the
    Windows build has no console, so without this they would not be seen anywhere."""

    def emit(self, record: logging.LogRecord) -> None:
        try:
            write(self.format(record))
        except Exception:  # a logging problem must never stop the installer
            return
