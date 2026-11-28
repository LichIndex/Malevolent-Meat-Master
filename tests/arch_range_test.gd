extends Node
## LAB (archetypes): the Range family (the Hunter and the Slow Burn). Its rules are in the engine but switched off: only content that carries their
## mechanics turns them on, and no shipped content does. This checks both halves.

const TEST_SAVE := "user://arch_range_test_save.json"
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


const RANGE_KEYS := ["standoff", "trophy", "furthest", "elite_far", "long_barrel", "age_start", "age_pass", "age_oldest", "ripe", "age_slow", "elite_fuel"]


func _hp(e: Enemy) -> float:
	return float(e.pools["health"]) + float(e.pools["shield"]) + float(e.pools["armor"])


func _landed(e: Enemy) -> float:
	return e.burns[0].damage_sum if e.burns.has(0) else 0.0


func _tick_dmg(e: Enemy, t: float) -> float:
	var h0 := _hp(e)
	run._dot_tick(t)
	return h0 - _hp(e)


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	RunController.sim = true
	G.new_game()
	var found := []
	for sid in SetDB.SETS:
		for n in SetDB.SETS[sid]["bonus"]:
			for k in SetDB.SETS[sid]["bonus"][n]["mechanics"]:
				if k in RANGE_KEYS:
					found.append("%s %s" % [sid, k])
	for tbl in [ItemDB.BEHAVIORS, ItemDB.KEYSTONES, ItemDB.ARCHETYPES, FuelDB.FUELS]:
		for id in tbl:
			for k in tbl[id].get("mechanics", {}):
				if k in RANGE_KEYS:
					found.append("%s %s" % [id, k])
	ExoticDB.ensure()
	for xid in ExoticDB.EXOTICS:
		for k in ExoticDB.EXOTICS[xid]["bonus"]["mechanics"]:
			if k in RANGE_KEYS:
				found.append("%s %s" % [xid, k])
	check(found.is_empty(), "no shipped set, keystone, lane, fuel, behavior or exotic carries a Range lab rule %s" % str(found))
	check(not Balance.KEY_SCALES, "a keystone's part is the slot's T4 baseline, as shipped")
	# the stacks' own arithmetic
	var bs := BurnStacks.new()
	bs.add(1.0, 10, 20.0, 10.0)
	bs.add(1.0, 10, 22.0, 12.0)
	check(is_equal_approx(bs.oldest_age(13.0), 3.0) and is_equal_approx(bs.oldest_age(21.0), 9.0), "the oldest live stack's age (3 s, then 9 s once the first lot has run out)")
	check(is_equal_approx(bs.aged_damage(13.0, 1.0, 10.0), 10.0 * 4.0 + 10.0 * 2.0) and is_equal_approx(bs.aged_damage(13.0, 1.0, 10.0, 2.0), 10.0 * 6.0 + 10.0 * 4.0),
		"aging, and aging with a head start")
	await _start()
	var th: Flamethrower = run.player.thrower
	var beh: Dictionary = th.tanks[0]["behaviors"]
	var muzzle := run.player.muzzle_position()
	var aim := run.player.aim_radians()
	var at := muzzle + Vector2.from_angle(aim) * 120.0
	var burn := float(run.lo["tanks"][0]["burn"])
	# ---- the Hunter
	var a := _mutant(at)
	run._on_units_fired(10, 0)
	var d0 := _landed(a)
	check(d0 > 0.0 and run._trophies == 0, "the shipped gun lands its stacks and counts no trophies")
	beh["trophy"] = 0.01
	beh["trophy_cap"] = 3.0
	run._trophies = 20
	run._on_units_fired(10, 0)
	var d1 := _landed(a) - d0
	check(is_equal_approx(d1 / d0, 1.2), "Trophy: twenty elites dead and the gun hits x%.2f" % (d1 / d0))
	run._trophies = 1000
	var l0 := _landed(a)
	run._on_units_fired(10, 0)
	check(is_equal_approx((_landed(a) - l0) / d0, 4.0), "Trophy: it stops at its cap (x%.2f)" % ((_landed(a) - l0) / d0))
	beh.erase("trophy")
	run._trophies = 0
	var el := _mutant(at + Vector2(0, 400))
	el.elite = true
	run._kill(el)
	check(run._trophies == 1, "an elite killed is a trophy")
	run._kill(_mutant(at + Vector2(0, 400)))
	check(run._trophies == 1, "a plain mutant is not")
	_clear()
	a = _mutant(at)
	beh["standoff"] = 1.0
	beh["standoff_px"] = 60.0
	run._on_units_fired(10, 0)
	var s_far := _landed(a)
	beh["standoff_px"] = 400.0
	run._on_units_fired(10, 0)
	var s_near := _landed(a) - s_far
	check(is_equal_approx(s_far / d0, 2.0) and is_equal_approx(s_near / d0, 1.0), "Standoff: x%.1f with nothing close, x%.1f with a mutant inside the line" % [s_far / d0, s_near / d0])
	beh.erase("standoff")
	_clear()
	a = _mutant(muzzle + Vector2.from_angle(aim) * 90.0)
	var b := _mutant(muzzle + Vector2.from_angle(aim) * 150.0)
	beh["furthest"] = 2.0
	run._on_units_fired(10, 0)
	check(is_equal_approx(_landed(a) / d0, 1.0) and is_equal_approx(_landed(b) / d0, 3.0), "Furthest: the far mutant of two takes x%.1f, the near one x%.1f" % [_landed(b) / d0, _landed(a) / d0])
	beh.erase("furthest")
	_clear()
	a = _mutant(at)
	a.elite = true
	beh["far_bonus"] = 1.0
	run._on_units_fired(10, 0)
	var e_plain := _landed(a)
	beh["elite_far"] = 1.0
	run._on_units_fired(10, 0)
	var e_far := _landed(a) - e_plain
	check(is_equal_approx(e_far / e_plain, 2.0), "Painted: a close elite takes the far bonus (x%.1f)" % (e_far / e_plain))
	beh.erase("elite_far")
	beh.erase("far_bonus")
	_clear()
	# ---- the Slow Burn
	beh["age_bonus"] = 1.0
	beh["age_cap"] = 10.0
	run.clock = 100.0
	a = _mutant(at)
	a.add_stacks(0, 1.0, 10, 100.0 + burn + 50.0, 100.0)
	var t0 := _tick_dmg(a, 100.0)
	var t2 := _tick_dmg(a, 102.0)
	check(t0 > 0.0 and is_equal_approx(t2 / t0, 3.0), "Aging: a stack two seconds old hits x%.2f" % (t2 / t0))
	beh["age_start"] = 1.0
	var t2s := _tick_dmg(a, 102.0)
	check(is_equal_approx(t2s / t0, 4.0), "Head start: stacks count a second older (x%.2f)" % (t2s / t0))
	beh.erase("age_start")
	a.add_stacks(0, 1.0, 10, 102.0 + burn + 50.0, 102.0)
	var mixed := _tick_dmg(a, 102.0)
	beh["age_oldest"] = 1.0
	var marinade := _tick_dmg(a, 102.0)
	check(is_equal_approx(mixed / t0, 4.0) and is_equal_approx(marinade / t0, 6.0), "Marinade: everything on it burns as old as its oldest stack (x%.1f to x%.1f)" % [mixed / t0, marinade / t0])
	beh.erase("age_oldest")
	beh["ripe"] = 1.0
	beh["ripe_s"] = 4.0
	var unripe := _tick_dmg(a, 103.0)
	var ripe := _tick_dmg(a, 104.0)
	check(is_equal_approx(unripe / t0, 4.0 + 2.0) and is_equal_approx(ripe / t0, (5.0 + 3.0) * 2.0), "Ripe: from four seconds old the fuel on it hits twice as hard (x%.1f at three, x%.1f at four)" % [unripe / t0, ripe / t0])
	beh.erase("ripe")
	beh["age_slow"] = 0.1
	beh["age_slow_cap"] = 0.6
	run._dot_tick(103.0)
	var slow3 := a.slow
	run._dot_tick(110.0)
	check(is_equal_approx(slow3, 0.3) and is_equal_approx(a.slow, 0.6), "Thick Syrup: it walks slower by the second (%.2f at three, %.2f at its cap)" % [slow3, a.slow])
	beh.erase("age_slow")
	b = _mutant(at + Vector2(40, 0))
	var far_one := _mutant(at + Vector2(0, 600))
	beh["age_pass"] = 1.0
	run.clock = 105.0
	run._kill(a)
	check(is_equal_approx(float(run._age_credit.get(b.get_instance_id(), 0.0)), 5.0) and not run._age_credit.has(far_one.get_instance_id()),
		"Leftovers: a mutant that dies passes its five seconds on to the nearest, and to nothing far off")
	b.add_stacks(0, 1.0, 10, 105.0 + burn + 50.0, 105.0)
	var passed_on := _tick_dmg(b, 105.0)
	check(is_equal_approx(passed_on / t0, 6.0), "Leftovers: fresh stacks on it burn five seconds old (x%.1f)" % (passed_on / t0))
	beh.erase("age_pass")
	var plain := _tick_dmg(b, 105.0)
	check(is_equal_approx(plain / t0, 1.0), "without the rule the credit counts for nothing")
	# ---- a keystone's part
	var key_it := {"base": "key_fever_grip", "tier": 5}
	var k4: Dictionary = G.part_stats(key_it).duplicate(true)
	Balance.KEY_SCALES = true
	var k5: Dictionary = G.part_stats(key_it).duplicate(true)
	Balance.KEY_SCALES = false
	check(float(k5.get("heat_cap", 0.0)) > float(k4.get("heat_cap", 0.0)), "KEY_SCALES: a keystone's part follows its tier (heat cap %.0f to %.0f)" % [float(k4.get("heat_cap", 0.0)), float(k5.get("heat_cap", 0.0))])
	print("arch_range_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
