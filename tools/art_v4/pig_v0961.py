#!/usr/bin/env python3
"""v0.9.61: the new pig man, his truck and the chef cat, cut straight from the hand-made pictures in
art_src/pig_v0961/ (no AI redraw: the backdrop is flooded away and the picture is scaled down once).
The same method as v0.8.7's sheet_cut.py, from far larger sources.

Everything is saved at SS times its size on screen and drawn at 1/SS ("scale" in the manifest), so
the art stays sharp when the UI is enlarged.

  pig     player_body: idle (the Holding Pose without his far arm), blink, hurt (a red flash), dead,
          stand (spare). player_forearm: the far arm, turned about its shoulder so its hand stays on
          the barrel; it is drawn BEHIND the body. player_hands: the fist at his chest, over the grip.
  truck   env/meat_truck.png (the picture with a bare roof rack; the tanks are the game's), and
          env/meat_truck_rail.png: the deck's rail, drawn over the pig's feet.
  cat     env/truck_cat.png: two frames, facing front and looking aside.

  python3 tools/art_v4/pig_v0961.py        # writes the PNGs and prints the manifest numbers
"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "art_src", "pig_v0961")
ENV = os.path.join(ROOT, "assets", "sprites", "env")
PLAYER = os.path.join(ROOT, "assets", "sprites", "player")
SS = 1                                # texture px per screen px (v0.9.62: 1, drawn pixel for pixel like the gun and the mutants; 2 with smoothing came out blurred)

# ---- the pig (coordinates are px of pig_hold.png / pig_stand.png, 1024 x 1024)
PIG_H = 133.0                         # his height on screen, as before
TOP, FEET_Y = 62, 955
K = PIG_H * SS / float(FEET_Y - TOP)  # source px -> texture px
FEET = (470, FEET_Y)                  # the frame's origin
FRAME = (256 * SS, 144 * SS)
ORIGIN = (128 * SS, 141 * SS)
EYE = (603, 131, 8)                   # blink: the eye goes dark
GRIP = (608, 408)                     # the fist at his chest: the gun turns about it
SHOULDER = (665, 405)                 # the far arm turns about this (hidden behind the apron)
FIST = (822, 366)                     # the far hand's palm: it holds the barrel
# the far arm: everything inside this outline (the apron's edge, then round the hand)
ARM = [(652, 374), (668, 410), (688, 450), (702, 480), (712, 494), (760, 502), (912, 442), (912, 278), (700, 330), (672, 352)]
HAND_BOX = (566, 372, 652, 440)       # the fist at his chest, drawn again over the gun's grip
SHADOW_Y = 925                        # below this, the ground shadow is cut away
FEET_X = (398, 548)
# pig_dead.png (1024 x 572)
DEAD_BOX = (80, 90, 960, 512)
DEAD_SHADOW_Y = 425

# ---- the truck (px of truck.png, 1448 x 1086)
TRUCK_SHOWN = 0.40                    # source px -> screen px
TK = TRUCK_SHOWN * SS
TRUCK_BOX = (18, 250, 1416, 1028)
ROOF_LINE = 446                       # the roof's top: above it the rails are open to the sky
PIG_SPOT = (1150, 432)                # where he stands on the rear deck: the truck's origin
RAIL_BOX = (984, 336, 1302, 474)      # the deck's rail and its banner: drawn again over his feet
EXHAUST = (1393, 462)
TAIL = (1404, 900)
FRONT = (24, 1000)
CAT_SILL = (832, 769)                 # the counter's top, mid-window: where the cat's paws rest

# ---- the cat (px of cat_front.png / cat_side.png, 1536 x 1024)
CAT_SHOWN_H = 62.0                    # his height on screen
CAT_FRONT_BOX = (360, 40, 1170, 945)
CAT_SIDE_BOX = (370, 60, 1170, 925)


def cut(path, tol=40, holes=False):
    """The picture with its flat backdrop made clear: everything close to the backdrop's colour and
    joined to the picture's edge goes."""
    src = Image.open(path)
    if src.mode == "RGBA":
        got = np.asarray(src)
        if (got[..., 3] < 8).mean() > 0.05:        # v0.9.62: already cut out (the *_clear.png pictures)
            return got.copy()
    im = src.convert("RGB")
    a = np.asarray(im).astype(np.int32)
    h, w, _ = a.shape
    corners = np.concatenate([a[:12, :12].reshape(-1, 3), a[:12, -12:].reshape(-1, 3), a[-12:, :12].reshape(-1, 3), a[-12:, -12:].reshape(-1, 3)])
    bg = np.median(corners, axis=0)
    near = np.abs(a - bg).sum(axis=2) < tol
    lab, n = ndimage.label(near)
    edge = set(lab[0, :]) | set(lab[-1, :]) | set(lab[:, 0]) | set(lab[:, -1])
    edge.discard(0)
    back = np.isin(lab, list(edge))
    alpha = np.where(back, 0, 255).astype(np.uint8)
    # backdrop caught inside closed shapes (between an arm and the body, in a rail): big clear-coloured holes
    for i in range(1, n + 1):
        if i in edge or not holes:
            continue
        m = lab == i
        if m.sum() > 500:
            alpha[m] = 0
    out = np.dstack([a.astype(np.uint8), alpha])
    return out


def drop_shadow(rgba, y_from, x_keep=None):
    """Clears the dark, colourless ground shadow below y_from (and, with x_keep, everything outside
    that span of x there)."""
    r, g, b = rgba[..., 0].astype(int), rgba[..., 1].astype(int), rgba[..., 2].astype(int)
    shadow = (np.maximum(np.maximum(r, g), b) < 78) & (g >= r - 5)
    rows = np.zeros(rgba.shape[:2], bool)
    rows[y_from:, :] = True
    kill = shadow & rows
    if x_keep is not None:
        out = np.zeros(rgba.shape[:2], bool)
        out[y_from:, :x_keep[0]] = True
        out[y_from:, x_keep[1]:] = True
        kill |= out
    rgba[kill, 3] = 0
    # specks left behind
    lab, n = ndimage.label(rgba[..., 3] > 0)
    if n > 1:
        sizes = ndimage.sum(rgba[..., 3] > 0, lab, range(1, n + 1))
        for i, s in enumerate(sizes):
            if s < 400:
                rgba[lab == i + 1, 3] = 0
    return rgba


def shrink(rgba, k, sharp=110):
    """Scales an RGBA array by k for drawing pixel for pixel: premultiplied Lanczos (no backdrop
    fringe), then an unsharp mask to bring back the edges the shrink softened, and a hard edge
    (a pixel is there or it is not), as the game's other sprites have."""
    im = Image.fromarray(rgba, "RGBA")
    w, h = max(1, round(im.width * k)), max(1, round(im.height * k))
    a = np.asarray(im).astype(np.float32) / 255.0
    pm = np.dstack([a[..., :3] * a[..., 3:4], a[..., 3]])
    chans = [Image.fromarray((pm[..., i] * 255.0).astype(np.uint8)).resize((w, h), Image.LANCZOS) for i in range(4)]
    p = np.dstack([np.asarray(c).astype(np.float32) / 255.0 for c in chans])
    al = p[..., 3]
    rgb = np.where(al[..., None] > 0.02, p[..., :3] / np.maximum(al[..., None], 0.02), 0)
    solid = al >= 0.5
    if solid.any() and not solid.all():
        # spread the figure's colours outward so sharpening at the edge has real colour to work with
        idx = ndimage.distance_transform_edt(al < 0.35, return_distances=False, return_indices=True)
        rgb = rgb[idx[0], idx[1]]
    flat = Image.fromarray((np.clip(rgb, 0, 1) * 255.0 + 0.5).astype(np.uint8), "RGB")
    if sharp > 0:
        flat = flat.filter(ImageFilter.UnsharpMask(radius=0.9, percent=sharp, threshold=1))
    out = np.dstack([np.asarray(flat), np.where(solid, 255, 0).astype(np.uint8)])
    return Image.fromarray(out, "RGBA")


def poly_mask(shape, pts):
    m = Image.new("L", (shape[1], shape[0]), 0)
    ImageDraw.Draw(m).polygon(pts, fill=255)
    return np.asarray(m) > 0


def place(frame, part, src_box_xy, anchor_src, anchor_frame, k):
    """Pastes a shrunk crop so that the source point anchor_src lands on anchor_frame."""
    x = anchor_frame[0] + (src_box_xy[0] - anchor_src[0]) * k
    y = anchor_frame[1] + (src_box_xy[1] - anchor_src[1]) * k
    frame.alpha_composite(part, (int(round(x)), int(round(y))))


def pig():
    hold = drop_shadow(cut(os.path.join(SRC, "pig_hold.png")), SHADOW_Y, FEET_X)
    arm_m = poly_mask(hold.shape, ARM) & (hold[..., 3] > 0)
    body = hold.copy()
    body[arm_m, 3] = 0
    ys, xs = np.nonzero(body[..., 3])
    bx = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)

    def framed(rgba, box, anchor, at=ORIGIN):
        f = Image.new("RGBA", FRAME, (0, 0, 0, 0))
        place(f, shrink(rgba[box[1]:box[3], box[0]:box[2]], K), box, anchor, at, K)
        return f

    idle = framed(body, bx, FEET)
    blink_src = body.copy()
    ex, ey, er = EYE
    yy, xx = np.ogrid[:blink_src.shape[0], :blink_src.shape[1]]
    eye = (xx - ex) ** 2 + (yy - ey) ** 2 <= er * er
    blink_src[eye, :3] = (blink_src[eye, :3].astype(np.float32) * np.array([0.42, 0.30, 0.34])).astype(np.uint8)
    blink = framed(blink_src, bx, FEET)
    h = np.asarray(idle).astype(np.float32)
    h[..., 0] = np.clip(h[..., 0] * 1.25 + 60, 0, 255)
    h[..., 1] *= 0.55
    h[..., 2] *= 0.55
    hurt = Image.fromarray(h.astype(np.uint8), "RGBA")

    dead_src = drop_shadow(cut(os.path.join(SRC, "pig_dead.png")), DEAD_SHADOW_Y)
    ys, xs = np.nonzero(dead_src[..., 3])
    db = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
    dead = framed(dead_src, db, ((db[0] + db[2]) // 2, db[3]), (ORIGIN[0], ORIGIN[1]))

    stand_src = drop_shadow(cut(os.path.join(SRC, "pig_stand.png")), SHADOW_Y, FEET_X)
    ys, xs = np.nonzero(stand_src[..., 3])
    sb = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
    stand = framed(stand_src, sb, FEET)

    sheet = Image.new("RGBA", (FRAME[0] * 5, FRAME[1]), (0, 0, 0, 0))
    for i, f in enumerate([idle, blink, hurt, dead, stand]):
        sheet.paste(f, (FRAME[0] * i, 0))
    sheet.save(os.path.join(PLAYER, "pigman_body.png"))

    # the far arm, with a round of its own skin under the shoulder so no gap opens as it turns
    arm = hold.copy()
    arm[~arm_m, 3] = 0
    ys, xs = np.nonzero(arm[..., 3])
    pad = 34
    ab = (min(xs.min(), SHOULDER[0] - pad), min(ys.min(), SHOULDER[1] - pad), xs.max() + 1, max(ys.max() + 1, SHOULDER[1] + pad))
    under = Image.new("RGBA", (ab[2] - ab[0], ab[3] - ab[1]), (0, 0, 0, 0))
    skin = tuple(int(v) for v in np.median(hold[380:400, 668:690, :3].reshape(-1, 3), axis=0))
    ImageDraw.Draw(under).ellipse((SHOULDER[0] - ab[0] - 30, SHOULDER[1] - ab[1] - 30, SHOULDER[0] - ab[0] + 30, SHOULDER[1] - ab[1] + 30), fill=skin + (255,))
    under.alpha_composite(Image.fromarray(arm[ab[1]:ab[3], ab[0]:ab[2]], "RGBA"))
    fore = shrink(np.asarray(under), K)
    fore.save(os.path.join(PLAYER, "pigman_forearm.png"))
    fo = ((SHOULDER[0] - ab[0]) * K, (SHOULDER[1] - ab[1]) * K)
    ff = ((FIST[0] - ab[0]) * K, (FIST[1] - ab[1]) * K)

    # the fist at his chest
    hb = HAND_BOX
    hand = body[hb[1]:hb[3], hb[0]:hb[2]].copy()
    hh, hw = hand.shape[:2]
    yy, xx = np.ogrid[:hh, :hw]
    soft = ((xx - hw / 2.0) / (hw / 2.0)) ** 2 + ((yy - hh / 2.0) / (hh / 2.0)) ** 2 <= 1.0
    hand[~soft, 3] = 0
    hands = shrink(hand, K)
    hands.save(os.path.join(PLAYER, "pigman_hands.png"))
    ho = ((GRIP[0] - hb[0]) * K, (GRIP[1] - hb[1]) * K)

    def pt(p):
        return (ORIGIN[0] + (p[0] - FEET[0]) * K, ORIGIN[1] + (p[1] - FEET[1]) * K)
    print("# pig: K %.4f, scale %.3f" % (K, 1.0 / SS))
    print('player_body: size (%d, %d) hframes 5 origin (%d, %d)' % (sheet.width, sheet.height, ORIGIN[0], ORIGIN[1]))
    print('  points: shoulder (%.1f, %.1f) arm_shoulder (%.1f, %.1f) fist (%.1f, %.1f)' % (pt(GRIP) + pt(SHOULDER) + pt(FIST)))
    print('player_forearm: size (%d, %d) origin (%.1f, %.1f) fist (%.1f, %.1f)' % (fore.width, fore.height, fo[0], fo[1], ff[0], ff[1]))
    print('player_hands: size (%d, %d) origin (%.1f, %.1f)' % (hands.width, hands.height, ho[0], ho[1]))


def truck():
    t = cut(os.path.join(SRC, "truck_clear.png"), tol=34, holes=True)
    t[TRUCK_BOX[3]:, :, 3] = 0
    # the backdrop seen through the roof's rails: small backdrop-coloured patches above the roof line
    a = t[..., :3].astype(np.int32)
    bg = np.median(a[:12, :12].reshape(-1, 3), axis=0)
    near = (np.abs(a - bg).sum(axis=2) < 34) & (t[..., 3] > 0)
    near[ROOF_LINE:, :] = False
    lab, n = ndimage.label(near)
    sizes = ndimage.sum(near, lab, range(1, n + 1))
    for i, sz in enumerate(sizes):
        if sz >= 30:
            t[lab == i + 1, 3] = 0
    t = drop_shadow(t, 1000)
    b = TRUCK_BOX
    whole = shrink(t[b[1]:b[3], b[0]:b[2]], TK, 70)
    whole.save(os.path.join(ENV, "meat_truck.png"))
    r = RAIL_BOX
    rail = shrink(t[r[1]:r[3], r[0]:r[2]], TK, 70)
    rail.save(os.path.join(ENV, "meat_truck_rail.png"))

    def pt(p):
        return ((p[0] - b[0]) * TK, (p[1] - b[1]) * TK)
    print("# truck: scale %.3f" % (1.0 / SS))
    print('meat_truck: size (%d, %d) origin (%.1f, %.1f)' % ((whole.width, whole.height) + pt(PIG_SPOT)))
    print('  points: exhaust (%.1f, %.1f) tail (%.1f, %.1f) front (%.1f, %.1f) roof (%.1f, %.1f) sill (%.1f, %.1f)' % (pt(EXHAUST) + pt(TAIL) + pt(FRONT) + pt(PIG_SPOT) + pt(CAT_SILL)))
    print('meat_truck_rail: size (%d, %d) origin (%.1f, %.1f)' % (rail.width, rail.height, (PIG_SPOT[0] - r[0]) * TK, (PIG_SPOT[1] - r[1]) * TK))


def cat():
    frames = []
    for name, box in [("cat_front_clear.png", CAT_FRONT_BOX), ("cat_side_clear.png", CAT_SIDE_BOX)]:
        c = cut(os.path.join(SRC, name), tol=36)
        c = c[box[1]:box[3], box[0]:box[2]]
        ys, xs = np.nonzero(c[..., 3])
        c = c[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        frames.append(shrink(c, CAT_SHOWN_H * SS / float(CAT_FRONT_BOX[3] - CAT_FRONT_BOX[1])))
    fw = max(f.width for f in frames) + 4
    fh = max(f.height for f in frames) + 2
    sheet = Image.new("RGBA", (fw * 2, fh), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        sheet.alpha_composite(f, (fw * i + (fw - f.width) // 2, fh - f.height))
    sheet.save(os.path.join(ENV, "truck_cat.png"))
    print("# cat: scale %.3f" % (1.0 / SS))
    print('truck_cat: size (%d, %d) hframes 2 origin (%.1f, %d)' % (sheet.width, sheet.height, fw / 2.0, fh))


if __name__ == "__main__":
    pig()
    truck()
    cat()
