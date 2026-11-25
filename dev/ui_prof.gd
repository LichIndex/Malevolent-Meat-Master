extends Node
const SAVE := "user://ui_prof_save.json"
var STASH := 1000
func _t(nm: String, cb: Callable, n := 3) -> void:
	var best := 1e9
	for i in n:
		var t0 := Time.get_ticks_usec()
		cb.call()
		best = minf(best, (Time.get_ticks_usec() - t0) / 1000.0)
	print("PROF %-40s %8.2f ms" % [nm, best])
func at_card(G, g: Dictionary) -> void:
	G.goal_status(g)
	G.goal_progress(g)
	if G.goal_kind(g) == "gear":
		var ad := BuildAds.get_ad(String(g["ad"]))
		G.craft_for_ad_steps(ad)
		G.my_build_would_change(String(g["ad"]))


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("stash="):
			STASH = int(a.split("=")[1])
	var G := GameState
	G.save_path = SAVE
	G.slot_base = SAVE
	G.autosave = false
	G.new_game()
	G.rng.seed = 84
	G.cash = 5000000
	for m in G.mats:
		G.mats[m] = float(G.mat_cap())
	G.stats["best_threat"] = 50
	for d in WorldDB.DESTINATIONS:
		G.best_threat_at[d] = 50
	G.hire_eightball()
	var ids: Array = BuildAds.ids()
	for i in 6:
		G.order_ad(String(ids[i * 5]))
	while G.stash.size() < STASH:
		var it: Dictionary = G.random_set_piece("sewer_delta", 30.0, 1.0) if G.stash.size() % 2 == 0 else G.random_salvage(30.0, 1.0, "sewer_delta")
		if not it.is_empty():
			G.stash.append(it)
	for t in G.TAB_ORDER:
		G.open_tab(String(t))
	G._rev += 1
	var hub = (load("res://scenes/hub.tscn") as PackedScene).instantiate()
	add_child(hub)
	for i in 6:
		await get_tree().process_frame
	var list: Array = G.goals()
	_t("eightball_next", func(): G.eightball_next())
	_t("eightball_next (memo)", func():
		G.memo_begin()
		G.eightball_next()
		G.eightball_next()
		G.memo_end())
	var g0: Dictionary = list[0]
	var ad := BuildAds.get_ad(String(g0["ad"]))
	_t("goal_status(g0)", func(): G.goal_status(g0))
	_t("goal_progress(g0)", func(): G.goal_progress(g0))
	_t("goal_label(g0)", func(): G.goal_label(g0))
	_t("goal_budget_text(g0)", func(): G.goal_budget_text(g0))
	_t("craft_for_ad_steps(ad)", func(): G.craft_for_ad_steps(ad))
	_t("craft_for_ad(ad)", func(): G.craft_for_ad(ad))
	_t("ad_match_missing(ad)", func(): G.ad_match_missing(ad))
	_t("my_build_would_change", func(): G.my_build_would_change(String(g0["ad"])))
	_t("my_build_status", func(): G.my_build_status())
	_t("_plan_for_ad", func(): G._plan_for_ad(ad))
	_t("_ad_bill", func(): G._ad_bill(ad))
	_t("_ad_needs", func(): G._ad_needs(ad))
	_t("_eightball_craft_plan", func(): G._eightball_craft_plan(ad))
	_t("_wearable_now(slot0)", func(): G._wearable_now(String(G.SLOTS[0]) if "SLOTS" in G else "nozzle"))
	_t("stash_summary", func(): BuildAds.stash_summary())
	_t("_goal_plan(g0)", func(): G._goal_plan(g0, 0, false))
	_t("order_next_step(g0)", func(): G.order_next_step(g0))
	_t("goals()", func(): G.goals())
	for i in list.size():
		var gi: Dictionary = list[i]
		_t("  cold goal_plan %d %s" % [i, String(gi.get("ad", G.goal_kind(gi)))], func(): G.goal_plan(gi), 1)
	_t("cold all cards (one memo)", func():
		G.memo_begin()
		for i in list.size():
			at_card(G, list[i])
		G.memo_end(), 1)
	var at = hub.auto_tab
	var tabs := [["8-BALL orders", at, "_rebuild"], ["SHOWROOM", hub.showroom_tab, "_rebuild"], ["MAP", hub.map_tab, "_rebuild"], ["LOADOUT", hub.loadout_tab, "_rebuild"],
		["REFINE", hub.refine_tab, "_rebuild"], ["CRAFT", hub.craft_tab, "_rebuild"], ["PRODUCTION", hub.production_tab, "_rebuild"], ["CREW", hub.crew_tab, "rebuild"]]
	at.page = "orders"
	for t in tabs:
		var tab: Node = t[1]
		var cold := 1e9
		for k in 3:
			G._rev += 1
			G._memo_kept = {}
			G._memo_kept_sig = 0
			var t0 := Time.get_ticks_usec()
			tab.call(t[2])
			cold = minf(cold, (Time.get_ticks_usec() - t0) / 1000.0)
			await get_tree().process_frame
		var warm := 1e9
		for k in 3:
			var t1 := Time.get_ticks_usec()
			tab.call(t[2])
			warm = minf(warm, (Time.get_ticks_usec() - t1) / 1000.0)
			await get_tree().process_frame
		print("PROF TAB %-14s after a change %7.1f ms   nothing changed %7.1f ms   (%d nodes)" % [t[0], cold, warm, tab.find_children("*", "", true, false).size()])
	print("PROF swaps %d stays %d" % [PanelKit.swaps, PanelKit.stays])
	var host := VBoxContainer.new()
	at._left.add_child(host)
	_t("200 x Button.new + add", func():
		for i in 200:
			var b := Button.new()
			b.text = "BUTTON %d" % i
			host.add_child(b)
		for c in host.get_children():
			host.remove_child(c)
			c.queue_free(), 2)
	_t("200 x UITheme.button + add", func():
		for i in 200:
			host.add_child(UITheme.button("BUTTON %d" % i))
		for c in host.get_children():
			host.remove_child(c)
			c.queue_free(), 2)
	_t("200 x at._btn + add", func():
		for i in 200:
			host.add_child(at._btn("BUTTON %d" % i, "B%d" % i, func(): pass, 0))
		for c in host.get_children():
			host.remove_child(c)
			c.queue_free(), 2)
	_t("200 x at._btn + tooltip", func():
		for i in 200:
			var b = at._btn("BUTTON %d" % i, "B%d" % i, func(): pass, 0)
			b.tooltip_text = "How long it works this goal: until it's done, a number of runs (trips for the crew), minutes of runs."
			host.add_child(b)
		for c in host.get_children():
			host.remove_child(c)
			c.queue_free(), 2)
	_t("200 x label autowrap + add", func():
		for i in 200:
			var l := UITheme.label("SOME STATUS TEXT THAT IS QUITE LONG AND WRAPS %d" % i, 13)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			host.add_child(l)
		for c in host.get_children():
			host.remove_child(c)
			c.queue_free(), 2)
	_t("200 x at._btn detached, attach once", func():
		var par := host.get_parent()
		par.remove_child(host)
		for i in 200:
			host.add_child(at._btn("BUTTON %d" % i, "B%d" % i, func(): pass, 0))
		par.add_child(host)
		for c in host.get_children():
			host.remove_child(c)
			c.queue_free(), 2)
	_t("200 x label autowrap detached, attach once", func():
		var par := host.get_parent()
		par.remove_child(host)
		for i in 200:
			var l := UITheme.label("SOME STATUS TEXT THAT IS QUITE LONG AND WRAPS %d" % i, 13)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			host.add_child(l)
		par.add_child(host)
		for c in host.get_children():
			host.remove_child(c)
			c.queue_free(), 2)
	_t("200 x free only (in tree)", func():
		for i in 200:
			host.add_child(Control.new())
		for c in host.get_children():
			host.remove_child(c)
			c.queue_free(), 2)
	_t("200 x label unnamed, no tree", func():
		for i in 200:
			var l := UITheme.label("SOME STATUS %d" % i, 13)
			l.free(), 2)
	_t("  _goal_settings x1", func():
		var bx := VBoxContainer.new()
		host.add_child(bx)
		at._goal_settings(bx, 0, list[0]), 2)
	get_tree().quit()
