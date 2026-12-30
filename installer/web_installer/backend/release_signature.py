"""The signed release download, read the way the installer scripts read it (v4.120.0).

Each release keeps its installer archive and a manifest the founder signed under
https://downloads.erezagent.com/releases/<version>/. The manifest is an envelope

    {"manifest":<canonical JSON>,"signature":"<base64url Ed25519, 86 characters>"}

and is believed only when its signature holds under one of the release public keys this installer carries
(``RELEASE_PUBLIC_KEYS``, newest first). The archive must then have the SHA-256 the manifest lists for it.

The signature is checked with OpenSSL 3 (``openssl pkeyutl -verify -rawin``), exactly like installer/lib/self-update.sh
and self-update.ps1: the web installer carries no cryptography package. On a computer without OpenSSL 3 (a Mac ships
another library, Windows has it only with Git) the same check is done here in plain Python (``ed25519_verify``, the
verification half of RFC 8032; it handles no secret). The canonical bytes are cut out of the envelope textually and
checked as they stand, never rewritten. tools/upgrade_drill.py downloads a release through this module as well.

Two more signed documents are read the same way (``read_signed_document``): the build list of a release (image
digests and Setup programs, signed with the build key; image_signatures.py) and the list of withdrawn versions
(``withdrawn_problem``; signed with the release key, at <download address>/withdrawn.json).

The keys are the same list as RELEASE_PUBLIC_KEYS in backend/api/services/signed_release.py and in both self-update
scripts; a test keeps all four equal. Standard library only (plus the openssl program when there is one).
"""

from __future__ import annotations

import base64
import hashlib
import json
import os
import re
import shutil
import subprocess  # nosec B404 -- fixed program, argument list, no shell
import sys
import tempfile
import urllib.error
import urllib.request
from collections.abc import Callable, Mapping
from dataclasses import dataclass
from pathlib import Path

DOWNLOAD_BASE_URL = "https://downloads.erezagent.com/releases"
MANIFEST_FORMAT = "erezagent-release-manifest/1"
MAX_MANIFEST_BYTES = 64 * 1024
WITHDRAWN_FORMAT = "erezagent-release-withdrawn/1"
WITHDRAWN_URL = f"{DOWNLOAD_BASE_URL}/withdrawn.json"
# Settings of the process (never of .env) that say the release files come from somewhere other than the signed
# download; UNSIGNED_VARIABLE=1 is vendor and test use for a build that was never published.
SUPPORT_ROUTE_VARIABLES = (
    "EREZAGENT_DEPLOY_ARCHIVE",
    "EREZAGENT_DEPLOY_ARCHIVE_URL",
    "EREZAGENT_DEPLOY_TOKEN",
)
UNSIGNED_VARIABLE = "EREZAGENT_DEPLOY_UNSIGNED"

# The release public keys, newest first (the same list as signed_release.RELEASE_PUBLIC_KEYS).
RELEASE_PUBLIC_KEYS: tuple[str, ...] = (
    "-----BEGIN PUBLIC KEY-----\n"
    "MCowBQYDK2VwAyEAoi0ndegv8m9LQlVzMiCkC4W5s+5FHHksx9B0jA4Ig34=\n"
    "-----END PUBLIC KEY-----",
)

_ENVELOPE = re.compile(
    rb'\{"manifest":(\{.*\}),"signature":"([A-Za-z0-9_-]{86})"\}', re.S
)
_SHA256 = re.compile(r"^[0-9a-f]{64}$")
# Where OpenSSL 3 usually is when it is not on PATH (Git for Windows, Homebrew).
_OPENSSL_CANDIDATES = (
    r"C:\Program Files\Git\usr\bin\openssl.exe",
    r"C:\Program Files\Git\mingw64\bin\openssl.exe",
    "/opt/homebrew/bin/openssl",
    "/usr/local/opt/openssl@3/bin/openssl",
)


class SignedReleaseError(ValueError):
    """The signed release cannot be used; the message is for the person (it never asks for a token)."""


def release_folder_url(version: str) -> str:
    return f"{DOWNLOAD_BASE_URL}/{version}"


def manifest_url(version: str) -> str:
    return f"{release_folder_url(version)}/manifest.json"


def archive_name(version: str) -> str:
    return f"erezagent-deploy-{version}.zip"


def offline_hint(version: str) -> str:
    """What to do on a computer that cannot use the signed download (never a token)."""
    return (
        f"download {archive_name(version)} from {release_folder_url(version)}/ on a computer that can, copy it here "
        "and set EREZAGENT_DEPLOY_ARCHIVE to its path"
    )


def child_env() -> dict[str, str]:
    """The environment for openssl: a frozen Linux program points LD_LIBRARY_PATH at its own libraries, which the
    system's openssl must not load."""
    env = dict(os.environ)
    if getattr(sys, "frozen", False):
        original = env.pop("LD_LIBRARY_PATH_ORIG", None)
        if original:
            env["LD_LIBRARY_PATH"] = original
        else:
            env.pop("LD_LIBRARY_PATH", None)
    return env


def _openssl_version(program: str) -> str:
    try:
        done = subprocess.run(  # noqa: S603  # nosec B603 -- fixed arguments
            [program, "version"],
            capture_output=True,
            text=True,
            timeout=30,
            check=False,
            stdin=subprocess.DEVNULL,
            env=child_env(),
        )
    except (OSError, subprocess.SubprocessError):
        return ""
    return done.stdout.strip() if done.returncode == 0 else ""


def find_openssl() -> str | None:
    """An OpenSSL 3 (or later) program on this computer, or None."""
    on_path = shutil.which("openssl")
    candidates = [on_path] if on_path else []
    candidates += [c for c in _OPENSSL_CANDIDATES if Path(c).is_file()]
    for program in dict.fromkeys(candidates):
        banner = _openssl_version(program)
        match = re.match(r"^OpenSSL (\d+)\.", banner)
        if match and int(match.group(1)) >= 3:
            return program
    return None


def cut_envelope(raw: bytes) -> tuple[bytes, bytes]:
    """(canonical manifest bytes, raw signature) of an envelope, refused when it is not exactly that form."""
    match = _ENVELOPE.fullmatch(raw.strip())
    if match is None:
        raise SignedReleaseError("not a signed manifest")
    body, signature = match.group(1), match.group(2)

    def no_repeats(pairs: list[tuple[str, object]]) -> dict[str, object]:
        seen: dict[str, object] = {}
        for key, value in pairs:
            if key in seen:
                raise SignedReleaseError("a key appears twice in the manifest")
            seen[key] = value
        return seen

    def no_fractions(_value: str) -> float:
        raise SignedReleaseError("a fraction in the manifest")

    try:
        manifest = json.loads(
            body, object_pairs_hook=no_repeats, parse_float=no_fractions
        )
    except SignedReleaseError:
        raise
    except ValueError as exc:
        raise SignedReleaseError("the manifest is not JSON") from exc
    if (
        json.dumps(manifest, sort_keys=True, separators=(",", ":")).encode("ascii")
        != body
    ):
        raise SignedReleaseError("the manifest is not in its canonical form")
    return body, base64.urlsafe_b64decode(signature + b"==")


# -- Ed25519 verification in plain Python (RFC 8032, section 5.1.7; public values only) -----------------------

_P = 2**255 - 19
_L = 2**252 + 27742317777372353535851937790883648493
_D = -121665 * pow(121666, _P - 2, _P) % _P
_SQRT_M1 = pow(2, (_P - 1) // 4, _P)
_Point = tuple[int, int, int, int]


def _point_add(a: _Point, b: _Point) -> _Point:
    e = (a[1] - a[0]) * (b[1] - b[0]) % _P
    f = (a[1] + a[0]) * (b[1] + b[0]) % _P
    g = 2 * a[3] * b[3] * _D % _P
    h = 2 * a[2] * b[2] % _P
    i, j, k, m = f - e, h - g, h + g, f + e
    return (i * j % _P, k * m % _P, j * k % _P, i * m % _P)


def _point_mul(scalar: int, point: _Point) -> _Point:
    result: _Point = (0, 1, 1, 0)
    while scalar > 0:
        if scalar & 1:
            result = _point_add(result, point)
        point = _point_add(point, point)
        scalar >>= 1
    return result


def _point_equal(a: _Point, b: _Point) -> bool:
    return (a[0] * b[2] - b[0] * a[2]) % _P == 0 and (
        a[1] * b[2] - b[1] * a[2]
    ) % _P == 0


def _point_decode(data: bytes) -> _Point | None:
    if len(data) != 32:
        return None
    y = int.from_bytes(data, "little")
    sign = y >> 255
    y &= (1 << 255) - 1
    if y >= _P:
        return None
    x2 = (y * y - 1) * pow(_D * y * y + 1, _P - 2, _P) % _P
    if x2 == 0:
        if sign:
            return None
        x = 0
    else:
        x = pow(x2, (_P + 3) // 8, _P)
        if (x * x - x2) % _P != 0:
            x = x * _SQRT_M1 % _P
        if (x * x - x2) % _P != 0:
            return None
        if (x & 1) != sign:
            x = _P - x
    return (x, y, 1, x * y % _P)


_BASE_Y = 4 * pow(5, _P - 2, _P) % _P
_BASE = _point_decode(_BASE_Y.to_bytes(32, "little"))


def ed25519_verify(public_key: bytes, message: bytes, signature: bytes) -> bool:
    """True when ``signature`` (64 bytes) is the Ed25519 signature of ``message`` under ``public_key`` (32 bytes)."""
    if len(public_key) != 32 or len(signature) != 64 or _BASE is None:
        return False
    key_point = _point_decode(public_key)
    r_point = _point_decode(signature[:32])
    if key_point is None or r_point is None:
        return False
    scalar = int.from_bytes(signature[32:], "little")
    if scalar >= _L:
        return False
    digest = hashlib.sha512(signature[:32] + public_key + message).digest()
    challenge = int.from_bytes(digest, "little") % _L
    return _point_equal(
        _point_mul(scalar, _BASE),
        _point_add(r_point, _point_mul(challenge, key_point)),
    )


# The fixed start of an Ed25519 public key in its PEM form (SubjectPublicKeyInfo); the 32 key bytes follow.
_SPKI_PREFIX = bytes.fromhex("302a300506032b6570032100")


def _raw_public_key(pem: str) -> bytes | None:
    lines = [line.strip() for line in pem.strip().splitlines() if line.strip()]
    if (
        len(lines) < 3
        or lines[0] != "-----BEGIN PUBLIC KEY-----"
        or lines[-1] != "-----END PUBLIC KEY-----"
    ):
        return None
    try:
        der = base64.b64decode("".join(lines[1:-1]), validate=True)
    except ValueError:
        return None
    if len(der) != 44 or not der.startswith(_SPKI_PREFIX):
        return None
    return der[12:]


def verify(
    body: bytes,
    signature: bytes,
    openssl: str | None,
    keys: tuple[str, ...] | None = None,
) -> bool:
    """True when one of ``keys`` (the pinned release keys when not given) verifies the Ed25519 ``signature`` over
    ``body``: with ``openssl pkeyutl -rawin`` when an OpenSSL 3 program is given, otherwise in plain Python."""
    keys = RELEASE_PUBLIC_KEYS if keys is None else keys
    if openssl is None:
        return any(
            raw is not None and ed25519_verify(raw, body, signature)
            for raw in (_raw_public_key(pem) for pem in keys)
        )
    with tempfile.TemporaryDirectory(prefix="erezagent-release-") as folder:
        work = Path(folder)
        (work / "manifest.body").write_bytes(body)
        (work / "manifest.sig").write_bytes(signature)
        for index, pem in enumerate(keys):
            key = work / f"release-key-{index}.pem"
            key.write_text(pem.strip() + "\n", encoding="ascii")
            try:
                done = subprocess.run(  # noqa: S603  # nosec B603 -- fixed program and arguments
                    [
                        openssl,
                        "pkeyutl",
                        "-verify",
                        "-pubin",
                        "-inkey",
                        str(key),
                        "-rawin",
                        "-in",
                        str(work / "manifest.body"),
                        "-sigfile",
                        str(work / "manifest.sig"),
                    ],
                    capture_output=True,
                    timeout=30,
                    check=False,
                    stdin=subprocess.DEVNULL,
                    env=child_env(),
                )
            except (OSError, subprocess.SubprocessError):
                continue
            if done.returncode == 0:
                return True
    return False


def archive_source(
    raw: bytes,
    version: str,
    *,
    openssl: str | None = None,
    keys: tuple[str, ...] | None = None,
) -> tuple[str, str]:
    """(archive address, SHA-256) of the installer archive of ``version`` from a downloaded envelope. Raises
    SignedReleaseError with a message for the person."""
    url = manifest_url(version)
    if len(raw) > MAX_MANIFEST_BYTES:
        raise SignedReleaseError(
            f"the release manifest at {url} is larger than a manifest is"
        )
    try:
        body, signature = cut_envelope(raw)
    except SignedReleaseError as exc:
        raise SignedReleaseError(
            f"the release manifest at {url} is not a signed manifest ({exc})"
        ) from None
    program = openssl or find_openssl()
    if not verify(body, signature, program, keys):
        raise SignedReleaseError(
            f"the release manifest at {url} is not signed by a release key this installer trusts"
        )
    manifest = json.loads(body)
    if manifest.get("format") != MANIFEST_FORMAT or manifest.get("version") != version:
        raise SignedReleaseError(
            f"the signed release manifest at {url} is not the manifest of v{version}"
        )
    withdrawn = manifest.get("withdrawn_versions") or []
    if isinstance(withdrawn, list) and version in withdrawn:
        raise SignedReleaseError(f"v{version} was withdrawn; choose a later version")
    name = archive_name(version)
    for item in manifest.get("artifacts") or []:
        if not isinstance(item, dict) or item.get("name") != name:
            continue
        address, digest = str(item.get("url", "")), str(item.get("sha256", ""))
        if (
            address.startswith("https://")
            and not any(c.isspace() for c in address)
            and _SHA256.match(digest)
        ):
            return address, digest
    raise SignedReleaseError(
        f"the signed release manifest does not list the v{version} installer archive"
    )


# -- other signed documents: the build list and the withdrawn list -------------------------------------------


class _HttpsOnly(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):  # type: ignore[no-untyped-def]
        if not str(newurl).startswith("https://"):
            raise urllib.error.URLError("redirected to an address that is not https")
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def fetch_document(source: str, limit: int = MAX_MANIFEST_BYTES) -> bytes:
    """The bytes of a signed document: an https address, or a file on this computer. Raises OSError when it cannot
    be read (urllib.error.URLError is one) and SignedReleaseError when it is larger than a signed document is."""
    if source.startswith("https://"):
        request = urllib.request.Request(  # noqa: S310 -- https only, checked above
            source, headers={"User-Agent": "erezagent-installer"}
        )
        opener = urllib.request.build_opener(_HttpsOnly())
        with opener.open(request, timeout=60) as reply:  # noqa: S310  # nosec B310 -- https only
            raw = reply.read(limit + 1)
    else:
        with Path(source).open("rb") as handle:
            raw = handle.read(limit + 1)
    if len(raw) > limit:
        raise SignedReleaseError("larger than a signed document is")
    return bytes(raw)


def read_signed_document(
    raw: bytes,
    keys: tuple[str, ...],
    expected_format: str,
    *,
    openssl: str | None = None,
) -> dict[str, object]:
    """The document of a signed envelope, believed only when one of ``keys`` verifies its signature and it says it
    is an ``expected_format``. Raises SignedReleaseError."""
    if len(raw) > MAX_MANIFEST_BYTES:
        raise SignedReleaseError("larger than a signed document is")
    body, signature = cut_envelope(raw)
    if not verify(body, signature, openssl or find_openssl(), keys):
        raise SignedReleaseError("not signed by a key this installer trusts")
    document = json.loads(body)
    if not isinstance(document, dict) or document.get("format") != expected_format:
        raise SignedReleaseError("another kind of document")
    return document


def support_route(environ: Mapping[str, str] | None = None) -> bool:
    """True when this run was told to take the release files from somewhere other than the signed download."""
    env = os.environ if environ is None else environ
    return any(env.get(name) for name in SUPPORT_ROUTE_VARIABLES)


@dataclass(frozen=True)
class WithdrawnCheck:
    # A sentence for the person when the version must not be installed, otherwise "".
    problem: str = ""
    # A sentence for the log when the list could not be checked on a support route, otherwise "".
    warning: str = ""


def withdrawn_check(
    version: str,
    *,
    fetch: Callable[[str], bytes] | None = None,
    keys: tuple[str, ...] | None = None,
    environ: Mapping[str, str] | None = None,
    openssl: str | None = None,
) -> WithdrawnCheck:
    """Whether ``version`` may be installed. The vendor keeps a signed list of withdrawn versions at
    WITHDRAWN_URL; a version on it is never installed. A list that cannot be read or believed stops the
    installation as well (nothing has been changed at that point), except on the support routes, where it is a
    warning."""
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        return WithdrawnCheck()
    env = os.environ if environ is None else environ
    if env.get(UNSIGNED_VARIABLE) == "1":
        # Vendor and test use: a build that was never published is on no list, and nothing is downloaded for it.
        return WithdrawnCheck()
    why = ""
    listed: list[object] = []
    try:
        raw = (fetch or fetch_document)(WITHDRAWN_URL)
        document = read_signed_document(
            raw,
            RELEASE_PUBLIC_KEYS if keys is None else keys,
            WITHDRAWN_FORMAT,
            openssl=openssl,
        )
        versions = document.get("withdrawn_versions")
        if not isinstance(versions, list):
            raise SignedReleaseError("another kind of document")
        listed = versions
    except SignedReleaseError as exc:
        why = f"the document at {WITHDRAWN_URL} cannot be used: {exc}"
    except (OSError, ValueError):
        why = f"it could not be downloaded from {WITHDRAWN_URL}"
    if not why:
        if version in listed:
            return WithdrawnCheck(
                problem=f"Version {version} was withdrawn and is no longer installed. Choose a later version. "
                "Nothing was changed."
            )
        return WithdrawnCheck()
    if support_route(env):
        return WithdrawnCheck(
            warning=f"The list of withdrawn versions was not checked ({why})."
        )
    site = DOWNLOAD_BASE_URL.rsplit("/releases", 1)[0]
    return WithdrawnCheck(
        problem=f"The list of withdrawn versions could not be checked ({why}), so nothing was changed. Check that "
        f"this computer can reach {site} and try again."
    )
