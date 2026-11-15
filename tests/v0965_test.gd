extends Node
## v0.9.65: Oven Mitts reads a mutant when it arrives (not at its bite); the lab's damage ledger.
## Run: godot --headless --path . res://tests/v0965_test.tscn

const TEST_SAVE := "user://test_save_v0965.json"
var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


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
	var src: String = (load("res://scripts/run/run.gd") as GDScript).source_code
	var arrive: int = src.find("if not e.boss and set_rules.contact(e):")
	check(arrive > 0 and arrive < src.find("func _bites(") and not src.substr(src.find("func _on_contact(")).substr(0, 600).contains("set_rules.contact(e)"),
		"Oven Mitts reads a mutant when it reaches the truck, not after its wait there")
	# the ledger
	Enemy.ledger = {}
	Enemy.src = "burn"
	var e := Enemy.new()
	e.setup("shambler", run.growth, 0.0, 1.0, false)
	add_child(e)
	var hp0: float = float(e.pools["health"]) + float(e.pools["armor"]) + float(e.pools["shield"])
	e.apply_burn(5.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	Enemy.src = "blast"
	e.apply_burn(3.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	e.apply_burn(2.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	var left: float = float(e.pools["health"]) + float(e.pools["armor"]) + float(e.pools["shield"])
	check(is_equal_approx(float(Enemy.ledger.get("burn", 0.0)), 7.0) and is_equal_approx(float(Enemy.ledger.get("blast", 0.0)), 3.0) and is_equal_approx(hp0 - left, 10.0),
		"lab runs count what mutants take by how it landed (a source is named for one call, then it is burn again)")
	RunController.sim = false
	var before: float = float(Enemy.ledger.get("burn", 0.0))
	e.apply_burn(1.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	check(is_equal_approx(float(Enemy.ledger.get("burn", 0.0)), before), "a real fight counts nothing")
	RunController.sim = true
	var lab: String = (load("res://dev/balance_lab.gd") as GDScript).source_code
	check(lab.contains("\"dmg\", \"dmg_src\", \"t_fire\"") and lab.contains("Enemy.ledger = {}"), "the lab writes the ledger for every run and clears it between runs")
	e.queue_free()
	run.queue_free()
	await get_tree().process_frame
	RunController.sim = false
	print("\nv0.9.65 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
