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
##   * HD art       -> draw at any resolution and lower "scale" (e.g. 1.0).
##
## Field reference
##   path      res:// path to a PNG sprite sheet (frames laid out in a grid)
##   hframes   columns in the sheet        vframes  rows in the sheet
##   scale     on-screen scale (placeholder pixel art uses 3x)
##   origin    pixel inside ONE frame that sits on the node position
##             (feet for characters, pivot for the flamethrower arm)
##   anims     name -> {frames: [indices], fps, loop}. Index = row * hframes + col
##   points    named pixels inside a frame (e.g. "muzzle"), in source pixels
##   margin    9-slice border (in texture pixels) for UI skins
##   hotspot   cursor click point
## Missing files fall back to a magenta checker so the game keeps running.
## See ART_GUIDE.md for every sprite's size and intent.

const S := 3.0   # placeholder pixel-art scale

const SPRITES := {
	# ------------------------------------------------------------- player
	"player_body": {
		"path": "res://assets/sprites/player/pigman_body.png",
		"hframes": 4, "vframes": 1, "scale": S,
		"origin": Vector2(23, 47),
		"anims": {
			"idle": {"frames": [0, 0, 0, 0, 0, 0, 0, 1], "fps": 5.0, "loop": true},
			"hurt": {"frames": [2], "fps": 1.0, "loop": false},
			"dead": {"frames": [3], "fps": 1.0, "loop": false},
		},
		"points": {"shoulder": Vector2(25, 24)},
	},
	"player_arm": {
		"path": "res://assets/sprites/player/pigman_arm.png",
		"hframes": 3, "vframes": 1, "scale": S,
		"origin": Vector2(7, 10),                       # shoulder pivot
		"anims": {
			"idle": {"frames": [0], "fps": 1.0, "loop": true},
			"fire": {"frames": [1, 2], "fps": 20.0, "loop": true},
		},
		"points": {"muzzle": Vector2(45, 10)},
	},
	# ------------------------------------------------------------- enemies
	"enemy_shambler": {
		"path": "res://assets/sprites/enemies/shambler.png",
		"hframes": 4, "vframes": 1, "scale": S, "origin": Vector2(16, 31),
		"anims": {"walk": {"frames": [0, 1, 2, 3], "fps": 6.0, "loop": true}},
	},
	"enemy_skitter": {
		"path": "res://assets/sprites/enemies/skitter.png",
		"hframes": 4, "vframes": 1, "scale": S, "origin": Vector2(15, 19),
		"anims": {"walk": {"frames": [0, 1, 2, 3], "fps": 14.0, "loop": true}},
	},
	"enemy_glowbag": {
		"path": "res://assets/sprites/enemies/glowbag.png",
		"hframes": 4, "vframes": 1, "scale": S, "origin": Vector2(17, 35),
		"anims": {"walk": {"frames": [0, 1, 2, 3], "fps": 5.0, "loop": true}},
	},
	"enemy_scrapper": {
		"path": "res://assets/sprites/enemies/scrapper.png",
		"hframes": 4, "vframes": 1, "scale": S, "origin": Vector2(20, 40),
		"anims": {"walk": {"frames": [0, 1, 2, 3], "fps": 4.0, "loop": true}},
	},
	"enemy_hulk": {
		"path": "res://assets/sprites/enemies/hulk.png",
		"hframes": 4, "vframes": 1, "scale": S, "origin": Vector2(28, 57),
		"anims": {"walk": {"frames": [0, 1, 2, 3], "fps": 3.0, "loop": true}},
	},
	# ------------------------------------------------------------- fx
	"fx_flame": {"path": "res://assets/sprites/fx/flame.png", "scale": 1.0, "origin": Vector2(5, 5)},
	"fx_smoke": {"path": "res://assets/sprites/fx/smoke.png", "scale": 1.0, "origin": Vector2(5, 5)},
	"fx_ember": {"path": "res://assets/sprites/fx/ember.png", "scale": 1.0, "origin": Vector2(1, 1)},
	"fx_ash": {"path": "res://assets/sprites/fx/ash.png", "scale": 1.0, "origin": Vector2(3, 3)},
	"fx_glow": {"path": "res://assets/sprites/fx/glow.png", "scale": 1.0, "origin": Vector2(32, 32)},
	"fx_shield": {"path": "res://assets/sprites/fx/shield.png", "scale": S, "origin": Vector2(20, 20)},
	"fx_scorch": {"path": "res://assets/sprites/fx/scorch.png", "scale": S, "origin": Vector2(14, 5)},
	"fx_splat": {"path": "res://assets/sprites/fx/splat.png", "scale": S, "origin": Vector2(9, 7)},
	"fx_burn": {
		"path": "res://assets/sprites/fx/burn.png",
		"hframes": 4, "vframes": 1, "scale": S, "origin": Vector2(7, 17),
		"anims": {"burn": {"frames": [0, 1, 2, 3], "fps": 12.0, "loop": true}},
	},
	"fx_pilot": {
		"path": "res://assets/sprites/fx/pilot.png",
		"hframes": 3, "vframes": 1, "scale": S, "origin": Vector2(3, 7),
		"anims": {"flicker": {"frames": [0, 1, 2, 1], "fps": 10.0, "loop": true}},
	},
	# ------------------------------------------------------------- pickups / props
	"pickup_meat": {
		"path": "res://assets/sprites/pickups/meat.png",
		"hframes": 3, "vframes": 1, "scale": S, "origin": Vector2(8, 8),
	},
	"pickup_crate": {"path": "res://assets/sprites/pickups/crate.png", "scale": S, "origin": Vector2(8, 8)},
	"meat_wagon": {
		"path": "res://assets/sprites/env/meat_wagon.png",
		"hframes": 2, "vframes": 1, "scale": S, "origin": Vector2(50, 49),
		"anims": {"drive": {"frames": [0, 1], "fps": 10.0, "loop": true}},
	},
	"bg_wasteland": {"path": "res://assets/sprites/env/wasteland.png", "scale": S, "origin": Vector2(0, 0)},
	"bg_smokehouse": {"path": "res://assets/sprites/env/smokehouse.png", "scale": S, "origin": Vector2(0, 0)},
	# ------------------------------------------------------------- UI icons (16x16)
	"icon_line": {"path": "res://assets/sprites/ui/icon_line.png"},
	"icon_tank": {"path": "res://assets/sprites/ui/icon_tank.png"},
	"icon_nozzle": {"path": "res://assets/sprites/ui/icon_nozzle.png"},
	"icon_fuel": {"path": "res://assets/sprites/ui/icon_fuel.png"},
	"icon_armor": {"path": "res://assets/sprites/ui/icon_armor.png"},
	"icon_heart": {"path": "res://assets/sprites/ui/icon_heart.png"},
	"icon_temp": {"path": "res://assets/sprites/ui/icon_temp.png"},
	"icon_cash": {"path": "res://assets/sprites/ui/icon_cash.png"},
	"icon_skull": {"path": "res://assets/sprites/ui/icon_skull.png"},
	"icon_clock": {"path": "res://assets/sprites/ui/icon_clock.png"},
	"icon_meat": {"path": "res://assets/sprites/ui/icon_meat.png"},
	"icon_crate": {"path": "res://assets/sprites/ui/icon_crate.png"},
	"icon_still": {"path": "res://assets/sprites/ui/icon_still.png"},
	"icon_bench": {"path": "res://assets/sprites/ui/icon_bench.png"},
	"icon_cleaver": {"path": "res://assets/sprites/ui/icon_cleaver.png"},
	"icon_flame": {"path": "res://assets/sprites/ui/icon_flame.png"},
	"icon_wagon": {"path": "res://assets/sprites/ui/icon_wagon.png"},
	# ------------------------------------------------------------- UI skins (pre-scaled 3x)
	"ui_panel": {"path": "res://assets/sprites/ui/panel.png", "margin": 15},
	"ui_inset": {"path": "res://assets/sprites/ui/inset.png", "margin": 6},
	"ui_button_normal": {"path": "res://assets/sprites/ui/button_normal.png", "margin": 9},
	"ui_button_hover": {"path": "res://assets/sprites/ui/button_hover.png", "margin": 9},
	"ui_button_pressed": {"path": "res://assets/sprites/ui/button_pressed.png", "margin": 9},
	"ui_button_disabled": {"path": "res://assets/sprites/ui/button_disabled.png", "margin": 9},
	"ui_slot": {"path": "res://assets/sprites/ui/slot.png", "margin": 9},
	"ui_tooltip": {"path": "res://assets/sprites/ui/tooltip.png", "margin": 6},
	"ui_cursor": {"path": "res://assets/sprites/ui/cursor.png", "hotspot": Vector2(17, 17)},
}

const FONTS := {
	"main": "res://assets/fonts/gristle.ttf",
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
	"threat_up": "res://assets/audio/threat_up.wav",
	"crate": "res://assets/audio/crate.wav",
}
