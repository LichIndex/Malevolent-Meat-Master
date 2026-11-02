"""Wasteland mutants. All face LEFT (they walk toward the pig on the left).
Each returns a 4-frame walk sheet."""
from pix import Spr, blob, cylinder_v, cylinder_h, sheet, speckle

SWING = [2, 0, -2, 0]
BOB = [0, 1, 0, 1]


# ---------------------------------------------------------------------------
def shambler(p):
    s = Spr(32, 32)
    sw, b = SWING[p], BOB[p]
    # back leg
    s.line([(17, 22 + b), (17 - sw, 28), (17 - sw, 29)], "mg1", 2)
    s.rect(15 - sw, 29, 18 - sw, 30, "kh0")
    # back arm
    s.line([(16, 14 + b), (11 + sw // 2, 19 + b), (8 + sw // 2, 23 + b)], "mg1", 2)
    # hunched torso
    blob(s, 10, 11 + b, 24, 25 + b, "mg1", "mg2", "mg3")
    for x, y in [(17, 11), (20, 12), (22, 14)]:
        s.px(x, y + b, "mg4")                               # spine bumps
    # rags
    s.poly([(11, 18 + b), (24, 17 + b), (25, 25 + b), (22, 23 + b), (20, 26 + b),
            (17, 23 + b), (14, 26 + b), (12, 23 + b)], "kh1")
    s.line([(12, 19 + b), (23, 18 + b)], "kh2")
    s.px(19, 21 + b, "bl1")
    # front leg
    s.line([(14, 22 + b), (14 + sw, 28), (14 + sw, 29)], "mg2", 2)
    s.rect(12 + sw, 29, 15 + sw, 30, "kh1")
    # lumpy head, pushed forward
    blob(s, 3, 6 + b, 15, 18 + b, "mg1", "mg2", "mg3", "mg4")
    s.circ(11, 7 + b, 1, "tf2")                             # pustules
    s.px(13, 10 + b, "tf2")
    s.px(11, 6 + b, "tf3")
    # big bulging eye + tiny eye
    s.ell(5, 9 + b, 9, 13 + b, "sy3")
    s.rect(6, 10 + b, 7, 12 + b, "bk")
    s.px(8, 10 + b, "wh")
    s.px(10, 12 + b, "rd")
    # gaping mouth
    s.poly([(3, 14 + b), (10, 15 + b), (8, 18 + b), (3, 17 + b)], "bl0")
    for x in range(4, 9, 2):
        s.px(x, 15 + b, "bo2")
        s.px(x + 1, 17 + b, "bo1")
    s.px(5, 18 + b, "mg3")                                  # drool
    # front arm, reaching
    s.line([(12, 15 + b), (7 - sw // 2, 20 + b), (4 - sw // 2, 24 + b)], "mg2", 2)
    s.px(3 - sw // 2, 25 + b, "bo1")
    s.px(5 - sw // 2, 25 + b, "bo1")
    s.outline("ol")
    return s


# ---------------------------------------------------------------------------
def skitter(p):
    s = Spr(30, 20)
    b = BOB[p]
    legs = [(11, 1), (16, -1), (21, 1)]
    ph = [2, 0, -2, 0][p]
    # far legs
    for i, (x, d) in enumerate(legs):
        o = ph * d
        s.line([(x + 1, 11 + b), (x - 1 + o, 15), (x - 2 + o, 17)], "tf0", 1)
    # tail
    s.line([(24, 10 + b), (27, 7 + b), (28, 3 + b), (27, 1 + b)], "tf1", 1)
    # body
    blob(s, 8, 5 + b, 26, 14 + b, "tf1", "tf2", "tf3")
    speckle(s, 12, 5 + b, 25, 10 + b, ["le1", "le2"], 0.35, seed=p + 9, only_on="tf2")
    for x in range(12, 24, 3):
        s.px(x, 13 + b, "tf0")                              # ribs
    # head
    blob(s, 1, 4 + b, 12, 13 + b, "tf1", "tf2", "tf3")
    s.poly([(0, 10 + b), (8, 11 + b), (7, 14 + b), (1, 13 + b)], "bl0")   # jaw
    for x in range(1, 7, 2):
        s.px(x, 11 + b, "bo2")
        s.px(x + 1, 13 + b, "bo2")
    for x in (3, 5, 7):
        s.px(x, 7 + b, "rd")                                # three eyes
    s.px(4, 6 + b, "yl")
    s.poly([(9, 5 + b), (12, 0 + b), (12, 6 + b)], "tf1")   # ear
    # near legs
    for i, (x, d) in enumerate(legs):
        o = -ph * d
        s.line([(x, 12 + b), (x - 2 + o, 16), (x - 3 + o, 18)], "tf1", 1)
        s.px(x - 3 + o, 18, "bo1")
    s.outline("ol")
    return s


# ---------------------------------------------------------------------------
def glowbag(p):
    s = Spr(34, 36)
    sw, b = SWING[p], BOB[p]
    lean = [0, 0, 1, 0][p]
    # glowing tumour sacs on the back
    for (x0, y0, x1, y1) in [(19, 4, 29, 14), (23, 12, 32, 22), (17, 14, 25, 21)]:
        s.ell(x0, y0 + b, x1, y1 + b, "tx1")
        s.ell(x0 + 1, y0 + b, x1 - 2, y1 - 2 + b, "tx2")
        s.ell(x0 + 2, y0 + 1 + b, x0 + 4, y0 + 3 + b, "tx3")
    # stubby legs
    s.rect(13 - sw // 2, 28, 17 - sw // 2, 33, "sy1")
    s.rect(19 + sw // 2, 28, 23 + sw // 2, 33, "sy0")
    s.rect(12 - sw // 2, 32, 18 - sw // 2, 34, "gp0")
    s.rect(18 + sw // 2, 32, 24 + sw // 2, 34, "gp0")
    # fat hazmat body
    blob(s, 7 + lean, 10 + b, 27 + lean, 31 + b, "sy1", "sy2", "sy3")
    s.rect(9 + lean, 20 + b, 25 + lean, 21 + b, "sy0")            # seam
    s.rect(18 + lean, 23 + b, 21 + lean, 26 + b, "kh1")           # patch
    s.px(19 + lean, 24 + b, "kh0")
    s.poly([(10, 27 + b), (14, 29 + b), (9, 30 + b)], "tx1")      # leak
    # hazard tag
    s.rect(12 + lean, 14 + b, 15 + lean, 17 + b, "yl")
    s.px(13 + lean, 15 + b, "ol")
    s.px(14 + lean, 16 + b, "ol")
    # gas-mask head
    blob(s, 3 + lean, 3 + b, 16 + lean, 16 + b, "gp0", "gp1", "gp2")
    s.circ(6 + lean, 8 + b, 2, "me1")
    s.circ(6 + lean, 8 + b, 1, "tx2")
    s.circ(12 + lean, 8 + b, 2, "me1")
    s.circ(12 + lean, 8 + b, 1, "tx2")
    s.px(6 + lean, 7 + b, "tx3")
    s.px(12 + lean, 7 + b, "tx3")
    cylinder_h(s, 0 + lean, 11 + b, 5 + lean, 15 + b, ["me1", "me3", "me2", "me1"])   # filter
    s.rect(0 + lean, 12 + b, 0 + lean, 14 + b, "me0")
    # arms
    s.line([(10 + lean, 17 + b), (5 + lean + sw // 2, 23 + b)], "sy1", 3)
    s.rect(3 + lean + sw // 2, 23 + b, 6 + lean + sw // 2, 25 + b, "gp1")
    s.outline("ol")
    return s


# ---------------------------------------------------------------------------
def scrapper(p):
    s = Spr(42, 42)
    sw, b = SWING[p], BOB[p]
    # rebar club raised behind
    s.line([(28, 18 + b), (33, 6 + b), (35, 1 + b)], "ru1", 2)
    s.px(34, 2 + b, "ru3")
    s.px(35, 0 + b, "me1")
    # back leg
    s.rect(23 - sw, 30, 28 - sw, 37, "gp1")
    s.rect(22 - sw, 36, 29 - sw, 39, "me0")
    # back arm holding club
    s.line([(26, 16 + b), (30, 19 + b), (29, 17 + b)], "gp1", 4)
    s.rect(27, 15 + b, 31, 19 + b, "gp2")
    # torso
    blob(s, 12, 10 + b, 32, 32 + b, "gp1", "gp2", "gp3")
    # scrap chest plate
    s.poly([(15, 13 + b), (30, 12 + b), (31, 26 + b), (16, 28 + b)], "ru1")
    s.poly([(16, 13 + b), (29, 13 + b), (29, 18 + b), (16, 19 + b)], "ru2")
    s.circ(23, 20 + b, 4, "me2")                                  # hubcap
    s.circ(23, 20 + b, 2, "me3")
    s.px(23, 20 + b, "me0")
    for x, y in [(17, 14), (28, 14), (17, 26), (29, 25)]:
        s.px(x, y + b, "me3")                                     # rivets
    s.rect(14, 28 + b, 31, 31 + b, "le1")                        # belt
    s.rect(21, 28 + b, 23, 31 + b, "me2")
    # front leg
    s.rect(15 + sw, 30, 20 + sw, 37, "gp2")
    s.rect(14 + sw, 31, 21 + sw, 34, "me1")                      # greave
    s.rect(14 + sw, 31, 21 + sw, 31, "me2")
    s.rect(13 + sw, 36, 21 + sw, 39, "me0")
    # bucket helmet
    blob(s, 14, 1 + b, 27, 13 + b, "gp1", "gp2", "gp3")
    cylinder_v(s, 13, 0 + b, 26, 9 + b, ["me1", "me2", "me3", "me2", "me1", "me0"])
    s.rect(12, 9 + b, 27, 10 + b, "me0")
    s.rect(14, 5 + b, 22, 6 + b, "bk")                           # eye slit
    s.rect(15, 5 + b, 16, 5 + b, "rd")
    s.px(19, 6 + b, "rd")
    s.px(24, 3 + b, "ru2")
    s.px(25, 4 + b, "ru1")
    s.ell(12, 10 + b, 20, 15 + b, "gp2")                         # jaw
    s.rect(13, 12 + b, 18, 12 + b, "bo2")
    # STOP-sign shield held in front
    cx, cy = 8, 21 + b
    oct_ = [(cx - 3, cy - 8), (cx + 3, cy - 8), (cx + 7, cy - 4), (cx + 7, cy + 4),
            (cx + 3, cy + 8), (cx - 3, cy + 8), (cx - 7, cy + 4), (cx - 7, cy - 4)]
    s.poly(oct_, "wh")
    inner = [(x * 0.78 + cx * 0.22, y * 0.78 + cy * 0.22) for x, y in oct_]
    s.poly(inner, "bl2")
    s.rect(cx - 4, cy - 1, cx + 4, cy + 1, "wh")                 # suggestion of lettering
    for x in range(cx - 4, cx + 5, 2):
        s.px(x, cy, "bl2")
    s.px(cx + 4, cy - 5, "ru2")
    s.px(cx - 5, cy + 3, "ru1")
    s.px(cx + 2, cy + 6, "ru2")
    s.rect(cx + 7, cy - 1, 15, cy + 1, "gp2")                    # arm behind sign
    s.outline("ol")
    return s


# ---------------------------------------------------------------------------
def hulk(p):
    s = Spr(58, 58)
    sw, b = SWING[p], BOB[p] * 2
    sw2 = sw // 2
    # back leg
    s.ell(32 - sw2, 42, 44 - sw2, 55, "tf1")
    s.rect(31 - sw2, 52, 45 - sw2, 56, "tf0")
    # back arm
    s.ell(40, 22 + b, 52, 44 + b, "tf1")
    # enormous body
    blob(s, 10, 8 + b, 52, 50 + b, "tf1", "tf2", "tf3", "tf4")
    # tumours
    for (x0, y0, r) in [(40, 12, 5), (46, 20, 4), (34, 9, 3), (18, 40, 3), (44, 34, 4)]:
        s.circ(x0, y0 + b, r, "tf2")
        s.circ(x0 - 1, y0 - 1 + b, max(1, r - 2), "tf3")
        s.px(x0 - 2, y0 - 2 + b, "tf4")
    # veins
    s.line([(22, 14 + b), (26, 20 + b), (25, 27 + b), (29, 33 + b)], "tf0")
    s.line([(38, 26 + b), (41, 30 + b)], "tf0")
    # belly mouth
    s.ell(16, 26 + b, 32, 40 + b, "bl0")
    s.ell(18, 28 + b, 30, 37 + b, "bl1")
    for i, x in enumerate(range(17, 32, 2)):
        s.poly([(x, 27 + b + (i % 2)), (x + 1, 27 + b + (i % 2)), (x, 30 + b)], "bo2")
        s.poly([(x, 39 + b), (x + 1, 39 + b), (x + 1, 36 + b)], "bo1")
    s.ell(21, 33 + b, 27, 37 + b, "tf3")                         # tongue
    # bolted plates
    s.poly([(12, 16 + b), (24, 12 + b), (26, 22 + b), (13, 25 + b)], "me1")
    s.poly([(13, 16 + b), (23, 13 + b), (24, 18 + b), (14, 20 + b)], "me2")
    for x, y in [(14, 17), (22, 14), (24, 21), (15, 23)]:
        s.px(x, y + b, "me3")
    s.poly([(34, 40 + b), (46, 38 + b), (47, 46 + b), (35, 48 + b)], "ru1")
    s.poly([(35, 40 + b), (45, 39 + b), (45, 42 + b), (35, 43 + b)], "ru2")
    s.px(36, 41 + b, "me3")
    s.px(44, 46 + b, "me3")
    # tiny head with too many eyes
    blob(s, 8, 2 + b, 22, 14 + b, "tf1", "tf2", "tf3")
    for x, y in [(10, 6), (13, 5), (16, 7), (11, 9), (14, 9)]:
        s.px(x, y + b, "yl")
        s.px(x, y + 1 + b, "bk")
    s.line([(9, 12 + b), (14, 13 + b)], "bl0")
    # front leg
    s.ell(14 + sw2, 42, 26 + sw2, 55, "tf2")
    s.rect(13 + sw2, 52, 27 + sw2, 56, "tf0")
    s.rect(14 + sw2, 46, 25 + sw2, 48, "me1")                    # chain shackle
    # front arm, knuckles dragging
    s.ell(4, 18 + b, 16, 42 + b, "tf1")
    s.ell(4, 18 + b, 14, 40 + b, "tf2")
    s.ell(2 - sw2, 38 + b, 12 - sw2, 47 + b, "tf2")
    s.px(4 - sw2, 45 + b, "bo1")
    s.px(7 - sw2, 46 + b, "bo1")
    s.outline("ol")
    return s


def all_enemy_sheets():
    return {
        "shambler": sheet([shambler(i) for i in range(4)]),
        "skitter": sheet([skitter(i) for i in range(4)]),
        "glowbag": sheet([glowbag(i) for i in range(4)]),
        "scrapper": sheet([scrapper(i) for i in range(4)]),
        "hulk": sheet([hulk(i) for i in range(4)]),
    }
