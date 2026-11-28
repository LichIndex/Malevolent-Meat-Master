@tool
class_name FuelDef
extends EffectMechanics
## One fuel and the still that makes it, saved as res://content/fuels/<id>.tres.
## A fuel exists in a save once its still is built; the still blueprint is
## found at blueprint_dest from blueprint_threat. Mechanics switched on here
## (such as aging) belong to this fuel only. See CONTENT_GUIDE.md.
## NOTE: field defaults are part of the file format. Godot leaves values equal
## to the default out of .tres files, so changing a default below changes every
## content file that relied on it. Add new fields freely; don't change defaults.

## Saved in player saves: don't rename it once players have the fuel. Empty = the file name.
@export var id: String = ""
## Name shown in game, e.g. "Rendered Lard".
@export var display_name: String = ""
## Sort position in lists (lower first).
@export var order: int = 100
## Flavour text.
@export_multiline var description: String = ""

@export_group("Combat")
## Base damage per stack per tick.
@export_range(0.1, 5.0, 0.05) var dmg: float = 1.0
## Final damage multiplier against health.
@export_range(0.0, 5.0, 0.05) var mult_health: float = 1.0
## Final damage multiplier against shields.
@export_range(0.0, 5.0, 0.05) var mult_shield: float = 1.0
## Final damage multiplier against armor.
@export_range(0.0, 5.0, 0.05) var mult_armor: float = 1.0
## Multiplier on stack duration.
@export_range(0.1, 5.0, 0.05) var burn: float = 1.0
## Heat per unit fired.
@export_range(0.0, 5.0, 0.05) var heat: float = 1.0
## Flame and HUD colour.
@export var color: Color = Color(1, 0.7, 0.3)

@export_group("Fire look")
## How this fuel's flame looks and moves in the live fire simulation (v0.5).
## Purely visual: damage still comes from the cone. Any field left at its
## default gives an ordinary flame, so a new fuel only needs `color`.
## Flame colours, coolest to hottest (3-6 is good). Empty = built from `color`.
@export var fire_palette: PackedColorArray = PackedColorArray()
## How strongly the flame adds light (lower = see-through, like an alcohol flame).
@export_range(0.1, 1.5, 0.05) var fire_opacity: float = 1.0
## Smoke colour; alpha = how thick it gets.
@export var fire_smoke: Color = Color(0.3, 0.27, 0.26, 0.35)
## Liquid thrown out with the flame (gel, fat, molten metal, oil): colour when cool / when burning.
@export var fire_liquid_color: Color = Color(1, 1, 1)
@export var fire_liquid_hot: Color = Color(1, 1, 1)
## Muzzle speed in px/s at the base 500 px range (scaled with the gun's range).
@export_range(100, 3000, 10) var fire_speed: float = 1250.0
## Spread of the jet in degrees at the base 24 degree cone (scaled with the gun's cone).
@export_range(2, 60, 1) var fire_spread: float = 20.0
## How much the flame curls and keeps its swirls.
@export_range(0.0, 1.0, 0.01) var fire_swirl: float = 0.2
## Random turbulence in the flame, px/s.
@export_range(0.0, 200.0, 1.0) var fire_turbulence: float = 55.0
## How fast hot gas rises, px/s per second (negative sinks, like a heavy syrup).
@export_range(-600, 2000, 10) var fire_rise: float = 350.0
## How fast the flame cools per second (higher = shorter flame).
@export_range(0.1, 6.0, 0.05) var fire_cooling: float = 2.0
## Air drag on the jet per second.
@export_range(0.0, 3.0, 0.01) var fire_drag: float = 0.2
## Smoke made as the flame cools, and how fast smoke fades per second.
@export_range(0.0, 4.0, 0.01) var fire_soot: float = 0.3
@export_range(0.05, 6.0, 0.05) var fire_smoke_fade: float = 1.8
## Liquid thrown out with the flame (0 = none), and how many blobs per second.
@export_range(0.0, 3.0, 0.05) var fire_liquid: float = 0.0
@export_range(0.0, 30.0, 0.5) var fire_liquid_pulse: float = 0.0
## How fast liquid drops out of the gas (px/s), how hard it drags the flame down,
## how hot it burns, and how fast it burns away (per second). Liquid that lands pools and keeps burning.
@export_range(0.0, 500.0, 1.0) var fire_liquid_fall: float = 0.0
@export_range(0.0, 1000.0, 5.0) var fire_liquid_weight: float = 0.0
@export_range(0.0, 5.0, 0.05) var fire_liquid_burn: float = 0.0
@export_range(0.05, 4.0, 0.05) var fire_liquid_fade: float = 1.0
## Droplets that burst into flame (Fryer Oil), and electric crackle (Ion Gel).
@export_range(0.0, 3.0, 0.05) var fire_pops: float = 0.0
@export_range(0.0, 2.0, 0.05) var fire_crackle: float = 0.0
## v0.9.4: a white-hot core in the hottest part of the flame (Thermite Slurry).
@export_range(0.0, 2.0, 0.05) var fire_core: float = 0.0
## Physical flow & rendering regime: 0 Grease, 1 Gel, 2 Slag, 3 Plasma, 4 Jet, 5 Sludge, 6 Mist.
@export_enum("Grease:0", "Gel:1", "Slag:2", "Plasma:3", "Jet:4", "Sludge:5", "Mist:6") var fire_regime: int = 0
## Vapour combustion rate per second in LIVE ULTRA (higher = explosive flash burn near the muzzle).
@export_range(0.5, 16.0, 0.1) var fire_burn_rate: float = 5.0
## How fast unburnt vapour thins out per second.
@export_range(0.2, 8.0, 0.1) var fire_vapour_fade: float = 2.2
## Multiplier on how long ground pools keep burning (higher = persistent ground hazards).
@export_range(0.1, 8.0, 0.1) var fire_linger: float = 2.0
## Surface-tension cohesion of thrown liquid (0 = diffuse mist, 1 = ropy cohesive ligaments/globs).
@export_range(0.0, 1.0, 0.05) var fire_cohesion: float = 0.0
## Ground residue / hot-ember colour left in the scorch layer (alpha = residue intensity).
@export var fire_scorch: Color = Color(1.0, 0.55, 0.15, 1.0)

@export_group("Still")
## Still name, e.g. "Rendering Kettle".
@export var still_name: String = ""
## Signature tank name, e.g. "Greasy Oil Can".
@export var tank_name: String = ""
## Sprite ids from the art manifest.
@export var art_still: String = "still_lard"
@export var art_tank: String = "tank_lard"
## Where the still blueprint drops. Empty = a starter fuel (owned from the start).
@export var blueprint_dest: String = ""
## Threat at which the blueprint can drop.
@export_range(0, 60) var blueprint_threat: int = 4
@export_group("Still build cost")
@export_range(0, 1000000, 50) var build_cash: int = 0
@export_range(0, 10000) var build_scrap: int = 0
@export_range(0, 10000) var build_bits: int = 0
@export_range(0, 10000) var build_chem: int = 0


## The fuel in the shape FuelDB.FUELS uses.
func to_entry() -> Dictionary:
	var cost := {}
	for k in [["cash", build_cash], ["scrap", build_scrap], ["bits", build_bits], ["chem", build_chem]]:
		if int(k[1]) > 0:
			cost[k[0]] = int(k[1])
	return {"name": display_name, "dmg": dmg, "mult_health": mult_health, "mult_shield": mult_shield, "mult_armor": mult_armor,
			"burn": burn, "heat": heat, "color": color.to_html(false), "still": still_name, "tank": tank_name,
			"art_still": art_still, "art_tank": art_tank, "order": order,
			"blueprint": {} if blueprint_dest == "" else {"dest": blueprint_dest, "threat": blueprint_threat},
			"build_cost": cost, "desc": description, "mechanics": mechanics(), "fire": fire_recipe()}


## The live fire recipe (scripts/run/fire_sim.gd reads it from FuelDB.FUELS[id]["fire"]).
func fire_recipe() -> Dictionary:
	var pal: Array = []
	if fire_palette.size() >= 2:
		for c in fire_palette:
			pal.append(c.to_html(false))
	else:
		for c in [color.darkened(0.82), color.darkened(0.5), color, color.lightened(0.45), Color(1.0, 0.98, 0.9)]:
			pal.append(c.to_html(false))
	return {"palette": pal, "opacity": fire_opacity,
			"smoke": [fire_smoke.r, fire_smoke.g, fire_smoke.b, fire_smoke.a],
			"gel": fire_liquid_color.to_html(false), "gel_hot": fire_liquid_hot.to_html(false),
			"speed": fire_speed, "cone": fire_spread, "vort": fire_swirl, "noise": fire_turbulence,
			"buoy": fire_rise, "cool": fire_cooling, "drag": fire_drag, "soot": fire_soot,
			"smoke_decay": fire_smoke_fade, "mass": fire_liquid, "blob_hz": fire_liquid_pulse,
			"fall": fire_liquid_fall, "weight": fire_liquid_weight, "mass_burn": fire_liquid_burn,
			"mass_decay": fire_liquid_fade, "pops": fire_pops, "crackle": fire_crackle, "core": fire_core,
			"regime": fire_regime, "burn_rate": fire_burn_rate, "vapour_fade": fire_vapour_fade,
			"linger": fire_linger, "cohesion": fire_cohesion,
			"scorch": [fire_scorch.r, fire_scorch.g, fire_scorch.b, fire_scorch.a]}
