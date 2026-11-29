class_name PrestigePanels
extends Control
## v0.9.21: the prestige's two screens on the Esc menu (and the Emporium from the Smokehouse's top bar):
## NEW TRUCK, a sheet that lists exactly what goes and what stays, with counts, and the Harry Berries it
## pays, confirmed by typing SELL; and the NEEDLESS COMPLEXITY EMPORIUM, two trees of buffs with levels,
## rising costs and hard caps, a few one-offs, and the free respec once a Spicy Level.

signal closed

var mode := "truck"                  # "truck" or "shop"
var _panel: PanelContainer
var _kit: PanelKit
var _scroll: ScrollContainer
var _title: Label
var _confirm: LineEdit


func _ready() -> void:
	name = "Prestige"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UITheme.get_theme()
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	_panel = PanelContainer.new()
	_panel.position = Vector2(150, 18)
	_panel.size = Vector2(980, 684)
	Fit.overlay.call_deferred(_panel)            # v0.9.56
	add_child(_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_panel.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	_title = UITheme.label("", UITheme.SIZE_BIG, UITheme.ACCENT)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	var back := UITheme.button("BACK  [ESC]")
	back.name = "Close"
	back.custom_minimum_size = Vector2(150, 38)
	back.pressed.connect(close)
	head.add_child(back)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_scroll)
	_kit = PanelKit.new()
	_kit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kit.add_theme_constant_override("separation", 5)
	_scroll.add_child(_kit)
	GameState.changed.connect(_on_gs_changed)     # v0.9.94: it rebuilt at once on anything, with SELL half typed


func _on_gs_changed() -> void:
	if visible:
		_kit.request_change(_rebuild)


func open(which: String) -> void:
	mode = which
	visible = true
	_rebuild()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _rebuild() -> void:
	for c in _kit.get_children():
		_kit.remove_child(c)
		c.queue_free()
	if mode == "truck":
		_truck()
	else:
		_shop()


# ----------------------------------------------------------------------- NEW TRUCK
func _truck() -> void:
	var G := GameState
	_title.text = "NEW TRUCK"
	var pay: Dictionary = G.berries_now()
	var sheet: Dictionary = G.new_truck_sheet()
	_kit.note("SELL THE TRUCK AND START THE SMOKEHOUSE OVER. WHAT YOU'VE LEARNED COMES ALONG; WHAT YOU'VE HOARDED DOESN'T. IT PAYS HARRY BERRIES FOR HOW DEEP THIS TRUCK WENT, TO SPEND IN THE NEEDLESS COMPLEXITY EMPORIUM ON BUFFS THAT LAST FOR EVER. EACH NEW TRUCK IS A SPICY LEVEL.", UITheme.TEXT)
	_kit.sep()
	_kit.header("What it pays", UITheme.CASH, "icon_cat", "Harry Berries")
	var bd := (String(WorldDB.DESTINATIONS.get(pay["best_dest"], {}).get("name", "none")) if String(pay["best_dest"]) != "" else "none")
	if bool(pay.get("early", false)):           # v0.9.29: the first truck's smaller purse
		_kit.stat("Best map", "%d: %s, 1 per 2 levels past %d" % [int(pay["best"]), bd, PrestigeDB.FIRST_BERRIES_FROM], UITheme.CASH)
		_kit.stat("Other maps", "0: the first truck's early purse counts the best map only", UITheme.TEXT_DIM)
		_kit.note("YOUR FIRST NEW TRUCK IS OFFERED EARLY, FROM BEST THREAT %d, WITH A SMALLER PURSE. FROM BEST THREAT %d IT PAYS THE FULL PRICE: 1 A LEVEL PAST %d AT THE BEST MAP AND 1 PER 2 LEVELS PAST %d ELSEWHERE." % [PrestigeDB.FIRST_UNLOCK_THREAT, PrestigeDB.UNLOCK_THREAT, PrestigeDB.BERRIES_FROM, PrestigeDB.BERRIES_FROM], UITheme.TEXT_DIM)
	else:
		_kit.stat("Best map", "%d: %s, 1 a level past %d" % [int(pay["best"]), bd, PrestigeDB.BERRIES_FROM], UITheme.CASH)
		_kit.stat("Other maps", "%d: 1 per 2 levels past %d" % [int(pay["others"]), PrestigeDB.BERRIES_FROM], UITheme.CASH)
	_kit.stat("Gauntlet", "%d: this week's levels past 20" % int(pay["gauntlet"]), UITheme.CASH)
	_kit.stat("Pays now", "%d HARRY BERRIES" % int(pay["total"]), UITheme.GOOD if int(pay["total"]) > 0 else UITheme.TEXT_DIM)
	if G.spicy_level() > 0:
		_kit.stat("Spicy Level", "%d now, %d after (%d Berries in hand)" % [G.spicy_level(), G.spicy_level() + 1, G.berries()], UITheme.ACCENT)
	_kit.sep()
	_kit.header("What goes", UITheme.BAD, "icon_meat")
	for row in sheet["goes"]:
		_kit.stat(String(row[0]).capitalize(), UITheme.grouped(int(row[1])) if int(row[1]) >= 0 else "", UITheme.BAD)
	_kit.note("AND: BEST THREAT, MAP UNLOCKS, REPUTATION, THE BUILDINGS' LEVELS, THE STILLS, THE 8-BALL, THE CHEF AND THE OVERSEER (HIRED AGAIN FOR FREE), AND THE GOAL LISTS.", UITheme.TEXT_DIM)
	_kit.sep()
	_kit.header("What stays", UITheme.GOOD, "icon_crate")
	for row in sheet["stays"]:
		_kit.stat(String(row[0]).capitalize(), UITheme.grouped(int(row[1])) if int(row[1]) > 1 else "", UITheme.GOOD)
	var kept := mini(G.loadouts_kept(), G.loadouts.size())
	if kept > 0:
		var names := []
		for i in kept:
			names.append(String(G.loadouts[i]["name"]).to_upper())
		_kit.note("THE FIRST %d LOADOUTS CROSS AS CUSTOM ORDERS (THEIR LANES, SET, KEYSTONE, AFFIXES, BEHAVIORS AND FUELS; NOT THE PARTS): %s. ORDER THEM AND THE 8-BALL FARMS THEM AGAIN." % [kept, ", ".join(PackedStringArray(names))], UITheme.TEXT_DIM)
	if G.spicy_level() > 0 or G.berries() > 0:
		var ones := []
		for id in PrestigeDB.ONE_OFFS:
			if G.one_off(id) > 0:
				ones.append(String(PrestigeDB.ONE_OFFS[id]["name"]).to_upper())
		if not ones.is_empty():
			_kit.note("THE EMPORIUM'S ONE-OFFS: " + ", ".join(PackedStringArray(ones)) + ".", UITheme.GOOD)
	_kit.sep()
	if not G.can_new_truck():
		_kit.note("A NEW TRUCK IS OFFERED FROM BEST THREAT %d (YOURS: %d)%s." % [G.new_truck_threat(), int(G.stats.get("best_threat", 0)), " AND NOT DURING A RUN" if G.in_run else ""], UITheme.HOT)
		return
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_kit.add_child(row)
	_confirm = UITheme.line_edit("TYPE SELL TO CONFIRM", "", 8)
	_confirm.name = "ConfirmSell"
	_confirm.custom_minimum_size = Vector2(300, 40)
	row.add_child(_confirm)
	var b := UITheme.button("SELL THE TRUCK", "icon_wagon")
	b.name = "SellTruck"
	b.custom_minimum_size = Vector2(260, 40)
	b.tooltip_text = "Starts the Smokehouse over with what stays, and pays the Berries above. There's no undo (the slot's backup is the save before this one)."
	b.pressed.connect(_sell)
	row.add_child(b)
	_confirm.text_submitted.connect(func(_t): _sell())


func _sell() -> void:
	if _confirm == null or _confirm.text.strip_edges().to_upper() != "SELL":
		GameState.notify.emit("Type SELL in the box to sell the truck.", UITheme.HOT)
		return
	if GameState.new_truck():
		Sfx.play("buy", -4.0)
		mode = "shop"
		_rebuild()


# ----------------------------------------------------------------------- THE EMPORIUM
func _shop() -> void:
	var G := GameState
	_title.text = "NEEDLESS COMPLEXITY EMPORIUM"
	if G.legacy.is_empty():
		_kit.note("THE EMPORIUM OPENS WITH YOUR FIRST HARRY BERRIES: A NEW TRUCK (ESC > NEW TRUCK, FROM BEST THREAT %d; A SMALLER PURSE BELOW %d), OR THE FIRST BUILD YOU FINISH (%d BERRIES, ONCE A BUILD). IT SELLS LASTING BUFFS FOR THE FLAMETHROWER AND THE ECONOMY, FOR HARRY BERRIES." % [PrestigeDB.FIRST_UNLOCK_THREAT, PrestigeDB.UNLOCK_THREAT, Balance.FINISH_BERRIES], UITheme.TEXT)
		_lines_preview()
		return
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	_kit.add_child(head)
	var hb := UITheme.label("%d HARRY BERRIES  ·  SPICY LEVEL %d  ·  %d SPENT" % [G.berries(), G.spicy_level(), int(G.legacy.get("spent", 0))], UITheme.SIZE_NORMAL, UITheme.CASH)
	hb.name = "BerriesLine"
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hb)
	if bool(G.legacy.get("respec", false)):
		var rb := UITheme.button("RESPEC (FREE, ONCE A SPICY LEVEL)")
		rb.name = "Respec"
		rb.custom_minimum_size = Vector2(0, 36)
		rb.tooltip_text = "Every line back to 0 and the Berries back in hand. The one-offs stay. Once a Spicy Level."
		rb.pressed.connect(func():
			if G.respec_shop():
				Sfx.play("ui_click", -6.0))
		head.add_child(rb)
	_kit.note("EVERY LINE IS A MULTIPLIER ON TOP OF YOUR PARTS, SETS, KEYSTONES AND FEASTS, INSIDE THE SAME HARD CAPS THEY HAVE (THE FLAMETHROWER SHEET SAYS CAPPED WHERE A STAT SITS ON ONE). A LEVEL COSTS MORE EACH TIME (x1.5). THE WHOLE EMPORIUM IS %d BERRIES." % PrestigeDB.shop_total(), UITheme.TEXT_DIM)
	for tree in [["gun", "The flamethrower", "icon_flame"], ["eco", "The economy", "icon_meat"]]:
		_kit.sep()
		_kit.header(String(tree[1]), UITheme.ACCENT, String(tree[2]))
		for id in PrestigeDB.ids(String(tree[0])):
			_line(id)
	_kit.sep()
	_kit.header("One-offs", UITheme.GOOD, "icon_crate", "applied when a new truck starts")
	for id in PrestigeDB.ONE_OFFS:
		var d: Dictionary = PrestigeDB.ONE_OFFS[id]
		var have := G.one_off(id)
		var times := int(d.get("times", 1))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_kit.add_child(row)
		var l := UITheme.label("%s%s" % [String(d["name"]).to_upper(), (" (%d / %d)" % [have, times]) if times > 1 else (" ✓" if have > 0 else "")], UITheme.SIZE_SMALL, UITheme.GOOD if have > 0 else UITheme.TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.tooltip_text = String(d["desc"])
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(l)
		var b := UITheme.button(("BOUGHT" if have >= times else "%d BERRIES" % int(d["cost"])))
		b.name = "One_" + id
		b.custom_minimum_size = Vector2(170, 32)
		b.disabled = have >= times or G.berries() < int(d["cost"])
		b.tooltip_text = String(d["desc"])
		b.pressed.connect(func():
			if G.buy_shop(id):
				Sfx.play("buy", -6.0))
		row.add_child(b)


func _line(id: String) -> void:
	var G := GameState
	var d: Dictionary = PrestigeDB.LINES[id]
	var lvl := G.shop_level(id)
	var top := int(d["levels"])
	var row := HBoxContainer.new()
	row.name = "Line_" + id
	row.add_theme_constant_override("separation", 8)
	_kit.add_child(row)
	var nm := UITheme.label(String(d["name"]).to_upper(), UITheme.SIZE_SMALL, UITheme.TEXT)
	nm.custom_minimum_size = Vector2(170, 0)
	nm.tooltip_text = String(d["desc"])
	nm.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(nm)
	var pips := HBoxContainer.new()
	pips.add_theme_constant_override("separation", 2)
	for i in top:
		var p := ColorRect.new()
		p.custom_minimum_size = Vector2(12, 12)
		p.color = UITheme.CASH if i < lvl else Color(0.224, 0.275, 0.31)
		pips.add_child(p)
	row.add_child(pips)
	var now := UITheme.label(PrestigeDB.bonus_text(id, lvl) if lvl > 0 else "NONE YET", UITheme.SIZE_SMALL, UITheme.GOOD if lvl > 0 else UITheme.TEXT_DIM)
	now.custom_minimum_size = Vector2(190, 0)
	now.tooltip_text = "At the top: " + PrestigeDB.bonus_text(id, top)
	now.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(now)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	var cost := PrestigeDB.cost(id, lvl) if lvl < top else 0
	var b := UITheme.button(("TOPPED OUT" if lvl >= top else "%d BERR%s → %s" % [cost, "Y" if cost == 1 else "IES", PrestigeDB.bonus_text(id, lvl + 1)]))
	b.name = "Buy_" + id
	b.custom_minimum_size = Vector2(300, 32)
	b.disabled = lvl >= top or G.berries() < cost
	b.tooltip_text = "%s Level %d of %d. The whole line: %d Berries." % [String(d["desc"]), lvl, top, PrestigeDB.line_total(id)]
	b.pressed.connect(func():
		if G.buy_shop(id):
			Sfx.play("buy", -6.0))
	row.add_child(b)


## Before the first new truck: the lines, read-only, so the shop is something to aim at.
func _lines_preview() -> void:
	for tree in [["gun", "The flamethrower"], ["eco", "The economy"]]:
		_kit.sep()
		_kit.header(String(tree[1]), UITheme.TEXT_DIM)
		for id in PrestigeDB.ids(String(tree[0])):
			var d: Dictionary = PrestigeDB.LINES[id]
			_kit.stat(String(d["name"]), "up to %s (%d levels, %d Berries)" % [PrestigeDB.bonus_text(id, int(d["levels"])), int(d["levels"]), PrestigeDB.line_total(id)], UITheme.TEXT_DIM)
	_kit.sep()
	_kit.header("One-offs", UITheme.TEXT_DIM)
	for id in PrestigeDB.ONE_OFFS:
		_kit.stat(String(PrestigeDB.ONE_OFFS[id]["name"]), "%d Berries" % int(PrestigeDB.ONE_OFFS[id]["cost"]), UITheme.TEXT_DIM)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("pause") and (_confirm == null or not _confirm.has_focus()):
		close()
		get_viewport().set_input_as_handled()
