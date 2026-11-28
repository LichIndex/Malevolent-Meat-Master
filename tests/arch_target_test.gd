extends Node
## LAB (archetypes): the Target family (the Breaker). Every new rule lives in `scripts/run/run_arch_rules.gd`
## and is switched off in shipped content. This verifies both halves.

const TEST_SAVE := "user://arch_target_test_save.json"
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


func _mutant(pos: Vector2, sh := 1000.0, ar := 1000.0, hp := 5000.0) -> Enemy:
	var e := Enemy.new()
	var g := {"health": 1.0, "armor": 1.0, "shield": 1.0}
	e.setup(EnemyDB.TYPES.keys()[0], g, 0.0, 0.0, false, "", null)
	e.max_pools = {"shield": sh, "armor": ar, "health": hp}
	e.pools = {"shield": sh, "armor": ar, "health": hp}
	e.position = pos
	e.target = pos
	run.world.add_child(e)
	run.enemies.append(e)
	return e


func _clear() -> void:
	for e in run.enemies.duplicate():
		e.vanish()
	run.enemies.clear()


func _start() -> void:
	Settings.fire_quality = 0
	FireSim.auto_quality = false
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	_clear()
	run.player.thrower.bot_trigger = 0


func _has_arch_prefix(k: String) -> bool:
	return k.begins_with("br_") or k.begins_with("rx_") or k.begins_with("cb_")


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
				if _has_arch_prefix(String(k)):
					found.append("%s %s" % [sid, k])
	for tbl in [ItemDB.BEHAVIORS, ItemDB.KEYSTONES, ItemDB.ARCHETYPES, FuelDB.FUELS]:
		for id in tbl:
			for k in tbl[id].get("mechanics", {}):
				if _has_arch_prefix(String(k)):
					found.append("%s %s" % [id, k])
	ExoticDB.ensure()
	for xid in ExoticDB.EXOTICS:
		for k in ExoticDB.EXOTICS[xid]["bonus"]["mechanics"]:
			if _has_arch_prefix(String(k)):
				found.append("%s %s" % [xid, k])
	check(found.is_empty(), "no shipped set, keystone, lane, fuel, behavior or exotic carries a RunArchRules key %s" % str(found))
	var carried := []
	for sid in Balance.T5FX:
		if String(Balance.T5FX[sid]) in ["cracked", "temper"]:
			carried.append(sid)
	check(carried.is_empty(), "no shipped set carries the Breaker's candidate five-piece effects %s" % str(carried))

	await _start()
	check(not run.arch_rules.any, "shipped run: RunArchRules is completely inert (any == false)")

	var th: Flamethrower = run.player.thrower
	var prof: Dictionary = th.tanks[0]
	var tbeh: Dictionary = prof["behaviors"]
	var lbeh: Dictionary = run.lo["behaviors"]
	var mz := run.player.muzzle_position()
	var am := run.player.aim_radians()
	var cap := float(prof["capacity"])

	# ---- 1. Can Opener (shells only, br_can): lifts weak shell bite to best shell bite, leaves health untouched
	prof["mult_health"] = 0.85
	prof["mult_shield"] = 0.25
	prof["mult_armor"] = 2.0
	tbeh["br_can"] = 1.0
	run.arch_rules.refresh()
	check(is_equal_approx(float(prof["mult_shield"]), 2.0) and is_equal_approx(float(prof["mult_armor"]), 2.0) and is_equal_approx(float(prof["mult_health"]), 0.85),
		"Can Opener (shells): shield rises to x%.2f alongside armor x%.2f, while health stays x%.2f" % [prof["mult_shield"], prof["mult_armor"], prof["mult_health"]])
	tbeh.erase("br_can")
	prof["mult_health"] = 1.0
	prof["mult_shield"] = 1.0
	prof["mult_armor"] = 1.0
	run.arch_rules.refresh()

	# ---- 2. Eats plate (br_eats): armor burned stays soft for every fuel for the rest of that mutant's life
	_clear()
	var ep := _mutant(mz + Vector2.from_angle(am) * 120.0, 0.0, 10000.0, 10000.0)
	tbeh["br_eats"] = 1.0
	run.arch_rules.refresh()
	var m_test := {"health": 1.0, "shield": 1.0, "armor": 1.5}
	run.arch_rules.tick_mults(ep, 0, m_test, run.clock)
	check(is_equal_approx(float(m_test["armor"]), 3.0) and is_equal_approx(float(m_test["health"]), 1.0),
		"Eats plate: armor Thermite has touched takes x2 (1.5 -> %.1f), health unchanged" % float(m_test["armor"]))
	# Even a different tank index (key 1) gets the softened armor bonus on that mutant
	var m_other := {"health": 1.0, "shield": 1.0, "armor": 0.5}
	run.arch_rules.tick_mults(ep, 1, m_other, run.clock)
	check(is_equal_approx(float(m_other["armor"]), 1.0), "Eats plate: another fuel also bites that softened armor twice as hard")
	tbeh.erase("br_eats")

	# ---- 3. Shell fuel (br_shell_fuel) & Sunder (br_sunder)
	_clear()
	lbeh["br_shell_fuel"] = 0.5
	lbeh["br_sunder"] = 1.0
	run.arch_rules.refresh()
	var sf1 := _mutant(mz + Vector2.from_angle(am) * 120.0, 500.0, 0.0, 5000.0)
	th.fuel[0] = cap * 0.4
	run._on_units_fired(10, 0)
	var got_shell: float = float(th.fuel[0]) - cap * 0.4
	var sunder_dmg: float = sf1.burns[0].damage_sum
	_clear()
	var sf2 := _mutant(mz + Vector2.from_angle(am) * 120.0, 0.0, 0.0, 5000.0)
	th.fuel[0] = cap * 0.4
	run._on_units_fired(10, 0)
	var got_bare: float = float(th.fuel[0]) - cap * 0.4
	var bare_dmg: float = sf2.burns[0].damage_sum
	check(is_equal_approx(got_shell, 5.0) and is_equal_approx(got_bare, 0.0),
		"Shell fuel: hitting a shelled mutant refunds half of 10 units (%.1f), bare health refunds %.1f" % [got_shell, got_bare])
	check(is_equal_approx(sunder_dmg / bare_dmg, 2.0),
		"Sunder: shelled mutant takes x%.1f compared to bare-health mutant" % (sunder_dmg / bare_dmg))
	lbeh.erase("br_shell_fuel")
	lbeh.erase("br_sunder")

	# ---- 4. Shell burst (br_burst), self-tear (br_self), chain (br_chain), and DPS tally tracking
	_clear()
	Enemy.tally.clear()
	lbeh["br_burst"] = 1.0
	lbeh["br_radius"] = 150.0
	lbeh["br_self"] = 1.0
	run.arch_rules.refresh()
	var c1 := _mutant(Vector2(300, 300), 0.0, 400.0, 1000.0)
	var c2 := _mutant(Vector2(380, 300), 0.0, 300.0, 1000.0) # within 150 px: takes 400 -> breaks 300 armor + 100 health!
	var c3 := _mutant(Vector2(500, 300), 0.0, 500.0, 1000.0) # 200 px from c1 (> 150 + 30), 120 px from c2 (<= 150 + 30)!
	c1.lab_cut("armor", 0.0, "burn:gun")
	c1.armor_event = true
	run._rule_events(c1)
	check(is_equal_approx(float(c1.pools["health"]), 600.0) and is_equal_approx(float(c2.pools["armor"]), 0.0) and is_equal_approx(float(c2.pools["health"]), 900.0),
		"Shell burst (no chain): 400 broken armor tears 400 off own health (%.0f left) and breaks neighbour's 300 armor + 100 health (%.0f left)" % [c1.pools["health"], c2.pools["health"]])
	# Without br_chain, c2's broken armor must NOT burst onto c3 even when _rule_events(c2) runs!
	run._rule_events(c2)
	check(is_equal_approx(float(c3.pools["armor"]), 500.0), "Without br_chain, a burst-broken shell does not chain-burst onto c3")
	check(float(Enemy.tally.get("set", 0.0)) >= 799.0, "Shell burst damage is tracked in Enemy.tally['set'] (%.0f)" % float(Enemy.tally.get("set", 0.0)))

	# Now enable br_chain and verify chain break reaches c3!
	_clear()
	lbeh["br_chain"] = 1.0
	run.arch_rules.refresh()
	c1 = _mutant(Vector2(300, 300), 0.0, 400.0, 1000.0)
	c2 = _mutant(Vector2(380, 300), 0.0, 300.0, 1000.0)
	c3 = _mutant(Vector2(500, 300), 0.0, 500.0, 1000.0)
	c1.lab_cut("armor", 0.0, "burn:gun")
	c1.armor_event = true
	run._rule_events(c1)
	check(is_equal_approx(float(c3.pools["armor"]), 200.0),
		"CRACK chain: c1's burst breaks c2's 300 armor, which chains 300 off c3's 500 armor (%.0f left)" % c3.pools["armor"])
	lbeh.erase("br_burst")
	lbeh.erase("br_radius")
	lbeh.erase("br_self")
	lbeh.erase("br_chain")

	# ---- 5. Same-tick shell-break + kill (`before_kill`), break fuel (`br_break_fuel`), shrapnel (`br_shrapnel`), Exposed (`cracked`), Pry (`br_pry`)
	_clear()
	lbeh["br_burst"] = 1.0
	lbeh["br_radius"] = 150.0
	lbeh["br_break_fuel"] = 15.0
	lbeh["br_shrapnel"] = 8.0
	lbeh["br_pry"] = 0.25
	run.lo["t5fx"] = {"cracked": 1.0}
	run.arch_rules.refresh()
	th.fuel[0] = cap * 0.2
	var k1 := _mutant(Vector2(300, 300), 0.0, 100.0, 50.0)
	var k2 := _mutant(Vector2(370, 300), 0.0, 500.0, 2000.0)
	# Put huge burn on k1 so one _dot_tick breaks k1's 100 armor AND kills its 50 health in the same tick
	k1.add_stacks(0, 500.0, 1, k1.local_clock(run.clock) + 5.0, k1.local_clock(run.clock))
	run._dot_tick(run.clock + 0.25)
	check(k1.dead and float(k2.pools["armor"]) < 500.0 and k2.stack_count() == 8 and is_equal_approx(float(th.fuel[0]), cap * 0.2 + 15.0),
		"Same-tick break+kill still triggers burst (k2 armor %.0f), shrapnel (%d stacks), and break_fuel (+15)" % [k2.pools["armor"], k2.stack_count()])
	# Test Pry (<25% shell snaps) + Exposed (cracked 5-piece x2.5)
	k2.pools["armor"] = 100.0 # 20% of 500 max -> under 25% pry threshold!
	run.arch_rules.enemy_tick(k2, run.clock + 0.5)
	run._rule_events(k2)
	check(is_equal_approx(float(k2.pools["armor"]), 0.0) and is_equal_approx(run.arch_rules.tick_enemy_mult(k2, 0, run.clock), 2.5),
		"Pry snaps shell under 25%% to 0, and Exposed five-piece multiplies damage on cracked mutant by x%.1f" % run.arch_rules.tick_enemy_mult(k2, 0, run.clock))

	# ---- 6. White-Hot (`temper`), Slag Feed (`br_forge_s` + `br_forge_fuel`), `br_eats_soft`, and `br_crack_jump`
	_clear()
	lbeh.clear()
	tbeh.clear()
	lbeh["br_forge_s"] = 5.0
	lbeh["br_forge_fuel"] = 0.75
	tbeh["br_eats_soft"] = 1.0
	run.lo["t5fx"] = {"temper": 1.0}
	run.arch_rules.temper = 0.0
	run.arch_rules.temper_t = run.clock
	run.arch_rules.forge_until = -99.0
	run.arch_rules.refresh()
	var t1 := _mutant(mz + Vector2.from_angle(am) * 120.0, 0.0, 200.0, 5000.0)
	var t_bare := _mutant(mz + Vector2.from_angle(am) * 120.0, 0.0, 0.0, 5000.0)
	t1.lab_cut("armor", 0.0, "burn:gun")
	t1.armor_event = true
	run._rule_events(t1) # 1 break -> temper = 1.0 -> +0.8 (x1.8) on bare, and x1.8 * x2.0 = x3.6 on eaten shelled mutant!
	th.fuel[0] = cap * 0.2
	run._on_units_fired(10, 0) # Slag Feed active for 5 s -> refunds 7.5 fuel even when hitting bare-health t_bare!
	var got_forge: float = float(th.fuel[0]) - cap * 0.2
	check(is_equal_approx(got_forge, 7.5) and is_equal_approx(run.arch_rules.tick_enemy_mult(t_bare, 0, run.clock), 1.8) and is_equal_approx(run.arch_rules.tick_enemy_mult(t1, 0, run.clock), 3.6),
		"Slag Feed refunds 75%% for 5s (%.1f), White-Hot gives x1.8 on bare and x3.6 with Eats-plate soft" % got_forge)
	run.clock += 5.01
	var decayed := run.arch_rules.temper_now()
	check(absf(decayed - exp(-Balance.TEMPER_LEAK * 5.01)) < 0.01, "White-Hot temper decays exponentially over time (%.2f after 5s)" % decayed)

	# Test br_crack_jump sets armor_event on jumped neighbours so Nutcracker sees them
	_clear()
	lbeh.clear()
	tbeh.clear()
	run.lo["t5fx"] = {}
	lbeh["br_crack_jump"] = 1.5
	lbeh["br_crack_jump_links"] = 2.0
	lbeh["br_crack_jump_r"] = 150.0
	run.arch_rules.refresh()
	var j1 := _mutant(Vector2(300, 300), 0.0, 200.0, 1000.0)
	var j2 := _mutant(Vector2(390, 300), 0.0, 200.0, 1000.0)
	var j3 := _mutant(Vector2(600, 300), 0.0, 200.0, 1000.0)
	lbeh["br_crack_jump_r"] = 150.0
	lbeh["br_crack_jump_stun"] = 2.0
	run.arch_rules.refresh()
	j1.lab_cut("armor", 0.0, "burn:gun")
	j1.armor_event = true
	run._rule_events(j1)
	check(is_equal_approx(float(j2.pools["armor"]), 200.0) and is_equal_approx(j2.cracked, 1.5) and j2.stun >= 1.99 and is_equal_approx(j3.cracked, 0.0),
		"Cracked Open stuns (2.0s) and permanently cracks open neighbours in reach (+150%%) without free-deleting armor")

	# ---- 7. Spray (`br_spray_stacks`), EMP (`br_emp`), and Overload (`br_overload`) exotics
	_clear()
	lbeh.clear()
	tbeh.clear()
	lbeh["br_spray_stacks"] = 30.0
	lbeh["br_spray_r"] = 350.0
	lbeh["br_emp"] = 0.5
	lbeh["br_emp_r"] = 320.0
	lbeh["br_emp_stun"] = 1.5
	lbeh["br_overload"] = 1.5
	lbeh["br_overload_r"] = 200.0
	lbeh["br_overload_s"] = 6.0
	run.arch_rules.refresh()
	var ex1 := _mutant(Vector2(300, 300), 400.0, 0.0, 1000.0)
	var ex2 := _mutant(Vector2(450, 300), 0.0, 0.0, 1000.0) # 150 px away: inside 200/320/350!
	ex1.lab_cut("shield", 0.0, "burn:gun")
	ex1.shield_event = true
	run._rule_events(ex1)
	check(is_equal_approx(float(ex2.pools["health"]), 800.0) and ex2.stack_count() == 30 and ex2.stun >= 1.49 and is_equal_approx(run.arch_rules.tick_enemy_mult(ex2, 0, run.clock), 2.5),
		"EMP deals 50%% of broken shield (%.0f HP left) + 1.5s stun, Spray lands %d stacks at 350px, Overload gives x2.5" % [ex2.pools["health"], ex2.stack_count()])

	print("arch_target_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
