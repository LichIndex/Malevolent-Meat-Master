extends Node
## v0.9.4 dev tool: a screenshot of each fuel reaction's look in the fire (LIVE ULTRA), for a check
## by eye. Needs a display:
##   godot --path . --rendering-driver opengl3 res://dev/reaction_shot.tscn -- out=/abs/dir [delay=0.12]
## Writes <shot>.png (the whole screen, `delay` s after the reaction) and shots.json (each shot's
## mutant on screen, for cropping).

const SAVE := "user://reaction_shot_save.json"
## [shot, the run's four fuels, the fuel burning, the fuel that lands, mutants nearby]
const SHOTS := [
	["burnoff_tar", ["fuel_lard", "fuel_thermite", "fuel_ion", "fuel_napalm"], "fuel_napalm", "fuel_lard", 0],
	["spatter", ["fuel_lard", "fuel_thermite", "fuel_ion", "fuel_napalm"], "fuel_lard", "fuel_thermite", 1],
	["breach_shock", ["fuel_lard", "fuel_thermite", "fuel_ion", "fuel_napalm"], "fuel_thermite", "fuel_ion", 0],
	["jolt", ["fuel_lard", "fuel_thermite", "fuel_ion", "fuel_napalm"], "fuel_ion", "fuel_lard", 0],
	["flashover", ["fuel_hooch", "fuel_rad", "fuel_fryer", "fuel_napalm"], "fuel_hooch", "fuel_fryer", 0],
	["inferno", ["fuel_hooch", "fuel_rad", "fuel_fryer", "fuel_napalm"], "fuel_hooch", "fuel_napalm", 3],
	["fallout", ["fuel_hooch", "fuel_rad", "fuel_fryer", "fuel_napalm"], "fuel_rad", "fuel_fryer", 0],
	["hot_oil", ["fuel_hooch", "fuel_rad", "fuel_fryer", "fuel_napalm"], "fuel_fryer", "fuel_hooch", 0],
	["arc", ["fuel_ion", "fuel_rad", "fuel_lard", "fuel_napalm"], "fuel_ion", "fuel_rad", 1],
]
const AT := Vector2(820, 430)

var out := "user://"
var delay := 0.12
var run: RunController
var keep := {}
var info := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
		elif a.begins_with("delay="):
			delay = float(a.substr(6))
	Settings.fire_quality = 3
	FireSim.auto_quality = false
	var G := GameState
	G.save_path = SAVE
	G.slot_base = SAVE
	G.autosave = false
	Tuning.set_value("bosses", 0.0)
	var fuels: Array = []
	for s in SHOTS:
		if s[1] != fuels:
			if run:
				run.queue_free()
				await _frames(2)
			fuels = s[1]
			await _start(fuels)
		await _shot(s)
	Tuning.reset("bosses")
	var f := FileAccess.open(out.path_join("shots.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()
	print("REACTION SHOTS DONE")
	get_tree().quit()


func _process(_d: float) -> void:
	if run and is_instance_valid(run):
		for e in run.enemies.duplicate():
			if not keep.has(e):
				e.vanish()
				run.enemies.erase(e)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _start(fuels: Array) -> void:
	var G := GameState
	G.new_game()
	var rk := G.make_item("chassis_rack_t4", 4, [])
	G.stash.append(rk)
	G.equip(rk["uid"])
	for i in G.tanks.size():
		var fid: String = fuels[i % fuels.size()]
		if not G.fuel_built(fid):
			if not G.still_blueprints.has(fid):
				G.still_blueprints.append(fid)
			for p in G.plots:
				if p["fuel"] == "":
					p["open"] = true
					p["fuel"] = fid
					p["level"] = 1
					break
		G.set_tank_fuel(i, fid)
	RunController.sim = false
	RunController.sim_start_threat = 0.0
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(20)


func _key(fid: String) -> int:
	var tanks: Array = run.lo["tanks"]
	for i in tanks.size():
		if String(tanks[i]["fuel"]) == fid:
			return i
	return -1


func _mutant(pos: Vector2) -> Enemy:
	var e := Enemy.new()
	e.setup(EnemyDB.TYPES.keys()[0], {"health": 1.17, "armor": 1.17, "shield": 1.17}, 10.0, 0.0, false, "", null)
	for p in Enemy.POOLS:
		e.max_pools[p] = 50000.0
		e.pools[p] = 50000.0
	e.position = pos
	e.target = pos + Vector2(-3000, 0)   # (a mutant at its target hits the truck and goes)
	keep[e] = true
	run.world.add_child(e)
	run.enemies.append(e)
	return e


func _land(e: Enemy, fid: String, n := 20) -> void:
	var k := _key(fid)
	var prof: Dictionary = run.lo["tanks"][k]
	var lc := e.local_clock(run.clock)
	e.add_stacks(k, float(prof["dmg"]), n, lc + float(prof["burn"]), lc)
	run.reactions.landed(e, k)


func _shot(s: Array) -> void:
	for e in keep.keys():
		if is_instance_valid(e):
			(e as Enemy).vanish()
			run.enemies.erase(e)
	keep = {}
	await _frames(30)
	var e := _mutant(AT)
	for i in int(s[4]):
		_mutant(AT + Vector2(90, -60 + 60 * i))
	await _frames(4)
	_land(e, s[2])
	await get_tree().create_timer(0.6).timeout
	run.clock += 1.0
	_land(e, s[3])
	await get_tree().create_timer(delay).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(String(s[0]) + ".png"))
	var sp: Vector2 = e.get_global_transform_with_canvas().origin
	info[s[0]] = {"x": sp.x, "y": sp.y, "w": img.get_width(), "h": img.get_height(), "counts": run.reactions.counts.duplicate()}
	run.reactions.counts = {}
