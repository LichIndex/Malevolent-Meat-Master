class_name ItemDB
extends RefCounted
## Equipment definitions (design doc §9). Colours are hex strings.
##
## Flamethrower parts are crafted at the Workbench or found in salvage crates.
## Each crafted part rolls a QUALITY (scales its primary stat) and AFFIXES
## (secondary modifiers: burn duration, potency, regen ...). Affixes are this
## build's provisional answer to "where do burn-duration modifiers live?" (§15).
## Fuels and armour are bought once and owned forever.

const SLOTS := ["line", "tank", "nozzle"]
const SLOT_NAMES := {"line": "Fuel Line", "tank": "Fuel Tank", "nozzle": "Nozzle", "fuel": "Fuel", "armor": "Armor"}
const SLOT_ICONS := {"line": "icon_line", "tank": "icon_tank", "nozzle": "icon_nozzle", "fuel": "icon_fuel", "armor": "icon_armor"}

## line: flow = propellant units per second (stack applications / s)
## tank: capacity = propellant units carried
## nozzle: cone = full cone width in degrees, range = reach in px.
##         Wider cones reach less far (provisional tradeoff, §4 leaves range open).
const PARTS := {
	"line_hose":      {"slot": "line", "name": "Garden Hose", "flow": 8.0, "cost": 60, "tier": 0,
						"desc": "Green, cracked, smells like the old world."},
	"line_braided":   {"slot": "line", "name": "Braided Steel Line", "flow": 12.0, "cost": 300, "tier": 1,
						"desc": "Stripped off a crashed gyrocopter."},
	"line_firehose":  {"slot": "line", "name": "Firehose Main", "flow": 18.0, "cost": 1100, "tier": 2,
						"desc": "Irony is lost on the pig."},
	"line_artery":    {"slot": "line", "name": "Mutant Aorta", "flow": 27.0, "cost": 4000, "tier": 3,
						"desc": "Still pulses. Pumps fuel like it pumped blood."},
	"line_sewer":     {"slot": "line", "name": "Sewer Main", "flow": 40.0, "cost": 13000, "tier": 4,
						"desc": "A whole city's worth of pipe. Do not look inside."},

	"tank_jug":       {"slot": "tank", "name": "Propane Jug", "capacity": 120.0, "cost": 50, "tier": 0,
						"desc": "Dented. Hisses when nervous."},
	"tank_scuba":     {"slot": "tank", "name": "Scuba Twins", "capacity": 200.0, "cost": 260, "tier": 1,
						"desc": "Nobody has seen the sea in forty years."},
	"tank_heater":    {"slot": "tank", "name": "Water-Heater Drum", "capacity": 340.0, "cost": 950, "tier": 2,
						"desc": "Heavy. The pig does not care."},
	"tank_barrel":    {"slot": "tank", "name": "Oil Barrel Rig", "capacity": 560.0, "cost": 3600, "tier": 3,
						"desc": "Two barrels welded into a backpack. Spine optional."},
	"tank_tanker":    {"slot": "tank", "name": "Tanker Cell", "capacity": 900.0, "cost": 11500, "tier": 4,
						"desc": "Cut from a fuel truck. Contains multitudes."},

	"nozzle_pinhole": {"slot": "nozzle", "name": "Pinhole Jet", "cone": 12.0, "range": 640.0, "cost": 140, "tier": 0,
						"desc": "A needle of fire. Reaches far, hits few."},
	"nozzle_bell":    {"slot": "nozzle", "name": "Rusty Bell", "cone": 24.0, "range": 500.0, "cost": 40, "tier": 0,
						"desc": "A trumpet bell, mostly."},
	"nozzle_fan":     {"slot": "nozzle", "name": "Fan Spreader", "cone": 40.0, "range": 380.0, "cost": 380, "tier": 1,
						"desc": "Flattened exhaust pipe. Paints the wasteland orange."},
	"nozzle_blower":  {"slot": "nozzle", "name": "Leaf Blower Horn", "cone": 62.0, "range": 280.0, "cost": 1300, "tier": 2,
						"desc": "For when they are all very, very close."},
	"nozzle_shower":  {"slot": "nozzle", "name": "Shower Rose", "cone": 90.0, "range": 210.0, "cost": 3800, "tier": 3,
						"desc": "Hot water was the old world's greatest luxury. This is hotter."},
}

## dmg = base damage per stack per tick. mult_* = FINAL multipliers vs each pool.
## burn = multiplier on stack duration.
const FUELS := {
	"fuel_lard":     {"name": "Rendered Lard", "dmg": 1.0, "mult_health": 1.0, "mult_shield": 0.5, "mult_armor": 0.5,
					  "burn": 1.0, "cost": 0, "color": "e8c070",
					  "desc": "Rendered from... best not to ask. Sticks to flesh, slides off metal."},
	"fuel_napalm":   {"name": "Swamp Napalm", "dmg": 0.85, "mult_health": 1.35, "mult_shield": 0.4, "mult_armor": 0.5,
					  "burn": 1.6, "cost": 450, "color": "9cbf4a",
					  "desc": "Gelled bog-gas. Burns forever, mostly on meat."},
	"fuel_thermite": {"name": "Thermite Slurry", "dmg": 1.1, "mult_health": 0.7, "mult_shield": 0.6, "mult_armor": 2.0,
					  "burn": 0.8, "cost": 800, "color": "ff7a3a",
					  "desc": "Eats through scrap plating like it owes money."},
	"fuel_ion":      {"name": "Ion Gel", "dmg": 1.0, "mult_health": 0.7, "mult_shield": 2.2, "mult_armor": 0.6,
					  "burn": 0.9, "cost": 800, "color": "4fe0ff",
					  "desc": "Crackling blue goop. Pops rad-shields like soap bubbles."},
	"fuel_hooch":    {"name": "Rocket Hooch", "dmg": 1.7, "mult_health": 1.1, "mult_shield": 1.1, "mult_armor": 1.1,
					  "burn": 0.6, "cost": 3200, "color": "f6f0d0",
					  "desc": "Triple-distilled. Do not drink. Okay, maybe a sip."},
}

## pool = temporary HP (cap 10), regen = temp HP/s (cap 2). Bigger pool = slower regen.
const ARMORS := {
	"armor_none":   {"name": "Bare Bristles", "pool": 0.0, "regen": 0.0, "cost": 0,
					 "desc": "Just a pig and his apron."},
	"armor_poncho": {"name": "Bottlecap Poncho", "pool": 2.0, "regen": 2.0, "cost": 180,
					 "desc": "Jingles. Shrugs off a hit, recovers fast."},
	"armor_hubcap": {"name": "Hubcap Vest", "pool": 4.0, "regen": 1.0, "cost": 420,
					 "desc": "Four hubcaps and a prayer."},
	"armor_tire":   {"name": "Tire-Rubber Plate", "pool": 7.0, "regen": 0.45, "cost": 950,
					 "desc": "Thick, slow to patch, smells like burning."},
	"armor_fridge": {"name": "Fridge-Door Cuirass", "pool": 10.0, "regen": 0.2, "cost": 2200,
					 "desc": "The maximum. Takes forever to re-seat."},
}

## mult scales the primary stat (flow / capacity / nozzle range).
const QUALITIES := [
	{"name": "Junk",       "mult": 0.85, "affixes": [0, 0], "power": 0.6,  "color": "8d8577", "weight": 30.0, "shift": -6.0},
	{"name": "Scavenged",  "mult": 1.00, "affixes": [0, 1], "power": 0.8,  "color": "d8cfb8", "weight": 45.0, "shift": -3.0},
	{"name": "Tuned",      "mult": 1.15, "affixes": [1, 1], "power": 1.0,  "color": "6fd06a", "weight": 20.0, "shift": 5.0},
	{"name": "Mutated",    "mult": 1.30, "affixes": [2, 2], "power": 1.25, "color": "c070ff", "weight": 4.5,  "shift": 3.0},
	{"name": "Malevolent", "mult": 1.50, "affixes": [3, 3], "power": 1.6,  "color": "ff5a2a", "weight": 0.5,  "shift": 1.0},
]

## Secondary modifiers rolled on parts. value range is scaled by quality power.
const AFFIXES := {
	"sticky":      {"label": "Sticky",      "stat": "burn_pct",     "min": 0.08, "max": 0.20, "fmt": "+%d%% burn duration", "pct": true},
	"potent":      {"label": "Potent",      "stat": "potency_pct",  "min": 0.06, "max": 0.15, "fmt": "+%d%% stack damage",  "pct": true},
	"recycling":   {"label": "Recycling",   "stat": "regen_flat",   "min": 0.6,  "max": 1.6,  "fmt": "+%.1f fuel regen/s",  "pct": false},
	"bulging":     {"label": "Bulging",     "stat": "capacity_pct", "min": 0.08, "max": 0.20, "fmt": "+%d%% tank capacity", "pct": true},
	"pressurized": {"label": "Pressurized", "stat": "flow_pct",     "min": 0.05, "max": 0.12, "fmt": "+%d%% flow",          "pct": true},
}

## Between-run upgrades paid with secured proceeds.
const UPGRADES := {
	"still":   {"name": "Backyard Still", "icon": "icon_still", "base_cost": 120, "growth": 1.75, "max": 15,
				"desc": "Brews fuel on the go. More fuel regen per level."},
	"bench":   {"name": "Workbench", "icon": "icon_bench", "base_cost": 250, "growth": 2.0, "max": 8,
				"desc": "Better tools. Crafted parts roll higher qualities."},
	"butcher": {"name": "Butcher's Contacts", "icon": "icon_cleaver", "base_cost": 200, "growth": 1.9, "max": 15,
				"desc": "Off-screen buyers pay more for meat per level."},
}

const STARTER_PARTS := ["line_hose", "tank_jug", "nozzle_bell"]
const STARTER_FUEL := "fuel_lard"
const STARTER_ARMOR := "armor_none"


static func primary_stat_name(slot: String) -> String:
	match slot:
		"line": return "flow"
		"tank": return "capacity"
		"nozzle": return "range"
	return ""


static func parts_for_slot(slot: String) -> Array:
	var out := []
	for id in PARTS:
		if PARTS[id]["slot"] == slot:
			out.append(id)
	out.sort_custom(func(a, b): return PARTS[a]["cost"] < PARTS[b]["cost"])
	return out


static func quality_color(q: int) -> Color:
	return Color(QUALITIES[clampi(q, 0, QUALITIES.size() - 1)]["color"])
