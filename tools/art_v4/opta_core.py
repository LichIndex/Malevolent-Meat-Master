#!/usr/bin/env python3
"""Core Option A (Crunch-Ink Biomechanical Pixel Art) image processing primitives.
Pure C-accelerated Pillow (zero numpy/scipy required):
- matte_flat_bg: clean flood-fill extraction from #9e998e warm-grey or #FFFFFF white sheets
- dilate_rgb_edges: spreads foreground RGB outward so downsampling never bleeds bg colors
- crunch_pixel_sprite: downsamples to 1:1 integer pixel grid, snaps RGB to flat cel-pixel
  palette clusters (dither=NONE), thresholds crisp 1-bit pixel alpha, and enforces a 1px
  dark ink (#141013) pixel contour (preserving bright emissive arcs/flames/slime).
- animate_crunch_walk_8frames: deforms high-res Option A art via Image.MESH across 8 walk
  frames, then quantizes all 8 frames against a shared master cel-pixel palette with crisp
  per-frame 1px ink outlines so walk animations look genuinely hand-pixelated.
"""
import math
import sys

sys.modules["numpy"] = None
sys.modules["numpy.typing"] = None

from PIL import Image, ImageChops, ImageDraw, ImageFilter

INK_COLOR = (20, 16, 19)  # #141013 Option A dark charcoal pixel-ink


def dilate_rgb_edges(rgb_im, alpha_im, passes=4):
    solid_mask = alpha_im.point(lambda a: 255 if a >= 128 else 0)
    cur_rgb = rgb_im.copy()
    cur_mask = solid_mask
    for _ in range(passes):
        r, g, b = cur_rgb.split()
        pr = ImageChops.multiply(r, cur_mask).filter(ImageFilter.BoxBlur(1))
        pg = ImageChops.multiply(g, cur_mask).filter(ImageFilter.BoxBlur(1))
        pb = ImageChops.multiply(b, cur_mask).filter(ImageFilter.BoxBlur(1))
        pm = cur_mask.filter(ImageFilter.BoxBlur(1))
        pm_b = pm.tobytes()
        pr_b, pg_b, pb_b = pr.tobytes(), pg.tobytes(), pb.tobytes()
        nr, ng, nb = bytearray(len(pm_b)), bytearray(len(pm_b)), bytearray(len(pm_b))
        for i, m in enumerate(pm_b):
            if m > 2:
                nr[i] = min(255, (pr_b[i] * 255 + (m >> 1)) // m)
                ng[i] = min(255, (pg_b[i] * 255 + (m >> 1)) // m)
                nb[i] = min(255, (pb_b[i] * 255 + (m >> 1)) // m)
        expanded = Image.merge("RGB", (
            Image.frombytes("L", cur_rgb.size, bytes(nr)),
            Image.frombytes("L", cur_rgb.size, bytes(ng)),
            Image.frombytes("L", cur_rgb.size, bytes(nb)),
        ))
        cur_rgb = Image.composite(cur_rgb, expanded, cur_mask)
        cur_mask = pm.point(lambda v: 255 if v > 8 else 0)
    return cur_rgb


def matte_flat_bg(rgb_img, box=(0.0, 0.0, 1.0, 1.0), tol=42, interior_holes=False, hole_min_px=100, drop_shadow=True):
    """Extracts a sprite from a flat cell background (warm grey #9e998e, slate, or #FFFFFF white)
    using perimeter corner sampling + flood-fill, optionally dropping flat ground cast shadows."""
    w, h = rgb_img.size
    x0, y0 = int(round(box[0] * w)), int(round(box[1] * h))
    x1, y1 = int(round(box[2] * w)), int(round(box[3] * h))
    sub = rgb_img.crop((x0, y0, x1, y1)).convert("RGB")

    # Pad 6px using median perimeter color so flood-fill wraps cleanly even if art touches a crop edge
    sw, sh = sub.size
    edge_samples = []
    for sx in range(0, sw, max(1, sw // 24)):
        edge_samples.append(sub.getpixel((sx, 0)))
        edge_samples.append(sub.getpixel((sx, sh - 1)))
    for sy in range(0, sh, max(1, sh // 24)):
        edge_samples.append(sub.getpixel((0, sy)))
        edge_samples.append(sub.getpixel((sw - 1, sy)))
    bg_r = sorted(p[0] for p in edge_samples)[len(edge_samples) // 2]
    bg_g = sorted(p[1] for p in edge_samples)[len(edge_samples) // 2]
    bg_b = sorted(p[2] for p in edge_samples)[len(edge_samples) // 2]

    pad = 6
    cell = Image.new("RGB", (sw + pad * 2, sh + pad * 2), (bg_r, bg_g, bg_b))
    cell.paste(sub, (pad, pad))
    cw, ch = cell.size

    r, g, b = cell.split()
    rb, gb, bb = r.tobytes(), g.tobytes(), b.tobytes()
    is_white_bg = (bg_r > 230 and bg_g > 230 and bg_b > 230)

    cand = bytearray(cw * ch)
    for i in range(cw * ch):
        pr_, pg_, pb_ = rb[i], gb[i], bb[i]
        d = abs(pr_ - bg_r) + abs(pg_ - bg_g) + abs(pb_ - bg_b)
        if d <= tol:
            cand[i] = 255
        elif is_white_bg and min(pr_, pg_, pb_) > 232 and (max(pr_, pg_, pb_) - min(pr_, pg_, pb_)) < 20:
            cand[i] = 255
        elif drop_shadow and not is_white_bg:
            # Flat muted cast shadow on #9e998e warm-grey sheets: darker neutral tint of bg with very low chroma
            mx_c = max(pr_, pg_, pb_)
            mn_c = min(pr_, pg_, pb_)
            if (mx_c - mn_c) < 22 and 58 < mx_c < bg_r - 8 and pr_ >= pb_ - 4:
                # Only treat as shadow candidate in lower 22% of cell
                if (i // cw) > int(ch * 0.76):
                    cand[i] = 255

    flood = Image.frombytes("L", (cw, ch), bytes(cand))
    ImageDraw.floodfill(flood, (0, 0), 128)

    if interior_holes:
        fb = bytearray(flood.tobytes())
        vis = bytearray(cw * ch)
        for st in range(cw * ch):
            if fb[st] == 255 and not vis[st]:
                q = [st]
                vis[st] = 1
                comp = []
                while q:
                    cur = q.pop()
                    comp.append(cur)
                    cx_, cy_ = cur % cw, cur // cw
                    for nb_i in (
                        cur - 1 if cx_ > 0 else -1,
                        cur + 1 if cx_ + 1 < cw else -1,
                        cur - cw if cy_ > 0 else -1,
                        cur + cw if cy_ + 1 < ch else -1,
                    ):
                        if nb_i >= 0 and fb[nb_i] == 255 and not vis[nb_i]:
                            vis[nb_i] = 1
                            q.append(nb_i)
                if len(comp) >= hole_min_px:
                    for idx_p in comp:
                        fb[idx_p] = 128
        flood = Image.frombytes("L", (cw, ch), bytes(fb))

    # Erode foreground by 1px at high-res to strip any 1px anti-aliased paper/grey halo
    fg = flood.point(lambda v: 0 if v == 128 else 255)
    fg_clean = fg.filter(ImageFilter.MinFilter(3))
    # Keep thin 1px lightning/tendrils where saturation or dark ink contrast is very strong!
    fb_b = flood.tobytes()
    fgc_b = bytearray(fg_clean.tobytes())
    for i in range(cw * ch):
        if fb_b[i] != 128 and fgc_b[i] == 0:
            pr_, pg_, pb_ = rb[i], gb[i], bb[i]
            mx_c, mn_c = max(pr_, pg_, pb_), min(pr_, pg_, pb_)
            if mx_c < 55 or (mx_c - mn_c) > 75:
                fgc_b[i] = 255
    alpha_im = Image.frombytes("L", (cw, ch), bytes(fgc_b))

    bbox = alpha_im.getbbox()
    if not bbox:
        raise RuntimeError(f"Empty crop in box {box}")
    cx0, cy0 = max(0, bbox[0] - 2), max(0, bbox[1] - 2)
    cx1, cy1 = min(cw, bbox[2] + 2), min(ch, bbox[3] + 2)
    rgb_crop = cell.crop((cx0, cy0, cx1, cy1))
    a_crop = alpha_im.crop((cx0, cy0, cx1, cy1))
    rgb_dil = dilate_rgb_edges(rgb_crop, a_crop, passes=4)
    rgb_dil.putalpha(a_crop)
    return rgb_dil


def apply_crunch_outline(rgb_im, bin_alpha, ink_col=INK_COLOR):
    """Applies a crisp 1px dark pixel-ink (#141013) border on boundary foreground pixels,
    preserving bright saturated emissive pixels (cyan arcs, neon slime, white-hot flames)."""
    w, h = rgb_im.size
    r, g, b = rgb_im.split()
    rb, gb, bb = bytearray(r.tobytes()), bytearray(g.tobytes()), bytearray(b.tobytes())
    ab = bytearray(bin_alpha.tobytes())

    # Drop isolated single-pixel dust specks (0 orthogonal neighbors)
    for y in range(h):
        row = y * w
        for x in range(w):
            i = row + x
            if ab[i] == 255:
                n_on = 0
                if x > 0 and ab[i - 1] == 255:
                    n_on += 1
                if x + 1 < w and ab[i + 1] == 255:
                    n_on += 1
                if y > 0 and ab[i - w] == 255:
                    n_on += 1
                if y + 1 < h and ab[i + w] == 255:
                    n_on += 1
                if n_on == 0:
                    ab[i] = 0

    ir, ig, ib = ink_col
    for y in range(h):
        row = y * w
        for x in range(w):
            i = row + x
            if ab[i] != 255:
                continue
            on_edge = (
                x == 0 or x == w - 1 or y == 0 or y == h - 1
                or ab[i - 1] == 0 or ab[i + 1] == 0 or ab[i - w] == 0 or ab[i + w] == 0
            )
            if on_edge:
                pr_, pg_, pb_ = rb[i], gb[i], bb[i]
                mx_c = max(pr_, pg_, pb_)
                sat_c = mx_c - min(pr_, pg_, pb_)
                # Keep bright saturated emissive tips (cyan Tesla lightning, hot flame, neon-lime drip)
                if mx_c >= 210 and sat_c >= 85:
                    continue
                rb[i], gb[i], bb[i] = ir, ig, ib

    out_rgb = Image.merge("RGB", (
        Image.frombytes("L", (w, h), bytes(rb)),
        Image.frombytes("L", (w, h), bytes(gb)),
        Image.frombytes("L", (w, h), bytes(bb)),
    ))
    out_a = Image.frombytes("L", (w, h), bytes(ab))
    out_rgb.putalpha(out_a)
    return out_rgb


def crunch_pixel_sprite(rgba_im, target_w, target_h, n_colors=28, palette_im=None, add_outline=True):
    """Converts a high-res RGBA crop into a 1:1 Option A Crunch-Ink Pixel Art sprite:
    crisp stepped cel-pixel color clusters (dither=NONE), binary pixel alpha, and 1px dark ink rim."""
    tw, th = max(1, int(round(target_w))), max(1, int(round(target_h)))
    rgba_im = rgba_im.convert("RGBA")
    r, g, b, a = rgba_im.split()
    rgb_dil = dilate_rgb_edges(Image.merge("RGB", (r, g, b)), a, passes=4)

    # Box/Bilinear downsample + slight crispness boost before MEDIANCUT quantization (dither=NONE)
    rgb_s = rgb_dil.resize((tw, th), Image.Resampling.BILINEAR)
    rgb_s = rgb_s.filter(ImageFilter.UnsharpMask(radius=0.7, percent=65, threshold=2))
    if palette_im is not None:
        rgb_q = rgb_s.quantize(palette=palette_im, dither=Image.Dither.NONE).convert("RGB")
    else:
        rgb_q = rgb_s.quantize(colors=n_colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")

    a_s = a.resize((tw, th), Image.Resampling.BILINEAR)
    a_bin = a_s.point(lambda v: 255 if v >= 112 else 0)

    if add_outline:
        return apply_crunch_outline(rgb_q, a_bin)
    rgb_q.putalpha(a_bin)
    return rgb_q


def fit_crunch_in_canvas(crop_rgba, cw, ch, pad_x=2, pad_top=2, pad_bot=2, align_bottom=True, n_colors=28, add_outline=True):
    avail_w = max(1, cw - pad_x * 2)
    avail_h = max(1, ch - pad_top - pad_bot)
    k = min(avail_w / float(crop_rgba.width), avail_h / float(crop_rgba.height))
    nw = max(1, int(round(crop_rgba.width * k)))
    nh = max(1, int(round(crop_rgba.height * k)))
    px_spr = crunch_pixel_sprite(crop_rgba, nw, nh, n_colors=n_colors, add_outline=add_outline)
    canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    px = (cw - nw) // 2
    py = (ch - pad_bot - nh) if align_bottom else (pad_top + (avail_h - nh) // 2)
    canvas.alpha_composite(px_spr, (px, py))
    return canvas


def animate_crunch_walk_8frames(base_hi_rgba, frame_w, frame_h, gait="biped", pad=4, n_colors=32):
    """Deforms a high-res Option A creature across 8 walk phases FIRST, then pixel-quantizes
    all 8 frames against a shared master cel-pixel palette + 1px dark ink outline per frame!"""
    # Work at 2x intermediate resolution for sub-pixel smooth mesh deformation, then crunch to 1x!
    W2, H2 = frame_w * 2, frame_h * 2
    pad2 = pad * 2
    avail_w, avail_h = W2 - 2 * pad2, H2 - 2 * pad2
    k = min(avail_w / float(base_hi_rgba.width), avail_h / float(base_hi_rgba.height))
    sw2 = max(8, int(round(base_hi_rgba.width * k)))
    sh2 = max(8, int(round(base_hi_rgba.height * k)))

    r_hi, g_hi, b_hi, a_hi = base_hi_rgba.convert("RGBA").split()
    rgb_hi = dilate_rgb_edges(Image.merge("RGB", (r_hi, g_hi, b_hi)), a_hi, passes=4)
    spr_rgb2 = rgb_hi.resize((sw2, sh2), Image.Resampling.LANCZOS)
    spr_a2 = a_hi.resize((sw2, sh2), Image.Resampling.LANCZOS)

    still2 = Image.new("RGBA", (W2, H2), (0, 0, 0, 0))
    ox2 = (W2 - sw2) // 2
    oy2 = H2 - 4 - sh2
    tmp_spr = spr_rgb2.copy()
    tmp_spr.putalpha(spr_a2)
    still2.alpha_composite(tmp_spr, (ox2, oy2))

    # Build shared master 32-color cel-pixel palette from frame 0 foreground
    pal_sample = spr_rgb2.resize((max(16, sw2 // 2), max(16, sh2 // 2)), Image.Resampling.BILINEAR)
    pal_im = pal_sample.quantize(colors=n_colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)

    if gait == "hound":
        stride_x, lift_y, bob_y, lean_x, writhe = 10.0, 5.0, 3.0, 4.0, 0.0
    elif gait == "boss_tentacle":
        stride_x, lift_y, bob_y, lean_x, writhe = 7.5, 3.0, 3.0, 3.5, 7.0
    elif gait == "boss_heavy":
        stride_x, lift_y, bob_y, lean_x, writhe = 8.0, 4.2, 3.6, 4.0, 0.0
    else:
        stride_x, lift_y, bob_y, lean_x, writhe = 8.5, 4.2, 3.0, 3.5, 0.0

    NX, NY = 12, 10
    r0, g0, b0, a0 = still2.split()
    rgb0_dil = dilate_rgb_edges(Image.merge("RGB", (r0, g0, b0)), a0, passes=4)
    r0d, g0d, b0d = rgb0_dil.split()

    strip = Image.new("RGBA", (frame_w * 8, frame_h), (0, 0, 0, 0))
    for f_idx in range(8):
        ph = (2.0 * math.pi * f_idx) / 8.0
        bob = bob_y * math.sin(2.0 * ph - 0.35)
        squash = 0.016 * math.cos(2.0 * ph - 0.35)

        def src_uv(gx, gy):
            u = gx / float(NX)
            v = gy / float(NY)
            x = gx * (W2 / float(NX))
            y = gy * (H2 / float(NY))
            upper_w = max(0.0, 1.0 - v / 0.65)
            dx = -lean_x * upper_w * math.sin(ph - 0.5)
            dy = -bob * (1.0 - 0.55 * max(0.0, (v - 0.72) / 0.28))
            foot_y = H2 - 4.0
            dy += (y - foot_y) * squash
            dx -= (x - W2 * 0.5) * squash * 0.6
            if v > 0.50:
                leg_t = ((v - 0.50) / 0.50) ** 1.35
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
        crunched = crunch_pixel_sprite(def_hi, frame_w, frame_h, palette_im=pal_im, add_outline=True)
        strip.paste(crunched, (f_idx * frame_w, 0))

    ox1 = (ox2 + sw2 // 2) // 2
    top1 = oy2 // 2
    return strip, ox1, top1
