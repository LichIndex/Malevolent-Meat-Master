extends Node
## v0.9.87: the fire's light by radiance cascades (LIVE ULTRA). Without a screen nothing is drawn, so this
## checks what is built and how the cascades are laid out; tools/fire/rc_check.py checks the light itself
## against a plain march, from a run with a screen.

const TEST_SAVE := "user://v0987_test_save.json"
var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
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
	await get_tree().process_frame
	await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.autosave = false
	var q0: int = Settings.fire_quality
	var auto0: bool = FireSim.auto_quality
	var keep := [FireSim.RC, FireSim.SHADOW, FireSim.RC_CASCADES]

	# ---- defaults and sources
	check(FireSim.RC == 1 and FireSim.RC_CASCADES == 4 and is_equal_approx(FireSim.RC_PX, 4.0), "radiance cascades are on by default: four of them, a probe every 4 game pixels")
	check(is_equal_approx(FireSim.rc_reach(), 510.0), "the light reaches %d game pixels (it stopped at %d)" % [int(FireSim.rc_reach()), int(FireSim.FAR_PX)])
	var src := FileAccess.get_file_as_string("res://shaders/fire/fire_rc_cascade.gdshader")
	check(src.contains("upper_tex") and src.contains("k * 4.0 + float(j)") and src.contains("self_skip"), "the cascade pass reads the cascade above: the four directions that fan out from its own")
	check(src.contains("clamp(origin / (spacing * 2.0), vec2(0.5), upper_probes - 0.5)"), "between the probes round it, never across into another direction's block")
	for f in ["fire_rc_scene", "fire_rc_cascade", "fire_rc_final"]:
		var sh: Shader = load("res://shaders/fire/%s.gdshader" % f)
		check(sh != null and sh.code.contains("blend_disabled"), "%s loads" % f)

	# ---- LIVE ULTRA: what is built
	var run: RunController = await _run(3)
	var fs: FireSim = run.fire_sim
	check(fs != null and fs.ultra, "(LIVE ULTRA)")
	if fs != null and fs.ultra:
		var ssize := Vector2i(int(ceil(fs.arena.x / FireSim.RC_PX)), int(ceil(fs.arena.y / FireSim.RC_PX)))
		check(fs._rc_vps.size() == 1 + FireSim.RC_CASCADES and (fs._rc_vps[0] as SubViewport).size == ssize, "the scene (%d x %d) and four cascades" % [ssize.x, ssize.y])
		check(fs._rc_scene.get_shader_parameter("occ_tex") == fs._occ_vp.get_texture() and fs._rc_scene.get_shader_parameter("dye_tex") == fs._dye_vp.get_texture(),
			"the scene is the fire's heat and the mutants' bodies")
		check(fs._occ_vp.size == ssize, "(the bodies are drawn at the scene's size)")
		var ok_size := true
		var ok_chain := true
		var ok_reach := true
		var ok_skip := true
		var texels := []
		var t_end := 0.0
		var dirs := []
		for i in range(1, fs._rc_vps.size()):
			var c := FireSim.RC_CASCADES - i
			var vp: SubViewport = fs._rc_vps[i]
			var m: ShaderMaterial = (vp.get_child(0) as ColorRect).material
			var probes: Vector2 = m.get_shader_parameter("probes")
			var side := float(m.get_shader_parameter("side"))
			var spacing := float(m.get_shader_parameter("spacing"))
			dirs.append(int(side * side))
			texels.append(vp.size.x * vp.size.y)
			if vp.size != Vector2i(probes * side) or not is_equal_approx(spacing, pow(2.0, c)) or not is_equal_approx(side, pow(2.0, c + 1)) \
					or probes != Vector2(ceil(ssize.x / spacing), ceil(ssize.y / spacing)):
				ok_size = false
			# every cell of the scene lies between this cascade's probes
			if probes.x * spacing < ssize.x or probes.y * spacing < ssize.y:
				ok_size = false
			var has_upper := float(m.get_shader_parameter("has_upper")) > 0.5
			if i == 1:
				ok_chain = ok_chain and not has_upper
				t_end = float(m.get_shader_parameter("t1"))
			else:
				var up: SubViewport = fs._rc_vps[i - 1]
				var um: ShaderMaterial = (up.get_child(0) as ColorRect).material
				ok_chain = ok_chain and has_upper and m.get_shader_parameter("upper_tex") == up.get_texture() \
					and m.get_shader_parameter("upper_probes") == um.get_shader_parameter("probes") \
					and is_equal_approx(float(m.get_shader_parameter("upper_side")), float(um.get_shader_parameter("side")))
				# its rays end where the rays of the one above begin
				ok_reach = ok_reach and is_equal_approx(float(m.get_shader_parameter("t1")), float(um.get_shader_parameter("t0")))
			if c == 0:
				ok_reach = ok_reach and is_zero_approx(float(m.get_shader_parameter("t0")))
			ok_skip = ok_skip and is_equal_approx(float(m.get_shader_parameter("self_skip")), 1.0 if c <= 1 else 0.0)
			if not is_equal_approx(float(m.get_shader_parameter("shadow")), FireSim.SHADOW) or m.get_shader_parameter("scene_tex") != (fs._rc_vps[0] as SubViewport).get_texture():
				ok_chain = false
		check(ok_size, "cascade c: a probe every 2^c cells, 4^(c+1) directions, laid out a block a direction (%s directions from the top down)" % str(dirs))
		var spread := float(texels.max()) / float(texels.min())
		check(spread < 1.08, "every cascade is about the same size (%s texels)" % str(texels))
		check(ok_chain, "each reads the scene and the cascade above it; the top one reads none")
		check(ok_reach and is_equal_approx(t_end * FireSim.RC_PX, FireSim.rc_reach()), "the rays' stretches join end to end, out to %d game pixels" % int(t_end * FireSim.RC_PX))
		check(ok_skip, "a mutant is lit like the ground it stands on: the two lowest cascades see out of a body")
		check(fs._rc_final != null and fs._glow_tex() == fs._glow2_vp.get_texture() and fs._glow2_vp.size == ssize
			and fs._rc_final.get_shader_parameter("c0_tex") == (fs._rc_vps[-1] as SubViewport).get_texture(), "the light the game draws is cascade 0's sum, every 4 pixels (it was every 8)")
		check(is_zero_approx(float(fs._glow_mat.get_shader_parameter("far"))) and is_equal_approx(float(fs._glow_mat.get_shader_parameter("shadow")), FireSim.SHADOW),
			"the twelve rays are off; the blur still runs (the heat haze's and the dim's mask)")
		check(fs._rc_final.get_shader_parameter("glow_tex") == fs._glow_vp.get_texture(), "and the sum carries that mask")
		# which are worked out when: the scene and the two lowest every frame, the two far ones turn about
		var seen := {}
		for n in 4:
			await get_tree().process_frame
			for i in fs._rc_queued:
				seen[i] = int(seen.get(i, 0)) + 1
		check(int(seen.get(0, 0)) == 4 and int(seen.get(4, 0)) == 4 and int(seen.get(3, 0)) == 4 and int(seen.get(1, 0)) == 2 and int(seen.get(2, 0)) == 2,
			"the scene and the two near cascades are worked out every frame, the two far ones every other frame, turn about (%s)" % str(seen))
		# nothing burning: after RC_IDLE_AFTER seconds they stop, and the light is cleared once
		fs._rc_idle = FireSim.RC_IDLE_AFTER + 1.0
		fs._glow = 0.0
		await get_tree().process_frame
		await get_tree().process_frame
		check(fs._rc_queued.is_empty() and fs._rc_cleared and is_zero_approx(float(fs._rc_final.get_shader_parameter("gain"))), "with nothing burning for %d seconds none are worked out, and the light was drawn dark once" % int(FireSim.RC_IDLE_AFTER))
		fs._glow = 0.5
		await get_tree().process_frame
		await get_tree().process_frame
		check(is_equal_approx(float(fs._rc_final.get_shader_parameter("gain")), FireSim.RC_GAIN) and fs._rc_idle < FireSim.RC_IDLE_AFTER, "fire again: they are back")
	await _drop(run)

	# ---- the switches
	FireSim.RC = 0
	run = await _run(3)
	fs = run.fire_sim
	if fs != null and fs.ultra:
		check(fs._rc_vps.is_empty() and fs._rc_final == null and fs._glow2_vp != null and fs._glow2_vp.size == fs._light_vp.size
			and is_equal_approx(float(fs._glow_mat.get_shader_parameter("far")), FireSim.FAR_LIGHT), "FireSim.RC = 0: v0.9.84's light, the twelve rays and their smoothing")
	await _drop(run)
	FireSim.RC = keep[0]
	FireSim.SHADOW = 0.0
	run = await _run(3)
	fs = run.fire_sim
	if fs != null and fs.ultra:
		check(fs._rc_vps.is_empty() and fs._occ_vp == null and fs._glow2_vp == null, "SHADOW 0: no bodies drawn, no cascades (the plain blur)")
	await _drop(run)
	FireSim.SHADOW = keep[1]
	run = await _run(2)
	fs = run.fire_sim
	check(fs != null and fs._rc_vps.is_empty() and fs._rc_final == null, "LIVE HIGH: no cascades (the light is LIVE ULTRA's)")
	await _drop(run)
	FireSim.RC_CASCADES = 3
	run = await _run(3)
	fs = run.fire_sim
	if fs != null and fs.ultra:
		check(fs._rc_vps.size() == 4 and is_equal_approx(FireSim.rc_reach(), 126.0), "three cascades: the light stops at 126 pixels")
	await _drop(run)
	FireSim.RC_CASCADES = keep[2]

	# ---- the lab's two measuring knobs (bal0987): off in the game, and what they do when the lab turns them on
	# (v0.9.88: the Balance Survey made both the game's rules: even bosses, three landings a mutator)
	var rules0 := [Balance.BOSS_EVEN, Balance.MUTATOR_MAX]
	check(Balance.BOSS_EVEN == 1 and Balance.MUTATOR_MAX == 3, "even bosses and three landings a mutator are the game's rules since v0.9.88")
	run = await _run(0)
	run.threat = 25.0
	var totals := {}
	for even in [0, 1]:
		Balance.BOSS_EVEN = even
		totals[even] = {}
		for k in 40:
			run.boss_rng.seed = 1000 + k
			run._spawn_boss()
			var b: Enemy = run.boss
			var tot := 0.0
			for pl in Enemy.POOLS:
				tot += float(b.max_pools[pl])
			totals[even][b.type_id] = tot
			run.enemies.erase(b)
			b.queue_free()
			run.boss = null
	Balance.BOSS_EVEN = rules0[0]
	var lo0 := INF
	var hi0 := 0.0
	var lo1 := INF
	var hi1 := 0.0
	for id in totals[0]:
		lo0 = minf(lo0, float(totals[0][id]))
		hi0 = maxf(hi0, float(totals[0][id]))
	for id in totals[1]:
		lo1 = minf(lo1, float(totals[1][id]))
		hi1 = maxf(hi1, float(totals[1][id]))
	check((totals[0] as Dictionary).size() >= 3 and hi0 / lo0 > 5.0, "with the old rule a boss's size follows the mutant it is drawn as: %d kinds drawn, the biggest %.0f times the smallest" % [(totals[0] as Dictionary).size(), hi0 / lo0])
	check((totals[1] as Dictionary).size() >= 3 and hi1 / lo1 < 1.001 and lo1 > lo0 and hi1 < hi0, "with even bosses every kind makes the same boss, between the two")
	var seen_m := 0
	Balance.MUTATOR_MAX = 1
	run.mutators.clear()
	for i in 12:
		var mid: String = run._pick_mutator()
		if mid != "":
			run.mutators.append(mid)
			seen_m += 1
	Balance.MUTATOR_MAX = rules0[1]
	check(seen_m == EndgameDB.MUTATORS.size(), "and with the other, each mutator lands once and then none do (%d landings in 12 levels)" % seen_m)
	run.mutators.clear()
	await _drop(run)

	check(Wiki.markdown().contains("**Radiance cascades** (v0.9.87, LIVE ULTRA)"), "the guide says how the light is made")
	Settings.fire_quality = q0
	FireSim.auto_quality = auto0
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.87 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
