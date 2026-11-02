class_name MapTab
extends Control
## The wasteland map: pick where to FIGHT (defense growth, roster, drops)
## and where to PARK the food truck (which faction buys your cooked meat).
## Faction tastes, fads, fatigue and reputation live on the right.

const SCENE_SIZE := Vector2(618, 600)
const PANEL_X := 626.0
const PANEL_W := 372.0

var _scene: Control
var _pins := {}               # dest -> Button
var _truck: TextureRect
var _flag: Label
var _sel: String = ""
var _scroll: ScrollContainer
var _panel: PanelKit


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
		var b := UITheme.button(String(d["name"]).to_upper())
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size", UITheme.SIZE_SMALL)
		b.custom_minimum_size = Vector2(0, 40)
		b.pressed.connect(_select.bind(dest))
		b.icon = Art.frame_texture("icon_lock")
		b.expand_icon = true
		_scene.add_child(b)
		b.reset_size()
		b.size.x += 34
		var pos: Vector2 = d["map_pos"]
		b.position = Vector2(clampf(pos.x - b.size.x * 0.5, 6, SCENE_SIZE.x - b.size.x - 6), clampf(pos.y - 20, 6, SCENE_SIZE.y - 46))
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

	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(PANEL_X, 0)
	_scroll.size = Vector2(PANEL_W, SCENE_SIZE.y)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_panel = PanelKit.new()
	_scroll.add_child(_panel)
	GameState.changed.connect(func(): _panel.request_rebuild(_rebuild))
	_rebuild()


func _select(dest: String) -> void:
	_sel = dest
	Sfx.play("ui_click", -10.0)
	_scroll.scroll_vertical = 0
	_rebuild()


func _rebuild() -> void:
	var keep := _scroll.scroll_vertical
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
	if not unlocked:
		_panel.note("LOCKED: " + GameState.unlock_text(dest).to_upper(), UITheme.BAD)
	# fight info
	_panel.sep()
	_panel.note("FIGHTING HERE", UITheme.HOT)
	var dl := GameState.dial(dest)
	_panel.stat("Health grows", "x%.2f / threat" % GameState.growth(dest, "health"), UITheme.HEALTH)
	_panel.stat("Armor grows", "x%.2f / threat" % GameState.growth(dest, "armor"), UITheme.ARMOR)
	_panel.stat("Shields grow", "x%.2f / threat" % GameState.growth(dest, "shield"), UITheme.SHIELD)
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
	_panel.stat("Your best here", "threat %d" % int(GameState.best_threat_at.get(dest, 0)))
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
	var is_dest := GameState.destination == dest
	_panel.action("⚔ FIGHTING HERE" if is_dest else "⚔ FIGHT HERE", {}, _fight.bind(dest), unlocked and not is_dest, "icon_flame")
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
	_panel.note("GOOD-FIT SAUCES EARN REPUTATION WHEN THE TRUCK SELLS HERE.")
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


func _dial(dest: String, d: int) -> void:
	GameState.set_dial(dest, GameState.dial(dest) + d)
	Sfx.play("ui_click", -8.0)


func _fight(dest: String) -> void:
	GameState.choose_destination(dest)
	Sfx.play("craft", -8.0)


func _park(dest: String) -> void:
	GameState.park(dest)
	Sfx.play("craft", -8.0)
	GameState.notify.emit("Truck parked at " + String(WorldDB.DESTINATIONS[dest]["name"]), UITheme.ACCENT)


func _buy_rare(ing: String) -> void:
	if GameState.buy_rare(ing):
		Sfx.play("buy", -6.0)
