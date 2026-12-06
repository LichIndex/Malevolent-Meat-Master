class_name CrewSim
extends Node
## v0.12.0: Live off-screen headless Shoggoth run manager for up to 6 Crew cats.
## Each active cat runs the real RunController + ShoggothRemote + LabBot simulation
## inside an isolated non-rendering SubViewport (own_world_2d = true, UPDATE_DISABLED),
## with scoped Enemy damage tallies so up to 6 cat builds can be tested & farmed
## concurrently—even while the player fights a live visual run!

signal run_completed(cat_id: int, result: Dictionary, telemetry: Dictionary)

const RUN_SCENE := preload("res://scenes/run.tscn")
const STEP_DT := 1.0 / 30.0
const MAX_STEPS_PER_FRAME := 4
const DPS_WINDOW := 3.0

var _runs: Dictionary = {}        # cat_id (int) -> entry Dictionary


func active_ids() -> Array:
	return _runs.keys()


func active_count() -> int:
	return _runs.size()


func is_running(cat_id: int) -> bool:
	return _runs.has(cat_id)


func clear_all() -> void:
	for cid in _runs.keys():
		_dispose(int(cid))
	_runs.clear()


func start_run(cat_id: int, cfg: Dictionary) -> bool:
	if _runs.has(cat_id):
		_dispose(cat_id)
	var dest := String(cfg.get("dest", "outskirts"))
	if not WorldDB.DESTINATIONS.has(dest):
		return false
	var vp := SubViewport.new()
	vp.name = "CrewVP_%d" % cat_id
	vp.world_2d = World2D.new()
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	vp.handle_input_locally = true
	vp.gui_disable_input = true
	vp.size = Vector2i(1280, 720)
	vp.process_mode = Node.PROCESS_MODE_DISABLED

	var run := RUN_SCENE.instantiate() as RunController
	run.name = "CrewRun_%d" % cat_id
	run.crew_cfg = cfg.duplicate(true)

	var entry := {
		"id": cat_id,
		"vp": vp,
		"run": run,
		"cfg": cfg.duplicate(true),
		"tally": {},
		"tally_boss": {},
		"tally_fuel": {},
		"tally_fuel_boss": {},
		"acc": 0.0,
		"samples": [[0.0, 0.0]],
		"sample_t": 0.0,
		"live_dps": 0.0,
		"peak_dps": 0.0,
		"total_dmg": 0.0,
		"done": false,
		"result": {},
	}
	run.sim_finished.connect(func(res: Dictionary):
		entry["done"] = true
		entry["result"] = res)
	_runs[cat_id] = entry

	add_child(vp)
	_with_sim_scope(entry, func():
		vp.add_child(run))
	return true


## Recalls or aborts an active cat run. When `extract_now` is true, banks what the cat earned so far as an extraction.
func stop_run(cat_id: int, extract_now := true) -> bool:
	if not _runs.has(cat_id):
		return false
	var entry: Dictionary = _runs[cat_id]
	var run: RunController = entry["run"]
	if is_instance_valid(run) and not bool(entry["done"]):
		_with_sim_scope(entry, func():
			if extract_now:
				if run.remote != null:
					run.remote.called = "recalled to truck"
				run._finish(true)
			else:
				run.abandon())
	if bool(entry["done"]):
		_finalize_finished(cat_id)
	else:
		_dispose(cat_id)
	return true


func _process(delta: float) -> void:
	if _runs.is_empty():
		return
	var dt := clampf(delta, 0.0, STEP_DT * float(MAX_STEPS_PER_FRAME))
	step_all(dt)


## Advances all active cat simulations by `seconds` (can be called directly in headless tests!).
func step_all(seconds: float) -> void:
	if _runs.is_empty() or seconds <= 0.0:
		return
	var rem := seconds
	while rem > 0.0 and not _runs.is_empty():
		var chunk := minf(rem, STEP_DT * 8.0)
		for cid in _runs.keys():
			if _runs.has(cid):
				_step_cat(int(cid), chunk)
		rem -= chunk


func step_cat_for(cat_id: int, seconds: float) -> void:
	if seconds <= 0.0 or not _runs.has(cat_id):
		return
	var rem := seconds
	while rem > 0.0 and _runs.has(cat_id):
		var chunk := minf(rem, STEP_DT * 8.0)
		_step_cat(cat_id, chunk)
		rem -= chunk


func _step_cat(cat_id: int, delta: float) -> void:
	var entry: Dictionary = _runs.get(cat_id, {})
	if entry.is_empty():
		return
	entry["acc"] = float(entry["acc"]) + delta
	var steps := 0
	while float(entry["acc"]) >= STEP_DT and not bool(entry["done"]) and steps < 16:
		entry["acc"] = float(entry["acc"]) - STEP_DT
		steps += 1
		_with_sim_scope(entry, func():
			var run: RunController = entry["run"]
			if not is_instance_valid(run) or bool(entry["done"]):
				return
			if run.remote != null:
				run.remote._process(STEP_DT)
			if run.player != null:
				run.player._process(STEP_DT)
				if run.player.thrower != null:
					run.player.thrower._process(STEP_DT)
			run._process(STEP_DT)
			_sample_dps(entry, run))
	if bool(entry["done"]):
		_finalize_finished(cat_id)


func _sample_dps(entry: Dictionary, run: RunController) -> void:
	var clk := maxf(0.0, run.elapsed - run.start_elapsed)
	if clk - float(entry["sample_t"]) < 0.25 and not bool(entry["done"]):
		return
	entry["sample_t"] = clk
	var sum := _sum_dict(entry["tally"])
	entry["total_dmg"] = sum
	var samples: Array = entry["samples"]
	samples.append([clk, sum])
	while samples.size() > 2 and clk - float(samples[0][0]) > DPS_WINDOW:
		samples.pop_front()
	if samples.size() >= 2:
		var dt := maxf(0.25, float(samples[-1][0]) - float(samples[0][0]))
		var rate := maxf(0.0, float(samples[-1][1]) - float(samples[0][1])) / dt
		entry["live_dps"] = rate
		if rate > float(entry["peak_dps"]):
			entry["peak_dps"] = rate


static func _sum_dict(d: Dictionary) -> float:
	var s := 0.0
	for v in d.values():
		s += float(v)
	return s


static func top_shares(d: Dictionary, limit := 4) -> Array:
	var total := _sum_dict(d)
	if total <= 0.0:
		return []
	var pairs := []
	for k in d:
		var v := float(d[k])
		if v > 0.0:
			pairs.append([String(k), v / total])
	pairs.sort_custom(func(a, b): return float(a[1]) > float(b[1]))
	return pairs.slice(0, limit)


func _finalize_finished(cat_id: int) -> void:
	if not _runs.has(cat_id):
		return
	var entry: Dictionary = _runs[cat_id]
	var res: Dictionary = entry["result"]
	var run: RunController = entry["run"]
	var total_dmg := _sum_dict(entry["tally"])
	var dur := maxf(0.1, float(res.get("time", 0.0)))
	var avg_dps := total_dmg / dur
	var peak_dps := maxf(float(entry["peak_dps"]), avg_dps)
	var cfg: Dictionary = entry["cfg"]
	var lo: Dictionary = cfg.get("lo", {})
	var extracted := bool(res.get("extracted", false))
	var called := String(res.get("remote_called", ""))
	var reason := ("Extracted (%s)" % called if called != "" else "Extracted cleanly") if extracted else ("Roasted at threat %.1f" % float(res.get("threat_f", 0.0)))
	var tel := {
		"dest": String(res.get("dest", cfg.get("dest", "outskirts"))),
		"threat": int(res.get("threat", 0)),
		"threat_f": snappedf(float(res.get("threat_f", 0.0)), 0.01),
		"start_threat": int(res.get("start_threat", 0)),
		"time": snappedf(dur, 0.1),
		"kills": int(res.get("kills", 0)),
		"elites": int(res.get("elites", 0)),
		"bosses": int(res.get("bosses", 0)),
		"extracted": extracted,
		"reason": reason,
		"sheet_dps": snappedf(float(lo.get("peak_dps", 0.0)), 0.1),
		"peak_dps": snappedf(peak_dps, 0.1),
		"avg_dps": snappedf(avg_dps, 0.1),
		"total_dmg": snappedf(total_dmg, 1.0),
		"channels": (res.get("channels", {}) as Dictionary).duplicate(),
		"channels_boss": (res.get("channels_boss", {}) as Dictionary).duplicate(),
		"fuels": (res.get("fuels", {}) as Dictionary).duplicate(),
		"reactions": (res.get("reactions", {}) as Dictionary).duplicate(),
		"top_channels": top_shares(res.get("channels", {}), 4),
		"top_boss_channels": top_shares(res.get("channels_boss", {}), 3),
		"hp_left": int(res.get("hp_left", 0)),
		"armor_left": snappedf(float(res.get("armor_left", 0.0)), 0.1),
		"kit_name": String(cfg.get("kit_name", "Custom Kit")),
		"kit_code": String(cfg.get("kit_code", "")),
		"kit_power": snappedf(float(cfg.get("kit_power", 0.0)), 0.1),
		"truck_mode": String(cfg.get("truck_mode", "hurt")),
		"at": GameState.now(),
		"contacts": run.contacts if is_instance_valid(run) else 0,
	}
	_dispose(cat_id)
	run_completed.emit(cat_id, res, tel)


func live_status(cat_id: int) -> Dictionary:
	if not _runs.has(cat_id):
		return {"running": false}
	var entry: Dictionary = _runs[cat_id]
	var run: RunController = entry["run"]
	if not is_instance_valid(run):
		return {"running": false}
	var p := run.player
	var th := p.thrower if p != null else null
	var fuel_pct := 0.0
	var active_fuel := ""
	if th != null and not th.tanks.is_empty() and th.active < th.fuel.size():
		var cap := maxf(1.0, float(th.tanks[th.active].get("capacity", 100.0)))
		fuel_pct = clampf(float(th.fuel[th.active]) / cap, 0.0, 1.0)
		active_fuel = String(th.tanks[th.active].get("name", ""))
	var boss_live := run.boss != null and is_instance_valid(run.boss) and not run.boss.dead
	var boss_pct := 0.0
	var boss_nm := ""
	if boss_live:
		var b: Enemy = run.boss
		boss_nm = b.boss_name
		var cur_p := float(b.pools["shield"]) + float(b.pools["armor"]) + float(b.pools["health"])
		var max_p := maxf(1.0, float(b.max_pools["shield"]) + float(b.max_pools["armor"]) + float(b.max_pools["health"]))
		boss_pct = clampf(cur_p / max_p, 0.0, 1.0)
	var dur := maxf(0.1, run.elapsed - run.start_elapsed)
	return {
		"running": true,
		"dest": run.dest_id,
		"threat": run.threat,
		"threat_level": run.threat_level,
		"start_threat": run.start_threat,
		"time": dur,
		"hp": p.hp if p != null else 0,
		"hp_max": p.hp_max if p != null else 10,
		"armor": p.temp_hp if p != null else 0.0,
		"armor_max": p.temp_max if p != null else 0.0,
		"heat_pct": clampf(th.heat / maxf(1.0, th.heat_cap), 0.0, 1.0) if th != null else 0.0,
		"fuel_pct": fuel_pct,
		"active_fuel": active_fuel,
		"kills": run.kills,
		"elites": run.elite_kills,
		"bosses": run.boss_kills,
		"enemies": run.enemies.size(),
		"boss_live": boss_live,
		"boss_name": boss_nm,
		"boss_pct": boss_pct,
		"extracting": run.state == RunController.State.EXTRACTING,
		"extract_left": run.extract_timer,
		"live_dps": float(entry["live_dps"]),
		"peak_dps": float(entry["peak_dps"]),
		"avg_dps": float(entry["total_dmg"]) / dur,
		"kit_name": String(entry["cfg"].get("kit_name", "")),
	}


func _dispose(cat_id: int) -> void:
	if not _runs.has(cat_id):
		return
	var entry: Dictionary = _runs[cat_id]
	_runs.erase(cat_id)
	var vp: SubViewport = entry.get("vp", null)
	if is_instance_valid(vp):
		if vp.get_parent() != null:
			vp.get_parent().remove_child(vp)
		vp.free()


func _with_sim_scope(entry: Dictionary, cb: Callable) -> void:
	var prev_sim := RunController.sim
	var prev_live := RunController.live_fire
	var prev_spawn := Balance.SPAWN_X
	var prev_t := Enemy.tally
	var prev_tb := Enemy.tally_boss
	var prev_tf := Enemy.tally_fuel
	var prev_tfb := Enemy.tally_fuel_boss

	RunController.sim = true
	RunController.live_fire = false
	Balance.SPAWN_X = Balance.SPAWN_X_BASE
	Enemy.tally = entry["tally"]
	Enemy.tally_boss = entry["tally_boss"]
	Enemy.tally_fuel = entry["tally_fuel"]
	Enemy.tally_fuel_boss = entry["tally_fuel_boss"]

	cb.call()

	RunController.sim = prev_sim
	RunController.live_fire = prev_live
	Balance.SPAWN_X = prev_spawn
	Enemy.tally = prev_t
	Enemy.tally_boss = prev_tb
	Enemy.tally_fuel = prev_tf
	Enemy.tally_fuel_boss = prev_tfb
