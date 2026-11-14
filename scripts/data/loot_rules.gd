class_name LootRules
extends RefCounted
## v0.9.46: the loot filter as rules. A filter is a named, ordered list of rules; the first rule a
## part matches decides what happens to it, and a part no rule matches gets the filter's "else".
##   filter = {name, rules: [rule], else: "keep" | "scrap", panel?: {the v0.7.2 switches}}
##   rule   = {conds: [cond], act: "keep" | "scrap" | "lock" | "mark" | "cap", n?: cap size,
##             mark?: tag, auto?: written by the panel, off?: skipped, keep?/scrap?: hit counters}
##   cond   = {k: key, v: value, not?: true}
## Every condition of a rule must hold; a condition with a list holds for any value on it; "not"
## turns one round. The same conditions describe a part for the stash's search (and, in the builds
## after this one, an order's slot and a part hunt).
## The game's own facts (what you wear, the stash, orders) are asked of the GameState autoload.

const ACTIONS := ["keep", "scrap", "lock", "mark", "cap"]
const ACTION_NAMES := {"keep": "KEEP", "scrap": "SCRAP", "lock": "KEEP AND LOCK", "mark": "KEEP AND MARK", "cap": "KEEP THE BEST N"}
## The marks a rule can put on a part: tag -> colour.
const MARKS := {"red": "ff5a4a", "amber": "ffb53a", "green": "6fe06a", "blue": "5ab8ff", "violet": "c58cff"}
## key -> [label, kind]. kind: "list" (any of), "flag", "affix" ({ids, n, roll}), "int" (at least),
## "cmp" (a comparison with what you have).
const CONDS := {
	"tier": ["TIER", "list"], "quality": ["QUALITY", "list"], "slot": ["SLOT", "list"], "lane": ["LANE", "list"],
	"plus": ["A + PART", "flag"], "set": ["SET PIECE", "list"], "keystone": ["KEYSTONE", "list"], "exotic": ["EXOTIC", "list"],
	"fuel": ["ITS FUEL", "list"], "affix": ["AFFIXES", "affix"], "affuel": ["AN AFFIX FOR A LOADED FUEL", "flag"],
	"beh": ["BEHAVIOR", "list"], "temper": ["TEMPER AT LEAST", "int"], "mark": ["MARKED", "list"],
	"wornlane": ["BEATS WHAT I WEAR ON ITS LANE", "cmp"], "best": ["BEATS THE BEST I OWN ON ITS LANE", "cmp"],
	"dup": ["I OWN THIS MANY AS GOOD", "int"], "loadout": ["A SAVED LOADOUT WOULD TAKE IT", "cmp"],
	"order": ["AN ORDER WANTS IT", "cmp"], "power": ["MY KIT IS STRONGER WITH IT", "cmp"],
	# kept for filters converted from an older save and for the panel; not on the ADD list
	"wornany": ["BEATS WHAT I WEAR IN ITS SLOT (ANY LANE)", "cmp"], "slotlanes": ["LANES, FOR SLOTS WITH ONE PICKED", "list"],
	"has_orders": ["WHILE AN ORDER IS ON THE LIST", "flag"],
}
## What ADD A CONDITION offers, in order.
const ADDABLE := ["tier", "quality", "slot", "lane", "plus", "set", "keystone", "exotic", "fuel", "affix", "affuel", "beh", "temper", "mark",
	"wornlane", "best", "dup", "loadout", "order", "power"]
const MAX_RULES := 40
const MAX_FILTERS := 12
const NAME_MAX := 24


# ----------------------------------------------------------------------- making and cleaning
static func cond(k: String, v = true, neg := false) -> Dictionary:
	var c := {"k": k, "v": v}
	if neg:
		c["not"] = true
	return c


static func rule(conds: Array, act := "keep", extra := {}) -> Dictionary:
	var r := {"conds": conds, "act": act}
	r.merge(extra)
	return r


## v0.9.56: a filter is its rules and nothing else. A part no rule matches is kept; to scrap what is
## left, the last rule is SCRAP: ANYTHING (scrap_rest), a rule like any other.
const VERSION := 3


static func scrap_rest() -> Dictionary:
	return {"conds": [], "act": "scrap"}


static func is_scrap_rest(r: Dictionary) -> bool:
	return str(r.get("act", "")) == "scrap" and (r.get("conds", []) as Array).is_empty()


## What every filter used to keep whatever its rules said, as rules: keystones, exotics and T5 parts.
static func old_keeps() -> Array:
	return [rule([cond("keystone", [])], "keep"), rule([cond("exotic", [])], "keep"), rule([cond("tier", [5])], "keep")]


static func new_filter(name: String, rules: Array = [], otherwise := "keep") -> Dictionary:
	var f := {"name": name.strip_edges().substr(0, NAME_MAX), "rules": rules, "v": VERSION}
	if otherwise == "scrap":
		(f["rules"] as Array).append(scrap_rest())
	return f


static func _strings(v, ok: Callable) -> Array:
	var out := []
	if v is Array:
		for x in v:
			if ok.call(str(x)) and not out.has(str(x)):
				out.append(str(x))
	return out


static func _ints(v, lo: int, hi: int) -> Array:
	var out := []
	if v is Array:
		for x in v:
			var n := int(x)
			if n >= lo and n <= hi and not out.has(n):
				out.append(n)
	out.sort()
	return out


static func sanitize_cond(raw) -> Dictionary:
	if not (raw is Dictionary) or not CONDS.has(str(raw.get("k", ""))):
		return {}
	var k := str(raw["k"])
	var v = raw.get("v", true)
	match k:
		"tier":
			v = _ints(v, 0, 5)                     # (v0.9.56: T0 and Junk too; the old switches counted them their own way)
		"quality":
			v = _ints(v, 0, 4)
		"slot":
			v = _strings(v, func(s): return ItemDB.SLOTS.has(s))
		"lane", "slotlanes":
			v = _strings(v, func(s): return ItemDB.ARCHETYPES.has(s))
		"set":
			v = _strings(v, func(s): return SetDB.SETS.has(s))
		"keystone":
			v = _strings(v, func(s): return ItemDB.KEYSTONES.has(s))
		"exotic":
			v = _strings(v, func(s): return not ExoticDB.get_exotic(s).is_empty())
		"fuel":
			v = _strings(v, func(s): return FuelDB.FUELS.has(s))
		"beh":
			v = _strings(v, func(s): return ItemDB.BEHAVIORS.has(s))
		"mark":
			v = _strings(v, func(s): return MARKS.has(s))
		"affix":
			var d: Dictionary = v if v is Dictionary else {}
			var ids := _strings(d.get("ids", []), func(s): return ItemDB.AFFIXES.has(s))
			if ids.is_empty():
				return {}
			var roll := int(d.get("roll", 0))
			v = {"ids": ids, "n": clampi(int(d.get("n", 1)), 1, mini(3, ids.size())), "roll": roll if roll in [0, 50, 75] else 0}
		"temper":
			v = clampi(int(v), 1, Balance.TEMPER_MAX)
		"dup":
			v = clampi(int(v), 1, 9)
		_:
			v = true
	if k in ["tier", "quality", "slot", "lane", "slotlanes", "fuel", "mark"] and (v as Array).is_empty():
		return {}
	var c := {"k": k, "v": v}
	if bool(raw.get("not", false)):
		c["not"] = true
	return c


static func sanitize_rule(raw) -> Dictionary:
	if not (raw is Dictionary):
		return {}
	var conds := []
	for c in (raw.get("conds", []) if raw.get("conds", []) is Array else []):
		var sc := sanitize_cond(c)
		if not sc.is_empty():
			conds.append(sc)
	var act := str(raw.get("act", "keep"))
	if not ACTIONS.has(act):
		act = "keep"
	var r := {"conds": conds, "act": act}
	if act == "cap":
		r["n"] = clampi(int(raw.get("n", 1)), 1, 20)
	if act == "mark":
		r["mark"] = str(raw.get("mark", "amber")) if MARKS.has(str(raw.get("mark", ""))) else "amber"
	for key in ["auto", "off"]:
		if bool(raw.get(key, false)):
			r[key] = true
	for key in ["keep", "scrap"]:
		if int(raw.get(key, 0)) > 0:
			r[key] = int(raw[key])
	return r


static func sanitize_filter(raw) -> Dictionary:
	if not (raw is Dictionary):
		return {}
	var name := str(raw.get("name", "")).strip_edges().substr(0, NAME_MAX)
	if name == "":
		return {}
	var rules := []
	for r in (raw.get("rules", []) if raw.get("rules", []) is Array else []):
		var sr := sanitize_rule(r)
		if not sr.is_empty() and rules.size() < MAX_RULES:
			rules.append(sr)
	var f := {"name": name, "rules": rules, "v": VERSION}
	if int(raw.get("v", 0)) < VERSION:
		# an older filter: what it always kept, its switches and its "the rest" become rules of its own
		var out := old_keeps()
		out.append_array(rules)
		var scraps := str(raw.get("else", "keep")) == "scrap"
		if raw.get("panel") is Dictionary:
			out.append_array(panel_rules(raw["panel"]))
			scraps = bool((raw["panel"] as Dictionary).get("on", false))
		if scraps:
			out.append(scrap_rest())
		f["rules"] = out.slice(0, MAX_RULES)
	if str(raw.get("made", "")) != "":
		f["made"] = str(raw["made"])
	return f


## The old switches (v0.7.2) written out as plain rules.
static func panel_rules(p: Dictionary) -> Array:
	var out := []
	for r in from_panel(p):
		var conds := []
		var never := false
		for c in r["conds"]:
			if str(c["k"]) in ["tier", "quality", "slot"] and (c["v"] as Array).is_empty():
				never = true                              # (nothing picked: the switches kept nothing by this rule)
		if never:
			continue
		for c in r["conds"]:
			var c2: Dictionary = (c as Dictionary).duplicate(true)
			if str(c2["k"]) == "tier" and bool(c2.get("floor", false)) and (c2["v"] as Array).has(1) and not (c2["v"] as Array).has(0):
				(c2["v"] as Array).append(0)             # (the switches counted a T0 starter part as T1)
			if str(c2["k"]) == "tier" and (c2["v"] as Array).size() >= 4 or str(c2["k"]) == "quality" and (c2["v"] as Array).size() >= 5 or str(c2["k"]) == "slot" and (c2["v"] as Array).size() >= ItemDB.SLOTS.size():
				continue                                  # (every tier, quality or slot: no test at all)
			var sc := sanitize_cond(c2)
			if not sc.is_empty():
				conds.append(sc)
		out.append({"conds": conds, "act": "keep"})
	return out


# ----------------------------------------------------------------------- the panel's rules
## The v0.7.2 switches as rules, in the order the old filter tested them: what an order wants, set
## pieces, Malevolent parts, behaviors, then one rule for tiers, qualities, slots, upgrades and lanes.
## Off (or no panel): no rules and everything kept.
static func from_panel(p: Dictionary) -> Array:
	if not bool(p.get("on", false)):
		return []
	var out := [rule([cond("order")], "keep", {"auto": true})]
	if bool(p.get("keep_sets", true)):
		out.append(rule([cond("set", [])], "keep", {"auto": true}))
	if bool(p.get("keep_mal", true)):
		out.append(rule([cond("quality", [4])], "keep", {"auto": true}))
	if bool(p.get("keep_beh", false)):
		out.append(rule([cond("beh", [])], "keep", {"auto": true}))
	var cs := []
	var tiers: Array = p.get("tiers", [1, 2, 3, 4])
	cs.append({"k": "tier", "v": tiers.duplicate(), "floor": true})        # (a T0 starter part counts as T1, as it did)
	var qs: Array = p.get("qualities", [0, 1, 2, 3, 4])
	cs.append({"k": "quality", "v": qs.duplicate(), "raw": true})
	var sl: Array = p.get("slots", ItemDB.SLOTS)
	cs.append({"k": "slot", "v": sl.duplicate()})
	if bool(p.get("upgrades", false)):
		cs.append(cond("wornany"))
	if not (p.get("lanes", []) as Array).is_empty():
		cs.append(cond("slotlanes", (p["lanes"] as Array).duplicate()))
	out.append(rule(cs, "keep", {"auto": true}))
	return out


## A filter's rules as they are worked: its own, then (when it has a panel) the panel's.
## (A "panel" is only ever passed by old callers of GameState.loot_keeps(it, switches); no stored filter has one.)
static func rules_of(f: Dictionary) -> Array:
	var own: Array = f.get("rules", [])
	if not f.has("panel"):
		return own
	return own + from_panel(f["panel"])


## What happens to a part no rule matches: it is kept (v0.9.56). Only the old switches, passed straight
## to loot_keeps, still scrap the rest.
static func else_of(f: Dictionary) -> String:
	if f.has("panel"):
		return "scrap" if bool((f["panel"] as Dictionary).get("on", false)) else "keep"
	return "keep"


# ----------------------------------------------------------------------- how good a part is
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


# ----------------------------------------------------------------------- matching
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
		"mark":
			return (v as Array).has(str(it.get("mark", "")))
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


## What a filter does with a part: {act, rule (its index in rules_of, -1 = the else), text}.
## "cap" is settled by the caller (it needs the stash): here it reads as a keep.
static func decide(f: Dictionary, it: Dictionary) -> Dictionary:
	var rules := rules_of(f)
	for i in rules.size():
		var r: Dictionary = rules[i]
		if bool(r.get("off", false)):
			continue
		if rule_matches(r, it):
			return {"act": str(r["act"]), "rule": i, "text": rule_text(r)}
	return {"act": else_of(f), "rule": -1, "text": "no rule matched"}


static func keeps(f: Dictionary, it: Dictionary) -> bool:
	return str(decide(f, it)["act"]) != "scrap"


# ----------------------------------------------------------------------- words
static func _names(v: Array, namer: Callable, any_word: String) -> String:
	if v.is_empty():
		return any_word
	return ", ".join(PackedStringArray(v.map(namer)))


static func cond_text(c: Dictionary) -> String:
	var v = c["v"]
	var s := ""
	match str(c["k"]):
		"tier":
			s = _names(v, func(t): return "T%d" % int(t), "")
		"quality":
			s = _names(v, func(q): return str(ItemDB.QUALITIES[clampi(int(q), 0, 4)]["name"]), "")
		"slot":
			s = _names(v, func(x): return str(ItemDB.SLOT_NAMES.get(x, x)), "")
		"lane", "slotlanes":
			s = ("lane " if str(c["k"]) == "lane" else "lanes picked: ") + _names(v, func(x): return str(ItemDB.ARCHETYPES[x]["name"]), "")
		"plus":
			s = "a + part"
		"set":
			s = _names(v, func(x): return str(SetDB.SETS[x]["name"]), "any set piece")
		"keystone":
			s = _names(v, func(x): return str(ItemDB.KEYSTONES[x]["name"]), "any keystone")
		"exotic":
			s = _names(v, func(x): return str(ExoticDB.get_exotic(x).get("name", x)), "any exotic")
		"fuel":
			s = "for " + _names(v, func(x): return str(FuelDB.FUELS[x]["name"]), "")
		"affix":
			var names := _names(v["ids"], func(x): return str(ItemDB.AFFIXES[x]["label"]), "")
			s = ("%d of " % int(v["n"]) if (v["ids"] as Array).size() > 1 else "") + names
			if int(v["roll"]) > 0:
				s += " (top %s)" % ("half" if int(v["roll"]) == 50 else "quarter")
		"affuel":
			s = "an affix for a loaded fuel"
		"beh":
			s = _names(v, func(x): return str(ItemDB.BEHAVIORS[x]["label"]), "any behavior")
		"temper":
			s = "temper +%d or more" % int(v)
		"mark":
			s = "marked " + _names(v, func(x): return str(x), "")
		"dup":
			s = "I own %d as good" % int(v)
		_:
			s = str(CONDS[str(c["k"])][0]).to_lower()
	return ("NOT " if bool(c.get("not", false)) else "") + s


static func rule_text(r: Dictionary) -> String:
	var bits := []
	for c in r.get("conds", []):
		bits.append(cond_text(c))
	var what := "; ".join(PackedStringArray(bits)) if not bits.is_empty() else "anything"
	var act := str(ACTION_NAMES[str(r.get("act", "keep"))])
	if str(r.get("act", "")) == "cap":
		act = "KEEP THE BEST %d" % int(r.get("n", 1))
	elif str(r.get("act", "")) == "mark":
		act = "KEEP AND MARK %s" % str(r.get("mark", "amber")).to_upper()
	return "%s: %s" % [act, what]


static func filter_text(f: Dictionary) -> String:
	var rules := rules_of(f)
	if rules.is_empty():
		return "no rules: keeps everything" if else_of(f) == "keep" else "scraps everything"
	if f.has("panel"):
		return "%d rule%s, then %s the rest" % [rules.size(), "" if rules.size() == 1 else "s", else_of(f)]
	return "%d rule%s; a part none matches is kept" % [rules.size(), "" if rules.size() == 1 else "s"]


# ----------------------------------------------------------------------- copy and paste
const TEXT_HEAD := "MMM-FILTER:"


static func to_text(f: Dictionary) -> String:
	var g := f.duplicate(true)
	for r in g.get("rules", []):
		r.erase("keep")
		r.erase("scrap")
	return TEXT_HEAD + Marshalls.utf8_to_base64(JSON.stringify(g))


static func from_text(s: String) -> Dictionary:
	s = s.strip_edges()
	if not s.begins_with(TEXT_HEAD):
		return {}
	var parsed = JSON.parse_string(Marshalls.base64_to_utf8(s.substr(TEXT_HEAD.length())))
	return sanitize_filter(parsed) if parsed is Dictionary else {}


# ----------------------------------------------------------------------- ready-made filters
## id -> [name, what it is for]. The rules are built by ready() (some need the game's state).
const READY := {
	"default": ["STARTER", "Upgrades over what you wear, sets, Malevolent parts."],
	"light": ["LIGHT", "Everything but Scavenged parts."],
	"tier": ["TIER", "Tuned and up, from the lowest tier you wear."],
	"upgrades": ["UPGRADES", "Only parts that beat what you wear, and behaviors."],
	"noorder": ["NO ORDER WANTS", "While an order is on the list: only what it wants, and upgrades on the lane you wear."],
	"endgame": ["ENDGAME", "T4 Malevolent, T4 parts with two or more affixes, sets, + parts."],
}


static func ready(id: String) -> Dictionary:
	if not READY.has(id):
		return {}
	var rules := [rule([cond("order")], "keep")]
	rules.append_array(old_keeps())
	match id:
		"noorder":
			rules.append(rule([cond("wornlane")], "keep"))
			rules.append(rule([cond("has_orders")], "scrap"))
			rules.append_array(panel_rules(GameState.default_loot_filter()).slice(1))
		"endgame":
			rules.append_array([rule([cond("set", [])], "keep"),
				rule([cond("tier", [4, 5]), cond("quality", [4])], "keep"),
				rule([cond("tier", [4, 5]), cond("quality", [3]), cond("best")], "keep"),
				rule([cond("tier", [4, 5]), cond("plus"), cond("best")], "keep"),
				rule([cond("beh", []), cond("tier", [4, 5])], "keep")])
		_:
			rules.append_array(panel_rules(GameState.loot_preset(id)).slice(1))      # (its first rule is the order's, already there)
	rules.append(scrap_rest())
	return {"name": str(READY[id][0]), "rules": rules, "v": VERSION, "made": id}
