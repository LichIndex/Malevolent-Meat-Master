extends Node
## v0.6 checks (no display needed): the FPS counter setting, the balance-pass
## rules (difficulty curve, tier unlocks, Infested from 22, Malevolent only in
## Infested salvage, map growth, retuned lanes/keystones/sets and their texts),
## the lab's rules hook, and importing a v0.5 save.
##   godot --headless --path . res://tests/v06_test.tscn

const SaveHider := preload("res://tests/save_hider.gd")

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
	var G := GameState
	G.save_path = "user://v06_test_save.json"
	G.new_game()
	_fps()
	_curve_and_tiers()
	_drops()
	_content()
	_rules_hook()
	_rust_flats_v061()
	_import_v06()
	_import_v05()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://v06_test_save.json"))
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _fps() -> void:
	var before := Settings.show_fps
	var label: Label = Settings.find_child("FpsCounter", true, false)
	check(label != null, "the FPS counter exists")
	Settings.set_value("show_fps", false)
	check(not Settings._fps_layer.visible, "SHOW FPS off hides it")
	var cf := ConfigFile.new()
	cf.load(Settings.PATH)
	check(bool(cf.get_value("video", "show_fps", true)) == false, "the FPS setting is saved")
	Settings.set_value("show_fps", true)
	check(Settings._fps_layer.visible, "SHOW FPS on shows it")
	Settings._update_fps()
	check(label.text.ends_with("MS") and label.text.contains("FPS"), "it reads frames per second and frame time (%s)" % label.text)
	Settings.set_value("show_fps", before)


func _curve_and_tiers() -> void:
	check(absf(Balance.curve_mult(0.0) - 1.0) < 1e-6, "curve: x1 at threat 0")
	var c11 := Balance.curve_mult(11.0)
	check(absf(c11 - pow(1.19, 11.0)) < 1e-3, "curve: x1.19 a level up to 11 (%.2f)" % c11)
	check(absf(Balance.curve_mult(15.0) - c11 * pow(1.10, 4.0)) < 1e-2, "curve: x1.10 a level past 11")
	check(Balance.curve_notes().size() == 2, "the map panel explains the curve (%s)" % str(Balance.curve_notes()))
	var t := []
	for th in [0.0, 5.9, 6.0, 11.9, 12.0, 15.9, 16.0, 30.0]:
		t.append(Balance.tier_for_threat(th))
	check(t == [1, 1, 2, 2, 3, 3, 4, 5], "tiers unlock at threat 6 / 12 / 16 (and T5 to craft at 24, v0.9.28) (%s)" % str(t))
	var G := GameState
	G.stats["best_threat"] = 11
	check(G.max_craft_tier() == 2, "best threat 11 crafts up to T2")
	G.stats["best_threat"] = 16
	check(G.max_craft_tier() == 4, "best threat 16 crafts T4")
	check(G.salvage_tiers(3.0) == Vector2i(0, 1), "threat 3 salvage: T0-T1")
	check(G.salvage_tiers(8.0) == Vector2i(1, 2), "threat 8 salvage: T1-T2")
	check(G.salvage_tiers(13.0) == Vector2i(2, 3), "threat 13 salvage: T2-T3")
	check(G.salvage_tiers(18.0) == Vector2i(3, 4), "threat 18 salvage: T3-T4")
	check(EndgameDB.INFESTED_FROM == 21 and G.salvage_tiers(22.0) == Vector2i(4, 4), "Infested from threat 22: T4 only")
	check(absf(G.growth("glow_crater", "health") - 1.18) < 1e-6, "Glow Crater health grows x1.18")
	check(absf(G.growth("sewer_delta", "health") - 1.24) < 1e-6, "Sewer Delta health grows x1.24 (v0.9.88: the places levelled; it was x1.20)")
	check(absf(G.growth("rust_flats", "armor") - 1.29) < 1e-6, "Rust Flats armor grows x1.29")
	check(absf(G.growth("outskirts", "health") - 1.17) < 1e-6, "Outskirts unchanged")
	G.stats["best_threat"] = 0
	G.still_blueprints = ["fuel_lard"]
	check(str(G.blueprint_for_dest("sewer_delta").get("fuel", "")) == "fuel_napalm", "Sewer Delta offers Napalm (threat 4) before Fryer Oil (12)")
	G.still_blueprints = ["fuel_lard", "fuel_napalm"]
	# v0.8.0: Fryer Oil's blueprint moved to the Flesh Farms
	check(G.blueprint_for_dest("sewer_delta").is_empty() and str(G.blueprint_for_dest("flesh_farms").get("fuel", "")) == "fuel_fryer", "then Fryer Oil (at the Flesh Farms since v0.8.0)")
	G.still_blueprints = ["fuel_lard"]


func _drops() -> void:
	var G := GameState
	G.upgrades["workbench"] = 8
	var mal_pre := 0
	var mal_inf := 0
	var t4_pre := 0
	for i in 400:
		var a := G.random_salvage(20.0, 6.0)
		if int(a["quality"]) >= 4:
			mal_pre += 1
		if G.item_tier(a) >= 4:
			t4_pre += 1
		var b := G.random_salvage(26.0, 6.0)
		if int(b["quality"]) >= 4:
			mal_inf += 1
	check(mal_pre == 0, "no Malevolent salvage before the Infested levels (%d of 400)" % mal_pre)
	check(mal_inf > 0, "Malevolent salvage in Infested runs (%d of 400)" % mal_inf)
	check(absf(G.infested_quality(24.0) - 3.0 * Balance.INFESTED_QUALITY_PER_LEVEL) < 1e-6 and G.infested_quality(20.0) == 0.0, "salvage quality climbs with every Infested level")
	check(t4_pre > 0, "T4 salvage drops from threat 16 on (%d of 400 at threat 20)" % t4_pre)
	var sp_mal := 0
	for i in 200:
		if int(G.random_set_piece("outskirts", 18.0, 6.0)["quality"]) >= 4:
			sp_mal += 1
	check(sp_mal == 0, "set pieces follow the same rule (%d)" % sp_mal)
	check(absf(G.gear_taper(6.0) - 1.0) < 1e-6 and absf(G.gear_taper(16.0) - pow(0.88, 10.0)) < 1e-6, "gear drops taper x0.88 a level from threat 6")
	G.upgrades["workbench"] = 0


func _content() -> void:
	var a: Dictionary = ItemDB.ARCHETYPES
	check(absf(float(a["lance"]["primary_mult"]) - 1.2) < 1e-6, "Lance range x1.2 (v0.9.34; 1.04 before)")
	check(String(a["lance"]["benefit"]).contains("1.2"), "Lance text matches")
	check(absf(float(a["insulated"]["primary_mult"]) - 1.6) < 1e-6 and absf(float(a["insulated"]["mechanics"]["cool_delay"]) - 1.0) < 1e-6, "Insulated: x1.6 cap, 1 s delay")
	check(String(a["insulated"]["drawback"]).contains("0.9"), "Insulated text matches")
	check(absf(float(a["bloom"]["mechanics"]["near_pct"]) - 2.2) < 1e-6 and String(a["bloom"]["benefit"]).contains("220%"), "Bloom +220% within 280 px")
	check(absf(float(a["stoker"]["mechanics"]["stoker_cap"]) - 0.2) < 1e-6 and String(a["stoker"]["benefit"]).contains("20%"), "Stoker caps at +20%")
	var k: Dictionary = ItemDB.KEYSTONES
	check(absf(float(k["fever_grip"]["mechanics"]["fever"]) - 5.0) < 1e-6 and String(k["fever_grip"]["rule"]).contains("+25% stack damage per 5% heat"), "Fever Grip +25% per 5% heat (v0.9.34; 7% from v0.9.24)")
	check(not k.has("backdraft_ring") and k.has("feeding_frenzy"), "Backdraft Ring is gone (v0.9.34): Feeding Frenzy has its slot")
	check(absf(float(FuelDB.FUELS["fuel_rad"]["dmg"]) - 0.19) < 1e-6, "Rad Syrup damage 0.19 (v0.9.9; 0.18 since v0.6)")
	check(absf(float(FuelDB.FUELS["fuel_thermite"]["dmg"]) - 1.0) < 1e-6, "Thermite Slurry damage 1.0")
	# every set bonus text quotes its own numbers
	var s := SetDB.SETS
	check(absf(float(s["grease"]["bonus"][2]["stats"]["potency_pct"]) - 0.6) < 1e-6 and String(s["grease"]["bonus"][2]["text"]).contains("60%"), "Grease 2pc +60% on every fuel (v0.7.8; was Lard +85%)")
	check(int(s["grease"]["bonus"][4]["mechanics"]["explode_stacks"]) == 6 and String(s["grease"]["bonus"][4]["text"]).contains("6 stacks"), "Grease Fire 6 stacks (v0.9.24; 2 before)")
	check(int(s["tesla"]["bonus"][4]["mechanics"]["chain"]) == 6 and String(s["tesla"]["bonus"][4]["text"]).contains("6 nearby"), "Arc chains to 6 (v0.9.24; 3 from v0.9.9)")
	check(int(s["meltdown"]["bonus"][4]["mechanics"]["critical_mass"]) == 30 and String(s["meltdown"]["bonus"][4]["text"]).contains("30+"), "Critical Mass at 30 stacks (v0.9.24; 80 from v0.9.9)")
	check(absf(float(s["deep_fryer"]["bonus"][4]["mechanics"]["battered_cap"]) - 3.0) < 1e-6 and String(s["deep_fryer"]["bonus"][4]["text"]).contains("+300%"), "Battered caps at +300% (v0.9.24; +120% from v0.9.9)")
	check(not s.has("thrift_shop") and absf(float(s["slow_cooker"]["bonus"][4]["stats"]["potency_pct"]) - 0.57) < 1e-6, "the Thrift Shop is retired into the Slow Cooker (v0.9.24); Slow Cooker 4pc +57% on every fuel")
	check(not s.has("cocktail_hour") and s.has("moonshine_run"), "Cocktail Hour is retired into Moonshine Run (v0.9.24)")
	check(String(s["boiler_room"]["bonus"][4]["text"]).contains("once per %d s" % int(Balance.COOKER_CD)) and String(s["boiler_room"]["bonus"][4]["text"]).contains("%d s with" % int(Balance.COOKER_TIME)) and String(s["boiler_room"]["bonus"][4]["text"]).contains("+%d%% flow" % int(round(Balance.COOKER_FLOW * 100.0))), "Pressure Cooker text matches its numbers")
	check(String(EffectMechanics.MECHANICS["pressure_cooker"]["desc"]).contains("once per %d s" % int(Balance.COOKER_CD)), "and so does its tooltip")
	check(not s["glacier"]["bonus"][4]["mechanics"].has("shatter") and not String(s["glacier"]["bonus"][4]["text"]).contains("shatter"), "Frost Napalm no longer shatters")
	check(not s["bandolier"]["bonus"][4]["stats"].has("potency_pct") and absf(float(s["bandolier"]["bonus"][3]["mechanics"]["swap_bonus"]) - 0.5) < 1e-6, "Bandolier: +50% after a swap (v0.9.24; 15% from v0.9.9), Quick Draw without the refund")
	check(absf(float(s["hellmouth"]["bonus"][3]["stats"]["potency_pct"]) - 0.3) < 1e-6 and String(s["hellmouth"]["bonus"][3]["text"]).contains("30%"), "Hellmouth 3pc: +30% stack damage (v0.9.9; it ran 30% cooler)")
	var all_ok := true
	for sid in s:
		for tier in [2, 3, 4]:
			var b: Dictionary = s[sid]["bonus"][tier]
			if String(b.get("text", "")) == "" or (b.get("stats", {}).is_empty() and b.get("mechanics", {}).is_empty() and not b.has("transform")):
				all_ok = false
				print("  empty bonus: %s %d" % [sid, tier])
	check(all_ok, "no set bonus is left empty")


func _rules_hook() -> void:
	var old_curve: Array = Balance.CURVE.duplicate(true)
	var old_inf := EndgameDB.INFESTED_FROM
	Balance.apply_rules({"CURVE": [[5, 2.0]], "EndgameDB.INFESTED_FROM": 30})
	check(absf(Balance.curve_mult(6.0) - 32.0) < 1e-6 and EndgameDB.INFESTED_FROM == 30, "the lab's rules hook sets static vars")
	Balance.apply_rules({"CURVE": old_curve, "EndgameDB.INFESTED_FROM": old_inf})
	check(Balance.CURVE == old_curve and EndgameDB.INFESTED_FROM == old_inf, "and puts them back")


## v0.6.1: Rust Flats health grows x1.12 a level (was x1.13), armor still x1.28.
func _rust_flats_v061() -> void:
	var G := GameState
	check(absf(G.growth("rust_flats", "health") - 1.12) < 1e-6 and absf(G.growth("rust_flats", "armor") - 1.29) < 1e-6, "v0.6.1: Rust Flats health x1.12, armor x1.29 (v0.9.88)")
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check((dir.begins_with("MalevolentMeatMaster_v06") or dir.begins_with("MalevolentMeatMaster_v07") or dir.begins_with("MalevolentMeatMaster_v08") or dir.begins_with("MalevolentMeatMaster_v09")) and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file (%s)" % dir)


func _p06() -> String:
	return OS.get_user_data_dir().get_base_dir().path_join("MalevolentMeatMaster_v06").path_join("meatmaster_v06_save.json")


## v0.6.1: the v0.6 save is the first one offered for import.
func _import_v06() -> void:
	var G := GameState
	var hidden_newer := SaveHider.hide(["v0.6.1", "v0.6.2", "v0.6.3", "v0.6.4", "v0.6.5", "v0.6.6", "v0.6.7", "v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38"])     # v0.6.2 offers a v0.6.1 save first
	var p06 := _p06()
	var backup := ""
	if FileAccess.file_exists(p06):
		backup = FileAccess.get_file_as_string(p06)
	DirAccess.make_dir_recursive_absolute(p06.get_base_dir())
	G.new_game()
	G.cash = 54321
	G.stats["runs"] = 7
	G.save_path = p06
	G.save_game()
	G.save_path = "user://v06_test_save.json"
	G.new_game()
	check(str(G.older_save().get("label", "")) == "v0.6", "finds the v0.6 save first")
	check(G.import_older() and G.cash == 54321 and int(G.stats["runs"]) == 7, "imports the v0.6 save")
	if backup != "":
		var f := FileAccess.open(p06, FileAccess.WRITE)
		f.store_string(backup)
	else:
		DirAccess.remove_absolute(p06)
	SaveHider.restore(hidden_newer)


func _import_v05() -> void:
	var G := GameState
	# v0.6.1: a real v0.6 save would be offered first; set it aside for this check
	var hidden_newer := SaveHider.hide(["v0.6.1", "v0.6.2", "v0.6.3", "v0.6.4", "v0.6.5", "v0.6.6", "v0.6.7", "v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38"])
	var p06 := _p06()
	var hidden06 := p06 + ".v061test"
	if FileAccess.file_exists(p06):
		DirAccess.rename_absolute(p06, hidden06)
	var p05: String = OS.get_user_data_dir().get_base_dir().path_join("MalevolentMeatMaster_v05").path_join("meatmaster_v05_save.json")
	var backup := ""
	if FileAccess.file_exists(p05):
		backup = FileAccess.get_file_as_string(p05)
	DirAccess.make_dir_recursive_absolute(p05.get_base_dir())
	G.new_game()
	G.cash = 65432
	G.stats["runs"] = 9
	G.save_path = p05
	G.save_game()
	G.save_path = "user://v06_test_save.json"
	G.new_game()
	var o := G.older_save()
	check(str(o.get("label", "")) == "v0.5", "finds the v0.5 save first")
	check(G.import_older() and G.cash == 65432 and int(G.stats["runs"]) == 9, "imports the v0.5 save")
	check(FileAccess.file_exists("user://v06_test_save.json"), "imported game saved in this build's own folder")
	if backup != "":
		var f := FileAccess.open(p05, FileAccess.WRITE)
		f.store_string(backup)
	else:
		DirAccess.remove_absolute(p05)
	if FileAccess.file_exists(hidden06):
		DirAccess.rename_absolute(hidden06, p06)
	SaveHider.restore(hidden_newer)
