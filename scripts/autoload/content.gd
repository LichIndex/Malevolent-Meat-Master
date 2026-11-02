extends Node
## Loads every part effect and set from res://content/ into ItemDB and SetDB
## at startup. Each file is checked; a broken one is skipped and explained
## in `problems` (also printed to Godot's Output panel), so a typo never
## crashes the game. Folders whose name starts with "_" are ignored, which
## is handy for drafts. See CONTENT_GUIDE.md.

const EFFECTS_DIR := "res://content/effects"
const SETS_DIR := "res://content/sets"
const ID_PATTERN := "^[a-z0-9_]+$"
const _SPRITES: Dictionary = preload("res://data/art_manifest.gd").SPRITES

var problems: PackedStringArray = []
var files := {}            # id -> file path that defined it
var _loaded := false
var _id_re := RegEx.create_from_string(ID_PATTERN)
var _fmt_re := RegEx.create_from_string("%[-+ 0#]*[0-9]*(\\.[0-9]+)?[dfisxX]")


func _init() -> void:
	ensure_loaded()


func ensure_loaded() -> void:
	if not _loaded:
		load_all()


func load_all() -> void:
	_loaded = true
	problems = PackedStringArray()
	files = {}
	var affixes := {}
	var behaviors := {}
	for path in list_files(EFFECTS_DIR):
		var r := ResourceLoader.load(path)
		if not (r is EffectDef):
			_problem(path, "is not an EffectDef resource, skipped")
			continue
		var e := effect_entry(r as EffectDef, path)
		if e.is_empty():
			continue
		var id: String = e["id"]
		if affixes.has(id) or behaviors.has(id):
			_problem(path, "uses the id '%s', already used by %s. Skipped." % [id, files[id]])
			continue
		files[id] = path
		e.erase("id")
		if e["kind"] == "affix":
			affixes[id] = e
		else:
			behaviors[id] = e
	var sets := {}
	var pieces := {}
	for path in list_files(SETS_DIR):
		var r := ResourceLoader.load(path)
		if not (r is SetDef):
			_problem(path, "is not a SetDef resource, skipped")
			continue
		var s := set_entry(r as SetDef, path, sets, pieces)
		if s.is_empty():
			continue
		files[s["id"]] = path
		sets[s["id"]] = s
	ItemDB.AFFIXES = affixes
	ItemDB.BEHAVIORS = behaviors
	SetDB.SETS = sets
	SetDB.PIECES = pieces
	_check_references()
	for p in problems:
		push_warning("Content: " + p)


## Every .tres/.res file under a folder, skipping folders that start with "_".
func list_files(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	if not DirAccess.dir_exists_absolute(dir):
		return out
	for f in ResourceLoader.list_directory(dir):
		if f.ends_with("/"):
			if not f.begins_with("_"):
				out.append_array(list_files(dir.path_join(f.trim_suffix("/"))))
		elif f.get_extension() in ["tres", "res"]:
			out.append(dir.path_join(f))
	out.sort()
	return out


# ======================================================================= effects
func effect_entry(r: EffectDef, path: String) -> Dictionary:
	var id := _id_of(r.id, path)
	if id == "":
		return {}
	var label := r.label.strip_edges()
	if label == "":
		label = id.capitalize()
		_problem(path, "has no label; showing '%s'" % label)
	var e := {"id": id, "kind": r.kind, "label": label, "weight": maxf(0.0, r.roll_weight), "min_quality": clampi(r.min_quality, 0, 4)}
	if r.kind == "behavior":
		var mech := r.mechanics()
		if mech.is_empty():
			_problem(path, "is a behavior with no mechanics switched on. Skipped.")
			return {}
		e["mechanics"] = mech
		e["desc"] = r.description.strip_edges() if r.description.strip_edges() != "" else EffectMechanics.describe(mech)
		return e
	if not ItemDB.STATS.has(r.stat):
		_problem(path, "has unknown stat '%s'. Skipped." % r.stat)
		return {}
	var fuel := "" if r.fuel in ["all", ""] else r.fuel
	if fuel != "" and not FuelDB.FUELS.has(fuel):
		_problem(path, "is limited to unknown fuel '%s'. Skipped." % r.fuel)
		return {}
	var sd: Dictionary = ItemDB.STATS[r.stat]
	if fuel != "" and not sd["per_fuel"]:
		_problem(path, "limits %s to one fuel, but that stat only works for all fuels. Skipped." % r.stat)
		return {}
	var lo := minf(r.roll_min, r.roll_max)
	var hi := maxf(r.roll_min, r.roll_max)
	if r.roll_min > r.roll_max:
		_problem(path, "has roll_min above roll_max; swapped them")
	var fmt: String = sd["fmt"]
	if fuel != "":
		fmt = String(FuelDB.FUELS[fuel]["name"]) + ": " + fmt
	if r.text_format.strip_edges() != "":
		if _fmt_re.search_all(r.text_format.replace("%%", "")).size() == 1:
			fmt = r.text_format.strip_edges()
		else:
			_problem(path, "text_format needs exactly one %d or %.1f; using the automatic text")
	e.merge({"stat": r.stat, "min": lo, "max": hi, "fmt": fmt, "pct": sd["pct"]})
	if fuel != "":
		e["fuel"] = fuel
	return e


# ======================================================================= sets
func set_entry(r: SetDef, path: String, sets: Dictionary, pieces: Dictionary) -> Dictionary:
	var id := _id_of(r.id, path)
	if id == "":
		return {}
	if sets.has(id) or files.has(id):
		_problem(path, "uses the id '%s', already used by %s. Skipped." % [id, files.get(id, "another set")])
		return {}
	var fuel := "" if r.fuel in ["all", ""] else r.fuel
	if fuel != "" and not FuelDB.FUELS.has(fuel):
		_problem(path, "uses unknown fuel '%s'. Skipped." % r.fuel)
		return {}
	var dest := "" if r.drops_at in ["anywhere", ""] else r.drops_at
	if dest != "" and not WorldDB.DESTINATIONS.has(dest):
		_problem(path, "drops at unknown destination '%s'; treating it as anywhere" % r.drops_at)
		dest = ""
	var shown_name := r.display_name.strip_edges() if r.display_name.strip_edges() != "" else id.capitalize()
	var piece_ids := []
	var new_pieces := {}
	var slots_seen := {}
	for p in r.pieces:
		if p == null:
			_problem(path, "has an empty piece slot in its pieces list; ignored")
			continue
		var pid := p.id.strip_edges()
		if pid == "":
			pid = id + "_" + _slug(p.display_name)
		if _id_re.search(pid) == null:
			_problem(path, "piece id '%s' must be lower_case letters, digits and _. Piece skipped." % pid)
			continue
		if ItemDB.PARTS.has(pid) or pieces.has(pid) or new_pieces.has(pid):
			_problem(path, "piece id '%s' is already used. Piece skipped." % pid)
			continue
		if not (p.slot in ItemDB.SLOTS):
			_problem(path, "piece '%s' has unknown slot '%s'. Piece skipped." % [pid, p.slot])
			continue
		var part := p.to_part(id)
		if part["name"] == "":
			part["name"] = pid.capitalize()
		if p.slot != "line" and not _SPRITES.has(String(part["art"])):
			var choices := SetPieceDef.art_choices(p.slot)
			_problem(path, "piece '%s' has no valid art; using %s" % [pid, choices[0] if not choices.is_empty() else "the default"])
			part["art"] = choices[0] if not choices.is_empty() else ""
		var bad := _bad_piece_stat(p)
		if bad != "":
			_problem(path, "piece '%s': %s" % [pid, bad])
		if slots_seen.has(p.slot):
			_problem(path, "pieces '%s' and '%s' share the %s slot, so they can't be worn together" % [slots_seen[p.slot], pid, p.slot])
		slots_seen[p.slot] = pid
		new_pieces[pid] = part
		piece_ids.append(pid)
	if piece_ids.is_empty():
		_problem(path, "has no usable pieces. Skipped.")
		return {}
	if slots_seen.size() < 4:
		_problem(path, "can only have %d pieces worn at once, so its 4-piece bonus can never activate" % slots_seen.size())
	var bonus := {}
	for tier in [2, 3, 4]:
		bonus[tier] = _bonus_entry(r.get("bonus_%d" % tier), tier, fuel, path)
	pieces.merge(new_pieces)
	return {"id": id, "name": shown_name, "fuel": fuel, "color": r.color.to_html(false), "dest": dest, "rare": r.rare,
			"pieces": piece_ids, "bonus": bonus}


func _bonus_entry(b, tier: int, fuel: String, path: String) -> Dictionary:
	if not (b is SetBonusDef):
		_problem(path, "has no %d-piece bonus" % tier)
		return {"text": "(no bonus)", "stats": {}, "mechanics": {}}
	var bd := b as SetBonusDef
	var stats := {}
	var raw := bd.stats()
	for k in raw:
		if not ItemDB.STATS.has(k):
			_problem(path, "%d-piece bonus raises unknown stat '%s'; ignored" % [tier, k])
		elif fuel != "" and not ItemDB.STATS[k]["per_fuel"]:
			_problem(path, "%d-piece bonus raises %s, which only works on sets for all fuels; ignored" % [tier, k])
		else:
			stats[k] = raw[k]
	var e := {"text": bd.text.strip_edges(), "stats": stats, "mechanics": bd.mechanics()}
	if e["text"] == "":
		e["text"] = "(%d-piece bonus)" % tier
		_problem(path, "%d-piece bonus has no text" % tier)
	if bd.has_transform():
		e["transform"] = {"name": bd.transform_name.strip_edges(),
						  "color": bd.transform_color.to_html(false) if bd.transform_color.a > 0.0 else "",
						  "heat_mult": bd.heat_mult}
	return e


func _bad_piece_stat(p: SetPieceDef) -> String:
	match p.slot:
		"line":
			return "" if p.flow > 0.0 else "flow should be above 0"
		"nozzle":
			return "" if p.cone > 0.0 and p.reach > 0.0 else "cone and reach should be above 0"
		"shroud":
			return "" if p.heat_cap > 0.0 else "heat_cap should be above 0"
	return ""


# ======================================================================= helpers
func _id_of(raw: String, path: String) -> String:
	var id := raw.strip_edges()
	if id == "":
		id = path.get_file().get_basename()
	if _id_re.search(id) == null:
		_problem(path, "id '%s' must be lower_case letters, digits and _ only. Skipped." % id)
		return ""
	return id


func _slug(s: String) -> String:
	var out := ""
	for ch in s.to_lower().strip_edges():
		out += ch if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9") else "_"
	while out.contains("__"):
		out = out.replace("__", "_")
	return out.trim_prefix("_").trim_suffix("_")


func _problem(path: String, msg: String) -> void:
	problems.append("%s %s" % [path.get_file(), msg])


func _check_references() -> void:
	for fac in WorldDB.FACTIONS:
		var rewards: Dictionary = WorldDB.FACTIONS[fac]["rewards"]
		for lvl in rewards:
			var sid: String = rewards[lvl].get("set_blueprint", "")
			if sid != "" and not SetDB.SETS.has(sid):
				problems.append("world_db.gd: %s reputation %d rewards blueprints for set '%s', which doesn't exist" % [fac, int(lvl), sid])
	if ItemDB.AFFIXES.is_empty():
		problems.append("No affixes loaded from %s" % EFFECTS_DIR)
	if SetDB.SETS.is_empty():
		problems.append("No sets loaded from %s" % SETS_DIR)


## One line per problem, or "OK".
func report() -> String:
	if problems.is_empty():
		return "Content OK: %d affixes, %d behaviors, %d sets, %d set pieces" % [
			ItemDB.AFFIXES.size(), ItemDB.BEHAVIORS.size(), SetDB.SETS.size(), SetDB.PIECES.size()]
	return "\n".join(problems)
