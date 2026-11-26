extends Node
## v0.6.2 bug-fix checks (no display needed): one or more checks per fixed bug.
##   godot --headless --path . res://tests/v062_test.tscn

const SaveHider := preload("res://tests/save_hider.gd")
const TEST_SAVE := "user://v062_test_save.json"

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
	G.save_path = TEST_SAVE
	G.new_game()
	_identity()
	_rung_survives_save()
	_crash_safe_save()
	_unreadable_save_kept()
	_v03_path()
	_import_v061()
	_infested_gates()
	_keystone_cap()
	_seeded_jitter()
	_chain_grid()
	_curve_text()
	_fight_button_fits()
	_upgrade_affixes()
	_loadout_tab_lost_mount()
	_gauntlet_arm_disarm()
	_result_counts()
	_cut_off_run()
	_fps_under_status()
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run_checks()
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()):
			DirAccess.remove_absolute(dir.path_join(f))


func _identity() -> void:
	# (v0.6.3 and v0.6.4 run these checks too: it is the build's own folder and file, and the newest older save first)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check((dir.begins_with("MalevolentMeatMaster_v06") or dir.begins_with("MalevolentMeatMaster_v07") or dir.begins_with("MalevolentMeatMaster_v08") or dir.begins_with("MalevolentMeatMaster_v09")) and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.6.1", "v0.6.2", "v0.6.3", "v0.6.4", "v0.6.5", "v0.6.6", "v0.6.7", "v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


## Bug: JSON turns the touched-affix indexes into floats, Array.find is type-strict,
## so every save/load moved each rerolled affix up the cost ladder.
func _rung_survives_save() -> void:
	var G := GameState
	G.new_game()
	G.upgrades["workbench"] = 8
	var it := G.roll_part("line_gusher_t3", 6.0)
	while (it["affixes"] as Array).size() < 2:
		it = G.roll_part("line_gusher_t3", 12.0)
	G.stash.append(it)
	G._mark_touched(it, 1)
	G._mark_touched(it, 0)
	var before := [G.affix_rung(it, 1), G.affix_rung(it, 0), G.affix_rung(it, 2)]
	var cost_before := G.reroll_affix_cost(it, 0)
	G.save_game()
	check(G.load_game(), "the test save loads")
	var back := G.find_item(int(it["uid"]))
	var after := [G.affix_rung(back, 1), G.affix_rung(back, 0), G.affix_rung(back, 2)]
	check(before == [0, 1, 2] and after == before, "affix rungs survive a save and load (%s -> %s)" % [str(before), str(after)])
	check(G.reroll_affix_cost(back, 0) == cost_before, "the reroll price is the same after loading")
	G._mark_touched(back, 0)
	check((back["touched"] as Array).size() == 2, "rerolling a touched affix after loading doesn't add it twice")
	for i in 3:
		G.save_game()
		G.load_game()
	back = G.find_item(int(it["uid"]))
	check(G.affix_rung(back, 0) == 1 and G.affix_rung(back, 1) == 0, "still the same rungs after three more loads")


## Saves are written to a temp file and swapped in; the previous one stays as .bak.
func _crash_safe_save() -> void:
	var G := GameState
	G.new_game()
	G.cash = 111
	G.save_game()
	G.cash = 222
	G.save_game()
	check(not FileAccess.file_exists(TEST_SAVE + ".tmp"), "no temp file left behind after saving")
	check(FileAccess.file_exists(TEST_SAVE + ".bak"), "the previous save is kept as .bak")
	var j = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE + ".bak"))
	check(j is Dictionary and int(j["cash"]) == 111, "the .bak holds the save before the latest one")
	check(G.load_game() and G.cash == 222, "the latest save loads")


## Bug: an unreadable save (cut off mid-write, or from a newer build) was replaced by a new game.
func _unreadable_save_kept() -> void:
	var G := GameState
	_cleanup()
	G.new_game()
	G.cash = 333
	G.save_game()
	G.cash = 444
	G.save_game()
	var good := FileAccess.get_file_as_string(TEST_SAVE)
	var w := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	w.store_string(good.substr(0, good.length() / 2))           # cut off half way
	w.close()
	check(G.load_game() and G.cash == 333, "a cut-off save falls back to the one before it")
	check(G.load_problem.contains("BEFORE IT"), "and says so (%s)" % G.load_problem)
	check(_kept_files().size() == 1, "the cut-off file is kept, renamed .unreadable_*")
	_cleanup()
	var d: Dictionary = JSON.parse_string(good)
	d["version"] = GameState.SAVE_VERSION + 1                     # a save from a newer build
	w = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	w.store_string(JSON.stringify(d))
	w.close()
	check(not G.load_game(), "a newer build's save isn't loaded")
	check(_kept_files().size() == 1 and not FileAccess.file_exists(TEST_SAVE), "it is set aside, not overwritten")
	check(G.load_problem.contains("NEW GAME"), "and the menu is told (%s)" % G.load_problem)
	_cleanup()
	G.load_problem = ""
	check(not G.load_game() and G.load_problem == "", "no save at all is a first launch, not a problem")


func _kept_files() -> Array:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var out := []
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file() + ".unreadable_"):
			out.append(f)
	return out


## Bug: v03_save_path() was OLD_SAVES[1], which had become a newer build's save.
func _v03_path() -> void:
	var p := GameState.v03_save_path()
	check(p.ends_with("MalevolentMeatMaster_v03/meatmaster_v03_save.json"), "the v0.3 import looks in the v0.3 folder (%s)" % p)


func _import_v061() -> void:
	var G := GameState
	var p := G._old_save_path(G.OLD_SAVES[0])
	var backup := FileAccess.get_file_as_string(p) if FileAccess.file_exists(p) else ""
	DirAccess.make_dir_recursive_absolute(p.get_base_dir())
	G.new_game()
	G.cash = 61061
	G.stats["runs"] = 5
	G.save_game()                       # written here, then copied over (no .bak/.tmp in that folder)
	var w := FileAccess.open(p, FileAccess.WRITE)
	w.store_string(FileAccess.get_file_as_string(TEST_SAVE))
	w.close()
	G.new_game()
	var label := str(G.OLD_SAVES[0][0])
	check(str(G.older_save().get("label", "")) == label, "finds the %s save first" % label)
	check(G.import_older() and G.cash == 61061 and int(G.stats["runs"]) == 5, "imports the %s save" % label)
	if backup != "":
		var f := FileAccess.open(p, FileAccess.WRITE)
		f.store_string(backup)
		f.close()
	else:
		DirAccess.remove_absolute(p)


## Infested drop rules as the map states them (reviewed in v0.6.2, kept as tuned):
## past threat 21 (decimal) salvage is T4 only and can be Malevolent; elites roll
## 2 levels up, so their drops turn Infested past threat 19.
func _infested_gates() -> void:
	var G := GameState
	G.new_game()
	G.upgrades["workbench"] = 8
	var top := float(EndgameDB.INFESTED_FROM)
	check(G.salvage_max_quality(top) == Balance.PRE_INFESTED_MAX_QUALITY and G.salvage_max_quality(top + 0.01) == 4, "the Malevolent cap lifts past threat %d" % int(top))
	check(G.salvage_tiers(top) != Vector2i(4, 4) and G.salvage_tiers(top + 0.01) == Vector2i(4, 4), "T4-only salvage past threat %d" % int(top))
	var mal_pre := 0
	var mal_elite := 0
	var mal_in := 0
	for i in 1500:
		if int(G.random_salvage(top - 0.1)["quality"]) >= 4:
			mal_pre += 1
		if int(G.random_set_piece("outskirts", top - 0.1)["quality"]) >= 4:
			mal_pre += 1
		if int(G.random_salvage(top - 2.1 + 2.0)["quality"]) >= 4:      # an elite at threat 18.9
			mal_pre += 1
		if int(G.random_salvage(top - 1.5 + 2.0)["quality"]) >= 4:      # an elite at threat 19.5
			mal_elite += 1
		if int(G.random_salvage(top + 0.5)["quality"]) >= 4:
			mal_in += 1
	check(mal_pre == 0, "no Malevolent salvage, set pieces or elite drops below the gates (%d)" % mal_pre)
	check(mal_elite > 0 and mal_in > 0, "Malevolent drops past threat %d, and from elites past %d (%d, %d of 1500)" % [int(top), int(top) - 2, mal_in, mal_elite])


## Bug: keystones (from threat 15) ignored the pre-Infested Malevolent cap.
func _keystone_cap() -> void:
	var G := GameState
	G.upgrades["workbench"] = 8
	var mal := 0
	var n := 0
	for i in 1500:
		var k := G.random_keystone(18)
		if k.is_empty():
			continue
		n += 1
		if int(k["quality"]) >= 4:
			mal += 1
	check(n > 0 and mal == 0, "no Malevolent keystones before Infested (%d of %d)" % [mal, n])
	var mal_in := 0
	for i in 600:
		var k := G.random_keystone(EndgameDB.INFESTED_FROM + 4)
		if not k.is_empty() and int(k["quality"]) >= 4:
			mal_in += 1
	check(mal_in > 0, "Malevolent keystones still drop in Infested runs (%d)" % mal_in)


## Bug: enemy speed jitter used the global generator (unseeded in the Gauntlet).
func _seeded_jitter() -> void:
	var g := {"health": 1.1, "armor": 1.1, "shield": 1.1}
	var id: String = EnemyDB.TYPES.keys()[0]
	var a := Enemy.new()
	var b := Enemy.new()
	var ra := RandomNumberGenerator.new()
	var rb := RandomNumberGenerator.new()
	ra.seed = 4242
	rb.seed = 4242
	randomize()
	a.setup(id, g, 5.0, 1.0, false, "", ra)
	randf()
	b.setup(id, g, 5.0, 1.0, false, "", rb)
	check(is_equal_approx(a.speed, b.speed) and is_equal_approx(a._wobble_phase, b._wobble_phase), "same spawn seed, same mutant speed and wobble")
	var c := Enemy.new()
	c.setup(id, g, 5.0, 1.0, false)
	check(c.speed > 0.0, "setup without a generator still works")
	var p := Player.new()
	check(p.rng is RandomNumberGenerator, "the player has its own seeded generator for Burning Man")
	for n in [a, b, c, p]:
		n.free()


## Chain lightning now searches a grid of nearby cells; it must pick the same targets.
func _chain_grid() -> void:
	var rc := RunController.new()
	var fx := RunEffects.new()
	fx.run = rc
	var r := RandomNumberGenerator.new()
	r.seed = 77
	var same := 0
	var total := 0
	var all := []
	for trial in 30:
		for e in rc.enemies:
			e.free()
		rc.enemies.clear()
		for i in r.randi_range(1, 240):
			var e := Enemy.new()
			e.position = Vector2(r.randf_range(-50, 1330), r.randf_range(-50, 770))
			e.dead = r.randf() < 0.05
			rc.enemies.append(e)
		var ex := {}
		for i in 5:
			ex[rc.enemies[r.randi_range(0, rc.enemies.size() - 1)]] = true
		var grid := fx.chain_grid(ex)
		for q in 20:
			var pos := Vector2(r.randf_range(0, 1280), r.randf_range(0, 720))
			var k := r.randi_range(1, 4)
			var brute := fx._nearest(pos, k, RunEffects.CHAIN_REACH, ex)
			var fast := fx._nearest(pos, k, RunEffects.CHAIN_REACH, ex, fx.chain_pool(grid, pos))
			total += 1
			if brute == fast:
				same += 1
	check(same == total, "grid chain search picks the same targets as a full scan (%d/%d)" % [same, total])
	check(fx._nearest(Vector2.ZERO, 0, 100.0, {}).is_empty(), "_nearest with count 0 returns nothing (it used to error)")
	for e in rc.enemies:
		e.free()
	rc.free()
	fx.free()


func _curve_text() -> void:
	var lines := Balance.curve_notes(1.17)
	check(lines.size() == 2 and String(lines[0]).contains("x1.19") and String(lines[0]).contains("x1.39"), "the map shows the combined growth per level (%s)" % str(lines))


## Bug (since v0.5): "FIGHT: SMOKEHOUSE OUTSKIRTS" ran past its button into the cat panel.
func _fight_button_fits() -> void:
	var b := UITheme.button("GAUNTLET: SMOKEHOUSE OUTSKIRTS", "icon_flame")
	b.theme = UITheme.get_theme()
	add_child(b)
	b.clip_text = true
	b.size = Vector2(260, 44)                   # as the hub sets it
	UITheme.fit_button_text(b, 260.0, UITheme.SIZE_NORMAL, 11)
	var fs := b.get_theme_font_size("font_size")
	var w := b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	check(fs >= 11 and w <= 260 - 20 - 32 - 10 and is_equal_approx(b.size.x, 260.0), "the longest fight label fits its 260 px button (size %d, %d px)" % [fs, int(w)])
	check(b.clip_text and b.tooltip_text == b.text, "and is clipped with the full text as a tooltip if it ever doesn't")
	var cs := [UITheme.compact(9999), UITheme.compact(14466), UITheme.compact(210177), UITheme.compact(1234567), UITheme.compact(98765432)]
	check(cs == ["9999", "14.4K", "210K", "1.23M", "98.7M"], "big hub amounts are shortened to five characters at most (%s)" % str(cs))
	b.free()


## Bug: upgrading quality added a Malevolent-strength affix at any quality, sometimes a repeat.
func _upgrade_affixes() -> void:
	var G := GameState
	G.new_game()
	var over := 0
	var dupes := 0
	var adds := 0
	for trial in 150:
		G.cash = 100000000
		for m in G.mats:
			G.mats[m] = 1000000.0
		G.shards = 1000000
		G.mutagen = 100000
		var it := G.make_item("line_gusher_t3", 1, [])
		G.stash.append(it)
		for step in 3:                                    # Scavenged -> Tuned -> Mutated -> Malevolent
			var before := (it["affixes"] as Array).size()
			if not G.upgrade_quality(int(it["uid"])):
				break
			var q := int(it["quality"])
			var ids := {}
			for i in (it["affixes"] as Array).size():
				var a: Dictionary = it["affixes"][i]
				if ids.has(a["id"]):
					dupes += 1
				ids[a["id"]] = true
				if i >= before:
					adds += 1
					var ad: Dictionary = ItemDB.AFFIXES[a["id"]]
					var top := maxf(float(ad["min"]), float(ad["max"])) * float(ItemDB.QUALITIES[q]["power"])
					var bottom := minf(float(ad["min"]), float(ad["max"])) * float(ItemDB.QUALITIES[q]["power"])
					if float(a["value"]) > top + 0.011 or float(a["value"]) < bottom - 0.011:
						over += 1
		G.stash.erase(it)
	check(adds > 0 and over == 0, "affixes added by a quality upgrade roll at the new quality (%d of %d out of range)" % [over, adds])
	check(dupes == 0, "and never repeat one the part has (%d)" % dupes)


## Bug: with TANK 2 selected, swapping to a one-mount chassis errored on every rebuild.
func _loadout_tab_lost_mount() -> void:
	var G := GameState
	G.new_game()
	var tab := LoadoutTab.new()
	tab.theme = UITheme.get_theme()
	add_child(tab)
	tab._sel = {"kind": "tank", "mount": 1}
	check(G.tanks.size() == 1, "a new game has one tank mount")
	tab._refresh_details()
	check(String(tab._sel.get("kind", "")) == "slot", "the Loadout tab falls back to the line slot when the selected mount is gone")
	tab.free()


## Bug: arming then disarming the Gauntlet left you headed for its (maybe locked) destination.
func _gauntlet_arm_disarm() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = EndgameDB.GAUNTLET_START_THREAT
	G.choose_destination("outskirts")
	G.arm_gauntlet(true)
	check(G.gauntlet_armed and G.destination == String(G.gauntlet_week()["dest"]), "arming heads for this week's Gauntlet place")
	G.arm_gauntlet(false)
	check(not G.gauntlet_armed and G.destination == "outskirts", "disarming goes back to where you were headed")
	G.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	d["destination"] = "sewer_delta"                        # locked on a fresh save (needs Rust rep)
	var w := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	w.store_string(JSON.stringify(d))
	w.close()
	check(not G.dest_unlocked("sewer_delta"), "Sewer Delta is locked on a fresh save")
	check(G.load_game() and G.destination == "outskirts", "a save headed somewhere locked loads headed for the Outskirts")


## Bug: the result screen rounded the ingredient total, the bank rounded each kind.
func _result_counts() -> void:
	var G := GameState
	G.new_game()
	var before := 0
	for k in G.ingredients:
		before += int(G.ingredients[k])
	var ids := WorldDB.INGREDIENTS.keys()
	var gain := {}
	for i in 4:
		gain[ids[i]] = 1
	var r := {"extracted": false, "threat": 10, "time": 300.0, "kills": 50, "dest": "outskirts", "mats": {}, "ingredients": gain, "mutagen": 0}
	G.bank_run(r)
	var after := 0
	for k in G.ingredients:
		after += int(G.ingredients[k])
	check(int(G.last_run.get("ingredients_banked", -1)) == after - before, "the result screen gets the ingredients really banked (%d)" % (after - before))


## Bug: closing the game mid-run skipped the abandon penalty the comment promised.
func _cut_off_run() -> void:
	var G := GameState
	G.new_game()
	G.raw_meat = [{"cut": "ribs", "qty": 12, "value": 7.0, "fresh": 1.0}]
	G.sauces = [{"recipe": "basic_rub", "taste": [3.0, 0.0, 2.0], "portions": 10, "value_mult": 1.0}]
	G.apply_sauce(0)
	G.load_smoker()
	var lots := G.smoker.size()
	check(lots > 0, "the smoker has a batch in it before the cut-off run")
	var cooked_before := G.cooked_meat.size()
	var deaths := int(G.stats["deaths"])
	G.in_run = true
	G.save_game()
	G.in_run = false
	check(G.load_game() and G.run_cut_off, "a save written mid-run is noticed")
	var over := G.cooked_meat.slice(cooked_before).filter(func(l): return bool(l.get("over", false))).size()
	check(int(G.stats["deaths"]) == deaths + 1 and G.smoker.is_empty() and over == lots, "it counts as abandoned: a death, and the smoker batch overcooks (%d of %d lots)" % [over, lots])
	G.run_cut_off = false
	check(G.load_game() and not G.run_cut_off and int(G.stats["deaths"]) == deaths + 1, "and only once")


## Bug: the FPS readout drew over the Flamethrower Status sheet's effects column.
func _fps_under_status() -> void:
	var was: bool = Settings.show_fps
	Settings.set_value("show_fps", true)
	var sheet: Control = load("res://scenes/ui/flamethrower_status.tscn").instantiate()
	add_child(sheet)
	sheet.open()
	Settings._update_fps()
	check(not Settings._fps_label.visible, "the FPS readout hides under the status sheet")
	sheet.close()
	Settings._update_fps()
	check(Settings._fps_label.visible, "and comes back when it closes")
	sheet.free()
	Settings.set_value("show_fps", was)


## Runs: the Gauntlet's banners, place and dial; abandoning after EXTRACTED.
func _run_checks() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = EndgameDB.GAUNTLET_START_THREAT
	var week_dest := String(G.gauntlet_week()["dest"])
	G.set_dial(week_dest, 3)
	G.arm_gauntlet(true)
	G.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	for i in 5:
		await get_tree().process_frame
	check(run.gauntlet and run.dest_id == week_dest and run.dial == 0, "a Gauntlet run is this week's place with the dial at 0 (dial was 3)")
	check(String(run.hud._banner.text).begins_with("GAUNTLET: WEEK"), "the Gauntlet banner shows (it errored before the HUD existed)")
	run.abandon()
	get_tree().paused = false
	run.queue_free()
	await get_tree().process_frame
	G.new_game()
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	for i in 5:
		await get_tree().process_frame
	var deaths := int(G.stats["deaths"])
	var ext := int(G.stats["extractions"])
	run.state = RunController.State.EXTRACTED
	run.abandon()
	check(bool(G.last_run.get("extracted", false)) and int(G.stats["deaths"]) == deaths and int(G.stats["extractions"]) == ext + 1,
		"abandoning during the EXTRACTED! exit keeps the haul (no death)")
	get_tree().paused = false
	run.queue_free()
	await get_tree().process_frame
