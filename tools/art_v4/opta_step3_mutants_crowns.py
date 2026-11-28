#!/usr/bin/env python3
"""Option A Step 3 — All 43 Mutants & Bosses + All 16 Boss Headpieces + Elite/Boss Marks (1:1 Crunch-Ink Pixel Art):
1. Restores the 27 pristine, hand-animated 8-frame Option A pixel sheets from art_src/monsters_v0945/sheets/
   at their exact 1:1 native pixel resolution (zero blurry upscaling!).
2. Replaces all 16 flat-yellow blob, hard-cropped, and duplicate _alt slots by extracting 16 genuine
   Option A Crunch-Ink Biomechanical Pixel Art creatures directly from the user's Option A concept sheets
   and animating them into crisp 1:1 8-frame pixel-art walk sheets (shared 32-color MEDIANCUT palette,
   dither=NONE, 1px #141013 dark ink contour).
3. Builds all 16 grimdark wasteland Boss Headpieces (72x72 @ scale 1.0) and fx_elite_mark (32x32 @ scale 1.0)
   + fx_boss_mark (48x48 @ scale 1.0) in 1:1 Option A Crunch-Ink Grimdark Pixel Art.
"""
import json
import os
import re
import shutil
import sys

sys.modules["numpy"] = None
sys.modules["numpy.typing"] = None

from PIL import Image, ImageDraw, ImageEnhance, ImageOps

sys.path.insert(0, os.path.dirname(__file__))
from opta_core import animate_crunch_walk_8frames, fit_crunch_in_canvas, matte_flat_bg

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ART_DIR = os.path.join(ROOT, "assets", "sprites")
HD_SRC = os.path.join(ROOT, "art_src", "hd_v0101")
OPTA_SRC = os.path.join(ROOT, "art_src", "opta_v0101")
MON_SRC = os.path.join(ROOT, "art_src", "monsters_v0945")
BRAIN = r"C:\Users\Brian\.gemini\antigravity\brain\56634370-696a-4369-bcc8-bdff156d7ba8"
UPLOAD = os.path.join(BRAIN, ".user_uploaded")


def grim_grade(rgba_im, dark=0.78, contrast=1.32, sat=0.92):
    r, g, b, a = rgba_im.convert("RGBA").split()
    rgb = Image.merge("RGB", (r, g, b))
    rgb = ImageEnhance.Brightness(rgb).enhance(dark)
    rgb = ImageEnhance.Contrast(rgb).enhance(contrast)
    rgb = ImageEnhance.Color(rgb).enhance(sat)
    rgb.putalpha(a)
    return rgb


def build_crowns_and_marks():
    sa = Image.open(os.path.join(HD_SRC, "bosspiece_sheet_a.png")).convert("RGB")
    sb = Image.open(os.path.join(HD_SRC, "bosspiece_sheet_b.png")).convert("RGB")
    bm = Image.open(os.path.join(HD_SRC, "bosses_and_marks.png")).convert("RGB")

    def cell_4x2(col, row):
        return (col * 0.25 + 0.008, row * 0.50 + 0.015, (col + 1) * 0.25 - 0.008, (row + 1) * 0.50 - 0.015)

    piece_specs = [
        ("outskirts",      sa, (0.008, 0.015, 0.258, 0.485), True,  90),
        ("junk_bazaar",    sa, (0.272, 0.015, 0.492, 0.485), True,  90),
        ("drive_in",       sa, cell_4x2(2, 0), True,  70),
        ("food_court",     sa, cell_4x2(3, 0), True,  70),
        ("rust_flats",     sa, cell_4x2(0, 1), True,  90),
        ("scrap_mountain", sa, cell_4x2(1, 1), True,  70),
        ("tank_graveyard", sa, cell_4x2(2, 1), False, 200),
        ("smelter_pits",   sa, cell_4x2(3, 1), False, 200),
        ("glow_crater",    sb, cell_4x2(0, 0), True,  60),
        ("reactor_row",    sb, cell_4x2(1, 0), False, 200),
        ("neon_strip",     sb, cell_4x2(2, 0), True,  60),
        ("static_fields",  sb, cell_4x2(3, 0), True,  50),
        ("sewer_delta",    sb, cell_4x2(0, 1), True,  50),
        ("flesh_farms",    sb, cell_4x2(1, 1), True,  60),
        ("fungal_bog",     sb, cell_4x2(2, 1), True,  60),
        ("bloat_marsh",    sb, cell_4x2(3, 1), False, 200),
    ]

    bp_dir = os.path.join(ART_DIR, "enemies", "boss_pieces")
    os.makedirs(bp_dir, exist_ok=True)
    bp_meta = {}
    bp_imgs = {}
    CW, CH = 72, 72
    for dest, sheet, box, holes, hmin in piece_specs:
        crop = grim_grade(matte_flat_bg(sheet, box, interior_holes=holes, hole_min_px=hmin), dark=0.78, contrast=1.34, sat=0.92)
        im = fit_crunch_in_canvas(crop, CW, CH, pad_x=2, pad_top=2, pad_bot=2, align_bottom=True, n_colors=22)
        im.save(os.path.join(bp_dir, f"{dest}.png"), "PNG")
        bp_meta[f"bosspiece_{dest}"] = ((CW, CH), 1.0, (CW // 2, CH - 9))
        bp_imgs[dest] = im

    fx_dir = os.path.join(ART_DIR, "fx")
    elite_crop = grim_grade(matte_flat_bg(bm, (0.395, 0.50, 0.66, 0.99), interior_holes=False), dark=0.84, contrast=1.30, sat=1.02)
    elite_im = fit_crunch_in_canvas(elite_crop, 32, 32, pad_x=1, pad_top=1, pad_bot=1, align_bottom=True, n_colors=16)
    elite_im.save(os.path.join(fx_dir, "elite_mark.png"), "PNG")

    boss_m_crop = grim_grade(matte_flat_bg(bm, (0.67, 0.50, 0.99, 0.99), interior_holes=True, hole_min_px=60), dark=0.82, contrast=1.32, sat=1.04)
    boss_m_im = fit_crunch_in_canvas(boss_m_crop, 48, 48, pad_x=2, pad_top=2, pad_bot=2, align_bottom=True, n_colors=20)
    boss_m_im.save(os.path.join(fx_dir, "boss_mark.png"), "PNG")

    return bp_meta, bp_imgs, elite_im, boss_m_im


def build_mutants_and_bosses():
    os.makedirs(OPTA_SRC, exist_ok=True)
    # Archive the user's Option A concept sheets into art_src/opta_v0101 for reproducibility
    sheet_files = {
        "m1": "media_1795900007103_1a43f415.jpg",
        "m2": "media_1795900083146_6d45bcf8.jpg",
        "m3": "media_1795900093044_64aef35b.jpg",
        "m4": "media_1795900100963_6ca44402.jpg",
        "m5": "media_1795900108938_29947340.jpg",
        "m7": "media_1795900128208_94cdb106.jpg",
    }
    sheets = {}
    for k, fn in sheet_files.items():
        p = os.path.join(UPLOAD, fn)
        im = Image.open(p).convert("RGB")
        im.save(os.path.join(OPTA_SRC, f"monsters_{k}.png"), "PNG")
        sheets[k] = im
    opta_lineup = Image.open(os.path.join(BRAIN, "opt_a_crunch_pixel_monsters_1795900397250.jpg")).convert("RGB")
    opta_lineup.save(os.path.join(OPTA_SRC, "monsters_lineup_opta.png"), "PNG")
    sheets["opta"] = opta_lineup

    def extract_opta(skey, box, flip=False, holes=False):
        im = matte_flat_bg(sheets[skey], box, tol=36, interior_holes=holes, hole_min_px=70, drop_shadow=True)
        return ImageOps.mirror(im) if flip else im

    # 16 genuine Option A Crunch-Ink Biomechanical Pixel Art replacements for all weak/blob/cropped/duplicate slots!
    OPTA_REPLACEMENTS = {
        # Balanced weak blobs & duplicates -> genuine Option A biomechanical mutants!
        "enemy_skitter_balanced":      (extract_opta("m2", (0.20, 0.01, 0.47, 0.30), flip=False, holes=True),  "hound", None),
        "enemy_skitter_balanced_alt":  (extract_opta("m4", (0.01, 0.59, 0.25, 0.97), flip=False, holes=False), "hound", None),
        "enemy_shambler_balanced_alt": (extract_opta("m3", (0.005, 0.01, 0.25, 0.36), flip=False, holes=False),"biped", None),
        "enemy_glowbag_balanced":      (extract_opta("m2", (0.47, 0.01, 0.73, 0.31), flip=False, holes=False), "biped", None),
        "enemy_glowbag_balanced_alt":  (extract_opta("m3", (0.50, 0.01, 0.76, 0.36), flip=False, holes=True),  "biped", None),
        "enemy_scrapper_balanced_alt": (extract_opta("m4", (0.73, 0.01, 0.985, 0.37), flip=False, holes=False),"biped", None),

        # Armor duplicate _alt slots -> distinct Option A armored biomechs!
        "enemy_shambler_armor_alt":    (extract_opta("m3", (0.02, 0.64, 0.26, 0.97), flip=False, holes=True),  "hound", None),
        "enemy_skitter_armor_alt":     (extract_opta("opta", (0.505, 0.28, 0.752, 0.805), flip=False, holes=True),"hound", None),
        "enemy_glowbag_armor_alt":     (extract_opta("m4", (0.25, 0.01, 0.54, 0.26), flip=False, holes=False), "hound", None),
        "boss_armor_alt":              (extract_opta("m4", (0.74, 0.62, 0.99, 0.98), flip=False, holes=False), "boss_heavy", (0.34, 0.14)),

        # Shield duplicate _alt slots -> distinct Option A cyan-arc Tesla biomechs!
        "enemy_shambler_shield_alt":   (extract_opta("m7", (0.03, 0.32, 0.26, 0.62), flip=False, holes=True),  "biped", None),
        "enemy_glowbag_shield_alt":    (extract_opta("m2", (0.005, 0.31, 0.32, 0.65), flip=False, holes=True), "biped", None),
        "enemy_scrapper_shield_alt":   (extract_opta("opta", (0.245, 0.15, 0.515, 0.795), flip=True, holes=True), "hound", None),

        # Health cropped blob & duplicate _alt -> distinct Option A visceral flesh horrors!
        "enemy_glowbag_health":        (extract_opta("m7", (0.005, 0.01, 0.23, 0.32), flip=False, holes=False),"biped", None),
        "enemy_glowbag_health_alt":    (extract_opta("m7", (0.79, 0.01, 0.995, 0.31), flip=False, holes=False),"biped", None),
        "boss_health_alt":             (extract_opta("m1", (0.08, 0.01, 0.90, 0.94), flip=False, holes=True),  "boss_heavy", (0.28, 0.14)),
    }

    mp = json.load(open(os.path.join(MON_SRC, "mapping.json"), encoding="utf-8"))
    TYPE = {"shambler": "shambler", "skitter": "skitter", "glowbag": "glowbag", "scrapper": "scrapper", "tumor_hulk": "hulk", "boss": "boss"}
    ORDER = ["shambler", "skitter", "glowbag", "scrapper", "tumor_hulk", "boss"]
    THEMES = ["balanced", "armor", "shield", "health"]
    FPS = {"shambler": 11.0, "skitter": 15.0, "glowbag": 10.0, "scrapper": 8.5, "tumor_hulk": 7.0, "boss": 6.5}

    # Exact head points from main for the 4 restored v0945 bosses
    MAIN_BOSS_HEADS = {
        "boss_balanced": (60, 57),
        "boss_armor":    (46, 114),
        "boss_shield":   (58, 59),
        "boss_health":   (96, 28),
    }

    enemies_dir = os.path.join(ART_DIR, "enemies")
    os.makedirs(enemies_dir, exist_ok=True)
    keys = sorted(mp, key=lambda k: (ORDER.index(mp[k]["type"]), THEMES.index(mp[k]["theme"]), mp[k]["look"] != "main"))
    manifest_blocks = []
    preview_frames = []

    for fid in keys:
        m = mp[fid]
        t_short = TYPE[m["type"]]
        is_boss = (t_short == "boss")
        if is_boss:
            file_stem = "boss_" + m["theme"] + ("_alt" if m["look"] == "second" else "")
            art_id = file_stem
        else:
            file_stem = t_short + ("" if m["theme"] == "balanced" else "_" + m["theme"]) + ("_alt" if m["look"] == "second" else "")
            art_id = "enemy_" + file_stem

        dst_png = os.path.join(enemies_dir, f"{file_stem}.png")
        on_w, on_h = m["on_screen"]

        if fid in OPTA_REPLACEMENTS:
            base_im, gait, head_uv = OPTA_REPLACEMENTS[fid]
            aspect = base_im.width / float(max(1, base_im.height))
            if is_boss:
                th1 = max(185, int(round(on_h * 1.02)))
                tw1 = min(260, max(int(round(on_w * 0.92)), int(round(th1 * aspect))))
            else:
                th1 = max(76, int(round(on_h * 1.04)))
                tw1 = min(220, max(76, int(round(th1 * aspect))))
            fw1 = tw1 + 10
            fh1 = th1 + 8
            strip, ox, top_y = animate_crunch_walk_8frames(base_im, fw1, fh1, gait=gait, pad=4, n_colors=32)
            strip.save(dst_png, "PNG")
            n_fr = 8
            sc_val = "S"
            orig = (ox, fh1 - 2)
            if is_boss and head_uv is not None:
                hx = int(round(fw1 * head_uv[0]))
                hy = int(round(fh1 * head_uv[1]))
                head_pt = (hx, hy)
            else:
                head_pt = (ox, top_y + 6)
            preview_frames.append((file_stem, strip.crop((0, 0, fw1, fh1))))
        else:
            # Restore genuine 1:1 hand-animated Option A pixel sheet from art_src/monsters_v0945/sheets/!
            src_path = os.path.join(MON_SRC, "sheets", f"{fid}.png")
            shutil.copy2(src_path, dst_png)
            src_im = Image.open(dst_png).convert("RGBA")
            n_fr = m["frames"]
            fw1, fh1 = m["frame"]
            sc_num = round(float(m["scale"]), 4)
            sc_val = "S" if abs(sc_num - 1.0) < 0.001 else str(sc_num)
            # Compute horizontal centroid of frame 0
            a0 = src_im.crop((0, 0, fw1, fh1)).getchannel("A")
            bb = a0.point(lambda v: 255 if v > 16 else 0).getbbox() or (0, 0, fw1, fh1)
            ox = (bb[0] + bb[2]) // 2
            orig = (ox, fh1 - 2)
            head_pt = MAIN_BOSS_HEADS.get(art_id, (ox, 28))
            preview_frames.append((file_stem, src_im.crop((0, 0, fw1, fh1))))

        pts_line = f'\n\t\t"points": {{"head": Vector2({head_pt[0]}, {head_pt[1]})}},' if is_boss else ""
        frames_csv = ", ".join(str(i) for i in range(n_fr))
        block = (
            f'\t"{art_id}": {{\n'
            f'\t\t"path": "res://assets/sprites/enemies/{file_stem}.png", "size": Vector2({fw1 * n_fr}, {fh1}),\n'
            f'\t\t"hframes": {n_fr}, "vframes": 1, "scale": {sc_val}, "origin": Vector2({orig[0]}, {orig[1]}),{pts_line}\n'
            f'\t\t"name": "{m["name"]}",\n'
            f'\t\t"anims": {{"walk": {{"frames": [{frames_csv}], "fps": {FPS[m["type"]]}, "loop": true}}}},\n'
            f'\t}},\n'
        )
        manifest_blocks.append(block)

    return "".join(manifest_blocks), preview_frames


def patch_manifest_step3(bp_meta, mutants_txt):
    manifest_path = os.path.join(ROOT, "data", "art_manifest.gd")
    s = open(manifest_path, encoding="utf-8").read()

    BEGIN = "\t# >>> mutants: generated by tools/art_pipeline/monsters_v0945.py (do not edit by hand)\n"
    END = "\t# <<< mutants\n"
    i0 = s.index("\t# >>> mutants")
    i1 = s.index(END)
    s = s[:i0] + BEGIN + mutants_txt + s[i1:]

    for bpid, (sz, _sc, orig) in bp_meta.items():
        dest = bpid.replace("bosspiece_", "")
        line = f'\t"{bpid}": {{"path": "res://assets/sprites/enemies/boss_pieces/{dest}.png", "size": Vector2({sz[0]}, {sz[1]}), "scale": S, "origin": Vector2({orig[0]}, {orig[1]})}},'
        s = re.sub(rf'^\t"{re.escape(bpid)}": \{{.*$', line, s, flags=re.M)

    s = re.sub(
        r'^\t"fx_elite_mark": \{.*$',
        '\t"fx_elite_mark": {"path": "res://assets/sprites/fx/elite_mark.png", "size": Vector2(32, 32), "scale": S, "origin": Vector2(16, 31)},',
        s, flags=re.M,
    )
    s = re.sub(
        r'^\t"fx_boss_mark": \{.*$',
        '\t"fx_boss_mark": {"path": "res://assets/sprites/fx/boss_mark.png", "size": Vector2(48, 48), "scale": S, "origin": Vector2(24, 46)},',
        s, flags=re.M,
    )
    open(manifest_path, "w", encoding="utf-8", newline="\n").write(s)


def build_qa_sheet(preview_frames, bp_imgs):
    cw, ch = 220, 150
    qa = Image.new("RGBA", (cw * 6, ch * 9), (154, 150, 140, 255))
    d = ImageDraw.Draw(qa)
    for idx, (stem, f0) in enumerate(preview_frames):
        col, row = idx % 6, idx // 6
        sc = min((cw - 14) / max(1.0, f0.width), (ch - 26) / max(1.0, f0.height))
        rs = f0.resize((max(1, int(f0.width * sc)), max(1, int(f0.height * sc))), Image.Resampling.NEAREST)
        qa.alpha_composite(rs, (col * cw + (cw - rs.width) // 2, row * ch + (ch - 22 - rs.height)))
        d.text((col * cw + 6, row * ch + ch - 18), stem, fill=(20, 16, 19, 255))
    # Row 8: sample of 6 grimdark pixel boss crowns at 2x NEAREST
    for ci, dest in enumerate(["outskirts", "junk_bazaar", "rust_flats", "glow_crater", "neon_strip", "flesh_farms"]):
        cim = bp_imgs[dest].resize((112, 112), Image.Resampling.NEAREST)
        qa.alpha_composite(cim, (ci * cw + (cw - 112) // 2, 7 * ch + 60 + (ch - 130)))
    out_qa = os.path.join(BRAIN, "scratch", "qa_opta_step3_mutants.png")
    qa.convert("RGB").save(out_qa, "PNG")
    print("Saved QA sheet:", out_qa)


def main():
    print("1. Building Option A Crunch-Ink Boss Headpieces & Marks...")
    bp_meta, bp_imgs, _, _ = build_crowns_and_marks()
    print("2. Building all 43 Option A Crunch-Ink Mutants & Bosses...")
    mutants_txt, previews = build_mutants_and_bosses()
    print("3. Patching data/art_manifest.gd...")
    patch_manifest_step3(bp_meta, mutants_txt)
    print("4. Rendering Step 3 QA sheet...")
    build_qa_sheet(previews, bp_imgs)
    print("Option A Step 3 complete!")


if __name__ == "__main__":
    main()
