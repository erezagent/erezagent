"""Recover mode of the web installer (docs/100 section 9): "Recover an existing environment".

The third mode next to a new installation and an upgrade. It rebuilds a lost installation on this machine from an
encrypted recovery point, using only the destination (an S3-compatible bucket with its credentials, or a folder) and
the recovery key. Nothing from the lost machine is needed.

One engine, three front ends. Everything that touches recovery data runs inside a one-shot container of the api image
(``backend/api/scripts/recover.py``) and talks back in JSON lines; this module only asks the questions, runs the
containers in the order of docs/100 9.2, and says plainly where it stopped. ``installer/lib/recover.sh`` and
``installer/lib/recover.ps1`` are the same steps for the command line, and the work folder ``.recover-work`` and its
``state`` file are shared, so a recovery started in one front end can be resumed in another.

Routes (all under /api/wizard):

  GET  /recover/status?install_dir=   what is in the folder, and whether an interrupted recovery can be resumed
  POST /recover/connect               (event stream) prepare the folder, reach the destination, list the points
  POST /recover/check-key             check the recovery key against one point before anything large is downloaded
  POST /recover/start                 (event stream) steps 6-13: download, .env, images, database, files, start, verify
  GET  /recover/summary?install_dir=  the recovery-summary.txt that ends a recovery
  POST /recover/discard               delete the work folder (decrypted data of a point)

The recovery key and the bucket secret live in this process's memory only, are handed to the container through its
environment (never an argument, never a file), and are never written to the event log.

A run that stops (or ends with steps still to do) removes the decrypted recovery point from ``.recover-work``; only the
key-check record and the project-data result stay, in ``.recover-work/kept``, so that a resumed run checks the credential
key and keeps its report. The event stream ends with ``DONE``; a recovery that finished with steps still to do says
``PARTIAL: <what> -- to finish it: <how>`` for each of them before it.
"""

from __future__ import annotations

import asyncio
import atexit
import json
import os
import platform
import re
import shutil
import subprocess
import tempfile
import threading
import time
from collections.abc import AsyncGenerator, Callable, Mapping, Sequence
from dataclasses import dataclass, field
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

import compose_project
import compose_version
import disk_preflight
import docker_prereq
import host_preflight
import httpx
import image_signatures
import install_state
import installer_log
import legal_acceptance
from fastapi import APIRouter, HTTPException
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field
from wizard import (
    _DATA_VOLUME_FIX_SCRIPT,
    BUNDLED_COMPOSE_PATH,
    BUNDLED_MANIFEST_PATH,
    _append_missing_known_keys,
    _backup_folder_is_installers,
    _ensure_infrastructure,
    _harden_env_permissions,
    _recovery_folder_access_warning,
    resolve_install_dir,
)
import brand

router = APIRouter()

WORK_DIR_NAME = ".recover-work"
REGISTRY = "ghcr.io/erezrozenbaum"
KEY_ENV = "EREZAGENT_RECOVER_KEY"
S3_ACCESS_ENV = "EREZAGENT_RECOVER_S3_ACCESS_KEY"
S3_SECRET_ENV = "EREZAGENT_RECOVER_S3_SECRET_KEY"
INSECURE_ENV = "EREZAGENT_RECOVER_ALLOW_INSECURE_S3"
NETWORK_ENV = "EREZAGENT_RECOVER_DOCKER_NETWORK"
_SEMVER = re.compile(r"^[0-9]+\.[0-9]+\.[0-9]+$")
_FIELD_SAFE = re.compile(r"^[A-Za-z0-9._:/@-]*$")
# Cloudflare R2: the same rules as services/recovery_destinations.py, recover.sh, recover.ps1 and RecoverStep.tsx.
_R2_ACCOUNT_ID = re.compile(r"[0-9a-f]{32}")
_R2_BUCKET = re.compile(r"[a-z0-9][a-z0-9-]{1,61}[a-z0-9]")
_FIELD_SAFE_FULL = re.compile(r"[A-Za-z0-9._:/@-]*")
R2_JURISDICTIONS = ("default", "eu", "fedramp")


_EDGE = " \t\r\n"


def strip_edge(value: str) -> str:
    """The shared whitespace rule: strip a space, tab, CR or LF from both ends; any other whitespace stays and fails."""
    return value.strip(_EDGE)


def r2_endpoint(account_id: str, jurisdiction: str = "default") -> str:
    """The S3 address of a Cloudflare R2 account: 32 lowercase hex characters, jurisdiction default, eu or fedramp (a
    jurisdictional bucket is reachable only through its own address). Raises ``RecoveryStop`` for anything else."""
    account = strip_edge(account_id or "").lower()
    area = strip_edge(jurisdiction or "default").lower() or "default"
    if not _R2_ACCOUNT_ID.fullmatch(account) or area not in R2_JURISDICTIONS:
        raise RecoveryStop(
            "The Cloudflare account ID is 32 letters and digits (0-9, a-f) and the jurisdiction is default, eu or fedramp."
        )
    infix = "" if area == "default" else f"{area}."
    return f"https://{account}.{infix}r2.cloudflarestorage.com"


_DOMAIN = re.compile(r"^[A-Za-z0-9.-]+$")
_PORT = re.compile(r"[0-9]{1,5}")
# The backup folder ends up unquoted in .env and in a compose volume spec: letters, digits, dot, slash, backslash,
# space, underscore and hyphen, with an optional drive letter. Nothing else (no control characters, quotes, "$", "#").
_BACKUP_PATH = re.compile(r"([A-Za-z]:)?[A-Za-z0-9._/\\ -]+")
_RUN_TIMEOUT_SECONDS = 4 * 60 * 60
_EMAIL = re.compile(r"[^@\s]+@[^@\s]+\.[^@\s]+")
# The recovery folder becomes RECOVERY_EXTERNAL_PATH in the .env and a volume of docker-compose.yml, written without
# quotes: the same rule as install.sh and install.ps1 (letters, digits, dot, slash, backslash, space, underscore and
# hyphen, an optional drive letter, no space at either end).
_EXTERNAL_PATH = re.compile(r"([A-Za-z]:)?[A-Za-z0-9._/\\ -]+")
_KEPT_FILES = ("sentinel.json", "project-volumes-result.json")
_CORE_SERVICES = (
    "db",
    "redis",
    "api",
    "worker",
    "connector_service",
    "security_service",
    "frontend",
    "sandbox-executor",
    "doc-renderer",
    "data-gateway",
    "caddy",
)


def external_path_problem(path: str) -> str:
    """Why a folder cannot be the recovery folder (empty when it can). A network path cannot be a volume of the
    containers either."""
    if path.startswith(("\\\\", "//")):
        return (
            f"The folder '{path}' is a network path (//server/share). Docker cannot use it directly: map or mount "
            "the share to a drive or a folder on this computer and give that. Nothing was changed."
        )
    if not path or path != path.strip() or not _EXTERNAL_PATH.fullmatch(path):
        return (
            f"The folder '{path}' cannot be used as the recovery folder: only letters, digits, space and . _ - / \\ "
            "are allowed in its path (no $, #, quotes, or a colon other than after a drive letter, and no space at "
            "either end). Copy the recovery points to a folder whose path uses only those characters and try again. "
            "Nothing was changed."
        )
    return ""


class RecoveryStop(Exception):
    """A stop the recovery chose itself: a plain-English message, nothing half-written."""


@dataclass
class CommandResult:
    exit_code: int
    lines: list[str] = field(default_factory=list)


class DockerRunner:
    """Runs ``docker ...`` and returns its exit code and stdout lines. stderr goes to the work log. Tests replace
    this class with one that calls the recovery engine in process."""

    # A runner that hands every stdout line to ``on_line`` as the command prints it (the page shows progress while a
    # container runs). Test doubles that do not stream leave this False and are given the finished output instead.
    streams = True

    def __init__(self, log_path: Path | None = None) -> None:
        self.log_path = log_path

    def run(
        self,
        args: Sequence[str],
        *,
        env: Mapping[str, str] | None = None,
        cwd: Path | None = None,
        timeout: float | None = None,
        on_line: Callable[[str], None] | None = None,
    ) -> CommandResult:
        merged = {**os.environ, **(env or {})}
        log = (
            self.log_path.open("ab")
            if self.log_path is not None
            else open(os.devnull, "wb")  # noqa: SIM115 -- closed in the finally below
        )
        if on_line is not None:
            return self._run_streaming(
                args, merged, cwd, timeout or _RUN_TIMEOUT_SECONDS, log, on_line
            )
        try:
            completed = subprocess.run(  # nosec B603 -- argument list, no shell
                list(args),
                cwd=str(cwd) if cwd else None,
                env=merged,
                stdin=subprocess.DEVNULL,
                stdout=subprocess.PIPE,
                stderr=log,
                timeout=timeout or _RUN_TIMEOUT_SECONDS,
                check=False,
            )
        except FileNotFoundError:
            return CommandResult(127, [])
        except subprocess.TimeoutExpired:
            return CommandResult(124, [])
        finally:
            log.close()
        text = completed.stdout.decode("utf-8", errors="replace")
        return CommandResult(completed.returncode, text.splitlines())

    @staticmethod
    def _run_streaming(
        args: Sequence[str],
        merged: Mapping[str, str],
        cwd: Path | None,
        timeout: float,
        log: Any,
        on_line: Callable[[str], None],
    ) -> CommandResult:
        timed_out = threading.Event()
        lines: list[str] = []
        try:
            process = subprocess.Popen(  # nosec B603 -- argument list, no shell
                list(args),
                cwd=str(cwd) if cwd else None,
                env=dict(merged),
                stdin=subprocess.DEVNULL,
                stdout=subprocess.PIPE,
                stderr=log,
            )
        except FileNotFoundError:
            log.close()
            return CommandResult(127, [])

        def stop() -> None:
            timed_out.set()
            process.kill()

        timer = threading.Timer(timeout, stop)
        timer.start()
        try:
            if process.stdout is not None:
                for raw in process.stdout:
                    text = raw.decode("utf-8", errors="replace").rstrip("\r\n")
                    lines.append(text)
                    on_line(text)
            code = process.wait()
        finally:
            timer.cancel()
            log.close()
        return CommandResult(124 if timed_out.is_set() else code, lines)


# ── what the operator typed ──────────────────────────────────────────────────


class DestinationSpec(BaseModel):
    kind: str = "s3"
    endpoint: str = ""
    bucket: str = ""
    region: str = "us-east-1"
    prefix: str = ""
    path_style: bool = False
    access_key: str = ""
    secret_key: str = Field(default="", repr=False)
    folder: str = ""
    # kind "r2" (Cloudflare R2): the address is worked out from these two, never typed.
    account_id: str = ""
    jurisdiction: str = "default"

    def validate_fields(self) -> None:
        if self.kind == "folder":
            if not self.folder.strip():
                raise RecoveryStop("A folder is needed.")
            problem = external_path_problem(self.folder.strip())
            if problem:
                raise RecoveryStop(problem)
            if not Path(self.folder).expanduser().is_dir():
                raise RecoveryStop(
                    f"The folder '{self.folder}' does not exist or is not reachable."
                )
            resolved = external_path_problem(self.folder_path())
            if resolved:
                raise RecoveryStop(resolved)
            return
        if self.kind == "r2":
            r2_endpoint(self.account_id, self.jurisdiction)
            if not _R2_BUCKET.fullmatch(strip_edge(self.bucket)):
                raise RecoveryStop(
                    "A Cloudflare R2 bucket name is 3 to 63 characters: lowercase letters, digits and hyphens."
                )
            if not _FIELD_SAFE_FULL.fullmatch(strip_edge(self.prefix)):
                raise RecoveryStop(
                    "The destination details may only hold letters, digits and . _ : / @ -."
                )
            if not self.access_key or not self.secret_key:
                raise RecoveryStop(
                    "The access key ID and the secret access key are needed."
                )
            return
        if self.kind != "s3":
            raise RecoveryStop(
                f"Unknown destination kind '{self.kind}': use s3, r2 or folder."
            )
        if not self.bucket.strip():
            raise RecoveryStop("A bucket name is needed.")
        for value in (self.endpoint, self.bucket, self.region, self.prefix):
            if not _FIELD_SAFE.match(value):
                raise RecoveryStop(
                    "The destination details may only hold letters, digits and . _ : / @ -."
                )
        if not self.access_key or not self.secret_key:
            raise RecoveryStop(
                "The access key ID and the secret access key are needed."
            )

    def document(self) -> dict[str, Any]:
        if self.kind == "folder":
            return {"kind": "folder", "path": "/backups-external"}
        if self.kind == "r2":
            return {
                "kind": "s3",
                "provider": "cloudflare_r2",
                "account_id": strip_edge(self.account_id).lower(),
                "jurisdiction": strip_edge(self.jurisdiction or "default").lower()
                or "default",
                "bucket": strip_edge(self.bucket),
                "region": "auto",
                "prefix": strip_edge(self.prefix),
                "path_style": True,
                "endpoint_url": r2_endpoint(self.account_id, self.jurisdiction),
                "access_key_env": S3_ACCESS_ENV,
                "secret_key_env": S3_SECRET_ENV,
            }
        document: dict[str, Any] = {
            "kind": "s3",
            "bucket": self.bucket,
            "region": self.region or "us-east-1",
            "prefix": self.prefix,
            "path_style": self.path_style,
            "access_key_env": S3_ACCESS_ENV,
            "secret_key_env": S3_SECRET_ENV,
        }
        if self.endpoint:
            document["endpoint_url"] = self.endpoint
        if os.environ.get(INSECURE_ENV) == "1":
            document["allow_insecure"] = True
        return document

    def folder_path(self) -> str:
        if self.kind != "folder":
            return ""
        return str(Path(self.folder).expanduser().resolve())

    def secret_env(self) -> dict[str, str]:
        if self.kind not in ("s3", "r2"):
            return {}
        env = {S3_ACCESS_ENV: self.access_key, S3_SECRET_ENV: self.secret_key}
        if self.kind == "s3" and os.environ.get(INSECURE_ENV) == "1":
            env[INSECURE_ENV] = "1"
        return env


@dataclass
class MachineAnswers:
    domain: str = "localhost"
    api_port: str = "8000"
    frontend_port: str = "3000"
    backup_path: str = "./backups"
    # The contact for the HTTPS certificate of a real domain; blank takes the owner e-mail the recovery point names.
    acme_email: str = ""

    def validate(self) -> None:
        if not _DOMAIN.match(self.domain):
            raise RecoveryStop(
                "The domain may only hold letters, digits, dots and hyphens."
            )
        email = strip_edge(self.acme_email or "")
        if email and not _EMAIL.fullmatch(email):
            raise RecoveryStop(
                f"'{email}' is not an e-mail address. Give an address such as name@example.com for the HTTPS certificate."
            )
        for port in (self.api_port, self.frontend_port):
            if not _PORT.fullmatch(port or ""):
                raise RecoveryStop("The ports must be numbers.")
            if not 1 <= int(port) <= 65535:
                raise RecoveryStop("The ports must be between 1 and 65535.")
        self.backup_folder()

    def backup_folder(self) -> Path:
        """The backup folder as a path (relative ones sit in the install folder), after the safe-path check:
        letters, digits, space and . _ - / only (a drive letter and backslashes on Windows), no ``..`` segment."""
        text = self.backup_path or ""
        if (
            not text
            or text != text.strip()
            or not _BACKUP_PATH.fullmatch(text)
            or ".." in re.split(r"[\\/]", text)
        ):
            raise RecoveryStop(
                "The backup folder may only hold letters, digits, spaces and . _ - / characters, "
                "and may not contain '..'."
            )
        return Path(text)


# ── helpers ──────────────────────────────────────────────────────────────────


def parse_events(lines: Sequence[str]) -> list[dict[str, Any]]:
    events: list[dict[str, Any]] = []
    for line in lines:
        text = line.strip()
        if not text:
            continue
        try:
            record = json.loads(text)
        except ValueError:
            continue
        if isinstance(record, dict):
            events.append(record)
    return events


def _semver_tuple(value: str) -> tuple[int, int, int] | None:
    if not _SEMVER.match(value or ""):
        return None
    a, b, c = (int(part) for part in value.split("."))
    return (a, b, c)


def manifest_image_digest(service: str) -> tuple[str, str]:
    """(manifest version, digest recorded for the service image); empty strings when the manifest says nothing."""
    try:
        data = json.loads(BUNDLED_MANIFEST_PATH.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return "", ""
    if not isinstance(data, dict):
        return "", ""
    images = data.get("images")
    entry = images.get(service) if isinstance(images, dict) else None
    digest = str(entry.get("digest") or "") if isinstance(entry, dict) else ""
    return str(data.get("version") or ""), digest


def cosign_verify(public_key: Path, image: str) -> bool:
    """True when cosign verifies the image against the release's public key (tests replace this function)."""
    completed = subprocess.run(  # nosec B603 B607 -- fixed argument list, no shell
        ["cosign", "verify", "--key", str(public_key), image],
        capture_output=True,
        timeout=300,
        check=False,
    )
    return completed.returncode == 0


def installer_version() -> str:
    try:
        data = json.loads(BUNDLED_MANIFEST_PATH.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return ""
    version = str(data.get("version", "")) if isinstance(data, dict) else ""
    return version if _SEMVER.match(version) else ""


def manifest_alembic_head() -> str:
    """The database revision this release ships (images-manifest.json), "" when the manifest does not say."""
    try:
        data = json.loads(BUNDLED_MANIFEST_PATH.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return ""
    return str(data.get("alembic_head", "")) if isinstance(data, dict) else ""


def human_age(seconds: float) -> str:
    if seconds < 0:
        return "an unknown time"
    days, rest = divmod(int(seconds), 86400)
    hours, rest = divmod(rest, 3600)
    minutes = rest // 60
    if days:
        return f"{days} day(s) {hours} hour(s)"
    if hours:
        return f"{hours} hour(s) {minutes} minute(s)"
    return f"{minutes} minute(s)"


def _parse_time(value: str) -> datetime | None:
    try:
        parsed = datetime.fromisoformat(value)
    except ValueError:
        return None
    return parsed if parsed.tzinfo else parsed.replace(tzinfo=UTC)


def restrict_work_folder(path: Path) -> None:
    """The work folder holds the decrypted data of the recovery point until the recovery ends: owner-only (0700), and
    on Windows the current user, Administrators and SYSTEM only. Never fatal."""
    try:
        os.chmod(path, 0o700)
        if platform.system() == "Windows":
            user = (
                f"{os.environ.get('USERDOMAIN', '')}\\{os.environ.get('USERNAME', '')}"
            )
            subprocess.run(  # nosec B603 B607 -- fixed argument list
                [
                    "icacls",
                    str(path),
                    "/inheritance:r",
                    "/grant:r",
                    f"{user}:(OI)(CI)F",
                    "/grant:r",
                    "*S-1-5-32-544:(OI)(CI)F",
                    "/grant:r",
                    "*S-1-5-18:(OI)(CI)F",
                ],
                capture_output=True,
                check=False,
                timeout=30,
            )
    except (OSError, subprocess.SubprocessError):
        pass


def _write_private(path: Path, text: str) -> None:
    descriptor = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(descriptor, "w", encoding="utf-8", newline="") as handle:
        handle.write(text)


_EXPLAIN = {
    10: "the destination could not be reached. {m} Check the address, the credentials and the network, then try again.",
    12: "the recovery key is wrong for this recovery point. Nothing was downloaded or changed.",
    13: "{m} The recovery point may be damaged; choose an earlier one.",
    15: "{m} A part of the recovery point is missing at the destination; choose another one.",
    20: "{m} Nothing was written. If this database is a leftover of an earlier attempt that is not this recovery, remove the 'pgdata' volume yourself (docker compose down, then docker volume rm <project>_pgdata) and run again.",
}


def explain(step: str, exit_code: int, message: str, log_path: Path | None) -> str:
    text = (
        message or f"the recovery container stopped without saying why (see {log_path})"
    )
    template = _EXPLAIN.get(exit_code)
    if template:
        return f"{step}: {template.format(m=text)}"
    if exit_code in (11, 14, 16, 17):
        return f"{step}: {text}"
    return f"{step}: {text} Run it again to continue from here; the log is {log_path}."


# ── the recovery ─────────────────────────────────────────────────────────────


class Recovery:
    """The steps of docs/100 9.2 for one install folder. ``say`` receives plain-English progress lines."""

    def __init__(
        self,
        install_dir: Path,
        runner: DockerRunner,
        say: Callable[[str], None],
        *,
        installer_version: str,
        destination: DestinationSpec | None = None,
        health: Callable[[int], bool] | None = None,
        sleep: Callable[[float], None] = time.sleep,
        system: str | None = None,
        rls_status: Callable[[int, str], int] | None = None,
    ) -> None:
        self.install_dir = install_dir
        self.runner = runner
        self.say = say
        self.installer_version = installer_version
        self.destination = destination
        self.health = health or self._http_health
        self.sleep = sleep
        self.system = system or platform.system()
        self.work = install_dir / WORK_DIR_NAME
        self.log_path = self.work / "recover.log"
        self.image = f"{REGISTRY}/erezagent-api:{installer_version}"
        self.secrets: dict[str, str] = {}
        self.last_error = ""
        self.last_code = ""
        self.volumes_note = "put back into Docker volumes where the point held it; no project is started"
        self.volumes_warning = ""
        self.events: list[dict[str, Any]] = []
        self.target_version = ""
        self.image_events: list[dict[str, Any]] = []
        self.started = time.monotonic()
        self.point: dict[str, Any] = {}
        self.owner_hint = ""
        # The License Agreement accepted on the recovery screen (legal_acceptance.py), written into the .env built.
        self.eula_acceptance: legal_acceptance.Acceptance | None = None
        self.project = ""
        self._streamed = False
        # Steps that did not finish although the data is back: (what is missing, how to finish it).
        self.pending: list[tuple[str, str]] = []
        self.rls_note = "not checked"
        self.rls_status = rls_status or self._http_rls_status
        if hasattr(runner, "log_path") and runner.log_path is None:
            runner.log_path = self.log_path

    # -- state shared with the command-line front ends --------------------------------------------

    def _state_file(self) -> Path:
        return self.work / "state"

    def state_get(self, key: str) -> str:
        try:
            for line in reversed(
                self._state_file().read_text(encoding="utf-8").splitlines()
            ):
                if line.startswith(f"{key}="):
                    return line[len(key) + 1 :].strip()
        except OSError:
            return ""
        return ""

    def state_set(self, key: str, value: str) -> None:
        if not self.work.is_dir():
            return
        kept: list[str] = []
        try:
            kept = [
                line
                for line in self._state_file().read_text(encoding="utf-8").splitlines()
                if not line.startswith(f"{key}=")
            ]
        except OSError:
            kept = []
        _write_private(self._state_file(), "\n".join([*kept, f"{key}={value}"]) + "\n")

    def step_done(self, step: str) -> bool:
        return self.state_get(f"done_{step}") == "1"

    def mark_done(self, step: str) -> None:
        self.state_set(f"done_{step}", "1")

    # -- running the recovery container -----------------------------------------------------------

    def _env_names(self) -> list[str]:
        return [name for name in self.secrets if self.secrets.get(name)]

    def _docker(self, args: Sequence[str], *, stream: bool = False) -> CommandResult:
        if stream and getattr(self.runner, "streams", False):
            return self.runner.run(
                list(args),
                env=self.secrets,
                cwd=self.install_dir,
                on_line=self._stream_line,
            )
        return self.runner.run(list(args), env=self.secrets, cwd=self.install_dir)

    def _stream_line(self, line: str) -> None:
        """One line of a recovery container's output, shown as it arrives."""
        for event in parse_events([line]):
            self._show(event)
        self._streamed = True

    def _docker_ok(self, args: Sequence[str]) -> tuple[bool, list[str]]:
        """``docker <args>`` as the (succeeded, lines) the disk preflight takes (args after ``docker``)."""
        code, lines = self._docker_lines(args)
        return code == 0, lines

    def _docker_lines(self, args: Sequence[str]) -> tuple[int, list[str]]:
        """``docker <args>`` as the (exit code, lines) the sibling preflight modules take (args after ``docker``)."""
        result = self._docker(["docker", *args])
        return result.exit_code, result.lines

    def _show(self, event: dict[str, Any]) -> None:
        kind = event.get("event")
        if kind == "component_started":
            self.say(f"  downloading {event.get('component')} ...")
        elif kind == "component_verified":
            self.say(f"  {event.get('component')} verified ({event.get('seconds')} s)")
        elif kind == "db_step":
            self.say(f"  database: {event.get('step')}")
        elif kind == "volume_restored":
            self.say(
                f"  project data: {event.get('project')} / {event.get('volume')}: {event.get('state')}"
            )
        elif kind == "files_restored":
            self.say(
                f"  files: {event.get('component')} ({event.get('files')} file(s))"
            )
        elif kind == "ownership_fixed":
            self.say(f"  ownership fixed: {event.get('component')}")
        elif kind == "check":
            if event.get("state") == "failed":
                self.say(
                    f"WARNING: check {event.get('name')}: FAILED -- {event.get('detail')}"
                )
            else:
                self.say(f"  check {event.get('name')}: {event.get('state')}")
        elif kind == "epoch_written":
            self.say(f"  destination epoch: {event.get('epoch')}")
        elif kind == "review_items_created":
            self.say(f"  records to review: {event.get('count')}")
        elif kind == "report_failed":
            self.say(
                f"WARNING: the Recovery Report could not be stored ({event.get('error')}); the application can build it later"
            )
        elif kind == "sentinel_ok":
            self.say("  the credential encryption key opens the restored data")
        elif kind == "sentinel_absent":
            self.say(f"WARNING: {event.get('note')}")
        elif kind == "owner_hint":
            self.owner_hint = str(event.get("email") or "")
        elif kind == "error":
            self.last_error = str(event.get("message", ""))
            self.last_code = str(event.get("code", ""))

    def _begin(self) -> None:
        self.last_error = ""
        self.last_code = ""
        self._streamed = False

    def _finish(self, result: CommandResult) -> int:
        self.events = parse_events(result.lines)
        if not self._streamed:
            for event in self.events:
                self._show(event)
        return result.exit_code

    def run_plain(self, recover_args: Sequence[str]) -> int:
        """Before the .env exists: a plain container of the api image."""
        args = ["docker", "run", "--rm", "--entrypoint", "python"]
        if self.system == "Linux" and hasattr(os, "getuid"):
            args += ["--user", f"{os.getuid()}:{os.getgid()}"]
        if os.environ.get(NETWORK_ENV):
            args += ["--network", os.environ[NETWORK_ENV]]
        args += ["-v", f"{self.work}:/work"]
        folder = self.destination.folder_path() if self.destination else ""
        if folder:
            args += ["-v", f"{folder}:/backups-external"]
        for name in self._env_names():
            args += ["-e", name]
        args += [self.image, "/app/scripts/recover.py", *recover_args]
        self._begin()
        return self._finish(self._docker(args, stream=True))

    def run_compose(
        self, recover_args: Sequence[str], extra_mounts: Sequence[str] = ()
    ) -> int:
        """After the .env exists: the compose project's api service, as root (the volumes belong to the app user)."""
        args = [
            "docker",
            "compose",
            "run",
            "--rm",
            "--no-deps",
            "-T",
            "--user",
            "root",
            "--entrypoint",
            "python",
            "-v",
            f"{self.work}:/work",
        ]
        for mount in extra_mounts:
            args += ["-v", mount]
        for name in self._env_names():
            args += ["-e", name]
        args += ["api", "/app/scripts/recover.py", *recover_args]
        self._begin()
        return self._finish(self._docker(args, stream=True))

    def stop_step(self, step: str, exit_code: int) -> None:
        raise RecoveryStop(explain(step, exit_code, self.last_error, self.log_path))

    # -- step 1: prerequisites and the folder ----------------------------------------------------

    def prerequisites(self) -> None:
        self.say("Step 1/13 -- Checking prerequisites...")
        if not self.installer_version:
            raise RecoveryStop(
                "This installer does not know which version it carries, so it cannot pick the recovery tool. Download the installer again."
            )
        diagnosis = docker_prereq.diagnose(system=self.system, folder=self.install_dir)
        for note in diagnosis.notes:
            self.say(f"WARNING: {note}")
        if not diagnosis.ready:
            raise RecoveryStop(diagnosis.message)
        compose = compose_version.check()
        if not compose.ok:
            raise RecoveryStop(compose.message)
        if compose.message:
            self.say(compose.message)
        self.say("Docker and Docker Compose answer.")
        self.install_dir.mkdir(parents=True, exist_ok=True)
        env_path = self.install_dir / ".env"
        self.work.mkdir(parents=True, exist_ok=True)
        restrict_work_folder(self.work)
        if env_path.is_file() and not self.step_done("env"):
            raise RecoveryStop(
                "This folder already holds an installation (.env). Recovery needs a folder with no .env; choose "
                "another folder, or continue an interrupted recovery here."
            )
        self.log_path.touch(exist_ok=True)

    def preflight(
        self,
        *,
        skip_hardware: bool = False,
        skip_ports: bool = False,
        force: bool = False,
    ) -> None:
        """Memory, processor cores, free disk where Docker keeps its data and the ports the stack publishes, then the
        Docker project name and the container names: a computer that cannot run ErezAgent is found before the key is
        asked for and before anything is restored. Needs the compose file (``prepare_folder`` first)."""
        compose_text = (self.install_dir / "docker-compose.yml").read_text(
            encoding="utf-8"
        )
        free, source = disk_preflight.free_mb(
            self._docker_ok, disk_preflight.host_free_bytes, None
        )
        if free is None:
            free = host_preflight.free_mb_for(self.install_dir)
            source = f"the drive of {self.install_dir}"
        verdict = host_preflight.hardware_verdict(
            "install",
            host_preflight.total_mem_mb(),
            host_preflight.cpu_count(),
            free,
            source or "the drive that holds Docker's data",
            None,
            skip_hardware,
            force,
            disk_preflight.host_is_wsl(),
        )
        for line in verdict.warnings:
            self.say(f"WARNING: {line}")
        if verdict.blocking:
            for line in verdict.problems:
                self.say(f"WARNING: {line}")
            raise RecoveryStop(
                f"This computer is below what {brand.name()} needs (see above). Nothing was changed. Use a larger machine; "
                "for memory and CPU you can tick 'continue below the minimum', for disk space 'continue anyway'."
            )
        states = host_preflight.check_ports(
            compose_text, "", docker=lambda args: self._docker_lines(args)
        )
        problems, warnings = host_preflight.port_conflict_verdict(states)
        for line in warnings:
            self.say(f"WARNING: {line}")
        if problems and not skip_ports:
            for line in problems:
                self.say(f"WARNING: {line}")
            raise RecoveryStop(
                f"A port {brand.name()} needs is in use (see above). Nothing was changed. Free the port and try again, "
                "or tick 'continue although a port is in use'."
            )
        self.pick_project()

    def name_conflicts(self) -> list[str]:
        """Containers with one of ErezAgent's fixed names (erezagent_*) that belong to another Docker project than this
        recovery's (or to none): Compose cannot create a second set of them."""
        code, lines = self._docker_lines(
            [
                "ps",
                "-a",
                "--filter",
                "name=^erezagent_",
                "--format",
                '{{.Names}}|{{.Label "com.docker.compose.project"}}',
            ]
        )
        found: list[str] = []
        if code != 0:
            return found
        for row in lines:
            name, _, label = row.strip().partition("|")
            if name and label.strip() != self.project:
                found.append(
                    f"{name} ({label.strip() or 'not started by Docker Compose'})"
                )
        return found

    @staticmethod
    def conflict_message(shown: str) -> str:
        return (
            f"Another {brand.name()} installation (or a leftover of one) is on this computer: containers with {brand.name()}'s "
            f"fixed names exist and belong to another Docker project ({shown}). Two installations cannot run side by "
            "side here, because the containers have fixed names. Stop and remove the other one first (in its folder: "
            "docker compose down), or run the recovery on another computer. Nothing was changed."
        )

    def pick_project(self) -> None:
        """The Docker project name this recovery runs under, by the one rule of compose_project.py: a recovery on a
        computer with no ErezAgent containers and no ErezAgent data volumes is a new installation and gets
        "erezagent"; data of another name stops it with the reason, and so do containers with ErezAgent's fixed names
        that belong to another project."""
        env_path = self.install_dir / ".env"
        if env_path.is_file() and self.step_done("env"):
            try:
                text = env_path.read_text(encoding="utf-8")
            except OSError:
                text = ""
            self.project = compose_project.env_value(text) or compose_project.normalise(
                self.install_dir.name
            )
        else:
            outcome = compose_project.resolve(
                self.install_dir, "new", runner=lambda args: self._docker_lines(args)
            )
            if not outcome.chosen:
                raise RecoveryStop(
                    f"{outcome.problem} A recovery needs a Docker environment with no {brand.name()} in it: remove that "
                    "installation first (in its folder: docker compose down, and docker volume rm for its volumes if "
                    "you no longer need them), or run the recovery on another computer. Nothing was changed."
                )
            self.project = outcome.chosen
        self.state_set("project", self.project)
        clash = self.name_conflicts()
        if clash:
            raise RecoveryStop(self.conflict_message(", ".join(clash)))

    def current_project(self) -> str:
        """The Docker project name chosen at connect time (kept in the work folder: the start is another request)."""
        return (
            self.project
            or self.state_get("project")
            or compose_project.normalise(self.install_dir.name)
        )

    def prepare_folder(self) -> None:
        """The compose file and the infrastructure files a recovered installation starts from."""
        compose_path = self.install_dir / "docker-compose.yml"
        if not compose_path.exists():
            if not BUNDLED_COMPOSE_PATH.exists():
                raise RecoveryStop(
                    "This installer has no docker-compose.yml to start the installation from. Download the installer again."
                )
            compose_path.write_text(
                BUNDLED_COMPOSE_PATH.read_text(encoding="utf-8"), encoding="utf-8"
            )
        try:
            _ensure_infrastructure(self.install_dir, refresh_existing=False)
        except (OSError, FileNotFoundError) as exc:
            raise RecoveryStop(
                f"The infrastructure files could not be written: {exc}"
            ) from exc
        (self.install_dir / "backups").mkdir(exist_ok=True)

    # -- steps 2-3: destination and list ----------------------------------------------------------

    def connect(self, destination: DestinationSpec) -> list[dict[str, Any]]:
        self.destination = destination
        self.secrets = {**destination.secret_env()}
        destination.validate_fields()
        self.say("Step 2/13 -- Where are the recovery points?")
        _write_private(
            self.work / "destination.json",
            json.dumps(destination.document(), separators=(",", ":")) + "\n",
        )
        self.state_set("dest_kind", "folder" if destination.kind == "folder" else "s3")
        if destination.kind == "folder":
            self.state_set("dest_folder", destination.folder_path())
        self.pull_tool_image()
        self.say("Step 3/13 -- Looking for recovery points...")
        code = self.run_plain(["list", "--destination", "/work/destination.json"])
        if code != 0:
            self.stop_step("Listing the recovery points", code)
        points = [e for e in self.events if e.get("event") == "point"]
        if not points:
            raise RecoveryStop(
                "No recovery points were found at this destination. Check the bucket, the folder inside it and the credentials."
            )
        points.sort(key=lambda e: str(e.get("created_at") or ""), reverse=True)
        return points

    def pull_tool_image(self) -> None:
        self.say(f"Pulling the recovery tool ({self.image})...")
        pulled = self._docker(["docker", "pull", self.image]).exit_code == 0
        if not pulled:
            pulled = (
                self._docker(["docker", "image", "inspect", self.image]).exit_code == 0
            )
        if not pulled:
            raise RecoveryStop(
                f"The recovery tool image {self.image} could not be downloaded. Check the internet connection."
            )
        self.verify_tool_image()

    def _repo_digests(self, image: str) -> list[str] | None:
        inspected = self._docker(
            [
                "docker",
                "image",
                "inspect",
                "--format",
                "{{range .RepoDigests}}{{println .}}{{end}}",
                image,
            ]
        )
        if inspected.exit_code != 0:
            return None
        return [line.strip() for line in inspected.lines if line.strip()]

    def verify_build_list(self, version: str, services: Sequence[str]) -> bool:
        """The images of ``version`` on this machine carry the digests of the release's signed build list
        (image_signatures.check_build_list). True when the list was checked, False for a release that has none;
        anything else is a stop."""
        if not image_signatures.has_build_list(version):
            return False
        result = image_signatures.check_build_list(
            version, services=tuple(services), inspect=self._repo_digests
        )
        if not result.ok:
            raise RecoveryStop(
                (
                    result.lines[-1]
                    if result.lines
                    else "The images could not be checked."
                ).removeprefix("ERROR: ")
            )
        for line in result.lines:
            self.say(line)
        return True

    def verify_signatures(self, images: Sequence[str], *, listed: bool = False) -> None:
        """Cosign-verify images against the release's public key, on top of the signed build list (``listed``:
        the list was checked). Without a key or without cosign there is nothing more to do when it was; for a
        release that has no build list that is a loud warning. A signature that fails to verify is a stop."""
        public_key = BUNDLED_MANIFEST_PATH.parent / "cosign.pub"
        if not public_key.is_file():
            if not listed:
                self.say(
                    "WARNING: The images were NOT verified: this release was published before releases carried a "
                    "signed build list, so its images are trusted only because they come over HTTPS from "
                    "ghcr.io/erezrozenbaum."
                )
            return
        if shutil.which("cosign") is None:
            if not listed:
                self.say(
                    "WARNING: Image signatures were NOT verified: cosign is not installed. Install cosign "
                    "(https://docs.sigstore.dev/cosign/installation/) to verify image provenance before trusting a pulled image."
                )
            return
        for image in images:
            if not cosign_verify(public_key, image):
                raise RecoveryStop(
                    f"Refusing to continue: the signature of {image} could not be verified. Do not bypass this check."
                )
            self.say(f"  signature OK: {image}")

    def verify_tool_image(self) -> None:
        """The recovery tool is the first image that receives the recovery key and the bucket secret: its signature
        and the digest this installer's manifest records for it are checked before any container runs."""
        self.verify_signatures(
            [self.image],
            listed=self.verify_build_list(self.installer_version, ("api",)),
        )
        version, digest = manifest_image_digest("api")
        if not digest or version != self.installer_version:
            self.say(
                "WARNING: This installer's manifest records no digest for the recovery tool image, so it is trusted "
                "only as far as the signature check above."
            )
            return
        inspected = self._docker(
            [
                "docker",
                "image",
                "inspect",
                "--format",
                '{{join .RepoDigests " "}}',
                self.image,
            ]
        )
        if digest not in " ".join(inspected.lines):
            raise RecoveryStop(
                f"The recovery tool image {self.image} on this machine does not match the digest this installer "
                f"records for it ({digest}). It may have been replaced; nothing was started and the recovery key "
                "was not used."
            )
        self.say("  recovery tool digest verified")

    # -- step 4: the key --------------------------------------------------------------------------

    def check_key(
        self,
        point_id: str,
        installation_id: str,
        recovery_key: str,
        point: Mapping[str, Any] | None = None,
    ) -> dict[str, Any]:
        if point is not None:
            self.refuse_incompatible(point)
        if not recovery_key.strip():
            raise RecoveryStop("The recovery key is empty.")
        self.secrets[KEY_ENV] = recovery_key.strip()
        code = self.run_plain(
            [
                "verify-key",
                "--destination",
                "/work/destination.json",
                "--installation",
                installation_id,
                "--point",
                point_id,
                "--key-env",
                KEY_ENV,
            ]
        )
        if code != 0:
            self.secrets.pop(KEY_ENV, None)
            self.stop_step("Checking the recovery key", code)
        opened = next((e for e in self.events if e.get("event") == "key_ok"), {})
        return opened

    # -- steps 6-7: compatibility, download -------------------------------------------------------

    def refuse_incompatible(self, point: Mapping[str, Any]) -> None:
        """A point this release cannot open is refused naming the version it needs, before the key is asked for
        and before anything is downloaded (docs/100 9.3)."""
        wanted = _semver_tuple(str(point.get("app_version", "")))
        have = _semver_tuple(self.installer_version)
        if wanted and have and wanted > have:
            raise RecoveryStop(
                f"This recovery point was made by {brand.name()} {point.get('app_version')}, but this installer only knows "
                f"{self.installer_version}. Download the {brand.name()} {point.get('app_version')} (or newer) installer and "
                "run the recovery from it. Nothing was changed."
            )
        manifest_head = manifest_alembic_head()
        point_head = str(point.get("alembic_head") or "")
        if (
            manifest_head.isdigit()
            and point_head.isdigit()
            and int(point_head) > int(manifest_head)
        ):
            raise RecoveryStop(
                f"The database in this recovery point is at revision {point_head}, newer than revision {manifest_head}, "
                f"the newest this installer's release ships. Download the {brand.name()} {point.get('app_version')} (or newer) "
                "installer and run the recovery from it. Nothing was changed."
            )

    def compatibility(self, point: Mapping[str, Any], force: bool) -> None:
        self.say("Step 6/13 -- Checking that this installer can restore the point...")
        self.refuse_incompatible(point)
        total = int(point.get("total_bytes") or 0)
        needed_mb = int(total / 1048576 * 2.2 + 200)
        free_mb = shutil.disk_usage(self.install_dir).free // 1048576
        if free_mb < needed_mb and not force:
            raise RecoveryStop(
                f"There is not enough free disk space here: about {needed_mb} MB are needed for the download and the "
                f"restore, {free_mb} MB are free. Free some space, or tick 'continue anyway'."
            )
        # The images of the release the point was made on go to Docker's own disk, which can be another drive than this
        # folder: their size comes from this release's manifest.
        image_version = str(point.get("app_version") or "")
        if not _SEMVER.match(image_version):
            image_version = self.installer_version
        if image_version and _SEMVER.match(image_version):
            outcome = disk_preflight.check(
                image_version,
                force=force,
                manifest_path=BUNDLED_MANIFEST_PATH,
                run=self._docker_ok,
            )
            for line in outcome.lines:
                self.say(line)
            if not outcome.ok:
                raise RecoveryStop(" ".join(line.strip() for line in outcome.lines))
        self.say("The point can be restored by this installer.")

    def reconcile_point_change(self, point: Mapping[str, Any]) -> None:
        """The work folder remembers which recovery point it holds. Choosing another point on a later run drops the
        point that was already downloaded (and its kept key-check record), so the chosen one is downloaded; once the
        .env or the database came from the earlier point it is too late to switch."""
        previous = self.state_get("point_id")
        chosen = str(point.get("point_id", ""))
        if not previous or previous == chosen:
            return
        for step in ("env", "db", "files", "started"):
            if self.step_done(step):
                raise RecoveryStop(
                    f"An earlier recovery in this folder already built its .env and database from recovery point "
                    f"{previous}. Continue it with that point, or start again with {chosen}: remove the "
                    f"{WORK_DIR_NAME} folder, the .env and the Docker volumes of this installation "
                    "(docker compose down -v), then run the recovery again."
                )
        shutil.rmtree(self.work / "point", ignore_errors=True)
        shutil.rmtree(self.work / "kept", ignore_errors=True)
        self.state_drop("done_downloaded")
        self.say(
            f"Recovery point {chosen} was chosen instead of {previous}: the earlier download was removed."
        )

    def state_drop(self, key: str) -> None:
        try:
            kept = [
                line
                for line in self._state_file().read_text(encoding="utf-8").splitlines()
                if not line.startswith(f"{key}=")
            ]
        except OSError:
            return
        _write_private(self._state_file(), "".join(f"{line}\n" for line in kept))

    def restore_kept_results(self) -> None:
        """The two small results a stopped run keeps (``keep_results``): put back into a point that was downloaded
        again, so the credential key is still checked and the project-data result still reaches the report."""
        kept, point = self.work / "kept", self.work / "point"
        if not kept.is_dir() or not point.is_dir():
            return
        for name in _KEPT_FILES:
            if (kept / name).is_file() and not (point / name).is_file():
                shutil.copyfile(kept / name, point / name)

    def ensure_sentinel(self) -> None:
        """The key-check record is written by the step that builds the .env. A resumed run whose .env was built earlier,
        with no record kept, obtains it again from the point (the bundle is downloaded again): otherwise the credential
        encryption key would not be checked at all. The .env this makes is discarded unread."""
        if (
            not self.step_done("env")
            or (self.work / "point" / "sentinel.json").is_file()
        ):
            return
        self.say(
            "  preparing the credential key check again (the earlier run did not keep it)..."
        )
        scratch = self.work / "env.sentinel"
        scratch.unlink(missing_ok=True)
        code = self.run_plain(
            [
                "env-bootstrap",
                "--from",
                "/work/point",
                "--out",
                "/work/env.sentinel",
                "--eol",
                "lf",
            ]
        )
        scratch.unlink(missing_ok=True)
        if code != 0:
            self.stop_step("Preparing the credential key check", code)

    def keep_results(self) -> None:
        """Before the decrypted point is removed, the two small results that are not secrets and that a resumed run
        needs are put aside in ``.recover-work/kept``."""
        point = self.work / "point"
        if not point.is_dir():
            return
        kept = self.work / "kept"
        kept.mkdir(exist_ok=True)
        restrict_work_folder(kept)
        for name in _KEPT_FILES:
            if (point / name).is_file():
                shutil.copyfile(point / name, kept / name)

    def drop_decrypted(self) -> None:
        """Removes the decrypted recovery point, the files built from it, and the mark that says it was downloaded, so
        a resumed run downloads it again and asks for the key again."""
        if not self.work.is_dir():
            return
        self.keep_results()
        shutil.rmtree(self.work / "point", ignore_errors=True)
        for name in ("env.new", "env.sentinel", "machine.json"):
            (self.work / name).unlink(missing_ok=True)
        self.state_drop("done_downloaded")

    def download(self, point: Mapping[str, Any], use_installer_version: bool) -> None:
        self.say(
            "Step 7/13 -- Downloading and verifying the recovery point (this can take a while)..."
        )
        self.reconcile_point_change(point)
        if (
            self.step_done("downloaded")
            and (self.work / "point" / "download.complete").is_file()
        ):
            self.say("  already downloaded and verified (resuming).")
        else:
            code = self.run_plain(
                [
                    "download",
                    "--destination",
                    "/work/destination.json",
                    "--installation",
                    str(point.get("installation_id", "")),
                    "--point",
                    str(point["point_id"]),
                    "--key-env",
                    KEY_ENV,
                    "--out",
                    "/work/point",
                ]
            )
            if code != 0:
                self.stop_step("Downloading the recovery point", code)
            self.mark_done("downloaded")
        self.state_set("point_id", str(point["point_id"]))
        self.state_set("installation_id", str(point.get("installation_id", "")))
        self.state_set("point_created", str(point.get("created_at", "")))
        self.secrets.pop(KEY_ENV, None)
        self.restore_kept_results()
        self.ensure_sentinel()
        self.describe(use_installer_version)

    def describe(self, use_installer_version: bool) -> None:
        self.owner_hint = ""
        code = self.run_plain(["describe", "--from", "/work/point"])
        if code != 0:
            self.stop_step("Reading the recovery point", code)
        summary = next(
            (e for e in self.events if e.get("event") == "manifest_summary"), {}
        )
        self.image_events = [e for e in self.events if e.get("event") == "image"]
        target = str(summary.get("erezagent_version") or "")
        if use_installer_version or not _SEMVER.match(target):
            target = self.installer_version
        self.target_version = target
        point_pg = re.match(r"(\d+)", str(summary.get("postgres_version") or ""))
        compose_text = (self.install_dir / "docker-compose.yml").read_text(
            encoding="utf-8"
        )
        here_pg = re.search(r"image:\s*pgvector/pgvector:\S*-pg(\d+)", compose_text)
        if point_pg and here_pg and point_pg.group(1) != here_pg.group(1):
            raise RecoveryStop(
                f"This recovery point was written by PostgreSQL {point_pg.group(1)}; this release runs PostgreSQL "
                f"{here_pg.group(1)}. A different major version is not restored. Use the {brand.name()} release that ships "
                f"PostgreSQL {point_pg.group(1)}. Nothing was changed."
            )
        self.state_set("target_version", target)

    # -- step 8: the .env -------------------------------------------------------------------------

    def build_env(self, answers: MachineAnswers) -> None:
        env_path = self.install_dir / ".env"
        if self.step_done("env") and env_path.is_file():
            self.say("  the .env was already built (resuming).")
            if self.eula_acceptance is not None:
                kept = env_path.read_bytes().decode("utf-8", errors="surrogateescape")
                updated = legal_acceptance.with_acceptance(kept, self.eula_acceptance)
                descriptor = os.open(
                    env_path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600
                )
                with os.fdopen(descriptor, "wb") as handle:
                    handle.write(updated.encode("utf-8", errors="surrogateescape"))
                _harden_env_permissions(env_path)
            return
        self.say("Step 8/13 -- Building the .env for this machine...")
        answers.validate()
        backup = answers.backup_folder()
        if backup.is_absolute():
            if not backup.parent.is_dir():
                raise RecoveryStop(
                    f"The backup folder's parent '{backup.parent}' does not exist. Create it first, "
                    "or choose a folder inside the install folder."
                )
            backup.mkdir(exist_ok=True)
        else:
            (self.install_dir / backup).mkdir(parents=True, exist_ok=True)
        machine: dict[str, str] = {
            "domain": answers.domain,
            "api_port": answers.api_port,
            "frontend_port": answers.frontend_port,
            "backup_host_path": answers.backup_path,
        }
        folder = self.destination.folder_path() if self.destination else ""
        if folder:
            problem = external_path_problem(folder)
            if problem:
                raise RecoveryStop(problem)
            machine["recovery_external_path"] = folder.replace("\\", "/")
        acme = strip_edge(answers.acme_email or "")
        if answers.domain != "localhost" and not acme and self.owner_hint:
            acme = self.owner_hint
        if acme:
            machine["acme_email"] = acme
        _write_private(
            self.work / "machine.json",
            json.dumps(machine, separators=(",", ":")) + "\n",
        )
        arguments = [
            "env-bootstrap",
            "--from",
            "/work/point",
            "--out",
            "/work/env.new",
            "--machine",
            "/work/machine.json",
            "--version",
            self.target_version,
            "--eol",
            "crlf" if self.system == "Windows" else "lf",
        ]
        example = next(
            (
                c
                for c in (
                    self.install_dir / "env.example",
                    BUNDLED_COMPOSE_PATH.parent / "env.example",
                )
                if c.is_file()
            ),
            None,
        )
        if example is not None:
            shutil.copyfile(example, self.work / "env.example")
            arguments += ["--env-example", "/work/env.example"]
        built = self.work / "env.new"
        built.unlink(missing_ok=True)
        code = self.run_plain(arguments)
        if code != 0:
            self.stop_step("Building the .env", code)
        if not built.is_file() or built.stat().st_size == 0:
            raise RecoveryStop("The .env was not produced.")
        written = next((e for e in self.events if e.get("event") == "env_written"), {})
        if written:
            self.say(
                f"  .env: {written.get('from_bundle')} key(s) from the secrets bundle, {written.get('regenerated')} generated here."
            )
            if written.get("skipped"):
                self.say(
                    "WARNING: Some bundle values could not be written to a .env (they hold line breaks); enter them again in the application."
                )
        # Bytes as the engine wrote them: UTF-8 without a byte-order mark, the line ending of this platform. Only
        # missing keys are appended, with their static defaults; no secret is generated or replaced here, and the
        # credential encryption key is never touched.
        raw = built.read_bytes()
        text = raw.decode("utf-8")
        eol = "\r\n" if "\r\n" in text else "\n"
        reconciled, _added = _append_missing_known_keys(text.replace("\r\n", "\n"))
        # The Docker project name, recorded so that renaming or moving this folder later never starts on new, empty
        # volumes. The one rule: a new installation is "erezagent" (chosen in prerequisites).
        reconciled = compose_project.with_project_name(
            reconciled, self.current_project()
        )
        if answers.domain != "localhost" and not re.search(
            r"(?m)^ACME_EMAIL=\S", reconciled
        ):
            self.say(
                "WARNING: No certificate e-mail is known for this domain: set ACME_EMAIL in .env before the first HTTPS "
                "start, or the certificate request will fail."
            )
        # The License Agreement accepted for this recovery replaces any record the recovery point carried.
        if self.eula_acceptance is not None:
            reconciled = legal_acceptance.with_acceptance(
                reconciled, self.eula_acceptance
            )
        descriptor = os.open(env_path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
        with os.fdopen(descriptor, "wb") as handle:
            handle.write(reconciled.replace("\n", eol).encode("utf-8"))
        built.unlink(missing_ok=True)
        _harden_env_permissions(env_path)
        (self.install_dir / "VERSION").write_text(self.target_version, encoding="utf-8")
        self.mark_done("env")
        self.say(
            ".env written (new database, cache and dashboard passwords; every earlier session is signed out)."
        )

    # -- step 9: images ---------------------------------------------------------------------------

    def pull_images(self) -> None:
        self.say(
            f"Step 9/13 -- Downloading the {brand.name()} {self.target_version} images..."
        )
        if self._docker(["docker", "compose", "pull"]).exit_code != 0:
            raise RecoveryStop(
                f"The {self.target_version} images could not be downloaded. Check the internet connection and the "
                f"free disk space, then try again. (If that release's images are no longer published, choose 'recover "
                f"onto {self.installer_version}'; the database is upgraded after it is restored.)"
            )
        # The images of the target release (the data gateway exists from 4.117.0 on).
        services = image_signatures.services_of(self.target_version)
        self.verify_signatures(
            [
                image_signatures.image_name(service, self.target_version)
                for service in services
            ],
            listed=self.verify_build_list(self.target_version, services),
        )
        for image in self.image_events:
            digest = image.get("digest")
            if not digest or str(image.get("tag")) != self.target_version:
                continue
            inspected = self._docker(
                [
                    "docker",
                    "image",
                    "inspect",
                    "--format",
                    '{{join .RepoDigests " "}}',
                    str(image.get("image")),
                ]
            )
            if str(digest) not in " ".join(inspected.lines):
                raise RecoveryStop(
                    f"The image {image.get('image')} on this machine does not match the digest recorded in the "
                    f"recovery point ({digest}). It may have been replaced; nothing was started."
                )
            self.say(f"  digest verified: {image.get('service')}")
        self.mark_done("images")

    # -- steps 10-11: database, key check, files --------------------------------------------------

    def _env_value(self, key: str, default: str) -> str:
        try:
            for line in reversed(
                (self.install_dir / ".env").read_text(encoding="utf-8").splitlines()
            ):
                if line.startswith(f"{key}="):
                    return line[len(key) + 1 :].strip().strip("\"'") or default
        except OSError:
            pass
        return default

    def restore_database(self) -> None:
        self.say("Step 10/13 -- Restoring the database (nothing else is running)...")
        if self.step_done("db"):
            self.say("  the database was already restored (resuming).")
            return
        if self._docker(["docker", "compose", "up", "-d", "db"]).exit_code != 0:
            self.project = self.current_project()
            clash = self.name_conflicts()
            if clash:
                raise RecoveryStop(self.conflict_message(", ".join(clash)))
            raise RecoveryStop(
                "The database container could not be started. Check: docker compose logs db"
            )
        user = self._env_value("POSTGRES_USER", "erezagent")
        for _ in range(40):
            ready = self._docker(
                ["docker", "compose", "exec", "-T", "db", "pg_isready", "-U", user]
            )
            if ready.exit_code == 0:
                break
            self.sleep(3)
        else:
            raise RecoveryStop(
                "The database did not become healthy. Check: docker compose logs db"
            )
        code = self.run_compose(["restore-db", "--from", "/work/point"])
        if code != 0:
            self.stop_step("Restoring the database", code)
        self.mark_done("db")
        self.say(
            "Database restored and held: no e-mail, charge or publication leaves this installation until you release the hold."
        )

    def restore_files(self) -> None:
        self.say("Step 11/13 -- Checking the credential key and restoring the files...")
        code = self.run_compose(["verify-sentinel", "--from", "/work/point"])
        if code != 0:
            self.stop_step("Checking the credential encryption key", code)
        if self.step_done("files"):
            self.say("  the files were already restored (resuming).")
            return
        uid = " ".join(
            self._docker(
                [
                    "docker",
                    "compose",
                    "run",
                    "--rm",
                    "--no-deps",
                    "-T",
                    "--entrypoint",
                    "id",
                    "api",
                    "-u",
                    "appuser",
                ]
            ).lines
        ).strip()
        gid = " ".join(
            self._docker(
                [
                    "docker",
                    "compose",
                    "run",
                    "--rm",
                    "--no-deps",
                    "-T",
                    "--entrypoint",
                    "id",
                    "api",
                    "-g",
                    "appuser",
                ]
            ).lines
        ).strip()
        recovered = self.install_dir / "install-state-recovered"
        recovered.mkdir(exist_ok=True)
        arguments = [
            "restore-files",
            "--from",
            "/work/point",
            "--install-state-dir",
            "/install-state-recovered",
        ]
        if uid.isdigit() and gid.isdigit():
            arguments += ["--chown", f"{uid}:{gid}"]
        code = self.run_compose(arguments, [f"{recovered}:/install-state-recovered"])
        if code != 0:
            self.stop_step("Restoring the files", code)
        self.mark_done("files")
        self.say(
            "Files restored. The host files of the lost machine are in ./install-state-recovered (review them; nothing was applied)."
        )

    # -- steps 12-13: start, verify, report -------------------------------------------------------

    @staticmethod
    def _http_health(port: int) -> bool:
        try:
            return (
                httpx.get(
                    f"http://localhost:{port}/api/health", timeout=8.0
                ).status_code
                == 200
            )
        except httpx.HTTPError:
            return False

    def start_stack(self) -> None:
        self.say(
            f"Step 12/13 -- Starting {brand.name()} (the hold keeps every external effect off)..."
        )
        manifest_candidates = [
            self.install_dir / "installer" / "images-manifest.json",
            BUNDLED_MANIFEST_PATH,
        ]
        for warning in install_state.write_mirror(
            self.install_dir, self.target_version, manifest_candidates
        ):
            self.say(f"WARNING: {warning}")
        if self._docker(["docker", "compose", "up", "-d"]).exit_code != 0:
            raise RecoveryStop(
                "docker compose up failed. Check logs: docker compose logs. Try again to continue from here."
            )
        self.repair_data_volume_ownership()
        port_text = self._env_value("API_PORT", "8000")
        port = int(port_text) if _PORT.fullmatch(port_text) else 8000
        self.say("Waiting for the API (up to 5 minutes)...")
        for _ in range(60):
            if self.health(port):
                self.say("API is healthy.")
                self.wait_for_services()
                self.mark_done("started")
                return
            self.sleep(5)
        raise RecoveryStop(
            "The API did not become healthy in 5 minutes. Check: docker compose logs api. The data is restored; try again to continue."
        )

    def repair_data_volume_ownership(self) -> None:
        """What install.sh does right after ``docker compose up``: hand the application user the data volumes and the
        backup and recovery folders it writes, so a new recovery point can be taken. The folder of someone else is
        never changed; the exact command is shown instead. Never stops the recovery."""
        compose_text = (self.install_dir / "docker-compose.yml").read_text(
            encoding="utf-8"
        )
        if not re.search(r"(?m)^  api:", compose_text) or ":/vault" not in compose_text:
            return
        result = self._docker(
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
                f"EREZAGENT_BACKUP_FOLDER_OWN={_backup_folder_is_installers(self.install_dir)}",
                "--entrypoint",
                "sh",
                "api",
                "-c",
                _DATA_VOLUME_FIX_SCRIPT,
            ]
        )
        if result.exit_code != 0:
            self.say(
                "WARNING: Could not verify ownership of the application data volumes (non-fatal, continuing)."
            )
            return
        fixed = [line for line in result.lines if line.startswith("fixed:")]
        if fixed:
            self.say(
                "Updated ownership of application data volumes: " + " ".join(fixed)
            )
        for line in result.lines:
            if line.startswith(("warn:/backups-external:", "warn:/backups:")):
                self.say(_recovery_folder_access_warning(self.install_dir, line))

    def wait_for_services(self, timeout_seconds: int = 300) -> None:
        """The API answering says nothing about the other containers: waits until every core service is running and
        healthy. Never stops the recovery (the data is already back); says what is not ready."""
        waited = 0
        while True:
            result = self._docker(["docker", "compose", "ps", "--format", "json"])
            rows: list[dict[str, Any]] = []
            for line in result.lines:
                try:
                    item = json.loads(line)
                except ValueError:
                    continue
                rows.extend(item if isinstance(item, list) else [item])
            rows = [row for row in rows if isinstance(row, dict)]
            if result.exit_code != 0 or not rows:
                self.say(
                    "WARNING: Could not read the container states from 'docker compose ps' -- skipping the per-container check."
                )
                return
            core: list[str] = []
            optional: list[str] = []
            for row in rows:
                name = str(row.get("Service") or row.get("Name") or "?")
                state = str(row.get("State") or "").lower()
                health = str(row.get("Health") or "").lower()
                if state == "running" and health in ("", "healthy"):
                    continue
                text = f"{name} ({state or 'unknown'}, health: {health or '-'})"
                (core if name in _CORE_SERVICES else optional).append(text)
            if not core:
                if optional:
                    self.say(
                        "WARNING: These optional containers are not running or healthy: "
                        + ", ".join(optional)
                    )
                return
            if waited >= timeout_seconds:
                self.say(
                    "WARNING: Not every service is healthy yet ("
                    + ", ".join(core)
                    + "); the Recovery tab in the application shows the state."
                )
                return
            self.sleep(5)
            waited += 5

    def restore_project_volumes(self, replace_existing: bool) -> None:
        """The data of deployed projects goes back into their Docker volumes through the sandbox executor, which is
        up by now (docs/100 section 22.6). A volume that could not be restored does not stop the recovery: the
        project stays stopped, a record to review is made, and the report says so. No project is started here."""
        if self.step_done("volumes"):
            self.say("  the project data was already handled (resuming).")
            return
        arguments = ["restore-volumes", "--from", "/work/point"]
        if replace_existing:
            arguments += ["--existing", "replace"]
        if self.run_compose(arguments) != 0:
            self.volumes_warning = (
                f"Project data was NOT confirmed as put back ({self.last_error or 'no message'}). Do not start any "
                "deployed project until you have checked its data (Backup Center > Recovery > Recovery Report); "
                "then run the recovery again to repeat this step."
            )
            self.volumes_note = (
                f"NOT CONFIRMED -- {self.last_error or 'the step failed'}. Do not start any deployed project "
                "until you have checked its data; run the recovery again."
            )
            self.say(f"WARNING: {self.volumes_warning}")
            self.pending.append(
                (
                    f"project data was not confirmed as put back ({self.last_error or 'no message'})",
                    "connect to the destination again and run the recovery with the same recovery point",
                )
            )
            return
        done = next((e for e in reversed(self.events) if e.get("event") == "done"), {})
        if int(done.get("restored") or 0) > 0:
            self.say(
                f"Project data restored into {done.get('restored')} Docker volume(s). The projects are not started: "
                "start each one yourself when you are ready."
            )
        if done.get("needs_attention"):
            self.volumes_warning = (
                "Some project data was not put back, or was not in the recovery point (see the records to review "
                "in the application and the Recovery Report). Those projects stay stopped; do not start one "
                "before you have decided what to do with its data."
            )
            self.volumes_note = (
                "some volumes were NOT put back or were not in the recovery point; see the records to review. "
                "Those projects stay stopped."
            )
            self.say(f"WARNING: {self.volumes_warning}")
        self.mark_done("volumes")

    def verify_and_report(
        self, point: Mapping[str, Any], replace_existing_volumes: bool = False
    ) -> str:
        self.say("Step 13/13 -- Verifying the recovered installation...")
        code = self.run_compose(["post-verify", "--from", "/work/point"])
        failed = [
            str(e.get("name"))
            for e in self.events
            if e.get("event") == "check" and e.get("state") == "failed"
        ]
        if code != 0:
            self.say(
                f"WARNING: Some checks failed: {' '.join(failed)}. The system stays on hold; open Backup Center > Recovery in the application."
            )
            self.pending.append(
                (
                    f"the final checks reported problems: {' '.join(failed) or '(see the log)'}",
                    "open Backup Center > Recovery in the application and look at each check; the system stays on hold until you release it",
                )
            )
        review_items = 0
        self.restore_project_volumes(replace_existing_volumes)
        if not self.step_done("finalized"):
            kind = self.state_get("dest_kind")
            arguments = ["finalize", "--from", "/work/point"]
            if kind == "folder" or self.secrets.get(S3_SECRET_ENV):
                arguments += ["--destination", "/work/destination.json"]
            else:
                self.say(
                    "WARNING: The destination was not told about this recovery, so a still-running old machine cannot be detected from there."
                )
            told = "--destination" in arguments
            if self.run_compose(arguments) == 0:
                if told:
                    self.mark_done("finalized")
                else:
                    # The records to review are made, but no epoch was written at the destination: not finished.
                    # Finalizing again with the bucket credentials is safe and writes it.
                    self.pending.append(
                        (
                            "the destination was not told about this recovery, so a still-running old machine "
                            "cannot be detected from there (no epoch was written)",
                            "connect to the destination again, enter the bucket credentials and run the recovery "
                            "with the same recovery point",
                        )
                    )
                done = next(
                    (e for e in reversed(self.events) if e.get("event") == "done"), {}
                )
                review_items = int(done.get("review_items") or 0)
            else:
                self.say(
                    f"WARNING: The reconciler did not finish ({self.last_error or 'no message'}). The system stays on hold; run the recovery again to continue."
                )
                self.pending.append(
                    (
                        f"the records to review were not made ({self.last_error or 'no message'})",
                        "connect to the destination again and run the recovery with the same recovery point",
                    )
                )
        self.rls_note = self.read_rls_note()
        return self.write_summary(point, failed, review_items)

    @staticmethod
    def _http_rls_status(port: int, api_key: str) -> int:
        """The HTTP status of the row-level-security check, 0 when the API does not answer."""
        try:
            return httpx.get(
                f"http://localhost:{port}/api/tenants/rls-status",
                headers={"Authorization": f"Bearer {api_key}"},
                timeout=15.0,
            ).status_code
        except httpx.HTTPError:
            return 0

    def read_rls_note(self) -> str:
        port_text = self._env_value("API_PORT", "8000")
        port = int(port_text) if _PORT.fullmatch(port_text) else 8000
        status = self.rls_status(port, self._env_value("EREZAGENT_API_KEY", ""))
        if 200 <= status < 300:
            return f"answered (HTTP {status})"
        if status in (401, 403):
            return f"needs a signed-in owner (HTTP {status}); the database check above already covers it"
        return f"not reachable (HTTP {status or 'none'})"

    def write_summary(
        self, point: Mapping[str, Any], failed: Sequence[str], review_items: int
    ) -> str:
        minutes = int((time.monotonic() - self.started) / 60)
        lines = [
            f"{brand.name()} recovery summary",
            "==========================",
            f"Recovery point:      {point.get('point_id')}",
            f"Made:                {point.get('created_at')}",
            f"Release restored:    v{self.target_version}  (installer v{self.installer_version})",
            f"Measured time:       {minutes} minute(s)",
            f"Failed checks:       {' '.join(failed) if failed else 'none'}",
            f"Records to review:   {review_items}",
            f"Project data:        {self.volumes_note}",
            f"Row-level security:  {self.rls_note}",
            *(
                [
                    "",
                    "Steps still to do (the data is back, these did not finish):",
                    *[
                        line
                        for what, how in self.pending
                        for line in (f"  - {what}", f"      to finish it: {how}")
                    ],
                ]
                if self.pending
                else []
            ),
            "",
            "The system is on hold: nothing is sent, charged or published until you release the hold.",
            "Machine-bound items to redo (they are never restored silently):",
            "  - re-enrol this installation with the provider (the provider link is paused)",
            "  - the Cloudflare tunnel, the domain and DNS, the certificates (they are issued again)",
            "  - connector sign-ins and registered webhooks that follow the public address",
            "  - the license or trial state is read from the restored files",
            "Switch the old machine off if it is still running.",
            "",
            "Next: open the application, sign in with your own (restored) account, open Backup Center >",
            "Recovery, work through the records to review, then release the hold.",
            "The full Recovery Report is stored in the application: Backup Center > Recovery > Recovery Report.",
        ]
        text = "\n".join(lines) + "\n"
        _write_private(self.install_dir / "recovery-summary.txt", text)
        return text

    # -- the whole run ----------------------------------------------------------------------------

    def run(
        self,
        point: Mapping[str, Any],
        answers: MachineAnswers,
        *,
        use_installer_version: bool = False,
        force: bool = False,
        keep_work: bool = False,
        replace_existing_volumes: bool = False,
    ) -> None:
        self.point = dict(point)
        self.pending = []
        finished = False
        # While a recovery runs nothing in this process may replace the credential encryption key (docs/100 6.3).
        previous_mode = os.environ.get("EREZAGENT_RECOVER_MODE")
        os.environ["EREZAGENT_RECOVER_MODE"] = "1"
        try:
            self.compatibility(point, force)
            self.download(point, use_installer_version)
            self.build_env(answers)
            self.pull_images()
            self.restore_database()
            self.restore_files()
            self.start_stack()
            self.verify_and_report(point, replace_existing_volumes)
            if self.volumes_warning:
                self.say(f"WARNING: {self.volumes_warning}")
            finished = True
        finally:
            self.secrets.pop(KEY_ENV, None)
            if previous_mode is None:
                os.environ.pop("EREZAGENT_RECOVER_MODE", None)
            else:
                os.environ["EREZAGENT_RECOVER_MODE"] = previous_mode
            if not finished or self.pending:
                self.leave_work(keep_work)
        if not keep_work and not self.pending:
            shutil.rmtree(self.work, ignore_errors=True)

    def leave_work(self, keep_work: bool) -> None:
        """A run that stopped, or ended with steps still to do, does not leave the decrypted point behind (unless the
        owner chose to keep it): the work folder and its state stay for the next run."""
        if keep_work:
            self.say(
                f"WARNING: {WORK_DIR_NAME} was kept and holds the decrypted data of the recovery point. Remove it when "
                "you are done."
            )
            return
        self.drop_decrypted()
        self.say(
            f"The decrypted copy of the recovery point was removed from {WORK_DIR_NAME}; a later run downloads it again "
            "and asks for the recovery key again."
        )


# ── detection ────────────────────────────────────────────────────────────────


def detect(install_dir: Path) -> dict[str, Any]:
    work = install_dir / WORK_DIR_NAME
    state: dict[str, str] = {}
    try:
        for line in (work / "state").read_text(encoding="utf-8").splitlines():
            key, _, value = line.partition("=")
            state[key] = value
    except OSError:
        state = {}
    env_present = (install_dir / ".env").is_file()
    resumable = bool(state) and (not env_present or state.get("done_env") == "1")
    return {
        "install_dir": str(install_dir),
        "env_present": env_present,
        "work_present": work.is_dir(),
        "resumable": resumable,
        "point_id": state.get("point_id", ""),
        "dest_kind": state.get("dest_kind", ""),
        "steps_done": sorted(
            k[5:] for k, v in state.items() if k.startswith("done_") and v == "1"
        ),
        "installer_version": installer_version(),
        "blocked": env_present and not resumable,
        "message": (
            "This folder already holds an installation (.env). Recovery needs a folder with no .env."
            if env_present and not resumable
            else ""
        ),
    }


# ── sessions and runs ────────────────────────────────────────────────────────


@dataclass
class _Session:
    install_dir: Path
    destination: DestinationSpec
    points: list[dict[str, Any]] = field(default_factory=list)
    recovery_key: str = field(default="", repr=False)


_SESSION: _Session | None = None
_ANSI = re.compile(r"\x1b\[[0-9;?]*[ -/]*[@-~]")


class _Run:
    def __init__(self, install_dir: Path, log_path: Path) -> None:
        self.install_dir = install_dir
        self.log_path = log_path
        self.finished = False

    def say(self, text: str) -> None:
        with self.log_path.open("a", encoding="utf-8") as handle:
            handle.write(text.rstrip("\n") + "\n")


_ACTIVE: _Run | None = None
_BACKGROUND: set[asyncio.Task[None]] = set()


@atexit.register
def _remove_last_log() -> None:
    if _ACTIVE is not None:
        _ACTIVE.log_path.unlink(missing_ok=True)


def make_recovery(
    install_dir: Path, say: Callable[[str], None], destination: DestinationSpec | None
) -> Recovery:
    """Seam for tests: the real docker runner, and the installer's own version."""
    return Recovery(
        install_dir,
        DockerRunner(),
        say,
        installer_version=installer_version(),
        destination=destination,
    )


class ConnectRequest(DestinationSpec):
    install_dir: str
    # The License Agreement box of the recovery screen (legal_acceptance.py); without it nothing is done.
    accept_eula: bool = False
    eula_version: str = ""
    accepted_by: str = ""
    # The same overrides as the command line: continue below the memory/CPU minimum, although a port is in use, or past
    # the disk checks.
    skip_hardware_check: bool = False
    skip_port_check: bool = False
    force: bool = False


class KeyRequest(BaseModel):
    install_dir: str
    point_id: str
    installation_id: str = ""
    recovery_key: str = Field(default="", repr=False)


class StartRequest(BaseModel):
    install_dir: str
    point_id: str
    domain: str = "localhost"
    api_port: str = "8000"
    frontend_port: str = "3000"
    backup_path: str = "./backups"
    acme_email: str = ""
    use_installer_version: bool = False
    force: bool = False
    keep_work: bool = False
    replace_existing_volumes: bool = False
    # The License Agreement box of the recovery screen, checked again before the recovery starts.
    accept_eula: bool = False
    eula_version: str = ""
    accepted_by: str = ""


def _folder(raw: str) -> Path:
    try:
        return resolve_install_dir(raw)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


def _connect_blocking(run: _Run, req: ConnectRequest) -> None:
    global _SESSION
    install_dir = run.install_dir
    _acceptance, refusal = legal_acceptance.check(
        req.accept_eula,
        req.eula_version,
        req.accepted_by,
        legal_acceptance.CHANNEL_RECOVER,
    )
    if refusal:
        run.say(f"ERROR: {refusal}")
        return
    destination = DestinationSpec(
        **req.model_dump(
            exclude={
                "install_dir",
                "skip_hardware_check",
                "skip_port_check",
                "force",
                "accept_eula",
                "eula_version",
                "accepted_by",
            }
        )
    )
    recovery = make_recovery(install_dir, run.say, destination)
    try:
        recovery.prerequisites()
        recovery.prepare_folder()
        recovery.preflight(
            skip_hardware=req.skip_hardware_check,
            skip_ports=req.skip_port_check,
            force=req.force,
        )
        points = recovery.connect(destination)
    except RecoveryStop as exc:
        run.say(f"ERROR: {exc}")
        return
    _SESSION = _Session(install_dir=install_dir, destination=destination, points=points)
    shown = [
        {
            key: point.get(key)
            for key in (
                "point_id",
                "installation_id",
                "created_at",
                "app_version",
                "alembic_head",
                "total_bytes",
                "key_fingerprint",
                "damaged",
            )
        }
        for point in points
    ]
    run.say("RESULT: " + json.dumps({"points": shown}))
    run.say("DONE")


def _start_blocking(run: _Run, req: StartRequest) -> None:
    acceptance, refusal = legal_acceptance.check(
        req.accept_eula,
        req.eula_version,
        req.accepted_by,
        legal_acceptance.CHANNEL_RECOVER,
    )
    if acceptance is None:
        run.say(f"ERROR: {refusal}")
        return
    session = _SESSION
    if (
        session is None
        or session.install_dir != run.install_dir
        or not session.recovery_key
    ):
        run.say("ERROR: Connect to the destination and check the recovery key first.")
        return
    point = next((p for p in session.points if p.get("point_id") == req.point_id), None)
    if point is None:
        run.say(f"ERROR: There is no recovery point '{req.point_id}' in the list.")
        return
    recovery = make_recovery(run.install_dir, run.say, session.destination)
    recovery.eula_acceptance = acceptance
    recovery.secrets = {
        **session.destination.secret_env(),
        KEY_ENV: session.recovery_key,
    }
    try:
        recovery.run(
            point,
            MachineAnswers(
                req.domain,
                req.api_port,
                req.frontend_port,
                req.backup_path,
                req.acme_email,
            ),
            use_installer_version=req.use_installer_version,
            force=req.force,
            keep_work=req.keep_work,
            replace_existing_volumes=req.replace_existing_volumes,
        )
    except RecoveryStop as exc:
        run.say(f"ERROR: {exc}")
        run.say(
            "Nothing is half-written: start the recovery again to continue from this point."
        )
        return
    finally:
        session.recovery_key = ""
    if recovery.pending:
        run.say(
            f"WARNING: {brand.name()} is recovered, with steps still to do. The system is on hold; the steps below did not finish."
        )
        for what, how in recovery.pending:
            run.say(f"PARTIAL: {what} -- to finish it: {how}")
    run.say("DONE")


async def _run_in_thread(run: _Run, work: Callable[[_Run], None]) -> None:
    try:
        await asyncio.to_thread(work, run)
    except Exception as exc:  # noqa: BLE001 -- the run must always end with a line a page can act on
        run.say(
            f"ERROR: The recovery stopped unexpectedly: {type(exc).__name__}: {exc}"
        )
    finally:
        # The whole run goes into the installer log too (secrets redacted, installer_log.py).
        try:
            installer_log.attach_install_dir(run.install_dir)
            for line in run.log_path.read_text(
                encoding="utf-8", errors="replace"
            ).splitlines():
                installer_log.write(_ANSI.sub("", line).rstrip())
        except OSError:
            pass
        run.finished = True


async def _tail(run: _Run) -> AsyncGenerator[str, None]:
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
            line = _ANSI.sub("", raw.decode("utf-8", errors="replace")).rstrip()
            if line.strip():
                yield f"data: {line}\n\n"
        if finished and not chunk:
            last = _ANSI.sub("", pending.decode("utf-8", errors="replace")).rstrip()
            if last.strip():
                yield f"data: {last}\n\n"
            return
        if not chunk:
            await asyncio.sleep(0.3)


async def _stream(
    install_dir: Path, work: Callable[[_Run], None]
) -> AsyncGenerator[str, None]:
    global _ACTIVE
    run = _ACTIVE
    if run is not None and not run.finished:
        yield "data: ERROR: Another recovery step is still running; showing its progress.\n\n"
    else:
        if run is not None:
            run.log_path.unlink(missing_ok=True)
        handle, name = tempfile.mkstemp(prefix="erezagent-recover-", suffix=".log")
        os.close(handle)
        run = _Run(install_dir, Path(name))
        _ACTIVE = run
        task = asyncio.create_task(_run_in_thread(run, work))
        _BACKGROUND.add(task)
        task.add_done_callback(_BACKGROUND.discard)
    async for event in _tail(run):
        yield event


def _sse(generator: AsyncGenerator[str, None]) -> StreamingResponse:
    return StreamingResponse(
        generator,
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )


@router.get("/recover/status")
async def recover_status(install_dir: str) -> dict[str, Any]:
    """What is in the folder, and whether an interrupted recovery can be resumed."""
    return await asyncio.to_thread(detect, _folder(install_dir))


@router.post("/recover/connect")
async def recover_connect(req: ConnectRequest) -> StreamingResponse:
    folder = _folder(req.install_dir)
    return _sse(_stream(folder, lambda run: _connect_blocking(run, req)))


@router.post("/recover/check-key")
async def recover_check_key(req: KeyRequest) -> dict[str, Any]:
    """The recovery key against one point's header, before anything large is downloaded."""
    folder = _folder(req.install_dir)
    session = _SESSION
    if session is None or session.install_dir != folder:
        raise HTTPException(status_code=409, detail="Connect to the destination first.")
    point = next((p for p in session.points if p.get("point_id") == req.point_id), None)
    if point is None:
        raise HTTPException(
            status_code=404, detail="There is no such recovery point in the list."
        )
    lines: list[str] = []
    recovery = make_recovery(folder, lines.append, session.destination)
    recovery.secrets = {**session.destination.secret_env()}

    def check() -> dict[str, Any]:
        return recovery.check_key(
            req.point_id,
            req.installation_id or str(point.get("installation_id", "")),
            req.recovery_key,
            point,
        )

    try:
        opened = await asyncio.to_thread(check)
    except RecoveryStop as exc:
        raise HTTPException(
            status_code=400,
            detail={"message": str(exc), "code": recovery.last_code or "recovery"},
        ) from exc
    session.recovery_key = req.recovery_key.strip()
    made = _parse_time(str(point.get("created_at", "")))
    seconds = (datetime.now(UTC) - made).total_seconds() if made else -1
    return {
        "ok": True,
        "point_id": req.point_id,
        "created_at": point.get("created_at"),
        "app_version": point.get("app_version"),
        "installer_version": installer_version(),
        "potential_data_loss_seconds": max(0, int(seconds)),
        "potential_data_loss": human_age(seconds),
        "taken_while_held": bool(opened.get("taken_while_held")),
    }


@router.post("/recover/start")
async def recover_start(req: StartRequest) -> StreamingResponse:
    folder = _folder(req.install_dir)
    return _sse(_stream(folder, lambda run: _start_blocking(run, req)))


@router.get("/recover/summary")
async def recover_summary(install_dir: str) -> dict[str, str]:
    path = _folder(install_dir) / "recovery-summary.txt"
    if not path.is_file():
        raise HTTPException(
            status_code=404, detail="There is no recovery summary in this folder."
        )
    return {"summary": path.read_text(encoding="utf-8")}


class DiscardRequest(BaseModel):
    install_dir: str


@router.post("/recover/discard")
async def recover_discard(req: DiscardRequest) -> dict[str, bool]:
    """Delete the work folder: it holds the decrypted data of a recovery point."""
    global _SESSION
    folder = _folder(req.install_dir)
    await asyncio.to_thread(shutil.rmtree, folder / WORK_DIR_NAME, True)
    _SESSION = None
    return {"discarded": True}
