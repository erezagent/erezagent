"""ErezAgent on Windows runs inside WSL 2: the Windows web installer prepares the computer, then hands over to the
Linux web installer inside the distribution.

The Windows program carries the release scripts (bundled/release, the layout of the published release) and the Linux
web installer (bundled/linux). It never reimplements the Windows preparation: it calls lib/wsl-web.ps1, which reads the
plan of lib/wsl-facts.ps1, runs ``install.ps1 -PrepareOnly`` in an administrator window the person can read, and at
the end records the installation and sets up starting with Windows (erezagent-host.ps1 register), as install.ps1 does.

  1. Plan: what happens on this computer, the warnings (updating WSL stops what runs in WSL now, Docker Desktop's
     containers among them) and anything in the way. Shown before the person agrees.
  2. Prepare: ``install.ps1 -PrepareOnly -Yes`` (with ``-EnvFile`` for a .env to start from -- an earlier installation's or one prepared for this one: a copy
     is placed in the distribution, the file itself is never changed). Exit 3010: Windows must restart; the
     preparation continues by itself after the next sign-in (install.ps1's own task), and this program opens again
     then (a RunOnce entry of this account).
  3. Open: the Linux web installer is copied into the distribution (made executable) and started there on a port that
     is free on Windows; the browser on Windows reaches it at localhost. From here the questions, .env, the start of
     ErezAgent, upgrade and recover modes are the Linux installer's.
  4. Finish: when ErezAgent answers, the installation is recorded and set to start with Windows.

The route: EREZAGENT_WINDOWS_ENGINE=docker-desktop (support use) or an ErezAgent installation that already runs on
Docker Desktop keeps the earlier way of this installer (Docker Desktop); everything else takes this one.

The runners (``_run_capture``, ``_run_elevated``, ``_start_linux_installer``, ``_http_get``, ``_http_post``,
``_register_reopen``) are replaced by tests; nothing here is started on import.
"""

from __future__ import annotations

import asyncio
import base64
import json
import os
import shutil
import socket
import subprocess  # nosec B404 -- fixed argument lists, no shell
import sys
import threading
import time
from collections.abc import Callable
from dataclasses import dataclass, field
from pathlib import Path

import bundled_files
import host_preflight
import httpx
import installer_log
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
import brand

router = APIRouter()

ENGINE_ENV = "EREZAGENT_WINDOWS_ENGINE"
DISTRIBUTION = "ErezAgent"
LINUX_DIR = "/opt/erezagent"
LINUX_INSTALLER = f"{LINUX_DIR}/installer/erezagent-setup-linux"
LINUX_BRAND_FILE = f"{LINUX_DIR}/installer/brand.env"
LINUX_ADDRESS_FILE = "/run/erezagent-installer/address.json"
PLAN_MARKER = "EREZAGENT-WEB-PLAN "
# install.ps1 asks for a restart of Windows.
RESTART_EXIT = 3010
# Windows did not give administrator rights (the person said no, or nobody could answer).
DECLINED_EXIT = 1223
# The Linux installer listens on one of these: free on Windows, so that localhost of Windows reaches it, and apart
# from the range this program itself uses (7373-7380).
LINUX_PORTS = range(7381, 7391)
REOPEN_NAME = "ErezAgent installer"
STAGED_MARK = bundled_files.STAGED_MARK
ADDRESS_WAIT_SECONDS = 120

# Absolute and in its long form (bundled_files.bundled_dir): never relative to the working folder, never an 8.3 name.
BUNDLED_DIR = bundled_files.bundled_dir()
BUNDLED_RELEASE = BUNDLED_DIR / "release"
BUNDLED_LINUX = BUNDLED_DIR / "linux"


def is_windows() -> bool:
    return sys.platform == "win32"


def program_data() -> Path | None:
    value = os.environ.get("ProgramData", "")
    return Path(value) / "ErezAgent" if value else None


# ── The route ─────────────────────────────────────────────────────────────────


def read_install_location() -> dict[str, object] | None:
    """%ProgramData%\\ErezAgent\\install-location.json of an installation in WSL, or None."""
    folder = program_data()
    if folder is None:
        return None
    try:
        record = json.loads(
            (folder / "install-location.json").read_text(encoding="utf-8-sig")
        )
    except (OSError, ValueError):
        return None
    if not isinstance(record, dict) or record.get("engine") != "wsl":
        return None
    return record


def _windows_docker() -> str:
    """The docker command of Docker Desktop on this computer, or ""."""
    found = shutil.which("docker")
    if found:
        return found
    try:
        import docker_prereq

        desktop = docker_prereq.find_docker_desktop()
    except Exception:  # noqa: BLE001 -- a missing helper only means "not found"
        desktop = None
    if desktop is not None:
        candidate = desktop.parent / "resources" / "bin" / "docker.exe"
        if candidate.is_file():
            return str(candidate)
    return ""


def _desktop_erezagent_containers() -> list[str]:
    """ErezAgent's containers on Docker Desktop (running or stopped); empty when there is none or no Docker."""
    docker = _windows_docker()
    if not docker:
        return []
    code, out = _run_capture(
        [
            docker,
            "ps",
            "--all",
            "--filter",
            "name=^erezagent_",
            "--format",
            "{{.Names}}",
        ],
        30,
    )
    if code != 0:
        return []
    return [line.strip() for line in out.splitlines() if line.strip()]


@dataclass
class Route:
    route: str  # "none" (not Windows), "wsl" or "desktop"
    reason: str = ""


DESKTOP_SWITCH_REASON = f"This installer is set to install on Docker Desktop on this computer (a setting used by {brand.name()} support)."
DESKTOP_EXISTING_REASON = (
    f"{brand.name()} already runs on Docker Desktop on this computer, so this installer upgrades it there. To install "
    "this release in WSL instead, keep a copy of its .env, run 'docker compose down' in its folder (its data "
    "stays), then start this installer again and choose that copy of .env."
)


def windows_route() -> Route:
    """Which way this installer goes on this computer (see the module text)."""
    if not is_windows():
        return Route("none")
    if os.environ.get(ENGINE_ENV, "").strip().lower() == "docker-desktop":
        return Route("desktop", DESKTOP_SWITCH_REASON)
    if read_install_location() is not None:
        return Route("wsl")
    if _desktop_erezagent_containers():
        return Route("desktop", DESKTOP_EXISTING_REASON)
    return Route("wsl")


def env_file_beside_program() -> str:
    """The .env next to this program (settings to start from: an earlier installation's or prepared for this one), or ""."""
    if not getattr(sys, "frozen", False):
        return ""
    candidate = Path(sys.executable).parent / ".env"
    return str(candidate) if candidate.is_file() else ""


# ── Paths ─────────────────────────────────────────────────────────────────────


def windows_to_wsl_path(path: str) -> str:
    """A full path on a drive of this computer as the distribution sees it (/mnt/<drive>/...), or "" for anything
    else (a network path, a relative path). The same rule as ConvertTo-WslPath in lib/wsl-run.ps1."""
    value = path.strip().replace("\\", "/")
    if value.startswith("//?/"):
        value = value[4:]
    if len(value) < 3 or not value[0].isalpha() or value[1:3] != ":/":
        return ""
    parts = [part for part in value[3:].split("/") if part]
    if any(part in (".", "..") for part in parts):
        return ""
    return "/".join([f"/mnt/{value[0].lower()}", *parts])


def _stager() -> bundled_files.Stager:
    """The checker and copier of the bundled files of this run (bundled_files.py)."""
    current = bundled_files.stager()
    if current.bundled != BUNDLED_RELEASE.parent:
        current = bundled_files.reset(BUNDLED_RELEASE.parent)
    return current


def bundled_linux_installer() -> Path | None:
    """The Linux web installer this program carries (its copy that outlives the program when there is one), or
    None."""
    return _stager().linux_installer()


def staged_release() -> Path:
    """The release scripts in a folder that stays after this program ends (the preparation continues from there after
    a restart): %LOCALAPPDATA%\\ErezAgent\\setup\\<version>. Copied and checked against the list of files the build
    recorded when the program starts (bundled_files.prepare_at_start), and checked again on every use; a missing or
    changed file is copied again while the program still carries it. When it cannot be, the cause and what the person
    can do are said in one message, and the installer log has the paths and names support needs."""
    report = _stager().ensure()
    if not report.ok or report.staged is None:
        raise RuntimeError(bundled_files.explain(report))
    return report.staged


def _powershell() -> str:
    root = os.environ.get("SystemRoot", "C:\\Windows")
    candidate = (
        Path(root) / "System32" / "WindowsPowerShell" / "v1.0" / "powershell.exe"
    )
    return str(candidate) if candidate.is_file() else "powershell.exe"


def _wsl() -> str:
    root = os.environ.get("SystemRoot", "C:\\Windows")
    for candidate in (
        Path(os.environ.get("ProgramW6432", "C:\\Program Files")) / "WSL" / "wsl.exe",
        Path(root) / "System32" / "wsl.exe",
    ):
        if candidate.is_file():
            return str(candidate)
    return "wsl.exe"


def _web_script_arguments(folder: Path, action: str, **values: str) -> list[str]:
    arguments = [
        "-NoProfile",
        "-ExecutionPolicy",
        "Bypass",
        "-File",
        str(folder / "lib" / "wsl-web.ps1"),
        action,
        "-ReleaseDir",
        str(folder),
    ]
    for name, value in values.items():
        if value:
            arguments += [f"-{name}", value]
    return arguments


# ── Runners (replaced by tests) ───────────────────────────────────────────────


def _run_capture(command: list[str], timeout: int) -> tuple[int, str]:
    """Run a program without a window and return (exit code, standard output); 127 when it cannot be started."""
    try:
        done = subprocess.run(  # noqa: S603  # nosec B603 -- fixed programs, argument lists
            command,
            capture_output=True,
            timeout=timeout,
            check=False,
            stdin=subprocess.DEVNULL,
        )
    except (OSError, subprocess.SubprocessError):
        return 127, ""
    raw = done.stdout or b""
    text = (
        raw.decode("utf-16-le", errors="replace")
        if b"\x00" in raw
        else raw.decode("utf-8", errors="replace")
    )
    return done.returncode, text.replace("\x00", "")


def _ps_quote(value: str) -> str:
    return "'" + value.replace("'", "''") + "'"


def _run_elevated(arguments: list[str], folder: Path) -> int:
    """Windows PowerShell with ``arguments`` in a new administrator window (one Windows prompt), waited for. Returns
    its exit code, DECLINED_EXIT when Windows gave no administrator rights."""
    inner = subprocess.list2cmdline(arguments)
    script = (
        "try { $p = Start-Process -FilePath "
        + _ps_quote(_powershell())
        + " -ArgumentList "
        + _ps_quote(inner)
        + " -WorkingDirectory "
        + _ps_quote(str(folder))
        + " -Verb RunAs -Wait -PassThru -ErrorAction Stop; exit $p.ExitCode } "
        + f"catch {{ exit {DECLINED_EXIT} }}"
    )
    encoded = base64.b64encode(script.encode("utf-16-le")).decode("ascii")
    code, _ = _run_capture(
        [_powershell(), "-NoProfile", "-NonInteractive", "-EncodedCommand", encoded],
        24 * 3600,
    )
    return code


def _register_reopen(program: str) -> bool:
    """Open this installer again at this account's next sign-in (HKCU RunOnce): after the restart the preparation
    continues in its own window, and this page follows it."""
    try:
        import winreg
    except ImportError:
        return False
    try:
        with winreg.OpenKey(  # type: ignore[attr-defined]
            winreg.HKEY_CURRENT_USER,  # type: ignore[attr-defined]
            r"Software\Microsoft\Windows\CurrentVersion\RunOnce",
            0,
            winreg.KEY_SET_VALUE,  # type: ignore[attr-defined]
        ) as key:
            winreg.SetValueEx(key, REOPEN_NAME, 0, winreg.REG_SZ, f'"{program}"')  # type: ignore[attr-defined]
    except OSError:
        return False
    return True


def _start_linux_installer(
    command: list[str], env: dict[str, str]
) -> subprocess.Popen[bytes]:
    return subprocess.Popen(  # noqa: S603  # nosec B603 -- wsl.exe with a fixed argument list
        command,
        env=env,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def _http_get(url: str, token: str) -> dict[str, object] | None:
    try:
        reply = httpx.get(url, headers={"X-Installer-Token": token}, timeout=10)
    except httpx.HTTPError:
        return None
    if reply.status_code != 200:
        return None
    try:
        body = reply.json()
    except ValueError:
        return None
    return body if isinstance(body, dict) else None


def _http_post(url: str, token: str) -> None:
    try:
        httpx.post(url, headers={"X-Installer-Token": token}, timeout=5)
    except httpx.HTTPError:
        pass


_sleep: Callable[[float], None] = time.sleep


# ── Plan ──────────────────────────────────────────────────────────────────────


def read_plan(data_location: str = "", env_file: str = "") -> dict[str, object]:
    """The plan of lib/wsl-web.ps1 (read only, no administrator rights)."""
    folder = staged_release()
    code, out = _run_capture(
        [
            _powershell(),
            *_web_script_arguments(
                folder, "plan", DataLocation=data_location, EnvFile=env_file
            ),
        ],
        300,
    )
    for line in out.splitlines():
        if line.startswith(PLAN_MARKER):
            try:
                plan = json.loads(line[len(PLAN_MARKER) :])
            except ValueError:
                break
            if isinstance(plan, dict):
                return plan
    installer_log.write(f"Reading the Windows plan ended with code {code}.")
    raise RuntimeError(
        "The installer could not read what this computer needs. Close it, start it again, and if this happens "
        f"again send the installer log ({installer_log.current_path()}) to support."
    )


# ── Preparation and finish (one at a time) ────────────────────────────────────


@dataclass
class Job:
    kind: str  # "prepare" or "finish"
    log: Path
    finished: bool = False
    exit_code: int | None = None
    reopen: bool = False
    thread: threading.Thread | None = field(default=None, repr=False)


_JOB: Job | None = None
_LOCK = threading.Lock()


def busy() -> str:
    """What is running that quitting would cut off, or ""."""
    job = _JOB
    if job is not None and not job.finished:
        return (
            "the preparation of this computer"
            if job.kind == "prepare"
            else "the last step of the installation"
        )
    return ""


def _log_path(kind: str, folder: Path) -> Path:
    logs = folder.parent / "logs"
    logs.mkdir(parents=True, exist_ok=True)
    return logs / f"{kind}-{time.strftime('%Y%m%d-%H%M%S')}.log"


def _run_job(job: Job, arguments: list[str], folder: Path) -> None:
    try:
        code = _run_elevated(arguments, folder)
    except Exception as exc:  # noqa: BLE001 -- reported to the page, never raised in the thread
        installer_log.write(f"The {job.kind} step could not be started: {exc}")
        code = 1
    if job.kind == "prepare" and code == RESTART_EXIT and getattr(sys, "frozen", False):
        job.reopen = _register_reopen(sys.executable)
    installer_log.write(f"The {job.kind} step ended with code {code}.")
    job.exit_code = code
    job.finished = True


def start_job(kind: str, **values: str) -> Job:
    global _JOB
    with _LOCK:
        if busy():
            raise RuntimeError(f"Wait until {busy()} has finished.")
        folder = staged_release()
        job = Job(kind=kind, log=_log_path(kind, folder))
        arguments = _web_script_arguments(folder, kind, LogPath=str(job.log), **values)
        job.thread = threading.Thread(
            target=_run_job, args=(job, arguments, folder), daemon=True
        )
        _JOB = job
        installer_log.write(f"The {kind} step started (log {job.log}).")
        job.thread.start()
        return job


def _log_lines(path: Path, limit: int = 200) -> list[str]:
    try:
        raw = path.read_bytes()
    except OSError:
        return []
    text = (
        raw.decode("utf-16", errors="replace")
        if raw[:2] in (b"\xff\xfe", b"\xfe\xff")
        else raw.decode("utf-8-sig", errors="replace")
    )
    lines = [line.rstrip() for line in text.splitlines()]
    # A PowerShell transcript starts and ends with a block between lines of asterisks (computer, account, command
    # line); only what lies between those blocks is shown.
    stars = [index for index, line in enumerate(lines) if line.startswith("*****")]
    if len(stars) >= 2:
        end = stars[2] if len(stars) >= 3 else len(lines)
        lines = lines[stars[1] + 1 : end]
    shown = [
        line
        for line in lines
        if line.strip() and not line.startswith("Transcript started, output file is")
    ]
    return shown[-limit:]


def job_status() -> dict[str, object]:
    job = _JOB
    if job is None:
        return {
            "kind": "",
            "running": False,
            "exit_code": None,
            "lines": [],
            "restart": False,
            "reopen": False,
        }
    return {
        "kind": job.kind,
        "running": not job.finished,
        "exit_code": job.exit_code,
        "lines": _log_lines(job.log),
        "restart": job.exit_code == RESTART_EXIT,
        "declined": job.exit_code == DECLINED_EXIT,
        "reopen": job.reopen,
        "log": str(job.log),
    }


# ── The Linux installer inside the distribution ───────────────────────────────


@dataclass
class Handover:
    process: subprocess.Popen[bytes] | None
    port: int
    token: str
    url: str


_HANDOVER: Handover | None = None


def _free_windows_port() -> int:
    for port in LINUX_PORTS:
        probe = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        try:
            probe.bind(("127.0.0.1", port))
        except OSError:
            continue
        finally:
            probe.close()
        return port
    raise RuntimeError(
        f"Ports {LINUX_PORTS[0]} to {LINUX_PORTS[-1]} on this computer are all in use, so the installer inside WSL "
        "cannot be opened. Close the program that uses them, then try again."
    )


def _inside(command: list[str], timeout: int = 120) -> tuple[int, str]:
    return _run_capture(
        [_wsl(), "--distribution", DISTRIBUTION, "--user", "root", "--exec", *command],
        timeout,
    )


def _data_drive_free_mb(data_location: str) -> str:
    """Free megabytes of the Windows drive that holds ErezAgent's data (the Linux checks use the smaller figure)."""
    location = data_location or str((program_data() or Path("C:\\")) / "wsl")
    try:
        return str(
            shutil.disk_usage(Path(location).anchor or location).free // (1024 * 1024)
        )
    except OSError:
        return ""


def _copy_brand_inside() -> None:
    """Put the brand.env found beside this program next to the Linux installer in the distribution, where it reads
    it (beside its own program file). Best effort: without it the Linux installer shows the default name."""
    source = brand.source_file()
    if not source:
        return
    linux = windows_to_wsl_path(source)
    if not linux:
        return
    code, out = _inside(["install", "-D", "-m", "0644", linux, LINUX_BRAND_FILE], 120)
    if code != 0:
        installer_log.write(
            f"brand.env could not be copied into WSL (code {code}): {out.strip()[:200]}"
        )


def open_linux_installer(data_location: str = "") -> Handover:
    """Copy the Linux web installer into the distribution, start it there and return where the browser opens it."""
    global _HANDOVER
    if (
        _HANDOVER is not None
        and _HANDOVER.process is not None
        and _HANDOVER.process.poll() is None
    ):
        return _HANDOVER
    binary = bundled_linux_installer()
    if binary is None:
        raise RuntimeError(
            "This installer does not carry the installer that runs inside WSL. Download the installer again."
        )
    source = windows_to_wsl_path(str(binary))
    if not source:
        raise RuntimeError(
            "The installer runs from a folder WSL cannot read. Copy it to a folder on a drive of this computer and "
            "start it there."
        )
    # Made executable on the way in: a file read from a Windows drive carries no Linux permissions.
    code, out = _inside(["install", "-D", "-m", "0755", source, LINUX_INSTALLER], 300)
    if code != 0:
        installer_log.write(
            f"Copying the Linux installer into WSL ended with code {code}: {out.strip()[:400]}"
        )
        raise RuntimeError(
            "The installer could not be copied into the distribution 'ErezAgent'. Prepare this computer again, then "
            "try again."
        )
    _copy_brand_inside()
    _inside(["rm", "-f", LINUX_ADDRESS_FILE], 60)
    port = _free_windows_port()
    variables = {
        "EREZAGENT_INSTALLER_NO_BROWSER": "1",
        "EREZAGENT_INSTALLER_ADDRESS_FILE": LINUX_ADDRESS_FILE,
        "EREZAGENT_INSTALLER_PORT": str(port),
        "EREZAGENT_INSTALLER_INSTALL_DIR": LINUX_DIR,
        "EREZAGENT_HOST_FREE_MB": _data_drive_free_mb(data_location),
        # The computer's own memory: the Linux check then accepts the smaller share WSL gives the distribution.
        "EREZAGENT_HOST_MEM_MB": str(host_preflight.total_mem_mb() or ""),
    }
    variables = {key: value for key, value in variables.items() if value}
    env = dict(os.environ)
    env.update(variables)
    names = [env["WSLENV"]] if env.get("WSLENV") else []
    env["WSLENV"] = ":".join(names + [f"{name}/u" for name in variables])
    process = _start_linux_installer(
        [
            _wsl(),
            "--distribution",
            DISTRIBUTION,
            "--user",
            "root",
            "--cd",
            LINUX_DIR,
            "--exec",
            LINUX_INSTALLER,
        ],
        env,
    )
    deadline = time.monotonic() + ADDRESS_WAIT_SECONDS
    while time.monotonic() < deadline:
        if process.poll() is not None:
            break
        code, out = _inside(["cat", LINUX_ADDRESS_FILE], 60)
        if code == 0 and out.strip():
            try:
                address = json.loads(out)
            except ValueError:
                address = None
            if isinstance(address, dict) and int(address.get("port", 0)) == port:
                token = str(address.get("token", ""))
                _HANDOVER = Handover(
                    process, port, token, f"http://localhost:{port}/#token={token}"
                )
                installer_log.write(f"The installer inside WSL is open on port {port}.")
                return _HANDOVER
        _sleep(1.0)
    if process.poll() is None:
        process.terminate()
    raise RuntimeError(
        "The installer inside WSL did not start. Close this installer, restart the computer, then start the "
        "installer again."
    )


def linux_status() -> dict[str, object]:
    """Whether the installer inside WSL runs, and whether ErezAgent answers there."""
    handover = _HANDOVER
    if handover is None:
        return {"open": False, "running": False, "api": False}
    running = handover.process is None or handover.process.poll() is None
    health = (
        _http_get(f"http://127.0.0.1:{handover.port}/api/wizard/health", handover.token)
        if running
        else None
    )
    return {
        "open": True,
        "running": running,
        "api": bool(health and health.get("api")),
        "url": handover.url,
    }


def stop_linux_installer() -> None:
    """Quit the installer inside WSL too (its own Quit, then the wsl.exe that holds it)."""
    global _HANDOVER
    handover = _HANDOVER
    _HANDOVER = None
    if handover is None:
        return
    _http_post(f"http://127.0.0.1:{handover.port}/api/wizard/quit", handover.token)
    if handover.process is not None and handover.process.poll() is None:
        handover.process.terminate()


# ── Routes ────────────────────────────────────────────────────────────────────


class PrepareRequest(BaseModel):
    data_location: str = ""
    env_file: str = ""


class FinishRequest(BaseModel):
    expose: bool = True


def _windows_only() -> None:
    if not is_windows():
        raise HTTPException(status_code=404, detail="This step is for Windows only.")


@router.get("/windows/plan")
async def plan(data_location: str = "", env_file: str = "") -> dict[str, object]:
    _windows_only()
    try:
        return await asyncio.to_thread(
            read_plan, data_location.strip(), env_file.strip()
        )
    except RuntimeError as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc


@router.post("/windows/prepare")
async def prepare(req: PrepareRequest) -> dict[str, object]:
    _windows_only()
    try:
        start_job(
            "prepare",
            DataLocation=req.data_location.strip(),
            EnvFile=req.env_file.strip(),
        )
    except RuntimeError as exc:
        raise HTTPException(status_code=409, detail=str(exc)) from exc
    return job_status()


@router.get("/windows/progress")
async def progress() -> dict[str, object]:
    _windows_only()
    return job_status()


@router.post("/windows/open")
async def open_installer(req: PrepareRequest) -> dict[str, object]:
    _windows_only()
    try:
        handover = await asyncio.to_thread(
            open_linux_installer, req.data_location.strip()
        )
    except RuntimeError as exc:
        raise HTTPException(status_code=409, detail=str(exc)) from exc
    return {"url": handover.url}


@router.get("/windows/linux")
async def linux() -> dict[str, object]:
    _windows_only()
    return await asyncio.to_thread(linux_status)


@router.post("/windows/finish")
async def finish(req: FinishRequest) -> dict[str, object]:
    _windows_only()
    try:
        start_job("finish", Expose="1" if req.expose else "0")
    except RuntimeError as exc:
        raise HTTPException(status_code=409, detail=str(exc)) from exc
    return job_status()
