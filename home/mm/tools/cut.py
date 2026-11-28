import sys, os, json, numpy as np
from PIL import Image
from scipy import ndimage as ndi
src, seg, out = sys.argv[1:4]
os.makedirs(out, exist_ok=True)
# cut lines used only to split touching neighbours: (x0,y0,x1,y1) rectangles cleared for grouping
CUTS = {'d': [(1286, 480, 1292, 1130), (1776, 480, 1782, 1130), (716, 1125, 722, 1792), (1376, 1125, 1382, 1792), (2026, 1125, 2032, 1792)],
        'e': [(0, 562, 1300, 568), (628, 565, 634, 1200), (2024, 600, 2030, 1200)], 'f': []}
EXPECT = {'d': 12, 'e': 14, 'f': 17}
FLIP = {'d_00', 'd_01', 'd_02', 'd_05', 'd_06', 'd_09', 'd_10'}   # face right on the sheet
meta = {}
for tag in 'def':
    a = np.asarray(Image.open(f'{src}/{tag}.png').convert('RGB'))
    fg = np.load(f'{seg}/{tag}_fg.npy').copy()
    H, W = fg.shape
    if tag == 'd':   # ground-strip boundary line and leftover strip texture between creatures
        af = a.astype(float); g = af.mean(2)
        sat = (af.max(2) - af.min(2)) / np.maximum(af.max(2), 1)
        strip = np.zeros_like(fg); strip[1590:] = True
        fg &= ~(strip & (sat < 0.16) & (g > 105))
    grp = fg.copy()
    for x0, y0, x1, y1 in CUTS[tag]: grp[y0:y1, x0:x1] = False
    core = ndi.binary_dilation(grp, iterations=4)
    for x0, y0, x1, y1 in CUTS[tag]: core[y0:y1, x0:x1] = False
    lab, n = ndi.label(core)
    ar = ndi.sum(grp, lab, range(1, n + 1))
    big = [i + 1 for i in np.argsort(-ar)[:EXPECT[tag]]]
    objs = ndi.find_objects(lab)
    cents = {i: ((objs[i-1][0].start + objs[i-1][0].stop) / 2, (objs[i-1][1].start + objs[i-1][1].stop) / 2) for i in big}
    # order row-major
    rows = sorted(big, key=lambda i: cents[i][0]); order = []; cur = [rows[0]]
    for i in rows[1:]:
        if cents[i][0] - cents[cur[-1]][0] > 200 and not (tag == 'f' and False): order.append(cur); cur = [i]
        else: cur.append(i)
    order.append(cur)
    if tag == 'f':   # bottom-right pair spans two rows: read as row 3 members after the three reds, row 4 = two skull beasts
        flat = sorted(big, key=lambda i: (0 if cents[i][0] < 400 else 1 if cents[i][0] < 870 else 2 if cents[i][1] > 1340 or cents[i][0] < 1200 else 3, cents[i][1]))
    else:
        flat = [i for r in order for i in sorted(r, key=lambda i: cents[i][1])]
    # small fragments join the nearest big body within 60 px, else dropped
    seedmap = np.zeros(n + 1, int)
    for k, i in enumerate(flat): seedmap[i] = k + 1
    owner = seedmap[lab]
    dist, idx = ndi.distance_transform_edt(owner == 0, return_indices=True)
    near = owner[idx[0], idx[1]]
    assign = np.where((owner == 0) & fg & (dist < 60), near, owner) * fg
    for k in range(len(flat)):
        m = assign == k + 1
        ys, xs = np.where(m); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        rgba = np.dstack([a[y0:y1, x0:x1], (m[y0:y1, x0:x1] * 255).astype('uint8')])
        im = Image.fromarray(rgba, 'RGBA'); name = f'{tag}_{k:02d}'
        if name in FLIP: im = im.transpose(Image.FLIP_LEFT_RIGHT)
        im.save(f'{out}/{name}.png'); meta[name] = dict(box=[int(x0), int(y0), int(x1 - x0), int(y1 - y0)], flipped=name in FLIP)
        print(name, meta[name]['box'])
json.dump(meta, open(f'{out}/meta.json', 'w'), indent=1)
