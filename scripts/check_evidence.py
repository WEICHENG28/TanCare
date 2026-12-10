"""Validate clinical/evidence/*.yaml against the schema and against the research manifest.

Checks:
- every file matches clinical/schema/evidence.schema.json;
- the file name equals `<source_id>.yaml` and the source_id is in docs/research_manifest.yaml;
- fact ids are unique across all evidence files;
- every ci95 is ordered (low <= high) and contains its value when the value is a single number;
- every evidence id cited by clinical JSON content exists in the manifest
  (or is the marker `expert_opinion_required`).

Also prints which manifest items still have no evidence file (informational, not a failure).
"""

from __future__ import annotations

import argparse
import json
import sys
from collections.abc import Iterator
from pathlib import Path
from typing import Any

import yaml
from jsonschema import Draft202012Validator

REPO = Path(__file__).resolve().parents[1]
EXPERT_OPINION = "expert_opinion_required"


def manifest_ids(manifest_path: Path) -> set[str]:
    data = yaml.safe_load(manifest_path.read_text(encoding="utf-8"))
    return {
        str(item["id"])
        for section in data.values()
        if isinstance(section, list)
        for item in section
        if isinstance(item, dict) and "id" in item
    }


def iter_cited_evidence(node: Any) -> Iterator[str]:
    """Yield every string inside any `evidence` list, at any depth."""
    if isinstance(node, dict):
        for key, value in node.items():
            if key == "evidence" and isinstance(value, list):
                yield from (str(v) for v in value)
            else:
                yield from iter_cited_evidence(value)
    elif isinstance(node, list):
        for value in node:
            yield from iter_cited_evidence(value)


def check_fact_numbers(path: Path, fact: dict[str, Any]) -> list[str]:
    ci = fact.get("ci95")
    if not ci:
        return []
    low, high = ci
    problems = []
    if low > high:
        problems.append(f"{path.name}: {fact['id']} ci95 is reversed {ci}")
    value = fact.get("value")
    if isinstance(value, int | float) and not low <= value <= high:
        problems.append(f"{path.name}: {fact['id']} value {value} lies outside ci95 {ci}")
    return problems


def check(repo: Path) -> tuple[list[str], list[str]]:
    """Return (problems, missing_evidence_ids)."""
    schema = json.loads((repo / "clinical/schema/evidence.schema.json").read_text(encoding="utf-8"))
    validator = Draft202012Validator(schema)
    known = manifest_ids(repo / "docs/research_manifest.yaml")
    problems: list[str] = []
    seen_facts: dict[str, str] = {}
    covered: set[str] = set()

    for path in sorted((repo / "clinical/evidence").glob("*.yaml")):
        data = yaml.safe_load(path.read_text(encoding="utf-8"))
        errors = sorted(validator.iter_errors(data), key=lambda e: list(e.absolute_path))
        problems += [
            f"{path.name}: {'/'.join(map(str, e.absolute_path))}: {e.message}" for e in errors
        ]
        if errors:
            continue
        source_id = data["source_id"]
        covered.add(source_id)
        if path.stem != source_id:
            problems.append(f"{path.name}: file name must be {source_id}.yaml")
        if source_id not in known:
            problems.append(
                f"{path.name}: source_id {source_id!r} is not in research_manifest.yaml"
            )
        for fact in data["facts"]:
            if fact["id"] in seen_facts:
                problems.append(
                    f"{path.name}: duplicate fact id {fact['id']} "
                    f"(also in {seen_facts[fact['id']]})"
                )
            seen_facts[fact["id"]] = path.name
            problems += check_fact_numbers(path, fact)

    for path in sorted((repo / "clinical").rglob("*.json")):
        if "schema" in path.parts:
            continue
        content = json.loads(path.read_text(encoding="utf-8"))
        for cited in iter_cited_evidence(content):
            if cited != EXPERT_OPINION and cited not in known:
                problems.append(f"{path.relative_to(repo)}: cites unknown evidence id {cited!r}")

    return problems, sorted(known - covered)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", type=Path, default=REPO)
    args = parser.parse_args(argv)

    problems, missing = check(args.repo)
    for line in problems:
        print(f"ERROR {line}")
    if missing:
        print(f"info: manifest items without an evidence file yet: {', '.join(missing)}")
    print("evidence check:", "FAIL" if problems else "PASS")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
