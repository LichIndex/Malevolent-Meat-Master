extends Node
## Loads every part effect and set from res://content/ into ItemDB and SetDB
## at startup. Each file is checked; a broken one is skipped and explained
## in `problems` (also printed to Godot's Output panel), so a typo never
## crashes the game. Folders whose name starts with "_" are ignored, which
## is handy for drafts. See CONTENT_GUIDE.md.

const EFFECTS_DIR := "res://content/effects"
const SETS_DIR := "res://content/sets"
const FUELS_DIR := "res://content/fuels"
const ARCHETYPES_DIR := "res://content/archetypes"
const KEYSTONES_DIR := "res://content/keystones"
const MUTATORS_DIR := "res://content/mutators"
const TIERS_FILE := "res://content/tiers.tres"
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
	_load_fuels()
	_load_lanes()
	_load_mutators()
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


# ======================================================================= fuels
func _load_fuels() -> void:
	var fuels := {}
	for path in list_files(FUELS_DIR):
		var r := ResourceLoader.load(path)
		if not (r is FuelDef):
			_problem(path, "is not a FuelDef resource, skipped")
			continue
		var id := _id_of((r as FuelDef).id, path)
		if id == "" or fuels.has(id):
			if id != "":
				_problem(path, "uses the id '%s' twice. Skipped." % id)
			continue
		var e: Dictionary = (r as FuelDef).to_entry()
		if String(e["name"]).strip_edges() == "":
			e["name"] = id.capitalize()
		var bp: Dictionary = e["blueprint"]
		if not bp.is_empty() and not WorldDB.DESTINATIONS.has(bp["dest"]):
			_problem(path, "blueprint drops at unknown destination '%s'; it will never drop" % bp["dest"])
		fuels[id] = e
		files[id] = path
	if fuels.is_empty():
		problems.append("No fuels loaded from %s" % FUELS_DIR)
	FuelDB.FUELS = fuels
	var order := fuels.keys()
	order.sort_custom(func(a, b): return int(fuels[a]["order"]) < int(fuels[b]["order"]) if int(fuels[a]["order"]) != int(fuels[b]["order"]) else String(a) < String(b))
	FuelDB.ORDER = order


# ======================================================================= lanes and keystones
func _load_lanes() -> void:
	# drop parts built on an earlier load (the lab reloads content)
	for pid in ItemDB.PARTS.keys():
		if ItemDB.PARTS[pid].has("lane") or ItemDB.PARTS[pid].has("keystone"):
			ItemDB.PARTS.erase(pid)
	var tiers: TierTable = null
	if ResourceLoader.exists(TIERS_FILE):
		tiers = ResourceLoader.load(TIERS_FILE) as TierTable
	if tiers == null:
		problems.append("%s is missing; using the built-in tier baselines" % TIERS_FILE)
		tiers = TierTable.new()
	ItemDB.TIERS = tiers
	var lanes := {}
	for path in list_files(ARCHETYPES_DIR):
		var r := ResourceLoader.load(path)
		if not (r is ArchetypeDef):
			_problem(path, "is not an ArchetypeDef resource, skipped")
			continue
		var a := r as ArchetypeDef
		var id := _id_of(a.id, path)
		if id == "":
			continue
		if lanes.has(id) or files.has(id):
			_problem(path, "uses the id '%s', already used. Skipped." % id)
			continue
		if not (a.slot in ItemDB.SLOTS):
			_problem(path, "has unknown slot '%s'. Skipped." % a.slot)
			continue
		var lines := _checked_lines(a.lines(), path)
		var names := a.tier_names
		var entry := {"slot": a.slot, "name": a.display_name.strip_edges() if a.display_name.strip_edges() != "" else id.capitalize(),
			"feeds": Array(a.feeds), "plays_like": a.plays_like, "benefit": a.benefit.strip_edges(), "drawback": a.drawback.strip_edges(),
			"art": a.art, "primary_mult": a.primary_mult, "mounts_set": a.mounts_set, "lines": lines, "mechanics": a.mechanics(),
			"order": a.order}
		lanes[id] = entry
		files[id] = path
		for t in range(1, TierTable.TOP + 1):
			var part := tiers.baseline(a.slot, t)
			var nm: String = names[t - 1] if names.size() >= t else ""
			if nm.strip_edges() == "" and t == 5 and names.size() >= 4 and String(names[3]).strip_edges() != "":
				nm = "%s Prime" % String(names[3]).strip_edges()           # v0.9.28: T5 wears the T4 name, Prime
			part["name"] = nm.strip_edges() if nm.strip_edges() != "" else "%s Mk %d" % [entry["name"], t]
			part["lane"] = id
			part["desc"] = a.plays_like
			if a.slot == "line":
				part["hose"] = a.hose_color.to_html(false)
				part["hose_w"] = a.hose_width
			else:
				part["art"] = a.art if _SPRITES.has(a.art) else _default_art(a.slot)
			ItemDB.PARTS["%s_%s_t%d" % [a.slot, id, t]] = part
	# slot order, then each file's `order`, then id: lanes_for_slot() lists them this way
	var ids := lanes.keys()
	var slot_order := ItemDB.SLOTS
	ids.sort_custom(func(x, y):
		var sx := slot_order.find(lanes[x]["slot"])
		var sy := slot_order.find(lanes[y]["slot"])
		if sx != sy:
			return sx < sy
		if int(lanes[x]["order"]) != int(lanes[y]["order"]):
			return int(lanes[x]["order"]) < int(lanes[y]["order"])
		return String(x) < String(y))
	var sorted := {}
	for id in ids:
		sorted[id] = lanes[id]
	ItemDB.ARCHETYPES = sorted
	var keys := {}
	for path in list_files(KEYSTONES_DIR):
		var r := ResourceLoader.load(path)
		if not (r is KeystoneDef):
			_problem(path, "is not a KeystoneDef resource, skipped")
			continue
		var k := r as KeystoneDef
		var id := _id_of(k.id, path)
		if id == "" or keys.has(id):
			continue
		if not (k.slot in ItemDB.SLOTS):
			_problem(path, "has unknown slot '%s'. Skipped." % k.slot)
			continue
		var mech := k.mechanics()
		if mech.is_empty() and k.lines().is_empty():
			_problem(path, "changes nothing (no mechanics or stat lines). Skipped.")
			continue
		var part := tiers.baseline(k.slot, 4)
		part["name"] = k.display_name.strip_edges() if k.display_name.strip_edges() != "" else id.capitalize()
		part["keystone"] = id
		part["scales"] = true
		part["desc"] = k.rule
		part["cost"] = 0
		if k.slot == "line":
			part["hose"] = k.hose_color.to_html(false)
			part["hose_w"] = 6.0
		else:
			part["art"] = k.art if _SPRITES.has(k.art) else _default_art(k.slot)
		keys[id] = {"slot": k.slot, "name": part["name"], "rule": k.rule.strip_edges(), "cost_text": k.cost_text.strip_edges(),
			"feeds": Array(k.feeds), "primary_mult": k.primary_mult, "lines": _checked_lines(k.lines(), path), "mechanics": mech,
			"min_threat": k.min_threat, "weight": maxf(0.0, k.weight), "part": "key_" + id}
		ItemDB.PARTS["key_" + id] = part
		files["key_" + id] = path
	ItemDB.KEYSTONES = keys
	for slot in ItemDB.SLOTS:
		if ItemDB.lanes_for_slot(slot).is_empty():
			problems.append("No archetype lanes for the %s slot in %s" % [slot, ARCHETYPES_DIR])


func _checked_lines(raw: Array, path: String) -> Array:
	var out := []
	for l in raw:
		if not ItemDB.STATS.has(l["stat"]):
			_problem(path, "raises unknown stat '%s'; ignored" % l["stat"])
			continue
		out.append(l)
	return out


func _default_art(slot: String) -> String:
	var choices := SetPieceDef.art_choices(slot)
	return choices[0] if not choices.is_empty() else ""


# ======================================================================= mutators
func _load_mutators() -> void:
	var muts := {}
	for path in list_files(MUTATORS_DIR):
		var r := ResourceLoader.load(path)
		if not (r is MutatorDef):
			_problem(path, "is not a MutatorDef resource, skipped")
			continue
		var id := _id_of((r as MutatorDef).id, path)
		if id == "" or muts.has(id):
			continue
		var e: Dictionary = (r as MutatorDef).to_entry()
		if String(e["name"]).strip_edges() == "":
			e["name"] = id.capitalize()
		muts[id] = e
		files[id] = path
	EndgameDB.MUTATORS = muts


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
		# v0.9.24: a piece's lane is fixed; one that names no lane (or a lane of another slot) is the slot's first
		var pl := String(part.get("lane", ""))
		if not ItemDB.ARCHETYPES.has(pl) or String(ItemDB.ARCHETYPES[pl]["slot"]) != p.slot:
			var lanes := ItemDB.lanes_for_slot(p.slot)
			if pl != "":
				_problem(path, "piece '%s' names lane '%s', which isn't a %s lane; using %s" % [pid, pl, p.slot, lanes[0] if not lanes.is_empty() else "none"])
			part["lane"] = lanes[0] if not lanes.is_empty() else ""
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
			"build": r.build.strip_edges(), "pieces": piece_ids, "bonus": bonus}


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
		else:
			stats[k] = raw[k]          # stats that can't be per fuel (heat cap, swap time...) apply to the whole gun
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
		return "Content OK: %d fuels, %d lanes, %d keystones, %d affixes, %d behaviors, %d sets, %d set pieces, %d mutators" % [
			FuelDB.FUELS.size(), ItemDB.ARCHETYPES.size(), ItemDB.KEYSTONES.size(), ItemDB.AFFIXES.size(),
			ItemDB.BEHAVIORS.size(), SetDB.SETS.size(), SetDB.PIECES.size(), EndgameDB.MUTATORS.size()]
	return "\n".join(problems)
