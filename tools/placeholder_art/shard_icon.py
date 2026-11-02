"""32x32 placeholder icon for Blueprint Shards: torn blueprint fragments.
    python3 tools/placeholder_art/shard_icon.py assets/sprites/ui/icon_shards.png preview.png"""
import sys
from PIL import Image, ImageDraw

S = 32
img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
OUT = (16, 22, 40, 255)
BASE = (46, 104, 178, 255)
LIGHT = (86, 156, 224, 255)
LINE = (200, 232, 255, 255)

shards = [
    [(3, 9), (14, 4), (17, 13), (11, 19), (5, 17)],
    [(15, 15), (27, 10), (29, 22), (19, 27)],
    [(6, 21), (13, 22), (12, 29), (4, 28)],
]
d = ImageDraw.Draw(img)
for poly in shards:
    d.polygon(poly, fill=BASE, outline=OUT)
# grid lines on each shard (clipped by drawing then masking)
mask = Image.new("L", (S, S), 0)
md = ImageDraw.Draw(mask)
for poly in shards:
    md.polygon(poly, fill=255)
lines = Image.new("RGBA", (S, S), (0, 0, 0, 0))
ld = ImageDraw.Draw(lines)
for x in range(4, S, 5):
    ld.line([(x, 0), (x, S)], fill=LIGHT)
for y in range(3, S, 5):
    ld.line([(0, y), (S, y)], fill=LIGHT)
ld.line([(6, 14), (13, 8)], fill=LINE)       # a drawn part outline
ld.line([(18, 21), (25, 15)], fill=LINE)
ld.line([(18, 21), (22, 24)], fill=LINE)
inner = Image.new("L", (S, S), 0)
ImageDraw.Draw(inner).polygon(shards[0], fill=255)
for p in shards[1:]:
    ImageDraw.Draw(inner).polygon(p, fill=255)
# shrink mask by one pixel so the outline stays
from PIL import ImageFilter
inner = inner.filter(ImageFilter.MinFilter(3))
img.paste(lines, (0, 0), Image.composite(lines, Image.new("RGBA", (S, S)), inner).split()[3])
d = ImageDraw.Draw(img)
for poly in shards:
    d.polygon(poly, outline=OUT)
img.save(sys.argv[1])
big = img.resize((128, 128), Image.NEAREST)
bg = Image.new("RGBA", (128, 128), (40, 30, 30, 255)); bg.alpha_composite(big); bg.save(sys.argv[2])
