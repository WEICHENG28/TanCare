from __future__ import annotations

import json
from pathlib import Path

from tancare_ml import vizwiz


def test_majority_vote_flags() -> None:
    label = vizwiz.parse_entry(
        {
            "image": "VizWiz_train_00000001.jpg",
            "flaws": {"BLR": 3, "DRK": 2, "BRT": 0, "FRM": 5, "OBS": 4, "ROT": 1, "NON": 0},
            "unrecognizable": 3,
        }
    )
    assert label.image == "VizWiz_train_00000001.jpg"
    assert (label.blur, label.dark, label.bright, label.framing) == (True, False, False, True)
    assert label.unrecognizable


def test_missing_or_odd_fields_count_as_no_flaw() -> None:
    label = vizwiz.parse_entry({"image": "a.jpg", "flaws": "n/a", "unrecognizable": "x"})
    assert not any([label.blur, label.dark, label.bright, label.framing, label.unrecognizable])


def test_load_labels(tmp_path: Path) -> None:
    path = tmp_path / "train.json"
    path.write_text(
        json.dumps([{"image": "a.jpg", "flaws": {"DRK": 4}, "unrecognizable": 0}]),
        encoding="utf-8",
    )
    [label] = vizwiz.load_labels(path)
    assert label.dark
    assert not label.unrecognizable
