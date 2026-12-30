"""Install over an existing .env: keep it, ask the questions again with the file's values as the defaults, and apply
only what changed (the Python counterpart of env-questions.sh and env-questions.ps1; same questions, same words).

  1) Keep my settings and review them (default). Every question shows the value the file holds; Enter keeps it.
     Keys and tokens are never printed (shown as "[set]"); typing a new value replaces one and a single "-" removes
     one. Passwords and keys the installer generated (database, Redis, JWT, API key, credential encryption key,
     admin password, internal tokens, Grafana) are never asked and never replaced.
  2) Start over with a new file (the caller saves the old one and writes a new one).

The answers are applied to the file in place (apply_changes): only the keys a question owns change, unknown keys,
comments, ordering, a byte-order mark and the line endings stay, the new file is written beside the old one and renamed
over it. A value derived from another answer (API_BASE_URL, ALLOWED_ORIGINS, VITE_OWNER_NAME, VAPID_EMAIL, ACME_EMAIL)
is recomputed only when the answer it comes from changed and the file still holds the old derivation; a value edited
by hand is kept and mentioned.
"""

from __future__ import annotations

import os
import re
import tempfile
from collections.abc import Callable
from dataclasses import dataclass, field
from pathlib import Path

# A question that gets an answer it cannot use asks again this many times, then keeps the current value. A closed
# input or an endless stream of unusable answers (a pipe of "y" lines) therefore never holds the installer.
MAX_TRIES = 5
# The bytes of a file that are not UTF-8 are carried through as lone surrogates and written back as the same bytes.
BYTE_FAITHFUL = "surrogateescape"
PLAN_CODES = ("starter", "builder", "agency", "business", "business_plus", "enterprise")
AI_KEYS = (
    "ANTHROPIC_API_KEY",
    "OPENAI_API_KEY",
    "GOOGLE_API_KEY",
    "DEEPSEEK_API_KEY",
    "XAI_API_KEY",
    "MISTRAL_API_KEY",
)
AI_LABELS = {
    "ANTHROPIC_API_KEY": "Anthropic API key (needed for the AI)",
    "OPENAI_API_KEY": "OpenAI API key (also used for embeddings and voice)",
    "GOOGLE_API_KEY": "Google Gemini API key",
    "DEEPSEEK_API_KEY": "DeepSeek API key",
    "XAI_API_KEY": "xAI (Grok) API key",
    "MISTRAL_API_KEY": "Mistral API key",
    "PERPLEXITY_API_KEY": "Perplexity API key (real-time web research)",
}
_EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
_SENDGRID_KEY_RE = re.compile(r"^[A-Za-z0-9._-]*$")
_RECOVERY_PATH_RE = re.compile(r"^([A-Za-z]:)?[A-Za-z0-9._/ -]+$")


# ── The file ─────────────────────────────────────────────────────────────────


def read_env(path: Path) -> tuple[str, bool]:
    """The text of the file and whether it starts with a byte-order mark (kept when the file is rewritten). A file
    that is not valid UTF-8 never raises: its other bytes come back as lone surrogates and are written back as the
    same bytes (``BYTE_FAITHFUL``)."""
    data = path.read_bytes()
    bom = data.startswith(b"\xef\xbb\xbf")
    return (data[3:] if bom else data).decode("utf-8", BYTE_FAITHFUL), bom


def env_value(text: str, key: str) -> str:
    """The value of KEY (the last line wins, as for docker compose), without CR, quotes or an inline comment;
    "" when the key is absent or blank."""
    value = ""
    prefix = f"{key}="
    for line in re.split(r"\r?\n", text):
        if line.startswith(prefix):
            value = line[len(prefix) :]
    value = value.strip()
    if not value.startswith(('"', "'")):
        value = re.sub(r"\s+#.*$", "", value).strip()
    return value.replace('"', "").replace("'", "")


def has_key(text: str, key: str) -> bool:
    prefix = f"{key}="
    return any(line.startswith(prefix) for line in re.split(r"\r?\n", text))


def format_value(value: str) -> str | None:
    """The text written after KEY= (quoted when .env would otherwise read it differently); None for a value that
    cannot be written on one line."""
    if "\n" in value or "\r" in value:
        return None
    if (
        " #" in value
        or "$" in value
        or value[:1] in ('"', "'")
        or value.startswith(" ")
        or value.endswith(" ")
    ):
        if "'" in value:
            return None
        return f"'{value}'"
    return value


def apply_changes(
    path: Path,
    changes: dict[str, str],
    harden: Callable[[Path], None] | None = None,
) -> None:
    """Rewrite the file with the changed keys: a replaced line keeps its own ending, a new key is appended with the
    file's ending. Written to a temporary file beside it (owner only) and renamed over it."""
    text, bom = read_env(path)
    eol = "\r\n" if "\r\n" in text else "\n"
    written: set[str] = set()
    out: list[str] = []
    for piece in re.split(r"(?<=\n)", text):
        if piece == "":
            continue
        body = piece.rstrip("\r\n")
        line_end = piece[len(body) :]
        replaced = False
        for key, value in changes.items():
            if body.startswith(f"{key}="):
                out.append(f"{key}={format_value(value)}{line_end}")
                written.add(key)
                replaced = True
                break
        if not replaced:
            out.append(piece)
    appended = False
    for key, value in changes.items():
        if key in written:
            continue
        if not appended and out and not out[-1].endswith("\n"):
            out.append(eol)
        appended = True
        out.append(f"{key}={format_value(value)}{eol}")
    payload = "".join(out).encode("utf-8", BYTE_FAITHFUL)
    if bom:
        payload = b"\xef\xbb\xbf" + payload
    descriptor, temporary = tempfile.mkstemp(
        dir=str(path.parent), prefix=f"{path.name}.tmp-"
    )
    try:
        with os.fdopen(descriptor, "wb") as handle:
            handle.write(payload)
        os.replace(temporary, path)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)
    if harden is not None:
        harden(path)


# ── Console ──────────────────────────────────────────────────────────────────


@dataclass
class Io:
    """What the questions need from the terminal. ``read(prompt, secret)`` returns one line; end of input is Enter."""

    read: Callable[[str, bool], str]
    info: Callable[[str], None]
    warn: Callable[[str], None]
    show: Callable[[str], None] = print
    eof: bool = False


@dataclass
class Hooks:
    """What depends on the machine: the checked backup folder (returns (usable, path or problem, warning)), the
    plan list to print, the creation of the recovery folder and whether this is a first installation."""

    check_backup_folder: Callable[[str], tuple[bool, str, str]]
    print_plan_menu: Callable[[], None]
    make_folder: Callable[[str], None] = lambda path: None
    # True only when this project has no database volume yet (a first installation). Anything else, or not knowing,
    # is False: an installation that may hold data and keys entered in the application is never switched to test mode.
    fresh_install: Callable[[], bool] = lambda: False


@dataclass
class Review:
    path: Path
    io: Io
    hooks: Hooks
    extras: bool = False
    plan_preset: str = ""
    changes: dict[str, str] = field(default_factory=dict)
    manual: list[str] = field(default_factory=list)
    asked_tls: bool = False
    text: str = ""

    # ── Current values and queued changes ──

    def file_value(self, key: str) -> str:
        return env_value(self.text, key)

    def current(self, key: str, default: str = "") -> str:
        if key in self.changes:
            return self.changes[key]
        return self.file_value(key) or default

    def answer(self, key: str, new: str, default: str = "") -> None:
        if new != self.current(key, default):
            self.changes[key] = new

    # ── Asking ──

    def _read(self, prompt: str, secret: bool = False) -> str:
        try:
            line = self.io.read(prompt, secret)
        except EOFError:
            self.io.eof = True
            return ""
        return line.strip()

    def ask_text(
        self,
        label: str,
        current: str,
        clear_to: str = "",
        check: Callable[[str], tuple[bool, str]] | None = None,
    ) -> str:
        shown = f"[{current}]" if current else "[not set]"
        for _ in range(MAX_TRIES):
            answer = self._read(f"{label} {shown} (Enter keeps it, - clears it): ")
            if answer == "":
                return current
            if answer == "-":
                return clear_to
            problem = ""
            if format_value(answer) is None:
                problem = "That value cannot be saved in .env (no line breaks, and not both kinds of quote). Enter another value."
            elif check is not None:
                ok, problem = check(answer)
                if ok:
                    return answer
            else:
                return answer
            self.io.warn(problem)
            if self.io.eof:
                return current
        self._give_up()
        return current

    def _give_up(self) -> None:
        """Too many answers that cannot be used: the current value stays, said plainly."""
        self.io.warn("No usable answer was given, so the current value is kept.")

    def ask_secret(self, label: str, current: str) -> str:
        if not current:
            shown = "[not set]"
        elif len(current) >= 12:
            shown = f"[set, ends in {current[-4:]}]"
        else:
            shown = "[set]"
        for _ in range(MAX_TRIES):
            answer = self._read(
                f"{label} {shown} (input hidden; Enter keeps it, - removes it): ",
                secret=True,
            )
            if answer == "":
                return current
            if answer == "-":
                return ""
            if not re.search(r"\s", answer) and format_value(answer) is not None:
                return answer
            self.io.warn(
                "A key cannot contain spaces or line breaks. Enter it again, or press Enter to keep the current one."
            )
            if self.io.eof:
                return current
        self._give_up()
        return current

    def ask_choice(self, label: str, current: int, maximum: int) -> int:
        for _ in range(MAX_TRIES):
            answer = self._read(f"{label} [1-{maximum}, default {current}]: ")
            if answer == "":
                return current
            if answer.isdigit() and 1 <= int(answer) <= maximum:
                return int(answer)
            self.io.warn(
                f"Enter a number from 1 to {maximum}, or press Enter to keep {current}."
            )
            if self.io.eof:
                return current
        self._give_up()
        return current

    # ── Checks of a typed value ──

    @staticmethod
    def _email_check(value: str) -> tuple[bool, str]:
        if _EMAIL_RE.match(value):
            return True, ""
        return (
            False,
            "That does not look like an email address. Enter one like name@yourcompany.com, or press Enter to keep the current value.",
        )

    @staticmethod
    def _port_check(value: str) -> tuple[bool, str]:
        if value.isdigit() and len(value) <= 5 and 1 <= int(value) <= 65535:
            return True, ""
        return (
            False,
            "Enter a port number from 1 to 65535, or press Enter to keep the current one.",
        )

    # ── The questions ──

    def question_plan(self) -> None:
        if self.plan_preset:
            self.answer("INITIAL_PLAN_CODE", self.plan_preset, "starter")
            self.io.info(f"Plan: {self.plan_preset} (given on the command line)")
            return
        current = self.current("INITIAL_PLAN_CODE", "starter")
        number = PLAN_CODES.index(current) + 1 if current in PLAN_CODES else 1
        self.hooks.print_plan_menu()
        choice = self.ask_choice("Initial plan", number, 6)
        self.answer("INITIAL_PLAN_CODE", PLAN_CODES[choice - 1], "starter")

    def question_owner(self) -> None:
        name = self.ask_text(
            "Your name (shown in greetings)",
            self.current("OWNER_NAME", "Owner"),
            "Owner",
        )
        self.answer("OWNER_NAME", name or "Owner", "Owner")
        email = self.ask_text(
            "Owner email (for briefings and alerts)",
            self.current("OWNER_EMAIL"),
            "",
            self._email_check,
        )
        self.answer("OWNER_EMAIL", email)

    def question_address(self) -> None:
        domain = self.ask_text(
            "Domain (localhost for this computer only)",
            self.current("DOMAIN", "localhost"),
            "localhost",
        )
        domain = domain or "localhost"
        self.answer("DOMAIN", domain, "localhost")
        self.asked_tls = False
        if domain != "localhost":
            self.asked_tls = True
            tls = self.ask_text(
                "Email for the TLS certificate (Let's Encrypt expiry notices)",
                self.current("ACME_EMAIL"),
                "",
                self._email_check,
            )
            if not tls or re.search(r"@example\.(com|org|net)$", tls):
                self.io.warn(
                    "No usable email for the certificate. Set ACME_EMAIL in .env before the first HTTPS start, or the certificate request will fail."
                )
            self.answer("ACME_EMAIL", tls)

    def question_ai(self) -> None:
        for key in (*AI_KEYS, "PERPLEXITY_API_KEY"):
            self.answer(key, self.ask_secret(AI_LABELS[key], self.current(key)))
        override = self.current("MODEL_PROVIDER_OVERRIDE")
        if override == "ollama":
            url = self.ask_text(
                "Ollama URL",
                self.current("OLLAMA_BASE_URL", "http://host.docker.internal:11434"),
                "http://host.docker.internal:11434",
            )
            self.answer("OLLAMA_BASE_URL", url, "http://host.docker.internal:11434")
            model = self.ask_text(
                "Ollama model",
                self.current("OLLAMA_DEFAULT_MODEL", "llama3.2"),
                "llama3.2",
            )
            self.answer("OLLAMA_DEFAULT_MODEL", model, "llama3.2")
        any_key = any(self.current(key) for key in AI_KEYS)
        new_key = any(self.current(key) and not self.file_value(key) for key in AI_KEYS)
        if not any_key and not override:
            if self.hooks.fresh_install():
                self.changes["MODEL_PROVIDER_OVERRIDE"] = "mock"
                self.io.warn(
                    "No AI key is set, so the AI runs in test mode (no real answers) for now. To add a key later, run: python installer/setup.py --reconfigure"
                )
            else:
                self.io.warn(
                    "This file holds no AI key. Keys added in the application are used as they are, and nothing "
                    "was switched to test mode. If you have not added a key there either, add one here or in the application."
                )
        elif any_key and new_key and override == "mock":
            self.changes["MODEL_PROVIDER_OVERRIDE"] = ""
            self.io.info(
                "An AI key was added, so test mode (MODEL_PROVIDER_OVERRIDE=mock) is switched off."
            )

    def question_email(self) -> None:
        provider = self.current("EMAIL_PROVIDER", "mock")
        self.io.show("")
        self.io.show(
            "  Email delivery (trial and license reminders, approval alerts, briefings):"
        )
        if provider not in ("mock", "sendgrid"):
            self.io.info(f"Email is set up through {provider}; it is kept as it is.")
            return
        self.io.show("  1) Skip -- reminders appear in the app and via Telegram only")
        self.io.show(
            "  2) SendGrid (needs an API key and a sender address verified in SendGrid)"
        )
        choice = self.ask_choice("Email option", 2 if provider == "sendgrid" else 1, 2)
        if choice == 1:
            self.answer("EMAIL_PROVIDER", "mock", "mock")
            return
        current_key = self.current("SENDGRID_API_KEY")
        current_sender = self.current("EMAIL_FROM_ADDRESS")
        key = self.ask_secret("SendGrid API key", current_key)
        sender = self.ask_text(
            "Sender address verified in SendGrid", current_sender, "", self._email_check
        )
        if key != current_key and not _SENDGRID_KEY_RE.match(key):
            self.io.warn(
                "That SendGrid key has characters it cannot have, so the current one is kept."
            )
            key = current_key
        if key and sender:
            self.answer("SENDGRID_API_KEY", key)
            self.answer("EMAIL_FROM_ADDRESS", sender)
            self.answer("EMAIL_PROVIDER", "sendgrid", "mock")
        else:
            self.io.warn(
                "A SendGrid API key and a sender address are both needed -- email stays off."
            )
            self.answer("EMAIL_PROVIDER", "mock", "mock")

    def question_voice(self) -> None:
        now = {"elevenlabs": 1, "openai": 2, "voicebox": 3}.get(
            self.current("TTS_PROVIDER", "mock"), 4
        )
        self.io.show("")
        self.io.show("  Voice (speech-to-text + spoken responses):")
        self.io.show("  1) ElevenLabs (best quality speech, needs an API key)")
        self.io.show(
            "  2) OpenAI (speech-to-text and spoken responses, needs your OpenAI API key)"
        )
        self.io.show(
            "  3) Voicebox (local/self-hosted, free, needs a URL to your own instance)"
        )
        self.io.show("  4) Skip -- no voice for now")
        choice = self.ask_choice("Voice option", now, 4)
        # The voice settings are written only for a choice that differs from the file: Enter never replaces a
        # provider (for example a speech-to-text provider set by hand) with the one the choice implies.
        changed = choice != now
        if choice == 1:
            key = self.ask_secret(
                "ElevenLabs API key", self.current("ELEVENLABS_API_KEY")
            )
            if not key:
                if changed:
                    self.io.warn("No ElevenLabs key is set -- voice stays off.")
                    self.answer("TTS_PROVIDER", "mock", "mock")
                    self.answer("STT_PROVIDER", "mock", "mock")
                else:
                    self.io.warn(
                        "No ElevenLabs key is stored in this file. The voice settings are left as they are."
                    )
                return
            self.answer("ELEVENLABS_API_KEY", key)
            voice_id = self.ask_text(
                "ElevenLabs voice ID (blank uses their default voice)",
                self.current("ELEVENLABS_VOICE_ID"),
                "",
            )
            self.answer("ELEVENLABS_VOICE_ID", voice_id)
            if changed:
                self.answer("TTS_PROVIDER", "elevenlabs", "mock")
                self.answer(
                    "STT_PROVIDER",
                    "openai" if self.current("OPENAI_API_KEY") else "mock",
                    "mock",
                )
        elif choice == 2:
            openai = self.current("OPENAI_API_KEY")
            if not openai:
                openai = self.ask_secret(
                    "OpenAI API key (used for both speech-to-text and spoken responses)",
                    "",
                )
                self.answer("OPENAI_API_KEY", openai)
            if not openai and changed:
                self.io.warn("No OpenAI key is set -- voice stays off.")
                self.answer("TTS_PROVIDER", "mock", "mock")
                self.answer("STT_PROVIDER", "mock", "mock")
            elif not openai:
                self.io.warn(
                    "No OpenAI key is stored in this file. The voice settings are left as they are."
                )
            elif changed:
                self.answer("TTS_PROVIDER", "openai", "mock")
                self.answer("STT_PROVIDER", "openai", "mock")
        elif choice == 3:
            url = self.ask_text(
                "Voicebox URL",
                self.current("VOICEBOX_API_URL", "http://voicebox:17493"),
                "http://voicebox:17493",
            )
            self.answer("VOICEBOX_API_URL", url, "http://voicebox:17493")
            if changed:
                self.answer("TTS_PROVIDER", "voicebox", "mock")
                self.answer("STT_PROVIDER", "voicebox", "mock")
        elif changed:
            self.answer("TTS_PROVIDER", "mock", "mock")
            self.answer("STT_PROVIDER", "mock", "mock")

    def question_port(self) -> None:
        port = self.ask_text(
            "Frontend port",
            self.current("FRONTEND_PORT", "3000"),
            "3000",
            self._port_check,
        )
        self.answer("FRONTEND_PORT", port or "3000", "3000")

    def question_folders(self) -> None:
        self.io.show("")
        self.io.show(
            "  Backups and recovery: protection against losing this computer is finished in the application"
        )
        self.io.show("  ('Protect your business'). The two folders below are optional.")
        usable: dict[str, str] = {}

        def check_backup(value: str) -> tuple[bool, str]:
            ok, detail, warning = self.hooks.check_backup_folder(value)
            if ok:
                if warning:
                    self.io.warn(warning)
                usable["path"] = detail
                return True, ""
            return (
                False,
                f"{detail} Enter another folder, or press Enter to keep the current one.",
            )

        current_backup = self.current("BACKUP_HOST_PATH", "./backups")
        folder = self.ask_text(
            "Backup folder on this computer", current_backup, "./backups", check_backup
        )
        if usable.get("path") and folder != current_backup:
            folder = usable["path"]
        self.answer("BACKUP_HOST_PATH", folder or "./backups", "./backups")

        def check_recovery(value: str) -> tuple[bool, str]:
            if value != value.strip() or not _RECOVERY_PATH_RE.match(
                value.replace("\\", "/")
            ):
                return (
                    False,
                    "That folder name cannot be used: only letters, digits, space and . _ - / \\ are allowed (no $, #, quotes, or a colon other than after a drive letter). Enter another folder, or press Enter to keep the current one.",
                )
            usable["recovery"] = value.replace("\\", "/")
            return True, ""

        current_recovery = self.current("RECOVERY_EXTERNAL_PATH", "./backups-external")
        external = self.ask_text(
            "External folder for recovery points (second disk, USB drive or mounted share)",
            current_recovery,
            "./backups-external",
            check_recovery,
        )
        if usable.get("recovery") and external != current_recovery:
            external = usable["recovery"]
            self.hooks.make_folder(external)
        self.answer(
            "RECOVERY_EXTERNAL_PATH",
            external or "./backups-external",
            "./backups-external",
        )
        self.io.show("")
        token = self.ask_secret(
            "Telegram bot token (optional, for mobile approvals)",
            self.current("TELEGRAM_BOT_TOKEN"),
        )
        self.answer("TELEGRAM_BOT_TOKEN", token)
        chat = self.ask_text(
            "Telegram owner chat ID (optional)",
            self.current("TELEGRAM_OWNER_CHAT_ID"),
            "",
        )
        self.answer("TELEGRAM_OWNER_CHAT_ID", chat)

    def question_setup_extras(self) -> None:
        """The questions only this installer asks: the admin login name, weather and licence mode."""
        username = self.ask_text(
            "Admin login username", self.current("ADMIN_USERNAME", "admin"), "admin"
        )
        self.answer("ADMIN_USERNAME", username or "admin", "admin")
        weather = self.ask_secret(
            "OpenWeatherMap API key (optional)", self.current("OPENWEATHERMAP_API_KEY")
        )
        self.answer("OPENWEATHERMAP_API_KEY", weather)
        city = self.ask_text(
            "Your city for weather",
            self.current("EXECUTIVE_LOCATION", "Tel Aviv"),
            "Tel Aviv",
        )
        self.answer("EXECUTIVE_LOCATION", city or "Tel Aviv", "Tel Aviv")
        mode = self.current("LICENSE_MODE", "evaluation")
        if mode not in ("local", "evaluation"):
            self.io.info(f"License mode {mode} is kept as it is.")
            return
        self.io.show("")
        self.io.show("  License mode: 1) evaluation   2) local (a signed license file)")
        choice = self.ask_choice("License mode", 2 if mode == "local" else 1, 2)
        self.answer(
            "LICENSE_MODE", "local" if choice == 2 else "evaluation", "evaluation"
        )
        if choice == 2:
            path = self.ask_text(
                "License file path (container path)",
                self.current("LICENSE_FILE_PATH", "/licenses/local.json"),
                "/licenses/local.json",
            )
            self.answer("LICENSE_FILE_PATH", path, "/licenses/local.json")
            key = self.ask_text(
                "License public key (PEM, single line with \\n; Enter keeps the current one)",
                "set" if self.current("LICENSE_PUBLIC_KEY") else "",
                "",
            )
            if key and key != "set" and key != "-":
                self.answer("LICENSE_PUBLIC_KEY", key)

    # ── Values derived from an answer ──

    def derive(
        self, key: str, old: str, new: str, require_present: bool = False
    ) -> None:
        """When the answer a value comes from changed, the value follows it only if the file still holds the old
        derivation (or nothing); a value edited by hand is kept and mentioned."""
        if old == new:
            return
        if require_present and not has_key(self.text, key):
            return
        if key in self.changes:
            return
        current = self.file_value(key)
        if not current or current == old:
            self.changes[key] = new
        else:
            self.manual.append(key)

    @staticmethod
    def origin(domain: str, port: str, what: str) -> str:
        if domain and domain != "localhost":
            return f"https://{domain}"
        return "http://localhost:8000" if what == "api" else f"http://localhost:{port}"

    def apply_derived(self, old: dict[str, str]) -> None:
        domain = self.current("DOMAIN", "localhost")
        port = self.current("FRONTEND_PORT", "3000")
        owner = self.current("OWNER_NAME", "Owner")
        email = self.current("OWNER_EMAIL")
        self.derive(
            "API_BASE_URL",
            self.origin(old["domain"], old["port"], "api"),
            self.origin(domain, port, "api"),
        )
        self.derive(
            "ALLOWED_ORIGINS",
            self.origin(old["domain"], old["port"], "origin"),
            self.origin(domain, port, "origin"),
        )
        self.derive("VITE_OWNER_NAME", old["owner"], owner, True)
        old_mail = old["email"] or "admin@example.com"
        new_mail = email or "admin@example.com"
        self.derive("VAPID_EMAIL", f"mailto:{old_mail}", f"mailto:{new_mail}", True)
        if not self.asked_tls:
            self.derive("ACME_EMAIL", old_mail, new_mail)

    # ── Run ──

    def run(self) -> dict[str, str]:
        """Ask every question and return the changes to write (not yet written)."""
        self.text, _ = read_env(self.path)
        old = {
            "domain": self.current("DOMAIN", "localhost"),
            "port": self.current("FRONTEND_PORT", "3000"),
            "owner": self.current("OWNER_NAME", "Owner"),
            "email": self.current("OWNER_EMAIL"),
        }
        self.io.info("Reviewing your settings. Press Enter to keep a value.")
        self.question_plan()
        self.question_owner()
        self.question_address()
        self.question_ai()
        self.question_email()
        self.question_voice()
        self.question_port()
        self.question_folders()
        if self.extras:
            self.question_setup_extras()
        self.apply_derived(old)
        return self.changes
