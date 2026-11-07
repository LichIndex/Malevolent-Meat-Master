#!/usr/bin/env python3
"""v0.8.5: the flamethrower rig's parts, drawn as SVG and pixelated.

Brian's layout sheet (three layout studies, shared attachment points):
  1 fuel line   from the filter under the pack to the pump
  2 nozzle      the barrel forward, the nozzle's mouth at its end
  3 chassis     the backpack frame; the tanks are fixed in it
  4 pump        above the grip, at the back of the gun
  5 igniter     a pipe under the barrel to a pilot flame below the mouth
  6 filter      below the chassis
  7 shroud      the cover over the barrel (the grip is the gun's body)
  8 tank mod    a band across each tank
The style follows the tank count: 1 tank A COMPACT (rounded, short), 2 B HEAVY (broad,
angular), 3-4 C STREAMLINED (tall, narrow tanks, a tapered handpiece).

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
  python3 tools/art_v4/rig_parts.py --assembled dir   # one image per style (A, B, C), for image prompts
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

STYLES = ["A", "B", "C"]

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
# Per style: tank size, gap between tanks, the frame's wall.
PACK = {
    "A": {"tw": 26, "th": 60, "gap": 0, "wall": 4, "rx": 13, "frame_rx": 9, "top": 8},
    "B": {"tw": 22, "th": 62, "gap": 4, "wall": 5, "rx": 7, "frame_rx": 0, "top": 9},
    "C": {"tw": 14, "th": 72, "gap": 3, "wall": 4, "rx": 6, "frame_rx": 5, "top": 10},
}


def pack_style(n):
    return "A" if n <= 1 else ("B" if n == 2 else "C")


def chassis(style, n):
    p = PACK[style]
    tw, th, gap, wall = p["tw"], p["th"], p["gap"], p["wall"]
    inner_w = n * tw + (n - 1) * gap
    w = inner_w + 2 * wall
    h = th + p["top"] + wall
    body = []
    if style == "A":
        body.append(rect(0, 0, w, h, "url(#panelh)", rx=p["frame_rx"]))
        body.append(rect(wall - 1, p["top"] - 1, inner_w + 2, th + 2, g(SH), rx=p["rx"]))
        body.append(rect(w / 2 - 6, 2, 12, 4, g(HI), rx=2))                      # carry handle
    elif style == "B":
        c = 6
        body.append(poly([(c, 0), (w - c, 0), (w, c), (w, h - c), (w - c, h), (c, h), (0, h - c), (0, c)], "url(#panelh)"))
        body.append(rect(wall - 1, p["top"] - 1, inner_w + 2, th + 2, g(SH)))
        for k in range(1, n):
            x = wall + k * tw + (k - 1) * gap
            body.append(rect(x, p["top"] - 1, gap, th + 2, g(BA)))
        for bx in (3, w - 5):
            for by in (3, h - 5):
                body.append(rect(bx, by, 2, 2, g(HI)))                           # bolts
    else:
        body.append(poly([(0, 6), (6, 0), (w - 6, 0), (w, 6), (w, h), (0, h)], "url(#panelh)"))
        body.append(rect(wall - 1, p["top"] - 1, inner_w + 2, th + 2, g(SH), rx=p["frame_rx"]))
        for k in range(1, n):
            x = wall + k * tw + (k - 1) * gap
            body.append(rect(x, p["top"] - 1, gap, th + 2, g(BA)))
        body.append(rect(w / 2 - 8, 3, 16, 3, g(HI)))
    # bay_i = bottom centre of tank i, nearest the body (the right) first
    pts = {}
    for i in range(n):
        cx = w - wall - tw / 2 - i * (tw + gap)
        pts["bay_%d" % i] = [cx, p["top"] + th]
    pts["filter"] = [w / 2, h]                       # where the filter's stem meets the frame
    return Part("rig_chassis_%s%d" % (style, n), w, h, [w - wall - tw / 2, p["top"] + th], "".join(body), pts, "chassis")


def tank(style):
    p = PACK[style]
    tw, th, rx = p["tw"], p["th"], p["rx"]
    # a cap on top, the tank body, a sight glass (an accent: the fuel shows through)
    body = [rect(tw / 2 - 3, 0, 6, 4, g(SH), rx=1), rect(0, 2, tw, th, "url(#hcyl)", rx=rx)]
    gx = tw * 0.62
    body.append(rect(gx - 1.5, 2 + th * 0.25, 3, th * 0.5, "#e8d27a", rx=1.5))
    return Part("rig_tank_%s" % style, tw, th + 2, [tw / 2, th + 2], "".join(body), {}, "tank")


def tank_mod(style):
    p = PACK[style]
    tw, th = p["tw"], p["th"]
    if style == "C":                                  # a vertical strip inside the narrow tank
        w, h = 6, int(th * 0.62)
        body = rect(0, 0, w, h, "url(#hcyl)", rx=2) + rect(1, h * 0.3, 4, 2, g(SH))
        return Part("rig_mod_C", w, h, [w / 2, h + th * 0.19], body, {}, "mod")
    w, h = tw + 4, 9
    body = rect(0, 0, w, h, "url(#vcyl)", rx=3 if style == "A" else 0)
    body += rect(w / 2 - 3, 2, 6, 5, g(SH)) + rect(w / 2 - 2, 3, 4, 3, g(HI))     # the buckle
    return Part("rig_mod_%s" % style, w, h, [w / 2, h + th * 0.42], body, {}, "mod")


FILTERS = ["sock", "charcoal", "centrifuge"]


def filt(kind, style):
    wide = {"A": 24, "B": 40, "C": 24}[style]
    stem = 4
    if kind == "sock":
        w, h = wide, 11
        body = rect(0, stem, w, h, "url(#vcyl)", rx=5.5)
        for k in range(1, 4):
            body += line(w * k / 4, stem + 2, w * k / 4, stem + h - 2, g(BA))
    elif kind == "charcoal":
        w, h = wide + 2, 12
        body = rect(0, stem, w, h, "url(#vcyl)", rx=2)
        for k in range(2, int(w) - 1, 4):
            body += rect(k, stem + 1, 1.5, h - 2, g(SH))
        body += rect(1, stem + h * 0.45, w - 2, 2, g(LI))
    else:
        w, h = wide, 14
        body = rect(0, stem + 2, w, h - 2, "url(#vcyl)", rx=3)
        body += circle(w / 2, stem + h / 2 + 1, 5.5, g(SH)) + circle(w / 2, stem + h / 2 + 1, 3.5, g(LI)) + circle(w / 2, stem + h / 2 + 1, 1.2, "#e8d27a")
    body = rect(w / 2 - 3, 0, 6, stem + 1, g(SH)) + body
    return Part("rig_filter_%s_%s" % (kind, style), w, stem + h, [w / 2, 0],
                body, {"out": [w, stem + h * 0.5]}, "filter")


# ------------------------------------------------------------------ the gun
# Gun space: the arm's "gun" point (the cuff) is 0,0; +x forward, +y down. The pump sits over
# the grip just in front of the cuff; the barrel runs from the pump's front to the nozzle's mount
# at NOZ_X (the arm's "nozzle" point, 62 px ahead), the mouth beyond it.
NOZ_X, NOZ_Y = 62.0, -1.0
GUN = {
    "A": {"barrel": 7, "pump_w": 22, "pump_h": 14, "grip_rake": 3},
    "B": {"barrel": 9, "pump_w": 24, "pump_h": 16, "grip_rake": 1},
    "C": {"barrel": 6, "pump_w": 26, "pump_h": 12, "grip_rake": 7},
}
PUMP_X = 2.0                       # the pump's back edge (just ahead of the cuff)


def body(style):
    """The gun's body: the grip under the pump and the block the pump sits on (always there)."""
    s = GUN[style]
    rk = s["grip_rake"]
    gw, gh = 9, 20
    w, h = 26, 30
    ox, oy = 6, 10                                   # gun 0,0 inside this canvas
    parts = []
    parts.append(rect(ox - 4, oy - 5, 22, 10, "url(#panel)", rx=2 if style == "A" else 0))
    if style == "A":
        parts.append(poly([(ox, oy + 4), (ox + gw, oy + 4), (ox + gw - rk, oy + 1 + gh), (ox - rk, oy + 1 + gh)], "url(#panelh)"))
        parts.append(rect(ox - rk, oy + gh - 2, gw, 6, "url(#panelh)", rx=3))
    elif style == "B":
        parts.append(poly([(ox - 1, oy + 4), (ox + gw + 1, oy + 4), (ox + gw - rk + 1, oy + 4 + gh), (ox - rk - 1, oy + 4 + gh)], "url(#panelh)"))
    else:
        parts.append(poly([(ox + 1, oy + 4), (ox + gw, oy + 4), (ox + gw - rk, oy + 4 + gh), (ox - rk + 2, oy + 4 + gh), (ox - rk, oy + gh)], "url(#panelh)"))
    parts.append(rect(ox + 1, oy + 9, gw - 3, 1, g(SH)) + rect(ox + 0.5, oy + 13, gw - 3, 1, g(SH)))   # grip ridges
    return Part("rig_body_%s" % style, w, h, [ox, oy], "".join(parts), {"hose_in": [ox - 3, oy + 3]}, "body")


PUMPS = ["hand", "bilge", "turbo"]


def pump(kind, style):
    s = GUN[style]
    pw, ph = s["pump_w"], s["pump_h"]
    w, h = pw + 4, ph + 6
    ox, oy = 2 - PUMP_X, 3 + ph / 2                  # gun 0,0 inside this canvas
    x0, y0 = 2, 3
    b = []
    if style == "A":
        b.append(rect(x0, y0, pw, ph, "url(#vcyl)", rx=ph / 2))
    elif style == "B":
        b.append(rect(x0, y0, pw, ph, "url(#vcyl)"))
        b.append(rect(x0 + 2, y0 + 2, 2, 2, g(HI)) + rect(x0 + pw - 4, y0 + 2, 2, 2, g(HI)))
    else:
        b.append(poly([(x0, y0 + 2), (x0 + pw - 6, y0), (x0 + pw, y0 + ph / 2), (x0 + pw - 6, y0 + ph), (x0, y0 + ph - 2)], "url(#vcyl)"))
    if kind == "hand":                              # a lever on top
        b.append(rect(x0 + 4, y0 - 3, pw * 0.5, 3, g(LI), rx=1.5))
    elif kind == "bilge":                           # ribs
        for k in range(int(x0 + 5), int(x0 + pw - 4), 3):
            b.append(rect(k, y0 + 2, 1.2, ph - 4, g(SH)))
    else:                                           # a fan housing
        cx, cy = x0 + pw * 0.45, y0 + ph / 2
        b.append(circle(cx, cy, ph * 0.42, g(SH)) + circle(cx, cy, ph * 0.3, g(LI)) + circle(cx, cy, 1.4, "#e8d27a"))
    return Part("rig_pump_%s_%s" % (kind, style), w, h, [ox, oy], "".join(b), {"hose_in": [x0 + 1, y0 + ph - 2]}, "pump")


SHROUDS = ["tape", "radiator", "cryo"]


def shroud(kind, style):
    """The cover over the barrel: a post up from the pump's back, then forward over the barrel."""
    s = GUN[style]
    top, thick = -14.0, 6.0                         # its top edge and thickness (gun space)
    x_back, x_front = PUMP_X + 1, NOZ_X - 6
    w, h = x_front - x_back + 4, 16
    ox, oy = 2 - x_back, 2 - top                    # gun 0,0 in this canvas
    X = lambda gx: gx + ox
    Y = lambda gy: gy + oy
    b = []
    post_w = 8
    if style == "A":
        b.append(path("M%g,%g h%g a%g,%g 0 0 1 %g,%g v%g h-%g v%g h-%g z" % (
            X(x_back), Y(top), x_front - x_back - 4, 4, 4, 4, 4, thick - 4, x_front - x_back - post_w, 5, post_w), "url(#panel)"))
    elif style == "B":
        b.append(poly([(X(x_back), Y(top)), (X(x_front - 6), Y(top)), (X(x_front), Y(top + thick)), (X(x_back + post_w), Y(top + thick)),
                       (X(x_back + post_w), Y(top + thick + 5)), (X(x_back), Y(top + thick + 5))], "url(#panel)"))
    else:
        b.append(poly([(X(x_back), Y(top)), (X(x_front - 16), Y(top)), (X(x_front), Y(top + thick - 1)), (X(x_back + post_w), Y(top + thick)),
                       (X(x_back + post_w), Y(top + thick + 5)), (X(x_back), Y(top + thick + 5))], "url(#panel)"))
    if kind == "tape":                              # wraps of tape along the cover
        for k in range(int(X(x_back + 14)), int(X(x_front - 8)), 9):
            b.append(rect(k, Y(top), 3, thick, g(HI)) + line(k + 3, Y(top), k + 3, Y(top + thick), g(SH)))
    elif kind == "radiator":                        # fins on top
        for k in range(int(X(x_back + 10)), int(X(x_front - 8)), 3):
            b.append(rect(k, Y(top - 2), 1.5, 3, g(LI)))
    else:                                           # a coolant line with a frosty window
        b.append(rect(X(x_back + 10), Y(top + 2), x_front - x_back - 20, 2, "#9fe3ff"))
        b.append(rect(X(x_back + 3), Y(top + 1), 4, 4, "#d8f6ff", rx=1))
    return Part("rig_shroud_%s_%s" % (kind, style), w, h, [ox, oy], "".join(b), {}, "shroud")


NOZZLES = {"bell": 12, "fan": 10, "blower": 14, "pinhole": 16, "shower": 10}


def nozzle(kind, style):
    """The barrel from the pump's front to the mount, then the mouth. Origin: the mount."""
    s = GUN[style]
    bh = s["barrel"]
    x_from = PUMP_X + s["pump_w"] - 2               # the barrel starts inside the pump
    L = NOZ_X - x_from
    tip = NOZZLES[kind]
    mh = {"bell": 14, "fan": 18, "blower": 22, "pinhole": 6, "shower": 16}[kind]
    w, h = L + tip + 4, max(mh, bh) + 4
    cy = h / 2
    ox, oy = 2 + L, cy                              # the mount in this canvas
    b = [rect(2, cy - bh / 2, L + 1, bh, "url(#vcyl)")]
    b.append(rect(2 + L - 4, cy - bh / 2 - 1, 4, bh + 2, g(SH)))        # a collar at the mount
    x = 2 + L
    if kind == "bell":
        b.append(poly([(x, cy - bh / 2), (x + tip, cy - mh / 2), (x + tip, cy + mh / 2), (x, cy + bh / 2)], "url(#vcyl)"))
        b.append(rect(x + tip - 2, cy - mh / 2, 2, mh, g(SH)))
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
    return Part("rig_nozzle_%s_%s" % (kind, style), w, h, [ox, oy], "".join(b), {"tip": [x + tip, cy]}, "nozzle")


IGNITERS = ["spark", "flare", "arc"]


def igniter(kind, style):
    """A pipe from under the pump's front, along under the barrel, up to a pilot under the mouth."""
    s = GUN[style]
    pw = {"spark": 2.0, "flare": 3.0, "arc": 2.0}[kind]
    x0 = PUMP_X + s["pump_w"] - 4
    x1 = NOZ_X + 4
    drop = s["barrel"] / 2 + 5
    w, h = x1 - x0 + 10, drop + 12
    ox, oy = 3 - x0, 4                               # gun 0,0 is 4 px above this canvas's top edge... (barrel line)
    X = lambda gx: gx + ox
    Y = lambda gy: gy + oy
    b = [path("M%g,%g V%g H%g V%g" % (X(x0), Y(s["barrel"] / 2), Y(drop), X(x1), Y(s["barrel"] / 2 + 2)), stroke=g(BA), sw=pw)]
    b.append(path("M%g,%g H%g" % (X(x0 + 1), Y(drop - pw * 0.4), X(x1 - 1)), stroke=g(LI), sw=max(1.0, pw * 0.35)))
    tipx, tipy = X(x1), Y(s["barrel"] / 2 + 1)
    if kind == "spark":
        b.append(circle(tipx, tipy, 1.6, "#ffd36a"))
    elif kind == "flare":
        b.append(path("M%g,%g q-2,-4 0,-7 q2,3 0,7 z" % (tipx, tipy + 1), "#ff8a2a") + circle(tipx, tipy - 1, 1.2, "#ffe08a"))
    else:
        b.append(path("M%g,%g V%g" % (tipx - 3, Y(drop), tipy), stroke=g(BA), sw=1.6))
        b.append(path("M%g,%g l1.5,-1 l1,1.5 l1.5,-1" % (tipx - 3, tipy - 1), stroke="#8fe8ff", sw=1))
    return Part("rig_igniter_%s_%s" % (kind, style), w, h, [ox, oy], "".join(b), {"pilot": [tipx, tipy]}, "igniter")


def all_parts():
    out = []
    for st, n in (("A", 1), ("B", 2), ("C", 3), ("C", 4)):
        out.append(chassis(st, n))
    for st in STYLES:
        out.append(tank(st))
        out.append(tank_mod(st))
        out.append(body(st))
        for k in FILTERS:
            out.append(filt(k, st))
        for k in PUMPS:
            out.append(pump(k, st))
        for k in SHROUDS:
            out.append(shroud(k, st))
        for k in NOZZLES:
            out.append(nozzle(k, st))
        for k in IGNITERS:
            out.append(igniter(k, st))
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
           "## GENERATED by tools/art_v4/rig_parts.py (v0.8.5): the flamethrower rig's parts, drawn in greys that\n"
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
    groups = [("chassis", "3 TANK CHASSIS (A / B / C, 3 and 4 tanks)"), ("tank", "TANKS (fuel colour)"), ("mod", "8 TANK MODIFICATION"),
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
    d.text((40, 30), "MALEVOLENT MEAT MASTER: FLAMETHROWER PARTS (v0.8.5 base designs, greyscale; the game recolours them)", fill=(36, 44, 60), font=font)
    for pid, im, x, yy in layout:
        if im is None:
            d.text((x, yy), pid, fill=(36, 44, 60), font=font)
        else:
            sheet.alpha_composite(im, (x, yy))
            d.text((x, yy + im.height + 2), pid.replace("rig_", ""), fill=(90, 96, 110), font=small)
    sheet.convert("RGB").save(out)
    print("sheet ->", out)


def build_assembled(out_dir, scale=8):
    """One image per style: the pack and the gun apart on a flat background (image prompts)."""
    os.makedirs(out_dir, exist_ok=True)
    for st, im in zip(("A_compact", "B_heavy", "C_streamlined"), assembled_studies(scale=scale, joined=False)):
        bg = Image.new("RGBA", (im.width + 80, im.height + 80), (236, 234, 228, 255))
        bg.alpha_composite(im, (40, 40))
        fn = os.path.join(out_dir, "flamethrower_%s.png" % st)
        bg.convert("RGB").save(fn)
        print("assembled ->", fn)


def assembled_studies(scale=4, joined=True):
    """A side view of each style, the pack and the gun apart as on Brian's layout sheet."""
    imgs = []
    for st, n in (("A", 1), ("B", 2), ("C", 3)):
        ch = chassis(st, n)
        tk = tank(st)
        md = tank_mod(st)
        fl = filt("sock", st)
        bd = body(st)
        pm = pump("hand", st)
        sr = shroud("tape", st)
        nz = nozzle("bell", st)
        ig = igniter("flare", st)
        W, H = 260, 130
        b = []
        def place(p, x, y):
            b.append('<g transform="translate(%g,%g)">%s</g>' % (x - p.origin[0], y - p.origin[1], p.body))
        px, py = 20 + ch.origin[0], 20 + ch.origin[1]
        place(ch, px, py)
        for i in range(n):
            bx, by = ch.points["bay_%d" % i]
            tx, ty = px - ch.origin[0] + bx, py - ch.origin[1] + by
            place(tk, tx, ty)
            place(md, tx, ty - 0)
        fx, fy = px - ch.origin[0] + ch.points["filter"][0], py - ch.origin[1] + ch.points["filter"][1]
        place(fl, fx, fy)
        gx, gy = 150, 60
        place(ig, gx, gy)                                  # back to front, as in the game
        place(nz, gx + NOZ_X, gy + NOZ_Y)
        place(bd, gx, gy)
        place(sr, gx, gy)
        place(pm, gx, gy)
        hx, hy = fx + fl.points["out"][0] - fl.origin[0], fy + fl.points["out"][1] - fl.origin[1]
        ex, ey = gx + pm.points["hose_in"][0] - pm.origin[0], gy + pm.points["hose_in"][1] - pm.origin[1]
        b.insert(0, path("M%g,%g C%g,%g %g,%g %g,%g" % (hx, hy, hx + 40, hy + 30, ex - 40, ey + 30, ex, ey), stroke="#3f7f7a", sw=4))
        part = Part("asm_" + st, W, H, [0, 0], "".join(b))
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
