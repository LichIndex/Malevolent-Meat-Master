class_name CatPanel
extends Control
## The cat counter: stray cats queue up while you're busy and hop onto the
## counter for a high five. Each of the twelve coats pays from its own short
## table (WorldDB.CATS, v0.9.50): cash, materials, ingredients, favor, parts, boosts.
## Deliberately small rewards: it's a side toy, not a replacement for runs.
## v0.7.0: HIRE takes the front cat onto the crew (up to three), to fight for you on
## expeditions from the CREW tab. Its coat is its knack.
## v0.9.7: the High-Five Machine (an upgrade here) high-fives the front cat by itself, at half the
## rate cats arrive; its high fives show in the log, marked MACHINE.


var _count: Label
var _timer: Label
var _queue: HFlowContainer
var _coming: HBoxContainer            # v0.9.29: the next three coats to arrive
var _cat: TextureRect
var _v: VBoxContainer
var _gold: Button         # v0.9.50
var _choice: VBoxContainer
var _pop: Label
var _pop_t := 0.0
var _frame := 0          # v0.9.49: which of the cat's eight frames is up
var _face := 0           # 0 facing you, 1 turned right, -1 turned left
var _cat_name: Label
var _five: Button
var _hire: Button
var _log: VBoxContainer
var _extras: PanelKit
var _anim := 0.0
var _shown_coat := ""
## v0.9.94: when the counter's buttons last moved or changed under the pointer (ms): the golden visitor's button
## came or went, HIGH FIVE! gave way to the Cinder cat's three offers or came back, or the machine took the cat
## you were looking at. A click on an offer or on HIRE within SHIFT_GUARD of that is not counted: it was aimed at
## what was there a moment before. (HIGH FIVE! and the golden button always count.)
var _shift_ms := -100000
const SHIFT_GUARD := 0.45
var _queue_sig := ""                  # what the line's icons show, so they are made again only when it changes
var _coming_sig := ""
# v0.9.18: the counter cat is alive: it bobs, and now and then turns and pads back and forth
var _idle_t := 0.0                    # time, for the bob
var _walk_dir := 0                    # -1 / 0 / 1: padding left, standing, padding right
var _walk_x := 0.0                    # where it stands, from the middle (px)
var _decide_t := 1.5                  # until it next decides to stand, turn or walk
var _idle_rng := RandomNumberGenerator.new()
const FIVE_HOLD := 0.7               # v0.9.53: how long the paw stays up after a high five (was 0.35)
const WALK_SPEED := 22.0
const WALK_RANGE := 46.0


func _ready() -> void:
	var frame := Panel.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(frame)
	var v := VBoxContainer.new()
	_v = v
	v.set_anchors_preset(Control.PRESET_FULL_RECT)      # v0.9.56: it follows the panel (taller on a taller screen)
	v.offset_left = 10
	v.offset_top = 8
	v.offset_right = -10
	v.offset_bottom = -8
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
	_coming = HBoxContainer.new()
	_coming.name = "Coming"
	_coming.alignment = BoxContainer.ALIGNMENT_CENTER
	_coming.add_theme_constant_override("separation", 4)
	v.add_child(_coming)
	_timer = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	_timer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART      # v0.9.8: it wraps, never widens the counter past the screen
	v.add_child(_timer)
	# the countertop
	var counter := Panel.new()
	counter.custom_minimum_size = Vector2(0, 150)
	counter.add_theme_stylebox_override("panel", UITheme.tex_box("ui_inset", 4, 4))
	v.add_child(counter)
	_cat = TextureRect.new()
	_cat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cat.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cat.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# v0.9.25: the cat walks WALK_RANGE either way, so its rect is that much narrower and starts that much in:
	# it never pokes past the counter (the layout audit caught it a few pixels off the screen's right edge)
	_cat.position = Vector2(4 + WALK_RANGE, 4)
	_cat.size = Vector2(size.x - 28 - 2.0 * WALK_RANGE, 112)
	_cat.pivot_offset = Vector2((size.x - 28 - 2.0 * WALK_RANGE) * 0.5, 112)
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
	# v0.9.50: a golden visitor's button, and the Cinder cat's three offers in place of HIGH FIVE!
	_gold = UITheme.button("")
	_gold.name = "GoldFive"
	_gold.custom_minimum_size = Vector2(0, 40)
	_gold.add_theme_font_size_override("font_size", 15)
	_gold.add_theme_color_override("font_color", Color("ffd060"))
	_gold.clip_text = true
	_gold.visible = false
	_gold.pressed.connect(func(): _show_reward(GameState.high_five_gold(), "GOLDEN: "))
	v.add_child(_gold)
	v.add_child(_five)
	_choice = VBoxContainer.new()
	_choice.name = "CatChoice"
	_choice.add_theme_constant_override("separation", 2)
	_choice.visible = false
	v.add_child(_choice)
	for pick in WorldDB.CAT_CHOICES:
		var cb := UITheme.button(String(WorldDB.CAT_CHOICE_NAMES[pick]))
		cb.name = "Choice_" + pick
		cb.custom_minimum_size = Vector2(0, 30)
		cb.add_theme_font_size_override("font_size", 14)
		cb.clip_text = true
		cb.pressed.connect(_choose.bind(pick))
		_choice.add_child(cb)
	_pop = UITheme.label("", UITheme.SIZE_NORMAL, UITheme.GOOD)
	_pop.name = "RewardPop"
	_pop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pop.size = Vector2(size.x - 20, 26)
	_pop.clip_text = true
	_pop.visible = false
	_pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counter.add_child(_pop)
	_hire = UITheme.button("HIRE")
	_hire.custom_minimum_size = Vector2(0, 36)
	_hire.add_theme_font_size_override("font_size", 16)
	_hire.clip_text = true
	_hire.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_hire.pressed.connect(_do_hire)
	v.add_child(_hire)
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
	GameState.changed.connect(_on_gs_changed)
	GameState.kitchen_changed.connect(_on_kitchen_changed)    # v0.8.3: a cat came or went
	GameState.wallet_changed.connect(_on_wallet_changed)
	GameState.ticked.connect(_refresh)
	GameState.cat_fived.connect(_on_machine)
	_rebuild()


func _on_gs_changed() -> void:
	_extras.request_change(_rebuild)


func _on_kitchen_changed() -> void:
	_extras.request_rebuild(_rebuild, true)


func _on_wallet_changed() -> void:
	_extras.request_soft(_rebuild, 3.0)


## v0.9.56: taller on a taller screen.
func fit() -> void:
	if _v:
		_v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE)
		_v.offset_left = 10
		_v.offset_top = 8
		_v.offset_right = -10
		_v.offset_bottom = -8


func _process(delta: float) -> void:
	if _pop_t > 0.0:                                  # v0.9.50: the reward rises over the cat and fades
		_pop_t -= delta
		_pop.position = Vector2(0, 14.0 - (1.2 - _pop_t) * 10.0)      # v0.9.53: above the cat, clear of its paw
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


## v0.9.18: the cat on the counter bobs on its feet; now and then it turns, or pads a few steps the
## other way and stops (the high-five bounce still plays over it).
func _idle(delta: float) -> void:
	if _cat.texture == null:
		_walk_dir = 0
		_walk_x = 0.0
		return
	if _anim > 0.0:
		return                                              # (it stands still with its paw up)
	_idle_t += delta
	_decide_t -= delta
	if _decide_t <= 0.0:
		# v0.9.53: it paces back and forth, and now and then sits a while (facing you, or turned to a side)
		if _walk_dir != 0 and _idle_rng.randf() < 0.55:
			_walk_dir = 0                                       # sit down
			_face = [0, 0, 1, -1][_idle_rng.randi_range(0, 3)]
			_decide_t = _idle_rng.randf_range(1.5, 4.0)
		elif _walk_dir == 0 and _idle_rng.randf() < 0.2:
			_face = [0, 1, -1].filter(func(f): return f != _face)[_idle_rng.randi_range(0, 1)]     # still sitting: look another way
			_decide_t = _idle_rng.randf_range(1.0, 2.5)
		else:
			if _walk_dir == 0:
				_walk_dir = 1 if _walk_x < 0.0 else -1           # off toward the far side
				if absf(_walk_x) < 8.0 and _idle_rng.randf() < 0.5:
					_walk_dir = -_walk_dir
			_face = _walk_dir
			_decide_t = _idle_rng.randf_range(2.0, 5.0)
	if _walk_dir != 0:
		_walk_x = clampf(_walk_x + _walk_dir * WALK_SPEED * delta, -WALK_RANGE, WALK_RANGE)
		if absf(_walk_x) >= WALK_RANGE:
			_walk_dir = -_walk_dir                              # at the edge it turns and walks back
			_face = _walk_dir
	var bob := (absf(sin(_idle_t * 9.0)) * 3.0) if _walk_dir != 0 else (sin(_idle_t * 2.2) * 1.5)
	_cat.position = Vector2(4.0 + WALK_RANGE + _walk_x, 4.0 - bob)
	# v0.9.49: the cats have a whole cycle (0 sit, 1 high five, 2 sit turned right, 3-4 walk right, 5 sit turned left, 6-7 walk left)
	if _anim <= 0.0 and _shown_coat != "":
		var f := 0
		if _walk_dir != 0:
			f = (3 if _walk_dir > 0 else 6) + (int(_idle_t * 5.0) % 2)
		elif _face != 0:
			f = 2 if _face > 0 else 5
		if f != _frame:
			_frame = f
			_cat.texture = Art.frame_texture(WorldDB.CATS[_shown_coat]["art"], f)


func _rebuild() -> void:
	_refresh()
	_extras.clear()
	_extras.note("POINT AT A CAT IN LINE TO SEE WHAT IT BRINGS. HIRE ONE TO FIGHT FOR YOU ON EXPEDITIONS (CREW TAB): ITS COAT IS ITS KNACK, AND IT ROLLS A TRAIT WHEN HIRED.")
	_extras.sep()
	_extras.upgrade_row("crew")                       # v0.9.29: cats wear no parts; training is their strength
	_extras.upgrade_row("cat_queue")
	_extras.upgrade_row("five_machine")               # v0.9.7
	if int(GameState.upgrades.get("five_machine", 0)) >= 1:
		# v0.9.29: no off switch; the coats it stops at are its one setting
		_extras.note("THE MACHINE HIGH-FIVES THE CAT ON THE COUNTER EVERY %dS AND PAYS THE PLAIN AMOUNT (YOURS PAY %d%% MORE). IT SETS THESE COATS ASIDE ON ITS SHELF (%d), AND STOPS WHEN THE SHELF IS FULL:" % [
			int(round(GameState.cat_interval() / GameState.five_machine_rate())), int(round((Balance.CAT_HAND - 1.0) * 100.0)), Balance.CAT_SHELF], UITheme.ACCENT)
		if not GameState.cat_shelf.is_empty():
			var sh := HBoxContainer.new()
			sh.name = "Shelf"
			sh.add_theme_constant_override("separation", 4)
			_extras.add_child(sh)
			for i in GameState.cat_shelf.size():
				var sc: String = GameState.cat_shelf[i]
				var sb := UITheme.button(String(WorldDB.CATS[sc]["name"]).trim_suffix(" cat").to_upper(), WorldDB.CATS[sc]["art"])
				sb.name = "Shelf_%d" % i
				sb.custom_minimum_size = Vector2(0, 30)
				sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sb.clip_text = true
				sb.add_theme_font_size_override("font_size", 13)
				sb.tooltip_text = "Off the shelf to the front of the line, to high-five or hire."
				sb.pressed.connect(func(): GameState.shelf_take(i))
				sh.add_child(sb)
		var g := GridContainer.new()
		g.name = "MachineKeeps"
		g.columns = 2
		g.add_theme_constant_override("h_separation", 4)
		g.add_theme_constant_override("v_separation", 4)
		_extras.add_child(g)
		for coat in WorldDB.CATS:
			var cd: Dictionary = WorldDB.CATS[coat]
			var kb := UITheme.button(String(cd["name"]).trim_suffix(" cat").to_upper())
			kb.name = "Keep_" + coat
			kb.toggle_mode = true
			kb.set_pressed_no_signal(GameState.five_keep.has(coat))
			kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			kb.custom_minimum_size = Vector2(0, 30)
			kb.clip_text = true
			kb.add_theme_font_size_override("font_size", 13)
			kb.add_theme_color_override("font_color", GameState.cat_reward_color(coat))
			kb.add_theme_color_override("font_pressed_color", UITheme.GOOD)
			kb.tooltip_text = "%s: brings %s.\n%s" % [cd["name"], GameState.cat_reward_name(coat).to_lower(),
				"The machine sets these aside on its shelf. Click to let the machine high-five them." if GameState.five_keep.has(coat)
				else "Click to have the machine set these aside on its shelf for you."]
			kb.toggled.connect(func(on): GameState.set_five_keep(coat, on))
			g.add_child(kb)
	_extras.sep()
	var bt := GameState.run_boosts_text()
	_extras.note(("YOUR NEXT RUN: %s (%d OF %d BOOSTS)." % [bt.to_upper(), int(GameState.run_boosts["meat"]) + int(GameState.run_boosts["salvage"]), Balance.CAT_BOOST_CAP]) if bt != ""
		else "NO BOOSTS FOR YOUR NEXT RUN. SOME CATS BRING ONE (UP TO %d)." % Balance.CAT_BOOST_CAP, UITheme.GOOD if bt != "" else UITheme.TEXT_DIM)
	_extras.sep()
	_extras.note("LURES (ONE ACTIVE; A COAT'S LURE IS SOLD ONCE YOU HAVE MET IT)", UITheme.ACCENT)
	for id in WorldDB.LURES:
		var lu: Dictionary = WorldDB.LURES[id]
		var owned := GameState.lures_owned.has(id)
		if not owned and not GameState.lure_unlocked(id):
			continue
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


## v0.9.8: what the High-Five Machine is doing, for the line under the queue.
func _machine_state(q: Array) -> String:
	var kept := GameState.five_kept()
	if kept != "":
		return "STOPPED AT THE %s" % String(WorldDB.CATS[kept]["name"]).to_upper()
	if q.is_empty():
		return "WAITING FOR A CAT"
	return "NEXT IN %dS" % int(ceil(GameState.five_machine_next()))


func _refresh() -> void:
	var q: Array = GameState.cat_queue
	# v0.9.50: the golden visitor, and the Cinder cat's offers
	var gl := GameState.gold_left()
	if gl > 0.0:
		_gold.text = "GOLDEN %s x%d · %dS" % [String(WorldDB.CATS[GameState.cat_gold["coat"]]["name"]).trim_suffix(" cat").to_upper(), int(Balance.CAT_GOLD_MULT), int(ceil(gl))]
		_gold.tooltip_text = "A golden %s: one high five worth %d. It leaves when the time is up; the machine does not take it." % [String(WorldDB.CATS[GameState.cat_gold["coat"]]["name"]).to_lower(), int(Balance.CAT_GOLD_MULT)]
	var choosing: bool = not q.is_empty() and String(WorldDB.CATS[q[0]]["pays"][0][0]) == "choice"
	if _gold.visible != (gl > 0.0) or _choice.visible != choosing:
		_shift_ms = Time.get_ticks_msec()             # v0.9.94: the buttons move: see SHIFT_GUARD
	_gold.visible = gl > 0.0
	_five.visible = not choosing
	_choice.visible = choosing
	if choosing:                                         # v0.9.88: the trophies are those of the place set on the Map
		var tb := _choice.get_node("Choice_trophies") as Button
		var tid := RecipeDB.trophy_id(GameState.cat_place())
		tb.text = "%d %s" % [WorldDB.CAT_CHOICE_TROPHIES, RecipeDB.mat_name(tid).to_upper()]
		tb.tooltip_text = "Five of the trophy of the place set on the Map (%s). Set another place on the Map first for another trophy." % String(WorldDB.DESTINATIONS[GameState.cat_place()]["name"])
		(_choice.get_node("Choice_ichor") as Button).tooltip_text = "One Black Ichor: a keystone asks for one, and one sets a greater roll into an affix."
	_count.text = "%d / %d WAITING" % [q.size(), GameState.cat_queue_cap()]
	if q.size() >= GameState.cat_queue_cap():
		_timer.text = "LINE IS FULL"
	else:
		_timer.text = "NEXT CAT IN %ds" % int(ceil((1.0 - GameState.cat_acc) * GameState.cat_interval()))
	if GameState.five_machine_running():               # v0.9.7
		_timer.text += "\nMACHINE: " + _machine_state(q)
	# v0.9.94: the line's icons are made again only when the line changed (they were made again every tick, and
	# a tooltip over one went each time)
	var qs := ",".join(PackedStringArray(q.slice(1, 13))) + "|%d|%s" % [q.size(), GameState.cat_place()]
	if qs != _queue_sig:
		_queue_sig = qs
		for c in _queue.get_children():
			_queue.remove_child(c)
			c.queue_free()
		for i in range(1, mini(q.size(), 13)):
			var icon := UITheme.icon_rect(WorldDB.CATS[q[i]]["art"], 30)
			icon.tooltip_text = "%s: %s" % [WorldDB.CATS[q[i]]["name"], GameState.cat_reward_name(q[i]).to_lower()]
			_queue.add_child(icon)
		if q.size() > 13:
			_queue.add_child(UITheme.label("+%d" % (q.size() - 13), UITheme.SIZE_SMALL, UITheme.TEXT_DIM))
	# v0.9.29: the next three coats to arrive
	var cs := ",".join(PackedStringArray(GameState.cat_coming)) + "|" + GameState.cat_place()
	if cs != _coming_sig:
		_coming_sig = cs
		for c in _coming.get_children():
			_coming.remove_child(c)
			c.queue_free()
		_coming.add_child(UITheme.label("COMING:", UITheme.SIZE_SMALL, UITheme.TEXT_DIM))
		var rare := false
		for coat in GameState.cat_coming:
			var ic := UITheme.icon_rect(WorldDB.CATS[coat]["art"], 24)
			ic.tooltip_text = "%s: %s%s" % [WorldDB.CATS[coat]["name"], GameState.cat_reward_name(coat).to_lower(), "\n(worth the wait)" if bool(WorldDB.CATS[coat].get("rare", false)) else ""]
			if bool(WorldDB.CATS[coat].get("rare", false)):
				ic.modulate = Color(1.2, 1.1, 0.8)
				rare = true
			_coming.add_child(ic)
		if rare:
			var rl := UITheme.label("RARE!", UITheme.SIZE_SMALL, UITheme.ACCENT)
			rl.tooltip_text = "A rare coat is on its way: worth the wait."
			_coming.add_child(rl)
	_five.disabled = q.is_empty()
	_refresh_hire()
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
	_frame = 0
	_face = 0
	_walk_dir = 0
	_decide_t = minf(_decide_t, 1.0)                     # v0.9.53: a new cat sits a moment, then starts pacing
	_cat_name.text = GameState.cat_reward_name(coat)
	_cat_name.clip_text = true
	_cat_name.add_theme_font_size_override("font_size", UITheme.SIZE_SMALL if _cat_name.text.length() <= 16 else 12)      # v0.9.52: two rewards on one line
	_cat_name.tooltip_text = "%s: %s" % [WorldDB.CATS[coat]["name"], GameState.cat_reward_name(coat).to_lower()]
	_cat_name.mouse_filter = Control.MOUSE_FILTER_PASS
	_cat_name.add_theme_color_override("font_color", GameState.cat_reward_color(coat))


func _high_five(pick := "") -> void:
	_show_reward(GameState.high_five(pick), "")
	_refresh()                                    # (the next cat's buttons now, not at the next tick)


## v0.9.94: did the counter's buttons move or change a moment ago (SHIFT_GUARD)?
func shifted_just_now() -> bool:
	return Time.get_ticks_msec() - _shift_ms < int(SHIFT_GUARD * 1000.0)


## One of the Cinder cat's three offers. Not counted while the offers have only just appeared under the pointer.
func _choose(pick: String) -> void:
	if shifted_just_now():
		return
	_high_five(pick)


## v0.9.7: the machine high-fived a cat: the same bounce and log line as a high five of yours.
func _on_machine(r: Dictionary) -> void:
	if not is_inside_tree() or not is_visible_in_tree():
		return
	_shift_ms = Time.get_ticks_msec()             # v0.9.94: the cat on the counter is another one now
	_show_reward(r, "MACHINE: ", false)


## The paw-up frame, the bounce, the reward rising over the cat and a line in the log.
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
	l.clip_text = true
	_log.add_child(l)
	_log.move_child(l, 0)
	while _log.get_child_count() > 4:
		var last := _log.get_child(_log.get_child_count() - 1)
		_log.remove_child(last)
		last.queue_free()


func _refresh_hire() -> void:
	var q: Array = GameState.cat_queue
	var cost := GameState.crew_hire_cost()
	if cost.is_empty():
		_hire.text = "CREW FULL (%d/%d)" % [GameState.crew.size(), Balance.CREW_MAX]
		_hire.disabled = true
		_hire.tooltip_text = "Three cats is a full crew. Let one go in the CREW tab to hire another."
		return
	_hire.text = "HIRE  " + GameState.cost_text(cost)
	_hire.disabled = not GameState.can_hire()
	if q.is_empty():
		_hire.tooltip_text = "Hire the cat on the counter to fight for you on expeditions (CREW tab)."
	else:
		var coat: String = q[0]
		_hire.tooltip_text = "Hire the %s for the crew (%d/%d): it fights for you on expeditions (CREW tab).\nKnack: %s" % [
			String(WorldDB.CATS[coat]["name"]).to_lower(), GameState.crew.size(), Balance.CREW_MAX, WorldDB.CREW_PERKS[coat]["text"]]


func _do_hire() -> void:
	if shifted_just_now():                        # v0.9.94: the button, or the cat it hires, changed under the click
		GameState.notify.emit("The counter changed as you clicked: nothing was hired. Click HIRE again for the cat on it now.", UITheme.HOT)
		return
	var e := GameState.hire_cat()
	if e.is_empty():
		return
	Sfx.play("buy", -6.0, 0.15)
	var l := UITheme.label(("%s JOINS THE CREW" % e["name"]).to_upper(), UITheme.SIZE_SMALL, UITheme.GOOD)
	l.clip_text = true
	_log.add_child(l)
	_log.move_child(l, 0)
	while _log.get_child_count() > 4:
		var last := _log.get_child(_log.get_child_count() - 1)
		_log.remove_child(last)
		last.queue_free()
	_show_front()


func _lure(id: String) -> void:
	if GameState.buy_lure(id):
		Sfx.play("buy", -6.0)
