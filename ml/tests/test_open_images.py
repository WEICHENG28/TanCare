from __future__ import annotations

import io
from pathlib import Path

import pytest
from PIL import Image

from tancare_ml import open_images as oi

BOX_HEADER = {
    "ImageID": "",
    "Source": "xclick",
    "LabelName": "",
    "Confidence": "1",
    "XMin": "0.1",
    "XMax": "0.5",
    "YMin": "0.2",
    "YMax": "0.6",
    "IsOccluded": "0",
    "IsTruncated": "1",
    "IsGroupOf": "0",
    "IsDepiction": "0",
    "IsInside": "0",
}


def box_row(image_id: str, label: str, **extra: str) -> dict[str, str]:
    return {**BOX_HEADER, "ImageID": image_id, "LabelName": label, **extra}


def image_row(image_id: str, license_url: str = oi.ALLOWED_LICENSE) -> dict[str, str]:
    return {
        "ImageID": image_id,
        "Subset": "train",
        "OriginalURL": "https://example.org/o.jpg",
        "OriginalLandingURL": f"https://www.flickr.com/photos/a/{image_id}",
        "License": license_url,
        "AuthorProfileURL": "https://www.flickr.com/people/a/",
        "Author": "A. Photographer",
        "Title": "bunny",
        "Rotation": "90.0",
        "Thumbnail300KURL": "https://c1.staticflickr.com/t.jpg",
    }


def test_filter_boxes_keeps_our_species_and_drops_depictions() -> None:
    rows = [
        box_row("a", "/m/06mf6"),
        box_row("b", "/m/03qrc", IsGroupOf="1"),
        box_row("c", "/m/06mf6", IsDepiction="1"),
        box_row("d", "/m/01yrx"),  # cat
    ]
    boxes = oi.filter_boxes(rows)
    assert [(b.image_id, b.species) for b in boxes] == [("a", "rabbit"), ("b", "hamster")]
    assert boxes[0].is_truncated
    assert boxes[1].is_group
    assert boxes[0].x_min == pytest.approx(0.1)


def test_filter_labels_keeps_positive_labels_only() -> None:
    rows = [
        {"ImageID": "g", "Source": "verification", "LabelName": "/m/0gy7v", "Confidence": "1"},
        {"ImageID": "n", "Source": "verification", "LabelName": "/m/0gy7v", "Confidence": "0"},
        {"ImageID": "r", "Source": "verification", "LabelName": "/m/06bs13", "Confidence": "1"},
        {"ImageID": "x", "Source": "verification", "LabelName": "/m/01yrx", "Confidence": "1"},
    ]
    labels = oi.filter_labels(rows)
    assert [(x.image_id, x.species) for x in labels] == [("g", "guinea_pig"), ("r", "rabbit")]


def test_select_images_keeps_wanted_cc_by_2_only() -> None:
    rows = [
        image_row("a"),
        image_row("b", "https://creativecommons.org/licenses/by-nc/2.0/"),
        image_row("z"),
    ]
    images = oi.select_images(rows, {"a", "b"})
    assert [i.image_id for i in images] == ["a"]
    assert images[0].rotation == 90
    assert images[0].author == "A. Photographer"


def test_build_meta_drops_rows_of_images_without_licence(tmp_path: Path) -> None:
    def fetch(url: str) -> list[dict[str, str]]:
        if url == oi.BOX_SOURCES["train"]:
            return [box_row("a", "/m/06mf6"), box_row("b", "/m/06mf6")]
        if url == oi.LABEL_SOURCES["train"]:
            return [{"ImageID": "g", "Source": "v", "LabelName": "/m/0gy7v", "Confidence": "1"}]
        if url == oi.IMAGE_LIST:
            return [
                image_row("a"),
                image_row("b", "https://creativecommons.org/licenses/by-sa/2.0/"),
                image_row("g"),
            ]
        return []

    counts = oi.build_meta(tmp_path, fetch)
    assert counts == {"boxes": 1, "labels": 1, "images": 2, "dropped_licence": 1}
    images = oi.read_images(tmp_path / "images.csv")
    assert {i.image_id for i in images} == {"a", "g"}
    assert all(i.license == oi.ALLOWED_LICENSE for i in images)


def test_prepare_image_rotates_shrinks_and_strips_metadata() -> None:
    source = Image.new("RGB", (3000, 1000), "white")
    exif = Image.Exif()
    exif[0x010F] = "PhoneMaker"  # Make
    buffer = io.BytesIO()
    source.save(buffer, format="JPEG", exif=exif.tobytes())
    image = oi.prepare_image(buffer.getvalue(), rotation=90)
    assert image.size[1] == 1024
    assert abs(image.size[0] - 1024 / 3) <= 1
    out = io.BytesIO()
    image.save(out, format="JPEG")
    with Image.open(io.BytesIO(out.getvalue())) as reopened:
        assert not reopened.getexif()


def test_rotation_blank_or_nan_means_none() -> None:
    assert oi.select_images([{**image_row("a"), "Rotation": "nan"}], {"a"})[0].rotation == 0
    assert oi.select_images([{**image_row("a"), "Rotation": ""}], {"a"})[0].rotation == 0
    assert oi.select_images([{**image_row("a"), "Rotation": "270.0"}], {"a"})[0].rotation == 270


def test_build_meta_reuses_filtered_checkpoints(tmp_path: Path) -> None:
    calls: list[str] = []

    def fetch(url: str) -> list[dict[str, str]]:
        calls.append(url)
        if url == oi.BOX_SOURCES["train"]:
            return [box_row("a", "/m/06mf6")]
        if url == oi.LABEL_SOURCES["train"]:
            return [{"ImageID": "a", "Source": "v", "LabelName": "/m/06bs13", "Confidence": "1"}]
        if url == oi.IMAGE_LIST:
            return [image_row("a")]
        return []

    first = oi.build_meta(tmp_path, fetch)
    calls.clear()
    assert oi.build_meta(tmp_path, fetch) == first
    assert calls == [oi.IMAGE_LIST]
    [box] = oi.read_boxes(tmp_path / "boxes.csv")
    assert box.species == "rabbit"
    assert box.is_truncated
    assert not box.is_group


def test_candidate_urls_fall_back_to_flickr_copies() -> None:
    [info] = oi.select_images([image_row("a")], {"a"})
    assert oi.candidate_urls(info) == [
        f"{oi.IMAGE_HOST}/train/a.jpg",
        "https://c1.staticflickr.com/t.jpg",
        "https://example.org/o.jpg",
    ]


def test_fetch_bytes_raises_when_no_url_answers() -> None:
    with pytest.raises(OSError, match="no URL"):
        oi.fetch_bytes([])
