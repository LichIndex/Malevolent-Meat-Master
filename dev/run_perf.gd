extends Node
## v0.8.6 performance check, in a run: a strong kit starts deep (START THREAT), the Shoggoth drives,
## and every 15 s it prints how long frames took (the CPU side: headless draws nothing) with how
## many mutants were up.
##   godot --headless --fixed-fps 60 --path . res://dev/run_perf.tscn -- start=18 secs=120 [quality=0..3]

var run: RunController
var secs := 120.0
var t := 0.0
var _last := 0
var _frames: Array = []
var _next := 15.0


func _ready() -> void:
	var start := 18
	var quality := -1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("start="):
			start = int(a.substr(6))
		elif a.begins_with("secs="):
			secs = float(a.substr(5))
		elif a.begins_with("quality="):
			quality = int(a.substr(8))
	if quality >= 0:
		Settings.fire_quality = quality
	var G := GameState
	G.save_path = "user://run_perf_save.json"
	G.new_game()
	G.autosave = false
	for b in ["line_gusher_t4", "nozzle_fan_t4", "chassis_carousel_t4", "pump_booster_t4", "igniter_smoulder_t4", "filter_distiller_t4", "shroud_insulated_t4"]:
		var it := G.make_item(b, 4, [{"id": "sticky", "value": 0.3}], "spread")
		G.stash.append(it)
		G.equip(it["uid"])
	G.plots[1]["fuel"] = "fuel_thermite"
	G.plots[1]["level"] = 8
	G.plots[0]["level"] = 8
	G.plots[0]["tank_level"] = 6
	G.set_tank_fuel(1, "fuel_thermite")
	G.armor_id = "armor_fridge"
	G.destination = "outskirts"
	G.stats["best_threat"] = start + 10
	G.best_threat_at["outskirts"] = start + 10
	G.set_start_dial("outskirts", start)
	G.remote_on = true
	G.remote_truck = 0.0
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)


func _process(delta: float) -> void:
	var now := Time.get_ticks_usec()
	if _last > 0:
		_frames.append((now - _last) / 1000.0)
	_last = now
	t += delta
	if t >= _next:
		_next += 15.0
		var f := _frames.duplicate()
		f.sort()
		var avg := 0.0
		for v in f:
			avg += v
		avg /= maxf(1.0, float(f.size()))
		print("t=%5.0f threat=%d mutants=%d fire q=%d | frame ms: avg %.2f p50 %.2f p95 %.2f max %.2f" % [t, run.threat_level, run.enemies.size(),
			Settings.fire_quality, avg, f[f.size() / 2] if not f.is_empty() else 0.0,
			f[int(f.size() * 0.95)] if not f.is_empty() else 0.0, f[-1] if not f.is_empty() else 0.0])
		_frames.clear()
	if t >= secs or run._finished:
		get_tree().quit()
