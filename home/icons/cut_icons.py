import sys, os, json
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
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
if __name__ == "__main__":
    src = {"resources": "2b1a2a61", "places": "2969e2bf", "parts": "2fe12e26", "frames": "dd63bcec", "factions": "46f4809e"}
    for n, f in src.items():
        print(n, cut("/mnt/user-data/uploads/%s-image.png" % f, n, "out"))
