import json
from pathlib import Path
from typing import Any

import check_clinical_release as rel
import check_copy as cp
import pytest

REPO = Path(__file__).resolve().parents[2]
RULES = REPO / "scripts/copy_rules.json"


def write(path: Path, content: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    text = content if isinstance(content, str) else json.dumps(content, ensure_ascii=False)
    path.write_text(text, encoding="utf-8")


def arb_repo(tmp_path: Path, zh: dict[str, str], rules: list[dict[str, Any]] | None = None) -> Path:
    write(tmp_path / "app/lib/l10n/app_zh.arb", {"@@locale": "zh", **zh})
    if rules is not None:
        write(tmp_path / "clinical/rules/rabbit.red_flags.json", {"rules": rules})
    return tmp_path


# ---- copy -------------------------------------------------------------------------------------


def test_real_repository_copy_passes() -> None:
    assert cp.check(REPO, RULES) == []


@pytest.mark.parametrize(
    "text",
    [
        "這是診斷結果",
        "已確診",
        "牠沒事",
        "不用看醫生",
        "看起來很健康",
        "This is a diagnosis",
        "Your rabbit looks healthy",
        "Give 0.5 mg twice",
        "dose 1 mL",
        "0.3 mg/kg",
        "每公斤 2 毫克",
        "使用美洛昔康",
        "Try Meloxicam",
    ],
)
def test_banned_text_is_caught(tmp_path: Path, text: str) -> None:
    problems = cp.check(arb_repo(tmp_path, {"msg": text}), RULES)
    assert len(problems) >= 1
    assert problems[0].startswith("app/lib/l10n/app_zh.arb: msg: banned")


@pytest.mark.parametrize(
    "text",
    [
        "炭護提供健康評估與就醫建議，不能取代獸醫診療。",
        "健康紀錄",
        "Health assessment and care-level guidance.",
        "Unhealthy-looking droppings",  # whole-word match: 'healthy' inside 'Unhealthy'
        "Wait 24 hours",
        "Programming is fun",  # 'mg' inside a word is not a dose
    ],
)
def test_allowed_text_passes(tmp_path: Path, text: str) -> None:
    assert cp.check(arb_repo(tmp_path, {"msg": text}), RULES) == []


def test_arb_metadata_is_skipped(tmp_path: Path) -> None:
    repo = arb_repo(tmp_path, {"@msg": "診斷"})
    assert cp.check(repo, RULES) == []


def test_rule_owner_facing_fields_are_scanned(tmp_path: Path) -> None:
    rules: list[dict[str, Any]] = [
        {
            "id": "rf.rabbit.a",
            "question": {"zh-TW": "還好嗎？", "en": "Is it eating?"},
            "rationale": {"zh-TW": "可能需要診斷", "en": "ok"},
            "owner_guidance": {"zh-TW": "請就醫", "en": "Give ivermectin"},
            "review_notes": "診斷 notes are for reviewers and are not scanned",
        },
        {"id": "rf.rabbit.b"},
    ]
    problems = cp.check(arb_repo(tmp_path, {}, rules), RULES)
    assert [p.split(": banned")[0] for p in problems] == [
        "clinical/rules/rabbit.red_flags.json: rf.rabbit.a.rationale.zh-TW",
        "clinical/rules/rabbit.red_flags.json: rf.rabbit.a.owner_guidance.en",
    ]


def test_clinic_shown_text_is_scanned(tmp_path: Path) -> None:
    repo = arb_repo(tmp_path, {})
    clinic = {
        "id": "tw.taipei.x",
        "name": "某某動物醫院",
        "phone": "02-1234-5678",
        "hours": {"text": "幫你診斷", "weekly": None},
        "emergency_note": "牠沒事就不用來",
        "note": None,
    }
    write(tmp_path / "clinics/tw.clinics.json", {"clinics": [clinic]})
    problems = cp.check(repo, RULES)
    assert [p.split(": ")[1] for p in problems] == [
        "tw.taipei.x.hours.text",
        "tw.taipei.x.emergency_note",
    ]


def test_exceptions_need_file_key_and_term(tmp_path: Path) -> None:
    rules = json.loads(RULES.read_text(encoding="utf-8"))
    rules["exceptions"] = [
        {
            "file": "app/lib/l10n/app_zh.arb",
            "key": "visitDiagnosis",
            "term": "診斷",
            "reason": "Vet-reported record field (SAFETY section 6).",
        }
    ]
    custom = tmp_path / "rules.json"
    write(custom, rules)
    repo = arb_repo(tmp_path, {"visitDiagnosis": "獸醫的診斷", "other": "診斷"})
    assert [p.split(":")[1].strip() for p in cp.check(repo, custom)] == ["other"]


def test_copy_main(tmp_path: Path, capsys: pytest.CaptureFixture[str]) -> None:
    repo = arb_repo(tmp_path, {"msg": "沒事"})
    assert cp.main(["--repo", str(repo), "--rules", str(RULES)]) == 1
    assert "copy check: FAIL" in capsys.readouterr().out
    write(repo / "app/lib/l10n/app_zh.arb", {"msg": "請觀察"})
    assert cp.main(["--repo", str(repo), "--rules", str(RULES)]) == 0


# ---- release gate -----------------------------------------------------------------------------


def gate_repo(tmp_path: Path, status: str, owners: str = "/clinical/ @vet-team\n") -> Path:
    write(
        tmp_path / "clinical/rules/rabbit.red_flags.json",
        {"file_id": "rabbit.red_flags", "rules": [{"id": "rf.rabbit.a", "review_status": status}]},
    )
    write(
        tmp_path / "clinical/species/life_stages.json",
        {"file_id": "species.life_stages", "review_status": "vet_approved", "entries": []},
    )
    write(tmp_path / "clinical/schema/x.json", {"review_status": "draft"})
    write(tmp_path / "clinical/vignettes/v.json", {"review_status": "draft"})
    write(tmp_path / "CODEOWNERS", owners)
    return tmp_path


def test_release_gate_passes_when_everything_is_approved(tmp_path: Path) -> None:
    assert rel.check(gate_repo(tmp_path, "vet_approved")) == []


@pytest.mark.parametrize("status", ["draft", "deprecated"])
def test_release_gate_blocks_unapproved_content(tmp_path: Path, status: str) -> None:
    assert rel.check(gate_repo(tmp_path, status)) == [
        f"clinical/rules/rabbit.red_flags.json: rf.rabbit.a is {status}"
    ]


def test_release_gate_blocks_a_draft_follow_up_interval(tmp_path: Path) -> None:
    repo = gate_repo(tmp_path, "vet_approved")
    write(
        repo / "clinical/rules/rabbit.red_flags.json",
        {
            "file_id": "rabbit.red_flags",
            "follow_up": {"hours": None, "review_status": "draft"},
            "rules": [{"id": "rf.rabbit.a", "review_status": "vet_approved"}],
        },
    )
    assert rel.check(repo) == ["clinical/rules/rabbit.red_flags.json: follow_up is draft"]


def test_release_gate_blocks_placeholder_reviewers(tmp_path: Path) -> None:
    owners = "# comment with @vet-reviewers is fine\n/clinical/ @vet-reviewers\n"
    assert rel.check(gate_repo(tmp_path, "vet_approved", owners)) == [
        "CODEOWNERS still uses the placeholder @vet-reviewers: /clinical/"
    ]


def test_release_gate_blocks_missing_codeowners(tmp_path: Path) -> None:
    repo = gate_repo(tmp_path, "vet_approved")
    (repo / "CODEOWNERS").unlink()
    assert rel.check(repo) == ["CODEOWNERS is missing; clinical content has no reviewers"]


def test_statuses_name_nested_objects() -> None:
    data = {"review_status": "draft", "entries": [{"review_status": "draft"}]}
    assert list(rel.statuses(data)) == [("<file>", "draft"), ("entries[0]", "draft")]


def test_real_repository_is_blocked_today() -> None:
    # Everything is draft until the review panel exists (SAFETY section 4).
    problems = rel.check(REPO)
    assert any("is draft" in p for p in problems)


def test_release_main(tmp_path: Path, capsys: pytest.CaptureFixture[str]) -> None:
    assert rel.main(["--repo", str(gate_repo(tmp_path, "draft"))]) == 1
    assert "release gate: FAIL (1 blocking item(s))" in capsys.readouterr().out
    assert rel.main(["--repo", str(gate_repo(tmp_path, "vet_approved"))]) == 0
