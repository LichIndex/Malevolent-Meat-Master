extends Node
## The game's parts, places and bosses as JSON, for the loot overhaul's recipe table (tools/loot/recipes.py).
##   godot --headless --path . res://dev/recipe_dump.tscn -- out=/abs/dump.json
func _ready() -> void:
	Content.ensure_loaded()
	var path := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			path = a.substr(4)
	var out := {"places": [], "sets": {}, "keystones": {}, "behaviors": {}, "lanes": {}, "exotics": {}, "exo_mats": ExoticDB.MATERIALS,
		"types": EnemyDB.TYPES, "slots": ItemDB.SLOTS, "factions": {}, "themes": WorldDB.THEME_ORDER}
	for d in WorldDB.DEST_ORDER:
		var w: Dictionary = WorldDB.DESTINATIONS[d]
		out["places"].append({"id": d, "name": w["name"], "theme": w["theme"], "faction": w["faction"], "roster": w["roster"], "unlock": w["unlock"],
			"boss": BossDB.boss_name(d), "mats": w["mats"]})
	for f in WorldDB.FACTIONS:
		out["factions"][f] = {"name": WorldDB.FACTIONS[f].get("name", f)}
	for s in SetDB.SETS:
		var sd: Dictionary = SetDB.SETS[s]
		var pieces := []
		for p in sd["pieces"]:
			var pd: Dictionary = SetDB.PIECES[p]
			pieces.append({"id": p, "name": pd.get("name", p), "slot": pd.get("slot", ""), "tier": pd.get("tier", 0), "lane": pd.get("lane", "")})
		out["sets"][s] = {"name": sd.get("name", s), "fuel": sd.get("fuel", ""), "dest": sd.get("dest", ""), "rare": sd.get("rare", false), "pieces": pieces,
			"build": sd.get("build", "")}
	for k in ItemDB.KEYSTONES:
		var kd: Dictionary = ItemDB.KEYSTONES[k]
		out["keystones"][k] = {"name": kd.get("name", k), "slot": kd.get("slot", ""), "feeds": kd.get("feeds", [])}
	for b in ItemDB.BEHAVIORS:
		out["behaviors"][b] = {"name": ItemDB.BEHAVIORS[b].get("label", b), "kind": ItemDB.BEHAVIORS[b].get("kind", "")}
	for l in ItemDB.ARCHETYPES:
		var ld: Dictionary = ItemDB.ARCHETYPES[l]
		out["lanes"][l] = {"name": ld.get("name", l), "slot": ld.get("slot", "")}
	for x in ExoticDB.EXOTICS:
		var xd: Dictionary = ExoticDB.EXOTICS[x]
		out["exotics"][x] = {"name": xd.get("name", x), "fuel": xd.get("fuel", ""), "slot": xd.get("slot", ""), "material": xd.get("material", ""), "faction": xd.get("faction", "")}
	var f2 := FileAccess.open(path, FileAccess.WRITE)
	f2.store_string(JSON.stringify(out, "\t"))
	f2.close()
	get_tree().quit()
