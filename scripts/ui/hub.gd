extends Control
## The Smokehouse: between-run preparation (design doc §3 step 1, §9, §10).
## Equip parts / fuel / armour, craft parts at the Workbench, buy fuels and
## armour, spend proceeds on upgrades, then head back into the wastes.

enum Tab { STASH, WORKBENCH, FUEL, ARMOR, UPGRADES }

var _funds_label: Label
var _slot_buttons := {}
var _stats_grid: GridContainer
var _tabs: TabContainer
var _lists := {}                      # Tab -> VBoxContainer
var _stash_filter := ""
var _filter_buttons := {}
var _detail_title: Label
var _detail_body: RichTextLabel
var _detail_icon: TextureRect
var _action_a: Button
var _action_b: Button
var _message: Label
var _record: Label
var _selected := {}                   # {"kind": ..., "id": ..., "uid": ...}
var _group := ButtonGroup.new()


func _ready() -> void:
	theme = UITheme.get_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build()
	GameState.changed.connect(_refresh_all)
	_refresh_all()
	_select_default()
	_show_last_run()


# ======================================================================= layout
func _build() -> void:
	var bg := TextureRect.new()
	bg.texture = Art.texture("bg_smokehouse")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.02, 0.02, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	# ---- header
	var title := UITheme.label("THE SMOKEHOUSE", 40, UITheme.ACCENT)
	title.add_theme_constant_override("outline_size", 10)
	title.position = Vector2(20, 10)
	add_child(title)
	var fbox := HBoxContainer.new()
	fbox.position = Vector2(880, 12)
	fbox.custom_minimum_size = Vector2(384, 40)
	fbox.alignment = BoxContainer.ALIGNMENT_END
	fbox.add_theme_constant_override("separation", 10)
	add_child(fbox)
	fbox.add_child(UITheme.label("SECURED FUNDS", UITheme.SIZE_SMALL, UITheme.TEXT_DIM))
	fbox.add_child(UITheme.icon_rect("icon_cash", 34))
	_funds_label = UITheme.label("$0", 40, UITheme.CASH)
	fbox.add_child(_funds_label)

	# ---- left: loadout
	var left := PanelContainer.new()
	left.position = Vector2(12, 66)
	left.size = Vector2(400, 586)
	add_child(left)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 6)
	left.add_child(lv)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	lv.add_child(head)
	var pig := UITheme.icon_rect("player_body", 56)
	head.add_child(pig)
	var hv := VBoxContainer.new()
	head.add_child(hv)
	hv.add_theme_constant_override("separation", 0)
	hv.add_child(UITheme.label("LOADOUT", UITheme.SIZE_BIG, UITheme.ACCENT))
	hv.add_child(UITheme.label("CLICK A SLOT TO SWAP IT", UITheme.SIZE_SMALL, UITheme.TEXT_DIM))
	for slot in ["line", "tank", "nozzle", "fuel", "armor"]:
		var b := UITheme.button("", ItemDB.SLOT_ICONS[slot])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 36)
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.tooltip_text = ItemDB.SLOT_NAMES[slot]
		b.pressed.connect(_on_slot_pressed.bind(slot))
		lv.add_child(b)
		_slot_buttons[slot] = b
	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 4)
	lv.add_child(sep)
	_stats_grid = GridContainer.new()
	_stats_grid.columns = 2
	_stats_grid.add_theme_constant_override("h_separation", 14)
	_stats_grid.add_theme_constant_override("v_separation", 1)
	lv.add_child(_stats_grid)

	# ---- middle: tabs
	_tabs = TabContainer.new()
	_tabs.position = Vector2(424, 66)
	_tabs.size = Vector2(470, 586)
	add_child(_tabs)
	var names := {Tab.STASH: "STASH", Tab.WORKBENCH: "CRAFT", Tab.FUEL: "FUEL", Tab.ARMOR: "ARMOR", Tab.UPGRADES: "UPGRADES"}
	for tab in [Tab.STASH, Tab.WORKBENCH, Tab.FUEL, Tab.ARMOR, Tab.UPGRADES]:
		var page := VBoxContainer.new()
		page.name = names[tab]
		page.add_theme_constant_override("separation", 8)
		_tabs.add_child(page)
		if tab == Tab.STASH:
			var frow := HBoxContainer.new()
			frow.add_theme_constant_override("separation", 4)
			page.add_child(frow)
			for f in ["", "line", "tank", "nozzle"]:
				var fb := UITheme.button("ALL" if f == "" else "", "" if f == "" else ItemDB.SLOT_ICONS[f])
				fb.toggle_mode = true
				fb.custom_minimum_size = Vector2(70, 36)
				fb.tooltip_text = "All parts" if f == "" else ItemDB.SLOT_NAMES[f]
				fb.pressed.connect(_on_filter.bind(f))
				frow.add_child(fb)
				_filter_buttons[f] = fb
		elif tab == Tab.WORKBENCH:
			page.add_child(UITheme.label("PAY TO CRAFT. QUALITY IS A GAMBLE.", UITheme.SIZE_SMALL, UITheme.TEXT_DIM))
		var scroll := ScrollContainer.new()
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		page.add_child(scroll)
		var list := VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation", 4)
		scroll.add_child(list)
		_lists[tab] = list

	# ---- right: details
	var right := PanelContainer.new()
	right.position = Vector2(906, 66)
	right.size = Vector2(362, 476)
	add_child(right)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 8)
	right.add_child(rv)
	var dh := HBoxContainer.new()
	dh.add_theme_constant_override("separation", 10)
	rv.add_child(dh)
	_detail_icon = UITheme.icon_rect("icon_flame", 48)
	dh.add_child(_detail_icon)
	_detail_title = UITheme.label("", UITheme.SIZE_NORMAL, UITheme.ACCENT)
	_detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_title.custom_minimum_size = Vector2(250, 0)
	dh.add_child(_detail_title)
	_detail_body = RichTextLabel.new()
	_detail_body.bbcode_enabled = true
	_detail_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detail_body.scroll_active = true
	rv.add_child(_detail_body)
	var arow := HBoxContainer.new()
	arow.add_theme_constant_override("separation", 6)
	rv.add_child(arow)
	_action_a = UITheme.button("")
	_action_a.custom_minimum_size = Vector2(0, 46)
	_action_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_action_a.pressed.connect(_on_action.bind(0))
	arow.add_child(_action_a)
	_action_b = UITheme.button("")
	_action_b.custom_minimum_size = Vector2(0, 46)
	_action_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_action_b.pressed.connect(_on_action.bind(1))
	arow.add_child(_action_b)

	# ---- go button
	var go := UITheme.button("ENTER THE WASTES", "icon_flame")
	go.position = Vector2(906, 552)
	go.size = Vector2(362, 100)
	go.add_theme_font_size_override("font_size", UITheme.SIZE_BIG)
	go.pressed.connect(_on_go)
	add_child(go)

	# ---- footer
	_message = UITheme.label("", UITheme.SIZE_NORMAL, UITheme.TEXT)
	_message.position = Vector2(16, 662)
	_message.size = Vector2(880, 24)
	_message.clip_text = true
	add_child(_message)
	_record = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	_record.position = Vector2(16, 690)
	add_child(_record)


# ======================================================================= refresh
func _refresh_all() -> void:
	_funds_label.text = UITheme.money(GameState.funds)
	_refresh_slots()
	_refresh_stats()
	_refresh_lists()
	_refresh_details()
	var s: Dictionary = GameState.stats
	_record.text = "RUNS %d  ·  EXTRACTED %d  ·  ROASTED %d  ·  BEST THREAT %d  ·  BEST HAUL %s  ·  LIFETIME %s" % [
		int(s["runs"]), int(s["extractions"]), int(s["deaths"]), int(s["best_threat"]),
		UITheme.money(s["best_haul"]), UITheme.money(s["lifetime_earned"])]


func _refresh_slots() -> void:
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(GameState.equipped[slot])
		var b: Button = _slot_buttons[slot]
		b.text = GameState.item_name(it)
		b.add_theme_color_override("font_color", ItemDB.quality_color(it["quality"]))
	var fb: Button = _slot_buttons["fuel"]
	fb.text = ItemDB.FUELS[GameState.fuel_id]["name"]
	fb.add_theme_color_override("font_color", Color(ItemDB.FUELS[GameState.fuel_id]["color"]))
	var ab: Button = _slot_buttons["armor"]
	ab.text = ItemDB.ARMORS[GameState.armor_id]["name"]


func _stat_row(k: String, v: String, color := UITheme.TEXT) -> void:
	_stats_grid.add_child(UITheme.label(k, UITheme.SIZE_SMALL, UITheme.TEXT_DIM))
	_stats_grid.add_child(UITheme.label(v, UITheme.SIZE_SMALL, color))


func _refresh_stats() -> void:
	for c in _stats_grid.get_children():
		_stats_grid.remove_child(c)
		c.queue_free()
	var s := GameState.compute_stats()
	_stat_row("FLOW", "%.1f UNITS/S" % s["flow"])
	_stat_row("TANK", "%d UNITS" % int(s["capacity"]))
	_stat_row("CONE / RANGE", "%d\u00b0 / %d" % [int(s["cone"]), int(s["range"])])
	_stat_row("STACK DMG", "%.2f / TICK" % s["stack_damage"])
	_stat_row("BURN", "%.1f S / STACK" % s["burn_duration"])
	_stat_row("PEAK STACKS", "%d / TARGET" % int(round(s["peak_stacks"])), UITheme.ACCENT)
	_stat_row("PEAK DPS", "%d / TARGET" % int(round(s["peak_dps"])), UITheme.HOT)
	_stats_grid.add_child(UITheme.label("VS H / S / A", UITheme.SIZE_SMALL, UITheme.TEXT_DIM))
	var mult_row := HBoxContainer.new()
	mult_row.add_theme_constant_override("separation", 10)
	mult_row.add_child(UITheme.label("\u00d7%.2f" % s["mult_health"], UITheme.SIZE_SMALL, UITheme.HEALTH))
	mult_row.add_child(UITheme.label("\u00d7%.2f" % s["mult_shield"], UITheme.SIZE_SMALL, UITheme.SHIELD))
	mult_row.add_child(UITheme.label("\u00d7%.2f" % s["mult_armor"], UITheme.SIZE_SMALL, UITheme.ARMOR))
	_stats_grid.add_child(mult_row)
	_stat_row("FUEL REGEN", "%.1f/S IDLE" % s["regen"])
	if s["armor_pool"] > 0.0:
		_stat_row("HP / TEMP HP", "%d / %d @ %.2f/S" % [Balance.PLAYER_MAX_HP, int(s["armor_pool"]), s["armor_regen"]], UITheme.SHIELD)
	else:
		_stat_row("HP / TEMP HP", "%d / NONE" % Balance.PLAYER_MAX_HP)
	_stat_row("MEAT PRICE", "\u00d7%.2f" % s["meat_mult"], UITheme.CASH)


func _list_button(text: String, icon_id: String, color: Color, sel: Dictionary) -> Button:
	var b := UITheme.button(text, icon_id)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.toggle_mode = true
	b.button_group = _group
	b.custom_minimum_size = Vector2(0, 40)
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_theme_color_override("font_color", color)
	b.set_meta("sel", sel)
	if _same_sel(sel, _selected):
		b.set_pressed_no_signal(true)
	b.pressed.connect(_select.bind(sel))
	return b


func _clear(list: VBoxContainer) -> void:
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()


func _refresh_lists() -> void:
	# stash
	var stash_list: VBoxContainer = _lists[Tab.STASH]
	_clear(stash_list)
	var items := GameState.stash.duplicate()
	items.sort_custom(_stash_sort)
	for it in items:
		var slot: String = ItemDB.PARTS[it["base"]]["slot"]
		if _stash_filter != "" and slot != _stash_filter:
			continue
		var label := GameState.item_name(it)
		if GameState.is_equipped(it["uid"]):
			label = "• " + label + "  [EQUIPPED]"
		stash_list.add_child(_list_button(label, ItemDB.SLOT_ICONS[slot],
			ItemDB.quality_color(it["quality"]), {"kind": "item", "uid": it["uid"]}))
	for f in _filter_buttons:
		_filter_buttons[f].set_pressed_no_signal(f == _stash_filter)

	# workbench
	var wb: VBoxContainer = _lists[Tab.WORKBENCH]
	_clear(wb)
	for slot in ItemDB.SLOTS:
		for id in ItemDB.parts_for_slot(slot):
			var p: Dictionary = ItemDB.PARTS[id]
			var afford := GameState.funds >= int(p["cost"])
			wb.add_child(_list_button("%s  %s" % [p["name"], UITheme.money(p["cost"])], ItemDB.SLOT_ICONS[slot],
				UITheme.TEXT if afford else UITheme.TEXT_DIM, {"kind": "blueprint", "id": id}))

	# fuel
	var fl: VBoxContainer = _lists[Tab.FUEL]
	_clear(fl)
	for id in ItemDB.FUELS:
		var f: Dictionary = ItemDB.FUELS[id]
		var tag := "EQUIPPED" if id == GameState.fuel_id else ("OWNED" if GameState.owned_fuels.has(id) else UITheme.money(f["cost"]))
		fl.add_child(_list_button("%s  [%s]" % [f["name"], tag], "icon_fuel", Color(f["color"]),
			{"kind": "fuel", "id": id}))

	# armour
	var al: VBoxContainer = _lists[Tab.ARMOR]
	_clear(al)
	for id in ItemDB.ARMORS:
		var a: Dictionary = ItemDB.ARMORS[id]
		var tag := "EQUIPPED" if id == GameState.armor_id else ("OWNED" if GameState.owned_armors.has(id) else UITheme.money(a["cost"]))
		al.add_child(_list_button("%s  [%s]" % [a["name"], tag], "icon_armor", UITheme.TEXT,
			{"kind": "armor", "id": id}))

	# upgrades
	var ul: VBoxContainer = _lists[Tab.UPGRADES]
	_clear(ul)
	for id in ItemDB.UPGRADES:
		var u: Dictionary = ItemDB.UPGRADES[id]
		var lvl: int = GameState.upgrades[id]
		ul.add_child(_list_button("%s  LV %d/%d" % [u["name"], lvl, int(u["max"])], u["icon"], UITheme.TEXT,
			{"kind": "upgrade", "id": id}))


const _SLOT_ORDER := {"line": 0, "tank": 1, "nozzle": 2}


func _stash_sort(a: Dictionary, b: Dictionary) -> bool:
	var sa: int = _SLOT_ORDER[ItemDB.PARTS[a["base"]]["slot"]]
	var sb: int = _SLOT_ORDER[ItemDB.PARTS[b["base"]]["slot"]]
	if sa != sb:
		return sa < sb
	return GameState.item_primary(a) > GameState.item_primary(b)


# ======================================================================= selection + details
func _same_sel(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty() or a["kind"] != b["kind"]:
		return false
	if a["kind"] == "item":
		return a["uid"] == b["uid"]
	return a["id"] == b["id"]


func _select(sel: Dictionary) -> void:
	_selected = sel
	_refresh_details()


func _select_default() -> void:
	_selected = {"kind": "item", "uid": GameState.equipped["line"]}
	_refresh_lists()
	_refresh_details()


func _refresh_details() -> void:
	_action_a.visible = false
	_action_b.visible = false
	_action_a.disabled = false
	_action_b.disabled = false
	if _selected.is_empty():
		_detail_title.text = ""
		_detail_body.text = ""
		return
	match _selected["kind"]:
		"item": _details_item()
		"blueprint": _details_blueprint()
		"fuel": _details_fuel()
		"armor": _details_armor()
		"upgrade": _details_upgrade()


func _c(col: Color) -> String:
	return "#" + col.to_html(false)


func _delta_text(new_v: float, old_v: float, fmt := "%.1f") -> String:
	var d := new_v - old_v
	if absf(d) < 0.001:
		return "[color=#a8977c](same as equipped)[/color]"
	var col := UITheme.GOOD if d > 0 else UITheme.BAD
	var arrow := "▲" if d > 0 else "▼"
	return "[color=%s]%s %s vs equipped[/color]" % [_c(col), arrow, fmt % absf(d)]


func _details_item() -> void:
	var it := GameState.find_item(_selected["uid"])
	if it.is_empty():
		_selected = {}
		_refresh_details()
		return
	var p: Dictionary = ItemDB.PARTS[it["base"]]
	var slot: String = p["slot"]
	var q: Dictionary = ItemDB.QUALITIES[it["quality"]]
	_detail_icon.texture = Art.frame_texture(ItemDB.SLOT_ICONS[slot])
	_detail_title.text = GameState.item_name(it).to_upper()
	_detail_title.add_theme_color_override("font_color", ItemDB.quality_color(it["quality"]))
	var lines := []
	lines.append("[color=#a8977c]%s  ·  %s QUALITY (×%.2f)[/color]" % [ItemDB.SLOT_NAMES[slot].to_upper(), q["name"].to_upper(), q["mult"]])
	lines.append("")
	lines.append(GameState.item_primary_text(it))
	var eq := GameState.find_item(GameState.equipped[slot])
	if not GameState.is_equipped(it["uid"]) and not eq.is_empty():
		lines.append(_delta_text(GameState.item_primary(it), GameState.item_primary(eq), "%.1f"))
	if it["affixes"].size() > 0:
		lines.append("")
		for a in it["affixes"]:
			lines.append("[color=%s]%s:[/color] %s" % [_c(UITheme.ACCENT), ItemDB.AFFIXES[a["id"]]["label"].to_upper(), GameState.affix_text(a)])
	lines.append("")
	lines.append("[color=#a8977c]%s[/color]" % p["desc"])
	if it.get("found", false):
		lines.append("[color=%s]Pulled from a salvage crate.[/color]" % _c(UITheme.GOOD))
	_detail_body.text = "\n".join(PackedStringArray(lines))
	var equipped := GameState.is_equipped(it["uid"])
	_set_action(_action_a, "EQUIPPED" if equipped else "EQUIP", equipped)
	_set_action(_action_b, "SCRAP +" + UITheme.money(GameState.scrap_value(it)), equipped)


func _details_blueprint() -> void:
	var id: String = _selected["id"]
	var p: Dictionary = ItemDB.PARTS[id]
	var slot: String = p["slot"]
	_detail_icon.texture = Art.frame_texture(ItemDB.SLOT_ICONS[slot])
	_detail_title.text = ("CRAFT: " + p["name"]).to_upper()
	_detail_title.add_theme_color_override("font_color", UITheme.ACCENT)
	var lines := []
	lines.append("[color=#a8977c]%s BLUEPRINT[/color]" % ItemDB.SLOT_NAMES[slot].to_upper())
	lines.append("")
	var stat := ItemDB.primary_stat_name(slot)
	var base_v: float = p[stat]
	match slot:
		"line": lines.append("Flow %.1f units/s at Scavenged" % base_v)
		"tank": lines.append("Capacity %d units at Scavenged" % int(base_v))
		"nozzle": lines.append("Cone %d°, range %d at Scavenged" % [int(p["cone"]), int(base_v)])
	var lo: float = base_v * ItemDB.QUALITIES[0]["mult"]
	var hi: float = base_v * ItemDB.QUALITIES[-1]["mult"]
	lines.append("[color=#a8977c]Rolls %.0f - %.0f depending on quality[/color]" % [lo, hi] if slot != "line" else
		"[color=#a8977c]Rolls %.1f - %.1f depending on quality[/color]" % [lo, hi])
	lines.append("")
	lines.append("[color=%s]QUALITY ODDS (WORKBENCH LV %d)[/color]" % [_c(UITheme.ACCENT), GameState.upgrades["bench"]])
	lines.append(_odds_text(float(GameState.upgrades["bench"])))
	lines.append("")
	lines.append("[color=#a8977c]%s[/color]" % p["desc"])
	_detail_body.text = "\n".join(PackedStringArray(lines))
	var cost: int = p["cost"]
	_set_action(_action_a, "CRAFT " + UITheme.money(cost), GameState.funds < cost)


func _odds_text(level: float) -> String:
	var weights := []
	var total := 0.0
	for q in ItemDB.QUALITIES:
		var w := maxf(0.0, q["weight"] + q["shift"] * level)
		weights.append(w)
		total += w
	var parts := []
	for i in ItemDB.QUALITIES.size():
		var pct: float = 100.0 * weights[i] / total
		parts.append("[color=%s]%s %s%%[/color]" % [_c(ItemDB.quality_color(i)), ItemDB.QUALITIES[i]["name"], ("%.1f" % pct) if pct < 10.0 else str(int(round(pct)))])
	return "  ".join(PackedStringArray(parts))


func _details_fuel() -> void:
	var id: String = _selected["id"]
	var f: Dictionary = ItemDB.FUELS[id]
	_detail_icon.texture = Art.frame_texture("icon_fuel")
	_detail_title.text = f["name"].to_upper()
	_detail_title.add_theme_color_override("font_color", Color(f["color"]))
	var lines := []
	lines.append("[color=#a8977c]FUEL[/color]")
	lines.append("")
	lines.append("Stack damage %.2f per tick" % f["dmg"])
	lines.append("Burn duration ×%.2f" % f["burn"])
	lines.append("[color=%s]vs Health ×%.2f[/color]" % [_c(UITheme.HEALTH), f["mult_health"]])
	lines.append("[color=%s]vs Shield ×%.2f[/color]" % [_c(UITheme.SHIELD), f["mult_shield"]])
	lines.append("[color=%s]vs Armor  ×%.2f[/color]" % [_c(UITheme.ARMOR), f["mult_armor"]])
	lines.append("")
	lines.append("[color=#a8977c]%s[/color]" % f["desc"])
	_detail_body.text = "\n".join(PackedStringArray(lines))
	if id == GameState.fuel_id:
		_set_action(_action_a, "EQUIPPED", true)
	elif GameState.owned_fuels.has(id):
		_set_action(_action_a, "EQUIP", false)
	else:
		_set_action(_action_a, "BUY " + UITheme.money(f["cost"]), GameState.funds < int(f["cost"]))


func _details_armor() -> void:
	var id: String = _selected["id"]
	var a: Dictionary = ItemDB.ARMORS[id]
	_detail_icon.texture = Art.frame_texture("icon_armor")
	_detail_title.text = a["name"].to_upper()
	_detail_title.add_theme_color_override("font_color", UITheme.TEXT)
	var lines := []
	lines.append("[color=#a8977c]ARMOR  ·  ONE MAY BE WORN[/color]")
	lines.append("")
	if a["pool"] > 0.0:
		lines.append("[color=%s]Temporary HP %d[/color]  (cap %d)" % [_c(UITheme.SHIELD), int(a["pool"]), int(Balance.ARMOR_POOL_CAP)])
		lines.append("Regenerates %.2f/s  (cap %.0f/s)" % [a["regen"], Balance.ARMOR_REGEN_CAP])
		lines.append("[color=#a8977c]Regen pauses %.1fs after a hit. Absorbs whole hits before core HP.[/color]" % Balance.ARMOR_REGEN_DELAY)
	else:
		lines.append("No temporary HP.")
	lines.append("")
	lines.append("[color=#a8977c]%s[/color]" % a["desc"])
	_detail_body.text = "\n".join(PackedStringArray(lines))
	if id == GameState.armor_id:
		_set_action(_action_a, "EQUIPPED", true)
	elif GameState.owned_armors.has(id):
		_set_action(_action_a, "EQUIP", false)
	else:
		_set_action(_action_a, "BUY " + UITheme.money(a["cost"]), GameState.funds < int(a["cost"]))


func _details_upgrade() -> void:
	var id: String = _selected["id"]
	var u: Dictionary = ItemDB.UPGRADES[id]
	var lvl: int = GameState.upgrades[id]
	_detail_icon.texture = Art.frame_texture(u["icon"])
	_detail_title.text = u["name"].to_upper()
	_detail_title.add_theme_color_override("font_color", UITheme.ACCENT)
	var lines := []
	lines.append("[color=#a8977c]UPGRADE  ·  LEVEL %d / %d[/color]" % [lvl, int(u["max"])])
	lines.append("")
	lines.append(u["desc"])
	lines.append("")
	match id:
		"still":
			var now_v := Balance.FUEL_REGEN_BASE + lvl * Balance.STILL_REGEN_PER_LEVEL
			lines.append("Base fuel regen %.1f/s → [color=%s]%.1f/s[/color]" % [now_v, _c(UITheme.GOOD), now_v + Balance.STILL_REGEN_PER_LEVEL])
		"bench":
			lines.append("[color=#a8977c]Now:[/color] " + _odds_text(float(lvl)))
			lines.append("[color=#a8977c]Next:[/color] " + _odds_text(float(lvl + 1)))
		"butcher":
			var m := 1.0 + lvl * Balance.BUTCHER_BONUS_PER_LEVEL
			lines.append("Meat price ×%.2f → [color=%s]×%.2f[/color]" % [m, _c(UITheme.GOOD), m + Balance.BUTCHER_BONUS_PER_LEVEL])
	_detail_body.text = "\n".join(PackedStringArray(lines))
	if GameState.upgrade_maxed(id):
		_set_action(_action_a, "MAXED", true)
	else:
		var cost := GameState.upgrade_cost(id)
		_set_action(_action_a, "UPGRADE " + UITheme.money(cost), GameState.funds < cost)


func _set_action(b: Button, text: String, disabled: bool) -> void:
	b.visible = true
	b.text = text
	b.disabled = disabled


# ======================================================================= actions
func _on_action(which: int) -> void:
	match _selected.get("kind", ""):
		"item":
			if which == 0:
				GameState.equip(_selected["uid"])
				Sfx.play("craft", -10.0, 0.1)
				_say("Equipped.", UITheme.TEXT)
			else:
				var it := GameState.find_item(_selected["uid"])
				var nm := GameState.item_name(it)
				var v := GameState.scrap(_selected["uid"])
				_selected = {}
				Sfx.play("buy", -6.0)
				_say("Scrapped %s for %s." % [nm, UITheme.money(v)], UITheme.CASH)
		"blueprint":
			var it := GameState.craft(_selected["id"])
			if it.is_empty():
				return
			Sfx.play("craft", -4.0, 0.05)
			_selected = {"kind": "item", "uid": it["uid"]}
			_say("Crafted: %s!" % GameState.item_name(it), ItemDB.quality_color(it["quality"]))
			_tabs.current_tab = Tab.STASH
		"fuel":
			if GameState.buy_or_select_fuel(_selected["id"]):
				Sfx.play("buy", -4.0)
				_say("Fuel loaded: %s." % ItemDB.FUELS[_selected["id"]]["name"], UITheme.TEXT)
		"armor":
			if GameState.buy_or_select_armor(_selected["id"]):
				Sfx.play("buy", -4.0)
				_say("Now wearing: %s." % ItemDB.ARMORS[_selected["id"]]["name"], UITheme.TEXT)
		"upgrade":
			if GameState.buy_upgrade(_selected["id"]):
				Sfx.play("craft", -4.0)
				_say("%s upgraded." % ItemDB.UPGRADES[_selected["id"]]["name"], UITheme.GOOD)
	_refresh_all()


func _on_slot_pressed(slot: String) -> void:
	Sfx.play("ui_click", -8.0)
	match slot:
		"fuel":
			_tabs.current_tab = Tab.FUEL
			_select({"kind": "fuel", "id": GameState.fuel_id})
		"armor":
			_tabs.current_tab = Tab.ARMOR
			_select({"kind": "armor", "id": GameState.armor_id})
		_:
			_stash_filter = slot
			_tabs.current_tab = Tab.STASH
			_select({"kind": "item", "uid": GameState.equipped[slot]})
	_refresh_lists()


func _on_filter(f: String) -> void:
	_stash_filter = f
	_refresh_lists()


func _on_go() -> void:
	Sfx.play("extract_start", -8.0, 0.0)
	get_tree().change_scene_to_file("res://scenes/run.tscn")


func _say(text: String, color: Color) -> void:
	_message.text = text
	_message.add_theme_color_override("font_color", color)


func _show_last_run() -> void:
	var r: Dictionary = GameState.last_run
	if r.is_empty():
		_say("Welcome to the Smokehouse. Gear up, then head out and roast something.", UITheme.TEXT)
		return
	if r.get("extracted", false):
		var extra := ""
		if r.get("salvage", []).size() > 0:
			extra = "  +%d salvaged part(s) in your stash." % r["salvage"].size()
		_say("Last run: EXTRACTED with %s at threat %d.%s" % [UITheme.money(r["proceeds"]), int(r["threat"]), extra], UITheme.GOOD)
	else:
		_say("Last run: ROASTED at threat %d. Lost %s of unsecured meat." % [int(r["threat"]), UITheme.money(r["proceeds"])], UITheme.BAD)
