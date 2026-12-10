from __future__ import annotations

import datetime as dt
import json
import shutil
from pathlib import Path
from typing import Any

import check_clinics
import pytest

REPO = Path(__file__).resolve().parents[2]
TODAY = dt.date(2026, 12, 10)


def clinic(**changes: Any) -> dict[str, Any]:
    base: dict[str, Any] = {
        "id": "tw.taipei.a",
        "name": "A 動物醫院",
        "county": "taipei",
        "address": "臺北市某區某路1號",
        "lat": None,
        "lng": None,
        "phone": "02-1234-5678",
        "species_seen": ["rabbit"],
        "emergency_night": None,
        "emergency_note": None,
        "hours": {"text": "每天 10:00-20:00", "weekly": {"mon": [["10:00", "20:00"]]}},
        "note": None,
        "source_urls": ["https://example.org/"],
        "last_verified_at": "2026-12-10",
        "verification_status": "public_source_checked",
    }
    base.update(changes)
    return base


@pytest.fixture
def repo(tmp_path: Path) -> Path:
    (tmp_path / "clinics" / "schema").mkdir(parents=True)
    shutil.copy(
        REPO / "clinics" / "schema" / "clinics.schema.json",
        tmp_path / "clinics" / "schema" / "clinics.schema.json",
    )
    return tmp_path


def write(repo: Path, clinics: list[dict[str, Any]], name: str = "tw.clinics.json") -> None:
    data = {"region": "TW", "version": "0.1.0", "updated_at": "2026-12-10", "clinics": clinics}
    (repo / "clinics" / name).write_text(json.dumps(data, ensure_ascii=False), "utf-8")


def test_the_shipped_list_passes() -> None:
    problems, count = check_clinics.check(REPO, TODAY)
    assert problems == []
    assert count > 0


def test_a_valid_clinic_passes(repo: Path) -> None:
    write(repo, [clinic()])
    assert check_clinics.check(repo, TODAY) == ([], 1)


@pytest.mark.parametrize(
    ("changes", "expected"),
    [
        ({"source_urls": []}, "source_urls"),
        ({"phone": "1234"}, "phone"),
        ({"species_seen": ["dragon"]}, "species_seen"),
        ({"verification_status": "trusted"}, "verification_status"),
        ({"last_verified_at": "yesterday"}, "last_verified_at"),
    ],
)
def test_schema_problems(repo: Path, changes: dict[str, Any], expected: str) -> None:
    write(repo, [clinic(**changes)])
    problems, _ = check_clinics.check(repo, TODAY)
    assert any(expected in p for p in problems), problems


def test_a_clinic_without_source_field_fails(repo: Path) -> None:
    entry = clinic()
    del entry["source_urls"]
    write(repo, [entry])
    problems, _ = check_clinics.check(repo, TODAY)
    assert any("'source_urls' is a required property" in p for p in problems)


def test_logic_problems(repo: Path) -> None:
    write(
        repo,
        [
            clinic(),
            clinic(name="B"),
            clinic(id="tw.taichung.b", county="taipei"),
            clinic(id="tw.taipei.c", last_verified_at="2027-01-01"),
            clinic(id="tw.taipei.d", hours={"text": None, "weekly": {"tue": [["20:00", "10:00"]]}}),
        ],
    )
    problems, count = check_clinics.check(repo, TODAY)
    assert count == 5
    text = "\n".join(problems)
    assert "tw.taipei.a: id also used" in text
    assert "id must start with tw.taipei." in text
    assert "last_verified_at is in the future" in text
    assert "last_verified_at is after the file's updated_at" in text
    assert "tue 20:00-10:00 does not end after it starts" in text


def test_missing_or_broken_files(repo: Path) -> None:
    assert check_clinics.check(repo, TODAY)[0] == ["clinics: no *.clinics.json file"]
    (repo / "clinics" / "x.clinics.json").write_text("{", "utf-8")
    assert "not valid JSON" in check_clinics.check(repo, TODAY)[0][0]


def test_main(capsys: pytest.CaptureFixture[str], repo: Path) -> None:
    write(repo, [clinic()])
    assert check_clinics.main(["--repo", str(repo)]) == 0
    assert "PASS" in capsys.readouterr().out
    write(repo, [clinic(phone="x")])
    assert check_clinics.main(["--repo", str(repo)]) == 1
    assert "FAIL" in capsys.readouterr().out
