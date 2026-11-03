extends Node
## Headless smoke test: a bot plays a run, extracts and checks the haul was
## banked. Writes to user://test_save.json, never the real save.
##   godot --headless --fixed-fps 60 res://tests/smoke_test.tscn -- [strong] [noextract] [dest=rust_flats]

var run: RunController
var t := 0.0
var next_report := 0.0
var extract_at := 75.0
var done := false
var _wall := 0
var args: PackedStringArray
var shot_dir := ""
var shot_times := [8.0, 45.0, 120.0]


func _ready() -> void:
	GameState.save_path = "user://test_save.json"
	GameState.new_game()
	args = OS.get_cmdline_user_args()
	var beh := "spread"
	for a in args:
		if a.begins_with("beh="):
			beh = a.substr(4)
	if "strong" in args:
		for b in ["line_gusher_t2", "nozzle_fan_t1", "chassis_carousel_t2", "pump_booster_t3", "igniter_smoulder_t3", "filter_distiller_t3", "shroud_insulated_t3"]:
			var it := GameState.make_item(b, 4, [{"id": "sticky", "value": 0.3}], beh)
			GameState.stash.append(it)
			GameState.equip(it["uid"])
		GameState.plots[1]["fuel"] = "fuel_thermite"
		GameState.plots[1]["level"] = 4
		GameState.plots[0]["level"] = 6
		GameState.plots[0]["tank_level"] = 4
		GameState.set_tank_fuel(1, "fuel_thermite")
		GameState.armor_id = "armor_fridge"
	for a in args:
		if a.begins_with("set="):        # wear every piece of a set, e.g. set=grease
			var sid := a.substr(4)
			for pid in SetDB.SETS[sid]["pieces"]:
				var sp := GameState.make_item(pid, 4, [])
				GameState.stash.append(sp)
				GameState.equip(sp["uid"])
			var sf: String = SetDB.SETS[sid]["fuel"]
			if sf != "" and not GameState.fuel_built(sf):
				GameState.plots[1]["fuel"] = sf
				GameState.plots[1]["level"] = 4
			if sf != "":
				GameState.set_tank_fuel(0, sf)
	if "noextract" in args:
		extract_at = 99999.0
	for a in args:
		if a.begins_with("dest="):
			GameState.destination = a.substr(5)
		if a.begins_with("shots="):
			shot_dir = a.substr(6)
		if a.begins_with("extract="):
			extract_at = float(a.substr(8))
	# a sauced batch in the smoker so cooking is exercised
	GameState.raw_meat = [{"cut": "ribs", "qty": 12, "value": 7.0, "fresh": 1.0}]
	GameState.sauces = [{"recipe": "basic_rub", "taste": [3.0, 0.0, 2.0], "portions": 10, "value_mult": 1.0}]
	GameState.apply_sauce(0)
	GameState.prepare_run()
	var lo := GameState.compute_loadout()
	print("loadout flow=%.1f tanks=%d cone=%d range=%d heat_cap=%d peak_dps=%d smoker=%d" % [
		lo["flow"], lo["tanks"].size(), int(lo["cone"]), int(lo["range"]), int(lo["heat_cap"]), int(lo["peak_dps"]), GameState.smoker_count()])
	for prof in lo["tanks"]:
		print("  tank %s: %s" % [prof["name"], EffectMechanics.describe(prof["behaviors"])])
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)


func _process(delta: float) -> void:
	if done:
		return
	if _wall == 0:
		_wall = Time.get_ticks_msec()
	t += delta
	var p: Player = run.player
	if p and p.alive and run.state <= RunController.State.EXTRACTING:
		var best: Enemy = null
		var bd := INF
		for e in run.enemies:
			var d := e.position.distance_to(p.position)
			if d < bd:
				bd = d
				best = e
		p._mouse_aim = false
		if best:
			var to: Vector2 = (best.position + best.hit_offset) - p.shoulder_global()
			p.aim_deg = clampf(rad_to_deg(to.angle()), Balance.AIM_MIN_DEG, Balance.AIM_MAX_DEG)
			p.rig.set_aim(deg_to_rad(p.aim_deg))
		var th: Flamethrower = p.thrower
		if float(th.fuel[th.active]) < 5.0 and th.tanks.size() > 1:
			th.swap_to((th.active + 1) % th.tanks.size())
		var in_range := best != null and bd < float(run.lo["range"]) + 150.0
		if in_range and float(th.fuel[th.active]) >= 1.0 and not th.warm():
			Input.action_press("fire")
		else:
			Input.action_release("fire")
	if t >= next_report:
		next_report += 5.0 if not ("strong" in args) else 30.0
		var max_stacks := 0
		for e in run.enemies:
			max_stacks = maxi(max_stacks, e.stack_count())
		var th2: Flamethrower = p.thrower
		print("t=%5.1f st=%d threat=%d en=%d kills=%d raw=%d mats=%s ing=%d crates=%d fuel=%s heat=%d hp=%d temp=%.1f stacks=%d" % [
			run.elapsed, run.state, run.threat_level, run.enemies.size(), run.kills, run.raw_count(),
			str([int(run.mats["scrap"]), int(run.mats["bits"]), int(run.mats["chem"])]), run.ings.size(), run.salvage.size(),
			str(th2.fuel.map(func(f): return int(f))), int(th2.heat), p.hp, p.temp_hp, max_stacks])
	if shot_dir != "" and not shot_times.is_empty() and t >= float(shot_times[0]):
		shot_times.pop_front()
		get_viewport().get_texture().get_image().save_png(shot_dir.path_join("run_%03d.png" % int(t)))
	if run.state == RunController.State.RUNNING and t >= extract_at:
		print("-> calling extraction")
		run.start_extraction()
	if run._finished and not done:
		done = true
		Input.action_release("fire")
		var r := GameState.last_run
		print("wall seconds: ", (Time.get_ticks_msec() - _wall) / 1000.0, " for sim seconds ", t)
		print("RESULT extracted=", r.get("extracted"), " raw_cuts=", GameState.raw_count(),
			" cooked=", GameState.cooked_count(), " sauced_left=", GameState.sauced_count(), " mats=", GameState.mats,
			" ingredients=", GameState.ingredients, " stash=", GameState.stash.size(), " blueprints=", GameState.still_blueprints)
		if shot_dir != "":
			await get_tree().create_timer(0.6).timeout
			get_viewport().get_texture().get_image().save_png(shot_dir.path_join("run_results.png"))
		get_tree().create_timer(0.5).timeout.connect(get_tree().quit)
