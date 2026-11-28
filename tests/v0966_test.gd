extends Node
## v0.9.66: the lab's channel ledger (who placed the stacks, direct cuts, bosses, pools, waste, the channel dial).
## Run: godot --headless --path . res://tests/v0966_test.tscn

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
	GameState.save_path = "user://test_save_v0966.json"
	GameState.slot_base = GameState.save_path
	GameState.new_game()
	RunController.sim = true
	RunController.sim_seed = 3
	GameState.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	for i in 3:
		await get_tree().process_frame
	# every stack entry has an origin; it is the gun unless a caller names another, once
	var b := BurnStacks.new()
	b.add(2.0, 3, 10.0)
	BurnStacks.src = BurnStacks.SRC_SET
	b.add(1.0, 4, 5.0)                       # (sorts in front of the first)
	b.add(5.0, 1, 12.0)
	var sp := b.src_split()
	check(is_equal_approx(sp[BurnStacks.SRC_GUN], 11.0) and is_equal_approx(sp[BurnStacks.SRC_SET], 4.0) and BurnStacks.src == BurnStacks.SRC_GUN, "stacks remember who placed them (gun 11, set 4)")
	b.rescale(0.0, 0.5, 2.0)                 # Burn-off re-sorts the entries
	sp = b.src_split()
	check(is_equal_approx(sp[BurnStacks.SRC_GUN], 22.0) and is_equal_approx(sp[BurnStacks.SRC_SET], 8.0), "and keep it through a re-sort")
	b.prune(5.5)
	check(is_equal_approx(b.src_split()[BurnStacks.SRC_GUN], 10.0) and is_equal_approx(b.damage_sum, 10.0), "and through pruning")
	var tagged := 0
	for f in ["run", "run_effects", "run_set_rules", "run_exotic_rules", "run_reactions"]:
		var src: String = (load("res://scripts/run/%s.gd" % f) as GDScript).source_code
		tagged += src.count("BurnStacks.src = BurnStacks.SRC_")
	check(tagged == 19,    # v0.9.67: + the arc back; LAB (archetypes): + the Spreader's sharing
	 "every place that adds stacks besides the gun names itself (%d)" % tagged)
	# the ledger
	Enemy.ledger = {}
	Enemy.ch_mult = {}
	var e := Enemy.new()
	e.setup("shambler", run.growth, 0.0, 1.0, false)
	add_child(e)
	var m := {"health": 1.0, "shield": 1.0, "armor": 1.0}
	Enemy.split = PackedFloat32Array([3.0, 0.0, 0.0, 1.0, 0.0, 0.0])
	e.apply_burn(4.0, m)
	check(is_equal_approx(float(Enemy.ledger.get("burn:gun", 0.0)), 3.0) and is_equal_approx(float(Enemy.ledger.get("burn:set", 0.0)), 1.0) and Enemy.split.is_empty(), "a tick's damage is shared out by whose stacks they were")
	var pools0: float = float(Enemy.ledger.get("pool/health", 0.0)) + float(Enemy.ledger.get("pool/armor", 0.0)) + float(Enemy.ledger.get("pool/shield", 0.0))
	check(is_equal_approx(pools0, 4.0), "and counted by the pool it came off")
	Enemy.ch_mult = {"blast": 2.0}
	Enemy.src = "blast"
	e.apply_burn(1.0, m)
	check(is_equal_approx(float(Enemy.ledger.get("blast", 0.0)), 2.0), "the lab's dial doubles one channel")
	e.apply_burn(1.0, m)
	check(is_equal_approx(float(Enemy.ledger.get("burn", 0.0)), 5.0), "and leaves the others alone")
	Enemy.ch_mult = {}
	var h: float = e.pools["health"]
	e.lab_cut("health", h - 2.0, "set")
	check(is_equal_approx(float(e.pools["health"]), h - 2.0) and is_equal_approx(float(Enemy.ledger.get("set", 0.0)), 2.0), "an effect that sets a pool itself is counted down its own channel")
	e.boss = true
	Enemy.src = "flash"
	e.apply_burn(1.0, m)
	check(is_equal_approx(float(Enemy.ledger.get("boss/flash", 0.0)), 1.0), "what a boss takes is counted apart")
	e.apply_burn(1.0e9, m)
	check(float(Enemy.ledger.get("waste", 0.0)) > 0.0, "raw damage past a mutant's death is counted as waste")
	RunController.sim = false
	var before := Enemy.ledger.duplicate()
	var e2 := Enemy.new()
	e2.setup("shambler", run.growth, 0.0, 1.0, false)
	add_child(e2)
	e2.apply_burn(3.0, m)
	e2.lab_cut("health", 1.0, "set")
	check(Enemy.ledger == before and is_equal_approx(float(e2.pools["health"]), 1.0), "a real fight counts nothing and plays the same")
	e.queue_free()
	e2.queue_free()
	run.queue_free()
	await get_tree().process_frame
	print("\nv0.9.66 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
