extends Node
## v0.8.6: each hub rebuild timed 5 times (min / avg), and the pieces of the slow ones. Opens the Smokehouse on a late-game-like state (a big
## stash, a full crew, four orders, two of them for a cat) and times every tab's rebuild, the hub's
## refresh, and whole frames after GameState.changed (what every high five, Overseer buy and crew
## return sends).
##   godot --headless --path . res://dev/hub_perf.tscn -- [stash=230] [orders=4] [fives=20]

var hub: Control
var stash_n := 230
var orders_n := 4
var fives := 20


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("stash="):
			stash_n = int(a.substr(6))
		elif a.begins_with("orders="):
			orders_n = int(a.substr(7))
		elif a.begins_with("fives="):
			fives = int(a.substr(6))
	GameState.save_path = "user://perf_save.json"
	GameState.new_game()
	var g := GameState
	g.cash = 5000000
	g.mats = {"scrap": 60000.0, "bits": 60000.0, "chem": 30000.0}
	for k in g.upgrades:
		g.upgrades[k] = 8
	g.shards = 14000
	g.mutagen = 1200
	g.stats["best_threat"] = 22
	g.still_blueprints = FuelDB.ORDER.duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in stash_n:
		if i % 3 == 0:
			g.stash.append(g.random_set_piece(["outskirts", "rust_flats", "glow_crater", "sewer_delta"][i % 4], 18.0))
		else:
			g.stash.append(g.random_salvage(18.0))
	for i in 3:
		g.cat_queue.append("long")
	g.cat_queue.append_array(["short", "hairless", "mutant", "glow", "calico", "tuxedo"])
	for i in 3:
		g.cash += 100000
		g.hire_cat()
	var ads := BuildAds.ids()
	g.hire_eightball()
	for i in orders_n:
		var for_id := 0 if i % 2 == 0 else g._first_cat_id()
		g.order_ad(String(ads[i % ads.size()]), for_id)
	print("state: stash %d, crew %d, orders %d, cats waiting %d" % [g.stash.size(), g.crew.size(), g.orders().size(), g.cat_queue.size()])
	hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _t(label: String, cb: Callable, n := 5) -> void:
	var best := INF
	var tot := 0.0
	for i in n:
		var t := Time.get_ticks_usec()
		cb.call()
		var ms := (Time.get_ticks_usec() - t) / 1000.0
		best = minf(best, ms)
		tot += ms
		await get_tree().process_frame
	print("  %-40s min %7.1f  avg %7.1f ms" % [label, best, tot / n])


func _run() -> void:
	await _frames(5)
	GameState.add_goal({"kind": "rep", "fac": "", "level": 3})
	GameState.add_goal({"kind": "contract", "fac": "", "count": 0})
	GameState.add_goal({"kind": "exo", "exo": "exo_lard_nozzle_2", "count": 1})
	var tabs := {"map": hub.map_tab, "production": hub.production_tab, "loadout": hub.loadout_tab, "craft": hub.craft_tab,
		"refine": hub.refine_tab, "showroom": hub.showroom_tab, "cat panel": hub.cat_panel, "automation": hub.auto_tab}
	for k in tabs:
		await _t(k, Callable(tabs[k], "_rebuild"))
	var lt = hub.loadout_tab
	for f in ["_refresh_slots", "_refresh_stash", "_refresh_details", "_refresh_stats", "_build_rig"]:
		await _t("loadout " + f, Callable(lt, f))
	var arr: Array = GameState.stash.duplicate()
	await _t("loadout sort", func(): arr.sort_custom(lt._sort_items))
	var eq := []
	for s in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(s, 0)))
		if not it.is_empty():
			eq.append(it)
	await _t("ItemRow.make x%d equipped" % eq.size(), func():
		for it in eq:
			ItemRow.make(it, false, {"equipped_mark": false}).free())
	await _t("ItemRow.make x7 stash", func():
		for i in 7:
			ItemRow.make(GameState.stash[i * 31], false).free())
	await _t("ItemRow.empty x7", func():
		for s in ItemDB.SLOTS:
			ItemRow.empty(s, false).free())
	await _t("cat panel _refresh", Callable(hub.cat_panel, "_refresh"))
	var st = hub.showroom_tab
	for m in st.get_method_list():
		var n: String = m["name"]
		if (n.begins_with("_refresh") or n.begins_with("_build") or n.begins_with("_list") or n.begins_with("_ad_")) and m["args"].is_empty():
			await _t("showroom " + n, Callable(st, n))
	# where does adding a row to a live list cost? 40 rows each way
	var src: Array = GameState.stash.slice(0, 40)
	await _t("40 rows into the live stash list", func():
		var made := []
		for it in src:
			var r := ItemRow.make(it, false)
			lt._stash.add_child(r)
			made.append(r)
		for r in made:
			lt._stash.remove_child(r)
			r.free(), 3)
	await _t("40 rows into a detached box, then attached", func():
		var box := VBoxContainer.new()
		for it in src:
			box.add_child(ItemRow.make(it, false))
		lt._stash.add_child(box)
		lt._stash.remove_child(box)
		box.free(), 3)
	var plain := VBoxContainer.new()
	add_child(plain)
	await _t("40 rows into a live box outside the hub", func():
		for it in src:
			plain.add_child(ItemRow.make(it, false))
		for c in plain.get_children():
			plain.remove_child(c)
			c.free(), 3)
	await _t("40 labels into the live stash list", func():
		var made := []
		for i in 40:
			var l := UITheme.label("A LABEL %d" % i, UITheme.SIZE_SMALL, UITheme.TEXT)
			lt._stash.add_child(l)
			made.append(l)
		for r in made:
			lt._stash.remove_child(r)
			r.free(), 3)
	await _t("40 labels into a live box outside the hub", func():
		for i in 40:
			plain.add_child(UITheme.label("A LABEL %d" % i, UITheme.SIZE_SMALL, UITheme.TEXT))
		for c in plain.get_children():
			plain.remove_child(c)
			c.free(), 3)
	print("stash list children: %d; depth to root: %d" % [lt._stash.get_child_count(), str(lt._stash.get_path()).count("/")])
	var inhub := VBoxContainer.new()
	lt._stash.get_parent().get_parent().add_child(inhub)
	await _t("40 rows into a fresh box in the loadout tab", func():
		for it in src:
			inhub.add_child(ItemRow.make(it, false))
		for c in inhub.get_children():
			inhub.remove_child(c)
			c.free(), 3)
	var fnt: Font = UITheme.get_theme().default_font
	print("font: %s, has the ellipsis: %s, system fallback: %s" % [fnt.resource_path, fnt.has_char(0x2026), fnt.get("allow_system_fallback")])
	var makers := {
		"Button.new()": func(): return Button.new(),
		"UITheme.button": func(): return UITheme.button("A BUTTON"),
		"clipped label": func():
			var l := Label.new()
			l.clip_text = true
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			l.add_theme_font_size_override("font_size", 15)
			l.add_theme_constant_override("outline_size", 4)
			l.text = "SOME PART NAME T4"
			return l,
		"clipped label, no trim": func():
			var l := Label.new()
			l.clip_text = true
			l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
			l.add_theme_font_size_override("font_size", 15)
			l.text = "SOME PART NAME T4"
			return l,
		"trimmed label, ellipsis '.'": func():
			var l := Label.new()
			l.clip_text = true
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			l.ellipsis_char = "."
			l.add_theme_font_size_override("font_size", 15)
			l.text = "SOME PART NAME T4"
			return l,
		"plain label": func():
			var l := Label.new()
			l.text = "SOME PART NAME T4"
			return l,
		"icon_rect": func(): return UITheme.icon_rect("icon_line", 28),
		"MarginContainer": func(): return MarginContainer.new(),
		"HBoxContainer": func(): return HBoxContainer.new(),
		"ColorRect": func(): return ColorRect.new(),
		"ItemRow.empty": func(): return ItemRow.empty("line", false),
	}
	for k in makers:
		var mk: Callable = makers[k]
		await _t("40 x %s in the hub" % k, func():
			for i in 40:
				inhub.add_child(mk.call())
			for c in inhub.get_children():
				inhub.remove_child(c)
				c.free(), 3)
		await _t("40 x %s outside" % k, func():
			for i in 40:
				plain.add_child(mk.call())
			for c in plain.get_children():
				plain.remove_child(c)
				c.free(), 3)
	var big := VBoxContainer.new()
	add_child(big)
	for i in 500:
		big.add_child(UITheme.label("x%d" % i, UITheme.SIZE_SMALL, UITheme.TEXT))
	await _t("40 rows into a live box with 500 labels", func():
		var made := []
		for it in src:
			var r := ItemRow.make(it, false)
			big.add_child(r)
			made.append(r)
		for r in made:
			big.remove_child(r)
			r.free(), 3)
	var big2 := VBoxContainer.new()
	add_child(big2)
	for i in 500:
		big2.add_child(ItemRow.make(GameState.stash[i % GameState.stash.size()], false))
	await _t("40 rows into a live box with 500 rows", func():
		var made := []
		for it in src:
			var r := ItemRow.make(it, false)
			big2.add_child(r)
			made.append(r)
		for r in made:
			big2.remove_child(r)
			r.free(), 3)
	await _t("40 labels into a live box with 500 rows", func():
		var made := []
		for i in 40:
			var r := UITheme.label("y%d" % i, UITheme.SIZE_SMALL, UITheme.TEXT)
			big2.add_child(r)
			made.append(r)
		for r in made:
			big2.remove_child(r)
			r.free(), 3)
	var G := GameState
	await _t("memo: eightball_next + crew_plan", func():
		G.memo_begin()
		G.eightball_next()
		G.crew_plan()
		G.memo_end())
	await _t("memo: next, crew, then status x goals", func():
		G.memo_begin()
		G.eightball_next()
		G.crew_plan()
		for w in ["eb", "crew"]:
			for g in G.goal_list(w):
				G.goal_status(g, w)
		G.memo_end())
	await _t("memo: ... and progress x goals", func():
		G.memo_begin()
		G.eightball_next()
		G.crew_plan()
		for w in ["eb", "crew"]:
			for g in G.goal_list(w):
				G.goal_status(g, w)
				G.goal_progress(g)
		G.memo_end())
	for w in ["eb", "crew"]:
		for g in G.goal_list(w):
			await _t("  status %s %s" % [w, G.goal_label(g).left(20)], func():
				G.memo_begin()
				G.goal_status(g, w)
				G.memo_end())
	for ti in hub._tabs.get_tab_count():
		hub._tabs.current_tab = ti
		await _frames(4)
		var worst := 0.0
		var emit_ms := 0.0
		for k in 5:
			var t0 := Time.get_ticks_usec()
			GameState.changed.emit()
			emit_ms = maxf(emit_ms, (Time.get_ticks_usec() - t0) / 1000.0)
			await get_tree().process_frame
			worst = maxf(worst, (Time.get_ticks_usec() - t0) / 1000.0)
			await _frames(2)
		print("  changed on %-12s: emit %.1f ms, emit + its frame worst %.1f ms" % [hub._tabs.get_tab_title(ti), emit_ms, worst])
	var at = hub.auto_tab
	for f in ["_goals_side", "_hands_side"]:
		if at.has_method(f):
			await _t("automation " + f, func():
				GameState.memo_begin()
				at.call(f)
				GameState.memo_end())
	get_tree().quit()
