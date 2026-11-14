#!/usr/bin/env python3
"""v0.9.52: the interface's icons and frames, cut from five hand-made sheets (art_src/icons_v0952/sheets).
    python3 tools/art_pipeline/icons_v0952.py
Icons are packed at ICON px (three times what the interface shows most of them at), the cursor and the
nine-slice frames at the sizes the theme expects. The full-size cut-outs are kept in native/.
v0.9.53: sheets/frames.png is the top of art_src/gui_v0953/frames_and_palette.png (the frames redrawn with
the SCRAP STEEL & COPPER palette, which UITheme now uses)."""
import os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "art_src", "icons_v0952")
OUT = os.path.join(ROOT, "assets", "sprites", "ui")
ICON = 96
FRAMES = {"button_normal": 36, "button_hover": 36, "button_pressed": 36, "button_disabled": 36, "panel": 54, "slot": 42, "spot": 36, "inset": 30, "tooltip": 30}
CURSOR = 34

SHEETS = {
 "resources": (4, 4, ["icon_cash","icon_sprinkles","icon_scrap","icon_chem","icon_bits","icon_mutagen","icon_shards","icon_meat","icon_ingredient","icon_sauce","icon_fuel","icon_crate","icon_heart","icon_skull","icon_flame","icon_heat"]),
 "places": (4, 3, ["icon_shed","icon_bench","icon_wagon","icon_catnip","icon_cat","icon_shoggoth","icon_cleaver","icon_clock","icon_lock","icon_expand","cursor","spare_ham"]),
 "parts": (4, 4, ["icon_nozzle","icon_pump","icon_igniter","icon_tank","icon_chassis","icon_shroud","icon_filter","icon_line","icon_armor","icon_temp","icon_still","icon_smoker","icon_kitchen","icon_pantry","icon_freezer","icon_counter"]),
 "frames": (3, 3, ["button_normal","button_hover","button_pressed","button_disabled","panel","slot","spot","inset","tooltip"]),
 "factions": (4, 4, ["icon_rust","icon_glow","icon_sewer","icon_neutral","icon_choir","icon_gluttons","icon_hagglers","icon_ironsides","icon_mallrats","icon_neon","icon_ranchers","icon_reels","icon_slaggers","icon_spores","icon_storm","icon_tinkers"]),
}
def cut(src, name, outdir, keep_inside=False):
    cols, rows, names = SHEETS[name]
    a = np.array(Image.open(src).convert("RGB")).astype(float)
    H, W = a.shape[:2]
    bg = np.median(np.concatenate([a[:20, :20].reshape(-1, 3), a[:20, -20:].reshape(-1, 3), a[-20:, :20].reshape(-1, 3)]), axis=0)
    s = a.sum(2) + 1e-6
    k = s / bg.sum()
    chroma = np.abs(a / s[..., None] - bg / bg.sum()).sum(2)
    bgish = (chroma < 0.035) & (k > 0.55) & (k < 1.15)
    lab, _ = ndi.label(bgish)
    edge = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    fg = ~np.isin(lab, list(edge))
    fg = ndi.binary_opening(fg, iterations=1)
    lab, n = ndi.label(fg)
    sizes = ndi.sum(fg, lab, range(1, n + 1))
    cms = ndi.center_of_mass(fg, lab, range(1, n + 1))
    ys0 = np.where(fg.any(1))[0]; xs0 = np.where(fg.any(0))[0]
    cell = np.zeros((H, W), np.int16)
    for q in range(n):
        if sizes[q] < 6:
            continue
        c = min(cols - 1, int(cms[q][1] / (W / cols))); r = min(rows - 1, int(cms[q][0] / (H / rows)))
        cell[lab == q + 1] = r * cols + c + 1
    grid = list(range(cols * rows))
    out = {}
    for j, i in enumerate(grid):
        m_full = cell == i + 1
        assert m_full.any(), (name, names[j])
        sl = ndi.find_objects(m_full.astype(int))[0]
        m = m_full[sl]
        l2, n2 = ndi.label(m); z = ndi.sum(m, l2, range(1, n2 + 1))
        main = l2 == (int(np.argmax(z)) + 1); near = ndi.binary_dilation(main, iterations=30)
        for q in range(n2):                      # drop specks far from the icon
            if not ((l2 == q + 1) & near).any():
                m &= ~(l2 == q + 1)
        if name != "frames":                     # backdrop seen through an icon (a hose's loop, a handle) is cut out too
            hole = (chroma[sl] < 0.02) & (k[sl] > 0.85) & (k[sl] < 1.1) & m
            l3, n3 = ndi.label(hole)
            for q, z3 in enumerate(ndi.sum(hole, l3, range(1, n3 + 1))):
                if z3 > 60:
                    m &= ~(l3 == q + 1)
        ys = np.where(m.any(1))[0]; xs = np.where(m.any(0))[0]
        rgba = np.dstack([a[sl], m * 255]).astype(np.uint8)[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        im = Image.fromarray(rgba)
        im.save(os.path.join(outdir, names[j] + ".png"))
        out[names[j]] = im.size
    return out


MARGINS = {"button_normal": 9, "button_hover": 9, "button_pressed": 9, "button_disabled": 9, "panel": 17, "slot": 9, "spot": 11, "inset": 6, "tooltip": 6}


def flatten(im, m):
    """A nine-slice frame is stretched between its corners: the scratches of the art would smear into
    streaks. Each stretched strip is made even along the way it stretches (the corners keep the art)."""
    a = np.array(im).astype(float)
    n = a.shape[0]
    mid = slice(m, n - m)
    a[:m, mid] = a[:m, mid].mean(axis=1, keepdims=True)          # top and bottom edges: even across
    a[n - m:, mid] = a[n - m:, mid].mean(axis=1, keepdims=True)
    a[mid, :m] = a[mid, :m].mean(axis=0, keepdims=True)          # left and right edges: even down
    a[mid, n - m:] = a[mid, n - m:].mean(axis=0, keepdims=True)
    a[mid, mid] = a[mid, mid].mean(axis=(0, 1), keepdims=True)   # the middle: one colour
    return Image.fromarray(np.clip(np.round(a), 0, 255).astype(np.uint8))


def shrink(im, w, h):
    return im.convert("RGBa").resize((w, h), Image.LANCZOS).convert("RGBA")


def main():
    native = os.path.join(SRC, "native")
    os.makedirs(native, exist_ok=True)
    n = 0
    for name in SHEETS:
        cut(os.path.join(SRC, "sheets", name + ".png"), name, native)
    for f in sorted(os.listdir(native)):
        id = f[:-4]
        im = Image.open(os.path.join(native, f))
        if id.startswith("spare"):
            continue
        if id in FRAMES:
            s = FRAMES[id]
            if im.width > im.height * 1.15:          # a wide frame: its two ends make the square the theme stretches
                h = im.height
                sq = Image.new("RGBA", (h, h))
                sq.paste(im.crop((0, 0, h // 2, h)), (0, 0))
                sq.paste(im.crop((im.width - (h - h // 2), 0, im.width, h)), (h // 2, 0))
                im = sq
            a = np.array(im)
            a[..., 3] = np.where(a[..., 3] > 0, 255, 0)
            out = flatten(shrink(Image.fromarray(a), s, s), MARGINS[id])
        elif id == "cursor":
            out = shrink(im, CURSOR, CURSOR)
        else:
            k = (ICON - 4) / float(max(im.size))
            small = shrink(im, max(1, round(im.width * k)), max(1, round(im.height * k)))
            out = Image.new("RGBA", (ICON, ICON), (0, 0, 0, 0))
            out.alpha_composite(small, ((ICON - small.width) // 2, (ICON - small.height) // 2))
        out.save(os.path.join(OUT, id + ".png"))
        n += 1
    print("icons and frames: %d written" % n)


if __name__ == "__main__":
    main()
