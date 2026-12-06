class_name CraftTab
extends Control
## v0.7.7: the CRAFT tab (the Workbench's crafting pages, which used to share a narrow column
## of the Production tab). Left: the page (PARTS, SET BLUEPRINTS, EXOTICS, BENCH), and
## for PARTS the slot and tier, for EXOTICS (v0.7.8) the fuel and slot. Right: the page laid out
## in two columns of cards. The actions and texts are WorkbenchPanel's (exotics: GameState's).

const PAGES := ["PARTS", "SETS", "KEYSTONES", "EXOTICS", "ARMOR", "MATERIALS", "BENCH"]
const PAGE_NAMES := {"PARTS": "PARTS", "SETS": "SET BLUEPRINTS", "KEYSTONES": "KEYSTONES", "EXOTICS": "EXOTICS", "ARMOR": "TRUCK & ARMOR", "MATERIALS": "MATERIALS", "BENCH": "BENCH"}
const CARD_W := 356.0

var wb := WorkbenchPanel.new()
var page := "PARTS"
var exo_fuel := "fuel_lard"          # v0.7.8: the EXOTICS page's fuel
var exo_slot := ""                   # "" = every slot
var exo_lane := {}                   # v0.9.9: exotic id -> the lane chosen for its next craft
var mat_lacking := false             # v0.9.89: the MATERIALS page shows only what the builds on the list still lack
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
	GameState.changed.connect(_on_gs_changed)
	GameState.wallet_changed.connect(_on_wallet_changed)    # v0.8.3: prices
	_rebuild()


func _on_gs_changed() -> void:
	_kit.request_change(_rebuild)


func _on_wallet_changed() -> void:
	_kit.request_soft(_rebuild, 3.0)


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
		"KEYSTONES":
			_keystones()
		"ARMOR":
			_armor_page()
		"MATERIALS":
			_materials()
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
	if page == "MATERIALS":
		_left.sep()
		var lb := UITheme.button("ONLY WHAT MY BUILDS LACK")
		lb.name = "MatLacking"
		lb.toggle_mode = true
		lb.set_pressed_no_signal(mat_lacking)
		lb.custom_minimum_size = Vector2(0, 36)
		lb.add_theme_font_size_override("font_size", 14)
		lb.clip_text = true
		lb.tooltip_text = "Only the materials a build on the 8-Ball's list still lacks (MY BUILD and the builds below it)."
		lb.pressed.connect(func():
			mat_lacking = not mat_lacking
			Sfx.play("ui_click", -10.0)
			_scroll.scroll_vertical = 0
			_rebuild())
		_left.add_child(lb)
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
		tb.tooltip_text = ("Tier %d" % t) if t <= top else "Tier %d unlocks at best threat %d" % [t, int(Balance.TIER_UNLOCK[t])]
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
	_note("%s · T%d. EVERY LANE IS KNOWN FROM THE START. T1 AND T2 TAKE THE COMMON MATERIALS; FROM T3 A PART ALSO ASKS FOR ITS SLOT'S MUTANT MATERIAL. QUALITY ROLLS BY YOUR BENCH LEVEL." % [
		String(ItemDB.SLOT_NAMES[wb.craft_slot]).to_upper(), wb.craft_tier], UITheme.ACCENT)
	var g := _grid()
	for lane in ItemDB.lanes_for_slot(wb.craft_slot):
		wb.lane_card(_card(g), lane)
	for base in wb.starters_for(wb.craft_slot):
		wb.starter_card(_card(g), base)


func _sets() -> void:
	_note("A BLUEPRINT COSTS %d FAVOR WITH THE SET'S FACTION AND LETS YOU BUILD THAT PIECE FOREVER: AT T1, FROM ITS HOME'S ELITE MATERIAL, THEN A TIER AT A TIME (REFINE > BUILD THE NEXT TIER). BREAKING A SET PIECE DOWN PAYS ITS FACTION'S FAVOR." % Balance.SET_BLUEPRINT_COST, UITheme.TEXT)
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


# ----------------------------------------------------------------------- v0.9.89: keystones (Next Steps Survey B4)
## Every keystone: what it does, its recipe with what the truck holds toward it, and BUILD.
func _keystones() -> void:
	var G := GameState
	_note("A KEYSTONE IS BUILT, NOT FOUND: BOSS TROPHIES AND ELITE MATERIALS OF ITS THEME (ANY MIX OF THAT THEME'S PLACES), ITS SLOT'S MUTANT MATERIAL AND BLACK ICHOR. IT TAKES ITS SLOT IN PLACE OF A LANE PART AND ROLLS QUALITY AND AFFIXES AS A CRAFTED PART DOES. THE 8-BALL BUILDS THE ONE ITS BUILD ASKS FOR BY ITSELF.", UITheme.TEXT)
	var mine := BuildAds.key_id(G.my_build()) if not G.my_build().is_empty() else ""
	var ids := ItemDB.KEYSTONES.keys().filter(func(k): return float(ItemDB.KEYSTONES[k].get("weight", 1.0)) > 0.0)
	ids.sort_custom(func(a, b):
		if (String(a) == mine) != (String(b) == mine):       # (the one MY BUILD asks for first)
			return String(a) == mine
		var sa := ItemDB.SLOTS.find(String(ItemDB.KEYSTONES[a]["slot"]))
		var sb2 := ItemDB.SLOTS.find(String(ItemDB.KEYSTONES[b]["slot"]))
		return sa < sb2 if sa != sb2 else String(a) < String(b))
	var g := _grid()
	for kid in ids:
		_keystone_card(_card(g), String(kid), String(kid) == mine)


func _keystone_card(k: PanelKit, kid: String, mine: bool) -> void:
	var G := GameState
	var kd: Dictionary = ItemDB.KEYSTONES[kid]
	var slot := String(kd["slot"])
	var th := String(RecipeDB.KEY_THEME.get(kid, "balanced"))
	var cost := G.keystone_cost(kid)
	k.name = "key_" + kid
	k.header(String(kd["name"]), UITheme.ACCENT, ItemDB.SLOT_ICONS[slot], "keystone · %s · %s" % [ItemDB.SLOT_NAMES[slot], WorldDB.THEMES[th]["name"]])
	k.text("[color=#ffd27a]%s[/color]" % String(kd.get("rule", "")).to_upper())
	if String(kd.get("cost_text", "")) != "":
		k.note(String(kd["cost_text"]).to_upper())
	recipe_rows(k, cost)
	var owned := G.stash.filter(func(it): return str(ItemDB.part_def(str(it.get("base", ""))).get("keystone", "")) == kid).size()
	if mine:
		var ml := k.note("MY BUILD ASKS FOR THIS ONE%s." % (": YOU HAVE IT" if owned > 0 else ""), UITheme.GOOD)
		ml.name = "Mine"
	elif owned > 0:
		k.note("YOU HAVE %d." % owned, UITheme.GOOD)
	var b := k.action("BUILD", {}, _build_key.bind(kid), G.can_craft_keystone(kid), ItemDB.SLOT_ICONS[slot])
	b.name = "BuildKey"
	b.tooltip_text = wb._needs_tip(cost)


## A recipe's named materials, a row each: what it asks, and what the truck holds (green when that is enough).
## The row's tooltip says where the material comes from.
func recipe_rows(k: PanelKit, cost: Dictionary) -> void:
	for id in cost:
		if not (RecipeDB.has(id) or RecipeDB.is_pool(id)) or int(cost[id]) <= 0:
			continue
		var need := int(cost[id])
		var have := GameState.named_count(id)
		var row := HBoxContainer.new()
		row.name = "Need_" + String(id).replace("@", "_")
		row.tooltip_text = "%s: %s" % [RecipeDB.mat_name(id), RecipeDB.source(id)]
		k.add_child(row)
		var nl := UITheme.label("%d %s" % [need, RecipeDB.mat_name(id).to_upper()], 16, RecipeDB.color(id))
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.clip_text = true
		nl.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(nl)
		var hl := UITheme.label("HOLD %s" % UITheme.compact(have), 16, UITheme.GOOD if have >= need else UITheme.HOT)
		hl.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(hl)


func _build_key(kid: String) -> void:
	var it := GameState.craft_keystone(kid)
	if it.is_empty():
		GameState.blocked("The recipe isn't in yet")
		return
	Sfx.play("craft", -2.0)
	GameState.notify.emit("Built: " + GameState.item_name(it), UITheme.ACCENT)


# ----------------------------------------------------------------------- v0.9.89: materials (Next Steps Survey B5)
## Every material a recipe asks for: how many the truck holds, where it drops, and which builds on the 8-Ball's
## list ask for it (MY BUILD first).
func _armor_page() -> void:
	var G := GameState
	_note("TRUCK ROOF ARMOR & BAY UPGRADES. EVERY ARMOR AND BAY UPGRADE APPLIES 1:1 TO YOUR OWN RUNS AND ALL %d OFF-SCREEN CREW CAT RUNS." % Balance.CREW_MAX, UITheme.ACCENT)
	var g := _grid()
	var ak := _card(g)
	ak.header("Roof Armor Suits", UITheme.SHIELD, "icon_armor", "worn: %s" % ItemDB.ARMORS[G.armor_id]["name"])
	for id in ItemDB.ARMORS:
		var a: Dictionary = ItemDB.ARMORS[id]
		var owned := G.owned_armors.has(id)
		var label := "%s (%d HP @ %.2f/S)" % [String(a["name"]).to_upper(), int(a["pool"]), float(a["regen"])]
		if id == G.armor_id:
			ak.note("WORN: " + label, UITheme.GOOD)
		elif owned:
			ak.action("WEAR " + label, {}, func(): G.buy_or_select_armor(id))
		else:
			ak.action("BUY " + label, {"cash": int(a["cost"])}, func():
				if G.buy_or_select_armor(id):
					Sfx.play("buy", -4.0))
	var bk := _card(g)
	bk.header("Truck & Armor Bay", UITheme.ACCENT, "icon_wagon", "permanent roof & winch upgrades")
	bk.upgrade_row("plating")
	bk.upgrade_row("vitality")
	bk.upgrade_row("winch")


func _materials() -> void:
	var G := GameState
	var demand := G.material_demand()
	var bframe := PanelContainer.new()
	bframe.name = "BrokerBar"
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.078, 0.106, 0.125, 0.86)
	bsb.border_color = UITheme.CASH
	bsb.set_border_width_all(1)
	bsb.content_margin_left = 8
	bsb.content_margin_right = 8
	bsb.content_margin_top = 6
	bsb.content_margin_bottom = 6
	bframe.add_theme_stylebox_override("panel", bsb)
	_body.add_child(bframe)
	var bkit := PanelKit.new()
	bframe.add_child(bkit)
	bkit.header("Salvage Broker", UITheme.CASH, "icon_sprinkles", "%s per unit · Shed cap %s" % [UITheme.money(Balance.BROKER_PRICE), UITheme.grouped(G.mat_cap())])
	var brow := GridContainer.new()
	brow.columns = 3
	brow.add_theme_constant_override("h_separation", 6)
	brow.add_theme_constant_override("v_separation", 4)
	bkit.add_child(brow)
	for q in [200, 1000]:
		for m in WorldDB.MAT_ORDER:
			var mname := String(WorldDB.MATERIALS[m]["name"]).to_upper()
			var bb := UITheme.button("+%d %s (%s)" % [q, mname.split(" ")[0], UITheme.money(G.broker_price(q))])
			bb.name = "BuyBroker_%s_%d" % [m, q]
			bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bb.custom_minimum_size = Vector2(0, 32)
			bb.clip_text = true
			bb.add_theme_font_size_override("font_size", 13)
			bb.disabled = not G.can_buy_broker(m, q)
			bb.pressed.connect(func():
				if G.buy_broker_mat(m, q) > 0:
					Sfx.play("buy", -6.0))
			brow.add_child(bb)
	var deep := []
	for row in RecipeDB.DEPTH:
		deep.append("X%d FROM THREAT %d" % [int(row[1]), int(row[0])])
	_note("WHAT THE TRUCK HOLDS, WHERE EACH THING DROPS, AND WHICH BUILDS ON THE 8-BALL'S LIST ASK FOR IT. A DEEPER RUN BRINGS MORE OF A DROP (%s), NEVER A BETTER ONE. THERE IS NO CAP ON THESE." % ", ".join(PackedStringArray(deep)), UITheme.TEXT)
	if G.eightball.is_empty():
		_note("WITH THE MAGIC 8-BALL HIRED, THE BUILDS ON ITS LIST ARE COUNTED HERE.")
	elif demand.is_empty():
		_note("NO BUILD ON THE 8-BALL'S LIST ASKS FOR A MATERIAL NOW (ORDER ONE IN THE SHOWROOM).")
	var mutants := []
	var place := []
	var trophy := []
	for t in RecipeDB.MUTANT_ORDER:
		mutants.append(RecipeDB.mutant_id(t))
	for d in WorldDB.DEST_ORDER:
		place.append(RecipeDB.place_id(d))
		trophy.append(RecipeDB.trophy_id(d))
	_mat_section("MUTANT MATERIALS", "FROM THEIR KIND OF MUTANT, ANYWHERE", mutants, demand, [])
	_mat_section("PLACE MATERIALS", "FROM A PLACE'S ELITES", place, demand, _pools("plc@"))
	_mat_section("BOSS TROPHIES", "ONE FROM EVERY BOSS KILLED", trophy, demand, _pools("tro@"))
	_mat_section("BLACK ICHOR", "SETS A GREATER ROLL; A KEYSTONE ASKS FOR ONE", [RecipeDB.RARE], demand, [])
	_mat_section("EXOTIC MATERIALS", "FOR EXOTIC PARTS", ExoticDB.MAT_ORDER, demand, [])


func _pools(prefix: String) -> Array:
	var out := []
	for th in WorldDB.THEMES:
		out.append(prefix + String(th))
	return out


func _mat_have(id: String) -> int:
	return int(GameState.exo_mats.get(id, 0)) if ExoticDB.MATERIALS.has(id) else GameState.named_count(id)


func _mat_color(id: String) -> Color:
	return Color(ItemDB.EXOTIC_COLOR) if ExoticDB.MATERIALS.has(id) else RecipeDB.color(id)


func _mat_source(id: String) -> String:
	if ExoticDB.MATERIALS.has(id):
		var md: Dictionary = ExoticDB.MATERIALS[id]
		return "%s, from threat %d" % [String(WorldDB.DESTINATIONS[md["dest"]]["name"]), ExoticDB.DROP_FROM]
	return RecipeDB.source(id)


func _mat_section(title: String, sub: String, ids: Array, demand: Dictionary, pools: Array) -> void:
	var rows := []
	for id in ids:
		var needs: Array = demand.get(id, [])
		var in_pool := pools.any(func(p): return RecipeDB.pool_ids(p).has(id) and (demand.get(p, []) as Array).any(func(n): return int(n["short"]) > 0))
		if mat_lacking and not needs.any(func(n): return int(n["short"]) > 0) and not in_pool:
			continue
		rows.append(id)
	var pool_lines := []
	for p in pools:
		for n in demand.get(p, []):
			if mat_lacking and int(n["short"]) <= 0:
				continue
			pool_lines.append([p, n])
	if rows.is_empty() and pool_lines.is_empty():
		return
	_note("%s  ·  %s" % [title, sub], UITheme.ACCENT)
	for pl in pool_lines:
		var n: Dictionary = pl[1]
		var l := UITheme.label(_need_text(n, "ANY %s: " % RecipeDB.mat_name(String(pl[0])).to_upper()), 16, UITheme.GOOD if int(n["short"]) > 0 else UITheme.TEXT_DIM)
		l.name = "Pool_" + String(pl[0]).replace("@", "_")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body.add_child(l)
	for id in rows:
		_mat_row(String(id), demand.get(id, []))


## "MY BUILD: 21 OF 98 (THE OVEN MITTS LINE AND 1 MORE)"; another build by its name.
func _need_text(n: Dictionary, lead := "") -> String:
	var who := "MY BUILD" if bool(n["mine"]) else String(n["build"]).to_upper()
	if int(n["short"]) <= 0:
		return "%s%s: ALL %d IN" % [lead, who, int(n["need"])]
	return "%s%s: %d OF %d (%s)" % [lead, who, int(n["have"]), int(n["need"]), String(n["for"]).to_upper()]


func _mat_row(id: String, needs: Array) -> void:
	var frame := PanelContainer.new()
	frame.name = "Mat_" + id
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.078, 0.106, 0.125, 0.82)
	sb.border_color = Color(0.294, 0.365, 0.404)
	sb.set_border_width_all(1)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	frame.add_theme_stylebox_override("panel", sb)
	_body.add_child(frame)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	frame.add_child(row)
	var have := _mat_have(id)
	var nm := UITheme.label((String(ExoticDB.MATERIALS[id]["name"]) if ExoticDB.MATERIALS.has(id) else RecipeDB.mat_name(id)).to_upper(), 17, _mat_color(id))
	nm.custom_minimum_size = Vector2(220, 0)
	nm.clip_text = true
	row.add_child(nm)
	var cl := UITheme.label(UITheme.compact(have), 17, UITheme.TEXT if have > 0 else UITheme.TEXT_DIM)
	cl.name = "Count"
	cl.custom_minimum_size = Vector2(54, 0)
	cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cl.tooltip_text = "The truck holds %s" % UITheme.grouped(have)
	cl.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(cl)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(v)
	var sl := UITheme.label(_mat_source(id).to_upper(), 15, UITheme.TEXT_DIM)
	sl.name = "Source"
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(sl)
	var i := 0
	for n in needs:
		if mat_lacking and int(n["short"]) <= 0:
			continue
		var nl := UITheme.label(_need_text(n), 15, UITheme.GOOD if int(n["short"]) > 0 else UITheme.TEXT_DIM)
		nl.name = "Need_%d" % i
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(nl)
		i += 1


func _bench() -> void:
	var g := _grid()
	wb.bench_upgrades(_card(g))
	wb.bench_blueprints(_card(g))
