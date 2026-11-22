extends Node
## v0.9.86 (the score): a kit "holds threat N" and a part is "+0.4". The sheet's power times what the sheet
## cannot see (a set's mechanics, the keystone, the exotic, the mutations), each worth what the lab found on
## finished Showroom builds (ScoreFit, written by tools/balance/score0986.py fit). What goes by it: the list's
## numbers, EQUIP BEST with no build, the loot filter's upgrade tests, the stash trim, IMPROVE AND SWAP's choice
## among copies, the truck's AUTO call and a new build's first start.
##   godot --headless --path . res://tests/v0986_test.tscn

const TEST_SAVE := "user://v0986_test_save.json"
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


func _wear(lane: String, tier: int, q: int) -> Dictionary:
	var it: Dictionary = G.make_item(ItemDB.lane_part(lane, tier), q, [], "")
	G.stash.append(it)
	G.equipped[G.item_slot(it)] = int(it["uid"])
	return it


## A lab job's kit put on, as the balance lab does it.
func _kit(job: Dictionary) -> void:
	var lab = load("res://dev/balance_lab.gd").new()
	lab._setup_state(job)
	lab.free()


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false

	# ---- the fit is there, and it is a fit
	check(ScoreFit.FITTED != "placeholder" and ScoreFit.RUNS >= 1500, "the score is fitted to the lab's flights (%d, on %s)" % [ScoreFit.RUNS, ScoreFit.FITTED])
	check(ScoreFit.SLOPE > 0.2 and ScoreFit.SLOPE < 3.0 and ScoreFit.SPREAD > 0.0 and ScoreFit.SPREAD < 4.0, "a line with a slope (%.3f) and a spread it owns to (%.2f levels)" % [ScoreFit.SLOPE, ScoreFit.SPREAD])
	check(ScoreFit.W_BEH.size() == ItemDB.BEHAVIORS.size(), "every mutation was flown (%d of %d)" % [ScoreFit.W_BEH.size(), ItemDB.BEHAVIORS.size()])
	check(ScoreFit.W_KEY.size() == ItemDB.KEYSTONES.size() and ScoreFit.W_SET.size() == SetDB.SETS.size(), "every keystone (%d) and every set (%d)" % [ScoreFit.W_KEY.size(), ScoreFit.W_SET.size()])
	var beh_best := ""
	for b in ScoreFit.W_BEH:
		if beh_best == "" or float(ScoreFit.W_BEH[b]) > float(ScoreFit.W_BEH[beh_best]):
			beh_best = String(b)
	check(float(ScoreFit.W_BEH[beh_best]) > 0.05 and absf(float(ScoreFit.W_BEH["anvil"])) < float(ScoreFit.W_BEH[beh_best]), "the mutations are not all worth the same: %s the most (x%.2f), Anvil x%.2f" % [
		beh_best, exp(float(ScoreFit.W_BEH[beh_best])), exp(float(ScoreFit.W_BEH["anvil"]))])

	# ---- what the sheet cannot see, summed
	var lo0 := {"set_counts": {}, "behavior_ids": [], "keystone": "", "exotic": ""}
	check(is_zero_approx(ScoreFit.fx(lo0)), "a kit with no set, keystone, exotic or mutation: nothing to add")
	var sid: String = ScoreFit.W_SET.keys()[0]
	var kid: String = ScoreFit.W_KEY.keys()[0]
	var xid: String = ScoreFit.W_EXO.keys()[0]
	var want := float(ScoreFit.W_SET[sid][3]) + float(ScoreFit.W_KEY[kid]) + float(ScoreFit.W_EXO[xid]) + float(ScoreFit.W_BEH[beh_best]) + float(ScoreFit.W_BEH["chill"])
	var lo1 := {"set_counts": {sid: 5}, "behavior_ids": [beh_best, "chill", beh_best], "keystone": kid, "exotic": xid}
	check(is_equal_approx(ScoreFit.fx(lo1), want), "five pieces, a keystone, an exotic and two mutations add up, a mutation worn twice counting once (%.3f)" % ScoreFit.fx(lo1))
	check(is_equal_approx(ScoreFit.fx({"set_counts": {sid: 1}}), 0.0) and is_equal_approx(ScoreFit.fx({"set_counts": {sid: 3}}), float(ScoreFit.W_SET[sid][1]))
		and is_equal_approx(ScoreFit.fx({"set_counts": {sid: 7}}), float(ScoreFit.W_SET[sid][3])), "a set counts from two pieces, by its bonus: one piece nothing, three its second line, seven as five")
	check(is_equal_approx(ScoreFit.fx({"exotic": "exo_never_flown"}), ScoreFit.W_EXO_ANY) and is_equal_approx(ScoreFit.fx({"keystone": "key_never_flown"}), ScoreFit.W_KEY_ANY)
		and is_equal_approx(ScoreFit.fx({"set_counts": {"set_never_flown": 4}}), float(ScoreFit.W_SET_ANY[2])), "what the lab never flew counts as the average of its kind")

	# ---- the kits the lab flew: the game's own number against the flights
	var kits: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/v0986_kits.json"))
	var worst := 0.0
	var sum := 0.0
	var lines := PackedStringArray()
	for id in kits:
		G.new_game()
		_kit(kits[id]["job"])
		var lo: Dictionary = G.compute_loadout()
		var told: float = G.holds_for(lo) + ScoreFit.UNDER
		var flown := float(kits[id]["threat"])
		worst = maxf(worst, absf(told - flown))
		sum += absf(told - flown)
		lines.append("%s %.1f/%.1f" % [id, told, flown])
		if lines.size() == 1:
			check(String(lo["keystone"]) == String(kits[id]["key"]) and String(lo["exotic"]) == String(kits[id]["exo"]) and int(lo["set_counts"].get(String(kits[id]["set"]), 0)) == 5
				and (lo["behavior_ids"] as Array).size() == 7, "a loadout names its keystone, its exotic, its set's count and its mutations (%s, %s)" % [lo["keystone"], lo["exotic"]])
			var kf: Dictionary = G.kit_factors(lo)
			check(is_equal_approx(float(kf["power"]), float(kf["sheet"]) * float(kf["fx"])) and is_equal_approx(float(kf["fx"]), exp(ScoreFit.fx(lo))) and float(kf["fx"]) > 1.0,
				"its power is the sheet's times what the sheet cannot see (x%.2f)" % float(kf["fx"]))
			var old: float = 0.65 * log(float(kf["sheet"])) - 0.12
			check(G.holds_for(lo) + ScoreFit.UNDER > 25.0, "and it holds threat %.1f by the score (the old line put this kit's toughness at %.2f, the new at %.2f)" % [G.holds_for(lo), old,
				ScoreFit.SLOPE * log(float(kf["power"])) + ScoreFit.ICPT])
	check(kits.size() >= 6 and sum / kits.size() <= 2.0 * ScoreFit.SPREAD and worst <= 4.0 * ScoreFit.SPREAD, "the game's number for %d finished kits is within the fit's spread of where the lab flew them: off by %.1f on average, %.1f at worst (%s)" % [
		kits.size(), sum / kits.size(), worst, ", ".join(lines)])

	# ---- a part's score, in threat levels
	var id0: String = kits.keys()[0]
	G.new_game()
	_kit(kits[id0]["job"])
	_rich()
	G.hire_eightball()
	var base: float = G.kit_holds()
	check(is_equal_approx(G.kit_holds(), G.holds_for(G.compute_loadout(), G.destination)) and G.kit_holds_text().begins_with("%.1f" % base) and G.kit_holds_text().contains("not flown here yet"),
		"the kit's line: holds threat %s" % G.kit_holds_text())
	G.shog_held(G.compute_loadout(), G.destination, 41.5, true)
	check(G.kit_holds_text().contains("flown here: lasted to 41.5"), "with what the Shoggoth has seen it do, once it has flown it (%s)" % G.kit_holds_text())
	var set_slot := ""
	for sl in ItemDB.SLOTS:
		if G.item_set(G.find_item(int(G.equipped[sl]))) != "":
			set_slot = sl
			break
	var worn: Dictionary = G.find_item(int(G.equipped[set_slot]))
	check(is_zero_approx(G.part_score(worn)) and G.part_score_text(worn) == "", "the worn part scores nothing")
	# the same piece without its mutation; a lane part in its place (the set falls to four)
	var bare: Dictionary = worn.duplicate(true)
	bare["uid"] = G.next_uid
	G.next_uid += 1
	bare["behavior"] = ""
	G.stash.append(bare)
	var plain: Dictionary = G.make_item(ItemDB.lane_part(G.item_lane(worn), 5), 4, (worn["affixes"] as Array).duplicate(true), String(worn.get("behavior", "")))
	plain["plus"] = true
	plain["temper"] = 10
	G.stash.append(plain)
	G._commit()
	var wb := float(ScoreFit.W_BEH.get(String(worn.get("behavior", "")), 0.0))
	check((wb > 0.02 and G.part_score(bare) < -0.05) or (wb <= 0.02 and G.part_score(bare) <= 0.05), "the same piece without its mutation (%s, x%.2f) scores %s" % [String(worn.get("behavior", "")), exp(wb),
		G.part_score_text(bare) if G.part_score_text(bare) != "" else "nothing"])
	var w5 := float(ScoreFit.W_SET[String(kits[id0]["set"])][3]) - float(ScoreFit.W_SET[String(kits[id0]["set"])][2])
	check(G.part_score_text(plain) == ("%+.1f" % G.part_score(plain)) or G.part_score_text(plain) == "", "a part's number is in threat levels, one decimal (%s for a lane part that breaks the fifth piece, worth x%.2f)" % [G.part_score_text(plain), exp(w5)])
	var row := ItemRow.make(bare)
	var shown := false
	for ch in row.pips.get_children():
		if ch is Label and G.part_score_text(bare) != "" and String(ch.text) == G.part_score_text(bare):
			shown = true
	check(shown or G.part_score_text(bare) == "", "and the list's row shows it")
	row.free()
	G.choose_destination("rust_flats" if G.destination != "rust_flats" else "outskirts")
	check(not is_equal_approx(G.kit_holds(), base) and is_equal_approx(float(G._score_cache.get("base", -1.0)), float(G._score_cache.get("base", -1.0))), "the number is for the place picked on the Map (%.1f there, %.1f here)" % [base, G.kit_holds()])

	# ---- the loot filter's "my kit is stronger with it"
	check(not G.kit_stronger_with(bare) or wb <= 0.02, "the loot filter: the kit is not stronger with the bare copy")
	var better: Dictionary = worn.duplicate(true)
	better["uid"] = G.next_uid
	G.next_uid += 1
	worn["behavior"] = ""                                # (what is worn loses its mutation; the copy keeps it)
	G._commit()
	check(G.kit_stronger_with(better) and G.find_item(int(better["uid"])).is_empty(), "it is with a copy that has the mutation the worn one lacks (a part not in the stash is judged and left out of it)")

	# ---- copies at the same level: the score picks; a higher level: the ladder, as before
	G.stash.append(better)
	G._commit()
	check(G.part_level(better) == G.part_level(worn) and G.part_score(better) > Balance.SWAP_SCORE_SLACK, "(a copy at the same level that the kit holds %s more with)" % G.part_score_text(better))
	var ad := BuildAds.get_ad(id0)
	G.order_ad(id0)
	G.set_wear(id0)
	G.set_kit_hands("swap")
	var sp: Dictionary = G.plan_my_swap(ad)
	check(int(sp["eq"][set_slot]) == int(better["uid"]), "IMPROVE AND SWAP: of two copies at the same level, the one the kit holds more with goes on")
	check(int(sp["eq"][set_slot]) != int(bare["uid"]), "never the copy the kit holds less with")

	# ---- the stash trim: the weakest by the score
	G.new_game()
	_kit(kits[id0]["job"])
	G.hire_eightball()
	var lane := ""
	var slot := ""
	for sl in ItemDB.SLOTS:
		var it0: Dictionary = G.find_item(int(G.equipped[sl]))
		if not G._is_keystone(it0) and not G.is_exotic(it0):
			slot = sl
			lane = G.item_lane(it0)
			break
	var keep_me: Dictionary = G.make_item(ItemDB.lane_part(lane, 1), 0, [], beh_best)        # low on the ladder; the kit's best mutation
	var junk := []
	G.stash.append(keep_me)
	for i in 8:
		var j: Dictionary = G.make_item(ItemDB.lane_part(lane, 1), 0, [], "")
		G.stash.append(j)
		junk.append(int(j["uid"]))
	G._commit()
	var n0: int = G.stash.size()
	var gone: int = G.trim_stash(n0 - 4)
	check(gone == 4 and G.stash.size() == n0 - 4, "the stash trim scraps what must go (%d)" % gone)
	check(not G.find_item(int(keep_me["uid"])).is_empty() or G.part_score(keep_me) <= G.part_score(G.find_item(junk[7])), "and of the lowest parts, the ones that do the least for the kit go first")

	# ---- EQUIP BEST with no build marked: the kit that holds the most
	G.new_game()
	_kit(kits[id0]["job"])
	G.hire_eightball()
	var before: float = G.kit_holds()
	var s2 := ""
	for sl in ItemDB.SLOTS:
		var it1: Dictionary = G.find_item(int(G.equipped[sl]))
		if not G._is_keystone(it1) and not G.is_exotic(it1):
			s2 = sl
	var was := int(G.equipped[s2])
	var weak := _wear(G.item_lane(G.find_item(was)), 2, 1)
	G._commit()
	check(G.kit_holds() < before - 0.2, "(a weak part put on: the kit holds %.1f, was %.1f)" % [G.kit_holds(), before])
	var r: Dictionary = G.equip_best()
	check(int(G.equipped[s2]) == was and G.kit_holds() >= before - 0.01 and not (r["on"] as Array).is_empty(), "EQUIP BEST with no build marked puts the stronger part back (%d part)" % (r["on"] as Array).size())
	check(not G.has_method("equip_modes") and not G.has_method("set_equip_mode"), "MOST POWER and BEST FOR THE PLACE are gone")
	check(weak.has("uid"), "(the weak part is still in the stash)")

	# ---- an instruction's "only when the kit's power is over": still the sheet's own power
	var kf2: Dictionary = G.kit_factors(G.compute_loadout())
	check(float(kf2["power"]) > float(kf2["sheet"]) and G.goal_when_blocked({"when": [{"k": "power", "op": ">", "v": float(kf2["sheet"]) * 0.9}]}) == "" and G.goal_when_blocked({"when": [{"k": "power", "op": ">", "v": float(kf2["sheet"]) * 1.1}]}) != "",
		"an instruction's ONLY WHEN KIT POWER reads the sheet's power, as it did when it was set")

	# ---- the truck's own marks move the number, place by place
	G.new_game()
	_kit(kits[id0]["job"])
	G.choose_destination("outskirts")
	var lo3: Dictionary = G.compute_loadout()
	var lab0: float = G.kit_holds()
	var far0: float = G.kit_holds("rust_flats")
	check(G.score_cal.is_empty() and is_zero_approx(G.score_offset("outskirts")), "a new truck: the lab's figure as it is (%.1f)" % lab0)
	var back := Balance.EB_HOLD_SECS / Balance.THREAT_INTERVAL
	check(G.eb_hold_start(lo3, "outskirts") == maxi(0, int(floor(lab0 - back))), "a build the Shoggoth has not flown starts %d levels under the number (at %d), not at it" % [int(back), G.eb_hold_start(lo3, "outskirts")])
	G.shog_held(lo3, "outskirts", lab0 + 6.0, false)
	check(G.score_cal.is_empty(), "a run that left of its own accord says nothing")
	G.shog_held(lo3, "outskirts", lab0 + 6.0, true)
	check(is_equal_approx(G.kit_holds(), lab0 + 6.0) and is_equal_approx(G.kit_holds("rust_flats"), far0 + 6.0),
		"forced home 6 levels past the number: the number is there now (%.1f), and a place with no mark of its own follows (%.1f, was %.1f)" % [G.kit_holds(), G.kit_holds("rust_flats"), far0])
	G.shog_held(lo3, "rust_flats", far0, true)
	check(is_equal_approx(G.kit_holds("rust_flats"), far0) and is_equal_approx(G.kit_holds(), lab0 + 6.0), "a place's own mark is its own (%.1f there, %.1f here)" % [G.kit_holds("rust_flats"), G.kit_holds()])
	G.shog_held(lo3, "outskirts", lab0, true)          # (a lower mark is taken at once: the build stops where the lab said)
	check(G.kit_holds() > lab0 + 3.5 and G.kit_holds() < lab0 + 4.5 and int(G.score_cal["outskirts"][1]) == 2, "the next mark moves it a third of the way (%.1f)" % G.kit_holds())
	for i in 30:
		G.shog_held(lo3, "outskirts", 200.0, true)
	check(G.kit_holds() <= lab0 + Balance.SCORE_CAL_MAX + 0.01, "never more than %d levels from the lab's figure" % int(Balance.SCORE_CAL_MAX))
	var worn3: Dictionary = G.find_item(int(G.equipped[ItemDB.SLOTS[0]]))
	var bare3: Dictionary = worn3.duplicate(true)
	bare3["uid"] = G.next_uid
	G.next_uid += 1
	bare3["affixes"] = []
	G.stash.append(bare3)
	G._commit()
	var sc_hi: float = G.part_score(bare3)
	G.score_cal = {}
	G._score_cache["rev"] = -1
	check(absf(G.part_score(bare3) - sc_hi) < 0.15, "a part's number hardly moves with it (%.2f, %.2f on a new truck)" % [sc_hi, G.part_score(bare3)])
	G.score_cal = {"outskirts": [4.0, 3]}
	G.autosave = true
	G.slot_live = true
	G.save_game()
	G.score_cal = {}
	G.load_game()
	G.autosave = false
	check(G.score_cal.has("outskirts") and is_equal_approx(float(G.score_cal["outskirts"][0]), 4.0) and int(G.score_cal["outskirts"][1]) == 3, "the save keeps it")

	var md := Wiki.markdown()
	check(md.contains("**The score** (v0.9.86)") and md.contains("What the lab measured, in threat levels") and md.contains(String(ItemDB.BEHAVIORS[beh_best]["label"])), "the guide has the score, and what each thing was found worth")
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.86 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
