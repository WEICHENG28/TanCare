"""Copy shipped clinical content into the app's assets (docs/ARCHITECTURE.md section 3).

`clinical/` and `clinics/` are the source of truth; `app/assets/clinical/` is generated and must
not be edited by hand. Files are copied byte for byte into one flat folder (Flutter asset folders
are not recursive). Schemas, evidence and vignettes are not shipped.

    python scripts/bundle_clinical.py          # write the assets
    python scripts/bundle_clinical.py --check  # CI: fail if the assets are out of date
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
SHIPPED = ("clinical/species", "clinical/rules", "clinics")
TARGET = Path("app/assets/clinical")


def expected(repo: Path) -> dict[str, bytes]:
    files: dict[str, bytes] = {}
    for folder in SHIPPED:
        for path in sorted((repo / folder).glob("*.json")):
            if path.name in files:
                msg = f"two shipped clinical files are both named {path.name}"
                raise ValueError(msg)
            files[path.name] = path.read_bytes()
    return files


def differences(repo: Path) -> list[str]:
    want = expected(repo)
    target = repo / TARGET
    have = {p.name: p.read_bytes() for p in target.glob("*.json")} if target.exists() else {}
    problems = [f"missing {name}" for name in sorted(want.keys() - have.keys())]
    problems += [
        f"stale {name}" for name in sorted(want.keys() & have.keys()) if want[name] != have[name]
    ]
    problems += [f"unexpected {name}" for name in sorted(have.keys() - want.keys())]
    return problems


def write(repo: Path) -> None:
    target = repo / TARGET
    target.mkdir(parents=True, exist_ok=True)
    want = expected(repo)
    for path in target.glob("*.json"):
        if path.name not in want:
            path.unlink()
    for name, data in want.items():
        (target / name).write_bytes(data)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", type=Path, default=REPO)
    parser.add_argument("--check", action="store_true", help="only report differences")
    args = parser.parse_args(argv)
    if args.check:
        problems = differences(args.repo)
        for line in problems:
            print(f"ERROR app/assets/clinical: {line}")
        if problems:
            print("run: uv run python scripts/bundle_clinical.py")
        print("clinical assets:", "FAIL" if problems else "PASS")
        return 1 if problems else 0
    write(args.repo)
    print(f"wrote {len(expected(args.repo))} file(s) to {TARGET.as_posix()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
