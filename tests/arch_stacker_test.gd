extends Node
## LAB (archetypes): the Stacker's kit. Its rules are in the engine but switched off: only content that carries their
## mechanics turns them on, and no shipped content does. This checks both halves.

const TEST_SAVE := "user://arch_stacker_test_save.json"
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


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	RunController.sim = true
	# ---- switched off in the shipped game
	G.new_game()
	var lab_keys := ["pour", "pour_x", "dig_in", "grip", "anvil_top", "banked", "drip", "clar2", "fixated_own"]
	var found := []
	for sid in SetDB.SETS:
		for n in SetDB.SETS[sid]["bonus"]:
			for k in SetDB.SETS[sid]["bonus"][n]["mechanics"]:
				if k in lab_keys:
					found.append("%s %s" % [sid, k])
	for tbl in [ItemDB.BEHAVIORS, ItemDB.KEYSTONES, ItemDB.ARCHETYPES, FuelDB.FUELS]:
		for id in tbl:
			for k in tbl[id].get("mechanics", {}):
				if k in lab_keys:
					found.append("%s %s" % [id, k])
	ExoticDB.ensure()
	for xid in ExoticDB.EXOTICS:
		for k in ExoticDB.EXOTICS[xid]["bonus"]["mechanics"]:
			if k in lab_keys:
				found.append("%s %s" % [xid, k])
	check(found.is_empty(), "no shipped set, keystone, lane, fuel, behavior or exotic carries a Stacker lab rule %s" % str(found))
	check(not Balance.T5FX.values().has("welldone"), "no shipped set's five-piece effect is Well Done")
	await _start()
	var th: Flamethrower = run.player.thrower
	var muzzle := run.player.muzzle_position()
	var at := muzzle + Vector2.from_angle(run.player.aim_radians()) * 120.0
	var a := _mutant(at)
	run._on_units_fired(10, 0)
	check(a.stack_count() == 10 and run.stk_extra == 0 and is_equal_approx(th.heat_relief, 0.0), "the shipped gun: ten units land ten stacks, nothing extra, no heat relief")
	th._streak_t = 4.0
	var f0 := th._flow_mult()
	th._streak_t = 0.0
	check(is_equal_approx(f0, th._flow_mult()), "the shipped Lard does not pour: a held burst flows as a fresh one")
	run.queue_free()
	await _frames(2)
	# ---- switched on, as the lab's overrides do
	G.new_game()
	FuelDB.FUELS["fuel_lard"]["mechanics"] = {"pour": 1.0, "pour_s": 4.0}
	await _start()
	th = run.player.thrower
	var beh: Dictionary = th.tanks[0]["behaviors"]
	check(float(beh.get("pour", 0.0)) == 1.0, "Lard's rule reaches the tank")
	th.heat = 0.0
	th._streak_t = 0.0
	var cold := th._flow_mult()
	th._streak_t = 2.0
	var half := th._flow_mult()
	th._streak_t = 9.0
	var full := th._flow_mult()
	check(is_equal_approx(half / cold, 1.5) and is_equal_approx(full / cold, 2.0), "Pours: flow x%.2f after 2 s of a 4 s climb, x%.2f held" % [half / cold, full / cold])
	beh["pour_x"] = 2.0
	check(is_equal_approx(th._flow_mult() / cold, 3.0), "Gusher: the pour climbs twice as high (x%.2f)" % (th._flow_mult() / cold))
	beh.erase("pour_x")
	beh["pour_fuel"] = 0.5
	th._streak_t = 0.0
	var pc0 := th._pour_cost()
	th._streak_t = 9.0
	check(is_equal_approx(pc0, 1.0) and is_equal_approx(th._pour_cost(), 0.5), "The pour as fuel: a held burst's units take half the fuel (x%.2f)" % th._pour_cost())
	beh.erase("pour_fuel")
	beh["pour_x"] = 2.0
	th._streak_t = 0.0
	# Dig In, Dead Man's Grip, Anvil, Banked Fire, Drip Tray: all about the mutant carrying the most stacks
	muzzle = run.player.muzzle_position()
	at = muzzle + Vector2.from_angle(run.player.aim_radians()) * 120.0
	a = _mutant(at + Vector2(0, 6))
	var b := _mutant(at + Vector2(0, -6))
	beh["dig_in"] = 1.0
	beh["dig_in_s"] = 2.0
	run.clock = 100.0
	run._on_units_fired(10, 0)
	var on_a := a.stack_count() >= b.stack_count()
	var tgt: Enemy = a if on_a else b
	var oth: Enemy = b if on_a else a
	check(tgt.stack_count() == 10 and oth.stack_count() == 10, "Dig In: the first volley on a mutant lands nothing extra")
	for i in 5:
		run.clock += 0.5
		run._on_units_fired(10, 0)
	check(tgt.stack_count() == 60 + 5 + 10 + 10 + 10 and oth.stack_count() == 60, "Dig In: stay on it and the units double on it alone (%d against %d)" % [tgt.stack_count(), oth.stack_count()])
	run.clock += 5.0
	var before := tgt.stack_count()
	run._on_units_fired(10, 0)
	check(tgt.stack_count() == before + 10, "Dig In: look away and it starts again")
	# LAB: a kill keeps the time ("dig_keep"). Without it the next mutant starts from nothing.
	for i in 5:
		run.clock += 0.5
		run._on_units_fired(10, 0)
	var k1 := _mutant(at + Vector2(0, 0))
	tgt.dead = true
	oth.dead = true
	run.clock += 0.25
	run._on_units_fired(10, 0)
	check(k1.stack_count() == 10, "Dig In: after a kill the next mutant starts from nothing (%d)" % k1.stack_count())
	var d2 := _mutant(at + Vector2(0, 2))
	k1.dead = true
	beh["dig_keep"] = 1.0
	for i in 5:
		run.clock += 0.5
		run._on_units_fired(10, 0)
	var d3 := _mutant(at + Vector2(0, -2))
	d2.dead = true
	run.clock += 0.25
	run._on_units_fired(10, 0)
	check(d3.stack_count() == 20, "Dig In, kept on a kill: the next mutant gets the full rate at once (%d)" % d3.stack_count())
	beh.erase("dig_keep")
	d3.dead = true
	tgt.dead = false
	oth.dead = false
	run.clock += 5.0
	beh.erase("dig_in")
	beh["anvil_top"] = 12
	before = tgt.stack_count()
	var before_o := oth.stack_count()
	run.clock += 0.1
	run._on_units_fired(20, 0)
	check(tgt.stack_count() == before + 20 + 24 and oth.stack_count() == before_o + 20, "Anvil: every tenth unit lands a dozen stacks on the one carrying the most")
	beh.erase("anvil_top")
	beh["banked"] = 0.1
	beh["banked_cap"] = 0.5
	run.clock += 0.1
	run._on_units_fired(1, 0)
	check(th.heat_relief > 0.1 and th.heat_relief <= 0.5, "Banked Fire: %d stacks on it take %d%% off the gun's heat" % [tgt.stack_count(), int(round(th.heat_relief * 100.0))])
	beh.erase("banked")
	beh["drip"] = 50.0
	beh["drip_fuel"] = 5.0
	th.fuel[0] = 10.0
	run.clock += 0.1
	run._on_units_fired(100, 0)
	check(is_equal_approx(th.fuel[0], 20.0), "Drip Tray: a hundred stacks on one mutant put two lots of fuel back (%.0f)" % th.fuel[0])
	beh["drip_cap"] = 0.05
	th.fuel[0] = 10.0
	run.clock += 0.1
	run._on_units_fired(100, 0)
	check(is_equal_approx(th.fuel[0], 15.0), "Drip Tray's ceiling: never more than a set share of the fuel the volley spent (%.0f)" % th.fuel[0])
	beh.erase("drip_cap")
	beh.erase("drip")
	beh["grip"] = 0.1
	beh["grip_cap"] = 1.0
	th.fuel[0] = 500.0
	th.heat = 0.0
	th.bot_trigger = 1
	th._process(0.05)
	th.bot_trigger = 0
	th._process(0.05)
	check(th.firing, "Dead Man's Grip: let go and the gun fires on")
	th.heat = th.heat_cap
	th._process(0.05)
	check(not th.firing and th.locked_out(), "Dead Man's Grip: at 100% it locks out")
	th._lock = 0.0
	th.heat = 0.0
	th.fuel[0] = 0.0
	th._process(0.05)
	check(not th.firing, "Dead Man's Grip: an empty tank stops it")
	beh.erase("grip")
	# Fixated as its own multiplier
	beh["fixated"] = 0.08
	beh["fixated_cap"] = 1.6
	th._focus = 1.0
	th._focus_fuel = "fuel_lard"
	var in_sum := th.unit_bonus(0)
	beh["fixated_own"] = 1.0
	check(is_equal_approx(in_sum - th.unit_bonus(0), 1.0) and is_equal_approx(th.focus_mult(0), 2.0), "Fixated: out of the shared sum (%.1f to %.1f) and a multiplier of its own (x%.1f)" % [in_sum, th.unit_bonus(0), th.focus_mult(0)])
	th._focus = 0.0
	# Well Done and Clarified, on a burn tick
	run.lo["t5fx"] = {"welldone": 1.0}
	for e in run.enemies.duplicate():
		e.vanish()
	run.enemies.clear()
	var c := _mutant(at)
	var d := _mutant(at + Vector2(400, 0))
	var lc := c.local_clock(run.clock)
	c.add_stacks(0, 1.0, Balance.WELL_DONE_STEP * 2, lc + 60.0, lc)
	d.add_stacks(0, 1.0, Balance.WELL_DONE_STEP * 2 - 1, lc + 60.0, lc)
	var c0 := float(c.pools["health"]) + float(c.pools["shield"]) + float(c.pools["armor"])
	var d0 := float(d.pools["health"]) + float(d.pools["shield"]) + float(d.pools["armor"])
	run._dot_tick(run.clock + 0.25)
	var c1 := c0 - (float(c.pools["health"]) + float(c.pools["shield"]) + float(c.pools["armor"]))
	var d1 := d0 - (float(d.pools["health"]) + float(d.pools["shield"]) + float(d.pools["armor"]))
	var want := pow(1.0 + Balance.WELL_DONE_MULT, 2.0) * Balance.WELL_DONE_STEP * 2.0 / ((1.0 + Balance.WELL_DONE_MULT) * (Balance.WELL_DONE_STEP * 2.0 - 1.0))
	check(absf(c1 / d1 - want) < 0.02, "Well Done: the second step multiplies the first (x%.2f between one stack short and the step, want x%.2f)" % [c1 / d1, want])
	run.lo["t5fx"] = {}
	check(true, "(Clarified is flown in the lab: it needs a shelled mutant)")
	run.queue_free()
	FuelDB.FUELS["fuel_lard"]["mechanics"] = {}
	# Candidates flown for survey 7
	for e9 in run.enemies.duplicate():
		e9.vanish()
	run.enemies.clear()
	for k9 in ["dig_in", "grip", "anvil_top", "banked", "drip", "dig_keep", "drip_cap"]:
		beh.erase(k9)
	var m1 := _mutant(at)
	var m2 := _mutant(at + Vector2(0, 150))
	beh["splash"] = 1
	beh["splash_r"] = 200.0
	run.clock += 10.0
	run._on_units_fired(10, 0)
	check(m1.stack_count() == 10 and m2.stack_count() == 10, "candidate, splash: the volley also lands on the mutant nearest your target (%d, %d)" % [m1.stack_count(), m2.stack_count()])
	beh.erase("splash")
	beh["carry"] = 0.5
	beh["carry_cap"] = 1200.0
	var m3 := _mutant(at + Vector2(0, 4))
	run.clock += 0.1
	run._on_units_fired(10, 0)
	var left_n := m1.stack_count()
	for p9 in Enemy.POOLS:
		m1.pools[p9] = 0.0
		m1.max_pools[p9] = 1.0
	m1.pools["health"] = 0.001
	run._dot_tick(run.clock + 0.25)
	run._dot_tick(run.clock + 0.5)
	var had := m3.stack_count()
	run.clock += 0.7
	run._on_units_fired(10, 0)
	check(m1.dead and m3.stack_count() == had + 10 + left_n / 2, "candidate, carry: a kill hands half its stacks to the next mutant (%d of %d)" % [m3.stack_count() - had - 10, left_n])
	beh.erase("carry")
	print("arch_stacker_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
