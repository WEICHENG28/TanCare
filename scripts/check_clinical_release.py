"""Release gate (S6): refuse a release while any clinical content is not vet_approved.

Runs in CI only for release branches and version tags (docs/ARCHITECTURE.md section 6).
Fails when:
- any clinical JSON (outside schema/ and vignettes/) has a `review_status` other than
  `vet_approved`, at file level or on any rule or entry;
- CODEOWNERS still names the placeholder review team, so no real veterinarian can have
  approved anything (SAFETY section 4).
"""

from __future__ import annotations

import argparse
import json
import sys
from collections.abc import Iterator
from pathlib import Path
from typing import Any

REPO = Path(__file__).resolve().parents[1]
APPROVED = "vet_approved"
PLACEHOLDER_OWNER = "@vet-reviewers"
NOT_SHIPPED = {"schema", "vignettes"}


def statuses(node: Any, where: str = "") -> Iterator[tuple[str, str]]:
    """Yield (location, review_status) for every object that carries one."""
    if isinstance(node, dict):
        if "review_status" in node:
            yield (
                str(node.get("id") or node.get("file_id") or where or "<file>"),
                str(node["review_status"]),
            )
        for key, value in node.items():
            yield from statuses(value, f"{where}/{key}" if where else str(key))
    elif isinstance(node, list):
        for index, value in enumerate(node):
            yield from statuses(value, f"{where}[{index}]")


def check(repo: Path) -> list[str]:
    problems: list[str] = []
    for path in sorted((repo / "clinical").rglob("*.json")):
        rel = path.relative_to(repo)
        if NOT_SHIPPED & set(rel.parts):
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        for location, status in statuses(data):
            if status != APPROVED:
                problems.append(f"{rel.as_posix()}: {location} is {status}")
    codeowners = repo / "CODEOWNERS"
    if not codeowners.exists():
        problems.append("CODEOWNERS is missing; clinical content has no reviewers")
    else:
        for line in codeowners.read_text(encoding="utf-8").splitlines():
            if not line.lstrip().startswith("#") and PLACEHOLDER_OWNER in line.split():
                problems.append(
                    f"CODEOWNERS still uses the placeholder {PLACEHOLDER_OWNER}: {line.split()[0]}"
                )
    return problems


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", type=Path, default=REPO)
    args = parser.parse_args(argv)
    problems = check(args.repo)
    for line in problems:
        print(f"BLOCKED {line}")
    print(f"release gate: {'FAIL' if problems else 'PASS'} ({len(problems)} blocking item(s))")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
