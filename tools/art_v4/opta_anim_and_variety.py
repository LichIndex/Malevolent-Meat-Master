#!/usr/bin/env python3
"""Option A Variety & Biomechanical Animation Overhaul:
1. Surgical connected-component extraction (zero neighbor-cell border bleed!).
2. Bold Biomechanical 8-Frame Pixel Animator + Secondary Animated Pixel FX
   (crackling cyan Tesla arcs, dripping neon-lime rad slime, flickering furnace embers,
   crimson ichor drops) ensuring every single enemy & boss has 11%–30%+ frame motion!
3. Builds ALL 16 UNIQUE DESTINATION BOSSES (boss_<dest>.png) + ALL 40 UNIQUE MUTANTS
   (5 types x 4 themes x [main, _alt] = 40 distinct designs) -> 56 unique creatures, 0 repeats!
4. Builds 12-frame animated Pigman Butcher (pigman_body.png: 4-frame breathing idle,
   4-frame forward-braced snarling & apron-whipping fire loop, hurt flinch, dead, 2-frame stand).
5. Builds 8-frame animated Longhaired Grey Tabby Chef Cat (truck_cat.png: front breathe/blink/knead,
   turned watch + excited cheering meow/paw-tap, counter paw-walk, startled airplane-ears duck).
"""
import json
import math
import os
import random
import re
import shutil
import sys

sys.modules["numpy"] = None
sys.modules["numpy.typing"] = None

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter, ImageOps

sys.path.insert(0, os.path.dirname(__file__))
from hd_batch1 import cut_backdrop_pillow, drop_ground_shadow_pillow
from opta_core import INK_COLOR, apply_crunch_outline, crunch_pixel_sprite, dilate_rgb_edges

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ART_DIR = os.path.join(ROOT, "assets", "sprites")
HD_SRC = os.path.join(ROOT, "art_src", "hd_v0101")
OPTA_SRC = os.path.join(ROOT, "art_src", "opta_v0101")
MON_SRC = os.path.join(ROOT, "art_src", "monsters_v0945")
BRAIN = r"C:\Users\Brian\.gemini\antigravity\brain\56634370-696a-4369-bcc8-bdff156d7ba8"
UPLOAD = os.path.join(BRAIN, ".user_uploaded")
SCRATCH = os.path.join(BRAIN, "scratch")


def _sheet_row_backgrounds(rgb_img):
    """Computes per-row background RGB across the full sheet so vertical sky/horizon/floor gradients
    (like m1, m5, m7, m8) are stripped cleanly without leaving trapped backdrop pockets."""
    oid = id(rgb_img)
    if oid in _ROW_BG_CACHE:
        return _ROW_BG_CACHE[oid]
    w, h = rgb_img.size
    px = rgb_img.load()
    rows = []
    step = max(1, w // 64)
    for y in range(h):
        # Gather border pixels + low-saturation sheet backdrop samples along row y
        edge_pts = [px[0, y], px[min(w - 1, 3), y], px[max(0, w - 4), y], px[w - 1, y]]
        low_sat = []
        for x in range(0, w, step):
            p = px[x, y]
            mx, mn = max(p), min(p)
            if (mx - mn) < 34 and mx > 95:
                low_sat.append(p)
        pool = low_sat if len(low_sat) >= 6 else edge_pts
        rr = sorted(p[0] for p in pool)[len(pool) // 2]
        gg = sorted(p[1] for p in pool)[len(pool) // 2]
        bb = sorted(p[2] for p in pool)[len(pool) // 2]
        rows.append((rr, gg, bb))
    _ROW_BG_CACHE[oid] = rows
    return rows


_ROW_BG_CACHE = {}


def surgical_extract(rgb_img, box, tol=44, interior_holes=True, hole_min_px=36, drop_shadow=True):
    """Extracts a creature from a flat or vertically-graded cell background AND strips any disconnected
    border-touching slivers or smoky backdrop pockets while keeping nearby arcs/drips."""
    w, h = rgb_img.size
    row_bgs = _sheet_row_backgrounds(rgb_img)
    x0, y0 = int(round(box[0] * w)), int(round(box[1] * h))
    x1, y1 = int(round(box[2] * w)), int(round(box[3] * h))
    sub = rgb_img.crop((x0, y0, x1, y1)).convert("RGB")
    sw, sh = sub.size

    # Also compute local perimeter median as secondary reference
    samples = []
    for sx in range(0, sw, max(1, sw // 28)):
        samples.append(sub.getpixel((sx, 0)))
        samples.append(sub.getpixel((sx, sh - 1)))
    for sy in range(0, sh, max(1, sh // 28)):
        samples.append(sub.getpixel((0, sy)))
        samples.append(sub.getpixel((sw - 1, sy)))
    bg_r = sorted(p[0] for p in samples)[len(samples) // 2]
    bg_g = sorted(p[1] for p in samples)[len(samples) // 2]
    bg_b = sorted(p[2] for p in samples)[len(samples) // 2]

    pad = 6
    cell = Image.new("RGB", (sw + pad * 2, sh + pad * 2), (bg_r, bg_g, bg_b))
    for py_ in range(ch := sh + pad * 2):
        src_y = min(h - 1, max(0, y0 + py_ - pad))
        rbg = row_bgs[src_y]
        ImageDraw.Draw(cell).line([(0, py_), (sw + pad * 2 - 1, py_)], fill=rbg)
    cell.paste(sub, (pad, pad))
    cw = sw + pad * 2

    r, g, b = cell.split()
    rb, gb, bb = r.tobytes(), g.tobytes(), b.tobytes()
    is_white = (bg_r > 230 and bg_g > 230 and bg_b > 230)

    cand = bytearray(cw * ch)
    for i in range(cw * ch):
        cy_ = i // cw
        src_y = min(h - 1, max(0, y0 + cy_ - pad))
        r_row, g_row, b_row = row_bgs[src_y]
        pr_, pg_, pb_ = rb[i], gb[i], bb[i]
        d_row = abs(pr_ - r_row) + abs(pg_ - g_row) + abs(pb_ - b_row)
        d_loc = abs(pr_ - bg_r) + abs(pg_ - bg_g) + abs(pb_ - bg_b)
        mx_c, mn_c = max(pr_, pg_, pb_), min(pr_, pg_, pb_)
        if min(d_row, d_loc) <= tol:
            cand[i] = 255
        elif is_white and mn_c > 232 and (mx_c - mn_c) < 20:
            cand[i] = 255
        elif not is_white and (mx_c - mn_c) < 30 and abs((pr_ + pg_ + pb_) - (r_row + g_row + b_row)) < 68 and mx_c > 110:
            # Catches faint smoke-haze over bright beige/sage sheet backdrops without touching dark steel
            cand[i] = 255
        elif drop_shadow and not is_white:
            if (mx_c - mn_c) < 28 and 52 < mx_c < max(bg_r, r_row) - 4 and cy_ > int(ch * 0.72):
                cand[i] = 255

    flood = Image.frombytes("L", (cw, ch), bytes(cand))
    ImageDraw.floodfill(flood, (0, 0), 128)

    if interior_holes:
        fb = bytearray(flood.tobytes())
        vis = bytearray(cw * ch)
        for st in range(cw * ch):
            if fb[st] == 255 and not vis[st]:
                q, comp = [st], []
                vis[st] = 1
                while q:
                    cur = q.pop()
                    comp.append(cur)
                    cx_, cy_ = cur % cw, cur // cw
                    for nb in (cur - 1 if cx_ > 0 else -1, cur + 1 if cx_ + 1 < cw else -1,
                               cur - cw if cy_ > 0 else -1, cur + cw if cy_ + 1 < ch else -1):
                        if nb >= 0 and fb[nb] == 255 and not vis[nb]:
                            vis[nb] = 1
                            q.append(nb)
                if len(comp) >= hole_min_px:
                    for ip in comp:
                        fb[ip] = 128
        flood = Image.frombytes("L", (cw, ch), bytes(fb))

    fg = flood.point(lambda v: 0 if v == 128 else 255)
    fg_er = fg.filter(ImageFilter.MinFilter(3))
    fb_b = flood.tobytes()
    fgc = bytearray(fg_er.tobytes())
    for i in range(cw * ch):
        if fb_b[i] != 128 and fgc[i] == 0:
            pr_, pg_, pb_ = rb[i], gb[i], bb[i]
            mx_c, mn_c = max(pr_, pg_, pb_), min(pr_, pg_, pb_)
            if mx_c < 52 or (mx_c - mn_c) > 72:
                fgc[i] = 255

    # Connected-component cleanup on inner sub-crop: keep largest component + any component within
    # 12px of the main component (via MaxFilter(25) proximity mask), dropping stray neighbor-cell bits!
    vis_fg = bytearray(cw * ch)
    comps = []
    for st in range(cw * ch):
        if fgc[st] == 255 and not vis_fg[st]:
            q, comp = [st], []
            vis_fg[st] = 1
            while q:
                cur = q.pop()
                comp.append(cur)
                cx_, cy_ = cur % cw, cur // cw
                for nb in (cur - 1 if cx_ > 0 else -1, cur + 1 if cx_ + 1 < cw else -1,
                           cur - cw if cy_ > 0 else -1, cur + cw if cy_ + 1 < ch else -1):
                    if nb >= 0 and fgc[nb] == 255 and not vis_fg[nb]:
                        vis_fg[nb] = 1
                        q.append(nb)
            comps.append(comp)

    if not comps:
        raise RuntimeError(f"Empty surgical_extract in {box}")
    comps.sort(key=len, reverse=True)
    main_mask = bytearray(cw * ch)
    for ip in comps[0]:
        main_mask[ip] = 255
    prox_im = Image.frombytes("L", (cw, ch), bytes(main_mask)).filter(ImageFilter.MaxFilter(21))
    prox_b = prox_im.tobytes()

    clean_fg = bytearray(main_mask)
    for comp in comps[1:]:
        # Check if this secondary component touches the outer sub-crop boundary AND is disconnected
        touches_crop_edge = False
        near_main = False
        for ip in comp:
            cx_, cy_ = (ip % cw) - pad, (ip // cw) - pad
            if cx_ <= 2 or cx_ >= sw - 3 or cy_ <= 2 or cy_ >= sh - 3:
                touches_crop_edge = True
            if prox_b[ip] == 255:
                near_main = True
        if near_main and not (touches_crop_edge and len(comp) < len(comps[0]) * 0.18):
            for ip in comp:
                clean_fg[ip] = 255

    alpha_im = Image.frombytes("L", (cw, ch), bytes(clean_fg))
    bbox = alpha_im.getbbox()
    cx0, cy0 = max(0, bbox[0] - 2), max(0, bbox[1] - 2)
    cx1, cy1 = min(cw, bbox[2] + 2), min(ch, bbox[3] + 2)
    rgb_crop = cell.crop((cx0, cy0, cx1, cy1))
    a_crop = alpha_im.crop((cx0, cy0, cx1, cy1))
    rgb_dil = dilate_rgb_edges(rgb_crop, a_crop, passes=4)
    rgb_dil.putalpha(a_crop)
    return rgb_dil


def draw_secondary_fx_1x(frame_rgba, f_idx, fx_kind, seed_id):
    """Draws crisp 1px animated Option A pixel effects (Tesla lightning arcs, dripping rad slime,
    molten furnace embers, or crimson ichor drops) onto frame `f_idx` of 8."""
    if not fx_kind:
        return frame_rgba
    out = frame_rgba.copy()
    w, h = out.size
    px = out.load()
    d = ImageDraw.Draw(out)
    rng = random.Random(hash(seed_id) * 31 + f_idx * 997)

    # Locate bounding box of opaque pixels in this frame
    bb = out.getchannel("A").getbbox()
    if not bb:
        return out
    bx0, by0, bx1, by1 = bb
    bw, bh = max(8, bx1 - bx0), max(8, by1 - by0)

    if fx_kind == "tesla_cyan":
        # Find bright cyan coil anchor pixels (B > 185, G > 175, B - R > 60) or default to upper back
        anchors = []
        for yy in range(by0, by0 + int(bh * 0.65), 3):
            for xx in range(bx0, bx1, 3):
                r_, g_, b_, a_ = px[xx, yy]
                if a_ > 200 and b_ > 180 and g_ > 165 and (b_ - r_) > 55:
                    anchors.append((xx, yy))
        if len(anchors) < 2:
            anchors = [(bx0 + int(bw * 0.35), by0 + int(bh * 0.22)), (bx0 + int(bw * 0.68), by0 + int(bh * 0.28))]
        # Draw 2 jagged 1px animated cyan lightning bolts per frame!
        for bolt_i in range(2):
            p0 = anchors[(f_idx * 3 + bolt_i * 7) % len(anchors)]
            ang = rng.uniform(-2.6, -0.5)
            reach = rng.uniform(10.0, min(22.0, bw * 0.28))
            cx, cy = float(p0[0]), float(p0[1])
            for step in range(6):
                nx = cx + math.cos(ang) * (reach / 6.0) + rng.uniform(-2.2, 2.2)
                ny = cy + math.sin(ang) * (reach / 6.0) + rng.uniform(-2.2, 2.2)
                nx = max(1, min(w - 2, nx))
                ny = max(1, min(h - 2, ny))
                col = (195, 255, 255, 255) if step < 2 else (34, 240, 235, 255)
                d.line([(int(cx), int(cy)), (int(nx), int(ny))], fill=col, width=1)
                cx, cy = nx, ny

    elif fx_kind in ("rad_drip", "drip_blood", "slag_fire", "rad_fume", "pulse_red"):
        # Animated falling droplets or rising embers/fumes phased cleanly over the 8-frame loop!
        n_motes = 4
        base_rng = random.Random(hash(seed_id) ^ 0x55AA)
        tracks = [(base_rng.uniform(0.22, 0.78), base_rng.uniform(0.28, 0.62), i / float(n_motes)) for i in range(n_motes)]
        for tx_u, ty_u, phase0 in tracks:
            t_loop = ((f_idx / 8.0) + phase0) % 1.0
            sx = int(bx0 + bw * tx_u)
            if fx_kind in ("rad_drip", "drip_blood"):
                sy = int(by0 + bh * ty_u + t_loop * min(20.0, bh * 0.28))
                sy = min(h - 3, sy)
                c_core = (212, 255, 32, 255) if fx_kind == "rad_drip" else (218, 22, 42, 255)
                c_rim = INK_COLOR + (255,)
                if 2 <= sx < w - 2 and 2 <= sy < h - 2 and t_loop < 0.85:
                    for ox_, oy_ in [(-1, 0), (1, 0), (0, -1), (0, 1), (0, 2)]:
                        if px[sx + ox_, sy + oy_][3] == 0:
                            px[sx + ox_, sy + oy_] = c_rim
                    px[sx, sy] = c_core
                    if sy + 1 < h - 1:
                        px[sx, sy + 1] = c_core
            elif fx_kind in ("slag_fire", "rad_fume"):
                # Rising ember sparks or toxic fume puffs!
                sy = int(by0 + bh * (ty_u * 0.65) - t_loop * min(18.0, bh * 0.26))
                sx = max(2, min(w - 3, sx + int(math.sin(t_loop * 6.28 + phase0 * 9.0) * 3.0)))
                if 2 <= sy < h - 2 and t_loop < 0.85:
                    c_core = (255, 215, 65, 255) if (fx_kind == "slag_fire" and t_loop < 0.45) else (
                        (255, 95, 24, 255) if fx_kind == "slag_fire" else (168, 232, 46, 255)
                    )
                    px[sx, sy] = c_core
                    if sx + 1 < w - 1:
                        px[sx + 1, sy] = c_core

    return out


def animate_biomech_8frames(base_hi_rgba, frame_w, frame_h, gait="biped", fx_kind="", seed_id="mob", pad=6, n_colors=32):
    """Bold biomechanical 8-frame pixel animator producing 12%–28% frame-to-frame motion:
    - Wide scissor leg/tentacle stride + high claw/foot lift while keeping planted foot grounded
    - Double-step heavy stomp bounce, forward predator prowl/lunge, shoulder/jaw heave, and tail whip
    - Shared 32-color MEDIANCUT cel-pixel palette (dither=NONE) + crisp 1px #141013 ink outline per frame
    - Animated 1px secondary pixel FX (Tesla arcs, slime/blood drips, embers, toxic fumes)
    """
    W2, H2 = frame_w * 2, frame_h * 2
    pad2 = pad * 2
    avail_w, avail_h = max(16, W2 - 2 * pad2), max(16, H2 - 2 * pad2 - 4)
    k = min(avail_w / float(base_hi_rgba.width), avail_h / float(base_hi_rgba.height))
    sw2 = max(12, int(round(base_hi_rgba.width * k)))
    sh2 = max(12, int(round(base_hi_rgba.height * k)))

    r_hi, g_hi, b_hi, a_hi = base_hi_rgba.convert("RGBA").split()
    rgb_hi = dilate_rgb_edges(Image.merge("RGB", (r_hi, g_hi, b_hi)), a_hi, passes=4)
    spr_rgb2 = rgb_hi.resize((sw2, sh2), Image.Resampling.LANCZOS)
    spr_a2 = a_hi.resize((sw2, sh2), Image.Resampling.LANCZOS)

    still2 = Image.new("RGBA", (W2, H2), (0, 0, 0, 0))
    ox2 = (W2 - sw2) // 2
    oy2 = H2 - 6 - sh2
    tmp_spr = spr_rgb2.copy()
    tmp_spr.putalpha(spr_a2)
    still2.alpha_composite(tmp_spr, (ox2, oy2))

    pal_sample = spr_rgb2.resize((max(16, sw2 // 2), max(16, sh2 // 2)), Image.Resampling.BILINEAR)
    pal_im = pal_sample.quantize(colors=n_colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)

    # Scale motion amplitudes proportionally to sprite size so BOTH 80px Creepers and 240px Bosses move boldly!
    sz = max(90.0, float(max(sw2, sh2)))
    s_fac = sz / 220.0

    if gait in ("hound", "quad_heavy"):
        stride_x, lift_y, bob_y, lean_x, writhe, hover = 24.0 * s_fac, 14.0 * s_fac, 8.5 * s_fac, 10.0 * s_fac, 4.0 * s_fac, 0.0
    elif gait in ("spider", "spider_heavy"):
        stride_x, lift_y, bob_y, lean_x, writhe, hover = 26.0 * s_fac, 16.0 * s_fac, 7.5 * s_fac, 8.0 * s_fac, 6.0 * s_fac, 0.0
    elif gait == "hover_orb":
        stride_x, lift_y, bob_y, lean_x, writhe, hover = 6.0 * s_fac, 4.0 * s_fac, 0.0, 9.0 * s_fac, 8.0 * s_fac, 13.0 * s_fac
    elif gait == "thruster_boss":
        stride_x, lift_y, bob_y, lean_x, writhe, hover = 16.0 * s_fac, 10.0 * s_fac, 9.5 * s_fac, 9.5 * s_fac, 7.0 * s_fac, 6.0 * s_fac
    elif gait in ("serpent", "slime"):
        stride_x, lift_y, bob_y, lean_x, writhe, hover = 18.0 * s_fac, 8.0 * s_fac, 8.0 * s_fac, 11.0 * s_fac, 18.0 * s_fac, 0.0
    elif gait in ("chomp_heavy", "brute_heavy"):
        stride_x, lift_y, bob_y, lean_x, writhe, hover = 21.0 * s_fac, 13.0 * s_fac, 9.5 * s_fac, 9.5 * s_fac, 6.5 * s_fac, 0.0
    else:  # biped
        stride_x, lift_y, bob_y, lean_x, writhe, hover = 22.0 * s_fac, 13.5 * s_fac, 8.5 * s_fac, 9.0 * s_fac, 4.5 * s_fac, 0.0

    NX, NY = 14, 12
    r0, g0, b0, a0 = still2.split()
    rgb0_dil = dilate_rgb_edges(Image.merge("RGB", (r0, g0, b0)), a0, passes=4)
    r0d, g0d, b0d = rgb0_dil.split()

    strip = Image.new("RGBA", (frame_w * 8, frame_h), (0, 0, 0, 0))
    u_mid = (ox2 + sw2 * 0.5) / float(W2)

    for f_idx in range(8):
        ph = (2.0 * math.pi * f_idx) / 8.0
        # Double-step stomp bounce (or single sine float for hover_orb)
        bob = (hover * math.sin(ph)) if hover > 0.0 and bob_y == 0.0 else (bob_y * math.sin(2.0 * ph - 0.35) + hover * math.sin(ph))
        squash = 0.042 * math.cos(2.0 * ph - 0.35) if bob_y > 0.0 else 0.030 * math.sin(ph)

        def src_uv(gx, gy):
            u = gx / float(NX)
            v = gy / float(NY)
            x = gx * (W2 / float(NX))
            y = gy * (H2 / float(NY))

            # 1. Predator upper-body forward lunge & head/shoulder roll
            upper_w = max(0.0, 1.0 - v / 0.68)
            dx = -lean_x * upper_w * math.sin(ph - 0.45)
            dy = -bob * (1.0 - 0.48 * max(0.0, (v - 0.74) / 0.26))

            # 2. Breathing / stomp squash & stretch anchored at feet (y = H2 - 6)
            foot_y = H2 - 6.0
            dy += (y - foot_y) * squash
            dx -= (x - W2 * u_mid) * squash * 0.75

            # 3. Bold scissor leg/claw stride & high knee lift in lower 54% of frame
            if v > 0.46 and hover < 10.0:
                leg_t = ((v - 0.46) / 0.54) ** 1.22
                if gait in ("spider", "spider_heavy"):
                    # 4-leg alternating wave across width!
                    rel_u = (u - u_mid) / max(0.18, (sw2 / float(W2)) * 0.5)
                    leg_wave = math.sin(rel_u * math.pi * 2.2)
                    dx -= stride_x * leg_t * leg_wave * math.sin(ph)
                    lift = max(0.0, math.cos(ph) * leg_wave) + max(0.0, -math.cos(ph) * (-leg_wave))
                    dy += lift_y * leg_t * lift
                else:
                    side = max(-1.0, min(1.0, (u - u_mid) * 6.5))
                    dx -= stride_x * leg_t * side * math.sin(ph)
                    front_lift = max(0.0, math.cos(ph)) * max(0.0, -side)
                    back_lift = max(0.0, -math.cos(ph)) * max(0.0, side)
                    dy += lift_y * leg_t * (front_lift + back_lift)

            # 4. Visceral secondary tentacle / slime / jaw / tail wave
            if writhe > 0.0:
                wt = max(0.15, (v - 0.22) / 0.78)
                dx -= writhe * wt * math.sin(ph + u * 5.2 + v * 3.1)
                dy -= (writhe * 0.45) * wt * math.cos(ph + u * 4.4)

            return (x + dx, y + dy)

        grid = [[src_uv(gx, gy) for gx in range(NX + 1)] for gy in range(NY + 1)]
        mesh = []
        for gy in range(NY):
            y0_ = int(round(gy * H2 / float(NY)))
            y1_ = int(round((gy + 1) * H2 / float(NY)))
            for gx in range(NX):
                x0_ = int(round(gx * W2 / float(NX)))
                x1_ = int(round((gx + 1) * W2 / float(NX)))
                p_tl, p_bl, p_br, p_tr = grid[gy][gx], grid[gy + 1][gx], grid[gy + 1][gx + 1], grid[gy][gx + 1]
                mesh.append(((x0_, y0_, x1_, y1_), (p_tl[0], p_tl[1], p_bl[0], p_bl[1], p_br[0], p_br[1], p_tr[0], p_tr[1])))

        tr = r0d.transform((W2, H2), Image.MESH, mesh, Image.BICUBIC)
        tg = g0d.transform((W2, H2), Image.MESH, mesh, Image.BICUBIC)
        tb = b0d.transform((W2, H2), Image.MESH, mesh, Image.BICUBIC)
        ta = a0.transform((W2, H2), Image.MESH, mesh, Image.BICUBIC)
        def_hi = Image.merge("RGBA", (tr, tg, tb, ta))

        # Subtle emissive pulse before palette snap on glowing eyes/coils/cores
        if f_idx in (1, 2, 5, 6):
            dr, dg, db, da = def_hi.split()
            boost = ImageEnhance.Brightness(Image.merge("RGB", (dr, dg, db))).enhance(1.06 if f_idx in (1, 5) else 0.96)
            boost.putalpha(da)
            def_hi = boost

        crunched = crunch_pixel_sprite(def_hi, frame_w, frame_h, palette_im=pal_im, add_outline=True)
        crunched = draw_secondary_fx_1x(crunched, f_idx, fx_kind, seed_id)
        strip.paste(crunched, (f_idx * frame_w, 0))

    ox1 = (ox2 + sw2 // 2) // 2
    top1 = oy2 // 2
    return strip, ox1, top1


def build_all_56_unique_enemies_and_bosses():
    """Builds 40 unique ordinary mutants + 16 unique destination bosses = 56 unique 8-frame sheets!"""
    os.makedirs(OPTA_SRC, exist_ok=True)
    sheet_files = {
        "m1": "media_1795900007103_1a43f415.jpg",
        "m2": "media_1795900083146_6d45bcf8.jpg",
        "m3": "media_1795900093044_64aef35b.jpg",
        "m4": "media_1795900100963_6ca44402.jpg",
        "m5": "media_1795900108938_29947340.jpg",
        "m6": "media_1795900121378_b4bdc29c.jpg",
        "m7": "media_1795900128208_94cdb106.jpg",
        "m8": "media_1795900151291_b9be5b2a.jpg",
    }
    sheets = {}
    for k, fn in sheet_files.items():
        im = Image.open(os.path.join(UPLOAD, fn)).convert("RGB")
        im.save(os.path.join(OPTA_SRC, f"monsters_{k}.png"), "PNG")
        sheets[k] = im
    opta_lineup = Image.open(os.path.join(BRAIN, "opt_a_crunch_pixel_monsters_1795900397250.jpg")).convert("RGB")
    sheets["opta"] = opta_lineup

    def ext(skey, box, flip=False, holes=True):
        im = surgical_extract(sheets[skey], box, tol=44, interior_holes=holes, hole_min_px=36, drop_shadow=True)
        return ImageOps.mirror(im) if flip else im

    def clean_junk_bazaar_boss():
        im = ext("m3", (0.26, 0.65, 0.49, 0.965)).copy()
        w_, h_ = im.size
        px = im.load()
        for yy in range(int(h_ * 0.86), h_):
            for xx in range(w_):
                r_, g_, b_, a_ = px[xx, yy]
                if a_ > 0 and (max(r_, g_, b_) - min(r_, g_, b_)) < 36 and r_ > 75:
                    px[xx, yy] = (0, 0, 0, 0)
        bb = im.getchannel("A").getbbox()
        return im.crop(bb) if bb else im

    def clean_smelter_boss():
        im = ext("m2", (0.64, 0.30, 0.99, 0.66)).copy()
        w_, h_ = im.size
        px = im.load()
        for yy in range(int(h_ * 0.45)):
            for xx in range(int(w_ * 0.68), w_):
                r_, g_, b_, a_ = px[xx, yy]
                # Remove faint smoky-beige backdrop above right flame pipe while keeping bright orange fire & dark iron
                if a_ > 0 and b_ > 68 and g_ > 82 and (r_ - g_) < 62:
                    px[xx, yy] = (0, 0, 0, 0)
        bb = im.getchannel("A").getbbox()
        return im.crop(bb) if bb else im

    def clean_magma_maw():
        im = ext("m7", (0.735, 0.34, 0.965, 0.615)).copy()
        w_, h_ = im.size
        px = im.load()
        for yy in range(h_):
            for xx in range(int(w_ * 0.28)):
                r_, g_, b_, a_ = px[xx, yy]
                # Remove smoky-tan haze on left while keeping bright orange/yellow flames (b_ < 45 or r_ - b_ > 110)
                if a_ > 0 and b_ > 48 and (r_ - b_) < 95:
                    px[xx, yy] = (0, 0, 0, 0)
        bb = im.getchannel("A").getbbox()
        return im.crop(bb) if bb else im

    def ext_v0945_f0(v_key):
        mp_v = json.load(open(os.path.join(MON_SRC, "mapping.json"), encoding="utf-8"))
        fw, fh = mp_v[v_key]["frame"]
        im = Image.open(os.path.join(MON_SRC, "sheets", f"{v_key}.png")).convert("RGBA")
        f0 = im.crop((0, 0, fw, fh))
        bb = f0.getchannel("A").point(lambda v: 255 if v > 16 else 0).getbbox() or (0, 0, fw, fh)
        # Upscale 2x NEAREST so animate_biomech_8frames deforms crisp pixel clusters smoothly!
        c = f0.crop(bb)
        return c.resize((c.width * 2, c.height * 2), Image.Resampling.NEAREST)

    # -------------------------------------------------------------------------
    # PART A: ALL 16 UNIQUE DESTINATION BOSSES (boss_<dest>.png)
    # -------------------------------------------------------------------------
    # Format: dest -> (mode, source, name, target_size_1x, gait, fx_kind, head_uv)
    BOSS_16 = {
        "outskirts":      ("v0945", "boss_balanced",         "Old Gristle",          (252, 199), "brute_heavy",  "slag_fire",  (60, 57)),
        "junk_bazaar":    ("anim",  clean_junk_bazaar_boss(),"The Haggler King",     (186, 182), "hover_orb",    "pulse_red",  (0.46, 0.08)),
        "drive_in":       ("anim",  ext("m2", (0.50, 0.65, 0.745, 0.99)),    "The Double Feature",   (220, 192), "spider_heavy", "drip_blood", (0.44, 0.12)),
        "food_court":     ("anim",  ext("m4", (0.26, 0.63, 0.48, 0.995)),    "The All-You-Can-Eat",  (192, 190), "chomp_heavy",  "drip_blood", (0.48, 0.09)),

        "rust_flats":     ("anim",  ext("m5", (0.49, 0.59, 0.985, 0.99)),    "The Rust Colossus",    (256, 186), "spider_heavy", "drip_blood", (0.34, 0.16)),
        "scrap_mountain": ("anim",  ext_v0945_f0("boss_armor"),              "The Scrapheap Titan",  (188, 236), "brute_heavy",  "slag_fire",  (0.32, 0.44)),
        "tank_graveyard": ("anim",  ext("m4", (0.25, 0.01, 0.54, 0.26)),     "The Iron Hog",         (238, 178), "quad_heavy",   "rad_fume",   (0.32, 0.18)),
        "smelter_pits":   ("anim",  clean_smelter_boss(),    "The Slag Golem",       (246, 198), "brute_heavy",  "slag_fire",  (0.42, 0.14)),

        "glow_crater":    ("anim",  ext("m4", (0.73, 0.01, 0.99, 0.37)),     "The Glowing One",      (216, 206), "brute_heavy",  "rad_drip",   (0.48, 0.08)),
        "reactor_row":    ("v0945", "boss_shield",           "The Choirmaster",      (231, 199), "brute_heavy",  "tesla_cyan", (58, 59)),
        "neon_strip":     ("anim",  ext("m6", (0.73, 0.54, 0.995, 0.99)),    "The Bouncer",          (214, 218), "brute_heavy",  "drip_blood", (0.36, 0.12)),
        "static_fields":  ("anim",  ext("m4", (0.55, 0.22, 0.72, 0.62)),     "The Storm Caller",     (176, 224), "biped",        "tesla_cyan", (0.46, 0.08)),

        "sewer_delta":    ("v0945", "boss_health",           "The Bloated Matriarch",(246, 147), "serpent",      "drip_blood", (96, 28)),
        "flesh_farms":    ("anim",  ext("m6", (0.48, 0.60, 0.725, 0.985)),   "The Prize Steer",      (232, 202), "quad_heavy",   "drip_blood", (0.38, 0.14)),
        "fungal_bog":     ("anim",  ext("m2", (0.735, 0.01, 0.995, 0.31)),   "The Sporemother",      (226, 204), "brute_heavy",  "rad_drip",   (0.46, 0.10)),
        "bloat_marsh":    ("anim",  ext("m1", (0.08, 0.01, 0.89, 0.94)),     "The Big Bloat",        (248, 204), "brute_heavy",  "drip_blood", (0.30, 0.14)),
    }

    # -------------------------------------------------------------------------
    # PART B: ALL 40 UNIQUE ORDINARY MUTANTS (5 types x 4 themes x [main, _alt])
    # Zero shared sprites with BOSS_16 or with each other!
    # -------------------------------------------------------------------------
    MUTANTS_40 = [
        # --- SHAMBLER (Drudge, 11.0 fps) ---
        ("enemy_shambler",            "shambler",            11.0, "v0945", "enemy_shambler_balanced", "Fallout Lug",     (100, 102), "biped",  ""),
        ("enemy_shambler_alt",        "shambler_alt",        11.0, "anim",  ext("m3", (0.005, 0.01, 0.245, 0.365)), "Claw Trefoil",  (112, 104), "spider", "rad_drip"),
        ("enemy_shambler_armor",      "shambler_armor",      11.0, "v0945", "enemy_shambler_armor",    "Rubbleback",      (100, 100), "biped",  ""),
        ("enemy_shambler_armor_alt",  "shambler_armor_alt",  11.0, "anim",  ext("m3", (0.02, 0.65, 0.25, 0.975)),   "Visor Hound",   (114, 102), "hound",  "pulse_red"),
        ("enemy_shambler_shield",     "shambler_shield",     11.0, "v0945", "enemy_shambler_shield",   "Coil Ghoul",      (106, 104), "biped",  ""),
        ("enemy_shambler_shield_alt", "shambler_shield_alt", 11.0, "anim",  ext("m7", (0.03, 0.32, 0.26, 0.62)),    "Reactor Stalker",(112, 106), "biped",  "tesla_cyan"),
        ("enemy_shambler_health",     "shambler_health",     11.0, "anim",  ext_v0945_f0("enemy_shambler_health"),  "Gulper",        (124, 96),  "chomp_heavy", "drip_blood"),
        ("enemy_shambler_health_alt", "shambler_health_alt", 11.0, "anim",  ext("m5", (0.525, 0.325, 0.77, 0.59)),  "Plate Stalker", (128, 96),  "hound",  "drip_blood"),

        # --- SKITTER (Creeper, 15.0 fps) ---
        ("enemy_skitter",             "skitter",             15.0, "anim",  ext("m2", (0.20, 0.01, 0.465, 0.305)),  "Cavern Ooze",   (96, 82),   "slime",  "rad_drip"),
        ("enemy_skitter_alt",         "skitter_alt",         15.0, "anim",  ext("m4", (0.01, 0.60, 0.24, 0.97)),    "Pod Strider",   (90, 92),   "spider", "pulse_red"),
        ("enemy_skitter_armor",       "skitter_armor",       15.0, "v0945", "enemy_skitter_armor",     "Shellhound",      (101, 84),  "hound",  ""),
        ("enemy_skitter_armor_alt",   "skitter_armor_alt",   15.0, "anim",  ext("opta",(0.505, 0.28, 0.752, 0.805)),"Cortex Pod",    (102, 92),  "spider", "drip_blood"),
        ("enemy_skitter_shield",      "skitter_shield",      15.0, "v0945", "enemy_skitter_shield",    "Grub Hopper",     (109, 99),  "biped",  ""),
        ("enemy_skitter_shield_alt",  "skitter_shield_alt",  15.0, "anim",  ext("m3", (0.015, 0.365, 0.23, 0.64)),  "Arc Hound",     (108, 86),  "hound",  "tesla_cyan"),
        ("enemy_skitter_health",      "skitter_health",      15.0, "anim",  ext_v0945_f0("enemy_skitter_health"),   "Brainling",     (88, 92),   "biped",  "drip_blood"),
        ("enemy_skitter_health_alt",  "skitter_health_alt",  15.0, "anim",  ext("m5", (0.265, 0.675, 0.50, 0.955)), "Eye Slime",     (98, 82),   "slime",  "drip_blood"),

        # --- GLOWBAG (Leaker, 10.0 fps) ---
        ("enemy_glowbag",             "glowbag",             10.0, "anim",  ext("m2", (0.47, 0.01, 0.725, 0.31)),   "Rad Bloater",   (118, 106), "biped",  "rad_fume"),
        ("enemy_glowbag_alt",         "glowbag_alt",         10.0, "anim",  ext("m3", (0.505, 0.01, 0.765, 0.365)), "Tube Leaker",   (118, 108), "spider", "rad_drip"),
        ("enemy_glowbag_armor",       "glowbag_armor",       10.0, "anim",  ext_v0945_f0("enemy_glowbag_armor"),    "Tank Porter",   (116, 108), "biped",  "rad_drip"),
        ("enemy_glowbag_armor_alt",   "glowbag_armor_alt",   10.0, "anim",  ext("m6", (0.54, 0.04, 0.71, 0.27)),    "Chem Hopper",   (108, 102), "biped",  "rad_drip"),
        ("enemy_glowbag_shield",      "glowbag_shield",      10.0, "v0945", "enemy_glowbag_shield",    "Live Wire",       (154, 99),  "biped",  ""),
        ("enemy_glowbag_shield_alt",  "glowbag_shield_alt",  10.0, "anim",  ext("m2", (0.005, 0.31, 0.31, 0.65)),   "Vat Brute",     (128, 112), "biped",  "tesla_cyan"),
        ("enemy_glowbag_health",      "glowbag_health",      10.0, "anim",  ext("m7", (0.005, 0.01, 0.23, 0.315)),  "Bile Toad",     (122, 108), "biped",  "rad_drip"),
        ("enemy_glowbag_health_alt",  "glowbag_health_alt",  10.0, "anim",  ext("m6", (0.01, 0.01, 0.245, 0.305)),  "Pustule Mound", (124, 106), "slime",  "rad_drip"),

        # --- SCRAPPER (Platehide, 8.5 fps) ---
        ("enemy_scrapper",            "scrapper",            8.5,  "anim",  ext("m6", (0.01, 0.32, 0.255, 0.635)),  "Ironhide Brute",(136, 126), "hound",  "pulse_red"),
        ("enemy_scrapper_alt",        "scrapper_alt",        8.5,  "anim",  clean_magma_maw(),                       "Magma Maw",     (142, 128), "brute_heavy", "slag_fire"),
        ("enemy_scrapper_armor",      "scrapper_armor",      8.5,  "v0945", "enemy_scrapper_armor",    "Pipe Hunch",      (128, 123), "biped",  ""),
        ("enemy_scrapper_armor_alt",  "scrapper_armor_alt",  8.5,  "v0945", "enemy_scrapper_armor_alt","Porthole Hog",    (129, 122), "biped",  ""),
        ("enemy_scrapper_shield",     "scrapper_shield",     8.5,  "v0945", "enemy_scrapper_shield",   "Springback",      (121, 130), "biped",  ""),
        ("enemy_scrapper_shield_alt", "scrapper_shield_alt", 8.5,  "anim",  ext("opta",(0.245, 0.15, 0.515, 0.795), flip=True), "Volt Ape", (138, 132), "hound", "tesla_cyan"),
        ("enemy_scrapper_health",     "scrapper_health",     8.5,  "anim",  ext_v0945_f0("enemy_scrapper_health"),  "Bolted Heap",   (136, 130), "brute_heavy", "drip_blood"),
        ("enemy_scrapper_health_alt", "scrapper_health_alt", 8.5,  "anim",  ext("m7", (0.44, 0.62, 0.70, 0.965)),   "Cyst Walker",   (134, 134), "biped",  "drip_blood"),

        # --- HULK (Behemoth, 7.0 fps) ---
        ("enemy_hulk",                "hulk",                7.0,  "v0945", "enemy_tumor_hulk_balanced","Slimeback",      (228, 127), "hound",  ""),
        ("enemy_hulk_alt",            "hulk_alt",            7.0,  "anim",  ext("m7", (0.48, 0.01, 0.785, 0.315)),  "Bile Gargant",  (198, 152), "brute_heavy", "rad_drip"),
        ("enemy_hulk_armor",          "hulk_armor",          7.0,  "v0945", "enemy_tumor_hulk_armor",  "Boiler Mule",     (186, 164), "hound",  ""),
        ("enemy_hulk_armor_alt",      "hulk_armor_alt",      7.0,  "anim",  ext("m7", (0.01, 0.625, 0.245, 0.945)), "Rust Ape",      (184, 162), "brute_heavy", "slag_fire"),
        ("enemy_hulk_shield",         "hulk_shield",         7.0,  "v0945", "enemy_tumor_hulk_shield", "Capacitor",       (163, 186), "biped",  ""),
        ("enemy_hulk_shield_alt",     "hulk_shield_alt",     7.0,  "anim",  ext("m4", (0.255, 0.29, 0.52, 0.61)),   "Insulator Beast",(192, 162),"quad_heavy",  "tesla_cyan"),
        ("enemy_hulk_health",         "hulk_health",         7.0,  "v0945", "enemy_tumor_hulk_health", "Big Maw",         (170, 187), "biped",  ""),
        ("enemy_hulk_health_alt",     "hulk_health_alt",     7.0,  "anim",  ext("m7", (0.70, 0.625, 0.985, 0.97)),  "Cortex Mound",  (178, 168), "slime",  "drip_blood"),
    ]

    mp_v = json.load(open(os.path.join(MON_SRC, "mapping.json"), encoding="utf-8"))
    enemies_dir = os.path.join(ART_DIR, "enemies")
    os.makedirs(enemies_dir, exist_ok=True)
    blocks = []
    motion_audit = []

    def measure_motion_pct(strip_im, fw, fh, n_fr):
        f0 = strip_im.crop((0, 0, fw, fh)).convert("RGB")
        tot_a = sum(1 for v in strip_im.crop((0, 0, fw, fh)).getchannel("A").tobytes() if v > 32)
        best = 0.0
        for idx in range(1, n_fr):
            fi = strip_im.crop((idx * fw, 0, (idx + 1) * fw, fh)).convert("RGB")
            df = ImageChops.difference(f0, fi)
            mx = ImageChops.lighter(ImageChops.lighter(df.getchannel("R"), df.getchannel("G")), df.getchannel("B"))
            changed = sum(1 for v in mx.tobytes() if v > 22)
            best = max(best, 100.0 * changed / max(1, tot_a))
        return round(best, 1)

    # 1. Build 40 unique mutants
    for art_id, stem, fps, mode, src, cname, (tw, th), gait, fx in MUTANTS_40:
        dst_png = os.path.join(enemies_dir, f"{stem}.png")
        if mode == "v0945":
            shutil.copy2(os.path.join(MON_SRC, "sheets", f"{src}.png"), dst_png)
            strip = Image.open(dst_png).convert("RGBA")
            m = mp_v[src]
            n_fr = m["frames"]
            fw1, fh1 = m["frame"]
            sc_num = round(float(m["scale"]), 4)
            sc_str = "S" if abs(sc_num - 1.0) < 0.001 else str(sc_num)
            bb = strip.crop((0, 0, fw1, fh1)).getchannel("A").point(lambda v: 255 if v > 16 else 0).getbbox() or (0, 0, fw1, fh1)
            ox = (bb[0] + bb[2]) // 2
            orig = (ox, fh1 - 2)
        else:
            aspect = src.width / float(max(1, src.height))
            fh1 = th + 12
            fw1 = min(250, max(tw, int(round(th * aspect)))) + 16
            strip, ox, _ = animate_biomech_8frames(src, fw1, fh1, gait=gait, fx_kind=fx, seed_id=art_id, pad=6, n_colors=32)
            strip.save(dst_png, "PNG")
            n_fr = 8
            sc_str = "S"
            orig = (ox, fh1 - 3)

        pct = measure_motion_pct(strip, fw1, fh1, n_fr)
        motion_audit.append((art_id, cname, n_fr, pct))
        frames_csv = ", ".join(str(i) for i in range(n_fr))
        blocks.append(
            f'\t"{art_id}": {{\n'
            f'\t\t"path": "res://assets/sprites/enemies/{stem}.png", "size": Vector2({fw1 * n_fr}, {fh1}),\n'
            f'\t\t"hframes": {n_fr}, "vframes": 1, "scale": {sc_str}, "origin": Vector2({orig[0]}, {orig[1]}),\n'
            f'\t\t"name": "{cname}",\n'
            f'\t\t"anims": {{"walk": {{"frames": [{frames_csv}], "fps": {fps}, "loop": true}}}},\n'
            f'\t}},\n'
        )

    # 2. Build all 16 unique destination bosses (boss_<dest>.png)
    for dest, (mode, src, bname, (tw, th), gait, fx, head_spec) in BOSS_16.items():
        art_id = f"boss_{dest}"
        dst_png = os.path.join(enemies_dir, f"{art_id}.png")
        if mode == "v0945":
            shutil.copy2(os.path.join(MON_SRC, "sheets", f"{src}.png"), dst_png)
            strip = Image.open(dst_png).convert("RGBA")
            m = mp_v[src]
            n_fr = m["frames"]
            fw1, fh1 = m["frame"]
            sc_num = round(float(m["scale"]), 4)
            sc_str = "S" if abs(sc_num - 1.0) < 0.001 else str(sc_num)
            bb = strip.crop((0, 0, fw1, fh1)).getchannel("A").point(lambda v: 255 if v > 16 else 0).getbbox() or (0, 0, fw1, fh1)
            ox = (bb[0] + bb[2]) // 2
            orig = (ox, fh1 - 2)
            head_pt = head_spec
        else:
            aspect = src.width / float(max(1, src.height))
            fh1 = th + 14
            fw1 = min(280, max(tw, int(round(th * aspect)))) + 18
            strip, ox, _ = animate_biomech_8frames(src, fw1, fh1, gait=gait, fx_kind=fx, seed_id=art_id, pad=7, n_colors=32)
            strip.save(dst_png, "PNG")
            n_fr = 8
            sc_str = "S"
            orig = (ox, fh1 - 3)
            head_pt = (int(round(fw1 * head_spec[0])), int(round(fh1 * head_spec[1])))

        pct = measure_motion_pct(strip, fw1, fh1, n_fr)
        motion_audit.append((art_id, bname, n_fr, pct))
        frames_csv = ", ".join(str(i) for i in range(n_fr))
        blocks.append(
            f'\t"{art_id}": {{\n'
            f'\t\t"path": "res://assets/sprites/enemies/{art_id}.png", "size": Vector2({fw1 * n_fr}, {fh1}),\n'
            f'\t\t"hframes": {n_fr}, "vframes": 1, "scale": {sc_str}, "origin": Vector2({orig[0]}, {orig[1]}),\n'
            f'\t\t"points": {{"head": Vector2({head_pt[0]}, {head_pt[1]})}},\n'
            f'\t\t"name": "{bname}",\n'
            f'\t\t"anims": {{"walk": {{"frames": [{frames_csv}], "fps": 6.5, "loop": true}}}},\n'
            f'\t}},\n'
        )

    return "".join(blocks), motion_audit


def build_animated_pigman_12frames():
    """Builds a 12-frame Option A Crunch-Ink pigman_body.png (3072x144, 12x 256x144 @ scale 1.0):
      0..3: 'idle'  — 4-frame heavy butcher breathing heave, apron sway, head shift & blink (6 fps)
      4..7: 'fire'  — 4-frame forward-braced flamethrower recoil, open-jaw tusk snarl, blazing red eye,
                      pauldron kickback & whipping bloodstained apron backdraft (12 fps)
      8:    'hurt'  — backward flinch + crimson grimace
      9:    'dead'  — collapsed dead pose
      10..11: 'stand' — 2-frame breathing menu/preview idle (4 fps)
    """
    PIG_H = 133.0
    TOP, FEET_Y = 62, 955
    K = PIG_H / float(FEET_Y - TOP)
    FEET = (470, FEET_Y)
    FRAME = (256, 144)
    ORIGIN = (128, 141)
    EYE = (603, 131, 9)
    ARM_POLY = [(652, 374), (668, 410), (688, 450), (702, 480), (712, 494), (760, 502), (912, 442), (912, 278), (700, 330), (672, 352)]
    SHADOW_Y = 925
    FEET_X = (398, 548)
    DEAD_BOX = (80, 90, 960, 512)
    DEAD_SHADOW_Y = 425

    src_dir = os.path.join(ROOT, "art_src", "pig_v0961")
    hold = drop_ground_shadow_pillow(cut_backdrop_pillow(os.path.join(src_dir, "pig_hold.png")), SHADOW_Y, FEET_X)
    hw, hh = hold.size

    arm_poly_im = Image.new("L", (hw, hh), 0)
    ImageDraw.Draw(arm_poly_im).polygon(ARM_POLY, fill=255)
    hold_a = hold.getchannel("A")
    inv_arm = ImageChops.invert(arm_poly_im)
    body_a = ImageChops.darker(hold_a, inv_arm)
    seam_mask = ImageChops.subtract(arm_poly_im.filter(ImageFilter.MaxFilter(5)), arm_poly_im)
    darkened_hold = hold.convert("RGB").point(lambda v: int(v * 0.45))
    body_rgb = Image.composite(darkened_hold, hold.convert("RGB"), seam_mask)

    # Create high-res base variants BEFORE mesh deformation
    body_dil = dilate_rgb_edges(body_rgb, body_a, passes=4)
    pal_im = body_dil.resize((128, 128), Image.Resampling.BILINEAR).quantize(colors=30, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)

    # Build a savage snarling/blazing-eye variant at high-res (1024x1024) for 'fire' frames!
    snarl_rgb = body_dil.copy()
    sd = ImageDraw.Draw(snarl_rgb)
    ex, ey, er = EYE
    # Blazing furious butcher eye glow
    sd.ellipse([ex - er - 4, ey - er - 3, ex + er + 4, ey + er + 3], fill=(220, 22, 28))
    sd.ellipse([ex - 5, ey - 5, ex + 5, ey + 5], fill=(255, 165, 45))
    # Open snarling boar maw & bared white tusk highlight around (635..695, 195..245)
    sd.polygon([(628, 206), (694, 196), (690, 232), (636, 236)], fill=(42, 10, 14))
    sd.polygon([(650, 228), (660, 202), (668, 228)], fill=(242, 232, 210))
    sd.polygon([(674, 224), (682, 205), (688, 224)], fill=(235, 222, 198))

    blink_rgb = body_dil.copy()
    ImageDraw.Draw(blink_rgb).ellipse([ex - er - 2, ey - er - 2, ex + er + 2, ey + er + 2], fill=(64, 38, 40))

    def deform_pig_to_frame(rgb_src, a_src, lean_px, chest_swell, crouch_px, apron_whip, head_nod):
        """Deforms 1024x1024 Pigman smoothly in source space around FEET=(470, 955), then crunches to 256x144!"""
        NX, NY = 10, 10
        def uv(gx, gy):
            u, v = gx / float(NX), gy / float(NY)
            x, y = u * hw, v * hh
            # Feet at y=955 stay planted; upper body leans & crouches
            above_feet = max(0.0, (FEET_Y - y) / float(FEET_Y - TOP))
            dx = -lean_px * above_feet
            dy = -crouch_px * above_feet
            # Chest & belly breathing swell (v in 0.25..0.68)
            if 0.20 < v < 0.72:
                sw_w = math.sin(((v - 0.20) / 0.52) * math.pi)
                dx -= chest_swell * sw_w * (1.0 if x > 470 else -0.35)
                dy += chest_swell * 0.35 * sw_w
            # Head nod / recoil kick (v < 0.26)
            if v < 0.28:
                hw_w = (0.28 - v) / 0.28
                dy -= head_nod * hw_w
                dx -= head_nod * 0.5 * hw_w
            # Tattered lower apron wind/backdraft whip (v > 0.55)
            if v > 0.54 and (x < 430 or x > 520 or v < 0.84):
                aw = ((v - 0.54) / 0.46) ** 1.3
                dx -= apron_whip * aw * math.sin(v * 9.0 + u * 4.0)
            return (x + dx, y + dy)

        grid = [[uv(gx, gy) for gx in range(NX + 1)] for gy in range(NY + 1)]
        mesh = []
        for gy in range(NY):
            y0_, y1_ = int(round(gy * hh / float(NY))), int(round((gy + 1) * hh / float(NY)))
            for gx in range(NX):
                x0_, x1_ = int(round(gx * hw / float(NX))), int(round((gx + 1) * hw / float(NX)))
                p00, p01, p11, p10 = grid[gy][gx], grid[gy + 1][gx], grid[gy + 1][gx + 1], grid[gy][gx + 1]
                mesh.append(((x0_, y0_, x1_, y1_), (p00[0], p00[1], p01[0], p01[1], p11[0], p11[1], p10[0], p10[1])))

        r_c, g_c, b_c = rgb_src.split()
        tr = r_c.transform((hw, hh), Image.MESH, mesh, Image.BICUBIC)
        tg = g_c.transform((hw, hh), Image.MESH, mesh, Image.BICUBIC)
        tb = b_c.transform((hw, hh), Image.MESH, mesh, Image.BICUBIC)
        ta = a_src.transform((hw, hh), Image.MESH, mesh, Image.BICUBIC)
        part = crunch_pixel_sprite(Image.merge("RGBA", (tr, tg, tb, ta)), hw * K, hh * K, palette_im=pal_im, add_outline=True)
        frm = Image.new("RGBA", FRAME, (0, 0, 0, 0))
        px = int(round(ORIGIN[0] - FEET[0] * K))
        py = int(round(ORIGIN[1] - FEET[1] * K))
        frm.alpha_composite(part, (px, py))
        return frm

    # Idle 0..3: heavy butcher breathing heave + apron sway + blink on frame 3
    f_idle0 = deform_pig_to_frame(body_dil,  body_a, lean_px=0.0,   chest_swell=0.0,  crouch_px=0.0,   apron_whip=0.0,   head_nod=0.0)
    f_idle1 = deform_pig_to_frame(body_dil,  body_a, lean_px=6.0,   chest_swell=12.0, crouch_px=-10.0, apron_whip=10.0,  head_nod=-6.0)
    f_idle2 = deform_pig_to_frame(body_dil,  body_a, lean_px=10.0,  chest_swell=18.0, crouch_px=-16.0, apron_whip=18.0,  head_nod=-10.0)
    f_idle3 = deform_pig_to_frame(blink_rgb, body_a, lean_px=4.0,   chest_swell=8.0,  crouch_px=-6.0,  apron_whip=-10.0, head_nod=-4.0)

    # Fire 4..7: aggressive forward brace, savage open-tusk snarl, recoil kick & apron backdraft whip!
    f_fire0 = deform_pig_to_frame(snarl_rgb, body_a, lean_px=22.0,  chest_swell=16.0, crouch_px=14.0,  apron_whip=-26.0, head_nod=10.0)
    f_fire1 = deform_pig_to_frame(snarl_rgb, body_a, lean_px=8.0,   chest_swell=22.0, crouch_px=20.0,  apron_whip=24.0,  head_nod=-12.0)
    f_fire2 = deform_pig_to_frame(snarl_rgb, body_a, lean_px=26.0,  chest_swell=14.0, crouch_px=12.0,  apron_whip=-30.0, head_nod=14.0)
    f_fire3 = deform_pig_to_frame(snarl_rgb, body_a, lean_px=12.0,  chest_swell=20.0, crouch_px=18.0,  apron_whip=20.0,  head_nod=-8.0)

    # Hurt 8: violent backward flinch + crimson hit tint
    f_hurt_raw = deform_pig_to_frame(snarl_rgb, body_a, lean_px=-34.0, chest_swell=-8.0, crouch_px=16.0, apron_whip=32.0, head_nod=-24.0)
    hr, hg, hb, ha = f_hurt_raw.split()
    f_hurt = Image.merge("RGBA", (
        hr.point(lambda v: min(255, int(v * 1.35 + 65))),
        hg.point(lambda v: int(v * 0.48)),
        hb.point(lambda v: int(v * 0.42)),
        ha,
    ))

    # Dead 9
    dead_full = drop_ground_shadow_pillow(cut_backdrop_pillow(os.path.join(src_dir, "pig_dead.png")), DEAD_SHADOW_Y)
    dx0, dy0, dx1, dy1 = DEAD_BOX
    dcrop = dead_full.crop((dx0, dy0, dx1, dy1))
    kd = K * 0.68
    f_dead = Image.new("RGBA", FRAME, (0, 0, 0, 0))
    dpart = crunch_pixel_sprite(dcrop, dcrop.width * kd, dcrop.height * kd, n_colors=28)
    f_dead.alpha_composite(dpart, (int(round(ORIGIN[0] + (dx0 - (dx0 + dx1) // 2) * kd)), int(round(ORIGIN[1] + (dy0 - DEAD_SHADOW_Y) * kd))))

    # Stand 10..11: 2-frame breathing idle for non-gun preview
    stand_full = drop_ground_shadow_pillow(cut_backdrop_pillow(os.path.join(src_dir, "pig_stand.png")), SHADOW_Y, FEET_X)
    stand_dil = dilate_rgb_edges(stand_full.convert("RGB"), stand_full.getchannel("A"), passes=4)
    f_stand0 = deform_pig_to_frame(stand_dil, stand_full.getchannel("A"), 0.0, 0.0, 0.0, 0.0, 0.0)
    f_stand1 = deform_pig_to_frame(stand_dil, stand_full.getchannel("A"), 5.0, 16.0, -14.0, 14.0, -8.0)

    frames = [f_idle0, f_idle1, f_idle2, f_idle3, f_fire0, f_fire1, f_fire2, f_fire3, f_hurt, f_dead, f_stand0, f_stand1]
    sheet = Image.new("RGBA", (FRAME[0] * 12, FRAME[1]), (0, 0, 0, 0))
    for idx, fr in enumerate(frames):
        sheet.paste(fr, (idx * FRAME[0], 0))
    sheet.save(os.path.join(ART_DIR, "player", "pigman_body.png"), "PNG")
    return sheet


def build_animated_chef_cat_8frames():
    """Builds an 8-frame Option A Crunch-Ink truck_cat.png (464x64, 8x 58x64 @ scale 1.0):
      0: Front sit, ears perked, paws on sill
      1: Front slow-blink + left paw kneading sill + toque bob
      2: Front right paw kneading sill + fluffy ruff swell
      3: Watch aside (ears forward, alert)
      4: Watch aside cheering/meowing (mouth open + excited ear flick + paw tap during firefights!)
      5: Counter walk stride A
      6: Counter walk stride B
      7: Startled ducking (airplane ears flattened, wide eyes)
    """
    tc = Image.open(os.path.join(HD_SRC, "truck_cat_longhair.png")).convert("RGB")
    p_front = surgical_extract(tc, (0.02, 0.02, 0.49, 0.98), tol=36, interior_holes=False, drop_shadow=False)
    p_side  = surgical_extract(tc, (0.51, 0.02, 0.98, 0.98), tol=36, interior_holes=False, drop_shadow=False)

    def grim_cat(im):
        r, g, b, a = im.split()
        rgb = ImageEnhance.Color(ImageEnhance.Contrast(ImageEnhance.Brightness(Image.merge("RGB", (r, g, b))).enhance(0.85)).enhance(1.24)).enhance(0.88)
        rgb.putalpha(a)
        return rgb

    p_front = grim_cat(p_front)
    p_side = grim_cat(p_side)

    W2, H2 = 116, 128
    max_w, max_h = max(p_front.width, p_side.width), max(p_front.height, p_side.height)
    sc = min(106.0 / float(max_w), 120.0 / float(max_h))

    def place_hi(pose):
        nw, nh = int(round(pose.width * sc)), int(round(pose.height * sc))
        rs = pose.resize((nw, nh), Image.Resampling.LANCZOS)
        c = Image.new("RGBA", (W2, H2), (0, 0, 0, 0))
        c.alpha_composite(rs, ((W2 - nw) // 2, H2 - nh))
        return c

    hi_front = place_hi(p_front)
    hi_side = place_hi(p_side)
    pal_im = hi_front.convert("RGB").resize((64, 64), Image.Resampling.BILINEAR).quantize(colors=24, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)

    def warp_cat_hi(hi_im, ear_droop=0.0, head_tilt=0.0, bob_y=0.0, l_paw_lift=0.0, r_paw_lift=0.0, stride_x=0.0):
        NX, NY = 8, 8
        r0, g0, b0, a0 = hi_im.split()
        rgb_d = dilate_rgb_edges(Image.merge("RGB", (r0, g0, b0)), a0, passes=3)
        rd, gd, bd = rgb_d.split()

        def uv(gx, gy):
            u, v = gx / float(NX), gy / float(NY)
            x, y = u * W2, v * H2
            dx, dy = 0.0, 0.0
            # Breathing / bob on upper body (v < 0.85)
            dy -= bob_y * max(0.0, 1.0 - v / 0.90)
            # Head tilt & ear droop (v < 0.48)
            if v < 0.48:
                hw = (0.48 - v) / 0.48
                dx -= head_tilt * hw
                if abs(u - 0.5) > 0.16:
                    dy -= ear_droop * hw * (abs(u - 0.5) / 0.34)
                    dx -= ear_droop * 0.55 * (1.0 if u > 0.5 else -1.0) * hw
            # Left vs right paw kneading / stepping at sill (v > 0.74)
            if v > 0.72:
                pw = ((v - 0.72) / 0.28) ** 1.2
                if u < 0.48:
                    dy += l_paw_lift * pw
                    dx -= stride_x * pw
                elif u > 0.52:
                    dy += r_paw_lift * pw
                    dx += stride_x * pw
            return (x + dx, y + dy)

        grid = [[uv(gx, gy) for gx in range(NX + 1)] for gy in range(NY + 1)]
        mesh = []
        for gy in range(NY):
            y0_, y1_ = int(round(gy * H2 / float(NY))), int(round((gy + 1) * H2 / float(NY)))
            for gx in range(NX):
                x0_, x1_ = int(round(gx * W2 / float(NX))), int(round((gx + 1) * W2 / float(NX)))
                p00, p01, p11, p10 = grid[gy][gx], grid[gy + 1][gx], grid[gy + 1][gx + 1], grid[gy][gx + 1]
                mesh.append(((x0_, y0_, x1_, y1_), (p00[0], p00[1], p01[0], p01[1], p11[0], p11[1], p10[0], p10[1])))

        tr = rd.transform((W2, H2), Image.MESH, mesh, Image.BICUBIC)
        tg = gd.transform((W2, H2), Image.MESH, mesh, Image.BICUBIC)
        tb = bd.transform((W2, H2), Image.MESH, mesh, Image.BICUBIC)
        ta = a0.transform((W2, H2), Image.MESH, mesh, Image.BICUBIC)
        return Image.merge("RGBA", (tr, tg, tb, ta))

    # Add happy slow-blink on front frame 1 & cheering open pink mouth on side frame 4!
    hi_f1 = warp_cat_hi(hi_front, ear_droop=-3.0, head_tilt=2.5, bob_y=3.5, l_paw_lift=7.0, r_paw_lift=0.0)
    d1 = ImageDraw.Draw(hi_f1)
    # Happy squinting tabby eyelids around y=56..62
    d1.line([(42, 58), (51, 59)], fill=(38, 34, 36, 255), width=3)
    d1.line([(65, 59), (74, 58)], fill=(38, 34, 36, 255), width=3)

    hi_f2 = warp_cat_hi(hi_front, ear_droop=2.0, head_tilt=-2.5, bob_y=5.0, l_paw_lift=0.0, r_paw_lift=7.0)
    hi_f3 = warp_cat_hi(hi_side, ear_droop=0.0, head_tilt=0.0, bob_y=0.0)
    hi_f4 = warp_cat_hi(hi_side, ear_droop=-5.0, head_tilt=-4.0, bob_y=5.5, l_paw_lift=8.0, r_paw_lift=3.0)
    d4 = ImageDraw.Draw(hi_f4)
    # Cute excited open 'meow!' mouth on side-looking pose
    d4.polygon([(46, 69), (56, 69), (52, 77)], fill=(185, 58, 72, 255))

    hi_f5 = warp_cat_hi(hi_side, head_tilt=-3.0, bob_y=4.5, l_paw_lift=8.0, r_paw_lift=-2.0, stride_x=7.0)
    hi_f6 = warp_cat_hi(hi_side, head_tilt=2.0,  bob_y=-2.0, l_paw_lift=-2.0, r_paw_lift=8.0, stride_x=-7.0)
    hi_f7 = warp_cat_hi(hi_front, ear_droop=13.0, head_tilt=0.0, bob_y=-6.0, l_paw_lift=3.0, r_paw_lift=3.0)

    hi_list = [hi_front, hi_f1, hi_f2, hi_f3, hi_f4, hi_f5, hi_f6, hi_f7]
    sheet = Image.new("RGBA", (58 * 8, 64), (0, 0, 0, 0))
    for idx, him in enumerate(hi_list):
        c1 = crunch_pixel_sprite(him, 58, 64, palette_im=pal_im, add_outline=True)
        sheet.paste(c1, (idx * 58, 0))
    sheet.save(os.path.join(ART_DIR, "env", "truck_cat.png"), "PNG")
    return sheet


def patch_staged_manifest(mutants_and_bosses_txt):
    src_manifest = os.path.join(ROOT, "data", "art_manifest.gd")
    s = open(src_manifest, encoding="utf-8").read()

    # 1. Replace player_body with 12-frame animated version (idle 0..3, fire 4..7, hurt 8, dead 9, stand 10..11)
    pb_new = (
        '\t"player_body": {\n'
        '\t\t"path": "res://assets/sprites/player/pigman_body.png", "size": Vector2(3072, 144),\n'
        '\t\t"hframes": 12, "vframes": 1, "scale": S,\n'
        '\t\t"origin": Vector2(128, 141),\n'
        '\t\t"anims": {\n'
        '\t\t\t"idle": {"frames": [0, 1, 2, 1, 0, 1, 2, 3], "fps": 6.5, "loop": true},\n'
        '\t\t\t"fire": {"frames": [4, 5, 6, 7], "fps": 12.0, "loop": true},\n'
        '\t\t\t"hurt": {"frames": [8], "fps": 1.0, "loop": false},\n'
        '\t\t\t"dead": {"frames": [9], "fps": 1.0, "loop": false},\n'
        '\t\t\t"stand": {"frames": [10, 11], "fps": 3.5, "loop": true},\n'
        '\t\t},'
    )
    s = re.sub(
        r'\t"player_body": \{\n\t\t"path":.*\n\t\t"hframes":.*\n\t\t"origin":.*\n\t\t"anims": \{\n(?:\t\t\t.*\n)*?\t\t\},',
        pb_new,
        s,
    )

    # 2. Replace mutants + bosses section with all 56 unique entries!
    BEGIN = "\t# >>> mutants: generated by tools/art_pipeline/monsters_v0945.py (do not edit by hand)\n"
    END = "\t# <<< mutants\n"
    i0 = s.index("\t# >>> mutants")
    i1 = s.index(END)
    s = s[:i0] + BEGIN + mutants_and_bosses_txt + s[i1:]

    # 3. Replace truck_cat with 8-frame 464x64 entry
    s = re.sub(
        r'^\t"truck_cat": \{.*$',
        '\t"truck_cat": {"path": "res://assets/sprites/env/truck_cat.png", "size": Vector2(464, 64), "hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(29, 64)},',
        s, flags=re.M,
    )

    os.makedirs(SCRATCH, exist_ok=True)
    stage_out = os.path.join(SCRATCH, "art_manifest_v2.gd")
    open(stage_out, "w", encoding="utf-8", newline="\n").write(s)
    return stage_out


def build_variety_and_anim_qa(pig_sheet, cat_sheet, motion_audit):
    # 1. All 16 Unique Bosses 4x4 Showcase Grid
    dests = [
        "outskirts", "junk_bazaar", "drive_in", "food_court",
        "rust_flats", "scrap_mountain", "tank_graveyard", "smelter_pits",
        "glow_crater", "reactor_row", "neon_strip", "static_fields",
        "sewer_delta", "flesh_farms", "fungal_bog", "bloat_marsh",
    ]
    cw, ch = 300, 235
    b_qa = Image.new("RGBA", (cw * 4, ch * 4), (32, 30, 34, 255))
    bd = ImageDraw.Draw(b_qa)
    for idx, dest in enumerate(dests):
        col, row = idx % 4, idx // 4
        im = Image.open(os.path.join(ART_DIR, "enemies", f"boss_{dest}.png")).convert("RGBA")
        fw = im.width // 8
        fh = im.height
        f0 = im.crop((0, 0, fw, fh))
        sc = min((cw - 24) / float(fw), (ch - 34) / float(fh))
        rs = f0.resize((int(round(fw * sc)), int(round(fh * sc))), Image.Resampling.NEAREST)
        b_qa.alpha_composite(rs, (col * cw + (cw - rs.width) // 2, row * ch + (ch - 26 - rs.height)))
        bd.rectangle([col * cw + 6, row * ch + ch - 22, col * cw + cw - 6, row * ch + ch - 4], fill=(22, 18, 20, 255))
        bd.text((col * cw + 12, row * ch + ch - 19), f"boss_{dest} ({fw}x{fh})", fill=(245, 220, 155, 255))
    b_qa.convert("RGB").save(os.path.join(SCRATCH, "qa_16_unique_bosses.png"), "PNG")

    # 2. All 40 Unique Mutants 8x5 Showcase Grid
    mcw, mch = 195, 145
    m_qa = Image.new("RGBA", (mcw * 8, mch * 5), (32, 30, 34, 255))
    md = ImageDraw.Draw(m_qa)
    mut_rows = [a for a in motion_audit if a[0].startswith("enemy_")]
    for idx, (aid, cname, n_fr, pct) in enumerate(mut_rows):
        col, row = idx % 8, idx // 8
        stem = aid.replace("enemy_", "")
        im = Image.open(os.path.join(ART_DIR, "enemies", f"{stem}.png")).convert("RGBA")
        fw = im.width // n_fr
        fh = im.height
        f0 = im.crop((0, 0, fw, fh))
        sc = min((mcw - 14) / float(fw), (mch - 28) / float(fh))
        rs = f0.resize((max(1, int(fw * sc)), max(1, int(fh * sc))), Image.Resampling.NEAREST)
        m_qa.alpha_composite(rs, (col * mcw + (mcw - rs.width) // 2, row * mch + (mch - 22 - rs.height)))
        md.text((col * mcw + 5, row * mch + mch - 18), f"{stem[:18]} ({pct}%)", fill=(240, 216, 155, 255))
    m_qa.convert("RGB").save(os.path.join(SCRATCH, "qa_40_unique_mutants.png"), "PNG")

    # 3. Animation Strip Proof: Pigman (idle vs fire vs hurt), 8-Frame Chef Cat, and Sample 8-Frame Enemy Walk!
    a_qa = Image.new("RGBA", (1520, 740), (36, 33, 35, 255))
    ad = ImageDraw.Draw(a_qa)
    ad.text((20, 12), "PIGMAN ANIMATED FRAMES: [0..3 IDLE BREATHING & BLINK]  |  [4..7 SAVAGE FIRING SNARL, BRACE & APRON WHIP]  |  [8 HURT]", fill=(245, 220, 155, 255))
    for i in range(9):
        pf = pig_sheet.crop((i * 256 + 68, 0, i * 256 + 228, 144))
        a_qa.alpha_composite(pf, (16 + i * 164, 38))

    ad.text((20, 200), "CHEF CAT 8-FRAME SHEET (2x ZOOM): [0..2 FRONT KNEAD & BLINK] | [3..4 WATCH & EXCITED MEOW] | [5..6 WALK] | [7 DUCK]", fill=(245, 220, 155, 255))
    for i in range(8):
        cf = cat_sheet.crop((i * 58, 0, (i + 1) * 58, 64)).resize((116, 128), Image.Resampling.NEAREST)
        a_qa.alpha_composite(cf, (24 + i * 178, 228))

    ad.text((20, 380), "SAMPLE 8-FRAME BIOMECHANICAL WALK STRIPS: Volt Ape (Tesla Arcs) & The Slag Golem Boss (Molten Fists)", fill=(245, 220, 155, 255))
    va = Image.open(os.path.join(ART_DIR, "enemies", "scrapper_shield_alt.png")).convert("RGBA")
    vfw = va.width // 8
    for i in range(8):
        vf = va.crop((i * vfw, 0, (i + 1) * vfw, va.height))
        sc = min(175.0 / vfw, 140.0 / va.height)
        rs = vf.resize((int(vfw * sc), int(va.height * sc)), Image.Resampling.NEAREST)
        a_qa.alpha_composite(rs, (20 + i * 185, 408 + (140 - rs.height)))

    sg = Image.open(os.path.join(ART_DIR, "enemies", "boss_smelter_pits.png")).convert("RGBA")
    sfw = sg.width // 8
    for i in range(8):
        sf = sg.crop((i * sfw, 0, (i + 1) * sfw, sg.height))
        sc = min(175.0 / sfw, 155.0 / sg.height)
        rs = sf.resize((int(sfw * sc), int(sg.height * sc)), Image.Resampling.NEAREST)
        a_qa.alpha_composite(rs, (20 + i * 185, 565 + (155 - rs.height)))

    a_qa.convert("RGB").save(os.path.join(SCRATCH, "qa_animations_proof.png"), "PNG")


def main():
    print("1. Building all 56 unique animated Option A enemies (40) & bosses (16)...")
    blocks_txt, motion_audit = build_all_56_unique_enemies_and_bosses()
    min_m = min(x[3] for x in motion_audit)
    avg_m = sum(x[3] for x in motion_audit) / len(motion_audit)
    print(f"   Motion audit across all 56 creatures: min={min_m:.1f}%, avg={avg_m:.1f}%")

    print("2. Building 12-frame animated Pigman Butcher...")
    pig_sheet = build_animated_pigman_12frames()

    print("3. Building 8-frame animated Longhaired Grey Tabby Chef Cat...")
    cat_sheet = build_animated_chef_cat_8frames()

    print("4. Staging updated art_manifest.gd & rendering QA sheets...")
    stage_out = patch_staged_manifest(blocks_txt)
    build_variety_and_anim_qa(pig_sheet, cat_sheet, motion_audit)
    print("COMPLETE! Staged manifest:", stage_out)


if __name__ == "__main__":
    main()
