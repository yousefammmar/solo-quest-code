#!/usr/bin/env python3
"""Slices the companion sheets into transparent PNGs, 19 for each companion.

    python3 tool/import_assets.py [--kit ..] [--contact docs/contact]

Source sheets are only read. See docs/ASSETS.md for provenance.
"""
import argparse
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from functools import partial
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

CANVAS = 448  # output is CANVAS x CANVAS
PAD = 20      # guaranteed clear margin; feet sit on CANVAS - PAD
BOX = CANVAS - 2 * PAD
EIGHT = np.ones((3, 3), int)

# Enclosed background the edge flood cannot reach: sheet -> [(x, y), ...] seeds.
# Seeds are source pixels inside a white gap (e.g. between arm and torso).
HOLES = json.loads((Path(__file__).parent / 'holes.json').read_text())


# Outline breaks of 1-4 px let the flood into Luffy's white hair in these boxes
# (x, y, w, h). Only there the flood is stopped by gaps up to 2 * LEAK_GAP px.
LEAK_GAP = 2
LEAKS = {'luffy': [(20, 25, 275, 235), (305, 562, 240, 270), (585, 562, 170, 270),
                   (985, 120, 120, 100), (755, 478, 80, 65)]}
# Seeds sit on small areas picked from a preview, so allow a few pixels of slack.
SNAP = 9


# Sheets added after the kit, in tool/extra_sheets. All share one 5 x 4 grid, so
# the cell is enough: a sticker belongs to the cell that holds most of it.
EXTRA = ['mimosa', 'asta', 'yor', 'loid', 'anya', 'mikasa', 'eren']
GRID_X, GRID_Y = [0, 300, 560, 830, 1115, 1402], [0, 288, 566, 845, 1122]


def extra_atlas(poses):
    here = Path(__file__).parent / 'extra_sheets'
    cell = lambda i: [GRID_X[i % 5], GRID_Y[i // 5], GRID_X[i % 5 + 1] - GRID_X[i % 5], GRID_Y[i // 5 + 1] - GRID_Y[i // 5]]
    return {k: {p: {'sheet': str(here / f'{k}.webp'), 'rect': cell(i)} for i, p in enumerate(poses)} for k in EXTRA}


def unmatte(rgb, bg):
    """Solve c = a*f + (1-a)*white on the two-pixel rim beside the background."""
    rgb = rgb.astype(float)
    alpha = np.where(bg, 0.0, 1.0)
    dist, idx = ndi.distance_transform_edt(~bg, return_indices=True)
    rim = (dist > 0) & (dist <= 2.3)
    # nearest pixel at least 2.3px inside gives the unblended foreground colour
    core = dist > 2.3
    _, ci = ndi.distance_transform_edt(~core, return_indices=True)
    f = rgb[ci[0], ci[1]]
    # thin strokes have no core: use the darkest neighbour instead
    far = np.hypot(ci[0] - np.arange(rgb.shape[0])[:, None], ci[1] - np.arange(rgb.shape[1])[None]) > 4
    lum = rgb.sum(2) + bg * 1e4
    k = 5
    pad = np.pad(lum, k // 2, constant_values=1e5)
    win = np.lib.stride_tricks.sliding_window_view(pad, (k, k)).reshape(*lum.shape, -1)
    am = win.argmin(-1)
    yy = np.clip(np.arange(lum.shape[0])[:, None] + am // k - k // 2, 0, lum.shape[0] - 1)
    xx = np.clip(np.arange(lum.shape[1])[None] + am % k - k // 2, 0, lum.shape[1] - 1)
    # dark ink wins over fill colour so the outline never picks up a white halo
    dark = rgb[yy, xx]
    use_dark = far | (dark.sum(2) < f.sum(2) - 60)
    f = np.where(use_dark[..., None], dark, f)
    d = 255 - f
    a = ((255 - rgb) * d).sum(2) / np.maximum((d * d).sum(2), 1)
    alpha[rim] = np.clip(a[rim], 0, 1)
    out = rgb.copy()
    out[rim] = f[rim]
    return out, alpha


def load(kit, sheet):
    im = Image.open(kit / sheet)
    name = Path(sheet).stem
    if im.mode == 'RGBA':
        a = np.array(im).astype(float)
        alpha = a[..., 3] / 255
        # The exported matte carries a haze of alpha<=64 pixels in clipped primaries.
        alpha = np.clip((alpha - 0.28) / 0.60, 0, 1)
        rgb = a[..., :3]
        # Rim colours are clipped too: take them from the nearest solid pixel.
        _, i = ndi.distance_transform_edt(alpha < 1, return_indices=True)
        rim = (alpha > 0) & (alpha < 1)
        rgb[rim] = rgb[i[0], i[1]][rim]
        return rgb, alpha
    rgb = np.array(im.convert('RGB'))
    lo, hi = rgb.min(2), rgb.max(2)
    white = (lo >= 236) & (hi - lo <= 12)
    bg = background(white, name)
    lab, _ = ndi.label(white & ~bg)
    for x, y in HOLES.get(name, []):
        y0, x0 = max(y - SNAP, 0), max(x - SNAP, 0)
        ys, xs = np.nonzero(lab[y0:y + SNAP + 1, x0:x + SNAP + 1])
        if not len(ys):
            sys.exit(f'{name}: no enclosed white near hole seed {(x, y)}')
        i = np.hypot(ys + y0 - y, xs + x0 - x).argmin()
        bg |= lab == lab[ys[i] + y0, xs[i] + x0]
    return unmatte(rgb, bg)


def background(white, name):
    bg = flood(white, 0)
    if name in LEAKS:
        tight = flood(white, LEAK_GAP)
        for x, y, w, h in LEAKS[name]:
            bg[y:y + h, x:x + w] = tight[y:y + h, x:x + w]
    return bg


def flood(white, gap):
    """Edge-connected background that cannot squeeze through outline gaps <= 2*gap px."""
    wide = ndi.binary_erosion(white, EIGHT, iterations=gap, border_value=1) if gap else white
    lab, _ = ndi.label(wide)
    edge = np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]])
    bg = np.isin(lab, edge[edge > 0])
    return ndi.binary_dilation(bg, EIGHT, iterations=gap + 1, mask=white) if gap else bg


def owner_masks(alpha, rects, drop):
    """Gives every connected component to the pose whose rect holds most of it."""
    lab, n = ndi.label(alpha > 0.02, EIGHT)
    area = ndi.sum_labels(alpha, lab, np.arange(n + 1))
    peak = ndi.maximum(alpha, lab, np.arange(n + 1))
    keys = list(rects)
    share = np.zeros((len(keys), n + 1))
    for i, k in enumerate(keys):
        x, y, w, h = rects[k]
        ids, c = np.unique(lab[y:y + h, x:x + w], return_counts=True)
        share[i, ids] = c
    own = np.where(share.max(0) > 0, share.argmax(0), -1)
    own[(area < drop) | (peak < 0.5)] = -1
    own[0] = -1
    masks = {}
    size = np.bincount(lab.ravel(), minlength=n + 1)
    for i, k in enumerate(keys):
        m = np.isin(lab, np.where(own == i)[0])
        # Two stickers fused into one component: cut on the rect border.
        for j in range(len(keys)):
            fused = np.where((share[j] > 0.2 * size) & (share[i] > 0.2 * size) & (size > 4000))[0]
            if j != i and len(fused):
                x, y, w, h = rects[k]
                box = np.zeros_like(m)
                box[y:y + h, x:x + w] = True
                f = np.isin(lab, fused[fused > 0])
                m = (m & ~f) | (f & box)
        masks[k] = m
    return masks


def place(rgb, alpha, mask, scale):
    ys, xs = np.where(mask & (alpha > 0.02))
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    a = (alpha * mask)[y0:y1, x0:x1]
    pm = np.dstack([rgb[y0:y1, x0:x1] * a[..., None], a * 255])
    w, h = round((x1 - x0) * scale), round((y1 - y0) * scale)
    ch = [np.array(Image.fromarray(pm[..., c].astype('float32')).resize((w, h), Image.LANCZOS)) for c in range(4)]
    al = np.clip(ch[3], 0, 255)
    col = np.dstack(ch[:3]) / np.maximum(al[..., None] / 255, 1e-3)
    al[al < 6] = 0
    out = np.zeros((CANVAS, CANVAS, 4), 'uint8')
    ox, oy = (CANVAS - w) // 2, CANVAS - PAD - h
    out[oy:oy + h, ox:ox + w] = np.dstack([np.clip(col, 0, 255), al]).round().astype('uint8')
    out[out[..., 3] == 0] = 0
    return Image.fromarray(out)


def contact(files, path, cols=10):
    cell = 224
    rows = -(-len(files) // cols)
    o = Image.new('RGB', (cols * cell, rows * cell))
    d = ImageDraw.Draw(o)
    bgs = ['#141833', '#FFD9E8', '#2B1B5E', '#CDEBD0']
    for i, f in enumerate(files):
        x, y = i % cols * cell, i // cols * cell
        d.rectangle([x, y, x + cell, y + cell], fill=bgs[(i % cols + i // cols) % 4])
        im = Image.open(f).resize((cell, cell), Image.LANCZOS)
        o.paste(im, (x, y), im)
        d.text((x + 4, y + 4), f.stem, fill='#FF8800')
    o.save(path)


def companion(kit, out, sheet_dir, item):
    key, poses = item
    dest = out / key
    dest.mkdir(parents=True, exist_ok=True)
    sheets = {}
    for pose, v in poses.items():
        sheets.setdefault(v['sheet'], {})[pose] = v['rect']
    for sheet, rects in sheets.items():
        rgb, alpha = load(kit, sheet)
        masks = owner_masks(alpha, rects, drop=14)
        dims = []
        for m in masks.values():
            ys, xs = np.where(m)
            dims += [np.ptp(ys) + 1, np.ptp(xs) + 1]
        scale = (BOX - 1) / max(dims)  # one scale per sheet keeps heads the same size
        for pose, m in masks.items():
            place(rgb, alpha, m, scale).save(dest / f'{pose}.png', optimize=True)
    contact([dest / f'{q}.png' for q in poses], sheet_dir / f'{key}.png')
    return len(poses)


def main():
    p = argparse.ArgumentParser()
    root = Path(__file__).resolve().parent.parent
    p.add_argument('--kit', type=Path, default=root.parent)
    p.add_argument('--out', type=Path, default=root / 'assets/companions')
    p.add_argument('--contact', type=Path, default=root / 'docs/contact')
    p.add_argument('--only', nargs='*', help='companion keys; default is all')
    a = p.parse_args()
    atlas = json.loads((a.kit / 'atlas.json').read_text())
    atlas |= extra_atlas(list(atlas['ace']))
    if a.only:
        atlas = {k: atlas[k] for k in a.only}
    a.contact.mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor(max_workers=4) as pool:
        total = sum(pool.map(partial(companion, a.kit, a.out, a.contact), atlas.items()))
    print(f'{total} poses written to {a.out}')
    assert total == 19 * len(atlas)


if __name__ == '__main__':
    main()
