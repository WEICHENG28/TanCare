import copy
import json
import shutil
from pathlib import Path
from typing import Any

import check_clinical as cc
import pytest

REPO = Path(__file__).resolve().parents[2]


def red_flag(rid: str, **extra: Any) -> dict[str, Any]:
    rule: dict[str, Any] = {
        "id": rid,
        "version": "0.1.0",
        "question": {"zh-TW": "問題？", "en": "Question?"},
        "condition": {"type": "owner_answer_yes"},
        "level": "emergency",
        "rationale": {"zh-TW": "原因", "en": "Reason"},
        "evidence": ["expert_opinion_required"],
        "review_status": "draft",
        "reviewed_by": None,
        "reviewed_at": None,
        "changelog": [{"version": "0.1.0", "date": "2026-12-10", "note": "draft"}],
    }
    rule.update(extra)
    return rule


def anomaly(rid: str, params: dict[str, Any], evidence: list[str] | None = None) -> dict[str, Any]:
    rule = red_flag(
        rid,
        condition={"type": "absolute_zero_for_hours", "metric": "food_intake", "params": params},
        evidence=evidence or ["expert_opinion_required"],
    )
    del rule["question"]
    return rule


def follow_up(hours: float | None = None, evidence: list[str] | None = None) -> dict[str, Any]:
    return {
        "hours": hours,
        "evidence": evidence or ["expert_opinion_required"],
        "review_status": "draft",
        "reviewed_by": None,
        "reviewed_at": None,
        "changelog": [{"version": "0.1.0", "date": "2026-12-10", "note": "draft"}],
    }


def rule_file(species: str, kind: str, rules: list[dict[str, Any]]) -> dict[str, Any]:
    data: dict[str, Any] = {
        "file_id": f"{species}.{kind}",
        "species": species,
        "kind": kind,
        "rules": rules,
    }
    if kind == "red_flags":
        data["follow_up"] = follow_up()
    return data


def vignettes(rules_file: str, cases: list[dict[str, Any]]) -> dict[str, Any]:
    return {"file_id": f"{rules_file}.vignettes", "rules_file": rules_file, "cases": cases}


def case(cid: str, answers: dict[str, bool], level: str, triggered: list[str]) -> dict[str, Any]:
    return {
        "id": cid,
        "description": cid,
        "answers": answers,
        "expect": {"level": level, "triggered": triggered},
    }


GOOD_RULES = rule_file("rabbit", "red_flags", [red_flag("rf.rabbit.a")])
GOOD_VIGNETTES = vignettes(
    "rabbit.red_flags",
    [
        case("none", {"rf.rabbit.a": False}, "monitor", []),
        case("a", {"rf.rabbit.a": True}, "emergency", ["rf.rabbit.a"]),
    ],
)


def make_repo(tmp_path: Path, files: dict[str, Any]) -> Path:
    shutil.copytree(REPO / "clinical/schema", tmp_path / "clinical/schema", dirs_exist_ok=True)
    for rel, content in files.items():
        path = tmp_path / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        text = content if isinstance(content, str) else json.dumps(content, ensure_ascii=False)
        path.write_text(text, encoding="utf-8")
    return tmp_path


def good_files() -> dict[str, Any]:
    return {
        "clinical/rules/rabbit.red_flags.json": copy.deepcopy(GOOD_RULES),
        "clinical/vignettes/rabbit.red_flags.vignettes.json": copy.deepcopy(GOOD_VIGNETTES),
    }


def problems_for(tmp_path: Path, files: dict[str, Any]) -> list[str]:
    return cc.check(make_repo(tmp_path, files)).problems


def test_real_repository_passes() -> None:
    assert cc.check(REPO).problems == []


def test_good_minimal_repo_passes(tmp_path: Path) -> None:
    assert problems_for(tmp_path, good_files()) == []


def test_main_exit_codes(tmp_path: Path, capsys: pytest.CaptureFixture[str]) -> None:
    repo = make_repo(tmp_path, good_files())
    assert cc.main(["--repo", str(repo)]) == 0
    (repo / "clinical/rules/rabbit.red_flags.json").write_text("{", encoding="utf-8")
    assert cc.main(["--repo", str(repo)]) == 1
    assert "invalid JSON" in capsys.readouterr().out


def test_file_without_schema_fails(tmp_path: Path) -> None:
    files = good_files() | {"clinical/questions/q.json": {}}
    assert problems_for(tmp_path, files) == [
        "clinical/questions/q.json: no schema covers this file"
    ]


def test_schema_errors_are_reported(tmp_path: Path) -> None:
    files = good_files()
    files["clinical/rules/rabbit.red_flags.json"]["rules"][0]["level"] = "fine"
    problems = problems_for(tmp_path, files)
    assert any("'fine' is not one of" in p for p in problems)


def test_file_names_and_ids(tmp_path: Path) -> None:
    files = {
        "clinical/rules/rabbit.red_flags.json": rule_file(
            "hamster", "red_flags", [red_flag("rf.rabbit.a")]
        ),
        "clinical/vignettes/rabbit.red_flags.vignettes.json": GOOD_VIGNETTES,
    }
    problems = problems_for(tmp_path, files)
    assert "rabbit.red_flags.json: file_id must be 'rabbit.red_flags'" in problems
    assert "rabbit.red_flags.json: file must be named hamster.red_flags.json" in problems
    assert "rabbit.red_flags.json: rf.rabbit.a must start with rf.hamster." in problems


def test_duplicate_rule_ids_across_files(tmp_path: Path) -> None:
    files = good_files() | {
        "clinical/rules/rabbit.anomaly.json": rule_file(
            "rabbit", "anomaly", [anomaly("rf.rabbit.a", {"hours": None})]
        )
    }
    problems = problems_for(tmp_path, files)
    assert any("duplicate rule id rf.rabbit.a" in p for p in problems)
    assert any("rf.rabbit.a must start with an.rabbit." in p for p in problems)


def test_changelog_must_match_version(tmp_path: Path) -> None:
    files = good_files()
    files["clinical/rules/rabbit.red_flags.json"]["rules"][0]["version"] = "0.2.0"
    assert any("newest changelog entry is not 0.2.0" in p for p in problems_for(tmp_path, files))


def test_red_flag_question_and_placeholders(tmp_path: Path) -> None:
    no_question = red_flag("rf.rabbit.a")
    del no_question["question"]
    bad_placeholder = red_flag(
        "rf.rabbit.b",
        question={"zh-TW": "過去 {hours} 小時", "en": "In {hours} hours"},
        condition={"type": "owner_answer_yes", "params": {"days": None}},
    )
    files = good_files()
    files["clinical/rules/rabbit.red_flags.json"]["rules"] = [no_question, bad_placeholder]
    files["clinical/vignettes/rabbit.red_flags.vignettes.json"] = vignettes(
        "rabbit.red_flags",
        [
            case("none", {"rf.rabbit.a": False, "rf.rabbit.b": False}, "monitor", []),
            case(
                "all",
                {"rf.rabbit.a": True, "rf.rabbit.b": True},
                "emergency",
                ["rf.rabbit.a", "rf.rabbit.b"],
            ),
        ],
    )
    problems = problems_for(tmp_path, files)
    assert "rabbit.red_flags.json: rf.rabbit.a has no question" in problems
    assert sum("uses {hours} but has no such param" in p for p in problems) == 2


def test_too_many_red_flags(tmp_path: Path) -> None:
    ids = [f"rf.rabbit.r{i}" for i in range(9)]
    files = {
        "clinical/rules/rabbit.red_flags.json": rule_file(
            "rabbit", "red_flags", [red_flag(i) for i in ids]
        ),
        "clinical/vignettes/rabbit.red_flags.vignettes.json": vignettes(
            "rabbit.red_flags",
            [
                case("none", dict.fromkeys(ids, False), "monitor", []),
                case("all", dict.fromkeys(ids, True), "emergency", ids),
            ],
        ),
    }
    assert problems_for(tmp_path, files) == ["rabbit.red_flags.json: 9 red flags, limit 8"]


def test_expert_opinion_only_draft_must_leave_numbers_null(tmp_path: Path) -> None:
    files = good_files() | {
        "clinical/rules/rabbit.anomaly.json": rule_file(
            "rabbit",
            "anomaly",
            [
                anomaly("an.rabbit.invented", {"hours": 24}),
                anomaly("an.rabbit.cited", {"hours": 24}, ["src_a"]),
                anomaly("an.rabbit.pending", {"hours": None}),
            ],
        )
    }
    report = cc.check(make_repo(tmp_path, files))
    assert any("an.rabbit.invented has numbers but its only evidence" in p for p in report.problems)
    assert not any("an.rabbit.cited has numbers" in p for p in report.problems)
    # Anomaly rules with every number set need vignettes; pending ones are info only.
    assert any("an.rabbit.cited has no vignette where it triggers" in p for p in report.problems)
    assert any("an.rabbit.pending: numbers pending review" in i for i in report.info)


def test_every_red_flag_needs_trigger_and_non_trigger_vignettes(tmp_path: Path) -> None:
    files = good_files()
    files["clinical/vignettes/rabbit.red_flags.vignettes.json"]["cases"] = [
        case("a", {"rf.rabbit.a": True}, "emergency", ["rf.rabbit.a"])
    ]
    assert problems_for(tmp_path, files) == [
        "rabbit.red_flags: rf.rabbit.a has no vignette where it does not trigger"
    ]
    files["clinical/vignettes/rabbit.red_flags.vignettes.json"]["cases"] = [
        case("none", {"rf.rabbit.a": False}, "monitor", [])
    ]
    assert problems_for(tmp_path, files) == [
        "rabbit.red_flags: rf.rabbit.a has no vignette where it triggers"
    ]


def anomaly_case(cid: str, triggered: list[str]) -> dict[str, Any]:
    return {
        "id": cid,
        "description": cid,
        "now": "2026-12-31T20:00",
        "observations": [
            {"metric": "food_intake", "value": 0, "unit": "scale3", "at": "2026-12-31T19:00"}
        ],
        "expect": {"level": "emergency" if triggered else "none", "triggered": triggered},
    }


def test_anomaly_vignettes(tmp_path: Path) -> None:
    rules = rule_file("rabbit", "anomaly", [anomaly("an.rabbit.a", {"hours": 12}, ["src_a"])])
    files = good_files() | {"clinical/rules/rabbit.anomaly.json": rules}
    path = "clinical/vignettes/rabbit.anomaly.vignettes.json"
    files[path] = vignettes("rabbit.anomaly", [anomaly_case("hit", ["an.rabbit.a"])])
    assert problems_for(tmp_path, files) == [
        "rabbit.anomaly: an.rabbit.a has no vignette where it does not trigger"
    ]
    files[path]["cases"].append(anomaly_case("miss", []))
    assert problems_for(tmp_path, files) == []
    # Red-flag style answers in an anomaly file, and the reverse, are refused.
    files[path]["cases"].append(case("wrong", {"an.rabbit.a": True}, "emergency", []))
    assert "rabbit.anomaly.vignettes.json: wrong must use now and observations" in problems_for(
        tmp_path, files
    )
    files[path]["cases"].pop()
    files["clinical/vignettes/rabbit.red_flags.vignettes.json"]["cases"].append(
        anomaly_case("obs", [])
    )
    assert "rabbit.red_flags.vignettes.json: obs must use answers" in problems_for(tmp_path, files)


def test_follow_up_entry(tmp_path: Path) -> None:
    files = good_files()
    report = cc.check(make_repo(tmp_path, files))
    assert report.problems == []
    assert "rabbit.red_flags.json: follow_up hours pending review" in report.info

    files["clinical/rules/rabbit.red_flags.json"]["follow_up"] = follow_up(24)
    assert problems_for(tmp_path, files) == [
        "rabbit.red_flags.json: follow_up has hours but its only evidence is "
        "expert_opinion_required; leave it null for the review panel"
    ]
    files["clinical/rules/rabbit.red_flags.json"]["follow_up"] = follow_up(24, ["src_a"])
    assert problems_for(tmp_path, files) == []

    # Required for red flags, refused elsewhere.
    del files["clinical/rules/rabbit.red_flags.json"]["follow_up"]
    assert any("follow_up" in p for p in problems_for(tmp_path, files))
    anomaly_file = rule_file("rabbit", "anomaly", [anomaly("an.rabbit.a", {"hours": None})])
    anomaly_file["follow_up"] = follow_up()
    files = good_files() | {"clinical/rules/rabbit.anomaly.json": anomaly_file}
    assert any("rabbit.anomaly.json" in p for p in problems_for(tmp_path, files))


def test_rules_without_any_vignette_file(tmp_path: Path) -> None:
    files = {"clinical/rules/rabbit.red_flags.json": GOOD_RULES}
    assert len(problems_for(tmp_path, files)) == 2


def test_vignette_file_problems(tmp_path: Path) -> None:
    files = good_files()
    bad = vignettes(
        "rabbit.red_flags",
        [
            case("none", {"rf.rabbit.a": False, "rf.rabbit.zzz": False}, "monitor", []),
            case("none", {"rf.rabbit.a": True}, "emergency", ["rf.rabbit.a", "rf.rabbit.y"]),
        ],
    )
    bad["file_id"] = "wrong.vignettes"
    files["clinical/vignettes/rabbit.red_flags.vignettes.json"] = bad
    files["clinical/vignettes/ghost.vignettes.json"] = vignettes(
        "ghost.red_flags", [case("x", {}, "monitor", [])]
    ) | {"file_id": "ghost.vignettes"}
    problems = problems_for(tmp_path, files)
    assert (
        "rabbit.red_flags.vignettes.json: file_id must be 'rabbit.red_flags.vignettes'" in problems
    )
    assert "rabbit.red_flags.vignettes.json: duplicate case id none" in problems
    assert "rabbit.red_flags.vignettes.json: none names unknown rule rf.rabbit.zzz" in problems
    assert "rabbit.red_flags.vignettes.json: none names unknown rule rf.rabbit.y" in problems
    assert "ghost.vignettes.json: rules_file 'ghost.red_flags' does not exist" in problems


def test_life_stages_schema(tmp_path: Path) -> None:
    life = json.loads((REPO / "clinical/species/life_stages.json").read_text(encoding="utf-8"))
    files = good_files() | {"clinical/species/life_stages.json": life}
    assert problems_for(tmp_path, files) == []

    approved = copy.deepcopy(life) | {"review_status": "vet_approved"}
    files["clinical/species/life_stages.json"] = approved
    problems = problems_for(tmp_path, files)
    # Approval needs reviewers, a date and every age number.
    assert any("$.reviewed_by" in p for p in problems)
    assert any("adult_from_months" in p for p in problems)
