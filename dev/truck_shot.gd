extends Node
## v0.8.7: screenshots of the MEAT truck in a run: the fight, the engine starting (smoke) and the
## truck driving off with the pig. Needs a display.
##   godot --path . --rendering-driver opengl3 --fixed-fps 30 res://dev/truck_shot.tscn -- out=/abs/dir tanks=4

var run: RunController
var out := ""
var t := 0.0
var shots := {3.0: "fight", 14.0: "engine", 33.4: "driving", 34.0: "driving2"}


func _ready() -> void:
	var n := 2
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
		elif a.begins_with("tanks="):
			n = int(a.substr(6))
	var G := GameState
	G.save_path = "user://truck_shot_save.json"
	G.new_game()
	G.autosave = false
	var fuels := ["fuel_lard", "fuel_thermite", "fuel_ion", "fuel_napalm"]
	for i in range(1, n):
		G.plots[i % G.plots.size()]["fuel"] = fuels[i]
		G.plots[i % G.plots.size()]["level"] = 4
	G.tanks = []
	for i in n:
		G.tanks.append({"fuel": fuels[i], "mod": 0})
	G.still_blueprints = fuels.duplicate()
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)


func _process(delta: float) -> void:
	t += delta
	if t > 1.0 and run.state == RunController.State.RUNNING:
		run.start_extraction()
	for k in shots.keys():
		if t >= float(k):
			get_viewport().get_texture().get_image().save_png(out.path_join("truck_%s.png" % shots[k]))
			shots.erase(k)
	if shots.is_empty():
		get_tree().quit()
