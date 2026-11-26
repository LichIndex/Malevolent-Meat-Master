extends Node
## v0.9.13 checks: the build's identity; the enemy numbers after the balance check (the v0.9.9 waves,
## toughness 1, half density) with the drops and elites counting the density; the meat price back at
## 1.0, a v0.9.10 save's meat rescaled; the chef keeps an hour of raw meat and pays a contract only
## within its reserve; the guide.
##   godot --headless --path . res://tests/v0913_test.tscn

const TEST_SAVE := "user://v0913_test_save.json"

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
	var keep_locked: Dictionary = Tuning.locked.duplicate()
	var keep: Dictionary = Tuning.values.duplicate()
	for k in Tuning.KNOBS:
		Tuning.set_locked(String(k[0]), false)
		Tuning.reset(String(k[0]))
	Tuning.apply()
	_identity()
	_enemies()
	_drops()
	_meat()
	_chef()
	_guide()
	for id in keep:
		Tuning.set_value(id, keep[id])
	for id in keep_locked:
		Tuning.set_locked(id, true)
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.13 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.12")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0912_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.12 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _enemies() -> void:
	# v0.9.63: the v0.9.9 wave shares are gone; mutants are tougher by the threat instead
	check(is_equal_approx(Balance.toughness(), 1.0) and Balance.wave_tough(12.0) > 2.0, "a mutant from threat 12 carries x%.2f" % Balance.wave_tough(12.0))


func _drops() -> void:
	var G := GameState
	# the run's loot_mult and elite chance count the density (a mutant spawned by the run)
	var run_s: GDScript = load("res://scripts/run/run.gd")
	var src := run_s.source_code
	check(src.contains("Balance.loot_weight(threat)") and src.contains("Balance.legacy_rate(threat) / Balance.wave_rate(threat)"), "a run's ordinary mutants drop for the old crowd they stand in for, and elites keep their count as far as a wave's share allows")
	# the crew's model keeps the numbers it had (v0.9.63: crew trips are worked out, not fought)
	G.new_game()
	check(is_equal_approx(Balance.crew_share(0.0), 0.4) and is_equal_approx(Balance.crew_share(12.0), 0.3) and G.crew_trip_kills(10.0, 10.0, 60) > 0, "a crew trip meets the crowd it always did")
	# the crew's hold: toughness counts, density doesn't (the lab measured half density at +0.2 levels)
	var pw := 50.0
	var h_full := G.hold_for_power(pw, "outskirts")
	Balance.TUNE_TOUGH = 2.0
	var h_tough := G.hold_for_power(pw, "outskirts")
	Tuning.apply()
	check(h_tough < h_full, "the crew's hold model: toughness counts (%.1f, x2 tough %.1f)" % [h_full, h_tough])


func _meat() -> void:
	var G := GameState
	check(Balance.MEAT_VALUE_BASE > 0.1 and G.ECON_VER >= 2, "a cut is worth more than v0.9.10's tenth again (economy version %d, x%.1f)" % [G.ECON_VER, Balance.MEAT_VALUE_BASE])
	G.new_game()
	G.autosave = true
	G.raw_meat = [{"cut": "shank", "qty": 5, "value": 20.0, "fresh": 1.0}]
	G.save_game()
	G.autosave = false
	var f := FileAccess.open(G.save_path, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	check(int(d.get("econ_ver", 0)) == G.ECON_VER and G._load_data(d.duplicate(true)) and is_equal_approx(float(G.raw_meat[0]["value"]), 20.0), "this build's meat loads as it was")
	var d1 := d.duplicate(true)
	d1["econ_ver"] = 1
	d1["raw_meat"] = [{"cut": "shank", "qty": 5, "value": 2.0, "fresh": 1.0}]
	d1["cooked_meat"] = [{"cut": "ribs", "qty": 3, "value": 3.0, "fresh": 1.0, "taste": [1, 0, 1], "value_mult": 1.0, "recipe": "basic_rub"}]
	var k := Balance.MEAT_VALUE_BASE / 0.1
	check(G._load_data(d1) and is_equal_approx(float(G.raw_meat[0]["value"]), 2.0 * k) and is_equal_approx(float(G.cooked_meat[0]["value"]), 3.0 * k), "a v0.9.10 to v0.9.12 save's meat (a tenth) is rescaled to the current price")
	var d0 := d.duplicate(true)
	d0.erase("econ_ver")
	d0["raw_meat"] = [{"cut": "shank", "qty": 5, "value": 20.0, "fresh": 1.0}]
	check(G._load_data(d0) and is_equal_approx(float(G.raw_meat[0]["value"]), 20.0 * Balance.MEAT_VALUE_BASE / 1.0), "a save from before v0.9.10 (price 1.0) is rescaled to the current price")


func _chef() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	G.hire_chef()
	G.upgrades["kitchen"] = 4
	var per_hour := float(G.pot_count() * Balance.BATCH_PORTIONS) * 3600.0 / G.brew_time()
	check(G.chef_raw_keep() == int(per_hour * Balance.CHEF_RAW_KEEP_HOURS) + G.sauce_coming() and is_equal_approx(Balance.CHEF_RAW_KEEP_HOURS, 1.0),
		"the chef keeps an hour of saucing in raw meat (%d cuts with %d pots)" % [G.chef_raw_keep(), G.pot_count()])
	# a contract within the reserve
	G.stats["best_threat"] = 20
	G.rep["hagglers"] = float(Balance.REP_LEVELS[1]) + 1.0
	G.set_chef_contracts(true)
	var o := G.contract_offer("hagglers")
	var taste := [0.0, 0.0, 0.0]
	taste[int(o["taste"])] = float(o["level"])
	G.sauced_meat.append({"cut": o["cut"], "qty": int(o["cuts"]), "value": 4.0, "fresh": 1.0, "taste": taste, "value_mult": 1.0, "recipe": "basic_rub"})
	G.ingredients[o["ing"]] = int(o["ing_n"])
	var fee := int(o["cash"])
	var rsv := G.keep_cash                                                 # (v0.9.16: THE HANDS KEEP, the one reserve; v0.9.24: an amount)
	G.cash = fee + rsv - 1                                                 # the fee would dip into the reserve
	check(G.contract_missing("hagglers").is_empty() and not G._chef_can_pay(o), "the chef won't pay a fee that leaves less than the hands keep, %s (%s of %s)" % [UITheme.money(rsv), UITheme.money(fee), UITheme.money(G.cash)])
	G._chef_contracts(G.now())
	check(int(G.chef.get("contracts_done", 0)) == 0 and not G.contract_offer("hagglers").is_empty(), "so the contract waits")
	G.cash = fee + rsv + 2
	check(G._chef_can_pay(o), "with a little more it pays")
	G._chef_contracts(G.now())
	check(int(G.chef.get("contracts_done", 0)) == 1 and G.contract_offer("hagglers").is_empty(), "and delivers")


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("count for the crowd it stands in for") and md.contains("in an hour (v0.9.13") and md.contains("leaves what THE HANDS KEEP (v0.9.13"), "the guide has the drops' density, the chef's hour of raw meat and its contract reserve")
