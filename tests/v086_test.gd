extends Node
## v0.8.6 checks: the build's identity; the performance pass (no system font lookups, the stash
## sorted on keys worked out once, part rows told apart by a hash, the stash read once for many ad
## checks and kept under the planning memo, the hands' changes marked so open tabs rebuild at most
## every few seconds for them and at once for a click); and the 8-Ball's fixes (a full Shed is built
## up for a materials goal, a threat goal calls the truck at its target when the kit holds it and
## otherwise waits for power).
##   godot --headless --path . res://tests/v086_test.tscn

const TEST_SAVE := "user://v086_test_save.json"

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
	var keep_setting := Settings.save_slot
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	_identity()
	_font()
	_sort()
	_rows()
	_ads()
	_bg_marks()
	await _kit_throttle()
	_shed()
	_threat()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.8.5")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v085_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.8.5 save is offered, slot by slot")
	check(Wiki._version() in ["v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _font() -> void:
	var f := Art.font()
	check(f is FontFile and not (f as FontFile).allow_system_fallback, "the game font never asks the system for a glyph (an ellipsis cost ~1 ms a label)")
	var ok := true
	for fb in f.fallbacks:
		if fb is FontFile and (fb as FontFile).allow_system_fallback:
			ok = false
	check(ok, "nor do its fallbacks")


func _sort() -> void:
	var G := GameState
	G.new_game()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 80:
		G.stash.append(G.random_salvage(rng.randf_range(2.0, 22.0)))
	var tab = load("res://scripts/ui/loadout_tab.gd")
	var fast: Array = tab.sorted_stash(G.stash)
	var ok := fast.size() == G.stash.size()
	var lt = tab.new()
	for i in range(1, fast.size()):
		if lt._sort_items(fast[i], fast[i - 1]):      # nothing after a part should sort before it
			ok = false
	lt.free()
	check(ok, "the stash sorted on keys worked out once keeps the old order (slot, tier, quality, lane value)")


func _rows() -> void:
	var G := GameState
	var it: Dictionary = G.stash[0]
	var a := RowCache.sig(it, false)
	check(a == RowCache.sig(it.duplicate(true), false), "a part's row signature is the same for the same part")
	var it2 := it.duplicate(true)
	it2["quality"] = int(it2["quality"]) + 1
	check(a != RowCache.sig(it2, false) and a != RowCache.sig(it, true), "and changes when the part or its selection does")


func _ads() -> void:
	var G := GameState
	var sum := BuildAds.stash_summary()
	var ok := true
	for id in BuildAds.ids():
		var ad := BuildAds.get_ad(id)
		if JSON.stringify(BuildAds.check(ad)) != JSON.stringify(BuildAds.check(ad, sum)):
			ok = false
	check(ok, "an ad checked against a summary read once matches one that reads the stash itself (every ad)")
	G.memo_begin()
	var s1 := G.ad_summary()
	var s2 := G.ad_summary()
	check(is_same(s1, s2), "under the planning memo the stash summary is read once")
	G.stash.append(G.random_salvage(10.0))
	check(not is_same(s1, G.ad_summary()), "and read again when the stash grows")
	G.memo_end()
	check(not is_same(G.ad_summary(), G.ad_summary()), "outside a memo it's read each time")


func _bg_marks() -> void:
	var G := GameState
	G.cash = 1000
	G.buy_upgrade("shed") if G.can_afford(G.upgrade_cost("shed")) else G._commit()
	check(not G.last_change_bg, "a click's change is not the hands' work")
	G._bg += 1
	G._commit()
	G._bg -= 1
	check(G.last_change_bg, "a change made during GameState's tick is the hands' work")
	G._commit()
	check(not G.last_change_bg, "and the next click's isn't")


func _kit_throttle() -> void:
	var kit := PanelKit.new()
	add_child(kit)
	var n := [0]
	var cb := func(): n[0] += 1
	GameState.last_change_bg = false
	kit.request_change(cb)
	await _frames(2)
	check(n[0] == 1, "a click's change rebuilds an open panel at once")
	GameState.last_change_bg = true
	kit.request_change(cb)
	await _frames(3)
	check(n[0] == 1, "the hands' change right after waits (at most one rebuild every %d s)" % int(PanelKit.BG_GAP))
	GameState.last_change_bg = false
	kit.request_change(cb)
	await _frames(2)
	check(n[0] == 2, "a click in between still rebuilds at once")
	GameState.last_change_bg = true
	kit._last_ms = -100000
	kit._soft_waiting = false
	kit.request_change(cb)
	await _frames(2)
	check(n[0] == 3, "the hands' change after a quiet spell rebuilds at once")
	kit.queue_free()
	GameState.last_change_bg = false


func _shed() -> void:
	var G := GameState
	G.new_game()
	G.cash = 5000000
	G.hire_eightball()
	G.mats = {"scrap": float(G.mat_cap()), "bits": float(G.mat_cap()), "chem": float(G.mat_cap())}
	G.shards = 5000
	var g := {"kind": "mats", "mat": "bits", "amount": 999999}
	var p := G.goal_plan(g)
	check(String(p.get("act", "")) == "shed", "a materials goal past a full Shed builds the Shed up")
	var lvl := int(G.upgrades["shed"])
	check(G._goal_act(p) != "" and int(G.upgrades["shed"]) == lvl + 1, "and the 8-Ball buys it")
	G.upgrades["shed"] = G.upgrade_max("shed")
	G.mats["bits"] = float(G.mat_cap())
	check(G.goal_done(g) and G.goal_plan(g).get("done", false), "with the biggest Shed full, the goal is as done as it can be")
	G.upgrades["shed"] = 0
	G.mats["bits"] = float(G.mat_cap())
	G.cash = 0
	var sp := G.goal_plan(g)
	check(String(sp.get("why", "")).contains("bigger Shed") and sp.has("dest"), "can't afford it: it farms the Sprinkles for it (v0.9.16; it waited before)")


func _threat() -> void:
	var G := GameState
	G.new_game()
	G.cash = 2000000
	for b in ["line_gusher_t4", "nozzle_fan_t4", "chassis_carousel_t4", "pump_booster_t4", "igniter_smoulder_t4", "filter_distiller_t4", "shroud_insulated_t4"]:
		var it := G.make_item(b, 4, [], "spread")
		G.stash.append(it)
		G.equip(it["uid"])
	G.hire_eightball()
	var hold := int(floor(G.hold_for_power(G.kit_power(G.compute_loadout()), "outskirts", true)))
	G.best_threat_at["outskirts"] = maxi(1, hold - 3)
	G.stats["best_threat"] = maxi(1, hold - 3)
	var g := {"kind": "threat", "threat": hold + 10, "dest": "outskirts"}
	var p := G.goal_plan(g)
	check(p.has("dest") and String(p["start"]) == "push", "a threat goal under what the kit holds: push (kit holds %d, best %d)" % [hold, hold - 3])
	check(int(G._goal_truck(p, "outskirts")) == hold + 10, "v0.9.73: with the boss and crowd calls on, the goal's own target is where the truck comes")
	G.remote_call["crowd"] = false
	check(int(G._goal_truck(p, "outskirts")) == hold, "with one of them off, it calls the truck at what the kit holds when the target is past it")
	check(int(G._goal_truck(G.goal_plan({"kind": "threat", "threat": hold - 1, "dest": "outskirts"}), "outskirts")) == hold - 1, "or at the target when that's nearer")
	G.add_goal(g)
	G.set_eightball(true)
	G.remote_truck = -1.0
	G.eightball_start()
	check(G.run_truck_at("outskirts") >= float(hold) - 0.01 and G.run_truck_at("outskirts") > G.remote_auto_threat("outskirts"), "an 8-Ball run for it calls the truck past AUTO's margin (%.1f, AUTO %.1f)" % [G.run_truck_at("outskirts"), G.remote_auto_threat("outskirts")])
	G._eb_run = false
	G._eb_truck = -1.0
	check(is_equal_approx(G.run_truck_at("outskirts"), G.remote_auto_threat("outskirts")), "your own runs keep AUTO")
	G.remote_call["crowd"] = true
	G.shog_learn(G.compute_loadout(), 100.0, true)
	check(is_equal_approx(G.run_truck_at("outskirts"), 0.0), "v0.9.73: with both calls on and a build that has beaten a boss, AUTO has no threat of its own")
	G.shog_mem = {}
	G.best_threat_at["outskirts"] = hold
	G.stats["best_threat"] = hold
	# v0.9.90: a push the sheet doubts is flown until DRY_RUNS in a row have not passed your best; then it waits
	var doubted: Dictionary = G.goal_plan(g)
	check(doubted.has("dest") and String(doubted.get("start", "")) == "push", "past what the sheet says the kit holds, the push is still flown (v0.9.90)")
	for i in G.DRY_RUNS:
		G._boss_run_done(String(doubted.get("dest", "outskirts")), false, "dry_push")
	G._rev += 1
	check(String(G.goal_plan(g).get("blocked", "")).contains("pushes in a row"), "after %d that did not pass it, it waits, saying what kit it waits for" % G.DRY_RUNS)
	G.remote_truck = float(hold + 5)
	check(G.goal_plan(g).has("dest"), "with your own truck threat set, it goes anyway")
	G.remote_truck = -1.0
