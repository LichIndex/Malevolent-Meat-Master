extends Node
## v0.9.26 checks (the meat): the build's identity; the market a player can read (three fit bands, no fads,
## no fatigue); meat that banks the moment it is smoked (no counter speed, no glut, the run's result says
## what it made); three currencies (Shards into favor with a faction, Mutagen into Chemicals, Flux into
## favor; an old save folds on load); the guide.
##   godot --headless --path . res://tests/v0926_test.tscn

const TEST_SAVE := "user://v0926_test_save.json"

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
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_market()
	_banking()
	_currencies()
	_fold()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.26 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.25")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0925_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.25 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _market() -> void:
	var G := GameState
	G.new_game()
	var now := G.now()
	var fac := Market.faction_of_dest("rust_flats")
	var ideal := Market.ideal(fac, now)
	var base: Array = WorldDB.FACTIONS[fac]["ideal"]
	check(ideal == [float(base[0]), float(base[1]), float(base[2])] and Market.fads(now).is_empty() and Market.fads(now + 86400.0 * 30).is_empty(), "a faction wants what it wants: no fads, ever")
	var right := [float(base[0]), float(base[1]), float(base[2])]
	check(Market.band(right, fac, now) == "RIGHT" and is_equal_approx(Market.fit(right, fac, now), Balance.FIT_RIGHT), "its own taste is RIGHT (x%.1f)" % Balance.FIT_RIGHT)
	var near := [float(base[0]) + 2.0, float(base[1]) + 2.0, float(base[2])]
	check(Market.band(near, fac, now) == "NEAR" and is_equal_approx(Market.fit(near, fac, now), Balance.FIT_NEAR), "2.8 points off is NEAR (x%.1f)" % Balance.FIT_NEAR)
	var wrong := [float(base[0]) + 3.0, float(base[1]) + 3.0, float(base[2]) + 3.0]
	check(Market.band(wrong, fac, now) == "WRONG" and is_equal_approx(Market.fit(wrong, fac, now), Balance.FIT_WRONG), "5.2 points off is WRONG (x%.1f)" % Balance.FIT_WRONG)
	check(Market.band(right, "", now) == "" and is_equal_approx(Market.fit(right, "", now), Balance.NEUTRAL_FIT), "the neutral market has no band")
	check(is_equal_approx(Market.fatigue_mult(right, fac), 1.0), "no fatigue")
	G.fatigue[fac] = [0.3, 0.0, 0.0]
	var lot := {"cut": "shank", "qty": 1, "value": 10.0, "fresh": 1.0, "value_mult": 1.0, "taste": right}
	check(is_equal_approx(Market.unit_price(lot, fac, now), 10.0 * Balance.FIT_RIGHT * G.counter_price_mult() * Market.cut_pref("shank", fac)), "a cut's price is value x fit x favourite x the counter, fatigue or no")


func _banking() -> void:
	var G := GameState
	G.new_game()
	G.parked = "rust_flats"
	var fac := Market.faction_of_dest("rust_flats")
	var before := G.cash
	G.cooked_meat = [{"cut": "shank", "qty": 50, "value": 10.0, "fresh": 1.0, "value_mult": 1.0, "taste": [0.0, 0.0, 0.0], "recipe": "x"}]
	var got := G.sell_all(G.now())
	check(G.cooked_meat.is_empty() and got > 0 and G.cash - before == got, "sell_all sells every cooked cut at once (+%d)" % got)
	check(is_equal_approx(G.glut_factor(), 1.0) and G.market_text().contains("MOMENT"), "no glut; the counter says what it does")
	G.cooked_meat = [{"cut": "shank", "qty": 20, "value": 10.0, "fresh": 1.0, "value_mult": 1.0, "taste": [0.0, 0.0, 0.0], "recipe": "x"}]
	G._sell_for(0.01, G.now())
	check(G.cooked_meat.is_empty(), "the tick sells everything too, however short")
	# a run's smoked load sells as it banks
	G.smoker = [{"cut": "shank", "qty": 30, "value": 10.0, "fresh": 1.0, "value_mult": 1.0, "taste": [0.0, 0.0, 0.0], "recipe": "x"}]
	var r := {"extracted": true, "threat": 5, "time": 100.0, "kills": 10, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "cook_frac": 1.0, "smoker_total": 30}
	before = G.cash
	G.bank_run(r)
	check(int(r.get("sold", 0)) > 0 and G.cooked_meat.is_empty() and G.cash > before, "a run's smoked meat sells as the truck gets home: the result says %s" % UITheme.money(int(r.get("sold", 0))))
	check(G.smoker_value(fac, G.now()) == 0.0, "the smoker's value line reads 0 when it's empty")


func _currencies() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	for m in G.mats:
		G.mats[m] = 0.0
	# Shards -> favor with the set's faction
	var piece := "grease_gun"
	var sfac := G.set_faction("grease")
	check(sfac == Market.faction_of_dest("junk_bazaar") and G.set_faction("tesla") == Market.faction_of_dest(String(SetDB.SETS["tesla"]["dest"])), "a set's faction is its home map's; Grease Fire's neutral Outskirts fall to the first faction a career meets (%s)" % sfac)
	var c := G.set_blueprint_cost(piece)
	check(c.has("favor") and not c.has("shards") and String(c.get("favor_fac", "")) == sfac and int(c["favor"]) == Balance.SET_BLUEPRINT_COST, "a set blueprint costs favor with that faction, not Shards: %s" % G.cost_text(c))
	check(not G.can_afford(c), "with no favor you can't")
	G.favor[sfac] = 1000.0
	check(G.can_afford(c) and G.buy_set_blueprint(piece) and is_equal_approx(float(G.favor[sfac]), 1000.0 - Balance.SET_BLUEPRINT_COST), "with it you can, and it's paid")
	var it := G.make_item("grease_mitt", 2, [], "")
	G.stash.append(it)
	var fav_before := float(G.favor[sfac])
	var v := G.scrap(int(it["uid"]))
	check(v > 0 and is_equal_approx(float(G.favor[sfac]) - fav_before, float(v)) and G.shards == 0, "breaking a Grease piece down pays %d favor with %s" % [v, sfac])
	# Mutagen -> Chemicals
	var t4 := G.make_item("nozzle_fan_t4", 4, [], "")
	var mc := G.mutate_cost(t4)
	check(not mc.has("mutagen") and float(mc.get("chem", 0.0)) >= 4.0 * Balance.MUTAGEN_CHEM, "a behavior roll on a T4 costs Chemicals (%s), not Mutagen" % G.cost_text(mc))
	var tc := G.temper_cost(t4)
	check(not tc.has("mutagen") and int(tc.get("chem", 0)) == Balance.TEMPER_MUTAGEN * Balance.MUTAGEN_CHEM, "the first temper costs %d Chemicals" % (Balance.TEMPER_MUTAGEN * Balance.MUTAGEN_CHEM))
	var mal := G.make_item("pump_booster_t4", 4, [], "")
	G.stash.append(mal)
	var chem_before: float = G.mats["chem"]
	G.scrap(int(mal["uid"]))
	check(G.mats["chem"] - chem_before >= float(int(EndgameDB.MUTAGEN_SCRAP[4]) * Balance.MUTAGEN_CHEM) and G.mutagen == 0, "scrapping a Malevolent part gives %d Chemicals (and no Mutagen)" % (int(EndgameDB.MUTAGEN_SCRAP[4]) * Balance.MUTAGEN_CHEM))
	var r := {"extracted": true, "threat": 20, "time": 100.0, "kills": 10, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "mutagen": 3, "flux": 2, "bosses": 1}
	chem_before = G.mats["chem"]
	var rfac := Market.faction_of_dest("rust_flats")
	fav_before = float(G.favor.get(rfac, 0.0))
	G.bank_run(r)
	check(G.mats["chem"] - chem_before >= 3.0 * Balance.MUTAGEN_CHEM, "a run's elite Mutagen banks as Chemicals")
	check(float(G.favor[rfac]) - fav_before >= 2.0 * Balance.FLUX_FAVOR - 0.001 and G.flux == 0, "a boss's Flux banks as %d favor with the map's faction (+%.0f with the kills')" % [2 * Balance.FLUX_FAVOR, float(G.favor[rfac]) - fav_before])
	# Flux from a contract
	G.favor[rfac] = 0.0
	var fv := G._gain_flux(3, "test", rfac)
	check(fv == 3 * Balance.FLUX_FAVOR and is_equal_approx(float(G.favor[rfac]), float(fv)), "a contract's Flux pays favor the same way")
	# the Emporium's lines kept their ids with new names
	check(String(PrestigeDB.LINES["shards"]["name"]) == "Set favor" and String(PrestigeDB.LINES["flux"]["name"]) == "Contract favor", "the Emporium's Shards and Flux lines are set favor and contract favor")
	# the hub shows no Shards or Mutagen
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	check(not hub._res_labels.has("shards") and not hub._res_labels.has("mutagen") and hub._res_labels.has("chem"), "the top bar has no Shards or Mutagen (Chemicals, yes)")
	hub.queue_free()


func _fold() -> void:
	var G := GameState
	G.new_game()
	G.parked = "rust_flats"
	G.save_game()
	var path := G.save_path
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	d["shards"] = 120
	d["mutagen"] = 7
	d["flux"] = 3
	d["mats"]["chem"] = 0.0
	var eb: Dictionary = d.get("eightball", {})
	if eb.is_empty():
		eb = {"on": false, "goals": []}
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	var rfac := Market.faction_of_dest("rust_flats")
	check(G.shards == 0 and G.mutagen == 0 and G.flux == 0, "an old save's Shards, Mutagen and Flux are zero after the fold")
	check(float(G.favor.get(rfac, 0.0)) >= 120.0 + 3 * Balance.FLUX_FAVOR - 0.001, "Shards and Flux became favor with the parked faction (%d)" % int(G.favor.get(rfac, 0.0)))
	check(is_equal_approx(float(G.mats["chem"]), 7.0 * Balance.MUTAGEN_CHEM), "Mutagen became Chemicals (%d)" % int(G.mats["chem"]))
	check(G.goal_plan({"kind": "shards", "amount": 50}).has("blocked"), "a Shards goal is blocked (gone)")


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("Three currencies") and md.contains("RIGHT") and md.contains("sells the moment it is smoked"), "the guide has the meat build")
	check(not md.contains("Fatigue:") and not md.contains("Fads:"), "and no fatigue or fads")
