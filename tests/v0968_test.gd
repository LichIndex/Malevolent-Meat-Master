extends Node
## v0.9.68: Last Call Rad's kit, Cracked Open cracks the armor around it, and the mutation audit (lab only).
## Run: godot --headless --path . res://tests/v0968_test.tscn

const TEST_SAVE := "user://test_save_v0968.json"
var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ad(id: String) -> Dictionary:
	for ad in BuildAds.all():
		if ad["id"] == id:
			return ad
	return {}


func _mutant(run, at: Vector2, armor: float) -> Enemy:
	var e := Enemy.new()
	e.setup("shambler", run.growth, 0.0, 1.0, false)
	add_child(e)
	e.position = at
	e.max_pools["armor"] = armor
	e.pools["armor"] = armor
	run.enemies.append(e)
	return e


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	RunController.sim = true
	RunController.sim_seed = 3
	GameState.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	for i in 3:
		await get_tree().process_frame
	# Cracked Open
	var rule: Dictionary = ExoticTable.RULES["exo_thermite_filter_2"]
	check(is_equal_approx(float(rule["mechanics"].get("x_crackstun_cut", 0.0)), 0.3) and String(rule["text"]).contains("cracks 30% of their armor off (half that on a boss)"),
		"Cracked Open says it cracks 30% of the armor around it")
	var beh: Dictionary = run.lo["tanks"][0]["behaviors"]
	for k in rule["mechanics"]:
		beh[k] = rule["mechanics"][k]
	var xr := RunExoticRules.new(run)
	for e0 in run.enemies:
		e0.dead = true
	var a := _mutant(run, Vector2(600, 600), 100.0)
	var near := _mutant(run, Vector2(660, 600), 200.0)
	var far := _mutant(run, Vector2(1100, 600), 200.0)
	var boss := _mutant(run, Vector2(600, 660), 200.0)
	boss.boss = true
	a.add_stacks(0, 0.001, 1, 99.0)
	a.pools["armor"] = 0.0
	xr.shell_broke(a, "armor")
	check(is_equal_approx(float(near.pools["armor"]), 140.0) and is_equal_approx(float(far.pools["armor"]), 200.0) and is_equal_approx(float(boss.pools["armor"]), 170.0),
		"a break takes 30%% of full armor off what is within 160 px, half that off a boss, nothing further out (%.0f, %.0f, %.0f)" % [float(near.pools["armor"]), float(far.pools["armor"]), float(boss.pools["armor"])])
	check(near.stun > 0.0 and float(a.get_meta("ovl", -99.0)) > run.clock, "and still stuns them and opens the one that broke")
	near.pools["armor"] = 20.0
	xr.shell_broke(a, "armor")
	check(is_equal_approx(float(near.pools["armor"]), 0.0), "the crack stops at no armor")
	for k in rule["mechanics"]:
		beh.erase(k)
	# Last Call Rad
	var lc := _ad("last_call_rad")
	check(lc["key"] == ["igniter", "flashpoint"] and lc["upgrade"]["exotic"] == "exo_rad_chassis_3" and float(lc["upgrade"]["gain"]) >= 0.1, "Last Call Rad wears Flashpoint and the Half-Life Altar")
	var low := 99.0
	var names := {}
	for ad in BuildAds.all():
		low = minf(low, float(ad["lab5"]))
		names[ad["product"]] = true
	check(low >= 28.0 and names.size() == BuildAds.all().size(), "no finished build holds under threat 28 in the lab (lowest %.1f), and each has its own name" % low)
	for e in [a, near, far, boss]:
		e.queue_free()
	run.queue_free()
	await get_tree().process_frame
	RunController.sim = false
	print("\nv0.9.68 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
