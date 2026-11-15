extends Node
## v0.9.57 checks: leftovers of older versions are gone from what the game says and pays, and a wide
## screen's fight keeps the pace of a 1280 one (mutants run in from the edge).
##   godot --headless --path . res://tests/v0957_test.tscn

var passed := 0
var failed := 0
var G: Node


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _ready() -> void:
	G = GameState
	G.save_path = "user://v0957_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 957, "the build is v0.9.57 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.56"), "a v0.9.56 save is offered")
	_words()
	_cats()
	Settings.test_screen = Vector2(1600, 900)
	Settings._fit_screen()                      # (queues the signal)
	Settings.test_screen = Vector2(2000, 1000)
	var got := []
	var hear := func(sz): got.append(sz)
	Settings.screen_resized.connect(hear)
	await get_tree().process_frame
	await get_tree().process_frame
	Settings.screen_resized.disconnect(hear)
	check(not got.is_empty() and got[-1] == Vector2(2000, 1000), "a queued resize tells the size the screen has when it is told, not an older one (%s)" % str(got))
	Settings.test_screen = Vector2.ZERO
	await _run_in()
	Settings.test_screen = Vector2.ZERO
	print("v0.9.57 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _words() -> void:
	G.new_game()
	var md := Wiki.markdown()
	for old in ["tuxedo cats", "long-haired cats", "calico cats", "radiant cats", "filter by worn, unworn, on the crew", "blueprint with shards", "shards) for the slot", "costs 30 Shards", "their gear and fuel go"]:
		check(not md.contains(old), "the guide no longer says \"%s\"" % old)
	check(md.contains("Siamese and Blue cats") and md.contains("words typed into FIND"), "it names the coats as they are and the stash list's filters")
	check(G.gains_text({"n": 1, "mats": {}, "mat_total": 0, "shards": 12, "mutagen": 2}) == "12 FAVOR, %d CHEM" % (2 * Balance.MUTAGEN_CHEM),
		"scrap totals say favor and Chemicals, not SHARDS and MUTAGEN (%s)" % G.gains_text({"n": 1, "mats": {}, "mat_total": 0, "shards": 12, "mutagen": 2}))
	check(G.cost_text({"shards": 30}).contains("FAVOR") and not G.cost_text({"shards": 30}).contains("SHARDS"), "a cost in the old Shards reads as favor")
	check(not str(G.TAB_HINTS["refine"][1]).contains("mutations"), "the Refine hint says behaviors")
	var at = load("res://scripts/ui/automation_tab.gd").new()
	check(not at.ADD_KINDS.has("shards"), "Blueprint Shards are not a goal to add")
	at.free()


func _cats() -> void:
	for c in WorldDB.CATS:
		for pay in WorldDB.CATS[c]["pays"]:
			check(str(pay[0]) != "shards", "%s pays something that exists (%s)" % [WorldDB.CATS[c]["name"], pay[0]])
	var sh: int = G.shards
	var r: Dictionary = G._cat_pay(["shards", 1, {}], 1.0)
	check(G.shards == sh and str(r["text"]).contains("favor"), "an old Shards reward pays favor (%s)" % str(r["text"]))


func _run_in() -> void:
	G.new_game()
	G.prepare_run()
	Settings.test_screen = Vector2(2560, 1440)
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await get_tree().process_frame
	await get_tree().process_frame
	check(is_equal_approx(Balance.SPAWN_X, 2560.0 / Balance.FIELD + 130.0 - run.VIEW_LEFT), "a 2560-wide fight spawns mutants past its right edge (%s, screen %s)" % [Balance.SPAWN_X, Settings.screen_size()])
	var e: Enemy = load("res://scenes/enemy.tscn").instantiate() if ResourceLoader.exists("res://scenes/enemy.tscn") else null
	if e == null:
		for i in 1200:                              # (wait for the run's first mutant)
			await get_tree().process_frame
			if not run.enemies.is_empty():
				break
		e = run.enemies[0] if not run.enemies.is_empty() else null
	else:
		e.free()
		e = null
		for i in 1200:
			await get_tree().process_frame
			if not run.enemies.is_empty():
				break
		e = run.enemies[0] if not run.enemies.is_empty() else null
	check(e != null, "a mutant came")
	if e != null:
		check(e.run_in > 0.0 or e.position.x <= Balance.SPAWN_X_BASE + 200.0, "it has the wide screen's extra ground to run")
		var x0: float = e.position.x
		var left: float = e.run_in
		e.run_in = 700.0
		e.position.x = 2100.0
		e.advance(0.5, 0.0, false)
		check(is_equal_approx(e.position.x, 2100.0 - Balance.RUN_IN_SPEED * 0.5) and is_equal_approx(e.run_in, 700.0 - Balance.RUN_IN_SPEED * 0.5), "it covers that ground at a run (%d px/s), not at its walk" % int(Balance.RUN_IN_SPEED))
		e.advance(1.0, 0.0, false)
		check(is_equal_approx(e.run_in, 0.0) and is_equal_approx(e.position.x, 1400.0), "and stops running where a 1280 screen's field starts")
		var x1: float = e.position.x
		e.advance(0.5, 0.0, false)
		check(e.position.x < x1 and x1 - e.position.x < 80.0, "from there it walks as it always did")
		e.position.x = x0
		e.run_in = left
	run.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	check(is_equal_approx(Balance.SPAWN_X, Balance.SPAWN_X_BASE), "leaving the fight puts the spawn line back")
	Settings.test_screen = Vector2.ZERO
	var run2 = load("res://scenes/run.tscn").instantiate()
	add_child(run2)
	for i in 1200:
		await get_tree().process_frame
		if not run2.enemies.is_empty():
			break
	check(not run2.enemies.is_empty() and is_equal_approx(run2.enemies[0].run_in, 0.0), "on a 1280 screen nothing runs in: the fight is as it was")
	run2.queue_free()
	await get_tree().process_frame
