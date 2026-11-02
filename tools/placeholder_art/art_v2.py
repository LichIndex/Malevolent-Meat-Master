"""v0.2 art: modular flamethrower parts, themed tanks and stills, cats, the food
truck, the world map, the production scene and new icons."""
import math
import random
from pix import Spr, blob, cylinder_v, cylinder_h, sheet, speckle, dither_band, C, alpha

# --------------------------------------------------------------------------- arm base + hands
ARM_W, ARM_H = 48, 24
PIVOT = (7, 11)
# mount points (arm-local pixels), mirrored in data/art_manifest.gd
POINTS = {"nozzle": (39, 11), "shroud": (31, 11), "pump": (19, 15), "igniter": (34, 14),
          "filter": (16, 8), "hose_in": (13, 14)}


def arm_base(firing=0):
    s = Spr(ARM_W, ARM_H)
    dx = -1 if firing == 2 else 0
    # meaty arm + bracer
    s.line([(7, 11), (13, 13), (17 + dx, 13)], "pk1", 6)
    s.line([(7, 10), (13, 12), (17 + dx, 12)], "pk2", 4)
    s.line([(8, 9), (13, 10)], "pk3", 1)
    s.rect(12 + dx, 10, 15 + dx, 15, "le1")
    s.rect(12 + dx, 10, 15 + dx, 10, "le2")
    # bare wand: valve block + tube to the nozzle mount
    s.rect(14 + dx, 9, 18 + dx, 14, "me1")
    s.rect(15 + dx, 7, 17 + dx, 8, "rd")
    cylinder_h(s, 17 + dx, 10, 39 + dx, 13, ["me1", "me3", "me2", "me1"])
    s.rect(38 + dx, 9, 39 + dx, 14, "me0")          # nozzle collar
    # spiked pauldron
    s.poly([(3, 6), (4, 1), (6, 6)], "me2")
    s.poly([(7, 5), (9, 1), (10, 6)], "me2")
    s.px(4, 2, "me4")
    s.px(9, 2, "me4")
    s.ell(2, 5, 12, 14, "ru1")
    s.ell(2, 5, 11, 13, "me1")
    s.ell(3, 5, 9, 10, "me2")
    s.ell(4, 6, 6, 8, "me3")
    s.px(8, 11, "ru2")
    s.px(9, 12, "ru3")
    if firing:
        s.px(38 + dx, 10, "fi3")
        s.px(38 + dx, 13, "fi3")
    s.outline("ol")
    return s


def arm_sheet():
    return sheet([arm_base(0), arm_base(1), arm_base(2)])


def hands():
    s = Spr(ARM_W, ARM_H)
    s.rect(17, 10, 21, 15, "pk2")                   # rear grip
    for y in (11, 13):
        s.line([(17, y), (21, y)], "pk1")
    s.px(21, 10, "pk3")
    s.rect(24, 13, 27, 17, "pk2")                   # fore grip
    s.line([(24, 15), (27, 15)], "pk1")
    s.px(27, 13, "pk3")
    s.outline("ol")
    return s


# --------------------------------------------------------------------------- parts
def nozzle(kind):
    if kind == "pinhole":
        s = Spr(13, 8)
        cylinder_h(s, 0, 2, 9, 5, ["br1", "br3", "br2", "br1"])
        cylinder_h(s, 9, 3, 11, 4, ["br2", "br3"])
    elif kind == "bell":
        s = Spr(10, 12)
        cylinder_h(s, 0, 4, 4, 7, ["br1", "br3", "br2", "br1"])
        s.poly([(4, 3), (8, 1), (8, 10), (4, 8)], "br1")
        s.poly([(4, 4), (7, 2), (7, 5), (4, 5)], "br3")
        s.rect(8, 1, 8, 10, "br0")
    elif kind == "fan":
        s = Spr(11, 14)
        cylinder_h(s, 0, 5, 3, 8, ["me1", "me3", "me2", "me1"])
        s.poly([(3, 5), (9, 1), (9, 12), (3, 8)], "me1")
        s.poly([(3, 6), (8, 2), (8, 6)], "me2")
        s.rect(9, 1, 9, 12, "me0")
        s.px(6, 9, "ru2")
    elif kind == "blower":
        s = Spr(14, 18)
        cylinder_h(s, 0, 7, 3, 10, ["ru1", "ru3", "ru2", "ru1"])
        s.poly([(3, 6), (12, 0), (12, 17), (3, 11)], "ru1")
        s.poly([(3, 7), (11, 1), (11, 8), (3, 8)], "ru3")
        s.rect(12, 0, 12, 17, "ru0")
        s.px(8, 12, "ru4")
    else:  # shower
        s = Spr(10, 18)
        cylinder_h(s, 0, 7, 4, 10, ["me1", "me3", "me2", "me1"])
        s.ell(4, 0, 9, 17, "me1")
        s.ell(5, 1, 8, 16, "me2")
        for y in range(3, 15, 3):
            s.px(8, y, "ol")
            s.px(7, y + 1, "ol")
    s.outline("ol")
    return s


NOZZLE_TIPS = {"pinhole": 13, "bell": 10, "fan": 11, "blower": 14, "shower": 10}


def shroud(kind):
    if kind == "tape":
        s = Spr(12, 8)
        cylinder_h(s, 0, 1, 11, 6, ["me2", "me3", "me4", "me3", "me2", "me1"])
        for x in (2, 6, 10):
            s.rect(x, 1, x, 6, "me1")
    elif kind == "radiator":
        s = Spr(14, 10)
        s.rect(0, 1, 13, 8, "me0")
        for x in range(1, 13, 2):
            s.rect(x, 1, x, 8, "me2")
        s.rect(0, 1, 13, 1, "me3")
        s.rect(0, 8, 13, 8, "me1")
    else:  # cryo
        s = Spr(14, 10)
        cylinder_h(s, 0, 1, 13, 8, ["cy1", "cy2", "cy3", "cy2", "cy1", "cy1"])
        speckle(s, 0, 1, 13, 8, ["wh", "cy3"], 0.2, seed=3)
        s.rect(4, 0, 5, 9, "me1")
        s.rect(9, 0, 10, 9, "me1")
    s.outline("ol")
    return s


def pump(kind):
    if kind == "hand":
        s = Spr(8, 8)
        s.rect(3, 0, 4, 2, "me1")
        s.ell(1, 2, 6, 7, "bl1")
        s.ell(1, 2, 5, 6, "bl2")
        s.px(2, 3, "rd2")
    elif kind == "bilge":
        s = Spr(11, 9)
        s.rect(4, 0, 6, 2, "me1")
        cylinder_h(s, 0, 2, 10, 8, ["me1", "me2", "me3", "me2", "me1", "me0"])
        s.rect(1, 3, 3, 7, "yl")
        s.px(2, 5, "ol")
    else:  # turbo
        s = Spr(12, 11)
        s.rect(5, 0, 6, 2, "me1")
        s.circ(6, 6, 4, "me1")
        s.circ(6, 6, 3, "me2")
        for a in range(0, 360, 60):
            r = math.radians(a)
            s.line([(6, 6), (6 + 3 * math.cos(r), 6 + 3 * math.sin(r))], "me0")
        s.px(6, 6, "rd")
    s.outline("ol")
    return s


def igniter(kind):
    if kind == "spark":
        s = Spr(7, 5)
        s.rect(0, 1, 3, 3, "wh")
        s.rect(4, 1, 5, 3, "me2")
        s.px(6, 2, "cy2")
    elif kind == "flare":
        s = Spr(8, 5)
        s.rect(0, 1, 5, 3, "bl2")
        s.rect(0, 1, 5, 1, "rd")
        s.px(6, 2, "fi3")
        s.px(7, 2, "fi2")
    else:  # arc
        s = Spr(9, 7)
        for x in range(0, 6, 2):
            s.ell(x, 1, x + 2, 5, "br2")
            s.px(x + 1, 3, "br0")
        s.line([(6, 3), (7, 1), (8, 4)], "cy3")
    s.outline("ol")
    return s


def filt(kind):
    if kind == "sock":
        s = Spr(7, 7)
        s.rect(1, 0, 4, 5, "wh")
        s.rect(1, 2, 4, 2, "bl2")
        s.rect(3, 5, 6, 6, "wh")
        s.px(2, 4, "kh2")
    elif kind == "charcoal":
        s = Spr(7, 9)
        cylinder_v(s, 1, 1, 5, 8, ["me0", "gp1", "gp2", "gp1", "me0"])
        s.rect(1, 0, 5, 1, "me2")
        s.rect(1, 4, 5, 4, "me1")
    else:  # centrifuge
        s = Spr(10, 10)
        s.circ(5, 5, 4, "me1")
        s.circ(5, 5, 3, "me2")
        s.line([(3, 4), (7, 6)], "tx2")
        s.line([(4, 7), (6, 3)], "tx1")
        s.rect(4, 8, 6, 9, "me0")
    s.outline("ol")
    return s


def chassis(kind):
    if kind == "strap":
        s = Spr(14, 26)
        s.rect(10, 2, 12, 24, "le1")
        s.rect(1, 6, 12, 7, "le1")
        s.rect(1, 18, 12, 19, "le1")
        s.px(11, 6, "br2")
        s.px(11, 18, "br2")
    elif kind == "twin":
        s = Spr(22, 28)
        s.rect(18, 1, 20, 26, "me1")
        s.rect(1, 1, 20, 2, "me1")
        s.rect(1, 25, 20, 26, "me1")
        s.rect(1, 1, 2, 26, "me1")
        s.rect(1, 13, 20, 13, "me0")
        for (x, y) in [(2, 2), (19, 2), (2, 25), (19, 25)]:
            s.px(x, y, "me3")
    else:  # triple
        s = Spr(30, 30)
        s.rect(26, 1, 28, 28, "ru1")
        s.rect(1, 1, 28, 2, "ru1")
        s.rect(1, 27, 28, 28, "ru1")
        s.rect(1, 1, 2, 28, "ru1")
        s.rect(1, 14, 28, 14, "ru0")
        for (x, y) in [(2, 2), (27, 2), (2, 27), (27, 27), (14, 2), (14, 27)]:
            s.px(x, y, "me3")
    s.outline("ol")
    return s


# --------------------------------------------------------------------------- themed tanks (10x24, origin bottom centre)
def tank(fuel):
    s = Spr(12, 26)
    if fuel == "lard":           # greasy oil can
        s.rect(1, 6, 10, 24, "sy1")
        cylinder_v(s, 1, 6, 10, 24, ["sy0", "sy1", "sy2", "sy3", "sy2", "sy1"])
        s.rect(4, 2, 7, 5, "me1")
        s.line([(2, 6), (2, 3), (5, 1)], "me2")
        s.rect(1, 12, 10, 13, "bl1")
        s.px(7, 15, "sy0")
        s.px(8, 18, "sy0")
        s.line([(9, 8), (9, 11)], "mt4")
    elif fuel == "napalm":       # swamp bladder jug
        s.ell(0, 7, 11, 24, "mg1")
        s.ell(0, 7, 10, 22, "mg2")
        s.ell(2, 9, 5, 14, "mg3")
        s.rect(4, 2, 7, 7, "gp1")
        s.line([(7, 3), (10, 1)], "le0")
        s.px(6, 18, "tx2")
        s.px(3, 20, "tx2")
    elif fuel == "thermite":     # ceramic crucible canister
        cylinder_v(s, 1, 5, 10, 24, ["ru0", "ru1", "ru2", "ru3", "ru2", "ru1"])
        s.rect(1, 12, 10, 12, "fi2")
        s.rect(1, 18, 10, 18, "fi1")
        s.rect(3, 2, 8, 4, "me1")
        s.px(5, 1, "fi3")
    elif fuel == "ion":          # glowing battery cell
        cylinder_v(s, 1, 5, 10, 24, ["gp0", "gp1", "gp2", "gp1", "gp0", "gp0"])
        for y in (9, 14, 19):
            s.rect(2, y, 9, y, "cy2")
        s.rect(4, 2, 7, 4, "me2")
        s.px(5, 1, "cy3")
    else:                        # hooch: finned moonshine jug
        s.ell(1, 8, 10, 24, "kh1")
        s.ell(1, 8, 9, 22, "kh2")
        s.rect(4, 3, 7, 8, "kh1")
        s.rect(4, 2, 7, 2, "wd1")
        s.poly([(0, 18), (-1, 24), (2, 22)], "me2")
        s.poly([(11, 18), (12, 24), (9, 22)], "me2")
        for i, x in enumerate((3, 5, 7)):
            s.line([(x, 14), (x + 1, 16)], "ol")
            s.line([(x + 1, 14), (x, 16)], "ol")
    s.outline("ol")
    return s


# --------------------------------------------------------------------------- stills (34x40, origin bottom centre)
def still(fuel):
    s = Spr(36, 40)
    if fuel == "lard":           # rendering kettle over a trash fire
        s.rect(6, 34, 29, 38, "me0")
        s.poly([(8, 34), (12, 28), (16, 34)], "fi1")
        s.poly([(16, 34), (20, 27), (24, 34)], "fi2")
        s.poly([(22, 34), (26, 29), (29, 34)], "fi1")
        s.ell(4, 10, 31, 31, "me0")
        s.ell(4, 10, 30, 29, "me1")
        s.ell(6, 10, 29, 16, "sy2")
        s.ell(9, 11, 18, 14, "sy3")
        s.line([(4, 12), (1, 6), (34, 6), (31, 12)], "me2")
    elif fuel == "napalm":       # bog-gas fermenter
        s.ell(5, 12, 26, 38, "mg0")
        s.ell(6, 13, 25, 36, "mg1")
        s.ell(8, 20, 23, 35, "tx1")
        s.ell(9, 15, 13, 22, "mg3")
        s.rect(13, 4, 18, 12, "mg1")
        s.line([(18, 6), (24, 4), (31, 10), (31, 38)], "le0", 2)
        for (x, y) in [(12, 28), (16, 24), (20, 31)]:
            s.circ(x, y, 1, "tx3")
    elif fuel == "thermite":     # crucible furnace
        s.rect(4, 10, 31, 38, "ru0")
        for y in range(12, 38, 4):
            for x in range(4 + (y // 4 % 2) * 3, 31, 6):
                s.rect(x, y, x + 4, y + 2, "ru1")
        s.rect(10, 22, 25, 33, "bk")
        s.rect(11, 25, 24, 33, "fi1")
        s.rect(13, 28, 22, 33, "fi3")
        s.rect(14, 2, 21, 10, "ru1")
        s.px(17, 0, "fi2")
    elif fuel == "ion":          # capacitor stack
        for i, x in enumerate((5, 14, 23)):
            cylinder_v(s, x, 12 + (i % 2) * 4, x + 7, 38, ["gp0", "gp1", "gp2", "gp1", "gp0"])
            s.rect(x, 20, x + 7, 21, "cy2")
            s.rect(x + 2, 10 + (i % 2) * 4, x + 5, 12 + (i % 2) * 4, "me2")
        s.line([(8, 9), (12, 5), (16, 9), (20, 4), (26, 10)], "cy3")
        s.line([(8, 10), (12, 6), (16, 10)], "cy2")
    else:                        # copper moonshine still
        s.ell(3, 14, 22, 38, "br0")
        s.ell(3, 14, 21, 36, "br1")
        s.ell(5, 16, 11, 24, "br3")
        s.rect(10, 6, 14, 14, "br1")
        s.line([(14, 8), (27, 8), (27, 20)], "br2", 2)
        for y in range(20, 36, 3):
            s.ell(23, y, 32, y + 3, "br2")
        s.rect(26, 35, 30, 38, "kh1")
        s.rect(5, 37, 20, 39, "fi2")
    s.outline("ol")
    return s


# --------------------------------------------------------------------------- cats (24x24, 2 frames: sit, high-five)
CAT_PAL = {
    "long":     {"fur": "ru3", "dark": "ru1", "light": "ru4", "eye": "tx2"},
    "short":    {"fur": "gp2", "dark": "gp1", "light": "gp3", "eye": "yl"},
    "hairless": {"fur": "pk3", "dark": "pk1", "light": "pk4", "eye": "cy2"},
    "mutant":   {"fur": "mg2", "dark": "mg1", "light": "mg3", "eye": "rd"},
}


def cat(kind, paw_up=False):
    p = CAT_PAL[kind]
    s = Spr(26, 26)
    # tail
    s.line([(20, 22), (24, 18), (23, 12)], p["dark"], 2)
    # body
    s.ell(6, 12, 20, 24, p["dark"])
    s.ell(6, 12, 19, 22, p["fur"])
    # head
    s.ell(5, 3, 18, 14, p["dark"])
    s.ell(5, 3, 17, 13, p["fur"])
    s.poly([(6, 5), (7, 0), (10, 4)], p["fur"])
    s.poly([(13, 4), (16, 0), (17, 5)], p["fur"])
    s.px(7, 2, "pk2")
    s.px(15, 2, "pk2")
    # face
    s.rect(8, 7, 9, 8, p["eye"])
    s.rect(13, 7, 14, 8, p["eye"])
    s.px(8, 7, "bk")
    s.px(13, 7, "bk")
    s.px(11, 10, "pk1")
    s.line([(10, 11), (11, 12), (12, 11)], "ol")
    if kind == "long":           # fluffy mane
        for (x, y) in [(4, 10), (5, 13), (18, 10), (17, 13), (6, 14), (16, 14), (11, 14)]:
            s.circ(x, y, 1, p["light"])
        speckle(s, 6, 13, 19, 22, [p["light"]], 0.25, seed=5, only_on=p["fur"])
    elif kind == "short":        # tabby stripes
        for x in (8, 11, 14):
            s.line([(x, 3), (x, 5)], p["dark"])
        for y in (15, 18):
            s.line([(8, y), (17, y)], p["dark"])
    elif kind == "hairless":     # wrinkles
        s.line([(9, 4), (13, 4)], p["dark"])
        s.line([(8, 16), (11, 17)], p["dark"])
        s.line([(14, 17), (17, 16)], p["dark"])
    else:                        # mutant: third eye + tumour
        s.rect(11, 4, 11, 5, "rd")
        s.circ(17, 16, 2, "tf2")
        s.px(16, 15, "tf3")
    # paws
    s.rect(8, 21, 10, 23, p["light"])
    if paw_up:
        s.line([(16, 18), (20, 12), (21, 8)], p["fur"], 3)
        s.ell(19, 5, 23, 9, p["light"])
        s.px(21, 6, "pk2")
    else:
        s.rect(14, 21, 16, 23, p["light"])
    s.outline("ol")
    return s


def cat_sheet(kind):
    return sheet([cat(kind, False), cat(kind, True)])


# --------------------------------------------------------------------------- food truck (100x50, faces right)
def food_truck(frame):
    s = Spr(100, 50)
    b = frame % 2
    for (x, y, r) in [(4, 18, 3), (2, 12, 2)]:
        s.circ(x, y - b, r, (90, 80, 80, 170))
    # smoker stack on the back
    s.rect(8, 6 + b, 12, 20 + b, "me0")
    s.rect(7, 5 + b, 13, 6 + b, "me1")
    # box body
    s.rect(6, 14 + b, 70, 38 + b, "kh2")
    s.rect(6, 14 + b, 70, 16 + b, "kh3")
    s.rect(6, 36 + b, 70, 38 + b, "kh1")
    speckle(s, 6, 14 + b, 70, 38 + b, ["ru2", "kh1"], 0.05, seed=frame + 4)
    # serving window + striped awning
    s.rect(22, 20 + b, 56, 30 + b, "bk")
    s.rect(23, 21 + b, 55, 29 + b, "wd1")
    s.rect(24, 26 + b, 30, 29 + b, "mt3")
    s.rect(33, 25 + b, 38, 29 + b, "mt4")
    s.rect(22, 30 + b, 56, 31 + b, "me2")       # counter
    for x in range(18, 61, 6):
        s.poly([(x, 16 + b), (x + 6, 16 + b), (x + 6, 20 + b), (x, 20 + b)], "rd" if (x // 6) % 2 else "wh")
    # sign
    s.rect(28, 7 + b, 50, 13 + b, "wd2")
    for i, ch in enumerate("BBQ"):
        x0 = 31 + i * 6
        pts = {"B": [(0, 0), (0, 1), (0, 2), (0, 3), (0, 4), (1, 0), (2, 1), (1, 2), (2, 3), (1, 4)],
               "Q": [(0, 1), (0, 2), (0, 3), (1, 0), (2, 1), (2, 2), (1, 4), (2, 4), (2, 3)]}[ch]
        for dx, dy in pts:
            s.px(x0 + dx, 8 + dy + b, "fi3")
    # cab
    s.poly([(70, 14 + b), (84, 14 + b), (92, 26 + b), (70, 26 + b)], "ru2")
    s.poly([(72, 16 + b), (82, 16 + b), (88, 25 + b), (72, 25 + b)], "cy1")
    s.line([(74, 17 + b), (77, 24 + b)], "cy3")
    s.rect(70, 26 + b, 95, 38 + b, "ru3")
    s.rect(70, 26 + b, 95, 27 + b, "ru4")
    s.rect(93, 27 + b, 96, 38 + b, "me1")
    s.rect(88, 39 + b, 99, 40 + b, "me2")
    s.circ(91, 22 + b, 2, "bo2")                 # pig skull ornament
    s.px(90, 21 + b, "ol")
    # wheels
    for cx in (22, 80):
        s.circ(cx, 41, 7, "ol")
        s.circ(cx, 41, 5, "me0")
        s.circ(cx, 41, 2, "me2")
        if frame % 2 == 0:
            s.rect(cx - 1, 36, cx + 1, 46, "me1")
        else:
            s.rect(cx - 5, 40, cx + 5, 42, "me1")
    s.outline("ol")
    return s


def truck_sheet():
    return sheet([food_truck(0), food_truck(1)])


# --------------------------------------------------------------------------- world map (206x200)
def world_map():
    rnd = random.Random(42)
    W, H = 206, 200
    s = Spr(W, H)
    s.rect(0, 0, W - 1, H - 1, "#3a2c22")
    speckle(s, 0, 0, W - 1, H - 1, ["#45352a", "#30241c", "#4e3c2e"], 0.25, seed=3)
    # Rust Flats (NW): rusty plain
    s.ell(4, 8, 90, 92, "#5e3624")
    s.ell(10, 14, 84, 86, "#6e4028")
    speckle(s, 10, 14, 84, 86, ["#8a5030", "#9a4f2a", "#4a2a1c"], 0.18, seed=5, only_on="#6e4028")
    for (x, y) in [(30, 30), (52, 46), (24, 60), (60, 26)]:
        s.rect(x, y, x + 6, y + 3, "#7a7266")    # scrap heaps
        s.px(x + 2, y - 1, "#a09a8e")
    # Glow Crater (NE): a glowing pit
    s.ell(118, 6, 200, 84, "#2a3a1e")
    s.ell(126, 14, 192, 76, "#3a5a26")
    s.ell(138, 24, 180, 66, "#4fbf2a")
    s.ell(146, 32, 172, 58, "#9cff4f")
    s.ell(152, 38, 166, 52, "#e4ffb0")
    # Sewer Delta (SE): dark channels
    s.ell(108, 112, 204, 198, "#1e2436")
    for k in range(5):
        x0 = 112 + k * 14
        s.line([(x0, 120), (x0 + 6, 150), (x0 - 2, 180), (x0 + 8, 196)], "#3a4a7a", 3)
        s.line([(x0, 120), (x0 + 6, 150), (x0 - 2, 180), (x0 + 8, 196)], "#5a6aa0", 1)
    # Outskirts (centre): the Smokehouse
    s.ell(70, 84, 132, 132, "#4a3a2a")
    s.rect(94, 98, 108, 110, "wd1")
    s.poly([(92, 98), (101, 90), (110, 98)], "wd2")
    s.rect(104, 88, 106, 96, "me0")
    for (x, y, r) in [(105, 84, 2), (107, 80, 2)]:
        s.circ(x, y, r, (150, 140, 140, 150))
    # roads (dashed)
    for (a, b) in [((100, 112), (40, 50)), ((100, 112), (157, 45)), ((100, 112), (153, 153))]:
        n = 24
        for i in range(n):
            if i % 2:
                continue
            t0, t1 = i / n, (i + 1) / n
            s.line([(a[0] + (b[0] - a[0]) * t0, a[1] + (b[1] - a[1]) * t0),
                    (a[0] + (b[0] - a[0]) * t1, a[1] + (b[1] - a[1]) * t1)], "#c9b08a")
    # frame
    s.rect(0, 0, W - 1, 1, "wd0")
    s.rect(0, H - 2, W - 1, H - 1, "wd0")
    s.rect(0, 0, 1, H - 1, "wd0")
    s.rect(W - 2, 0, W - 1, H - 1, "wd0")
    return s


# --------------------------------------------------------------------------- production scene (206x200)
def production():
    W, H = 206, 200
    split = 128
    s = Spr(W, H)
    # yard: sky strip + fence + dirt
    sky = ["#73343f", "#9a4a3a", "#c4673a", "#df8f45"]
    for i, c in enumerate(sky):
        s.rect(0, i * 6, split, i * 6 + 5, c)
    s.rect(0, 24, split, H - 1, "#6c503a")
    speckle(s, 0, 24, split, H - 1, ["#5e4532", "#7a5c42", "#4a3426"], 0.08, seed=11)
    for x in range(0, split, 9):
        s.rect(x, 14, x + 2, 26, "wd1")
        s.px(x + 1, 13, "wd2")
    s.rect(0, 17, split, 18, "wd0")
    s.rect(0, 22, split, 23, "wd0")
    for k in range(18):
        x = (k * 37) % split
        y = 30 + (k * 53) % (H - 40)
        s.px(x, y, "#a5865f")
    # shack interior
    x = split
    rnd = random.Random(2)
    while x < W:
        w = rnd.randint(7, 11)
        s.rect(x, 0, x + w, H - 1, rnd.choice(["wd1", "wd2", "wd1"]))
        s.rect(x, 0, x, H - 1, "wd0")
        x += w + 1
    s.rect(split, 0, split + 2, H - 1, "wd0")
    s.rect(split, H - 22, W - 1, H - 1, "wd0")
    for y in range(H - 20, H, 6):
        s.rect(split + 3, y, W - 1, y, "#24170f")
    return s


# --------------------------------------------------------------------------- icons (16x16)
def icon(kind):
    s = Spr(16, 16)
    if kind == "chassis":
        s.rect(2, 1, 4, 14, "me1")
        s.rect(11, 1, 13, 14, "me1")
        s.rect(2, 1, 13, 2, "me1")
        s.rect(2, 13, 13, 14, "me1")
        s.rect(5, 4, 10, 11, "ru2")
    elif kind == "pump":
        s.rect(7, 1, 8, 4, "me1")
        s.ell(3, 4, 12, 14, "bl1")
        s.ell(3, 4, 11, 13, "bl2")
        s.ell(5, 6, 7, 8, "rd2")
    elif kind == "igniter":
        s.rect(1, 6, 7, 9, "wh")
        s.rect(8, 6, 11, 9, "me2")
        s.line([(12, 7), (14, 4), (13, 9), (15, 7)], "cy3")
    elif kind == "filter":
        cylinder_v(s, 4, 2, 11, 14, ["me0", "gp1", "gp2", "gp1", "me0"])
        s.rect(4, 1, 11, 2, "me2")
        s.rect(4, 7, 11, 7, "me1")
    elif kind == "shroud":
        s.rect(1, 6, 14, 9, "me1")
        for x in range(2, 14, 2):
            s.rect(x, 3, x, 12, "me2")
    elif kind == "scrap":
        s.circ(6, 7, 4, "me1")
        s.circ(6, 7, 2, "me0")
        for a in range(0, 360, 45):
            r = math.radians(a)
            s.px(6 + 5 * math.cos(r), 7 + 5 * math.sin(r), "me2")
        s.rect(9, 10, 14, 13, "ru2")
        s.px(13, 11, "ru3")
    elif kind == "bits":
        s.ell(2, 4, 13, 13, "tf1")
        s.ell(2, 4, 12, 12, "tf2")
        s.ell(4, 5, 7, 8, "tf3")
        s.line([(11, 3), (14, 1)], "bo2", 2)
    elif kind == "chem":
        s.rect(6, 1, 9, 5, "me2")
        s.poly([(5, 5), (10, 5), (14, 14), (1, 14)], "cy1")
        s.poly([(4, 9), (11, 9), (13, 13), (2, 13)], "tx2")
        s.px(6, 11, "tx3")
    elif kind == "sprinkles":
        for (x, y, d) in [(3, 3, 1), (8, 2, -1), (12, 5, 1), (4, 9, -1), (9, 8, 1), (12, 12, -1), (5, 13, 1)]:
            s.line([(x, y), (x + 2 * d, y + 2)], "tx2", 2)
            s.px(x, y, "tx3")
    elif kind == "ingredient":
        s.rect(4, 1, 11, 3, "wd2")
        s.rect(3, 4, 12, 14, "cy1")
        s.rect(4, 5, 11, 13, (90, 200, 120, 255))
        s.rect(4, 9, 11, 13, "rd")
        s.px(5, 6, "wh")
    elif kind == "kitchen":
        s.ell(2, 5, 13, 14, "me0")
        s.ell(2, 5, 12, 12, "me1")
        s.ell(3, 5, 12, 8, "mt3")
        s.rect(0, 7, 2, 8, "me1")
        s.rect(13, 7, 15, 8, "me1")
        s.line([(6, 3), (7, 1)], "me3")
        s.line([(10, 3), (9, 1)], "me3")
    elif kind == "freezer":
        s.rect(3, 1, 12, 14, "me3")
        s.rect(3, 6, 12, 6, "me1")
        s.rect(10, 2, 11, 4, "me1")
        s.line([(6, 9), (9, 12)], "cy2")
        s.line([(9, 9), (6, 12)], "cy2")
        s.line([(7, 8), (7, 13)], "cy2")
    elif kind == "pantry":
        s.rect(1, 2, 14, 14, "wd1")
        s.rect(2, 7, 13, 7, "wd3")
        for x, c in [(3, "rd"), (6, "yl"), (9, "tx2"), (12, "wh")]:
            s.rect(x, 3, x + 1, 6, c)
            s.rect(x, 9, x + 1, 12, c)
    elif kind == "shed":
        s.poly([(1, 7), (8, 1), (15, 7)], "ru1")
        s.rect(2, 7, 13, 14, "wd2")
        s.rect(6, 9, 9, 14, "wd0")
    elif kind == "catnip":
        s.rect(5, 11, 10, 14, "ru2")
        for (x, y) in [(7, 9), (5, 6), (9, 5), (7, 3), (4, 3), (10, 8)]:
            s.ell(x - 2, y - 1, x + 1, y + 1, "mg2")
        s.px(7, 2, "mg3")
    elif kind == "smoker":
        cylinder_v(s, 3, 5, 12, 14, ["me0", "me1", "me2", "me1", "me0"])
        s.rect(5, 1, 7, 5, "me0")
        s.rect(5, 9, 10, 11, "fi2")
    elif kind == "counter":
        s.rect(1, 3, 14, 13, "kh2")
        s.rect(3, 5, 12, 10, "bk")
        for x in range(1, 15, 3):
            s.rect(x, 1, x + 1, 3, "rd" if x % 2 else "wh")
        s.rect(2, 10, 13, 11, "me2")
    elif kind == "cat":
        from PIL import Image
        return cat("short").im.crop((3, 0, 21, 18)).resize((16, 16), Image.NEAREST)
    elif kind == "rust":
        s.circ(7, 7, 6, "ru1")
        s.circ(7, 7, 4, "ru3")
        s.rect(6, 1, 8, 13, "ru0")
        s.rect(1, 6, 13, 8, "ru0")
        s.circ(7, 7, 2, "me2")
    elif kind == "glow":
        s.circ(7, 7, 6, "tx1")
        s.circ(7, 7, 4, "tx2")
        s.circ(7, 7, 2, "tx3")
        for a in range(0, 360, 60):
            r = math.radians(a)
            s.px(7 + 7 * math.cos(r), 7 + 7 * math.sin(r), "tx2")
    elif kind == "sewer":
        s.poly([(1, 10), (3, 3), (6, 7), (8, 1), (10, 7), (13, 3), (14, 10)], "br2")
        s.rect(1, 10, 14, 13, "br1")
        s.px(4, 11, "cy2")
        s.px(8, 11, "rd")
        s.px(11, 11, "cy2")
    elif kind == "sauce":
        s.rect(6, 1, 9, 4, "wh")
        s.poly([(5, 4), (10, 4), (12, 8), (12, 14), (3, 14), (3, 8)], "bl2")
        s.rect(4, 9, 11, 12, "kh3")
        s.px(6, 10, "bl1")
    elif kind == "neutral":
        s.circ(7, 7, 6, "kh1")
        s.circ(7, 7, 4, "kh2")
        s.rect(5, 5, 9, 9, "wd1")
    elif kind == "heat":
        s.rect(6, 1, 9, 11, "me3")
        s.rect(7, 4, 8, 11, "rd")
        s.circ(7, 12, 3, "rd")
        s.circ(7, 12, 1, "rd2")
    elif kind == "expand":
        s.rect(6, 1, 9, 14, "tx2")
        s.rect(1, 6, 14, 9, "tx2")
    elif kind == "lock":
        s.rect(3, 7, 12, 14, "me1")
        s.line([(5, 7), (5, 3), (10, 3), (10, 7)], "me2", 2)
        s.rect(7, 9, 8, 12, "ol")
    s.outline("ol")
    return s


V2_ICONS = ["chassis", "pump", "igniter", "filter", "shroud", "scrap", "bits", "chem", "sprinkles",
            "ingredient", "kitchen", "freezer", "pantry", "shed", "catnip", "smoker", "counter", "cat",
            "rust", "glow", "sewer", "sauce", "neutral", "heat", "expand", "lock"]


def spot_frame():
    """Dashed 'build here' frame (9-slice, saved at 3x)."""
    s = Spr(12, 12)
    s.rect(1, 1, 10, 10, alpha("#000000", 90))
    for i in range(0, 12):
        if (i // 2) % 2 == 0:
            for (x, y) in [(i, 0), (i, 11), (0, i), (11, i)]:
                s.px(x, y, "kh3")
    return s
