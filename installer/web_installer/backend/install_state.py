"""The install-state mirror (docs/100 5.2, defect B8), written by the web installer.

Python counterpart to installer/lib/install-state.sh and .ps1; see install-state.sh for the full explanation, and
backend/api/tests/test_installer_web_install_state_redaction.py for the parity test against the shell version.
A read-only copy, mounted at /install-state in the api and worker, of the host files the application cannot see:
VERSION, EREZAGENT_VERSION, docker-compose.override.yml, infrastructure/** and images-manifest.json. ``.env`` and
every other file with a secret is never copied. A compose override can carry tokens in its ``environment:``,
``labels:``, ``args:``, ``command:``, ``entrypoint:`` and healthcheck ``test:`` entries (and in top-level ``x-``
blocks), so the mirrored copy keeps the keys and replaces every value with ``<redacted>``.

infrastructure/: a file whose sha256 (carriage returns removed) is listed in infrastructure-known-hashes.txt is a
file a release shipped and is copied as it is. Any other regular file (links are never followed) is an operator's own
edit and is copied with secret-looking values replaced by ``<redacted>``; REDACTED-FILES.txt names those files. When
the list cannot be found, every file counts as not shipped.

The folder is a bind mount, so it is updated in place (never replaced as a whole). Never raises: a failure is
returned as a warning, because the mirror is a record, not something the installation runs on.
"""

from __future__ import annotations

import hashlib
import os
import re
import shutil
import sys
from pathlib import Path

MIRROR_DIR = "install-state"
HASH_LIST_NAME = "infrastructure-known-hashes.txt"
REDACTED_FILES_NAME = "REDACTED-FILES.txt"
_REDACTED_FILES_HEADER = (
    "These files differ from the content any release shipped (an operator's own edit). They were copied",
    "with secret-looking values replaced by <redacted>; the original files on the host are untouched.",
)
_QUOTED_REDACTED = '"<redacted>"'

_BLANK = re.compile(r"^[ \t\r]*$")
_DASH = re.compile(r"^[ ]*-([ ]|$)")
_ENV_LIST_ITEM = re.compile(r"^[ ]*-[ ]+[\"']?[A-Za-z_][A-Za-z0-9_./-]*=")
_ENV_MAP_ITEM = re.compile(r"^[ ]*[\"']?[A-Za-z_][A-Za-z0-9_./-]*[\"']?:[ ]*[^ #]")
_X_BLOCK = re.compile(r"^x-[^:]*:")
_X_BLOCK_OPEN = re.compile(r"^x-[^:]*:[ ]*(&[^ ]+[ ]*)?(#.*)?$")
_ENV_KEY_OPEN = re.compile(r"^[ ]*(environment|labels|args):[ ]*(&[^ ]+[ ]*)?(#.*)?$")
_ENV_KEY_INLINE = re.compile(r"^[ ]*(environment|labels|args):[ ]*[^ #]")
_COMMAND_KEY = re.compile(r"^[ ]*(command|entrypoint):")
_TEST_KEY = re.compile(r"^[ ]*test:")
_HEALTHCHECK_KEY = re.compile(r"^[ ]*healthcheck:")
_REST_EMPTY = re.compile(r"^[ ]*(#.*)?$")
_REST_BLOCK = re.compile(r"^[ ]*[|>]")

_BCRYPT = re.compile(r"\$2[abxy]\$[0-9][0-9]\$[A-Za-z0-9./]+")
_URL_PASSWORD = re.compile(r"://[^/@ \t\"']+:[^/@ \t\"']+@")
_SECRET_KEY = re.compile(
    r"(pass(word|wd|phrase)|secret|token|api[_-]?key|private[_-]?key|credential|authorization|bearer"
    r"|basic_?auth|webhook|signing[_-]?key|salt)[a-z0-9_.-]*",
    re.ASCII | re.IGNORECASE,
)
_SEPARATOR = re.compile(r"[:= \t]")
_BLANK_TAIL = re.compile(r"^[ \t]*$")


def _indent(line: str) -> int:
    return len(line) - len(line.lstrip(" "))


def _key_through_colon(line: str) -> str:
    return line[: line.index(":") + 1]


def _split_lines(text: str) -> list[str]:
    """The lines of a text without their line break (a CRLF file is read the way an LF file is)."""
    lines = [line.removesuffix("\r") for line in text.split("\n")]
    if lines and lines[-1] == "":
        lines.pop()
    return lines


def _join_lines(lines: list[str]) -> str:
    return "".join(f"{line}\n" for line in lines)


def _redact_env_entry(line: str) -> tuple[str, bool]:
    """A line inside an environment/labels/args block: the line to keep and whether its continuation lines go."""
    if _ENV_LIST_ITEM.match(line):
        stripped = line.lstrip(" ")[1:].lstrip(" ")
        quote = stripped[0] if stripped[:1] in ('"', "'") else ""
        return line[: line.index("=") + 1] + "<redacted>" + quote, True
    if _ENV_MAP_ITEM.match(line):
        return f"{_key_through_colon(line)} {_QUOTED_REDACTED}", True
    return line, False


def redact_compose_environment(text: str) -> str:
    """The compose text with the value of every secret-bearing entry replaced by ``<redacted>``, keeping the keys
    and everything else (the same state machine as ``redact_compose_environment`` in install-state.sh):
    ``environment:``/``labels:``/``args:`` entries (list form, map form, a multi-line value), ``command:``,
    ``entrypoint:`` and healthcheck ``test:`` (the whole value, or every item of a list) and every entry of a
    top-level ``x-`` extension block."""
    out: list[str] = []
    skip = -1
    healthcheck = -1
    mode = ""
    kind = 0
    for original in _split_lines(text):
        line = original
        blank = bool(_BLANK.match(line))
        indent = _indent(line)
        if skip >= 0:
            if blank or indent > skip:
                continue
            skip = -1
        if blank:
            out.append(line)
            continue
        is_dash = bool(_DASH.match(line))
        if healthcheck >= 0 and indent <= healthcheck:
            healthcheck = -1
        if mode:
            if indent > kind or (is_dash and indent == kind):
                if mode == "env":
                    line, redacted = _redact_env_entry(line)
                    if redacted:
                        skip = indent
                    out.append(line)
                elif is_dash:
                    out.append(f"{line[: line.index('-') + 1]} {_QUOTED_REDACTED}")
                    skip = indent
                continue
            mode = ""
        if indent == 0 and _X_BLOCK.match(line):
            if _X_BLOCK_OPEN.match(line):
                mode, kind = "env", 0
            else:
                line = f"{_key_through_colon(line)} {{}}"
        elif _ENV_KEY_OPEN.match(line):
            mode, kind = "env", indent
        elif _ENV_KEY_INLINE.match(line):
            line = f"{_key_through_colon(line)} {{}}"
        elif _COMMAND_KEY.match(line) or (
            healthcheck >= 0 and indent > healthcheck and _TEST_KEY.match(line)
        ):
            rest = line[line.index(":") + 1 :]
            if _REST_EMPTY.match(rest):
                mode, kind = "seq", indent
            else:
                line = f"{_key_through_colon(line)} {_QUOTED_REDACTED}"
                if _REST_BLOCK.match(rest):
                    skip = indent
        elif _HEALTHCHECK_KEY.match(line):
            healthcheck = indent
        out.append(line)
    return _join_lines(out)


def redact_infrastructure_text(text: str) -> str:
    """The text with every secret-looking value replaced by ``<redacted>`` (the same rules as
    ``_install_state_redact_text`` in install-state.sh). A line whose key names a password, token, secret, key,
    credential, authorization or webhook keeps the key and loses the rest; a bcrypt hash and the user:password of a
    URL are replaced wherever they appear."""
    out: list[str] = []
    for original in _split_lines(text):
        line = _BCRYPT.sub("<redacted>", original)
        line = _URL_PASSWORD.sub("://<redacted>@", line)
        key = _SECRET_KEY.search(line)
        if key:
            tail = line[key.end() :]
            separator = _SEPARATOR.search(tail)
            if separator and not _BLANK_TAIL.match(tail):
                line = line[: key.end() + separator.start() + 1] + " <redacted>"
        out.append(line)
    return _join_lines(out)


def _decode(data: bytes) -> str:
    return data.decode("utf-8", errors="surrogateescape")


def _encode(text: str) -> bytes:
    return text.encode("utf-8", errors="surrogateescape")


def file_content_hash(data: bytes) -> str:
    """The sha256 of the content with carriage returns removed (the form the known-hashes list uses)."""
    return hashlib.sha256(data.replace(b"\r", b"")).hexdigest()


def hash_list_candidates() -> list[Path]:
    """Where the list of shipped infrastructure file hashes may be: the data the frozen binary carries, the bundled
    folder of the source tree, and installer/lib of the source tree."""
    candidates: list[Path] = []
    frozen_root = (
        getattr(sys, "_MEIPASS", None) if getattr(sys, "frozen", False) else None
    )
    if frozen_root:
        candidates.append(Path(frozen_root) / "bundled" / HASH_LIST_NAME)
    web_installer = Path(__file__).resolve().parent.parent
    candidates.append(web_installer / "bundled" / HASH_LIST_NAME)
    candidates.append(web_installer.parent / "lib" / HASH_LIST_NAME)
    return candidates


def load_known_hashes(candidates: list[Path] | None = None) -> set[str]:
    """The ``<sha256>  <path under infrastructure/>`` lines of the first list found; empty when none can be read
    (every file is then treated as not shipped)."""
    for candidate in candidates if candidates is not None else hash_list_candidates():
        try:
            if candidate.is_file():
                text = (
                    candidate.read_bytes()
                    .replace(b"\r", b"")
                    .decode("utf-8", errors="replace")
                )
                return {
                    line
                    for line in text.split("\n")
                    if line and not line.startswith("#")
                }
        except OSError:
            continue
    return set()


def _put_bytes(path: Path, data: bytes) -> None:
    temporary = path.with_name(f".{path.name}.{os.getpid()}.tmp")
    try:
        temporary.write_bytes(data)
        os.replace(temporary, path)
    except OSError:
        temporary.unlink(missing_ok=True)
        raise


def _put_text(path: Path, text: str) -> None:
    _put_bytes(path, _encode(text))


def _make_readable(path: Path, directory: bool) -> None:
    """The application user of the api container is a different account from the installer's; nothing secret is in
    the mirror, so it is world readable (as the shell version sets it)."""
    try:
        path.chmod(0o755 if directory else 0o644)
    except OSError:
        pass


def _regular_files(root: Path) -> list[Path]:
    """Every regular file under ``root``, sorted; a link (to a file or a folder) is never followed or listed."""
    found: list[Path] = []
    if root.is_symlink():
        return found
    for folder, _directories, names in os.walk(root, followlinks=False):
        for name in names:
            path = Path(folder) / name
            if not path.is_symlink() and path.is_file():
                found.append(path)
    return sorted(found, key=lambda item: item.relative_to(root).as_posix())


def copy_infrastructure(
    source: Path, destination: Path, known_hashes: set[str]
) -> list[str]:
    """Copy the regular files of ``source`` to ``destination``: a shipped file as it is, any other with its
    secret-looking values redacted (and named in REDACTED-FILES.txt). Returns warnings."""
    warnings: list[str] = []
    redacted: list[str] = []
    destination.mkdir(parents=True, exist_ok=True)
    _make_readable(destination, True)
    for path in _regular_files(source):
        relative = path.relative_to(source).as_posix()
        target = destination / relative
        try:
            target.parent.mkdir(parents=True, exist_ok=True)
            data = path.read_bytes()
            if f"{file_content_hash(data)}  {relative}" in known_hashes:
                _put_bytes(target, data)
            else:
                _put_bytes(target, _encode(redact_infrastructure_text(_decode(data))))
                redacted.append(relative)
            _make_readable(target, False)
        except OSError as exc:
            warnings.append(
                f"infrastructure/{relative} could not be copied to the install-state mirror (continuing): {exc}"
            )
    for folder, _directories, _names in os.walk(destination):
        _make_readable(Path(folder), True)
    if redacted:
        note = _join_lines([*_REDACTED_FILES_HEADER, *redacted])
        try:
            _put_text(destination / REDACTED_FILES_NAME, note)
            _make_readable(destination / REDACTED_FILES_NAME, False)
        except OSError as exc:
            warnings.append(
                f"{REDACTED_FILES_NAME} could not be written (continuing): {exc}"
            )
    return warnings


def write_mirror(
    install_dir: Path,
    version: str,
    manifest_candidates: list[Path] | None = None,
    hash_list_paths: list[Path] | None = None,
) -> list[str]:
    """Update ``<install_dir>/install-state``. Returns warnings (empty when everything was written)."""
    warnings: list[str] = []
    target = install_dir / MIRROR_DIR
    try:
        target.mkdir(parents=True, exist_ok=True)
        _make_readable(target, True)
        recorded = ""
        version_file = install_dir / "VERSION"
        if version_file.is_file():
            recorded = version_file.read_text(encoding="utf-8").strip()
        _put_text(target / "VERSION", recorded + "\n")
        _put_text(target / "EREZAGENT_VERSION", version + "\n")
        _make_readable(target / "VERSION", False)
        _make_readable(target / "EREZAGENT_VERSION", False)

        override = install_dir / "docker-compose.override.yml"
        mirrored_override = target / "docker-compose.override.yml"
        if override.is_file():
            _put_text(
                mirrored_override,
                redact_compose_environment(_decode(override.read_bytes())),
            )
            _make_readable(mirrored_override, False)
        else:
            mirrored_override.unlink(missing_ok=True)

        infrastructure = install_dir / "infrastructure"
        if infrastructure.is_dir():
            mirrored = target / "infrastructure"
            if mirrored.is_symlink():
                mirrored.unlink()
            elif mirrored.exists():
                shutil.rmtree(mirrored)
            warnings.extend(
                copy_infrastructure(
                    infrastructure, mirrored, load_known_hashes(hash_list_paths)
                )
            )

        for candidate in manifest_candidates or []:
            if candidate.is_file():
                _put_bytes(target / "images-manifest.json", candidate.read_bytes())
                _make_readable(target / "images-manifest.json", False)
                break
    except (OSError, ValueError) as exc:
        warnings.append(
            f"The install-state mirror could not be updated (continuing): {exc}"
        )
    return warnings
