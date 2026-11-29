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
var run: RunController
var _ui: CanvasLayer
var _status_lbl: Label
var _buf_preview: TextureRect
var _cur_fuel := "fuel_lard"
var _cur_nozzle := "nozzle_fan_t4"
var _cur_quality := 3
var _cur_dest := "rust_flats"
var _cur_mode := "standard"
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
	GameState.autosave = false
	GameState.save_path = "user://fire_sandbox_save.json"
	FireSim.auto_quality = false
	RunController.sim = false

	if shots_dir != "" or shots_stage2_dir != "":
		if shots_dir != "":
			DirAccess.make_dir_recursive_absolute(shots_dir)
			await _run_proof_suite()
		if shots_stage2_dir != "":
			shots_dir = shots_stage2_dir
			DirAccess.make_dir_recursive_absolute(shots_dir)
			await _run_stage2_suite()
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
	var bar := HBoxContainer.new()
	bar.position = Vector2(12, 10)
	bar.add_theme_constant_override("separation", 6)
	_ui.add_child(bar)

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
	bar2.position = Vector2(12, 44)
	bar2.add_theme_constant_override("separation", 6)
	_ui.add_child(bar2)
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
