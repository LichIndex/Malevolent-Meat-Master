extends Node
## v0.9.94 (dev): what drawing each Smokehouse tab again costs, on a long career's state (the deep soak's:
## 1,000 parts, 6 builds on the list). For each tab: the nodes it holds, the time to rebuild it (the median of
## 7), and the nodes that were made again.  godot --headless --path . res://dev/ui_cost.tscn

const SAVE := "user://ui_cost_save.json"


func _count(n: Node) -> int:
	var c := 1
	for k in n.get_children():
		c += _count(k)
	return c


func _ids(n: Node, out: Dictionary) -> void:
	out[n.get_instance_id()] = true
	for k in n.get_children():
		_ids(k, out)


func _ready() -> void:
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
	while G.stash.size() < 1000:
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
	var tabs := [["LOADOUT", hub.loadout_tab, "_rebuild"], ["MAP", hub.map_tab, "_rebuild"], ["CRAFT", hub.craft_tab, "_rebuild"], ["REFINE", hub.refine_tab, "_rebuild"],
		["PRODUCTION", hub.production_tab, "_rebuild"], ["CREW", hub.crew_tab, "rebuild"], ["SHOWROOM", hub.showroom_tab, "_rebuild"], ["8-BALL", hub.auto_tab, "_rebuild"]]
	print("UICOST hub: %d nodes in all" % _count(hub))
	for t in tabs:
		var tab: Node = t[1]
		tab.call(t[2])
		await get_tree().process_frame
		await get_tree().process_frame
		var before := {}
		_ids(tab, before)
		var times := []
		for k in 7:
			var t0 := Time.get_ticks_usec()
			tab.call(t[2])
			times.append((Time.get_ticks_usec() - t0) / 1000.0)
			await get_tree().process_frame
		await get_tree().process_frame
		var after := {}
		_ids(tab, after)
		var kept := 0
		for id in after:
			if before.has(id):
				kept += 1
		times.sort()
		print("UICOST %-11s %5d nodes, rebuild %6.1f ms (worst %6.1f), %4d%% of its nodes made again" % [t[0], after.size(), times[3], times[6], roundi(100.0 * (after.size() - kept) / maxf(1.0, after.size()))])
	for p in [SAVE, SAVE + ".bak", SAVE + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	get_tree().quit()
