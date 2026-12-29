#!/usr/bin/env python3
"""Lists enclosed white areas of an opaque sheet so hole seeds can be chosen by eye."""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

sys.path.insert(0, str(Path(__file__).parent))
from import_assets import background  # noqa: E402

sheet, out = Path(sys.argv[1]), Path(sys.argv[2])
rgb = np.array(Image.open(sheet).convert('RGB'))
white = (rgb.min(2) >= 236) & (np.ptp(rgb, 2) <= 12)
bg = background(white, sheet.stem)
lab, n = ndi.label(white & ~bg)
im = rgb.copy()
im[bg] = (120, 200, 255)
im[white & ~bg] = (255, 0, 255)
o = Image.fromarray(im).resize((rgb.shape[1] * 2, rgb.shape[0] * 2), Image.LANCZOS)
d = ImageDraw.Draw(o)
for i, sl in enumerate(ndi.find_objects(lab), 1):
    m = lab[sl] == i
    # background is flat ~253; painted whites are shaded or brighter
    v = rgb[sl][m].astype(float)
    if m.sum() < 24 or v.mean() < 248:
        continue
    dist = ndi.distance_transform_edt(np.pad(m, 1))[1:-1, 1:-1]
    y, x = np.unravel_index(dist.argmax(), dist.shape)
    y, x = y + sl[0].start, x + sl[1].start
    print(sheet.stem, i, (int(x), int(y)), int(m.sum()), round(v.mean(), 1), round(v.std(), 1))
    d.text((2 * x - 6, 2 * y - 6), str(i), fill='black', stroke_width=2, stroke_fill='yellow', font_size=19)
o.save(out)
