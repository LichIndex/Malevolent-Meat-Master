extends Node
## LAB (archetypes): the State family (the Furnace and the Frenzy). Its rules are in the engine but switched off: only content that carries their
## mechanics turns them on, and no shipped content does. This checks both halves.

const TEST_SAVE := "user://arch_state_test_save.json"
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


const STATE_KEYS := ["frenzy", "frenzy_cap", "frenzy_free", "streak_leak", "streak_floor", "streak_x", "kill_vent", "hot_fuel", "hot_floor", "streak_cool", "boom_hp", "boom_fuel", "boom_half", "boom_exec", "boom_chain", "weakest", "carrier", "pk_share", "pk_fuel", "pk_hot", "brawl", "close_fuel"]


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
				if k in STATE_KEYS:
					found.append("%s %s" % [sid, k])
	for tbl in [ItemDB.BEHAVIORS, ItemDB.KEYSTONES, ItemDB.ARCHETYPES, FuelDB.FUELS]:
		for id in tbl:
			for k in tbl[id].get("mechanics", {}):
				if k in STATE_KEYS:
					found.append("%s %s" % [id, k])
	ExoticDB.ensure()
	for xid in ExoticDB.EXOTICS:
		for k in ExoticDB.EXOTICS[xid]["bonus"]["mechanics"]:
			if k in STATE_KEYS:
				found.append("%s %s" % [xid, k])
	check(found.is_empty(), "no shipped set, keystone, lane, fuel, behavior or exotic carries a State lab rule %s" % str(found))
	var carried := []
	for sid in Balance.T5FX:
		if String(Balance.T5FX[sid]).begins_with("frenzy"):
			carried.append(sid)
	check(carried.is_empty(), "no shipped set carries the Frenzy's five-piece effect %s" % str(carried))
	await _start()
	var th: Flamethrower = run.player.thrower
	var beh: Dictionary = th.tanks[0]["behaviors"]
	var cap := float(th.tanks[0]["capacity"])
	# the shipped gun
	th.frenzy_streak = 40.0
	th.heat = th.heat_cap
	check(is_equal_approx(th.frenzy_bonus(), 0.0) and is_equal_approx(th._frenzy_cost(), 1.0) and is_equal_approx(th._hot_cost(), 1.0),
		"the shipped gun: a streak adds no flow, and neither the streak nor the heat makes fuel cheaper")
	# ---- the Frenzy
	beh["frenzy"] = 0.02
	beh["frenzy_cap"] = 1.0
	check(is_equal_approx(th.frenzy_bonus(), 0.8), "Seasons: forty points of streak, +%d%% flow" % roundi(th.frenzy_bonus() * 100.0))
	th.frenzy_streak = 500.0
	check(is_equal_approx(th.frenzy_bonus(), 1.0), "Seasons: it stops at its cap")
	check(is_equal_approx(th._frenzy_cost(), 1.0), "the added flow takes fuel like any other until it is made free")
	beh["frenzy_free"] = 1.0
	check(is_equal_approx(th._frenzy_cost(), 0.5), "made free, twice the flow takes the same fuel a second (x%.2f a unit)" % th._frenzy_cost())
	th.heat = 0.0
	th.frenzy_streak = 0.0
	var m0 := th._flow_mult()
	th.frenzy_streak = 500.0
	check(is_equal_approx(th._flow_mult() / m0, 2.0), "and the gun pours twice as fast")
	beh.erase("frenzy")
	beh.erase("frenzy_free")
	th.frenzy_streak = 0.0
	run.streak = 0.0
	run.streak_t = run.clock
	var a := _mutant(run.player.muzzle_position() + Vector2(0, 500))
	run._kill(a)
	var plain := run.streak
	beh["streak_x"] = 1.0
	th.heat = th.heat_cap * 0.5
	beh["kill_vent"] = 0.1
	run._kill(_mutant(run.player.muzzle_position() + Vector2(0, 500)))
	check(is_equal_approx(plain, 1.0) and is_equal_approx(run.streak, 3.0), "a kill is a point of streak, and two with kills counting double")
	check(is_equal_approx(th.heat / th.heat_cap, 0.4), "a kill vents a tenth of the heat cap")
	beh.erase("streak_x")
	beh.erase("kill_vent")
	run.streak = 100.0
	run.streak_t = run.clock
	run.clock += 5.0
	check(is_equal_approx(run.streak_now(Balance.STREAK_HOLD, Balance.STREAK_DECAY), 100.0), "the shipped streak holds for its six seconds")
	run._stk_leak = 0.1
	run._stk_floor = 0.0
	check(absf(run.streak_now(Balance.STREAK_HOLD, Balance.STREAK_DECAY) - 100.0 * exp(-0.5)) < 0.01, "a leaking streak loses a tenth of itself a second (%.1f after five)" % run.streak_now(Balance.STREAK_HOLD, Balance.STREAK_DECAY))
	run._stk_floor = 80.0
	check(is_equal_approx(run.streak_now(Balance.STREAK_HOLD, Balance.STREAK_DECAY), 80.0), "and never reads under its floor")
	run._stk_leak = 0.0
	run._stk_floor = 0.0
	run.streak = 30.0
	run.streak_t = run.clock
	check(run._fx_when("streak", th, 0) and not run._fx_when("hot", th, 0), "Feeding Time's condition: a streak of %d or more" % int(Balance.T5FX_STREAK))
	run.streak = 5.0
	check(not run._fx_when("streak", th, 0), "and not under it")
	beh["streak_cool"] = 20.0
	th.frenzy_streak = 30.0
	th.heat = 0.0
	th.fuel[0] = cap
	th.bot_trigger = 1
	th._process(0.016)
	th._process(0.5)
	var cool_heat := th.heat
	th.frenzy_streak = 5.0
	th._process(0.5)
	check(cool_heat < 0.5 and th.heat > 3.0, "at a streak of 20 the gun makes no heat (%.2f), and under it the gun heats (%.1f)" % [cool_heat, th.heat])
	th.bot_trigger = 0
	th._process(0.016)
	beh.erase("streak_cool")
	th.frenzy_streak = 0.0
	# ---- the Furnace
	beh["hot_fuel"] = 0.6
	th.heat = th.heat_cap
	var full := th._hot_cost()
	th.heat = th.heat_cap * 0.5
	check(is_equal_approx(full, 0.4) and is_equal_approx(th._hot_cost(), 0.7), "Hot fuel: a unit takes 60% less at full heat and 30% less at half")
	beh.erase("hot_fuel")
	_clear()
	_mutant(run.player.muzzle_position() + Vector2(0, 500))
	th.bot_trigger = 0
	th.field_live = true
	th._lock = 0.0
	th.heat = th.heat_cap * 0.8
	beh["hot_floor"] = 0.5
	for i in 40:
		th.field_live = true
		th._process(0.5)
	check(is_equal_approx(th.heat / th.heat_cap, 0.5), "Hot floor: with mutants about the gun does not cool under half (%.2f)" % (th.heat / th.heat_cap))
	for i in 40:
		th.field_live = false
		th._process(0.5)
	check(th.heat < th.heat_cap * 0.05, "and with none about it cools all the way")
	beh.erase("hot_floor")
	# ---- the Crowd family's blast
	_clear()
	var d1 := _mutant(run.player.muzzle_position() + Vector2(300, 300))
	var d2 := _mutant(run.player.muzzle_position() + Vector2(350, 300))
	var d3 := _mutant(run.player.muzzle_position() + Vector2(300, 900))
	var hp_d := 1500000.0
	run._kill(d1)
	run._dot_tick(run.clock + 0.25)
	check(is_equal_approx(float(d2.pools["health"]) + float(d2.pools["shield"]) + float(d2.pools["armor"]), hp_d), "the shipped game: a death blasts nothing")
	beh["boom_hp"] = 0.5
	beh["boom_r"] = 100.0
	d1 = _mutant(run.player.muzzle_position() + Vector2(300, 300))
	run._kill(d1)
	run._dot_tick(run.clock + 0.5)
	var left2 := float(d2.pools["health"]) + float(d2.pools["shield"]) + float(d2.pools["armor"])
	var left3 := float(d3.pools["health"]) + float(d3.pools["shield"]) + float(d3.pools["armor"])
	check(is_equal_approx(left2, hp_d * 0.5) and is_equal_approx(left3, hp_d), "The blast: a death lands half the dead mutant's health on what stands within reach (%.0f left), and nothing further off" % left2)
	_clear()
	var h1 := _mutant(run.player.muzzle_position() + Vector2(300, 300))
	var h2 := _mutant(run.player.muzzle_position() + Vector2(350, 300))
	beh["boom_half"] = 0.25
	h1.pools["health"] = float(h1.max_pools["health"]) * 0.4
	run._dot_tick(run.clock + 0.75)
	run._dot_tick(run.clock + 1.0)
	var h2_left := float(h2.pools["health"]) + float(h2.pools["shield"]) + float(h2.pools["armor"])
	run._dot_tick(run.clock + 1.25)
	check(is_equal_approx(h2_left, hp_d * 0.75) and is_equal_approx(float(h2.pools["health"]) + float(h2.pools["shield"]) + float(h2.pools["armor"]), h2_left),
		"Short Fuse: a mutant under half health blasts a quarter of its full health into its neighbour, once")
	beh.erase("boom_half")
	beh.erase("boom_hp")
	_clear()
	# ---- the first kill, and the carrier
	var mz := run.player.muzzle_position()
	var am := run.player.aim_radians()
	var w1 := _mutant(mz + Vector2.from_angle(am) * 100.0)
	var w2 := _mutant(mz + Vector2.from_angle(am) * 140.0)
	run._on_units_fired(10, 0)
	var w_plain: float = w1.burns[0].damage_sum
	w2.pools["health"] = float(w2.pools["health"]) * 0.5
	beh["weakest"] = 3.0
	var w1_0: float = w1.burns[0].damage_sum
	var w2_0: float = w2.burns[0].damage_sum
	run._on_units_fired(10, 0)
	check(is_equal_approx((w2.burns[0].damage_sum - w2_0) / w_plain, 4.0) and is_equal_approx((w1.burns[0].damage_sum - w1_0) / w_plain, 1.0),
		"First kill: the mutant with the least health left in the flame takes the volley x4, the other x1")
	beh.erase("weakest")
	_clear()
	w1 = _mutant(mz + Vector2.from_angle(am) * 100.0)
	var side := _mutant(mz + Vector2.from_angle(am) * 100.0 + Vector2.from_angle(am + PI * 0.5) * 80.0)
	beh["carrier"] = 1.0
	beh["carrier_n"] = 2.0
	beh["carrier_r"] = 100.0
	run._on_units_fired(10, 0)
	check(side.burns.has(0) and side.burns[0].stack_count == w1.burns[0].stack_count and w1.burns[0].stack_count > 0,
		"Carrier: a volley's stacks also land on a neighbour outside the flame (%d and %d)" % [w1.burns[0].stack_count, side.burns[0].stack_count if side.burns.has(0) else 0])
	beh.erase("carrier")
	# ---- the Brawler
	_clear()
	var b1 := _mutant(mz + Vector2.from_angle(am) * 90.0)
	run._on_units_fired(10, 0)
	var b_plain: float = b1.burns[0].damage_sum
	beh["brawl"] = 0.5
	beh["brawl_cap"] = 3.0
	beh["brawl_r"] = 100.0
	run._brawl = 0.0
	run._brawl_t = run.clock - 1.0
	var b_0: float = b1.burns[0].damage_sum
	run._on_units_fired(10, 0)
	var x1: float = (b1.burns[0].damage_sum - b_0) / b_plain
	run.clock += 1.0
	b_0 = b1.burns[0].damage_sum
	run._on_units_fired(10, 0)
	var x2: float = (b1.burns[0].damage_sum - b_0) / b_plain
	b1.position = mz + Vector2.from_angle(am) * 150.0
	run.clock += 1.0
	b_0 = b1.burns[0].damage_sum
	run._on_units_fired(10, 0)
	var x3: float = (b1.burns[0].damage_sum - b_0) / b_plain
	check(is_equal_approx(x1, 1.5) and is_equal_approx(x2, 2.0) and is_equal_approx(x3, 1.0),
		"Brawl: a mutant close for a second x%.1f, for two x%.1f, and with none close it drains twice as fast (x%.1f)" % [x1, x2, x3])
	beh.erase("brawl")
	b1.position = mz + Vector2.from_angle(am) * 90.0
	beh["close_fuel"] = 0.5
	beh["brawl_r"] = 100.0
	th.fuel[0] = cap * 0.5
	run._on_units_fired(10, 0)
	var back: float = th.fuel[0] - cap * 0.5
	b1.position = mz + Vector2.from_angle(am) * 150.0
	th.fuel[0] = cap * 0.5
	run._on_units_fired(10, 0)
	check(is_equal_approx(back, 5.0) and is_equal_approx(th.fuel[0], cap * 0.5), "Close fuel: with a mutant close, half of ten units' fuel comes back (%.1f), and none with it further off" % back)
	beh.erase("close_fuel")
	print("arch_state_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
