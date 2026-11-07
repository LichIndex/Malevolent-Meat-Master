extends Node
## v0.8.4: screenshots of the AUTOMATION tab (each section) and the Map tab's 8-Ball line, for a
## look at the layout. Needs a display:
##   godot --path . res://dev/auto_shot.tscn -- out=<dir>

const SAVE := "user://auto_shot_save.json"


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
	G.shards = 5000
	G.best_threat_at["rust_flats"] = 22
	for m in G.mats:
		G.mats[m] = 4000.0
	for f in ["rust", "sewer", "ranchers"]:
		G.rep[f] = 70.0
	G.cat_queue = ["long", "calico"]
	G.hire_cat()
	G.hire_cat()
	G.hire_eightball()
	G.set_eightball(true)
	G.order_ad("grease_bomber")
	G.add_goal({"kind": "rep", "fac": "", "level": 3})
	G.add_goal({"kind": "exo", "exo": "exo_lard_nozzle_1", "count": 1})
	G.add_goal({"kind": "contract", "fac": "rust", "count": 3})
	G.add_goal({"kind": "mats", "mat": "bits", "amount": 10000})
	G.set_goal_budget(4, "eb", "runs", 10)
	G.goals()[3]["paused_until"] = G.now() + 900.0
	G.goals()[3]["why_paused"] = "2 runs in a row didn't move it"
	G.goals()[1]["adj"] = 1
	G.goals()[1]["adj_power"] = 9999999.0
	G.order_ad("frost_miser", int(G.crew[0]["id"]))
	G.add_goal({"kind": "mats", "mat": "chem", "amount": 8000}, "crew")
	G.set_crew_farm(true)
	for e in G.crew:
		e["trip"] = {}
	G.hire_overseer()
	G.hire_chef()
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _wait(6)
	hub.show_tab(hub.TAB_AUTOMATION)
	var a: AutomationTab = hub.auto_tab
	for s in a.SECTIONS:
		a.show_section(String(s[0]))
		await _wait(4)
		_shot(out, "auto_" + String(s[0]))
	a.show_list("crew")
	a.show_section("crew")
	await _wait(4)
	_shot(out, "auto_crew_list")
	a.show_list("eb")
	a._form["kind"] = "exo"
	a._rebuild()
	await _wait(3)
	a._left_sc.scroll_vertical = 2000
	await _wait(3)
	_shot(out, "auto_add_exo")
	hub.show_tab(hub.TAB_MAP)
	hub.map_tab._select("rust_flats")
	await _wait(4)
	var line: Control = hub.map_tab.find_child("AutomationLine", true, false)
	if line:
		hub.map_tab._scroll.ensure_control_visible(line)
	await _wait(3)
	_shot(out, "map_line")
	get_tree().quit()


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(dir: String, name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png(dir.path_join(name + ".png"))
	print("shot ", name)
