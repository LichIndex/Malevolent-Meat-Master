extends Node
## v0.9.82 (the fire rendering study, items 1 and 2): fine detail that rides the flow (a carried field
## the renderer looks its noise up through), and the flame shaded as a body.
##   godot --headless --path . res://tests/v0982_test.tscn

const TEST_SAVE := "user://v0982_test_save.json"
var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _run(q: int) -> RunController:
	Settings.fire_quality = q
	FireSim.auto_quality = false
	var g := GameState
	g.new_game()
	g.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	for i in 3:
		await get_tree().process_frame
	return run


func _drop(run: RunController) -> void:
	run.queue_free()
	for i in 2:
		await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.autosave = false
	var q0: int = Settings.fire_quality
	var auto0: bool = FireSim.auto_quality

	check(FireSim.RIDE > 0.0 and FireSim.RELIEF > 0.0 and FireSim.DETAIL_SECS > 0.3, "carried detail and relief are on by default")
	var src := FileAccess.get_file_as_string("res://shaders/fire/fire_detail.gdshader")
	check(src.contains("o.xy - back") and src.contains("begin.x") and src.contains("begin.y"), "the detail pass carries two layers of offsets and starts each over on its own signal")
	check(src.contains("jet_at("), "at the nozzle new fire counts as having come down a line behind the gun")
	var rs := FileAccess.get_file_as_string("res://shaders/fire/fire_render.gdshader")
	check(rs.contains("uniform sampler2D ride_tex") and rs.contains("ride_w.x") and rs.contains("uniform float relief"), "the renderer reads the carried offsets, blends the two layers and shades the body")
	check(not rs.contains("DBG") and not src.contains("DBG"), "no debug views left in the shaders")

	# ---- LIVE ULTRA: the pass is there and wired
	var run: RunController = await _run(3)
	var fs: FireSim = run.fire_sim
	check(fs != null and fs.ultra, "a run on LIVE ULTRA has the live fire")
	if fs != null:
		check(fs._detail != null and fs._detail_vp != null, "LIVE ULTRA runs the detail pass")
		check(fs._all_mats().has(fs._detail), "it gets the sim's shared settings (grid, time step, the nozzle)")
		check(fs._detail_vp.size == fs._flow_vp.size, "at the sim's own grid")
		check(fs._detail.get_shader_parameter("flow_tex") == fs._flow_vp.get_texture(), "carried on the sim's own air")
		check(fs._render_mat.get_shader_parameter("ride_tex") == fs._detail_vp.get_texture(), "the renderer reads it")
		check(is_equal_approx(float(fs._render_mat.get_shader_parameter("ride")), FireSim.RIDE), "at full strength")
		check(is_equal_approx(float(fs._render_mat.get_shader_parameter("relief")), FireSim.RELIEF), "LIVE ULTRA: full relief")
		# the two layers start over in turn, and a layer is never shown as it starts over
		run.player.thrower.bot_trigger = 1
		run.player.thrower.fuel[0] = float(run.player.thrower.tanks[0]["capacity"])
		var a_n := 0
		var b_n := 0
		var both := 0
		var bad_w := 0
		var frames := 0
		var t0: float = fs._t
		while fs._t - t0 < FireSim.DETAIL_SECS * 2.2 and frames < 2000:
			await get_tree().process_frame
			frames += 1
			run.player.hp = Balance.PLAYER_MAX_HP
			run.player.thrower.heat = 0.0
			run._spawn_timer = 999.0
			var bg: Vector2 = fs._detail.get_shader_parameter("begin")
			var w: Vector2 = fs._render_mat.get_shader_parameter("ride_w")
			if bg.x > 0.5:
				a_n += 1
				if w.x > 0.2:
					bad_w += 1
			if bg.y > 0.5:
				b_n += 1
				if w.y > 0.2:
					bad_w += 1
			if bg.x > 0.5 and bg.y > 0.5:
				both += 1
			if absf(w.x + w.y - 1.0) > 0.001 or w.x < -0.001 or w.y < -0.001:
				bad_w += 1
		check(a_n >= 2 and b_n >= 2 and absi(a_n - b_n) <= 1, "over two turns each layer starts over twice, in turn (%d and %d)" % [a_n, b_n])
		check(both == 0, "never both on one frame")
		check(bad_w == 0, "the two layers' shares always add to one, and a layer starting over is not shown")
	await _drop(run)

	# ---- LIVE HIGH: the pass, half the relief
	run = await _run(2)
	fs = run.fire_sim
	if fs != null:
		check(fs._detail != null and not fs.ultra, "LIVE HIGH runs the detail pass too")
		check(is_equal_approx(float(fs._render_mat.get_shader_parameter("relief")), FireSim.RELIEF * 0.5), "LIVE HIGH: half the relief (its cells are coarser)")
	await _drop(run)

	# ---- LIVE LOW: as it was
	run = await _run(1)
	fs = run.fire_sim
	if fs != null:
		check(fs._detail == null and fs._detail_vp == null, "LIVE LOW: no detail pass")
		check(is_zero_approx(float(fs._render_mat.get_shader_parameter("ride"))) and is_zero_approx(float(fs._render_mat.get_shader_parameter("relief"))), "and the renderer draws it as before")
	await _drop(run)

	# ---- switched off: the v0.9.81 look, and no extra pass
	var ride0: float = FireSim.RIDE
	var rel0: float = FireSim.RELIEF
	FireSim.RIDE = 0.0
	FireSim.RELIEF = 0.0
	run = await _run(3)
	fs = run.fire_sim
	if fs != null:
		check(fs._detail == null and not fs._all_mats().has(null), "RIDE 0: no detail pass is built")
		check(is_zero_approx(float(fs._render_mat.get_shader_parameter("ride"))) and is_zero_approx(float(fs._render_mat.get_shader_parameter("relief"))), "and the renderer is told so")
	await _drop(run)
	FireSim.RIDE = ride0
	FireSim.RELIEF = rel0

	check(Wiki.markdown().contains("rides the flow (v0.9.82)"), "the guide has it")
	Settings.fire_quality = q0
	FireSim.auto_quality = auto0
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.82 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
