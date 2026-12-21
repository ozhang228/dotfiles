import os
import subprocess
from pathlib import Path
from typing import Literal

from domain.config import Package
from result import Err, Ok, Result

InstallCommand = str
CheckCommand = str
InstallStatus = Literal["installed", "already_present"]


def _already_installed(check_cmd: CheckCommand) -> bool:
    result = subprocess.run(
        check_cmd, shell=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
    )
    return result.returncode == 0


def _environment_without_setup_venv() -> dict[str, str]:
    # `uv run` puts this venv's python3 first on PATH; AUR builds such as g-ir-scanner then pick it up and fail (no distutils).
    env = {k: v for k, v in os.environ.items() if k != "VIRTUAL_ENV"}
    env["PATH"] = os.pathsep.join(
        p
        for p in env.get("PATH", "").split(os.pathsep)
        if not (Path(p).parent / "pyvenv.cfg").exists()
    )
    return env


def install_package(
    package: Package, install_cmd: InstallCommand
) -> Result[InstallStatus, str]:
    if package.check and _already_installed(package.check):
        return Ok("already_present")

    result = subprocess.run(
        install_cmd,
        shell=True,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        env=_environment_without_setup_venv(),
    )
    if result.returncode != 0:
        return Err(
            f"Installer exited with status {result.returncode}:\n{result.stdout}"
        )
    return Ok("installed")
