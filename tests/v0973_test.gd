extends Node
## v0.9.73 (the Shoggoth after the balance passes, lab pilot0973): it remembers how fast each build burns a boss and
## judges a boss fight by that; it leaves when the crowd has the pig three hearts down; AUTO stays while it is
## winning; after a death it leaves under where it died.
##   godot --headless --path . res://tests/v0973_test.tscn

const TEST_SAVE := "user://v0973_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.autosave = false
	_memory()
	await _in_a_run()
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.73 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _lo(fuels: Array, sets := {}, beh := [], dps := 1000.0) -> Dictionary:
	var tanks := []
	for f in fuels:
		tanks.append({"fuel": f, "mult_health": 1.0, "mult_armor": 0.25, "mult_shield": 0.25})
	var key := ""                          # v0.9.90: the memory is by build (fuels, sets, keystone): the "key_" behavior is its keystone
	for bid in beh:
		if String(bid).begins_with("key_"):
			key = String(bid)
	return {"tanks": tanks, "set_counts": sets, "behavior_ids": beh, "keystone": key, "peak_dps": dps}


func _memory() -> void:
	var G := GameState
	G.new_game()
	check(G.remote_call == {"any": false, "hp": true, "hp_at": 5, "armor": false, "armor_at": 0, "boss": true, "crowd": true, "crowd_at": 3},
		"a new game: the boss call and the crowd call are on, the crowd call at 3 hearts")
	check(is_equal_approx(Balance.REMOTE_BOSS_MARGIN, 14.0) and is_equal_approx(Balance.REMOTE_BOSS_SAFETY, 0.6) and Balance.REMOTE_CROWD_HEARTS == 3 and is_equal_approx(Balance.REMOTE_DEATH_BACKOFF, 1.5),
		"the numbers the lab settled on: 14 s of slack, 60% of the pig's time, 3 hearts, 1.5 levels")
	# a build is its fuels, sets, keystones, mutations and exotics
	var a := _lo(["fuel_lard", "fuel_napalm"], {"grease": 5, "tesla": 1}, ["key_x", "mut_y"], 1000.0)
	var a2 := _lo(["fuel_napalm", "fuel_lard"], {"grease": 5}, ["mut_y", "key_x"], 4000.0)
	var b := _lo(["fuel_lard", "fuel_napalm"], {"tesla": 4}, ["key_x", "mut_y"])        # (v0.9.90: another set; a piece fewer is the same build)
	check(G.kit_signature(a) == G.kit_signature(a2) and G.kit_signature(a) != G.kit_signature(b) and G.kit_signature(a) != G.kit_signature(_lo(["fuel_lard"], {"grease": 5}, ["key_x", "mut_y"])),
		"a build is its fuels, sets and keystone; better parts of the same build are the same build (%s)" % G.kit_signature(a))
	check(is_zero_approx(G.shog_rate(a)), "a build it never drove: it knows nothing")
	G.shog_learn(a, 5000.0, true)
	check(is_equal_approx(G.shog_rate(a), 5000.0) and is_equal_approx(G.shog_rate(a2), 20000.0), "a boss fight won is remembered as a multiple of the sheet's damage: the same build with four times the sheet burns four times as fast")
	G.shog_learn(a, 9000.0, true)
	check(is_equal_approx(G.shog_rate(a), 7000.0), "the next fight won moves it half way")
	G.shog_learn(a, 1000.0, false)
	check(is_equal_approx(G.shog_rate(a), 7000.0), "a fight lost or left never lowers it (a cut-off fight reads low)")
	G.shog_learn(a, 12000.0, false)
	check(is_equal_approx(G.shog_rate(a), 12000.0), "but it can raise it")
	check(is_zero_approx(G.shog_rate(b)), "another build has its own memory")
	# a death
	check(is_zero_approx(G.shog_cap(a, "outskirts")), "no death, no cap")
	G.shog_died(a, "outskirts", 31.6)
	check(is_equal_approx(G.shog_cap(a, "outskirts"), 30.1) and is_zero_approx(G.shog_cap(a, "rust_flats")) and is_zero_approx(G.shog_cap(b, "outskirts")), "after a death it leaves 1.5 levels under where it died: there, with that build")
	G.shog_home(a, "outskirts")
	check(is_equal_approx(G.shog_cap(a, "outskirts"), 30.1), "for two runs")
	G.shog_home(a, "outskirts")
	check(is_zero_approx(G.shog_cap(a, "outskirts")), "then it tries again")
	# saved
	G.shog_died(a, "outskirts", 20.0)
	G.autosave = true
	G.save_game()
	G.autosave = false
	var keep: Dictionary = G.shog_mem.duplicate(true)
	G.shog_mem = {}
	G.load_game()
	check(G.shog_mem.size() == keep.size() and is_equal_approx(G.shog_rate(a), 12000.0) and is_equal_approx(G.shog_cap(a, "outskirts"), 18.5), "what it learned is saved with the game (%d of %d builds, %.0f, %.1f)" % [G.shog_mem.size(), keep.size(), G.shog_rate(a), G.shog_cap(a, "outskirts")])
	for i in 40:
		G.shog_learn(_lo(["fuel_lard"], {}, ["key_b%d" % i]), 100.0, true)
	check(G.shog_mem.size() == Balance.REMOTE_MEMORY and is_zero_approx(G.shog_rate(a)) and G.shog_rate(_lo(["fuel_lard"], {}, ["key_b39"])) > 0.0, "it remembers %d builds; the oldest goes" % Balance.REMOTE_MEMORY)


func _mutant(run: RunController, at: Vector2, type_id := "shambler") -> Enemy:
	var e := Enemy.new()
	e.setup(type_id, run.growth, 4.0, 1.0, false, EnemyDB.art_for(type_id), run.jitter_rng)
	run.add_child(e)
	run.enemies.append(e)
	e.position = at
	return e


func _in_a_run() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	RunController.sim = false
	# AUTO
	var model := G.remote_auto_threat("outskirts")
	check(G.remote_auto_cold() and is_equal_approx(G.remote_auto_trigger("outskirts"), model) and G.remote_truck_text("outskirts").contains("until this build beats a boss"),
		"AUTO with a build it has never beaten a boss with: the sheet's estimate, and it says so (%s)" % G.remote_truck_text("outskirts"))
	var lo0: Dictionary = G.compute_loadout()
	G.shog_learn(lo0, 500.0, true)
	check(not G.remote_auto_cold() and is_zero_approx(G.remote_auto_trigger("outskirts")) and G.remote_truck_text("outskirts") == "AUTO (while it is winning)",
		"once it has: AUTO has no threat of its own, it stays while it is winning")
	G.shog_died(lo0, "outskirts", 12.0)
	check(is_equal_approx(G.remote_auto_trigger("outskirts"), 10.5) and G.remote_truck_text("outskirts") == "AUTO (at threat 10: it died here)", "after a death there AUTO leaves under it (%s)" % G.remote_truck_text("outskirts"))
	G.set_remote_call("crowd", false)
	check(is_equal_approx(G.remote_auto_trigger("outskirts"), model) and G.remote_truck_text("outskirts") == "AUTO (about threat %d here)" % int(model), "with the crowd call (or the boss call) off, AUTO is the sheet's estimate as before")
	G.set_remote_call("crowd", true)
	check(G.remote_call_text().contains("A LOST BOSS FIGHT") and G.remote_call_text().contains("3 HEARTS DOWN TO THE CROWD"), "the settings read back (%s)" % G.remote_call_text())
	G.shog_mem = {}

	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(1)
	run.set_process(false)                   # the test drives it by hand
	var p: Player = run.player
	var rem := ShoggothRemote.new()
	run.add_child(rem)
	rem.set_process(false)
	rem.setup(run, true)
	var bot: LabBot = rem.bot
	check(rem._cold and is_equal_approx(rem.truck_at, model), "a run with an unknown build starts on the sheet's estimate")

	# the crowd call
	p.hp_max = 10
	p.hp = 10
	p.temp_max = 4.0
	p.temp_hp = 4.0
	check(rem.hurt_why() == "", "a whole pig: no call")
	p.temp_hp = 2.0
	check(rem.hurt_why() == "", "two hearts down: no call")
	p.temp_hp = 1.0
	check(rem.hurt_why() == "losing to the crowd (3 hearts down)", "three hearts down with no boss about: it starts the truck (%s)" % rem.hurt_why())
	G.set_remote_call("crowd_at", 5)
	check(rem.hurt_why() == "", "the number is yours to set")
	p.temp_hp = 0.0
	p.hp = 9
	check(rem.hurt_why().begins_with("losing to the crowd (5"), "HP and armor count alike")
	G.set_remote_call("crowd", false)
	check(rem.hurt_why() == "", "and it has its own switch")
	G.set_remote_call("crowd", true)
	G.set_remote_call("crowd_at", 3)

	# a boss
	var boss := _mutant(run, Balance.ENEMY_TARGET + Vector2(60, 0), "hulk")
	boss.elite = true
	boss.boss = true
	boss.target = Balance.ENEMY_TARGET
	boss.max_pools = {"shield": 1000.0, "armor": 0.0, "health": 9000.0}
	boss.pools = {"shield": 1000.0, "armor": 0.0, "health": 9000.0}
	run.boss = boss
	check(rem.hurt_why() == "", "with a boss on the field the crowd call waits: the boss call judges that fight")
	p.hp = 10
	p.temp_hp = 4.0
	var best := {}
	for pool in Enemy.POOLS:
		best[pool] = Balance.MIN_FUEL_MULT
		for prof in run.lo["tanks"]:
			best[pool] = maxf(float(best[pool]), float(prof["mult_" + pool]))
	var eff: float = 1000.0 / float(best["shield"]) + 9000.0 / float(best["health"])
	check(is_equal_approx(bot.boss_eff(boss), eff) and eff > 10000.0 - 0.01, "a boss in the kit's own terms: each pool over the best fuel it has for it (%.0f for 10,000)" % bot.boss_eff(boss))
	# it knows nothing: as before, by how fast the boss is going down
	rem._watch_boss(0.5)
	check(is_zero_approx(rem.known_rate()) and not rem.boss_lost(), "an unknown build and a boss nobody has burned: no call")
	var pig_time: float = rem.boss_eta() + ceilf(float(p.hp) + p.temp_hp) * Balance.BITE_EVERY
	check(pig_time <= Balance.EXTRACTION_TIME + Balance.REMOTE_BOSS_MARGIN, "(the pig has %.0f s: it is time to judge)" % pig_time)
	# it remembers
	G.shog_learn(run.lo, eff / (pig_time * 0.5), true)          # it burns this boss in half the pig's time
	check(rem.known_rate() > 0.0 and not rem.boss_lost(), "it remembers this build burning such a boss in half the pig's time: it stays")
	G.shog_mem = {}
	G.shog_learn(run.lo, eff / (pig_time * 0.7), true)          # 70% of the pig's time: too close
	check(rem.boss_lost(), "in 70% of the pig's time: too close, it starts the truck (the line is 60%)")
	boss.position = Balance.ENEMY_TARGET + Vector2(60 + boss.speed * 120.0, 0)
	check(not rem.boss_lost(), "the same boss two minutes' walk away: there is time, no call yet")
	boss.position = Balance.ENEMY_TARGET + Vector2(60, 0)
	G.shog_mem = {}

	# the pilot keeps the fight, and the Shoggoth files it
	run.state = RunController.State.RUNNING
	run.clock = 100.0
	bot._track_boss()
	check(bot.boss_fights.size() == 1 and is_equal_approx(float(bot.boss_fights[0]["eff"]), eff) and float(bot.boss_fights[0]["t_hit"]) < 0.0, "the pilot notes a boss as it comes")
	run.clock = 104.0
	boss.pools["health"] = 8000.0
	bot._track_boss()
	check(is_equal_approx(float(bot.boss_fights[0]["t_hit"]), 104.0), "its first damage")
	run.clock = 124.0
	boss.dead = true
	run.boss = null
	bot._track_boss()
	var f: Dictionary = bot.boss_fights[0]
	check(bool(f["won"]) and is_equal_approx(float(f["t_end"]), 124.0) and is_equal_approx(ShoggothRemote.fight_rate(f), eff / 20.0), "and how it ended: won, 20 s after the first damage")
	check(is_equal_approx(rem.known_rate(), eff / 20.0), "the next boss of this run is judged by that fight")
	rem.t_on = 1.0
	rem._learn()
	check(is_equal_approx(G.shog_rate(run.lo), eff / 20.0), "and it goes into the memory for the runs after")
	rem.on = true
	rem._process(0.0)
	check(not rem._cold and is_zero_approx(rem.truck_at), "having beaten a boss, it drops the sheet's estimate and stays while it is winning")
	run.enemies.erase(boss)
	boss.queue_free()

	# a death is remembered
	run.threat = 17.3
	p.alive = false
	rem._process(0.0)
	check(is_equal_approx(G.shog_cap(run.lo, run.dest_id), 15.8), "the pig dies with the Shoggoth driving: next time there it leaves at 15.8")
	run.queue_free()
	await _frames(2)

	# a run that starts deep with an unknown build meets its first boss
	G.shog_mem = {}
	RunController.sim = true
	RunController.sim_start_threat = 16.0
	G.prepare_run()
	var run2 = load("res://scenes/run.tscn").instantiate()
	add_child(run2)
	await _frames(2)
	var rem2 := ShoggothRemote.new()
	run2.add_child(rem2)
	rem2.setup(run2, false)
	check(rem2._cold and is_equal_approx(rem2.truck_at, maxf(maxf(model, 18.0), 20.0 + ShoggothRemote.COLD_PAST_BOSS)), "a run from threat 16 with an unknown build stays past the boss at 20 (%.1f), so it can learn the build" % rem2.truck_at)
	RunController.sim_start_threat = 0.0
	RunController.sim = false
	run2.queue_free()
	await _frames(2)

	# a goal's own target
	var gp := {"start": "push", "truck_at": 40}
	check(is_equal_approx(G._goal_truck(gp, "outskirts"), 40.0), "a threat goal runs to its target: the sheet's estimate no longer cuts it short")
	var rows := RemoteCallRows.new()
	add_child(rows)
	check(rows.get_child_count() == 5 and rows.get_node_or_null("Call_crowd/Minus") != null and rows.get_node_or_null("Call_crowd/Plus") != null, "the crowd call has its row, with - and +")
	rows.queue_free()
	check(Wiki.markdown().contains("It remembers how fast each build burns a boss"), "the guide says what the Shoggoth learned")
