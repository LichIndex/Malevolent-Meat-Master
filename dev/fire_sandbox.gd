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
var run: RunController
var _ui: CanvasLayer
var _status_lbl: Label
var _buf_preview: TextureRect
var _cur_fuel := "fuel_lard"
var _cur_nozzle := "nozzle_fan_t4"
var _cur_quality := 3
var _cur_dest := "rust_flats"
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
	GameState.autosave = false
	GameState.save_path = "user://fire_sandbox_save.json"
	FireSim.auto_quality = false
	RunController.sim = false

	if shots_dir != "":
		DirAccess.make_dir_recursive_absolute(shots_dir)
		await _run_proof_suite()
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


func _rebuild_scene(extra_set := "") -> void:
	if is_instance_valid(run):
		run.queue_free()
		run = null
		await _frames(2)
	_held_mobs.clear()
	_walkers.clear()

	Settings.fire_quality = _cur_quality
	GameState.new_game()
	_open_all_fuels()
	GameState.destination = _cur_dest
	var nz := GameState.make_item(_cur_nozzle, 4, [])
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
	else:
		var ch := GameState.make_item("chassis_rack_t4", 4, [])
		GameState.stash.append(ch)
		GameState.equipped["chassis"] = ch["uid"]
		GameState.tanks = [{"fuel": _cur_fuel}]
	if extra_set == "hot_plate":
		var pieces: Array = SetDB.SETS["hot_plate"]["pieces"]
		for k in mini(4, pieces.size()):
			var pid := String(pieces[k])
			var sl := String(ItemDB.part_def(pid).get("slot", ""))
			if sl != "nozzle" and sl != "chassis":
				var sp := GameState.make_item(pid, 4, [])
				GameState.stash.append(sp)
				GameState.equipped[sl] = sp["uid"]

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
	_status_lbl.position = Vector2(14, 46)
	_ui.add_child(_status_lbl)


func _update_status() -> void:
	if _status_lbl != null:
		_status_lbl.text = "FIRESIM 2.0 SANDBOX  |  FUEL: %s  |  NOZZLE: %s  |  QUALITY: %d" % [
			"4-GATLING" if _gatling_on else _cur_fuel, _cur_nozzle, _cur_quality]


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
