#!/usr/bin/env python3
"""v0.8.5: the flamethrower rig's parts, drawn as SVG and pixelated.
v0.8.7: the MEAT truck. The pig fights from the truck's roof; his tanks stand in a rack on the roof
behind him (tank 1 next to him, the rest to the left) and the gun follows the one he holds in
Brian's Midjourney image (tools/art_v4/ref/meat_truck_mj.png), the baseline style for every part:
a dark receiver with a pistol grip, a long dark barrel, a chunky rust-red sleeve at the muzzle.
The tanks are tall propane-style cylinders with a valve guard on top. One style for everything.

Brian's layout sheet (three layout studies, shared attachment points):
  1 fuel line   from the filter under the pack to the pump
  2 nozzle      the barrel forward, the nozzle's mouth at its end
  3 chassis     the backpack frame; the tanks are fixed in it
  4 pump        above the grip, at the back of the gun
  5 igniter     a pipe under the barrel to a pilot flame below the mouth
  6 filter      below the chassis
  7 shroud      the cover over the barrel (the grip is the gun's body)
  8 tank mod    a band across each tank

Every part is drawn in four greys (shadow, base, light, highlight) plus a dark outline and
a few coloured accents (glass, flames). In the game a shader maps the greys onto a ramp:
the part's tier colour, the fuel's colour for a tank (shaders/rig/rig_recolor.gdshader).
Colours other than the greys pass through untouched, so accents keep their colour.

Pipeline: each part is an SVG at 1 unit = 1 game pixel -> rsvg-convert -> alpha cut at 50%,
greys snapped to the four levels -> a 1 px outline around the shape -> PNG.
The same SVGs, drawn big with smooth shading, make the reference sheet (for a style pass,
e.g. Midjourney, whose look then feeds back into these shapes).

  python3 tools/art_v4/rig_parts.py              # the game's PNGs + data/rig_art.gd
  python3 tools/art_v4/rig_parts.py --sheet out.png   # the reference sheet
  python3 tools/art_v4/rig_parts.py --assembled dir   # the rig with 1-4 tanks, for image prompts
"""
import io, json, os, subprocess, sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT_DIR = os.path.join(ROOT, "assets", "sprites", "rig")
DATA = os.path.join(ROOT, "data", "rig_art.gd")
SHEET_TANK_REF = os.path.join(ROOT, "tools", "art_v4", "ref", "pig_sheet_mj.png")

# the four greys and the outline (the shader keys on these)
SH, BA, LI, HI = 77, 128, 179, 230
GREYS = [SH, BA, LI, HI]
OUTLINE = (26, 16, 18, 255)
def g(v):
    return "#%02x%02x%02x" % (v, v, v)

# accents that keep their colour (not greys): rust, the sleeve's red, drips
RUST = "#8e3b20"
RUST_HI = "#b8552c"
DRIP = "#5a3a2e"
GLASS = "#e8d27a"

# ------------------------------------------------------------------ SVG helpers
DEFS = """<defs>
 <linearGradient id="vcyl" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="{LI}"/><stop offset="0.22" stop-color="{LI}"/><stop offset="0.22" stop-color="{HI}"/>
  <stop offset="0.38" stop-color="{HI}"/><stop offset="0.38" stop-color="{LI}"/><stop offset="0.55" stop-color="{LI}"/>
  <stop offset="0.55" stop-color="{BA}"/><stop offset="0.8" stop-color="{BA}"/><stop offset="0.8" stop-color="{SH}"/><stop offset="1" stop-color="{SH}"/>
 </linearGradient>
 <linearGradient id="hcyl" x1="0" y1="0" x2="1" y2="0">
  <stop offset="0" stop-color="{BA}"/><stop offset="0.14" stop-color="{BA}"/><stop offset="0.14" stop-color="{LI}"/>
  <stop offset="0.26" stop-color="{LI}"/><stop offset="0.26" stop-color="{HI}"/><stop offset="0.4" stop-color="{HI}"/>
  <stop offset="0.4" stop-color="{LI}"/><stop offset="0.58" stop-color="{LI}"/><stop offset="0.58" stop-color="{BA}"/>
  <stop offset="0.84" stop-color="{BA}"/><stop offset="0.84" stop-color="{SH}"/><stop offset="1" stop-color="{SH}"/>
 </linearGradient>
 <linearGradient id="panel" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="{LI}"/><stop offset="0.18" stop-color="{LI}"/><stop offset="0.18" stop-color="{BA}"/>
  <stop offset="0.82" stop-color="{BA}"/><stop offset="0.82" stop-color="{SH}"/><stop offset="1" stop-color="{SH}"/>
 </linearGradient>
 <linearGradient id="panelh" x1="0" y1="0" x2="1" y2="0">
  <stop offset="0" stop-color="{LI}"/><stop offset="0.16" stop-color="{LI}"/><stop offset="0.16" stop-color="{BA}"/>
  <stop offset="0.84" stop-color="{BA}"/><stop offset="0.84" stop-color="{SH}"/><stop offset="1" stop-color="{SH}"/>
 </linearGradient>
</defs>""".format(SH=g(SH), BA=g(BA), LI=g(LI), HI=g(HI))


def rect(x, y, w, h, fill, rx=0, extra=""):
    return '<rect x="%g" y="%g" width="%g" height="%g" rx="%g" fill="%s" %s/>' % (x, y, w, h, rx, fill, extra)


def poly(pts, fill, extra=""):
    return '<polygon points="%s" fill="%s" %s/>' % (" ".join("%g,%g" % p for p in pts), fill, extra)


def path(d, fill="none", stroke=None, sw=1, extra=""):
    s = '<path d="%s" fill="%s"' % (d, fill)
    if stroke:
        s += ' stroke="%s" stroke-width="%g" stroke-linecap="round" stroke-linejoin="round"' % (stroke, sw)
    return s + " %s/>" % extra


def line(x1, y1, x2, y2, col, w=1):
    return '<line x1="%g" y1="%g" x2="%g" y2="%g" stroke="%s" stroke-width="%g"/>' % (x1, y1, x2, y2, col, w)


def circle(cx, cy, r, fill, extra=""):
    return '<circle cx="%g" cy="%g" r="%g" fill="%s" %s/>' % (cx, cy, r, fill, extra)


class Part:
    """One sprite: SVG body in local units, its canvas, origin and named points."""
    def __init__(self, pid, w, h, origin, body, points=None, group=""):
        self.id, self.w, self.h, self.origin, self.body = pid, w, h, origin, body
        self.points = points or {}
        self.group = group

    def svg(self, scale=1.0, bg=None, stroke=0.0):
        w, h = self.w * scale, self.h * scale
        b = self.body
        if stroke > 0:
            # the reference sheet: an outline drawn as a stroke under each shape
            b = '<g stroke="#1a1012" stroke-width="%g" stroke-linejoin="round" paint-order="stroke">%s</g>' % (stroke, b)
        bgr = rect(0, 0, self.w, self.h, bg) if bg else ""
        return ('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %g %g" shape-rendering="%s">%s%s%s</svg>'
                % (round(w), round(h), self.w, self.h, "crispEdges" if scale == 1.0 else "geometricPrecision", DEFS, bgr, b))


def render(svg):
    p = subprocess.run(["rsvg-convert", "--format=png"], input=svg.encode(), capture_output=True, check=True)
    return Image.open(io.BytesIO(p.stdout)).convert("RGBA")


def pixelate(img):
    """Alpha cut at 50%, greys snapped to the four levels, accents kept, a 1 px outline around."""
    w, h = img.size
    src = img.load()
    out = Image.new("RGBA", (w + 2, h + 2), (0, 0, 0, 0))
    px = out.load()
    for y in range(h):
        for x in range(w):
            r, gg, b, a = src[x, y]
            if a < 128:
                continue
            if max(abs(r - gg), abs(gg - b), abs(r - b)) <= 12:
                v = min(GREYS, key=lambda q: abs(q - (r + gg + b) / 3.0))
                px[x + 1, y + 1] = (v, v, v, 255)
            elif r < 60 and gg < 60 and b < 60:
                px[x + 1, y + 1] = OUTLINE
            else:
                px[x + 1, y + 1] = (r, gg, b, 255)
    solid = [[px[x, y][3] > 0 for x in range(w + 2)] for y in range(h + 2)]
    for y in range(h + 2):
        for x in range(w + 2):
            if solid[y][x]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w + 2 and 0 <= ny < h + 2 and solid[ny][nx]:
                    px[x, y] = OUTLINE
                    break
    return out


# ------------------------------------------------------------------ the tanks on the roof
# Rig space: the pig's feet (the truck's deck) are 0,0; +x forward, +y down. Tank 1 stands just
# behind him, each next tank TW + GAP further left. Their bottoms sit on the roof (y 0).
TW, TH, CAP = 30, 92, 10
GAP = 4
TANK_X0 = -62.0                     # tank 1's centre
def tank_x(i):
    return TANK_X0 - i * (TW + GAP)


def tank():
    """A tall propane-style cylinder: domed shoulders, a band under them, a valve guard on top,
    drips down the side. Recoloured by its fuel."""
    w, h = TW, TH + CAP
    b = []
    b.append(rect(TW / 2 - 7, 0, 14, 4, g(SH), rx=1))                       # the guard's ring
    b.append(rect(TW / 2 - 7, 0, 3, CAP, g(BA)) + rect(TW / 2 + 4, 0, 3, CAP, g(BA)))
    b.append(rect(TW / 2 - 4, 3, 8, CAP - 2, g(SH)))                        # the valve
    b.append(rect(0, CAP, TW, TH, "url(#hcyl)", rx=10))
    b.append(rect(1, CAP + 16, TW - 2, 3, g(SH)) + rect(1, CAP + 19, TW - 2, 1, g(HI)))   # the shoulder band
    b.append(rect(1, CAP + TH - 12, TW - 2, 2, g(SH)))                      # the foot ring
    for x, y0, l in ((7, 34, 14), (12, 46, 9), (20, 30, 20), (24, 52, 7)):
        b.append(rect(x, CAP + y0, 1.6, l, DRIP))                           # drips
    b.append(rect(TW * 0.62 - 1.5, CAP + 28, 3, 34, GLASS, rx=1.5))         # the sight glass
    return Part("rig_tank", w, h, [w / 2, h], "".join(b), {}, "tank")


def tank_mod():
    """A strap round the tank with a buckle (a tank with a tank mod)."""
    w, h = TW + 4, 8
    body = rect(0, 0, w, h, "url(#vcyl)", rx=1) + rect(w / 2 - 3, 1, 6, 6, g(SH)) + rect(w / 2 - 2, 2, 4, 4, g(HI))
    return Part("rig_mod", w, h, [w / 2, h + TH * 0.5], body, {}, "mod")


def rack(n):
    """The rack the tanks stand in (the chassis slot): a base rail on the roof, a rail across them a
    third of the way up, uprights between them, rust on the joints. In front of the tanks."""
    left = tank_x(n - 1) - TW / 2 - 4
    right = tank_x(0) + TW / 2 + 4
    w, h = right - left, 44
    ox, oy = tank_x(0) - left, h                       # tank 1's bottom centre in the canvas
    b = [rect(0, h - 6, w, 6, "url(#panel)"), rect(0, h - 36, w, 4, "url(#panel)")]
    for i in range(n + 1):
        x = (tank_x(i) + TW / 2 + GAP / 2 if i < n else tank_x(n - 1) - TW / 2 - 2) - left
        x = min(max(x, 0), w - 4)
        b.append(rect(x - 2, h - 38, 4, 36, "url(#panelh)"))
        b.append(rect(x - 1, h - 33, 2, 2, RUST_HI) + rect(x - 1, h - 6, 2, 2, RUST))
    pts = {"bay_%d" % i: [tank_x(i) - left, h] for i in range(n)}
    pts["filter"] = [w - 16, h]                        # the filter stands on the rack's foot, at its right end
    return Part("rig_chassis_%d" % n, w, h, [ox, oy], "".join(b), pts, "chassis")


FILTERS = ["sock", "charcoal", "centrifuge"]


def filt(kind):
    """An upright canister on the roof at the rack's end; the fuel line leaves its side, toward the gun."""
    w, ch = 12, 22
    b = [rect(-1, 0, w + 2, 3, "url(#hcyl)", rx=1), rect(0, 2, w, ch - 2, "url(#hcyl)", rx=2)]
    if kind == "sock":
        for k in range(7, ch - 2, 3):
            b.append(rect(1, k, w - 2, 1, g(SH)))
    elif kind == "charcoal":
        for k in (3, 6, 9):
            b.append(rect(k - 0.5, 6, 1.4, ch - 9, g(SH)))
    else:
        b.append(circle(w / 2, ch * 0.55, 4, g(SH)) + circle(w / 2, ch * 0.55, 2.6, g(LI)) + circle(w / 2, ch * 0.55, 1, GLASS))
    b.append(rect(w - 1, 6, 3, 4, g(SH)))                                   # the outlet
    return Part("rig_filter_%s" % kind, w + 2, ch, [0, ch], "".join(b), {"out": [w + 2, 8]}, "filter")


# ------------------------------------------------------------------ the gun
# Gun space: the arm's "gun" point (the cuff) is 0,0; +x forward, +y down. The receiver runs forward
# from just behind the cuff with the grip under it, the barrel from the receiver to the nozzle's
# mount at NOZ_X (the arm's "nozzle" point), the sleeve over the barrel's last stretch, the mouth past it.
NOZ_X, NOZ_Y = 84.0, -1.0       # v0.8.7: the muzzle where it always was (the gun turns about his hands now)
GUN = {"barrel": 6, "pump_w": 20, "pump_h": 9, "sleeve": 12, "sleeve_len": 22}
PUMP_X = 2.0                       # the receiver's front block (the pump) starts here
IGN_X = NOZ_X + 19                 # the igniter's pilot: past the longest mouth (16)


def body():
    """The receiver and the pistol grip (always there)."""
    w, h = 34, 30
    ox, oy = 8, 10                                     # gun 0,0 in this canvas
    b = [rect(ox - 8, oy - 5, 30, 9, "url(#panel)", rx=1)]                  # the receiver
    b.append(rect(ox - 6, oy - 6, 26, 1.5, g(HI)))                          # its top edge
    b.append(poly([(ox + 1, oy + 4), (ox + 9, oy + 4), (ox + 6, oy + 19), (ox - 2, oy + 19)], "url(#panelh)"))   # the grip
    b.append(rect(ox - 2, oy + 17, 8, 3, g(SH), rx=1))
    b.append(path("M%g,%g q4,1 4,6 h-3" % (ox + 9, oy + 5), stroke=g(SH), sw=1.2))       # the trigger guard
    b.append(rect(ox + 14, oy - 2, 3, 2, RUST_HI))                          # a rust fleck
    return Part("rig_body", w, h, [ox, oy], "".join(b), {"hose_in": [ox + 3, oy + 18]}, "body")


PUMPS = ["hand", "bilge", "turbo"]


def pump(kind):
    """The pump on the receiver's front, under the barrel's root; the fuel line comes in under it."""
    s = GUN
    pw, ph = s["pump_w"], s["pump_h"]
    w, h = pw + 4, ph + 10
    ox, oy = 2 - PUMP_X - 10, 2                        # gun 0,0 in this canvas
    x0, y0 = 2, 2 + 1
    b = [rect(x0, y0, pw, ph, "url(#vcyl)", rx=3)]
    if kind == "hand":                                 # a slide with a knob
        b.append(rect(x0 + 4, y0 + ph - 1, pw - 8, 3, g(BA), rx=1) + rect(x0 + pw - 6, y0 + ph + 1, 4, 4, g(SH), rx=1))
    elif kind == "bilge":                              # ribs
        for k in range(int(x0 + 3), int(x0 + pw - 2), 3):
            b.append(rect(k, y0 + 1, 1.2, ph - 2, g(SH)))
    else:                                              # a fan housing
        cx, cy = x0 + pw * 0.5, y0 + ph / 2
        b.append(circle(cx, cy, ph * 0.45, g(SH)) + circle(cx, cy, ph * 0.3, g(LI)) + circle(cx, cy, 1.2, GLASS))
    return Part("rig_pump_%s" % kind, w, h, [ox, oy], "".join(b), {"hose_in": [x0 + 2, y0 + ph]}, "pump")


SHROUDS = ["tape", "radiator", "cryo"]


def shroud(kind):
    """The sleeve over the barrel's last stretch: chunky, rust-red bands at its ends."""
    s = GUN
    sh, sl = s["sleeve"], s["sleeve_len"]
    x0g = NOZ_X - sl - 2
    w, h = sl + 4, sh + 6
    ox, oy = 2 - x0g, 3 + sh / 2 - NOZ_Y               # gun 0,0 in this canvas
    x0, y0 = 2, 3
    b = [rect(x0, y0, sl, sh, "url(#vcyl)", rx=2)]
    b.append(rect(x0, y0, 3, sh, RUST) + rect(x0 + sl - 3, y0, 3, sh, RUST) + rect(x0 + 1, y0 + 1, 1, sh - 2, RUST_HI))
    if kind == "tape":                                 # wraps of tape
        for k in range(int(x0 + 6), int(x0 + sl - 5), 5):
            b.append(rect(k, y0, 2, sh, g(HI)) + rect(k + 2, y0, 1, sh, g(SH)))
    elif kind == "radiator":                           # fins
        for k in range(int(x0 + 5), int(x0 + sl - 4), 2):
            b.append(rect(k, y0 - 2, 1, sh + 4, g(LI)))
    else:                                              # a frosty window and a coolant line
        b.append(rect(x0 + 6, y0 + 3, sl - 12, 3, "#9fe3ff") + rect(x0 + 7, y0 + 4, 4, 1, "#d8f6ff"))
    return Part("rig_shroud_%s" % kind, w, h, [ox, oy], "".join(b), {}, "shroud")


NOZZLES = {"bell": 12, "fan": 10, "blower": 14, "pinhole": 16, "shower": 10}


def nozzle(kind):
    """The barrel from the receiver to the mount, then the mouth. Origin: the mount."""
    bh = GUN["barrel"]
    x_from = PUMP_X + 20                               # the barrel starts in the receiver's front
    L = NOZ_X - x_from
    tip = NOZZLES[kind]
    mh = {"bell": 14, "fan": 18, "blower": 20, "pinhole": 6, "shower": 16}[kind]
    w, h = L + tip + 4, max(mh, bh) + 6
    cy = h / 2
    ox, oy = 2 + L, cy
    b = [rect(2, cy - bh / 2, L + 1, bh, "url(#vcyl)")]
    b.append(rect(2 + 6, cy - bh / 2, 2, bh, g(SH)) + rect(2 + L * 0.45, cy - bh / 2, 2, bh, g(SH)))   # joints
    x = 2 + L
    if kind == "bell":
        b.append(poly([(x, cy - bh / 2 - 1), (x + tip, cy - mh / 2), (x + tip, cy + mh / 2), (x, cy + bh / 2 + 1)], "url(#vcyl)"))
        b.append(rect(x + tip - 2, cy - mh / 2 - 1, 2, mh + 2, RUST))
    elif kind == "fan":
        b.append(poly([(x, cy - bh / 2), (x + tip, cy - mh / 2), (x + tip, cy + mh / 2), (x, cy + bh / 2)], "url(#panelh)"))
        for k in (-4, 0, 4):
            b.append(line(x + 2, cy + k * 0.4, x + tip - 1, cy + k, g(SH)))
    elif kind == "blower":
        b.append(rect(x, cy - mh / 2, tip, mh, "url(#vcyl)", rx=4))
        b.append(circle(x + tip * 0.55, cy, mh * 0.32, g(SH)) + circle(x + tip * 0.55, cy, mh * 0.18, g(LI)))
    elif kind == "pinhole":
        b.append(poly([(x, cy - bh / 2 - 1), (x + tip, cy - mh / 2), (x + tip, cy + mh / 2), (x, cy + bh / 2 + 1)], "url(#vcyl)"))
        b.append(rect(x + tip - 3, cy - mh / 2, 3, mh, RUST))
    else:
        b.append(rect(x, cy - bh / 2 - 1, 4, bh + 2, g(BA)))
        b.append(rect(x + 3, cy - mh / 2, tip - 3, mh, "url(#panelh)", rx=2))
        for k in range(-int(mh / 2) + 3, int(mh / 2) - 1, 3):
            b.append(rect(x + tip - 2, cy + k, 1.5, 1.5, g(SH)))
    return Part("rig_nozzle_%s" % kind, w, h, [ox, oy], "".join(b), {"tip": [x + tip, cy]}, "nozzle")


IGNITERS = ["spark", "flare", "arc"]


def igniter(kind):
    """A rod from under the receiver's front along under the barrel, past the mouth, up to a pilot
    just ahead of it (under the stream)."""
    bh = GUN["barrel"]
    pw = {"spark": 2.0, "flare": 3.0, "arc": 2.0}[kind]
    x0 = PUMP_X + 18
    x1 = IGN_X
    drop = bh / 2 + 7
    rise = bh / 2 + 1
    w, h = x1 - x0 + 10, drop + 14
    ox, oy = 3 - x0, 8
    X = lambda gx: gx + ox
    Y = lambda gy: gy + oy
    b = [path("M%g,%g V%g H%g V%g" % (X(x0), Y(bh / 2), Y(drop), X(x1), Y(rise + 2)), stroke=g(BA), sw=pw)]
    b.append(path("M%g,%g H%g" % (X(x0 + 1), Y(drop - pw * 0.4), X(x1 - 1)), stroke=g(LI), sw=max(1.0, pw * 0.35)))
    b.append(rect(X(x0 + 12), Y(drop) - 2, 3, 4, g(SH)) + rect(X(NOZ_X - 30), Y(drop) - 2, 3, 4, g(SH)))
    tipx, tipy = X(x1), Y(rise)
    if kind == "spark":
        b.append(circle(tipx, tipy, 1.6, "#ffd36a"))
    elif kind == "flare":
        b.append(path("M%g,%g q-2,-4 0,-7 q2,3 0,7 z" % (tipx, tipy + 1), "#ff8a2a") + circle(tipx, tipy - 1, 1.2, "#ffe08a"))
    else:
        b.append(path("M%g,%g V%g" % (tipx - 3, Y(drop), tipy), stroke=g(BA), sw=1.6))
        b.append(path("M%g,%g l1.5,-1 l1,1.5 l1.5,-1" % (tipx - 3, tipy - 1), stroke="#8fe8ff", sw=1))
    return Part("rig_igniter_%s" % kind, w, h, [ox, oy], "".join(b), {"pilot": [tipx, tipy]}, "igniter")


def all_parts():
    out = [rack(n) for n in (1, 2, 3, 4)]
    out += [tank(), tank_mod(), body()]
    out += [filt(k) for k in FILTERS]
    out += [pump(k) for k in PUMPS]
    out += [shroud(k) for k in SHROUDS]
    out += [nozzle(k) for k in NOZZLES]
    out += [igniter(k) for k in IGNITERS]
    return out


def _v(p):
    return "Vector2(%g, %g)" % (p[0], p[1])


def build_game():
    """The PNGs, and data/rig_art.gd: their manifest entries (Art looks there for rig_ ids)."""
    os.makedirs(OUT_DIR, exist_ok=True)
    lines = []
    for p in all_parts():
        if p.id == "rig_tank" and os.path.exists(SHEET_TANK_REF):
            # v0.8.7: the tank comes from Brian's sheet (tools/art_v4/sheet_cut.py writes its PNG)
            lines.append('\t"rig_tank": {"path": "res://assets/sprites/rig/rig_tank.png", "size": Vector2(36, 104), "scale": 1.0, '
                         '"origin": Vector2(18, 103), "points": {"valve": Vector2(24, 9)}},')
            continue
        img = pixelate(render(p.svg()))
        img.save(os.path.join(OUT_DIR, p.id + ".png"))
        # +1: the outline pass grew the canvas by a pixel on each side
        pts = ", ".join('"%s": %s' % (k, _v((v[0] + 1, v[1] + 1))) for k, v in sorted(p.points.items()))
        lines.append('\t"%s": {"path": "res://assets/sprites/rig/%s.png", "size": Vector2(%d, %d), "scale": 1.0, "origin": %s, "points": {%s}},'
                     % (p.id, p.id, img.width, img.height, _v((p.origin[0] + 1, p.origin[1] + 1)), pts))
    src = ("extends RefCounted\n"
           "## GENERATED by tools/art_v4/rig_parts.py (v0.8.7): the flamethrower rig's parts, drawn in greys that\n"
           "## shaders/rig/rig_recolor.gdshader maps onto a colour ramp. Don't edit by hand: change the\n"
           "## script and run it again. Art.def() looks here for every \"rig_\" id.\n\n"
           "const SPRITES := {\n" + "\n".join(lines) + "\n}\n")
    with open(DATA, "w") as f:
        f.write(src)
    print("rig parts: %d sprites -> %s, %s" % (len(lines), os.path.relpath(OUT_DIR, ROOT), os.path.relpath(DATA, ROOT)))


# ------------------------------------------------------------------ the reference sheet
def _fonts():
    try:
        return (ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 26),
                ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 18))
    except OSError:
        return ImageFont.load_default(), ImageFont.load_default()


def build_sheet(out, scale=6):
    """Every part, big, grouped by module."""
    parts = all_parts()
    groups = [("chassis", "3 TANK RACK (1-4 tanks; the chassis slot)"), ("tank", "TANK (fuel colour)"), ("mod", "8 TANK MODIFICATION"),
              ("filter", "6 FILTER (sock / charcoal / centrifuge)"), ("body", "RECEIVER AND GRIP"), ("pump", "4 PUMP (hand / bilge / turbo)"),
              ("shroud", "7 SLEEVE (tape / radiator / cryo)"), ("nozzle", "2 NOZZLE (bell / fan / blower / pinhole / shower)"),
              ("igniter", "5 IGNITER (spark / flare / arc)")]
    font, small = _fonts()
    W = 2400
    y = 90
    layout = []
    for gid, title in groups:
        imgs = [(p.id, render(p.svg(scale, stroke=1.0))) for p in parts if p.group == gid]
        layout.append((title, None, 40, y))
        y += 44
        x, rowh = 40, 0
        for pid, im in imgs:
            if x + im.width > W - 40:
                x, y, rowh = 40, y + rowh + 16, 0
            layout.append((pid, im, x, y))
            x += im.width + 30
            rowh = max(rowh, im.height + 24)
        y += rowh + 30
    sheet = Image.new("RGBA", (W, y + 20), (244, 242, 236, 255))
    d = ImageDraw.Draw(sheet)
    d.text((40, 30), "MALEVOLENT MEAT MASTER: FLAMETHROWER PARTS (v0.8.7 base designs, greyscale; the game recolours them)", fill=(36, 44, 60), font=font)
    for pid, im, x, yy in layout:
        if im is None:
            d.text((x, yy), pid, fill=(36, 44, 60), font=font)
        else:
            sheet.alpha_composite(im, (x, yy))
            d.text((x, yy + im.height + 2), pid.replace("rig_", ""), fill=(90, 96, 110), font=small)
    sheet.convert("RGB").save(out)
    print("sheet ->", out)


def build_assembled(out_dir, scale=8):
    os.makedirs(out_dir, exist_ok=True)
    for n in (1, 2, 3, 4):
        im = assembled(n, scale)
        bg = Image.new("RGBA", (im.width + 80, im.height + 80), (236, 234, 228, 255))
        bg.alpha_composite(im, (40, 40))
        fn = os.path.join(out_dir, "rig_%dtank%s.png" % (n, "" if n == 1 else "s"))
        bg.convert("RGB").save(fn)
        print("assembled ->", fn)


def assembled(n, scale=4):
    """The tanks in their rack and the gun on their own (no pig), as the game puts them together."""
    W, H = 300, 140
    b = []
    def place(p, x, y):
        b.append('<g transform="translate(%g,%g)">%s</g>' % (x - p.origin[0], y - p.origin[1], p.body))
    fx, fy = 190, 120                                   # the pig's feet
    rk = rack(n)
    for i in range(n):
        place(tank(), fx + tank_x(i), fy)
        place(tank_mod(), fx + tank_x(i), fy)
    place(rk, fx + tank_x(0), fy)
    fl = filt("sock")
    fpx = fx + tank_x(0) - rk.origin[0] + rk.points["filter"][0]
    place(fl, fpx, fy)
    gx, gy = fx + 10, fy - 60
    place(igniter("flare"), gx, gy)
    place(nozzle("bell"), gx + NOZ_X, gy + NOZ_Y)
    place(body(), gx, gy)
    place(shroud("tape"), gx, gy)
    place(pump("hand"), gx, gy)
    part = Part("asm_%d" % n, W, H, [0, 0], "".join(b))
    return render(part.svg(scale, stroke=1.0))


if __name__ == "__main__":
    if "--sheet" in sys.argv:
        build_sheet(sys.argv[sys.argv.index("--sheet") + 1])
    elif "--assembled" in sys.argv:
        build_assembled(sys.argv[sys.argv.index("--assembled") + 1])
    else:
        build_game()
