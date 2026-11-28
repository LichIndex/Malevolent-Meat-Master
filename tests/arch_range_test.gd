extends Node
## Archetypes: the Range family (Hunter and Slow Burn — shipped content + engine rule checks).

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

	# ---- 1. Shipped content carries Hunter and Slow Burn rules
	var md: Dictionary = SetDB.SETS["meltdown"]["bonus"]
	check(md[2]["mechanics"].has("elite_fuel") and md[3]["mechanics"].has("elite_bonus") and md[4]["mechanics"].has("far_bonus"),
		"Meltdown carries Big Game (2p), Meltdown (3p), and Overhorizon (4p)")
	check(ItemDB.KEYSTONES.has("trophy_rack") and ItemDB.KEYSTONES["trophy_rack"]["mechanics"].has("trophy"),
		"Trophy Rack keystone is shipped")
	var sc: Dictionary = SetDB.SETS["slow_cooker"]["bonus"]
	check(sc[2]["mechanics"].has("chill") and sc[3]["mechanics"].has("ripe") and sc[4]["mechanics"].has("age_bonus"),
		"Slow Cooker carries Low Simmer (2p), Ripe (3p), and Slow Cook (4p)")
	check(ItemDB.KEYSTONES.has("marinade") and ItemDB.KEYSTONES["marinade"]["mechanics"].has("age_oldest") and ItemDB.BEHAVIORS.has("head_start"),
		"Marinade keystone and Head Start behavior are shipped")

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
	check(d0 > 0.0 and run._trophies == 0, "the starter gun lands its stacks and starts at 0 trophies")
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

	# ---- the Slow Burn
	beh["age_bonus"] = 1.0
	beh["age_cap"] = 10.0
	run.clock = 100.0
	a = _mutant(at)
	a.add_stacks(0, 1.0, 10, 100.0 + burn + 50.0, 100.0)
	var t0 := _tick_dmg(a, 100.0)
	var t2 := _tick_dmg(a, 102.0)
	check(t0 > 0.0 and is_equal_approx(t2 / t0, 3.0), "Aging: a stack two seconds old hits x%.2f" % (t2 / t0))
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
	beh.erase("age_bonus")
	beh.erase("age_cap")
	run.queue_free()
	await _frames(2)
	print("arch_range_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
