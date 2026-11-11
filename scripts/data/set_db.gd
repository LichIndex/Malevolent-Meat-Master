class_name SetDB
extends RefCounted
## Sets and set pieces. They are content files in res://content/sets/ (see
## CONTENT_GUIDE.md); the Content autoload loads them into these tables:
##   SETS[id]   = {name, fuel ("" = all), color, dest ("" = anywhere), rare,
##                 pieces: [piece ids], bonus: {2|3|4: {text, stats, mechanics, transform?}}}
##   PIECES[id] = a part entry like ItemDB.PARTS, plus "set".
## 2 pieces = mild, 3 = moderate, 4 = huge (usually a fuel transformation).

static var SETS: Dictionary = {}
static var PIECES: Dictionary = {}

## v0.9.24 (the parts): the five sets retired (one a style), each into the survivor of its style whose
## lines took its best. A retired piece in an old save becomes the survivor's piece of the same slot.
const RETIRED_SETS := {"pit_boss": "grease", "steeple": "meltdown", "foundry": "boiler_room", "thrift_shop": "slow_cooker", "cocktail_hour": "moonshine_run"}


## The surviving piece a retired set's piece id becomes ("" if it isn't one).
static func retired_piece(pid: String) -> String:
	for old in RETIRED_SETS:
		if pid.begins_with(old + "_"):
			var slot := ""
			var tail := pid.trim_prefix(old + "_")
			# the old ids named the slot (steeple_pump) or a nickname (grease_gun): go by what's left after
			# the set, then by the slot word
			for cand in [tail]:
				if cand in ItemDB.SLOTS:
					slot = cand
			if slot == "":
				slot = _OLD_PIECE_SLOTS.get(pid, "")
			if slot == "":
				return ""
			var ns: String = RETIRED_SETS[old]
			for np in PIECES:
				if String(PIECES[np].get("set", "")) == ns and String(PIECES[np].get("slot", "")) == slot:
					return np
	return ""


## The retired sets' pieces whose ids didn't name their slot.
const _OLD_PIECE_SLOTS := {"foundry_cradle": "chassis", "foundry_bellows": "pump", "foundry_spout": "nozzle"}


## v0.9.33: the flare-up line of a Brawler set ("" for the others), for wherever a set's bonuses are listed.
static func flare_text(set_id: String) -> String:
	if not Balance.FLARE_SETS.has(set_id) or Balance.FLARE_T5 <= 0.0:
		return ""
	return "Flare-up: each T5 piece adds %d%%. A volley landing within %d px that flares hits x%s and costs no fuel." % [
		roundi(Balance.FLARE_T5 * 100.0), roundi(Balance.FLARE_RANGE), String.num(Balance.FLARE_MULT, 1).trim_suffix(".0")]


static func set_color(set_id: String) -> Color:
	return Color(SETS[set_id]["color"]) if SETS.has(set_id) else Color.WHITE


## Sets whose pieces drop most at a destination.
static func sets_at(dest: String) -> Array:
	var out := []
	for id in SETS:
		if SETS[id]["dest"] == dest and not SETS[id]["rare"]:
			out.append(id)
	# v0.9.24: a retired set's home is its survivor's second home, so every map still has a set to farm
	if SECOND_HOMES.has(dest) and SETS.has(SECOND_HOMES[dest]) and not out.has(SECOND_HOMES[dest]):
		out.append(SECOND_HOMES[dest])
	return out


const SECOND_HOMES := {"tank_graveyard": "grease", "neon_strip": "meltdown", "rust_flats": "boiler_room", "junk_bazaar": "slow_cooker", "food_court": "moonshine_run"}


static func rare_sets() -> Array:
	var out := []
	for id in SETS:
		if SETS[id]["rare"]:
			out.append(id)
	return out


static func common_sets() -> Array:
	var out := []
	for id in SETS:
		if not SETS[id]["rare"]:
			out.append(id)
	return out
