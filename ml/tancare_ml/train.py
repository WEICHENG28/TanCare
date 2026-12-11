"""Train, evaluate and export the two non-diagnostic models (ADR 0010).

- `photo_quality`: four independent flags (blur, dark, bright, framing) so
  the app can ask for a better photo. It never says anything about illness.
- `pet_locator`: is there a rabbit, hamster or guinea pig, which one, and
  where (one box). Used to crop and to check framing; never for illness.

Steps follow ML_PIPELINE section 2: fixed seed, frozen-then-fine-tuned
MobileNetV3-Small, thresholds set on the validation split, external test,
INT8 LiteRT export compared with the float model.

Usage (PowerShell, after scripts/env.ps1):
    uv run --project ml --group train python -m tancare_ml.train photo_quality
    uv run --project ml --group train python -m tancare_ml.train pet_locator
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import math
import subprocess
import sys
import time
from collections.abc import Callable
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

import keras
import numpy as np
import tensorflow as tf

from tancare_ml import metrics
from tancare_ml.degrade import FLAWS
from tancare_ml.paths import data_dir, models_dir
from tancare_ml.prepare import SIZE, SPECIES, is_complete_jpeg

SEED = 42
BATCH = 32
VERSION = "v0"
# Thresholds aim at this sensitivity on the validation split: a missed flaw
# means a useless photo, a false alarm only a retake.
TARGET_SENSITIVITY = 0.9
# INT8 may not move a metric by more than this (ML_PIPELINE step 9).
QUANT_TOLERANCE = 0.02
REPORTS = Path(__file__).resolve().parents[1] / "reports"


@dataclass
class Split:
    """File paths and targets of one split."""

    files: list[str] = field(default_factory=list)
    targets: list[list[float]] = field(default_factory=list)


def _sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def _commit() -> str:
    try:
        out = subprocess.run(
            ["git", "rev-parse", "HEAD"],  # noqa: S607
            capture_output=True,
            text=True,
            check=True,
            cwd=Path(__file__).parent,
        )
    except (OSError, subprocess.CalledProcessError):
        return "unknown"
    return out.stdout.strip()


def read_manifest(module: str) -> tuple[Path, dict[str, Split]]:
    """Rows of `data/prepared/<module>/manifest.csv`, grouped by split."""
    root = data_dir("prepared", module)
    splits: dict[str, Split] = {}
    with (root / "manifest.csv").open(encoding="utf-8", newline="") as handle:
        for row in csv.DictReader(handle):
            split = splits.setdefault(row["split"], Split())
            split.files.append(str(root / "images" / row["file"]))
            if module == "photo_quality":
                split.targets.append([float(row[f]) for f in FLAWS])
            else:
                split.targets.append(
                    [
                        float(row["present"]),
                        float(row["species"]),
                        float(row["has_box"]),
                        float(row["cx"]),
                        float(row["cy"]),
                        float(row["w"]),
                        float(row["h"]),
                    ]
                )
    broken = [f for split in splits.values() for f in split.files if not is_complete_jpeg(Path(f))]
    if broken:
        msg = f"{len(broken)} broken images, e.g. {broken[0]}; rerun tancare_ml.prepare"
        raise SystemExit(msg)
    return root / "manifest.csv", splits


def _load(path: tf.Tensor) -> tf.Tensor:
    image = tf.io.decode_jpeg(tf.io.read_file(path), channels=3)
    image = tf.image.resize(image, (SIZE, SIZE))
    return tf.cast(image, tf.float32)


def quality_dataset(split: Split, *, training: bool) -> tf.data.Dataset:
    """(image, flags). Only flips: colour changes would change the labels."""
    data = tf.data.Dataset.from_tensor_slices(
        (split.files, np.asarray(split.targets, dtype=np.float32))
    )
    if training:
        data = data.shuffle(len(split.files), seed=SEED, reshuffle_each_iteration=True)

    def load(path: tf.Tensor, target: tf.Tensor) -> tuple[tf.Tensor, tf.Tensor]:
        image = _load(path)
        if training:
            image = tf.image.random_flip_left_right(image, seed=SEED)
        return image, target

    return data.map(load, num_parallel_calls=tf.data.AUTOTUNE).batch(BATCH).prefetch(2)


def locator_dataset(split: Split, *, training: bool) -> tf.data.Dataset:
    """(image, targets, sample weights). Species and box losses only count
    where they are known."""
    t = np.asarray(split.targets, dtype=np.float32)
    present, species, has_box, box = t[:, 0:1], t[:, 1], t[:, 2], t[:, 3:7]
    targets = {
        "present": present,
        "species": np.clip(species, 0, None).astype(np.int32),
        "box": box,
    }
    weights = {
        "present": np.ones(len(t), dtype=np.float32),
        "species": (species >= 0).astype(np.float32),
        "box": has_box,
    }
    data = tf.data.Dataset.from_tensor_slices((split.files, targets, weights))
    if training:
        data = data.shuffle(len(split.files), seed=SEED, reshuffle_each_iteration=True)

    def load(
        path: tf.Tensor, target: dict[str, tf.Tensor], weight: dict[str, tf.Tensor]
    ) -> tuple[tf.Tensor, dict[str, tf.Tensor], dict[str, tf.Tensor]]:
        image = _load(path)
        if training:
            flip = tf.random.uniform(()) < 0.5
            image = tf.cond(flip, lambda: tf.image.flip_left_right(image), lambda: image)
            cx, cy, w, h = tf.unstack(target["box"])
            target = {**target, "box": tf.stack([tf.where(flip, 1 - cx, cx), cy, w, h])}
        return image, target, weight

    return data.map(load, num_parallel_calls=tf.data.AUTOTUNE).batch(BATCH).prefetch(2)


def _backbone() -> tuple[keras.Model, keras.KerasTensor, keras.KerasTensor]:
    inputs = keras.Input((SIZE, SIZE, 3), name="image")
    base = keras.applications.MobileNetV3Small(
        input_shape=(SIZE, SIZE, 3),
        include_top=False,
        weights="imagenet",
        pooling="avg",
        include_preprocessing=True,
    )
    base.trainable = False
    # BatchNorm stays in inference mode, also while fine-tuning.
    features = keras.layers.Dropout(0.2)(base(inputs, training=False))
    return base, inputs, features


def build_quality_model() -> tuple[keras.Model, keras.Model]:
    base, inputs, features = _backbone()
    flaws = keras.layers.Dense(len(FLAWS), activation="sigmoid", name="flaws")(features)
    return keras.Model(inputs, flaws, name="photo_quality"), base


def build_locator_model() -> tuple[keras.Model, keras.Model]:
    base, inputs, features = _backbone()
    outputs = {
        "present": keras.layers.Dense(1, activation="sigmoid", name="present")(features),
        "species": keras.layers.Dense(len(SPECIES), activation="softmax", name="species")(features),
        "box": keras.layers.Dense(4, activation="sigmoid", name="box")(features),
    }
    return keras.Model(inputs, outputs, name="pet_locator"), base


def _compile(model: keras.Model, module: str, rate: float) -> None:
    optimizer = keras.optimizers.Adam(rate)
    if module == "photo_quality":
        model.compile(optimizer=optimizer, loss="binary_crossentropy")
    else:
        model.compile(
            optimizer=optimizer,
            loss={
                "present": "binary_crossentropy",
                "species": "sparse_categorical_crossentropy",
                "box": keras.losses.Huber(delta=0.1),
            },
            loss_weights={"present": 1.0, "species": 1.0, "box": 5.0},
        )


def train(module: str, splits: dict[str, Split], epochs_head: int, epochs_fine: int) -> keras.Model:
    """Frozen backbone first, then the whole network at a lower rate."""
    keras.utils.set_random_seed(SEED)
    make = quality_dataset if module == "photo_quality" else locator_dataset
    model, base = build_quality_model() if module == "photo_quality" else build_locator_model()
    train_data = make(splits["train"], training=True)
    val_data = make(splits["val"], training=False)
    _compile(model, module, 1e-3)
    model.fit(train_data, validation_data=val_data, epochs=epochs_head, verbose=2)
    base.trainable = True
    _compile(model, module, 1e-4)
    stop = keras.callbacks.EarlyStopping(patience=2, restore_best_weights=True)
    model.fit(train_data, validation_data=val_data, epochs=epochs_fine, verbose=2, callbacks=[stop])
    return model


Predictor = Callable[[Split], Any]


def keras_predictor(model: keras.Model, module: str) -> Predictor:
    make = quality_dataset if module == "photo_quality" else locator_dataset

    def predict(split: Split) -> Any:
        return model.predict(make(split, training=False), verbose=0)

    return predict


def tflite_predictor(path: Path, module: str) -> Predictor:
    """Runs the exported model one photo at a time, like the phone would.

    Uses the reference kernels: desktop XNNPACK rejects the INT8 graph, so
    delegate support must be checked on a phone before the app uses it
    (ADR 0010).
    """
    interpreter = tf.lite.Interpreter(
        model_path=str(path),
        experimental_op_resolver_type=(
            tf.lite.experimental.OpResolverType.BUILTIN_WITHOUT_DEFAULT_DELEGATES
        ),
    )
    interpreter.allocate_tensors()
    image_input = interpreter.get_input_details()[0]["index"]
    outputs = interpreter.get_output_details()

    def predict(split: Split) -> Any:
        rows: list[list[np.ndarray]] = []
        for file in split.files:
            image = _load(tf.constant(file)).numpy()[None]
            interpreter.set_tensor(image_input, image)
            interpreter.invoke()
            rows.append([interpreter.get_tensor(o["index"])[0] for o in outputs])
        if module == "photo_quality":
            return np.stack([r[0] for r in rows])
        by_size = sorted(range(len(outputs)), key=lambda i: outputs[i]["shape"][-1])
        present = np.stack([r[by_size[0]] for r in rows])
        species = np.stack([r[by_size[1]] for r in rows])
        box = np.stack([r[by_size[2]] for r in rows])
        return {"present": present, "species": species, "box": box}

    return predict


def quality_thresholds(model: Predictor, val: Split) -> dict[str, float]:
    scores = np.asarray(model(val))
    labels = np.asarray(val.targets)
    return {
        flaw: metrics.threshold_for_sensitivity(labels[:, i], scores[:, i], TARGET_SENSITIVITY)
        for i, flaw in enumerate(FLAWS)
    }


def evaluate_quality(
    model: Predictor, split: Split, thresholds: dict[str, float]
) -> dict[str, Any]:
    scores = np.asarray(model(split))
    labels = np.asarray(split.targets)
    result: dict[str, Any] = {"n": len(split.files)}
    flagged = np.zeros(len(labels), dtype=bool)
    for i, flaw in enumerate(FLAWS):
        report = metrics.binary_report(labels[:, i], scores[:, i], thresholds[flaw])
        flagged |= scores[:, i] >= thresholds[flaw]
        result[flaw] = {
            "auroc": report.auroc,
            "sensitivity": report.sensitivity.text(),
            "specificity": report.specificity.text(),
        }
    any_flaw = labels.max(axis=1) > 0
    result["any_flaw"] = {
        "sensitivity": metrics.Proportion(
            int((flagged & any_flaw).sum()), int(any_flaw.sum())
        ).text(),
        "specificity": metrics.Proportion(
            int((~flagged & ~any_flaw).sum()), int((~any_flaw).sum())
        ).text(),
        "auroc": metrics.auroc(any_flaw, scores.max(axis=1)),
    }
    return result


def evaluate_locator(model: Predictor, split: Split) -> dict[str, Any]:
    out = model(split)
    t = np.asarray(split.targets)
    present = t[:, 0] > 0
    predicted_present = np.asarray(out["present"]).reshape(-1) >= 0.5
    species_ok = np.asarray(out["species"]).argmax(axis=1) == t[:, 1].astype(int)
    boxed = present & (t[:, 2] > 0)
    ious = metrics.iou(
        metrics.centre_to_corners(np.asarray(out["box"])[boxed]),
        metrics.centre_to_corners(t[boxed, 3:7]),
    )
    return {
        "n": len(split.files),
        "presence_auroc": metrics.auroc(present, np.asarray(out["present"]).reshape(-1)),
        "presence_sensitivity": metrics.Proportion(
            int((predicted_present & present).sum()), int(present.sum())
        ).text(),
        "presence_specificity": metrics.Proportion(
            int((~predicted_present & ~present).sum()), int((~present).sum())
        ).text(),
        "species_accuracy": metrics.Proportion(
            int((species_ok & present).sum()), int(present.sum())
        ).text(),
        "species_accuracy_value": float((species_ok & present).sum() / max(1, present.sum())),
        "box_mean_iou": float(ious.mean()) if ious.size else float("nan"),
        "box_iou_at_least_0_5": metrics.Proportion(int((ious >= 0.5).sum()), int(ious.size)).text(),
    }


def export(model: keras.Model, out: Path, calibration: Split) -> tuple[Path, Path]:
    """Float and INT8 LiteRT files. INT8 uses 200 training photos to calibrate."""
    saved = out / "saved_model"
    model.export(str(saved), format="tf_saved_model", verbose=False)
    converter = tf.lite.TFLiteConverter.from_saved_model(str(saved))
    float_path = out / f"{model.name}_fp32.tflite"
    float_path.write_bytes(converter.convert())

    def representative() -> Any:
        for file in calibration.files[:200]:
            yield [_load(tf.constant(file)).numpy()[None]]

    converter = tf.lite.TFLiteConverter.from_saved_model(str(saved))
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    converter.representative_dataset = representative
    int8_path = out / f"{model.name}_int8.tflite"
    int8_path.write_bytes(converter.convert())
    return float_path, int8_path


def json_safe(value: Any) -> Any:
    """NaN and infinities become null so reports stay valid JSON."""
    if isinstance(value, float) and not math.isfinite(value):
        return None
    if isinstance(value, dict):
        return {k: json_safe(v) for k, v in value.items()}
    if isinstance(value, list | tuple):
        return [json_safe(v) for v in value]
    return value


def quant_gap(module: str, keras_result: dict[str, Any], int8_result: dict[str, Any]) -> float:
    """Largest metric drop from float to INT8; NaN when nothing is comparable."""
    if module == "photo_quality":
        pairs = [(keras_result[k]["auroc"], int8_result[k]["auroc"]) for k in [*FLAWS, "any_flaw"]]
    else:
        pairs = [
            (keras_result[k], int8_result[k])
            for k in ("presence_auroc", "species_accuracy_value", "box_mean_iou")
        ]
    gaps = [abs(a - b) for a, b in pairs if math.isfinite(a) and math.isfinite(b)]
    return max(gaps) if gaps else math.nan


def run(module: str, epochs_head: int, epochs_fine: int) -> dict[str, Any]:
    manifest, splits = read_manifest(module)
    started = time.time()
    model = train(module, splits, epochs_head, epochs_fine)
    out = models_dir(module, VERSION)
    model.save(out / f"{module}.keras")
    float_path, int8_path = export(model, out, splits["train"])
    keras_model = keras_predictor(model, module)
    int8_model = tflite_predictor(int8_path, module)
    test_sets = [s for s in ("test", "external_test") if s in splits]
    record: dict[str, Any] = {
        "module": module,
        "version": VERSION,
        "commit": _commit(),
        "manifest_sha256": _sha256(manifest),
        "seed": SEED,
        "epochs": {"head": epochs_head, "fine": epochs_fine},
        "split_sizes": {k: len(v.files) for k, v in splits.items()},
        "files": {
            "float": float_path.name,
            "int8": int8_path.name,
            "int8_bytes": int8_path.stat().st_size,
        },
    }
    if module == "photo_quality":
        thresholds = quality_thresholds(keras_model, splits["val"])
        record["thresholds"] = thresholds
        record["results"] = {
            s: evaluate_quality(keras_model, splits[s], thresholds) for s in test_sets
        }
        record["results_int8"] = {
            s: evaluate_quality(int8_model, splits[s], thresholds) for s in test_sets
        }
        (out / "thresholds.json").write_text(json.dumps(thresholds, indent=2), encoding="utf-8")
    else:
        record["results"] = {s: evaluate_locator(keras_model, splits[s]) for s in test_sets}
        record["results_int8"] = {s: evaluate_locator(int8_model, splits[s]) for s in test_sets}
    gaps = [quant_gap(module, record["results"][s], record["results_int8"][s]) for s in test_sets]
    gap = max((g for g in gaps if math.isfinite(g)), default=math.nan)
    record["quantization_gap"] = None if math.isnan(gap) else gap
    record["releasable"] = math.isfinite(gap) and gap <= QUANT_TOLERANCE
    record["minutes"] = round((time.time() - started) / 60, 1)
    runs = models_dir("runs")
    stamp = time.strftime("%Y%m%d-%H%M%S")
    (runs / f"{module}-{VERSION}-{stamp}.json").write_text(
        json.dumps(json_safe(record), indent=2, ensure_ascii=False, allow_nan=False),
        encoding="utf-8",
    )
    report_dir = REPORTS / module
    report_dir.mkdir(parents=True, exist_ok=True)
    (report_dir / f"{VERSION}.json").write_text(
        json.dumps(json_safe(record), indent=2, ensure_ascii=False, allow_nan=False),
        encoding="utf-8",
    )
    return record


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("module", choices=["photo_quality", "pet_locator"])
    parser.add_argument("--epochs-head", type=int, default=3)
    parser.add_argument("--epochs-fine", type=int, default=6)
    args = parser.parse_args(argv)
    record = run(args.module, args.epochs_head, args.epochs_fine)
    print(
        json.dumps(json_safe(record), indent=2, ensure_ascii=False, allow_nan=False),
        file=sys.stderr,
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
