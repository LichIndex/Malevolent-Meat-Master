extends Node
## v0.9.16 checks (the audit's housekeeping): the build's identity; the chef's contracts respect THE HANDS
## KEEP; a material goal past the Shed farms the Sprinkles for a bigger Shed instead of waiting; the
## Serving Counter's levels raise the price, not the speed; a new game's loot filter is on and keeps
## upgrades, sets, Malevolent, keystones and exotics; the guide's stale lines.
##   godot --headless --path . res://tests/v0916_test.tscn

const TEST_SAVE := "user://v0916_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_reserve()
	_shed()
	_counter()
	_filter()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.16 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.15")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87"] and str(e[2]) == "meatmaster_v0915_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.15 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _reserve() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	G.stats["best_threat"] = 20
	G.hire_chef()
	G.set_chef_contracts(true)
	G.rep["hagglers"] = float(Balance.REP_LEVELS[1]) + 1.0
	var o := G.contract_offer("hagglers")
	var fee := int(o["cash"])
	G.set_keep_cash(25000)
	G.cash = fee + 25000 - 1
	check(not G._chef_can_pay(o), "with THE HANDS KEEP at ◆25,000, a fee of %s needs %s in hand: the chef waits at %s" % [UITheme.money(fee), UITheme.money(fee + 25000), UITheme.money(G.cash)])
	G.cash = fee + 25000 + 1
	check(G._chef_can_pay(o), "and pays with it")
	G.set_keep_cash(0)
	G.cash = fee
	check(G._chef_can_pay(o), "at ◆0 it pays down to the last Sprinkle")
	G.set_keep_cash(Balance.KEEP_DEFAULT)


func _shed() -> void:
	var G := GameState
	G.new_game()
	G.hire_eightball()
	G.set_keep_cash(0)
	G.mats["bits"] = float(G.mat_cap())
	G.cash = 10
	G.add_goal({"kind": "mats", "mat": "bits", "amount": 20000})
	var p := G.goal_plan(G.goals()[0])
	check(not p.has("blocked") and p.has("dest") and String(p.get("why", "")).contains("bigger Shed"), "a bits goal with the Shed full and no Sprinkles farms the Sprinkles for a bigger Shed (%s)" % str(p.get("why", p)))
	G.cash = 1000000
	for mm in G.mats:
		G.mats[mm] = maxf(G.mats[mm], 1000.0)
	G.shards = 1000
	p = G.goal_plan(G.goals()[0])
	check(String(p.get("act", "")) == "shed", "and with the Sprinkles in hand it buys the Shed level (%s)" % str(p))


func _counter() -> void:
	var G := GameState
	G.new_game()
	G.upgrades["counter"] = 0
	var iv0 := G.sell_interval()
	G.upgrades["counter"] = 6
	check(is_equal_approx(G.sell_interval(), iv0) and is_equal_approx(iv0, Balance.SELL_INTERVAL), "the counter's levels no longer change its speed (a cut every %.2f s)" % iv0)
	check(is_equal_approx(G.counter_price_mult(), 1.0 + 6 * Balance.COUNTER_PRICE_PER_LEVEL), "six levels: every cut sells for +%d%%" % int(round(600 * Balance.COUNTER_PRICE_PER_LEVEL)))
	var lot := {"cut": "shank", "qty": 1, "value": 10.0, "fresh": 1.0, "taste": [0.0, 0.0, 0.0], "value_mult": 1.0}
	var p6 := Market.unit_price(lot, "hagglers", G.now())
	G.upgrades["counter"] = 0
	var p0 := Market.unit_price(lot, "hagglers", G.now())
	check(is_equal_approx(p6, p0 * (1.0 + 6 * Balance.COUNTER_PRICE_PER_LEVEL)), "and the market prices it so (%.2f against %.2f)" % [p6, p0])
	check(String(WorldDB.UPGRADES["counter"]["desc"]).contains("5% more"), "the building says so")


func _filter() -> void:
	var G := GameState
	G.new_game()
	var f := G.loot_filter
	check(bool(f["on"]) and bool(f["upgrades"]) and bool(f["keep_sets"]) and bool(f["keep_mal"]), "a new game's loot filter is on: upgrades, set pieces and Malevolent parts kept")
	var mine := G.make_item(ItemDB.lane_part("gusher", 2), 1, [], "")
	G.stash.append(mine)
	G.equip(int(mine["uid"]))
	var worse := G.make_item(ItemDB.lane_part("gusher", 1), 0, [], "")
	check(not G.loot_keeps(worse, f), "a junk T1 line no better than the one you wear is salvaged")
	var better := G.make_item(ItemDB.lane_part("gusher", 3), 2, [], "")
	check(G.loot_keeps(better, f), "a better one is kept")
	var key := G.random_keystone(20)
	check(G.loot_keeps(key, f), "keystones are kept")
	var bl := G.blank_loot_filter()
	check(not bool(bl["on"]) and not bool(bl["upgrades"]), "the old keep-everything filter is still there as the blank one")
	# a saved filter loads as it was saved
	G.loot_filter = bl
	G.autosave = true
	G.save_game()
	G.autosave = false
	G.load_game()
	check(not bool(G.loot_filter["on"]) and not bool(G.loot_filter["upgrades"]), "a save with the filter off loads with it off")
	check(bool(G.loot_preset("light")["on"]) and not bool(G.loot_preset("light")["upgrades"]) and bool(G.loot_preset("default")["upgrades"]), "presets start from the blank filter; DEFAULT is the new game's")


func _guide() -> void:
	var md := Wiki.markdown()
	check(not md.contains("the gun burns you") and md.contains("locks out for 2 s"), "the guide's heat line is the lockout")
	check(not md.contains("%%") and md.contains("◆5,000 (the default)"), "THE HANDS KEEP prints its amounts (v0.9.24)")
	check(md.contains("adds +5% to every cut's price"), "and the counter's levels say what they do")
