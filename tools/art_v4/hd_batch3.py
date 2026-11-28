#!/usr/bin/env python3
"""Batch 3 HD Painterly UI & 9-Slice Pipeline (pure C-accelerated Pillow, zero numpy/scipy):
- Archives the 3 generated UI master sheets into art_src/hd_v0101/*.png
- Builds all 9 smooth anti-aliased Scrap-Steel & Copper 9-slice UI skins:
    panel (54x54, m=17), button_normal/hover/pressed/disabled (36x36, m=9),
    slot (42x42, m=9), spot (36x36, m=11), inset (30x30, m=6), tooltip (30x30, m=6)
  with stretch-homogenized middle rails so wide panels & buttons never smear rivets/scratches,
  and smooth 8-bit anti-aliased outer corners + RGB edge dilation for bilinear filtering.
- Builds smooth anti-aliased brass & blaze-orange aiming crosshair cursor.png (34x34, hotspot 17,17).
- Upgrades 16 core/faction UI icons to brand-new painterly HD illustrations (96x96).
- Upgrades the remaining 39 native v0952 UI icons by decontaminating their 1-bit slate rim,
  smoothing high-res alpha, dilating RGB edges, and LANCZOS downsampling cleanly to 96x96.
- Polishes RGB edge dilation on the 7 v0958 fuel icons.
- Generates a comprehensive dark-background QA sheet showing stretched 9-slices, cursor, and all 62 icons.
"""
import os
import sys

# Guard against broken partial numpy namespace package in system site-packages under sandbox
sys.modules["numpy"] = None
sys.modules["numpy.typing"] = None

from PIL import Image, ImageChops, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from hd_batch1 import dilate_rgb_edges, matte_white_cell, fit_in_canvas, smooth_resize


def trim_alpha(rgba_im, threshold=16):
    a = rgba_im.getchannel("A")
    bb = a.point(lambda v: 255 if v >= threshold else 0).getbbox()
    if not bb:
        return rgba_im
    x0, y0 = max(0, bb[0] - 1), max(0, bb[1] - 1)
    x1, y1 = min(rgba_im.width, bb[2] + 1), min(rgba_im.height, bb[3] + 1)
    return rgba_im.crop((x0, y0, x1, y1))

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
UI_DIR = os.path.join(ROOT, "assets", "sprites", "ui")
HD_SRC = os.path.join(ROOT, "art_src", "hd_v0101")
V0952_NATIVE = os.path.join(ROOT, "art_src", "icons_v0952", "native")
BRAIN = r"C:\Users\Brian\.gemini\antigravity\brain\56634370-696a-4369-bcc8-bdff156d7ba8"

MASTER_MAP = {
    "ui_frames_and_cursor.png": os.path.join(BRAIN, "ui_frames_and_cursor_final_1795895314512.jpg"),
    "ui_icons_core.png": os.path.join(BRAIN, "ui_icons_core_1795895271350.jpg"),
    "ui_icons_factions.png": os.path.join(BRAIN, "ui_icons_factions_1795895274034.jpg"),
}

FRAMES = {
    "button_normal":   (36, 9,  (0.01, 0.02, 0.20, 0.37), True),
    "button_hover":    (36, 9,  (0.20, 0.02, 0.40, 0.37), True),
    "button_pressed":  (36, 9,  (0.40, 0.02, 0.60, 0.37), True),
    "button_disabled": (36, 9,  (0.60, 0.02, 0.80, 0.37), True),
    "panel":           (54, 17, (0.80, 0.02, 0.99, 0.37), False),
    "slot":            (42, 9,  (0.01, 0.56, 0.20, 0.915), False),
    "spot":            (36, 11, (0.20, 0.56, 0.40, 0.915), False),
    "inset":           (30, 6,  (0.40, 0.56, 0.60, 0.915), False),
    "tooltip":         (30, 6,  (0.60, 0.56, 0.80, 0.915), False),
}

CURSOR_BOX = (0.80, 0.56, 0.99, 0.915)

CORE_ICONS = [
    ("icon_sprinkles", (0.01, 0.02, 0.25, 0.49), False),
    ("icon_shards",    (0.25, 0.02, 0.50, 0.49), False),
    ("icon_mutagen",   (0.50, 0.02, 0.74, 0.49), False),
    ("icon_shoggoth",  (0.74, 0.02, 0.99, 0.49), False),
    ("icon_temp",      (0.01, 0.50, 0.25, 0.98), False),
    ("icon_bits",      (0.25, 0.50, 0.50, 0.98), False),
    ("icon_expand",    (0.50, 0.50, 0.74, 0.98), False),
    ("icon_flame",     (0.74, 0.50, 0.99, 0.98), False),
]

FACTION_ICONS = [
    ("icon_slaggers",  (0.01, 0.02, 0.25, 0.49), True),
    ("icon_glow",      (0.25, 0.02, 0.50, 0.49), False),
    ("icon_storm",     (0.50, 0.02, 0.74, 0.49), True),
    ("icon_neon",      (0.74, 0.02, 0.99, 0.49), False),
    ("icon_mallrats",  (0.01, 0.50, 0.25, 0.98), True),
    ("icon_reels",     (0.25, 0.50, 0.50, 0.98), True),
    ("icon_hagglers",  (0.50, 0.50, 0.74, 0.98), True),
    ("icon_cash",      (0.74, 0.50, 0.99, 0.98), False),
]


def stage_masters():
    os.makedirs(HD_SRC, exist_ok=True)
    for dst_name, src_path in MASTER_MAP.items():
        dst_path = os.path.join(HD_SRC, dst_name)
        if os.path.exists(src_path):
            Image.open(src_path).convert("RGB").save(dst_path, "PNG")


def resize_premult(rgba_im, w, h, sharpen_pct=55):
    rgb = dilate_rgb_edges(rgba_im.convert("RGB"), rgba_im.split()[3], passes=4)
    clean = Image.merge("RGBA", (*rgb.split(), rgba_im.split()[3]))
    pre = clean.convert("RGBa").resize((w, h), Image.LANCZOS).convert("RGBA")
    r, g, b, a = pre.split()
    rgb_s = Image.merge("RGB", (r, g, b))
    if sharpen_pct > 0:
        rgb_s = rgb_s.filter(ImageFilter.UnsharpMask(radius=0.75, percent=sharpen_pct, threshold=2))
    rgb_s = dilate_rgb_edges(rgb_s, a, passes=4)
    return Image.merge("RGBA", (*rgb_s.split(), a))


def trimmed_mean(vals):
    """Trimmed mean (drops top & bottom 25%) so a single specular fleck or mid-edge rivet
    on e.g. spot's octagon rail disappears cleanly instead of smearing when stretched."""
    sv = sorted(vals)
    n = len(sv)
    if n <= 4:
        return int(round(sum(sv) / max(1, n)))
    lo = n // 4
    hi = n - lo
    sub = sv[lo:hi]
    return int(round(sum(sub) / len(sub)))


def homogenize_9slice(im, m, keep_vert_sheen=False):
    """Makes the 9-slice stretch bands [m : s-m] uniform along their stretch axis while
    preserving full painted detail on all 4 [m x m] corners and perpendicular bevel gradients."""
    s = im.width
    assert im.height == s
    px = im.load()
    out = im.copy()
    opx = out.load()

    mid_coords = list(range(m, s - m))
    if not mid_coords:
        return out

    # 1. Top & bottom horizontal rails: uniform across x in [m, s-m), preserving y bevel profile
    for y in list(range(0, m)) + list(range(s - m, s)):
        chans = [trimmed_mean([px[x, y][c] for x in mid_coords]) for c in range(4)]
        # Ensure interior rail alpha doesn't dip if outer edge is anti-aliased
        if 1 < y < s - 2:
            chans[3] = 255
        tup = tuple(chans)
        for x in mid_coords:
            opx[x, y] = tup

    # 2. Left & right vertical rails: uniform across y in [m, s-m), preserving x bevel profile
    for x in list(range(0, m)) + list(range(s - m, s)):
        chans = [trimmed_mean([px[x, y][c] for y in mid_coords]) for c in range(4)]
        if 1 < x < s - 2:
            chans[3] = 255
        tup = tuple(chans)
        for y in mid_coords:
            opx[x, y] = tup

    # 3. Center fill [m:s-m, m:s-m]:
    all_r = [px[x, y][0] for y in mid_coords for x in mid_coords]
    all_g = [px[x, y][1] for y in mid_coords for x in mid_coords]
    all_b = [px[x, y][2] for y in mid_coords for x in mid_coords]
    cr, cg, cb = trimmed_mean(all_r), trimmed_mean(all_g), trimmed_mean(all_b)

    for y in mid_coords:
        if keep_vert_sheen:
            # Subtle top-down machined sheen on buttons (+5% top -> -5% bottom)
            t = (y - m) / max(1.0, (s - 2 * m - 1))
            mul = 1.05 - 0.10 * t
            rr = max(0, min(255, int(round(cr * mul))))
            gg = max(0, min(255, int(round(cg * mul))))
            bb = max(0, min(255, int(round(cb * mul))))
            tup = (rr, gg, bb, 255)
        else:
            tup = (cr, cg, cb, 255)
        for x in mid_coords:
            opx[x, y] = tup

    # 4. Guarantee opaque interior inside [2 : s-2] except outer corner bevel cutouts
    # (prevents any sub-255 alpha pinhole inside solid frame bodies)
    rgb_o = dilate_rgb_edges(out.convert("RGB"), out.split()[3], passes=3)
    return Image.merge("RGBA", (*rgb_o.split(), out.split()[3]))


def process_frames_and_cursor():
    sheet = Image.open(os.path.join(HD_SRC, "ui_frames_and_cursor.png")).convert("RGB")
    built_frames = {}

    for name, (size_px, margin, box, vert_sheen) in FRAMES.items():
        raw = matte_white_cell(sheet, box, interior_holes=False)
        # Trim using alpha >= 24 so faint paper shadows never offset the frame square
        a_thr = raw.split()[3].point(lambda a: 255 if a >= 24 else 0)
        bb = a_thr.getbbox()
        assert bb is not None, f"Empty frame {name}"
        # Expand 1px to retain anti-aliased edge ramp
        x0 = max(0, bb[0] - 1)
        y0 = max(0, bb[1] - 1)
        x1 = min(raw.width, bb[2] + 1)
        y1 = min(raw.height, bb[3] + 1)
        cropped = raw.crop((x0, y0, x1, y1))

        # Symmetrize slight hand-painted left/right & top/bottom asymmetry on high-res frame before downscaling
        # so 4 corners align to the exact pixel margin!
        hi_s = 256
        hi_sq = resize_premult(cropped, hi_s, hi_s, sharpen_pct=25)
        # Blend 50/50 with horizontal & vertical mirror on the frame rim? Wait: lighting comes from top-left!
        # DO NOT mirror top/bottom or left/right lighting—bevels have top-left highlight & bottom-right shadow!
        # Instead, just ensure the outer alpha silhouette is 4-way symmetric so all 4 corners align cleanly!
        a_hi = hi_sq.split()[3]
        a_sym = ImageChops.lighter(
            ImageChops.darker(a_hi, a_hi.transpose(Image.FLIP_LEFT_RIGHT)),
            ImageChops.darker(a_hi, a_hi.transpose(Image.FLIP_TOP_BOTTOM)),
        )
        # Even cleaner: average alpha across 4 flips to get an exact symmetric silhouette with smooth 8-bit AA
        a1 = Image.blend(a_hi, a_hi.transpose(Image.FLIP_LEFT_RIGHT), 0.5)
        a_sym = Image.blend(a1, a1.transpose(Image.FLIP_TOP_BOTTOM), 0.5)
        # Re-sharpen alpha ramp slightly so outer border stays super crisp
        a_sym = a_sym.point(lambda a: max(0, min(255, int((a - 24) * 255 // 205))))
        hi_rgb = dilate_rgb_edges(hi_sq.convert("RGB"), a_sym, passes=5)
        hi_clean = Image.merge("RGBA", (*hi_rgb.split(), a_sym))

        scaled = resize_premult(hi_clean, size_px, size_px, sharpen_pct=60)
        final = homogenize_9slice(scaled, margin, keep_vert_sheen=vert_sheen)

        # Keep tooltip interior extra deep charcoal (#121820) for max text readability
        if name == "tooltip":
            fpx = final.load()
            for y in range(margin, size_px - margin):
                for x in range(margin, size_px - margin):
                    fpx[x, y] = (18, 24, 32, 255)

        out_path = os.path.join(UI_DIR, f"{name}.png")
        final.save(out_path, "PNG")
        built_frames[name] = final
        print(f"  frame {name:16s} -> {size_px}x{size_px} (margin {margin})")

    # Process cursor (34x34, hotspot 17,17)
    cur_raw = matte_white_cell(sheet, CURSOR_BOX, interior_holes=True, hole_min_px=60)
    cur_trim = trim_alpha(cur_raw, threshold=20)
    cur_final = fit_in_canvas(cur_trim, 34, 34, pad_x=1, pad_top=1, pad_bot=1, align_bottom=False)
    # Ensure exact center reticle dot at (16..17, 16..17) is crisp blaze orange with dark rim
    cpx = cur_final.load()
    for dy in range(15, 19):
        for dx in range(15, 19):
            dist2 = (dx - 16.5) ** 2 + (dy - 16.5) ** 2
            if dist2 <= 1.2:
                cpx[dx, dy] = (255, 148, 42, 255)
            elif dist2 <= 3.3 and cpx[dx, dy][3] < 220:
                cpx[dx, dy] = (14, 19, 24, 235)
    cur_final.save(os.path.join(UI_DIR, "cursor.png"), "PNG")
    print("  cursor           -> 34x34 (hotspot 17,17)")
    return built_frames, cur_final


def process_hd_icons():
    built = {}
    for sheet_file, spec_list in [("ui_icons_core.png", CORE_ICONS), ("ui_icons_factions.png", FACTION_ICONS)]:
        sheet = Image.open(os.path.join(HD_SRC, sheet_file)).convert("RGB")
        for icon_id, box, holes in spec_list:
            raw = matte_white_cell(sheet, box, interior_holes=holes, hole_min_px=95)
            trimmed = trim_alpha(raw, threshold=18)
            fitted = fit_in_canvas(trimmed, 96, 96, pad_x=4, pad_top=4, pad_bot=4, align_bottom=False)
            fitted.save(os.path.join(UI_DIR, f"{icon_id}.png"), "PNG")
            built[icon_id] = fitted
            print(f"  HD icon {icon_id:16s} -> 96x96")
    return built


def upgrade_kept_icons(already_built):
    """Smooths 1-bit jagged alpha rims and decontaminates #495867 slate fringe on the remaining
    39 icons in art_src/icons_v0952/native/, plus polishes RGB edge dilation on icon_fuel_*.png."""
    upgraded_count = 0
    for fname in sorted(os.listdir(V0952_NATIVE)):
        if not fname.startswith("icon_") or not fname.endswith(".png"):
            continue
        icon_id = fname[:-4]
        if icon_id in already_built or icon_id.startswith("icon_fuel_"):
            continue
        src = Image.open(os.path.join(V0952_NATIVE, fname)).convert("RGBA")
        w, h = src.size
        # Pad by 4px so filters never clip at canvas boundary
        padded = Image.new("RGBA", (w + 8, h + 8), (0, 0, 0, 0))
        padded.paste(src, (4, 4))
        r, g, b, a = padded.split()

        # Erode 1px of outer binary mask to drop the 1px #495867 slate backdrop fringe from v0952,
        # then blur & ramp for smooth anti-aliased 8-bit alpha at ~260x260 native resolution
        a_inner = a.filter(ImageFilter.MinFilter(3))
        a_blend = Image.blend(a, a_inner, 0.65).filter(ImageFilter.GaussianBlur(radius=1.15))
        a_smooth = a_blend.point(lambda v: max(0, min(255, int((v - 32) * 255 // 190))))

        # Smooth painted interior slightly + crisp unsharp mask + RGB edge dilation from clean interior
        rgb = Image.merge("RGB", (r, g, b)).filter(ImageFilter.MedianFilter(3))
        rgb = rgb.filter(ImageFilter.UnsharpMask(radius=1.0, percent=55, threshold=3))
        rgb = dilate_rgb_edges(rgb, a_inner, passes=5)

        clean_hi = Image.merge("RGBA", (*rgb.split(), a_smooth))
        trimmed = trim_alpha(clean_hi, threshold=12)
        fitted = fit_in_canvas(trimmed, 96, 96, pad_x=4, pad_top=4, pad_bot=4, align_bottom=False)
        fitted.save(os.path.join(UI_DIR, fname), "PNG")
        already_built[icon_id] = fitted
        upgraded_count += 1

    # Also ensure the 7 v0958 fuel icons have clean RGB edge dilation for mipmapped linear filtering
    fuel_count = 0
    for fname in sorted(os.listdir(UI_DIR)):
        if fname.startswith("icon_fuel_") and fname.endswith(".png"):
            fpath = os.path.join(UI_DIR, fname)
            im = Image.open(fpath).convert("RGBA")
            rgb = dilate_rgb_edges(im.convert("RGB"), im.split()[3], passes=4)
            clean = Image.merge("RGBA", (*rgb.split(), im.split()[3]))
            clean.save(fpath, "PNG")
            already_built[fname[:-4]] = clean
            fuel_count += 1

    print(f"  Upgraded {upgraded_count} native v0952 icons + {fuel_count} fuel icons -> {len(already_built)} total icons")
    return already_built


def render_9slice_preview(tex, m, w, h):
    """Simulates Godot StyleBoxTexture 9-slice stretching with bilinear filtering."""
    s = tex.width
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    # Corners
    out.paste(tex.crop((0, 0, m, m)), (0, 0))
    out.paste(tex.crop((s - m, 0, s, m)), (w - m, 0))
    out.paste(tex.crop((0, s - m, m, s)), (0, h - m))
    out.paste(tex.crop((s - m, s - m, s, s)), (w - m, h - m))
    # Edges (bilinear)
    mw, mh = w - 2 * m, h - 2 * m
    if mw > 0:
        out.paste(tex.crop((m, 0, s - m, m)).resize((mw, m), Image.BILINEAR), (m, 0))
        out.paste(tex.crop((m, s - m, s - m, s)).resize((mw, m), Image.BILINEAR), (m, h - m))
    if mh > 0:
        out.paste(tex.crop((0, m, m, s - m)).resize((m, mh), Image.BILINEAR), (0, m))
        out.paste(tex.crop((s - m, m, s, s - m)).resize((m, mh), Image.BILINEAR), (w - m, m))
    if mw > 0 and mh > 0:
        out.paste(tex.crop((m, m, s - m, s - m)).resize((mw, mh), Image.BILINEAR), (m, m))
    return out


def build_qa_sheet(frames, cursor_im, icons):
    qa = Image.new("RGBA", (1640, 1080), (20, 27, 32, 255))
    # Top row: stretched 9-slice previews
    x, y = 24, 24
    # Large panel + spot + slot + inset + tooltip
    for name, (pw, ph) in [("panel", (320, 170)), ("spot", (170, 170)), ("slot", (140, 140)), ("inset", (200, 140)), ("tooltip", (220, 120))]:
        m = FRAMES[name][1]
        st = render_9slice_preview(frames[name], m, pw, ph)
        qa.alpha_composite(st, (x, y))
        x += pw + 20

    # Buttons row
    bx, by = 24, 214
    for bname in ["button_normal", "button_hover", "button_pressed", "button_disabled"]:
        m = FRAMES[bname][1]
        st = render_9slice_preview(frames[bname], m, 240, 56)
        qa.alpha_composite(st, (bx, by))
        bx += 260
    # Cursor at 1x and 2x
    qa.alpha_composite(cursor_im, (bx + 20, by + 11))
    qa.alpha_composite(cursor_im.resize((68, 68), Image.BILINEAR), (bx + 80, by - 6))

    # All 62 icons at 72x72 AND 28x28 HUD size!
    ix, iy = 24, 300
    for idx, icon_id in enumerate(sorted(icons.keys())):
        col = idx % 13
        row = idx // 13
        px = ix + col * 122
        py = iy + row * 145
        # Put inside a stretched slot!
        slot_bg = render_9slice_preview(frames["slot"], FRAMES["slot"][1], 84, 84)
        qa.alpha_composite(slot_bg, (px, py))
        ic72 = icons[icon_id].resize((68, 68), Image.LANCZOS)
        qa.alpha_composite(ic72, (px + 8, py + 8))
        ic28 = icons[icon_id].resize((28, 28), Image.LANCZOS)
        qa.alpha_composite(ic28, (px + 88, py + 28))

    qa_path = os.path.join(BRAIN, "scratch", "qa_batch3_ui.png")
    os.makedirs(os.path.dirname(qa_path), exist_ok=True)
    qa.convert("RGB").save(qa_path, "PNG")
    print(f"Saved QA sheet: {qa_path}")


def main():
    print("1. Staging UI master sheets...")
    stage_masters()
    print("2. Building smooth 9-slice UI skins & cursor...")
    frames, cursor_im = process_frames_and_cursor()
    print("3. Building 16 new painterly HD UI icons...")
    icons = process_hd_icons()
    print("4. Upgrading 39 kept v0952 UI icons + 7 fuel icons...")
    icons = upgrade_kept_icons(icons)
    print("5. Rendering QA sheet...")
    build_qa_sheet(frames, cursor_im, icons)
    print("Batch 3 UI asset generation complete!")


if __name__ == "__main__":
    main()
