"""Effects, pickups, icons and the meat wagon."""
import math
from PIL import Image
from pix import Spr, blob, cylinder_v, cylinder_h, sheet, speckle, C, alpha


# --------------------------------------------------------------------------- FX
def flame_particle():
    """White, soft-edged pixel blob. Tinted by the particle colour ramp."""
    s = Spr(10, 10)
    for y in range(10):
        for x in range(10):
            d = math.hypot(x - 4.5, y - 4.5)
            if d < 2.2:
                s.px(x, y, (255, 255, 255, 255))
            elif d < 3.6:
                s.px(x, y, (255, 255, 255, 190))
            elif d < 4.8:
                s.px(x, y, (255, 255, 255, 90))
    return s


def smoke_particle():
    s = Spr(10, 10)
    s.circ(4, 5, 4, (255, 255, 255, 110))
    s.circ(4, 4, 3, (255, 255, 255, 170))
    s.circ(3, 3, 1, (255, 255, 255, 220))
    return s


def ember():
    s = Spr(3, 3)
    s.pxs([(1, 0), (0, 1), (1, 1), (2, 1), (1, 2)], (255, 255, 255, 255))
    return s


def burn_frames():
    """Flame licks drawn over burning enemies (4 frames, 14x18)."""
    frames = []
    shapes = [
        [(7, 0), (10, 6), (13, 10), (12, 17), (2, 17), (1, 10), (4, 5)],
        [(5, 1), (9, 5), (12, 9), (13, 17), (1, 17), (2, 9), (6, 6)],
        [(8, 1), (11, 7), (13, 12), (11, 17), (2, 17), (0, 11), (5, 7)],
        [(6, 0), (8, 4), (12, 8), (12, 17), (1, 17), (1, 8), (4, 3)],
    ]
    for i, pts in enumerate(shapes):
        s = Spr(14, 18)
        s.poly(pts, "fi1")
        inner = [(x * 0.7 + 7 * 0.3, y * 0.7 + 17 * 0.3) for x, y in pts]
        s.poly(inner, "fi2")
        core = [(x * 0.42 + 7 * 0.58, y * 0.42 + 17 * 0.58) for x, y in pts]
        s.poly(core, "fi3")
        s.rect(5, 15, 8, 17, "fi4")
        s.px(pts[0][0], pts[0][1] - 0 if pts[0][1] > 0 else 0, "fi2")
        frames.append(s)
    return sheet(frames)


def pilot_frames():
    frames = []
    for i in range(3):
        s = Spr(6, 8)
        h = [5, 6, 4][i]
        s.ell(1, 8 - h, 4, 7, "cy2")
        s.ell(2, 8 - h + 1, 3, 7, "cy3")
        s.px(2 + (i % 2), 8 - h, "fi3")
        frames.append(s)
    return sheet(frames)


def glow():
    """Soft radial glow for additive blending (not pixel-crisp on purpose)."""
    n = 64
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    for y in range(n):
        for x in range(n):
            d = math.hypot(x - n / 2 + 0.5, y - n / 2 + 0.5) / (n / 2)
            a = max(0.0, 1.0 - d) ** 2
            a = round(a * 6) / 6           # banded = pixel-art friendly
            im.putpixel((x, y), (255, 255, 255, int(a * 255)))
    s = Spr(n, n)
    s.im = im
    return s


def shield_bubble():
    s = Spr(40, 40)
    s.circ(19, 19, 19, alpha("cy2", 70))
    s.circ(19, 19, 17, alpha("cy1", 40))
    # rim
    for a in range(0, 360, 3):
        r = math.radians(a)
        x, y = 19 + 19 * math.cos(r), 19 + 19 * math.sin(r)
        s.px(x, y, alpha("cy3", 200 if 200 < a < 300 else 120))
    # hex glints
    for (x, y) in [(10, 9), (12, 9), (11, 8), (11, 10), (25, 28), (27, 28), (26, 27)]:
        s.px(x, y, alpha("cy3", 220))
    s.line([(7, 14), (10, 9)], alpha("cy3", 230))
    return s


def scorch():
    s = Spr(28, 10)
    s.ell(0, 1, 27, 9, (20, 12, 10, 90))
    s.ell(4, 2, 23, 8, (15, 9, 8, 140))
    s.ell(9, 3, 18, 7, (10, 6, 5, 170))
    speckle(s, 2, 2, 25, 8, [(60, 40, 30, 160), (5, 3, 2, 200)], 0.15, seed=4)
    return s


def splat():
    s = Spr(18, 14)
    for (x, y, r) in [(9, 8, 4), (4, 6, 2), (14, 5, 2), (13, 11, 2), (3, 11, 1), (16, 9, 1)]:
        s.circ(x, y, r, "mg1")
    s.circ(8, 7, 2, "mg2")
    s.px(7, 6, "mg3")
    return s


def ash_cloud():
    s = Spr(6, 6)
    s.circ(2, 3, 2, "gp1")
    s.px(1, 2, "gp2")
    return s


# --------------------------------------------------------------------------- pickups
def meat_frames():
    frames = []
    # 0: drumstick / ham hock
    s = Spr(16, 16)
    s.line([(3, 12), (6, 9)], "bo2", 2)
    s.circ(2, 13, 1, "bo2")
    s.circ(3, 14, 1, "bo1")
    blob(s, 5, 2, 14, 11, "mt1", "mt3", "mt4", "mt5")
    for x, y in [(8, 4), (9, 5), (11, 6), (12, 7), (7, 7), (8, 8)]:
        s.px(x, y, "mt0")
    s.outline("ol")
    frames.append(s)
    # 1: rack of ribs
    s = Spr(16, 16)
    s.poly([(1, 6), (14, 3), (15, 10), (2, 13)], "mt2")
    s.poly([(1, 6), (14, 3), (14, 6), (2, 9)], "mt3")
    for i, x in enumerate((3, 6, 9, 12)):
        s.line([(x, 4 + (3 - i) // 2), (x + 1, 12 - i // 2)], "mt1")
        s.px(x, 3 + (3 - i) // 2, "bo2")
    s.line([(2, 7), (14, 4)], "mt5")
    s.outline("ol")
    frames.append(s)
    # 2: charred steak
    s = Spr(16, 16)
    s.ell(1, 3, 14, 13, "mt1")
    s.ell(1, 3, 13, 11, "mt2")
    s.ell(3, 4, 9, 8, "mt3")
    s.line([(4, 5), (10, 11)], "mt0")
    s.line([(7, 4), (12, 9)], "mt0")
    s.line([(2, 8), (6, 11)], "mt0")
    s.rect(10, 5, 12, 6, "wh")
    s.px(11, 7, "bo1")
    s.outline("ol")
    frames.append(s)
    return sheet(frames)


def crate():
    s = Spr(16, 16)
    s.rect(1, 3, 14, 14, "wd2")
    s.rect(1, 3, 14, 4, "wd3")
    for y in (7, 11):
        s.rect(1, y, 14, y, "wd1")
    s.rect(1, 3, 2, 14, "me1")
    s.rect(13, 3, 14, 14, "me1")
    s.rect(6, 6, 9, 10, "yl")
    s.px(7, 7, "ol")
    s.px(8, 8, "ol")
    s.px(7, 9, "ol")
    s.outline("ol")
    return s


# --------------------------------------------------------------------------- icons (16x16)
def icon(kind):
    s = Spr(16, 16)
    if kind == "line":           # coiled braided hose
        s.circ(7, 8, 6, "le0")
        s.circ(7, 8, 5, "le2")
        s.circ(7, 8, 3, "le0")
        s.circ(7, 8, 2, None)
        s.rect(10, 11, 15, 13, "br2")
        s.rect(13, 10, 14, 14, "br3")
        speckle(s, 1, 2, 13, 14, ["le3"], 0.2, seed=1, only_on="le2")
    elif kind == "tank":
        cylinder_v(s, 4, 3, 11, 14, ["ru1", "ru2", "ru3", "ru4", "ru2", "ru1"])
        s.ell(4, 1, 11, 5, "me2")
        s.rect(7, 0, 8, 2, "me1")
        for x in range(4, 12):
            s.px(x, 9, "yl" if (x // 2) % 2 else "ol")
    elif kind == "nozzle":
        cylinder_h(s, 1, 6, 8, 9, ["me1", "me3", "me2", "me1"])
        s.poly([(8, 5), (14, 2), (14, 13), (8, 10)], "br1")
        s.poly([(8, 6), (13, 3), (13, 7), (8, 7)], "br3")
        s.rect(14, 2, 14, 13, "br0")
    elif kind == "fuel":         # jerry can
        s.rect(3, 4, 12, 14, "bl2")
        s.rect(3, 4, 12, 5, "rd")
        s.line([(4, 6), (11, 13)], "bl1")
        s.line([(11, 6), (4, 13)], "bl1")
        s.rect(9, 1, 11, 3, "me2")
        s.rect(4, 2, 7, 3, "bl1")
    elif kind == "armor":
        s.poly([(2, 3), (6, 1), (9, 1), (13, 3), (12, 13), (7, 15), (3, 13)], "me1")
        s.poly([(3, 3), (6, 2), (9, 2), (12, 3), (11, 8), (4, 8)], "me2")
        s.circ(7, 8, 2, "me3")
        s.px(4, 4, "me4")
        s.px(10, 11, "ru2")
        s.px(5, 12, "ru1")
    elif kind == "heart":
        s.circ(4, 5, 3, "bl2")
        s.circ(10, 5, 3, "bl2")
        s.poly([(1, 6), (13, 6), (7, 13)], "bl2")
        s.circ(4, 4, 1, "rd2")
        s.line([(9, 9), (11, 7)], "bl1")
    elif kind == "temp":         # armor pip
        s.poly([(2, 2), (12, 2), (12, 8), (7, 13), (2, 8)], "cy1")
        s.poly([(3, 3), (11, 3), (11, 7), (7, 11), (3, 7)], "cy2")
        s.rect(4, 4, 6, 5, "cy3")
    elif kind == "cash":
        s.rect(1, 4, 14, 11, "mg1")
        s.rect(1, 4, 14, 5, "mg2")
        s.circ(7, 8, 2, "mg3")
        s.px(7, 8, "mg1")
        s.rect(1, 12, 14, 12, "mg0")
    elif kind == "skull":
        s.circ(7, 6, 5, "bo2")
        s.rect(4, 9, 10, 13, "bo2")
        s.rect(4, 5, 6, 7, "ol")
        s.rect(8, 5, 10, 7, "ol")
        s.px(7, 9, "ol")
        for x in (5, 7, 9):
            s.rect(x, 12, x, 13, "ol")
        s.px(5, 6, "rd")
    elif kind == "clock":
        s.circ(7, 8, 6, "me2")
        s.circ(7, 8, 5, "bo2")
        s.line([(7, 8), (7, 4)], "ol")
        s.line([(7, 8), (10, 8)], "ol")
        s.rect(6, 0, 8, 1, "me1")
    elif kind == "meat":
        return meat_frames().im.crop((0, 0, 16, 16))
    elif kind == "crate":
        return crate().im
    elif kind == "still":        # moonshine still
        s.ell(1, 6, 9, 14, "br1")
        s.ell(1, 6, 8, 12, "br2")
        s.ell(2, 7, 4, 9, "br3")
        s.line([(5, 6), (5, 2), (11, 2), (12, 6)], "me2")
        s.rect(10, 6, 14, 14, "me1")
        s.rect(11, 8, 13, 9, "tx2")
        s.rect(2, 14, 9, 15, "fi2")
    elif kind == "bench":        # wrench over anvil
        s.poly([(1, 9), (14, 9), (12, 11), (10, 11), (10, 14), (5, 14), (5, 11), (3, 11)], "me1")
        s.rect(1, 9, 14, 9, "me2")
        s.line([(3, 7), (11, 1)], "me3", 2)
        s.circ(12, 1, 1, "me3")
        s.px(12, 1, None)
    elif kind == "cleaver":
        s.poly([(1, 2), (11, 2), (11, 9), (1, 9)], "me2")
        s.rect(1, 2, 11, 3, "me4")
        s.circ(3, 5, 1, "me0")
        s.rect(11, 5, 15, 7, "wd2")
        s.px(5, 8, "bl2")
        s.px(7, 9, "bl2")
    elif kind == "flame":
        s.poly([(7, 0), (12, 7), (12, 12), (7, 15), (2, 12), (3, 6)], "fi1")
        s.poly([(7, 4), (10, 9), (9, 13), (5, 13), (4, 9)], "fi2")
        s.poly([(7, 8), (8, 11), (7, 13), (6, 11)], "fi4")
    elif kind == "wagon":
        s.rect(1, 6, 14, 11, "ru2")
        s.rect(8, 3, 13, 7, "ru3")
        s.rect(9, 4, 12, 6, "cy1")
        s.circ(4, 12, 2, "ol")
        s.circ(11, 12, 2, "ol")
    if kind not in ("meat", "crate"):
        s.outline("ol")
    return s


ICON_KINDS = ["line", "tank", "nozzle", "fuel", "armor", "heart", "temp", "cash", "skull",
              "clock", "meat", "crate", "still", "bench", "cleaver", "flame", "wagon"]


# --------------------------------------------------------------------------- meat wagon
def meat_wagon(frame):
    s = Spr(100, 50)
    b = frame % 2
    # exhaust smoke
    for (x, y, r) in [(4, 26, 3), (1, 21, 2)]:
        s.circ(x, y - b, r, (90, 80, 80, 170))
    # bed with smoker + hanging meat
    s.rect(8, 22 + b, 52, 36 + b, "ru1")
    s.rect(8, 22 + b, 52, 24 + b, "ru2")
    cylinder_v(s, 14, 8 + b, 30, 22 + b, ["me0", "me1", "me2", "me1", "me0"])
    s.ell(14, 5 + b, 30, 11 + b, "me1")
    s.rect(20, 1 + b, 23, 6 + b, "me0")                 # smoker chimney
    s.rect(34, 10 + b, 50, 11 + b, "me1")               # meat rack
    for x in (37, 43, 48):
        s.line([(x, 11 + b), (x, 13 + b)], "me2")
        s.ell(x - 2, 13 + b, x + 2, 20 + b, "mt3")
        s.px(x - 1, 14 + b, "mt5")
    # cab
    s.poly([(52, 10 + b), (70, 10 + b), (78, 22 + b), (52, 22 + b)], "ru2")
    s.poly([(55, 12 + b), (68, 12 + b), (74, 21 + b), (55, 21 + b)], "cy1")
    s.line([(57, 13 + b), (60, 20 + b)], "cy3")
    s.rect(61, 12 + b, 62, 21 + b, "ru1")               # window bar
    # hood + body
    s.rect(52, 22 + b, 94, 36 + b, "ru3")
    s.rect(52, 22 + b, 94, 24 + b, "ru4")
    s.rect(52, 30 + b, 94, 31 + b, "ru1")
    # painted MEAT on the door (blocky)
    for i, ch in enumerate(["M", "E", "A", "T"]):
        x0 = 56 + i * 5
        if ch == "M":
            s.pxs([(x0, 25), (x0, 26), (x0, 27), (x0, 28), (x0 + 1, 26), (x0 + 2, 27), (x0 + 3, 26),
                   (x0 + 3, 25), (x0 + 3, 27), (x0 + 3, 28), (x0, 25)], "wh")
        elif ch == "E":
            s.pxs([(x0, 25), (x0, 26), (x0, 27), (x0, 28), (x0 + 1, 25), (x0 + 2, 25), (x0 + 1, 27),
                   (x0 + 1, 28), (x0 + 2, 28)], "wh")
        elif ch == "A":
            s.pxs([(x0, 26), (x0, 27), (x0, 28), (x0 + 1, 25), (x0 + 2, 26), (x0 + 2, 27), (x0 + 2, 28),
                   (x0 + 1, 27)], "wh")
        elif ch == "T":
            s.pxs([(x0, 25), (x0 + 1, 25), (x0 + 2, 25), (x0 + 1, 26), (x0 + 1, 27), (x0 + 1, 28)], "wh")
    # nudge lettering with bounce
    if b:
        a = s.im.crop((55, 24, 76, 30))
        s.rect(55, 24, 76, 30, "ru3")
        s.rect(55, 24 + 1, 76, 24 + 1, "ru4")
        s.paste(a, 55, 25)
    # grille + spiked bumper + pig skull ornament
    s.rect(92, 24 + b, 96, 36 + b, "me1")
    for y in range(25, 36, 2):
        s.rect(93, y + b, 95, y + b, "me0")
    s.rect(88, 37 + b, 99, 39 + b, "me2")
    for x in range(89, 99, 3):
        s.poly([(x, 37 + b), (x + 1, 37 + b), (x + 2, 34 + b)], "me3")
    s.circ(90, 19 + b, 3, "bo2")
    s.rect(92, 18 + b, 95, 21 + b, "bo2")
    s.px(89, 18 + b, "ol")
    s.px(94, 19 + b, "ol")
    s.px(94, 20 + b, "ol")
    s.px(95, 22 + b, "bo1")
    # wheels (spin by swapping the hub pattern)
    for cx in (22, 80):
        s.circ(cx, 39, 8, "ol")
        s.circ(cx, 39, 6, "me0")
        s.circ(cx, 39, 3, "me2")
        if frame % 2 == 0:
            s.rect(cx - 1, 33, cx + 1, 45, "me1")
        else:
            s.rect(cx - 6, 38, cx + 6, 40, "me1")
        s.circ(cx, 39, 1, "me3")
    # rust specks
    speckle(s, 8, 22, 94, 36, ["ru0", "ru1"], 0.04, seed=frame + 2)
    s.outline("ol")
    return s


def wagon_sheet():
    return sheet([meat_wagon(0), meat_wagon(1)])
