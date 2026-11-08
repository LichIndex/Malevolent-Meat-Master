class_name Market
extends RefCounted
## Faction tastes, fads, fatigue, taste fit and meat prices.
## Fads are deterministic per real-time window, so offline catch-up and
## every screen agree on what each faction wants right now.

const NEUTRAL := ""


## Active fads at a unix time: [{faction, taste (index), shift, ends}].
static func fads(now: float) -> Array:
	var out := []
	var w := int(floor(now / Balance.FAD_PERIOD))
	var windows := int(ceil(Balance.FAD_DURATION / Balance.FAD_PERIOD))
	for k in windows:
		var win := w - k
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("meat-fad-%d" % win)
		var f: String = WorldDB.FACTION_ORDER[rng.randi_range(0, WorldDB.FACTION_ORDER.size() - 1)]
		var t := rng.randi_range(0, 2)
		var s := Balance.FAD_SHIFT if rng.randf() < 0.5 else -Balance.FAD_SHIFT
		out.append({"faction": f, "taste": t, "shift": s,
					"ends": (win * Balance.FAD_PERIOD) + Balance.FAD_DURATION})
	return out


static func ideal(faction: String, now: float) -> Array:
	var base: Array = WorldDB.FACTIONS[faction]["ideal"]
	var out := [float(base[0]), float(base[1]), float(base[2])]
	for fad in fads(now):
		if fad["faction"] == faction:
			out[fad["taste"]] += fad["shift"]
	var cap := float(GameState.taste_cap() + 2)
	for i in 3:
		out[i] = clampf(out[i], 0.0, cap)
	return out


static func taste_distance(taste: Array, ideal_vec: Array) -> float:
	var d := 0.0
	for i in 3:
		var diff := float(taste[i]) - float(ideal_vec[i])
		d += diff * diff
	return sqrt(d)


## Price multiplier from how close a sauce sits to the faction's ideal.
static func fit(taste: Array, faction: String, now: float) -> float:
	if faction == NEUTRAL:
		return Balance.NEUTRAL_FIT
	var k := clampf(taste_distance(taste, ideal(faction, now)) / Balance.FIT_DIST_SCALE, 0.0, 1.0)
	return lerpf(Balance.FIT_BEST, Balance.FIT_WORST, k)


static func dominant_taste(taste: Array) -> int:
	var best := 0
	for i in 3:
		if float(taste[i]) > float(taste[best]):
			best = i
	return best


static func cut_pref(cut: String, faction: String) -> float:
	if faction != NEUTRAL and WorldDB.FACTIONS[faction]["cut"] == cut:
		return Balance.FAVORED_CUT_MULT
	return 1.0


static func fatigue_mult(taste: Array, faction: String) -> float:
	if faction == NEUTRAL:
		return 1.0
	var f: Array = GameState.fatigue[faction]
	return 1.0 - float(f[dominant_taste(taste)])


## Price of ONE cut from a sauced/cooked lot sold to a faction right now.
static func unit_price(lot: Dictionary, faction: String, now: float) -> float:
	var p: float = float(lot["value"]) * float(lot.get("fresh", 1.0)) * float(lot.get("value_mult", 1.0)) * Balance.TUNE_PRICE * GameState.counter_price_mult()      # v0.9.16: counter levels
	var taste: Array = lot.get("taste", [0, 0, 0])
	p *= fit(taste, faction, now) * cut_pref(lot["cut"], faction) * fatigue_mult(taste, faction)
	if lot.get("over", false):
		p *= Balance.OVERCOOKED_MULT
	return p


static func faction_of_dest(dest: String) -> String:
	return WorldDB.DESTINATIONS.get(dest, {}).get("faction", "")


static func rep_level(faction: String) -> int:
	var pts: float = GameState.rep.get(faction, 0.0)
	var lvl := 0
	for t in Balance.REP_LEVELS:
		if pts >= float(t):
			lvl += 1
	return lvl


static func rep_progress(faction: String) -> Vector2:
	var pts: float = GameState.rep.get(faction, 0.0)
	var lvl := rep_level(faction)
	if lvl >= Balance.REP_LEVELS.size():
		return Vector2(1, 1)
	var lo := 0.0 if lvl == 0 else float(Balance.REP_LEVELS[lvl - 1])
	var hi := float(Balance.REP_LEVELS[lvl])
	return Vector2(pts - lo, hi - lo)


static func taste_text(taste: Array) -> String:
	return "SPICY %s  SWEET %s  SAVORY %s" % [_n(taste[0]), _n(taste[1]), _n(taste[2])]


static func _n(v) -> String:
	var f := float(v)
	return str(int(f)) if is_equal_approx(f, round(f)) else "%.1f" % f
