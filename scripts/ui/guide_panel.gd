class_name GuidePanel
extends Control
## v0.7.4: the in-game guide (the wiki): every page on the left, the page on the right.
## The text comes from Wiki, which writes it from the game's own data, so it always matches
## this build. F1 (anywhere), the Smokehouse's GUIDE button, the Esc menu and the main menu open
## it; Esc, F1 or CLOSE shut it. The same pages are on the download page as WIKI.md.

signal closed

static var last_page := "start"

var _list: VBoxContainer
var _text: RichTextLabel
var _title: Label
var _buttons := {}
var _pages: Array = []
var _bb := {}                        # page id -> BBCode (built on first view)
var current := ""


func _ready() -> void:
	name = "Guide"
	process_mode = Node.PROCESS_MODE_ALWAYS      # opens over a paused run
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # v0.7.10: and the offsets (it had no size on the main menu, so its dim and click-block did nothing)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UITheme.get_theme()
	visible = false
	_build()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(36, 20)
	panel.size = Vector2(1208, 680)
	Fit.overlay.call_deferred(panel, true)       # v0.9.56: a bigger screen shows more of the guide
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	v.add_child(head)
	head.add_child(UITheme.icon_rect("icon_bench", 32))
	_title = UITheme.label("GUIDE", UITheme.SIZE_BIG, UITheme.ACCENT)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	_title.tooltip_text = "Also on the download page: " + Wiki.SITE + "/blob/HEAD/WIKI.md"
	_title.mouse_filter = Control.MOUSE_FILTER_PASS
	_title.clip_text = true
	var close := UITheme.button("CLOSE  [ESC]")
	close.name = "Close"
	close.custom_minimum_size = Vector2(170, 40)
	close.pressed.connect(close_guide)
	head.add_child(close)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	v.add_child(body)
	# v0.9.1: the page list scrolls (with more pages than fit, it stretched the panel off the bottom
	# of the screen and hid the end of every article)
	var lsc := ScrollContainer.new()
	lsc.name = "PageScroll"
	lsc.custom_minimum_size = Vector2(274, 0)
	lsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(lsc)
	_list = VBoxContainer.new()
	_list.name = "Pages"
	_list.custom_minimum_size = Vector2(262, 0)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	lsc.add_child(_list)
	_pages = Wiki.pages()
	for p in _pages:
		var b := UITheme.button(String(p["title"]).to_upper())
		b.name = "page_" + String(p["id"])
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(0, 40)
		b.add_theme_font_size_override("font_size", 16)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.pressed.connect(show_page.bind(String(p["id"])))
		_list.add_child(b)
		_buttons[p["id"]] = b
	var frame := PanelContainer.new()
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("141b20")
	sb.content_margin_left = 14
	sb.content_margin_right = 8
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	frame.add_theme_stylebox_override("panel", sb)
	body.add_child(frame)
	_text = RichTextLabel.new()
	_text.name = "Page"
	_text.bbcode_enabled = true
	_text.scroll_active = true
	_text.selection_enabled = true            # copy a number out of it
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.add_theme_font_size_override("normal_font_size", 17)
	_text.add_theme_color_override("default_color", UITheme.TEXT)
	_text.add_theme_constant_override("table_h_separation", 2)
	_text.add_theme_constant_override("table_v_separation", 2)
	_text.add_theme_constant_override("line_separation", 3)
	frame.add_child(_text)
	UITheme.wire_buttons(self)


## Opens on a page ("" = the last one read this session).
func open(page_id := "") -> void:
	visible = true
	show_page(page_id if page_id != "" and _buttons.has(page_id) else last_page)


func show_page(id: String) -> void:
	if not _buttons.has(id):
		id = "start"
	current = id
	last_page = id
	for k in _buttons:
		(_buttons[k] as Button).set_pressed_no_signal(k == id)
	var sc := _list.get_parent() as ScrollContainer
	if sc:
		sc.ensure_control_visible.call_deferred(_buttons[id])
	if not _bb.has(id):
		for p in _pages:
			if p["id"] == id:
				_bb[id] = Wiki.to_bbcode(String(p["md"]))
	var title := ""
	for p in _pages:
		if p["id"] == id:
			title = String(p["title"])
	_title.text = "GUIDE  ·  " + title.to_upper()
	_text.text = String(_bb.get(id, ""))
	_text.scroll_to_line(0)


func close_guide() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## Page Up / Page Down move through the pages; Esc or F1 closes.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("guide"):
		close_guide()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_PAGEDOWN or event.keycode == KEY_PAGEUP):
		var ids := _pages.map(func(p): return String(p["id"]))
		var i: int = ids.find(current)
		show_page(ids[clampi(i + (1 if event.keycode == KEY_PAGEDOWN else -1), 0, ids.size() - 1)])
		get_viewport().set_input_as_handled()
