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
		out = "Five pieces: Flare-up. Each T5 piece of the five adds %s%%. A volley landing on something close (the six nearest mutants, or within %d px) that flares hits x%s and costs no fuel." % [
			_n(Balance.FLARE_T5 * Balance.SET_FIVE_SCALE * 100.0, 1), roundi(Balance.FLARE_RANGE), String.num(Balance.FLARE_MULT, 1).trim_suffix(".0")]
	elif Balance.T5FX.has(set_id):
		out = fx_text(String(Balance.T5FX[set_id]))
	return out


## v0.9.42: a five-piece effect in words, from its entry in Balance.T5FX_DEF.
static func fx_text(kind: String) -> String:
	var d: Dictionary = Balance.T5FX_DEF.get(kind, {})
	if d.is_empty():
		return ""
	var ch := float(Balance.T5FX_KIND_CHANCE.get(kind, Balance.T5FX_CHANCE)) * Balance.SET_FIVE_SCALE * 100.0
	if d.has("always"):
		return "Five pieces: %s. Each T5 piece of the five adds %s%% of its strength: %s." % [String(Balance.T5FX_NAMES.get(kind, kind)), _n(ch, 1), String(d["always"])]
	var out := "Five pieces: %s. Each T5 piece of the five adds %s%%. " % [String(Balance.T5FX_NAMES.get(kind, kind)), _n(ch, 1)]
	var when := ""
	match String(d.get("when", "")):
		"hot":
			when = "At 50% heat or more, a"
		"cool":
			when = "Under 50% heat, a"
		"low":
			when = "With the tank under half, a"
		"swap":
			when = "Within %s s of a swap, a" % _n(Balance.T5FX_SWAP_WINDOW, 1)
		"round":
			when = "For %s s after the threat level rises, a" % _n(Balance.T5FX_ROUND_WINDOW, 1)
		"streak":
			when = "At a kill streak of %d or more, a" % roundi(Balance.T5FX_STREAK)
		_:
			when = "A"
	var whom := ""
	var them := "what it hits"
	match String(d.get("target", "")):
		"far":
			whom = " on what stands beyond the long-range line (%d px)" % roundi(Balance.FAR_FROM)
		"cold":
			whom = " on every mutant that is slowed, stunned or frozen"
		"sear":
			whom = " on everything at the far end of your flame (the last %d%% of its reach)" % roundi((1.0 - Balance.T5FX_SEAR_FROM) * 100.0)
		"seam":
			whom = " on every mutant with a shield or armor still up"
		"plate":
			whom = " on every mutant already carrying %d stacks or more" % Balance.T5FX_PLATE_STACKS
		"eureka":
			whom = " on every mutant a reaction went off on in the last %s s" % _n(Balance.T5FX_EUREKA_WINDOW, 1)
		"close":
			whom = " on everything close (the six nearest mutants, or within 220 px)"
		"elite":
			whom = " on elites and bosses"
	if whom != "":
		them = "them"
	var mult := float(d.get("mult", Balance.T5FX_MULT))
	out += "%s volley that takes it hits x%s%s" % [when, _n(mult, 2), whom]
	if d.has("elite_mult"):
		out += " (x%s on elites and bosses)" % _n(mult * float(d["elite_mult"]), 2)
	var perks := PackedStringArray()
	if d.has("free"):
		perks.append("costs no fuel")
	if d.has("noheat"):
		perks.append("makes no heat")
	if d.has("wide"):
		perks.append("fans out %d%% wider" % roundi((float(d["wide"]) - 1.0) * 100.0))
	if d.has("reach"):
		perks.append("reaches %d%% further" % roundi((float(d["reach"]) - 1.0) * 100.0))
	if d.has("stun"):
		perks.append("stuns %s for %s s" % [them, _n(float(d["stun"]), 2)])
	if d.has("slow"):
		perks.append("slows %s %d%% for %s s" % [them, roundi(float(d["slow"]) * 100.0), _n(float(d.get("slow_s", 1.5)), 1)])
	if perks.size() == 1:
		out += " and " + perks[0]
	elif perks.size() > 1:
		out += ", " + ", ".join(perks.slice(0, perks.size() - 1)) + " and " + perks[perks.size() - 1]
	return out + "."


static func _n(x: float, places: int) -> String:
	var t := String.num(x, places)
	if t.contains("."):
		t = t.rstrip("0").rstrip(".")
	return t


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
