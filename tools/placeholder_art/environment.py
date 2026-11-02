"""Backgrounds: the wasteland battlefield and the Smokehouse hub."""
import math
import random
from pix import Spr, blob, cylinder_v, cylinder_h, speckle, dither_band, C, alpha

W, H = 427, 240
HORIZON = 124

SKY = ["#24172b", "#35203a", "#4f2a40", "#73343f", "#9a4a3a", "#c4673a", "#df8f45", "#ecb45c"]
GROUND = ["#9a7a55", "#8a6a4c", "#7a5c42", "#6c503a", "#5e4532", "#51392a"]


def _sky(s, rnd):
    n = len(SKY)
    band = HORIZON / n
    for i in range(n):
        y0, y1 = int(i * band), int((i + 1) * band) - 1
        s.rect(0, y0, W - 1, y1, SKY[i])
        if i < n - 1:
            dither_band(s, y1 - 3, y1 + 3, 0, W - 1, SKY[i], SKY[i + 1])
    # bloated sickly sun
    cx, cy = 322, 64
    for r, c in [(34, alpha("#f6d27a", 40)), (29, alpha("#f6d27a", 70))]:
        s.circ(cx, cy, r, c)
    s.circ(cx, cy, 24, "#f3e0a0")
    s.circ(cx, cy, 21, "#fbf0c4")
    s.circ(cx - 6, cy - 7, 5, "#fffbe6")
    # dark sunspots - it is not a healthy sun
    for (x, y, r) in [(cx + 8, cy + 5, 3), (cx - 9, cy + 9, 2), (cx + 12, cy - 9, 1)]:
        s.circ(x, y, r, "#d9a860")
    # smog streaks
    for (y, x0, x1, c, hi) in [(40, -20, 260, "#3f2337", "#6a3a48"), (58, 150, 460, "#5c2e3d", "#8f4b48"),
                               (76, -30, 200, "#7a3b3c", "#b0603f"), (90, 240, 470, "#8f4a3b", "#c97e48"),
                               (104, 40, 330, "#a8573c", "#d99450")]:
        for k in range(6):
            yy = y + k // 2
            xa = x0 + k * 7 + rnd.randint(-4, 4)
            xb = x1 - k * 9 + rnd.randint(-4, 4)
            s.rect(xa, yy, xb, yy, c)
        s.rect(x0 + 10, y - 1, x1 - 30, y - 1, hi)
    # birds? no. mutant bats.
    for (x, y) in [(120, 30), (134, 36), (128, 24), (210, 48)]:
        s.pxs([(x - 2, y - 1), (x - 1, y), (x, y), (x + 1, y), (x + 2, y - 1)], "#24172b")


def _skyline(s, rnd):
    far = "#4d2c3c"
    farhi = "#64384a"
    x = -4
    while x < W:
        bw = rnd.randint(10, 26)
        bh = rnd.randint(14, 44)
        top = HORIZON - bh
        s.rect(x, top, x + bw, HORIZON, far)
        s.rect(x, top, x, HORIZON, farhi)
        # broken top
        for k in range(rnd.randint(1, 4)):
            bx = x + rnd.randint(0, bw)
            s.rect(bx, top, min(x + bw, bx + rnd.randint(1, 5)), top + rnd.randint(1, 6), SKY[int(top / (HORIZON / len(SKY)))])
        # empty windows
        for wy in range(top + 4, HORIZON - 4, 5):
            for wx in range(x + 2, x + bw - 1, 4):
                if rnd.random() < 0.35:
                    s.rect(wx, wy, wx + 1, wy + 1, "#c4673a" if rnd.random() < 0.15 else "#3a2030")
        if rnd.random() < 0.3:          # antenna
            s.rect(x + bw // 2, top - 8, x + bw // 2, top, far)
        x += bw + rnd.randint(0, 6)
    # leaning tower
    s.poly([(150, HORIZON), (166, HORIZON), (182, 70), (170, 66)], far)
    s.poly([(170, 66), (182, 70), (180, 76), (169, 72)], "#3a2030")
    # broken overpass
    s.rect(230, 96, 330, 100, "#43263a")
    s.poly([(330, 96), (338, 98), (334, 104), (330, 100)], "#43263a")
    for px_ in (240, 270, 300):
        s.rect(px_, 100, px_ + 3, HORIZON, "#43263a")
    s.pxs([(331 + i, 101 + i) for i in range(4)], "#43263a")   # dangling rebar
    # giant pig water tower (the old meat co.)
    s.rect(392, 78, 393, HORIZON, "#3a2030")
    s.rect(408, 78, 409, HORIZON, "#3a2030")
    s.line([(392, 90), (409, 104)], "#3a2030")
    s.line([(409, 90), (392, 104)], "#3a2030")
    s.ell(386, 58, 415, 80, "#4d2c3c")
    s.ell(410, 63, 420, 73, "#4d2c3c")     # snout
    s.poly([(390, 60), (392, 52), (397, 59)], "#4d2c3c")
    s.px(414, 67, "#2a1a26")
    s.px(414, 70, "#2a1a26")


def _junk_ridge(s, rnd):
    c = "#3a2430"
    hi = "#523040"
    pts = [(0, HORIZON + 2)]
    x = 0
    while x < W:
        x += rnd.randint(6, 18)
        pts.append((x, HORIZON - rnd.randint(2, 12)))
    pts += [(W, HORIZON + 4), (0, HORIZON + 4)]
    s.poly(pts, c)
    for (a, b) in zip(pts, pts[1:-2]):
        s.line([a, b], hi)
    # car wreck silhouette
    s.poly([(60, HORIZON - 4), (66, HORIZON - 12), (84, HORIZON - 12), (92, HORIZON - 6), (92, HORIZON), (60, HORIZON)], "#2e1c27")
    s.circ(68, HORIZON - 1, 3, "#24161f")
    s.circ(86, HORIZON - 1, 3, "#24161f")
    # wind turbine, two blades left
    s.rect(272, HORIZON - 44, 273, HORIZON - 4, "#2e1c27")
    s.line([(273, HORIZON - 44), (262, HORIZON - 60)], "#2e1c27")
    s.line([(273, HORIZON - 44), (290, HORIZON - 40)], "#2e1c27")


def _ground(s, rnd):
    n = len(GROUND)
    gh = H - HORIZON
    edges = [HORIZON + int(gh * (t ** 1.6)) for t in [i / n for i in range(n + 1)]]
    for i in range(n):
        s.rect(0, edges[i], W - 1, edges[i + 1], GROUND[i])
        if i < n - 1:
            dither_band(s, edges[i + 1] - 2, edges[i + 1] + 2, 0, W - 1, GROUND[i], GROUND[i + 1])
    speckle(s, 0, HORIZON + 2, W - 1, H - 1, ["#4a3426", "#a5865f", "#5a4130"], 0.035, seed=21)
    # cracks (random walks)
    for k in range(26):
        x, y = rnd.randint(0, W), rnd.randint(HORIZON + 10, H)
        col = "#3a2a1e"
        for step in range(rnd.randint(8, 30)):
            s.px(x, y, col)
            x += rnd.choice([1, 1, 2, -1])
            y += rnd.choice([0, 0, 1, -1])
            if rnd.random() < 0.08:
                bx, by = x, y
                for j in range(rnd.randint(2, 6)):
                    bx += 1
                    by += rnd.choice([1, -1])
                    s.px(bx, by, col)
    # dust tracks perspective lines leading to the camp
    for k in range(5):
        y0 = HORIZON + 6 + k * 7
        s.line([(W, y0 + 2), (60, 170 + k * 6)], "#7d6046" if k < 3 else "#5a4232")


def _props(s, rnd):
    # pebbles / rocks
    for k in range(40):
        x, y = rnd.randint(70, W - 4), rnd.randint(HORIZON + 4, H - 4)
        sz = 1 if y < 160 else rnd.randint(1, 3)
        s.ell(x, y, x + sz + 1, y + sz, "#4a3426")
        s.px(x, y, "#a5865f")
    # bones & skulls scattered
    for (x, y) in [(180, 210), (300, 160), (360, 225), (240, 190), (395, 175), (120, 230)]:
        s.line([(x, y), (x + 5, y - 1)], "bo1")
        s.px(x - 1, y, "bo2")
        s.px(x + 6, y - 2, "bo2")
    for (x, y) in [(330, 200), (210, 150)]:
        s.circ(x, y, 3, "bo1")
        s.rect(x - 2, y + 2, x + 2, y + 4, "bo1")
        s.px(x - 1, y, "ol")
        s.px(x + 1, y, "ol")
    # tires
    for (x, y) in [(150, 150), (385, 205), (270, 228)]:
        s.ell(x, y, x + 11, y + 6, "#1f1a1a")
        s.ell(x + 3, y + 2, x + 8, y + 4, "#5e4532")
        s.line([(x + 1, y + 1), (x + 4, y)], "#3a3434")
    # toxic sludge puddle
    s.ell(250, 172, 290, 182, "#2e4a1e")
    s.ell(253, 173, 286, 180, "#4fbf2a")
    s.ell(258, 174, 270, 177, "#9cff4f")
    s.px(275, 176, "#e4ffb0")
    # leaking barrel near puddle
    cylinder_v(s, 288, 162, 297, 176, ["#2e4a1e", "#4b6630", "#7a9a4a", "#4b6630", "#2a3a1e"])
    s.rect(288, 167, 297, 167, "#2a3a1e")
    s.rect(291, 164, 293, 166, "yl")
    # rebar sticking out of a slab
    s.poly([(340, 180), (368, 178), (372, 186), (338, 188)], "#7a7266")
    s.line([(340, 180), (368, 178)], "#a09a8e")
    for x in (346, 352, 360):
        s.line([(x, 180), (x + 2, 170)], "ru1")


def _camp(s):
    """The pig's barricade on the left."""
    # smoker barrel with glowing coals
    cylinder_v(s, 2, 140, 18, 168, ["me0", "me1", "me2", "me1", "me0"])
    s.ell(2, 136, 18, 144, "me1")
    s.rect(4, 150, 16, 156, "bk")
    s.rect(5, 152, 15, 155, "fi1")
    s.rect(6, 153, 14, 154, "fi3")
    s.px(9, 152, "fi4")
    s.rect(9, 126, 11, 137, "me0")
    for (x, y, r) in [(11, 122, 2), (13, 116, 3), (10, 109, 3), (14, 101, 2)]:
        s.circ(x, y, r, (150, 140, 140, 110))
    # sandbag wall in the foreground
    for row, y in enumerate((214, 205, 196)):
        for i in range(4 - row):
            x = 2 + i * 15 + row * 7
            s.ell(x, y, x + 15, y + 9, "#6a5a40")
            s.ell(x + 1, y, x + 13, y + 6, "#8a7856")
            s.px(x + 4, y + 2, "#a49270")
            s.line([(x + 2, y + 8), (x + 13, y + 8)], "#4a3e2a")
    # crude sign: MEAT
    s.rect(70, 196, 71, 226, "wd1")
    s.rect(58, 192, 84, 204, "wd2")
    s.rect(58, 192, 84, 193, "wd3")
    letters = {
        "M": [(0, 0), (0, 1), (0, 2), (0, 3), (0, 4), (1, 1), (2, 2), (3, 1), (4, 0), (4, 1), (4, 2), (4, 3), (4, 4)],
        "E": [(0, 0), (0, 1), (0, 2), (0, 3), (0, 4), (1, 0), (2, 0), (1, 2), (1, 4), (2, 4)],
        "A": [(0, 1), (0, 2), (0, 3), (0, 4), (1, 0), (2, 1), (2, 2), (2, 3), (2, 4), (1, 2)],
        "T": [(0, 0), (1, 0), (2, 0), (1, 1), (1, 2), (1, 3), (1, 4)],
    }
    x = 60
    for ch in "MEAT":
        for dx, dy in letters[ch]:
            s.px(x + dx, 195 + dy, "bl2")
        x += 6 if ch == "M" else 4
    s.px(83, 200, "bl2")
    s.px(83, 201, "bl1")
    # skull on a pike
    s.rect(96, 176, 96, 214, "wd1")
    s.circ(96, 173, 4, "bo2")
    s.rect(93, 176, 99, 178, "bo1")
    s.px(94, 172, "ol")
    s.px(98, 172, "ol")
    s.rect(95, 175, 97, 175, "ol")


def wasteland():
    rnd = random.Random(1337)
    s = Spr(W, H)
    _sky(s, rnd)
    _skyline(s, rnd)
    _junk_ridge(s, rnd)
    _ground(s, rnd)
    _props(s, rnd)
    _camp(s)
    return s


# --------------------------------------------------------------------------- hub
def smokehouse():
    rnd = random.Random(7)
    s = Spr(W, H)
    floor_y = 196
    # plank wall
    x = 0
    while x < W:
        w = rnd.randint(9, 14)
        c = rnd.choice(["wd1", "wd2", "wd1"])
        s.rect(x, 0, x + w, floor_y, c)
        s.rect(x, 0, x, floor_y, "wd0")
        for k in range(3):
            ky = rnd.randint(10, floor_y - 10)
            s.ell(x + 3, ky, x + 6, ky + 2, "wd0")
        s.px(x + 2, 30, "me2")
        s.px(x + 2, 150, "me2")
        x += w + 1
    speckle(s, 0, 0, W - 1, floor_y, ["wd0", "wd3"], 0.03, seed=5)
    # corrugated metal patches
    for (x0, y0, x1, y1) in [(300, 100, 360, 170), (20, 40, 70, 90)]:
        s.rect(x0, y0, x1, y1, "me1")
        for xx in range(x0, x1 + 1, 3):
            s.rect(xx, y0, xx, y1, "me2")
        speckle(s, x0, y0, x1, y1, ["ru1", "ru2"], 0.12, seed=x0)
        for (cx, cy) in [(x0 + 2, y0 + 2), (x1 - 2, y0 + 2), (x0 + 2, y1 - 2), (x1 - 2, y1 - 2)]:
            s.px(cx, cy, "me3")
    # window onto the wasteland sunset
    wx0, wy0, wx1, wy1 = 168, 30, 258, 84
    for i, c in enumerate(SKY[3:]):
        s.rect(wx0, wy0 + i * 11, wx1, wy0 + i * 11 + 10, c)
    s.circ(230, 66, 10, "#fbf0c4")
    for k in range(14):
        bx = wx0 + k * 7
        s.rect(bx, wy1 - rnd.randint(6, 20), bx + 5, wy1, "#4d2c3c")
    s.rect(wx0 - 3, wy0 - 3, wx1 + 3, wy0 - 1, "wd3")
    s.rect(wx0 - 3, wy1 + 1, wx1 + 3, wy1 + 4, "wd3")
    s.rect(wx0 - 3, wy0, wx0 - 1, wy1, "wd3")
    s.rect(wx1 + 1, wy0, wx1 + 3, wy1, "wd3")
    s.rect((wx0 + wx1) // 2, wy0, (wx0 + wx1) // 2 + 1, wy1, "wd2")
    s.line([(wx0 + 5, wy0 + 6), (wx0 + 30, wy0 + 30)], "me4")      # crack
    s.line([(wx0 + 30, wy0 + 30), (wx0 + 26, wy0 + 44)], "me4")
    # ceiling beam + hanging meat
    s.rect(0, 0, W - 1, 8, "wd0")
    s.rect(0, 8, W - 1, 9, "le0")
    for i, hx in enumerate(range(18, W, 38)):
        if 160 < hx < 266:
            continue
        L = 14 + (i * 7) % 12
        s.line([(hx, 9), (hx, 9 + L)], "me1")
        s.line([(hx, 9 + L), (hx + 2, 12 + L), (hx, 14 + L)], "me2")
        top = 14 + L
        kind = i % 3
        if kind == 0:        # big ham
            s.ell(hx - 7, top, hx + 7, top + 22, "mt1")
            s.ell(hx - 7, top, hx + 5, top + 19, "mt3")
            s.ell(hx - 4, top + 3, hx, top + 9, "mt4")
            s.rect(hx - 1, top + 20, hx + 1, top + 26, "bo2")
        elif kind == 1:      # mutant leg with three toes
            s.line([(hx, top), (hx + 2, top + 26)], "mg1", 5)
            s.line([(hx - 1, top), (hx + 1, top + 25)], "mg2", 2)
            for t in (-3, 0, 3):
                s.line([(hx + 2, top + 26), (hx + 2 + t, top + 31)], "bo1")
        else:                # sausage links
            for k in range(4):
                s.ell(hx - 3, top + k * 7, hx + 3, top + k * 7 + 7, "mt2")
                s.px(hx - 1, top + k * 7 + 2, "mt5")
    # floor
    s.rect(0, floor_y, W - 1, H - 1, "wd1")
    for y in range(floor_y + 6, H, 8):
        s.rect(0, y, W - 1, y, "wd0")
    speckle(s, 0, floor_y, W - 1, H - 1, ["bl1", "wd0", "wd2"], 0.04, seed=9)
    s.ell(120, 210, 170, 222, alpha("bl0", 160))     # suspicious stain
    # smoker barrel left with coals
    cylinder_v(s, 18, 150, 50, 205, ["me0", "me1", "me2", "me3", "me1", "me0"])
    s.ell(18, 144, 50, 156, "me1")
    s.rect(24, 175, 44, 186, "bk")
    s.rect(25, 178, 43, 185, "fi1")
    s.rect(27, 180, 41, 184, "fi2")
    s.rect(31, 181, 37, 183, "fi4")
    s.rect(32, 100, 36, 146, "me0")
    for (x, y, r) in [(35, 92, 4), (38, 80, 5), (33, 66, 6)]:
        s.circ(x, y, r, (120, 110, 110, 90))
    # workbench right
    s.rect(330, 176, 420, 182, "wd3")
    s.rect(330, 183, 420, 186, "wd1")
    s.rect(334, 186, 338, 232, "wd1")
    s.rect(412, 186, 416, 232, "wd1")
    s.rect(345, 165, 362, 175, "me1")                # vise
    s.rect(350, 160, 356, 165, "me2")
    s.line([(370, 175), (392, 160)], "me3", 2)       # wrench
    s.rect(398, 168, 410, 175, "ru2")                # nozzle on the bench
    s.rect(410, 166, 414, 177, "br2")
    # tool silhouettes on the wall
    for (x, y) in [(345, 120), (362, 118), (380, 124), (398, 116)]:
        s.rect(x, y, x + 2, y + 24, "le0")
        s.rect(x - 3, y, x + 5, y + 6, "me1")
    return s
