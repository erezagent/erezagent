"""Check of the pulled ErezAgent images on a fresh install (the same rule as installer/lib/
verify-image-signatures.sh, verify-image-signatures.ps1 and the upgrade).

1. The signed build list (v4.120.0 and later). The build server writes the digest of every image of a release into
   a build list, signs it with the build key and publishes it at <download address>/<version>/build.json. The
   public half of the build key is pinned below; this file is part of the installer the founder signs. After the
   pull every image on this computer must carry the digest the list names for it. A list that cannot be read, a
   signature that cannot be checked or an image with another digest stops the installation, with no way around it
   in the wizard. EREZAGENT_DEPLOY_BUILD_LIST names a signed build list already on this computer (checked the same
   way); EREZAGENT_DEPLOY_UNSIGNED=1 is vendor and test use for a build that was never published (a warning in the
   log). Both are settings of the process, never of .env.
2. cosign, on top, when a key is published with the release (cosign.pub):
   - a key and cosign: every image is verified; one that fails stops the installation, with no way around it;
   - a key, but cosign is not installed on this computer: nothing more is done for a release whose build list was
     checked. For a release older than 4.120.0 (no build list) the installation stops with a plain message; the
     owner can continue explicitly ("continue without the signature check"), which is a warning in the log.
   A release older than 4.120.0 without a key: nothing can be checked and a loud warning says so.
"""

from __future__ import annotations

import os
import shutil
import subprocess  # nosec B404 -- fixed argument list, no shell
from collections.abc import Callable, Mapping
from dataclasses import dataclass, field
from pathlib import Path

import release_signature

REGISTRY = "ghcr.io/erezrozenbaum"
SERVICES = (
    "api",
    "worker",
    "frontend",
    "connector_service",
    "security_service",
    "sandbox-executor",
    "doc-renderer",
)
# The data gateway image exists from this release on. An older release (a recovery onto the
# release a recovery point was made with) has no such image to verify.
DATA_GATEWAY_SERVICE = "data-gateway"
DATA_GATEWAY_FIRST_RELEASE = (4, 117, 0)
COSIGN_MISSING_CODE = "cosign-missing"
# The first release whose images are listed in a signed build list.
IMAGE_LIST_FIRST_RELEASE = (4, 120, 0)
BUILD_FORMAT = "erezagent-release-build/1"
BUILD_LIST_VARIABLE = "EREZAGENT_DEPLOY_BUILD_LIST"
# The build public keys (Ed25519), newest first: the keys a build list may be signed with. The same list as
# RELEASE_BUILD_PUBLIC_KEYS in tools/release_manifest.py and both verify-image-signatures scripts
# (`py tools/release_manifest.py build-keygen` writes all four; a test keeps them equal).
# BEGIN RELEASE_BUILD_PUBLIC_KEYS
RELEASE_BUILD_PUBLIC_KEYS: tuple[str, ...] = (
    "-----BEGIN PUBLIC KEY-----\n"
    "MCowBQYDK2VwAyEAuVQCE8yXABsKfOA5T8nQJoScyqLmBW9UbHCBW2hb1BE=\n"
    "-----END PUBLIC KEY-----",
)
# END RELEASE_BUILD_PUBLIC_KEYS


def services_of(version: str) -> tuple[str, ...]:
    """The application images of a release. A version that is not x.y.z is treated as current."""
    parts = version.split(".")
    older = (
        len(parts) == 3
        and all(part.isdigit() for part in parts)
        and tuple(int(part) for part in parts) < DATA_GATEWAY_FIRST_RELEASE
    )
    return SERVICES if older else (*SERVICES, DATA_GATEWAY_SERVICE)


@dataclass
class SignatureResult:
    ok: bool
    lines: list[str] = field(default_factory=list)
    # "cosign-missing" when the only problem is that cosign is not installed (the owner may continue explicitly).
    code: str = ""


def image_name(service: str, version: str) -> str:
    name = {"connector_service": "connector", "security_service": "security"}.get(
        service, service
    )
    return f"{REGISTRY}/erezagent-{name}:{version}"


def has_build_list(version: str) -> bool:
    """True for a release whose images are listed in a signed build list. A version that is not x.y.z is treated
    as current."""
    parts = version.split(".")
    if len(parts) != 3 or not all(part.isdigit() for part in parts):
        return True
    return tuple(int(part) for part in parts) >= IMAGE_LIST_FIRST_RELEASE


def build_list_url(version: str) -> str:
    return f"{release_signature.release_folder_url(version)}/build.json"


def repo_digests(image: str) -> list[str] | None:
    """The repository digests of an image on this computer ("<name>@sha256:..."), None when the image is not here."""
    try:
        completed = subprocess.run(  # nosec B603 B607 -- fixed argument list, no shell
            [
                "docker",
                "image",
                "inspect",
                "--format",
                "{{range .RepoDigests}}{{println .}}{{end}}",
                image,
            ],
            capture_output=True,
            text=True,
            timeout=120,
            check=False,
            stdin=subprocess.DEVNULL,
        )
    except (OSError, subprocess.SubprocessError):
        return None
    if completed.returncode != 0:
        return None
    return [line.strip() for line in completed.stdout.splitlines() if line.strip()]


def check_build_list(
    version: str,
    *,
    services: tuple[str, ...] | None = None,
    fetch: Callable[[str], bytes] | None = None,
    inspect: Callable[[str], list[str] | None] | None = None,
    keys: tuple[str, ...] | None = None,
    environ: Mapping[str, str] | None = None,
) -> SignatureResult:
    """Every image of ``version`` on this computer carries the digest the signed build list names for it."""
    env = os.environ if environ is None else environ
    if env.get(release_signature.UNSIGNED_VARIABLE) == "1":
        return SignatureResult(
            True,
            [
                f"WARNING: The images were NOT checked against the signed build list of v{version}: "
                f"{release_signature.UNSIGNED_VARIABLE}=1 is set (vendor and test use, for a build that was not "
                "published)."
            ],
        )
    folder = release_signature.release_folder_url(version)
    pinned = RELEASE_BUILD_PUBLIC_KEYS if keys is None else keys
    if not pinned:
        return SignatureResult(
            False,
            [
                f"ERROR: The images of v{version} cannot be checked: this installer carries no build key. Download "
                f"the installer of v{version} again from {folder}/ and start it."
            ],
        )
    source = env.get(BUILD_LIST_VARIABLE) or build_list_url(version)
    why = ""
    listed: set[str] = set()
    try:
        document = release_signature.read_signed_document(
            (fetch or release_signature.fetch_document)(source), pinned, BUILD_FORMAT
        )
        images = document.get("images")
        if document.get("version") != version or not isinstance(images, list):
            raise release_signature.SignedReleaseError(
                f"not the build list of v{version}"
            )
        listed = {str(line) for line in images}
    except release_signature.SignedReleaseError as exc:
        why = f"the document at {source} cannot be used: {exc}"
    except (OSError, ValueError):
        why = f"it could not be read from {source}"
    if why:
        site = release_signature.DOWNLOAD_BASE_URL.rsplit("/releases", 1)[0]
        return SignatureResult(
            False,
            [
                f"ERROR: The signed build list of v{version} could not be used ({why}), so the images were not "
                f"checked and nothing was started. Check that this computer can reach {site} and choose Retry. On "
                f"a computer without access, download build.json from {folder}/ on a computer that has it, copy it "
                f"here, set {BUILD_LIST_VARIABLE} to its path and start the installer again."
            ],
        )
    look = inspect or repo_digests
    lines: list[str] = [
        f"Checking the images against the signed build list of v{version}..."
    ]
    checked = 0
    for service in services or services_of(version):
        image = image_name(service, version)
        repo = image.rsplit(":", 1)[0]
        digests = look(image)
        if digests is None:
            # Not downloaded on this computer (a service this installation does not run): nothing starts from it.
            continue
        matches = any(
            digest.startswith(f"{repo}@sha256:")
            and f"{image}@{digest.split('@', 1)[1]}" in listed
            for digest in digests
        )
        if not matches:
            lines.append(
                f"ERROR: {image} does not match the signed build list. The image on this computer is not the one "
                f"that was built for v{version}; it may have been replaced. The installation stopped and nothing "
                "was started. Ask your provider."
            )
            return SignatureResult(False, lines)
        lines.append(f"Matches the build list: {image}")
        checked += 1
    if checked == 0:
        lines.append(
            f"ERROR: No image of v{version} was found on this computer, so nothing could be checked."
        )
        return SignatureResult(False, lines)
    return SignatureResult(True, lines)


def cosign_verify(public_key: Path, image: str) -> bool:
    completed = subprocess.run(  # nosec B603 B607 -- fixed argument list, no shell
        ["cosign", "verify", "--key", str(public_key), image],
        capture_output=True,
        timeout=300,
        check=False,
    )
    return completed.returncode == 0


def verify(
    version: str,
    public_key: Path,
    *,
    allow_unverified: bool = False,
    which: Callable[[str], str | None] | None = None,
    verifier: Callable[[Path, str], bool] | None = None,
    build_list: Callable[[str], SignatureResult] | None = None,
) -> SignatureResult:
    find = which or shutil.which
    check = verifier or cosign_verify
    lines: list[str] = []
    listed = has_build_list(version)
    if listed:
        result = (build_list or check_build_list)(version)
        if not result.ok:
            return result
        lines += result.lines
    if not public_key.is_file():
        if not listed:
            lines.append(
                f"WARNING: The images were NOT verified: v{version} was published before releases carried a "
                "signed build list, so its images are trusted only because they come over HTTPS from "
                "ghcr.io/erezrozenbaum."
            )
        return SignatureResult(True, lines)
    if find("cosign") is None:
        if allow_unverified or listed:
            if not listed:
                lines.append(
                    "WARNING: Image signatures were NOT verified: cosign is not installed, and you chose to "
                    "continue without the signature check."
                )
            return SignatureResult(True, lines)
        return SignatureResult(
            False,
            [
                "ERROR: The image signatures cannot be checked because cosign is not installed on this computer. "
                "Install cosign (https://docs.sigstore.dev/cosign/installation/) and select Retry, or choose "
                "'Continue without the signature check'."
            ],
            COSIGN_MISSING_CODE,
        )
    for service in services_of(version):
        image = image_name(service, version)
        if not check(public_key, image):
            lines.append(
                f"ERROR: The signature of {image} could not be verified. The installation stopped: do not use an "
                "image whose signature does not match. Ask your provider."
            )
            return SignatureResult(False, lines)
        lines.append(f"Signature OK: {image}")
    return SignatureResult(True, lines)
