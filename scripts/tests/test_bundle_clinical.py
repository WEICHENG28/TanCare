from pathlib import Path

import bundle_clinical as bc
import pytest

REPO = Path(__file__).resolve().parents[2]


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
