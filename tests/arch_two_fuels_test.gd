extends Node
## LAB (archetypes): Two fuels (Reactor, Combo, and the 42-cell ordered pair grid).
## Verifies shipped inertness, all 42 ordered fuel pairs, Reactor (`rx_*` + `cascade`), and Combo (`cb_*` + `finisher`).

const TEST_SAVE := "user://arch_two_fuels_test_save.json"
const ALL_FUELS := ["fuel_lard", "fuel_napalm", "fuel_thermite", "fuel_ion", "fuel_hooch", "fuel_rad", "fuel_fryer"]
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


func _mutant(pos: Vector2, sh := 1000.0, ar := 1000.0, hp := 10000.0) -> Enemy:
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


func _start_two_tank(f0 := "fuel_thermite", f1 := "fuel_hooch") -> void:
	Settings.fire_quality = 0
	FireSim.auto_quality = false
	G.new_game()
	for i in ALL_FUELS.size():
		var fid: String = String(ALL_FUELS[i])
		if fid != "fuel_lard":
			var p: Dictionary = G.plots[i]
			p["open"] = true
			p["fuel"] = fid
			p["level"] = 5
			p["tank_level"] = 5
	var ch: Dictionary = G.make_item("chassis_carousel_t4", 4, [], "")
	G.stash.append(ch)
	G.equipped["chassis"] = ch["uid"]
	G.tanks = [{"fuel": f0}, {"fuel": f1}]
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	_clear()
	run.player.thrower.bot_trigger = 0


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	RunController.sim = true
	G.new_game()

	# ---- 1. Shipped content checks
	check(String(Balance.T5FX.get("test_kitchen", "")) == "cascade" and String(Balance.T5FX.get("bandolier", "")) == "finisher",
		"Test Kitchen (cascade) and Bandolier (finisher) five-piece effects are shipped")
	check(ItemDB.KEYSTONES["reaction_chamber"]["mechanics"].has("rx_chamber_pop") and ItemDB.KEYSTONES["double_distill"]["mechanics"].has("cb_distill"),
		"Reaction Chamber and Double Distill keystones carry their two-fuel rules")
	check(ItemDB.BEHAVIORS.has("catalytic_spark") and ItemDB.BEHAVIORS.has("alchemist") and ItemDB.BEHAVIORS.has("follow_through"),
		"Catalytic Spark, Alchemist, and Follow-Through behaviors are shipped")

	# ---- 2. Structural check on the 42-cell pair grid
	var ids := {}
	var names := {}
	var says_ok := true
	var pair_count := 0
	for fa_v in ALL_FUELS:
		var fa: String = String(fa_v)
		for fb_v in ALL_FUELS:
			var fb: String = String(fb_v)
			if fa == fb:
				continue
			var pk: String = fa + ">" + fb
			if RunArchRules.PAIRS_42.has(pk):
				pair_count += 1
				var info: Dictionary = RunArchRules.PAIRS_42[pk]
				ids[String(info["id"])] = true
				names[String(info["name"])] = true
				if String(info.get("says", "")) == "":
					says_ok = false
	check(pair_count == 42 and ids.size() == 42 and names.size() == 42 and says_ok,
		"PAIRS_42 covers all 42 ordered pairs with 42 unique ids (%d), 42 unique names (%d), and HUD subtitles" % [ids.size(), names.size()])

	await _start_two_tank("fuel_thermite", "fuel_hooch")
	check(run.arch_rules.any and run.reactions.on(), "shipped two-tank run: RunArchRules and RunReactions are active out of the box")

	# Verify 42-pair HUD callout wiring (when RunController.sim is false and HUD is initialized)
	run.hud.setup(run)
	run._hud_ready = true
	RunController.sim = false
	var hud_e: Enemy = _mutant(Vector2(400, 400), 0.0, 2000.0, 5000.0)
	var hud_lc: float = hud_e.local_clock(run.clock)
	hud_e.add_stacks(0, 25.0, 20, hud_lc + 4.0, hud_lc)
	run.reactions.landed(hud_e, 0)
	hud_e.add_stacks(1, 25.0, 10, hud_lc + 4.0, hud_lc)
	run.reactions.landed(hud_e, 1)
	check(run.hud._react.text == "BREACHING CHARGE!" and run.hud._react_say.text == String(RunArchRules.PAIRS_42["fuel_thermite>fuel_hooch"]["says"]),
		"HUD banner displays the real 42-pair name and subtitle (%s / %s)" % [run.hud._react.text, run.hud._react_say.text])
	var hud_e2: Enemy = _mutant(Vector2(460, 400), 0.0, 2000.0, 5000.0)
	hud_e2.add_stacks(0, 25.0, 20, hud_lc + 4.0, hud_lc)
	run.reactions.landed(hud_e2, 0)
	hud_e2.add_stacks(1, 25.0, 10, hud_lc + 4.0, hud_lc)
	run.reactions.landed(hud_e2, 1)
	check(run.hud._react.text == "BREACHING CHARGE x2", "repeat pair pop within the banner window increments the HUD streak counter (%s)" % run.hud._react.text)
	run._hud_ready = false
	RunController.sim = true
	run.reactions.counts.clear()

	var fired_42 := 0
	var th: Flamethrower = run.player.thrower
	for fa_v in ALL_FUELS:
		var fa: String = String(fa_v)
		for fb_v in ALL_FUELS:
			var fb: String = String(fb_v)
			if fa == fb:
				continue
			_clear()
			run.lo["tanks"][0]["fuel"] = fa
			run.lo["tanks"][1]["fuel"] = fb
			var p_e: Enemy = _mutant(Vector2(400, 400), 1000.0, 1000.0, 10000.0)
			var n_e: Enemy = _mutant(Vector2(460, 400), 1000.0, 1000.0, 10000.0)
			var lc0: float = p_e.local_clock(run.clock)
			p_e.add_stacks(0, 20.0, 15, lc0 + 4.0, lc0)
			run.reactions.landed(p_e, 0) # first fuel lands: sets last_fuel = fa
			p_e.add_stacks(1, 20.0, 10, lc0 + 4.0, lc0)
			run.reactions.landed(p_e, 1) # second fuel lands: triggers fa>fb!
			var want_id: String = String(RunArchRules.PAIRS_42[fa + ">" + fb]["id"])
			var got_mark: bool = String(p_e.get_meta("pair_mark_id", "")) == want_id and String(p_e.get_meta("pair_mark_fa", "")) == fa
			var took_pop: bool = (float(p_e.pools["shield"]) + float(p_e.pools["armor"]) + float(p_e.pools["health"]) < 12000.0) or n_e.stack_count() > 0
			if int(run.reactions.counts.get(want_id, 0)) >= 1 and got_mark and took_pop:
				fired_42 += 1
	check(fired_42 == 42, "all 42 ordered (burning, landing) fuel pairs fire their unique id, mark, and pop (%d/42)" % fired_42)

	# Verify order sensitivity explicitly: Thermite>Hooch (breaching_charge) vs Hooch>Thermite (blowtorch)
	run.lo["tanks"][0]["fuel"] = "fuel_thermite"
	run.lo["tanks"][1]["fuel"] = "fuel_hooch"
	_clear()
	var o1: Enemy = _mutant(Vector2(400, 400), 0.0, 2000.0, 5000.0)
	var lc1: float = o1.local_clock(run.clock)
	o1.add_stacks(0, 25.0, 20, lc1 + 4.0, lc1)
	run.reactions.landed(o1, 0)
	o1.add_stacks(1, 25.0, 10, lc1 + 4.0, lc1)
	run.reactions.landed(o1, 1)
	var m_th_ho := {"health": 1.0, "shield": 0.25, "armor": 0.25}
	run.arch_rules.tick_mults(o1, 1, m_th_ho, run.clock)
	check(String(o1.get_meta("pair_mark_id", "")) == "breaching_charge" and float(m_th_ho["armor"]) >= 1.24,
		"Thermite>Hooch triggers Breaching Charge and opens armor for Hooch (0.25 -> %.2f)" % float(m_th_ho["armor"]))

	_clear()
	var o2: Enemy = _mutant(Vector2(400, 400), 0.0, 2000.0, 5000.0)
	o2.add_stacks(1, 25.0, 20, lc1 + 4.0, lc1)
	run.reactions.landed(o2, 1)
	o2.add_stacks(0, 25.0, 10, lc1 + 4.0, lc1)
	run.reactions.landed(o2, 0)
	check(String(o2.get_meta("pair_mark_id", "")) == "blowtorch" and String(o2.get_meta("pair_mark_fa", "")) == "fuel_hooch",
		"Reverse order Hooch>Thermite triggers Blowtorch with Hooch's Fuming mark")

	# ---- 4. Marrow & Weld stack-holding twists
	_clear()
	run.lo["tanks"][0]["fuel"] = "fuel_lard"
	run.lo["tanks"][1]["fuel"] = "fuel_rad"
	var mw: Enemy = _mutant(Vector2(400, 400), 0.0, 0.0, 10000.0)
	var lcm: float = mw.local_clock(run.clock)
	mw.add_stacks(0, 10.0, 10, lcm + 5.0, lcm)
	run.reactions.landed(mw, 0)
	mw.add_stacks(1, 10.0, 10, lcm + 0.1, lcm) # Rad about to expire!
	run.reactions.landed(mw, 1) # triggers Marrow
	run.arch_rules.enemy_tick(mw, run.clock)
	(mw.burns[1] as BurnStacks).prune(lcm + 0.25)
	check((mw.burns[1] as BurnStacks).stack_count == 10, "Marrow (Lard>Rad): Rad stacks do not expire while Lard burns")

	# ---- 5. Reactor mechanics: rx_pop_mult, rx_pop_fuel (capped/s), rx_pop_cool, rx_chain + rebound, cascade 5-piece, rx_mix_hit
	_clear()
	run.lo["tanks"][0]["fuel"] = "fuel_napalm"
	run.lo["tanks"][1]["fuel"] = "fuel_hooch"
	var lbeh: Dictionary = run.lo["behaviors"]
	lbeh.clear()
	lbeh["rx_pop_mult"] = 1.5
	lbeh["rx_pop_fuel"] = 15.0
	lbeh["rx_pop_fuel_cap"] = 25.0
	lbeh["rx_pop_cool"] = 0.10
	lbeh["rx_pop_cool_cap"] = 0.15
	lbeh["rx_chain"] = 2.0
	lbeh["rx_chain_r"] = 180.0
	lbeh["rx_mix_hit"] = 0.5
	run.lo["t5fx"] = {"cascade": 1.0}
	run.arch_rules.refresh()

	var r1: Enemy = _mutant(Vector2(400, 400), 0.0, 0.0, 50000.0)
	var r2: Enemy = _mutant(Vector2(490, 400), 0.0, 0.0, 50000.0)
	var r3: Enemy = _mutant(Vector2(540, 400), 0.0, 0.0, 50000.0)
	var lcr: float = r1.local_clock(run.clock)
	r1.add_stacks(0, 30.0, 20, lcr + 4.0, lcr)
	r2.add_stacks(0, 30.0, 10, lcr + 4.0, lcr)
	r3.add_stacks(0, 30.0, 10, lcr + 4.0, lcr)
	var cap0: float = float(th.tanks[0]["capacity"])
	th.fuel[0] = cap0 * 0.2
	th.heat = th.heat_cap * 0.5
	run.reactions.landed(r1, 0)
	r1.add_stacks(1, 30.0, 10, lcr + 4.0, lcr)
	run.reactions.landed(r1, 1)
	check(float(r2.pools["health"]) < 50000.0 and float(r3.pools["health"]) < 50000.0,
		"Reactor Chain Reaction (rx_chain): pop jumps onto 2 burning neighbours")
	check(is_equal_approx(float(th.fuel[0]), cap0 * 0.2 + 15.0) and th.heat < th.heat_cap * 0.5,
		"Reactor 2-piece (rx_pop_fuel + rx_pop_cool): pop refunds 15 fuel and sheds heat")
	# Second pop in the same second respects rx_pop_fuel_cap = 25.0 (only +10 more!)
	run.reactions.landed(r2, 0)
	r2.add_stacks(1, 30.0, 10, lcr + 4.0, lcr)
	run.reactions.landed(r2, 1)
	check(is_equal_approx(float(th.fuel[0]), cap0 * 0.2 + 25.0),
		"Reactor pop fuel cap: second pop in same second caps fuel refund at 25/s (%.1f)" % (float(th.fuel[0]) - cap0 * 0.2))
	check(is_equal_approx(th.heat, th.heat_cap * 0.35),
		"Reactor pop heat-relief cap: second pop in same second caps heat shed at 15%%/s (%.2f)" % (th.heat / th.heat_cap))
	check(int(r1.get_meta("pair_res", 0)) >= 1 and run.arch_rules.tick_enemy_mult(r1, 1, run.clock) > 1.6,
		"Reactor Cascade 5-piece + Mixologist: stacks resonance and multiplies two-fuel ticks (x%.2f)" % run.arch_rules.tick_enemy_mult(r1, 1, run.clock))

	# Test lone-boss rebound when no burning neighbours are around
	_clear()
	run.clock += 2.0
	var boss_solo: Enemy = _mutant(Vector2(400, 400), 0.0, 0.0, 50000.0)
	var lcb: float = boss_solo.local_clock(run.clock)
	boss_solo.add_stacks(0, 30.0, 20, lcb + 4.0, lcb)
	var reb_before: int = int(run.arch_rules.counts.get("rx_rebound", 0))
	run.reactions.landed(boss_solo, 0)
	boss_solo.add_stacks(1, 30.0, 10, lcb + 4.0, lcb)
	run.reactions.landed(boss_solo, 1)
	check(int(run.arch_rules.counts.get("rx_rebound", 0)) == reb_before + 1,
		"Reactor lone-target rebound: Chain Reaction rebounds onto a lone target when no neighbours exist")

	# ---- 6. Combo mechanics: cb_fast_swap, cb_mark_pow, cb_primer, cb_mark_spread, finisher 5-piece, cb_distill keystone, cb_follow
	_clear()
	lbeh.clear()
	run.clock += 2.0
	run.lo["tanks"][0]["fuel"] = "fuel_thermite"
	run.lo["tanks"][0]["mult_armor"] = 2.0
	run.lo["tanks"][0]["mult_shield"] = 0.25
	run.lo["tanks"][0]["mult_health"] = 0.85
	run.lo["tanks"][1]["fuel"] = "fuel_hooch"
	run.lo["tanks"][1]["mult_armor"] = 0.25
	run.lo["tanks"][1]["mult_shield"] = 0.25
	run.lo["tanks"][1]["mult_health"] = 1.3
	lbeh["cb_fast_swap"] = 1.0
	lbeh["cb_mark_pow"] = 1.5
	lbeh["cb_primer"] = 1.0
	lbeh["cb_primer_n"] = 40.0
	lbeh["cb_mark_spread"] = 150.0
	lbeh["cb_distill"] = 1.0
	lbeh["cb_prime_need"] = 1.0
	lbeh["cb_distill_s"] = 3.0
	lbeh["cb_follow"] = 0.3
	run.lo["t5fx"] = {"finisher": 1.0}
	run.arch_rules.refresh()
	check(is_equal_approx(float(th.tanks[0]["swap_time"]), 0.0) and is_equal_approx(float(th.tanks[1]["swap_time"]), 0.0),
		"Combo Bandolier 2 (cb_fast_swap): tank swap time drops to 0.0s")

	var mz: Vector2 = run.player.muzzle_position()
	var am: float = run.player.aim_radians()
	var c_main: Enemy = _mutant(mz + Vector2.from_angle(am) * 140.0, 0.0, 5000.0, 20000.0)
	var c_near: Enemy = _mutant(mz + Vector2.from_angle(am) * 140.0 + Vector2(80, 0), 0.0, 5000.0, 20000.0)
	th.active = 0
	run.arch_rules._active_seen = 0
	run.arch_rules._prime_s = 1.2 # simulate 1.2s of priming on Tank 0 (Thermite)
	var lcc: float = c_main.local_clock(run.clock)
	c_main.add_stacks(0, 20.0, 40, lcc + 4.0, lcc) # full 40 primer stacks!
	run.reactions.landed(c_main, 0)
	th.swap_to(1) # swap to Tank 1 (Hooch)!
	c_main.add_stacks(1, 20.0, 10, lcc + 4.0, lcc)
	run.reactions.landed(c_main, 1)

	# Verify Deep Primer + Set Up: mark_pow = 1.0 * (1 + 1.5) * (1 + 1.0) = 5.0!
	check(is_equal_approx(float(c_main.get_meta("pair_mark_pow", 0.0)), 5.0),
		"Combo Set Up + Deep Primer: 40 primer stacks scale mark_pow to %.1f" % float(c_main.get_meta("pair_mark_pow", 0.0)))
	check(float(c_near.get_meta("pair_mark_until", -99.0)) >= run.clock,
		"Combo Bandolier 4 (cb_mark_spread): mark spreads to neighbour within 150 px")

	# Verify Finisher 5-piece + Double Distill keystone + Follow-Through multiplier & armor bite inheritance!
	var fin_mult: float = run.arch_rules.tick_enemy_mult(c_main, 1, run.clock)
	var same_mult: float = run.arch_rules.tick_enemy_mult(c_main, 0, run.clock)
	var fin_pools := {"health": 1.3, "shield": 0.25, "armor": 0.25}
	run.arch_rules.tick_mults(c_main, 1, fin_pools, run.clock)
	check(fin_mult > same_mult * 1.85 and float(fin_pools["armor"]) >= 2.0,
		"Combo Finisher + Double Distill: finisher fuel hits x%.2f vs primer x%.2f and inherits Thermite's x2.0+ armor bite (%.2f)" % [fin_mult, same_mult, float(fin_pools["armor"])])

	run.queue_free()
	await _frames(2)
	print("ARCH TWO FUELS TEST: %d passed, %d failed" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)
