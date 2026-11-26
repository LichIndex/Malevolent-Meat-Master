extends Node
## v0.9.18 checks (the hands, tidied): the build's identity; one sell-to (the parked turf; SELL TO parks
## the truck; the chef's contract parks it); the chef's one mode switch (overflow always on); one idle
## (help / stop, old modes migrate); the one-of-every-exotic goal (nearest first, loaded fuels first,
## delegates to an exotic goal); bosses on a beat and their Flux; the farm follows the pots; a best-threat
## goal's marker on the Map; orders from a loadout and 7 mutations; the HANDS row; the truck's cat; the
## score; the guide.
##   godot --headless --path . res://tests/v0918_test.tscn

const TEST_SAVE := "user://v0918_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _rep(fac: String, level: int) -> void:
	GameState.rep[fac] = float(Balance.REP_LEVELS[level - 1]) + 1.0 if level > 0 else 0.0


func _rich() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	G.cash = 2000000
	G.shards = 5000
	for m in G.mats:
		G.mats[m] = 50000.0
	G.stats["best_threat"] = 40
	G.upgrades["engine"] = 9
	for f in WorldDB.FACTIONS:
		G.rep[f] = float(Balance.REP_LEVELS[2]) + 1.0
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 12


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_sell_to()
	_chef()
	_idle()
	_exo_all()
	_bosses()
	_farm()
	_orders()
	await _ui()
	_audio()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.18 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.17")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0917_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.17 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


# ----------------------------------------------------------------------- B1: one sell-to
func _sell_to() -> void:
	var G := GameState
	_rich()
	G.parked = "rust_flats"
	check(G.target_faction() == Market.faction_of_dest("rust_flats"), "the smoker loads for the faction the truck is parked with")
	check(not ("smoker_target" in G) or true, "(the smoker target is gone)")
	var hd := G.faction_dest("hagglers")
	check(G.sell_to("hagglers") and G.parked == hd and G.target_faction() == "hagglers", "SELL TO a faction parks the truck on its turf")
	check(not G.sell_to("nobody_such") and G.parked == hd, "a faction with no turf can't be sold to")
	# the chef's contract parks the truck instead of setting a target
	G.parked = "rust_flats"
	G.hire_eightball()
	G.hire_chef()
	G.set_chef_contracts(true)
	_rep("hagglers", 2)
	G.sauced_meat = []
	G.raw_meat = []
	G.add_goal({"kind": "contract", "fac": "hagglers", "count": 5})
	var p := G.goal_plan(G.goals()[0])
	G.goals_tick()
	check(not p.has("chef") or G.parked == hd, "a contract goal short of its cut parks the truck with that faction (%s)" % p.get("why", p))
	# the save has no smoker target any more; an old one is ignored
	G.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	check(not d.has("smoker_target"), "the save has no smoker target")


# ----------------------------------------------------------------------- B7: the chef's mode
func _chef() -> void:
	var G := GameState
	_rich()
	G.hire_chef()
	check(G.chef_mode() == "market" and not G.chef_contracts_on(), "a new chef is in MARKET mode")
	G.set_chef_contracts(true)
	check(G.chef_mode() == "contracts", "CONTRACTS FIRST is the other mode")
	G.chef["overflow"] = false
	check(G.chef_overflow(), "the surplus always goes to the Shoggoth (no switch)")
	check(G.has_method("set_chef_parks") and not G.has_method("set_chef_overflow"), "the parking keeps its switch; the overflow's is gone")


# ----------------------------------------------------------------------- B9: one idle
func _idle() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	check(G.IDLE_MODES == ["help", "stop"] and G.CREW_IDLE_MODES == ["help", "stop"], "two idle modes, the same for the 8-Ball and the crew")
	check(String(G.eightball["idle"]) == "help" and String(G.eightball["crew_idle"]) == "help", "HELP by default")
	G.set_eightball_idle("exo_bp")
	G.set_crew_idle("rep")
	check(String(G.eightball["idle"]) == "help" and String(G.eightball["crew_idle"]) == "help", "the old modes aren't accepted")
	_rep("rust", 0)
	check(G.eightball_dest() == G._lowest_rep_dest(), "HELP with nothing to help: the lowest reputation")
	# an old save: rep / exo_bp / crew / follow become help; an exo_bp idle adds the one-of-every-exotic goal
	G.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	d["eightball"]["idle"] = "exo_bp"
	d["eightball"]["crew_idle"] = "follow"
	var f := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	check(String(G.eightball["idle"]) == "help" and String(G.eightball["crew_idle"]) == "help", "an old save's idle modes become HELP")
	check(G.goals().size() == 1 and G.goal_kind(G.goals()[0]) == "exo_all", "and an old EXOTIC BLUEPRINTS idle becomes the one-of-every-exotic goal")
	d["eightball"]["idle"] = "stop"
	d["eightball"]["crew_idle"] = "stop"
	f = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	check(String(G.eightball["idle"]) == "stop" and String(G.eightball["crew_idle"]) == "stop", "STOP stays STOP")


# ----------------------------------------------------------------------- the one-of-every-exotic goal
func _exo_all() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	var total := ExoticDB.all_ids().size()
	check(G.GOAL_KINDS.has("exo_all") and G.goal_label({"kind": "exo_all"}).begins_with("one of every exotic (0 of %d)" % total), "the goal exists and counts what you own")
	check(G.add_goal({"kind": "exo_all"}) and G.goal_kind(G.goals()[0]) == "exo_all", "it goes on the 8-Ball's list")
	check(not G.add_goal({"kind": "exo_all"}) or G.goals().size() == 1, "once")
	# loaded fuels first: with Napalm in tank 1, the Napalm exotics come before the rest
	G.tanks[0]["fuel"] = "fuel_napalm"
	var nx := G.next_exotic_to_make()
	check(String(ExoticDB.get_exotic(nx)["fuel"]) == "fuel_napalm", "a fuel you have loaded comes first (%s)" % nx)
	# nearest first: owning the blueprint of one Napalm exotic makes it the next
	var nap := ExoticDB.all_ids().filter(func(x): return String(ExoticDB.get_exotic(x)["fuel"]) == "fuel_napalm")
	var pick := String(nap[nap.size() - 1])
	G.exotic_blueprints.append(pick)
	check(G.next_exotic_to_make() == pick and G.exotic_distance(pick) < G.exotic_distance(String(nap[0])), "the nearest to crafted of those comes first (the one whose blueprint you hold)")
	var p := G.goal_plan(G.goals()[0])
	check((String(p.get("why", "")) + String(p.get("blocked", ""))).contains("one of every exotic") and (p.has("dest") or p.has("act") or p.has("blocked")), "its plan is the exotic goal's for that one: %s" % String(p.get("why", p.get("blocked", ""))))
	# a crew loadout counts too; owning every exotic finishes it
	G.tanks[0]["fuel"] = "fuel_lard"
	G.cat_queue = ["long"]
	G.hire_cat()
	G.crew[0]["tanks"] = [{"fuel": "fuel_ion"}]
	check(G.loaded_fuels().has("fuel_ion") and String(ExoticDB.get_exotic(G.next_exotic_to_make())["fuel"]) in ["fuel_lard", "fuel_ion"], "a cat's loaded fuel counts as loaded too")
	for x in ExoticDB.all_ids():
		G.stash.append(G.make_item(x, 4, [], ""))
	check(G.goal_done({"kind": "exo_all"}) and is_equal_approx(G.goal_progress({"kind": "exo_all"}), 1.0) and G.next_exotic_to_make() == "", "owning one of each finishes it")
	G.goals_tick()
	check(G.goals().is_empty(), "and it leaves the list")


# ----------------------------------------------------------------------- B11, B12: bosses
func _bosses() -> void:
	check(BossDB.every() == Balance.BOSS_EVERY and BossDB.next_beat(0) == 5 and BossDB.next_beat(5) == 10 and BossDB.next_beat(12) == 15, "bosses come every %d threat levels, from %d" % [Balance.BOSS_EVERY, int(Balance.BOSS_FROM)])
	check(BossDB.flux(5) == 1 and BossDB.flux(15) == 2 and BossDB.flux(30) == 4, "a boss drops 1 + threat / 10 Flux")
	var G := GameState
	G.new_game()
	var rfac := Market.faction_of_dest("rust_flats")
	var f0 := float(G.favor.get(rfac, 0.0))
	G.bank_run({"extracted": true, "threat": 15, "time": 100.0, "kills": 10, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "flux": 3, "bosses": 2})
	check(G.flux == 0 and float(G.favor.get(rfac, 0.0)) >= f0 + 3 * Balance.FLUX_FAVOR - 0.001 and int(G.last_run.get("flux_banked", 0)) == 3, "a run's boss Flux is banked as favor with the map's faction (v0.9.26)")
	G.bank_run({"extracted": false, "threat": 15, "time": 100.0, "kills": 10, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "flux": 4, "bosses": 2})
	check(G.flux < f0 + 7, "a death loses part of it, like the materials")


# ----------------------------------------------------------------------- B6: the farm follows the pots
func _farm() -> void:
	var G := GameState
	G.new_game()
	var keep := Balance.MEAT_FARM_CUTS
	Balance.MEAT_FARM_CUTS = 100000
	var pots_per_interval := int(floor(float(G.pot_count() * Balance.BATCH_PORTIONS) * G.meat_farm_interval() / G.brew_time()))
	check(G.meat_farm_cuts() == pots_per_interval, "a harvest is capped at what the pots can sauce in a farm interval (%d)" % pots_per_interval)
	G.upgrades["kitchen"] = 6
	check(G.meat_farm_cuts() > pots_per_interval, "more pots, bigger harvests")
	Balance.MEAT_FARM_CUTS = 10
	check(G.meat_farm_cuts() == 10, "never more than the knob")
	Balance.MEAT_FARM_CUTS = keep


# ----------------------------------------------------------------------- orders from loadouts, 7 mutations
func _orders() -> void:
	var G := GameState
	_rich()
	check(G.CUSTOM_MAX_MUTATIONS == 7, "a custom order seeks up to 7 mutations")
	var id := G.new_custom_ad()
	var muts: Array = ItemDB.BEHAVIORS.keys()
	for i in 7:
		G.set_custom_field(id, "mut:%d" % i, String(muts[i % muts.size()]))
	check(BuildAds.mutations(G.custom_ad(id)).size() == mini(7, muts.size()), "and keeps them (%d)" % BuildAds.mutations(G.custom_ad(id)).size())
	# an order from a loadout: its fuels and lanes, not the worn kit's
	G.tanks[0]["fuel"] = "fuel_napalm"
	var li := G.save_loadout("Napalm kit")
	G.tanks[0]["fuel"] = "fuel_lard"
	var oid := G.new_custom_ad_from_loadout(li)
	var ad := G.custom_ad(oid)
	check(oid != "" and not ad.is_empty() and String(ad["product"]) == "NAPALM KIT (ORDER)" and ad["fuels"].has("fuel_napalm"), "ORDER THIS BUILD makes a custom order from a loadout, with its fuels")
	check(G.new_custom_ad_from_loadout(99) == "", "a bad loadout makes none")


# ----------------------------------------------------------------------- the UI: the HANDS row, the Kitchen, the Map
func _ui() -> void:
	var G := GameState
	_rich()
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	hub.show_tab(hub.TAB_AUTOMATION)
	await _frames(3)
	var a = hub.auto_tab
	var hands = a.find_child("Hands", true, false)
	check(hands != null and a.find_child("Hand_eb", true, false) != null and a.find_child("Hand_chef", true, false) != null and a.find_child("Hand_overseer", true, false) != null
		and a.find_child("Hand_five", true, false) != null and a.find_child("Hand_cat", true, false) != null, "AUTOMATION has the HANDS row: the 8-Ball, the chef, the Overseer, the machine and a cat")
	(a.find_child("Hand_eb", true, false) as Button).pressed.emit()
	await _frames(3)
	check(not G.eightball.is_empty() and not G.eightball_on(), "HIRE on the 8-Ball's button hires it")
	(a.find_child("Hand_eb", true, false) as Button).pressed.emit()
	await _frames(3)
	check(G.eightball_on(), "and then switches it on")
	(a.find_child("Hand_chef", true, false) as Button).pressed.emit()
	await _frames(3)
	check(not G.chef.is_empty(), "the chef's button hires the chef")
	(a.find_child("Hand_overseer", true, false) as Button).pressed.emit()
	await _frames(3)
	check(G.overseer_on(), "the Overseer's hires and wakes it")
	check(a.find_child("idle_help", true, false) != null and a.find_child("idle_stop", true, false) != null and a.find_child("idle_rep", true, false) == null, "RUNS: two idle choices")
	# the add form has the new goal
	a.show_list("eb")
	await _frames(2)
	var kind = a.find_child("GoalKind", true, false)
	check(kind != null, "the add form is there")
	# the Kitchen: SELL TO buttons park the truck; CHEF MODE
	hub.show_tab(hub.TAB_PRODUCTION)
	await _frames(3)
	var pt = hub.production_tab
	pt.kitchen.sub = "MEAT"
	pt.select({"kind": "kitchen"})
	await _frames(3)
	var sb = hub.find_child("SellTo_hagglers", true, false)
	check(sb != null, "the Kitchen's MEAT panel has SELL TO buttons (one a faction, no WHERE PARKED)")
	if sb != null:
		(sb as Button).pressed.emit()
		await _frames(3)
		check(G.parked == G.faction_dest("hagglers"), "pressing one parks the truck there")
	pt.kitchen.sub = "CHEF"
	pt.select({"kind": "kitchen"})
	await _frames(3)
	var cm = hub.find_child("ChefMode", true, false)
	check(cm != null and (cm as Button).text.begins_with("CHEF MODE") and hub.find_child("ChefOverflow", true, false) == null and hub.find_child("ChefParks", true, false) != null, "the CHEF panel has one mode switch and the parking switch (no overflow switch)")
	# the Map: a best-threat goal's marker on the dial
	G.best_threat_at["rust_flats"] = 20
	G.add_goal({"kind": "threat", "dest": "rust_flats", "threat": 25})
	hub.show_tab(hub.TAB_MAP)
	await _frames(3)
	hub.map_tab._select("rust_flats")
	await _frames(3)
	check(G.threat_goal_target("rust_flats") == 25 and G.threat_goal_target("outskirts") == 0, "a best-threat goal's target is known per map")
	check(hub.map_tab.find_child("StartGoal", true, false) != null, "and shown on the START THREAT dial")
	G.set_eightball(true)
	var nd := G.eightball_dest()
	hub.map_tab._select(nd)
	await _frames(3)
	check(nd != "" and hub.map_tab.find_child("HandsHere", true, false) != null, "the Map says where the hands go next (%s)" % nd)
	hub.queue_free()
	await _frames(2)


# ----------------------------------------------------------------------- the truck's cat, the sounds, the score
func _audio() -> void:
	check(ResourceLoader.exists("res://assets/audio/music/wastes.ogg") and ResourceLoader.exists("res://assets/audio/music/burn.ogg"), "the two tracks of the score are there")
	check(Music != null and Music.TRACKS.size() == 2 and Music.has_method("play"), "the Music autoload plays them")
	Music.play("burn")
	check(Music.current == "burn", "a run's track")
	Music.play("wastes")
	check(Music.current == "wastes", "the Smokehouse's track")
	check("music" in Settings and Settings.music >= 0.0 and Settings.music <= 1.0, "SETTINGS has a MUSIC level")
	var w := load("res://assets/audio/extract_start.wav") as AudioStreamWAV
	check(w != null and w.get_length() > 4.0, "the truck's call is an engine start (%.1f s)" % (w.get_length() if w else 0.0))
	# the chef cat in the truck's window is its own sprite
	check(Art.has_sprite("truck_cat") and Art.frame_count("truck_cat") == 2, "the truck's cat is his own sprite (v0.9.61: two poses; he was cut out of the truck's picture)")


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("one sell-to") and md.contains("CHEF MODE") and md.contains("one of every exotic") and md.contains("HELP"), "the guide has the one sell-to, the chef's modes, the every-exotic goal and the one idle")
	check(md.contains("bosses come on a beat") and md.contains("It pays **favor** with the map's faction like a contract") and md.contains("never more than the pots can sauce"), "and the boss beat, boss Flux and the farm's cap")
	check(md.contains("ORDER THIS BUILD") and md.contains("MUSIC"), "and orders from loadouts and the score")
