#!/usr/bin/env python3
"""Option A Step 1 — All 16 Grimdark Pixel-Painted Combat Arena Backdrops + 4 Hub/Menu Backdrops.
- Snap-pixelizes all 16 widescreen combat backdrops onto a crisp 1200x675 pixel-art grid
  (upscaled 2x NEAREST to 2400x1350 WebP, ground=450) so background pixel grain matches 1:1 sprites
  with zero JPEG blur and zero horizontal ground stretching!
- Scrubs faint residual road-line dashes from reactor_row and static_fields floors.
- Rebuilds food_court's lower 38% floor with crisp non-stretched dark cracked mall checkerboard tiles
  under main's atmospheric magenta-skylight ruined mall vista.
- Builds world_map.png (618x600 @ scale 1.0) from opta_world_map and restores main's grimdark pixel-art
  production.png (618x600), wasteland.png (1281x720), and smokehouse.png (1281x720) at 1:1 NEAREST.
"""
import io
import math
import os
import random
import re
import subprocess
import sys

sys.modules["numpy"] = None
sys.modules["numpy.typing"] = None

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ENV_DIR = os.path.join(ROOT, "assets", "sprites", "env")
OPTA_SRC = os.path.join(ROOT, "art_src", "opta_v0101")
BRAIN = r"C:\Users\Brian\.gemini\antigravity\brain\56634370-696a-4369-bcc8-bdff156d7ba8"

ARENA_FILES = {
    "outskirts":      "opt_a_crunch_pixel_backdrop_1795900413633.jpg",
    "junk_bazaar":    "opta_bg_junk_bazaar_1795900945759.jpg",
    "drive_in":       "opta_bg_drive_in_1795900992887.jpg",
    "rust_flats":     "opta_bg_rust_flats_1795900949075.jpg",
    "scrap_mountain": "opta_bg_scrap_mountain_1795900968310.jpg",
    "tank_graveyard": "opta_bg_tank_graveyard_v2_1795900946645.jpg",
    "smelter_pits":   "opta_bg_smelter_pits_1795900962971.jpg",
    "glow_crater":    "opta_bg_glow_crater_1795900967593.jpg",
    "reactor_row":    "opta_bg_reactor_row_1795900984895.jpg",
    "neon_strip":     "opta_bg_neon_strip_1795900932321.jpg",
    "static_fields":  "opta_bg_static_fields_1795900968394.jpg",
    "sewer_delta":    "opta_bg_sewer_delta_1795900932782.jpg",
    "flesh_farms":    "opta_bg_flesh_farms_1795900964421.jpg",
    "fungal_bog":     "opta_bg_fungal_bog_1795900934397.jpg",
    "bloat_marsh":    "opta_bg_bloat_marsh_1795900951824.jpg",
}

PW, PH = 1200, 675       # True pixel-art resolution (upscaled 2x NEAREST -> 2400x1350)
TW, TH = 2400, 1350
GROUND_PX = 450


def fit_cover(im, w, h):
    sw, sh = im.size
    sc = max(w / float(sw), h / float(sh))
    nw, nh = int(round(sw * sc)), int(round(sh * sc))
    rs = im.resize((nw, nh), Image.Resampling.BILINEAR)
    x0, y0 = (nw - w) // 2, (nh - h) // 2
    return rs.crop((x0, y0, x0 + w, y0 + h))


def scrub_road_lines_and_red_tint(im_px, cool_tint=False):
    """Removes faint horizontal pale lane dashes & warm reddish stain in the lower 36% floor
    on reactor_row and static_fields so they read as pure dark concrete / scorched basalt."""
    w, h = im_px.size
    px = im_px.load()
    y_start = int(h * 0.65)
    for y in range(y_start, h):
        # Compute median luminance of row to catch pale horizontal lane-mark pixels
        row_vals = sorted(px[x, y][0] + px[x, y][1] + px[x, y][2] for x in range(0, w, 4))
        med_sum = row_vals[len(row_vals) // 2]
        for x in range(w):
            r, g, b = px[x, y]
            # Suppress reddish/pinkish ground stain inherited from outskirts style ref
            if cool_tint and r > g + 4:
                r = max(0, int((g * 0.88 + b * 0.12)))
            # Suppress pale horizontal road line markings
            if (r + g + b) > med_sum + 48 and abs(r - g) < 22:
                # Sample vertical neighbor 9px away
                ny = y - 9 if y - 9 >= y_start else min(h - 1, y + 9)
                nr, ng, nb = px[x, ny]
                if cool_tint and nr > ng + 4:
                    nr = int(ng * 0.88 + nb * 0.12)
                r, g, b = int(r * 0.25 + nr * 0.75), int(g * 0.25 + ng * 0.75), int(b * 0.25 + nb * 0.75)
            px[x, y] = (r, g, b)
    return im_px


def build_food_court_pixel_arena():
    """Combines main's atmospheric magenta-skylight ruined mall atrium (upper 64%) with a crisp,
    non-stretched Option A dark cracked checkerboard mall tile floor (lower 36%)."""
    raw = subprocess.check_output(["git", "show", "main:assets/sprites/env/bg_food_court.webp"])
    src = Image.open(io.BytesIO(raw)).convert("RGB")
    base = fit_cover(src, PW, PH)
    px = base.load()
    rng = random.Random(4040)

    horizon_y = int(PH * 0.645)  # y = 435 (matches ground=450 on 1350 -> 225px from bottom = y 450)
    floor_h = PH - horizon_y

    for y in range(horizon_y, PH):
        t = (y - horizon_y + 1.0) / float(floor_h)  # 0.004 at horizon -> 1.0 at bottom
        # Perspective depth z = 1 / (0.18 + 0.82 * t)
        z = 1.0 / (0.16 + 0.84 * t)
        tile_row = int(z * 5.2)
        # Atmospheric fog fade near horizon + dark vignette near bottom edge
        shade = 0.55 + 0.45 * math.sin(min(1.0, t * 1.25) * math.pi * 0.5)
        bottom_crush = 1.0 - 0.52 * max(0.0, (t - 0.72) / 0.28)
        for x in range(PW):
            u = (x - PW * 0.5) / (PW * (0.22 + 0.88 * t))
            tile_col = int(math.floor(u * 9.0))
            in_u = abs((u * 9.0) - math.floor(u * 9.0))
            in_v = abs((z * 5.2) - math.floor(z * 5.2))
            grout = (in_u < 0.045) or (in_v < 0.065)

            checker = (tile_row + tile_col) & 1
            if grout:
                tr, tg, tb = 14, 17, 23
            elif checker:
                tr, tg, tb = 34, 41, 50
            else:
                tr, tg, tb = 23, 29, 38

            # Blend subtle magenta/cyan skylight reflection & grime from original x column near center
            orig_r, orig_g, orig_b = px[x, horizon_y - 3]
            if orig_r > 70 and orig_r > orig_g + 20 and t < 0.55:
                refl = (1.0 - t / 0.55) * 0.26
                tr = int(tr * (1.0 - refl) + orig_r * 0.55 * refl)
                tg = int(tg * (1.0 - refl) + orig_g * 0.45 * refl)
                tb = int(tb * (1.0 - refl) + orig_b * 0.60 * refl)

            # Fine deterministic pixel grit & cracks
            h_val = ((x * 73856093) ^ (y * 19349663)) & 0xFF
            if h_val < 14:
                tr, tg, tb = max(8, tr - 10), max(10, tg - 10), max(14, tb - 10)
            elif h_val > 246:
                tr, tg, tb = tr + 7, tg + 8, tb + 9

            mul = shade * bottom_crush
            px[x, y] = (
                max(0, min(255, int(tr * mul))),
                max(0, min(255, int(tg * mul))),
                max(0, min(255, int(tb * mul))),
            )

    # Scatter a few dark mossy cracks & rubble clusters near the horizon seam (horizon_y - 2 .. horizon_y + 10)
    d = ImageDraw.Draw(base)
    for _ in range(95):
        cx = rng.randint(10, PW - 10)
        cy = rng.randint(horizon_y - 2, horizon_y + 14)
        rw = rng.randint(3, 14)
        rh = rng.randint(1, 3)
        d.rectangle([cx, cy, cx + rw, cy + rh], fill=(13, 16, 20))
    for _ in range(42):
        # Jagged pixel floor cracks
        cx = rng.randint(30, PW - 30)
        cy = rng.randint(horizon_y + 12, PH - 25)
        steps = rng.randint(8, 22)
        for _s in range(steps):
            if 0 <= cx < PW and horizon_y <= cy < PH:
                px[cx, cy] = (11, 13, 17)
            cx += rng.choice([-2, -1, 1, 2])
            cy += rng.choice([0, 1, 1])

    return base


def crunch_arena_to_pixel_grid(im_rgb):
    """Snaps a 1200x675 grimdark vista into crisp Option A 64-color pixel-painted clusters."""
    sharp = im_rgb.filter(ImageFilter.UnsharpMask(radius=0.8, percent=55, threshold=2))
    quant = sharp.quantize(colors=64, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    # Blend 82% crisp quantized clusters + 18% sharp RGB so atmospheric night skies stay banding-free
    # while silhouettes, rocks, and ground cracks have crisp pixel-cluster edges!
    return Image.blend(sharp, quant, 0.80)


def main():
    os.makedirs(OPTA_SRC, exist_ok=True)
    thumbs = []
    dest_order = [
        "outskirts", "junk_bazaar", "drive_in", "food_court",
        "rust_flats", "scrap_mountain", "tank_graveyard", "smelter_pits",
        "glow_crater", "reactor_row", "neon_strip", "static_fields",
        "sewer_delta", "flesh_farms", "fungal_bog", "bloat_marsh",
    ]

    print("1. Building all 16 Option A grimdark pixel-painted combat arena backdrops...")
    for dest in dest_order:
        if dest == "food_court":
            px_arena = build_food_court_pixel_arena()
        else:
            src_jpg = os.path.join(BRAIN, ARENA_FILES[dest])
            raw_im = Image.open(src_jpg).convert("RGB")
            px_arena = fit_cover(raw_im, PW, PH)
            if dest in ("reactor_row", "static_fields"):
                px_arena = scrub_road_lines_and_red_tint(px_arena, cool_tint=True)

        px_crunched = crunch_arena_to_pixel_grid(px_arena)
        px_crunched.save(os.path.join(OPTA_SRC, f"bg_{dest}.png"), "PNG")

        # Upscale 2x NEAREST -> 2400x1350 so every 2x2 texel block is a razor-sharp pixel!
        final_2400 = px_crunched.resize((TW, TH), Image.Resampling.NEAREST)
        final_2400.save(os.path.join(ENV_DIR, f"bg_{dest}.webp"), "WEBP", quality=94, method=4)
        thumbs.append((dest, px_crunched.resize((440, 248), Image.Resampling.NEAREST)))
        print(f"  bg_{dest:16s} -> 1200x675 pixel grid -> 2400x1350 WebP")

    print("2. Building all 4 Option A Hub & Menu Backdrops (1:1 crisp pixel art)...")
    wm_src = Image.open(os.path.join(BRAIN, "opta_world_map_1795900973380.jpg")).convert("RGB")
    wm_fit = fit_cover(wm_src, 618, 600).filter(ImageFilter.UnsharpMask(radius=0.7, percent=60, threshold=2))
    wm_px = wm_fit.quantize(colors=48, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    wm_px.save(os.path.join(OPTA_SRC, "world_map.png"), "PNG")
    wm_px.save(os.path.join(ENV_DIR, "world_map.png"), "PNG")

    for hub_name in ["production", "wasteland", "smokehouse"]:
        raw_bytes = subprocess.check_output(["git", "show", f"main:assets/sprites/env/{hub_name}.png"])
        him = Image.open(io.BytesIO(raw_bytes)).convert("RGB")
        him.save(os.path.join(OPTA_SRC, f"{hub_name}.png"), "PNG")
        him.save(os.path.join(ENV_DIR, f"{hub_name}.png"), "PNG")
        print(f"  {hub_name:18s} -> {him.width}x{him.height} (1:1 grimdark pixel art)")

    print("3. Updating data/art_manifest.gd for backdrops...")
    manifest_path = os.path.join(ROOT, "data", "art_manifest.gd")
    txt = open(manifest_path, encoding="utf-8").read()
    for dest in dest_order:
        pat = re.compile(rf'^\t"bg_{re.escape(dest)}":\s*\{{.*$', re.M)
        new_line = (
            f'\t"bg_{dest}": {{"path": "res://assets/sprites/env/bg_{dest}.webp", '
            f'"size": Vector2({TW}, {TH}), "scale": 0.748, "ground": {GROUND_PX}, "origin": Vector2(0, 0)}},'
        )
        txt = pat.sub(lambda _m, ln=new_line: ln, txt)

    hub_lines = {
        "bg_world_map":  '\t"bg_world_map": {"path": "res://assets/sprites/env/world_map.png", "size": Vector2(618, 600), "scale": S, "origin": Vector2(0, 0)},',
        "bg_production": '\t"bg_production": {"path": "res://assets/sprites/env/production.png", "size": Vector2(618, 600), "scale": S, "origin": Vector2(0, 0)},',
        "bg_wasteland":  '\t"bg_wasteland": {"path": "res://assets/sprites/env/wasteland.png", "size": Vector2(1281, 720), "scale": S, "origin": Vector2(0, 0)},',
        "bg_smokehouse": '\t"bg_smokehouse": {"path": "res://assets/sprites/env/smokehouse.png", "size": Vector2(1281, 720), "scale": S, "origin": Vector2(0, 0)},',
    }
    for k, new_ln in hub_lines.items():
        txt = re.sub(rf'^\t"{re.escape(k)}":\s*\{{.*$', new_ln, txt, flags=re.M)
    open(manifest_path, "w", encoding="utf-8", newline="\n").write(txt)

    qa = Image.new("RGB", (4 * 452 + 16, 4 * 260 + 16), (14, 13, 16))
    for idx, (_d, th_im) in enumerate(thumbs):
        qa.paste(th_im, (12 + (idx % 4) * 452, 12 + (idx // 4) * 260))
    qa_out = os.path.join(BRAIN, "scratch", "qa_opta_step1_arenas.png")
    qa.save(qa_out, "PNG")
    print("Saved QA sheet:", qa_out)


if __name__ == "__main__":
    main()
