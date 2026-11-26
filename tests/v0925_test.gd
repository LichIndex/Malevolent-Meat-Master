extends Node
## v0.9.25 checks (the fight): the build's identity; the redline (holding at 100% heat fires on at half
## flow and burns the pig; letting go locks the gun out); the wrong fuel at x0.25 on shields and armor;
## the next wave planned and announced; the start gap at 3 with a warm-up wave worth double meat; the horn
## (the last 10 s pay triple meat and call a dense wave) and the quiet exit; a mutator a run from best
## threat 10 for +25% drops and meat; the Map's row; the guide.
##   godot --headless --path . res://tests/v0925_test.tscn

const TEST_SAVE := "user://v0925_test_save.json"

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
	_rules()
	_gun()
	_state()
	await _runs()
	await _map()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.25 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.24")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0924_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.24 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _rules() -> void:
	check(is_equal_approx(Balance.REDLINE_FLOW, 0.5) and is_equal_approx(Balance.LOCKOUT_SECONDS, 2.0), "the redline: half flow; the lockout 2 s on release")
	check(int(Balance.START_THREAT_GAP) == 3 and is_equal_approx(Balance.WARMUP_MEAT, 2.0), "the start gap is 3 (was 7); the warm-up wave pays double meat")
	check(is_equal_approx(Balance.HOT_WINDOW, 10.0) and is_equal_approx(Balance.HOT_MEAT, 3.0) and is_equal_approx(Balance.HOT_WAVE_MULT, 3.0), "the horn: the last 10 s, triple meat, a triple wave")
	check(int(Balance.MUTATOR_PICK_FROM) == 10 and is_equal_approx(Balance.MUTATOR_PICK_BONUS, 0.25), "a mutator a run from best threat 10, +25%")
	check(is_equal_approx(Balance.WAVE_WARN, 3.0), "waves are announced 3 s ahead")
	var F := FuelDB.FUELS
	check(is_equal_approx(float(F["fuel_lard"]["mult_shield"]), 0.25) and is_equal_approx(float(F["fuel_lard"]["mult_armor"]), 0.25)
		and is_equal_approx(float(F["fuel_napalm"]["mult_shield"]), 0.25) and is_equal_approx(float(F["fuel_napalm"]["mult_armor"]), 0.25)
		and is_equal_approx(float(F["fuel_fryer"]["mult_shield"]), 0.25) and is_equal_approx(float(F["fuel_fryer"]["mult_armor"]), 0.25)
		and is_equal_approx(float(F["fuel_thermite"]["mult_shield"]), 0.25) and is_equal_approx(float(F["fuel_ion"]["mult_armor"]), 0.25),
		"the wrong fuel on a shield or armor is x0.25 (was x0.4 to x0.6)")
	check(is_equal_approx(float(F["fuel_ion"]["mult_shield"]), 2.2) and is_equal_approx(float(F["fuel_thermite"]["mult_armor"]), 2.0) and is_equal_approx(float(F["fuel_hooch"]["mult_armor"]), 1.1) and is_equal_approx(float(F["fuel_lard"]["mult_health"]), 1.2), "the right fuel and the generalist are as they were; Lard is x1.2 against flesh")


func _make_gun(beh := {}) -> Flamethrower:
	var th := Flamethrower.new()
	var prof := {"fuel": "fuel_lard", "name": "Lard", "color": Color.WHITE, "capacity": 100000.0, "regen": 0.0, "swap_time": 0.1,
		"dmg": 1.0, "burn": 4.0, "mult_health": 1.0, "mult_shield": 1.0, "mult_armor": 1.0, "heat": 0.0, "behaviors": beh, "react": 1.0}
	th.setup({"tanks": [prof], "flow": 30.0, "cone": 30.0, "range": 400.0, "heat_cap": 100.0, "cool": 25.0})
	th.bot_trigger = 1
	return th


func _run_for(th: Flamethrower, seconds: float, step := 1.0 / 30.0) -> void:
	var t := 0.0
	while t < seconds - 0.0001:
		th._process(step)
		t += step


func _gun() -> void:
	var th := _make_gun()
	var locks := []
	var hot := []
	th.locked.connect(func(s): locks.append(s))
	th.overheating.connect(func(d): hot.append(d))
	_run_for(th, 15.2)
	check(th.overheated() and th.firing and th.redline() and locks.is_empty(), "held to 100%%: the redline, no lockout (heat %d)" % int(th.heat))
	var units_before: int = th._units_total
	_run_for(th, 2.0)
	var redline_units: int = th._units_total - units_before
	check(hot.size() >= 50 and absf(th._flow_mult() - 0.5) < 0.001 and redline_units >= 25 and redline_units <= 35, "two seconds on it: the pig burns every frame, the gun fires at half flow (%d units)" % redline_units)
	th.bot_trigger = 0
	_run_for(th, 0.1)
	check(locks.size() == 1 and th.locked_out() and not th.firing and is_equal_approx(float(locks[0]), Balance.LOCKOUT_SECONDS), "letting go above 100% locks the gun out for 2 s")
	th.free()
	# a doubled lockout (Fever Grip's lock_mult). v0.9.70: the Afterburner mechanic was deleted, so the redline is x0.5 here too
	th = _make_gun({"lock_mult": 2.0})
	locks = []
	th.locked.connect(func(s): locks.append(s))
	_run_for(th, 15.5)
	check(th.redline() and absf(th._flow_mult() - 0.5) < 0.001, "on the redline: flow x0.5")
	th.bot_trigger = 0
	_run_for(th, 0.1)
	check(locks.size() == 1 and is_equal_approx(float(locks[0]), 4.0), "and its lockout is 4 s")
	th.free()
	# a Pressure Cooker window is not the redline
	th = _make_gun({"pressure_cooker": 1.0})
	_run_for(th, 15.5)
	check(th.cooker_open() and not th.redline(), "a Pressure Cooker window at 100% is its own thing, not the redline")
	th.free()


func _state() -> void:
	var G := GameState
	G.new_game()
	G.best_threat_at["outskirts"] = 12
	check(G.start_dial_max("outskirts") == 9, "the dial opens to your best minus 3 (12 -> 9)")
	G.best_threat_at["outskirts"] = 3
	check(G.start_dial_max("outskirts") == 0 and not G.mutator_offered("outskirts"), "at best 3 nothing opens; no mutator offered")
	G.best_threat_at["outskirts"] = 10
	check(G.mutator_offered("outskirts"), "from best 10 the Map offers a mutator")
	G.set_run_mutator("swarm")
	check(G.run_mutator == "swarm", "the pick is kept")
	G.set_run_mutator("nope")
	check(G.run_mutator == "", "an unknown mutator is none")
	G.set_run_mutator("heat_wave")
	G.save_game()
	G.load_game()
	check(G.run_mutator == "heat_wave", "the pick survives a save")
	G.new_game()
	check(G.run_mutator == "", "a new game starts with none")


var _run: RunController = null
var _bot: LabBot = null
var _horn_at := -1.0
var _spawned_at_horn := 0
var _enemies_before := 0
var _saw_plan := false
var _saw_warn := false
var _horn_mult := 0.0
var _prev_horned := false


func _process(delta: float) -> void:
	if _run == null or _run._finished or _bot == null:
		return
	_bot.step(delta)
	if not _run.next_wave.is_empty():
		_saw_plan = true
		var pools := _run.next_wave_pools()
		if _run.wave_in() <= Balance.WAVE_WARN and int(pools["flesh"]) + int(pools["shield"]) + int(pools["armor"]) == _run.next_wave.size():
			_saw_warn = true
	if _run.horned and not _prev_horned:
		_horn_at = _run.extract_timer
		_spawned_at_horn = _run.enemies.size() - _enemies_before
		_horn_mult = _run.meat_mult()
	_prev_horned = _run.horned


func _until(cond: Callable, max_frames := 20000) -> void:
	var n := 0
	while not cond.call() and n < max_frames:
		await get_tree().process_frame
		n += 1


## Two sim runs on the Outskirts from the dial, one loud, one quiet.
func _runs() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	G.best_threat_at["outskirts"] = 12
	G.set_start_dial("outskirts", 3)                      # (a starter kit; threat 3 is its game)
	G.set_run_mutator("swarm")
	G.destination = "outskirts"
	RunController.sim = true
	RunController.sim_seed = 925
	RunController.sim_start_threat = 0.0
	Engine.time_scale = 6.0
	_run = load("res://scenes/run.tscn").instantiate()
	add_child(_run)
	_bot = LabBot.new(_run, {})
	check(_run.start_threat == 3 and _run.threat_level == 3, "a sim run takes the dial: threat 3")
	check(_run.mutators == ["swarm"] and _run.chosen_mutator == "swarm", "and the chosen mutator (Swarm)")
	check(is_equal_approx(_run.meat_mult(), 2.0 * 1.25) and _run.warmup(), "at the start: the warm-up wave (x2) and the mutator (x1.25): meat x2.5")
	await _until(func(): return _run._finished or _run.elapsed - _run.start_elapsed >= Balance.THREAT_INTERVAL + 0.2)
	check(_saw_plan and _saw_warn, "the next wave is planned when its timer is set, and its pools add up in the warning window")
	check(not _run.warmup() and is_equal_approx(_run.meat_mult(), 1.25), "after 30 s the warm-up is over: meat x1.25 (the mutator)")
	check(_run.kills > 0 and _run.raw_count() > 0, "the bot killed and brought meat (%d kills, %d cuts)" % [_run.kills, _run.raw_count()])
	# the horn
	_enemies_before = _run.enemies.size()
	_run.start_extraction()
	await _until(func(): return _run._finished)
	check(_horn_at > 0.0 and _horn_at <= Balance.HOT_WINDOW and _horn_at > Balance.HOT_WINDOW - 1.0, "the horn sounds %d s before the truck (%.2f)" % [int(Balance.HOT_WINDOW), _horn_at])
	check(_spawned_at_horn >= 2, "and calls a dense wave (%d more mutants at once)" % _spawned_at_horn)
	check(is_equal_approx(_horn_mult, 3.0 * 1.25), "the horn: meat x3 (x3.75 with the mutator; %.2f)" % _horn_mult)
	var r := G.last_run
	check(bool(r.get("extracted", false)) and bool(r.get("horned", false)) and not bool(r.get("quiet", false)) and String(r.get("mutator", "")) == "swarm", "the run banked loud, with its mutator (%s)" % str([r.get("extracted"), r.get("horned"), r.get("quiet"), r.get("mutator")]))
	var old := _run
	_run = null
	old.queue_free()
	await _frames(2)
	G.in_run = false
	# the quiet exit
	RunController.sim_seed = 926
	_horn_at = -1.0
	_prev_horned = false
	_run = load("res://scenes/run.tscn").instantiate()
	add_child(_run)
	_bot = LabBot.new(_run, {})
	_run.start_extraction()
	_run.quiet_exit()
	check(_run.extract_quiet, "E a second time: a quiet exit")
	await _until(func(): return _run._finished)
	check(_horn_at < 0.0 and is_equal_approx(_run.meat_mult(), 1.25), "no horn, no triple meat")
	r = G.last_run
	check(bool(r.get("quiet", false)) and not bool(r.get("horned", false)), "the run banked quiet")
	old = _run
	_run = null
	old.queue_free()
	await _frames(2)
	G.in_run = false
	Engine.time_scale = 1.0
	RunController.sim = false
	RunController.sim_seed = 0


func _map() -> void:
	var G := GameState
	G.new_game()
	G.best_threat_at["outskirts"] = 12
	G.set_run_mutator("swarm")
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(2)
	hub.show_tab(hub.TAB_MAP)
	var mt: MapTab = hub.map_tab
	mt._select("outskirts")
	await _frames(3)
	var row: Control = mt.find_child("MutatorRow", true, false)
	check(row != null and row.get_child_count() == EndgameDB.MUTATORS.size() + 1, "the Map's mutator row: NONE and every mutator")
	var pressed := []
	if row:
		for b in row.get_children():
			if (b as Button).button_pressed:
				pressed.append(String(b.name))
	check(pressed == ["Mut_swarm"], "the pick is marked (%s)" % str(pressed))
	var sl: Label = mt.find_child("StartLabel", true, false)
	check(sl != null and sl.text == "START THREAT 0/9", "the dial reads 0/9 at best 12 (%s)" % (sl.text if sl else "-"))
	G.best_threat_at["outskirts"] = 6
	mt._select("outskirts")
	await _frames(3)
	check(mt.find_child("MutatorRow", true, false) == null, "below best 10 the row isn't there (the note is)")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("redline") and md.contains("warm-up wave") and md.contains("horn"), "the guide has the fight build")
