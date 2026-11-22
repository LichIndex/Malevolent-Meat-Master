extends Node
## v0.9.83 (the fire rendering study, the next four): the air on a half-size grid (a setting, off by
## default), a sharper carry for the heat, embers that ride the air, and fire light that reaches further
## and is blocked by the mutants.
##   godot --headless --path . res://tests/v0983_test.tscn

const TEST_SAVE := "user://v0983_test_save.json"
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


func _rects_fit(v: SubViewport) -> bool:
	for c in v.get_children():
		if c is ColorRect and Vector2i((c as ColorRect).size) != v.size:
			return false
	return true


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.autosave = false
	var q0: int = Settings.fire_quality
	var auto0: bool = FireSim.auto_quality
	var flow0: int = Settings.fire_flow
	var half0: int = FireSim.FLOW_HALF
	var rc0: int = FireSim.RC
	FireSim.RC = 0                       # (v0.9.87: these checks are of the light as v0.9.83 made it, kept behind FireSim.RC = 0)

	# ---- defaults and sources
	check(Settings.fire_flow == 0 and FireSim.FLOW_HALF == 9, "the air runs on the full grid unless the setting says otherwise")
	check(FireSim.SHARP > 0.0 and FireSim.SHADOW > 0.0 and FireSim.FAR_LIGHT > 0.0 and FireSim.EMBER_RIDE > 0.0, "the sharper carry, the shadowed light and the riding embers are on by default")
	var dye := FileAccess.get_file_as_string("res://shaders/fire/fire_dye.gdshader")
	check(dye.contains("uniform float sharp") and dye.contains("hat_tex") and dye.contains("T = clamp(fixed, min(min(q00, q10), min(q01, q11)), max(max(q00, q10), max(q01, q11)));"), "the dye pass corrects the heat's carry and holds it between the cells it read")
	var glow := FileAccess.get_file_as_string("res://shaders/fire/fire_glow.gdshader")
	check(glow.contains("occ_tex") and glow.contains("uniform float far") and glow.contains("vis *= 1.0 - texture(occ_tex, p).r * shadow;"), "the light is gathered along rays and cut by what stands in the way")
	var adv := FileAccess.get_file_as_string("res://shaders/fire/fire_flow_advect.gdshader")
	check(adv.contains("int subs = fs > 1.5 ? 4 : 1;") and adv.contains("fclamp("), "the flow pass knows a coarser grid (and asks all four dye cells about the nozzle)")
	var jac := FileAccess.get_file_as_string("res://shaders/fire/fire_flow_jacobi.gdshader")
	check(jac.contains("s.w * fs * fs"), "the pressure solve allows for the cell size")
	for f in ["fire_dye", "fire_tint", "fire_fuel", "fire_detail", "fire_dye_hat"]:
		var src := FileAccess.get_file_as_string("res://shaders/fire/%s.gdshader" % f)
		check(src.contains("texture(flow_tex, UV)") and not src.contains("texelFetch(flow_tex"), "%s reads the air smoothly, whatever its grid" % f)

	# ---- LIVE ULTRA, as shipped
	var run: RunController = await _run(3)
	var fs: FireSim = run.fire_sim
	check(fs != null and fs.ultra, "a run on LIVE ULTRA has the live fire")
	if fs != null:
		check(fs.flow_step == 1 and fs._flow_vp.size == fs.grid, "the air on the full grid")
		check(fs._hat != null and fs._all_mats().has(fs._hat), "the heat's first carry has its own pass")
		check(fs._hat_vp.get_index() < fs._dye_vp.get_index(), "ahead of the dye pass")
		check(fs._dye.get_shader_parameter("hat_tex") == fs._hat_vp.get_texture() and is_equal_approx(float(fs._dye.get_shader_parameter("sharp")), FireSim.SHARP), "the dye pass uses it")
		check(fs._occ_vp != null and fs._occ_vp.size == Vector2i(fs._light_vp.size * 2), "the mutants' shapes are drawn at twice the light's resolution")
		check(fs._glow_mat.get_shader_parameter("occ_tex") == fs._occ_vp.get_texture(), "the light pass reads them")
		check(is_equal_approx(float(fs._glow_mat.get_shader_parameter("shadow")), FireSim.SHADOW) and is_equal_approx(float(fs._glow_mat.get_shader_parameter("far")), FireSim.FAR_LIGHT), "shadow and far light at their set strength")
		check(is_equal_approx(float(fs._glow_mat.get_shader_parameter("far_px")), FireSim.FAR_PX / FireSim.LIGHT_PX), "the far light reaches %d game pixels" % int(FireSim.FAR_PX))
		check(fs._ember_vp != null and fs._ember_vp.size == Vector2i(fs.grid.x / FireSim.EMBER_CELLS, fs.grid.y / FireSim.EMBER_CELLS), "the air is drawn small for the embers")
		check(not fs._ember_vp.use_hdr_2d, "as plain bytes")
	await _drop(run)

	# ---- the setting: half air grid
	Settings.fire_flow = 1
	Settings.apply()
	check(FireSim.FLOW_HALF == 2, "HALF AIR GRID: LIVE HIGH and ULTRA")
	for q in [3, 2]:
		run = await _run(q)
		fs = run.fire_sim
		if fs != null:
			check(fs.flow_step == 2 and fs._flow_vp.size == fs.grid / 2, "%s: the air on half the grid" % ("ULTRA" if q == 3 else "HIGH"))
			check(fs._dye_vp.size == fs.grid and fs._tint_vp.size == fs.grid, "the flame on the full grid")
			check(_rects_fit(fs._flow_vp) and _rects_fit(fs._dye_vp), "every pass covers its own grid exactly")
			var all2 := true
			for m in fs._all_mats():
				all2 = all2 and is_equal_approx(float(m.get_shader_parameter("fs")), 2.0)
			check(all2, "every pass is told the air's cells are two wide")
			check(is_equal_approx(float(fs._adv.get_shader_parameter("half_vort")), FireSim.HALF_VORT), "the swirl push takes its half-grid strength")
		await _drop(run)
	run = await _run(1)
	fs = run.fire_sim
	if fs != null:
		check(fs.flow_step == 1 and fs._flow_vp.size == fs.grid, "LIVE LOW keeps one grid whatever the setting")
		check(fs._hat == null and fs._occ_vp == null and fs._ember_vp == null, "LIVE LOW: none of the new passes")
	await _drop(run)
	Settings.fire_flow = 0
	Settings.apply()
	check(FireSim.FLOW_HALF == 9, "FULL AIR GRID: back to one grid")

	# ---- LIVE HIGH: the sharper carry only
	run = await _run(2)
	fs = run.fire_sim
	if fs != null:
		check(fs._hat != null, "LIVE HIGH: the sharper carry")
		check(fs._occ_vp == null and fs._ember_vp == null, "the shadowed light and the embers' air are LIVE ULTRA's")
	await _drop(run)

	# ---- each switched off builds nothing
	var keep := [FireSim.SHARP, FireSim.SHADOW, FireSim.EMBER_RIDE]
	FireSim.SHARP = 0.0
	FireSim.SHADOW = 0.0
	FireSim.EMBER_RIDE = 0.0
	run = await _run(3)
	fs = run.fire_sim
	if fs != null:
		check(fs._hat == null and is_zero_approx(float(fs._dye.get_shader_parameter("sharp"))), "SHARP 0: the plain carry, no extra pass")
		check(fs._occ_vp == null and is_zero_approx(float(fs._glow_mat.get_shader_parameter("shadow"))) and is_zero_approx(float(fs._glow_mat.get_shader_parameter("far"))), "SHADOW 0: the v0.9.82 light, no rays")
		check(fs._ember_vp == null, "EMBER_RIDE 0: nothing is read back")
	await _drop(run)
	FireSim.SHARP = keep[0]
	FireSim.SHADOW = keep[1]
	FireSim.EMBER_RIDE = keep[2]

	# ---- embers in moving air
	var em := FireEmbers.new()
	add_child(em)
	await get_tree().process_frame
	# an 8 x 4 picture, 16 game pixels a pixel: the left half blows right at 300 px/s, the right half is still
	var w := 8
	var h := 4
	var k := 1000.0 * 2.0 * 2.0 / 255.0
	var data := PackedByteArray()
	data.resize(w * h * 4)
	for y in h:
		for x in w:
			var at := (y * w + x) * 4
			data[at] = int(round(127.5 + 300.0 / k)) if x < 4 else 128
			data[at + 1] = 128
			data[at + 3] = 255
	em.set_air(data, w, h, 16.0, 0.0, k, 5.0)
	var a_l: Vector2 = em.air_at(Vector2(20, 20))
	var a_r: Vector2 = em.air_at(Vector2(100, 20))
	check(absf(a_l.x - 300.0) < 10.0 and absf(a_l.y) < 10.0, "the air read back: %.0f px/s to the right where it blows" % a_l.x)
	check(a_r.length() < FireEmbers.AIR_MIN, "and still where it is still")
	check(em.air_at(Vector2(-5, 20)) == Vector2.ZERO and em.air_at(Vector2(20, 900)) == Vector2.ZERO, "nothing outside the picture")
	em.emit(Vector2(20, 20), Vector2.ZERO, 5.0, 2.0, 0.0, Color.WHITE, Color.RED)            # in the wind
	em.emit(Vector2(100, 20), Vector2.ZERO, 5.0, 2.0, 0.0, Color.WHITE, Color.RED)           # in still air
	em.emit(Vector2(20, 40), Vector2.ZERO, 5.0, 2.0, 0.0, Color.WHITE, Color.RED, true)      # a spark in the wind
	for i in 12:
		em._process(1.0 / 60.0)
	check(em._v[0].x > 120.0, "an ember in the wind picks up its speed (%.0f px/s after a fifth of a second)" % em._v[0].x)
	check(absf(em._v[1].x) < 20.0, "an ember in still air floats as before")
	check(absf(em._v[2].x) < 1.0, "a spark flies its own way")
	em.set_air(PackedByteArray(), 0, 0, 16.0, 0.0, k, 5.0)
	check(em.air_at(Vector2(20, 20)) == Vector2.ZERO, "with nothing read back the embers are as they were")
	em.queue_free()

	# ---- the setting is offered and saved
	var sp := FileAccess.get_file_as_string("res://scripts/ui/settings_panel.gd")
	check(sp.contains("HALF AIR GRID") and sp.contains("Settings.set_value(\"fire_flow\""), "the settings offer FULL or HALF AIR GRID")
	var st := FileAccess.get_file_as_string("res://scripts/autoload/settings.gd")
	check(st.contains("cf.set_value(\"video\", \"fire_flow\", fire_flow)") and st.contains("cf.get_value(\"video\", \"fire_flow\""), "and it is kept")
	check(Wiki.markdown().contains("HALF AIR GRID") and Wiki.markdown().contains("(v0.9.83)"), "the guide has it")

	Settings.fire_quality = q0
	Settings.fire_flow = flow0
	Settings.apply()
	FireSim.FLOW_HALF = half0
	FireSim.RC = rc0
	FireSim.auto_quality = auto0
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.83 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
