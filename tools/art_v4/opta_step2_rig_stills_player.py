#!/usr/bin/env python3
"""Option A Step 2 — Crunch-Ink Grimdark Pixel Art (1:1 scale=1.0, 1px #141013 ink outlines):
- Pigman Butcher (pigman_body 1280x144, pigman_forearm, pigman_hands)
- Occult Butcher MEAT Truck + Rail + Food Truck + all 7 Fuel Roof Tanks & Caps
- All 7 Production Stills (72x80 @ scale 1.0)
- All Modular Flamethrower Rig Parts (rig_nozzle_*, rig_body, rig_igniter_*, rig_pump_*,
  rig_shroud_*, rig_filter_*, rack_tank_a/b/c, rack_frame_1..4, rig_chassis_1..4)
- All 7 Signature Backpack Fuel Tanks (tank_*, 36x78 @ scale 1.0)
- Pickups (meat.png 144x48, crate.png 48x48 @ scale 1.0)
- Longhaired Silver-Grey Tabby Butcher-Chef Cat (truck_cat.png 116x64 @ scale 1.0)
"""
import os
import re
import sys

sys.modules["numpy"] = None
sys.modules["numpy.typing"] = None

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from hd_batch1 import cut_backdrop_pillow, drop_ground_shadow_pillow, median_opaque_y
from opta_core import apply_crunch_outline, crunch_pixel_sprite, dilate_rgb_edges, fit_crunch_in_canvas, matte_flat_bg

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ART_DIR = os.path.join(ROOT, "assets", "sprites")
HD_SRC = os.path.join(ROOT, "art_src", "hd_v0101")
BRAIN = r"C:\Users\Brian\.gemini\antigravity\brain\56634370-696a-4369-bcc8-bdff156d7ba8"


def grim_grade(rgba_im, dark=0.78, contrast=1.30, sat=0.92):
    r, g, b, a = rgba_im.convert("RGBA").split()
    rgb = Image.merge("RGB", (r, g, b))
    rgb = ImageEnhance.Brightness(rgb).enhance(dark)
    rgb = ImageEnhance.Contrast(rgb).enhance(contrast)
    rgb = ImageEnhance.Color(rgb).enhance(sat)
    rgb.putalpha(a)
    return rgb


def build_stills_pickups_and_chef_cat():
    sa = Image.open(os.path.join(HD_SRC, "stills_a.png")).convert("RGB")
    sb = Image.open(os.path.join(HD_SRC, "stills_b_and_crate.png")).convert("RGB")
    cm = Image.open(os.path.join(HD_SRC, "cat_and_meat.png")).convert("RGB")
    tc = Image.open(os.path.join(HD_SRC, "truck_cat_longhair.png")).convert("RGB")

    still_specs = [
        ("still_lard",     sa, (0.01, 0.01, 0.50, 0.49), True,  120),
        ("still_napalm",   sa, (0.50, 0.01, 0.99, 0.49), True,  120),
        ("still_thermite", sa, (0.01, 0.49, 0.50, 0.99), False, 200),
        ("still_hooch",    sa, (0.50, 0.49, 0.99, 0.99), True,   80),
        ("still_ion",      sb, (0.01, 0.01, 0.50, 0.49), True,   30),
        ("still_rad",      sb, (0.50, 0.01, 0.99, 0.49), True,  120),
        ("still_fryer",    sb, (0.01, 0.49, 0.50, 0.99), True,   40),
    ]
    stills_dir = os.path.join(ART_DIR, "stills")
    os.makedirs(stills_dir, exist_ok=True)
    made = {}
    for sid, sheet, box, holes, hmin in still_specs:
        crop = grim_grade(matte_flat_bg(sheet, box, interior_holes=holes, hole_min_px=hmin), dark=0.78, contrast=1.32, sat=0.94)
        im = fit_crunch_in_canvas(crop, 72, 80, pad_x=2, pad_top=2, pad_bot=2, align_bottom=True, n_colors=24)
        im.save(os.path.join(stills_dir, f"{sid}.png"), "PNG")
        made[sid] = im

    pickups_dir = os.path.join(ART_DIR, "pickups")
    os.makedirs(pickups_dir, exist_ok=True)
    crate_crop = grim_grade(matte_flat_bg(sb, (0.50, 0.49, 0.99, 0.99), interior_holes=False), dark=0.76, contrast=1.34, sat=0.90)
    crate_im = fit_crunch_in_canvas(crate_crop, 48, 48, pad_x=2, pad_top=2, pad_bot=2, align_bottom=False, n_colors=20)
    crate_im.save(os.path.join(pickups_dir, "crate.png"), "PNG")
    made["pickup_crate"] = crate_im

    meat_boxes = [(0.01, 0.615, 0.33, 0.99), (0.33, 0.615, 0.66, 0.99), (0.66, 0.615, 0.99, 0.99)]
    meat_sheet = Image.new("RGBA", (144, 48), (0, 0, 0, 0))
    for i, mbox in enumerate(meat_boxes):
        mc = grim_grade(matte_flat_bg(cm, mbox, interior_holes=False), dark=0.80, contrast=1.34, sat=1.05)
        mf = fit_crunch_in_canvas(mc, 48, 48, pad_x=2, pad_top=2, pad_bot=2, align_bottom=False, n_colors=18)
        meat_sheet.alpha_composite(mf, (i * 48, 0))
    meat_sheet.save(os.path.join(pickups_dir, "meat.png"), "PNG")
    made["pickup_meat"] = meat_sheet

    # Longhaired silver-grey tabby butcher-chef cat (116x64, 2 frames of 58x64 @ scale 1.0, origin=(29, 64))
    p0 = grim_grade(matte_flat_bg(tc, (0.02, 0.02, 0.49, 0.98), interior_holes=False), dark=0.85, contrast=1.24, sat=0.88)
    p1 = grim_grade(matte_flat_bg(tc, (0.51, 0.02, 0.98, 0.98), interior_holes=False), dark=0.85, contrast=1.24, sat=0.88)
    max_w, max_h = max(p0.width, p1.width), max(p0.height, p1.height)
    sc_cat = min(54.0 / float(max_w), 62.0 / float(max_h))
    cat_sheet = Image.new("RGBA", (116, 64), (0, 0, 0, 0))
    for idx, pose in enumerate([p0, p1]):
        nw = max(1, int(round(pose.width * sc_cat)))
        nh = max(1, int(round(pose.height * sc_cat)))
        crs = crunch_pixel_sprite(pose, nw, nh, n_colors=22, add_outline=True)
        cat_sheet.alpha_composite(crs, (idx * 58 + (58 - nw) // 2, 64 - nh))
    cat_sheet.save(os.path.join(ART_DIR, "env", "truck_cat.png"), "PNG")
    made["truck_cat"] = cat_sheet

    return made


def clean_black_rack_crop(rack_rgb, fbox):
    w, h = rack_rgb.size
    x0, y0 = int(round(fbox[0] * w)), int(round(fbox[1] * h))
    x1, y1 = int(round(fbox[2] * w)), int(round(fbox[3] * h))
    sub = rack_rgb.crop((x0, y0, x1, y1))
    pad_im = Image.new("RGB", (sub.width + 8, sub.height + 8), (0, 0, 0))
    pad_im.paste(sub, (4, 4))
    pw, ph = pad_im.size
    r, g, b = pad_im.split()
    mx_b = ImageChops.lighter(ImageChops.lighter(r, g), b).tobytes()
    blk = Image.frombytes("L", (pw, ph), bytes(255 if v <= 22 else 0 for v in mx_b))
    ImageDraw.floodfill(blk, (0, 0), 128)
    bb_arr = bytearray(blk.tobytes())
    vis = bytearray(pw * ph)
    for st in range(pw * ph):
        if bb_arr[st] == 255 and not vis[st]:
            q, comp = [st], []
            vis[st] = 1
            while q:
                cur = q.pop()
                comp.append(cur)
                cx_, cy_ = cur % pw, cur // pw
                for nb_i in (cur - 1 if cx_ > 0 else -1, cur + 1 if cx_ + 1 < pw else -1,
                             cur - pw if cy_ > 0 else -1, cur + pw if cy_ + 1 < ph else -1):
                    if nb_i >= 0 and bb_arr[nb_i] == 255 and not vis[nb_i]:
                        vis[nb_i] = 1
                        q.append(nb_i)
            if len(comp) >= 120:
                for ip in comp:
                    bb_arr[ip] = 128
    fg_a = Image.frombytes("L", (pw, ph), bytes(0 if v == 128 else 255 for v in bb_arr)).crop((4, 4, 4 + sub.width, 4 + sub.height))
    rgb_dil = dilate_rgb_edges(sub, fg_a, passes=3)
    rgb_dil.putalpha(fg_a)
    return rgb_dil


def build_rig_and_tanks():
    gp = Image.open(os.path.join(HD_SRC, "rig_gun_parts.png")).convert("RGB")
    ap = Image.open(os.path.join(HD_SRC, "rig_aux_parts.png")).convert("RGB")
    rack_rgb = Image.open(os.path.join(ROOT, "art_src", "parts_v0963", "sheet_rack.png")).convert("RGB")

    rig_dir = os.path.join(ART_DIR, "rig")
    os.makedirs(rig_dir, exist_ok=True)
    rig_entries = {}
    made = {}

    def register(id_, im, origin, points, drawn=True):
        im.save(os.path.join(rig_dir, f"{id_}.png"), "PNG")
        rig_entries[id_] = (im.size, 1.0, origin, points, drawn)
        made[id_] = im

    # 1. Five Nozzles at 1:1 native pixel grid (scale=1.0)
    pinhole_crop = grim_grade(matte_flat_bg(gp, (0.01, 0.34, 0.35, 0.64)), dark=0.76, contrast=1.34, sat=0.90)
    pk_pin = 81.0 / float(pinhole_crop.width)
    pin_h = max(12, int(round(pinhole_crop.height * pk_pin)))
    pin_rs = crunch_pixel_sprite(pinhole_crop, 81, pin_h, n_colors=18, add_outline=True)
    barrel_stem = pin_rs.crop((0, 0, 54, pin_rs.height))

    ph_hh = pin_h + 2 + (pin_h % 2)
    ph_c = Image.new("RGBA", (84, ph_hh), (0, 0, 0, 0))
    ph_c.alpha_composite(pin_rs, (0, (ph_hh - pin_h) // 2))
    ph_cy = median_opaque_y(ph_c, 4, 22)
    register("rig_nozzle_pinhole", ph_c, (65, ph_cy), {"tip": (81, ph_cy)})

    flared_specs = [
        ("bell",   (0.01, 0.02, 0.33, 0.32), 22, 0.25, 77),
        ("fan",    (0.34, 0.02, 0.66, 0.32), 23, 0.28, 77),
        ("shower", (0.66, 0.02, 0.99, 0.32), 20, 0.25, 78),
        ("blower", (0.35, 0.33, 0.66, 0.65), 27, 0.18, 80),
    ]
    for kind, box, head_h, x_frac, tip_x in flared_specs:
        full_crop = grim_grade(matte_flat_bg(gp, box), dark=0.76, contrast=1.34, sat=0.90)
        head_only = full_crop.crop((int(round(full_crop.width * x_frac)), 0, full_crop.width, full_crop.height))
        hk = head_h / float(head_only.height)
        hw = max(18, int(round(head_only.width * hk)))
        hrs = crunch_pixel_sprite(head_only, hw, head_h, n_colors=18, add_outline=True)
        hh = max(head_h, barrel_stem.height) + 2
        hh += hh % 2
        cw = tip_x + 3
        c = Image.new("RGBA", (cw, hh), (0, 0, 0, 0))
        cy = hh // 2
        stem_cy = median_opaque_y(barrel_stem, 4, 22)
        head_neck_cy = median_opaque_y(hrs, 1, min(9, hw // 3))
        c.alpha_composite(barrel_stem, (0, cy - stem_cy))
        c.alpha_composite(hrs, ((tip_x + 1) - hw, cy - head_neck_cy))
        register(f"rig_nozzle_{kind}", c, (65, cy), {"tip": (tip_x, cy)})

    # 2. Gun Body / Receiver Grip (1:1)
    body_crop = grim_grade(matte_flat_bg(gp, (0.66, 0.33, 0.99, 0.66), interior_holes=True), dark=0.76, contrast=1.34, sat=0.92)
    bk = 27.0 / float(body_crop.height)
    bw = int(round(body_crop.width * bk))
    brs = crunch_pixel_sprite(body_crop, bw, 27, n_colors=18, add_outline=True)
    bc = Image.new("RGBA", (bw + 2, 33), (0, 0, 0, 0))
    bc.alpha_composite(brs, (0, 4))
    register("rig_body", bc, (9, 11), {"hose_in": (int(round(bw * 0.62)), 30)})

    # 3. Three Pilot Igniters (1:1)
    ign_specs = [("spark", (0.01, 0.68, 0.34, 0.98)), ("flare", (0.34, 0.68, 0.66, 0.98)), ("arc", (0.66, 0.68, 0.99, 0.98))]
    for kind, box in ign_specs:
        crop = grim_grade(matte_flat_bg(gp, box, interior_holes=True), dark=0.80, contrast=1.30, sat=0.96)
        ik = 88.0 / float(crop.width)
        ih = max(9, int(round(crop.height * ik)))
        irs = crunch_pixel_sprite(crop, 88, ih, n_colors=18, add_outline=True)
        rod_y = median_opaque_y(irs, 0, 30)
        paste_y = max(1, 17 - rod_y)
        ch = max(26, paste_y + ih + 2)
        ch += ch % 2
        ic = Image.new("RGBA", (95, ch), (0, 0, 0, 0))
        ic.alpha_composite(irs, (2, paste_y))
        register(f"rig_igniter_{kind}", ic, (-16, 9), {"pilot": (87, 13)})

    # 4. Three Pumps (1:1)
    pump_specs = [("hand", (0.01, 0.01, 0.35, 0.30), True), ("bilge", (0.36, 0.01, 0.69, 0.30), False), ("turbo", (0.70, 0.01, 0.99, 0.30), False)]
    for kind, box, holes in pump_specs:
        crop = grim_grade(matte_flat_bg(ap, box, interior_holes=holes), dark=0.76, contrast=1.34, sat=0.92)
        pk = min(24.0 / float(crop.width), 19.0 / float(crop.height))
        pw, ph = max(8, int(round(crop.width * pk))), max(8, int(round(crop.height * pk)))
        prs = crunch_pixel_sprite(crop, pw, ph, n_colors=18, add_outline=True)
        ch = max(22, ph + 4)
        pc = Image.new("RGBA", (26, ch), (0, 0, 0, 0))
        pc.alpha_composite(prs, ((26 - pw) // 2, (ch - ph) // 2))
        register(f"rig_pump_{kind}", pc, (-9, 3), {"hose_in": (6, ch - 6)})

    # 5. Three Shrouds (1:1)
    shroud_specs = [("tape", (0.01, 0.29, 0.34, 0.52)), ("radiator", (0.35, 0.28, 0.67, 0.52)), ("cryo", (0.68, 0.29, 0.99, 0.52))]
    for kind, box in shroud_specs:
        crop = grim_grade(matte_flat_bg(ap, box), dark=0.78, contrast=1.32, sat=0.94)
        sk = 26.0 / float(crop.width)
        sh = max(10, int(round(crop.height * sk)))
        srs = crunch_pixel_sprite(crop, 26, sh, n_colors=18, add_outline=True)
        hh = sh + 2 + (sh % 2)
        sc = Image.new("RGBA", (28, hh), (0, 0, 0, 0))
        sc.alpha_composite(srs, (1, (hh - sh) // 2))
        register(f"rig_shroud_{kind}", sc, (-57, hh // 2), {})

    # 6. Three Filters + Rack Tanks (1:1)
    filter_specs = [("sock", (0.04, 0.52, 0.32, 0.98)), ("charcoal", (0.37, 0.52, 0.65, 0.98)), ("centrifuge", (0.69, 0.52, 0.97, 0.98))]
    for kind, box in filter_specs:
        crop = grim_grade(matte_flat_bg(ap, box), dark=0.78, contrast=1.32, sat=0.94)
        fk = min(15.0 / float(crop.width), 23.0 / float(crop.height))
        fw, fh = max(6, int(round(crop.width * fk))), max(8, int(round(crop.height * fk)))
        frs = crunch_pixel_sprite(crop, fw, fh, n_colors=16, add_outline=True)
        fc = Image.new("RGBA", (16, 24), (0, 0, 0, 0))
        fc.alpha_composite(frs, ((16 - fw) // 2, 24 - fh))
        register(f"rig_filter_{kind}", fc, (1, 23), {"out": (15, 9)})

        tk_k = 64.0 / float(crop.height)
        tk_w = max(16, int(round(crop.width * tk_k)))
        tk_rs = crunch_pixel_sprite(crop, tk_w, 64, n_colors=20, add_outline=True)
        slot_letter = {"centrifuge": "a", "charcoal": "b", "sock": "c"}[kind]
        register(f"rack_tank_{slot_letter}", tk_rs, (0, 64), {})
        if slot_letter == "a":
            register("rig_tank", tk_rs, (tk_w // 2, 63), {"valve": (tk_w // 2 + 4, 8)})

    # 7. Open-Cage Rack Frames 1..4 at 1:1
    frame_boxes = {
        1: (20 / 1254.0, 355 / 1254.0, 209 / 1254.0, 548 / 1254.0),
        2: (232 / 1254.0, 376 / 1254.0, 488 / 1254.0, 527 / 1254.0),
        3: (523 / 1254.0, 385 / 1254.0, 840 / 1254.0, 519 / 1254.0),
        4: (873 / 1254.0, 400 / 1254.0, 1230 / 1254.0, 501 / 1254.0),
    }
    for n, fbox in frame_boxes.items():
        fcrop = grim_grade(clean_black_rack_crop(rack_rgb, fbox), dark=0.82, contrast=1.28, sat=0.90)
        tw = 34 + 22 * (n - 1) + 6
        th = max(16, int(round(fcrop.height * (tw / float(fcrop.width)))))
        frs = crunch_pixel_sprite(fcrop, tw, th, n_colors=18, add_outline=True)
        register(f"rack_frame_{n}", frs, (0, frs.height), {})
        bay_pts = {f"bay_{i}": (tw - 20 - 34 * i, frs.height - 1) for i in range(n)}
        bay_pts["filter"] = (tw - 17, frs.height - 1)
        register(f"rig_chassis_{n}", frs, (tw - 20, frs.height - 1), bay_pts)

    # 8. Signature Backpack Tanks (assets/sprites/tanks/tank_<fuel>.png, 36x78 @ scale=1.0)
    tanks_src_dir = os.path.join(ROOT, "art_src", "tanks_v0962")
    TANKS_BP = {
        "lard":     ("03_tallow_drums.png", 112, 226),
        "napalm":   ("02_bog_gas_fermenter.png", 113, 215),
        "thermite": ("04_crucible_furnace.png", 108, 234),
        "ion":      ("05_capacitor_stack.png", 103, 205),
        "hooch":    ("06_copper_moonshine_still.png", 88, 213),
        "rad":      ("07_glow_vat.png", 105, 225),
        "fryer":    ("01_deep_fry_drum.png", 97, 199),
    }
    tanks_dir = os.path.join(ART_DIR, "tanks")
    os.makedirs(tanks_dir, exist_ok=True)
    for short, (fname, x0, x1) in TANKS_BP.items():
        tsrc = Image.open(os.path.join(tanks_src_dir, fname)).convert("RGBA").crop((x0, 0, x1, 185))
        t_im = fit_crunch_in_canvas(tsrc, 36, 78, pad_x=2, pad_top=2, pad_bot=3, align_bottom=True, n_colors=22)
        t_im.save(os.path.join(tanks_dir, f"tank_{short}.png"), "PNG")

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
    open(rig_gd_path, "w", encoding="utf-8", newline="\n").write(txt)
    return made


def place_anchor_int(frame, part, src_xy, anchor_src, anchor_frame, k):
    x = anchor_frame[0] + (src_xy[0] - anchor_src[0]) * k
    y = anchor_frame[1] + (src_xy[1] - anchor_src[1]) * k
    frame.alpha_composite(part, (int(round(x)), int(round(y))))


def build_crunch_pig_truck_and_roof_tanks():
    """Builds 1:1 Option A Crunch-Ink Pixel Art Pigman, MEAT Truck, Rail, Food Truck, and Roof Tanks."""
    PIG_H = 133.0
    TOP, FEET_Y = 62, 955
    K = PIG_H / float(FEET_Y - TOP)
    FEET = (470, FEET_Y)
    FRAME = (256, 144)
    ORIGIN = (128, 141)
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

    TK = 0.40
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

    inv_arm = ImageChops.invert(arm_poly_im)
    body_a = ImageChops.darker(hold_a, inv_arm)
    seam_mask = ImageChops.subtract(arm_poly_im.filter(ImageFilter.MaxFilter(5)), arm_poly_im)
    darkened_hold = hold.convert("RGB").point(lambda v: int(v * 0.45))
    body_rgb = Image.composite(darkened_hold, hold.convert("RGB"), seam_mask)
    body_im_src = body_rgb.copy()
    body_im_src.putalpha(body_a)

    idle_im = Image.new("RGBA", FRAME, (0, 0, 0, 0))
    place_anchor_int(idle_im, crunch_pixel_sprite(body_im_src, hw * K, hh * K, n_colors=28), (0, 0), FEET, ORIGIN, K)

    blink_src = body_im_src.copy()
    ex, ey, er = EYE
    ImageDraw.Draw(blink_src).ellipse([ex - er, ey - er, ex + er, ey + er], fill=(58, 36, 38, 255))
    blink_im = Image.new("RGBA", FRAME, (0, 0, 0, 0))
    place_anchor_int(blink_im, crunch_pixel_sprite(blink_src, hw * K, hh * K, n_colors=28), (0, 0), FEET, ORIGIN, K)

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
    place_anchor_int(dead_im, crunch_pixel_sprite(dcrop, dcrop.width * kd, dcrop.height * kd, n_colors=28), (dx0, dy0), ((dx0 + dx1) // 2, DEAD_SHADOW_Y), ORIGIN, kd)

    stand_full = drop_ground_shadow_pillow(cut_backdrop_pillow(os.path.join(src_dir, "pig_stand.png")), SHADOW_Y, FEET_X)
    stand_im = Image.new("RGBA", FRAME, (0, 0, 0, 0))
    place_anchor_int(stand_im, crunch_pixel_sprite(stand_full, stand_full.width * K, stand_full.height * K, n_colors=28), (0, 0), FEET, ORIGIN, K)

    sheet = Image.new("RGBA", (FRAME[0] * 5, FRAME[1]), (0, 0, 0, 0))
    for i, fr in enumerate([idle_im, blink_im, hurt_im, dead_im, stand_im]):
        sheet.paste(fr, (i * FRAME[0], 0))
    sheet.save(os.path.join(ART_DIR, "player", "pigman_body.png"), "PNG")

    # Forearm at 1:1
    abbox = arm_mask.point(lambda v: 255 if v > 8 else 0).getbbox()
    ax0, ay0 = max(0, abbox[0] - 4), max(0, abbox[1] - 4)
    ax1, ay1 = min(hw, abbox[2] + 4), min(hh, abbox[3] + 4)
    arm_src = hold.convert("RGB").crop((ax0, ay0, ax1, ay1))
    arm_src.putalpha(arm_mask.crop((ax0, ay0, ax1, ay1)))
    forearm_im = crunch_pixel_sprite(arm_src, arm_src.width * K, arm_src.height * K, n_colors=20)
    forearm_im.save(os.path.join(ART_DIR, "player", "pigman_forearm.png"), "PNG")

    # Chest fist at 1:1
    hx0, hy0, hx1, hy1 = HAND_BOX
    hcrop = hold.crop((hx0, hy0, hx1, hy1))
    hr, hg, hb, ha = hcrop.split()
    hrb, hgb, hbb, hab = hr.tobytes(), hg.tobytes(), hb.tobytes(), bytearray(ha.tobytes())
    hcw, hch = hcrop.size
    for i in range(hcw * hch):
        if hrb[i] > 135 and hgb[i] > 115 and (hrb[i] - hbb[i]) > 30 and (hrb[i] - hgb[i]) < 35:
            hab[i] = 0
    fg_im = Image.frombytes("L", (hcw, hch), bytes(255 if v > 8 else 0 for v in hab))
    ImageDraw.floodfill(fg_im, (GRIP[0] - hx0, GRIP[1] - hy0), 128)
    fg_b = fg_im.tobytes()
    for i in range(hcw * hch):
        if fg_b[i] != 128:
            hab[i] = 0
    hcrop.putalpha(Image.frombytes("L", (hcw, hch), bytes(hab)))
    hands_im = crunch_pixel_sprite(hcrop, hcw * K, hch * K, n_colors=16)
    hands_im.save(os.path.join(ART_DIR, "player", "pigman_hands.png"), "PNG")

    # Occult MEAT Truck & Rail at 1:1 pixel grid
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
    truck_im = crunch_pixel_sprite(tcrop, tcrop.width * TK, tcrop.height * TK, n_colors=36, add_outline=True)
    truck_im.save(os.path.join(ART_DIR, "env", "meat_truck.png"), "PNG")

    # Cut rail directly from crunched truck_im so rail pixels overlay 100% seamlessly!
    rx0_1 = int(round((RAIL_BOX[0] - tx0) * TK))
    ry0_1 = int(round((RAIL_BOX[1] - ty0) * TK))
    rx1_1 = int(round((RAIL_BOX[2] - tx0) * TK))
    ry1_1 = int(round((RAIL_BOX[3] - ty0) * TK))
    rail_im = truck_im.crop((rx0_1, ry0_1, rx1_1, ry1_1))
    rail_im.save(os.path.join(ART_DIR, "env", "meat_truck_rail.png"), "PNG")

    # Food truck icon (600x150, 2 frames of 300x150 @ scale 1.0)
    ft_fk = min(280.0 / truck_im.width, 144.0 / truck_im.height)
    ft_w, ft_h = int(round(truck_im.width * ft_fk)), int(round(truck_im.height * ft_fk))
    ft_rs = crunch_pixel_sprite(tcrop, ft_w, ft_h, n_colors=32, add_outline=True)
    ft_sheet = Image.new("RGBA", (600, 150), (0, 0, 0, 0))
    ft_sheet.alpha_composite(ft_rs, ((300 - ft_w) // 2, 148 - ft_h))
    ft_sheet.alpha_composite(ft_rs, (300 + (300 - ft_w) // 2, 147 - ft_h))
    ft_sheet.save(os.path.join(ART_DIR, "env", "food_truck.png"), "PNG")

    # Roof tanks & caps at 1:1
    tanks_src_dir = os.path.join(ROOT, "art_src", "tanks_v0962")
    TANKS = {
        "fuel_fryer":    ("01_deep_fry_drum.png", 97, 199),
        "fuel_napalm":   ("02_bog_gas_fermenter.png", 113, 215),
        "fuel_lard":     ("03_tallow_drums.png", 112, 226),
        "fuel_thermite": ("04_crucible_furnace.png", 108, 234),
        "fuel_ion":      ("05_capacitor_stack.png", 103, 205),
        "fuel_hooch":    ("06_copper_moonshine_still.png", 88, 213),
        "fuel_rad":      ("07_glow_vat.png", 105, 225),
    }
    roof_updates = {}
    for fuel, (fname, x0, x1) in TANKS.items():
        tsrc = Image.open(os.path.join(tanks_src_dir, fname)).convert("RGBA")
        short = fuel.replace("fuel_", "")
        tc = tsrc.crop((x0, 0, x1, tsrc.height))
        cc = tsrc.crop((0, 0, x0, tsrc.height))
        tank_im = crunch_pixel_sprite(tc, tc.width * TK, tc.height * TK, n_colors=24, add_outline=True)
        cap_im = crunch_pixel_sprite(cc, cc.width * TK, cc.height * TK, n_colors=24, add_outline=True)
        tank_im.save(os.path.join(ART_DIR, "rig", f"roof_tank_{short}.png"), "PNG")
        cap_im.save(os.path.join(ART_DIR, "rig", f"roof_cap_{short}.png"), "PNG")
        ta_ch = tank_im.getchannel("A")
        cx = tank_im.width // 2
        top = 0
        for yy in range(tank_im.height):
            if ta_ch.getpixel((cx, yy)) > 60:
                top = yy
                break
        roof_updates[f"roof_tank_{short}"] = (tank_im.size, 1.0, (0, 0), {"valve": (cx, top + 6)})
        roof_updates[f"roof_cap_{short}"] = (cap_im.size, 1.0, (0, 0), {})

    return {
        "player_body": {
            "size": FRAME[0] * 5, "h": FRAME[1], "scale": 1.0, "origin": ORIGIN,
            "shoulder": (round(ORIGIN[0] + (GRIP[0] - FEET[0]) * K, 1), round(ORIGIN[1] + (GRIP[1] - FEET[1]) * K, 1)),
            "arm_shoulder": (round(ORIGIN[0] + (SHOULDER[0] - FEET[0]) * K, 1), round(ORIGIN[1] + (SHOULDER[1] - FEET[1]) * K, 1)),
            "fist": (round(ORIGIN[0] + (FIST[0] - FEET[0]) * K, 1), round(ORIGIN[1] + (FIST[1] - FEET[1]) * K, 1)),
        },
        "player_hands": {
            "size": hands_im.size, "scale": 1.0,
            "origin": (round((GRIP[0] - hx0) * K, 1), round((GRIP[1] - hy0) * K, 1)),
        },
        "player_forearm": {
            "size": forearm_im.size, "scale": 1.0,
            "origin": (round((SHOULDER[0] - ax0) * K, 1), round((SHOULDER[1] - ay0) * K, 1)),
            "fist": (round((FIST[0] - ax0) * K, 1), round((FIST[1] - ay0) * K, 1)),
        },
        "meat_truck": {
            "size": truck_im.size, "scale": 1.0,
            "origin": (round((PIG_SPOT[0] - tx0) * TK, 1), round((PIG_SPOT[1] - ty0) * TK, 1)),
            "exhaust": (round((EXHAUST[0] - tx0) * TK, 1), round((EXHAUST[1] - ty0) * TK, 1)),
            "tail": (round((TAIL[0] - tx0) * TK, 1), round((TAIL[1] - ty0) * TK, 1)),
            "front": (round((FRONT[0] - tx0) * TK, 1), round((FRONT[1] - ty0) * TK, 1)),
            "roof": (round((PIG_SPOT[0] - tx0) * TK, 1), round((PIG_SPOT[1] - ty0) * TK, 1)),
            "sill": (round((CAT_SILL[0] - tx0) * TK, 1), round((CAT_SILL[1] - ty0) * TK, 1)),
        },
        "meat_truck_rail": {
            "size": rail_im.size, "scale": 1.0,
            "origin": (round((PIG_SPOT[0] - tx0) * TK - rx0_1, 1), round((PIG_SPOT[1] - ty0) * TK - ry0_1, 1)),
        },
        "roof": roof_updates,
    }


def patch_manifest_step2(meta):
    manifest_path = os.path.join(ROOT, "data", "art_manifest.gd")
    s = open(manifest_path, encoding="utf-8").read()

    pb = meta["player_body"]
    pb_block = (
        '\t"player_body": {\n'
        f'\t\t"path": "res://assets/sprites/player/pigman_body.png", "size": Vector2({pb["size"]}, {pb["h"]}),\n'
        '\t\t"hframes": 5, "vframes": 1, "scale": S,\n'
        f'\t\t"origin": Vector2({pb["origin"][0]}, {pb["origin"][1]}),\n'
        '\t\t"anims": {\n'
        '\t\t\t"idle": {"frames": [0, 0, 0, 0, 0, 0, 0, 1], "fps": 5.0, "loop": true},\n'
        '\t\t\t"hurt": {"frames": [2], "fps": 1.0, "loop": false},\n'
        '\t\t\t"dead": {"frames": [3], "fps": 1.0, "loop": false},\n'
        '\t\t\t"stand": {"frames": [4], "fps": 1.0, "loop": false},\n'
        '\t\t},\n'
        f'\t\t"points": {{"shoulder": Vector2({pb["shoulder"][0]}, {pb["shoulder"][1]}), '
        f'"arm_shoulder": Vector2({pb["arm_shoulder"][0]}, {pb["arm_shoulder"][1]}), '
        f'"fist": Vector2({pb["fist"][0]}, {pb["fist"][1]})}},\n'
        '\t},'
    )
    s = re.sub(r'\t"player_body": \{\n(?:\t\t.*\n)*?\t\},', pb_block, s)

    ph = meta["player_hands"]
    s = re.sub(
        r'^\t"player_hands": \{.*$',
        f'\t"player_hands": {{"path": "res://assets/sprites/player/pigman_hands.png", "size": Vector2({ph["size"][0]}, {ph["size"][1]}), "scale": S, "origin": Vector2({ph["origin"][0]}, {ph["origin"][1]})}},',
        s, flags=re.M,
    )

    pf = meta["player_forearm"]
    pf_block = (
        f'\t"player_forearm": {{"path": "res://assets/sprites/player/pigman_forearm.png", "size": Vector2({pf["size"][0]}, {pf["size"][1]}), "scale": S, "origin": Vector2({pf["origin"][0]}, {pf["origin"][1]}),\n'
        f'\t\t"points": {{"fist": Vector2({pf["fist"][0]}, {pf["fist"][1]})}}}},'
    )
    s = re.sub(r'\t"player_forearm": \{.*\n\t\t"points": \{.*\}\},', pf_block, s)

    for rid, (sz, _sc, orig, pts) in meta["roof"].items():
        short = rid.replace("roof_tank_", "").replace("roof_cap_", "")
        kind = "tank" if "roof_tank_" in rid else "cap"
        pts_part = f', "points": {{"valve": Vector2({pts["valve"][0]}, {pts["valve"][1]})}}' if "valve" in pts else ""
        line = f'\t"{rid}": {{"path": "res://assets/sprites/rig/roof_{kind}_{short}.png", "size": Vector2({sz[0]}, {sz[1]}), "scale": S, "origin": Vector2({orig[0]}, {orig[1]}){pts_part}}},'
        s = re.sub(rf'^\t"{re.escape(rid)}": \{{.*$', line, s, flags=re.M)

    for sid in ["lard", "napalm", "thermite", "ion", "hooch", "rad", "fryer"]:
        s = re.sub(
            rf'^\t"still_{sid}": \{{.*$',
            f'\t"still_{sid}": {{"path": "res://assets/sprites/stills/still_{sid}.png", "size": Vector2(72, 80), "scale": S, "origin": Vector2(36, 78)}},',
            s, flags=re.M,
        )

    s = re.sub(
        r'\t"pickup_meat": \{\n(?:\t\t.*\n)*?\t\},',
        '\t"pickup_meat": {\n\t\t"path": "res://assets/sprites/pickups/meat.png", "size": Vector2(144, 48),\n\t\t"hframes": 3, "vframes": 1, "scale": S, "origin": Vector2(24, 24),\n\t},',
        s,
    )
    s = re.sub(
        r'^\t"pickup_crate": \{.*$',
        '\t"pickup_crate": {"path": "res://assets/sprites/pickups/crate.png", "size": Vector2(48, 48), "scale": S, "origin": Vector2(24, 24)},',
        s, flags=re.M,
    )

    mt = meta["meat_truck"]
    mt_block = (
        f'\t"meat_truck": {{"path": "res://assets/sprites/env/meat_truck.png", "size": Vector2({mt["size"][0]}, {mt["size"][1]}), "scale": S, "origin": Vector2({mt["origin"][0]}, {mt["origin"][1]}),\n'
        f'\t\t"points": {{"exhaust": Vector2({mt["exhaust"][0]}, {mt["exhaust"][1]}), "tail": Vector2({mt["tail"][0]}, {mt["tail"][1]}), "front": Vector2({mt["front"][0]}, {mt["front"][1]}), "roof": Vector2({mt["roof"][0]}, {mt["roof"][1]}), "sill": Vector2({mt["sill"][0]}, {mt["sill"][1]})}}}},'
    )
    s = re.sub(r'\t"meat_truck": \{.*\n\t\t"points": \{.*\}\},', mt_block, s)

    mr = meta["meat_truck_rail"]
    s = re.sub(
        r'^\t"meat_truck_rail": \{.*$',
        f'\t"meat_truck_rail": {{"path": "res://assets/sprites/env/meat_truck_rail.png", "size": Vector2({mr["size"][0]}, {mr["size"][1]}), "scale": S, "origin": Vector2({mr["origin"][0]}, {mr["origin"][1]})}},',
        s, flags=re.M,
    )
    s = re.sub(
        r'^\t"truck_cat": \{.*$',
        '\t"truck_cat": {"path": "res://assets/sprites/env/truck_cat.png", "size": Vector2(116, 64), "hframes": 2, "vframes": 1, "scale": S, "origin": Vector2(29, 64)},',
        s, flags=re.M,
    )
    s = re.sub(
        r'\t"food_truck": \{\n(?:\t\t.*\n)*?\t\},',
        '\t"food_truck": {\n\t\t"path": "res://assets/sprites/env/food_truck.png", "size": Vector2(600, 150),\n\t\t"hframes": 2, "vframes": 1, "scale": S, "origin": Vector2(150, 147),\n\t\t"anims": {"drive": {"frames": [0, 1], "fps": 10.0, "loop": true}},\n\t},',
        s,
    )

    open(manifest_path, "w", encoding="utf-8", newline="\n").write(s)


def main():
    print("1. Building Option A Crunch-Ink Stills, Pickups, and Longhaired Tabby Chef Cat...")
    build_stills_pickups_and_chef_cat()
    print("2. Building Option A Crunch-Ink Flamethrower Rig Parts & Signature Tanks...")
    build_rig_and_tanks()
    print("3. Building Option A Crunch-Ink Pigman, MEAT Truck, and Roof Tanks...")
    meta = build_crunch_pig_truck_and_roof_tanks()
    print("4. Patching data/art_manifest.gd...")
    patch_manifest_step2(meta)
    print("Option A Step 2 complete!")


if __name__ == "__main__":
    main()
