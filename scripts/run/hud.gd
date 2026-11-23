class_name RunHUD
extends CanvasLayer
## In-run interface: HP, armour, every mounted tank (active one marked), heat,
## unsecured loot (raw meat, materials, ingredients, crates), smoker progress,
## extraction countdown, pause and results.
## v0.7.3: Shoggoth Remote Control: a button by the pig and [R] hand it the controls; beside
## it, what it ate and when it starts the truck.
## v0.9.1: the button sits under the top-left panel (it covered the MEAT truck by the pig's feet).

const REMOTE_COLOR := Color("79c8a5")

var run: RunController

var _root: Control
var _hearts: Array[TextureRect] = []
var _pips: Array[TextureRect] = []
var _tank_rows: Array = []           # [{panel, label, bar, amount}]
var _words: Array = []               # v0.9.22: every label the small HUD hides (numbers and words)
var _heat_bar: PixelBar
var _heat_label: Label
var _info_label: Label
var _dest_label: Label
var _threat_label: Label
var _time_label: Label
var _extract_label: Label
var _smoker_label: Label
var _mut_label: Label                # v0.4: Infested / Gauntlet mutators and Mutagen found
var _rule_label: Label               # v0.9.28: the map's theme rule, under the mutators (fades after a while)
var _rule_t := 0.0
var _wave_label: RichTextLabel       # v0.9.25: the next wave's make-up, WAVE_WARN s ahead, at the edge they come from
var _hint_label: Label
var _loot_panel: Control
# v0.9.71: the damage meter under the loot readout
var _meter_panel: PanelContainer
var _meter: DpsMeter
var _meter_t := 0.0
var meter_tab := 0                   # 0 all damage, 1 on bosses
var meter_fuels := false             # bars by fuel, not by channel
var _meter_samples: Array = []       # [clock, tally copy] every METER_EVERY, for damage a second
const METER_EVERY := 0.25
const METER_WINDOW := 5.0
var _result_meters: HBoxContainer
var _loot_icon: TextureRect
var _meat_label: Label
var _mat_labels := {}
var _ing_label: Label
var _crate_label: Label
const FEED_LINES := 3                # v0.9.63: the feed in the RAW CUTS window
const FEED_SECONDS := 5.0
var _feed: Array = []                # [{text, color, t}], oldest first
var _feed_labels: Array = []
const REACT_SECONDS := 1.8
var _react: Label
var _react_say: Label
var _react_id := ""
var _react_n := 0
var _react_t := 0.0
var _banner: Label
var _flash: ColorRect
var _menu: GameMenu
var _result_panel: Control
var _result_title: Label
var _result_sub: Label
var _result_body: RichTextLabel
var _log_copy: Button                # v0.7.1: COPY RUN LOG on the result screen
var _remote_label: Label             # v0.7.3: "ATE 3 CUTS · TRUCK AT THREAT 8 OR WHEN HURT", beside the button
var _remote_btn: Button              # v0.7.3: hands the controls back and forth
var _call_btn: Button                # v0.9.63: opens the Shoggoth's truck-call panel
var _call_panel: Control
var _call_rows: RemoteCallRows
var _remote_row: Control             # v0.9.1: under the top-left panel, however tall its tank rows make it
var _tl: Control
var _result_scroll: ScrollContainer  # v0.7.5: the result lines never push the leave button off screen
var _result_t := 0.0                 # v0.7.5: seconds the result screen has been up (keys wait a moment)
var _back: Button                    # v0.7.7: shows the 8-Ball's countdown
var _eb_left := false                # v0.7.7: the 8-Ball already left this result screen
const RESULT_MAX_H := 330.0
const RESULT_KEY_DELAY := 0.6
var _banner_tween: Tween


var _tc: VBoxContainer
var _sw := 1280.0
var _sh := 720.0


func _fit_hud(sz: Vector2) -> void:
	_sw = maxf(1280.0, sz.x)
	_sh = maxf(720.0, sz.y)
	if _tc == null or _banner == null:
		return
	_tc.position.x = _sw * 0.5 - 210.0
	_wave_label.position.x = _sw - 10.0 - 360.0
	_loot_panel.position.x = _sw - 10.0 - _loot_panel.size.x
	_hint_label.position = Vector2(0, _sh - 28.0)
	_hint_label.size = Vector2(_sw, 24)
	_banner.size = Vector2(_sw, 60)
	_banner.position.y = 250.0 + (_sh - 720.0) * 0.35
	_banner.pivot_offset = Vector2(_sw * 0.5, 30)
	if _react != null:
		_react.position = Vector2(0, _banner.position.y + 62.0)
		_react.size = Vector2(_sw, 34)
		_react_say.position = Vector2(0, _banner.position.y + 94.0)
		_react_say.size = Vector2(_sw, 20)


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

	# ---------------------------------------------------------- top-left: HP / armour / tanks / heat
	var tl := PanelContainer.new()
	tl.position = Vector2(10, 10)
	_tl = tl
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tl)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	tl.add_child(v)
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 2)
	v.add_child(hrow)
	for i in Balance.PLAYER_MAX_HP + int(run.lo.get("bonus_hp", 0)):     # v0.9.21: the Emporium's hit points
		var h := UITheme.icon_rect("icon_heart", 24)
		hrow.add_child(h)
		_hearts.append(h)
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 2)
	v.add_child(prow)
	var pool := int(ceil(float(run.lo["armor_pool"])))
	for i in pool:
		var p := UITheme.icon_rect("icon_temp", 24)
		prow.add_child(p)
		_pips.append(p)
	prow.visible = pool > 0
	var tanks: Array = run.lo["tanks"]
	for i in tanks.size():
		var t: Dictionary = tanks[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		v.add_child(row)
		var key := UITheme.label("%d" % (i + 1), UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
		row.add_child(key)
		_words.append(key)
		var icon := UITheme.icon_rect(FuelDB.icon_of(String(t.get("fuel", ""))), 26)      # v0.9.58: the fuel's own icon, in its own colours (it was one icon, tinted)
		row.add_child(icon)
		var bar := PixelBar.new()
		bar.custom_minimum_size = Vector2(150, 20)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.fill_color = t["color"]
		bar.segments = 8
		row.add_child(bar)
		var lab := UITheme.label("", UITheme.SIZE_SMALL)
		row.add_child(lab)
		_words.append(lab)
		_tank_rows.append({"key": key, "bar": bar, "label": lab, "name": String(t["name"]).to_upper(), "icon": icon, "color": t["color"]})
	var heat_row := HBoxContainer.new()
	heat_row.add_theme_constant_override("separation", 6)
	v.add_child(heat_row)
	var hkey := UITheme.label("H", UITheme.SIZE_SMALL, UITheme.HOT)
	heat_row.add_child(hkey)
	_words.append(hkey)
	heat_row.add_child(UITheme.icon_rect("icon_flame", 22))
	_heat_bar = PixelBar.new()
	_heat_bar.custom_minimum_size = Vector2(150, 20)
	_heat_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_heat_bar.fill_color = Color("ff6a2a")
	_heat_bar.segments = 5
	heat_row.add_child(_heat_bar)
	_heat_label = UITheme.label("HEAT", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	heat_row.add_child(_heat_label)
	_words.append(_heat_label)
	_info_label = UITheme.label("FLOW %.1f/S  ·  CONE %d°  ·  RANGE %d  ·  [H] SMALL HUD" % [run.lo["flow"], int(run.lo["cone"]), int(run.lo["range"])],
		UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	v.add_child(_info_label)
	_words.append(_info_label)
	var fx_names: Array[String] = []
	for b in run.lo["behavior_ids"]:
		if ItemDB.BEHAVIORS.has(b) and not fx_names.has(String(ItemDB.BEHAVIORS[b]["label"]).to_upper()):
			fx_names.append(String(ItemDB.BEHAVIORS[b]["label"]).to_upper())
	for sid in run.lo["set_counts"]:
		if SetDB.SETS.has(sid) and int(run.lo["set_counts"][sid]) >= 2:
			fx_names.append("%s %d" % [String(SetDB.SETS[sid]["name"]).to_upper(), int(run.lo["set_counts"][sid])])
	if float(run.lo.get("flare", 0.0)) > 0.0:      # v0.9.33
		fx_names.append("FLARE-UP %d%%" % roundi(float(run.lo["flare"]) * 100.0))
	for kind in run.lo.get("t5fx", {}):        # v0.9.34
		fx_names.append("%s %s%%" % [String(Balance.T5FX_NAMES.get(kind, kind)).to_upper(), String.num(float(run.lo["t5fx"][kind]) * 100.0, 1).trim_suffix(".0")])
	if not fx_names.is_empty():
		var fx := UITheme.label("* " + "  ·  ".join(fx_names), UITheme.SIZE_SMALL, Color("c070ff"))
		v.add_child(fx)
		_words.append(fx)
	_apply_hud_size()

	# ---------------------------------------------------------- top-centre
	var tc := VBoxContainer.new()
	_tc = tc
	tc.position = Vector2(640 - 210, 8)
	tc.custom_minimum_size = Vector2(420, 0)
	tc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tc)
	_dest_label = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	_dest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var d: Dictionary = run.dest
	_dest_label.text = ("WEEKLY GAUNTLET  ·  " if run.gauntlet else "") + String(d["name"]).to_upper()
	tc.add_child(_dest_label)
	var trow := HBoxContainer.new()
	trow.alignment = BoxContainer.ALIGNMENT_CENTER
	tc.add_child(trow)
	trow.add_child(UITheme.icon_rect("icon_skull", 30))
	_threat_label = UITheme.label("THREAT 0", UITheme.SIZE_BIG, UITheme.HOT)
	trow.add_child(_threat_label)
	_time_label = UITheme.label("00:00", UITheme.SIZE_NORMAL, UITheme.TEXT_DIM)
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tc.add_child(_time_label)
	_smoker_label = UITheme.label("", UITheme.SIZE_SMALL, UITheme.ACCENT)
	_smoker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tc.add_child(_smoker_label)
	_mut_label = UITheme.label("", UITheme.SIZE_SMALL, UITheme.MUTAGEN)
	_mut_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mut_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mut_label.custom_minimum_size = Vector2(420, 0)
	_mut_label.visible = false
	tc.add_child(_mut_label)
	_rule_label = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	_rule_label.name = "RuleLine"
	_rule_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rule_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rule_label.custom_minimum_size = Vector2(420, 0)
	_rule_label.visible = false
	tc.add_child(_rule_label)
	_extract_label = UITheme.label("", UITheme.SIZE_BIG, UITheme.ACCENT)
	_extract_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_extract_label.visible = false
	# v0.9.25: the wave warning, on the right edge where the mutants come from
	_wave_label = RichTextLabel.new()
	_wave_label.name = "WaveWarn"
	_wave_label.bbcode_enabled = true
	_wave_label.fit_content = true
	_wave_label.scroll_active = false
	_wave_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wave_label.position = Vector2(1270 - 360, 330)
	_wave_label.custom_minimum_size = Vector2(360, 0)
	_wave_label.size = Vector2(360, 60)
	_wave_label.add_theme_font_size_override("normal_font_size", UITheme.SIZE_SMALL)
	_wave_label.visible = false
	_root.add_child(_wave_label)
	tc.add_child(_extract_label)

	# ---------------------------------------------------------- top-right: unsecured loot
	_loot_panel = PanelContainer.new()
	_loot_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loot_panel.position = Vector2(1000, 10)
	_root.add_child(_loot_panel)
	_meter_panel = PanelContainer.new()
	_meter_panel.name = "Meter"
	_meter_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_meter_panel.visible = Settings.dps_meter
	_root.add_child(_meter_panel)
	_meter = DpsMeter.new()
	_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_meter.tabs = ["ALL", "BOSS"]
	_meter.foot = "[M] HIDE   [N] BOSS   [V] FUELS"
	_meter_panel.add_child(_meter)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 4)
	_loot_panel.add_child(lv)
	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation", 6)
	lv.add_child(mrow)
	_loot_icon = UITheme.icon_rect("icon_meat", 30)
	mrow.add_child(_loot_icon)
	_meat_label = UITheme.label("0 RAW CUTS", UITheme.SIZE_NORMAL, UITheme.TEXT)
	mrow.add_child(_meat_label)
	var matrow := HBoxContainer.new()
	matrow.add_theme_constant_override("separation", 4)
	lv.add_child(matrow)
	for m in WorldDB.MAT_ORDER:
		matrow.add_child(UITheme.icon_rect(WorldDB.MATERIALS[m]["icon"], 22))
		var ml := UITheme.label("0", UITheme.SIZE_SMALL, Color(WorldDB.MATERIALS[m]["color"]))
		matrow.add_child(ml)
		_mat_labels[m] = ml
	var irow := HBoxContainer.new()
	irow.add_theme_constant_override("separation", 4)
	lv.add_child(irow)
	irow.add_child(UITheme.icon_rect("icon_ingredient", 22))
	_ing_label = UITheme.label("0", UITheme.SIZE_SMALL)
	irow.add_child(_ing_label)
	irow.add_child(UITheme.icon_rect("icon_crate", 22))
	_crate_label = UITheme.label("0", UITheme.SIZE_SMALL)
	irow.add_child(_crate_label)
	lv.add_child(UITheme.label("UNSECURED - EXTRACT!", UITheme.SIZE_SMALL, UITheme.TEXT_DIM))

	# v0.7.3: Shoggoth Remote Control. v0.9.1: under the top-left panel, over the sky (by the pig's
	# feet it covered the truck); _update_remote() keeps it under the panel
	var rrow := HBoxContainer.new()
	rrow.name = "RemoteRow"
	rrow.position = Vector2(10, 150)
	_remote_row = rrow
	rrow.add_theme_constant_override("separation", 10)
	rrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(rrow)
	_remote_btn = UITheme.button("")
	_remote_btn.name = "RemoteButton"
	_remote_btn.icon = Art.frame_texture("icon_shoggoth")
	_remote_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_remote_btn.expand_icon = true                      # v0.9.52: the icons are drawn larger than they are shown
	_remote_btn.custom_minimum_size = Vector2(0, 42)
	_remote_btn.add_theme_font_size_override("font_size", 16)
	_remote_btn.focus_mode = Control.FOCUS_NONE         # Space fires; it mustn't press this too
	_remote_btn.tooltip_text = "Shoggoth Remote Control: the Shoggoth drives the pig (aims, burns, vents, swaps tanks and starts the truck) and eats 1 cut of meat in 5 while it does. [R] does the same."
	_remote_btn.pressed.connect(func():
		if run.remote and (run.state == RunController.State.RUNNING or run.state == RunController.State.EXTRACTING):
			run.remote.toggle())
	rrow.add_child(_remote_btn)
	# v0.9.63: the Shoggoth's panel: when it starts the truck (the same four rows as the 8-BALL tab)
	_call_btn = UITheme.button("TRUCK CALL")
	_call_btn.name = "RemoteCallButton"
	_call_btn.custom_minimum_size = Vector2(0, 42)
	_call_btn.add_theme_font_size_override("font_size", 16)
	_call_btn.focus_mode = Control.FOCUS_NONE
	_call_btn.tooltip_text = "When the Shoggoth starts the truck."
	_call_btn.pressed.connect(func(): _call_panel.visible = not _call_panel.visible)
	rrow.add_child(_call_btn)
	_call_panel = PanelContainer.new()
	_call_panel.name = "RemoteCallPanel"
	_call_panel.visible = false
	_call_panel.custom_minimum_size = Vector2(430, 0)
	_root.add_child(_call_panel)
	var cv := VBoxContainer.new()
	_call_panel.add_child(cv)
	cv.add_child(UITheme.label("THE SHOGGOTH STARTS THE TRUCK WHEN:", UITheme.SIZE_SMALL, REMOTE_COLOR))
	_call_rows = RemoteCallRows.new()
	_call_rows.name = "RemoteCalls"
	cv.add_child(_call_rows)
	_remote_label = UITheme.label("", UITheme.SIZE_SMALL, REMOTE_COLOR)
	_remote_label.name = "RemoteLabel"
	_remote_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_remote_label.add_theme_constant_override("outline_size", 6)
	_remote_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	rrow.add_child(_remote_label)

	_hint_label = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	_hint_label.position = Vector2(0, 692)
	_hint_label.size = Vector2(1280, 24)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(_hint_label)

	# v0.9.63: what was picked up and what the Shoggoth scrapped: three lines at the foot of this
	# window (they floated over the field where they fell)
	for i in FEED_LINES:
		var fl := UITheme.label(" ", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
		fl.name = "Feed%d" % i
		fl.custom_minimum_size.x = 250.0
		fl.clip_text = true
		lv.add_child(fl)
		_feed_labels.append(fl)
	# v0.9.63: a reaction's name, once, under the notices, with what it does in small text below it
	_react = UITheme.label("", UITheme.SIZE_BIG, UITheme.HOT)
	_react.name = "Reaction"
	_react.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_react.add_theme_constant_override("outline_size", 8)
	_react.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_react.modulate.a = 0.0
	_root.add_child(_react)
	_react_say = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT)
	_react_say.name = "ReactionSays"
	_react_say.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_react_say.add_theme_constant_override("outline_size", 6)
	_react_say.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_react_say.modulate.a = 0.0
	_root.add_child(_react_say)
	_banner = UITheme.label("", UITheme.SIZE_HUGE, UITheme.ACCENT)
	_banner.position = Vector2(0, 250)
	_banner.size = Vector2(1280, 60)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_theme_constant_override("outline_size", 12)
	_banner.modulate.a = 0.0
	_banner.pivot_offset = Vector2(640, 30)
	Settings.screen_resized.connect(_fit_hud)        # v0.9.56: the HUD keeps to the screen's edges, whatever its size
	_fit_hud.call_deferred(Settings.screen_size())
	_root.add_child(_banner)

	_build_result()
	_menu = (load("res://scenes/ui/game_menu.tscn") as PackedScene).instantiate()
	_root.add_child(_menu)
	_menu.run_loadout = run.lo
	_menu.resumed.connect(_on_menu_closed)
	_menu.abandon_requested.connect(_on_abandon)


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
	v.add_theme_constant_override("separation", 12)
	panel.add_child(v)
	return [holder, v]


func _on_menu_closed() -> void:
	get_tree().paused = false


func _on_abandon() -> void:
	get_tree().paused = false
	run.abandon()


func _build_result() -> void:
	var made := _centered_panel(Vector2(700, 0))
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
	_result_body.custom_minimum_size = Vector2(640, 0)
	_result_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_result_meters = HBoxContainer.new()                  # v0.9.71: the whole run, and on bosses
	_result_meters.name = "Meters"
	_result_meters.add_theme_constant_override("separation", 16)
	_result_meters.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(_result_meters)
	_result_scroll = ScrollContainer.new()
	_result_scroll.name = "ResultScroll"
	_result_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_result_scroll.custom_minimum_size = Vector2(660, 0)
	_result_scroll.add_child(_result_body)
	v.add_child(_result_scroll)
	# v0.7.1: the debug log, for sending in a run
	var lr := HBoxContainer.new()
	lr.add_theme_constant_override("separation", 8)
	lr.name = "LogRow"
	v.add_child(lr)
	_log_copy = UITheme.button("COPY RUN LOG")
	_log_copy.custom_minimum_size = Vector2(0, 38)
	_log_copy.add_theme_font_size_override("font_size", 16)
	_log_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_copy.tooltip_text = "Copies this run's debug log (the kit, every few seconds of the fight, hits, overheats, drops, the haul) to paste where you like."
	_log_copy.pressed.connect(func():
		if DebugLog.copy_run():
			_log_copy.text = "COPIED!")
	lr.add_child(_log_copy)
	var lf := UITheme.button("OPEN LOG FOLDER")
	lf.custom_minimum_size = Vector2(0, 38)
	lf.add_theme_font_size_override("font_size", 16)
	lf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lf.tooltip_text = "Opens the folder with the session log files."
	lf.pressed.connect(DebugLog.open_folder)
	lr.add_child(lf)
	var back := UITheme.button("BACK TO THE SMOKEHOUSE  [ENTER]")
	_back = back
	back.name = "BackButton"
	back.tooltip_text = "Enter, Space or E"
	back.custom_minimum_size = Vector2(0, 54)
	back.pressed.connect(func(): run.return_to_hub())
	v.add_child(back)


# ======================================================================= per-frame
## v0.9.22: the stat window's two sizes. Big is the panel as it was; small drops every number and word
## and leaves the hearts, the shields, each tank's fuel icon and bar, and the heat bar. [H] toggles it
## and Settings remembers.
func _apply_hud_size() -> void:
	for w in _words:
		if is_instance_valid(w):
			w.visible = not Settings.hud_small


func hud_small() -> bool:
	return Settings.hud_small


func toggle_hud_size() -> void:
	Settings.set_value("hud_small", not Settings.hud_small)
	_apply_hud_size()
	Sfx.play("ui_click", -10.0)


## v0.9.28: the map's rule, shown under the top bar for the run's first RULE_SHOW seconds, then as its name only.
const RULE_SHOW := 12.0
func rule_line(rule_name: String, desc: String, color: Color) -> void:
	_rule_label.text = "%s: %s" % [rule_name, desc]
	_rule_label.set_meta("short", rule_name)
	_rule_label.add_theme_color_override("font_color", color)
	_rule_label.visible = true
	_rule_t = RULE_SHOW


## v0.9.71: the meter in the fight. Bars are shares of the whole fight; the figure at the top and the one on each
## bar are damage a second over the last METER_WINDOW seconds. N: what bosses took. V: by fuel.
func update_meter(force := false) -> void:
	_meter_t -= METER_EVERY if force else 0.0
	var src: Dictionary = (Enemy.tally_fuel_boss if meter_fuels else Enemy.tally_boss) if meter_tab == 1 else (Enemy.tally_fuel if meter_fuels else Enemy.tally)
	_meter_samples.append([run.clock, src.duplicate()])
	while _meter_samples.size() > 1 and float(_meter_samples[0][0]) < run.clock - METER_WINDOW:
		_meter_samples.pop_front()
	var old: Dictionary = _meter_samples[0][1]
	var span := maxf(0.25, run.clock - float(_meter_samples[0][0]))
	var rate := {}
	var total_rate := 0.0
	for k in src:
		rate[k] = maxf(0.0, (float(src[k]) - float(old.get(k, 0.0))) / span)
		total_rate += float(rate[k])
	_meter.title = "ON BOSSES" if meter_tab == 1 else "DAMAGE"
	_meter.tab = meter_tab
	_meter.names = run.fuel_look() if meter_fuels else {}
	_meter.right = "%s/S" % DpsMeter.short(total_rate)
	_meter.foot = "[M] HIDE   [N] %s   [V] %s" % ["ALL" if meter_tab == 1 else "BOSS", "CHANNELS" if meter_fuels else "FUELS"]
	_meter.show_tally(src, ({} if meter_tab == 1 else (Enemy.tally_fuel_boss if meter_fuels else Enemy.tally_boss)), rate)
	_meter_panel.reset_size()
	_meter_panel.position = Vector2(_sw - 10.0 - _meter_panel.size.x, _loot_panel.position.y + _loot_panel.size.y + 6.0)
	_wave_label.position.y = maxf(330.0, _meter_panel.position.y + _meter_panel.size.y + 6.0) if _meter_panel.visible else 330.0


func meter_flip(what: String) -> void:
	match what:
		"meter":
			Settings.set_value("dps_meter", not Settings.dps_meter)
			_meter_panel.visible = Settings.dps_meter
		"meter_tab":
			meter_tab = 1 - meter_tab
		"meter_view":
			meter_fuels = not meter_fuels
	_meter_samples.clear()           # (the samples are of one view)
	update_meter()
	Sfx.play("ui_click", -10.0)


func _process(delta: float) -> void:
	_tick_feed(delta)
	_meter_t += delta
	if _meter_t >= METER_EVERY and _meter_panel != null and not (_result_panel and _result_panel.visible):
		_meter_t = 0.0
		if _meter_panel.visible:
			update_meter()
	_tick_reaction(delta)
	if _rule_t > 0.0:
		_rule_t -= delta
		if _rule_t <= 0.0:
			_rule_label.text = "MAP RULE: %s" % String(_rule_label.get_meta("short", ""))
			_rule_label.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	if _result_panel and _result_panel.visible:
		_result_t += delta
		# v0.7.7: the Magic 8-Ball goes back by itself and starts the next run
		if GameState.eightball_on() and run.eb_run and not _menu.visible and not _eb_left:      # v0.9.38: only the 8-Ball's own runs
			var left := Balance.EIGHTBALL_RESULT_WAIT - _result_t
			_back.text = "BACK TO THE SMOKEHOUSE  [ENTER]  ·  8-BALL %d" % int(ceil(maxf(0.0, left)))
			if left <= 0.0:
				_eb_left = true
				run.return_to_hub()
	if run == null or run.player == null:
		return
	var p: Player = run.player
	for i in _hearts.size():
		_hearts[i].modulate = Color.WHITE if i < p.hp else Color(0.149, 0.192, 0.224, 0.8)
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
	for i in _tank_rows.size():
		var r: Dictionary = _tank_rows[i]
		var cap: float = th.tanks[i]["capacity"]
		r["bar"].set_values(th.fuel[i], cap)
		r["bar"].flash = th.dry and i == th.active
		var on := i == th.active
		r["key"].text = "▶" if on else "%d" % (i + 1)
		r["key"].add_theme_color_override("font_color", UITheme.ACCENT if on else UITheme.TEXT_DIM)
		r["label"].text = "%s %d" % [r["name"], int(th.fuel[i])]
		r["label"].add_theme_color_override("font_color", UITheme.TEXT if on else UITheme.TEXT_DIM)
		# v0.9.22: the small HUD has no key label, so the fuel icon carries the selection (bright vs dimmed)
		r["icon"].modulate = Color.WHITE if on or not Settings.hud_small else Color(0.45, 0.45, 0.45)
	_heat_bar.set_values(th.heat, th.heat_cap)
	_heat_bar.flash = th.overheated() or th.locked_out()
	_heat_bar.fill_color = Color("ff3a2a") if th.warm() else Color("ff8a1f")
	# v0.9.9: the lockout, and Fixated / Pent-Up when they're building
	var extra := ""
	if th.focus() > 0.005:
		extra += "  FIX +%d%%" % int(round(th.focus() * 100.0))
	if th.pent() > 0.005:
		extra += "  PENT +%d%%" % int(round(th.pent() * 100.0))
	_heat_label.text = ("LOCKED %.1fS" % th.lock_left() if th.locked_out() else ("REDLINE! LET GO TO VENT" if th.redline() else ("OVERHEAT!" if th.overheated() else ("HOT" if th.warm() else "HEAT %d%%" % int(100.0 * th.heat / th.heat_cap))))) + extra
	_heat_label.add_theme_color_override("font_color", UITheme.BAD if th.warm() else UITheme.TEXT_DIM)
	_threat_label.text = "THREAT %d" % run.threat_level
	_time_label.text = UITheme.time_text(run.elapsed)
	if run.smoker_total > 0:
		_smoker_label.text = "SMOKER: %d CUTS · %d%% COOKED" % [run.smoker_total, int(run.cook_frac() * 100.0)]
	else:
		_smoker_label.text = "SMOKER EMPTY"
	var mtxt := ""
	if not run.mutators.is_empty():
		var names := []
		for id in run.mutators:
			names.append(String(EndgameDB.MUTATORS[id]["name"]).to_upper())
		mtxt = ("GAUNTLET: " if run.gauntlet else "INFESTED: ") + ", ".join(PackedStringArray(names))
	if run.mutagen > 0:
		mtxt += ("  ·  " if mtxt != "" else "") + "ELITE CHEM +%d" % (run.mutagen * Balance.MUTAGEN_CHEM)
	_mut_label.visible = mtxt != ""
	_mut_label.text = mtxt
	_meat_label.text = "%d RAW CUTS" % run.raw_count()
	for m in _mat_labels:
		_mat_labels[m].text = str(int(run.mats[m]))
	var ni := 0
	for k in run.ings:
		ni += int(run.ings[k])
	_ing_label.text = str(ni)
	_crate_label.text = str(run.salvage.size())
	_loot_panel.position.x = _sw - 10.0 - _loot_panel.size.x
	_update_wave_warn(th)
	var extracting: bool = run.state == RunController.State.EXTRACTING
	_extract_label.visible = extracting
	if extracting:
		if run.horned:
			_extract_label.text = "ALL IN! X%d MEAT · TRUCK IN %d" % [int(Balance.HOT_MEAT), int(ceil(run.extract_timer))]
		elif run.extract_quiet:
			_extract_label.text = "QUIET EXIT · TRUCK IN %d" % int(ceil(run.extract_timer))
		else:
			_extract_label.text = "TRUCK IN %d · HORN AT %d  [E] QUIET" % [int(ceil(run.extract_timer)), int(Balance.HOT_WINDOW)]
		_extract_label.modulate.a = 0.65 + 0.35 * sin(Time.get_ticks_msec() / 120.0)
	elif run.warmup():
		_extract_label.visible = true
		_extract_label.text = "WARM-UP WAVE · DOUBLE MEAT %d" % int(ceil(Balance.THREAT_INTERVAL - (run.elapsed - run.start_elapsed)))
		_extract_label.modulate.a = 0.85
	var hint := "HOLD [LMB] BURN   ·   "
	if th.tanks.size() > 1:
		hint += "[Q]/[WHEEL]/[1-%d] SWAP TANK   ·   " % th.tanks.size()
	if run.state == RunController.State.RUNNING:
		hint += "[E] START THE TRUCK   ·   "
	elif run.state == RunController.State.EXTRACTING and not run.horned and not run.extract_quiet:
		hint += "[E] QUIET EXIT (NO HORN)   ·   "
	_update_remote()
	var live := run.state == RunController.State.RUNNING or run.state == RunController.State.EXTRACTING
	if not live:
		pass
	elif run.remote and run.remote.on:
		hint = "THE SHOGGOTH IS DRIVING   ·   [R] TAKE THE CONTROLS   ·   "
		if run.state == RunController.State.RUNNING:
			hint += "[E] START THE TRUCK   ·   "
	else:
		hint += "[R] SHOGGOTH REMOTE   ·   "
	_hint_label.text = hint + "[TAB] FLAMETHROWER   ·   [ESC] PAUSE"


## v0.9.25: "INCOMING: 2 SHIELDED, 1 ARMORED, 3 FLESH" for the wave WAVE_WARN s out, and which worn tank
## suits what's coming when it isn't the one loaded (the swap is the read).
func _update_wave_warn(th: Flamethrower) -> void:
	var live := run.state == RunController.State.RUNNING or run.state == RunController.State.EXTRACTING
	if not live or run.next_wave.is_empty() or run.wave_in() > Balance.WAVE_WARN:
		_wave_label.visible = false
		return
	var pools := run.next_wave_pools()
	var parts := []
	if int(pools["shield"]) > 0:
		parts.append("[color=#5fe0ff]%d SHIELDED[/color]" % int(pools["shield"]))
	if int(pools["armor"]) > 0:
		parts.append("[color=#ffb24a]%d ARMORED[/color]" % int(pools["armor"]))
	if int(pools["flesh"]) > 0:
		parts.append("[color=#ff8aa0]%d FLESH[/color]" % int(pools["flesh"]))
	var txt := "[right][color=#%s]INCOMING %d[/color]  %s" % [UITheme.TEXT_DIM.to_html(false), int(ceil(run.wave_in())), "  ".join(PackedStringArray(parts))]
	# the pool that decides the wave, and the tank that does most to it
	var pool := "health"
	if int(pools["shield"]) >= maxi(int(pools["armor"]), int(pools["flesh"])) and int(pools["shield"]) > 0:
		pool = "shield"
	elif int(pools["armor"]) >= int(pools["flesh"]) and int(pools["armor"]) > 0:
		pool = "armor"
	if th.tanks.size() > 1:
		var best := -1
		var best_v := 0.0
		for i in th.tanks.size():
			var fd: Dictionary = FuelDB.FUELS.get(String(th.tanks[i].get("fuel", "")), {})
			var v := float(fd.get("mult_" + pool, 1.0)) * float(th.tanks[i].get("dmg", 1.0))
			if th.fuel[i] >= 1.0 and v > best_v:
				best_v = v
				best = i
		if best >= 0 and best != th.active:
			txt += "\n[color=#%s]SWAP TO %s [%d][/color]" % [UITheme.ACCENT.to_html(false), String(th.tanks[best]["name"]).to_upper(), best + 1]
	txt += "[/right]"
	_wave_label.text = txt
	_wave_label.visible = true


## v0.7.3: the Shoggoth's line under the clock and its button.
func _update_remote() -> void:
	if _tl and _remote_row:
		_remote_row.position = Vector2(_tl.position.x, _tl.get_rect().end.y + 6)
	var rc := run.remote
	var live := rc != null and (run.state == RunController.State.RUNNING or run.state == RunController.State.EXTRACTING)
	_remote_btn.visible = live
	_call_btn.visible = live
	_call_panel.visible = _call_panel.visible and live
	_call_panel.position = Vector2(_remote_row.position.x, _remote_row.position.y + 48.0)
	if rc == null:
		_remote_label.visible = false
		return
	_remote_btn.text = "SHOGGOTH [R]: DRIVING" if rc.on else "SHOGGOTH [R]: OFF"
	_remote_btn.modulate = Color(0.75, 1.25, 0.7) if rc.on else Color.WHITE
	_remote_label.visible = live and (rc.on or rc.eaten > 0 or GameState.eightball_on())
	if not _remote_label.visible:
		return
	var truck := ""
	if rc.called != "":
		truck = "IT STARTED THE TRUCK"
	elif run.state == RunController.State.RUNNING and rc.on:
		truck = ("TRUCK AT THREAT %d" % int(ceil(rc.truck_at))) if rc.truck_at > 0.0 else ""      # (v0.9.63: the rest is on TRUCK CALL)
	var parts := ["ATE %d CUT%s" % [rc.eaten, "" if rc.eaten == 1 else "S"]]
	if truck != "":
		parts.append(truck)
	if GameState.eightball_on():
		parts.append("8-BALL [B]: ANOTHER RUN AFTER THIS")
	_remote_label.text = "  ·  ".join(PackedStringArray(parts))
	_remote_label.modulate.a = (0.75 + 0.25 * sin(Time.get_ticks_msec() / 260.0)) if rc.on else 0.8


## v0.7.3: the controls changed hands (not at the start of a run).
func on_remote_toggled(on: bool) -> void:
	banner("THE SHOGGOTH TAKES THE CONTROLS" if on else "YOU HAVE THE CONTROLS", REMOTE_COLOR if on else UITheme.ACCENT, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	# v0.7.5: Enter, Space or E leave the result screen (after a moment, so a key still held
	# from the fight doesn't skip it)
	if _result_panel.visible and not _menu.visible and _result_t >= RESULT_KEY_DELAY \
			and (event.is_action_pressed("ui_accept") or event.is_action_pressed("extract")):
		get_viewport().set_input_as_handled()
		run.return_to_hub()
		return
	for act in ["meter", "meter_tab", "meter_view"]:      # v0.9.71
		if not _menu.visible and not _result_panel.visible and event.is_action_pressed(act) and (act == "meter" or Settings.dps_meter):
			meter_flip(act)
			get_viewport().set_input_as_handled()
			return
	if not _menu.visible and not _result_panel.visible and event.is_action_pressed("hud_size"):     # v0.9.22
		toggle_hud_size()
		get_viewport().set_input_as_handled()
		return
	if not _menu.visible and event.is_action_pressed("eightball") and not GameState.eightball.is_empty():
		# v0.7.7: B switches the 8-Ball on or off for the runs after this one
		GameState.set_eightball(not GameState.eightball_on())
		banner("8-BALL ON: ANOTHER RUN AFTER THIS" if GameState.eightball_on() else "8-BALL OFF", UITheme.ACCENT, 1.2)
		get_viewport().set_input_as_handled()
		return
	if _menu.visible or _result_panel.visible:
		return
	if event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()


## v0.6.10: caught before the GUI (Tab is also the "next control" key), as in the Smokehouse.
## v0.7.4: F1 pauses the run and opens the guide.
func _input(event: InputEvent) -> void:
	if not _menu.visible and not _result_panel.visible and event.is_action_pressed("guide"):
		_pause_tree()
		_menu.open_guide_only("runs")
		get_viewport().set_input_as_handled()
		return
	if _menu.visible or _result_panel.visible or not event.is_action_pressed("status"):
		return
	_pause_tree()
	_menu.open_status_only(run.lo)
	get_viewport().set_input_as_handled()


# ======================================================================= API used by run.gd
## Opens the pause menu (or closes it if it is open).
func toggle_pause() -> void:
	if _result_panel.visible:
		return
	if _menu.visible:
		_menu.close()
		return
	_pause_tree()
	_menu.open("run", "%s  ·  THREAT %d  ·  %s" % [String(run.dest["name"]).to_upper(), run.threat_level, UITheme.time_text(run.elapsed)])


func is_paused_menu_open() -> bool:
	return _menu.visible


func _pause_tree() -> void:
	get_tree().paused = true
	Sfx.set_flame(false)


## v0.9.63: a line for the feed in the RAW CUTS window (newest at the bottom; a line fades after
## FEED_SECONDS).
func feed_has(key: String) -> bool:
	for e in _feed:
		if String(e.get("key", "")) == key:
			return true
	return false


func feed(text: String, color: Color = UITheme.TEXT, key := "") -> void:
	if key != "":                         # a line with a key replaces the last one with that key
		for e in _feed:
			if String(e.get("key", "")) == key:
				_feed.erase(e)
				break
	_feed.append({"text": text, "color": color, "t": FEED_SECONDS, "key": key})
	while _feed.size() > FEED_LINES:
		_feed.pop_front()
	_show_feed()


func _show_feed() -> void:
	for i in FEED_LINES:
		var l: Label = _feed_labels[i]
		var k := i - (FEED_LINES - _feed.size())
		if k < 0:
			l.text = " "
			continue
		var e: Dictionary = _feed[k]
		l.text = String(e["text"])
		l.add_theme_color_override("font_color", e["color"])
		l.modulate.a = clampf(float(e["t"]) / 0.8, 0.0, 1.0)


func _tick_feed(delta: float) -> void:
	if _feed.is_empty():
		return
	for e in _feed:
		e["t"] = float(e["t"]) - delta
	while not _feed.is_empty() and float(_feed[0]["t"]) <= 0.0:
		_feed.pop_front()
	_show_feed()


## v0.9.63: a fuel reaction went off: its name once (with a count while it keeps going off), what
## it does in small text under it. One line for the whole field, just under the notices.
func reaction(id: String, text: String, says: String, color: Color) -> void:
	if id == _react_id and _react_t > 0.0:
		_react_n += 1
	else:
		_react_id = id
		_react_n = 1
	_react_t = REACT_SECONDS
	_react.text = text if _react_n <= 1 else "%s x%d" % [text.trim_suffix("!"), _react_n]
	_react.add_theme_color_override("font_color", color)
	_react_say.text = says
	_react.modulate.a = 1.0
	_react_say.modulate.a = 1.0


func _tick_reaction(delta: float) -> void:
	if _react_t <= 0.0:
		return
	_react_t -= delta
	var a := clampf(_react_t / 0.4, 0.0, 1.0)
	_react.modulate.a = a
	_react_say.modulate.a = a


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


func loot_anchor() -> Vector2:
	return _loot_icon.get_global_rect().get_center()


func pulse_loot() -> void:
	_meat_label.modulate = Color(1.8, 1.8, 1.2)
	var tw := create_tween()
	tw.tween_property(_meat_label, "modulate", Color.WHITE, 0.25)


## v0.9.34: "CLOSE 17% · LONG RANGE 40% · ON ELITES 55% · FIRED HOT 35%" from a run's condition counters.
static func cond_text(c: Dictionary) -> String:
	var land := float(c.get("land", 0))
	var vol := float(c.get("vol", 0))
	if land <= 0.0 or vol <= 0.0:
		return ""
	return "CLOSE %d%%  ·  LONG RANGE %d%%  ·  ON ELITES %d%%  ·  FIRED HOT %d%%" % [roundi(100.0 * float(c.get("close", 0)) / land),
		roundi(100.0 * float(c.get("far", 0)) / land), roundi(100.0 * float(c.get("elite", 0)) / land), roundi(100.0 * float(c.get("hot", 0)) / vol)]


## v0.9.67: the result screen's DAMAGE line: the share of the run's damage that landed down each channel
## (Enemy.tally), largest first, channels under 1% left out. "" when nothing was dealt.
const CHANNEL_NAMES := {"burn:gun": "GUN STACKS", "burn:set": "SET STACKS", "burn:exotic": "EXOTIC STACKS", "burn:reaction": "REACTION STACKS", "burn:gear": "GEAR STACKS", "burn:spread": "SPREAD STACKS",
	"burn": "STACKS", "flash": "FLASHPOINT", "blast": "BLASTS", "reaction": "REACTIONS", "exotic": "EXOTIC", "set": "SET", "gear": "GEAR", "overkill": "OVERKILL"}
const CHANNELS_SHOWN := 5
const NBSP := "\u00a0"
static func channel_text(ch: Dictionary) -> String:
	var total := 0.0
	for k in ch:
		total += float(ch[k])
	if total <= 0.0:
		return ""
	var keys := ch.keys()
	keys.sort_custom(func(a, b): return float(ch[a]) > float(ch[b]))
	# v0.9.69: at most CHANNELS_SHOWN by name and the rest as OTHER; a name and its number never part at a line's end
	var parts := PackedStringArray()
	var other := 0.0
	for k in keys:
		var pct := int(round(100.0 * float(ch[k]) / total))
		if pct < 1:
			continue
		if parts.size() < CHANNELS_SHOWN:
			parts.append(("%s %d%%" % [String(CHANNEL_NAMES.get(k, String(k).to_upper())), pct]).replace(" ", NBSP))
		else:
			other += float(ch[k])
	if other > 0.0 and int(round(100.0 * other / total)) >= 1:
		parts.append(("OTHER %d%%" % int(round(100.0 * other / total))).replace(" ", NBSP))
	return "   ".join(parts)


## v0.9.71: the result screen's two meters: the whole run, and on bosses (none if no boss was hurt). The figures
## at the top are the total dealt and the average damage a second.
func fill_result_meters(r: Dictionary) -> void:
	for c in _result_meters.get_children():
		_result_meters.remove_child(c)
		c.queue_free()
	_meter_panel.visible = false
	for spec in [["DAMAGE", r.get("channels", {})], ["ON BOSSES", r.get("channels_boss", {})]]:
		var t: Dictionary = spec[1]
		var total := 0.0
		for k in t:
			total += float(t[k])
		if total <= 0.0:
			continue
		var m := DpsMeter.new()
		m.name = String(spec[0]).capitalize().replace(" ", "")
		m.title = String(spec[0])
		m.custom_minimum_size.x = 316.0
		m.right = "%s   %s/S" % [DpsMeter.short(total), DpsMeter.short(total / maxf(1.0, float(r.get("time", 0.0))))] if String(spec[0]) == "DAMAGE" else DpsMeter.short(total)
		m.show_tally(t)
		_result_meters.add_child(m)
	_result_meters.visible = _result_meters.get_child_count() > 0


func show_result(r: Dictionary) -> void:
	get_tree().paused = false
	_menu.visible = false
	_result_panel.visible = true
	_result_t = 0.0
	_eb_left = false
	_back.text = "BACK TO THE SMOKEHOUSE  [ENTER]"
	_log_copy.get_parent().visible = DebugLog.enabled
	_log_copy.text = "COPY RUN LOG"
	var extracted: bool = r["extracted"]
	if extracted:
		_result_title.text = "EXTRACTED!"
		_result_title.add_theme_color_override("font_color", UITheme.GOOD)
		_result_sub.text = "The food truck peels away with you and the haul. Sauce the raw meat before it spoils."
		Sfx.play("buy", 0.0, 0.0)
	else:
		_result_title.text = "ROASTED"
		_result_title.add_theme_color_override("font_color", UITheme.BAD)
		_result_sub.text = "Raw meat and salvage are gone. Some materials were lost. The smoker batch came out overcooked."
	var dim := "[color=#a8977c]%s[/color]   "
	var lines := []
	lines.append(dim % "SURVIVED" + UITheme.time_text(r["time"]) + "     " + dim % "THREAT" + str(r["threat"]) + "     " + dim % "KILLS" + str(r["kills"]))
	var cline := cond_text(r.get("cond", {}))                # v0.9.34: how much of the fuel met each condition
	if cline != "":
		lines.append(dim % "YOUR FUEL" + cline)
	fill_result_meters(r)                                    # v0.9.71: the meter replaces the DAMAGE and ON BOSSES lines
	var good := "#8fe06a"
	var bad := "#ff4a3a"
	lines.append(dim % "RAW MEAT" + "[color=%s]%d cuts %s[/color]" % [good if extracted else bad, int(r.get("raw_count", 0)), "brought home" if extracted else "lost"])
	var share: float = r.get("lost_share", 0.0)
	var mparts := []
	for m in WorldDB.MAT_ORDER:
		var got := int(floor(float(r["mats"].get(m, 0.0)) * (1.0 - share)))
		mparts.append("%d %s" % [got, String(WorldDB.MATERIALS[m]["name"]).to_upper()])
	lines.append(dim % "MATERIALS" + ", ".join(PackedStringArray(mparts)) + ("" if share <= 0.0 else "  [color=%s](-%d%%)[/color]" % [bad, int(share * 100.0)]))
	var ni := 0
	for k in r["ingredients"]:
		ni += int(r["ingredients"][k])
	if ni > 0:
		lines.append(dim % "INGREDIENTS" + "%d" % int(r.get("ingredients_banked", floor(ni * (1.0 - share)))))
	var names: Array = r.get("salvage_names", [])
	var filt: Dictionary = r.get("filtered", {})
	if extracted and int(filt.get("n", 0)) > 0:
		# v0.6.7: the loot filter scrapped some of it on the way home
		var kept := names.duplicate()
		for nm in r.get("filtered_names", []):
			kept.erase(nm)
		names = kept
	if names.size() > 0:
		# v0.7.5: a count by tier, not every part's name (a long haul pushed the leave button off screen)
		var kept_items: Array = r.get("salvage", [])
		if extracted and int(filt.get("n", 0)) > 0:
			kept_items = kept_items.filter(func(it): return GameState.loot_keeps(it))
		lines.append(dim % "SALVAGE" + salvage_summary(kept_items if not kept_items.is_empty() else r.get("salvage", []), names.size())
			+ ("" if extracted else "  [color=%s](LOST)[/color]" % bad))
	if extracted and int(filt.get("n", 0)) > 0:
		lines.append(dim % (String(GameState.filter_for()["name"])) + "[color=#a8977c]scrapped %d for %s[/color]" % [int(filt["n"]), GameState.gains_text(filt).to_lower()])
	if extracted and int(r.get("over_parts", 0)) > 0:     # v0.9.84: a kill drops KILL_PARTS_MAX parts at most
		lines.append(dim % "OVER THE LIMIT" + "[color=#a8977c]%d more parts came home as scrap, for %s[/color]" % [int(r["over_parts"]), GameState.gains_text(r.get("over", {})).to_lower()])
	if int(r.get("overflow", 0)) > 0:                     # v0.8.2: storage caps apply to run loot
		lines.append(dim % "STORAGE FULL" + "[color=#a8977c]sold what didn't fit for %s (build the Shed and Pantry higher to keep more)[/color]" % UITheme.money(int(r["overflow"])))
	if String(r.get("boosts", "")) != "":                 # v0.9.50: the cats' boosts
		lines.append(dim % "CATS" + "[color=%s]%s[/color]" % [good, String(r["boosts"]).to_upper()])
	if String(r.get("feast", "")) != "":                  # v0.8.2
		lines.append(dim % "FEAST" + "[color=%s]%s[/color]" % [good, String(r["feast"])])
	# v0.7.7: the turf's reputation, and a START THREAT run
	if float(r.get("rep_gain", 0.0)) > 0.0 and WorldDB.FACTIONS.has(String(r.get("rep_fac", ""))):
		var rf := String(r["rep_fac"])
		var pr := Market.rep_progress(rf)
		var lvl := Market.rep_level(rf)
		lines.append(dim % "REPUTATION" + "[color=%s]+%d %s[/color]  [color=#a8977c](level %d%s)[/color]" % [good, int(round(float(r["rep_gain"]))),
			WorldDB.FACTIONS[rf]["name"], lvl, ("" if lvl >= Balance.REP_LEVELS.size() else ", %d / %d to the next" % [int(pr.x), int(pr.y)])])
		if float(r.get("rival_loss", 0.0)) >= 0.5 and WorldDB.FACTIONS.has(String(r.get("rival_fac", ""))):      # v0.9.28: the rival hears of it
			lines.append(dim % "RIVAL" + "[color=#d08a6a]-%d %s[/color]" % [int(round(float(r["rival_loss"]))), WorldDB.FACTIONS[String(r["rival_fac"])]["name"]])
	var xb: Dictionary = r.get("exo_banked", {})          # v0.7.8: exotic materials (a death keeps what materials keep)
	if not (r.get("exo_mats", {}) as Dictionary).is_empty():
		var xs := []
		for xm in r["exo_mats"]:
			xs.append("%d %s" % [int(xb.get(xm, 0)), String(ExoticDB.MATERIALS[xm]["name"]).to_upper()])
		lines.append(dim % "EXOTIC" + "[color=#%s]%s[/color]%s" % [ItemDB.EXOTIC_COLOR, ", ".join(PackedStringArray(xs)), "" if extracted else "  [color=%s](THE REST LOST)[/color]" % bad])
	# v0.9.88: the named materials the run banked, the rarest first (Black Ichor, trophies, the place's, the mutants')
	var nb: Dictionary = r.get("named_banked", {})
	if not (r.get("named", {}) as Dictionary).is_empty():
		var order := {"rare": 0, "trophy": 1, "place": 2, "mutant": 3}
		var ids: Array = (r["named"] as Dictionary).keys()
		ids.sort_custom(func(a, b): return int(order.get(RecipeDB.family(a), 9)) < int(order.get(RecipeDB.family(b), 9)))
		var ns := []
		for nid in ids:
			ns.append("[color=#%s]%d %s[/color]" % [RecipeDB.color(nid).to_html(false), int(nb.get(nid, 0)), RecipeDB.mat_name(nid).to_upper()])
		lines.append(dim % "MATERIALS" + ", ".join(PackedStringArray(ns)) + ("" if extracted else "  [color=%s](THE REST LOST)[/color]" % bad))
	if int(r.get("flux_banked", 0)) > 0:                   # v0.9.18: bosses drop Flux
		lines.append(dim % "FAVOR" + "[color=%s]+%d[/color]  [color=#a8977c](the map's faction, from %d boss%s)[/color]" % [good, int(r["flux_banked"]) * Balance.FLUX_FAVOR + int(GameState.shop_bonus("flux")) * int(r["flux_banked"]), int(r.get("bosses", 0)), "" if int(r.get("bosses", 0)) == 1 else "es"])
	var od: Dictionary = r.get("order", {})                # v0.7.12: the 8-Ball's order: locked, put on, matched
	if not od.is_empty() and (int(od.get("locked", 0)) > 0 or not (od.get("on", []) as Array).is_empty() or bool(od.get("matched", false)) or not (od.get("crafted", []) as Array).is_empty()):
		var bits := []
		if String(od.get("for", "YOU")) != "YOU":               # v0.8.2: the order's recipient
			bits.append("for " + String(od["for"]).capitalize())
		if int(od.get("locked", 0)) > 0:
			bits.append("locked %d new part%s for it" % [int(od["locked"]), "" if int(od["locked"]) == 1 else "s"])
		if not (od.get("on", []) as Array).is_empty():
			bits.append("put on " + ", ".join(PackedStringArray(od["on"])))
		if not (od.get("crafted", []) as Array).is_empty():     # v0.8.1
			bits.append("crafted " + ", ".join(PackedStringArray(od["crafted"])))
		if bool(od.get("matched", false)):
			bits.append("MATCHED" + ((", next: " + String(od["next"])) if String(od.get("next", "")) != "" else ", the queue is done"))
		lines.append(dim % "8-BALL ORDER" + "[color=%s]%s[/color]" % [good, "; ".join(PackedStringArray(bits))])
	if int(r.get("start_threat", 0)) > 0:
		lines.append(dim % "STARTED AT" + "threat %d" % int(r["start_threat"]))
	if String(r.get("goal", "")) != "":                  # v0.8.4: the goal this run worked
		var gtxt := String(r["goal"])
		if bool(r.get("goal_paused", false)):
			gtxt += "  [color=%s](paused for %d minutes: on to the next goal)[/color]" % [bad, int(Balance.GOAL_PAUSE / 60.0)]
		elif int(r.get("goal_lowered", 0)) > 0:
			gtxt += "  [color=%s](%d deaths in a row: now %d threat lower)[/color]" % [bad, Balance.GOAL_DEATHS, int(r["goal_lowered"])]
		elif int(r.get("goal_death", 0)) > 0:
			gtxt += "  [color=%s](died: %d of %d before it lowers the threat)[/color]" % [bad, int(r["goal_death"]), Balance.GOAL_DEATHS]
		elif int(r.get("goal_fail", 0)) > 0:
			gtxt += "  [color=%s](didn't move: %d of %d)[/color]" % [bad, int(r["goal_fail"]), Balance.GOAL_FAILS]
		lines.append(dim % "8-BALL GOAL" + gtxt)
	elif int(r.get("goal_lowered", 0)) > 0:
		lines.append(dim % "8-BALL" + "[color=%s]%d deaths in a row: its runs now go %d threat lower[/color]" % [bad, Balance.GOAL_DEATHS, int(r["goal_lowered"])])
	if bool(r.get("eightball_stopped", false)):
		lines.append(dim % "8-BALL" + "[color=%s]stopped: the pig kept dying at the lowest threat[/color]" % bad)
	var rshare := float(r.get("remote_share", 0.0))
	if rshare > 0.0:
		# v0.7.3: what the Shoggoth drove and its fee
		var eaten := int(r.get("remote_eaten", 0))
		lines.append(dim % "SHOGGOTH" + "[color=#8fe06a]drove %d%% of the run, ate %d cut%s of meat%s[/color]" % [int(round(rshare * 100.0)), eaten, "" if eaten == 1 else "s",
			("; it started the truck (%s)" % String(r.get("remote_called", ""))) if String(r.get("remote_called", "")) != "" else ""])
	elif extracted and names.size() >= 6 and not LootRules.rules_of(GameState.filter_for("mine")).any(func(fr): return String(fr.get("act", "")) in ["scrap", "cap"]):
		# v0.7.2: point at the loot filter when the stash is filling up
		lines.append(dim % "TIP" + "[color=#a8977c]a loot filter (Loadout tab, or the 8-BALL tab) scraps what you don't want on the way home[/color]")
	if r.get("blueprint", "") != "":
		lines.append(dim % "BLUEPRINT" + "[color=%s]%s still%s[/color]" % [good if extracted else bad,
			FuelDB.FUELS[r["blueprint"]]["name"], "" if extracted else " (LOST)"])
	var mg := int(r.get("mutagen", 0))
	if mg > 0:
		lines.append(dim % "ELITE CHEM" + "[color=#c070ff]%d[/color]" % ((mg if extracted else int(floor(mg * (1.0 - share)))) * Balance.MUTAGEN_CHEM))
	var fried := 0
	for c in r.get("fried", {}):
		fried += int(r["fried"][c][0])
	if fried > 0:
		lines.append(dim % "FRIED CUTS" + "[color=%s]%d %s[/color]" % [good if extracted else bad, fried, "ready to sell, no smoker needed" if extracted else "lost"])
	var muts: Array = r.get("mutators", [])
	if not muts.is_empty():
		var mn := []
		for id in muts:
			if EndgameDB.MUTATORS.has(id):
				mn.append(String(EndgameDB.MUTATORS[id]["name"]).to_upper())
		lines.append(dim % ("GAUNTLET" if r.get("gauntlet", false) else "INFESTED") + "[color=#c070ff]%s[/color]" % ", ".join(PackedStringArray(mn)))
	if r.get("gauntlet", false):
		var rows := GameState.board_rows(GameState.week_index())
		var rank := 0
		for i in rows.size():
			if int(rows[i]["threat"]) == int(r["threat"]) and absf(float(rows[i]["time"]) - float(r["time"])) < 0.01:
				rank = i + 1
				break
		if rank > 0:
			lines.append(dim % "BOARD" + "[color=#ffb43b]#%d of %d this week[/color]" % [rank, rows.size()])
	var st := int(r.get("smoker_total", 0))
	if st > 0:
		if extracted:
			var done := int(r.get("smoker_cooked", floor(st * float(r.get("cook_frac", 0.0)) + 0.0001)))
			lines.append(dim % "SMOKER" + "%d of %d cuts cooked and sold: [color=#%s]%s[/color]" % [done, st, UITheme.CASH.to_html(false), UITheme.money(int(r.get("sold", 0)))])
		else:
			lines.append(dim % "SMOKER" + "[color=%s]%d cuts overcooked (worth %d%%)[/color]" % [bad, st, int(Balance.OVERCOOKED_MULT * 100)])
	_result_body.text = "\n".join(PackedStringArray(lines))
	_fit_result.call_deferred()


## v0.7.5: the result lines take the room they need, up to RESULT_MAX_H, then scroll, so the
## COPY RUN LOG and BACK buttons always stay on screen.
func _fit_result() -> void:
	var h := _result_body.get_content_height()
	_result_scroll.custom_minimum_size.y = minf(float(h), RESULT_MAX_H)


## v0.7.5: "12 PARTS: 3 T3, 9 T2 · 2 SET PIECES · 1 KEYSTONE" (count = how many to name;
## items = the parts, for the tiers).
static func salvage_summary(items: Array, count := -1) -> String:
	var n := count if count >= 0 else items.size()
	var tiers := {}
	var sets := 0
	var keys := 0
	var mal := 0
	for it in items:
		var t := GameState.item_tier(it)
		tiers[t] = int(tiers.get(t, 0)) + 1
		if GameState.item_set(it) != "":
			sets += 1
		if ItemDB.part_def(it["base"]).has("keystone"):
			keys += 1
		if int(it.get("quality", 0)) >= 4:
			mal += 1
	var tl := []
	for t in range(4, -1, -1):
		if tiers.has(t):
			tl.append("%d T%d" % [int(tiers[t]), t])
	var out := "%d part%s" % [n, "" if n == 1 else "s"]
	if not tl.is_empty():
		out += ": " + ", ".join(PackedStringArray(tl))
	if sets > 0:
		out += "  ·  %d set piece%s" % [sets, "" if sets == 1 else "s"]
	if keys > 0:
		out += "  ·  %d keystone%s" % [keys, "" if keys == 1 else "s"]
	if mal > 0:
		out += "  ·  %d Malevolent" % mal
	return out
