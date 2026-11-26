extends Node
## v0.7.5 checks: the build's identity; LIVE ULTRA (the setting and its default, every layer
## built in a real run, embers, the step down to LIVE HIGH and the fire demo's display checks
## by the suite); the result screen (salvage as a count, no part names, the lines capped so
## the buttons stay on screen, Enter/Space/E leave after a moment); the chef cat (hiring, the
## best brew it can make, brewing only while raw meat outruns the sauce, saucing best fit
## first, offline catch-up, its exact cut of sales, saving and loading, older and broken
## saves, the CHEF tab, letting it go); and the guide.
##   godot --headless --path . res://tests/v075_test.tscn

const TEST_SAVE := "user://v075_test_save.json"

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
	GameState.new_game()
	_identity()
	_fire_setting()
	await _ultra_run()
	_embers()
	await _result_screen()
	_chef_basics()
	_chef_brews()
	_chef_offline()
	_chef_cut()
	_chef_save()
	await _chef_ui()
	_guide()
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()) or f.begins_with("v075_old"):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _key(k: Key, pressed := true) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _press(k: Key) -> void:
	_key(k, true)
	await _frames(2)
	_key(k, false)
	await _frames(1)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	# (v0.7.6 runs these checks too: whichever build this is keeps its own folder and file)
	check(dir in ["MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


# ----------------------------------------------------------------------- LIVE ULTRA
func _fire_setting() -> void:
	var fresh = load("res://scripts/autoload/settings.gd").new()
	check(int(fresh.fire_quality) == 3, "LIVE ULTRA is the default fire setting")
	fresh.free()
	check(SettingsPanel.FIRE_CHOICES == ["CLASSIC", "LIVE LOW", "LIVE HIGH", "LIVE ULTRA"], "Settings offers LIVE ULTRA")
	var src := FileAccess.get_file_as_string("res://scripts/autoload/settings.gd")
	check(src.contains('"fire_quality", fire_quality)), 0, 3)'), "a saved setting can be LIVE ULTRA")


func _ultra_run() -> void:
	var G := GameState
	var before := Settings.fire_quality
	Settings.fire_quality = 3
	FireSim.auto_quality = false
	G.new_game()
	G.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	var fs := run.fire_sim
	check(fs != null and fs.quality == 3 and fs.ultra and fs.cell_px == 2.0, "a run on LIVE ULTRA builds the fire sim at the LIVE HIGH grid, plus ULTRA")
	check(fs._fuel_vp != null and fs._light_vp != null and fs._glow_vp != null and fs._scorch_vp != null and fs.embers != null and fs._haze != null and fs._haze_copy != null,
		"with every layer: fuel vapour, light, glow, scorch, embers, haze")
	check(fs._scorch_view.get_parent() == run and fs._scorch_view.get_index() < run.decals.get_index(), "the scorch is drawn on the ground, under the mutants")
	var kids := fs.get_children()
	check(kids.find(fs._light_mul) < kids.find(fs._render) and kids.find(fs._light_add) < kids.find(fs._render) and kids.find(fs.embers) > kids.find(fs._render)
		and kids.find(fs._haze) > kids.find(fs.embers), "light under the flame, embers over it, the haze last")
	var ft := run.player.thrower
	for i in 40:
		ft.heat = 0.0
		ft.fuel[0] = float(ft.tanks[0]["capacity"])
		ft.bot_trigger = 1
		await get_tree().process_frame
	check(fs.embers.count > 0, "firing throws embers (%d)" % fs.embers.count)
	check(float(fs._dye.get_shader_parameter("combust")) == 1.0 and float(fs._render_mat.get_shader_parameter("detail")) == 1.0, "the sim burns fuel vapour and draws the fine flame")
	fs.step_down()
	await _frames(2)
	check(fs.quality == 2 and not fs.ultra and fs._fuel == null and Settings.fire_quality == 2 and not is_instance_valid(fs._scorch_view),
		"a machine that can't keep up steps down to LIVE HIGH (layers gone, setting remembered)")
	for i in 10:
		ft.bot_trigger = 1
		await get_tree().process_frame
	check(float(fs._dye.get_shader_parameter("combust")) == 0.0, "and LIVE HIGH fires as before")
	ft.bot_trigger = 0
	run.abandon()
	await _frames(2)
	run.queue_free()
	await _frames(2)
	Settings.set_value("fire_quality", before)
	FireSim.auto_quality = true


func _embers() -> void:
	var em := FireEmbers.new()
	add_child(em)
	em.emit(Vector2(100, 100), Vector2(0, -50), 1.0, 2.0, -30.0, Color.WHITE, Color.RED)
	em.emit(Vector2(100, 100), Vector2(300, 0), 0.2, 1.0, 200.0, Color.WHITE, Color.RED, true)
	check(em.count == 2, "embers: emitted")
	em._process(0.05)
	check(em._p[0].y < 100.0 or em._p[1].y < 100.0, "embers rise")
	for i in 4:
		em._process(0.05)                # (each step is at most 1/20 s)
	check(em.count == 1, "a spark burns out first")
	for i in 30:
		em._process(0.05)
	check(em.count == 0, "and so does the ember")
	for i in FireEmbers.MAX + 50:
		em.emit(Vector2.ZERO, Vector2.ZERO, 1.0, 1.0, 0.0, Color.WHITE, Color.WHITE)
	check(em.count == FireEmbers.MAX, "never more than %d at once" % FireEmbers.MAX)
	em.queue_free()


# ----------------------------------------------------------------------- the result screen
func _result_screen() -> void:
	var G := GameState
	G.new_game()
	G.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	for t in RecipeDB.MUTANT_ORDER:              # (v0.9.89: a run brings named materials; it brought 30 parts here)
		run.named[RecipeDB.mutant_id(t)] = 12
	run.named[RecipeDB.place_id("outskirts")] = 7
	run.kills = 300
	var left := [0]
	RunController.leave_hook = func(): left[0] += 1
	run._finish(true)
	await _frames(4)
	var hud := run.hud
	var body := hud._result_body.get_parsed_text()
	check(not body.contains("SALVAGE") and body.contains("MATERIALS") and body.contains("7 %s" % RecipeDB.mat_name(RecipeDB.place_id("outskirts")).to_upper()), "the haul's named materials are on one MATERIALS line, and there is no SALVAGE line")
	await _frames(3)
	check(hud._result_scroll.custom_minimum_size.y <= RunHUD.RESULT_MAX_H and hud._result_scroll.custom_minimum_size.y > 50.0, "the result lines are capped (%d px), so the buttons stay on screen" % int(hud._result_scroll.custom_minimum_size.y))
	var back := hud.find_child("BackButton", true, false) as Button
	check(back != null and back.text.contains("[ENTER]"), "the leave button names its key")
	hud._result_t = 0.0
	await _press(KEY_ENTER)
	check(left[0] == 0, "a key held over from the fight doesn't skip it")
	hud._result_t = 1.0
	await _press(KEY_ENTER)
	check(left[0] == 1, "Enter leaves the result screen")
	await _press(KEY_SPACE)
	check(left[0] == 2, "so does Space")
	await _press(KEY_E)
	check(left[0] == 3, "and E")
	RunController.leave_hook = Callable()
	run.queue_free()
	await _frames(2)


# ----------------------------------------------------------------------- the chef cat
func _fresh_kitchen() -> void:
	var G := GameState
	G.time_offset = 0.0
	G.new_game()
	G.parked = "rust_flats"
	G.raw_meat = [{"cut": "ribs", "qty": 150, "value": 10.0, "fresh": 1.0}]
	G.sauces = []
	G.pots = []
	G.ingredients = {"rad_pepper": 5, "rust_salt": 5, "bone_marrow": 5, "glow_honey": 2}


func _chef_basics() -> void:
	var G := GameState
	_fresh_kitchen()
	check(G.chef.is_empty() and is_equal_approx(Balance.CHEF_CUT, 0.06), "no chef in a new game; its cut is 6%")
	var cash0 := G.cash
	var c := G.hire_chef()
	check(not c.is_empty() and String(c["name"]) != "" and WorldDB.CATS.has(c["coat"]) and G.cash == cash0, "hiring a chef cat costs nothing up front (Chef %s, a %s cat)" % [c["name"], c["coat"]])
	check(G.pots.size() == 1 and int(G.chef["brews"]) == 1, "it gets a pot going at once")
	var again := G.hire_chef()
	check(again == G.chef, "(only one chef)")
	G.let_chef_go()
	check(G.chef.is_empty(), "you can let it go")


func _chef_brews() -> void:
	var G := GameState
	_fresh_kitchen()
	var b := G.chef_best_brew("rust")
	# brute force over every recipe and every mix, dials included, to be sure it's the best
	var best := 0.0
	for r in G.recipes:
		for combo in G._ing_combos(["rad_pepper", "rust_salt", "bone_marrow", "glow_honey"], int(WorldDB.RECIPES[r]["slots"])):
			for d0 in range(-G.dial_range(0), G.dial_range(0) + 1):
				for d1 in range(-G.dial_range(1), G.dial_range(1) + 1):
					for d2 in range(-G.dial_range(2), G.dial_range(2) + 1):
						best = maxf(best, Market.fit(G.recipe_taste(r, combo, [d0, d1, d2]), "rust", G.now()) * float(WorldDB.RECIPES[r].get("value", 1.0)))
	check(not b.is_empty() and float(b["fit"]) * float(WorldDB.RECIPES[b["recipe"]].get("value", 1.0)) >= best - 0.001,
		"its brew for the Rust Barons is the best there is (%s %s, x%.2f)" % [b["recipe"], str(b["ings"]), float(b["fit"])])
	var combos := G._ing_combos(["glow_honey"], 3)
	check(combos.all(func(cb): return cb.count("glow_honey") <= 2), "it never plans on more of an ingredient than you have")
	G.ingredients = {}
	var plain := G.chef_best_brew("rust")
	check(not plain.is_empty() and plain["ings"].all(func(x): return x == ""), "with no ingredients it still brews (empty slots)")
	var neutral := G.chef_best_brew("")
	check(is_equal_approx(float(neutral["fit"]), Balance.NEUTRAL_FIT), "for the neutral market any sauce fits the same (x%.2f)" % Balance.NEUTRAL_FIT)
	_fresh_kitchen()
	G.hire_chef()
	var pots := G.pots.size()
	G.raw_meat = []
	G._chef_work(G.now())
	check(G.pots.size() == pots, "it doesn't brew without raw meat to sauce")
	G.raw_meat = [{"cut": "ribs", "qty": 30, "value": 10.0, "fresh": 1.0}]
	G.sauces = [{"recipe": "basic_rub", "taste": [0.0, 4.0, 0.0], "portions": 60, "value_mult": 1.0},
		{"recipe": "basic_rub", "taste": [4.0, 0.0, 3.0], "portions": 60, "value_mult": 1.0}]
	var raw_before := G.raw_count()
	G._chef_work(G.now())
	check(G.raw_count() == 0 and G.sauced_count() >= raw_before and G.sauced_meat.all(func(l): return l["taste"] == [4.0, 0.0, 3.0]),
		"it sauces raw meat with the sauce that fits the buyer best")
	check(G.pots.size() == pots, "and brews no more while the sauce on hand covers the meat")
	G.let_chef_go()


func _chef_offline() -> void:
	var G := GameState
	_fresh_kitchen()
	G.hire_chef()
	G.time_offset += 3600.0
	G.advance_time()
	check(G.raw_count() == 0 and int(G.chef["sauced"]) == 150 and int(G.chef["brews"]) >= 3, "an hour away: every raw cut sauced (%d brews)" % int(G.chef["brews"]))
	check(G.ingredients.values().all(func(n): return int(n) >= 0), "(no ingredient ever goes below zero)")
	G.time_offset = 0.0
	G.let_chef_go()


func _chef_cut() -> void:
	var G := GameState
	_fresh_kitchen()
	G.cooked_meat = [{"cut": "ribs", "qty": 200, "value": 10.0, "fresh": 1.0, "taste": [4, 1, 3], "value_mult": 1.0}]
	var c0 := G.cash
	var got := 0.0
	for i in 100:
		got += G._sell_one(G.now())
	check(absf(float(G.cash - c0) - got) < 1.0, "without a chef you keep every sale")     # (v0.9.10: kept exact, to the Sprinkle)
	G.hire_chef()
	var c1 := G.cash
	var gross2 := 0.0
	for i in 100:
		var p := G._sell_one(G.now())
		gross2 += p
	var paid := int(G.chef["paid"])
	check(absf(float(paid) - gross2 * 0.06) <= 1.0 and absf(float(G.cash - c1) - (gross2 - paid)) < 1.0,
		"with one it takes 6%% of every sale, to the Sprinkle (%d of %.0f)" % [paid, gross2])
	check(int(G.stats.get("chef_paid", 0)) == paid, "what it took is counted in your stats")
	G.let_chef_go()


func _chef_save() -> void:
	var G := GameState
	_fresh_kitchen()
	G.hire_chef()
	G.chef["paid"] = 42
	var nm := String(G.chef["name"])
	G.save_game()
	G.chef = {}
	G._load_file(TEST_SAVE)
	check(String(G.chef.get("name", "")) == nm and int(G.chef["paid"]) == 42, "the chef is saved and loaded")
	var data = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	data.erase("chef")
	data.erase("chef_acc")
	var f := FileAccess.open("user://v075_old_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	G._load_file("user://v075_old_save.json")
	check(G.chef.is_empty(), "an older save loads without a chef")
	data["chef"] = {"name": "", "coat": "dragon"}
	f = FileAccess.open("user://v075_old_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	G._load_file("user://v075_old_save.json")
	check(G.chef.is_empty() and G._sanitize_chef({"name": "Ash", "coat": "dragon", "paid": -5})["coat"] == "long", "broken chef data is cleaned up")
	G.save_path = TEST_SAVE


func _chef_ui() -> void:
	var G := GameState
	_fresh_kitchen()
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_PRODUCTION)
	var pt: ProductionTab = hub.production_tab
	pt.kitchen.sub = "CHEF"
	pt.select({"kind": "kitchen"})
	await _frames(3)
	check(KitchenPanel.SUBS.has("CHEF"), "the Kitchen has a CHEF tab")
	var tabs: Array = pt._subtabs.get_children()
	check(tabs.size() == KitchenPanel.SUBS.size() and tabs.size() >= 5 and tabs.all(func(b): return (b as Button).clip_text), "the kitchen tabs (v0.8.2: seven, in two rows) can't widen the panel")
	var hire := pt.find_child("HireChef", true, false) as Button
	check(hire != null and hire.text == "HIRE A CHEF CAT", "with HIRE A CHEF CAT")
	hire.pressed.emit()
	await _frames(3)
	check(not G.chef.is_empty(), "which hires one")
	var go := pt.find_child("LetChefGo", true, false) as Button
	check(go != null and go.text == "LET THE CHEF GO", "the tab shows the chef, with LET THE CHEF GO")
	go.pressed.emit()
	await _frames(3)
	go = pt.find_child("LetChefGo", true, false) as Button
	check(not G.chef.is_empty() and go.text.begins_with("REALLY LET"), "which asks twice")
	go.pressed.emit()
	await _frames(3)
	check(G.chef.is_empty(), "then lets it go")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var meat := String(Wiki.page("meat")["md"])
	var help := String(Wiki.page("help")["md"])
	var runs := String(Wiki.page("runs")["md"])
	check(meat.contains("### The chef cat") and meat.contains("6% of every meat sale"), "the guide explains the chef cat and its cut")
	check(help.contains("**LIVE ULTRA** (the default)") and help.contains("steps down by itself"), "and the fire effects, LIVE ULTRA included")
	check(runs.contains("**Enter**, **Space** or **E**"), "and how to leave the result screen")
