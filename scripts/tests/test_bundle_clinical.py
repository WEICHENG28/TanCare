import json
from pathlib import Path
from typing import Any

import bundle_clinical as bc
import pytest

REPO = Path(__file__).resolve().parents[2]


def write_json(path: Path, content: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(content), encoding="utf-8")


def make_repo(tmp_path: Path) -> Path:
    for rel, text in {
        "clinical/species/life_stages.json": "{}",
        "clinical/rules/rabbit.red_flags.json": '{"a": 1}',
        "clinical/evidence/x.yaml": "not shipped",
        "clinical/vignettes/v.json": "{}",
        "clinics/tw.clinics.json": '{"c": 1}',
        "clinics/schema/clinics.schema.json": "not shipped",
    }.items():
        path = tmp_path / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")
    return tmp_path


def test_real_repository_assets_are_current() -> None:
    assert bc.differences(REPO) == []


def test_write_then_check(tmp_path: Path) -> None:
    repo = make_repo(tmp_path)
    assert bc.differences(repo) == [
        "missing life_stages.json",
        "missing rabbit.red_flags.json",
        "missing tw.clinics.json",
    ]
    bc.write(repo)
    assert sorted(p.name for p in (repo / bc.TARGET).iterdir()) == [
        "life_stages.json",
        "rabbit.red_flags.json",
        "tw.clinics.json",
    ]
    assert bc.differences(repo) == []


def test_stale_and_unexpected_files(tmp_path: Path) -> None:
    repo = make_repo(tmp_path)
    bc.write(repo)
    (repo / bc.TARGET / "rabbit.red_flags.json").write_text("{}", encoding="utf-8")
    (repo / bc.TARGET / "old.json").write_text("{}", encoding="utf-8")
    assert bc.differences(repo) == ["stale rabbit.red_flags.json", "unexpected old.json"]
    bc.write(repo)
    assert bc.differences(repo) == []


def test_duplicate_names_are_rejected(tmp_path: Path) -> None:
    repo = make_repo(tmp_path)
    (repo / "clinical/rules/life_stages.json").write_text("{}", encoding="utf-8")
    with pytest.raises(ValueError, match=r"both named life_stages.json"):
        bc.expected(repo)


def test_main(tmp_path: Path, capsys: pytest.CaptureFixture[str]) -> None:
    repo = make_repo(tmp_path)
    assert bc.main(["--repo", str(repo), "--check"]) == 1
    assert "run: uv run python scripts/bundle_clinical.py" in capsys.readouterr().out
    assert bc.main(["--repo", str(repo)]) == 0
    assert bc.main(["--repo", str(repo), "--check"]) == 0


def test_approved_only_drops_drafts() -> None:
    files = {
        "rules.json": json.dumps(
            {
                "file_id": "r",
                "rules": [
                    {"id": "a", "review_status": "vet_approved"},
                    {"id": "b", "review_status": "draft"},
                ],
            }
        ).encode(),
        "draft_file.json": json.dumps({"review_status": "draft", "entries": []}).encode(),
        "nested.json": json.dumps(
            {"rules": [], "follow_up": {"hours": None, "review_status": "draft"}}
        ).encode(),
        "tw.clinics.json": json.dumps({"clinics": [{"id": "x"}]}).encode(),
    }
    kept = bc.approved_only(files)
    assert sorted(kept) == ["rules.json", "tw.clinics.json"]
    assert json.loads(kept["rules.json"])["rules"] == [{"id": "a", "review_status": "vet_approved"}]
    assert json.loads(kept["tw.clinics.json"]) == {"clinics": [{"id": "x"}]}


def test_real_repository_ships_no_draft_in_the_test_build() -> None:
    kept = bc.approved_only(bc.expected(REPO))
    for name, data in kept.items():
        assert '"draft"' not in data.decode(), name
    assert "tw.clinics.json" in kept


def test_main_approved_only(tmp_path: Path, capsys: pytest.CaptureFixture[str]) -> None:
    write_json(tmp_path / "clinical/rules/r.json", {"rules": [{"review_status": "draft"}]})
    write_json(tmp_path / "clinics/tw.clinics.json", {"clinics": []})
    assert bc.main(["--repo", str(tmp_path), "--approved-only"]) == 0
    assert "wrote 2 vet-approved file(s)" in capsys.readouterr().out
    assert json.loads((tmp_path / "app/assets/clinical/r.json").read_text()) == {"rules": []}
