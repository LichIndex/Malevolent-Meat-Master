"""The Malevolent Meat Master himself: a mutant pig butcher with a flamethrower.

Body and flamethrower arm are separate sprites so the arm can rotate to aim.
"""
from PIL import Image
from pix import Spr, blob, cylinder_v, cylinder_h, sheet, speckle, C

BODY_W, BODY_H = 48, 48
SHOULDER = (25, 24)          # where the arm pivot sits on the body sprite

ARM_W, ARM_H = 46, 22
ARM_PIVOT = (7, 10)          # shoulder joint inside the arm sprite
ARM_MUZZLE = (45, 10)        # flame origin inside the arm sprite


def _tanks(s):
    # twin rusty fuel tanks strapped to his back
    for x0 in (3, 8):
        cylinder_v(s, x0, 15, x0 + 5, 36, ["ru1", "ru2", "ru3", "ru4", "ru2", "ru1"])
        s.ell(x0, 13, x0 + 5, 17, "me2")
        s.ell(x0 + 1, 13, x0 + 3, 15, "me3")
        s.ell(x0, 34, x0 + 5, 38, "ru1")
        # hazard stripes
        for x in range(x0, x0 + 6):
            s.px(x, 24, "yl" if (x // 2) % 2 == 0 else "ol")
            s.px(x, 25, "ol" if (x // 2) % 2 == 0 else "yl")
    # valve
    s.rect(11, 10, 12, 13, "me1")
    s.rect(9, 9, 14, 9, "rd")
    # strap
    s.rect(3, 28, 14, 29, "le1")
    s.px(13, 28, "br2")
    # hose up over the shoulder (behind head)
    s.line([(12, 12), (15, 9), (20, 10), (24, 16), (25, 21)], "le0", 2)
    s.line([(13, 11), (16, 9)], "le2")


def _leg(s, x0, dark=False):
    pants = "le1" if dark else "le2"
    pants_d = "le0" if dark else "le1"
    s.rect(x0, 37, x0 + 6, 43, pants)
    s.rect(x0 + 5, 37, x0 + 6, 43, pants_d)
    s.px(x0 + 2, 39, pants_d)
    s.px(x0 + 3, 40, pants_d)
    # cloven hoof boots
    hb = "ol2" if dark else "me0"
    s.rect(x0 - 1, 43, x0 + 7, 46, hb)
    s.rect(x0 - 1, 43, x0 + 7, 43, "me1" if not dark else "le0")
    s.px(x0 + 4, 45, "bk")
    s.px(x0 + 4, 46, "bk")
    if not dark:
        s.px(x0, 44, "me2")


def _torso(s):
    blob(s, 10, 19, 35, 41, "pk1", "pk2", "pk3")
    # butcher's apron, filthy
    s.poly([(21, 22), (33, 23), (35, 30), (36, 41), (17, 41), (18, 30)], "kh2")
    s.poly([(21, 22), (24, 22), (21, 31), (18, 31)], "kh3")
    s.rect(33, 30, 36, 41, "kh1")
    s.line([(21, 22), (25, 19)], "le1", 1)
    s.line([(32, 23), (31, 19)], "le1", 1)
    # blood splatter
    for x, y in [(26, 27), (27, 27), (27, 28), (28, 26), (24, 35), (25, 35), (25, 36), (30, 38),
                 (31, 38), (31, 37), (22, 29), (33, 33), (20, 38), (29, 31), (29, 32)]:
        s.px(x, y, "bl2")
    for x, y in [(27, 29), (25, 37), (31, 39), (29, 33), (20, 39)]:
        s.px(x, y, "bl1")
    # belt + buckle
    s.rect(11, 33, 35, 34, "le0")
    s.rect(27, 32, 30, 35, "br2")
    s.rect(28, 33, 29, 34, "le0")
    # cleaver tucked in the belt at his back
    s.rect(10, 29, 11, 33, "wd2")
    s.rect(8, 34, 14, 38, "me2")
    s.rect(8, 34, 14, 34, "me3")
    s.px(13, 36, "bl2")
    s.px(14, 37, "bl2")
    # belly skin peeking out at the side
    s.rect(14, 26, 17, 31, "pk2")


def _head(s, eye="open"):
    # jowly round head
    blob(s, 17, 4, 38, 24, "pk1", "pk2", "pk3", "pk4")
    s.ell(20, 16, 36, 25, "pk1")
    s.ell(20, 15, 35, 23, "pk2")
    # snout
    s.ell(33, 11, 43, 20, "pk1")
    s.ell(33, 11, 42, 18, "pk3")
    s.ell(40, 11, 45, 19, "pk2")
    s.ell(41, 12, 44, 18, "pk3")
    s.rect(42, 13, 42, 14, "pk0")
    s.rect(42, 16, 42, 17, "pk0")
    s.px(41, 12, "pk4")
    # chin / neck separation
    s.line([(21, 24), (26, 25), (32, 25), (36, 23)], "pk0")
    # manic toothy grin + tusk
    s.poly([(34, 20), (41, 19), (40, 22), (35, 22)], "bl0")
    for x in range(35, 41):
        s.px(x, 20 if x % 2 else 21, "bo2")
    s.rect(38, 17, 39, 20, "bo2")
    s.px(39, 17, "bo3")
    s.px(38, 20, "bo1")
    # ear (torn)
    s.poly([(19, 8), (26, 6), (17, 0)], "pk1")
    s.poly([(20, 7), (24, 6), (18, 2)], "pk0")
    s.px(17, 1, None)
    s.px(18, 0, None)
    # bristly mohawk
    for i, x in enumerate(range(21, 33)):
        h = 2 + (i % 3 == 0) + (i % 2)
        s.rect(x, 4 - h, x, 5, "le0")
    s.rect(21, 4, 32, 5, "le0")
    # goggles pushed up on the forehead
    s.line([(18, 10), (24, 8), (30, 6)], "le0", 1)
    s.circ(29, 6, 2, "me1")
    s.circ(29, 6, 1, "am")
    s.px(28, 5, "am2")
    # scar with stitches
    s.line([(25, 12), (29, 17)], "pk4")
    for x, y in [(25, 13), (27, 14), (28, 16)]:
        s.px(x, y, "pk0")
    # eye
    if eye == "open":
        s.rect(31, 8, 35, 11, "pk0")
        s.rect(32, 9, 34, 10, "wh")
        s.rect(33, 9, 34, 10, "rd")
        s.px(34, 9, "rd2")
        s.line([(29, 6), (36, 9)], "ol")
        s.line([(30, 6), (35, 8)], "ol")
    elif eye == "blink":
        s.line([(31, 9), (35, 9)], "pk0")
        s.line([(30, 7), (35, 8)], "ol")
    elif eye == "hurt":
        s.line([(31, 7), (34, 10)], "ol")
        s.line([(31, 10), (34, 7)], "ol")
        s.rect(36, 20, 40, 22, "bl0")
        s.px(37, 20, "bo2")
    # jowl stubble
    speckle(s, 22, 18, 34, 23, ["pk1"], 0.18, seed=3, only_on="pk2")


def pigman_body(eye="open", tanks=True):
    s = Spr(BODY_W, BODY_H)
    _leg(s, 14, dark=True)
    if tanks:
        _tanks(s)
    _torso(s)
    _leg(s, 23)
    _head(s, eye)
    # shoulder stub (the arm sprite covers this)
    s.ell(21, 21, 29, 28, "pk2")
    s.outline("ol")
    return s


def pigman_dead(tanks=True):
    s = pigman_body("hurt", tanks)
    img = s.im.rotate(90, expand=False)       # lying on his back
    out = Spr(BODY_W, BODY_H)
    # drop the corpse to the ground line
    bbox = img.getbbox()
    out.paste(img, 0, (BODY_H - 1) - bbox[3])
    return out


def pigman_sheet(tanks=True):
    frames = [pigman_body("open", tanks), pigman_body("blink", tanks), pigman_body("hurt", tanks), pigman_dead(tanks)]
    return sheet(frames)


def _arm(firing=0):
    s = Spr(ARM_W, ARM_H)
    dx = -1 if firing == 2 else 0
    # dangling feed hose
    s.line([(13 + dx, 14), (10 + dx, 18), (5, 20), (1, 21)], "le0", 2)
    # upper arm + forearm (meaty)
    s.line([(7, 10), (13, 12), (17 + dx, 12)], "pk1", 6)
    s.line([(7, 9), (13, 11), (17 + dx, 11)], "pk2", 4)
    s.line([(8, 8), (13, 9)], "pk3", 1)
    # leather bracer
    s.rect(12 + dx, 9, 15 + dx, 14, "le1")
    s.rect(12 + dx, 9, 15 + dx, 9, "le2")
    s.px(13 + dx, 11, "br2")
    # flamethrower
    g = dx
    s.rect(14 + g, 9, 18 + g, 14, "me1")                     # rear valve block
    s.rect(15 + g, 7, 17 + g, 8, "rd")                       # valve wheel
    s.px(16 + g, 8, "me0")
    cylinder_h(s, 17 + g, 9, 37 + g, 12, ["me1", "me3", "me2", "me1"])
    cylinder_h(s, 22 + g, 8, 34 + g, 13, ["ru1", "ru3", "ru2", "ru2", "ru1", "ru0"])
    for x in range(24 + g, 34 + g, 3):                        # vent holes
        s.rect(x, 10, x, 11, "ol")
    s.rect(22 + g, 8, 22 + g, 13, "me2")
    s.rect(34 + g, 8, 34 + g, 13, "me2")
    cylinder_h(s, 37 + g, 9, 42 + g, 12, ["br1", "br3", "br2", "br1"])   # brass nozzle
    cylinder_h(s, 42 + g, 8, 44 + g, 13, ["br0", "br2", "br3", "br2", "br1", "br0"])
    s.rect(35 + g, 14, 41 + g, 14, "me1")                     # igniter tube
    s.px(42 + g, 14, "me2")
    # hands: rear grip and fore grip (sausage fingers)
    s.rect(17 + g, 9, 21 + g, 14, "pk2")
    for y in (10, 12):
        s.line([(17 + g, y), (21 + g, y)], "pk1")
    s.px(21 + g, 9, "pk3")
    s.rect(28 + g, 12, 31 + g, 16, "pk2")
    s.line([(28 + g, 14), (31 + g, 14)], "pk1")
    s.px(31 + g, 12, "pk3")
    # spiked pauldron over the shoulder
    s.poly([(3, 5), (4, 0), (6, 5)], "me2")
    s.poly([(7, 4), (9, 0), (10, 5)], "me2")
    s.px(4, 1, "me4")
    s.px(9, 1, "me4")
    s.ell(2, 4, 12, 13, "ru1")
    s.ell(2, 4, 11, 12, "me1")
    s.ell(3, 4, 9, 9, "me2")
    s.ell(4, 5, 6, 7, "me3")
    for x, y in [(3, 10), (7, 12), (10, 8)]:
        s.px(x, y, "me0")
    s.px(8, 10, "ru2")
    s.px(9, 11, "ru2")
    s.px(9, 10, "ru3")
    if firing:
        for x, y, c in [(43 + g, 10, "fi4"), (43 + g, 11, "fi4"), (44 + g, 10, "fi3"),
                        (44 + g, 11, "fi3"), (42 + g, 9, "fi2"), (42 + g, 12, "fi2"),
                        (36 + g, 9, "ru4"), (38 + g, 9, "br3")]:
            s.px(x, y, c)
    s.outline("ol")
    return s


def arm_sheet():
    return sheet([_arm(0), _arm(1), _arm(2)])
