"""Tiny pixel-art toolkit used to generate the placeholder sprites.

Everything is drawn at native (1x) pixel resolution with no anti-aliasing.
The game scales sprites up with nearest-neighbour filtering.
"""
from PIL import Image, ImageDraw
import numpy as np
import random

# ---------------------------------------------------------------------------
# Palette: dusty post-apocalypse earth tones + sick mutant colours + fire
# ---------------------------------------------------------------------------
PAL = {
    "ol": "#1a1012",       # outline
    "ol2": "#2c1a1c",      # soft inner line
    # pig skin
    "pk0": "#6e3440", "pk1": "#9c5058", "pk2": "#c97b7b", "pk3": "#e8a596", "pk4": "#f6c9b4",
    # leather
    "le0": "#2e1d15", "le1": "#432c1f", "le2": "#6b4a32", "le3": "#8d6745",
    # metal
    "me0": "#2f333a", "me1": "#4a5059", "me2": "#7d8590", "me3": "#b5bcc4", "me4": "#e3e7ea",
    # rust
    "ru0": "#4a2016", "ru1": "#7a3520", "ru2": "#9a4f2a", "ru3": "#c06a35", "ru4": "#e0904a",
    # brass
    "br0": "#5e4318", "br1": "#8f6a24", "br2": "#c79a3a", "br3": "#ecd178",
    # khaki cloth
    "kh0": "#3a3528", "kh1": "#57503b", "kh2": "#7a7052", "kh3": "#a09470",
    # mutant green skin
    "mg0": "#2a3a1e", "mg1": "#4b6630", "mg2": "#7a9a4a", "mg3": "#a7c46a", "mg4": "#d3e59a",
    # sick yellow
    "sy0": "#5a5320", "sy1": "#8a8236", "sy2": "#c9c05a", "sy3": "#ece08a",
    # tumor flesh
    "tf0": "#4a1a33", "tf1": "#7a2f52", "tf2": "#b5577a", "tf3": "#e08aa5", "tf4": "#f7c0cf",
    # bruise purple / grey skin
    "gp0": "#2a2233", "gp1": "#463a52", "gp2": "#6a5c78", "gp3": "#9486a0",
    # glow
    "tx1": "#4fbf2a", "tx2": "#9cff4f", "tx3": "#e4ffb0",
    "cy1": "#1e8fae", "cy2": "#4fe0ff", "cy3": "#c4f6ff",
    # blood / gore
    "bl0": "#3d0d10", "bl1": "#6e1418", "bl2": "#a3231f",
    # bone
    "bo0": "#6e6450", "bo1": "#b3a688", "bo2": "#e6dcc0", "bo3": "#fffaf0",
    # fire
    "fi0": "#8c1a10", "fi1": "#e8431c", "fi2": "#ff8a1f", "fi3": "#ffd23f", "fi4": "#fff6c2",
    # bbq meat
    "mt0": "#3d1a10", "mt1": "#6a2a14", "mt2": "#8a3a1e", "mt3": "#b5552a", "mt4": "#d9803f", "mt5": "#f0b060",
    # wood
    "wd0": "#2e1f14", "wd1": "#4a3220", "wd2": "#6b4a2e", "wd3": "#8f6a42",
    # white / eyes
    "wh": "#f4efe4", "rd": "#ff3a2a", "rd2": "#ff9a6a", "yl": "#ffe24a", "am": "#ffb43b", "am2": "#ffe9a0",
    "bk": "#0c0809",
}


def C(c):
    """Resolve a palette key / hex string / tuple into an RGBA tuple."""
    if c is None:
        return (0, 0, 0, 0)
    if isinstance(c, tuple):
        return c if len(c) == 4 else (*c, 255)
    if c in PAL:
        c = PAL[c]
    c = c.lstrip("#")
    if len(c) == 6:
        return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16), 255)
    return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16), int(c[6:8], 16))


def alpha(c, a):
    r, g, b, _ = C(c)
    return (r, g, b, int(a))


class Spr:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    # --- primitives (all coordinates inclusive) ---
    def px(self, x, y, c):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < self.w and 0 <= y < self.h:
            self.im.putpixel((x, y), C(c))

    def pxs(self, pts, c):
        for x, y in pts:
            self.px(x, y, c)

    def rect(self, x0, y0, x1, y1, c):
        self.d.rectangle([min(x0, x1), min(y0, y1), max(x0, x1), max(y0, y1)], fill=C(c))

    def ell(self, x0, y0, x1, y1, c):
        self.d.ellipse([min(x0, x1), min(y0, y1), max(x0, x1), max(y0, y1)], fill=C(c))

    def circ(self, cx, cy, r, c):
        self.ell(cx - r, cy - r, cx + r, cy + r, c)

    def poly(self, pts, c):
        self.d.polygon([(int(round(x)), int(round(y))) for x, y in pts], fill=C(c))

    def line(self, pts, c, w=1):
        pts = [(int(round(x)), int(round(y))) for x, y in pts]
        if w == 1:
            for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                for x, y in bresenham(x0, y0, x1, y1):
                    self.px(x, y, c)
        else:
            self.d.line(pts, fill=C(c), width=w)

    def get(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.im.getpixel((x, y))
        return (0, 0, 0, 0)

    def opaque(self, x, y):
        return self.get(x, y)[3] > 0

    # --- post-processing ---
    def outline(self, c="ol", diag=False, only_bottom_heavy=False):
        a = np.array(self.im)
        m = a[..., 3] > 0
        p = np.pad(m, 1)
        nb = p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
        if diag:
            nb |= p[:-2, :-2] | p[:-2, 2:] | p[2:, :-2] | p[2:, 2:]
        edge = nb & ~m
        a[edge] = C(c)
        self.im = Image.fromarray(a)
        self.d = ImageDraw.Draw(self.im)

    def recolor(self, src, dst):
        a = np.array(self.im)
        s = np.array(C(src))
        mask = np.all(a == s, axis=-1)
        a[mask] = C(dst)
        self.im = Image.fromarray(a)
        self.d = ImageDraw.Draw(self.im)

    def paste(self, other, x, y):
        img = other.im if isinstance(other, Spr) else other
        self.im.alpha_composite(img, (int(x), int(y)))
        self.d = ImageDraw.Draw(self.im)

    def flipped(self):
        s = Spr(self.w, self.h)
        s.im = self.im.transpose(Image.FLIP_LEFT_RIGHT)
        s.d = ImageDraw.Draw(s.im)
        return s

    def shade_edges(self, base, light=None, dark=None):
        """Directional shading for one flat colour region: highlight pixels
        whose upper neighbour is empty, darken pixels whose lower/right
        neighbour is empty (silhouette only)."""
        a = np.array(self.im)
        bc = np.array(C(base))
        reg = np.all(a == bc, axis=-1)
        op = a[..., 3] > 0
        p = np.pad(op, 1)
        up_empty = ~p[:-2, 1:-1]
        down_empty = ~p[2:, 1:-1]
        right_empty = ~p[1:-1, 2:]
        left_empty = ~p[1:-1, :-2]
        if light:
            a[reg & (up_empty | left_empty)] = C(light)
        if dark:
            a[reg & (down_empty | right_empty) & ~(up_empty | left_empty)] = C(dark)
        self.im = Image.fromarray(a)
        self.d = ImageDraw.Draw(self.im)

    def save(self, path, scale=1):
        img = self.im
        if scale != 1:
            img = img.resize((self.w * scale, self.h * scale), Image.NEAREST)
        img.save(path)


def bresenham(x0, y0, x1, y1):
    pts = []
    dx, dy = abs(x1 - x0), -abs(y1 - y0)
    sx = 1 if x0 < x1 else -1
    sy = 1 if y0 < y1 else -1
    err = dx + dy
    while True:
        pts.append((x0, y0))
        if x0 == x1 and y0 == y1:
            break
        e2 = 2 * err
        if e2 >= dy:
            err += dy
            x0 += sx
        if e2 <= dx:
            err += dx
            y0 += sy
    return pts


def blob(s, x0, y0, x1, y1, dark, base, light=None, hi=None):
    """3-tone shaded ellipse: dark body, base offset up-left, light spot."""
    s.ell(x0, y0, x1, y1, dark)
    w, h = x1 - x0, y1 - y0
    s.ell(x0, y0, x1 - max(1, w // 6), y1 - max(1, h // 5), base)
    if light:
        s.ell(x0 + w // 5, y0 + h // 6, x0 + w // 2, y0 + h // 2.6, light)
    if hi:
        s.px(x0 + w // 4 + 1, y0 + h // 4, hi)


def cylinder_v(s, x0, y0, x1, y1, cols):
    """Vertical cylinder using a list of column colours dark->light->dark."""
    w = x1 - x0 + 1
    n = len(cols)
    for i in range(w):
        t = i / max(1, w - 1)
        c = cols[min(n - 1, int(t * n))]
        s.rect(x0 + i, y0, x0 + i, y1, c)


def cylinder_h(s, x0, y0, x1, y1, rows):
    h = y1 - y0 + 1
    n = len(rows)
    for i in range(h):
        t = i / max(1, h - 1)
        c = rows[min(n - 1, int(t * n))]
        s.rect(x0, y0 + i, x1, y0 + i, c)


def sheet(frames):
    """Lay out equal-size Spr frames horizontally."""
    w, h = frames[0].w, frames[0].h
    out = Spr(w * len(frames), h)
    for i, f in enumerate(frames):
        out.paste(f, i * w, 0)
    return out


def speckle(s, x0, y0, x1, y1, cols, density, seed=0, only_on=None):
    rnd = random.Random(seed)
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if rnd.random() < density:
                if only_on is not None:
                    if s.get(x, y)[:3] != C(only_on)[:3]:
                        continue
                elif not s.opaque(x, y):
                    continue
                s.px(x, y, rnd.choice(cols))


def dither_band(s, y0, y1, x0, x1, c_top, c_bot):
    """Fill rows y0..y1 with a 2-colour ordered dither transition."""
    bayer = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
    h = max(1, y1 - y0)
    for y in range(y0, y1 + 1):
        t = (y - y0) / h
        for x in range(x0, x1 + 1):
            th = (bayer[y % 4][x % 4] + 0.5) / 16
            s.px(x, y, c_bot if t > th else c_top)
