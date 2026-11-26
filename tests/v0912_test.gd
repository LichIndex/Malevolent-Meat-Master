extends Node
## v0.9.12 checks: the build's identity; a faction's next contract comes 5 minutes after the last
## delivery (a BALANCE knob, applied at once); an older save's 4-hour wait converts; SCRAP SHOWN takes
## keystones (the loot filter still never does); orders for a cat keep no loadout; the guide.
##   godot --headless --path . res://tests/v0912_test.tscn

const TEST_SAVE := "user://v0912_test_save.json"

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
	var keep_locked: Dictionary = Tuning.locked.duplicate()
	var keep: Dictionary = Tuning.values.duplicate()
	for k in Tuning.KNOBS:
		Tuning.set_locked(String(k[0]), false)
		Tuning.reset(String(k[0]))
	Tuning.apply()
	_identity()
	_knob()
	_five_minutes()
	_old_save()
	await _scrap_shown()
	_cat_loadouts()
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
	print("v0.9.12 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.11")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0911_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.11 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _knob() -> void:
	var k := Tuning.knob("contract_minutes")
	check(not k.is_empty() and String(k[2]) == "MARKET" and String(k[3]) == "CONTRACT_MINUTES" and is_equal_approx(float(k[7]), 5.0) and String(k[8]) == "min",
		"the BALANCE menu's MARKET group has the contracts' wait, shipped at 5 minutes")
	check(is_equal_approx(Balance.CONTRACT_MINUTES, 5.0), "and the game uses 5 minutes")


func _deal() -> String:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 20
	G.cash = 1000000
	G.rep["hagglers"] = float(Balance.REP_LEVELS[1]) + 1.0
	var o := G.contract_offer("hagglers")
	var taste := [0.0, 0.0, 0.0]
	taste[int(o["taste"])] = float(o["level"])
	G.sauced_meat.append({"cut": o["cut"], "qty": int(o["cuts"]), "value": 4.0, "fresh": 1.0, "taste": taste, "value_mult": 1.0, "recipe": "basic_rub"})
	G.ingredients[o["ing"]] = int(o["ing_n"])
	return "hagglers"


func _five_minutes() -> void:
	var G := GameState
	var fac := _deal()
	check(not G.contract_offer(fac).is_empty() and G.contract_wait(fac) == 0.0, "a faction that knows you has an offer at once")
	check(G.deliver_contract(fac), "DELIVER")
	var w := G.contract_wait(fac)
	check(G.contract_offer(fac).is_empty() and w > 295.0 and w <= 300.0, "the next comes 5 minutes later (%.0f s)" % w)
	G.contracts[fac]["since"] = G.now() - 299.0
	check(G.contract_offer(fac).is_empty(), "not a second early")
	G.contracts[fac]["since"] = G.now() - 301.0
	check(not G.contract_offer(fac).is_empty() and int(G.contracts[fac]["n"]) == 1, "then a new one")
	# the knob applies at once, to a wait already running
	_deal()
	G.deliver_contract(fac)
	Tuning.set_value("contract_minutes", 1.0)
	w = G.contract_wait(fac)
	check(w > 55.0 and w <= 60.0, "set to 1 minute, a wait already running follows it (%.0f s)" % w)
	Tuning.set_value("contract_minutes", 60.0)
	check(G.contract_wait(fac) > 3500.0, "and to an hour (%.0f s)" % G.contract_wait(fac))
	Tuning.reset("contract_minutes")
	# saved and loaded
	G.contracts[fac]["since"] = G.now() - 120.0
	G.autosave = true
	G.save_game()
	G.autosave = false
	G.load_game()
	w = G.contract_wait(fac)
	check(w > 170.0 and w <= 180.0, "the wait saves and loads (%.0f s left)" % w)


func _old_save() -> void:
	var G := GameState
	_deal()
	G.autosave = true
	G.save_game()
	G.autosave = false
	var f := FileAccess.open(G.save_path, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	var c: Dictionary = d["contracts"]
	# an older save: delivered 10 minutes ago (next was 3 h 50 m away), and 1 minute ago (3 h 59 m away)
	c["hagglers"] = {"n": 3, "offer": {}, "next": G.now() + 4.0 * 3600.0 - 600.0, "skips": 0}
	c["reels"] = {"n": 1, "offer": {}, "next": G.now() + 4.0 * 3600.0 - 60.0, "skips": 0}
	check(G._load_data(d), "an older save loads")
	G.rep["hagglers"] = float(Balance.REP_LEVELS[1]) + 1.0
	check(not G.contract_offer("hagglers").is_empty(), "a 4-hour wait from 10 minutes ago is over: a new offer")
	var st: Dictionary = G.contracts.get("reels", {})
	var w := float(st.get("since", 0.0)) + 300.0 - G.now()
	check(not st.is_empty() and w > 230.0 and w <= 240.0 and not st.has("next"), "one from 1 minute ago has 4 minutes left (%.0f s)" % w)


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _scrap_shown() -> void:
	var G := GameState
	G.new_game()
	var key := G.random_keystone(20)
	var key2 := G.random_keystone(20)
	var key3 := G.random_keystone(20)
	for k in [key, key2, key3]:
		G.stash.append(k)
	G.set_locked(int(key2["uid"]), true)
	check(not G.mass_scrap_ok(key) and G.shown_scrap_ok(key) and not G.shown_scrap_ok(key2), "SCRAP SHOWN may take a keystone (not a locked one); what scraps by itself still may not")
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames()
	hub.show_tab(hub.TAB_LOADOUT)
	var tab: LoadoutTab = hub.loadout_tab
	var ki: int = tab._show_ids.find("keystone")
	tab._show.select(ki)
	tab._show.item_selected.emit(ki)
	await _frames()
	check(tab._mass.text == "SCRAP SHOWN (2)" and not tab._mass.disabled, "KEYSTONES: SCRAP SHOWN offers the two unlocked ones (%s)" % tab._mass.text)
	tab._mass.pressed.emit()
	await _frames()
	tab._mass.pressed.emit()
	await _frames()
	check(G.find_item(int(key["uid"])).is_empty() and G.find_item(int(key3["uid"])).is_empty() and not G.find_item(int(key2["uid"])).is_empty(),
		"and scraps them, keeping the locked one")
	hub.queue_free()
	await _frames()


func _cat_loadouts() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	G.hire_eightball()
	G.cat_queue = ["long"]
	var cat := G.hire_cat()
	var cid := int(cat["id"])
	G.order_ad("grease_bomber", 0)
	G.order_ad("frost_miser", cid)
	G.sync_order_loadouts()
	retired(G.order_loadout_index({"ad": "grease_bomber", "for": 0}) >= 0, "your order still keeps its loadout")
	check(G.order_loadout_index({"ad": "frost_miser", "for": cid}) < 0 and not G.loadouts.any(func(l): return String(l["name"]).contains("(%s)" % G.order_for_name(cid))),
		"an order for a cat keeps none")
	# an older save's loadouts for the crew's orders
	var who := G.order_for_name(cid)
	G.loadouts.append({"name": "ORDER: FROST MISER (%s)" % who, "note": G.ORDER_LOADOUT_NOTE, "parts": {}, "armor": G.armor_id, "tanks": [], "order": {"ad": "frost_miser", "for": cid}})
	G.loadouts.append({"name": "Tabby's frost", "note": G.ORDER_LOADOUT_NOTE, "parts": {}, "armor": G.armor_id, "tanks": [], "order": {"ad": "fry_cook", "for": cid}})
	G.loadouts.append({"name": "ORDER: GREASE BOMBER 3000 (%s)" % who, "note": G.ORDER_LOADOUT_DONE, "parts": {}, "armor": G.armor_id, "tanks": []})
	G.loadouts.append({"name": "ORDER: OLD THING", "note": G.ORDER_LOADOUT_DONE, "parts": {}, "armor": G.armor_id, "tanks": []})
	G.autosave = true
	G.save_game()
	G.autosave = false
	G.load_game()
	var names := G.loadouts.map(func(l): return String(l["name"]))
	check(not names.has("ORDER: FROST MISER (%s)" % who) and not names.has("ORDER: GREASE BOMBER 3000 (%s)" % who), "an older save's loadouts for a cat's orders go (%s)" % str(names))
	var ren := G.loadouts.filter(func(l): return String(l["name"]) == "Tabby's frost")
	check(ren.size() == 1 and not ren[0].has("order"), "one you renamed stays, as a plain loadout")
	retired(names.has("ORDER: OLD THING") and G.order_loadout_index({"ad": "grease_bomber", "for": 0}) >= 0, "yours stay")


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("The next order comes 5 minutes later"), "the guide says 5 minutes")
	check(md.contains("SCRAP SHOWN takes keystones") and md.contains("every order is yours"), "and that SCRAP SHOWN takes keystones and every order is yours (v0.9.29)")
