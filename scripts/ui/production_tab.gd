class_name ProductionTab
extends Control
## The Smokehouse production screen: a yard with still plots and devices on
## the left, the shack (workbench, kitchen, pantry, shoggoth hatch)
## on the right of the picture, and a detail panel for whatever is selected.
## Every device lives in a fixed spot so the art can be swapped later.
## v0.7.7: HIDE MAP folds the picture into a compact list of the same buildings (remembered in
## Settings) and widens the panel; the workbench's crafting and refining moved to their own tabs.

const SCALE := 3.0
const SCENE_SIZE := Vector2(618, 600)
const PANEL_X := 626.0
const PANEL_W := 372.0
const STRIP_W := 196.0               # v0.7.7: the folded map

const SHORT := {"fuel_lard": "LARD", "fuel_napalm": "NAPALM", "fuel_thermite": "THERMITE",
				"fuel_ion": "ION GEL", "fuel_hooch": "HOOCH"}

var _scene: Control
var _spots: Array = []          # {btn, icon, label, sel, row}
var _right: VBoxContainer
var _strip_scroll: ScrollContainer
var _strip: VBoxContainer
var map_open := true
var _sel := {"kind": "plot", "i": 0}
var _subtabs: GridContainer              # v0.8.2: a grid, so seven kitchen tabs wrap to two rows
var _scroll: ScrollContainer
var _panel: PanelKit
var _tickers: Array = []        # Callables refreshed every idle tick
var eye: OverseerEye                 # v0.7.12: the Overseer, floating over the yard
var _eye_row: Button
var hub: Node                        # v0.8.4: set by the hub (the Overseer's settings live on the 8-BALL tab)
var workbench := WorkbenchPanel.new()
var kitchen := KitchenPanel.new()


func _ready() -> void:
	workbench.host = self
	kitchen.host = self
	_scene = Control.new()
	_scene.size = SCENE_SIZE
	_scene.clip_contents = true
	add_child(_scene)
	Fit.fix(_scene)                      # v0.9.56: the yard's picture keeps its size; the panel beside it takes the room
	var bg := TextureRect.new()
	bg.texture = Art.texture("bg_production")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.size = SCENE_SIZE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene.add_child(bg)
	_strip_scroll = ScrollContainer.new()
	_strip_scroll.name = "MapList"
	_strip_scroll.position = Vector2.ZERO
	_strip_scroll.size = Vector2(STRIP_W, SCENE_SIZE.y)
	_strip_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_strip_scroll)
	_strip = VBoxContainer.new()
	_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_strip.add_theme_constant_override("separation", 2)
	_strip_scroll.add_child(_strip)
	var show_b := UITheme.button("SHOW MAP")
	show_b.name = "ShowMap"
	show_b.custom_minimum_size = Vector2(0, 34)
	show_b.add_theme_font_size_override("font_size", 15)
	show_b.tooltip_text = "Bring the yard and shack picture back."
	show_b.pressed.connect(set_map_open.bind(true))
	_strip.add_child(show_b)
	_eye_row = UITheme.button("THE OVERSEER")
	_eye_row.name = "OverseerRow"
	_eye_row.toggle_mode = true
	_eye_row.focus_mode = Control.FOCUS_NONE
	_eye_row.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_eye_row.custom_minimum_size = Vector2(0, 29)
	_eye_row.add_theme_font_size_override("font_size", 14)
	_eye_row.pressed.connect(_select.bind({"kind": "overseer"}))
	_strip.add_child(_eye_row)
	var broker_row := UITheme.button("SALVAGE BROKER (◆ → MATS)")
	broker_row.name = "BrokerRow"
	broker_row.alignment = HORIZONTAL_ALIGNMENT_LEFT
	broker_row.custom_minimum_size = Vector2(0, 29)
	broker_row.add_theme_font_size_override("font_size", 14)
	broker_row.pressed.connect(_select.bind({"kind": "dev", "id": "shed"}))
	_strip.add_child(broker_row)
	_build_spots()
	eye = OverseerEye.new()
	eye.name = "OverseerEye"
	eye.position = Vector2(206, 0)
	eye.tooltip_text = "The Overseer"
	eye.clicked.connect(func(): _select({"kind": "overseer"}))
	_scene.add_child(eye)
	var hide_b := UITheme.button("HIDE MAP")
	hide_b.name = "HideMap"
	hide_b.position = Vector2(6, 6)
	hide_b.size = Vector2(124, 30)
	hide_b.add_theme_font_size_override("font_size", 14)
	hide_b.tooltip_text = "Fold the picture into a short list of the buildings and widen the panel."
	hide_b.pressed.connect(set_map_open.bind(false))
	_scene.add_child(hide_b)

	var right := VBoxContainer.new()
	right.position = Vector2(PANEL_X, 0)
	right.size = Vector2(PANEL_W, SCENE_SIZE.y)
	right.add_theme_constant_override("separation", 6)
	add_child(right)
	_right = right
	_subtabs = GridContainer.new()
	_subtabs.add_theme_constant_override("h_separation", 3)
	_subtabs.add_theme_constant_override("v_separation", 3)
	right.add_child(_subtabs)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(_scroll)
	_panel = PanelKit.new()
	_scroll.add_child(_panel)

	GameState.changed.connect(_on_gs_changed)
	GameState.kitchen_changed.connect(_on_kitchen_changed)    # v0.8.3
	GameState.wallet_changed.connect(_on_wallet_changed)
	GameState.ticked.connect(_tick)
	set_map_open(Settings.production_map, false)
	_rebuild()


func _on_gs_changed() -> void:
	_panel.request_change(_rebuild)


func _on_kitchen_changed() -> void:
	_panel.request_soft(_rebuild, 1.0)


func _on_wallet_changed() -> void:
	_panel.request_soft(_rebuild, 3.0)


## v0.7.7: the picture, or the compact list and a wider panel. Remembered in Settings.
func set_map_open(on: bool, remember := true) -> void:
	map_open = on
	_scene.visible = on
	_strip_scroll.visible = not on
	if on:
		_right.position = Vector2(PANEL_X, 0)
		_right.size = Vector2(PANEL_W, SCENE_SIZE.y)
	else:
		_right.position = Vector2(STRIP_W + 10, 0)
		_right.size = Vector2(PANEL_X + PANEL_W - STRIP_W - 10, SCENE_SIZE.y)
	_right.set_meta("fit_rect", Rect2(_right.position, _right.size))      # v0.9.56: its place on a bigger screen
	Fit.again(self)
	if remember and Settings.production_map != on:
		Settings.set_value("production_map", on)
	if remember:
		Sfx.play("ui_click", -10.0)


# ======================================================================= scene spots
func _build_spots() -> void:
	# seven still plots behind the fence (4 x 2), and in the eighth the Mystery Meat Farm (v0.9.10)
	for i in WorldDB.PLOT_COUNT:
		var c := i % 4
		var r := floori(i / 4.0)
		_spot(Rect2(10 + c * 92, 84 + r * 124, 86, 118), {"kind": "plot", "i": i})
	_spot(Rect2(10 + 3 * 92, 84 + 124, 86, 118), {"kind": "farm"})
	_spot(Rect2(10, 338, 86, 100), {"kind": "dev", "id": "shed"})
	_spot(Rect2(102, 338, 270, 100), {"kind": "dev", "id": "yard"})     # v0.9.27: one Salvage Yard where three vats were
	_spot(Rect2(10, 446, 270, 146), {"kind": "garage"})
	_spot(Rect2(286, 446, 86, 146), {"kind": "dev", "id": "catnip"})
	# the shack
	_spot(Rect2(394, 12, 106, 166), {"kind": "workbench"})
	_spot(Rect2(506, 12, 106, 166), {"kind": "kitchen"})
	_spot(Rect2(394, 186, 218, 130), {"kind": "pantry"})     # v0.9.27: the Freezer folded into the Pantry
	_spot(Rect2(394, 324, 218, 140), {"kind": "shoggoth"})
	_refresh_spots()


func _spot_style(tint: Color) -> StyleBoxTexture:
	var sb := UITheme.tex_box("ui_spot", 6, 6)
	sb.modulate_color = tint
	return sb


func _spot(rect: Rect2, sel: Dictionary) -> void:
	var b := Button.new()
	b.position = rect.position
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.toggle_mode = true
	b.add_theme_stylebox_override("normal", _spot_style(Color(1, 1, 1, 0.8)))
	b.add_theme_stylebox_override("hover", _spot_style(Color(1.25, 1.15, 0.95, 1.0)))
	b.add_theme_stylebox_override("pressed", _spot_style(UITheme.ACCENT))
	b.add_theme_stylebox_override("hover_pressed", _spot_style(UITheme.ACCENT.lightened(0.2)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(_select.bind(sel))
	b.mouse_entered.connect(func(): Sfx.play("ui_click", -20.0, 0.2, 0.05))
	_scene.add_child(b)
	# v0.7.7: the same spot in the folded list
	var row := UITheme.button("")
	row.toggle_mode = true
	row.focus_mode = Control.FOCUS_NONE
	row.alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.custom_minimum_size = Vector2(0, 29)
	row.add_theme_font_size_override("font_size", 14)
	row.clip_text = true
	row.pressed.connect(_select.bind(sel))
	_strip.add_child(row)
	var icon := TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.position = Vector2(8, 8)
	icon.size = Vector2(rect.size.x - 16, rect.size.y - 62)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(icon)
	var l := UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.position = Vector2(2, rect.size.y - 54)
	l.size = Vector2(rect.size.x - 4, 50)
	l.add_theme_constant_override("line_spacing", -4)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", UITheme.OUTLINE)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	_spots.append({"btn": b, "icon": icon, "label": l, "sel": sel, "row": row})


func _refresh_spots() -> void:
	if eye:
		eye.state = "asleep" if GameState.overseer.is_empty() else ("on" if GameState.overseer_on() else "off")
		eye.tooltip_text = "THE OVERSEER: " + ("ASLEEP. CLICK TO WAKE IT (HIRE, FREE)" if GameState.overseer.is_empty() else
			("WATCHING: IT BUYS PRODUCTION UPGRADES" if GameState.overseer_on() else "DOZING (SWITCHED OFF)"))
		_eye_row.text = "THE OVERSEER  " + ("ASLEEP" if GameState.overseer.is_empty() else ("WATCHING" if GameState.overseer_on() else "OFF"))
		_eye_row.set_pressed_no_signal(_sel["kind"] == "overseer")
	for s in _spots:
		var sel: Dictionary = s["sel"]
		var b: Button = s["btn"]
		var icon: TextureRect = s["icon"]
		var l: Label = s["label"]
		b.set_pressed_no_signal(_same(sel, _sel))
		b.modulate = Color.WHITE
		icon.modulate = Color.WHITE
		l.add_theme_color_override("font_color", UITheme.TEXT)
		match sel["kind"]:
			"plot":
				var p: Dictionary = GameState.plots[sel["i"]]
				if not p["open"]:
					icon.texture = Art.frame_texture("icon_lock")
					l.text = "LOCKED"
					b.modulate = Color(1, 1, 1, 0.55)
				elif p["fuel"] == "":
					icon.texture = Art.frame_texture("icon_still")
					icon.modulate = Color(1, 1, 1, 0.35)
					l.text = "EMPTY\nPLOT"
					l.add_theme_color_override("font_color", UITheme.TEXT_DIM)
				else:
					icon.texture = Art.frame_texture(FuelDB.FUELS[p["fuel"]]["art_still"])
					l.text = "%s\nLV %d" % [SHORT.get(p["fuel"], String(FuelDB.FUELS[p["fuel"]]["name"]).split(" ")[0].to_upper()), int(p["level"])]
					l.add_theme_color_override("font_color", FuelDB.color_of(p["fuel"]))
			"dev":
				var id: String = sel["id"]
				var u: Dictionary = WorldDB.UPGRADES[id]
				icon.texture = Art.frame_texture(u["icon"])
				var lvl := int(GameState.upgrades[id])
				var short_name: String = {"shed": "SHED", "yard": "SALVAGE YARD", "catnip": "CATNIP"}[id]
				l.text = "%s\n%s" % [short_name, "LV %d" % lvl if lvl > 0 else "BUILD"]
				if lvl == 0:
					icon.modulate = Color(1, 1, 1, 0.4)
					l.add_theme_color_override("font_color", UITheme.TEXT_DIM)
			"farm":
				icon.texture = Art.frame_texture("icon_meat")
				if GameState.meat_farm_built():
					var nx := GameState.meat_farm_next()
					l.text = "MEAT FARM\n%s" % (UITheme.time_text(nx).to_upper() if nx < INF else "IDLE")
					l.add_theme_color_override("font_color", UITheme.GOOD)
				else:
					icon.modulate = Color(1, 1, 1, 0.4)
					l.text = "MEAT FARM\nBUY"
					l.add_theme_color_override("font_color", UITheme.TEXT_DIM)
			"garage":
				icon.texture = Art.frame_texture("food_truck", 0)
				l.text = "FOOD TRUCK\nSMOKER %d/%d%s" % [GameState.smoker_count(), GameState.smoker_capacity(),
					" · %d%%" % int(GameState.smoker_cook * 100.0) if GameState.smoker_smoking() else ""]
			"workbench":
				icon.texture = Art.frame_texture("icon_bench")
				l.text = "WORKBENCH\nLV %d" % int(GameState.upgrades["workbench"])
			"kitchen":
				icon.texture = Art.frame_texture("icon_kitchen")
				var n_ready := GameState.sauces.size()
				l.text = "KITCHEN\n" + ("%d READY" % n_ready if n_ready > 0 else "POTS %d/%d" % [GameState.pots.size(), GameState.pot_count()])
				if n_ready > 0:
					l.add_theme_color_override("font_color", UITheme.GOOD)
			"pantry":
				icon.texture = Art.frame_texture("icon_pantry")
				l.text = "PANTRY\nLV %d · %d RAW" % [int(GameState.upgrades["pantry"]), GameState.raw_count()]
			"shoggoth":
				icon.texture = Art.frame_texture("icon_meat")
				l.text = "SHOGGOTH HATCH\n%d RAW CUTS" % GameState.raw_count()
				if GameState.raw_count() > 0:
					l.add_theme_color_override("font_color", UITheme.ACCENT)
		UITheme.fit_filter(icon, icon.size)
		var row: Button = s["row"]
		row.text = l.text.replace("\n", "  ")
		row.set_pressed_no_signal(_same(sel, _sel))
		row.add_theme_color_override("font_color", l.get_theme_color("font_color"))
		row.modulate = b.modulate


func _same(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for k in a:
		if not b.has(k) or b[k] != a[k]:
			return false
	return true


func select(sel: Dictionary) -> void:
	_select(sel)


func _select(sel: Dictionary) -> void:
	if sel["kind"] == "shoggoth":
		if hub != null and "kitchen_tab" in hub and hub.kitchen_tab != null:
			hub.show_tab(hub.TAB_KITCHEN)
			hub.kitchen_tab.show_sub("MEAT")
			return
		kitchen.sub = "MEAT"
		sel = {"kind": "kitchen"}
	elif sel["kind"] == "kitchen" and hub != null and "kitchen_tab" in hub and hub.kitchen_tab != null and is_visible_in_tree():
		hub.show_tab(hub.TAB_KITCHEN)
		return
	_sel = sel
	Sfx.play("ui_click", -10.0)
	_scroll.scroll_vertical = 0
	_rebuild()


# ======================================================================= panel
func refresh_panel() -> void:
	_panel.request_rebuild(_rebuild)


func _rebuild() -> void:
	var keep := _scroll.scroll_vertical
	_refresh_spots()
	_tickers.clear()
	_panel.clear()
	_build_subtabs()
	match _sel["kind"]:
		"plot":
			_plot_panel(int(_sel["i"]))
		"dev":
			_device_panel(_sel["id"])
		"farm":
			_farm_panel()
		"garage":
			_garage_panel()
		"workbench":
			_workbench_panel()
		"kitchen":
			kitchen.build(_panel)
		"pantry":
			_pantry_panel()
		"overseer":
			_overseer_panel()
	_restore_scroll.call_deferred(keep)


func _restore_scroll(v: int) -> void:
	_scroll.scroll_vertical = v


func add_ticker(cb: Callable) -> void:
	_tickers.append(cb)


func _tick() -> void:
	if not is_visible_in_tree():
		return
	_refresh_spots()                 # v0.6.6: the truck's label shows the smoker's progress
	for cb in _tickers:
		if cb.is_valid():
			cb.call()


func _build_subtabs() -> void:
	for c in _subtabs.get_children():
		_subtabs.remove_child(c)
		c.queue_free()
	var owner_panel = null
	if _sel["kind"] == "kitchen":
		owner_panel = kitchen
	_subtabs.visible = owner_panel != null
	if owner_panel == null:
		return
	var n: int = owner_panel.SUBS.size()
	_subtabs.columns = n if n <= 5 else int(ceil(n / 2.0))
	for s in owner_panel.SUBS:
		var b := UITheme.button(String(KitchenPanel.SUB_LABELS.get(s, s)))     # v0.8.2: short labels for seven tabs
		b.tooltip_text = String(KitchenPanel.SUB_TIPS.get(s, ""))
		b.toggle_mode = true
		b.set_pressed_no_signal(s == owner_panel.sub)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 36)
		# v0.7.5: five kitchen tabs (CHEF) must never widen the panel past its frame
		b.clip_text = true
		b.size_flags_stretch_ratio = maxf(4.0, float(b.text.length()))      # longer labels get more of the row
		b.add_theme_font_size_override("font_size", UITheme.SIZE_SMALL if owner_panel.SUBS.size() <= 4 else 14)
		b.pressed.connect(_pick_sub.bind(owner_panel, s))
		_subtabs.add_child(b)


func _pick_sub(owner_panel, s: String) -> void:
	owner_panel.sub = s
	_scroll.scroll_vertical = 0
	Sfx.play("ui_click", -10.0)
	_rebuild()


# ----------------------------------------------------------------------- workbench
## v0.7.7: crafting and refining have their own tabs; the workbench here is the bench itself.
func _workbench_panel() -> void:
	_panel.header("Workbench", UITheme.ACCENT, "icon_bench", "lv %d · %s" % [int(GameState.upgrades["workbench"]), workbench._wallet_line()])
	_panel.note("CRAFTING AND REFINING HAVE THEIR OWN TABS.", UITheme.TEXT)
	var c := _panel.action("CRAFT TAB: PARTS AND SET BLUEPRINTS", {}, _go_tab.bind(1), true, "icon_bench")
	c.name = "GoCraft"
	var r := _panel.action("REFINE TAB: THE HALF-STEP, AFFIXES, BEHAVIORS", {}, _go_tab.bind(2), true, "icon_shards")
	r.name = "GoRefine"
	_panel.sep()
	workbench.bench_upgrades(_panel)
	_panel.sep()
	workbench.bench_blueprints(_panel)


func _go_tab(i: int) -> void:
	var n: Node = get_parent()
	while n != null and not n.has_method("show_tab"):
		n = n.get_parent()
	if n != null:
		n.show_tab(i)


# ----------------------------------------------------------------------- plots
func _plot_panel(i: int) -> void:
	var p: Dictionary = GameState.plots[i]
	if not p["open"]:
		_locked_plot_panel(i)
	elif p["fuel"] == "":
		_empty_plot_panel(i)
	else:
		_still_panel(i)


func _locked_plot_panel(i: int) -> void:
	_panel.header("Locked plot", UITheme.TEXT_DIM, "icon_lock", "Plot %d · behind the scrap fence" % (i + 1))
	var n := GameState.expansions
	if n >= WorldDB.EXPANSIONS.size():
		_panel.note("NO MORE ROOM.")
		return
	var next: Dictionary = WorldDB.EXPANSIONS[n]
	var plots: Array = next["plots"]
	if plots.has(i):
		_panel.note(("PUSH THE FENCE BACK TO OPEN TWO MORE STILL PLOTS (%d AND %d)." % [int(plots[0]) + 1, int(plots[1]) + 1]) if plots.size() > 1
			else "PUSH THE FENCE BACK TO OPEN THE LAST STILL PLOT (%d)." % (int(plots[0]) + 1), UITheme.TEXT)
		_panel.action("EXPAND THE YARD", GameState.expansion_cost(), _expand, true, "icon_expand")
	else:
		_panel.note("OPEN THE NEARER PLOTS FIRST (EXPANSION %d OF %d)." % [n + 1, WorldDB.EXPANSIONS.size()])


func _empty_plot_panel(i: int) -> void:
	_panel.header("Empty plot", UITheme.ACCENT, "icon_still", "Plot %d · one still per fuel" % (i + 1))
	_panel.note("A STILL MAKES ITS FUEL, ISSUES THAT FUEL'S TANK AND SETS ITS REGEN DURING RUNS.", UITheme.TEXT)
	for fid in FuelDB.ORDER:
		if GameState.fuel_built(fid):
			continue
		var fd: Dictionary = FuelDB.FUELS[fid]
		_panel.sep()
		_panel.note("%s → %s" % [String(fd["still"]).to_upper(), String(fd["name"]).to_upper()], FuelDB.color_of(fid))
		_panel.note("vs H/S/A  x%.1f / x%.1f / x%.1f   heat %.1f" % [fd["mult_health"], fd["mult_shield"], fd["mult_armor"], fd["heat"]])
		if GameState.still_blueprints.has(fid):
			_panel.action("BUILD", GameState.build_still_cost(fid), _build_still.bind(i, fid), true, "icon_still")
		else:
			var bp: Dictionary = fd["blueprint"]
			_panel.note("BLUEPRINT: REACH THREAT %d AT %s AND EXTRACT." % [int(bp["threat"]), String(WorldDB.DESTINATIONS[bp["dest"]]["name"]).to_upper()], UITheme.TEXT_DIM)


func _still_panel(i: int) -> void:
	var p: Dictionary = GameState.plots[i]
	var fid: String = p["fuel"]
	var fd: Dictionary = FuelDB.FUELS[fid]
	var lvl := int(p["level"])
	var tl := int(p["tank_level"])
	_panel.header(fd["still"], FuelDB.color_of(fid), FuelDB.icon_of(fid), "%s · still lv %d/%d · tank lv %d/%d" % [fd["name"], lvl, Balance.STILL_MAX_LEVEL, tl, Balance.TANK_LEVEL_MAX])
	_panel.note(String(fd["desc"]).to_upper())
	var att_regen := 0.0
	for a in p["attach"]:
		if a != null and FuelDB.ATTACHMENTS[a["id"]]["stat"] == "regen_flat":
			att_regen += float(FuelDB.ATTACHMENTS[a["id"]]["per_level"]) * int(a["lvl"])
	var regen := Balance.STILL_REGEN_BASE + Balance.STILL_REGEN_PER_LEVEL * (lvl - 1) + att_regen
	var cap := Balance.STILL_TANK_BASE * (1.0 + Balance.STILL_TANK_PER_LEVEL * tl)
	_panel.stat("Tank", fd["tank"], FuelDB.color_of(fid))
	_panel.stat("Regen in runs", "%.1f /s" % regen)
	_panel.stat("Tank capacity (before mods)", "%d units" % int(cap))
	_panel.stat("Stack dmg / burn", "%.2f / x%.1f" % [fd["dmg"], fd["burn"]])
	_panel.stat("vs H / S / A", "x%.1f / x%.1f / x%.1f" % [fd["mult_health"], fd["mult_shield"], fd["mult_armor"]])
	if lvl > Balance.STILL_OVERCLOCK_FROM:
		var oc := lvl - Balance.STILL_OVERCLOCK_FROM
		_panel.stat("Still Overclock", "+%d%% dmg & +%d%% reaction power" % [int(round(oc * Balance.STILL_OVERCLOCK_POTENCY * 100.0)), int(round(oc * Balance.STILL_OVERCLOCK_REACT * 100.0))], UITheme.GOOD)
	if lvl < Balance.STILL_MAX_LEVEL:
		var txt := ("OVERCLOCK STILL (+%.1f REGEN, +%.1f%% DMG & REACT)" % [Balance.STILL_REGEN_PER_LEVEL, Balance.STILL_OVERCLOCK_POTENCY * 100.0]) if lvl >= Balance.STILL_OVERCLOCK_FROM \
			else ("UPGRADE STILL (+%.1f REGEN" % Balance.STILL_REGEN_PER_LEVEL + (", OPENS SLOT %d)" % (lvl + 1) if lvl < 4 else ")"))
		_panel.action(txt, GameState.still_upgrade_cost(i), _upgrade_still.bind(i))
	if tl < Balance.TANK_LEVEL_MAX:
		var ttxt := ("OVERCLOCK TANK (+%d%% CAPACITY)" if tl >= Balance.STILL_OVERCLOCK_FROM else "BIGGER TANK (+%d%% CAPACITY)") % int(Balance.STILL_TANK_PER_LEVEL * 100)
		_panel.action(ttxt, GameState.tank_upgrade_cost(i), _upgrade_tank.bind(i))
	_panel.sep()
	_panel.note("ATTACHMENTS (ONLY AFFECT %s)" % String(fd["name"]).to_upper(), UITheme.ACCENT)
	for sub in 4:
		var kind: String = FuelDB.SUBSLOT_KINDS[sub]
		var a = p["attach"][sub]
		var head := "SLOT %d · %s" % [sub + 1, kind.to_upper()]
		if not GameState.subslot_open(i, sub):
			_panel.note(head + ": OPENS AT STILL LV %d" % (sub + 1))
			continue
		if a != null:
			var ad: Dictionary = FuelDB.ATTACHMENTS[a["id"]]
			_panel.note("%s: %s LV %d/%d" % [head, String(ad["name"]).to_upper(), int(a["lvl"]), Balance.ATTACHMENT_MAX_LEVEL], UITheme.TEXT)
			_panel.note(String(ad["desc"]).to_upper())
			if int(a["lvl"]) < Balance.ATTACHMENT_MAX_LEVEL:
				_panel.action("UPGRADE " + String(ad["name"]).to_upper(), GameState.attachment_cost(a["id"], int(a["lvl"])), _upgrade_att.bind(i, sub))
		else:
			_panel.note(head + ": EMPTY", UITheme.TEXT)
		for att_id in FuelDB.ATTACHMENTS:
			var ad2: Dictionary = FuelDB.ATTACHMENTS[att_id]
			if ad2["kind"] != kind or (a != null and a["id"] == att_id):
				continue
			var verb := "FIT " if a == null else "SWAP TO "
			var b := _panel.action(verb + String(ad2["name"]).to_upper(), GameState.attachment_cost(att_id, 0), _set_att.bind(i, sub, att_id))
			b.tooltip_text = String(ad2["desc"]) + ("" if a == null else "\nSwapping resets the slot to level 1.")


# ----------------------------------------------------------------------- devices
func _device_panel(id: String) -> void:
	var u: Dictionary = WorldDB.UPGRADES[id]
	var lvl := int(GameState.upgrades[id])
	_panel.header(u["name"], UITheme.ACCENT, u["icon"], "level %d/%d" % [lvl, GameState.upgrade_max(id)])
	match id:
		"shed":
			_panel.stat("Storage per material", UITheme.grouped(GameState.mat_cap()))
			for m in WorldDB.MAT_ORDER:
				_panel.stat(WorldDB.MATERIALS[m]["name"], "%s / %s" % [UITheme.grouped(int(GameState.mats[m])), UITheme.grouped(GameState.mat_cap())], Color(WorldDB.MATERIALS[m]["color"]))
			_panel.note("LEVELS 1-8 ADD +350, LEVELS 9-14 ADD +2,500, AND DEEP VAULT LEVELS 15-24 ADD +15,000 PER MATERIAL.")
			_panel.sep()
			_panel.header("Salvage Broker", UITheme.CASH, "icon_sprinkles", "%s per unit · fills up to Shed cap" % UITheme.money(Balance.BROKER_PRICE))
			for m in WorldDB.MAT_ORDER:
				var mname := String(WorldDB.MATERIALS[m]["name"]).to_upper()
				var space := GameState.broker_space(m)
				var brow := HBoxContainer.new()
				brow.name = "Broker_" + m
				brow.add_theme_constant_override("separation", 4)
				_panel.add_child(brow)
				var ml := UITheme.label(mname, 14, Color(WorldDB.MATERIALS[m]["color"]))
				ml.custom_minimum_size = Vector2(120, 0)
				brow.add_child(ml)
				for qty_pair in [[100, "+100"], [1000, "+1,000"], [space, "FILL"]]:
					var q := int(qty_pair[0])
					var bb := UITheme.button("%s (%s)" % [qty_pair[1], UITheme.money(GameState.broker_price(maxi(1, q)))])
					bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					bb.custom_minimum_size = Vector2(0, 32)
					bb.add_theme_font_size_override("font_size", 13)
					bb.disabled = q <= 0 or not GameState.can_buy_broker(m, q)
					bb.pressed.connect(func():
						if GameState.buy_broker_mat(m, maxi(1, GameState.broker_space(m)) if qty_pair[1] == "FILL" else q) > 0:
							Sfx.play("buy", -6.0))
					brow.add_child(bb)
		"yard":
			for m in WorldDB.MAT_ORDER:
				_panel.stat("%s / hour" % String(WorldDB.MATERIALS[m]["name"]), "%d   (%d / %d stored)" % [int(GameState.vat_rate(lvl)), int(GameState.mats[m]), GameState.mat_cap()], Color(WorldDB.MATERIALS[m]["color"]))
			_panel.note("SIFTS SCRAP, RENDERS BITS AND DRIPS CHEMICALS, ALL AT ONCE. KEEPS WORKING WHILE THE GAME IS CLOSED.")
		"catnip":
			_panel.stat("A cat arrives every", "%.1f s" % GameState.cat_interval())
			_panel.stat("Cats waiting", "%d / %d" % [GameState.cat_queue.size(), GameState.cat_queue_cap()])
			_panel.note("HIGH-FIVE OR HIRE CATS ON THE DEDICATED CATS TAB.")
			if hub != null:
				_panel.action("OPEN CATS TAB", {}, func(): hub.show_tab(hub.TAB_CATS), true, "icon_cat")
	_panel.sep()
	_panel.upgrade_row(id)


## v0.9.10: the Mystery Meat Farm, in the yard's eighth plot.
func _farm_panel() -> void:
	var G := GameState
	_panel.header("Mystery Meat Farm", UITheme.GOOD if G.meat_farm_built() else UITheme.ACCENT, "icon_meat", "the eighth plot · grows raw cuts")
	_panel.note("DON'T ASK WHAT'S IN IT. IT GROWS UP TO %d RAW (UNSAUCED) CUTS EVERY %s (NEVER MORE THAN THE POTS CAN SAUCE IN THAT TIME), A RANDOM MIX OF EVERY CUT, WORTH WHAT A THREAT-0 DROP IS. THEY GO TO THE KITCHEN'S RAW MEAT: SAUCE THEM (OR LET THE CHEF). IT KEEPS GROWING WHILE YOU FIGHT AND WHILE THE GAME IS CLOSED." % [
		Balance.MEAT_FARM_CUTS, UITheme.time_text(G.meat_farm_interval()).to_upper()], UITheme.TEXT)
	if not G.meat_farm_built():
		var b := _panel.action("BUY THE FARM", G.meat_farm_cost(), _buy_farm, true, "icon_meat")
		b.name = "BuyMeatFarm"
		_panel.note("THE BALANCE MENU SETS HOW MANY CUTS A HARVEST AND HOW OFTEN (MEAT FARM).", UITheme.TEXT_DIM)
		return
	_panel.stat("A harvest", "%d cuts every %s%s" % [G.meat_farm_cuts(), UITheme.time_text(G.meat_farm_interval()), (" (what the pots can sauce; up to %d with more pots)" % Balance.MEAT_FARM_CUTS) if G.meat_farm_cuts() < Balance.MEAT_FARM_CUTS else ""], UITheme.GOOD)
	_panel.stat("Grown so far", "%s cuts" % UITheme.grouped(int(G.meat_farm.get("grown", 0))))
	_panel.stat("Raw meat waiting", "%d cuts" % G.raw_count())
	var bar := _panel.bar(0.0, 1.0, UITheme.GOOD, 12.0)
	var lbl := _panel.note("")
	var upd := func():
		var nx := G.meat_farm_next()
		bar.set_values(clampf(1.0 - nx / G.meat_farm_interval(), 0.0, 1.0) if nx < INF else 0.0, 1.0)
		lbl.text = ("NEXT HARVEST IN %s" % UITheme.time_text(nx).to_upper()) if nx < INF else "IT GROWS NOTHING: THE BALANCE MENU HAS IT AT 0 CUTS."
	upd.call()
	add_ticker(upd)
	_panel.note("RAW MEAT SPOILS (THE PANTRY SLOWS IT). THE BALANCE MENU SETS HOW MANY CUTS A HARVEST AND HOW OFTEN (MEAT FARM).", UITheme.TEXT_DIM)


func _buy_farm() -> void:
	if GameState.buy_meat_farm():
		Sfx.play("buy", -4.0)
	_rebuild()


func _garage_panel() -> void:
	_panel.header("Food truck", UITheme.ACCENT, "icon_wagon", "parked at %s" % WorldDB.DESTINATIONS[GameState.parked]["name"])
	var fac := Market.faction_of_dest(GameState.parked)
	_panel.note("SMOKED MEAT SELLS FROM THE COUNTER THE MOMENT IT IS SMOKED, TO WHOEVER THE TRUCK IS PARKED AT. " + ("THE CHEF PARKS IT (KITCHEN > CHEF)." if GameState.chef_parks() else "PARK IT ON THE MAP TAB."), UITheme.TEXT)
	_panel.stat("Selling to", "Neutral market (x0.9)" if fac == "" else String(WorldDB.FACTIONS[fac]["name"]))
	_panel.stat("Meat sold, all time", UITheme.money(int(GameState.stats.get("sales_cash", 0))), UITheme.CASH)
	_panel.sep()
	_panel.stat("Smoker", "%d / %d cuts" % [GameState.smoker_count(), GameState.smoker_capacity()], UITheme.ACCENT)
	smoker_status(_panel)
	_panel.note("DIE IN A RUN AND THE LOAD COMES OUT OVERCOOKED (x%.1f); WHAT SMOKED BEFORE THE RUN IS SAFE ON THE COUNTER." % Balance.OVERCOOKED_MULT)
	_panel.action("LOAD SMOKER (%d SAUCED)" % GameState.sauced_count(), {}, _load_smoker, GameState.sauced_count() > 0 and GameState.smoker_count() < GameState.smoker_capacity(), "icon_smoker")
	if GameState.smoker_count() > 0:
		_panel.action("UNLOAD SMOKER", {}, _unload_smoker)
	_panel.sep()
	for id in ["smoker", "engine", "counter", "plating", "vitality", "winch"]:
		_panel.upgrade_row(id)


func _pantry_panel() -> void:
	var lvl := int(GameState.upgrades["pantry"])
	_panel.header("Pantry", UITheme.ACCENT, "icon_pantry", "level %d/%d · %d of each ingredient" % [lvl, GameState.upgrade_max("pantry"), GameState.ing_cap()])
	for ing in WorldDB.INGREDIENTS:
		var d: Dictionary = WorldDB.INGREDIENTS[ing]
		var n := int(GameState.ingredients.get(ing, 0))
		if n <= 0 and d.get("rare", false):
			continue
		var t: Array = d["taste"]
		_panel.stat("%s  %d/%d/%d" % [d["name"], int(t[0]), int(t[1]), int(t[2])], "%d / %d" % [n, GameState.ing_cap()], Color(d["color"]))
	_panel.note("TASTE SHOWN AS SPICY/SWEET/SAVORY. INGREDIENTS DROP IN RUNS AND FROM MOSS, SPHYNX AND SIAMESE CATS.")
	_panel.sep()
	# v0.9.27: the Freezer's job, in the Pantry's first levels
	var rate := Balance.RAW_DECAY_PER_HOUR * GameState.spoil_mult()
	_panel.stat("Raw meat spoils", "%.1f%% / hour%s" % [rate * 100.0, "" if lvl >= Balance.PANTRY_CHILL_LEVELS else " (each level to %d halves it)" % Balance.PANTRY_CHILL_LEVELS], UITheme.SHIELD)
	_panel.stat("Never below", "%d%% value" % int(Balance.RAW_FLOOR * 100))
	_panel.note("SAUCING MEAT LOCKS ITS FRESHNESS. ONLY RAW CUTS SPOIL.")
	_raw_list(_panel)
	_panel.sep()
	_panel.upgrade_row("pantry")


## v0.6.6: the smoker's progress between runs (a live bar), or why it isn't smoking.
func smoker_status(kit: PanelKit) -> void:
	var G := GameState
	if G.smoker.is_empty():
		if G.smoker_hold and G.sauced_count() > 0:
			kit.note("PAUSED (UNLOADED). LOAD IT TO START SMOKING AGAIN; A RUN LOADS IT TOO.", UITheme.TEXT_DIM)
		else:
			kit.note("EMPTY. SAUCED MEAT LOADS ITSELF AND STARTS SMOKING.", UITheme.TEXT_DIM)
	else:
		var bar := kit.bar(0.0, 1.0, UITheme.ACCENT, 12.0)
		var lbl := kit.note("")
		var upd := func():
			bar.set_values(clampf(G.smoker_cook, 0.0, 1.0), 1.0)
			if G.smoker_smoking():
				lbl.text = "SMOKING: %d%% · BATCH DONE IN %s" % [int(G.smoker_cook * 100.0), UITheme.time_text(G.smoker_time_left())]
			else:
				lbl.text = "SMOKING: %d%%" % int(G.smoker_cook * 100.0)
		upd.call()
		add_ticker(upd)
	if Balance.SMOKER_IDLE_RATE > 0.0:
		kit.note("BETWEEN RUNS (AND WITH THE GAME CLOSED) IT SMOKES AT %s SPEED: A FULL BATCH IN %s, AGAINST %d S OF SURVIVAL IN A RUN. DONE CUTS GO ONTO THE COUNTER." % [
			"HALF" if is_equal_approx(Balance.SMOKER_IDLE_RATE, 0.5) else "x%.2f" % Balance.SMOKER_IDLE_RATE,
			UITheme.time_text(G.smoker_idle_time()), int(Balance.COOK_TIME)])


static func raw_lines(kit: PanelKit) -> void:
	if GameState.raw_meat.is_empty():
		kit.note("NO RAW MEAT. EXTRACT FROM A RUN TO BRING SOME HOME.")
		return
	for l in GameState.raw_meat:
		var cut: Dictionary = WorldDB.CUTS[l["cut"]]
		var fresh := float(l["fresh"])
		var col := UITheme.GOOD if fresh > 0.8 else (UITheme.ACCENT if fresh > 0.5 else UITheme.BAD)
		kit.stat("%d x %s" % [int(l["qty"]), cut["name"]], "%s%.1f  %d%% FRESH" % [UITheme.SPRINKLE_MARK, float(l["value"]), int(round(fresh * 100))], col)


func _raw_list(kit: PanelKit) -> void:
	kit.note("RAW MEAT: %d CUTS" % GameState.raw_count(), UITheme.ACCENT)
	raw_lines(kit)


# ======================================================================= actions
# ----------------------------------------------------------------------- v0.7.12: the Overseer
func _overseer_panel() -> void:
	var o := GameState.overseer
	_panel.header("The Overseer", UITheme.ACCENT, "", "A big floating eye")
	if o.is_empty():
		_panel.note("SOMETHING VAST WATCHES FROM ABOVE THE YARD. WAKE IT (NO FEE) AND IT BUYS PRODUCTION UPGRADES FOR YOU: THE CHEAPEST ONE YOU CAN AFFORD FIRST, ONE EVERY %d S AT MOST, NEVER TOUCHING THE SHARE OF YOUR ENERGY SPRINKLES THE HANDS KEEP BACK. YOU PICK WHAT IT MAY BUY ON THE 8-BALL TAB." % int(Balance.OVERSEER_EVERY), UITheme.TEXT)
		var hb := _panel.action("WAKE THE OVERSEER", {}, func():
			GameState.hire_overseer()
			Sfx.play("buy", -6.0), true)
		hb.name = "HireOverseer"
		return
	var on := GameState.overseer_on()
	_panel.note("WATCHING" if on else "SWITCHED OFF", UITheme.GOOD if on else UITheme.TEXT_DIM)
	var nxt := _panel.note("", UITheme.ACCENT)
	nxt.name = "OverseerNext"
	var upd := func():
		if not is_instance_valid(nxt):
			return
		var n := GameState.overseer_next()
		if not n.is_empty():
			nxt.text = "NEXT: %s  ·  %s" % [String(n["label"]).to_upper(), GameState.cost_text(n["cost"])]
		else:
			var opts := GameState.overseer_options()
			nxt.text = ("SAVING UP FOR %s  ·  %s" % [String(opts[0]["label"]).to_upper(), GameState.cost_text(opts[0]["cost"])]) if not opts.is_empty() else "NOTHING LEFT TO BUY IN ITS GROUPS."
	upd.call()
	add_ticker(upd)
	_panel.stat("Bought", "%d upgrades" % int(o.get("bought", 0)))
	_panel.stat("Spent", UITheme.money(int(o.get("spent", 0))), UITheme.CASH)
	if String(o.get("last", "")) != "":
		_panel.stat("Last", String(o["last"]))
	# v0.8.4: its switches, groups and the reserve are on the AUTOMATION tab
	var gb := _panel.action("ITS SETTINGS: 8-BALL TAB", {}, func():
		if hub:
			hub.show_tab(hub.TAB_AUTOMATION)
			hub.auto_tab.show_section("yard"), true)
	gb.name = "GoAutomation"


func _expand() -> void:
	if GameState.expand():
		Sfx.play("craft", -4.0)


func _build_still(i: int, fid: String) -> void:
	if GameState.build_still(i, fid):
		Sfx.play("craft", -4.0)


func _upgrade_still(i: int) -> void:
	if GameState.upgrade_still(i):
		Sfx.play("craft", -6.0)


func _upgrade_tank(i: int) -> void:
	if GameState.upgrade_tank(i):
		Sfx.play("craft", -6.0)


func _set_att(i: int, sub: int, att: String) -> void:
	if GameState.set_attachment(i, sub, att):
		Sfx.play("craft", -6.0)


func _upgrade_att(i: int, sub: int) -> void:
	if GameState.upgrade_attachment(i, sub):
		Sfx.play("craft", -6.0)


func _load_smoker() -> void:
	var n := GameState.load_smoker()
	if n > 0:
		Sfx.play("craft", -8.0)


func _unload_smoker() -> void:
	GameState.unload_smoker()
