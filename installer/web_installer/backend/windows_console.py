"""Child programs of the installer start without a console window on Windows.

The Windows build of the installer has no console of its own. Each program it starts (docker, powershell, icacls,
the upgrade script) would otherwise flash a console window of its own. ``hide_child_consoles`` adds the
``CREATE_NO_WINDOW`` creation flag to every process the installer starts, in every module, by wrapping
``subprocess.Popen`` once at start-up. The output of these programs is always read through pipes or a file, never
from a window, so nothing is lost. Other platforms are not touched.
"""

from __future__ import annotations

import subprocess
import sys

CREATE_NO_WINDOW = 0x08000000

_applied = False


def hide_child_consoles() -> bool:
    """Wrap ``subprocess.Popen`` so children start without a console window. True when applied (Windows only,
    once)."""
    global _applied
    if sys.platform != "win32" or _applied:
        return False
    original = subprocess.Popen.__init__

    def init(self, *args, **kwargs):  # type: ignore[no-untyped-def]
        kwargs["creationflags"] = kwargs.get("creationflags", 0) | CREATE_NO_WINDOW
        original(self, *args, **kwargs)

    subprocess.Popen.__init__ = init  # type: ignore[method-assign]
    _applied = True
    return True
