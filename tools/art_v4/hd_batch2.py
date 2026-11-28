#!/usr/bin/env python3
"""Batch 2 HD Painterly Art Pipeline (pure Pillow C-accelerated):
1. Updates truck_cat.png with the cuter silver-grey & charcoal tabby butcher-chef cat (2 poses @ 2x HD).
2. Builds all 16 destination boss headpieces (bosspiece_<dest>.png, 152x152 @ scale 0.5) with zero severed heads.
3. Upgrades fx_elite_mark (64x64 @ scale 0.5) and fx_boss_mark (96x96 @ scale 0.5) in painterly HD.
4. Builds 8-frame seamless skeletal/mesh walk-cycle sheets at 2x HD for all 6 boss sheets (4 themes + 2 alts)
   and 19 core/variant mutant sheets (replacing all flat yellow blobs, puddle crops, and duplicate silhouettes),
   AND applies a 2x painterly edge-smoothing & anti-aliased alpha upgrade to the remaining 18 themed mutant sheets.
5. Patches data/art_manifest.gd cleanly and writes dark-background QA sheets.
"""
import json
import math
import os
import re
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter, ImageOps

import sys
sys.path.insert(0, os.path.dirname(__file__))
from hd_batch1 import dilate_rgb_edges, fit_in_canvas, matte_white_cell, smooth_resize

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ART_DIR = os.path.join(ROOT, "assets", "sprites")
HD_SRC = os.path.join(ROOT, "art_src", "hd_v0101")
MON_SRC = os.path.join(ROOT, "art_src", "monsters_v0945")
BRAIN = r"C:\Users\Brian\.gemini\antigravity\brain\56634370-696a-4369-bcc8-bdff156d7ba8"

BATCH2_MASTERS = {
    "truck_cat_cute.png": os.path.join(BRAIN, "truck_cat_sheet_clean_1795893339348.jpg"),
    "bosspiece_sheet_a.png": os.path.join(BRAIN, "bosspiece_sheet_a_1795893323906.jpg"),
    "bosspiece_sheet_b.png": os.path.join(BRAIN, "bosspiece_sheet_b_1795893323582.jpg"),
    "bosses_and_marks.png": os.path.join(BRAIN, "bosses_and_marks_v3_1795893367714.jpg"),
    "mutants_core_hd.png": os.path.join(BRAIN, "mutants_core_hd_v3_1795893373130.jpg"),
    "mutants_extra_and_stack.png": os.path.join(BRAIN, "mutants_extra_and_stack_v3_1795893514005.jpg"),
}


def stage_batch2_masters():
    os.makedirs(HD_SRC, exist_ok=True)
    for dst_name, src_path in BATCH2_MASTERS.items():
        if os.path.exists(src_path):
            Image.open(src_path).convert("RGB").save(os.path.join(HD_SRC, dst_name), "PNG")


def build_cute_grey_tabby_cat():
    cm = Image.open(os.path.join(HD_SRC, "truck_cat_cute.png")).convert("RGB")
    cat0 = matte_white_cell(cm, (0.02, 0.02, 0.49, 0.98), interior_holes=False)
    cat1 = matte_white_cell(cm, (0.51, 0.02, 0.98, 0.98), interior_holes=False)
    target_h = 124
    k_cat = min(112.0 / cat0.width, float(target_h) / cat0.height, 112.0 / cat1.width, float(target_h) / cat1.height)
    cat_sheet = Image.new("RGBA", (232, 128), (0, 0, 0, 0))
    for idx, c_crop in enumerate([cat0, cat1]):
        cw, ch = int(round(c_crop.width * k_cat)), int(round(c_crop.height * k_cat))
        crs = smooth_resize(c_crop, cw, ch, sharp=42)
        px = idx * 116 + (116 - cw) // 2
        py = 128 - ch
        cat_sheet.alpha_composite(crs, (px, py))
    cat_sheet.save(os.path.join(ART_DIR, "env", "truck_cat.png"))
    return cat_sheet


def build_boss_pieces_and_marks():
    sa = Image.open(os.path.join(HD_SRC, "bosspiece_sheet_a.png")).convert("RGB")
    sb = Image.open(os.path.join(HD_SRC, "bosspiece_sheet_b.png")).convert("RGB")
    bm = Image.open(os.path.join(HD_SRC, "bosses_and_marks.png")).convert("RGB")

    # 4x2 grid helper
    def cell_4x2(col, row):
        x0 = col * 0.25 + 0.008
        x1 = (col + 1) * 0.25 - 0.008
        y0 = row * 0.50 + 0.015
        y1 = (row + 1) * 0.50 - 0.015
        return (x0, y0, x1, y1)

    piece_specs = [
        # Sheet A: Balanced & Armor
        ("outskirts", sa, (0.008, 0.015, 0.258, 0.485), True, 90),
        ("junk_bazaar", sa, (0.272, 0.015, 0.492, 0.485), True, 90),
        ("drive_in", sa, cell_4x2(2, 0), True, 70),
        ("food_court", sa, cell_4x2(3, 0), True, 70),
        ("rust_flats", sa, cell_4x2(0, 1), True, 90),
        ("scrap_mountain", sa, cell_4x2(1, 1), True, 70),
        ("tank_graveyard", sa, cell_4x2(2, 1), False, 200),
        ("smelter_pits", sa, cell_4x2(3, 1), False, 200),
        # Sheet B: Shield & Health
        ("glow_crater", sb, cell_4x2(0, 0), True, 60),
        ("reactor_row", sb, cell_4x2(1, 0), False, 200),
        ("neon_strip", sb, cell_4x2(2, 0), True, 60),
        ("static_fields", sb, cell_4x2(3, 0), True, 50),
        ("sewer_delta", sb, cell_4x2(0, 1), True, 50),
        ("flesh_farms", sb, cell_4x2(1, 1), True, 60),
        ("fungal_bog", sb, cell_4x2(2, 1), True, 60),
        ("bloat_marsh", sb, cell_4x2(3, 1), False, 200),
    ]

    bp_dir = os.path.join(ART_DIR, "enemies", "boss_pieces")
    os.makedirs(bp_dir, exist_ok=True)
    bp_meta = {}
    bp_imgs = {}
    CW, CH = 144, 144  # @ scale 0.5 -> 72x72 logical px on screen
    for dest, sheet, box, holes, hmin in piece_specs:
        crop = matte_white_cell(sheet, box, interior_holes=holes, hole_min_px=hmin)
        im = fit_in_canvas(crop, CW, CH, pad_x=6, pad_top=6, pad_bot=6, align_bottom=True)
        im.save(os.path.join(bp_dir, f"{dest}.png"))
        # Seat origin 14 texture px (7 screen px) up from bottom of crown so it caps the boss's brow firmly
        bp_meta[f"bosspiece_{dest}"] = ((CW, CH), 0.5, (CW // 2, CH - 18))
        bp_imgs[dest] = im

    # Elite & Boss Marks from bosses_and_marks Row 2 Col 1 & Col 2
    fx_dir = os.path.join(ART_DIR, "fx")
    elite_crop = matte_white_cell(bm, (0.395, 0.50, 0.66, 0.99), interior_holes=False)
    elite_im = fit_in_canvas(elite_crop, 64, 64, pad_x=3, pad_top=3, pad_bot=3, align_bottom=True)
    elite_im.save(os.path.join(fx_dir, "elite_mark.png"))

    boss_m_crop = matte_white_cell(bm, (0.67, 0.50, 0.99, 0.99), interior_holes=True, hole_min_px=60)
    boss_m_im = fit_in_canvas(boss_m_crop, 96, 96, pad_x=4, pad_top=4, pad_bot=4, align_bottom=True)
    boss_m_im.save(os.path.join(fx_dir, "boss_mark.png"))

    return bp_meta, bp_imgs, elite_im, boss_m_im


def tint_variant(rgba_im, r_mul=1.0, g_mul=1.0, b_mul=1.0, sat_mul=1.0, contrast_mul=1.0, hue_shift_deg=0.0):
    """Creates a distinct subspecies/alt palette variant while keeping ink outlines & alpha crisp."""
    r, g, b, a = rgba_im.split()
    rgb = Image.merge("RGB", (r, g, b))
    if abs(hue_shift_deg) > 0.5:
        hsv = rgb.convert("HSV")
        h_ch, s_ch, v_ch = hsv.split()
        shift = int(round(hue_shift_deg * 255.0 / 360.0)) % 256
        h_ch = h_ch.point(lambda h_val: (h_val + shift) % 256)
        rgb = Image.merge("HSV", (h_ch, s_ch, v_ch)).convert("RGB")
    if abs(sat_mul - 1.0) > 0.01:
        rgb = ImageEnhance.Color(rgb).enhance(sat_mul)
    if abs(contrast_mul - 1.0) > 0.01:
        rgb = ImageEnhance.Contrast(rgb).enhance(contrast_mul)
    rc, gc, bc = rgb.split()
    if abs(r_mul - 1.0) > 0.01:
        rc = rc.point(lambda v: max(0, min(255, int(v * r_mul + 0.5))))
    if abs(g_mul - 1.0) > 0.01:
        gc = gc.point(lambda v: max(0, min(255, int(v * g_mul + 0.5))))
    if abs(b_mul - 1.0) > 0.01:
        bc = bc.point(lambda v: max(0, min(255, int(v * b_mul + 0.5))))
    out = Image.merge("RGB", (rc, gc, bc))
    out = dilate_rgb_edges(out, a, passes=2)
    out.putalpha(a)
    return out


def animate_walk_8frames(base_rgba, frame_w, frame_h, gait="biped", pad=8):
    """Synthesizes a smooth, grounded, zero-flicker 8-frame walk-cycle strip using C-accelerated
    Pillow Image.MESH bicubic deformation + subtle emissive pulse."""
    # Fit base sprite inside (frame_w - 2*pad, frame_h - 2*pad), bottom-aligned
    avail_w = frame_w - 2 * pad
    avail_h = frame_h - 2 * pad
    k = min(avail_w / float(base_rgba.width), avail_h / float(base_rgba.height))
    sw = max(8, int(round(base_rgba.width * k)))
    sh = max(8, int(round(base_rgba.height * k)))
    spr = smooth_resize(base_rgba, sw, sh, sharp=42)

    still = Image.new("RGBA", (frame_w, frame_h), (0, 0, 0, 0))
    ox = (frame_w - sw) // 2
    oy = frame_h - 4 - sh
    still.alpha_composite(spr, (ox, oy))

    # Gait parameters in 2x HD texels
    if gait == "hound":
        stride_x, lift_y, bob_y, lean_x, writhe = 11.0, 5.5, 3.2, 4.5, 0.0
    elif gait == "boss_tentacle":
        stride_x, lift_y, bob_y, lean_x, writhe = 8.0, 3.0, 3.0, 3.5, 7.5
    elif gait == "boss_heavy":
        stride_x, lift_y, bob_y, lean_x, writhe = 8.5, 4.5, 3.8, 4.2, 0.0
    else:  # biped / brute
        stride_x, lift_y, bob_y, lean_x, writhe = 9.0, 4.5, 3.2, 3.8, 0.0

    NX, NY = 12, 10
    strip = Image.new("RGBA", (frame_w * 8, frame_h), (0, 0, 0, 0))

    # Precompute bright saturated emissive mask for subtle glow pulse
    r0, g0, b0, a0 = still.split()
    mx0 = ImageChops.lighter(ImageChops.lighter(r0, g0), b0)
    mn0 = ImageChops.darker(ImageChops.darker(r0, g0), b0)
    sat0 = ImageChops.subtract(mx0, mn0)
    glow_mask = ImageChops.darker(
        mx0.point(lambda v: max(0, min(255, (v - 165) * 3))),
        sat0.point(lambda v: max(0, min(255, (v - 35) * 3))),
    )

    for f_idx in range(8):
        ph = (2.0 * math.pi * f_idx) / 8.0
        # Double-step vertical bounce
        bob = bob_y * math.sin(2.0 * ph - 0.35)
        squash = 0.016 * math.cos(2.0 * ph - 0.35)

        def src_uv(gx, gy):
            u = gx / float(NX)
            v = gy / float(NY)
            x = gx * (frame_w / float(NX))
            y = gy * (frame_h / float(NY))

            # Inverse map: find source (sx, sy) for destination (x, y)
            # Upper body lean & breathing
            upper_w = max(0.0, 1.0 - v / 0.65)
            dx = -lean_x * upper_w * math.sin(ph - 0.5)
            dy = -bob * (1.0 - 0.55 * max(0.0, (v - 0.72) / 0.28))

            # Squash & stretch around bottom feet anchor (y = frame_h - 4)
            foot_y = frame_h - 4.0
            dy += (y - foot_y) * squash
            dx -= (x - frame_w * 0.5) * squash * 0.6

            # Lower body opposing stride & foot lift (v > 0.50)
            if v > 0.50:
                leg_t = ((v - 0.50) / 0.50) ** 1.35
                # Smoothly split front limbs (u < 0.48) vs rear limbs (u > 0.52)
                side = max(-1.0, min(1.0, (u - 0.49) * 5.5))
                dx -= stride_x * leg_t * side * math.sin(ph)
                front_lift = max(0.0, math.cos(ph)) * max(0.0, -side)
                back_lift = max(0.0, -math.cos(ph)) * max(0.0, side)
                dy += lift_y * leg_t * (front_lift + back_lift)

            if writhe > 0.0 and v > 0.38:
                wt = (v - 0.38) / 0.62
                dx -= writhe * wt * math.sin(ph + u * 4.2 + v * 2.5)
                dy -= (writhe * 0.35) * wt * math.cos(ph + u * 3.6)

            return (x + dx, y + dy)

        grid = [[src_uv(gx, gy) for gx in range(NX + 1)] for gy in range(NY + 1)]
        mesh = []
        for gy in range(NY):
            y0 = int(round(gy * frame_h / float(NY)))
            y1 = int(round((gy + 1) * frame_h / float(NY)))
            for gx in range(NX):
                x0 = int(round(gx * frame_w / float(NX)))
                x1 = int(round((gx + 1) * frame_w / float(NX)))
                p_tl = grid[gy][gx]
                p_bl = grid[gy + 1][gx]
                p_br = grid[gy + 1][gx + 1]
                p_tr = grid[gy][gx + 1]
                mesh.append(((x0, y0, x1, y1), (p_tl[0], p_tl[1], p_bl[0], p_bl[1], p_br[0], p_br[1], p_tr[0], p_tr[1])))

        # Transform premultiplied channels via C-accelerated Image.MESH + BICUBIC
        pr = ImageChops.multiply(r0, a0).transform((frame_w, frame_h), Image.MESH, mesh, Image.BICUBIC)
        pg = ImageChops.multiply(g0, a0).transform((frame_w, frame_h), Image.MESH, mesh, Image.BICUBIC)
        pb = ImageChops.multiply(b0, a0).transform((frame_w, frame_h), Image.MESH, mesh, Image.BICUBIC)
        pa = a0.transform((frame_w, frame_h), Image.MESH, mesh, Image.BICUBIC)
        gm = glow_mask.transform((frame_w, frame_h), Image.MESH, mesh, Image.BILINEAR)

        ab = pa.tobytes()
        prb, pgb, pbb = pr.tobytes(), pg.tobytes(), pb.tobytes()
        gmb = gm.tobytes()
        pulse = 1.0 + 0.14 * math.sin(ph)
        nr, ng, nb = bytearray(frame_w * frame_h), bytearray(frame_w * frame_h), bytearray(frame_w * frame_h)
        for i, av in enumerate(ab):
            if av > 3:
                rv = min(255, (prb[i] * 255 + (av >> 1)) // av)
                gv = min(255, (pgb[i] * 255 + (av >> 1)) // av)
                bv = min(255, (pbb[i] * 255 + (av >> 1)) // av)
                if gmb[i] > 12:
                    gf = (gmb[i] / 255.0) * (pulse - 1.0)
                    rv = max(0, min(255, int(rv * (1.0 + gf) + 0.5)))
                    gv = max(0, min(255, int(gv * (1.0 + gf) + 0.5)))
                    bv = max(0, min(255, int(bv * (1.0 + gf) + 0.5)))
                nr[i], ng[i], nb[i] = rv, gv, bv

        fr_rgb = Image.merge("RGB", (
            Image.frombytes("L", (frame_w, frame_h), bytes(nr)),
            Image.frombytes("L", (frame_w, frame_h), bytes(ng)),
            Image.frombytes("L", (frame_w, frame_h), bytes(nb)),
        ))
        fr_rgb = dilate_rgb_edges(fr_rgb, pa, passes=2)
        fr_rgb.putalpha(pa)
        strip.paste(fr_rgb, (f_idx * frame_w, 0))

    return strip, ox + sw // 2, oy


def smooth_upscale_legacy_sheet(src_sheet, n_frames, fw, fh):
    """Upgrades an existing animated PixelLab mutant sheet to 2x smooth painterly HD:
    melts pixel-art stair-steps & checkerboard dithering while preserving crisp ink contours & smooth alpha."""
    PAD2 = 4
    tw, th = fw * 2, fh * 2
    cw, ch = tw + 2 * PAD2, th + 2 * PAD2
    out = Image.new("RGBA", (cw * n_frames, ch), (0, 0, 0, 0))

    for i in range(n_frames):
        fr = src_sheet.crop((i * fw, 0, (i + 1) * fw, fh)).convert("RGBA")
        r, g, b, a = fr.split()
        rgb_dil0 = dilate_rgb_edges(Image.merge("RGB", (r, g, b)), a, passes=3)
        # Upscale 2x with Lanczos
        rgb2 = rgb_dil0.resize((tw, th), Image.LANCZOS)
        a2 = a.resize((tw, th), Image.LANCZOS)
        # Melt 1px pixel-art blocks via MedianFilter(3) blended 65% with sharpened Lanczos
        med = rgb2.filter(ImageFilter.MedianFilter(3))
        blended = Image.blend(rgb2, med, 0.65)
        sharp = blended.filter(ImageFilter.UnsharpMask(radius=1.0, percent=80, threshold=3))
        # Smooth silhouette contour (anti-aliased 8-bit alpha ramp)
        a_blur = a2.filter(ImageFilter.GaussianBlur(0.85))
        a_smooth = a_blur.point(lambda v: max(0, min(255, (v - 76) * 255 // 108)))
        clean_rgb = dilate_rgb_edges(sharp, a_smooth, passes=3)
        clean_rgb.putalpha(a_smooth)
        out.paste(clean_rgb, (i * cw + PAD2, PAD2))

    # Find horizontal centroid of frame 0
    a0 = out.crop((0, 0, cw, ch)).getchannel("A")
    bbox = a0.point(lambda v: 255 if v > 32 else 0).getbbox() or (0, 0, cw, ch)
    ox = (bbox[0] + bbox[2]) // 2
    return out, cw, ch, ox


def build_mutants_and_bosses():
    bm_sheet = Image.open(os.path.join(HD_SRC, "bosses_and_marks.png")).convert("RGB")
    mc_sheet = Image.open(os.path.join(HD_SRC, "mutants_core_hd.png")).convert("RGB")
    me_sheet = Image.open(os.path.join(HD_SRC, "mutants_extra_and_stack.png")).convert("RGB")

    # Extract newly painted HD creatures (flipping mc_sheet cells horizontally so all face LEFT <-)
    def crop_mc(col, row, holes=False):
        box = (col * 0.25 + 0.008, row * 0.50 + 0.012, (col + 1) * 0.25 - 0.008, (row + 1) * 0.50 - 0.012)
        im = matte_white_cell(mc_sheet, box, interior_holes=holes, hole_min_px=80)
        return ImageOps.mirror(im)

    def crop_3x2(sheet, col, row, holes=False):
        box = (col / 3.0 + 0.008, row * 0.50 + 0.012, (col + 1) / 3.0 - 0.008, (row + 1) * 0.50 - 0.012)
        return matte_white_cell(sheet, box, interior_holes=holes, hole_min_px=80)

    # Freshly painted base RGBA sprites (all facing LEFT!)
    c_shambler = crop_mc(0, 0, holes=True)
    c_skitter = crop_mc(1, 0, holes=False)
    c_glowbag = crop_mc(2, 0, holes=False)
    c_scrapper = crop_mc(3, 0, holes=False)
    c_hulk = crop_mc(0, 1, holes=True)
    c_hulk_shield = crop_mc(1, 1, holes=True)
    c_glow_health = crop_mc(2, 1, holes=False)
    c_skit_shield = crop_mc(3, 1, holes=True)

    c_boss_armor = matte_white_cell(me_sheet, (0.005, 0.012, 0.355, 0.49), interior_holes=True, hole_min_px=60)
    c_shambler_alt = matte_white_cell(me_sheet, (0.368, 0.012, 0.658, 0.49), interior_holes=True, hole_min_px=80)
    c_glowbag_alt = crop_3x2(me_sheet, 2, 0, holes=True)
    c_glow_armor = crop_3x2(me_sheet, 0, 1, holes=True)
    c_skit_armor = crop_3x2(me_sheet, 1, 1, holes=False)
    c_sham_shield = crop_3x2(me_sheet, 2, 1, holes=True)

    c_boss_bal = crop_3x2(bm_sheet, 0, 0, holes=True)
    c_boss_shd = crop_3x2(bm_sheet, 2, 0, holes=True)
    # Soften pale white-cyan paper pocket between the Twin Dynamo's top coils into translucent arc glow
    bs_r, bs_g, bs_b, bs_a = c_boss_shd.split()
    bs_rb, bs_gb, bs_bb, bs_ab = bs_r.tobytes(), bs_g.tobytes(), bs_b.tobytes(), bytearray(bs_a.tobytes())
    bs_w, bs_h = c_boss_shd.size
    for yy in range(int(bs_h * 0.42)):
        row = yy * bs_w
        for xx in range(bs_w):
            idx = row + xx
            if bs_ab[idx] > 0:
                mn_v = min(bs_rb[idx], bs_gb[idx], bs_bb[idx])
                mx_v = max(bs_rb[idx], bs_gb[idx], bs_bb[idx])
                if mn_v > 224 and (mx_v - mn_v) < 34:
                    # Smoothly fade near-white low-saturation paper pocket while keeping saturated cyan bolts
                    fade = max(0, min(255, (250 - mn_v) * 6 + (mx_v - mn_v) * 4))
                    bs_ab[idx] = min(bs_ab[idx], fade)
    c_boss_shd.putalpha(Image.frombytes("L", (bs_w, bs_h), bytes(bs_ab)))
    c_boss_hlth = matte_white_cell(bm_sheet, (0.005, 0.50, 0.392, 0.99), interior_holes=True, hole_min_px=60)

    # Map mapping.json keys -> (base_rgba, gait, custom_head_uv_or_None)
    # Every newly painted creature + clean subspecies palette variants replaces ALL flat yellow blobs & duplicates!
    NEW_CAST = {
        # Balanced roster (100% fresh painterly HD!)
        "enemy_shambler_balanced": (c_shambler, "biped", None),
        "enemy_shambler_balanced_alt": (c_shambler_alt, "biped", None),
        "enemy_skitter_balanced": (c_skitter, "hound", None),
        "enemy_skitter_balanced_alt": (tint_variant(c_skitter, r_mul=0.82, g_mul=1.18, b_mul=0.78, sat_mul=1.25), "hound", None),
        "enemy_glowbag_balanced": (c_glowbag, "biped", None),
        "enemy_glowbag_balanced_alt": (c_glowbag_alt, "biped", None),
        "enemy_scrapper_balanced": (c_scrapper, "biped", None),
        "enemy_scrapper_balanced_alt": (tint_variant(c_scrapper, r_mul=0.88, g_mul=0.92, b_mul=1.05, sat_mul=0.82, contrast_mul=1.08), "biped", None),
        "enemy_tumor_hulk_balanced": (c_hulk, "boss_heavy", None),
        "boss_balanced": (c_boss_bal, "boss_heavy", (0.19, 0.24)),

        # Armor roster replacements
        "enemy_skitter_armor": (c_skit_armor, "hound", None),
        "enemy_skitter_armor_alt": (tint_variant(c_skit_armor, r_mul=1.08, g_mul=0.92, b_mul=0.82, contrast_mul=1.08), "hound", None),
        "enemy_glowbag_armor": (c_glow_armor, "biped", None),
        "enemy_glowbag_armor_alt": (tint_variant(c_glow_armor, r_mul=0.92, g_mul=1.06, b_mul=0.88, hue_shift_deg=-12), "biped", None),
        "boss_armor": (c_boss_armor, "boss_heavy", (0.155, 0.43)),
        "boss_armor_alt": (tint_variant(c_boss_armor, r_mul=1.12, g_mul=0.88, b_mul=0.78, sat_mul=1.15, contrast_mul=1.08), "boss_heavy", (0.155, 0.43)),

        # Shield roster replacements
        "enemy_shambler_shield": (c_sham_shield, "biped", None),
        "enemy_shambler_shield_alt": (tint_variant(c_sham_shield, r_mul=0.90, g_mul=1.08, b_mul=1.15, hue_shift_deg=14), "biped", None),
        "enemy_skitter_shield": (c_skit_shield, "hound", None),
        "enemy_skitter_shield_alt": (tint_variant(c_skit_shield, r_mul=1.15, g_mul=1.02, b_mul=0.85, hue_shift_deg=-22), "hound", None),
        "enemy_tumor_hulk_shield": (c_hulk_shield, "boss_heavy", None),
        "boss_shield": (c_boss_shd, "boss_heavy", (0.21, 0.25)),

        # Health roster replacements (kills the two rectangular yellow puddle blobs + upgrades Skullsquid!)
        "enemy_glowbag_health": (c_glow_health, "biped", None),
        "enemy_glowbag_health_alt": (tint_variant(c_glow_health, r_mul=0.86, g_mul=0.95, b_mul=1.18, hue_shift_deg=-18), "biped", None),
        "boss_health": (c_boss_hlth, "boss_tentacle", (0.22, 0.11)),
        "boss_health_alt": (tint_variant(c_boss_hlth, r_mul=0.86, g_mul=0.78, b_mul=1.18, hue_shift_deg=-16, contrast_mul=1.06), "boss_tentacle", (0.22, 0.11)),
    }

    mp = json.load(open(os.path.join(MON_SRC, "mapping.json"), encoding="utf-8"))
    TYPE = {"shambler": "shambler", "skitter": "skitter", "glowbag": "glowbag", "scrapper": "scrapper", "tumor_hulk": "hulk", "boss": "boss"}
    ORDER = ["shambler", "skitter", "glowbag", "scrapper", "tumor_hulk", "boss"]
    THEMES = ["balanced", "armor", "shield", "health"]
    FPS = {"shambler": 11.0, "skitter": 15.0, "glowbag": 10.0, "scrapper": 8.5, "tumor_hulk": 7.0, "boss": 6.5}

    enemies_dir = os.path.join(ART_DIR, "enemies")
    os.makedirs(enemies_dir, exist_ok=True)

    keys = sorted(mp, key=lambda k: (ORDER.index(mp[k]["type"]), THEMES.index(mp[k]["theme"]), mp[k]["look"] != "main"))
    manifest_blocks = []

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

        # Target logical on-screen size from mapping.json (at 2x HD -> scale = 0.5!)
        on_w, on_h = m["on_screen"]
        if fid in NEW_CAST:
            base_im, gait, head_uv = NEW_CAST[fid]
            # Give newly painted creatures generous 2x HD frame canvas matching their aspect & target height
            aspect = base_im.width / float(max(1, base_im.height))
            if is_boss:
                target_logical_h = max(185, int(round(on_h * 1.04)))
                target_logical_w = max(int(round(on_w * 0.95)), int(round(target_logical_h * aspect)))
                target_logical_w = min(275, target_logical_w)
            else:
                target_logical_h = max(76, int(round(on_h * 1.05)))
                target_logical_w = max(80, int(round(target_logical_h * aspect)))
                target_logical_w = min(240, target_logical_w)

            fw2 = target_logical_w * 2 + 20
            fh2 = target_logical_h * 2 + 16
            strip, ox, top_y = animate_walk_8frames(base_im, fw2, fh2, gait=gait, pad=10)
            strip.save(os.path.join(enemies_dir, f"{file_stem}.png"))
            n_fr = 8
            sc_val = 0.5
            orig = (ox, fh2 - 4)
            if is_boss and head_uv is not None:
                # Compute head mount pixel inside frame 0
                spr_h = fh2 - 20
                spr_w = min(fw2 - 20, int(round(spr_h * aspect)))
                spr_h = min(fh2 - 20, int(round(spr_w / max(0.1, aspect))))
                sx0 = (fw2 - spr_w) // 2
                sy0 = fh2 - 4 - spr_h
                hx = int(round(sx0 + spr_w * head_uv[0]))
                hy = int(round(sy0 + spr_h * head_uv[1]))
                head_pt = (hx, hy)
            else:
                head_pt = (ox, top_y + 10)
        else:
            # Upgrade existing animated sheet to 2x smooth painterly HD!
            src_sheet = Image.open(os.path.join(MON_SRC, "sheets", f"{fid}.png")).convert("RGBA")
            n_fr = m["frames"]
            sfw, sfh = m["frame"]
            strip, fw2, fh2, ox = smooth_upscale_legacy_sheet(src_sheet, n_fr, sfw, sfh)
            strip.save(os.path.join(enemies_dir, f"{file_stem}.png"))
            sc_val = round(float(m["scale"]) * 0.5, 4)
            orig = (ox, fh2 - 4)
            head_pt = (ox, 12)

        pts_line = f'\n\t\t"points": {{"head": Vector2({head_pt[0]}, {head_pt[1]})}},' if is_boss else ""
        frames_csv = ", ".join(str(i) for i in range(n_fr))
        block = (
            f'\t"{art_id}": {{\n'
            f'\t\t"path": "res://assets/sprites/enemies/{file_stem}.png", "size": Vector2({fw2 * n_fr}, {fh2}),\n'
            f'\t\t"hframes": {n_fr}, "vframes": 1, "scale": {sc_val}, "origin": Vector2({orig[0]}, {orig[1]}),{pts_line}\n'
            f'\t\t"name": "{m["name"]}",\n'
            f'\t\t"anims": {{"walk": {{"frames": [{frames_csv}], "fps": {FPS[m["type"]]}, "loop": true}}}},\n'
            f'\t}},\n'
        )
        manifest_blocks.append(block)

    return "".join(manifest_blocks)


def patch_manifest_batch2(bp_meta, mutants_txt):
    manifest_path = os.path.join(ROOT, "data", "art_manifest.gd")
    s = open(manifest_path, encoding="utf-8").read()

    BEGIN = "\t# >>> mutants: generated by tools/art_pipeline/monsters_v0945.py (do not edit by hand)\n"
    END = "\t# <<< mutants\n"
    i0 = s.index("\t# >>> mutants")
    i1 = s.index(END)
    s = s[:i0] + BEGIN + mutants_txt + s[i1:]

    for bpid, (sz, sc, orig) in bp_meta.items():
        dest = bpid.replace("bosspiece_", "")
        line = f'\t"{bpid}": {{"path": "res://assets/sprites/enemies/boss_pieces/{dest}.png", "size": Vector2({sz[0]}, {sz[1]}), "scale": {sc}, "origin": Vector2({orig[0]}, {orig[1]})}},'
        s = re.sub(rf'^\t"{re.escape(bpid)}": \{{.*$', line, s, flags=re.M)

    s = re.sub(
        r'^\t"fx_elite_mark": \{.*$',
        '\t"fx_elite_mark": {"path": "res://assets/sprites/fx/elite_mark.png", "size": Vector2(64, 64), "scale": 0.5, "origin": Vector2(32, 62)},',
        s,
        flags=re.M,
    )
    s = re.sub(
        r'^\t"fx_boss_mark": \{.*$',
        '\t"fx_boss_mark": {"path": "res://assets/sprites/fx/boss_mark.png", "size": Vector2(96, 96), "scale": 0.5, "origin": Vector2(48, 92)},',
        s,
        flags=re.M,
    )

    open(manifest_path, "w", encoding="utf-8").write(s)


def write_batch2_qa(cat_sheet, bp_imgs, elite_im, boss_m_im):
    qa = Image.new("RGBA", (1520, 620), (22, 18, 24, 255))
    d = ImageDraw.Draw(qa)

    # Top-left: Cute Grey Tabby Chef Cat + Elite & Boss Marks
    d.rectangle([16, 16, 286, 196], fill=(36, 30, 40, 255), outline=(85, 72, 92, 255))
    qa.alpha_composite(cat_sheet, (35, 28))
    d.text((24, 174), "truck_cat: Cute Grey Tabby (232x128)", fill=(235, 225, 205, 255))

    d.rectangle([302, 16, 540, 196], fill=(36, 30, 40, 255), outline=(85, 72, 92, 255))
    qa.alpha_composite(elite_im, (330, 64))
    qa.alpha_composite(boss_m_im, (422, 46))
    d.text((312, 174), "fx_elite_mark & fx_boss_mark 2x HD", fill=(235, 225, 205, 255))

    # All 16 Boss Headpieces in 2 rows of 8
    dests = [
        "outskirts", "junk_bazaar", "drive_in", "food_court", "rust_flats", "scrap_mountain", "tank_graveyard", "smelter_pits",
        "glow_crater", "reactor_row", "neon_strip", "static_fields", "sewer_delta", "flesh_farms", "fungal_bog", "bloat_marsh",
    ]
    for idx, dest in enumerate(dests):
        col = idx % 8
        row = idx // 8
        x, y = 16 + col * 186, 214 + row * 195
        d.rectangle([x, y, x + 178, y + 184], fill=(36, 30, 40, 255), outline=(85, 72, 92, 255))
        qa.alpha_composite(bp_imgs[dest], (x + 17, y + 12))
        d.text((x + 8, y + 164), dest, fill=(235, 225, 205, 255))

    out_qa = os.path.join(BRAIN, "scratch", "qa_batch2_crowns_and_cat.png")
    qa.save(out_qa)
    print("Saved QA sheet:", out_qa)


def main():
    stage_batch2_masters()
    cat_sheet = build_cute_grey_tabby_cat()
    bp_meta, bp_imgs, elite_im, boss_m_im = build_boss_pieces_and_marks()
    mutants_txt = build_mutants_and_bosses()
    patch_manifest_batch2(bp_meta, mutants_txt)
    write_batch2_qa(cat_sheet, bp_imgs, elite_im, boss_m_im)
    print("Batch 2 HD art pipeline complete.")


if __name__ == "__main__":
    main()
