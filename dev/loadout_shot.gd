extends Node
## v0.9.84: a screenshot of the Loadout tab with a stash in it (some parts locked by you, some by an order),
## for a look at the row of buttons under the list. Needs a display:
##   godot --path . res://dev/loadout_shot.tscn -- out=<dir>

const SAVE := "user://loadout_shot_save.json"


func _ready() -> void:
	var out := "user://"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	var G := GameState
	G.save_path = SAVE
	G.slot_base = SAVE
	G.autosave = false
	G.new_game()
	G.stats["best_threat"] = 24
	G.cash = 2500000
	G.hire_eightball()
	while G.stash.size() < 140:
		var it: Dictionary = G.random_set_piece("sewer_delta", 25.0, 1.0) if G.stash.size() % 2 == 0 else G.random_salvage(25.0, 1.0, "sewer_delta")
		if it.is_empty():
			continue
		if G.stash.size() % 5 == 0:
			it["locked"] = true
		elif G.stash.size() % 7 == 0:
			it["locked"] = true
			it["eb_lock"] = true
		G.stash.append(it)
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	for i in 8:
		await get_tree().process_frame
	hub.show_tab(hub.TAB_LOADOUT)
	for i in 6:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("loadout.png"))
	var lt = hub.loadout_tab
	print("SHOT lock %d unlock %d scrap %d | %s | %s" % [lt._lock_uids.size(), lt._unlock_uids.size(), lt._mass_uids.size(), lt._lock_all.text, lt._unlock_all.text])
	lt._lock_all.pressed.emit()
	for i in 4:
		await get_tree().process_frame
	print("SHOT after LOCK SHOWN: lock %d unlock %d scrap %d" % [lt._lock_uids.size(), lt._unlock_uids.size(), lt._mass_uids.size()])
	get_viewport().get_texture().get_image().save_png(out.path_join("loadout_locked.png"))
	if FileAccess.file_exists(ProjectSettings.globalize_path(SAVE)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	get_tree().quit()
