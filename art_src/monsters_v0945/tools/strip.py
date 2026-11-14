# strip.py <framesdir> <out.png> [scale] : frames side by side on a dark ground, plus a gif
import sys, glob, os
from PIL import Image
d, outp = sys.argv[1], sys.argv[2]; sc = int(sys.argv[3]) if len(sys.argv) > 3 else 2
fs = [Image.open(f'{d}/{i}.png').convert('RGBA') for i in range(9) if os.path.exists(f'{d}/{i}.png')]
w, h = fs[0].size
sh = Image.new('RGBA', (w * len(fs), h), (70, 70, 84, 255))
for i, f in enumerate(fs): sh.alpha_composite(f, (i * w, 0))
sh.resize((sh.size[0] * sc, sh.size[1] * sc), Image.NEAREST).convert('RGB').save(outp)
