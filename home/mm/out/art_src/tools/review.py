# review.py out.png name... : rows of frames 0..8, scaled to fit 2000 px wide
import sys, os
from PIL import Image
outp, names = sys.argv[1], sys.argv[2:]
rows = []
for n in names:
    fs = [Image.open(f'frames/{n}/{i}.png').convert('RGBA') for i in range(9)]
    w, h = fs[0].size; sh = Image.new('RGBA', (w * 9, h), (70, 70, 84, 255))
    for i, f in enumerate(fs): sh.alpha_composite(f, (i * w, 0))
    s = 1990 / sh.size[0]; rows.append(sh.resize((1990, int(h * s)), Image.LANCZOS))
H = sum(r.size[1] for r in rows); out = Image.new('RGB', (1990, H)); y = 0
for r in rows: out.paste(r.convert('RGB'), (0, y)); y += r.size[1]
out.save(outp)
