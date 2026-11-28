extends Node
## Archetypes: the Stacker's kit (shipped content + engine rule checks).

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
	G.new_game()

	# ---- 1. Shipped content carries Stacker's live rules
	var hm: Dictionary = SetDB.SETS["hellmouth"]["bonus"]
	check(hm[2]["mechanics"].has("drip") and hm[3]["mechanics"].has("dig_in") and hm[4]["mechanics"].has("endless_burn"),
		"Hellmouth carries Drip Tray (2p), Dig In (3p), and Hellmouth endless burn (4p)")
	check(String(Balance.T5FX.get("hellmouth", "")) == "welldone", "Hellmouth's five-piece effect is Well Done")
	check(ItemDB.KEYSTONES.has("dead_mans_grip") and ItemDB.KEYSTONES["dead_mans_grip"]["mechanics"].has("grip"),
		"Dead Man's Grip keystone is shipped with grip")
	check(FuelDB.FUELS["fuel_lard"]["mechanics"].has("pour_fuel") and ItemDB.BEHAVIORS["anvil"]["mechanics"].has("anvil_top") and ItemDB.BEHAVIORS["fixated"]["mechanics"].has("fixated_own"),
		"Rendered Lard carries pour_fuel, Anvil carries anvil_top, Fixated carries fixated_own")
	ExoticDB.ensure()
	check(ExoticDB.EXOTICS["exo_lard_filter_2"]["bonus"]["mechanics"].has("clar2") and ExoticDB.EXOTICS["exo_lard_pump_2"]["bonus"]["mechanics"].has("st_gush_every"),
		"Clarified and Gusher exotics carry their Stacker mechanics")

	# ---- 2. Engine mechanics verification
	await _start()
	var th: Flamethrower = run.player.thrower
	var beh: Dictionary = th.tanks[0]["behaviors"]
	var muzzle := run.player.muzzle_position()
	var at := muzzle + Vector2.from_angle(run.player.aim_radians()) * 120.0

	check(float(beh.get("pour_fuel", 0.0)) > 0.0, "Lard's pour_fuel rule reaches the starter tank")
	beh["pour_fuel"] = 0.5
	beh["pour_s"] = 4.0
	th._streak_t = 0.0
	var pc0 := th._pour_cost()
	th._streak_t = 9.0
	check(is_equal_approx(pc0, 1.0) and is_equal_approx(th._pour_cost(), 0.5), "Pour fuel: a held burst's units take half the fuel (x%.2f)" % th._pour_cost())
	beh.erase("pour_fuel")
	th._streak_t = 0.0

	var a := _mutant(at + Vector2(0, 6))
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
	beh.erase("dig_in")

	beh["anvil_top"] = 12
	before = tgt.stack_count()
	var before_o := oth.stack_count()
	run.clock += 0.1
	run._on_units_fired(20, 0)
	check(tgt.stack_count() == before + 20 + 24 and oth.stack_count() == before_o + 20, "Anvil: every tenth unit lands a dozen stacks on the one carrying the most")
	beh.erase("anvil_top")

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

	beh["fixated"] = 0.08
	beh["fixated_cap"] = 1.6
	th._focus = 1.0
	th._focus_fuel = "fuel_lard"
	beh.erase("fixated_own")
	var in_sum := th.unit_bonus(0)
	beh["fixated_own"] = 1.0
	check(is_equal_approx(in_sum - th.unit_bonus(0), 1.0) and is_equal_approx(th.focus_mult(0), 2.0), "Fixated: out of the shared sum (%.1f to %.1f) and a multiplier of its own (x%.1f)" % [in_sum, th.unit_bonus(0), th.focus_mult(0)])
	th._focus = 0.0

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
	run.queue_free()
	await _frames(2)
	print("arch_stacker_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
