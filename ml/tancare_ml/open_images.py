"""Open Images V7 subset: rabbits, hamsters and guinea pigs (ADR 0010).

Licences (checked 2026-12-10, research_manifest `open_images_v7`):
- annotations: CC BY 4.0 (Google LLC);
- images: listed as CC BY 2.0. Google does not warrant each image, so we
  keep only rows whose `License` is exactly CC BY 2.0 and record the author
  and source of every image for attribution.

Usage (PowerShell, after scripts/env.ps1):
    uv run --project ml python -m tancare_ml.open_images meta
    uv run --project ml python -m tancare_ml.open_images images
"""

from __future__ import annotations

import argparse
import csv
import io
import math
import sys
import urllib.request
from collections.abc import Callable, Iterable, Iterator, Mapping
from concurrent.futures import ThreadPoolExecutor
from dataclasses import asdict, dataclass, fields
from pathlib import Path

from PIL import Image

from tancare_ml.paths import data_dir

BASE = "https://storage.googleapis.com/openimages"
IMAGE_HOST = "https://open-images-dataset.s3.amazonaws.com"

BOX_SOURCES = {
    "train": f"{BASE}/v6/oidv6-train-annotations-bbox.csv",
    "validation": f"{BASE}/v5/validation-annotations-bbox.csv",
    "test": f"{BASE}/v5/test-annotations-bbox.csv",
}
LABEL_SOURCES = {
    "train": f"{BASE}/v7/oidv7-train-annotations-human-imagelabels.csv",
    "validation": f"{BASE}/v7/oidv7-val-annotations-human-imagelabels.csv",
    "test": f"{BASE}/v7/oidv7-test-annotations-human-imagelabels.csv",
}
IMAGE_LIST = f"{BASE}/2018_04/image_ids_and_rotation.csv"

# Boxable classes (oidv7-class-descriptions-boxable.csv).
BOX_CLASSES = {"/m/06mf6": "rabbit", "/m/03qrc": "hamster"}
# Image-level classes (oidv7-class-descriptions.csv). Guinea pig has no boxes.
LABEL_CLASSES = {
    "/m/06mf6": "rabbit",
    "/m/06bs13": "rabbit",  # Domestic rabbit
    "/m/03qrc": "hamster",
    "/m/0gy7v": "guinea_pig",
}
ALLOWED_LICENSE = "https://creativecommons.org/licenses/by/2.0/"
MAX_SIDE = 1024


@dataclass(frozen=True)
class Box:
    """One box, coordinates as fractions of the image size."""

    image_id: str
    species: str
    x_min: float
    x_max: float
    y_min: float
    y_max: float
    is_group: bool
    is_truncated: bool
    is_occluded: bool


@dataclass(frozen=True)
class Label:
    """A human-verified, positive image-level label."""

    image_id: str
    species: str


@dataclass(frozen=True)
class ImageInfo:
    """Source and licence of one image (kept for CC BY attribution)."""

    image_id: str
    subset: str
    license: str
    author: str
    author_url: str
    landing_url: str
    title: str
    rotation: int
    original_url: str = ""
    thumbnail_url: str = ""


def stream_csv(url: str) -> Iterator[dict[str, str]]:
    """Rows of a remote CSV, read as a stream (nothing is written to disk)."""
    request = urllib.request.Request(url, headers={"User-Agent": "tancare-ml"})  # noqa: S310
    with urllib.request.urlopen(request, timeout=120) as response:  # noqa: S310
        yield from csv.DictReader(io.TextIOWrapper(response, encoding="utf-8", newline=""))


def _flag(value: str) -> bool:
    return value.strip() == "1"


def filter_boxes(rows: Iterable[Mapping[str, str]]) -> list[Box]:
    """Boxes of our species; drawings and toys (`IsDepiction`) are dropped."""
    boxes: list[Box] = []
    for row in rows:
        species = BOX_CLASSES.get(row["LabelName"])
        if species is None or _flag(row.get("IsDepiction", "0")):
            continue
        boxes.append(
            Box(
                image_id=row["ImageID"],
                species=species,
                x_min=float(row["XMin"]),
                x_max=float(row["XMax"]),
                y_min=float(row["YMin"]),
                y_max=float(row["YMax"]),
                is_group=_flag(row.get("IsGroupOf", "0")),
                is_truncated=_flag(row.get("IsTruncated", "0")),
                is_occluded=_flag(row.get("IsOccluded", "0")),
            )
        )
    return boxes


def filter_labels(rows: Iterable[Mapping[str, str]]) -> list[Label]:
    """Positive (Confidence 1) human-verified labels of our species."""
    labels: list[Label] = []
    for row in rows:
        species = LABEL_CLASSES.get(row["LabelName"])
        if species is not None and row.get("Confidence", "0").strip() in {"1", "1.0"}:
            labels.append(Label(image_id=row["ImageID"], species=species))
    return labels


def _rotation(value: str) -> int:
    """Stored rotation in degrees; blank or `nan` means none."""
    try:
        degrees = float(value)
    except ValueError:
        return 0
    return 0 if math.isnan(degrees) else int(degrees)


def select_images(rows: Iterable[Mapping[str, str]], wanted: set[str]) -> list[ImageInfo]:
    """Metadata of wanted images whose licence is exactly CC BY 2.0."""
    images: list[ImageInfo] = []
    for row in rows:
        image_id = row["ImageID"]
        if image_id not in wanted or row.get("License", "").strip() != ALLOWED_LICENSE:
            continue
        rotation = _rotation(row.get("Rotation", ""))
        images.append(
            ImageInfo(
                image_id=image_id,
                subset=row["Subset"],
                license=row["License"].strip(),
                author=row.get("Author", ""),
                author_url=row.get("AuthorProfileURL", ""),
                landing_url=row.get("OriginalLandingURL", ""),
                title=row.get("Title", ""),
                rotation=rotation,
                original_url=row.get("OriginalURL", ""),
                thumbnail_url=row.get("Thumbnail300KURL", ""),
            )
        )
    return images


def write_rows(path: Path, rows: Iterable[Box | Label | ImageInfo], kind: type) -> int:
    """Write dataclass rows as CSV; returns the row count."""
    names = [f.name for f in fields(kind)]
    count = 0
    with path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=names)
        writer.writeheader()
        for row in rows:
            writer.writerow(asdict(row))
            count += 1
    return count


def read_boxes(path: Path) -> list[Box]:
    """Read boxes written by [write_rows]."""
    with path.open(encoding="utf-8", newline="") as handle:
        return [
            Box(
                image_id=row["image_id"],
                species=row["species"],
                x_min=float(row["x_min"]),
                x_max=float(row["x_max"]),
                y_min=float(row["y_min"]),
                y_max=float(row["y_max"]),
                is_group=row["is_group"] == "True",
                is_truncated=row["is_truncated"] == "True",
                is_occluded=row["is_occluded"] == "True",
            )
            for row in csv.DictReader(handle)
        ]


def read_labels(path: Path) -> list[Label]:
    """Read labels written by [write_rows]."""
    with path.open(encoding="utf-8", newline="") as handle:
        return [Label(row["image_id"], row["species"]) for row in csv.DictReader(handle)]


def read_images(path: Path) -> list[ImageInfo]:
    """Read `images.csv` written by [build_meta]."""
    with path.open(encoding="utf-8", newline="") as handle:
        return [
            ImageInfo(**{**row, "rotation": int(row["rotation"])})  # type: ignore[arg-type]
            for row in csv.DictReader(handle)
        ]


def build_meta(
    out: Path,
    fetch: Callable[[str], Iterable[Mapping[str, str]]] = stream_csv,
) -> dict[str, int]:
    """Filter the remote annotation files into `out` (boxes, labels, images).

    Filtered boxes and labels are kept as checkpoints (`*_all.csv`), so a
    rerun only streams the image list again.
    """
    boxes_cache = out / "boxes_all.csv"
    labels_cache = out / "labels_all.csv"
    if boxes_cache.exists():
        boxes = read_boxes(boxes_cache)
    else:
        boxes = []
        for split, url in BOX_SOURCES.items():
            split_boxes = filter_boxes(fetch(url))
            print(f"boxes {split}: {len(split_boxes)}", file=sys.stderr)
            boxes += split_boxes
        write_rows(boxes_cache, boxes, Box)
    if labels_cache.exists():
        labels = read_labels(labels_cache)
    else:
        labels = []
        for split, url in LABEL_SOURCES.items():
            split_labels = filter_labels(fetch(url))
            print(f"labels {split}: {len(split_labels)}", file=sys.stderr)
            labels += split_labels
        write_rows(labels_cache, labels, Label)
    wanted = {b.image_id for b in boxes} | {label.image_id for label in labels}
    images = select_images(fetch(IMAGE_LIST), wanted)
    kept = {i.image_id for i in images}
    return {
        "boxes": write_rows(out / "boxes.csv", (b for b in boxes if b.image_id in kept), Box),
        "labels": write_rows(out / "labels.csv", (x for x in labels if x.image_id in kept), Label),
        "images": write_rows(out / "images.csv", images, ImageInfo),
        "dropped_licence": len(wanted - kept),
    }


def prepare_image(raw: bytes, rotation: int, max_side: int = MAX_SIDE) -> Image.Image:
    """Decode, undo the stored rotation, shrink and drop all metadata."""
    with Image.open(io.BytesIO(raw)) as opened:
        image = opened.convert("RGB")
    if rotation:
        image = image.rotate(-rotation, expand=True)
    image.thumbnail((max_side, max_side))
    clean = Image.new("RGB", image.size)
    clean.paste(image)
    return clean


def candidate_urls(info: ImageInfo) -> list[str]:
    """Where to fetch an image, in order.

    The CVDF mirror only holds images that have boxes; images with only an
    image-level label (e.g. guinea pigs) come from the Flickr copies listed
    in the image list. Same photo, same licence.
    """
    urls = [f"{IMAGE_HOST}/{info.subset}/{info.image_id}.jpg"]
    urls += [u for u in (info.thumbnail_url, info.original_url) if u]
    return urls


def fetch_bytes(urls: list[str]) -> bytes:
    """The first URL that answers. Raises the last error if none does."""
    error: OSError = OSError("no URL")
    for url in urls:
        request = urllib.request.Request(url, headers={"User-Agent": "tancare-ml"})  # noqa: S310
        try:
            with urllib.request.urlopen(request, timeout=60) as response:  # noqa: S310
                return bytes(response.read())
        except OSError as failure:
            error = failure
    raise error


def download_one(info: ImageInfo, out: Path) -> bool:
    """Download one image unless it is already there. Returns True if fetched."""
    target = out / f"{info.image_id}.jpg"
    if target.exists():
        return False
    raw = fetch_bytes(candidate_urls(info))
    image = prepare_image(raw, info.rotation)
    partial = target.with_suffix(".part")
    image.save(partial, format="JPEG", quality=92)
    partial.replace(target)
    return True


def download_images(images: list[ImageInfo], out: Path, workers: int = 8) -> tuple[int, int]:
    """Fetch all images in parallel. Returns (fetched, failed)."""
    fetched = failed = 0

    def task(info: ImageInfo) -> bool | None:
        try:
            return download_one(info, out)
        except (OSError, ValueError) as error:
            print(f"failed {info.image_id}: {error}", file=sys.stderr)
            return None

    with ThreadPoolExecutor(max_workers=workers) as pool:
        for done, result in enumerate(pool.map(task, images), start=1):
            if result is None:
                failed += 1
            elif result:
                fetched += 1
            if done % 200 == 0:
                print(f"{done}/{len(images)}", file=sys.stderr)
    return fetched, failed


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("step", choices=["meta", "images"])
    args = parser.parse_args(argv)
    root = data_dir("open_images")
    meta = root / "meta"
    meta.mkdir(exist_ok=True)
    if args.step == "meta":
        print(build_meta(meta))
        return 0
    images_dir = root / "images"
    images_dir.mkdir(exist_ok=True)
    fetched, failed = download_images(read_images(meta / "images.csv"), images_dir)
    print(f"fetched {fetched}, failed {failed}")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
