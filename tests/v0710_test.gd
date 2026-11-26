extends Node
## v0.7.10 checks: the build's identity; three save slots (their files, switching with the slot in
## use saved first and the next one's time away counted, what each holds without loading it, an
## unreadable slot kept aside, deleting the slot in use or another, importing an older build's save
## into a slot, older builds with slots); the slot remembered in Settings; SAVE SLOTS on the main
## menu (rows, PLAY, NEW GAME and DELETE with their confirmations, Esc) and the layout around it;
## the slot named in the Smokehouse's menu.
##   godot --headless --path . res://tests/v0710_test.tscn

const BASE := "user://v0710_test_slots.json"
const SaveHider := preload("res://tests/save_hider.gd")

var passed := 0
var failed := 0
var _keep := {}


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	var G := GameState
	_keep = {"slot": G.slot, "base": G.slot_base, "path": G.save_path, "setting": Settings.save_slot}
	G.slot_base = BASE
	_clean()
	_identity()
	_paths()
	_switching()
	_info_and_unreadable()
	_delete()
	_import()
	await _menu()
	await _hub_menu()
	_guide()
	_clean()
	G.autosave = false                  # nothing more is written (the real save is never touched)
	G.slot_base = _keep["base"]
	G.slot = _keep["slot"]
	G.save_path = _keep["path"]
	Settings.save_slot = _keep["setting"]
	Settings.save()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _clean() -> void:
	var real := ProjectSettings.globalize_path(BASE)
	var dir := real.get_base_dir()
	var stem := real.get_file().trim_suffix(".json")
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(stem):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	# (v0.7.11 runs these checks too)
	check(dir in ["MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and GameState.OLD_SAVES.any(func(e): return str(e[2]) == "meatmaster_v079_save.json"), "the newest older build's save is offered first, and v0.7.9 is on the list")
	check(Wiki._version() in ["v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says the build's version")
	mm.free()


func _paths() -> void:
	var G := GameState
	check(G.SLOT_COUNT == 3, "three slots")
	check(G.slot_path(1) == BASE and G.slot_path(2) == "user://v0710_test_slots_2.json" and G.slot_path(3) == "user://v0710_test_slots_3.json", "slot 1 is the base file, slots 2 and 3 add _2 and _3")
	var real_2 := G.SAVE_PATH.trim_suffix(".json") + "_2.json"
	check((real_2.begins_with("user://meatmaster_v07") or real_2.begins_with("user://meatmaster_v08") or real_2.begins_with("user://meatmaster_v09")) and real_2.ends_with("_save_2.json"), "so the game's own slots are meatmaster_vX_save.json, _2 and _3 (%s)" % real_2)
	check(G.journal_path(G.slot_path(2)) != G.journal_path(G.slot_path(1)), "each slot has its own career journal")


func _switching() -> void:
	var G := GameState
	G.new_game_in(1)
	check(G.slot == 1 and G.save_path == BASE and FileAccess.file_exists(BASE) and G.slot_live, "a new game in slot 1 writes slot 1's file")
	check(Settings.save_slot == 1, "and Settings remembers slot 1")
	G.cash = 111
	G.stats["runs"] = 3
	G.save_game()
	G.use_slot(2)
	check(G.slot == 2 and G.save_path == G.slot_path(2) and G.cash == 0 and int(G.stats["runs"]) == 0, "PLAY on an empty slot 2 starts a new game there")
	check(FileAccess.file_exists(G.slot_path(2)) and Settings.save_slot == 2, "it's saved, and Settings remembers slot 2")
	G.cash = 222
	G.use_slot(1)
	check(G.cash == 111 and int(G.stats["runs"]) == 3, "back to slot 1: its game")
	check(int(G.slot_info(2)["cash"]) == 222, "slot 2 was saved on the way out")
	var t := G.last_tick
	G.use_slot(1)
	check(G.cash == 111 and is_equal_approx(G.last_tick, t), "PLAY on the slot in use changes nothing")
	# time away counts per slot
	G.use_slot(2)
	G.last_tick = G.now() - 7200.0
	G.save_game()
	G.use_slot(1)
	G.use_slot(2)
	check(G.now() - G.last_tick < 5.0, "switching to a slot counts its time away (two hours here)")
	check(FileAccess.file_exists(G.journal_path()) and FileAccess.get_file_as_string(G.journal_path()).contains("\"SESSION\""), "and its career journal gets a session line")
	check(G.save_summary().begins_with("slot 2,"), "the debug log's save summary names the slot")


func _info_and_unreadable() -> void:
	var G := GameState
	var i1 := G.slot_info(1)
	check(i1["exists"] and not i1["current"] and int(i1["runs"]) == 3 and int(i1["cash"]) == 111 and int(i1["saved"]) > 0, "slot_info reads another slot without loading it")
	var i2 := G.slot_info(2)
	check(i2["exists"] and i2["current"] and int(i2["cash"]) == G.cash, "the slot in use reports what's in memory")
	check(not G.slot_info(3)["exists"], "slot 3 is empty")
	var f := FileAccess.open(G.slot_path(3), FileAccess.WRITE)
	f.store_string("{\"version\": 3, \"cash\": 5")
	f.close()
	check(G.slot_info(3)["exists"] and G.slot_info(3).has("problem"), "a cut-off file shows as a problem")
	G.use_slot(3)
	check(G.slot == 3 and G.load_problem.contains("COULDN'T BE READ") and G.cash == 0, "PLAY on it starts a new game and says why")
	var aside := false
	var real := ProjectSettings.globalize_path(G.slot_path(3))
	for fn in DirAccess.get_files_at(real.get_base_dir()):
		if fn.begins_with(real.get_file() + ".unreadable_"):
			aside = true
	check(aside, "the unreadable file is kept aside, not overwritten")


func _delete() -> void:
	var G := GameState
	G.cash = 333
	G.save_game()
	G.delete_slot(3)
	check(not FileAccess.file_exists(G.slot_path(3)) and not G.slot_live and G.cash == 0, "deleting the slot in use removes its file and leaves an empty, unsaved game")
	G.save_game()
	G.journal("TEST", "nothing")
	check(not FileAccess.file_exists(G.slot_path(3)) and not FileAccess.file_exists(G.journal_path()), "nothing is written for a deleted slot (save or journal)")
	check(not G.slot_info(3)["exists"], "it shows as empty")
	G.use_slot(3)
	check(G.slot_live and FileAccess.file_exists(G.slot_path(3)), "PLAY on it starts a new game again")
	G.use_slot(2)
	G.save_game()
	check(FileAccess.file_exists(G.slot_path(2) + ".bak"), "(slot 2 has a backup)")
	G.use_slot(1)
	G.delete_slot(2)
	check(not FileAccess.file_exists(G.slot_path(2)) and not FileAccess.file_exists(G.slot_path(2) + ".bak") and not FileAccess.file_exists(G.journal_path(G.slot_path(2))),
		"deleting another slot removes its save, backup and journal")
	check(G.slot == 1 and G.slot_live and G.cash == 111, "and leaves the slot in use alone")


func _import() -> void:
	var G := GameState
	var labels := []
	for e in G.OLD_SAVES:
		labels.append(e[0])
	var hidden := SaveHider.hide(labels)
	check(G.older_save(2).is_empty(), "(no older saves while they're hidden)")
	# a fake v0.7.9 save: slot 1's file with other numbers
	var e079: Array = G.OLD_SAVES.filter(func(e): return str(e[0]) == "v0.7.9")[0]
	var old_path: String = G._old_save_path(e079)
	DirAccess.make_dir_recursive_absolute(old_path.get_base_dir())
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BASE))
	d["cash"] = 4242
	d["stats"]["runs"] = 9
	var f := FileAccess.open(old_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var before := FileAccess.get_file_as_string(old_path)
	check(String(G.older_save(2).get("label", "")) == "v0.7.9" and G.older_save(3).get("path", "") == old_path, "a one-save build's save is offered to every slot")
	check(G.import_older_into(2) and G.slot == 2 and G.cash == 4242 and int(G.stats["runs"]) == 9, "IMPORT into slot 2 brings it there")
	check(FileAccess.file_exists(G.slot_path(2)) and int(G.slot_info(1)["cash"]) == 111, "slot 2 is saved, slot 1 keeps its game")
	check(FileAccess.get_file_as_string(old_path) == before, "the v0.7.9 save itself isn't changed")
	# an unreadable older save: the slot keeps what it had
	f = FileAccess.open(old_path, FileAccess.WRITE)
	f.store_string("not json")
	f.close()
	G.use_slot(3)
	G.cash = 77
	G.save_game()
	check(not G.import_older_into(3) and G.slot == 3 and G.cash == 77 and G.slot_live, "a failed import leaves the slot as it was")
	DirAccess.remove_absolute(old_path)
	SaveHider.restore(hidden)
	# a build with slots: slot n imports its slot n
	var entry := ["v9", "MalevolentMeatMaster_v9", "meatmaster_v9_save.json", 3, 3]
	check(G._old_save_path(entry, 2).ends_with("MalevolentMeatMaster_v9/meatmaster_v9_save_2.json") and G._old_save_path(entry, 1).ends_with("meatmaster_v9_save.json")
		and G._old_save_path(["v8", "D", "s.json", 3], 3).ends_with("D/s.json"), "an older build with slots offers slot n to slot n (one without, its only save)")


func _menu() -> void:
	var G := GameState
	G.use_slot(1)
	var menu = load("res://scenes/main_menu.tscn").instantiate()
	menu.leave_for_hub = false
	add_child(menu)
	await _frames(3)
	var ng := menu.new_game_button as Button
	check(ng.text == "SAVE SLOTS" and ng.visible, "NEW GAME became SAVE SLOTS")
	var sumry := menu.save_summary as Label
	check(sumry.text.begins_with("SLOT 1  ·  RUNS 3"), "the summary names the slot (%s)" % sumry.text)
	var panel := menu.get_node("MenuPanel") as Control
	check(sumry.get_global_rect().end.y <= panel.get_global_rect().position.y, "and sits above the buttons")
	var foot := menu.get_node("Footer") as Label
	var fw: float = foot.get_theme_font("font").get_string_size(foot.text, HORIZONTAL_ALIGNMENT_LEFT, -1, foot.get_theme_font_size("font_size")).x
	check(foot.position.x + fw < panel.get_global_rect().position.x, "the footer ends left of the buttons (%d < %d)" % [int(foot.position.x + fw), int(panel.get_global_rect().position.x)])
	check(menu.guide.size.x >= 1280 and menu.guide.size.y >= 720 and menu.balance.size.x >= 1280 and menu.balance.size.y >= 720, "the guide and BALANCE cover the main menu (they had no size there, so clicks went through)")
	ng.pressed.emit()
	await _frames(2)
	var sp: SaveSlotsPanel = menu.slots
	check(sp.size.x >= 1280 and sp.size.y >= 720 and sp._confirm.size.x >= 1280 and sp._confirm.size.y >= 720, "SAVE SLOTS and its question cover the screen")
	check(sp.visible and sp.find_child("slot_1", true, false) != null and sp.find_child("slot_3", true, false) != null, "SAVE SLOTS opens with three rows")
	var row1 := sp.find_child("slot_1", true, false)
	var row2 := sp.find_child("slot_2", true, false)
	check((row1.find_child("Playing", true, false) as Label).visible and not (row2.find_child("Playing", true, false) as Label).visible, "PLAYING marks slot 1")
	check((row1.find_child("Line1", true, false) as Label).text.begins_with("RUNS 3") and (row1.find_child("Play", true, false) as Button).text == "CONTINUE", "slot 1 shows its game, and CONTINUE")
	check((row2.find_child("Line1", true, false) as Label).text.begins_with("RUNS 9"), "slot 2 shows the imported game")
	# DELETE slot 2: asks; NO keeps it; YES deletes it
	(row2.find_child("Delete", true, false) as Button).pressed.emit()
	await _frames(1)
	var conf := sp.find_child("Confirm", true, false) as Control
	check(conf.visible and (sp.find_child("Yes", true, false) as Button).text == "YES, DELETE IT", "DELETE asks first")
	(sp.find_child("No", true, false) as Button).pressed.emit()
	await _frames(1)
	check(not conf.visible and G.slot_info(2)["exists"], "NO keeps it")
	(row2.find_child("Delete", true, false) as Button).pressed.emit()
	await _frames(1)
	(sp.find_child("Yes", true, false) as Button).pressed.emit()
	await _frames(2)
	check(not G.slot_info(2)["exists"] and (row2.find_child("Line1", true, false) as Label).text == "EMPTY" and (row2.find_child("Delete", true, false) as Button).disabled,
		"YES deletes it: EMPTY, nothing to delete")
	# NEW GAME on an empty slot plays at once (no question)
	(row2.find_child("New", true, false) as Button).pressed.emit()
	await _frames(2)
	check(G.slot == 2 and G.cash == 0 and not sp.visible and Settings.save_slot == 2, "NEW GAME on an empty slot starts it and goes in")
	check(sumry.text.begins_with("SLOT 2"), "the menu now says slot 2")
	# NEW GAME on a slot with a game asks first
	ng.pressed.emit()
	await _frames(2)
	(row1.find_child("New", true, false) as Button).pressed.emit()
	await _frames(1)
	check(conf.visible and (sp.find_child("Yes", true, false) as Button).text == "YES, START OVER" and G.slot == 2, "NEW GAME on slot 1 (it has a game) asks first")
	var esc := InputEventAction.new()
	esc.action = "pause"
	esc.pressed = true
	Input.parse_input_event(esc)
	await _frames(2)
	check(not conf.visible and sp.visible and int(G.slot_info(1)["runs"]) == 3, "Esc backs out of the question")
	Input.parse_input_event(esc)
	await _frames(2)
	check(not sp.visible, "and Esc again closes SAVE SLOTS")
	# PLAY slot 1
	ng.pressed.emit()
	await _frames(2)
	(row1.find_child("Play", true, false) as Button).pressed.emit()
	await _frames(2)
	check(G.slot == 1 and G.cash == 111 and not sp.visible, "PLAY loads slot 1 (and goes in)")
	var pr: Rect2 = (sp.get_child(1) as Control).get_global_rect()
	check(pr.position.x >= 0 and pr.end.x <= 1280 and pr.end.y <= 720, "the panel fits the screen")
	menu.queue_free()
	await _frames(2)


func _guide() -> void:
	var md: String = Wiki.page("help")["md"]
	check(md.contains("**3 save slots.**") and md.contains("**SAVE SLOTS**") and md.contains("**DELETE**"), "the guide explains the save slots")


func _hub_menu() -> void:
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	hub.open_menu()
	await _frames(1)
	check(hub.game_menu.subheading.text.contains("SAVE SLOT 1"), "the Smokehouse's menu names the slot (%s)" % hub.game_menu.subheading.text)
	hub.game_menu.close()
	hub.queue_free()
	await _frames(2)
