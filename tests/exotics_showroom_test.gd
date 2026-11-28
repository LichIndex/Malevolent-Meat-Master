extends Node
## Exotics, 5-piece set bonuses, affixes, and Showroom build checks:
## - All 49 exotics (T5, unique rule + tooltip, 1-exotic equip/save limit)
## - All 18 sets' 5-piece T5FX rules (on at 5 pieces, off at 4, <=100%, conditions & target filters)
## - Affix 86% scaling, 36 Showroom ads, 8-Ball ad planning, and retired ad remapping
## - Live run verification of exotic rules (`x_bomb`, `x_halflife`) and `_fx_fits` / `_fx_when`
##   godot --headless --path . res://tests/exotics_showroom_test.tscn

const TEST_SAVE := "user://exotics_showroom_test_save.json"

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
	_table()
	_one_exotic()
	_five_pieces()
	_affixes()
	_showroom()
	await _in_a_run_bomb()
	await _in_a_run_t5fx()
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("exotics_showroom_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var ver := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1)
	check(Wiki._version() == "v" + ver and Wiki.markdown().contains("A build wears one exotic") and Wiki.markdown().contains("A five-piece bonus for every set"),
		"the guide matches this build and documents the one-exotic rule and 18 five-piece set bonuses")


func _wear(base: String, tier := 0) -> Dictionary:
	var it: Dictionary = GameState.make_item(base, 4, [])
	if tier > 0:
		it["tier"] = tier
	GameState.stash.append(it)
	GameState.equipped[String(ItemDB.part_def(base)["slot"])] = it["uid"]
	return it


func _table() -> void:
	var ids: Array = ExoticDB.all_ids()
	var R: Dictionary = ExoticTable.RULES
	check(ids.size() == 49 and R.size() == 49, "49 exotics, 49 rules (%d, %d)" % [ids.size(), R.size()])
	var bad := []
	var names := {}
	var texts := {}
	var raw_texts := {}
	for id in ids:
		var ex: Dictionary = ExoticDB.get_exotic(id)
		var b: Dictionary = ex["bonus"]
		var rule := ExoticDB.rule_name(id)
		names[rule] = true
		texts[String(b["text"]).replace(String(FuelDB.FUELS[ex["fuel"]]["name"]), "F")] = true
		raw_texts[String(R[id]["text"])] = true
		var has_x := false
		for k in b["mechanics"]:
			if String(k).begins_with("x_"):
				has_x = true
		if rule == "" or not String(b["text"]).begins_with(rule.to_upper() + ": ") or not (b["stats"] as Dictionary).is_empty() or not has_x \
				or int(ExoticDB.part(id).get("tier", 0)) != 5:
			bad.append(id)
	check(bad.is_empty(), "every exotic is a T5 part with a named rule, its own mechanic and no flat stats %s" % str(bad))
	check(names.size() == 49 and texts.size() == 49 and raw_texts.size() == 49, "no two exotics share a rule or its words (%d names, %d texts)" % [names.size(), texts.size()])
	check(Balance.EXOTIC_MAX == 1, "a build wears one exotic")
	check(R["exo_rad_line_3"]["mechanics"].has("x_halflife") and not R["exo_rad_line_3"]["mechanics"].has("x_half"), "Half-Life: Rad Syrup burns longer and ages faster")
	check(float(R["exo_ion_chassis_3"]["mechanics"].get("rx_parallel", 0.0)) > 0.0, "Parallel Circuit supercharges Ion Gel pairs and opens shields")
	check(R["exo_thermite_line_3"]["mechanics"].has("rx_smelt_fuel") and R["exo_thermite_line_3"]["mechanics"].has("rx_smelt_shred"), "Smelter refunds fuel and shreds armor on Thermite pair pops")
	check(String(R["exo_fryer_igniter_3"]["text"]).contains("The longer a mutant has been in the oil"), "Battered builds with time in the oil")
	check(String(R["exo_fryer_filter_2"]["text"]).contains("from every fuel"), "Tenderise opens shields and armor for every fuel")
	check(float(R["exo_lard_igniter_3"]["mechanics"]["x_bomb_share"]) <= 0.1, "Grease Bomb share stays bounded")


func _one_exotic() -> void:
	var G := GameState
	G.new_game()
	var a: Dictionary = G.make_item("exo_napalm_igniter_3", 4, [])
	var b: Dictionary = G.make_item("exo_lard_nozzle_3", 4, [])
	var c: Dictionary = G.make_item("exo_ion_filter_2", 4, [])
	for it in [a, b, c]:
		G.stash.append(it)
	G.equip(a["uid"])
	G.equip(b["uid"])
	check(int(G.equipped.get("nozzle", 0)) == int(b["uid"]) and not G.equipped.has("igniter"), "putting a second exotic on takes the first off: the new one stays")
	check(G.stash.has(a), "the one taken off is still in the stash")
	G.equipped["igniter"] = a["uid"]
	G.equipped["filter"] = c["uid"]
	a["tier"] = 4
	G.autosave = true
	G.slot_live = true
	G.save_game()
	G.load_game()
	G.autosave = false
	a = G.find_item(int(a["uid"]))
	b = G.find_item(int(b["uid"]))
	var worn := 0
	for slot in ItemDB.SLOTS:
		if G.is_exotic(G.find_item(int(G.equipped.get(slot, 0)))):
			worn += 1
	check(worn == 1 and G.is_exotic(G.find_item(int(G.equipped.get("igniter", 0)))), "a save that wore three exotics loads wearing one: the igniter's (%d)" % worn)
	var told := false
	for n in G.load_notes:
		if String(n).contains("one exotic now"):
			told = true
	check(told, "and the load says so")
	var t5 := true
	for it in G.stash:
		if G.is_exotic(it) and G.item_tier(it) != 5:
			t5 = false
	check(t5, "an old save's exotics are T5 parts now")
	G.equipped["nozzle"] = b["uid"]
	var lo: Dictionary = G.compute_loadout()
	var lines: Array = lo.get("exotic_lines", [])
	check(lines.size() <= 1, "the loadout takes one exotic's rule (%d)" % lines.size())
	check(ExoticDB.EXO_TIER == 5, "an exotic is crafted at T5")


func _chance(sid: String, n: int) -> float:
	var G := GameState
	G.new_game()
	G.equipped = {}
	var pieces: Array = SetDB.SETS[sid]["pieces"]
	for i in n:
		_wear(String(pieces[i]), 5)
	var lo: Dictionary = G.compute_loadout()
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
	check(kinds.size() == 8 and not kinds.has(""), "the eight sets outside the original ten each have an effect of their own")
	check(SetDB.fx_text("prime").contains("on elites and bosses") and SetDB.fx_text("hot").contains("At 50% heat or more") and SetDB.fx_text("round").contains("after the threat level rises"),
		"an effect's words come from its definition (whom it hits, when it rolls)")
	check(not Balance.T5FX_DEF["hot"].has("noheat") and Balance.T5FX_DEF["hot"].has("stun"), "Blowoff stuns without cooling the gun")
	check(String(Balance.T5FX_DEF["low"].get("when", "")) == "", "Second Helping rolls without waiting for a half-empty tank")
	check(BuildAds.SET_NEEDS == 5, "a finished build wears five pieces of its set")


func _affixes() -> void:
	var G := GameState
	G.new_game()
	G.equipped = {}
	var it: Dictionary = G.make_item("line_gusher_t4", 4, [{"id": "potent", "value": 0.2}])
	G.stash.append(it)
	G.equipped["line"] = it["uid"]
	check(is_equal_approx(Balance.AFFIX_SCALE, 0.86), "affixes count for 86% of their roll")
	it["affixes"] = [{"id": "potent", "value": 0.2}]
	check(G.affix_text(it["affixes"][0]).contains("17"), "and its card says 17%% (%s)" % G.affix_text(it["affixes"][0]))


func _showroom() -> void:
	var ads: Array = BuildAds.all()
	var per_set := {}
	var per_fuel := {}
	var bad := []
	var ids := {}
	for ad in ads:
		ids[ad["id"]] = true
		per_set[ad["set"]] = int(per_set.get(ad["set"], 0)) + 1
		per_fuel[ad["fuels"][0]] = int(per_fuel.get(ad["fuels"][0], 0)) + 1
		var up := BuildAds.upgrade(ad)
		var ok: bool = SetDB.SETS.has(ad["set"]) and not up.is_empty() and String(up["fuel"]) == String(ad["fuels"][0]) \
				and String(up["slot"]) != BuildAds.key_slot(ad) and BuildAds.set_need(ad, String(ad["set"])) == 5 \
				and float(ad["lab5"]) >= float(ad["lab"]) - 1.5 and BuildAds.ARCH_ORDER.has(ad["arch"]) and (ad["how"] as Array).size() == 5
		for slot in ItemDB.SLOTS:
			if not ItemDB.ARCHETYPES.has(String(ad["lanes"].get(slot, ""))) or String(ItemDB.ARCHETYPES[ad["lanes"][slot]]["slot"]) != slot:
				ok = false
		if BuildAds.key_id(ad) != "" and not ItemDB.KEYSTONES.has(BuildAds.key_id(ad)):
			ok = false
		if not ok:
			bad.append(ad["id"])
	check(ads.size() == 36 and ids.size() == 36, "36 builds in the Showroom (%d)" % ads.size())
	check(bad.is_empty(), "each is five set pieces, a keystone and its first fuel's exotic in another slot %s" % str(bad))
	var two := true
	for sid in SetDB.SETS:
		if int(per_set.get(sid, 0)) != 2:
			two = false
	check(two, "two builds for every set")
	var every := true
	for fid in ExoticDB.FACTION_OF:
		if int(per_fuel.get(fid, 0)) < 3:
			every = false
	check(every, "every fuel leads at least three builds %s" % str(per_fuel))
	var old_ok := true
	for old in BuildAds.RETIRED_ADS:
		if BuildAds.get_ad(old).is_empty():
			old_ok = false
	check(old_ok and BuildAds.RETIRED_ADS.size() >= 40, "retired Showroom ad ids remap to current builds (%d)" % BuildAds.RETIRED_ADS.size())
	var G := GameState
	G.new_game()
	var first := String(ads[0]["id"])
	check(G.order_ad(first) and G.eightball_ad()["id"] == first, "ORDER IT works on a Showroom build (%s)" % first)
	var plan: Array = G.ad_plan(ads[0])
	check(not plan.is_empty(), "and the 8-Ball has a plan for it")
	var ck := BuildAds.check(ads[0])
	check(int(ck["set"]["need"]) == 5 and (ck["lines"] as Array).size() == 7, "its parts list wants five set pieces")
	G.autosave = true
	G.slot_live = true
	G.save_game()
	G.load_game()
	G.autosave = false
	check(G.eightball_ad().get("id", "") == first, "the order saves and loads")
	var some_old := String(BuildAds.RETIRED_ADS.keys()[0])
	G.new_game()
	check(G.order_ad(some_old) and BuildAds.ids().has(String(G.eightball_ad()["id"])), "ordering a retired build id selects its replacement")
	GameState.new_game()
	GameState.restock_showroom()
	check(GameState.showroom.size() == GameState.SHOWROOM_PER_ARCH * BuildAds.ARCH_ORDER.size(), "the Showroom stocks two of each style (%d)" % GameState.showroom.size())


func _in_a_run_bomb() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	G.equipped = {}
	for base in ["line_gusher_t4", "nozzle_bloom_t4", "chassis_saddle_t4", "pump_booster_t4", "filter_distiller_t4", "shroud_vent_t4"]:
		_wear(base)
	_wear("exo_lard_igniter_3")
	G.tanks = [{"fuel": "fuel_lard"}]
	G._fix_tanks()
	RunController.sim = false
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(1)
	run.set_process(false)
	check(run.xr.any and run.xr.keys.has("x_bomb"), "the run carries the exotic's rule (Grease Bomb)")
	var e := Enemy.new()
	e.setup("hulk", run.growth, 4.0, 1.0, false, EnemyDB.art_for("hulk"), run.jitter_rng)
	run.add_child(e)
	run.enemies.append(e)
	var near := Enemy.new()
	near.setup("shambler", run.growth, 4.0, 1.0, false, EnemyDB.art_for("shambler"), run.jitter_rng)
	run.add_child(near)
	run.enemies.append(near)
	e.position = Vector2(600, 400)
	near.position = Vector2(640, 400)
	var lc: float = e.local_clock(run.clock)
	e.add_stacks(0, 1.0, 20, lc + 5.0, lc)
	e.dead = true
	run._kill(e)
	check(int(run.xr.counts.get("bomb", 0)) == 1 and near.stack_count() > 0, "a mutant that dies with Lard on it bursts onto its neighbour (%d stacks)" % near.stack_count())
	run.queue_free()
	await _frames(2)
	RunController.sim = false


func _in_a_run_t5fx() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	G.equipped = {}
	for base in ["nozzle_bloom_t4", "chassis_saddle_t4", "pump_booster_t4", "igniter_smoulder_t4", "filter_distiller_t4", "shroud_vent_t4"]:
		_wear(base)
	G.plots[0]["fuel"] = "fuel_rad"
	G.tanks = [{"fuel": "fuel_rad"}]
	G._fix_tanks()
	var plain_burn := float(G.compute_loadout()["tanks"][0]["burn"])
	_wear("exo_rad_line_3")
	G._fix_tanks()
	RunController.sim = false
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(1)
	run.set_process(false)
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
