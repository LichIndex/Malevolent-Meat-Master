extends Node
## v0.9.76 (from the v0.9.74 logs): an 8-Ball run starts where the build it wears lasts (three minutes of threat under
## where the Shoggoth was last forced home with it there), not at your best there minus 3 whatever you wear. A cold
## AUTO truck counts the run's own first boss.
##   godot --headless --path . res://tests/v0976_test.tscn

const TEST_SAVE := "user://v0976_test_save.json"
var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _lo(beh: Array) -> Dictionary:
	return {"tanks": [{"fuel": "fuel_lard"}], "set_counts": {}, "behavior_ids": beh, "keystone": String(beh[0]) if not beh.is_empty() else "", "peak_dps": 1000.0}     # v0.9.90: by build


func _ready() -> void:
	var G := GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	G.new_game()
	check(is_equal_approx(Balance.EB_HOLD_SECS, 180.0) and is_equal_approx(Balance.THREAT_INTERVAL, 30.0), "three minutes is six threat levels")

	# the mark
	var a := _lo(["key_a"])
	var b := _lo(["key_b"])
	check(G.shog_hold(a, "outskirts") < 0.0, "a build it has not flown: no mark")
	G.shog_held(a, "outskirts", 30.0, false)
	check(G.shog_hold(a, "outskirts") < 0.0, "a first run that left of its own accord says nothing of where the build stops")
	G.shog_held(a, "outskirts", 40.0, true, false, 400.0)
	check(is_equal_approx(G.shog_hold(a, "outskirts"), 40.0) and G.eb_hold_start(a, "outskirts") == 34, "forced home at threat 40: the mark, and a start six under it")
	G.shog_held(a, "outskirts", 30.5, true, false, 400.0)
	check(is_equal_approx(G.shog_hold(a, "outskirts"), 30.5), "a lower mark is taken at once")
	G.shog_held(a, "outskirts", 36.5, true, false, 400.0)
	check(is_equal_approx(G.shog_hold(a, "outskirts"), 33.5), "a higher one half way")
	G.shog_held(a, "outskirts", 31.0, false)
	check(is_equal_approx(G.shog_hold(a, "outskirts"), 33.5), "a run that left on its own under the mark changes nothing")
	G.shog_held(a, "outskirts", 38.0, false)
	check(is_equal_approx(G.shog_hold(a, "outskirts"), 38.0), "one that left past it raises it: the build lasts that far")
	G.shog_held(a, "outskirts", 35.0, true, true, 400.0)
	check(is_equal_approx(G.shog_hold(a, "outskirts"), 34.0), "a death marks it a level under where the pig died")
	G.shog_held(a, "outskirts", 33.0, true, false, 40.0)
	check(is_equal_approx(G.shog_hold(a, "outskirts"), 27.0), "forced home inside a minute, it never held there: the mark goes six further under")
	check(G.shog_hold(a, "rust_flats") < 0.0 and G.shog_hold(b, "outskirts") < 0.0, "the mark is that build's, there")
	G.shog_held(a, "outskirts", 2.0, true, true, 10.0)
	check(is_zero_approx(G.shog_hold(a, "outskirts")) and G.eb_hold_start(a, "outskirts") == 0, "never under zero")
	# saved
	G.shog_held(b, "rust_flats", 22.5, true, false, 300.0)
	G.autosave = true
	G.save_game()
	G.autosave = false
	G.shog_mem = {}
	G.load_game()
	check(is_equal_approx(G.shog_hold(b, "rust_flats"), 22.5) and is_zero_approx(G.shog_hold(a, "outskirts")), "the marks are saved with the game")
	G.shog_mem = {"old|save|": {"c": 2.0, "n": 1, "died": {}, "at": 1}}        # a v0.9.73 save: no marks
	G.autosave = true
	G.save_game()
	G.autosave = false
	G.load_game()
	check(G.shog_mem.has("b:old|save|") and (G.shog_mem["b:old|save|"]["hold"] as Dictionary).is_empty(), "an older save's memory loads with no marks (v0.9.90: under the build's key)")

	# where the 8-Ball starts
	G.new_game()
	G.stats["best_threat"] = 60
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 60
	var lo: Dictionary = G.compute_loadout()
	var sheet := int(floor(G.hold_for_power(G.kit_power(lo), "outskirts", true)))
	check(G.start_dial_max("outskirts") == 57 and sheet < 57, "(a starter kit with a best of 60: the dial goes to 57, the sheet says it holds %d)" % sheet)
	# (v0.9.86: six under the estimate, as a marked build starts six under its mark; it started at the estimate)
	sheet = maxi(0, int(floor(G.hold_for_power(G.kit_power(lo), "outskirts", true) - Balance.EB_HOLD_SECS / Balance.THREAT_INTERVAL)))
	check(G.eb_hold_start(lo, "outskirts") == sheet, "a build with no mark starts three minutes of threat under the estimate")
	G._eb_start = 57
	G._eb_hold = true
	G._eb_adj = 0
	check(G.run_start_threat("outskirts") == sheet and G.run_start_held("outskirts").contains("under what the score says"), "an 8-Ball run with it starts there, not at 57 (%d: %s)" % [G.run_start_threat("outskirts"), G.run_start_held("outskirts")])
	G.shog_held(lo, "outskirts", 41.3, true, false, 300.0)
	check(G.run_start_threat("outskirts") == 35 and G.run_start_held("outskirts") == "this build lasts to about threat 41 here", "forced home at 41.3 with it, the next starts at 35 (%s)" % G.run_start_held("outskirts"))
	G._eb_adj = 2
	check(G.run_start_threat("outskirts") == 33, "two deaths in a row still lower it")
	G._eb_adj = 0
	G.shog_held(lo, "outskirts", 80.0, true, false, 900.0)
	G.shog_held(lo, "outskirts", 80.0, true, false, 900.0)
	G.shog_held(lo, "outskirts", 80.0, true, false, 900.0)
	check(G.run_start_threat("outskirts") == 57 and G.run_start_held("outskirts") == "", "a build that lasts past your best starts at the dial's top, as before")
	G.shog_held(lo, "outskirts", 41.3, true, false, 300.0)
	G._eb_hold = false
	check(G.run_start_threat("outskirts") == 57, "an instruction's own start number stands")
	G._eb_start = -1
	G.start_dial["outskirts"] = 50
	check(G.run_start_threat("outskirts") == G.start_threat("outskirts"), "your own runs start where your dial says")
	G.start_dial["outskirts"] = 0
	# the 8-Ball's own start goes through it
	G.hire_eightball()
	G.set_eightball(true)
	var dest := String(G.eightball_start())
	check(dest != "" and G._eb_hold and G.run_start_threat(dest) <= G.eb_hold_start(G.compute_loadout(), dest) and G.run_start_threat(dest) < G.start_dial_max(dest),
		"the 8-Ball's run at %s starts at threat %d (the dial goes to %d)" % [dest, G.run_start_threat(dest), G.start_dial_max(dest)])
	G._goal_after_run({"dest": dest, "extracted": true, "threat": 10, "time": 60.0})
	check(not G._eb_hold and G._eb_start == -1, "and the run's start is cleared after it")
	G.set_eightball(false)
	# an instruction's START: HIGH is the dial's top, whatever you wear
	G._eb_start = 5
	G._eb_hold = true
	G._eb_adj = 0
	G._apply_goal_set({"set": {"start": "high"}}, "outskirts")
	check(G._eb_start == 57 and not G._eb_hold and G.run_start_threat("outskirts") == 57, "an instruction set to START: HIGH still starts at the dial's top")
	G._eb_start = -1
	G._eb_hold = false

	# the Shoggoth files the mark when a run ends
	G.new_game()
	G.stats["best_threat"] = 12
	RunController.sim = false
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(1)
	run.set_process(false)
	var rem := ShoggothRemote.new()
	run.add_child(rem)
	rem.set_process(false)
	rem.setup(run, true)
	rem.t_on = 200.0
	rem.called = "losing to the crowd (3 hearts down)"
	rem.called_threat = 14.2
	rem.called_at = 170.0
	run.threat = 15.2
	run.state = RunController.State.EXTRACTED
	rem._close()
	check(is_equal_approx(G.shog_hold(run.lo, run.dest_id), 14.2), "a truck called for the pig's sake: the mark is the threat it was called at (%.1f)" % G.shog_hold(run.lo, run.dest_id))
	rem._closed = false
	rem.called = "threat 13.0 reached"
	rem.called_threat = 13.0
	rem._close()
	check(is_equal_approx(G.shog_hold(run.lo, run.dest_id), 14.2), "a truck called at a threat is no mark")
	rem._closed = false
	rem.called = "a boss it can't stop"
	rem.called_threat = 10.4
	rem.called_at = 20.0
	rem._close()
	check(is_equal_approx(G.shog_hold(run.lo, run.dest_id), 10.4), "a boss it could not stop is one, with no more taken off however soon it came")
	rem._closed = false
	run.player.alive = false
	run.threat = 9.0
	rem.t_on = 30.0
	rem._close()
	check(is_equal_approx(G.shog_hold(run.lo, run.dest_id), 2.0), "a death inside a minute: a level and six more under where it died (%.1f)" % G.shog_hold(run.lo, run.dest_id))

	# a cold AUTO truck counts the run's own first boss
	check(BossDB.next_beat(20) == 25 and BossDB.next_beat(19) == 20, "(a run that starts on threat 20 meets its first boss at 25)")
	run.player.alive = true
	G.shog_mem = {}
	G.remote_truck = -1.0
	run.start_threat = 20
	rem.set_truck()
	check(rem._cold and is_equal_approx(rem.truck_at, 25.0 + ShoggothRemote.COLD_PAST_BOSS), "so a cold AUTO truck there waits past 25 (it left at 24, a level short of any boss): %.0f" % rem.truck_at)
	run.start_threat = 18
	rem.set_truck()
	check(is_equal_approx(rem.truck_at, 20.0 + ShoggothRemote.COLD_PAST_BOSS), "and from 18, past 20")
	run.queue_free()
	await _frames(2)

	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.76 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
