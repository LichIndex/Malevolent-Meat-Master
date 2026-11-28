extends Node
## LAB (archetypes): the Blanket's kit. Its rules are in the engine but switched off: only content that carries their
## mechanics turns them on, and no shipped content does. This checks both halves.

const TEST_SAVE := "user://arch_blanket_test_save.json"
var passed := 0
var failed := 0
var G
var run: RunController


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _mutant(pos: Vector2) -> Enemy:
	var e := Enemy.new()
	var g := {"health": 1.17, "armor": 1.17, "shield": 1.17}
	e.setup(EnemyDB.TYPES.keys()[0], g, 10.0, 0.0, false, "", null)
	for p in Enemy.POOLS:
		e.max_pools[p] = 500000.0
		e.pools[p] = 500000.0
	e.position = pos
	e.target = pos
	run.world.add_child(e)
	run.enemies.append(e)
	return e


func _start() -> void:
	Settings.fire_quality = 0
	FireSim.auto_quality = false
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	for e in run.enemies.duplicate():
		e.vanish()
	run.enemies.clear()
	run.player.thrower.bot_trigger = 0


func _clear() -> void:
	for e in run.enemies.duplicate():
		e.vanish()
	run.enemies.clear()
	run._dead_alight = PackedFloat64Array()


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	RunController.sim = true
	# ---- switched off in the shipped game
	G.new_game()
	var found := []
	for sid in SetDB.SETS:
		for n in SetDB.SETS[sid]["bonus"]:
			for k in SetDB.SETS[sid]["bonus"][n]["mechanics"]:
				if k in RunController.BLK_KEYS:
					found.append("%s %s" % [sid, k])
	for tbl in [ItemDB.BEHAVIORS, ItemDB.KEYSTONES, ItemDB.ARCHETYPES, FuelDB.FUELS]:
		for id in tbl:
			for k in tbl[id].get("mechanics", {}):
				if k in RunController.BLK_KEYS:
					found.append("%s %s" % [id, k])
	ExoticDB.ensure()
	for xid in ExoticDB.EXOTICS:
		for k in ExoticDB.EXOTICS[xid]["bonus"]["mechanics"]:
			if k in RunController.BLK_KEYS:
				found.append("%s %s" % [xid, k])
	check(found.is_empty(), "no shipped set, keystone, lane, fuel, behavior or exotic carries a Blanket lab rule %s" % str(found))
	check(not Balance.T5FX.values().has("wholehog"), "no shipped set's five-piece effect is Whole Hog's")
	await _start()
	var th: Flamethrower = run.player.thrower
	var muzzle := run.player.muzzle_position()
	var aim := run.player.aim_radians()
	var at := muzzle + Vector2.from_angle(aim) * 120.0
	var a := _mutant(at)
	th.fuel[0] = 50.0
	run._on_units_fired(10, 0)
	run._dot_tick(run.clock + 0.25)
	check(a.stack_count() == 10 and not run._blk_rules() and run.blk_ticks == 0 and is_equal_approx(th.fuel[0], 50.0),
			"the shipped gun: ten units land ten stacks, nothing is counted, no fuel comes back")
	var burn := float(run.lo["tanks"][0]["burn"])
	run._dot_tick(run.clock + burn + 1.0)
	check(a.stack_count() == 0, "the shipped fuel does not cling: its stacks run out")
	run.queue_free()
	await _frames(2)
	# ---- switched on, as the lab's overrides do
	G.new_game()
	FuelDB.FUELS[G.mounted[0] if "mounted" in G else "fuel_lard"]["mechanics"] = {"clings": 1.0}
	await _start()
	th = run.player.thrower
	var beh: Dictionary = th.tanks[0]["behaviors"]
	if not beh.has("clings"):
		beh["clings"] = 1.0
	run._blk_state = -1
	muzzle = run.player.muzzle_position()
	aim = run.player.aim_radians()
	at = muzzle + Vector2.from_angle(aim) * 120.0
	burn = float(run.lo["tanks"][0]["burn"])
	# Clings
	a = _mutant(at)
	run.clock = 100.0
	run._on_units_fired(10, 0)
	run._dot_tick(run.clock + burn + 1.0)
	check(a.stack_count() == 1, "Clings: when the fire runs out one stack stays (%d)" % a.stack_count())
	run._dot_tick(run.clock + burn * 3.0 + 2.0)
	check(a.stack_count() == 1, "Clings: and it goes on staying")
	check(run.alight_n == 1, "the count: one mutant alight (%d)" % run.alight_n)
	# Fresh Ground
	_clear()
	beh["fresh"] = 1.0
	a = _mutant(at)
	th.fuel[0] = 50.0
	run.clock = 200.0
	run._on_units_fired(10, 0)
	check(is_equal_approx(th.fuel[0], 60.0), "Fresh Ground: a volley that lights a new mutant gives its fuel back (%.0f)" % th.fuel[0])
	run._on_units_fired(10, 0)
	check(is_equal_approx(th.fuel[0], 60.0), "Fresh Ground: a volley onto a mutant already alight gives none")
	beh.erase("fresh")
	beh["fresh_fuel"] = 7.0
	var b2 := _mutant(at + Vector2(0, 4))
	th.fuel[0] = 50.0
	run._on_units_fired(10, 0)
	check(is_equal_approx(th.fuel[0], 57.0) and b2.stack_count() == 10, "Fresh Ground, by the mutant: each one lit that was not alight puts fuel back (%.0f)" % th.fuel[0])
	beh.erase("fresh_fuel")
	# Catching
	_clear()
	beh["catching"] = 1
	beh["catch_deg"] = 20.0
	beh["catch_reach"] = 0.25
	var half := deg_to_rad(float(run.lo["cone"]) * 0.5)
	a = _mutant(at)
	var side := _mutant(muzzle + Vector2.from_angle(aim + half + deg_to_rad(15.0)) * 200.0)
	var far := _mutant(muzzle + Vector2.from_angle(aim + half + deg_to_rad(60.0)) * 120.0)
	run.clock = 300.0
	run._on_units_fired(10, 0)
	check(a.stack_count() == 10 and side.stack_count() == 10 and far.stack_count() == 0, "Catching: the one just outside the flame is lit too, the far one is not (%d, %d, %d)" % [a.stack_count(), side.stack_count(), far.stack_count()])
	run._on_units_fired(10, 0)
	check(side.stack_count() == 10, "Catching: it lights, it does not feed: a mutant already alight gets nothing more")
	beh.erase("catching")
	# Seeps Through
	_clear()
	beh["seep"] = 0.5
	beh["seep_n"] = 3
	beh["seep_r"] = 200.0
	a = _mutant(at)
	side = _mutant(at + Vector2(0, 150))
	run.clock = 400.0
	run._on_units_fired(10, 0)
	check(side.stack_count() == 0, "Seeps Through: nothing seeps from a mutant that was not alight")
	run._on_units_fired(10, 0)
	check(side.stack_count() == 5, "Seeps Through: fuel landing on a mutant already alight seeps at half onto the nearest that is not (%d)" % side.stack_count())
	beh.erase("seep")
	# Kindling
	_clear()
	beh["kindling"] = 6
	a = _mutant(at)
	run.clock = 500.0
	run._on_units_fired(10, 0)
	check(a.stack_count() == 16, "Kindling: a mutant catching for the first time takes six more (%d)" % a.stack_count())
	run._on_units_fired(10, 0)
	check(a.stack_count() == 26, "Kindling: only the first time")
	beh.erase("kindling")
	# Crowd-Pleaser
	_clear()
	var five := []
	for i in 5:
		five.append(_mutant(at + Vector2(0, float(i - 2) * 3.0)))
	run.clock = 600.0
	run._on_units_fired(1, 0)
	run._dot_tick(run.clock)
	var plain: float = five[0].burns[0].damage_sum
	beh["crowd"] = 0.5
	beh["crowd_n"] = 5
	_clear()
	five.clear()
	for i in 5:
		five.append(_mutant(at + Vector2(0, float(i - 2) * 3.0)))
	run._blk_last_hits = 0
	run._on_units_fired(1, 0)
	var first: float = five[0].burns[0].damage_sum
	run._on_units_fired(1, 0)
	var second: float = five[0].burns[0].damage_sum - first
	check(is_equal_approx(first, plain) and is_equal_approx(second / plain, 1.5), "Crowd-Pleaser: once a volley has touched five, the next hits x%.2f" % (second / plain))
	beh.erase("crowd")
	# Sprinkler
	_clear()
	beh["sprinkler"] = 120.0
	beh["sprinkler_s"] = 2.0
	side = _mutant(muzzle + Vector2.from_angle(aim + deg_to_rad(60.0)) * 120.0)
	run.clock = 700.0            # sin = 0: straight ahead
	run._on_units_fired(10, 0)
	var miss := side.stack_count()
	run.clock = 700.5            # a quarter of the way round: the far end of the swing
	run._on_units_fired(10, 0)
	check(miss == 0 and side.stack_count() == 10, "Sprinkler: the flame swings out to the end of its arc and back (%d, then %d)" % [miss, side.stack_count()])
	beh.erase("sprinkler")
	# Candidates flown for survey 7
	_clear()
	beh["cling_more"] = 1.0
	a = _mutant(at)
	run.clock = 720.0
	run._on_units_fired(10, 0)
	run._on_units_fired(10, 0)
	check(a.stack_count() == 30, "candidate, Clings doubled: a mutant already alight takes two stacks a unit (%d)" % a.stack_count())
	beh.erase("cling_more")
	beh["roast"] = 5
	beh["roast_n"] = 1
	run._blk_state = -1
	run._blk_tank = -1
	var before_r := a.stack_count()
	run._dot_tick(run.clock + 2.0)
	check(a.stack_count() == before_r + 5, "candidate, the fire feeds itself: a mutant alight takes stacks with no volley (%d)" % (a.stack_count() - before_r))
	beh.erase("roast")
	beh["cling_fuel"] = 4.0
	run._blk_state = -1
	run._blk_tank = -1
	th.fuel[0] = 10.0
	run._dot_tick(run.clock + 2.25)
	check(is_equal_approx(th.fuel[0], 10.0 + 4.0 * Balance.TICK_INTERVAL), "candidate, fuel from the count: one alight trickles fuel back (%.2f)" % th.fuel[0])
	beh.erase("cling_fuel")
	beh["glob_light"] = 6
	beh["glob_s"] = 0.5
	beh["glob_r"] = 150.0
	var far_knot := _mutant(at + Vector2(900, 0))
	run.clock = 730.0
	run._on_units_fired(1, 0)
	check(far_knot.stack_count() == 6, "candidate, globs: a glob lights a knot the flame cannot reach (%d)" % far_knot.stack_count())
	beh.erase("glob_light")
	run._blk_tank = -1
	# Mist
	_clear()
	beh["mist"] = 4
	beh["mist_s"] = 2.0
	run._blk_state = -1
	run.clock = 750.0
	run._on_units_fired(1, 0)                 # the flame passes over empty ground
	var late := _mutant(at)
	run.clock = 751.0
	run._dot_tick(run.clock)
	check(late.stack_count() == 4, "Mist: a mutant that walks into where the flame was catches (%d)" % late.stack_count())
	_clear()
	run._mist.clear()
	run.clock = 760.0
	run._on_units_fired(1, 0)
	late = _mutant(at)
	run.clock = 763.0
	run._dot_tick(run.clock)
	check(late.stack_count() == 0, "Mist: and it does not hang for long")
	beh.erase("mist")
	# The Dead Count, the count, Whole Hog, Ferment
	_clear()
	beh["dead_count"] = 6.0
	run._blk_state = -1
	run._blk_dead = 0.0
	run.clock = 800.0
	var pack := []
	for i in 4:
		pack.append(_mutant(at + Vector2(0, float(i - 2) * 3.0)))
	run._on_units_fired(10, 0)
	run._dot_tick(run.clock)
	check(run.alight_n == 4, "the count: four alight (%d)" % run.alight_n)
	for p in Enemy.POOLS:
		pack[0].pools[p] = 0.0
		pack[0].max_pools[p] = 1.0
	pack[0].pools["health"] = 0.001
	run._dot_tick(run.clock + 0.25)
	run._dot_tick(run.clock + 0.5)
	check(pack[0].dead and run.alight_n == 4, "The Dead Count: one died alight and still counts (%d)" % run.alight_n)
	run._dot_tick(run.clock + 8.0)
	check(run.alight_n == 3, "The Dead Count: for a while (%d after)" % run.alight_n)
	run._blk_heads = 3
	pack[1].elite = true
	run._dot_tick(run.clock + 8.1)
	check(run.alight_n == 5, "Head Count: an elite alight counts as three (%d)" % run.alight_n)
	run._blk_heads = 0
	pack[1].elite = false
	run.lo["t5fx"] = {"wholehog": 1.0}
	Balance.WHOLE_HOG_PER = 0.1
	Balance.WHOLE_HOG_CAP = 0.2
	Enemy.ledger.clear()
	run._on_units_fired(10, 0)
	run._dot_tick(run.clock + 8.25)
	var tb := float(Enemy.ledger.get("tick_base", 0.0))
	var tf := float(Enemy.ledger.get("tick_final", 0.0))
	check(tb > 0.0 and is_equal_approx(tf / tb, 1.2), "Whole Hog: three alight at 10%% each, held at its cap of 20%% (x%.2f)" % (tf / maxf(0.0001, tb)))
	run.lo["t5fx"] = {}
	Balance.WHOLE_HOG_PER = 0.05
	Balance.WHOLE_HOG_CAP = 1.0
	print("arch_blanket_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
