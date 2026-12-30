"""The "upgrade in progress" marker (Python mirror of installer/lib/upgrade-marker.ps1 and upgrade-marker.sh).

The release's upgrade script writes ``<install folder>/install-state/upgrade-in-progress.json`` just before its point
of no return and removes it when the upgrade succeeded or was rolled back:

    {"schema":1,"from_version":"x","to_version":"y","started_at":"2026-11-23T10:00:00Z","step":"<name>",
     "recovery_point_id":"<id or empty>","host":"<computer name>"}

A marker that is still there means an earlier upgrade was interrupted. The web installer only reads it: it shows the
owner what happened and runs the release's own upgrade script with the owner's choice (continue or roll back), and it
refuses to install over it.
"""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any
import brand

SCHEMA = 1
FIELDS = (
    "schema",
    "from_version",
    "to_version",
    "started_at",
    "step",
    "recovery_point_id",
    "host",
)
# Before the point of no return the running services are untouched (the same names as upgrade-marker.sh/.ps1).
PRE_CHANGE_STEPS = ("preparing", "backup", "downloading", "verifying")
STEPS = PRE_CHANGE_STEPS + (
    "stopping_services",
    "migrating",
    "starting",
    "health_check",
    "diagnostics",
    "finishing",
    "rolling_back",
    "rollback_failed",
)
STEP_TEXT = {
    "preparing": "preparing",
    "backup": "taking the safety copy of your data",
    "downloading": "downloading the new version",
    "verifying": "checking the downloaded images",
    "stopping_services": "stopping the application services",
    "migrating": "updating the database",
    "starting": "starting the new version",
    "health_check": "waiting for the new version to answer",
    "diagnostics": "running the final checks",
    "finishing": "finishing",
    "rolling_back": "rolling back to the previous version",
    "rollback_failed": "rolling back (the rollback did not complete)",
}
RELATIVE_PATH = Path("install-state") / "upgrade-in-progress.json"
_SEMVER = re.compile(r"^[0-9]+\.[0-9]+\.[0-9]+$")


def path(install_dir: Path) -> Path:
    return install_dir / RELATIVE_PATH


def to_json(
    from_version: str,
    to_version: str,
    started_at: str,
    step: str,
    recovery_point_id: str = "",
    host: str = "",
) -> str:
    """One line of JSON with the fields in the contract's order (what upgrade.ps1 writes)."""
    data = {
        "schema": SCHEMA,
        "from_version": from_version,
        "to_version": to_version,
        "started_at": started_at,
        "step": step,
        "recovery_point_id": recovery_point_id,
        "host": host,
    }
    return json.dumps(data, separators=(",", ":"))


def read(install_dir: Path) -> dict[str, Any] | None:
    """The marker as a dict (with ``invalid`` False), {"invalid": True} when it cannot be read as the contract
    (schema 1, a target version and a step are required; the version before may be unknown), or None when there is
    none. One line or pretty-printed, with or without a byte order mark: the scripts write both."""
    marker_path = path(install_dir)
    if not marker_path.is_file():
        return None
    try:
        data = json.loads(marker_path.read_text(encoding="utf-8-sig"))
    except (OSError, ValueError):
        return {"invalid": True}
    if not isinstance(data, dict):
        return {"invalid": True}
    result: dict[str, Any] = {
        field: ("" if data.get(field) is None else data.get(field)) for field in FIELDS
    }
    if str(result["schema"]) != "1" or not result["to_version"] or not result["step"]:
        return {"invalid": True}
    for field in FIELDS[1:]:
        result[field] = str(result[field])
    result["schema"] = SCHEMA
    result["invalid"] = False
    return result


def step_before_change(step: str) -> bool:
    return step in PRE_CHANGE_STEPS


def can_roll_back(marker: dict[str, Any]) -> bool:
    return bool(_SEMVER.match(str(marker.get("from_version") or "")))


def summary(marker: dict[str, Any]) -> str:
    """One plain paragraph for the owner."""
    if marker.get("invalid"):
        return (
            "A file left by an earlier upgrade (install-state/upgrade-in-progress.json) exists but cannot be read, so "
            f"it is not known whether that upgrade finished. Check that {brand.name()} works. If it does, delete that file; "
            "if it does not, roll back with the release's rollback script and the version you ran before."
        )
    previous = marker["from_version"] or "unknown"
    step = STEP_TEXT.get(marker["step"], f"step '{marker['step']}'")
    text = f"An earlier upgrade from v{previous} to v{marker['to_version']} did not finish (it stopped while {step}). "
    if step_before_change(marker["step"]):
        text += f"It stopped before your running services were changed, so v{previous} should still be installed."
    else:
        text += (
            "Your installation may be part-way between the two versions: some services may be stopped. Your data is "
            "still on this computer. Finish the upgrade or roll back to the version that ran before."
        )
    if marker.get("recovery_point_id"):
        text += f" A safety recovery point was taken before the upgrade: {marker['recovery_point_id']}."
    return text
