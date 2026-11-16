extends Node
## v0.9.69: screenshots of the result screen with a short, a long and a longest DAMAGE line. Needs a display.
##   godot --path . --rendering-driver opengl3 --fixed-fps 30 res://dev/result_shot.tscn -- out=/abs/dir

var run: RunController
var out := ""
var t := 0.0
var step := 0
const CASES := [
	{"name": "short", "ch": {"flash": 100.0}, "boss": {"flash": 7.0}},
	{"name": "long", "ch": {"burn:gun": 41.0, "burn:set": 22.0, "blast": 14.0, "reaction": 9.0, "exotic": 8.0, "burn:exotic": 4.0, "overkill": 2.0}, "boss": {"burn:gun": 5.0, "reaction": 2.0, "exotic": 1.0}},
	{"name": "longest", "ch": {"burn:gun": 20.0, "burn:set": 15.0, "burn:exotic": 12.0, "burn:reaction": 11.0, "burn:gear": 10.0, "burn:spread": 9.0, "flash": 8.0, "blast": 6.0, "reaction": 4.0, "exotic": 3.0, "set": 1.0, "gear": 1.0, "overkill": 1.0},
		"boss": {"burn:gun": 20.0, "burn:set": 15.0, "burn:exotic": 12.0, "burn:reaction": 11.0, "burn:gear": 10.0, "burn:spread": 9.0, "flash": 8.0, "blast": 6.0, "reaction": 4.0, "exotic": 3.0, "set": 1.0, "gear": 1.0, "overkill": 1.0}},
]


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	GameState.save_path = "user://result_shot_save.json"
	GameState.new_game()
	GameState.autosave = false
	GameState.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)


var mstep := 0
const LIVE := {"burn:gun": 4900.0, "reaction": 2100.0, "burn:set": 1400.0, "blast": 900.0, "exotic": 500.0, "burn:exotic": 150.0, "overkill": 50.0}
const LIVE_BOSS := {"burn:gun": 1500.0, "reaction": 200.0, "burn:set": 500.0, "blast": 100.0, "exotic": 150.0}


func _process(delta: float) -> void:
	t += delta
	if step == 0:                    # v0.9.71: the meter in the fight: all, on bosses, by fuel
		for k in LIVE:
			Enemy.tally[k] = float(Enemy.tally.get(k, 0.0)) + float(LIVE[k]) * delta * 2.0
		for k in LIVE_BOSS:
			Enemy.tally_boss[k] = float(Enemy.tally_boss.get(k, 0.0)) + float(LIVE_BOSS[k]) * delta * 2.0
		var fi := 0
		for p in run.lo["tanks"]:
			Enemy.tally_fuel[String(p["fuel"])] = float(Enemy.tally_fuel.get(String(p["fuel"]), 0.0)) + (9000.0 if fi == 0 else 4000.0) * delta
			Enemy.tally_fuel_boss[String(p["fuel"])] = float(Enemy.tally_fuel_boss.get(String(p["fuel"]), 0.0)) + (1500.0 if fi == 0 else 2500.0) * delta
			fi += 1
		if mstep == 0 and t > 3.0:
			get_viewport().get_texture().get_image().save_png("%s/meter_all.png" % out)
			run.hud.meter_flip("meter_tab")
			mstep = 1
		elif mstep == 1 and t > 5.0:
			get_viewport().get_texture().get_image().save_png("%s/meter_boss.png" % out)
			run.hud.meter_flip("meter_tab")
			run.hud.meter_flip("meter_view")
			mstep = 2
		elif mstep == 2 and t > 7.0:
			get_viewport().get_texture().get_image().save_png("%s/meter_fuels.png" % out)
			mstep = 3
	if step == 0 and t > 8.0:
		Enemy.tally = CASES[0]["ch"].duplicate()
		Enemy.tally_boss = CASES[0]["boss"].duplicate()
		run._finish(false)
		step = 1
		t = 0.0
	elif step >= 1 and t > 1.5:
		get_viewport().get_texture().get_image().save_png("%s/result_%s.png" % [out, CASES[step - 1]["name"]])
		if step >= CASES.size():
			get_tree().quit()
			return
		var r: Dictionary = GameState.last_run.duplicate(true)
		r["channels"] = CASES[step]["ch"]
		r["channels_boss"] = CASES[step]["boss"]
		run.hud.show_result(r)
		step += 1
		t = 0.0
