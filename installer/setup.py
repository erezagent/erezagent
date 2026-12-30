#!/usr/bin/env python3
"""
ErezAgent Setup Wizard

Interactive installer that:
  1. Checks prerequisites (Docker, ports, RAM, free disk space for the images)
  2. Builds .env interactively (no API key left blank)
  3. Creates required directories (vault/, repos/, licenses/)
  4. Starts services with docker compose
  5. Waits for API health
  6. Generates installer-report.json support bundle

Usage:
  python3 setup.py              # interactive
  python3 setup.py --check      # prerequisite check only, no install
  python3 setup.py --force      # continue although the free-disk check says there is not enough room
  python3 setup.py --report     # regenerate report for existing install
  python3 setup.py --accept-eula --accepted-by "NAME"
                                # accept the License Agreement for an unattended installation
                                # (without a terminal and without these flags nothing is installed)
"""

from __future__ import annotations

import argparse
import datetime
import importlib.util
import json
import os
import platform
import re
import socket
import subprocess
import sys
import time
from pathlib import Path
from types import ModuleType
from typing import Any

# ── Constants ─────────────────────────────────────────────────────────────────

# Reads the sibling VERSION file rather than a hardcoded string -- the same fix
# already applied to install.sh (see its own comment at the same spot). A
# hardcoded literal here drifted for 20+ releases (last bumped at v3.84.0)
# because nothing forced it to stay in sync with every release's real version.
try:
    VERSION = (Path(__file__).parent / "VERSION").read_text(encoding="utf-8").strip()
except OSError:
    VERSION = "latest"


def _brand_name() -> str:
    """The product name to show: BRAND_NAME of a brand.env beside the installer, read by the web installer's
    web_installer/backend/brand.py (never executed; the default name when that file is missing)."""
    path = Path(__file__).parent / "web_installer" / "backend" / "brand.py"
    try:
        spec = importlib.util.spec_from_file_location("installer_brand", path)
        if spec is None or spec.loader is None:
            return "ErezAgent"
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return str(module.name())
    except Exception:  # any failure keeps the default name
        return "ErezAgent"


BRAND_NAME = _brand_name()
REQUIRED_DOCKER_VERSION = (24, 0, 0)
REQUIRED_RAM_GB = 8
RECOMMENDED_RAM_GB = 16
# The ports docker-compose.yml publishes are read from the compose file itself (host_preflight.py, the same list
# install.ps1 and the web installer check); this is only the fallback when that file is missing.
REQUIRED_PORTS = [80, 443, 8000, 3000, 9090, 3001, 3100, 3200, 4318, 8080, 9100]
HEALTH_URL = "http://localhost:8000/api/health"
# A cold-started API takes about two minutes (docker-compose.yml's api healthcheck allows a
# 180s start period), so wait up to 5 minutes like the other installers.
HEALTH_RETRIES = 100
HEALTH_INTERVAL = 3

# ── Terminal colours ───────────────────────────────────────────────────────────

CYAN = "\033[96m"
GREEN = "\033[92m"
YELLOW = "\033[93m"
RED = "\033[91m"
BOLD = "\033[1m"
RESET = "\033[0m"

USE_COLOUR = sys.stdout.isatty() and platform.system() != "Windows"


def _c(text: str, *codes: str) -> str:
    if not USE_COLOUR:
        return text
    return "".join(codes) + text + RESET


def info(msg: str) -> None:
    print(_c(f"  [INFO]  {msg}", CYAN))


def ok(msg: str) -> None:
    print(_c(f"  [ OK ]  {msg}", GREEN))


def warn(msg: str) -> None:
    print(_c(f"  [WARN]  {msg}", YELLOW))


def fail(msg: str) -> None:
    print(_c(f"  [FAIL]  {msg}", RED, BOLD))
    sys.exit(1)


def section(title: str) -> None:
    bar = "─" * 54
    print(f"\n{_c(bar, CYAN)}")
    print(_c(f"  {title}", CYAN, BOLD))
    print(_c(bar, CYAN))


# ── Prerequisites ─────────────────────────────────────────────────────────────


def _run(
    cmd: list[str],
    *,
    capture: bool = True,
    check: bool = False,
    cwd: Path | None = None,
) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, capture_output=capture, text=True, check=check, cwd=cwd)


def check_docker() -> dict[str, Any]:
    result: dict[str, Any] = {
        "docker_found": False,
        "compose_found": False,
        "daemon_running": False,
        "docker_version": None,
        "compose_version": None,
    }

    r = _run(["docker", "--version"])
    if r.returncode != 0:
        return result
    result["docker_found"] = True

    match = re.search(r"(\d+)\.(\d+)\.(\d+)", r.stdout)
    if match:
        major, minor, patch = (
            int(match.group(1)),
            int(match.group(2)),
            int(match.group(3)),
        )
        result["docker_version"] = f"{major}.{minor}.{patch}"
        if (major, minor, patch) < REQUIRED_DOCKER_VERSION:
            warn(
                f"Docker {major}.{minor}.{patch} found; {REQUIRED_DOCKER_VERSION[0]}+ required."
            )
    else:
        result["docker_version"] = r.stdout.strip()

    r2 = _run(["docker", "compose", "version"])
    if r2.returncode == 0:
        result["compose_found"] = True
        m2 = re.search(r"[\d]+\.[\d]+\.[\d]+", r2.stdout)
        result["compose_version"] = m2.group(0) if m2 else r2.stdout.strip()

    r3 = _run(["docker", "info"])
    result["daemon_running"] = r3.returncode == 0

    return result


def _load_backend(name: str) -> ModuleType:
    """A module shared with the web installer, loaded from its file next to this folder."""
    if name in sys.modules:
        return sys.modules[name]
    path = Path(__file__).parent / "web_installer" / "backend" / f"{name}.py"
    spec = importlib.util.spec_from_file_location(name, path)
    if spec is None or spec.loader is None:
        raise ImportError(f"Cannot load {path}")
    module = importlib.util.module_from_spec(spec)
    # The shared modules import their neighbours by name (host_preflight imports disk_preflight), as they do when
    # the web installer runs from its own folder; a module that fails to load is not left behind half made.
    folder = str(path.parent)
    sys.path.insert(0, folder)
    sys.modules[name] = module
    try:
        spec.loader.exec_module(module)
    except BaseException:
        sys.modules.pop(name, None)
        raise
    finally:
        sys.path.remove(folder)
    return module


def check_ports(compose_file: Path | None = None) -> dict[int, bool]:
    """{port: free} for the ports docker-compose.yml really publishes (80 and 443 on every interface, the API,
    front-end and monitoring ports on 127.0.0.1). A port this installation's own containers hold counts as free."""
    compose_path = compose_file or Path(__file__).parent / "docker-compose.yml"
    try:
        compose_text = compose_path.read_text(encoding="utf-8")
    except OSError:
        compose_text = ""
    _load_backend("compose_project")
    preflight = _load_backend("host_preflight")
    if compose_text:
        states = preflight.check_ports(compose_text)
        return {state.port: (not state.in_use or state.own) for state in states}
    results: dict[int, bool] = {}
    for port in REQUIRED_PORTS:
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        sock.settimeout(0.5)
        busy = sock.connect_ex(("127.0.0.1", port)) == 0
        sock.close()
        results[port] = not busy  # True = free
    return results


def check_ram() -> float:
    """Return available RAM in GB. Best-effort; returns 0.0 if undetectable."""
    try:
        if platform.system() == "Linux":
            with open("/proc/meminfo") as f:
                for line in f:
                    if line.startswith("MemTotal:"):
                        kb = int(line.split()[1])
                        return round(kb / 1024 / 1024, 1)
        elif platform.system() == "Darwin":
            r = _run(["sysctl", "-n", "hw.memsize"])
            if r.returncode == 0:
                return round(int(r.stdout.strip()) / 1024**3, 1)
        elif platform.system() == "Windows":
            r = _run(["wmic", "computersystem", "get", "TotalPhysicalMemory"])
            if r.returncode == 0:
                for line in r.stdout.splitlines():
                    line = line.strip()
                    if line.isdigit():
                        return round(int(line) / 1024**3, 1)
    except Exception:
        pass
    return 0.0


def _load_disk_preflight() -> ModuleType:
    """The free-disk logic shared with the web installer (the same checks as
    lib/disk-preflight.sh and .ps1), loaded from its file next to this folder."""
    return _load_backend("disk_preflight")


def _load_install_state() -> ModuleType:
    """The install-state mirror writer shared with the web installer (the same files as
    lib/install-state.sh and .ps1), loaded from its file next to this folder."""
    return _load_backend("install_state")


def _load_compose_version() -> ModuleType:
    """The Docker Compose version check shared with the web installer (the same
    rules as lib/compose-version.sh and .ps1), loaded from its file next to this folder."""
    return _load_backend("compose_version")


def _load_startup_guard_repair() -> ModuleType:
    """The .env repair shared with the web installer (the same rules as
    lib/ensure-env-keys.sh and .ps1), loaded from its file next to this folder."""
    return _load_backend("startup_guard_repair")


def _load_lib(name: str) -> ModuleType:
    """A helper module of this folder's lib/ (env_questions.py, setup_launch.py), loaded from its file."""
    key = f"installer_lib_{name}"
    if key in sys.modules:
        return sys.modules[key]
    path = Path(__file__).parent / "lib" / f"{name}.py"
    spec = importlib.util.spec_from_file_location(key, path)
    if spec is None or spec.loader is None:
        raise ImportError(f"Cannot load {path}")
    module = importlib.util.module_from_spec(spec)
    sys.modules[key] = module
    try:
        spec.loader.exec_module(module)
    except BaseException:
        sys.modules.pop(key, None)
        raise
    return module


def _env_text(path: Path) -> str:
    """The text of an .env file. A file that is not valid UTF-8 never raises: the other bytes come back as lone
    surrogates and ``_write_env_text`` writes them back as the same bytes, so a line nobody touched keeps its bytes."""
    return path.read_bytes().decode("utf-8", "surrogateescape")


def _write_env_text(path: Path, text: str) -> None:
    path.write_bytes(text.encode("utf-8", "surrogateescape"))


def repair_existing_env(env_path: Path) -> list[str]:
    """Correct the values in a kept .env that the API refuses to start with
    (LICENSE_MODE=dev from an older template, DISABLE_AUTH, weak secrets).
    Returns a message per change."""
    repair = _load_startup_guard_repair()
    text = _env_text(env_path)
    fixed, messages = repair.repair_startup_guards(text)
    if messages:
        _write_env_text(env_path, fixed)
    return messages


def check_disk(force: bool) -> Any:
    """Is there room on Docker's disk for the images that are not on this host
    yet? Measures the disk Docker stores its images on, not the install folder."""
    return _load_disk_preflight().check(
        VERSION,
        force=force,
        manifest_path=Path(__file__).parent / "images-manifest.json",
    )


def run_preflight(force: bool = False) -> dict[str, Any]:
    section("Preflight Checks")

    docker_info = check_docker()
    ports = check_ports()
    ram_gb = check_ram()
    disk = check_disk(force)

    issues: list[str] = []

    # Docker
    if not docker_info["docker_found"]:
        issues.append("Docker not found — install Docker 24+")
        fail("Docker is required. Install from https://docs.docker.com/get-docker/")
    else:
        ok(f"Docker {docker_info['docker_version']} found")

    if not docker_info["compose_found"]:
        issues.append("Docker Compose v2 not found")
        fail("Docker Compose v2 is required (docker compose, not docker-compose).")
    else:
        ok(f"Docker Compose {docker_info['compose_version']} found")
        compose = _load_compose_version().check()
        if not compose.ok:
            fail(compose.message)
        elif compose.message:
            warn(compose.message)

    if not docker_info["daemon_running"]:
        issues.append("Docker daemon not running")
        fail("Docker daemon is not running. Start Docker Desktop / dockerd and retry.")
    else:
        ok("Docker daemon running")

    # Ports
    for port, free in ports.items():
        if free:
            ok(f"Port {port} free")
        else:
            issues.append(f"Port {port} already in use")
            warn(
                f"Port {port} is in use — stop the conflicting process before installing."
            )

    port_ok = all(ports.values())

    # RAM
    if ram_gb > 0:
        if ram_gb < REQUIRED_RAM_GB:
            issues.append(f"RAM {ram_gb}GB < required {REQUIRED_RAM_GB}GB")
            warn(
                f"Only {ram_gb}GB RAM detected. Minimum {REQUIRED_RAM_GB}GB required; {RECOMMENDED_RAM_GB}GB recommended."
            )
        elif ram_gb < RECOMMENDED_RAM_GB:
            ok(f"RAM {ram_gb}GB (minimum met; {RECOMMENDED_RAM_GB}GB recommended)")
        else:
            ok(f"RAM {ram_gb}GB")
    else:
        warn(
            f"Could not detect RAM — ensure at least {REQUIRED_RAM_GB} GB is available."
        )

    # Disk
    if not disk.ok:
        issues.append(disk.headline)
        for line in disk.lines:
            warn(line.strip())
    elif disk.free_mb is None and disk.required_mb > 0:
        warn(disk.headline)
    else:
        ok(disk.headline)

    return {
        "passed": not issues and port_ok,
        "disk_ok": disk.ok,
        "issues": issues,
        "docker": docker_info,
        "ports": {str(p): ("free" if f else "in_use") for p, f in ports.items()},
        "ram_gb": ram_gb,
        "disk_free_gb": round(disk.free_mb / 1024, 1)
        if disk.free_mb is not None
        else 0.0,
    }


# ── .env Builder ──────────────────────────────────────────────────────────────


def _prompt(
    label: str, default: str = "", secret: bool = False, required: bool = False
) -> str:
    suffix = f" [{default}]" if default and not secret else ""
    prompt_str = f"  {_c(label + suffix, CYAN)}: "
    empty_answers = 0
    while True:
        try:
            if secret:
                import getpass

                value = getpass.getpass(prompt_str)
            else:
                value = input(prompt_str)
        except EOFError:
            value = ""
        value = value.strip() or default
        if required and not value:
            empty_answers += 1
            if empty_answers >= 5:
                fail(
                    f"{label} is needed and no answer was given, so the installation was stopped before "
                    "anything was changed. Run the installer again in a terminal and type it when asked."
                )
            print(_c("  Required — cannot be empty.", YELLOW))
            continue
        return value


# A SendGrid key is letters, digits and ". _ -" only; a sender is one plain address
# (letters, digits and "._%+-" before the @, a dotted domain of letters, digits and
# "-" after it). Both are written into .env as a single line, so anything else --
# quotes, "$", "\\", "#", spaces -- is refused.
_SENDGRID_KEY_RE = re.compile(r"^[A-Za-z0-9._-]+$")
_SENDER_ADDRESS_RE = re.compile(r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$")


def email_delivery_env(sendgrid_key: str, from_address: str) -> dict[str, str]:
    """The .env values for the optional email step.

    Without a valid key and sender address the provider stays ``mock``: nothing
    is emailed, and trial and license reminders appear in the app and via
    Telegram only.
    """
    if _SENDGRID_KEY_RE.fullmatch(sendgrid_key) and _SENDER_ADDRESS_RE.fullmatch(
        from_address
    ):
        return {
            "EMAIL_PROVIDER": "sendgrid",
            "SENDGRID_API_KEY": sendgrid_key,
            "EMAIL_FROM_ADDRESS": from_address,
        }
    return {"EMAIL_PROVIDER": "mock", "SENDGRID_API_KEY": ""}


def _prompt_email_delivery() -> dict[str, str]:
    """Optional: SendGrid so trial reminders, approval alerts and briefings are emailed."""
    info("Email delivery (optional)")
    info(
        "Without it, trial and license reminders appear in the app and via Telegram only."
    )
    key = _prompt("SendGrid API key (Enter to skip)", secret=True)
    if not key:
        return email_delivery_env("", "")
    sender = _prompt("Sender address verified in SendGrid")
    values = email_delivery_env(key, sender)
    if values["EMAIL_PROVIDER"] != "sendgrid":
        warn(
            "A valid SendGrid API key and sender address are both needed -- email stays off."
        )
    return values


def _generate_secret(length: int = 32) -> str:
    import secrets as _secrets

    return _secrets.token_hex(length)


def _generate_fernet() -> str:
    try:
        from cryptography.fernet import Fernet

        return Fernet.generate_key().decode()
    except ImportError:
        import base64
        import os

        return base64.urlsafe_b64encode(os.urandom(32)).decode()


def build_env(install_dir: Path) -> dict[str, str]:
    section("Configuration Wizard")
    print("  Answer each prompt. Press Enter to accept defaults where shown.")
    print("  Secret fields will not echo your input.\n")

    env: dict[str, str] = {}

    # Owner
    owner_name = _prompt("Owner name", "Erez")
    env["OWNER_NAME"] = owner_name
    env["VITE_OWNER_NAME"] = owner_name
    env["APP_NAME"] = "ErezAgent"
    env["APP_ENV"] = "production"
    env["LOG_LEVEL"] = "INFO"
    env["API_BASE_URL"] = "http://localhost:8000"

    # Auth
    env["ADMIN_USERNAME"] = _prompt("Admin login username", "admin")
    env["ADMIN_PASSWORD"] = _prompt("Admin login password", required=True, secret=True)
    env["JWT_SECRET_KEY"] = _generate_secret(32)
    env["JWT_TTL_HOURS"] = "168"
    env["DISABLE_AUTH"] = "false"

    # API key
    env["EREZAGENT_API_KEY"] = _generate_secret(32)

    # Database
    pg_pass = _generate_secret(24)
    env["POSTGRES_PASSWORD"] = pg_pass
    env["DATABASE_URL"] = (
        f"postgresql+psycopg://erezagent:{pg_pass}@postgres:5432/erezagent"
    )
    # Redis runs with --requirepass ${REDIS_PASSWORD}; a password-less
    # REDIS_URL would be rejected by it.
    redis_pass = _generate_secret(24)
    env["REDIS_PASSWORD"] = redis_pass
    env["REDIS_URL"] = f"redis://:{redis_pass}@redis:6379/0"
    # Internal service-to-service tokens (sandbox-executor, doc-renderer):
    # blank makes those services reject every request from the API.
    env["SANDBOX_EXECUTOR_INTERNAL_TOKEN"] = _generate_secret(48)
    env["DOC_RENDERER_INTERNAL_TOKEN"] = _generate_secret(48)
    # v4.107.0: the optional built-in browser sidecar's shared secret.
    env["PLAYWRIGHT_MCP_TOKEN"] = _generate_secret(48)
    # v4.117.0: the data gateway's shared secret (data sources); blank means not available.
    env["DATA_GATEWAY_INTERNAL_TOKEN"] = _generate_secret(48)
    # v4.121.0: the shared secret Grafana sends with a monitoring alert to the application.
    env["GRAFANA_ALERT_WEBHOOK_SECRET"] = _generate_secret(48)

    # Release 2 (v3.106.0): non-superuser role the running app connects as,
    # so Row-Level Security is actually enforced -- see
    # docs/46_PERSONAL_CHIEF_OF_STAFF.md 6.3. Provisioned automatically by
    # migration 205 on first start.
    pg_app_pass = _generate_secret(24)
    env["POSTGRES_APP_USER"] = "erezagent_app"
    env["POSTGRES_APP_PASSWORD"] = pg_app_pass
    env["APP_DATABASE_URL"] = (
        f"postgresql+psycopg://erezagent_app:{pg_app_pass}@postgres:5432/erezagent"
    )

    # Encryption
    env["CREDENTIAL_ENCRYPTION_KEY"] = _generate_fernet()

    # CORS
    env["ALLOWED_ORIGINS"] = "http://localhost:3000"

    # AI
    print()
    info("AI Model Provider")
    env["ANTHROPIC_API_KEY"] = _prompt(
        "Anthropic API key (sk-ant-…, Enter to add it later)", secret=True
    )
    env["OPENAI_API_KEY"] = _prompt("OpenAI API key (sk-proj-…, optional)", secret=True)
    # DeepSeek, xAI Grok, Mistral (v4.29.0) -- optional, real provider code
    # ships regardless; each stays unverified until a real key is set.
    env["DEEPSEEK_API_KEY"] = _prompt("DeepSeek API key (optional)", secret=True)
    env["XAI_API_KEY"] = _prompt("xAI Grok API key (optional)", secret=True)
    env["MISTRAL_API_KEY"] = _prompt("Mistral API key (optional)", secret=True)
    # v4.62.0: the "default model" prompt that used to be here is retired --
    # each agent's default model is now a real, admin-editable DB value
    # (agents.default_model, seeded per-agent, changeable in Agent Network),
    # not a single install-time env var.
    # v4.71.0 fix: was DEFAULT_EMBEDDING_MODEL, a dead var -- Settings reads
    # EMBEDDING_MODEL. EMBEDDING_PROVIDER removed, zero consumers anywhere
    # in backend/.
    env["EMBEDDING_MODEL"] = "text-embedding-3-small"
    # No AI key at all: a first installation starts in test mode (like install.sh) instead of failing every AI call.
    # An installation that already holds data is never switched: its keys may have been entered in the application.
    env["MODEL_PROVIDER_OVERRIDE"] = ""
    if not any(
        env.get(key)
        for key in (
            "ANTHROPIC_API_KEY",
            "OPENAI_API_KEY",
            "DEEPSEEK_API_KEY",
            "XAI_API_KEY",
            "MISTRAL_API_KEY",
        )
    ):
        if _is_fresh_installation(install_dir / ".env"):
            env["MODEL_PROVIDER_OVERRIDE"] = "mock"
            warn(
                "No AI key was entered, so the AI runs in test mode (no real answers) for now. To turn it on later, "
                "run: python installer/setup.py --reconfigure   (the administrator can also add a key in the app, "
                "under Settings)"
            )
        else:
            warn(
                f"No AI key was entered. This computer already holds {BRAND_NAME} data, so nothing was switched to "
                "test mode: keys added in the application are used as they are. To add a key here, run: "
                "python installer/setup.py --reconfigure"
            )
    env["RESOURCE_CHALLENGER_ENABLED"] = "false"

    # Optional connectors
    print()
    info("Optional Connectors (press Enter to skip)")
    env["TELEGRAM_BOT_TOKEN"] = _prompt("Telegram Bot Token (optional)", secret=True)
    env["TELEGRAM_OWNER_CHAT_ID"] = _prompt("Telegram Owner Chat ID (optional)")
    env["PERPLEXITY_API_KEY"] = _prompt(
        "Perplexity API key (optional, for morning briefing)", secret=True
    )
    env["OPENWEATHERMAP_API_KEY"] = _prompt(
        "OpenWeatherMap API key (optional)", secret=True
    )
    env["EXECUTIVE_LOCATION"] = _prompt("Your city for weather", "Tel Aviv")

    # Email delivery (optional)
    print()
    email_env = _prompt_email_delivery()

    # Licensing
    print()
    info("Licensing")
    lic_mode = _prompt("License mode (local / evaluation)", "evaluation")
    if lic_mode not in ("local", "evaluation"):
        # "dev" skips the license gate and is for development machines only.
        warn(f"Unsupported license mode '{lic_mode}' -- using 'evaluation'.")
        lic_mode = "evaluation"
    env["LICENSE_MODE"] = lic_mode
    # The vendor's license verification key ships as the default (it is also
    # compiled into the release); only a different issuer needs another value.
    default_license_key = _known_env_defaults().get("LICENSE_PUBLIC_KEY", "")
    if lic_mode == "local":
        env["LICENSE_FILE_PATH"] = _prompt(
            "License file path (container path)", "/licenses/local.json"
        )
        env["LICENSE_PUBLIC_KEY"] = (
            _prompt(
                "License public key (PEM, single line with \\n; Enter keeps the vendor key)"
            )
            or default_license_key
        )
    else:
        env["LICENSE_FILE_PATH"] = ""
        env["LICENSE_PUBLIC_KEY"] = default_license_key
    env["EREZAGENT_INSTALL_DATE"] = datetime.date.today().isoformat()

    # Remaining defaults
    env.update(
        {
            "APPROVAL_TIMEOUT_LOW_HOURS": "72",
            "APPROVAL_TIMEOUT_HIGH_HOURS": "24",
            "APPROVAL_COST_THRESHOLD_USD": "5.0",
            "APPROVAL_TIMEOUT_MEDIUM_HOURS": "48",
            "APPROVAL_TIMEOUT_CRITICAL_HOURS": "12",
            "RATE_LIMIT_ENABLED": "true",
            "RATE_LIMIT_GLOBAL_PER_MINUTE": "300",
            "RATE_LIMIT_GLOBAL_PER_HOUR": "5000",
            "RATE_LIMIT_AGENT_EXECUTE_PER_MINUTE": "10",
            "TTS_PROVIDER": "elevenlabs",
            "STT_PROVIDER": "mock",
            "VOICEBOX_API_URL": "http://voicebox:17493",
            "GRAFANA_ADMIN_PASSWORD": _generate_secret(12),
            "PROMETHEUS_RETENTION_DAYS": "15",
            "LOKI_RETENTION_HOURS": "168",
            "BACKUP_LOCAL_PATH": "/backups",
            "BACKUP_S3_BUCKET": "",
            "BACKUP_S3_REGION": "us-east-1",
            "BACKUP_S3_ACCESS_KEY": "",
            "BACKUP_S3_SECRET_KEY": "",
            "RECOVERY_RESTORE_TEST_INTERVAL_DAYS": "7",
            "RECOVERY_REQUIRE_OFFDEVICE": "true",
            "RECOVERY_PRE_CHANGE_KEEP_DAYS": "14",
            "RECOVERY_EXTERNAL_PATH": "./backups-external",
            "REPOS_BASE_PATH": "/repos",
            "VAULT_PATH": "/vault",
            "OLLAMA_BASE_URL": "http://host.docker.internal:11434",
            "OLLAMA_DEFAULT_MODEL": "llama3.2",
            "OLLAMA_ENDPOINT": "http://host.docker.internal:11434",
            "RESOURCE_MANAGER_ROUTING_STRATEGY": "balanced",
            "RESOURCE_MANAGER_AUTO_REGISTER": "true",
            "EMAIL_PROVIDER": "mock",
            "EMAIL_FROM_ADDRESS": "admin@localhost",
            "EMAIL_FROM_NAME": "ErezAgent",
            "SENDGRID_API_URL": "https://api.sendgrid.com/v3/mail/send",
            **email_env,
            "PAYMENT_PROVIDER": "rapyd",
            "RAPYD_ENABLED": "false",
            "RAPYD_ACCESS_KEY": "",
            "RAPYD_SECRET_KEY": "",
            "RAPYD_BASE_URL": "https://sandboxapi.rapyd.net",
            "STRIPE_ENABLED": "false",
            "STRIPE_SECRET_KEY": "",
            "STRIPE_WEBHOOK_SECRET": "",
            "PAYPAL_ENABLED": "false",
            "PAYPAL_CLIENT_ID": "",
            "PAYPAL_CLIENT_SECRET": "",
            "PAYPAL_SANDBOX": "true",
            "PAYPAL_WEBHOOK_ID": "",
            "PELECARD_ENABLED": "false",
            "PELECARD_USER": "",
            "PELECARD_PASSWORD": "",
            "PELECARD_TERMINAL": "",
            "PELECARD_BASE_URL": "https://gateway20.pelecard.biz/PaymentGW",
            "REVENUE_AUTO_RENEWAL_ENABLED": "true",
            "HUBSPOT_ENABLED": "false",
            "HUBSPOT_API_KEY": "",
            "PIPEDRIVE_ENABLED": "false",
            "PIPEDRIVE_API_TOKEN": "",
            "PIPEDRIVE_COMPANY_DOMAIN": "",
            "SALESFORCE_ENABLED": "false",
            "SALESFORCE_CLIENT_ID": "",
            "SALESFORCE_CLIENT_SECRET": "",
            "SALESFORCE_REFRESH_TOKEN": "",
            "SALESFORCE_LOGIN_URL": "https://login.salesforce.com",
            "META_LEADS_ENABLED": "false",
            "META_LEADS_VERIFY_TOKEN": "",
            "META_LEADS_APP_SECRET": "",
            "META_LEADS_ACCESS_TOKEN": "",
            "GOOGLE_LEADS_ENABLED": "false",
            "GOOGLE_LEADS_SHARED_SECRET": "",
            "META_ENGAGEMENT_ENABLED": "false",
            "META_ENGAGEMENT_VERIFY_TOKEN": "",
            "META_ENGAGEMENT_APP_SECRET": "",
            "WHATSAPP_VERIFY_TOKEN": "",
            "WHATSAPP_APP_SECRET": "",
            "CREATIVE_ASSETS_PATH": "/creative-assets",
            "STABILITY_API_KEY": "",
            "LINKEDIN_LEADS_ENABLED": "false",
            "LINKEDIN_LEADS_APP_SECRET": "",
            "TWILIO_ENABLED": "false",
            "TWILIO_ACCOUNT_SID": "",
            "TWILIO_AUTH_TOKEN": "",
            "YOUTUBE_CLIENT_ID": "",
            "YOUTUBE_CLIENT_SECRET": "",
            "GOOGLE_ANALYTICS_CLIENT_ID": "",
            "GOOGLE_ANALYTICS_CLIENT_SECRET": "",
            "GOOGLE_ANALYTICS_PROPERTY_ID": "",
            "TWITTER_CLIENT_ID": "",
            "TWITTER_CLIENT_SECRET": "",
            "FACEBOOK_CLIENT_ID": "",
            "FACEBOOK_CLIENT_SECRET": "",
            "TIKTOK_CLIENT_KEY": "",
            "TIKTOK_CLIENT_SECRET": "",
            "TIKTOK_APP_AUDITED": "false",
            "DOCUSIGN_CLIENT_ID": "",
            "DOCUSIGN_CLIENT_SECRET": "",
            "DOCUSIGN_ENV": "demo",
            "DOCUSIGN_WEBHOOK_SECRET": "",
            "MEMORY_STALE_AFTER_DAYS": "180",
            "DEPLOY_ENABLED": "false",
            "VITE_API_BASE_URL": "",
        }
    )

    # The backup folder docker-compose.yml mounts at /backups (the installation's own ./backups), and the Compose
    # project name: "erezagent" for a new installation, or the name this folder's containers or data volumes
    # already use (compose_project.py) -- the same keys install.sh, install.ps1 and the web installer write.
    env["BACKUP_HOST_PATH"] = "./backups"
    env["COMPOSE_PROJECT_NAME"] = _compose_project_name(install_dir, "new")
    # docker-compose.yml names its image tags after this key and refuses to start without it.
    env["EREZAGENT_VERSION"] = VERSION

    # Every other reconcilable key (see lib/known-env-keys.sh) gets its safe
    # default, so a fresh .env carries the same keys an upgraded one does.
    for key, value in _known_env_defaults().items():
        env.setdefault(key, value)

    return env


def _restrict_to_current_user(path: Path) -> None:
    """Windows: drop inherited permissions and grant Full Control to the
    current user, Administrators and SYSTEM only. Raises on failure."""
    p = str(path)
    current_user = (
        f"{os.environ.get('USERDOMAIN', '')}\\{os.environ.get('USERNAME', '')}"
    )
    subprocess.run(["icacls", p, "/inheritance:r"], check=True, capture_output=True)
    for principal in (current_user, "*S-1-5-32-544", "*S-1-5-18"):
        subprocess.run(
            ["icacls", p, "/grant:r", f"{principal}:F"],
            check=True,
            capture_output=True,
        )


def _harden_env_permissions(env_path: Path) -> None:
    """Restrict .env to the current user, Administrators, and SYSTEM only.

    .env holds 30+ plaintext secrets (DB/Redis passwords, JWT signing key,
    CREDENTIAL_ENCRYPTION_KEY, LLM provider keys, connector OAuth secrets) --
    by default it inherits its parent directory's permissions, which on a
    shared or internet-facing box is a real exposure. Never raises: failing
    to harden permissions is a warning, not a reason to abort setup.
    """
    try:
        if platform.system() == "Windows":
            _restrict_to_current_user(env_path)
            ok(
                f"Restricted {env_path} permissions to the current user, Administrators, and SYSTEM."
            )
        else:
            os.chmod(env_path, 0o600)
            ok(f"Restricted {env_path} permissions to owner-only (chmod 600).")
    except Exception as exc:
        warn(f"Could not fully harden permissions on {env_path}: {exc}")


# Keys whose shipped default also replaces a blank placeholder written by an
# earlier installer (see lib/known-env-keys.sh).
_FILL_IF_BLANK_KEYS: tuple[str, ...] = ("LICENSE_PUBLIC_KEY",)


def _known_env_defaults() -> dict[str, str]:
    """Reconcilable .env keys and their safe defaults, read from the shared
    list the shell and PowerShell installers use (lib/known-env-keys.sh), so
    this wizard never carries a second hand-maintained copy. Returns an empty
    dict when the list is not shipped next to this script."""
    path = Path(__file__).parent / "lib" / "known-env-keys.sh"
    try:
        text = path.read_text(encoding="utf-8")
    except OSError:
        return {}
    return dict(re.findall(r'^\s*"([A-Z0-9_]+)=(.*)"\s*$', text, re.MULTILINE))


def _compose_project_verdict(install_dir: Path, mode: str) -> Any:
    """The Docker project name (compose_project.py, the same rule as lib/compose-project.sh): "erezagent" for a new
    installation, the name an existing one already uses. Stops, changing nothing, when the folder and the data
    disagree (a renamed or moved folder)."""
    module = _load_backend("compose_project")
    result = module.resolve(install_dir, mode)
    if not result.chosen:
        warn(result.problem)
        for line in module.stop_lines(result, install_dir.name):
            warn(line)
        fail("The installation was not changed (see above).")
    return result


def _compose_project_name(install_dir: Path, mode: str) -> str:
    return str(_compose_project_verdict(install_dir, mode).chosen)


def refuse_foreign_installation(install_dir: Path) -> None:
    """One Docker engine holds one ErezAgent installation (its containers have fixed names). Stops, changing nothing,
    when ErezAgent containers or data of another Docker project are on this engine (compose_project.py, the same
    rule and words as install.sh and install.ps1). An installation run again over its own project is not stopped."""
    module = _load_backend("compose_project")
    env_path = install_dir / ".env"
    try:
        project = module.env_value(_env_text(env_path)) if env_path.is_file() else ""
    except OSError:
        project = ""
    project = project or os.environ.get("COMPOSE_PROJECT_NAME", "")
    if not project:
        project = _compose_project_name(
            install_dir, "existing" if env_path.exists() else "new"
        )
    found = module.find_foreign_installation(project)
    if found.found:
        for line in module.foreign_lines(found, project):
            warn(line)
        fail("The installation was not changed (see above).")


def record_compose_project(env_path: Path) -> tuple[str, bool]:
    """Writes the project name into a kept .env when the key is absent or blank (never replaces a value): the name
    an existing installation already uses, or erezagent for a new one. Returns (the name written or "", whether this
    is a new installation)."""
    module = _load_backend("compose_project")
    text = _env_text(env_path)
    if module.env_value(text):
        return "", False
    result = _compose_project_verdict(env_path.parent, "existing")
    name = str(result.chosen)
    _write_env_text(env_path, module.with_project_name(text, name))
    return name, bool(result.fresh)


def append_missing_known_keys(env_path: Path) -> int:
    """Append every known key absent from an existing .env with its safe
    default. Never touches a key that is already present. Returns the number
    of keys added."""
    text = _env_text(env_path)
    present = {
        line.split("=", 1)[0].strip()
        for line in text.splitlines()
        if "=" in line and not line.lstrip().startswith("#")
    }
    defaults = _known_env_defaults()
    missing = [f"{k}={v}" for k, v in defaults.items() if k not in present]
    if missing:
        sep = "" if text.endswith("\n") or not text else "\n"
        text = text + sep + "\n".join(missing) + "\n"
    filled = 0
    for key in _FILL_IF_BLANK_KEYS:
        default = defaults.get(key)
        if not default:
            continue
        # A key with any non-blank value (an operator override) is never touched; the
        # default is inserted through a function so backslashes in it stay literal.
        text, count = re.subn(
            rf"(?m)^{re.escape(key)}=(?:[ \t]*|\"\"|'')(?=\r?$)",
            lambda _match, key=key, default=default: f"{key}={default}",
            text,
        )
        filled += count
    if missing or filled:
        _write_env_text(env_path, text)
    return len(missing) + filled


def _create_private_file(path: Path) -> None:
    """Create (or empty) `path` readable by its owner only, before any secret is
    written to it: mode 0600 where the platform has it, and the restricted ACL
    on Windows."""
    descriptor = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    os.close(descriptor)
    if platform.system() == "Windows":
        try:
            _restrict_to_current_user(path)
        except Exception as exc:
            warn(f"Could not restrict permissions on {path} -- {exc}")


def backup_existing_env(env_path: Path) -> Path | None:
    """Copy an .env that is about to be replaced to a timestamped file next to
    it, readable by its owner only, and return the backup path (None when there
    is nothing to back up). A new CREDENTIAL_ENCRYPTION_KEY makes every
    credential stored under the old one unreadable, so the old file must stay
    recoverable."""
    if not env_path.is_file():
        return None
    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    backup = env_path.with_name(f"{env_path.name}.backup-{stamp}")
    counter = 1
    while backup.exists():
        backup = env_path.with_name(f"{env_path.name}.backup-{stamp}-{counter}")
        counter += 1
    _create_private_file(backup)
    backup.write_bytes(env_path.read_bytes())
    return backup


def write_env(env: dict[str, str], env_path: Path) -> None:
    lines = [
        f"# {BRAND_NAME} — generated by setup.py",
        f"# Generated: {datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None).isoformat()}Z",
        "",
    ]
    for k, v in sorted(env.items()):
        lines.append(f"{k}={v}")
    _create_private_file(env_path)
    env_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    _harden_env_permissions(env_path)
    ok(f".env written to {env_path}")


# ── License Agreement ─────────────────────────────────────────────────────────

# The License Agreement is accepted before anything is installed, with the same contract as install.sh and install.ps1
# (lib/legal-acceptance.*): the version comes from legal-versions.json, a person types their name and yes, an unattended
# run passes --accept-eula --accepted-by, and the acceptance is recorded in .env with the five
# EREZAGENT_EULA_ACCEPTED_* keys: version, time, name, channel and the SHA-256 of the agreement text
# (web_installer/backend/legal_acceptance.py and env_apply.py, shared with the web installer). The link printed is
# pinned to the version accepted. A folder whose .env already records the current version is not asked again.
EULA_EXIT_CODE = 2
EULA_CHANNEL_INSTALLER = "installer"
EULA_CHANNEL_UNATTENDED = "unattended_provider"


def _eula_refuse(message: str) -> None:
    print(_c(f"  [FAIL]  {message}", RED, BOLD))
    sys.exit(EULA_EXIT_CODE)


def _eula_recorded_version(env_path: Path) -> str:
    """The agreement version the folder's .env records, read the way Docker Compose reads it (bare, single quoted, or
    double quoted with backslash escapes)."""
    if not env_path.exists():
        return ""
    env_apply = _load_backend("env_apply")
    values = env_apply.parse_env(_env_text(env_path))
    return str(values.get("EREZAGENT_EULA_ACCEPTED_VERSION", "")).strip()


def obtain_eula_acceptance(
    install_dir: Path,
    accept_flag: bool,
    accepted_by: str | None,
    interactive: bool,
) -> dict[str, str] | None:
    """The acceptance to record in .env, or None when this folder's .env already records the current version.
    Stops with exit code 2 and nothing changed when the agreement is not accepted."""
    legal = _load_backend("legal_acceptance")
    current = str(legal.current_eula_version())
    digest = str(legal.current_eula_sha256())
    url = str(legal.eula_url(current))
    if not current or not digest:
        _eula_refuse(
            "This release folder is missing legal-versions.json, so the License Agreement version is not known. "
            "Download the release again. Nothing was changed."
        )
    if not accept_flag and _eula_recorded_version(install_dir / ".env") == current:
        return None
    now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    if accept_flag:
        name = legal.accepted_name(accepted_by or "")
        if not name:
            _eula_refuse(
                '--accept-eula needs --accepted-by "<name>": the name of the person or company that accepts the '
                "License Agreement. Nothing was changed."
            )
        info(f"License Agreement version {current} accepted by {name} (--accept-eula).")
        return {
            "version": current,
            "accepted_at": now,
            "accepted_by": name,
            "channel": EULA_CHANNEL_UNATTENDED,
            "sha256": digest,
        }
    if not interactive:
        _eula_refuse(
            f"The License Agreement must be accepted before {BRAND_NAME} is installed. Read it at "
            f"{url} and run the installer again in a terminal to accept it, or add --accept-eula "
            '--accepted-by "<name>" to accept it for an unattended installation. Nothing was changed.'
        )
    print()
    print(
        f"  Before {BRAND_NAME} is installed, please read the License Agreement (version {current}):"
    )
    print(f"  {url}")
    print(
        f"  By typing yes you accept it for yourself, or for the organization you install {BRAND_NAME} for and"
    )
    print(
        "  on whose behalf you may accept it. Nothing has been changed on this computer yet."
    )
    print()
    name = ""
    for _ in range(3):
        try:
            name = legal.accepted_name(
                input("  Your name (or your organization's name): ")
            )
        except EOFError:
            _eula_refuse("No answer was given. Nothing was changed.")
        if name:
            break
    if not name:
        _eula_refuse("No name was given. Nothing was changed.")
    try:
        answer = input("  Type yes to accept the License Agreement: ").strip()
    except EOFError:
        answer = ""
    if answer not in ("yes", "YES", "Yes"):
        _eula_refuse(
            f"The License Agreement was not accepted, so {BRAND_NAME} was not installed. Nothing was changed."
        )
    return {
        "version": current,
        "accepted_at": datetime.datetime.now(datetime.timezone.utc).strftime(
            "%Y-%m-%dT%H:%M:%SZ"
        ),
        "accepted_by": name,
        "channel": EULA_CHANNEL_INSTALLER,
        "sha256": digest,
    }


def record_eula_acceptance(env_path: Path, acceptance: dict[str, str] | None) -> None:
    """Writes the EREZAGENT_EULA_ACCEPTED_* keys into .env (nothing when the file already records them)."""
    if acceptance is None:
        info(
            "License Agreement: this installation already accepted the current version."
        )
        return
    env_apply = _load_backend("env_apply")
    _write_env_text(
        env_path, env_apply.set_eula_acceptance(_env_text(env_path), **acceptance)
    )
    ok(
        f"License Agreement version {acceptance['version']} accepted by {acceptance['accepted_by']}, recorded in .env."
    )


# ── An existing .env: keep it and review it, or start over ─────────────────────


def _print_plan_menu() -> None:
    print()
    print(
        "  Every plan includes the personal assistant, My Day, reminders, your own mail,"
    )
    print(
        "  calendar and Drive, the phone app, Telegram and voice. Plans differ by usage"
    )
    print(
        "  limits, and the Canva connector is included from Builder up. This is just a"
    )
    print(
        "  starting preference: your trial gets Business Plus limits regardless, and you"
    )
    print("  can change plans (or get a free/custom grant) at any time afterward.")
    print()
    print("  1) Starter        - $49/mo   - 1 business, 5 projects, 3 users")
    print("  2) Builder        - $149/mo  - 3 businesses, 20 projects, 8 users")
    print(
        "  3) Agency         - $399/mo  - 5 businesses, 50 projects, 15 users, 5 client workspaces"
    )
    print(
        "  4) Business       - $799/mo  - 10 businesses, 100 projects, 25 users, 15 client workspaces"
    )
    print(
        "  5) Business Plus  - $1499/mo - 25 businesses, 250 projects, 50 users, 40 client workspaces"
    )
    print("  6) Enterprise     - Custom    - unlimited, negotiated terms")
    print()
    print(
        "  Prices are in US dollars. Check Settings -> Plan & Billing after install for what is live;"
    )
    print("  this choice never binds you to a price.")
    print()


def _console_read(prompt: str, secret: bool) -> str:
    """One answer from the terminal; the end of the input raises EOFError (counted as Enter by the questions)."""
    if secret:
        import getpass

        return getpass.getpass(f"  {prompt}")
    return input(f"  {prompt}")


def _backup_folder_check(raw: str) -> tuple[bool, str, str]:
    """(usable, the path .env should hold or the problem, a warning) for a backup folder the person typed."""
    folder = _load_backend("host_preflight").validate_backup_host_path(raw)
    if folder.ok:
        return True, folder.path, folder.warning or ""
    return False, folder.message, ""


def _make_recovery_folder(path: str) -> None:
    try:
        Path(path).expanduser().mkdir(parents=True, exist_ok=True)
    except OSError:
        warn(
            f"Could not create {path}; it must exist before recovery points can be stored there."
        )


def _is_fresh_installation(env_path: Path) -> bool:
    """True only when Docker answered and no database volume of this installation is there (a first installation):
    the project's own volume, or when the project is not known yet, any *_pgdata volume. A volume that exists, or any
    doubt (Docker not answering), is False."""
    try:
        project_module = _load_backend("compose_project")
        project = (
            project_module.env_value(_env_text(env_path)) if env_path.is_file() else ""
        )
        project = project or os.environ.get("COMPOSE_PROJECT_NAME", "")
        code, lines = project_module.run_docker(["volume", "ls", "-q"])
    except (OSError, ImportError):
        return False
    if code != 0:
        return False
    volumes = {line.strip() for line in lines if line.strip()}
    if project:
        return f"{project}_pgdata" not in volumes
    return not any(volume.endswith("_pgdata") for volume in volumes)


def _review_hooks(env_path: Path | None = None) -> Any:
    questions = _load_lib("env_questions")
    return questions.Hooks(
        check_backup_folder=_backup_folder_check,
        print_plan_menu=_print_plan_menu,
        make_folder=_make_recovery_folder,
        fresh_install=(
            (lambda: _is_fresh_installation(env_path))
            if env_path is not None
            else (lambda: False)
        ),
    )


def _database_project(install_dir: Path, env_path: Path) -> str:
    """The Docker project whose database volume is still on this computer (so a new database password would not
    match it), or ""."""
    project_module = _load_backend("compose_project")
    project = project_module.env_value(_env_text(env_path))
    project = project or os.environ.get("COMPOSE_PROJECT_NAME", "")
    if not project:
        project = _compose_project_name(install_dir, "existing")
    held = project_module.data_projects(project_module.run_docker)
    return project if project in held else ""


def choose_env_mode(env_path: Path, install_dir: Path) -> str:
    """Asks whether to keep the existing .env and review it, or to start over. Returns "kept" or "restart"; on
    "restart" the old file is already saved."""
    print()
    print("  A settings file (.env) already exists in this folder.")
    print("  1) Keep my settings and review them (recommended)")
    print(
        "     Every question below shows the value from your file. Press Enter to keep it."
    )
    print(
        "     Passwords and keys the installer generated are never asked and never replaced."
    )
    print("  2) Start over with a new file")
    print(
        "     The old file is saved as .env.backup-<date and time>. Credentials stored under its"
    )
    print("     CREDENTIAL_ENCRYPTION_KEY cannot be read with a new key.")
    if _prompt("Select [1-2]", "1") != "2":
        return "kept"
    project = _database_project(install_dir, env_path)
    if project:
        warn(
            f"This computer already holds the database of the Docker project '{project}'. A new file would get "
            "new database and Redis passwords, but the database keeps the password it was created with, so "
            f"{BRAND_NAME} could not connect to it."
        )
        warn(
            f"Your data would stay where it is. To really start empty you would also have to remove the volume "
            f"{project}_pgdata (this deletes the data)."
        )
        typed = _prompt(
            f"Type the project name ({project}) to start over anyway, or press Enter to keep your settings"
        )
        if typed != project:
            info("Keeping your settings and reviewing them instead.")
            return "kept"
    try:
        backup = backup_existing_env(env_path)
    except OSError as exc:
        fail(
            f"The existing .env could not be backed up ({exc}), so it was not replaced. "
            "Copy it somewhere safe, then run the installer again."
        )
    if backup is not None:
        warn(
            f"The previous .env was saved as {backup}. Keep it: credentials stored under its "
            "CREDENTIAL_ENCRYPTION_KEY cannot be read with the new key."
        )
    return "restart"


def review_existing_env(env_path: Path) -> list[str]:
    """Asks every question with the file's values as the defaults and applies the answers in place. Returns the
    keys that changed (never their values)."""
    questions = _load_lib("env_questions")
    review = questions.Review(
        path=env_path,
        io=questions.Io(read=_console_read, info=info, warn=warn),
        hooks=_review_hooks(env_path),
        extras=True,
    )
    changes = review.run()
    if not changes:
        info("No settings changed: your .env stays exactly as it is.")
    else:
        info("These settings will change in .env: " + ", ".join(changes))
        try:
            backup = backup_existing_env(env_path)
        except OSError as exc:
            fail(
                f"Your .env could not be copied to a backup ({exc}), so it was not changed. "
                "Copy it somewhere safe, then run the installer again."
            )
        questions.apply_changes(env_path, changes, _harden_env_permissions)
        ok(f".env updated. The previous file is saved as {backup}.")
    for key in review.manual:
        warn(
            f"{key} was set by hand, so it was not changed to follow your new answers. "
            "Edit it in .env if the address or name changed."
        )
    return list(changes)


def keep_existing_env(env_path: Path, review: bool = True) -> dict[str, str]:
    """The kept .env: the review (skipped when nobody can answer), then the same reconciliation every installer runs
    (missing keys, project name, startup repairs, version). Returns the values of the file."""
    if review:
        review_existing_env(env_path)
    else:
        info(
            "No terminal to ask questions on: the existing .env is kept and no questions are asked."
        )
    added = append_missing_known_keys(env_path)
    if added:
        info(f"Added {added} new key(s) to .env (defaults -- edit to configure).")
    recorded, fresh = record_compose_project(env_path)
    if recorded and fresh:
        info(
            f"New installation: the Docker project name is {recorded} (recorded in .env as "
            f"COMPOSE_PROJECT_NAME={recorded})."
        )
    elif recorded:
        info(
            f"Docker project name recorded in .env: COMPOSE_PROJECT_NAME={recorded} (the name this "
            "installation already uses)."
        )
    for message in repair_existing_env(env_path):
        info(message)
    if VERSION != "latest" and not re.search(
        r"(?m)^EREZAGENT_VERSION=", _env_text(env_path)
    ):
        with env_path.open("a", encoding="utf-8", newline="") as handle:
            handle.write(f"\nEREZAGENT_VERSION={VERSION}\n")
        info(f"Added EREZAGENT_VERSION={VERSION} to .env (it had no version line).")
    env: dict[str, str] = {}
    for line in _env_text(env_path).splitlines():
        if "=" in line and not line.startswith("#"):
            k, _, v = line.partition("=")
            env[k.strip()] = v.strip()
    return env


# ── Directory setup ───────────────────────────────────────────────────────────


def create_directories(install_dir: Path) -> None:
    for name in ["vault", "repos", "licenses", "backups"]:
        d = install_dir / name
        d.mkdir(exist_ok=True)
        ok(f"Directory ready: {d}")


# ── Docker Compose operations ─────────────────────────────────────────────────


def write_version_file(install_dir: Path) -> None:
    """The root-level VERSION file the upgrade scripts read (a fresh install has none until the first upgrade)."""
    if VERSION == "latest":
        return
    target = install_dir / "VERSION"
    try:
        current = target.read_text(encoding="utf-8").strip() if target.is_file() else ""
        if current != VERSION:
            # No line ending: the release's own VERSION file has none, and the upgrade drill compares bytes.
            target.write_text(VERSION, encoding="utf-8", newline="")
            ok(f"VERSION file written ({VERSION}).")
    except OSError as exc:
        warn(f"Could not write the VERSION file: {exc}")


def _env_version(install_dir: Path) -> str:
    """The version the installation will pull: the one the .env names, else this installer's."""
    try:
        text = _env_text(install_dir / ".env")
    except OSError:
        return VERSION
    match = re.search(r"(?m)^EREZAGENT_VERSION=(.*?)\r?$", text)
    value = match.group(1).strip().strip("\"'") if match else ""
    return value or VERSION


def compose_up(install_dir: Path) -> bool:
    """Prepares the files, downloads and checks the images, starts the services and hands the data volumes to the
    application's account. Every Docker command runs in the install folder."""
    installer_dir = Path(__file__).parent
    launch = _load_lib("setup_launch")
    if not (install_dir / "docker-compose.yml").is_file():
        warn(
            f"docker-compose.yml was not found in {install_dir}. Run the installer from the complete {BRAND_NAME} "
            "release folder, or point --dir at it."
        )
        return False
    refreshed = launch.ensure_infrastructure(install_dir, installer_dir)
    if refreshed.created:
        info(f"Created {len(refreshed.created)} missing infrastructure file(s).")
    if refreshed.replaced:
        info(
            f"{len(refreshed.replaced)} infrastructure file(s) were copies from an earlier release and were "
            f"replaced; the previous copies are in {refreshed.backup_dir}."
        )
    if refreshed.kept:
        warn(
            f"{len(refreshed.kept)} infrastructure file(s) contain changes of your own, so they were kept as they "
            f"are: {', '.join(refreshed.kept)}. This release's copy of each is next to it as <file>.new. Merge what "
            "you need into your file, or replace it with the .new copy, then restart the service that reads it "
            "(docker compose restart <service>)."
        )
    # The read-only copy of the host files the application cannot see (mounted at /install-state).
    for warning in _load_install_state().write_mirror(
        install_dir,
        VERSION,
        [installer_dir / "images-manifest.json"],
    ):
        warn(warning)
    version = _env_version(install_dir)
    preflight = _load_backend("host_preflight")
    info(f"Pulling Docker images (version {version})...")
    pulled, problem = launch.pull_images(
        install_dir,
        version,
        classify=preflight.pull_failure_kind,
        message=preflight.pull_failure_message,
        delays=tuple(preflight.PULL_RETRY_DELAYS),
        warn=warn,
    )
    if not pulled:
        warn(
            f"The {BRAND_NAME} images could not be downloaded, so nothing was started. {problem}"
        )
        return False
    signatures = _load_backend("image_signatures").verify(
        version, installer_dir / "cosign.pub"
    )
    for line in signatures.lines:
        warn(line)
    if not signatures.ok:
        return False
    info("Starting services (docker compose up -d)...")
    r = _run(
        ["docker", "compose", "up", "-d", "--remove-orphans"],
        capture=False,
        cwd=install_dir,
    )
    if r.returncode != 0:
        return False
    launch.fix_data_volume_ownership(install_dir, installer_dir, warn)
    for service in launch.restart_refreshed_services(install_dir, refreshed, warn):
        info(f"Restarted {service} to load its updated configuration.")
    return True


def wait_for_health() -> bool:
    info(f"Waiting for API health (up to {HEALTH_RETRIES * HEALTH_INTERVAL}s)…")
    try:
        import urllib.parse
        import urllib.request

        if urllib.parse.urlparse(HEALTH_URL).scheme not in ("http", "https"):
            raise ValueError(f"Refusing to open non-http(s) URL: {HEALTH_URL}")
        for attempt in range(1, HEALTH_RETRIES + 1):
            try:
                with urllib.request.urlopen(HEALTH_URL, timeout=5) as resp:  # nosec B310 -- scheme validated above
                    if resp.status == 200:
                        ok(f"API healthy after {attempt * HEALTH_INTERVAL}s")
                        return True
            except Exception:
                pass
            if attempt < HEALTH_RETRIES:
                time.sleep(HEALTH_INTERVAL)
    except Exception:
        pass
    warn(
        f"API did not become healthy within {HEALTH_RETRIES * HEALTH_INTERVAL}s. Check: docker compose logs api"
    )
    problem = _load_startup_guard_repair().api_start_problem()
    if problem:
        warn(f"The API reported: {problem}")
        warn(
            "Correct the setting it names with: python installer/setup.py --reconfigure   (or edit .env and "
            "run: docker compose up -d)"
        )
    return False


def reconfigure(install_dir: Path) -> int:
    """Review settings and restart, on an installation that already exists: only the review questions run (the
    previous .env is saved as .env.backup-<date and time> when a value changes), then the answers are applied
    with "docker compose up -d". Nothing is downloaded and nothing is reinstalled. Returns the exit code."""
    env_path = install_dir / ".env"
    if not env_path.is_file() or not (install_dir / "docker-compose.yml").is_file():
        warn(
            f"No {BRAND_NAME} installation was found in {install_dir}, so there are no settings to review. "
            "Nothing was changed."
        )
        print("  What to do:")
        print(
            f"    1. If {BRAND_NAME} is installed in another folder (it holds .env and docker-compose.yml), run:"
        )
        print("       python installer/setup.py --reconfigure --dir <that folder>")
        print(
            f"    2. To install {BRAND_NAME} on this computer instead, run: python installer/setup.py"
        )
        return 1
    if not sys.stdin.isatty():
        warn(
            "--reconfigure asks questions, so it needs a terminal a person can answer in. Nothing was changed. "
            "(After editing .env by hand, apply it with: docker compose up -d)"
        )
        return 1
    docker = check_docker()
    if not docker["daemon_running"]:
        warn(
            "Docker is not running, so the settings could not be applied. Start Docker and run this again. "
            "Nothing was changed."
        )
        return 1
    section("Review settings and restart")
    info(
        "Passwords and keys the installer generated are never asked and never replaced."
    )
    review_existing_env(env_path)
    info("Applying your settings (docker compose up -d)...")
    started = _run(["docker", "compose", "up", "-d"], capture=False, cwd=install_dir)
    if started.returncode != 0:
        warn(
            "The services could not be started with these settings. Your previous settings file is the newest "
            ".env.backup-<date and time> in this folder: to go back, copy it over .env and run: "
            "docker compose up -d   To see why: docker compose logs api"
        )
        return 1
    if not wait_for_health():
        return 1
    ok(f"Your settings are applied and {BRAND_NAME} is running.")
    info(
        "AI keys, the e-mail service and voice can also be set in the app by the administrator, under Settings."
    )
    return 0


# ── Report ────────────────────────────────────────────────────────────────────


def generate_report(
    install_dir: Path, preflight: dict[str, Any], health_ok: bool, env: dict[str, str]
) -> None:
    env_present: list[str] = []
    env_missing: list[str] = []
    critical_keys = [
        "EREZAGENT_API_KEY",
        "ANTHROPIC_API_KEY",
        "CREDENTIAL_ENCRYPTION_KEY",
        "DATABASE_URL",
        "JWT_SECRET_KEY",
        "ADMIN_USERNAME",
        "ADMIN_PASSWORD",
    ]
    for k in critical_keys:
        (env_present if env.get(k) else env_missing).append(k)

    report: dict[str, Any] = {
        "erezagent_version": VERSION,
        "generated_at": datetime.datetime.now(datetime.timezone.utc)
        .replace(tzinfo=None)
        .isoformat()
        + "Z",
        "install_dir": str(install_dir),
        "os": {
            "platform": platform.system(),
            "release": platform.release(),
            "machine": platform.machine(),
            "python": platform.python_version(),
        },
        "preflight": preflight,
        "env_critical_keys": {
            "present": env_present,
            "missing": env_missing,
        },
        "api_health": "ok" if health_ok else "failed",
        "notes": [],
    }

    if env_missing:
        report["notes"].append(f"Missing critical env vars: {', '.join(env_missing)}")
    if not health_ok:
        report["notes"].append("API health check failed — run: docker compose logs api")
    if preflight.get("issues"):
        report["notes"].extend(preflight["issues"])

    report_path = install_dir / "installer-report.json"
    report_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    ok(f"Support bundle written: {report_path}")


# ── Main ──────────────────────────────────────────────────────────────────────


def main() -> None:
    parser = argparse.ArgumentParser(
        description=f"{BRAND_NAME} Setup Wizard v{VERSION}"
    )
    parser.add_argument(
        "--check", action="store_true", help="Run preflight checks only"
    )
    parser.add_argument(
        "--report", action="store_true", help="Regenerate installer-report.json"
    )
    parser.add_argument(
        "--dir", default=".", help="Install directory (default: current)"
    )
    parser.add_argument(
        "--force",
        action="store_true",
        help="Continue although the free-disk check says there is not enough room",
    )
    parser.add_argument(
        "--reconfigure",
        action="store_true",
        help="Review the settings of an installation that already exists and restart it "
        "(nothing is downloaded or reinstalled)",
    )
    parser.add_argument(
        "--accept-eula",
        action="store_true",
        help="Accept the License Agreement for an unattended installation (with --accepted-by)",
    )
    parser.add_argument(
        "--accepted-by",
        metavar="NAME",
        help="The person or company that accepts the License Agreement (with --accept-eula)",
    )
    args = parser.parse_args()

    install_dir = Path(args.dir).resolve()
    if args.reconfigure and (args.check or args.report or args.force):
        warn(
            "--reconfigure is used on its own (with --dir when needed): it reviews the settings of an "
            "installation that already exists and restarts it. Nothing was changed."
        )
        sys.exit(1)

    bar = "━" * 54
    print(f"\n{_c(bar, CYAN, BOLD)}")
    print(_c(f"  {BRAND_NAME} Setup Wizard — v{VERSION}", CYAN, BOLD))
    print(_c(bar, CYAN, BOLD) + "\n")

    if args.reconfigure:
        sys.exit(reconfigure(install_dir))

    preflight = run_preflight(args.force)

    if args.check:
        if preflight["passed"]:
            ok("All preflight checks passed.")
        else:
            warn(f"Issues found: {', '.join(preflight['issues'])}")
        sys.exit(0 if preflight["passed"] else 1)

    if args.report:
        existing_env: dict[str, str] = {}
        env_path = install_dir / ".env"
        if env_path.exists():
            for line in _env_text(env_path).splitlines():
                if "=" in line and not line.startswith("#"):
                    k, _, v = line.partition("=")
                    existing_env[k.strip()] = v.strip()
        generate_report(install_dir, preflight, False, existing_env)
        sys.exit(0)

    # Before anything changes: the License Agreement (not asked for --check, --report or --reconfigure).
    eula_acceptance = obtain_eula_acceptance(
        install_dir, args.accept_eula, args.accepted_by, sys.stdin.isatty()
    )

    if not preflight["disk_ok"]:
        fail(
            "Not enough free disk space to download the images. Free some space, "
            "or run again with --force to continue anyway."
        )

    if not preflight["passed"]:
        ports_ok = all(v == "free" for v in preflight["ports"].values())
        if not ports_ok:
            warn(
                "Some ports are in use. The install may fail. Continue? [y/N]: ",
            )
            if input().strip().lower() != "y":
                sys.exit(1)

    refuse_foreign_installation(install_dir)

    # An existing .env is kept and reviewed (every question shown with its value from the file, the answers applied
    # in place), or the person starts over with a new file; no .env means a new installation.
    env_path = install_dir / ".env"
    env: dict[str, str]
    if env_path.exists() and not sys.stdin.isatty():
        env = keep_existing_env(env_path, review=False)
    elif env_path.exists() and choose_env_mode(env_path, install_dir) == "kept":
        env = keep_existing_env(env_path)
    else:
        env = build_env(install_dir)
        write_env(env, env_path)
    record_eula_acceptance(env_path, eula_acceptance)
    write_version_file(install_dir)

    section("Creating Directories")
    create_directories(install_dir)

    section("Starting Services")
    compose_ok = compose_up(install_dir)
    if not compose_ok:
        fail("docker compose up failed. Check the output above.")

    section("Health Check")
    health_ok = wait_for_health()

    section("Generating Support Bundle")
    generate_report(install_dir, preflight, health_ok, env)

    section("Done")
    print()
    fe_port = env.get("FRONTEND_PORT", "").strip("\"'") or "3000"
    print(_c(f"  Frontend:  http://localhost:{fe_port}", GREEN))
    print(_c("  API:       http://localhost:8000", GREEN))
    print(_c("  API Docs:  http://localhost:8000/docs", GREEN))
    print()
    if not health_ok:
        warn("API health check timed out. Run: docker compose logs api")
    print(_c("  Support bundle → installer-report.json", CYAN))
    print()


if __name__ == "__main__":
    main()
