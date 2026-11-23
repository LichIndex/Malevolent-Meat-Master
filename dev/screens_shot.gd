extends Node
## v0.9.89: screenshots of the screens the Next Steps Survey asked for: the FIGHT button's line, the Map's marks,
## the Craft tab's KEYSTONES and MATERIALS pages. Needs a display:
##   xvfb-run -a godot --path . res://dev/screens_shot.tscn -- out=<dir>

const SAVE := "user://screens_shot_save.json"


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
	for m in G.mats:
		G.mats[m] = 4000.0
	for f in ["rust", "sewer", "ranchers"]:
		G.rep[f] = 70.0
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 12
	G.hire_eightball()
	G.order_ad("oven_mitts_lard")
	G.order_ad("boiler_room_hooch")
	G.add_named(RecipeDB.place_id("rust_flats"), 21)
	G.add_named(RecipeDB.trophy_id("rust_flats"), 2)
	G.add_named(RecipeDB.mutant_id("skitter"), 14)
	G.add_named(RecipeDB.mutant_id("hulk"), 3)
	G.add_named(RecipeDB.RARE, 1)
	G.exo_mats["exo_tallow"] = 4
	G._commit()
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _wait(8)
	_shot(out, "fight_line_off")
	G.set_eightball(true)
	hub.eb_hold = true
	hub._refresh()
	await _wait(4)
	_shot(out, "fight_line_on")
	hub.show_tab(hub.TAB_MAP)
	hub.map_tab._select("rust_flats")
	await _wait(6)
	_shot(out, "map_marks")
	hub.show_tab(hub.TAB_CRAFT)
	hub.craft_tab.show_page("KEYSTONES")
	await _wait(6)
	_shot(out, "craft_keystones")
	hub.craft_tab.show_page("MATERIALS")
	await _wait(6)
	_shot(out, "craft_materials")
	hub.craft_tab._scroll.scroll_vertical = 700
	await _wait(4)
	_shot(out, "craft_materials_2")
	hub.craft_tab.mat_lacking = true
	hub.craft_tab.show_page("MATERIALS")
	await _wait(6)
	_shot(out, "craft_materials_lacking")
	get_tree().quit()


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(dir: String, name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png(dir.path_join(name + ".png"))
	print("shot ", name)
