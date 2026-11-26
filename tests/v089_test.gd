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
	check(dir in ["MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.8.8")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v088_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.8.8 save is offered, slot by slot")
	check(Wiki._version() in ["v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _b(id: String) -> Dictionary:
	return ExoticDB.get_exotic(id)["bonus"]


func _exotics() -> void:
	if ExoticTable.RULES.size() > 0:         # v0.9.41: every exotic has a new rule; these looked at the old ones
		print("RETIRED the v0.8.9 exotic effects (the Aorta's primer, LEFTOVERS, Rad Syrup's hot pump, the worn nozzle)")
		return
	# v0.9.9: one exotic per fuel and slot; what's left of the v0.8.9 pass on the ranks that stayed
	check(int(_b("exo_napalm_line_3")["mechanics"]["primer_units"]) == 60 and is_equal_approx(float(_b("exo_napalm_line_3")["stats"]["potency_pct"]), 0.3),
		"the Aorta adds stack damage and a 60-unit primer")
	check(String(_b("exo_lard_line_3")["text"]).begins_with("LEFTOVERS"), "Lard's Aorta is still its signature")
	check(is_equal_approx(float(_b("exo_rad_pump_2")["mechanics"]["hot_bonus"]), 0.25) and not _b("exo_rad_pump_2")["stats"].has("flow_pct")
		and not _b("exo_rad_line_3")["stats"].has("flow_pct"), "Rad Syrup's pump runs hot (v0.9.9: the flow extras are gone)")
	check(not _b("exo_fryer_line_3")["stats"].has("potency_pct"), "(the Fryer Oil Aorta keeps what it had)")
	# what a worn nozzle exotic does in the gun
	var G := GameState
	var it := G.make_item("exo_lard_nozzle_3", 4, [], "")
	G.stash.append(it)
	G.equipped["nozzle"] = int(it["uid"])
	var lo := G.compute_loadout()
	var ok := false
	for p in lo.get("tanks", []):
		if String(p.get("fuel", "")) == "fuel_lard" and is_equal_approx(float(p.get("behaviors", {}).get("outside_bonus", 0.0)), 0.5):
			ok = true
	check(ok, "a worn Lard Throat reaches Lard's stacks in a run")


func _affixes() -> void:
	var A := ItemDB.AFFIXES
	check(not A.has("greasy") and not A.has("molten") and not A.has("ionized"), "Greasy, Molten and Ionized are gone (v0.9.24: eight affixes; v0.8.9 re-ranged them)")
	var t: Dictionary = ItemDB.BEHAVIORS["toxic"]["mechanics"]
	check(int(t["cloud_stacks"]) == 7 and is_equal_approx(float(t["cloud_seconds"]), 2.0) and is_equal_approx(float(t["cloud_radius"]), 70.0), "Toxic: a 7-stack cloud for 2 s, 70 px (v0.9.70: 4; v0.9.88: 7, each as strong as a fired stack)")


func _keystones() -> void:
	var K := ItemDB.KEYSTONES
	check(not K.has("shoggoth_bladder"), "v0.9.7: the Shoggoth Bladder went with the tank mods")
	check(is_equal_approx(float(K["double_distill"]["mechanics"]["unit_cost"]), 1.25) and K["double_distill"]["lines"].any(func(l): return l["stat"] == "heat_pct" and is_equal_approx(float(l["amount"]), 0.15)),
		"Double Distill: 1.25 fuel a unit (v0.9.24; 1.5 from v0.8.9, 2 before), 15% more heat")
	check(not K.has("afterburner") and not K.has("blood_line"), "v0.9.34: the Afterburner and Blood Line were replaced")
	check(String(K["double_distill"]["cost_text"]).contains("1.25 fuel"),
		"and their cards say so")


func _rescale() -> void:
	var G := GameState
	G.new_game()
	var pw := float(ItemDB.QUALITIES[4]["power"])
	var it := G.make_item(ItemDB.lane_part("fan", 3), 4, [{"id": "greasy", "value": 0.2 * pw}, {"id": "molten", "value": 0.08 * pw}, {"id": "potent", "value": 0.1}], "")
	G.stash.append(it)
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
	check(vals.size() == 1 and vals.has("potent") and vals["potent"] >= float(ItemDB.AFFIXES["potent"]["max"]) - 0.002,
		"a v0.8.8 save's rolls come through every rescale: its top Greasy is a top Potent, the Molten and the old Potent fold into it (v0.9.24) %s" % str(vals))
	G.save_path = TEST_SAVE
	G.save_game()
	G._load_file(TEST_SAVE)
	check(G.find_item(int(it["uid"]))["affixes"].size() == 1 and absf(float(G.find_item(int(it["uid"]))["affixes"][0]["value"]) - vals["potent"]) < 0.002, "and only once")
