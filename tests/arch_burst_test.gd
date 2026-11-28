extends Node
## Archetypes: the Burst family (Flash and Charger — shipped content + engine rule checks).

const TEST_SAVE := "user://arch_burst_test_save.json"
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


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	RunController.sim = true
	G.new_game()

	# ---- 1. Shipped content carries Charger and Flash rules
	var gl: Dictionary = SetDB.SETS["glacier"]["bonus"]
	check(gl[2]["mechanics"].has("chg_regen") and gl[3]["mechanics"].has("chg_kill") and gl[4]["mechanics"].has("chg_spend"),
		"Glacier Works carries Cold Bank (2p), Recapture (3p), and Deep Cell (4p)")
	check(String(Balance.T5FX.get("glacier", "")) == "chgbite" and ItemDB.KEYSTONES.has("capacitor") and FuelDB.FUELS["fuel_ion"]["mechanics"].has("chg"),
		"Glacier's Overcharge 5p, Capacitor keystone, and Ion Gel charge rule are shipped")
	var lc_set: Dictionary = SetDB.SETS["last_call"]["bonus"]
	check(lc_set[2]["mechanics"].has("opener") and lc_set[3]["mechanics"].has("front") and lc_set[4]["mechanics"].has("flash_x"),
		"Last Call carries First Round (2p), Snap Shot (3p), and Closing Time (4p)")
	check(String(Balance.T5FX.get("last_call", "")) == "lastcall" and ItemDB.KEYSTONES["flashpoint"]["mechanics"].has("flashpoint") and FuelDB.FUELS["fuel_hooch"]["mechanics"].has("go_up"),
		"Last Call's 5p, Flashpoint keystone, and Rocket Hooch go_up rule are shipped")

	await _start()
	var th: Flamethrower = run.player.thrower
	var beh: Dictionary = th.tanks[0]["behaviors"]
	var muzzle := run.player.muzzle_position()
	var aim := run.player.aim_radians()
	var at := muzzle + Vector2.from_angle(aim) * 120.0
	var cap := float(th.tanks[0]["capacity"])

	# starter Lard gun holds no charge and deals no instant damage
	var a := _mutant(at)
	th.field_live = true
	th.bot_trigger = 0
	th._process(1.0)
	check(is_equal_approx(th.charge, 0.0) and is_equal_approx(th.burst_mult(0), 1.0), "starter Lard gun holds no charge and multiplies nothing")
	var hp0 := float(a.pools["health"]) + float(a.pools["shield"]) + float(a.pools["armor"])
	run._on_units_fired(10, 0)
	var hp1 := float(a.pools["health"]) + float(a.pools["shield"]) + float(a.pools["armor"])
	check(is_equal_approx(hp0, hp1) and a.stack_count() == 10, "starter Lard lands stacks and nothing at once")

	# ---- the Charger
	beh["chg"] = 2.0
	beh["chg_fill"] = 4.0
	beh["chg_spend"] = 2.0
	th._process(2.0)
	check(is_equal_approx(th.charge, 0.5) and is_equal_approx(th.burst_mult(0), 2.0), "The charge: two seconds of held fire is half a charge, and half a charge hits x%.2f" % th.burst_mult(0))
	th._process(5.0)
	check(is_equal_approx(th.charge, 1.0) and is_equal_approx(th.burst_mult(0), 3.0), "The charge: full after four seconds, x%.2f" % th.burst_mult(0))
	th.fuel[0] = cap
	th.heat = 0.0
	th.bot_trigger = 1
	th._process(0.016)
	th._process(1.0)
	check(th.charge < 0.6 and th.charge > 0.3, "The charge is spent over seconds of fire (%.2f left after one of two)" % th.charge)
	th.bot_trigger = 0
	th._process(0.016)
	beh["chg_kill"] = 0.25
	var c0 := th.charge
	run._kill(a)
	check(is_equal_approx(th.charge, minf(1.0, c0 + 0.25)), "A kill gives charge back (%.2f to %.2f)" % [c0, th.charge])
	beh.erase("chg_kill")
	_clear()
	beh["cap_gate"] = 1.0
	th.charge = 0.5
	th.fuel[0] = cap
	th.heat = 0.0
	th.bot_trigger = 1
	th._process(0.016)
	var held := not th.firing
	th.charge = 1.0
	th._process(0.016)
	check(held and th.firing and is_equal_approx(th.burst_mult(0), 1.0 + 2.0 * 2.0 * th.charge), "The Capacitor: no fire from half a charge, fire from a full one, and the charge hits twice as hard")
	th.bot_trigger = 0
	th._process(0.016)
	check(th.firing, "The Capacitor: once it fires it fires the charge out")
	th.charge = 0.0
	th._process(0.016)
	beh.erase("cap_gate")
	beh.erase("chg")
	th.bot_trigger = 0
	th._process(0.1)

	# ---- the Flash
	beh["front"] = 1.0
	beh["front_s"] = 1.0
	th._streak_t = 0.5
	var f1 := th.burst_mult(0)
	th._streak_t = 2.0
	check(is_equal_approx(f1, 2.0) and is_equal_approx(th.burst_mult(0), 1.0), "The front of a burst hits x%.2f, the rest x1" % f1)
	beh.erase("front")

	th._lastcall_str = 1.0
	th.fuel[0] = cap
	var l1 := th.burst_mult(0)
	th.fuel[0] = cap * 0.2
	check(is_equal_approx(l1, 1.0) and is_equal_approx(th.burst_mult(0), 1.0 + Balance.LASTCALL_MULT), "Last call five-piece: the last quarter of the tank hits x%.2f" % th.burst_mult(0))
	th._lastcall_str = 0.0

	beh["opener"] = 5.0
	beh["opener_s"] = 1.0
	th.fuel[0] = cap
	th.heat = 0.0
	th._since_fire = 3.0
	th.bot_trigger = 1
	th._process(0.016)
	check(th._opener_left < 5 or th.fuel[0] >= cap - 0.001, "The opener: the first units after a pause take no fuel (%d left, tank %.0f of %.0f)" % [th._opener_left, th.fuel[0], cap])
	th.bot_trigger = 0
	th._process(0.016)
	beh.erase("opener")
	th._opener_left = 0

	a = _mutant(at)
	beh["go_up"] = 0.5
	run.clock = 100.0
	hp0 = float(a.pools["health"]) + float(a.pools["shield"]) + float(a.pools["armor"])
	run._on_units_fired(10, 0)
	hp1 = float(a.pools["health"]) + float(a.pools["shield"]) + float(a.pools["armor"])
	check(hp1 < hp0 and a.stack_count() == 10, "Goes up: the stacks land, and a share of their whole burn lands at once (%.1f)" % (hp0 - hp1))
	beh.erase("go_up")
	run.queue_free()
	await _frames(2)
	print("arch_burst_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
