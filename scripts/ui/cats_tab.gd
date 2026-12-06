class_name CatsTab
extends Control
## v0.12.0: Dedicated full-width CATS tab replacing the cramped 232 px docked right CatPanel.
## Left column: spacious Cat Counter, animated cat portrait, full unclipped coat & reward readout,
## Golden visitor button, Cinder cat 3-offer buttons, HIRE TO CREW (up to 6), Shelf, Boosts, and Log.
## Right column: Pausable High-Five Machine (PAUSE / RESUME + 3-column unclipped Keep Coat grid),
## Cat Counter & Crew Training upgrades, and unlocked Cat Lures.

var _left_sc: ScrollContainer
var _left: PanelKit
var _right_sc: ScrollContainer
var _right: PanelKit

var _count: Label
var _timer: Label
var _queue: HFlowContainer
var _coming: HBoxContainer
var _counter_box: Control
var _cat: TextureRect
var _cat_title: Label
var _cat_pays: Label
var _pop: Label
var _gold: Button
var _five: Button
var _choice: VBoxContainer
var _hire: Button
var _shelf_box: VBoxContainer
var _boost_lbl: Label
var _log: VBoxContainer

var _pop_t := 0.0
var _anim := 0.0
var _frame := 0
var _face := 0
var _shown_coat := ""
var _shift_ms := -100000
const SHIFT_GUARD := 0.45
var _queue_sig := ""
var _coming_sig := ""
var _shelf_sig := ""
var _idle_t := 0.0
var _walk_dir := 0
var _walk_x := 0.0
var _decide_t := 1.5
var _idle_rng := RandomNumberGenerator.new()

const FIVE_HOLD := 0.7
const WALK_SPEED := 26.0
const WALK_RANGE := 80.0


func _ready() -> void:
	_left_sc = ScrollContainer.new()
	_left_sc.position = Vector2(0, 0)
	_left_sc.size = Vector2(486, 600)
	_left_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_left_sc)
	_left = PanelKit.new()
	_left.name = "LeftCol"
	_left.add_theme_constant_override("separation", 6)
	_left_sc.add_child(_left)

	_right_sc = ScrollContainer.new()
	_right_sc.position = Vector2(498, 0)
	_right_sc.size = Vector2(502, 600)
	_right_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_right_sc)
	_right = PanelKit.new()
	_right.name = "RightCol"
	_right.add_theme_constant_override("separation", 6)
	_right_sc.add_child(_right)
	_right.watch = self

	_build_left_static()
	_rebuild_right()
	_refresh()

	GameState.changed.connect(_on_gs_changed)
	GameState.kitchen_changed.connect(_on_kitchen_changed)
	GameState.wallet_changed.connect(_on_wallet_changed)
	GameState.ticked.connect(_refresh)
	GameState.cat_fived.connect(_on_machine)


func _build_left_static() -> void:
	_left.header("Cat Counter", UITheme.ACCENT, "icon_cat", "high-five stray visitors or hire up to %d crew" % Balance.CREW_MAX)
	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 12)
	_left.add_child(status_row)
	_count = UITheme.label("", UITheme.SIZE_NORMAL, UITheme.TEXT)
	_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_child(_count)
	_timer = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	_timer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_row.add_child(_timer)

	_queue = HFlowContainer.new()
	_queue.name = "QueueIcons"
	_queue.custom_minimum_size = Vector2(0, 38)
	_queue.add_theme_constant_override("h_separation", 4)
	_queue.add_theme_constant_override("v_separation", 4)
	_left.add_child(_queue)

	_coming = HBoxContainer.new()
	_coming.name = "Coming"
	_coming.add_theme_constant_override("separation", 6)
	_left.add_child(_coming)

	var counter_frame := PanelContainer.new()
	counter_frame.name = "CounterStage"
	counter_frame.add_theme_stylebox_override("panel", UITheme.tex_box("ui_inset", 8, 6))
	_left.add_child(counter_frame)

	var stage_v := VBoxContainer.new()
	stage_v.add_theme_constant_override("separation", 2)
	counter_frame.add_child(stage_v)

	_counter_box = Control.new()
	_counter_box.custom_minimum_size = Vector2(0, 122)
	_counter_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_v.add_child(_counter_box)

	_cat = TextureRect.new()
	_cat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cat.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cat.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_cat.position = Vector2(120, 4)
	_cat.size = Vector2(220, 114)
	_cat.pivot_offset = Vector2(110, 114)
	_counter_box.add_child(_cat)

	_pop = UITheme.label("", UITheme.SIZE_NORMAL, UITheme.GOOD)
	_pop.name = "RewardPop"
	_pop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pop.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_pop.offset_top = 4
	_pop.offset_bottom = 32
	_pop.visible = false
	_pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_counter_box.add_child(_pop)

	_cat_title = UITheme.label("", UITheme.SIZE_NORMAL, UITheme.ACCENT)
	_cat_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_v.add_child(_cat_title)

	_cat_pays = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT)
	_cat_pays.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cat_pays.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stage_v.add_child(_cat_pays)

	_gold = UITheme.button("")
	_gold.name = "GoldFive"
	_gold.custom_minimum_size = Vector2(0, 40)
	_gold.add_theme_font_size_override("font_size", 16)
	_gold.add_theme_color_override("font_color", Color("ffd060"))
	_gold.visible = false
	_gold.pressed.connect(func(): _show_reward(GameState.high_five_gold(), "GOLDEN: "))
	_left.add_child(_gold)

	_five = UITheme.button("HIGH FIVE!", "icon_cat")
	_five.name = "HighFiveBtn"
	_five.custom_minimum_size = Vector2(0, 48)
	_five.add_theme_font_size_override("font_size", UITheme.SIZE_NORMAL)
	_five.pressed.connect(_high_five)
	_left.add_child(_five)

	_choice = VBoxContainer.new()
	_choice.name = "CatChoice"
	_choice.add_theme_constant_override("separation", 4)
	_choice.visible = false
	_left.add_child(_choice)
	for pick in WorldDB.CAT_CHOICES:
		var cb := UITheme.button(String(WorldDB.CAT_CHOICE_NAMES[pick]))
		cb.name = "Choice_" + pick
		cb.custom_minimum_size = Vector2(0, 36)
		cb.add_theme_font_size_override("font_size", 15)
		cb.pressed.connect(_choose.bind(pick))
		_choice.add_child(cb)

	_hire = UITheme.button("HIRE TO CREW", "icon_cat")
	_hire.name = "HireCat"
	_hire.custom_minimum_size = Vector2(0, 40)
	_hire.add_theme_font_size_override("font_size", 16)
	_hire.pressed.connect(_do_hire)
	_left.add_child(_hire)

	_shelf_box = VBoxContainer.new()
	_shelf_box.name = "ShelfBox"
	_shelf_box.add_theme_constant_override("separation", 4)
	_left.add_child(_shelf_box)

	_boost_lbl = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	_boost_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_left.add_child(_boost_lbl)

	_left.sep()
	_left.note("RECENT HIGH FIVES", UITheme.ACCENT)
	_log = VBoxContainer.new()
	_log.name = "FiveLog"
	_log.custom_minimum_size = Vector2(0, 110)
	_log.add_theme_constant_override("separation", 2)
	_left.add_child(_log)


func _on_gs_changed() -> void:
	_right.request_change(_rebuild_right)
	_refresh()


func _on_kitchen_changed() -> void:
	_right.request_rebuild(_rebuild_right, true)
	_refresh()


func _on_wallet_changed() -> void:
	_right.request_soft(_rebuild_right, 2.0)
	_refresh_hire()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if _pop_t > 0.0:
		_pop_t -= delta
		_pop.offset_top = 12.0 - (1.2 - _pop_t) * 10.0
		_pop.modulate.a = clampf(_pop_t / 0.5, 0.0, 1.0)
		if _pop_t <= 0.0:
			_pop.visible = false
	if _anim > 0.0:
		_anim -= delta
		var k := clampf(_anim / FIVE_HOLD, 0.0, 1.0)
		_cat.scale = Vector2.ONE * (1.0 + 0.12 * sin(k * PI))
		if _anim <= 0.0:
			_cat.scale = Vector2.ONE
			_show_front()
	_idle(delta)


func _idle(delta: float) -> void:
	if _cat.texture == null or _anim > 0.0:
		if _cat.texture == null:
			_walk_dir = 0
			_walk_x = 0.0
		return
	_idle_t += delta
	_decide_t -= delta
	if _decide_t <= 0.0:
		if _walk_dir != 0 and _idle_rng.randf() < 0.55:
			_walk_dir = 0
			_face = [0, 0, 1, -1][_idle_rng.randi_range(0, 3)]
			_decide_t = _idle_rng.randf_range(1.5, 4.0)
		elif _walk_dir == 0 and _idle_rng.randf() < 0.2:
			_face = [0, 1, -1].filter(func(f): return f != _face)[_idle_rng.randi_range(0, 1)]
			_decide_t = _idle_rng.randf_range(1.0, 2.5)
		else:
			if _walk_dir == 0:
				_walk_dir = 1 if _walk_x < 0.0 else -1
				if absf(_walk_x) < 8.0 and _idle_rng.randf() < 0.5:
					_walk_dir = -_walk_dir
			_face = _walk_dir
			_decide_t = _idle_rng.randf_range(2.0, 5.0)
	if _walk_dir != 0:
		_walk_x = clampf(_walk_x + _walk_dir * WALK_SPEED * delta, -WALK_RANGE, WALK_RANGE)
		if absf(_walk_x) >= WALK_RANGE:
			_walk_dir = -_walk_dir
			_face = _walk_dir
	var bob := (absf(sin(_idle_t * 9.0)) * 3.0) if _walk_dir != 0 else (sin(_idle_t * 2.2) * 1.5)
	var cx := maxf(12.0, (_counter_box.size.x - _cat.size.x) * 0.5)
	_cat.position = Vector2(cx + _walk_x, 6.0 - bob)
	if _shown_coat != "":
		var f := 0
		if _walk_dir != 0:
			f = (3 if _walk_dir > 0 else 6) + (int(_idle_t * 5.0) % 2)
		elif _face != 0:
			f = 2 if _face > 0 else 5
		if f != _frame:
			_frame = f
			_cat.texture = Art.frame_texture(WorldDB.CATS[_shown_coat]["art"], f)


func _rebuild_right() -> void:
	_right.clear()
	var G := GameState
	var built := int(G.upgrades.get("five_machine", 0)) >= 1
	_right.header("High-Five Machine", UITheme.ACCENT, "icon_cat",
		("running" if G.five_machine_running() else ("paused" if built else "not built yet")))
	if built:
		var running := G.five_on
		var pb := UITheme.button("PAUSE HIGH-FIVE MACHINE" if running else "RESUME HIGH-FIVE MACHINE (PAUSED)", "icon_cat")
		pb.name = "PauseMachine"
		pb.toggle_mode = true
		pb.set_pressed_no_signal(not running)
		pb.custom_minimum_size = Vector2(0, 40)
		pb.add_theme_font_size_override("font_size", 16)
		pb.add_theme_color_override("font_color", UITheme.GOOD if running else UITheme.HOT)
		pb.tooltip_text = "Pause or resume the High-Five Machine. While paused, cats stay in line so you can inspect, hire, or high-five them yourself (+50% manual bonus)."
		pb.pressed.connect(func():
			G.set_five_machine(not G.five_on)
			Sfx.play("ui_click", -8.0))
		_right.add_child(pb)
		_right.note("THE MACHINE HIGH-FIVES EVERY %dS AT PLAIN PAY (YOUR MANUAL HIGH FIVES PAY +%d%%). TOGGLE COATS BELOW TO SET THEM ASIDE ON YOUR %d-SLOT SHELF:" % [
			maxi(1, int(round(G.cat_interval() / G.five_machine_rate()))), int(round((Balance.CAT_HAND - 1.0) * 100.0)), Balance.CAT_SHELF], UITheme.TEXT_DIM)
		var g := GridContainer.new()
		g.name = "MachineKeeps"
		g.columns = 2
		g.add_theme_constant_override("h_separation", 6)
		g.add_theme_constant_override("v_separation", 6)
		_right.add_child(g)
		for coat in WorldDB.CATS:
			var cd: Dictionary = WorldDB.CATS[coat]
			var kept := G.five_keep.has(coat)
			var short_nm := String(cd["name"]).trim_suffix(" cat").to_upper()
			var rew := G.cat_reward_name(coat).to_upper()
			var kb := UITheme.button(("%s: %s" % [short_nm, rew]).left(30), cd["art"])
			kb.name = "Keep_" + coat
			kb.toggle_mode = true
			kb.set_pressed_no_signal(kept)
			kb.alignment = HORIZONTAL_ALIGNMENT_LEFT
			kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			kb.custom_minimum_size = Vector2(0, 34)
			kb.add_theme_font_size_override("font_size", 13)
			kb.add_theme_color_override("font_color", UITheme.GOOD if kept else G.cat_reward_color(coat))
			kb.tooltip_text = "%s\nCounter reward: %s\nCrew knack: %s\n%s" % [
				cd["name"], G.cat_reward_name(coat), WorldDB.CREW_PERKS[coat]["text"],
				"SAVED TO SHELF (click to let machine high-five)" if kept else "Click to save this coat onto your shelf"]
			kb.toggled.connect(func(on): G.set_five_keep(coat, on))
			g.add_child(kb)
	else:
		_right.note("BUILD THE HIGH-FIVE MACHINE BELOW TO AUTOMATICALLY HIGH-FIVE STRAY CATS WHILE YOU FIGHT OR ARE OFFLINE. YOU CAN PAUSE IT ANYTIME AND PICK WHICH COATS IT SAVES FOR YOU.", UITheme.TEXT_DIM)

	_right.sep()
	_right.header("Counter & Crew Upgrades", UITheme.ACCENT, "icon_cat", "")
	_right.upgrade_row("five_machine")
	_right.upgrade_row("cat_queue")
	_right.upgrade_row("catnip")
	_right.upgrade_row("crew")

	_right.sep()
	_right.header("Cat Lures", UITheme.ACCENT, "icon_cat", "one active · unlocked as you meet each coat")
	var lg := GridContainer.new()
	lg.name = "LureGrid"
	lg.columns = 2
	lg.add_theme_constant_override("h_separation", 6)
	lg.add_theme_constant_override("v_separation", 6)
	_right.add_child(lg)
	var any_lure := false
	for id in WorldDB.LURES:
		var lu: Dictionary = WorldDB.LURES[id]
		var owned := G.lures_owned.has(id)
		if not owned and not G.lure_unlocked(id):
			continue
		any_lure = true
		var active: bool = G.active_lure == id
		var label := String(lu["name"]).to_upper()
		var lb := UITheme.button(("✓ " + label) if active else (("USE " + label) if owned else ("%s · %s" % [label, G.cost_text(lu["cost"])])))
		lb.name = "Lure_" + id
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lb.custom_minimum_size = Vector2(0, 34)
		lb.add_theme_font_size_override("font_size", 13)
		lb.disabled = not owned and not G.can_afford(lu["cost"])
		if active:
			lb.add_theme_color_override("font_color", UITheme.GOOD)
		lb.tooltip_text = lu["desc"]
		lb.pressed.connect(_lure.bind(id))
		lg.add_child(lb)
	if not any_lure:
		_right.note("HIGH-FIVE YOUR FIRST CAT TO UNLOCK ITS LURE.", UITheme.TEXT_DIM)


func _machine_state(q: Array) -> String:
	if int(GameState.upgrades.get("five_machine", 0)) < 1:
		return ""
	if not GameState.five_on:
		return "MACHINE PAUSED"
	var kept := GameState.five_kept()
	if kept != "":
		return "STOPPED AT %s (SHELF FULL)" % String(WorldDB.CATS[kept]["name"]).to_upper()
	if q.is_empty():
		return "MACHINE WAITING"
	return "MACHINE IN %ds" % int(ceil(GameState.five_machine_next()))


func _refresh() -> void:
	if _count == null:
		return
	var q: Array = GameState.cat_queue
	var gl := GameState.gold_left()
	if gl > 0.0:
		_gold.text = "GOLDEN %s (x%d REWARD) · %dS LEFT!" % [String(WorldDB.CATS[GameState.cat_gold["coat"]]["name"]).to_upper(), int(Balance.CAT_GOLD_MULT), int(ceil(gl))]
		_gold.tooltip_text = "A golden visitor worth %d high fives! Click before it leaves." % int(Balance.CAT_GOLD_MULT)
	var choosing: bool = not q.is_empty() and String(WorldDB.CATS[q[0]]["pays"][0][0]) == "choice"
	if _gold.visible != (gl > 0.0) or _choice.visible != choosing:
		_shift_ms = Time.get_ticks_msec()
	_gold.visible = gl > 0.0
	_five.visible = not choosing
	_choice.visible = choosing
	if choosing:
		var tb := _choice.get_node("Choice_trophies") as Button
		var tid := RecipeDB.trophy_id(GameState.cat_place())
		tb.text = "TAKE %d %s (%s)" % [WorldDB.CAT_CHOICE_TROPHIES, RecipeDB.mat_name(tid).to_upper(), String(WorldDB.DESTINATIONS[GameState.cat_place()]["name"]).to_upper()]
		tb.tooltip_text = "Five trophies of the destination currently selected on the Map."
		var eb := _choice.get_node("Choice_exopile") as Button
		eb.text = "TAKE EXOTIC MATERIAL PILE"
		var ib := _choice.get_node("Choice_ichor") as Button
		ib.text = "TAKE 1 BLACK ICHOR (KEYSTONES & GREATER ROLLS)"

	_count.text = "%d / %d CATS IN LINE" % [q.size(), GameState.cat_queue_cap()]
	var t_line := "LINE FULL" if q.size() >= GameState.cat_queue_cap() else "NEXT CAT IN %ds" % int(ceil((1.0 - GameState.cat_acc) * GameState.cat_interval()))
	var m_line := _machine_state(q)
	_timer.text = t_line + ("  ·  " + m_line if m_line != "" else "")

	var qs := ",".join(PackedStringArray(q.slice(1, 17))) + "|%d|%s" % [q.size(), GameState.cat_place()]
	if qs != _queue_sig:
		_queue_sig = qs
		for c in _queue.get_children():
			_queue.remove_child(c)
			c.queue_free()
		for i in range(1, mini(q.size(), 17)):
			var icon := UITheme.icon_rect(WorldDB.CATS[q[i]]["art"], 32)
			icon.tooltip_text = "%s\nBrings: %s\nCrew knack: %s" % [WorldDB.CATS[q[i]]["name"], GameState.cat_reward_name(q[i]), WorldDB.CREW_PERKS[q[i]]["text"]]
			_queue.add_child(icon)
		if q.size() > 17:
			_queue.add_child(UITheme.label("+%d MORE" % (q.size() - 17), UITheme.SIZE_SMALL, UITheme.TEXT_DIM))

	var cs := ",".join(PackedStringArray(GameState.cat_coming)) + "|" + GameState.cat_place()
	if cs != _coming_sig:
		_coming_sig = cs
		for c in _coming.get_children():
			_coming.remove_child(c)
			c.queue_free()
		_coming.add_child(UITheme.label("APPROACHING:", UITheme.SIZE_SMALL, UITheme.TEXT_DIM))
		var rare := false
		for coat in GameState.cat_coming:
			var ic := UITheme.icon_rect(WorldDB.CATS[coat]["art"], 26)
			ic.tooltip_text = "%s: %s" % [WorldDB.CATS[coat]["name"], GameState.cat_reward_name(coat)]
			if bool(WorldDB.CATS[coat].get("rare", false)):
				ic.modulate = Color(1.25, 1.12, 0.8)
				rare = true
			_coming.add_child(ic)
		if rare:
			_coming.add_child(UITheme.label("RARE VISITOR ON THE WAY!", UITheme.SIZE_SMALL, UITheme.ACCENT))

	var ss := ",".join(PackedStringArray(GameState.cat_shelf))
	if ss != _shelf_sig:
		_shelf_sig = ss
		for c in _shelf_box.get_children():
			_shelf_box.remove_child(c)
			c.queue_free()
		if not GameState.cat_shelf.is_empty():
			_shelf_box.add_child(UITheme.label("SAVED ON SHELF (%d / %d — CLICK TO MOVE TO FRONT OF LINE):" % [GameState.cat_shelf.size(), Balance.CAT_SHELF], 14, UITheme.ACCENT))
			var sh := HBoxContainer.new()
			sh.name = "Shelf"
			sh.add_theme_constant_override("separation", 6)
			_shelf_box.add_child(sh)
			for i in GameState.cat_shelf.size():
				var sc_coat: String = GameState.cat_shelf[i]
				var sb := UITheme.button(String(WorldDB.CATS[sc_coat]["name"]).to_upper(), WorldDB.CATS[sc_coat]["art"])
				sb.name = "Shelf_%d" % i
				sb.custom_minimum_size = Vector2(0, 34)
				sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sb.add_theme_font_size_override("font_size", 14)
				sb.pressed.connect(func(): GameState.shelf_take(i))
				sh.add_child(sb)

	var bt := GameState.run_boosts_text()
	_boost_lbl.text = ("NEXT PLAYER RUN BOOSTS: %s (%d / %d HELD)" % [bt.to_upper(), int(GameState.run_boosts["meat"]) + int(GameState.run_boosts["salvage"]), Balance.CAT_BOOST_CAP]) if bt != "" \
		else "NEXT PLAYER RUN BOOSTS: NONE HELD (UP TO %d FROM CAT HIGH FIVES)" % Balance.CAT_BOOST_CAP
	_boost_lbl.add_theme_color_override("font_color", UITheme.GOOD if bt != "" else UITheme.TEXT_DIM)

	_five.disabled = q.is_empty()
	_refresh_hire()
	if _anim <= 0.0:
		_show_front()


func _show_front() -> void:
	var q: Array = GameState.cat_queue
	if q.is_empty():
		_cat.texture = null
		_cat_title.text = "COUNTER IS EMPTY"
		_cat_pays.text = "WAITING FOR NEXT STRAY CAT..."
		_shown_coat = ""
		return
	var coat: String = q[0]
	_shown_coat = coat
	_cat.texture = Art.frame_texture(WorldDB.CATS[coat]["art"], 0)
	_frame = 0
	_face = 0
	_walk_dir = 0
	_decide_t = minf(_decide_t, 1.0)
	_cat_title.text = String(WorldDB.CATS[coat]["name"]).to_upper()
	_cat_title.add_theme_color_override("font_color", GameState.cat_reward_color(coat))
	_cat_pays.text = "HIGH FIVE: %s   ·   CREW KNACK: %s" % [GameState.cat_reward_name(coat).to_upper(), String(WorldDB.CREW_PERKS[coat]["short"]).to_upper()]


func shifted_just_now() -> bool:
	return Time.get_ticks_msec() - _shift_ms < int(SHIFT_GUARD * 1000.0)


func _high_five(pick := "") -> void:
	_show_reward(GameState.high_five(pick), "")
	_refresh()


func _choose(pick: String) -> void:
	if shifted_just_now():
		return
	_high_five(pick)


func _on_machine(r: Dictionary) -> void:
	if not is_inside_tree() or not is_visible_in_tree():
		return
	_shift_ms = Time.get_ticks_msec()
	_show_reward(r, "MACHINE: ", false)


func _show_reward(r: Dictionary, prefix: String, sound := true) -> void:
	if r.is_empty():
		return
	_cat.texture = Art.frame_texture(WorldDB.CATS[r["coat"]]["art"], 1)
	_frame = 1
	_anim = FIVE_HOLD
	if sound:
		Sfx.play("buy", -10.0, 0.25)
	var col := Color("ffd060") if r.get("gold", false) else GameState.cat_reward_color(r["coat"])
	_pop.text = String(r.get("text", "")).to_upper()
	_pop.add_theme_color_override("font_color", col)
	_pop.visible = true
	_pop_t = 1.2
	var l := UITheme.label(prefix + String(r.get("text", "")).to_upper(), UITheme.SIZE_SMALL, col)
	_log.add_child(l)
	_log.move_child(l, 0)
	while _log.get_child_count() > 6:
		var last := _log.get_child(_log.get_child_count() - 1)
		_log.remove_child(last)
		last.queue_free()


func _refresh_hire() -> void:
	if _hire == null:
		return
	var q: Array = GameState.cat_queue
	var cost := GameState.crew_hire_cost()
	if cost.is_empty():
		_hire.text = "CREW FULL (%d / %d CATS HIRED)" % [GameState.crew.size(), Balance.CREW_MAX]
		_hire.disabled = true
		_hire.tooltip_text = "All %d Crew bays are filled. Dismiss a cat on the CREW tab to hire another." % Balance.CREW_MAX
		return
	var coat_txt := (" · " + String(WorldDB.CATS[q[0]]["name"]).to_upper()) if not q.is_empty() else ""
	_hire.text = "HIRE TO CREW (%d/%d)%s  ·  %s" % [GameState.crew.size(), Balance.CREW_MAX, coat_txt, GameState.cost_text(cost)]
	_hire.disabled = not GameState.can_hire()
	if q.is_empty():
		_hire.tooltip_text = "Wait for a cat at the counter to hire onto your 6-cat Shoggoth testing & farming crew."
	else:
		var coat: String = q[0]
		_hire.tooltip_text = "Hire %s onto your crew (%d/%d).\nCoat knack: %s\nCopies your worn kit automatically and runs live off-screen Shoggoth simulations!" % [
			WorldDB.CATS[coat]["name"], GameState.crew.size(), Balance.CREW_MAX, WorldDB.CREW_PERKS[coat]["text"]]


func _do_hire() -> void:
	if shifted_just_now():
		GameState.notify.emit("The counter changed as you clicked: nothing was hired. Click HIRE again for the cat on it now.", UITheme.HOT)
		return
	var e := GameState.hire_cat()
	if e.is_empty():
		return
	Sfx.play("buy", -6.0, 0.15)
	var l := UITheme.label(("%s JOINS THE CREW (%d/%d)" % [e["name"], GameState.crew.size(), Balance.CREW_MAX]).to_upper(), UITheme.SIZE_SMALL, UITheme.GOOD)
	_log.add_child(l)
	_log.move_child(l, 0)
	while _log.get_child_count() > 6:
		var last := _log.get_child(_log.get_child_count() - 1)
		_log.remove_child(last)
		last.queue_free()
	_show_front()


func _lure(id: String) -> void:
	if GameState.buy_lure(id):
		Sfx.play("buy", -6.0)
