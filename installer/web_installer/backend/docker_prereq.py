"""Is Docker really usable on this machine? (docs/100 9.2 step 1, defect I4)

Python counterpart to installer/lib/docker-prereq.sh and .ps1; the three behave the same. ``docker --version``
succeeds on a machine whose Docker daemon is stopped, whose WSL 2 is missing or whose CPU virtualization is off in
the BIOS. ``diagnose`` asks the daemon itself (``docker info``) and, only when it does not answer, looks for the
reason so the wizard can say what to fix instead of failing minutes later in ``docker compose pull``. When the daemon
answers it also says what it is: a daemon that runs Windows containers, the Podman ``docker`` command, Docker from
snap, rootless Docker or an engine older than 24 would each fail later, and Windows on ARM has no images.

Two routes are named, the same on every edition of Windows (Windows 10, Windows 11, Windows Server 2022 and 2025):
Docker Desktop with the WSL 2 engine, or Docker Engine installed inside WSL 2 (install.sh is run there).
"""

from __future__ import annotations

import os
import platform
import re
import shutil
import subprocess
import sys
from collections.abc import Callable
from dataclasses import dataclass, field
from pathlib import Path

import host_preflight
import brand

InfoRunner = Callable[[], tuple[int, str]]
FactsRunner = Callable[[], "HostFacts"]
LocalFactsRunner = Callable[[], "LocalDockerFacts"]
ArchitectureRunner = Callable[[], str]

DOCKER_ROUTES_SENTENCE = (
    f"{brand.name()} runs on Docker Desktop with the WSL 2 engine "
    "(https://docs.docker.com/desktop/setup/install/windows-install/), or on Docker Engine installed inside WSL 2 "
    "(open that Linux distribution and run install.sh there; https://docs.docker.com/engine/install/)."
)
DOCKER_MISSING_WINDOWS = (
    "Docker is not installed on this computer, or its 'docker' command is not on the path. A new installation on "
    f"Windows does not need it: install.ps1 and the web installer prepare WSL 2 with Docker for {brand.name()} by "
    f"themselves. For an installation that already runs on Docker: {DOCKER_ROUTES_SENTENCE} Start that Docker and "
    "wait until it says it is running, then run this installer again."
)


@dataclass
class HostFacts:
    """What Windows says about the pieces Docker Desktop needs; None = unknown."""

    virtualization: bool | None = None
    wsl: bool | None = None
    docker_desktop_installed: bool | None = None
    path_has_spaces: bool = False
    # Docker Desktop's "Use the WSL 2 based engine" setting (None when its settings file does not say).
    wsl_engine: bool | None = None
    is_server: bool = False
    is_administrator: bool | None = None


@dataclass
class LocalDockerFacts:
    """Facts about the ``docker`` command itself (not the daemon), read only on the computer the installer runs on."""

    version_text: str = ""
    paths: str = ""
    nodocker_file: bool = False
    docker_host: str = ""
    machine: str = ""


@dataclass
class DockerDiagnosis:
    ready: bool
    message: str = ""
    reasons: list[str] = field(default_factory=list)
    notes: list[str] = field(default_factory=list)
    # "" when ready, else not_installed | permission | not_running | arch | podman | snap | rootless | old |
    # windows_containers.
    kind: str = ""
    server_version: str = ""


def _run_docker_info() -> tuple[int, str]:
    try:
        result = subprocess.run(  # nosec B603 B607 -- fixed argument list
            ["docker", "info"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=20,
            check=False,
        )
    except FileNotFoundError:
        return 127, "docker: command not found"
    except subprocess.TimeoutExpired:
        return 124, "docker info timed out"
    return result.returncode, (result.stdout or "") + "\n" + (result.stderr or "")


def _local_docker_facts() -> LocalDockerFacts:
    facts = LocalDockerFacts(
        docker_host=os.environ.get("DOCKER_HOST", ""), machine=platform.machine()
    )
    path = shutil.which("docker") or ""
    real = os.path.realpath(path) if path else ""
    facts.paths = f"{path} {real}".strip()
    facts.nodocker_file = Path("/etc/containers/nodocker").is_file()
    try:
        facts.version_text = (
            subprocess.run(  # nosec B603 B607 -- fixed argument list
                ["docker", "--version"],
                capture_output=True,
                text=True,
                timeout=10,
                check=False,
            ).stdout
            or ""
        )
    except (OSError, subprocess.SubprocessError):
        facts.version_text = ""
    return facts


def _docker_desktop_registry_folders() -> list[str]:
    """The folders Docker Desktop's own uninstall entries name: the computer's entry first, then this account's."""
    try:
        import winreg
    except ImportError:
        return []
    folders: list[str] = []
    for hive in (winreg.HKEY_LOCAL_MACHINE, winreg.HKEY_CURRENT_USER):  # type: ignore[attr-defined]
        for view in (winreg.KEY_WOW64_64KEY, winreg.KEY_WOW64_32KEY):  # type: ignore[attr-defined]
            try:
                with winreg.OpenKey(  # type: ignore[attr-defined]
                    hive,
                    r"Software\Microsoft\Windows\CurrentVersion\Uninstall\Docker Desktop",
                    0,
                    winreg.KEY_READ | view,  # type: ignore[attr-defined]
                ) as key:
                    value = winreg.QueryValueEx(key, "InstallLocation")[0]  # type: ignore[attr-defined]
            except OSError:
                continue
            folder = str(value).strip().strip('"')
            if folder and folder not in folders:
                folders.append(folder)
    return folders


def find_docker_desktop(
    registry: Callable[[], list[str]] | None = None,
) -> Path | None:
    """The full path of "Docker Desktop.exe", or None. It is installed for the whole computer or for one account
    (the Programs/DockerDesktop folder of its local application data), in a folder the person may have chosen."""
    folders = [Path(name) for name in (registry or _docker_desktop_registry_folders)()]
    program_files = os.environ.get("ProgramFiles", "")
    if program_files:
        folders.append(Path(program_files) / "Docker" / "Docker")
    local_app_data = os.environ.get("LOCALAPPDATA", "")
    if local_app_data:
        folders.append(Path(local_app_data) / "Programs" / "DockerDesktop")
    for folder in folders:
        program = folder / "Docker Desktop.exe"
        if program.is_file():
            return program
    return None


def _windows_facts() -> HostFacts:
    facts = HostFacts()
    try:
        script = (
            "$c = Get-CimInstance Win32_ComputerSystem; $p = Get-CimInstance Win32_Processor | Select-Object -First 1; "
            "if ($c.HypervisorPresent) { 'virt=1' } elseif ($null -ne $p.VirtualizationFirmwareEnabled) "
            "{ if ($p.VirtualizationFirmwareEnabled) { 'virt=1' } else { 'virt=0' } }"
        )
        shell = "powershell"
        out = subprocess.run(  # nosec B603 B607 -- fixed argument list
            [shell, "-NoProfile", "-NonInteractive", "-Command", script],
            capture_output=True,
            text=True,
            timeout=20,
            check=False,
        ).stdout
        if "virt=1" in out:
            facts.virtualization = True
        elif "virt=0" in out:
            facts.virtualization = False
    except (OSError, subprocess.SubprocessError):
        pass
    try:
        wsl = subprocess.run(  # nosec B603 B607 -- fixed argument list
            ["wsl.exe", "--status"],
            capture_output=True,
            timeout=20,
            check=False,
        )
        facts.wsl = wsl.returncode == 0
    except (OSError, subprocess.SubprocessError):
        facts.wsl = False
    facts.docker_desktop_installed = find_docker_desktop() is not None
    facts.wsl_engine = wsl_engine_setting(os.environ.get("APPDATA", ""))
    try:
        facts.is_server = int(sys.getwindowsversion().product_type) != 1  # type: ignore[attr-defined]
    except (AttributeError, ValueError):
        facts.is_server = False
    try:
        import ctypes

        facts.is_administrator = bool(ctypes.windll.shell32.IsUserAnAdmin())  # type: ignore[attr-defined]
    except (AttributeError, OSError):
        facts.is_administrator = None
    return facts


def wsl_engine_setting(appdata: str) -> bool | None:
    """Docker Desktop's own setting (settings-store.json since Docker Desktop 4.35, settings.json before)."""
    if not appdata:
        return None
    for name in ("settings-store.json", "settings.json"):
        try:
            text = (Path(appdata) / "Docker" / name).read_text(encoding="utf-8")
        except OSError:
            continue
        match = re.search(r'(?i)"wslEngineEnabled"\s*:\s*(true|false)', text)
        if match:
            return match.group(1).lower() == "true"
    return None


def permission_message(system: str, is_administrator: bool | None = None) -> str:
    """The message when Docker refuses this account."""
    if system == "Windows":
        who = (
            "PowerShell is not running as Administrator, and this account is not allowed to use Docker. "
            if is_administrator is False
            else "This account is not allowed to use Docker. "
        )
        return (
            "Docker is installed but it refused this account. "
            + who
            + "Run the installer as Administrator (right-click it and select 'Run as administrator'), or add this "
            "account to the 'docker-users' group (Computer Management > Local Users and Groups > Groups > "
            "docker-users) and sign in again. Then run this installer again."
        )
    return (
        "Docker is installed but this user may not use it. Run the installer as Administrator, or add the "
        "user to the 'docker' group and sign in again."
    )


def diagnose(
    info: InfoRunner | None = None,
    facts: FactsRunner | None = None,
    *,
    system: str | None = None,
    folder: Path | None = None,
    local: LocalFactsRunner | None = None,
    architecture: ArchitectureRunner | None = None,
) -> DockerDiagnosis:
    """``ready`` when the daemon answers and is a Docker ErezAgent can use; otherwise the reasons it might not, in
    plain English. The checks of the ``docker`` command and of the processor run only on the computer the installer is
    on (``system`` is that computer's, or a test passes ``local`` and ``architecture``)."""
    where = system or platform.system()
    on_this_computer = where == platform.system()
    notes: list[str] = []
    if folder is not None and re.search(r"\s", str(folder)):
        notes.append(
            f"The folder {folder} contains a space. That works, but if a step fails with a path error, "
            "choose a folder such as C:\\erezagent."
        )
    if where == "Windows" and (architecture is not None or on_this_computer):
        arm = host_preflight.windows_arch_message(
            (architecture or host_preflight.windows_architecture)()
        )
        if arm:
            return DockerDiagnosis(
                ready=False, message=arm, reasons=[arm], notes=notes, kind="arch"
            )
    code, text = (info or _run_docker_info)()
    if code == 127:
        message = (
            DOCKER_MISSING_WINDOWS
            if where == "Windows"
            else "Docker is not installed. Install Docker Desktop (https://www.docker.com/products/docker-desktop/) or Docker Engine, then run the installer again."
        )
        return DockerDiagnosis(
            ready=False,
            message=message,
            reasons=["Docker is not installed."],
            notes=notes,
            kind="not_installed",
        )
    if code == 0:
        runner = local or (_local_docker_facts if on_this_computer else None)
        found = runner() if runner else LocalDockerFacts()
        verdict = host_preflight.docker_engine_verdict(
            text,
            system=where,
            machine=found.machine,
            docker_version_text=found.version_text,
            docker_paths=found.paths,
            nodocker_file=found.nodocker_file,
            docker_host=found.docker_host,
        )
        if verdict.kind != "ok":
            return DockerDiagnosis(
                ready=False,
                message=verdict.message,
                reasons=[verdict.message],
                notes=notes,
                kind=verdict.kind,
            )
        return DockerDiagnosis(
            ready=True,
            notes=notes,
            server_version=host_preflight.info_field(text, "Server Version"),
        )
    if re.search(r"(?i)permission denied|access is denied", text):
        host = (facts or _windows_facts)() if where == "Windows" else HostFacts()
        message = permission_message(where, host.is_administrator)
        return DockerDiagnosis(
            ready=False,
            message=message,
            reasons=[message],
            notes=notes,
            kind="permission",
        )
    reasons: list[str] = []
    if where == "Windows":
        host = (facts or _windows_facts)()
        if host.docker_desktop_installed is False:
            reasons.append(
                "Docker Desktop was not found in its usual folder. If you use it, install it from "
                "https://docs.docker.com/desktop/setup/install/windows-install/; if you use another Docker (for "
                "example Docker Engine inside WSL 2), start it and make sure the 'docker' command reaches it."
            )
        if host.virtualization is False:
            reasons.append(
                "CPU virtualization is turned off. Turn on Intel VT-x / AMD-V (SVM) in the BIOS or UEFI settings. On "
                "a virtual machine, the host must pass virtualization through to it (nested virtualization)."
            )
        if host.wsl is False:
            reasons.append(
                "WSL 2 is not installed or not working. Open PowerShell as Administrator, run 'wsl --install', then restart the computer."
            )
        if host.wsl_engine is False:
            reasons.append(
                f"Docker Desktop is set to its Hyper-V engine. {brand.name()} is tested with the WSL 2 based engine: in "
                "Docker Desktop open Settings > General, turn on 'Use the WSL 2 based engine' and select 'Apply & "
                "restart'."
            )
    if not reasons:
        reasons.append(
            "Start Docker Desktop and wait until it says it is running (or, if you use Docker Engine, start its service)."
            if where == "Windows"
            else "Start Docker Desktop and wait until it says it is running."
            if where == "Darwin"
            else "Start the Docker service (sudo systemctl start docker)."
        )
    message = "The Docker daemon is not answering. " + " ".join(reasons)
    return DockerDiagnosis(
        ready=False,
        message=message,
        reasons=reasons,
        notes=notes,
        kind="not_running",
    )
