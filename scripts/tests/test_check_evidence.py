import json
import shutil
from pathlib import Path

import check_evidence as ce
import pytest

REPO = Path(__file__).resolve().parents[2]

GOOD_FACT = {
    "id": "x.prev.a",
    "statement": "Something measured",
    "value": 5.0,
    "unit": "percent",
    "ci95": [4.0, 6.0],
    "location": "Table 1",
    "extracted_by": "agent",
    "checked_by": None,
}


def make_repo(tmp_path: Path, files: dict[str, dict[str, object]], rules: object = None) -> Path:
    (tmp_path / "docs").mkdir()
    (tmp_path / "docs/research_manifest.yaml").write_text(
        "papers:\n  - id: src_a\n  - id: src_b\n", encoding="utf-8"
    )
    (tmp_path / "clinical/schema").mkdir(parents=True)
    shutil.copy(REPO / "clinical/schema/evidence.schema.json", tmp_path / "clinical/schema")
    (tmp_path / "clinical/evidence").mkdir()
    for name, content in files.items():
        (tmp_path / "clinical/evidence" / name).write_text(json.dumps(content), encoding="utf-8")
    if rules is not None:
        (tmp_path / "clinical/rules").mkdir()
        (tmp_path / "clinical/rules/r.json").write_text(json.dumps(rules), encoding="utf-8")
    return tmp_path


def evidence(source_id: str, *facts: dict[str, object]) -> dict[str, object]:
    return {
        "source_id": source_id,
        "citation": "Author A. Title. Journal 2020.",
        "url": "https://example.org",
        "population": "Some population",
        "facts": list(facts) or [GOOD_FACT],
    }


def test_repository_evidence_passes() -> None:
    problems, _ = ce.check(REPO)
    assert problems == []


def test_valid_repo_reports_missing_sources(tmp_path: Path) -> None:
    rules = {"rules": [{"evidence": ["src_a", "expert_opinion_required"]}]}
    repo = make_repo(tmp_path, {"src_a.yaml": evidence("src_a")}, rules)
    assert ce.check(repo) == ([], ["src_b"])
    assert ce.main(["--repo", str(repo)]) == 0


@pytest.mark.parametrize(
    ("files", "expected"),
    [
        ({"src_a.yaml": {"source_id": "src_a"}}, "required property"),
        ({"other.yaml": evidence("src_a")}, "file name must be src_a.yaml"),
        ({"zzz.yaml": evidence("zzz")}, "not in research_manifest.yaml"),
        (
            {"src_a.yaml": evidence("src_a"), "src_b.yaml": evidence("src_b")},
            "duplicate fact id",
        ),
        ({"src_a.yaml": evidence("src_a", {**GOOD_FACT, "ci95": [6.0, 4.0]})}, "reversed"),
        ({"src_a.yaml": evidence("src_a", {**GOOD_FACT, "value": 9.0})}, "outside ci95"),
    ],
)
def test_problems_are_reported(
    tmp_path: Path, files: dict[str, dict[str, object]], expected: str
) -> None:
    problems, _ = ce.check(make_repo(tmp_path, files))
    assert any(expected in p for p in problems), problems


def test_unknown_cited_evidence_fails(tmp_path: Path, capsys: pytest.CaptureFixture[str]) -> None:
    rules = {"entries": [{"nested": {"evidence": ["nope"]}}]}
    repo = make_repo(tmp_path, {"src_a.yaml": evidence("src_a")}, rules)
    assert ce.main(["--repo", str(repo)]) == 1
    assert "unknown evidence id 'nope'" in capsys.readouterr().out


def test_range_values_skip_ci_containment(tmp_path: Path) -> None:
    fact = {**GOOD_FACT, "value": [1, 2], "ci95": [0.5, 3.0]}
    problems, _ = ce.check(make_repo(tmp_path, {"src_a.yaml": evidence("src_a", fact)}))
    assert problems == []
