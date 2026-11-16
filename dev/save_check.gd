extends Node
## v0.9.70: loads saves made by older releases and plays a short fight with each (headless).
##   godot --headless --path . res://dev/save_check.tscn -- /abs/save1.json /abs/save2.json
var paths := []
var idx := -1
var run = null
var frames := 0
var bot = null


func _ready() -> void:
	paths = Array(OS.get_cmdline_user_args())
	RunController.sim = true
	_next()


func _next() -> void:
	if run != null:
		print("PLAYED %s: clock %.1f, threat %.2f, kills %d, pig alive %s" % [String(paths[idx]).get_file(), run.clock, run.threat, run.kills, str(run.player.alive)])
		run.queue_free()
		run = null
	idx += 1
	if idx >= paths.size():
		print("SAVE CHECK DONE")
		get_tree().quit()
		return
	var G := GameState
	G.save_path = "user://check_%d.json" % idx
	G.slot_base = G.save_path
	DirAccess.copy_absolute(String(paths[idx]), ProjectSettings.globalize_path(G.save_path))
	var ok: bool = G.load_game()
	var mal := 0
	var behs := {}
	for it in G.stash:
		if int(it.get("quality", 0)) == 4:
			mal += 1
		if String(it.get("behavior", "")) != "":
			behs[String(it["behavior"])] = true
	print("LOADED %s: ok=%s stash=%d malevolent=%d behaviors=%s workbench=%d orders=%d worn=%d" % [String(paths[idx]).get_file(), str(ok), G.stash.size(), mal, str(behs.keys()),
		int(G.upgrades["workbench"]), G.orders().size(), G.equipped.values().filter(func(u): return int(u) != 0).size()])
	RunController.sim_seed = 5
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	bot = LabBot.new(run, {})
	frames = 0


func _process(delta: float) -> void:
	if run == null:
		return
	frames += 1
	if bot != null and frames > 3:
		bot.step(1.0 / 30.0)
	if frames > 1500 or not run.player.alive:
		_next()
