extends Node
## v0.8.6 performance check: a late-game state (a big stash, a full crew, the 8-Ball with goals,
## the Overseer, the chef), then the time of what runs often: saving and loading, the kit, the
## 8-Ball's planning, the once-a-second tick, a minute of the Smokehouse with every hand at work,
## and banking a run.
##   godot --headless --path . res://dev/perf_check.tscn -- stash=500

const SAVE := "user://perf_check_save.json"
var stash_n := 500


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("stash="):
			stash_n = int(a.substr(6))
	var G := GameState
	G.save_path = SAVE
	G.slot_base = SAVE
	G.new_game()
	G.cash = 5000000
	G.mats = {"scrap": 60000.0, "bits": 60000.0, "chem": 30000.0}
	for k in G.upgrades:
		G.upgrades[k] = 8
	G.shards = 14000
	G.mutagen = 1200
	G.stats["best_threat"] = 24
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 20
	for f in WorldDB.FACTIONS:
		G.rep[f] = 160.0
	G.still_blueprints = FuelDB.ORDER.duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in stash_n:
		if i % 3 == 0:
			G.stash.append(G.random_set_piece(["outskirts", "rust_flats", "glow_crater", "sewer_delta"][i % 4], 20.0))
		else:
			G.stash.append(G.random_salvage(20.0))
	G.cat_queue = ["long", "short", "calico", "tuxedo", "glow", "mutant"]
	for i in 3:
		G.cash += 100000
		G.hire_cat()
	G.hire_eightball()
	G.hire_overseer()
	G.hire_chef()
	var ads := BuildAds.ids()
	G.order_ad(String(ads[0]))
	G.order_ad(String(ads[3]), int(G.crew[0]["id"]))
	G.add_goal({"kind": "rep", "fac": "", "level": 4})
	G.add_goal({"kind": "exo", "exo": "exo_lard_nozzle_2", "count": 1})
	G.add_goal({"kind": "contract", "fac": "", "count": 0})
	G.add_goal({"kind": "mats", "mat": "bits", "amount": 99999}, "crew")
	G.set_eightball(true)
	G.set_crew_farm(true)
	G.autosave = true
	print("state: stash %d, crew %d, goals %d + %d" % [G.stash.size(), G.crew.size(), G.goals().size(), G.crew_goals().size()])
	_t("save_game", 5, G.save_game)
	var sz := FileAccess.get_file_as_bytes(SAVE).size()
	print("  (the save is %d KB)" % int(sz / 1024))
	_t("load_game", 3, G.load_game)
	_t("compute_loadout", 20, G.compute_loadout)
	_t("kit_power(compute_loadout)", 20, func(): G.kit_power(G.compute_loadout()))
	_t("eightball_dest + reason", 10, func():
		G.eightball_dest()
		G.eightball_reason())
	_t("goals_tick", 10, G.goals_tick)
	for which in ["eb", "crew"]:
		for g in G.goal_list(which):
			_t("  plan %s %s" % [which, G.goal_label(g).left(24)], 5, func(): G.goal_plan(g, 0, which == "crew"))
	_t("  active_goal eb", 5, func(): G.active_goal("eb"))
	_t("  idle_plan crew", 5, func(): G.idle_plan("crew"))
	_t("  BuildAds.check", 10, func(): BuildAds.check(BuildAds.get_ad(String(BuildAds.ids()[0]))))
	_t("  ad_next_step", 10, func(): G.ad_next_step(BuildAds.get_ad(String(BuildAds.ids()[0]))))
	_t("  order_matched (you)", 10, func(): G.order_matched(G.goals()[0]))
	_t("  order_next_step (cat)", 10, func(): G.order_next_step(G.crew_goals()[0]))
	_t("  _goal_metric gear", 10, func(): G._goal_metric(G.goals()[0]))
	var ad0 := BuildAds.get_ad(String(G.goals()[0]["ad"]))
	_t("  ad_next_step (no owner)", 10, func(): G.ad_next_step(ad0))
	_t("  ad_next_step (owner you)", 10, func(): G._owner_call(0, func(): return G.ad_next_step(ad0)))
	_t("  check (owner you)", 10, func(): G._owner_call(0, func(): return BuildAds.check(ad0)))
	_t("  ad_plan (owner you)", 10, func(): G._owner_call(0, func(): return G.ad_plan(ad0)))
	_t("  crew_of x500", 10, func():
		for it in G.stash:
			G.crew_of(int(it["uid"])))
	_t("  ad_wants x500", 10, func():
		for it in G.stash:
			G.ad_wants(it, ad0))
	_t("crew_plan", 10, G.crew_plan)
	_t("advance_time (the 1 s tick)", 20, G.advance_time)
	_t("overseer_next", 20, G.overseer_next)
	_t("unwanted_parts", 10, G.unwanted_parts)
	_t("old_order_locks", 10, G.old_order_locks)
	_t("release_order_locks", 10, G.release_order_locks)
	# a minute of the Smokehouse with every hand at work (GameState._process at 60 fps)
	var commits := [0]
	G.changed.connect(func(): commits[0] += 1)
	var t0 := Time.get_ticks_usec()
	var worst := 0.0
	for f in 3600:
		var a := Time.get_ticks_usec()
		G._process(1.0 / 60.0)
		worst = maxf(worst, (Time.get_ticks_usec() - a) / 1000.0)
	print("  a minute of the hands' work: %.0f ms in all, worst frame %.1f ms, %d full changes (each one a save)" % [(Time.get_ticks_usec() - t0) / 1000.0, worst, commits[0]])
	# banking a run with 30 parts of salvage
	var salvage := []
	for i in 30:
		salvage.append(G.random_salvage(22.0))
	var r := {"extracted": true, "threat": 22, "time": 600.0, "kills": 900, "dest": "outskirts", "raw": {"ribs@1": [40, 9.0]}, "mats": {"scrap": 400.0}, "ingredients": {}, "salvage": salvage}
	_t("bank_run (30 parts)", 1, func(): G.bank_run(r.duplicate(true)))
	var real := ProjectSettings.globalize_path(SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	G.autosave = false
	get_tree().quit()


func _t(label: String, n: int, cb: Callable) -> void:
	var t := Time.get_ticks_usec()
	for i in n:
		cb.call()
	print("  %-34s %8.2f ms" % [label, (Time.get_ticks_usec() - t) / 1000.0 / n])
