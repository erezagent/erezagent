"""Repair of an .env that the API's startup checks refuse.

The API and worker refuse to start in production with the licence gate switched
off, authentication disabled, or a signing secret that is short or a placeholder
(``backend/api/startup_guards.py``). Older ``env.example`` files shipped
``LICENSE_MODE=dev``, so an .env kept from an older install crash-looped the api
on every start. This module is shared by the web installer (``wizard.py``) and
the Python installer (``setup.py``), the same way ``disk_preflight.py`` is; the
shell and PowerShell installers carry the same rules in
``lib/ensure-env-keys.sh`` and ``lib/ensure-env-keys.ps1``. A test keeps the
thresholds identical to the ones the API enforces.
"""

from __future__ import annotations

import re
import secrets
import subprocess

MIN_SECRET_LENGTH = 32
PLACEHOLDER_FRAGMENTS = (
    "change_me",
    "changeme",
    "change-me",
    "not_for_production",
    "your_secret",
    "your-secret",
    "placeholder",
    "replace_me",
    "replace-me",
)
_ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"


def _new_secret(length: int = 48) -> str:
    """Alphanumeric only: safe in a shell-sourced .env and in a connection URL."""
    return "".join(secrets.choice(_ALPHABET) for _ in range(length))


# The vendor contact defaults of earlier releases (a personal mailbox and a placeholder page) and
# the current ones (the vendor's billing mailbox and the customer portal). An .env that still holds
# an old default gets the current one; any other value is the operator's own and is kept. The same
# pairs are in lib/ensure-env-keys.sh and lib/ensure-env-keys.ps1, and the API and the worker read
# an old value as the current default (settings.py).
RETIRED_VENDOR_DEFAULTS: tuple[tuple[str, str, str], ...] = (
    ("VENDOR_CONTACT_EMAIL", "erez.rozenbaum@gmail.com", "billing@erezagent.com"),
    (
        "VENDOR_RENEWAL_URL",
        "https://www.erezagent.com",
        "https://license.erezagent.com",
    ),
)

_PRODUCTION_ENVS = frozenset({"production", "prod", "live"})
_TEST_CLOCK_ENVS = frozenset({"test", "demo"})
_TRUE_SPELLINGS = frozenset({"true", "1", "yes", "on", "y", "t"})


def last_env_value(text: str, key: str) -> str:
    """The value of ``key`` that docker compose uses: the last occurrence, with an
    inline comment (" #...") on an unquoted value removed, then quotes and spaces."""
    found = re.findall(rf"(?m)^{re.escape(key)}=(.*?)\r?$", text)
    if not found:
        return ""
    value = found[-1].strip()
    if value[:1] not in ("'", '"'):
        value = re.split(r"\s+#", value, maxsplit=1)[0].strip()
    return value.strip("\"'").strip()


def repair_startup_guards(text: str) -> tuple[str, list[str]]:
    """Make an .env pass the startup checks.

    LICENSE_MODE=dev -> local (LICENSE_FILE_PATH set) or evaluation;
    DISABLE_AUTH=true -> false; a JWT_SECRET_KEY or EREZAGENT_API_KEY that is set
    but short or a placeholder -> a generated value; LICENSE_TEST_NOW set outside
    a test or demo installation -> blank; VENDOR_CONTACT_EMAIL / VENDOR_RENEWAL_URL
    still at the default of an earlier release -> the current default. Every
    occurrence of a duplicated key is rewritten. Nothing else changes when
    APP_ENV=development.
    Returns the new text and a message per change."""
    messages: list[str] = []
    # The API treats exactly "development" as development, and an unset APP_ENV as
    # production. The licence and secret checks apply to production, prod and live
    # only; the authentication switch applies to every other value.
    app_env = last_env_value(text, "APP_ENV") or "production"

    def _put(key: str, value: str) -> None:
        nonlocal text
        text = re.sub(
            rf"(?m)^{re.escape(key)}=.*?(?=\r?$)",
            lambda _m: f"{key}={value}",
            text,
        )

    # The licence test clock is for test and demo installations only; the API and the
    # worker refuse to start with it anywhere else, development included.
    if (
        last_env_value(text, "LICENSE_TEST_NOW")
        and app_env.strip().lower() not in _TEST_CLOCK_ENVS
    ):
        _put("LICENSE_TEST_NOW", "")
        messages.append(
            "LICENSE_TEST_NOW is only for test and demo installations; removed its value."
        )
    for key, retired, current in RETIRED_VENDOR_DEFAULTS:
        if last_env_value(text, key).rstrip("/").lower() == retired:
            _put(key, current)
            messages.append(
                f"{key} held the default of an earlier release; set {key}={current}."
            )
    if app_env == "development":
        return text, messages
    production_like = app_env.strip().lower() in _PRODUCTION_ENVS

    if production_like and last_env_value(text, "LICENSE_MODE").lower() == "dev":
        mode = "local" if last_env_value(text, "LICENSE_FILE_PATH") else "evaluation"
        _put("LICENSE_MODE", mode)
        messages.append(
            f"LICENSE_MODE=dev is not allowed outside development; set LICENSE_MODE={mode}."
        )
    if last_env_value(text, "DISABLE_AUTH").lower() in _TRUE_SPELLINGS:
        _put("DISABLE_AUTH", "false")
        messages.append(
            "DISABLE_AUTH was on; set DISABLE_AUTH=false. Sign in with ADMIN_USERNAME "
            "and ADMIN_PASSWORD from .env."
        )
    enc_key = last_env_value(text, "CREDENTIAL_ENCRYPTION_KEY")
    if enc_key and ("+" in enc_key or "/" in enc_key):
        # The same key in its URL-safe spelling, the only one newer cryptography releases accept;
        # every stored credential stays readable.
        _put("CREDENTIAL_ENCRYPTION_KEY", enc_key.replace("+", "-").replace("/", "_"))
        messages.append(
            "CREDENTIAL_ENCRYPTION_KEY is now written in its URL-safe form (the same key)."
        )
    for key in ("JWT_SECRET_KEY", "EREZAGENT_API_KEY"):
        value = last_env_value(text, key)
        if not production_like or not value:
            continue
        lowered = value.lower()
        if len(value) < MIN_SECRET_LENGTH or any(
            fragment in lowered for fragment in PLACEHOLDER_FRAGMENTS
        ):
            _put(key, _new_secret(48))
            messages.append(
                f"{key} was too weak for production; generated a new one "
                + (
                    "(everyone signs in again)."
                    if key == "JWT_SECRET_KEY"
                    else "(update any script that uses the old key)."
                )
            )
    return text, messages


def explain_api_logs(logs: str) -> str:
    """The startup guard's own sentence when the api refused to start, from its
    recent log lines; "" otherwise (a slow start logs no refusal, and an
    unrelated error line would mislead)."""
    for line in reversed(logs.splitlines()):
        if "Refusing to start" in line:
            return line[line.index("Refusing to start") :].strip()
    return ""


def api_start_problem() -> str:
    """The reason the api container gave for not starting, or "" when unknown."""
    try:
        result = subprocess.run(  # nosec B603 B607 -- fixed argument list
            ["docker", "logs", "--tail", "200", "erezagent_api"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=15,
            check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return ""
    return explain_api_logs((result.stdout or "") + "\n" + (result.stderr or ""))
