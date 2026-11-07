class_name CraftTab
extends Control
## v0.7.7: the CRAFT tab (the Workbench's crafting pages, which used to share a narrow column
## of the Production tab). Left: the page (PARTS, SET BLUEPRINTS, BENCH & LIBRARY), and for
## PARTS the slot and tier. Right: the page laid out in two columns of cards. The actions and
## texts are WorkbenchPanel's.

const PAGES := ["PARTS", "SETS", "BENCH"]
const PAGE_NAMES := {"PARTS": "PARTS", "SETS": "SET BLUEPRINTS", "BENCH": "BENCH & LIBRARY"}
const CARD_W := 356.0

var wb := WorkbenchPanel.new()
var page := "PARTS"
var _left: PanelKit
var _scroll: ScrollContainer
var _body: VBoxContainer
var _kit: PanelKit                   # deferred rebuilds only


func _ready() -> void:
	wb.host = self
	var lsc := ScrollContainer.new()
	lsc.position = Vector2(0, 0)
	lsc.size = Vector2(250, 600)
	lsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(lsc)
	_left = PanelKit.new()
	_left.name = "Pages"
	lsc.add_child(_left)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(258, 0)
	_scroll.size = Vector2(740, 600)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_body = VBoxContainer.new()
	_body.name = "Body"
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 8)
	_scroll.add_child(_body)
	_kit = PanelKit.new()
	_kit.visible = false
	add_child(_kit)
	GameState.changed.connect(func(): _kit.request_rebuild(_rebuild))
	_rebuild()


func refresh_panel() -> void:
	_kit.request_rebuild(_rebuild)


func show_page(p: String) -> void:
	if PAGES.has(p):
		page = p
		_scroll.scroll_vertical = 0
		_rebuild()


func _rebuild() -> void:
	var keep := _scroll.scroll_vertical
	_build_left()
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()
	match page:
		"PARTS":
			_parts()
		"SETS":
			_sets()
		"BENCH":
			_bench()
	_restore.call_deferred(keep)


func _restore(v: int) -> void:
	_scroll.scroll_vertical = v


func _build_left() -> void:
	_left.clear()
	_left.header("Workbench", UITheme.ACCENT, "icon_bench", "lv %d · %s" % [int(GameState.upgrades["workbench"]), wb._wallet_line()])
	for p in PAGES:
		var b := UITheme.button(PAGE_NAMES[p])
		b.name = "page_" + p
		b.toggle_mode = true
		b.set_pressed_no_signal(p == page)
		b.custom_minimum_size = Vector2(0, 38)
		b.add_theme_font_size_override("font_size", 16)
		b.pressed.connect(_pick_page.bind(p))
		_left.add_child(b)
	if page != "PARTS":
		return
	_left.sep()
	var top := GameState.max_craft_tier()
	if wb.craft_tier <= 0 or wb.craft_tier > top:
		wb.craft_tier = top
	_left.note("SLOT", UITheme.ACCENT)
	for slot in WorkbenchPanel.CRAFT_SLOTS:
		var b := UITheme.button(String(ItemDB.SLOT_NAMES[slot]).to_upper(), ItemDB.SLOT_ICONS[slot])
		b.name = "slot_" + slot
		b.toggle_mode = true
		b.set_pressed_no_signal(slot == wb.craft_slot)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 36)
		b.add_theme_font_size_override("font_size", 15)
		b.clip_text = true
		b.pressed.connect(_pick_slot.bind(slot))
		_left.add_child(b)
	_left.note("TIER", UITheme.ACCENT)
	var tiers := HBoxContainer.new()
	tiers.add_theme_constant_override("separation", 3)
	_left.add_child(tiers)
	for t in range(1, 5):
		var tb := UITheme.button("T%d" % t)
		tb.name = "tier_%d" % t
		tb.toggle_mode = true
		tb.set_pressed_no_signal(t == wb.craft_tier)
		tb.disabled = t > top
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 34)
		tb.tooltip_text = "Tier %d" % t if t <= top else "Tier %d unlocks at best threat %d" % [t, int(Balance.TIER_UNLOCK[t])]
		tb.pressed.connect(_pick_tier.bind(t))
		tiers.add_child(tb)
	if top < 4:
		_left.note("T%d UNLOCKS AT BEST THREAT %d." % [top + 1, int(Balance.TIER_UNLOCK[top + 1])])


func _pick_page(p: String) -> void:
	Sfx.play("ui_click", -10.0)
	show_page(p)


func _pick_slot(slot: String) -> void:
	wb.craft_slot = slot
	Sfx.play("ui_click", -10.0)
	_scroll.scroll_vertical = 0
	_rebuild()


func _pick_tier(t: int) -> void:
	wb.craft_tier = t
	Sfx.play("ui_click", -10.0)
	_rebuild()


## Two columns of cards; returns the grid.
func _grid() -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	_body.add_child(g)
	return g


func _card(g: GridContainer) -> PanelKit:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(CARD_W, 0)
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.06, 0.05, 0.82)
	sb.border_color = Color(0.36, 0.25, 0.16)
	sb.set_border_width_all(2)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	frame.add_theme_stylebox_override("panel", sb)
	g.add_child(frame)
	var k := PanelKit.new()
	frame.add_child(k)
	return k


func _note(t: String, col: Color = UITheme.TEXT_DIM) -> void:
	var l := UITheme.label(t, UITheme.SIZE_SMALL, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_child(l)


func _parts() -> void:
	_note("%s · T%d. A LANE IS CRAFTED FROM ITS BLUEPRINT (SCRAP A SALVAGED PART OF THAT LANE TO LEARN IT). QUALITY ROLLS BY YOUR BENCH LEVEL." % [
		String(ItemDB.SLOT_NAMES[wb.craft_slot]).to_upper(), wb.craft_tier], UITheme.ACCENT)
	var g := _grid()
	for lane in ItemDB.lanes_for_slot(wb.craft_slot):
		wb.lane_card(_card(g), lane)
	for base in wb.starters_for(wb.craft_slot):
		wb.starter_card(_card(g), base)


func _sets() -> void:
	_note("A BLUEPRINT COSTS %d SHARDS AND LETS YOU CRAFT THAT PIECE FOREVER. CRAFTED PIECES ROLL A RANDOM LANE OF THEIR SLOT AT YOUR BEST TIER (T%d). %d BLUEPRINT SHARDS; BREAK DOWN SET PIECES FOR MORE." % [
		Balance.SET_BLUEPRINT_COST, GameState.max_craft_tier(), GameState.shards], UITheme.TEXT)
	var by_build := {}
	var order := []
	for sid in SetDB.SETS:
		var b := String(SetDB.SETS[sid].get("build", ""))
		if b == "":
			b = "Other"
		if not by_build.has(b):
			by_build[b] = []
			order.append(b)
		by_build[b].append(sid)
	for build_name in order:
		_note(String(build_name).to_upper() + " SETS", UITheme.ACCENT)
		var g := _grid()
		for sid in by_build[build_name]:
			wb._set_block(_card(g), sid)


func _bench() -> void:
	var g := _grid()
	wb.bench_upgrades(_card(g))
	wb.bench_library(_card(g))
