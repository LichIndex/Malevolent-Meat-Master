extends Node
## Interactive FireSim 2.0 Sandbox & OpenGL Visual Proof Generator (Stage 1..3):
##   Interactive: godot --rendering-driver opengl3 --path . res://dev/fire_sandbox.tscn
##   Batch shots: godot --rendering-driver opengl3 --path . res://dev/fire_sandbox.tscn -- --shots=C:/out/dir

const ALL_FUELS := ["fuel_lard", "fuel_napalm", "fuel_thermite", "fuel_ion", "fuel_hooch", "fuel_rad", "fuel_fryer"]
const NOZZLES := [
	["LANCE 14°", "nozzle_lance_t4"],
	["BELL 24°", "nozzle_bell"],
	["FAN 46°", "nozzle_fan_t4"],
	["BLOOM 78°", "nozzle_bloom_t4"],
]

var shots_dir := ""
var shots_stage2_dir := ""
var shots_stage3_dir := ""
var run: RunController
var _ui: CanvasLayer
var _status_lbl: Label
var _matrix_panel: PanelContainer
var _buf_preview: TextureRect
var _cur_fuel := "fuel_lard"
var _cur_nozzle := "nozzle_fan_t4"
var _cur_quality := 3
var _cur_dest := "rust_flats"
var _cur_mode := "standard"
var _pair_tanks: Array = []
var _force_heat := -1.0
var _gatling_on := false
var _held_mobs: Array[Enemy] = []
var _walkers: Array[Enemy] = []


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--shots-stage2="):
			shots_stage2_dir = a.substr(15)
		elif a.begins_with("--shots-stage3="):
			shots_stage3_dir = a.substr(15)
	GameState.autosave = false
	GameState.save_path = "user://fire_sandbox_save.json"
	FireSim.auto_quality = false
	RunController.sim = false

	if shots_dir != "" or shots_stage2_dir != "" or shots_stage3_dir != "":
		if shots_dir != "":
			DirAccess.make_dir_recursive_absolute(shots_dir)
			await _run_proof_suite()
		if shots_stage2_dir != "":
			shots_dir = shots_stage2_dir
			DirAccess.make_dir_recursive_absolute(shots_dir)
			await _run_stage2_suite()
		if shots_stage3_dir != "":
			shots_dir = shots_stage3_dir
			DirAccess.make_dir_recursive_absolute(shots_dir)
			await _run_stage3_suite()
		if is_instance_valid(run):
			run.queue_free()
			run = null
			await _frames(2)
		if FileAccess.file_exists(ProjectSettings.globalize_path("user://fire_sandbox_save.json")):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("user://fire_sandbox_save.json"))
		get_tree().quit(0)
		return

	_build_ui()
	await _rebuild_scene()


func _open_all_fuels() -> void:
	for i in ALL_FUELS.size():
		var fid: String = ALL_FUELS[i]
		if fid != "fuel_lard":
			GameState.plots[i] = {"open": true, "fuel": fid, "level": 5, "tank_level": 5, "attach": [null, null, null, null]}


func _equip_set_4pc(set_id: String, skip_slots: Array = ["nozzle", "chassis"]) -> void:
	if not SetDB.SETS.has(set_id):
		return
	var pieces: Array = SetDB.SETS[set_id]["pieces"]
	var equipped_n := 0
	for pid_v in pieces:
		if equipped_n >= 4:
			break
		var pid := String(pid_v)
		var sl := String(ItemDB.part_def(pid).get("slot", ""))
		if sl != "" and not skip_slots.has(sl):
			var sp := GameState.make_item(pid, 4, [])
			GameState.stash.append(sp)
			GameState.equipped[sl] = sp["uid"]
			equipped_n += 1


func _rebuild_scene(extra_set := "") -> void:
	if is_instance_valid(run):
		run.queue_free()
		run = null
		await _frames(2)
	_held_mobs.clear()
	_walkers.clear()
	_force_heat = -1.0

	Settings.fire_quality = _cur_quality
	GameState.new_game()
	_open_all_fuels()
	GameState.destination = _cur_dest
	var use_nozzle := "nozzle_lance_t4" if _cur_mode == "lance" else ("nozzle_bloom_t4" if _cur_mode == "mist" else _cur_nozzle)
	var nz := GameState.make_item(use_nozzle, 4, [])
	var ln := GameState.make_item("line_gusher_t4", 4, [])
	var pm := GameState.make_item("pump_booster_t4", 4, [])
	GameState.stash.append_array([nz, ln, pm])
	GameState.equipped["nozzle"] = nz["uid"]
	GameState.equipped["line"] = ln["uid"]
	GameState.equipped["pump"] = pm["uid"]
	if _gatling_on:
		var gd := GameState.make_item("key_gatling_drum", 4, [])
		GameState.stash.append(gd)
		GameState.equipped["chassis"] = gd["uid"]
		GameState.tanks = [{"fuel": "fuel_napalm"}, {"fuel": "fuel_thermite"}, {"fuel": "fuel_ion"}, {"fuel": "fuel_hooch"}]
	elif not _pair_tanks.is_empty():
		var ch_p := GameState.make_item("chassis_rack_t4", 4, [])
		GameState.stash.append(ch_p)
		GameState.equipped["chassis"] = ch_p["uid"]
		GameState.tanks = []
		for pf in _pair_tanks:
			GameState.tanks.append({"fuel": String(pf)})
	elif _cur_mode == "swap":
		var ch_s := GameState.make_item("chassis_carousel_t4", 4, [])
		GameState.stash.append(ch_s)
		GameState.equipped["chassis"] = ch_s["uid"]
		var second_f := "fuel_hooch" if _cur_fuel != "fuel_hooch" else "fuel_napalm"
		GameState.tanks = [{"fuel": _cur_fuel}, {"fuel": second_f}]
	else:
		var ch := GameState.make_item("chassis_rack_t4", 4, [])
		GameState.stash.append(ch)
		GameState.equipped["chassis"] = ch["uid"]
		GameState.tanks = [{"fuel": _cur_fuel}]

	if extra_set != "":
		_equip_set_4pc(extra_set)
	match _cur_mode:
		"lance":
			_equip_set_4pc("meltdown")
		"mist":
			var km := GameState.make_item("key_mist", 4, [])
			GameState.stash.append(km)
			GameState.equipped["shroud"] = km["uid"]
		"flash":
			_equip_set_4pc("last_call", ["nozzle", "chassis", "igniter"])
			var kf := GameState.make_item("key_flashpoint", 4, [])
			GameState.stash.append(kf)
			GameState.equipped["igniter"] = kf["uid"]
		"cryo":
			_equip_set_4pc("freezer", ["nozzle", "chassis", "igniter"])
			var kc := GameState.make_item("key_cryo_tap", 4, [])
			GameState.stash.append(kc)
			GameState.equipped["igniter"] = kc["uid"]
		"redline":
			_equip_set_4pc("boiler_room")
			_force_heat = 0.92
		"swap":
			_equip_set_4pc("bandolier")

	GameState.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	# Keep pig immortal & fuel infinite in sandbox
	run._spawn_timer = 9999.0
	for old in run.enemies.duplicate():
		old.vanish()
	run.enemies.clear()
	run.player._mouse_aim = shots_dir == ""
	run.player.aim_deg = -3.0
	run.player.rig.set_aim(deg_to_rad(run.player.aim_deg))
	run.player.thrower.bot_trigger = 1
	_spawn_demo_targets()
	_update_status()


func _spawn_demo_targets() -> void:
	if not is_instance_valid(run):
		return
	var mz := run.player.muzzle_position()
	# 1. Front shielded mutant directly in stream to demonstrate active energy-shield bow-shock + ~60% through-flow
	var e_sh := Enemy.new()
	e_sh.setup("glowbag", run.growth, 10.0, 0.0, true, EnemyDB.pick_art("glowbag", run.spawn_rng, "shield"), run.jitter_rng)
	e_sh.max_pools = {"shield": 999999.0, "armor": 0.0, "health": 999999.0}
	e_sh.pools = {"shield": 999999.0, "armor": 0.0, "health": 999999.0}
	e_sh.position = Vector2(mz.x + 205.0, mz.y + 12.0)
	e_sh.target = e_sh.position + Vector2(-3000.0, 0.0)
	run.world.add_child(e_sh)
	run.enemies.append(e_sh)
	_held_mobs.append(e_sh)

	# 2. Mid-range unshielded armored hulk behind/beside to show stream wrap wake + ENEMY_VEIL silhouette clarity
	var e_hk := Enemy.new()
	e_hk.setup("hulk", run.growth, 12.0, 0.0, true, EnemyDB.pick_art("hulk", run.spawn_rng, "armor"), run.jitter_rng)
	e_hk.max_pools = {"shield": 0.0, "armor": 999999.0, "health": 999999.0}
	e_hk.pools = {"shield": 0.0, "armor": 999999.0, "health": 999999.0}
	e_hk.position = Vector2(mz.x + 355.0, mz.y - 6.0)
	e_hk.target = e_hk.position + Vector2(-3000.0, 0.0)
	run.world.add_child(e_hk)
	run.enemies.append(e_hk)
	_held_mobs.append(e_hk)

	# 3. Walking mutants trudging across open-road ground hazards & puddles into the flame
	for i in 2:
		var ew := Enemy.new()
		ew.setup("shambler", run.growth, 8.0, 0.85, false, EnemyDB.pick_art("shambler", run.spawn_rng, "health"), run.jitter_rng)
		ew.max_pools = {"shield": 0.0, "armor": 0.0, "health": 999999.0}
		ew.pools = {"shield": 0.0, "armor": 0.0, "health": 999999.0}
		ew.position = Vector2(mz.x + 485.0 + i * 115.0, mz.y + 72.0 + i * 16.0)
		ew.target = Vector2(mz.x + 120.0, ew.position.y)
		run.world.add_child(ew)
		run.enemies.append(ew)
		_walkers.append(ew)


func _process(_delta: float) -> void:
	if not is_instance_valid(run) or run.player == null:
		return
	var th := run.player.thrower
	for i in th.fuel.size():
		th.fuel[i] = float(th.tanks[i]["capacity"])
	if _force_heat >= 0.0:
		th.heat = th.heat_cap * _force_heat
	else:
		th.heat = minf(th.heat, th.heat_cap * 0.45)
	run.player.hp = 10
	for m in _held_mobs:
		if is_instance_valid(m) and not m.dead:
			m.pools["health"] = 999999.0
			if float(m.max_pools["shield"]) > 0.0:
				m.pools["shield"] = 999999.0
	for w in _walkers:
		if is_instance_valid(w) and not w.dead:
			w.pools["health"] = 999999.0
			if w.position.x < run.player.muzzle_position().x + 120.0:
				w.position.x = run.player.muzzle_position().x + 470.0


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 90
	add_child(_ui)
	var dock := PanelContainer.new()
	dock.theme = UITheme.get_theme()
	dock.position = Vector2(276, 616)
	_ui.add_child(dock)
	var dock_vb := VBoxContainer.new()
	dock_vb.add_theme_constant_override("separation", 4)
	dock.add_child(dock_vb)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 5)
	dock_vb.add_child(bar)

	for fid in ALL_FUELS:
		var b := UITheme.button(fid.trim_prefix("fuel_").to_upper())
		b.custom_minimum_size = Vector2(78, 30)
		b.add_theme_font_size_override("font_size", 13)
		b.pressed.connect(func():
			_gatling_on = false
			_cur_fuel = fid
			_rebuild_scene())
		bar.add_child(b)

	var gb := UITheme.button("4-GATLING")
	gb.custom_minimum_size = Vector2(92, 30)
	gb.add_theme_font_size_override("font_size", 13)
	gb.pressed.connect(func():
		_gatling_on = true
		_rebuild_scene())
	bar.add_child(gb)

	for nz in NOZZLES:
		var nb := UITheme.button(String(nz[0]))
		nb.custom_minimum_size = Vector2(88, 30)
		nb.add_theme_font_size_override("font_size", 13)
		nb.pressed.connect(func():
			_cur_nozzle = String(nz[1])
			_rebuild_scene())
		bar.add_child(nb)

	var hb := UITheme.button("SPAWN HAZARD")
	hb.custom_minimum_size = Vector2(114, 30)
	hb.add_theme_font_size_override("font_size", 13)
	hb.pressed.connect(func():
		if is_instance_valid(run):
			var mz := run.player.muzzle_position()
			run.effects.add_area(Vector2(mz.x + 280.0, mz.y + 58.0), 85.0, 0, 4, 8.0, FuelDB.color_of(_cur_fuel), true))
	bar.add_child(hb)

	_status_lbl = UITheme.label("", 15, UITheme.ACCENT)
	_status_lbl.position = Vector2(14, 82)
	_ui.add_child(_status_lbl)

	var bar2 := HBoxContainer.new()
	bar2.add_theme_constant_override("separation", 5)
	dock_vb.add_child(bar2)
	_status_lbl.position = Vector2(280, 596)
	var modes := [
		["STANDARD", "standard"],
		["LANCE SEAR", "lance"],
		["HANGING MIST", "mist"],
		["FLASH PULSE", "flash"],
		["CRYO FROST", "cryo"],
		["REDLINER 92%", "redline"],
		["SWAP WAVE", "swap"],
	]
	for md in modes:
		var mb := UITheme.button(String(md[0]))
		mb.custom_minimum_size = Vector2(104, 30)
		mb.add_theme_font_size_override("font_size", 13)
		mb.pressed.connect(func():
			_gatling_on = false
			_cur_mode = String(md[1])
			_rebuild_scene())
		bar2.add_child(mb)
	var swb := UITheme.button("SWAP TANK NOW")
	swb.custom_minimum_size = Vector2(122, 30)
	swb.add_theme_font_size_override("font_size", 13)
	swb.pressed.connect(func():
		if is_instance_valid(run) and run.player != null and run.player.thrower.tanks.size() > 1:
			var nxt := (run.player.thrower.active + 1) % run.player.thrower.tanks.size()
			run.player.thrower.swap_to(nxt))
	bar2.add_child(swb)

	var mxb := UITheme.button("7x7 REACTIONS")
	mxb.custom_minimum_size = Vector2(124, 30)
	mxb.add_theme_font_size_override("font_size", 13)
	mxb.pressed.connect(func():
		if _matrix_panel != null:
			_matrix_panel.visible = not _matrix_panel.visible)
	bar2.add_child(mxb)
	_build_reaction_matrix()


func _build_reaction_matrix() -> void:
	_matrix_panel = PanelContainer.new()
	_matrix_panel.theme = UITheme.get_theme()
	_matrix_panel.position = Vector2(548, 128)
	_matrix_panel.visible = false
	_ui.add_child(_matrix_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	_matrix_panel.add_child(vb)
	var hdr := UITheme.label("7x7 FUEL REACTION MATRIX  (ROWS = BURNING MARK fa  ·  COLS = LANDING POP fb  ·  DIAG = SOLO MARK)", 11, UITheme.ACCENT)
	vb.add_child(hdr)
	var grid_c := GridContainer.new()
	grid_c.columns = 8
	grid_c.add_theme_constant_override("h_separation", 3)
	grid_c.add_theme_constant_override("v_separation", 3)
	vb.add_child(grid_c)
	grid_c.add_child(UITheme.label("fa \\ fb", 11, Color("b8a898")))
	for fb_h in ALL_FUELS:
		var lbl := UITheme.label(String(fb_h).trim_prefix("fuel_").to_upper(), 11, FuelDB.color_of(fb_h).lightened(0.25))
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid_c.add_child(lbl)
	for fa in ALL_FUELS:
		var rlbl := UITheme.label(String(fa).trim_prefix("fuel_").to_upper(), 11, FuelDB.color_of(fa).lightened(0.25))
		grid_c.add_child(rlbl)
		for fb in ALL_FUELS:
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(88, 24)
			btn.add_theme_font_size_override("font_size", 10)
			if fa == fb:
				var mk: Dictionary = ReactionVisualDB.mark_info(fa)
				btn.text = "MARK: %s" % String(mk.get("pip", "MRK"))
				btn.modulate = Color(mk.get("color", Color.WHITE)).lightened(0.25)
				btn.pressed.connect(func(): _trigger_solo_mark(fa))
			else:
				var info: Dictionary = RunArchRules.PAIRS_42.get(fa + ">" + fb, {})
				btn.text = String(info.get("name", "?")).trim_suffix("!")
				btn.tooltip_text = "%s\n%s" % [String(info.get("name", "")), String(info.get("says", ""))]
				btn.modulate = FuelDB.color_of(fb).lightened(0.32)
				btn.pressed.connect(func(): trigger_pair_reaction(fa, fb))
			grid_c.add_child(btn)


func _trigger_solo_mark(fa: String) -> void:
	if not is_instance_valid(run) or run.arch_rules == null:
		return
	for e in run.enemies:
		if not e.dead:
			run.arch_rules._apply_pair_mark(e, fa, fa, 0, 0, "solo_" + fa, 1.2, e.local_clock(run.clock), false)


func trigger_pair_reaction(fa: String, fb: String, on_all := false) -> void:
	if not is_instance_valid(run) or run.lo["tanks"].size() < 2 or String(run.lo["tanks"][0]["fuel"]) != fa or String(run.lo["tanks"][1]["fuel"]) != fb:
		_gatling_on = false
		_pair_tanks = [fa, fb]
		await _rebuild_scene()
	var targets: Array = []
	if on_all:
		for e in run.enemies:
			if not e.dead:
				targets.append(e)
	elif not _held_mobs.is_empty():
		targets.append(_held_mobs[0])
		if _held_mobs.size() > 1:
			targets.append(_held_mobs[1])
	var pa: Dictionary = run.lo["tanks"][0]
	var pb: Dictionary = run.lo["tanks"][1]
	for t_e in targets:
		var e: Enemy = t_e
		if not is_instance_valid(e) or e.dead:
			continue
		var lc := e.local_clock(run.clock)
		e.burns.clear()
		e.react_t.clear()
		e.add_stacks(0, float(pa["dmg"]), 28, lc + float(pa["burn"]), lc - 1.5)
		e.last_fuel = fa
		e.add_stacks(1, float(pb["dmg"]), 8, lc + float(pb["burn"]), lc)
		run.reactions.landed(e, 1)


func _update_status() -> void:
	if _status_lbl != null:
		_status_lbl.text = "FIRESIM 2.0 SANDBOX  |  FUEL: %s  |  MODE: %s  |  NOZZLE: %s  |  QUALITY: %d" % [
			"4-GATLING" if _gatling_on else _cur_fuel, _cur_mode.to_upper(), _cur_nozzle, _cur_quality]


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var p := shots_dir.path_join(name + ".png")
	img.save_png(p)
	print("saved ", p, " ", img.get_size())


func _run_proof_suite() -> void:
	# Hide HUD clutter slightly? Keep normal run HUD so we verify real in-game readability!
	# 1. Napalm Gel + Body/Shield Wake + 3:1 Tar Ground Puddles & Footsteps + Pulsed Hazard Zone
	_gatling_on = false
	_cur_fuel = "fuel_napalm"
	_cur_nozzle = "nozzle_fan_t4"
	_cur_quality = 3
	_cur_dest = "flesh_farms"
	await _rebuild_scene("hot_plate")
	var mz := run.player.muzzle_position()
	run.effects.add_area(Vector2(mz.x + 310.0, mz.y + 78.0), 88.0, 0, 4, 12.0, FuelDB.color_of("fuel_napalm"), true)
	run.effects.add_area(Vector2(mz.x + 560.0, mz.y + 82.0), 96.0, 0, 4, 12.0, FuelDB.color_of("fuel_napalm"), true)
	await _frames(90)
	await _capture("stage1_napalm_wakes_and_ground")

	# 2. Rocket Hooch Supersonic Mach Diamonds + Shield Bow-Shock + Crisp Silhouette Parting
	_cur_fuel = "fuel_hooch"
	_cur_nozzle = "nozzle_fan_t4"
	_cur_dest = "neon_strip"
	await _rebuild_scene()
	await _frames(75)
	await _capture("stage1_hooch_mach_and_shield_bowshock")

	# 3. Rad Syrup Negative-Buoyancy Cherenkov Sludge + Pulsing 3:1 Fallout Pools & Footprints
	_cur_fuel = "fuel_rad"
	_cur_nozzle = "nozzle_bloom_t4"
	_cur_dest = "glow_crater"
	await _rebuild_scene()
	mz = run.player.muzzle_position()
	run.effects.add_area(Vector2(mz.x + 330.0, mz.y + 80.0), 90.0, 0, 4, 12.0, FuelDB.color_of("fuel_rad"), true)
	run.effects.add_area(Vector2(mz.x + 565.0, mz.y + 84.0), 98.0, 0, 4, 12.0, FuelDB.color_of("fuel_rad"), true)
	await _frames(90)
	await _capture("stage1_rad_sludge_and_fallout_pools")

	# 4. 4-Fuel Helical Gatling Braid + Un-Normalized Collision Seams + Radiance Cascades
	_gatling_on = true
	_cur_nozzle = "nozzle_bloom_t4"
	_cur_dest = "rust_flats"
	await _rebuild_scene()
	await _frames(80)
	await _capture("stage1_gatling_braid_and_cascades")


func _run_stage2_suite() -> void:
	_cur_quality = 3
	_gatling_on = false

	# 1. Lance / Meltdown Spire: Collimated molten-iron needle + bright Focal Tip-Sear flare across outer 54%-98% reach
	_cur_mode = "lance"
	_cur_fuel = "fuel_thermite"
	_cur_nozzle = "nozzle_lance_t4"
	_cur_dest = "tank_graveyard"
	await _rebuild_scene()
	run.player.aim_deg = 1.0
	run.player.rig.set_aim(deg_to_rad(run.player.aim_deg))
	await _frames(75)
	await _capture("stage2_lance_meltdown_tip_sear")

	# 2. Cryo / Walk-In Freezer + Cryo Tap: Rendered Lard keeps amber grease core while 1-cell rim & smoke crystallize into cyan rime
	_cur_mode = "cryo"
	_cur_fuel = "fuel_lard"
	_cur_nozzle = "nozzle_fan_t4"
	_cur_dest = "cold_storage"
	if not WorldDB.DESTINATIONS.has(_cur_dest):
		_cur_dest = "sewer_delta"
	await _rebuild_scene()
	var mz := run.player.muzzle_position()
	run.effects.add_area(Vector2(mz.x + 540.0, mz.y + 80.0), 92.0, 0, 4, 12.0, FuelDB.color_of("fuel_lard"), true)
	await _frames(85)
	await _capture("stage2_cryo_frost_and_rime")

	# 3. Hanging Mist + Flashpoint Shock-Pulses: Swept 2-second suspended aerosol mist corridor + curved shock-pulse bow-waves
	_cur_mode = "mist"
	_cur_fuel = "fuel_fryer"
	_cur_nozzle = "nozzle_bloom_t4"
	_cur_dest = "junk_bazaar"
	await _rebuild_scene()
	# Sweep upward then settle downward so Hanging Mist leaves a visible 2s shimmering corridor above while firing below, plus launch shock-pulses!
	run.player.aim_deg = -18.0
	run.player.rig.set_aim(deg_to_rad(run.player.aim_deg))
	await _frames(32)
	run.player.aim_deg = 4.0
	run.player.rig.set_aim(deg_to_rad(run.player.aim_deg))
	await _frames(26)
	run.fire_sim.launch_pulse(1.15, 1.0)
	await _frames(10)
	run.fire_sim.launch_pulse(1.05, 1.0)
	await _frames(6)
	await _capture("stage2_mist_and_flash_pulses")

	# 4. Redliner Overpressure (92% heat Boiler Room) + Live Tank-Swap Colliding Wavefront (Napalm -> Hooch)
	_cur_mode = "swap"
	_cur_fuel = "fuel_napalm"
	_cur_nozzle = "nozzle_fan_t4"
	_cur_dest = "rust_flats"
	await _rebuild_scene("boiler_room")
	_force_heat = 0.93
	await _frames(55)
	run.player.thrower.swap_to(1) # Swap from Swamp Napalm -> Rocket Hooch mid-stream!
	await _frames(14)
	await _capture("stage2_redliner_and_swap_wavefront")


func _run_stage3_suite() -> void:
	_cur_quality = 3
	_gatling_on = false
	_cur_mode = "standard"
	_pair_tanks.clear()

	# 1. Lineup of ALL 7 Persistent Mutant Marks side-by-side (0% interior obscuration + 1-2px rims + peripheral FX + HP-bar pips!)
	_cur_fuel = "fuel_lard"
	_cur_nozzle = "nozzle_bell"
	_cur_dest = "tank_graveyard"
	await _rebuild_scene()
	run.player.thrower.bot_trigger = 0
	for old_e in run.enemies.duplicate():
		old_e.vanish()
	run.enemies.clear()
	_held_mobs.clear()
	_walkers.clear()
	await _frames(2)
	var roster_7 := ["shambler", "scrapper", "hulk", "glowbag", "skitter", "scrapper", "shambler"]
	for i in ALL_FUELS.size():
		var fid := String(ALL_FUELS[i])
		var tid := String(roster_7[i])
		var em := Enemy.new()
		em.setup(tid, run.growth, 8.0, 0.0, i == 2 or i == 3, EnemyDB.pick_art(tid, run.spawn_rng, "armor" if i % 2 == 1 else "balanced"), run.jitter_rng)
		em.max_pools = {"shield": 120.0 if i == 3 else 0.0, "armor": 120.0 if i in [1, 2, 5] else 0.0, "health": 999999.0}
		em.pools = em.max_pools.duplicate()
		em.position = Vector2(280.0 + float(i) * 145.0, 495.0 + float(i % 2) * 58.0)
		em.target = em.position + Vector2(-3000.0, 0.0)
		run.world.add_child(em)
		run.enemies.append(em)
		_held_mobs.append(em)
		var lc := em.local_clock(run.clock)
		em.add_stacks(0, 10.0, 26, lc + 8.0, lc)
		run.arch_rules._apply_pair_mark(em, fid, fid, 0, 0, "showcase_" + fid, 1.25, lc, false)
	await _frames(18)
	await _capture("stage3_all_7_persistent_marks")

	# 2. Directional Shaped-Charge Cone (Thermite > Hooch: BREACHING CHARGE!) + Dual X-Shatter Cross (Thermite > Ion: THERMAL SHOCK!)
	_cur_dest = "neon_strip"
	_pair_tanks = ["fuel_thermite", "fuel_hooch", "fuel_ion"]
	_cur_nozzle = "nozzle_bell"
	await _rebuild_scene()
	run.player.thrower.bot_trigger = 1
	await _frames(35)
	if _held_mobs.size() >= 2:
		var e0 := _held_mobs[0]
		var e1 := _held_mobs[1]
		var lc0 := e0.local_clock(run.clock)
		e0.burns.clear()
		e0.react_t.clear()
		e0.add_stacks(0, 12.0, 30, lc0 + 6.0, lc0)
		e0.last_fuel = "fuel_thermite"
		run.reactions.landed(e0, 2) # Thermite > Ion: THERMAL SHOCK! (X-shatter cross on front shielded elite)
		var lc1 := e1.local_clock(run.clock)
		e1.burns.clear()
		e1.react_t.clear()
		e1.add_stacks(0, 12.0, 35, lc1 + 6.0, lc1)
		e1.last_fuel = "fuel_thermite"
		run.reactions.landed(e1, 1) # Thermite > Hooch: BREACHING CHARGE! (directional shaped-charge cone on Hulk!)
	await _frames(4)
	await _capture("stage3_shaped_charge_and_x_shatter")

	# 3. Universal Neighbour Links: Live Wire ground grease-arcs + Isotope Arc bolts + Inferno napalm arcs across the pack!
	_cur_dest = "glow_crater"
	_pair_tanks = ["fuel_lard", "fuel_ion", "fuel_napalm", "fuel_hooch"]
	_cur_nozzle = "nozzle_fan_t4"
	await _rebuild_scene()
	await _frames(35)
	for e_all in run.enemies:
		if not e_all.dead:
			var lca := e_all.local_clock(run.clock)
			e_all.add_stacks(0, 10.0, 24, lca + 6.0, lca)
			e_all.add_stacks(2, 10.0, 24, lca + 6.0, lca)
	if _held_mobs.size() >= 2:
		_held_mobs[0].react_t.clear()
		_held_mobs[0].last_fuel = "fuel_lard"
		run.reactions.landed(_held_mobs[0], 1) # Lard > Ion: LIVE WIRE! across greased pack!
		_held_mobs[1].react_t.clear()
		_held_mobs[1].last_fuel = "fuel_napalm"
		run.reactions.landed(_held_mobs[1], 3) # Napalm > Hooch: INFERNO! flinging burning napalm globs!
	await _frames(3)
	await _capture("stage3_arc_chains_and_spatter_links")

	# 4. Interactive 7x7 Clickable Reaction Matrix UI + Crowd-Cascade Throttled Multi-Target Flambé!
	_cur_dest = "rust_flats"
	_pair_tanks = ["fuel_fryer", "fuel_hooch"]
	_cur_nozzle = "nozzle_fan_t4"
	await _rebuild_scene()
	if _ui == null:
		_build_ui()
	_matrix_panel.visible = true
	await _frames(35)
	for e_f in run.enemies:
		if not e_f.dead:
			var lcf := e_f.local_clock(run.clock)
			e_f.add_stacks(0, 12.0, 25, lcf + 6.0, lcf)
	await trigger_pair_reaction("fuel_fryer", "fuel_hooch", true) # Multi-mutant FLAMBÉ! with <0.35s crowd throttle!
	await _frames(4)
	await _capture("stage3_matrix_ui_and_crowd_throttle")
	_matrix_panel.visible = false
