class_name LoadoutTab
extends Control
## Equip the seven flamethrower parts, load fuels and tank mods into the
## chassis mounts, pick armour. The preview shows the assembled pig.
## v0.4: saved loadouts (unlimited, named, with notes and build codes);
## parts in a saved loadout are locked from scrapping.

var _rig: GunRig
var _rig_holder: Node2D
var _slots: PanelKit
var _stash: VBoxContainer
var _filter: OptionButton
var _details: PanelKit
var _stats: PanelKit
var _sel := {"kind": "slot", "slot": "line"}
var _filter_ids := ["", "line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud", "tankmod", "set"]
var _filter_i := 0
var _kit: PanelKit                   # used only for deferred rebuilds
var _lo_sel := -1                    # selected saved loadout
var _lo_confirm := -1                # loadout waiting for a second DELETE press
var _import_code := ""               # a pasted build code being shown as a wishlist


func _ready() -> void:
	var frame := Panel.new()
	frame.position = Vector2(0, 0)
	frame.size = Vector2(320, 228)
	frame.add_theme_stylebox_override("panel", UITheme.tex_box("ui_inset", 4, 4))
	add_child(frame)
	frame.clip_contents = true
	_rig_holder = Node2D.new()
	_rig_holder.position = Vector2(140, 206)
	frame.add_child(_rig_holder)

	var slot_scroll := ScrollContainer.new()
	slot_scroll.position = Vector2(0, 236)
	slot_scroll.size = Vector2(320, 368)
	slot_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(slot_scroll)
	_slots = PanelKit.new()
	_slots.add_theme_constant_override("separation", 3)
	slot_scroll.add_child(_slots)

	var mid := VBoxContainer.new()
	mid.position = Vector2(328, 0)
	mid.size = Vector2(296, 596)
	mid.add_theme_constant_override("separation", 6)
	add_child(mid)
	var mh := HBoxContainer.new()
	mid.add_child(mh)
	mh.add_child(UITheme.label("STASH", UITheme.SIZE_NORMAL, UITheme.ACCENT))
	_filter = OptionButton.new()
	_filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_filter.focus_mode = Control.FOCUS_NONE
	_filter.fit_to_longest_item = false
	_filter.clip_text = true
	for f in _filter_ids:
		_filter.add_item("ALL PARTS" if f == "" else ("SET PIECES" if f == "set" else String(ItemDB.SLOT_NAMES[f]).to_upper()))
	_filter.item_selected.connect(func(i):
		_filter_i = i
		_refresh_stash())
	mh.add_child(_filter)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mid.add_child(sc)
	_stash = VBoxContainer.new()
	_stash.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stash.add_theme_constant_override("separation", 3)
	sc.add_child(_stash)
	var junk := UITheme.button("SCRAP ALL JUNK")
	junk.tooltip_text = "Scraps every unequipped Junk or Scavenged part that has no set and no special effect. Scrapping gives materials, not Energy Sprinkles."
	junk.clip_text = true
	junk.custom_minimum_size = Vector2(0, 36)
	junk.pressed.connect(_scrap_junk)
	mid.add_child(junk)

	var dsc := ScrollContainer.new()
	dsc.position = Vector2(632, 0)
	dsc.size = Vector2(366, 372)
	dsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(dsc)
	_details = PanelKit.new()
	dsc.add_child(_details)
	var ssc := ScrollContainer.new()
	ssc.position = Vector2(632, 380)
	ssc.size = Vector2(366, 216)
	ssc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(ssc)
	_stats = PanelKit.new()
	_stats.add_theme_constant_override("separation", 1)
	ssc.add_child(_stats)

	_kit = PanelKit.new()
	_kit.visible = false
	add_child(_kit)
	GameState.changed.connect(func(): _kit.request_rebuild(_rebuild))
	_rebuild()


func _rebuild() -> void:
	_build_rig()
	_refresh_slots()
	_refresh_stash()
	_refresh_details()
	_refresh_stats()


func _build_rig() -> void:
	if _rig:
		_rig.queue_free()
	_rig = GunRig.new()
	_rig_holder.add_child(_rig)
	var parts := {}
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		if not it.is_empty():
			parts[slot] = {"base": it["base"]}
	var fuels := []
	for t in GameState.tanks:
		fuels.append(t["fuel"])
	_rig.build(parts, fuels)
	_rig.set_aim(deg_to_rad(-12))


func _select(sel: Dictionary) -> void:
	_sel = sel
	if sel["kind"] == "slot" and _filter_ids.has(sel["slot"]):
		_filter_i = _filter_ids.find(sel["slot"])
		_filter.select(_filter_i)
	_refresh_slots()
	_refresh_stash()
	_refresh_details()


func _is_sel(sel: Dictionary) -> bool:
	if sel["kind"] != _sel["kind"]:
		return false
	for k in sel:
		if sel[k] != _sel.get(k):
			return false
	return true


func _refresh_slots() -> void:
	_slots.clear()
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		var sel := {"kind": "slot", "slot": slot}
		var col := SetDB.set_color(GameState.item_set(it)) if GameState.item_set(it) != "" else ItemDB.quality_color(it.get("quality", 1))
		var b := _slots.list_button(GameState.item_name(it), ItemDB.SLOT_ICONS[slot], col, _select.bind(sel), _is_sel(sel))
		b.tooltip_text = ItemDB.SLOT_NAMES[slot]
	for i in GameState.tanks.size():
		var t: Dictionary = GameState.tanks[i]
		var fuel: String = t["fuel"]
		var label := "TANK %d: %s" % [i + 1, "(EMPTY)" if fuel == "" else String(FuelDB.FUELS[fuel]["name"])]
		var mi := GameState.find_item(int(t["mod"]))
		if not mi.is_empty():
			label += " + MOD"
		var sel := {"kind": "tank", "mount": i}
		var b := _slots.list_button(label, "icon_fuel", FuelDB.color_of(fuel) if fuel != "" else UITheme.TEXT_DIM, _select.bind(sel), _is_sel(sel))
		b.tooltip_text = "Tank mount %d" % (i + 1)
	var asel := {"kind": "armor"}
	_slots.list_button("ARMOR: " + String(ItemDB.ARMORS[GameState.armor_id]["name"]), "icon_armor", UITheme.TEXT, _select.bind(asel), _is_sel(asel))
	var lsel := {"kind": "loadouts"}
	var lb := _slots.list_button("LOADOUTS (%d SAVED)" % GameState.loadouts.size(), "icon_crate", UITheme.ACCENT, _select.bind(lsel), _is_sel(lsel))
	lb.tooltip_text = "Save, name and swap whole builds. No limit."


func _item_matches_filter(it: Dictionary) -> bool:
	var f: String = _filter_ids[_filter_i]
	if f == "":
		return true
	if f == "set":
		return GameState.item_set(it) != ""
	return GameState.item_slot(it) == f


func _refresh_stash() -> void:
	for c in _stash.get_children():
		_stash.remove_child(c)
		c.queue_free()
	var items := GameState.stash.duplicate()
	items.sort_custom(_sort_items)
	var shown := 0
	for it in items:
		if not _item_matches_filter(it):
			continue
		var slot := GameState.item_slot(it)
		var sid := GameState.item_set(it)
		var label := GameState.item_name(it)
		if GameState.item_tier(it) > 0:
			label += " T%d" % GameState.item_tier(it)
		if GameState.is_equipped(it["uid"]):
			label = "• " + label
		if it.get("behavior", "") != "":
			label += " *"
		if GameState.in_loadout(int(it["uid"])):
			label += " [SAVED]"
		var col := SetDB.set_color(sid) if sid != "" else ItemDB.quality_color(it["quality"])
		var sel := {"kind": "item", "uid": it["uid"]}
		_details.list_button(label, ItemDB.SLOT_ICONS.get(slot, "icon_line"), col, _select.bind(sel), _is_sel(sel), _stash)
		shown += 1
	if shown == 0:
		_stash.add_child(UITheme.label("NOTHING HERE YET. CRAFT AT THE WORKBENCH OR FIND SALVAGE.", UITheme.SIZE_SMALL, UITheme.TEXT_DIM))


func _sort_items(a: Dictionary, b: Dictionary) -> bool:
	var sa := ItemDB.SLOTS.find(GameState.item_slot(a))
	var sb := ItemDB.SLOTS.find(GameState.item_slot(b))
	if sa == -1:
		sa = 99
	if sb == -1:
		sb = 99
	if sa != sb:
		return sa < sb
	if GameState.item_tier(a) != GameState.item_tier(b):
		return GameState.item_tier(a) > GameState.item_tier(b)
	if int(a["quality"]) != int(b["quality"]):
		return int(a["quality"]) > int(b["quality"])
	return GameState.item_primary_lane(a) > GameState.item_primary_lane(b)


# ======================================================================= details
func _refresh_details() -> void:
	_details.clear()
	match _sel["kind"]:
		"slot":
			_item_details(GameState.find_item(int(GameState.equipped.get(_sel["slot"], 0))))
		"item":
			var it := GameState.find_item(int(_sel["uid"]))
			if it.is_empty():
				_sel = {"kind": "slot", "slot": "line"}
				_refresh_details()
				return
			_item_details(it)
		"tank":
			if int(_sel["mount"]) >= GameState.tanks.size():   # v0.6.2: that mount went away (loadout swap, re-forge)
				_sel = {"kind": "slot", "slot": "line"}
				_refresh_details()
				return
			_tank_details(int(_sel["mount"]))
		"armor":
			_armor_details()
		"loadouts":
			_loadouts_details()


func _item_details(it: Dictionary) -> void:
	if it.is_empty():
		_details.note("EMPTY SLOT")
		return
	var p := ItemDB.part_def(it["base"])
	var slot: String = p["slot"]
	var sid: String = p.get("set", "")
	var q: Dictionary = ItemDB.QUALITIES[it["quality"]]
	var ptier := GameState.item_tier(it)
	_details.header(GameState.item_name(it), SetDB.set_color(sid) if sid != "" else ItemDB.quality_color(it["quality"]),
		ItemDB.SLOT_ICONS[slot], ("%s · T%d · %s quality (x%.2f)" % [ItemDB.SLOT_NAMES[slot], ptier, q["name"], q["mult"]]) if ptier >= 0 else "")
	var lines := [GameState.item_primary_text(it)]
	var eq_uid := int(GameState.equipped.get(slot, 0))
	if ItemDB.SLOTS.has(slot) and eq_uid != it["uid"]:
		var eq := GameState.find_item(eq_uid)
		var ring := func(x: Dictionary) -> bool: return float(GameState.item_archetype(x).get("mechanics", {}).get("ring_radius", 0.0)) > 0.0
		if not eq.is_empty() and not ring.call(it) and not ring.call(eq):
			var d := GameState.item_primary_lane(it) - GameState.item_primary_lane(eq)
			if absf(d) > 0.001:
				lines.append("[color=%s]%s %s vs equipped[/color]" % ["#8fe06a" if d > 0 else "#ff4a3a", "▲" if d > 0 else "▼",
					("%.2f" % absf(d)) if absf(d) < 1.0 else ("%.1f" % absf(d))])
	lines.append_array(GameState.item_lane_lines(it))
	for a in it.get("affixes", []):
		lines.append("[color=#ffb43b]%s:[/color] %s" % [String(ItemDB.AFFIXES[a["id"]]["label"]).to_upper(), GameState.affix_text(a)])
	if it.get("behavior", "") != "" and ItemDB.BEHAVIORS.has(it["behavior"]):
		var bd: Dictionary = ItemDB.BEHAVIORS[it["behavior"]]
		lines.append("[color=#c070ff]* %s:[/color] %s" % [String(bd["label"]).to_upper(), bd["desc"]])
	if sid != "":
		var sd: Dictionary = SetDB.SETS[sid]
		var owned := _set_pieces_equipped(sid)
		lines.append("")
		lines.append("[color=#%s]SET: %s (%d/4 equipped)[/color]" % [SetDB.set_color(sid).to_html(false), String(sd["name"]).to_upper(), owned])
		for tier in [2, 3, 4]:
			var on: bool = owned >= tier
			lines.append("[color=%s]%d: %s[/color]" % ["#8fe06a" if on else "#a8977c", tier, sd["bonus"][tier]["text"]])
	lines.append("")
	lines.append("[color=#a8977c]%s[/color]" % p.get("desc", ""))
	_details.text("\n".join(PackedStringArray(lines)))
	var equipped := GameState.is_equipped(it["uid"])
	if slot == "tankmod":
		for i in GameState.tanks.size():
			if GameState.tanks[i]["fuel"] != "":
				_details.action("PUT ON TANK %d" % (i + 1), {}, _put_mod.bind(i, it["uid"]), int(GameState.tanks[i]["mod"]) != int(it["uid"]))
	elif not equipped:
		_details.action("EQUIP", {}, _equip.bind(it["uid"]))
	var locked := GameState.in_loadout(int(it["uid"]))
	if not equipped and not locked:
		var extra := ""
		var lane := GameState.item_lane(it)
		if lane != "" and not GameState.lane_blueprints.has(lane):
			extra += ", LEARN %s LANE" % String(ItemDB.ARCHETYPES[lane]["name"]).to_upper()
		var mg := int(EndgameDB.MUTAGEN_SCRAP[clampi(int(it["quality"]), 0, 4)])
		if mg > 0:
			extra += ", +%d MUTAGEN" % mg
		if sid != "":
			_details.action("BREAK DOWN  +%d SHARDS%s" % [GameState.shard_value(it), extra], {}, _scrap.bind(it["uid"]))
		else:
			_details.action("SCRAP  +" + GameState.scrap_text(it) + extra, {}, _scrap.bind(it["uid"]))
		if not it.get("affixes", []).is_empty():
			_details.note("SCRAPPING RECORDS ITS AFFIXES IN THE LIBRARY.")
	elif locked and not equipped:
		_details.note("IN A SAVED LOADOUT, SO IT CAN'T BE SCRAPPED. EDIT OR DELETE THAT LOADOUT FIRST.", UITheme.ACCENT)
	else:
		_details.note("EQUIPPED. REFINE IT AT THE WORKBENCH (PRODUCTION TAB).")


func _set_pieces_equipped(sid: String) -> int:
	var n := 0
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		if GameState.item_set(it) == sid:
			n += 1
	return n


func _tank_details(mount: int) -> void:
	var t: Dictionary = GameState.tanks[mount]
	var fuel: String = t["fuel"]
	_details.header("Tank mount %d" % (mount + 1), FuelDB.color_of(fuel) if fuel != "" else UITheme.TEXT_DIM, "icon_fuel",
		"empty" if fuel == "" else String(FuelDB.FUELS[fuel]["tank"]))
	var lo := GameState.compute_loadout()
	for prof in lo["tanks"]:
		if prof["fuel"] == fuel:
			_details.stat("Fuel", prof["name"], prof["color"])
			_details.stat("Capacity", "%d units" % int(prof["capacity"]))
			_details.stat("Regen", "%.1f/s" % prof["regen"])
			_details.stat("Stack damage", "%.2f / tick" % prof["dmg"])
			_details.stat("Burn", "%.1f s" % prof["burn"])
			_details.stat("Heat per unit", "%.2f" % prof["heat"])
			_details.stat("vs H / S / A", "x%.2f / x%.2f / x%.2f" % [prof["mult_health"], prof["mult_shield"], prof["mult_armor"]])
	_details.sep()
	_details.note("LOAD A FUEL (ONE TANK PER BUILT STILL):", UITheme.ACCENT)
	for fid in GameState.built_fuels():
		if fid == fuel:
			continue
		_details.action("LOAD " + String(FuelDB.FUELS[fid]["name"]).to_upper(), {}, _load_fuel.bind(mount, fid))
	if mount > 0 and fuel != "":
		_details.action("EMPTY THIS MOUNT", {}, _load_fuel.bind(mount, ""))
	if GameState.built_fuels().size() <= 1:
		_details.note("BUILD MORE STILLS IN PRODUCTION TO UNLOCK FUELS. EXTRA MOUNTS COME FROM THE CHASSIS (HIGHER TIERS, THE RACK LANE).")
	_details.sep()
	var mi := GameState.find_item(int(t["mod"]))
	_details.note("TANK MOD: " + ("NONE" if mi.is_empty() else GameState.item_name(mi) + " (" + GameState.item_primary_text(mi) + ")"), UITheme.ACCENT)
	if not mi.is_empty():
		_details.action("REMOVE MOD", {}, _put_mod.bind(mount, 0))
	for it in GameState.stash:
		if GameState.item_slot(it) == "tankmod" and not GameState.is_equipped(it["uid"]):
			_details.action("FIT " + GameState.item_name(it).to_upper(), {}, _put_mod.bind(mount, it["uid"]), fuel != "")


func _armor_details() -> void:
	_details.header("Armor", UITheme.SHIELD, "icon_armor", "one piece worn · caps: 10 temp HP, 2/s regen")
	for id in ItemDB.ARMORS:
		var a: Dictionary = ItemDB.ARMORS[id]
		var owned := GameState.owned_armors.has(id)
		var label := "%s  (%d HP @ %.2f/S)" % [String(a["name"]).to_upper(), int(a["pool"]), a["regen"]]
		if id == GameState.armor_id:
			_details.note("WORN: " + label, UITheme.GOOD)
		elif owned:
			_details.action("WEAR " + label, {}, _armor.bind(id))
		else:
			_details.action("BUY " + label, {"cash": int(a["cost"])}, _armor.bind(id))


# ======================================================================= loadouts
func _loadouts_details() -> void:
	_details.header("Loadouts", UITheme.ACCENT, "icon_crate", "%d saved · no limit · saved parts can't be scrapped" % GameState.loadouts.size())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	_details.add_child(row)
	var name_edit := UITheme.line_edit("NAME THIS BUILD")
	row.add_child(name_edit)
	var save := UITheme.button("SAVE GUN")
	save.custom_minimum_size = Vector2(0, 34)
	save.pressed.connect(func(): _save_loadout(name_edit.text))
	name_edit.text_submitted.connect(func(t): _save_loadout(t))
	row.add_child(save)
	for i in GameState.loadouts.size():
		var l: Dictionary = GameState.loadouts[i]
		var missing := GameState.loadout_missing(i)
		var t := "%s · %s" % [l["name"], GameState.loadout_tag(l)]
		if not missing.is_empty():
			t += " · MISSING %d" % missing.size()
		_details.list_button(t, "icon_crate", UITheme.BAD if not missing.is_empty() else UITheme.TEXT, _pick_loadout.bind(i), i == _lo_sel)
		if i == _lo_sel:
			_loadout_controls(i)
	if GameState.loadouts.is_empty():
		_details.note("NOTHING SAVED YET. NAME THE GUN YOU HAVE ON AND PRESS SAVE GUN.")
	_details.sep()
	_import_block()


func _loadout_controls(i: int) -> void:
	var l: Dictionary = GameState.loadouts[i]
	var box := PanelKit.new()
	box.add_theme_constant_override("separation", 3)
	_details.add_child(box)
	var lines := []
	for slot in ItemDB.SLOTS:
		if not l["parts"].has(slot):
			continue
		var it := GameState.find_item(int(l["parts"][slot]))
		var nm := "[color=#ff4a3a]MISSING[/color]" if it.is_empty() else GameState.item_name(it).to_upper() + ((" T%d" % GameState.item_tier(it)) if GameState.item_tier(it) > 0 else "")
		lines.append("[color=#a8977c]%s:[/color] %s" % [String(ItemDB.SLOT_NAMES[slot]).to_upper(), nm])
	for j in l["tanks"].size():
		var tk: Dictionary = l["tanks"][j]
		var fuel := "(EMPTY)" if tk["fuel"] == "" or not FuelDB.FUELS.has(tk["fuel"]) else String(FuelDB.FUELS[tk["fuel"]]["name"]).to_upper()
		var mi := GameState.find_item(int(tk["mod"]))
		lines.append("[color=#a8977c]TANK %d:[/color] %s%s" % [j + 1, fuel, "" if mi.is_empty() else " + " + GameState.item_name(mi).to_upper()])
	lines.append("[color=#a8977c]ARMOR:[/color] %s" % String(ItemDB.ARMORS.get(l["armor"], {"name": "?"})["name"]).to_upper())
	if String(l.get("note", "")) != "":
		lines.append("[color=#ffb43b]NOTE:[/color] " + String(l["note"]))
	box.text("\n".join(PackedStringArray(lines)))
	box.action("PUT THIS ON THE GUN", {}, _apply_loadout.bind(i), true, "icon_crate")
	box.action("SAVE CURRENT GUN OVER IT", {}, _overwrite_loadout.bind(i))
	var r1 := HBoxContainer.new()
	r1.add_theme_constant_override("separation", 4)
	box.add_child(r1)
	var rn := UITheme.line_edit("NEW NAME", l["name"])
	r1.add_child(rn)
	var rb := UITheme.button("RENAME")
	rb.custom_minimum_size = Vector2(0, 34)
	rb.pressed.connect(func(): _rename_loadout(i, rn.text))
	rn.text_submitted.connect(func(t): _rename_loadout(i, t))
	r1.add_child(rb)
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 4)
	box.add_child(r2)
	var ne := UITheme.line_edit("NOTE (WHAT IT'S FOR)", l.get("note", ""), 120)
	r2.add_child(ne)
	var nb := UITheme.button("NOTE")
	nb.custom_minimum_size = Vector2(0, 34)
	nb.pressed.connect(func(): _note_loadout(i, ne.text))
	ne.text_submitted.connect(func(t): _note_loadout(i, t))
	r2.add_child(nb)
	var r3 := HBoxContainer.new()
	r3.add_theme_constant_override("separation", 4)
	box.add_child(r3)
	for spec in [["UP", _move_loadout.bind(i, -1), i > 0], ["DOWN", _move_loadout.bind(i, 1), i < GameState.loadouts.size() - 1],
			["CLONE", _duplicate_loadout.bind(i), true], [("SURE?" if _lo_confirm == i else "DELETE"), _delete_loadout.bind(i), true]]:
		var b := UITheme.button(spec[0])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 34)
		b.disabled = not spec[2]
		b.pressed.connect(spec[1])
		if spec[0] == "SURE?":
			b.add_theme_color_override("font_color", UITheme.BAD)
		r3.add_child(b)
	var code := GameState.build_code(l)
	var r4 := HBoxContainer.new()
	r4.add_theme_constant_override("separation", 4)
	box.add_child(r4)
	var ce := UITheme.line_edit("", code, 0)
	ce.editable = true
	ce.select_all_on_focus = true
	r4.add_child(ce)
	var cb := UITheme.button("COPY CODE")
	cb.custom_minimum_size = Vector2(0, 34)
	cb.pressed.connect(func(): _copy_code(code))
	r4.add_child(cb)
	box.sep()


func _import_block() -> void:
	_details.note("IMPORT A BUILD CODE: SEE WHAT IT ASKS FOR, AND SAVE IT AS A LOADOUT FROM YOUR BEST MATCHING PARTS.", UITheme.TEXT)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	_details.add_child(row)
	var e := UITheme.line_edit("PASTE MMM4: CODE", _import_code, 0)
	e.select_all_on_focus = true
	row.add_child(e)
	var rb := UITheme.button("READ")
	rb.custom_minimum_size = Vector2(0, 34)
	rb.pressed.connect(func(): _read_code(e.text))
	e.text_submitted.connect(func(t): _read_code(t))
	row.add_child(rb)
	if _import_code == "":
		return
	var rows := GameState.wishlist(_import_code)
	if rows.is_empty():
		_details.note("THAT ISN'T A v0.4 BUILD CODE.", UITheme.BAD)
		return
	var lines := []
	for r in rows:
		var want := "%s %s" % [String(ItemDB.QUALITIES[clampi(int(r["quality"]), 0, 4)]["name"]), r["want"]]
		var aff := []
		for a in r["affixes"]:
			if ItemDB.AFFIXES.has(String(a[0])):
				aff.append(GameState.affix_text({"id": String(a[0]), "value": float(a[1])}))
		var have: Dictionary = r["have"]
		lines.append("[color=#a8977c]%s:[/color] %s%s\n   [color=%s]%s[/color]" % [String(ItemDB.SLOT_NAMES[r["slot"]]).to_upper(), want.to_upper(),
			(" (" + ", ".join(PackedStringArray(aff)).to_upper() + ")") if not aff.is_empty() else "",
			"#8fe06a" if not have.is_empty() else "#ff4a3a",
			("HAVE: " + GameState.item_name(have).to_upper() + " T%d" % GameState.item_tier(have)) if not have.is_empty() else "NOT OWNED YET: FARM IT"])
	_details.text("\n".join(PackedStringArray(lines)))
	_details.action("SAVE AS LOADOUT", {}, _import_loadout)


func _pick_loadout(i: int) -> void:
	_lo_sel = -1 if _lo_sel == i else i
	_lo_confirm = -1
	Sfx.play("ui_click", -10.0)
	_refresh_details()


func _save_loadout(nm: String) -> void:
	_lo_sel = GameState.save_loadout(nm)
	Sfx.play("craft", -8.0)
	GameState.notify.emit("Loadout saved: " + String(GameState.loadouts[_lo_sel]["name"]), UITheme.GOOD)


func _apply_loadout(i: int) -> void:
	var missing := GameState.apply_loadout(i)
	Sfx.play("craft", -6.0)
	if missing.is_empty():
		GameState.notify.emit("Loadout on: " + String(GameState.loadouts[i]["name"]), UITheme.GOOD)
	else:
		GameState.notify.emit("Loadout on, %d part%s missing (kept what was equipped)" % [missing.size(), "" if missing.size() == 1 else "s"], UITheme.ACCENT)


func _overwrite_loadout(i: int) -> void:
	GameState.overwrite_loadout(i)
	Sfx.play("craft", -8.0)
	GameState.notify.emit("Loadout updated: " + String(GameState.loadouts[i]["name"]), UITheme.GOOD)


func _rename_loadout(i: int, nm: String) -> void:
	GameState.rename_loadout(i, nm)


func _note_loadout(i: int, t: String) -> void:
	GameState.set_loadout_note(i, t.strip_edges())


func _move_loadout(i: int, step: int) -> void:
	_lo_sel = GameState.move_loadout(i, step)


func _duplicate_loadout(i: int) -> void:
	_lo_sel = GameState.duplicate_loadout(i)


func _delete_loadout(i: int) -> void:
	if _lo_confirm != i:
		_lo_confirm = i
		_refresh_details()
		return
	_lo_confirm = -1
	_lo_sel = -1
	GameState.delete_loadout(i)


func _copy_code(code: String) -> void:
	DisplayServer.clipboard_set(code)
	GameState.notify.emit("Build code copied", UITheme.GOOD)


func _read_code(code: String) -> void:
	_import_code = code.strip_edges()
	_refresh_details()


func _import_loadout() -> void:
	var i := GameState.import_code(_import_code)
	if i >= 0:
		_lo_sel = i
		_import_code = ""
		GameState.notify.emit("Imported as a loadout", UITheme.GOOD)


# ======================================================================= stats
func _refresh_stats() -> void:
	_stats.clear()
	var lo := GameState.compute_loadout()
	_stats.stat("Flow" + ("" if lo["tank_malus"] <= 0.0 else " (-%d%% extra tanks)" % int(lo["tank_malus"] * 100)), "%.1f units/s" % lo["flow"])
	_stats.stat("Cone / range", "%d° / %d" % [int(lo["cone"]), int(lo["range"])])
	_stats.stat("Heat cap / cooling", "%d / %d/s" % [int(lo["heat_cap"]), int(lo["cool"])], UITheme.HOT)
	_stats.stat("Peak DPS per target (tank 1)", str(int(lo["peak_dps"])), UITheme.HOT)
	_stats.stat("HP / temp HP", "%d / %d" % [Balance.PLAYER_MAX_HP, int(lo["armor_pool"])], UITheme.SHIELD)
	for prof in lo["tanks"]:
		_stats.stat(prof["name"], "%d cap  %.1f/s" % [int(prof["capacity"]), prof["regen"]], prof["color"])
	if not lo.get("lanes", []).is_empty():
		_stats.note("LANES: " + ", ".join(PackedStringArray(lo["lanes"])).to_upper(), UITheme.ACCENT)
	for b in lo["behavior_ids"]:
		if ItemDB.BEHAVIORS.has(b):
			_stats.stat("* " + String(ItemDB.BEHAVIORS[b]["label"]), "active", Color("c070ff"))
	for line in lo["set_lines"]:
		_stats.note(line, Color("9fe8ff"))


# ======================================================================= actions
func _equip(uid: int) -> void:
	GameState.equip(uid)
	Sfx.play("craft", -10.0, 0.1)


func _scrap(uid: int) -> void:
	var it := GameState.find_item(uid)
	var is_set := GameState.item_set(it) != ""
	var got := "" if it.is_empty() or is_set else GameState.scrap_text(it)
	var v := GameState.scrap(uid)
	Sfx.play("buy", -6.0)
	_sel = {"kind": "slot", "slot": "line"}
	if v > 0:
		if is_set:
			GameState.notify.emit("Broken down for %d Blueprint Shards" % v, UITheme.SHARDS)
		else:
			GameState.notify.emit("Scrapped for " + got.to_lower(), UITheme.ARMOR)


func _scrap_junk() -> void:
	var before := GameState.mats.duplicate()
	var n := 0
	for it in GameState.stash.duplicate():
		if int(it["quality"]) <= 1 and not GameState.is_equipped(it["uid"]) and not GameState.in_loadout(int(it["uid"])) \
				and GameState.item_set(it) == "" and it.get("behavior", "") == "" and not ItemDB.part_def(it["base"]).has("keystone"):
			if GameState.scrap(it["uid"]) > 0:
				n += 1
	Sfx.play("buy", -6.0)
	var got := []
	for m in WorldDB.MAT_ORDER:
		var d := int(round(float(GameState.mats[m]) - float(before[m])))
		if d > 0:
			got.append("%d %s" % [d, String(WorldDB.MATERIALS[m]["name"]).to_lower()])
	GameState.notify.emit("Scrapped %d junk part%s for %s" % [n, "" if n == 1 else "s", ", ".join(PackedStringArray(got)) if not got.is_empty() else "nothing"], UITheme.ARMOR)


func _put_mod(mount: int, uid: int) -> void:
	GameState.set_tank_mod(mount, uid)
	Sfx.play("craft", -10.0)


func _load_fuel(mount: int, fid: String) -> void:
	GameState.set_tank_fuel(mount, fid)
	Sfx.play("craft", -10.0)


func _armor(id: String) -> void:
	if GameState.buy_or_select_armor(id):
		Sfx.play("buy", -6.0)
