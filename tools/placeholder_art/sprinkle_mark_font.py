"""Builds assets/fonts/sprinkle_mark.ttf: one pixel glyph, U+25C6 (black
diamond), used as the Energy Sprinkles mark. Same metrics as gristle.ttf
(1000 UPM, 100-unit pixels, cap height 700) so it sits on the same baseline.
    python3 tools/placeholder_art/sprinkle_mark_font.py assets/fonts/sprinkle_mark.ttf"""
import sys
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen

PX = 100
ROWS = [  # top row first, 7 x 7
    "...X...",
    "..XXX..",
    ".XXXXX.",
    "XXXXXXX",
    ".XXXXX.",
    "..XXX..",
    "...X...",
]

def glyph_from(rows):
    pen = TTGlyphPen(None)
    h = len(rows)
    for r, line in enumerate(rows):
        y0 = (h - 1 - r) * PX
        x = 0
        while x < len(line):
            if line[x] == "X":
                x1 = x
                while x1 < len(line) and line[x1] == "X":
                    x1 += 1
                pen.moveTo((x * PX, y0)); pen.lineTo((x * PX, y0 + PX))
                pen.lineTo((x1 * PX, y0 + PX)); pen.lineTo((x1 * PX, y0)); pen.closePath()
                x = x1
            else:
                x += 1
    return pen.glyph()

def empty():
    return TTGlyphPen(None).glyph()

fb = FontBuilder(1000, isTTF=True)
fb.setupGlyphOrder([".notdef", "space", "sparkle"])
fb.setupCharacterMap({0x20: "space", 0x25C6: "sparkle"})
fb.setupGlyf({".notdef": empty(), "space": empty(), "sparkle": glyph_from(ROWS)})
fb.setupHorizontalMetrics({".notdef": (600, 0), "space": (600, 0), "sparkle": (800, 0)})
fb.setupHorizontalHeader(ascent=800, descent=-300)
fb.setupNameTable({"familyName": "Sprinkle Mark", "styleName": "Regular"})
fb.setupOS2(sTypoAscender=800, sTypoDescender=-300, usWinAscent=800, usWinDescent=300, sCapHeight=700, sxHeight=500)
fb.setupPost()
fb.save(sys.argv[1])
print("wrote", sys.argv[1])
