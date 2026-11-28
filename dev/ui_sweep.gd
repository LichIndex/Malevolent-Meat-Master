extends Node
## v0.9.23: the click sweep. A rich late-game state (a big stash, a crew, every hand hired, orders, goals,
## stills, meat on the counter, Berries and a Spicy Level), then the Smokehouse: every tab in turn, every
## visible button on it pressed once (the ones that leave the scene or end the game skipped), then the
## menu, the settings, the balance panel, the New Truck and Emporium panels, the status, each the same
## way. Anything that errors shows up as SCRIPT ERROR in the output; the summary counts the presses.
##   godot --headless --path . res://dev/ui_sweep.tscn -- [stash=300] [rounds=2]

const SAVE := "user://ui_sweep_save.json"
const SKIP_TEXT := ["ENTER THE WASTES", "FIGHT:", "MAIN MENU", "QUIT", "ABANDON", "SAVE & QUIT", "SAVE & MAIN MENU", "SELL THE TRUCK",
	"PUT THE 8-BALL AWAY", "LET ", "CONFIRM: LET", "REALLY LET"]
const SKIP_NAME := ["SellTruck", "ConfirmSell", "QuitButton", "MainMenuButton", "AbandonButton"]
const UNNAMED_MAX := 12

var stash_n := 300
var rounds := 1
var hub: Control
var pressed := 0
var skipped := 0
var per_tab := {}
var verbose := false
var keep_saves := false
var shots_prefix := ""
var _step := ""
var _beat := 0.0


func _process(delta: float) -> void:
	if hub != null and hub.get("_eb_t") != null:
		hub._eb_t = Balance.EIGHTBALL_DELAY      # (the 8-Ball's countdown would start a run and end the sweep)
	_beat += delta
	if _beat > 5.0:
		_beat = 0.0
		if verbose:
			print("      heartbeat: at step '%s', paused %s, fps cap %d" % [_step, str(get_tree().paused), Engine.max_fps])


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("stash="):
			stash_n = int(a.substr(6))
		elif a.begins_with("rounds="):
			rounds = int(a.substr(7))
		elif a.begins_with("shots="):
			shots_prefix = a.substr(6)
		elif a == "verbose":
			verbose = true
		elif a == "saves":
			keep_saves = true
	if shots_prefix != "":
		DisplayServer.window_set_size(Vector2i(1920, 1080))
		get_Window_or_root_resize()
	_keep_files()
	_state()
	hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	if shots_prefix != "":
		_capture_shots.call_deferred()
	else:
		_run.call_deferred()


func get_Window_or_root_resize() -> void:
	get_tree().root.size = Vector2i(1920, 1080)


func _capture_shots() -> void:
	await _frames(6)
	for tab_id in ["production", "loadout", "map", "crew", "showroom"]:
		var idx := GameState.TAB_ORDER.find(tab_id)
		if idx < 0:
			continue
		hub.show_tab(idx)
		if tab_id == "production":
			var pt = hub._tabs.get_current_tab_control()
			if pt and pt.has_method("set_map_open"):
				pt.set_map_open(true, false)
		await _frames(5)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s_%s.png" % [shots_prefix, tab_id])
	hub.open_status()
	await _frames(5)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s_status.png" % shots_prefix)
	hub.visible = false
	var mm: Control = load("res://scenes/main_menu.tscn").instantiate()
	add_child(mm)
	await _frames(6)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s_main_menu.png" % shots_prefix)
	mm.queue_free()
	_restore_files()
	var real := ProjectSettings.globalize_path(SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("saved shots: %s_{production,loadout,map,crew,showroom,status,main_menu}.png" % shots_prefix)
	get_tree().quit(0)


func _state() -> void:
	var G := GameState
	G.save_path = SAVE
	G.slot_base = SAVE
	G.new_game()
	G.cash = 3000000
	G.mats = {"scrap": 40000.0, "bits": 40000.0, "chem": 20000.0}
	for k in G.upgrades:
		G.upgrades[k] = 6
	G.shards = 9000
	G.mutagen = 900
	G.flux = 40
	G.stats["best_threat"] = 24
	G.stats["runs"] = 60
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 20
	for f in WorldDB.FACTIONS:
		G.rep[f] = 160.0
		G.favor[f] = 400.0
	G.still_blueprints = FuelDB.ORDER.duplicate()
	for x in ExoticDB.all_ids().slice(0, 6):
		G.exotic_blueprints.append(x)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in stash_n:
		if i % 3 == 0:
			G.stash.append(G.random_set_piece(["outskirts", "rust_flats", "glow_crater", "sewer_delta"][i % 4], 20.0))
		else:
			G.stash.append(G.random_salvage(20.0))
	G.cat_queue = ["long", "short", "calico", "tuxedo", "glow", "mutant", "hairless"]
	for i in 3:
		G.cash += 100000
		G.hire_cat()
	G.hire_eightball()
	G.hire_overseer()
	G.hire_chef()
	G.set_crew_farm(true)
	var ads := BuildAds.ids()
	G.order_ad(String(ads[0]))
	G.order_ad(String(ads[2]), int(G.crew[0]["id"]))
	G.add_goal({"kind": "rep", "fac": "", "level": 4})
	G.add_goal({"kind": "exo_all"})
	G.add_goal({"kind": "contract", "fac": "", "count": 0})
	G.add_goal({"kind": "mats", "mat": "bits", "amount": 99999}, "crew")
	G.set_eightball(true)
	# stills and meat
	var plots := 0
	for f in FuelDB.ORDER.slice(0, 4):
		var i := G._free_plot()
		if i >= 0 and G.build_still(i, String(f)):
			plots += 1
	G.raw_meat.append({"cut": "ribs", "qty": 30, "value": 40.0, "fresh": 1.0})
	G.cooked_meat.append({"cut": "ribs", "qty": 12, "value": 60.0, "fresh": 1.0, "taste": [1.0, 0.5, 0.0], "value_mult": 1.2, "recipe": "basic_rub"})
	G.ingredients = {"rad_pepper": 20, "swamp_salt": 20}
	# the Emporium: a Spicy Level and some Berries to spend
	G.legacy["spicy_level"] = 1
	G.legacy["berries"] = 60
	G.autosave = false
	print("state: stash %d, crew %d, goals %d + %d, stills %d, berries %d" % [G.stash.size(), G.crew.size(), G.goals().size(), G.crew_goals().size(), plots, int(G.legacy["berries"])])


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _buttons(root: Node) -> Array:
	var out := []
	var stack := [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is BaseButton and (n as Control).is_visible_in_tree() and not (n as BaseButton).disabled:
			out.append(n)
		for c in n.get_children():
			stack.append(c)
	return out


func _skip(b: BaseButton) -> bool:
	var t := String(b.get("text")).to_upper() if b is Button else ""
	for s in SKIP_TEXT:
		if t.begins_with(s) or t.contains(" GO?") or t.ends_with(" GO"):
			return true
	for s in SKIP_NAME:
		if String(b.name).begins_with(s):
			return true
	return false


## Press every visible button under root once. A press may rebuild the view (and free the rest of the
## buttons), so the list is gathered again after each press and buttons are told apart by name, or by
## text and position for a list's unnamed rows (a sample of those is enough).
func _key(b: BaseButton, idx: int) -> String:
	var nm := String(b.name)
	if not nm.begins_with("@"):
		return nm
	return "%s#%d" % [String(b.get("text")) if b is Button else "", idx]


func _sweep(label: String, root: Node, reopen: Callable = Callable()) -> void:
	var n := 0
	var done := {}
	var unnamed := 0
	for guard in 400:
		if not is_inside_tree() or not is_instance_valid(root):
			return
		var list := _buttons(root)
		var bb: BaseButton = null
		var idx := 0
		for b in list:
			var k := _key(b, idx)
			idx += 1
			if done.has(k):
				continue
			done[k] = true
			if b == hub._go or _skip(b):
				skipped += 1
				continue
			if String(b.name).begins_with("@"):
				unnamed += 1
				if unnamed > UNNAMED_MAX:
					continue
			bb = b
			break
		if bb == null:
			break
		var bname := String(bb.name)
		var btext := String(bb.get("text")).left(30) if bb is Button else ""
		if verbose:
			print("    %6.1fs press %s '%s'" % [Time.get_ticks_msec() / 1000.0, bname, btext])
		if keep_saves:
			GameState.save_game()                 # (the state before the press, for a repro of a hang)
		var t0 := Time.get_ticks_msec()
		_step = "press " + bname
		if bb.toggle_mode:
			bb.button_pressed = not bb.button_pressed
			bb.toggled.emit(bb.button_pressed)
		else:
			bb.pressed.emit()
		n += 1
		_step = "frame after " + bname
		await _frames(1)
		if not is_inside_tree():
			print("    the sweep left the tree after %s '%s'" % [bname, btext])
			return
		var ms := Time.get_ticks_msec() - t0
		if ms > 150:
			print("    SLOW %d ms (press + a frame): %s '%s'" % [ms, bname, btext])
		if reopen.is_valid():
			_step = "reopen after " + bname
			reopen.call()
			_step = "frame after reopen " + bname
			await _frames(1)
		_step = "gather after " + bname
	pressed += n
	per_tab[label] = int(per_tab.get(label, 0)) + n
	print("  %-14s %3d buttons pressed" % [label, n])


func _run() -> void:
	await _frames(5)
	for r in rounds:
		print("round %d" % (r + 1))
		for i in GameState.TAB_ORDER.size():
			var tab := String(GameState.TAB_ORDER[i])
			hub.show_tab(i)
			print("  tab %s" % tab)
			await _frames(2)
			await _sweep(tab, hub._tabs.get_current_tab_control(), func(): hub.show_tab(i))
			# the menu and panels that a tab's buttons may have opened are closed again by the next show_tab
		# the top bar
		await _sweep("top bar", hub, Callable())
		# the menu
		hub.open_menu()
		await _frames(2)
		await _sweep("menu", hub.game_menu, func(): if not hub.game_menu.visible: hub.open_menu())
		# settings, balance, the Emporium and New Truck panels, the status
		for which in ["settings", "balance", "truck", "shop", "status"]:
			var node := _open_panel(which)
			await _frames(2)
			if node != null:
				await _sweep(which, node, func():
					if not hub.game_menu.visible:
						hub.open_menu()
					_open_panel(which))
		hub.game_menu.visible = false
		await _frames(2)
		# a run comes home while the Smokehouse is open: the HUD's banners and the hub's refresh
		GameState.bank_run({"extracted": true, "threat": 18, "time": 400.0, "kills": 500, "dest": "rust_flats",
			"raw": {"ribs@3": [20, 60.0]}, "mats": {"scrap": 800.0}, "ingredients": {}, "salvage": [GameState.random_salvage(18.0)], "bosses": 3, "flux": 6})
		await _frames(3)
		for s in 30:
			GameState.time_offset += 1.0
			GameState.advance_time()
			if s % 5 == 0:
				GameState.goals_tick()
		await _frames(3)
	print("done: %d buttons pressed, %d skipped (scene-leaving), %d rounds" % [pressed, skipped, rounds])
	_restore_files()
	var real := ProjectSettings.globalize_path(SAVE)
	for f in ([] if keep_saves else DirAccess.get_files_at(real.get_base_dir())):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	get_tree().quit(0)


## The sweep presses the settings' and the BALANCE menu's buttons, which write user://settings.cfg and
## user://balance.cfg: both are put back as they were (or removed) when the sweep ends.
const KEPT := ["user://settings.cfg", "user://balance.cfg"]
var _kept := {}


func _keep_files() -> void:
	for f in KEPT:
		_kept[f] = FileAccess.get_file_as_bytes(f) if FileAccess.file_exists(f) else null


func _restore_files() -> void:
	for f in KEPT:
		var real := ProjectSettings.globalize_path(f)
		if _kept[f] == null:
			if FileAccess.file_exists(f):
				DirAccess.remove_absolute(real)
		else:
			var fa := FileAccess.open(f, FileAccess.WRITE)
			if fa:
				fa.store_buffer(_kept[f])
				fa.close()


func _open_panel(which: String) -> Node:
	var gm = hub.game_menu
	match which:
		"settings":
			gm.settings.open()
			return gm.settings
		"balance":
			gm.balance.open()
			return gm.balance
		"truck", "shop":
			gm.open_prestige(which)
			return gm.prestige
		"status":
			hub.open_status()
			return gm
	return null
