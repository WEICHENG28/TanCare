"""Validate clinical content: schemas, IDs, and vignette coverage (CI job `clinical`).

Checks (docs/ARCHITECTURE.md section 6, SAFETY section 4):
- every clinical/**/*.json outside schema/ has a schema and passes it;
- rule file names match `file_id`, and `file_id` is `{species}.{kind}`;
- rule IDs are unique, start with `rf.` (red flags) or `an.` (anomaly), and name the file's species;
- the newest changelog entry matches each rule's version;
- red-flag files have a `follow_up` entry (hours until the next check, W3) whose number
  follows the same rule as other numbers: null until reviewed unless it cites evidence;
- red-flag rules have a question, at most 8 per species (PRD F0.4 AC1), and every `{placeholder}`
  in a question is a condition param;
- a draft whose only evidence is `expert_opinion_required` leaves every number null
  (agents must not invent clinical values);
- every red-flag rule has a vignette where it triggers and one where it is answered no;
  anomaly rules with all numbers set need vignettes too (pending ones are listed as info).

Evidence IDs are checked by check_evidence.py.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from collections.abc import Iterator
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

from jsonschema import Draft202012Validator

REPO = Path(__file__).resolve().parents[1]
EXPERT_OPINION = "expert_opinion_required"
MAX_RED_FLAGS = 8
PLACEHOLDER = re.compile(r"\{([a-z_]+)\}")
ID_PREFIX = {"red_flags": "rf", "anomaly": "an"}


@dataclass
class Report:
    problems: list[str] = field(default_factory=list)
    info: list[str] = field(default_factory=list)


def schema_for(rel: Path) -> str | None:
    """Name of the schema that governs a content file, or None if there is none."""
    parts = rel.parts
    if parts[1] == "rules":
        return "rule.schema.json"
    if parts[1] == "vignettes" and rel.name.endswith(".vignettes.json"):
        return "vignette.schema.json"
    if rel.as_posix() == "clinical/species/life_stages.json":
        return "life_stages.schema.json"
    return None


def content_files(repo: Path) -> Iterator[Path]:
    for path in sorted((repo / "clinical").rglob("*.json")):
        if "schema" not in path.relative_to(repo).parts:
            yield path


def check_question(name: str, rule: dict[str, Any], params: dict[str, Any], report: Report) -> None:
    """A red flag needs a question, and its {placeholders} must be condition params."""
    if "question" not in rule:
        report.problems.append(f"{name}: {rule['id']} has no question")
        return
    for text in rule["question"].values():
        for key in PLACEHOLDER.findall(text):
            if key not in params:
                report.problems.append(
                    f"{name}: {rule['id']} question uses {{{key}}} but has no such param"
                )


def check_rule_file(name: str, data: dict[str, Any], seen: dict[str, str], report: Report) -> None:
    species, kind = data["species"], data["kind"]
    stem = name.removesuffix(".json")
    if data["file_id"] != stem:
        report.problems.append(f"{name}: file_id must be {stem!r}")
    if stem != f"{species}.{kind}":
        report.problems.append(f"{name}: file must be named {species}.{kind}.json")
    if kind == "red_flags" and len(data["rules"]) > MAX_RED_FLAGS:
        report.problems.append(f"{name}: {len(data['rules'])} red flags, limit {MAX_RED_FLAGS}")
    follow_up = data.get("follow_up")
    if (
        follow_up is not None
        and follow_up["review_status"] == "draft"
        and set(follow_up["evidence"]) == {EXPERT_OPINION}
        and follow_up["hours"] is not None
    ):
        report.problems.append(
            f"{name}: follow_up has hours but its only evidence is {EXPERT_OPINION}; "
            "leave it null for the review panel"
        )
    elif follow_up is not None and follow_up["hours"] is None:
        report.info.append(f"{name}: follow_up hours pending review")
    for rule in data["rules"]:
        rid = rule["id"]
        prefix, rule_species, _ = rid.split(".", 2)
        if rid in seen:
            report.problems.append(f"{name}: duplicate rule id {rid} (also in {seen[rid]})")
        seen[rid] = name
        if prefix != ID_PREFIX[kind] or rule_species != species:
            report.problems.append(f"{name}: {rid} must start with {ID_PREFIX[kind]}.{species}.")
        if rule["changelog"][-1]["version"] != rule["version"]:
            report.problems.append(f"{name}: {rid} newest changelog entry is not {rule['version']}")
        params = rule["condition"].get("params", {})
        if kind == "red_flags":
            check_question(name, rule, params, report)
        if (
            rule["review_status"] == "draft"
            and set(rule["evidence"]) == {EXPERT_OPINION}
            and any(v is not None for v in params.values())
        ):
            report.problems.append(
                f"{name}: {rid} has numbers but its only evidence is {EXPERT_OPINION}; "
                "leave them null for the review panel"
            )


@dataclass
class Coverage:
    triggered: set[str] = field(default_factory=set)
    answered_no: set[str] = field(default_factory=set)


def check_vignettes(
    name: str, data: dict[str, Any], rule_files: dict[str, dict[str, Any]], report: Report
) -> tuple[str, Coverage] | None:
    target = data["rules_file"]
    if data["file_id"] != name.removesuffix(".json"):
        report.problems.append(f"{name}: file_id must be {name.removesuffix('.json')!r}")
    if target not in rule_files:
        report.problems.append(f"{name}: rules_file {target!r} does not exist")
        return None
    known = {rule["id"] for rule in rule_files[target]["rules"]}
    coverage = Coverage()
    case_ids: set[str] = set()
    for case in data["cases"]:
        if case["id"] in case_ids:
            report.problems.append(f"{name}: duplicate case id {case['id']}")
        case_ids.add(case["id"])
        answers: dict[str, bool] = case.get("answers", {})
        kind = rule_files[target]["kind"]
        if (kind == "red_flags") != ("answers" in case):
            report.problems.append(
                f"{name}: {case['id']} must use "
                + ("answers" if kind == "red_flags" else "now and observations")
            )
        for rid in [*answers, *case["expect"]["triggered"]]:
            if rid not in known:
                report.problems.append(f"{name}: {case['id']} names unknown rule {rid}")
        triggered = set(case["expect"]["triggered"])
        coverage.triggered |= triggered
        if kind == "red_flags":
            coverage.answered_no |= {rid for rid, yes in answers.items() if not yes}
        else:
            coverage.answered_no |= known - triggered
    return target, coverage


def load_content(
    repo: Path, report: Report
) -> tuple[dict[str, dict[str, Any]], list[tuple[str, dict[str, Any]]]]:
    """Schema-check every content file; return valid rule files and vignette files."""
    validators: dict[str, Draft202012Validator] = {}
    rule_files: dict[str, dict[str, Any]] = {}
    vignette_files: list[tuple[str, dict[str, Any]]] = []
    seen_rules: dict[str, str] = {}
    for path in content_files(repo):
        rel = path.relative_to(repo).as_posix()
        schema_name = schema_for(path.relative_to(repo))
        if schema_name is None:
            report.problems.append(f"{rel}: no schema covers this file")
            continue
        if schema_name not in validators:
            schema = json.loads((repo / "clinical/schema" / schema_name).read_text("utf-8"))
            validators[schema_name] = Draft202012Validator(schema)
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as exc:
            report.problems.append(f"{rel}: invalid JSON: {exc}")
            continue
        errors = sorted(validators[schema_name].iter_errors(data), key=lambda e: e.json_path)
        if errors:
            report.problems += [f"{rel}: {e.json_path}: {e.message}" for e in errors]
        elif schema_name == "rule.schema.json":
            check_rule_file(path.name, data, seen_rules, report)
            rule_files[path.stem] = data
        elif schema_name == "vignette.schema.json":
            vignette_files.append((path.name, data))
    return rule_files, vignette_files


def check_coverage(
    rule_files: dict[str, dict[str, Any]], coverage: dict[str, Coverage], report: Report
) -> None:
    """Every testable rule needs a triggering and a non-triggering vignette."""
    for stem, data in sorted(rule_files.items()):
        cov = coverage.get(stem, Coverage())
        for rule in data["rules"]:
            rid = rule["id"]
            params = rule["condition"].get("params", {})
            needs_tests = data["kind"] == "red_flags" or all(v is not None for v in params.values())
            if not needs_tests:
                report.info.append(f"{rid}: numbers pending review, vignettes wait for them")
                continue
            if rid not in cov.triggered:
                report.problems.append(f"{stem}: {rid} has no vignette where it triggers")
            if rid not in cov.answered_no:
                report.problems.append(f"{stem}: {rid} has no vignette where it does not trigger")


def check(repo: Path) -> Report:
    report = Report()
    rule_files, vignette_files = load_content(repo, report)
    coverage: dict[str, Coverage] = {}
    for name, data in vignette_files:
        result = check_vignettes(name, data, rule_files, report)
        if result is not None:
            target, cov = result
            merged = coverage.setdefault(target, Coverage())
            merged.triggered |= cov.triggered
            merged.answered_no |= cov.answered_no
    check_coverage(rule_files, coverage, report)
    return report


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", type=Path, default=REPO)
    args = parser.parse_args(argv)
    report = check(args.repo)
    for line in report.problems:
        print(f"ERROR {line}")
    for line in report.info:
        print(f"info: {line}")
    print("clinical check:", "FAIL" if report.problems else "PASS")
    return 1 if report.problems else 0


if __name__ == "__main__":
    sys.exit(main())
