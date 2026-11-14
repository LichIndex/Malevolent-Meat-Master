import sys, glob, os
from PIL import Image, ImageDraw
d, outp, cell = sys.argv[1], sys.argv[2], int(sys.argv[3])
fs = sorted(glob.glob(d + '/[def]_*.png')); cols = 7; rows = (len(fs) + cols - 1) // cols
sh = Image.new('RGBA', (cols * cell, rows * (cell + 16)), (70, 70, 84, 255)); dr = ImageDraw.Draw(sh)
for i, f in enumerate(fs):
    im = Image.open(f).convert('RGBA'); im.thumbnail((cell - 8, cell - 8), Image.LANCZOS)
    x = (i % cols) * cell; y = (i // cols) * (cell + 16)
    sh.alpha_composite(im, (x + (cell - im.size[0]) // 2, y + 16 + (cell - im.size[1])))
    dr.text((x + 4, y + 2), os.path.basename(f)[:-4], fill=(255, 255, 255, 255))
sh.convert('RGB').save(outp)
