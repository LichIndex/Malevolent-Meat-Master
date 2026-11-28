#!/usr/bin/env python3
"""Batch 4 HD Painterly Art Pipeline (pure C-accelerated Pillow, zero numpy/scipy):
1. Archives all 8 Batch 4 master paintings into art_src/hd_v0101/*.png
2. Updates assets/sprites/env/truck_cat.png (232x128 @ scale 0.5) with the fluffy LONGHAIRED
   silver-grey & charcoal tabby butcher-chef cat (2 sill-resting poses).
3. Builds all 12 Smooth Painterly HD 8-frame cat sprite sheets (assets/sprites/cats/cat_*.png,
   2048x256 @ scale 0.5, 256x256 per cell: 0 sit, 1 high-five, 2 sit right, 3-4 walk right,
   5 sit left, 6-7 walk left) with smooth 8-bit anti-aliased alpha + RGB edge dilation.
4. Upgrades all 4 Hub & Menu background illustrations:
   - assets/sprites/env/world_map.png (1236x1200 @ scale 0.5, matching all 16 destination pin positions)
   - assets/sprites/env/production.png (1236x1200 @ scale 0.5, open sunset yard + cutaway shack)
   - assets/sprites/env/wasteland.png (1920x1080 @ scale 0.6667, main menu MEAT outpost sunset)
   - assets/sprites/env/smokehouse.png (1920x1080 @ scale 0.6667, Smokehouse butcher/rig workshop)
5. Enables mipmaps/generate=true on cat_*.png.import and upgraded env/*.png.import files,
   patches data/art_manifest.gd cleanly, and writes a dark-background QA sheet.
"""
import os
import re
import sys

# Guard against broken partial numpy namespace package in system site-packages under sandbox
sys.modules["numpy"] = None
sys.modules["numpy.typing"] = None

from PIL import Image, ImageChops, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from hd_batch1 import dilate_rgb_edges, fit_in_canvas, matte_white_cell, smooth_resize

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ART_DIR = os.path.join(ROOT, "assets", "sprites")
HD_SRC = os.path.join(ROOT, "art_src", "hd_v0101")
BRAIN = r"C:\Users\Brian\.gemini\antigravity\brain\56634370-696a-4369-bcc8-bdff156d7ba8"

MASTER_MAP = {
    "truck_cat_longhair.png": os.path.join(BRAIN, "butcher_chef_cat_sheet_clean_1795896391981.jpg"),
    "cats_hd_a.png":          os.path.join(BRAIN, "cat_breeds_sprite_sheet_1795896380040.jpg"),
    "cats_hd_b.png":          os.path.join(BRAIN, "wasteland_cats_sprite_sheet_1795896379379.jpg"),
    "cats_hd_c.png":          os.path.join(BRAIN, "mutant_cats_spritesheet_1795896379439.jpg"),
    "cats_hd_d.png":          os.path.join(BRAIN, "eldritch_cats_spritesheet_v3_1795896419186.jpg"),
    "world_map_hd.png":       os.path.join(BRAIN, "wasteland_world_map_v2_1795896407016.jpg"),
    "production_hd.png":      os.path.join(BRAIN, "smokehouse_compound_cutaway_shack_v3_1795896427911.jpg"),
    "wasteland_hd.png":       os.path.join(BRAIN, "wasteland_hd_1795896414028.jpg"),
    "smokehouse_hd.png":      os.path.join(BRAIN, "smokehouse_hd_1795896393065.jpg"),
}

# (coat_id, sheet_file, y_range, x_sit, x_five, flip_five, x_sit_r, x_walk_r, interior_holes)
CAT_SPECS = [
    # Sheet A (4 cols x 3 rows)
    ("short",    "cats_hd_a.png", (0.01, 0.34),  (0.02, 0.22), (0.24, 0.46), True,  (0.49, 0.72), (0.73, 0.99), True),
    ("long",     "cats_hd_a.png", (0.34, 0.67),  (0.02, 0.23), (0.24, 0.46), True,  (0.49, 0.72), (0.73, 0.99), False),
    ("calico",   "cats_hd_a.png", (0.67, 0.995), (0.02, 0.22), (0.24, 0.46), True,  (0.49, 0.72), (0.73, 0.99), False),
    # Sheet B (5 cols x 3 rows — cols 0, 1, 2, 4)
    ("tuxedo",   "cats_hd_b.png", (0.01, 0.34),  (0.01, 0.17), (0.17, 0.34), True,  (0.34, 0.49), (0.68, 0.99), True),
    ("glow",     "cats_hd_b.png", (0.34, 0.675), (0.01, 0.17), (0.17, 0.34), True,  (0.34, 0.49), (0.68, 0.99), True),
    ("red",      "cats_hd_b.png", (0.675, 0.998),(0.01, 0.175),(0.175, 0.34),True,  (0.34, 0.495),(0.68, 0.99), True),
    # Sheet C (6 cols x 3 rows — cols 0, 1, 3, 5)
    ("hairless", "cats_hd_c.png", (0.005, 0.335),(0.01, 0.14), (0.15, 0.30), True,  (0.47, 0.62), (0.74, 0.99), True),
    ("radiant",  "cats_hd_c.png", (0.335, 0.67), (0.01, 0.14), (0.15, 0.30), True,  (0.47, 0.615),(0.74, 0.99), True),
    ("cyclops",  "cats_hd_c.png", (0.67, 0.998), (0.01, 0.14), (0.15, 0.30), True,  (0.47, 0.615),(0.74, 0.99), True),
    # Sheet D (4 cols x 3 rows)
    ("mutant",   "cats_hd_d.png", (0.01, 0.358), (0.01, 0.21), (0.22, 0.44), False, (0.47, 0.66), (0.68, 0.99), True),
    ("eldritch", "cats_hd_d.png", (0.362, 0.672),(0.01, 0.21), (0.22, 0.44), True,  (0.47, 0.66), (0.68, 0.99), True),
    ("hoarder",  "cats_hd_d.png", (0.675, 0.998),(0.01, 0.22), (0.22, 0.44), True,  (0.47, 0.66), (0.68, 0.99), True),
]


def stage_masters():
    os.makedirs(HD_SRC, exist_ok=True)
    for dst_name, src_path in MASTER_MAP.items():
        dst_path = os.path.join(HD_SRC, dst_name)
        if os.path.exists(src_path):
            Image.open(src_path).convert("RGB").save(dst_path, "PNG")


def trim_alpha(rgba_im, threshold=18):
    a = rgba_im.getchannel("A")
    bb = a.point(lambda v: 255 if v >= threshold else 0).getbbox()
    if not bb:
        return rgba_im
    x0, y0 = max(0, bb[0] - 1), max(0, bb[1] - 1)
    x1, y1 = min(rgba_im.width, bb[2] + 1), min(rgba_im.height, bb[3] + 1)
    return rgba_im.crop((x0, y0, x1, y1))


def process_longhair_chef_cat():
    """Extracts the 2-pose fluffy longhaired silver-grey tabby butcher-chef cat into
    assets/sprites/env/truck_cat.png (232x128, hframes=2, scale=0.5, origin=(58, 128))."""
    sheet = Image.open(os.path.join(HD_SRC, "truck_cat_longhair.png")).convert("RGB")
    p0 = trim_alpha(matte_white_cell(sheet, (0.02, 0.02, 0.49, 0.98), interior_holes=False), threshold=20)
    p1 = trim_alpha(matte_white_cell(sheet, (0.51, 0.02, 0.98, 0.98), interior_holes=False), threshold=20)

    cell_w, cell_h = 116, 128
    # Fit both poses at matched scale with bottom paws flush at y = 128 (pad_bot = 0) so paws sit on sill!
    max_h = max(p0.height, p1.height)
    max_w = max(p0.width, p1.width)
    scale = min((cell_w - 6) / float(max_w), (cell_h - 3) / float(max_h))

    out = Image.new("RGBA", (cell_w * 2, cell_h), (0, 0, 0, 0))
    for idx, pose in enumerate([p0, p1]):
        nw = max(1, int(round(pose.width * scale)))
        nh = max(1, int(round(pose.height * scale)))
        rs = smooth_resize(pose, nw, nh, sharp=50)
        px = idx * cell_w + (cell_w - nw) // 2
        py = cell_h - nh  # bottom-aligned at y=128 sill!
        out.alpha_composite(rs, (px, py))

    out_path = os.path.join(ART_DIR, "env", "truck_cat.png")
    out.save(out_path, "PNG")
    print(f"  truck_cat (longhaired grey tabby) -> {out.width}x{out.height}")
    return out


def make_walk_stride(walk_cell, phase):
    """Creates alternating 2-beat walking stride frames (phase = +1 stride A, phase = -1 stride B)
    from the 256x256 side-profile walk pose using a grounded 5x5 Image.MESH deformation:
    shears lower legs oppositely on left vs right halves while keeping bottom paw line grounded,
    plus gentle shoulder bob and tail sway."""
    w, h = walk_cell.size  # 256x256
    xs = [0, 72, 136, 196, w]
    ys = [0, 88, 168, 214, h]

    def src_pt(ix, iy):
        x = float(xs[ix])
        y = float(ys[iy])
        if 0 < ix < 4 and 0 < iy < 4:
            # Subtle shoulder/back gait bob on upper/mid body
            if iy in (1, 2):
                y += -2.2 * phase if ix >= 2 else 1.8 * phase
            # Tail wave on upper-left quadrant (ix == 1, iy == 1)
            if ix == 1 and iy == 1:
                y -= 4.5 * phase
                x += 2.5 * phase
            # Alternating foreleg vs hindleg stride in lower leg band (iy == 3)
            if iy == 3:
                if ix <= 2:
                    # Hind legs
                    x += 6.5 * phase
                else:
                    # Forelegs
                    x -= 6.5 * phase
        return (x, y)

    mesh = []
    for gy in range(4):
        for gx in range(4):
            dst_box = (xs[gx], ys[gy], xs[gx + 1], ys[gy + 1])
            p00 = src_pt(gx, gy)
            p01 = src_pt(gx, gy + 1)
            p11 = src_pt(gx + 1, gy + 1)
            p10 = src_pt(gx + 1, gy)
            quad = (p00[0], p00[1], p01[0], p01[1], p11[0], p11[1], p10[0], p10[1])
            mesh.append((dst_box, quad))

    r, g, b, a = walk_cell.split()
    pr = ImageChops.multiply(r, a).transform((w, h), Image.MESH, mesh, Image.BICUBIC)
    pg = ImageChops.multiply(g, a).transform((w, h), Image.MESH, mesh, Image.BICUBIC)
    pb = ImageChops.multiply(b, a).transform((w, h), Image.MESH, mesh, Image.BICUBIC)
    pa = a.transform((w, h), Image.MESH, mesh, Image.BICUBIC)

    ab = pa.tobytes()
    prb, pgb, pbb = pr.tobytes(), pg.tobytes(), pb.tobytes()
    nr, ng, nb = bytearray(w * h), bytearray(w * h), bytearray(w * h)
    for i, av in enumerate(ab):
        if av > 3:
            nr[i] = min(255, (prb[i] * 255 + (av >> 1)) // av)
            ng[i] = min(255, (pgb[i] * 255 + (av >> 1)) // av)
            nb[i] = min(255, (pbb[i] * 255 + (av >> 1)) // av)

    rgb = Image.merge("RGB", (
        Image.frombytes("L", (w, h), bytes(nr)),
        Image.frombytes("L", (w, h), bytes(ng)),
        Image.frombytes("L", (w, h), bytes(nb)),
    ))
    rgb = dilate_rgb_edges(rgb, pa, passes=3)
    rgb.putalpha(pa)
    return rgb


def pad_sheet_white_border(rgb_im, border=16):
    """Adds a pure #FFFFFF border around sheets where bottom-row paws sit within 1-2px of the edge
    so flood-fill reaches around every paw cleanly."""
    out = Image.new("RGB", (rgb_im.width + border * 2, rgb_im.height + border * 2), (255, 255, 255))
    out.paste(rgb_im, (border, border))
    return out, border


def extract_padded_cell(sheet, x_rng, y_rng, holes):
    w, h = sheet.size
    pad = 16
    psheet, b = pad_sheet_white_border(sheet, border=pad)
    pw, ph = psheet.size
    box = (
        (b + x_rng[0] * w) / pw,
        (b + y_rng[0] * h) / ph,
        (b + x_rng[1] * w) / pw,
        (b + y_rng[1] * h) / ph,
    )
    # Pad the cropped cell with 8px of white on its 4 edges too so paws touching a crop edge still flood-fill cleanly
    cx0, cy0 = int(round(box[0] * pw)), int(round(box[1] * ph))
    cx1, cy1 = int(round(box[2] * pw)), int(round(box[3] * ph))
    sub = psheet.crop((cx0, cy0, cx1, cy1))
    sub_pad = Image.new("RGB", (sub.width + 16, sub.height + 16), (255, 255, 255))
    sub_pad.paste(sub, (8, 8))
    m = matte_white_cell(sub_pad, (0.0, 0.0, 1.0, 1.0), interior_holes=holes, hole_min_px=150)
    return trim_alpha(m, threshold=20)


def process_cats():
    CELL = 256
    PAD_BOT = 10  # paws rest at y = 246 (matches origin y = 244)
    sheets_cache = {}
    built_cats = {}

    for coat, sfile, y_rng, x_sit, x_five, flip_five, x_sitr, x_walkr, holes in CAT_SPECS:
        if sfile not in sheets_cache:
            sheets_cache[sfile] = Image.open(os.path.join(HD_SRC, sfile)).convert("RGB")
        sh = sheets_cache[sfile]

        p_sit = extract_padded_cell(sh, x_sit, y_rng, holes)
        p_five = extract_padded_cell(sh, x_five, y_rng, holes)
        if flip_five:
            p_five = p_five.transpose(Image.FLIP_LEFT_RIGHT)
        p_sitr = extract_padded_cell(sh, x_sitr, y_rng, holes)
        p_walkr = extract_padded_cell(sh, x_walkr, y_rng, holes)

        # Fit each pose cleanly into 256x256 with paws grounded at y = CELL - PAD_BOT (246)
        f0 = fit_in_canvas(p_sit,   CELL, CELL, pad_x=14, pad_top=12, pad_bot=PAD_BOT, align_bottom=True)
        f1 = fit_in_canvas(p_five,  CELL, CELL, pad_x=12, pad_top=8,  pad_bot=PAD_BOT, align_bottom=True)
        f2 = fit_in_canvas(p_sitr,  CELL, CELL, pad_x=14, pad_top=12, pad_bot=PAD_BOT, align_bottom=True)
        w_base = fit_in_canvas(p_walkr, CELL, CELL, pad_x=10, pad_top=16, pad_bot=PAD_BOT, align_bottom=True)

        f3 = make_walk_stride(w_base, +1.0)
        f4 = make_walk_stride(w_base, -1.0)
        f5 = f2.transpose(Image.FLIP_LEFT_RIGHT)
        f6 = f3.transpose(Image.FLIP_LEFT_RIGHT)
        f7 = f4.transpose(Image.FLIP_LEFT_RIGHT)

        strip = Image.new("RGBA", (CELL * 8, CELL), (0, 0, 0, 0))
        for idx, frm in enumerate([f0, f1, f2, f3, f4, f5, f6, f7]):
            strip.alpha_composite(frm, (idx * CELL, 0))

        out_path = os.path.join(ART_DIR, "cats", f"cat_{coat}.png")
        strip.save(out_path, "PNG")
        built_cats[coat] = strip
        print(f"  cat_{coat:10s} -> {strip.width}x{strip.height} (8 frames @ 256x256, scale 0.5)")

    return built_cats


def fix_rack_frames():
    """Fixes rack_frame_1..4.png and rig_chassis_1..4.png whose source sheet had a #000000 black
    background (leaving opaque black outer corners & inner tank windows). Flood-fills exterior and
    enclosed black cavities to alpha=0 with smooth 8-bit anti-aliased rims + RGB edge dilation."""
    rig_dir = os.path.join(ART_DIR, "rig")
    for n in range(1, 5):
        for prefix in ("rack_frame_", "rig_chassis_"):
            fpath = os.path.join(rig_dir, f"{prefix}{n}.png")
            if not os.path.exists(fpath):
                continue
            im = Image.open(fpath).convert("RGBA")
            w, h = im.size
            # Pad with 4px pure black so exterior floodfill reaches around all 4 sides cleanly
            pad_im = Image.new("RGB", (w + 8, h + 8), (0, 0, 0))
            pad_im.paste(im.convert("RGB"), (4, 4))
            pw, ph = pad_im.size
            r, g, b = pad_im.split()
            mx = ImageChops.lighter(ImageChops.lighter(r, g), b)
            mx_b = mx.tobytes()

            # Black background / window cavity mask: max(R,G,B) <= 20 -> 255
            blk = Image.frombytes("L", (pw, ph), bytes(255 if v <= 20 else 0 for v in mx_b))
            # Flood exterior from (0,0) with 128, and also flood large interior tank window cavities (>= 90 px)
            ImageDraw.floodfill(blk, (0, 0), 128)
            bb_arr = bytearray(blk.tobytes())
            vis = bytearray(pw * ph)
            for st in range(pw * ph):
                if bb_arr[st] == 255 and not vis[st]:
                    q = [st]
                    vis[st] = 1
                    comp = []
                    while q:
                        cur = q.pop()
                        comp.append(cur)
                        cx_, cy_ = cur % pw, cur // pw
                        for nb_idx in (cur - 1 if cx_ > 0 else -1, cur + 1 if cx_ + 1 < pw else -1,
                                       cur - pw if cy_ > 0 else -1, cur + pw if cy_ + 1 < ph else -1):
                            if nb_idx >= 0 and bb_arr[nb_idx] == 255 and not vis[nb_idx]:
                                vis[nb_idx] = 1
                                q.append(nb_idx)
                    if len(comp) >= 85:
                        for idx_p in comp:
                            bb_arr[idx_p] = 128

            bg_mask = Image.frombytes("L", (pw, ph), bytes(255 if v == 128 else 0 for v in bb_arr))
            rim = bg_mask.filter(ImageFilter.MaxFilter(5))
            bg_b = bg_mask.tobytes()
            rim_b = rim.tobytes()
            ab = bytearray(pw * ph)
            for i in range(pw * ph):
                if bg_b[i] == 255:
                    ab[i] = 0
                elif rim_b[i] == 255:
                    ab[i] = max(0, min(255, (mx_b[i] - 12) * 255 // 36))
                else:
                    ab[i] = 255
            a_crop = Image.frombytes("L", (pw, ph), bytes(ab)).crop((4, 4, 4 + w, 4 + h))
            rgb_crop = pad_im.crop((4, 4, 4 + w, 4 + h))
            rgb_dil = dilate_rgb_edges(rgb_crop, a_crop, passes=4)
            rgb_dil.putalpha(a_crop)
            rgb_dil.save(fpath, "PNG")
    print("  Cleaned black cavities & outer corners on rack_frame_1..4 & rig_chassis_1..4")


def save_crisp_rgb(src_name, dst_rel, w, h, sharp=42):
    im = Image.open(os.path.join(HD_SRC, src_name)).convert("RGB")
    rs = im.resize((w, h), Image.LANCZOS)
    if sharp > 0:
        rs = rs.filter(ImageFilter.UnsharpMask(radius=0.85, percent=sharp, threshold=2))
    out_path = os.path.join(ART_DIR, dst_rel)
    rs.save(out_path, "PNG")
    print(f"  {dst_rel:28s} -> {w}x{h}")
    return rs


def enable_mipmaps_on_imports():
    targets = [os.path.join(ART_DIR, "cats", f) for f in os.listdir(os.path.join(ART_DIR, "cats")) if f.endswith(".png.import")]
    for env_f in ["world_map.png.import", "production.png.import", "wasteland.png.import", "smokehouse.png.import", "truck_cat.png.import"]:
        p = os.path.join(ART_DIR, "env", env_f)
        if os.path.exists(p):
            targets.append(p)
    changed = 0
    for imp_path in targets:
        with open(imp_path, "r", encoding="utf-8") as f:
            txt = f.read()
        new_txt = txt.replace("mipmaps/generate=false", "mipmaps/generate=true")
        if new_txt != txt:
            with open(imp_path, "w", encoding="utf-8", newline="\n") as f:
                f.write(new_txt)
            changed += 1
    print(f"  Enabled mipmaps/generate=true on {changed} .import files")


def patch_art_manifest():
    manifest_path = os.path.join(ROOT, "data", "art_manifest.gd")
    with open(manifest_path, "r", encoding="utf-8") as f:
        txt = f.read()

    # Update all 12 cat_* entries to 2048x256 @ scale 0.5, origin (128, 244)
    txt = re.sub(
        r'("cat_[a-z]+":\s*\{"path":\s*"res://assets/sprites/cats/cat_[a-z]+\.png",\s*)"size":\s*Vector2\(1024,\s*128\),\s*"hframes":\s*8,\s*"scale":\s*S,\s*"origin":\s*Vector2\(64,\s*122\)\}',
        r'\1"size": Vector2(2048, 256), "hframes": 8, "scale": 0.5, "origin": Vector2(128, 244)}',
        txt,
    )

    replacements = {
        '"bg_world_map": {"path": "res://assets/sprites/env/world_map.png", "size": Vector2(618, 600), "scale": S, "origin": Vector2(0, 0)},':
            '"bg_world_map": {"path": "res://assets/sprites/env/world_map.png", "size": Vector2(1236, 1200), "scale": 0.5, "origin": Vector2(0, 0)},',
        '"bg_production": {"path": "res://assets/sprites/env/production.png", "size": Vector2(618, 600), "scale": S, "origin": Vector2(0, 0)},':
            '"bg_production": {"path": "res://assets/sprites/env/production.png", "size": Vector2(1236, 1200), "scale": 0.5, "origin": Vector2(0, 0)},',
        '"bg_wasteland": {"path": "res://assets/sprites/env/wasteland.png", "size": Vector2(1281, 720), "scale": S, "origin": Vector2(0, 0)},':
            '"bg_wasteland": {"path": "res://assets/sprites/env/wasteland.png", "size": Vector2(1920, 1080), "scale": 0.6667, "origin": Vector2(0, 0)},',
        '"bg_smokehouse": {"path": "res://assets/sprites/env/smokehouse.png", "size": Vector2(1281, 720), "scale": S, "origin": Vector2(0, 0)},':
            '"bg_smokehouse": {"path": "res://assets/sprites/env/smokehouse.png", "size": Vector2(1920, 1080), "scale": 0.6667, "origin": Vector2(0, 0)},',
    }
    for old, new in replacements.items():
        if old in txt:
            txt = txt.replace(old, new)

    with open(manifest_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(txt)
    print("  Patched data/art_manifest.gd")


def build_qa_sheet(chef_cat, built_cats):
    qa = Image.new("RGBA", (1760, 1240), (20, 27, 32, 255))
    # Top row: Longhaired Grey Tabby Chef Cat at 1.5x + Sit & High-Five showcase of all 12 coats!
    chef_big = chef_cat.resize((int(chef_cat.width * 1.5), int(chef_cat.height * 1.5)), Image.LANCZOS)
    qa.alpha_composite(chef_big, (28, 24))

    # Show all 12 cat coats (Frames 0, 1, 2, 3, 4) across 2 columns of 6 coats!
    coats_ordered = [c[0] for c in CAT_SPECS]
    for idx, coat in enumerate(coats_ordered):
        strip = built_cats[coat]
        col_grp = idx // 6
        row_grp = idx % 6
        bx = 28 + col_grp * 860
        by = 235 + row_grp * 164
        for fi, f_idx in enumerate([0, 1, 2, 3, 4]):
            cell = strip.crop((f_idx * 256, 0, (f_idx + 1) * 256, 256)).resize((154, 154), Image.LANCZOS)
            qa.alpha_composite(cell, (bx + fi * 164, by))

    qa_path = os.path.join(BRAIN, "scratch", "qa_batch4_cats.png")
    os.makedirs(os.path.dirname(qa_path), exist_ok=True)
    qa.convert("RGB").save(qa_path, "PNG")
    print(f"Saved QA sheet: {qa_path}")


def main():
    print("1. Staging Batch 4 master paintings...")
    stage_masters()
    print("2. Building fluffy longhaired grey tabby chef cat...")
    chef = process_longhair_chef_cat()
    print("3. Building 12 HD 8-frame cat sprite sheets...")
    cats = process_cats()
    print("4. Saving 4 HD hub & menu background illustrations...")
    save_crisp_rgb("world_map_hd.png",  os.path.join("env", "world_map.png"),  1236, 1200)
    save_crisp_rgb("production_hd.png", os.path.join("env", "production.png"), 1236, 1200)
    save_crisp_rgb("wasteland_hd.png",  os.path.join("env", "wasteland.png"),  1920, 1080)
    save_crisp_rgb("smokehouse_hd.png", os.path.join("env", "smokehouse.png"), 1920, 1080)
    print("5. Cleaning rack_frame_1..4 cavities, enabling mipmaps & updating art_manifest.gd...")
    fix_rack_frames()
    enable_mipmaps_on_imports()
    patch_art_manifest()
    print("6. Rendering Batch 4 Cat QA sheet...")
    build_qa_sheet(chef, cats)
    print("Batch 4 asset generation complete!")


if __name__ == "__main__":
    main()
