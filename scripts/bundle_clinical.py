"""Copy shipped clinical content into the app's assets (docs/ARCHITECTURE.md section 3).

`clinical/` and `clinics/` are the source of truth; `app/assets/clinical/` is generated and must
not be edited by hand. Files are copied byte for byte into one flat folder (Flutter asset folders
are not recursive). Schemas, evidence and vignettes are not shipped.

    python scripts/bundle_clinical.py          # write the assets
    python scripts/bundle_clinical.py --check  # CI: fail if the assets are out of date
    python scripts/bundle_clinical.py --approved-only  # test build for owners (S6, ADR 0009)

`--approved-only` keeps only `vet_approved` content, so a build handed to owners does not even
carry draft rules: list items that are not approved are dropped, and a file is left out when
the file itself or any other object in it is not approved. Clinic data has no review status
and ships as is. Run the plain command afterwards to restore the normal assets.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any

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


APPROVED = "vet_approved"


class _UnapprovedError(Exception):
    pass


def _approved(node: Any) -> Any:
    """[node] with unapproved list items dropped; raises when anything else is unapproved."""
    if isinstance(node, dict):
        if node.get("review_status", APPROVED) != APPROVED:
            raise _UnapprovedError
        return {key: _approved(value) for key, value in node.items()}
    if isinstance(node, list):
        kept = []
        for item in node:
            if isinstance(item, dict) and item.get("review_status", APPROVED) != APPROVED:
                continue
            kept.append(_approved(item))
        return kept
    return node


def approved_only(files: dict[str, bytes]) -> dict[str, bytes]:
    """The shipped files reduced to vet-approved content (S6)."""
    kept: dict[str, bytes] = {}
    for name, data in files.items():
        try:
            reduced = _approved(json.loads(data))
        except _UnapprovedError:
            continue
        kept[name] = (json.dumps(reduced, ensure_ascii=False, indent=2) + "\n").encode()
    return kept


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


def write(repo: Path, *, approved: bool = False) -> int:
    target = repo / TARGET
    target.mkdir(parents=True, exist_ok=True)
    want = approved_only(expected(repo)) if approved else expected(repo)
    for path in target.glob("*.json"):
        if path.name not in want:
            path.unlink()
    for name, data in want.items():
        (target / name).write_bytes(data)
    return len(want)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", type=Path, default=REPO)
    parser.add_argument("--check", action="store_true", help="only report differences")
    parser.add_argument(
        "--approved-only", action="store_true", help="ship vet-approved content only (S6)"
    )
    args = parser.parse_args(argv)
    if args.check:
        problems = differences(args.repo)
        for line in problems:
            print(f"ERROR app/assets/clinical: {line}")
        if problems:
            print("run: uv run python scripts/bundle_clinical.py")
        print("clinical assets:", "FAIL" if problems else "PASS")
        return 1 if problems else 0
    count = write(args.repo, approved=args.approved_only)
    kind = " vet-approved" if args.approved_only else ""
    print(f"wrote {count}{kind} file(s) to {TARGET.as_posix()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
