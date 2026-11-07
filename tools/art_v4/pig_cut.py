#!/usr/bin/env python3
"""v0.8.7: the new pig (Brian: "ditch the original pig ... the one from the truck picture is the new
one"), cut out of tools/art_v4/ref/meat_truck_mj.png. A stand-in until clean renders of him alone.

Three sprites, as the game's rig wants them (data/art_manifest.gd):
  player_body   4 frames 144x144, origin (69, 141) at his feet: idle, blink (the same), hurt (a red
                flash), dead (tipped over). Him, arms and hands included, as he stands in the
                picture; the picture's gun past his hands and its dangling hose are cut away.
  player_arm    3 frames 144x72, empty: the modular gun turns about his hands ("shoulder" names
                that pivot now), so there's no arm to swing. Kept so the rig's layout holds.
  player_hands  1 frame 144x72, empty for the same reason.
(Cutting his arm away from his chest left a hole that painting in only smeared; clean renders of him
alone will bring a real swinging arm back.)
Coordinates are pixels of the source image (3104 x 1552).

  python3 tools/art_v4/pig_cut.py        # writes the PNGs and prints the manifest numbers
"""
import os
from collections import deque
import numpy as np
import cv2
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "tools", "art_v4", "ref", "meat_truck_mj.png")
OUT = os.path.join(ROOT, "assets", "sprites", "player")

SCALE = 0.26                       # source px -> game px (he comes out ~120 px tall, like the old pig)
FEET = (1810, 648)                 # his feet: bottom centre
SHOULDER = (1925, 392)             # the aim pivot: his hands
GUN = (1966, 388)                  # the front of what his hands hold: the modular gun bolts on here
# his outline (the chair behind him and the roof under him stay out)
PIG = [(1655, 648), (1655, 335), (1642, 320), (1648, 250), (1668, 212), (1760, 188), (1998, 188),
       (1998, 330), (1966, 336), (1966, 648)]
# the near arm, the hands and the receiver they grip
ARM = [(1705, 314), (1790, 308), (1966, 322), (1966, 456), (1880, 456), (1820, 422), (1705, 398)]
HANDS_FROM_X = 1868
# the gun's hose dangling in front of the apron
HOSE = [(1950, 452), (1972, 452), (1972, 520), (1950, 520)]


def poly_mask(size, pts):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).polygon(pts, fill=255)
    return np.array(m) > 0


def background(rgb, inside):
    """Near-white pixels inside his outline joined to the outside (the white round his head and ears)."""
    from scipy import ndimage
    lo = rgb.min(axis=2)
    sat = rgb.max(axis=2).astype(int) - lo
    pale = (lo > 196) & (sat < 34) & inside
    lab, n = ndimage.label(pale)
    edge = cv2.dilate((~inside).astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
    touching = np.unique(lab[edge & pale])
    return np.isin(lab, touching[touching > 0])


def to_sprite(rgba, anchor_src, anchor_dst, frame):
    """Scale the source-space RGBA by SCALE and put anchor_src at anchor_dst in a frame-size canvas."""
    img = Image.fromarray(rgba, "RGBA")
    W, H = img.size
    small = img.convert("RGBa").resize((round(W * SCALE), round(H * SCALE)), Image.LANCZOS).convert("RGBA")
    # alpha: hard edges (pixel art), a little dilated so dark outlines stay
    a = np.array(small)[:, :, 3]
    small_np = np.array(small)
    small_np[:, :, 3] = np.where(a > 110, 255, 0)
    small = Image.fromarray(small_np, "RGBA")
    canvas = Image.new("RGBA", frame, (0, 0, 0, 0))
    ox = round(anchor_dst[0] - anchor_src[0] * SCALE)
    oy = round(anchor_dst[1] - anchor_src[1] * SCALE)
    canvas.alpha_composite(small, (ox, oy)) if ox >= 0 and oy >= 0 else canvas.paste(small, (ox, oy), small)
    return canvas


def outline(img, col=(20, 14, 16, 255)):
    """A 1 px dark outline round the opaque pixels (the game's sprites all have one)."""
    a = np.array(img)[:, :, 3] > 0
    grown = cv2.dilate(a.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
    ring = grown & ~a
    out = np.array(img)
    out[ring] = col
    return Image.fromarray(out, "RGBA")


def main():
    src = np.array(Image.open(SRC).convert("RGB"))
    H, W = src.shape[:2]
    size = (W, H)
    pig = poly_mask(size, PIG)
    hose = poly_mask(size, HOSE)
    bg = background(src, pig)
    keep = pig & ~bg & ~hose
    body = np.zeros((H, W, 4), np.uint8)
    body[:, :, :3] = src
    body[:, :, 3] = np.where(keep, 255, 0)

    os.makedirs(OUT, exist_ok=True)
    f0 = outline(to_sprite(body, FEET, (69, 141), (144, 144)))
    hurt = Image.blend(f0, Image.new("RGBA", f0.size, (255, 60, 50, 255)), 0.35)
    hurt.putalpha(f0.getchannel("A"))
    dead = Image.new("RGBA", (144, 144), (0, 0, 0, 0))
    lying = f0.rotate(-90, expand=True)
    lying = lying.crop(lying.getbbox())
    dead.alpha_composite(lying, (max(0, 69 - lying.width // 2), 142 - lying.height))
    sheet = Image.new("RGBA", (576, 144), (0, 0, 0, 0))
    for i, fr in enumerate([f0, f0, hurt, dead]):
        sheet.alpha_composite(fr, (i * 144, 0))
    sheet.save(os.path.join(OUT, "pigman_body.png"))
    Image.new("RGBA", (432, 72), (0, 0, 0, 0)).save(os.path.join(OUT, "pigman_arm.png"))
    Image.new("RGBA", (144, 72), (0, 0, 0, 0)).save(os.path.join(OUT, "pigman_hands.png"))

    to = lambda p, anc_src, anc_dst: (round(anc_dst[0] + (p[0] - anc_src[0]) * SCALE), round(anc_dst[1] + (p[1] - anc_src[1]) * SCALE))
    sh = to(SHOULDER, FEET, (69, 141))
    gun = to(GUN, SHOULDER, (21, 33))
    print("body: shoulder (aim pivot) %s; arm: gun %s, nozzle %s; body bbox %s" % (sh, gun, (gun[0] + 62, gun[1] - 1), f0.getbbox()))


if __name__ == "__main__":
    main()
