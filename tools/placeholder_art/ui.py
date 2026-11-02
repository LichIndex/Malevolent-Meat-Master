"""9-slice UI skins (rusted scrap metal). Drawn at 1x, saved at 3x."""
from pix import Spr, speckle, C, alpha

UI_SCALE = 3


def panel():
    s = Spr(18, 18)
    s.rect(0, 0, 17, 17, "ol")
    s.rect(1, 1, 16, 16, "ru1")
    s.rect(1, 1, 16, 1, "ru3")
    s.rect(1, 1, 1, 16, "ru2")
    s.rect(1, 16, 16, 16, "ru0")
    s.rect(16, 1, 16, 16, "ru0")
    s.rect(3, 3, 14, 14, "ol")
    s.rect(4, 4, 13, 13, alpha("#1c1412", 240))
    for (x, y) in [(2, 2), (15, 2), (2, 15), (15, 15)]:
        s.px(x, y, "me3")
    speckle(s, 1, 1, 16, 16, ["ru0", "ru2"], 0.12, seed=2, only_on="ru1")
    return s


def inset():
    s = Spr(10, 10)
    s.rect(0, 0, 9, 9, "ol")
    s.rect(1, 1, 8, 8, alpha("#120c0b", 235))
    s.rect(1, 1, 8, 1, alpha("#000000", 255))
    s.rect(1, 8, 8, 8, alpha("#3a2a24", 255))
    return s


def button(state):
    s = Spr(12, 12)
    base = {"normal": ("me1", "me2", "me0", "me3"),
            "hover": ("ru2", "ru3", "ru1", "ru4"),
            "pressed": ("ru1", "ru2", "ru0", "ru3"),
            "disabled": ("gp0", "gp1", "ol2", "gp1")}[state]
    mid, top, bot, hi = base
    s.rect(0, 0, 11, 11, "ol")
    s.rect(1, 1, 10, 10, mid)
    if state == "pressed":
        s.rect(1, 1, 10, 1, bot)
        s.rect(1, 10, 10, 10, top)
    else:
        s.rect(1, 1, 10, 2, top)
        s.rect(1, 9, 10, 10, bot)
        s.px(1, 1, hi)
    for (x, y) in [(2, 3), (9, 3), (2, 8), (9, 8)]:
        s.px(x, y, bot)
    return s


def slot():
    s = Spr(14, 14)
    s.rect(0, 0, 13, 13, "ol")
    s.rect(1, 1, 12, 12, "me0")
    s.rect(2, 2, 11, 11, alpha("#0e0a09", 255))
    s.rect(1, 1, 12, 1, "me1")
    for (x, y) in [(1, 1), (12, 1), (1, 12), (12, 12)]:
        s.px(x, y, "me2")
    return s


def tooltip():
    s = Spr(10, 10)
    s.rect(0, 0, 9, 9, "fi1")
    s.rect(1, 1, 8, 8, alpha("#120c0b", 245))
    return s


def cursor():
    """Crosshair cursor (saved at 2x, hotspot = centre)."""
    s = Spr(17, 17)
    for i in range(17):
        if i < 6 or i > 10:
            s.px(i, 8, "fi3")
            s.px(8, i, "fi3")
    s.px(8, 8, "fi4")
    for (x, y) in [(5, 5), (11, 5), (5, 11), (11, 11)]:
        s.px(x, y, "fi2")
    s.outline("ol")
    return s
