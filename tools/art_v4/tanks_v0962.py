#!/usr/bin/env python3
"""v0.9.62: the roof tanks, one look a fuel, cut from the seven four-tank assemblies in
art_src/tanks_v0962/ (each 560 x 209, mounted at (395, 226) of the truck's 1448 x 1086 picture).

The game racks one to four tanks and each can hold a different fuel, so an assembly is not used
whole: from each, its first tank (a full-height slice, rail and all) and its left end (the pipes and
the gauge) are saved. The rig lines the tanks up from the pig leftward, each in its fuel's look, and
puts the left end of the last one's fuel on the row's end.

Saved at SS times the size on screen, as the truck is (tools/art_v4/pig_v0961.py).

    python3 tools/art_v4/tanks_v0962.py      # writes assets/sprites/rig/roof_*.png, prints the manifest lines
"""
import os
import numpy as np
from PIL import Image
import pig_v0961 as P

SRC = os.path.join(P.ROOT, "art_src", "tanks_v0962")
RIG = os.path.join(P.ROOT, "assets", "sprites", "rig")
MOUNT = (395, 226)                    # the assembly's top-left in the truck's picture
ROW_RIGHT = 522                       # where the row's right end sits, in the assembly's px (nearest the pig)
# fuel: (file, the first tank's left and right edge in the assembly's px)
TANKS = {
    "fuel_fryer": ("01_deep_fry_drum.png", 97, 199),
    "fuel_napalm": ("02_bog_gas_fermenter.png", 113, 215),
    "fuel_lard": ("03_tallow_drums.png", 112, 226),
    "fuel_thermite": ("04_crucible_furnace.png", 108, 234),
    "fuel_ion": ("05_capacitor_stack.png", 103, 205),
    "fuel_hooch": ("06_copper_moonshine_still.png", 88, 213),
    "fuel_rad": ("07_glow_vat.png", 105, 225),
}


def main():
    lines = []
    for fuel, (name, x0, x1) in TANKS.items():
        a = np.asarray(Image.open(os.path.join(SRC, name)).convert("RGBA")).copy()
        short = fuel.replace("fuel_", "")
        tank = P.shrink(a[:, x0:x1], P.TK, 70)
        cap = P.shrink(a[:, :x0], P.TK, 70)
        tank.save(os.path.join(RIG, "roof_tank_%s.png" % short))
        cap.save(os.path.join(RIG, "roof_cap_%s.png" % short))
        # the valve: the top of the tank's dome, mid-width (where the fuel line leaves)
        al = np.asarray(tank)[..., 3] > 60
        cx = tank.width // 2
        top = int(np.argmax(al[:, cx]))
        lines.append('\t"roof_tank_%s": {"path": "res://assets/sprites/rig/roof_tank_%s.png", "size": Vector2(%d, %d), "scale": %s, "origin": Vector2(0, 0), "points": {"valve": Vector2(%d, %d)}},'
            % (short, short, tank.width, tank.height, 1.0 / P.SS, cx, top + 6))
        lines.append('\t"roof_cap_%s": {"path": "res://assets/sprites/rig/roof_cap_%s.png", "size": Vector2(%d, %d), "scale": %s, "origin": Vector2(0, 0)},'
            % (short, short, cap.width, cap.height, 1.0 / P.SS))
    print("\n".join(lines))
    # where the row sits, from the pig's feet, in screen px
    print("# ROOF_ROW_RIGHT (screen px from his feet): (%.1f, %.1f)" % ((MOUNT[0] + ROW_RIGHT - P.PIG_SPOT[0]) * P.TRUCK_SHOWN, (MOUNT[1] - P.PIG_SPOT[1]) * P.TRUCK_SHOWN))


if __name__ == "__main__":
    main()
