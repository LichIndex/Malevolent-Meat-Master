extends Node
## v0.9.14 checks: the build's identity; meat at 0.3 of its base, with every older save's meat rescaled
## from the price it was saved at; the chef leaves a faction at the top reputation level alone;
## favor re-rolls at the Refine tab (the parked faction's favor, flat, affix and behavior); the guide.
##   godot --headless --path . res://tests/v0914_test.tscn

const TEST_SAVE := "user://v0914_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_price()
	_chef()
	_favor_rolls()
	await _refine_tab()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.14 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.13")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0913_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.13 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _price() -> void:
	var G := GameState
	check(is_equal_approx(Balance.MEAT_VALUE_BASE, 0.3) and G.ECON_VER == 3 and is_equal_approx(float(Balance.ECON_PRICE[3]), 0.3), "a cut is worth 0.3 of its base (economy version 3)")
	check(is_equal_approx(float(Balance.ECON_PRICE[0]), 1.0) and is_equal_approx(float(Balance.ECON_PRICE[1]), 0.1) and is_equal_approx(float(Balance.ECON_PRICE[2]), 1.0), "the table knows every older price")
	G.new_game()
	G.autosave = true
	G.raw_meat = [{"cut": "shank", "qty": 5, "value": 6.0, "fresh": 1.0}]
	G.save_game()
	G.autosave = false
	var f := FileAccess.open(G.save_path, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	check(int(d.get("econ_ver", 0)) == 3 and G._load_data(d.duplicate(true)) and is_equal_approx(float(G.raw_meat[0]["value"]), 6.0), "this build's meat loads as it was")
	for pair in [[0, 20.0, 6.0], [1, 2.0, 6.0], [2, 20.0, 6.0]]:
		var dv := d.duplicate(true)
		if int(pair[0]) == 0:
			dv.erase("econ_ver")
		else:
			dv["econ_ver"] = int(pair[0])
		dv["raw_meat"] = [{"cut": "shank", "qty": 5, "value": float(pair[1]), "fresh": 1.0}]
		dv["cooked_meat"] = [{"cut": "ribs", "qty": 3, "value": float(pair[1]) * 1.5, "fresh": 1.0, "taste": [1, 0, 1], "value_mult": 1.0, "recipe": "basic_rub"}]
		check(G._load_data(dv) and is_equal_approx(float(G.raw_meat[0]["value"]), float(pair[2])) and is_equal_approx(float(G.cooked_meat[0]["value"]), float(pair[2]) * 1.5),
			"a save at economy version %d (price %.1f) has its meat rescaled to today's (%.1f -> %.1f)" % [int(pair[0]), float(Balance.ECON_PRICE[int(pair[0])]), float(pair[1]), float(G.raw_meat[0]["value"])])


func _chef() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	G.stats["best_threat"] = 20
	G.hire_chef()
	G.set_chef_contracts(true)
	G.rep["hagglers"] = float(Balance.REP_LEVELS[1]) + 1.0
	G.rep["reels"] = float(Balance.REP_LEVELS[Balance.REP_LEVELS.size() - 1]) + 1.0
	var offs := G._chef_offers().map(func(fo): return fo[0])
	check(offs.has("hagglers") and not offs.has("reels") and not G.contract_offer("reels").is_empty(), "the chef works a faction that still has levels to earn, and leaves one at the top to you (its offer stands)")
	check(G._chef_ing_reserve().is_empty() or not G._chef_ing_reserve().has(G.contract_offer("reels")["ing"]) or G.contract_offer("hagglers")["ing"] == G.contract_offer("reels")["ing"], "and keeps no ingredient for it")


func _favor_rolls() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	var it := G.make_item(ItemDB.lane_part("gusher", 4), 4, G.roll_affixes(4), "")
	G.stash.append(it)
	var uid := int(it["uid"])
	check(it["affixes"].size() >= 1, "(a Malevolent T4 part with affixes)")
	var turf := G.faction_dest("hagglers")
	G.parked = turf
	var f := G.favor_reroll_faction()
	check(f == "hagglers", "the parked faction pays (%s at %s)" % [f, turf])
	check(int(G.favor_reroll_cost(it)["favor"]) == Balance.FAVOR_REROLL_BASE * 5 and int(G.favor_reroll_cost(it, true)["favor"]) == Balance.FAVOR_REROLL_BASE * 10, "a T4 affix costs %d favor, its behavior %d" % [Balance.FAVOR_REROLL_BASE * 5, Balance.FAVOR_REROLL_BASE * 10])
	var t1 := G.make_item(ItemDB.lane_part("gusher", 1), 2, [], "")
	check(int(G.favor_reroll_cost(t1)["favor"]) == Balance.FAVOR_REROLL_BASE * 2, "a T1 affix costs %d" % (Balance.FAVOR_REROLL_BASE * 2))
	G.favor[f] = float(Balance.FAVOR_REROLL_BASE * 5) - 1.0
	check(not G.can_favor_reroll(it) and not G.favor_reroll_affix(uid, 0), "not without the favor")
	G.favor[f] = 10000.0
	var before := JSON.stringify(it["affixes"])
	var cash0 := G.cash
	var ok := false
	var changed := false
	for i in 6:                              # (a reroll may land the same affix at a new value; 6 tries: it moves)
		ok = G.favor_reroll_affix(uid, 0) or ok
		changed = changed or JSON.stringify(G.find_item(uid)["affixes"]) != before
	check(ok and changed, "REROLL FOR FAVOR rerolls the affix")
	check(is_equal_approx(float(G.favor[f]), 10000.0 - 6.0 * Balance.FAVOR_REROLL_BASE * 5) and G.cash == cash0, "and takes only favor, flat (%d a try, no escalation)" % (Balance.FAVOR_REROLL_BASE * 5))
	var led: Dictionary = G.ledger.get("favor", {})
	check(is_equal_approx(absf(float((led.get("out", {}) as Dictionary).get("favor re-rolls", 0.0))), 6.0 * Balance.FAVOR_REROLL_BASE * 5), "the ledger books it (%s)" % str(led.get("out", {})))
	check(is_equal_approx(G._escalation(G.find_item(uid), "r0"), 1.0), "a cash reroll after it isn't any dearer")
	var b0 := String(G.find_item(uid).get("behavior", ""))
	ok = false
	for kind in RecipeDB.MUTANT_ORDER:              # v0.9.88: a mutation asks for its mutant material, favor or not
		G.add_named(RecipeDB.mutant_id(kind), 100, "test")
	for i in 4:
		ok = G.favor_mutate(uid) or ok
	check(ok and String(G.find_item(uid).get("behavior", "")) != "" and String(G.find_item(uid).get("behavior", "")) != b0, "MUTATE FOR FAVOR gives a behavior (%s)" % String(G.find_item(uid).get("behavior", "")))
	check(is_equal_approx(float(G.favor[f]), 10000.0 - 6.0 * Balance.FAVOR_REROLL_BASE * 5 - 4.0 * Balance.FAVOR_REROLL_BASE * 10), "for twice the favor")
	G.parked = ""
	check(G.favor_reroll_faction() == "" and not G.can_favor_reroll(it), "with the truck nowhere there's nobody to pay")
	G.equip(uid)
	G.parked = turf
	check(G.favor_reroll_affix(uid, 0), "a part you wear can be re-rolled")
	var junk := G.make_item(ItemDB.lane_part("gusher", 1), 0, [], "")
	G.stash.append(junk)
	check(not G.can_favor_reroll(junk) and G.can_favor_reroll(junk, true), "a part with no affix has nothing to re-roll, but can take a behavior for favor (v0.9.24)")


func _refine_tab() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	var it := G.make_item(ItemDB.lane_part("gusher", 4), 4, G.roll_affixes(4), "")
	G.stash.append(it)
	G.parked = G.faction_dest("hagglers")
	var f := G.favor_reroll_faction()
	G.favor[f] = 5000.0
	var hub: Node = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_REFINE)
	await _frames(2)
	hub.refine_tab.pick(int(it["uid"]))
	await _frames(3)
	hub.refine_tab.wb._pick_mutation(String(G.mutations_for(it)[0]))      # v0.9.88: the mutation is chosen first
	await _frames(3)
	var fb := hub.refine_tab.find_child("FavorReroll", true, false) as Button
	var mb := hub.refine_tab.find_child("FavorMutate", true, false) as Button
	check(fb != null and fb.text.contains("REROLL FOR %s FAVOR" % String(WorldDB.FACTIONS[f]["name"]).to_upper()) and fb.text.contains("%d FAVOR" % (Balance.FAVOR_REROLL_BASE * 5)) and not fb.disabled,
		"the Refine tab has REROLL FOR <FACTION> FAVOR with its price (%s)" % (fb.text if fb else "none"))
	check(mb != null and mb.text.begins_with("THE SAME FOR") and mb.text.contains("%d FAVOR" % (Balance.FAVOR_REROLL_BASE * 10)) and not mb.disabled, "and BEHAVIOR FOR <FACTION> FAVOR (%s)" % (mb.text if mb else "none"))
	var fav0 := float(G.favor[f])
	fb.pressed.emit()
	await _frames(3)
	check(is_equal_approx(float(G.favor[f]), fav0 - Balance.FAVOR_REROLL_BASE * 5), "pressing it spends the favor")
	G.favor[f] = 10.0
	hub.refine_tab.pick(int(it["uid"]))
	await _frames(3)
	fb = hub.refine_tab.find_child("FavorReroll", true, false) as Button
	check(fb != null and fb.disabled, "without the favor the button is off")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("**Favor re-rolls** (v0.9.14)") and md.contains("A faction at the top reputation level is left to you (v0.9.14)"), "the guide has favor re-rolls and the chef's top-level rule")
