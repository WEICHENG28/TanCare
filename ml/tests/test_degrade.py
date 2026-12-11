from __future__ import annotations

import numpy as np
import pytest
from PIL import Image, ImageDraw

from tancare_ml import degrade as dg


def sharp_photo() -> Image.Image:
    image = Image.new("RGB", (200, 160), (120, 140, 160))
    draw = ImageDraw.Draw(image)
    for x in range(0, 200, 10):
        draw.line([(x, 0), (x, 159)], fill=(250, 250, 250), width=2)
    return image


def sharpness(image: Image.Image) -> float:
    gray = np.asarray(image.convert("L"), dtype=np.float32)
    return float(np.abs(np.diff(gray, axis=1)).mean())


def brightness(image: Image.Image) -> float:
    return float(np.asarray(image.convert("L"), dtype=np.float32).mean())


def test_seeded_generator_is_stable() -> None:
    assert dg.seeded("a", "blur").random() == dg.seeded("a", "blur").random()
    assert dg.seeded("a", "blur").random() != dg.seeded("b", "blur").random()


@pytest.mark.parametrize("kind", ["gaussian", "motion"])
def test_blur_removes_edges(kind: str) -> None:
    photo = sharp_photo()
    rng = dg.seeded("x")
    blurred = dg.gaussian_blur(photo, rng) if kind == "gaussian" else dg.motion_blur(photo, rng)
    assert blurred.size == photo.size
    assert sharpness(blurred) < 0.6 * sharpness(photo)


def test_dark_and_bright_move_exposure() -> None:
    photo = sharp_photo()
    assert brightness(dg.dark(photo, dg.seeded("d"))) < 0.35 * brightness(photo)
    assert brightness(dg.bright(photo, dg.seeded("b"))) > 220


def test_visible_fraction() -> None:
    box = dg.FracBox(0.0, 0.0, 0.5, 0.5)
    assert dg.visible_fraction(box, dg.FracBox(0, 0, 1, 1)) == pytest.approx(1.0)
    assert dg.visible_fraction(box, dg.FracBox(0.25, 0, 1, 1)) == pytest.approx(0.5)
    assert dg.visible_fraction(box, dg.FracBox(0.6, 0.6, 1, 1)) == 0.0
    assert dg.visible_fraction(dg.FracBox(0.3, 0.3, 0.3, 0.3), dg.FracBox(0, 0, 1, 1)) == 0.0


def test_framing_crop_cuts_most_of_the_pet_out() -> None:
    box = dg.FracBox(0.05, 0.05, 0.35, 0.35)
    for seed in range(20):
        crop = dg.framing_crop(box, dg.seeded(str(seed)))
        assert crop is not None
        assert dg.visible_fraction(box, crop) < dg.MAX_VISIBLE_WHEN_FRAMING


def test_framing_impossible_when_pet_fills_the_photo() -> None:
    assert dg.framing_crop(dg.FracBox(0, 0, 1, 1), dg.seeded("full")) is None


def test_degrade_dispatch() -> None:
    photo = sharp_photo()
    rng = dg.seeded("z")
    for flaw in ("blur", "dark", "bright"):
        out = dg.degrade(photo, flaw, rng)
        assert out is not None
        assert out.size == photo.size
    assert dg.degrade(photo, "framing", rng) is None
    framed = dg.degrade(photo, "framing", rng, dg.FracBox(0.1, 0.1, 0.3, 0.3))
    assert framed is not None
    assert framed.size == photo.size
    with pytest.raises(ValueError, match="unknown flaw"):
        dg.degrade(photo, "fog", rng)
