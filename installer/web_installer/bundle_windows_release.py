"""Put the release scripts the Windows web installer runs into bundled/release (the layout of the published release).

On Windows the web installer prepares the computer with the same scripts install.ps1 uses (lib/wsl-web.ps1 calls
install.ps1 -PrepareOnly) and copies the release into the WSL distribution, where install.sh and later upgrade.sh and
rollback.sh run. So the Windows binary carries the release folder as customers download it: install.ps1, install.sh,
VERSION and lib/ at the top, docker-compose.yml, env.example, infrastructure/, and installer/ (upgrade, rollback, the
Windows host script, the image manifest). The web installer itself (installer/web_installer) is not part of it.

The list of every file written and its SHA-256 goes into the release folder as .bundle-files.json: the program checks
each file against it when it starts and when it copies the folder to %LOCALAPPDATA%\\ErezAgent\\setup (backend/
bundled_files.py), so a file that was removed or changed after the program started is found and named.

Usage (CI, Windows leg of build-installers, after the filled image manifest is in installer/):
    python installer/web_installer/bundle_windows_release.py <repository root> <destination>
"""

from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "backend"))
import bundled_files  # noqa: E402 -- the same list format the program reads

_IGNORE = shutil.ignore_patterns("__pycache__", "*.pyc", "web_installer")

# (source relative to the repository root, destination relative to the release folder)
FILES = (
    ("installer/install.ps1", "install.ps1"),
    ("installer/install.sh", "install.sh"),
    ("installer/VERSION", "VERSION"),
    ("installer/legal-versions.json", "legal-versions.json"),
    ("installer/docker-compose.yml", "docker-compose.yml"),
    ("env.example", "env.example"),
)
FOLDERS = (
    ("installer/lib", "lib"),
    ("infrastructure", "infrastructure"),
    ("installer", "installer"),
)


def bundle(repo: Path, dest: Path) -> list[str]:
    """Write the release folder to ``dest`` (replaced when it exists). Returns the top-level names written."""
    if dest.exists():
        shutil.rmtree(dest)
    dest.mkdir(parents=True)
    for source, target in FILES:
        shutil.copyfile(repo / source, dest / target)
    for source, target in FOLDERS:
        shutil.copytree(repo / source, dest / target, ignore=_IGNORE)
    version = (dest / "VERSION").read_text(encoding="utf-8").strip()
    manifest = bundled_files.build_manifest(dest, version)
    (dest / bundled_files.MANIFEST_NAME).write_text(
        json.dumps(manifest, indent=1, sort_keys=True) + "\n", encoding="utf-8"
    )
    return sorted(
        path.name for path in dest.iterdir() if path.name != bundled_files.MANIFEST_NAME
    )


def main(argv: list[str]) -> int:
    if len(argv) != 3:
        sys.stderr.write(
            "usage: bundle_windows_release.py <repository root> <destination>\n"
        )
        return 2
    written = bundle(Path(argv[1]).resolve(), Path(argv[2]).resolve())
    sys.stdout.write("bundled: " + ", ".join(written) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
