import sys, os, json, math
from PIL import Image
nat, out = sys.argv[1:3]
os.makedirs(out, exist_ok=True)
meta = {}
for n, (w, h) in sorted(json.load(open(f'{nat}/meta.json')).items()):
    im = Image.open(f'{nat}/{n}.png')
    c4 = lambda v: min(256, int(math.ceil(v / 8) * 8))
    W = c4(w + max(12, w * 0.10)); H = c4(h + max(10, h * 0.08))
    cv = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    x = (W - w) // 2; y = H - h - min(4, H - h)
    cv.paste(im, (x, y)); cv.save(f'{out}/{n}.png')
    meta[n] = dict(canvas=[W, H], sprite=[w, h], at=[x, y], gens=round(W * H * 8 / 65536, 2))
json.dump(meta, open(f'{out}/meta.json', 'w'), indent=1)
print(sum(m['gens'] for m in meta.values()), {n: m['canvas'] for n, m in meta.items()})
