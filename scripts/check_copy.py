"""Scan owner-facing text for banned words, doses and drug names (CI job `copy`).

SAFETY section 6, S2 and S9. Scans:
- every message in app/lib/l10n/*.arb (keys starting with `@` are metadata and skipped);
- the owner-facing fields of clinical rules: `question`, `rationale`, `owner_guidance`;
- the clinic list's shown text: `name`, `hours.text`, `emergency_note`, `note`.

Rules live in scripts/copy_rules.json. Chinese phrases match anywhere; English phrases and
drug names written in Latin letters match whole words only; dose patterns are regular
expressions. An exception names the file, the key (the ARB key,
`{rule id}.{field}.{locale}` or `{clinic id}.{field}`) and the term, with a reason, so
each one is visible in review.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from collections.abc import Iterator
from dataclasses import dataclass
from pathlib import Path
from typing import Any

REPO = Path(__file__).resolve().parents[1]
OWNER_FACING = ("question", "rationale", "owner_guidance")


@dataclass(frozen=True)
class Text:
    file: str
    key: str
    value: str


@dataclass(frozen=True)
class Matcher:
    term: str
    pattern: re.Pattern[str]


def build_matchers(rules: dict[str, Any]) -> list[Matcher]:
    matchers: list[Matcher] = []
    words = [*rules["banned_phrases"]["zh"], *rules["banned_phrases"]["en"], *rules["drug_names"]]
    for term in words:
        if term.isascii():
            pattern = re.compile(rf"\b{re.escape(term)}\b", re.IGNORECASE)
        else:
            pattern = re.compile(re.escape(term))
        matchers.append(Matcher(term, pattern))
    matchers += [Matcher(p, re.compile(p, re.IGNORECASE)) for p in rules["dose_patterns"]]
    return matchers


def arb_texts(repo: Path) -> Iterator[Text]:
    for path in sorted((repo / "app/lib/l10n").glob("*.arb")):
        rel = path.relative_to(repo).as_posix()
        for key, value in json.loads(path.read_text(encoding="utf-8")).items():
            if not key.startswith("@") and isinstance(value, str):
                yield Text(rel, key, value)


def rule_texts(repo: Path) -> Iterator[Text]:
    for path in sorted((repo / "clinical/rules").glob("*.json")):
        rel = path.relative_to(repo).as_posix()
        for rule in json.loads(path.read_text(encoding="utf-8")).get("rules", []):
            for field in OWNER_FACING:
                for locale, value in (rule.get(field) or {}).items():
                    yield Text(rel, f"{rule['id']}.{field}.{locale}", value)


def clinic_texts(repo: Path) -> Iterator[Text]:
    for path in sorted((repo / "clinics").glob("*.clinics.json")):
        rel = path.relative_to(repo).as_posix()
        for clinic in json.loads(path.read_text(encoding="utf-8")).get("clinics", []):
            fields = {
                "name": clinic.get("name"),
                "hours.text": (clinic.get("hours") or {}).get("text"),
                "emergency_note": clinic.get("emergency_note"),
                "note": clinic.get("note"),
            }
            for field, value in fields.items():
                if isinstance(value, str):
                    yield Text(rel, f"{clinic['id']}.{field}", value)


def check(repo: Path, rules_path: Path) -> list[str]:
    rules = json.loads(rules_path.read_text(encoding="utf-8"))
    matchers = build_matchers(rules)
    allowed = {(e["file"], e["key"], e["term"]) for e in rules["exceptions"]}
    problems: list[str] = []
    for text in [*arb_texts(repo), *rule_texts(repo), *clinic_texts(repo)]:
        for matcher in matchers:
            match = matcher.pattern.search(text.value)
            if match is None or (text.file, text.key, matcher.term) in allowed:
                continue
            problems.append(f"{text.file}: {text.key}: banned {match.group(0)!r} in {text.value!r}")
    return problems


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", type=Path, default=REPO)
    parser.add_argument("--rules", type=Path, default=REPO / "scripts/copy_rules.json")
    args = parser.parse_args(argv)
    problems = check(args.repo, args.rules)
    for line in problems:
        print(f"ERROR {line}")
    print("copy check:", "FAIL" if problems else "PASS")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
