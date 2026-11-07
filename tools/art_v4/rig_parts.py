#!/usr/bin/env python3
"""v0.8.5: the flamethrower rig's parts, drawn as SVG and pixelated. v0.8.6: one house style.

Brian's layout sheet (three layout studies, shared attachment points):
  1 fuel line   from the filter under the pack to the pump
  2 nozzle      the barrel forward, the nozzle's mouth at its end
  3 chassis     the backpack frame; the tanks are fixed in it
  4 pump        above the grip, at the back of the gun
  5 igniter     a pipe under the barrel to a pilot flame below the mouth
  6 filter      below the chassis
  7 shroud      the cover over the barrel (the grip is the gun's body)
  8 tank mod    a band across each tank
v0.8.6 (Brian): the three styles are gone. One neutral house style; the look per fuel comes from
the recolour (and later a per-fuel style layer). The pack is seen from the side: tank 1 sits in
the middle of the back, tank 2 on the wearer's left (the far side: up and away from the body),
tank 3 on the right (the near side: down and toward the body), tank 4 in a second row, in the
middle, behind tank 1. An open pipe frame (the house style's) sits in front of the tanks. The
gun is longer (the nozzle mount 74 px ahead of the cuff, was 62) and the igniter's pilot sits past
the nozzle's mouth.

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
  python3 tools/art_v4/rig_parts.py --assembled dir   # one image per tank count (1-4), for image prompts
"""
import io, json, os, subprocess, sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT_DIR = os.path.join(ROOT, "assets", "sprites", "rig")
DATA = os.path.join(ROOT, "data", "rig_art.gd")

# the four greys and the outline (the shader keys on these)
SH, BA, LI, HI = 77, 128, 179, 230
GREYS = [SH, BA, LI, HI]
OUTLINE = (26, 16, 18, 255)
def g(v):
    return "#%02x%02x%02x" % (v, v, v)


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


# ------------------------------------------------------------------ the pack
# Side view. A tank is a capsule (TW x TH) with a valve neck on top. Tanks sit in depth: tank 1
# (index 0) in the middle of the back, tank 2 on the far side, tank 3 on the near side, tank 4 a
# second row behind tank 1 (away from the body, the left). DEPTH is each index's step into the
# screen (-1 far, +1 near); FAR_STEP is how one step shows (the far side up and away from the body,
# so it peeks out past tank 1 instead of hiding behind the wearer).
TW, TH, NECK = 18, 56, 5
ROW_GAP = 3
FAR_STEP = (-6, -5)
DEPTH = [0, -1, 1, 0]
ROW = [0, 0, 0, 1]
PIPE = 3                                             # the frame's pipe
PAD = 3                                              # frame inside to tanks


def tank_slots(n):
    """Each tank's bottom-centre relative to tank 1's, and its depth, for n tanks."""
    out = []
    for i in range(n):
        d = DEPTH[i]
        x = -FAR_STEP[0] * d - ROW[i] * (TW + ROW_GAP)
        y = -FAR_STEP[1] * d
        out.append((x, y, d))
    return out


def chassis(n):
    """The open pipe frame around the stack (drawn in front of the tanks), its back rail against
    the wearer, a cradle bar under the tanks and the filter's mount."""
    sl = tank_slots(n)
    left = min(x - TW / 2 for x, y, d in sl)
    right = max(x + TW / 2 for x, y, d in sl)
    top = min(y - TH - NECK for x, y, d in sl)
    bot = max(y for x, y, d in sl)
    # frame box in tank-1 space (bottom-centre of tank 1 = 0,0)
    fx0, fx1 = left - PAD - PIPE, right + PAD + PIPE + 2          # +2: the back rail is thicker
    fy0, fy1 = top - PAD - PIPE + 2, bot + PIPE + 1
    w, h = fx1 - fx0, fy1 - fy0
    ox, oy = -fx0, -fy0                                            # tank 1's bottom-centre in the canvas
    b = []
    r = 6
    # the pipe: a rounded rect stroked (dark edge, base, a light line along its upper-left)
    hp = PIPE / 2
    rr = 'x="%g" y="%g" width="%g" height="%g" rx="%g" fill="none"' % (hp, hp, w - PIPE, h - PIPE, r)
    b.append('<rect %s stroke="%s" stroke-width="%g"/>' % (rr, g(SH), PIPE))
    b.append('<rect %s stroke="%s" stroke-width="%g"/>' % (rr, g(BA), PIPE - 1))
    b.append('<rect x="%g" y="%g" width="%g" height="%g" rx="%g" fill="none" stroke="%s" stroke-width="1"/>' % (
        hp - 0.5, hp - 0.5, w - PIPE, h - PIPE, r, g(LI)))
    # the back rail (against the wearer): a thicker post down the right with two strap lugs
    b.append(rect(w - PIPE - 3, 3, PIPE + 3, h - 6, "url(#panelh)", rx=1))
    for ly in (h * 0.22, h * 0.7):
        b.append(rect(w - 3, ly, 3, 5, g(SH)) + rect(w - 2, ly + 1, 1, 3, g(HI)))
    # bolts at the corners of the near side
    for bx, by in ((PIPE + 1, 3), (PIPE + 1, h - 5), (w - PIPE - 5, 3), (w - PIPE - 5, h - 5)):
        b.append(rect(bx, by, 2, 2, g(HI)))
    # the cradle bar under the tanks and the filter's mount below it
    b.append(rect(PIPE, h - PIPE - 3, w - 2 * PIPE - 3, 2, g(SH)))
    fmx = ox - 2
    b.append(rect(fmx - 4, h - 2, 8, 2, g(BA)))
    pts = {"bay_%d" % i: [ox + x, oy + y] for i, (x, y, d) in enumerate(sl)}
    pts["filter"] = [fmx, h]
    return Part("rig_chassis_%d" % n, w, h, [ox, oy], "".join(b), pts, "chassis")


def tank():
    """A capsule seen from the side: a valve neck on top, a sight glass (an accent: the fuel)."""
    b = [rect(TW / 2 - 3, 0, 6, NECK + 2, "url(#hcyl)", rx=1), rect(TW / 2 - 5, 0, 10, 2, g(SH), rx=1)]
    b.append(rect(0, NECK, TW, TH, "url(#hcyl)", rx=8))
    b.append(rect(2, NECK + TH * 0.16, TW - 4, 1.2, g(SH)) + rect(2, NECK + TH * 0.84, TW - 4, 1.2, g(SH)))   # weld seams
    gx = TW * 0.66
    b.append(rect(gx - 1.5, NECK + TH * 0.26, 3, TH * 0.46, "#e8d27a", rx=1.5))
    return Part("rig_tank", TW, NECK + TH, [TW / 2, NECK + TH], "".join(b), {}, "tank")


def tank_mod():
    """A strap across the tank, a buckle and two bolts (the house style's band)."""
    w, h = TW + 4, 8
    b = rect(0, 0, w, h, "url(#vcyl)", rx=1)
    b += rect(w / 2 - 3, 1, 6, 6, g(SH)) + rect(w / 2 - 2, 2, 4, 4, g(HI))
    b += rect(2, 3, 2, 2, g(HI)) + rect(w - 4, 3, 2, 2, g(HI))
    return Part("rig_mod", w, h, [w / 2, h + TH * 0.42], b, {}, "mod")


FILTERS = ["sock", "charcoal", "centrifuge"]


def filt(kind):
    """An upright canister hanging under the frame, a drip spike under it; the line leaves its side."""
    w, ch, stem, spike = 12, 18, 3, 4
    b = [rect(w / 2 - 2.5, 0, 5, stem + 1, g(SH))]
    b.append(rect(0, stem, w, ch, "url(#hcyl)", rx=3))
    b.append(rect(-1, stem, w + 2, 3, "url(#hcyl)", rx=1))                          # the lid
    if kind == "sock":                                   # a ribbed sock
        for k in range(int(stem + 6), int(stem + ch - 2), 3):
            b.append(rect(1, k, w - 2, 1, g(SH)))
    elif kind == "charcoal":                             # vent slots
        for k in (3, 6, 9):
            b.append(rect(k - 0.5, stem + 6, 1.4, ch - 9, g(SH)))
    else:                                                # a dial window
        b.append(circle(w / 2, stem + ch * 0.55, 4, g(SH)) + circle(w / 2, stem + ch * 0.55, 2.6, g(LI)) + circle(w / 2, stem + ch * 0.55, 1, "#e8d27a"))
    b.append(poly([(w / 2 - 2, stem + ch), (w / 2 + 2, stem + ch), (w / 2, stem + ch + spike)], g(BA)))
    return Part("rig_filter_%s" % kind, w, stem + ch + spike, [w / 2, 0],
                "".join(b), {"out": [w, stem + 6]}, "filter")


# ------------------------------------------------------------------ the gun
# Gun space: the arm's "gun" point (the cuff) is 0,0; +x forward, +y down. The pump sits over
# the grip just in front of the cuff; the barrel runs from the pump's front to the nozzle's mount
# at NOZ_X (the arm's "nozzle" point, 74 px ahead), the mouth beyond it.
NOZ_X, NOZ_Y = 74.0, -1.0           # v0.8.6: was 62 (a longer gun)
GUN = {"barrel": 7, "pump_w": 22, "pump_h": 14, "grip_rake": 3}
IGN_X = NOZ_X + 19                   # the igniter's pilot: past the longest mouth (16)
PUMP_X = 2.0                       # the pump's back edge (just ahead of the cuff)


def body():
    """The gun's body: the grip under the pump and the block the pump sits on (always there)."""
    s = GUN
    rk = s["grip_rake"]
    gw, gh = 9, 20
    w, h = 26, 30
    ox, oy = 6, 10                                   # gun 0,0 inside this canvas
    parts = []
    parts.append(rect(ox - 4, oy - 5, 22, 10, "url(#panel)", rx=2))
    parts.append(poly([(ox, oy + 4), (ox + gw, oy + 4), (ox + gw - rk, oy + 1 + gh), (ox - rk, oy + 1 + gh)], "url(#panelh)"))
    parts.append(rect(ox - rk, oy + gh - 2, gw, 6, "url(#panelh)", rx=3))
    parts.append(path("M%g,%g q4,1 4,6 h-3" % (ox + gw, oy + 5), stroke=g(SH), sw=1.2))          # trigger guard
    parts.append(rect(ox + 1, oy + 9, gw - 3, 1, g(SH)) + rect(ox + 0.5, oy + 13, gw - 3, 1, g(SH)))   # grip ridges
    return Part("rig_body", w, h, [ox, oy], "".join(parts), {"hose_in": [ox - 3, oy + 3]}, "body")


PUMPS = ["hand", "bilge", "turbo"]


def pump(kind):
    s = GUN
    pw, ph = s["pump_w"], s["pump_h"]
    w, h = pw + 4, ph + 20
    ox, oy = 2 - PUMP_X, 17 + ph / 2                 # gun 0,0 inside this canvas
    x0, y0 = 2, 17
    b = []
    b.append(rect(x0, y0, pw, ph, "url(#vcyl)", rx=ph / 2))
    b.append(rect(x0 + 5, y0 + 3, pw * 0.42, 2, g(HI), rx=1))                    # the glint
    if kind == "hand":                              # a T-handle valve on a stem, up over the shroud
        b.append(rect(x0 + pw * 0.62 - 1.5, y0 - 13, 3, 14, g(BA)))
        b.append(rect(x0 + pw * 0.62 - 3, y0 - 9, 6, 2, g(SH)))
        b.append(rect(x0 + pw * 0.62 - 6, y0 - 16, 12, 3, "url(#vcyl)", rx=1.5))
    elif kind == "bilge":                           # ribs
        for k in range(int(x0 + 5), int(x0 + pw - 4), 3):
            b.append(rect(k, y0 + 2, 1.2, ph - 4, g(SH)))
    else:                                           # a fan housing
        cx, cy = x0 + pw * 0.45, y0 + ph / 2
        b.append(circle(cx, cy, ph * 0.42, g(SH)) + circle(cx, cy, ph * 0.3, g(LI)) + circle(cx, cy, 1.4, "#e8d27a"))
    return Part("rig_pump_%s" % kind, w, h, [ox, oy], "".join(b), {"hose_in": [x0 + 1, y0 + ph - 2]}, "pump")


SHROUDS = ["tape", "radiator", "cryo"]


def shroud(kind):
    """The cover over the barrel: a post up from the pump's back, then forward over the barrel."""
    s = GUN
    top, thick = -14.0, 6.0                         # its top edge and thickness (gun space)
    x_back, x_front = PUMP_X + 1, NOZ_X - 6
    w, h = x_front - x_back + 4, 16
    ox, oy = 2 - x_back, 2 - top                    # gun 0,0 in this canvas
    X = lambda gx: gx + ox
    Y = lambda gy: gy + oy
    b = []
    post_w = 8
    b.append(path("M%g,%g h%g a%g,%g 0 0 1 %g,%g v%g h-%g v%g h-%g z" % (
        X(x_back), Y(top), x_front - x_back - 4, 4, 4, 4, 4, thick - 4, x_front - x_back - post_w, 5, post_w), "url(#panel)"))
    if kind == "tape":                              # segments: plates with a gap between
        for k in range(int(X(x_back + 12)), int(X(x_front - 6)), 8):
            b.append(rect(k, Y(top), 1.2, thick, g(SH)) + rect(k + 1.2, Y(top) + 1, 1, thick - 2, g(HI)))
    elif kind == "radiator":                        # fins on top
        for k in range(int(X(x_back + 10)), int(X(x_front - 8)), 3):
            b.append(rect(k, Y(top - 2), 1.5, 3, g(LI)))
    else:                                           # a coolant line with a frosty window
        b.append(rect(X(x_back + 10), Y(top + 2), x_front - x_back - 20, 2, "#9fe3ff"))
        b.append(rect(X(x_back + 3), Y(top + 1), 4, 4, "#d8f6ff", rx=1))
    return Part("rig_shroud_%s" % kind, w, h, [ox, oy], "".join(b), {}, "shroud")


NOZZLES = {"bell": 12, "fan": 10, "blower": 14, "pinhole": 16, "shower": 10}


def nozzle(kind):
    """The barrel from the pump's front to the mount, then the mouth. Origin: the mount."""
    s = GUN
    bh = s["barrel"]
    x_from = PUMP_X + s["pump_w"] - 2               # the barrel starts inside the pump
    L = NOZ_X - x_from
    tip = NOZZLES[kind]
    mh = {"bell": 14, "fan": 18, "blower": 22, "pinhole": 6, "shower": 16}[kind]
    w, h = L + tip + 4, max(mh, bh) + 6
    cy = h / 2
    ox, oy = 2 + L, cy                              # the mount in this canvas
    b = [rect(2, cy - bh / 2, L + 1, bh, "url(#vcyl)")]
    b.append(rect(2 + L - 4, cy - bh / 2 - 1, 4, bh + 2, g(SH)))        # a collar at the mount
    x = 2 + L
    if kind == "bell":
        b.append(poly([(x, cy - bh / 2), (x + tip, cy - mh / 2), (x + tip, cy + mh / 2), (x, cy + bh / 2)], "url(#vcyl)"))
        b.append(rect(x + tip - 2, cy - mh / 2 - 1, 2, mh + 2, g(LI)))               # the lip ring
    elif kind == "fan":
        b.append(poly([(x, cy - bh / 2), (x + tip, cy - mh / 2), (x + tip, cy + mh / 2), (x, cy + bh / 2)], "url(#panelh)"))
        for k in (-4, 0, 4):
            b.append(line(x + 2, cy + k * 0.4, x + tip - 1, cy + k, g(SH)))
    elif kind == "blower":
        b.append(rect(x, cy - mh / 2, tip, mh, "url(#vcyl)", rx=4))
        b.append(circle(x + tip * 0.55, cy, mh * 0.32, g(SH)) + circle(x + tip * 0.55, cy, mh * 0.18, g(LI)))
    elif kind == "pinhole":
        b.append(poly([(x, cy - bh / 2), (x + tip, cy - mh / 2), (x + tip, cy + mh / 2), (x, cy + bh / 2)], "url(#vcyl)"))
    else:
        b.append(rect(x, cy - bh / 2 - 1, 4, bh + 2, g(BA)))
        b.append(rect(x + 3, cy - mh / 2, tip - 3, mh, "url(#panelh)", rx=2))
        for k in range(-int(mh / 2) + 3, int(mh / 2) - 1, 3):
            b.append(rect(x + tip - 2, cy + k, 1.5, 1.5, g(SH)))
    return Part("rig_nozzle_%s" % kind, w, h, [ox, oy], "".join(b), {"tip": [x + tip, cy]}, "nozzle")


IGNITERS = ["spark", "flare", "arc"]


def igniter(kind):
    """A rod from under the pump's front, along under the barrel, past the nozzle's mouth, then up to
    a pilot just ahead of it (under the stream)."""
    s = GUN
    pw = {"spark": 2.0, "flare": 3.0, "arc": 2.0}[kind]
    x0 = PUMP_X + s["pump_w"] - 4
    x1 = IGN_X
    drop = s["barrel"] / 2 + 6
    rise = s["barrel"] / 2 + 1                       # the pilot: a little under the barrel's line
    w, h = x1 - x0 + 10, drop + 14
    ox, oy = 3 - x0, 8                               # gun 0,0 in this canvas
    X = lambda gx: gx + ox
    Y = lambda gy: gy + oy
    b = [path("M%g,%g V%g H%g V%g" % (X(x0), Y(s["barrel"] / 2), Y(drop), X(x1), Y(rise + 2)), stroke=g(BA), sw=pw)]
    b.append(path("M%g,%g H%g" % (X(x0 + 1), Y(drop - pw * 0.4), X(x1 - 1)), stroke=g(LI), sw=max(1.0, pw * 0.35)))
    b.append(rect(X(x0 + 10), Y(drop) - 2, 3, 4, g(SH)) + rect(X(NOZ_X - 8), Y(drop) - 2, 3, 4, g(SH)))   # clamps to the barrel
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
    out = [chassis(n) for n in (1, 2, 3, 4)]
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
        img = pixelate(render(p.svg()))
        img.save(os.path.join(OUT_DIR, p.id + ".png"))
        # +1: the outline pass grew the canvas by a pixel on each side
        pts = ", ".join('"%s": %s' % (k, _v((v[0] + 1, v[1] + 1))) for k, v in sorted(p.points.items()))
        lines.append('\t"%s": {"path": "res://assets/sprites/rig/%s.png", "size": Vector2(%d, %d), "scale": 1.0, "origin": %s, "points": {%s}},'
                     % (p.id, p.id, img.width, img.height, _v((p.origin[0] + 1, p.origin[1] + 1)), pts))
    src = ("extends RefCounted\n"
           "## GENERATED by tools/art_v4/rig_parts.py (v0.8.6): the flamethrower rig's parts, drawn in greys that\n"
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
    """Every part, big, grouped by module (numbered as on Brian's layout sheet)."""
    parts = all_parts()
    groups = [("chassis", "3 TANK CHASSIS (the frame for 1, 2, 3 and 4 tanks, in front of them)"), ("tank", "TANK (fuel colour)"), ("mod", "8 TANK MODIFICATION"),
              ("filter", "6 FILTER (sock / charcoal / centrifuge)"), ("body", "GRIP (the gun's body)"), ("pump", "4 PUMP (hand / bilge / turbo)"),
              ("shroud", "7 SHROUD (tape / radiator / cryo)"), ("nozzle", "2 NOZZLE (bell / fan / blower / pinhole / shower)"),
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
    d.text((40, 30), "MALEVOLENT MEAT MASTER: FLAMETHROWER PARTS (v0.8.6 house style base designs, greyscale; the game recolours them)", fill=(36, 44, 60), font=font)
    for pid, im, x, yy in layout:
        if im is None:
            d.text((x, yy), pid, fill=(36, 44, 60), font=font)
        else:
            sheet.alpha_composite(im, (x, yy))
            d.text((x, yy + im.height + 2), pid.replace("rig_", ""), fill=(90, 96, 110), font=small)
    sheet.convert("RGB").save(out)
    print("sheet ->", out)


def build_assembled(out_dir, scale=8):
    """One image per tank count: the pack and the gun apart on a flat background (image prompts)."""
    os.makedirs(out_dir, exist_ok=True)
    for n, im in zip((1, 2, 3, 4), assembled_studies(scale=scale, joined=False)):
        bg = Image.new("RGBA", (im.width + 80, im.height + 80), (236, 234, 228, 255))
        bg.alpha_composite(im, (40, 40))
        fn = os.path.join(out_dir, "flamethrower_house_%dtank%s.png" % (n, "" if n == 1 else "s"))
        bg.convert("RGB").save(fn)
        print("assembled ->", fn)


def draw_order(n):
    """Tank indexes back to front: the far side, then tank 1 and the second row, then the near side."""
    return sorted(range(n), key=lambda i: (DEPTH[i], -ROW[i], i))


def assembled_studies(scale=4, joined=True, counts=(1, 2, 3, 4)):
    """A side view per tank count, the pack and the gun apart as on Brian's layout sheet."""
    imgs = []
    for n in counts:
        ch = chassis(n)
        tk = tank()
        md = tank_mod()
        fl = filt("sock")
        bd = body()
        pm = pump("hand")
        sr = shroud("tape")
        nz = nozzle("bell")
        ig = igniter("flare")
        W, H = 290, 142
        b = []
        def place(p, x, y, dim=1.0):
            op = ' opacity="%g"' % dim if dim < 1.0 else ""
            b.append('<g transform="translate(%g,%g)"%s>%s</g>' % (x - p.origin[0], y - p.origin[1], op, p.body))
        px, py = 70, 100                                    # tank 1's bottom-centre
        x0, y0 = px - ch.origin[0], py - ch.origin[1]
        for i in draw_order(n):
            bx, by = ch.points["bay_%d" % i]
            # the far side a shade darker (in the game: a darker modulate)
            if DEPTH[i] < 0:
                b.append('<g filter="url(#dark)">')
            place(tk, x0 + bx, y0 + by)
            place(md, x0 + bx, y0 + by)
            if DEPTH[i] < 0:
                b.append('</g>')
        place(ch, px, py)
        fx, fy = x0 + ch.points["filter"][0], y0 + ch.points["filter"][1]
        place(fl, fx, fy)
        gx, gy = 165, 62
        place(ig, gx, gy)                                  # back to front, as in the game
        place(nz, gx + NOZ_X, gy + NOZ_Y)
        place(bd, gx, gy)
        place(sr, gx, gy)
        place(pm, gx, gy)
        hx, hy = fx + fl.points["out"][0] - fl.origin[0], fy + fl.points["out"][1] - fl.origin[1]
        ex, ey = gx + pm.points["hose_in"][0] - pm.origin[0], gy + pm.points["hose_in"][1] - pm.origin[1]
        d = "M%g,%g C%g,%g %g,%g %g,%g" % (hx, hy, hx + 40, hy + 26, ex - 40, ey + 34, ex, ey)
        hose = path(d, stroke="#2b2a31", sw=5) + path(d, stroke="#4a4852", sw=5, extra='stroke-dasharray="1.2 1.4"') + path(d, stroke="#6a6874", sw=1.2)
        b.insert(0, hose)
        part = Part("asm_%d" % n, W, H, [0, 0], '<defs><filter id="dark"><feColorMatrix type="matrix" values="0.72 0 0 0 0 0 0.72 0 0 0 0 0 0.72 0 0 0 0 0 1 0"/></filter></defs>' + "".join(b))
        imgs.append(render(part.svg(scale, stroke=1.0)))
    if not joined:
        return imgs
    w = sum(i.width for i in imgs) + 40 * (len(imgs) - 1)
    out = Image.new("RGBA", (w, max(i.height for i in imgs)), (0, 0, 0, 0))
    x = 0
    for i in imgs:
        out.alpha_composite(i, (x, 0))
        x += i.width + 40
    return out


if __name__ == "__main__":
    if "--sheet" in sys.argv:
        build_sheet(sys.argv[sys.argv.index("--sheet") + 1])
    elif "--assembled" in sys.argv:
        build_assembled(sys.argv[sys.argv.index("--assembled") + 1])
    else:
        build_game()
