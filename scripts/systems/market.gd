class_name Market
extends RefCounted
## Faction tastes, fads, fatigue, taste fit and meat prices.
## Fads are deterministic per real-time window, so offline catch-up and
## every screen agree on what each faction wants right now.

const NEUTRAL := ""


## v0.9.26: fads are gone (a faction wants what it wants); the empty list, for anything that still asks.
static func fads(_now: float) -> Array:
	return []


## What a faction wants: its own taste, always (v0.9.26: no fads).
static func ideal(faction: String, _now: float) -> Array:
	var base: Array = WorldDB.FACTIONS[faction]["ideal"]
	return [float(base[0]), float(base[1]), float(base[2])]


static func taste_distance(taste: Array, ideal_vec: Array) -> float:
	var d := 0.0
	for i in 3:
		var diff := float(taste[i]) - float(ideal_vec[i])
		d += diff * diff
	return sqrt(d)


## v0.9.26: the price multiplier is one of three bands a player can read: RIGHT (within FIT_RIGHT_DIST
## of what the faction wants), NEAR (within FIT_NEAR_DIST) or WRONG.
static func fit(taste: Array, faction: String, now: float) -> float:
	if faction == NEUTRAL:
		return Balance.NEUTRAL_FIT
	match band(taste, faction, now):
		"RIGHT": return Balance.FIT_RIGHT
		"NEAR": return Balance.FIT_NEAR
	return Balance.FIT_WRONG


## "RIGHT", "NEAR" or "WRONG" ("" for the neutral market).
static func band(taste: Array, faction: String, now: float) -> String:
	if faction == NEUTRAL:
		return ""
	var d := taste_distance(taste, ideal(faction, now))
	if d <= Balance.FIT_RIGHT_DIST + 0.0001:
		return "RIGHT"
	if d <= Balance.FIT_NEAR_DIST + 0.0001:
		return "NEAR"
	return "WRONG"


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


## v0.9.26: fatigue is gone; 1.0 for anything that still asks.
static func fatigue_mult(_taste: Array, _faction: String) -> float:
	return 1.0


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
