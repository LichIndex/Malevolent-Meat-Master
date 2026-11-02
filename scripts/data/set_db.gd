class_name SetDB
extends RefCounted
## Set pieces: 2 pieces = mild, 3 = moderate, 4 = a fuel transformation.
## Most sets target one fuel; Hellmouth (rare) affects every fuel.
## Each piece is a part for one slot, with its own primary stat.
##
## Bonus keys understood by GameState.compute_loadout():
##   potency_pct / burn_pct / mult_armor_pct / mult_shield_pct / heat_pct  (numbers)
##   chill (slow fraction) / volatile (stacks per explosion) / stun_on_shield_break (s)
##   transform: {name, color, heat_mult, ...behaviour flags}

const SETS := {
	"glacier": {
		"name": "Glacier Works", "fuel": "fuel_napalm", "color": "9fe8ff", "dest": "sewer_delta",
		"pieces": ["glacier_line", "glacier_bell", "glacier_igniter", "glacier_filter"],
		"bonus": {
			2: {"text": "Napalm burns 20% longer", "burn_pct": 0.20},
			3: {"text": "Napalm-burning mutants slow 25%", "chill": 0.25},
			4: {"text": "FROST NAPALM: runs cold (no heat), slows 35%, shatters mutants under 15% health",
				"transform": {"name": "Frost Napalm", "color": "9fe8ff", "heat_mult": 0.0, "chill": 0.35, "shatter": 0.15}},
		}},
	"foundry": {
		"name": "Foundry Rig", "fuel": "fuel_thermite", "color": "ff8a3a", "dest": "rust_flats",
		"pieces": ["foundry_cradle", "foundry_bellows", "foundry_shroud", "foundry_spout"],
		"bonus": {
			2: {"text": "Thermite +25% vs armor", "mult_armor_pct": 0.25},
			3: {"text": "Thermite +25% more vs armor", "mult_armor_pct": 0.25},
			4: {"text": "MOLTEN SLAG: Thermite kills leave burning pools",
				"transform": {"name": "Molten Slag", "color": "ff5020", "heat_mult": 1.0, "pool": true}},
		}},
	"tesla": {
		"name": "Tesla Coilworks", "fuel": "fuel_ion", "color": "6ff0ff", "dest": "glow_crater",
		"pieces": ["tesla_filter", "tesla_arc", "tesla_pump", "tesla_cable"],
		"bonus": {
			2: {"text": "Ion Gel +25% vs shields", "mult_shield_pct": 0.25},
			3: {"text": "Breaking a shield stuns for 1 s", "stun_on_shield_break": 1.0},
			4: {"text": "ARC GEL: every Ion Gel hit chains to 2 nearby mutants",
				"transform": {"name": "Arc Gel", "color": "b8f8ff", "heat_mult": 1.0, "chain": 2}},
		}},
	"grease": {
		"name": "Grease Fire", "fuel": "fuel_lard", "color": "ffd060", "dest": "outskirts",
		"pieces": ["grease_gun", "grease_mitt", "grease_trap", "grease_rack"],
		"bonus": {
			2: {"text": "Lard stacks +10% damage", "potency_pct": 0.10},
			3: {"text": "Lard kills splash 4 stacks nearby", "volatile": 4},
			4: {"text": "GREASE BOMB: burning Lard kills explode for 12 stacks",
				"transform": {"name": "Grease Bomb", "color": "ffe080", "heat_mult": 1.0, "volatile": 12}},
		}},
	"hellmouth": {
		"name": "Hellmouth", "fuel": "", "color": "ff3050", "dest": "", "rare": true,
		"pieces": ["hellmouth_vein", "hellmouth_maw", "hellmouth_spark", "hellmouth_hood"],
		"bonus": {
			2: {"text": "All fuels +10% stack damage", "potency_pct": 0.10},
			3: {"text": "All fuels +20% burn duration", "burn_pct": 0.20},
			4: {"text": "HELLMOUTH: stacks stop expiring while the mutant stays in the cone",
				"transform": {"name": "", "color": "", "heat_mult": 1.0, "hellmouth": true}},
		}},
}

## Pieces behave like parts: slot + primary stat (same keys as ItemDB.PARTS).
const PIECES := {
	"glacier_line":    {"slot": "line", "set": "glacier", "name": "Glacier Line", "flow": 14.0, "cost": 900, "tier": 2, "hose": "9fe8ff", "hose_w": 4.0, "desc": "Frosted copper tubing."},
	"glacier_bell":    {"slot": "nozzle", "set": "glacier", "name": "Glacier Bell", "cone": 30.0, "range": 470.0, "cost": 900, "tier": 2, "art": "part_nozzle_bell", "desc": "Icicles hang off the rim."},
	"glacier_igniter": {"slot": "igniter", "set": "glacier", "name": "Glacier Igniter", "burn_pct": 0.18, "cost": 900, "tier": 2, "art": "part_igniter_flare", "desc": "Lights with a blue flicker."},
	"glacier_filter":  {"slot": "filter", "set": "glacier", "name": "Glacier Filter", "potency_pct": 0.14, "cost": 900, "tier": 2, "art": "part_filter_charcoal", "desc": "Packed with permafrost."},
	"foundry_cradle":  {"slot": "chassis", "set": "foundry", "name": "Foundry Cradle", "mounts": 2, "cost": 1200, "tier": 2, "art": "part_chassis_twin", "desc": "Cast-iron, still warm."},
	"foundry_bellows": {"slot": "pump", "set": "foundry", "name": "Foundry Bellows", "pressure": 0.18, "cost": 1200, "tier": 2, "art": "part_pump_bilge", "desc": "Huffs like a dragon."},
	"foundry_shroud":  {"slot": "shroud", "set": "foundry", "name": "Foundry Shroud", "heat_cap": 150.0, "cool": 36.0, "cost": 1200, "tier": 2, "art": "part_shroud_radiator", "desc": "Firebrick and rivets."},
	"foundry_spout":   {"slot": "nozzle", "set": "foundry", "name": "Foundry Spout", "cone": 20.0, "range": 580.0, "cost": 1200, "tier": 2, "art": "part_nozzle_pinhole", "desc": "Pours like a ladle."},
	"tesla_filter":    {"slot": "filter", "set": "tesla", "name": "Tesla Filter", "potency_pct": 0.18, "cost": 1200, "tier": 2, "art": "part_filter_centrifuge", "desc": "Hums. Makes your teeth itch."},
	"tesla_arc":       {"slot": "igniter", "set": "tesla", "name": "Tesla Arc", "burn_pct": 0.20, "cost": 1200, "tier": 2, "art": "part_igniter_arc", "desc": "Tiny lightning, permanently angry."},
	"tesla_pump":      {"slot": "pump", "set": "tesla", "name": "Tesla Pump", "pressure": 0.15, "cost": 1200, "tier": 2, "art": "part_pump_turbo", "desc": "Electromagnetic. Allegedly."},
	"tesla_cable":     {"slot": "line", "set": "tesla", "name": "Tesla Cable", "flow": 16.0, "cost": 1200, "tier": 2, "hose": "6ff0ff", "hose_w": 4.0, "desc": "A fuel line that sparks."},
	"grease_gun":      {"slot": "nozzle", "set": "grease", "name": "Grease Gun", "cone": 34.0, "range": 430.0, "cost": 600, "tier": 1, "art": "part_nozzle_fan", "desc": "Drips constantly."},
	"grease_mitt":     {"slot": "shroud", "set": "grease", "name": "Grease Mitt", "heat_cap": 120.0, "cool": 30.0, "cost": 600, "tier": 1, "art": "part_shroud_tape", "desc": "An oven mitt, soaked through."},
	"grease_trap":     {"slot": "filter", "set": "grease", "name": "Grease Trap", "potency_pct": 0.10, "cost": 600, "tier": 1, "art": "part_filter_sock", "desc": "Do not clean."},
	"grease_rack":     {"slot": "chassis", "set": "grease", "name": "Grease Rack", "mounts": 2, "cost": 600, "tier": 1, "art": "part_chassis_twin", "desc": "A fryer basket, upcycled."},
	"hellmouth_vein":  {"slot": "line", "set": "hellmouth", "name": "Hellmouth Vein", "flow": 22.0, "cost": 2500, "tier": 3, "hose": "ff3050", "hose_w": 6.0, "desc": "Something below is pumping it."},
	"hellmouth_maw":   {"slot": "nozzle", "set": "hellmouth", "name": "Hellmouth Maw", "cone": 36.0, "range": 450.0, "cost": 2500, "tier": 3, "art": "part_nozzle_blower", "desc": "It has teeth."},
	"hellmouth_spark": {"slot": "igniter", "set": "hellmouth", "name": "Hellmouth Spark", "burn_pct": 0.25, "cost": 2500, "tier": 3, "art": "part_igniter_arc", "desc": "Lit from the other side."},
	"hellmouth_hood":  {"slot": "shroud", "set": "hellmouth", "name": "Hellmouth Hood", "heat_cap": 160.0, "cool": 40.0, "cost": 2500, "tier": 3, "art": "part_shroud_cryo", "desc": "Cold to the touch, which is wrong."},
}


static func set_color(set_id: String) -> Color:
	return Color(SETS[set_id]["color"]) if SETS.has(set_id) else Color.WHITE
