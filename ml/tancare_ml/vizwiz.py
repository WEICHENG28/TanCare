"""VizWiz image quality issues (Chiu, Zhao, Gurari, CVPR 2020), ADR 0010.

Licence: the VizWiz site states CC BY 4.0 (vizwiz.org VQA page, checked
2026-12-10). Attribution: cite the CVPR 2020 paper. Photos were taken by
blind users; they are used only to learn generic quality flaws and are never
shipped or redistributed.

Usage (PowerShell, after scripts/env.ps1):
    uv run --project ml python -m tancare_ml.vizwiz
"""

from __future__ import annotations

import argparse
import json
import sys
import urllib.request
import zipfile
from collections.abc import Mapping
from dataclasses import dataclass
from pathlib import Path

from tancare_ml.paths import data_dir

HOST = "https://vizwiz.cs.colorado.edu/VizWiz_final"
FILES = {
    "annotations.zip": f"{HOST}/image_quality/annotations.zip",
    "train.zip": f"{HOST}/images/train.zip",
    "val.zip": f"{HOST}/images/val.zip",
}
# Five crowd workers vote per flaw; a flaw counts when at least 3 agree.
FLAWS = {"BLR": "blur", "DRK": "dark", "BRT": "bright", "FRM": "framing"}
MIN_VOTES = 3
CHUNK = 1 << 20


@dataclass(frozen=True)
class QualityLabel:
    """Quality flags of one VizWiz image (majority of five votes)."""

    image: str
    blur: bool
    dark: bool
    bright: bool
    framing: bool
    unrecognizable: bool


def parse_entry(entry: Mapping[str, object]) -> QualityLabel:
    """Turn one annotation entry into majority-vote flags."""
    flaws = entry.get("flaws", {})
    votes: Mapping[str, object] = flaws if isinstance(flaws, Mapping) else {}

    def hit(code: str) -> bool:
        value = votes.get(code, 0)
        return isinstance(value, int | float) and value >= MIN_VOTES

    unrecognizable = entry.get("unrecognizable", 0)
    return QualityLabel(
        image=str(entry["image"]),
        blur=hit("BLR"),
        dark=hit("DRK"),
        bright=hit("BRT"),
        framing=hit("FRM"),
        unrecognizable=isinstance(unrecognizable, int | float) and unrecognizable >= MIN_VOTES,
    )


def load_labels(path: Path) -> list[QualityLabel]:
    """Labels from one annotation JSON file (a list of entries)."""
    entries = json.loads(path.read_text(encoding="utf-8"))
    return [parse_entry(entry) for entry in entries]


def download(url: str, target: Path) -> None:
    """Download with resume (HTTP Range) into `target`."""
    partial = target.with_suffix(target.suffix + ".part")
    have = partial.stat().st_size if partial.exists() else 0
    headers = {"User-Agent": "tancare-ml"}
    if have:
        headers["Range"] = f"bytes={have}-"
    request = urllib.request.Request(url, headers=headers)  # noqa: S310
    with urllib.request.urlopen(request, timeout=120) as response:  # noqa: S310
        mode = "ab" if have and response.status == 206 else "wb"
        with partial.open(mode) as handle:
            while chunk := response.read(CHUNK):
                handle.write(chunk)
    partial.replace(target)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--keep-zips", action="store_true")
    args = parser.parse_args(argv)
    root = data_dir("vizwiz")
    for name, url in FILES.items():
        folder = root / name.removesuffix(".zip")
        if folder.exists():
            print(f"{name}: already extracted", file=sys.stderr)
            continue
        archive = root / name
        if not archive.exists():
            print(f"{name}: downloading", file=sys.stderr)
            download(url, archive)
        print(f"{name}: extracting", file=sys.stderr)
        with zipfile.ZipFile(archive) as bundle:
            bundle.extractall(folder)
        if not args.keep_zips:
            archive.unlink()
    print("vizwiz ready")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
