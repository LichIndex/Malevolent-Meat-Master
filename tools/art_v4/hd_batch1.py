#!/usr/bin/env python3
"""Batch 1 HD Painterly Art Pipeline (pure Pillow C-accelerated, zero numpy/scipy required):
- Archives the 5 generated master sheets into art_src/hd_v0101/*.png
- Extracts clean, halo-free anti-aliased RGBA sprites at 2x supersampled HD (scale = 0.5)
- Upgrades all 7 production stills (including brand-new Isotope Centrifuge & Deep-Fry Vat)
- Upgrades all modular flamethrower rig parts (nozzles, igniters, grip, pumps, shrouds, filters, racks)
- Upgrades truck_cat (2-pose chef cat), food_truck (map/garage MEAT truck), pickup_meat (3 cuts), and pickup_crate
- Re-cuts pigman_*, meat_truck*, and roof_tank_*/roof_cap_* from high-res art_src paintings at 2x HD with smooth alpha
- Updates data/rig_art.gd and data/art_manifest.gd cleanly and writes a dark-background QA sheet.
"""
import math
import os
import re
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ART_DIR = os.path.join(ROOT, "assets", "sprites")
HD_SRC = os.path.join(ROOT, "art_src", "hd_v0101")
BRAIN = r"C:\Users\Brian\.gemini\antigravity\brain\56634370-696a-4369-bcc8-bdff156d7ba8"

MASTER_MAP = {
    "stills_a.png": os.path.join(BRAIN, "stills_a_1795891613998.jpg"),
    "stills_b_and_crate.png": os.path.join(BRAIN, "stills_b_and_crate_1795891615152.jpg"),
    "cat_and_meat.png": os.path.join(BRAIN, "cat_and_meat_1795891623123.jpg"),
    "rig_gun_parts.png": os.path.join(BRAIN, "rig_gun_parts_1795891617999.jpg"),
    "rig_aux_parts.png": os.path.join(BRAIN, "rig_aux_parts_1795891621244.jpg"),
}


def stage_masters():
    os.makedirs(HD_SRC, exist_ok=True)
    for dst_name, src_path in MASTER_MAP.items():
        dst_path = os.path.join(HD_SRC, dst_name)
        if os.path.exists(src_path):
            Image.open(src_path).convert("RGB").save(dst_path, "PNG")


def dilate_rgb_edges(rgb_im, alpha_im, passes=5):
    """Spreads solid interior RGB colors outward into semi-transparent/transparent texels
    so bilinear filtering and sharpening never bleed white or black halos."""
    solid_mask = alpha_im.point(lambda a: 255 if a >= 150 else 0)
    cur_rgb = rgb_im.copy()
    cur_mask = solid_mask
    for _ in range(passes):
        # Blur RGB and mask slightly, unpremultiply where mask > 0, keep original solid pixels intact
        r, g, b = cur_rgb.split()
        pr = ImageChops.multiply(r, cur_mask).filter(ImageFilter.BoxBlur(1))
        pg = ImageChops.multiply(g, cur_mask).filter(ImageFilter.BoxBlur(1))
        pb = ImageChops.multiply(b, cur_mask).filter(ImageFilter.BoxBlur(1))
        pm = cur_mask.filter(ImageFilter.BoxBlur(1))
        pm_bytes = pm.tobytes()
        pr_b, pg_b, pb_b = pr.tobytes(), pg.tobytes(), pb.tobytes()
        nr = bytearray(len(pm_bytes))
        ng = bytearray(len(pm_bytes))
        nb = bytearray(len(pm_bytes))
        for i, m in enumerate(pm_bytes):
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


def matte_white_cell(rgb_img, box, interior_holes=False, hole_min_px=200):
    """Extracts a painted object on a white (#FFFFFF) cell with smooth anti-aliased alpha
    and white-fringe color decontamination using fast Pillow C primitives."""
    w, h = rgb_img.size
    x0, y0 = int(round(box[0] * w)), int(round(box[1] * h))
    x1, y1 = int(round(box[2] * w)), int(round(box[3] * h))
    cell = rgb_img.crop((x0, y0, x1, y1)).convert("RGB")
    cw, ch = cell.size

    r, g, b = cell.split()
    mx = ImageChops.lighter(ImageChops.lighter(r, g), b)
    mn = ImageChops.darker(ImageChops.darker(r, g), b)
    sat = ImageChops.subtract(mx, mn)

    # Create a binary paper map: white neutral paper = 255, ink/paint/sparks = 0
    mn_b = mn.tobytes()
    sat_b = sat.tobytes()
    mx_b = mx.tobytes()
    paper_bytes = bytearray(cw * ch)
    for i in range(cw * ch):
        if mn_b[i] > 235 and sat_b[i] < 18:
            paper_bytes[i] = 255
    paper_im = Image.frombytes("L", (cw, ch), bytes(paper_bytes))

    # Flood-fill exterior connected white paper from edges with marker value 128
    flood = paper_im.copy()
    for sx in range(0, cw, 4):
        if flood.getpixel((sx, 0)) == 255:
            ImageDraw.floodfill(flood, (sx, 0), 128)
        if flood.getpixel((sx, ch - 1)) == 255:
            ImageDraw.floodfill(flood, (sx, ch - 1), 128)
    for sy in range(0, ch, 4):
        if flood.getpixel((0, sy)) == 255:
            ImageDraw.floodfill(flood, (0, sy), 128)
        if flood.getpixel((cw - 1, sy)) == 255:
            ImageDraw.floodfill(flood, (cw - 1, sy), 128)

    if interior_holes:
        # Also clear enclosed white holes (e.g. inside trigger guard, handles, or between lightning arcs)
        fb = bytearray(flood.tobytes())
        visited = bytearray(cw * ch)
        for start in range(cw * ch):
            if fb[start] == 255 and not visited[start]:
                q = [start]
                visited[start] = 1
                comp = []
                while q:
                    cur = q.pop()
                    comp.append(cur)
                    cx_, cy_ = cur % cw, cur // cw
                    if cx_ > 0 and fb[cur - 1] == 255 and not visited[cur - 1]:
                        visited[cur - 1] = 1
                        q.append(cur - 1)
                    if cx_ + 1 < cw and fb[cur + 1] == 255 and not visited[cur + 1]:
                        visited[cur + 1] = 1
                        q.append(cur + 1)
                    if cy_ > 0 and fb[cur - cw] == 255 and not visited[cur - cw]:
                        visited[cur - cw] = 1
                        q.append(cur - cw)
                    if cy_ + 1 < ch and fb[cur + cw] == 255 and not visited[cur + cw]:
                        visited[cur + cw] = 1
                        q.append(cur + cw)
                if len(comp) >= hole_min_px:
                    for p_idx in comp:
                        fb[p_idx] = 128
        flood = Image.frombytes("L", (cw, ch), bytes(fb))

    bg_mask = flood.point(lambda v: 255 if v == 128 else 0)
    # 2px rim around bg_mask for smooth anti-aliased edge ramp + white unmixing
    bg_dilated = bg_mask.filter(ImageFilter.MaxFilter(5))
    bg_b = bg_mask.tobytes()
    rim_b = bg_dilated.tobytes()

    rb, gb, bb = bytearray(r.tobytes()), bytearray(g.tobytes()), bytearray(b.tobytes())
    ab = bytearray(cw * ch)

    for i in range(cw * ch):
        if bg_b[i] == 255:
            ab[i] = 0
        elif rim_b[i] == 255:
            # Smooth continuous alpha from ink darkness or saturation
            dist = max(255 - mx_b[i], int(sat_b[i] * 2.3))
            a_val = max(0, min(255, int((dist - 10) * 255 // 48)))
            ab[i] = a_val
            if 4 < a_val < 252:
                # Unmix white paper bleed: C_fg = (C_obs - (1-a)*255) / max(a, 0.22)
                af = a_val / 255.0
                denom = max(af, 0.24)
                w_sub = (1.0 - af) * 255.0
                rb[i] = max(0, min(255, int((rb[i] - w_sub) / denom + 0.5)))
                gb[i] = max(0, min(255, int((gb[i] - w_sub) / denom + 0.5)))
                bb[i] = max(0, min(255, int((bb[i] - w_sub) / denom + 0.5)))
        else:
            ab[i] = 255

    alpha_im = Image.frombytes("L", (cw, ch), bytes(ab))
    bbox = alpha_im.point(lambda a: 255 if a > 8 else 0).getbbox()
    if not bbox:
        raise RuntimeError(f"Empty crop in box {box}")

    pad = 2
    cx0, cy0 = max(0, bbox[0] - pad), max(0, bbox[1] - pad)
    cx1, cy1 = min(cw, bbox[2] + pad), min(ch, bbox[3] + pad)

    rgb_clean = Image.merge("RGB", (
        Image.frombytes("L", (cw, ch), bytes(rb)),
        Image.frombytes("L", (cw, ch), bytes(gb)),
        Image.frombytes("L", (cw, ch), bytes(bb)),
    )).crop((cx0, cy0, cx1, cy1))
    alpha_crop = alpha_im.crop((cx0, cy0, cx1, cy1))
    rgb_dil = dilate_rgb_edges(rgb_clean, alpha_crop, passes=4)
    rgb_dil.putalpha(alpha_crop)
    return rgb_dil


def smooth_resize(im, w, h, sharp=45):
    """Premultiplied Lanczos resize preserving smooth 8-bit anti-aliased alpha + RGB edge dilation."""
    w, h = max(1, int(round(w))), max(1, int(round(h)))
    im = im.convert("RGBA")
    r, g, b, a = im.split()
    pr = ImageChops.multiply(r, a).resize((w, h), Image.LANCZOS)
    pg = ImageChops.multiply(g, a).resize((w, h), Image.LANCZOS)
    pb = ImageChops.multiply(b, a).resize((w, h), Image.LANCZOS)
    pa = a.resize((w, h), Image.LANCZOS)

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
    rgb = dilate_rgb_edges(rgb, pa, passes=4)
    if sharp > 0:
        rgb = rgb.filter(ImageFilter.UnsharpMask(radius=0.75, percent=sharp, threshold=2))
        rgb = dilate_rgb_edges(rgb, pa, passes=2)
    rgb.putalpha(pa)
    return rgb


def fit_in_canvas(crop, cw, ch, pad_x=6, pad_top=6, pad_bot=6, align_bottom=True):
    avail_w = cw - pad_x * 2
    avail_h = ch - pad_top - pad_bot
    k = min(avail_w / float(crop.width), avail_h / float(crop.height))
    nw, nh = max(1, int(round(crop.width * k))), max(1, int(round(crop.height * k)))
    rs = smooth_resize(crop, nw, nh)
    canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    px = (cw - nw) // 2
    py = (ch - pad_bot - nh) if align_bottom else (pad_top + (avail_h - nh) // 2)
    canvas.alpha_composite(rs, (px, py))
    return canvas


def median_opaque_y(rgba_im, x_start, x_end):
    a = rgba_im.getchannel("A")
    ys = []
    for y in range(a.height):
        for x in range(max(0, x_start), min(a.width, x_end)):
            if a.getpixel((x, y)) > 64:
                ys.append(y)
    if not ys:
        return rgba_im.height // 2
    ys.sort()
    return ys[len(ys) // 2]


def build_stills_and_pickups():
    sa = Image.open(os.path.join(HD_SRC, "stills_a.png")).convert("RGB")
    sb = Image.open(os.path.join(HD_SRC, "stills_b_and_crate.png")).convert("RGB")
    cm = Image.open(os.path.join(HD_SRC, "cat_and_meat.png")).convert("RGB")

    still_specs = [
        ("still_lard", sa, (0.01, 0.01, 0.50, 0.49), True, 120),
        ("still_napalm", sa, (0.50, 0.01, 0.99, 0.49), True, 120),
        ("still_thermite", sa, (0.01, 0.49, 0.50, 0.99), False, 200),
        ("still_hooch", sa, (0.50, 0.49, 0.99, 0.99), True, 80),
        ("still_ion", sb, (0.01, 0.01, 0.50, 0.49), True, 30),
        ("still_rad", sb, (0.50, 0.01, 0.99, 0.49), True, 120),
        ("still_fryer", sb, (0.01, 0.49, 0.50, 0.99), True, 40),
    ]
    stills_dir = os.path.join(ART_DIR, "stills")
    os.makedirs(stills_dir, exist_ok=True)
    made = {}
    for sid, sheet, box, holes, hmin in still_specs:
        crop = matte_white_cell(sheet, box, interior_holes=holes, hole_min_px=hmin)
        im = fit_in_canvas(crop, 216, 240, pad_x=6, pad_top=6, pad_bot=6, align_bottom=True)
        im.save(os.path.join(stills_dir, f"{sid}.png"))
        made[sid] = im

    pickups_dir = os.path.join(ART_DIR, "pickups")
    os.makedirs(pickups_dir, exist_ok=True)
    crate_crop = matte_white_cell(sb, (0.50, 0.49, 0.99, 0.99), interior_holes=False)
    crate_im = fit_in_canvas(crate_crop, 96, 96, pad_x=4, pad_top=4, pad_bot=4, align_bottom=False)
    crate_im.save(os.path.join(pickups_dir, "crate.png"))
    made["pickup_crate"] = crate_im

    meat_boxes = [
        (0.01, 0.58, 0.33, 0.99),
        (0.33, 0.58, 0.66, 0.99),
        (0.66, 0.58, 0.99, 0.99),
    ]
    meat_sheet = Image.new("RGBA", (288, 96), (0, 0, 0, 0))
    for i, mbox in enumerate(meat_boxes):
        mc = matte_white_cell(cm, mbox, interior_holes=False)
        mf = fit_in_canvas(mc, 96, 96, pad_x=5, pad_top=5, pad_bot=5, align_bottom=False)
        meat_sheet.alpha_composite(mf, (i * 96, 0))
    meat_sheet.save(os.path.join(pickups_dir, "meat.png"))
    made["pickup_meat"] = meat_sheet

    cat0 = matte_white_cell(cm, (0.02, 0.01, 0.49, 0.59), interior_holes=False)
    cat1 = matte_white_cell(cm, (0.51, 0.01, 0.98, 0.59), interior_holes=False)
    target_h = 124
    k_cat = min(112.0 / cat0.width, float(target_h) / cat0.height, 112.0 / cat1.width, float(target_h) / cat1.height)
    cat_sheet = Image.new("RGBA", (232, 128), (0, 0, 0, 0))
    for idx, c_crop in enumerate([cat0, cat1]):
        cw, ch = int(round(c_crop.width * k_cat)), int(round(c_crop.height * k_cat))
        crs = smooth_resize(c_crop, cw, ch)
        px = idx * 116 + (116 - cw) // 2
        py = 128 - ch
        cat_sheet.alpha_composite(crs, (px, py))
    cat_sheet.save(os.path.join(ART_DIR, "env", "truck_cat.png"))
    made["truck_cat"] = cat_sheet

    return made


def build_rig_parts():
    gp = Image.open(os.path.join(HD_SRC, "rig_gun_parts.png")).convert("RGB")
    ap = Image.open(os.path.join(HD_SRC, "rig_aux_parts.png")).convert("RGB")
    rack_rgb = Image.open(os.path.join(ROOT, "art_src", "parts_v0963", "sheet_rack.png")).convert("RGB")

    rig_dir = os.path.join(ART_DIR, "rig")
    os.makedirs(rig_dir, exist_ok=True)
    rig_entries = {}
    made = {}

    def register(id_, im, origin, points, drawn=True):
        im.save(os.path.join(rig_dir, f"{id_}.png"))
        rig_entries[id_] = (im.size, 0.5, origin, points, drawn)
        made[id_] = im

    # 1. Five Nozzles (2x HD, scale 0.5): sleek barrel pipe (~22px tall at 2x so 32-38px shrouds wrap cleanly around it!)
    #    paired with proportional flared nozzle heads (~42-54px tall at 2x)
    pinhole_crop = matte_white_cell(gp, (0.01, 0.34, 0.35, 0.64), interior_holes=False)
    pk_pin = 162.0 / float(pinhole_crop.width)
    pin_h = max(24, int(round(pinhole_crop.height * pk_pin)))
    pin_rs = smooth_resize(pinhole_crop, 162, pin_h)
    # Extract sleek cylindrical barrel stem from pinhole (left 65% of pinhole_rs) to feed flared heads cleanly
    barrel_stem = pin_rs.crop((0, 0, 108, pin_rs.height))

    # Pinhole itself
    ph_hh = pin_h + 4 + (pin_h % 2)
    ph_c = Image.new("RGBA", (168, ph_hh), (0, 0, 0, 0))
    ph_c.alpha_composite(pin_rs, (0, (ph_hh - pin_h) // 2))
    ph_cy = median_opaque_y(ph_c, 8, 44)
    register("rig_nozzle_pinhole", ph_c, (130, ph_cy), {"tip": (162, ph_cy)})

    flared_specs = [
        # (kind, box, target_head_h, head_crop_x_frac, tip_x)
        ("bell", (0.01, 0.02, 0.33, 0.32), 44, 0.25, 154),
        ("fan", (0.34, 0.02, 0.66, 0.32), 46, 0.28, 154),
        ("shower", (0.66, 0.02, 0.99, 0.32), 40, 0.25, 156),
        ("blower", (0.35, 0.33, 0.66, 0.65), 54, 0.18, 160),
    ]
    for kind, box, head_h, x_frac, tip_x in flared_specs:
        full_crop = matte_white_cell(gp, box, interior_holes=False)
        # Keep collar + flared head from x_frac rightward so head stays compact & proportional
        head_only = full_crop.crop((int(round(full_crop.width * x_frac)), 0, full_crop.width, full_crop.height))
        hk = head_h / float(head_only.height)
        hw = max(36, int(round(head_only.width * hk)))
        hrs = smooth_resize(head_only, hw, head_h)
        hh = max(head_h, barrel_stem.height) + 4
        hh += hh % 2
        cw = tip_x + 6
        c = Image.new("RGBA", (cw, hh), (0, 0, 0, 0))
        cy = hh // 2
        stem_cy = median_opaque_y(barrel_stem, 8, 44)
        head_neck_cy = median_opaque_y(hrs, 2, min(18, hw // 3))
        c.alpha_composite(barrel_stem, (0, cy - stem_cy))
        head_x = (tip_x + 2) - hw
        c.alpha_composite(hrs, (head_x, cy - head_neck_cy))
        register(f"rig_nozzle_{kind}", c, (130, cy), {"tip": (tip_x, cy)})

    # 2. Gun Body / Trigger Grip
    body_crop = matte_white_cell(gp, (0.66, 0.33, 0.99, 0.66), interior_holes=True)
    bk = 54.0 / float(body_crop.height)
    bw = int(round(body_crop.width * bk))
    brs = smooth_resize(body_crop, bw, 54)
    bc = Image.new("RGBA", (bw + 2, 66), (0, 0, 0, 0))
    bc.alpha_composite(brs, (0, 8))
    register("rig_body", bc, (18, 22), {"hose_in": (int(round(bw * 0.62)), 60)})

    # 3. Three Pilot Igniters
    ign_specs = [
        ("spark", (0.01, 0.68, 0.34, 0.98)),
        ("flare", (0.34, 0.68, 0.66, 0.98)),
        ("arc", (0.66, 0.68, 0.99, 0.98)),
    ]
    for kind, box in ign_specs:
        crop = matte_white_cell(gp, box, interior_holes=True)
        ik = 176.0 / float(crop.width)
        ih = max(16, int(round(crop.height * ik)))
        irs = smooth_resize(crop, 176, ih)
        rod_local_y = median_opaque_y(irs, 0, 60)
        paste_y = max(2, 34 - rod_local_y)
        ch = max(52, paste_y + ih + 2)
        ch += ch % 2
        ic = Image.new("RGBA", (190, ch), (0, 0, 0, 0))
        ic.alpha_composite(irs, (4, paste_y))
        register(f"rig_igniter_{kind}", ic, (-32, 18), {"pilot": (174, 26)})

    # 4. Three Pumps (hand, bilge, turbo)
    pump_specs = [
        ("hand", (0.01, 0.01, 0.35, 0.30), True),
        ("bilge", (0.36, 0.01, 0.69, 0.30), False),
        ("turbo", (0.70, 0.01, 0.99, 0.30), False),
    ]
    for kind, box, holes in pump_specs:
        crop = matte_white_cell(ap, box, interior_holes=holes)
        pk = min(48.0 / float(crop.width), 38.0 / float(crop.height))
        pw, ph = int(round(crop.width * pk)), int(round(crop.height * pk))
        prs = smooth_resize(crop, pw, ph)
        ch = max(42, ph + 6)
        pc = Image.new("RGBA", (52, ch), (0, 0, 0, 0))
        pc.alpha_composite(prs, ((52 - pw) // 2, (ch - ph) // 2))
        register(f"rig_pump_{kind}", pc, (-18, 6), {"hose_in": (12, ch - 12)})

    # 5. Three Barrel Shrouds (tape, radiator, cryo)
    shroud_specs = [
        ("tape", (0.01, 0.29, 0.34, 0.52)),
        ("radiator", (0.35, 0.28, 0.67, 0.52)),
        ("cryo", (0.68, 0.29, 0.99, 0.52)),
    ]
    for kind, box in shroud_specs:
        crop = matte_white_cell(ap, box, interior_holes=False)
        sk = 52.0 / float(crop.width)
        sh = int(round(crop.height * sk))
        srs = smooth_resize(crop, 52, sh)
        hh = sh + 4 + (sh % 2)
        sc = Image.new("RGBA", (56, hh), (0, 0, 0, 0))
        sc.alpha_composite(srs, (2, (hh - sh) // 2))
        register(f"rig_shroud_{kind}", sc, (-114, hh // 2), {})

    # 6. Three Fuel Filters (sock, charcoal, centrifuge)
    filter_specs = [
        ("sock", (0.04, 0.52, 0.32, 0.98)),
        ("charcoal", (0.37, 0.52, 0.65, 0.98)),
        ("centrifuge", (0.69, 0.52, 0.97, 0.98)),
    ]
    for kind, box in filter_specs:
        crop = matte_white_cell(ap, box, interior_holes=False)
        fk = min(30.0 / float(crop.width), 46.0 / float(crop.height))
        fw, fh = int(round(crop.width * fk)), int(round(crop.height * fk))
        frs = smooth_resize(crop, fw, fh)
        fc = Image.new("RGBA", (32, 48), (0, 0, 0, 0))
        fc.alpha_composite(frs, ((32 - fw) // 2, 48 - fh))
        register(f"rig_filter_{kind}", fc, (2, 46), {"out": (30, 18)})
        # Also use the 3 crisp canisters for Loadout preview rack_tank_a/b/c!
        tk_k = 128.0 / float(crop.height)
        tk_w = int(round(crop.width * tk_k))
        tk_rs = smooth_resize(crop, tk_w, 128)
        slot_letter = {"centrifuge": "a", "charcoal": "b", "sock": "c"}[kind]
        register(f"rack_tank_{slot_letter}", tk_rs, (0, 128), {})
        if slot_letter == "a":
            register("rig_tank", tk_rs, (tk_w // 2, 126), {"valve": (tk_w // 2 + 8, 16)})

    # 7. Loadout Preview Rack Frames (1..4) at 2x HD with smooth alpha
    frame_boxes = {
        1: (20 / 1254.0, 355 / 1254.0, 209 / 1254.0, 548 / 1254.0),
        2: (232 / 1254.0, 376 / 1254.0, 488 / 1254.0, 527 / 1254.0),
        3: (523 / 1254.0, 385 / 1254.0, 840 / 1254.0, 519 / 1254.0),
        4: (873 / 1254.0, 400 / 1254.0, 1230 / 1254.0, 501 / 1254.0),
    }
    for n, fbox in frame_boxes.items():
        fcrop = matte_white_cell(rack_rgb, fbox, interior_holes=True)
        tw = (34 + 22 * (n - 1) + 6) * 2
        th = int(round(fcrop.height * (tw / float(fcrop.width))))
        frs = smooth_resize(fcrop, tw, th)
        register(f"rack_frame_{n}", frs, (0, frs.height), {})
        bay_pts = {f"bay_{i}": (tw - 40 - 68 * i, frs.height - 2) for i in range(n)}
        bay_pts["filter"] = (tw - 34, frs.height - 2)
        register(f"rig_chassis_{n}", frs, (tw - 40, frs.height - 2), bay_pts)

    rig_gd_path = os.path.join(ROOT, "data", "rig_art.gd")
    txt = open(rig_gd_path, encoding="utf-8").read()
    for id_, (sz, sc, orig, pts, drawn) in rig_entries.items():
        pts_str = ", ".join(f'"{pk}": Vector2({pv[0]}, {pv[1]})' for pk, pv in pts.items())
        drawn_str = ', "drawn": true' if drawn else ""
        line = (
            f'\t"{id_}": {{"path": "res://assets/sprites/rig/{id_}.png", '
            f'"size": Vector2({sz[0]}, {sz[1]}), "scale": {sc}, '
            f'"origin": Vector2({orig[0]}, {orig[1]}), "points": {{{pts_str}}}{drawn_str}}},'
        )
        pat = re.compile(rf'^\t"{re.escape(id_)}": \{{.*$', re.M)
        if pat.search(txt):
            txt = pat.sub(lambda _m, ln=line: ln, txt)
        else:
            idx = txt.rindex("}")
            txt = txt[:idx] + line + "\n" + txt[idx:]
    open(rig_gd_path, "w", encoding="utf-8").write(txt)
    return made


def cut_backdrop_pillow(path, tol=40):
    """Pillow C-accelerated backdrop floodfill + smooth 2px border ramp for pig_v0961 paintings."""
    src = Image.open(path)
    if src.mode == "RGBA":
        a_ch = src.getchannel("A")
        # Already transparent (e.g. truck_clear.png)
        lo, _ = a_ch.getextrema()
        if lo < 8:
            return src.copy()
    im = src.convert("RGB")
    w, h = im.size
    # Sample top-left corner median backdrop color
    c_px = list(im.crop((0, 0, 12, 12)).getdata())
    bg_r = sorted(p[0] for p in c_px)[len(c_px) // 2]
    bg_g = sorted(p[1] for p in c_px)[len(c_px) // 2]
    bg_b = sorted(p[2] for p in c_px)[len(c_px) // 2]

    rb, gb, bb = im.split()
    r_bytes, g_bytes, b_bytes = rb.tobytes(), gb.tobytes(), bb.tobytes()
    near = bytearray(w * h)
    dist_arr = bytearray(w * h)
    for i in range(w * h):
        d = abs(r_bytes[i] - bg_r) + abs(g_bytes[i] - bg_g) + abs(b_bytes[i] - bg_b)
        dist_arr[i] = min(255, d)
        if d < tol:
            near[i] = 255
    near_im = Image.frombytes("L", (w, h), bytes(near))
    for sx in range(0, w, 4):
        if near_im.getpixel((sx, 0)) == 255:
            ImageDraw.floodfill(near_im, (sx, 0), 128)
        if near_im.getpixel((sx, h - 1)) == 255:
            ImageDraw.floodfill(near_im, (sx, h - 1), 128)
    for sy in range(0, h, 4):
        if near_im.getpixel((0, sy)) == 255:
            ImageDraw.floodfill(near_im, (0, sy), 128)
        if near_im.getpixel((w - 1, sy)) == 255:
            ImageDraw.floodfill(near_im, (w - 1, sy), 128)

    bg_mask = near_im.point(lambda v: 255 if v == 128 else 0)
    rim_mask = bg_mask.filter(ImageFilter.MaxFilter(5))
    bg_mask_b = bg_mask.tobytes()
    rim_b = rim_mask.tobytes()

    nr, ng, nb = bytearray(r_bytes), bytearray(g_bytes), bytearray(b_bytes)
    na = bytearray(w * h)
    t_lo = int(tol * 0.55)
    t_span = max(1, int(tol * 0.95))
    for i in range(w * h):
        if bg_mask_b[i] == 255:
            na[i] = 0
        elif rim_b[i] == 255:
            av = max(0, min(255, (dist_arr[i] - t_lo) * 255 // t_span))
            na[i] = av
            if 6 < av < 250:
                af = av / 255.0
                den = max(af, 0.25)
                nr[i] = max(0, min(255, int((nr[i] - (1.0 - af) * bg_r) / den + 0.5)))
                ng[i] = max(0, min(255, int((ng[i] - (1.0 - af) * bg_g) / den + 0.5)))
                nb[i] = max(0, min(255, int((nb[i] - (1.0 - af) * bg_b) / den + 0.5)))
        else:
            na[i] = 255
    alpha_im = Image.frombytes("L", (w, h), bytes(na))
    rgb_im = Image.merge("RGB", (
        Image.frombytes("L", (w, h), bytes(nr)),
        Image.frombytes("L", (w, h), bytes(ng)),
        Image.frombytes("L", (w, h), bytes(nb)),
    ))
    rgb_im = dilate_rgb_edges(rgb_im, alpha_im, passes=3)
    rgb_im.putalpha(alpha_im)
    return rgb_im


def drop_ground_shadow_pillow(rgba_im, y_from, x_keep=None):
    w, h = rgba_im.size
    r, g, b, a = rgba_im.split()
    rb, gb, bb, ab = r.tobytes(), g.tobytes(), b.tobytes(), bytearray(a.tobytes())
    x0 = x_keep[0] if x_keep else 0
    x1 = x_keep[1] if x_keep else w
    for y in range(y_from, h):
        row = y * w
        for x in range(w):
            i = row + x
            if x < x0 or x >= x1:
                ab[i] = 0
            elif max(rb[i], gb[i], bb[i]) < 78 and gb[i] >= rb[i] - 5:
                ab[i] = 0
    out = rgba_im.copy()
    out.putalpha(Image.frombytes("L", (w, h), bytes(ab)))
    return out


def place_anchor(frame, part, src_xy, anchor_src, anchor_frame, k):
    x = anchor_frame[0] + (src_xy[0] - anchor_src[0]) * k
    y = anchor_frame[1] + (src_xy[1] - anchor_src[1]) * k
    frame.alpha_composite(part, (int(round(x)), int(round(y))))


def upgrade_pig_truck_and_roof_tanks():
    SS = 2
    PIG_H = 133.0
    TOP, FEET_Y = 62, 955
    K = PIG_H * SS / float(FEET_Y - TOP)
    FEET = (470, FEET_Y)
    FRAME = (256 * SS, 144 * SS)
    ORIGIN = (128 * SS, 141 * SS)
    EYE = (603, 131, 8)
    GRIP = (608, 408)
    SHOULDER = (665, 405)
    FIST = (822, 366)
    ARM_POLY = [(652, 374), (668, 410), (688, 450), (702, 480), (712, 494), (760, 502), (912, 442), (912, 278), (700, 330), (672, 352)]
    HAND_BOX = (566, 372, 652, 440)
    SHADOW_Y = 925
    FEET_X = (398, 548)
    DEAD_BOX = (80, 90, 960, 512)
    DEAD_SHADOW_Y = 425

    TRUCK_SHOWN = 0.40
    TK = TRUCK_SHOWN * SS
    TRUCK_BOX = (18, 250, 1416, 1028)
    ROOF_LINE = 446
    PIG_SPOT = (1150, 432)
    RAIL_BOX = (984, 336, 1302, 474)
    EXHAUST = (1393, 462)
    TAIL = (1404, 900)
    FRONT = (24, 1000)
    CAT_SILL = (832, 769)

    src_dir = os.path.join(ROOT, "art_src", "pig_v0961")
    hold = drop_ground_shadow_pillow(cut_backdrop_pillow(os.path.join(src_dir, "pig_hold.png")), SHADOW_Y, FEET_X)
    hw, hh = hold.size

    arm_poly_im = Image.new("L", (hw, hh), 0)
    ImageDraw.Draw(arm_poly_im).polygon(ARM_POLY, fill=255)
    hold_a = hold.getchannel("A")
    arm_mask = ImageChops.darker(arm_poly_im, hold_a)

    # Body without far arm + darkened seam
    inv_arm = ImageChops.invert(arm_poly_im)
    body_a = ImageChops.darker(hold_a, inv_arm)
    seam_mask = ImageChops.subtract(arm_poly_im.filter(ImageFilter.MaxFilter(5)), arm_poly_im)
    darkened_hold = hold.convert("RGB").point(lambda v: int(v * 0.45))
    body_rgb = Image.composite(darkened_hold, hold.convert("RGB"), seam_mask)
    body_im_src = body_rgb.copy()
    body_im_src.putalpha(body_a)

    idle_im = Image.new("RGBA", FRAME, (0, 0, 0, 0))
    place_anchor(idle_im, smooth_resize(body_im_src, hw * K, hh * K, sharp=40), (0, 0), FEET, ORIGIN, K)

    blink_src = body_im_src.copy()
    ex, ey, er = EYE
    ImageDraw.Draw(blink_src).ellipse([ex - er, ey - er, ex + er, ey + er], fill=(58, 36, 38, 255))
    blink_im = Image.new("RGBA", FRAME, (0, 0, 0, 0))
    place_anchor(blink_im, smooth_resize(blink_src, hw * K, hh * K, sharp=40), (0, 0), FEET, ORIGIN, K)

    ir, ig, ib, ia = idle_im.split()
    hurt_im = Image.merge("RGBA", (
        ir.point(lambda v: min(255, int(v * 1.35 + 75))),
        ig.point(lambda v: int(v * 0.45)),
        ib.point(lambda v: int(v * 0.40)),
        ia,
    ))

    dead_full = drop_ground_shadow_pillow(cut_backdrop_pillow(os.path.join(src_dir, "pig_dead.png")), DEAD_SHADOW_Y)
    dx0, dy0, dx1, dy1 = DEAD_BOX
    dcrop = dead_full.crop((dx0, dy0, dx1, dy1))
    kd = K * 0.68
    dead_im = Image.new("RGBA", FRAME, (0, 0, 0, 0))
    place_anchor(dead_im, smooth_resize(dcrop, dcrop.width * kd, dcrop.height * kd, sharp=40), (dx0, dy0), ((dx0 + dx1) // 2, DEAD_SHADOW_Y), ORIGIN, kd)

    stand_full = drop_ground_shadow_pillow(cut_backdrop_pillow(os.path.join(src_dir, "pig_stand.png")), SHADOW_Y, FEET_X)
    stand_im = Image.new("RGBA", FRAME, (0, 0, 0, 0))
    place_anchor(stand_im, smooth_resize(stand_full, stand_full.width * K, stand_full.height * K, sharp=40), (0, 0), FEET, ORIGIN, K)

    sheet = Image.new("RGBA", (FRAME[0] * 5, FRAME[1]), (0, 0, 0, 0))
    for i, fr in enumerate([idle_im, blink_im, hurt_im, dead_im, stand_im]):
        sheet.paste(fr, (i * FRAME[0], 0))
    sheet.save(os.path.join(ART_DIR, "player", "pigman_body.png"))

    # Forearm at SS=2
    abbox = arm_mask.point(lambda v: 255 if v > 8 else 0).getbbox()
    ax0, ay0 = max(0, abbox[0] - 4), max(0, abbox[1] - 4)
    ax1, ay1 = min(hw, abbox[2] + 4), min(hh, abbox[3] + 4)
    arm_src = hold.convert("RGB").crop((ax0, ay0, ax1, ay1))
    arm_src.putalpha(arm_mask.crop((ax0, ay0, ax1, ay1)))
    forearm_im = smooth_resize(arm_src, arm_src.width * K, arm_src.height * K, sharp=40)
    forearm_im.save(os.path.join(ART_DIR, "player", "pigman_forearm.png"))

    # Chest fist (hands) at SS=2
    hx0, hy0, hx1, hy1 = HAND_BOX
    hcrop = hold.crop((hx0, hy0, hx1, hy1))
    hr, hg, hb, ha = hcrop.split()
    hrb, hgb, hbb, hab = hr.tobytes(), hg.tobytes(), hb.tobytes(), bytearray(ha.tobytes())
    hcw, hch = hcrop.size
    for i in range(hcw * hch):
        if hrb[i] > 135 and hgb[i] > 115 and (hrb[i] - hbb[i]) > 30 and (hrb[i] - hgb[i]) < 35:
            hab[i] = 0
    # Keep only component containing GRIP
    fg_im = Image.frombytes("L", (hcw, hch), bytes(255 if v > 8 else 0 for v in hab))
    gx, gy = GRIP[0] - hx0, GRIP[1] - hy0
    ImageDraw.floodfill(fg_im, (gx, gy), 128)
    fg_b = fg_im.tobytes()
    for i in range(hcw * hch):
        if fg_b[i] != 128:
            hab[i] = 0
    hcrop.putalpha(Image.frombytes("L", (hcw, hch), bytes(hab)))
    hands_im = smooth_resize(hcrop, hcw * K, hch * K, sharp=40)
    hands_im.save(os.path.join(ART_DIR, "player", "pigman_hands.png"))

    # Meat truck & rail at SS=2
    t_raw = cut_backdrop_pillow(os.path.join(src_dir, "truck_clear.png"))
    tw_full, th_full = t_raw.size
    tr_r, tr_g, tr_b, tr_a = t_raw.split()
    tr_rb, tr_gb, tr_bb, tr_ab = tr_r.tobytes(), tr_g.tobytes(), tr_b.tobytes(), bytearray(tr_a.tobytes())
    for y in range(ROOF_LINE):
        row = y * tw_full
        for x in range(1280, tw_full):
            tr_ab[row + x] = 0
    for y in range(960, th_full):
        row = y * tw_full
        for x in range(tw_full):
            if y >= 998 or (495 <= x < 965):
                i = row + x
                if max(tr_rb[i], tr_gb[i], tr_bb[i]) < 62 and abs(tr_rb[i] - tr_bb[i]) < 22:
                    tr_ab[i] = 0
    t_raw.putalpha(Image.frombytes("L", (tw_full, th_full), bytes(tr_ab)))

    tx0, ty0, tx1, ty1 = TRUCK_BOX
    tcrop = t_raw.crop((tx0, ty0, tx1, ty1))
    truck_im = smooth_resize(tcrop, tcrop.width * TK, tcrop.height * TK, sharp=36)
    truck_im.save(os.path.join(ART_DIR, "env", "meat_truck.png"))

    rx0, ry0, rx1, ry1 = RAIL_BOX
    rcrop = t_raw.crop((rx0, ry0, rx1, ry1))
    rail_im = smooth_resize(rcrop, rcrop.width * TK, rcrop.height * TK, sharp=36)
    rail_im.save(os.path.join(ART_DIR, "env", "meat_truck_rail.png"))

    # Food truck icon (1200x300, 2 frames of 600x300 @ scale 0.5)
    ft_fk = min(560.0 / truck_im.width, 288.0 / truck_im.height)
    ft_w, ft_h = int(round(truck_im.width * ft_fk)), int(round(truck_im.height * ft_fk))
    ft_rs = smooth_resize(truck_im, ft_w, ft_h, sharp=35)
    ft_sheet = Image.new("RGBA", (1200, 300), (0, 0, 0, 0))
    ft_sheet.alpha_composite(ft_rs, ((600 - ft_w) // 2, 296 - ft_h))
    ft_sheet.alpha_composite(ft_rs, (600 + (600 - ft_w) // 2, 294 - ft_h))
    ft_sheet.save(os.path.join(ART_DIR, "env", "food_truck.png"))

    # Roof tanks & caps at SS=2
    tanks_src_dir = os.path.join(ROOT, "art_src", "tanks_v0962")
    TANKS = {
        "fuel_fryer": ("01_deep_fry_drum.png", 97, 199),
        "fuel_napalm": ("02_bog_gas_fermenter.png", 113, 215),
        "fuel_lard": ("03_tallow_drums.png", 112, 226),
        "fuel_thermite": ("04_crucible_furnace.png", 108, 234),
        "fuel_ion": ("05_capacitor_stack.png", 103, 205),
        "fuel_hooch": ("06_copper_moonshine_still.png", 88, 213),
        "fuel_rad": ("07_glow_vat.png", 105, 225),
    }
    roof_updates = {}
    for fuel, (fname, x0, x1) in TANKS.items():
        tsrc = Image.open(os.path.join(tanks_src_dir, fname)).convert("RGBA")
        short = fuel.replace("fuel_", "")
        tc = tsrc.crop((x0, 0, x1, tsrc.height))
        cc = tsrc.crop((0, 0, x0, tsrc.height))
        tank_im = smooth_resize(tc, tc.width * TK, tc.height * TK, sharp=36)
        cap_im = smooth_resize(cc, cc.width * TK, cc.height * TK, sharp=36)
        tank_im.save(os.path.join(ART_DIR, "rig", f"roof_tank_{short}.png"))
        cap_im.save(os.path.join(ART_DIR, "rig", f"roof_cap_{short}.png"))
        ta_ch = tank_im.getchannel("A")
        cx = tank_im.width // 2
        top = 0
        for yy in range(tank_im.height):
            if ta_ch.getpixel((cx, yy)) > 60:
                top = yy
                break
        roof_updates[f"roof_tank_{short}"] = (tank_im.size, 0.5, (0, 0), {"valve": (cx, top + 12)})
        roof_updates[f"roof_cap_{short}"] = (cap_im.size, 0.5, (0, 0), {})

    return {
        "player_body": {
            "size": FRAME[0] * 5, "h": FRAME[1], "scale": 0.5, "origin": ORIGIN,
            "shoulder": (ORIGIN[0] + (GRIP[0] - FEET[0]) * K, ORIGIN[1] + (GRIP[1] - FEET[1]) * K),
            "arm_shoulder": (ORIGIN[0] + (SHOULDER[0] - FEET[0]) * K, ORIGIN[1] + (SHOULDER[1] - FEET[1]) * K),
            "fist": (ORIGIN[0] + (FIST[0] - FEET[0]) * K, ORIGIN[1] + (FIST[1] - FEET[1]) * K),
        },
        "player_hands": {
            "size": hands_im.size, "scale": 0.5,
            "origin": ((GRIP[0] - hx0) * K, (GRIP[1] - hy0) * K),
        },
        "player_forearm": {
            "size": forearm_im.size, "scale": 0.5,
            "origin": ((SHOULDER[0] - ax0) * K, (SHOULDER[1] - ay0) * K),
            "fist": ((FIST[0] - ax0) * K, (FIST[1] - ay0) * K),
        },
        "meat_truck": {
            "size": truck_im.size, "scale": 0.5,
            "origin": ((PIG_SPOT[0] - tx0) * TK, (PIG_SPOT[1] - ty0) * TK),
            "exhaust": ((EXHAUST[0] - tx0) * TK, (EXHAUST[1] - ty0) * TK),
            "tail": ((TAIL[0] - tx0) * TK, (TAIL[1] - ty0) * TK),
            "front": ((FRONT[0] - tx0) * TK, (FRONT[1] - ty0) * TK),
            "roof": ((PIG_SPOT[0] - tx0) * TK, (PIG_SPOT[1] - ty0) * TK),
            "sill": ((CAT_SILL[0] - tx0) * TK, (CAT_SILL[1] - ty0) * TK),
        },
        "meat_truck_rail": {
            "size": rail_im.size, "scale": 0.5,
            "origin": ((PIG_SPOT[0] - rx0) * TK, (PIG_SPOT[1] - ry0) * TK),
        },
        "roof": roof_updates,
    }


def patch_art_manifest(meta):
    manifest_path = os.path.join(ROOT, "data", "art_manifest.gd")
    s = open(manifest_path, encoding="utf-8").read()

    pb = meta["player_body"]
    pb_block = (
        '\t"player_body": {\n'
        f'\t\t"path": "res://assets/sprites/player/pigman_body.png", "size": Vector2({pb["size"]}, {pb["h"]}),\n'
        '\t\t"hframes": 5, "vframes": 1, "scale": 0.5,\n'
        f'\t\t"origin": Vector2({pb["origin"][0]}, {pb["origin"][1]}),\n'
        '\t\t"anims": {\n'
        '\t\t\t"idle": {"frames": [0, 0, 0, 0, 0, 0, 0, 1], "fps": 5.0, "loop": true},\n'
        '\t\t\t"hurt": {"frames": [2], "fps": 1.0, "loop": false},\n'
        '\t\t\t"dead": {"frames": [3], "fps": 1.0, "loop": false},\n'
        '\t\t\t"stand": {"frames": [4], "fps": 1.0, "loop": false},\n'
        '\t\t},\n'
        f'\t\t"points": {{"shoulder": Vector2({pb["shoulder"][0]:.1f}, {pb["shoulder"][1]:.1f}), '
        f'"arm_shoulder": Vector2({pb["arm_shoulder"][0]:.1f}, {pb["arm_shoulder"][1]:.1f}), '
        f'"fist": Vector2({pb["fist"][0]:.1f}, {pb["fist"][1]:.1f})}},\n'
        '\t},'
    )
    s = re.sub(r'\t"player_body": \{.*?\n\t\},', pb_block, s, flags=re.S)

    ph = meta["player_hands"]
    s = re.sub(
        r'\t"player_hands": \{.*?\},',
        f'\t"player_hands": {{"path": "res://assets/sprites/player/pigman_hands.png", "size": Vector2({ph["size"][0]}, {ph["size"][1]}), "scale": 0.5, "origin": Vector2({ph["origin"][0]:.1f}, {ph["origin"][1]:.1f})}},',
        s,
    )

    pf = meta["player_forearm"]
    s = re.sub(
        r'\t"player_forearm": \{.*?\}\},',
        f'\t"player_forearm": {{"path": "res://assets/sprites/player/pigman_forearm.png", "size": Vector2({pf["size"][0]}, {pf["size"][1]}), "scale": 0.5, "origin": Vector2({pf["origin"][0]:.1f}, {pf["origin"][1]:.1f}),\n\t\t"points": {{"fist": Vector2({pf["fist"][0]:.1f}, {pf["fist"][1]:.1f})}}}},',
        s,
        flags=re.S,
    )

    for rid, (rsz, rsc, rorig, rpts) in meta["roof"].items():
        if rpts:
            v = rpts["valve"]
            line = f'\t"{rid}": {{"path": "res://assets/sprites/rig/{rid}.png", "size": Vector2({rsz[0]}, {rsz[1]}), "scale": {rsc}, "origin": Vector2(0, 0), "points": {{"valve": Vector2({v[0]}, {v[1]})}}}},'
        else:
            line = f'\t"{rid}": {{"path": "res://assets/sprites/rig/{rid}.png", "size": Vector2({rsz[0]}, {rsz[1]}), "scale": {rsc}, "origin": Vector2(0, 0)}},'
        s = re.sub(rf'^\t"{re.escape(rid)}": \{{.*$', line, s, flags=re.M)

    for fuel in ["lard", "napalm", "thermite", "ion", "hooch", "rad", "fryer"]:
        sid = f"still_{fuel}"
        line = f'\t"{sid}": {{"path": "res://assets/sprites/stills/{sid}.png", "size": Vector2(216, 240), "scale": 0.3333, "origin": Vector2(108, 234)}},'
        s = re.sub(rf'^\t"{re.escape(sid)}":\s*\{{.*$', line, s, flags=re.M)

    meat_block = (
        '\t"pickup_meat": {\n'
        '\t\t"path": "res://assets/sprites/pickups/meat.png", "size": Vector2(288, 96),\n'
        '\t\t"hframes": 3, "vframes": 1, "scale": 0.5, "origin": Vector2(48, 48),\n'
        '\t},'
    )
    s = re.sub(r'\t"pickup_meat": \{.*?\n\t\},', meat_block, s, flags=re.S)
    s = re.sub(
        r'^\t"pickup_crate": \{.*$',
        '\t"pickup_crate": {"path": "res://assets/sprites/pickups/crate.png", "size": Vector2(96, 96), "scale": 0.5, "origin": Vector2(48, 48)},',
        s,
        flags=re.M,
    )

    mt = meta["meat_truck"]
    mt_block = (
        f'\t"meat_truck": {{"path": "res://assets/sprites/env/meat_truck.png", "size": Vector2({mt["size"][0]}, {mt["size"][1]}), "scale": 0.5, "origin": Vector2({mt["origin"][0]:.1f}, {mt["origin"][1]:.1f}),\n'
        f'\t\t"points": {{"exhaust": Vector2({mt["exhaust"][0]:.1f}, {mt["exhaust"][1]:.1f}), "tail": Vector2({mt["tail"][0]:.1f}, {mt["tail"][1]:.1f}), "front": Vector2({mt["front"][0]:.1f}, {mt["front"][1]:.1f}), "roof": Vector2({mt["roof"][0]:.1f}, {mt["roof"][1]:.1f}), "sill": Vector2({mt["sill"][0]:.1f}, {mt["sill"][1]:.1f})}}}},'
    )
    s = re.sub(r'\t"meat_truck": \{.*?\}\},', mt_block, s, flags=re.S)

    mr = meta["meat_truck_rail"]
    s = re.sub(
        r'^\t"meat_truck_rail": \{.*$',
        f'\t"meat_truck_rail": {{"path": "res://assets/sprites/env/meat_truck_rail.png", "size": Vector2({mr["size"][0]}, {mr["size"][1]}), "scale": 0.5, "origin": Vector2({mr["origin"][0]:.1f}, {mr["origin"][1]:.1f})}},',
        s,
        flags=re.M,
    )
    s = re.sub(
        r'^\t"truck_cat": \{.*$',
        '\t"truck_cat": {"path": "res://assets/sprites/env/truck_cat.png", "size": Vector2(232, 128), "hframes": 2, "vframes": 1, "scale": 0.5, "origin": Vector2(58, 128)},',
        s,
        flags=re.M,
    )
    ft_block = (
        '\t"food_truck": {\n'
        '\t\t"path": "res://assets/sprites/env/food_truck.png", "size": Vector2(1200, 300),\n'
        '\t\t"hframes": 2, "vframes": 1, "scale": 0.5, "origin": Vector2(300, 294),\n'
        '\t\t"anims": {"drive": {"frames": [0, 1], "fps": 10.0, "loop": true}},\n'
        '\t},'
    )
    s = re.sub(r'\t"food_truck": \{.*?\n\t\},', ft_block, s, flags=re.S)

    open(manifest_path, "w", encoding="utf-8").write(s)


def write_qa_sheet(stills_made, rig_made):
    qa = Image.new("RGBA", (1520, 1080), (22, 18, 24, 255))
    d = ImageDraw.Draw(qa)

    fuels = ["lard", "napalm", "thermite", "ion", "hooch", "rad", "fryer"]
    for idx, f in enumerate(fuels):
        im = stills_made[f"still_{f}"]
        x, y = 16 + idx * 214, 16
        d.rectangle([x, y, x + 206, y + 262], fill=(36, 30, 40, 255), outline=(85, 72, 92, 255))
        rs = smooth_resize(im, 192, 214, sharp=0)
        qa.alpha_composite(rs, (x + 7, y + 8))
        d.text((x + 8, y + 240), f"still_{f} (216x240)", fill=(235, 225, 205, 255))

    cat = stills_made["truck_cat"]
    d.rectangle([16, 295, 270, 460], fill=(36, 30, 40, 255), outline=(85, 72, 92, 255))
    qa.alpha_composite(cat, (27, 305))
    d.text((24, 440), "truck_cat 2x HD (232x128)", fill=(235, 225, 205, 255))

    meat = stills_made["pickup_meat"]
    d.rectangle([286, 295, 600, 460], fill=(36, 30, 40, 255), outline=(85, 72, 92, 255))
    qa.alpha_composite(meat, (299, 320))
    d.text((296, 440), "pickup_meat 2x HD (288x96)", fill=(235, 225, 205, 255))

    crate = stills_made["pickup_crate"]
    d.rectangle([616, 295, 750, 460], fill=(36, 30, 40, 255), outline=(85, 72, 92, 255))
    qa.alpha_composite(crate, (635, 320))
    d.text((624, 440), "pickup_crate (96x96)", fill=(235, 225, 205, 255))

    ft = Image.open(os.path.join(ART_DIR, "env", "food_truck.png")).convert("RGBA").crop((0, 0, 600, 300))
    ft_small = smooth_resize(ft, 300, 150, sharp=0)
    d.rectangle([766, 295, 1100, 460], fill=(36, 30, 40, 255), outline=(85, 72, 92, 255))
    qa.alpha_composite(ft_small, (783, 298))
    d.text((776, 440), "food_truck 2x HD", fill=(235, 225, 205, 255))

    rig_keys = [
        "rig_body", "rig_nozzle_bell", "rig_nozzle_fan", "rig_nozzle_shower", "rig_nozzle_pinhole", "rig_nozzle_blower",
        "rig_igniter_spark", "rig_igniter_flare", "rig_igniter_arc",
        "rig_pump_hand", "rig_pump_bilge", "rig_pump_turbo",
        "rig_shroud_tape", "rig_shroud_radiator", "rig_shroud_cryo",
        "rig_filter_sock", "rig_filter_charcoal", "rig_filter_centrifuge",
    ]
    for idx, rk in enumerate(rig_keys):
        im = rig_made[rk]
        col = idx % 6
        row = idx // 6
        x, y = 16 + col * 248, 480 + row * 190
        d.rectangle([x, y, x + 236, y + 176], fill=(36, 30, 40, 255), outline=(85, 72, 92, 255))
        k = min(216.0 / im.width, 136.0 / im.height, 1.5)
        rs = smooth_resize(im, im.width * k, im.height * k, sharp=0)
        qa.alpha_composite(rs, (x + (236 - rs.width) // 2, y + 8 + (140 - rs.height) // 2))
        d.text((x + 8, y + 154), f"{rk} ({im.width}x{im.height})", fill=(235, 225, 205, 255))

    out_qa = os.path.join(BRAIN, "scratch", "qa_batch1_dark.png")
    os.makedirs(os.path.dirname(out_qa), exist_ok=True)
    qa.save(out_qa)
    print("Saved QA sheet:", out_qa)


def main():
    stage_masters()
    stills_made = build_stills_and_pickups()
    rig_made = build_rig_parts()
    meta = upgrade_pig_truck_and_roof_tanks()
    patch_art_manifest(meta)
    write_qa_sheet(stills_made, rig_made)
    print("Batch 1 HD art pipeline complete.")


if __name__ == "__main__":
    main()
