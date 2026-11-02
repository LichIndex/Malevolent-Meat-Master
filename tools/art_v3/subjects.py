"""Asset drawings for the v3 art pass. Every function returns (layers, w, h) in the
asset's own frame coordinates, matching data/art_manifest.gd sizes and anchors."""
from engine import Material as M, Layer as L

# ----------------------------------------------------------------- materials
MAT = {
    "pig":       M("#e9a3a1"),
    "pig_dark":  M("#c9787f"),
    "snout":     M("#f0b0aa"),
    "apron":     M("#ddd2b6", kind="cloth"),
    "blood":     M("#8e2420", kind="paint"),
    "shirt":     M("#7a7240", kind="cloth"),
    "pants":     M("#4f4a3a", kind="cloth"),
    "leather":   M("#6d4630"),
    "boot":      M("#3f2f28"),
    "steel":     M("#8d96a3", kind="metal", spec=0.55, rough=18),
    "steel_dk":  M("#59606c", kind="metal", spec=0.4, rough=14),
    "rust":      M("#9c5631", kind="metal", spec=0.15),
    "brass":     M("#c9a043", kind="metal", spec=0.7, rough=22),
    "copper":    M("#c0683a", kind="metal", spec=0.6, rough=20),
    "iron":      M("#3d3b44", kind="metal", spec=0.35, rough=12),
    "rubber":    M("#3b3331"),
    "tape":      M("#9a9a92", kind="cloth"),
    "lens":      M("#79d4df", kind="glass", spec=0.9, rough=30),
    "eye_white": M("#efe7d2", kind="paint"),
    "eye_red":   M("#c33a2e", kind="paint"),
    "teeth":     M("#ece2c2", kind="paint"),
    "mouth":     M("#3a1418", kind="paint"),
    "zomb":      M("#8fae4c"),
    "zomb_dk":   M("#62803a"),
    "rag":       M("#6f5f44", kind="cloth"),
    "yellow_eye": M("#f2d84a", kind="glass", spec=0.6, rough=20),
    "fire":      M("#ffb12e", kind="emissive", glow="#ff6a2a"),
    "fire_core": M("#fff1b0", kind="emissive", glow="#ffb43b"),
    "lard":      M("#ecc56c", kind="goo", spec=0.6, rough=16),
    "wood":      M("#8a5a36"),
    "wood_dk":   M("#5e3b24"),
    "cat_orange": M("#da843c"),
    "cat_cream": M("#f1d6a6"),
    "cat_nose":  M("#e58a8a", kind="paint"),
    "green_eye": M("#8fe06a", kind="glass", spec=0.7, rough=24),
    "cash":      M("#6fae4a", kind="cloth"),
    "cash_dk":   M("#3f7a34", kind="paint"),
    "meat":      M("#9a4a2c"),
    "glaze":     M("#c25a2a", kind="goo", spec=0.7, rough=14),
    "bone":      M("#efe3c4"),
    "red_label": M("#b33a2c", kind="cloth"),
    "grease":    M("#6b5a2a", kind="goo", spec=0.5),
}


def ink(svg):
    return L(svg, MAT["mouth"], kind="ink", cast=False, lines=False)


# ----------------------------------------------------------------- shambler (32x32, feet 16,31, faces left)
def shambler(frame=0):
    sw = [0, 1, 0, -1][frame]          # walk sway
    lg = [0, 2, 0, -2][frame]          # leg stride
    layers = [
        # far arm (behind body)
        L(f'<path d="M19 13 C 16 16, 13 19, {10 + sw} 22 L {12 + sw} 23.5 C 15 20, 18 17, 21 15 Z"/>', MAT["zomb_dk"]),
        L(f'<ellipse cx="{10.5 + sw}" cy="23" rx="2" ry="1.6"/>', MAT["zomb_dk"]),
        # far leg
        L(f'<path d="M18 21 L {19 + lg} 29 L {21.5 + lg} 31 L {17 + lg} 31 L {16.5 + lg} 29 L 15.5 22 Z"/>', MAT["zomb_dk"]),
        # hunched torso
        L('<path d="M10 14 C 12 9, 20 8, 23 12 C 26 16, 25 22, 21 24 C 17 26, 12 24, 11 20 Z"/>', MAT["zomb"]),
        # ragged shirt
        L('<path d="M11.5 17 C 14 15, 21 15, 24.5 17 C 25 21, 23 24, 21 24.5 L 20 23 L 18.5 25 L 17 23.4 L 15 25 L 14 23 L 12.6 24 C 11.6 22, 11 19, 11.5 17 Z"/>', MAT["rag"]),
        # near leg
        L(f'<path d="M14 22 L {12 - lg} 29.5 L {9.5 - lg} 31 L {14 - lg} 31 L {15 - lg} 29.5 L 17.5 23 Z"/>', MAT["zomb"]),
        # head jutting forward-left
        L('<path d="M3.5 11 C 3 6.5, 7 4, 11 4.5 C 15 5, 16 8.5, 15 11.5 C 14 14, 10 15.5, 7 15 C 5 14.6, 3.8 13, 3.5 11 Z"/>', MAT["zomb"]),
        # hanging jaw
        L('<path d="M4.5 13.5 C 6 13, 11 13.5, 13 14 C 12.5 17, 9 18.5, 6 17.8 C 4.6 17.4, 4 15.5, 4.5 13.5 Z"/>', MAT["zomb_dk"]),
        L('<path d="M5 13.6 C 7 13.4, 10.5 13.7, 12.2 14.1 C 11.6 15.6, 9 16.4, 6.4 16 C 5.4 15.6, 5 14.6, 5 13.6 Z"/>', MAT["mouth"], kind="paint", lines=False),
        L('<path d="M5.4 13.6 L 6 15 L 6.8 13.7 L 7.6 15.2 L 8.4 13.8 L 9.3 15 L 10 13.9 L 10.9 14.9 L 11.5 14.1 Z"/>', MAT["teeth"], kind="paint", lines=False),
        # bulging eye + brow
        L('<circle cx="7.6" cy="9" r="2.3"/>', MAT["yellow_eye"]),
        ink('<circle cx="7" cy="9.2" r="0.8"/><path d="M4.8 6.6 L 10.5 7.4" stroke="#fff" stroke-width="0.7" fill="none"/>'),
        # near arm dangling forward
        L(f'<path d="M15.5 12.5 C 12 15, 9 18, {6 + sw} 22 L {8 + sw} 23.4 C 11 19.5, 14 17, 18 15 Z"/>', MAT["zomb"]),
        L(f'<path d="M{5 + sw} 22 l 2.6 -0.8 l 1 2.2 l -1.4 1.6 l -0.8 -1 l -0.9 1.1 l -0.8 -1.2 Z"/>', MAT["zomb"]),
        # stitches / wounds
        ink('<path d="M19 11 l 2 1.4 M19.6 10.5 l -0.6 1.6 M20.8 11.2 l -0.6 1.6" stroke="#fff" stroke-width="0.45" fill="none"/>'),
    ]
    return layers, 32, 32


# ----------------------------------------------------------------- pig butcher body (48x48, feet 23,47, faces right)
def pig_body(frame=0):
    blink = frame == 1
    L_ = []
    # legs + boots
    L_ += [
        L('<path d="M17 37 L 17.5 44 L 22.5 44 L 23 37 Z"/>', MAT["pants"]),
        L('<path d="M24.5 37 L 25 44 L 30 44 L 30.5 37 Z"/>', MAT["pants"]),
        L('<path d="M16 43.5 C 16 42.5, 23 42.5, 23.5 43.5 L 24 47 L 15.5 47 Z"/>', MAT["boot"]),
        L('<path d="M24.2 43.5 C 24.5 42.5, 31 42.5, 31.5 43.5 L 33 47 L 24 47 Z"/>', MAT["boot"]),
    ]
    # barrel torso + shirt
    L_ += [
        L('<path d="M14 27 C 14 21, 19 19.5, 25 19.5 C 31 19.5, 35 22, 35 28 C 35 34, 33 39, 25 39.5 C 17 39.5, 14 34, 14 27 Z"/>', MAT["shirt"]),
        # rolled sleeve stump on the near shoulder (gun arm attaches here)
        L('<ellipse cx="25.5" cy="24.5" rx="4" ry="3.6"/>', MAT["shirt"]),
        # apron
        L('<path d="M17.5 25 C 20 24, 30 24, 33 25.5 L 33.5 33 C 33.5 38, 31 42, 25 42 C 19 42, 16.8 38, 17 33 Z"/>', MAT["apron"]),
        L('<path d="M20 30 c 2 -1, 3 1, 2 3 c -1 2, -3 1, -2.4 -0.6 Z M27 36 c 1.5 -0.6, 2.5 0.8, 1.4 2 c -1 0.8, -2 0, -1.4 -2 Z M29.5 29 c 1 0, 1.2 1.2, 0.4 1.6 Z"/>', MAT["blood"], kind="paint", lines=False),
        L('<path d="M18 25.2 L 20 20.5 L 21.6 21 L 19.8 25.4 Z M32.6 25.6 L 31.8 21 L 30.2 21.2 L 31 25.6 Z"/>', MAT["leather"], dome=0.8),
        L('<path d="M16.6 32 L 34 32 L 34 33.8 L 16.6 33.8 Z"/>', MAT["leather"], dome=0.9),
        L('<rect x="23.6" y="31.6" width="2.6" height="2.6" rx="0.4"/>', MAT["brass"]),
    ]
    # head
    L_ += [
        L('<path d="M19 9 C 17.5 5, 19 2.5, 21 2.5 C 22.5 3, 23 6, 22.5 8.5 Z"/>', MAT["pig_dark"]),          # far ear
        L('<path d="M17 14 C 17 7.5, 22 5, 27 5 C 32 5, 35.5 8, 35.5 13.5 C 35.5 19, 31.5 22.5, 26 22.5 C 20.5 22.5, 17 19.5, 17 14 Z"/>', MAT["pig"]),
        L('<path d="M24 7 C 24.5 3, 27.5 1.2, 30 2 C 30.8 4, 29.5 7, 27.5 8.5 Z"/>', MAT["pig"]),              # near ear, floppy
        # goggles strapped on the forehead
        L('<path d="M17.4 8.8 C 22 7.4, 30 7.2, 35 8.6 L 35.2 10.2 C 30 8.9, 22 9, 17.4 10.4 Z"/>', MAT["leather"], dome=0.7),
        L('<circle cx="25.3" cy="8.6" r="2.3"/><circle cx="30.6" cy="8.6" r="2.3"/>', MAT["brass"]),
        L('<circle cx="25.3" cy="8.6" r="1.45"/><circle cx="30.6" cy="8.6" r="1.45"/>', MAT["lens"]),
        # snout
        L('<path d="M31 14.2 C 31 12, 33.5 11.3, 36 11.6 C 38.6 12, 39.3 14.6, 38.8 16.4 C 38.2 18.5, 35.5 19.4, 33.2 18.8 C 31.6 18.4, 31 16.4, 31 14.2 Z"/>', MAT["snout"]),
        ink('<ellipse cx="35.2" cy="15.2" rx="0.55" ry="0.9"/><ellipse cx="37.4" cy="15.1" rx="0.5" ry="0.85"/>'),
        # mouth, tusk, stubble
        ink('<path d="M28.2 20.2 C 30.5 21, 33 20.6, 34.6 19.4" stroke="#fff" stroke-width="0.55" fill="none"/>'),
        L('<path d="M32.4 19.8 L 33.4 17.6 L 34 19.9 Z"/>', MAT["teeth"], kind="paint", lines=False),
    ]
    if blink:
        L_.append(ink('<path d="M28 13 C 29 13.8, 30.6 13.8, 31.4 13" stroke="#fff" stroke-width="0.6" fill="none"/>'))
    else:
        L_ += [
            L('<ellipse cx="29.6" cy="12.8" rx="1.9" ry="1.6"/>', MAT["eye_white"], kind="paint"),
            L('<path d="M28 12.6 l 1 0.3 M30.8 13.6 l 0.6 0.5 M29 14.2 l 0.4 -0.6" stroke="#fff" stroke-width="0.3" fill="none"/>', MAT["eye_red"], kind="paint", lines=False),
            ink('<circle cx="30.1" cy="12.9" r="0.8"/>'),
        ]
    # scar across the far eye area + brow
    L_.append(ink('<path d="M21.5 11 L 25.5 15.4 M22.4 12.8 l 1.2 -0.9 M23.8 14.3 l 1.1 -0.9 M27.6 10.6 L 31.6 10.2" stroke="#fff" stroke-width="0.5" fill="none"/>'))
    return L_, 48, 48


# ----------------------------------------------------------------- arm + bare wand (48x24, pivot 7,11, faces right)
def pig_arm(frame=0):
    k = [0, -1, -0.5][frame]
    return [
        L(f'<path d="M{12 + k} 9.6 L {40 + k} 9.6 L {40 + k} 12.4 L {12 + k} 12.4 Z"/>', MAT["steel"], dome=1.6),
        L(f'<rect x="{37.6 + k}" y="9" width="2.6" height="4" rx="0.5"/>', MAT["steel_dk"], dome=1.2),
        L(f'<path d="M{14 + k} 12 L {18 + k} 12 L {17 + k} 17 L {14.4 + k} 17 Z"/>', MAT["rubber"], dome=1.2),   # grip
        # forearm from the shoulder pivot
        L(f'<path d="M3.5 9 C 6 6.8, 12 7.4, {15.5 + k} 9.5 L {15.5 + k} 13.6 C 12 14.6, 6 14.6, 3.5 13 Z"/>', MAT["pig"]),
        L(f'<path d="M3 8.6 C 5 6.6, 8 6.6, 9.4 7.4 L 9.4 14.2 C 8 14.8, 4.6 14.6, 3 13.4 Z"/>', MAT["shirt"]),   # rolled sleeve
    ], 48, 24


def pig_hands():
    return [
        L('<path d="M13.6 8.6 C 15 7.8, 17.2 8, 18 9.2 L 18.2 13.4 C 17 14.4, 14.8 14.4, 13.6 13.6 Z"/>', MAT["pig"]),
        ink('<path d="M15 9 L 15 13.6 M16.6 9 L 16.6 13.8" stroke="#fff" stroke-width="0.35" fill="none"/>'),
    ], 48, 24


# ----------------------------------------------------------------- parts used in the sample rig
def nozzle_bell():
    return [
        L('<path d="M0 3.6 L 4 3.6 L 9.6 0.4 L 10 0.4 L 10 11.6 L 9.6 11.6 L 4 8.4 L 0 8.4 Z"/>', MAT["brass"]),
        L('<ellipse cx="9.4" cy="6" rx="0.9" ry="5"/>', MAT["iron"], kind="flat", lines=False),
    ], 10, 12


def shroud_tape():
    return [
        L('<rect x="0.5" y="0.6" width="11" height="6.8" rx="1.2"/>', MAT["tape"], dome=2.4),
        ink('<path d="M3 0.8 L 2 7.2 M6.2 0.8 L 5.2 7.2 M9.4 0.8 L 8.4 7.2" stroke="#fff" stroke-width="0.3" fill="none"/>'),
        L('<path d="M10.6 6.6 L 12 8 L 10 8 Z"/>', MAT["tape"], kind="flat"),
    ], 12, 8


def pump_hand():
    return [
        L('<rect x="3.2" y="0" width="1.6" height="2.4"/>', MAT["steel_dk"]),
        L('<ellipse cx="4" cy="4.8" rx="3.2" ry="2.8"/>', MAT["eye_red"].__class__("#b8322a")),
        L('<rect x="1" y="6.6" width="6" height="1.2" rx="0.4"/>', MAT["steel"]),
    ], 8, 8


def igniter_spark():
    return [
        L('<rect x="0" y="1.2" width="3" height="2.6" rx="0.4"/>', MAT["eye_white"].__class__("#e8e4da")),
        L('<rect x="3" y="1.6" width="2.6" height="1.8"/>', MAT["steel"]),
        L('<rect x="5.6" y="2.1" width="1.2" height="0.8"/>', MAT["steel_dk"], kind="flat"),
    ], 7, 5


def filter_sock():
    return [
        L('<path d="M1.4 6.6 L 1.2 2 C 1.2 0.6, 5.8 0.6, 5.8 2 L 5.6 6.6 Z"/>', MAT["apron"]),
        L('<path d="M1.25 3 L 5.75 3 L 5.72 4 L 1.28 4 Z"/>', MAT["red_label"], kind="paint", lines=False),
    ], 7, 7


def tank_lard():
    return [
        L('<path d="M1 4 C 1 3, 2 2.4, 3 2.4 L 9 2.4 C 10 2.4, 11 3, 11 4 L 11 24.4 C 11 25, 10.4 25.6, 9.6 25.6 L 2.4 25.6 C 1.6 25.6, 1 25, 1 24.4 Z"/>', MAT["lard"].__class__("#c99a3e", kind="metal", spec=0.45)),
        L('<rect x="1" y="9" width="10" height="5" />', MAT["red_label"]),
        L('<rect x="4.6" y="0.4" width="2.8" height="2.4" rx="0.5"/>', MAT["steel_dk"]),
        L('<path d="M3 4 c 0.4 2, -0.4 3, 0.2 5 c 0.6 1.2, 1 -0.6, 0.9 -1.2 c -0.2 -1.4, 0.4 -2.4, 0.1 -3.8 Z M8.4 14 c 0.3 1.6, -0.2 2.6, 0.3 4 c 0.5 0.8, 0.8 -0.6, 0.6 -1.2 Z"/>', MAT["grease"], lines=False),
        ink('<path d="M2.6 11.5 L 9.4 11.5" stroke="#fff" stroke-width="0.4" fill="none"/>'),
    ], 12, 26


def chassis_strap():
    return [
        L('<path d="M12.6 2 L 13.6 2 L 13.6 24 L 12.6 24 Z"/>', MAT["iron"], dome=0.6),
        L('<path d="M1 7 L 13.4 6 L 13.4 8.2 L 1 9.2 Z M1 18 L 13.4 17 L 13.4 19.2 L 1 20.2 Z"/>', MAT["leather"], dome=0.8),
        L('<rect x="11.6" y="6.2" width="2" height="2" rx="0.3"/><rect x="11.6" y="17.2" width="2" height="2" rx="0.3"/>', MAT["brass"]),
    ], 14, 26


# ----------------------------------------------------------------- still: rendering kettle (36x40, feet 18,39)
def still_lard():
    return [
        L('<path d="M5 39 L 12 14 L 13.4 14 L 7.4 39 Z M31 39 L 24 14 L 22.6 14 L 28.6 39 Z"/>', MAT["iron"], dome=0.8),
        L('<path d="M17.3 39 L 17.6 12 L 18.4 12 L 18.7 39 Z"/>', MAT["iron"], dome=0.6),
        # fire
        L('<path d="M9 39 C 9 34, 12 33, 12.5 29 C 14 32, 15 31, 15.5 27 C 17.5 30, 19 30, 20 26 C 21 30, 23 31, 24 28.5 C 25 32, 27 34, 27 39 Z"/>', MAT["fire"], kind="emissive"),
        L('<path d="M12.5 39 C 12.5 36, 15 35, 15.6 32.5 C 17 35, 18.5 34.6, 19.4 31.5 C 20.4 34.6, 23 35.4, 23.5 39 Z"/>', MAT["fire_core"], kind="emissive"),
        # cauldron
        L('<path d="M5 15 C 5 13.6, 31 13.6, 31 15 C 31 24, 26 29.5, 18 29.5 C 10 29.5, 5 24, 5 15 Z"/>', MAT["iron"]),
        L('<ellipse cx="18" cy="15" rx="12.6" ry="2.4"/>', MAT["iron"], dome=1.0),
        L('<ellipse cx="18" cy="15.2" rx="11" ry="1.7"/>', MAT["lard"], lines=False),
        L('<circle cx="13" cy="14.6" r="1"/><circle cx="21.5" cy="15.4" r="0.8"/><circle cx="17" cy="13.4" r="1.4"/>', MAT["lard"]),
        # rim handles
        L('<path d="M3.4 16.6 C 2 16.6, 2 19.6, 3.6 19.8 L 5.4 19.2 L 5.4 18.2 L 4 18.4 Z M32.6 16.6 C 34 16.6, 34 19.6, 32.4 19.8 L 30.6 19.2 L 30.6 18.2 L 32 18.4 Z"/>', MAT["iron"]),
        # hanging chain + bar
        L('<rect x="10" y="10.8" width="16" height="1.4" rx="0.5"/>', MAT["steel_dk"]),
    ], 36, 40


# ----------------------------------------------------------------- long-haired cat (26x26, feet 13,25)
def cat_long(frame=0):
    paw = frame == 1
    layers = [
        L('<path d="M17 21 C 22 20, 24.6 15, 23 11 C 22.4 9.6, 21 10, 21.2 11.6 C 22.4 15, 20 18, 16.6 19 Z"/>', MAT["cat_orange"]),   # tail
        L('<path d="M6 25 C 4.4 20, 5.6 13.6, 9.6 12.4 C 13 11.4, 17 12.2, 18.6 15.6 C 20.4 19.6, 20 23.6, 19.4 25 Z"/>', MAT["cat_orange"]),  # body (fluffy)
        L('<path d="M9.4 17 C 11 15.6, 14 15.6, 15.6 17 C 16 20, 15 24, 12.5 25 C 10 24, 9 20, 9.4 17 Z"/>', MAT["cat_cream"]),  # chest fluff
        L('<path d="M5.2 8.6 L 5.8 1.6 L 10.4 5.6 Z M20.6 8.6 L 20 1.6 L 15.4 5.6 Z"/>', MAT["cat_orange"]),  # ears
        L('<path d="M6.4 7 L 6.6 3.4 L 9.2 5.8 Z M19.4 7 L 19.2 3.4 L 16.6 5.8 Z"/>', MAT["cat_nose"], kind="paint", lines=False),
        L('<path d="M4.2 10.4 C 4.2 5.6, 8.4 4.4, 12.9 4.4 C 17.4 4.4, 21.6 5.6, 21.6 10.4 C 21.6 14.6, 17.6 16.4, 12.9 16.4 C 8.2 16.4, 4.2 14.6, 4.2 10.4 Z"/>', MAT["cat_orange"]),  # head
        L('<path d="M3.6 12 L 1.8 13 L 3.8 13.4 L 2.6 14.8 L 4.8 14.2 Z M22.2 12 L 24 13 L 22 13.4 L 23.2 14.8 L 21 14.2 Z"/>', MAT["cat_orange"]),  # cheek tufts
        L('<path d="M9.4 12.4 C 10.6 11.4, 15.2 11.4, 16.4 12.4 C 16.2 14.8, 14.6 15.6, 12.9 15.6 C 11.2 15.6, 9.6 14.8, 9.4 12.4 Z"/>', MAT["cat_cream"]),  # muzzle
        L('<ellipse cx="9.2" cy="9.6" rx="1.7" ry="1.9"/><ellipse cx="16.6" cy="9.6" rx="1.7" ry="1.9"/>', MAT["green_eye"]),
        ink('<ellipse cx="9.3" cy="9.7" rx="0.45" ry="1.3"/><ellipse cx="16.7" cy="9.7" rx="0.45" ry="1.3"/>'),
        L('<path d="M12.1 12.2 L 13.7 12.2 L 12.9 13.2 Z"/>', MAT["cat_nose"], kind="paint", lines=False),
        ink('<path d="M12.9 13.2 L 12.9 13.9 M11.6 14.2 C 12.3 14.6, 12.9 14.2, 12.9 13.9 C 12.9 14.2, 13.5 14.6, 14.2 14.2 M7 3 l 1 -0.6 M8.6 4 l 0.4 -1 M18.6 3 l -1 -0.6 M17.2 4 l -0.4 -1" stroke="#fff" stroke-width="0.32" fill="none"/>'),
        # tabby stripes
        ink('<path d="M11.4 5 L 11.8 7 M12.9 4.6 L 12.9 6.8 M14.4 5 L 14 7" stroke="#fff" stroke-width="0.45" fill="none"/>'),
    ]
    if paw:
        layers.append(L('<path d="M17 17 C 18 13, 19 9, 21 6.6 C 22.4 5.6, 24 6.6, 23.4 8.4 C 22.4 11, 20.6 14.6, 19.2 18 Z"/>', MAT["cat_orange"]))
        layers.append(L('<ellipse cx="22.4" cy="7.2" rx="1.5" ry="1.3"/>', MAT["cat_cream"]))
    else:
        layers.append(L('<path d="M9 25 C 9 22.6, 11.8 22.4, 12.2 25 Z M13.6 25 C 14 22.4, 16.8 22.6, 16.8 25 Z"/>', MAT["cat_cream"]))
    return layers, 26, 26


# ----------------------------------------------------------------- icons (16x16)
def icon_cash():
    return [
        L('<path d="M1.5 5.4 L 13.4 3.6 L 14.6 10.4 L 2.6 12.4 Z"/>', MAT["cash"].__class__("#5d9a42", kind="cloth")),
        L('<path d="M1 7 L 13.6 6 L 14.2 12.8 L 1.6 13.8 Z"/>', MAT["cash"]),
        L('<ellipse cx="7.7" cy="9.9" rx="2.2" ry="2.1"/>', MAT["cash_dk"], kind="paint", lines=False),
        L('<path d="M5.6 6.6 L 6.2 13.4 L 7.6 13.3 L 7 6.5 Z"/>', MAT["red_label"].__class__("#d8c67a", kind="paint"), kind="paint", lines=False),
    ], 16, 16


def icon_flame():
    return [
        L('<path d="M8 15 C 3.4 15, 2.4 11, 3.6 8.4 C 4.4 9.8, 5.2 10, 5.4 9.2 C 5.6 6.4, 7.6 4, 7.4 1 C 10.4 3, 13.6 6.6, 13 10.4 C 12.6 13.4, 10.6 15, 8 15 Z"/>', MAT["fire"], kind="emissive"),
        L('<path d="M8 14.6 C 5.8 14.6, 5.2 12.6, 5.8 11.2 C 6.4 12, 7 12, 7.2 11.2 C 7.4 9.8, 8.4 8.6, 8.4 7.2 C 10 8.6, 11 10.4, 10.8 12 C 10.6 13.6, 9.4 14.6, 8 14.6 Z"/>', MAT["fire_core"], kind="emissive"),
    ], 16, 16


def icon_meat():
    return [
        L('<path d="M9 9.4 L 13 13.4 C 13.6 12.6, 14.8 12.8, 15 13.8 C 15.2 14.8, 14 15.4, 13.4 14.8 C 13.4 15.6, 12.2 15.8, 11.8 14.8 C 11.6 14, 12.4 13.6, 12.4 13.6 L 8.4 10 Z"/>', MAT["bone"]),
        L('<path d="M2 6.8 C 2 3, 5 1.4, 7.6 1.6 C 10.6 1.8, 12 4.4, 11.4 7.4 C 10.8 10.4, 8 11.6, 5.6 11.2 C 3.4 10.8, 2 9.2, 2 6.8 Z"/>', MAT["meat"]),
        L('<path d="M3.4 5.2 C 4 3.4, 6 2.6, 7.6 2.8 C 6 3.8, 4.8 5, 4.6 6.8 Z"/>', MAT["glaze"], lines=False),
    ], 16, 16
