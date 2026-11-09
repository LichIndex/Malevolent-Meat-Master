class_name CrewTab
extends Control
## v0.7.0: the cat crew. Up to three cats hired off the cat counter fight for you on timed
## expeditions, wearing parts you give them. A part is worn by one fighter at a time: you or
## one cat. Left: the crew and the selected cat's last trip. Middle: its kit. Right: the part
## picker for the slot you clicked, or the expedition planner.

const CARD_H := 100.0

var _cards: VBoxContainer
var _report: PanelKit
var _kit: PanelKit
var _side: PanelKit
var _rebuilder: PanelKit
var sel_id := 0                     # the selected cat (0 = none)
var pick := {}                      # {} = the planner; {"slot": s} or {"tank": i} = the part picker
var plan := {"dest": "", "threat": -1, "minutes": 60}
var _dismiss_at := -100000
var _live := []                     # labels and bars that follow the clock: [{id, kind, label, bar}]
var _sig := ""


func _ready() -> void:
	var left := VBoxContainer.new()
	left.position = Vector2(0, 0)
	left.size = Vector2(320, 596)
	left.add_theme_constant_override("separation", 6)
	add_child(left)
	_cards = VBoxContainer.new()
	_cards.add_theme_constant_override("separation", 4)
	left.add_child(_cards)
	var rsc := ScrollContainer.new()
	rsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(rsc)
	_report = PanelKit.new()
	_report.add_theme_constant_override("separation", 3)
	rsc.add_child(_report)

	var ksc := ScrollContainer.new()
	ksc.position = Vector2(328, 0)
	ksc.size = Vector2(296, 596)
	ksc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(ksc)
	_kit = PanelKit.new()
	_kit.add_theme_constant_override("separation", 3)
	ksc.add_child(_kit)

	var ssc := ScrollContainer.new()
	ssc.position = Vector2(632, 0)
	ssc.size = Vector2(366, 596)
	ssc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(ssc)
	_side = PanelKit.new()
	ssc.add_child(_side)

	_rebuilder = PanelKit.new()
	_rebuilder.visible = false
	add_child(_rebuilder)
	_rebuilder.watch = self             # v0.8.3: rebuild only while this tab is open
	GameState.changed.connect(_on_changed)
	GameState.ticked.connect(_tick)
	visibility_changed.connect(func():
		if is_visible_in_tree():
			_seen())
	rebuild()


## Rebuilds only when something the tab shows changed (truck sales tick `changed` every few
## seconds, and a rebuild would close an open dropdown).
func _on_changed() -> void:
	if _signature() != _sig:
		_rebuilder.request_change(rebuild)


func _signature() -> String:
	return JSON.stringify([GameState.crew, GameState.stash.size(), GameState.next_uid, GameState.equipped, GameState.tanks,
		GameState.built_fuels(), GameState.stats.get("best_threat", 0), GameState.cat_queue.size(), GameState.can_hire(),
		GameState.loot_filter])


func rebuild() -> void:
	_sig = _signature()
	_live = []
	if GameState.find_crew(sel_id).is_empty():
		sel_id = int(GameState.crew[0]["id"]) if not GameState.crew.is_empty() else 0
		pick = {}
	_build_cards()
	_build_report()
	_build_kit()
	_build_side()
	_seen()


func _seen() -> void:
	if sel_id != 0 and is_visible_in_tree():
		GameState.crew_mark_seen(sel_id)


func select(id: int) -> void:
	if id != sel_id:
		sel_id = id
		pick = {}
		plan["threat"] = -1
	rebuild()


# ======================================================================= the crew (left)
func _build_cards() -> void:
	for c in _cards.get_children():
		_cards.remove_child(c)
		c.queue_free()
	for i in Balance.CREW_MAX:
		if i < GameState.crew.size():
			_cards.add_child(_card(GameState.crew[i]))
		else:
			_cards.add_child(_empty_card(i))


func _card(e: Dictionary) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.set_pressed_no_signal(int(e["id"]) == sel_id)
	b.custom_minimum_size = Vector2(0, CARD_H)
	b.clip_contents = true
	b.pressed.connect(select.bind(int(e["id"])))
	b.name = "card_%d" % int(e["id"])
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 6)
	b.add_child(m)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 8)
	m.add_child(h)
	var pic := TextureRect.new()
	pic.texture = Art.frame_texture(WorldDB.CATS[e["coat"]]["art"], 0)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.custom_minimum_size = Vector2(84, 0)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(pic)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)
	var unseen: bool = not e.get("report", {}).is_empty() and not bool(e["report"].get("seen", true))
	v.add_child(_lbl(String(e["name"]).to_upper() + ("  •" if unseen else ""), 18, UITheme.ACCENT))
	var knack := _lbl("%s · %s" % [String(WorldDB.CATS[e["coat"]]["name"]).to_upper(), String(WorldDB.CREW_PERKS[e["coat"]]["short"]).to_upper()], 13, UITheme.TEXT_DIM)
	v.add_child(knack)
	var st := _lbl("", 15, UITheme.TEXT)
	v.add_child(st)
	var bar := PixelBar.new()
	bar.custom_minimum_size = Vector2(0, 10)
	bar.fill_color = UITheme.ACCENT
	bar.visible = GameState.crew_away(e)
	v.add_child(bar)
	_live.append({"id": int(e["id"]), "kind": "card", "label": st, "bar": bar})
	_status_into(e, st, bar)
	b.tooltip_text = "%s, %s\nKnack: %s\n%d trip%s, %d kills" % [e["name"], String(WorldDB.CATS[e["coat"]]["name"]).to_lower(),
		WorldDB.CREW_PERKS[e["coat"]]["text"], int(e.get("trips", 0)), "" if int(e.get("trips", 0)) == 1 else "s", int(e.get("kills", 0))]
	return b


func _empty_card(i: int) -> Button:
	var b := UITheme.button("")
	b.custom_minimum_size = Vector2(0, CARD_H * 0.62)
	b.disabled = true
	b.name = "open_%d" % i
	var cost: int = int(Balance.CREW_HIRE_COSTS[clampi(i, 0, Balance.CREW_HIRE_COSTS.size() - 1)])
	b.text = "OPEN SPOT: HIRE A CAT AT THE COUNTER (%s)" % UITheme.money(cost) if i == GameState.crew.size() else "OPEN SPOT"
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_theme_font_size_override("font_size", 15)
	b.tooltip_text = "Hire the cat on the counter with its HIRE button. Up to %d cats." % Balance.CREW_MAX
	return b


func _status_into(e: Dictionary, l: Label, bar: PixelBar) -> void:
	match GameState.crew_status(e):
		"away":
			var tr: Dictionary = e["trip"]
			l.text = "T%d %s · %s" % [int(tr["threat"]), String(WorldDB.DESTINATIONS[tr["dest"]]["name"]).to_upper(), dur(GameState.crew_trip_left(e))]
			l.add_theme_color_override("font_color", UITheme.ACCENT)
			if bar:
				bar.visible = true
				bar.set_values(GameState.crew_trip_progress(e), 1.0)
		"resting":
			l.text = "RESTING · READY IN " + dur(GameState.crew_rest_left(e))
			l.add_theme_color_override("font_color", UITheme.BAD)
			if bar:
				bar.visible = false
		_:
			l.text = "HOME · READY"
			l.add_theme_color_override("font_color", UITheme.GOOD)
			if bar:
				bar.visible = false


func _tick() -> void:
	for x in _live:
		var e := GameState.find_crew(int(x["id"]))
		if e.is_empty() or not is_instance_valid(x["label"]):
			continue
		if x["kind"] == "card":
			_status_into(e, x["label"], x["bar"])
		elif x["kind"] == "trip" and GameState.crew_away(e):
			(x["label"] as Label).text = "BACK IN " + dur(GameState.crew_trip_left(e))
			(x["bar"] as PixelBar).set_values(GameState.crew_trip_progress(e), 1.0)
		elif x["kind"] == "rest":
			(x["label"] as Label).text = "RESTING AFTER A ROUGH TRIP: READY IN " + dur(GameState.crew_rest_left(e))
	# a rest that ran out doesn't change the save: rebuild so SEND comes back
	for e in GameState.crew:
		if GameState.crew_status(e) == "home" and float(e.get("rest_until", 0.0)) > 0.0 and int(e["id"]) == sel_id and _side_resting:
			_side_resting = false
			_rebuilder.request_rebuild(rebuild)


var _side_resting := false


func _build_report() -> void:
	_report.clear()
	var e := GameState.find_crew(sel_id)
	if e.is_empty():
		_report.note("THE CREW", UITheme.ACCENT)
		_report.note("HIRE A CAT FROM THE CAT COUNTER (RIGHT) AND IT FIGHTS FOR YOU ON EXPEDITIONS: PICK A DESTINATION, A THREAT AND HOW LONG, AND IT COMES BACK WITH MEAT, MATERIALS, INGREDIENTS AND SALVAGE, EVEN WHILE THE GAME IS CLOSED.")
		_report.note("GIVE IT PARTS FROM YOUR STASH. A PART IS WORN BY ONE FIGHTER AT A TIME: YOU OR ONE CAT. A SLOT WITH NOTHING IN IT FIGHTS BARE-PAWED, ABOUT LIKE A STARTER PART.")
		_report.note("ITS COAT IS ITS KNACK: MORE MEAT, MORE OF ONE MATERIAL, MORE INGREDIENTS, SET PIECES OR CHEMICALS.")
		return
	var rep: Dictionary = e.get("report", {})
	if rep.is_empty():
		_report.note("NO TRIPS YET.", UITheme.TEXT_DIM)
		return
	var ok := bool(rep.get("ok", true))
	var head := "LAST TRIP: %s · THREAT %d · %s" % [String(WorldDB.DESTINATIONS.get(rep.get("dest", "outskirts"), {}).get("name", "?")).to_upper(),
		int(rep.get("threat", 0)), _len_text(int(rep.get("minutes", 0)))]
	_report.note(head, UITheme.ACCENT)
	var how := "WENT WELL" if ok else "WENT WRONG: IT CAME HOME EARLY WITH PART OF THE HAUL"
	if bool(rep.get("recalled", false)):
		how = ("RECALLED EARLY" if ok else "RECALLED, AND IT WENT WRONG")
	_report.note(how, UITheme.GOOD if ok else UITheme.BAD)
	_report.note(GameState.crew_report_text(rep).to_upper(), UITheme.TEXT)
	var keys: Array = rep.get("keystones", [])
	if not keys.is_empty():
		_report.note("KEYSTONE: " + ", ".join(PackedStringArray(keys)).to_upper(), Color("ff5a2a"))
	var kept: Array = rep.get("kept", [])
	if not kept.is_empty():
		var shown := kept.slice(0, 8)
		_report.note("KEPT: " + ", ".join(PackedStringArray(shown)).to_upper() + (" +%d MORE" % (kept.size() - 8) if kept.size() > 8 else ""), UITheme.TEXT_DIM)
	if int(rep.get("filtered", 0)) > 0:
		_report.note("THE LOOT FILTER SCRAPPED %d FOR %s" % [int(rep["filtered"]), GameState.gains_text(rep.get("filtered_gains", {}))], UITheme.TEXT_DIM)
	if int(rep.get("cuts", 0)) > 0:
		_report.note("THE MEAT IS IN THE KITCHEN, RAW: SAUCE IT BEFORE IT SPOILS.", UITheme.TEXT_DIM)


# ======================================================================= the kit (middle)
func _build_kit() -> void:
	_kit.clear()
	var e := GameState.find_crew(sel_id)
	if e.is_empty():
		_kit.note("NO CAT SELECTED.", UITheme.TEXT_DIM)
		return
	var away := GameState.crew_away(e)
	_kit.header("%s'S KIT" % String(e["name"]), UITheme.ACCENT, "", "out on a trip: the kit is locked" if away else "click a slot to pick its part")
	_kit_buttons(e, away)
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(e["equipped"].get(slot, 0)))
		var on: bool = pick.get("slot", "") == slot
		var row: ItemRow
		if it.is_empty():
			row = ItemRow.empty(slot, on)
			row.name_label.text = "BARE PAWS"
			row.tooltip_text = "%s: nothing (fights about like a starter part)" % ItemDB.SLOT_NAMES[slot]
		else:
			row = ItemRow.make(it, on, {"crew_mark": false})
		row.name = "kit_" + slot
		row.disabled = away
		row.pressed.connect(_pick.bind({"slot": slot}))
		_kit.add_child(row)
	for i in e["tanks"].size():
		var t: Dictionary = e["tanks"][i]
		var fuel: String = t["fuel"]
		var label := "TANK %d: %s" % [i + 1, "(EMPTY)" if fuel == "" else String(FuelDB.FUELS[fuel]["name"]).to_upper()]
		var b := _kit.list_button(label, "icon_fuel", FuelDB.color_of(fuel) if fuel != "" else UITheme.TEXT_DIM, _pick.bind({"tank": i}), pick.get("tank", -1) == i)
		b.disabled = away
		b.name = "kit_tank_%d" % i
	_kit.note("A PART IS WORN BY ONE FIGHTER AT A TIME. EQUIPPING ONE OF %s'S PARTS IN THE LOADOUT TAB TAKES IT BACK (NOT WHILE IT'S OUT)." % String(e["name"]).to_upper())


func _kit_buttons(e: Dictionary, away: bool) -> void:
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 3)
	_kit.add_child(row2)
	var fill := UITheme.button("EQUIP BEST: FREE PARTS")      # v0.9.17: the one EQUIP BEST, for a cat with no order
	fill.name = "fill"
	fill.tooltip_text = "EQUIP BEST for %s: the best part nobody wears (by tier, then quality) in every slot where it beats what it has, and a fuel in every empty mount." % e["name"]
	fill.disabled = away
	fill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fill.custom_minimum_size = Vector2(0, 36)
	fill.add_theme_font_size_override("font_size", 14)
	fill.clip_text = true
	fill.pressed.connect(_fill)
	row2.add_child(fill)
	var strip := UITheme.button("TAKE ALL OFF")
	strip.name = "strip"
	strip.tooltip_text = "Takes every part off %s; they go back to your stash, free." % e["name"]
	strip.disabled = away
	strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.custom_minimum_size = Vector2(0, 36)
	strip.add_theme_font_size_override("font_size", 14)
	strip.clip_text = true
	strip.pressed.connect(_strip)
	row2.add_child(strip)
	# v0.8.2: the cat's own build order (the Magic 8-Ball's list)
	var o := GameState.order_of(int(e["id"]))
	if not o.is_empty():
		var ad := BuildAds.get_ad(String(o["ad"]))
		var miss := GameState.order_missing(o)
		var ol := _lbl("ORDER: %s%s" % [String(ad["product"]).to_upper(), "  ·  MATCHED" if miss.is_empty() else "  ·  %d TO GO" % miss.size()], 15, BuildAds.arch_color(ad["arch"]))
		ol.name = "CatOrder"
		ol.tooltip_text = "Still missing: " + (", ".join(PackedStringArray(miss)) if not miss.is_empty() else "nothing")
		ol.mouse_filter = Control.MOUSE_FILTER_PASS
		_kit.add_child(ol)
		var wb := UITheme.button("EQUIP BEST: ITS ORDER")        # v0.9.17: the one EQUIP BEST, for the cat's order
		wb.name = "WearOrder"
		wb.tooltip_text = "EQUIP BEST for %s: the best you have for %s (parts others wear stay on them)." % [e["name"], ad["product"]]
		wb.disabled = away or miss.is_empty()
		wb.custom_minimum_size = Vector2(0, 34)
		wb.add_theme_font_size_override("font_size", 14)
		wb.pressed.connect(func():
			var r := GameState.equip_best(int(e["id"]), ad)
			Sfx.play("craft", -8.0, 0.1)
			if (r["on"] as Array).is_empty():
				GameState.notify.emit("Nothing better for %s's order in the stash" % e["name"], UITheme.TEXT_DIM)
			if String(r.get("held", "")) != "":
				GameState.blocked(String(r["held"])))
		_kit.add_child(wb)


func _pick(p: Dictionary) -> void:
	pick = {} if pick == p else p
	rebuild()


func _fill() -> void:
	var n := (GameState.equip_best(sel_id)["on"] as Array).size()      # v0.9.17: the one EQUIP BEST (a cat with an order dresses for it)
	Sfx.play("craft", -8.0, 0.1)
	if n == 0:
		GameState.notify.emit("No free part beats what %s has" % GameState.find_crew(sel_id).get("name", "the cat"), UITheme.TEXT_DIM)


func _strip() -> void:
	GameState.crew_strip(sel_id)
	Sfx.play("craft", -10.0, 0.1)


# ======================================================================= the right column
func _build_side() -> void:
	_side.clear()
	_side_resting = false
	var e := GameState.find_crew(sel_id)
	if e.is_empty():
		_side.header("THE CAT CREW", UITheme.ACCENT, "icon_cat", "up to %d cats fight for you" % Balance.CREW_MAX)
		_side.note("THE FIRST HIRE COSTS %s, THEN %s AND %s. HIRE THE CAT ON THE COUNTER WITH ITS HIRE BUTTON." % [
			UITheme.money(Balance.CREW_HIRE_COSTS[0]), UITheme.money(Balance.CREW_HIRE_COSTS[1]), UITheme.money(Balance.CREW_HIRE_COSTS[2])])
		return
	if pick.has("slot") and not GameState.crew_away(e):
		_slot_picker(e, String(pick["slot"]))
	elif pick.has("tank") and not GameState.crew_away(e) and int(pick["tank"]) < e["tanks"].size():
		_tank_picker(e, int(pick["tank"]))
	else:
		_planner(e)


func _slot_picker(e: Dictionary, slot: String) -> void:
	var nm := String(e["name"]).to_upper()
	_side.header("%s FOR %s" % [String(ItemDB.SLOT_NAMES[slot]).to_upper(), nm], UITheme.ACCENT, ItemDB.SLOT_ICONS[slot])
	_side.action("BACK TO THE EXPEDITION", {}, _pick.bind({}))
	var dest := _dest(e)
	var base := GameState.crew_hold(e, dest)
	_side.note("HOLDS ABOUT THREAT %.1f AT %s NOW." % [base, String(WorldDB.DESTINATIONS[dest]["name"]).to_upper()], UITheme.TEXT)
	var cur := GameState.find_item(int(e["equipped"].get(slot, 0)))
	if not cur.is_empty():
		_side.note("WEARING: " + GameState.item_name(cur).to_upper(), GameState.item_color(cur))
		_side.action("TAKE IT OFF (BARE PAWS)", {}, _unassign.bind(slot))
	var free := GameState.crew_free_parts(slot)
	_side.sep()
	if free.is_empty():
		_side.note("NO FREE %s PARTS. PARTS YOU OR ANOTHER CAT WEAR AREN'T LISTED: TAKE ONE OFF FIRST, OR CRAFT ONE AT THE WORKBENCH." % String(ItemDB.SLOT_NAMES[slot]).to_upper())
		return
	_side.note("FREE PARTS, BEST FIRST (CLICK TO PUT ON). THE TIP SHOWS WHAT IT DOES TO THE THREAT %s HOLDS." % nm, UITheme.TEXT_DIM)
	var shown := 0
	for it in free:
		if shown >= 40:
			_side.note("+%d MORE" % (free.size() - shown))
			break
		var row := ItemRow.make(it)
		row.name = "free_%d" % int(it["uid"])
		row.tooltip_text += "\n" + _hold_delta(e, slot, int(it["uid"]), dest, base)
		row.pressed.connect(_assign.bind(int(it["uid"])))
		_side.add_child(row)
		shown += 1
	# v0.9.7: say what isn't listed, and why
	var held := 0
	for it in GameState.stash:
		if GameState.item_slot(it) == slot and int(it["uid"]) != int(e["equipped"].get(slot, 0)) and not free.has(it):
			held += 1
	if held > 0:
		_side.note("+%d MORE %s PART%s WORN BY YOU OR ANOTHER CAT (NOT LISTED: TAKE ONE OFF FIRST)." % [held, String(ItemDB.SLOT_NAMES[slot]).to_upper(), "" if held == 1 else "S"], UITheme.TEXT_DIM)


## "Holds threat 12.3 -> 13.1 at Rust Flats" with this part in the slot.
func _hold_delta(e: Dictionary, slot: String, uid: int, dest: String, base: float) -> String:
	var keep: Dictionary = e["equipped"].duplicate()
	var keep_t: Array = e["tanks"].duplicate(true)
	e["equipped"][slot] = uid
	GameState._fix_crew_tanks(e)
	var h := GameState.crew_hold(e, dest)
	e["equipped"] = keep
	e["tanks"] = keep_t
	return "%s holds threat %.1f -> %.1f at %s" % [e["name"], base, h, WorldDB.DESTINATIONS[dest]["name"]]


func _tank_picker(e: Dictionary, mount: int) -> void:
	var t: Dictionary = e["tanks"][mount]
	var fuel: String = t["fuel"]
	_side.header("TANK %d FOR %s" % [mount + 1, String(e["name"]).to_upper()], FuelDB.color_of(fuel) if fuel != "" else UITheme.TEXT_DIM, "icon_fuel",
		"empty" if fuel == "" else String(FuelDB.FUELS[fuel]["name"]))
	_side.action("BACK TO THE EXPEDITION", {}, _pick.bind({}))
	_side.note("FUEL COMES FROM YOUR STILLS, SO EVERYONE CAN LOAD THE SAME ONE. A SECOND FUEL THAT HITS ARMOR OR SHIELDS HARD HELPS A LOT; THE CHASSIS SETS THE MOUNTS.", UITheme.TEXT_DIM)
	for fid in GameState.built_fuels():
		if fid == fuel:
			continue
		_side.action("LOAD " + String(FuelDB.FUELS[fid]["name"]).to_upper(), {}, _fuel.bind(mount, fid))
	if mount > 0 and fuel != "":
		_side.action("EMPTY THIS MOUNT", {}, _fuel.bind(mount, ""))


func _planner(e: Dictionary) -> void:
	var nm := String(e["name"]).to_upper()
	var status := GameState.crew_status(e)
	if status == "away":
		_away(e)
		return
	_side.header("SEND %s OUT" % nm, UITheme.ACCENT, WorldDB.CATS[e["coat"]]["art"], String(WorldDB.CREW_PERKS[e["coat"]]["text"]))
	if status == "resting":
		_side_resting = true
		var rl := _side.note("RESTING AFTER A ROUGH TRIP: READY IN " + dur(GameState.crew_rest_left(e)), UITheme.BAD)
		_live.append({"id": int(e["id"]), "kind": "rest", "label": rl, "bar": null})
	var dest := _dest(e)
	# where
	var dd := OptionButton.new()
	dd.name = "dest"
	dd.focus_mode = Control.FOCUS_NONE
	dd.custom_minimum_size = Vector2(0, 36)
	dd.add_theme_font_size_override("font_size", 16)
	var ids := []
	for d in WorldDB.DEST_ORDER:
		if GameState.dest_unlocked(d):
			ids.append(d)
			dd.add_item(String(WorldDB.DESTINATIONS[d]["name"]).to_upper())
	dd.select(maxi(0, ids.find(dest)))
	dd.item_selected.connect(func(i):
		plan["dest"] = ids[i]
		plan["threat"] = -1
		rebuild())
	_side.add_child(dd)
	var hold := GameState.crew_hold(e, dest)
	var mx := GameState.crew_max_threat()
	var threat := int(plan["threat"])
	if threat < 0:
		threat = GameState.crew_safe_threat(hold)
	threat = clampi(threat, 0, mx)
	var hl := _side.note("%s HOLDS ABOUT THREAT %.1f HERE (YOU'VE BEEN TO %d)." % [nm, hold, mx], UITheme.TEXT)
	hl.name = "hold"
	# how deep
	var tr := HBoxContainer.new()
	tr.add_theme_constant_override("separation", 3)
	_side.add_child(tr)
	var minus := _small_btn("-", _set_threat.bind(threat - 1), threat > 0)
	minus.name = "threat_down"
	tr.add_child(minus)
	var tl := UITheme.label("THREAT %d" % threat, UITheme.SIZE_NORMAL, UITheme.ACCENT)
	tl.name = "threat"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.tooltip_text = "No deeper than you've been yourself (threat %d)" % mx
	tl.mouse_filter = Control.MOUSE_FILTER_PASS
	tr.add_child(tl)
	var plus := _small_btn("+", _set_threat.bind(threat + 1), threat < mx)
	plus.name = "threat_up"
	tr.add_child(plus)
	var safe := _small_btn("SAFE", _set_threat.bind(-1), true)
	safe.tooltip_text = "The highest threat with at least 85% odds"
	tr.add_child(safe)
	# how long
	var lr := HBoxContainer.new()
	lr.add_theme_constant_override("separation", 3)
	_side.add_child(lr)
	for m in Balance.CREW_TRIP_MINUTES:
		var c := _small_btn(_len_text(int(m)), _set_minutes.bind(int(m)), true)
		c.toggle_mode = true
		c.set_pressed_no_signal(int(plan["minutes"]) == int(m))
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.name = "len_%d" % int(m)
		lr.add_child(c)
	var minutes := int(plan["minutes"])
	var odds := GameState.crew_odds(hold, threat)
	var kills := GameState.crew_trip_kills(hold, threat, minutes)
	var ex := GameState.crew_expect(String(e["coat"]), dest, threat, kills)
	var ol := _side.note("ODDS OF A CLEAN TRIP: %d%%" % int(round(odds * 100)), _grade(odds, 0.6, 0.85))
	ol.name = "odds"
	var crates := float(ex["crates"])
	_side.note("ABOUT %s KILLS: ~%s RAW CUTS, ~%s SALVAGE CRATES, PLUS MATERIALS AND INGREDIENTS." % [UITheme.grouped(kills), UITheme.grouped(int(ex["cuts"])),
		("%d" % int(round(crates))) if crates >= 10.0 else ("%.1f" % crates)], UITheme.TEXT)
	var send := _side.action("SEND %s FOR %s" % [nm, _len_text(minutes)], {}, _send.bind(dest, threat, minutes), status == "home")
	send.name = "send"
	send.custom_minimum_size = Vector2(0, 44)
	_side.note("IF IT GOES WRONG IT COMES HOME EARLY WITH %d-%d%% OF THE HAUL AND RESTS %s. ITS PARTS ALWAYS COME BACK." % [
		int(Balance.CREW_FAIL_HAUL_MIN * 100), int(Balance.CREW_FAIL_HAUL_MAX * 100),
		dur(maxf(Balance.CREW_REST_MIN, Balance.CREW_REST_FRAC * minutes * 60.0))])
	# what the kit is worth
	_side.sep()
	var f := GameState.kit_factors(GameState.crew_loadout(e))
	_side.note("WHAT %s'S KIT IS WORTH" % nm, UITheme.ACCENT)
	_side.stat("Damage (peak DPS)", UITheme.grouped(int(f["dps"])))
	_side.stat("Fire time (heat)", "%d%%" % int(round(float(f["duty"]) * 100)), _grade(float(f["duty"]), 0.5, 0.7))
	_side.stat("Fuel supply (stills)", "%d%%" % int(round(float(f["fuel"]) * 100)), _grade(float(f["fuel"]), 0.6, 0.95))
	_side.stat("Fuel mix", "x%.2f" % float(f["mix"]), _grade(float(f["mix"]), 0.6, 1.0))
	_side.stat("Reach (range)", "x%.2f" % float(f["reach"]), _grade(float(f["reach"]), 0.7, 1.05))
	_side.note("NOT JUST DAMAGE: A SHROUD THAT KEEPS IT COOL, ENOUGH FUEL FOR ITS FLOW, A SECOND FUEL FOR ARMOR AND SHIELDS AND A LONG NOZZLE ALL COUNT.", UITheme.TEXT_DIM)
	_side.sep()
	var armed := Time.get_ticks_msec() - _dismiss_at < 5000
	var dis := _side.action("CONFIRM: LET %s GO" % nm if armed else "LET %s GO" % nm, {}, _dismiss)
	dis.name = "dismiss"
	dis.tooltip_text = "Frees the spot on the crew. Its parts stay in your stash."
	if armed:
		dis.add_theme_color_override("font_color", UITheme.BAD)


func _away(e: Dictionary) -> void:
	var tr: Dictionary = e["trip"]
	var nm := String(e["name"]).to_upper()
	_side.header("%s IS OUT" % nm, UITheme.ACCENT, WorldDB.CATS[e["coat"]]["art"], String(WorldDB.CREW_PERKS[e["coat"]]["text"]))
	_side.note("%s · THREAT %d · %s TRIP" % [String(WorldDB.DESTINATIONS[tr["dest"]]["name"]).to_upper(), int(tr["threat"]), _len_text(int(tr["minutes"]))], UITheme.TEXT)
	var bar := _side.bar(GameState.crew_trip_progress(e), 1.0, UITheme.ACCENT, 18.0)
	var tl := _side.note("BACK IN " + dur(GameState.crew_trip_left(e)), UITheme.ACCENT)
	tl.name = "left"
	_live.append({"id": int(e["id"]), "kind": "trip", "label": tl, "bar": bar})
	_side.note("ODDS OF A CLEAN TRIP: %d%% · ABOUT %s KILLS" % [int(round(float(tr["odds"]) * 100)), UITheme.grouped(int(tr["kills"]))], _grade(float(tr["odds"]), 0.6, 0.85))
	_side.note("ITS PARTS ARE OUT WITH IT: NO ONE ELSE CAN WEAR, REFINE OR SCRAP THEM TILL IT'S BACK.", UITheme.TEXT_DIM)
	_side.sep()
	var rc := _side.action("RECALL NOW", {}, _recall)
	rc.name = "recall"
	rc.tooltip_text = "Brings it home now with what it has so far. The trip's odds still apply."


# ======================================================================= actions
func _assign(uid: int) -> void:
	if GameState.crew_assign(sel_id, uid):
		Sfx.play("craft", -10.0, 0.1)


func _unassign(slot: String) -> void:
	GameState.crew_unassign(sel_id, slot)


func _fuel(mount: int, fid: String) -> void:
	GameState.crew_set_fuel(sel_id, mount, fid)


func _set_threat(t: int) -> void:
	plan["threat"] = t
	rebuild()


func _set_minutes(m: int) -> void:
	plan["minutes"] = m
	rebuild()


func _send(dest: String, threat: int, minutes: int) -> void:
	if GameState.crew_send(sel_id, dest, threat, minutes):
		Sfx.play("craft", -8.0, 0.1)
		pick = {}


func _recall() -> void:
	if GameState.crew_recall(sel_id):
		Sfx.play("buy", -8.0)


func _dismiss() -> void:
	if Time.get_ticks_msec() - _dismiss_at >= 5000:
		_dismiss_at = Time.get_ticks_msec()
		rebuild()
		return
	_dismiss_at = -100000
	var e := GameState.find_crew(sel_id)
	if GameState.dismiss_crew(sel_id):
		GameState.notify.emit("%s left the crew. Its parts are in your stash." % e.get("name", "The cat"), UITheme.TEXT_DIM)


# ======================================================================= helpers
## The planner's destination: the one picked, else where the truck is headed (if open to the crew).
func _dest(_e: Dictionary) -> String:
	var d := String(plan.get("dest", ""))
	if d == "" or not WorldDB.DESTINATIONS.has(d) or not GameState.dest_unlocked(d):
		d = GameState.destination if GameState.dest_unlocked(GameState.destination) else "outskirts"
		plan["dest"] = d
	return d


static func dur(sec: float) -> String:
	var s := int(ceil(maxf(0.0, sec)))
	if s >= 3600:
		return "%dH %02dM" % [s / 3600, (s % 3600) / 60]
	if s >= 60:
		return "%dM" % (s / 60) if s % 60 == 0 else "%dM %02dS" % [s / 60, s % 60]
	return "%dS" % s


static func _len_text(m: int) -> String:
	return "%dH" % (m / 60) if m >= 60 and m % 60 == 0 else "%dM" % m


static func _grade(v: float, low: float, good: float) -> Color:
	if v >= good:
		return UITheme.GOOD
	if v >= low:
		return UITheme.ACCENT
	return UITheme.BAD


func _small_btn(t: String, cb: Callable, enabled: bool) -> Button:
	var b := UITheme.button(t)
	b.custom_minimum_size = Vector2(52, 36)
	b.add_theme_font_size_override("font_size", 16)
	b.disabled = not enabled
	b.pressed.connect(cb)
	return b


func _lbl(t: String, px: int, col: Color) -> Label:
	var l := UITheme.label(t, px, col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.add_theme_font_size_override("font_size", px)
	return l
