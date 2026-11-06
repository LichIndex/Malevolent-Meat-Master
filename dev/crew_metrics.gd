extends "res://dev/balance_lab.gd"
## v0.7.0: the numbers behind a cat's kit power (GameState.kit_factors) for every kit in a
## jobs file, one JSON line each ("CREW {...}"). tools/balance/crew_fit.py uses it to fit the
## crew's hold model on the lab's runs.
##   godot --headless --path . res://dev/crew_metrics.tscn -- jobs=/abs/jobs.json

func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	GameState.autosave = false
	var js = JSON.parse_string(FileAccess.get_file_as_string(String(args.get("jobs", ""))))
	if not js is Array:
		push_error("crew_metrics: cannot read jobs=" + String(args.get("jobs", "")))
		get_tree().quit(1)
		return
	var seen := {}
	for j in js:
		var key := "%s_%s" % [j["tags"]["stage"], j["tags"]["drop"]]
		if seen.has(key):
			continue
		seen[key] = true
		_setup_state(j)
		var lo := GameState.compute_loadout()
		var f := GameState.kit_factors(lo)
		f["key"] = key
		f["hold"] = GameState.hold_for_power(float(f["power"]), String(j.get("dest", "outskirts")))
		print("CREW ", JSON.stringify(f))
	get_tree().quit()
