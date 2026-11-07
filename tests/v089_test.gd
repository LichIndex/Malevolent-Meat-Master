extends Node
## v0.8.9 checks: the build's identity and the balance pass Brian adopted (the reworks proposal):
## the exotics (Maws a quarter of the stacks; Feed, Artery and Aorta with stack damage; the Wick's
## hot bonus, smaller on Hooch and Thermite; the Mitt's slow; the Heart and the Keg harder; Fryer Oil
## and Rad Syrup's flow riders), the affixes (Greasy down, Molten and Ionized up, rescaled in older
## saves; Toxic's cloud) and the keystones (Shoggoth Bladder, Double Distill, Afterburner, Blood Line).
##   godot --headless --path . res://tests/v089_test.tscn

const TEST_SAVE := "user://v089_test_save.json"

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
	var keep_setting := Settings.save_slot
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	_identity()
	_exotics()
	_affixes()
	_keystones()
	_rescale()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")) or f.begins_with("v089_old"):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.8.9 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.8.8")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5"] and str(e[2]) == "meatmaster_v088_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.8.8 save is offered, slot by slot")
	check(Wiki._version() in ["v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _b(id: String) -> Dictionary:
	return ExoticDB.get_exotic(id)["bonus"]


func _exotics() -> void:
	var maws := true
	for f in ExoticDB.FUEL_WORDS:
		var b := _b(ExoticDB.id_of(f, "nozzle", 2))
		if not is_equal_approx(float(b["mechanics"]["spread_share"]), 0.25) or not String(b["text"]).contains("a quarter of its stacks"):
			maws = false
	check(maws, "every Maw spreads a quarter of the stacks (was half)")
	check(is_equal_approx(float(_b("exo_lard_line_1")["stats"]["potency_pct"]), 0.15) and is_equal_approx(float(_b("exo_ion_line_2")["stats"]["potency_pct"]), 0.2)
		and int(_b("exo_napalm_line_3")["mechanics"]["primer_units"]) == 60 and is_equal_approx(float(_b("exo_napalm_line_3")["stats"]["potency_pct"]), 0.3),
		"the Feed, Artery and Aorta add stack damage (the Aorta a 60-unit primer too)")
	check(String(_b("exo_lard_line_3")["text"]).begins_with("LEFTOVERS"), "Lard's Aorta is still its signature")
	check(is_equal_approx(float(_b("exo_lard_igniter_1")["mechanics"]["hot_bonus"]), 0.2) and is_equal_approx(float(_b("exo_hooch_igniter_1")["mechanics"]["hot_bonus"]), 0.1)
		and is_equal_approx(float(_b("exo_thermite_igniter_1")["mechanics"]["hot_bonus"]), 0.1), "the Wick runs hot, a little less on Hooch and Thermite")
	var riders := true
	for id in ["exo_fryer_line_1", "exo_rad_line_1", "exo_fryer_igniter_1", "exo_rad_igniter_1", "exo_fryer_filter_1", "exo_rad_filter_1"]:
		if not is_equal_approx(float(_b(id)["stats"].get("flow_pct", 0.0)), 0.06):
			riders = false
	check(riders and is_equal_approx(float(_b("exo_rad_line_2")["stats"]["flow_pct"]), 0.09) and is_equal_approx(float(_b("exo_rad_line_3")["stats"]["flow_pct"]), 0.12)
		and is_equal_approx(float(_b("exo_rad_pump_2")["mechanics"]["hot_bonus"]), 0.25), "Fryer Oil and Rad Syrup exotics lift the gun's flow")
	check(is_equal_approx(float(_b("exo_fryer_filter_1")["stats"]["breaker_pct"]), 0.25) and not _b("exo_fryer_line_3")["stats"].has("potency_pct"), "(keeping what they had)")
	check(is_equal_approx(float(_b("exo_hooch_shroud_1")["mechanics"]["chill"]), 0.06) and is_equal_approx(float(_b("exo_lard_pump_3")["mechanics"]["swap_flow"]), 1.0)
		and is_equal_approx(float(_b("exo_lard_pump_3")["stats"]["potency_pct"]), 0.5), "the Mitt slows 6%; the Heart swaps in +100% flow and +50% damage")
	check(is_equal_approx(float(_b("exo_ion_tankmod_2")["mechanics"]["elite_bonus"]), 0.45) and int(_b("exo_ion_tankmod_2")["mechanics"]["deadeye"]) == 3, "the Keg: elites +45%, 3 stacks")
	check(String(_b("exo_hooch_shroud_3")["text"]).begins_with("PRESSURE COOKER") and String(_b("exo_rad_tankmod_3")["text"]).begins_with("HALF-LIFE"), "the signatures are untouched")
	# what a worn Maw does in the gun
	var G := GameState
	var it := G.make_item("exo_lard_nozzle_2", 4, [], "")
	G.stash.append(it)
	G.equipped["nozzle"] = int(it["uid"])
	var lo := G.compute_loadout()
	var ok := false
	for p in lo.get("tanks", []):
		if String(p.get("fuel", "")) == "fuel_lard" and is_equal_approx(float(p.get("behaviors", {}).get("spread_share", 0.0)), 0.25):
			ok = true
	check(ok, "a worn Lard Maw spreads a quarter of Lard's stacks in a run")


func _affixes() -> void:
	var A := ItemDB.AFFIXES
	check(is_equal_approx(float(A["greasy"]["min"]), 0.05) and is_equal_approx(float(A["greasy"]["max"]), 0.12), "Greasy +5-12% vs health (was 8-20%)")
	check(is_equal_approx(float(A["molten"]["min"]), 0.1) and is_equal_approx(float(A["molten"]["max"]), 0.25), "Molten +10-25% vs armor (was 8-20%)")
	check(is_equal_approx(float(A["ionized"]["min"]), 0.2) and is_equal_approx(float(A["ionized"]["max"]), 0.45), "Ionized +20-45% vs shields (was 8-20%)")
	var t: Dictionary = ItemDB.BEHAVIORS["toxic"]["mechanics"]
	check(int(t["cloud_stacks"]) == 2 and is_equal_approx(float(t["cloud_seconds"]), 2.0) and is_equal_approx(float(t["cloud_radius"]), 70.0), "Toxic: a 2-stack cloud for 2 s, 70 px")


func _keystones() -> void:
	var K := ItemDB.KEYSTONES
	check(is_equal_approx(float(K["shoggoth_bladder"]["mechanics"]["kill_refill"]), 2.0) and K["shoggoth_bladder"]["lines"].any(func(l): return l["stat"] == "regen_pct" and is_equal_approx(float(l["amount"]), -0.5)),
		"the Shoggoth Bladder: 2 units a kill, half the regen (was 1, none)")
	check(is_equal_approx(float(K["double_distill"]["mechanics"]["unit_cost"]), 1.5) and K["double_distill"]["lines"].any(func(l): return l["stat"] == "heat_pct" and is_equal_approx(float(l["amount"]), 0.15)),
		"Double Distill: 1.5 fuel a unit, 15% more heat (was 2, 30%)")
	check(is_equal_approx(float(K["afterburner"]["mechanics"]["afterburner"]), 1.3), "the Afterburner: flow x1.3 above 75% heat (was x1.6)")
	check(int(K["blood_line"]["mechanics"]["blood_line"]) == 30, "Blood Line: 1 armor or HP every 30 units (was 15)")
	check(String(K["double_distill"]["cost_text"]).contains("1.5 fuel") and String(K["blood_line"]["cost_text"]).contains("30 units") and String(K["afterburner"]["rule"]).contains("x1.3"),
		"and their cards say so")


func _rescale() -> void:
	var G := GameState
	G.new_game()
	var pw := float(ItemDB.QUALITIES[4]["power"])
	var it := G.make_item(ItemDB.lane_part("fan", 3), 4, [{"id": "greasy", "value": 0.2 * pw}, {"id": "molten", "value": 0.08 * pw}, {"id": "potent", "value": 0.1}], "")
	G.stash.append(it)
	G.library["filter"] = {"ionized": 0.2, "greasy": 0.2}
	G.save_game()
	var data = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	data["affix_ver"] = 2
	var f := FileAccess.open("user://v089_old_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	G._load_file("user://v089_old_save.json")
	var vals := {}
	for a in G.find_item(int(it["uid"]))["affixes"]:
		vals[a["id"]] = float(a["value"])
	check(absf(vals["greasy"] - 0.12 * pw) < 0.002 and absf(vals["molten"] - 0.1 * pw) < 0.002 and is_equal_approx(vals["potent"], 0.1),
		"a v0.8.8 save's rolls keep their place in the new ranges (a top Greasy stays top, a bottom Molten stays bottom)")
	check(absf(float(G.library["filter"]["ionized"]) - 0.45) < 0.002 and absf(float(G.library["filter"]["greasy"]) - 0.12) < 0.002, "the Library too")
	G.save_path = TEST_SAVE
	G.save_game()
	G._load_file(TEST_SAVE)
	check(absf(float(G.find_item(int(it["uid"]))["affixes"][0]["value"]) - 0.12 * pw) < 0.002, "and only once")
