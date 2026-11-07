"""v0.8.0: pixel icons (32x32) for the twelve new factions, drawn from simple shapes:
a base colour, a lit top-left edge, a shaded bottom-right edge and a dark outline, like the
hand-made Rust Barons / Glow Cult / Sewer Kings icons.

    python3 tools/art_pipeline/faction_icons_v080.py [out_dir]
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

S = 32


def shade(c, f):
    return tuple(max(0, min(255, int(v * f))) for v in c[:3]) + (255,)


def finish(mask, base, detail=None):
    """mask: L image (255 = shape). detail: list of (L mask, colour) painted on top."""
    out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    px = out.load()
    m = mask.load()
    inside = lambda x, y: 0 <= x < S and 0 <= y < S and m[x, y] > 0
    for y in range(S):
        for x in range(S):
            if not inside(x, y):
                continue
            c = base
            if not inside(x - 1, y) or not inside(x, y - 1):
                c = shade(base, 1.35)
            elif not inside(x + 1, y) or not inside(x, y + 1):
                c = shade(base, 0.62)
            elif (x + y) % 7 == 0:
                c = shade(base, 0.9)
            px[x, y] = c
    if detail:
        for dm, col in detail:
            d = dm.load()
            for y in range(S):
                for x in range(S):
                    if d[x, y] > 0 and inside(x, y):
                        px[x, y] = col if len(col) == 4 else col + (255,)
    # outline
    ol = (34, 18, 14, 255)
    o2 = out.copy()
    p2 = o2.load()
    for y in range(S):
        for x in range(S):
            if inside(x, y):
                continue
            if any(inside(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                p2[x, y] = ol
    return o2


def new_mask():
    m = Image.new("L", (S, S), 0)
    return m, ImageDraw.Draw(m)


def coin():                                   # Bazaar Hagglers: a price tag with a coin hole
    m, d = new_mask()
    d.polygon([(4, 12), (12, 4), (28, 4), (28, 20), (20, 28), (4, 28)], fill=255)
    hole, dh = new_mask()
    dh.ellipse([20, 8, 24, 12], fill=255)
    m.paste(0, mask=hole)
    sym, ds = new_mask()
    ds.ellipse([8, 13, 19, 24], fill=255)
    inner, di = new_mask()
    di.ellipse([11, 16, 16, 21], fill=255)
    return finish(m, (232, 196, 96), [(sym, (176, 120, 40)), (inner, (255, 226, 130))])


def reel():                                   # Reel Cult: a film reel
    m, d = new_mask()
    d.ellipse([3, 3, 28, 28], fill=255)
    holes, dh = new_mask()
    for cx, cy in ((15, 8), (23, 15), (15, 23), (8, 15)):
        dh.ellipse([cx - 3, cy - 3, cx + 3, cy + 3], fill=255)
    dh.ellipse([14, 14, 17, 17], fill=255)
    m.paste(0, mask=holes)
    return finish(m, (176, 120, 216))


def bag():                                    # Mallrat Gangs: a shopping bag
    m, d = new_mask()
    d.polygon([(6, 11), (26, 11), (28, 29), (4, 29)], fill=255)
    d.arc([10, 3, 22, 17], 180, 360, fill=255, width=3)
    stripe, ds = new_mask()
    ds.rectangle([6, 17, 26, 19], fill=255)
    return finish(m, (255, 128, 168), [(stripe, (255, 236, 160))])


def wrench():                                 # Tin Monks: a wrench
    m, d = new_mask()
    d.line([(8, 24), (22, 10)], fill=255, width=6)
    d.ellipse([18, 2, 30, 14], fill=255)
    d.ellipse([3, 20, 12, 29], fill=255)
    jaw, dj = new_mask()
    dj.polygon([(22, 2), (30, 2), (30, 8), (25, 8)], fill=255)
    m.paste(0, mask=jaw)
    return finish(m, (176, 168, 160))


def helmet():                                 # The Ironsides: a riveted shield
    m, d = new_mask()
    d.polygon([(4, 5), (28, 5), (28, 16), (16, 29), (4, 16)], fill=255)
    riv, dr = new_mask()
    for x, y in ((7, 8), (24, 8), (7, 15), (24, 15), (16, 24)):
        dr.rectangle([x, y, x + 1, y + 1], fill=255)
    band, db = new_mask()
    db.rectangle([14, 6, 17, 26], fill=255)
    return finish(m, (140, 152, 172), [(band, (98, 108, 126)), (riv, (230, 230, 236))])


def flame():                                  # Slag Brothers: a flame over a ladle
    m, d = new_mask()
    d.polygon([(16, 2), (24, 12), (26, 20), (22, 27), (10, 27), (6, 20), (9, 12), (13, 16)], fill=255)
    core, dc = new_mask()
    dc.polygon([(16, 13), (20, 20), (18, 25), (13, 25), (12, 20)], fill=255)
    return finish(m, (255, 110, 40), [(core, (255, 224, 96))])


def bell():                                   # Reactor Choir: a bell
    m, d = new_mask()
    d.polygon([(16, 3), (22, 7), (23, 18), (28, 24), (4, 24), (9, 18), (10, 7)], fill=255)
    d.ellipse([13, 24, 19, 30], fill=255)
    return finish(m, (96, 240, 208))


def die():                                    # Neon Saints: a die
    m, d = new_mask()
    d.rounded_rectangle([4, 4, 28, 28], radius=4, fill=255)
    pips, dp = new_mask()
    for x, y in ((9, 9), (21, 9), (15, 15), (9, 21), (21, 21)):
        dp.rectangle([x, y, x + 2, y + 2], fill=255)
    return finish(m, (255, 90, 224), [(pips, (255, 248, 255))])


def bolt():                                   # Storm Callers: a lightning bolt
    m, d = new_mask()
    d.polygon([(19, 2), (7, 18), (15, 18), (11, 30), (25, 12), (17, 12), (21, 2)], fill=255)
    return finish(m, (168, 184, 255))


def horns():                                  # Meat Ranchers: a horned skull
    m, d = new_mask()
    d.ellipse([9, 8, 23, 26], fill=255)
    d.polygon([(10, 12), (2, 4), (4, 12)], fill=255)
    d.polygon([(22, 12), (30, 4), (28, 12)], fill=255)
    eyes, de = new_mask()
    de.rectangle([12, 14, 14, 16], fill=255)
    de.rectangle([18, 14, 20, 16], fill=255)
    de.rectangle([14, 21, 18, 22], fill=255)
    return finish(m, (224, 96, 90), [(eyes, (60, 20, 20))])


def mushroom():                               # Spore Mothers: a mushroom
    m, d = new_mask()
    d.pieslice([3, 4, 29, 26], 180, 360, fill=255)
    d.rectangle([12, 14, 20, 29], fill=255)
    spots, ds = new_mask()
    for x, y in ((9, 9), (16, 7), (22, 10)):
        ds.ellipse([x - 2, y - 1, x + 2, y + 2], fill=255)
    return finish(m, (200, 170, 110), [(spots, (250, 240, 220))])


def drumstick():                              # Gluttons' Court: a drumstick
    m, d = new_mask()
    d.ellipse([9, 2, 29, 22], fill=255)
    d.line([(14, 18), (8, 24)], fill=255, width=4)
    bone, db = new_mask()
    db.line([(13, 19), (8, 24)], fill=255, width=3)
    db.ellipse([3, 22, 8, 27], fill=255)
    db.ellipse([6, 25, 11, 30], fill=255)
    m.paste(255, mask=bone)
    return finish(m, (196, 120, 60), [(bone, (240, 232, 210))])


ICONS = {"hagglers": coin, "reels": reel, "mallrats": bag, "tinkers": wrench, "ironsides": helmet, "slaggers": flame,
         "choir": bell, "neon": die, "storm": bolt, "ranchers": horns, "spores": mushroom, "gluttons": drumstick}

if __name__ == "__main__":
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "assets" / "sprites" / "ui"
    sheet = Image.new("RGBA", (len(ICONS) * 136, 136), (40, 40, 40, 255))
    for i, (fac, fn) in enumerate(ICONS.items()):
        im = fn()
        im.save(out / f"icon_{fac}.png")
        big = im.resize((128, 128), Image.NEAREST)
        sheet.paste(big, (i * 136 + 4, 4), big)
    sheet.save(out.parent.parent.parent / "build" / "faction_icons_v080.png" if (out.parent.parent.parent / "build").exists() else out / "_sheet.png")
    print("wrote", len(ICONS), "icons to", out)
