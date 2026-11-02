"""Fits generated source art to the game's exact sprite spec.

    python3 tools/art_pipeline/fit_art.py <source_art_dir> [--only id,id] [--qa qa.png]

For every sprite in data/art_manifest.gd it looks for a source PNG (see
find_source) and writes a fitted PNG to the manifest path:

  * sheets are split into their frames (gaps in the alpha, else equal slices),
    every frame of a sheet is scaled by the SAME factor so bodies don't
    change size, and each frame is placed on its anchor: feet on the
    origin for characters, the mount point for parts;
  * scaling is done in premultiplied alpha (no dark/colour halos), alpha is
    snapped to 0/255 (except soft effects), and colours are reduced to a
    small palette so the result stays crisp pixel art;
  * particles that the game tints (flame, smoke, glow) are made neutral;
  * backgrounds are resized to their exact canvas.

It prints a line per sprite and, with --qa, writes a contact sheet showing
each fitted sprite at 3x with its origin (red) and points (cyan) marked.
"""
import argparse
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(__file__))
import manifest  # noqa: E402

ROOT = manifest.ROOT

# Per-group palette sizes (None = keep full colour).
PALETTE = {"bg": None, "icon": 24, "ui": 32, "part": 32, "char": 64, "fx": 48}
SOFT_ALPHA = {"fx_flame", "fx_smoke", "fx_glow", "fx_shield", "fx_ember", "fx_ash", "ui_spot"}
NEUTRAL = {"fx_flame", "fx_smoke", "fx_glow"}
# Per-sprite tweaks: fill (share of the anchor box the art may use), pad (px).
OVERRIDES = {
    "player_body": {"fill": 0.92},
    # the arm reaches right from its shoulder pivot: fill a box spanning the frame
    # Fire frames are the idle frame pulled back (recoil): the parts are separate
    # sprites mounted on a straight wand, so the barrel itself must not tilt.
    "player_arm": {"box": (2, 8, 140, 44), "recoil": [0, -3, -1]},
    # The hands layer draws above the mounted parts; it is the arm's own fist.
    "player_hands": {"from_sprite": "player_arm", "region": (38, 4, 82, 64)},
    "pickup_meat": {"fill": 0.9},
    "fx_burn": {"fill": 0.95},
    "food_truck": {"fill": 0.96},
    "ui_cursor": {"pad": 0},
}


def group_of(sid):
    if sid.startswith("bg_"):
        return "bg"
    if sid.startswith("icon_"):
        return "icon"
    if sid.startswith("ui_"):
        return "ui"
    if sid.startswith(("part_", "tank_", "still_", "pickup_crate")):
        return "part"
    if sid.startswith("fx_"):
        return "fx"
    return "char"


def find_source(src_dir, e, inventory):
    """inventory.json (ID -> source_file) first, then <dir>/<ID>.png, then the manifest file name."""
    sid = e["id"]
    if sid in inventory:
        p = os.path.join(src_dir, inventory[sid])
        if os.path.exists(p):
            return p
    base = os.path.basename(e["path"])
    folder = os.path.basename(os.path.dirname(e["path"]))
    for cand in (os.path.join(folder, sid + ".png"), os.path.join(folder, base), sid + ".png", base):
        p = os.path.join(src_dir, cand)
        if os.path.exists(p):
            return p
    return None


# ----------------------------------------------------------------- image helpers
def alpha_bbox(im, thresh=40):
    a = im.getchannel("A").point(lambda v: 255 if v > thresh else 0)
    return a.getbbox()


def resize_pm(im, size):
    """Resize in premultiplied alpha so transparent pixels don't bleed colour."""
    return im.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA")


def split_frames(im, n):
    """Splits a horizontal sheet into n frames. Each cut goes through the
    emptiest column near where an even split would put it, so touching or
    unevenly spaced poses are separated without slicing through a body."""
    a = np.asarray(im.getchannel("A")) > 40
    mass = a.sum(axis=0).astype(float)
    cols = np.nonzero(mass)[0]
    if cols.size == 0:
        return [], "empty"
    x0, x1 = int(cols[0]), int(cols[-1]) + 1
    slot = (x1 - x0) / n
    cuts = [x0]
    clean = 0
    for k in range(1, n):
        expect = x0 + k * slot
        lo, hi = int(expect - slot * 0.3), int(expect + slot * 0.3)
        window = mass[lo:hi]
        best = window.min()
        cands = np.nonzero(window == best)[0] + lo
        c = int(cands[np.argmin(np.abs(cands - expect))])
        clean += best == 0
        cuts.append(c)
    cuts.append(x1)
    frames = []
    for s_, e_ in zip(cuts[:-1], cuts[1:]):
        f = im.crop((s_, 0, e_, im.height))
        fb = alpha_bbox(f)
        frames.append(f.crop(fb) if fb else f)
    how = "clean gaps" if clean == n - 1 else "%d of %d cuts through touching art" % (n - 1 - clean, n - 1)
    return frames, how


def centroid_x(im):
    a = np.asarray(im.getchannel("A")) > 40
    xs = np.nonzero(a)[1]
    return float(xs.mean()) if xs.size else im.width / 2


def anchor_box(size, origin, pad):
    """Box the art may fill around its anchor: aligned to an edge when the
    origin sits on it, otherwise centred on the origin."""
    (w, h), (ox, oy) = size, origin
    def axis(o, n):
        edge = max(4, n * 0.1)                  # anchors this close to an edge pin the art to it
        if o <= edge:
            return 0, n - pad, "start"
        if o >= n - 1 - edge:
            return 0, n - pad, "end"
        half = min(o, n - 1 - o)
        return o - half, 2 * half + 1, "center"
    return axis(ox, w), axis(oy, h)


def round_blob(im):
    """Masks a particle texture to a round blob (the game scales particles up a
    lot with nearest filtering, so any corner shows as a square)."""
    w, h = im.size
    yy, xx = np.mgrid[0:h, 0:w]
    r = np.hypot((xx + 0.5 - w / 2) / (w / 2), (yy + 0.5 - h / 2) / (h / 2))
    mask = np.clip(1.15 - r, 0, 1) / 1.15
    mask = np.ceil(mask * 4) / 4                # 4 pixel-stepped opacity rings
    a = np.asarray(im.getchannel("A"), dtype=float) / 255.0
    a = np.maximum(a, 0.35) * mask              # keep the art's shading, guarantee the round shape
    out = im.copy()
    out.putalpha(Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)))
    return out


def flatten_nine_slice(im, m):
    """Makes the stretched parts of a 9-slice skin uniform along their stretch
    direction, so stretching gives clean bands instead of magnified noise."""
    a = np.asarray(im).copy()
    h, w = a.shape[:2]
    if w <= 2 * m or h <= 2 * m:
        return im
    for y in range(h):                          # top/bottom edges + centre: per-row median across x
        a[y, m:w - m] = np.median(a[y, m:w - m], axis=0).astype(np.uint8)
    for x in list(range(0, m)) + list(range(w - m, w)):   # left/right edges: per-column median across y
        a[m:h - m, x] = np.median(a[m:h - m, x], axis=0).astype(np.uint8)
    return Image.fromarray(a)


def finish(im, sid, group, e=None):
    if sid in NEUTRAL:
        r, g, b, a = im.split()
        lum = Image.merge("RGB", (r, g, b)).convert("L")
        lum = lum.point(lambda v: min(255, int(v * 1.15 + 30)))
        im = Image.merge("RGBA", (lum, lum, lum, a))
        if sid != "fx_glow":
            im = round_blob(im)
    if sid not in SOFT_ALPHA and group != "bg":
        a = im.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
        im.putalpha(a)
    elif sid in SOFT_ALPHA:
        a = im.getchannel("A").point(lambda v: (v // 32) * 32 + (31 if v > 223 else 0) if v > 8 else 0)
        im.putalpha(a)
    colors = PALETTE.get(group)
    if colors:
        a = im.getchannel("A")
        rgb = im.convert("RGB").quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
        im = rgb.convert("RGBA")
        im.putalpha(a)
    if group != "bg":                           # clean RGB under transparent pixels
        clear = Image.new("RGBA", im.size, (0, 0, 0, 0))
        clear.paste(im, (0, 0), im.getchannel("A").point(lambda v: 255 if v else 0))
        im = clear
    if e is not None and group == "ui" and e.get("margin"):
        im = flatten_nine_slice(im, int(e["margin"]))
    return im


# ----------------------------------------------------------------- fitting
def fit_single(src, e, opts):
    w, h = e["size"]
    origin = e.get("origin") or (w // 2, h // 2)
    pad = opts.get("pad", 1)
    bb = alpha_bbox(src)
    art = src.crop(bb) if bb else src
    (x0, bw, ax), (y0, bh, ay) = anchor_box((w, h), origin, pad)
    fill = opts.get("fill", 1.0)
    s = min(bw * fill / art.width, bh * fill / art.height)
    tw, th = max(1, round(art.width * s)), max(1, round(art.height * s))
    art = resize_pm(art, (tw, th))
    if "place" in opts:
        cx, cy = opts["place"]
        px, py = cx - tw // 2, cy - th // 2
    else:
        px = {"start": 0, "end": w - tw, "center": x0 + (bw - tw) // 2}[ax]
        py = {"start": 0, "end": h - th, "center": y0 + (bh - th) // 2}[ay]
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    out.alpha_composite(art, (int(px), int(py)))
    return out, "%dx%d -> %dx%d" % (src.width, src.height, tw, th)


def fit_sheet(src, e, opts):
    n = e["hframes"]
    fw, fh = manifest.frame_size(e)
    ox, oy = e.get("origin") or (fw // 2, fh - 1)
    frames, how = split_frames(src, n)
    if "box" in opts:                           # explicit box per frame, left/centre aligned, shared scale
        bx, by, bw, bh = opts["box"]
        s = min(min(bw / f.width, bh / f.height) for f in frames)
        out = Image.new("RGBA", e["size"], (0, 0, 0, 0))
        for i, f in enumerate(frames):
            tw, th = max(1, round(f.width * s)), max(1, round(f.height * s))
            g = resize_pm(f, (tw, th))
            out.alpha_composite(g, (i * fw + bx, by + (bh - th) // 2))
        if "recoil" in opts:
            base = out.crop((0, 0, fw, fh))
            out = Image.new("RGBA", e["size"], (0, 0, 0, 0))
            for i, dx in enumerate(opts["recoil"]):
                out.alpha_composite(base, (i * fw + dx, 0)) if dx >= 0 else _paste_clipped(out, base, i * fw + dx, 0)
            how += ", fire frames = recoil of frame 0"
        return out, "%d frames (%s), boxed, scale %.3f" % (len(frames), how, s)
    bottom = oy >= fh * 0.6                    # feet/baseline anchors vs centred anchors
    fill = opts.get("fill", 0.94)
    half_w = min(ox, fw - 1 - ox)
    max_w = 2 * half_w + 1
    max_h = (oy + 1) if bottom else 2 * min(oy, fh - 1 - oy) + 1
    s = min(min(max_w * fill / f.width, max_h * fill / f.height) for f in frames)
    out = Image.new("RGBA", e["size"], (0, 0, 0, 0))
    for i, f in enumerate(frames):
        tw, th = max(1, round(f.width * s)), max(1, round(f.height * s))
        g = resize_pm(f, (tw, th))
        cx = centroid_x(g) if bottom else tw / 2
        px = i * fw + int(round(ox - cx))
        py = (oy + 1 - th) if bottom else int(round(oy - th / 2))
        frame = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
        frame.alpha_composite(g, (px - i * fw, py)) if 0 <= px - i * fw and px - i * fw + tw <= fw else _paste_clipped(frame, g, px - i * fw, py)
        out.alpha_composite(frame, (i * fw, 0))
    return out, "%d frames (%s), scale %.3f" % (len(frames), how, s)


def _paste_clipped(dst, src, x, y):
    tmp = Image.new("RGBA", dst.size, (0, 0, 0, 0))
    tmp.paste(src, (x, y), src)
    dst.alpha_composite(tmp)


def fit_bg(src, e):
    out = src.convert("RGB").resize(tuple(e["size"]), Image.LANCZOS).convert("RGBA")
    return out, "%dx%d -> %dx%d" % (src.width, src.height, out.width, out.height)


def derive(e, opts):
    """A layer cut from another (already fitted) sprite's first frame."""
    other = manifest.parse()[opts["from_sprite"]]
    src = Image.open(os.path.join(ROOT, other["path"])).convert("RGBA")
    fw, fh = manifest.frame_size(other)
    x0, y0, x1, y1 = opts["region"]
    out = Image.new("RGBA", e["size"], (0, 0, 0, 0))
    out.alpha_composite(src.crop((x0, y0, x1, y1)), (x0, y0))
    return out, "cut from %s frame 0, region %s" % (other["id"], opts["region"])


def fit(e, src_path):
    sid = e["id"]
    group = group_of(sid)
    opts = OVERRIDES.get(sid, {})
    if "from_sprite" in opts:
        out, note = derive(e, opts)
        return out, note
    src = Image.open(src_path).convert("RGBA")
    if group == "bg":
        out, note = fit_bg(src, e)
    elif group == "ui" and e.get("margin") is not None:
        bb = alpha_bbox(src)                    # 9-slice skins must fill their canvas exactly
        out = resize_pm(src.crop(bb) if bb else src, tuple(e["size"]))
        note = "stretched to %dx%d (9-slice)" % tuple(e["size"])
    elif e["hframes"] > 1:
        out, note = fit_sheet(src, e, opts)
    else:
        out, note = fit_single(src, e, opts)
    return finish(out, sid, group, e), note


# ----------------------------------------------------------------- QA sheet
def qa_sheet(entries, path, zoom=3, cols=4):
    cells = []
    for e in entries:
        im = Image.open(os.path.join(ROOT, e["path"])).convert("RGBA")
        if im.width * zoom > 900:
            z = max(1, 900 // im.width)
        else:
            z = zoom
        big = im.resize((im.width * z, im.height * z), Image.NEAREST)
        bg = Image.new("RGBA", big.size, (60, 52, 48, 255))
        bg.alpha_composite(big)
        d = ImageDraw.Draw(bg)
        fw, fh = manifest.frame_size(e)
        for i in range(1, e["hframes"]):
            d.line([(i * fw * z, 0), (i * fw * z, big.height)], fill=(255, 255, 0, 120))
        if e.get("origin"):
            for i in range(e["hframes"]):
                x, y = (e["origin"][0] + i * fw) * z, e["origin"][1] * z
                d.ellipse([x - 3, y - 3, x + 3, y + 3], outline=(255, 40, 40, 255))
        for name, (x, y) in e.get("points", {}).items():
            d.ellipse([x * z - 3, y * z - 3, x * z + 3, y * z + 3], outline=(0, 255, 255, 255))
            d.text((x * z + 4, y * z - 5), name, fill=(0, 255, 255, 255))
        cells.append((e["id"], bg))
    w = 920
    sheet_h = 0
    rows = []
    row, rw, rh = [], 0, 0
    for sid, c in cells:
        if rw + c.width + 10 > w and row:
            rows.append((row, rh))
            sheet_h += rh + 18
            row, rw, rh = [], 0, 0
        row.append((sid, c))
        rw += c.width + 10
        rh = max(rh, c.height)
    if row:
        rows.append((row, rh))
        sheet_h += rh + 18
    sheet = Image.new("RGBA", (w, sheet_h), (30, 26, 24, 255))
    d = ImageDraw.Draw(sheet)
    y = 0
    for row, rh in rows:
        x = 0
        for sid, c in row:
            d.text((x + 2, y + 2), sid, fill=(240, 230, 200, 255))
            sheet.alpha_composite(c, (x, y + 16))
            x += c.width + 10
        y += rh + 18
    sheet.save(path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("--only", default="")
    ap.add_argument("--qa", default="")
    ap.add_argument("--inventory", default="")
    args = ap.parse_args()
    inventory = {}
    inv_path = args.inventory or os.path.join(args.src, "..", "inventory.json")
    if os.path.exists(inv_path):
        for it in json.load(open(inv_path)):
            sf = it.get("source_file", "")
            inventory[it["ID"]] = sf[len("source_art/"):] if sf.startswith("source_art/") else sf
    only = set(filter(None, args.only.split(",")))
    entries = manifest.parse()
    done, missing = [], []
    for sid, e in entries.items():
        if only and sid not in only:
            continue
        if not e["size"]:
            continue
        sp = find_source(args.src, e, inventory)
        if not sp:
            missing.append(sid)
            continue
        out, note = fit(e, sp)
        dst = os.path.join(ROOT, e["path"])
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        out.save(dst, optimize=True)
        done.append(e)
        print("  %-26s %s" % (sid, note))
    print("fitted %d sprites; no source for %d: %s" % (len(done), len(missing), ", ".join(missing)))
    if args.qa:
        qa_sheet(done, args.qa)
        print("QA sheet:", args.qa)


if __name__ == "__main__":
    main()
