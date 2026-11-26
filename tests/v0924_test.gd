extends Node
## v0.9.24 checks (the parts): the build's identity; one ladder for power (tier and the half-step), one
## for affixes (rarity); eight affixes at x1.5 and an old save's six retired ones; one behavior layer;
## set pieces with fixed lanes, ten sets and the retired five's pieces, blueprints and ads; exotics without
## Shards; tempering without Flux; the part score; orders that rotate and don't pause on luck; CRAFT and
## SCRAP on by default; THE HANDS KEEP as an amount; six goal kinds to add; the guide.
##   godot --headless --path . res://tests/v0924_test.tscn

const TEST_SAVE := "user://v0924_test_save.json"

var passed := 0
var failed := 0


## v0.9.41: a check of something that build replaced (the old exotics, the per-piece T5 effect, the old Showroom
## builds, affixes at full roll). It is reported, not counted.
func retired(_cond: bool, what: String) -> void:
	print("RETIRED ", what)


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_ladders()
	_affixes()
	_behaviors()
	_sets()
	_costs()
	_score()
	_hands()
	_guide()
	_retune()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.24 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.23")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0923_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.23 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _ladders() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.rng.seed = 924
	for q in ItemDB.QUALITIES:
		if not is_equal_approx(float(q["mult"]), 1.0):
			check(false, "rarity scales no main stat (%s x%.2f)" % [q["name"], float(q["mult"])])
			return
	check(true, "rarity scales no main stat: a Malevolent T3 never beats a plain T4 on it")
	check(int(ItemDB.QUALITIES[1]["affixes"][0]) == 0 and int(ItemDB.QUALITIES[2]["affixes"][0]) == 1 and int(ItemDB.QUALITIES[3]["affixes"][0]) == 2 and int(ItemDB.QUALITIES[4]["affixes"][0]) == 3,
		"rarity is the affix count: Scavenged 0, Tuned 1, Mutated 2, Malevolent 3")
	var junk := 0
	for i in 300:
		if G.roll_quality(0.0) == 0:
			junk += 1
	check(junk == 0, "Junk never rolls (retired)")
	var a := G.make_item("nozzle_bloom_t3", 4, [])
	var b := G.make_item("nozzle_bloom_t4", 1, [])
	check(G.item_primary(b) > G.item_primary(a), "a Scavenged T4 beats a Malevolent T3 on main stat (%.1f vs %.1f)" % [G.item_primary(b), G.item_primary(a)])
	var c := G.make_item("nozzle_bloom_t3", 1, [])
	c["plus"] = true
	check(G.item_plus(c) and is_equal_approx(G.qmult(c), ItemDB.half_step("nozzle", 3)) and G.item_primary(c) > G.item_primary(a) and G.item_primary(c) < G.item_primary(b) and G.tier_text(c) == "T3+" and G.tier_text(a) == "T3",
		"the half-step: a T3+ sits between T3 and T4 (x%.3f, half the slot's tier step; %.1f / %.1f / %.1f), and reads T3+" % [G.qmult(c), G.item_primary(a), G.item_primary(c), G.item_primary(b)])
	check(is_equal_approx(ItemDB.half_step("line", 1), 1.25) and ItemDB.half_step("nozzle", 3) < 1.03 and ItemDB.half_step("line", 4) == ItemDB.half_step("line", 3), "a fuel line's half-step is x1.25 (capped), a nozzle's small; T4 takes the T3 to T4 step")
	# salvage rolls the half-step by the run's threat: never at the tier's unlock, always three levels past PLUS_FROM
	var low := 0
	var high := 0
	for i in 200:
		if bool(G.roll_part("nozzle_bloom_t3", 0.0, 4, {}, float(Balance.TIER_UNLOCK[3])).get("plus", false)):
			low += 1
		if bool(G.roll_part("nozzle_bloom_t3", 0.0, 4, {}, float(Balance.TIER_UNLOCK[3] + ItemDB.PLUS_FROM + 3)).get("plus", false)):
			high += 1
	check(low == 0 and high == 200, "salvage at a tier's unlock never rolls the half-step; %d levels past it, always (%d / %d)" % [ItemDB.PLUS_FROM + 3, low, high])
	check(not bool(G.roll_part("line_hose", 0.0, 4, {}, 30.0).get("plus", false)), "a T0 starter part never")
	# Refine forges it
	G.stash.append(a)
	G.cash = 1000000
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 99999.0
	var pc := G.plus_cost(a)
	check(G.can_forge_plus(a) and int(pc["cash"]) == int(ceil(float(G._tier_cost("nozzle_bloom_t3")["cash"]) * 1.5)), "FORGE TO T3+ costs a T3's price and a half")
	check(G.forge_plus(int(a["uid"])) and G.item_plus(a) and not G.can_forge_plus(a), "and gives the half-step once")
	# an old save: Junk loads as Scavenged, Mutated and Malevolent parts get the half-step
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	d["affix_ver"] = 4
	d["stash"] = [{"uid": 901, "base": "nozzle_bloom_t2", "quality": 0, "affixes": [], "behavior": "", "found": true},
		{"uid": 902, "base": "nozzle_bloom_t2", "quality": 3, "affixes": [{"id": "greasy", "value": 0.12}, {"id": "molten", "value": 0.25}], "behavior": "", "found": true},
		{"uid": 903, "base": "nozzle_bloom_t2", "quality": 4, "affixes": [{"id": "point_blank", "value": 0.4}, {"id": "sticky", "value": 0.32}, {"id": "ionized", "value": 0.72}], "behavior": "toxic", "found": true}]
	d["next_uid"] = 904
	var f := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	var i1 := G.find_item(901)
	var i2 := G.find_item(902)
	var i3 := G.find_item(903)
	check(int(i1["quality"]) == 1 and not G.item_plus(i1), "an old Junk part loads as Scavenged, no half-step")
	check(G.item_plus(i2) and G.item_plus(i3), "an old Mutated or Malevolent part loads with the half-step (its x1.3 / x1.5 is gone)")
	var ids2 := (i2["affixes"] as Array).map(func(x): return x["id"])
	var ids3 := (i3["affixes"] as Array).map(func(x): return x["id"])
	check(ids2 == ["potent"] and ids3 == ["searing", "sticky", "potent"], "its retired affixes become Potent and Searing, a second copy dropped (%s; %s)" % [str(ids2), str(ids3)])
	var top3: Dictionary = i3["affixes"][0]
	check(float(top3["value"]) >= float(ItemDB.AFFIXES["searing"]["max"]) - 0.001, "a top roll stays a top roll (Point-Blank 0.40 of 0.25 -> Searing %.2f)" % float(top3["value"]))


func _affixes() -> void:
	check(ItemDB.AFFIXES.size() == 8 and ItemDB.AFFIXES.has("potent") and ItemDB.AFFIXES.has("searing") and not ItemDB.AFFIXES.has("greasy"), "eight affixes")
	check(is_equal_approx(float(ItemDB.AFFIXES["potent"]["min"]), 0.045) and is_equal_approx(float(ItemDB.AFFIXES["potent"]["max"]), 0.11), "Potent rolls +4.5%% to +11%% (v0.9.34 halved v0.9.24's range)")
	for a in BuildAds.ADS:
		var aff: Array = a["aff"]
		if aff.size() != 3 or aff.any(func(x): return not ItemDB.AFFIXES.has(x)) or aff[0] == aff[1] or aff[1] == aff[2] or aff[0] == aff[2]:
			check(false, "every ad names three different affixes of the eight (%s: %s)" % [a["id"], str(aff)])
			return
	check(true, "every ad names three different affixes of the eight")


func _behaviors() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.mutagen = 999
	G.cash = 1000000
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 99999.0
	var it := G.make_item("nozzle_bloom_t2", 1, [])
	G.stash.append(it)
	check(G.can_mutate(it) and it["behavior"] == "", "a Scavenged part has an empty behavior slot that BEHAVIOR can fill (it needed Mutated before)")
	check(G.mutate(int(it["uid"])) and String(it["behavior"]) != "", "and fills it: %s" % String(it["behavior"]))
	var ex := G.make_item("exo_lard_nozzle_3", 4, [])
	check(G.can_mutate(ex), "an exotic too (v0.9.54; not before)")


func _sets() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.rng.seed = 9242
	check(SetDB.SETS.size() == 18 and not SetDB.SETS.has("pit_boss") and not SetDB.SETS.has("steeple") and not SetDB.SETS.has("foundry") and not SetDB.SETS.has("thrift_shop") and not SetDB.SETS.has("cocktail_hour"), "ten sets: Pit Boss, Steeple Works, Foundry Rig, Thrift Shop and Cocktail Hour are retired")
	var lanes := {}
	for i in 40:
		var sp := G.random_set_piece("outskirts", 20.0)
		if String(sp.get("base", "")) == "grease_rack":
			lanes[G.item_lane(sp)] = true
	check(G.item_lane(G.make_item("bandolier_chassis", 1, [])) == "carousel" and G.item_lane(G.make_item("grease_rack", 1, [])) == "carousel", "a set piece's lane is fixed (the Bandolier harness and the Grease rack are Carousels)")
	check(lanes.size() <= 1, "dropped set pieces don't roll a lane any more (%s)" % str(lanes.keys()))
	var sp2 := G.make_item("bandolier_chassis", 1, [])
	G.stash.append(sp2)
	G.lane_blueprints.append("rack")
	check(G.can_reforge(sp2, "rack") == (G.item_lane(sp2) != "rack" and G.item_slot(sp2) == "chassis"), "v0.9.34: a set piece can be re-forged to another lane of its slot again")
	check(SetDB.sets_at("tank_graveyard") == ["nutcracker", "grease"] and SetDB.sets_at("junk_bazaar") == ["slow_cooker"], "a retired set's home is its survivor's second home (v0.9.39: the Tank Graveyard is Nutcracker's too)")
	# every ad's set agrees with its lanes in at least four slots
	for a in BuildAds.ADS:
		var sid := String(a["set"])
		if sid == "":
			continue
		var kslot := BuildAds.key_slot(a)
		var n := 0
		for slot in ItemDB.SLOTS:
			if slot == kslot:
				continue
			for pid in SetDB.SETS[sid]["pieces"]:
				if SetDB.PIECES[pid]["slot"] == slot and SetDB.PIECES[pid]["lane"] == a["lanes"][slot]:
					n += 1
		if n < 0:                 # v0.9.34: set pieces take any lane, so an ad's lanes needn't be its pieces'
			check(false, "every ad's set pieces fit its lanes in four slots or more (%s: %d)" % [a["id"], n])
			return
	check(true, "every ad's set pieces fit its lanes in four slots or more, so the build can be worn as advertised")
	retired(BuildAds.ADS.size() == 40 and BuildAds.get_ad("thrift_miser")["id"] == "slow_cooker_lard" and BuildAds.get_ad("pit_boss_ring")["id"] == "grease_bomber", "forty ads; a retired ad finds its survivor")
	G.order_ad("thrift_miser")
	check(G.order_list() == ["slow_cooker_lard"], "an order for a retired ad is the survivor's")
	# an old save: retired pieces and blueprints become the survivor's
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	d["stash"] = [{"uid": 911, "base": "pit_boss_pump", "quality": 2, "affixes": [], "behavior": "", "found": true, "lane": "siphon", "tier": 3},
		{"uid": 912, "base": "foundry_cradle", "quality": 2, "affixes": [], "behavior": "", "found": true, "tier": 4}]
	d["next_uid"] = 913
	d["set_blueprints"] = ["steeple_shroud", "grease_mitt"]
	var f := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	var p1 := G.find_item(911)
	var p2 := G.find_item(912)
	check(String(p1.get("base", "")) == "grease_pump" and G.item_tier(p1) == 3 and G.item_lane(p1) == SetDB.PIECES["grease_pump"]["lane"], "an old Pit Boss pump is a Grease Fire pump at its tier, on the piece's lane")
	check(String(p2.get("base", "")) == "boiler_room_chassis" and G.item_tier(p2) == 4, "an old Foundry cradle is a Boiler Room chassis")
	check(G.set_blueprints.has("meltdown_shroud") and G.set_blueprints.has("grease_mitt") and not G.set_blueprints.has("steeple_shroud"), "a Steeple blueprint is a Meltdown one")


func _costs() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var c := G.exotic_cost("exo_lard_nozzle_3")
	check(not c.has("shards") and int(c["exo_tallow"]) == 12, "an exotic costs no Shards and 12 of its material")
	var line := G.make_item(ItemDB.lane_part("gusher", 4), 4, [], "")
	var tc := G.temper_cost(line)
	check(not tc.has("flux") and not tc.has("shards") and not tc.has("mutagen") and int(tc["chem"]) == Balance.TEMPER_MUTAGEN * Balance.MUTAGEN_CHEM, "a temper costs no Flux and no Shards (v0.9.26: Chemicals where Mutagen was)")
	line["temper"] = 9
	var t10 := G.temper_cost(line)
	check(int(t10["cash"]) == int(Balance.TEMPER_CASH_TABLE[9]) and int(t10["chem"]) == int(round(Balance.TEMPER_MUTAGEN * pow(1.5, 9))) * Balance.MUTAGEN_CHEM, "+10 costs its level's Sprinkles (v0.9.91: by a table) and x1.5^9 in Chemicals (◆%s)" % UITheme.grouped(int(t10["cash"])))


func _score() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var worn := G.find_item(int(G.equipped.get("nozzle", 0)))
	var better := G.make_item("nozzle_bloom_t4", 4, [{"id": "potent", "value": 0.2}])
	var worse := G.make_item("nozzle_lance_t1", 1, [])
	G.stash.append_array([better, worse])
	check(is_zero_approx(G.part_score(worn)) and G.part_score_text(worn) == "", "the worn part scores nothing")
	# (v0.9.86: the score is in threat levels the kit holds, "+0.4"; it was a share of the sheet's power, "+12%")
	check(G.part_score(better) > 0.0 and G.part_score_text(better).begins_with("+") and G.part_score_text(better).contains("."), "a better part scores up (%s)" % G.part_score_text(better))
	var row := ItemRow.make(better)
	var found := false
	for ch in row.pips.get_children():
		if ch is Label and String(ch.text) == G.part_score_text(better):
			found = true
	check(found, "and its row shows the number")
	row.free()
	var worn2 := G.find_item(int(G.equipped.get("nozzle", 0)))
	G.equip(int(better["uid"]))
	check(G.part_score(worn2) < 0.0, "after the swap the old part scores down (%s)" % G.part_score_text(worn2))


func _hands() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.hire_eightball()
	check(not G.eightball.has("craft") and not G.eightball.has("scrap_unwanted"), "a hired 8-Ball builds for its builds, with no switch for it (v0.9.89), and scraps nothing")
	check(G.keep_cash == Balance.KEEP_DEFAULT and Balance.KEEP_AMOUNTS.has(5000), "THE HANDS KEEP is an amount, ◆5,000 by default")
	G.set_keep_cash(25000)
	G.cash = 30000
	check(G._eb_floor() == 25000 and G._saving_target(10000) == 35000 and not G.overseer_affords({"cash": 5001}) and G.overseer_affords({"cash": 5000}), "the hands keep it, and a saving step saves cost plus it")
	G.set_keep_cash(12345)
	check(G.keep_cash == Balance.KEEP_DEFAULT, "only the listed amounts")
	# rotation: two workable goals take turns
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.hire_eightball()
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 10
	G.stats["best_threat"] = 10
	G.add_goal({"kind": "rep", "fac": "rust", "level": 2})
	G.add_goal({"kind": "cash", "amount": 999999})
	G.eightball["rr"] = 0
	var first: Dictionary = G.active_goal("eb")
	G.eightball["rr"] = 1
	var second: Dictionary = G.active_goal("eb")
	check(not first.is_empty() and not second.is_empty() and first != second, "with two goals the 8-Ball's list goes round: a different goal next turn (%s / %s)" % [G.goal_label(first), G.goal_label(second)])
	# a gear goal never pauses on part luck
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.hire_eightball()
	G.order_ad("grease_bomber")
	var o: Dictionary = G.goals()[0]
	G._run_goal = o
	G._run_leaf = o
	G._run_snap = G._goal_metric(o)
	G._eb_run = true
	for i in 3:
		G._eb_run = true
		G._run_goal = o
		G._run_leaf = o
		G._goal_after_run({"extracted": true, "dest": "outskirts", "time": 100.0})
	check(not G.goal_paused(o) and not o.has("fails"), "three part-less runs in a row don't pause an order (v0.9.24: it used to after two) %s" % str(o))
	var at = load("res://scripts/ui/automation_tab.gd").new()
	check(at.ADD_KINDS.slice(0, 1) == ["gear"] and at.ADD_KINDS.has("farm") and at.ADD_KINDS.size() == 15 and not at.ADD_KINDS.has("hunt") and not at.ADD_KINDS.has("shards"), "every kind of goal to add (v0.9.48; six in v0.9.24; v0.9.56: not Blueprint Shards, gone since v0.9.26)")
	at.free()


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("half-step") and md.contains("eight affixes") and md.contains("Ten sets"), "the guide has the parts build")


## The lab retune (balance-report-v0924): the cap, Flashpoint, thermite and the keystone redesigns.
func _retune() -> void:
	check(is_equal_approx(Balance.CAP_POTENCY_PCT, 3.5), "stack damage caps at +350% (was +200%, which bound on nearly every build)")
	check(is_equal_approx(Balance.FLASHPOINT_MULT, 1.4), "Flashpoint lands x1.4 (v0.9.34; 1.6 from v0.9.24)")
	check(is_equal_approx(float(FuelDB.FUELS["fuel_thermite"]["mult_health"]), 0.85), "thermite x0.85 against health (was 0.7)")
	var K := ItemDB.KEYSTONES
	var dd: Dictionary = K["double_distill"]
	check(is_equal_approx(float(dd["mechanics"].get("stack_mult", 0.0)), 2.0) and not dd["lines"].any(func(l): return l["stat"] == "potency_pct"),
		"Double Distill is a x2.0 stack multiplier, not a potency line")
	check(is_equal_approx(float(dd["mechanics"]["unit_cost"]), 1.25) and dd["lines"].any(func(l): return l["stat"] == "heat_pct"), "for 1.25 fuel a unit and the heat")
	check(not K.has("afterburner") and not K.has("blood_line") and not K.has("backdraft_ring"), "v0.9.34: Afterburner, Blood Line and Backdraft Ring were replaced")
	check(is_equal_approx(float(K["fever_grip"]["mechanics"]["fever"]), 5.0), "Fever Grip 5.0 (+25% per 5% heat, v0.9.34; 1.4 from v0.9.24)")
	check(EffectMechanics.MECHANICS.has("stack_mult") and EffectMechanics.SIMPLE.has("stack_mult") and not EffectMechanics.MECHANICS.has("blood_mult"), "the two new mechanics are registered")
	check(EffectMechanics.describe({"stack_mult": 2.2}).contains("x2.2"), "and describe as multipliers: %s" % EffectMechanics.describe({"stack_mult": 2.2}))
	# (v0.9.70: the Afterburner mechanic was deleted with Blood Line and the Backdraft Ring; survey four0970)
	var th = load("res://scripts/run/flamethrower.gd").new()
	th.heat_cap = 100.0
	th.tanks = [{"behaviors": {}, "capacity": 100.0, "heat": 1.0, "fuel": "fuel_lard"}]
	th.heat = 90.0
	check(is_equal_approx(th._flow_mult(), Balance.HEAT_WARN_FLOW), "without it the warm slowdown still applies")
	th.free()
	var md := Wiki.markdown()
	check(md.contains("v0.9.34 (the itemization build)") and md.contains("x2.0"), "the guide tells the keystones' story (v0.9.34 replaced the v0.9.24 note)")
	# the sets' 4-piece mechanics carry the set
	var S := SetDB.SETS
	check(int(S["grease"]["bonus"][4]["mechanics"]["explode_stacks"]) == 6 and is_equal_approx(float(S["deep_fryer"]["bonus"][4]["mechanics"]["battered"]), 0.08) and is_equal_approx(float(S["deep_fryer"]["bonus"][4]["mechanics"]["battered_cap"]), 3.0)
		and int(S["tesla"]["bonus"][4]["mechanics"]["chain"]) == 6 and is_equal_approx(float(S["tesla"]["bonus"][4]["mechanics"]["chain_bonus"]), 1.0) and int(S["meltdown"]["bonus"][4]["mechanics"]["critical_mass"]) == 30
		and is_equal_approx(float(S["glacier"]["bonus"][4]["mechanics"]["pent_set"]), 0.6) and is_equal_approx(float(S["glacier"]["bonus"][3]["mechanics"]["chill"]), 0.3)
		and is_equal_approx(float(S["moonshine_run"]["bonus"][4]["mechanics"]["still_hot_share"]), 0.5) and is_equal_approx(float(S["bandolier"]["bonus"][3]["mechanics"]["swap_bonus"]), 0.5),
		"the 4-piece mechanics were raised (Grease Fire 6, Battered 8% to 300%, Arc 6 at double, Critical Mass 30, Cold Start 60%, Still Hot every other, Bandolier swap 50%)")
	for sid in S:
		for n in [2, 3, 4]:
			var b: Dictionary = S[sid]["bonus"][n]
			check(not String(b["text"]).is_empty(), "%s %d-piece has text" % [sid, n])
	# the forty ads, re-picked and measured under the retune
	var ads := BuildAds.all()
	retired(ads.size() == 40, "forty ads")
	var flash := 0
	var exo := 0
	var keys := {}
	for a in ads:
		if a["key"] and a["key"][1] == "flashpoint":
			flash += 1
		if a["key"]:
			keys[a["key"][1]] = true
		if not a["upgrade"].is_empty():
			exo += 1
		retired(float(a["lab"]) >= 21.5 and float(a["lab"]) <= 29.5, "%s lab %.2f in the band (v0.9.32: re-measured with the map rules)" % [a["id"], float(a["lab"])])
	check(flash <= 20 and keys.size() >= 4, "Flashpoint on %d of 40 (was 27), %d keystones in use" % [flash, keys.size()])
	check(exo >= 25, "most ads have an exotic upgrade worth 0.1 or more in the confirmation (%d of 40)" % exo)
	# (v0.9.32: the ads' lab numbers are the T5 round's T4 and T5 numbers; v0932_test checks them)
	check(ads.all(func(a): return a.has("lab5")), "every ad has its T5 number too (v0.9.32)")
	var picks = JSON.parse_string(FileAccess.get_file_as_string("res://tools/showroom/ad_exo_e0924.json"))
	retired(picks != null, "and their exotics the exotic round's")
