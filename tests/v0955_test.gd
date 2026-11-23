extends Node
## v0.9.55 checks (the stash list's filters; the 8-Ball rolls an order's behavior on its keystone and
## exotic): every new filter of the Loadout tab's list, alone and together; the order of the list; the
## count and CLEAR; the craft plan.
##   godot --headless --path . res://tests/v0955_test.tscn

var passed := 0
var failed := 0
var G: Node
var tab: LoadoutTab


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _shown() -> Array:
	tab._refresh_stash()
	var out := []
	for it in G.stash:
		if tab._item_matches_filter(it):
			out.append(int(it["uid"]))
	return out


func _more(label: String) -> void:
	var i := -1
	for k in tab._more_opts.size():
		if String(tab._more_opts[k][0]) == label:
			i = k
	check(i >= 0, "MORE offers %s" % label)
	tab._more_i = maxi(i, 0)


func _ready() -> void:
	G = GameState
	G.save_path = "user://v0955_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 955, "the build is v0.9.55 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.54"), "a v0.9.54 save is offered")
	check(Wiki.markdown().contains("FIND box"), "the guide has the list's filters")
	G.new_game()
	G.stats["best_threat"] = 30
	var n0: int = G.stash.size()
	var lanes: Array = ItemDB.ARCHETYPES.keys()
	var aff: Array = ItemDB.AFFIXES.keys()
	var behs: Array = ItemDB.BEHAVIORS.keys()
	var a: Dictionary = G.make_item(ItemDB.lane_part(lanes[0], 5), 4, [{"id": aff[0], "value": ItemDB.affix_best(aff[0]) * 1.6}, {"id": aff[1], "value": ItemDB.affix_worst(aff[1]) * 1.6}], behs[0])
	var b: Dictionary = G.make_item(ItemDB.lane_part(lanes[0], 4), 2, [{"id": aff[2], "value": ItemDB.affix_worst(aff[2])}], "")
	var c: Dictionary = G.make_item(ItemDB.lane_part(lanes[1], 3), 1, [], "", true)
	var d: Dictionary = G.make_item(ItemDB.lane_part(lanes[1], 2), 3, [], behs[1])
	d["mark"] = "red"
	b["temper"] = 3
	b["plus"] = true
	for it in [a, b, c, d]:
		G.stash.append(it)
	var ua := int(a["uid"])
	var ub := int(b["uid"])
	var uc := int(c["uid"])
	var ud := int(d["uid"])
	tab = LoadoutTab.new()
	tab.size = Vector2(1000, 600)
	add_child(tab)
	await get_tree().process_frame
	check(tab.find_child("StashQuality", true, false) != null and tab.find_child("StashMore", true, false) != null and tab.find_child("StashFind", true, false) != null
		and tab.find_child("StashSort", true, false) != null and tab.find_child("StashCount", true, false) != null and tab.find_child("StashClear", true, false) != null, "the list has quality, MORE, FIND, SORT, a count and CLEAR")
	check(_shown().size() == n0 + 4 and tab._count.text == "%d OF %d" % [n0 + 4, n0 + 4], "with no filter it shows everything, and says how many (%s)" % tab._count.text)
	# tiers
	check(LoadoutTab.TIER_NAMES.has("T5") and LoadoutTab.TIER_NAMES.has("T4 & UP") and LoadoutTab.TIER_NAMES.find("T3") == 4, "T5 and the & UP ranges are on the tier list; the old entries keep their places")
	tab._tier_i = LoadoutTab.TIER_NAMES.find("T5")
	check(_shown() == [ua], "T5 shows the T5 part")
	tab._tier_i = LoadoutTab.TIER_NAMES.find("T4 & UP")
	check(_shown() == [ua, ub], "T4 & UP")
	tab._tier_i = 0
	# quality
	tab._qual_i = LoadoutTab.QUAL_NAMES.find("MALEVOLENT")
	check(_shown() == [ua], "MALEVOLENT")
	tab._qual_i = LoadoutTab.QUAL_NAMES.find("MUTATED & UP")
	check(_shown() == [ua, ud], "MUTATED & UP")
	tab._qual_i = 0
	# MORE
	_more("HAS A BEHAVIOR")
	check(_shown() == [ua, ud], "HAS A BEHAVIOR")
	_more("BEHAVIOR: " + String(ItemDB.BEHAVIORS[behs[1]]["label"]).to_upper())
	check(_shown() == [ud], "one behavior by name")
	_more("HAS AN EMPTY BEHAVIOR SLOT")
	check(_shown().has(ub) and _shown().has(uc) and not _shown().has(ua), "an empty behavior slot")
	_more("AFFIX: " + String(ItemDB.AFFIXES[aff[2]]["label"]).to_upper())
	check(_shown() == [ub], "one affix by name")
	_more("AN AFFIX ROLLED IN ITS TOP QUARTER")
	check(_shown() == [ua], "a top-quarter roll")
	_more("A + PART")
	check(_shown() == [ub], "a + part")
	_more("TEMPERED")
	check(_shown() == [ub], "tempered")
	# (v0.9.89: marks, and found or crafted, went with the loot filter)
	check(not tab._more_opts.any(func(m): return String(m[0]).begins_with("MARKED") or String(m[0]).contains("FOUND")), "MORE has no marks and no found or crafted")
	G.save_loadout("KEEP")
	_more("IN A SAVED LOADOUT")
	var in_lo: Array = _shown()
	check(in_lo.size() >= 1 and not in_lo.has(ua), "in a saved loadout: what you wear when you saved it")
	_more("IN NO SAVED LOADOUT")
	check(_shown().has(ua) and _shown().size() + in_lo.size() == G.stash.size(), "and in none: the rest")
	_more("BEATS WHAT I WEAR ON ITS LANE")
	check(not _shown().has(int(G.equipped["line"])), "a comparison with what you wear runs")
	for sid in SetDB.SETS:
		_more("SET: " + String(SetDB.SETS[sid]["name"]).to_upper())
		break
	tab._more_i = 0
	# FIND
	tab._find_text = String(ItemDB.AFFIXES[aff[0]]["label"]).to_lower()
	check(_shown() == [ua], "FIND by an affix's name")
	tab._find_text = "malevolent t5"
	check(_shown() == [ua], "FIND takes several words, all of which must be on the part")
	tab._find_text = String(ItemDB.BEHAVIORS[behs[1]]["label"]).to_lower()
	check(_shown() == [ud], "FIND by a behavior's name")
	tab._find_text = "zzzz"
	check(_shown().is_empty() and tab._count.text.begins_with("0 OF"), "nothing found is nothing shown")
	# together, and CLEAR
	tab._find_text = ""
	tab._tier_i = LoadoutTab.TIER_NAMES.find("T4 & UP")
	tab._qual_i = LoadoutTab.QUAL_NAMES.find("TUNED & UP")
	_more("TEMPERED")
	check(_shown() == [ub], "the filters work together")
	tab.clear_stash_filters()
	check(_shown().size() == G.stash.size() and tab._qual.selected == 0 and tab._more.selected == 0 and tab._find.text == "", "CLEAR is back to every part")
	# SORT
	var order := func() -> Array:
		tab._refresh_stash()
		var ids := []
		for row in tab._stash.get_children():
			if "item_uid" in row:
				ids.append(int(row.item_uid))
		return ids
	tab._sort_i = 2
	var newest: Array = order.call()
	check(newest.is_empty() or newest[0] == ud, "SORT: NEWEST puts the last part made first")
	tab._sort_i = 1
	var strong: Array = order.call()
	check(strong.is_empty() or strong[0] == ua, "SORT: STRONGEST puts the Malevolent T5 first")
	tab._sort_i = 3
	var temp: Array = order.call()
	check(temp.is_empty() or temp[0] == ub, "SORT: MOST TEMPERED")
	check(not newest.is_empty(), "the list's rows can be read (%d)" % newest.size())
	tab.queue_free()
	_eightball()
	print("v0.9.55 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _eightball() -> void:
	G.new_game()
	G.stats["best_threat"] = 23
	G.upgrades["engine"] = 9
	G.rep = {"rust": 9999.0, "glow": 9999.0, "sewer": 9999.0}
	G.cash = 100000000
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 99999.0
	G.hire_eightball()
	var id: String = G.new_custom_ad("")
	var ad: Dictionary = BuildAds.get_ad(id)
	var want := String(ItemDB.BEHAVIORS.keys()[0])
	ad["mut"] = [want]
	# a keystone on the build
	var kid := String(ItemDB.KEYSTONES.keys()[0])
	var key: Dictionary = G.make_item(String(ItemDB.KEYSTONES[kid]["part"]), 3, [], "")
	G.stash.append(key)
	G.equipped[G.item_slot(key)] = int(key["uid"])
	ad["key"] = [G.item_slot(key), kid]
	check(G.can_mutate(key), "a keystone has a behavior slot")
	var steps: Array = G.eightball_craft_plan(ad)
	var mut_steps := steps.filter(func(st): return String(st.get("kind", "")) == "mutate")
	check(mut_steps.size() == 1 and int(mut_steps[0]["id"]) == int(key["uid"]), "the 8-Ball's plan rolls the behavior the order seeks on the build's keystone first (%s)" % str(mut_steps.map(func(st): return st.get("label", ""))))
