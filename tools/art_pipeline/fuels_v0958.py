#!/usr/bin/env python3
"""v0.9.58: an icon for every fuel, cut from one hand-made sheet (art_src/fuels_v0958/sheet.png), with the
v0.9.52 icon cutter. The eighth (a plain jerrycan) is the icon of a tank with no particular fuel.
    python3 tools/art_pipeline/fuels_v0958.py"""
import os
from PIL import Image
import icons_v0952 as I

SRC = os.path.join(I.ROOT, "art_src", "fuels_v0958")
NAMES = ["icon_fuel_lard", "icon_fuel_fryer", "icon_fuel_napalm", "icon_fuel_hooch",
         "icon_fuel_ion", "icon_fuel_rad", "icon_fuel_thermite", "icon_fuel"]


def main():
    native = os.path.join(SRC, "native")
    os.makedirs(native, exist_ok=True)
    I.SHEETS["fuels"] = (4, 2, NAMES)
    I.cut(os.path.join(SRC, "sheet.png"), "fuels", native)
    for id in NAMES:
        im = Image.open(os.path.join(native, id + ".png"))
        k = (I.ICON - 4) / float(max(im.size))
        small = I.shrink(im, max(1, round(im.width * k)), max(1, round(im.height * k)))
        out = Image.new("RGBA", (I.ICON, I.ICON), (0, 0, 0, 0))
        out.alpha_composite(small, ((I.ICON - small.width) // 2, (I.ICON - small.height) // 2))
        out.save(os.path.join(I.OUT, id + ".png"))
    print("fuel icons: %d written" % len(NAMES))


if __name__ == "__main__":
    main()
