@tool
class_name FuelDef
extends EffectMechanics
## One fuel and the still that makes it, saved as res://content/fuels/<id>.tres.
## A fuel exists in a save once its still is built; the still blueprint is
## found at blueprint_dest from blueprint_threat. Mechanics switched on here
## (aging, fried cuts, ...) belong to this fuel only. See CONTENT_GUIDE.md.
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
			"build_cost": cost, "desc": description, "mechanics": mechanics()}
