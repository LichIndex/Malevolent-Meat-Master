class_name PanelKit
extends VBoxContainer
## Tiny builder for the Smokehouse's detail panels: call clear(), then
## append headers, text, stats and action buttons. Panels rebuild themselves
## from GameState whenever it changes (see request_rebuild()).

var _rebuild_cb: Callable
var _pending := false


func _init() -> void:
	add_theme_constant_override("separation", 6)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


## Deferred rebuild: safe to call from inside a button's own pressed signal.
func request_rebuild(cb: Callable) -> void:
	_rebuild_cb = cb
	if _pending:
		return
	_pending = true
	call_deferred("_do_rebuild")


func _do_rebuild() -> void:
	_pending = false
	if _rebuild_cb.is_valid():
		_rebuild_cb.call()


func clear() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()


func header(title: String, color: Color = UITheme.ACCENT, icon_id := "", sub := "") -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	if icon_id != "":
		row.add_child(UITheme.icon_rect(icon_id, 40))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(v)
	var t := UITheme.label(title.to_upper(), UITheme.SIZE_NORMAL, color)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	if sub != "":
		var s := UITheme.label(sub.to_upper(), UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(s)


func text(bbcode: String) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.text = bbcode
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(r)
	return r


func note(t: String, color: Color = UITheme.TEXT_DIM) -> Label:
	var l := UITheme.label(t, UITheme.SIZE_SMALL, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(l)
	return l


func sep() -> void:
	var s := HSeparator.new()
	s.add_theme_constant_override("separation", 6)
	add_child(s)


func stat(k: String, v: String, color: Color = UITheme.TEXT) -> void:
	if k.length() + v.length() > 28:
		# too long for one row: key on its own line, value right-aligned below
		var kk := UITheme.label(k.to_upper(), UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
		kk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		kk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(kk)
		var vv := UITheme.label(v.to_upper(), UITheme.SIZE_SMALL, color)
		vv.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vv.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		vv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(vv)
		return
	var row := HBoxContainer.new()
	add_child(row)
	var kl := UITheme.label(k.to_upper(), UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	kl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(kl)
	row.add_child(UITheme.label(v.to_upper(), UITheme.SIZE_SMALL, color))


func bar(value: float, maxv: float, color: Color, h := 16.0) -> PixelBar:
	var b := PixelBar.new()
	b.custom_minimum_size = Vector2(0, h)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.fill_color = color
	b.set_values(value, maxv)
	add_child(b)
	return b


## A button that pays `cost`. Disabled when unaffordable or `enabled` is false.
func action(label_text: String, cost: Dictionary, cb: Callable, enabled := true, icon_id := "") -> Button:
	var t := label_text
	if not cost.is_empty():
		t += "  " + GameState.cost_text(cost)
	var b := UITheme.button(t, icon_id)
	b.custom_minimum_size = Vector2(0, 38)
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.disabled = not enabled or (not cost.is_empty() and not GameState.can_afford(cost))
	b.tooltip_text = t
	b.pressed.connect(cb)
	add_child(b)
	return b


func list_button(t: String, icon_id: String, color: Color, cb: Callable, pressed := false, parent: Node = null) -> Button:
	var b := UITheme.button(t, icon_id)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, 34)
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_theme_color_override("font_color", color)
	b.toggle_mode = true
	b.set_pressed_no_signal(pressed)
	b.pressed.connect(cb)
	(parent if parent else self).add_child(b)
	return b


## Standard row for a WorldDB.UPGRADES entry.
func upgrade_row(id: String, effect_text := "") -> void:
	var u: Dictionary = WorldDB.UPGRADES[id]
	var lvl := int(GameState.upgrades[id])
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	add_child(box)
	var top := HBoxContainer.new()
	box.add_child(top)
	top.add_child(UITheme.icon_rect(u["icon"], 26))
	var nm := UITheme.label("%s  LV %d/%d%s" % [String(u["name"]).to_upper(), lvl, GameState.upgrade_max(id), "  (SECOND BAND)" if lvl >= int(u["max"]) and u.has("band") else ""], UITheme.SIZE_SMALL, UITheme.ACCENT)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top.add_child(nm)
	var d := UITheme.label(String(u["desc"]).to_upper() + ("" if effect_text == "" else "  " + effect_text.to_upper()), UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(d)
	if GameState.upgrade_maxed(id):
		box.add_child(UITheme.label("MAXED", UITheme.SIZE_SMALL, UITheme.GOOD))
	else:
		var b := UITheme.button(("BUILD" if lvl == 0 else "UPGRADE") + "  " + GameState.cost_text(GameState.upgrade_cost(id)))
		b.custom_minimum_size = Vector2(0, 34)
		b.clip_text = true
		b.disabled = not GameState.can_afford(GameState.upgrade_cost(id))
		b.tooltip_text = b.text
		b.pressed.connect(_buy_upgrade.bind(id))
		box.add_child(b)


func _buy_upgrade(id: String) -> void:
	if GameState.buy_upgrade(id):
		Sfx.play("craft", -6.0)


func scroll_list(min_h: float) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, min_h)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 3)
	sc.add_child(v)
	return v
