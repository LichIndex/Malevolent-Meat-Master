extends Control
## The Smokehouse: a header with every currency and the FIGHT button, seven
## tabs (Loadout, v0.7.7: Craft and Refine, Production, Map, v0.7.0: Crew, v0.7.9: Showroom), the cat counter docked on the right, and
## the GUIDE and MENU buttons (F1 and Esc) that open the game menu scene (scenes/ui/game_menu.tscn).
## v0.9.8: the LOOT and GUN [TAB] buttons are gone: the loot filter is on the Loadout tab, and Tab or C
## still opens the flamethrower sheet.

const _KitchenTab := preload("res://scripts/ui/kitchen_tab.gd")
const _CatsTab := preload("res://scripts/ui/cats_tab.gd")

var _res_labels := {}
var _go: Button
const GO_WIDTH := 260.0
const GO_HEIGHT := 34.0
const GO_LINE_WIDTH := 770.0         # v0.9.89: from the currencies' left edge to the FIGHT button's right
const GO_LINE_FONT := 14
const GO_LINE_Y := 36.0
const GO_LINE_H := 20.0              # (to the tabs' top edge, at 56)
var _go_line: Label
var _tabs: TabContainer
var _toasts: VBoxContainer
var loadout_tab: LoadoutTab
var production_tab: ProductionTab
var kitchen_tab: Control             # v0.12.0: Sauce Kitchen on its own full-width tab
var map_tab: MapTab
var cats_tab: Control                # v0.12.0: Cat Counter & High-Five Machine on its own full-width tab
var crew_tab: CrewTab
var craft_tab: CraftTab              # v0.7.7
var refine_tab: RefineTab            # v0.7.7
var showroom_tab: ShowroomTab        # v0.7.9
var auto_tab: AutomationTab          # v0.8.4
const TAB_LOADOUT := 0
const TAB_CRAFT := 1
const TAB_REFINE := 2
const TAB_PRODUCTION := 3            # STILLS & YARD
const TAB_KITCHEN := 4
const TAB_MAP := 5
const TAB_CATS := 6
const TAB_CREW := 7
const TAB_SHOWROOM := 8
const TAB_AUTOMATION := 9
const TAB_FONT := 14
const HUB_RIGHT := 1272.0            # v0.12.0: full 1280px width now that CatPanel moved into CATS tab (+240px!)
const WIDE_BASE_TAB := Vector2(1240, 601)
const EMPORIUM_X := 820.0
const GUIDE_X := 832.0
const SOLD_GUIDE_X := 982.0
const MENU_X := 1068.0
const SOLD_MENU_X := 1132.0
var _hold_btn: Button
var eb_hold := false                 # v0.9.38: the countdown is held (HOLD 8-BALL)
var _eb_t := 8.0                     # v0.7.7: the Magic 8-Ball's countdown
var game_menu: GameMenu

const CURRENCY_NAMES := {"cash": "Energy Sprinkles"}      # v0.9.26: Shards and Mutagen are gone (favor and Chemicals)


func _ready() -> void:
	theme = UITheme.get_theme()
	_eb_t = GameState.eightball_delay()      # v0.9.38: the first countdown uses the wait you set too
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := TextureRect.new()
	bg.texture = Art.texture("bg_smokehouse")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0.047, 0.067, 0.082, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	# header
	var title := UITheme.label("THE SMOKEHOUSE", 30, UITheme.ACCENT)
	title.add_theme_constant_override("outline_size", 10)
	title.position = Vector2(14, 12)
	add_child(title)
	var res := HBoxContainer.new()
	res.position = Vector2(262, 6)       # v0.9.89: 6 (was 14): the FIGHT button's line runs under the row
	res.add_theme_constant_override("separation", 4)
	add_child(res)
	for id in ["cash", "scrap", "bits", "chem"]:
		var icon_id: String = "icon_sprinkles" if id == "cash" else ("icon_shards" if id == "shards" else ("icon_mutagen" if id == "mutagen" else WorldDB.MATERIALS[id]["icon"]))
		var tip: String = CURRENCY_NAMES.get(id, WorldDB.MATERIALS.get(id, {}).get("name", id))
		var ic := UITheme.icon_rect(icon_id, 26)
		ic.tooltip_text = tip
		ic.mouse_filter = Control.MOUSE_FILTER_PASS
		res.add_child(ic)
		var col := UITheme.CASH if id == "cash" else (UITheme.SHARDS if id == "shards" else (UITheme.MUTAGEN if id == "mutagen" else Color(WorldDB.MATERIALS[id]["color"])))
		var l := UITheme.label("0", UITheme.SIZE_NORMAL, col)
		l.custom_minimum_size = Vector2(66 if id == "cash" else 46, 0)   # v0.6.2: cash 66 (was 76), shortened from 10,000
		l.tooltip_text = tip
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		res.add_child(l)
		_res_labels[id] = l
	_go = UITheme.button("ENTER THE WASTES", "icon_flame")
	_go.position = Vector2(HUB_RIGHT - GO_WIDTH, 2)
	_go.size = Vector2(GO_WIDTH, GO_HEIGHT)
	_go.clip_text = true
	_go.pressed.connect(_go_pressed)
	add_child(_go)
	_go_line = UITheme.label("", GO_LINE_FONT, UITheme.TEXT_DIM)
	_go_line.name = "FightLine"
	_go_line.position = Vector2(HUB_RIGHT - GO_LINE_WIDTH, GO_LINE_Y)
	_go_line.size = Vector2(GO_LINE_WIDTH, GO_LINE_H)
	_go_line.clip_contents = true
	_go_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_go_line.clip_text = true
	_go_line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_go_line.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_go_line)
	_hold_btn = UITheme.button("HOLD 8-BALL")
	_hold_btn.name = "HoldButton"
	_hold_btn.position = Vector2(HUB_RIGHT - GO_WIDTH - 150.0, 2)
	_hold_btn.size = Vector2(142, GO_HEIGHT)
	_hold_btn.clip_text = true
	_hold_btn.add_theme_font_size_override("font_size", 14)
	_hold_btn.visible = false
	_hold_btn.pressed.connect(func():
		eb_hold = not eb_hold
		_eb_t = GameState.eightball_delay()
		_refresh())
	add_child(_hold_btn)
	GameState.eb_told.connect(_on_eb_told)

	_tabs = TabContainer.new()
	_tabs.position = Vector2(8, 56)
	_tabs.size = Vector2(1264, 656)
	_tabs.add_theme_font_size_override("font_size", TAB_FONT)
	add_child(_tabs)
	resized.connect(_fit)
	Settings.screen_resized.connect(_on_screen)
	_fit.call_deferred()
	loadout_tab = LoadoutTab.new()
	loadout_tab.name = "LOADOUT"
	_tabs.add_child(loadout_tab)
	craft_tab = CraftTab.new()
	craft_tab.name = "CRAFT"
	_tabs.add_child(craft_tab)
	refine_tab = RefineTab.new()
	refine_tab.name = "REFINE"
	_tabs.add_child(refine_tab)
	production_tab = ProductionTab.new()
	production_tab.name = "PRODUCTION"
	_tabs.add_child(production_tab)
	_tabs.set_tab_title(TAB_PRODUCTION, "STILLS")
	kitchen_tab = _KitchenTab.new()
	kitchen_tab.name = "KITCHEN"
	kitchen_tab.hub = self
	_tabs.add_child(kitchen_tab)
	map_tab = MapTab.new()
	map_tab.name = "MAP"
	map_tab.hub = self
	_tabs.add_child(map_tab)
	cats_tab = _CatsTab.new()
	cats_tab.name = "CATS"
	_tabs.add_child(cats_tab)
	crew_tab = CrewTab.new()
	crew_tab.name = "CREW"
	_tabs.add_child(crew_tab)
	showroom_tab = ShowroomTab.new()
	showroom_tab.name = "SHOWROOM"
	showroom_tab.hub = self
	_tabs.add_child(showroom_tab)
	auto_tab = AutomationTab.new()
	auto_tab.name = "AUTOMATION"
	auto_tab.hub = self
	_tabs.add_child(auto_tab)
	_tabs.set_tab_title(_tabs.get_tab_count() - 1, "8-BALL")
	production_tab.hub = self

	# GUIDE and MENU sit at the right end of the tab row (v0.9.8: LOOT and GUN [TAB] are gone)
	# v0.7.4: the guide (the wiki); F1 does the same
	# v0.9.21: the Emporium, once you've sold a truck (Harry Berries in hand shown on it)
	_emporium_btn = UITheme.button("EMPORIUM", "icon_cat")
	_emporium_btn.name = "EmporiumButton"
	_emporium_btn.position = Vector2(EMPORIUM_X, 57)      # v0.9.36: its own place right of the tabs (it lay over SHOWROOM and 8-BALL)
	_emporium_btn.size = Vector2(SOLD_GUIDE_X - 6 - EMPORIUM_X, 36)
	_emporium_btn.clip_text = true
	_emporium_btn.add_theme_font_size_override("font_size", 14)
	_emporium_btn.visible = false
	_emporium_btn.tooltip_text = "The Needless Complexity Emporium: spend Harry Berries on lasting buffs."
	_emporium_btn.pressed.connect(func(): game_menu.open_prestige("shop"))
	add_child(_emporium_btn)
	guide_btn = UITheme.button("GUIDE  [F1]")
	guide_btn.name = "GuideButton"
	guide_btn.position = Vector2(GUIDE_X, 57)
	guide_btn.size = Vector2(MENU_X - 6 - GUIDE_X, 36)
	guide_btn.add_theme_font_size_override("font_size", 15)
	guide_btn.tooltip_text = "The guide: how everything works, every lane, set, fuel and mutant (F1)"
	guide_btn.pressed.connect(open_guide)
	add_child(guide_btn)
	menu_btn = UITheme.button("MENU  [ESC]")
	menu_btn.name = "MenuButton"
	menu_btn.tooltip_text = "Settings, balance, the flamethrower sheet (also Tab or C), main menu, quit (Esc)"
	menu_btn.position = Vector2(MENU_X, 57)
	menu_btn.size = Vector2(HUB_RIGHT - MENU_X, 36)
	menu_btn.add_theme_font_size_override("font_size", 15)
	menu_btn.clip_text = true
	menu_btn.pressed.connect(open_menu)
	add_child(menu_btn)

	_toasts = VBoxContainer.new()
	_toasts.name = "Toasts"
	_toasts.position = Vector2(20, 520)
	_toasts.size = Vector2(1232, 180)
	_toasts.custom_minimum_size = Vector2(1232, 180)
	_toasts.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_toasts.alignment = BoxContainer.ALIGNMENT_END
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toasts)

	game_menu = (load("res://scenes/ui/game_menu.tscn") as PackedScene).instantiate()
	add_child(game_menu)

	GameState.changed.connect(_refresh)
	GameState.wallet_changed.connect(_refresh)            # v0.8.3
	GameState.kitchen_changed.connect(_refresh)
	GameState.ticked.connect(_refresh)
	GameState.notify.connect(toast)
	GameState.changed.connect(_refresh_tabs)              # v0.9.20
	GameState.changed.connect(_show_finished)             # v0.9.90
	GameState.kitchen_changed.connect(_refresh_tabs)
	_refresh_tabs()
	_refresh()
	_fit()
	_welcome()


## v0.9.56: a bigger screen shows more. Everything keeps its size; the tabs and the cat counter take the
## room (the header's right end, the row's end and the counter move right with the edge).
var _dx := 0.0
var _dy := 0.0
var _toast_dy := 0.0


func _on_screen(_s = null) -> void:
	_fit()


func _on_eb_told(_t: String) -> void:
	Sfx.play("meow", -4.0)


func _fit() -> void:
	var s := Settings.screen_size()
	_dx = maxf(0.0, s.x - 1280.0)
	_dy = maxf(0.0, s.y - 720.0)
	if _tabs == null or guide_btn == null:
		return
	_go.position = Vector2(HUB_RIGHT - GO_WIDTH + _dx, 2)
	_go_line.position = Vector2(HUB_RIGHT - GO_LINE_WIDTH + _dx, GO_LINE_Y)
	_go_line.size = Vector2(GO_LINE_WIDTH, GO_LINE_H)
	_hold_btn.position = Vector2(HUB_RIGHT - GO_WIDTH - 150.0 + _dx, 2)
	_tabs.size = Vector2(1264 + _dx, 656 + _dy)
	_emporium_btn.position = Vector2(EMPORIUM_X + _dx, 57)
	if not is_equal_approx(_toasts.custom_minimum_size.x, 1232 + _dx) or not is_equal_approx(_toast_dy, _dy):
		_toast_dy = _dy
		_toasts.custom_minimum_size = Vector2(1232 + _dx, 180)
		_toasts.position = Vector2(20, 520 + _dy)
		_toasts.size = Vector2(1232 + _dx, 180)
	_lay_row_end()
	for i in _tabs.get_tab_count():
		var tab := _tabs.get_tab_control(i)
		if tab != null:
			Fit.apply(tab, Fit.BASE_TAB, WIDE_BASE_TAB + Vector2(_dx, _dy))
	_refresh_tabs()


func show_tab(i: int) -> void:
	if i >= 0 and i < GameState.TAB_ORDER.size():
		GameState.open_tab(String(GameState.TAB_ORDER[i]))     # v0.9.20: a link into a tab opens it for good
		_refresh_tabs()
	_tabs.current_tab = i


## v0.9.20: the tabs open in order with what you've done; a line beside them says what opens the next.
var _first_hour: Label
var _emporium_btn: Button
var guide_btn: Button
var menu_btn: Button


## v0.9.36: the row's end. Before a truck is sold, GUIDE and MENU share it; after, the EMPORIUM
## takes the first third and the two move right, so nothing lies over the tabs.
func _lay_row_end() -> void:
	var sold := _emporium_btn != null and _emporium_btn.visible
	var bar_right := 0.0
	if _tabs != null:
		var tb := _tabs.get_tab_bar()
		for i in _tabs.get_tab_count():
			if not _tabs.is_tab_hidden(i):
				bar_right = maxf(bar_right, _tabs.position.x + tb.get_tab_rect(i).end.x)
	var min_x := bar_right + 12.0
	var ex := maxf(EMPORIUM_X + _dx, min_x)
	if _emporium_btn != null:
		_emporium_btn.position = Vector2(ex, 57)
	var gx := maxf((SOLD_GUIDE_X if sold else GUIDE_X) + _dx, (ex + _emporium_btn.size.x + 6.0) if sold else min_x)
	var mx := maxf((SOLD_MENU_X if sold else MENU_X) + _dx, gx + 120.0)
	guide_btn.position = Vector2(gx, 57)
	guide_btn.size = Vector2(maxf(80.0, mx - 6 - gx), 36)
	menu_btn.position = Vector2(mx, 57)
	menu_btn.size = Vector2(maxf(90.0, HUB_RIGHT + _dx - mx), 36)


## Where the row's end starts (the hint beside the tabs stops short of it).
func row_end_x() -> float:
	return (_emporium_btn.position.x if (_emporium_btn != null and _emporium_btn.visible) else guide_btn.position.x)


func _refresh_tabs() -> void:
	var any_hidden := false
	for i in GameState.TAB_ORDER.size():
		var hidden := not GameState.tab_open(String(GameState.TAB_ORDER[i]))
		if _tabs.is_tab_hidden(i) != hidden:
			_tabs.set_tab_hidden(i, hidden)
		any_hidden = any_hidden or hidden
	if _tabs.is_tab_hidden(_tabs.current_tab):
		_tabs.current_tab = TAB_LOADOUT
	if _first_hour == null:
		_first_hour = UITheme.label("", 12, UITheme.ACCENT)
		_first_hour.name = "FirstHour"
		_first_hour.clip_text = true
		_first_hour.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_first_hour.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_first_hour.mouse_filter = Control.MOUSE_FILTER_PASS
		add_child(_first_hour)
	if _emporium_btn:
		_emporium_btn.visible = not GameState.legacy.is_empty()
		_emporium_btn.text = "EMPORIUM  %d" % GameState.berries() if GameState.berries() > 0 else "EMPORIUM"
		_lay_row_end()
	var nxt := GameState.next_tab_to_open()
	_first_hour.visible = nxt != ""
	if nxt != "":
		var hint: Array = GameState.TAB_HINTS.get(nxt, ["", ""])
		_first_hour.text = String(hint[0])
		_first_hour.tooltip_text = String(hint[1]) + "\n\nThe Smokehouse's tabs open in order with what you do: CRAFT at your first run that gets out, PRODUCTION at your first raw meat, REFINE at threat %d or your first Mutated part, CREW at your first hire, the SHOWROOM at threat 6, 8-BALL with the 8-Ball." % int(Balance.TIER_UNLOCK[2])
		var bar := _tabs.get_tab_bar()
		var right := 0.0
		for i in _tabs.get_tab_count():
			if not _tabs.is_tab_hidden(i):
				right = maxf(right, bar.get_tab_rect(i).end.x)
		var x := 8.0 + right + 26.0
		_first_hour.position = Vector2(x, 57)
		_first_hour.size = Vector2(maxf(40.0, row_end_x() - 10.0 - x), 34)


## v0.7.7: the Magic 8-Ball counts down while you're in the Smokehouse with no menu open, then
## starts a Shoggoth run at the turf of the faction with the lowest reputation.
func _process(delta: float) -> void:
	if not GameState.eightball_on() or GameState.gauntlet_armed:
		_eb_t = GameState.eightball_delay()
		return
	if game_menu.visible or eb_hold or eb_waiting():
		return
	if GameState.eightball_waits_for_build():      # v0.9.98: a truck's first run waits for a build
		_eb_t = GameState.eightball_delay()
		return
	var before := int(ceil(_eb_t))
	_eb_t -= delta
	if int(ceil(_eb_t)) != before:
		_refresh()
	if _eb_t <= 0.0:
		_eb_go()


## v0.9.38: the countdown waits while you type (a custom order's name, a loadout's, a filter) or have a
## drop-down list open. (Only the menu used to pause it.)
func eb_waiting() -> bool:
	if not is_inside_tree():
		return false
	var vp := get_viewport()
	if vp == null:
		return false
	var fo := vp.gui_get_focus_owner()
	if fo is LineEdit or fo is TextEdit:
		return true
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):     # v0.9.94: mid-click, or dragging a slider or a scroll bar
		return true
	for w in vp.get_embedded_subwindows():
		# v0.9.79: not a tooltip. The engine shows one as a pop-up too, so the pointer resting on anything with a
		# tooltip (most of the hub) held the 8-Ball for as long as it stayed there.
		if w is Popup and w.visible and not _is_tooltip(w):
			return true
	return false


## The engine's tooltip pop-up: a PopupPanel themed "TooltipPanel", that takes no focus and lets the pointer through.
static func _is_tooltip(w: Window) -> bool:
	return w is PopupPanel and ((w as PopupPanel).theme_type_variation == &"TooltipPanel"
		or (w.get_flag(Window.FLAG_NO_FOCUS) and w.get_flag(Window.FLAG_MOUSE_PASSTHROUGH)))


## The 8-Ball's next run, now (the countdown's end, or FIGHT pressed while it counts).
func _eb_go() -> void:
	_eb_t = GameState.eightball_delay()
	if GameState.eightball_start() == "":          # v0.8.4: nothing to do (it switched itself off)
		_refresh()
		return
	_on_go()


## v0.9.38: FIGHT. A message the 8-Ball left is cleared by the first click. While the 8-Ball counts down
## the click is GO NOW (its run, its Shoggoth); with the 8-Ball off, held, or the Gauntlet armed it's your run.
func _go_pressed() -> void:
	if GameState.eb_notice != "":
		GameState.clear_eb_notice()
		_refresh()
		return
	if GameState.eightball_on() and not eb_hold and not GameState.gauntlet_armed:
		_eb_go()
		return
	_on_go()


## B switches the 8-Ball on and off (once it's hired).
func toggle_eightball() -> void:
	if GameState.eightball.is_empty():
		toast("No Magic 8-Ball yet: hire one on the 8-BALL tab", UITheme.TEXT_DIM)
		return
	GameState.set_eightball(not GameState.eightball_on())
	_eb_t = GameState.eightball_delay()
	eb_hold = false
	toast(("Magic 8-Ball on: next run at %s (B stops it)" % WorldDB.DESTINATIONS[GameState.eightball_dest()]["name"]) if GameState.eightball_on() else "Magic 8-Ball off",
		UITheme.ACCENT if GameState.eightball_on() else UITheme.TEXT)
	_refresh()


## v0.7.11: the Showroom, on an ad (the Map tab's 8-Ball order links here).
func showroom_ad(id: String) -> void:
	if id.begins_with("cat_kit_"):
		crew_cat(int(id.trim_prefix("cat_kit_")))
		return
	show_tab(TAB_SHOWROOM)
	showroom_tab.show_ad(id)


## v0.12.1: jump straight to a Crew cat's kit & telemetry page.
func crew_cat(cid: int) -> void:
	show_tab(TAB_CREW)
	if crew_tab != null:
		crew_tab.sel_id = cid
		crew_tab.show_view("kit")


## v0.7.9: a CRAFT page (from the Showroom's links); EXOTICS can name the fuel.
func craft_page(p: String, fuel := "") -> void:
	show_tab(TAB_CRAFT)
	if fuel != "" and FuelDB.FUELS.has(fuel):
		craft_tab.exo_fuel = fuel
		craft_tab.exo_slot = ""
	craft_tab.show_page(p)


## v0.7.7: the REFINE tab, on a part.
func refine(uid: int) -> void:
	show_tab(TAB_REFINE)
	refine_tab.pick(uid)


func _refresh() -> void:
	if not is_inside_tree():
		return
	# v0.6.2: big amounts are shortened (210K) so the row stays clear of the FIGHT button;
	# the exact amount is in each tooltip
	var c := int(GameState.cash)
	_res_labels["cash"].text = UITheme.money(c) if absi(c) < 10000 else UITheme.SPRINKLE_MARK + UITheme.compact(c)
	_res_labels["cash"].tooltip_text = "%s: %s" % [CURRENCY_NAMES["cash"], UITheme.grouped(c)]
	for m in WorldDB.MAT_ORDER:
		var v := int(GameState.mats[m])
		_res_labels[m].text = UITheme.compact(v)
		_res_labels[m].tooltip_text = "%s: %s (storage %s)" % [WorldDB.MATERIALS[m]["name"], UITheme.grouped(v), UITheme.grouped(GameState.mat_cap())]
		_res_labels[m].add_theme_color_override("font_color",
			UITheme.BAD if v >= GameState.mat_cap() else Color(WorldDB.MATERIALS[m]["color"]))
	_crew_news()
	var go_text := ("GAUNTLET: " if GameState.gauntlet_armed else "FIGHT: ") + String(WorldDB.DESTINATIONS[GameState.destination]["name"]).to_upper()
	var st := GameState.start_threat(GameState.destination)
	if st > 0 and not GameState.gauntlet_armed:
		go_text += " @%d" % st                  # v0.7.7: the START THREAT dial
	if GameState.eightball_on() and not GameState.gauntlet_armed:
		# v0.7.7: the Magic 8-Ball's countdown
		go_text = "8-BALL: %s IN %d" % [String(WorldDB.DESTINATIONS[GameState.eightball_dest_cached()]["name"]).to_upper(), int(ceil(_eb_t))]     # v0.8.6: cached
		if eb_hold:
			go_text = "HELD. " + ("GAUNTLET: " if GameState.gauntlet_armed else "FIGHT: ") + String(WorldDB.DESTINATIONS[GameState.destination]["name"]).to_upper()
		elif eb_waiting():
			go_text = "8-BALL WAITS: YOU'RE BUSY"
		elif GameState.eightball_waits_for_build():
			go_text = "8-BALL WAITS FOR A BUILD (PRESS TO GO NOW)"
	if GameState.eightball_on() and GameState.gauntlet_armed:
		go_text = "GAUNTLET (8-BALL WAITS): " + String(WorldDB.DESTINATIONS[GameState.destination]["name"]).to_upper()
	if _hold_btn:
		_hold_btn.visible = GameState.eightball_on()
		_hold_btn.text = "RESUME 8-BALL" if eb_hold else "HOLD 8-BALL"
		_hold_btn.modulate = Color(1.25, 1.1, 0.6) if eb_hold else Color.WHITE
		_hold_btn.tooltip_text = "The 8-Ball's countdown is held: FIGHT starts your own run. Click to let it go on." if eb_hold \
			else "Hold the 8-Ball's countdown (it also waits while you type or have a list open). While it counts, FIGHT is GO NOW."
	var notice := GameState.eb_notice
	if notice != "":
		go_text = "! " + notice.replace("The Magic 8-Ball ", "8-BALL ").replace("Magic 8-Ball: ", "").to_upper()
	_go.icon = Art.frame_texture("icon_shoggoth" if GameState.remote_on or GameState.eightball_on() else "icon_flame")     # v0.7.3: the Shoggoth will drive (Map tab)
	_go.modulate = Color(1.3, 1.15, 0.6) if notice != "" else Color.WHITE
	_go.tooltip_text = (notice + "\n(Click to clear this message.)") if notice != "" else ("Shoggoth Remote Control is on: it drives the pig and eats 1 cut of meat in 5 (8-BALL tab to change it; [R] in the run hands the controls back)." if GameState.remote_on
		else "Start the run (the Map tab picks where; the 8-BALL tab can hand the pig to the Shoggoth).")
	if _go.text != go_text:
		_go.text = go_text
		UITheme.fit_button_text(_go, GO_WIDTH, UITheme.SIZE_NORMAL, 11)
	# v0.9.89 (B1): the line under it. A Gauntlet run is its own thing, and a message from the 8-Ball is on the button.
	var line := "" if GameState.gauntlet_armed else GameState.fight_line()
	if _go_line.text != line:
		_go_line.text = line
		var font := _go_line.get_theme_font("font")
		var fs := GO_LINE_FONT
		while fs > 11 and font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > GO_LINE_WIDTH:
			fs -= 1
		_go_line.add_theme_font_size_override("font_size", fs)
		_go_line.size = Vector2(GO_LINE_WIDTH, GO_LINE_H)      # (a Label grows with its font and does not shrink back: it would lie over the tabs)
		_go_line.tooltip_text = "" if line == "" else "%s\n%s" % [line, "Where the 8-Ball flies next, and what for." if GameState.eightball_on()
			else "The 8-Ball is off: this is where it would fly, and what for."]


## v0.7.0: a toast for every cat back from a trip (also ones that came home while the game
## was closed or you were out fighting), and the CREW tab's title counts unread reports.
func _crew_news() -> void:
	for e in GameState.crew_news():
		var rep: Dictionary = e["report"]
		var where := String(WorldDB.DESTINATIONS.get(rep.get("dest", ""), {}).get("name", "the wastes"))
		if bool(rep.get("ok", true)):
			toast("%s finished %s (T%d): %s" % [e["name"], where, int(rep.get("threat", 0)), GameState.crew_report_brief(rep)], UITheme.GOOD)
		else:
			toast("%s roasted at %s (T%d): %s" % [e["name"], where, int(rep.get("threat", 0)), GameState.crew_report_brief(rep)], UITheme.BAD)
	var live_n: int = int(GameState.crew_sim.active_count()) if GameState.crew_sim != null else 0
	var unseen: int = GameState.crew_unseen()
	var badge: int = live_n if live_n > 0 else unseen
	var title := "CREW" if badge == 0 else "CREW (%d)" % badge
	if _tabs.get_tab_title(TAB_CREW) != title:
		_tabs.set_tab_title(TAB_CREW, title)
		_lay_row_end()
	var cat_alert := GameState.gold_left() > 0.0 or GameState.five_kept() != "" or (not GameState.cat_queue.is_empty() and String(WorldDB.CATS[GameState.cat_queue[0]]["pays"][0][0]) == "choice")
	var cat_title := "CATS (!)" if cat_alert else "CATS"
	if _tabs.get_tab_title(TAB_CATS) != cat_title:
		_tabs.set_tab_title(TAB_CATS, cat_title)
		_lay_row_end()


func toast(text: String, color: Color = UITheme.TEXT) -> void:
	var l := UITheme.label(text.to_upper(), UITheme.SIZE_SMALL, color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART           # v0.9.8: a long message wraps
	_toasts.add_child(l)
	while _toasts.get_child_count() > 6:
		var old := _toasts.get_child(0)
		_toasts.remove_child(old)      # remove now: queue_free alone keeps it counted this frame
		old.queue_free()
	var tw := l.create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(l.queue_free)


# ----------------------------------------------------------------------- v0.9.90: MY BUILD IS FINISHED
## Career Progression Survey E2: a card that says so, with the hours the build took and its best threat. It stays
## until it is closed and stops nothing (the 8-Ball keeps flying behind it).
var _fin_card: PanelContainer

func _show_finished() -> void:
	if GameState.finished_cards.is_empty() or is_instance_valid(_fin_card):
		return
	var c: Dictionary = GameState.finished_cards.pop_front()
	_fin_card = PanelContainer.new()
	_fin_card.name = "FinishedCard"
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_fin_card.add_child(box)
	box.add_child(UITheme.label("MY BUILD IS FINISHED", UITheme.SIZE_BIG, UITheme.GOOD))
	box.add_child(UITheme.label(String(c.get("product", "")).to_upper(), UITheme.SIZE_NORMAL, UITheme.TEXT))
	box.add_child(UITheme.label("%s HOURS SINCE IT BECAME MY BUILD  ·  BEST THREAT %d  ·  RUN %d" % [String.num(float(c.get("hours", 0.0)), 1), int(c.get("best", 0)), int(c.get("runs", 0))],
		UITheme.SIZE_SMALL, UITheme.ACCENT))
	var nxt := String(c.get("next", ""))
	box.add_child(UITheme.label(("THE 8-BALL WORKS %s NEXT." % nxt.to_upper()) if nxt != "" else "NOTHING BELOW IT ON THE LIST: THE 8-BALL FLIES IT FOR DEPTH.", UITheme.SIZE_SMALL, UITheme.TEXT))
	if int(c.get("berries", 0)) > 0:           # v0.9.93: the first finish of a build pays Harry Berries
		var bl := UITheme.label("+%d HARRY BERRIES: THE FIRST TIME THIS BUILD IS FINISHED. SPEND THEM AT THE EMPORIUM." % int(c["berries"]), UITheme.SIZE_SMALL, UITheme.ACCENT)
		bl.name = "FinishedBerries"
		box.add_child(bl)
	box.add_child(UITheme.label("THE KIT IS SAVED AS A LOADOUT, AND THE JOURNAL HAS THE DAY.", UITheme.SIZE_SMALL, UITheme.TEXT))
	var ok := UITheme.button("CLOSE")
	ok.name = "FinishedClose"
	ok.size_flags_horizontal = Control.SIZE_SHRINK_END
	ok.pressed.connect(func():
		if is_instance_valid(_fin_card):
			_fin_card.queue_free()
			_fin_card = null
		_show_finished.call_deferred())
	box.add_child(ok)
	add_child(_fin_card)
	_fin_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_fin_card.position.y = 110.0


func _welcome() -> void:
	_show_finished()
	var r := GameState.last_run
	for note in GameState.load_notes:          # v0.9.7: e.g. an old save's tank mods were scrapped
		toast(String(note), UITheme.ACCENT)
	GameState.load_notes = []
	if GameState.sales_today >= 1.0:
		toast("Truck sales while you were away: " + UITheme.money(GameState.sales_today), UITheme.CASH)
		GameState.sales_today = 0.0
	if GameState.smoked_away > 0:
		toast("The smoker kept going while you were away: %d cuts smoked." % GameState.smoked_away, UITheme.GOOD)
		GameState.smoked_away = 0
	if r.is_empty():
		if int(GameState.stats["runs"]) == 0:
			toast("Welcome! FIGHT at the Outskirts, start the truck while you're comfortable, and bring the meat home. The other tabs open as you go.", UITheme.ACCENT)   # v0.9.20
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


func open_menu() -> void:
	game_menu.guide_page = guide_page()
	game_menu.open("hub", "THE SMOKEHOUSE  ·  SAVE SLOT %d" % GameState.slot)


func open_status() -> void:
	game_menu.open_status_only()


func _unhandled_input(event: InputEvent) -> void:
	if game_menu.visible:
		return
	if event.is_action_pressed("pause"):
		open_menu()
		get_viewport().set_input_as_handled()


## v0.6.10: the status sheet key is caught before the GUI, because Tab is also Godot's "next
## control" key: once a tab or button had focus, Tab moved the focus instead of opening the
## sheet. (Not while typing a loadout name, where C is just a letter.)
func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventKey) and event.is_pressed():
		GameState.away_touch()                # v0.9.38: you're here (the 8-BALL tab's "while you were away")
	if not game_menu.visible and event.is_action_pressed("eightball"):
		var fo := get_viewport().gui_get_focus_owner()
		if not (fo is LineEdit or fo is TextEdit):
			toggle_eightball()
			get_viewport().set_input_as_handled()
			return
	if not game_menu.visible and event.is_action_pressed("guide"):
		open_guide()
		get_viewport().set_input_as_handled()
		return
	if game_menu.visible or not event.is_action_pressed("status"):
		return
	var f := get_viewport().gui_get_focus_owner()
	if f is LineEdit or f is TextEdit:
		return
	open_status()
	get_viewport().set_input_as_handled()


## v0.7.4: the guide, on the page for the tab you're on.
func open_guide() -> void:
	game_menu.open_guide_only(guide_page())


func guide_page() -> String:
	var pages := ["parts", "smokehouse", "smokehouse", "fuels", "smokehouse", "places", "cats", "cats", "showroom", "automation"]
	var i := _tabs.current_tab
	return pages[i] if i >= 0 and i < pages.size() else ""


func _on_go() -> void:
	Sfx.play("extract_start", -8.0, 0.0)
	GameState.prepare_run()
	get_tree().change_scene_to_file("res://scenes/run.tscn")
