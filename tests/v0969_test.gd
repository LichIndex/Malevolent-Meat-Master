extends Node
## v0.9.69: the open items (survey open0969): the result screen's DAMAGE lines, crafting's quality line, Backfire's
## new trigger, Spreading's boss clause, Cracked Open's chain, the Showroom's new lines, and the cleanup.
## Run: godot --headless --path . res://tests/v0969_test.tscn

const TEST_SAVE := "user://test_save_v0969.json"
var passed := 0
var failed := 0
var _bursts := []


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _mutant(run, at: Vector2, armor := 0.0) -> Enemy:
	var e := Enemy.new()
	e.setup("shambler", run.growth, 0.0, 1.0, false)
	add_child(e)
	e.position = at
	if armor > 0.0:
		e.max_pools["armor"] = armor
		e.pools["armor"] = armor
	run.enemies.append(e)
	return e


func _ready() -> void:
	var G := GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.new_game()
	# crafting's quality line
	G.upgrades["workbench"] = 14
	G.stats["best_threat"] = 0
	var top := 0
	for i in 300:
		top = maxi(top, int(G.roll_part("nozzle_fan_t1", 0.0, G.craft_max_quality(), {}, -1.0, true)["quality"]))
	check(G.craft_max_quality() == Balance.PRE_INFESTED_MAX_QUALITY and top == Balance.PRE_INFESTED_MAX_QUALITY, "before you have been past the Infested line the Workbench crafts nothing above Mutated (best of 300: %d)" % top)
	G.stats["best_threat"] = EndgameDB.INFESTED_FROM + 1
	check(G.craft_max_quality() == 4, "past it, Malevolent can be crafted")
	var gs: String = (load("res://scripts/autoload/game_state.gd") as GDScript).source_code
	check(gs.count("craft_max_quality()") >= 5, "parts, set pieces and exotics all craft under that line")
	G.stats["best_threat"] = 0
	G.upgrades["workbench"] = 0

	RunController.sim = true
	RunController.sim_seed = 3
	G.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	for i in 3:
		await get_tree().process_frame
	for e0 in run.enemies:
		e0.dead = true

	# the result screen
	var t := RunHUD.channel_text({"burn:gun": 41.0, "burn:set": 22.0, "blast": 14.0, "reaction": 9.0, "exotic": 8.0, "burn:exotic": 4.0, "overkill": 2.0})
	check(t.replace(RunHUD.NBSP, " ") == "GUN STACKS 41%   SET STACKS 22%   BLASTS 14%   REACTIONS 9%   EXOTIC 8%   OTHER 6%", "the DAMAGE line names stacks by who placed them, five channels at most and the rest as OTHER")
	check(t.count(RunHUD.NBSP) == 8 and not t.contains("STACKS 41"), "a channel and its number never part at the end of a line")
	check((load("res://scripts/run/hud.gd") as GDScript).source_code.contains("\"ON BOSSES\"") and (load("res://scripts/run/run.gd") as GDScript).source_code.contains("\"channels_boss\": Enemy.tally_boss.duplicate()"),
		"and a second line says what the bosses took")
	RunController.sim = false
	Enemy.tally = {}
	Enemy.tally_boss = {}
	Enemy.ledger = {}
	var m := _mutant(run, Vector2(900, 500))
	m.pools["health"] = 1000.0
	var mults := {"health": 1.0, "shield": 1.0, "armor": 1.0}
	m.apply_burn(4.0, mults)
	var bs := BurnStacks.new()
	bs.add(1.0, 3, 99.0)
	var plain: bool = bs.mixed
	BurnStacks.src = BurnStacks.SRC_SET
	bs.add(1.0, 1, 99.0)
	Enemy.split = bs.src_split()
	m.boss = true
	m.apply_burn(4.0, mults)
	check(not plain and bs.mixed, "a burn knows when something besides the gun has put stacks on it")
	check(is_equal_approx(float(Enemy.tally.get("burn:gun", 0.0)), 7.0) and is_equal_approx(float(Enemy.tally.get("burn:set", 0.0)), 1.0)
		and is_equal_approx(float(Enemy.tally_boss.get("burn:gun", 0.0)), 3.0) and is_equal_approx(float(Enemy.tally_boss.get("burn:set", 0.0)), 1.0),
		"the tally splits a mixed burn by whose stacks they were, and keeps the bosses' share apart")
	check(Enemy.ledger.is_empty() and Enemy.ch_mult.is_empty(), "the lab's ledger and dial do nothing in a real fight")
	m.boss = false
	RunController.sim = true

	# Backfire
	var th = run.player.thrower
	var beh: Dictionary = th.profile()["behaviors"]
	beh["backfire"] = 12.0
	th.burst.connect(func(n, r): _bursts.append([n, r]))
	th.heat = th.heat_cap * 0.5
	th._try_backfire()
	var cold := _bursts.size()
	th.heat = th.heat_cap * 0.8
	th._try_backfire()
	th._try_backfire()
	check(cold == 0 and _bursts.size() == 1 and int(_bursts[0][0]) == 12 and is_equal_approx(float(_bursts[0][1]), 200.0), "Backfire goes off when you let go at 70% heat or hotter, once every 3 s")
	var fsrc: String = (load("res://scripts/run/flamethrower.gd") as GDScript).source_code
	var lock := fsrc.substr(fsrc.find("func _start_lock"), 900)
	check(not lock.contains("burst.emit") and is_equal_approx(float(ItemDB.BEHAVIORS["backfire"]["mechanics"].get("backfire_secs", 0.0)), 5.0) and not LabBot.new(run, {}).ride_backfire, "not on a lockout, and the pilot does not ride the heat for it")
	beh.erase("backfire")

	# Spreading's boss clause
	var dying := _mutant(run, Vector2(700, 500))
	var near := _mutant(run, Vector2(740, 500))
	var boss := _mutant(run, Vector2(1900, 500))
	boss.boss = true
	dying.add_stacks(0, 1.0, 20, 99.0)
	run.boss = null
	run.effects.spread(dying, {0: 20}, 0.5, 2, 160.0)
	var before: int = boss.stack_count()
	run.boss = boss
	run.effects.spread(dying, {0: 20}, 0.5, 2, 160.0)
	check(before == 0 and boss.stack_count() > 0 and near.stack_count() > 0, "with a boss on the field one of Spreading's jumps lands on it, however far away")
	run.boss = null

	# Cracked Open's chain
	var rule: Dictionary = ExoticTable.RULES["exo_thermite_filter_2"]
	check(int(rule["mechanics"].get("x_crackstun_links", 0)) >= 1 and not rule["mechanics"].has("x_crackstun_cut") and String(rule["text"]).contains("in a row"), "Cracked Open's rule is the chain (the 30% crack of v0.9.68 is gone)")
	for e1 in run.enemies:
		e1.dead = true
	var tb: Dictionary = run.lo["tanks"][0]["behaviors"]
	for k in rule["mechanics"]:
		tb[k] = rule["mechanics"][k]
	tb["x_crackstun_links"] = 2.0
	tb["x_crackstun_boss"] = 0.15
	var xr := RunExoticRules.new(run)
	var a := _mutant(run, Vector2(600, 600), 100.0)
	var weak := _mutant(run, Vector2(660, 600), 50.0)
	var strong := _mutant(run, Vector2(640, 640), 300.0)
	var third := _mutant(run, Vector2(720, 600), 80.0)
	var far := _mutant(run, Vector2(1300, 600), 10.0)
	a.add_stacks(0, 0.001, 1, 99.0)
	a.pools["armor"] = 0.0
	xr.shell_broke(a, "armor")
	check(is_equal_approx(float(weak.pools["armor"]), 0.0) and is_equal_approx(float(third.pools["armor"]), 0.0) and is_equal_approx(float(strong.pools["armor"]), 300.0) and is_equal_approx(float(far.pools["armor"]), 10.0),
		"a break breaks the weakest armor in reach, and the weakest in reach of that one, two links and no more")
	check(weak.cracked > 0.0 and third.stun > 0.0, "each link is cracked open and stuns what is near it")
	for e2 in [weak, third, strong]:
		e2.dead = true
	var big := _mutant(run, Vector2(650, 600), 1000.0)
	big.boss = true
	var behind := _mutant(run, Vector2(700, 600), 2000.0)
	xr.shell_broke(a, "armor")
	check(is_equal_approx(float(big.pools["armor"]), 850.0) and is_equal_approx(float(behind.pools["armor"]), 2000.0), "a jump onto a boss takes 15% of its armor and ends the chain")
	for k in rule["mechanics"]:
		tb.erase(k)

	# the Showroom
	var ads: Array = BuildAds.all()
	var ok := true
	for ad in ads:
		if String(ad.get("fire", "")) == "" or (ad.get("channels", []) as Array).is_empty() or BuildAds.channels_text(ad) == "":
			ok = false
	check(ok and ads.size() == 36, "every ad says how its damage lands in the lab and how to fire it")
	check(BuildAds.channels_text({"channels": [["gun stacks", 62], ["reactions", 38]]}) == "gun stacks 62%, reactions 38%", "as a plain line")
	# cleanup
	check(FileAccess.file_exists("res://tools/run_tests.sh") and FileAccess.file_exists("res://HISTORY.md"), "the suite has a runner that gives each test its own folder, and the old release notes have their own file")
	for e3 in run.enemies:
		e3.queue_free()
	run.queue_free()
	await get_tree().process_frame
	RunController.sim = false
	print("\nv0.9.69 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
