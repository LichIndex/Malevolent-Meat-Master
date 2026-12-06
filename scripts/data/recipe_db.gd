class_name RecipeDB
extends RefCounted
## v0.9.88, the loot overhaul: parts are built, materials are hunted. Every name and number of it is here:
## the named materials, who drops what and how often, and what each thing asks for. The page the user read
## (claude/recipe-table-v0988-loot-overhaul) is drawn from these tables by tools/loot/recipes.py.
##
## Named materials are kept in GameState.named (id -> count) and can stand in any cost dictionary beside
## cash, the commons and the exotic materials. Ids: "mut_<mutant type>", "plc_<place>", "tro_<place>" and RARE.
## A cost may also ask for any mix of a theme's trophies or place materials: "tro@<theme>", "plc@<theme>".

# ------------------------------------------------------------------------------------------ the materials
## The five mutant materials: the game's mutant type -> its material's name.
const MUTANT := {
	"skitter": "Creeper Sinew",
	"shambler": "Drudge Knuckle",
	"glowbag": "Leaker Gland",
	"scrapper": "Platehide Scute",
	"hulk": "Behemoth Tusk",
}
const MUTANT_ORDER := ["skitter", "shambler", "glowbag", "scrapper", "hulk"]
const MUTANT_COLOR := {"skitter": "c8a878", "shambler": "b8b0a0", "glowbag": "8fe06a", "scrapper": "c08a5a", "hulk": "e6dcc0"}
## A mutant drops its material one time in this many (times its loot weight). A bigger mutant drops more often,
## so the five come out about even where no kind is favoured.
const DROP_ONE_IN := {"skitter": 20, "shambler": 20, "glowbag": 15, "scrapper": 15, "hulk": 5}

## A place's material (its elites carry it) and its boss's trophy.
const PLACE := {
	"outskirts": "Smokehouse Ash", "junk_bazaar": "Bazaar Trinket", "drive_in": "Scorched Reel", "food_court": "Mall Token",
	"rust_flats": "Baron's Rivet", "scrap_mountain": "Prayer Gear", "tank_graveyard": "Tread Link", "smelter_pits": "Pit Clinker",
	"glow_crater": "Crater Glass", "reactor_row": "Reactor Rod", "neon_strip": "Neon Tube", "static_fields": "Fulgurite",
	"sewer_delta": "Sewer Pearl", "flesh_farms": "Rancher's Brand", "fungal_bog": "Bog Cap", "bloat_marsh": "Bloat Bladder",
}
const TROPHY := {
	"outskirts": "Gristle's Jawbone", "junk_bazaar": "The King's Purse", "drive_in": "The Second Head", "food_court": "The Bottomless Stomach",
	"rust_flats": "Colossus Rivet", "scrap_mountain": "Titan Bolt", "tank_graveyard": "The Hog's Snout Plate", "smelter_pits": "Golem Core",
	"glow_crater": "The Glowing Femur", "reactor_row": "The Choirmaster's Baton", "neon_strip": "The Velvet Rope", "static_fields": "The Storm Rod",
	"sewer_delta": "The Matriarch's Crown", "flesh_farms": "The Prize Ribbon", "fungal_bog": "The Mother Spore", "bloat_marsh": "The Bloat Cork",
}
const RARE := "ichor"
const RARE_NAME := "Black Ichor"
const RARE_COLOR := "9a5cff"
const TROPHY_COLOR := "ffd24a"

# ------------------------------------------------------------------------------------------ what a run drops
## Every five threat levels: 1 trophy (the boss), 3 of the place's material, about 9 mutant materials.
const PLACE_PER_LEVEL := 0.6          # the next elite killed carries one, this many times a level
## Depth gives more: from this threat level every named drop is this many.
const DEPTH := [[30, 2], [40, 3]]
## A boss drops Black Ichor one time in this many, from this threat level.
const ICHOR_ONE_IN := [[0, 4], [30, 2], [40, 1]]
## Trophies start at this threat level (the recipe survey's A1: bosses come from threat 5).
const TROPHY_FROM := 0
## A cat's trip, each hour: of the place's material, and mutant materials (the kinds that place has).
const CAT_PLACE_HOUR := 1.0
const CAT_MUTANT_HOUR := 3.0

# ------------------------------------------------------------------------------------------ the recipes
## The slot decides the mutant material.
const SLOT_MUTANT := {"line": "skitter", "nozzle": "shambler", "chassis": "hulk", "pump": "glowbag", "igniter": "shambler", "filter": "skitter", "shroud": "scrapper"}
## A step to this tier: a lane part asks this many of its slot's mutant material...
const LANE_STEP := {1: 0, 2: 0, 3: 3, 4: 6, 5: 9}
## ...and a set piece [its home's boss's trophies, its home's material, its slot's mutant material].
static var SET_STEP := {1: [0, 1, 0], 2: [0, 2, 0], 3: [0, 3, 9], 4: [1, 9, 18], 5: [5, 18, 27]}      # v0.9.91 (D2): tiers 4 and 5 ask real amounts (they were [0, 6, 18] and [3, 9, 27])
## v0.9.91 (D2): an exotic asks [trophies, place materials] of its faction's turf, beside its Sprinkles and its fuel's material.
static var EXOTIC := [5, 20]
## A keystone: [trophies of its theme (any mix), that theme's place materials (any mix), its slot's mutant material, Black Ichor].
const KEYSTONE := [5, 15, 45, 1]
## Raising a crafted T4 keystone to T5: [theme trophies, theme place materials, slot mutant material].
const KEYSTONE_T5_STEP := [3, 9, 27]
const KEY_THEME := {
	"can_opener": "armor", "fever_grip": "armor", "dead_mans_grip": "armor", "cryo_tap": "armor",
	"double_distill": "balanced", "gatling_drum": "balanced", "short_fuse": "balanced", "trophy_rack": "balanced",
	"flashpoint": "shield", "reaction_chamber": "shield", "capacitor": "shield", "marinade": "shield",
	"feeding_frenzy": "health", "point_blank": "health", "mist": "health", "carrier": "health",
}
## A boss's mark: [its trophy, its place's material, the part's slot's mutant material].
const MARK := [1, 3, 9]
## What a mark does, by its boss's theme: the kit's multiplier against that pool (Balanced: against all three).
const MARK_POOL := {"armor": 0.10, "shield": 0.10, "health": 0.10, "balanced": 0.04}
## A mutation asks this many of its mutant material (and Chemicals as before).
const MUTATION := 9
const MUTATION_MUTANT := {
	"opportunist": "skitter", "steady": "skitter", "deadeye": "skitter", "flashburn": "skitter", "head_start": "skitter", "close_quarters": "skitter",
	"dregs": "shambler", "primed": "shambler", "pent_up": "shambler", "alchemist": "shambler", "follow_through": "shambler", "slugger": "shambler",
	"toxic": "glowbag", "volatile": "glowbag", "spread": "glowbag", "chill": "glowbag", "kindling": "glowbag", "outbreak": "glowbag",
	"anvil": "scrapper", "marked": "scrapper", "backfire": "scrapper", "shrapnel": "scrapper", "sunder": "scrapper", "catalytic_spark": "scrapper",
	"cull": "hulk", "overkill": "hulk", "fixated": "hulk", "crowd_pleaser": "hulk", "bloodlust": "hulk", "aftershock": "hulk",
}
## Black Ichor sets a greater roll into one affix.
const GREATER := 1
## A set with no home of its own.
const SET_HOME := {"hellmouth": "neon_strip"}
## One number scales every named amount in a recipe (set by the unattended careers before release).
static var SCALE := 1.0


# ------------------------------------------------------------------------------------------ ids and names
static func mutant_id(type_id: String) -> String:
	return "mut_" + type_id


static func place_id(dest: String) -> String:
	return "plc_" + dest


static func trophy_id(dest: String) -> String:
	return "tro_" + dest


static func has(id: String) -> bool:
	if id == RARE:
		return true
	if id.begins_with("mut_"):
		return MUTANT.has(id.substr(4))
	if id.begins_with("plc_"):
		return PLACE.has(id.substr(4))
	if id.begins_with("tro_"):
		return TROPHY.has(id.substr(4))
	return false


## "tro@armor" / "plc@armor": any mix of that theme's trophies / place materials.
static func is_pool(id: String) -> bool:
	return (id.begins_with("tro@") or id.begins_with("plc@")) and WorldDB.THEMES.has(id.substr(4))


## The materials a pool cost can be paid from.
static func pool_ids(id: String) -> Array:
	var out := []
	if not is_pool(id):
		return out
	var th := id.substr(4)
	for d in WorldDB.DEST_ORDER:
		if String(WorldDB.DESTINATIONS[d]["theme"]) == th:
			out.append(("tro_" if id.begins_with("tro@") else "plc_") + d)
	return out


static func family(id: String) -> String:
	if id == RARE:
		return "rare"
	if id.begins_with("mut_"):
		return "mutant"
	if id.begins_with("plc"):
		return "place"
	if id.begins_with("tro"):
		return "trophy"
	return ""


static func mat_name(id: String) -> String:
	if id == RARE:
		return RARE_NAME
	if is_pool(id):
		var th := String(WorldDB.THEMES[id.substr(4)]["name"])
		return "%s %s" % [th, "trophies" if id.begins_with("tro@") else "place materials"]
	if id.begins_with("mut_"):
		return String(MUTANT.get(id.substr(4), id))
	if id.begins_with("plc_"):
		return String(PLACE.get(id.substr(4), id))
	if id.begins_with("tro_"):
		return String(TROPHY.get(id.substr(4), id))
	return id


static func color(id: String) -> Color:
	if id == RARE:
		return Color(RARE_COLOR)
	if id.begins_with("mut_"):
		return Color(String(MUTANT_COLOR.get(id.substr(4), "c0c0c0")))
	if id.begins_with("tro"):
		return Color(TROPHY_COLOR)
	if id.begins_with("plc_"):
		return Color(String(WorldDB.THEMES[String(WorldDB.DESTINATIONS[id.substr(4)]["theme"])]["color"]))
	if is_pool(id):
		return Color(String(WorldDB.THEMES[id.substr(4)]["color"]))
	return Color.WHITE


## Every named material, in the order they are listed: the five mutants', each place's material and trophy, Black Ichor.
static func all_ids() -> Array:
	var out := []
	for t in MUTANT_ORDER:
		out.append(mutant_id(t))
	for d in WorldDB.DEST_ORDER:
		out.append(place_id(d))
	for d in WorldDB.DEST_ORDER:
		out.append(trophy_id(d))
	out.append(RARE)
	return out


## Where a material comes from, in words (the Map's list, a recipe's tooltip).
static func source(id: String) -> String:
	if id == RARE:
		return "bosses, now and then (always from threat %d)" % int(ICHOR_ONE_IN[ICHOR_ONE_IN.size() - 1][0])
	if id.begins_with("mut_"):
		var t := id.substr(4)
		var fav := []
		for d in WorldDB.DEST_ORDER:
			if float(WorldDB.DESTINATIONS[d]["roster"].get(t, 1.0)) > 1.0:
				fav.append(String(WorldDB.DESTINATIONS[d]["name"]))
		var who := String(EnemyDB.TYPES[t]["name"])
		return "%ss, anywhere%s" % [who, "" if fav.is_empty() else " (most at %s)" % ", ".join(fav)]
	if id.begins_with("plc_"):
		return "elites at %s" % String(WorldDB.DESTINATIONS[id.substr(4)]["name"])
	if id.begins_with("tro_"):
		return "%s, the boss of %s" % [BossDB.boss_name(id.substr(4)), String(WorldDB.DESTINATIONS[id.substr(4)]["name"])]
	if is_pool(id):
		var names := []
		for p in pool_ids(id):
			names.append(mat_name(p))
		return "any of: %s" % ", ".join(names)
	return ""


## The places a material drops at ([] = anywhere). For a mutant's: the places that favour it.
static func places(id: String) -> Array:
	if id.begins_with("plc_") or id.begins_with("tro_"):
		return [id.substr(4)]
	if is_pool(id):
		var out := []
		for p in pool_ids(id):
			out.append(String(p).substr(4))
		return out
	if id.begins_with("mut_"):
		var fav := []
		for d in WorldDB.DEST_ORDER:
			if float(WorldDB.DESTINATIONS[d]["roster"].get(id.substr(4), 1.0)) > 1.0:
				fav.append(d)
		return fav
	return []


# ------------------------------------------------------------------------------------------ drops
static func depth_mult(threat_level: int) -> int:
	var m := 1
	for row in DEPTH:
		if threat_level >= int(row[0]):
			m = int(row[1])
	return m


static func ichor_one_in(threat_level: int) -> int:
	var n := 0
	for row in ICHOR_ONE_IN:
		if threat_level >= int(row[0]):
			n = int(row[1])
	return n


# ------------------------------------------------------------------------------------------ recipes
static func _amount(n: int) -> int:
	return 0 if n <= 0 else maxi(1, int(round(float(n) * SCALE)))


static func set_home(set_id: String) -> String:
	if SET_HOME.has(set_id):
		return String(SET_HOME[set_id])
	return String(SetDB.SETS.get(set_id, {}).get("dest", ""))


## The named materials one step to `tier` asks of a lane part in this slot.
static func lane_step(slot: String, tier: int) -> Dictionary:
	var out := {}
	var n := _amount(int(LANE_STEP.get(tier, 0)))
	if n > 0 and SLOT_MUTANT.has(slot):
		out[mutant_id(String(SLOT_MUTANT[slot]))] = n
	return out


## ...and of a piece of this set in this slot.
static func set_step(set_id: String, slot: String, tier: int) -> Dictionary:
	var out := {}
	var row: Array = SET_STEP.get(tier, [0, 0, 0])
	var h := set_home(set_id)
	if h != "":
		if _amount(int(row[0])) > 0:
			out[trophy_id(h)] = _amount(int(row[0]))
		if _amount(int(row[1])) > 0:
			out[place_id(h)] = _amount(int(row[1]))
	if _amount(int(row[2])) > 0 and SLOT_MUTANT.has(slot):
		out[mutant_id(String(SLOT_MUTANT[slot]))] = _amount(int(row[2]))
	return out


static func keystone_cost(key_id: String, slot: String) -> Dictionary:
	var th := String(KEY_THEME.get(key_id, "balanced"))
	var out := {"tro@" + th: _amount(int(KEYSTONE[0])), "plc@" + th: _amount(int(KEYSTONE[1])), RARE: maxi(1, int(KEYSTONE[3]))}
	if SLOT_MUTANT.has(slot):
		out[mutant_id(String(SLOT_MUTANT[slot]))] = _amount(int(KEYSTONE[2]))
	return out


static func keystone_step(key_id: String, slot: String, tier: int) -> Dictionary:
	if tier < 5:
		return {}
	var th := String(KEY_THEME.get(key_id, "balanced"))
	var out := {"tro@" + th: _amount(int(KEYSTONE_T5_STEP[0])), "plc@" + th: _amount(int(KEYSTONE_T5_STEP[1]))}
	if SLOT_MUTANT.has(slot):
		out[mutant_id(String(SLOT_MUTANT[slot]))] = _amount(int(KEYSTONE_T5_STEP[2]))
	return out


static func mark_cost(dest: String, slot: String) -> Dictionary:
	var out := {trophy_id(dest): _amount(int(MARK[0])), place_id(dest): _amount(int(MARK[1]))}
	if SLOT_MUTANT.has(slot):
		out[mutant_id(String(SLOT_MUTANT[slot]))] = _amount(int(MARK[2]))
	return out


static func mutation_cost(behavior: String) -> Dictionary:
	if not MUTATION_MUTANT.has(behavior):
		return {}
	return {mutant_id(String(MUTATION_MUTANT[behavior])): _amount(MUTATION)}


static func greater_cost() -> Dictionary:
	return {RARE: GREATER}


## What a mark does: {pool: bonus} for the boss of this place.
static func mark_bonus(dest: String) -> Dictionary:
	var th := String(WorldDB.DESTINATIONS.get(dest, {}).get("theme", "balanced"))
	var b := float(MARK_POOL.get(th, 0.0))
	if th == "balanced":
		return {"health": b, "armor": b, "shield": b}
	return {th: b}


static func mark_text(dest: String) -> String:
	var th := String(WorldDB.DESTINATIONS.get(dest, {}).get("theme", "balanced"))
	var b := int(round(float(MARK_POOL.get(th, 0.0)) * 100.0))
	if th == "balanced":
		return "+%d%% against health, armor and shields" % b
	return "+%d%% against %s" % [b, "shields" if th == "shield" else th]
