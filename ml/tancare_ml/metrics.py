"""Evaluation helpers with no ML framework dependency (ML_PIPELINE step 8)."""

from __future__ import annotations

import math
from dataclasses import dataclass

import numpy as np

Z95 = 1.959964


@dataclass(frozen=True)
class Proportion:
    """A rate with its Wilson 95% confidence interval."""

    hits: int
    total: int

    @property
    def value(self) -> float:
        return self.hits / self.total if self.total else math.nan

    @property
    def ci95(self) -> tuple[float, float]:
        """Wilson score interval."""
        if not self.total:
            return (math.nan, math.nan)
        p = self.value
        n = self.total
        centre = (p + Z95**2 / (2 * n)) / (1 + Z95**2 / n)
        half = Z95 * math.sqrt(p * (1 - p) / n + Z95**2 / (4 * n * n)) / (1 + Z95**2 / n)
        return (max(0.0, centre - half), min(1.0, centre + half))

    def text(self) -> str:
        """`83.1% (95% CI 80.2-85.7%, 412/496)`."""
        if not self.total:
            return "n/a (0 cases)"
        low, high = self.ci95
        return (
            f"{self.value * 100:.1f}% (95% CI {low * 100:.1f}-{high * 100:.1f}%, "
            f"{self.hits}/{self.total})"
        )


def auroc(labels: np.ndarray, scores: np.ndarray) -> float:
    """Area under the ROC curve (ties count half). NaN with one class only."""
    labels = np.asarray(labels).astype(bool)
    scores = np.asarray(scores, dtype=np.float64)
    positives = int(labels.sum())
    negatives = int(labels.size - positives)
    if positives == 0 or negatives == 0:
        return math.nan
    order = np.argsort(scores, kind="mergesort")
    ranks = np.empty(scores.size, dtype=np.float64)
    sorted_scores = scores[order]
    i = 0
    while i < scores.size:
        j = i
        while j + 1 < scores.size and sorted_scores[j + 1] == sorted_scores[i]:
            j += 1
        ranks[order[i : j + 1]] = (i + j) / 2 + 1
        i = j + 1
    rank_sum = float(ranks[labels].sum())
    return (rank_sum - positives * (positives + 1) / 2) / (positives * negatives)


@dataclass(frozen=True)
class BinaryReport:
    """Sensitivity and specificity at one threshold."""

    sensitivity: Proportion
    specificity: Proportion
    auroc: float


def binary_report(labels: np.ndarray, scores: np.ndarray, threshold: float) -> BinaryReport:
    """Sensitivity, specificity and AUROC of `scores >= threshold`."""
    truth = np.asarray(labels).astype(bool)
    predicted = np.asarray(scores) >= threshold
    return BinaryReport(
        sensitivity=Proportion(int((predicted & truth).sum()), int(truth.sum())),
        specificity=Proportion(int((~predicted & ~truth).sum()), int((~truth).sum())),
        auroc=auroc(truth, np.asarray(scores)),
    )


def threshold_for_sensitivity(labels: np.ndarray, scores: np.ndarray, target: float) -> float:
    """The highest threshold whose sensitivity is at least `target`.

    Used on the validation set (ML_PIPELINE step 7). Returns 0.5 when there
    are no positives.
    """
    truth = np.asarray(labels).astype(bool)
    positive_scores = np.sort(np.asarray(scores, dtype=np.float64)[truth])[::-1]
    if positive_scores.size == 0:
        return 0.5
    needed = math.ceil(target * positive_scores.size)
    return float(positive_scores[needed - 1])


def iou(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    """IoU of boxes given as rows of (x_min, y_min, x_max, y_max)."""
    a = np.asarray(a, dtype=np.float64).reshape(-1, 4)
    b = np.asarray(b, dtype=np.float64).reshape(-1, 4)
    x1 = np.maximum(a[:, 0], b[:, 0])
    y1 = np.maximum(a[:, 1], b[:, 1])
    x2 = np.minimum(a[:, 2], b[:, 2])
    y2 = np.minimum(a[:, 3], b[:, 3])
    inter = np.clip(x2 - x1, 0, None) * np.clip(y2 - y1, 0, None)
    area_a = (a[:, 2] - a[:, 0]) * (a[:, 3] - a[:, 1])
    area_b = (b[:, 2] - b[:, 0]) * (b[:, 3] - b[:, 1])
    union = area_a + area_b - inter
    return np.where(union > 0, inter / np.where(union > 0, union, 1), 0.0)


def centre_to_corners(boxes: np.ndarray) -> np.ndarray:
    """(cx, cy, w, h) rows to (x_min, y_min, x_max, y_max) rows."""
    boxes = np.asarray(boxes, dtype=np.float64).reshape(-1, 4)
    cx, cy, w, h = boxes.T
    return np.stack([cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2], axis=1)
