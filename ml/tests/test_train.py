"""Pure helpers in train.py; skipped where TensorFlow is not installed (CI)."""

from __future__ import annotations

import json
import math

import pytest

pytest.importorskip("tensorflow")

from tancare_ml import train
from tancare_ml.degrade import FLAWS


def test_json_safe_turns_nan_into_null() -> None:
    record = {"a": math.nan, "b": [1.0, math.inf], "c": {"d": 0.5}}
    text = json.dumps(train.json_safe(record), allow_nan=False)
    assert json.loads(text) == {"a": None, "b": [1.0, None], "c": {"d": 0.5}}


def test_quant_gap_ignores_metrics_that_are_not_comparable() -> None:
    keras = {"presence_auroc": math.nan, "species_accuracy_value": 0.9, "box_mean_iou": 0.5}
    int8 = {"presence_auroc": math.nan, "species_accuracy_value": 0.85, "box_mean_iou": 0.49}
    assert train.quant_gap("pet_locator", keras, int8) == pytest.approx(0.05)
    nothing = dict.fromkeys(keras, math.nan)
    assert math.isnan(train.quant_gap("pet_locator", nothing, nothing))


def test_quant_gap_for_quality_uses_every_flaw() -> None:
    keras = {k: {"auroc": 0.9} for k in [*FLAWS, "any_flaw"]}
    int8 = {k: {"auroc": 0.9} for k in keras}
    int8["dark"] = {"auroc": 0.8}
    assert train.quant_gap("photo_quality", keras, int8) == pytest.approx(0.1)
