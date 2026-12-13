"""
Image resizing for the gallery.

Every upload keeps its original and gets two web versions next to it in S3:
  images/<id>/full.webp   longest side <= FULL_MAX   (lightbox, carousel)
  images/<id>/thumb.webp  longest side <= THUMB_MAX  (grids, cards)

Pillow only (no ffmpeg needed for stills). Phone photos are rotated per their EXIF
orientation before resizing, so sideways uploads come out upright.
"""
import io
import logging
from dataclasses import dataclass

from PIL import Image, ImageOps

logger = logging.getLogger(__name__)

FULL_MAX = 1600
THUMB_MAX = 800
FULL_QUALITY = 74
THUMB_QUALITY = 75

# Refuse absurd inputs before decoding (decompression-bomb guard): ~50MP
Image.MAX_IMAGE_PIXELS = 50_000_000


@dataclass
class Variants:
    full: bytes
    thumb: bytes
    width: int
    height: int


def _to_webp(im: Image.Image, max_side: int, quality: int) -> tuple[bytes, int, int]:
    copy = im.copy()
    copy.thumbnail((max_side, max_side), Image.LANCZOS)
    buf = io.BytesIO()
    copy.save(buf, format="WEBP", quality=quality, method=4)
    return buf.getvalue(), copy.width, copy.height


def make_variants(data: bytes) -> Variants:
    """Decode an uploaded image and produce the full + thumb WebP versions."""
    im = Image.open(io.BytesIO(data))
    # JPEG: let libjpeg decode at a reduced scale when the source is huge (much faster)
    im.draft("RGB", (FULL_MAX, FULL_MAX))
    im = ImageOps.exif_transpose(im)
    if im.mode not in ("RGB", "RGBA"):
        im = im.convert("RGBA" if "A" in im.getbands() else "RGB")

    full, w, h = _to_webp(im, FULL_MAX, FULL_QUALITY)
    thumb, _, _ = _to_webp(im, THUMB_MAX, THUMB_QUALITY)
    logger.info(f"Resized image to {w}x{h}: full={len(full)}B thumb={len(thumb)}B (source {len(data)}B)")
    return Variants(full=full, thumb=thumb, width=w, height=h)


def variant_keys(original_key: str) -> tuple[str, str]:
    """images/<id>.jpg -> (images/<id>/full.webp, images/<id>/thumb.webp)"""
    stem = original_key.rsplit(".", 1)[0]
    return f"{stem}/full.webp", f"{stem}/thumb.webp"
