class_name ExoticDB
extends RefCounted
## v0.7.8: exotic parts. Three for every fuel in every slot (7 fuels x 7 slots x 3 = 147; v0.9.7 cut
## the tank-mod ones). Each one reshapes its fuel wherever that fuel is loaded.
## Its effect is a fuel bonus like a set bonus (stats, mechanics, and on the top rank's igniter a
## fuel transformation such as Grease Bomb or Frost Napalm).
##
## Getting one: buy its blueprint from the faction that deals in its fuel, with favor (earned with
## reputation; rank I needs reputation level 2, II level 3, III level 4), then craft it at the
## workbench from Energy Sprinkles, the slot's material, Blueprint Shards and the fuel's exotic
## material, which drops only at one destination (target farming).
##
## Rank r of a slot is built on that slot's r-th lane at T4, so the three exotics of a slot play
## like its three lanes. Ids: "exo_<fuel short>_<slot>_<rank>", e.g. exo_lard_igniter_3.
##
## v0.9.9: one exotic per fuel and slot (49, from 147). Each slot keeps one of its ranks (KEEP_RANK;
## the id keeps that rank's number), every one costs what rank III did, and you choose its lane when
## you craft it. Older saves' other ranks turn into the kept one (current_id()).

## The faction that sells a fuel's exotic blueprints.
const FACTION_OF := {
	"fuel_thermite": "rust", "fuel_hooch": "rust",
	"fuel_ion": "glow", "fuel_rad": "glow",
	"fuel_napalm": "sewer", "fuel_fryer": "sewer", "fuel_lard": "sewer",
}
## Exotic materials: one per fuel, dropping at one destination.
const MATERIALS := {
	"exo_tallow":   {"name": "Tallow Brick", "fuel": "fuel_lard", "dest": "bloat_marsh", "color": "f0d090"},
	"exo_amber":    {"name": "Napalm Amber", "fuel": "fuel_napalm", "dest": "fungal_bog", "color": "a8c84a"},
	"exo_slag":     {"name": "Slag Heart", "fuel": "fuel_thermite", "dest": "smelter_pits", "color": "ff7a3a"},
	"exo_crystal":  {"name": "Ion Crystal", "fuel": "fuel_ion", "dest": "static_fields", "color": "4fe0ff"},
	"exo_copper":   {"name": "Still Copper", "fuel": "fuel_hooch", "dest": "scrap_mountain", "color": "d89058"},
	"exo_isotope":  {"name": "Isotope Seed", "fuel": "fuel_rad", "dest": "neon_strip", "color": "b6ff3a"},
	"exo_crackling": {"name": "Crackling", "fuel": "fuel_fryer", "dest": "food_court", "color": "ffb347"},
}
const MAT_ORDER := ["exo_tallow", "exo_amber", "exo_slag", "exo_crystal", "exo_copper", "exo_isotope", "exo_crackling"]
const SLOTS := ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
const RANK_NAMES := ["", "I", "II", "III"]
## v0.9.9: the rank each slot keeps (the shroud's rank-I id carries the reworked shroud).
const KEEP_RANK := {"line": 3, "nozzle": 3, "chassis": 3, "pump": 2, "igniter": 3, "filter": 2, "shroud": 1}
## Reputation level a blueprint needs, and its price in favor (v0.9.9: every exotic at rank III's).
const RANK_LEVEL := [0, 4, 4, 4]
static var RANK_FAVOR := [0, 360, 360, 360]       # v0.9.10: 3 times rank III's 120
## Crafting: Energy Sprinkles, Blueprint Shards and the fuel's exotic material (plus the slot's T4 material).
static var RANK_CASH := [0, 24000, 24000, 24000]
static var RANK_SHARDS := [0, 0, 0, 0]          # v0.9.24: no Shards (the deep dive's C6)
static var RANK_MAT := [0, 12, 12, 12]          # v0.9.24: half (24 before)
## What each rank cost before v0.9.9 (refunds for retired ones).
const OLD_RANK_FAVOR := [0, 30, 60, 120]
const OLD_RANK_CASH := [0, 6000, 12000, 24000]
const OLD_RANK_SHARDS := [0, 10, 20, 40]
const OLD_RANK_MAT := [0, 6, 12, 24]
## Exotic material drops: from this threat, at the material's destination, each kill (by its loot
## weight) has this chance, elites ELITE_CHANCE; one each, +1 per 5 threat levels past the start.
static var DROP_FROM := 10
static var DROP_CHANCE := 0.015
static var ELITE_CHANCE := 0.3

## fuel -> [short id, the name used in effect texts, three name words by rank]
const FUEL_WORDS := {
	"fuel_lard":     ["lard", "Lard", ["Tallow", "Drippings", "Schmaltz"]],
	"fuel_napalm":   ["napalm", "Napalm", ["Bog", "Jelly", "Swamp-King"]],
	"fuel_thermite": ["thermite", "Thermite", ["Slag", "Crucible", "Forge-Heart"]],
	"fuel_ion":      ["ion", "Ion Gel", ["Static", "Capacitor", "Storm"]],
	"fuel_hooch":    ["hooch", "Hooch", ["Mash", "Moonshine", "Rocket"]],
	"fuel_rad":      ["rad", "Rad Syrup", ["Glowing", "Isotope", "Half-Life"]],
	"fuel_fryer":    ["fryer", "Fryer Oil", ["Batter", "Crackling", "Deep-Fry"]],
}
const SLOT_NOUNS := {
	"line": ["Feed", "Artery", "Aorta"], "nozzle": ["Spout", "Maw", "Throat"], "chassis": ["Cradle", "Rack", "Altar"],
	"pump": ["Plunger", "Bellows", "Heart"], "igniter": ["Wick", "Striker", "Crown"], "filter": ["Strainer", "Sieve", "Kidney"],
	"shroud": ["Mitt", "Mantle", "Shroud"],
}

static var EXO_TIER := 5             # LAB (exotics0940): the one exotic is built on its lane's top part (was T4)
static var EXOTICS := {}             # id -> {id, name, fuel, slot, rank, lane, faction, material, bonus {text, stats, mechanics, transform?}}
static var PARTS := {}               # id -> part entry (the lane's T4 part, renamed, with "exotic")


static func ensure() -> void:
	if EXOTICS.is_empty() and not ItemDB.ARCHETYPES.is_empty():
		_build()


static func all_ids() -> Array:
	ensure()
	return EXOTICS.keys()


static func get_exotic(id: String) -> Dictionary:
	ensure()
	return EXOTICS.get(id, {})


static func part(id: String) -> Dictionary:
	ensure()
	return PARTS.get(id, {})


static func id_of(fuel: String, slot: String, rank: int) -> String:
	return "exo_%s_%s_%d" % [FUEL_WORDS[fuel][0], slot, rank]


## v0.9.9: the one exotic of a fuel and slot.
static func id_for(fuel: String, slot: String) -> String:
	return id_of(fuel, slot, int(KEEP_RANK.get(slot, 1)))


## v0.9.9: an exotic id as it is now: a retired rank's id becomes its fuel and slot's exotic; "" if
## it isn't an exotic id at all.
static func current_id(id: String) -> String:
	ensure()
	if EXOTICS.has(id):
		return id
	var bits := id.split("_")
	if bits.size() != 4 or bits[0] != "exo" or not KEEP_RANK.has(bits[2]):
		return ""
	for fid in FUEL_WORDS:
		if FUEL_WORDS[fid][0] == bits[1]:
			return id_for(fid, bits[2])
	return ""


## The rank a (possibly retired) exotic id was (1-3), 0 if it isn't one.
static func id_rank(id: String) -> int:
	var bits := id.split("_")
	return clampi(int(bits[3]), 1, 3) if bits.size() == 4 and bits[0] == "exo" else 0


static func for_fuel(fuel: String) -> Array:
	ensure()
	var out := []
	for slot in SLOTS:
		out.append(id_for(fuel, slot))
	return out


static func material_of(fuel: String) -> String:
	for m in MATERIALS:
		if MATERIALS[m]["fuel"] == fuel:
			return m
	return ""


## Exotic materials that drop at a destination.
static func materials_at(dest: String) -> Array:
	var out := []
	for m in MAT_ORDER:
		if MATERIALS[m]["dest"] == dest:
			out.append(m)
	return out


static func _build() -> void:
	for fid in FUEL_WORDS:
		var w: Array = FUEL_WORDS[fid]
		for slot in SLOTS:
			var lanes := ItemDB.lanes_for_slot(slot)
			for r in [int(KEEP_RANK[slot])]:
				var id := id_of(fid, slot, r)
				var lane: String = lanes[mini(r - 1, lanes.size() - 1)] if not lanes.is_empty() else ""
				var e := {"id": id, "name": "%s %s" % [w[2][r - 1], SLOT_NOUNS[slot][r - 1]], "fuel": fid, "slot": slot, "rank": r,
					"lane": lane, "faction": FACTION_OF[fid], "material": material_of(fid), "bonus": _bonus(fid, slot, r)}
				EXOTICS[id] = e
				var base := ItemDB.part_def(ItemDB.lane_part(lane, EXO_TIER)) if lane != "" else {}
				var p: Dictionary = base.duplicate(true)
				p["name"] = e["name"]
				p["slot"] = slot
				p["tier"] = EXO_TIER
				p["exotic"] = id
				p["fuel"] = fid
				p["cost"] = int(RANK_CASH[r])
				p["desc"] = "Exotic. %s" % e["bonus"]["text"]
				PARTS[id] = p


## A fuel bonus: {text, stats, mechanics, transform?}. F is the fuel's name in the text.
static func _bonus(fid: String, slot: String, r: int) -> Dictionary:
	var F: String = FUEL_WORDS[fid][1]
	var sig := _signature(fid, slot, r)
	if not sig.is_empty():
		return sig
	var tuned := _tuned(fid, slot, r)
	if not tuned.is_empty():
		return tuned
	match slot:
		"line":
			match r:
				# v0.8.9 (the balance pass): each with stack damage, the Aorta with a primer too
				1: return _b("+30%% %s tank capacity and +1 %s regen/s; %s stacks +15%% damage" % [F, F, F], {"capacity_pct": 0.3, "regen_flat": 1.0, "potency_pct": 0.15})
				2: return _b("15%% of %s units cost no fuel, and its tank refills at a quarter speed while it fires; %s stacks +20%% damage" % [F, F], {"potency_pct": 0.2}, {"free_unit": 0.15, "fire_regen": 0.25})
				3: return _b("%s kills refill 3 units, an empty %s tank refills 40%% at once (every 20 s), and the first 60 %s units from a full tank deal +40%%; %s stacks +30%% damage" % [F, F, F, F],
					{"potency_pct": 0.3}, {"kill_refill": 3.0, "leftovers": 0.4, "primer_units": 60, "primer_bonus": 0.4})
		"nozzle":
			match r:
				1: return _b("Every %s hit also coats 1 nearby mutant" % F, {}, {"chain": 1})
				# v0.8.9: a quarter of the stacks (was half: the Maws were the strongest exotics by far)
				2: return _b("When a mutant burning with %s dies, its burn jumps to 2 nearby mutants (a quarter of its stacks)" % F, {}, {"spread_targets": 2, "spread_share": 0.25})
				3: return _b("%s stacks deal +50%% on mutants outside the cone and +30%% beyond 300 px" % F, {}, {"outside_bonus": 0.5, "far_bonus": 0.3})
		"chassis":
			match r:
				1: return _b("+45%% %s tank capacity" % F, {"capacity_pct": 0.45})
				2: return _b("The %s tank refills 50%% faster" % F, {"regen_pct": 0.5})
				3: return _b("The first 80 %s units from a full tank deal +100%%, and its tank refills twice as fast while another fires" % F, {}, {"primer_units": 80, "primer_bonus": 1.0, "inactive_regen": 1.0})
		"pump":
			match r:
				1: return _b("%s stacks +15%% damage" % F, {"potency_pct": 0.15})
				2: return _b("%s stacks +40%% damage while the gun is above 50%% heat" % F, {}, {"hot_bonus": 0.4})
				3: return _b("Swapping to %s fires +100%% flow for 2 s; %s stacks +50%% damage" % [F, F], {"potency_pct": 0.5}, {"swap_flow": 1.0})     # v0.8.9
		"igniter":
			match r:
				1: return _b("%s burns 25%% longer, and %s stacks +20%% damage while the gun is above 50%% heat" % [F, F], {"burn_pct": 0.25}, {"hot_bonus": 0.2})     # v0.8.9
				2: return _b("Burning %s kills explode for 2 stacks (80 px)" % F, {}, {"explode_stacks": 2, "explode_radius": 80.0})
		"filter":
			match r:
				1: return _b("%s +25%% vs shields and armor" % F, {"breaker_pct": 0.25})
				2: return _b("%s deals at least x1.0 against health, shields and armor, and +25%% vs health" % F, {"mult_health_pct": 0.25}, {"pool_floor": 1.0})
				3: return _b("%s stacks +40%% damage, and mutants burning with it die at once under 8%% health" % F, {"potency_pct": 0.4}, {"shatter": 0.08})
		"shroud":
			match r:
				# v0.9.9: the one shroud exotic: a little cooler, a harder slow, and its stacks punish the slowed
				1: return _b("%s runs 25%% cooler, mutants burning with it slow 15%%, and its stacks deal +25%% on slowed mutants" % F, {"heat_pct": -0.25}, {"chill": 0.15, "slowed_bonus": 0.25})
				2: return _b("%s runs 40%% cooler, and mutants burning with it slow 10%%" % F, {"heat_pct": -0.4}, {"chill": 0.1})
				3: return _b("%s runs 80%% cooler, and mutants burning with it slow 20%%" % F, {"heat_pct": -0.8}, {"chill": 0.2})
	return _b("", {})


## v0.8.9 (the balance pass): one fuel's version of a generic exotic, where the lab tuned it apart
## (Fryer Oil and Rad Syrup lift the gun's flow while loaded; Hooch and Thermite Wicks run a
## smaller hot bonus). {} = the generic one.
static func _tuned(fid: String, slot: String, r: int) -> Dictionary:
	var F: String = FUEL_WORDS[fid][1]
	match [fid, slot, r]:
		["fuel_fryer", "line", 1], ["fuel_rad", "line", 1]:
			return _b("+30%% %s tank capacity and +1 %s regen/s; %s stacks +15%% damage; while %s is loaded the gun's flow +6%%" % [F, F, F, F],
				{"capacity_pct": 0.3, "regen_flat": 1.0, "potency_pct": 0.15, "flow_pct": 0.06})
		["fuel_rad", "line", 2]:
			return _b("15%% of %s units cost no fuel, and its tank refills at a quarter speed while it fires; %s stacks +20%% damage; while %s is loaded the gun's flow +9%%" % [F, F, F],
				{"potency_pct": 0.2, "flow_pct": 0.09}, {"free_unit": 0.15, "fire_regen": 0.25})
		["fuel_fryer", "line", 3]:
			return _b("%s kills refill 3 units, an empty %s tank refills 40%% at once (every 20 s), and the first 60 %s units from a full tank deal +40%%" % [F, F, F],
				{}, {"kill_refill": 3.0, "leftovers": 0.4, "primer_units": 60, "primer_bonus": 0.4})
		["fuel_rad", "line", 3]:      # v0.9.9: the gun-flow extras are gone
			return _b("%s kills refill 3 units, and an empty %s tank refills 40%% at once (every 20 s); %s stacks +30%% damage" % [F, F, F],
				{"potency_pct": 0.3}, {"kill_refill": 3.0, "leftovers": 0.4})
		["fuel_hooch", "igniter", 1], ["fuel_thermite", "igniter", 1]:
			return _b("%s burns 25%% longer, and %s stacks +10%% damage while the gun is above 50%% heat" % [F, F], {"burn_pct": 0.25}, {"hot_bonus": 0.1})
		["fuel_fryer", "igniter", 1], ["fuel_rad", "igniter", 1]:
			return _b("%s burns 40%% longer, and its stacks deal +15%% damage; while %s is loaded the gun's flow +6%%" % [F, F],
				{"burn_pct": 0.4, "potency_pct": 0.15, "flow_pct": 0.06})
		["fuel_fryer", "filter", 1], ["fuel_rad", "filter", 1]:
			return _b("%s +25%% vs shields and armor; while %s is loaded the gun's flow +6%%" % [F, F], {"breaker_pct": 0.25, "flow_pct": 0.06})
		["fuel_rad", "pump", 2]:
			return _b("%s stacks +20%% damage, and +25%% more while the gun is above 50%% heat" % F,
				{"potency_pct": 0.2}, {"hot_bonus": 0.25})
	return {}


## Each fuel's own top-rank effects (its old 4-piece transformation, and one more).
static func _signature(fid: String, slot: String, r: int) -> Dictionary:
	if r != int(KEEP_RANK.get(slot, 3)) or slot == "shroud":     # v0.9.9: each signature sits on its slot's one exotic
		return {}
	match [fid, slot]:
		["fuel_lard", "igniter"]:
			return _b("GREASE BOMB: burning Lard kills explode for 3 stacks in a wide blast (100 px); Lard stacks +40% damage", {"potency_pct": 0.4},
				{"explode_stacks": 3, "explode_radius": 100.0}, {"name": "Grease Bomb", "color": "ffe080", "heat_mult": 1.0})
		["fuel_lard", "line"]:
			return _b("LEFTOVERS: an empty Lard tank refills 50% at once (every 20 s); Lard stacks +50% damage", {"potency_pct": 0.5}, {"leftovers": 0.5})
		["fuel_napalm", "igniter"]:
			return _b("FROST NAPALM: Napalm runs 50% cooler, and mutants burning with it slow 15%", {}, {"chill": 0.15},
				{"name": "Frost Napalm", "color": "9fe8ff", "heat_mult": 0.5})
		["fuel_napalm", "nozzle"]:
			return _b("STICKY RAIN: Napalm kills leave a burning puddle (1 stack a tick for 2 s, 70 px); Napalm stacks +40% outside the cone", {},
				{"cloud_stacks": 1, "cloud_seconds": 2.0, "cloud_radius": 70.0, "outside_bonus": 0.4})
		["fuel_thermite", "igniter"]:
			return _b("MOLTEN SLAG: Thermite kills leave a burning pool (2 stacks a tick for 1.5 s, 60 px); Thermite +30% vs armor", {"mult_armor_pct": 0.3},
				{"cloud_stacks": 2, "cloud_seconds": 1.5, "cloud_radius": 60.0}, {"name": "Molten Slag", "color": "ff5020", "heat_mult": 1.0})
		["fuel_thermite", "filter"]:
			return _b("SLAG CUTTER: Thermite +60% vs shields and armor, and mutants burning with it die at once under 10% health", {"breaker_pct": 0.6}, {"shatter": 0.1})
		["fuel_ion", "igniter"]:
			return _b("ARC GEL: every Ion Gel hit chains to 3 nearby mutants, and breaking a shield stuns for 1 s; Ion Gel stacks +40% damage", {"potency_pct": 0.4},
				{"chain": 3, "stun_on_shield_break": 1.0}, {"name": "Arc Gel", "color": "b8f8ff", "heat_mult": 1.0})
		["fuel_ion", "filter"]:
			return _b("OVERLOAD: Ion Gel +80% vs shields, and breaking a shield stuns for 1.5 s", {"mult_shield_pct": 0.8}, {"stun_on_shield_break": 1.5})
		["fuel_hooch", "igniter"]:
			return _b("STILL HOT: Hooch units also apply a stack of the fuel fired before them; Hooch stacks +60% damage", {"potency_pct": 0.6},
				{"still_hot": 1.0}, {"name": "Smuggler's Hooch", "color": "e8e0b0", "heat_mult": 1.0})
		["fuel_hooch", "shroud"]:
			return _b("PRESSURE COOKER: with Hooch loaded, reaching 100% heat starts 3 s with no overheat damage and +50% flow, then heat drops to 0 (once per 45 s); Hooch runs 20% cooler", {"heat_pct": -0.2},
				{"pressure_cooker": 1.0})
		["fuel_rad", "igniter"]:
			return _b("CRITICAL MASS: a mutant carrying 100+ Rad stacks takes +50% from every burn, and Rad Syrup ages 50% faster; Rad Syrup stacks +40% damage", {"potency_pct": 0.4},
				{"critical_mass": 100, "age_speed": 0.5}, {"name": "Hot Syrup", "color": "b6ff3a", "heat_mult": 1.0})
		["fuel_fryer", "igniter"]:
			return _b("BATTERED: mutants within 220 px take +1.2% per stack on them (up to +70%), and Fryer Oil's fried cuts sell for +50% (not +25%); Fryer Oil stacks +30% damage", {"potency_pct": 0.3},
				{"battered": 0.012, "battered_cap": 0.7, "battered_range": 220.0, "fried": 0.5}, {"name": "Batter", "color": "ffb347", "heat_mult": 1.0})
		["fuel_fryer", "nozzle"]:
			return _b("SPLATTER: Fryer Oil stacks +80% within 220 px of the muzzle", {}, {"near_pct": 0.8, "near_range": 220.0})
	return {}


static func _b(text: String, stats: Dictionary, mechanics: Dictionary = {}, transform: Dictionary = {}) -> Dictionary:
	var d := {"text": text, "stats": stats, "mechanics": mechanics}
	if not transform.is_empty():
		d["transform"] = transform
	return d
