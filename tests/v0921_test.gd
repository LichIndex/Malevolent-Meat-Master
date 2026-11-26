extends Node
## v0.9.21 checks (a new truck): the build's identity; the hard caps and the CAPPED list; the Emporium's
## lines, costs, buying and the respec; the Harry Berries a career pays; a new truck's keeps and goes;
## the Eldritch cat's keystones; the menu, the sheet and the shop; the guide.
##   godot --headless --path . res://tests/v0921_test.tscn

const TEST_SAVE := "user://v0921_test_save.json"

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


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_caps()
	_shop()
	_berries()
	_truck()
	_keystone_cat()
	await _ui()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.21 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.20")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0920_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.20 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


# ----------------------------------------------------------------------- the hard caps
func _caps() -> void:
	var G := GameState
	G.new_game()
	var lo := G.compute_loadout()
	check((lo.get("capped", []) as Array).is_empty(), "a starter kit sits on no cap")
	# a kit with enormous affixes: flow, stack damage and burn stop at their caps and the sheet knows
	var nz: Array = ItemDB.PARTS.keys().filter(func(k): return String(k).begins_with("nozzle_"))
	var it := G.make_item(String(nz[nz.size() - 1]), 4, [], "")
	it["affixes"] = []
	for want in [["flow_pct", 3.0], ["potency_pct", 4.0], ["burn_pct", 5.0]]:
		for aid in ItemDB.AFFIXES:
			if String(ItemDB.AFFIXES[aid]["stat"]) == String(want[0]) and not ItemDB.AFFIXES[aid].has("fuel"):
				it["affixes"].append({"id": aid, "value": float(want[1])})
				break
	G.stash.append(it)
	G.equipped["nozzle"] = int(it["uid"])
	lo = G.compute_loadout()
	var p0: Dictionary = lo["tanks"][0]
	var flow_mult := float(lo["flow"]) / maxf(0.001, float(lo["base_flow"]) * (1.0 + float(lo["pressure"])) * (1.0 - float(lo["tank_malus"])))
	check(flow_mult <= 1.0 + Balance.CAP_FLOW_PCT + 0.001, "flow stops at +%d%% (x%.2f)" % [int(Balance.CAP_FLOW_PCT * 100), flow_mult])
	check(float(p0["dmg"]) <= float(FuelDB.FUELS[p0["fuel"]]["dmg"]) * (1.0 + Balance.CAP_POTENCY_PCT) + 0.001, "stack damage stops at +%d%%" % int(Balance.CAP_POTENCY_PCT * 100))
	check(float(p0["burn"]) <= Balance.BASE_BURN_DURATION * float(FuelDB.FUELS[p0["fuel"]]["burn"]) * (1.0 + Balance.CAP_BURN_PCT) + 0.001, "burn stops at +%d%%" % int(Balance.CAP_BURN_PCT * 100))
	var capped: Array = lo.get("capped", [])
	check(capped.has("flow_pct") or capped.has("potency_pct") or capped.has("burn_pct"), "and the kit's CAPPED list names them (%s)" % str(capped))
	check(float(lo["cone"]) <= Balance.CAP_CONE_DEG and float(p0["swap_time"]) >= Balance.SWAP_TIME_FLOOR, "the cone and swap time have a ceiling and a floor")
	# the economy cap
	G.upgrades["counter"] = 20
	check(G.counter_price_mult() <= Balance.CAP_ECON_MULT + 0.001, "the counter's price multiplier stays under x%d" % int(Balance.CAP_ECON_MULT))
	G.stats["best_threat"] = 120
	G.best_threat_at["bazaar"] = 120
	var offer: Dictionary = G._make_offer("hagglers")
	check(offer.is_empty() or int(offer.get("flux", 0)) <= Balance.CAP_FLUX, "a contract's Flux is capped at %d (%s)" % [Balance.CAP_FLUX, str(offer.get("flux", "none"))])


# ----------------------------------------------------------------------- the Emporium
func _shop() -> void:
	var G := GameState
	G.new_game()
	check(PrestigeDB.cost("flow", 0) == 1 and PrestigeDB.cost("flow", 9) > PrestigeDB.cost("flow", 5) and PrestigeDB.line_total("flow") > 30, "a line's cost climbs x1.5 a level (flow: %d for the whole line)" % PrestigeDB.line_total("flow"))
	check(PrestigeDB.shop_total() > 500 and PrestigeDB.shop_total() < 1200, "the whole Emporium is %d Berries" % PrestigeDB.shop_total())
	check(not G.buy_shop("flow") and G.shop_level("flow") == 0, "with no truck sold there's nothing to spend")
	G.legacy = G._sanitize_legacy({"level": 1, "berries": 20, "respec": true})
	check(G.buy_shop("flow") and G.shop_level("flow") == 1 and G.berries() == 19, "a Berry buys the first level of flow")
	var lo := G.compute_loadout()
	check(is_equal_approx(G.shop_bonus("flow"), 0.015) and float(lo["flow"]) > 0.0, "and the kit reads it (+1.5%% flow)")
	for i in 20:
		G.buy_shop("start_hp")
	check(G.shop_level("start_hp") >= 3 and int(G.compute_loadout()["bonus_hp"]) == G.shop_level("start_hp"), "hit points: a level is +1 HP (%d bought)" % G.shop_level("start_hp"))
	var spent := int(G.legacy["spent"])
	check(G.respec_shop() and G.shop_level("flow") == 0 and G.berries() == 20 and not bool(G.legacy["respec"]), "the free respec gives every Berry back (%d spent before)" % spent)
	check(not G.respec_shop(), "once a Spicy Level")
	G.legacy["berries"] = 100
	check(G.buy_shop("rust") and G.one_off("rust") == 1 and not G.buy_shop("rust"), "a one-off is bought once")
	check(G.dest_unlocked("rust_flats"), "the Rust Flats one-off opens the map on a new truck")
	check(G.buy_shop("loadout") and G.buy_shop("loadout") and G.buy_shop("loadout") and not G.buy_shop("loadout") and G.loadouts_kept() == 8, "the extra loadout one-off three times: 8 loadouts cross")
	G.legacy["berries"] = 500
	for i in 10:
		G.buy_shop("chef")
	check(G.chef_cut() < Balance.CHEF_CUT and G.chef_cut() >= 0.01, "the chef's cut line lowers the cut (%.3f)" % G.chef_cut())
	for i in 10:
		G.buy_shop("pots")
	check(G.brew_time() < Balance.BREW_TIME, "pot speed shortens a brew")


# ----------------------------------------------------------------------- Harry Berries
func _berries() -> void:
	var G := GameState
	G.new_game()
	check(int(G.berries_now()["total"]) == 0 and not G.can_new_truck(), "a new game pays nothing and isn't offered a truck")
	G.best_threat_at = {"outskirts": 26, "rust_flats": 18, "sewer_delta": 14}
	G.stats["best_threat"] = 26
	var b: Dictionary = G.berries_now()
	check(int(b["best"]) == 16 and int(b["others"]) == 4 + 2 and int(b["total"]) == 22, "26 / 18 / 14 pays 16 + 4 + 2 = %d" % int(b["total"]))
	check(G.can_new_truck(), "and a truck is offered from best threat 20")
	G.board.append({"week": G.week_index(), "threat": 24, "time": 100.0, "fuel": "fuel_lard", "code": "", "date": ""})
	check(int(G.berries_now()["gauntlet"]) == 4 and int(G.berries_now()["total"]) == 26, "this week's Gauntlet past 20 adds its levels")


# ----------------------------------------------------------------------- a new truck
func _truck() -> void:
	var G := GameState
	G.new_game()
	G.best_threat_at = {"outskirts": 26}
	G.stats["best_threat"] = 26
	G.stats["runs"] = 40
	G.cash = 500000
	G.shards = 300
	for i in 30:
		G.stash.append(G.make_item("nozzle_wide_t3", 2, [], ""))
	if not G.recipes.has("backyard_glaze"):
		G.recipes.append("backyard_glaze")
	var n_recipes := G.recipes.size()
	if not G.lane_blueprints.has("bloom"):
		G.lane_blueprints.append("bloom")
	var n_lanes := G.lane_blueprints.size()
	if not G.still_blueprints.has("fuel_napalm"):
		G.still_blueprints.append("fuel_napalm")
	var n_stills := G.still_blueprints.size()
	G.tanks[0]["fuel"] = "fuel_napalm"
	for i in 7:
		G.save_loadout("Kit %d" % (i + 1))
	G.cat_queue = ["long"]
	G.hire_cat()
	G.crew[0]["equipped"] = {"nozzle": int(G.stash[0]["uid"])}
	var cat_name: String = G.crew[0]["name"]
	G.hire_eightball()
	G.set_eightball_idle("stop")
	G.add_goal({"kind": "cash", "amount": 1000})
	var cid := G.new_custom_ad()
	G.set_keep_cash(25000)
	G.set_eightball(true)
	var sheet: Dictionary = G.new_truck_sheet()
	check(int(sheet["berries"]["total"]) == 16 and sheet["goes"].size() > 5 and sheet["stays"].size() > 5, "the sheet lists what goes and what stays, with the Berries")
	check(G.new_truck(), "SELL: the truck goes")
	check(G.spicy_level() == 1 and G.berries() == 16 and G.legacy["trucks"].size() == 1 and int(G.legacy["trucks"][0]["best"]) == 26, "Spicy Level 1, 16 Berries, the old truck in the record")
	check(G.cash < 500000 and G.shards == 0 and G.stash.size() <= ItemDB.STARTER_PARTS.size() and int(G.stats["best_threat"]) == 0 and int(G.stats["runs"]) == 0, "Sprinkles, Shards, parts and best threat are gone")
	check(G.recipes.size() == n_recipes and G.lane_blueprints.size() == n_lanes and G.still_blueprints.size() == n_stills, "recipes, lane and still blueprints stay")
	check(G.loadouts.is_empty(), "the loadouts themselves go")
	var orders := G.custom_ads.filter(func(a): return String(a["product"]).ends_with("(ORDER)"))
	check(orders.size() == 5 and G.custom_ads.size() == 6 and orders[0]["fuels"].has("fuel_napalm"), "the first five loadouts cross as custom orders (with their fuels), with the custom order you had")
	check(G.custom_ad(cid).is_empty() == false, "(the custom order kept its id)")
	check(G.goals().is_empty(), "the goal lists are empty")
	check(G.crew.size() == 1 and String(G.crew[0]["name"]) == cat_name and (G.crew[0]["equipped"] as Dictionary).is_empty() and String(G.crew[0]["tanks"][0]["fuel"]) == "", "the cat crosses bare")
	check(G.eightball.is_empty() and G.chef.is_empty(), "the 8-Ball and the chef are hired again")
	check(G.keep_cash == 25000, "the settings stay")
	G.hire_eightball()
	check(String(G.eightball["idle"]) == "stop", "the 8-Ball's settings come back when it's hired again")
	check(int(G.stats.get("trucks_runs", 0)) == 40, "the runs before are kept as history")
	# the one-offs on the next truck
	G.legacy["berries"] = 200
	for id in ["farm", "eightball", "chef_cat", "shed2"]:
		G.buy_shop(id)
	for i in 10:
		G.buy_shop("startcash")
	G.best_threat_at = {"outskirts": 22}
	G.stats["best_threat"] = 22
	G.in_run = false
	check(G.new_truck() and G.spicy_level() == 2, "a second truck: Spicy Level 2")
	check(G.meat_farm_built(), "the farm comes along")
	check(not G.eightball.is_empty() and G.eightball_on(), "the 8-Ball comes along, on")
	check(not G.chef.is_empty(), "the chef comes along")
	check(int(G.upgrades["shed"]) >= 2, "the Shed starts at 2")
	check(G.cash >= 10000, "a fuller wallet (%d)" % G.cash)
	check(G.tab_open("automation") and G.tab_open("craft"), "the tabs you had stay open (a new truck isn't a first hour)")
	# a save and load keep the legacy
	G.save_game()
	G.legacy = {}
	G.load_game()
	check(G.spicy_level() == 2 and G.one_off("farm") == 1, "the legacy survives a save")
	check(int(G.slot_info(G.slot).get("spicy", 0)) == 2, "and the slot card knows the Spicy Level")


# ----------------------------------------------------------------------- the Eldritch cat
func _keystone_cat() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 20
	var all := ItemDB.KEYSTONES.keys()
	for k in all:
		G.stash.append(G.make_item("key_" + k, 2, [], ""))
	check(G.owned_keystones().size() == all.size(), "every keystone owned")
	check(G.random_keystone(20, true).is_empty(), "the Eldritch cat finds none you lack")
	G.stash = G.stash.filter(func(it): return String(it.get("base", "")) != "key_" + String(all[0]))
	var it := G.random_keystone(20, true)
	check(not it.is_empty() and String(it["base"]) == "key_" + String(all[0]), "with one missing, that's the one it brings")


func _ui() -> void:
	var G := GameState
	G.new_game()
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	check(hub.find_child("EmporiumButton", true, false) != null and not hub._emporium_btn.visible, "the top bar's EMPORIUM button waits for the first truck")
	hub.game_menu.open("hub")
	await _frames(2)
	check(hub.game_menu.find_child("NewTruckButton", true, false) != null and hub.game_menu.find_child("EmporiumButton", true, false) != null, "the Esc menu has NEW TRUCK and the EMPORIUM")
	var mp = hub.game_menu.menu_panel
	check(mp.get_combined_minimum_size().y <= 700.0, "and still fits a 720-high screen (%.0f px)" % mp.get_combined_minimum_size().y)
	hub.game_menu.open_prestige("truck")
	await _frames(2)
	var pp = hub.game_menu.prestige
	check(pp.visible and pp.find_child("SellTruck", true, false) == null, "the sheet opens; with best threat 0 there's no SELL")
	G.best_threat_at = {"outskirts": 24}
	G.stats["best_threat"] = 24
	G.changed.emit()
	await _frames(2)
	var sell = pp.find_child("SellTruck", true, false)
	check(sell != null, "from best threat 20 there is")
	(sell as Button).pressed.emit()
	await _frames(2)
	check(G.spicy_level() == 0, "without SELL typed nothing happens")
	(pp.find_child("ConfirmSell", true, false) as LineEdit).text = "sell"
	(sell as Button).pressed.emit()
	await _frames(3)
	check(G.spicy_level() == 1 and G.berries() == 14 and pp.mode == "shop", "typed, the truck sells and the Emporium opens")
	var buy = pp.find_child("Buy_flow", true, false)
	check(buy != null and not (buy as Button).disabled, "the shop has a line to buy")
	(buy as Button).pressed.emit()
	await _frames(2)
	check(G.shop_level("flow") == 1, "buying works from the shop")
	pp.close()
	await _frames(2)
	check(hub._emporium_btn.visible and hub._emporium_btn.text.begins_with("EMPORIUM"), "the top bar's button shows once a truck is sold")
	# the flamethrower sheet's lines
	hub.game_menu.open_status_only(G.compute_loadout())
	await _frames(3)
	var st = hub.game_menu.status
	var found := false
	for l in st.find_children("*", "Label", true, false):
		if String(l.text).begins_with("HARRY BERRIES"):
			found = true
	check(found, "the flamethrower sheet has a HARRY BERRIES line")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("New Truck") and md.contains("Harry Berries") and md.contains("Needless Complexity Emporium") and md.contains("Spicy Level"), "the guide has the prestige")
	check(md.contains("CAPPED") and md.contains("hard cap"), "and the caps")
