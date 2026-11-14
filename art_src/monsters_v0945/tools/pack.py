# pack.py : chosen frames -> cleaned, cropped sheets + mapping.json + previews
import os, json, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
USE = {'d_01': 'd_01r', 'd_06': 'd_06r', 'e_02': 'e_02r', 'e_03': 'e_03r', 'e_04': 'e_04r', 'f_15': 'f_15r', 'f_16': 'f_16r', 'f_13': 'f_13r'}
DROP = {'e_06': [1], 'f_01': [1], 'f_07': [7]}
THEMES = ['balanced', 'armor', 'shield', 'health']
TYPES = ['shambler', 'skitter', 'glowbag', 'scrapper', 'tumor_hulk', 'boss']
NEW_TYPE = {'shambler': 'Drudge', 'skitter': 'Creeper', 'glowbag': 'Leaker', 'scrapper': 'Platehide', 'tumor_hulk': 'Behemoth', 'boss': 'Boss'}
TARGET = {'shambler': 88, 'skitter': 68, 'glowbag': 92, 'scrapper': 113, 'tumor_hulk': 157, 'boss': 224}
# slot -> [(source, name), ...] first is the main look
G = {
 ('shambler', 'balanced'): [('e_02', 'Fallout Lug'), ('e_01', 'Jaundiced Lug')],
 ('skitter', 'balanced'): [('f_00', 'Sludge Wisp'), ('f_01', 'Geiger Wisp')],
 ('glowbag', 'balanced'): [('d_00', 'Geiger Ghost'), ('f_05', 'Meltdown Porter')],
 ('scrapper', 'balanced'): [('e_03', 'Hazmat Bruiser'), ('e_04', 'Hazmat Bruiser')],
 ('tumor_hulk', 'balanced'): [('d_01', 'Slimeback')],
 ('boss', 'balanced'): [('d_07', 'The Furnace')],
 ('shambler', 'armor'): [('e_09', 'Rubbleback'), ('e_10', 'Rubbleback')],
 ('skitter', 'armor'): [('f_15', 'Shellhound'), ('f_16', 'Shellhound')],
 ('glowbag', 'armor'): [('f_03', 'Tank Porter'), ('f_04', 'Tank Porter')],
 ('scrapper', 'armor'): [('e_11', 'Pipe Hunch'), ('d_10', 'Porthole Hog')],
 ('tumor_hulk', 'armor'): [('d_08', 'Boiler Mule'), ('d_11', 'Maul-Tail')],
 ('boss', 'armor'): [('f_14', 'The Stack'), ('f_13', 'The Stack')],
 ('shambler', 'shield'): [('f_06', 'Coil Ghoul'), ('f_09', 'Coil Ghoul')],
 ('skitter', 'shield'): [('d_02', 'Grub Hopper'), ('d_03', 'Barrelhead')],
 ('glowbag', 'shield'): [('f_07', 'Live Wire'), ('f_08', 'Live Wire')],
 ('scrapper', 'shield'): [('e_05', 'Springback'), ('e_06', 'Springback')],
 ('tumor_hulk', 'shield'): [('d_06', 'Capacitor')],
 ('boss', 'shield'): [('d_05', 'The Twin Dynamo')],
 ('shambler', 'health'): [('f_11', 'Gulper'), ('f_10', 'Lasher')],
 ('skitter', 'health'): [('f_12', 'Brainling')],
 ('glowbag', 'health'): [('e_00', 'Melter'), ('f_02', 'Sump Porter')],
 ('scrapper', 'health'): [('e_12', 'Bolted Heap'), ('e_13', 'Bolted Heap')],
 ('tumor_hulk', 'health'): [('d_09', 'Big Maw'), ('d_04', 'Valve Tick')],
 ('boss', 'health'): [('e_07', 'The Skullsquid'), ('e_08', 'The Skullsquid')],
}
SIZE_AS = {'f_07': 'f_06', 'f_08': 'f_09', 'e_06': 'e_05'}   # lit looks are sized like their unlit twins
os.makedirs('out/sheets', exist_ok=True)
def clean(a):
    m = a[:, :, 3] > 40
    lab, n = ndi.label(m, structure=np.ones((3, 3)))
    if n > 1:
        sz = ndi.sum(m, lab, range(1, n + 1)); main = sz.argmax() + 1
        dist = ndi.distance_transform_edt(lab != main)
        for i in range(1, n + 1):
            if i != main and (sz[i - 1] < 5 or (sz[i - 1] < 25 and ndi.minimum(dist, lab, i) > 10)): m[lab == i] = False
    a = a.copy(); a[:, :, 3] = np.where(m, 255, 0); a[~m] = 0
    return a
def load(src):
    d = USE.get(src, src)
    idx = [i for i in range(1, 9) if i not in DROP.get(src, [])]
    return [clean(np.asarray(Image.open(f'frames/{d}/{i}.png').convert('RGBA'))) for i in idx]
body = {}
for srcs in G.values():
    for s, _ in srcs:
        im = Image.open(f'native/{s}.png'); body[s] = im.size
mapping = {}; anim = {}
for (typ, theme), looks in G.items():
    for k, (src, name) in enumerate(looks):
        fr = load(src)
        allm = np.any([f[:, :, 3] > 0 for f in fr], 0)
        ys, xs = np.where(allm); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        fw, fh = int(x1 - x0), int(y1 - y0)
        sheet = Image.new('RGBA', (fw * len(fr), fh), (0, 0, 0, 0))
        for i, f in enumerate(fr): sheet.paste(Image.fromarray(f[y0:y1, x0:x1], 'RGBA'), (i * fw, 0))
        fid = f'enemy_{typ}_{theme}' + ('' if k == 0 else '_alt') if typ != 'boss' else f'boss_{theme}' + ('' if k == 0 else '_alt')
        sheet.save(f'out/sheets/{fid}.png')
        bw, bh = body[SIZE_AS.get(src, src)]
        scale = min(1.0, round(TARGET[typ] / (bw * bh) ** 0.5 * 1.08, 3))
        # feet: centre of the lowest 8% of the first frame's body
        m0 = fr[0][y0:y1, x0:x1, 3] > 0; yy, xx = np.where(m0); low = yy >= yy.max() - max(2, int(0.08 * fh))
        feet = [int(round(xx[low].mean())), int(yy.max())]
        mapping[fid] = dict(type=typ, new_type=NEW_TYPE[typ], theme=theme, look='main' if k == 0 else 'second', name=name, source=src,
                            frame=[fw, fh], frames=len(fr), feet=feet, scale=scale, on_screen=[round(fw * scale), round(fh * scale)])
        anim[fid] = [Image.fromarray(f[y0:y1, x0:x1], 'RGBA') for f in fr]
json.dump(mapping, open('out/mapping.json', 'w'), indent=1)
# previews: one animated grid per look, at on-screen scale x2
def grid(look, outp):
    cw, ch, Z = 470, 400, 2
    W, H = cw * 6 // 2 * 1, 0
    cols, rows = TYPES, THEMES
    cw, ch = 290, 285
    frames = []
    for t in range(8):
        cv = Image.new('RGBA', (cw * 6, ch * 4 + 24), (58, 56, 66, 255)); dr = ImageDraw.Draw(cv)
        for c, typ in enumerate(cols):
            dr.text((c * cw + 8, 6), NEW_TYPE[typ] + '  (was ' + typ.replace('_', ' ') + ')', fill=(255, 255, 255, 255))
            for r, theme in enumerate(rows):
                fid = (f'enemy_{typ}_{theme}' if typ != 'boss' else f'boss_{theme}') + ('' if look == 'main' else '_alt')
                if fid not in mapping:
                    continue
                m = mapping[fid]; f = anim[fid][t % len(anim[fid])]
                s = m['scale']
                im = f.resize((max(1, round(f.size[0] * s)), max(1, round(f.size[1] * s))), Image.LANCZOS)
                x = c * cw + (cw - im.size[0]) // 2; y = 24 + r * ch + ch - 22 - im.size[1]
                cv.alpha_composite(im, (x, max(24 + r * ch, y)))
                dr.text((c * cw + 8, 24 + r * ch + ch - 18), f"{m['name']}  [{theme}]", fill=(235, 225, 170, 255))
        frames.append(cv.convert('RGB'))
    frames[0].save(outp + '.gif', save_all=True, append_images=frames[1:], duration=110, loop=0)
    frames[0].save(outp + '.png')
grid('main', 'out/cast_main'); grid('second', 'out/cast_second')
print(len(mapping), sum(m['frames'] for m in mapping.values()))
for k, m in mapping.items(): print(k, m['name'], m['source'], m['frame'], m['scale'], m['on_screen'])
