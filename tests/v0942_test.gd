extends Node
## v0.9.42 checks (the balance pass): the build's identity; every one of the eighteen sets has a five-piece
## bonus (on at five pieces, off at four, never past 100%, in words on its card); the effects' conditions and
## targets; the reworked exotic rules are in the table and take hold in a run.
##   godot --headless --path . res://tests/v0942_test.tscn

const TEST_SAVE := "user://v0942_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.autosave = false
	_identity()
	_five_pieces()
	_table()
	await _in_a_run()
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("v0.9.42 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	check(String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1) in ["0.9.42", "0.9.43", "0.9.44", "0.9.45", "0.9.46", "0.9.47", "0.9.48", "0.9.49", "0.9.50", "0.9.51", "0.9.52", "0.9.53", "0.9.54", "0.9.55", "0.9.56", "0.9.57", "0.9.58", "0.9.59", "0.9.60", "0.9.61", "0.9.62", "0.9.63", "0.9.64", "0.9.65", "0.9.66", "0.9.67", "0.9.68", "0.9.69", "0.9.70", "0.9.71", "0.9.72", "0.9.73", "0.9.74", "0.9.75", "0.9.76", "0.9.77", "0.9.78", "0.9.79", "0.9.80", "0.9.81", "0.9.82", "0.9.83", "0.9.84", "0.9.85", "0.9.86", "0.9.87", "0.9.88", "0.9.89", "0.9.90", "0.9.91", "0.9.92", "0.9.93", "0.9.94", "0.9.95", "0.9.96", "0.9.97", "0.9.98", "0.9.99"], "the build calls itself v0.9.42 or the one after")
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH in ["user://meatmaster_v0942_save.json", "user://meatmaster_v0943_save.json", "user://meatmaster_v0944_save.json", "user://meatmaster_v0945_save.json", "user://meatmaster_v0946_save.json", "user://meatmaster_v0947_save.json", "user://meatmaster_v0948_save.json", "user://meatmaster_v0949_save.json", "user://meatmaster_v0950_save.json", "user://meatmaster_v0951_save.json", "user://meatmaster_v0952_save.json", "user://meatmaster_v0953_save.json", "user://meatmaster_v0954_save.json", "user://meatmaster_v0955_save.json", "user://meatmaster_v0956_save.json", "user://meatmaster_v0957_save.json", "user://meatmaster_v0958_save.json", "user://meatmaster_v0959_save.json", "user://meatmaster_v0960_save.json", "user://meatmaster_v0961_save.json", "user://meatmaster_v0962_save.json", "user://meatmaster_v0963_save.json", "user://meatmaster_v0964_save.json", "user://meatmaster_v0965_save.json", "user://meatmaster_v0966_save.json", "user://meatmaster_v0967_save.json", "user://meatmaster_v0968_save.json", "user://meatmaster_v0969_save.json", "user://meatmaster_v0970_save.json", "user://meatmaster_v0971_save.json", "user://meatmaster_v0972_save.json", "user://meatmaster_v0973_save.json", "user://meatmaster_v0974_save.json", "user://meatmaster_v0975_save.json", "user://meatmaster_v0976_save.json", "user://meatmaster_v0977_save.json", "user://meatmaster_v0978_save.json", "user://meatmaster_v0979_save.json", "user://meatmaster_v0980_save.json", "user://meatmaster_v0981_save.json", "user://meatmaster_v0982_save.json", "user://meatmaster_v0983_save.json", "user://meatmaster_v0984_save.json", "user://meatmaster_v0985_save.json", "user://meatmaster_v0986_save.json", "user://meatmaster_v0987_save.json", "user://meatmaster_v0988_save.json", "user://meatmaster_v0989_save.json", "user://meatmaster_v0990_save.json", "user://meatmaster_v0991_save.json", "user://meatmaster_v0992_save.json", "user://meatmaster_v0993_save.json", "user://meatmaster_v0994_save.json", "user://meatmaster_v0995_save.json", "user://meatmaster_v0996_save.json", "user://meatmaster_v0997_save.json", "user://meatmaster_v0998_save.json", "user://meatmaster_v0999_save.json"], "this build keeps its own save folder and file")
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"], "the build before is offered first")
	check(Wiki._version() in ["v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"] and Wiki.markdown().contains("A five-piece bonus for every set"), "the guide is for this build and lists every set's five-piece bonus")


func _wear(base: String, tier := 0) -> Dictionary:
	var it: Dictionary = GameState.make_item(base, 4, [])
	if tier > 0:
		it["tier"] = tier
	GameState.stash.append(it)
	GameState.equipped[String(ItemDB.part_def(base)["slot"])] = it["uid"]
	return it


func _chance(sid: String, n: int) -> float:
	var G := GameState
	G.new_game()
	G.equipped = {}
	var pieces: Array = SetDB.SETS[sid]["pieces"]
	for i in n:
		_wear(String(pieces[i]), 5)
	var lo: Dictionary = G.compute_loadout()
	if Balance.FLARE_SETS.has(sid):
		return float(lo.get("flare", 0.0))
	return float((lo.get("t5fx", {}) as Dictionary).get(String(Balance.T5FX.get(sid, "")), 0.0))


func _five_pieces() -> void:
	check(SetDB.SETS.size() == 18, "eighteen sets (%d)" % SetDB.SETS.size())
	var none := []
	var off_at_four := []
	var over := []
	var no_words := []
	for sid in SetDB.SETS:
		var five := _chance(sid, 5)
		if five <= 0.0:
			none.append(sid)
		if five > 1.001:
			over.append(sid)
		if _chance(sid, 4) != 0.0:
			off_at_four.append(sid)
		var txt := SetDB.flare_text(sid)
		if not txt.begins_with("Five pieces: ") or not txt.contains("Each T5 piece of the five adds") or txt.contains("adds 0%"):
			no_words.append(sid)
	check(none.is_empty(), "every set's five T5 pieces turn its five-piece bonus on %s" % str(none))
	check(off_at_four.is_empty(), "four pieces: no five-piece bonus %s" % str(off_at_four))
	check(over.is_empty(), "no set's chance passes 100%% at five T5 pieces %s" % str(over))
	check(no_words.is_empty(), "every set's card says its five-piece bonus and its chance %s" % str(no_words))
	var bad_def := []
	for sid in Balance.T5FX:
		var kind := String(Balance.T5FX[sid])
		if not Balance.T5FX_DEF.has(kind) or not Balance.T5FX_NAMES.has(kind) or not Balance.T5FX_KIND_CHANCE.has(kind):
			bad_def.append(sid)
	check(bad_def.is_empty(), "every effect has a definition, a name and a chance %s" % str(bad_def))
	var kinds := {}
	for sid in ["freezer", "hot_plate", "nutcracker", "potluck", "test_kitchen", "oven_mitts", "whole_hog", "last_call"]:
		kinds[String(Balance.T5FX.get(sid, ""))] = true
	check(kinds.size() == 8 and not kinds.has(""), "the eight sets outside the styles each have an effect of their own")
	check(SetDB.fx_text("prime").contains("on elites and bosses") and SetDB.fx_text("hot").contains("At 50% heat or more") and SetDB.fx_text("round").contains("after the threat level rises"),
		"an effect's words come from its definition (whom it hits, when it rolls)")
	check(not Balance.T5FX_DEF["hot"].has("noheat") and Balance.T5FX_DEF["hot"].has("stun"), "Blowoff no longer cools the gun (the Furnace builds want the heat): it stuns")
	check(String(Balance.T5FX_DEF["low"].get("when", "")) == "", "Second Helping no longer waits for a half-empty tank (the Miser builds never ran one down)")


func _table() -> void:
	var R: Dictionary = ExoticTable.RULES
	check(R.size() == 49, "49 rules (%d)" % R.size())
	var texts := {}
	for id in R:
		texts[String(R[id]["text"])] = true
	check(texts.size() == 49, "no two exotics say the same thing")
	check(R["exo_rad_line_3"]["mechanics"].has("x_halflife") and not R["exo_rad_line_3"]["mechanics"].has("x_half"), "Half-Life is rebuilt: Rad Syrup burns longer and ages faster")
	check(float(R["exo_ion_chassis_3"]["mechanics"].get("rx_parallel", 0.0)) > 0.0, "Parallel Circuit supercharges Ion Gel volleys from reaction pops")
	check(R["exo_thermite_line_3"]["mechanics"].has("rx_smelt_fuel") and R["exo_thermite_line_3"]["mechanics"].has("rx_smelt_shred"), "Smelter refunds fuel and shreds armor on Thermite pair pops")
	check(String(R["exo_fryer_igniter_3"]["text"]).contains("The longer a mutant has been in the oil"), "Battered builds with time in the oil (it used to need a second fuel's stacks)")
	check(String(R["exo_fryer_filter_2"]["text"]).contains("from every fuel"), "Tenderise works for every fuel, Fryer Oil too")
	check(float(R["exo_lard_igniter_3"]["mechanics"]["x_bomb_share"]) <= 0.1, "Grease Bomb, the lab's strongest, is cut down")
	var no_x := []
	for id in R:
		var any := false
		for k in R[id]["mechanics"]:
			if String(k).begins_with("x_"):
				any = true
		if not any:
			no_x.append(id)
	check(no_x.is_empty(), "every exotic carries a rule %s" % str(no_x))


func _in_a_run() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	G.equipped = {}
	for base in ["nozzle_bloom_t4", "chassis_saddle_t4", "pump_booster_t4", "igniter_smoulder_t4", "filter_distiller_t4", "shroud_vent_t4"]:
		_wear(base)
	G.plots[0]["fuel"] = "fuel_rad"           # the first still makes Rad Syrup
	G.tanks = [{"fuel": "fuel_rad"}]
	G._fix_tanks()
	var plain_burn := float(G.compute_loadout()["tanks"][0]["burn"])
	_wear("exo_rad_line_3")
	G._fix_tanks()
	RunController.sim = false
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(1)
	run.set_process(false)                   # the test drives it by hand
	check(run.xr.any and run.xr.keys.has("x_halflife"), "the run carries the exotic's rule (Half-Life)")
	var burn := float(run.lo["tanks"][0]["burn"])
	check(burn > plain_burn * 1.5, "Half-Life: Rad Syrup burns longer (%.1f s, %.1f s without)" % [burn, plain_burn])
	var e := Enemy.new()
	e.setup("hulk", run.growth, 4.0, 1.0, false, EnemyDB.art_for("hulk"), run.jitter_rng)
	run.add_child(e)
	run.enemies.append(e)
	e.position = Vector2(600, 400)
	check(not run._fx_fits(e, "elite", 300.0, 500.0, false), "Prime Cut passes over a plain mutant")
	e.elite = true
	check(run._fx_fits(e, "elite", 300.0, 500.0, false), "Prime Cut fits an elite")
	e.pools["shield"] = 0.0
	e.pools["armor"] = 0.0
	check(not run._fx_fits(e, "seam", 300.0, 500.0, false), "Seam passes over a mutant with no shell")
	e.pools["armor"] = 10.0
	check(run._fx_fits(e, "seam", 300.0, 500.0, false), "Seam fits a mutant with armor up")
	e.slow = 0.0
	e.stun = 0.0
	check(not run._fx_fits(e, "cold", 300.0, 500.0, false), "Cold Snap passes over a mutant at full speed")
	e.slow = 0.3
	check(run._fx_fits(e, "cold", 300.0, 500.0, false), "Cold Snap fits a slowed mutant")
	check(run._fx_fits(e, "sear", 300.0, 500.0, false) and not run._fx_fits(e, "sear", 100.0, 500.0, false), "Sear fits the far end of the flame, not the near end")
	check(run._fx_fits(e, "close", 100.0, 500.0, false) and not run._fx_fits(e, "close", 400.0, 500.0, false), "Hot Handle fits what is close")
	var lc: float = e.local_clock(run.clock)
	check(not run._fx_fits(e, "plate", 300.0, 500.0, false), "Heaped Plate passes over a mutant with nothing on it")
	e.add_stacks(0, 1.0, Balance.T5FX_PLATE_STACKS, lc + 5.0, lc)
	check(run._fx_fits(e, "plate", 300.0, 500.0, false), "Heaped Plate fits a mutant already loaded")
	e.react_t = {}
	check(not run._fx_fits(e, "eureka", 300.0, 500.0, false), "Eureka passes over a mutant with no reaction on it")
	e.react_t["shock"] = run.clock
	check(run._fx_fits(e, "eureka", 300.0, 500.0, false), "Eureka fits a mutant a reaction just went off on")
	var th = run.player.thrower
	run.level_t = run.clock - 1.0
	check(run._fx_when("round", th, 0), "One More Round rolls just after the threat level rises")
	run.level_t = run.clock - Balance.T5FX_ROUND_WINDOW - 1.0
	check(not run._fx_when("round", th, 0), "...and not once the window has passed")
	th.heat = th.heat_cap * 0.8
	check(run._fx_when("hot", th, 0), "Blowoff rolls at 50% heat or more")
	th.heat = 0.0
	check(not run._fx_when("hot", th, 0) and run._fx_when("", th, 0), "...not on a cold gun; an effect with no condition always rolls")
	run.queue_free()
	await _frames(2)
	RunController.sim = false
