extends Node
## LAB (sets0938): the Showroom's ads as JSON, for the job maker.  godot --headless --path . res://dev/ads_dump.tscn -- out=/abs/ads.json
func _ready() -> void:
	var path := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			path = a.substr(4)
	var out := {"ads": BuildAds.ADS, "keystones": {}, "exotics": ExoticDB.EXOTICS.keys(), "rules": {"SET_BONUS_MULT": Balance.SET_BONUS_MULT, "T5FX": Balance.T5FX}}
	for k in ItemDB.KEYSTONES:
		out["keystones"][k] = {"slot": ItemDB.KEYSTONES[k].get("slot", ""), "part": ItemDB.KEYSTONES[k].get("part", "")}
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	get_tree().quit()
