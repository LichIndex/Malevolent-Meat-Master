class_name ItemDB
extends RefCounted
## Flamethrower parts, tank mods, armour, qualities, affixes and behaviours.
## Set pieces live in set_db.gd but behave like parts (see part_def()).

const SLOTS := ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
const SLOT_NAMES := {
	"line": "Fuel Line", "nozzle": "Nozzle", "chassis": "Tank Chassis", "pump": "Pump",
	"igniter": "Igniter", "filter": "Filter", "shroud": "Shroud & Grip", "tankmod": "Tank Mod",
	"armor": "Armor", "tank": "Tank",
}
const SLOT_ICONS := {
	"line": "icon_line", "nozzle": "icon_nozzle", "chassis": "icon_chassis", "pump": "icon_pump",
	"igniter": "icon_igniter", "filter": "icon_filter", "shroud": "icon_shroud", "tankmod": "icon_tank",
	"armor": "icon_armor", "tank": "icon_fuel",
}
const SLOT_STAT := {
	"line": "flow", "nozzle": "range", "chassis": "mounts", "pump": "pressure", "igniter": "burn_pct",
	"filter": "potency_pct", "shroud": "heat_cap", "tankmod": "capacity_pct",
}
## Which material a slot's crafting leans on.
const SLOT_MATERIAL := {
	"line": "bits", "nozzle": "bits", "chassis": "scrap", "pump": "scrap", "igniter": "chem",
	"filter": "chem", "shroud": "scrap", "tankmod": "scrap",
}
const TIER_MATERIAL_COST := [1, 6, 15, 35, 80]

## cost = cash; tier sets the material cost and salvage depth.
## (A static var rather than a const so the balance lab can try new numbers in memory.)
static var PARTS: Dictionary = {
	# fuel lines: flow (units/s)
	"line_hose":      {"slot": "line", "name": "Garden Hose", "flow": 8.0, "cost": 60, "tier": 0, "hose": "5f8a3a", "hose_w": 3.0, "desc": "Green, cracked, smells like the old world."},
	"line_braided":   {"slot": "line", "name": "Braided Steel Line", "flow": 12.0, "cost": 300, "tier": 1, "hose": "9aa2ab", "hose_w": 3.0, "desc": "Stripped off a crashed gyrocopter."},
	"line_firehose":  {"slot": "line", "name": "Firehose Main", "flow": 18.0, "cost": 1100, "tier": 2, "hose": "b8352a", "hose_w": 5.0, "desc": "Irony is lost on the pig."},
	"line_artery":    {"slot": "line", "name": "Mutant Aorta", "flow": 27.0, "cost": 4000, "tier": 3, "hose": "c94a6a", "hose_w": 5.0, "desc": "Still pulses. Pumps fuel like it pumped blood."},
	"line_sewer":     {"slot": "line", "name": "Sewer Main", "flow": 40.0, "cost": 13000, "tier": 4, "hose": "4a3a2a", "hose_w": 7.0, "desc": "A whole city's worth of pipe."},
	# nozzles: cone (deg, fixed) + range (px, scaled by quality)
	"nozzle_pinhole": {"slot": "nozzle", "name": "Pinhole Jet", "cone": 12.0, "range": 390.0, "cost": 140, "tier": 0, "art": "part_nozzle_pinhole", "desc": "A needle of fire. Hits few, but keeps them burning."},
	"nozzle_bell":    {"slot": "nozzle", "name": "Rusty Bell", "cone": 24.0, "range": 360.0, "cost": 40, "tier": 0, "art": "part_nozzle_bell", "desc": "A trumpet bell, mostly."},
	"nozzle_fan":     {"slot": "nozzle", "name": "Fan Spreader", "cone": 40.0, "range": 380.0, "cost": 380, "tier": 1, "art": "part_nozzle_fan", "desc": "Flattened exhaust pipe."},
	"nozzle_blower":  {"slot": "nozzle", "name": "Leaf Blower Horn", "cone": 62.0, "range": 420.0, "near_pct": 0.8, "near_range": 220.0, "heat_pct": -0.2, "cost": 1300, "tier": 2, "art": "part_nozzle_blower", "desc": "For when they are very, very close."},
	"nozzle_shower":  {"slot": "nozzle", "name": "Shower Rose", "cone": 90.0, "range": 410.0, "near_pct": 1.0, "near_range": 240.0, "heat_pct": -0.3, "cost": 3800, "tier": 3, "art": "part_nozzle_shower", "desc": "Hot water was a luxury. This is hotter."},
	# chassis: tank mounts. Quality shrinks the extra-tank flow penalty.
	"chassis_strap":  {"slot": "chassis", "name": "Strap Frame", "mounts": 1, "cost": 50, "tier": 0, "art": "part_chassis_strap", "desc": "Belts and hope. One tank."},
	"chassis_twin":   {"slot": "chassis", "name": "Twin Rack", "mounts": 2, "cost": 900, "tier": 2, "art": "part_chassis_twin", "desc": "Two tanks, welded from bedframe."},
	"chassis_triple": {"slot": "chassis", "name": "Triple Cradle", "mounts": 3, "cost": 5000, "tier": 3, "art": "part_chassis_triple", "desc": "Three tanks. The pig's back complains."},
	# pumps: pressure = flow bonus
	"pump_hand":      {"slot": "pump", "name": "Hand Pump", "pressure": 0.0, "cost": 40, "tier": 0, "art": "part_pump_hand", "desc": "You squeeze, it squirts."},
	"pump_bilge":     {"slot": "pump", "name": "Bilge Pump", "pressure": 0.12, "cost": 600, "tier": 1, "art": "part_pump_bilge", "desc": "Pulled from a boat that sank in a desert."},
	"pump_turbo":     {"slot": "pump", "name": "Turbo Pump", "pressure": 0.25, "cost": 3000, "tier": 3, "art": "part_pump_turbo", "desc": "Whines like a jet. Makes fire go faster."},
	# igniters: burn duration
	"igniter_spark":  {"slot": "igniter", "name": "Spark Plug", "burn_pct": 0.05, "cost": 40, "tier": 0, "art": "part_igniter_spark", "desc": "Click. Click. Whoomph."},
	"igniter_flare":  {"slot": "igniter", "name": "Road Flare", "burn_pct": 0.15, "cost": 500, "tier": 1, "art": "part_igniter_flare", "desc": "Burns red, burns long."},
	"igniter_arc":    {"slot": "igniter", "name": "Arc Lighter", "burn_pct": 0.28, "cost": 2500, "tier": 3, "art": "part_igniter_arc", "desc": "A captive lightning bolt."},
	# filters: stack damage
	"filter_sock":    {"slot": "filter", "name": "Sock Filter", "potency_pct": 0.03, "cost": 40, "tier": 0, "art": "part_filter_sock", "desc": "It was a sock. It is still a sock."},
	"filter_charcoal":{"slot": "filter", "name": "Charcoal Filter", "potency_pct": 0.12, "cost": 550, "tier": 1, "art": "part_filter_charcoal", "desc": "Purer fuel, meaner fire."},
	"filter_centrifuge": {"slot": "filter", "name": "Centrifuge", "potency_pct": 0.24, "cost": 2800, "tier": 3, "art": "part_filter_centrifuge", "desc": "Spins the weak molecules out."},
	# shroud + grip: heat capacity (scaled by quality) + cooling (fixed)
	"shroud_tape":    {"slot": "shroud", "name": "Duct-Tape Grip", "heat_cap": 100.0, "cool": 25.0, "cost": 40, "tier": 0, "art": "part_shroud_tape", "desc": "Insulation, technically."},
	"shroud_radiator":{"slot": "shroud", "name": "Radiator Shroud", "heat_cap": 130.0, "cool": 32.0, "cost": 650, "tier": 1, "art": "part_shroud_radiator", "desc": "A car radiator bolted round the barrel."},
	"shroud_cryo":    {"slot": "shroud", "name": "Cryo Jacket", "heat_cap": 170.0, "cool": 42.0, "cost": 3200, "tier": 3, "art": "part_shroud_cryo", "desc": "Frost forms on it. Somehow."},
	# tank mods: the old crafted tanks, bolted onto a still's signature tank
	"tankmod_jug":    {"slot": "tankmod", "name": "Propane Jug Mod", "capacity_pct": 0.10, "cost": 50, "tier": 0, "desc": "Strapped on the side."},
	"tankmod_scuba":  {"slot": "tankmod", "name": "Scuba Twins Mod", "capacity_pct": 0.30, "cost": 260, "tier": 1, "desc": "Extra bottles, extra fuel."},
	"tankmod_heater": {"slot": "tankmod", "name": "Water-Heater Mod", "capacity_pct": 0.60, "cost": 950, "tier": 2, "desc": "Heavy. The pig does not care."},
	"tankmod_barrel": {"slot": "tankmod", "name": "Oil Barrel Mod", "capacity_pct": 1.00, "cost": 3600, "tier": 3, "desc": "Doubles the tank. Spine optional."},
	"tankmod_tanker": {"slot": "tankmod", "name": "Tanker Cell Mod", "capacity_pct": 1.60, "cost": 11500, "tier": 4, "desc": "Cut from a fuel truck."},
}

const ARMORS := {
	"armor_none":   {"name": "Bare Bristles", "pool": 0.0, "regen": 0.0, "cost": 0, "desc": "Just a pig and his apron."},
	"armor_poncho": {"name": "Bottlecap Poncho", "pool": 2.0, "regen": 2.0, "cost": 180, "desc": "Jingles. Recovers fast."},
	"armor_hubcap": {"name": "Hubcap Vest", "pool": 4.0, "regen": 1.0, "cost": 420, "desc": "Four hubcaps and a prayer."},
	"armor_tire":   {"name": "Tire-Rubber Plate", "pool": 7.0, "regen": 0.45, "cost": 950, "desc": "Thick, slow to patch."},
	"armor_fridge": {"name": "Fridge-Door Cuirass", "pool": 10.0, "regen": 0.2, "cost": 2200, "desc": "The maximum. Takes forever to re-seat."},
}

const QUALITIES := [
	{"name": "Junk",       "mult": 0.85, "affixes": [0, 0], "power": 0.6,  "color": "8d8577", "weight": 30.0, "shift": -6.0},
	{"name": "Scavenged",  "mult": 1.00, "affixes": [0, 1], "power": 0.8,  "color": "d8cfb8", "weight": 45.0, "shift": -3.0},
	{"name": "Tuned",      "mult": 1.15, "affixes": [1, 1], "power": 1.0,  "color": "6fd06a", "weight": 20.0, "shift": 5.0},
	{"name": "Mutated",    "mult": 1.30, "affixes": [2, 2], "power": 1.25, "color": "c070ff", "weight": 4.5,  "shift": 3.0},
	{"name": "Malevolent", "mult": 1.50, "affixes": [3, 3], "power": 1.6,  "color": "ff5a2a", "weight": 0.5,  "shift": 1.0},
]

## Stats that affixes and set bonuses can raise. fmt = automatic text
## (%d gets the value as a whole percent for pct stats). per_fuel = false
## means the stat only works when it applies to every fuel.
const STATS := {
	"flow_pct":        {"label": "Flow", "fmt": "+%d%% flow", "pct": true, "per_fuel": false, "desc": "More fuel units per second (more stacks, more heat)."},
	"potency_pct":     {"label": "Stack damage", "fmt": "+%d%% stack damage", "pct": true, "per_fuel": true, "desc": "Each burn stack hits harder."},
	"burn_pct":        {"label": "Burn duration", "fmt": "+%d%% burn duration", "pct": true, "per_fuel": true, "desc": "Stacks last longer before expiring."},
	"capacity_pct":    {"label": "Tank capacity", "fmt": "+%d%% tank capacity", "pct": true, "per_fuel": true, "desc": "Bigger tank."},
	"regen_flat":      {"label": "Fuel regen", "fmt": "+%.1f fuel regen/s", "pct": false, "per_fuel": true, "desc": "Fuel units refilled per second."},
	"heat_pct":        {"label": "Heat", "fmt": "%+d%% heat", "pct": true, "per_fuel": true, "desc": "Heat per unit fired. Negative = cooler."},
	"mult_armor_pct":  {"label": "Vs armor", "fmt": "+%d%% vs armor", "pct": true, "per_fuel": true, "desc": "Damage multiplier against armor."},
	"mult_shield_pct": {"label": "Vs shields", "fmt": "+%d%% vs shields", "pct": true, "per_fuel": true, "desc": "Damage multiplier against shields."},
	"breaker_pct":     {"label": "Vs shields + armor", "fmt": "+%d%% vs shields and armor", "pct": true, "per_fuel": true, "desc": "Damage multiplier against both shields and armor."},
}

## Part effects are content files in res://content/effects/ (see
## CONTENT_GUIDE.md). The Content autoload loads them into these tables at
## startup, in the shapes the rest of the game reads:
##   AFFIXES[id]   = {label, stat, min, max, fmt, pct, fuel?, weight, min_quality}
##   BEHAVIORS[id] = {label, desc, mechanics: {key: value}, weight, min_quality}
static var AFFIXES: Dictionary = {}
static var BEHAVIORS: Dictionary = {}

const STARTER_PARTS := ["line_hose", "nozzle_bell", "chassis_strap", "pump_hand", "igniter_spark", "filter_sock", "shroud_tape"]
const STARTER_ARMOR := "armor_none"


## Part or set-piece definition by base id.
static func part_def(base: String) -> Dictionary:
	if PARTS.has(base):
		return PARTS[base]
	if SetDB.PIECES.has(base):
		return SetDB.PIECES[base]
	return {}


static func parts_for_slot(slot: String) -> Array:
	var out := []
	for id in PARTS:
		if PARTS[id]["slot"] == slot:
			out.append(id)
	out.sort_custom(func(a, b): return PARTS[a]["cost"] < PARTS[b]["cost"])
	return out


static func quality_color(q: int) -> Color:
	return Color(QUALITIES[clampi(q, 0, QUALITIES.size() - 1)]["color"])


static func material_cost(base: String) -> Dictionary:
	var p := part_def(base)
	var slot: String = p.get("slot", "line")
	var amount: int = TIER_MATERIAL_COST[clampi(int(p.get("tier", 0)), 0, 4)]
	return {SLOT_MATERIAL.get(slot, "scrap"): amount}
