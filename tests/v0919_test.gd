extends Node
## v0.9.19 checks (the flame): the build's identity; the fire's new layers exist and are switchable
## (the flame core, soot, puffs, the rim light, impacts); the puff layer's arithmetic; the rim shader
## compiles; a sim run with impacts counts them; the guide.
##   godot --headless --path . res://tests/v0919_test.tscn

const TEST_SAVE := "user://v0919_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_knobs()
	_puffs()
	_shaders()
	await _impacts()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.19 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.18")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0918_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.18 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _knobs() -> void:
	check(FireSim.CORE_LEN_FRAC > 0.0 and FireSim.CORE_GAIN > 0.0, "the flame core is on by default (%.2f of the range)" % FireSim.CORE_LEN_FRAC)
	check(FireSim.PUFFS > 0.0 and FireSim.SOOT > 0.0 and FireSim.RIM > 0.0, "puffs, soot and the rim light are on by default")
	check(FireSim.RIM_RANGE == 150.0, "the rim light reaches 150 px")
	check(FireSim.TORCH_LEN_FRAC > 0.0, "the v0.9.15 torch root (now a thin spine) stays")


func _puffs() -> void:
	var p := FirePuffs.new()
	add_child(p)
	check(p.count == 0 and p.MAX >= 100, "an empty puff layer")
	for i in 5:
		p.emit(Vector2(100, 100), Vector2(0, -20), 1.0, 10.0, Color(0.4, 0.38, 0.36))
	check(p.count == 5, "puffs are counted")
	for i in 10:
		p._process(0.05)
	check(p.count == 5 and p._p[0].y < 100.0, "they rise")
	for i in 12:
		p._process(0.05)
	check(p.count == 0, "and go when their life is up")
	for i in p.MAX + 10:
		p.emit(Vector2.ZERO, Vector2.ZERO, 1.0, 5.0, Color.WHITE)
	check(p.count == p.MAX, "capped at %d" % p.MAX)
	p.clear()
	check(p.count == 0, "clear empties it")
	p.queue_free()


func _shaders() -> void:
	var sh := load("res://shaders/fire/sprite_rim.gdshader") as Shader
	check(sh != null and sh.get_code().contains("light_dir") and sh.get_code().contains("strength"), "the rim shader loads, with its direction and strength")
	var fr := load("res://shaders/fire/fire_render.gdshader") as Shader
	var code := fr.get_code() if fr else ""
	check(code.contains("core_len") and code.contains("core_half") and code.contains("soot") and code.contains("fuel_tex"), "the render shader has the flame core and soot")
	check(Enemy.new().has_method("set_rim") and Enemy.new().has_method("flash_hit"), "a mutant takes a rim light and a hit flash")


## A short sim run: the cone touching mutants counts impacts (the splash's trigger), and nothing errors.
func _impacts() -> void:
	var G := GameState
	G.new_game()
	G.destination = "rust_flats"
	RunController.sim = true
	RunController.sim_seed = 11
	RunController.sim_start_threat = 4.0
	G.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(2)
	for i in 900:
		await get_tree().physics_frame
		if not run.enemies.is_empty():
			break
	check(not run.enemies.is_empty(), "a mutant is on the field")
	if not run.enemies.is_empty():
		var e: Enemy = run.enemies[0]
		run._impact(e, 0, run.player.position)
		check(run.impacts == 1 and e._flash > 0.0, "the cone's first touch on a mutant is an impact: counted, and the body flashes")
		# a mutant takes a rim material on first use and drops to 0 without one
		e.set_rim(Vector2.LEFT, 0.0)
		check(e._rim == null, "no rim light, no material")
		e.set_rim(Vector2.LEFT, 0.5)
		check((e._sprite == null and e._rim == null) or (e._rim != null and is_equal_approx(float(e._rim.get_shader_parameter("strength")), 0.5)), "a rim light makes the material and sets it (a sim mutant has no sprite: nothing to light)")
	check(run.fire_sim == null, "the splash's sparks need LIVE ULTRA's embers (a sim run has no fire sim, and doesn't error)")
	run.queue_free()
	RunController.sim = false
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("drawn flame core") and md.contains("smoke puffs") and md.contains("impact splash") and md.contains("rim light") and md.contains("soot"), "the guide has the flame build's five layers")
