class_name MapTab
extends Control
## The wasteland map: pick where to FIGHT (defense growth, roster, drops)
## and where to PARK the truck (which faction buys your cooked meat).
## Faction tastes, fads, fatigue and reputation live on the right.

const SCENE_SIZE := Vector2(618, 600)
const PANEL_X := 626.0
const PANEL_W := 372.0
const PIN_FONT := 14                 # v0.8.0: sixteen pins need smaller ones
const PIN_H := 30.0

var hub: Node                # set by the hub (v0.7.11: the 8-Ball's order links to the Showroom)
var _scene: Control
var _pins := {}               # dest -> Button
var _marks := {}              # dest -> Label (v0.9.89: what MY BUILD needs there, counted)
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
	Fit.fix(_scene)                      # v0.9.56: the map keeps its size; the panel beside it takes the room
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
		b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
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
		# v0.9.89 (Next Steps Survey B3): a mark with the count where MY BUILD needs something
		var mk := Label.new()
		mk.name = "Need_" + dest
		mk.add_theme_font_size_override("font_size", 15)
		mk.add_theme_color_override("font_color", UITheme.GOOD)
		mk.add_theme_constant_override("outline_size", 0)
		var msb := StyleBoxFlat.new()
		msb.bg_color = Color(0.03, 0.07, 0.06, 0.96)
		msb.border_color = UITheme.GOOD
		msb.set_border_width_all(1)
		msb.set_corner_radius_all(3)
		msb.content_margin_left = 5
		msb.content_margin_right = 5
		msb.content_margin_top = 0
		msb.content_margin_bottom = 0
		mk.add_theme_stylebox_override("normal", msb)
		mk.mouse_filter = Control.MOUSE_FILTER_IGNORE      # (it lies over the pin's corner: the pin's tooltip has the list)
		mk.visible = false
		_scene.add_child(mk)
		_marks[dest] = mk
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
	var legend := UITheme.label("CLICK A PLACE TO FIGHT OR PARK THERE. A GREEN NUMBER: WHAT MY BUILD STILL NEEDS FROM THERE.", UITheme.SIZE_SMALL, UITheme.TEXT)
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
	GameState.changed.connect(_on_gs_changed)
	GameState.kitchen_changed.connect(_on_soft_changed)    # v0.8.3: numbers only, now and then
	GameState.wallet_changed.connect(_on_soft_changed)
	_rebuild()


func _on_gs_changed() -> void:
	_panel.request_change(_rebuild)


func _on_soft_changed() -> void:
	_panel.request_soft(_rebuild, 10.0)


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
	GameState.memo_begin(true)               # v0.9.95: MY BUILD's plan is shared with the other tabs' and kept
	_mark_pins()
	_panel.clear()
	if _sel == "gauntlet":
		_gauntlet_panel()
	else:
		_dest_panel(_sel)
	GameState.memo_end()
	_restore.call_deferred(keep)


func _restore(v: int) -> void:
	_scroll.scroll_vertical = v


## v0.9.89 (Next Steps Survey B3): the count on every pin where something MY BUILD still lacks drops; the tooltip
## says what, and what for.
func _mark_pins() -> void:
	var by := GameState.my_build_places()
	var product := String(GameState.my_build().get("product", "MY BUILD"))
	for dest in _marks:
		var mk: Label = _marks[dest]
		var b: Button = _pins[dest]
		var e: Dictionary = by.get(dest, {})
		mk.visible = not e.is_empty()
		b.tooltip_text = String(WorldDB.DESTINATIONS[dest]["name"])
		if e.is_empty():
			continue
		mk.text = UITheme.compact(int(e["count"]))
		var lines := []
		for n in e["needs"]:
			lines.append("%d %s for %s" % [int(n["short"]), String(n["name"]), String(n["for"])])
		var tip := "MY BUILD (%s) needs from here:\n%s" % [product, "\n".join(PackedStringArray(lines))]
		mk.tooltip_text = tip
		b.tooltip_text += "\n" + tip
		mk.reset_size()
		mk.position = _mark_place(b, mk.size)


## Where a pin's mark goes: beside the pin, never on it or on another pin, the FIGHT flag or the truck. The first
## free corner, above before below and right before left; then beside it.
func _mark_place(b: Button, sz: Vector2) -> Vector2:
	var r := Rect2(b.position, b.size)
	var avoid := [Rect2(_flag.position, _flag.size), Rect2(_truck.position + Vector2(22, 8), _truck.size - Vector2(44, 12)), Rect2(_gauntlet_btn.position, _gauntlet_btn.size)]
	for d in _pins:
		avoid.append(Rect2((_pins[d] as Button).position, (_pins[d] as Button).size))
	var tries := [Vector2(r.end.x - sz.x, r.position.y - sz.y), Vector2(r.end.x - sz.x, r.end.y), Vector2(r.position.x, r.position.y - sz.y), Vector2(r.position.x, r.end.y),
		Vector2(r.end.x + 1.0, r.position.y + (r.size.y - sz.y) * 0.5), Vector2(r.position.x - sz.x - 1.0, r.position.y + (r.size.y - sz.y) * 0.5)]
	var bounds := Rect2(Vector2.ZERO, SCENE_SIZE - Vector2(0, 62))        # (the legend has the bottom strip)
	for t in tries:
		var m := Rect2(t, sz)
		if not bounds.encloses(m):
			continue
		if not avoid.any(func(a): return (a as Rect2).grow(-0.5).intersects(m)):
			return t
	return tries[0]


static func _fac_icon(fac: String) -> String:
	return "icon_neutral" if fac == "" else "icon_" + fac


func _dest_panel(dest: String) -> void:
	var d: Dictionary = WorldDB.DESTINATIONS[dest]
	var fac: String = d["faction"]
	var unlocked := GameState.dest_unlocked(dest)
	_panel.header(d["name"], UITheme.ACCENT, _fac_icon(fac), ("Neutral ground" if fac == "" else "%s turf" % WorldDB.FACTIONS[fac]["name"]))
	_panel.note(String(d["desc"]).to_upper(), UITheme.TEXT)
	var rv := WorldDB.rival_of(fac)                       # v0.9.28 (E2)
	if rv != "":
		_panel.stat("Rival", String(WorldDB.FACTIONS[rv]["name"]), Color(WorldDB.FACTIONS[rv]["color"]))
		_panel.note("KILLS HERE COST THE %s %d%% OF THE REPUTATION THEY EARN THE %s (NEVER A LEVEL). AT LEVEL 4, EITHER SELLS THE OTHER'S EXOTIC BLUEPRINTS AT X%d FAVOR." % [
			String(WorldDB.FACTIONS[rv]["name"]).to_upper(), int(round(Balance.RIVAL_REP_SHARE * 100.0)), String(WorldDB.FACTIONS[fac]["name"]).to_upper(), int(Balance.RIVAL_EXOTIC_MULT)], UITheme.TEXT_DIM)
	var th := String(d.get("theme", ""))                # v0.8.0
	if WorldDB.THEMES.has(th):
		_panel.stat("Theme", String(WorldDB.THEMES[th]["name"]), Color(WorldDB.THEMES[th]["color"]))
		# v0.9.28: the theme's rule in the run
		_panel.stat("Map rule", String(WorldDB.THEMES[th]["rule_name"]), Color(WorldDB.THEMES[th]["color"]))
		_panel.note(String(WorldDB.THEMES[th]["rule_desc"]).to_upper(), UITheme.TEXT_DIM)
	if not unlocked:
		_panel.note("LOCKED: " + GameState.unlock_text(dest).to_upper(), UITheme.BAD)
	# fight info
	_panel.sep()
	_panel.note("FIGHTING HERE", UITheme.HOT)
	_panel.stat("Health grows", "x%.2f / threat" % GameState.growth(dest, "health"), UITheme.HEALTH)
	_panel.stat("Armor grows", "x%.2f / threat" % GameState.growth(dest, "armor"), UITheme.ARMOR)
	_panel.stat("Shields grow", "x%.2f / threat" % GameState.growth(dest, "shield"), UITheme.SHIELD)
	for line in Balance.curve_notes(GameState.growth(dest, "health")):   # v0.6: the curve on top of the growth above
		_panel.note(line, UITheme.TEXT_DIM)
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
		_panel.stat("Home of the set", SetDB.SETS[sid]["name"], SetDB.set_color(sid))
	var bp := GameState.blueprint_for_dest(dest)
	if not bp.is_empty():
		_panel.stat("Still blueprint", "%s @ threat %d" % [FuelDB.FUELS[bp["fuel"]]["still"], int(bp["threat"])], FuelDB.color_of(bp["fuel"]))
	for xm in ExoticDB.materials_at(dest):               # v0.8.0: each exotic material drops at one place
		_panel.stat("Exotic material", "%s @ threat %d" % [ExoticDB.MATERIALS[xm]["name"], int(ExoticDB.DROP_FROM)], Color(ExoticDB.MATERIALS[xm]["color"]))
	_panel.stat("Your best here", "threat %d" % int(GameState.best_threat_at.get(dest, 0)))
	_materials_here(dest)                               # v0.9.88: what drops here for the Workbench, and what your builds need of it
	_hands_here(dest)                                   # v0.9.18 (C8): the 8-Ball's next pick and the cats' next trips
	if int(GameState.stats.get("best_threat", 0)) >= 15:
		_panel.note("PAST THREAT %d THE RUN TURNS INFESTED: EVERY LEVEL ADDS A MUTATOR AND ELITE CHEMICALS GO UP. FROM THREAT %d EVERY NAMED MATERIAL DROPS IN TWOS, FROM %d IN THREES." % [EndgameDB.INFESTED_FROM, int(RecipeDB.DEPTH[0][0]), int(RecipeDB.DEPTH[1][0])], UITheme.MUTAGEN)
	_start_dial(dest)                                   # (v0.9.11: the heat dial is gone)
	_mutator_row(dest)                                  # v0.9.25: a mutator a run, your pick
	var is_dest := GameState.destination == dest
	_panel.action("⚔ FIGHTING HERE" if is_dest else "⚔ FIGHT HERE", {}, _fight.bind(dest), unlocked and not is_dest, "icon_flame")
	if is_dest and GameState.gauntlet_armed:
		_panel.note("THE GAUNTLET IS ARMED: THE NEXT RUN IS THIS WEEK'S GAUNTLET, NOT A NORMAL RUN HERE.", UITheme.HOT)
	_automation_line()                      # v0.8.4: the Shoggoth and the 8-Ball live on the 8-BALL tab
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
## v0.9.88: the named materials that drop here, what the truck holds of each, and what the builds on the 8-Ball's
## list still need from this place.
func _materials_here(dest: String) -> void:
	var pid := RecipeDB.place_id(dest)
	var tid := RecipeDB.trophy_id(dest)
	_panel.stat("Elites drop", "%s (you hold %d)" % [RecipeDB.mat_name(pid), GameState.named_count(pid)], RecipeDB.color(pid))
	_panel.stat("The boss drops", "%s (you hold %d)" % [RecipeDB.mat_name(tid), GameState.named_count(tid)], RecipeDB.color(tid))
	var fav := []
	for t in WorldDB.DESTINATIONS[dest]["roster"]:
		if float(WorldDB.DESTINATIONS[dest]["roster"][t]) > 1.0:
			fav.append(RecipeDB.mat_name(RecipeDB.mutant_id(String(t))))
	_panel.stat("Mutants drop", "their own kind's material%s" % ("" if fav.is_empty() else " (most: %s)" % ", ".join(PackedStringArray(fav))))
	# v0.9.91 (D3): the faction here sells both for favor
	var fac := Market.faction_of_dest(dest)
	if fac != "":
		for id in [pid, tid]:
			var block := String(GameState.favor_named_block(id))
			var soft := block.begins_with("NEEDS")
			if block != "" and not soft:
				_panel.note("%s FOR FAVOR: %s." % [RecipeDB.mat_name(id).to_upper(), block], UITheme.TEXT_DIM)
				continue
			var b = _panel.action("BUY 1 %s FOR %d %s FAVOR (HAVE %d)" % [RecipeDB.mat_name(id).to_upper(), GameState.favor_named_price(id), String(WorldDB.FACTIONS[fac]["name"]).to_upper(), int(GameState.favor.get(fac, 0.0))],
				{}, _buy_named.bind(id), block == "", "icon_ingredient")
			if b:
				b.name = "BuyNamed_%s" % ("place" if id == pid else "trophy")
	var needs: Array = GameState.needs_by_place().get(dest, [])
	var shown := 0
	for n in needs:
		if shown >= 6:
			_panel.note("AND %d MORE." % (needs.size() - shown), UITheme.TEXT_DIM)
			break
		var nl := _panel.note("NEEDED: %d %s FOR %s (%s)" % [int(n["short"]), String(n["name"]).to_upper(), String(n["build"]).to_upper(), String(n["for"]).to_upper()], UITheme.GOOD)
		if nl:
			nl.name = "Need_%d" % shown
		shown += 1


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
	_panel.stat("Wants (spicy/sweet/savory)", "%d / %d / %d" % [int(ideal[0]), int(ideal[1]), int(ideal[2])], col)
	# v0.9.26: the market a player can read: three bands, and what the sauces you have would fetch
	_panel.note("A SAUCE WITHIN %.1f OF THAT IS RIGHT (x%.1f), WITHIN %.1f NEAR (x%.1f), ELSE WRONG (x%.1f). NO FADS, NO FATIGUE." % [Balance.FIT_RIGHT_DIST, Balance.FIT_RIGHT, Balance.FIT_NEAR_DIST, Balance.FIT_NEAR, Balance.FIT_WRONG])
	var have := []
	for s in GameState.sauces:
		have.append("%s %s" % [Market.taste_text(s["taste"]), Market.band(s["taste"], fac, now)])
	if not have.is_empty():
		_panel.stat("Your sauces here", ", ".join(PackedStringArray(have.slice(0, 4))) + (" …" if have.size() > 4 else ""), UITheme.TEXT_DIM)
	_panel.stat("Favorite cut", WorldDB.CUTS[fd["cut"]]["name"] + " x%.2f" % Balance.FAVORED_CUT_MULT)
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


## v0.7.7: START THREAT: skip the opening waves, up to your best here minus 7.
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
	var gt := GameState.threat_goal_target(dest)         # v0.9.18 (B8): a best-threat goal's target, on the dial
	if gt > 0:
		var gl := UITheme.label("▲ GOAL %d" % gt, UITheme.SIZE_SMALL, UITheme.HOT)
		gl.name = "StartGoal"
		gl.tooltip_text = "The 8-Ball's best-threat goal is pushing here, to threat %d: its runs start at the dial's top and the truck is set for the push." % gt
		gl.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(gl)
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
		_panel.note("RUNS HERE START AT THREAT %d: THE OPENING WAVES ARE SKIPPED, AND THE FIRST %d S ARE A WARM-UP WAVE WORTH DOUBLE MEAT. THE SMOKER STILL NEEDS %d S OF SURVIVAL." % [v, int(Balance.THREAT_INTERVAL), int(Balance.COOK_TIME)], UITheme.ACCENT)
	else:
		_panel.note("SKIP THE OPENING WAVES: RUNS CAN START AT UP TO THREAT %d HERE (YOUR BEST HERE MINUS %d); A DIAL START OPENS WITH A WARM-UP WAVE WORTH DOUBLE MEAT." % [top, int(Balance.START_THREAT_GAP)])


## v0.9.18: what the hands will do here next (the AUTOMATION tab says it too; the Map didn't).
func _hands_here(dest: String) -> void:
	var G := GameState
	if G.eightball.is_empty():
		return
	var lines := []
	if G.eightball_on() and G.eightball_dest_cached() == dest:
		lines.append("THE 8-BALL'S NEXT RUN")
	for e in G.crew:
		var t: Dictionary = e.get("trip", {})
		if not t.is_empty() and String(t.get("dest", "")) == dest:
			lines.append("%s IS HERE NOW" % String(e["name"]).to_upper())
		elif bool(G.eightball.get("crew_farm", false)) and t.is_empty() and String(G.crew_plan(int(e["id"])).get("dest", "")) == dest:
			lines.append("%s'S NEXT TRIP" % String(e["name"]).to_upper())
	if not lines.is_empty():
		var hl := _panel.note("THE HANDS: " + ", ".join(PackedStringArray(lines)) + ".", UITheme.ACCENT)
		hl.name = "HandsHere"


func _start(dest: String, step: int) -> void:
	GameState.set_start_dial(dest, GameState.start_threat(dest) + step)
	Sfx.play("ui_click", -8.0)


## v0.9.25 (the fight, B6): from best threat MUTATOR_PICK_FROM at a place the Map offers one optional
## mutator a run for +MUTATOR_PICK_BONUS drops and meat; the Infested rule past 21 stays the forced one.
func _mutator_row(dest: String) -> void:
	var G := GameState
	if not G.mutator_offered(dest):
		_panel.note("FROM BEST THREAT %d HERE THE MAP OFFERS A MUTATOR A RUN: ONE TWIST OF YOUR CHOICE FOR +%d%% DROPS AND MEAT." % [int(Balance.MUTATOR_PICK_FROM), int(round(Balance.MUTATOR_PICK_BONUS * 100.0))])
		return
	var cur := G.run_mutator
	var head := UITheme.label("MUTATOR THIS RUN · +%d%% DROPS AND MEAT" % int(round(Balance.MUTATOR_PICK_BONUS * 100.0)), UITheme.SIZE_SMALL, UITheme.MUTAGEN if cur != "" else UITheme.TEXT_DIM)
	head.name = "MutatorHead"
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART      # v0.9.89: on one line it was 416 wide: it pushed the whole panel past the tab's edge
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.add_child(head)
	var flow := HFlowContainer.new()
	flow.name = "MutatorRow"
	_panel.add_child(flow)
	var ids := [""] + EndgameDB.MUTATORS.keys()
	for id in ids:
		var m: Dictionary = EndgameDB.MUTATORS.get(id, {})
		var b := _panel.list_button("NONE" if id == "" else String(m["name"]).to_upper(), "", UITheme.MUTAGEN if id != "" else UITheme.TEXT_DIM, _pick_mutator.bind(id), id == cur, flow)
		b.name = "Mut_" + (id if id != "" else "none")
		b.custom_minimum_size = Vector2(0, 30)
		b.tooltip_text = "A plain run." if id == "" else "%s Taking it pays +%d%% drops and meat this run (every run until you change it)." % [String(m["desc"]), int(round(Balance.MUTATOR_PICK_BONUS * 100.0))]
	if cur != "":
		_panel.note("RUNS HERE TAKE %s: %s" % [String(EndgameDB.MUTATORS[cur]["name"]).to_upper(), String(EndgameDB.MUTATORS[cur]["desc"]).to_upper()], UITheme.MUTAGEN)


func _pick_mutator(id: String) -> void:
	GameState.set_run_mutator(id)
	Sfx.play("ui_click", -8.0)


## v0.8.4: one line for the 8-Ball (and the Shoggoth): what it does next, and a link to the
## AUTOMATION tab, where every setting lives.
func _automation_line() -> void:
	var G := GameState
	var row := HBoxContainer.new()
	row.name = "AutomationLine"
	row.add_theme_constant_override("separation", 4)
	_panel.add_child(row)
	row.add_child(UITheme.icon_rect("icon_shoggoth", 26))
	var txt := ""
	var col := UITheme.TEXT_DIM
	if G.eightball.is_empty():
		txt = "MAGIC 8-BALL: NOT HIRED"
	elif G.eightball_on():
		var en := G.eightball_next_cached()
		var g: Dictionary = en["goal"]
		txt = "MAGIC 8-BALL ON [B]: NEXT %s%s" % [String(WorldDB.DESTINATIONS.get(en["dest"], {}).get("name", "?")).to_upper(),
			(" FOR " + G.goal_label(g).to_upper()) if not g.is_empty() else ""]
		col = UITheme.ACCENT
	else:
		txt = "MAGIC 8-BALL OFF [B]"
	if G.remote_on:
		txt += "  ·  THE SHOGGOTH DRIVES YOUR RUNS"
	var l := UITheme.label(txt, 15, col)
	l.name = "AutomationText"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var hired := not G.eightball.is_empty()
	var b := UITheme.button("8-BALL" if hired else "HIRE THE MAGIC 8-BALL")   # v0.9.20: the hire is here; 8-BALL opens with it
	b.name = "GoAutomation" if hired else "HireEightBallMap"
	b.custom_minimum_size = Vector2(0, 34)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 14)
	b.tooltip_text = "The 8-Ball's and the crew's goals, the Shoggoth, crafting, the chef and the Overseer: every automation setting." if hired \
		else "The Magic 8-Ball runs the pig for you: one Shoggoth run after another, working a list of goals. Free. Hiring it opens the 8-BALL tab."
	b.pressed.connect(func():
		Sfx.play("ui_click", -10.0)
		if not hired:
			G.hire_eightball()
		if hub:
			hub.show_tab(hub.TAB_AUTOMATION))
	row.add_child(b)


func _fight(dest: String) -> void:
	if GameState.gauntlet_armed:
		GameState.arm_gauntlet(false)
	GameState.choose_destination(dest)
	Sfx.play("craft", -8.0)


func _park(dest: String) -> void:
	GameState.park(dest)
	Sfx.play("craft", -8.0)
	GameState.notify.emit("Truck parked at " + String(WorldDB.DESTINATIONS[dest]["name"]), UITheme.ACCENT)


func _buy_named(id: String) -> void:
	if GameState.buy_named(id, 1) > 0:
		Sfx.play("buy", -6.0)


func _buy_rare(ing: String) -> void:
	if GameState.buy_rare(ing):
		Sfx.play("buy", -6.0)
