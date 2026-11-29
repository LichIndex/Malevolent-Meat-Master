extends Node
## Per-fuel fire simulation & rendering unit checks:
## - All 7 fuels map 1-to-1 onto the 7 physical regimes (0 Grease .. 6 Mist) with distinct physics & residue
## - CLASSIC particle fallback (`Flamethrower._apply_fuel_look`) adapts lifetime, gravity, spread, and smoke per fuel
## - `FireSim` builds cleanly across LIVE LOW (1), LIVE HIGH (2), and LIVE ULTRA (3), wiring `regime4`,
##   `burn_rate4`, `vapour_fade4`, `linger4`, `cohesion4`, `pops4`, and `scorch_col4`, plus pixel-snapped `FuelFx`
##   godot --headless --path . res://tests/fire_sim_test.tscn

const TEST_SAVE := "user://fire_sim_test_save.json"
const ALL_FUELS := ["fuel_lard", "fuel_napalm", "fuel_thermite", "fuel_ion", "fuel_hooch", "fuel_rad", "fuel_fryer"]

var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	var G := GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	var q0: int = Settings.fire_quality
	var auto0: bool = FireSim.auto_quality
	var sim0: bool = RunController.sim
	FireSim.auto_quality = false
	RunController.sim = false

	# 1. Verify all 7 shipped fuels cover all 7 physical regimes (0..6) with valid combustion & scorch profiles
	var seen_regimes := {}
	var recipes_ok := true
	for fid in ALL_FUELS:
		var r: Dictionary = FireSim.recipe(fid)
		var reg := int(r.get("regime", -1))
		seen_regimes[reg] = fid
		var sc: Array = r.get("scorch", [])
		if reg < 0 or reg > 6 or float(r.get("burn_rate", 0.0)) <= 0.0 or float(r.get("vapour_fade", 0.0)) <= 0.0 \
				or float(r.get("linger", 0.0)) <= 0.0 or sc.size() != 4 or (r.get("palette", []) as Array).size() < 4:
			recipes_ok = false
	check(seen_regimes.size() == 7 and recipes_ok,
		"all 7 fuels map 1-to-1 onto physical fire regimes 0..6 with combustion and scorch profiles")
	check(float(FireSim.recipe("fuel_rad")["buoy"]) < -200.0 and float(FireSim.recipe("fuel_hooch")["burn_rate"]) > 9.0
		and float(FireSim.recipe("fuel_napalm")["cohesion"]) > 0.8 and float(FireSim.recipe("fuel_fryer")["pops"]) > 2.0,
		"fuel physics reflect matter states (Rad sinks, Hooch flash-burns, Napalm coheres, Fryer pops)")

	# 2. Verify CLASSIC particle fallback (quality 0) adapts per fuel on swap
	G.new_game()
	for i in ALL_FUELS.size():
		var fid: String = ALL_FUELS[i]
		if fid != "fuel_lard":
			G.plots[i] = {"open": true, "fuel": fid, "level": 3, "tank_level": 2, "attach": [null, null, null, null]}
	var ch := G.make_item("chassis_rack_t4", 3, [])
	G.stash.append(ch)
	G.equip(ch["uid"])
	G.tanks = [{"fuel": "fuel_hooch"}, {"fuel": "fuel_rad"}, {"fuel": "fuel_lard"}, {"fuel": "fuel_ion"}]
	Settings.fire_quality = 0
	G.prepare_run()
	var run0: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run0)
	await _frames(2)
	var th0: Flamethrower = run0.player.thrower
	var hooch_grav_y := th0._flames.gravity.y
	var hooch_life := th0._flames.lifetime
	th0.swap_to(1) # fuel_rad
	var rad_grav_y := th0._flames.gravity.y
	var rad_life := th0._flames.lifetime
	check(hooch_grav_y < -40.0 and rad_grav_y > 40.0 and rad_life > hooch_life * 1.3,
		"CLASSIC particle fallback adapts gravity and lifetime per fuel (Hooch %.0f/%.2fs vs Rad +%.0f/%.2fs)" % [hooch_grav_y, hooch_life, rad_grav_y, rad_life])
	run0.queue_free()
	await _frames(2)

	# 3. Verify LIVE ULTRA (quality 3) FireSim + FuelFx shader parameter wiring & multi-fuel Gatling
	Settings.fire_quality = 3
	var gd := G.make_item("key_gatling_drum", 4, [])
	G.stash.append(gd)
	G.equip(gd["uid"])
	G.tanks = [{"fuel": "fuel_napalm"}, {"fuel": "fuel_thermite"}, {"fuel": "fuel_ion"}, {"fuel": "fuel_hooch"}]
	G.prepare_run()
	var run3: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run3)
	await _frames(3)
	var fs: FireSim = run3.fire_sim
	check(fs != null and fs.ultra and fs._scorch_view_mat != null, "LIVE ULTRA FireSim builds all sim and scorch passes")
	run3.player.thrower.bot_trigger = 1
	await _frames(3)
	var reg_vec: Vector4 = fs._render_mat.get_shader_parameter("regime4")
	var br_vec: Vector4 = fs._dye.get_shader_parameter("burn_rate4")
	var lng_vec: Vector4 = fs._dye.get_shader_parameter("linger4")
	var coh_vec: Vector4 = fs._dye.get_shader_parameter("cohesion4")
	check(reg_vec == Vector4(1, 2, 3, 4), "regime4 matches mounted tanks [Gel=1, Slag=2, Plasma=3, Jet=4] (%s)" % str(reg_vec))
	check(br_vec.w > br_vec.x and lng_vec.x > lng_vec.w and coh_vec.x > 0.8 and is_zero_approx(coh_vec.w),
		"per-slot burn_rate4, linger4, and cohesion4 propagate into simulation shaders")
	var th3: Flamethrower = run3.player.thrower
	var fan_h_param := float(fs._dye.get_shader_parameter("fan_half"))
	var reach_c_param := float(fs._dye.get_shader_parameter("reach_cells"))
	var steer_l_param := float(fs._adv.get_shader_parameter("steer_len"))
	var expected_half := deg_to_rad(minf(th3.cone_deg, 150.0)) * 0.5
	check(is_equal_approx(fan_h_param, expected_half) and reach_c_param > th3.range_px / fs.cell_px * 0.94
		and steer_l_param > th3.range_px / fs.cell_px * 0.85,
		"cone-anchored simulation parameters track active nozzle cone_deg and range_px")
	fs.reaction(Vector2(500, 420), "shock", 2, 95.0)
	fs.reaction(Vector2(540, 420), "tar", 0, 95.0)
	var test_mob := Enemy.new()
	test_mob.setup("shambler", {"health": 1.2, "armor": 1.2, "shield": 1.2}, 4.0, 0.0, false, "", null)
	test_mob.position = Vector2(460, 540)
	test_mob.target = Vector2(460, 540)
	run3.world.add_child(test_mob)
	run3.enemies.append(test_mob)
	await _frames(2)
	check(fs._rx.size() == 2 and fs._fuel_fx.size() == 2, "FuelFx and shader reaction shapes both process live reactions cleanly")
	var vis_tex_param = fs._render_mat.get_shader_parameter("vis_tex")
	var veil_param := float(fs._render_mat.get_shader_parameter("enemy_veil"))
	var drew_sil := [false]
	var sil_canvas := Node2D.new()
	sil_canvas.draw.connect(func():
		test_mob.draw_silhouette(sil_canvas)
		drew_sil[0] = true)
	run3.add_child(sil_canvas)
	sil_canvas.queue_redraw()
	await _frames(1)
	sil_canvas.queue_free()
	check(drew_sil[0] and fs._vis_vp != null and vis_tex_param == fs._vis_vp.get_texture() and veil_param > 0.05 and veil_param <= 0.35,
		"FireSim binds enemy silhouette viewport vis_tex and enemy_veil (%.2f) so fire never obscures enemies" % veil_param)

	# 3b. Stage 1 FireSim 2.0 buffers, impulses, shield bow-shock & walking footstep interactions
	check(fs._impulse_vp != null and fs._obs_mat != null and fs._impulse_mat != null and fs._ground_stamp_mat != null,
		"FireSim 2.0 builds unified obstacle stamp, world impulse field, and 3:1 ground stamp shaders")
	var imp_before := fs._impulses.size()
	fs.add_impulse(Vector2(560, 460), 48.0, 0, 0.0, 1.0, 1.0, 0, 0.25)
	check(fs._impulses.size() == imp_before + 1, "FireSim.add_impulse queues physical world velocity/heat kicks")

	# Walking mutant stepping through a gameplay ground hazard pool parts pool & tracks footprints out
	run3.effects.add_area(Vector2(620, 480), 80.0, 1, 3, 4.0, Color(0.5, 0.9, 0.2), true)
	var walker := Enemy.new()
	walker.setup("shambler", {"health": 1.2, "armor": 1.2, "shield": 1.2}, 4.0, 1.0, false, "", null)
	walker.max_pools = {"shield": 120.0, "armor": 0.0, "health": 999999.0}
	walker.pools = {"shield": 120.0, "armor": 0.0, "health": 999999.0}
	walker.position = Vector2(620, 480)
	walker.target = Vector2(200, 480)
	run3.world.add_child(walker)
	run3.enemies.append(walker)
	await _frames(2)
	walker.position = Vector2(620, 620) # outside both the hazard radius and active horizontal Napalm cone
	if fs._step_cd.has(walker.get_instance_id()):
		fs._step_cd[walker.get_instance_id()][0] = 0.0
	await _frames(2)
	check(fs._footprints.size() >= 1,
		"walking mutant stepping out of a 3:1 ground hazard tracks fading road footprints (%d)" % fs._footprints.size())
	run3.queue_free()
	await _frames(2)

	# 3c. Verify LIVE LOW (1) and LIVE HIGH (2) both include the 3:1 Ground Sim (_scorch_vp + _scorch_view)
	for q_tier in [1, 2]:
		Settings.fire_quality = q_tier
		G.prepare_run()
		var run_q: RunController = load("res://scenes/run.tscn").instantiate()
		add_child(run_q)
		await _frames(2)
		var fsq: FireSim = run_q.fire_sim
		check(fsq != null and fsq._scorch_vp != null and fsq._scorch_view != null and fsq._impulse_vp != null,
			"FireSim quality %d builds 3:1 Ground Sim and Impulse Field cleanly" % q_tier)
		run_q.queue_free()
		await _frames(2)

	# 3d. Verify SettingsPanel exposes single clean FIRE EFFECTS selector (4 tiers, no retired sub-dropdowns)
	var sp: SettingsPanel = load("res://scenes/ui/settings_panel.tscn").instantiate()
	add_child(sp)
	await _frames(1)
	check(sp.fire_option != null and sp.fire_option.item_count == 4 and not ("flame_option" in sp) and not ("flow_option" in sp),
		"SettingsPanel exposes single 4-tier FIRE EFFECTS selector without retired sub-dropdowns")
	sp.queue_free()
	await _frames(1)

	# 3e. Stage 2 Archetype / Keystone Stream Personalities, Shock-Pulses & Tank-Swap Wavefronts
	Settings.fire_quality = 3
	G.new_game()
	for i in ALL_FUELS.size():
		var fid2: String = ALL_FUELS[i]
		if fid2 != "fuel_lard":
			G.plots[i] = {"open": true, "fuel": fid2, "level": 4, "tank_level": 3, "attach": [null, null, null, null]}
	var nz_l := G.make_item("nozzle_lance_t4", 4, [])
	var km_i := G.make_item("key_mist", 4, [])
	var kc_i := G.make_item("key_cryo_tap", 4, [])
	var ch_c := G.make_item("chassis_carousel_t4", 4, [])
	G.stash.append_array([nz_l, km_i, kc_i, ch_c])
	G.equipped["nozzle"] = nz_l["uid"]
	G.equipped["shroud"] = km_i["uid"]
	G.equipped["igniter"] = kc_i["uid"]
	G.equipped["chassis"] = ch_c["uid"]
	G.tanks = [{"fuel": "fuel_thermite"}, {"fuel": "fuel_hooch"}]
	G.prepare_run()
	var run_s2: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run_s2)
	await _frames(3)
	var fs2: FireSim = run_s2.fire_sim
	var th2: Flamethrower = run_s2.player.thrower
	th2.bot_trigger = 1
	th2.heat = th2.heat_cap * 0.94
	await _frames(3)
	var prof2 := fs2.stream_profile
	check(prof2.x > 0.80 and prof2.y > 0.90 and prof2.z >= 0.99 and prof2.w > 0.80,
		"Stage 2 stream_profile detects Lance (%.2f), Mist (%.2f), Cryo (%.2f), and Redline (%.2f)" % [prof2.x, prof2.y, prof2.z, prof2.w])
	fs2.launch_pulse(1.1, 1.0)
	await _frames(1)
	var pulses_u: PackedVector4Array = fs2._render_mat.get_shader_parameter("pulses")
	check(fs2._pulses.size() >= 1 and pulses_u.size() == 4 and pulses_u[0].w > 0.5,
		"Stage 2 launch_pulse drives travelling shock-pulse bow-wave uniforms into fire_render")
	th2.swap_to(1)
	th2.swap_t = 0.0
	await _frames(3)
	var front_u := float(fs2._render_mat.get_shader_parameter("front_r"))
	var swap_u := float(fs2._dye.get_shader_parameter("swap_r"))
	check(fs2._swap_old == 0 and front_u >= 0.0 and is_equal_approx(front_u, swap_u),
		"Stage 2 tank swap drives colliding ignition wavefront across both _dye and _render_mat (r=%.1f)" % front_u)
	run_s2.queue_free()
	await _frames(2)

	# 3f. Stage 3 Composable 7 Marks x 7 Pop Engines + All 42 Pair Twists + Crowd-Cascade Throttle + CLASSIC Support
	var marks_ok := ReactionVisualDB.MARKS.size() == 7
	var seen_pips := {}
	for fid_m in ALL_FUELS:
		var mk_d: Dictionary = ReactionVisualDB.mark_info(fid_m)
		var mk_k := int(mk_d.get("kind", 0))
		if mk_k < 1 or mk_k > 7:
			marks_ok = false
		seen_pips[String(mk_d.get("pip", ""))] = true
	check(marks_ok and seen_pips.size() == 7, "ReactionVisualDB defines all 7 persistent Marks (1..7) with distinct 3-letter pips")

	var pairs_42_ok := ReactionVisualDB.PAIR_TWISTS.size() == 42 and RunArchRules.PAIRS_42.size() == 42
	for pk_key in RunArchRules.PAIRS_42:
		var p_info: Dictionary = RunArchRules.PAIRS_42[pk_key]
		var pid_k := String(p_info["id"])
		if not ReactionVisualDB.PAIR_TWISTS.has(pid_k):
			pairs_42_ok = false
			break
		var sp_k := ReactionVisualDB.pair_spec(pid_k)
		if int(sp_k["mark_kind"]) < 1 or int(sp_k["pop_engine"]) < 1 or int(sp_k["rx_kind"]) < 1:
			pairs_42_ok = false
			break
	check(pairs_42_ok, "all 42 ordered fuel reactions in RunArchRules.PAIRS_42 map 1-to-1 onto ReactionVisualDB.PAIR_TWISTS")

	# Verify `< 0.35 s` crowd-cascade throttle on LIVE ULTRA + persistent Mark shader parameters on Enemy
	Settings.fire_quality = 3
	G.tanks = [{"fuel": "fuel_thermite"}, {"fuel": "fuel_hooch"}, {"fuel": "fuel_ion"}]
	G.prepare_run()
	var run_s3: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run_s3)
	await _frames(2)
	var fs3: FireSim = run_s3.fire_sim
	var mob_s3 := Enemy.new()
	mob_s3.setup("scrapper", {"health": 1.2, "armor": 1.2, "shield": 1.2}, 4.0, 0.0, false, "", null)
	mob_s3.max_pools = {"shield": 100.0, "armor": 100.0, "health": 999999.0}
	mob_s3.pools = mob_s3.max_pools.duplicate()
	mob_s3.position = Vector2(460, 480)
	mob_s3.target = Vector2(-2000, 480)
	run_s3.world.add_child(mob_s3)
	run_s3.enemies.append(mob_s3)
	await _frames(2)
	var all_marks_wired := true
	for fid_mk in ALL_FUELS:
		run_s3.arch_rules._apply_pair_mark(mob_s3, fid_mk, fid_mk, 0, 0, "test_" + fid_mk, 1.0, mob_s3.local_clock(run_s3.clock), false)
		var expected_k := int(ReactionVisualDB.mark_info(fid_mk)["kind"])
		if mob_s3._rim == null or int(mob_s3._rim.get_shader_parameter("mark_kind")) != expected_k or float(mob_s3._rim.get_shader_parameter("mark_str")) < 0.5:
			all_marks_wired = false
			break
	check(all_marks_wired, "all 7 persistent Marks drive sprite_rim.gdshader mark_kind (1..7) and mark_str on Enemy")

	fs3._last_rx_pop_t = -99.0
	fs3.reaction(Vector2(460, 480), "flashover", 1, 90.0, "breaching_charge", "fuel_thermite", 0)
	var first_thr := fs3.last_rx_throttle
	fs3.reaction(Vector2(480, 490), "shock", 2, 90.0, "thermal_shock", "fuel_thermite", 0)
	var second_thr := fs3.last_rx_throttle
	fs3._t += 0.45
	fs3.reaction(Vector2(500, 485), "flashover", 1, 90.0, "breaching_charge", "fuel_thermite", 0)
	var third_thr := fs3.last_rx_throttle
	check(is_equal_approx(first_thr, 1.0) and is_equal_approx(second_thr, ReactionVisualDB.CROWD_THROTTLE_SCALE) and is_equal_approx(third_thr, 1.0),
		"crowd-cascade throttle scales rapid <0.35s repeat reactions (1.0 -> %.2f -> 1.0)" % second_thr)
	run_s3.queue_free()
	await _frames(2)

	# Verify CLASSIC (quality 0) still displays persistent Marks AND pixel reaction pops/links via _classic_fx
	Settings.fire_quality = 0
	G.prepare_run()
	var run_c0: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run_c0)
	await _frames(2)
	var mob_c0 := Enemy.new()
	mob_c0.setup("shambler", {"health": 1.2, "armor": 1.2, "shield": 1.2}, 4.0, 0.0, false, "", null)
	mob_c0.max_pools["health"] = 999999.0
	mob_c0.pools["health"] = 999999.0
	mob_c0.position = Vector2(450, 480)
	mob_c0.target = Vector2(-2000, 480)
	run_c0.world.add_child(mob_c0)
	run_c0.enemies.append(mob_c0)
	var mob_c1 := Enemy.new()
	mob_c1.setup("shambler", {"health": 1.2, "armor": 1.2, "shield": 1.2}, 4.0, 0.0, false, "", null)
	mob_c1.max_pools["health"] = 999999.0
	mob_c1.pools["health"] = 999999.0
	mob_c1.position = Vector2(540, 490)
	mob_c1.target = Vector2(-2000, 490)
	run_c0.world.add_child(mob_c1)
	run_c0.enemies.append(mob_c1)
	await _frames(2)
	run_c0.arch_rules._apply_pair_mark(mob_c0, "fuel_ion", "fuel_hooch", 2, 1, "vapour_arc", 1.0, 0.0, false)
	run_c0.reaction_fx(mob_c0, "flashover", 1, "vapour_arc", "VAPOUR ARC!", "", "fuel_ion", 2)
	run_c0.reaction_link(mob_c0, mob_c1, "arc", 1, "vapour_arc", "fuel_ion")
	check(run_c0.fire_sim == null and mob_c0._rim != null and int(mob_c0._rim.get_shader_parameter("mark_kind")) == 4 and run_c0._classic_fx.size() == 2,
		"CLASSIC quality 0 preserves persistent Mark rims and spawns pixel reaction pops & links")
	run_c0.queue_free()
	await _frames(2)

	# 4. Regression check from v0.10.1 debug log: Hub.eb_waiting() and Hub._refresh() when detached from SceneTree
	var hub_node = load("res://scenes/hub.tscn").instantiate()
	add_child(hub_node)
	await _frames(2)
	remove_child(hub_node)
	var detached_wait: bool = hub_node.eb_waiting()
	hub_node._refresh()
	check(detached_wait == false, "Hub.eb_waiting() and Hub._refresh() safely handle detached null-viewport transition")
	hub_node.queue_free()
	await _frames(1)

	Settings.fire_quality = q0
	FireSim.auto_quality = auto0
	RunController.sim = sim0
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("fire_sim_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
