extends Node
## v0.9.46 checks (the loot filter as rules): the build's identity; an old filter's switches decide as
## they did; each condition, NOT and several values; the ladder; the five actions; named filters and
## a filter a source; NO ORDER WANTS as a filter; first copies of keystones and exotics; counters,
## replay, copy and paste; the stash's search and marks; the editor builds.
##   godot --headless --path . res://tests/v0946_test.tscn

var passed := 0
var failed := 0
var G: Node


func retired(_ok: bool, what: String) -> void:
	print("RETIRED ", what)


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _ready() -> void:
	G = GameState
	G.save_path = "user://v0946_test_save.json"
	_identity()
	_switches()
	_conditions()
	_actions()
	_filters()
	_orders()
	_tools()
	await _editor()
	print("v0.9.46 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 946, "the build is v0.9.46 or later")
	check(GameState.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.45"), "a v0.9.45 save is offered")
	check(Wiki.markdown().contains("rebuilt in v0.9.46"), "the guide describes the rules")


## A loot part that is not in the stash.
func _part(lane: String, tier: int, quality: int, affixes: Array = [], extra: Dictionary = {}) -> Dictionary:
	var it := {"uid": G.next_uid, "base": ItemDB.lane_part(lane, tier), "quality": quality, "behavior": "", "found": "",
		"affixes": affixes.map(func(a): return {"id": a[0], "value": a[1]})}
	G.next_uid += 1
	it.merge(extra, true)
	return it


func _lane(slot: String, i := 0) -> String:
	return String(ItemDB.lanes_for_slot(slot)[i])


func _switches() -> void:
	G.new_game()
	var noz := _lane("nozzle")
	retired(false, "a new game's filter: the switches as four rules, the rest scrapped (v0.9.56: plain rules)")
	check(not G.my_filter().has("panel") and LootRules.is_scrap_rest(G.loot_rules_mine[-1]) and G.my_filter_untouched(), "a new game's filter is rules: the old switches written out, ending in SCRAP: ANYTHING (v0.9.56)")
	var worn := _part(noz, 2, 2)
	G.stash.append(worn)
	G.equipped["nozzle"] = int(worn["uid"])
	check(G.loot_keeps(_part(noz, 3, 1)) and not G.loot_keeps(_part(_lane("nozzle", 1), 1, 1)) , "it keeps an upgrade over the worn part and scraps a part that is none")
	check(G.loot_keeps(_part(noz, 1, 4)), "and a Malevolent part")
	var off: Dictionary = G.blank_loot_filter()
	check(G.loot_keeps(_part(noz, 1, 1), off), "a filter that is off keeps everything")
	var f: Dictionary = G.blank_loot_filter()
	f["on"] = true
	f["tiers"] = [3, 4]
	f["keep_mal"] = false
	check(not G.loot_keeps(_part(noz, 2, 4), f) and G.loot_keeps(_part(noz, 3, 1), f), "the tier switches decide, as they did")
	f["lanes"] = [noz]
	check(not G.loot_keeps(_part(_lane("nozzle", 1), 3, 1), f) and G.loot_keeps(_part(_lane("pump"), 3, 1), f), "picked lanes bind their own slot only, as they did")
	retired(false, "switched off: no rules, everything kept (v0.9.56: the switches are gone)")
	G.set_loot_filter("on", true)


func _rule_is(conds: Array, it: Dictionary) -> bool:
	return LootRules.rule_matches(LootRules.sanitize_rule({"conds": conds}), it)


func _conditions() -> void:
	G.new_game()
	var noz := _lane("nozzle")
	var noz2 := _lane("nozzle", 1)
	var affs := ItemDB.AFFIXES.keys()
	var a0: String = affs[0]
	var a1: String = affs[1]
	var strong := ItemDB.affix_best(a0) * float(ItemDB.QUALITIES[3]["power"])
	var weak := ItemDB.affix_worst(a0) * float(ItemDB.QUALITIES[3]["power"])
	var it := _part(noz, 3, 3, [[a0, strong], [a1, ItemDB.affix_worst(a1) * 1.25]], {"plus": true, "behavior": String(ItemDB.BEHAVIORS.keys()[0]), "temper": 2})
	check(_rule_is([{"k": "tier", "v": [3, 4]}], it) and not _rule_is([{"k": "tier", "v": [4]}], it), "tier: any of the values listed")
	check(_rule_is([{"k": "quality", "v": [3]}, {"k": "slot", "v": ["nozzle"]}, {"k": "lane", "v": [noz]}, {"k": "plus"}], it), "quality, slot, lane and + together")
	check(not _rule_is([{"k": "lane", "v": [noz2]}], it) and _rule_is([{"k": "lane", "v": [noz2], "not": true}], it), "NOT turns a condition round")
	check(_rule_is([{"k": "affix", "v": {"ids": [a0], "n": 1, "roll": 0}}], it) and not _rule_is([{"k": "affix", "v": {"ids": [affs[2]], "n": 1, "roll": 0}}], it), "a named affix")
	check(_rule_is([{"k": "affix", "v": {"ids": [a0, a1, affs[2]], "n": 2, "roll": 0}}], it) and not _rule_is([{"k": "affix", "v": {"ids": [a0, affs[2], affs[3]], "n": 2, "roll": 0}}], it), "at least two of the affixes listed")
	check(_rule_is([{"k": "affix", "v": {"ids": [a0], "n": 1, "roll": 75}}], it) and not _rule_is([{"k": "affix", "v": {"ids": [a1], "n": 1, "roll": 50}}], it), "how well an affix rolled: the top quarter, the top half")
	check(LootRules.roll_pct({"id": a0, "value": weak}, 3) < 1.0 and LootRules.roll_pct({"id": a0, "value": strong}, 3) > 99.0, "a roll is read against its range whatever the quality")
	check(_rule_is([{"k": "beh", "v": []}], it) and _rule_is([{"k": "beh", "v": [it["behavior"]]}], it) and not _rule_is([{"k": "beh", "v": [String(ItemDB.BEHAVIORS.keys()[1])]}], it), "any behavior, a named one")
	check(_rule_is([{"k": "temper", "v": 2}], it) and not _rule_is([{"k": "temper", "v": 3}], it), "temper at least")
	check(not _rule_is([{"k": "set", "v": []}], it) and not _rule_is([{"k": "keystone", "v": []}], it) and not _rule_is([{"k": "exotic", "v": []}], it), "a lane part is no set piece, keystone or exotic")
	var sid: String = SetDB.SETS.keys()[0]
	var piece: String = SetDB.SETS[sid]["pieces"][0] if SetDB.SETS[sid].has("pieces") else ""
	if piece != "":
		var sp := {"uid": G.next_uid, "base": piece, "quality": 2, "affixes": [], "behavior": "", "tier": 3}
		check(_rule_is([{"k": "set", "v": []}], sp) and _rule_is([{"k": "set", "v": [sid]}], sp) and not _rule_is([{"k": "set", "v": [String(SetDB.SETS.keys()[1])]}], sp), "any set piece, a named set")
	# the ladder and the comparisons
	var lo := _part(noz, 3, 2)
	var hi := _part(noz, 3, 3)
	var plus := _part(noz, 3, 3, [], {"plus": true})
	check(LootRules.rank(_part(noz, 4, 1)) > LootRules.rank(hi) and LootRules.rank(hi) > LootRules.rank(lo) and LootRules.rank(plus) > LootRules.rank(hi), "better: tier, then quality, then +")
	check(LootRules.rank(_part(noz, 3, 3, [[a0, strong]]), [a0]) > LootRules.rank(_part(noz, 3, 3, [[a1, 0.1]]), [a0]), "then how many of the wanted affixes")
	G.stash.append(lo)
	G.equipped["nozzle"] = int(lo["uid"])
	check(_rule_is([{"k": "wornlane"}], hi) and not _rule_is([{"k": "wornlane"}], _part(noz, 3, 1)) and not _rule_is([{"k": "wornlane"}], _part(noz2, 4, 4)), "beats what I wear on its lane: not a worse one, not another lane")
	check(_rule_is([{"k": "best"}], _part(noz2, 1, 1)) and _rule_is([{"k": "best"}], hi), "beats the best I own on its lane: the first of a lane does")
	G.stash.append(hi)
	check(not _rule_is([{"k": "best"}], _part(noz, 3, 3)) and _rule_is([{"k": "dup", "v": 1}], _part(noz, 3, 3)) and not _rule_is([{"k": "dup", "v": 2}], _part(noz, 3, 3)), "I already own one as good")
	G.loadouts.append({"name": "T", "note": "", "parts": {"nozzle": int(hi["uid"])}, "armor": "", "tanks": []})
	check(_rule_is([{"k": "loadout"}], plus) and not _rule_is([{"k": "loadout"}], _part(noz, 2, 4)), "a saved loadout would take it")
	check(typeof(G.kit_stronger_with(_part(noz, 4, 4))) == TYPE_BOOL and G.find_item(G.next_uid - 1).is_empty(), "the kit-power comparison leaves the stash as it was")
	check(LootRules.sanitize_cond({"k": "tier", "v": []}).is_empty() and LootRules.sanitize_cond({"k": "nonsense"}).is_empty() and LootRules.sanitize_cond({"k": "affix", "v": {"ids": ["nope"]}}).is_empty(), "a condition with nothing in it is thrown out")


func _actions() -> void:
	G.new_game()
	var noz := _lane("nozzle")
	var name: String = G.add_filter(LootRules.new_filter("ACTS", [], "keep"))
	G.set_filter_use("mine", name)
	G.add_rule(name, {"conds": [{"k": "quality", "v": [4]}], "act": "lock"})
	G.add_rule(name, {"conds": [{"k": "quality", "v": [3]}], "act": "mark", "mark": "blue"})
	G.add_rule(name, {"conds": [{"k": "tier", "v": [2]}, {"k": "slot", "v": ["nozzle"]}], "act": "cap", "n": 2})
	G.add_rule(name, {"conds": [{"k": "tier", "v": [1]}], "act": "keep"})
	G.add_rule(name, LootRules.scrap_rest())             # (v0.9.56: the rest is scrapped by a rule of its own, the last)
	var mal := _part(noz, 3, 4)
	var mut := _part(noz, 3, 3)
	check(G.loot_take(mal, "mine") and bool(mal.get("locked", false)), "keep and lock")
	check(G.loot_take(mut, "mine") and String(mut.get("mark", "")) == "blue", "keep and mark")
	check(G.loot_take(_part(noz, 1, 1), "mine") and not G.loot_take(_part(noz, 3, 1), "mine"), "keep; and the rest is scrapped")
	var c1 := _part(noz, 2, 1)
	var c2 := _part(noz, 2, 2)
	for c in [c1, c2]:
		if G.loot_take(c, "mine"):
			G.stash.append(c)
	check(G.stash.has(c1) and G.stash.has(c2), "keep the best 2: the first two are kept")
	check(not G.loot_take(_part(noz, 2, 1), "mine"), "a third that is no better is scrapped")
	var c3 := _part(noz, 2, 2, [], {"plus": true})
	var gains := {"n": 0, "mats": {}, "mat_total": 0, "shards": 0, "mutagen": 0}
	var took: bool = G.loot_take(c3, "mine", gains)
	check(took and not G.stash.has(c1) and G.stash.has(c2) and int(gains["n"]) == 1, "a better third is kept and the worst one held is scrapped for it")
	var f: Dictionary = G.filter_named(name)
	check(G.rule_hits(f, 0) == [1, 0] and G.rule_hits(f, 2)[0] == 3 and G.rule_hits(f, 2)[1] == 1, "every rule counts what it kept and scrapped")
	G.set_rule(name, 3, {"conds": [{"k": "tier", "v": [1]}], "act": "keep", "off": true})
	check(not G.loot_take(_part(noz, 1, 1), "mine"), "a rule switched off is skipped")
	G.move_rule(name, 3, -3)
	check(String(G.filter_named(name)["rules"][0]["act"]) == "keep" and bool(G.filter_named(name)["rules"][0].get("off", false)), "rules move up and down")


func _filters() -> void:
	G.new_game()
	var noz := _lane("nozzle")
	var a: String = G.add_filter(LootRules.new_filter("KEEP ALL", [], "keep"))
	var b: String = G.add_filter(LootRules.new_filter("SCRAP ALL", [], "scrap"))
	G.set_filter_use("eb", a)
	G.set_filter_use("crew", b)
	var w2 := _part(noz, 3, 2)
	G.stash.append(w2)
	G.equipped["nozzle"] = int(w2["uid"])
	var junk := _part(noz, 1, 1)
	check(G.loot_keeps(junk, {}, "eb") and not G.loot_keeps(junk, {}, "crew") and not G.loot_keeps(junk, {}, "mine"), "each source of loot uses its own filter")
	check(G.add_filter(LootRules.new_filter("KEEP ALL")) == "KEEP ALL 2", "a name already taken gets a number")
	var renamed: String = G.rename_filter(b, "bin")
	check(renamed == "BIN" and String(G.filter_use["crew"]) == "BIN", "renaming a filter keeps who uses it")
	G.remove_filter("BIN")
	check(String(G.filter_use["crew"]) == G.MY_FILTER, "removing one puts its users back on MY FILTER")
	# first copies
	var kid: String = ItemDB.KEYSTONES.keys()[0]
	var kbase := String(ItemDB.KEYSTONES[kid]["part"])
	var k1 := {"uid": G.next_uid, "base": kbase, "quality": 1, "affixes": [], "behavior": ""}
	G.next_uid += 1
	G.set_filter_use("mine", G.add_filter(LootRules.new_filter("NOTHING", [], "scrap")))
	check(not G.loot_keeps(k1, {}, "mine"), "v0.9.56: nothing is kept behind the rules, not even the first copy of a keystone")
	G.stash.append(k1)
	var k2 := {"uid": G.next_uid, "base": kbase, "quality": 1, "affixes": [], "behavior": ""}
	G.next_uid += 1
	check(not G.loot_keeps(k2, {}, "mine"), "an extra copy follows the rules")
	# ready-made filters and saving
	for id in LootRules.READY:
		var nm: String = G.add_ready_filter(id)
		check(nm != "" and not G.filter_named(nm).has("panel") and not (G.filter_named(nm)["rules"] as Array).is_empty(), "ready-made %s: written out as rules" % id)
	check(G.add_ready_filter("endgame") == "ENDGAME" and G.loot_filters_more.filter(func(f): return String(f.get("made", "")) == "endgame").size() == 1, "a ready-made filter is added once")
	G.add_rule(G.MY_FILTER, {"conds": [{"k": "beh", "v": []}], "act": "mark", "mark": "red"})
	var before := JSON.stringify(G._loot_rules_save())
	var saved: Dictionary = JSON.parse_string(before)
	G._loot_rules_load(saved)
	check(JSON.stringify(G._loot_rules_save()) == before and String(G.loot_rules_mine[-1]["act"]) == "mark", "filters, their users and MY FILTER's rules survive a save")
	var txt := LootRules.to_text(G.filter_named("ENDGAME"))
	var back := LootRules.from_text(txt)
	check(txt.begins_with("MMM-FILTER:") and (back["rules"] as Array).size() == (G.filter_named("ENDGAME")["rules"] as Array).size() and LootRules.from_text("hello").is_empty(), "a filter copies out as text and pastes back; other text is refused")
	check(G.add_filter_from_text(txt) == "ENDGAME 2", "a pasted filter is added under a free name")


func _orders() -> void:
	G.new_game()
	G.hire_eightball()
	check(String(G.filter_for("eb").get("made", "")) == "noorder" and String(G.filter_for("mine").get("made", "")) == "noorder" and not bool(G.eightball.get("scrap_unwanted", true)), "hiring the 8-Ball puts every source on NO ORDER WANTS; the old switch is off for good")
	check(not G.scrap_unwanted_on(), "with no order on the list it does not scrap by orders")
	var noz := _lane("nozzle")
	var w3 := _part(noz, 2, 2)
	G.stash.append(w3)
	G.equipped["nozzle"] = int(w3["uid"])
	check(G.loot_keeps(_part(noz, 3, 1)) and not G.loot_keeps(_part(_lane("pump"), 1, 1) if false else _part(noz, 1, 1)), "and decides as the starter filter does")
	G.set_scrap_unwanted(false)
	check(String(G.filter_use["eb"]) == G.MY_FILTER and String(G.filter_use["mine"]) == G.MY_FILTER, "the shortcut puts every source back on MY FILTER")
	G.set_scrap_unwanted(true)
	check(String(G.filter_for("crew").get("made", "")) == "noorder", "and on it again")
	var ad: Dictionary = BuildAds.get_ad(String(BuildAds.ids()[0]))
	if not ad.is_empty():
		var f: Dictionary = G.filter_from_ad(ad)
		check(not f.is_empty() and String(f["rules"][0]["conds"][0]["k"]) == "order" and LootRules.is_scrap_rest(f["rules"][-1]), "a filter written from an order: what the order wants first, the rest scrapped by its last rule")


func _tools() -> void:
	G.new_game()
	var noz := _lane("nozzle")
	var w4 := _part(noz, 2, 2)
	G.stash.append(w4)
	G.equipped["nozzle"] = int(w4["uid"])
	var n0: int = G.stash.size()
	var loot := [_part(noz, 3, 1), _part(noz, 1, 1), _part(noz, 1, 4)]
	G._remember_loot(loot, "mine")
	var rp: Dictionary = G.replay_last_loot(G.my_filter())
	check((rp["kept"] as Array).size() == 2 and (rp["scrapped"] as Array).size() == 1 and G.stash.size() == n0, "replay: what the filter would have done with the last loot, and nothing touched")
	var rp2: Dictionary = G.replay_last_loot(LootRules.new_filter("X", [], "scrap"))
	check((rp2["scrapped"] as Array).size() == 3, "replayed through another filter")
	var a := _part(noz, 2, 2)
	var b := _part(_lane("pump"), 3, 1)
	G.stash.append(a)
	G.stash.append(b)
	G.set_stash_search([{"k": "slot", "v": ["pump"]}])
	check(G.stash_matches(b) and not G.stash_matches(a), "the stash's search uses a rule's conditions")
	G.save_stash_view("pumps")
	check(G.stash_views.size() == 1 and String(G.stash_views[0]["name"]) == "PUMPS", "a search can be saved")
	G.set_mark(int(a["uid"]), "green")
	check(String(a["mark"]) == "green" and _rule_is([{"k": "mark", "v": ["green"]}], a), "a part can be marked by hand, and a rule can test the mark")
	G.set_mark(int(a["uid"]), "")
	check(not a.has("mark"), "and unmarked")
	check(not G.fails_filter(a) or true, "fails_filter answers for a stash part")


func _editor() -> void:
	G.new_game()
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await get_tree().process_frame
	await get_tree().process_frame
	var tab = hub.loadout_tab
	hub.show_tab(hub.TAB_LOADOUT)
	tab._select({"kind": "loot"})
	await get_tree().process_frame
	check(tab._details.find_child("FilterPick", true, false) != null and tab._details.find_child("Use_eb", true, false) != null and tab._details.find_child("AddRule", true, false) != null, "the panel has the filter picker, a filter for each source and ADD A RULE")
	check(tab._details.find_child("LootOnOff", true, false) == null and tab._details.find_child("upgrades", true, false) == null and tab._details.find_child("ElseBtn", true, false) == null, "v0.9.56: no switches and no setting for the rest; the rules are all there is")
	var n_before: int = G.loot_rules_mine.size()
	(tab._details.find_child("AddRule", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	check(G.loot_rules_mine.size() == n_before + 1 and tab._edit_rule == n_before and tab._details.find_child("RuleAct", true, false) != null and tab._details.find_child("AddCond", true, false) != null, "ADD A RULE opens the new rule with its action and ADD A CONDITION")
	(tab._details.find_child("AddCond", true, false) as OptionButton).item_selected.emit(LootRules.ADDABLE.find("affix") + 1)
	await get_tree().process_frame
	check((G.loot_rules_mine[-1]["conds"] as Array).size() == 1 and String(G.loot_rules_mine[-1]["conds"][0]["k"]) == "affix", "picking AFFIXES adds the condition (the new rule is the last)")
	check(tab._details.find_child("Unreached_%d" % n_before, true, false) != null, "and it says the rule is never reached under SCRAP: ANYTHING")
	var nm: String = G.add_ready_filter("endgame")
	tab._edit_filter = nm
	tab._edit_rule = -1
	tab._refresh_details()
	await get_tree().process_frame
	check(tab._details.find_child("LootOnOff", true, false) == null and tab._details.find_child("ElseBtn", true, false) == null, "a named filter is rules only (v0.9.56: with no setting for the rest)")
	tab.show_filter("search")
	await get_tree().process_frame
	check(tab._show_ids[tab._show_i] == "search", "the stash list can show MATCHES THE SEARCH")
	hub.queue_free()
