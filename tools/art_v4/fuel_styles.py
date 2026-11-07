#!/usr/bin/env python3
"""v0.9.4: the rig's FUEL STYLES. One neutral style (the parts as rig_parts.py draws them) plus one
per fuel, from the user's Midjourney style guides (tools/art_v4/ref/style_fuel_<fuel>_mj.png, notes
in tools/art_v4/ref/RIG_FUEL_STYLES.md).

Details on today's shapes: every part keeps its outline (so tiers and part kinds still read at game
size); a style adds the fuel's details over it, in full colour (the recolour shader leaves these
sprites alone):
  rig_style_tank_<f>        over each tank of that fuel (windows, caps, drips, bands, glow)
  rig_style_rack_<f>_<n>    over the rack of n tanks      } these follow the LOADED tank's fuel
  rig_style_shroud_<f>      over the shroud (the sleeve)  } (GunRig swaps them on a tank swap),
  rig_style_body_<f>        over the receiver and grip    } and the hose takes the fuel's colours
  rig_style_pilot_<f>       at the igniter's pilot        } (GunRig.STYLE_HOSE)

Drawn pixel by pixel at 1 unit = 1 game pixel, each sprite in its part's own space (an "anchor":
the tank's bottom centre, the rack's origin, ...), so the overlays line up with the parts.

  python3 tools/art_v4/fuel_styles.py            # the PNGs + data/rig_style_art.gd
"""
import math, os, random
from PIL import Image

import rig_parts as R

ROOT = R.ROOT
OUT_DIR = os.path.join(ROOT, "assets", "sprites", "rig", "style")
DATA = os.path.join(ROOT, "data", "rig_style_art.gd")
TANK_PNG = os.path.join(ROOT, "assets", "sprites", "rig", "rig_tank.png")
OUT = (26, 16, 18, 255)
FUELS = ["fuel_lard", "fuel_thermite", "fuel_ion", "fuel_napalm", "fuel_hooch", "fuel_rad", "fuel_fryer"]


def rgba(c):
    if isinstance(c, tuple):
        return c if len(c) == 4 else c + (255,)
    c = c.lstrip("#")
    a = int(c[6:8], 16) if len(c) == 8 else 255
    return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16), a)


class Can:
    """A sprite canvas addressed in its part's space (the anchor sits at canvas ax, ay)."""
    def __init__(self, w, h, ax, ay):
        self.w, self.h, self.ax, self.ay = w, h, ax, ay
        self.im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.px = self.im.load()

    def layer(self):
        return Can(self.w, self.h, self.ax, self.ay)

    def p(self, x, y, c):
        X, Y = int(math.floor(x + self.ax)), int(math.floor(y + self.ay))
        if 0 <= X < self.w and 0 <= Y < self.h:
            self.px[X, Y] = rgba(c)

    def get(self, x, y):
        X, Y = int(math.floor(x + self.ax)), int(math.floor(y + self.ay))
        if 0 <= X < self.w and 0 <= Y < self.h:
            return self.px[X, Y]
        return (0, 0, 0, 0)

    def rect(self, x0, y0, x1, y1, c):
        for y in range(int(y0), int(y1) + 1):
            for x in range(int(x0), int(x1) + 1):
                self.p(x, y, c)

    def line(self, x0, y0, x1, y1, c):
        x0, y0, x1, y1 = int(round(x0)), int(round(y0)), int(round(x1)), int(round(y1))
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
        err = dx + dy
        while True:
            self.p(x0, y0, c)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy
                x0 += sx
            if e2 <= dx:
                err += dx
                y0 += sy

    def disc(self, cx, cy, r, c):
        for y in range(int(cy - r - 1), int(cy + r + 2)):
            for x in range(int(cx - r - 1), int(cx + r + 2)):
                if (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= r * r:
                    self.p(x, y, c)

    def ring(self, cx, cy, r, c, w=1.0):
        for y in range(int(cy - r - 1), int(cy + r + 2)):
            for x in range(int(cx - r - 1), int(cx + r + 2)):
                d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
                if r - w <= d <= r:
                    self.p(x, y, c)

    def poly(self, pts, c):
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        for y in range(int(min(ys)), int(max(ys)) + 1):
            for x in range(int(min(xs)), int(max(xs)) + 1):
                if _inside(x + 0.5, y + 0.5, pts):
                    self.p(x, y, c)

    def outline(self, c=OUT):
        """A 1 px outline around what's drawn (outside it)."""
        src = [[self.px[x, y][3] > 0 for x in range(self.w)] for y in range(self.h)]
        for y in range(self.h):
            for x in range(self.w):
                if src[y][x]:
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < self.w and 0 <= ny < self.h and src[ny][nx]:
                        self.px[x, y] = rgba(c)
                        break
        return self

    def over(self, other):
        self.im.alpha_composite(other.im)
        self.px = self.im.load()
        return self


def _inside(x, y, pts):
    n, c = len(pts), False
    j = n - 1
    for i in range(n):
        xi, yi = pts[i]
        xj, yj = pts[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi + 1e-9) + xi:
            c = not c
        j = i
    return c


def ramp(v, cols):
    """A value 0..1 onto a list of colours, dark to light."""
    return cols[max(0, min(len(cols) - 1, int(v * len(cols))))]


# ------------------------------------------------------------------ the tank (its sprite's own pixels)
TANK = Image.open(TANK_PNG).convert("RGBA")
TPX = TANK.load()
TW, TH = TANK.size
# where things are on the tank sprite (tank pixels; its origin, the bottom centre, is 18,103)
VALVE = (16, 1, 25, 17)                # the valve and its cap
WHEEL = (26, 6, 31, 12)
DOME = (17, 37)                        # rows
BAND = (38, 44)                        # the shoulder band
GLASS = (18, 50, 25, 80)               # the sight-glass's inside
FOOT = (84, 91)                        # the foot band
BASE = (92, 101)


def tank_solid(x, y):
    return 0 <= x < TW and 0 <= y < TH and TPX[x, y][3] > 128


def tank_row(y):
    xs = [x for x in range(TW) if tank_solid(x, y)]
    return (min(xs), max(xs)) if xs else (0, -1)


def tank_value(x, y):
    r, g, b, a = TPX[x, y]
    return (r + g + b) / (3 * 255.0)


def tank_canvas():
    # 4 px spare at the sides, 14 above (insulators, caps)
    return Can(TW + 8, TH + 16, 4, 14)


def glass(c, cols, seed=1, fill=None):
    """Paint the sight glass: cols dark->light, a lit stripe left of centre."""
    x0, y0, x1, y1 = GLASS
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            t = 0.55 + 0.35 * math.cos((x - (x0 + 2.5)) / 4.2)
            if x == x1:
                t -= 0.3
            if fill is not None:
                t = fill(x, y, t)
            if t is None:
                continue
            c.p(x, y, ramp(max(0.0, min(0.999, t)), cols))


def recolour_px(c, box, cols, keep_dark=True):
    """Paint a box of the tank's own pixels onto a ramp by their grey value (brass valves...)."""
    x0, y0, x1, y1 = box
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if not tank_solid(x, y):
                continue
            v = tank_value(x, y)
            if keep_dark and v < 0.16:
                c.p(x, y, OUT)
                continue
            c.p(x, y, ramp(min(0.999, v * 1.1), cols))


def drip(c, x, y0, length, cols, w=1, blob=True):
    """A drip hanging from y0: cols = (dark, base, light)."""
    for y in range(y0, y0 + length):
        for k in range(w):
            c.p(x + k, y, cols[1])
        c.p(x - 1, y, cols[0]) if w > 1 else None
    c.p(x, y0, cols[2])
    if blob:
        c.disc(x + w / 2.0, y0 + length, max(1.0, w * 0.75 + 0.5), cols[1])
        c.p(x, y0 + length - 1, cols[2])


def band(c, rows, cols, hazard=None, rivets=None):
    """Repaint a band of the tank (rows y0..y1) inside its outline: cols dark->light by row."""
    y0, y1 = rows
    for y in range(y0 + 1, y1):
        a, b = tank_row(y)
        for x in range(a + 2, b - 1):
            t = 1.0 - (y - y0) / float(y1 - y0)
            col = ramp(min(0.999, 0.25 + t * 0.7), cols)
            if hazard and ((x + y) // 3) % 2 == 0:
                col = hazard
            c.p(x, y, col)
        if rivets:
            for x in range(a + 4, b - 2, 6):
                c.p(x, (y0 + y1) // 2, rivets)


# ------------------------------------------------------------------ each fuel's tank
def tank_rad():
    c = tank_canvas()
    G = ["#1f4a12", "#2f7a1a", "#4fb02a", "#7ee83a", "#c8ff7a"]
    glass(c, G)
    for (x, y) in ((20, 56), (23, 63), (19, 70), (22, 76)):
        c.p(x, y, "#e8ffb0")                                        # bubbles
    # the hazard band at the shoulder
    band(c, BAND, ["#5a4a10", "#a8861a", "#e0b62a", "#f4d460"], hazard="#1c1a16")
    # a trefoil porthole on the dome
    cx, cy = 13.5, 27.5
    c.disc(cx, cy, 5.2, "#1c1a16")
    c.disc(cx, cy, 4.0, "#5fd12a")
    c.disc(cx - 0.8, cy - 0.8, 2.2, "#a8f86a")
    for a in (math.radians(-90), math.radians(30), math.radians(150)):
        for r in (1.5, 2.3, 3.1):
            for da in (-0.32, 0.0, 0.32):
                c.p(cx + math.cos(a + da) * r - 0.5, cy + math.sin(a + da) * r - 0.5, "#24401a")
    c.disc(cx, cy, 0.9, "#24401a")
    # a gauge on the neck
    g = c.layer()
    g.disc(12.5, 10.5, 3.2, "#d6dade")
    g.p(12, 10, "#c82a1a"), g.p(11, 9, "#c82a1a"), g.p(13, 11, "#4a4a50")
    g.rect(15, 10, 16, 11, "#6a6a72")
    g.outline()
    c.over(g)
    # slime: from the valve over the dome, drips down past the band
    s = c.layer()
    S = ("#2e6a14", "#5fd12a", "#b8ff6a")
    for y in range(15, 20):
        a, b = tank_row(y)
        for x in range(max(a + 1, 15), min(b, 28)):
            if (x * 7 + y * 3) % 5 != 0:
                s.p(x, y, S[1] if y > 15 else S[2])
    for x, y0, l, w in ((19, 17, 6, 2), (24, 18, 15, 2), (29, 20, 21, 1), (8, 33, 11, 2), (32, 25, 5, 1)):
        drip(s, x, y0, l, S, w)
    s.outline("#163a0c")
    c.over(s)
    return c


def tank_fryer():
    c = tank_canvas()
    O = ["#5a3a10", "#a8701a", "#e8a82a", "#ffd060", "#fff0a8"]
    def oil(x, y, t):
        if y < 55:                                                    # air over the oil
            return 0.05 if x != GLASS[2] else 0.0
        if y == 55:
            return 0.95
        return t
    glass(c, O, fill=oil)
    for (x, y) in ((20, 60), (22, 64), (19, 68), (23, 71), (21, 75), (20, 79), (24, 58)):
        c.p(x, y, "#fff6c8")
        c.p(x + 1, y, "#ffe080")
    # brass valve fittings
    recolour_px(c, VALVE, ["#3a2a10", "#7a5a20", "#b08a34", "#e0c060", "#fff0a0"])
    recolour_px(c, WHEEL, ["#3a2a10", "#7a5a20", "#b08a34", "#e0c060", "#fff0a0"])
    # oil dribbles from the valve, glossy
    s = c.layer()
    S = ("#7a4a10", "#d89a2a", "#ffe07a")
    for x, y0, l, w in ((16, 16, 9, 1), (23, 17, 15, 2), (27, 18, 5, 1), (11, 21, 22, 1), (31, 22, 14, 1)):
        drip(s, x, y0, l, S, w)
    s.outline("#4a2a0c")
    c.over(s)
    # rust on the base and the foot
    random.seed(4)
    for _ in range(26):
        x, y = random.randint(8, 32), random.randint(FOOT[0], BASE[1])
        if tank_solid(x, y) and tank_value(x, y) > 0.2:
            c.p(x, y, random.choice(["#8e3b20", "#b8552c", "#6a2a14"]))
    return c


def tank_hooch():
    c = tank_canvas()
    L = ["#8a7a3a", "#b8a85a", "#e0d080", "#f4ecb0", "#fffbe0"]
    Gl = ["#5a6a70", "#8a9aa2", "#c4d2d8", "#e8f2f6", "#ffffff"]
    def half(x, y, t):
        return t if y >= 64 else None
    glass(c, Gl)
    glass(c, L, fill=half)
    c.rect(GLASS[0], 64, GLASS[2] - 1, 64, "#fffbe0")                # the hooch's surface
    # a glass sheen down the dome and body: a jug, not a steel tank
    for y in range(20, 37):
        c.p(29, y, "#eef6fa"), c.p(30, y, "#c8d8e0")
    for y in range(47, 82):
        c.p(30, y, "#eef6fa")
    # brass bands
    BR = ["#4a3410", "#8a6a24", "#c8a040", "#f0d878"]
    band(c, BAND, BR)
    band(c, FOOT, BR)
    # XXX daubed on the body
    for k, (x0, y0) in enumerate(((8, 64), (8, 69), (8, 74))):
        for d in range(3):
            c.p(x0 + d, y0 + d, "#ece6da")
            c.p(x0 + 2 - d, y0 + d, "#ece6da")
    # a cork in the neck, lashed with twine
    k = c.layer()
    for y in range(-3, 6):
        for x in range(16, 26):
            if y == -3 and x in (16, 25):
                continue
            v = 0.55 + 0.25 * math.cos((x - 19.5) / 3.0) - (0.15 if y > 3 else 0)
            col = ramp(min(0.999, v), ["#5a3a1c", "#8a5a30", "#b07a48", "#d09a60"])
            if (x * 5 + y * 3) % 7 == 0:
                col = "#6a4424"
            k.p(x, y, col)
    k.outline()
    c.over(k)
    t = c.layer()
    T = ["#6a5430", "#a88a58", "#d8c088"]
    for y in range(6, 17):
        a, b = 16, 26
        for x in range(a, b):
            t.p(x, y, T[(x + y * 2) % 3])
    for (x, y) in ((15, 14), (14, 16), (13, 17), (27, 12), (28, 14), (29, 15), (27, 16)):
        t.p(x, y, T[1])                                               # frayed ends
    t.outline()
    c.over(t)
    return c


def tank_ion():
    c = tank_canvas()
    C = ["#06222c", "#0c4a5c", "#1e8aa8", "#6fe8ff", "#e8fbff"]
    glass(c, ["#06222c", "#0a3646", "#0e4a5c", "#125a6e", "#16667a"])
    # lightning down the glass
    random.seed(7)
    for bolt in range(2):
        x = GLASS[0] + 2 + bolt * 3
        for y in range(GLASS[1], GLASS[3] + 1):
            x = max(GLASS[0], min(GLASS[2] - 1, x + random.choice((-1, 0, 0, 1))))
            c.p(x, y, C[4] if y % 4 else C[3])
            if random.random() < 0.18:
                bx = x
                for k in range(random.randint(1, 3)):
                    bx = max(GLASS[0], min(GLASS[2], bx + random.choice((-1, 1))))
                    c.p(bx, y + k, C[3])
    # duct tape patched over the dome, a hazard sticker half under it
    h = c.layer()
    h.rect(9, 25, 13, 29, "#e0b62a")
    h.line(9, 29, 13, 25, "#1c1a16"), h.line(9, 27, 11, 25, "#1c1a16")
    h.outline()
    c.over(h)
    T = ["#6a6e76", "#8a8e96", "#b8bcc4", "#dfe2e6"]
    tp = c.layer()
    for (x0, y0, x1, y1, w) in ((7, 31, 31, 21, 4), (12, 20, 29, 33, 3)):
        n = max(abs(x1 - x0), abs(y1 - y0))
        for i in range(n + 1):
            x = x0 + (x1 - x0) * i / n
            y = y0 + (y1 - y0) * i / n
            for k in range(w):
                yy = int(y) + k
                if tank_solid(int(x), yy) and 17 < yy < 38:
                    tp.p(x, yy, T[3] if k == 0 else (T[2] if k < w - 1 else T[1]))
    c.over(tp)
    # insulators in place of the valve: white discs, copper coils, a terminal post
    s = c.layer()
    W = ["#7a7a88", "#b8b8c8", "#e6e6f0", "#ffffff"]
    Cu = ["#6a3010", "#a85a24", "#d88a40"]
    s.rect(20, -11, 21, -7, "#3a3a42")
    y = -7
    for k in range(4):
        for yy in range(y, y + 3):
            for x in range(14, 28):
                v = 0.4 + 0.5 * math.cos((x - 18.5) / 4.5) - (0.3 if yy == y + 2 else 0)
                s.p(x, yy, ramp(max(0.0, min(0.999, v)), W))
        y += 3
        if k < 3:
            for yy in range(y, y + 2):
                for x in range(16, 26):
                    s.p(x, yy, Cu[(x + yy) % 3])
            y += 2
    s.rect(17, y, 24, 17, "#2a2a32")
    s.rect(18, y, 19, 17, "#4a4a56")
    # a wire hook over the old wheel
    for (x, yy) in ((28, 4), (29, 4), (30, 5), (31, 6), (31, 7), (31, 8), (30, 9), (29, 10), (28, 10), (28, 11), (29, 12)):
        s.p(x, yy, "#2a2a30")
    s.rect(26, 6, 27, 9, "#a85a24")
    s.outline()
    c.over(s)
    return c


def tank_thermite():
    c = tank_canvas()
    M = ["#2a1410", "#7a2a10", "#ff7a1a", "#ffb02a", "#ffe08a"]
    def molten(x, y, t):
        return 0.08
    glass(c, M, fill=molten)
    random.seed(11)
    x = 21
    for y in range(GLASS[1], GLASS[3] + 1):                           # a glowing crack down the glass
        x = max(GLASS[0] + 1, min(GLASS[2] - 2, x + random.choice((-1, 0, 0, 1))))
        c.p(x, y, M[4]), c.p(x - 1, y, M[2]), c.p(x + 1, y, M[3])
    # cracks in the body
    for (x0, y0, steps) in ((29, 48, 30), (9, 52, 22), (25, 22, 12), (12, 88, 6)):
        x, y = x0, y0
        for i in range(steps):
            if tank_solid(x, y) and tank_value(x, y) > 0.15:
                c.p(x, y, M[3] if i % 3 else M[4])
            x += random.choice((-1, 0, 1))
            y += 1
    # slag crusted on the shoulders
    s = c.layer()
    SL = ["#3a302c", "#5a4c46", "#7a6a62", "#9a8a80"]
    for (cx, cy, r) in ((10.5, 26.5, 4.2), (14.5, 22.5, 3.0), (29.5, 27.5, 3.6), (26.5, 33.5, 2.6), (8.5, 96.5, 3.0), (31.5, 97.0, 2.4)):
        for yy in range(int(cy - r - 1), int(cy + r + 2)):
            for xx in range(int(cx - r - 1), int(cx + r + 2)):
                d = math.hypot(xx + 0.5 - cx, yy + 0.5 - cy) + random.uniform(-0.6, 0.6)
                if d <= r:
                    v = 0.45 + 0.4 * ((cx - xx) + (cy - yy)) / (2 * r) + random.uniform(-0.1, 0.1)
                    s.p(xx, yy, ramp(max(0.0, min(0.999, v)), SL))
    s.outline()
    c.over(s)
    # molten drips off the foot
    d = c.layer()
    D = ("#7a2a10", "#ff8a1a", "#ffe08a")
    for x, y0, l in ((10, 90, 9), (17, 91, 5), (27, 90, 11), (33, 89, 4)):
        drip(d, x, y0, l, D, 1)
    d.outline("#2a1410")
    c.over(d)
    return c


def tank_napalm():
    c = tank_canvas()
    N = ["#1e3a12", "#2e5a1a", "#3e6a24", "#4e7a2e", "#5e8a36"]
    def murk(x, y, t):
        if y <= 51:
            return None
        return t * 0.8
    glass(c, N, fill=murk)
    c.rect(GLASS[0], 50, GLASS[2], 51, "#9ab84a")                   # scum on top
    c.p(19, 52, "#7a9a3a"), c.p(23, 52, "#7a9a3a")
    MUD = ["#2e1e0e", "#4a3218", "#6a4a2a", "#7a5a34"]
    random.seed(5)
    for y in range(70, GLASS[3] + 1):                                  # mud settled at the bottom
        for x in range(GLASS[0], GLASS[2] + 1):
            if y > 72 or random.random() < (y - 69) / 4.0:
                c.p(x, y, random.choice(MUD))
    for (x, y) in ((20, 58), (22, 62), (19, 66), (24, 55)):
        c.ring(x + 0.5, y + 0.5, 1.4, "#8ab85a", 0.7)
    # riveted olive-drab straps
    OD = ["#2e3620", "#3e4a28", "#5a6a3a", "#6e7e48"]
    band(c, BAND, OD, rivets="#b0b890")
    band(c, FOOT, OD, rivets="#b0b890")
    # swamp scum on the base
    for _ in range(30):
        x, y = random.randint(7, 33), random.randint(BASE[0], BASE[1])
        if tank_solid(x, y) and tank_value(x, y) > 0.2:
            c.p(x, y, random.choice(["#4a5a24", "#5a4a24", "#3a4a1c"]))
    return c


def tank_lard():
    c = tank_canvas()
    F = ["#7a6a3a", "#9a8a50", "#c8b878", "#e8dca0", "#f8f0c8"]
    glass(c, ["#a89a60", "#c8b878", "#d8cc90", "#e8dca8", "#f0e6b8"])
    # congealed fat over the dome, running down in thick drips
    s = c.layer()
    for y in range(DOME[0], DOME[1] + 1):
        a, b = tank_row(y)
        for x in range(a + 1, b):
            v = 0.55 + 0.35 * math.cos((x - 14.0) / 6.0) - (y - DOME[0]) * 0.008
            s.p(x, y, ramp(max(0.0, min(0.999, v)), F))
    for x, y0, l, w in ((7, 36, 10, 2), (11, 36, 22, 2), (16, 37, 7, 2), (20, 36, 15, 2), (25, 37, 26, 2), (29, 36, 12, 2), (33, 36, 5, 1)):
        for y in range(y0, y0 + l):
            for k in range(w):
                s.p(x + k, y, F[3] if k == 0 else F[2])
        s.disc(x + w / 2.0, y0 + l, w * 0.75 + 0.4, F[2])
        s.p(x, y0 + l - 1, F[4])
    s.outline("#5a4a24")
    c.over(s)
    # cheesecloth tied over the valve, twine round the body
    k = c.layer()
    CL = ["#8a867a", "#b0ac9e", "#d0ccc0", "#e8e4d8"]
    for y in range(-2, 7):
        w = 6 + min(y + 2, 3)
        for x in range(21 - w, 21 + w):
            v = 0.6 + 0.3 * math.cos((x - 19) / 3.5) - (0.25 if (x + y) % 4 == 0 else 0)
            k.p(x, y, ramp(max(0.0, min(0.999, v)), CL))
    for x in range(13, 29, 2):                                          # the cloth's ragged hem
        k.p(x, 7, CL[1]), k.p(x + 1, 8, CL[0]) if x % 4 == 1 else None
    k.rect(14, 5, 27, 5, "#8a6a40")
    k.outline()
    c.over(k)
    for x in range(7, 34):                                             # twine round the body
        for y in (61 + (x % 6 == 0), 64 + (x % 5 == 0)):
            if tank_solid(x, y):
                c.p(x, y, "#a8885a" if x % 3 else "#7a5e38")
    return c


TANKS = {"fuel_rad": tank_rad, "fuel_fryer": tank_fryer, "fuel_hooch": tank_hooch, "fuel_ion": tank_ion,
         "fuel_thermite": tank_thermite, "fuel_napalm": tank_napalm, "fuel_lard": tank_lard}


# ------------------------------------------------------------------ the shroud (the sleeve), in its sprite's space
# rig_shroud_*: the sleeve's body is x 3..24, y 4..15 (28 x 20 canvas, origin -57, 11)
SX0, SY0, SX1, SY1 = 3, 4, 24, 15


def shroud_canvas():
    return Can(28 + 8, 20 + 10, 4, 6)


def sleeve(c, cols, top=SY0, bot=SY1, x0=SX0, x1=SX1, sag=None):
    for x in range(x0, x1 + 1):
        b = bot + (sag(x) if sag else 0)
        for y in range(top, b + 1):
            t = 1.0 - (y - top) / float(max(1, b - top))
            c.p(x, y, ramp(min(0.999, 0.15 + t * 0.85), cols))


def shroud_rad():
    c = shroud_canvas()
    CV = ["#2e3620", "#46522c", "#5e6a3a", "#7a8650", "#949e66"]
    sleeve(c, CV, SY0 - 1, SY1 + 1)
    for x in (7, 12, 17, 21):                                          # wrinkles
        c.line(x, SY0, x + 2, SY1, "#46522c")
    c.line(SX0 + 4, SY1 + 1, SX0 + 11, SY0 - 1, "#3a2414")             # the strap
    c.line(SX0 + 5, SY1 + 1, SX0 + 12, SY0 - 1, "#5a3a20")
    c.rect(SX0 + 7, 9, SX0 + 9, 11, "#c8b060")                         # its buckle
    c.p(SX0 + 8, 10, "#3a2414")
    c.outline()
    return c


def shroud_fryer():
    c = shroud_canvas()
    P = ["#2e2624", "#4a3c36", "#6a5248", "#8a6a58", "#a8846a"]
    for x in range(SX0, SX1 + 1):                                       # a rounded pot body
        bulge = int(3.5 * math.sin(math.pi * (x - SX0) / float(SX1 - SX0)))
        for y in range(SY0 - bulge, SY1 + bulge // 2 + 1):
            t = 1.0 - (y - (SY0 - bulge)) / float(SY1 - SY0 + bulge * 1.5)
            c.p(x, y, ramp(max(0.0, min(0.999, 0.1 + t * 0.9)), P))
    random.seed(3)
    for _ in range(22):
        x, y = random.randint(SX0, SX1), random.randint(SY0 - 2, SY1 + 1)
        if c.get(x, y)[3]:
            c.p(x, y, random.choice(["#8e3b20", "#b8552c", "#6a2a14"]))
    c.line(SX0 + 3, SY1 + 1, SX1 - 3, SY1 + 1, "#6a2a14")
    c.outline()
    return c


def shroud_hooch():
    c = shroud_canvas()
    B = ["#5a4428", "#7a6038", "#a88a5a", "#c8a870", "#dcc088"]
    sleeve(c, B, SY0 - 2, SY1 + 1, SX0 + 1, SX1 - 1, sag=lambda x: 1 + int(1.5 * math.sin(x * 1.3)) + (2 if x % 7 == 3 else 0))
    for y in range(SY0 - 1, SY1 + 3):
        for x in range(SX0 + 1, SX1):
            if (x + y) % 3 == 0 and c.get(x, y)[3]:
                c.p(x, y, "#7a6038")                                   # the weave
    c.line(SX0 + 1, SY0 + 1, SX1 - 1, SY0 + 3, "#dcc088")
    c.outline()
    return c


def shroud_ion():
    c = shroud_canvas()
    RB = ["#101014", "#1c1c22", "#2a2a32", "#3c3c46", "#50505c"]
    sleeve(c, RB, SY0 - 1, SY1 + 1)
    T = ["#6a6e76", "#8a8e96", "#b8bcc4", "#dfe2e6"]
    for x0 in (SX0 + 3, SX1 - 6):                                       # duct tape bands
        for x in range(x0, x0 + 3):
            for y in range(SY0 - 1, SY1 + 2):
                c.p(x, y, T[3] if x == x0 else T[2] if x == x0 + 1 else T[1])
    c.rect(SX0 + 9, SY0 + 2, SX0 + 13, SY0 + 5, "#e0b62a")              # a warning sticker
    c.line(SX0 + 9, SY0 + 5, SX0 + 12, SY0 + 2, "#1c1a16")
    c.outline()
    return c


def shroud_thermite():
    c = shroud_canvas()
    CH = ["#1a1416", "#2a2226", "#3a3036", "#4c4046", "#5e5058"]
    sleeve(c, CH, SY0, SY1)
    for y in (SY0 + 4, SY0 + 7):                                         # glowing vent slots
        c.rect(SX0 + 4, y, SX1 - 4, y, "#ff8a1a")
        c.rect(SX0 + 6, y, SX1 - 8, y, "#ffd060")
    for x in range(SX0 + 1, SX1, 5):                                     # rivets
        c.p(x, SY1 - 1, "#6a5a5e")
    g = c.layer()                                                        # a glass tube on top
    for x in range(SX0 + 1, SX1):
        for y in range(SY0 - 5, SY0):
            g.p(x, y, "#e8f2f6" if y == SY0 - 4 else ("#9ab0ba" if y == SY0 - 1 else "#c4d4dc"))
    g.rect(SX0 + 5, SY0 - 2, SX1 - 6, SY0 - 2, "#ff7a1a")               # a molten thread inside it
    g.outline()
    c.over(g)
    c.outline()
    return c


def shroud_napalm():
    c = shroud_canvas()
    RB = ["#1a1e16", "#262c20", "#323a2a", "#3e4834", "#4a5640"]
    sleeve(c, RB, SY0 - 1, SY1 + 1)
    for x in range(SX0, SX1 + 1, 3):                                     # brass coil wound round it
        c.line(x, SY1 + 1, x + 3, SY0 - 1, "#b89a4a")
        c.line(x + 1, SY1 + 1, x + 4, SY0 - 1, "#e0c070")
    c.outline()
    return c


def shroud_lard():
    c = shroud_canvas()
    TP = ["#0e0e12", "#18181c", "#24242a", "#34343c", "#44444e"]
    sleeve(c, TP, SY0 - 2, SY1, SX0 - 1, SX1 + 1, sag=lambda x: 2 + int(2.2 * math.sin((x - SX0) / 3.2)) % 3)
    for x in (SX0 + 4, SX0 + 12, SX1 - 3):                               # little hooks hold it
        c.p(x, SY1 + 3, "#8a8a92"), c.p(x, SY1 + 4, "#8a8a92"), c.p(x + 1, SY1 + 5, "#8a8a92")
    c.line(SX0, SY0 - 1, SX1, SY0 - 1, "#50505c")
    c.outline()
    return c


SHROUDS = {"fuel_rad": shroud_rad, "fuel_fryer": shroud_fryer, "fuel_hooch": shroud_hooch, "fuel_ion": shroud_ion,
           "fuel_thermite": shroud_thermite, "fuel_napalm": shroud_napalm, "fuel_lard": shroud_lard}


# ------------------------------------------------------------------ the receiver and grip (rig_body: 36 x 32, origin 9, 11)
# the receiver is x 1..30, y 6..14; the grip runs from x 10..18 at y 15 down to x 7..15 at y 30
def body_canvas():
    return Can(36 + 4, 32 + 4, 2, 2)


def body_rad():
    c = body_canvas()
    c.rect(19, 8, 25, 11, "#e0b62a")
    for x in range(19, 26, 3):
        c.line(x, 11, x + 2, 8, "#1c1a16")
    return c


def body_fryer():
    c = body_canvas()
    random.seed(8)
    for _ in range(18):
        x, y = random.randint(2, 29), random.randint(7, 13)
        c.p(x, y, random.choice(["#8e3b20", "#b8552c", "#6a2a14"]))
    for y in range(14, 20):
        c.p(12, y, "#d89a2a")
    c.p(12, 20, "#ffe07a")
    return c


def body_hooch():
    c = body_canvas()
    for k, y in enumerate(range(17, 28, 2)):                              # copper wire wound round the grip
        x0 = 10 - (y - 15) * 3 // 15
        c.line(x0, y + 1, x0 + 8, y - 1, "#c86a2a" if k % 2 else "#e08a48")
    return c


def body_ion():
    c = body_canvas()
    c.rect(4, 8, 9, 11, "#e0b62a")                                        # a warning sticker
    c.line(5, 11, 7, 9, "#1c1a16"), c.p(8, 9, "#1c1a16")
    b = c.layer()                                                         # a battery pack on the grip
    b.rect(8, 18, 15, 25, "#1e5a5a")
    b.rect(8, 18, 15, 18, "#3fa0a0")
    for (x, y) in ((10, 20), (11, 20), (11, 21), (13, 22), (13, 23), (10, 23), (12, 24)):
        b.p(x, y, "#8af0e0")
    b.rect(14, 20, 14, 21, "#ff4a3a")
    b.outline()
    c.over(b)
    return c


def body_thermite():
    c = body_canvas()
    random.seed(12)
    x, y = 3, 9
    for i in range(26):                                                    # a glowing seam along the receiver
        c.p(x, y, "#ffb02a" if i % 4 else "#ffe08a")
        x += 1
        y = max(7, min(13, y + random.choice((-1, 0, 0, 1))))
    s = c.layer()
    s.disc(15.5, 19.5, 2.4, "#5a4c46")
    s.p(14, 18, "#7a6a62"), s.p(15, 18, "#9a8a80")
    s.outline()
    c.over(s)
    return c


def body_napalm():
    c = body_canvas()
    c.rect(3, 7, 13, 13, "#4e5a32")                                        # olive paint, a stencil
    c.rect(3, 7, 13, 7, "#6e7e48")
    for x in (5, 8, 11):
        c.p(x, 10, "#c8c09a"), c.p(x, 11, "#c8c09a")
    return c


def body_lard():
    c = body_canvas()
    for y in range(17, 29, 3):                                               # twine round the grip
        x0 = 10 - (y - 15) * 3 // 15
        c.line(x0, y, x0 + 8, y + 1, "#a8885a")
    c.p(4, 14, "#e8dca0"), c.p(4, 15, "#e8dca0"), c.p(4, 16, "#c8b878")      # a smear of fat
    return c


BODIES = {"fuel_rad": body_rad, "fuel_fryer": body_fryer, "fuel_hooch": body_hooch, "fuel_ion": body_ion,
          "fuel_thermite": body_thermite, "fuel_napalm": body_napalm, "fuel_lard": body_lard}


# ------------------------------------------------------------------ the igniter's pilot (anchor: the pilot point)
def pilot_canvas():
    return Can(13, 15, 6, 11)


def pilot(fid):
    c = pilot_canvas()
    if fid == "fuel_rad":
        c.disc(0.5, -1.5, 2.6, "#5fd12a"), c.disc(0.5, -1.5, 1.4, "#d8ff9a")
    elif fid == "fuel_fryer":
        c.poly([(-2, 1), (0.5, -8), (3, 1)], "#ff8a2a"), c.poly([(-0.5, 1), (0.5, -4), (1.5, 1)], "#ffe08a")
    elif fid == "fuel_hooch":
        c.disc(0.5, -1.0, 2.0, "#ff8a2a"), c.disc(0.5, -1.0, 1.0, "#ffe08a"), c.p(2, -5, "#ffb04a")
    elif fid == "fuel_ion":
        for (x, y) in ((0, -1), (1, -2), (2, -2), (3, -3), (4, -3), (5, -4), (1, 0), (2, 1), (3, 1), (-1, -2), (-2, -3), (-2, -4)):
            c.p(x, y, "#8fe8ff")
        c.p(0, -1, "#ffffff"), c.p(3, -3, "#ffffff")
    elif fid == "fuel_thermite":
        c.disc(0.5, -1.0, 1.6, "#ff8a1a"), c.p(0, -1, "#ffe08a")
        for y in range(1, 4):
            c.p(0, y, "#ff7a1a")
        c.p(0, 4, "#ffd060"), c.p(2, 2, "#ffb02a"), c.p(-2, 3, "#ffb02a")
    elif fid == "fuel_napalm":
        c.disc(0.5, -1.0, 1.8, "#6a8a2a"), c.disc(0.5, -1.0, 0.9, "#c8e07a")
    else:
        c.poly([(-1.5, 1), (0.5, -5), (2.5, 1)], "#ffb040"), c.p(0, -1, "#ffe8a0"), c.p(1, -1, "#ffe8a0")
    return c


# ------------------------------------------------------------------ the rack (anchor: tank 1's bottom centre on the roof)
# rack n: x from -34(n-1)-19 to +19, the base rail y -6..0, the middle rail y -36..-32, uprights at the
# tanks' edges; the filter stands at x 3..17. A tank is 104 tall, its valve's top at y -102, x +3.
def rack_canvas(n):
    left = 34 * (n - 1) + 28
    return Can(left + 44, 140, left, 134)


def tank_cx(i):
    return -34 * i


def pipe(c, pts, cols, w=3):
    """A pipe through points, w px thick, lit from above."""
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
        for i in range(n + 1):
            x = x0 + (x1 - x0) * i / n
            y = y0 + (y1 - y0) * i / n
            for k in range(w):
                if abs(x1 - x0) >= abs(y1 - y0):
                    c.p(x, y + k - w // 2, cols[min(len(cols) - 1, len(cols) - 1 - k)])
                else:
                    c.p(x + k - w // 2, y, cols[min(len(cols) - 1, k + 1)])


def handle_arch(c, n, cols):
    L, Rr = tank_cx(n - 1) - 19, 19
    pipe(c, [(L + 1, -34), (L + 1, -110), (L + 5, -114), (Rr - 5, -114), (Rr - 1, -110), (Rr - 1, -34)], cols, 3)


def rack_rad(n):
    c = rack_canvas(n)
    p = c.layer()
    RU = ["#2a1e18", "#5a3a28", "#8e5a3a", "#b07a50"]
    handle_arch(p, n, RU)
    for x in range(tank_cx(n - 1) - 18, 19, 9):
        p.p(x, -113, "#b8552c"), p.p(x + 1, -112, "#8e3b20")              # rust
    p.outline()
    c.over(p)
    g = c.layer()                                                       # two gauges on the middle rail
    for gx in (8.5, 15.5):
        g.disc(gx, -40.5, 3.2, "#d6dade")
        g.p(gx - 0.5, -41, "#c82a1a"), g.p(gx + 0.5, -42, "#c82a1a")
        g.rect(gx - 0.5, -37.5, gx, -36, "#4a4a50")
    g.outline()
    c.over(g)
    return c


def rack_fryer(n):
    c = rack_canvas(n)
    p = c.layer()
    handle_arch(p, n, ["#2a1e18", "#4a3a30", "#6a5448", "#8a6e5e"])
    p.outline()
    c.over(p)
    m = c.layer()                                                       # the fry basket: wire mesh round the tanks' feet
    L, Rr = tank_cx(n - 1) - 19, 19
    for x in range(L + 1, Rr):
        for y in range(-30, -6):
            if (x - L) % 3 == 0 or (y + 30) % 3 == 0:
                m.p(x, y, "#3a3430" if (x + y) % 2 else "#6a625a")
    m.rect(L, -31, Rr, -31, "#8a7a6e")
    c.over(m)
    s = c.layer()                                                       # the basket's side wall, hanging off the left end
    for x in range(L - 8, L):
        for y in range(-40, -4):
            if (x - L) % 3 == 0 or y % 3 == 0:
                s.p(x, y, "#4a4440" if (x + y) % 2 else "#7a7068")
    s.rect(L - 8, -41, L - 1, -41, "#8a7a6e")
    c.over(s)
    g = c.layer()                                                       # the oil-level glass on the rail
    gx, gy = 9.5, -42.5
    g.disc(gx, gy, 5.6, "#2a2a2e")
    g.disc(gx, gy, 4.5, "#3a2a1a")
    for y in range(int(gy - 1), int(gy + 5)):
        for x in range(int(gx - 5), int(gx + 5)):
            if math.hypot(x + 0.5 - gx, y + 0.5 - gy) <= 4.3:
                g.p(x, y, "#f2b630" if y > gy else "#ffd860")
    g.p(gx - 2, gy + 1, "#fff6c8"), g.p(gx + 1, gy + 2, "#fff6c8"), g.p(gx - 1, gy - 3, "#c8d8e0")
    g.outline()
    c.over(g)
    return c


def rack_hooch(n):
    c = rack_canvas(n)
    p = c.layer()
    Cu = ["#3a1a0c", "#6a3418", "#8a4a2a", "#b06a3e"]
    # the still's coil: copper tubing looping from valve to valve across the tops
    pts = []
    for i in range(n):
        x = tank_cx(i) + 3
        pts += [(x, -104), (x - 6, -114), (x - 14, -108), (x - 10, -100)]
    if len(pts) > 2:
        sm = []
        for k in range(len(pts) - 1):
            (x0, y0), (x1, y1) = pts[k], pts[k + 1]
            for t in range(6):
                sm.append((x0 + (x1 - x0) * t / 6.0, y0 + (y1 - y0) * t / 6.0))
        pipe(p, sm[:-12] if n > 1 else sm, Cu, 2)
    p.outline()
    c.over(p)
    j = c.layer()                                                       # a mason jar at the rack's left foot
    jx = tank_cx(n - 1) - 25
    j.rect(jx, -13, jx + 7, -1, "#c4d4dc")
    j.rect(jx + 1, -8, jx + 6, -1, "#8ab07a")
    j.rect(jx + 1, -7, jx + 6, -7, "#b8d8a0")
    j.rect(jx + 1, -15, jx + 6, -14, "#9a9aa2")
    j.p(jx + 1, -12, "#ffffff"), j.p(jx + 1, -11, "#ffffff")
    j.outline()
    c.over(j)
    return c


def rack_ion(n):
    c = rack_canvas(n)
    p = c.layer()
    L = tank_cx(n - 1) - 14
    for x in range(L, 26):                                              # a wire bar across the necks
        p.p(x, -92, "#2a2a32"), p.p(x, -91, "#4a4a56")
    for i in range(n):                                                  # a hook over each one
        x = tank_cx(i) - 6
        for (dx, dy) in ((0, -91), (0, -90), (0, -89), (1, -88), (2, -88), (3, -89)):
            p.p(x + dx, dy, "#2a2a32")
        p.rect(x - 1, -93, x + 1, -92, "#a85a24")
    p.rect(24, -92, 25, -40, "#2a2a32")                                 # down the end upright
    p.outline()
    c.over(p)
    return c


def rack_thermite(n):
    c = rack_canvas(n)
    s = c.layer()
    SL = ["#3a302c", "#5a4c46", "#7a6a62", "#9a8a80"]
    random.seed(21 + n)
    L = tank_cx(n - 1) - 19
    joints = [(L + 2, -34), (L + 2, -4)] + [(tank_cx(i) + 17, -34) for i in range(n)] + [(tank_cx(i) + 17, -4) for i in range(n)]
    for (cx, cy) in joints:
        if random.random() < 0.7:
            r = random.uniform(2.0, 3.4)
            for yy in range(int(cy - r - 1), int(cy + r + 2)):
                for xx in range(int(cx - r - 1), int(cx + r + 2)):
                    d = math.hypot(xx + 0.5 - cx, yy + 0.5 - cy) + random.uniform(-0.5, 0.5)
                    if d <= r:
                        v = 0.45 + 0.4 * ((cx - xx) + (cy - yy)) / (2 * r)
                        s.p(xx, yy, ramp(max(0.0, min(0.999, v)), SL))
    s.outline()
    c.over(s)
    d = c.layer()
    for (x, y0, l) in ((L + 9, -32, 6), (tank_cx(0) - 8, -32, 9)):
        drip(d, x, y0, l, ("#7a2a10", "#ff8a1a", "#ffe08a"), 1)
    d.outline("#2a1410")
    c.over(d)
    return c


def rack_napalm(n):
    c = rack_canvas(n)
    p = c.layer()
    OD = ["#2e3620", "#3e4a28", "#5a6a3a", "#6e7e48"]
    pipe(p, [(22, -2), (22, -100)], OD, 3)                              # a riser at the hose end...
    for y in (-30, -60, -90):
        p.rect(20, y, 24, y + 2, "#8a9a6a")                             # ...clamped
        p.p(22, y + 1, "#2e3620")
    p.outline()
    c.over(p)
    random.seed(9 + n)                                                  # mud and moss on the base rail
    L = tank_cx(n - 1) - 19
    for _ in range(14 * n):
        x, y = random.randint(L + 1, 18), random.randint(-6, -1)
        c.p(x, y, random.choice(["#4a3218", "#6a4a2a", "#4a5a24", "#3a4a1c"]))
    return c


def rack_lard(n):
    c = rack_canvas(n)
    p = c.layer()
    for i in range(n):                                                  # butcher's S-hooks off the middle rail
        for dx in (-9, 5):
            x = tank_cx(i) + dx
            pts = [(x, -33), (x - 1, -32), (x - 1, -30), (x, -29), (x + 1, -28), (x + 1, -26), (x, -25), (x - 1, -25), (x - 2, -26)]
            for (px_, py) in pts:
                p.p(px_, py, "#2a2a2e")
            p.p(x + 1, -27, "#5a5a62")
    pipe(p, [(23, -2), (23, -96)], ["#3a1e10", "#6a3a20", "#a8603a", "#c87a4a"], 3)    # a copper riser
    p.outline()
    c.over(p)
    for x in range(tank_cx(n - 1) - 18, 19):                            # twine round the middle rail
        if x % 7 in (0, 1):
            c.p(x, -35 + (x % 7), "#a8885a")
    return c


RACKS = {"fuel_rad": rack_rad, "fuel_fryer": rack_fryer, "fuel_hooch": rack_hooch, "fuel_ion": rack_ion,
         "fuel_thermite": rack_thermite, "fuel_napalm": rack_napalm, "fuel_lard": rack_lard}


# ------------------------------------------------------------------ out
def short(fid):
    return fid.replace("fuel_", "")


def build():
    os.makedirs(OUT_DIR, exist_ok=True)
    entries = []
    def save(sid, c):
        c.im.save(os.path.join(OUT_DIR, sid + ".png"))
        entries.append('\t"%s": {"path": "res://assets/sprites/rig/style/%s.png", "size": Vector2(%d, %d), "scale": 1.0, "origin": Vector2(%g, %g)},'
                       % (sid, sid, c.w, c.h, c.ax, c.ay))
    for fid in FUELS:
        f = short(fid)
        t = TANKS[fid]()
        # the tank sprite's own origin is 18, 103: put the canvas anchor there
        t.ax, t.ay = t.ax + 18, t.ay + 103
        save("rig_style_tank_" + f, t)
        s = SHROUDS[fid]()
        s.ax, s.ay = s.ax - 57, s.ay + 11                               # the shroud's origin (-57, 11)
        save("rig_style_shroud_" + f, s)
        b = BODIES[fid]()
        b.ax, b.ay = b.ax + 9, b.ay + 11                                 # the body's origin (9, 11)
        save("rig_style_body_" + f, b)
        save("rig_style_pilot_" + f, pilot(fid))
        for n in (1, 2, 3, 4):
            save("rig_style_rack_%s_%d" % (f, n), RACKS[fid](n))
    src = ("extends RefCounted\n"
           "## GENERATED by tools/art_v4/fuel_styles.py (v0.9.4): the rig's fuel styles, full-colour details drawn\n"
           "## over the parts (GunRig). Don't edit by hand: change the script and run it again.\n\n"
           "const SPRITES := {\n" + "\n".join(entries) + "\n}\n")
    with open(DATA, "w") as fh:
        fh.write(src)
    print("fuel styles: %d sprites -> %s, %s" % (len(entries), os.path.relpath(OUT_DIR, ROOT), os.path.relpath(DATA, ROOT)))


if __name__ == "__main__":
    build()
