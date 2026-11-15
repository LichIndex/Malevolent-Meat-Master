#!/usr/bin/env python3
"""v0.9.59: one fight backdrop a place. Each hand-made 8:3 painting is trimmed of any letterbox bars
and saved whole to assets/sprites/env/bg_<place>.webp; the script works out the scale the game shows
it at on a 1280 x 720 screen, so that its flat ground is FIELD px tall there and holds the whole field. The game
anchors it at the screen's bottom-left corner: a bigger window sees more of it to the right and
upward, and one taller than the painting scales it up to cover.

    python3 tools/art_pipeline/backdrops_v0959.py <folder of originals>

Originals are named <place>.png (about 6 MB each; they are not kept in the repo)."""
import os, sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets", "sprites", "env")
FIELD = 335           # px of ground on a 720-high screen: the field is y 400 to 700, so the painted ground starts 15 px above the far lane
THIRD = 448           # v0.9.60: the adjusted paintings keep the bottom third (rows 896 to 1343) as flat ground

# place: px of flat ground at the bottom of the painting, after any bars are cut (v0.9.60; the
# first paintings had 190 to 560 and the far lane walked on the scenery)
GROUND_PX = {
    "outskirts": THIRD, "junk_bazaar": THIRD, "drive_in": THIRD, "food_court": THIRD,
    "rust_flats": THIRD, "scrap_mountain": THIRD, "tank_graveyard": THIRD, "smelter_pits": THIRD,
    "glow_crater": THIRD, "reactor_row": THIRD, "neon_strip": 396, "static_fields": THIRD,
    "sewer_delta": THIRD, "flesh_farms": THIRD, "fungal_bog": THIRD, "bloat_marsh": THIRD,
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
    for place, ground in GROUND_PX.items():
        im = Image.open(os.path.join(src, place + ".png")).convert("RGB")
        im, cut = trim_bars(im)
        k = round(FIELD / float(ground), 3)
        assert im.width * k >= 2560 and im.height * k >= 720, place
        p = os.path.join(OUT, "bg_%s.webp" % place)
        im.save(p, "WEBP", quality=92, method=6)
        out.append((place, im.width, im.height, k, ground))
        print("%-15s %d x %d  shown at %.3f (%d x %d), ground %d px  %d KB%s" % (place, im.width, im.height, k, im.width * k, im.height * k,
            ground * k, os.path.getsize(p) // 1024, "  (bars cut)" if cut else ""))
    print("\n# manifest lines")
    for place, w, h, k, ground in out:
        print('\t"bg_%s": {"path": "res://assets/sprites/env/bg_%s.webp", "size": Vector2(%d, %d), "scale": %s, "ground": %d, "origin": Vector2(0, 0)},' % (place, place, w, h, k, ground))


if __name__ == "__main__":
    main(sys.argv[1])
