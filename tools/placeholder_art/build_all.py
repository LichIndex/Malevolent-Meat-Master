"""Regenerates every placeholder asset in the Godot project.

    python3 tools/placeholder_art/build_all.py

Replacing art does NOT require this script: drop new PNGs over the old ones
(or point data/art_manifest.gd at new files). See ART_GUIDE.md.
"""
import os
import sys
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
SPR = os.path.join(ROOT, "assets", "sprites")

import characters
import enemies
import fx_items
import environment
import ui
import font
import sfx


def out(rel):
    p = os.path.join(SPR, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    return p


def main():
    characters.pigman_sheet().save(out("player/pigman_body.png"))
    characters.arm_sheet().save(out("player/pigman_arm.png"))

    for name, sh in enemies.all_enemy_sheets().items():
        sh.save(out(f"enemies/{name}.png"))

    fx_items.flame_particle().save(out("fx/flame.png"))
    fx_items.smoke_particle().save(out("fx/smoke.png"))
    fx_items.ember().save(out("fx/ember.png"))
    fx_items.burn_frames().save(out("fx/burn.png"))
    fx_items.pilot_frames().save(out("fx/pilot.png"))
    fx_items.glow().save(out("fx/glow.png"))
    fx_items.shield_bubble().save(out("fx/shield.png"))
    fx_items.scorch().save(out("fx/scorch.png"))
    fx_items.splat().save(out("fx/splat.png"))
    fx_items.ash_cloud().save(out("fx/ash.png"))

    fx_items.meat_frames().save(out("pickups/meat.png"))
    fx_items.crate().save(out("pickups/crate.png"))
    fx_items.wagon_sheet().save(out("env/meat_wagon.png"))

    environment.wasteland().save(out("env/wasteland.png"))
    environment.smokehouse().save(out("env/smokehouse.png"))

    for k in fx_items.ICON_KINDS:
        ic = fx_items.icon(k)
        if isinstance(ic, Image.Image):
            ic.save(out(f"ui/icon_{k}.png"))
        else:
            ic.save(out(f"ui/icon_{k}.png"))

    S = ui.UI_SCALE
    ui.panel().save(out("ui/panel.png"), S)
    ui.inset().save(out("ui/inset.png"), S)
    for st in ("normal", "hover", "pressed", "disabled"):
        ui.button(st).save(out(f"ui/button_{st}.png"), S)
    ui.slot().save(out("ui/slot.png"), S)
    ui.tooltip().save(out("ui/tooltip.png"), S)
    ui.cursor().save(out("ui/cursor.png"), 2)

    # project icon: the pig's mug
    body = characters.pigman_body().im.crop((14, 0, 48, 30))
    icon = Image.new("RGBA", (34, 34), (42, 22, 20, 255))
    icon.alpha_composite(body, (0, 4))
    icon.resize((136, 136), Image.NEAREST).crop((4, 4, 132, 132)).save(os.path.join(ROOT, "icon.png"))

    os.makedirs(os.path.join(ROOT, "assets", "fonts"), exist_ok=True)
    font.build(os.path.join(ROOT, "assets", "fonts", "gristle.ttf"))
    sfx.build(os.path.join(ROOT, "assets", "audio"))
    print("assets written to", SPR)


if __name__ == "__main__":
    main()
