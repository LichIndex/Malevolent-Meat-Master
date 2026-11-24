extends Node
## v0.9.90, the Career Progression Survey's first release: what the hands buy first (B1), no work on a part the build
## replaces (B2), a plain part in the keystone's slot (B3), the Shoggoth's memory by build (B4), the 8-Ball flies only
## for what a run can reach (B5), the exotic's slot (C2), what finished means (E1), the finished card, milestone and
## loadout and the depth runs (E2), another build's pieces left alone (E4), Oven Mitts' boss bites (F1) and Boiler
## Room Hooch's new kit (F3).

const TEST_SAVE := "user://v0990_test_save.json"
const AD := "oven_mitts_lard"            # Saddle chassis (one tank), keystone on the nozzle, exotic on the chassis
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
	G.notify.connect(func(t, _c): _told.append(String(t)))
	G.eb_told.connect(func(t): _told.append(String(t)))
	_first_sprinkles()
	_roles()
	_slots()
	_memory()
	_reach()
	_first_pieces()
	_dry()
	_finish()
	_leftovers()
	for p in [TEST_SAVE, TEST_SAVE + ".bak", TEST_SAVE + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.90 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


# ----------------------------------------------------------------------- the set's first pieces before anything scarcer
func _first_pieces() -> void:
	var ad := _fresh()
	G.stats["best_threat"] = 4               # (the Rust Flats, Oven Mitts' home, open at threat 3; tier 1 is all there is to build)
	G._rev += 1
	var needs: Array = G.ad_needs(ad)
	var home := RecipeDB.set_home(String(BuildAds.set_wants(ad)[0][0]))
	check(not needs.is_empty() and String(needs[0]["id"]) == RecipeDB.place_id(home) and int(needs[0].get("first", 0)) == int(needs[0]["short"]),
		"a new build's first need is its set's home's material, for the pieces not built yet (%s: %d of %d)" % [String(needs[0]["name"]) if not needs.is_empty() else "?",
		int(needs[0].get("first", 0)) if not needs.is_empty() else 0, int(needs[0]["short"]) if not needs.is_empty() else 0])
	var scarcer = needs.filter(func(n): return int(n.get("first", 0)) == 0 and float(n["runs"]) > float(needs[0]["runs"]))
	check(not scarcer.is_empty(), "though %d of its needs are scarcer (%s)" % [scarcer.size(), String(scarcer[0]["name"]) if not scarcer.is_empty() else "?"])
	var nx: Dictionary = G.ad_next_step(ad)
	check(G.dest_unlocked(home) and String(nx.get("mat", "")) == RecipeDB.place_id(home) and String(nx.get("dest", "")) == home, "and the 8-Ball's run is for it, at %s (%s)" % [home, String(nx.get("why", "?"))])
	G.add_named(RecipeDB.place_id(home), int(needs[0]["short"]), "test")
	G._rev += 1
	var after: Array = G.ad_needs(ad)
	check(after.all(func(n): return int(n.get("first", 0)) == 0) and (after.size() < 2 or float(after[0]["runs"]) >= float(after[1]["runs"])),
		"with it in hand the rest come scarcest first, as before")
	# the favor its blueprints ask is the order's job too, and comes first
	var fac := String(G.set_faction(String(BuildAds.set_wants(ad)[0][0])))
	G.favor[fac] = 0.0
	G._rev += 1
	var fg: Dictionary = G._set_favor_goal(ad)
	var gp: Dictionary = G.goal_plan(G.orders()[0])
	check(String(fg.get("kind", "")) == "favor" and String(fg.get("fac", "")) == fac and int(fg.get("amount", 0)) == int(G.set_blueprint_cost(String(SetDB.SETS[String(BuildAds.set_wants(ad)[0][0])]["pieces"][0]))["favor"]),
		"a set piece's blueprint waits on favor: that is a goal (%s)" % str(fg))
	check(String(gp.get("dest", "")) == G.faction_dest(fac) and String(gp.get("why", "")).contains("favor"), "and the 8-Ball flies for it at the faction's turf (%s)" % String(gp.get("why", gp.get("blocked", "?"))))
	G.favor[fac] = 100000.0
	G._rev += 1
	check(G._set_favor_goal(ad).is_empty(), "with the favor in hand it is no goal")


# ----------------------------------------------------------------------- B5, the other half: a boss the kit does not beat
func _dry() -> void:
	var ad := _fresh()
	_rich()                                  # (best threat 40: every tier's steps are on the bill)
	G.upgrades["engine"] = 10
	G.set_remote(true)
	G.remote_truck = 0.0                     # ONLY WHEN HURT: the truck stays for the boss
	for k in G.named.keys():
		if RecipeDB.family(String(k)) in ["trophy", "rare"]:
			G.named.erase(k)
	for fi in mini((ad["fuels"] as Array).size(), G.build_tanks(ad)):
		var f := String(ad["fuels"][fi])
		if not G.still_blueprints.has(f):
			G.still_blueprints.append(f)
		if not G.fuel_built(f):
			G.build_still(G._free_plot(), f)
	G._rev += 1
	var plan: Array = G.ad_plan(ad)
	var boss_steps = plan.filter(func(s): return String(s["kind"]) == "material" and RecipeDB.family(String(s.get("mat", ""))) in ["trophy", "rare"])
	var singles = boss_steps.filter(func(s): return String(s["mat"]).begins_with("tro_"))
	check(not singles.is_empty() and boss_steps.all(func(s): return G.step_out_of_reach(s) == ""), "the truck stays for the boss: what a boss drops is a run's errand (%d steps)" % boss_steps.size())
	if singles.is_empty():
		return
	var one: Dictionary = singles[0]
	var d := String(one["dest"])
	var nx0: Dictionary = G.ad_next_step(ad)
	var gp: Dictionary = G.goal_plan(G.orders()[0])
	check(RecipeDB.family(String(nx0.get("mat", ""))) in ["trophy", "rare"] and String(gp.get("mat", "")) == String(nx0.get("mat", "-")) and String(gp.get("dest", "")) == String(nx0.get("dest", "-")),
		"the 8-Ball's plan carries what the run is for (%s at %s: %s)" % [String(gp.get("mat", "?")), String(gp.get("dest", "?")), String(gp.get("why", gp.get("blocked", "?")))])
	for i in G.DRY_RUNS - 1:
		G._boss_run_done(d, false)
	check(not G.boss_out_of_reach(d) and G.step_out_of_reach(one) == "", "%d runs for it that killed no boss: it is still flown" % (G.DRY_RUNS - 1))
	G._boss_run_done(d, false)
	G._rev += 1
	var wait := String(G.step_out_of_reach(one))
	check(G.boss_out_of_reach(d) and wait.contains("a kit that holds") and wait.contains(BuildAds.dest_name(d)), "the third: it waits for a better kit (%s)" % wait)
	var nx: Dictionary = G.ad_next_step(ad)
	check(not (RecipeDB.family(String(nx.get("mat", ""))) in ["trophy", "rare"] and G.boss_out_of_reach(String(nx.get("dest", "")))), "and the next run is not for a boss's drop the kit cannot reach (%s)" % String(nx.get("why", "?")))
	check((nx.get("waits", []) as Array).any(func(w): return String(w).contains("a kit that holds")), "its line says what it waits on")
	# the bar is the kit's: a place where it holds less is not tried, one where it holds enough more is
	var pool = boss_steps.filter(func(s): return RecipeDB.is_pool(String(s["mat"])))
	check(not pool.is_empty(), "the keystone asks a mix of a theme's trophies")
	if not pool.is_empty():
		var places: Array = RecipeDB.places(String(pool[0]["mat"]))
		var hard := String(places[0])
		var easy := String(places[0])
		for q in places:
			if G._dry_hold(String(q)) < G._dry_hold(hard):
				hard = String(q)
			if G._dry_hold(String(q)) > G._dry_hold(easy):
				easy = String(q)
		G.eightball["dry"] = {hard: {"n": G.DRY_RUNS, "hold": G._dry_hold(easy) - G.DRY_HOLD - 0.05}}
		check(G.boss_out_of_reach(hard) == (G._dry_hold(hard) < G._dry_hold(easy) - 0.05) and not G.boss_out_of_reach(easy),
			"three dry runs where the kit held %.1f: it needs %.1f; %s (%.1f) waits, %s (%.1f) does not" % [G._dry_hold(easy) - G.DRY_HOLD - 0.05, G.boss_wait_hold(), hard, G._dry_hold(hard), easy, G._dry_hold(easy)])
		var nd := String(G.need_dest({"id": String(pool[0]["mat"]), "places": places}, "outskirts"))
		check(places.has(nd) and G.dest_unlocked(nd) and not G.boss_out_of_reach(nd), "a theme's trophies are hunted at one of its places the kit can reach (%s)" % nd)
		var ichor := String(G.need_dest({"id": RecipeDB.RARE, "places": []}, hard))
		check(G.dest_unlocked(ichor) and (not G.boss_out_of_reach(ichor) or ichor == hard), "and Black Ichor, which any boss drops, where it can (%s)" % ichor)
		G.eightball["dry"] = {hard: {"n": G.DRY_RUNS, "hold": 99.0}}
		check(places.all(func(q): return G.boss_out_of_reach(String(q))), "a kit that failed where it held the most is sent to none of them")
		G.eightball["dry"] = {}
	# a better kit gets one more run; a boss killed clears it
	var e2: Dictionary = G.eightball.get("dry", {})
	e2[d] = {"n": G.DRY_RUNS, "hold": G._dry_hold(d) - G.DRY_HOLD - 0.1}
	G.eightball["dry"] = e2
	check(not G.boss_out_of_reach(d), "a kit that holds %.1f more gets another run" % G.DRY_HOLD)
	G._boss_run_done(d, false)
	check(G.boss_out_of_reach(d) and int(G.eightball["dry"][d]["n"]) == G.DRY_RUNS + 1, "one: dry again, it waits again")
	G._boss_run_done(d, true)
	check(not G.boss_out_of_reach(d) and not (G.eightball["dry"] as Dictionary).has(d), "a boss killed there clears it")
	# a death's careful threat rises with the kit: it is not a wall for good
	var lo: Dictionary = G.compute_loadout()
	G.shog_mem = {}
	G.shog_learn(lo, 50.0, true)
	G.remote_truck = -1.0
	var first := BossDB.next_beat(0)
	G.shog_died(lo, d, float(first) + 0.5)
	var cap0: float = G.shog_cap(lo, d)
	check(cap0 > 0.0 and cap0 < float(first) and not G.truck_meets_boss(d), "the pig died there at %.1f: the truck leaves at %.1f, before the first boss, and a boss's drop there waits" % [float(first) + 0.5, cap0])
	var ent: Array = G._shog_entry(lo)["died"][d]
	check(ent.size() >= 4 and is_equal_approx(float(ent[3]), G.holds_for(lo, d)), "the memory keeps what the kit held there by the score (%.1f)" % float(ent[3]))
	var grown := minf(6.0, float(ent[3]) - 0.5)
	ent[3] = float(ent[3]) - grown           # (as if the kit now held that much more than the one that died)
	check(grown >= 1.0 and is_equal_approx(G.shog_cap(lo, d), cap0 + grown) and G.truck_meets_boss(d),
		"a kit the score puts %.1f levels higher leaves that much later (%.1f): the boss's drop is in reach again" % [grown, G.shog_cap(lo, d)])
	G.shog_mem = {}
	G.remote_truck = 0.0
	# a push past your best threat that the sheet doubts is flown, until three in a row have not passed it
	_fresh()
	G.set_remote(true)
	G.remote_truck = -1.0
	G.stats["best_threat"] = 5
	G._rev += 1
	var tg := {"kind": "threat", "threat": 6, "dest": ""}
	var tp: Dictionary = G.goal_plan(tg)
	var pd := String(tp.get("dest", ""))
	var sheet := int(floor(G.hold_for_power(G.kit_power(G.compute_loadout()), pd if pd != "" else "outskirts", true)))
	check(sheet <= 5 and tp.has("dest") and String(tp.get("start", "")) == "push", "a starter kit (the sheet says it holds about %d) with best threat 5: the push for 6 is flown (%s)" % [sheet, String(tp.get("why", tp.get("blocked", "?")))])
	for i in G.DRY_RUNS:
		G._boss_run_done(pd, false, "dry_push")
	G._rev += 1
	tp = G.goal_plan(tg)
	check(G.push_out_of_reach(pd) and tp.has("blocked") and String(tp["blocked"]).contains("pushes in a row"), "three that did not pass it: it waits for a better kit (%s)" % String(tp.get("blocked", "?")))
	G._boss_run_done(pd, true, "dry_push")
	check(not G.push_out_of_reach(pd) and G.goal_plan(tg).has("dest"), "one that passes clears it")
	# the truck engine that opens a place is farmed for, held and paid out of the reserve
	ad = _fresh("last_call_rad")
	G.owned_armors = ItemDB.ARMORS.keys()
	G.stats["best_threat"] = 4
	var ec: Dictionary = G.upgrade_cost("engine")
	G.cash = int(ec.get("cash", 0)) - 100
	for m in G.mats:
		G.mats[m] = 0.0
	G._rev += 1
	var ep: Dictionary = G.goal_plan({"kind": "unlock", "dest": "glow_crater"})
	check(ep.has("dest") and String(ep.get("why", "")).contains("for the truck engine"), "the truck engine short of Sprinkles: they are farmed (%s)" % String(ep.get("why", ep.get("blocked", "?"))))
	G.cash = int(ec.get("cash", 0))
	G._rev += 1
	ep = G.goal_plan({"kind": "unlock", "dest": "glow_crater"})
	check(G.keep_cash == 5000 and ep.has("dest") and String(ep.get("why", "")).contains("Scrap") and String(ep.get("why", "")).contains("for the truck engine"),
		"with its Sprinkles in hand, under THE HANDS KEEP, and no Scrap: the Scrap is farmed (%s)" % String(ep.get("why", ep.get("blocked", "?"))))
	for m in ec:
		if G.mats.has(m):
			G.mats[m] = float(ec[m])
	G._rev += 1
	ep = G.goal_plan({"kind": "unlock", "dest": "glow_crater"})
	check(String(ep.get("act", "")) == "engine" and G._goal_act(ep) != "" and int(G.upgrades["engine"]) == 1 and G.dest_unlocked("glow_crater"), "with both, the hands buy it out of the reserve and the Glow Crater opens")
	# every place a build waits at that is not open is the order's job, not the first alone
	var ns: Dictionary = G.ad_next_step(ad)
	check((ns.get("opens", []) as Array).size() >= 2 and (ns["opens"] as Array).any(func(o): return String(o["dest"]) == "drive_in"), "the order's step names every place that is not open (%s)" % str((ns.get("opens", []) as Array).map(func(o): return o["dest"])))
	G.remote_truck = 0.0
	# it is kept in the save
	G._boss_run_done(d, false)
	G.autosave = true
	G.save_game()
	G.load_game()
	G.autosave = false
	check(int((G.eightball.get("dry", {}) as Dictionary).get(d, {}).get("n", 0)) == 1, "the count is kept in the save")
	G.remote_truck = -1.0


# ----------------------------------------------------------------------- B1: what the hands buy first
func _first_sprinkles() -> void:
	var ad := _fresh()
	_lanes_known()
	for m in G.mats:
		G.mats[m] = 150.0
	var costs := []
	for a in ItemDB.ARMORS:
		if int(ItemDB.ARMORS[a].get("cost", 0)) > 0:
			costs.append(int(ItemDB.ARMORS[a]["cost"]))
	costs.sort()
	check(costs.size() >= 4 and G.keep_cash == 5000, "a new truck: four armors to buy (%s) and THE HANDS KEEP 5,000" % str(costs))
	G.cash = costs[0] + costs[1] + 100
	G.eightball_armor()
	check(G.armors_bought() == 2 and G.cash == 100, "the first two armors are bought before anything")
	check(G.first_tier_cash() > 0, "MY BUILD's first tier is waiting on Sprinkles alone (%d)" % G.first_tier_cash())
	check(G._armor_waits() and G.eb_armor_floor() == 0, "the third armor waits for it: nothing is held back for armor")
	G.cash = costs[2] + 50
	G.eightball_armor()
	check(G.armors_bought() == 2, "and it is not bought with the first tier still to pay for")
	var part := int(G.craft_cost(ItemDB.lane_part(String(ad["lanes"]["line"]), 1)).get("cash", 0))
	G.cash = part * 2 + 10
	var n0: int = G.stash.size()
	var made: Array = G.eightball_craft(ad)
	check(made.size() == 2 and G.stash.size() == n0 + 2 and G.cash == 10, "with Sprinkles for two parts and the reserve empty, the hands build two (%s)" % ", ".join(PackedStringArray(made)))
	check(G.hands_floor() >= G.first_tier_cash() and G.hands_floor() >= G.keep_cash, "the Overseer's floor is the reserve, or the first tier's bill when that is more")
	G.keep_cash = 0
	G._ft_key = ""
	check(G.hands_floor() == G.first_tier_cash() and G.hands_floor() > 0, "with THE HANDS KEEP at 0 the Overseer still leaves the first tier's Sprinkles (%d)" % G.hands_floor())
	G.keep_cash = 5000
	# with one armor the first tier waits for the second
	ad = _fresh()
	_lanes_known()
	for m in G.mats:
		G.mats[m] = 150.0
	G.owned_armors = [ItemDB.STARTER_ARMOR, G.eb_armor_next()]
	G.cash = part + 5
	check(G.eightball_craft(ad).is_empty(), "before the second armor a part is not bought with the armor's Sprinkles")
	# the fuel's still: Coilworks burns Ion
	var ion := _fresh("tesla_ion")
	G.owned_armors = ItemDB.ARMORS.keys()
	var f := String(ion["fuels"][0])
	check(G.first_tier_still(ion) == "" and G.eightball_still() == "", "no still without its blueprint")
	G.still_blueprints.append(f)
	var sc: Dictionary = G.build_still_cost(f)
	for k in sc:
		if G.mats.has(k):
			G.mats[k] = float(sc[k])
	G.cash = int(sc.get("cash", 0))
	G._ft_key = ""
	check(G.first_tier_still(ion) == f, "with the blueprint in, the still for MY BUILD's fuel is part of its first tier")
	check(G.eightball_still() == f and G.fuel_built(f), "and the hands build it before a run, out of the reserve")
	# the first tier in: armor and the reserve as before
	ad = _fresh()
	_rich()
	G.owned_armors = [ItemDB.STARTER_ARMOR, G.eb_armor_next()]
	G.owned_armors.append(G.eb_armor_next())
	G.craft_for_ad(ad)
	G._ft_key = ""
	check(G.first_tier_cash() == 0 and not G._armor_waits() and G.eb_armor_floor() > 0, "with the first tier in, the next armor is saved for again")
	check(G.first_tier_mats().is_empty(), "and nothing of the commons is held")
	# the first tier's Scrap, Bits and Chemicals are held from the Overseer and from quality
	ad = _fresh("last_call_rad")             # (its set's home, the Dead Drive-In, is two maps away: the first tier is plain parts)
	_lanes_known()
	G.owned_armors = ItemDB.ARMORS.keys()
	G.cash = 100000
	for m in G.mats:
		G.mats[m] = 0.0
	G._ft_key = ""
	var held: Dictionary = G.first_tier_mats()
	check(float(held.get("chem", 0.0)) >= 60.0 and float(held.get("scrap", 0.0)) > 0.0 and float(held.get("bits", 0.0)) > 0.0,
		"a first tier of plain parts holds its commons (%s)" % str(held))
	G.mats["chem"] = float(held["chem"]) + 10.0
	G.mats["scrap"] = 1000.0
	G.mats["bits"] = 1000.0
	check(G.overseer_affords({"cash": 10, "chem": 10}) and not G.overseer_affords({"cash": 10, "chem": 11}) and G.first_tier_holds({"chem": 11}),
		"the Overseer spends the Chemicals over what the first tier waits on, and no more")
	var built: Array = G.eightball_craft(ad)
	G._ft_key = ""
	check(not built.is_empty() and float(G.first_tier_mats().get("chem", 0.0)) < float(held["chem"]), "the hands build the parts with them (%d built), and what is held comes down" % built.size())
	var guard := 0
	while not (G.eightball_craft(ad) as Array).is_empty() and guard < 12:
		guard += 1
	G._ft_key = ""
	check(G.first_tier_mats().is_empty() and G.overseer_affords({"cash": 10, "chem": 1}), "with the plain parts in, nothing is held (its set pieces wait on the Drive-In's material, which is no reason to hold)")


# ----------------------------------------------------------------------- B2, B3, E4: what a part is to a build
func _roles() -> void:
	var ad := _fresh()
	_rich()
	var kslot := BuildAds.key_slot(ad)
	var xslot: String = G.build_xslot(ad)
	check(kslot == "nozzle" and xslot == "chassis" and G.build_sets_fill(ad), "Oven Mitts Greased Feed: keystone on the nozzle, exotic on the chassis, the set in the other five slots")
	var starter := _worn("line")
	check(not starter.is_empty() and G.build_role(starter, ad) == "", "a starter part is not the build's")
	var q0 := int(starter.get("quality", 0))
	var did: Array = G.improve_kit(8)
	check(did.is_empty() and int(starter.get("quality", 0)) == q0, "the hands buy nothing on the starter kit, with 500 million Sprinkles (%s)" % ", ".join(PackedStringArray(did)))
	# a plain part on the build's lane is a stand-in until the slot's piece is owned
	var plain: Dictionary = G.craft_lane(String(ad["lanes"]["line"]), 1)
	G.equipped["line"] = int(plain["uid"])
	check(G.build_role(plain, ad) == "standin", "a plain part on the build's lane holds a set slot as a stand-in")
	var st: Dictionary = G.build_raise_step(plain, ad)
	check(not st.is_empty() and String(st["kind"]) in G.STANDIN_STEPS, "a stand-in gets its tier and quality (%s)" % str(st.get("kind", "")))
	plain["tier"] = 5
	plain["quality"] = 4
	plain["plus"] = true
	check(G.can_temper(plain) and G.build_raise_step(plain, ad).is_empty(), "and no temper, rolls or half-step: those wait for the piece")
	var piece: Dictionary = _piece("oven_mitts_line")
	check(G.build_role(piece, ad) == "piece" and G.build_role(plain, ad) == "", "with the set piece for the slot owned, the stand-in is no longer the build's")
	# the plan: a stand-in for the keystone's slot, none where the piece is owned
	var plan: Array = G.eightball_craft_plan(ad)
	var lane_slots = plan.filter(func(s): return String(s["kind"]) == "lane").map(func(s): return String(s.get("slot", "")))
	check(lane_slots.has(kslot), "B3: the plan builds a plain part of the build's lane for the keystone's slot")
	check(not lane_slots.has("line"), "and none for a slot whose set piece is owned")
	var set_slots = plan.filter(func(s): return String(s["kind"]) == "set").map(func(s): return String(ItemDB.part_def(String(s["id"])).get("slot", "")))
	check(set_slots.size() == 4 and not set_slots.has(xslot) and not set_slots.has(kslot), "C2: four more set pieces, none in the exotic's slot or the keystone's (%s)" % str(set_slots))
	# another build's pieces are left alone (E4)
	var other: Dictionary = _piece("tesla_pump")
	G.equipped["pump"] = int(other["uid"])
	var lane0: String = G.item_lane(other)
	check(G.build_role(other, ad) == "" and G.build_raise_step(other, ad).is_empty(), "E4: a piece of another build's set is not this build's: the hands do nothing to it")
	G.improve_kit(40)
	check(G.item_lane(other) == lane0 and G.item_tier(other) == 1, "and it keeps its lane and its tier while they work")


# ----------------------------------------------------------------------- C2, E1: the exotic's slot, and finished
func _slots() -> void:
	var ad := _fresh()
	_rich()
	G.owned_armors = ItemDB.ARMORS.keys()
	var xslot: String = G.build_xslot(ad)
	var xid := String(BuildAds.upgrade(ad)["id"])
	G.craft_for_ad(ad)
	var sets = G.stash.filter(func(it): return G.item_set(it) == "oven_mitts")
	var set_slots = sets.map(func(it): return G.item_slot(it))
	check(sets.size() == 5 and not set_slots.has(xslot) and not set_slots.has("nozzle"), "CRAFT WHAT I CAN: five set pieces, none in the exotic's slot (%s)" % str(set_slots))
	var exo = G.stash.filter(func(it): return String(it["base"]) == xid)
	check(exo.size() == 1 and G.item_lane(exo[0]) == String(ad["lanes"][xslot]), "the exotic is built on the build's lane for its slot (%s)" % (G.item_lane(exo[0]) if not exo.is_empty() else "none"))
	var plains = G.stash.filter(func(it): return G.item_set(it) == "" and not G._is_keystone(it) and not G.is_exotic(it) and G.item_tier(it) >= 1)
	check(plains.is_empty(), "no stand-in is built where the keystone or the exotic is built in the same go (%d plain parts)" % plains.size())
	var eq: Dictionary = G.plan_for_ad(ad)["eq"]
	check(String(G.find_item(int(eq[xslot])).get("base", "")) == xid and int(G._set_counts(eq).get("oven_mitts", 0)) == 5, "the build's kit: the exotic in its slot and five set pieces round it")
	# the hands put it on and bring it to the top
	G.set_kit_hands("swap")
	G.keep_cash = 0
	G.hands_dress()
	check(String(_worn(xslot).get("base", "")) == xid and G.is_exotic(_worn(xslot)), "the hands put the exotic on")
	check(G.ad_match_missing(ad).is_empty() or not G.ad_match_missing(ad).has(String(BuildAds.upgrade(ad)["name"])), "worn, it is not among what the kit lacks")
	check(G.tanks.size() == 1 and not G.ad_match_missing(ad).has(BuildAds.fuel_name(String(ad["fuels"][1]))), "E1: a one-tank chassis is not short of the build's second fuel (it lacks: %s)" % str(G.ad_match_missing(ad)))
	for i in 600:
		G.eightball_craft(ad)
		if (G.improve_kit(8) as Array).is_empty() and (G.eightball_craft(ad) as Array).is_empty():
			break
	G.hands_dress()
	var st: Dictionary = G.my_build_status()
	check(bool(st["done"]) and G.my_build_finished(), "raised to the top, MY BUILD is finished (%s)" % String(st["why"]).substr(0, 110))
	var x := _worn(xslot)
	check(int(x.get("quality", 0)) == 4 and G.temper_level(x) == Balance.TEMPER_MAX, "the exotic is Malevolent and tempered with the rest")
	# without the exotic it is not
	var keep: int = int(G.equipped[xslot])
	var plain: Dictionary = G.craft_lane(String(ad["lanes"][xslot]), 1)
	G.equipped[xslot] = int(plain["uid"])
	check(G.ad_match_missing(ad).has(String(BuildAds.upgrade(ad)["name"])), "E1: with a plain part in the exotic's slot the kit lacks the exotic by name")
	G.equipped[xslot] = keep
	# an old save: the set piece in the exotic's slot. The plan asks for the piece it is short of, and the kit keeps five on
	ad = _fresh()
	_rich()
	G.craft_for_ad(ad)
	var extra: Dictionary = _piece("oven_mitts_chassis")
	for it in G.stash.filter(func(i): return G.item_set(i) == "oven_mitts" and G.item_slot(i) == "igniter" or String(i["base"]) == xid):
		G.stash.erase(it)
	G._rev += 1
	check(G.build_role(extra, ad) == "", "an old save's set piece in the exotic's slot is not worked on")
	var p2: Array = G.eightball_craft_plan(ad).filter(func(s): return String(s["kind"]) == "set").map(func(s): return String(s["id"]))
	check(p2 == ["oven_mitts_igniter"], "the plan builds the piece the five are short of outside that slot (%s)" % str(p2))
	var eq2: Dictionary = G.plan_for_ad(ad)["eq"]
	check(int(G._set_counts(eq2).get("oven_mitts", 0)) == 5, "and meanwhile the kit keeps its five pieces on, the old one in the exotic's slot")


# ----------------------------------------------------------------------- B4: the Shoggoth remembers by build
func _memory() -> void:
	var ad := _fresh()
	_rich()
	var lo: Dictionary = G.compute_loadout()
	var sig0: String = G.kit_signature(lo)
	check(sig0.begins_with("b:") and sig0.split("|").size() == 3, "the memory's key is the build: its fuels, sets and keystone (%s)" % sig0)
	G.shog_learn(lo, 50.0, true)
	G.shog_held(lo, "outskirts", 9.0, true)
	check(G.shog_rate(lo) > 0.0 and not G.remote_auto_cold(), "a boss beaten: the Shoggoth knows the build")
	# two set pieces: a set is named, and the memory comes along
	for pid in ["oven_mitts_line", "oven_mitts_pump"]:
		var it: Dictionary = _piece(pid)
		G.equipped[G.item_slot(it)] = int(it["uid"])
	var lo2: Dictionary = G.compute_loadout()
	var sig2: String = G.kit_signature(lo2)
	check(sig2 != sig0 and sig2.contains("oven_mitts"), "two pieces on: the key names the set (%s)" % sig2)
	check(G.shog_rate(lo2) > 0.0 and G.shog_hold(lo2, "outskirts") == 9.0, "and the Shoggoth still knows what it learned with fewer pieces")
	G.shog_learn(lo2, 60.0, true)
	check(G.shog_mem.has(sig2) and float(G.shog_mem[sig2]["hold"].get("outskirts", -1.0)) == 9.0, "its own entry starts from the old one")
	# a third piece, a tier and a mutation are the same build
	var p3: Dictionary = _piece("oven_mitts_filter")
	G.equipped["filter"] = int(p3["uid"])
	p3["tier"] = 3
	p3["behavior"] = String(ItemDB.BEHAVIORS.keys()[0]) if "BEHAVIORS" in ItemDB else ""
	check(G.kit_signature(G.compute_loadout()) == sig2, "a third piece, a tier or a mutation does not make a new build")
	# the keystone names it again, and it takes the memory over
	var key: Dictionary = G.craft_keystone(BuildAds.key_id(ad))
	G.equipped[BuildAds.key_slot(ad)] = int(key["uid"])
	var lo4: Dictionary = G.compute_loadout()
	check(G.kit_signature(lo4) != sig2 and G.shog_rate(lo4) > 0.0, "with its keystone on it is the same build with more: the memory comes along")
	# a save from before
	G.shog_mem = {"lard|oven_mitts3|feeding_frenzy,quick": {"c": 0.4, "n": 3, "died": {}, "hold": {"rust_flats": 12.0}, "at": 5},
		"lard|oven_mitts5|feeding_frenzy": {"c": 0.6, "n": 9, "died": {}, "hold": {"rust_flats": 20.0}, "at": 9}}
	G._shog_migrate()
	check(G.shog_mem.size() == 1 and G.shog_mem.has("b:lard|oven_mitts|") and float(G.shog_mem["b:lard|oven_mitts|"]["hold"]["rust_flats"]) == 20.0,
		"an old save's memory is kept under the build's key, the kit flown last (%s)" % str(G.shog_mem.keys()))


# ----------------------------------------------------------------------- B5: only what a run can reach
func _reach() -> void:
	var ad := _fresh()
	G.set_remote(true)
	G.remote_truck = -1.0
	var first := BossDB.next_beat(0)
	check(first > 0 and G.remote_auto_cold() and G.remote_auto_trigger("outskirts") < float(first) and not G.truck_meets_boss("outskirts"),
		"a starter kit on AUTO leaves at threat %.1f, before the first boss at %d" % [G.remote_auto_trigger("outskirts"), first])
	# everything but what a boss drops is in hand, and the stills are built
	G.grant_named(100000)
	for k in G.named.keys():
		if RecipeDB.family(String(k)) in ["trophy", "rare"]:
			G.named.erase(k)
	for f in ad["fuels"]:
		if not G.still_blueprints.has(f):
			G.still_blueprints.append(f)
	G._rev += 1
	var plan: Array = G.ad_plan(ad)
	var boss_steps = plan.filter(func(s): return String(s["kind"]) == "material" and RecipeDB.family(String(s.get("mat", ""))) in ["trophy", "rare"])
	check(not boss_steps.is_empty() and boss_steps.all(func(s): return G.step_out_of_reach(s) != ""), "what only a boss drops is out of reach (%d steps: %s)" % [boss_steps.size(), G.step_out_of_reach(boss_steps[0]) if not boss_steps.is_empty() else ""])
	var nx: Dictionary = G.ad_next_step(ad)
	var mat := String((plan[int(nx["step"])] as Dictionary).get("mat", "")) if int(nx.get("step", -1)) >= 0 else ""
	check(not (RecipeDB.family(mat) in ["trophy", "rare"]) and not (nx.get("waits", []) as Array).is_empty(), "the 8-Ball's run is not for them (step %d, waits %s)" % [int(nx.get("step", -1)), str(nx.get("waits", []))])
	# with every other piece built and only boss drops to bring, its line says what it waits on
	_rich()
	for k in G.named.keys():
		if RecipeDB.family(String(k)) in ["trophy", "rare"]:
			G.named.erase(k)
	G.craft_for_ad(ad)
	G.remote_truck = 3.0                     # (the truck called at threat 3: before the boss, whatever the kit)
	G._rev += 1
	var gp: Dictionary = G.goal_plan(G.orders()[0])
	check(not G.truck_meets_boss("outskirts") and gp.has("dest") and String(gp.get("why", "")).contains("waiting on the first boss"), "and its line says what it waits on: %s" % String(gp.get("why", gp.get("blocked", "?"))).substr(0, 200))
	G.remote_truck = -1.0
	# with the truck staying, they are in reach again
	G.remote_truck = 0.0
	check(G.truck_meets_boss("outskirts") and boss_steps.all(func(s): return G.step_out_of_reach(s) == ""), "with the truck on ONLY WHEN HURT a boss drop is in reach")
	G.remote_truck = -1.0
	G.set_remote(false)
	check(G.truck_meets_boss("outskirts"), "and with your own hands on the gun")
	G.set_remote(true)
	var lo: Dictionary = G.compute_loadout()
	G.shog_learn(lo, 50.0, true)
	check(G.truck_meets_boss("outskirts"), "and on AUTO once the Shoggoth has beaten a boss with the build")
	# a still blueprint's threat the kit does not hold
	var fry := _fresh("deep_fryer_fryer")
	G.set_remote(true)
	G.remote_truck = -1.0
	var bp: Dictionary = FuelDB.FUELS["fuel_fryer"]["blueprint"]
	var fuel_step := {"kind": "fuel", "fuel": "fuel_fryer", "dest": String(bp["dest"]), "done": false, "farm": true}
	check(int(bp["threat"]) >= 8 and G.step_out_of_reach(fuel_step).contains("still blueprint"), "the Fryer Oil blueprint's threat %d is out of a starter kit's reach: %s" % [int(bp["threat"]), G.step_out_of_reach(fuel_step)])
	check(fry["fuels"][0] == "fuel_fryer", "(Fry Station burns Fryer Oil)")


# ----------------------------------------------------------------------- E2: the card, the milestone, the loadout, depth
func _finish() -> void:
	var ad := _fresh()
	_rich()
	G.owned_armors = ItemDB.ARMORS.keys()
	G.set_kit_hands("swap")
	G.keep_cash = 0
	G.stats["play_time"] = 3600.0 * 5.0
	check(float((G.stats["build_since"] as Dictionary).get(AD, -1.0)) == 0.0, "the build's clock starts when it becomes MY BUILD")
	for d in WorldDB.DEST_ORDER:
		if G.dest_unlocked(d):
			G.best_threat_at[d] = 12
	G.best_threat_at["outskirts"] = 31
	G.craft_for_ad(ad)
	G.hands_dress()
	for i in 600:
		G.eightball_craft(ad)
		if (G.improve_kit(8) as Array).is_empty() and (G.eightball_craft(ad) as Array).is_empty():
			break
	G.hands_dress()
	G.named = {}                             # (nothing a run could bring is short: the bill is paid)
	G.grant_named(100000)
	G._rev += 1
	check(G.my_build_finished(), "the build is finished (%s)" % String(G.my_build_status()["why"]).substr(0, 100))
	_told.clear()
	G.finished_cards.clear()
	var loadouts0: int = G.loadouts.size()
	G.eightball["done_told"] = ""
	G._my_build_done_check()
	check(G.finished_cards.size() == 1 and String(G.finished_cards[0]["product"]) == String(ad["product"]) and float(G.finished_cards[0]["hours"]) == 5.0 and int(G.finished_cards[0]["best"]) == 40,
		"a card for the Smokehouse: the build, 5.0 hours, best threat 40 (%s)" % str(G.finished_cards))
	check((G.stats["milestones"] as Dictionary).has("finished_" + AD) and (G.stats["finished"] as Dictionary).has(AD), "the journal's milestone and this truck's record")
	check(G.loadouts.size() >= loadouts0 and G.loadouts.any(func(l): return (l.get("parts", {}) as Dictionary) == G.equipped or l.has("order")), "the finished kit is kept as a loadout")
	check(_told.any(func(t): return String(t).contains("FLIES IT FOR DEPTH")), "with nothing below it the 8-Ball says it flies for depth")
	G._my_build_done_check()
	check(G.finished_cards.size() == 1, "one card a build")
	var p: Dictionary = G.goal_plan(G.orders()[0])
	check(String(p.get("dest", "")) == "outskirts" and String(p.get("why", "")).contains("for depth") and String(p.get("why", "")).contains("31"), "its runs go where it has been deepest (%s: %s)" % [String(p.get("dest", "?")), String(p.get("why", "?"))])
	# the card on the Smokehouse
	var hub = (load("res://scenes/hub.tscn") as PackedScene).instantiate()
	add_child(hub)
	var card = hub.find_child("FinishedCard", true, false)
	var text := ""
	if card != null:
		for l in card.find_children("*", "Label", true, false):
			text += (l as Label).text + "\n"
	check(card != null and text.contains("MY BUILD IS FINISHED") and text.contains("5.0 HOURS") and text.contains("BEST THREAT 40") and G.finished_cards.is_empty(), "the Smokehouse shows it: %s" % text.replace("\n", " / ").substr(0, 150))
	hub.queue_free()
	# a save keeps the record
	G.autosave = true
	G.save_game()
	G.autosave = false
	G.new_game()
	G.load_game()
	check((G.stats.get("finished", {}) as Dictionary).has(AD) and (G.stats.get("build_since", {}) as Dictionary).has(AD), "a save keeps what was finished and when each build was taken up")


# ----------------------------------------------------------------------- F1, F3
func _leftovers() -> void:
	G.new_game()
	var om: Dictionary = SetDB.SETS["oven_mitts"]["bonus"][3]
	check(float((om["mechanics"] as Dictionary).get("om_boss", 0.0)) == 0.2 and String(om["text"]).contains("one bite in five"), "F1: a boss carrying COOKED stacks misses one bite in five")
	var br := BuildAds.get_ad("boiler_room_hooch")
	check(String(br["product"]) == "Boiler Room Redline" and BuildAds.key_id(br) == "feeding_frenzy" and String(br["upgrade"]["exotic"]) == "exo_hooch_pump_2"
		and br["fuels"] == ["fuel_hooch", "fuel_lard"] and String(br["lanes"]["pump"]) == "siphon" and String(br["lanes"]["filter"]) == "catalyst",
		"F3: Boiler Room Hooch's new kit, sold as Boiler Room Redline")
	check(G.build_xslot(br) == "pump" and BuildAds.key_slot(br) == "nozzle", "its exotic on the pump, its keystone on the nozzle")
	var wh: String = str(SetDB.SETS["whole_hog"]["bonus"])
	check(wh.contains("trophy"), "F2: Whole Hog's fourth bonus stays a trophy a boss")
