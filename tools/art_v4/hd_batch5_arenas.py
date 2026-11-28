#!/usr/bin/env python3
"""Batch 5 Smooth Painterly HD Widescreen Combat Arenas Pipeline (pure Pillow, zero numpy/scipy):
- Archives all 16 full-bleed 16:9 arena master paintings into art_src/hd_v0101/bg_<dest>.png
- Saves lossless/high-quality WebP combat backdrops (2400x1350, quality=92, method=4) to
  assets/sprites/env/bg_<dest>.webp (replacing the old pixel-stretched ground-band backdrops)
- Updates data/art_manifest.gd so all 16 bg_<dest> entries share clean uniform dimensions
  Vector2(2400, 1350), scale 0.748, ground 450 (preserving exact combat lane geometry!)
- Renders a 4x4 panoramic QA contact sheet of all 16 combat arenas.
"""
import os
import re
import sys

sys.modules["numpy"] = None
sys.modules["numpy.typing"] = None

from PIL import Image, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ENV_DIR = os.path.join(ROOT, "assets", "sprites", "env")
HD_SRC = os.path.join(ROOT, "art_src", "hd_v0101")
BRAIN = r"C:\Users\Brian\.gemini\antigravity\brain\56634370-696a-4369-bcc8-bdff156d7ba8"

ARENA_SOURCES = {
    "outskirts":      "bg_outskirts_1795897394078.jpg",
    "junk_bazaar":    "bg_junk_bazaar_1795897419351.jpg",
    "drive_in":       "bg_drive_in_1795897396497.jpg",
    "food_court":     "bg_food_court_1795897426185.jpg",
    "rust_flats":     "bg_rust_flats_v3_1795897465025.jpg",
    "scrap_mountain": "bg_scrap_mountain_v3_1795897457007.jpg",
    "tank_graveyard": "bg_tank_graveyard_1795897398922.jpg",
    "smelter_pits":   "bg_smelter_pits_1795897409137.jpg",
    "glow_crater":    "bg_glow_crater_1795897398673.jpg",
    "reactor_row":    "bg_reactor_row_1795897601620.jpg",
    "neon_strip":     "bg_neon_strip_1795897403899.jpg",
    "static_fields":  "bg_static_fields_1795897415687.jpg",
    "sewer_delta":    "bg_sewer_delta_1795897400839.jpg",
    "flesh_farms":    "bg_flesh_farms_1795897604685.jpg",
    "fungal_bog":     "bg_fungal_bog_1795897401069.jpg",
    "bloat_marsh":    "bg_bloat_marsh_1795897412104.jpg",
}

TARGET_W = 2400
TARGET_H = 1350
GROUND_PX = 450


def fit_cover_16_9(im, tw, th):
    w, h = im.size
    scale = max(tw / float(w), th / float(h))
    nw, nh = int(round(w * scale)), int(round(h * scale))
    rs = im.resize((nw, nh), Image.LANCZOS)
    x0 = (nw - tw) // 2
    y0 = (nh - th) // 2
    cropped = rs.crop((x0, y0, x0 + tw, y0 + th))
    return cropped.filter(ImageFilter.UnsharpMask(radius=0.8, percent=38, threshold=2))


def main():
    os.makedirs(HD_SRC, exist_ok=True)
    thumbs = []
    print("1. Processing & archiving all 16 HD combat arena backdrops...")
    for dest, jpg_name in ARENA_SOURCES.items():
        src_path = os.path.join(BRAIN, jpg_name)
        assert os.path.exists(src_path), f"Missing {src_path}"
        im = Image.open(src_path).convert("RGB")
        # Archive clean PNG master in art_src/hd_v0101
        im.save(os.path.join(HD_SRC, f"bg_{dest}.png"), "PNG")
        # Build 2400x1350 WebP backdrop
        final = fit_cover_16_9(im, TARGET_W, TARGET_H)
        webp_path = os.path.join(ENV_DIR, f"bg_{dest}.webp")
        final.save(webp_path, "WEBP", quality=92, method=4)
        thumbs.append((dest, final.resize((440, 248), Image.LANCZOS)))
        print(f"  bg_{dest:16s} -> {TARGET_W}x{TARGET_H} WebP (ground={GROUND_PX})")

    print("2. Updating data/art_manifest.gd...")
    manifest_path = os.path.join(ROOT, "data", "art_manifest.gd")
    with open(manifest_path, "r", encoding="utf-8") as f:
        txt = f.read()

    for dest in ARENA_SOURCES:
        pat = re.compile(rf'^\t"bg_{re.escape(dest)}":\s*\{{.*$', re.M)
        new_line = (
            f'\t"bg_{dest}": {{"path": "res://assets/sprites/env/bg_{dest}.webp", '
            f'"size": Vector2({TARGET_W}, {TARGET_H}), "scale": 0.748, "ground": {GROUND_PX}, "origin": Vector2(0, 0)}},'
        )
        assert pat.search(txt), f"Missing bg_{dest} in art_manifest.gd"
        txt = pat.sub(lambda _m, ln=new_line: ln, txt)

    with open(manifest_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(txt)

    print("3. Rendering 4x4 Arena QA Contact Sheet...")
    qa = Image.new("RGB", (4 * 456 + 16, 4 * 264 + 16), (16, 22, 27))
    for idx, (_dest, th_im) in enumerate(thumbs):
        col = idx % 4
        row = idx // 4
        qa.paste(th_im, (16 + col * 456, 16 + row * 264))
    qa_path = os.path.join(BRAIN, "scratch", "qa_batch5_arenas.png")
    os.makedirs(os.path.dirname(qa_path), exist_ok=True)
    qa.save(qa_path, "PNG")
    print(f"Saved QA sheet: {qa_path}")


if __name__ == "__main__":
    main()
