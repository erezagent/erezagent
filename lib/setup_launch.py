"""The steps setup.py takes between writing .env and waiting for the API, the same ones install.sh and the web
installer take: refresh the infrastructure files, download the images with a retry, check their signatures and give
the application's data volumes to the account the containers run as. Every Docker command runs in the install folder.
"""

from __future__ import annotations

import ast
import hashlib
import os
import shutil
import subprocess  # nosec B404 -- fixed docker argument lists, no shell
import time
from collections.abc import Callable
from dataclasses import dataclass, field
from datetime import UTC, datetime
from pathlib import Path

# The part of the ownership repair every installer needs, used when the web installer's full script cannot be read.
_CORE_OWNERSHIP_SCRIPT = (
    "for d in /vault /repos /creative-assets /generated-documents /persona-assets /app/license; do "
    '[ -d "$d" ] || continue; '
    'if [ -n "$(find "$d" ! -user appuser -print -quit 2>/dev/null)" ]; then '
    'chown -R appuser:appgroup "$d" && echo "fixed:$d"; fi; done'
)


def wizard_constant(installer_dir: Path, name: str) -> str | None:
    """A string constant of the web installer's wizard (read from its source, so the two never drift)."""
    path = installer_dir / "web_installer" / "backend" / "wizard.py"
    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except (OSError, SyntaxError):
        return None
    for node in tree.body:
        if isinstance(node, ast.Assign) and any(
            getattr(target, "id", "") == name for target in node.targets
        ):
            try:
                value = ast.literal_eval(node.value)
            except ValueError:
                return None
            return value if isinstance(value, str) else None
    return None


def _normalised_digest(data: bytes) -> str:
    return hashlib.sha256(data.replace(b"\r", b"")).hexdigest()


@dataclass
class InfrastructureResult:
    """What the infrastructure refresh did, as paths relative to ./infrastructure."""

    created: list[str] = field(default_factory=list)
    replaced: list[str] = field(default_factory=list)
    kept: list[str] = field(default_factory=list)
    backup_dir: Path | None = None
    refreshed_at: datetime | None = None

    def services(self) -> list[str]:
        """The compose services that read a file that was created or replaced."""
        names: list[str] = []
        for path in (*self.created, *self.replaced):
            service = path.split("/", 1)[0]
            if service in _INFRASTRUCTURE_SERVICES and service not in names:
                names.append(service)
        return names


_INFRASTRUCTURE_SERVICES = (
    "caddy",
    "prometheus",
    "grafana",
    "loki",
    "promtail",
    "tempo",
    "docker-socket-proxy",
)


def _known_infrastructure_hashes(installer_dir: Path) -> set[str]:
    """The ``<sha256>  <relative path>`` lines of the list of every copy an earlier release shipped (empty when the
    list is missing: no existing file is then recognised as an earlier release's)."""
    for path in (
        installer_dir / "lib" / "infrastructure-known-hashes.txt",
        installer_dir / "web_installer" / "bundled" / "infrastructure-known-hashes.txt",
    ):
        try:
            text = path.read_text(encoding="utf-8")
        except OSError:
            continue
        return {
            line.strip()
            for line in text.splitlines()
            if line.strip() and not line.startswith("#")
        }
    return set()


def _write_through_temporary(content: bytes, destination: Path) -> None:
    """Write through a temporary name and rename into place, so a link at the destination is replaced and the file it
    pointed to is never written through."""
    temporary = destination.with_name(f"{destination.name}.tmp{os.getpid()}")
    try:
        temporary.write_bytes(content)
        os.replace(temporary, destination)
    finally:
        temporary.unlink(missing_ok=True)


def _unique_backup_dir(install_dir: Path) -> Path:
    stamp = datetime.now(UTC).strftime("%Y%m%d%H%M%S")
    candidate = install_dir / f"infrastructure.backup-{stamp}"
    attempt = 1
    while candidate.exists() or candidate.is_symlink():
        candidate = install_dir / f"infrastructure.backup-{stamp}-{attempt}"
        attempt += 1
    return candidate


def ensure_infrastructure(
    install_dir: Path, installer_dir: Path
) -> InfrastructureResult:
    """docker-compose.yml bind-mounts files from ./infrastructure. A missing file would be replaced by an empty
    folder and its container would restart in a loop, so every file the release ships is brought in step with this
    release, by the same rules as install.sh, install.ps1 and the web installer: a missing file is created; a file
    that matches (ignoring carriage returns) is left alone; a file an earlier release shipped (its sha256 is in the
    shipped-copies list) is replaced after the old copy is kept under ``infrastructure.backup-<UTC time>/``; any
    other file is the owner's own edit and is kept, with this release's copy written next to it as ``<file>.new``;
    a folder where a file belongs is moved into the backup folder."""
    reference = installer_dir / "web_installer" / "bundled" / "infrastructure"
    result = InfrastructureResult()
    if not reference.is_dir():
        return result
    result.refreshed_at = datetime.now(UTC).replace(tzinfo=None, microsecond=0)
    known = _known_infrastructure_hashes(installer_dir)
    for source in sorted(reference.rglob("*")):
        if not source.is_file():
            continue
        relative = source.relative_to(reference)
        name = relative.as_posix()
        target = install_dir / "infrastructure" / relative
        content = source.read_bytes()
        target.parent.mkdir(parents=True, exist_ok=True)
        if not target.exists() and not target.is_symlink():
            _write_through_temporary(content, target)
            result.created.append(name)
            continue
        if target.is_file():
            existing = target.read_bytes()
            if existing.replace(b"\r", b"") == content.replace(b"\r", b""):
                continue
            if f"{_normalised_digest(existing)}  {name}" not in known:
                _write_through_temporary(
                    content, target.with_name(target.name + ".new")
                )
                result.kept.append(name)
                continue
        if target.exists():
            if result.backup_dir is None:
                result.backup_dir = _unique_backup_dir(install_dir)
            kept_copy = result.backup_dir / relative
            kept_copy.parent.mkdir(parents=True, exist_ok=True)
            if target.is_dir() and not target.is_symlink():
                shutil.move(str(target), str(kept_copy))
            else:
                shutil.copy2(target, kept_copy)
        _write_through_temporary(content, target)
        result.replaced.append(name)
    return result


def restart_refreshed_services(
    install_dir: Path,
    refreshed: InfrastructureResult,
    warn: Callable[[str], None] = print,
) -> list[str]:
    """A container reads its configuration only when it starts, so a service whose file was replaced and whose
    container started before the files were written is restarted; one that `docker compose up` just created is left
    alone. Never stops the installation. Returns the services restarted."""
    restarted: list[str] = []
    if refreshed.refreshed_at is None or not (refreshed.replaced or refreshed.created):
        return restarted
    stamp = refreshed.refreshed_at.strftime("%Y-%m-%dT%H:%M:%S")
    for service in refreshed.services():
        try:
            listed = subprocess.run(  # nosec B603 B607 -- fixed argument list, no shell
                ["docker", "compose", "ps", "-q", service],
                cwd=install_dir,
                capture_output=True,
                text=True,
                timeout=60,
                check=False,
            )
            container = listed.stdout.split()[0] if listed.stdout.split() else ""
            if not container:
                continue
            inspected = subprocess.run(  # nosec B603 B607 -- fixed argument list, no shell
                ["docker", "inspect", "-f", "{{.State.StartedAt}}", container],
                capture_output=True,
                text=True,
                timeout=60,
                check=False,
            )
            started = inspected.stdout.strip()[:19]
            if started and started >= stamp:
                continue
            done = subprocess.run(  # nosec B603 B607 -- fixed argument list, no shell
                ["docker", "compose", "restart", service],
                cwd=install_dir,
                capture_output=True,
                text=True,
                timeout=300,
                check=False,
            )
        except (OSError, subprocess.SubprocessError):
            warn(f"Could not restart {service}; run: docker compose restart {service}")
            continue
        if done.returncode == 0:
            restarted.append(service)
        else:
            warn(f"Could not restart {service}; run: docker compose restart {service}")
    return restarted


def pull_images(
    install_dir: Path,
    version: str,
    *,
    classify: Callable[[list[str]], str],
    message: Callable[[str, str], str],
    delays: tuple[int, ...],
    run: Callable[[Path], tuple[int, list[str]]] | None = None,
    sleep: Callable[[float], None] = time.sleep,
    warn: Callable[[str], None] = print,
) -> tuple[bool, str]:
    """docker compose pull with a growing pause between attempts. A full disk is not retried. Returns
    (downloaded, the plain message when it was not)."""
    attempt = 0
    runner = run or _stream_pull
    while True:
        code, lines = runner(install_dir)
        if code == 0:
            return True, ""
        kind = classify(lines)
        if kind == "disk_full" or attempt >= len(delays):
            return False, message(kind, version)
        delay = delays[attempt]
        attempt += 1
        warn(
            f"The download did not finish. Trying again in {delay} seconds (attempt {attempt + 1} of {len(delays) + 1})..."
        )
        sleep(delay)


def _stream_pull(install_dir: Path) -> tuple[int, list[str]]:
    process = subprocess.Popen(  # nosec B603 B607 -- fixed argument list, no shell
        ["docker", "compose", "pull"],
        cwd=install_dir,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    lines: list[str] = []
    assert process.stdout is not None
    for line in process.stdout:
        lines.append(line.rstrip("\n"))
        print(line, end="")
    return process.wait(), lines


def backup_folder_is_installers(env_text: str) -> int:
    """1 when the backup folder is the installer's own (BACKUP_HOST_PATH unset or the default ./backups)."""
    value = ""
    for line in env_text.splitlines():
        if line.startswith("BACKUP_HOST_PATH="):
            value = line.split("=", 1)[1].strip().strip("\"'")
    return 1 if value in ("", "./backups", "backups", "./backups/") else 0


def fix_data_volume_ownership(
    install_dir: Path, installer_dir: Path, warn: Callable[[str], None] = print
) -> None:
    """One-time, idempotent: hand the application's data volumes to the unprivileged account the api and worker run
    as (a volume created as root cannot be written otherwise). Never stops the installation."""
    compose = install_dir / "docker-compose.yml"
    try:
        text = compose.read_text(encoding="utf-8")
        env_text = (
            (install_dir / ".env").read_text(encoding="utf-8")
            if (install_dir / ".env").is_file()
            else ""
        )
    except OSError:
        return
    if ":/vault" not in text:
        return
    script = (
        wizard_constant(installer_dir, "_DATA_VOLUME_FIX_SCRIPT")
        or _CORE_OWNERSHIP_SCRIPT
    )
    try:
        result = subprocess.run(  # nosec B603 B607 -- fixed argument list, no shell
            [
                "docker",
                "compose",
                "run",
                "--rm",
                "--no-deps",
                "-T",
                "--user",
                "root",
                "-e",
                f"EREZAGENT_BACKUP_FOLDER_OWN={backup_folder_is_installers(env_text)}",
                "--entrypoint",
                "sh",
                "api",
                "-c",
                script,
            ],
            cwd=install_dir,
            capture_output=True,
            text=True,
            timeout=300,
            check=False,
        )
    except (OSError, subprocess.SubprocessError):
        warn(
            "Could not verify ownership of the application data volumes (non-fatal, continuing)."
        )
        return
    if result.returncode != 0:
        warn(
            "Could not verify ownership of the application data volumes (non-fatal, continuing)."
        )
        return
    fixed = [line for line in result.stdout.splitlines() if line.startswith("fixed:")]
    if fixed:
        warn("Updated ownership of application data volumes: " + " ".join(fixed))
    for line in result.stdout.splitlines():
        if line.startswith(("warn:/backups-external:", "warn:/backups:")):
            parts = line.split(":")
            uid = parts[2] if len(parts) > 2 else "the application user"
            folder = (
                "recovery folder"
                if line.startswith("warn:/backups-external")
                else "backup folder"
            )
            warn(
                f"The {folder} belongs to another account, so the application (user id {uid}) may not be able to "
                "write recovery points there. Nothing was changed. If Backup Center > Recovery reports that the "
                f"folder is not writable, give user id {uid} write access to it."
            )
