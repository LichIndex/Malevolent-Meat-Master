extends RefCounted
## ---------------------------------------------------------------------------
## ASSET MANIFEST — the ONLY place the game learns where art and audio live.
## ---------------------------------------------------------------------------
## Code never loads a texture path directly; it asks the Art autoload for an
## ID ("enemy_shambler", "icon_fuel" ...). To swap graphics:
##
##   * Same layout  -> overwrite the PNG at "path". Nothing else to do.
##   * New layout   -> edit the entry: frame grid (hframes/vframes), "origin",
##                     "scale", animation frame lists, named "points".
##   * Other sizes  -> draw at any resolution, set "size", and adjust "scale" so it
##                     appears at the same on-screen size (origin/points scale too).
##
## Field reference
##   path      res:// path to a PNG sprite sheet (frames laid out in a grid)
##   hframes   columns in the sheet        vframes  rows in the sheet
##   size      canvas size of the whole PNG, in pixels (the art tools check this)
##   scale     on-screen scale (HD art is drawn at native resolution: 1.0)
##   origin    pixel inside ONE frame that sits on the node position
##             (feet for characters, pivot for the flamethrower arm)
##   anims     name -> {frames: [indices], fps, loop}. Index = row * hframes + col
##   points    named pixels inside a frame (e.g. "muzzle"), in source pixels
##   margin    9-slice border (in texture pixels) for UI skins
##   hotspot   cursor click point
## Missing files fall back to a magenta checker so the game keeps running.
## v0.8.5: the flamethrower rig's parts ("rig_" ids) are generated into data/rig_art.gd by
## tools/art_v4/rig_parts.py; Art looks there too.
## See ART_GUIDE.md for every sprite's size and intent.

const S := 1.0   # HD art is drawn at native resolution and shown 1:1 (the old low-res placeholders used 3.0)

const SPRITES := {
	# ------------------------------------------------------------- player
	# v0.9.61: the new pig man, cut from the pictures in art_src/pig_v0961 (tools/art_v4/pig_v0961.py).
	# v0.9.62: at his size on screen, drawn pixel for pixel like the gun and the mutants (v0.9.61 saved
	# him at twice that and smoothed him down, which blurred him).
	"player_body": {
		"path": "res://assets/sprites/player/pigman_body.png", "size": Vector2(3072, 144),
		"hframes": 12, "vframes": 1, "scale": S,
		"origin": Vector2(128, 141),
		"anims": {
			"idle": {"frames": [0, 1, 2, 1, 0, 1, 2, 3], "fps": 6.5, "loop": true},
			"fire": {"frames": [4, 5, 6, 7], "fps": 12.0, "loop": true},
			"hurt": {"frames": [8], "fps": 1.0, "loop": false},
			"dead": {"frames": [9], "fps": 1.0, "loop": false},
			"stand": {"frames": [10, 11], "fps": 3.5, "loop": true},
		},
		"points": {"shoulder": Vector2(148.6, 59.5), "arm_shoulder": Vector2(157.0, 59.1), "fist": Vector2(180.4, 53.3)},
	},
	"player_arm": {
		"path": "res://assets/sprites/player/pigman_arm.png", "size": Vector2(432, 72),
		"hframes": 3, "vframes": 1, "scale": S,
		"origin": Vector2(21, 33),                       # the aim pivot (the fist at his chest)
		"anims": {
			"idle": {"frames": [0], "fps": 1.0, "loop": true},
			"fire": {"frames": [1, 2], "fps": 20.0, "loop": true},
		},
		# gun = where the receiver bolts on (its pistol grip in the fist at his chest), shroud = the
		# barrel's middle, nozzle = the nozzle's mount (the muzzle = this + the nozzle's tip).
		# v0.8.7: the frames are empty (his arms are the body and player_forearm); recoil = how far the
		# gun kicks back; fist_line = the height (from the pivot) the reaching fist holds the barrel at.
		"points": {"gun": Vector2(19, 24), "shroud": Vector2(61, 24), "nozzle": Vector2(103, 23), "fist_line": Vector2(40, 27)},
		"cut": [144, 144, 144], "recoil": [0, -4, -2],
	},
	# the fist at his chest, drawn over the gun's grip (origin = the pivot; it doesn't turn)
	"player_hands": {"path": "res://assets/sprites/player/pigman_hands.png", "size": Vector2(13, 10), "scale": S, "origin": Vector2(6.3, 5.4)},
	# his far arm (origin = its shoulder): turned so its hand stays on the barrel; drawn behind his body
	"player_forearm": {"path": "res://assets/sprites/player/pigman_forearm.png", "size": Vector2(35, 27), "scale": S, "origin": Vector2(2.5, 14.1),
		"points": {"fist": Vector2(25.9, 8.3)}},
	# v0.9.62: the roof tanks, one look a fuel (tools/art_v4/tanks_v0962.py): a tank (a full-height
	# slice of its four-tank assembly; valve = where the fuel line leaves) and the row's left end.
	"roof_tank_fryer": {"path": "res://assets/sprites/rig/roof_tank_fryer.png", "size": Vector2(41, 84), "scale": S, "origin": Vector2(0, 0), "points": {"valve": Vector2(20, 21)}},
	"roof_cap_fryer": {"path": "res://assets/sprites/rig/roof_cap_fryer.png", "size": Vector2(39, 84), "scale": S, "origin": Vector2(0, 0)},
	"roof_tank_napalm": {"path": "res://assets/sprites/rig/roof_tank_napalm.png", "size": Vector2(41, 84), "scale": S, "origin": Vector2(0, 0), "points": {"valve": Vector2(20, 13)}},
	"roof_cap_napalm": {"path": "res://assets/sprites/rig/roof_cap_napalm.png", "size": Vector2(45, 84), "scale": S, "origin": Vector2(0, 0)},
	"roof_tank_lard": {"path": "res://assets/sprites/rig/roof_tank_lard.png", "size": Vector2(46, 84), "scale": S, "origin": Vector2(0, 0), "points": {"valve": Vector2(23, 13)}},
	"roof_cap_lard": {"path": "res://assets/sprites/rig/roof_cap_lard.png", "size": Vector2(45, 84), "scale": S, "origin": Vector2(0, 0)},
	"roof_tank_thermite": {"path": "res://assets/sprites/rig/roof_tank_thermite.png", "size": Vector2(50, 84), "scale": S, "origin": Vector2(0, 0), "points": {"valve": Vector2(25, 13)}},
	"roof_cap_thermite": {"path": "res://assets/sprites/rig/roof_cap_thermite.png", "size": Vector2(43, 84), "scale": S, "origin": Vector2(0, 0)},
	"roof_tank_ion": {"path": "res://assets/sprites/rig/roof_tank_ion.png", "size": Vector2(41, 84), "scale": S, "origin": Vector2(0, 0), "points": {"valve": Vector2(20, 14)}},
	"roof_cap_ion": {"path": "res://assets/sprites/rig/roof_cap_ion.png", "size": Vector2(41, 84), "scale": S, "origin": Vector2(0, 0)},
	"roof_tank_hooch": {"path": "res://assets/sprites/rig/roof_tank_hooch.png", "size": Vector2(50, 84), "scale": S, "origin": Vector2(0, 0), "points": {"valve": Vector2(25, 13)}},
	"roof_cap_hooch": {"path": "res://assets/sprites/rig/roof_cap_hooch.png", "size": Vector2(35, 84), "scale": S, "origin": Vector2(0, 0)},
	"roof_tank_rad": {"path": "res://assets/sprites/rig/roof_tank_rad.png", "size": Vector2(48, 84), "scale": S, "origin": Vector2(0, 0), "points": {"valve": Vector2(24, 14)}},
	"roof_cap_rad": {"path": "res://assets/sprites/rig/roof_cap_rad.png", "size": Vector2(42, 84), "scale": S, "origin": Vector2(0, 0)},
	# ------------------------------------------------------------- modular flamethrower parts
	# origin = the pixel that sits on the arm's mount point. Nozzles also name the "tip" (muzzle).
	"part_nozzle_pinhole": {"path": "res://assets/sprites/parts/nozzle_pinhole.png", "size": Vector2(39, 24), "scale": S, "origin": Vector2(0, 9), "points": {"tip": Vector2(39, 9)}},
	"part_nozzle_bell":    {"path": "res://assets/sprites/parts/nozzle_bell.png", "size": Vector2(30, 36), "scale": S, "origin": Vector2(0, 15), "points": {"tip": Vector2(30, 15)}},
	"part_nozzle_fan":     {"path": "res://assets/sprites/parts/nozzle_fan.png", "size": Vector2(33, 42), "scale": S, "origin": Vector2(0, 18), "points": {"tip": Vector2(33, 18)}},
	"part_nozzle_blower":  {"path": "res://assets/sprites/parts/nozzle_blower.png", "size": Vector2(42, 54), "scale": S, "origin": Vector2(0, 24), "points": {"tip": Vector2(42, 24)}},
	"part_nozzle_shower":  {"path": "res://assets/sprites/parts/nozzle_shower.png", "size": Vector2(30, 54), "scale": S, "origin": Vector2(0, 24), "points": {"tip": Vector2(30, 24)}},
	"part_shroud_tape":     {"path": "res://assets/sprites/parts/shroud_tape.png", "size": Vector2(36, 24), "scale": S, "origin": Vector2(18, 9)},
	"part_shroud_radiator": {"path": "res://assets/sprites/parts/shroud_radiator.png", "size": Vector2(42, 30), "scale": S, "origin": Vector2(21, 12)},
	"part_shroud_cryo":     {"path": "res://assets/sprites/parts/shroud_cryo.png", "size": Vector2(42, 30), "scale": S, "origin": Vector2(21, 12)},
	"part_pump_hand":   {"path": "res://assets/sprites/parts/pump_hand.png", "size": Vector2(24, 24), "scale": S, "origin": Vector2(12, 0)},
	"part_pump_bilge":  {"path": "res://assets/sprites/parts/pump_bilge.png", "size": Vector2(33, 27), "scale": S, "origin": Vector2(15, 0)},
	"part_pump_turbo":  {"path": "res://assets/sprites/parts/pump_turbo.png", "size": Vector2(36, 33), "scale": S, "origin": Vector2(18, 0)},
	"part_igniter_spark": {"path": "res://assets/sprites/parts/igniter_spark.png", "size": Vector2(21, 15), "scale": S, "origin": Vector2(0, 6)},
	"part_igniter_flare": {"path": "res://assets/sprites/parts/igniter_flare.png", "size": Vector2(24, 15), "scale": S, "origin": Vector2(0, 6)},
	"part_igniter_arc":   {"path": "res://assets/sprites/parts/igniter_arc.png", "size": Vector2(27, 21), "scale": S, "origin": Vector2(0, 9)},
	"part_filter_sock":       {"path": "res://assets/sprites/parts/filter_sock.png", "size": Vector2(21, 21), "scale": S, "origin": Vector2(9, 18)},
	"part_filter_charcoal":   {"path": "res://assets/sprites/parts/filter_charcoal.png", "size": Vector2(21, 27), "scale": S, "origin": Vector2(9, 24)},
	"part_filter_centrifuge": {"path": "res://assets/sprites/parts/filter_centrifuge.png", "size": Vector2(30, 30), "scale": S, "origin": Vector2(15, 27)},
	# v0.6.5: the rig picks the frame by how many tanks you carry (1 strap, 2 twin, 3-4 triple).
	# bay_N = bottom-centre of the Nth tank, nearest the body first; a tank past the last bay
	# steps on by the same spacing.
	"part_chassis_strap":  {"path": "res://assets/sprites/parts/chassis_strap.png", "size": Vector2(42, 78), "scale": S, "origin": Vector2(39, 39),
							"points": {"bay_0": Vector2(18, 74)}},
	"part_chassis_twin":   {"path": "res://assets/sprites/parts/chassis_twin.png", "size": Vector2(66, 84), "scale": S, "origin": Vector2(63, 42),
							"points": {"bay_0": Vector2(35, 80), "bay_1": Vector2(13, 77)}},
	"part_chassis_triple": {"path": "res://assets/sprites/parts/chassis_triple.png", "size": Vector2(90, 90), "scale": S, "origin": Vector2(87, 45),
							"points": {"bay_0": Vector2(52, 86), "bay_1": Vector2(32, 83), "bay_2": Vector2(13, 80)}},
	# v0.6.5 gun body (PLACEHOLDER art, see ART_GUIDE.md). The receiver bolts on at the arm's
	# "gun" point: front = where the barrel starts, pump = bottom centre (the pump hangs below on
	# braces), filter = top (the filter sits above on braces), gauge = top rear, hose_in = the
	# fuel port underneath. The barrel runs from the receiver's front to the nozzle.
	"part_receiver": {"path": "res://assets/sprites/parts/gun_receiver.png", "size": Vector2(36, 20), "scale": S, "origin": Vector2(0, 10),
					  "points": {"front": Vector2(35, 10), "pump": Vector2(18, 18), "filter": Vector2(24, 2), "gauge": Vector2(7, 2), "hose_in": Vector2(6, 18)}},
	"part_barrel":   {"path": "res://assets/sprites/parts/gun_barrel.png", "size": Vector2(96, 10), "scale": S, "origin": Vector2(0, 5)},
	"part_brace":    {"path": "res://assets/sprites/parts/gun_brace.png", "size": Vector2(5, 8), "scale": S, "origin": Vector2(2, 0)},
	"part_gauge":    {"path": "res://assets/sprites/parts/gun_gauge.png", "size": Vector2(11, 11), "scale": S, "origin": Vector2(5, 10)},
	# ------------------------------------------------------------- signature tanks (origin bottom centre, outlet = hose)
	"tank_lard":     {"path": "res://assets/sprites/tanks/tank_lard.png", "size": Vector2(36, 78), "scale": S, "origin": Vector2(18, 75), "points": {"outlet": Vector2(18, 3)}},
	"tank_napalm":   {"path": "res://assets/sprites/tanks/tank_napalm.png", "size": Vector2(36, 78), "scale": S, "origin": Vector2(18, 75), "points": {"outlet": Vector2(18, 6)}},
	"tank_thermite": {"path": "res://assets/sprites/tanks/tank_thermite.png", "size": Vector2(36, 78), "scale": S, "origin": Vector2(18, 75), "points": {"outlet": Vector2(18, 3)}},
	"tank_ion":      {"path": "res://assets/sprites/tanks/tank_ion.png", "size": Vector2(36, 78), "scale": S, "origin": Vector2(18, 75), "points": {"outlet": Vector2(18, 3)}},
	"tank_hooch":    {"path": "res://assets/sprites/tanks/tank_hooch.png", "size": Vector2(36, 78), "scale": S, "origin": Vector2(18, 75), "points": {"outlet": Vector2(18, 6)}},
	"tank_rad":      {"path": "res://assets/sprites/tanks/tank_rad.png", "size": Vector2(36, 78), "scale": S, "origin": Vector2(18, 75), "points": {"outlet": Vector2(18, 3)}},      # v0.4 placeholder (recoloured Ion)
	"tank_fryer":    {"path": "res://assets/sprites/tanks/tank_fryer.png", "size": Vector2(36, 78), "scale": S, "origin": Vector2(18, 75), "points": {"outlet": Vector2(18, 3)}},    # v0.4 placeholder (recoloured Lard)
	# ------------------------------------------------------------- stills (production yard)
	"still_lard": {"path": "res://assets/sprites/stills/still_lard.png", "size": Vector2(72, 80), "scale": S, "origin": Vector2(36, 78)},
	"still_napalm": {"path": "res://assets/sprites/stills/still_napalm.png", "size": Vector2(72, 80), "scale": S, "origin": Vector2(36, 78)},
	"still_thermite": {"path": "res://assets/sprites/stills/still_thermite.png", "size": Vector2(72, 80), "scale": S, "origin": Vector2(36, 78)},
	"still_ion": {"path": "res://assets/sprites/stills/still_ion.png", "size": Vector2(72, 80), "scale": S, "origin": Vector2(36, 78)},
	"still_hooch": {"path": "res://assets/sprites/stills/still_hooch.png", "size": Vector2(72, 80), "scale": S, "origin": Vector2(36, 78)},
	"still_rad": {"path": "res://assets/sprites/stills/still_rad.png", "size": Vector2(72, 80), "scale": S, "origin": Vector2(36, 78)},
	"still_fryer": {"path": "res://assets/sprites/stills/still_fryer.png", "size": Vector2(72, 80), "scale": S, "origin": Vector2(36, 78)},
	# ------------------------------------------------------------- cats (v0.9.49, tools/art_pipeline/cats_v0949.py: 0 sit, 1 high five, 2 sit turned right, 3-4 walk right, 5 sit turned left, 6-7 walk left)
	"cat_long":     {"path": "res://assets/sprites/cats/cat_long.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	"cat_short":    {"path": "res://assets/sprites/cats/cat_short.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	"cat_hairless": {"path": "res://assets/sprites/cats/cat_hairless.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	"cat_mutant":   {"path": "res://assets/sprites/cats/cat_mutant.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	"cat_glow":     {"path": "res://assets/sprites/cats/cat_glow.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	"cat_calico":   {"path": "res://assets/sprites/cats/cat_calico.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	"cat_tuxedo":   {"path": "res://assets/sprites/cats/cat_tuxedo.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	"cat_radiant":  {"path": "res://assets/sprites/cats/cat_radiant.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	"cat_hoarder":  {"path": "res://assets/sprites/cats/cat_hoarder.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	"cat_eldritch": {"path": "res://assets/sprites/cats/cat_eldritch.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	"cat_red":      {"path": "res://assets/sprites/cats/cat_red.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	"cat_cyclops":  {"path": "res://assets/sprites/cats/cat_cyclops.png", "size": Vector2(1024, 128), "hframes": 8, "scale": S, "origin": Vector2(64, 122)},
	# ------------------------------------------------------------- enemies
	# v0.9.44: the mutants are the hand-drawn sheets' creatures, animated (8 frames a walk). "enemy_<type>" is
	# the Balanced maps' creature, "enemy_<type>_<theme>" the Armor, Shield and Health ones, "..._alt" a second
	# look a slot may have (EnemyDB.pick_art rolls for it), "boss_<theme>" a theme's boss body ("head" = where
	# the map's piece sits). Each sheet is cropped to its creature; "scale" sets a type's on-screen size.
	# >>> mutants: generated by tools/art_pipeline/monsters_v0945.py (do not edit by hand)
	"enemy_shambler": {
		"path": "res://assets/sprites/enemies/shambler.png", "size": Vector2(1160, 150),
		"hframes": 8, "vframes": 1, "scale": 0.662, "origin": Vector2(71, 148),
		"name": "Fallout Lug",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 11.0, "loop": true}},
	},
	"enemy_shambler_alt": {
		"path": "res://assets/sprites/enemies/shambler_alt.png", "size": Vector2(1024, 116),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(64, 113),
		"name": "Claw Trefoil",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 11.0, "loop": true}},
	},
	"enemy_shambler_armor": {
		"path": "res://assets/sprites/enemies/shambler_armor.png", "size": Vector2(1128, 140),
		"hframes": 8, "vframes": 1, "scale": 0.689, "origin": Vector2(70, 138),
		"name": "Rubbleback",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 11.0, "loop": true}},
	},
	"enemy_shambler_armor_alt": {
		"path": "res://assets/sprites/enemies/shambler_armor_alt.png", "size": Vector2(1040, 114),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(65, 111),
		"name": "Visor Hound",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 11.0, "loop": true}},
	},
	"enemy_shambler_shield": {
		"path": "res://assets/sprites/enemies/shambler_shield.png", "size": Vector2(1176, 136),
		"hframes": 8, "vframes": 1, "scale": 0.677, "origin": Vector2(73, 134),
		"name": "Coil Ghoul",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 11.0, "loop": true}},
	},
	"enemy_shambler_shield_alt": {
		"path": "res://assets/sprites/enemies/shambler_shield_alt.png", "size": Vector2(1024, 118),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(64, 115),
		"name": "Reactor Stalker",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 11.0, "loop": true}},
	},
	"enemy_shambler_health": {
		"path": "res://assets/sprites/enemies/shambler_health.png", "size": Vector2(1248, 108),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(77, 105),
		"name": "Gulper",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 11.0, "loop": true}},
	},
	"enemy_shambler_health_alt": {
		"path": "res://assets/sprites/enemies/shambler_health_alt.png", "size": Vector2(1176, 108),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(73, 105),
		"name": "Plate Stalker",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 11.0, "loop": true}},
	},
	"enemy_skitter": {
		"path": "res://assets/sprites/enemies/skitter.png", "size": Vector2(1016, 94),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(63, 91),
		"name": "Cavern Ooze",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 15.0, "loop": true}},
	},
	"enemy_skitter_alt": {
		"path": "res://assets/sprites/enemies/skitter_alt.png", "size": Vector2(848, 104),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(52, 101),
		"name": "Pod Strider",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 15.0, "loop": true}},
	},
	"enemy_skitter_armor": {
		"path": "res://assets/sprites/enemies/skitter_armor.png", "size": Vector2(1464, 135),
		"hframes": 8, "vframes": 1, "scale": 0.488, "origin": Vector2(93, 133),
		"name": "Shellhound",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 15.0, "loop": true}},
	},
	"enemy_skitter_armor_alt": {
		"path": "res://assets/sprites/enemies/skitter_armor_alt.png", "size": Vector2(944, 104),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(59, 101),
		"name": "Cortex Pod",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 15.0, "loop": true}},
	},
	"enemy_skitter_shield": {
		"path": "res://assets/sprites/enemies/skitter_shield.png", "size": Vector2(896, 152),
		"hframes": 8, "vframes": 1, "scale": 0.575, "origin": Vector2(56, 150),
		"name": "Grub Hopper",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 15.0, "loop": true}},
	},
	"enemy_skitter_shield_alt": {
		"path": "res://assets/sprites/enemies/skitter_shield_alt.png", "size": Vector2(992, 98),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(62, 95),
		"name": "Arc Hound",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 15.0, "loop": true}},
	},
	"enemy_skitter_health": {
		"path": "res://assets/sprites/enemies/skitter_health.png", "size": Vector2(840, 104),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(52, 101),
		"name": "Brainling",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 15.0, "loop": true}},
	},
	"enemy_skitter_health_alt": {
		"path": "res://assets/sprites/enemies/skitter_health_alt.png", "size": Vector2(944, 94),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(58, 91),
		"name": "Eye Slime",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 15.0, "loop": true}},
	},
	"enemy_glowbag": {
		"path": "res://assets/sprites/enemies/glowbag.png", "size": Vector2(1128, 118),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(70, 115),
		"name": "Rad Bloater",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 10.0, "loop": true}},
	},
	"enemy_glowbag_alt": {
		"path": "res://assets/sprites/enemies/glowbag_alt.png", "size": Vector2(1072, 120),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(67, 117),
		"name": "Tube Leaker",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 10.0, "loop": true}},
	},
	"enemy_glowbag_armor": {
		"path": "res://assets/sprites/enemies/glowbag_armor.png", "size": Vector2(1056, 120),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(66, 117),
		"name": "Tank Porter",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 10.0, "loop": true}},
	},
	"enemy_glowbag_armor_alt": {
		"path": "res://assets/sprites/enemies/glowbag_armor_alt.png", "size": Vector2(992, 114),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(61, 111),
		"name": "Chem Hopper",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 10.0, "loop": true}},
	},
	"enemy_glowbag_shield": {
		"path": "res://assets/sprites/enemies/glowbag_shield.png", "size": Vector2(1526, 139),
		"hframes": 7, "vframes": 1, "scale": 0.708, "origin": Vector2(111, 137),
		"name": "Live Wire",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6], "fps": 10.0, "loop": true}},
	},
	"enemy_glowbag_shield_alt": {
		"path": "res://assets/sprites/enemies/glowbag_shield_alt.png", "size": Vector2(1328, 124),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(83, 121),
		"name": "Vat Brute",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 10.0, "loop": true}},
	},
	"enemy_glowbag_health": {
		"path": "res://assets/sprites/enemies/glowbag_health.png", "size": Vector2(1104, 120),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(69, 117),
		"name": "Bile Toad",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 10.0, "loop": true}},
	},
	"enemy_glowbag_health_alt": {
		"path": "res://assets/sprites/enemies/glowbag_health_alt.png", "size": Vector2(1272, 118),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(79, 115),
		"name": "Pustule Mound",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 10.0, "loop": true}},
	},
	"enemy_scrapper": {
		"path": "res://assets/sprites/enemies/scrapper.png", "size": Vector2(1240, 138),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(77, 135),
		"name": "Ironhide Brute",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 8.5, "loop": true}},
	},
	"enemy_scrapper_alt": {
		"path": "res://assets/sprites/enemies/scrapper_alt.png", "size": Vector2(1464, 140),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(91, 137),
		"name": "Magma Maw",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 8.5, "loop": true}},
	},
	"enemy_scrapper_armor": {
		"path": "res://assets/sprites/enemies/scrapper_armor.png", "size": Vector2(1216, 146),
		"hframes": 8, "vframes": 1, "scale": 0.842, "origin": Vector2(76, 144),
		"name": "Pipe Hunch",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 8.5, "loop": true}},
	},
	"enemy_scrapper_armor_alt": {
		"path": "res://assets/sprites/enemies/scrapper_armor_alt.png", "size": Vector2(1480, 175),
		"hframes": 8, "vframes": 1, "scale": 0.696, "origin": Vector2(91, 173),
		"name": "Porthole Hog",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 8.5, "loop": true}},
	},
	"enemy_scrapper_shield": {
		"path": "res://assets/sprites/enemies/scrapper_shield.png", "size": Vector2(1360, 183),
		"hframes": 8, "vframes": 1, "scale": 0.708, "origin": Vector2(84, 181),
		"name": "Springback",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 8.5, "loop": true}},
	},
	"enemy_scrapper_shield_alt": {
		"path": "res://assets/sprites/enemies/scrapper_shield_alt.png", "size": Vector2(1232, 144),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(77, 141),
		"name": "Volt Ape",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 8.5, "loop": true}},
	},
	"enemy_scrapper_health": {
		"path": "res://assets/sprites/enemies/scrapper_health.png", "size": Vector2(1232, 142),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(77, 139),
		"name": "Bolted Heap",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 8.5, "loop": true}},
	},
	"enemy_scrapper_health_alt": {
		"path": "res://assets/sprites/enemies/scrapper_health_alt.png", "size": Vector2(1368, 146),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(85, 143),
		"name": "Cyst Walker",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 8.5, "loop": true}},
	},
	"enemy_hulk": {
		"path": "res://assets/sprites/enemies/hulk.png", "size": Vector2(2024, 141),
		"hframes": 8, "vframes": 1, "scale": 0.903, "origin": Vector2(126, 139),
		"name": "Slimeback",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 7.0, "loop": true}},
	},
	"enemy_hulk_alt": {
		"path": "res://assets/sprites/enemies/hulk_alt.png", "size": Vector2(1960, 164),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(122, 161),
		"name": "Bile Gargant",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 7.0, "loop": true}},
	},
	"enemy_hulk_armor": {
		"path": "res://assets/sprites/enemies/hulk_armor.png", "size": Vector2(1552, 171),
		"hframes": 8, "vframes": 1, "scale": 0.96, "origin": Vector2(95, 169),
		"name": "Boiler Mule",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 7.0, "loop": true}},
	},
	"enemy_hulk_armor_alt": {
		"path": "res://assets/sprites/enemies/hulk_armor_alt.png", "size": Vector2(1600, 174),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(100, 171),
		"name": "Rust Ape",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 7.0, "loop": true}},
	},
	"enemy_hulk_shield": {
		"path": "res://assets/sprites/enemies/hulk_shield.png", "size": Vector2(1304, 186),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(83, 184),
		"name": "Capacitor",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 7.0, "loop": true}},
	},
	"enemy_hulk_shield_alt": {
		"path": "res://assets/sprites/enemies/hulk_shield_alt.png", "size": Vector2(1712, 174),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(107, 171),
		"name": "Insulator Beast",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 7.0, "loop": true}},
	},
	"enemy_hulk_health": {
		"path": "res://assets/sprites/enemies/hulk_health.png", "size": Vector2(1360, 187),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(83, 185),
		"name": "Big Maw",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 7.0, "loop": true}},
	},
	"enemy_hulk_health_alt": {
		"path": "res://assets/sprites/enemies/hulk_health_alt.png", "size": Vector2(1824, 180),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(114, 177),
		"name": "Cortex Mound",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 7.0, "loop": true}},
	},
	"boss_outskirts": {
		"path": "res://assets/sprites/enemies/boss_outskirts.png", "size": Vector2(2016, 199),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(124, 197),
		"points": {"head": Vector2(60, 57)},
		"name": "Old Gristle",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_junk_bazaar": {
		"path": "res://assets/sprites/enemies/boss_junk_bazaar.png", "size": Vector2(1632, 196),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(102, 193),
		"points": {"head": Vector2(94, 16)},
		"name": "The Haggler King",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_drive_in": {
		"path": "res://assets/sprites/enemies/boss_drive_in.png", "size": Vector2(1904, 206),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(118, 203),
		"points": {"head": Vector2(105, 25)},
		"name": "The Double Feature",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_food_court": {
		"path": "res://assets/sprites/enemies/boss_food_court.png", "size": Vector2(1680, 204),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(104, 201),
		"points": {"head": Vector2(101, 18)},
		"name": "The All-You-Can-Eat",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_rust_flats": {
		"path": "res://assets/sprites/enemies/boss_rust_flats.png", "size": Vector2(2384, 200),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(149, 197),
		"points": {"head": Vector2(101, 32)},
		"name": "The Rust Colossus",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_scrap_mountain": {
		"path": "res://assets/sprites/enemies/boss_scrap_mountain.png", "size": Vector2(1648, 250),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(102, 247),
		"points": {"head": Vector2(66, 110)},
		"name": "The Scrapheap Titan",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_tank_graveyard": {
		"path": "res://assets/sprites/enemies/boss_tank_graveyard.png", "size": Vector2(2384, 192),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(149, 189),
		"points": {"head": Vector2(95, 35)},
		"name": "The Iron Hog",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_smelter_pits": {
		"path": "res://assets/sprites/enemies/boss_smelter_pits.png", "size": Vector2(2384, 212),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(149, 209),
		"points": {"head": Vector2(125, 30)},
		"name": "The Slag Golem",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_glow_crater": {
		"path": "res://assets/sprites/enemies/boss_glow_crater.png", "size": Vector2(1872, 220),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(116, 217),
		"points": {"head": Vector2(112, 18)},
		"name": "The Glowing One",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_reactor_row": {
		"path": "res://assets/sprites/enemies/boss_reactor_row.png", "size": Vector2(1848, 199),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(116, 197),
		"points": {"head": Vector2(58, 59)},
		"name": "The Choirmaster",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_neon_strip": {
		"path": "res://assets/sprites/enemies/boss_neon_strip.png", "size": Vector2(1856, 232),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(115, 229),
		"points": {"head": Vector2(84, 28)},
		"name": "The Bouncer",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_static_fields": {
		"path": "res://assets/sprites/enemies/boss_static_fields.png", "size": Vector2(1552, 238),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(96, 235),
		"points": {"head": Vector2(89, 19)},
		"name": "The Storm Caller",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_sewer_delta": {
		"path": "res://assets/sprites/enemies/boss_sewer_delta.png", "size": Vector2(1968, 147),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(123, 145),
		"points": {"head": Vector2(96, 28)},
		"name": "The Bloated Matriarch",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_flesh_farms": {
		"path": "res://assets/sprites/enemies/boss_flesh_farms.png", "size": Vector2(2000, 216),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(124, 213),
		"points": {"head": Vector2(95, 30)},
		"name": "The Prize Steer",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_fungal_bog": {
		"path": "res://assets/sprites/enemies/boss_fungal_bog.png", "size": Vector2(2200, 218),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(137, 215),
		"points": {"head": Vector2(126, 22)},
		"name": "The Sporemother",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	"boss_bloat_marsh": {
		"path": "res://assets/sprites/enemies/boss_bloat_marsh.png", "size": Vector2(2216, 218),
		"hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(138, 215),
		"points": {"head": Vector2(83, 31)},
		"name": "The Big Bloat",
		"anims": {"walk": {"frames": [0, 1, 2, 3, 4, 5, 6, 7], "fps": 6.5, "loop": true}},
	},
	# <<< mutants
	# v0.9.40: the piece each map's boss wears on its head ("bosspiece_<destination>"); the origin is
	# the bottom centre of what is drawn.
	"bosspiece_outskirts": {"path": "res://assets/sprites/enemies/boss_pieces/outskirts.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_junk_bazaar": {"path": "res://assets/sprites/enemies/boss_pieces/junk_bazaar.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_drive_in": {"path": "res://assets/sprites/enemies/boss_pieces/drive_in.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_food_court": {"path": "res://assets/sprites/enemies/boss_pieces/food_court.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_rust_flats": {"path": "res://assets/sprites/enemies/boss_pieces/rust_flats.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_scrap_mountain": {"path": "res://assets/sprites/enemies/boss_pieces/scrap_mountain.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_tank_graveyard": {"path": "res://assets/sprites/enemies/boss_pieces/tank_graveyard.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_smelter_pits": {"path": "res://assets/sprites/enemies/boss_pieces/smelter_pits.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_glow_crater": {"path": "res://assets/sprites/enemies/boss_pieces/glow_crater.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_reactor_row": {"path": "res://assets/sprites/enemies/boss_pieces/reactor_row.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_neon_strip": {"path": "res://assets/sprites/enemies/boss_pieces/neon_strip.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_static_fields": {"path": "res://assets/sprites/enemies/boss_pieces/static_fields.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_sewer_delta": {"path": "res://assets/sprites/enemies/boss_pieces/sewer_delta.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_flesh_farms": {"path": "res://assets/sprites/enemies/boss_pieces/flesh_farms.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_fungal_bog": {"path": "res://assets/sprites/enemies/boss_pieces/fungal_bog.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	"bosspiece_bloat_marsh": {"path": "res://assets/sprites/enemies/boss_pieces/bloat_marsh.png", "size": Vector2(72, 72), "scale": S, "origin": Vector2(36, 63)},
	# ------------------------------------------------------------- fx
	"fx_flame": {"path": "res://assets/sprites/fx/flame.png", "size": Vector2(10, 10), "scale": 1.0, "origin": Vector2(5, 5)},
	"fx_smoke": {"path": "res://assets/sprites/fx/smoke.png", "size": Vector2(10, 10), "scale": 1.0, "origin": Vector2(5, 5)},
	"fx_ember": {"path": "res://assets/sprites/fx/ember.png", "size": Vector2(3, 3), "scale": 1.0, "origin": Vector2(1, 1)},
	"fx_ash": {"path": "res://assets/sprites/fx/ash.png", "size": Vector2(6, 6), "scale": 1.0, "origin": Vector2(3, 3)},
	"fx_glow": {"path": "res://assets/sprites/fx/glow.png", "size": Vector2(64, 64), "scale": 1.0, "origin": Vector2(32, 32)},
	# v0.9.40: the marks that float over an elite (a radiation sign) and over a boss (a burning skull).
	"fx_elite_mark": {"path": "res://assets/sprites/fx/elite_mark.png", "size": Vector2(32, 32), "scale": S, "origin": Vector2(16, 31)},
	"fx_boss_mark": {"path": "res://assets/sprites/fx/boss_mark.png", "size": Vector2(48, 48), "scale": S, "origin": Vector2(24, 46)},
	"fx_shield": {"path": "res://assets/sprites/fx/shield.png", "size": Vector2(120, 120), "scale": S, "origin": Vector2(60, 60)},
	"fx_scorch": {"path": "res://assets/sprites/fx/scorch.png", "size": Vector2(84, 30), "scale": S, "origin": Vector2(42, 15)},
	"fx_splat": {"path": "res://assets/sprites/fx/splat.png", "size": Vector2(54, 42), "scale": S, "origin": Vector2(27, 21)},
	"fx_burn": {
		"path": "res://assets/sprites/fx/burn.png", "size": Vector2(168, 54),
		"hframes": 4, "vframes": 1, "scale": S, "origin": Vector2(21, 51),
		"anims": {"burn": {"frames": [0, 1, 2, 3], "fps": 12.0, "loop": true}},
	},
	"fx_pilot": {
		"path": "res://assets/sprites/fx/pilot.png", "size": Vector2(54, 24),
		"hframes": 3, "vframes": 1, "scale": S, "origin": Vector2(9, 21),
		"anims": {"flicker": {"frames": [0, 1, 2, 1], "fps": 10.0, "loop": true}},
	},
	# ------------------------------------------------------------- pickups / props
	"pickup_meat": {
		"path": "res://assets/sprites/pickups/meat.png", "size": Vector2(144, 48),
		"hframes": 3, "vframes": 1, "scale": S, "origin": Vector2(24, 24),
	},
	"pickup_crate": {"path": "res://assets/sprites/pickups/crate.png", "size": Vector2(48, 48), "scale": S, "origin": Vector2(24, 24)},
	# v0.8.7: the MEAT truck (tools/art_v4/truck_cut.py, from Brian's Midjourney render). origin =
	# the deck, where the pig stands on the roof; exhaust = the stack over the cab (engine smoke);
	# tail = the tip of the rear spikes; front = the bumper.
	# v0.8.7: from Brian's sheet (tools/art_v4/sheet_cut.py); origin = where the pig stands on the rear deck
	# v0.9.61: the new MEAT truck (at its size on screen). origin = where the pig stands on
	# the rear deck; sill = the serving counter's top, where the cat's paws rest.
	"meat_truck": {"path": "res://assets/sprites/env/meat_truck.png", "size": Vector2(559, 311), "scale": S, "origin": Vector2(452.8, 72.8),
		"points": {"exhaust": Vector2(550.0, 84.8), "tail": Vector2(554.4, 260.0), "front": Vector2(2.4, 300.0), "roof": Vector2(452.8, 72.8), "sill": Vector2(325.6, 207.6)}},
	# the deck's rail and banner again, drawn over the pig's feet (he stands inside the rail)
	"meat_truck_rail": {"path": "res://assets/sprites/env/meat_truck_rail.png", "size": Vector2(128, 56), "scale": S, "origin": Vector2(66.8, 38.8)},
	# the chef cat in the serving window: facing front, looking aside (origin = his paws on the sill)
	"truck_cat": {"path": "res://assets/sprites/env/truck_cat.png", "size": Vector2(464, 64), "hframes": 8, "vframes": 1, "scale": S, "origin": Vector2(29, 64)},
	"food_truck": {
		"path": "res://assets/sprites/env/food_truck.png", "size": Vector2(600, 150),
		"hframes": 2, "vframes": 1, "scale": S, "origin": Vector2(150, 147),
		"anims": {"drive": {"frames": [0, 1], "fps": 10.0, "loop": true}},
	},
	"bg_world_map": {"path": "res://assets/sprites/env/world_map.png", "size": Vector2(618, 600), "scale": S, "origin": Vector2(0, 0)},
	"bg_production": {"path": "res://assets/sprites/env/production.png", "size": Vector2(618, 600), "scale": S, "origin": Vector2(0, 0)},
	"bg_wasteland": {"path": "res://assets/sprites/env/wasteland.png", "size": Vector2(1281, 720), "scale": S, "origin": Vector2(0, 0)},
	# v0.9.59: one fight backdrop a place ("bg_" + its id), anchored at the screen's bottom-left corner; "scale" is its size on a 1280 x 720 screen, "ground" the px of flat ground along its bottom (v0.9.60)
	"bg_outskirts": {"path": "res://assets/sprites/env/bg_outskirts.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_junk_bazaar": {"path": "res://assets/sprites/env/bg_junk_bazaar.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_drive_in": {"path": "res://assets/sprites/env/bg_drive_in.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_food_court": {"path": "res://assets/sprites/env/bg_food_court.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_rust_flats": {"path": "res://assets/sprites/env/bg_rust_flats.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_scrap_mountain": {"path": "res://assets/sprites/env/bg_scrap_mountain.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_tank_graveyard": {"path": "res://assets/sprites/env/bg_tank_graveyard.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_smelter_pits": {"path": "res://assets/sprites/env/bg_smelter_pits.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_glow_crater": {"path": "res://assets/sprites/env/bg_glow_crater.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_reactor_row": {"path": "res://assets/sprites/env/bg_reactor_row.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_neon_strip": {"path": "res://assets/sprites/env/bg_neon_strip.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_static_fields": {"path": "res://assets/sprites/env/bg_static_fields.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_sewer_delta": {"path": "res://assets/sprites/env/bg_sewer_delta.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_flesh_farms": {"path": "res://assets/sprites/env/bg_flesh_farms.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_fungal_bog": {"path": "res://assets/sprites/env/bg_fungal_bog.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_bloat_marsh": {"path": "res://assets/sprites/env/bg_bloat_marsh.webp", "size": Vector2(2400, 1350), "scale": 0.748, "ground": 450, "origin": Vector2(0, 0)},
	"bg_smokehouse": {"path": "res://assets/sprites/env/smokehouse.png", "size": Vector2(1281, 720), "scale": S, "origin": Vector2(0, 0)},
	# ------------------------------------------------------------- UI icons (32x32, fitted to their slot)
	"icon_line": {"path": "res://assets/sprites/ui/icon_line.png", "size": Vector2(48, 48)},
	"icon_tank": {"path": "res://assets/sprites/ui/icon_tank.png", "size": Vector2(48, 48)},
	"icon_nozzle": {"path": "res://assets/sprites/ui/icon_nozzle.png", "size": Vector2(48, 48)},
	"icon_fuel": {"path": "res://assets/sprites/ui/icon_fuel.png", "size": Vector2(48, 48)},
	# v0.9.58: a fuel's own icon ("icon_" + its id)
	"icon_fuel_lard": {"path": "res://assets/sprites/ui/icon_fuel_lard.png", "size": Vector2(48, 48)},
	"icon_fuel_fryer": {"path": "res://assets/sprites/ui/icon_fuel_fryer.png", "size": Vector2(48, 48)},
	"icon_fuel_napalm": {"path": "res://assets/sprites/ui/icon_fuel_napalm.png", "size": Vector2(48, 48)},
	"icon_fuel_hooch": {"path": "res://assets/sprites/ui/icon_fuel_hooch.png", "size": Vector2(48, 48)},
	"icon_fuel_ion": {"path": "res://assets/sprites/ui/icon_fuel_ion.png", "size": Vector2(48, 48)},
	"icon_fuel_rad": {"path": "res://assets/sprites/ui/icon_fuel_rad.png", "size": Vector2(48, 48)},
	"icon_fuel_thermite": {"path": "res://assets/sprites/ui/icon_fuel_thermite.png", "size": Vector2(48, 48)},
	"icon_armor": {"path": "res://assets/sprites/ui/icon_armor.png", "size": Vector2(48, 48)},
	"icon_heart": {"path": "res://assets/sprites/ui/icon_heart.png", "size": Vector2(48, 48)},
	"icon_temp": {"path": "res://assets/sprites/ui/icon_temp.png", "size": Vector2(48, 48)},
	"icon_cash": {"path": "res://assets/sprites/ui/icon_cash.png", "size": Vector2(48, 48)},
	"icon_skull": {"path": "res://assets/sprites/ui/icon_skull.png", "size": Vector2(48, 48)},
	"icon_clock": {"path": "res://assets/sprites/ui/icon_clock.png", "size": Vector2(48, 48)},
	"icon_meat": {"path": "res://assets/sprites/ui/icon_meat.png", "size": Vector2(48, 48)},
	"icon_crate": {"path": "res://assets/sprites/ui/icon_crate.png", "size": Vector2(48, 48)},
	"icon_still": {"path": "res://assets/sprites/ui/icon_still.png", "size": Vector2(48, 48)},
	"icon_bench": {"path": "res://assets/sprites/ui/icon_bench.png", "size": Vector2(48, 48)},
	"icon_cleaver": {"path": "res://assets/sprites/ui/icon_cleaver.png", "size": Vector2(48, 48)},
	"icon_flame": {"path": "res://assets/sprites/ui/icon_flame.png", "size": Vector2(48, 48)},
	"icon_wagon": {"path": "res://assets/sprites/ui/icon_wagon.png", "size": Vector2(48, 48)},
	"icon_chassis": {"path": "res://assets/sprites/ui/icon_chassis.png", "size": Vector2(48, 48)},
	"icon_pump": {"path": "res://assets/sprites/ui/icon_pump.png", "size": Vector2(48, 48)},
	"icon_igniter": {"path": "res://assets/sprites/ui/icon_igniter.png", "size": Vector2(48, 48)},
	"icon_filter": {"path": "res://assets/sprites/ui/icon_filter.png", "size": Vector2(48, 48)},
	"icon_shroud": {"path": "res://assets/sprites/ui/icon_shroud.png", "size": Vector2(48, 48)},
	"icon_scrap": {"path": "res://assets/sprites/ui/icon_scrap.png", "size": Vector2(48, 48)},
	"icon_bits": {"path": "res://assets/sprites/ui/icon_bits.png", "size": Vector2(48, 48)},
	"icon_chem": {"path": "res://assets/sprites/ui/icon_chem.png", "size": Vector2(48, 48)},
	"icon_sprinkles": {"path": "res://assets/sprites/ui/icon_sprinkles.png", "size": Vector2(48, 48)},   # Energy Sprinkles (money)
	"icon_shards": {"path": "res://assets/sprites/ui/icon_shards.png", "size": Vector2(48, 48)},         # Blueprint Shards (sets); placeholder
	"icon_mutagen": {"path": "res://assets/sprites/ui/icon_mutagen.png", "size": Vector2(48, 48)},       # v0.4 Mutagen; placeholder (recoloured shards)
	"icon_shoggoth": {"path": "res://assets/sprites/ui/icon_shoggoth.png", "size": Vector2(48, 48)},     # v0.7.3 Shoggoth Remote Control; placeholder (drawn by script)
	"icon_ingredient": {"path": "res://assets/sprites/ui/icon_ingredient.png", "size": Vector2(48, 48)},
	"icon_kitchen": {"path": "res://assets/sprites/ui/icon_kitchen.png", "size": Vector2(48, 48)},
	"icon_freezer": {"path": "res://assets/sprites/ui/icon_freezer.png", "size": Vector2(48, 48)},
	"icon_pantry": {"path": "res://assets/sprites/ui/icon_pantry.png", "size": Vector2(48, 48)},
	"icon_shed": {"path": "res://assets/sprites/ui/icon_shed.png", "size": Vector2(48, 48)},
	"icon_catnip": {"path": "res://assets/sprites/ui/icon_catnip.png", "size": Vector2(48, 48)},
	"icon_smoker": {"path": "res://assets/sprites/ui/icon_smoker.png", "size": Vector2(48, 48)},
	"icon_counter": {"path": "res://assets/sprites/ui/icon_counter.png", "size": Vector2(48, 48)},
	"icon_cat": {"path": "res://assets/sprites/ui/icon_cat.png", "size": Vector2(48, 48)},
	"icon_rust": {"path": "res://assets/sprites/ui/icon_rust.png", "size": Vector2(48, 48)},
	"icon_glow": {"path": "res://assets/sprites/ui/icon_glow.png", "size": Vector2(48, 48)},
	"icon_sewer": {"path": "res://assets/sprites/ui/icon_sewer.png", "size": Vector2(48, 48)},
	# v0.8.0: the twelve new factions (tools/art_pipeline/faction_icons_v080.py)
	"icon_hagglers": {"path": "res://assets/sprites/ui/icon_hagglers.png", "size": Vector2(48, 48)},
	"icon_reels": {"path": "res://assets/sprites/ui/icon_reels.png", "size": Vector2(48, 48)},
	"icon_mallrats": {"path": "res://assets/sprites/ui/icon_mallrats.png", "size": Vector2(48, 48)},
	"icon_tinkers": {"path": "res://assets/sprites/ui/icon_tinkers.png", "size": Vector2(48, 48)},
	"icon_ironsides": {"path": "res://assets/sprites/ui/icon_ironsides.png", "size": Vector2(48, 48)},
	"icon_slaggers": {"path": "res://assets/sprites/ui/icon_slaggers.png", "size": Vector2(48, 48)},
	"icon_choir": {"path": "res://assets/sprites/ui/icon_choir.png", "size": Vector2(48, 48)},
	"icon_neon": {"path": "res://assets/sprites/ui/icon_neon.png", "size": Vector2(48, 48)},
	"icon_storm": {"path": "res://assets/sprites/ui/icon_storm.png", "size": Vector2(48, 48)},
	"icon_ranchers": {"path": "res://assets/sprites/ui/icon_ranchers.png", "size": Vector2(48, 48)},
	"icon_spores": {"path": "res://assets/sprites/ui/icon_spores.png", "size": Vector2(48, 48)},
	"icon_gluttons": {"path": "res://assets/sprites/ui/icon_gluttons.png", "size": Vector2(48, 48)},
	"icon_sauce": {"path": "res://assets/sprites/ui/icon_sauce.png", "size": Vector2(48, 48)},
	"icon_neutral": {"path": "res://assets/sprites/ui/icon_neutral.png", "size": Vector2(48, 48)},
	"icon_heat": {"path": "res://assets/sprites/ui/icon_heat.png", "size": Vector2(48, 48)},
	"icon_expand": {"path": "res://assets/sprites/ui/icon_expand.png", "size": Vector2(48, 48)},
	"icon_lock": {"path": "res://assets/sprites/ui/icon_lock.png", "size": Vector2(48, 48)},
	# ------------------------------------------------------------- UI skins (9-slice, drawn at native resolution)
	"ui_panel": {"path": "res://assets/sprites/ui/panel.png", "size": Vector2(54, 54), "margin": 17},
	"ui_inset": {"path": "res://assets/sprites/ui/inset.png", "size": Vector2(30, 30), "margin": 6},
	"ui_button_normal": {"path": "res://assets/sprites/ui/button_normal.png", "size": Vector2(36, 36), "margin": 9},
	"ui_button_hover": {"path": "res://assets/sprites/ui/button_hover.png", "size": Vector2(36, 36), "margin": 9},
	"ui_button_pressed": {"path": "res://assets/sprites/ui/button_pressed.png", "size": Vector2(36, 36), "margin": 9},
	"ui_button_disabled": {"path": "res://assets/sprites/ui/button_disabled.png", "size": Vector2(36, 36), "margin": 9},
	"ui_slot": {"path": "res://assets/sprites/ui/slot.png", "size": Vector2(42, 42), "margin": 9},
	"ui_tooltip": {"path": "res://assets/sprites/ui/tooltip.png", "size": Vector2(30, 30), "margin": 6},
	"ui_spot": {"path": "res://assets/sprites/ui/spot.png", "size": Vector2(36, 36), "margin": 11},
	"ui_cursor": {"path": "res://assets/sprites/ui/cursor.png", "size": Vector2(34, 34), "hotspot": Vector2(17, 17)},
}

const FONTS := {
	"main": "res://assets/fonts/gristle.ttf",
	"fallback": "res://assets/fonts/sprinkle_mark.ttf",   # ◆ (Energy Sprinkles mark) if "main" lacks it
}

const SOUNDS := {
	"flame_loop": "res://assets/audio/flame_loop.wav",
	"flame_start": "res://assets/audio/flame_start.wav",
	"sputter": "res://assets/audio/sputter.wav",
	"enemy_die": "res://assets/audio/enemy_die.wav",
	"meat_sold": "res://assets/audio/meat_sold.wav",
	"hurt": "res://assets/audio/hurt.wav",
	"armor_hit": "res://assets/audio/armor_hit.wav",
	"extract_start": "res://assets/audio/extract_start.wav",
	"extract_success": "res://assets/audio/extract_success.wav",
	"death": "res://assets/audio/death.wav",
	"ui_click": "res://assets/audio/ui_click.wav",
	"craft": "res://assets/audio/craft.wav",
	"buy": "res://assets/audio/buy.wav",
	"meow": "res://assets/audio/meow.wav",          # v0.9.38: the 8-Ball stopped, paused a goal or finished one
	"threat_up": "res://assets/audio/threat_up.wav",
	"crate": "res://assets/audio/crate.wav",
}
