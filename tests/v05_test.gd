extends Node
## v0.5 checks that need no display: fire recipes on every fuel, the
## colour-only fallback, the fire setting, and importing a v0.4 save.
##   godot --headless --path . res://tests/v05_test.tscn

const SaveHider := preload("res://tests/save_hider.gd")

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
	var G := GameState
	G.save_path = "user://v05_test_save.json"
	# every fuel has a full fire recipe
	var keys := FuelDef.new().fire_recipe().keys()
	for fid in FuelDB.FUELS:
		var f: Dictionary = FuelDB.FUELS[fid]
		check(f.has("fire"), "%s has a fire recipe" % fid)
		var r := FireSim.recipe(fid)
		var all := true
		for k in keys:
			all = all and r.has(k)
		check(all, "%s recipe has every field" % fid)
		check((r["palette"] as Array).size() >= 3, "%s palette has 3+ colours" % fid)
		check(float(r["speed"]) > 300.0 and float(r["cool"]) > 0.0, "%s speed and cooling make sense" % fid)
	# fuels that look different on purpose
	var lard := FireSim.recipe("fuel_lard")
	var hooch := FireSim.recipe("fuel_hooch")
	var ion := FireSim.recipe("fuel_ion")
	var nap := FireSim.recipe("fuel_napalm")
	check(float(lard["soot"]) > float(hooch["soot"]) * 4.0, "lard is far smokier than hooch")
	check(float(hooch["opacity"]) < 0.9, "hooch burns see-through (v0.9.4: a little less, for its afterburner jet)")
	check(float(ion["crackle"]) > 0.0 and float(lard["crackle"]) == 0.0, "only ion crackles")
	check(float(nap["mass"]) > 1.0 and float(nap["mass_decay"]) < 0.5, "napalm throws long-burning gel")
	check(float(FireSim.recipe("fuel_fryer")["pops"]) > 0.0, "fryer oil pops")
	check(float(FireSim.recipe("fuel_rad")["buoy"]) < 0.0, "rad syrup sinks")
	# a modded fuel with only a colour still gets a fire
	var d := FuelDef.new()
	d.color = Color(0.8, 0.2, 0.9)
	var mr := d.fire_recipe()
	var mid := Color(str(mr["palette"][2]))
	check((mr["palette"] as Array).size() == 5 and absf(mid.r - 0.8) < 0.01 and absf(mid.g - 0.2) < 0.01 and absf(mid.b - 0.9) < 0.01, "colour-only fuel gets a palette built from its colour")
	check(FireSim.recipe("no_such_fuel")["palette"].size() >= 3, "unknown fuel still gets a default fire")
	# the setting
	var before := Settings.fire_quality
	check(before >= 0 and before <= 3, "fire quality setting in range (%d)" % before)          # 3 = LIVE ULTRA since v0.7.5
	Settings.set_value("fire_quality", 1)
	var cf := ConfigFile.new()
	cf.load(Settings.PATH)
	check(int(cf.get_value("video", "fire_quality", -1)) == 1, "fire quality is saved")
	Settings.set_value("fire_quality", before)
	# import a v0.4 save (the real one, if any, is backed up and put back)
	var p04: String = OS.get_user_data_dir().get_base_dir().path_join("MalevolentMeatMaster_v04").path_join("meatmaster_v04_save.json")
	var backup := ""
	if FileAccess.file_exists(p04):
		backup = FileAccess.get_file_as_string(p04)
	# v0.6 looks for a v0.5 save first: hide one while this test runs
	var p05: String = OS.get_user_data_dir().get_base_dir().path_join("MalevolentMeatMaster_v05").path_join("meatmaster_v05_save.json")
	var backup05 := ""
	if FileAccess.file_exists(p05):
		backup05 = FileAccess.get_file_as_string(p05)
		DirAccess.remove_absolute(p05)
	# v0.6.1 looks for a v0.6 save before that: set one aside too
	var p06: String = OS.get_user_data_dir().get_base_dir().path_join("MalevolentMeatMaster_v06").path_join("meatmaster_v06_save.json")
	var hidden06 := p06 + ".v05test"
	if FileAccess.file_exists(p06):
		DirAccess.rename_absolute(p06, hidden06)
	# v0.6.2 looks for a v0.6.1 save before both
	var hidden_newer := SaveHider.hide(["v0.6.1", "v0.6.2", "v0.6.3", "v0.6.4", "v0.6.5", "v0.6.6", "v0.6.7", "v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38"])
	DirAccess.make_dir_recursive_absolute(p04.get_base_dir())
	G.new_game()
	G.cash = 123456
	G.stats["runs"] = 7
	G.mutagen = 11
	G.save_loadout("Import me", "from v0.4")
	G.save_path = p04
	G.save_game()
	G.save_path = "user://v05_test_save.json"
	G.new_game()
	check(G.cash != 123456, "fresh game before import")
	var o := G.older_save()
	check(str(o.get("label", "")) == "v0.4", "finds the v0.4 save first")
	check(G.import_older(), "imports the v0.4 save")
	check(G.cash == 123456 and int(G.stats["runs"]) == 7 and G.mutagen == 0 and float(G.mats["chem"]) >= 11.0 * Balance.MUTAGEN_CHEM, "cash, runs and mutagen came over (v0.9.26: as Chemicals)")
	check(G.loadouts.size() >= 1 and str(G.loadouts[-1]["name"]) == "Import me", "loadouts came over")
	check(FileAccess.file_exists("user://v05_test_save.json"), "imported game saved in this version's own folder")
	if backup != "":
		var f := FileAccess.open(p04, FileAccess.WRITE)
		f.store_string(backup)
	else:
		DirAccess.remove_absolute(p04)
	if backup05 != "":
		var f5 := FileAccess.open(p05, FileAccess.WRITE)
		f5.store_string(backup05)
	if FileAccess.file_exists(hidden06):
		DirAccess.rename_absolute(hidden06, p06)
	SaveHider.restore(hidden_newer)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://v05_test_save.json"))
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
