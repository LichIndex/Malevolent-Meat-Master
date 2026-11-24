extends Node
## v0.9.91, the pace (the Pace Numbers survey): the Showroom after 5 runs and tier 1 at 270 Sprinkles (A1), what a plain
## mutant drops (A2), no saving past the first tier (B1), tempering spread over the tiers (C1), what tiers 4 and 5 and
## the exotic ask (C2), favor buys materials (C3), tier 5 at threat 22, and the Shed when a step asks more than it holds.

const TEST_SAVE := "user://v0991_test_save.json"
const AD := "oven_mitts_lard"
var passed := 0
var failed := 0
var G
var _told := []


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _lanes_known() -> void:
	for l in ItemDB.ARCHETYPES:
		if not G.lane_blueprints.has(l):
			G.lane_blueprints.append(l)


func _rich() -> void:
	G.cash = 500000000
	for m in G.mats:
		G.mats[m] = 500000000.0
	G.stats["best_threat"] = 40
	_lanes_known()
	G.grant_named(100000)
	for fc in WorldDB.FACTIONS:
		G.rep[fc] = float(Balance.REP_LEVELS[Balance.REP_LEVELS.size() - 1])
		G.favor[fc] = 100000.0
	for x in ExoticDB.MATERIALS:
		G.exo_mats[x] = 1000


## A fresh truck with the 8-Ball on and the build ordered (it is MY BUILD).
func _fresh(ad_id := AD) -> Dictionary:
	G.new_game()
	G.hire_eightball()
	G.set_eightball(true)
	G.order_ad(ad_id)
	return BuildAds.get_ad(ad_id)


## A set piece, with its blueprint bought first.
func _piece(pid: String) -> Dictionary:
	if not G.set_blueprints.has(pid):
		G.buy_set_blueprint(pid)
	return G.craft_set_piece(pid)


func _worn(slot: String) -> Dictionary:
	return G.find_item(int(G.equipped.get(slot, 0)))


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	_start()
	_drops()
	_tempering()
	_amounts()
	_favor()
	_shed_and_saving()
	for p in [TEST_SAVE, TEST_SAVE + ".bak", TEST_SAVE + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("v0991_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


# ----------------------------------------------------------------------- A1: the Showroom and tier 1
func _start() -> void:
	G.new_game()
	G.stats["runs"] = 4
	check(not G.tab_open("showroom"), "four runs, best threat under 6: the Showroom is shut")
	G.stats["runs"] = 5
	check(Balance.SHOWROOM_RUNS == 5 and G.tab_open("showroom") and not G.tab_open("crew"), "the fifth opens it (it was the twelfth, with every tab), and no other tab")
	G.new_game()
	G.stats["best_threat"] = 6
	check(G.tab_open("showroom"), "threat 6 opens it, as before")
	var c1: Dictionary = G.craft_cost(ItemDB.lane_part("gusher", 1))
	var c2: Dictionary = G.craft_cost(ItemDB.lane_part("gusher", 2))
	check(int(c1["cash"]) == 270 and int(G.step_cost("gusher", 2).get("cash", 0)) == 1200, "a tier 1 part is 270 Sprinkles (it was 450); the step to tier 2 is 1,200 as before (a T2 part built outright: %d)" % int(c2["cash"]))
	check(int(G.craft_cost("oven_mitts_line")["cash"]) == 270, "a set piece's tier 1 too")
	check(int(Balance.TIER_UNLOCK[5]) == 22, "tier 5 opens at threat 22")


# ----------------------------------------------------------------------- A2: what a plain mutant drops
func _drops() -> void:
	var plain := ""
	var armored := ""
	var shielded := ""
	for id in EnemyDB.TYPES:
		var m: Array = EnemyDB.material_of(String(id))
		if m == ["bits"] and plain == "":
			plain = String(id)
		elif m == ["scrap"] and armored == "":
			armored = String(id)
		elif m == ["chem"] and shielded == "":
			shielded = String(id)
	check(plain != "" and armored != "" and shielded != "" and EnemyDB.plain_split(), "there are plain, armored and shielded mutants, and the split is on")
	check(EnemyDB.drop_of(plain, 0.1) == ["scrap"] and EnemyDB.drop_of(plain, 0.5) == ["chem"] and EnemyDB.drop_of(plain, 0.9) == ["bits"], "a plain mutant (%s) drops Scrap, Chemicals or Bits by the roll, a third each" % plain)
	var n := {"scrap": 0, "chem": 0, "bits": 0}
	var r := RandomNumberGenerator.new()
	r.seed = 91
	for i in 3000:
		n[String(EnemyDB.drop_of(plain, r.randf())[0])] += 1
	check(absi(n["scrap"] - 1000) < 90 and absi(n["chem"] - 1000) < 90 and absi(n["bits"] - 1000) < 90, "3,000 rolls: %d Scrap, %d Chemicals, %d Bits" % [n["scrap"], n["chem"], n["bits"]])
	check(EnemyDB.drop_of(armored, 0.1) == ["scrap"] and EnemyDB.drop_of(armored, 0.9) == ["scrap"] and EnemyDB.drop_of(shielded, 0.1) == ["chem"] and EnemyDB.drop_of(shielded, 0.9) == ["chem"],
		"an armored mutant drops Scrap and a shielded one Chemicals, whatever the roll")
	check(EnemyDB.material_of(plain) == ["bits"], "what the Wiki lists for a mutant is its pools' material, as before")


# ----------------------------------------------------------------------- C1: tempering spread over the tiers
func _tempering() -> void:
	G.new_game()
	_rich()
	var caps := []
	for t in range(1, 6):
		caps.append(G.temper_cap(G.make_item(ItemDB.lane_part("gusher", t), 1, [], "")))
	check(caps == [0, 4, 6, 8, 10], "a part holds +0, +4, +6, +8, +10 at tiers 1 to 5, at any quality (%s)" % str(caps))
	var p2: Dictionary = G.make_item(ItemDB.lane_part("gusher", 2), 1, [], "")
	G.stash.append(p2)
	var costs := []
	var total := 0
	var p5: Dictionary = G.make_item(ItemDB.lane_part("gusher", 5), 4, [], "")
	G.stash.append(p5)
	for i in 10:
		costs.append(int(G.temper_cost(p5)["cash"]))
		total += int(costs[i])
		G.temper(int(p5["uid"]))
	check(costs == [300, 400, 600, 800, 2000, 3000, 8000, 12000, 100000, 160000] and total == 287100 and G.temper_level(p5) == 10 and not G.can_temper(p5),
		"a level's Sprinkles: %s: 287,100 a part (it was 1,359,961)" % str(costs))
	for i in 5:
		G.temper(int(p2["uid"]))
	check(G.temper_level(p2) == 4 and not G.can_temper(p2) and String(G.temper_block(p2)).contains("TIER 2 HOLDS +4"), "a tier 2 part stops at +4, and says so (%s)" % G.temper_block(p2))
	var p1: Dictionary = G.make_item(ItemDB.lane_part("gusher", 1), 1, [], "")
	check(String(G.temper_block(p1)).contains("TIER 2"), "a tier 1 part: tempering opens at tier 2 (%s)" % G.temper_block(p1))
	G.forge_up(int(p2["uid"]))
	check(G.item_tier(p2) == 3 and G.temper_level(p2) == 4 and G.can_temper(p2), "forged to tier 3 it keeps its +4 and can go on")
	# the order the hands take: a temper before a dearer tier step, and before the rolls
	var q: Dictionary = G.make_item(ItemDB.lane_part("gusher", 2), 1, [], "")
	G.stash.append(q)
	var st: Dictionary = G.raise_step(q)
	check(String(st.get("kind", "")) == "temper" and int(st["cost"]["cash"]) == 300, "a tier 2 part with tier 3 open: its temper (300) comes before the tier step (3,200)")
	q["temper"] = 4
	check(String(G.raise_step(q).get("kind", "")) == "tier", "at its tier's +4, the tier step")
	var top: Dictionary = G.make_item(ItemDB.lane_part("gusher", 5), 4, [], "")
	G.stash.append(top)
	check(String(G.raise_step(top).get("kind", "")) in ["half", "temper"] and String(G.raise_step(top, {}, true).get("kind", "")) != "temper", "a Malevolent tier 5 part: the half-step or a temper next, never a temper when only the top is asked")
	top["plus"] = 1
	check(String(G.raise_step(top).get("kind", "")) == "temper", "with the half-step in: tempers before its rolls are worked")
	# a keystone goes by the top tier you can build
	G.stats["best_threat"] = 13
	var key: Dictionary = G.craft_keystone("feeding_frenzy") if G.has_method("craft_keystone") else {}
	if not key.is_empty():
		check(G.temper_cap(key) == 6, "a keystone at best threat 13 (tier 3 is your top) holds +6")
		G.stats["best_threat"] = 22
		check(G.temper_cap(key) == 10, "at best threat 22, +10")
	G.stats["best_threat"] = 40
	G.autosave = true
	G.save_game()
	G.load_game()
	G.autosave = false
	check(G.temper_level(G.find_item(int(p5["uid"]))) == 10 and G.temper_level(G.find_item(int(p2["uid"]))) == 4, "tempers are kept in the save")


# ----------------------------------------------------------------------- C2: what tiers 4 and 5 and the exotic ask
func _named(c: Dictionary) -> Dictionary:
	var out := {}
	for k in c:
		if RecipeDB.has(String(k)) or RecipeDB.is_pool(String(k)):
			out[k] = int(c[k])
	return out


func _amounts() -> void:
	var ad := _fresh()
	check(_named(G.step_cost("bloom", 4, "oven_mitts")) == {"tro_rust_flats": 1, "plc_rust_flats": 9, "mut_shambler": 18}, "a set piece's step to tier 4: 1 trophy, 9 of its home's material, 18 of its mutant's (it was none, 6 and 18)")
	check(_named(G.step_cost("bloom", 5, "oven_mitts")) == {"tro_rust_flats": 5, "plc_rust_flats": 18, "mut_shambler": 27}, "to tier 5: 5, 18 and 27 (it was 3, 9 and 27)")
	check(_named(G.step_cost("bloom", 3, "oven_mitts")) == {"plc_rust_flats": 3, "mut_shambler": 9}, "tier 3 and below as before")
	var xid := String(BuildAds.upgrade(ad)["id"])
	var turf := String(G.faction_dest(String(ExoticDB.get_exotic(xid)["faction"])))
	var xc: Dictionary = G.exotic_cost(xid)
	check(turf != "" and int(xc.get(RecipeDB.trophy_id(turf), 0)) == 5 and int(xc.get(RecipeDB.place_id(turf), 0)) == 20 and int(xc.get("cash", 0)) > 0,
		"MY BUILD's exotic asks 5 trophies and 20 of the material of its faction's turf (%s), beside its Sprinkles" % turf)
	G.stats["best_threat"] = 40
	G._rev += 1
	var needs: Array = G.ad_needs(ad)
	var tro = needs.filter(func(n): return String(n["id"]) == RecipeDB.trophy_id(turf))
	check(not tro.is_empty() and int(tro[0]["need"]) >= 5, "the build's bill has them, so the 8-Ball flies for them (%s)" % str(tro.map(func(n): return [n["name"], n["need"]])))
	_rich()
	G.exotic_blueprints.append(xid)
	var x: Dictionary = G.craft_exotic(xid, String(ItemDB.lanes_for_slot(G.build_xslot(ad))[0]))
	G._rev += 1
	check(not x.is_empty() and G.named_count(RecipeDB.trophy_id(turf)) == 100000 - 5, "crafting it spends them")
	check(not G.ad_needs(ad).any(func(n): return String(n["for"]).to_lower().contains(String(ExoticDB.get_exotic(xid)["name"]).to_lower())), "with the exotic owned its amounts leave the bill")
	# the line says what the next tier waits on
	G.new_game()
	check(G.max_craft_tier() == 1, "(a new truck builds tier 1)")


# ----------------------------------------------------------------------- C3: favor buys materials
func _favor() -> void:
	var ad := _fresh()
	var home := RecipeDB.set_home(String(BuildAds.set_wants(ad)[0][0]))
	var fac := String(Market.faction_of_dest(home))
	var pid := RecipeDB.place_id(home)
	var tid := RecipeDB.trophy_id(home)
	check(G.favor_named_price(pid) == 200 and G.favor_named_price(tid) == 1000 and G.favor_named_price("mut_shambler") == 0 and G.favor_named_faction(pid) == fac, "a place's material is 200 favor and its boss's trophy 1,000, from the faction there; nothing else is sold")
	check(G.favor_named_block(pid) == "NOT ON YOUR MAP YET", "a place that is not open sells nothing")
	G.stats["best_threat"] = 4
	G.favor[fac] = 150.0
	check(String(G.favor_named_block(pid)).begins_with("NEEDS 200"), "short of favor it says so")
	G.favor[fac] = 5000.0
	check(G.favor_named_block(pid) == "" and G.favor_named_block(tid) == "BEAT ITS BOSS ONCE FIRST", "the material is for sale; the trophy only once its boss has been beaten")
	check(G.buy_named(pid, 3) == 3 and G.named_count(pid) == 3 and is_equal_approx(float(G.favor[fac]), 4400.0), "three bought: 600 favor")
	G.best_threat_at[home] = BossDB.next_beat(0) + 1
	check(G.buy_named(tid, 1) == 1 and G.named_count(tid) == 1 and is_equal_approx(float(G.favor[fac]), 3400.0), "with the boss beaten, a trophy: 1,000")
	G.favor[fac] = 100.0
	check(G.buy_named(pid, 1) == 0 and G.named_count(pid) == 3, "with too little favor nothing is bought")
	# the hands fill what MY BUILD's bill is short of, and keep the favor its blueprints ask
	ad = _fresh()
	G.stats["best_threat"] = 4
	var keep: int = G.favor_kept(fac, ad)
	check(keep >= 5 * int(G.set_blueprint_cost(String(SetDB.SETS[String(BuildAds.set_wants(ad)[0][0])]["pieces"][0]))["favor"]), "the favor MY BUILD's set blueprints still ask is kept (%d)" % keep)
	G.favor[fac] = float(keep) + 450.0
	G._rev += 1
	var short0 := 0
	for n in G.ad_needs(ad):
		if String(n["id"]) == pid:
			short0 = int(n["short"])
	var bought: Array = G.eightball_favor_buy()
	check(short0 >= 2 and G.named_count(pid) == 2 and is_equal_approx(float(G.favor[fac]), float(keep) + 50.0) and not bought.is_empty(),
		"before a run the hands buy what the bill is short of with the favor over that: 2 of %d (%s)" % [short0, str(bought)])
	G.set_kit_hands("off")
	G.favor[fac] = 100000.0
	check((G.eightball_favor_buy() as Array).is_empty(), "the hands OFF: nothing is bought")
	G.set_kit_hands("swap")


func _wear(ad: Dictionary) -> void:
	for it in G.stash:
		if G.build_role(it, ad) != "":
			G.equipped[G.item_slot(it)] = int(it["uid"])
	G._rev += 1


# ----------------------------------------------------------------------- the Shed, and no saving past the first tier (B1)
func _shed_and_saving() -> void:
	var ad := _fresh()
	_rich()
	G.craft_for_ad(ad)
	var guard := 0
	while not (G.eightball_craft(ad) as Array).is_empty() and guard < 12:
		guard += 1
	_wear(ad)
	G.stats["best_threat"] = 40
	G.haul_avg["sold"] = 1000000.0
	G.upgrades["shed"] = 8
	G._ns_key = ""
	G.cash = 100000
	check(not Balance.SAVE_NEXT_STEP and G.next_step_cash() == 0 and G.hands_floor() == G._eb_floor(), "B1: MY BUILD's next step is not kept back from the Overseer")
	# a step that asks more of a common than the Shed holds
	var worn_any := false
	var need := 0.0
	for slot in ItemDB.SLOTS:
		var it: Dictionary = _worn(slot)
		var st: Dictionary = G.build_raise_step(it, ad) if not it.is_empty() else {}
		for m in G.mats:
			need = maxf(need, float((st.get("cost", {}) as Dictionary).get(m, 0.0)))
		worn_any = worn_any or not st.is_empty()
	G.upgrades["shed"] = 0
	for m in G.mats:
		G.mats[m] = float(G.mat_cap())
	G._ns_key = ""
	var sc: int = int(G.upgrade_cost("shed").get("cash", 0))
	if worn_any and need > float(G.mat_cap()):
		check(G.next_step_cash() == sc and G._ns_shed, "a step of MY BUILD asks %d of a common and the Shed holds %d: the Shed's Sprinkles (%d) are left by the Overseer" % [int(need), G.mat_cap(), sc])
		G.cash = G._eb_floor() + sc + 5
		check(not G.overseer_affords({"cash": 10}) and G.overseer_affords({"cash": 5}), "it spends only what is over them")
		var lvl: int = int(G.upgrades["shed"])
		check(G.eightball_shed() == "shed" and int(G.upgrades["shed"]) == lvl + 1, "before a run the hands build the Shed up a level")
	else:
		check(false, "the test's kit has a step that asks more than a level 0 Shed holds (need %d, cap %d, worn %s)" % [int(need), G.mat_cap(), str(worn_any)])
	G.upgrades["shed"] = 8
	G._ns_key = ""
	check(G.next_step_cash() == 0 and not G._ns_shed and G.eightball_shed() == "", "with room in the Shed there is nothing to leave or build")
	# the line when the next tier is not open
	ad = _fresh()
	_rich()
	G.stats["best_threat"] = 18
	G.craft_for_ad(ad)
	guard = 0
	while not (G.eightball_craft(ad) as Array).is_empty() and guard < 12:
		guard += 1
	_wear(ad)
	guard = 0
	while not (G.improve_kit(40) as Array).is_empty() and guard < 30:
		guard += 1
	G._rev += 1
	var why := String(G.my_build_status().get("why", ""))
	check(not G.my_build_finished() and why.contains("tier 5 opens at threat 22 (best 18)"), "raised as far as tier 4 goes, the line says what tier 5 waits on (%s)" % why)
