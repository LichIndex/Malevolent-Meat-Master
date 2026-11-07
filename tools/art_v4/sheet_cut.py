#!/usr/bin/env python3
"""v0.8.7: the MEAT truck, the pig and the tanks, cut out of Brian's pixel-art sheet
(tools/art_v4/ref/pig_sheet_mj.png: the truck with the pig on its roof, then the pig Standing, in a
Holding Pose with no rifle, and Dead). Coordinates are pixels of that sheet (1024 x 572).

  truck   assets/sprites/env/meat_truck.png, at TRUCK_K of the sheet's size (its tanks are the game's).
          The tanks, the hose, the chair and the pig on the roof are cut away above the roof line;
          the cab's spikes and roof vent stay. The cat chef stays in his window.
  pig     scaled by K. player_body: idle (the Holding Pose without his reaching arm), blink (the
          same), hurt (a red flash), dead, stand (the Standing render; spare). player_forearm: the
          reaching arm and its fist, turned about its shoulder so the fist stays on the gun.
          player_hands: the fist at his chest that holds the grip, drawn over the gun.
  tank    assets/sprites/rig/rig_tank.png: the sheet's first tank in the rig's four greys (the
          shader paints them in the fuel's colour), the sight glass kept as glass.
Run after rig_parts.py (it writes its own rig_tank.png).

  python3 tools/art_v4/sheet_cut.py        # writes the PNGs and prints the manifest numbers
"""
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "tools", "art_v4", "ref", "pig_sheet_mj.png")
ENV = os.path.join(ROOT, "assets", "sprites", "env")
PLAYER = os.path.join(ROOT, "assets", "sprites", "player")
RIG = os.path.join(ROOT, "assets", "sprites", "rig")

# ---- the truck
TRUCK_BOX = (28, 0, 646, 341)        # above the ground line under its tyres
TRUCK_HOLES = [(580, 140, 606, 162), (170, 308, 425, 341), (52, 336, 72, 341), (214, 110, 236, 125)]
TRUCK_K = 0.85                       # so the whole of its side fits under the roof line (tyres on screen)
TANKS_FROM_X = 316                   # from here right, everything above the roof goes (tanks, hose, chair, pig)
ROOF_Y = 125                         # the roof's top
DECK_X, DECK_Y = 498, 131            # the rear deck (where he sat): its top
PIG_SPOT = (566, 131)                # where the pig stands: the deck, under where his chair was
EXHAUST = (597, 282)                 # low on the back, over the bumper: the engine's smoke
TAIL = (600, 300)                    # the back of the body
FRONT = (34, 318)                    # the front bumper

# ---- the pig
K = 0.70                             # sheet px -> game px (he comes out ~133 px tall)
HOLD_BOX = (380, 348, 530, 542)      # the Holding Pose
HOLD_FEET = (440, 541)
STAND_BOX = (100, 348, 222, 542)
STAND_FEET = (160, 541)
DEAD_BOX = (670, 470, 912, 542)
FRAME = (256, 144)
ORIGIN = (128, 141)                  # his feet in the frame
GRIP = (455, 428)                    # the fist at his chest: the gun turns about it
FIST = (513, 422)                    # the reaching fist
# the reaching arm: right of the line from the shoulder's top to the elbow's underside
ARM_CUT = [(478, 396), (467, 447)]
ARM_TOP = 403                        # the shoulder's top above this stays on the body
ARM_OVERLAP = 3                      # the arm's sprite reaches this far back over the cut
SHOULDER = (474, 422)                # the arm turns about this point on the cut
CHEST_FIST = (447, 418, 463, 439)    # the fist at his chest, drawn over the gun

# ---- the tank
TANK_BOX = (316, 20, 353, 126)       # the first tank (no hose on it)
TANK_RIGHT = 351                     # the next tank starts here
GLASS = (329, 66, 340, 120)          # its sight glass (kept as glass, not recoloured)
TANK_LEVELS = (22, 46, 70, 104)      # brightness steps: outline | shadow | base | light | highlight
TANK_FRAME = (36, 104)               # rig_parts.py's manifest entry for rig_tank says the same
TANK_ORIGIN = (18, 103)
GREYS = (77, 128, 179, 230)
OUTLINE = (20, 14, 16)


def load():
    return np.array(Image.open(SRC).convert("RGB")).astype(np.int16)


def paper(rgb):
    """The sheet's white background (and its antialiased edge), joined to the box's border."""
    lo = rgb.min(axis=2)
    sat = rgb.max(axis=2) - lo
    pale = (lo > 200) & (sat < 40)
    lab, _ = ndimage.label(pale)
    edge = np.zeros(pale.shape, bool)
    edge[0, :] = edge[-1, :] = edge[:, 0] = edge[:, -1] = True
    touching = np.unique(lab[edge & pale])
    bg = np.isin(lab, touching[touching > 0])
    # the pale fringe where the art's outline was blended into the paper
    fringe = (lo > 120) & (sat < 48)
    for _ in range(2):
        bg |= ndimage.binary_dilation(bg) & fringe
    return bg


def rgba(rgb, keep):
    out = np.zeros(rgb.shape[:2] + (4,), np.uint8)
    out[..., :3] = np.clip(rgb, 0, 255)
    out[..., 3] = np.where(keep, 255, 0)
    return out


def cut(src, box):
    x0, y0, x1, y1 = box
    sub = src[y0:y1, x0:x1]
    return sub, paper(sub)


def poly(shape, pts, off):
    m = Image.new("L", (shape[1], shape[0]), 0)
    ImageDraw.Draw(m).polygon([(x - off[0], y - off[1]) for x, y in pts], fill=255)
    return np.array(m) > 0


def scale(arr, k):
    """Premultiplied Lanczos down to k, then a hard alpha (pixel edges)."""
    img = Image.fromarray(arr, "RGBA")
    w, h = img.size
    s = img.convert("RGBa").resize((max(1, round(w * k)), max(1, round(h * k))), Image.LANCZOS).convert("RGBA")
    a = np.array(s)
    a[..., 3] = np.where(a[..., 3] > 120, 255, 0)
    return Image.fromarray(a, "RGBA")


def place(img, src_anchor, box, dst_anchor, frame, k=K):
    """img (cut from box, scaled by k) into a frame with src_anchor (sheet px) at dst_anchor."""
    canvas = Image.new("RGBA", frame, (0, 0, 0, 0))
    ox = round(dst_anchor[0] - (src_anchor[0] - box[0]) * k)
    oy = round(dst_anchor[1] - (src_anchor[1] - box[1]) * k)
    canvas.alpha_composite(img, (max(0, ox), max(0, oy)), (max(0, -ox), max(0, -oy)))
    return canvas


def at(p, src_anchor, dst_anchor, k=K):
    return (round(dst_anchor[0] + (p[0] - src_anchor[0]) * k, 1), round(dst_anchor[1] + (p[1] - src_anchor[1]) * k, 1))


def truck(src):
    sub, bg = cut(src, TRUCK_BOX)
    x0, y0 = TRUCK_BOX[:2]
    H, W = bg.shape
    yy, xx = np.mgrid[0:H, 0:W]
    X, Y = xx + x0, yy + y0
    roof = (X >= TANKS_FROM_X) & (X < DECK_X) & (Y < ROOF_Y)
    deck = (X >= DECK_X) & (Y < DECK_Y)
    # paper the flood can't reach: under the body between the tyres, inside the deck's strut, between the cab's spikes
    lo = sub.min(axis=2)
    sat = sub.max(axis=2) - lo
    for bx0, by0, bx1, by1 in TRUCK_HOLES:
        inside = (X >= bx0) & (X < bx1) & (Y >= by0) & (Y < by1)
        hole = inside & (lo > 120) & (sat < 48)
        bg = bg | ndimage.binary_dilation(hole) & inside & (lo > 100) & (sat < 60)
    keep = ~bg & ~roof & ~deck
    lab, n = ndimage.label(keep)                       # crumbs the cut left behind
    sizes = ndimage.sum(keep, lab, range(1, n + 1))
    keep = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= 12])
    img = Image.fromarray(rgba(sub, keep), "RGBA")
    bb = img.getbbox()
    img = scale(np.array(img.crop(bb)), TRUCK_K)
    img.save(os.path.join(ENV, "meat_truck.png"))
    o = (x0 + bb[0], y0 + bb[1])
    rel = lambda p: (round((p[0] - o[0]) * TRUCK_K, 1), round((p[1] - o[1]) * TRUCK_K, 1))
    print('meat_truck: size %s origin %s exhaust %s tail %s front %s roof %s' % (img.size, rel(PIG_SPOT), rel(EXHAUST), rel(TAIL), rel(FRONT), rel((PIG_SPOT[0], ROOF_Y))))


def pig(src):
    sub, bg = cut(src, HOLD_BOX)
    body_keep = ~bg
    off = HOLD_BOX[:2]
    (ax, ay), (bx, by) = ARM_CUT
    H, W = bg.shape
    yy, xx = np.mgrid[0:H, 0:W]
    X, Y = xx + off[0], yy + off[1]
    side = (bx - ax) * (Y - ay) - (by - ay) * (X - ax)   # < 0: right of the line (going down)
    right = side < 0
    band = (Y >= ARM_TOP) & (Y <= ARM_CUT[1][1] + 1)
    arm = body_keep & right & band
    side2 = (bx - ax) * (Y - ay) - (by - ay) * (X + ARM_OVERLAP - ax)
    arm_wide = body_keep & (side2 < 0) & band
    lab, n = ndimage.label(arm_wide)                   # just the arm (no slivers of apron)
    arm_wide = lab == (int(np.argmax(ndimage.sum(arm_wide, lab, range(1, n + 1)))) + 1)
    body = body_keep & ~arm
    full = rgba(sub, body)
    body_img = scale(full, K)

    f0 = place(body_img, HOLD_FEET, HOLD_BOX, ORIGIN, FRAME)
    hurt = Image.blend(f0, Image.new("RGBA", f0.size, (255, 60, 50, 255)), 0.35)
    hurt.putalpha(f0.getchannel("A"))

    ssub, sbg = cut(src, STAND_BOX)
    stand = place(scale(rgba(ssub, ~sbg), K), STAND_FEET, STAND_BOX, ORIGIN, FRAME)

    dsub, dbg = cut(src, DEAD_BOX)
    dimg = scale(rgba(dsub, ~dbg), K)
    dbb = dimg.getbbox()
    dimg = dimg.crop(dbb)
    dead = Image.new("RGBA", FRAME, (0, 0, 0, 0))
    dead.alpha_composite(dimg, (ORIGIN[0] - 15 - dimg.width // 2, ORIGIN[1] + 1 - dimg.height))

    sheet = Image.new("RGBA", (FRAME[0] * 5, FRAME[1]), (0, 0, 0, 0))
    for i, fr in enumerate([f0, f0, hurt, dead, stand]):
        sheet.alpha_composite(fr, (i * FRAME[0], 0))
    sheet.save(os.path.join(PLAYER, "pigman_body.png"))

    # the reaching arm: its own sprite, origin at the shoulder
    arm_img = scale(rgba(sub, arm_wide), K)
    abb = arm_img.getbbox()
    arm_img = arm_img.crop(abb)
    arm_img.save(os.path.join(PLAYER, "pigman_forearm.png"))
    sh = ((SHOULDER[0] - off[0]) * K - abb[0], (SHOULDER[1] - off[1]) * K - abb[1])
    fist = ((FIST[0] - off[0]) * K - abb[0], (FIST[1] - off[1]) * K - abb[1])

    # the fist at his chest: over the gun, centred on the grip
    x0, y0, x1, y1 = CHEST_FIST
    m = np.zeros(bg.shape, bool)
    m[y0 - off[1]:y1 - off[1], x0 - off[0]:x1 - off[0]] = True
    ell = Image.new("L", (W, H), 0)
    ImageDraw.Draw(ell).ellipse([x0 - off[0] - 1, y0 - off[1] - 1, x1 - off[0], y1 - off[1]], fill=255)
    m &= np.array(ell) > 0
    hands = scale(rgba(sub, m & body_keep), K)
    hbb = hands.getbbox()
    hands = hands.crop(hbb)
    hands.save(os.path.join(PLAYER, "pigman_hands.png"))
    hg = ((GRIP[0] - off[0]) * K - hbb[0], (GRIP[1] - off[1]) * K - hbb[1])

    print("player_body: frame %s origin %s grip (pivot) %s shoulder %s fist %s" % (
        FRAME, ORIGIN, at(GRIP, HOLD_FEET, ORIGIN), at(SHOULDER, HOLD_FEET, ORIGIN), at(FIST, HOLD_FEET, ORIGIN)))
    print("player_forearm: size %s origin (shoulder) (%.1f, %.1f) fist (%.1f, %.1f)" % (arm_img.size, sh[0], sh[1], fist[0], fist[1]))
    print("player_hands: size %s origin (grip) (%.1f, %.1f)" % (hands.size, hg[0], hg[1]))
    print("body bbox %s, stand bbox %s, dead size %s" % (f0.getbbox(), stand.getbbox(), dimg.size))


def tank(src):
    sub, bg = cut(src, TANK_BOX)
    keep = ~bg
    keep[:, TANK_RIGHT - TANK_BOX[0]:] = False                         # the next tank's edge
    lab, n = ndimage.label(keep)
    sizes = ndimage.sum(keep, lab, range(1, n + 1))
    keep = lab == (int(np.argmax(sizes)) + 1)
    lum = sub.mean(axis=2)
    out = np.zeros(keep.shape + (4,), np.uint8)
    gx0, gy0, gx1, gy1 = [v - o for v, o in zip(GLASS, TANK_BOX[:2] * 2)]
    glass = np.zeros(keep.shape, bool)
    glass[gy0:gy1, gx0:gx1] = True
    glass &= keep & (lum > 80)
    level = np.digitize(lum, TANK_LEVELS)                               # 0 = outline, 1-4 = the greys
    for i, g in enumerate(GREYS):
        out[keep & ~glass & (level == i + 1), :3] = g
    out[keep & ~glass & (level == 0), :3] = OUTLINE
    out[glass, :3] = np.clip(sub[glass], 0, 255)
    out[..., 3] = np.where(keep, 255, 0)
    img = Image.fromarray(out, "RGBA")
    bb = img.getbbox()
    img = img.crop(bb)
    frame = Image.new("RGBA", TANK_FRAME, (0, 0, 0, 0))
    frame.alpha_composite(img, (TANK_ORIGIN[0] - img.width // 2, TANK_ORIGIN[1] + 1 - img.height))
    frame.save(os.path.join(RIG, "rig_tank.png"))
    print("rig_tank: %s from %s (fits %s)" % (img.size, bb, TANK_FRAME))


def main():
    src = load()
    truck(src)
    pig(src)
    tank(src)


if __name__ == "__main__":
    main()
