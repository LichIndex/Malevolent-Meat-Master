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
	for f in WorldDB.FACTIONS:                     # v0.9.26: favor is the set currency now (it was 400 Shards)
		G.favor[f] = 400.0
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
	var ads := BuildAds.ids()
	G.order_ad(String(ads[rng.randi_range(0, ads.size() - 1)]))
	G.order_ad(String(ads[rng.randi_range(0, ads.size() - 1)]), int(G.crew[0]["id"]))
	G.add_goal({"kind": "rep", "fac": "", "level": 3})
	G.add_goal({"kind": "exo", "exo": ExoticDB.all_ids()[rng.randi_range(0, ExoticDB.all_ids().size() - 1)], "count": 1})
	G.add_goal({"kind": "contract", "fac": "", "count": 0})
	G.add_goal({"kind": "mats", "mat": "bits", "amount": 20000}, "crew")
	# v0.9.23 hunt: everything since v0.9.18
	G.add_goal({"kind": "exo_all"})
	G.set_chef_contracts(true)
	G.sell_to("hagglers")
	G.tanks[0]["fuel"] = "fuel_lard"
	var li := G.save_loadout("Hunt kit")
	var oid: String = G.new_custom_ad_from_loadout(li)
	G.set_custom_field(oid, "mut:3", "toxic")
	G.order_ad(oid)
	G.set_eightball(true)
	G.set_crew_farm(true)
	G.set_scrap_unwanted(true)      # v0.9.23: a player scraps what no order wants (shards for the Bellows, the Shed)
	G.eightball["craft"] = true     # and lets the 8-Ball craft and re-forge for its orders
	print("start: %d goals + %d crew goals, %d cats" % [G.goals().size(), G.crew_goals().size(), G.crew.size()])
	var worst := {}
	var t_all := Time.get_ticks_msec()
	var deaths := 0
	var stops := 0
	var trucks := 0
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
		var bosses := threat / 5
		# v0.9.23: a real run's haul grows with the threat (cuts of a higher grade, more of them), awards the
		# destination's still blueprint at its threat, and brings the beat's bosses and their Flux
		var grade := mini(5, 1 + threat / 4)
		var bp: Dictionary = G.blueprint_for_dest(dest)
		var r := {"extracted": not died, "threat": threat, "time": 300.0 + 30.0 * threat, "kills": 40 * threat, "dest": dest,
			"raw": {"ribs@%d" % grade: [10 + threat * 3, (4.0 + threat * 1.5) * grade]}, "mats": {"scrap": 60.0 * threat, "bits": 20.0 * threat, "chem": 10.0 * threat},
			"ingredients": {}, "salvage": salvage, "bosses": bosses, "flux": bosses * (1 + threat / 10),
			"blueprint": String(bp.get("fuel", "")) if not bp.is_empty() and threat >= int(bp.get("threat", 99)) and not died else ""}
		var t1 := Time.get_ticks_usec()
		var leaf_kind := G.goal_kind(G._run_leaf) if not G._run_leaf.is_empty() else "-"
		var leaf_label := G.goal_label(G._run_leaf) if not G._run_leaf.is_empty() else "-"
		G.bank_run(r)
		if r.has("goal_paused"):
			var gg := G.active_goal("eb") if false else {}
			for x in G.goals():
				if G.goal_label(x) == str(r.get("goal", "")):
					gg = x
			var miss := str(G.order_missing(gg)) if not gg.is_empty() and G.goal_kind(gg) == "gear" else ""
			print("run %3d: PAUSED %s | leaf %s at %s, threat %d, snap %.1f; missing %s; worn tanks %s" % [n + 1, str(r.get("goal", "")), leaf_kind, dest, threat, G._run_snap, miss, str(G.tanks.map(func(t): return t["fuel"]))])
			if miss != "" and n > 100:
				var ad := BuildAds.get_ad(String(gg["ad"]))
				for slot in ItemDB.SLOTS:
					var w := G.find_item(int(G.equipped.get(slot, 0)))
					var want := String(ad["lanes"][slot])
					var cands := G.stash.filter(func(it): return G.item_slot(it) == slot and G.item_lane(it) == want and G.item_tier(it) >= G.top_tier())
					print("    %-8s wants %-10s worn %s (lane %s t%d set %s)  stash has %d at top tier: %s" % [slot, want, w.get("base", "-"), G.item_lane(w), G.item_tier(w), G.item_set(w),
						cands.size(), str(cands.map(func(it): return "%s/%s/%s" % [it["base"], G.item_set(it), "cat" if not G.crew_of(int(it["uid"])).is_empty() else ("loadout" if G.in_loadout(int(it["uid"])) else "free")]))])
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
		# v0.9.23: the counter's cats now and then (the keystone cat among them), and the Emporium: a new truck
		# halfway through once it's offered, then Berries spent on whatever is cheapest
		if n % 7 == 3 and not G.cat_queue.is_empty():
			G.high_five()
		if n % 10 == 9:
			G.scrap_unwanted_now()
		if trucks == 0 and n >= runs / 2 and G.can_new_truck():
			var before := {"recipes": G.recipes.size(), "cats": G.crew.size(), "customs": G.custom_ads.size(), "loadouts": mini(G.loadouts.size(), G.loadouts_kept())}
			var pay: Dictionary = G.berries_now()
			if not G.new_truck():
				_bug(n, "a new truck was offered but refused")
			else:
				trucks += 1
				print("run %3d: A NEW TRUCK: Spicy Level %d, +%d Berries (best %d)" % [n + 1, G.spicy_level(), int(pay["total"]), int(before.get("best", 0))])
				if G.stash.size() > ItemDB.STARTER_PARTS.size() or G.cash > int(G.shop_bonus("startcash")) + 1000 :
					_bug(n, "a new truck kept wealth: %d parts, %d cash" % [G.stash.size(), G.cash])
				if G.recipes.size() != before["recipes"] or G.crew.size() != before["cats"] or G.custom_ads.size() != before["customs"] + before["loadouts"]:
					_bug(n, "a new truck lost a keep: recipes %d/%d, cats %d/%d, customs %d/%d+%d" % [G.recipes.size(), before["recipes"], G.crew.size(), before["cats"], G.custom_ads.size(), before["customs"], before["loadouts"]])
				for e in G.crew:
					if not (e.get("equipped", {}) as Dictionary).is_empty():
						_bug(n, "%s crossed a new truck wearing parts" % e["name"])
				if not G.goals().is_empty():
					_bug(n, "the goal lists crossed a new truck")
				# the hands again, and a fresh list
				G.hire_eightball()
				G.hire_overseer()
				G.hire_chef()
				G.set_scrap_unwanted(true)
				G.set_crew_farm(true)
				G.eightball["craft"] = true
				G.cat_queue = ["long", "short", "calico"]
				G.add_goal({"kind": "rep", "fac": "", "level": 3})
				G.add_goal({"kind": "exo_all"})
				G.set_eightball(true)
				G.set_crew_farm(true)
		if G.berries() > 0 and n % 3 == 0:
			var cheapest := ""
			var cc := 1 << 30
			for id in PrestigeDB.LINES:
				if G.shop_level(id) < int(PrestigeDB.LINES[id]["levels"]) and PrestigeDB.cost(id, G.shop_level(id)) < cc:
					cc = PrestigeDB.cost(id, G.shop_level(id))
					cheapest = id
			if cheapest != "" and cc <= G.berries():
				if not G.buy_shop(cheapest):
					_bug(n, "couldn't buy %s for %d with %d Berries" % [cheapest, cc, G.berries()])
		_check(n)
		if n % 25 == 24:
			print("run %3d: best threat %d, cash %d, chem %d, stash %d, goals %d + %d, deaths %d, 8-Ball stops %d, rep %s" % [n + 1,
				int(G.stats["best_threat"]), G.cash, int(G.mats["chem"]), G.stash.size(), G.goals().size(), G.crew_goals().size(), deaths, stops,
				str(G.rep.values().map(func(v): return int(v)))])
			for which in ["eb", "crew"]:
				for g in G.goal_list(which):
					print("    %s %-40s %s%s" % [which, G.goal_label(g).left(40), G.goal_status(g, which).left(70), " (PAUSED)" if G.goal_paused(g) else ""])
	print("done: %d runs in %.1f s, %d bugs, %d new trucks, Spicy Level %d, %d Berries spent" % [runs, (Time.get_ticks_msec() - t_all) / 1000.0, bugs, trucks, G.spicy_level(), int(G.legacy.get("spent", 0)) if not G.legacy.is_empty() else 0])
	for k in worst:
		print("  worst %-16s %7.1f ms" % [k, worst[k]])
	var led: Dictionary = G.ledger.get("cash", {"in": {}, "out": {}})
	print("cash in: ", str(led["in"]).left(400))
	print("cash out: ", str(led["out"]).left(400))
	# the save survives a round trip: save, load, save again, the same bytes (bar the clock)
	G.save_game()
	var a := FileAccess.get_file_as_string(G.save_path)
	G.load_game()
	G.save_game()
	var b := FileAccess.get_file_as_string(G.save_path)
	var strip := func(t: String) -> String:
		var r := RegEx.new()
		r.compile('"(saved_at|real_time|wall|clock)[a-z_]*":\\s*[0-9.]+')
		return r.sub(t, "", true)
	if strip.call(a) != strip.call(b):
		_bug(runs, "a save changed on a load/save round trip (%d vs %d bytes)" % [a.length(), b.length()])
	else:
		print("save round trip: %d bytes, the same after a load" % b.length())
	print("the 8-Ball's log, last 30 lines:")
	for l in G.auto_log.slice(-30):
		print("  ", l["who"], ": ", l["text"])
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
	# v0.9.23: the new systems' invariants
	if G.flux != 0 or G.shards != 0 or G.mutagen != 0:
		_bug(n, "the old currencies moved: flux %d / shards %d / mutagen %d" % [G.flux, G.shards, G.mutagen])
	if not G.legacy.is_empty():
		if G.berries() < 0:
			_bug(n, "Berries below zero")
		for id in G.legacy.get("shop", {}):
			if int(G.legacy["shop"][id]) > int(PrestigeDB.LINES[id]["levels"]):
				_bug(n, "the Emporium's %s past its top" % id)
	var lo := G.compute_loadout()
	if float(lo["cone"]) > Balance.CAP_CONE_DEG + 0.01:
		_bug(n, "the cone past its cap: %.1f" % float(lo["cone"]))
	for p in lo["tanks"]:
		if float(p["swap_time"]) < Balance.SWAP_TIME_FLOOR - 0.001:
			_bug(n, "a swap under the floor")
	if G.target_faction() != Market.faction_of_dest(G.parked):
		_bug(n, "the sell-to and the parked turf disagree")
	for g in G.goals():
		if G.goal_kind(g) == "exo_all" and G.goal_done(g):
			_bug(n, "a finished every-exotic goal still on the list")
	for it in G.stash:
		if ItemDB.part_def(String(it.get("base", ""))).is_empty():
			_bug(n, "a part with an unknown base: %s" % it.get("base", ""))
