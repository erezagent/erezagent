"""Is this computer suitable, before anything is changed? (Python mirror of installer/lib/host-preflight.sh and
host-preflight.ps1: the same floors, rules and words.)

- Hardware floor: a new installation stops below 8 GB of memory or 4 CPU cores, and below 60 GB free on the drive
  that holds Docker's data; it warns below 16 GB of memory and when Docker may use less than 8 GB. An upgrade only
  warns. The owner can continue below the memory and CPU minimum (support cases); the disk floor follows the disk
  check's own "continue anyway".
- Windows version: Windows 10 22H2, Windows 11, Windows Server 2022 and 2025 are supported; anything else gets a
  plain "not supported yet". Windows on ARM gets a plain message (the images are x86_64 only).
- Docker itself: a Linux computer that is not x86_64, the Podman "docker" command, Docker from snap, rootless
  Docker, a Docker Engine older than 24 and a daemon that runs Windows containers each get one plain message with the
  step that fixes it (the same words as preflight_docker_supported in host-preflight.sh).
- Ports: the ports docker-compose.yml really publishes (80 and 443 on every interface; the API, front-end and
  monitoring ports on 127.0.0.1). A port held by another program is reported with that program's name when it can be
  found and stops the installation. Ports this installation's own containers publish are fine.
- Backup folder: ./backups or a full path that can be created and written to; less than 20 GB free is a warning.
- Downloads: a full disk is told apart from a dropped connection in ``docker compose pull`` output.

The ``*_verdict`` functions take plain values and print nothing (the tests and the PowerShell mirror use the same
rules and words).
"""

from __future__ import annotations

import ctypes
import errno
import os
import re
import shutil
import socket
import subprocess  # nosec B404 -- fixed argument lists, no shell
import sys
import uuid
from collections.abc import Callable, Mapping
from dataclasses import dataclass, field
from pathlib import Path

import disk_preflight
import brand

# The same floors as host-preflight.sh, in MB: an "8 GB" machine reports a little less than 8192 MB.
MIN_MEM_MB = 7600
RECOMMENDED_MEM_MB = 15200
# Inside WSL, when the Windows side already checked the computer's own memory: a smaller share for the distribution is
# a warning down to this floor (the same as HOST_WSL_MIN_SHARE_MB in host-preflight.sh).
WSL_MIN_SHARE_MB = 3500
MIN_CPUS = 4
MIN_DISK_MB = 61440
BACKUP_FOLDER_DEFAULT = "./backups"
BACKUP_FOLDER_MIN_FREE_MB = 20480


# ── Hardware ──────────────────────────────────────────────────────────────────


@dataclass
class Verdict:
    problems: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)
    blocking: bool = False


def gb(mb: float) -> str:
    return f"{mb / 1024:.1f} GB"


WSL_MEMORY_ADVICE = (
    " To give it more, when the computer has more: set memory=8GB or higher under [wsl2] in the file .wslconfig in "
    "your Windows user folder, then run wsl --shutdown in Windows PowerShell (it stops every WSL distribution and "
    "Docker Desktop) and start again."
)


def windows_mem_mb(env: Mapping[str, str] | None = None) -> int | None:
    """The computer's own memory as the Windows side measured it (EREZAGENT_HOST_MEM_MB), or None."""
    environment = os.environ if env is None else env
    value = environment.get("EREZAGENT_HOST_MEM_MB", "")
    return int(value) if re.fullmatch(r"[0-9]{1,9}", value, re.ASCII) else None


def hardware_verdict(
    mode: str = "install",
    mem_mb: int | None = None,
    cpus: int | None = None,
    disk_free_mb: float | None = None,
    disk_source: str = "the drive that holds Docker's data",
    docker_mem_mb: int | None = None,
    skip: bool = False,
    force_disk: bool = False,
    wsl: bool = False,
    computer_mem_mb: int | None = None,
) -> Verdict:
    """The decision (the same rules and words as preflight_hardware in host-preflight.sh). A value that could not be
    read is None and is a warning, never a failure. ``skip`` (the owner's choice to continue) covers memory and CPU;
    the disk floor is overridden by ``force_disk`` (the owner already chose to continue past the disk check).
    ``wsl``: Linux inside WSL, where the memory is the part Windows gives and not the computer's.
    ``computer_mem_mb``: inside WSL, the computer's own memory measured on the Windows side; when it meets the minimum,
    a smaller share for the distribution (down to WSL_MIN_SHARE_MB) is a warning."""
    result = Verdict()
    owner = "Windows gives this Linux distribution" if wsl else "This computer has"
    advice = WSL_MEMORY_ADVICE if wsl else ""
    kinds: list[str] = []
    if mem_mb is None:
        result.warnings.append(
            f"The memory of this computer could not be measured. {brand.name()} needs at least 8 GB (16 GB recommended)."
        )
    elif (
        mem_mb < MIN_MEM_MB
        and wsl
        and computer_mem_mb is not None
        and computer_mem_mb >= MIN_MEM_MB
        and mem_mb >= WSL_MIN_SHARE_MB
    ):
        result.warnings.append(
            f"Windows gives this Linux distribution {gb(mem_mb)} of the computer's {gb(computer_mem_mb)} and keeps the "
            f"rest for itself. {brand.name()} runs, but with 16 GB in the computer its services have more room."
        )
    elif mem_mb < MIN_MEM_MB:
        kinds.append("memory")
        result.problems.append(
            f"{owner} {gb(mem_mb)} of memory. {brand.name()} needs at least 8 GB (16 GB recommended); with "
            "less, its services are slow or are stopped by the system." + advice
        )
    elif mem_mb < RECOMMENDED_MEM_MB:
        result.warnings.append(
            f"{owner} {gb(mem_mb)} of memory. {brand.name()} runs with 8 GB, but 16 GB is recommended.{advice}"
        )
    if cpus is None:
        result.warnings.append(
            f"The number of CPU cores could not be read. {brand.name()} needs at least 4."
        )
    elif cpus < MIN_CPUS:
        kinds.append("cpu")
        result.problems.append(
            f"This computer has {cpus} CPU core(s). {brand.name()} needs at least 4."
        )
    if mode == "install":
        if disk_free_mb is None:
            result.warnings.append(
                f"The free disk space for Docker's data could not be measured. {brand.name()} needs at least 60 GB free."
            )
        elif disk_free_mb < MIN_DISK_MB:
            if force_disk:
                result.warnings.append(
                    f"Only {gb(disk_free_mb)} is free on {disk_source}; {brand.name()} needs at least 60 GB free for its "
                    "images, data and backups. Continuing because you chose to continue without the disk check."
                )
            else:
                kinds.append("disk")
                result.problems.append(
                    f"Only {gb(disk_free_mb)} is free on {disk_source}. {brand.name()} needs at least 60 GB free there for "
                    "its images, data and backups."
                )
    if (
        docker_mem_mb
        and docker_mem_mb < MIN_MEM_MB
        and (mem_mb is None or docker_mem_mb < mem_mb)
    ):
        result.warnings.append(
            f"Docker may use only {gb(docker_mem_mb)} of memory. Give it at least 8 GB (Docker Desktop: Settings > "
            "Resources)."
        )
    if mode != "install":
        result.warnings = result.problems + result.warnings
        result.problems = []
        return result
    if not result.problems:
        return result
    if "disk" not in kinds and skip:
        result.warnings = (
            result.problems
            + result.warnings
            + [
                f"Continuing below the minimum because you chose to continue (for use with {brand.name()} support only)."
            ]
        )
        result.problems = []
        return result
    result.blocking = True
    return result


def total_mem_mb() -> int | None:
    gib = total_ram_gb()
    return None if gib is None else int(gib * 1024)


def total_ram_gb() -> float | None:
    """Physical memory in GiB, or None when it cannot be read."""
    try:
        if sys.platform == "win32":

            class _MemoryStatus(ctypes.Structure):
                _fields_ = [
                    ("dwLength", ctypes.c_ulong),
                    ("dwMemoryLoad", ctypes.c_ulong),
                    ("ullTotalPhys", ctypes.c_ulonglong),
                    ("ullAvailPhys", ctypes.c_ulonglong),
                    ("ullTotalPageFile", ctypes.c_ulonglong),
                    ("ullAvailPageFile", ctypes.c_ulonglong),
                    ("ullTotalVirtual", ctypes.c_ulonglong),
                    ("ullAvailVirtual", ctypes.c_ulonglong),
                    ("sullAvailExtendedVirtual", ctypes.c_ulonglong),
                ]

            status = _MemoryStatus()
            status.dwLength = ctypes.sizeof(_MemoryStatus)
            if ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(status)):  # type: ignore[attr-defined]
                return status.ullTotalPhys / 1024**3
            return None
        if sys.platform == "darwin":
            completed = subprocess.run(  # nosec B603 B607 -- fixed argument list
                ["sysctl", "-n", "hw.memsize"],
                capture_output=True,
                text=True,
                timeout=10,
                check=False,
            )
            return (
                int(completed.stdout.strip()) / 1024**3
                if completed.returncode == 0
                else None
            )
        with open("/proc/meminfo", encoding="utf-8") as handle:
            for line in handle:
                if line.startswith("MemTotal:"):
                    return int(line.split()[1]) / 1024**2
    except (OSError, ValueError, AttributeError, subprocess.SubprocessError):
        return None
    return None


# ── Windows version ───────────────────────────────────────────────────────────


@dataclass
class WindowsVerdict:
    supported: bool
    is_server: bool
    label: str
    message: str


def windows_support_verdict(
    build: int, product_type: int, caption: str = ""
) -> WindowsVerdict:
    """product_type 1 = workstation, 2 = domain controller, 3 = server (as Windows reports it)."""
    is_server = product_type in (2, 3)
    label = caption.strip() or f"Windows build {build}"
    if build <= 0:
        return WindowsVerdict(True, is_server, label, "")
    if is_server:
        if build == 20348 or build >= 26100:
            return WindowsVerdict(
                True,
                True,
                label,
                f"{label} (supported).",
            )
        return WindowsVerdict(
            False,
            True,
            label,
            f"{label} is not supported yet. Supported: Windows 10 22H2, Windows 11, Windows Server 2022 and 2025.",
        )
    if build >= 19045:
        return WindowsVerdict(True, False, label, "")
    return WindowsVerdict(
        False,
        False,
        label,
        f"{label} is not supported yet. Supported: Windows 10 version 22H2 (update Windows to the latest version), "
        "Windows 11, Windows Server 2022 and 2025.",
    )


def windows_facts() -> tuple[int, int, str] | None:
    """(build, product type, caption) on Windows, None elsewhere."""
    if sys.platform != "win32":
        return None
    try:
        version = sys.getwindowsversion()  # type: ignore[attr-defined]
        build, product_type = int(version.build), int(version.product_type)
    except (AttributeError, ValueError):
        return None
    return build, product_type, windows_label(build, product_type)


def windows_label(build: int, product_type: int) -> str:
    """A plain name for a Windows build (the same names the PowerShell installer reads from Windows itself)."""
    if product_type in (2, 3):
        names = {
            17763: "Windows Server 2019",
            20348: "Windows Server 2022",
            26100: "Windows Server 2025",
        }
        return names.get(build, f"Windows Server (build {build})")
    if build >= 22000:
        return "Windows 11"
    if build == 19045:
        return "Windows 10 version 22H2"
    return f"Windows 10 (build {build})"


def windows_architecture() -> str:
    """The processor of this Windows computer: "arm64", "x64", or "" when it cannot be told. An x64 program running
    through emulation on Windows on ARM still gets "arm64" here (the native machine is asked, not the process)."""
    if sys.platform != "win32":
        return ""
    try:
        process_machine = ctypes.c_ushort(0)
        native_machine = ctypes.c_ushort(0)
        kernel32 = ctypes.windll.kernel32  # type: ignore[attr-defined]
        if kernel32.IsWow64Process2(
            kernel32.GetCurrentProcess(),
            ctypes.byref(process_machine),
            ctypes.byref(native_machine),
        ):
            known = {0xAA64: "arm64", 0x8664: "x64"}
            if native_machine.value in known:
                return known[native_machine.value]
    except (AttributeError, OSError):
        pass
    name = (
        os.environ.get("PROCESSOR_ARCHITEW6432")
        or os.environ.get("PROCESSOR_ARCHITECTURE")
        or ""
    ).lower()
    if name == "arm64":
        return "arm64"
    return "x64" if name in ("amd64", "x64") else ""


WINDOWS_ARM_MESSAGE = (
    f"This computer has an ARM processor (Windows on ARM). {brand.name()}'s images are built for x86_64 (Intel or AMD) "
    "only, so Docker cannot download them here and the installation cannot continue. Nothing was changed. Install "
    f"{brand.name()} on a computer with an Intel or AMD processor."
)


def windows_arch_message(architecture: str) -> str:
    """The plain message for Windows on ARM (the same words as Get-WindowsArchVerdict in host-preflight.ps1), or ''."""
    return WINDOWS_ARM_MESSAGE if architecture in ("arm64", "arm") else ""


# ── Docker itself (the same checks and words as preflight_docker_supported in host-preflight.sh) ──────────────────

DOCKER_MIN_ENGINE_MAJOR = 24
_ENGINE_DOCS = "https://docs.docker.com/engine/install/"
_INSTALL_SCRIPT_HINT = (
    "run bash install.sh --install-docker (it asks before it installs anything)"
)

ARCH_MESSAGE = (
    f"This computer's processor architecture is {{arch}}. {brand.name()}'s images are built for x86_64 (Intel or AMD) only; "
    f"ARM computers (arm64) are not supported yet. Install {brand.name()} on an x86_64 machine."
)
PODMAN_MESSAGE = (
    f"The 'docker' command on this computer is Podman's Docker emulation (podman-docker), not Docker. {brand.name()} "
    f"needs Docker Engine. Remove the podman-docker package and install Docker Engine (see {_ENGINE_DOCS}), or "
    f"{_INSTALL_SCRIPT_HINT}."
)
SNAP_MESSAGE = (
    f"Docker on this computer was installed as a snap package. {brand.name()} does not support the snap version of Docker "
    "(it cannot reach folders such as /opt and is updated outside your control). Remove it (sudo snap remove docker) "
    f"and install Docker Engine from Docker's own repository ({_ENGINE_DOCS}), or {_INSTALL_SCRIPT_HINT}."
)
ROOTLESS_MESSAGE = (
    f"Docker on this computer runs in rootless mode. {brand.name()} does not support rootless Docker yet (its web server "
    "needs ports 80 and 443, and two of its services need the standard Docker socket). Use the standard Docker "
    f"Engine service ({_ENGINE_DOCS})."
)
OLD_ENGINE_MESSAGE = (
    f"Docker Engine {{version}} is too old: {brand.name()} needs Docker Engine {{minimum}} or newer. Update Docker (Docker "
    f"Desktop: install the current version; Linux: {_ENGINE_DOCS}), then run the installer again."
)
WINDOWS_CONTAINERS_MESSAGE = (
    f"Docker is set to run Windows containers, but {brand.name()} runs Linux containers. In Docker Desktop, right-click "
    "its icon in the notification area and select 'Switch to Linux containers...', then run this installer again. "
    "If your Docker can only run Windows containers (for example Docker Engine installed directly on Windows "
    f"Server), install {brand.name()} with install.ps1 or the web installer instead: they prepare WSL 2 with Docker for "
    f"{brand.name()} by themselves."
)


@dataclass
class EngineVerdict:
    """kind: ok | arch | podman | snap | rootless | old | windows_containers."""

    kind: str = "ok"
    message: str = ""


def info_field(text: str, name: str) -> str:
    match = re.search(rf"(?m)^\s*{re.escape(name)}:\s*(\S.*?)\s*$", text)
    return match.group(1) if match else ""


def _security_options(text: str) -> str:
    """The lines under "Security Options:" in the text of ``docker info`` (one string)."""
    lines = text.splitlines()
    for index, line in enumerate(lines):
        if line.strip().startswith("Security Options:"):
            indent = len(line) - len(line.lstrip())
            block: list[str] = []
            for follow in lines[index + 1 :]:
                if follow.strip() and len(follow) - len(follow.lstrip()) <= indent:
                    break
                block.append(follow)
            return "\n".join(block)
    return ""


def docker_engine_verdict(
    info_text: str,
    *,
    system: str,
    machine: str = "",
    docker_version_text: str = "",
    docker_paths: str = "",
    nodocker_file: bool = False,
    docker_host: str = "",
) -> EngineVerdict:
    """What kind of Docker this is, read from the text of ``docker info`` and a few facts about the ``docker`` command.
    A fact that is not known is left empty and never makes a verdict: only what is seen can stop an installation."""
    if system == "Linux" and machine and machine.lower() not in ("x86_64", "amd64"):
        return EngineVerdict("arch", ARCH_MESSAGE.format(arch=machine))
    if (
        "podman" in docker_version_text.lower()
        or "podman" in docker_paths.lower()
        or nodocker_file
        or re.search(r"(?im)buildahVersion|podman\.sock|^\s*ociRuntime:", info_text)
    ):
        return EngineVerdict("podman", PODMAN_MESSAGE)
    if "/snap/" in docker_paths or "/snap/" in info_field(info_text, "Docker Root Dir"):
        return EngineVerdict("snap", SNAP_MESSAGE)
    if re.search(r"(?m)^\s*rootless\s*$", _security_options(info_text)) or re.match(
        r"^unix:///(var/)?run/user/", docker_host
    ):
        return EngineVerdict("rootless", ROOTLESS_MESSAGE)
    version = info_field(info_text, "Server Version")
    major = re.match(r"^[vV]?(\d+)\.", version)
    if major and int(major.group(1)) < DOCKER_MIN_ENGINE_MAJOR:
        return EngineVerdict(
            "old",
            OLD_ENGINE_MESSAGE.format(version=version, minimum=DOCKER_MIN_ENGINE_MAJOR),
        )
    if info_field(info_text, "OSType").lower() == "windows":
        return EngineVerdict("windows_containers", WINDOWS_CONTAINERS_MESSAGE)
    return EngineVerdict()


def docker_desktop_backend(operating_system: str, kernel_version: str) -> str:
    """ "wsl2", "hyperv", or "" when it cannot be told."""
    if "Docker Desktop" not in operating_system:
        return ""
    if re.search(r"(?i)WSL2|microsoft-standard", kernel_version):
        return "wsl2"
    return "hyperv" if kernel_version else ""


HYPERV_BACKEND_MESSAGE = (
    f"Docker Desktop is using its Hyper-V engine, not the WSL 2 based engine {brand.name()} is tested with. In Docker "
    "Desktop open Settings > General, turn on 'Use the WSL 2 based engine', select 'Apply & restart', then check again."
)


# ── Ports ─────────────────────────────────────────────────────────────────────


@dataclass
class PublishedPort:
    port: int
    address: str
    service: str


_SERVICE = re.compile(r"^  ([A-Za-z0-9_.-]+):\s*$")
_PORT_ITEM = re.compile(r'^\s+-\s*"?([^"]+)"?\s*$')
_VARIABLE = re.compile(r"\$\{([A-Za-z_][A-Za-z0-9_]*)(:?-([^}]*))?\}")


def published_ports(compose_text: str, env_text: str = "") -> list[PublishedPort]:
    """The host ports docker-compose.yml publishes for the services that start by default (a service with a
    ``profiles:`` entry is optional and skipped). ``${VAR:-default}`` is read from .env, else its default."""
    env: dict[str, str] = {}
    for line in env_text.splitlines():
        match = re.match(r"^([A-Za-z_][A-Za-z0-9_]*)=(.*)$", line)
        if match:
            env[match.group(1)] = match.group(2).strip().strip("\"'")
    result: list[PublishedPort] = []
    pending: list[PublishedPort] = []
    in_services = False
    service = ""
    optional = False
    in_ports = False

    def flush() -> None:
        if service and not optional:
            result.extend(pending)
        pending.clear()

    for raw in compose_text.splitlines():
        line = raw.rstrip()
        if line and not line[0].isspace():
            flush()
            in_services = bool(re.match(r"^services:\s*$", line))
            service = ""
            continue
        if not in_services or re.match(r"^\s*(#|$)", line):
            continue
        service_match = _SERVICE.match(line)
        if service_match:
            flush()
            service, optional, in_ports = service_match.group(1), False, False
            continue
        if line.startswith("    profiles:"):
            optional = True
            continue
        if re.match(r"^    ports:\s*$", line):
            in_ports = True
            continue
        if re.match(r"^    \S", line):
            in_ports = False
            continue
        item = _PORT_ITEM.match(line)
        if in_ports and item:
            spec = _VARIABLE.sub(
                lambda m: env.get(m.group(1)) or (m.group(3) or ""), item.group(1)
            )
            parts = spec.split(":")
            address, host_port = "", ""
            if len(parts) == 3:
                address, host_port = parts[0], parts[1]
            elif len(parts) == 2:
                host_port = parts[0]
            host_port = host_port.split("/")[0]
            if host_port.isdigit() and 0 < int(host_port) <= 65535:
                pending.append(PublishedPort(int(host_port), address, service))
    flush()
    return result


@dataclass
class PortState:
    port: int
    in_use: bool | None
    who: str = ""
    own: bool = False
    key: str = ""


def port_purpose(port: int) -> str:
    return (
        f"the {brand.name()} web server"
        if port in (80, 443)
        else f"a service of {brand.name()}"
    )


def port_conflict_verdict(states: list[PortState]) -> tuple[list[str], list[str]]:
    """(problems, warnings) in plain words; every port held by another program stops the installation."""
    problems: list[str] = []
    warnings: list[str] = []
    for state in states:
        if state.own:
            continue
        if state.in_use is None:
            warnings.append(f"Could not check whether port {state.port} is free.")
            continue
        if not state.in_use:
            continue
        who = state.who or "another program"
        key = f" (or choose another port with {state.key} in .env)" if state.key else ""
        problems.append(
            f"Port {state.port} is already used by {who} on this computer. It is needed by "
            f"{port_purpose(state.port)}. Stop or move that program{key}, then run the installer again."
        )
    return problems, warnings


_ADDRESS_IN_USE = {errno.EADDRINUSE, 10048}  # 10048 = WSAEADDRINUSE


def port_in_use(port: int, address: str = "") -> bool | None:
    """True when another program holds the port, None when this account may not open it (below 1024 without
    administrator rights on Linux), so it cannot be told."""
    bind_to = address or "0.0.0.0"  # nosec B104 -- a probe that closes at once, never serves anything
    probe = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    try:
        if sys.platform == "win32":
            probe.setsockopt(socket.SOL_SOCKET, socket.SO_EXCLUSIVEADDRUSE, 1)  # type: ignore[attr-defined]
        probe.bind((bind_to, port))
        return False
    except OSError as exc:
        if exc.errno in _ADDRESS_IN_USE or getattr(exc, "winerror", None) == 10048:
            return True
        return None
    finally:
        probe.close()


def port_holder(port: int) -> str:
    """ "<program> (process <id>)" for the program listening on the port, or "" when it cannot be found."""
    try:
        if sys.platform == "win32":
            command = [
                "powershell",
                "-NoProfile",
                "-NonInteractive",
                "-Command",
                f"$c = Get-NetTCPConnection -State Listen -LocalPort {int(port)} -ErrorAction Stop | "
                'Select-Object -First 1; "$((Get-Process -Id $c.OwningProcess).ProcessName) (process '
                '$($c.OwningProcess))"',
            ]
        elif sys.platform == "darwin":
            command = ["lsof", "-nP", f"-iTCP:{int(port)}", "-sTCP:LISTEN"]
        else:
            command = ["ss", "-ltnpH", f"sport = :{int(port)}"]
        completed = subprocess.run(  # nosec B603 -- fixed argument list, port is an int
            command, capture_output=True, text=True, timeout=15, check=False
        )
    except (OSError, subprocess.SubprocessError):
        return ""
    out = completed.stdout.strip()
    if not out or completed.returncode != 0:
        return ""
    if sys.platform == "win32":
        return out.splitlines()[0].strip()
    if sys.platform == "darwin":
        rows = out.splitlines()
        parts = rows[1].split() if len(rows) > 1 else []
        return f"{parts[0]} (process {parts[1]})" if len(parts) > 1 else ""
    match = re.search(r'users:\(\("([^"]+)",pid=([0-9]+)', out)
    return f"{match.group(1)} (process {match.group(2)})" if match else ""


def own_published_ports(run: Callable[[list[str]], tuple[int, list[str]]]) -> set[int]:
    """The host ports this installation's own containers (erezagent_*) publish."""
    code, lines = run(["ps", "--filter", "name=^erezagent_", "--format", "{{.Ports}}"])
    if code != 0:
        return set()
    return {int(p) for line in lines for p in re.findall(r":([0-9]+)->", line)}


def _env_port(env_text: str, key: str, default: int) -> int:
    match = None
    for match in re.finditer(rf"(?m)^{key}=(.*)$", env_text):
        pass
    value = match.group(1).strip().strip("\"'") if match else ""
    return int(value) if value.isdigit() and 0 < int(value) < 65536 else default


def check_ports(
    compose_text: str,
    env_text: str = "",
    *,
    in_use: Callable[[int, str], bool | None] = port_in_use,
    holder: Callable[[int], str] = port_holder,
    docker: Callable[[list[str]], tuple[int, list[str]]] | None = None,
) -> list[PortState]:
    from compose_project import run_docker

    run = docker or run_docker
    own = own_published_ports(run)
    api_port = _env_port(env_text, "API_PORT", 8000)
    frontend_port = _env_port(env_text, "FRONTEND_PORT", 3000)
    states: list[PortState] = []
    seen: set[int] = set()
    for published in published_ports(compose_text, env_text):
        if published.port in seen:
            continue
        seen.add(published.port)
        key = (
            "API_PORT"
            if published.port == api_port
            else "FRONTEND_PORT"
            if published.port == frontend_port
            else ""
        )
        if published.port in own:
            states.append(PortState(published.port, True, own=True, key=key))
            continue
        busy = in_use(published.port, published.address)
        states.append(
            PortState(
                published.port, busy, holder(published.port) if busy else "", key=key
            )
        )
    return states


# ── Backup folder ─────────────────────────────────────────────────────────────


@dataclass
class BackupFolder:
    ok: bool
    path: str = ""
    message: str = ""
    warning: str = ""


_BACKUP_CHARS = re.compile(r"^([A-Za-z]:)?[A-Za-z0-9._/\\ -]+$")
_POSIX_SYSTEM = (
    "/bin",
    "/boot",
    "/dev",
    "/etc",
    "/lib",
    "/lib64",
    "/proc",
    "/run",
    "/sbin",
    "/sys",
    "/usr",
    "/var",
    "/tmp",  # nosec B108 -- refused as a backup folder, never written to
)


# Inside WSL on Windows (the installer that the Windows installer starts there), a Windows path is accepted for a
# folder: D:\ErezAgent\backups is used as /mnt/d/ErezAgent/backups. The same rules as backup_folder_local_path and
# backup_folder_on_windows in lib/backup-folder.sh.
BACKUP_FOLDER_APP_UID = 100
BACKUP_FOLDER_APP_GID = 101
_WINDOWS_SYSTEM_PREFIXES = ("/windows/", "/program files/", "/programdata/")


def _mount_root(env: dict[str, str] | None = None) -> str:
    return (os.environ if env is None else env).get(
        "EREZAGENT_WSL_MOUNT_ROOT"
    ) or "/mnt"


def windows_path_to_wsl(
    path: str, env: dict[str, str] | None = None
) -> tuple[str, int]:
    """(``/mnt/<drive>/...``, 0) for a full path on a Windows drive (D:\\a\\b, D:/a/b, \\\\?\\D:\\a); ("", 2) for a
    network path (\\\\server\\share); ("", 1) for anything else. Pure text."""
    value = path.replace("\\", "/")
    if re.match(r"^//[?.]/[A-Za-z]:/", value):
        value = value[4:]
    elif value.startswith("//"):
        return "", 2
    if not re.match(r"^[A-Za-z]:/", value):
        return "", 1
    rest = re.sub(r"/+", "/", value[2:]).rstrip("/")
    return f"{_mount_root(env)}/{value[0].lower()}{rest}", 0


def backup_folder_local_path(answer: str, in_wsl: bool | None = None) -> str:
    """The path to use and to save for an answer: inside WSL a Windows path is translated, anything else is kept."""
    if in_wsl is None:
        in_wsl = disk_preflight.host_is_wsl()
    if in_wsl:
        translated, code = windows_path_to_wsl(answer)
        if code == 0:
            return translated
    return answer


def _app_can_write(path: str) -> bool | None:
    """Can the application's own user (uid 100, gid 101 in its containers) write a file there? None when it cannot
    be tested here (not running as root, or setpriv is missing)."""
    geteuid = getattr(os, "geteuid", None)
    if geteuid is None or geteuid() != 0 or shutil.which("setpriv") is None:
        return None
    try:
        done = subprocess.run(  # noqa: S603  # nosec B603 B607 -- fixed argument list, the path is an argument
            [
                "setpriv",
                "--reuid",
                str(BACKUP_FOLDER_APP_UID),
                "--regid",
                str(BACKUP_FOLDER_APP_GID),
                "--clear-groups",
                "sh",
                "-c",
                'f="$1/.erezagent-write-test-$$"; echo ok > "$f" && rm -f "$f"',
                "sh",
                path,
            ],
            capture_output=True,
            timeout=30,
            check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return False
    return done.returncode == 0


def _windows_folder_problem(
    path: str, env: dict[str, str] | None = None
) -> tuple[str, bool]:
    """Inside WSL, the rules for a folder on a Windows drive: (problem or "", whether this call created it). Any
    other path passes at once."""
    root = _mount_root(env)
    match = re.match(rf"^{re.escape(root)}/([a-z])(/.*)?$", path)
    if not match:
        return "", False
    drive, rest = match.group(1), match.group(2) or ""
    mounts = (os.environ if env is None else env).get(
        "EREZAGENT_PROC_MOUNTS_FILE"
    ) or "/proc/mounts"
    try:
        mounted = any(
            len(fields) > 1 and fields[1] == f"{root}/{drive}"
            for fields in (
                line.split()
                for line in Path(mounts)
                .read_text(encoding="utf-8", errors="replace")
                .splitlines()
            )
        )
    except OSError:
        mounted = False
    if not mounted:
        return (
            f"Drive {drive.upper()}: of Windows is not available here. Connect the drive and restart this Linux "
            "distribution, or choose a folder on another drive."
        ), False
    lower = rest.lower() + "/"
    if "/../" in lower or "/./" in lower:
        return (
            "Enter the full path of the folder without . or .. parts, for example D:\\ErezAgent\\backups.",
            False,
        )
    if lower in ("/", "//") or lower.startswith(_WINDOWS_SYSTEM_PREFIXES):
        return (
            "That is the top of a drive or a Windows system folder. Choose a folder of its own, for example "
            "D:\\ErezAgent\\backups."
        ), False
    created = False
    if not Path(path).is_dir():
        try:
            Path(path).mkdir(parents=True)
        except OSError:
            return (
                f"The folder {path} could not be created (no permission, or the drive is read-only). Create it in "
                "Windows or choose another folder."
            ), False
        created = True
        try:
            os.chown(path, BACKUP_FOLDER_APP_UID, BACKUP_FOLDER_APP_GID)  # type: ignore[attr-defined]
        except (AttributeError, OSError):
            pass
    if _app_can_write(path) is False:
        return (
            f"The application could not write a test file to {path}. Give your Windows account permission to change "
            "that folder, check that the drive is not read-only or full, or choose another folder."
        ), created
    return "", created


def validate_backup_host_path(raw: str, in_wsl: bool | None = None) -> BackupFolder:
    """The same rules as backup-folder.sh (plus Windows drive letters): ./backups or a full path, only letters,
    digits, space and . _ - / \\ (written unquoted into .env and used in a compose volume), not a system folder,
    creatable and writable by this account. Less than 20 GB free is a warning. Inside WSL a Windows path is used as
    /mnt/<drive>/... and the application's own user must be able to write there."""
    if not raw:
        return BackupFolder(
            False,
            message=f"Enter a folder, or leave it empty for the default ({BACKUP_FOLDER_DEFAULT}).",
        )
    if in_wsl is None:
        in_wsl = disk_preflight.host_is_wsl()
    if in_wsl:
        translated, code = windows_path_to_wsl(raw)
        if code == 2:
            return BackupFolder(
                False,
                message=f"{raw} is a network path, which this installation cannot use. Choose a folder on a drive "
                "of this computer, for example D:\\ErezAgent\\backups.",
            )
        if code == 0:
            if not _BACKUP_CHARS.match(translated):
                return BackupFolder(
                    False,
                    message="That folder name cannot be used: only letters, digits, space and . _ - / \\ are allowed.",
                )
            problem, _ = _windows_folder_problem(translated)
            if problem:
                return BackupFolder(False, message=problem)
            raw = translated
    if not _BACKUP_CHARS.match(raw):
        return BackupFolder(
            False,
            message="That folder name cannot be used: only letters, digits, space and . _ - / \\ are allowed (no $, #, "
            "quotes, or a colon other than after a drive letter).",
        )
    if raw != raw.strip():
        return BackupFolder(
            False, message="The folder name may not start or end with a space."
        )
    normalised = raw.replace("\\", "/")
    if normalised.rstrip("/") == BACKUP_FOLDER_DEFAULT:
        return BackupFolder(True, BACKUP_FOLDER_DEFAULT)
    if not re.match(r"^([A-Za-z]:/|/)", normalised):
        return BackupFolder(
            False,
            message="Enter the full path of the folder, for example D:\\ErezAgent\\backups or /var/backups/erezagent, or "
            f"leave it empty for the default ({BACKUP_FOLDER_DEFAULT}, inside the installation folder).",
        )
    trimmed = normalised.rstrip("/")
    lower = trimmed.lower()
    system_roots = [
        (os.environ.get(name) or "").replace("\\", "/").rstrip("/").lower()
        for name in ("SystemRoot", "ProgramFiles", "ProgramFiles(x86)", "ProgramData")
    ]
    is_system = (
        re.match(r"^[a-z]:$", lower) is not None
        or lower == ""
        or lower in _POSIX_SYSTEM
    )
    is_system = is_system or any(
        root and (lower == root or lower.startswith(root + "/"))
        for root in system_roots
    )
    if is_system:
        return BackupFolder(
            False,
            message=f"{raw} is a system folder. Choose a folder of its own, for example D:\\ErezAgent\\backups or "
            "/var/backups/erezagent.",
        )
    folder = Path(raw)
    try:
        folder.mkdir(parents=True, exist_ok=True)
    except OSError:
        return BackupFolder(
            False,
            message=f"The folder {raw} could not be created (no permission, or the disk or share is not available). "
            "Create it yourself or choose another folder.",
        )
    probe = folder / f".erezagent-write-test-{uuid.uuid4().hex}"
    try:
        probe.write_text("ok", encoding="utf-8")
        probe.unlink()
    except OSError:
        return BackupFolder(
            False,
            message=f"This account cannot write to {raw}. Choose a folder you can write to, or give this account "
            "access first.",
        )
    warning = ""
    try:
        free_mb = shutil.disk_usage(folder).free / 1024**2
    except OSError:
        free_mb = None
    if free_mb is not None and free_mb < BACKUP_FOLDER_MIN_FREE_MB:
        warning = (
            f"Only {gb(free_mb)} is free where {raw} is. Backups and recovery points need room for about twice the "
            "size of your data; 20 GB or more is recommended."
        )
    return BackupFolder(True, trimmed, warning=warning)


# ── Downloads ─────────────────────────────────────────────────────────────────

_DISK_FULL = re.compile(
    r"(?i)no space left on device|not enough space on the disk|disk quota exceeded"
)
_NETWORK = re.compile(
    r"(?i)i/o timeout|TLS handshake timeout|connection reset|connection refused|no such host|"
    r"temporary failure in name resolution|network is unreachable|unexpected EOF|dial tcp|"
    r"context deadline exceeded|net/http"
)
PULL_RETRY_DELAYS = (15, 45)


def pull_failure_kind(lines: list[str]) -> str:
    text = "\n".join(lines)
    if _DISK_FULL.search(text):
        return "disk_full"
    if _NETWORK.search(text):
        return "network"
    return "other"


def pull_failure_message(kind: str, version: str) -> str:
    if kind == "disk_full":
        return (
            f"Could not download the v{version} images: the disk Docker uses is full. Nothing was started. Free some "
            "space (docker system df shows what Docker uses), then select Retry."
        )
    if kind == "network":
        return (
            f"Could not download the v{version} images: the internet connection dropped or is too slow. Nothing was "
            "started. Check the connection, then select Retry; parts already downloaded are kept."
        )
    return (
        f"Could not download the v{version} images (see Docker's message above). Nothing was started. Select Retry; "
        "if it keeps failing, send the message above to your provider."
    )


def free_mb_for(path: Path) -> float | None:
    try:
        return shutil.disk_usage(path).free / 1024**2
    except OSError:
        return None


def cpu_count() -> int | None:
    return os.cpu_count()
