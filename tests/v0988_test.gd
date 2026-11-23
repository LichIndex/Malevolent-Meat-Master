extends Node
## v0.9.88, the balance release (Balance Survey): even bosses, a mutator three times at most, Anvil at 12 stacks,
## the chef waiting for the smoker.

const TEST_SAVE := "user://v0988_test_save.json"
var passed := 0
var failed := 0
var G


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _run(dest: String) -> RunController:
	Settings.fire_quality = 0
	FireSim.auto_quality = false
	G.new_game()
	G.destination = dest
	G.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	for i in 3:
		await get_tree().process_frame
	return run


## The pools of bosses drawn forty ways at this threat: {kind drawn: total}.
func _bosses(run: RunController, threat: float) -> Dictionary:
	run.threat = threat
	var out := {}
	for k in 40:
		run.boss_rng.seed = 5000 + k
		run._spawn_boss()
		var b: Enemy = run.boss
		var tot := 0.0
		for pl in Enemy.POOLS:
			tot += float(b.max_pools[pl])
		out[b.type_id] = tot
		run.enemies.erase(b)
		b.queue_free()
		run.boss = null
	return out


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	var q0: int = Settings.fire_quality
	var auto0: bool = FireSim.auto_quality

	# ---- a boss is the same size whatever mutant it is drawn as
	check(Balance.BOSS_EVEN == 1, "even bosses are the game's rule")
	var run: RunController = await _run("scrap_mountain")
	var now: Dictionary = _bosses(run, 25.0)
	Balance.BOSS_EVEN = 0
	var old: Dictionary = _bosses(run, 25.0)
	Balance.BOSS_EVEN = 1
	var lo := INF
	var hi := 0.0
	for id in old:
		lo = minf(lo, float(old[id]))
		hi = maxf(hi, float(old[id]))
	var n_lo := INF
	var n_hi := 0.0
	for id in now:
		n_lo = minf(n_lo, float(now[id]))
		n_hi = maxf(n_hi, float(now[id]))
	check(old.size() >= 3 and hi / lo > 50.0, "by the old rule, at an Armor place at threat 25, the biggest boss drawn is %.0f times the smallest (%d kinds drawn)" % [hi / lo, old.size()])
	check(now.size() >= 3 and n_hi / n_lo < 1.001, "now every kind drawn makes the same boss")
	check(n_lo > lo and n_hi < hi, "and it is between the two: %.2f million (they ran from %.2f to %.2f million)" % [n_lo / 1e6, lo / 1e6, hi / 1e6])
	# the middle by how often each kind comes: the geometric mean of the old sizes, weighted by the roster
	var w: Dictionary = EnemyDB.weights_at(25.0, run.dest["roster"])
	var lg := 0.0
	var ws := 0.0
	for id in w:
		if old.has(id):
			lg += float(w[id]) * log(float(old[id]))
			ws += float(w[id])
	check(old.size() == w.size() and absf(exp(lg / ws) / n_lo - 1.0) < 0.001, "it is the middle of that place's mutants, by how often each comes")
	# a stack a mutation lands (Backfire, Toxic) is a bare one in the game; the lab can make it a fired one
	var beh0: Dictionary = run.lo["tanks"][0]["behaviors"]
	var set0: float = float(beh0.get("set_bonus", 0.0))
	beh0["set_bonus"] = 1.5
	var full: float = run.landed_dmg(0)
	Balance.LANDED_FULL = 0
	var bare: float = run.landed_dmg(0)
	Balance.LANDED_FULL = 1
	check(Balance.LANDED_FULL == 1 and full > float(run.lo["tanks"][0]["dmg"]) * 2.4, "a stack a mutation lands takes the kit's bonuses, as a fired stack does (%.2f with a +150%% set bonus)" % full)
	check(is_equal_approx(bare, float(run.lo["tanks"][0]["dmg"])), "it was a bare one: the tank's own damage (%.2f)" % bare)
	beh0["set_bonus"] = set0
	# the theme still shares the pools out
	run.boss_rng.seed = 77
	run._spawn_boss()
	var bb: Enemy = run.boss
	var tot := float(bb.max_pools["armor"]) + float(bb.max_pools["health"]) + float(bb.max_pools["shield"])
	check(absf(float(bb.max_pools["armor"]) / tot - float(BossDB.THEME_POOLS["armor"]["armor"])) < 0.001, "the place's theme still shares its pools out (an Armor place: %d%% armor)" % int(round(100.0 * float(bb.max_pools["armor"]) / tot)))
	run.enemies.erase(bb)
	bb.queue_free()
	run.boss = null

	# ---- a mutator lands three times at the most
	check(Balance.MUTATOR_MAX == 3, "three landings a mutator is the game's rule")
	run.mutators.clear()
	var landed := 0
	for lvl in 30:
		var id: String = run._pick_mutator()
		if id != "":
			run.mutators.append(id)
			landed += 1
	var most := 0
	for id in EndgameDB.MUTATORS:
		most = maxi(most, run.mutators.count(id))
	check(landed == EndgameDB.MUTATORS.size() * 3 and most == 3, "thirty levels of Infested: %d landings, none more than three times" % landed)
	var before: int = run.mutators.size()
	var g0: Dictionary = run.growth.duplicate()
	run._add_mutator(run._pick_mutator())
	check(run.mutators.size() == before and run.growth == g0, "after that a level adds nothing")
	run.mutators.clear()
	run.queue_free()
	await get_tree().process_frame

	# ---- Anvil
	var anv: Dictionary = ItemDB.BEHAVIORS["anvil"]
	check(int(anv["mechanics"].get("anvil", anv.get("anvil", 0))) == 12 and String(anv.get("desc", anv.get("description", ""))).contains("12 stacks"), "Anvil lands 12 stacks (it was 4)")

	# ---- the chef waits for the smoker
	G.new_game()
	for k in [["kitchen", 14], ["smoker", 16]]:
		G.upgrades[k[0]] = k[1]
	G.hire_chef()
	G.parked = "junk_bazaar"
	G.sauced_meat.clear()
	G.raw_meat.clear()
	G.sauces.clear()
	G.pots.clear()
	var hour: int = G.smoker_hour()
	check(hour == int(G.smoker_capacity() * 3600.0 / G.smoker_idle_time()) and hour > G.smoker_capacity() * 10, "the smoker gets through %d cuts an hour parked (a load of %d every %d s)" % [hour, G.smoker_capacity(), int(G.smoker_idle_time())])
	G.raw_meat.append({"cut": "ribs", "qty": 600, "value": 4.5, "fresh": 1.0})
	G.sauces.append({"recipe": "basic_rub", "taste": [1.0, 0.0, 1.0], "portions": 60, "value_mult": 1.0})
	G._sauced_add({"cut": "brisket", "qty": hour + 1, "value": 9.0, "fresh": 1.0, "taste": [1.0, 0.0, 1.0], "value_mult": 1.4, "recipe": "basic_rub"})
	check(G.chef_pile_full() and G.chef_status().contains("WAITING FOR THE SMOKER"), "more than an hour's smoking is sauced: the chef says %s" % G.chef_status())
	var sauced0: int = G.sauced_count()
	var raw0: int = G.raw_count()
	var pots0: int = G.pots.size()
	G._chef_work(G.now())
	check(G.sauced_count() == sauced0 and G.raw_count() == raw0 and G.sauces.size() == 1 and G.pots.size() == pots0, "and neither sauces nor brews (raw %d, sauced %d, as they were)" % [G.raw_count(), G.sauced_count()])
	G.sauced_meat.clear()
	G._sauced_add({"cut": "brisket", "qty": hour - 100, "value": 9.0, "fresh": 1.0, "taste": [1.0, 0.0, 1.0], "value_mult": 1.4, "recipe": "basic_rub"})
	check(not G.chef_pile_full(), "under an hour's smoking: not waiting")
	G._chef_work(G.now())
	check(G.sauced_count() == hour - 100 + 60 and G.raw_count() == raw0 - 60, "the chef sauces again (60 more cuts)")
	G.chef = {}
	check(not G.chef_pile_full() and G.chef_status() == "", "with no chef there is nobody to wait")

	var md := Wiki.markdown()
	check(md.contains("three times at the most") and md.contains("The chef waits for the smoker") and md.contains("the middle of that place's mutants"), "the guide says all three")
	Settings.fire_quality = q0
	FireSim.auto_quality = auto0
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.88 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
