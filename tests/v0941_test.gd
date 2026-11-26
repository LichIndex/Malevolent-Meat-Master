extends Node
## v0.9.41 checks (the finished build and the 49 exotics): the build's identity; every exotic has a rule of its
## own and no flat bonus; a build wears one exotic (equipping, loading a save that wore two, the loadout's sums);
## a set's T5 effect is its five-piece bonus; affixes count for 86% of their roll; the Showroom's builds are five
## set pieces, a keystone and an exotic; an exotic's rule goes off in a run.
##   godot --headless --path . res://tests/v0941_test.tscn

const TEST_SAVE := "user://v0941_test_save.json"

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
	await _in_a_run()
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("v0.9.41 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	check(String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1) in ["0.9.41", "0.9.42", "0.9.43", "0.9.44", "0.9.45", "0.9.46", "0.9.47", "0.9.48", "0.9.49", "0.9.50", "0.9.51", "0.9.52", "0.9.53", "0.9.54", "0.9.55", "0.9.56", "0.9.57", "0.9.58", "0.9.59", "0.9.60", "0.9.61", "0.9.62", "0.9.63", "0.9.64", "0.9.65", "0.9.66", "0.9.67", "0.9.68", "0.9.69", "0.9.70", "0.9.71", "0.9.72", "0.9.73", "0.9.74", "0.9.75", "0.9.76", "0.9.77", "0.9.78", "0.9.79", "0.9.80", "0.9.81", "0.9.82", "0.9.83", "0.9.84", "0.9.85", "0.9.86", "0.9.87", "0.9.88", "0.9.89", "0.9.90", "0.9.91", "0.9.92", "0.9.93", "0.9.94", "0.9.95", "0.9.96", "0.9.97", "0.9.98", "0.9.99"], "the build calls itself v0.9.41 or a later one")
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH in ["user://meatmaster_v0941_save.json", "user://meatmaster_v0942_save.json", "user://meatmaster_v0943_save.json", "user://meatmaster_v0944_save.json", "user://meatmaster_v0945_save.json", "user://meatmaster_v0946_save.json", "user://meatmaster_v0947_save.json", "user://meatmaster_v0948_save.json", "user://meatmaster_v0949_save.json", "user://meatmaster_v0950_save.json", "user://meatmaster_v0951_save.json", "user://meatmaster_v0952_save.json", "user://meatmaster_v0953_save.json", "user://meatmaster_v0954_save.json", "user://meatmaster_v0955_save.json", "user://meatmaster_v0956_save.json", "user://meatmaster_v0957_save.json", "user://meatmaster_v0958_save.json", "user://meatmaster_v0959_save.json", "user://meatmaster_v0960_save.json", "user://meatmaster_v0961_save.json", "user://meatmaster_v0962_save.json", "user://meatmaster_v0963_save.json", "user://meatmaster_v0964_save.json", "user://meatmaster_v0965_save.json", "user://meatmaster_v0966_save.json", "user://meatmaster_v0967_save.json", "user://meatmaster_v0968_save.json", "user://meatmaster_v0969_save.json", "user://meatmaster_v0970_save.json", "user://meatmaster_v0971_save.json", "user://meatmaster_v0972_save.json", "user://meatmaster_v0973_save.json", "user://meatmaster_v0974_save.json", "user://meatmaster_v0975_save.json", "user://meatmaster_v0976_save.json", "user://meatmaster_v0977_save.json", "user://meatmaster_v0978_save.json", "user://meatmaster_v0979_save.json", "user://meatmaster_v0980_save.json", "user://meatmaster_v0981_save.json", "user://meatmaster_v0982_save.json", "user://meatmaster_v0983_save.json", "user://meatmaster_v0984_save.json", "user://meatmaster_v0985_save.json", "user://meatmaster_v0986_save.json", "user://meatmaster_v0987_save.json", "user://meatmaster_v0988_save.json", "user://meatmaster_v0989_save.json", "user://meatmaster_v0990_save.json", "user://meatmaster_v0991_save.json", "user://meatmaster_v0992_save.json", "user://meatmaster_v0993_save.json", "user://meatmaster_v0994_save.json", "user://meatmaster_v0995_save.json", "user://meatmaster_v0996_save.json", "user://meatmaster_v0997_save.json", "user://meatmaster_v0998_save.json", "user://meatmaster_v0999_save.json"], "this build keeps its own save folder and file")
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"], "the build before this one is offered first")
	check(Wiki._version() in ["v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"] and Wiki.markdown().contains("A build wears one exotic"), "the guide is for this build and says a build wears one exotic")


func _table() -> void:
	var ids: Array = ExoticDB.all_ids()
	check(ids.size() == 49 and ExoticTable.RULES.size() == 49, "49 exotics, 49 rules (%d, %d)" % [ids.size(), ExoticTable.RULES.size()])
	var bad := []
	var names := {}
	var texts := {}
	for id in ids:
		var ex: Dictionary = ExoticDB.get_exotic(id)
		var b: Dictionary = ex["bonus"]
		var rule := ExoticDB.rule_name(id)
		names[rule] = true
		texts[String(b["text"]).replace(String(FuelDB.FUELS[ex["fuel"]]["name"]), "F")] = true
		var has_x := false
		for k in b["mechanics"]:
			if String(k).begins_with("x_"):
				has_x = true
		if rule == "" or not String(b["text"]).begins_with(rule.to_upper() + ": ") or not (b["stats"] as Dictionary).is_empty() or not has_x \
				or int(ExoticDB.part(id).get("tier", 0)) != 5:
			bad.append(id)
	check(bad.is_empty(), "every exotic is a T5 part with a named rule, its own mechanic and no flat stats %s" % str(bad))
	check(names.size() == 49 and texts.size() == 49, "no two exotics share a rule or its words (%d names, %d texts)" % [names.size(), texts.size()])
	check(Balance.EXO_BONUS == 0.0, "the flat +100% every exotic gave its fuel is gone")
	check(Balance.EXOTIC_MAX == 1, "a build wears one exotic")


func _wear(base: String, tier := 0) -> Dictionary:
	var it: Dictionary = GameState.make_item(base, 4, [])
	if tier > 0:
		it["tier"] = tier
	GameState.stash.append(it)
	GameState.equipped[String(ItemDB.part_def(base)["slot"])] = it["uid"]
	return it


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
	# a save that wore three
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
	# the loadout counts one, even if two slip onto the gun
	G.equipped["nozzle"] = b["uid"]
	var lo: Dictionary = G.compute_loadout()
	var lines: Array = lo.get("exotic_lines", [])
	check(lines.size() <= 1, "the loadout takes one exotic's rule (%d)" % lines.size())
	var crafted_tier := ExoticDB.EXO_TIER
	check(crafted_tier == 5, "an exotic is crafted at T5")


func _five_pieces() -> void:
	var G := GameState
	for case in [["grease", 5, true], ["grease", 4, false], ["meltdown", 5, true], ["meltdown", 4, false]]:
		G.new_game()
		G.equipped = {}
		var pieces: Array = SetDB.SETS[case[0]]["pieces"]
		for i in int(case[1]):
			_wear(String(pieces[i]), 5)
		var lo: Dictionary = G.compute_loadout()
		var got := 0.0
		var want := 0.0
		if Balance.FLARE_SETS.has(case[0]):
			got = float(lo.get("flare", 0.0))
			want = 5.0 * Balance.FLARE_T5 * Balance.SET_FIVE_SCALE
		else:
			var kind := String(Balance.T5FX[case[0]])
			got = float((lo.get("t5fx", {}) as Dictionary).get(kind, 0.0))
			want = 5.0 * float(Balance.T5FX_KIND_CHANCE[kind]) * Balance.SET_FIVE_SCALE
		if bool(case[2]):
			check(is_equal_approx(got, want), "%s, five T5 pieces: its T5 effect is on, at what six pieces gave (%.2f)" % [case[0], got])
		else:
			check(got == 0.0, "%s, four T5 pieces: no T5 effect (%.2f)" % [case[0], got])
	check(BuildAds.SET_NEEDS == 5, "a finished build wears five pieces of its set")
	check(SetDB.flare_text("grease").begins_with("Five pieces:") and SetDB.flare_text("meltdown").begins_with("Five pieces:"), "the set card calls it the five-piece bonus")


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
	check(old_ok and BuildAds.RETIRED_ADS.size() >= 40, "an old save's orders for the builds that are gone find a new build (%d)" % BuildAds.RETIRED_ADS.size())
	# an order for one of the new builds: placed, planned, saved
	var G := GameState
	G.new_game()
	var first := String(ads[0]["id"])
	check(G.order_ad(first) and G.eightball_ad()["id"] == first, "ORDER IT works on a new build (%s)" % first)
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
	check(G.order_ad(some_old) and BuildAds.ids().has(String(G.eightball_ad()["id"])), "ordering an old build's id gets the new build that took its place")
	GameState.new_game()
	GameState.restock_showroom()
	check(GameState.showroom.size() == GameState.SHOWROOM_PER_ARCH * BuildAds.ARCH_ORDER.size(), "the Showroom stocks two of each style (%d)" % GameState.showroom.size())


func _in_a_run() -> void:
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
	run.set_process(false)                   # the test drives it by hand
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
