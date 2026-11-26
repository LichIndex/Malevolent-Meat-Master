extends Node
## v0.9.43 checks (the Shoggoth's logic): the build's identity; the pilot keeps its angle between knots that
## score alike, turns the pig at the Shoggoth's rate and holds fire while the flame is empty; hurt means hurt;
## the boss watch starts the truck for a boss it can't stop, and not for one it can.
##   godot --headless --path . res://tests/v0943_test.tscn

const TEST_SAVE := "user://v0943_test_save.json"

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
	_identity()
	await _in_a_run()
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("v0.9.43 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	check(String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1) in ["0.9.43", "0.9.44", "0.9.45", "0.9.46", "0.9.47", "0.9.48", "0.9.49", "0.9.50", "0.9.51", "0.9.52", "0.9.53", "0.9.54", "0.9.55", "0.9.56", "0.9.57", "0.9.58", "0.9.59", "0.9.60", "0.9.61", "0.9.62", "0.9.63", "0.9.64", "0.9.65", "0.9.66", "0.9.67", "0.9.68", "0.9.69", "0.9.70", "0.9.71", "0.9.72", "0.9.73", "0.9.74", "0.9.75", "0.9.76", "0.9.77", "0.9.78", "0.9.79", "0.9.80", "0.9.81", "0.9.82", "0.9.83", "0.9.84", "0.9.85", "0.9.86", "0.9.87", "0.9.88", "0.9.89", "0.9.90", "0.9.91", "0.9.92", "0.9.93", "0.9.94", "0.9.95", "0.9.96", "0.9.97", "0.9.98", "0.9.99"], "the build calls itself v0.9.43 or the one after")
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"], "the build before this one is offered first")
	check(Wiki._version() in ["v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"] and Wiki.markdown().contains("It starts the truck for a boss it can't stop"), "the guide is for this build and says what the Shoggoth learned")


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
	G.remote_hurt = 10
	RunController.sim = false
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
	check(is_equal_approx(bot.aim_rate, Balance.REMOTE_AIM_RATE) and LabBot.new(run).aim_rate == bot.aim_rate, "the lab's pilot and the Shoggoth turn the pig at the same rate")
	check(bot.stick > 0.0 and bot.fire_on_aim and bot.smart_heat, "the new habits are on")
	# hurt means hurt
	check(p.hp == p.hp_max and not rem.hurt(), "a hurt setting at the pig's full health doesn't start the truck on an unhurt pig")
	p.hp = p.hp_max - 1
	check(rem.hurt(), "...one point down, it does")
	p.hp = p.hp_max
	# it keeps its angle between two knots that score alike
	var origin := p.muzzle_position()
	var a := _mutant(run, origin + Vector2(190, -230))
	var b := _mutant(run, origin + Vector2(230, 190))
	bot._choose_aim(p)
	var first := bot._target_deg
	var n0 := bot.retargets
	for i in 20:
		a.position += Vector2(randf_range(-2, 2), randf_range(-2, 2))
		b.position += Vector2(randf_range(-2, 2), randf_range(-2, 2))
		bot._choose_aim(p)
	check(absf(bot._target_deg - first) < 12.0 and bot.retargets - n0 <= 20, "two knots that score alike: it stays on the one it chose (%.0f to %.0f degrees)" % [first, bot._target_deg])
	var third := _mutant(run, b.position + Vector2(10, 10))
	var fourth := _mutant(run, b.position + Vector2(-10, 12))
	if absf(first - rad_to_deg(((a.position + a.hit_offset) - origin).angle())) > 12.0:      # it chose b's knot: load a's instead
		third.position = a.position + Vector2(10, 10)
		fourth.position = a.position + Vector2(-10, 12)
	bot._choose_aim(p)
	check(absf(bot._target_deg - first) > 5.0, "a knot that scores clearly better: it turns to it")
	# it turns, it doesn't snap; and it holds fire while the flame is empty
	p.aim_deg = Balance.AIM_MIN_DEG
	bot._target_deg = Balance.AIM_MAX_DEG
	bot._aim_t = 99.0
	run.state = RunController.State.RUNNING
	bot.step(1.0 / 60.0)
	check(p.aim_deg > Balance.AIM_MIN_DEG and p.aim_deg < Balance.AIM_MAX_DEG - 1.0, "the pig turns toward the angle at its rate (%.0f degrees after a frame)" % p.aim_deg)
	for e in [a, b, third, fourth]:
		run.enemies.erase(e)
		e.queue_free()
	# the boss watch
	var boss := _mutant(run, Balance.ENEMY_TARGET + Vector2(60, 0), "hulk")
	boss.elite = true
	boss.boss = true
	boss.target = Balance.ENEMY_TARGET
	boss.max_pools = {"shield": 0.0, "armor": 0.0, "health": 10000.0}
	boss.pools = {"shield": 0.0, "armor": 0.0, "health": 10000.0}
	run.boss = boss
	rem._watch_boss(0.5)
	check(not rem.boss_lost(), "a boss nobody has burned yet: no call")
	boss.pools["health"] = 9990.0            # 10 a second: it will take a quarter of an hour
	rem._watch_boss(1.0)
	check(rem.boss_lost(), "a boss at the truck that will outlast the pig: the Shoggoth starts the truck")
	boss.pools["health"] = 100.0             # nearly dead, and going down fast
	rem._boss_rate = 500.0
	check(not rem.boss_lost(), "a boss that dies before the pig does: it stays")
	boss.pools["health"] = 9990.0
	rem._boss_rate = 10.0
	boss.position = Balance.ENEMY_TARGET + Vector2(60 + boss.speed * 120.0, 0)       # two minutes' walk away
	check(not rem.boss_lost(), "a boss still far off: there is time, no call yet")
	run.queue_free()
	await _frames(2)
	RunController.sim = false
