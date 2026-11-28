extends Node
## (dev) the content the combination sheet needs: sets, keystones, exotics, fuels.
func _ready() -> void:
	var path := OS.get_cmdline_user_args()[0]
	ExoticDB.ensure()
	var out := {"sets": {}, "keystones": {}, "exotics": {}, "fuels": {}, "fuel_words": ExoticDB.FUEL_WORDS, "keep_rank": ExoticDB.KEEP_RANK}
	for s in SetDB.SETS:
		out["sets"][s] = {"name": SetDB.SETS[s]["name"], "fuel": SetDB.SETS[s].get("fuel", ""), "dest": SetDB.SETS[s].get("dest", ""), "build": SetDB.SETS[s].get("build", ""), "five": SetDB.flare_text(s)}
	for k in ItemDB.KEYSTONES:
		out["keystones"][k] = {"name": ItemDB.KEYSTONES[k]["name"], "slot": ItemDB.KEYSTONES[k]["slot"]}
	for e in ExoticDB.EXOTICS:
		var x: Dictionary = ExoticDB.EXOTICS[e]
		out["exotics"][e] = {"name": x["name"], "fuel": x["fuel"], "slot": x["slot"], "rule": ExoticDB.rule_name(e), "text": x["bonus"]["text"], "mech": x["bonus"]["mechanics"], "transform": x["bonus"].get("transform", {}), "lane": x["lane"]}
	for f in FuelDB.FUELS:
		out["fuels"][f] = FuelDB.FUELS[f]["name"]
		var fd: Dictionary = FuelDB.FUELS[f]
		out["fueldata"] = out.get("fueldata", {})
		out["fueldata"][f] = {"desc": fd.get("desc", ""), "mult": [fd.get("mult_health", 0), fd.get("mult_shield", 0), fd.get("mult_armor", 0)], "burn": fd.get("burn", 0), "dmg": fd.get("dmg", 0), "heat": fd.get("heat", 0), "tags": fd.get("tags", [])}
	var fh := FileAccess.open(path, FileAccess.WRITE)
	fh.store_string(JSON.stringify(out))
	fh.close()
	get_tree().quit()
