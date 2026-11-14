#!/usr/bin/env python3
"""v0.9.59: one fight backdrop a place. Each hand-made 8:3 painting is trimmed of any letterbox bars
and saved whole to assets/sprites/env/bg_<place>.webp; the script works out the scale the game shows
it at on a 1280 x 720 screen, so that its walkable ground is about GROUND px tall there. The game
anchors it at the screen's bottom-left corner: a bigger window sees more of it to the right and
upward, and one taller than the painting scales it up to cover.

    python3 tools/art_pipeline/backdrops_v0959.py <folder of originals>

Originals are named <place>.png (about 6 MB each; they are not kept in the repo)."""
import os, sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets", "sprites", "env")
GROUND = 250          # px of ground wanted on a 720-high screen (the field is y 400 to 700: the far lane overlaps the scenery's foot a little, which shows far more of the place)
MIN_W, MAX_W = 2580, 3000   # how wide the painting is drawn on that screen

# place: how far down the painting (0 top, 1 bottom) its flat ground starts
GROUND_TOP = {
    "outskirts": 0.585, "junk_bazaar": 0.74, "drive_in": 0.66, "food_court": 0.80,
    "rust_flats": 0.72, "scrap_mountain": 0.76, "tank_graveyard": 0.80, "smelter_pits": 0.81,
    "glow_crater": 0.82, "reactor_row": 0.765, "neon_strip": 0.74, "static_fields": 0.80,
    "sewer_delta": 0.86, "flesh_farms": 0.73, "fungal_bog": 0.83, "bloat_marsh": 0.83,
}


def trim_bars(im):
    """Cut black letterbox bars off the top and bottom."""
    g = im.convert("L")
    w, h = g.size
    px = g.load()
    def dark(y):
        return max(px[x, y] for x in range(0, w, 8)) < 14
    top = 0
    while top < h // 3 and dark(top):
        top += 1
    bot = h
    while bot > h * 2 // 3 and dark(bot - 1):
        bot -= 1
    if top > 8 or h - bot > 8:
        return im.crop((0, top + 2 if top > 8 else 0, w, bot - 2 if h - bot > 8 else h)), True
    return im, False


def main(src):
    out = []
    for place, gt in GROUND_TOP.items():
        im = Image.open(os.path.join(src, place + ".png")).convert("RGB")
        im, cut = trim_bars(im)
        ground = (1.0 - gt) * im.height
        w = min(MAX_W, max(MIN_W, im.width * GROUND / ground))
        k = round(w / im.width, 3)
        p = os.path.join(OUT, "bg_%s.webp" % place)
        im.save(p, "WEBP", quality=92, method=6)
        out.append((place, im.width, im.height, k))
        print("%-15s %d x %d  shown at %.3f (%d x %d), ground %d px  %d KB%s" % (place, im.width, im.height, k, im.width * k, im.height * k,
            ground * k, os.path.getsize(p) // 1024, "  (bars cut)" if cut else ""))
    print("\n# manifest lines")
    for place, w, h, k in out:
        print('\t"bg_%s": {"path": "res://assets/sprites/env/bg_%s.webp", "size": Vector2(%d, %d), "scale": %s, "origin": Vector2(0, 0)},' % (place, place, w, h, k))


if __name__ == "__main__":
    main(sys.argv[1])
