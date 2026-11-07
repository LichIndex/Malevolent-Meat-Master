#!/usr/bin/env python3
"""v0.8.7: the MEAT truck's sprite, cut out of Brian's Midjourney render of the truck alone
(tools/art_v4/ref/meat_truck_clean_mj.png; meat_truck_mj.png is the first one, with the pig, his
tanks and a flame on the roof: where the pig stands and how big the tanks are came from it).

The white background is lifted off by a flood fill from the edges (the pale ground and its blue
shadow under the truck too), the flying embers dropped (only the biggest piece is kept), and the
truck scaled so roof to tyres is GAME_H game pixels. The roof cargo stays: the tank rack stands in
front of it. Coordinates below are in the image's 2000-wide preview space.

  python3 tools/art_v4/truck_cut.py        # assets/sprites/env/meat_truck.png + its numbers
"""
import os, sys
from collections import deque
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "tools", "art_v4", "ref", "meat_truck_clean_mj.png")
OUT = os.path.join(ROOT, "assets", "sprites", "env", "meat_truck.png")

ROOF_Y = 418          # the roof line (preview space): the pig and the tanks stand on it
PIG_X = 1262          # where the pig stands: the back of the flat roof, before the spikes
EXHAUST = (285, 440)  # the stack over the cab: where the engine's smoke comes out
WHEELS_Y = 942        # the bottom of the tyres
TAIL_X = 1800         # the tip of the rear spikes
GAME_H = 180          # roof to tyres in game pixels


def main():
    im = Image.open(SRC).convert("RGBA")
    W, H = im.size
    k = W / 2000.0
    P = lambda x, y: (int(round(x * k)), int(round(y * k)))
    keep = Image.new("L", im.size, 255)
    d = ImageDraw.Draw(keep)
    d.rectangle([P(0, WHEELS_Y), P(2000, 1000)], fill=0)                  # the ground and its shadow
    px = im.load()
    kp = keep.load()
    # the background: a flood from the edges over near-white, unsaturated pixels
    ground = int(880 * k)
    def bg(c, y):
        r, g, b, a = c
        if y > ground:                     # the ground under the truck: pale and bluish
            return min(r, g, b) > 112 and max(r, g, b) - min(r, g, b) < 64
        return min(r, g, b) > 196 and max(r, g, b) - min(r, g, b) < 34
    seen = bytearray(W * H)
    q = deque()
    for x in range(W):
        q.append((x, 0)); q.append((x, H - 1))
    for y in range(H):
        q.append((0, y)); q.append((W - 1, y))
    while q:
        x, y = q.popleft()
        i = y * W + x
        if seen[i]:
            continue
        seen[i] = 1
        if kp[x, y] != 0 and not bg(px[x, y], y):
            continue
        kp[x, y] = 0
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < W and 0 <= ny < H and not seen[ny * W + nx]:
                q.append((nx, ny))
    # only the biggest piece (the embers in the air go); soften the cut edge by a pixel
    import numpy as np
    from scipy import ndimage
    m = np.array(keep) > 0
    lab, n = ndimage.label(m)
    if n > 1:
        sizes = ndimage.sum(m, lab, range(1, n + 1))
        m = lab == (1 + int(np.argmax(sizes)))
    keep = Image.fromarray((m * 255).astype("uint8"))
    keep = keep.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    im.putalpha(keep)
    box = im.getbbox()
    im = im.crop(box)
    # scale: roof to tyres = GAME_H
    s = GAME_H / ((WHEELS_Y - ROOF_Y) * k)
    size = (max(1, round(im.width * s)), max(1, round(im.height * s)))
    small = im.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA")
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    small.save(OUT)
    to = lambda x, y: (round((x * k - box[0]) * s), round((y * k - box[1]) * s))
    deck = to(PIG_X, ROOF_Y)
    pts = {"deck": deck, "exhaust": to(*EXHAUST), "tail": to(TAIL_X, 700), "front": to(120, 700)}
    print("meat_truck: %dx%d, %s, tyres y %d" % (small.width, small.height, pts, to(0, WHEELS_Y)[1]))
    return small, pts


if __name__ == "__main__":
    main()
