extends Node
## v0.9.84: the deep unattended run, a check before every release. The v0.9.83 freeze (one elite dropping
## 3,000 parts, a minute's stand-still) was found by a player; no test flew deep with a full stash and
## builds on the 8-Ball's list. This does: the 8-Ball picks each run and its hands work between runs, the
## Shoggoth drives, every run starts deep (start=) with a mutator for every level skipped, the stash holds
## stash= parts and the list builds= builds. The pig cannot die and every mutant falls at a touch
## (Balance.TUNE_TOUGH), so the loot is what is tested, not the fight. v0.9.85: the kitchen is a long career's
## too: the chef, the upgrades of the v0.9.83 logs, and meat= sauced cuts in lots of 60 (a pile of 260,000
## in 5,000 lots made every smoker load 0.6 s, and the soak had no kitchen to show it). It fails on any frame of a second or
## longer by the wall clock (a run's banking counts as a frame), and on any script error.
##   godot --headless --path . res://dev/deep_soak.tscn -- minutes=30 scale=8 start=35 stash=1000 builds=6 meat=260000
## Prints "SOAK OK ..." or "SOAK FAIL ...", and exits 1 on a failure.

const SAVE := "user://deep_soak_save.json"
const SLOW_MS := 250.0
const FAIL_MS := 1000.0

var minutes := 30.0                  # game time to fly, in all
var scale := 8.0                     # the game clock's speed
var start := 35                      # every run's start threat
var stash_n := 1000
var builds := 6
var run_minutes := 8.0               # a run is brought home after this long (threat start + 16)
var meat_n := 260000                 # sauced cuts waiting for the smoker

var run: RunController
var _game_s := 0.0
var _run_s := 0.0
var _last_usec := 0
var _frames := 0
var _worst := 0.0
var _worst_what := ""
var _slow := 0
var _fail := 0
var _fail_lines := []
var _runs := 0
var _parts := 0
var _over := 0
var _haul_max := 0
var _bank_worst := 0.0
var _deepest := 0
var _busy := false


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() != 2:
			continue
		match kv[0]:
			"minutes": minutes = float(kv[1])
			"scale": scale = float(kv[1])
			"start": start = int(kv[1])
			"stash": stash_n = int(kv[1])
			"builds": builds = int(kv[1])
			"run": run_minutes = float(kv[1])
			"meat": meat_n = int(kv[1])
	var G := GameState
	G.save_path = SAVE
	G.slot_base = SAVE
	G.autosave = false
	G.new_game()
	G.rng.seed = 84
	G.cash = 5000000
	for m in G.mats:
		G.mats[m] = float(G.mat_cap())
	G.stats["best_threat"] = 50
	for d in WorldDB.DESTINATIONS:
		G.best_threat_at[d] = 50
	G.hire_eightball()
	var ids: Array = BuildAds.ids()
	for i in mini(builds, ids.size() / 5):
		G.order_ad(String(ids[i * 5]))
	if G.has_method("set_wear"):
		G.set_wear("")                           # (no build marked: the list is worked in turn, as in the logs)
	while G.stash.size() < stash_n:
		var it: Dictionary = G.random_set_piece("sewer_delta", 30.0, 1.0) if G.stash.size() % 2 == 0 else G.random_salvage(30.0, 1.0, "sewer_delta")
		if not it.is_empty():
			G.stash.append(it)
	# the kitchen of a long career (the v0.9.83 logs: Kitchen 14, Smoker 16, Counter 16, Pantry 14, the chef)
	for k in [["kitchen", 14], ["smoker", 16], ["counter", 16], ["pantry", 14]]:
		G.upgrades[k[0]] = k[1]
	if G.chef.is_empty():
		G.hire_chef()
	var kinds := [["brisket", 18.0], ["ribs", 7.0], ["belly", 6.0]]
	var lot_i := 0
	while G.sauced_count() < meat_n:
		var kd: Array = kinds[lot_i % kinds.size()]
		var th := 30 + lot_i % 16
		G.sauced_meat.append({"cut": kd[0], "qty": 60, "value": snappedf(float(kd[1]) * Balance.MEAT_VALUE_BASE * (1.0 + Balance.MEAT_VALUE_PER_THREAT * th), 0.001),
			"fresh": 1.0 - 0.0001 * (lot_i % 50), "taste": [1.0, 0.0, 1.0], "value_mult": 1.4, "recipe": "basic_rub"})
		lot_i += 1
	G.remote_on = true
	G.remote_truck = 0.0                         # ONLY WHEN HURT, and the pig is never hurt
	G.set_eightball(true)
	Balance.TUNE_TOUGH = 0.00001
	Balance.TUNE_BOSS_TOUGH = 0.00001
	Engine.time_scale = scale
	print("SOAK start: %d parts in the stash, %d builds on the list, %d sauced cuts in %d lots, runs start at threat %d, %.0f game minutes at x%.0f" % [G.stash.size(), G.orders().size(),
		G.sauced_count(), G.sauced_meat.size(), start, minutes, scale])
	_next_run()


func _next_run() -> void:
	var G := GameState
	_busy = true
	var t0 := Time.get_ticks_usec()
	var d := String(G.eightball_start())
	var t1 := Time.get_ticks_usec()
	if d == "":
		d = "sewer_delta"
		G.choose_destination(d)
	G.set("_eb_start", start)                    # deep, whatever the marks say
	G.set("_eb_hold", false)
	G.prepare_run()
	var t2 := Time.get_ticks_usec()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	var t3 := Time.get_ticks_usec()
	# v0.9.89: the three parts of it, so a slow one says which (the 8-Ball's run start, the kit for the run, the field)
	if (t3 - t0) / 1000.0 >= FAIL_MS * 0.7:
		print("SOAK   before run %d: the 8-Ball's start %d ms, preparing the run %d ms, the field %d ms" % [_runs + 1, (t1 - t0) / 1000, (t2 - t1) / 1000, (t3 - t2) / 1000])
	_note_frame((t3 - t0) / 1000.0, "the hands before run %d" % (_runs + 1))
	_run_s = 0.0
	_runs += 1
	_last_usec = 0
	_busy = false


func _note_frame(ms: float, what: String) -> void:
	_frames += 1
	if ms > _worst:
		_worst_what = what
	_worst = maxf(_worst, ms)
	if ms >= SLOW_MS:
		_slow += 1
	if ms >= FAIL_MS:
		_fail += 1
		if _fail_lines.size() < 12:
			_fail_lines.append("%.1f s: %s" % [ms / 1000.0, what])
		print("SOAK FREEZE %.1f s: %s" % [ms / 1000.0, what])
	var pf = GameState.get("PF")
	if pf != null:
		if ms >= SLOW_MS:
			var ks: Array = pf.keys()
			ks.sort_custom(func(a, b): return pf[a][0] > pf[b][0])
			print("SOAK slow %.0f ms: %s" % [ms, what])
			for k in ks.slice(0, 14):
				if pf[k][0] > 5000:
					print("SOAK    %7.1f ms  %6d calls  %s" % [pf[k][0] / 1000.0, pf[k][1], k])
		pf.clear()


func _process(delta: float) -> void:
	if _busy or run == null:
		return
	var now := Time.get_ticks_usec()
	if _last_usec > 0:
		# (a run that ends by itself, the truck called or the boss beaten, banks inside its own frame)
		_note_frame((now - _last_usec) / 1000.0, ("run %d ending by itself: banking %d materials" % [_runs, _named(run)]) if run._finished
			else "run %d at threat %d, %d materials in the haul, %d mutants up" % [_runs, run.threat_level, _named(run), run.enemies.size()])
	_last_usec = now
	_game_s += delta
	_run_s += delta
	if run.player != null:
		run.player.hp = Balance.PLAYER_MAX_HP
		var th = run.player.thrower
		th.heat = 0.0
		for i in th.fuel.size():
			th.fuel[i] = float(th.tanks[i]["capacity"])
	_deepest = maxi(_deepest, run.threat_level)
	if _run_s >= run_minutes * 60.0 or _game_s >= minutes * 60.0 or run._finished:
		_bank()


func _bank() -> void:
	_busy = true
	_parts += _named(run)                        # (v0.9.89: named materials; no part drops)
	_haul_max = maxi(_haul_max, _named(run))
	var t0 := Time.get_ticks_usec()
	if not run._finished:
		run._finish(true)
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	_bank_worst = maxf(_bank_worst, ms)
	_note_frame(ms, "banking run %d (%d materials)" % [_runs, _named(run)])
	run.queue_free()
	run = null
	GameState.clear_eb_notice()
	if _game_s >= minutes * 60.0:
		_done()
		return
	await get_tree().process_frame
	await get_tree().process_frame
	_next_run()


func _done() -> void:
	Engine.time_scale = 1.0
	var G := GameState
	var kb = G.get("keep_builds")
	print("SOAK %s: %d runs, %.1f game minutes, deepest threat %d; %d frames, the slowest %.0f ms, %d of %d ms or more, %d of a second or more; %d named materials won, the biggest haul %d, the slowest banking %.0f ms; stash %d; keep list worked out %s times" % [
		"OK" if _fail == 0 else "FAIL", _runs, _game_s / 60.0, _deepest, _frames, _worst, _slow, int(SLOW_MS), _fail, _parts, _haul_max, _bank_worst,
		G.stash.size(), str(kb) if kb != null else "?"])
	print("SOAK   the slowest frame: %.0f ms, %s" % [_worst, _worst_what])
	for l in _fail_lines:
		print("SOAK   ", l)
	for p in [SAVE, SAVE + ".bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	get_tree().quit(0 if _fail == 0 else 1)


## The named materials a run has won so far.
static func _named(r) -> int:
	var n := 0
	for k in r.named:
		n += int(r.named[k])
	return n
