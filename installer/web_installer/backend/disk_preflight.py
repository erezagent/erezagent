"""Free-disk preflight for the web installer and setup.py.

Python counterpart to installer/lib/disk-preflight.sh and .ps1; the three behave
the same. It runs BEFORE the images are downloaded and fails with a clear
message instead of letting ``docker compose pull`` run out of space half way. It
never blocks when the free space cannot be measured, and ``force`` always
overrides it.

Measured: the free space of the disk Docker stores its images on, as the daemon
sees it. A Linux daemon on this host: the Docker data root
(``docker info --format '{{.DockerRootDir}}'``). Docker Desktop, or a data root
that is not visible here: ``df`` inside a container of an image that is already
on this host (``--pull=never``, nothing is downloaded), plus - for Docker
Desktop - the drive that holds its data when the default folder exists; the
smaller value wins.

Inside WSL on Windows Docker's storage is a virtual disk, so the free space of the Windows
drive it lives on counts when it is smaller: the Windows script measures it and passes it in
the process variable EREZAGENT_HOST_FREE_MB (megabytes). Without it the check works as on any
Linux and adds one sentence.

Needed: the sum of ``disk_mb`` from images-manifest.json for the compose images
that are not already on this host, plus a 25% margin. A missing manifest, or one
from an older release without those fields, falls back to constants (about 12 GB
for the seven compose images). The Android image is never part of the web
installer or setup.py download: the sandbox downloads it on first use.

An image whose new tag is not on this host is still not downloaded when the
release re-tags an unchanged image: if an older image of the same name is on
this host, the registry is asked for the digest of the new tag
(``docker buildx imagetools inspect <image>:<version> --format
'{{.Manifest.Digest}}'``, 30 seconds at most), and the image counts as present
when that digest is one of the local image's repo digests. Any error, a timeout
or being offline keeps the full estimate for that image; after the first failed
question the registry is not asked again in the same check.
"""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
from collections.abc import Callable, Mapping, Sequence
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any
import brand

REGISTRY = "ghcr.io/erezrozenbaum"
# (key in images-manifest.json, image name) of every docker-compose.yml image
# that is pulled from the ErezAgent registry.
COMPOSE_IMAGES: tuple[tuple[str, str], ...] = (
    ("api", "api"),
    ("worker", "worker"),
    ("connector_service", "connector"),
    ("security_service", "security"),
    ("frontend", "frontend"),
    ("sandbox_executor", "sandbox-executor"),
    ("doc_renderer", "doc-renderer"),
    ("data_gateway", "data-gateway"),
)
COMPOSE_FALLBACK_MB = 1756  # per image, the eight images are about 14 GB
# The data gateway image exists from this release on: an older release (a recovery onto the
# release a recovery point was made with) has no such image to download.
DATA_GATEWAY_IMAGE = "data-gateway"
DATA_GATEWAY_FIRST_RELEASE = (4, 117, 0)


def _older_than_data_gateway(version: str) -> bool:
    """True for an x.y.z release before the data gateway; anything else is treated as current."""
    parts = version.split(".")
    return (
        len(parts) == 3
        and all(part.isdigit() for part in parts)
        and tuple(int(part) for part in parts) < DATA_GATEWAY_FIRST_RELEASE
    )


MARGIN_PERCENT = 125
_VERSION_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$")
_HELPER_IMAGE_RE = re.compile(r"^(alpine|busybox|redis|debian|ubuntu):[^<]")
_DIGEST_RE = re.compile(r"^sha256:[0-9a-f]{64}$")
REGISTRY_TIMEOUT_SECONDS = 30

# Runs ``docker <args>`` (the args after "docker") and returns (exit code was 0,
# output lines). Tests replace it.
DockerRunner = Callable[[list[str]], tuple[bool, list[str]]]
# Free bytes of the drive a path is on, or None. Tests replace it.
HostFreeBytes = Callable[[Path], int | None]


def run_docker(args: list[str], timeout: int = 60) -> tuple[bool, list[str]]:
    """Run docker with a time limit; never raises."""
    try:
        result = subprocess.run(
            ["docker", *args],
            capture_output=True,
            text=True,
            timeout=timeout,
            check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return False, []
    return result.returncode == 0, result.stdout.splitlines()


def run_docker_registry(args: list[str]) -> tuple[bool, list[str]]:
    """Run a docker command that asks the registry, with a shorter time limit."""
    return run_docker(args, REGISTRY_TIMEOUT_SECONDS)


def host_free_bytes(path: Path) -> int | None:
    try:
        return shutil.disk_usage(path).free
    except OSError:
        return None


@dataclass
class PreflightResult:
    """Outcome of one check. ``ok`` is False only when there is not enough room
    and ``force`` was not given; ``lines`` is the message, one line per entry.
    ``notice_lines`` is the number of leading lines that only say which images are
    not downloaded again; ``headline`` is the line after them, the one that
    states the result (and, on a failure, the issue)."""

    ok: bool
    required_mb: int
    free_mb: int | None
    source: str
    lines: list[str] = field(default_factory=list)
    notice_lines: int = 0

    @property
    def headline(self) -> str:
        return (
            self.lines[self.notice_lines] if len(self.lines) > self.notice_lines else ""
        )


def format_gb(megabytes: float) -> str:
    return f"{megabytes / 1024:.1f} GB"


def load_manifest(path: Path | None) -> dict[str, Any]:
    """The parsed images-manifest.json, or {} when it is missing or unreadable."""
    if path is None:
        return {}
    try:
        data = json.loads(path.read_text(encoding="utf-8-sig"))
    except (OSError, ValueError):
        return {}
    return data if isinstance(data, dict) else {}


def manifest_image_mb(
    manifest: dict[str, Any], key: str, name: str, field_name: str
) -> int | None:
    """A positive integer field of an image entry (by manifest key, then by image
    name), or None."""
    images = manifest.get("images")
    if not isinstance(images, dict):
        return None
    entry = images.get(key) or images.get(name)
    if not isinstance(entry, dict):
        return None
    value = entry.get(field_name)
    if isinstance(value, bool) or not isinstance(value, int) or value <= 0:
        return None
    return value


def missing_compose_images(
    version: str, run: DockerRunner = run_docker, only: Sequence[str] = ()
) -> list[tuple[str, str]]:
    """(key, name) of the compose images of this version that are not on this
    host yet. ``only`` restricts the check to those image names."""
    missing: list[tuple[str, str]] = []
    for key, name in COMPOSE_IMAGES:
        if only and name not in only:
            continue
        if name == DATA_GATEWAY_IMAGE and _older_than_data_gateway(version):
            continue
        present, _ = run(["image", "inspect", f"{REGISTRY}/erezagent-{name}:{version}"])
        if not present:
            missing.append((key, name))
    return missing


def unchanged_compose_images(
    version: str,
    missing: Sequence[tuple[str, str]],
    run: DockerRunner = run_docker,
    registry_run: DockerRunner = run_docker_registry,
) -> tuple[list[tuple[str, str]], list[tuple[str, str]]]:
    """Split the images whose new tag is not on this host into (still to download,
    unchanged).

    An image is unchanged when an older image of the same name is on this host
    and the registry says the new tag is the very same image: its digest is one
    of the local image's repo digests. Any doubt (no local image, offline, an
    error, an unreadable answer) keeps the image in the download list, and after
    the first failed registry question the registry is not asked again.
    """
    to_download: list[tuple[str, str]] = []
    unchanged: list[tuple[str, str]] = []
    registry_failed = False
    for key, name in missing:
        repo = f"{REGISTRY}/erezagent-{name}"
        local = _local_digests(repo, version, run)
        if registry_failed or not local:
            to_download.append((key, name))
            continue
        asked, answer = registry_run(
            [
                "buildx",
                "imagetools",
                "inspect",
                f"{repo}:{version}",
                "--format",
                "{{.Manifest.Digest}}",
            ]
        )
        digest = "".join(answer).strip() if asked else ""
        if not _DIGEST_RE.match(digest):
            registry_failed = True
            to_download.append((key, name))
        elif digest in local:
            unchanged.append((key, name))
        else:
            to_download.append((key, name))
    return to_download, unchanged


def _local_digests(repo: str, version: str, run: DockerRunner) -> set[str]:
    """The repo digests of the images of this name that are on this host (any
    tag but the new one)."""
    listed, lines = run(
        [
            "image",
            "ls",
            "--format",
            "{{.Repository}}:{{.Tag}}",
            "--filter",
            f"reference={repo}",
        ]
    )
    if not listed:
        return set()
    candidates = [
        line.strip()
        for line in lines
        if line.strip().startswith(f"{repo}:")
        and len(line.strip()) > len(repo) + 1
        and line.strip() not in (f"{repo}:<none>", f"{repo}:{version}")
    ]
    if not candidates:
        return set()
    inspected, digests = run(
        [
            "image",
            "inspect",
            "--format",
            "{{range .RepoDigests}}{{println .}}{{end}}",
            *candidates,
        ]
    )
    if not inspected:
        return set()
    return {line.strip().split("@", 1)[1] for line in digests if "@" in line}


def required_mb(missing: Sequence[tuple[str, str]], manifest: dict[str, Any]) -> int:
    """Size of the images to download plus the margin; 0 for nothing to download."""
    total = 0
    for key, name in missing:
        total += (
            manifest_image_mb(manifest, key, name, "disk_mb") or COMPOSE_FALLBACK_MB
        )
    return total * MARGIN_PERCENT // 100


def _df_mb(lines: Sequence[str]) -> int | None:
    """Free megabytes from ``df -Pk`` output lines."""
    if len(lines) < 2:
        return None
    fields = lines[1].split()
    if len(fields) >= 4 and fields[3].isdigit():
        return int(fields[3]) // 1024
    return None


def _free_in_daemon(run: DockerRunner) -> int | None:
    """Free megabytes inside Docker's disk, read from a container of an image
    that is already on this host (``--pull=never``: nothing is downloaded)."""
    listed, images = run(["image", "ls", "--format", "{{.Repository}}:{{.Tag}}"])
    if not listed:
        return None
    helper = next((i for i in images if _HELPER_IMAGE_RE.match(i)), None)
    if helper is None:
        return None
    ran, output = run(
        [
            "run",
            "--rm",
            "--pull=never",
            "--network",
            "none",
            "--entrypoint",
            "df",
            helper,
            "-Pk",
            "/",
        ]
    )
    return _df_mb(output) if ran else None


def _desktop_data_dir(env: dict[str, str] | None = None) -> Path | None:
    """The folder that holds Docker Desktop's disk image when it is in its
    default place (so the drive it sits on can be measured), else None."""
    environment = os.environ if env is None else env
    candidates: list[Path] = []
    local_app_data = environment.get("LOCALAPPDATA")
    if local_app_data:
        candidates += [
            Path(local_app_data) / "Docker" / "wsl",
            Path(local_app_data) / "Docker",
        ]
    home = environment.get("HOME") or environment.get("USERPROFILE")
    if home:
        candidates += [
            Path(home) / "Library/Containers/com.docker.docker/Data/vms/0/data",
            Path(home) / ".docker/desktop/vms/0/data",
        ]
    return next((c for c in candidates if c.is_dir()), None)


WINDOWS_SOURCE = f"the Windows drive that holds {brand.name()}'s data"
WINDOWS_NOTE = (
    "This is Linux inside WSL: the free space shown is that of its virtual disk. Check in Windows "
    "that the drive that holds it has as much room."
)


def host_is_wsl(env: Mapping[str, str] | None = None) -> bool:
    """This Linux runs inside Windows Subsystem for Linux (the same test as host_is_wsl in
    lib/docker-prereq.sh; EREZAGENT_PROC_VERSION_FILE stands in for /proc/version in a test)."""
    environment = os.environ if env is None else env
    if not sys.platform.startswith("linux"):
        return False
    if environment.get("WSL_DISTRO_NAME"):
        return True
    try:
        version = Path(
            environment.get("EREZAGENT_PROC_VERSION_FILE") or "/proc/version"
        ).read_text(encoding="utf-8", errors="replace")
    except OSError:
        return False
    return "microsoft" in version.lower()


def windows_free_mb(env: Mapping[str, str] | None = None) -> int | None:
    """The free megabytes of the Windows drive as the Windows script measured them, or None when
    the variable is missing or is not a plain number."""
    environment = os.environ if env is None else env
    value = environment.get("EREZAGENT_HOST_FREE_MB", "")
    return int(value) if re.fullmatch(r"[0-9]{1,12}", value, re.ASCII) else None


def free_mb(
    run: DockerRunner = run_docker,
    host_free: HostFreeBytes = host_free_bytes,
    env: dict[str, str] | None = None,
) -> tuple[int | None, str]:
    """(free megabytes, what was measured); (None, "") when it cannot be measured. Inside WSL with
    its own Docker Engine the free space of the Windows drive counts when it is smaller."""
    ok, os_lines = run(["info", "--format", "{{.OperatingSystem}}"])
    if ok and "Docker Desktop" in " ".join(os_lines):
        value = _free_in_daemon(run)
        source = "Docker Desktop's disk"
        data_dir = _desktop_data_dir(env)
        host_bytes = host_free(data_dir) if data_dir is not None else None
        if host_bytes is not None:
            host_mb = host_bytes // (1024 * 1024)
            if value is None or host_mb < value:
                value = host_mb
                source = f"the drive that holds Docker Desktop's data ({data_dir})"
        return (value, source) if value is not None else (None, "")
    value, source = _engine_free_mb(run, host_free)
    windows = windows_free_mb(env) if host_is_wsl(env) else None
    if windows is not None and (value is None or windows < value):
        return windows, WINDOWS_SOURCE
    return value, source


def _engine_free_mb(
    run: DockerRunner, host_free: HostFreeBytes
) -> tuple[int | None, str]:
    """Free megabytes of Docker Engine's storage, and what was measured."""
    ok, root_lines = run(["info", "--format", "{{.DockerRootDir}}"])
    root = root_lines[0].strip() if ok and root_lines else ""
    if root and Path(root).is_dir():
        root_bytes = host_free(Path(root))
        if root_bytes is not None:
            return root_bytes // (1024 * 1024), f"Docker's storage, {root}"
    value = _free_in_daemon(run)
    return (value, "Docker's storage") if value is not None else (None, "")


def check(
    version: str,
    *,
    force: bool = False,
    manifest_path: Path | None = None,
    only: Sequence[str] = (),
    run: DockerRunner = run_docker,
    host_free: HostFreeBytes = host_free_bytes,
    env: dict[str, str] | None = None,
    registry_run: DockerRunner | None = None,
) -> PreflightResult:
    """Is there room for the images of ``version`` that are not on this host yet?

    ``ok`` is True when they fit, when nothing has to be downloaded, when the free
    space cannot be measured, or when ``force`` is set."""
    if not _VERSION_RE.match(version):
        raise ValueError("Invalid image version.")
    missing = missing_compose_images(version, run, only)
    if registry_run is None:
        registry_run = run_docker_registry if run is run_docker else run
    missing, unchanged = unchanged_compose_images(version, missing, run, registry_run)
    needed = required_mb(missing, load_manifest(manifest_path))
    notice = (
        [
            f"Disk space: {len(unchanged)} image(s) of v{version} are identical to the "
            "ones already on this host and are not downloaded again."
        ]
        if unchanged
        else []
    )
    if needed == 0:
        return PreflightResult(
            True,
            0,
            None,
            "",
            [
                *notice,
                f"Disk space: every image for v{version} is already on this host, nothing to download.",
            ],
            notice_lines=len(notice),
        )
    need = format_gb(needed)
    free, source = free_mb(run, host_free, env)
    note: list[str] = []
    if (
        source != "Docker Desktop's disk"
        and "Docker Desktop's data" not in source
        and windows_free_mb(env) is None
        and host_is_wsl(env)
    ):
        note = [f"Disk space: {WINDOWS_NOTE}"]
    if free is None:
        return PreflightResult(
            True,
            needed,
            None,
            "",
            [
                *notice,
                "Disk space: could not measure the free space Docker has. "
                f"About {need} is needed for the download; continuing.",
                *note,
            ],
            notice_lines=len(notice),
        )
    have = format_gb(free)
    if free >= needed:
        return PreflightResult(
            True,
            needed,
            free,
            source,
            [
                *notice,
                f"Disk space: {have} free on {source}, about {need} needed for the download.",
                *note,
            ],
            notice_lines=len(notice),
        )
    if force:
        return PreflightResult(
            True,
            needed,
            free,
            source,
            [
                *notice,
                f"Disk space: only {have} is free on {source} and about {need} is needed. "
                "Continuing because the disk check was skipped.",
                *note,
            ],
            notice_lines=len(notice),
        )
    advice = (
        "Free some space on that drive in Windows and run this again. Removing images here does "
        "not give space back to Windows by itself."
        if source == WINDOWS_SOURCE
        else "Free some space (remove containers and images you no longer need, or move "
        "Docker's data to a larger disk) and run this again."
    )
    return PreflightResult(
        False,
        needed,
        free,
        source,
        [
            *notice,
            f"Not enough free disk space: about {need} is needed for the download, "
            f"but only {have} is free on {source}. Nothing was changed.",
            "  To see what Docker uses: docker system df",
            f"  {advice} After a successful upgrade "
            f"{brand.name()} removes its own images of older versions and keeps the current and "
            "the previous version.",
            "  To continue anyway: skip the disk check.",
            *note,
        ],
        notice_lines=len(notice),
    )
