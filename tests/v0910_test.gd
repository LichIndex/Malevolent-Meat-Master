extends Node
## v0.9.10 checks (the economy defaults): the build's identity; the BALANCE menu's 1.0 (and its wave
## numbers) now mean the new defaults: the counter 25 times as fast, cuts worth a tenth, the three
## materials 5 times the crafting cost (Sprinkles, Shards and Mutagen unchanged), favor 3 times the
## price, half as many mutants twice as tough, a full crowd at threat 0, 35% from threat 12, 0.85;
## sales kept exact under a Sprinkle a cut; an older save's meat rescaled once; the guide.
##   godot --headless --path . res://tests/v0910_test.tscn

const TEST_SAVE := "user://v0910_test_save.json"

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
	_identity()
	_defaults()
	_sales()
	_old_meat()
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
	print("v0.9.10 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir == "MalevolentMeatMaster_v0910" and GameState.SAVE_PATH == "user://meatmaster_v0910_save.json", "v0.9.10 keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[0]
	check(str(e[0]) == "v0.9.9" and str(e[2]) == "meatmaster_v099_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.9 save is offered first, slot by slot")
	check(Wiki._version() == "v0.9.10", "the guide is for v0.9.10")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with("v0.9.10"), "the main menu says v0.9.10")
	mm.free()


func _knob(id: String) -> Array:
	for k in Tuning.KNOBS:
		if String(k[0]) == id:
			return k
	return []


func _defaults() -> void:
	var G := GameState
	# the menu's numbers as shipped: every multiplier at 1.0, the wave numbers at the new defaults
	for id in ["sell", "price", "density", "tough", "craft_cash", "craft_scrap", "craft_bits", "craft_chem", "craft_shards", "craft_mutagen", "exotic_favor"]:
		check(is_equal_approx(float(_knob(id)[7]), 1.0) and is_equal_approx(Tuning.value(id), 1.0), "the BALANCE menu's %s ships at 1.0" % id)
	check(is_equal_approx(float(_knob("wave_start")[7]), 1.0) and is_equal_approx(Balance.WAVE_SHARE_START, 1.0), "wave size at threat 0: 100%")
	check(is_equal_approx(float(_knob("wave_end")[7]), 0.35) and is_equal_approx(Balance.WAVE_SHARE_END, 0.35), "wave size from threat 12: 35%")
	check(is_equal_approx(float(_knob("wave_exp")[7]), 0.85) and is_equal_approx(Balance.WAVE_TOUGH_EXP, 0.85), "fewer mutants, tougher mutants: 0.85")
	check(is_equal_approx(Balance.wave_share(0.0), 1.0) and is_equal_approx(Balance.wave_share(12.0), 0.35) and is_equal_approx(Balance.wave_share(30.0), 0.35)
		and is_equal_approx(Balance.wave_tough(12.0), pow(1.0 / 0.35, 0.85)), "the waves follow them")
	# what 1.0 means now
	G.new_game()
	G.upgrades["counter"] = 0
	check(is_equal_approx(G.sell_interval(), 10.0 / 25.0), "the counter sells 25 times as fast (a cut every %.2f s)" % G.sell_interval())
	check(is_equal_approx(Balance.MEAT_VALUE_BASE, 0.1), "a cut is worth a tenth of its base")
	check(is_equal_approx(Balance.density(), 0.5) and is_equal_approx(Balance.toughness(), 2.0), "half as many mutants, twice as tough")
	Balance.TUNE_DENSITY = 2.0
	Balance.TUNE_TOUGH = 0.5
	check(is_equal_approx(Balance.density(), 1.0) and is_equal_approx(Balance.toughness(), 1.0), "(the menu at 2.0 and 0.5 is v0.9.9's default)")
	Tuning.apply()                           # (back to the menu's numbers)
	var c := Balance.tune_craft_cost({"cash": 1000, "scrap": 10, "bits": 12, "chem": 8, "shards": 20, "mutagen": 2})
	check(int(c["cash"]) == 1000 and int(c["scrap"]) == 50 and int(c["bits"]) == 60 and int(c["chem"]) == 40 and int(c["shards"]) == 20 and int(c["mutagen"]) == 2,
		"crafting: the three materials cost 5 times as much, Sprinkles, Shards and Mutagen the same (%s)" % str(c))
	var xid := String(ExoticDB.for_fuel("fuel_lard")[0])
	check(G.exotic_favor_cost(xid) == 360, "an exotic blueprint costs 360 favor (3 times 120; %d)" % G.exotic_favor_cost(xid))
	# the crew's (and the Shoggoth's) estimate of what a kit holds
	var p0 := G.hold_for_power(1000.0, "outskirts")
	Balance.TUNE_DENSITY = 2.0
	Balance.TUNE_TOUGH = 0.5
	var p1 := G.hold_for_power(1000.0, "outskirts")
	Tuning.apply()
	check(p0 < p1, "the crew's estimate counts the tougher mutants (%.1f at the new defaults, %.1f at the old)" % [p0, p1])


func _sales() -> void:
	var G := GameState
	G.new_game()
	G.parked = "outskirts"
	var lot := {"cut": "drumettes", "qty": 10, "value": 0.3, "fresh": 1.0, "taste": [0, 0, 0], "value_mult": 1.0, "recipe": "basic_rub"}
	G.cooked_meat = [lot]
	var before := G.cash
	var sum := 0.0
	var t := Time.get_unix_time_from_system()
	for i in 10:
		sum += G._sell_one(t)
	check(sum > 0.0 and sum < 10.0 and G.cash - before == int(floor(sum + 0.0001)), "cuts under a Sprinkle add up (10 sold for %.2f: +%d)" % [sum, G.cash - before])


func _old_meat() -> void:
	var G := GameState
	G.new_game()
	G.autosave = true
	G.raw_meat = [{"cut": "shank", "qty": 5, "value": 2.0, "fresh": 1.0}]
	G.save_game()
	G.autosave = false
	var f := FileAccess.open(G.save_path, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text()) if f else {}
	if d.is_empty():
		check(false, "(the test can build a save)")
		return
	check(int(d.get("econ_ver", 0)) == 1 and G._load_data(d.duplicate(true)) and is_equal_approx(float(G.raw_meat[0]["value"]), 2.0), "this build's own meat loads as it was")
	d.erase("econ_ver")
	d["raw_meat"] = [{"cut": "shank", "qty": 5, "value": 20.0, "fresh": 1.0}]
	d["cooked_meat"] = [{"cut": "ribs", "qty": 3, "value": 30.0, "fresh": 1.0, "taste": [1, 0, 1], "value_mult": 1.0, "recipe": "basic_rub"}]
	check(G._load_data(d) and is_equal_approx(float(G.raw_meat[0]["value"]), 2.0) and is_equal_approx(float(G.cooked_meat[0]["value"]), 3.0),
		"an older save's meat is worth a tenth, like new meat")


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("one cut every 0.4 s"), "the guide gives the counter's new speed")
	check(md.contains("| Shambler Shank |") and md.contains("◆0.4"), "and the cuts' new values")
