class_name CatPanel
extends Control
## The cat counter: stray cats queue up while you're busy and hop onto the
## counter for a high five. Long-haired cats tip cash, short-haired cats
## bring materials, hairless and mutant cats bring sauce ingredients.
## Deliberately small rewards: it's a side toy, not a replacement for runs.

const REWARD_TEXT := {"long": "SPRINKLES", "short": "MATERIALS", "hairless": "INGREDIENT", "mutant": "INGREDIENT"}

var _count: Label
var _timer: Label
var _queue: HFlowContainer
var _cat: TextureRect
var _cat_name: Label
var _five: Button
var _log: VBoxContainer
var _extras: PanelKit
var _anim := 0.0
var _shown_coat := ""


func _ready() -> void:
	var frame := Panel.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(frame)
	var v := VBoxContainer.new()
	v.position = Vector2(10, 8)
	v.size = Vector2(size.x - 20, size.y - 16)
	v.add_theme_constant_override("separation", 6)
	add_child(v)
	var title := UITheme.label("CAT COUNTER", UITheme.SIZE_NORMAL, UITheme.ACCENT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	_count = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_count)
	_queue = HFlowContainer.new()
	_queue.custom_minimum_size = Vector2(0, 58)
	_queue.add_theme_constant_override("h_separation", 0)
	_queue.add_theme_constant_override("v_separation", 0)
	v.add_child(_queue)
	_timer = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	_timer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_timer)
	# the countertop
	var counter := Panel.new()
	counter.custom_minimum_size = Vector2(0, 150)
	counter.add_theme_stylebox_override("panel", UITheme.tex_box("ui_inset", 4, 4))
	v.add_child(counter)
	_cat = TextureRect.new()
	_cat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cat.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cat.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cat.position = Vector2(4, 4)
	_cat.size = Vector2(size.x - 28, 112)
	_cat.pivot_offset = Vector2((size.x - 28) * 0.5, 112)
	counter.add_child(_cat)
	_cat_name = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT)
	_cat_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cat_name.position = Vector2(0, 118)
	_cat_name.size = Vector2(size.x - 20, 28)
	counter.add_child(_cat_name)
	_five = UITheme.button("HIGH FIVE!", "icon_cat")
	_five.custom_minimum_size = Vector2(0, 52)
	_five.add_theme_font_size_override("font_size", UITheme.SIZE_NORMAL)
	_five.pressed.connect(_high_five)
	v.add_child(_five)
	_log = VBoxContainer.new()
	_log.custom_minimum_size = Vector2(0, 96)
	_log.add_theme_constant_override("separation", 0)
	v.add_child(_log)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_extras = PanelKit.new()
	_extras.add_theme_constant_override("separation", 4)
	sc.add_child(_extras)
	GameState.changed.connect(func(): _extras.request_rebuild(_rebuild))
	GameState.ticked.connect(_refresh)
	_rebuild()


func _process(delta: float) -> void:
	if _anim > 0.0:
		_anim -= delta
		var k := clampf(_anim / 0.35, 0.0, 1.0)
		_cat.scale = Vector2.ONE * (1.0 + 0.12 * sin(k * PI))
		if _anim <= 0.0:
			_cat.scale = Vector2.ONE
			_show_front()


func _rebuild() -> void:
	_refresh()
	_extras.clear()
	_extras.note("LONG HAIR: ENERGY SPRINKLES\nSHORT HAIR: MATERIALS\nHAIRLESS/MUTANT: INGREDIENTS")
	_extras.sep()
	_extras.upgrade_row("cat_queue")
	_extras.sep()
	_extras.note("LURES (ONE ACTIVE)", UITheme.ACCENT)
	for id in WorldDB.LURES:
		var lu: Dictionary = WorldDB.LURES[id]
		var owned := GameState.lures_owned.has(id)
		var active: bool = GameState.active_lure == id
		var label := String(lu["name"]).to_upper()
		var b: Button
		if not owned:
			b = _extras.action("BUY " + label, lu["cost"], _lure.bind(id))
		else:
			b = _extras.action(("✓ " if active else "USE ") + label, {}, _lure.bind(id))
			if active:
				b.add_theme_color_override("font_color", UITheme.GOOD)
		b.tooltip_text = lu["desc"]
	_extras.note("THE CATNIP PLANT IN THE YARD BRINGS CATS FASTER.")


func _refresh() -> void:
	var q: Array = GameState.cat_queue
	_count.text = "%d / %d WAITING" % [q.size(), GameState.cat_queue_cap()]
	if q.size() >= GameState.cat_queue_cap():
		_timer.text = "LINE IS FULL"
	else:
		_timer.text = "NEXT CAT IN %ds" % int(ceil((1.0 - GameState.cat_acc) * GameState.cat_interval()))
	for c in _queue.get_children():
		_queue.remove_child(c)
		c.queue_free()
	for i in range(1, mini(q.size(), 13)):
		var icon := UITheme.icon_rect(WorldDB.CATS[q[i]]["art"], 30)
		icon.tooltip_text = WorldDB.CATS[q[i]]["name"]
		_queue.add_child(icon)
	if q.size() > 13:
		_queue.add_child(UITheme.label("+%d" % (q.size() - 13), UITheme.SIZE_SMALL, UITheme.TEXT_DIM))
	_five.disabled = q.is_empty()
	if _anim <= 0.0:
		_show_front()


func _show_front() -> void:
	var q: Array = GameState.cat_queue
	if q.is_empty():
		_cat.texture = null
		_cat_name.text = "NO CATS YET"
		_shown_coat = ""
		return
	var coat: String = q[0]
	_shown_coat = coat
	_cat.texture = Art.frame_texture(WorldDB.CATS[coat]["art"], 0)
	_cat_name.text = REWARD_TEXT[coat]
	_cat_name.add_theme_color_override("font_color", UITheme.CASH if coat == "long" else (UITheme.ARMOR if coat == "short" else Color("e08aa5")))


func _high_five() -> void:
	var r := GameState.high_five()
	if r.is_empty():
		return
	_cat.texture = Art.frame_texture(WorldDB.CATS[r["coat"]]["art"], 1)
	_anim = 0.35
	Sfx.play("buy", -10.0, 0.25)
	var col := UITheme.CASH if r.get("kind", "") == "cash" else (UITheme.ARMOR if r.get("kind", "") == "mat" else Color("e08aa5"))
	var l := UITheme.label(String(r.get("text", "")).to_upper(), UITheme.SIZE_SMALL, col)
	l.clip_text = true
	_log.add_child(l)
	_log.move_child(l, 0)
	while _log.get_child_count() > 4:
		var last := _log.get_child(_log.get_child_count() - 1)
		_log.remove_child(last)
		last.queue_free()


func _lure(id: String) -> void:
	if GameState.buy_lure(id):
		Sfx.play("buy", -6.0)
