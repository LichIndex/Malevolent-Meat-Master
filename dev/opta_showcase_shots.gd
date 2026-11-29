extends Control
## Dev visual QA tool: captures live 1280x720 combat arena screenshots showcasing
## Option A Crunch-Ink Pigman, MEAT Truck, Chef Cat, Mutants, Bosses + Crowns,
## Grimdark Pixel Arenas, and Cone-Anchored FireSim across Rad Syrup, Hooch, and Lard.

var _out_dir := ""
var _step := 0
var _frames_left := 0
var _cur: RunController = null


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			_out_dir = a.substr(4)
	if _out_dir == "":
		_out_dir = "user://opta_shots"
	DirAccess.make_dir_recursive_absolute(_out_dir)

	GameState.save_path = "user://opta_shot_save.json"
	GameState.autosave = false
	GameState.new_game()
	var fuels := ["fuel_lard", "fuel_napalm", "fuel_thermite", "fuel_ion", "fuel_hooch", "fuel_rad", "fuel_fryer"]
	GameState.still_blueprints = fuels.duplicate()
	for i in mini(GameState.plots.size(), fuels.size()):
		GameState.plots[i] = {"open": true, "fuel": fuels[i], "level": 3, "tank_level": 2, "attach": [null, null, null, null]}
	var fan := GameState.make_item("nozzle_fan", 3, [])
	GameState.stash.append(fan)
	GameState.equip(fan["uid"])
	Settings.fire_quality = 3
	FireSim.auto_quality = false
	_start_step(0)


func _start_step(s: int) -> void:
	_step = s
	if _cur != null and is_instance_valid(_cur):
		_cur.queue_free()
		_cur = null
	match s:
		0:
			_spawn_combat("glow_crater", "fuel_rad", BossDB.body_art("glow_crater"), ["enemy_shambler_shield", "enemy_skitter_shield", "enemy_glowbag_shield", "enemy_scrapper_shield_alt"])
		1:
			_spawn_combat("neon_strip", "fuel_hooch", BossDB.body_art("neon_strip"), ["enemy_shambler_shield_alt", "enemy_skitter_alt", "enemy_glowbag_shield_alt", "enemy_scrapper_shield"])
		2:
			_spawn_combat("flesh_farms", "fuel_lard", BossDB.body_art("flesh_farms"), ["enemy_shambler_health", "enemy_skitter_health_alt", "enemy_glowbag_health", "enemy_scrapper_health"])
		_:
			get_tree().quit(0)


func _spawn_combat(dest: String, fuel: String, boss_art: String, mob_arts: Array) -> void:
	GameState.destination = dest
	GameState.plots[0] = {"open": true, "fuel": fuel, "level": 3, "tank_level": 2, "attach": [null, null, null, null]}
	GameState.tanks = [{"fuel": fuel, "mod": 0}]
	GameState.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	_cur = run
	add_child(run)
	run.player._mouse_aim = false
	run._spawn_timer = 999.0

	var boss := Enemy.new()
	boss.setup("hulk", {"health": 1.2, "armor": 1.2, "shield": 1.2}, 12.0, 0.0, true, "", null)
	boss.make_boss("OVERLORD", Color(1.0, 0.45, 0.25), {"health": 0.4, "armor": 0.3, "shield": 0.3}, 5.0, boss_art, "bosspiece_" + dest)
	boss.speed = 0.0
	for pl in Enemy.POOLS:
		boss.max_pools[pl] = 1.0e12
		boss.pools[pl] = 1.0e12
	boss.position = Vector2(1010, 575)
	boss.target = Vector2(1010, 575)
	run.world.add_child(boss)
	run.enemies.append(boss)

	var types := ["shambler", "skitter", "glowbag", "scrapper"]
	# Place two mutants directly inside the active cone (mid-cone x=545 & outer-cone x=705) + elite & boss!
	var spots := [Vector2(545, 555), Vector2(705, 520), Vector2(885, 540), Vector2(1135, 625)]
	for i in 4:
		var e := Enemy.new()
		e.setup(types[i], {"health": 1.2, "armor": 1.2, "shield": 1.2}, 8.0, 0.0, i == 2, String(mob_arts[i]), null)
		e.speed = 0.0
		for pl in Enemy.POOLS:
			if e.max_pools[pl] > 0.0:
				e.max_pools[pl] = 1.0e12
				e.pools[pl] = 1.0e12
		e.position = spots[i]
		e.target = spots[i]
		run.world.add_child(e)
		run.enemies.append(e)
	_frames_left = 75


func _process(_delta: float) -> void:
	if _cur != null and is_instance_valid(_cur) and _cur.player != null:
		_cur._spawn_timer = 999.0
		_cur.player.hp = Balance.PLAYER_MAX_HP
		_cur.player.thrower.heat = 0.0
		_cur.player.thrower.fuel[0] = float(_cur.player.thrower.tanks[0]["capacity"])
		_cur.player.thrower.bot_trigger = 1
		_cur.player.aim_deg = 0.0
		for e in _cur.enemies:
			if is_instance_valid(e):
				for pl in Enemy.POOLS:
					if e.max_pools[pl] > 0.0:
						e.pools[pl] = 1.0e12

	_frames_left -= 1
	if _frames_left <= 0:
		var names := ["combat_glow_crater", "combat_neon_strip", "combat_flesh_farms"]
		if _step < names.size():
			var img := get_viewport().get_texture().get_image()
			img.save_png(_out_dir.path_join(names[_step] + ".png"))
			print("CAPTURED: ", names[_step])
		_start_step(_step + 1)
