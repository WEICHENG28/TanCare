from __future__ import annotations

import math

import numpy as np
import pytest

from tancare_ml import metrics


def test_proportion_and_wilson_interval() -> None:
    p = metrics.Proportion(8, 10)
    assert p.value == pytest.approx(0.8)
    low, high = p.ci95
    assert low == pytest.approx(0.4902, abs=1e-3)
    assert high == pytest.approx(0.9433, abs=1e-3)
    assert "80.0%" in p.text()
    assert "8/10" in p.text()
    empty = metrics.Proportion(0, 0)
    assert math.isnan(empty.value)
    assert math.isnan(empty.ci95[0])
    assert empty.text() == "n/a (0 cases)"


def test_auroc() -> None:
    assert metrics.auroc(np.array([0, 0, 1, 1]), np.array([0.1, 0.2, 0.8, 0.9])) == 1.0
    assert metrics.auroc(np.array([1, 1, 0, 0]), np.array([0.1, 0.2, 0.8, 0.9])) == 0.0
    assert metrics.auroc(np.array([0, 1]), np.array([0.5, 0.5])) == 0.5
    assert math.isnan(metrics.auroc(np.array([1, 1]), np.array([0.1, 0.2])))


def test_binary_report_and_threshold() -> None:
    labels = np.array([1, 1, 1, 1, 0, 0, 0, 0])
    scores = np.array([0.9, 0.8, 0.6, 0.3, 0.7, 0.2, 0.1, 0.05])
    report = metrics.binary_report(labels, scores, 0.5)
    assert (report.sensitivity.hits, report.sensitivity.total) == (3, 4)
    assert (report.specificity.hits, report.specificity.total) == (3, 4)
    assert metrics.threshold_for_sensitivity(labels, scores, 0.75) == pytest.approx(0.6)
    assert metrics.threshold_for_sensitivity(labels, scores, 1.0) == pytest.approx(0.3)
    assert metrics.threshold_for_sensitivity(np.zeros(3), scores[:3], 0.9) == 0.5


def test_iou_and_box_conversion() -> None:
    a = np.array([[0.0, 0.0, 0.5, 0.5]])
    assert metrics.iou(a, a)[0] == pytest.approx(1.0)
    assert metrics.iou(a, np.array([[0.25, 0.0, 0.75, 0.5]]))[0] == pytest.approx(1 / 3)
    assert metrics.iou(a, np.array([[0.6, 0.6, 0.9, 0.9]]))[0] == 0.0
    corners = metrics.centre_to_corners(np.array([[0.5, 0.5, 0.2, 0.4]]))
    assert corners[0] == pytest.approx([0.4, 0.3, 0.6, 0.7])
