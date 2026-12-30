"""ErezAgent Web Installer — FastAPI backend.

Starts on http://127.0.0.1:7373 (or the next free port up to 7380), serves the React wizard as static files,
and opens the user's browser automatically on launch.

Quit: the wizard's Quit button (POST /api/wizard/quit) stops this program and frees
its port -- the Windows build has no console window to close. It is refused while an
installation, upgrade or recovery is running, so none is cut off half-way.
Log: every run writes a log (installer_log.py); GET /api/wizard/log names the file.

Session token: every run makes a random token. The address the browser is sent to carries it after the "#" (which a
browser never sends to a server), the page keeps it for the tab and sends it as the X-Installer-Token header on every
request to /api/, and a request without it is refused, so another program or user on this computer cannot drive the
installer. The page itself (static files) needs no token.

Two switches exist for the release pipeline's smoke test (smoke_binary.py) and are inert otherwise:
EREZAGENT_INSTALLER_NO_BROWSER=1 does not open a browser, and EREZAGENT_INSTALLER_ADDRESS_FILE=<path> writes the
port, address and token of the run to that file (readable by its owner only). The Windows installer starts this
program inside WSL with both, and with EREZAGENT_INSTALLER_PORT=<port>: the one port to listen on (one that is free on
Windows too, so the browser on Windows reaches it at localhost) and EREZAGENT_INSTALLER_INSTALL_DIR (wsl_route.py).
"""

from __future__ import annotations

import asyncio
import hmac
import json
import os
import secrets
import socket
import sys
import threading
import time
import webbrowser
from pathlib import Path

import bundled_files
import installer_log
import recover_mode
import upgrade_mode
import uvicorn
import windows_console
import wizard
import wsl_route
from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import FileResponse, PlainTextResponse
from fastapi.staticfiles import StaticFiles
from recover_mode import router as recover_router
from starlette.types import ASGIApp, Receive, Scope, Send
from upgrade_mode import router as upgrade_router
from wizard import router as wizard_router
import brand

# Resolve static dir — works both in dev and in a PyInstaller bundle
if getattr(sys, "frozen", False):
    BASE_DIR = Path(sys._MEIPASS)  # type: ignore[attr-defined]
else:
    BASE_DIR = Path(__file__).parent

# When frozen by PyInstaller (Windows .exe without console), sys.stdout/stderr are None.
# Uvicorn's DefaultFormatter checks stream.isatty() and crashes before the app starts, so its own
# formatter is not used; its messages go to the installer log instead (installer_log.LogHandler),
# which is where a failed start or an unexpected error can be read.
_UVICORN_LOG_CONFIG = {
    "version": 1,
    "disable_existing_loggers": False,
    "formatters": {
        "default": {"format": "%(levelname)s %(name)s: %(message)s"},
    },
    "handlers": {
        "installer_log": {
            "class": "installer_log.LogHandler",
            "formatter": "default",
        },
    },
    "loggers": {
        "uvicorn": {
            "handlers": ["installer_log"],
            "level": "INFO",
            "propagate": False,
        },
        "uvicorn.error": {
            "handlers": ["installer_log"],
            "level": "INFO",
            "propagate": False,
        },
        "uvicorn.access": {
            "handlers": ["installer_log"],
            "level": "WARNING",
            "propagate": False,
        },
    },
}

STATIC_DIR = BASE_DIR / "static"

INSTALLER_PORT = 7373
# The installer listens on the first free port of this range: another program, or an installer that is
# still open, may already hold 7373.
PORT_RANGE = range(INSTALLER_PORT, INSTALLER_PORT + 8)
# The port the running installer chose (set before the server starts).
_active_port = INSTALLER_PORT
_STATE_CHANGING_METHODS = {"POST", "PUT", "PATCH", "DELETE"}
# The random token of this run (set by main() before the server starts). Empty only when the app is served without
# main() (development behind the Vite proxy, the tests), and then no token is asked for.
_run_token = ""
TOKEN_HEADER = "x-installer-token"
NO_BROWSER_ENV = "EREZAGENT_INSTALLER_NO_BROWSER"
ADDRESS_FILE_ENV = "EREZAGENT_INSTALLER_ADDRESS_FILE"
PORT_ENV = "EREZAGENT_INSTALLER_PORT"


def ports_to_try(env: dict[str, str] | None = None) -> range:
    """The ports to listen on: EREZAGENT_INSTALLER_PORT alone when it names one (the Windows installer chose it),
    otherwise the usual range."""
    value = (os.environ if env is None else env).get(PORT_ENV, "").strip()
    if value.isdigit() and 1024 <= int(value) <= 65535:
        return range(int(value), int(value) + 1)
    return PORT_RANGE


class LocalOnlyMiddleware:
    """Serve the wizard only to the browser tab that opened it.

    The wizard writes files into a folder of the operator's choosing, so a page on
    another site must not be able to drive it. A request is refused when
      - its Host header is not the wizard's own address (127.0.0.1 or localhost on the
        wizard's port), which also stops a DNS-rebinding page from reaching it by a
        name that resolves to the loopback address; or
      - it changes state and carries an Origin header (or a Sec-Fetch-Site of
        cross-site) that is not the wizard's own origin; or
      - it is for /api/ and does not carry this run's token in the X-Installer-Token header
        (a WebSocket cannot send it and is refused).
    Static files (the page itself) are served without the token.
    """

    def __init__(self, app: ASGIApp, port: int | None = None) -> None:
        self.app = app
        # Without a port the one the running installer chose is used, read when the first request arrives.
        self.port = port
        self._hosts: tuple[int, set[str], set[str]] | None = None

    def _allowed(self) -> tuple[set[str], set[str]]:
        port = self.port if self.port is not None else _active_port
        if self._hosts is None or self._hosts[0] != port:
            self._hosts = (
                port,
                {f"127.0.0.1:{port}", f"localhost:{port}"},
                {f"http://127.0.0.1:{port}", f"http://localhost:{port}"},
            )
        return self._hosts[1], self._hosts[2]

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] not in ("http", "websocket"):
            await self.app(scope, receive, send)
            return
        headers = {
            key.decode("latin-1").lower(): value.decode("latin-1")
            for key, value in scope.get("headers", [])
        }
        refusal: PlainTextResponse | None = None
        hosts, origins = self._allowed()
        if headers.get("host", "").strip().lower() not in hosts:
            refusal = PlainTextResponse("Unexpected Host header.", status_code=400)
        elif scope["type"] == "websocket" or (
            scope.get("method", "GET") in _STATE_CHANGING_METHODS
        ):
            origin = headers.get("origin")
            if origin is not None and origin.strip().lower() not in origins:
                refusal = PlainTextResponse(
                    "Cross-origin request refused.", status_code=403
                )
            elif headers.get("sec-fetch-site", "").lower() == "cross-site":
                refusal = PlainTextResponse(
                    "Cross-site request refused.", status_code=403
                )
        if (
            refusal is None
            and _run_token
            and str(scope.get("path", "")).startswith("/api/")
            and not hmac.compare_digest(
                headers.get(TOKEN_HEADER, "").encode("utf-8"),
                _run_token.encode("utf-8"),
            )
        ):
            refusal = PlainTextResponse(
                "The installer session token is missing or wrong. Open the installer from the address it opened.",
                status_code=401,
            )
        if refusal is None:
            await self.app(scope, receive, send)
        elif scope["type"] == "http":
            await refusal(scope, receive, send)
        else:
            await send({"type": "websocket.close", "code": 1008})


app = FastAPI(title=f"{brand.name()} Installer", docs_url=None, redoc_url=None)
app.add_middleware(LocalOnlyMiddleware)
app.include_router(wizard_router, prefix="/api/wizard")
app.include_router(upgrade_router, prefix="/api/wizard")
app.include_router(recover_router, prefix="/api/wizard")
app.include_router(wsl_route.router, prefix="/api/wizard")


def _work_in_progress() -> str:
    """What is running right now that quitting would cut off, or ""."""
    if wizard.launch_active():
        return "the installation"
    upgrade_run = getattr(upgrade_mode, "_ACTIVE", None)
    if upgrade_run is not None and not upgrade_run.finished:
        return "the upgrade"
    recover_run = getattr(recover_mode, "_ACTIVE", None)
    if recover_run is not None and not recover_run.finished:
        return "the recovery"
    return wsl_route.busy()


def _schedule_exit(server: object) -> None:
    """After the Quit answer has been sent: uvicorn finishes the request, then stops and releases the port."""
    asyncio.get_running_loop().call_later(0.5, setattr, server, "should_exit", True)


@app.get("/api/wizard/installer-health")
async def installer_health() -> dict[str, object]:
    """The installer itself is up and carries what it needs (the release pipeline's smoke test reads this)."""
    return {
        "status": "ok",
        "frozen": bool(getattr(sys, "frozen", False)),
        "static": (STATIC_DIR / "index.html").is_file(),
        "bundled_compose": wizard.BUNDLED_COMPOSE_PATH.is_file(),
        "bundled_infrastructure": wizard.BUNDLED_INFRASTRUCTURE_PATH.is_dir(),
        # The Windows build also carries the release scripts and the installer that runs inside WSL (wsl_route.py).
        "windows": sys.platform == "win32",
        "bundled_release": (
            wsl_route.BUNDLED_RELEASE / "lib" / "wsl-web.ps1"
        ).is_file(),
        "bundled_linux": wsl_route.bundled_linux_installer() is not None,
        # The start-up check of the Windows program: every bundled release file there, unchanged, and copied to the
        # folder that outlives the program (bundled_files.py). Not run from the source folder or on other systems.
        "release_check": bundled_files.check_now(),
        "port": _active_port,
    }


@app.get("/api/wizard/log")
async def log_location() -> dict[str, str]:
    """Where this run's log file is (secrets are never written to it)."""
    return {"path": str(installer_log.current_path())}


@app.post("/api/wizard/quit")
async def quit_installer(request: Request) -> dict[str, object]:
    """Stop the installer and free its port. Refused while work is running."""
    busy = _work_in_progress()
    if busy:
        raise HTTPException(
            status_code=409,
            detail=f"The installer cannot be closed while {busy} is running. Wait until it has finished.",
        )
    installer_log.write("The installer was closed with the Quit button.")
    wsl_route.stop_linux_installer()
    server = getattr(request.app.state, "server", None)
    if server is not None:
        _schedule_exit(server)
    return {"stopping": server is not None, "log": str(installer_log.current_path())}


if STATIC_DIR.exists():
    assets = STATIC_DIR / "assets"
    if assets.exists():
        app.mount("/assets", StaticFiles(directory=str(assets)), name="assets")


@app.get("/favicon.ico", include_in_schema=False)
async def favicon() -> FileResponse:
    ico = STATIC_DIR / "favicon.ico"
    if ico.exists():
        return FileResponse(str(ico))
    return FileResponse(str(STATIC_DIR / "index.html"))


@app.get("/{path:path}", include_in_schema=False)
async def spa_fallback(path: str) -> FileResponse:
    index = STATIC_DIR / "index.html"
    if index.exists():
        return FileResponse(str(index))
    # Dev mode: no static build yet
    return FileResponse(str(Path(__file__).parent / "dev_placeholder.html"))


def _address(port: int) -> str:
    """The address the browser opens: the wizard's own origin, with the session token after the "#"."""
    return f"http://localhost:{port}/#token={_run_token}"


def _open_browser(port: int) -> None:
    time.sleep(1.5)
    webbrowser.open(_address(port))


def _write_address_file(path: str, port: int) -> None:
    """Hand the address and token of this run to a program that started it (the smoke test); owner only."""
    descriptor = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(descriptor, "w", encoding="utf-8") as handle:
        json.dump({"port": port, "url": _address(port), "token": _run_token}, handle)


def _bind(port: int) -> socket.socket | None:
    """A listening socket on the loopback address, or None when the port is taken.

    The socket is opened here, not by the server, so a port that is already in use is known before the browser is
    opened. On Windows the address is not marked as reusable: that would let a second program share the port."""
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    try:
        if sys.platform != "win32":
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        sock.bind(("127.0.0.1", port))
        sock.listen(128)
    except OSError:
        sock.close()
        return None
    return sock


def _tell_the_person(message: str) -> None:
    """The installer cannot start: say so where a person looks (a message box on Windows, the terminal
    elsewhere) as well as in the log; the Windows build has no console."""
    installer_log.write(f"ERROR: {message}")
    if sys.platform == "win32":
        try:
            import ctypes

            ctypes.windll.user32.MessageBoxW(
                0, message, f"{brand.name()} installer", 0x10
            )  # type: ignore[attr-defined]
        except (AttributeError, OSError):
            pass
    elif sys.stderr is not None:
        sys.stderr.write(message + "\n")


def main() -> None:
    global _active_port, _run_token
    windows_console.hide_child_consoles()
    _run_token = secrets.token_urlsafe(32)
    sock: socket.socket | None = None
    ports = ports_to_try()
    for candidate in ports:
        sock = _bind(candidate)
        if sock is not None:
            _active_port = candidate
            break
        installer_log.write(f"Port {candidate} is in use.")
    if sock is None:
        last = ports[-1]
        _tell_the_person(
            f"{brand.name()} installer could not start: ports {ports[0]} to {last} on this computer are all in use. "
            "Close the other installer window or program that uses them, then start the installer again. "
            f"The log is {installer_log.current_path()}."
        )
        return
    installer_log.write(
        f"{brand.name()} installer started on http://127.0.0.1:{_active_port}."
    )
    # Windows: check what the program carries and copy the release scripts to a folder that outlives its temporary
    # folder, now, while they are certainly there (never stops the start; the outcome is logged and shown on the page).
    bundled_files.prepare_at_start()
    server = uvicorn.Server(uvicorn.Config(app, log_config=_UVICORN_LOG_CONFIG))
    app.state.server = server
    address_file = os.environ.get(ADDRESS_FILE_ENV, "")
    if address_file:
        _write_address_file(address_file, _active_port)
    if os.environ.get(NO_BROWSER_ENV, "") != "1":
        if sys.stdout is not None:
            print(
                f"{brand.name()} installer is running. If your browser does not open, open this address: "
                f"{_address(_active_port)}",
                flush=True,
            )
        t = threading.Thread(target=_open_browser, args=(_active_port,), daemon=True)
        t.start()
    server.run(sockets=[sock])
    installer_log.write(f"{brand.name()} installer stopped.")


if __name__ == "__main__":
    main()
