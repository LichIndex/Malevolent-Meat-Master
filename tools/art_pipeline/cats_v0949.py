#!/usr/bin/env python3
"""v0.9.49: the counter's cats, cut from the two hand-made sheets (twelve cats sitting, the same twelve
giving a high five). Ten fill the game's coats; two are spare (art_src/cats_v0949/spare).
    python3 tools/art_pipeline/cats_v0949.py
A third sheet has every cat's whole cycle (eight frames a cat, 128 px a frame): the game's sheets are cut
from it at its own resolution. The two large sheets are kept cut out in art_src/cats_v0949/native."""
import os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "art_src", "cats_v0949")
OUT = os.path.join(ROOT, "assets", "sprites", "cats")
FRAME = (300, 256)
# sheet order, left to right, top to bottom
LOOKS = ["orange", "white", "siamese", "blue", "green", "red", "sphynx", "veined", "cyclops", "purple", "flame", "ghost"]
COATS = {"short": "orange", "long": "white", "calico": "siamese", "tuxedo": "blue", "glow": "green", "hairless": "sphynx",
         "radiant": "veined", "mutant": "purple", "eldritch": "flame", "hoarder": "ghost",
         "red": "red", "cyclops": "cyclops"}      # v0.9.50: the two spare cats are coats now
SPARE = []
# where touching cats are parted: (from, to, at) as fractions of the sheet
CUTS = {"sit": {"h": [(0.0, 1.0, 0.6475)], "v": [(0.64, 1.0, 0.4915), (0.64, 1.0, 0.7365)]},
        "five": {"h": [(0.0, 1.0, 0.652)], "v": [(0.64, 1.0, 0.487), (0.64, 1.0, 0.735)]}}


def cut(name):
    a = np.array(Image.open(os.path.join(SRC, "sheets", name + ".png")).convert("RGB")).astype(float)
    H, W = a.shape[:2]
    bg = np.median(np.concatenate([a[:30, :30].reshape(-1, 3), a[:30, -30:].reshape(-1, 3)]), axis=0)
    s = a.sum(2) + 1e-6
    k = s / bg.sum()
    chroma = np.abs(a / s[..., None] - bg / bg.sum()).sum(2)
    bgish = (chroma < 0.035) & (k > 0.50) & (k < 1.12)          # the backdrop and the shadows on it
    lab, _ = ndi.label(bgish)
    edge = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    fg = ~np.isin(lab, list(edge))
    for (x0, x1, y) in CUTS[name]["h"]:
        fg[int(y * H) - 1:int(y * H) + 1, int(x0 * W):int(x1 * W)] = False
    for (y0, y1, x) in CUTS[name]["v"]:
        fg[int(y0 * H):int(y1 * H), int(x * W) - 1:int(x * W) + 1] = False
    fg = ndi.binary_opening(fg, iterations=1)
    lab, n = ndi.label(fg)
    sizes = ndi.sum(fg, lab, range(1, n + 1))
    objs = ndi.find_objects(lab)
    top = list(np.argsort(sizes)[::-1][:12])
    top.sort(key=lambda i: (int(((objs[i][0].start + objs[i][0].stop) / 2) / (H / 3)), objs[i][1].start + objs[i][1].stop))
    out = {}
    for j, i in enumerate(top):
        look = LOOKS[j]
        # a margin, so loose embers and drips of the same cat come along
        sl = (slice(max(0, objs[i][0].start - 12), min(H, objs[i][0].stop + 12)), slice(max(0, objs[i][1].start - 12), min(W, objs[i][1].stop + 12)))
        main = lab[sl] == i + 1
        near = ndi.binary_dilation(main, iterations=10)
        m = main.copy()
        l2, n2 = ndi.label(fg[sl] & ~main)
        rgb = a[sl]
        for q in range(1, n2 + 1):
            part = l2 == q
            ys = np.where(part.any(1))[0]
            if not (part & near).any() or ys.max() - ys.min() < 5 or part.sum() > 0.02 * main.sum() or lab[sl][part][0] - 1 in top:
                continue
            r, g, b = rgb[part].mean(0)
            if (look == "ghost" and r > g) or (look == "flame" and g > r):
                continue
            m |= part
        if look == "flame":                                      # backdrop caught inside the smoke
            sm = (chroma[sl] < 0.045) & (k[sl] > 0.35) & (k[sl] < 1.12)
            l3, n3 = ndi.label(sm)
            for q, z in enumerate(ndi.sum(sm, l3, range(1, n3 + 1))):
                if z > 60:
                    m &= ~(l3 == q + 1)
        else:
            m = ndi.binary_fill_holes(m)
        if look == "ghost":                                      # the flame cat's embers past the cut
            r, g = rgb[..., 0], rgb[..., 1]
            m &= ~(r > g + 40)
        ys = np.where(m.any(1))[0]
        xs = np.where(m.any(0))[0]
        rgba = np.dstack([rgb, m * 255]).astype(np.uint8)[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        out[look] = Image.fromarray(rgba)
    return out, W


CELL = 128
FRAMES = 8          # 0 sit, 1 high five, 2 sit turned right, 3-4 walk right, 5 sit turned left, 6-7 walk left


def cycle():
    """The 8 x 12 sheet of whole cycles, one cat a row, a frame a 128 px cell, at its own resolution."""
    a = np.array(Image.open(os.path.join(SRC, "sheets", "cycle.png")).convert("RGB")).astype(float)
    assert a.shape[0] == CELL * len(LOOKS) and a.shape[1] == CELL * FRAMES, a.shape
    out = {}
    for r, look in enumerate(LOOKS):
        sheet = Image.new("RGBA", (CELL * FRAMES, CELL), (0, 0, 0, 0))
        for c in range(FRAMES):
            cell = a[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL]
            ring = np.concatenate([cell[:3].reshape(-1, 3), cell[:, :3].reshape(-1, 3), cell[:, -3:].reshape(-1, 3)])
            bg = np.median(ring, axis=0)
            s = cell.sum(2) + 1e-6
            k = s / bg.sum()
            chroma = np.abs(cell / s[..., None] - bg / bg.sum()).sum(2)
            bgish = (chroma < 0.04) & (k > 0.50) & (k < 1.15)
            lab, _ = ndi.label(bgish)
            edge = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
            fg = ~np.isin(lab, list(edge))
            l2, n2 = ndi.label(fg)
            if n2 == 0:
                continue
            sz = ndi.sum(fg, l2, range(1, n2 + 1))
            main = l2 == (int(np.argmax(sz)) + 1)
            near = ndi.binary_dilation(main, iterations=6)
            m = main.copy()
            for q in range(1, n2 + 1):                       # loose embers and drips beside the cat
                part = l2 == q
                if sz[q - 1] >= 3 and (part & near).any() and not part[0].any() and not part[-1].any() and not part[:, 0].any() and not part[:, -1].any():
                    m |= part
            if look != "flame":
                m = ndi.binary_fill_holes(m)
            sheet.paste(Image.fromarray(np.dstack([cell, m * 255]).astype(np.uint8)), (c * CELL, 0))
        out[look] = sheet
    return out


def main():
    # the two large sheets (sit, high five) are kept cut out at full size for portraits and print
    sit, w_sit = cut("sit")
    five, w_five = cut("five")
    up = w_sit / float(w_five)
    os.makedirs(os.path.join(SRC, "native"), exist_ok=True)
    for look in LOOKS:
        f = five[look].resize((round(five[look].width * up), round(five[look].height * up)), Image.LANCZOS)
        sit[look].save(os.path.join(SRC, "native", look + "_sit.png"))
        f.save(os.path.join(SRC, "native", look + "_five.png"))
    packed = cycle()
    for coat, look in COATS.items():
        packed[look].save(os.path.join(OUT, "cat_%s.png" % coat))
    for look in SPARE:
        packed[look].save(os.path.join(SRC, "spare", "cat_%s.png" % look))
    print("cats: %d sheets of %d frames, %d spare" % (len(COATS), FRAMES, len(SPARE)))


if __name__ == "__main__":
    main()
