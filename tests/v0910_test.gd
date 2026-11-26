extends Node
## v0.9.10 checks (the economy defaults): the build's identity; the BALANCE menu's 1.0 (and its wave
## numbers) now mean the new defaults: the counter 25 times as fast, cuts worth a tenth, the three
## materials 5 times the crafting cost (Sprinkles, Shards and Mutagen unchanged), favor 3 times the
## price, half as many mutants twice as tough, a full crowd at threat 0, 35% from threat 12, 0.85
## (v0.9.13 took the waves, the toughness and the price back: those checks follow the current defaults);
## sales kept exact under a Sprinkle a cut; an older save's meat rescaled once; the 8-Ball helping the
## crew with its orders; the chef cooking and delivering contracts; the Mystery Meat Farm; the guide.
##   godot --headless --path . res://tests/v0910_test.tscn

const TEST_SAVE := "user://v0910_test_save.json"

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
	var keep_locked: Dictionary = Tuning.locked.duplicate()
	var keep: Dictionary = Tuning.values.duplicate()
	for k in Tuning.KNOBS:
		Tuning.set_locked(String(k[0]), false)
		Tuning.reset(String(k[0]))
	_identity()
	_defaults()
	_sales()
	_old_meat()
	_help_crew()
	_chef_contracts()
	_meat_farm()
	_guide()
	for id in keep:
		Tuning.set_value(id, keep[id])
	for id in keep_locked:
		Tuning.set_locked(id, true)
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.10 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.9")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v099_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.9 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _knob(id: String) -> Array:
	for k in Tuning.KNOBS:
		if String(k[0]) == id:
			return k
	return []


func _defaults() -> void:
	var G := GameState
	# the menu's numbers as shipped: every multiplier at 1.0, the wave numbers at the new defaults
	for id in ["price", "tough", "craft_cash", "craft_scrap", "craft_bits", "craft_chem", "craft_shards", "exotic_favor"]:      # (v0.9.26: no counter speed, no Mutagen)
		check(is_equal_approx(float(_knob(id)[7]), 1.0) and is_equal_approx(Tuning.value(id), 1.0), "the BALANCE menu's %s ships at 1.0" % id)
	# v0.9.63: the wave shares and the density knob are gone: five settings, shipped at the menu's numbers
	check(is_equal_approx(Balance.WAVES_PER_MIN, float(_knob("waves_min")[7])) and Balance.WAVE_START == int(_knob("wave_start")[7]) and Balance.WAVE_CAP == int(_knob("wave_cap")[7])
		and is_equal_approx(Balance.TOUGH_PER_THREAT, float(_knob("tough_level")[7])) and is_equal_approx(Balance.BITE_EVERY, float(_knob("bite_every")[7])), "the five wave settings ship at the menu's numbers")
	# what 1.0 means now
	G.new_game()
	G.upgrades["counter"] = 0
	check(is_equal_approx(G.sell_interval(), 10.0 / 25.0), "the counter sells 25 times as fast (a cut every %.2f s)" % G.sell_interval())
	check(is_equal_approx(Balance.toughness(), 1.0), "toughness at 1.0")
	Tuning.apply()                           # (back to the menu's numbers)
	var c := Balance.tune_craft_cost({"cash": 1000, "scrap": 10, "bits": 12, "chem": 8, "shards": 20, "mutagen": 2})
	check(int(c["cash"]) == 1000 and int(c["scrap"]) == 50 and int(c["bits"]) == 60 and int(c["chem"]) == 40 and int(c["shards"]) == 20 and int(c["mutagen"]) == 2,
		"crafting: the three materials cost 5 times as much, Sprinkles, Shards and Mutagen the same (%s)" % str(c))
	var xid := String(ExoticDB.for_fuel("fuel_lard")[0])
	check(G.exotic_favor_cost(xid) == 360, "an exotic blueprint costs 360 favor (3 times 120; %d)" % G.exotic_favor_cost(xid))
	# the crew's (and the Shoggoth's) estimate of what a kit holds
	var p0 := G.hold_for_power(1000.0, "outskirts")
	Balance.TUNE_TOUGH = 0.5
	var p1 := G.hold_for_power(1000.0, "outskirts")
	Tuning.apply()
	check(p0 < p1, "the crew's estimate counts the tougher mutants (%.1f at the new defaults, %.1f at the old)" % [p0, p1])


func _sales() -> void:
	var G := GameState
	G.new_game()
	G.parked = "outskirts"
	var lot := {"cut": "drumettes", "qty": 10, "value": 0.3, "fresh": 1.0, "taste": [0, 0, 0], "value_mult": 1.0, "recipe": "basic_rub"}
	G.cooked_meat = [lot]
	var before := G.cash
	var sum := 0.0
	var t := Time.get_unix_time_from_system()
	for i in 10:
		sum += G._sell_one(t)
	check(sum > 0.0 and sum < 10.0 and G.cash - before == int(floor(sum + 0.0001)), "cuts under a Sprinkle add up (10 sold for %.2f: +%d)" % [sum, G.cash - before])


func _old_meat() -> void:
	var G := GameState
	G.new_game()
	G.autosave = true
	G.raw_meat = [{"cut": "shank", "qty": 5, "value": 2.0, "fresh": 1.0}]
	G.save_game()
	G.autosave = false
	var f := FileAccess.open(G.save_path, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text()) if f else {}
	if d.is_empty():
		check(false, "(the test can build a save)")
		return
	check(int(d.get("econ_ver", 0)) == G.ECON_VER and G._load_data(d.duplicate(true)) and is_equal_approx(float(G.raw_meat[0]["value"]), 2.0), "this build's own meat loads as it was")
	d["econ_ver"] = 1                            # (v0.9.13: a v0.9.10 to v0.9.12 save's meat, worth a tenth, is rescaled to the current price)
	d["raw_meat"] = [{"cut": "shank", "qty": 5, "value": 2.0, "fresh": 1.0}]
	d["cooked_meat"] = [{"cut": "ribs", "qty": 3, "value": 3.0, "fresh": 1.0, "taste": [1, 0, 1], "value_mult": 1.0, "recipe": "basic_rub"}]
	check(G._load_data(d) and is_equal_approx(float(G.raw_meat[0]["value"]), 2.0 * Balance.MEAT_VALUE_BASE / 0.1) and is_equal_approx(float(G.cooked_meat[0]["value"]), 3.0 * Balance.MEAT_VALUE_BASE / 0.1),
		"a v0.9.10 save's meat (a tenth) is rescaled to the current price")


func _help_crew() -> void:
	var G := GameState
	G.new_game()
	G.cash = 100000
	G.hire_eightball()
	G.cat_queue = ["long"]
	G.hire_cat()
	var cat := int(G.crew[0]["id"])
	G.set_eightball_idle("help")
	check(String(G.eightball["idle"]) == "help", "the 8-Ball's empty list helps the crew (v0.9.18: the one idle)")
	check(not String(G.idle_plan("eb").get("why", "")).begins_with("helping the crew"), "with no crew order it fights where reputation is lowest")
	G.order_ad("grease_bomber", cat)
	check(G.goal_list("eb").size() == 1 and G.crew_unmet_order().is_empty(), "an order for the cat is on your list (v0.9.29: cats wear no parts)")
	var p := G.idle_plan("eb")
	check(not String(p.get("why", "")).begins_with("helping the crew"), "so its runs work your order, not a crew order (%s)" % String(p.get("why", "")))
	check(G.eightball_dest() == String(p["dest"]), "and that's where the 8-Ball goes")
	G.set_crew_idle("help")
	G.set_eightball_idle("help")
	check(WorldDB.DESTINATIONS.has(String(G.idle_plan("crew").get("dest", ""))), "both helping each other doesn't loop")


func _chef_contracts() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	G.stats["best_threat"] = 30
	G.upgrades["engine"] = 9
	for f in WorldDB.FACTIONS:
		G.rep[f] = 200.0
	G.recipes = WorldDB.RECIPES.keys()
	for ing in WorldDB.INGREDIENTS:
		G.ingredients[ing] = 20
	G.hire_chef()
	var fac := ""
	for f in WorldDB.FACTION_ORDER:
		if not G.contract_offer(f).is_empty():
			fac = f
			break
	if fac == "":
		check(false, "(an open contract to test with)")
		return
	var o := G.contract_offer(fac)
	for f in WorldDB.FACTION_ORDER:              # (one contract at a time: the rest wait)
		if f != fac:
			G.contracts[f] = {"n": 0, "offer": {}, "since": G.now() + 99999.0}
	G.ingredients[o["ing"]] = int(o["ing_n"]) + 3
	G.raw_meat = [{"cut": o["cut"], "qty": int(o["cuts"]) + 20, "value": 1.0, "fresh": 1.0},
		{"cut": "drumettes" if o["cut"] != "drumettes" else "shank", "qty": 40, "value": 1.0, "fresh": 1.0}]
	G.sauces = []
	G.pots = []
	check(not G.chef_contracts_on(), "the chef leaves contracts alone at first")
	G.set_chef_contracts(true)
	check(G.chef_contracts_on() and G.pots.size() >= 1 and G._sauce_fits_contract(G.pots[0]["taste"], o), "on: it brews a sauce that meets the %s contract's taste" % fac)
	check(int(G.ingredients[o["ing"]]) >= int(o["ing_n"]), "and keeps the contract's ingredient for it")
	var raw_c := 0
	for l in G.raw_meat:
		if l["cut"] == o["cut"]:
			raw_c += int(l["qty"])
	check(raw_c == int(o["cuts"]) + 20, "it doesn't sauce the contract's cut for the market meanwhile")
	var before_flux := int(G.chef.get("contracts_done", 0))     # (v0.9.26: a contract pays favor, not Flux; count deliveries)
	var t := G.now()
	for i in 40:                                 # brew time passes; the chef sauces and delivers
		t += 300.0
		G._tick_systems(300.0, t)
		if int(G.chef.get("contracts_done", 0)) > before_flux:
			break
	check(int(G.chef.get("contracts_done", 0)) == 1 and G.flux == 0, "it sauces the cuts and delivers the contract (paid in favor; v0.9.26)")
	# the smoker leaves a contract's cuts alone
	G.contracts[fac] = {"n": 5, "offer": {}, "since": 0.0}
	var o2 := G.contract_offer(fac)
	G.sauced_meat = [{"cut": o2["cut"], "qty": 10, "value": 1.0, "fresh": 1.0, "taste": [5.0, 5.0, 5.0], "value_mult": 1.0, "recipe": "basic_rub"}]
	G.smoker = []
	G._fill_smoker()
	check(G.smoker_count() == 0 and G.sauced_count() == 10, "the smoker leaves the cuts a contract counts")
	G.set_chef_contracts(false)
	G._fill_smoker()
	check(G.smoker_count() == 10, "with it off they smoke as before")


func _meat_farm() -> void:
	var G := GameState
	G.new_game()
	check(WorldDB.PLOT_COUNT == 7 and G.plots.size() == 7 and (WorldDB.EXPANSIONS[-1]["plots"] as Array) == [6], "seven still plots; the last expansion opens the seventh")
	check(not G.meat_farm_built() and is_inf(G.meat_farm_next()), "no farm in a new game")
	G.cash = 0
	check(not G.buy_meat_farm(), "it costs %s" % G.cost_text(G.meat_farm_cost()))
	G.cash = 10000
	check(G.buy_meat_farm() and G.meat_farm_built() and G.cash == 10000 - int(Balance.MEAT_FARM_COST["cash"]), "bought any time, no expansions needed")
	G.raw_meat = []
	var t := G.now()
	G._tick_systems(299.0, t)
	check(G.raw_count() == 0, "nothing before 5 minutes")
	G._tick_systems(2.0, t + 2.0)
	check(G.raw_count() == 100 and G.raw_meat.all(func(l): return is_equal_approx(float(l["value"]), float(WorldDB.CUTS[l["cut"]]["base"]) * Balance.MEAT_VALUE_BASE)),
		"a harvest: 100 raw cuts, worth a threat-0 drop")
	check(G.raw_meat.map(func(l): return l["cut"]).size() >= 3, "a mix of cuts")
	G._tick_systems(3600.0, t + 3600.0)
	check(G.raw_count() == 100 + 12 * 100 and G.raw_meat.size() <= WorldDB.CUTS.size(), "an hour away: 12 more harvests, one lot per cut")
	# the BALANCE menu
	check(not Tuning.knob("farm_cuts").is_empty() and not Tuning.knob("farm_minutes").is_empty(), "the BALANCE menu has the farm's numbers")
	Tuning.set_value("farm_cuts", 250.0)
	Tuning.set_value("farm_minutes", 2.0)
	G.raw_meat = []
	G.meat_farm["acc"] = 0.0
	G._tick_systems(121.0, t + 4000.0)
	check(G.raw_count() == G.meat_farm_cuts() and G.meat_farm_cuts() == mini(250, int(floor(float(G.pot_count() * Balance.BATCH_PORTIONS) * 120.0 / G.brew_time()))) and is_equal_approx(G.meat_farm_interval(), 120.0),
		"250 every 2 minutes from the menu, capped at what the pots sauce in 2 minutes (v0.9.18: %d)" % G.meat_farm_cuts())
	Tuning.reset("farm_cuts")
	Tuning.reset("farm_minutes")
	# saved, and an older save's 8th plot
	G.autosave = true
	G.save_game()
	G.autosave = false
	var f := FileAccess.open(G.save_path, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text()) if f else {}
	check(G._load_data(d.duplicate(true)) and G.meat_farm_built(), "the farm is saved")
	var plots: Array = []
	for i in 8:
		plots.append({"open": true, "fuel": "", "level": 0, "tank_level": 0, "attach": [null, null, null, null]})
	plots[0]["fuel"] = "fuel_lard"
	plots[7] = {"open": true, "fuel": "fuel_napalm", "level": 3, "tank_level": 2, "attach": [null, null, null, null]}
	d["plots"] = plots
	d.erase("meat_farm")
	d["expansions"] = 3
	check(G._load_data(d) and G.plots.size() == 7 and G.fuel_built("fuel_napalm") and G.plots.any(func(p): return p["fuel"] == "fuel_napalm" and int(p["level"]) == 3),
		"an older save's still on the 8th plot moves to an empty plot, levels and all")
	check(G.meat_farm_built() and G.load_notes.any(func(n): return String(n).contains("Mystery Meat Farm")), "and the opened 8th plot becomes its farm (and it says so)")


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("sells the moment it is smoked"), "the guide says smoked meat sells at once (v0.9.26; the counter had a speed before)")
	check(md.contains("| Drudge Shank |") and md.contains("◆" + Wiki._n(float(WorldDB.CUTS["shank"]["base"]) * Balance.MEAT_VALUE_BASE)), "and the cuts' values at the current price")
	check(md.contains("Mystery Meat Farm") and md.contains("flies for the first unmet build on the crew's list") and md.contains("CONTRACTS FIRST"), "and the farm, HELP (the crew's orders) and the chef's contracts")
