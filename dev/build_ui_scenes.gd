extends Node
## Two jobs:
##
## 1. `-- theme` (safe, run it any time): re-saves assets/ui/ui_theme.tres, the
##    editor preview of the UI theme, after you swap UI art in the manifest.
##    The game itself always builds the theme from the manifest at runtime.
##      godot --headless --path . res://dev/build_ui_scenes.tscn -- theme
##
## 2. `-- force` (one-off, kept for reference): the generator that first wrote
##    the menu scenes below. The scenes are now the source of truth: edit them
##    in the editor, and DON'T run this unless you want to throw those edits away.
##      godot --headless --path . res://dev/build_ui_scenes.tscn -- force
##
##   scenes/ui/settings_panel.tscn
##   scenes/ui/flamethrower_status.tscn
##   scenes/ui/game_menu.tscn
##   scenes/main_menu.tscn

var root: Node
var th: Theme


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if not "force" in args and not "theme" in args:
		print("build_ui_scenes: pass `-- theme` to re-save the theme preview, or `-- force` to overwrite the menu scenes")
		get_tree().quit()
		return
	DirAccess.make_dir_recursive_absolute("res://assets/ui")
	var err := ResourceSaver.save(UITheme.get_theme(), "res://assets/ui/ui_theme.tres")
	print("res://assets/ui/ui_theme.tres ", err)
	if not "force" in args:
		get_tree().quit()
		return
	DirAccess.make_dir_recursive_absolute("res://scenes/ui")
	th = load("res://assets/ui/ui_theme.tres")
	_save(_settings_panel(), "res://scenes/ui/settings_panel.tscn")
	_save(_status(), "res://scenes/ui/flamethrower_status.tscn")
	_save(_game_menu(), "res://scenes/ui/game_menu.tscn")
	_save(_main_menu(), "res://scenes/main_menu.tscn")
	get_tree().quit()


func _save(r: Node, path: String) -> void:
	var ps := PackedScene.new()
	var err := ps.pack(r)
	if err == OK:
		err = ResourceSaver.save(ps, path)
	print(path, " ", err)
	r.free()


# ------------------------------------------------------------------ helpers
func _add(parent: Node, child: Node, node_name: String, unique := false) -> Node:
	child.name = node_name
	parent.add_child(child)
	child.owner = root
	if unique:
		child.unique_name_in_owner = true
	return child


func _instance(parent: Node, path: String, node_name: String, unique := true) -> Node:
	var n: Node = (load(path) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	return _add(parent, n, node_name, unique)


func _label(text: String, size := UITheme.SIZE_NORMAL, color := UITheme.TEXT) -> Label:
	return UITheme.label(text, size, color)


func _button(text: String, icon := "", height := 46) -> Button:
	var b := Button.new()
	b.text = text
	if icon != "":
		b.icon = Art.frame_texture(icon)
		b.expand_icon = true
	b.custom_minimum_size = Vector2(0, height)
	b.focus_mode = Control.FOCUS_ALL
	return b


func _full(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


func _dim(parent: Node, a: float) -> void:
	var d := ColorRect.new()
	d.color = Color(0.03, 0.02, 0.02, a)
	_add(parent, d, "Dim")
	_full(d)


# ------------------------------------------------------------------ scenes
func _settings_panel() -> Node:
	var p := PanelContainer.new()
	root = p
	p.name = "SettingsPanel"
	p.theme = th
	p.custom_minimum_size = Vector2(560, 0)
	p.set_script(load("res://scripts/ui/settings_panel.gd"))
	var box: VBoxContainer = _add(p, VBoxContainer.new(), "Box")
	box.add_theme_constant_override("separation", 14)
	var t: Label = _add(box, _label("SETTINGS", UITheme.SIZE_BIG, UITheme.ACCENT), "Title")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var row: HBoxContainer = _add(box, HBoxContainer.new(), "VolumeRow")
	row.add_theme_constant_override("separation", 12)
	var vl: Label = _add(row, _label("VOLUME"), "VolumeLabel")
	vl.custom_minimum_size = Vector2(150, 0)
	var sl := HSlider.new()
	sl.min_value = 0
	sl.max_value = 100
	sl.step = 5
	sl.value = 80
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sl.custom_minimum_size = Vector2(0, 26)
	_add(row, sl, "VolumeSlider", true)
	var vv: Label = _add(row, _label("80%"), "VolumeValue", true)
	vv.custom_minimum_size = Vector2(70, 0)
	vv.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for pair in [["FullscreenCheck", "FULLSCREEN"], ["ShakeCheck", "SCREEN SHAKE"], ["NumbersCheck", "DAMAGE NUMBERS"]]:
		var cb := CheckButton.new()
		cb.text = pair[1]
		cb.focus_mode = Control.FOCUS_ALL
		cb.custom_minimum_size = Vector2(0, 44)
		_add(box, cb, pair[0], true)
	var hint: Label = _add(box, _label("SETTINGS ARE KEPT WHEN YOU START A NEW GAME.", UITheme.SIZE_SMALL, UITheme.TEXT_DIM), "Hint")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add(box, _button("BACK"), "BackButton", true)
	return p


func _status() -> Node:
	var r := Control.new()
	root = r
	r.name = "FlamethrowerStatus"
	r.theme = th
	_full(r)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	r.set_script(load("res://scripts/ui/flamethrower_status.gd"))
	_dim(r, 0.85)
	var frame: PanelContainer = _add(r, PanelContainer.new(), "Frame")
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
	var lay: VBoxContainer = _add(frame, VBoxContainer.new(), "Layout")
	lay.add_theme_constant_override("separation", 10)
	var head: HBoxContainer = _add(lay, HBoxContainer.new(), "Header")
	head.add_theme_constant_override("separation", 10)
	_add(head, UITheme.icon_rect("icon_flame", 36), "Icon")
	_add(head, _label("FLAMETHROWER STATUS", UITheme.SIZE_BIG, UITheme.ACCENT), "Title")
	var sm: Label = _add(head, _label("PEAK DPS 0  ·  1 TANK", UITheme.SIZE_SMALL, UITheme.TEXT_DIM), "Summary", true)
	sm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sm.clip_text = true
	var cb := _button("CLOSE  [TAB]", "", 40)
	cb.custom_minimum_size = Vector2(190, 40)
	_add(head, cb, "CloseButton", true)
	var cols: HBoxContainer = _add(lay, HBoxContainer.new(), "Columns")
	cols.add_theme_constant_override("separation", 16)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var left: VBoxContainer = _add(cols, VBoxContainer.new(), "PartsColumn")
	left.custom_minimum_size = Vector2(370, 0)
	left.add_theme_constant_override("separation", 8)
	_add(left, _label("THE RIG", UITheme.SIZE_NORMAL, UITheme.ACCENT), "PartsTitle")
	var rf := Panel.new()
	rf.custom_minimum_size = Vector2(370, 190)
	rf.clip_contents = true
	rf.add_theme_stylebox_override("panel", UITheme.tex_box("ui_inset", 4, 4))
	_add(left, rf, "RigFrame", true)
	var holder := Node2D.new()
	holder.position = Vector2(160, 178)
	_add(rf, holder, "RigHolder", true)
	var ps := ScrollContainer.new()
	ps.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ps.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_add(left, ps, "PartsScroll")
	var pl := VBoxContainer.new()
	pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pl.add_theme_constant_override("separation", 6)
	_add(ps, pl, "PartList", true)

	var mid: VBoxContainer = _add(cols, VBoxContainer.new(), "StatsColumn")
	mid.custom_minimum_size = Vector2(430, 0)
	mid.add_theme_constant_override("separation", 8)
	_add(mid, _label("CORE STATS", UITheme.SIZE_NORMAL, UITheme.ACCENT), "CoreTitle")
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	_add(mid, grid, "CoreGrid", true)
	_add(mid, _label("TANKS", UITheme.SIZE_NORMAL, UITheme.ACCENT), "TanksTitle")
	var ts := ScrollContainer.new()
	ts.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ts.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_add(mid, ts, "TankScroll")
	var tl := VBoxContainer.new()
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.add_theme_constant_override("separation", 12)
	_add(ts, tl, "TankList", true)

	var right: VBoxContainer = _add(cols, VBoxContainer.new(), "EffectsColumn")
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	_add(right, _label("EFFECTS & SETS", UITheme.SIZE_NORMAL, UITheme.ACCENT), "EffectsTitle")
	var es := ScrollContainer.new()
	es.size_flags_vertical = Control.SIZE_EXPAND_FILL
	es.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_add(right, es, "EffectScroll")
	var et := RichTextLabel.new()
	et.bbcode_enabled = true
	et.fit_content = true
	et.scroll_active = false
	et.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_add(es, et, "EffectText", true)
	_add(right, _label("ARMOR", UITheme.SIZE_NORMAL, UITheme.ACCENT), "ArmorTitle")
	var at := RichTextLabel.new()
	at.bbcode_enabled = true
	at.fit_content = true
	at.scroll_active = false
	_add(right, at, "ArmorText", true)
	return r


func _game_menu() -> Node:
	var r := Control.new()
	root = r
	r.name = "GameMenu"
	r.theme = th
	_full(r)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	r.set_script(load("res://scripts/ui/game_menu.gd"))
	_dim(r, 0.6)
	var c: CenterContainer = _add(r, CenterContainer.new(), "Center")
	_full(c)
	var mp := PanelContainer.new()
	mp.custom_minimum_size = Vector2(480, 0)
	_add(c, mp, "MenuPanel", true)
	var box: VBoxContainer = _add(mp, VBoxContainer.new(), "Box")
	box.add_theme_constant_override("separation", 12)
	var h: Label = _add(box, _label("MENU", UITheme.SIZE_HUGE, UITheme.ACCENT), "Heading", true)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sh: Label = _add(box, _label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM), "Subheading", true)
	sh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add(box, _button("RESUME", "icon_flame", 52), "ResumeButton", true)
	_add(box, _button("FLAMETHROWER STATUS  [TAB]", "icon_nozzle"), "StatusButton", true)
	_add(box, _button("SETTINGS"), "SettingsButton", true)
	_add(box, _button("ABANDON RUN (COUNTS AS A DEATH)"), "AbandonButton", true)
	_add(box, _button("SAVE & MAIN MENU"), "MainMenuButton", true)
	_add(box, _button("SAVE & QUIT GAME"), "QuitButton", true)
	var sp: Control = _instance(c, "res://scenes/ui/settings_panel.tscn", "Settings")
	sp.visible = false
	var st: Control = _instance(r, "res://scenes/ui/flamethrower_status.tscn", "Status")
	st.visible = false
	return r


func _main_menu() -> Node:
	var r := Control.new()
	root = r
	r.name = "MainMenu"
	r.theme = th
	_full(r)
	r.set_script(load("res://scripts/ui/main_menu.gd"))
	var bg := TextureRect.new()
	bg.texture = Art.texture("bg_wasteland")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.55, 0.45, 0.45)
	_add(r, bg, "Background", true)
	_full(bg)
	var stage := Node2D.new()
	stage.position = Vector2(300, 640)
	stage.scale = Vector2(2.0, 2.0)
	_add(r, stage, "PigStage", true)

	var tb := VBoxContainer.new()
	tb.position = Vector2(560, 80)
	tb.custom_minimum_size = Vector2(680, 0)
	_add(r, tb, "TitleBox", true)
	for pair in [["TitleTop", "MALEVOLENT", UITheme.HOT], ["TitleBottom", "MEAT MASTER", UITheme.ACCENT]]:
		var l := _label(pair[1], 80, pair[2])
		l.add_theme_constant_override("outline_size", 18)
		l.add_theme_constant_override("shadow_offset_x", 6)
		l.add_theme_constant_override("shadow_offset_y", 6)
		_add(tb, l, pair[0])
	_add(tb, _label("ROAST THE HORDE  ·  SAUCE THE MEAT  ·  HIGH-FIVE THE CATS", UITheme.SIZE_NORMAL, UITheme.TEXT), "Tagline")

	var mp := PanelContainer.new()
	mp.position = Vector2(700, 330)
	mp.custom_minimum_size = Vector2(440, 0)
	_add(r, mp, "MenuPanel", true)
	var bx: VBoxContainer = _add(mp, VBoxContainer.new(), "Buttons", true)
	bx.add_theme_constant_override("separation", 12)
	var cont := _button("CONTINUE", "icon_flame", 60)
	cont.add_theme_font_size_override("font_size", UITheme.SIZE_BIG)
	_add(bx, cont, "ContinueButton", true)
	_add(bx, _button("NEW GAME"), "NewGameButton", true)
	_add(bx, _button("SETTINGS"), "SettingsButton", true)
	_add(bx, _button("QUIT"), "QuitButton", true)

	var ss: Label = _add(r, _label("RUNS 0  ·  BEST THREAT 0", UITheme.SIZE_SMALL, UITheme.TEXT_DIM), "SaveSummary", true)
	ss.position = Vector2(560, 636)
	var ft: Label = _add(r, _label("v0.3  ·  PLACEHOLDER ART  ·  SEPARATE SAVE FROM v0.1 AND v0.2", UITheme.SIZE_SMALL, Color("6a5f55")), "Footer")
	ft.position = Vector2(16, 690)

	var cf: Control = _add(r, Control.new(), "ConfirmNewGame", true)
	_full(cf)
	cf.visible = false
	_dim(cf, 0.65)
	var cc: CenterContainer = _add(cf, CenterContainer.new(), "Center")
	_full(cc)
	var cbox: PanelContainer = _add(cc, PanelContainer.new(), "Box")
	cbox.custom_minimum_size = Vector2(600, 0)
	var rows: VBoxContainer = _add(cbox, VBoxContainer.new(), "Rows")
	rows.add_theme_constant_override("separation", 14)
	var q: Label = _add(rows, _label("START A NEW GAME?", UITheme.SIZE_BIG, UITheme.HOT), "Question")
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var d: Label = _add(rows, _label("THIS WIPES YOUR SAVE: STASH, YARD, KITCHEN AND ENERGY SPRINKLES. SETTINGS ARE KEPT.", UITheme.SIZE_SMALL, UITheme.TEXT), "Detail")
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(560, 0)
	var ch: HBoxContainer = _add(rows, HBoxContainer.new(), "Choices")
	ch.alignment = BoxContainer.ALIGNMENT_CENTER
	ch.add_theme_constant_override("separation", 12)
	var y := _button("YES, START OVER")
	y.custom_minimum_size = Vector2(260, 46)
	_add(ch, y, "ConfirmYes", true)
	var n := _button("KEEP MY SAVE")
	n.custom_minimum_size = Vector2(260, 46)
	_add(ch, n, "ConfirmNo", true)

	var sl: Control = _add(r, Control.new(), "SettingsLayer", true)
	_full(sl)
	sl.visible = false
	_dim(sl, 0.65)
	var sc: CenterContainer = _add(sl, CenterContainer.new(), "Center")
	_full(sc)
	_instance(sc, "res://scenes/ui/settings_panel.tscn", "Settings")
	return r
