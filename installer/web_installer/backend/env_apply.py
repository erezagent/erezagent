"""Applying the wizard's answers to an .env that already exists.

When a folder already holds an .env, the wizard keeps it, asks the same questions with the file's own values as
the defaults, and applies only what the person changed. This module is the one place that does that, without
FastAPI or Docker, so it can be tested on its own and reused by another front end.

The rules (they match the command-line installers):
  * Only the settings the questions own are written. Every other line (comments, unknown keys, order, the line
    endings the file uses) stays as it is.
  * A secret the person typed (an API key, a bot token) replaces the old one. Leaving the field empty keeps the
    old one. Typing ``-`` clears it. A secret the installer generated (passwords, signing and encryption keys,
    internal tokens) is never written here, whatever the request says.
  * A value derived from other answers (the public address, the allowed origins, the certificate e-mail) is
    recomputed only when it still equals what the previous answers produced; a value the owner set by hand is left
    alone and a note says so.
  * The result names the keys that change, never their values.
"""

from __future__ import annotations

import re
from collections.abc import Callable, Mapping
from dataclasses import dataclass, field

CLEAR = "-"

# Secrets the person types into the wizard. In the answers they carry a new value, "-" to clear, or are absent.
SECRET_KEYS: tuple[str, ...] = (
    "ANTHROPIC_API_KEY",
    "GOOGLE_API_KEY",
    "OPENAI_API_KEY",
    "DEEPSEEK_API_KEY",
    "XAI_API_KEY",
    "MISTRAL_API_KEY",
    "TELEGRAM_BOT_TOKEN",
    "PERPLEXITY_API_KEY",
    "SENDGRID_API_KEY",
    "ELEVENLABS_API_KEY",
    "BACKUP_S3_ACCESS_KEY",
    "BACKUP_S3_SECRET_KEY",
    # The one-time code from the customer portal (the plan step). The application uses it once and ignores it
    # afterwards, so a code left in the file does nothing.
    "LICENSE_ACTIVATION_CODE",
)

# Secrets the installer generates. They are shown as "set" and never changed while the configuration is kept.
GENERATED_SECRET_KEYS: tuple[str, ...] = (
    "ADMIN_PASSWORD",
    "EREZAGENT_API_KEY",
    "CREDENTIAL_ENCRYPTION_KEY",
    "JWT_SECRET_KEY",
    "POSTGRES_PASSWORD",
    "REDIS_PASSWORD",
    "GRAFANA_ADMIN_PASSWORD",
    "POSTGRES_APP_PASSWORD",
    "SANDBOX_EXECUTOR_INTERNAL_TOKEN",
    "DOC_RENDERER_INTERNAL_TOKEN",
    "PLAYWRIGHT_MCP_TOKEN",
    "DATA_GATEWAY_INTERNAL_TOKEN",
    "GRAFANA_ALERT_WEBHOOK_SECRET",
)

# The database settings a database volume ties to the password it was created with.
DATABASE_BOUND_KEYS: tuple[str, ...] = (
    "POSTGRES_USER",
    "POSTGRES_PASSWORD",
    "POSTGRES_DB",
    "DATABASE_URL",
    "POSTGRES_APP_USER",
    "POSTGRES_APP_PASSWORD",
    "APP_DATABASE_URL",
)

# The sign-in of the account the database already holds. The application sets the admin password only the first time
# it starts on an empty database, so a new file over an existing database must keep the old one to match it.
EXISTING_ACCOUNT_KEYS: tuple[str, ...] = ("ADMIN_USERNAME", "ADMIN_PASSWORD")

# The non-secret settings the questions own (shown with their current value as the default).
VALUE_KEYS: tuple[str, ...] = (
    "OWNER_NAME",
    "VITE_OWNER_NAME",
    "OWNER_EMAIL",
    "DOMAIN",
    "FRONTEND_PORT",
    "INITIAL_PLAN_CODE",
    "MODEL_PROVIDER_OVERRIDE",
    "OLLAMA_BASE_URL",
    "OLLAMA_DEFAULT_MODEL",
    "EMAIL_PROVIDER",
    "EMAIL_FROM_ADDRESS",
    "TTS_PROVIDER",
    "STT_PROVIDER",
    "ELEVENLABS_VOICE_ID",
    "VOICEBOX_API_URL",
    "BACKUP_HOST_PATH",
    "RECOVERY_EXTERNAL_PATH",
    "BACKUP_S3_BUCKET",
    "BACKUP_S3_REGION",
    "API_PORT",
    "EREZAGENT_VERSION",
)

DERIVED_KEYS: tuple[str, ...] = ("API_BASE_URL", "ALLOWED_ORIGINS", "ACME_EMAIL")

_LINE = re.compile(r"^(\s*(?:export\s+)?)([A-Za-z_][A-Za-z0-9_]*)(\s*=)(.*)$")
_COMMENTED = re.compile(r"^\s*#\s*([A-Za-z_][A-Za-z0-9_]*)\s*=")
_DEFAULT_BACKUP = "./backups"
_DEFAULT_RECOVERY = "./backups-external"


def _unsafe_chars(extra: str = "") -> str:
    return rf"\x00-\x1f\x7f$#\"`\\{extra}"


_HOST = re.compile(
    r"^(localhost|[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?"
    r"(\.[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+)$"
)
_NAME = re.compile(rf"^[^{_unsafe_chars()}]{{1,80}}$")
_EMAIL = re.compile(r"^[A-Za-z0-9._%+'-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$")
_SENDER = re.compile(r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$")
_URL = re.compile(r"^https?://[A-Za-z0-9._~:/-]{1,200}$")
_MODEL = re.compile(r"^[A-Za-z0-9._:/-]{1,100}$")
_VOICE_ID = re.compile(r"^[A-Za-z0-9_-]{0,64}$")
_BUCKET = re.compile(r"^[A-Za-z0-9.-]{0,63}$")
_REGION = re.compile(r"^[a-z0-9-]{0,30}$")
_FOLDER = re.compile(r"^[A-Za-z0-9 ._/\\:-]{1,260}$")
_SECRET_VALUE = re.compile(r"^[A-Za-z0-9._~+/=:@-]{6,400}$")
_DRIVE = re.compile(r"^[A-Za-z]:[\\/]")

_ENUMS: dict[str, frozenset[str]] = {
    "MODEL_PROVIDER_OVERRIDE": frozenset(
        {"", "mock", "google", "ollama", "openai", "deepseek", "xai", "mistral"}
    ),
    "EMAIL_PROVIDER": frozenset({"mock", "sendgrid"}),
    "TTS_PROVIDER": frozenset({"mock", "openai", "elevenlabs", "voicebox"}),
    "STT_PROVIDER": frozenset({"mock", "openai", "voicebox"}),
    "INITIAL_PLAN_CODE": frozenset(
        {"starter", "builder", "agency", "business", "business_plus", "enterprise"}
    ),
}

_NAME_HELP = "Use letters, digits, spaces and . , - ' ( ) & only (no $, #, quotes or backslashes)."


def _port_problem(value: str) -> str | None:
    if value.isdigit() and 1 <= int(value) <= 65535:
        return None
    return "The port must be a number between 1 and 65535."


def _folder_problem(value: str) -> str | None:
    if not value:
        return None
    if not _FOLDER.fullmatch(value):
        return "Only letters, digits, spaces and . _ - / and backslash are allowed in a folder name (no $, # or quotes)."
    if ":" in value and not _DRIVE.match(value):
        return "A colon is allowed only after a drive letter (for example D:\\Backups)."
    return None


def _pattern(
    pattern: re.Pattern[str], message: str, allow_blank: bool = True
) -> Callable[[str], str | None]:
    def check(value: str) -> str | None:
        if value == "" and allow_blank:
            return None
        return None if pattern.fullmatch(value) else message

    return check


# One check per setting a question owns: the problem in words, or None.
_RULES: dict[str, Callable[[str], str | None]] = {
    "OWNER_NAME": _pattern(_NAME, _NAME_HELP, allow_blank=False),
    "VITE_OWNER_NAME": _pattern(_NAME, _NAME_HELP, allow_blank=False),
    "OWNER_EMAIL": _pattern(_EMAIL, "Enter one plain e-mail address."),
    "DOMAIN": _pattern(
        _HOST,
        "The domain must be a host name such as ai.example.com, without https:// or a path.",
        allow_blank=False,
    ),
    "FRONTEND_PORT": _port_problem,
    "OLLAMA_BASE_URL": _pattern(
        _URL, "Enter an address that starts with http:// or https://."
    ),
    "OLLAMA_DEFAULT_MODEL": _pattern(
        _MODEL, "The model name has characters that cannot be used."
    ),
    "EMAIL_FROM_ADDRESS": _pattern(_SENDER, "Enter one plain sender address."),
    "ELEVENLABS_VOICE_ID": _pattern(
        _VOICE_ID, "The voice id has characters that cannot be used."
    ),
    "VOICEBOX_API_URL": _pattern(
        _URL, "Enter an address that starts with http:// or https://."
    ),
    "BACKUP_HOST_PATH": _folder_problem,
    "RECOVERY_EXTERNAL_PATH": _folder_problem,
    "BACKUP_S3_BUCKET": _pattern(
        _BUCKET, "The bucket name has characters that cannot be used."
    ),
    "BACKUP_S3_REGION": _pattern(
        _REGION, "The region has characters that cannot be used."
    ),
}


def value_problem(key: str, value: str) -> str | None:
    """Why ``value`` cannot be written for ``key`` (an .env value is written on one line, unquoted unless it
    must be quoted), or None. An unknown key is a problem: only the settings the questions own can be set."""
    if "\n" in value or "\r" in value or "\x00" in value:
        return "A value cannot contain a line break."
    if key in _ENUMS:
        return (
            None
            if value in _ENUMS[key]
            else "That choice is not one of the offered ones."
        )
    rule = _RULES.get(key)
    if rule is None:
        return "That setting is not one the questions can change."
    return rule(value)


def secret_problem(key: str, value: str) -> str | None:
    """Why a typed secret cannot be written, or None. A secret is one token without spaces, quotes or the
    characters ($ # backslash backtick) that a .env reader or Docker Compose would interpret."""
    if key not in SECRET_KEYS:
        return "That secret is not one the questions can change."
    if value == CLEAR:
        return None
    if _SECRET_VALUE.fullmatch(value):
        return None
    return (
        "The key has characters that cannot be stored in the .env file (spaces, quotes, $, # or a backslash), "
        "or is too short. Paste it exactly as the provider shows it."
    )


_DOUBLE_QUOTE_ESCAPE = re.compile(r'([\\"$`])')
_EULA_DOUBLE_QUOTE_ESCAPE = re.compile(r'([\\"$])')
_DOUBLE_QUOTE_UNESCAPE = re.compile(r'\\([\\"$`])')
# A value written bare: what neither Docker Compose nor a shell that sources the file reads differently.
_BARE_EULA_VALUE = re.compile(r"[A-Za-z0-9_.:@+/,-]+")


def double_quoted(value: str) -> str:
    """``value`` in double quotes with exactly \\ " $ ` escaped by a backslash: a shell that sources the file reads it
    back as the literal value, and Docker Compose too except that it keeps the backslash before a backtick (a # inside
    the quotes is not a comment for either)."""
    return '"' + _DOUBLE_QUOTE_ESCAPE.sub(r"\\\1", value) + '"'


def normalise_value(raw: str) -> str:
    """The value of an .env line the way Docker Compose reads it: whitespace trimmed, a matching pair of quotes
    removed (inside double quotes \\\\ \\" \\$ \\` stand for the character), an unquoted trailing comment dropped."""
    text = raw.strip()
    if len(text) >= 2 and text[0] == text[-1] == '"':
        return _DOUBLE_QUOTE_UNESCAPE.sub(r"\1", text[1:-1])
    if len(text) >= 2 and text[0] == text[-1] == "'":
        return text[1:-1]
    comment = re.search(r"\s#", text)
    return text[: comment.start()].rstrip() if comment else text


def parse_env(text: str) -> dict[str, str]:
    """{key: value} of an .env text; the last line of a key wins (as in Docker Compose); comments are skipped."""
    values: dict[str, str] = {}
    for line in text.removeprefix("\ufeff").replace("\r\n", "\n").split("\n"):
        if line.lstrip().startswith("#"):
            continue
        match = _LINE.match(line)
        if match:
            values[match.group(2)] = normalise_value(match.group(4))
    return values


def secret_summary(value: str) -> dict[str, object]:
    """What may be shown of a secret: whether it is set, and its last four characters when it is long enough
    that they reveal nothing useful."""
    return {"set": bool(value), "last4": value[-4:] if len(value) >= 12 else ""}


def _format_value(value: str, previous_raw: str | None) -> str:
    """The text written after ``KEY=``: bare when that reads back unchanged, the quote style the line already
    had when it still fits, otherwise quoted."""
    quote = ""
    if previous_raw is not None:
        raw = previous_raw.strip()
        if len(raw) >= 2 and raw[0] == raw[-1] and raw[0] in "\"'":
            quote = raw[0]
    needs_quotes = (
        value != value.strip() or " #" in value or any(ch in value for ch in "\"'$`\\")
    )
    if quote == "'" and "'" not in value:
        return f"'{value}'"
    if quote == '"' or "'" in value:
        return double_quoted(value)
    if needs_quotes:
        return f"'{value}'"
    return value


def set_value(
    text: str,
    key: str,
    value: str,
    formatter: Callable[[str, str | None], str] | None = None,
) -> str:
    """``text`` with ``key=value``: the last active line of the key rewritten in place (its indentation, ``export``
    and quote style kept), else a new line placed after the key's commented placeholder, else at the end. Works on
    LF text; callers convert line endings around it. ``formatter`` (value, previous raw text) replaces the default
    choice of quoting."""
    fmt = formatter or _format_value
    lines = text.split("\n")
    target = -1
    for index, line in enumerate(lines):
        if line.lstrip().startswith("#"):
            continue
        match = _LINE.match(line)
        if match and match.group(2) == key:
            target = index
    if target >= 0:
        match = _LINE.match(lines[target])
        assert match is not None
        lines[target] = (
            f"{match.group(1)}{key}{match.group(3).strip()}{fmt(value, match.group(4))}"
        )
        return "\n".join(lines)
    new_line = f"{key}={fmt(value, None)}"
    placeholder = -1
    for index, line in enumerate(lines):
        found = _COMMENTED.match(line)
        if found and found.group(1) == key:
            placeholder = index
    if placeholder >= 0:
        lines.insert(placeholder + 1, new_line)
        return "\n".join(lines)
    if lines and lines[-1] == "":
        lines.insert(len(lines) - 1, new_line)
        return "\n".join(lines)
    return "\n".join([*lines, new_line, ""])


def derive_urls(
    domain: str, frontend_port: str, api_port: str, owner_email: str
) -> dict[str, str]:
    """The three values the answers derive: the public API address, the allowed browser origins and the e-mail
    Let's Encrypt writes to (the same rules as the new-installation path)."""
    public = bool(domain) and domain != "localhost"
    return {
        "API_BASE_URL": f"https://{domain}"
        if public
        else f"http://localhost:{api_port}",
        "ALLOWED_ORIGINS": f"https://{domain}"
        if public
        else f"http://localhost:{frontend_port}",
        "ACME_EMAIL": owner_email if public and owner_email else "admin@example.com",
    }


@dataclass
class ApplyResult:
    text: str
    # Key -> "set" | "cleared" | "derived" | "added"; names only, never values.
    changes: dict[str, str] = field(default_factory=dict)
    notes: list[str] = field(default_factory=list)
    errors: list[str] = field(default_factory=list)

    @property
    def changed_keys(self) -> list[str]:
        return list(self.changes)


def line_style(text: str) -> tuple[bool, bool]:
    crlf_count = text.count("\r\n")
    return crlf_count > 0 and crlf_count * 2 >= text.count("\n"), text.startswith(
        "\ufeff"
    )


EULA_ACCEPTANCE_KEYS: tuple[str, ...] = (
    "EREZAGENT_EULA_ACCEPTED_VERSION",
    "EREZAGENT_EULA_ACCEPTED_AT",
    "EREZAGENT_EULA_ACCEPTED_BY",
    "EREZAGENT_EULA_ACCEPTED_CHANNEL",
    "EREZAGENT_EULA_ACCEPTED_SHA256",
)


def eula_value(value: str, _previous_raw: str | None = None) -> str:
    """How an acceptance value is written, so Docker Compose and a shell that sources the file read the same text
    (the same rule as the command-line installers):

    1. bare when it is plain (a version, a time, a hash);
    2. a backtick and no single quote: single quotes, the content as it is (both read it literally);
    3. a backtick and a single quote: each backtick becomes a single quote, then rule 4;
    4. otherwise double quotes with exactly \\ " $ escaped (Compose keeps a backslash before a backtick, the shell
       does not, so a backtick never appears inside double quotes)."""
    if _BARE_EULA_VALUE.fullmatch(value):
        return value
    if "`" in value and "'" not in value:
        return f"'{value}'"
    text = value.replace("`", "'")
    return '"' + _EULA_DOUBLE_QUOTE_ESCAPE.sub(r"\\\1", text) + '"'


def set_eula_acceptance(
    text: str,
    *,
    version: str,
    accepted_at: str,
    accepted_by: str,
    channel: str,
    sha256: str = "",
) -> str:
    """The .env text with the License Agreement acceptance written (legal_acceptance.py): the five keys set in place
    or added, the file's line endings and byte-order mark kept. The name is already cleaned by the caller."""
    crlf, bom = line_style(text)
    work = text.removeprefix("\ufeff").replace("\r\n", "\n")
    for key, value in zip(
        EULA_ACCEPTANCE_KEYS,
        (version, accepted_at, accepted_by, channel, sha256),
        strict=True,
    ):
        work = set_value(work, key, value, eula_value)
    restored = work.replace("\n", "\r\n") if crlf else work
    return ("\ufeff" if bom else "") + restored


def apply_answers(
    text: str,
    answers: Mapping[str, str],
    secret_answers: Mapping[str, str],
) -> ApplyResult:
    """The .env text with the changed answers applied. Nothing is written here; ``errors`` non-empty means the
    request must be refused and the file left as it is."""
    crlf, bom = line_style(text)
    work = text.removeprefix("\ufeff").replace("\r\n", "\n")
    result = ApplyResult(text=text)

    for key, value in answers.items():
        problem = value_problem(key, value)
        if problem:
            result.errors.append(f"{key}: {problem}")
    for key, value in secret_answers.items():
        problem = secret_problem(key, value)
        if problem:
            result.errors.append(f"{key}: {problem}")
    if result.errors:
        return result

    before = parse_env(work)

    def current(key: str) -> str | None:
        return before.get(key)

    for key, value in answers.items():
        old = current(key)
        if old is None and value == "":
            continue
        if old == value:
            continue
        work = set_value(work, key, value)
        result.changes[key] = "set"

    for key, value in secret_answers.items():
        old = current(key) or ""
        if value == CLEAR:
            if old:
                work = set_value(work, key, "")
                result.changes[key] = "cleared"
            continue
        if old != value:
            work = set_value(work, key, value)
            result.changes[key] = "set"

    work = _recompute_derived(work, before, answers, result)

    restored = work.replace("\n", "\r\n") if crlf else work
    result.text = ("\ufeff" if bom else "") + restored
    return result


def _recompute_derived(
    work: str,
    before: Mapping[str, str],
    answers: Mapping[str, str],
    result: ApplyResult,
) -> str:
    """Recompute the derived settings when their inputs changed, but only where the file still holds what the
    previous inputs produced (or nothing): a hand-edited value is kept."""
    inputs = ("DOMAIN", "FRONTEND_PORT", "OWNER_EMAIL")
    if not any(key in answers and answers[key] != before.get(key) for key in inputs):
        return work

    def pick(source: Mapping[str, str], key: str, default: str) -> str:
        return source.get(key) or default

    after = {**before, **{key: answers[key] for key in inputs if key in answers}}
    api_port = pick(before, "API_PORT", "8000")
    old = derive_urls(
        pick(before, "DOMAIN", "localhost"),
        pick(before, "FRONTEND_PORT", "3000"),
        api_port,
        pick(before, "OWNER_EMAIL", ""),
    )
    new = derive_urls(
        pick(after, "DOMAIN", "localhost"),
        pick(after, "FRONTEND_PORT", "3000"),
        api_port,
        pick(after, "OWNER_EMAIL", ""),
    )
    for key in DERIVED_KEYS:
        if old[key] == new[key]:
            continue
        held = before.get(key)
        if held is None:
            continue
        if held == "" or held == old[key]:
            work = set_value(work, key, new[key])
            result.changes[key] = "derived"
        else:
            result.notes.append(
                f"{key} was set by hand, so it was left as it is. Update it yourself if it should follow "
                "the new answers."
            )
    return work


def preserve_database_settings(new_text: str, old_text: str) -> tuple[str, bool]:
    """``new_text`` with the database settings of ``old_text`` (the passwords the database volume was created
    with, their URLs and names) and the admin sign-in the database already holds. Returns the text and whether the
    old file had a database password to keep."""
    old = parse_env(old_text)
    if not old.get("POSTGRES_PASSWORD"):
        return new_text, False
    crlf, _ = line_style(new_text)
    work = new_text.replace("\r\n", "\n")
    for key in (*DATABASE_BOUND_KEYS, *EXISTING_ACCOUNT_KEYS):
        if old.get(key):
            work = set_value(work, key, old[key])
        elif key in DATABASE_BOUND_KEYS and key in old:
            work = set_value(work, key, old[key])
    return (work.replace("\n", "\r\n") if crlf else work), True


_PLACEHOLDER_FRAGMENTS = (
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
_URL_SAFE_PASSWORD = re.compile(r"^[A-Za-z0-9._~-]{8,200}$")
_FERNET = re.compile(r"^[A-Za-z0-9_-]{43}=$")
_PLAIN_PASSWORD = re.compile(r"^[^\s$#\"'`\\]{8,200}$")


def fresh_env_problems(text: str) -> list[str]:
    """Why a complete .env text (the new-file path, which the person may have edited) must not be written, in
    words. Only what would stop ErezAgent from starting or break the file is checked: a signing key or API key
    shorter than 32 characters, an invalid encryption key, a database or cache password that cannot sit in a
    connection address, a typed key with characters the file cannot hold, and the answers' own formats."""
    values = parse_env(text)
    problems: list[str] = []
    for key in ("JWT_SECRET_KEY", "EREZAGENT_API_KEY"):
        value = values.get(key, "")
        if value and (
            len(value) < 32
            or any(fragment in value.lower() for fragment in _PLACEHOLDER_FRAGMENTS)
        ):
            problems.append(
                f"{key} must be at least 32 characters and not a placeholder."
            )
    key_value = values.get("CREDENTIAL_ENCRYPTION_KEY", "")
    if key_value and not _FERNET.fullmatch(key_value):
        problems.append(
            "CREDENTIAL_ENCRYPTION_KEY must be a 44-character URL-safe key (use the generated one)."
        )
    for key in ("POSTGRES_PASSWORD", "REDIS_PASSWORD", "POSTGRES_APP_PASSWORD"):
        value = values.get(key, "")
        if value and not _URL_SAFE_PASSWORD.fullmatch(value):
            problems.append(
                f"{key} must be 8 or more letters, digits or . _ ~ - (it is written inside a connection address)."
            )
    for key in ("ADMIN_PASSWORD", "GRAFANA_ADMIN_PASSWORD"):
        value = values.get(key, "")
        if value and not _PLAIN_PASSWORD.fullmatch(value):
            problems.append(
                f"{key} must be 8 or more characters without spaces, quotes, $, # or a backslash."
            )
    for key in SECRET_KEYS:
        value = values.get(key, "")
        if value and secret_problem(key, value):
            problems.append(f"{key}: {secret_problem(key, value)}")
    for key in VALUE_KEYS:
        if key in values and (key in _RULES or key in _ENUMS) and values[key] != "":
            problem = value_problem(key, values[key])
            if problem:
                problems.append(f"{key}: {problem}")
    return problems
