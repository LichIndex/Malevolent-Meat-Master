import sys, os, numpy as np
from PIL import Image
from scipy import ndimage as ndi
src, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
def bgmodel(a):
    H, W, _ = a.shape
    bands = np.linspace(0, W, 49).astype(int)
    rows = []; ys = []
    for y0 in range(0, H, 8):
        blk = a[y0:y0+8]
        c = []
        for i in range(48):
            seg = blk[:, bands[i]:bands[i+1]].reshape(-1, 3)
            if seg.std(0).sum() < 4.5: c.append(np.median(seg, 0))
        if len(c) >= 4:
            c = np.array(c); lum = c.sum(1)
            top = c[lum >= np.percentile(lum, 70)]
            rows.append(np.median(top, 0)); ys.append(y0 + 4)
    rows = np.array(rows); ys = np.array(ys)
    bg = np.zeros((H, 3))
    for ch in range(3):
        bg[:, ch] = np.interp(np.arange(H), ys, ndi.median_filter(rows[:, ch], 9, mode='nearest'))
    return bg[:, None, :]
def local_std(g, s=5):
    m = ndi.uniform_filter(g, s); m2 = ndi.uniform_filter(g * g, s)
    return np.sqrt(np.maximum(m2 - m * m, 0))
def flood(bgm):
    lab, n = ndi.label(bgm)
    border = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    kill = np.zeros(n + 1, bool); kill[border] = True; kill[0] = False
    return kill[lab], lab, n
for tag in 'def':
    a = np.asarray(Image.open(f'{src}/{tag}.png').convert('RGB')).astype(float)
    H, W, _ = a.shape
    bg = bgmodel(a)
    diff = np.abs(a - bg).max(2)
    g = a.mean(2); smooth = local_std(g) < 3.0
    near = (diff < 20)
    back, _, _ = flood(near)
    fg = ~back
    # pass 1 objects (with shadows)
    lab, n = ndi.label(ndi.binary_dilation(ndi.binary_opening(fg, iterations=2), iterations=3))
    ratio = a / np.maximum(bg, 1); k = ratio.mean(2)
    shadowlike = (k > 0.5) & (k < 1.03) & (np.abs(ratio - k[..., None]).max(2) < 0.08)
    shadow = np.zeros_like(fg)
    for i, sl in enumerate(ndi.find_objects(lab)):
        h = sl[0].stop - sl[0].start
        if h < 150: continue
        y1 = sl[0].stop; ycut = int(y1 - 0.2 * h)
        sub = (slice(ycut, min(H, y1 + 6)), sl[1])
        shadow[sub] |= shadowlike[sub]
    back, _, _ = flood(near | shadow)
    fg = ~back
    # enclosed true-background pockets: near bg colour and smooth
    lab0, n0 = ndi.label(ndi.binary_dilation(fg, iterations=3))
    zone = np.zeros_like(fg)
    for sl in ndi.find_objects(lab0):
        h = sl[0].stop - sl[0].start
        if h < 150: continue
        zone[int(sl[0].stop - 0.16 * h):sl[0].stop, sl[1]] = True
    sm2 = local_std(g, 3) < 4.0
    deep = (k > 0.33) & (k < 1.03) & (np.abs(ratio - k[..., None]).max(2) < 0.09)
    pocket = fg & sm2 & ((diff < 27) | (deep & zone))
    pl, pn = ndi.label(pocket)
    ps = ndi.sum(pocket, pl, range(1, pn + 1))
    keep = np.zeros(pn + 1, bool); keep[1:] = ps > 36
    rm = ndi.binary_dilation(keep[pl], iterations=1) & fg & ((diff < 40) | (deep & zone))
    fg &= ~rm
    fg = ndi.binary_opening(fg, iterations=1)
    # drop specks
    l2, n2 = ndi.label(fg); s2 = ndi.sum(fg, l2, range(1, n2 + 1))
    kk = np.zeros(n2 + 1, bool); kk[1:] = s2 >= 30; fg = kk[l2]
    np.save(f'{out}/{tag}_fg.npy', fg)
    dbg = a.copy(); dbg[~fg] = (255, 0, 255)
    Image.fromarray(dbg.astype('uint8')).resize((W // 2, H // 2), Image.NEAREST).save(f'{out}/{tag}_dbg.png')
    grp = ndi.binary_dilation(fg, iterations=5)
    lab, n = ndi.label(grp); objs = ndi.find_objects(lab); ar = ndi.sum(fg, lab, range(1, n + 1))
    print(tag, sorted([(o[1].start, o[0].start, o[1].stop - o[1].start, o[0].stop - o[0].start, int(s)) for o, s in zip(objs, ar) if s > 15000], key=lambda b: (b[1] // 300, b[0])))
