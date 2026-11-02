extends Control
## The Smokehouse (v0.2): a header with every currency and the ENTER button,
## three tabs (Loadout, Production, Map) and the cat counter docked on the right.

var _res_labels := {}
var _go: Button
var _tabs: TabContainer
var _toasts: VBoxContainer
var loadout_tab: LoadoutTab
var production_tab: ProductionTab
var map_tab: MapTab
var cat_panel: CatPanel


func _ready() -> void:
	theme = UITheme.get_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := TextureRect.new()
	bg.texture = Art.texture("bg_smokehouse")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.02, 0.02, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	# header
	var title := UITheme.label("THE SMOKEHOUSE", 30, UITheme.ACCENT)
	title.add_theme_constant_override("outline_size", 10)
	title.position = Vector2(14, 12)
	add_child(title)
	var res := HBoxContainer.new()
	res.position = Vector2(300, 14)
	res.add_theme_constant_override("separation", 6)
	add_child(res)
	for id in ["cash", "scrap", "bits", "chem", "sprinkles"]:
		var icon_id: String = "icon_cash" if id == "cash" else ("icon_sprinkles" if id == "sprinkles" else WorldDB.MATERIALS[id]["icon"])
		res.add_child(UITheme.icon_rect(icon_id, 26))
		var col := UITheme.CASH if id == "cash" else (Color("9cff4f") if id == "sprinkles" else Color(WorldDB.MATERIALS[id]["color"]))
		var l := UITheme.label("0", UITheme.SIZE_NORMAL, col)
		l.custom_minimum_size = Vector2(70 if id == "cash" else 46, 0)
		res.add_child(l)
		_res_labels[id] = l
	_go = UITheme.button("ENTER THE WASTES", "icon_flame")
	_go.position = Vector2(782, 6)
	_go.size = Vector2(250, 44)
	_go.pressed.connect(_on_go)
	add_child(_go)

	_tabs = TabContainer.new()
	_tabs.position = Vector2(8, 56)
	_tabs.size = Vector2(1024, 656)
	add_child(_tabs)
	loadout_tab = LoadoutTab.new()
	loadout_tab.name = "LOADOUT"
	_tabs.add_child(loadout_tab)
	production_tab = ProductionTab.new()
	production_tab.name = "PRODUCTION"
	_tabs.add_child(production_tab)
	map_tab = MapTab.new()
	map_tab.name = "MAP"
	_tabs.add_child(map_tab)

	cat_panel = CatPanel.new()
	cat_panel.position = Vector2(1040, 8)
	cat_panel.size = Vector2(232, 704)
	add_child(cat_panel)

	_toasts = VBoxContainer.new()
	_toasts.position = Vector2(20, 520)
	_toasts.custom_minimum_size = Vector2(700, 180)
	_toasts.alignment = BoxContainer.ALIGNMENT_END
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toasts)

	GameState.changed.connect(_refresh)
	GameState.ticked.connect(_refresh)
	GameState.notify.connect(toast)
	_refresh()
	_welcome()


func show_tab(i: int) -> void:
	_tabs.current_tab = i


func _refresh() -> void:
	_res_labels["cash"].text = UITheme.money(GameState.cash)
	for m in WorldDB.MAT_ORDER:
		var v := int(GameState.mats[m])
		_res_labels[m].text = str(v)
		_res_labels[m].add_theme_color_override("font_color",
			UITheme.BAD if v >= GameState.mat_cap() else Color(WorldDB.MATERIALS[m]["color"]))
	_res_labels["sprinkles"].text = str(GameState.sprinkles)
	_go.text = "FIGHT: " + String(WorldDB.DESTINATIONS[GameState.destination]["name"]).to_upper()


func toast(text: String, color: Color = UITheme.TEXT) -> void:
	var l := UITheme.label(text.to_upper(), UITheme.SIZE_SMALL, color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts.add_child(l)
	while _toasts.get_child_count() > 6:
		var old := _toasts.get_child(0)
		_toasts.remove_child(old)      # remove now: queue_free alone keeps it counted this frame
		old.queue_free()
	var tw := l.create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(l.queue_free)


func _welcome() -> void:
	var r := GameState.last_run
	if GameState.sales_today >= 1.0:
		toast("Truck sales while you were away: " + UITheme.money(GameState.sales_today), UITheme.CASH)
		GameState.sales_today = 0.0
	if r.is_empty():
		if int(GameState.stats["runs"]) == 0:
			toast("Welcome! Check PRODUCTION > Kitchen for a ready sauce, then FIGHT.", UITheme.ACCENT)
		return
	var cuts := 0
	var raw: Dictionary = r.get("raw", {})
	for k in raw:
		cuts += int(raw[k][0])
	if r.get("extracted", false):
		toast("Last run: extracted %d raw cuts. Sauce them in the Kitchen before they spoil." % cuts, UITheme.GOOD)
		if r.get("blueprint", "") != "":
			toast("Blueprint found: " + String(FuelDB.FUELS[r["blueprint"]]["still"]) + ". Build it in Production.", UITheme.ACCENT)
	else:
		toast("Last run: roasted at threat %d. Lost %d%% of the materials; the smoker load came out overcooked." % [int(r.get("threat", 0)), int(round(float(r.get("lost_share", 0.0)) * 100))], UITheme.BAD)


func _on_go() -> void:
	Sfx.play("extract_start", -8.0, 0.0)
	GameState.prepare_run()
	get_tree().change_scene_to_file("res://scenes/run.tscn")
