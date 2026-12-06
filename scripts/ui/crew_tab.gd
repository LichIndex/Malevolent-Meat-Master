class_name CrewTab
extends Control
## v0.12.0: 6-Cat Live Off-Screen Shoggoth Simulation & Build Testing Tab.
## Three full-width subviews across the widened 1,240 px Smokehouse layout:
##   1. ROSTER & LIVE RUNS  — 6 cat bays with live Threat, HP/Armor, Boss, DPS, RUN ONCE / LOOP / RECALL
##   2. CAT KIT & RULES     — Shared 7-slot equipment, fuels, armor, map/start/truck rules & full run telemetry
##   3. BUILD COMPARE       — Side-by-side telemetry table comparing Your Last Run + all 6 Crew Cat builds

const _CrewSim := preload("res://scripts/run/crew_sim.gd")
const VIEWS := ["roster", "kit", "compare"]
const VIEW_TITLES := {
	"roster": "ROSTER & LIVE RUNS",
	"kit": "CAT KIT & RULES",
	"compare": "BUILD COMPARE",
}

var view := "roster"
var sel_id := 0
var pick_slot := ""             # "" = show run rules & telemetry; else slot id for part picker
var _top_bar: HBoxContainer
var _view_btns := {}
var _body: Control
var _rebuilder: PanelKit
var _live_rows: Array = []      # [{id, kind, ...}] updated smoothly in _process / _tick
var _live_acc := 0.0
var _sig := ""


func _ready() -> void:
	_top_bar = HBoxContainer.new()
	_top_bar.name = "CrewTopBar"
	_top_bar.position = Vector2(0, 0)
	_top_bar.size = Vector2(1000, 38)
	_top_bar.add_theme_constant_override("separation", 6)
	add_child(_top_bar)
	for v in VIEWS:
		var b := UITheme.button(VIEW_TITLES[v])
		b.name = "View_" + v
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(190, 36)
		b.add_theme_font_size_override("font_size", 15)
		b.pressed.connect(func():
			Sfx.play("ui_click", -10.0)
			show_view(v))
		_top_bar.add_child(b)
		_view_btns[v] = b
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_bar.add_child(spacer)

	var run_all := UITheme.button("RUN ALL IDLE", "icon_flame")
	run_all.name = "RunAllIdle"
	run_all.custom_minimum_size = Vector2(140, 36)
	run_all.add_theme_font_size_override("font_size", 14)
	run_all.tooltip_text = "Launch one live off-screen Shoggoth run for every idle Crew cat."
	run_all.pressed.connect(_run_all_idle)
	_top_bar.add_child(run_all)

	var loop_all := UITheme.button("LOOP ALL")
	loop_all.name = "LoopAll"
	loop_all.custom_minimum_size = Vector2(110, 36)
	loop_all.add_theme_font_size_override("font_size", 14)
	loop_all.tooltip_text = "Enable continuous off-screen Shoggoth auto-looping on every Crew cat."
	loop_all.pressed.connect(_loop_all)
	_top_bar.add_child(loop_all)

	var stop_all := UITheme.button("RECALL ALL")
	stop_all.name = "RecallAll"
	stop_all.custom_minimum_size = Vector2(120, 36)
	stop_all.add_theme_font_size_override("font_size", 14)
	stop_all.tooltip_text = "Pause auto-loop and recall every running cat with its haul so far."
	stop_all.pressed.connect(_recall_all)
	_top_bar.add_child(stop_all)

	_body = Control.new()
	_body.name = "CrewBody"
	_body.position = Vector2(0, 44)
	_body.size = Vector2(1000, 556)
	add_child(_body)

	_rebuilder = PanelKit.new()
	_rebuilder.visible = false
	add_child(_rebuilder)
	_rebuilder.watch = self

	GameState.changed.connect(_on_changed)
	GameState.ticked.connect(_refresh_live)
	visibility_changed.connect(func():
		if is_visible_in_tree():
			_seen_all()
			rebuild())
	rebuild()


func show_view(v: String) -> void:
	if VIEWS.has(v):
		view = v
		pick_slot = ""
		rebuild()


func select(id: int) -> void:
	if id != sel_id:
		sel_id = id
		pick_slot = ""
	rebuild()


func _seen_all() -> void:
	if not is_visible_in_tree():
		return
	for e in GameState.crew:
		GameState.crew_mark_seen(int(e["id"]))


func _signature() -> String:
	var live_ids := []
	for e in GameState.crew:
		var cid := int(e["id"])
		live_ids.append([cid, GameState.crew_running(cid), bool(e.get("loop", false)), int(e.get("trips", 0)),
			e.get("equipped", {}), e.get("tanks", []), e.get("armor", ""), e.get("dest", ""), e.get("start_mode", ""), e.get("truck_mode", ""), e.get("truck_at", 0)])
	return JSON.stringify([view, sel_id, pick_slot, live_ids, GameState.stash.size(), GameState.next_uid, GameState.built_fuels(), int(GameState.upgrades.get("crew", 0))])


func _on_changed() -> void:
	if _signature() != _sig:
		_rebuilder.request_change(rebuild)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_live_acc += delta
	if _live_acc >= 0.25:
		_live_acc = 0.0
		_refresh_live()


func rebuild() -> void:
	if _body == null:
		return
	_sig = _signature()
	_live_rows.clear()
	if GameState.find_crew(sel_id).is_empty():
		sel_id = int(GameState.crew[0]["id"]) if not GameState.crew.is_empty() else 0
		pick_slot = ""
	for v in _view_btns:
		(_view_btns[v] as Button).set_pressed_no_signal(v == view)
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()
	match view:
		"roster":
			_build_roster()
		"kit":
			_build_kit_view()
		"compare":
			_build_compare_view()
	_seen_all()
	_refresh_live()


# ======================================================================= 1. ROSTER & LIVE RUNS
func _build_roster() -> void:
	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.add_child(sc)
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 8)
	sc.add_child(root)

	var note := UITheme.label(
		"UP TO %d CATS RUN FULL OFF-SCREEN SHOGGOTH SIMULATIONS USING YOUR STASH GEAR (SHARED FREELY — NO ITEM LOCKS!). TEST DIFFERENT BUILDS SIDE BY SIDE AND BANK REAL HAULS." % Balance.CREW_MAX,
		14, UITheme.TEXT_DIM)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(note)

	var grid := GridContainer.new()
	grid.name = "RosterGrid"
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	root.add_child(grid)

	for i in Balance.CREW_MAX:
		if i < GameState.crew.size():
			grid.add_child(_roster_card(GameState.crew[i]))
		else:
			grid.add_child(_empty_bay_card(i))


func _panel_frame() -> PanelContainer:
	var f := PanelContainer.new()
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.078, 0.106, 0.125, 0.86)
	sb.border_color = Color(0.294, 0.365, 0.404)
	sb.set_border_width_all(2)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	f.add_theme_stylebox_override("panel", sb)
	return f


func _roster_card(e: Dictionary) -> Control:
	var cid := int(e["id"])
	var f := _panel_frame()
	f.name = "card_%d" % cid
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	f.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	v.add_child(top)

	var pic := TextureRect.new()
	pic.texture = Art.frame_texture(WorldDB.CATS[e["coat"]]["art"], 0)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pic.custom_minimum_size = Vector2(56, 56)
	top.add_child(pic)

	var head := VBoxContainer.new()
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_theme_constant_override("separation", 1)
	top.add_child(head)

	var trd: Dictionary = WorldDB.CREW_TRAITS.get(String(e.get("trait", "")), {})
	var nm_lbl := UITheme.label("%s  ·  %s (%s)" % [String(e["name"]).to_upper(), String(WorldDB.CATS[e["coat"]]["name"]).to_upper(), String(trd.get("name", "CAT")).to_upper()], 17, UITheme.ACCENT)
	head.add_child(nm_lbl)

	var lo := GameState.crew_loadout(e)
	var kit_lbl := UITheme.label("BUILD: %s  ·  SHEET %s DPS" % [GameState.crew_kit_name(e).to_upper(), UITheme.compact(int(lo.get("peak_dps", 0)))], 14, UITheme.TEXT)
	head.add_child(kit_lbl)

	var perk_lbl := UITheme.label("PERKS: %s · %s" % [String(WorldDB.CREW_PERKS[e["coat"]]["short"]).to_upper(), String(trd.get("text", "")).to_upper()], 13, UITheme.TEXT_DIM)
	perk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_child(perk_lbl)

	var st_lbl := UITheme.label("", 15, UITheme.GOOD)
	st_lbl.name = "LiveLine"
	v.add_child(st_lbl)

	var bars := HBoxContainer.new()
	bars.add_theme_constant_override("separation", 8)
	v.add_child(bars)
	var hp_bar := PixelBar.new()
	hp_bar.custom_minimum_size = Vector2(0, 10)
	hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hp_bar.fill_color = UITheme.GOOD
	bars.add_child(hp_bar)
	var heat_bar := PixelBar.new()
	heat_bar.custom_minimum_size = Vector2(0, 10)
	heat_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heat_bar.fill_color = UITheme.HOT
	bars.add_child(heat_bar)

	var sub_lbl := UITheme.label("", 13, UITheme.TEXT_DIM)
	sub_lbl.name = "SubLine"
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(sub_lbl)

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 6)
	v.add_child(btns)

	var running := GameState.crew_running(cid)
	var run_b := UITheme.button("RECALL" if running else "RUN ONCE", "icon_flame")
	run_b.name = "RunBtn_%d" % cid
	run_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	run_b.custom_minimum_size = Vector2(0, 34)
	run_b.add_theme_font_size_override("font_size", 13)
	run_b.clip_text = true
	run_b.pressed.connect(func():
		Sfx.play("ui_click", -8.0)
		if GameState.crew_running(cid):
			GameState.crew_stop_run(cid, true)
		else:
			GameState.crew_start_run(cid))
	btns.add_child(run_b)

	var looping := bool(e.get("loop", false))
	var loop_b := UITheme.button("LOOP: ON" if looping else "LOOP: OFF")
	loop_b.name = "LoopBtn_%d" % cid
	loop_b.toggle_mode = true
	loop_b.set_pressed_no_signal(looping)
	loop_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	loop_b.custom_minimum_size = Vector2(0, 34)
	loop_b.add_theme_font_size_override("font_size", 13)
	loop_b.clip_text = true
	if looping:
		loop_b.add_theme_color_override("font_color", UITheme.GOOD)
	loop_b.pressed.connect(func():
		Sfx.play("ui_click", -8.0)
		GameState.crew_set_loop(cid, not bool(e.get("loop", false))))
	btns.add_child(loop_b)

	var eb_cat := GameState.crew_eightball_on(cid)
	var eb_b := UITheme.button("8-BALL: ON" if eb_cat else "8-BALL: OFF")
	eb_b.name = "EbBtn_%d" % cid
	eb_b.toggle_mode = true
	eb_b.set_pressed_no_signal(eb_cat)
	eb_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eb_b.custom_minimum_size = Vector2(0, 34)
	eb_b.add_theme_font_size_override("font_size", 13)
	eb_b.clip_text = true
	eb_b.tooltip_text = "Have the Magic 8-Ball farm, craft, upgrade and auto-equip %s's Showroom or worn kit." % String(e["name"])
	if eb_cat:
		eb_b.add_theme_color_override("font_color", UITheme.ACCENT)
	eb_b.pressed.connect(func():
		Sfx.play("ui_click", -8.0)
		GameState.set_crew_eightball(cid, not GameState.crew_eightball_on(cid)))
	btns.add_child(eb_b)

	var kit_b := UITheme.button("KIT & RULES")
	kit_b.name = "EditKit_%d" % cid
	kit_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kit_b.custom_minimum_size = Vector2(0, 34)
	kit_b.add_theme_font_size_override("font_size", 13)
	kit_b.clip_text = true
	kit_b.pressed.connect(func():
		Sfx.play("ui_click", -8.0)
		sel_id = cid
		show_view("kit"))
	btns.add_child(kit_b)

	_live_rows.append({"id": cid, "st": st_lbl, "sub": sub_lbl, "hp": hp_bar, "heat": heat_bar, "bars": bars})
	return f


func _empty_bay_card(i: int) -> Control:
	var f := _panel_frame()
	f.name = "open_%d" % i
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	f.add_child(v)
	var cost: int = int(Balance.CREW_HIRE_COSTS[clampi(i, 0, Balance.CREW_HIRE_COSTS.size() - 1)])
	v.add_child(UITheme.label("CREW BAY %d  ·  OPEN" % (i + 1), 16, UITheme.TEXT_DIM))
	var msg := ("NEXT HIRE ON CATS TAB: %s" % UITheme.money(cost)) if i == GameState.crew.size() else ("UNLOCKS AT %s" % UITheme.money(cost))
	v.add_child(UITheme.label(msg, 14, UITheme.CASH if i == GameState.crew.size() else UITheme.TEXT_DIM))
	return f


# ======================================================================= 2. CAT KIT & RULES
func _build_kit_view() -> void:
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.add_theme_constant_override("separation", 8)
	_body.add_child(h)

	# Left rail: cat selector + Crew Training
	var lsc := ScrollContainer.new()
	lsc.custom_minimum_size = Vector2(210, 0)
	lsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	h.add_child(lsc)
	var left := PanelKit.new()
	left.name = "CatSelectCol"
	lsc.add_child(left)
	left.header("Crew Roster", UITheme.ACCENT, "icon_cat", "%d / %d" % [GameState.crew.size(), Balance.CREW_MAX])
	for e in GameState.crew:
		var cid := int(e["id"])
		var b := left.list_button("%s (%s)" % [String(e["name"]).to_upper(), "LIVE" if GameState.crew_running(cid) else "IDLE"],
			WorldDB.CATS[e["coat"]]["art"], UITheme.ACCENT if cid == sel_id else UITheme.TEXT, select.bind(cid), cid == sel_id)
		b.name = "PickCat_%d" % cid
	left.sep()
	left.upgrade_row("crew")

	var e := GameState.find_crew(sel_id)
	if e.is_empty():
		var empty_k := PanelKit.new()
		empty_k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(empty_k)
		empty_k.note("NO CREW CATS HIRED YET. VISIT THE CATS TAB TO HIRE UP TO %d CATS!" % Balance.CREW_MAX, UITheme.ACCENT)
		return

	# Middle column: Shared 7-slot equipment, fuels, armor & quick-copy
	var msc := ScrollContainer.new()
	msc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	msc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	msc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	h.add_child(msc)
	var mid := PanelKit.new()
	mid.name = "CatKitCol"
	msc.add_child(mid)
	_fill_cat_kit(mid, e)

	# Right column: Part Picker OR Run Rules & Telemetry
	var rsc := ScrollContainer.new()
	rsc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	h.add_child(rsc)
	var right := PanelKit.new()
	right.name = "CatDetailCol"
	rsc.add_child(right)
	if pick_slot != "":
		_fill_slot_picker(right, e, pick_slot)
	else:
		_fill_rules_and_telemetry(right, e)


func _fill_cat_kit(kit: PanelKit, e: Dictionary) -> void:
	var G := GameState
	var cid := int(e["id"])
	var lo := G.crew_loadout(e)
	kit.header("%s's Build" % e["name"], UITheme.ACCENT, WorldDB.CATS[e["coat"]]["art"],
		"1:1 player combat stats · %s sheet DPS" % UITheme.compact(int(lo.get("peak_dps", 0))))

	# v0.12.1: 1-click 8-Ball farming & improvement for this cat's Showroom or worn kit
	var co := G.crew_order_for(cid)
	var eb_active := G.crew_eightball_on(cid)
	var eb_row := HBoxContainer.new()
	eb_row.name = "CatEightBallRow"
	eb_row.add_theme_constant_override("separation", 4)
	kit.add_child(eb_row)
	var eb_btn := UITheme.button("8-BALL FARM: ON" if eb_active else "8-BALL FARM & IMPROVE: OFF", "icon_shoggoth")
	eb_btn.name = "CatEightBallToggle"
	eb_btn.toggle_mode = true
	eb_btn.set_pressed_no_signal(eb_active)
	eb_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eb_btn.custom_minimum_size = Vector2(0, 34)
	eb_btn.add_theme_font_size_override("font_size", 13)
	eb_btn.clip_text = true
	if eb_active:
		eb_btn.add_theme_color_override("font_color", UITheme.GOOD)
	eb_btn.tooltip_text = "On: adds %s's Showroom build (or snapshots its worn kit) to the Magic 8-Ball so it farms materials, crafts pieces, raises tiers/quality/rolls/temper, and auto-equips upgrades onto %s. Manually tweaking a slot adapts the target automatically." % [String(e["name"]), String(e["name"])]
	eb_btn.pressed.connect(func():
		Sfx.play("ui_click", -8.0)
		G.set_crew_eightball(cid, not G.crew_eightball_on(cid)))
	eb_row.add_child(eb_btn)
	if not co.is_empty():
		var keep_on := bool(co.get("keep", false))
		var keep_btn := UITheme.button("MAX OUT BUILD" if keep_on else "STOP WHEN BUILT")
		keep_btn.name = "CatEightBallKeep"
		keep_btn.toggle_mode = true
		keep_btn.set_pressed_no_signal(keep_on)
		keep_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		keep_btn.custom_minimum_size = Vector2(0, 34)
		keep_btn.add_theme_font_size_override("font_size", 13)
		keep_btn.clip_text = true
		keep_btn.tooltip_text = "MAX OUT BUILD: also raise +, Malevolent quality, affixes, rolls and max Temper, then yield runs once 100% maxed. STOP WHEN BUILT: finish once all top-tier pieces, fuels and behaviors are on."
		keep_btn.pressed.connect(func():
			Sfx.play("ui_click", -8.0)
			G.set_order_keep(String(co["ad"]), not bool(co.get("keep", false)), cid))
		eb_row.add_child(keep_btn)
	var cad := G.crew_target_ad(cid)
	if eb_active and not co.is_empty():
		var cst := G.cat_build_status(cid)
		var st_line := "TARGET: %s  ·  %s" % [String(cad.get("product", co.get("ad", ""))).to_upper(),
			("100% MAXED (YIELDING RUNS)" if bool(cst.get("done", false)) else G.goal_status(co, "eb").to_upper())]
		if not G.eightball_on():
			st_line += "  [8-BALL OFF — PRESS B TO FLY]"
		var slbl := kit.note(st_line, UITheme.GOOD if bool(cst.get("done", false)) else UITheme.ACCENT)
		slbl.name = "CatEightBallStatus"
	else:
		var tname := String(cad.get("product", "")).to_upper() if not cad.is_empty() else "WORN KIT"
		var slbl2 := kit.note("8-BALL FARM OFF (TRACKS %s WHEN ENABLED — PRESS [B] TO FLY THE 8-BALL)." % tname, UITheme.TEXT_DIM)
		slbl2.name = "CatEightBallStatus"

	var qrow := HBoxContainer.new()
	qrow.add_theme_constant_override("separation", 4)
	kit.add_child(qrow)
	var cp := UITheme.button("COPY MY WORN KIT")
	cp.name = "CopyPlayerKit"
	cp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cp.custom_minimum_size = Vector2(0, 32)
	cp.add_theme_font_size_override("font_size", 13)
	cp.pressed.connect(func():
		G.crew_copy_player(cid)
		Sfx.play("ui_click", -8.0))
	qrow.add_child(cp)

	var fb := UITheme.button("FILL BEST")
	fb.name = "FillBestKit"
	fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fb.custom_minimum_size = Vector2(0, 32)
	fb.add_theme_font_size_override("font_size", 13)
	fb.pressed.connect(func():
		G.crew_fill(cid)
		Sfx.play("ui_click", -8.0))
	qrow.add_child(fb)

	if not G.loadouts.is_empty():
		var lob := OptionButton.new()
		lob.name = "LoadSavedLoadout"
		lob.focus_mode = Control.FOCUS_NONE
		lob.custom_minimum_size = Vector2(0, 32)
		lob.add_theme_font_size_override("font_size", 14)
		lob.add_item("LOAD SAVED LOADOUT...")
		for i in G.loadouts.size():
			lob.add_item(String(G.loadouts[i].get("name", "Loadout %d" % (i + 1))).to_upper())
		lob.select(0)
		lob.item_selected.connect(func(idx):
			if idx > 0:
				G.crew_apply_loadout(cid, idx - 1)
				Sfx.play("ui_click", -8.0))
		kit.add_child(lob)

	var ads := G.custom_ads + BuildAds.ADS
	if not ads.is_empty():
		var aob := OptionButton.new()
		aob.name = "EquipBuildOrder"
		aob.focus_mode = Control.FOCUS_NONE
		aob.custom_minimum_size = Vector2(0, 32)
		aob.add_theme_font_size_override("font_size", 14)
		aob.add_item("EQUIP SHOWROOM / CUSTOM BUILD...")
		var ad_ids := [""]
		for ad in ads:
			aob.add_item(String(ad.get("product", ad.get("id", ""))).to_upper())
			ad_ids.append(String(ad["id"]))
		aob.select(0)
		aob.item_selected.connect(func(idx):
			if idx > 0:
				G.crew_equip_ad(cid, ad_ids[idx])
				Sfx.play("ui_click", -8.0))
		kit.add_child(aob)

	kit.sep()
	kit.note("7 EQUIPMENT SLOTS (CLICK A SLOT TO PICK ANY STASH ITEM — SHARED WITH YOU & OTHER CATS):", UITheme.ACCENT)
	var eq: Dictionary = e.get("equipped", {})
	for slot in ItemDB.SLOTS:
		var it := G.find_item(int(eq.get(slot, 0)))
		var txt := "%s: %s" % [String(ItemDB.SLOT_NAMES[slot]).to_upper(), G.item_name(it).to_upper() if not it.is_empty() else "(EMPTY — USING BASELINE)"]
		var col := ItemDB.tier_color(G.item_tier(it)) if not it.is_empty() else UITheme.TEXT_DIM
		var sb := kit.list_button(txt, ItemDB.SLOT_ICONS[slot], col, func():
			pick_slot = "" if pick_slot == slot else slot
			rebuild(), pick_slot == slot)
		sb.name = "CatSlot_" + slot

	kit.sep()
	var mounts := G.crew_mounts(e)
	kit.note("FUEL TANKS (%d MOUNT%s):" % [mounts, "" if mounts == 1 else "S"], UITheme.ACCENT)
	var built := G.built_fuels()
	var tk: Array = e.get("tanks", [])
	for m in mounts:
		var cur_f := String((tk[m] as Dictionary).get("fuel", "")) if m < tk.size() and tk[m] is Dictionary else ("fuel_lard" if m == 0 else "")
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		kit.add_child(row)
		var ml := UITheme.label("TANK %d" % (m + 1), 14, UITheme.TEXT_DIM)
		ml.custom_minimum_size = Vector2(68, 0)
		row.add_child(ml)
		var fob := OptionButton.new()
		fob.name = "CatFuel_%d" % m
		fob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fob.focus_mode = Control.FOCUS_NONE
		var fids := []
		if m > 0:
			fob.add_item("(EMPTY)")
			fids.append("")
		for fid in built:
			fob.add_item(String(FuelDB.FUELS[fid]["name"]).to_upper())
			fids.append(fid)
		fob.select(maxi(0, fids.find(cur_f)))
		fob.item_selected.connect(func(idx):
			G.crew_set_fuel(cid, m, String(fids[idx])))
		row.add_child(fob)

	kit.note("ARMOR:", UITheme.ACCENT)
	var arm_ob := OptionButton.new()
	arm_ob.name = "CatArmor"
	arm_ob.focus_mode = Control.FOCUS_NONE
	var cur_arm := str(e.get("armor", G.armor_id))
	var arm_ids := []
	for aid in G.owned_armors:
		if ItemDB.ARMORS.has(aid):
			var ad: Dictionary = ItemDB.ARMORS[aid]
			arm_ob.add_item("%s (POOL %d · REGEN %.2f/S)" % [String(ad["name"]).to_upper(), int(ad["pool"]), float(ad["regen"])])
			arm_ids.append(aid)
	arm_ob.select(maxi(0, arm_ids.find(cur_arm)))
	arm_ob.item_selected.connect(func(idx):
		G.crew_set_armor(cid, String(arm_ids[idx])))
	kit.add_child(arm_ob)

	kit.sep()
	kit.stat("Flow / Cone / Range", "%.1f/s · %d° · %d" % [float(lo["flow"]), int(lo["cone"]), int(lo["range"])])
	kit.stat("Heat cap / Cool", "%d · %.1f/s" % [int(lo["heat_cap"]), float(lo["cool"])])
	kit.stat("HP / Armor pool", "%d HP · %.1f armor" % [Balance.PLAYER_MAX_HP + int(lo.get("bonus_hp", 0)), float(lo["armor_pool"])])
	for sl in lo.get("set_lines", []):
		kit.note(String(sl).to_upper(), Color(ItemDB.SET_PIECE_COLOR))
	for xl in lo.get("exotic_lines", []):
		kit.note(String(xl).to_upper(), Color(ItemDB.EXOTIC_COLOR))


func _fill_slot_picker(kit: PanelKit, e: Dictionary, slot: String) -> void:
	var G := GameState
	var cid := int(e["id"])
	kit.header("Pick %s" % ItemDB.SLOT_NAMES[slot], UITheme.ACCENT, ItemDB.SLOT_ICONS[slot], "shared stash — zero locks")
	var back := kit.action("← BACK TO RUN RULES & TELEMETRY", {}, func():
		pick_slot = ""
		rebuild(), true)
	back.name = "CloseSlotPicker"
	var cur_uid := int(e.get("equipped", {}).get(slot, 0))
	if cur_uid > 0:
		kit.action("UNEQUIP SLOT", {}, func():
			G.crew_unassign(cid, slot)
			pick_slot = ""
			rebuild(), true)
	var parts := G.crew_free_parts(slot)
	if parts.is_empty():
		kit.note("NO PARTS FOR THIS SLOT IN STASH.", UITheme.TEXT_DIM)
		return
	for it in parts:
		var uid := int(it["uid"])
		var shared := []
		if G.is_equipped(uid):
			shared.append("YOU")
		for w in G.crew_wearers(uid):
			if w != String(e["name"]):
				shared.append(String(w).to_upper())
		var share_tag := ("  [SHARED: %s]" % ", ".join(PackedStringArray(shared))) if not shared.is_empty() else ""
		var btn := kit.list_button(G.item_name(it).to_upper() + share_tag, ItemDB.SLOT_ICONS[slot],
			UITheme.GOOD if uid == cur_uid else ItemDB.tier_color(G.item_tier(it)),
			func():
				G.crew_assign(cid, uid)
				Sfx.play("equip", -8.0)
				pick_slot = ""
				rebuild(),
			uid == cur_uid)
		btn.name = "PickPart_%d" % uid


func _fill_rules_and_telemetry(kit: PanelKit, e: Dictionary) -> void:
	var G := GameState
	var cid := int(e["id"])
	kit.header("Off-Screen Shoggoth Rules", UITheme.ACCENT, "icon_shoggoth", "runs in real time (and settles offline)")

	# Destination
	kit.note("DESTINATION:", UITheme.ACCENT)
	var dob := OptionButton.new()
	dob.name = "CatDest"
	dob.focus_mode = Control.FOCUS_NONE
	var dests := ["auto_eb"]
	var dmode := String(e.get("dest_mode", "fixed"))
	var auto_d := G.crew_resolve_dest({"id": cid, "dest": e.get("dest", G.destination), "dest_mode": "eb"})
	var auto_dname := String(WorldDB.DESTINATIONS.get(auto_d, {}).get("name", "OUTSKIRTS")).to_upper()
	dob.add_item("AUTO: 8-BALL / OWN BUILD (%s)" % auto_dname)
	var cur_d := String(e.get("dest", G.destination))
	for d in WorldDB.DEST_ORDER:
		if G.dest_unlocked(d):
			var th := String(WorldDB.DESTINATIONS[d]["theme"]).to_upper()
			dob.add_item("%s (%s · BEST T%d)" % [String(WorldDB.DESTINATIONS[d]["name"]).to_upper(), th, int(G.best_threat_at.get(d, 0))])
			dests.append(d)
	dob.select(0 if dmode == "eb" else maxi(1, dests.find(cur_d)))
	dob.item_selected.connect(func(idx):
		G.crew_set_dest(cid, String(dests[idx])))
	kit.add_child(dob)

	# Start threat mode
	kit.note("START THREAT:", UITheme.ACCENT)
	var sm_row := HBoxContainer.new()
	sm_row.add_theme_constant_override("separation", 4)
	kit.add_child(sm_row)
	var cur_sm := String(e.get("start_mode", "auto"))
	for pair in [["auto", "SMART AUTO"], ["zero", "THREAT 0"], ["dial", "MAP DIAL"]]:
		var sb := UITheme.button(pair[1])
		sb.name = "StartMode_" + pair[0]
		sb.toggle_mode = true
		sb.set_pressed_no_signal(cur_sm == pair[0])
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.custom_minimum_size = Vector2(0, 32)
		sb.add_theme_font_size_override("font_size", 13)
		sb.pressed.connect(func(): G.crew_set_start_mode(cid, pair[0], G.start_threat(cur_d)))
		sm_row.add_child(sb)

	# Extraction / Build Test rule
	kit.note("EXTRACTION RULE:", UITheme.ACCENT)
	var tm_row := HBoxContainer.new()
	tm_row.add_theme_constant_override("separation", 4)
	kit.add_child(tm_row)
	var cur_tm := String(e.get("truck_mode", "hurt"))
	for pair in [["hurt", "PUSH UNTIL HURT (TEST)"], ["auto", "SAFE AUTO"], ["threat", "AT THREAT %d" % int(e.get("truck_at", 10))]]:
		var tb := UITheme.button(pair[1])
		tb.name = "TruckMode_" + pair[0]
		tb.toggle_mode = true
		tb.set_pressed_no_signal(cur_tm == pair[0])
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 32)
		tb.add_theme_font_size_override("font_size", 13)
		tb.pressed.connect(func(): G.crew_set_truck_mode(cid, pair[0]))
		tm_row.add_child(tb)

	var arow := HBoxContainer.new()
	arow.add_theme_constant_override("separation", 6)
	kit.add_child(arow)
	var running := G.crew_running(cid)
	var rb := UITheme.button("RECALL & BANK NOW" if running else "START RUN NOW", "icon_flame")
	rb.name = "DetailRunBtn"
	rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rb.custom_minimum_size = Vector2(0, 38)
	rb.pressed.connect(func():
		if G.crew_running(cid):
			G.crew_stop_run(cid, true)
		else:
			G.crew_start_run(cid))
	arow.add_child(rb)

	var lp := bool(e.get("loop", false))
	var lb := UITheme.button("AUTO-LOOP: ON" if lp else "AUTO-LOOP: OFF")
	lb.name = "DetailLoopBtn"
	lb.toggle_mode = true
	lb.set_pressed_no_signal(lp)
	lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lb.custom_minimum_size = Vector2(0, 38)
	if lp:
		lb.add_theme_color_override("font_color", UITheme.GOOD)
	lb.pressed.connect(func(): G.crew_set_loop(cid, not bool(e.get("loop", false))))
	arow.add_child(lb)

	kit.sep()
	var tel: Dictionary = e.get("telemetry", {})
	kit.header("Build Telemetry", UITheme.ACCENT, "icon_flame", "last completed Shoggoth run")
	if tel.is_empty():
		kit.note("NO COMPLETED SHOGGOTH RUN YET. CLICK START RUN NOW TO MEASURE THIS BUILD!", UITheme.TEXT_DIM)
	else:
		var ok := bool(tel.get("extracted", false))
		kit.stat("Outcome", String(tel.get("reason", "")), UITheme.GOOD if ok else UITheme.BAD)
		kit.stat("Destination & Max Threat", "%s · T%.2f (from T%d)" % [String(WorldDB.DESTINATIONS.get(tel.get("dest", "outskirts"), {}).get("name", "?")), float(tel.get("threat_f", 0.0)), int(tel.get("start_threat", 0))], UITheme.ACCENT)
		kit.stat("Combat DPS (Peak / Avg)", "%s / %s DPS (Sheet %s)" % [UITheme.compact(int(tel.get("peak_dps", 0))), UITheme.compact(int(tel.get("avg_dps", 0))), UITheme.compact(int(tel.get("sheet_dps", 0)))], UITheme.GOOD)
		kit.stat("Kills / Elites / Bosses", "%d / %d / %d in %s" % [int(tel.get("kills", 0)), int(tel.get("elites", 0)), int(tel.get("bosses", 0)), UITheme.time_text(float(tel.get("time", 0.0)))])
		var top_c: Array = tel.get("top_channels", [])
		if not top_c.is_empty():
			var parts := []
			for pair in top_c:
				parts.append("%s %d%%" % [String(pair[0]).to_upper(), int(round(float(pair[1]) * 100.0))])
			kit.note("DAMAGE CHANNELS: " + "  ·  ".join(PackedStringArray(parts)), UITheme.TEXT)
		var top_bc: Array = tel.get("top_boss_channels", [])
		if not top_bc.is_empty():
			var bparts := []
			for pair in top_bc:
				bparts.append("%s %d%%" % [String(pair[0]).to_upper(), int(round(float(pair[1]) * 100.0))])
			kit.note("BOSS CHANNELS: " + "  ·  ".join(PackedStringArray(bparts)), UITheme.ACCENT)
		var hist: Array = e.get("history", [])
		if hist.size() > 1:
			var hlines := []
			for h in hist:
				hlines.append("T%.1f (%s, %s peak)" % [float(h.get("threat_f", 0.0)), "OK" if bool(h.get("extracted", false)) else "DIED", UITheme.compact(int(h.get("peak_dps", 0)))])
			kit.note("RECENT %d RUNS: %s" % [hist.size(), "  |  ".join(PackedStringArray(hlines))], UITheme.TEXT_DIM)

	kit.sep()
	var dis := kit.action("DISMISS %s FROM CREW" % String(e["name"]).to_upper(), {}, func():
		G.dismiss_crew(cid), not running)
	dis.name = "DismissCat"


# ======================================================================= 3. BUILD COMPARE
func _build_compare_view() -> void:
	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.add_child(sc)
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 6)
	sc.add_child(root)

	root.add_child(UITheme.label("SIDE-BY-SIDE BUILD TELEMETRY COMPARISON (YOUR LAST RUN VS ALL %d CREW CATS)" % Balance.CREW_MAX, 16, UITheme.ACCENT))
	root.add_child(_compare_header())

	# Player's last run row
	var lr: Dictionary = GameState.last_run
	if not lr.is_empty():
		var p_lo := GameState.compute_loadout()
		var p_dmg := 0.0
		for v in (lr.get("channels", {}) as Dictionary).values():
			p_dmg += float(v)
		var p_dur := maxf(1.0, float(lr.get("time", 1.0)))
		var p_top: Array = _CrewSim.top_shares(lr.get("channels", {}), 2)
		var p_ch := ", ".join(PackedStringArray(p_top.map(func(x): return "%s %d%%" % [String(x[0]).to_upper(), int(round(float(x[1]) * 100.0))])))
		root.add_child(_compare_row("YOU (LAST RUN)", String(WorldDB.DESTINATIONS.get(lr.get("dest", "outskirts"), {}).get("name", "?")),
			"T%.1f" % float(lr.get("threat_f", lr.get("threat", 0))), UITheme.compact(int(p_lo.get("peak_dps", 0))),
			"—", UITheme.compact(int(p_dmg / p_dur)), str(int(lr.get("bosses", 0))),
			UITheme.time_text(p_dur), p_ch if p_ch != "" else "—",
			"EXTRACTED" if bool(lr.get("extracted", false)) else "ROASTED", UITheme.ACCENT))

	for e in GameState.crew:
		var cid := int(e["id"])
		var lo := GameState.crew_loadout(e)
		var tel: Dictionary = e.get("telemetry", {})
		var live := GameState.crew_live(cid)
		if bool(live.get("running", false)):
			root.add_child(_compare_row("%s · %s" % [String(e["name"]).to_upper(), GameState.crew_kit_name(e).to_upper()],
				String(WorldDB.DESTINATIONS.get(live["dest"], {}).get("name", "?")),
				"T%.1f (LIVE)" % float(live["threat"]), UITheme.compact(int(lo.get("peak_dps", 0))),
				UITheme.compact(int(live["peak_dps"])), UITheme.compact(int(live["avg_dps"])),
				str(int(live["bosses"])), UITheme.time_text(float(live["time"])), "RUNNING NOW...", "IN PROGRESS", UITheme.GOOD))
		elif not tel.is_empty():
			var top_c: Array = tel.get("top_channels", [])
			var ch_txt := ", ".join(PackedStringArray(top_c.slice(0, 2).map(func(x): return "%s %d%%" % [String(x[0]).to_upper(), int(round(float(x[1]) * 100.0))])))
			root.add_child(_compare_row("%s · %s" % [String(e["name"]).to_upper(), String(tel.get("kit_name", GameState.crew_kit_name(e))).to_upper()],
				String(WorldDB.DESTINATIONS.get(tel.get("dest", "outskirts"), {}).get("name", "?")),
				"T%.2f" % float(tel.get("threat_f", 0.0)), UITheme.compact(int(tel.get("sheet_dps", lo.get("peak_dps", 0)))),
				UITheme.compact(int(tel.get("peak_dps", 0))), UITheme.compact(int(tel.get("avg_dps", 0))),
				str(int(tel.get("bosses", 0))), UITheme.time_text(float(tel.get("time", 0.0))),
				ch_txt if ch_txt != "" else "—",
				"EXTRACTED" if bool(tel.get("extracted", false)) else "ROASTED",
				UITheme.GOOD if bool(tel.get("extracted", false)) else UITheme.BAD))
		else:
			root.add_child(_compare_row("%s · %s" % [String(e["name"]).to_upper(), GameState.crew_kit_name(e).to_upper()],
				String(WorldDB.DESTINATIONS.get(e.get("dest", "outskirts"), {}).get("name", "?")),
				"—", UITheme.compact(int(lo.get("peak_dps", 0))), "—", "—", "0", "—", "NO RUN YET", "IDLE", UITheme.TEXT_DIM))


func _compare_header() -> Control:
	return _compare_row("FIGHTER / BUILD", "MAP", "THREAT", "SHEET", "PEAK DPS", "AVG DPS", "BOSS", "TIME", "TOP CHANNELS", "RESULT", UITheme.ACCENT)


func _compare_row(who: String, mp: String, th: String, sh: String, pk: String, av: String, bs: String, tm: String, ch: String, res: String, col: Color) -> Control:
	var f := _panel_frame()
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 8)
	f.add_child(r)
	var cols := [
		[who, 210, col], [mp.to_upper(), 125, UITheme.TEXT], [th, 78, col], [sh, 74, UITheme.TEXT_DIM],
		[pk, 82, UITheme.GOOD], [av, 80, UITheme.TEXT], [bs, 48, UITheme.ACCENT], [tm, 66, UITheme.TEXT_DIM],
		[ch, 180, UITheme.TEXT], [res, 96, col]
	]
	for c in cols:
		var l := UITheme.label(String(c[0]), 13, c[2])
		l.custom_minimum_size = Vector2(float(c[1]), 0)
		l.clip_text = true
		if c == cols[8]:
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(l)
	return f


# ======================================================================= Live updates & batch controls
func _refresh_live() -> void:
	for row in _live_rows:
		var cid := int(row["id"])
		var e := GameState.find_crew(cid)
		if e.is_empty() or not is_instance_valid(row["st"]):
			continue
		var st_lbl: Label = row["st"]
		var sub_lbl: Label = row["sub"]
		var hp_bar: PixelBar = row["hp"]
		var heat_bar: PixelBar = row["heat"]
		var bars: Control = row["bars"]
		var live := GameState.crew_live(cid)
		if bool(live.get("running", false)):
			bars.visible = true
			var dname := String(WorldDB.DESTINATIONS.get(live["dest"], {}).get("name", "?")).to_upper()
			var state_tag := ("EXTRACTING %.0fS" % float(live["extract_left"])) if bool(live["extracting"]) else (
				("VS %s (%d%%)" % [String(live["boss_name"]).to_upper(), int(round(float(live["boss_pct"]) * 100.0))]) if bool(live["boss_live"]) else "FIGHTING")
			st_lbl.text = "%s · THREAT %.1f · %s" % [dname, float(live["threat"]), state_tag]
			st_lbl.add_theme_color_override("font_color", UITheme.GOOD)
			hp_bar.set_values(float(live["hp"]) + float(live["armor"]), float(live["hp_max"]) + float(live["armor_max"]))
			heat_bar.set_values(float(live["heat_pct"]), 1.0)
			sub_lbl.text = "HP %d/%d (+%.1f ARM) · LIVE %s DPS (PEAK %s) · %d KILLS · %d BOSSES · %s" % [
				int(live["hp"]), int(live["hp_max"]), float(live["armor"]),
				UITheme.compact(int(live["live_dps"])), UITheme.compact(int(live["peak_dps"])),
				int(live["kills"]), int(live["bosses"]), UITheme.time_text(float(live["time"]))]
		elif GameState.crew_rest_left(e) > 0.0:
			bars.visible = false
			st_lbl.text = "TURNAROUND · NEXT RUN IN %.0fS%s" % [GameState.crew_rest_left(e), " (AUTO-LOOP ON)" if bool(e.get("loop", false)) else ""]
			st_lbl.add_theme_color_override("font_color", UITheme.ACCENT)
			sub_lbl.text = _last_tel_line(e)
		else:
			bars.visible = false
			st_lbl.text = "READY AT %s%s" % [String(WorldDB.DESTINATIONS.get(e.get("dest", "outskirts"), {}).get("name", "OUTSKIRTS")).to_upper(),
				" · AUTO-LOOP ARMED" if bool(e.get("loop", false)) else ""]
			st_lbl.add_theme_color_override("font_color", UITheme.TEXT)
			sub_lbl.text = _last_tel_line(e)


func _last_tel_line(e: Dictionary) -> String:
	var tel: Dictionary = e.get("telemetry", {})
	if tel.is_empty():
		return "NO RUN TELEMETRY YET — PRESS RUN ONCE OR LOOP TO TEST THIS KIT."
	return "LAST: T%.2f %s · PEAK %s DPS · AVG %s DPS · %d BOSSES · +%d CUTS" % [
		float(tel.get("threat_f", 0.0)),
		"EXTRACTED" if bool(tel.get("extracted", false)) else "ROASTED",
		UITheme.compact(int(tel.get("peak_dps", 0))),
		UITheme.compact(int(tel.get("avg_dps", 0))),
		int(tel.get("bosses", 0)),
		int(tel.get("cuts", 0))]


func _run_all_idle() -> void:
	Sfx.play("ui_click", -8.0)
	for e in GameState.crew:
		var cid := int(e["id"])
		if not GameState.crew_running(cid):
			GameState.crew_start_run(cid)


func _loop_all() -> void:
	Sfx.play("ui_click", -8.0)
	for e in GameState.crew:
		GameState.crew_set_loop(int(e["id"]), true)


func _recall_all() -> void:
	Sfx.play("ui_click", -8.0)
	for e in GameState.crew:
		var cid := int(e["id"])
		e["loop"] = false
		if GameState.crew_running(cid):
			GameState.crew_stop_run(cid, true)
	GameState.save_game()
	rebuild()
