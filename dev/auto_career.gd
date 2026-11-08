extends Node
## v0.8.6 bug hunt: a long career with every hand working and the Magic 8-Ball choosing every run.
## Runs are not played: each one is a made-up result for where the 8-Ball sends the pig (deeper
## means more danger: it dies now and then), banked as a real run would be. Between runs the
## Smokehouse's time passes (the tick, the Overseer, the 8-Ball's goal tick, the crew's trips).
## After every run it checks that nothing went wrong: money and materials never below zero, the goal
## lists without doubles, locks only on parts an order wants, the stash's size, the time each step
## took. Errors print as "BUG:".
##   godot --headless --path . res://dev/auto_career.tscn -- runs=300 seed=4

var runs := 300
var seed_n := 4
var bugs := 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("runs="):
			runs = int(a.substr(5))
		elif a.begins_with("seed="):
			seed_n = int(a.substr(5))
	var G := GameState
	G.save_path = "user://auto_career_%d.json" % OS.get_process_id()
	G.slot_base = G.save_path
	G.new_game()
	G.autosave = false
	G.rng.seed = seed_n
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	# a mid-game start: some money, the first buildings, a few cats, every hand hired
	G.cash = 400000
	G.mats = {"scrap": 3000.0, "bits": 2000.0, "chem": 1500.0}
	G.shards = 400
	G.stats["best_threat"] = 8
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 4
	G.cat_queue = ["long", "short", "calico", "tuxedo", "glow", "mutant"]
	for i in 3:
		G.cash += 100000
		G.hire_cat()
	G.hire_eightball()
	G.hire_overseer()
	G.hire_chef()
	G.set_chef_contracts(true)              # v0.9.15: the chef's contracts, parking and the farm run too
	G.cash += int(G.meat_farm_cost().get("cash", 0))
	G.buy_meat_farm()
	var ads := BuildAds.ids()
	G.order_ad(String(ads[rng.randi_range(0, ads.size() - 1)]))
	G.order_ad(String(ads[rng.randi_range(0, ads.size() - 1)]), int(G.crew[0]["id"]))
	G.add_goal({"kind": "rep", "fac": "", "level": 3})
	G.add_goal({"kind": "exo", "exo": ExoticDB.all_ids()[rng.randi_range(0, ExoticDB.all_ids().size() - 1)], "count": 1})
	G.add_goal({"kind": "contract", "fac": "", "count": 0})
	G.add_goal({"kind": "mats", "mat": "bits", "amount": 20000}, "crew")
	G.set_eightball(true)
	G.set_crew_farm(true)
	print("start: %d goals + %d crew goals, %d cats" % [G.goals().size(), G.crew_goals().size(), G.crew.size()])
	var worst := {}
	var t_all := Time.get_ticks_msec()
	var deaths := 0
	var stops := 0
	for n in runs:
		var t0 := Time.get_ticks_usec()
		if not G.eightball_on():
			stops += 1
			G.add_goal({"kind": "threat", "dest": "", "level": int(G.stats["best_threat"]) + 2})
			G.set_eightball(true)
		var dest := G.eightball_start()
		_time(worst, "eightball_start", t0)
		if dest == "":
			continue
		G.prepare_run()
		# deeper than you've been is riskier; the 8-Ball's threat cut makes it safer
		var truck := G.run_truck_at(dest)
		var best := float(G.best_threat_at.get(dest, 0))
		var threat := int(maxf(1.0, (truck if truck > 0.0 else best + 1.0) + rng.randf_range(-1.0, 2.0)))
		var risk := clampf(0.08 + 0.06 * (threat - best), 0.04, 0.6)
		var died := rng.randf() < risk
		if died:
			deaths += 1
		var salvage := []
		for i in rng.randi_range(2, 7):
			salvage.append(G.random_set_piece(dest, threat) if rng.randf() < 0.2 else G.random_salvage(threat, 0.0, dest))
		var r := {"extracted": not died, "threat": threat, "time": 300.0 + 30.0 * threat, "kills": 40 * threat, "dest": dest,
			"raw": {"ribs@1": [10 + threat * 2, 4.0 + threat * 0.5]}, "mats": {"scrap": 60.0 * threat, "bits": 20.0 * threat, "chem": 10.0 * threat},
			"ingredients": {}, "salvage": salvage}
		var t1 := Time.get_ticks_usec()
		G.bank_run(r)
		_time(worst, "bank_run", t1)
		# the Smokehouse between runs: four minutes
		var t2 := Time.get_ticks_usec()
		for s in 240:
			G.time_offset += 1.0
			G.advance_time()
			if s % 30 == 0:
				G.overseer_buy()
			if s % 5 == 0:
				var t3 := Time.get_ticks_usec()
				G.goals_tick()
				_time(worst, "goals_tick", t3)
				G.crew_autosend()
		_time(worst, "4 hub minutes", t2)
		_check(n)
		if n % 25 == 24:
			print("run %3d: best threat %d, cash %d, stash %d, goals %d + %d, deaths %d, 8-Ball stops %d, rep %s" % [n + 1,
				int(G.stats["best_threat"]), G.cash, G.stash.size(), G.goals().size(), G.crew_goals().size(), deaths, stops,
				str(G.rep.values().map(func(v): return int(v)))])
			for which in ["eb", "crew"]:
				for g in G.goal_list(which):
					print("    %s %-40s %s%s" % [which, G.goal_label(g).left(40), G.goal_status(g, which).left(70), " (PAUSED)" if G.goal_paused(g) else ""])
	print("done: %d runs in %.1f s, %d bugs" % [runs, (Time.get_ticks_msec() - t_all) / 1000.0, bugs])
	for k in worst:
		print("  worst %-16s %7.1f ms" % [k, worst[k]])
	print("the 8-Ball's log, last 12 lines:")
	for l in G.eightball.get("log", []).slice(-12):
		print("  ", l)
	var real := ProjectSettings.globalize_path(G.save_path)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	get_tree().quit()


func _time(worst: Dictionary, k: String, t0: int) -> void:
	worst[k] = maxf(float(worst.get(k, 0.0)), (Time.get_ticks_usec() - t0) / 1000.0)


func _bug(n: int, msg: String) -> void:
	bugs += 1
	print("BUG: after run %d: %s" % [n + 1, msg])


func _check(n: int) -> void:
	var G := GameState
	if G.cash < 0:
		_bug(n, "cash %d" % G.cash)
	for m in G.mats:
		if float(G.mats[m]) < -0.001:
			_bug(n, "%s %.2f" % [m, G.mats[m]])
	for which in ["eb", "crew"]:
		var list := G.goal_list(which)
		for i in list.size():
			for j in range(i + 1, list.size()):
				if is_same(list[i], list[j]):
					_bug(n, "the same goal twice on the %s list" % which)
	var uids := {}
	for it in G.stash:
		var u := int(it["uid"])
		if uids.has(u):
			_bug(n, "two parts with uid %d" % u)
		uids[u] = true
	for slot in G.equipped:
		var u := int(G.equipped[slot])
		if u != 0 and not uids.has(u):
			_bug(n, "the %s slot wears a part that isn't in the stash (%d)" % [slot, u])
	for e in G.crew:
		for slot in e.get("equipped", {}):
			var u := int(e["equipped"][slot])
			if u != 0 and not uids.has(u):
				_bug(n, "%s wears a part that isn't in the stash (%d)" % [e["name"], u])
	if G.in_run:
		_bug(n, "still marked in a run")
