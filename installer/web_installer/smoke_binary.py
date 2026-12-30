#!/usr/bin/env python3
"""Start a built web installer headless, call its health API, then stop it.

The release pipeline runs this on each runner right after it builds that runner's binary (a binary only runs on the
kind of computer it was built on), so a binary that does not start, does not carry its page or its bundled files, or
does not answer on its local address fails the build instead of reaching a customer.

    python smoke_binary.py <binary or command ...>

The program is started with EREZAGENT_INSTALLER_NO_BROWSER=1 (no browser) and EREZAGENT_INSTALLER_ADDRESS_FILE (the
port, address and session token of the run are written there). The checks:
  - the address file appears (the program started and bound a port in 7373 to 7380);
  - the page is served without a token;
  - /api/ without the session token, or with a wrong one, is refused with 401;
  - /api/wizard/installer-health with the token says status ok and that the page and the bundled compose file and
    infrastructure folder are present;
  - the Windows program also: its start-up check found every bundled release file as the build recorded it and
    copied them to the setup folder (LOCALAPPDATA points into the smoke test's own folder); a script removed from
    the program's temporary folder after the start is still served from that copy; and when the copy loses it too,
    the check names the cause (files_removed) and the installer log holds the paths support needs;
  - the wizard's Quit stops the program and frees the port.
Standard library only: it runs on the bare runner, before anything is installed.
"""

from __future__ import annotations

import json
import os
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from pathlib import Path

STARTUP_SECONDS = 90
STOP_SECONDS = 20
TOKEN_HEADER = "X-Installer-Token"


class SmokeFailure(Exception):
    """A check of the smoke test did not pass; the message says which."""


def _request(
    url: str, token: str | None = None, method: str = "GET", timeout: float = 10
) -> tuple[int, bytes]:
    request = urllib.request.Request(url, method=method)  # noqa: S310 -- local address
    if token is not None:
        request.add_header(TOKEN_HEADER, token)
    if method == "POST":
        request.add_header("Origin", url.split("/api/", 1)[0])
        request.data = b""
    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:  # noqa: S310  # nosec B310 -- loopback
            return response.status, response.read()
    except urllib.error.HTTPError as error:
        return error.code, error.read()


def _wait_for_address(
    process: subprocess.Popen[bytes], path: Path
) -> dict[str, object]:
    deadline = time.monotonic() + STARTUP_SECONDS
    while time.monotonic() < deadline:
        if process.poll() is not None:
            raise SmokeFailure(
                f"the installer exited with code {process.returncode} before it was ready"
            )
        try:
            text = path.read_text(encoding="utf-8")
        except OSError:
            text = ""
        if text.strip():
            try:
                return dict(json.loads(text))
            except ValueError:
                pass
        time.sleep(0.5)
    raise SmokeFailure(f"the installer did not start within {STARTUP_SECONDS} seconds")


def _wait_for_health(origin: str, token: str) -> dict[str, object]:
    deadline = time.monotonic() + STARTUP_SECONDS
    last = "no answer"
    while time.monotonic() < deadline:
        try:
            status, body = _request(f"{origin}/api/wizard/installer-health", token)
            if status == 200:
                return dict(json.loads(body))
            last = f"HTTP {status}"
        except (OSError, ValueError) as error:
            last = str(error)
        time.sleep(1)
    raise SmokeFailure(f"the health API did not answer in time ({last})")


def _stop(process: subprocess.Popen[bytes], origin: str, token: str) -> bool:
    """Ask the wizard to quit; True when the program ended by itself."""
    try:
        _request(f"{origin}/api/wizard/quit", token, "POST")
    except OSError:
        pass
    try:
        process.wait(timeout=STOP_SECONDS)
        return True
    except subprocess.TimeoutExpired:
        return False


def _check_windows_copy(
    origin: str, token: str, health: dict[str, object]
) -> list[str]:
    """The start-up check of the Windows program, and what happens when a script disappears afterwards."""
    passed: list[str] = []
    check = health.get("release_check")
    if not isinstance(check, dict) or check.get("ok") is not True:
        raise SmokeFailure(
            f"the start-up check of the bundled files did not pass: {check}"
        )
    if check.get("list_recorded") is not True:
        raise SmokeFailure("the Windows installer carries no list of its bundled files")
    bundled, staged = Path(str(check["bundled"])), Path(str(check["staged"]))
    passed.append("the start-up check found every bundled file and copied them")

    (bundled / "release" / "lib" / "wsl-web.ps1").unlink()
    again = _wait_for_health(origin, token).get("release_check")
    if not isinstance(again, dict) or again.get("ok") is not True:
        raise SmokeFailure(
            f"a script removed from the temporary folder after the start broke the installer: {again}"
        )
    passed.append("a script removed after the start is served from the copy")

    (staged / "lib" / "wsl-web.ps1").unlink()
    lost = _wait_for_health(origin, token).get("release_check")
    if not isinstance(lost, dict) or lost.get("cause") != "files_removed":
        raise SmokeFailure(f"a script lost from both places was not named: {lost}")
    status, body = _request(f"{origin}/api/wizard/log", token)
    log_text = ""
    if status == 200:
        try:
            log_text = Path(str(json.loads(body)["path"])).read_text(encoding="utf-8")
        except (OSError, ValueError, KeyError):
            log_text = ""
    for fact in (
        "meipass:",
        "executable:",
        "temp:",
        "elevated:",
        "listing_release_lib:",
    ):
        if fact not in log_text:
            raise SmokeFailure(
                f"the installer log does not say {fact!r} about the missing script"
            )
    passed.append("a script lost from both places is named, and the log has the facts")
    return passed


def run(command: list[str]) -> list[str]:
    """Run every check against ``command`` (a program and its arguments). Returns what passed; raises SmokeFailure."""
    passed: list[str] = []
    with tempfile.TemporaryDirectory(prefix="erezagent-smoke-") as folder:
        address_file = Path(folder) / "address.json"
        env = dict(os.environ)
        env["EREZAGENT_INSTALLER_NO_BROWSER"] = "1"
        env["EREZAGENT_INSTALLER_ADDRESS_FILE"] = str(address_file)
        # The Windows program copies its release scripts to LOCALAPPDATA and writes its log there: keep both in this
        # run's own folder.
        env["LOCALAPPDATA"] = str(Path(folder) / "LocalAppData")
        process = subprocess.Popen(  # noqa: S603  # nosec B603 -- the binary the build just made
            command,
            env=env,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        stopped = False
        try:
            address = _wait_for_address(process, address_file)
            port = int(str(address["port"]))
            token = str(address["token"])
            origin = f"http://127.0.0.1:{port}"
            if not 7373 <= port <= 7380 or len(token) < 32:
                raise SmokeFailure(f"unexpected port {port} or a short token")
            passed.append(f"started on port {port}")

            status, body = _request(origin + "/")
            if status != 200 or b'id="root"' not in body:
                raise SmokeFailure(
                    f"the page is not served without a token (HTTP {status})"
                )
            passed.append("the page is served without a token")

            for label, sent in (
                ("no token", None),
                ("a wrong token", "x" * len(token)),
            ):
                status, _ = _request(f"{origin}/api/wizard/installer-health", sent)
                if status != 401:
                    raise SmokeFailure(
                        f"/api/ with {label} answered HTTP {status}, not 401"
                    )
            passed.append("/api/ without the session token is refused")

            health = _wait_for_health(origin, token)
            for key in ("static", "bundled_compose", "bundled_infrastructure"):
                if health.get(key) is not True:
                    raise SmokeFailure(
                        f"the installer is missing what it carries: {key} ({health})"
                    )
            # The built Windows program carries them; a run from the source folder does not.
            if health.get("windows") is True and health.get("frozen") is True:
                for key in ("bundled_release", "bundled_linux"):
                    if health.get(key) is not True:
                        raise SmokeFailure(
                            f"the Windows installer is missing what it carries for WSL: {key} ({health})"
                        )
            if health.get("status") != "ok":
                raise SmokeFailure(f"the health API did not say ok: {health}")
            passed.append("the health API answers and the bundled files are present")
            if health.get("windows") is True and health.get("frozen") is True:
                passed.extend(_check_windows_copy(origin, token, health))

            stopped = _stop(process, origin, token)
            if not stopped:
                raise SmokeFailure(
                    f"the installer did not stop within {STOP_SECONDS} seconds of Quit"
                )
            passed.append("Quit stops the installer")
        finally:
            if process.poll() is None:
                process.kill()
                process.wait(timeout=STOP_SECONDS)
    return passed


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        sys.stderr.write("usage: smoke_binary.py <binary or command ...>\n")
        return 2
    command = argv[1:]
    if len(command) == 1:
        command[0] = str(Path(command[0]).resolve())
    try:
        passed = run(command)
    except SmokeFailure as failure:
        sys.stderr.write(f"SMOKE TEST FAILED: {failure}\n")
        return 1
    for line in passed:
        sys.stdout.write(f"ok: {line}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
