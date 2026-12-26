#!/usr/bin/env python3
"""Packs level_000.gif ... level_100.gif into one image for the mod.

    python3 tools/build_atlas.py <folder with the gifs>

The gifs only pulse in colour, so one frame per level is enough. Colours are
replaced by what the shader needs to tint the liquid to the theme:
red = how much this is liquid, green = liquid shading, blue = glass shading.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

BOUNDS = (143, 32, 558, 1421)       # the vial inside each gif
VIAL, PAD = (104, 348), 2           # size in the atlas, and space around it
COLUMNS, ROWS = 11, 10              # keep in step with vial.frag
LIQUID_LIGHT = 130.0                # brightness of the liquid's main face

source = Path(sys.argv[1])
cell = (VIAL[0] + 2 * PAD, VIAL[1] + 2 * PAD)
atlas = np.zeros((cell[1] * ROWS, cell[0] * COLUMNS, 4), "float32")


def shrink(channel):
    return np.asarray(Image.fromarray(channel.astype("float32")).resize(VIAL, Image.LANCZOS))


for level in range(101):
    frame = np.asarray(Image.open(source / f"level_{level:03}.gif").convert("RGBA").crop(BOUNDS)).astype("float32")
    rgb, alpha = frame[..., :3], frame[..., 3] / 255
    high, low = rgb.max(-1), rgb.min(-1)
    liquid = np.clip(((high - low) / np.maximum(high, 1) - 0.15) / 0.3, 0, 1)
    light = rgb @ np.array([0.299, 0.587, 0.114], "float32")
    planes = [liquid, light / LIQUID_LIGHT / 2 * liquid, light / 255 * (1 - liquid)]
    # Shrink with alpha multiplied in, so the edge does not pick up a halo.
    small_alpha = np.clip(shrink(alpha), 0, 1)
    small = [np.clip(shrink(p * alpha) / np.maximum(small_alpha, 1e-3), 0, 1) for p in planes]
    x, y = level % COLUMNS * cell[0] + PAD, level // COLUMNS * cell[1] + PAD
    atlas[y:y + VIAL[1], x:x + VIAL[0]] = np.dstack(small + [small_alpha])

out = Path(__file__).parent.parent / "payload/modules/batteryvial/vial.webp"
Image.fromarray((atlas * 255 + 0.5).astype("uint8")).save(out, lossless=True, method=4)
print(out.name, f"{cell[0] * COLUMNS}x{cell[1] * ROWS}", f"{out.stat().st_size / 1024:.0f} KiB")
