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
import art_v2


def out(rel):
    p = os.path.join(SPR, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    return p


def main():
    # v0.2: tanks are separate sprites, the arm is a bare wand with parts bolted on
    characters.pigman_sheet(tanks=False).save(out("player/pigman_body.png"))
    art_v2.arm_sheet().save(out("player/pigman_arm.png"))
    art_v2.hands().save(out("player/pigman_hands.png"))
    for k in ("pinhole", "bell", "fan", "blower", "shower"):
        art_v2.nozzle(k).save(out(f"parts/nozzle_{k}.png"))
    for k in ("tape", "radiator", "cryo"):
        art_v2.shroud(k).save(out(f"parts/shroud_{k}.png"))
    for k in ("hand", "bilge", "turbo"):
        art_v2.pump(k).save(out(f"parts/pump_{k}.png"))
    for k in ("spark", "flare", "arc"):
        art_v2.igniter(k).save(out(f"parts/igniter_{k}.png"))
    for k in ("sock", "charcoal", "centrifuge"):
        art_v2.filt(k).save(out(f"parts/filter_{k}.png"))
    for k in ("strap", "twin", "triple"):
        art_v2.chassis(k).save(out(f"parts/chassis_{k}.png"))
    for k in ("lard", "napalm", "thermite", "ion", "hooch"):
        art_v2.tank(k).save(out(f"tanks/tank_{k}.png"))
        art_v2.still(k).save(out(f"stills/still_{k}.png"))
    for k in ("long", "short", "hairless", "mutant"):
        art_v2.cat_sheet(k).save(out(f"cats/cat_{k}.png"))
    art_v2.truck_sheet().save(out("env/food_truck.png"))
    art_v2.world_map().save(out("env/world_map.png"))
    art_v2.production().save(out("env/production.png"))
    for k in art_v2.V2_ICONS:
        ic = art_v2.icon(k)
        if isinstance(ic, Image.Image):
            ic.save(out(f"ui/icon_{k}.png"))
        else:
            ic.save(out(f"ui/icon_{k}.png"))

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
    art_v2.spot_frame().save(out("ui/spot.png"), S)

    # project icon: the pig's mug
    body = characters.pigman_body().im.crop((14, 0, 48, 30))
    icon = Image.new("RGBA", (34, 34), (42, 22, 20, 255))
    icon.alpha_composite(body, (0, 4))
    icon.resize((136, 136), Image.NEAREST).crop((4, 4, 132, 132)).save(os.path.join(ROOT, "icon.png"))

    os.makedirs(os.path.join(ROOT, "assets", "fonts"), exist_ok=True)
    font.build(os.path.join(ROOT, "assets", "fonts", "gristle.ttf"))
    sfx.build(os.path.join(ROOT, "assets", "audio"))
    # The placeholders are drawn low-res; the game expects HD canvases (see
    # "size" in data/art_manifest.gd), so blow them up with nearest-neighbour.
    sys.path.insert(0, os.path.join(ROOT, "tools", "art_pipeline"))
    import manifest as art_manifest
    n = art_manifest.upscale_to_manifest(verbose=False)
    print("assets written to", SPR, "(%d upscaled to HD canvas sizes)" % n)


if __name__ == "__main__":
    main()
