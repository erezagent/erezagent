"""Upgrade mode of the web installer.

An installation made with the web installer has no upgrade script in its folder, and the
VERSION file only records what the last upgrade wrote. This module lets the wizard
  * detect an installation in a folder and say which version really runs there (the running
    API first, then .env, then the VERSION file), and
  * upgrade it with the release's own upgrade script (backup, migrations, rollback and the
    check that every core service runs the new version all live in that script), fetching the
    script from the signed release download when the folder has none.

There is one upgrade path: this module never reimplements a step of it.

What protects the downloaded release: by default the archive comes from the signed release download
(downloads.erezagent.com/releases/<version>/): its manifest is believed only when the founder's signature holds under
a release key this installer carries, and the archive must have the SHA-256 the manifest lists (release_signature.py;
the same check as the installer scripts' self-update). A file given with EREZAGENT_DEPLOY_ARCHIVE, an address given
with EREZAGENT_DEPLOY_ARCHIVE_URL and the token route (vendor use) are not checked against a signature: whoever sets
them chooses the archive. In every case the address must be https (also after redirects) and the certificate is
verified; the archive has a size cap, a file-count cap and a cap per file; an entry that leaves the folder, a link, a
device or a name with a drive letter is refused; only the installer's own files are read from it; its
``installer/VERSION`` must equal the requested version, before and after the files are written. The upgrade script then runs
with ``-ExecutionPolicy Bypass`` on Windows for that one process only (the script is a file this installer has
just written; a machine policy that forbids it still applies).

An upgrade that was interrupted (install-state/upgrade-in-progress.json, upgrade_marker.py) is shown as
"interrupted"; the owner chooses to finish it or roll it back, and the release's script does that
(upgrade.ps1 -ContinueUpgrade | -RollbackUpgrade, upgrade.sh --continue-upgrade | --rollback-upgrade).
"""

from __future__ import annotations

import asyncio
import atexit
import hashlib
import io
import json
import os
import platform
import re
import shutil
import signal
import stat
import tarfile
import tempfile
import time
import zipfile
from collections.abc import AsyncGenerator
from datetime import datetime, timezone
from pathlib import Path, PurePosixPath

import httpx
import installer_log
import release_signature
import upgrade_marker
from fastapi import APIRouter, HTTPException
from fastapi.responses import StreamingResponse
from pydantic import BaseModel

from wizard import BUNDLED_MANIFEST_PATH, resolve_install_dir
import brand

router = APIRouter()

DEPLOY_REPO = "erezrozenbaum/ErezAgent-Deploy"
_SEMVER = re.compile(r"^[0-9]+\.[0-9]+\.[0-9]+$")
# Files of a release that belong to the installer (never .env, overrides, data or backups).
_RELEASE_DIRS = ("installer", "lib")
_RELEASE_FILES = ("docker-compose.yml", "install.sh", "install.ps1")
_MAX_ARCHIVE_BYTES = 200 * 1024 * 1024
# What the files of an archive may add up to once unpacked.
_MAX_UNPACKED_BYTES = 1024 * 1024 * 1024
# A release of the installer is a few thousand small files; more than this is not a release.
_MAX_ARCHIVE_FILES = 20000
_MAX_FILE_BYTES = 100 * 1024 * 1024
# An upgrade that has not finished after this long is stopped (a stalled pull or compose call).
_RUN_TIMEOUT_SECONDS = 2 * 60 * 60


class UpgradeRequest(BaseModel):
    install_dir: str
    # Continue although the free-disk check says there is not enough room.
    force: bool = False
    # Upgrade without the pre-upgrade backup (only when the operator chose it).
    skip_backup: bool = False
    # For an interrupted upgrade only: "continue" (finish it) or "rollback" (go back to the version that ran before).
    interrupted_upgrade: str = ""


def _semver_tuple(value: str) -> tuple[int, int, int] | None:
    if not _SEMVER.match(value or ""):
        return None
    a, b, c = (int(part) for part in value.split("."))
    return (a, b, c)


def installer_version() -> str:
    """The version this installer carries (the bundled images manifest names it)."""
    try:
        data = json.loads(BUNDLED_MANIFEST_PATH.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return ""
    version = str(data.get("version", "")) if isinstance(data, dict) else ""
    return version if _SEMVER.match(version) else ""


def _env_value(text: str, key: str) -> str:
    match = re.search(rf"(?m)^{re.escape(key)}=(.*)$", text)
    return match.group(1).strip().strip("\"'") if match else ""


def _api_reported_version(port: str) -> str:
    """The version the running API reports in /api/health ("" when it does not answer)."""
    try:
        reply = httpx.get(f"http://localhost:{port}/api/health", timeout=4.0)
        version = str(reply.json().get("version", ""))
    except (httpx.HTTPError, ValueError, AttributeError):
        return ""
    return version if _SEMVER.match(version) else ""


def _scripts_present(install_dir: Path) -> bool:
    return any(
        (install_dir / "installer" / name).is_file()
        for name in ("upgrade.sh", "upgrade.ps1")
    )


def detect(install_dir: Path) -> dict[str, object]:
    """What is installed in this folder, and whether it needs an upgrade."""
    target = installer_version()
    env_path = install_dir / ".env"
    found = env_path.is_file() and (install_dir / "docker-compose.yml").is_file()
    result: dict[str, object] = {
        "found": found,
        "install_dir": str(install_dir),
        "target_version": target,
        "installed_version": "",
        "running_version": "",
        "env_version": "",
        "recorded_version": "",
        "scripts_present": _scripts_present(install_dir),
        "state": "none",
        "message": "",
        "interrupted_from": "",
        "interrupted_to": "",
    }
    if not found:
        return result
    marker = upgrade_marker.read(install_dir)
    if marker is not None:
        result["state"] = "interrupted"
        result["message"] = upgrade_marker.summary(marker)
        if not marker.get("invalid"):
            result["interrupted_from"] = (
                str(marker["from_version"])
                if upgrade_marker.can_roll_back(marker)
                else ""
            )
            result["interrupted_to"] = str(marker["to_version"])
        return result
    try:
        env_text = env_path.read_text(encoding="utf-8")
    except OSError as exc:
        result["state"] = "unreadable"
        result["message"] = f"The .env in this folder cannot be read: {exc}"
        return result
    port = _env_value(env_text, "API_PORT")
    running = _api_reported_version(port if port.isdigit() else "8000")
    env_version = _env_value(env_text, "EREZAGENT_VERSION")
    version_file = install_dir / "VERSION"
    try:
        recorded = (
            version_file.read_text(encoding="utf-8").strip()
            if version_file.is_file()
            else ""
        )
    except OSError:
        recorded = ""
    installed = next(
        (v for v in (running, env_version, recorded) if _SEMVER.match(v)), ""
    )
    result.update(
        running_version=running,
        env_version=env_version,
        recorded_version=recorded,
        installed_version=installed,
    )
    have, want = _semver_tuple(installed), _semver_tuple(target)
    if have is None or want is None:
        result["state"] = "unknown"
        result["message"] = (
            "The installed version could not be read, so the upgrade cannot be planned from here."
        )
    elif have < want:
        result["state"] = "upgrade"
        result["message"] = f"v{installed} is installed and v{target} is available."
    elif have > want:
        result["state"] = "newer"
        result["message"] = (
            f"v{installed} is installed, newer than the v{target} this installer carries."
        )
    elif running and (env_version != target or recorded != target):
        result["state"] = "repair"
        result["message"] = (
            "The running API reports the current version, but the settings that start it do not agree; the upgrade makes them consistent."
        )
    elif not running and (env_version != target or recorded != target):
        result["state"] = "repair"
        result["message"] = (
            "The services are not running and the recorded version differs from the one in .env; the upgrade checks and starts them."
        )
    else:
        result["state"] = "current"
        result["message"] = (
            f"v{installed} is installed, the version this installer carries."
        )
    return result


# ── Fetching the release's installer files ───────────────────────────────────────


def _safe_members(names: list[str]) -> list[str]:
    """Refuse an archive that tries to leave its folder (absolute names or "..") or has an unusable name."""
    if len(names) > _MAX_ARCHIVE_FILES:
        raise ValueError("the archive holds more files than a release does")
    for name in names:
        path = PurePosixPath(name.replace("\\", "/"))
        if (
            "\x00" in name
            or path.is_absolute()
            or ".." in path.parts
            or re.match(r"^[A-Za-z]:", name)
        ):
            raise ValueError(f"the archive holds an unsafe path: {name}")
    return names


def _is_release_file(name: str) -> bool:
    """True for a file the installer takes from a release (in an installer or lib folder, or one of the named
    files), at any depth below the archive's top folder. Everything else in the archive is never read."""
    parts = PurePosixPath(name.replace("\\", "/")).parts
    return any(part in _RELEASE_DIRS for part in parts[:-1]) or (
        bool(parts) and parts[-1] in _RELEASE_FILES
    )


def _read_archive(blob: bytes) -> dict[str, bytes]:
    """The installer's files of a zip or tar.gz archive as {path: bytes} (directories skipped, links refused)."""
    files: dict[str, bytes] = {}
    if blob[:2] == b"PK":
        with zipfile.ZipFile(io.BytesIO(blob)) as archive:
            _safe_members(archive.namelist())
            if sum(i.file_size for i in archive.infolist()) > _MAX_UNPACKED_BYTES:
                raise ValueError("the archive unpacks to more than expected")
            for info in archive.infolist():
                # The file type bits (when the archive records any): only regular files and folders are taken.
                kind = stat.S_IFMT(info.external_attr >> 16)
                if kind and kind not in (stat.S_IFREG, stat.S_IFDIR):
                    raise ValueError(
                        f"the archive holds a link or special file: {info.filename}"
                    )
                name = info.filename.replace("\\", "/")
                if info.is_dir() or not _is_release_file(name):
                    continue
                if info.file_size > _MAX_FILE_BYTES:
                    raise ValueError(
                        f"the archive holds a file that is too large: {name}"
                    )
                files[name] = archive.read(info)
    else:
        with tarfile.open(fileobj=io.BytesIO(blob), mode="r:*") as archive:
            members = archive.getmembers()
            _safe_members([m.name for m in members])
            if sum(m.size for m in members if m.isfile()) > _MAX_UNPACKED_BYTES:
                raise ValueError("the archive unpacks to more than expected")
            for member in members:
                if (
                    member.issym()
                    or member.islnk()
                    or member.isdev()
                    or member.isfifo()
                ):
                    raise ValueError(
                        f"the archive holds a link or special file: {member.name}"
                    )
                if not member.isfile() or not _is_release_file(member.name):
                    continue
                if member.size > _MAX_FILE_BYTES:
                    raise ValueError(
                        f"the archive holds a file that is too large: {member.name}"
                    )
                extracted = archive.extractfile(member)
                if extracted is not None:
                    files[member.name] = extracted.read()
    return files


def _http_download(url: str, headers: dict[str, str], limit: int) -> bytes:
    """GET ``url`` over https only (also after redirects), at most ``limit`` bytes. Raises httpx.HTTPError or
    ValueError."""
    with httpx.stream(
        "GET", url, headers=headers, timeout=180.0, follow_redirects=True
    ) as reply:
        reply.raise_for_status()
        hops = [*getattr(reply, "history", []), reply]
        if any(hop.url.scheme != "https" for hop in hops):
            raise ValueError(
                "the download was redirected to an address that is not https"
            )
        reply_headers = getattr(reply, "headers", None)
        declared = (
            reply_headers.get("content-length", "") if reply_headers is not None else ""
        )
        if declared.isdigit() and int(declared) > limit:
            raise ValueError("the downloaded file is larger than expected")
        chunks: list[bytes] = []
        size = 0
        for chunk in reply.iter_bytes():
            size += len(chunk)
            if size > limit:
                raise ValueError("the downloaded file is larger than expected")
            chunks.append(chunk)
    return b"".join(chunks)


def _failure(exc: httpx.HTTPError) -> str:
    # Only the status code (or the kind of failure) is shown: the text of the exception can carry the address a
    # redirect led to, and that address can hold a short-lived download key.
    status = getattr(getattr(exc, "response", None), "status_code", None)
    return f"HTTP {status}" if status else type(exc).__name__


def _download_release(version: str) -> bytes:
    """The release archive of ``version``. In this order: EREZAGENT_DEPLOY_ARCHIVE (a file on this computer),
    EREZAGENT_DEPLOY_ARCHIVE_URL (an https address you host), EREZAGENT_DEPLOY_TOKEN (vendor use: the tagged release
    through the GitHub API), and by default the signed release download: the manifest the founder signed is read from
    downloads.erezagent.com, believed only when its signature holds under a release key this installer carries
    (release_signature.py, checked with OpenSSL 3), and the archive must have the SHA-256 it lists."""
    local = os.environ.get("EREZAGENT_DEPLOY_ARCHIVE")
    if local:
        path = Path(local)
        if not path.is_file():
            raise ValueError(
                f"EREZAGENT_DEPLOY_ARCHIVE names a file that does not exist: {local}"
            )
        if path.stat().st_size > _MAX_ARCHIVE_BYTES:
            raise ValueError("the archive is larger than expected")
        return path.read_bytes()
    token = os.environ.get("EREZAGENT_DEPLOY_TOKEN", "")
    mirror = os.environ.get("EREZAGENT_DEPLOY_ARCHIVE_URL", "")
    headers = {"User-Agent": "erezagent-installer"}
    expected = ""
    if mirror:
        if not mirror.startswith("https://"):
            raise ValueError("EREZAGENT_DEPLOY_ARCHIVE_URL must be an https address")
        url = mirror
    elif token:
        # A repository that is not public: the GitHub API serves the tagged release to a token.
        url = f"https://api.github.com/repos/{DEPLOY_REPO}/zipball/v{version}"
        headers["Authorization"] = f"Bearer {token}"
        headers["Accept"] = "application/vnd.github+json"
    else:
        where = release_signature.manifest_url(version)
        try:
            raw = _http_download(
                where,
                {"User-Agent": "erezagent-installer"},
                release_signature.MAX_MANIFEST_BYTES,
            )
        except httpx.HTTPError as exc:
            raise ValueError(
                f"the signed release manifest could not be downloaded from {where} ({_failure(exc)}); "
                f"{release_signature.offline_hint(version)}."
            ) from None
        try:
            url, expected = release_signature.archive_source(raw, version)
        except release_signature.SignedReleaseError as exc:
            raise ValueError(f"{exc}.") from None
    try:
        blob = _http_download(url, headers, _MAX_ARCHIVE_BYTES)
    except httpx.HTTPError as exc:
        hint = (
            f" {release_signature.offline_hint(version).capitalize()}."
            if not token and not mirror
            else ""
        )
        raise ValueError(
            f"the release could not be downloaded from {url} ({_failure(exc)}).{hint}"
        ) from None
    if expected and hashlib.sha256(blob).hexdigest() != expected:
        raise ValueError(
            "the downloaded archive does not match the signed release manifest. "
            f"{release_signature.offline_hint(version).capitalize()}."
        )
    return blob


def fetch_release_files(install_dir: Path, version: str) -> list[str]:
    """Put the release's installer files into the install folder.

    Replaced files are copied to installer.backup-<UTC time> first; .env, overrides, backups,
    licences and data are never touched. Raises ValueError with a message for the operator.
    """
    try:
        files = _read_archive(_download_release(version))
    except (zipfile.BadZipFile, tarfile.TarError, OSError) as exc:
        raise ValueError(
            f"the downloaded file is not a readable release archive ({exc})"
        ) from exc
    candidates = [
        n for n in files if n == "installer/VERSION" or n.endswith("/installer/VERSION")
    ]
    marker = min(candidates, key=len) if candidates else None
    if marker is None:
        raise ValueError(
            f"the download is not a release of {brand.name()} (installer/VERSION is missing)"
        )
    found = files[marker].decode("utf-8", errors="replace").strip()
    if found != version:
        raise ValueError(f"the download is v{found}, not v{version}")
    prefix = marker[: -len("installer/VERSION")]
    if not any(
        f"{prefix}installer/{name}" in files for name in ("upgrade.sh", "upgrade.ps1")
    ):
        raise ValueError(
            "the download does not contain the release's upgrade script (installer/upgrade.sh or upgrade.ps1)"
        )

    stamp = datetime.now(timezone.utc).strftime("%Y%m%d%H%M%S")
    backup = install_dir / f"installer.backup-{stamp}"
    backup.mkdir(parents=True, exist_ok=True)
    for name in (*_RELEASE_DIRS, *_RELEASE_FILES):
        existing = install_dir / name
        if existing.is_dir():
            shutil.copytree(existing, backup / name, dirs_exist_ok=True)
        elif existing.is_file():
            shutil.copy2(existing, backup / name)

    # installer/VERSION is what says "these scripts are current", so it is written last: a write
    # that fails part-way leaves a folder that is refreshed again next time, never a mixed one
    # that claims to be current.
    wanted = [
        (name[len(prefix) :], data)
        for name, data in files.items()
        if name.startswith(prefix)
        and name[len(prefix) :].split("/", 1)[0] in (*_RELEASE_DIRS, *_RELEASE_FILES)
    ]
    wanted.sort(key=lambda item: item[0] == "installer/VERSION")
    written = 0
    temporary: Path | None = None
    try:
        for relative, data in wanted:
            destination = install_dir / relative
            destination.parent.mkdir(parents=True, exist_ok=True)
            temporary = destination.with_name(destination.name + ".upgrade-tmp")
            temporary.write_bytes(data)
            if relative.endswith(".sh"):
                temporary.chmod(
                    temporary.stat().st_mode
                    | stat.S_IXUSR
                    | stat.S_IXGRP
                    | stat.S_IXOTH
                )
            os.replace(temporary, destination)
            temporary = None
            written += 1
    except OSError as exc:
        if temporary is not None:
            temporary.unlink(missing_ok=True)
        raise ValueError(
            f"a file could not be written ({exc}); the original files are kept in {backup}"
        ) from exc
    try:
        written_version = (
            (install_dir / "installer" / "VERSION").read_text(encoding="utf-8").strip()
        )
    except OSError:
        written_version = ""
    if written_version != version:
        raise ValueError(
            f"the installer files written to {install_dir} do not report v{version}; the original files are kept "
            f"in {backup}"
        )
    return [
        f"Installer files of v{version} written to {install_dir} ({written} files).",
        f"The files they replaced are kept in {backup}.",
    ]


# ── Running the upgrade ──────────────────────────────────────────────────────────


def _script_command(
    install_dir: Path, version: str, req: UpgradeRequest, fetched: bool
) -> list[str]:
    """The release's own upgrade script, run from the install folder."""
    if platform.system() == "Windows":
        shell = shutil.which("pwsh") or shutil.which("powershell") or "powershell"
        script = str(install_dir / "installer" / "upgrade.ps1")
        command = [
            shell,
            "-NoProfile",
            "-NonInteractive",
            "-ExecutionPolicy",
            "Bypass",
            "-File",
            script,
            version,
        ]
        if fetched:
            command.append("-SkipSelfUpdate")
        if req.skip_backup:
            command.append("-SkipBackup")
        if req.force:
            command.append("-Force")
        if req.interrupted_upgrade == "continue":
            command.append("-ContinueUpgrade")
        elif req.interrupted_upgrade == "rollback":
            command.append("-RollbackUpgrade")
        return command
    command = ["bash", str(install_dir / "installer" / "upgrade.sh"), version]
    if fetched:
        command.append("--skip-self-update")
    if req.skip_backup:
        command.append("--skip-backup")
    if req.force:
        command.append("--force")
    if req.interrupted_upgrade == "continue":
        command.append("--continue-upgrade")
    elif req.interrupted_upgrade == "rollback":
        command.append("--rollback-upgrade")
    return command


# One upgrade at a time, and it belongs to the installer process, not to the browser tab
# that started it: closing or reloading the page never stops a half-finished upgrade. The run
# writes its messages to a log file; every connected page reads that file from the start, so a
# page that comes back attaches to the run in progress instead of starting a second one.
_ANSI = re.compile(r"\x1b\[[0-9;?]*[ -/]*[@-~]")


class _Run:
    def __init__(self, install_dir: Path, log_path: Path) -> None:
        self.install_dir = install_dir
        self.log_path = log_path
        self.finished = False
        installer_log.attach_install_dir(install_dir)

    def say(self, text: str) -> None:
        with self.log_path.open("a", encoding="utf-8") as handle:
            handle.write(text.rstrip("\n") + "\n")


_ACTIVE: _Run | None = None


@atexit.register
def _remove_last_log() -> None:
    if _ACTIVE is not None:
        _ACTIVE.log_path.unlink(missing_ok=True)


def _clean(line: str) -> str:
    return _ANSI.sub("", line).rstrip()


def _stale_scripts(install_dir: Path, target: str, script_name: str) -> bool:
    """True when the folder has no upgrade script or one older than the release being installed.

    An older script does not know the steps added since (an installation upgraded by an
    old script can report success and still run old images), so it is replaced first.
    """
    if not (install_dir / "installer" / script_name).is_file():
        return True
    version_file = install_dir / "installer" / "VERSION"
    try:
        have = _semver_tuple(version_file.read_text(encoding="utf-8").strip())
    except OSError:
        return True
    want = _semver_tuple(target)
    return have is None or want is None or have < want


# Where the release's script records the database copy it writes itself when the Backup Center does not accept its
# backup request (an installation with more than one workspace and no recovery key): in progress, and after success.
_DUMP_NOTES = (".upgrade_dump_file", ".last_upgrade_dump_file")


def _database_copy_line(install_dir: Path, started: float) -> str:
    """The database copy the script wrote in this run, as one closing sentence, or "" when it wrote none.

    A record left by an earlier upgrade is not this run's copy and is not named. An installation that runs inside
    WSL keeps the record inside the distribution, so nothing is found here; the script's own lines above name it.
    """
    for name in _DUMP_NOTES:
        note = install_dir / name
        try:
            if note.stat().st_mtime < started:
                continue
            lines = note.read_text(encoding="utf-8").strip().splitlines()
        except OSError:
            continue
        if lines and lines[0].strip():
            return (
                f"The database copy taken before the upgrade is kept in {lines[0].strip()}. "
                "Keep it until you have checked the upgraded installation."
            )
    return ""


def _stop(process: asyncio.subprocess.Process, *, force: bool = False) -> None:
    """End the upgrade script and everything it started (it runs in its own process group)."""
    try:
        if platform.system() == "Windows":
            process.kill() if force else process.terminate()
        else:
            os.killpg(process.pid, signal.SIGKILL if force else signal.SIGTERM)
    except (ProcessLookupError, PermissionError):
        pass


async def _execute(run: _Run, req: UpgradeRequest) -> None:
    """The whole upgrade; every outcome ends with one DONE or ERROR line in the log."""
    install_dir = run.install_dir
    state = await asyncio.to_thread(detect, install_dir)
    target = str(state["target_version"])
    if not state["found"]:
        run.say(
            f"ERROR: There is no {brand.name()} installation (.env and docker-compose.yml) in this folder."
        )
        return
    if not target:
        run.say(
            "ERROR: This installer does not know which version it carries, so it cannot upgrade. Download the installer again."
        )
        return
    if state["state"] in ("newer", "current"):
        run.say(f"{state['message']} Nothing to upgrade.")
        run.say("DONE")
        return
    if state["state"] == "interrupted":
        if (
            req.interrupted_upgrade not in ("continue", "rollback")
            or not state["interrupted_to"]
        ):
            run.say(
                f"ERROR: {state['message']} Choose whether to finish the upgrade or roll it back."
            )
            return
        if req.interrupted_upgrade == "continue":
            target = str(state["interrupted_to"])
            run.say(f"Finishing the interrupted upgrade to v{target}...")
        elif not state["interrupted_from"]:
            run.say(
                "ERROR: The version that ran before the upgrade was not recorded, so an automatic rollback is not "
                "possible. Nothing was changed. Run the release's rollback script with the version you ran before."
            )
            return
        else:
            run.say(
                f"Rolling back the interrupted upgrade to v{state['interrupted_from']}..."
            )

    script_name = "upgrade.ps1" if platform.system() == "Windows" else "upgrade.sh"
    fetched = False
    if await asyncio.to_thread(_stale_scripts, install_dir, target, script_name):
        run.say(
            f"The upgrade script in this folder is missing or older than v{target}. Fetching the v{target} installer files..."
        )
        try:
            for line in await asyncio.to_thread(
                fetch_release_files, install_dir, target
            ):
                run.say(line)
        except (ValueError, OSError) as exc:
            run.say(
                f"ERROR: The installer files could not be fetched: {exc}. Download "
                f"ErezAgent-Deploy v{target}, copy its installer and lib folders and "
                "docker-compose.yml into this folder (keep .env), then run the upgrade script."
            )
            return
        fetched = True

    command = _script_command(install_dir, target, req, fetched)
    if state["state"] != "interrupted":
        run.say(
            f"Running the upgrade script: v{state['installed_version']} -> v{target}"
        )
    started = time.time() - 2
    detach: dict[str, object] = {}
    if platform.system() == "Windows":
        detach["creationflags"] = 0x00000200  # CREATE_NEW_PROCESS_GROUP
    else:
        detach["start_new_session"] = True
    try:
        with run.log_path.open("ab") as sink:
            process = await asyncio.create_subprocess_exec(
                *command,
                stdin=asyncio.subprocess.DEVNULL,
                stdout=sink,
                stderr=asyncio.subprocess.STDOUT,
                cwd=str(install_dir),
                **detach,
            )
            try:
                code = await asyncio.wait_for(process.wait(), _RUN_TIMEOUT_SECONDS)
            except asyncio.TimeoutError:
                _stop(process)
                try:
                    await asyncio.wait_for(process.wait(), 30)
                except asyncio.TimeoutError:
                    _stop(process, force=True)
                    await process.wait()
                run.say(
                    "ERROR: The upgrade did not finish in time and was stopped. Check "
                    "`docker compose ps` in the install folder before starting it again."
                )
                return
    except OSError as exc:
        run.say(f"ERROR: The upgrade script could not be started: {exc}")
        return
    copy_line = await asyncio.to_thread(_database_copy_line, install_dir, started)
    if code != 0:
        if copy_line:
            run.say(copy_line)
        run.say(
            f"ERROR: The upgrade script ended with exit code {code}. The messages above say "
            "what happened; a failure after the services were stopped has already been rolled back."
        )
        return
    if copy_line:
        run.say(copy_line)
    run.say("DONE")


async def _run_and_finish(run: _Run, req: UpgradeRequest) -> None:
    try:
        await _execute(run, req)
    except Exception as exc:  # the run must always end with a line a page can act on
        run.say(f"ERROR: The upgrade stopped unexpectedly: {type(exc).__name__}: {exc}")
    finally:
        # The whole run, including the script's own output, goes into the installer log (secrets redacted).
        try:
            for line in run.log_path.read_text(
                encoding="utf-8", errors="replace"
            ).splitlines():
                installer_log.write(_clean(line))
        except OSError:
            pass
        run.finished = True


_BACKGROUND: set[asyncio.Task[None]] = set()


async def _tail(run: _Run) -> AsyncGenerator[str, None]:
    """The run's messages from the first one; ends when the run has finished and all are sent."""
    offset = 0
    pending = b""
    while True:
        finished = run.finished
        try:
            with run.log_path.open("rb") as handle:
                handle.seek(offset)
                chunk = handle.read()
        except OSError:
            chunk = b""
        offset += len(chunk)
        pending += chunk
        *complete, pending = pending.split(b"\n")
        for raw in complete:
            line = _clean(raw.decode("utf-8", errors="replace"))
            if line.strip():
                yield f"data: {line}\n\n"
        if finished and not chunk:
            last = _clean(pending.decode("utf-8", errors="replace"))
            if last.strip():
                yield f"data: {last}\n\n"
            return
        if not chunk:
            await asyncio.sleep(0.4)


async def _stream_upgrade(req: UpgradeRequest) -> AsyncGenerator[str, None]:
    global _ACTIVE
    try:
        install_dir = resolve_install_dir(req.install_dir)
    except ValueError as exc:
        yield f"data: ERROR: {exc}\n\n"
        return
    run = _ACTIVE
    if run is not None and not run.finished:
        if run.install_dir != install_dir:
            yield (
                f"data: ERROR: An upgrade of {run.install_dir} is already running. "
                "Wait until it ends before upgrading another folder.\n\n"
            )
            return
        yield "data: An upgrade of this folder is already running; showing its progress.\n\n"
    else:
        if run is not None:
            run.log_path.unlink(missing_ok=True)
        handle, name = tempfile.mkstemp(prefix="erezagent-upgrade-", suffix=".log")
        os.close(handle)
        run = _Run(install_dir, Path(name))
        _ACTIVE = run
        task = asyncio.create_task(_run_and_finish(run, req))
        _BACKGROUND.add(task)
        task.add_done_callback(_BACKGROUND.discard)
    async for event in _tail(run):
        yield event


@router.get("/upgrade/detect")
async def upgrade_detect(install_dir: str) -> dict[str, object]:
    """Is there an installation in this folder, and which version really runs there?"""
    try:
        folder = resolve_install_dir(install_dir)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    return await asyncio.to_thread(detect, folder)


@router.post("/upgrade/start")
async def upgrade_start(req: UpgradeRequest) -> StreamingResponse:
    return StreamingResponse(
        _stream_upgrade(req),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )
