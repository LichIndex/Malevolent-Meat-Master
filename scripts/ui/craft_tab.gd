class_name CraftTab
extends Control
## v0.7.7: the CRAFT tab (the Workbench's crafting pages, which used to share a narrow column
## of the Production tab). Left: the page (PARTS, SET BLUEPRINTS, EXOTICS, BENCH), and
## for PARTS the slot and tier, for EXOTICS (v0.7.8) the fuel and slot. Right: the page laid out
## in two columns of cards. The actions and texts are WorkbenchPanel's (exotics: GameState's).

const PAGES := ["PARTS", "SETS", "EXOTICS", "BENCH"]
const PAGE_NAMES := {"PARTS": "PARTS", "SETS": "SET BLUEPRINTS", "EXOTICS": "EXOTICS", "BENCH": "BENCH"}
const CARD_W := 356.0

var wb := WorkbenchPanel.new()
var page := "PARTS"
var exo_fuel := "fuel_lard"          # v0.7.8: the EXOTICS page's fuel
var exo_slot := ""                   # "" = every slot
var exo_lane := {}                   # v0.9.9: exotic id -> the lane chosen for its next craft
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
	_kit.watch = self                  # v0.8.3: rebuild only while this tab is open
	GameState.changed.connect(func(): _kit.request_change(_rebuild))
	GameState.wallet_changed.connect(func(): _kit.request_soft(_rebuild, 3.0))    # v0.8.3: prices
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
		"EXOTICS":
			_exotics()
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
	if page == "EXOTICS":
		_exotic_left()
		return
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
	for t in range(1, TierTable.TOP + 1):
		var tb := UITheme.button("T%d" % t)
		tb.name = "tier_%d" % t
		tb.toggle_mode = true
		tb.set_pressed_no_signal(t == wb.craft_tier)
		tb.disabled = t > top
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 34)
		tb.tooltip_text = ("Tier %d" % t if t < 5 else "Tier 5: crafted only, never found") if t <= top else "Tier %d unlocks at best threat %d%s" % [t, int(Balance.TIER_UNLOCK[t]), " (crafted only)" if t == 5 else ""]
		tb.pressed.connect(_pick_tier.bind(t))
		tiers.add_child(tb)
	if top < TierTable.TOP:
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
	sb.bg_color = Color(0.078, 0.106, 0.125, 0.82)
	sb.border_color = Color(0.294, 0.365, 0.404)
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
	_note("A BLUEPRINT COSTS %d FAVOR WITH THE SET'S FACTION (v0.9.26: IT WAS SHARDS) AND LETS YOU CRAFT THAT PIECE FOREVER, ON ITS OWN LANE, AT YOUR BEST TIER (T%d). BREAKING A SET PIECE DOWN PAYS ITS FACTION'S FAVOR." % [
		Balance.SET_BLUEPRINT_COST, GameState.max_craft_tier()], UITheme.TEXT)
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


# ----------------------------------------------------------------------- v0.7.8: exotics
func _exotic_left() -> void:
	_left.sep()
	_left.note("FUEL", UITheme.ACCENT)
	for fid in FuelDB.ORDER:
		if not ExoticDB.FACTION_OF.has(fid):
			continue
		var b := UITheme.button(String(FuelDB.FUELS[fid]["name"]).to_upper())
		b.name = "fuel_" + fid
		b.toggle_mode = true
		b.set_pressed_no_signal(fid == exo_fuel)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 32)
		b.add_theme_font_size_override("font_size", 15)
		b.add_theme_color_override("font_color", FuelDB.color_of(fid))
		b.clip_text = true
		b.pressed.connect(_pick_exo_fuel.bind(fid))
		_left.add_child(b)
	_left.note("SLOT", UITheme.ACCENT)
	var opt := OptionButton.new()
	opt.name = "ExoSlot"
	opt.focus_mode = Control.FOCUS_NONE
	opt.add_theme_font_size_override("font_size", 15)
	opt.custom_minimum_size = Vector2(0, 32)
	opt.add_item("EVERY SLOT")
	var ids := [""]
	for slot in ExoticDB.SLOTS:
		opt.add_item(String(ItemDB.SLOT_NAMES[slot]).to_upper())
		ids.append(slot)
	opt.select(maxi(0, ids.find(exo_slot)))
	opt.item_selected.connect(func(i):
		exo_slot = ids[i]
		_scroll.scroll_vertical = 0
		_rebuild())
	_left.add_child(opt)


func _pick_exo_fuel(fid: String) -> void:
	exo_fuel = fid
	Sfx.play("ui_click", -10.0)
	_scroll.scroll_vertical = 0
	_rebuild()


func _exotics() -> void:
	var G := GameState
	var fac: String = ExoticDB.FACTION_OF[exo_fuel]
	var mat := ExoticDB.material_of(exo_fuel)
	var md: Dictionary = ExoticDB.MATERIALS[mat]
	_note("EXOTIC %s PARTS (ONE FOR EACH SLOT) RESHAPE %s WHEREVER IT'S LOADED. THE %s SELL THEIR BLUEPRINTS FOR FAVOR (EARNED WITH REPUTATION; SPENDING IT KEEPS YOUR LEVEL) FROM LEVEL %d. CHOOSE THE LANE EACH ONE IS BUILT ON WHEN YOU CRAFT IT." % [
		String(FuelDB.FUELS[exo_fuel]["name"]).to_upper(), String(FuelDB.FUELS[exo_fuel]["name"]).to_upper(), String(WorldDB.FACTIONS[fac]["name"]).to_upper(),
		int(ExoticDB.RANK_LEVEL[3])], UITheme.TEXT)
	_note("%s: LEVEL %d, %s FAVOR.  %s: %d (DROPS AT %s FROM THREAT %d)." % [String(WorldDB.FACTIONS[fac]["name"]).to_upper(), Market.rep_level(fac),
		UITheme.grouped(int(G.favor.get(fac, 0.0))), String(md["name"]).to_upper(), int(G.exo_mats.get(mat, 0)),
		String(WorldDB.DESTINATIONS[md["dest"]]["name"]).to_upper(), ExoticDB.DROP_FROM], Color(ItemDB.EXOTIC_COLOR))
	var g := _grid()
	for id in ExoticDB.for_fuel(exo_fuel):
		var ex := ExoticDB.get_exotic(id)
		if exo_slot != "" and ex["slot"] != exo_slot:
			continue
		_exotic_card(_card(g), id)


func _exotic_card(k: PanelKit, id: String) -> void:
	var G := GameState
	var ex := ExoticDB.get_exotic(id)
	var r := int(ex["rank"])
	k.name = "exo_" + id
	var lane: String = exo_lane.get(id, ex["lane"])
	k.header(ex["name"], Color(ItemDB.EXOTIC_COLOR), ItemDB.SLOT_ICONS[ex["slot"]], "exotic · %s" % ItemDB.SLOT_NAMES[ex["slot"]])
	k.text("[color=#ffd27a]%s[/color]" % String(ex["bonus"]["text"]).to_upper())
	var owned := G.stash.filter(func(it): return G.item_exotic(it) == id).size()
	if G.exotic_blueprints.has(id):
		var row := HBoxContainer.new()                 # v0.9.9: the lane it's built on, chosen here
		row.name = "ExoLanes"
		row.add_theme_constant_override("separation", 4)
		k.add_child(row)
		for l in ItemDB.lanes_for_slot(ex["slot"]):
			var lb := k.list_button(String(ItemDB.ARCHETYPES[l].get("name", l)).to_upper(), "", UITheme.TEXT, _pick_exo_lane.bind(id, l), l == lane, row)
			lb.name = "Lane_" + l
			lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lb.alignment = HORIZONTAL_ALIGNMENT_CENTER
		var b := k.action("CRAFT", G.exotic_cost(id), _craft_exotic.bind(id), G.can_afford(G.exotic_cost(id)), ItemDB.SLOT_ICONS[ex["slot"]])
		b.name = "CraftExotic"
		if owned > 0:
			k.note("YOU HAVE %d." % owned, UITheme.GOOD)
	elif not G.exotic_open(id):
		var rv := WorldDB.rival_of(String(ex["faction"]))
		k.note("BLUEPRINT: NEEDS %s REPUTATION LEVEL %d%s." % [String(WorldDB.FACTIONS[ex["faction"]]["name"]).to_upper(), int(ExoticDB.RANK_LEVEL[r]),
			("" if rv == "" else ", OR THE %s AT LEVEL %d (X%d FAVOR)" % [String(WorldDB.FACTIONS[rv]["name"]).to_upper(), Balance.RIVAL_EXOTIC_LEVEL, int(Balance.RIVAL_EXOTIC_MULT)])], UITheme.BAD)
	else:
		var seller := G.exotic_seller(id)       # v0.9.28: its rival at level 4 sells it too, at double favor
		var b := k.action("BLUEPRINT", {"favor": G.exotic_favor_cost(id), "favor_fac": seller}, _buy_exotic.bind(id), G.can_buy_exotic_blueprint(id), "icon_shards")
		b.name = "BuyExotic"
		b.tooltip_text = "%d %s favor (you have %d)%s" % [G.exotic_favor_cost(id), WorldDB.FACTIONS[seller]["name"], int(G.favor.get(seller, 0.0)), "" if seller == String(ex["faction"]) else "  ·  its rival's price (x%d)" % int(Balance.RIVAL_EXOTIC_MULT)]


func _buy_exotic(id: String) -> void:
	if GameState.buy_exotic_blueprint(id):
		Sfx.play("buy", -6.0)
		GameState.notify.emit("Exotic blueprint: " + String(ExoticDB.get_exotic(id)["name"]), Color(ItemDB.EXOTIC_COLOR))


func _pick_exo_lane(id: String, lane: String) -> void:
	exo_lane[id] = lane
	_rebuild()


func _craft_exotic(id: String) -> void:
	var it := GameState.craft_exotic(id, String(exo_lane.get(id, "")))
	if it.is_empty():
		return
	Sfx.play("craft", -2.0)
	GameState.notify.emit("Crafted: " + GameState.item_name(it), Color(ItemDB.EXOTIC_COLOR))


func _bench() -> void:
	var g := _grid()
	wb.bench_upgrades(_card(g))
	wb.bench_blueprints(_card(g))
