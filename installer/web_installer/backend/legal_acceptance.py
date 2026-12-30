"""The License Agreement is accepted before the web installer changes anything (5.0.2).

The first step of a new installation and the recovery screen carry an acceptance box: the person reads the agreement
(a link to the published document), types their name and ticks the box. The launch and the recovery refuse to start
without it, so nothing is written or started, and the acceptance is recorded in .env with the same keys the
command-line installers write (``env_apply.set_eula_acceptance``)::

    EREZAGENT_EULA_ACCEPTED_VERSION   the agreement version (legal-versions.json, "eula")
    EREZAGENT_EULA_ACCEPTED_AT        UTC, 2026-12-27T10:00:00Z
    EREZAGENT_EULA_ACCEPTED_BY        the name as typed (invisible and control characters left out, quoted and
                                      escaped in .env so quotes, $ and backslashes are kept)
    EREZAGENT_EULA_ACCEPTED_CHANNEL   web_installer (a new installation) or recover
    EREZAGENT_EULA_ACCEPTED_SHA256    the SHA-256 of the accepted agreement text (legal-versions.json, "sha256"."eula")

The link the person reads is pinned to the version they accept: https://erezagent.com/docs/eula/<version>/.

The version comes from ``bundled/legal-versions.json`` (a copy of ``installer/legal-versions.json`` made when the
program is built; a test keeps the committed copy equal), or from the repository when the installer runs from it. A
program without the file refuses to install: the version a person accepts must be known.
"""

from __future__ import annotations

import json
import re
import sys
import unicodedata
from dataclasses import dataclass
from datetime import UTC, datetime
from pathlib import Path

import env_apply

EULA_URL_BASE = "https://erezagent.com/docs/eula/"
FILE_NAME = "legal-versions.json"
NAME_MAX_CHARS = 120
CHANNEL_WEB_INSTALLER = "web_installer"
CHANNEL_RECOVER = "recover"

# Characters a name never keeps: control, format (bidirectional marks, zero-width), surrogate, private-use and the
# line and paragraph separators. Everything printable is kept, including $ # " ` \ ' and = (env_apply quotes it).
_DROPPED_CATEGORIES = frozenset({"Cc", "Cf", "Cs", "Co", "Zl", "Zp"})
_SPACES = re.compile(r"\s+")
_VERSION = re.compile(r"^\d{4}-\d{2}-\d{2}$")
_SHA256 = re.compile(r"^[0-9a-f]{64}$")


def _candidates() -> list[Path]:
    here = Path(__file__).resolve().parent
    found: list[Path] = []
    if getattr(sys, "frozen", False):
        found.append(Path(sys._MEIPASS) / "bundled" / FILE_NAME)  # type: ignore[attr-defined]
    found.append(here.parent / "bundled" / FILE_NAME)
    found.append(here.parent.parent / FILE_NAME)
    return found


def _current_eula() -> tuple[str, str]:
    """(version, sha256) of the agreement this installer asks for, from the first readable file with a valid
    version; ("", "") when none is found and the hash "" when that file carries no valid one."""
    for path in _candidates():
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        version = data.get("eula") if isinstance(data, dict) else None
        if isinstance(version, str) and _VERSION.match(version):
            hashes = data.get("sha256")
            digest = hashes.get("eula") if isinstance(hashes, dict) else None
            valid = isinstance(digest, str) and _SHA256.match(digest)
            return version, digest if valid else ""
    return "", ""


def current_eula_version() -> str:
    """The agreement version this installer asks for; "" when no readable file is found."""
    return _current_eula()[0]


def current_eula_sha256() -> str:
    """The SHA-256 (lowercase hex) of the agreement version this installer asks for; "" when it is not known."""
    return _current_eula()[1]


def eula_url(version: str | None = None) -> str:
    """The address of the published agreement, pinned to ``version`` (the current one by default)."""
    pinned = current_eula_version() if version is None else version
    return (
        f"{EULA_URL_BASE}{pinned}/" if _VERSION.match(pinned or "") else EULA_URL_BASE
    )


EULA_URL = eula_url()


def accepted_name(raw: str) -> str:
    """The name as it is written to .env: characters of the categories Cc, Cf, Cs, Co, Zl and Zp left out, runs of
    whitespace joined into one space, trimmed, at most 120 characters (code points), trimmed again at the end. The same rule as the
    command-line installers, the web page and the application."""
    kept = "".join(
        ch for ch in raw or "" if unicodedata.category(ch) not in _DROPPED_CATEGORIES
    )
    return _SPACES.sub(" ", kept).strip()[:NAME_MAX_CHARS].rstrip()


@dataclass(frozen=True)
class Acceptance:
    version: str
    accepted_at: str
    accepted_by: str
    channel: str
    sha256: str = ""


def check(
    accepted: bool, version: str, name: str, channel: str
) -> tuple[Acceptance | None, str]:
    """The acceptance of a request, or the sentence that refuses it (nothing is changed then)."""
    current, digest = _current_eula()
    if not current or not digest:
        return None, (
            "This installer is missing its License Agreement version file, so it cannot record an acceptance. "
            "Download the installer again. Nothing was changed."
        )
    if not accepted:
        return None, (
            "Accept the License Agreement on the first screen before installing. Nothing was changed."
        )
    if version != current:
        return None, (
            "The License Agreement was updated since this page was opened. Reload the page, read the agreement "
            "again and accept it. Nothing was changed."
        )
    cleaned = accepted_name(name)
    if not cleaned:
        return None, (
            "Type the name of the person or organization accepting the License Agreement. Nothing was changed."
        )
    now = datetime.now(UTC).strftime("%Y-%m-%dT%H:%M:%SZ")
    return Acceptance(current, now, cleaned, channel, digest), ""


def with_acceptance(text: str, acceptance: Acceptance) -> str:
    """The .env text with the acceptance keys set (line endings and a byte-order mark kept). An acceptance made
    without its hash (an older caller) takes the hash of the current version when it is that version."""
    digest = acceptance.sha256
    if not digest and acceptance.version == current_eula_version():
        digest = current_eula_sha256()
    return env_apply.set_eula_acceptance(
        text,
        version=acceptance.version,
        accepted_at=acceptance.accepted_at,
        accepted_by=acceptance.accepted_by,
        channel=acceptance.channel,
        sha256=digest,
    )
