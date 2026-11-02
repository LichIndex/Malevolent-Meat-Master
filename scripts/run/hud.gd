class_name RunHUD
extends CanvasLayer
## In-run interface (design doc §13): core HP, temp armour, fuel + flow, threat,
## unsecured proceeds, extraction countdown, results. Built in code.

var run: RunController

var _root: Control
var _hearts: Array[TextureRect] = []
var _pips: Array[TextureRect] = []
var _fuel_bar: PixelBar
var _fuel_label: Label
var _flow_label: Label
var _threat_label: Label
var _time_label: Label
var _extract_label: Label
var _hint_label: Label
var _cash_label: Label
var _cash_icon: TextureRect
var _meat_label: Label
var _crate_label: Label
var _banner: Label
var _flash: ColorRect
var _pause_panel: Control
var _result_panel: Control
var _result_title: Label
var _result_sub: Label
var _result_body: RichTextLabel
var _banner_tween: Tween
var _cash_panel: Control


func setup(r: RunController) -> void:
	run = r
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()


func _build() -> void:
	_root = Control.new()
	_root.theme = UITheme.get_theme()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_flash = ColorRect.new()
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.color = Color(1, 0, 0, 0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_flash)

	# ---------------------------------------------------------- top-left: HP / armour / fuel
	var tl := PanelContainer.new()
	tl.position = Vector2(10, 10)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tl)
	var tlv := VBoxContainer.new()
	tlv.add_theme_constant_override("separation", 6)
	tl.add_child(tlv)
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 2)
	tlv.add_child(hrow)
	for i in Balance.PLAYER_MAX_HP:
		var h := UITheme.icon_rect("icon_heart", 28)
		hrow.add_child(h)
		_hearts.append(h)
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 2)
	tlv.add_child(prow)
	var pool := int(ceil(float(run.stats["armor_pool"])))
	for i in pool:
		var p := UITheme.icon_rect("icon_temp", 28)
		prow.add_child(p)
		_pips.append(p)
	prow.visible = pool > 0
	var frow := HBoxContainer.new()
	frow.add_theme_constant_override("separation", 8)
	tlv.add_child(frow)
	frow.add_child(UITheme.icon_rect("icon_fuel", 28))
	_fuel_bar = PixelBar.new()
	_fuel_bar.custom_minimum_size = Vector2(190, 24)
	_fuel_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_fuel_bar.fill_color = run.stats["fuel_color"]
	_fuel_bar.segments = 10
	frow.add_child(_fuel_bar)
	_fuel_label = UITheme.label("120", UITheme.SIZE_NORMAL)
	frow.add_child(_fuel_label)
	_flow_label = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	_flow_label.text = "FLOW %.1f/S  ·  REGEN %.1f/S  ·  CONE %d°" % [
		run.stats["flow"], run.stats["regen"], int(run.stats["cone"])]
	tlv.add_child(_flow_label)

	# ---------------------------------------------------------- top-centre: threat / timer / wagon
	var tc := VBoxContainer.new()
	tc.position = Vector2(640 - 200, 12)
	tc.custom_minimum_size = Vector2(400, 0)
	tc.alignment = BoxContainer.ALIGNMENT_BEGIN
	tc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tc)
	var trow := HBoxContainer.new()
	trow.alignment = BoxContainer.ALIGNMENT_CENTER
	tc.add_child(trow)
	trow.add_child(UITheme.icon_rect("icon_skull", 30))
	_threat_label = UITheme.label("THREAT 0", UITheme.SIZE_BIG, UITheme.HOT)
	trow.add_child(_threat_label)
	_time_label = UITheme.label("00:00", UITheme.SIZE_NORMAL, UITheme.TEXT_DIM)
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tc.add_child(_time_label)
	_extract_label = UITheme.label("", UITheme.SIZE_BIG, UITheme.ACCENT)
	_extract_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_extract_label.visible = false
	tc.add_child(_extract_label)

	# ---------------------------------------------------------- top-right: unsecured proceeds
	var tr := PanelContainer.new()
	_cash_panel = tr
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.position = Vector2(1280 - 300, 10)
	tr.custom_minimum_size = Vector2(260, 0)
	_root.add_child(tr)
	var trv := VBoxContainer.new()
	tr.add_child(trv)
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 8)
	trv.add_child(crow)
	_cash_icon = UITheme.icon_rect("icon_cash", 32)
	crow.add_child(_cash_icon)
	_cash_label = UITheme.label("$0", UITheme.SIZE_BIG, UITheme.CASH)
	crow.add_child(_cash_label)
	trv.add_child(UITheme.label("UNSECURED - EXTRACT!", UITheme.SIZE_SMALL, UITheme.TEXT_DIM))
	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation", 6)
	trv.add_child(mrow)
	mrow.add_child(UITheme.icon_rect("icon_meat", 26))
	_meat_label = UITheme.label("0", UITheme.SIZE_NORMAL)
	mrow.add_child(_meat_label)
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(16, 0)
	mrow.add_child(sp)
	mrow.add_child(UITheme.icon_rect("icon_crate", 26))
	_crate_label = UITheme.label("0", UITheme.SIZE_NORMAL)
	mrow.add_child(_crate_label)

	# ---------------------------------------------------------- bottom hint
	_hint_label = UITheme.label("HOLD [LMB]/[SPACE] BURN   ·   [E] CALL THE MEAT WAGON   ·   [ESC] PAUSE",
		UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	_hint_label.position = Vector2(0, 690)
	_hint_label.size = Vector2(1280, 24)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(_hint_label)

	# ---------------------------------------------------------- banner
	_banner = UITheme.label("", UITheme.SIZE_HUGE, UITheme.ACCENT)
	_banner.position = Vector2(0, 230)
	_banner.size = Vector2(1280, 60)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_theme_constant_override("outline_size", 12)
	_banner.modulate.a = 0.0
	_banner.pivot_offset = Vector2(640, 30)
	_root.add_child(_banner)

	_build_pause()
	_build_result()


func _centered_panel(min_size: Vector2) -> Array:
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_STOP
	holder.visible = false
	_root.add_child(holder)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = min_size
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	return [holder, v]


func _build_pause() -> void:
	var made := _centered_panel(Vector2(520, 0))
	_pause_panel = made[0]
	var v: VBoxContainer = made[1]
	var t := UITheme.label("PAUSED", UITheme.SIZE_HUGE, UITheme.ACCENT)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var resume := UITheme.button("RESUME")
	resume.pressed.connect(toggle_pause)
	v.add_child(resume)
	var quit := UITheme.button("ABANDON RUN  (LOSE UNSECURED MEAT)")
	quit.pressed.connect(_on_abandon)
	v.add_child(quit)


func _on_abandon() -> void:
	get_tree().paused = false
	_pause_panel.visible = false
	run.abandon()


func _build_result() -> void:
	var made := _centered_panel(Vector2(640, 0))
	_result_panel = made[0]
	var v: VBoxContainer = made[1]
	_result_title = UITheme.label("", UITheme.SIZE_HUGE, UITheme.GOOD)
	_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_result_title)
	_result_sub = UITheme.label("", UITheme.SIZE_NORMAL, UITheme.TEXT_DIM)
	_result_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_result_sub)
	_result_body = RichTextLabel.new()
	_result_body.bbcode_enabled = true
	_result_body.fit_content = true
	_result_body.scroll_active = false
	_result_body.custom_minimum_size = Vector2(580, 0)
	v.add_child(_result_body)
	var back := UITheme.button("BACK TO THE SMOKEHOUSE")
	back.custom_minimum_size = Vector2(0, 54)
	back.pressed.connect(func(): run.return_to_hub())
	v.add_child(back)


# ======================================================================= per-frame
func _process(_delta: float) -> void:
	if run == null or run.player == null:
		return
	_cash_panel.position.x = 1270.0 - _cash_panel.size.x
	var p: Player = run.player
	for i in _hearts.size():
		_hearts[i].modulate = Color.WHITE if i < p.hp else Color(0.22, 0.15, 0.15, 0.8)
	var full := int(floor(p.temp_hp))
	var frac := p.temp_hp - full
	for i in _pips.size():
		if i < full:
			_pips[i].modulate = Color.WHITE
		elif i == full and frac > 0.0:
			_pips[i].modulate = Color(0.5, 0.6, 0.7, 0.3 + 0.4 * frac)
		else:
			_pips[i].modulate = Color(0.15, 0.18, 0.22, 0.7)
	var th: Flamethrower = p.thrower
	_fuel_bar.set_values(th.fuel, th.capacity)
	_fuel_bar.flash = th.dry
	_fuel_label.text = "%d/%d" % [int(th.fuel), int(th.capacity)]
	_threat_label.text = "THREAT %d" % run.threat_level
	_time_label.text = UITheme.time_text(run.elapsed)
	_cash_label.text = UITheme.money(run.proceeds)
	_meat_label.text = str(run.meat_count)
	_crate_label.text = str(run.salvage.size())
	var extracting: bool = run.state == RunController.State.EXTRACTING
	_extract_label.visible = extracting
	if extracting:
		_extract_label.text = "MEAT WAGON IN %d" % int(ceil(run.extract_timer))
		_extract_label.modulate.a = 0.65 + 0.35 * sin(Time.get_ticks_msec() / 120.0)
	var hint := "HOLD [LMB]/[SPACE] BURN   ·   "
	if run.state == RunController.State.RUNNING:
		hint += "[E] CALL THE MEAT WAGON   ·   "
	_hint_label.text = hint + "[ESC] PAUSE"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()


# ======================================================================= API used by run.gd
func toggle_pause() -> void:
	if _result_panel.visible:
		return
	var t := get_tree()
	t.paused = not t.paused
	_pause_panel.visible = t.paused
	if t.paused:
		Sfx.set_flame(false)


func banner(text: String, color: Color = UITheme.ACCENT, duration := 1.5) -> void:
	_banner.text = text
	_banner.add_theme_color_override("font_color", color)
	if _banner_tween:
		_banner_tween.kill()
	_banner.modulate.a = 1.0
	_banner.scale = Vector2(1.25, 1.25)
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tween.tween_interval(duration)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.4)


func flash_damage(soaked: bool) -> void:
	_flash.color = Color(0.3, 0.7, 1.0, 0.25) if soaked else Color(1.0, 0.1, 0.05, 0.38)
	var tw := create_tween()
	tw.tween_property(_flash, "color:a", 0.0, 0.35)


func cash_anchor() -> Vector2:
	return _cash_icon.get_global_rect().get_center()


func pulse_cash() -> void:
	_cash_label.modulate = Color(1.8, 1.8, 1.2)
	var tw := create_tween()
	tw.tween_property(_cash_label, "modulate", Color.WHITE, 0.25)


func show_result(r: Dictionary) -> void:
	get_tree().paused = false
	_pause_panel.visible = false
	_result_panel.visible = true
	var extracted: bool = r["extracted"]
	var lost_salvage := not extracted and Balance.FORFEIT_SALVAGE_ON_DEATH
	if extracted:
		_result_title.text = "EXTRACTED!"
		_result_title.add_theme_color_override("font_color", UITheme.GOOD)
		_result_sub.text = "The meat wagon peels away with you and the goods."
		Sfx.play("buy", 0.0, 0.0)
	else:
		_result_title.text = "ROASTED"
		_result_title.add_theme_color_override("font_color", UITheme.BAD)
		_result_sub.text = "The mutants are eating well tonight. Unsecured proceeds are gone."
	var cash_col := UITheme.CASH.to_html(false) if extracted else UITheme.BAD.to_html(false)
	var lines := []
	lines.append("[color=#a8977c]SURVIVED[/color]   %s" % UITheme.time_text(r["time"]))
	lines.append("[color=#a8977c]THREAT REACHED[/color]   %d" % r["threat"])
	lines.append("[color=#a8977c]MUTANTS ROASTED[/color]   %d" % r["kills"])
	lines.append("[color=#a8977c]MEAT SOLD[/color]   %d" % r["meat"])
	lines.append("[color=#a8977c]PROCEEDS[/color]   [color=#%s]%s %s[/color]" % [
		cash_col, UITheme.money(r["proceeds"]), "SECURED" if extracted else "LOST"])
	var names: Array = r.get("salvage_names", [])
	if names.size() > 0:
		lines.append("[color=#a8977c]SALVAGE[/color]   %s%s" % [", ".join(PackedStringArray(names)),
			"  [color=#ff4a3a](LOST)[/color]" if lost_salvage else ""])
	_result_body.text = "\n".join(PackedStringArray(lines))
