"""Keep the Docker Compose project name of an installation fixed (Python mirror of installer/lib/compose-project.sh
and compose-project.ps1; same rules and words).

docker-compose.yml has no top-level ``name:``. Without COMPOSE_PROJECT_NAME, Docker Compose names the project after
the install folder (lower case, only a-z 0-9 _ -), and every volume is called ``<project>_<volume>``: a renamed or
moved folder would start with an empty database while the real data stays where it was.

- a NEW installation gets ``COMPOSE_PROJECT_NAME=erezagent``: no ErezAgent container and no ErezAgent data volumes on
  this Docker host, whatever the folder is called (a release zip unpacks into ``ErezAgent-Deploy-main``) and whether or
  not an ``.env`` from an earlier, unfinished attempt is there; a name set in the shell is kept;
- an EXISTING installation keeps the name it uses today; the key is written only when it is absent or blank, and it
  is always the name the installation already runs under: the project label of its containers, the prefix of its
  data volumes, or the folder name as Docker Compose derives it;
- when the folder name and the data disagree (the folder was renamed or moved), nothing is written: the web installer
  stops and names the exact line to add.
"""

from __future__ import annotations

import os
import re
import subprocess  # nosec B404 -- fixed docker argument lists, no shell
from collections.abc import Callable
from dataclasses import dataclass, field
from pathlib import Path
import brand

DEFAULT_NAME = "erezagent"
ENV_KEY = "COMPOSE_PROJECT_NAME"

# (arguments) -> (exit code, output lines); tests replace it.
DockerRunner = Callable[[list[str]], tuple[int, list[str]]]


def run_docker(args: list[str]) -> tuple[int, list[str]]:
    try:
        completed = subprocess.run(  # nosec B603 B607 -- fixed argument list, no shell
            ["docker", *args],
            capture_output=True,
            text=True,
            timeout=30,
            check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return 1, []
    return completed.returncode, completed.stdout.splitlines()


def normalise(name: str) -> str:
    """Docker Compose's own rule: lower case, keep only a-z 0-9 _ -, then drop leading _ and -."""
    return "".join(re.findall(r"[a-z0-9_-]", (name or "").lower())).lstrip("_-")


def env_value(env_text: str) -> str:
    """The non-blank COMPOSE_PROJECT_NAME of an .env text (the last line wins), or ""."""
    value = ""
    for match in re.finditer(rf"(?m)^{ENV_KEY}=(.*)$", env_text):
        value = re.sub(r"[\"'\s]", "", match.group(1))
    return value


def container_label(run: DockerRunner) -> str:
    """The project an existing ErezAgent container was created by, or ""."""
    for name in ("erezagent_db", "erezagent_api", "erezagent_worker"):
        code, lines = run(
            [
                "ps",
                "-a",
                "--filter",
                f"name=^{name}$",
                "--format",
                '{{.Label "com.docker.compose.project"}}',
            ]
        )
        if code == 0 and lines and lines[0].strip():
            return lines[0].strip()
    return ""


def data_projects(run: DockerRunner) -> list[str]:
    """Every project name with a set of ErezAgent data volumes (<p>_pgdata with <p>_licensedata or <p>_vaultdata)."""
    code, lines = run(["volume", "ls", "-q"])
    if code != 0:
        return []
    volumes = {line.strip() for line in lines if line.strip()}
    projects = []
    for volume in sorted(volumes):
        if volume.endswith("_pgdata"):
            project = volume[: -len("_pgdata")]
            if f"{project}_licensedata" in volumes or f"{project}_vaultdata" in volumes:
                projects.append(project)
    return projects


@dataclass
class ProjectVerdict:
    chosen: str
    problem: str = ""
    candidate: str = ""
    # True when nothing of an ErezAgent installation exists on this Docker host yet (a new installation).
    fresh: bool = False


def verdict(
    mode: str, derived: str, label: str, datasets: list[str], explicit: bool = False
) -> ProjectVerdict:
    """The decision (pure). mode is "new" (a .env is about to be written) or "existing". explicit: derived is a
    COMPOSE_PROJECT_NAME set in the shell, not the folder name."""
    derived = derived or DEFAULT_NAME
    if derived in datasets:
        return ProjectVerdict(derived)
    if not label and not datasets:
        # A new installation: nothing to stay attached to, so the folder name does not matter.
        return ProjectVerdict(derived if explicit else DEFAULT_NAME, fresh=True)
    if label and label == derived:
        return ProjectVerdict(derived)
    candidate = label or (datasets[0] if len(datasets) == 1 else "")
    if candidate:
        problem = (
            f"{brand.name()} data on this computer belongs to the Docker project '{candidate}', but this folder's name "
            f"would make Docker use '{derived}', which has no {brand.name()} data. This happens when the install folder "
            f"was renamed or moved. If '{derived}' were used, {brand.name()} would start empty (your data stays where it "
            "is, untouched)."
        )
    else:
        problem = (
            f"This computer holds {brand.name()} data under more than one Docker project name ({' '.join(datasets)}), and "
            f"none of them matches this folder ('{derived}'). Which one belongs to this installation cannot be "
            "decided automatically."
        )
    return ProjectVerdict("", problem, candidate)


def resolve(
    install_dir: Path,
    mode: str = "existing",
    *,
    runner: DockerRunner | None = None,
    shell_value: str | None = None,
) -> ProjectVerdict:
    """The project name for the installation in ``install_dir``."""
    run = runner or run_docker
    env_path = install_dir / ".env"
    try:
        from_env = (
            env_value(env_path.read_text(encoding="utf-8"))
            if env_path.is_file()
            else ""
        )
    except OSError:
        from_env = ""
    if mode != "new" and from_env:
        return ProjectVerdict(from_env)
    shell = os.environ.get(ENV_KEY, "") if shell_value is None else shell_value
    derived = shell or normalise(install_dir.name)
    return verdict(
        mode, derived, container_label(run), data_projects(run), explicit=bool(shell)
    )


def stop_lines(result: ProjectVerdict, folder_name: str) -> list[str]:
    """What the owner adds to .env to decide, when ``resolve`` could not."""
    if result.candidate:
        return [
            "Nothing was changed. To keep using your existing data, add this line to .env and start the installer "
            f"again:  {ENV_KEY}={result.candidate}",
            "To use this folder as a separate installation instead, first remove the existing one from this Docker "
            f"engine (one engine holds one {brand.name()} installation, because its containers have fixed names), then "
            f"add:  {ENV_KEY}={normalise(folder_name)}",
        ]
    return [
        f"Nothing was changed. Add the line {ENV_KEY}=<name> for this installation's data to .env, then start the "
        "installer again."
    ]


@dataclass
class ForeignInstallation:
    """ErezAgent containers or data volumes on this Docker engine that belong to a project other than the one being
    installed."""

    containers: list[str] = field(default_factory=list)
    container_projects: list[str] = field(default_factory=list)
    folders: list[str] = field(default_factory=list)
    volume_projects: list[str] = field(default_factory=list)

    @property
    def found(self) -> bool:
        return bool(self.containers or self.volume_projects)


def find_foreign_installation(
    project: str, runner: DockerRunner | None = None
) -> ForeignInstallation:
    """Another ErezAgent installation on this Docker engine (Python mirror of compose_project_find_foreign in
    compose-project.sh). The containers have fixed names (erezagent_*), so one engine holds one installation: an
    ``erezagent_*`` container whose Docker project is not ``project`` is a conflict, also a stopped one, and so are
    data volumes of another project when this project has no data and no container of its own. An installation run
    again over its own project finds nothing. A Docker that cannot be asked finds nothing."""
    run = runner or run_docker
    found = ForeignInstallation()
    if not project:
        return found
    code, lines = run(
        [
            "ps",
            "-a",
            "--filter",
            "name=^erezagent_",
            "--format",
            '{{.Names}}|{{.Label "com.docker.compose.project"}}|{{.Label "com.docker.compose.project.working_dir"}}',
        ]
    )
    own_container = False
    if code == 0:
        for line in lines:
            name, _, rest = line.strip().partition("|")
            label, _, folder = rest.partition("|")
            label, folder = label.strip(), folder.strip()
            if not name:
                continue
            if label == project:
                own_container = True
                continue
            found.containers.append(name)
            if label and label not in found.container_projects:
                found.container_projects.append(label)
            if folder and folder not in found.folders:
                found.folders.append(folder)
    held = data_projects(run)
    if not own_container and project not in held:
        found.volume_projects = [
            other
            for other in held
            if other != project and other not in found.container_projects
        ]
    return found


def foreign_lines(found: ForeignInstallation, project: str) -> list[str]:
    """The plain message for ``find_foreign_installation``'s result: what was found, why one engine cannot hold two,
    and the choices (the same words as compose-project.sh and compose-project.ps1)."""
    parts = []
    if found.containers:
        where = ""
        if found.container_projects:
            where = (
                " (Docker project "
                + ", ".join(f"'{name}'" for name in found.container_projects)
                + ")"
            )
        parts.append(f"the containers {', '.join(found.containers)}{where}")
    if found.volume_projects:
        parts.append(
            f"the {brand.name()} data of the Docker project "
            + ", ".join(f"'{name}'" for name in found.volume_projects)
        )
    folder = found.folders[0] if found.folders else ""
    folder_text = f" in the folder {folder}" if folder else ""
    return [
        f"Another {brand.name()} installation is already on this Docker engine: {' and '.join(parts)}{folder_text}.",
        f"One Docker engine holds one {brand.name()} installation, because its containers have fixed names, so this "
        f"installation (Docker project '{project}') cannot be started next to it. Nothing was changed.",
        "Choose one: (1) run the installer from the folder of the existing installation"
        + (f" ({folder})" if folder else "")
        + "; (2) remove the existing installation first: in its folder run 'docker compose down' and, only if you "
        "no longer need its data, remove its volumes ('docker volume ls' lists them); or (3) install on another "
        "computer or another Docker engine.",
    ]


def with_project_name(env_text: str, name: str, *, replace: bool = False) -> str:
    """The .env text with COMPOSE_PROJECT_NAME=<name>: appended when absent, a blank line filled in; a line with a
    value is replaced only when ``replace`` (a freshly generated .env), never in an existing installation's file."""
    if re.search(rf"(?m)^{ENV_KEY}=", env_text):
        if env_value(env_text) and not replace:
            return env_text
        return re.sub(rf"(?m)^{ENV_KEY}=.*$", lambda _m: f"{ENV_KEY}={name}", env_text)
    text = env_text if env_text.endswith("\n") or not env_text else env_text + "\n"
    return f"{text}{ENV_KEY}={name}\n"
