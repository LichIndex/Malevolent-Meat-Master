extends Node
## LAB (archetypes): unit tests for all 7 open pieces:
## 1. Stacker's Gusher (`st_*`)
## 2. Spreader's Contagion (`sp_*` + `BurnStacks.has_flag`)
## 3. Flash's own behavior (`fl_flashburn`) & pilot (`LabBot.flash_pilot`)
## 4. Detonator's 5-piece (`blastwave`) & exotic (`Fireball`, `dt_*`)
## 5. Warden's keystone (`wd_*`)
## 6. Gatling Drum's rotary home (`gt_*` + `Moonshine Run`)
## 7. Kick stun-lock fix (`x_kick_rest`)

const TEST_SAVE := "user://arch_open_pieces_test_save.json"
const OPEN_PREFIXES := ["st_", "sp_", "fl_", "dt_", "wd_", "gt_"]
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


func _mutant(pos: Vector2, sh := 2000.0, ar := 2000.0, hp := 20000.0, is_boss := false) -> Enemy:
	var e := Enemy.new()
	var g := {"health": 1.0, "armor": 1.0, "shield": 1.0}
	e.setup(EnemyDB.TYPES.keys()[0], g, 0.0, 0.0, is_boss, "", null)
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


func _has_open_key(k: String) -> bool:
	for p in OPEN_PREFIXES:
		if k.begins_with(p):
			return true
	return k == "x_kick_rest"


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	RunController.sim = true
	G.new_game()

	# ---- 0. Shipped content check
	ExoticDB.ensure()
	check(ExoticDB.EXOTICS["exo_lard_pump_2"]["bonus"]["mechanics"].has("st_gush_every")
		and ExoticDB.EXOTICS["exo_napalm_nozzle_3"]["bonus"]["mechanics"].has("sp_contagion")
		and ExoticDB.EXOTICS["exo_hooch_nozzle_3"]["bonus"]["mechanics"].has("dt_fireball")
		and ExoticDB.EXOTICS["exo_hooch_chassis_3"]["bonus"]["mechanics"].has("x_kick_rest"),
		"Gusher, Contagion, Fireball, and Kick (x_kick_rest) exotics are shipped")
	check(ItemDB.BEHAVIORS.has("flashburn") and ItemDB.KEYSTONES.has("cryo_tap")
		and ItemDB.KEYSTONES["gatling_drum"]["mechanics"].has("gt_heat_share")
		and SetDB.SETS["moonshine_run"]["bonus"][2]["mechanics"].has("gt_spin_fuel")
		and String(Balance.T5FX.get("grease", "")) == "blastwave",
		"Flashburn behavior, Cryo Tap keystone, Gatling Drum + Moonshine Run rotary home, and Grease Fire's Blastwave 5p are shipped")

	# Start a two-tank run so we can test 1-tank and 2-tank rules cleanly
	Settings.fire_quality = 0
	FireSim.auto_quality = false
	G.plots[1]["open"] = true
	G.plots[1]["fuel"] = "fuel_hooch"
	G.plots[1]["level"] = 5
	G.plots[1]["tank_level"] = 5
	var ch: Dictionary = G.make_item("chassis_carousel_t4", 4, [], "")
	G.stash.append(ch)
	G.equipped["chassis"] = ch["uid"]
	G.tanks = [{"fuel": "fuel_lard"}, {"fuel": "fuel_hooch"}]
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	_clear()
	var th: Flamethrower = run.player.thrower
	th.bot_trigger = 0
	var mz: Vector2 = run.player.muzzle_position()
	var am: float = run.player.aim_radians()
	var at: Vector2 = mz + Vector2.from_angle(am) * 130.0
	var tb0: Dictionary = run.lo["tanks"][0]["behaviors"]
	var tb1: Dictionary = run.lo["tanks"][1]["behaviors"]
	var lbeh: Dictionary = run.lo["behaviors"]

	# ---- 1. Stacker's Gusher (`st_*`)
	tb0["st_gush_every"] = 100.0
	tb0["st_gush_mult"] = 0.50
	tb0["st_gush_r"] = 180.0
	tb0["st_gush_fuel"] = 0.30
	tb0["st_gush_min"] = 50.0
	run.arch_rules.refresh()
	var g_main: Enemy = _mutant(at, 0.0, 5000.0, 20000.0)
	var g_side: Enemy = _mutant(at + Vector2(0, 140), 0.0, 5000.0, 20000.0)
	var cap0: float = float(th.tanks[0]["capacity"])
	th.fuel[0] = cap0 * 0.4
	run._on_units_fired(60, 0) # 60 stacks: triggers st_gush_fuel (>=50), not yet 100 for eruption
	var fuel_after_60: float = float(th.fuel[0])
	check(is_equal_approx(fuel_after_60, cap0 * 0.4 + 18.0) and is_equal_approx(float(g_side.pools["armor"]), 5000.0),
		"Stacker Gusher: refunds 30%% fuel at depth (%.1f) and waits for 100-stack threshold before erupting" % (fuel_after_60 - cap0 * 0.4))
	run._on_units_fired(50, 0) # crosses 100 stacks -> pressurized gush erupts across 180 px onto g_main and g_side!
	check(int(run.arch_rules.counts.get("gusher", 0)) == 1 and float(g_side.pools["armor"]) < 5000.0,
		"Stacker Gusher: crossing 100 Lard stacks erupts pressurized grease onto armoured neighbour (%.0f armor left)" % float(g_side.pools["armor"]))
	tb0.clear()

	# ---- 2. Spreader's Contagion (`sp_*` + `BurnStacks.has_flag`)
	_clear()
	run.lo["tanks"][0]["fuel"] = "fuel_napalm"
	run.lo["tanks"][0]["mult_armor"] = 0.25
	run.lo["tanks"][0]["mult_shield"] = 0.25
	tb0["sp_contagion"] = 0.60
	tb0["sp_contagion_bite"] = 0.90
	tb0["sp_contagion_hop"] = 0.50
	tb0["sp_contagion_r"] = 160.0
	tb0["sp_contagion_n"] = 3.0
	run.arch_rules.refresh()
	var s_src: Enemy = _mutant(Vector2(400, 400), 1000.0, 2000.0, 10000.0)
	var s_hop: Enemy = _mutant(Vector2(510, 400), 1000.0, 2000.0, 10000.0)
	var lcs: float = s_src.local_clock(run.clock)
	# Direct gun stacks (flags = 0) are NOT yet contagion-infected
	s_src.add_stacks(0, 10.0, 20, lcs + 5.0, lcs, 0)
	check(not run.arch_rules._is_contagion_host(s_src, run.clock), "Spreader Contagion: direct un-shared gun stacks are not treated as infected")
	# Shared stacks (FLAG_PASSED) infect the host -> +60% damage, 0.90x armor bite, and second-gen hop onto s_hop!
	BurnStacks.src = BurnStacks.SRC_SET
	s_src.add_stacks(0, 10.0, 20, lcs + 5.0, lcs, BurnStacks.FLAG_PASSED)
	var ctg_m := {"health": 1.0, "shield": 0.25, "armor": 0.25}
	run.arch_rules.tick_mults(s_src, 0, ctg_m, run.clock)
	run.clock += 1.5
	run.arch_rules.enemy_tick(s_src, run.clock)
	check(run.arch_rules._is_contagion_host(s_src, run.clock) and is_equal_approx(run.arch_rules.tick_enemy_mult(s_src, 0, run.clock), 1.60) and is_equal_approx(float(ctg_m["armor"]), 0.90),
		"Spreader Contagion: shared-stack host takes x1.60 burn and opens armor to 0.90")
	check(s_hop.stack_count() >= 15 and run.arch_rules._is_contagion_host(s_hop, run.clock),
		"Spreader Contagion: infected host hops second-generation Napalm stacks onto neighbour (%d stacks)" % s_hop.stack_count())
	# Verify Gen-2 stacks carry FLAG_CONTAGION and do NOT ping-pong back onto s_src
	var src_before_rehop: int = s_src.stack_count()
	run.clock += 1.5
	run.arch_rules.enemy_tick(s_hop, run.clock)
	check(s_src.stack_count() == src_before_rehop,
		"Spreader Contagion: second-generation stacks stop at FLAG_CONTAGION (no infinite ping-pong: %d)" % s_src.stack_count())
	tb0.clear()

	# ---- 3. Flash's own behavior (`fl_flashburn`) & pilot (`LabBot.flash_pilot`)
	_clear()
	th.active = 1
	tb1["go_up"] = 0.5
	lbeh["fl_flashburn"] = 0.50
	lbeh["fl_pause_need"] = 0.9
	lbeh["fl_burst_s"] = 1.0
	run.arch_rules.refresh()
	run.arch_rules._last_volley_t = run.clock - 2.0 # paused >= 0.9s!
	var f_tgt: Enemy = _mutant(at, 0.0, 0.0, 50000.0)
	var m_snap: float = run.arch_rules.hit_mult(f_tgt, 1)
	run.arch_rules.after_volley(1, [f_tgt], 10)
	run.clock += 1.5 # continuous firing past fl_burst_s without pausing!
	run.arch_rules._last_volley_t = run.clock - 0.1
	var m_held: float = run.arch_rules.hit_mult(f_tgt, 1)
	check(is_equal_approx(m_snap, 1.50) and is_equal_approx(m_held, 1.0),
		"Flash Flashburn behavior: paused snap-burst hits x%.2f, held fire past 1s hits x%.2f" % [m_snap, m_held])

	var bot := LabBot.new(run, {"flash_pilot": true, "flash_burst_s": 0.95, "flash_pause_s": 1.05})
	f_tgt.position = mz + Vector2.from_angle(am) * 350.0 # outside panic_dist * 0.55
	th.fuel[1] = float(th.tanks[1]["capacity"])
	th.heat = 0.0
	th.firing = true
	th._streak_t = 1.0 # burst has lasted 1.0s (>= 0.95s)
	bot.step(0.05)
	var released_at_end: bool = th.bot_trigger == 0
	th.firing = false
	th._since_fire = 0.5 # only paused 0.5s (< 1.05s)
	bot.step(0.05)
	var held_pause: bool = th.bot_trigger == 0
	th._since_fire = 1.1 # paused >= 1.05s -> fires next snap burst!
	bot.step(0.05)
	var resumed_burst: bool = th.bot_trigger == 1
	check(released_at_end and held_pause and resumed_burst,
		"Flash pilot: releases after 0.95s burst, waits out 1.05s opener pause, then snaps next burst")
	lbeh.clear()
	tb1.clear()

	# ---- 4. Detonator's 5-piece (`blastwave`) & exotic (`Fireball`, `dt_fireball`)
	_clear()
	run.clock += 3.0
	tb1["dt_fireball"] = 0.50
	tb1["dt_fireball_r"] = 180.0
	tb1["dt_fireball_stacks"] = 15.0
	run.lo["t5fx"] = {"blastwave": 1.0}
	run.arch_rules.refresh()
	var d_add: Enemy = _mutant(mz + Vector2(180, 0), 0.0, 0.0, 4000.0)
	var d_near: Enemy = _mutant(mz + Vector2(260, 0), 0.0, 0.0, 20000.0)
	var d_boss: Enemy = _mutant(mz + Vector2(520, 0), 0.0, 5000.0, 50000.0, true) # far away from d_add!
	th.fuel[1] = 10.0
	run._kill(d_add)
	check(float(d_near.pools["health"]) < 20000.0 and is_equal_approx(run.arch_rules.tick_enemy_mult(d_near, 1, run.clock), 1.25) and float(th.fuel[1]) > 10.0,
		"Detonator Blastwave 5-piece: death triggers aftershock on neighbour, scorches (+25%%), and refunds fuel")
	check(float(d_boss.pools["armor"]) < 5000.0 and d_boss.stack_count() == 15,
		"Detonator Fireball exotic: add kill hurls homing fireball onto distant boss (%.0f armor left, %d Hooch stacks)" % [float(d_boss.pools["armor"]), d_boss.stack_count()])
	run.lo["t5fx"] = {}
	tb1.clear()

	# ---- 5. Warden's keystone (`wd_*`)
	_clear()
	th.active = 0
	run.lo["tanks"][0]["fuel"] = "fuel_lard"
	run.lo["tanks"][0]["mult_armor"] = 0.25
	lbeh["wd_chill_fuel"] = 0.50
	lbeh["wd_freeze_fuel"] = 12.0
	lbeh["wd_chill_mult"] = 0.60
	lbeh["wd_chill_bite"] = 0.80
	run.arch_rules.refresh()
	var w_tgt: Enemy = _mutant(at, 0.0, 3000.0, 15000.0)
	w_tgt.set_meta("fz", 0.45) # max chill!
	w_tgt.stun = 1.5           # frozen!
	th.fuel[0] = 20.0
	run._on_units_fired(10, 0)
	var f_after_volley: float = float(th.fuel[0])
	run.arch_rules.enemy_tick(w_tgt, run.clock)
	var f_after_frz: float = float(th.fuel[0])
	var w_mults := {"health": 1.0, "shield": 0.25, "armor": 0.25}
	run.arch_rules.tick_mults(w_tgt, 0, w_mults, run.clock)
	check(is_equal_approx(f_after_volley, 25.0) and is_equal_approx(f_after_frz, 37.0),
		"Warden keystone: refunds 50%% volley fuel on chilled mutant (%.0f) + 12 fuel on freeze (%.0f)" % [f_after_volley, f_after_frz])
	check(is_equal_approx(run.arch_rules.tick_enemy_mult(w_tgt, 0, run.clock), 1.60) and is_equal_approx(float(w_mults["armor"]), 0.80),
		"Warden keystone: frozen/max-chilled mutant takes x1.60 burn and 0.80x armor bite")
	lbeh.clear()

	# ---- 6. Gatling Drum's home (`gt_*`)
	_clear()
	for idx in 2:
		var tbd: Dictionary = run.lo["tanks"][idx]["behaviors"]
		tbd["gatling"] = 1.0
		tbd["gt_heat_share"] = 0.30
		tbd["gt_cost_share"] = 0.60
		tbd["gt_spin_fuel"] = 0.40
		tbd["gt_spin_s"] = 2.0
	lbeh["gt_barrel_mult"] = 0.45
	lbeh["gt_spin_mult"] = 0.80
	lbeh["gt_spin_s"] = 2.0
	run.arch_rules.refresh()
	th.active = 0
	th.firing = true
	th._streak_t = 2.0
	var gt_e: Enemy = _mutant(at, 0.0, 0.0, 30000.0)
	var lcg: float = gt_e.local_clock(run.clock)
	gt_e.add_stacks(0, 10.0, 10, lcg + 4.0, lcg)
	gt_e.add_stacks(1, 10.0, 10, lcg + 4.0, lcg)
	var gt_mult: float = run.arch_rules.tick_enemy_mult(gt_e, 0, run.clock)
	check(is_equal_approx(th._pour_cost(), 0.60) and is_equal_approx(gt_mult, 1.45 * 1.80),
		"Gatling Drum / Moonshine Run: rotary spin cuts fuel cost to x%.2f and boosts 2-fuel spun burn to x%.2f" % [th._pour_cost(), gt_mult])
	lbeh.clear()
	tb0.clear()
	tb1.clear()
	th.firing = false
	th._streak_t = 0.0

	# ---- 7. Kick stun-lock fix (`x_kick_rest`)
	_clear()
	th.active = 1
	tb1["x_kick"] = 36.0
	tb1["x_kick_units"] = 50.0
	tb1["x_kick_stun"] = 0.4
	tb1["x_kick_rest"] = 2.0
	run.xr = RunExoticRules.new(run)
	th.xr = run.xr
	var k_tgt: Enemy = _mutant(at, 0.0, 0.0, 50000.0)
	run.clock = 50.0
	run._on_units_fired(50, 1) # Kick #1 at t=50.0 -> stuns (0.4s) + 36 extra stacks!
	var stun_1: float = k_tgt.stun
	var st_1: int = k_tgt.stack_count()
	k_tgt.stun = 0.0
	run.clock = 51.0           # Kick #2 at t=51.0 (within 2.0s rest!) -> keeps 36 stacks, NO stun!
	run._on_units_fired(50, 1)
	var stun_2: float = k_tgt.stun
	var st_2: int = k_tgt.stack_count()
	run.clock = 52.5           # Kick #3 at t=52.5 (past 2.0s rest!) -> stuns again!
	run._on_units_fired(50, 1)
	var stun_3: float = k_tgt.stun
	check(is_equal_approx(stun_1, 0.4) and is_equal_approx(stun_2, 0.0) and st_2 - st_1 >= 80 and is_equal_approx(stun_3, 0.4),
		"Kick stun-lock fix (x_kick_rest=2.0): stuns on kick 1 (%.1fs), skips stun at +1.0s while keeping stacks (+%d), stuns again at +2.5s (%.1fs)" % [stun_1, st_2 - st_1, stun_3])

	print("ARCH OPEN PIECES TEST: %d passed, %d failed" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)
