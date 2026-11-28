extends Node
## Mutations, EffectMechanics hygiene, and Workbench/Refine checks:
## - All 30 mutations, boss clauses, and zero dead EffectMechanics entries
## - Workbench levels 1..14 Malevolent craft weights and Refine Infested gate
## - Combat checks for Cracked Open, Volatile boss share, Toxic boss cloud, Chilling bite delay, and Pent-Up
## Run: godot --headless --path . res://tests/mutations_workbench_test.tscn

const TEST_SAVE := "user://mutations_workbench_test_save.json"
var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _mutant(run, at: Vector2, health := 1000.0) -> Enemy:
	var e := Enemy.new()
	e.setup("shambler", run.growth, 0.0, 1.0, false)
	add_child(e)
	e.position = at
	e.max_pools["health"] = health
	e.pools["health"] = health
	run.enemies.append(e)
	return e


func _mech(id: String) -> Dictionary:
	return ItemDB.BEHAVIORS[id]["mechanics"]


func _ready() -> void:
	var G := GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.new_game()
	# the mutations
	var want := ["backfire", "chill", "fixated", "marked", "overkill", "pent_up", "spread", "toxic", "volatile", "cull", "primed", "deadeye", "anvil", "steady", "dregs", "opportunist"]
	check(ItemDB.BEHAVIORS.size() == 30 and want.all(func(k): return ItemDB.BEHAVIORS.has(k)), "thirty mutations: the sixteen plus fourteen archetype mutations")
	check(_mech("cull").has("shatter") and float(_mech("primed")["cb_primed"]) > 0.0 and int(_mech("deadeye")["deadeye"]) > 0 and int(_mech("anvil")["anvil_top"]) > 0
		and int(_mech("steady")["deadeye_pause"]) > 0 and float(_mech("dregs")["dregs"]) > 0.0 and float(_mech("opportunist")["slowed_bonus"]) > 0.0, "each of the seven gives its mechanic")
	check(float(_mech("toxic").get("cloud_boss", 0.0)) > 0.0 and float(_mech("volatile").get("explode_big", 0.0)) > 0.0 and float(_mech("chill").get("chill_bite", 0.0)) > 0.0
		and float(_mech("pent_up").get("pent_boss", 0.0)) > 1.0, "Toxic, Volatile, Chilling and Pent-Up carry their boss clause")
	var M := EffectMechanics.MECHANICS
	check(not M.has("blood_line") and not M.has("ring_radius") and not M.has("afterburner") and not M.has("blood_mult"), "Blood Line, the Backdraft Ring, Afterburner and Blood burns hotter are deleted")
	var retired_keys := ["blood_line", "ring_radius", "afterburner", "blood_mult", "x_gusher", "x_emp", "tk_pop", "wh_mat", "lc_horn", "nc_echo", "om_heal"]
	check(not ("UNUSED" in EffectMechanics) and retired_keys.all(func(k): return not M.has(k)), "all dead and retired mechanics are purged from EffectMechanics")
	var rs: String = (load("res://scripts/run/run.gd") as GDScript).source_code
	check(rs.contains("raw_dmg *= 1.0 + e.mark_pow") and not rs.contains("m += e.mark_pow"), "Marked multiplies after every other bonus")
	check(rs.contains("if left > bd:") and rs.contains("> 300.0 + o.radius"), "Overkill carries to the toughest burning mutant within 300 px")

	# the Workbench
	check(G.upgrade_max("workbench") == 14 and Balance.BENCH_BAND.size() == 6, "the Workbench has six more levels, to 14")
	var w8: Array = G.craft_weights(8.0)
	var w14: Array = G.craft_weights(14.0)
	var sum14 := 0.0
	for x in w14:
		sum14 += float(x)
	var last := 0.0
	var climbs := true
	for lvl in range(8, 15):
		var w: Array = G.craft_weights(float(lvl))
		var tot := 0.0
		for x in w:
			tot += float(x)
		var mal: float = float(w[4]) / tot
		if mal <= last:
			climbs = false
		last = mal
	check(is_equal_approx(float(w8[4]), 8.5) and is_equal_approx(float(w14[4]) / sum14, 0.75) and climbs and is_equal_approx(float(G.craft_weights(15.0)[4]), 75.0),
		"level 8 crafts Malevolent 8.5% of the time as before; every level after is likelier, to 75% at 14 (set pieces and exotics stop there too)")
	G.upgrades["workbench"] = 14
	G.stats["best_threat"] = 30
	var mal_n := 0
	for i in 400:
		if int(G.roll_part("nozzle_fan_t1", 0.0, G.craft_max_quality(), {}, -1.0, true)["quality"]) == 4:
			mal_n += 1
	var drop_n := 0
	for i in 400:
		if int(G.roll_part("nozzle_fan_t1", 0.0, 4)["quality"]) == 4:
			drop_n += 1
	check(mal_n > 260 and mal_n < 340 and drop_n < 200, "400 crafts at level 14: about three in four Malevolent (%d); a drop still rolls by the old slopes (%d)" % [mal_n, drop_n])
	# Refine
	var it := G.make_item("nozzle_fan_t1", 3, [], "")
	var low := G.make_item("nozzle_fan_t1", 2, [], "")
	G.stats["best_threat"] = 0
	var blocked: String = G.quality_up_block(it)
	G.stash.append(it)
	G.cash = 99999999
	G.mats = {"scrap": 99999.0, "bits": 99999.0, "chem": 99999.0}
	var refused: bool = not G.upgrade_quality(int(it["uid"]))
	G.stats["best_threat"] = EndgameDB.INFESTED_FROM + 1
	check(blocked.contains("Malevolent") and refused and G.quality_up_block(low) == "" and G.quality_up_block(it) == "" and G.upgrade_quality(int(it["uid"])) and int(it["quality"]) == 4,
		"Refine lifts a part to Malevolent only once your best threat is past the Infested line, and says so")
	G.upgrades["workbench"] = 0
	G.stats["best_threat"] = 0

	RunController.sim = true
	RunController.sim_seed = 3
	G.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	for i in 3:
		await get_tree().process_frame
	for e0 in run.enemies:
		e0.dead = true
	var mults := {"health": 1.0, "shield": 1.0, "armor": 1.0}
	# Cracked Open, for good
	var a := _mutant(run, Vector2(700, 500))
	a.cracked = 1.0
	a.apply_burn(5.0, mults)
	check(is_equal_approx(float(a.pools["health"]), 990.0), "a mutant cracked open takes that much more from everything, for good")
	var rule: Dictionary = ExoticTable.RULES["exo_thermite_filter_2"]
	check(float(rule["mechanics"]["br_crack_jump"]) > 0.0 and String(rule["text"]).contains("for good") and float(rule["mechanics"]["br_crack_jump_r"]) > 0.0,
		"Cracked Open's rule says so, and keeps its chain")
	# Volatile's clause
	var big := _mutant(run, Vector2(900, 500))
	big.elite = true
	var small := _mutant(run, Vector2(910, 500))
	run.effects.blast(Vector2(900, 500), 80.0, 0, 1.0, Color.WHITE, 0.01)
	var m0: float = float(run.lo["tanks"][0]["mult_health"])
	check(is_equal_approx(float(small.pools["health"]), 1000.0 - 1.0 * m0) and is_equal_approx(float(big.pools["health"]), 1000.0 - 11.0 * m0), "a blast takes a share of an elite's or boss's own health as well (1% of 1000 here)")
	# Toxic's second cloud
	big.boss = true
	run.effects.areas.clear()
	run.effects.boss_area(big, 80.0, 0, 2, 2.0, Color.WHITE)
	run.effects.boss_area(big, 80.0, 0, 2, 2.0, Color.WHITE)
	check(run.effects.areas.size() == 1 and bool(run.effects.areas[0]["boss"]) and (run.effects.areas[0]["pos"] as Vector2).is_equal_approx(big.position), "Toxic's second cloud forms on the boss, one at a time")
	# Chilling's clause
	big.at_truck = true
	big.stun = 0.0
	big.bite_wait = 0.0
	run._pile.clear()
	run._pile.append(big)
	run._bite_t = 0.0
	run._bites(0.0)
	var plain_wait: float = run._bite_t
	big.chill_bite = 0.2
	big.chill_bite_until = run.clock + 1.0
	run._bite_t = 0.0
	run._bites(0.0)
	check(is_equal_approx(plain_wait, Balance.BITE_EVERY) and is_equal_approx(run._bite_t, Balance.BITE_EVERY / 0.8), "a chilled boss's next bite waits a quarter longer (20% slower)")
	# Pent-Up's clause
	check(run.player.thrower.boss_about == false and (load("res://scripts/run/flamethrower.gd") as GDScript).source_code.contains("mech(\"pent_boss\", 1.0)) if boss_about else 1.0"), "Pent-Up's charge lasts longer with a boss on the field")
	for e in run.enemies:
		e.queue_free()
	run.queue_free()
	await get_tree().process_frame
	RunController.sim = false
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nmutations_workbench_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
