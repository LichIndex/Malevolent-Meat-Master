class_name FuelDB
extends RefCounted
## Fuels, the stills that unlock them, and still attachments.
## A fuel exists once its still is built. Still blueprints are found at
## destinations (blueprint.dest at blueprint.threat). The still issues the
## fuel's signature tank and sets its in-run regen.

## dmg = base damage per stack per tick. mult_* = FINAL multipliers per pool.
## burn = multiplier on stack duration. heat = heat rating per unit fired.
## Filled by the Content autoload from res://content/fuels/ (one FuelDef file per fuel).
## A static var so the balance lab can try new numbers in memory.
##   FUELS[id] = {name, dmg, mult_health, mult_shield, mult_armor, burn, heat, color, still, tank,
##               art_still, art_tank, order, blueprint {dest, threat} or {}, build_cost, desc, mechanics}
static var FUELS: Dictionary = {}

## Fuel ids sorted by their order field (filled by Content).
static var ORDER: Array = []

## Still plot sub-slots: 0-1 regen, 2-3 tuning. Slot i opens at still level i + 1.
const SUBSLOT_KINDS := ["regen", "regen", "tuning", "tuning"]

const ATTACHMENTS := {
	"drip_feeder":   {"kind": "regen",  "name": "Drip Feeder",    "per_level": 1.0,  "stat": "regen_flat",
					  "desc": "+1.0 fuel regen/s per level", "cost": {"cash": [150, 1.7], "chem": 4}},
	"potency_mixer": {"kind": "tuning", "name": "Potency Mixer",  "per_level": 0.08, "stat": "potency_pct",
					  "desc": "+8% stack damage per level", "cost": {"cash": [250, 1.8], "chem": 6}},
	"thickener":     {"kind": "tuning", "name": "Gel Thickener",  "per_level": 0.10, "stat": "burn_pct",
					  "desc": "+10% burn duration per level", "cost": {"cash": [250, 1.8], "bits": 6}},
	"breaker":       {"kind": "tuning", "name": "Breaker Catalyst", "per_level": 0.10, "stat": "breaker_pct",
					  "desc": "+10% vs shields and armor per level", "cost": {"cash": [300, 1.8], "scrap": 6}},
	"cool_runner":   {"kind": "tuning", "name": "Cool Runner",    "per_level": -0.08, "stat": "heat_pct",
					  "desc": "-8% heat per level", "cost": {"cash": [250, 1.8], "scrap": 4, "chem": 2}},
}

## Upgrade costs for a still's level and its tank's level.
const STILL_LEVEL_COST := {"cash": [150, 1.8], "chem": 5}
const TANK_LEVEL_COST := {"cash": [120, 1.75], "scrap": 5}


## v0.9.58: every fuel has its own icon (its container); a tank with no fuel is a plain jerrycan.
static func icon_of(fuel_id: String) -> String:
	return "icon_" + fuel_id if FUELS.has(fuel_id) else "icon_fuel"


static func color_of(fuel_id: String) -> Color:
	if FUELS.has(fuel_id):
		return Color(FUELS[fuel_id]["color"])
	return Color("e8c070")
