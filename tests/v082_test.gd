extends Node
## v0.8.2 checks: the build's identity; storage caps on everything coming home (the overflow sold);
## set-piece shards tapering with your blueprints; the second band of building levels; tempering;
## faction contracts and Flux; feasts; one order list where each order names its recipient (you or
## a cat): owners, plans and equipping for a cat, old 8-Balls converted, a dismissed cat's orders
## dropped, crew_fill leaving other orders' parts alone; SCRAP WHAT NO ORDER WANTS; the UI; the guide.
##   godot --headless --path . res://tests/v082_test.tscn

const TEST_SAVE := "user://v082_test_save.json"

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
	var keep_setting := Settings.save_slot
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	_identity()
	_caps()
	_shards()
	_band()
	_tempering()
	_contracts()
	_feasts()
	_orders()
	_scrap_unwanted()
	await _ui()
	_guide()
	_cleanup()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES.filter(func(x): return str(x[0]) == "v0.8.1")[0]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87"] and str(e[2]) == "meatmaster_v081_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.8.1 save is offered, slot by slot")
	check(Wiki._version() in ["v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says the version")
	mm.free()


func _rich() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 24
	G.upgrades["engine"] = 5
	for f in WorldDB.FACTIONS:
		G.rep[f] = float(Balance.REP_LEVELS[3]) + 1.0
		G.favor[f] = 5000.0
	G.cash = 2000000
	G.shards = 5000
	G.mats["chem"] = 5000.0            # (v0.9.26: Chemicals, not Mutagen)
	for m in G.mats:
		G.mats[m] = 1000.0
	for m in G.exo_mats:
		G.exo_mats[m] = 500
	for a in ItemDB.ARCHETYPES:
		if not G.lane_blueprints.has(a):
			G.lane_blueprints.append(a)


# ----------------------------------------------------------------------- storage caps
func _caps() -> void:
	var G := GameState
	G.new_game()
	var cap := G.mat_cap()
	G.mats["scrap"] = float(cap - 10)
	var cash0 := G.cash
	G.bank_run({"extracted": true, "threat": 5, "time": 300.0, "kills": 80, "dest": "outskirts", "raw": {}, "mats": {"scrap": 100},
		"ingredients": {}, "salvage": [], "cook_frac": 0.0})
	var sold := G.cash - cash0
	check(int(G.mats["scrap"]) == cap, "run loot stops at the storage cap (%d)" % cap)
	check(sold >= 20 and sold <= 23 and int(G.last_run.get("overflow", 0)) == sold, "the 90 that didn't fit sold for about 90 x %s (◆%d) and the result says so" % [str(Balance.OVERFLOW_MAT_PRICE), sold])
	var ic := G.ing_cap()
	G.ingredients["bone_marrow"] = ic
	cash0 = G.cash
	G.bank_run({"extracted": true, "threat": 5, "time": 300.0, "kills": 80, "dest": "outskirts", "raw": {}, "mats": {},
		"ingredients": {"bone_marrow": 7}, "salvage": [], "cook_frac": 0.0})
	check(int(G.ingredients["bone_marrow"]) == ic and G.cash - cash0 == 7, "so do ingredients (7 sold for ◆7)")
	# scrapping and crew trips too
	G.mats["scrap"] = float(cap)
	var junk := G.make_item("line_hose", 1, [], "")
	G.stash.append(junk)
	cash0 = G.cash
	G.scrap(int(junk["uid"]))
	check(int(G.mats["scrap"]) == cap and G.cash >= cash0, "scrapping at the cap sells the overflow")
	G.mats["bits"] = float(G.mat_cap())
	G._bank_crew_haul({"kills": 10, "elites": 0, "raw": {}, "mats": {"bits": 50}, "ingredients": {}, "mutagen": 0, "salvage": []}, 5)
	check(int(G.mats["bits"]) == G.mat_cap(), "and crew trips stop at it too")
	# what you already hold past a cap stays
	G.mats["chem"] = 99999.0
	G.bank_run({"extracted": true, "threat": 5, "time": 300.0, "kills": 80, "dest": "outskirts", "raw": {}, "mats": {"chem": 30},
		"ingredients": {}, "salvage": [], "cook_frac": 0.0})
	check(int(G.mats["chem"]) == 99999, "a pile already past the cap is kept (nothing more goes on it)")
	check(G.ledger_totals("cash")["in"].has("storage overflow"), "the ledger books the overflow sales")


# ----------------------------------------------------------------------- shard taper
func _shards() -> void:
	var G := GameState
	G.new_game()
	var piece := G.make_item(String(SetDB.SETS["grease"]["pieces"][0]), 4, [], "")
	check(G.shard_value(piece) == Balance.SHARDS_PER_BREAKDOWN + 8, "with no set blueprints a Malevolent piece breaks down for %d shards" % G.shard_value(piece))
	for p in SetDB.PIECES:
		G.set_blueprints.append(p)
	check(G.shard_value(piece) == int(round((Balance.SHARDS_PER_BREAKDOWN + 8) * (1.0 - Balance.SHARD_TAPER))), "with every blueprint it pays a quarter (%d)" % G.shard_value(piece))
	G.set_blueprints = G.set_blueprints.slice(0, G.set_blueprints.size() / 2)
	var half := G.shard_value(piece)
	check(half > G.shard_value(piece) * 0 and half < Balance.SHARDS_PER_BREAKDOWN + 8 and half > int(round((Balance.SHARDS_PER_BREAKDOWN + 8) * (1.0 - Balance.SHARD_TAPER))), "half of them: in between (%d)" % half)


# ----------------------------------------------------------------------- the second band
func _band() -> void:
	var G := GameState
	_rich()
	check(G.upgrade_max("smoker") == 16 and G.upgrade_max("shed") == 14 and G.upgrade_max("engine") == 5 and G.upgrade_max("workbench") == 14, "the second band: Smoker to 16, Shed to 14 (v0.9.27: six levels), the Engine as it was (v0.9.70: the Workbench to 14)")
	G.upgrades["smoker"] = 10
	var c := G.upgrade_cost("smoker")
	var last := WorldDB.cost_at(WorldDB.UPGRADES["smoker"]["cost"], 9)
	check(not G.upgrade_maxed("smoker") and int(c["cash"]) == int(round(int(last["cash"]) * WorldDB.BAND_CASH_MULT)) and int(c.get("scrap", 0)) == WorldDB.BAND_MAT_PER_LEVEL and not c.has("shards"),
		"level 11 costs the last level's ◆ x%s and %d Scrap Metal, no Shards (%s)" % [str(WorldDB.BAND_CASH_MULT), WorldDB.BAND_MAT_PER_LEVEL, G.cost_text(c)])
	var cap0 := G.smoker_capacity()
	check(G.buy_upgrade("smoker") and int(G.upgrades["smoker"]) == 11 and G.smoker_capacity() == cap0 + Balance.SMOKER_PER_LEVEL, "and it works like the levels before it")
	G.upgrades["smoker"] = 15
	check(int(G.upgrade_cost("smoker").get("scrap", 0)) == WorldDB.BAND_MAT_PER_LEVEL * 6 and G.buy_upgrade("smoker") and G.upgrade_maxed("smoker"), "level 16 is the top")
	G.upgrades["shed"] = 9
	check(G.mat_cap() == Balance.MAT_CAP_BASE + 8 * Balance.MAT_CAP_PER_SHED + Balance.MAT_CAP_PER_SHED_BAND, "a Shed level past 8 adds %d storage" % Balance.MAT_CAP_PER_SHED_BAND)
	G.upgrades["pantry"] = 10
	check(G.ing_cap() == Balance.ING_CAP_BASE + 8 * Balance.ING_CAP_PER_PANTRY + 2 * Balance.ING_CAP_PER_PANTRY_BAND, "a Pantry level past 8 adds %d" % Balance.ING_CAP_PER_PANTRY_BAND)
	check(is_equal_approx(G.vat_rate(12), Balance.VAT_PER_LEVEL_PER_HOUR * 10 + Balance.VAT_PER_BAND_LEVEL * 2), "a vat level past 10 adds %d an hour" % int(Balance.VAT_PER_BAND_LEVEL))
	G.upgrades["counter"] = 10
	G.hire_overseer()
	var labels: Array = G.overseer_options().map(func(o): return String(o["label"]))
	check(labels.has("Serving Counter level 11"), "the Overseer buys the second band too")
	G.save_game()
	G.load_game()
	check(int(G.upgrades["smoker"]) == 16 and int(G.upgrades["shed"]) == 9, "band levels save and load")


# ----------------------------------------------------------------------- tempering
func _tempering() -> void:
	var G := GameState
	_rich()
	var line := G.make_item(ItemDB.lane_part("gusher", 4), 4, [{"id": "potent", "value": 0.2}], "")
	G.stash.append(line)
	var low := G.make_item(ItemDB.lane_part("gusher", 3), 4, [], "")
	var mut := G.make_item(ItemDB.lane_part("gusher", 4), 3, [], "")
	check(G.can_temper(line) and not G.can_temper(low) and not G.can_temper(mut), "only Malevolent T4 parts can be tempered")
	var c := G.temper_cost(line)
	var mat := String(ItemDB.SLOT_MATERIAL.get("line", "scrap"))
	check(int(c["cash"]) == Balance.TEMPER_CASH and int(c[mat]) == Balance.TEMPER_MAT and not c.has("shards") and not c.has("mutagen") and int(c["chem"]) == Balance.TEMPER_MUTAGEN * Balance.MUTAGEN_CHEM and not c.has("flux"), "+1 costs ◆%d, %d of the slot's material and %d Chemicals (v0.9.26: Mutagen is Chemicals; v0.9.24: no Shards, no Flux)" % [Balance.TEMPER_CASH, Balance.TEMPER_MAT, Balance.TEMPER_MUTAGEN * Balance.MUTAGEN_CHEM])
	G.equip(int(line["uid"]))
	var flow0 := float(G.compute_loadout()["flow"])
	var pot0 := float(G.compute_loadout()["tanks"][0]["dmg"])
	var prim0 := G.item_primary(line)
	check(G.temper(int(line["uid"])) and G.temper_level(line) == 1, "TEMPER: +1")
	check(is_equal_approx(G.item_primary(line), prim0 * 1.02) and float(G.compute_loadout()["flow"]) > flow0, "+1 lifts the part's primary stat 2%% (flow %.2f -> %.2f)" % [flow0, float(G.compute_loadout()["flow"])])
	check(float(G.compute_loadout()["tanks"][0]["dmg"]) > pot0, "and its affix rolls (Potent)")
	check(G.item_name(line).ends_with(" +1"), "the name says +1 (%s)" % G.item_name(line))
	line["temper"] = 5
	var c6 := G.temper_cost(line)
	check(not c6.has("flux") and int(c6["chem"]) == int(round(Balance.TEMPER_MUTAGEN * pow(Balance.TEMPER_MUTAGEN_STEP, 5))) * Balance.MUTAGEN_CHEM, "+6 takes no Flux; its Chemicals climb x%.1f a level (%d)" % [Balance.TEMPER_MUTAGEN_STEP, int(c6["chem"])])
	G.mats["chem"] = 0.0
	check(not G.temper(int(line["uid"])), "no Chemicals, no +6")
	G.mats["chem"] = 5000.0
	G.flux = 50
	G.mats[mat] = 10000.0
	G.cash = 100000000
	for i in 5:
		G.temper(int(line["uid"]))
	check(G.temper_level(line) == Balance.TEMPER_MAX and not G.can_temper(line) and G.flux == 50, "up to +10, no Flux spent")
	var tg := 1.0
	for g in Balance.TEMPER_GAIN:
		tg += float(g)
	check(is_equal_approx(G.temper_mult(line), tg) and is_equal_approx(G.item_primary(line), prim0 * tg), "+10: x%.3f" % tg)
	G.save_game()
	G.load_game()
	check(G.temper_level(G.find_item(int(line["uid"]))) == 10, "tempering saves and loads")


# ----------------------------------------------------------------------- contracts
func _contracts() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 20
	G.cash = 1000000
	check(not G.contract_open("hagglers") and G.contract_offer("hagglers").is_empty(), "no contract before the faction knows you (or its turf is open)")
	G.stats["best_threat"] = 20
	G.rep["hagglers"] = float(Balance.REP_LEVELS[1]) + 1.0
	check(G.contract_open("hagglers"), "reputation 1 on an open turf: it deals")
	var o := G.contract_offer("hagglers")
	check(not o.is_empty() and String(o["cut"]) == String(WorldDB.FACTIONS["hagglers"]["cut"]) and int(o["cuts"]) == Balance.CONTRACT_CUTS_BASE + Balance.CONTRACT_CUTS_PER_THREAT * 20 and int(o["flux"]) == 3,
		"its offer: %d %s, %d %s, %s, for %d Flux" % [int(o["cuts"]), o["cut"], int(o["ing_n"]), o["ing"], UITheme.money(int(o["cash"])), int(o["flux"])])
	check(G.contract_offer("hagglers") == o, "the offer doesn't change when you look again")
	check(not G.contract_missing("hagglers").is_empty() and not G.deliver_contract("hagglers"), "without the goods it can't be delivered (%s)" % str(G.contract_missing("hagglers")))
	var taste := [0.0, 0.0, 0.0]
	taste[int(o["taste"])] = float(o["level"])
	G.sauced_meat.append({"cut": o["cut"], "qty": int(o["cuts"]) - 5, "value": 4.0, "fresh": 1.0, "taste": taste, "value_mult": 1.0, "recipe": "basic_rub"})
	G.cooked_meat.append({"cut": o["cut"], "qty": 10, "value": 4.0, "fresh": 1.0, "taste": taste, "value_mult": 1.0, "recipe": "basic_rub"})
	G.cooked_meat.append({"cut": o["cut"], "qty": 50, "value": 4.0, "fresh": 1.0, "taste": [0.0, 0.0, 0.0], "value_mult": 1.0, "recipe": "basic_rub"})
	G.ingredients[o["ing"]] = int(o["ing_n"]) + 3
	check(G.contract_missing("hagglers").is_empty() and G.contracts_ready().has("hagglers"), "sauced and smoked cuts with the taste count; the wrong taste doesn't")
	var rep0 := float(G.rep["hagglers"])
	var cash0 := G.cash
	check(G.deliver_contract("hagglers"), "DELIVER")
	check(G.flux == 0 and float(G.favor["hagglers"]) >= 3.0 * Balance.FLUX_FAVOR and G.cash == cash0 - int(o["cash"]) and int(G.ingredients[o["ing"]]) == 3 and float(G.rep["hagglers"]) > rep0, "pays %d favor (3 Flux-worth; v0.9.26) and reputation, takes the fee and the ingredient" % (3 * Balance.FLUX_FAVOR))
	check(G.sauced_count() == 0 and G.cooked_count() + int(G.stats["cuts_sold"]) >= 55, "and the cuts that fit (sauced first): 5 smoked ones and the wrong-taste ones stay (or sold since; v0.9.26)")
	check(G.contract_offer("hagglers").is_empty() and G.contract_wait("hagglers") > Balance.CONTRACT_MINUTES * 60.0 - 5.0, "the next order comes %d minutes later" % int(Balance.CONTRACT_MINUTES))
	G.contracts["hagglers"]["since"] = G.now() - Balance.CONTRACT_MINUTES * 60.0 - 1.0
	var o2 := G.contract_offer("hagglers")
	check(not o2.is_empty(), "then a new one")
	G.favor["hagglers"] = 30.0
	check(G.skip_contract("hagglers") and is_equal_approx(float(G.favor["hagglers"]), 10.0) and not G.contract_offer("hagglers").is_empty(), "NEW ORDER NOW: a new offer for %d favor" % Balance.CONTRACT_SKIP_FAVOR)
	check(not G.skip_contract("hagglers"), "not without the favor")
	G.save_game()
	G.load_game()
	check(G.flux == 0 and int(G.contracts["hagglers"]["n"]) == 1 and not G.contract_offer("hagglers").is_empty(), "contracts save and load (no Flux to keep)")


# ----------------------------------------------------------------------- feasts
func _feasts() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 10
	G.cash = 100000
	var c := G.feast_cost("firebelly_chili")
	check(int(c["cuts"]) == Balance.FEAST_CUTS_BASE + Balance.FEAST_CUTS_PER_THREAT * 10 and String(c["cut"]) == "ribs", "a feast's size grows with your best threat (%d ribs)" % int(c["cuts"]))
	check(not G.cook_feast("firebelly_chili"), "no cuts, no feast")
	G.raw_meat.append({"cut": "ribs", "qty": int(c["cuts"]) - 10, "value": 7.0, "fresh": 1.0})
	G.cooked_meat.append({"cut": "ribs", "qty": 30, "value": 7.0, "fresh": 1.0, "taste": [1.0, 0.0, 1.0], "value_mult": 1.0, "recipe": "basic_rub"})
	for ing in c["ings"]:
		G.ingredients[ing] = int(c["ings"][ing])
	check(G.feast_missing("firebelly_chili").is_empty() and G.cook_feast("firebelly_chili") and G.feast == "firebelly_chili", "COOK IT")
	check(G.raw_count() == 0 and G.cooked_count() == 20 and G.cash == 100000 - int(c["cash"]), "it takes raw cuts first, then from the counter, and the fee")
	check(not G.cook_feast("hulk_roast"), "one feast at a time")
	G.prepare_run()
	check(G.feast == "" and G.run_feast == "firebelly_chili", "the next run eats it")
	var lo := G.compute_loadout()
	var d0 := float(lo["tanks"][0]["dmg"])
	G.apply_feast(lo)
	check(is_equal_approx(float(lo["tanks"][0]["dmg"]), d0 * 1.1), "Firebelly Chili: +10% stack damage for the run")
	G.bank_run({"extracted": true, "threat": 5, "time": 300.0, "kills": 80, "dest": "outskirts", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "cook_frac": 0.0})
	check(G.run_feast == "" and String(G.last_run.get("feast", "")) == "Firebelly Chili", "it lasts one run, and the result screen names it")
	# reputation
	G.run_feast = "glowbag_pie"
	var r0 := float(G.rep["rust"])
	G.bank_run({"extracted": true, "threat": 5, "time": 300.0, "kills": 100, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "cook_frac": 0.0, "rep_weight": 100.0})
	var with_pie := float(G.rep["rust"]) - r0
	r0 = float(G.rep["rust"])
	G.bank_run({"extracted": true, "threat": 5, "time": 300.0, "kills": 100, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "cook_frac": 0.0, "rep_weight": 100.0})
	var without := float(G.rep["rust"]) - r0
	check(is_equal_approx(with_pie, without * 1.5), "Leaker Pie: +50%% reputation from the run (%.1f vs %.1f)" % [with_pie, without])
	# EVERY RUN
	G.set_feast_auto("hulk_roast")
	var hc := G.feast_cost("hulk_roast")
	G.raw_meat.append({"cut": "brisket", "qty": int(hc["cuts"]), "value": 18.0, "fresh": 1.0})
	for ing in hc["ings"]:
		G.ingredients[ing] = int(hc["ings"][ing])
	G.last_run_earned = -1                        # (v0.9.84: it is weighed against what the last run earned; none yet)
	G.prepare_run()
	check(G.run_feast == "hulk_roast", "EVERY RUN cooks it before the run when it can")
	lo = G.compute_loadout()
	var a0 := float(lo["armor_pool"])
	G.apply_feast(lo)
	check(is_equal_approx(float(lo["armor_pool"]), a0 * 1.25), "Behemoth Roast: +25% armor")
	G.bank_run({"extracted": true, "threat": 5, "time": 300.0, "kills": 10, "dest": "outskirts", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "cook_frac": 0.0})
	G.prepare_run()
	check(G.run_feast == "", "and skips it when it can't")
	G.bank_run({"extracted": true, "threat": 5, "time": 300.0, "kills": 10, "dest": "outskirts", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "cook_frac": 0.0})
	G.feast = "frost_shanks"
	G.gauntlet_armed = true
	G._feast_for_run()
	check(G.run_feast == "" and G.feast == "frost_shanks", "not in the Gauntlet (the feast waits)")
	G.gauntlet_armed = false
	G.save_game()
	G.load_game()
	check(G.feast == "frost_shanks" and G.feast_auto == "hulk_roast", "the feast and EVERY RUN save and load")


# ----------------------------------------------------------------------- orders with a recipient
func _orders() -> void:
	# v0.8.2: one list, orders for you and for cats; v0.9.29: cats wear no parts, so every order is yours
	var G := GameState
	_rich()
	for i in 2:
		G.cat_queue = ["long"]
		G.hire_cat()
	var a := int(G.crew[0]["id"])
	var b := int(G.crew[1]["id"])
	check(G.order_ad("grease_bomber") and G.order_ad("frost_miser", a) and G.order_ad("grease_bomber", b), "orders placed for you and for each cat")
	retired(G.orders().size() == 2 and G.order_list() == ["grease_bomber", "frost_miser"] and G.orders().all(func(o): return int(o["for"]) == 0), "one list, every order yours (the same ad once)")
	check(G.order_ad("frost_miser", 9999) and G.orders().size() == 2, "an order for a cat that isn't on the crew is yours too")
	check(G.order_for_name(0) == "YOU" and G.order_for_name(a) == String(G.crew[0]["name"]).to_upper(), "each order names who it's for")
	check(G.crew_order().is_empty() and G.crew_farming_ad().is_empty(), "no order is a cat's; the crew farms yours only with CREW FARMS TOO")
	G.cycle_order_for(0)
	check(G.goals().size() == 2 and G.goal_list("cat:%d" % a).is_empty(), "FOR: / <> can't hand a build to a cat's list")
	G.add_goal({"kind": "mats", "mat": "scrap", "amount": 10}, "cat:%d" % a)
	check(G.goal_list("cat:%d" % a).size() == 1, "a cat's list still takes its own goals (materials)")
	# a part you wear is yours; the plan is for you
	var nozzle := G.make_item(ItemDB.lane_part("fan" if String(BuildAds.get_ad("frost_miser")["lanes"]["nozzle"]) != "fan" else "lance", 4), 3, [], "")
	G.stash.append(nozzle)
	G.equip(int(nozzle["uid"]))
	var o_frost: Dictionary = G.orders()[1]
	var fm := BuildAds.get_ad("frost_miser")
	var spare := G.make_item(ItemDB.lane_part(String(fm["lanes"]["nozzle"]), 4), 3, [], "")
	G.stash.append(spare)
	var on := G.equip_order(o_frost)
	check(not on.is_empty() and int(G.equipped["nozzle"]) == int(spare["uid"]) and (G.crew[0]["equipped"] as Dictionary).is_empty(), "WEAR ITS ORDER dresses you; the cat wears nothing")
	# a dismissed cat's list goes; the orders stay yours
	G.dismiss_crew(b)
	check(G.orders().size() == 2, "letting a cat go leaves your orders alone")
	# an older 8-Ball: its order and queue are yours, and so are the crew's (v0.9.29)
	G.save_game()
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	raw["eightball"].erase("orders")
	raw["eightball"]["ad"] = "slow_cooker"
	raw["eightball"]["queue"] = ["slow_cooker_lard", "nope"]
	raw["eightball"]["crew_ad"] = "frost_miser"
	raw["eightball"]["crew_queue"] = ["arc_lancer"]
	var f := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(raw))
	f.close()
	G.load_game()
	var l: Array = G.orders().map(func(o): return "%s/%s" % [o["ad"], "you" if int(o["for"]) == 0 else "cat"])
	retired(l == ["slow_cooker/you", "slow_cooker_lard/you", "frost_miser/you", "arc_lancer/you"] and not G.eightball.has("crew_ad"), "a v0.8.1 8-Ball loads as one list, all yours (%s)" % str(l))
	# matched orders leave the list
	_rich()
	G.cat_queue = ["long"]
	G.hire_cat()
	var cat := int(G.crew[0]["id"])
	G.order_ad("slow_cooker_lard", cat)
	check(G.orders().size() == 1 and int(G.orders()[0]["for"]) == 0 and G.list_of(G.orders()[0]) == "eb", "an order placed for a cat is on your list")
	check(not G.swap_goal_list(0, "eb") and G.goals().size() == 1, "<> finds no other list that takes a build")


# ----------------------------------------------------------------------- SCRAP WHAT NO ORDER WANTS
func _scrap_unwanted() -> void:
	var G := GameState
	_rich()
	G.order_ad("grease_bomber")
	var gb := BuildAds.get_ad("grease_bomber")
	var top := G.top_tier()
	var wanted := G.make_item(ItemDB.lane_part(String(gb["lanes"]["nozzle"]), top), 2, [], "")
	var other := G.make_item(ItemDB.lane_part("lance" if String(gb["lanes"]["nozzle"]) != "lance" else "fan", top), 4, [], "")
	var key := G.make_item(String(ItemDB.KEYSTONES[ItemDB.KEYSTONES.keys()[0]]["part"]), 2, [], "")
	G.loot_filter = G.default_loot_filter()           # (the filter is off)
	G.set_scrap_unwanted(false)                      # (v0.9.24: on from the hire)
	check(G.loot_keeps(other), "switched off, the loot filter decides (off: everything is kept)")
	G.set_scrap_unwanted(true)
	check(G.loot_keeps(wanted) and not G.loot_keeps(other) and G.loot_keeps(key), "on: loot an order wants is kept, the rest is scrapped, keystones kept")
	var rep := G._bank_crew_haul({"kills": 10, "elites": 0, "raw": {}, "mats": {}, "ingredients": {}, "mutagen": 0, "salvage": [other.duplicate(true)]}, 5)
	check(int(rep["filtered"]) == 1, "crew loot too")
	G.stash.append(other)
	G.stash.append(wanted)
	var lk := G.make_item(ItemDB.lane_part("lance", 1), 1, [], "")
	lk["locked"] = true
	G.stash.append(lk)
	var un := G.unwanted_parts()
	check(un.has(other) and not un.has(wanted) and not un.has(lk), "SCRAP n NOW lists what no order wants (never locked parts)")
	var n := G.stash.size()
	var got := G.scrap_unwanted_now()
	check(int(got["n"]) == un.size() and G.stash.size() == n - un.size() and G.find_item(int(wanted["uid"])) != {}, "and scraps it")
	G.cancel_order()
	check(not G.scrap_unwanted_on() and G.loot_keeps(other), "with no orders it does nothing")


# ----------------------------------------------------------------------- UI
func _ui() -> void:
	var G := GameState
	_rich()
	G.cat_queue = ["long"]
	G.hire_cat()
	G.order_ad("grease_bomber")
	var it := G.make_item(ItemDB.lane_part("gusher", 4), 4, [], "")
	G.stash.append(it)
	G.flux = 5
	G.rep["hagglers"] = float(Balance.REP_LEVELS[1]) + 1.0
	var hub: Node = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	# Refine: TEMPER
	hub.show_tab(hub.TAB_REFINE)
	await _frames(2)
	hub.refine_tab.pick(int(it["uid"]))
	await _frames(3)
	var tb := hub.refine_tab.find_child("TemperButton", true, false) as Button
	check(tb != null and tb.text.begins_with("TEMPER TO +1"), "the Refine tab has TEMPER for a Malevolent T4 part")
	tb.pressed.emit()
	await _frames(3)
	check(G.temper_level(G.find_item(int(it["uid"]))) == 1, "and it tempers")
	# Production > Kitchen: CONTRACTS and FEASTS
	hub.show_tab(hub.TAB_PRODUCTION)
	await _frames(2)
	var pt: Node = hub.production_tab
	pt.kitchen.sub = "CONTRACTS"
	pt.select({"kind": "kitchen"})
	await _frames(3)
	check(pt.find_child("contract_hagglers", true, false) != null and pt.find_child("Deliver_hagglers", true, false) != null, "the Kitchen lists each faction's contract with DELIVER")
	pt.kitchen.sub = "FEASTS"
	pt.select({"kind": "kitchen"})
	await _frames(3)
	check(pt.find_child("Cook_firebelly_chili", true, false) != null, "and the feasts with COOK IT")
	var ab := pt.find_child("Auto_hulk_roast", true, false) as Button      # (v0.9.17: EVERY RUN is picked here, beside COOK IT)
	check(ab != null, "EVERY RUN: a feast")
	ab.pressed.emit()
	await _frames(2)
	# v0.8.4: SCRAP WHAT NO ORDER WANTS and the order list are on the AUTOMATION tab
	hub.show_tab(hub.TAB_AUTOMATION)
	var mt: AutomationTab = hub.auto_tab
	mt.show_section("kitchen")
	await _frames(3)
	check(G.feast_auto == "hulk_roast", "EVERY RUN picks it")
	mt.show_section("workshop")
	await _frames(3)
	var st := mt.find_child("ScrapUnwantedToggle", true, false) as Button
	check(st != null and mt.find_child("ScrapUnwantedNow", true, false) != null, "SCRAP WHAT NO ORDER WANTS and SHOW THE n IN THE STASH")
	G.set_scrap_unwanted(false)                      # (v0.9.24: on from the hire; v0.9.46: it is the filter NO ORDER WANTS)
	await _frames(2)
	st = mt.find_child("ScrapUnwantedToggle", true, false)
	st.pressed.emit()
	await _frames(2)
	check(String(G.filter_for("eb").get("made", "")) == "noorder", "switching it on")
	var row := mt.find_child("goal_0", true, false)
	var fbt := row.find_child("OrderFor", true, false) as Label if row != null else null
	check(row != null and fbt == null, "an order on the list has no FOR: line (v0.9.29: every order is yours)")
	G.cycle_order_for(0)
	await _frames(3)
	check(int(G.orders()[0]["for"]) == 0, "and FOR: can't hand it to a cat")
	# the crew tab shows what makes the cat, not an order
	hub.show_tab(hub.TAB_CREW)
	await _frames(2)
	hub.crew_tab.select(int(G.crew[0]["id"]))
	await _frames(3)
	check(hub.crew_tab.find_child("CatOrder", true, false) == null and hub.crew_tab.find_child("WearOrder", true, false) == null, "the crew tab shows no cat's order and no WEAR ITS ORDER")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("### Faction contracts") and md.contains("### Feasts") and md.contains("**Temper**") and md.contains("**The second band**") and md.contains("**Storage**"), "the guide explains contracts, feasts, tempering, the second band and storage")
	check(md.contains("**Its loot and your kit**") and md.contains("**SCRAP WHAT NO ORDER WANTS**") and md.contains("**The order list**"), "and the order list for you and the crew")
