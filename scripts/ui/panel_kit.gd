class_name PanelKit
extends VBoxContainer
## Tiny builder for the Smokehouse's detail panels: call clear(), then
## append headers, text, stats and action buttons. Panels rebuild themselves
## from GameState whenever it changes (see request_rebuild()).

var _rebuild_cb: Callable
var _pending := false
var _dirty := false              # v0.8.3: a change came while hidden: rebuild when shown
var _last_ms := -100000          # when it last rebuilt
var _soft_waiting := false
var _popup_wait := false         # v0.9.5: a dropdown's list is open: the rebuild waits for it
## v0.8.3: the node whose visibility counts. A tab's hidden helper kit (only there for deferred
## rebuilds) watches its tab; a kit on screen watches itself.
var watch: CanvasItem = null:
	set(v):
		watch = v
		if v != null and not v.visibility_changed.is_connected(_on_watch_shown):
			v.visibility_changed.connect(_on_watch_shown)


func _init() -> void:
	add_theme_constant_override("separation", 6)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


## Deferred rebuild: safe to call from inside a button's own pressed signal. v0.8.3: a panel
## that isn't on screen (another tab is open) only notes it, and rebuilds when it's shown.
func request_rebuild(cb: Callable) -> void:
	_rebuild_cb = cb
	if not _shown():
		_dirty = true
		return
	if _pending:
		return
	_pending = true
	call_deferred("_do_rebuild")


## v0.8.6: for GameState.changed. A click rebuilds at once; the hands' work (GameState.last_change_bg)
## at most every BG_GAP seconds, the last change always landing. A rebuild of a busy tab can take a
## few frames' worth of time, and the hands change something every few seconds.
const BG_GAP := 6.0


func request_change(cb: Callable) -> void:
	if GameState.last_change_bg:
		request_soft(cb, BG_GAP)
	else:
		request_rebuild(cb)


## v0.8.3: for changes that only move numbers (Sprinkles from the counter, the kitchen's stock):
## at most one rebuild every `gap` seconds, the last one always lands, and none while hidden.
func request_soft(cb: Callable, gap := 3.0) -> void:
	_rebuild_cb = cb
	if not _shown():
		_dirty = true
		return
	if _soft_waiting or _pending:
		return
	var wait := gap - (Time.get_ticks_msec() - _last_ms) / 1000.0
	if wait <= 0.0 or not is_inside_tree():
		request_rebuild(cb)
		return
	_soft_waiting = true
	get_tree().create_timer(wait).timeout.connect(_soft_fire)


func _soft_fire() -> void:
	_soft_waiting = false
	request_rebuild(_rebuild_cb)


func _shown() -> bool:
	var w: CanvasItem = watch if watch != null else self
	return not w.is_inside_tree() or w.is_visible_in_tree()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and watch == null:
		_on_watch_shown()


func _on_watch_shown() -> void:
	if _dirty and _shown() and _rebuild_cb.is_valid():
		_dirty = false
		request_rebuild(_rebuild_cb)


## v0.9.5: is a dropdown's list (or any popup menu) open? A rebuild then would free the dropdown
## under the pointer and close its list before you could pick (the hands change something every
## few seconds, the kitchen every second). v0.9.15: a tooltip counts too: a rebuild frees the control
## it hangs on, and the tooltip went with it every time the High-Five Machine or the kitchen moved a
## number. The tooltip closes as soon as the pointer moves, so the hold is short.
static func popup_open(n: Node) -> bool:
	if n == null or not n.is_inside_tree():
		return false
	for w in n.get_tree().root.get_embedded_subwindows():
		if not (w as Window).visible:
			continue
		if w is PopupMenu or w.has_meta("holds_rebuild"):     # v0.9.7: and SearchPicker lists
			return true
		if is_tooltip(w):
			return true
	return false


## v0.9.15: the viewport shows a tooltip as a PopupPanel with the TooltipPanel theme variation.
static func is_tooltip(w: Window) -> bool:
	return w is PopupPanel and String(w.theme_type_variation) == "TooltipPanel"


func _do_rebuild() -> void:
	_pending = false
	if popup_open(self):
		if not _popup_wait:
			_popup_wait = true
			_wait_popup()
		return
	_dirty = false
	_last_ms = Time.get_ticks_msec()
	if _rebuild_cb.is_valid():
		_rebuild_cb.call()


func _wait_popup() -> void:
	while is_inside_tree() and popup_open(self):
		await get_tree().create_timer(0.2, true).timeout
	_popup_wait = false
	if is_inside_tree() and _rebuild_cb.is_valid():
		request_rebuild(_rebuild_cb)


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
