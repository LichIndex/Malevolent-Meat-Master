"""v0.9.7 placeholder cats, recoloured like the v0.6.10 ones (see ART_GUIDE.md):
    cat_hoarder  (exotic materials): an amber-and-copper cat, from cat_short
    cat_eldritch (keystones): a black cat with ember-red highlights, from cat_mutant
Each pixel keeps its alpha and is mapped by its brightness onto a 3-stop gradient.

    python3 tools/placeholder_art/cats_v097.py
"""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
CATS = ROOT / "assets" / "sprites" / "cats"
OUT = {
    "cat_hoarder": ("cat_short", [(46, 24, 10), (176, 96, 34), (255, 206, 112)]),
    "cat_eldritch": ("cat_mutant", [(14, 10, 18), (112, 24, 34), (255, 112, 58)]),
}


def _lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def _grad(stops, t):
    t = max(0.0, min(1.0, t))
    if t < 0.5:
        return _lerp(stops[0], stops[1], t / 0.5)
    return _lerp(stops[1], stops[2], (t - 0.5) / 0.5)


def main() -> None:
    for name, (src, stops) in OUT.items():
        im = Image.open(CATS / f"{src}.png").convert("RGBA")
        px = im.load()
        lum = [0.299 * px[x, y][0] + 0.587 * px[x, y][1] + 0.114 * px[x, y][2]
               for y in range(im.height) for x in range(im.width) if px[x, y][3] > 0]
        lo, hi = min(lum), max(lum)
        for y in range(im.height):
            for x in range(im.width):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                t = ((0.299 * r + 0.587 * g + 0.114 * b) - lo) / max(1.0, hi - lo)
                px[x, y] = _grad(stops, t) + (a,)
        im.save(CATS / f"{name}.png")
        print("wrote", name)


if __name__ == "__main__":
    main()
