class_name PartTests
extends RefCounted
## Tests on a part, for the stash list (the Loadout tab's MORE list and its sort) and the roll marks on a card.
## v0.9.89: this was PartTests, the loot filter's rules (v0.9.46). The filter, its rules, actions, presets and
## coloured marks went with part drops; the conditions that describe a part stayed.
##   cond = {k: key, v: value, not?: true}
## Every condition of a list must hold; a condition with a list holds for any value on it; "not" turns one round.
## The game's own facts (what you wear, the stash, orders) are asked of the GameState autoload.

static func cond(k: String, v = true, neg := false) -> Dictionary:
	var c := {"k": k, "v": v}
	if neg:
		c["not"] = true
	return c


## A5's ladder: tier, then quality, then the + half-step, then how many of the wanted affixes it has.
static func rank(it: Dictionary, wanted: Array = []) -> int:
	var aff := 0
	for a in it.get("affixes", []):
		if wanted.has(str(a.get("id", ""))):
			aff += 1
	return GameState.item_tier(it) * 1000 + int(it.get("quality", 0)) * 100 + (10 if bool(it.get("plus", false)) else 0) + aff


static func _wanted(r: Dictionary) -> Array:
	for c in r.get("conds", []):
		if str(c["k"]) == "affix" and not bool(c.get("not", false)):
			return c["v"]["ids"]
	return []


## How far into its range an affix rolled, 0 (worst) to 100 (best), whatever the part's quality.
static func roll_pct(a: Dictionary, quality: int) -> float:
	var id := str(a.get("id", ""))
	var best := ItemDB.affix_best(id)
	var worst := ItemDB.affix_worst(id)
	if is_equal_approx(best, worst):
		return 100.0
	var power := float(ItemDB.QUALITIES[clampi(quality, 0, 4)]["power"])
	return clampf((float(a.get("value", 0.0)) / maxf(0.01, power) - worst) / (best - worst) * 100.0, 0.0, 100.0)


static func _same_job(a: Dictionary, b: Dictionary) -> bool:
	return GameState.item_slot(a) == GameState.item_slot(b) and GameState.item_lane(a) == GameState.item_lane(b) \
		and not GameState._is_keystone(b) and not GameState.is_exotic(b)


## Canonical duplicate group key: plain lane parts group by (slot, lane) across tiers;
## Set pieces, Keystones, and Exotics group by exact item base.
static func item_group_key(it: Dictionary) -> String:
	var G := GameState
	var base := str(it.get("base", ""))
	if G._is_keystone(it) or G.is_exotic(it) or G.item_set(it) != "":
		return "base:" + base
	return "lane:%s:%s" % [G.item_slot(it), G.item_lane(it)]


static func _dup_better(a: Dictionary, b: Dictionary) -> bool:
	var G := GameState
	if G.item_tier(a) != G.item_tier(b):
		return G.item_tier(a) > G.item_tier(b)
	if G.item_plus(a) != G.item_plus(b):
		return G.item_plus(a)
	if int(a.get("quality", 0)) != int(b.get("quality", 0)):
		return int(a.get("quality", 0)) > int(b.get("quality", 0))
	if G.temper_level(a) != G.temper_level(b):
		return G.temper_level(a) > G.temper_level(b)
	var eq_a := G.is_equipped(int(a.get("uid", -1)))
	var eq_b := G.is_equipped(int(b.get("uid", -1)))
	if eq_a != eq_b:
		return eq_a
	var lo_a := G.in_loadout(int(a.get("uid", -1)))
	var lo_b := G.in_loadout(int(b.get("uid", -1)))
	if lo_a != lo_b:
		return lo_a
	return int(a.get("uid", 0)) > int(b.get("uid", 0))


static var _dup_cache_sig := ""
static var _dup_best_uids := {}

## True when at least one other item in the same canonical group beats (or ties & outranks) this item,
## i.e. selects all duplicates excluding the single highest-tier / best copy of each item.
static func is_duplicate_worse(it: Dictionary) -> bool:
	if it.is_empty():
		return false
	var G := GameState
	var sig := "%d|%d|%d" % [G._rev, G.stash.size(), G.equipped.hash()]
	if sig != _dup_cache_sig:
		_dup_cache_sig = sig
		_dup_best_uids = {}
		var best_by_group := {}
		var counts := {}
		for o in G.stash:
			var gk := item_group_key(o)
			counts[gk] = int(counts.get(gk, 0)) + 1
			if not best_by_group.has(gk) or _dup_better(o, best_by_group[gk]):
				best_by_group[gk] = o
		for gk in best_by_group:
			if int(counts.get(gk, 0)) > 1:
				_dup_best_uids[int(best_by_group[gk]["uid"])] = gk
			else:
				_dup_best_uids[-int(best_by_group[gk]["uid"])] = gk
	var uid := int(it.get("uid", -1))
	if _dup_best_uids.has(uid) or _dup_best_uids.has(-uid):
		return false
	return true


static func _holds(c: Dictionary, it: Dictionary, wanted: Array) -> bool:
	var G := GameState
	var v = c["v"]
	match str(c["k"]):
		"tier":
			return (v as Array).has(maxi(1, G.item_tier(it)) if bool(c.get("floor", false)) else G.item_tier(it))
		"quality":
			return (v as Array).has(int(it.get("quality", 1)))
		"slot":
			return (v as Array).has(G.item_slot(it))
		"lane":
			return (v as Array).has(G.item_lane(it))
		"slotlanes":
			var slot := G.item_slot(it)
			var picked := []
			for l in v:
				if ItemDB.ARCHETYPES.has(l) and ItemDB.ARCHETYPES[l]["slot"] == slot:
					picked.append(l)
			return picked.is_empty() or picked.has(G.item_lane(it))
		"plus":
			return bool(it.get("plus", false))
		"set":
			var s := G.item_set(it)
			return s != "" and ((v as Array).is_empty() or (v as Array).has(s))
		"keystone":
			var kid := str(ItemDB.part_def(str(it.get("base", ""))).get("keystone", ""))
			return kid != "" and ((v as Array).is_empty() or (v as Array).has(kid))
		"exotic":
			var x := G.item_exotic(it)
			return x != "" and ((v as Array).is_empty() or (v as Array).has(x))
		"fuel":
			var x := G.item_exotic(it)
			if x != "" and (v as Array).has(str(ExoticDB.get_exotic(x).get("fuel", ""))):
				return true
			for a in it.get("affixes", []):
				if (v as Array).has(str(ItemDB.AFFIXES.get(str(a.get("id", "")), {}).get("fuel", ""))):
					return true
			return false
		"affix":
			var n := 0
			for a in it.get("affixes", []):
				if (v["ids"] as Array).has(str(a.get("id", ""))) and roll_pct(a, int(it.get("quality", 1))) >= float(v["roll"]):
					n += 1
			return n >= int(v["n"])
		"affuel":
			var loaded := G.loaded_fuels()
			for a in it.get("affixes", []):
				var f := str(ItemDB.AFFIXES.get(str(a.get("id", "")), {}).get("fuel", ""))
				if f != "" and loaded.has(f):
					return true
			return false
		"beh":
			var b := str(it.get("behavior", ""))
			return b != "" and ((v as Array).is_empty() or (v as Array).has(b))
		"temper":
			return int(it.get("temper", 0)) >= int(v)
		"wornany":
			return G.is_upgrade(it)
		"wornlane":
			var worn := G.find_item(int(G.equipped.get(G.item_slot(it), 0)))
			if worn.is_empty():
				return true
			return _same_job(it, worn) and rank(it, wanted) > rank(worn, wanted)
		"best":
			var top := -1
			for o in G.stash:
				if int(o["uid"]) != int(it.get("uid", -1)) and _same_job(it, o):
					top = maxi(top, rank(o, wanted))
			return rank(it, wanted) > top
		"dup":
			var n := 0
			var mine := rank(it, wanted)
			for o in G.stash:
				if int(o["uid"]) != int(it.get("uid", -1)) and _same_job(it, o) and rank(o, wanted) >= mine:
					n += 1
			return n >= int(v)
		"dup_worse":
			return is_duplicate_worse(it)
		"loadout":
			for l in G.loadouts:
				var cur := G.find_item(int((l["parts"] as Dictionary).get(G.item_slot(it), 0)))
				if not cur.is_empty() and int(cur["uid"]) != int(it.get("uid", -1)) and _same_job(it, cur) and rank(it, wanted) > rank(cur, wanted):
					return true
			return false
		"order":
			return G.any_order_wants(it)
		"power":
			return G.kit_stronger_with(it)
		"has_orders":
			return not G.orders().is_empty()
	return false


static func rule_matches(r: Dictionary, it: Dictionary) -> bool:
	var wanted := _wanted(r)
	for c in r.get("conds", []):
		if _holds(c, it, wanted) == bool(c.get("not", false)):
			return false
	return true
