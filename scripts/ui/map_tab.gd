class_name MapTab
extends Control
## The wasteland map: pick where to FIGHT (defense growth, roster, drops)
## and where to PARK the food truck (which faction buys your cooked meat).
## Faction tastes, fads, fatigue and reputation live on the right.

const SCENE_SIZE := Vector2(618, 600)
const PANEL_X := 626.0
const PANEL_W := 372.0
const PIN_FONT := 14                 # v0.8.0: sixteen pins need smaller ones
const PIN_H := 30.0

var hub: Node                # set by the hub (v0.7.11: the 8-Ball's order links to the Showroom)
var _scene: Control
var _pins := {}               # dest -> Button
var _truck: TextureRect
var _flag: Label
var _sel: String = ""
var _scroll: ScrollContainer
var _panel: PanelKit
var _gauntlet_btn: Button
var _board_fuel := ""          # Gauntlet board filter ("" = overall)
var _board_row := -1           # selected board entry (shows its build code)


func _ready() -> void:
	_sel = GameState.destination
	_scene = Control.new()
	_scene.size = SCENE_SIZE
	_scene.clip_contents = true
	add_child(_scene)
	var bg := TextureRect.new()
	bg.texture = Art.texture("bg_world_map")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.size = SCENE_SIZE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene.add_child(bg)
	for dest in WorldDB.DEST_ORDER:
		var d: Dictionary = WorldDB.DESTINATIONS[dest]
		# v0.8.0: sixteen places: smaller pins with the short name (the full name is the tooltip)
		var b := UITheme.button(String(d.get("short", d["name"])).to_upper())
		b.name = "Pin_" + dest
		b.tooltip_text = String(d["name"])
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size", PIN_FONT)
		b.add_theme_constant_override("icon_max_width", 22)
		b.custom_minimum_size = Vector2(0, PIN_H)
		b.pressed.connect(_select.bind(dest))
		b.icon = Art.frame_texture("icon_lock")
		b.expand_icon = true
		var tc := Color(WorldDB.THEMES[String(d.get("theme", "balanced"))]["color"])
		b.add_theme_color_override("font_color", tc)                # v0.8.0: the theme's colour groups the pins
		b.add_theme_color_override("font_pressed_color", tc.lightened(0.3))
		b.add_theme_color_override("font_hover_color", tc.lightened(0.3))
		_scene.add_child(b)
		b.reset_size()
		b.size = Vector2(b.size.x + 28, PIN_H)
		var pos: Vector2 = d["map_pos"]
		b.position = Vector2(clampf(pos.x - b.size.x * 0.5, 6, SCENE_SIZE.x - b.size.x - 6), clampf(pos.y - PIN_H * 0.5, 50, SCENE_SIZE.y - 66 - PIN_H))
		_pins[dest] = b
	_truck = TextureRect.new()
	_truck.texture = Art.frame_texture("food_truck", 0)
	_truck.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_truck.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_truck.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_truck.size = Vector2(100, 50)
	UITheme.fit_filter(_truck, _truck.size)
	_truck.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene.add_child(_truck)
	_flag = UITheme.label("⚔ FIGHT", UITheme.SIZE_SMALL, UITheme.HOT)
	_flag.add_theme_constant_override("outline_size", 8)
	_flag.add_theme_color_override("font_outline_color", UITheme.OUTLINE)
	_flag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene.add_child(_flag)
	var legend := UITheme.label("CLICK A PLACE. FIGHT THERE, OR PARK THE TRUCK TO SELL THERE.", UITheme.SIZE_SMALL, UITheme.TEXT)
	legend.add_theme_constant_override("outline_size", 8)
	legend.add_theme_color_override("font_outline_color", UITheme.OUTLINE)
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend.position = Vector2(10, SCENE_SIZE.y - 60)
	legend.size = Vector2(SCENE_SIZE.x - 20, 50)
	legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene.add_child(legend)

	_gauntlet_btn = UITheme.button("WEEKLY GAUNTLET", "icon_flame")
	_gauntlet_btn.toggle_mode = true
	_gauntlet_btn.add_theme_font_size_override("font_size", UITheme.SIZE_SMALL)
	_gauntlet_btn.position = Vector2(6, 6)
	_gauntlet_btn.size = Vector2(210, 40)
	_gauntlet_btn.tooltip_text = "One seed, one place and three mutators for everyone, every week. How deep can you go?"
	_gauntlet_btn.pressed.connect(_select.bind("gauntlet"))
	_scene.add_child(_gauntlet_btn)

	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(PANEL_X, 0)
	_scroll.size = Vector2(PANEL_W, SCENE_SIZE.y)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_panel = PanelKit.new()
	_scroll.add_child(_panel)
	GameState.changed.connect(func(): _panel.request_rebuild(_rebuild))
	GameState.kitchen_changed.connect(func(): _panel.request_soft(_rebuild, 10.0))    # v0.8.3: numbers only, now and then
	GameState.wallet_changed.connect(func(): _panel.request_soft(_rebuild, 10.0))
	_rebuild()


func _select(dest: String) -> void:
	_sel = dest
	Sfx.play("ui_click", -10.0)
	_scroll.scroll_vertical = 0
	_rebuild()


func _rebuild() -> void:
	var keep := _scroll.scroll_vertical
	_gauntlet_btn.set_pressed_no_signal(_sel == "gauntlet")
	_gauntlet_btn.text = "GAUNTLET ARMED" if GameState.gauntlet_armed else "WEEKLY GAUNTLET"
	_gauntlet_btn.modulate = Color.WHITE if GameState.can_run_gauntlet() else Color(1, 1, 1, 0.65)
	for dest in _pins:
		var b: Button = _pins[dest]
		var unlocked := GameState.dest_unlocked(dest)
		b.set_pressed_no_signal(dest == _sel)
		b.icon = Art.frame_texture("icon_lock") if not unlocked else Art.frame_texture(_fac_icon(Market.faction_of_dest(dest)))
		b.expand_icon = true
		b.modulate = Color.WHITE if unlocked else Color(1, 1, 1, 0.65)
	var pb: Button = _pins[GameState.parked]
	_truck.position = pb.position + Vector2(pb.size.x * 0.5 - 50, pb.size.y - 4)
	var fb: Button = _pins[GameState.destination]
	_flag.reset_size()
	_flag.position = fb.position + Vector2(fb.size.x * 0.5 - _flag.size.x * 0.5, -26)
	_panel.clear()
	if _sel == "gauntlet":
		_gauntlet_panel()
	else:
		_dest_panel(_sel)
	_restore.call_deferred(keep)


func _restore(v: int) -> void:
	_scroll.scroll_vertical = v


static func _fac_icon(fac: String) -> String:
	return "icon_neutral" if fac == "" else "icon_" + fac


func _dest_panel(dest: String) -> void:
	var d: Dictionary = WorldDB.DESTINATIONS[dest]
	var fac: String = d["faction"]
	var unlocked := GameState.dest_unlocked(dest)
	_panel.header(d["name"], UITheme.ACCENT, _fac_icon(fac), ("Neutral ground" if fac == "" else "%s turf" % WorldDB.FACTIONS[fac]["name"]))
	_panel.note(String(d["desc"]).to_upper(), UITheme.TEXT)
	var th := String(d.get("theme", ""))                # v0.8.0
	if WorldDB.THEMES.has(th):
		_panel.stat("Theme", String(WorldDB.THEMES[th]["name"]), Color(WorldDB.THEMES[th]["color"]))
	if not unlocked:
		_panel.note("LOCKED: " + GameState.unlock_text(dest).to_upper(), UITheme.BAD)
	# fight info
	_panel.sep()
	_panel.note("FIGHTING HERE", UITheme.HOT)
	var dl := GameState.dial(dest)
	_panel.stat("Health grows", "x%.2f / threat" % GameState.growth(dest, "health"), UITheme.HEALTH)
	_panel.stat("Armor grows", "x%.2f / threat" % GameState.growth(dest, "armor"), UITheme.ARMOR)
	_panel.stat("Shields grow", "x%.2f / threat" % GameState.growth(dest, "shield"), UITheme.SHIELD)
	for line in Balance.curve_notes(GameState.growth(dest, "health")):   # v0.6: the curve on top of the growth above
		_panel.note(line, UITheme.TEXT_DIM)
	var lean := GameState.affix_lean(dest)            # v0.6.4
	for aid in lean:
		if float(lean[aid]) > 1.0 and ItemDB.AFFIXES.has(aid):
			_panel.stat("Salvage leans", "%s x%s" % [String(ItemDB.AFFIXES[aid]["label"]), str(snappedf(float(lean[aid]), 0.1)).trim_suffix(".0")], UITheme.GOOD)
	var roster: Dictionary = d["roster"]
	if not roster.is_empty():
		var names := []
		for t in roster:
			names.append(EnemyDB.TYPES[t]["name"])
		_panel.stat("Common here", ", ".join(PackedStringArray(names)))
	var mats: Dictionary = d["mats"]
	var best_m := ""
	for m in mats:
		if best_m == "" or float(mats[m]) > float(mats[best_m]):
			best_m = m
	if float(mats[best_m]) > 1.0:
		_panel.stat("Extra drops", String(WorldDB.MATERIALS[best_m]["name"]), Color(WorldDB.MATERIALS[best_m]["color"]))
	for sid in SetDB.sets_at(dest):
		_panel.stat("Set pieces", SetDB.SETS[sid]["name"], SetDB.set_color(sid))
	var bp := GameState.blueprint_for_dest(dest)
	if not bp.is_empty():
		_panel.stat("Still blueprint", "%s @ threat %d" % [FuelDB.FUELS[bp["fuel"]]["still"], int(bp["threat"])], FuelDB.color_of(bp["fuel"]))
	for xm in ExoticDB.materials_at(dest):               # v0.8.0: each exotic material drops at one place
		_panel.stat("Exotic material", "%s @ threat %d" % [ExoticDB.MATERIALS[xm]["name"], int(ExoticDB.DROP_FROM)], Color(ExoticDB.MATERIALS[xm]["color"]))
	_panel.stat("Your best here", "threat %d" % int(GameState.best_threat_at.get(dest, 0)))
	if unlocked:
		_targeted_loot(dest)
	if int(GameState.stats.get("best_threat", 0)) >= 15:
		_panel.note("PAST THREAT %d THE RUN TURNS INFESTED: SALVAGE IS T4 ONLY, MALEVOLENT PARTS DROP, EVERY LEVEL ADDS A MUTATOR, AND QUALITY AND MUTAGEN GO UP. ELITES DROP LOOT FROM 2 LEVELS HIGHER, SO THEIRS TURNS INFESTED PAST THREAT %d." % [EndgameDB.INFESTED_FROM, EndgameDB.INFESTED_FROM - 2], UITheme.MUTAGEN)
	# heat dial
	var row := HBoxContainer.new()
	_panel.add_child(row)
	row.add_child(UITheme.icon_rect("icon_heat", 26))
	var hl := UITheme.label("HEAT DIAL %d/%d" % [dl, Balance.HEAT_DIAL_MAX], UITheme.SIZE_SMALL, UITheme.HOT)
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(hl)
	var minus := UITheme.button("-")
	minus.custom_minimum_size = Vector2(40, 34)
	minus.disabled = dl <= 0
	minus.pressed.connect(_dial.bind(dest, -1))
	row.add_child(minus)
	var plus := UITheme.button("+")
	plus.custom_minimum_size = Vector2(40, 34)
	plus.disabled = dl >= Balance.HEAT_DIAL_MAX
	plus.pressed.connect(_dial.bind(dest, 1))
	row.add_child(plus)
	if dl > 0:
		_panel.note("+%.2f GROWTH, +%d%% CRATES/SETS/ELITES, +%d%% MEAT, +%d%% MATERIALS" % [Balance.HEAT_DIAL_GROWTH * dl,
			int(Balance.HEAT_DIAL_DROPS * 100 * dl), int(Balance.HEAT_DIAL_MEAT * 100 * dl), int(Balance.HEAT_DIAL_MATS * 100 * dl)], UITheme.HOT)
	else:
		_panel.note("TURN IT UP FOR TOUGHER MUTANTS AND BETTER LOOT.")
	_start_dial(dest)
	var is_dest := GameState.destination == dest
	_panel.action("⚔ FIGHTING HERE" if is_dest else "⚔ FIGHT HERE", {}, _fight.bind(dest), unlocked and not is_dest, "icon_flame")
	if is_dest and GameState.gauntlet_armed:
		_panel.note("THE GAUNTLET IS ARMED: THE NEXT RUN IS THIS WEEK'S GAUNTLET, NOT A NORMAL RUN HERE.", UITheme.HOT)
	_remote_controls(dest)
	_eightball_controls()
	_loadout_picker()
	# market
	_panel.sep()
	var is_parked := GameState.parked == dest
	_panel.note("SELLING HERE", UITheme.CASH)
	_panel.action("TRUCK PARKED HERE" if is_parked else "PARK THE TRUCK HERE", {}, _park.bind(dest), unlocked and not is_parked, "icon_wagon")
	if fac == "":
		_panel.note("THE NEUTRAL MARKET PAYS A FLAT x%.1f FOR ANY SAUCE AND EARNS NO REPUTATION." % Balance.NEUTRAL_FIT)
	else:
		_faction_info(fac)
	_estimate(fac)


# ----------------------------------------------------------------------- v0.4: targeted loot, loadouts
func _targeted_loot(dest: String) -> void:
	var slot := GameState.featured_slot(dest)
	var pick: Dictionary = GameState.target_pick.get(dest, {})
	var picked := not pick.is_empty() and int(pick.get("day", -1)) == GameState.day_index()
	_panel.stat("Featured today", "%s x%d drops%s" % [ItemDB.SLOT_NAMES[slot], int(EndgameDB.TARGET_WEIGHT), " (your pick)" if picked else ""], UITheme.ACCENT)
	_panel.note("PICK THE FEATURED SLOT HERE FOR TODAY (%d SHARDS):" % EndgameDB.TARGET_PICK_SHARDS)
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 3)
	flow.add_theme_constant_override("v_separation", 3)
	_panel.add_child(flow)
	for sl in ItemDB.SLOTS + ["tankmod"]:
		var b := UITheme.button("", ItemDB.SLOT_ICONS[sl])
		b.custom_minimum_size = Vector2(38, 38)
		b.toggle_mode = true
		b.set_pressed_no_signal(sl == slot)
		b.disabled = sl == slot or GameState.shards < EndgameDB.TARGET_PICK_SHARDS
		b.tooltip_text = "Feature %s here today" % ItemDB.SLOT_NAMES[sl]
		b.pressed.connect(_pick_target.bind(dest, sl))
		flow.add_child(b)


func _pick_target(dest: String, slot: String) -> void:
	if GameState.pick_target(dest, slot):
		Sfx.play("buy", -6.0)
		GameState.notify.emit("%s featured at %s today" % [ItemDB.SLOT_NAMES[slot], WorldDB.DESTINATIONS[dest]["name"]], UITheme.ACCENT)


## Pick which saved loadout the pig takes on the next run.
func _loadout_picker() -> void:
	if GameState.loadouts.is_empty():
		_panel.note("SAVE LOADOUTS IN THE LOADOUT TAB TO SWAP WHOLE BUILDS HERE.")
		return
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	_panel.add_child(row)
	row.add_child(UITheme.icon_rect("icon_crate", 26))
	var ob := OptionButton.new()
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.focus_mode = Control.FOCUS_NONE
	ob.clip_text = true
	ob.fit_to_longest_item = false
	ob.add_theme_font_size_override("font_size", UITheme.SIZE_SMALL)
	ob.add_item("TAKE A SAVED LOADOUT...")
	for i in GameState.loadouts.size():
		var l: Dictionary = GameState.loadouts[i]
		ob.add_item(("%s · %s" % [l["name"], GameState.loadout_tag(l)]).to_upper())
	ob.select(0)
	ob.item_selected.connect(_take_loadout)
	row.add_child(ob)


func _take_loadout(idx: int) -> void:
	if idx <= 0:
		return
	var missing := GameState.apply_loadout(idx - 1)
	Sfx.play("craft", -6.0)
	var nm := String(GameState.loadouts[idx - 1]["name"])
	GameState.notify.emit("Taking " + nm + ("" if missing.is_empty() else " (%d part%s missing)" % [missing.size(), "" if missing.size() == 1 else "s"]), UITheme.GOOD if missing.is_empty() else UITheme.ACCENT)


# ----------------------------------------------------------------------- v0.4: weekly Gauntlet
func _gauntlet_panel() -> void:
	var g := GameState.gauntlet_week()
	var left := 604800.0 - fmod(Time.get_unix_time_from_system() + GameState.time_offset, 604800.0)
	_panel.header("Weekly Gauntlet", UITheme.HOT, "icon_flame", "week %d · resets in %dd %dh" % [int(g["week"]), int(left / 86400.0), int(fmod(left, 86400.0) / 3600.0)])
	_panel.note("SAME SEED, PLACE AND MUTATORS FOR EVERYONE THIS WEEK. STARTS AT THREAT %d. SCORE: THE DEEPEST THREAT YOU REACH, TIES BROKEN BY TIME SURVIVED." % EndgameDB.GAUNTLET_START_THREAT, UITheme.TEXT)
	_panel.stat("Where", WorldDB.DESTINATIONS[g["dest"]]["name"], UITheme.ACCENT)
	for mid in g["mutators"]:
		var m: Dictionary = EndgameDB.MUTATORS.get(mid, {})
		if m.is_empty():
			continue
		_panel.stat("Mutator", m["name"], UITheme.MUTAGEN)
		_panel.note(String(m["desc"]).to_upper())
	if not GameState.can_run_gauntlet():
		_panel.note("REACH THREAT %d ANYWHERE TO ENTER." % EndgameDB.GAUNTLET_START_THREAT, UITheme.BAD)
	elif GameState.gauntlet_armed:
		_panel.note("ARMED: YOUR NEXT RUN IS THE GAUNTLET.", UITheme.HOT)
		_panel.action("DISARM (NEXT RUN IS NORMAL)", {}, _arm.bind(false))
	else:
		_panel.action("ARM: MAKE THE NEXT RUN THE GAUNTLET", {}, _arm.bind(true), true, "icon_flame")
	_loadout_picker()
	# the board
	_panel.sep()
	_panel.header("Board", UITheme.ACCENT, "icon_crate", "this week · this computer")
	var fuels := [""]
	for b in GameState.board:
		if int(b.get("week", -1)) == int(g["week"]) and String(b.get("fuel", "")) != "" and not fuels.has(b["fuel"]):
			fuels.append(b["fuel"])
	if fuels.size() > 1:
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 3)
		flow.add_theme_constant_override("v_separation", 3)
		_panel.add_child(flow)
		for f in fuels:
			var fb := UITheme.button("OVERALL" if f == "" else String(FuelDB.FUELS.get(f, {"name": f})["name"]).to_upper())
			fb.toggle_mode = true
			fb.add_theme_font_size_override("font_size", UITheme.SIZE_SMALL)
			fb.set_pressed_no_signal(f == _board_fuel)
			fb.custom_minimum_size = Vector2(0, 32)
			fb.pressed.connect(_board_filter.bind(f))
			flow.add_child(fb)
	var rows := GameState.board_rows(int(g["week"]), _board_fuel)
	if rows.is_empty():
		_panel.note("NO RUNS YET THIS WEEK.")
	for i in mini(rows.size(), 20):
		var r: Dictionary = rows[i]
		var t := float(r["time"])
		var fname := String(FuelDB.FUELS.get(r.get("fuel", ""), {"name": "?"})["name"])
		var label := "#%d  THREAT %d  %d:%02d  %s" % [i + 1, int(r["threat"]), int(t / 60.0), int(fmod(t, 60.0)), fname.to_upper()]
		_panel.list_button(label, "icon_flame", UITheme.ACCENT if i == 0 else UITheme.TEXT, _pick_board_row.bind(i), i == _board_row)
		if i == _board_row:
			_panel.note(("%s · %s" % [String(r.get("date", "")), "EXTRACTED" if bool(r.get("extracted", false)) else "ROASTED"]).to_upper())
			if String(r.get("code", "")) != "":
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 4)
				_panel.add_child(row)
				var ce := UITheme.line_edit("", String(r["code"]), 0)
				ce.select_all_on_focus = true
				row.add_child(ce)
				var cb := UITheme.button("COPY CODE")
				cb.custom_minimum_size = Vector2(0, 34)
				cb.pressed.connect(_copy_code.bind(String(r["code"])))
				row.add_child(cb)


func _arm(on: bool) -> void:
	GameState.arm_gauntlet(on)
	Sfx.play("craft", -6.0)
	if on:
		GameState.notify.emit("Gauntlet armed: next run is this week's Gauntlet", UITheme.HOT)


func _board_filter(f: String) -> void:
	_board_fuel = f
	_board_row = -1
	Sfx.play("ui_click", -10.0)
	_rebuild()


func _pick_board_row(i: int) -> void:
	_board_row = -1 if _board_row == i else i
	Sfx.play("ui_click", -10.0)
	_rebuild()


func _copy_code(code: String) -> void:
	DisplayServer.clipboard_set(code)
	GameState.notify.emit("Build code copied", UITheme.GOOD)


func _faction_info(fac: String) -> void:
	var fd: Dictionary = WorldDB.FACTIONS[fac]
	var now := GameState.now()
	var col := Color(fd["color"])
	_panel.header(fd["name"], col, _fac_icon(fac), fd["who"])
	var ideal := Market.ideal(fac, now)
	var base: Array = fd["ideal"]
	_panel.stat("Wants (spicy/sweet/savory)", "%d / %d / %d" % [int(ideal[0]), int(ideal[1]), int(ideal[2])], col)
	for fad in Market.fads(now):
		if fad["faction"] == fac:
			var left := float(fad["ends"]) - now
			_panel.note("FAD: %s %s FOR %s" % [String(Balance.TASTES[fad["taste"]]).to_upper(), "UP" if int(fad["shift"]) > 0 else "DOWN",
				_hours(left)], UITheme.ACCENT)
	if int(ideal[0]) != int(base[0]) or int(ideal[1]) != int(base[1]) or int(ideal[2]) != int(base[2]):
		_panel.note("USUALLY %d / %d / %d." % [int(base[0]), int(base[1]), int(base[2])])
	_panel.stat("Favorite cut", WorldDB.CUTS[fd["cut"]]["name"] + " x%.2f" % Balance.FAVORED_CUT_MULT)
	var f: Array = GameState.fatigue[fac]
	var ftxt := []
	for i in 3:
		ftxt.append("%s -%d%%" % [String(Balance.TASTES[i]).substr(0, 3).to_upper(), int(round(float(f[i]) * 100))])
	_panel.stat("Fatigue", "  ".join(PackedStringArray(ftxt)), UITheme.TEXT_DIM)
	_panel.note("SELLING THE SAME TASTE OVER AND OVER BORES THEM; IT RECOVERS OVER TIME.")
	var lvl := Market.rep_level(fac)
	var prog := Market.rep_progress(fac)
	_panel.stat("Reputation", "level %d/%d" % [lvl, Balance.REP_LEVELS.size()], col)
	_panel.bar(prog.x, prog.y, col, 12.0)
	_panel.note("GETTING OUT OF A RUN HERE EARNS REPUTATION FOR EVERY KILL; SO DO THE CREW'S TRIPS AND GOOD-FIT SAUCES SOLD HERE.")
	# v0.7.8: favor, for exotic blueprints
	var fuels := []
	for fid in FuelDB.ORDER:
		if ExoticDB.FACTION_OF.get(fid, "") == fac:
			fuels.append(String(FuelDB.FUELS[fid]["name"]).to_upper())
	_panel.stat("Favor", UITheme.grouped(int(GameState.favor.get(fac, 0.0))), Color(ItemDB.EXOTIC_COLOR))
	_panel.note("FAVOR BUYS EXOTIC BLUEPRINTS FOR %s (CRAFT TAB > EXOTICS). YOU EARN IT WITH REPUTATION; SPENDING IT KEEPS YOUR LEVEL." % " AND ".join(PackedStringArray(fuels)), UITheme.TEXT_DIM)
	var rewards: Dictionary = fd["rewards"]
	for rl in rewards:
		var r: Dictionary = rewards[rl]
		var got := lvl >= int(rl)
		_panel.note("%s %d: %s" % ["✓" if got else "•", int(rl), String(r["text"]).to_upper()], UITheme.GOOD if got else UITheme.TEXT_DIM)
		if got and r.has("rare"):
			var ing: String = r["rare"]
			var idat: Dictionary = WorldDB.INGREDIENTS[ing]
			_panel.action("BUY %s (HAVE %d)" % [String(idat["name"]).to_upper(), int(GameState.ingredients.get(ing, 0))],
				{"cash": int(idat["price"])}, _buy_rare.bind(ing), true, "icon_ingredient")


func _estimate(fac: String) -> void:
	var now := GameState.now()
	var stock: Array = GameState.cooked_meat + GameState.smoker + GameState.sauced_meat
	if stock.is_empty():
		return
	var total := 0.0
	var n := 0
	for l in stock:
		total += Market.unit_price(l, fac, now) * int(l["qty"])
		n += int(l["qty"])
	_panel.sep()
	_panel.stat("Your sauced stock here", "~%s (%d cuts)" % [UITheme.money(total), n], UITheme.CASH)


static func _hours(sec: float) -> String:
	var h := int(sec / 3600.0)
	var m := int(fmod(sec, 3600.0) / 60.0)
	return "%dH %02dM" % [h, m]


## v0.7.3: Shoggoth Remote Control: whether runs start with the Shoggoth driving, and when it
## calls the truck. [R] in a run hands the controls back and forth either way.
func _remote_controls(dest: String) -> void:
	var on := GameState.remote_on
	var row := HBoxContainer.new()
	row.name = "RemoteRow"
	_panel.add_child(row)
	row.add_child(UITheme.icon_rect("icon_shoggoth", 26))
	var l := UITheme.label("SHOGGOTH REMOTE CONTROL", UITheme.SIZE_SMALL, RunHUD.REMOTE_COLOR if on else UITheme.TEXT_DIM)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var b := UITheme.button("ON" if on else "OFF")
	b.name = "RemoteToggle"
	b.toggle_mode = true
	b.set_pressed_no_signal(on)
	b.custom_minimum_size = Vector2(64, 34)
	b.tooltip_text = "Start runs with the Shoggoth driving the pig. It eats 1 cut of meat in 5 while it drives."
	b.pressed.connect(func():
		GameState.set_remote(not GameState.remote_on)
		Sfx.play("ui_click", -8.0))
	row.add_child(b)
	if not on:
		_panel.note("THE SHOGGOTH CAN DRIVE THE PIG FOR YOU, FOR 1 CUT OF MEAT IN %d. [R] IN A RUN HANDS IT THE CONTROLS." % int(round(1.0 / Balance.REMOTE_TAX)))
		return
	var trow := HBoxContainer.new()
	trow.name = "RemoteTruckRow"
	_panel.add_child(trow)
	var tl := UITheme.label("TRUCK: " + GameState.remote_truck_text(dest), UITheme.SIZE_SMALL, RunHUD.REMOTE_COLOR)
	tl.name = "RemoteTruck"
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART       # never widen the panel
	trow.add_child(tl)
	var ch := GameState.remote_truck_choices()
	var at := ch.find(GameState.remote_truck)
	for step in [-1, 1]:
		var sb := UITheme.button("-" if step < 0 else "+")
		sb.custom_minimum_size = Vector2(40, 34)
		sb.disabled = (step < 0 and at <= 0) or (step > 0 and at >= ch.size() - 1)
		sb.pressed.connect(func():
			GameState.cycle_remote_truck(step)
			Sfx.play("ui_click", -8.0))
		trow.add_child(sb)
	_panel.note("IT AIMS, BURNS, VENTS AND SWAPS TANKS, AND CALLS THE TRUCK AT THAT THREAT OR WHEN THE PIG IS DOWN TO %d HP. ITS FEE: 1 CUT OF MEAT IN %d WHILE IT DRIVES. [R] IN A RUN TAKES THE CONTROLS BACK." % [
		Balance.REMOTE_HURT_HP, int(round(1.0 / Balance.REMOTE_TAX))], RunHUD.REMOTE_COLOR)


## v0.7.7: START THREAT, beside the heat dial: skip the opening waves, up to your best here minus 7.
func _start_dial(dest: String) -> void:
	var top := GameState.start_dial_max(dest)
	var v := GameState.start_threat(dest)
	var row := HBoxContainer.new()
	row.name = "StartRow"
	_panel.add_child(row)
	row.add_child(UITheme.icon_rect("icon_flame", 26))
	var l := UITheme.label("START THREAT %d/%d" % [v, top], UITheme.SIZE_SMALL, UITheme.ACCENT if v > 0 else UITheme.TEXT_DIM)
	l.name = "StartLabel"
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	for step in [-1, 1]:
		var b := UITheme.button("-" if step < 0 else "+")
		b.name = "StartMinus" if step < 0 else "StartPlus"
		b.custom_minimum_size = Vector2(40, 34)
		b.disabled = (step < 0 and v <= 0) or (step > 0 and v >= top)
		b.pressed.connect(_start.bind(dest, step))
		row.add_child(b)
	if top <= 0:
		_panel.note("START THREAT OPENS ONCE YOUR BEST HERE PASSES %d: RUNS CAN THEN START UP TO %d LEVELS BELOW YOUR BEST." % [int(Balance.START_THREAT_GAP), int(Balance.START_THREAT_GAP)])
	elif v > 0:
		_panel.note("RUNS HERE START AT THREAT %d: THE EASY OPENING WAVES ARE SKIPPED (AND THEIR DROPS). THE SMOKER STILL NEEDS %d S OF SURVIVAL." % [v, int(Balance.COOK_TIME)], UITheme.ACCENT)
	else:
		_panel.note("SKIP THE OPENING WAVES: RUNS CAN START AT UP TO THREAT %d HERE (YOUR BEST HERE MINUS %d)." % [top, int(Balance.START_THREAT_GAP)])


func _start(dest: String, step: int) -> void:
	GameState.set_start_dial(dest, GameState.start_threat(dest) + step)
	Sfx.play("ui_click", -8.0)


## v0.7.7: the Magic 8-Ball.
func _eightball_controls() -> void:
	var eb := GameState.eightball
	if eb.is_empty():
		_panel.note("MAGIC 8-BALL: IT SCHEDULES SHOGGOTH RUNS, ONE AFTER ANOTHER, AT THE TURF OF THE FACTION WITH THE LOWEST REPUTATION, OR FOR A BUILD YOU ORDER IN THE SHOWROOM. NO FEE; THE SHOGGOTH TAKES ITS 1 CUT IN %d." % int(round(1.0 / Balance.REMOTE_TAX)), UITheme.TEXT_DIM)
		var hb := _panel.action("HIRE THE MAGIC 8-BALL", {}, func():
			GameState.hire_eightball()
			Sfx.play("buy", -6.0), true, "icon_shoggoth")
		hb.name = "HireEightBall"
		return
	var on := GameState.eightball_on()
	var row := HBoxContainer.new()
	row.name = "EightBallRow"
	_panel.add_child(row)
	row.add_child(UITheme.icon_rect("icon_shoggoth", 26))
	var l := UITheme.label("MAGIC 8-BALL [B]", UITheme.SIZE_SMALL, UITheme.ACCENT if on else UITheme.TEXT_DIM)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var b := UITheme.button("ON" if on else "OFF")
	b.name = "EightBallToggle"
	b.toggle_mode = true
	b.set_pressed_no_signal(on)
	b.custom_minimum_size = Vector2(64, 34)
	b.tooltip_text = "On: Shoggoth runs at the lowest-reputation faction's turf, one after another (B does the same anywhere)."
	b.pressed.connect(func():
		GameState.set_eightball(not GameState.eightball_on())
		Sfx.play("ui_click", -8.0))
	row.add_child(b)
	var d := GameState.eightball_dest()
	_panel.note("NEXT: %s. %s." % [String(WorldDB.DESTINATIONS[d]["name"]).to_upper(), GameState.eightball_reason().to_upper()], UITheme.ACCENT if on else UITheme.TEXT)
	_eightball_order()
	_eightball_craft_controls()
	_crew_orders()
	_panel.note("%d S AFTER YOU'RE BACK IN THE SMOKEHOUSE IT STARTS THE RUN WITH THE SHOGGOTH DRIVING (ITS TRUCK SETTING ABOVE AND EACH PLACE'S DIALS APPLY), LEAVES THE RESULT SCREEN BY ITSELF AND GOES AGAIN. A DEATH STOPS IT. RUNS SO FAR: %d." % [
		int(Balance.EIGHTBALL_DELAY), int(eb.get("runs", 0))])
	var pb := _panel.action("PUT THE 8-BALL AWAY", {}, func():
		GameState.let_eightball_go()
		Sfx.play("ui_click", -8.0))
	pb.name = "PutEightBallAway"


## v0.7.11: the order it's farming for (a Showroom ad), its targeted-loot picks, and links.
## v0.8.2: one order list for you and the crew: each order names who it's for.
func _eightball_order() -> void:
	var o := GameState.eightball_order()
	var ad := GameState.eightball_ad()
	if ad.is_empty():
		var sb := _panel.action("ORDER A BUILD IN THE SHOWROOM", {}, func():
			if hub:
				hub.show_tab(hub.TAB_SHOWROOM), true, "icon_flame")
		sb.name = "GoShowroom"
		sb.tooltip_text = "Pick an ad in the Showroom, choose who it's for (you or a cat) and press ORDER: the 8-Ball then farms for that build (where its missing parts drop, and the targeted loot it needs)."
		return
	var who := GameState.order_for_name(int(o["for"]))
	var row := VBoxContainer.new()
	row.name = "EightBallOrder"
	row.add_theme_constant_override("separation", 4)
	_panel.add_child(row)
	var l := UITheme.label("ORDER: %s FOR %s" % [String(ad["product"]).to_upper(), who], UITheme.SIZE_SMALL, BuildAds.arch_color(ad["arch"]))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(l)
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 6)
	row.add_child(btns)
	var see := UITheme.button("SEE THE AD")
	see.name = "SeeAd"
	see.custom_minimum_size = Vector2(0, 34)
	see.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	see.add_theme_font_size_override("font_size", 14)
	see.pressed.connect(func():
		if hub:
			hub.showroom_ad(ad["id"]))
	btns.add_child(see)
	var cancel := UITheme.button("CANCEL ORDER")
	cancel.name = "CancelOrder"
	cancel.custom_minimum_size = Vector2(0, 34)
	cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel.add_theme_font_size_override("font_size", 14)
	cancel.pressed.connect(func():
		GameState.cancel_order()
		Sfx.play("ui_click", -8.0))
	btns.add_child(cancel)
	var picks := bool(GameState.eightball.get("picks", true))
	var tgt = GameState._owner_call(int(o["for"]), func(): return GameState.ad_target_slot(ad))
	tgt = String(tgt) if tgt != null else ""
	var prow := HBoxContainer.new()
	prow.name = "EightBallPicks"
	_panel.add_child(prow)
	var pl := UITheme.label(("TARGETED LOOT: BUYS THE %s PICK (%d SHARDS) WHERE IT FIGHTS" % [String(ItemDB.SLOT_NAMES[tgt]).to_upper(), EndgameDB.TARGET_PICK_SHARDS]) if tgt != ""
		else "TARGETED LOOT: EVERY LANE IS IN, NOTHING TO BUY", 15, UITheme.TEXT if picks else UITheme.TEXT_DIM)
	pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prow.add_child(pl)
	var pb := UITheme.button("ON" if picks else "OFF")
	pb.name = "EightBallPicksToggle"
	pb.toggle_mode = true
	pb.set_pressed_no_signal(picks)
	pb.custom_minimum_size = Vector2(64, 34)
	pb.tooltip_text = "On: each run it buys the targeted-loot pick for the slot the order needs (unless it's today's featured slot there already). Picks bought: %d." % int(GameState.eightball.get("bought", 0))
	pb.pressed.connect(func():
		GameState.set_eightball_picks(not bool(GameState.eightball.get("picks", true)))
		Sfx.play("ui_click", -8.0))
	prow.add_child(pb)
	# v0.7.12: equip best after each run until the ad is matched (v0.8.2: on whoever the order is for)
	var auto: bool = bool(GameState.eightball.get("auto_equip", true))
	var miss := GameState.order_missing(o)
	var arow := HBoxContainer.new()
	arow.name = "EightBallAuto"
	_panel.add_child(arow)
	var al := UITheme.label(("EQUIP BEST AFTER EACH RUN UNTIL MATCHED" if auto else "EQUIP BEST AFTER EACH RUN: OFF (NEW LOOT FOR IT IS STILL LOCKED AND PUT ON)") +
		("  ·  MATCHED" if miss.is_empty() else "  ·  %d TO GO" % miss.size()), 15, UITheme.TEXT if auto else UITheme.TEXT_DIM)
	al.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	al.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	al.tooltip_text = "Still missing: " + (", ".join(PackedStringArray(miss)) if not miss.is_empty() else "nothing")
	al.mouse_filter = Control.MOUSE_FILTER_PASS
	arow.add_child(al)
	var ab := UITheme.button("ON" if auto else "OFF")
	ab.name = "EightBallAutoToggle"
	ab.toggle_mode = true
	ab.set_pressed_no_signal(auto)
	ab.custom_minimum_size = Vector2(64, 34)
	ab.tooltip_text = "On: after each run (and each crew trip) it equips the best you have for each order on whoever it's for (a cat while it's home), until they wear the whole ad; then the order leaves the list."
	ab.pressed.connect(func():
		GameState.set_eightball_auto_equip(not bool(GameState.eightball.get("auto_equip", true)))
		Sfx.play("ui_click", -8.0))
	arow.add_child(ab)
	# v0.8.2: SCRAP WHAT NO ORDER WANTS
	var sc := bool(GameState.eightball.get("scrap_unwanted", false))
	var srow := HBoxContainer.new()
	srow.name = "ScrapUnwanted"
	srow.add_theme_constant_override("separation", 4)
	_panel.add_child(srow)
	var sl := UITheme.label("SCRAP WHAT NO ORDER WANTS", 15, UITheme.TEXT if sc else UITheme.TEXT_DIM)
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.tooltip_text = "On: loot from runs and crew trips that no order on the list wants is scrapped on the way home (in place of the loot filter). Keystones and exotics are always kept."
	sl.mouse_filter = Control.MOUSE_FILTER_PASS
	srow.add_child(sl)
	var n_now := GameState.unwanted_parts().size()
	var sn := UITheme.button("SCRAP %d NOW" % n_now)
	sn.name = "ScrapUnwantedNow"
	sn.custom_minimum_size = Vector2(0, 34)
	sn.add_theme_font_size_override("font_size", 13)
	sn.disabled = n_now == 0
	sn.tooltip_text = "Scrap the %d parts in your stash no order wants (not worn, locked, on a cat, in a saved loadout, keystones or exotics)." % n_now
	sn.pressed.connect(func():
		var got := GameState.scrap_unwanted_now()
		Sfx.play("scrap", -6.0)
		GameState.notify.emit("Scrapped %d parts no order wants: %s" % [int(got.get("n", 0)), GameState.gains_text(got)], UITheme.ACCENT))
	srow.add_child(sn)
	var sb2 := UITheme.button("ON" if sc else "OFF")
	sb2.name = "ScrapUnwantedToggle"
	sb2.toggle_mode = true
	sb2.set_pressed_no_signal(sc)
	sb2.custom_minimum_size = Vector2(64, 34)
	sb2.tooltip_text = sl.tooltip_text
	sb2.pressed.connect(func():
		GameState.set_scrap_unwanted(not bool(GameState.eightball.get("scrap_unwanted", false)))
		Sfx.play("ui_click", -8.0))
	srow.add_child(sb2)
	# v0.8.3: parts locked before the 8-Ball marked its own locks, that no order uses now
	var old_locks := GameState.old_order_locks().size()
	if old_locks > 0:
		var ub := UITheme.button("UNLOCK %d LOCKED PARTS NO ORDER USES" % old_locks)
		ub.name = "UnlockOldLocks"
		ub.custom_minimum_size = Vector2(0, 34)
		ub.add_theme_font_size_override("font_size", 13)
		ub.tooltip_text = "Locked parts no order on the list uses (not worn, not on a cat, not in a saved loadout, not keystones or exotics).\nParts locked before v0.8.3 don't say whether you or the 8-Ball locked them, so this asks first: it unlocks yours too. From v0.8.3 the 8-Ball lets go of its own locks by itself."
		ub.pressed.connect(func():
			if not ub.has_meta("armed"):
				ub.set_meta("armed", true)
				ub.text = "CONFIRM: UNLOCK %d (YOURS TOO)" % old_locks
				ub.add_theme_color_override("font_color", UITheme.BAD)
				return
			var n := GameState.unlock_old_order_locks()
			Sfx.play("ui_click", -8.0)
			GameState.notify.emit("Unlocked %d parts no order uses" % n, UITheme.ACCENT))
		_panel.add_child(ub)
	# the list: every order, who it's for, UP / DOWN / X
	var list := GameState.orders()
	_panel.note("ORDERS (THE 8-BALL FARMS THE FIRST; THE CREW THE FIRST FOR A CAT). FOR: CHANGES WHO GETS IT:", UITheme.TEXT_DIM)
	for i in list.size():
		var qa := BuildAds.get_ad(String(list[i]["ad"]))
		var qr := HBoxContainer.new()
		qr.name = "order_%d" % i
		qr.add_theme_constant_override("separation", 4)
		_panel.add_child(qr)
		var ql := UITheme.label("%d. %s" % [i + 1, String(qa["product"]).to_upper()], 15, BuildAds.arch_color(qa["arch"]))
		ql.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ql.clip_text = true
		ql.tooltip_text = String(GameState.order_next_step(list[i]).get("why", ""))
		ql.mouse_filter = Control.MOUSE_FILTER_PASS
		qr.add_child(ql)
		var fb := UITheme.button("FOR: %s" % GameState.order_for_name(int(list[i]["for"])))
		fb.name = "OrderFor"
		fb.custom_minimum_size = Vector2(96, 30)
		fb.add_theme_font_size_override("font_size", 13)
		fb.clip_text = true
		fb.disabled = GameState.crew.is_empty()
		fb.tooltip_text = "Who gets this build: you, or a cat on the crew (press to go round them)."
		fb.pressed.connect(func():
			GameState.cycle_order_for(i)
			Sfx.play("ui_click", -8.0))
		qr.add_child(fb)
		for spec in [["UP", -1], ["DOWN", 1]]:
			var mb := UITheme.button(spec[0])
			mb.name = "Move%s" % String(spec[0]).capitalize()
			mb.custom_minimum_size = Vector2(56, 30)
			mb.add_theme_font_size_override("font_size", 13)
			mb.disabled = (spec[1] < 0 and i == 0) or (spec[1] > 0 and i == list.size() - 1)
			mb.pressed.connect(func():
				GameState.move_order_at(i, int(spec[1]))
				Sfx.play("ui_click", -8.0))
			qr.add_child(mb)
		var xb := UITheme.button("X")
		xb.name = "Unqueue"
		xb.custom_minimum_size = Vector2(34, 30)
		xb.add_theme_font_size_override("font_size", 13)
		xb.tooltip_text = "Take it off the list."
		xb.pressed.connect(func():
			GameState.remove_order_at(i)
			Sfx.play("ui_click", -8.0))
		qr.add_child(xb)


## v0.8.1: CRAFT FOR THE ORDER and the share of Sprinkles it keeps.
func _eightball_craft_controls() -> void:
	var eb := GameState.eightball
	var on := bool(eb.get("craft", false))
	var row := HBoxContainer.new()
	row.name = "EightBallCraft"
	_panel.add_child(row)
	var ad := GameState.eightball_ad()
	var plan := GameState.eightball_craft_plan(ad)
	var names := plan.map(func(st): return String(st["label"]).to_upper())
	var txt := "CRAFT FOR THE ORDER"
	if ad.is_empty():
		txt += ": NO ORDER YET"
	elif names.is_empty():
		txt += ": NOTHING IT CAN CRAFT NOW"
	else:
		txt += ": " + ", ".join(PackedStringArray(names.slice(0, 4))) + (" +%d MORE" % (names.size() - 4) if names.size() > 4 else "")
	var l := UITheme.label(txt, 15, UITheme.TEXT if on else UITheme.TEXT_DIM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var b := UITheme.button("ON" if on else "OFF")
	b.name = "EightBallCraftToggle"
	b.toggle_mode = true
	b.set_pressed_no_signal(on)
	b.custom_minimum_size = Vector2(64, 34)
	b.tooltip_text = "On: before and after each 8-Ball run it crafts what the order lacks: set pieces up to 4 (buying their blueprints with shards), a lane part at your top tier for each slot below it (lanes you know), and the exotic upgrade. It never spends into the share of Sprinkles it keeps. Crafted so far: %d." % int(eb.get("crafted", 0))
	b.pressed.connect(func():
		GameState.set_eightball_craft(not bool(GameState.eightball.get("craft", false)))
		Sfx.play("ui_click", -8.0))
	row.add_child(b)
	var keep := HBoxContainer.new()
	keep.name = "EightBallCraftKeep"
	keep.add_theme_constant_override("separation", 4)
	_panel.add_child(keep)
	var kl := UITheme.label("KEEPS", 14, UITheme.TEXT_DIM)
	keep.add_child(kl)
	for r in [0.0, 0.25, 0.5, 0.75]:
		var kb := UITheme.button("%d%%" % int(round(r * 100)))
		kb.name = "craft_keep_%d" % int(round(r * 100))
		kb.toggle_mode = true
		kb.set_pressed_no_signal(is_equal_approx(float(eb.get("craft_reserve", 0.25)), r))
		kb.custom_minimum_size = Vector2(0, 30)
		kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kb.add_theme_font_size_override("font_size", 13)
		kb.tooltip_text = "The share of your Energy Sprinkles crafting for the order never touches."
		kb.pressed.connect(func():
			GameState.set_eightball_craft_reserve(r)
			Sfx.play("ui_click", -8.0))
		keep.add_child(kb)


## v0.8.1: the crew's orders and CREW FARMS TOO.
func _crew_orders() -> void:
	var eb := GameState.eightball
	_panel.sep()
	_panel.note("THE CREW", UITheme.ACCENT)
	var on := bool(eb.get("crew_farm", false))
	var row := HBoxContainer.new()
	row.name = "CrewFarm"
	_panel.add_child(row)
	var fad := GameState.crew_farming_ad()
	var what := ("AN ORDER FOR %s" % GameState.order_for_name(int(GameState.crew_order()["for"]))) if not GameState.crew_order().is_empty() else ("THE 8-BALL'S ORDER" if not fad.is_empty() else "WHERE THE 8-BALL WOULD GO")
	var dest := GameState.crew_dest()
	var l := UITheme.label("CREW FARMS TOO: %s, AT %s" % [what, String(WorldDB.DESTINATIONS.get(dest, {}).get("name", "?")).to_upper()], 15, UITheme.TEXT if on else UITheme.TEXT_DIM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var b := UITheme.button("ON" if on else "OFF")
	b.name = "CrewFarmToggle"
	b.toggle_mode = true
	b.set_pressed_no_signal(on)
	b.custom_minimum_size = Vector2(64, 34)
	b.tooltip_text = "On: the 8-Ball sends every idle, rested cat out by itself at the highest threat it's safe at (a cat with an order wears it first, the rest take the best free parts): for the first order for a cat, else the 8-Ball's, else where the 8-Ball would fight. Cats sent so far: %d." % int(eb.get("crew_sent", 0))
	b.pressed.connect(func():
		GameState.set_crew_farm(not bool(GameState.eightball.get("crew_farm", false)))
		Sfx.play("ui_click", -8.0))
	row.add_child(b)
	var mins := HBoxContainer.new()
	mins.name = "CrewMinutes"
	mins.add_theme_constant_override("separation", 4)
	_panel.add_child(mins)
	mins.add_child(UITheme.label("TRIPS", 14, UITheme.TEXT_DIM))
	for m in Balance.CREW_TRIP_MINUTES:
		var mb := UITheme.button(("%dM" % m) if m < 60 else ("%dH" % (m / 60)))
		mb.name = "crew_min_%d" % m
		mb.toggle_mode = true
		mb.set_pressed_no_signal(int(eb.get("crew_minutes", 60)) == m)
		mb.custom_minimum_size = Vector2(0, 30)
		mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mb.add_theme_font_size_override("font_size", 13)
		mb.pressed.connect(func():
			GameState.set_crew_minutes(m)
			Sfx.play("ui_click", -8.0))
		mins.add_child(mb)
	var away := 0
	for e in GameState.crew:
		away += 1 if GameState.crew_away(e) else 0
	_panel.note(("CATS: %d OUT, %d HOME" % [away, GameState.crew.size() - away]) if not GameState.crew.is_empty() else "NO CATS YET: HIRE THEM AT THE CAT COUNTER.", UITheme.TEXT_DIM)
	var co := GameState.crew_order()
	_panel.note(("THE CREW'S ORDER: %s FOR %s (THE FIRST ORDER FOR A CAT)." % [String(BuildAds.get_ad(String(co["ad"]))["product"]).to_upper(), GameState.order_for_name(int(co["for"]))]) if not co.is_empty()
		else "NO ORDER FOR A CAT YET: ORDER A BUILD FOR ONE IN THE SHOWROOM (OR SET FOR: ON AN ORDER ABOVE) TO GIVE IT A KIT OF ITS OWN.", UITheme.TEXT_DIM)


func _dial(dest: String, d: int) -> void:
	GameState.set_dial(dest, GameState.dial(dest) + d)
	Sfx.play("ui_click", -8.0)


func _fight(dest: String) -> void:
	if GameState.gauntlet_armed:
		GameState.arm_gauntlet(false)
	GameState.choose_destination(dest)
	Sfx.play("craft", -8.0)


func _park(dest: String) -> void:
	GameState.park(dest)
	Sfx.play("craft", -8.0)
	GameState.notify.emit("Truck parked at " + String(WorldDB.DESTINATIONS[dest]["name"]), UITheme.ACCENT)


func _buy_rare(ing: String) -> void:
	if GameState.buy_rare(ing):
		Sfx.play("buy", -6.0)
