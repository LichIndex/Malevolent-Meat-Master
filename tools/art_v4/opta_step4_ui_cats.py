#!/usr/bin/env python3
"""Option A Step 4 — Crunch-Ink Grimdark Pixel Art UI Skins, Cursor, All 65 UI Icons, & All 12 Cat Coats:
1. Restores main's crisp 1:1 Scrap-Steel & Riveted Copper pixel 9-slice UI skins (panel, button_*, slot,
   spot, inset, tooltip) and pixel aiming cursor.png from main so 9-slices render pixel-sharp under NEAREST.
2. Builds all 65 UI Icons at 48x48 Option A Crunch-Ink Grimdark Pixel Art (1px #141013 dark ink outline +
   stepped cel-pixel clusters, with mipmaps enabled so they stay pixel-sharp at 32-48px and clean at 16px).
3. Builds all 12 Wasteland / Mutant / Eldritch 8-frame Cat Coats (1024x128 @ scale 1.0, 128x128 per frame)
   in 1:1 Option A Crunch-Ink Pixel Art (shared cel-pixel palette per coat + 1px dark ink contour).
"""
import io
import os
import re
import subprocess
import sys

sys.modules["numpy"] = None
sys.modules["numpy.typing"] = None

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from hd_batch4 import CAT_SPECS, extract_padded_cell, make_walk_stride
from opta_core import crunch_pixel_sprite, dilate_rgb_edges, fit_crunch_in_canvas, matte_flat_bg

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ART_DIR = os.path.join(ROOT, "assets", "sprites")
UI_DIR = os.path.join(ART_DIR, "ui")
HD_SRC = os.path.join(ROOT, "art_src", "hd_v0101")
V0952_NATIVE = os.path.join(ROOT, "art_src", "icons_v0952", "native")
FUELS_NATIVE = os.path.join(ROOT, "art_src", "fuels_v0958", "native")
BRAIN = r"C:\Users\Brian\.gemini\antigravity\brain\56634370-696a-4369-bcc8-bdff156d7ba8"


def grim_grade(rgba_im, dark=0.82, contrast=1.28, sat=0.95):
    r, g, b, a = rgba_im.convert("RGBA").split()
    rgb = Image.merge("RGB", (r, g, b))
    rgb = ImageEnhance.Brightness(rgb).enhance(dark)
    rgb = ImageEnhance.Contrast(rgb).enhance(contrast)
    rgb = ImageEnhance.Color(rgb).enhance(sat)
    rgb.putalpha(a)
    return rgb


def restore_pixel_9slices_and_cursor():
    names = [
        "panel.png", "inset.png", "button_normal.png", "button_hover.png",
        "button_pressed.png", "button_disabled.png", "slot.png", "tooltip.png",
        "spot.png", "cursor.png",
    ]
    for fn in names:
        raw = subprocess.check_output(["git", "show", f"main:assets/sprites/ui/{fn}"])
        im = Image.open(io.BytesIO(raw)).convert("RGBA")
        im.save(os.path.join(UI_DIR, fn), "PNG")
    print("  Restored 9 crisp pixel Scrap-Steel & Copper 9-slice skins + cursor.png")


def build_all_65_crunch_icons():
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

    ICON_SZ = 48
    built = {}

    for sheet_file, spec_list in [("ui_icons_core.png", CORE_ICONS), ("ui_icons_factions.png", FACTION_ICONS)]:
        sheet = Image.open(os.path.join(HD_SRC, sheet_file)).convert("RGB")
        for icon_id, box, holes in spec_list:
            crop = grim_grade(matte_flat_bg(sheet, box, interior_holes=holes, hole_min_px=90), dark=0.84, contrast=1.28, sat=0.98)
            im = fit_crunch_in_canvas(crop, ICON_SZ, ICON_SZ, pad_x=2, pad_top=2, pad_bot=2, align_bottom=False, n_colors=18)
            im.save(os.path.join(UI_DIR, f"{icon_id}.png"), "PNG")
            built[icon_id] = im

    # Process fuel icons from fuels_v0958/native
    for fname in sorted(os.listdir(FUELS_NATIVE)):
        if not fname.startswith("icon_") or not fname.endswith(".png"):
            continue
        icon_id = fname[:-4]
        src = Image.open(os.path.join(FUELS_NATIVE, fname)).convert("RGBA")
        a_bb = src.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox() or (0, 0, src.width, src.height)
        crop = grim_grade(src.crop(a_bb), dark=0.86, contrast=1.24, sat=1.0)
        im = fit_crunch_in_canvas(crop, ICON_SZ, ICON_SZ, pad_x=2, pad_top=2, pad_bot=2, align_bottom=False, n_colors=18)
        im.save(os.path.join(UI_DIR, fname), "PNG")
        built[icon_id] = im

    # Process remaining v0952 native icons (eroding 1px slate border first)
    for fname in sorted(os.listdir(V0952_NATIVE)):
        if not fname.startswith("icon_") or not fname.endswith(".png"):
            continue
        icon_id = fname[:-4]
        if icon_id in built:
            continue
        src = Image.open(os.path.join(V0952_NATIVE, fname)).convert("RGBA")
        r, g, b, a = src.split()
        a_clean = a.filter(ImageFilter.MinFilter(3))
        rgb_clean = dilate_rgb_edges(Image.merge("RGB", (r, g, b)), a_clean, passes=3)
        rgb_clean.putalpha(a_clean)
        bb = a_clean.point(lambda v: 255 if v > 20 else 0).getbbox() or (0, 0, src.width, src.height)
        crop = grim_grade(rgb_clean.crop(bb), dark=0.84, contrast=1.26, sat=0.96)
        im = fit_crunch_in_canvas(crop, ICON_SZ, ICON_SZ, pad_x=2, pad_top=2, pad_bot=2, align_bottom=False, n_colors=18)
        im.save(os.path.join(UI_DIR, fname), "PNG")
        built[icon_id] = im

    # Also catch any extra icon_*.png in assets/sprites/ui not in native dirs (e.g. icon_spores, icon_ranchers, etc.)
    for fname in sorted(os.listdir(UI_DIR)):
        if not fname.startswith("icon_") or not fname.endswith(".png"):
            continue
        icon_id = fname[:-4]
        if icon_id in built:
            continue
        src = Image.open(os.path.join(UI_DIR, fname)).convert("RGBA")
        bb = src.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox() or (0, 0, src.width, src.height)
        crop = grim_grade(src.crop(bb), dark=0.84, contrast=1.26, sat=0.96)
        im = fit_crunch_in_canvas(crop, ICON_SZ, ICON_SZ, pad_x=2, pad_top=2, pad_bot=2, align_bottom=False, n_colors=18)
        im.save(os.path.join(UI_DIR, fname), "PNG")
        built[icon_id] = im

    print(f"  Built {len(built)} unified 48x48 Option A Crunch-Ink UI icons")
    return built


def build_12_crunch_cats():
    """Builds all 12 8-frame cat sprite sheets at 1:1 native pixel grid (1024x128 @ scale 1.0,
    128x128 per frame, origin=(64, 122)) with shared Option A cel-pixel palette + 1px dark ink rim."""
    CELL_HI = 256
    PAD_BOT_HI = 10
    CELL_1X = 128
    sheets_cache = {}
    built_cats = {}

    for coat, sfile, y_rng, x_sit, x_five, flip_five, x_sitr, x_walkr, holes in CAT_SPECS:
        if sfile not in sheets_cache:
            sheets_cache[sfile] = Image.open(os.path.join(HD_SRC, sfile)).convert("RGB")
        sh = sheets_cache[sfile]

        p_sit = grim_grade(extract_padded_cell(sh, x_sit, y_rng, holes), dark=0.84, contrast=1.26, sat=0.94)
        p_five = grim_grade(extract_padded_cell(sh, x_five, y_rng, holes), dark=0.84, contrast=1.26, sat=0.94)
        if flip_five:
            p_five = p_five.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        p_sitr = grim_grade(extract_padded_cell(sh, x_sitr, y_rng, holes), dark=0.84, contrast=1.26, sat=0.94)
        p_walkr = grim_grade(extract_padded_cell(sh, x_walkr, y_rng, holes), dark=0.84, contrast=1.26, sat=0.94)

        def fit_hi(crop_im, px_pad, pt_pad):
            aw, ah = CELL_HI - px_pad * 2, CELL_HI - pt_pad - PAD_BOT_HI
            k = min(aw / float(crop_im.width), ah / float(crop_im.height))
            nw, nh = max(1, int(round(crop_im.width * k))), max(1, int(round(crop_im.height * k)))
            rs = crop_im.resize((nw, nh), Image.Resampling.LANCZOS)
            c = Image.new("RGBA", (CELL_HI, CELL_HI), (0, 0, 0, 0))
            c.alpha_composite(rs, ((CELL_HI - nw) // 2, CELL_HI - PAD_BOT_HI - nh))
            return c

        f0_hi = fit_hi(p_sit, 14, 12)
        f1_hi = fit_hi(p_five, 12, 8)
        f2_hi = fit_hi(p_sitr, 14, 12)
        w_hi  = fit_hi(p_walkr, 10, 16)
        f3_hi = make_walk_stride(w_hi, +1.0)
        f4_hi = make_walk_stride(w_hi, -1.0)

        # Build shared 24-color Option A palette across poses of this coat
        pal_strip = Image.new("RGB", (64 * 4, 64), (128, 128, 128))
        for i, src_p in enumerate([p_sit, p_five, p_sitr, p_walkr]):
            pal_strip.paste(src_p.convert("RGB").resize((64, 64), Image.Resampling.BILINEAR), (i * 64, 0))
        pal_im = pal_strip.quantize(colors=24, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)

        c0 = crunch_pixel_sprite(f0_hi, CELL_1X, CELL_1X, palette_im=pal_im, add_outline=True)
        c1 = crunch_pixel_sprite(f1_hi, CELL_1X, CELL_1X, palette_im=pal_im, add_outline=True)
        c2 = crunch_pixel_sprite(f2_hi, CELL_1X, CELL_1X, palette_im=pal_im, add_outline=True)
        c3 = crunch_pixel_sprite(f3_hi, CELL_1X, CELL_1X, palette_im=pal_im, add_outline=True)
        c4 = crunch_pixel_sprite(f4_hi, CELL_1X, CELL_1X, palette_im=pal_im, add_outline=True)
        c5 = c2.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        c6 = c3.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        c7 = c4.transpose(Image.Transpose.FLIP_LEFT_RIGHT)

        strip = Image.new("RGBA", (CELL_1X * 8, CELL_1X), (0, 0, 0, 0))
        for idx, frm in enumerate([c0, c1, c2, c3, c4, c5, c6, c7]):
            strip.alpha_composite(frm, (idx * CELL_1X, 0))
        strip.save(os.path.join(ART_DIR, "cats", f"cat_{coat}.png"), "PNG")
        built_cats[coat] = strip
        print(f"  cat_{coat:10s} -> 1024x128 (8 frames @ 128x128, 1:1 Crunch-Ink pixel art)")

    return built_cats


def patch_manifest_step4():
    manifest_path = os.path.join(ROOT, "data", "art_manifest.gd")
    txt = open(manifest_path, encoding="utf-8").read()

    txt = re.sub(
        r'("cat_[a-z]+":\s*\{"path":\s*"res://assets/sprites/cats/cat_[a-z]+\.png",\s*)"size":\s*Vector2\(\d+,\s*\d+\),\s*"hframes":\s*8,\s*"scale":\s*[^,]+,\s*"origin":\s*Vector2\(\d+,\s*\d+\)\}',
        r'\1"size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)}',
        txt,
    )
    txt = re.sub(
        r'("icon_[a-z0-9_]+":\s*\{"path":\s*"res://assets/sprites/ui/icon_[a-z0-9_]+\.png",\s*)"size":\s*Vector2\(\d+,\s*\d+\)\}',
        r'\1"size": Vector2(48, 48)}',
        txt,
    )
    open(manifest_path, "w", encoding="utf-8", newline="\n").write(txt)


def build_qa_sheet(icons, cats):
    qa = Image.new("RGBA", (1560, 980), (24, 21, 23, 255))
    # Top half: all 65 48x48 Option A icons at 1.5x NEAREST (72x72)
    for idx, ic_id in enumerate(sorted(icons.keys())):
        col, row = idx % 13, idx // 13
        im72 = icons[ic_id].resize((72, 72), Image.Resampling.NEAREST)
        qa.alpha_composite(im72, (20 + col * 116, 16 + row * 84))

    # Bottom half: all 12 Option A cats (sit + high-five + walk)
    for idx, (coat, strip) in enumerate(cats.items()):
        col, row = idx % 4, idx // 4
        bx, by = 20 + col * 384, 456 + row * 168
        for fi, f_i in enumerate([0, 1, 3]):
            cell = strip.crop((f_i * 128, 0, (f_i + 1) * 128, 128))
            qa.alpha_composite(cell, (bx + fi * 124, by))

    out_qa = os.path.join(BRAIN, "scratch", "qa_opta_step4_ui_cats.png")
    qa.convert("RGB").save(out_qa, "PNG")
    print("Saved QA sheet:", out_qa)


def main():
    print("1. Restoring crisp 1:1 pixel Scrap-Steel & Copper 9-slices + cursor...")
    restore_pixel_9slices_and_cursor()
    print("2. Building all 65 unified 48x48 Option A Crunch-Ink UI icons...")
    icons = build_all_65_crunch_icons()
    print("3. Building all 12 Option A Crunch-Ink 8-frame cat sheets...")
    cats = build_12_crunch_cats()
    print("4. Patching data/art_manifest.gd...")
    patch_manifest_step4()
    print("5. Rendering Step 4 QA sheet...")
    build_qa_sheet(icons, cats)
    print("Option A Step 4 complete!")


if __name__ == "__main__":
    main()
