"""v0.9.63: the new gun and rack parts, cut from Brian's two sheets (art_src/parts_v0963) at the size
they are drawn on screen (pixel for pixel, like the pig and the truck) and shown as drawn: steel and
rust, no lane tint ("drawn": true in data/rig_art.gd).

    python3 tools/art_v4/parts_v0963.py            # writes assets/sprites/rig/*.png, patches data/rig_art.gd
                                                   # and writes docs/parts_v0963_map.png (what became what)

What became what:
  gun sheet   horn, fan, shower head  -> the Bell, Fan and Shower nozzles (each on the stepped barrel)
              stepped barrel alone    -> the Pinhole nozzle;  rusty barrel + the horn, bigger -> the Blower
              the three pilot lines with a tip (spark, flame, arc) -> the Spark, Flare and Arc igniters
              trigger grip            -> the gun's body;  turbo -> the Turbo pump
              (the two plain lines and the ribbed canister are not on the gun yet)
  rack sheet  the four frames (1 to 4 bays) and the three upright tanks -> the Loadout picture's rack
              the lying canisters (cyan, ribbed, cloth) -> the Cryo, Radiator and Tape shrouds
"""
import os, re, sys
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(__file__))
from pig_v0961 import shrink

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC = os.path.join(ROOT, "art_src", "parts_v0963")
OUT = os.path.join(ROOT, "assets", "sprites", "rig")
G = {"horn": (24, 366, 315, 515), "fan": (450, 362, 735, 522), "shower": (876, 381, 1210, 509),
     "barrel": (24, 593, 394, 649), "barrel_rust": (450, 596, 820, 646), "line_spark": (882, 587, 1227, 653),
     "line_flame": (24, 674, 383, 767), "line_arc": (450, 688, 814, 766), "line_plain": (876, 721, 1221, 769),
     "line_wire": (24, 851, 387, 910), "grip": (450, 820, 724, 979), "canister": (765, 827, 993, 931), "turbo": (1037, 818, 1214, 938)}
R = {"frame_1": (20, 355, 209, 548), "frame_2": (232, 376, 488, 527), "frame_3": (523, 385, 840, 519), "frame_4": (873, 400, 1230, 501),
     "tank_a": (35, 620, 204, 940), "tank_b": (247, 620, 420, 939), "tank_c": (464, 619, 617, 940),
     "can_ribbed": (967, 625, 1224, 782), "can_cryo": (670, 636, 925, 768), "can_ribbed2": (668, 821, 928, 985), "can_cloth": (965, 829, 1225, 980)}
_sheets = {}


def cut(sheet, box, pad=4):
    if sheet not in _sheets:
        _sheets[sheet] = np.array(Image.open(os.path.join(SRC, sheet + ".png")).convert("RGBA"))
    a = _sheets[sheet]
    x0, y0, x1, y1 = box
    c = a[max(0, y0 - pad):y1 + pad, max(0, x0 - pad):x1 + pad].copy()
    c[c[..., 3] < 40] = 0
    ys, xs = np.nonzero(c[..., 3])
    return c[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def to_w(rgba, w):
    return shrink(rgba, w / float(rgba.shape[1]))


def to_h(rgba, h):
    return shrink(rgba, h / float(rgba.shape[0]))


def canvas(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


TIP = {"bell": 77, "fan": 77, "shower": 78, "pinhole": 81, "blower": 80}
made = {}        # id -> (image, origin, points)
mapping = []     # (label, id)


def put(id_, im, origin, points, label):
    made[id_] = (im, origin, points)
    mapping.append((label, id_))


def nozzle(kind, head, head_len, barrel="barrel", barrel_len=50, label=""):
    """The barrel from the gun to the nozzle point (65 px), the head on its end; origin at the nozzle
    point's 65 px, the tip in the middle of the head's mouth."""
    b = to_w(cut("sheet_gun", G[barrel]), barrel_len) if barrel else None
    hd = to_w(cut("sheet_gun", G[head]), head_len) if head else None
    hh = max(b.height if b else 0, hd.height if hd else 0) + 2
    hh += hh % 2
    tip = TIP[kind]                                 # where the mouth is, as far out as the old nozzle's (the pilot sits past it)
    x_head = (tip + 2 - hd.width) if hd else 0
    w = tip + 3
    c = canvas(w, hh)
    if b:
        c.alpha_composite(b, (0, (hh - b.height) // 2))
    if hd:
        c.alpha_composite(hd, (x_head, (hh - hd.height) // 2))
    put("rig_nozzle_" + kind, c, (65, hh // 2), {"tip": (w - 3, hh // 2)}, label)


def main():
    os.makedirs(OUT, exist_ok=True)
    nozzle("bell", "horn", 35, barrel_len=48, label="Bell nozzle: the horn on the barrel")
    nozzle("fan", "fan", 34, barrel_len=48, label="Fan nozzle: the flat fan on the barrel")
    nozzle("shower", "shower", 38, barrel_len=46, label="Shower nozzle: the shower head on the barrel")
    nozzle("pinhole", None, 0, barrel="barrel", barrel_len=83, label="Pinhole nozzle: the stepped barrel alone")
    nozzle("blower", "horn", 42, barrel="barrel_rust", barrel_len=46, label="Blower nozzle: the rusty barrel, a bigger horn")
    # igniters: a pilot line under the barrel, its tip by the nozzle (origin and pilot point as before)
    for kind, src, tip_frac, label in [("spark", "line_spark", 0.2, "Spark igniter"), ("flare", "line_flame", 0.2, "Flare igniter"), ("arc", "line_arc", 0.25, "Arc igniter")]:
        ln = to_w(cut("sheet_gun", G[src]), 88)
        top = max(0, 13 - int(round(ln.height * tip_frac)))
        c = canvas(95, max(26, top + ln.height + 1))
        c.alpha_composite(ln, (2, top))
        put("rig_igniter_" + kind, c, (-16, 9), {"pilot": (87, 13)}, label + ": the pilot line with its tip")
    grip = to_h(cut("sheet_gun", G["grip"]), 27)
    c = canvas(grip.width + 1, 33)
    c.alpha_composite(grip, (0, 4))
    put("rig_body", c, (9, 11), {"hose_in": (int(grip.width * 0.62), 30)}, "The gun's body: the trigger grip")
    tb = to_w(cut("sheet_gun", G["turbo"]), 24)
    c = canvas(26, max(21, tb.height + 4))
    c.alpha_composite(tb, (1, 3))
    put("rig_pump_turbo", c, (-9, 3), {"hose_in": (5, 13)}, "Turbo pump")
    for kind, src, label in [("cryo", "can_cryo", "Cryo shroud: the glowing canister"), ("radiator", "can_ribbed", "Radiator shroud: the ribbed canister"), ("tape", "can_cloth", "Tape shroud: the cloth-wrapped canister")]:
        cn = to_w(cut("sheet_rack", R[src]), 26)
        hh = cn.height + 2 + (cn.height % 2)
        c = canvas(28, hh)
        c.alpha_composite(cn, (1, (hh - cn.height) // 2))
        put("rig_shroud_" + kind, c, (-57, hh // 2), {}, label)
    # the Loadout picture's rack: a frame for 1 to 4 tanks and three upright tanks (origin bottom-left)
    for n in (1, 2, 3, 4):
        fr = to_w(cut("sheet_rack", R["frame_%d" % n]), 34 + 22 * (n - 1) + 6)
        put("rack_frame_%d" % n, fr, (0, fr.height), {}, "Loadout picture: the rack for %d tank%s" % (n, "" if n == 1 else "s"))
    for k in "abc":
        tk = to_h(cut("sheet_rack", R["tank_" + k]), 64)
        put("rack_tank_" + k, tk, (0, tk.height), {}, "Loadout picture: an upright tank")
    # write the sprites and patch data/rig_art.gd
    path = os.path.join(ROOT, "data", "rig_art.gd")
    s = open(path).read()
    for id_, (im, origin, points) in made.items():
        im.save(os.path.join(OUT, id_ + ".png"))
        pts = ", ".join('"%s": Vector2(%d, %d)' % (k, v[0], v[1]) for k, v in points.items())
        line = '\t"%s": {"path": "res://assets/sprites/rig/%s.png", "size": Vector2(%d, %d), "scale": 1.0, "origin": Vector2(%d, %d), "points": {%s}, "drawn": true},' % (
            id_, id_, im.width, im.height, origin[0], origin[1], pts)
        pat = re.compile(r'^\t"%s": \{.*$' % re.escape(id_), re.M)
        if pat.search(s):
            s = pat.sub(lambda m: line, s)
        else:
            i = s.rindex("}")
            s = s[:i] + line + "\n" + s[i:]
    open(path, "w").write(s)
    # the map: what became what, four times its size
    Z = 4
    rows = [(lab, made[i][0]) for lab, i in mapping]
    W = 900
    H = sum(max(r[1].height * Z, 20) + 14 for r in rows) + 20
    m = Image.new("RGB", (W, H), (38, 34, 40))
    d = ImageDraw.Draw(m)
    y = 12
    for lab, im in rows:
        big = im.resize((im.width * Z, im.height * Z), Image.NEAREST)
        m.paste(big, (16, y), big)
        d.text((16 + 100 * Z + 20, y + max(0, big.height // 2 - 6)), lab, fill=(235, 225, 205))
        y += max(big.height, 20) + 14
    os.makedirs(os.path.join(ROOT, "docs"), exist_ok=True)
    m.save(os.path.join(ROOT, "docs", "parts_v0963_map.png"))
    print("made", len(made))


if __name__ == "__main__":
    main()
