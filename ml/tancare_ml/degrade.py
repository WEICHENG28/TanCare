"""Synthetic photo flaws for the photo quality model (ADR 0010).

Each function takes a clean RGB photo and returns a degraded copy. All
randomness comes from the given generator, so the same seed gives the same
photo. Strengths are chosen so a person would ask the owner to retake the
photo; mild flaws are left to real data (VizWiz).
"""

from __future__ import annotations

import hashlib
from dataclasses import dataclass

import numpy as np
from PIL import Image, ImageFilter

FLAWS = ("blur", "dark", "bright", "framing")
# The pet counts as badly framed when less than this share of its box is in
# the photo, and the pet covers less than MAX_PET_SHARE_WHEN_FRAMING of the
# photo (a close-up that fills the photo is not a framing flaw).
MAX_VISIBLE_WHEN_FRAMING = 0.45
MAX_PET_SHARE_WHEN_FRAMING = 0.5


@dataclass(frozen=True)
class FracBox:
    """A box as fractions of the image width and height."""

    x_min: float
    y_min: float
    x_max: float
    y_max: float

    @property
    def area(self) -> float:
        return max(0.0, self.x_max - self.x_min) * max(0.0, self.y_max - self.y_min)


def seeded(*parts: str) -> np.random.Generator:
    """A generator seeded from text, stable across runs and machines."""
    digest = hashlib.sha256("|".join(parts).encode()).digest()
    return np.random.default_rng(int.from_bytes(digest[:8], "big"))


def _to_array(image: Image.Image) -> np.ndarray:
    return np.asarray(image.convert("RGB"), dtype=np.float32)


def _to_image(array: np.ndarray) -> Image.Image:
    return Image.fromarray(np.clip(array, 0, 255).astype(np.uint8), "RGB")


def gaussian_blur(image: Image.Image, rng: np.random.Generator) -> Image.Image:
    """Out-of-focus blur, radius 1.2-3% of the short side."""
    radius = float(rng.uniform(0.012, 0.03)) * min(image.size)
    return image.filter(ImageFilter.GaussianBlur(radius=max(radius, 2.5)))


def motion_blur(image: Image.Image, rng: np.random.Generator) -> Image.Image:
    """Camera shake: average of copies shifted along one direction."""
    length = max(6, int(float(rng.uniform(0.02, 0.05)) * min(image.size)))
    angle = float(rng.uniform(0, np.pi))
    dx, dy = np.cos(angle), np.sin(angle)
    array = _to_array(image)
    total = np.zeros_like(array)
    for step in range(length):
        offset = step - length / 2
        total += np.roll(array, (round(offset * dy), round(offset * dx)), axis=(0, 1))
    return _to_image(total / length)


def blur(image: Image.Image, rng: np.random.Generator) -> Image.Image:
    """Either kind of blur."""
    return motion_blur(image, rng) if rng.random() < 0.5 else gaussian_blur(image, rng)


def dark(image: Image.Image, rng: np.random.Generator) -> Image.Image:
    """Under-exposure with the sensor noise a phone adds in low light."""
    array = _to_array(image) / 255.0
    gain = float(rng.uniform(0.07, 0.25))
    gamma = float(rng.uniform(1.2, 1.8))
    dim = np.power(array, gamma) * gain
    noise = rng.normal(0.0, float(rng.uniform(0.005, 0.02)), dim.shape)
    return _to_image((dim + noise) * 255.0)


def bright(image: Image.Image, rng: np.random.Generator) -> Image.Image:
    """Over-exposure: highlights clip to white and contrast is lost."""
    array = _to_array(image) / 255.0
    gain = float(rng.uniform(2.2, 4.0))
    lift = float(rng.uniform(0.15, 0.35))
    return _to_image(np.minimum(1.0, array * gain + lift) * 255.0)


def visible_fraction(box: FracBox, crop: FracBox) -> float:
    """Share of `box` that stays inside `crop`."""
    if box.area <= 0:
        return 0.0
    inside = FracBox(
        max(box.x_min, crop.x_min),
        max(box.y_min, crop.y_min),
        min(box.x_max, crop.x_max),
        min(box.y_max, crop.y_max),
    )
    return inside.area / box.area


def framing_crop(box: FracBox, rng: np.random.Generator, tries: int = 50) -> FracBox | None:
    """A crop (60-85% of each side) that cuts most of the pet out of the photo.

    Returns None when no such crop exists, e.g. when the pet fills the photo.
    """
    for _ in range(tries):
        width = float(rng.uniform(0.6, 0.85))
        height = float(rng.uniform(0.6, 0.85))
        x = float(rng.uniform(0, 1 - width))
        y = float(rng.uniform(0, 1 - height))
        crop = FracBox(x, y, x + width, y + height)
        visible = visible_fraction(box, crop)
        pet_share = visible * box.area / crop.area
        if visible < MAX_VISIBLE_WHEN_FRAMING and pet_share < MAX_PET_SHARE_WHEN_FRAMING:
            return crop
    return None


def apply_crop(image: Image.Image, crop: FracBox) -> Image.Image:
    """Cut `crop` out of the image and scale it back to the original size."""
    w, h = image.size
    pixels = (
        round(crop.x_min * w),
        round(crop.y_min * h),
        round(crop.x_max * w),
        round(crop.y_max * h),
    )
    return image.crop(pixels).resize(image.size, Image.Resampling.BILINEAR)


def degrade(
    image: Image.Image, flaw: str, rng: np.random.Generator, box: FracBox | None = None
) -> Image.Image | None:
    """Apply one flaw. `framing` needs the pet's box and may return None."""
    if flaw == "blur":
        return blur(image, rng)
    if flaw == "dark":
        return dark(image, rng)
    if flaw == "bright":
        return bright(image, rng)
    if flaw == "framing":
        if box is None:
            return None
        crop = framing_crop(box, rng)
        return None if crop is None else apply_crop(image, crop)
    raise ValueError(f"unknown flaw: {flaw}")
