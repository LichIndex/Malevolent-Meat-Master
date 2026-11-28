class_name UITheme
extends RefCounted
## Builds the shared scrap-metal UI theme from the manifest's UI skins.
## v0.9.53: the colours are the SCRAP STEEL & COPPER palette (art_src/gui_v0953): background 141b20, panel fill
## 263139, button surface 39464f, rust c4773c, brass e4a65f, text f2e7d1, secondary text aab7be, positive
## 79c8a5, negative e97d6d, disabled 9b7ac8.

const TEXT := Color("f2e7d1")
const TEXT_DIM := Color("aab7be")
const ACCENT := Color("e4a65f")
const HOT := Color("ff6a2a")
const GOOD := Color("79c8a5")
const BAD := Color("e97d6d")
const SHIELD := Color("4fe0ff")
const ARMOR := Color("b5bcc4")
const HEALTH := Color("e8433a")
const CASH := Color("a7e06a")         # Energy Sprinkles (the money currency; "cash" in code)
const SHARDS := Color("7fc4ff")       # Blueprint Shards (the set currency)
const MUTAGEN := Color("c070ff")      # Mutagen (v0.4: the rarest crafting resource)
const SPRINKLE_MARK := "\u25C6"        # ◆, drawn by assets/fonts/sprinkle_mark.ttf when the main font lacks it
const OUTLINE := Color("0c1115")

const SIZE_SMALL := 20
const SIZE_NORMAL := 20
const SIZE_BIG := 30
const SIZE_HUGE := 50

static var _theme: Theme


static func get_theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	var f := Art.font()
	t.default_font = f
	t.default_font_size = SIZE_NORMAL

	# Label
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_outline_color", "Label", OUTLINE)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.6))
	t.set_constant("outline_size", "Label", 6)
	t.set_constant("shadow_offset_x", "Label", 2)
	t.set_constant("shadow_offset_y", "Label", 2)
	t.set_constant("line_spacing", "Label", 2)

	# RichTextLabel
	for fn in ["normal_font", "bold_font", "italics_font", "mono_font"]:
		t.set_font(fn, "RichTextLabel", f)
	for fs in ["normal_font_size", "bold_font_size", "italics_font_size", "mono_font_size"]:
		t.set_font_size(fs, "RichTextLabel", SIZE_NORMAL)
	t.set_color("default_color", "RichTextLabel", TEXT)
	t.set_color("font_outline_color", "RichTextLabel", OUTLINE)
	t.set_constant("outline_size", "RichTextLabel", 4)
	t.set_constant("line_separation", "RichTextLabel", 4)

	# Buttons
	var states := {"normal": "ui_button_normal", "hover": "ui_button_hover", "pressed": "ui_button_pressed",
				   "disabled": "ui_button_disabled", "focus": ""}
	for st in states:
		if states[st] == "":
			var empty := StyleBoxEmpty.new()
			t.set_stylebox(st, "Button", empty)
			continue
		var sb := tex_box(states[st], 10, 6)
		t.set_stylebox(st, "Button", sb)
	t.set_stylebox("hover_pressed", "Button", tex_box("ui_button_pressed", 10, 6))
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", ACCENT)
	t.set_color("font_hover_pressed_color", "Button", ACCENT)
	t.set_color("font_focus_color", "Button", TEXT)
	t.set_color("font_disabled_color", "Button", Color("9b7ac8"))
	t.set_color("font_outline_color", "Button", OUTLINE)
	t.set_constant("outline_size", "Button", 4)
	t.set_constant("h_separation", "Button", 10)
	t.set_constant("icon_max_width", "Button", 30)

	# Panels
	var panel := tex_box("ui_panel", 18, 16)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)

	# Tabs
	var tab_sel := StyleBoxFlat.new()
	tab_sel.bg_color = Color("8f5428")
	tab_sel.border_color = Color("c4773c")
	tab_sel.set_border_width_all(3)
	tab_sel.border_width_bottom = 0
	tab_sel.set_content_margin_all(8)
	var tab_un := tab_sel.duplicate() as StyleBoxFlat
	tab_un.bg_color = Color("263139")
	tab_un.border_color = Color("39464f")
	var tab_hov := tab_sel.duplicate() as StyleBoxFlat
	tab_hov.bg_color = Color("39464f")
	t.set_stylebox("tab_selected", "TabContainer", tab_sel)
	t.set_stylebox("tab_unselected", "TabContainer", tab_un)
	t.set_stylebox("tab_hovered", "TabContainer", tab_hov)
	t.set_stylebox("tab_focus", "TabContainer", StyleBoxEmpty.new())
	# v0.9.8: 12 and 11 (were 16 and 14): the Smokehouse's tab pages are laid out for 1000 x 600, and
	# the frame's border is 7 px, so the pages fit inside it instead of running 6 px over its edge
	t.set_stylebox("panel", "TabContainer", tex_box("ui_panel", 12, 11))
	t.set_color("font_selected_color", "TabContainer", ACCENT)
	t.set_color("font_unselected_color", "TabContainer", TEXT_DIM)
	t.set_color("font_hovered_color", "TabContainer", TEXT)
	t.set_color("font_outline_color", "TabContainer", OUTLINE)
	t.set_constant("outline_size", "TabContainer", 4)
	t.set_font_size("font_size", "TabContainer", SIZE_NORMAL)

	# Scrollbars
	var grab := StyleBoxFlat.new()
	grab.bg_color = Color("c4773c")
	grab.set_corner_radius_all(0)
	grab.set_content_margin_all(5)
	var grab_h := grab.duplicate() as StyleBoxFlat
	grab_h.bg_color = Color("e4a65f")
	var track := StyleBoxFlat.new()
	track.bg_color = Color("141b20")
	track.set_content_margin_all(5)
	for sb_type in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("grabber", sb_type, grab)
		t.set_stylebox("grabber_highlight", sb_type, grab_h)
		t.set_stylebox("grabber_pressed", sb_type, grab_h)
		t.set_stylebox("scroll", sb_type, track)
		t.set_stylebox("scroll_focus", sb_type, track)

	# Check buttons and sliders (settings)
	for cb in ["CheckButton", "CheckBox"]:
		t.set_color("font_color", cb, TEXT)
		t.set_color("font_hover_color", cb, Color.WHITE)
		t.set_color("font_pressed_color", cb, ACCENT)
		t.set_color("font_hover_pressed_color", cb, ACCENT)
		t.set_color("font_focus_color", cb, TEXT)
		t.set_color("font_outline_color", cb, OUTLINE)
		t.set_constant("outline_size", cb, 4)
		t.set_stylebox("normal", cb, tex_box("ui_button_normal", 10, 6))
		t.set_stylebox("hover", cb, tex_box("ui_button_hover", 10, 6))
		t.set_stylebox("pressed", cb, tex_box("ui_button_normal", 10, 6))
		t.set_stylebox("hover_pressed", cb, tex_box("ui_button_hover", 10, 6))
		t.set_stylebox("focus", cb, _focus_box())
	var track_sb := StyleBoxFlat.new()
	track_sb.bg_color = Color("141b20")
	track_sb.border_color = Color("39464f")
	track_sb.set_border_width_all(2)
	track_sb.content_margin_top = 6
	track_sb.content_margin_bottom = 6
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = Color("c4773c")
	fill_sb.content_margin_top = 6
	fill_sb.content_margin_bottom = 6
	var fill_hi := fill_sb.duplicate() as StyleBoxFlat
	fill_hi.bg_color = HOT
	t.set_stylebox("slider", "HSlider", track_sb)
	t.set_stylebox("grabber_area", "HSlider", fill_sb)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill_hi)
	t.set_stylebox("focus", "HSlider", _focus_box())
	t.set_icon("grabber", "HSlider", _grabber_icon(ACCENT))
	t.set_icon("grabber_highlight", "HSlider", _grabber_icon(Color.WHITE))
	t.set_icon("tick", "HSlider", ImageTexture.new())
	t.set_stylebox("focus", "Button", _focus_box())

	# Text fields (v0.4: loadout names, notes, build codes)
	var field := StyleBoxFlat.new()
	field.bg_color = Color("141b20")
	field.border_color = Color("4b5d67")
	field.set_border_width_all(2)
	field.set_content_margin_all(6)
	var field_focus := field.duplicate() as StyleBoxFlat
	field_focus.border_color = ACCENT
	t.set_stylebox("normal", "LineEdit", field)
	t.set_stylebox("focus", "LineEdit", field_focus)
	t.set_stylebox("read_only", "LineEdit", field)
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_color("font_placeholder_color", "LineEdit", Color("6f7c84"))
	t.set_color("caret_color", "LineEdit", ACCENT)
	t.set_color("selection_color", "LineEdit", Color("c4773c"))
	t.set_font("font", "LineEdit", f)
	t.set_font_size("font_size", "LineEdit", SIZE_SMALL)

	# Tooltips
	t.set_stylebox("panel", "TooltipPanel", tex_box("ui_tooltip", 10, 8))
	t.set_color("font_color", "TooltipLabel", TEXT)
	t.set_font("font", "TooltipLabel", f)
	t.set_font_size("font_size", "TooltipLabel", SIZE_SMALL)

	_theme = t
	return t


## Keyboard focus outline (menus are keyboard and gamepad navigable).
static func _focus_box() -> StyleBoxFlat:
	var f := StyleBoxFlat.new()
	f.draw_center = false
	f.border_color = ACCENT
	f.set_border_width_all(2)
	f.set_expand_margin_all(2)
	return f


static func _grabber_icon(c: Color) -> Texture2D:
	var w := 16
	var h := 26
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var hw := (w - 1) * 0.5
	var hh := (h - 1) * 0.5
	for y in h:
		var v_shade := 1.12 - 0.24 * (float(y) / float(h - 1))
		for x in w:
			var dx := absf(float(x) - hw) - (hw - 3.0)
			var dy := absf(float(y) - hh) - (hh - 3.0)
			var dist := Vector2(maxf(dx, 0.0), maxf(dy, 0.0)).length() + minf(maxf(dx, dy), 0.0)
			if dist > 2.6:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var a := clampf(2.4 - dist, 0.0, 1.0)
			var rim := clampf((dist - 0.35) / 1.5, 0.0, 1.0)
			var col := Color(c.r * v_shade, c.g * v_shade, c.b * v_shade, 1.0)
			if absf(float(y) - hh) < 1.1 and absf(float(x) - hw) < 3.6:
				col = col.darkened(0.38)
			elif x <= 3 or y <= 3:
				col = col.lightened(0.18)
			col = col.lerp(OUTLINE, rim)
			col.a = a
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func tex_box(art_id: String, margin_h: float, margin_v: float) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = Art.texture(art_id)
	var m := float(Art.margin_of(art_id))
	sb.texture_margin_left = m
	sb.texture_margin_right = m
	sb.texture_margin_top = m
	sb.texture_margin_bottom = m
	sb.content_margin_left = margin_h
	sb.content_margin_right = margin_h
	sb.content_margin_top = margin_v
	sb.content_margin_bottom = margin_v
	return sb


# ------------------------------------------------------------------ small builders
static func label(text: String, size := SIZE_NORMAL, color := TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func icon_rect(art_id: String, px := 32, frame := 0) -> TextureRect:
	var r := TextureRect.new()
	r.texture = Art.frame_texture(art_id, frame)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(px, px)
	fit_filter(r, Vector2(px, px))
	return r


## Smooth mipmapped filtering for all painterly HD UI icons across every slot size.
static func fit_filter(r: TextureRect, _target: Vector2) -> void:
	if r.texture == null:
		return
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


static func button(text: String, art_icon := "") -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	if art_icon != "":
		b.icon = Art.frame_texture(art_icon)
		b.expand_icon = true
		b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS      # v0.9.52: icons are drawn larger than shown
	b.mouse_entered.connect(func(): Sfx.play("ui_click", -18.0, 0.2, 0.05))
	return b


## v0.6.2: shrink a fixed-width button's font until its text fits; ellipsis below
## min_size. (A Button grows to fit its text, so long destination names pushed the
## FIGHT button into the cat panel.) `width` 0 = the button's current width.
static func fit_button_text(b: Button, width := 0.0, max_size := SIZE_NORMAL, min_size := 12) -> void:
	b.clip_text = true                   # stop the button growing with its text
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var w := width if width > 0.0 else b.size.x
	var font := b.get_theme_font("font")
	var sb := b.get_theme_stylebox("normal")
	var room := w - sb.get_margin(SIDE_LEFT) - sb.get_margin(SIDE_RIGHT) - 4.0
	if b.icon != null:
		var ih := b.size.y - sb.get_margin(SIDE_TOP) - sb.get_margin(SIDE_BOTTOM)
		room -= ih * b.icon.get_width() / maxf(1.0, b.icon.get_height()) + b.get_theme_constant("h_separation")
	var fs := max_size
	while fs > min_size and font.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		fs -= 1
	b.add_theme_font_size_override("font_size", fs)
	b.tooltip_text = b.text
	b.size.x = w


static func line_edit(placeholder: String, value := "", max_len := 60) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = placeholder
	e.text = value
	e.max_length = max_len
	e.custom_minimum_size = Vector2(0, 34)
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return e


## Hover click for every button under `root` (buttons made in scene files
## rather than through button()). Safe to call more than once.
static func wire_buttons(root: Node) -> void:
	for n in root.find_children("*", "BaseButton", true, false):
		if n.has_meta("hover_sfx"):
			continue
		n.set_meta("hover_sfx", true)
		n.mouse_entered.connect(func(): Sfx.play("ui_click", -18.0, 0.2, 0.05))


## Energy Sprinkles amount, e.g. "◆1,250". The ◆ mark comes from the
## sprinkle_mark.ttf fallback font whenever the main font has no such glyph.
static func money(v: float) -> String:
	var n := int(round(v))
	return ("-" if n < 0 else "") + SPRINKLE_MARK + grouped(absi(n))


static func grouped(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out


## v0.6.2: at most five characters for the hub's resource row (late-game
## amounts like 210177 pushed it under the FIGHT button): 9999, 14.5K, 210K, 1.25M.
static func compact(n: int) -> String:
	var a := absi(n)
	var sign := "-" if n < 0 else ""
	if a < 10000:
		return sign + str(a)
	if a < 100000:
		return sign + "%.1fK" % (floorf(a / 100.0) / 10.0)
	if a < 1000000:
		return sign + "%dK" % (a / 1000)
	if a < 10000000:
		return sign + "%.2fM" % (floorf(a / 10000.0) / 100.0)
	if a < 100000000:
		return sign + "%.1fM" % (floorf(a / 100000.0) / 10.0)
	return sign + "%dM" % (a / 1000000)


static func time_text(sec: float) -> String:
	var t := int(sec)
	return "%02d:%02d" % [floori(t / 60.0), t % 60]
