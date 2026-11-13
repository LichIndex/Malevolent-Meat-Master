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
	var out := ""
	if Balance.FLARE_SETS.has(set_id) and Balance.FLARE_T5 > 0.0:
		out = "Five pieces: Flare-up. Each T5 piece of the five adds %d%%. A volley landing on something close (the six nearest mutants, or within %d px) that flares hits x%s and costs no fuel." % [
			roundi(Balance.FLARE_T5 * Balance.SET_FIVE_SCALE * 100.0), roundi(Balance.FLARE_RANGE), String.num(Balance.FLARE_MULT, 1).trim_suffix(".0")]
	elif Balance.T5FX.has(set_id):
		var kind := String(Balance.T5FX[set_id])
		var ch := float(Balance.T5FX_KIND_CHANCE.get(kind, Balance.T5FX_CHANCE)) * Balance.SET_FIVE_SCALE * 100.0
		var chs := String.num(ch, 1).trim_suffix(".0")
		var m := String.num(Balance.T5FX_MULT, 1).trim_suffix(".0")
		match kind:
			"far":
				out = "Five pieces: Long Shot. Each T5 piece of the five adds %s%%. On a volley that takes it, what stands beyond the long-range line (%d px) is hit x%s." % [chs, roundi(Balance.FAR_FROM), String.num(Balance.T5FX_MULT * 1.25, 2).trim_suffix("0").trim_suffix(".")]
			"hot":
				out = "Five pieces: Blowoff. Each T5 piece of the five adds %s%%. At 50%% heat or more, a volley that takes it hits x%s and makes no heat." % [chs, m]
			"low":
				out = "Five pieces: Second Helping. Each T5 piece of the five adds %s%%. With the tank under half, a volley that takes it hits x%s and costs no fuel." % [chs, m]
			"swap":
				out = "Five pieces: Fresh Tank. Each T5 piece of the five adds %s%%. Within %s s of a swap, a volley that takes it hits x%s and costs no fuel." % [chs, String.num(Balance.T5FX_SWAP_WINDOW, 1), m]
			# v0.9.42: the sets outside the styles
			"cold":
				out = "Five pieces: Cold Snap. Each T5 piece of the five adds %s%%. A volley that takes it hits x%s on every mutant that is slowed, stunned or frozen." % [chs, m]
			"sear":
				out = "Five pieces: Sear. Each T5 piece of the five adds %s%%. A volley that takes it hits x%s on everything at the far end of your flame (the last %d%% of its reach)." % [chs, m, roundi((1.0 - Balance.T5FX_SEAR_FROM) * 100.0)]
			"seam":
				out = "Five pieces: Seam. Each T5 piece of the five adds %s%%. A volley that takes it hits x%s on every mutant with a shield or armor still up." % [chs, m]
			"plate":
				out = "Five pieces: Heaped Plate. Each T5 piece of the five adds %s%%. A volley that takes it hits x%s on every mutant already carrying %d stacks or more." % [chs, m, Balance.T5FX_PLATE_STACKS]
			"eureka":
				out = "Five pieces: Eureka. Each T5 piece of the five adds %s%%. A volley that takes it hits x%s on every mutant a reaction went off on in the last %s s." % [chs, m, String.num(Balance.T5FX_EUREKA_WINDOW, 1).trim_suffix(".0")]
			"mitt":
				out = "Five pieces: Hot Handle. Each T5 piece of the five adds %s%%. A volley that takes it hits x%s on everything close (the six nearest mutants, or within 220 px) and shoves it: slowed %d%% for %s s." % [chs, m, roundi(Balance.T5FX_MITT_SLOW * 100.0), String.num(Balance.T5FX_MITT_S, 1)]
			"prime":
				out = "Five pieces: Prime Cut. Each T5 piece of the five adds %s%%. A volley that takes it hits x%s on elites and bosses." % [chs, m]
			"round":
				out = "Five pieces: One More Round. Each T5 piece of the five adds %s%%. For %s s after the threat level rises, a volley that takes it hits x%s and makes no heat." % [chs, String.num(Balance.T5FX_ROUND_WINDOW, 1).trim_suffix(".0"), m]
	return out


## v0.9.34: what a set's pieces add by themselves (the plain bonus on every stack, by the piece's tier), "" if nothing.
static func piece_text(set_id: String) -> String:
	var k := float(Balance.SET_BONUS_MULT.get(set_id, 1.0))
	if k <= 0.0 or Balance.SET_PIECE_BONUS.is_empty():
		return ""
	var bits := PackedStringArray()
	for tier in range(1, Balance.SET_PIECE_BONUS.size()):
		bits.append("%s%%" % String.num(float(Balance.SET_PIECE_BONUS[tier]) * k * 100.0, 1).trim_suffix(".0"))
	return "From 2 pieces, each of your four best adds to every stack by its tier (T1 to T5): %s." % " / ".join(bits)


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
