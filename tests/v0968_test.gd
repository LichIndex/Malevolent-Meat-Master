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
	# (Cracked Open: the 30% crack of this release became the chain in v0.9.69; see tests/v0969_test.gd)
	# Last Call Rad
	var lc := _ad("last_call_rad")
	check(lc["key"] == ["igniter", "flashpoint"] and lc["upgrade"]["exotic"] == "exo_rad_chassis_3" and float(lc["upgrade"]["gain"]) >= 0.1, "Last Call Rad wears Flashpoint and the Half-Life Altar")
	var low := 99.0
	var names := {}
	for ad in BuildAds.all():
		low = minf(low, float(ad["lab5"]))
		names[ad["product"]] = true
	check(low >= 28.0 and names.size() == BuildAds.all().size(), "no finished build holds under threat 28 in the lab (lowest %.1f), and each has its own name" % low)
	run.queue_free()
	await get_tree().process_frame
	RunController.sim = false
	print("\nv0.9.68 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
