"""Workspace locations. Data and models never live inside the Git repo."""

from __future__ import annotations

import os
from pathlib import Path


def workspace_root() -> Path:
    """`PET_APP_ROOT` (set by scripts/env.ps1), else the repo's parent folder."""
    env = os.environ.get("PET_APP_ROOT")
    if env:
        return Path(env)
    return Path(__file__).resolve().parents[3]


def data_dir(*parts: str) -> Path:
    """A folder under `<root>/data`, created on demand."""
    path = workspace_root().joinpath("data", *parts)
    path.mkdir(parents=True, exist_ok=True)
    return path


def models_dir(*parts: str) -> Path:
    """A folder under `<root>/models`, created on demand."""
    path = workspace_root().joinpath("models", *parts)
    path.mkdir(parents=True, exist_ok=True)
    return path
