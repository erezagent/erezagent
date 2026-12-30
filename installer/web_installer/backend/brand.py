"""The product name the web installer shows, read from an optional brand.env.

A partner package can place a file named ``brand.env`` beside the installer program (or, when the installer runs from
a release folder, in its ``installer`` folder or the release folder itself) to show its own product name::

    BRAND_NAME=Acme Operations
    BRAND_SHORT_NAME=Acme

Only the text people read changes. Technical names stay as they are: the WSL distribution, ``/opt/erezagent``,
``%LOCALAPPDATA%\\ErezAgent``, the scheduled task names, the Docker project and volume names, the .env keys, the
service and file names, the download address and the signing names.

The file is read as plain text, line by line, and never executed: a line is ``KEY=value``, ``#`` starts a comment
line, surrounding quotes are removed. A value is at most 40 characters of letters, digits, spaces and ``. _ + & -``
(starting with a letter or digit); any other value is ignored and the default is kept. Unknown keys are ignored. A
file larger than 4 KB is ignored. The bash twin is ``lib/brand.sh`` and the PowerShell twin ``lib/brand.ps1``; the
three accept exactly the same files (a test keeps them equal).
"""

from __future__ import annotations

import os
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

DEFAULT_NAME = "ErezAgent"
FILE_NAME = "brand.env"
FILE_MAX_BYTES = 4096
VALUE_MAX_CHARS = 40
_VALUE = re.compile(r"[A-Za-z0-9][A-Za-z0-9 ._+&-]*")
_KEYS = ("BRAND_NAME", "BRAND_SHORT_NAME")
# The whitespace the bash and PowerShell twins trim (ASCII only, so the three agree).
_SPACE = " \t\v\f\r"


@dataclass(frozen=True)
class Brand:
    name: str = DEFAULT_NAME
    short_name: str = DEFAULT_NAME
    source: str = ""
    warnings: tuple[str, ...] = field(default_factory=tuple)


def value_ok(value: str) -> bool:
    """True for a value the installer may show."""
    return 1 <= len(value) <= VALUE_MAX_CHARS and _VALUE.fullmatch(value) is not None


def parse(text: str, source: str = FILE_NAME) -> Brand:
    """The brand a brand.env text sets."""
    name = short = ""
    warnings: list[str] = []
    if text.startswith("\ufeff"):
        text = text[1:]
    for raw in text.split("\n"):
        line = raw.rstrip("\r").strip(_SPACE)
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        key = key.strip(_SPACE)
        value = value.strip(_SPACE)
        if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
            value = value[1:-1]
        if key not in _KEYS:
            continue
        if not value_ok(value):
            warnings.append(
                f"{key} in {source} is not used: use at most {VALUE_MAX_CHARS} letters, digits, spaces and "
                ". _ + & - characters."
            )
            continue
        if key == "BRAND_NAME":
            name = value
        else:
            short = value
    return Brand(
        name=name or DEFAULT_NAME,
        short_name=short or name or DEFAULT_NAME,
        source=source,
        warnings=tuple(warnings),
    )


def read_file(path: Path) -> Brand:
    """The brand one brand.env sets; the default when it is too large or cannot be read."""
    try:
        if path.stat().st_size > FILE_MAX_BYTES:
            raise ValueError("too large")
        data = path.read_bytes()
    except (OSError, ValueError):
        return Brand(
            source=str(path),
            warnings=(
                f"{path} is larger than 4 KB or cannot be read, so the installer keeps its own product name.",
            ),
        )
    return parse(data.decode("utf-8", errors="replace"), str(path))


def search_folders() -> list[Path]:
    """Where brand.env is looked for, nearest first: beside the program (a Windows or Linux program file), then the
    release folder the program carries; from a source folder, the installer folder and the release folder above it."""
    here = Path(__file__).resolve().parent
    folders: list[Path] = []
    if getattr(sys, "frozen", False):
        folders.append(Path(sys.executable).resolve().parent)
        carried = getattr(sys, "_MEIPASS", "")
        if carried:
            folders.append(Path(carried) / "bundled" / "release")
    else:
        folders.extend([here.parent.parent, here.parent.parent.parent])
    return folders


def load(folders: list[Path] | None = None) -> Brand:
    """The brand of the first brand.env found (a link is not followed), the default brand otherwise."""
    for folder in search_folders() if folders is None else folders:
        candidate = folder / FILE_NAME
        try:
            if candidate.is_symlink() or not candidate.is_file():
                continue
        except OSError:
            continue
        return read_file(candidate)
    return Brand()


_current: Brand | None = None


def current() -> Brand:
    """The brand of this run, read once."""
    global _current
    if _current is None:
        _current = load()
    return _current


def reset() -> None:
    """Forget the brand read (tests)."""
    global _current
    _current = None


def name() -> str:
    """The product name to show."""
    return current().name


def source_file() -> str:
    """The brand.env this run uses, or ""."""
    path = current().source
    return path if path and os.path.isfile(path) else ""
