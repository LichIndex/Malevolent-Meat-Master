extends Node
## Headless economy test for v0.2: stills, tanks, parts, sets, kitchen,
## market, sales, cats, idle time and save/load. Never touches the real save.
##   godot --headless --path . res://tests/state_test.tscn

var fails := 0
var passes := 0


## v0.9.41: a check of something that build replaced (the old exotics, the per-piece T5 effect, the old Showroom
## builds, affixes at full roll). It is reported, not counted.
func retired(_cond: bool, what: String) -> void:
	print("RETIRED ", what)


func check(cond: bool, msg: String) -> void:
	if cond:
		passes += 1
	else:
		fails += 1
	print(("PASS " if cond else "FAIL ") + msg)


func skip_time(sec: float) -> void:
	GameState.time_offset += sec
	GameState.advance_time()


func _ready() -> void:
	GameState.save_path = "user://test_save.json"
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.rng.seed = 777

	# ------------------------------------------------------------------ new game
	check(G.plots[0]["fuel"] == "fuel_lard" and G.plots[1]["open"] and not G.plots[2]["open"], "new game: lard still on plot 1, 2 plots open")
	check(G.tanks.size() == 1 and G.tanks[0]["fuel"] == "fuel_lard", "new game: one lard tank")
	check(G.sauces.size() == 1 and G.recipes.has("basic_rub"), "new game: starter sauce + starter recipes")
	var lo0 := G.compute_loadout()
	check(is_equal_approx(lo0["flow"], 8.0) and lo0["tanks"].size() == 1, "starter flow 8, one tank profile")
	check(is_equal_approx(lo0["tanks"][0]["capacity"], Balance.STILL_TANK_BASE), "starter tank capacity = still base")

	# ------------------------------------------------------------------ crafting
	check(G.craft("line_gusher_t1").is_empty(), "cannot craft without cash/materials")
	G.cash = 500000
	G.mats = {"scrap": 400.0, "bits": 400.0, "chem": 400.0}
	G.upgrades["shed"] = 8                # v0.8.2: storage caps apply to everything coming home; room for these checks
	var line := G.craft("line_gusher_t1")
	check(not line.is_empty() and G.cash == 500000 - 450 and int(G.mats["bits"]) == 400 - 6 * int(Balance.CRAFT_COST_BASE.get("bits", 1.0)), "craft spends cash + bits")     # (v0.9.10: materials x5)
	G.equip(line["uid"])
	check(G.compute_loadout()["flow"] > 8.0, "braided line raises flow")
	var hose_uid := 0
	for x in G.stash:
		if x["base"] == "line_hose":
			hose_uid = x["uid"]
	var c := G.cash
	var sc := float(G.mats["scrap"])
	var got := G.scrap(hose_uid)
	check(got > 0 and G.cash == c and float(G.mats["scrap"]) > sc, "scrapping gives materials, never Energy Sprinkles")
	check(G.scrap(line["uid"]) == 0, "cannot scrap equipped part")

	# ------------------------------------------------------------------ stills + tanks
	var twin := G.craft("chassis_carousel_t2")
	G.equip(twin["uid"])
	check(G.mount_count() == 2 and G.tanks.size() == 2, "twin rack gives 2 tank mounts")
	G.set_tank_fuel(1, "fuel_thermite")
	check(G.tanks[1]["fuel"] == "", "cannot load a fuel without its still")
	check(not G.build_still(1, "fuel_thermite"), "cannot build thermite still without blueprint")
	G.bank_run({"extracted": true, "threat": 4, "time": 200.0, "kills": 50, "dest": "rust_flats", "raw": {}, "mats": {},
				"ingredients": {}, "salvage": [], "blueprint": "fuel_thermite", "cook_frac": 1.0})
	check(G.still_blueprints.has("fuel_thermite"), "extraction banks the still blueprint")
	check(G.build_still(1, "fuel_thermite") and G.fuel_built("fuel_thermite"), "build thermite still on plot 2")
	check(not G.build_still(2, "fuel_thermite"), "cannot build on a locked plot / duplicate still")
	G.set_tank_fuel(1, "fuel_thermite")
	var lo2 := G.compute_loadout()
	check(lo2["tanks"].size() == 2 and lo2["tank_malus"] > 0.0, "two tanks mounted with a flow malus")
	check(lo2["tanks"][1]["mult_armor"] >= 2.0, "thermite tank keeps its armor multiplier")
	check(lo2["tanks"][0]["heat"] > lo0["tanks"][0]["heat"], "extra tank adds heat per unit")
	# v0.9.7: the chassis gives every tank the capacity tank mods did (T2: +60% x quality)
	var strap_uid := 0
	for x in G.stash:
		if x["base"] == "chassis_strap":
			strap_uid = int(x["uid"])
	G.equip(strap_uid)
	var cap0: float = G.compute_loadout()["tanks"][0]["capacity"]
	G.equip(twin["uid"])
	G.set_tank_fuel(1, "fuel_thermite")
	check(float(G.compute_loadout()["tanks"][0]["capacity"]) > cap0 * 1.3 and G.tanks[1]["fuel"] == "fuel_thermite", "a T2 chassis raises every tank's capacity (+60%, the Carousel's -20%; v0.9.24: no quality multiplier)")
	# attachments
	check(not G.set_attachment(0, 1, "drip_feeder"), "sub-slot 2 is closed at still level 1")
	var r0: float = G.compute_loadout()["tanks"][0]["regen"]
	check(G.upgrade_still(0) and int(G.plots[0]["level"]) == 2, "upgrade still")
	check(G.compute_loadout()["tanks"][0]["regen"] > r0, "still level raises regen")
	check(G.set_attachment(0, 0, "drip_feeder") and G.upgrade_attachment(0, 0), "fit + upgrade drip feeder")
	check(not G.set_attachment(0, 0, "potency_mixer"), "tuning attachment refused in a regen slot")
	check(G.compute_loadout()["tanks"][0]["regen"] > r0 + Balance.STILL_REGEN_PER_LEVEL + 1.5, "drip feeder adds regen to lard only")
	check(is_equal_approx(G.compute_loadout()["tanks"][1]["regen"], Balance.STILL_REGEN_BASE), "thermite regen untouched by lard attachment")
	check(G.upgrade_tank(1), "upgrade thermite tank")
	check(G.expand() and G.plots[2]["open"] and G.plots[3]["open"], "expansion opens plots 3-4")

	# ------------------------------------------------------------------ sets + shards
	var piece := G.make_item("glacier_line", 2, [])
	G.stash.append(piece)
	var gfac := G.set_faction("glacier")                       # v0.9.26: Shards are favor with the set's faction
	var sp := float(G.favor.get(gfac, 0.0))
	check(G.scrap(piece["uid"]) > 0 and float(G.favor.get(gfac, 0.0)) > sp and G.shards == 0, "breaking down a set piece gives its faction's favor (v0.9.26; Shards before)")
	G.favor[gfac] = 2000.0
	check(G.buy_set_blueprint("glacier_bell") and G.set_blueprints.has("glacier_bell"), "buy set blueprint with favor")
	check(not G.craft_set_piece("glacier_line").size() > 0, "cannot craft set piece without blueprint")
	check(G.craft_set_piece("glacier_bell").size() > 0, "craft set piece from blueprint")
	for p in ["glacier_line", "glacier_igniter", "glacier_filter"]:
		G.buy_set_blueprint(p)
	G.still_blueprints.append("fuel_napalm")
	check(G.build_still(2, "fuel_napalm"), "build napalm still")
	G.set_tank_fuel(1, "fuel_napalm")
	for p in SetDB.SETS["glacier"]["pieces"]:
		var it := G.craft_set_piece(p)
		if not it.is_empty():
			G.equip(it["uid"])
	var lo3 := G.compute_loadout()
	var nap: Dictionary = {}
	for prof in lo3["tanks"]:
		if prof["fuel"] == "fuel_napalm":
			nap = prof
	check(lo3["set_counts"].get("glacier", 0) == 4, "4 glacier pieces equipped")
	check(not nap.is_empty() and nap["name"] != "Frost Napalm" and nap["behaviors"].has("chill"), "v0.7.8: the Glacier 4-piece chills on every fuel but no longer renames napalm")
	var frost := G.make_item("exo_napalm_igniter_3", 2, [], "")
	G.stash.append(frost)
	G.equip(frost["uid"])
	for prof in G.compute_loadout()["tanks"]:
		if prof["fuel"] == "fuel_napalm":
			nap = prof
	retired(nap["name"] == "Frost Napalm" and nap["heat"] > 0.0, "the napalm igniter (exotic) makes it Frost Napalm (v0.9.9: 50% cooler, not cold)")
	check(nap["behaviors"].has("chill"), "Frost Napalm carries its chill (v0.6: no more shatter)")

	# ------------------------------------------------------------------ market
	var t := G.now()
	check(Market.fads(t) == Market.fads(t), "fads are deterministic for a moment in time")
	var ideal := Market.ideal("rust", t)
	check(is_equal_approx(Market.fit(ideal, "rust", t), Balance.FIT_BEST), "perfect taste = best fit")
	check(is_equal_approx(Market.fit([0, 0, 0], "", t), Balance.NEUTRAL_FIT), "neutral market pays flat fit")
	var lot := {"cut": "ribs", "qty": 1, "value": 10.0, "fresh": 1.0, "taste": ideal, "value_mult": 1.0}
	var lot2 := lot.duplicate()
	lot2["cut"] = "shank"
	check(Market.unit_price(lot, "rust", t) > Market.unit_price(lot2, "rust", t), "favorite cut sells for more")
	var over := lot.duplicate()
	over["over"] = true
	check(Market.unit_price(over, "rust", t) < Market.unit_price(lot, "rust", t), "overcooked sells for less")

	# ------------------------------------------------------------------ kitchen
	G.ingredients = {"rad_pepper": 2, "bone_marrow": 1}
	check(not G.can_brew("basic_rub", ["rad_pepper", "glow_honey"]), "cannot brew without the ingredients")
	var taste := G.recipe_taste("basic_rub", ["rad_pepper", "bone_marrow"], [0, 0, 0])
	check(taste == [3.0, 0.0, 3.0], "recipe taste = base + ingredients (%s)" % str(taste))
	G.upgrades["kitchen"] = 2       # v0.9.27: the dials reach kitchen/2
	check(G.recipe_taste("basic_rub", ["rad_pepper", "bone_marrow"], [5, 0, 0])[0] == 4.0, "taste dial clamps to its range")
	check(G.brew("basic_rub", ["rad_pepper", "bone_marrow"], [1, 0, 0]), "brew a batch")
	check(int(G.ingredients["rad_pepper"]) == 1 and int(G.ingredients["bone_marrow"]) == 0, "brewing uses ingredients")
	G.upgrades["kitchen"] = 0
	check(not G.brew("basic_rub", ["rad_pepper", ""], [0, 0, 0]), "only one pot at kitchen level 0")
	var n_sauces := G.sauces.size()
	skip_time(G.brew_time() + 1.0)
	check(G.sauces.size() == n_sauces + 1 and G.pots.is_empty(), "sauce is ready after the brew time")
	# raw meat, spoilage, sauce, smoker
	G.raw_meat = [{"cut": "ribs", "qty": 15, "value": 7.0, "fresh": 1.0}]
	skip_time(3600.0 * 2.0)
	check(float(G.raw_meat[0]["fresh"]) < 0.85 and float(G.raw_meat[0]["fresh"]) > 0.75, "raw meat spoils ~10%%/hour (%.2f)" % float(G.raw_meat[0]["fresh"]))
	skip_time(3600.0 * 40.0)
	check(is_equal_approx(float(G.raw_meat[0]["fresh"]), Balance.RAW_FLOOR), "spoilage floors at 20%")
	G.raw_meat[0]["fresh"] = 1.0
	G.upgrades["pantry"] = 1
	skip_time(3600.0 * 2.0)
	check(float(G.raw_meat[0]["fresh"]) > 0.88, "a Pantry level halves spoilage (v0.9.27: the Freezer folded in)")
	G.upgrades["pantry"] = 0
	var used := G.apply_sauce(G.sauces.size() - 1)
	check(used == 15 and G.raw_count() == 0 and G.sauced_count() == 15, "sauce coats raw meat")
	G.cooked_meat.clear()
	check(G.load_smoker() == 15 and G.smoker_count() == 15, "load smoker")
	G.bank_run({"extracted": true, "threat": 5, "time": 300.0, "kills": 80, "dest": "outskirts",
				"raw": {"belly@6.5": [4, 6.5]}, "mats": {"scrap": 20}, "ingredients": {"glow_honey": 2}, "salvage": [], "cook_frac": 0.5})
	check(int(G.last_run.get("smoker_cooked", 0)) == 7 and int(G.last_run.get("sold", 0)) > 0 and G.cooked_count() == 0 and G.sauced_count() == 8, "half-cooked smoker: 7 cooked and sold at once (v0.9.26; %s), rest back to sauced" % UITheme.money(int(G.last_run.get("sold", 0))))
	check(G.raw_count() == 4 and int(G.ingredients.get("glow_honey", 0)) == 2, "extraction banks raw meat + ingredients")
	# death
	G.load_smoker()
	var scrap_before := float(G.mats["scrap"])
	G.bank_run({"extracted": false, "threat": 10, "time": 100.0, "kills": 10, "dest": "outskirts",
				"raw": {"ribs@7.0": [9, 7.0]}, "mats": {"scrap": 100}, "ingredients": {}, "salvage": [], "cook_frac": 0.3})
	var lost: float = G.last_run.get("lost_share", 0.0)
	check(lost > 0.4 and lost < 0.7, "death at threat 10 loses %.0f%% of run materials" % (lost * 100))
	check(int(float(G.mats["scrap"]) - scrap_before) == int(floor(100 * (1.0 - lost))), "death keeps the rest of the materials")
	check(int(G.last_run.get("sold", 0)) > 0 and G.cooked_count() == 0 and G.smoker_count() == 0, "death overcooks the smoker load, which sells at once for less (v0.9.26; %s)" % UITheme.money(int(G.last_run.get("sold", 0))))
	check(G.raw_count() == 4, "death drops the run's raw meat")

	# ------------------------------------------------------------------ sales + reputation
	G.cooked_meat = [{"cut": "ribs", "qty": 30, "value": 10.0, "fresh": 1.0, "taste": Market.ideal("rust", G.now()), "value_mult": 1.0, "recipe": "basic_rub"}]
	var dom := Market.dominant_taste(G.cooked_meat[0]["taste"])   # fads move it with the real clock
	G.stats["best_threat"] = 3
	check(G.dest_unlocked("rust_flats"), "rust flats unlocks at best threat 3")
	check(not G.dest_unlocked("glow_crater"), "glow crater needs the engine")
	check(not G.dest_unlocked("sewer_delta"), "sewer delta needs rust reputation")
	G.park("rust_flats")
	var cash0 := G.cash
	skip_time(1.0)                                # (v0.9.26: everything smoked sells at once)
	check(G.cooked_count() == 0 and G.cash > cash0 + 30 * 10, "truck sold all 30 cuts at a premium, at once (+%d)" % (G.cash - cash0))
	check(float(G.rep["rust"]) > 0.0 and is_equal_approx(float(G.fatigue["rust"][dom]), 0.0), "good sales build rep, and no fatigue (v0.9.26)")
	G._add_rep("rust", 200.0)
	check(Market.rep_level("rust") >= 2 and G.dest_unlocked("sewer_delta") and G.recipes.has("brimstone_rub"), "rust rep unlocks sewer delta + brimstone recipe")
	check(G.rare_available("glowberry_syrup") == "rust" and G.buy_rare("glowberry_syrup"), "rust rep 3 sells glowberry syrup")
	G.cooked_meat.clear()

	# ------------------------------------------------------------------ cats + vats
	G.cat_queue.clear()
	G.cat_acc = 0.0
	skip_time(G.cat_interval() * 3 + 0.5)
	check(G.cat_queue.size() == 3, "a cat arrives every interval (%d)" % G.cat_queue.size())
	skip_time(3600.0)
	check(G.cat_queue.size() == G.cat_queue_cap(), "cat line stops at the cap")
	var counts := {}
	var n_five := 0
	for i in G.cat_queue_cap():
		var res := G.high_five()
		counts[res["kind"]] = int(counts.get(res["kind"], 0)) + 1
		n_five += 1
	check(G.cat_queue.is_empty() and n_five == G.cat_queue_cap(), "high fives empty the line %s" % str(counts))
	G.cats_met["hairless"] = 1                 # (v0.9.50: a lure a coat, sold once you have met it)
	check(G.buy_lure("lure_hairless") and G.active_lure == "lure_hairless", "buy + activate a lure")
	var odd := 0
	for i in 1000:
		if G.random_coat() == "hairless":
			odd += 1
	# v0.6.10: the odd group (ingredient cats) is a smaller share now; the lure still triples it
	var w_odd := 0.0
	var w_all := 0.0
	for coat in WorldDB.CATS:
		w_all += float(WorldDB.CATS[coat]["weight"])
		if coat == "hairless":
			w_odd += float(WorldDB.CATS[coat]["weight"])
	var want := 1000.0 * 3.0 * w_odd / (w_all + 2.0 * w_odd)
	check(odd > want * 0.85 and odd > 2.0 * 1000.0 * w_odd / w_all, "lure makes its coat group more common (%d/1000, ~%d expected)" % [odd, int(want)])
	G.mats["chem"] = 0.0
	G.upgrades["yard"] = 2
	skip_time(3600.0)
	check(int(G.mats["chem"]) == 2 * Balance.VAT_PER_LEVEL_PER_HOUR, "the Salvage Yard makes chem per hour (%d)" % int(G.mats["chem"]))
	skip_time(3600.0 * 500)
	check(int(G.mats["chem"]) == G.mat_cap(), "vats stop at the shed cap")

	# ------------------------------------------------------------------ save / load
	var snap := JSON.stringify([G.cash, G.stash.size(), G.equipped, G.tanks, G.plots, G.upgrades, G.cooked_meat.size(),
		G.sauces.size(), G.recipes, G.set_blueprints, G.still_blueprints, G.parked, G.rep, G.active_lure])
	G.save_game()
	G.cash = 0
	G.stash.clear()
	G.plots.clear()
	check(G.load_game(), "load_game ok")
	var after := JSON.stringify([G.cash, G.stash.size(), G.equipped, G.tanks, G.plots, G.upgrades, G.cooked_meat.size(),
		G.sauces.size(), G.recipes, G.set_blueprints, G.still_blueprints, G.parked, G.rep, G.active_lure])
	check(snap == after, "save/load round trip")
	if snap != after:
		print("  before: ", snap.substr(0, 400))
		print("  after:  ", after.substr(0, 400))
	# corrupt save falls back cleanly
	var f := FileAccess.open(G.save_path, FileAccess.WRITE)
	f.store_string("{not json")
	f.close()
	# v0.6.2: the previous save (.bak) is loaded instead, and the bad file is set aside
	check(G.load_game() and G.load_problem != "", "corrupt save falls back to the previous save")
	var real := ProjectSettings.globalize_path(G.save_path)
	for fn in DirAccess.get_files_at(real.get_base_dir()):
		if fn.begins_with(real.get_file() + "."):
			DirAccess.remove_absolute(real.get_base_dir().path_join(fn))
	f = FileAccess.open(G.save_path, FileAccess.WRITE)
	f.store_string("{not json")
	f.close()
	check(not G.load_game(), "corrupt save with no backup is rejected")
	for fn in DirAccess.get_files_at(real.get_base_dir()):
		if fn.begins_with(real.get_file() + "."):
			DirAccess.remove_absolute(real.get_base_dir().path_join(fn))

	print("\n%d passed, %d failed" % [passes, fails])
	get_tree().quit(1 if fails > 0 else 0)
