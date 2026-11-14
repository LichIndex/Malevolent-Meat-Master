class_name ExoticDB
extends RefCounted
## v0.7.8: exotic parts. Three for every fuel in every slot (7 fuels x 7 slots x 3 = 147; v0.9.7 cut
## the tank-mod ones). Each one reshapes its fuel wherever that fuel is loaded.
## Its effect is a fuel bonus like a set bonus (stats, mechanics, and on the top rank's igniter a
## fuel transformation such as Grease Bomb or Frost Napalm).
##
## Getting one: buy its blueprint from the faction that deals in its fuel, with favor (earned with
## reputation; rank I needs reputation level 2, II level 3, III level 4), then craft it at the
## workbench from Energy Sprinkles, the slot's material and the fuel's exotic material, which drops
## only at one destination (target farming). (Blueprint Shards were part of the cost until v0.9.24.)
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

static var EXO_TIER := 5             # v0.9.41: the one exotic is built on its lane's top part (was T4)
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


## v0.9.41: an exotic's bonus is its rule from ExoticTable (the lab's numbers): {text, stats, mechanics, transform?}.
## No flat stats: an exotic is its rule.
static func _bonus(fid: String, slot: String, r: int) -> Dictionary:
	var t: Dictionary = ExoticTable.RULES.get(id_of(fid, slot, r), {})
	if t.is_empty():
		return _b("", {})
	return _b("%s: %s" % [String(t["rule"]).to_upper(), t["text"]], {}, t["mechanics"], t.get("transform", {}))


## The rule's name ("Plague", "EMP"), "" for an unknown id.
static func rule_name(id: String) -> String:
	return String(ExoticTable.RULES.get(id, {}).get("rule", ""))


static func _b(text: String, stats: Dictionary, mechanics: Dictionary = {}, transform: Dictionary = {}) -> Dictionary:
	var d := {"text": text, "stats": stats, "mechanics": mechanics}
	if not transform.is_empty():
		d["transform"] = transform
	return d
