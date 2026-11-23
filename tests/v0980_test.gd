extends Node
## v0.9.80 (from the v0.9.79 logs): an order whose step drops at a map that is not open goes to open it; a set
## piece another order wants as it is is not re-forged; an order out for parts that drop past a threat starts a
## level under it when the build lasts past it.
##   godot --headless --path . res://tests/v0980_test.tscn

const TEST_SAVE := "user://v0980_test_save.json"
var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	var G := GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false

	# 1. a locked map an order needs
	G.new_game()
	G.hire_eightball()
	var found := {}
	for id in BuildAds.ids():
		var ad := BuildAds.get_ad(String(id))
		var st: Dictionary = G.ad_next_step(ad)
		if not (st.get("open", {}) as Dictionary).is_empty() and not (st.get("locked", []) as Array).is_empty():      # (v0.9.88: a material it lacks waits at a locked map)
			found = {"ad": ad, "st": st}
			break
	check(not found.is_empty(), "(a new truck: some Showroom build has a step at a map that is not open)")
	if not found.is_empty():
		var st: Dictionary = found["st"]
		var ad: Dictionary = found["ad"]
		var open: Dictionary = st.get("open", {})
		check(String(open.get("kind", "")) == "unlock" and WorldDB.DESTINATIONS.has(String(open.get("dest", ""))) and not G.dest_unlocked(String(open["dest"]))
			and (int(st.get("step", -1)) >= 0 or String(st["why"]).contains("isn't open yet")), "its step carries the job of opening that map (%s)" % str(open))
		var d := String(open.get("dest", ""))
		check(G.order_ad(String(ad["id"])), "(the build is ordered)")
		var g: Dictionary = G.orders()[0]
		var first: Dictionary = st.get("sub", {})
		var fp: Dictionary = G.goal_plan(first) if not first.is_empty() else {}
		var up: Dictionary = G.goal_plan(open)
		var p: Dictionary = G.goal_plan(g)
		if fp.has("dest") or fp.has("act"):
			check(p.get("dest", "") == fp.get("dest", "") and p.get("act", "") == fp.get("act", ""), "a still or an exotic it lacks comes first, as before (%s)" % String(p.get("why", "")).substr(0, 90))
		elif up.has("dest") or up.has("act"):
			check(String(p.get("why", "")).contains("to open") and not String(p.get("why", "")).contains("better rolls"),
				"the 8-Ball's plan for the order is to open it, not better rolls (%s)" % String(p.get("why", "")).substr(0, 110))
		else:
			check(String(p.get("why", "")).contains("better rolls"), "the map cannot be opened yet (%s): it farms rolls as before" % String(up.get("blocked", "")))
		# with every still built and the exotic's goal out of the way, the map is what it goes for
		var fuels: Array = FuelDB.FUELS.keys()
		for i in mini(G.plots.size(), fuels.size()):
			G.plots[i]["open"] = true
			G.plots[i]["fuel"] = String(fuels[i])
		G._commit()
		# v0.9.88: with everything that drops where the truck can go already in it, only a locked place's materials are missing
		for nid in RecipeDB.all_ids():
			var where: Array = RecipeDB.places(String(nid))
			if String(nid).begins_with("mut_") or String(nid) == RecipeDB.RARE or where.any(func(dd): return G.dest_unlocked(String(dd))):
				G.add_named(String(nid), 100000, "test")
		var hit := {}
		for id in BuildAds.ids():
			var a1 := BuildAds.get_ad(String(id))
			if not hit.is_empty() or (G.ad_next_step(a1).get("open", {}) as Dictionary).is_empty():
				continue
			var d1: Dictionary = a1.duplicate(true)       # the same build with no exotic
			d1.erase("upgrade")
			var a2 := BuildAds.get_ad(G._add_custom_ad(d1, "NO EXOTIC %s" % String(id)))
			var s2: Dictionary = G.ad_next_step(a2)
			if (s2.get("sub", {}) as Dictionary).is_empty() and not (s2.get("open", {}) as Dictionary).is_empty():      # (v0.9.88: other materials may still be farmable)
				var u2: Dictionary = G.goal_plan(s2["open"])
				if u2.has("dest") or u2.has("act"):
					hit = {"ad": a2, "open": s2["open"], "up": u2}
		check(not hit.is_empty(), "(with the stills built and no exotic to make, a build waits only on a locked map that can be opened)")
		if not hit.is_empty():
			for i in range(G.goals().size() - 1, -1, -1):
				G.remove_goal_at(i)
			G.order_ad(String(hit["ad"]["id"]))
			var p2: Dictionary = G.goal_plan(G.orders()[0])
			check(String(p2.get("why", "")).contains("to open") and not String(p2.get("why", "")).contains("better rolls"),
				"the order's plan is to open %s, not better rolls (%s)" % [String(hit["open"]["dest"]), String(p2.get("why", "")).substr(0, 120)])
			check(p2.get("dest", "") == hit["up"].get("dest", "") and p2.get("act", "") == hit["up"].get("act", ""), "by the road an open-a-map goal takes")
			var d2 := String(hit["open"]["dest"])
			var u: Dictionary = WorldDB.DESTINATIONS[d2]["unlock"]
			G.stats["best_threat"] = 99
			G.upgrades["engine"] = 99
			if u.has("rep"):
				G.rep[String(u["rep"][0])] = 999999.0
			G._commit()
			if G.dest_unlocked(d2):
				var s3: Dictionary = G.ad_next_step(hit["ad"])
				check(String((s3.get("open", {}) as Dictionary).get("dest", "")) != d2, "with the map open that job is gone")
			else:
				print("NOTE could not open %s in the test" % d2)

	# 2. a set piece another order wants as it is
	G.new_game()
	G.hire_eightball()
	var pair := {}
	for id in BuildAds.ids():
		var a0 := BuildAds.get_ad(String(id))
		if not pair.is_empty() or BuildAds.set_wants(a0).is_empty():
			continue
		var sid := String(BuildAds.set_wants(a0)[0][0])
		if not SetDB.SETS.has(sid):
			continue
		for piece in SetDB.SETS[sid]["pieces"]:
			var slot := String(ItemDB.part_def(piece).get("slot", ""))
			if slot == BuildAds.key_slot(a0) or not a0["lanes"].has(slot) or not pair.is_empty():
				continue
			for l in ItemDB.ARCHETYPES:
				if String(ItemDB.ARCHETYPES[l]["slot"]) == slot and l != String(a0["lanes"][slot]) and l != String(ItemDB.part_def(piece).get("lane", "")):
					var d0: Dictionary = a0.duplicate(true)
					d0["lanes"][slot] = l
					var bid: String = G._add_custom_ad(d0, "THE SAME WITH ANOTHER LANE")
					var b0 := BuildAds.get_ad(bid)
					if not b0.is_empty() and BuildAds.set_need(b0, sid) > 0 and String(b0["lanes"][slot]) == l:
						pair = {"a": a0, "b": b0, "piece": String(piece), "slot": slot}
					break
	check(not pair.is_empty(), "(two builds share a set and name different lanes for one of its pieces)")
	if not pair.is_empty():
		var a: Dictionary = pair["a"]
		var b: Dictionary = pair["b"]
		var slot := String(pair["slot"])
		for l in ItemDB.ARCHETYPES:
			if not G.lane_blueprints.has(l):
				G.lane_blueprints.append(l)
		var it: Dictionary = G.make_item(String(pair["piece"]), 3, [], "")
		it["tier"] = 4
		it["free_lane"] = String(b["lanes"][slot])
		G.stash.append(it)
		check(G.item_lane(it) == String(b["lanes"][slot]) and G.can_reforge(it, String(a["lanes"][slot])), "(a piece of it on the second build's lane, that could be re-forged to the first's)")
		G.order_ad(String(a["id"]))
		var wants := func() -> bool:
			return G.eightball_craft_plan(a).any(func(s): return String(s["kind"]) == "reforge" and int(s["id"]) == int(it["uid"]))
		check(wants.call(), "only the first build ordered: the 8-Ball would re-forge it")
		G.order_ad(String(b["id"]))
		check(G.orders().size() == 2 and G._other_order_keeps(it, a) and not wants.call(), "the second ordered too: it is left on the lane that one wants")
		check(not G._other_order_keeps(it, b), "(the second build has no quarrel with it)")
		for i in range(G.goals().size() - 1, -1, -1):
			if String(G.goals()[i].get("ad", "")) == String(b["id"]):
				G.remove_goal_at(i)
		check(G.orders().size() == 1 and wants.call(), "the second removed: it may be re-forged again")

	# 3. a deep order's start
	G.new_game()
	G.stats["best_threat"] = 60
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 60
	var lo: Dictionary = G.compute_loadout()
	G._eb_start = 57
	G._eb_hold = true
	G._eb_adj = 0
	G._eb_deep = 21.0
	G.shog_held(lo, "outskirts", 20.6, true, false, 300.0)
	check(G.run_start_threat("outskirts") == 14 and G.run_start_held("outskirts") == "this build lasts to about threat 20 here: short of threat 21, where the order's parts drop",
		"a build that stops at 20.6: six under, and the log says it is short (%d: %s)" % [G.run_start_threat("outskirts"), G.run_start_held("outskirts")])
	G.shog_held(lo, "outskirts", 23.6, true, false, 300.0)       # (half way up: 22.1)
	check(is_equal_approx(G.shog_hold(lo, "outskirts"), 22.1) and G.run_start_threat("outskirts") == 20, "one that stops at 22.1: it starts at 20, a level under where the parts drop (six under was 16)")
	check(G.run_start_held("outskirts") == "this build lasts to about threat 22 here, and the order's parts drop past 21", "and the log says why (%s)" % G.run_start_held("outskirts"))
	G._eb_deep = 0.0
	check(G.run_start_threat("outskirts") == 16 and G.run_start_held("outskirts") == "this build lasts to about threat 22 here", "no deep order: six under, as before")
	G._eb_deep = 21.0
	G.shog_held(lo, "outskirts", 40.0, false)
	check(G.run_start_threat("outskirts") == 34, "a build that lasts to 40: six under is deeper already, and stands")
	G.shog_held(lo, "outskirts", 22.1, true, false, 300.0)
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 20
	check(G.start_dial_max("outskirts") == 17 and G.run_start_threat("outskirts") == 17, "never past the dial's top")
	G._eb_hold = false
	G._eb_start = 5
	check(G.run_start_threat("outskirts") == 5, "an instruction's own start stands")
	G._eb_start = -1
	G._eb_deep = 0.0

	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.80 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
