"""Check the bundled clinic list (PRD F0.6, DATA_MODEL Clinic).

Every clinic must have a public source and a verification date (F0.6 AC1). Checks:

- each `clinics/*.clinics.json` file matches `clinics/schema/clinics.schema.json`;
- clinic ids are unique across files;
- every opening span ends after it starts;
- verification dates are not in the future and not after the file's `updated_at`.

    uv run python scripts/check_clinics.py
"""

from __future__ import annotations

import argparse
import datetime as dt
import json
import sys
from pathlib import Path
from typing import Any

from jsonschema import Draft202012Validator, FormatChecker

REPO = Path(__file__).resolve().parents[1]


def check(repo: Path, today: dt.date) -> tuple[list[str], int]:
    """Return the problems found and the number of clinics checked."""
    schema = json.loads((repo / "clinics" / "schema" / "clinics.schema.json").read_text("utf-8"))
    validator = Draft202012Validator(schema, format_checker=FormatChecker())
    problems: list[str] = []
    seen: dict[str, str] = {}
    count = 0
    files = sorted((repo / "clinics").glob("*.clinics.json"))
    if not files:
        problems.append("clinics: no *.clinics.json file")
    for path in files:
        name = path.relative_to(repo).as_posix()
        try:
            data = json.loads(path.read_text("utf-8"))
        except json.JSONDecodeError as error:
            problems.append(f"{name}: not valid JSON ({error})")
            continue
        errors = sorted(validator.iter_errors(data), key=lambda e: list(e.absolute_path))
        for found in errors:
            where = "/".join(str(p) for p in found.absolute_path) or "(root)"
            problems.append(f"{name}: {where}: {found.message}")
        if errors:
            continue
        updated = dt.date.fromisoformat(data["updated_at"])
        for clinic in data["clinics"]:
            count += 1
            problems += _clinic_problems(name, clinic, seen, updated, today)
    return problems, count


def _clinic_problems(
    name: str,
    clinic: dict[str, Any],
    seen: dict[str, str],
    updated: dt.date,
    today: dt.date,
) -> list[str]:
    problems: list[str] = []
    cid = clinic["id"]
    if cid in seen:
        problems.append(f"{name}: {cid}: id also used in {seen[cid]}")
    seen[cid] = name
    if not cid.startswith(f"tw.{clinic['county']}."):
        problems.append(f"{name}: {cid}: id must start with tw.{clinic['county']}.")
    verified = dt.date.fromisoformat(clinic["last_verified_at"])
    if verified > today:
        problems.append(f"{name}: {cid}: last_verified_at is in the future")
    if verified > updated:
        problems.append(f"{name}: {cid}: last_verified_at is after the file's updated_at")
    weekly = clinic["hours"]["weekly"] or {}
    for day, spans in weekly.items():
        for start, end in spans:
            if start >= end:
                problems.append(f"{name}: {cid}: {day} {start}-{end} does not end after it starts")
    return problems


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", type=Path, default=REPO)
    args = parser.parse_args(argv)
    problems, count = check(args.repo, dt.datetime.now(dt.UTC).date())
    for line in problems:
        print(f"ERROR {line}")
    print(f"clinics check ({count} clinics):", "FAIL" if problems else "PASS")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
