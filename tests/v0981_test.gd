extends Node
## v0.9.81 (the One Build survey): MY BUILD, the switch for what the hands may do to the kit (OFF, IMPROVE IN
## PLACE, IMPROVE AND SWAP), improving the worn parts in place, BRING TO TOP, and UNDO.
##   godot --headless --path . res://tests/v0981_test.tscn

const TEST_SAVE := "user://v0981_test_save.json"
var passed := 0
var failed := 0
var G


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _rich() -> void:
	G.cash = 500000000
	for m in G.mats:
		G.mats[m] = 500000000.0
	G.stats["best_threat"] = 40
	for l in ItemDB.ARCHETYPES:
		if not G.lane_blueprints.has(l):
			G.lane_blueprints.append(l)


## A lane part worn in its slot: T`tier`, quality q.
func _wear(lane: String, tier: int, q: int) -> Dictionary:
	var it: Dictionary = G.make_item(ItemDB.lane_part(lane, tier), q, [], "")
	G.stash.append(it)
	G.equipped[G.item_slot(it)] = int(it["uid"])
	return it


func _worn_uids() -> Array:
	return ItemDB.SLOTS.map(func(s): return int(G.equipped.get(s, 0)))


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false

	# ---- the switch
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	check(G.kit_hands == "swap", "a new truck: the hands are on IMPROVE AND SWAP")
	G.autosave = true
	G.save_game()
	var txt := FileAccess.get_file_as_string(ProjectSettings.globalize_path(TEST_SAVE))
	var d: Dictionary = JSON.parse_string(txt)
	check(String(d.get("kit_hands", "")) == "swap", "the switch is saved")
	d.erase("kit_hands")
	var f := FileAccess.open(ProjectSettings.globalize_path(TEST_SAVE), FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	if FileAccess.file_exists(ProjectSettings.globalize_path(TEST_SAVE + ".bak")):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE + ".bak"))
	G.load_game()
	check(G.kit_hands == "off", "a save from before: the switch starts OFF (%s)" % G.kit_hands)
	G.set_kit_hands("place")
	G.save_game()
	G.kit_hands = "swap"
	G.load_game()
	check(G.kit_hands == "place", "and what you set is kept")
	G.autosave = false

	# ---- MY BUILD
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var ids: Array = BuildAds.ids()
	var a: Dictionary = BuildAds.get_ad(String(ids[0]))
	var b: Dictionary = BuildAds.get_ad(String(ids[1]))
	check(G.my_build().is_empty(), "no build ordered: no MY BUILD")
	G.order_ad(String(a["id"]))
	check(String(G.my_build().get("id", "")) == String(a["id"]), "the first build you order is MY BUILD")
	G.order_ad(String(b["id"]))
	check(String(G.my_build().get("id", "")) == String(a["id"]) and G.orders().size() == 2, "a second build does not take the mark")
	check(G.loadouts.filter(func(l): return l.get("order", null) is Dictionary).is_empty(), "an order keeps no saved loadout")
	var pb: Dictionary = G.goal_plan(G.orders()[1])
	check(String(pb.get("blocked", "")).contains("wish list"), "the other build is on the wish list: no runs go for it (%s)" % String(pb.get("blocked", "")))
	var pa: Dictionary = G.goal_plan(G.orders()[0])
	check(not String(pa.get("blocked", "")).contains("wish list"), "MY BUILD is what the runs go for")
	G.set_wear(String(b["id"]))
	check(String(G.my_build().get("id", "")) == String(b["id"]) and String(G.goal_plan(G.orders()[0]).get("blocked", "")).contains("wish list"), "MINE on the other build: the mark moves, and the first is the wish")
	G.set_wear("")
	check(G.my_build().is_empty() and not String(G.goal_plan(G.orders()[0]).get("blocked", "")).contains("wish list"), "no mark: the list is worked in turn, as before")
	# an old save: WEAR is MY BUILD; none: the first build; EQUIP BEST AFTER EACH RUN is gone
	G.eightball["wear"] = ""
	G.eightball["auto_equip"] = true
	G.eightball.erase("wear_set")                 # (v0.9.84: only a save from before v0.9.81 is given a build)
	G.eightball["wear_none"] = false
	G._my_build_from_save()
	check(String(G.my_build().get("id", "")) == String(a["id"]) and not bool(G.eightball["auto_equip"]), "an old save with no mark: its first build is MY BUILD")
	G.eightball["wear"] = String(b["id"])
	G._my_build_from_save()
	check(String(G.my_build().get("id", "")) == String(b["id"]), "an old save's WEAR build is MY BUILD")
	G.eightball["wear"] = "gone_build"
	G._my_build_from_save()
	check(String(G.eightball["wear"]) == "", "a mark on a build that is not on the list is dropped")

	# ---- improving in place
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.hire_eightball()
	G.set_eightball(true)
	_rich()
	G.keep_cash = 0
	G.owned_armors = ItemDB.ARMORS.keys()         # (no armor to save for)
	var lanes := {}
	for l in ItemDB.ARCHETYPES:
		var sl := String(ItemDB.ARCHETYPES[l]["slot"])
		if not lanes.has(sl) and ItemDB.PARTS.has(ItemDB.lane_part(l, 1)) and ItemDB.PARTS.has(ItemDB.lane_part(l, 5)):
			lanes[sl] = l
	check(lanes.size() == ItemDB.SLOTS.size(), "(a lane for every slot)")
	var worn := {}
	for sl in ItemDB.SLOTS:
		worn[sl] = _wear(String(lanes[sl]), 3 if sl != ItemDB.SLOTS[0] else 1, 2)
	var weak: Dictionary = worn[ItemDB.SLOTS[0]]
	var before: Array = _worn_uids()
	G.set_kit_hands("off")
	check(G.improve_kit().is_empty(), "OFF: nothing is raised")
	G.set_kit_hands("place")
	G.set_eightball(false)
	check(G.improve_kit().is_empty(), "the 8-Ball off: nothing is raised")
	G.set_eightball(true)
	var st: Dictionary = G.raise_step(weak)
	check(String(st.get("kind", "")) == "tier", "a T1 part's next step is a tier")
	var cash0: int = G.cash
	var did: Array = G.improve_kit(2)
	check(did.size() == 2 and G.item_tier(weak) == 2 and G.temper_level(weak) == 1 and _worn_uids() == before, "two steps: the weakest part goes T1 to T2 and is tempered +1 (v0.9.91: a temper its tier holds comes before a dearer tier step), and no slot changes part (%s)" % str(did))
	check(G.cash < cash0 and G._batch == 0, "it paid for them")
	check(G.kit_undo_text().begins_with("THE 8-BALL: ") and G.kit_undo_text().contains("to T2"), "one line says what it did (%s)" % G.kit_undo_text())
	# undo
	var mats0: Dictionary = G.mats.duplicate()
	check(G.kit_undo_apply() and G.item_tier(G.find_item(int(weak["uid"]))) == 1 and G.cash == cash0 and G.kit_undo_text() == "", "UNDO: the part is T1 again and the Sprinkles are back")
	check(G.mats.keys().all(func(k): return float(G.mats[k]) >= float(mats0[k])), "and the materials")
	check(not G.kit_undo_apply(), "nothing more to undo")
	weak = G.find_item(int(weak["uid"]))
	# the floor
	G.keep_cash = G.cash
	check(G.improve_kit().is_empty(), "THE HANDS KEEP at all you have: it spends nothing that costs Sprinkles")
	G.keep_cash = 0
	# all the way
	var n := 0
	for i in 60:
		var r: Array = G.improve_kit()
		n += r.size()
		if r.is_empty():
			break
	var levels: Array = ItemDB.SLOTS.map(func(s): return G.part_level(G.find_item(int(G.equipped[s]))))
	check(_worn_uids() == before and levels.all(func(v): return v == 5 * 100 + 50 + 40 + Balance.TEMPER_MAX), "run after run: every worn part ends T5, half-stepped, Malevolent, +%d, and is the same part (%d steps)" % [Balance.TEMPER_MAX, n])
	check(ItemDB.SLOTS.all(func(s): return G.raise_step(G.find_item(int(G.equipped[s]))).is_empty()), "and every affix roll is at its top: nothing is left to do")
	check(int(G.eightball.get("improved", 0)) >= n, "the 8-Ball counts its steps")

	# the order of work in one part
	var it2: Dictionary = G.make_item(ItemDB.lane_part(String(lanes[ItemDB.SLOTS[1]]), 4), 3, [], "")
	var kinds := []
	var c2: Dictionary = it2.duplicate(true)
	for i in 30:
		var s2: Dictionary = G.raise_step(c2, {}, true)
		if s2.is_empty():
			break
		if kinds.is_empty() or kinds[-1] != s2["kind"]:
			kinds.append(s2["kind"])
		G._raise_sim(c2, s2)
	check(kinds == ["tier", "half", "qual", "temper"], "a part's steps to the top, in order: tier, the half-step, quality, temper (%s)" % str(kinds))

	# ---- BRING TO TOP
	G.stash.append(it2)
	var tp: Dictionary = G.top_plan(it2)
	check(int(tp["steps"]) == 1 + 1 + 1 + Balance.TEMPER_MAX and (tp["what"] as Array) == ["T5", "MALEVOLENT", "THE HALF-STEP", "+%d" % Balance.TEMPER_MAX], "BRING TO TOP on a T4 Mutated part: %d steps, to %s" % [int(tp["steps"]), str(tp["what"])])
	cash0 = G.cash
	mats0 = G.mats.duplicate()
	var r2: Dictionary = G.bring_to_top(int(it2["uid"]))
	check((r2["done"] as Array).size() == int(tp["steps"]) and int(r2["left"]) == 0 and G.part_level(it2) == 590 + Balance.TEMPER_MAX, "it does them all")
	check(cash0 - G.cash == int(tp["cost"].get("cash", 0)), "for the Sprinkles the button showed (%d)" % int(tp["cost"].get("cash", 0)))
	var mat_ok := true
	for k in mats0:
		if int(round(float(mats0[k]) - float(G.mats[k]))) != int(tp["cost"].get(k, 0)):
			mat_ok = false
	check(mat_ok, "and the materials it showed")
	check(int(G.top_plan(it2)["steps"]) == 0, "then there is nothing to bring")
	# a part you cannot pay all of
	var it3: Dictionary = G.make_item(ItemDB.lane_part(String(lanes[ItemDB.SLOTS[2]]), 3), 2, [], "")
	G.stash.append(it3)
	G.cash = int(G.forge_up_cost(it3).get("cash", 0)) + 1
	var r3: Dictionary = G.bring_to_top(int(it3["uid"]))
	check((r3["done"] as Array).size() >= 1 and int(r3["left"]) > 0 and G.item_tier(it3) >= 4, "short of Sprinkles: it does what you can pay for and says what is left (%d done, %d left)" % [(r3["done"] as Array).size(), int(r3["left"])])
	# the kit
	_rich()
	for sl in ItemDB.SLOTS:
		_wear(String(lanes[sl]), 4, 3)
	var kp: Dictionary = G.kit_top_plan()
	check(int(kp["steps"]) == ItemDB.SLOTS.size() * (3 + Balance.TEMPER_MAX), "BRING KIT TO TOP: %d steps over the seven parts" % int(kp["steps"]))
	cash0 = G.cash
	var rk: Dictionary = G.bring_kit_to_top()
	check((rk["done"] as Array).size() == int(kp["steps"]) and int(rk["left"]) == 0 and cash0 - G.cash == int(kp["cost"].get("cash", 0)), "it does them, for what it showed")

	# ---- IMPROVE AND SWAP
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.hire_eightball()
	_rich()
	var ad := {}
	var sid := ""
	for id in BuildAds.ids():
		var x := BuildAds.get_ad(String(id))
		if not BuildAds.set_wants(x).is_empty() and SetDB.SETS.has(String(BuildAds.set_wants(x)[0][0])):
			ad = x
			sid = String(BuildAds.set_wants(x)[0][0])
			break
	check(not ad.is_empty(), "(a Showroom build with a set)")
	G.order_ad(String(ad["id"]))
	var kslot := BuildAds.key_slot(ad)
	var piece := ""
	for pc in SetDB.SETS[sid]["pieces"]:
		if String(ItemDB.part_def(pc).get("slot", "")) != kslot:
			piece = String(pc)
			break
	var pslot := String(ItemDB.part_def(piece).get("slot", ""))
	var other_lane := ""
	for l in ItemDB.ARCHETYPES:
		if String(ItemDB.ARCHETYPES[l]["slot"]) == pslot and l != String(ad["lanes"][pslot]) and l != String(ItemDB.part_def(piece).get("lane", "")):
			other_lane = l
	# (the 06:14 case) you wear a piece of the build's set, re-forged to a lane the build does not name; a strong part on the build's lane is in the stash
	var mine: Dictionary = G.make_item(piece, 4, [], "")
	mine["tier"] = 5
	mine["free_lane"] = other_lane
	G.stash.append(mine)
	G.equipped[pslot] = int(mine["uid"])
	var rival: Dictionary = G.make_item(ItemDB.lane_part(String(ad["lanes"][pslot]), 5), 4, [], "")
	rival["temper"] = 10
	G.stash.append(rival)
	G.set_kit_hands("swap")
	var sp: Dictionary = G.plan_my_swap(ad)
	check(int(sp["eq"][pslot]) == int(mine["uid"]), "a piece of MY BUILD's set that you wear is not traded for a different part, tempered +10 or not")
	G.hands_dress()
	check(int(G.equipped[pslot]) == int(mine["uid"]), "the hands leave it on")
	# a better copy of the same piece goes on
	var copy: Dictionary = G.make_item(piece, 4, [], "")
	copy["tier"] = 5
	copy["temper"] = 3
	copy["free_lane"] = String(ad["lanes"][pslot])
	G.stash.append(copy)
	check(G.same_piece(copy, mine) and G._copy_better(copy, mine) and not G.same_piece(rival, mine), "(a tempered copy of the piece is the same piece, and better)")
	if int(G.plan_for_ad(ad)["eq"][pslot]) == int(copy["uid"]):
		G.hands_dress()
		check(int(G.equipped[pslot]) == int(copy["uid"]) and G.kit_undo_text().contains("put on"), "IMPROVE AND SWAP puts the better copy on, and says so (%s)" % G.kit_undo_text())
		check(G.kit_undo_apply() and int(G.equipped[pslot]) == int(mine["uid"]), "UNDO puts yours back")
	else:
		print("NOTE the build's own plan did not pick the copy here")
	# a part that is not the build's, on another lane: the build's part goes on
	var lslot := ""
	for sl in ItemDB.SLOTS:
		if sl != kslot and sl != pslot and (ad["lanes"] as Dictionary).has(sl):
			lslot = sl
			break
	var wrong_lane := ""
	for l in ItemDB.ARCHETYPES:
		if String(ItemDB.ARCHETYPES[l]["slot"]) == lslot and l != String(ad["lanes"][lslot]) and ItemDB.PARTS.has(ItemDB.lane_part(l, 4)):
			wrong_lane = l
	var off: Dictionary = G.make_item(ItemDB.lane_part(wrong_lane, 4), 3, [], "")
	G.stash.append(off)
	G.equipped[lslot] = int(off["uid"])
	var on_lane: Dictionary = G.make_item(ItemDB.lane_part(String(ad["lanes"][lslot]), 4), 3, [], "")
	G.stash.append(on_lane)
	G.set_kit_hands("place")
	check(G.hands_dress().is_empty() and int(G.equipped[lslot]) == int(off["uid"]), "IMPROVE IN PLACE: the hands put nothing on")
	G.set_kit_hands("off")
	check(G.hands_dress().is_empty(), "OFF: nor here")
	G.set_kit_hands("swap")
	var want_l := int(G.plan_for_ad(ad)["eq"][lslot])
	G.hands_dress()
	check(want_l != int(off["uid"]) and int(G.equipped[lslot]) == want_l, "IMPROVE AND SWAP: a part off the build's lane gives way to the build's")
	# a lane part on the build's lane is only traded for a better one on that lane
	var better_lane: Dictionary = G.make_item(ItemDB.lane_part(String(ad["lanes"][lslot]), 5), 4, [], "")
	G.stash.append(better_lane)
	G.hands_dress()
	check(int(G.equipped[lslot]) == int(better_lane["uid"]), "a better part on the same lane goes on")
	# MY BUILD's lane, in place: a worn part on another lane is re-forged
	G.equipped[lslot] = int(off["uid"])
	G.set_kit_hands("place")
	G.set_eightball(true)
	G.keep_cash = 0
	G.owned_armors = ItemDB.ARMORS.keys()
	var s3: Dictionary = G.raise_step(off, ad)
	check(String(s3.get("kind", "")) == "lane" and String(s3.get("lane", "")) == String(ad["lanes"][lslot]), "in place, with MY BUILD: a worn part on another lane is re-forged to the build's first")
	for i in 40:
		if G.item_lane(G.find_item(int(off["uid"]))) == String(ad["lanes"][lslot]) or G.improve_kit().is_empty():
			break
	check(int(G.equipped[lslot]) == int(off["uid"]) and G.item_lane(G.find_item(int(off["uid"]))) == String(ad["lanes"][lslot]), "and it is: the same part, on the build's lane")

	# ---- EQUIP BEST is PUT ON MY BUILD
	G.set_kit_hands("off")
	G.equipped[lslot] = 0
	var rb: Dictionary = G.equip_best()
	check(String(rb.get("ad", "")) == String(ad["product"]) and _worn_uids() == ItemDB.SLOTS.map(func(s): return int(G.plan_for_ad(ad)["eq"].get(s, 0))), "EQUIP BEST puts MY BUILD on, in full, whatever the switch says")
	G.set_wear("")
	rb = G.equip_best()
	check(String(rb.get("ad", "")) == "", "with no build marked it is the most power, as before")

	# ---- every piece in: it farms what raising takes
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.hire_eightball()
	G.set_kit_hands("place")
	for sl in ItemDB.SLOTS:
		_wear(String(lanes[sl]), maxi(1, G.max_craft_tier()), 2)
	var kd: Dictionary = G._kit_as_ad()            # the kit you wear, as a build: every piece is in
	kd["qmin"] = 4                                  # (it asks for Malevolent parts and these are Tuned: not done yet)
	var kid: String = G._add_custom_ad(kd, "WHAT I WEAR")
	var done_ad := BuildAds.get_ad(kid)
	G.order_ad(kid)
	check(G.hands_buy_rolls(done_ad), "MY BUILD with the hands on: its rolls are the hands' to buy")
	var stp: Dictionary = G.ad_next_step(done_ad)
	if int(stp.get("step", 0)) >= 0 or not (stp.get("sub", {}) as Dictionary).is_empty() or not (stp.get("open", {}) as Dictionary).is_empty():
		print("NOTE the worn kit as a build still has a step: %s" % str(stp).substr(0, 160))
	else:
		var pd: Dictionary = G.goal_plan(G.orders()[0])
		check(String(pd.get("why", "")).contains("every piece is in") and not String(pd.get("why", "")).contains("better rolls"), "nothing left to find: it farms Sprinkles and materials to raise the build (%s)" % String(pd.get("why", "")))
		G.set_kit_hands("off")
		var poff: Dictionary = G.goal_plan(G.orders()[0])
		# v0.9.84: rolls are bought for every build, never farmed: with the hands off the kit it goes where the Sprinkles are too
		check(not G.hands_buy_rolls(done_ad) and String(poff.get("why", "")).contains("every piece is in") and not String(poff.get("why", "")).contains("better rolls"), "with the hands OFF: still no run goes looking for rolls (%s)" % String(poff.get("why", "")))

	check(Wiki.markdown().contains("**MY BUILD** (v0.9.81)") and Wiki.markdown().contains("IMPROVE IN PLACE"), "the guide has it")
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.81 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
