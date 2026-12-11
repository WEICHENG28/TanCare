from __future__ import annotations

from collections import Counter
from pathlib import Path

import pytest
from PIL import Image

from tancare_ml import prepare
from tancare_ml.open_images import Box, Label
from tancare_ml.vizwiz import QualityLabel


def box(species: str = "rabbit", size: float = 0.2, *, group: bool = False) -> Box:
    return Box("img", species, 0.1, 0.1 + size, 0.2, 0.2 + size, group, False, False)


def test_splits_are_stable_and_roughly_80_10_10() -> None:
    assert prepare.pet_split("abc") == prepare.pet_split("abc")
    counts = Counter(prepare.pet_split(f"id{i}") for i in range(5000))
    assert 0.77 < counts["train"] / 5000 < 0.83
    assert 0.08 < counts["val"] / 5000 < 0.12
    assert 0.08 < counts["test"] / 5000 < 0.12


def test_vizwiz_val_is_never_trained_on() -> None:
    assert prepare.vizwiz_split("VizWiz_val_00000001.jpg", "val") == "external_test"
    splits = {prepare.vizwiz_split(f"VizWiz_train_{i:08}.jpg", "train") for i in range(200)}
    assert splits == {"train", "val"}


def test_largest_box_prefers_single_animals() -> None:
    small = box(size=0.1)
    big_group = box(size=0.8, group=True)
    assert prepare.largest_box([small, big_group]) == small
    assert prepare.largest_box([big_group]) == big_group
    assert prepare.largest_box([]) is None


def test_image_species_needs_exactly_one_species() -> None:
    assert prepare.image_species([box()], [Label("img", "rabbit")]) == "rabbit"
    assert prepare.image_species([], [Label("img", "guinea_pig")]) == "guinea_pig"
    assert prepare.image_species([box()], [Label("img", "hamster")]) is None
    assert prepare.image_species([], []) is None


def test_choose_flaw_is_stable_and_needs_a_box_for_framing() -> None:
    assert prepare.choose_flaw("x", True) == prepare.choose_flaw("x", True)
    with_box = {prepare.choose_flaw(f"id{i}", True) for i in range(100)}
    without = {prepare.choose_flaw(f"id{i}", False) for i in range(100)}
    assert with_box == {"blur", "dark", "bright", "framing"}
    assert without == {"blur", "dark", "bright"}


def test_locator_rows() -> None:
    negative = prepare.locator_row("n.jpg", "train", None, None, 0)
    assert (negative.present, negative.species, negative.has_box) == (0, -1, 0)

    row = prepare.locator_row("p.jpg", "val", "hamster", box("hamster"), 0)
    assert (row.present, row.species, row.has_box) == (1, 1, 1)
    assert row.cx == pytest.approx(0.2)
    assert row.cy == pytest.approx(0.3)
    assert row.w == pytest.approx(0.2)

    rotated = prepare.locator_row("r.jpg", "val", "rabbit", box(), 90)
    assert (rotated.present, rotated.species, rotated.has_box) == (1, 0, 0)
    label_only = prepare.locator_row("g.jpg", "test", "guinea_pig", None, 0)
    assert (label_only.species, label_only.has_box) == (2, 0)


def test_quality_row_from_vizwiz() -> None:
    label = QualityLabel(
        "a.jpg", blur=True, dark=False, bright=True, framing=False, unrecognizable=True
    )
    row = prepare.quality_row_from_vizwiz(label, "vw_a.jpg", "train")
    assert (row.blur, row.dark, row.bright, row.framing) == (1, 0, 1, 0)
    assert row.source == "vizwiz"


def test_save_small_writes_a_complete_jpeg(tmp_path: Path) -> None:
    target = tmp_path / "a.jpg"
    prepare.save_small(Image.new("RGB", (400, 300), (10, 20, 30)), target)
    assert prepare.is_complete_jpeg(target)
    assert not list(tmp_path.glob("*.part"))
    with Image.open(target) as opened:
        assert opened.size == (prepare.SIZE, prepare.SIZE)


def test_zero_filled_and_truncated_files_are_rejected(tmp_path: Path) -> None:
    good = tmp_path / "good.jpg"
    prepare.save_small(Image.new("RGB", (50, 50)), good)
    zeros = tmp_path / "zeros.jpg"
    zeros.write_bytes(bytes(20_000))
    truncated = tmp_path / "cut.jpg"
    truncated.write_bytes(good.read_bytes()[:100])
    assert not prepare.is_complete_jpeg(zeros)
    assert not prepare.is_complete_jpeg(truncated)
    assert not prepare.is_complete_jpeg(tmp_path / "missing.jpg")


def test_shrink_file_replaces_a_broken_target(tmp_path: Path) -> None:
    source = tmp_path / "source.jpg"
    Image.new("RGB", (900, 600), (200, 0, 0)).save(source)
    target = tmp_path / "small.jpg"
    target.write_bytes(bytes(5_000))
    prepare.shrink_file(source, target)
    assert prepare.is_complete_jpeg(target)


def test_locator_negatives_reach_the_test_split() -> None:
    names = [f"VizWiz_train_{i:08}.jpg" for i in range(300)]
    assert {prepare.negative_split(n, "train") for n in names} == {"train", "val", "test"}
    assert prepare.negative_split("VizWiz_val_00000001.jpg", "val") == "external_test"
