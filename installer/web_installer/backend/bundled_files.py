"""The files the Windows web installer carries, checked when it starts, and a copy that outlives its temporary folder.

The Windows program is one file (PyInstaller --onefile). When it starts, Windows unpacks what it carries into a
temporary folder (``sys._MEIPASS``, for example ``%TEMP%\\_MEI123456``): the release scripts (bundled/release) and the
installer that runs inside WSL (bundled/linux). That folder belongs to the running program only, and things outside the
program can change it while it is open:

  * security software can remove or lock a script (``.ps1``) it does not like, without telling the program;
  * a cleanup program, Storage Sense or a person can empty the temporary folder;
  * on Windows Server the temporary folder of a remote session (``%TEMP%\\2``) is removed when that session signs out;
  * the temporary folder can sit under an 8.3 short name (``C:\\Users\\ADMINI~1\\...``, the usual case for the built-in
    Administrator), which Windows itself resolves but programs that receive the path (WSL among them) may not.

So the program does not rely on that folder after it starts. At start (``prepare_at_start``):

  1. it reads the list of files the build recorded (``bundled/release/.bundle-files.json``: every file of the release
     folder and its SHA-256) into memory, and checks that each one is there and unchanged;
  2. it copies the release folder (and the Linux installer) to a folder of this account that stays after the program
     ends -- ``%LOCALAPPDATA%\\ErezAgent\\setup\\<version>`` (the preparation continues from there after a restart) --
     checking every copied file against the list; and
  3. it writes what it found to the installer log, and keeps the outcome so the page can say what happened.

Every later step uses the checked copy. When the copy cannot be made, the log line carries what support needs (the
paths, ``sys._MEIPASS``, the program's path, TEMP and TMP, the working folder, whether the program runs as
administrator, and the names -- never the content -- of what the bundled folders hold), and the person reads one calm
sentence with the cause and the next step. Nothing here prints a secret: the program carries no secret, and only names
and paths are logged.

Paths are made absolute, given their long form (``GetLongPathNameW``) and, when long, the ``\\\\?\\`` prefix for file
calls, so neither an 8.3 short name nor a path longer than 260 characters stops the copy.
"""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import sys
import threading
from dataclasses import dataclass, field
from pathlib import Path

import installer_log
import brand

MANIFEST_NAME = ".bundle-files.json"
MANIFEST_FORMAT = "erezagent-bundle-files/1"
STAGED_MARK = ".complete"
# The release scripts that the Windows steps start or load. Checked even when the build recorded no list (a program
# run from its source folder, or a build made before the list existed).
REQUIRED_RELEASE_FILES = (
    "install.ps1",
    "VERSION",
    "lib/unknown-arguments.ps1",
    "lib/wsl-web.ps1",
    "lib/wsl-setup.ps1",
    "lib/wsl-facts.ps1",
    "lib/wsl-run.ps1",
    "lib/host-preflight.ps1",
)
# A path at or above this length gets the \\?\ prefix for file calls (Windows' usual limit is 260 with the name).
_LONG_PATH = 240
_LISTING_LIMIT = 100

# Causes (``cause`` of a Report): each has one sentence for the person, in ``explain``.
CAUSE_OK = "ok"
CAUSE_NOT_CARRIED = "not_carried"  # the program was built without the release scripts
CAUSE_FOLDER_GONE = (
    "folder_gone"  # the whole temporary folder of the program is not there
)
CAUSE_FILES_REMOVED = "files_removed"  # some files are missing, the folder is there
CAUSE_FILES_CHANGED = "files_changed"  # a file is there but not what the build recorded
CAUSE_UNREADABLE = "unreadable"  # Windows refused to let the program read its own files
CAUSE_COPY_FAILED = "copy_failed"  # the copy to the folder that outlives the program could not be written


# ── Paths ─────────────────────────────────────────────────────────────────────


def long_path_name(path: str) -> str:
    """The long form of a Windows path (``ADMINI~1`` -> ``Administrator``); the path itself elsewhere or when Windows
    cannot say (a part that does not exist yet)."""
    if sys.platform != "win32" or "~" not in path:
        return path
    try:
        import ctypes
        from ctypes import wintypes

        function = ctypes.windll.kernel32.GetLongPathNameW  # type: ignore[attr-defined]
        function.argtypes = [wintypes.LPCWSTR, wintypes.LPWSTR, wintypes.DWORD]
        function.restype = wintypes.DWORD
        size = function(path, None, 0)
        if size == 0:
            return path
        buffer = ctypes.create_unicode_buffer(size)
        if function(path, buffer, size) == 0:
            return path
        return buffer.value
    except (AttributeError, OSError, ValueError):
        return path


def normal_path(value: str | os.PathLike[str]) -> Path:
    """An absolute path in its long form. A relative TEMP or a short name never reaches the rest of the program."""
    text = os.path.abspath(os.fspath(value))
    if text.startswith("\\\\?\\"):
        text = text[4:]
    return Path(long_path_name(text))


def io_path(path: Path) -> str:
    """The string to give a file call: on Windows a long path gets the ``\\\\?\\`` prefix (no 260-character limit)."""
    text = os.fspath(path)
    if sys.platform != "win32" or len(text) < _LONG_PATH or text.startswith("\\\\"):
        return text
    return "\\\\?\\" + os.path.abspath(text)


def bundled_dir() -> Path:
    """The bundled folder of this run: in the program's temporary folder when frozen, beside the source otherwise."""
    if getattr(sys, "frozen", False):
        return (
            normal_path(getattr(sys, "_MEIPASS", os.path.dirname(sys.executable)))
            / "bundled"
        )
    return normal_path(Path(__file__).resolve().parent.parent / "bundled")


# ── The list the build recorded ───────────────────────────────────────────────


def sha256_of(path: Path) -> str:
    digest = hashlib.sha256()
    with open(io_path(path), "rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def build_manifest(release: Path, version: str) -> dict[str, object]:
    """The list of files of a release folder (called by bundle_windows_release.py when it builds)."""
    files: dict[str, str] = {}
    for path in sorted(release.rglob("*")):
        if path.is_file() and path.name != MANIFEST_NAME:
            files[path.relative_to(release).as_posix()] = sha256_of(path)
    return {"format": MANIFEST_FORMAT, "version": version, "files": files}


def read_manifest(release: Path) -> dict[str, str] | None:
    """{relative path: sha256} the build recorded, or None when there is no list (or it cannot be read)."""
    try:
        data = json.loads(
            Path(io_path(release / MANIFEST_NAME)).read_text(encoding="utf-8")
        )
    except (OSError, ValueError):
        return None
    if not isinstance(data, dict) or data.get("format") != MANIFEST_FORMAT:
        return None
    files = data.get("files")
    if not isinstance(files, dict) or not files:
        return None
    clean: dict[str, str] = {}
    for name, digest in files.items():
        parts = str(name).split("/")
        if not name or ".." in parts or str(name).startswith("/") or ":" in str(name):
            return None
        clean[str(name)] = str(digest)
    return clean


# ── Checking a folder ─────────────────────────────────────────────────────────


@dataclass
class FolderCheck:
    missing: list[str] = field(default_factory=list)
    changed: list[str] = field(default_factory=list)
    unreadable: list[str] = field(default_factory=list)

    @property
    def ok(self) -> bool:
        return not (self.missing or self.changed or self.unreadable)


def check_folder(folder: Path, expected: dict[str, str] | None) -> FolderCheck:
    """Whether every file of ``expected`` (or REQUIRED_RELEASE_FILES when there is no list) is in ``folder`` with its
    recorded SHA-256."""
    found = FolderCheck()
    names = list(expected) if expected else list(REQUIRED_RELEASE_FILES)
    for name in names:
        path = folder.joinpath(*name.split("/"))
        try:
            if not os.path.isfile(io_path(path)):
                found.missing.append(name)
                continue
            if expected and sha256_of(path) != expected[name]:
                found.changed.append(name)
        except PermissionError:
            found.unreadable.append(name)
        except OSError:
            found.missing.append(name)
    return found


# ── What is logged when something is wrong ───────────────────────────────────


def _elevated() -> bool | None:
    if sys.platform != "win32":
        geteuid = getattr(os, "geteuid", None)
        return (geteuid() == 0) if geteuid else None
    try:
        import ctypes

        return bool(ctypes.windll.shell32.IsUserAnAdmin())  # type: ignore[attr-defined]
    except (AttributeError, OSError):
        return None


def _names(folder: Path) -> str:
    try:
        entries = sorted(os.listdir(io_path(folder)))
    except FileNotFoundError:
        return "(not there)"
    except PermissionError:
        return "(access denied)"
    except OSError as exc:
        return f"({type(exc).__name__})"
    shown = entries[:_LISTING_LIMIT]
    more = f" and {len(entries) - len(shown)} more" if len(entries) > len(shown) else ""
    return (", ".join(shown) or "(empty)") + more


def facts(bundled: Path) -> dict[str, str]:
    """What support needs to see when the bundled files are not where they should be. Paths and names only."""
    try:
        cwd = os.getcwd()
    except OSError:
        cwd = "(unknown)"
    elevated = _elevated()
    return {
        "bundled": str(bundled),
        "meipass": str(getattr(sys, "_MEIPASS", "")),
        "executable": sys.executable,
        "frozen": str(bool(getattr(sys, "frozen", False))),
        "temp": os.environ.get("TEMP", ""),
        "tmp": os.environ.get("TMP", ""),
        "cwd": cwd,
        "elevated": "unknown" if elevated is None else ("yes" if elevated else "no"),
        "path_length": str(len(str(bundled / "release" / "lib" / "wsl-web.ps1"))),
        "listing_bundled": _names(bundled),
        "listing_release": _names(bundled / "release"),
        "listing_release_lib": _names(bundled / "release" / "lib"),
    }


def log_facts(reason: str, bundled: Path, extra: dict[str, str] | None = None) -> None:
    """One block in the installer log: the reason and every fact (paths and names, never content)."""
    lines = [f"Bundled files: {reason}"]
    for key, value in {**facts(bundled), **(extra or {})}.items():
        lines.append(f"  {key}: {value}")
    installer_log.write("\n".join(lines))


# ── The outcome of the start-up check, and what the person reads ──────────────


@dataclass
class Report:
    cause: str
    staged: Path | None = None
    missing: list[str] = field(default_factory=list)
    changed: list[str] = field(default_factory=list)
    detail: str = ""

    @property
    def ok(self) -> bool:
        return self.cause == CAUSE_OK and self.staged is not None


ZIP_ROUTE = (
    f"You can also install without this program: download the {brand.name()} release zip, unpack it, open Windows "
    "PowerShell as administrator in that folder and run .\\install.ps1."
)


def explain(report: Report) -> str:
    """One calm sentence or two: what happened and the exact next step."""
    first = (report.missing or report.changed or ["lib/wsl-web.ps1"])[0].replace(
        "/", "\\"
    )
    temp = os.environ.get("TEMP", "") or "the temporary folder"
    if report.cause == CAUSE_NOT_CARRIED:
        text = (
            "This copy of the installer does not include the Windows setup scripts, so it cannot prepare this "
            f"computer. Download the installer again from the {brand.name()} download page and start the new copy."
        )
    elif report.cause == CAUSE_FOLDER_GONE:
        text = (
            f"The installer's temporary files in {temp} were removed while it was open (a cleanup program, or "
            "Windows signing out a remote session, can do this). Close the installer and start it again."
        )
    elif report.cause == CAUSE_FILES_REMOVED:
        count = len(report.missing)
        what = (
            f"One of the installer's setup scripts ({first}) was"
            if count == 1
            else f"{count} of the installer's setup scripts (for example {first}) were"
        )
        text = (
            f"{what} removed from its temporary folder in {temp} after it started. This is usually security "
            "software. Open Windows Security > Virus & threat protection > Protection history (or your security "
            f"program's log) to see what was removed, allow the {brand.name()} installer there, then start the installer "
            "again."
        )
    elif report.cause == CAUSE_FILES_CHANGED:
        text = (
            f"Some of the installer's setup scripts (for example {first}) were changed after it started, so they are "
            "not run. Close the installer and start it again; if this happens again, security software on this "
            f"computer is changing them: allow the {brand.name()} installer there."
        )
    elif report.cause == CAUSE_UNREADABLE:
        text = (
            f"Windows did not let the installer read its own setup scripts in {temp}. Start the installer from your "
            "own account by double-clicking it (not with 'Run as different user'), then try again."
        )
    elif report.cause == CAUSE_COPY_FAILED:
        where = (
            str(report.staged.parent)
            if report.staged is not None
            else "%LOCALAPPDATA%\\ErezAgent\\setup"
        )
        text = (
            f"The installer could not copy its setup scripts to {where}. Make sure drive "
            f"{Path(where).anchor or 'C:'} has free space and that this folder can be written by your account, then "
            "start the installer again."
        )
    else:
        return ""
    return f"{text} {ZIP_ROUTE} The installer log ({installer_log.current_path()}) has the details for support."


# ── Staging ───────────────────────────────────────────────────────────────────


def _release_version(folder: Path) -> str:
    for candidate in (folder / "VERSION", folder / "installer" / "VERSION"):
        try:
            return Path(io_path(candidate)).read_text(encoding="utf-8").strip()
        except OSError:
            continue
    return ""


def setup_root() -> Path:
    base = os.environ.get("LOCALAPPDATA") or str(Path.home() / "AppData" / "Local")
    return normal_path(base) / "ErezAgent" / "setup"


def _copy_tree(source: Path, target: Path) -> None:
    """Copy a folder with long-path-safe calls. A new folder is written beside ``target`` and then put in place; an
    existing one (the preparation may have written its own files there) is completed file by file, keeping what it
    holds besides the release's files."""
    if os.path.isdir(io_path(target)):
        try:
            os.remove(io_path(target / STAGED_MARK))
        except FileNotFoundError:
            pass
        shutil.copytree(io_path(source), io_path(target), dirs_exist_ok=True)
        return
    temporary = target.with_name(target.name + f".partial-{os.getpid()}")
    if os.path.exists(io_path(temporary)):
        shutil.rmtree(io_path(temporary), ignore_errors=True)
    os.makedirs(io_path(target.parent), exist_ok=True)
    shutil.copytree(io_path(source), io_path(temporary))
    os.replace(io_path(temporary), io_path(target))


def _copy_file(source: Path, target: Path) -> None:
    os.makedirs(io_path(target.parent), exist_ok=True)
    temporary = target.with_name(target.name + f".partial-{os.getpid()}")
    shutil.copyfile(io_path(source), io_path(temporary))
    os.replace(io_path(temporary), io_path(target))


def place_brand(target: Path) -> None:
    """Put the brand.env found beside this program (brand.py) into the checked copy of the release scripts, where
    lib\\brand.ps1 finds it (the folder above lib). Best effort: without it the scripts show the default name. The file
    is not one the build recorded, so the check of the copy does not look at it."""
    source = brand.source_file()
    if not source:
        return
    destination = target / brand.FILE_NAME
    try:
        if os.path.normcase(os.path.abspath(source)) == os.path.normcase(
            os.path.abspath(destination)
        ):
            return
        _copy_file(Path(source), destination)
    except OSError as exc:
        installer_log.write(
            f"brand.env could not be copied to {target} ({type(exc).__name__})."
        )


class Stager:
    """Checks the bundled files once and keeps a checked copy that outlives the program's temporary folder."""

    def __init__(self, bundled: Path | None = None) -> None:
        self.bundled = bundled if bundled is not None else bundled_dir()
        self._lock = threading.Lock()
        self._manifest: dict[str, str] | None = None
        self._manifest_read = False
        self._version = ""
        self._report: Report | None = None

    @property
    def release(self) -> Path:
        return self.bundled / "release"

    @property
    def linux(self) -> Path:
        return self.bundled / "linux"

    def _load(self) -> None:
        """Read the list and the version while the bundled folder is there (kept in memory for later checks)."""
        if self._manifest_read:
            return
        self._manifest = read_manifest(self.release)
        self._version = _release_version(self.release)
        self._manifest_read = True

    def target(self) -> Path:
        return setup_root() / (self._version or "current")

    def linux_target(self) -> Path:
        return setup_root() / f"linux-{self._version or 'current'}"

    def _staged_ok(self, target: Path) -> bool:
        if not os.path.isfile(io_path(target / STAGED_MARK)):
            return False
        return check_folder(target, self._manifest).ok

    def _bundle_problem(self, found: FolderCheck) -> str:
        if not os.path.isdir(io_path(self.bundled)):
            # The program's whole temporary folder is gone (from source: nothing was bundled).
            return (
                CAUSE_FOLDER_GONE
                if getattr(sys, "frozen", False)
                else CAUSE_NOT_CARRIED
            )
        if not os.path.isdir(io_path(self.release)):
            # The rest of what the program carries is there, the release folder never was: a build without it.
            return CAUSE_NOT_CARRIED
        if found.unreadable:
            return CAUSE_UNREADABLE
        if found.missing:
            return CAUSE_FILES_REMOVED
        return CAUSE_FILES_CHANGED

    def ensure(self) -> Report:
        """The checked copy of the release scripts; a Report with the cause when there is none."""
        with self._lock:
            if (
                self._report is not None
                and self._report.ok
                and self._report.staged is not None
            ):
                if self._staged_ok(self._report.staged):
                    return self._report
            self._report = self._ensure()
            return self._report

    def _ensure(self) -> Report:
        self._load()
        target = self.target()
        if self._staged_ok(target):
            self._stage_linux()
            place_brand(target)
            return Report(CAUSE_OK, staged=target)
        found = check_folder(self.release, self._manifest)
        if not found.ok:
            cause = self._bundle_problem(found)
            report = Report(
                cause, missing=found.missing + found.unreadable, changed=found.changed
            )
            log_facts(
                f"the release scripts cannot be used ({cause})",
                self.bundled,
                {
                    "list_recorded": "yes" if self._manifest else "no",
                    "missing": ", ".join(found.missing[:20]) or "-",
                    "changed": ", ".join(found.changed[:20]) or "-",
                    "unreadable": ", ".join(found.unreadable[:20]) or "-",
                    "staged": str(target),
                },
            )
            return report
        try:
            _copy_tree(self.release, target)
            if not check_folder(target, self._manifest).ok:
                raise OSError("the copy differs from the bundled files")
            Path(io_path(target / STAGED_MARK)).write_text(
                self._version or "current", encoding="utf-8"
            )
        except OSError as exc:
            log_facts(
                "the release scripts could not be copied",
                self.bundled,
                {"staged": str(target), "error": f"{type(exc).__name__}: {exc}"},
            )
            return Report(CAUSE_COPY_FAILED, staged=target, detail=type(exc).__name__)
        self._stage_linux()
        place_brand(target)
        installer_log.write(f"The release scripts were checked and copied to {target}.")
        return Report(CAUSE_OK, staged=target)

    def _stage_linux(self) -> None:
        """Copy the Linux installer beside the release scripts (best effort: the bundled one is used otherwise)."""
        source = self._bundled_linux()
        if source is None:
            return
        target = self.linux_target() / source.name
        try:
            if os.path.isfile(io_path(target)) and os.path.getsize(
                io_path(target)
            ) == os.path.getsize(io_path(source)):
                return
            _copy_file(source, target)
        except OSError as exc:
            installer_log.write(
                f"The installer for WSL could not be copied to {target} ({type(exc).__name__}); the bundled copy is used."
            )

    def _bundled_linux(self) -> Path | None:
        try:
            found = sorted(
                self.linux / name
                for name in os.listdir(io_path(self.linux))
                if os.path.isfile(io_path(self.linux / name))
            )
        except OSError:
            return None
        preferred = [p for p in found if p.name.endswith("-linux")]
        return (preferred or found or [None])[0]

    def linux_installer(self) -> Path | None:
        """The Linux installer: the staged copy when it is there, else the bundled one."""
        self._load()
        source = self._bundled_linux()
        staged_folder = self.linux_target()
        try:
            staged = sorted(
                staged_folder / name
                for name in os.listdir(io_path(staged_folder))
                if name.endswith("-linux") and ".partial-" not in name
            )
        except OSError:
            staged = []
        if source is not None and (staged_folder / source.name) in staged:
            return staged_folder / source.name
        return source or (staged[0] if staged else None)

    def health(self) -> dict[str, object]:
        report = self._report
        return {
            "checked": report is not None,
            "ok": bool(report and report.ok),
            "cause": report.cause if report else "",
            "list_recorded": bool(self._manifest),
            "bundled": str(self.bundled),
            "staged": str(report.staged) if report and report.staged else "",
        }


_STAGER: Stager | None = None
_STAGER_LOCK = threading.Lock()


def stager() -> Stager:
    global _STAGER
    with _STAGER_LOCK:
        if _STAGER is None:
            _STAGER = Stager()
        return _STAGER


def reset(bundled: Path | None = None) -> Stager:
    """A new Stager (tests, and a bundled folder given explicitly)."""
    global _STAGER
    with _STAGER_LOCK:
        _STAGER = Stager(bundled)
        return _STAGER


def prepare_at_start() -> Report | None:
    """At start of the Windows program: check the bundled files and make the copy while they are certainly there.
    Never raises; the outcome is in the log and in the page."""
    if sys.platform != "win32" or not getattr(sys, "frozen", False):
        return None
    try:
        report = stager().ensure()
    except Exception as exc:  # noqa: BLE001 -- the start of the program never fails because of this check
        installer_log.write(
            f"Checking the bundled files failed: {type(exc).__name__}: {exc}"
        )
        return None
    if not report.ok:
        installer_log.write(f"Start-up check: {explain(report)}")
    return report


def check_now() -> dict[str, object]:
    """The installer-health view: on the Windows program the check runs again (a file removed since the last check
    is found, and copied again while the program carries it); elsewhere nothing is checked."""
    if sys.platform == "win32" and getattr(sys, "frozen", False):
        try:
            stager().ensure()
        except Exception as exc:  # noqa: BLE001 -- a health answer never fails because of this check
            installer_log.write(
                f"Checking the bundled files failed: {type(exc).__name__}: {exc}"
            )
    return stager().health()
