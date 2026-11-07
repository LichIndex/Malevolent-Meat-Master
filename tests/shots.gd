extends Node
## Screenshot harness (needs a display, e.g. xvfb-run). Builds a mid-game
## save in user://shots_save.json, opens every Smokehouse screen and writes
## PNGs to the folder given as the first user arg.
##   godot --path . res://tests/shots.tscn -- /abs/out/dir

var out := ""
var hub: Control


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0] if args.size() > 0 else "user://shots"
	DirAccess.make_dir_recursive_absolute(out)
	GameState.save_path = "user://shots_save.json"
	GameState.new_game()
	_populate()
	_run.call_deferred()


func _populate() -> void:
	var g := GameState
	g.cash = 8450
	g.mats = {"scrap": 120.0, "bits": 64.0, "chem": 88.0}
	g.shards = 42
	g.stats["runs"] = 14
	g.stats["best_threat"] = 9
	g.stats["extractions"] = 10
	g.upgrades["engine"] = 1
	g.upgrades["workbench"] = 2
	g.upgrades["kitchen"] = 2
	g.upgrades["taste_spicy"] = 1
	g.upgrades["vat_chem"] = 1
	g.upgrades["catnip"] = 2
	g.upgrades["smoker"] = 1
	g.rep["rust"] = 75.0
	g.rep["glow"] = 12.0
	g.rep_rewards_claimed["rust"] = 2
	g.recipes.append("brimstone_rub")
	g.fatigue["rust"] = [0.12, 0.0, 0.04]
	g.still_blueprints = ["fuel_lard", "fuel_thermite", "fuel_ion"]
	g.expansions = 1
	for i in [2, 3]:
		g.plots[i]["open"] = true
	g.plots[0]["level"] = 4
	g.plots[0]["tank_level"] = 2
	g.plots[0]["attach"] = [{"id": "drip_feeder", "lvl": 2}, null, {"id": "thickener", "lvl": 1}, null]
	g.plots[1]["fuel"] = "fuel_thermite"
	g.plots[1]["level"] = 2
	g.plots[1]["tank_level"] = 0
	g.plots[1]["attach"] = [null, null, null, null]
	g.stats["best_threat"] = 22
	g.mutagen = 9
	g.shards = 140
	g.mats = {"scrap": 620.0, "bits": 410.0, "chem": 380.0}
	g.cash = 48450
	g.lane_blueprints = ["gusher", "capillary", "lance", "fan", "bloom", "rack", "carousel", "booster", "smoulder", "stoker", "distiller", "heatsink", "vent", "jerrycan", "drip"]
	g.library = {"igniter": {"sticky": 0.31, "molten": 0.4}, "nozzle": {"sticky": 0.22}}
	for b in ["line_gusher_t3", "nozzle_bloom_t3", "chassis_carousel_t2", "pump_booster_t2"]:
		var it := g.make_item(b, 2, [{"id": "sticky", "value": 0.12}])
		g.stash.append(it)
		g.equip(it["uid"])
	var ig := g.make_item("igniter_stoker_t3", 4, [{"id": "sticky", "value": 0.2}, {"id": "molten", "value": 0.25}, {"id": "bulging", "value": 0.18}], "spread")
	ig["touched"] = [1]
	g.stash.append(ig)
	g.stash.append(g.make_item("glacier_line", 2, [], ""))
	var fc := g.make_item("foundry_cradle", 3, [{"id": "molten", "value": 0.3}], "")
	g._shape_set_piece(fc, 3)
	g.stash.append(fc)
	g.stash.append(g.make_item("key_backdraft_ring", 3, [{"id": "sticky", "value": 0.2}], ""))
	g.stash.append(g.make_item("tankmod_drip_t2", 1, []))
	g.stash.append(g.make_item("shroud_vent_t1", 0, []))
	g.save_loadout("Bloom Brawler", "close range, thermite")
	g.save_loadout("Lancer test", "")
	g.board = [{"week": g.week_index(), "threat": 27, "time": 1260.0, "fuel": "fuel_thermite", "code": g.build_code(), "date": "2026-11-01", "extracted": true},
		{"week": g.week_index(), "threat": 24, "time": 1180.0, "fuel": "fuel_lard", "code": "", "date": "2026-11-01", "extracted": false}]
	g.set_tank_fuel(1, "fuel_thermite")
	g.armor_id = "armor_none"
	g.raw_meat = [{"cut": "ribs", "qty": 9, "value": 7.4, "fresh": 0.92}, {"cut": "shank", "qty": 14, "value": 4.2, "fresh": 0.61}]
	g.sauced_meat = [{"cut": "belly", "qty": 6, "value": 6.5, "fresh": 1.0, "taste": [3.0, 0.0, 3.0], "value_mult": 1.0, "recipe": "basic_rub"}]
	g.cooked_meat = [{"cut": "ribs", "qty": 5, "value": 7.0, "fresh": 1.0, "taste": [4.0, 1.0, 3.0], "value_mult": 1.1, "recipe": "brimstone_rub"}]
	g.sauces.append({"recipe": "brimstone_rub", "taste": [4.0, 1.0, 3.0], "portions": 20, "value_mult": 1.1})
	g.pots = [{"recipe": "basic_rub", "taste": [2.0, 0.0, 3.0], "portions": 20, "value_mult": 1.0, "end": g.now() + 95.0}]
	g.ingredients["ghost_chili_paste"] = 1
	g.cat_queue = ["long", "mutant", "short", "short", "hairless", "long", "long"]
	g.parked = "rust_flats"
	g.destination = "rust_flats"
	g.heat_dial["rust_flats"] = 2
	g.save_game()


func _wait(n := 4) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(shot_name: String) -> void:
	await _wait(3)
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(shot_name + ".png"))
	print("shot ", shot_name)


func _run() -> void:
	hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _wait(8)
	await _shot("01_loadout")
	var lt: LoadoutTab = hub.loadout_tab
	lt._select({"kind": "tank", "mount": 1})
	await _shot("02_loadout_tank")
	lt._select({"kind": "loadouts"})
	lt._lo_sel = 0
	lt._refresh_details()
	await _shot("02b_loadouts")
	for it in GameState.stash:
		if it["base"] == "key_backdraft_ring":
			lt._select({"kind": "item", "uid": it["uid"]})
	await _shot("02c_keystone_item")
	for it in GameState.stash:
		if it["base"] == "foundry_cradle":
			lt._select({"kind": "item", "uid": it["uid"]})
	await _shot("03_loadout_set_item")
	hub.show_tab(hub.TAB_PRODUCTION)
	var pt: ProductionTab = hub.production_tab
	pt.set_map_open(true, false)
	pt.select({"kind": "plot", "i": 0})
	await _shot("04_prod_still")
	pt.select({"kind": "plot", "i": 2})
	await _shot("05_prod_empty_plot")
	pt.select({"kind": "plot", "i": 5})
	await _shot("06_prod_locked")
	pt.select({"kind": "garage"})
	await _shot("07_prod_garage")
	pt.select({"kind": "workbench"})
	await _shot("10b_bench_library")
	pt.set_map_open(false, false)            # v0.7.7: the folded map
	await _shot("07b_prod_map_hidden")
	pt.select({"kind": "garage"})
	await _shot("07c_prod_hidden_garage")
	pt.set_map_open(true, false)
	# v0.7.7: the CRAFT and REFINE tabs
	hub.show_tab(hub.TAB_CRAFT)
	var ct: CraftTab = hub.craft_tab
	ct.show_page("PARTS")
	await _shot("08_bench_craft")
	ct.show_page("SETS")
	await _shot("09_bench_sets")
	ct.show_page("BENCH")
	await _shot("09b_bench_bench")
	# v0.7.8: exotic parts (Sewer Kings at level 3 with favor, one blueprint owned)
	GameState.rep["sewer"] = 200.0
	GameState.favor["sewer"] = 340.0
	GameState.exotic_blueprints = ["exo_lard_igniter_1"]
	GameState.exo_mats["exo_tallow"] = 14
	ct.exo_fuel = "fuel_lard"
	ct.show_page("EXOTICS")
	await _shot("09c_exotics")
	# v0.7.9: the SHOWROOM (the first ad, then a filtered list with the Frost Miser)
	hub.show_tab(hub.TAB_SHOWROOM)
	var shw: ShowroomTab = hub.showroom_tab
	shw.set_arch("")
	shw.show_ad("grease_bomber")
	await _shot("09d_showroom")
	shw._scroll.scroll_vertical = 600
	await _shot("09e_showroom_box")
	shw.set_arch("Miser")
	shw.show_ad("frost_miser")
	await _shot("09f_showroom_miser")
	shw.set_arch("")
	hub.show_tab(hub.TAB_REFINE)
	var rt: RefineTab = hub.refine_tab
	for it in GameState.stash:
		if it["base"] == "igniter_stoker_t3":
			rt.pick(int(it["uid"]))
	rt.wb.recal_index = 0
	rt.refresh_panel()
	await _shot("10_bench_refine")
	rt.slot_i = RefineTab.SLOT_IDS.find("igniter")
	rt._slot.select(rt.slot_i)
	rt._fill_lanes()
	rt.refresh_panel()
	await _shot("10c_refine_filtered")
	hub.show_tab(hub.TAB_PRODUCTION)
	pt.select({"kind": "kitchen"})
	await _shot("11_kitchen_brew")
	pt.kitchen.sub = "SAUCES"
	pt.select({"kind": "kitchen"})
	await _shot("12_kitchen_sauces")
	pt.kitchen.sub = "MEAT"
	pt.select({"kind": "kitchen"})
	await _shot("13_kitchen_meat")
	pt.select({"kind": "pantry"})
	await _shot("14_pantry")
	pt.select({"kind": "dev", "id": "vat_chem"})
	await _shot("15_vat")
	hub.show_tab(hub.TAB_MAP)
	var mt: MapTab = hub.map_tab
	mt._select("rust_flats")
	await _shot("16_map_rust")
	# v0.7.7: START THREAT and the Magic 8-Ball, further down the panel
	GameState.best_threat_at["rust_flats"] = 16
	GameState.hire_eightball()
	GameState.set_eightball(true)
	GameState.set_start_dial("rust_flats", 6)
	mt._select("rust_flats")
	await _wait(3)
	var sr: Control = mt.find_child("StartRow", true, false)
	if sr:
		mt._scroll.ensure_control_visible(sr)
	await _shot("16b_map_start_eightball")
	GameState.set_eightball(false)
	GameState.set_start_dial("rust_flats", 0)
	mt._select("sewer_delta")
	await _shot("17_map_sewer")
	mt._select("outskirts")
	await _shot("18_map_outskirts")
	mt._select("gauntlet")
	mt._board_row = 0
	mt._rebuild()
	await _shot("18b_map_gauntlet")
	hub.cat_panel._high_five()
	await _wait(2)
	await _shot("19_cat_highfive")
	hub.show_tab(hub.TAB_LOADOUT)
	hub.open_status()
	await _wait(4)
	await _shot("20_flamethrower_status")
	hub.game_menu.close()
	hub.open_menu()
	await _shot("21_game_menu")
	hub.game_menu._open_settings()
	await _shot("22_settings")
	hub.game_menu.settings.close()
	Tuning.set_value("density", 0.8)                 # v0.7.7: the BALANCE menu, one number changed and one locked
	Tuning.set_locked("tough", true)
	hub.game_menu._open_balance()
	await _shot("22b_balance")
	Tuning.set_locked("tough", false)
	Tuning.reset_all()
	hub.game_menu.close()
	hub.queue_free()
	await _wait(2)
	# a run in progress: HUD, pause menu, status sheet
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _wait(100)
	await _shot("25_run_hud")
	run._add_mutator("swarm")
	run._add_mutator("heat_wave")
	run.mutagen = 3
	await _wait(10)
	await _shot("25b_run_hud_infested")
	run.hud.toggle_pause()
	await _shot("26_run_pause")
	run.hud._menu._open_status()
	await _shot("27_run_status")
	get_tree().paused = false
	run.queue_free()
	await _wait(2)
	var menu: Control = load("res://scenes/main_menu.tscn").instantiate()
	add_child(menu)
	await _wait(30)
	await _shot("23_main_menu")
	menu._show_confirm(true)
	await _shot("24_new_game_confirm")
	get_tree().quit()
