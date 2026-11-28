extends Node
## Archetypes: the Blanket's kit (shipped content + engine rule checks).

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
	G.new_game()

	# ---- 1. Shipped content carries Blanket's live rules
	var wh: Dictionary = SetDB.SETS["whole_hog"]["bonus"]
	check(wh[2]["mechanics"].has("fresh_fuel") and wh[3]["mechanics"].has("heads") and wh[4]["mechanics"].has("dead_count"),
		"Whole Hog carries Fresh Ground (2p), Head Count (3p), and The Dead Count (4p)")
	check(String(Balance.T5FX.get("whole_hog", "")) == "wholehog", "Whole Hog's five-piece effect is wholehog")
	check(ItemDB.KEYSTONES.has("mist") and ItemDB.KEYSTONES["mist"]["mechanics"].has("mist"), "Hanging Mist keystone is shipped")
	check(FuelDB.FUELS["fuel_napalm"]["mechanics"].has("clings") and FuelDB.FUELS["fuel_napalm"]["mechanics"].has("cling_more"),
		"Swamp Napalm carries clings and cling_more")
	check(ItemDB.BEHAVIORS.has("kindling") and ItemDB.BEHAVIORS.has("crowd_pleaser"), "Kindling and Crowd-Pleaser behaviors are shipped")
	ExoticDB.ensure()
	check(ExoticDB.EXOTICS["exo_napalm_filter_2"]["bonus"]["mechanics"].has("roast") and ExoticDB.EXOTICS["exo_napalm_chassis_3"]["bonus"]["mechanics"].has("ferment_n"),
		"Seeps Through (roast) and Ferment exotics carry their Blanket mechanics")

	# ---- 2. Engine mechanics verification
	await _start()
	var th: Flamethrower = run.player.thrower
	var beh: Dictionary = th.tanks[0]["behaviors"]
	beh["clings"] = 1.0
	run._blk_state = -1
	var muzzle := run.player.muzzle_position()
	var aim := run.player.aim_radians()
	var at := muzzle + Vector2.from_angle(aim) * 120.0
	var burn := float(run.lo["tanks"][0]["burn"])

	var a := _mutant(at)
	run.clock = 100.0
	run._on_units_fired(10, 0)
	run._dot_tick(run.clock + burn + 1.0)
	check(a.stack_count() == 1, "Clings: when the fire runs out one stack stays (%d)" % a.stack_count())
	run._dot_tick(run.clock + burn * 3.0 + 2.0)
	check(a.stack_count() == 1, "Clings: and it goes on staying")
	check(run.alight_n == 1, "the count: one mutant alight (%d)" % run.alight_n)

	_clear()
	beh["fresh_fuel"] = 7.0
	var b2 := _mutant(at + Vector2(0, 4))
	th.fuel[0] = 50.0
	run.clock = 200.0
	run._on_units_fired(10, 0)
	check(is_equal_approx(th.fuel[0], 57.0) and b2.stack_count() == 10, "Fresh Ground: each unlit mutant lit puts fuel back (%.0f)" % th.fuel[0])
	run._on_units_fired(10, 0)
	check(is_equal_approx(th.fuel[0], 57.0), "Fresh Ground: a volley onto a mutant already alight gives none")
	beh.erase("fresh_fuel")

	_clear()
	beh["kindling"] = 6
	a = _mutant(at)
	run.clock = 500.0
	run._on_units_fired(10, 0)
	check(a.stack_count() == 16, "Kindling: a mutant catching for the first time takes six more (%d)" % a.stack_count())
	run._on_units_fired(10, 0)
	check(a.stack_count() == 26, "Kindling: only the first time")
	beh.erase("kindling")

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

	_clear()
	beh["cling_more"] = 1.0
	a = _mutant(at)
	run.clock = 720.0
	run._on_units_fired(10, 0)
	run._on_units_fired(10, 0)
	check(a.stack_count() == 30, "Clings doubled: a mutant already alight takes two stacks a unit (%d)" % a.stack_count())
	beh.erase("cling_more")

	beh["roast"] = 5
	beh["roast_n"] = 1
	run._blk_state = -1
	run._blk_tank = -1
	var before_r := a.stack_count()
	run._dot_tick(run.clock + 2.0)
	check(a.stack_count() == before_r + 5, "Plague (roast): a mutant alight takes stacks with no volley (%d)" % (a.stack_count() - before_r))
	beh.erase("roast")
	run._blk_tank = -1

	_clear()
	beh["mist"] = 4
	beh["mist_s"] = 2.0
	run._blk_state = -1
	run.clock = 750.0
	run._on_units_fired(1, 0)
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

	var old_per := Balance.WHOLE_HOG_PER
	var old_cap := Balance.WHOLE_HOG_CAP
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
	Balance.WHOLE_HOG_PER = old_per
	Balance.WHOLE_HOG_CAP = old_cap
	run.queue_free()
	await _frames(2)
	print("arch_blanket_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
