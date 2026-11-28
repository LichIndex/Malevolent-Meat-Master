# grid-sample each cut-out down to the sheet's native pixel grid
import sys, os, json, numpy as np
from PIL import Image
from scipy import ndimage as ndi
src, seg, out = sys.argv[1:4]
os.makedirs(out, exist_ok=True)
P = 3.265
PH = {'d': (3.0, 1.6), 'e': (3.0, 1.3), 'f': (2.6, 1.4)}   # boundary phase x, y
FLIP = {'d_00', 'd_01', 'd_02', 'd_05', 'd_06', 'd_09', 'd_10'}
cm = json.load(open('cut/meta.json'))
meta = {}
for tag in 'def':
    a = np.asarray(Image.open(f'{src}/{tag}.png').convert('RGB')).astype(float)
    H, W, _ = a.shape
    ox, oy = PH[tag]
    nx = int((W - ox) / P) - 1; ny = int((H - oy) / P) - 1
    cx = np.clip(np.round(ox + 1 + (np.arange(nx) + 0.5) * P - 0.5).astype(int), 1, W - 2)
    cy = np.clip(np.round(oy + 1 + (np.arange(ny) + 0.5) * P - 0.5).astype(int), 1, H - 2)
    # cell colour: median of the centre 2x2 of each cell (avoids the blended cell borders)
    samp = np.stack([a[np.ix_(cy + dy, cx + dx)] for dy in (0, -1) for dx in (0, -1)], 0)
    small = np.median(samp, 0)
    for name in sorted(k for k in cm if k[0] == tag):
        x0, y0, w, h = cm[name]['box']
        cut = Image.open(f'cut/{name}.png')
        if name in FLIP: cut = cut.transpose(Image.FLIP_LEFT_RIGHT)
        full = np.zeros((H, W), bool); full[y0:y0 + h, x0:x0 + w] = np.asarray(cut)[:, :, 3] > 0
        # a cell is kept when most of it is foreground
        cov = np.stack([full[np.ix_(np.clip(cy + dy, 0, H - 1), np.clip(cx + dx, 0, W - 1))] for dy in (-1, 0, 1) for dx in (-1, 0, 1)], 0).mean(0)
        m = cov >= 0.5
        # drop dull specks away from the body
        lab, n = ndi.label(m, structure=np.ones((3, 3)))
        if n > 1:
            sz = ndi.sum(m, lab, range(1, n + 1)); main = sz.argmax() + 1
            sat = (small.max(2) - small.min(2)) / np.maximum(small.max(2), 1)
            dist = ndi.distance_transform_edt(lab != main)
            for i in range(1, n + 1):
                if i == main: continue
                far = ndi.minimum(dist, lab, i)
                if (sz[i - 1] < 12 and ndi.mean(sat, lab, i) < 0.4) or (sz[i - 1] < 30 and far > 7) or far > 22: m[lab == i] = False
        ys, xs = np.where(m); ya, yb, xa, xb = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        rgba = np.dstack([small[ya:yb, xa:xb], m[ya:yb, xa:xb] * 255]).astype('uint8')
        im = Image.fromarray(rgba, 'RGBA')
        if name in FLIP: im = im.transpose(Image.FLIP_LEFT_RIGHT)
        im.save(f'{out}/{name}.png'); meta[name] = list(im.size); print(name, im.size)
json.dump(meta, open(f'{out}/meta.json', 'w'))
