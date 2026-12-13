"""Build the training sets for the photo quality and pet locator models.

Inputs (downloaded by `open_images` and `vizwiz`):
    data/open_images/{meta,images}
    data/vizwiz/{annotations,train/train,val/val}
Outputs (never in Git):
    data/prepared/photo_quality/{images/,manifest.csv}
    data/prepared/pet_locator/{images/,manifest.csv}

Splits are fixed by a hash of the source image id, so every variant of one
photo lands in the same split (ML_PIPELINE step 5). VizWiz's own `val` set
never touches training: it is the external test set of real phone photos.

Usage (PowerShell, after scripts/env.ps1):
    uv run --project ml python -m tancare_ml.prepare
"""

from __future__ import annotations

import csv
import hashlib
import io
import sys
from collections import defaultdict
from collections.abc import Iterable
from concurrent.futures import ThreadPoolExecutor
from dataclasses import asdict, dataclass, fields
from pathlib import Path

from PIL import Image

from tancare_ml import degrade
from tancare_ml.open_images import Box, ImageInfo, Label, read_boxes, read_images, read_labels
from tancare_ml.paths import data_dir
from tancare_ml.vizwiz import QualityLabel, load_labels

SIZE = 224
SPECIES = ("rabbit", "hamster", "guinea_pig")
# Share of VizWiz training photos used as "no pet" examples for the locator.
NEGATIVES_PER_PET = 1.0


def bucket(source_id: str) -> int:
    """0-99, stable for a given id."""
    return int.from_bytes(hashlib.sha256(source_id.encode()).digest()[:4], "big") % 100


def pet_split(image_id: str) -> str:
    """80/10/10 train/val/test for Open Images photos."""
    b = bucket(image_id)
    return "train" if b < 80 else "val" if b < 90 else "test"


def vizwiz_split(image: str, official: str) -> str:
    """VizWiz `train` gives train/val (90/10); VizWiz `val` is the external test."""
    if official == "val":
        return "external_test"
    return "train" if bucket(image) < 90 else "val"


def negative_split(image: str, official: str) -> str:
    """Locator "no pet" photos: 80/10/10 like the pets, so test holds both classes."""
    if official == "val":
        return "external_test"
    return pet_split(image)


def largest_box(boxes: Iterable[Box]) -> Box | None:
    """The biggest single-animal box, else the biggest group box."""
    candidates = list(boxes)
    singles = [b for b in candidates if not b.is_group]
    pool = singles or candidates
    if not pool:
        return None
    return max(pool, key=lambda b: (b.x_max - b.x_min) * (b.y_max - b.y_min))


def image_species(boxes: list[Box], labels: list[Label]) -> str | None:
    """One species per photo; photos showing two of our species are skipped."""
    names = {b.species for b in boxes} | {label.species for label in labels}
    return names.pop() if len(names) == 1 else None


def choose_flaw(image_id: str, has_box: bool) -> str:
    """The synthetic flaw for this photo's degraded copy."""
    options = list(degrade.FLAWS if has_box else ("blur", "dark", "bright"))
    return options[int(degrade.seeded(image_id, "flaw").integers(len(options)))]


@dataclass(frozen=True)
class QualityRow:
    """One training photo for the photo quality model."""

    file: str
    split: str
    source: str
    source_id: str
    blur: int
    dark: int
    bright: int
    framing: int


@dataclass(frozen=True)
class LocatorRow:
    """One training photo for the pet locator."""

    file: str
    split: str
    source: str
    present: int
    species: int  # index into SPECIES, -1 when no pet
    has_box: int
    cx: float
    cy: float
    w: float
    h: float


def quality_row_from_vizwiz(label: QualityLabel, file: str, split: str) -> QualityRow:
    """Majority-vote flaws; VizWiz framing means the object is cut off."""
    return QualityRow(
        file=file,
        split=split,
        source="vizwiz",
        source_id=label.image,
        blur=int(label.blur),
        dark=int(label.dark),
        bright=int(label.bright),
        framing=int(label.framing),
    )


def locator_row(
    file: str, split: str, species: str | None, box: Box | None, rotation: int
) -> LocatorRow:
    """Locator target. Boxes of rotated photos are not trusted and dropped."""
    if species is None:
        return LocatorRow(file, split, "vizwiz", 0, -1, 0, 0.0, 0.0, 0.0, 0.0)
    usable = box if box is not None and rotation == 0 else None
    if usable is None:
        return LocatorRow(
            file, split, "open_images", 1, SPECIES.index(species), 0, 0.0, 0.0, 0.0, 0.0
        )
    return LocatorRow(
        file=file,
        split=split,
        source="open_images",
        present=1,
        species=SPECIES.index(species),
        has_box=1,
        cx=(usable.x_min + usable.x_max) / 2,
        cy=(usable.y_min + usable.y_max) / 2,
        w=usable.x_max - usable.x_min,
        h=usable.y_max - usable.y_min,
    )


def is_complete_jpeg(path: Path) -> bool:
    """True when the file starts and ends with JPEG markers.

    An interrupted run can leave files of the right size full of zeros.
    """
    if not path.exists():
        return False
    data = path.read_bytes()
    return data[:2] == b"\xff\xd8" and data.rstrip(b"\x00")[-2:] == b"\xff\xd9"


def _atomic_write(target: Path, data: bytes) -> None:
    partial = target.with_name(target.name + ".part")
    partial.write_bytes(data)
    partial.replace(target)


def save_small(image: Image.Image, target: Path) -> None:
    """Resize to SIZE x SIZE and save without metadata, never half-written."""
    small = image.convert("RGB").resize((SIZE, SIZE), Image.Resampling.BILINEAR)
    buffer = io.BytesIO()
    small.save(buffer, format="JPEG", quality=95)
    _atomic_write(target, buffer.getvalue())


def shrink_file(source: Path, target: Path) -> None:
    """Like [save_small] for a JPEG on disk, decoding at reduced size."""
    if is_complete_jpeg(target):
        return
    with Image.open(source) as opened:
        opened.draft("RGB", (SIZE * 2, SIZE * 2))
        save_small(opened, target)


def write_manifest(path: Path, rows: list[QualityRow] | list[LocatorRow], kind: type) -> None:
    names = [f.name for f in fields(kind)]
    with path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=names)
        writer.writeheader()
        for row in rows:
            writer.writerow(asdict(row))


@dataclass
class _Output:
    quality_dir: Path
    locator_dir: Path
    quality: list[QualityRow]
    locator: list[LocatorRow]


def _add_pet(out: _Output, oi_root: Path, info: ImageInfo, boxes: list[Box], species: str) -> None:
    """A clean and a degraded copy for quality; the clean one for the locator."""
    source = oi_root / "images" / f"{info.image_id}.jpg"
    split = pet_split(info.image_id)
    box = largest_box(boxes)
    trusted = box if info.rotation == 0 else None
    with Image.open(source) as opened:
        photo = opened.convert("RGB")
    clean = f"oi_{info.image_id}.jpg"
    for folder in (out.quality_dir, out.locator_dir):
        if not is_complete_jpeg(folder / "images" / clean):
            save_small(photo, folder / "images" / clean)
    out.quality.append(QualityRow(clean, split, "open_images", info.image_id, 0, 0, 0, 0))
    out.locator.append(locator_row(clean, split, species, box, info.rotation))

    flaw = choose_flaw(info.image_id, trusted is not None)
    frac = (
        None
        if trusted is None
        else degrade.FracBox(trusted.x_min, trusted.y_min, trusted.x_max, trusted.y_max)
    )
    flawed_name = f"oi_{info.image_id}_{flaw}.jpg"
    if not is_complete_jpeg(out.quality_dir / "images" / flawed_name):
        flawed = degrade.degrade(photo, flaw, degrade.seeded(info.image_id, flaw), frac)
        if flawed is None:
            return
        save_small(flawed, out.quality_dir / "images" / flawed_name)
    flags = {f: int(f == flaw) for f in degrade.FLAWS}
    out.quality.append(
        QualityRow(flawed_name, split, "open_images_synthetic", info.image_id, **flags)
    )


def _add_vizwiz(out: _Output, vizwiz_root: Path, negative_share: float) -> int:
    """Real photo flaws for quality; a share of them as "no pet" locator rows."""
    negatives = 0
    jobs: list[tuple[Path, Path]] = []
    for official in ("train", "val"):
        for flaw_label in load_labels(vizwiz_root / "annotations" / f"{official}.json"):
            source = vizwiz_root / official / official / flaw_label.image
            target = out.quality_dir / "images" / f"vw_{flaw_label.image}"
            if source.exists():
                jobs.append((source, target))
    with ThreadPoolExecutor(max_workers=8) as pool:
        for done, _ in enumerate(pool.map(lambda job: shrink_file(*job), jobs), start=1):
            if done % 2000 == 0:
                print(f"vizwiz {done}/{len(jobs)}", file=sys.stderr)
    for official in ("train", "val"):
        for flaw_label in load_labels(vizwiz_root / "annotations" / f"{official}.json"):
            name = f"vw_{flaw_label.image}"
            target = out.quality_dir / "images" / name
            if not is_complete_jpeg(target):
                continue
            split = vizwiz_split(flaw_label.image, official)
            out.quality.append(quality_row_from_vizwiz(flaw_label, name, split))
            if bucket("neg" + flaw_label.image) < 100 * negative_share:
                copy = out.locator_dir / "images" / name
                if not is_complete_jpeg(copy):
                    _atomic_write(copy, target.read_bytes())
                out.locator.append(
                    locator_row(name, negative_split(flaw_label.image, official), None, None, 0)
                )
                negatives += 1
    return negatives


def build(root: Path | None = None) -> dict[str, int]:
    """Build both training sets. Existing images are reused."""
    data = root or data_dir()
    oi_root = data / "open_images"
    boxes_by_image: dict[str, list[Box]] = defaultdict(list)
    for box in read_boxes(oi_root / "meta" / "boxes.csv"):
        boxes_by_image[box.image_id].append(box)
    labels_by_image: dict[str, list[Label]] = defaultdict(list)
    for label in read_labels(oi_root / "meta" / "labels.csv"):
        labels_by_image[label.image_id].append(label)
    out = _Output(data / "prepared" / "photo_quality", data / "prepared" / "pet_locator", [], [])
    for folder in (out.quality_dir / "images", out.locator_dir / "images"):
        folder.mkdir(parents=True, exist_ok=True)

    infos = read_images(oi_root / "meta" / "images.csv")
    for n, info in enumerate(infos, start=1):
        boxes = boxes_by_image[info.image_id]
        species = image_species(boxes, labels_by_image[info.image_id])
        # Photos with a stored rotation are skipped (28 of 2883): whether the
        # mirror already applied it cannot be told, and a sideways photo with
        # an upright box would teach the wrong thing.
        usable = info.rotation == 0 and (oi_root / "images" / f"{info.image_id}.jpg").exists()
        if species is not None and usable:
            _add_pet(out, oi_root, info, boxes, species)
        if n % 500 == 0:
            print(f"pets {n}/{len(infos)}", file=sys.stderr)

    # About as many "no pet" photos as pet photos.
    pets = sum(1 for r in out.locator if r.present)
    vizwiz_photos = 23431 + 7750
    negatives = _add_vizwiz(
        out, data / "vizwiz", min(1.0, NEGATIVES_PER_PET * pets / vizwiz_photos)
    )
    write_manifest(out.quality_dir / "manifest.csv", out.quality, QualityRow)
    write_manifest(out.locator_dir / "manifest.csv", out.locator, LocatorRow)
    return {"quality": len(out.quality), "locator": len(out.locator), "negatives": negatives}


def main() -> int:
    print(build())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
