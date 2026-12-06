extends Node
## v0.9.8: the layout audit. Every screen of the game, with a late-game save that fills them, on the
## game's 1280x720 canvas (any window size scales that canvas, so a control past its edge is off
## the screen at every size). It flags any visible control that reaches past the screen, or past a
## scroll box or clipping panel sideways (where it would be cut off), and any box laid out inside a
## panel by hand that its contents pushed past the panel (over its neighbours). Inside a scroll box,
## going past the bottom is fine (it scrolls). Only the outermost control of each overflow is named,
## with what's pushing it.
##   godot --headless --path . res://tests/layout_test.tscn
##   (-- --verbose prints every screen audited)

const TEST_SAVE := "user://layout_test_save.json"
const SCREEN := Rect2(0, 0, 1280, 720)
const SLACK := 1.0

var passed := 0
var failed := 0
var screens := 0
var _verbose := false
var _only := ""                      # -- --only=Crew audits just the screens whose name has that in it
var _hub: Node


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		if _verbose:
			print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	_verbose = OS.get_cmdline_user_args().has("--verbose")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			_only = a.trim_prefix("--only=")
	var keep_slot := Settings.save_slot
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.autosave = false
	get_tree().root.size = Vector2i(1280, 720)
	await _early_screens()
	_late_game()
	await _hub_screens()
	await _menus()
	await _main_menu()
	await _run_screens()
	Settings.save_slot = keep_slot
	if GameState.crew_sim != null:
		GameState.crew_sim.clear_all()
	print("layout audit: %d screens, %d passed, %d failed" % [screens, passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


# ----------------------------------------------------------------------- the save
## A late-game save: everything open and full, so every list and panel has the most to show.
func _late_game() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 40
	G.new_truck()                    # v0.9.36: a truck sold, so the Emporium's button is on the tab row
	G.legacy["berries"] = 1234
	G.stats["best_threat"] = 40
	G.cash = 98765432
	G.shards = 99999
	G.mutagen = 99999
	for m in G.mats:
		G.mats[m] = 999999.0
	for m in G.exo_mats:
		G.exo_mats[m] = 9999
	for f in WorldDB.FACTIONS:
		G.rep[f] = float(Balance.REP_LEVELS[Balance.REP_LEVELS.size() - 1]) + 1.0
		G.favor[f] = 99999.0
	for u in WorldDB.UPGRADES:
		G.upgrades[u] = int(WorldDB.UPGRADES[u].get("max", 1))
	for a in ItemDB.ARCHETYPES:
		if not G.lane_blueprints.has(a):
			G.lane_blueprints.append(a)
	for sid in SetDB.SETS:
		for p in SetDB.SETS[sid]["pieces"]:
			if not G.set_blueprints.has(p):
				G.set_blueprints.append(p)
	for i in WorldDB.PLOT_COUNT:
		var fids: Array = FuelDB.FUELS.keys()
		if i < fids.size() and not G.fuel_built(String(fids[i])):
			G.build_still(i, String(fids[i]))
	G.meat_farm = {"acc": 120.0, "grown": 12345, "since": G.now()}       # v0.9.10
	# a full stash: lane parts of every tier and quality, set pieces, keystones, exotics
	var q := 0
	for a in ItemDB.ARCHETYPES:
		for t in [1, 4]:
			var it := G.make_item(ItemDB.lane_part(a, t), 1 + q % 4, [])
			it["affixes"] = G.roll_affixes(int(it["quality"]))
			G.stash.append(it)
			q += 1
	for k in ItemDB.KEYSTONES:
		G.stash.append(G.make_item("key_" + k, 4, []))
	for sid in SetDB.SETS:
		var pc: String = SetDB.SETS[sid]["pieces"][0]
		var sp := G.make_item(pc, 3, [])
		G._shape_set_piece(sp, 4)
		G.stash.append(sp)
	for x in ["exo_lard_igniter_3", "exo_ion_nozzle_3", "exo_napalm_pump_2"]:
		G.stash.append(G.make_item(x, 4, []))
	for i in 3:
		G.save_loadout("A LONG LOADOUT NAME FOR THE LIST %d" % (i + 1))
	# the crew: all six cats hired, one live in an off-screen Shoggoth run, one with recorded telemetry & history
	G.cat_queue = WorldDB.CATS.keys().slice(0, 6)
	for i in 6:
		G.hire_cat()
	for e in G.crew:
		G.crew_fill(int(e["id"]))
	G.crew_start_run(int(G.crew[0]["id"]), 4242)
	G.crew_sim.step_all(6.0)
	var sample_tel := {
		"dest": "junk_bazaar", "threat": 34, "threat_f": 34.4, "start_threat": 24, "time": 210.0,
		"kills": 182, "elites": 38, "bosses": 2, "extracted": true, "reason": "Extracted (hurt at 10 HP)",
		"sheet_dps": 4200.0, "peak_dps": 6850.0, "avg_dps": 3910.0, "total_dmg": 821100.0,
		"top_channels": [["burn:gun", 0.62], ["reaction:flashover", 0.24], ["exotic", 0.14]],
		"top_boss_channels": [["burn:gun", 0.70], ["reaction:flashover", 0.30]],
		"cuts": 96, "mats": {"scrap": 420, "bits": 310}, "named": {"tro_junk_bazaar": 2},
		"kit_name": "Grease Bomber", "kit_power": 1850.0, "truck_mode": "hurt",
	}
	G.crew[1]["telemetry"] = sample_tel
	G.crew[1]["history"] = [sample_tel, sample_tel.duplicate(true)]
	# the counter's line full of every coat; the 8-Ball with orders; a custom build
	G.cat_queue = []
	while G.cat_queue.size() < G.cat_queue_cap():
		G.cat_queue.append(WorldDB.CATS.keys()[G.cat_queue.size() % WorldDB.CATS.size()])
	G.hire_eightball()
	G.order_ad("bandolier_lard")
	G.order_ad("grease_bomber")
	G.order_ad("frost_miser", int(G.crew[1]["id"]))
	G.new_custom_ad("grease_bomber")
	G.raw_meat = [{"cut": "ribs", "qty": 40, "value": 7.0, "fresh": 1.0}, {"cut": "belly", "qty": 12, "value": 9.0, "fresh": 0.6}]


# ----------------------------------------------------------------------- the audit
func _audit(where: String, root: Node) -> void:
	if _only != "" and not where.contains(_only):
		return
	await _frames(3)
	screens += 1
	var bad := []
	var flagged := {}
	var vp := get_viewport()
	for n in root.find_children("*", "Control", true, false):
		var c := n as Control
		if c.get_viewport() != vp or not c.is_visible_in_tree():
			continue
		if _has_flagged_ancestor(c, flagged):
			continue
		var r := c.get_global_rect()
		if r.size.x < 1.0 or r.size.y < 1.0:
			continue
		var lim := _limits(c)
		var over := []
		if r.position.x < lim[0] - SLACK:
			over.append("left %d" % int(lim[0] - r.position.x))
		if r.end.x > lim[1] + SLACK:
			over.append("right %d" % int(r.end.x - lim[1]))
		if r.position.y < lim[2] - SLACK:
			over.append("top %d" % int(lim[2] - r.position.y))
		if r.end.y > lim[3] + SLACK:
			over.append("bottom %d" % int(r.end.y - lim[3]))
		# a box laid out by hand inside a panel (not by a container) that grew past the panel: its
		# contents pushed it wider or taller than it was given, so it runs over its neighbours
		var par := c.get_parent()
		if over.is_empty() and c is Container and par is Control and not (par is Container) and not (par is ScrollContainer):
			var prr := (par as Control).get_global_rect()
			if prr.size.x > 1.0 and prr.size.y > 1.0:
				if r.end.x > prr.end.x + SLACK:
					over.append("past its panel's right edge by %d" % int(r.end.x - prr.end.x))
				if r.end.y > prr.end.y + SLACK:
					over.append("past its panel's bottom by %d" % int(r.end.y - prr.end.y))
		if over.is_empty():
			continue
		flagged[c] = true
		bad.append("%s %s (%s; %s)%s" % [_short(c), _label(c), ", ".join(PackedStringArray(over)), _rect_text(r), _widest(c)])
	check(bad.is_empty(), "%s: everything on screen%s" % [where, ("\n    " + "\n    ".join(PackedStringArray(bad))) if not bad.is_empty() else ""])
	var under := _covered(root)
	check(under.is_empty(), "%s: nothing you click sits under something else%s" % [where, ("\n    " + "\n    ".join(PackedStringArray(under))) if not under.is_empty() else ""])


# ----------------------------------------------------------------------- what's on top (v0.9.36)
## Everything you click (buttons, tabs, text boxes, sliders) is tested at fifteen points across it. At each, the control that would take the click is
## found the way the engine finds it (the last one drawn that stops the mouse). If that's something
## other than the control itself (or a part of it), the control is covered there. A full overlay
## (a menu over the Smokehouse) covers everything under it on purpose, and isn't named.
func _covered(root: Node) -> Array:
	var stack := []                  # [key, control] of everything that stops the mouse, in draw order
	var clicks := []                 # [owner control, rect, name]
	var labels := []                 # [label, the rect its words take]
	_walk(root, 0, [0], stack, clicks, labels)
	var out := []
	var seen := {}
	for e in clicks:
		var c: Control = e[0]
		var r: Rect2 = e[1]
		var vis := r.intersection(_window(c))
		if vis.size.x < 6.0 or vis.size.y < 6.0:
			continue
		if _under_overlay(c, int(e[3]), vis, stack):
			continue
		var pts := []
		for fx in [0.1, 0.3, 0.5, 0.7, 0.9]:
			for fy in [0.2, 0.5, 0.8]:
				pts.append(Vector2(fx, fy))
		for f in pts:
			var pt: Vector2 = vis.position + vis.size * f
			var top: Control = null
			var best := -1
			for b in stack:
				if int(b[0]) > best and (b[1] as Control).get_global_rect().has_point(pt) and _shows_at(b[1], pt):
					best = int(b[0])
					top = b[1]
			if top == null or top == c or c.is_ancestor_of(top):
				continue
			var tr := top.get_global_rect()
			if top.is_ancestor_of(c):
				continue             # its own panel
			var key := "%s|%s" % [e[2], str(top.get_path())]
			if not seen.has(key):
				seen[key] = true
				out.append("%s (%s) is under %s %s (%s)" % [e[2], _rect_text(r), _short(top), _label(top), _rect_text(tr)])
			break
		# words that aren't its own lying across it (or it across them)
		for le in labels:
			var l: Control = le[0]
			if l == c or c.is_ancestor_of(l) or l.is_ancestor_of(c):
				continue
			var lvis: Rect2 = (le[1] as Rect2).intersection(_window(l))
			var cut: Rect2 = lvis.intersection(vis)
			if cut.size.x > 4.0 and cut.size.y > 4.0 and not _under_overlay(l, int(le[2]), lvis, stack):
				var key2 := "%s|%s" % [e[2], str(l.get_path())]
				if not seen.has(key2):
					seen[key2] = true
					out.append("%s (%s) and the words %s %s (%s) run into each other" % [e[2], _rect_text(r), _short(l), _label(l), _rect_text(le[1])])
	return out


## Where a label's words are (not its whole box, which may be much wider than the text).
func _words_rect(l: Label) -> Rect2:
	var r := l.get_global_rect()
	if l.autowrap_mode != TextServer.AUTOWRAP_OFF or l.clip_text:
		return r
	var ms := l.get_minimum_size()
	var w := minf(ms.x, r.size.x)
	var h := minf(ms.y, r.size.y)
	var x := r.position.x
	if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
		x += (r.size.x - w) * 0.5
	elif l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
		x += r.size.x - w
	var y := r.position.y
	if l.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
		y += (r.size.y - h) * 0.5
	elif l.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM:
		y += r.size.y - h
	return Rect2(x, y, w, h)


## Under a full overlay (a menu over the Smokehouse): covered on purpose.
func _under_overlay(c: Control, key: int, vis: Rect2, stack: Array) -> bool:
	for b in stack:
		var o: Control = b[1]
		if int(b[0]) > key and o != c and not o.is_ancestor_of(c) and not c.is_ancestor_of(o):
			var orr := o.get_global_rect().intersection(_window(o))
			if orr.encloses(vis) and orr.get_area() > SCREEN.get_area() * 0.3:
				return true
	return false


func _shows_at(c: Control, pt: Vector2) -> bool:
	return _window(c).has_point(pt)


## The part of the screen a control can show in: the screen, cut down by every scroll box and
## clipping panel it sits in.
func _window(c: Control) -> Rect2:
	var w := SCREEN
	var p := c.get_parent()
	while p != null:
		if p is Control and (p is ScrollContainer or ((p as Control).clip_contents and not (p is Label or p is RichTextLabel or p is Button))):
			w = w.intersection((p as Control).get_global_rect())
		p = p.get_parent()
	return w


func _walk(n: Node, layer: int, counter: Array, stack: Array, clicks: Array, labels: Array) -> void:
	if n is CanvasLayer:
		if not (n as CanvasLayer).visible:
			return
		layer = (n as CanvasLayer).layer
	if n is CanvasItem and not (n as CanvasItem).visible:
		return
	if n.name == &"Toasts":
		return                       # messages float over the screen for a few seconds, and let clicks through
	if n is Control:
		var c := n as Control
		if c.get_viewport() != get_viewport():
			return
		counter[0] += 1
		var r := c.get_global_rect()
		var key := layer * 1000000 + int(counter[0])
		if c.mouse_filter == Control.MOUSE_FILTER_STOP and r.size.x >= 1.0 and r.size.y >= 1.0:
			stack.append([key, c])
		if c is Label and (c as Label).text.strip_edges() != "" and c.modulate.a > 0.05:
			labels.append([c, _words_rect(c as Label), key])
		if c.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			if c is BaseButton or c is LineEdit or c is Slider:
				clicks.append([c, r, "%s %s" % [_short(c), _label(c)], key])
			elif c is TabBar:
				var tb := c as TabBar
				for i in tb.tab_count:
					if not tb.is_tab_hidden(i):
						var tr := tb.get_tab_rect(i)
						clicks.append([c, Rect2(tb.global_position + tr.position, tr.size), "the %s tab" % tb.get_tab_title(i), key])
	for ch in n.get_children(true):
		_walk(ch, layer, counter, stack, clicks, labels)


## [left, right, top, bottom] a control must stay inside: the screen, narrowed by the panels
## that clip it. In a scroll box it may run past the bottom (it scrolls), or sideways when the
## box scrolls sideways.
func _limits(c: Control) -> Array:
	var l := SCREEN.position.x
	var rr := SCREEN.end.x
	var t := SCREEN.position.y
	var b := SCREEN.end.y
	var p := c.get_parent()
	var in_scroll_v := false
	var in_scroll_h := false
	while p != null and p is Control:
		var pc := p as Control
		var pr := pc.get_global_rect()
		if p is ScrollContainer:
			var sc := p as ScrollContainer
			if not in_scroll_h and sc.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED:
				l = maxf(l, pr.position.x)
				rr = minf(rr, pr.end.x)
			else:
				in_scroll_h = true
			in_scroll_v = true
		elif pc.clip_contents and not (p is Label or p is RichTextLabel or p is Button):
			if not in_scroll_h:
				l = maxf(l, pr.position.x)
				rr = minf(rr, pr.end.x)
			if not in_scroll_v:
				t = maxf(t, pr.position.y)
				b = minf(b, pr.end.y)
		p = p.get_parent()
	if in_scroll_v:
		t = -INF
		b = INF
	return [l, rr, t, b]


## For a box pushed too wide: the control inside that's pushing it (the widest chain down).
func _widest(c: Control) -> String:
	if not (c is Container):
		return ""
	var n: Control = c
	var guard := 0
	while guard < 40:
		guard += 1
		var best: Control = null
		var bw := -1.0
		for ch in n.get_children():
			if ch is Control and (ch as Control).visible:
				var w := (ch as Control).get_combined_minimum_size().x
				if w > bw:
					bw = w
					best = ch
		if best == null:
			break
		n = best
	return "" if n == c else "\n      pushed by %s %s (needs %d wide)" % [_short(n), _label(n), int(n.get_combined_minimum_size().x)]


func _has_flagged_ancestor(c: Node, flagged: Dictionary) -> bool:
	var p := c.get_parent()
	while p != null:
		if flagged.has(p):
			return true
		p = p.get_parent()
	return false


func _short(c: Node) -> String:
	var bits := []
	var n := c
	for i in 4:
		if n == null or n == _hub or n == get_tree().root:
			break
		bits.push_front(String(n.name))
		n = n.get_parent()
	return "/".join(PackedStringArray(bits))


func _label(c: Control) -> String:
	var t := ""
	if c is Label:
		t = (c as Label).text
	elif c is Button:
		t = (c as Button).text
	elif c is RichTextLabel:
		t = (c as RichTextLabel).get_parsed_text()
	t = t.replace("\n", " ").strip_edges()
	return ("\"%s\"" % (t.left(40) + ("..." if t.length() > 40 else ""))) if t != "" else "[%s]" % c.get_class()


func _rect_text(r: Rect2) -> String:
	return "x %d-%d, y %d-%d" % [int(r.position.x), int(r.end.x), int(r.position.y), int(r.end.y)]


# ----------------------------------------------------------------------- the first hour (v0.9.36)
## A new game (two tabs, the hint beside them), and a second truck's first minutes (the same, with
## the EMPORIUM on the row).
func _early_screens() -> void:
	for sold in [false, true]:
		GameState.new_game()
		if sold:
			GameState.stats["best_threat"] = 40
			GameState.new_truck()
		_hub = load("res://scenes/hub.tscn").instantiate()
		add_child(_hub)
		await _frames(6)
		await _audit("A new game" if not sold else "A second truck's first minutes", _hub)
		_hub.queue_free()
		_hub = null
		await _frames(2)


# ----------------------------------------------------------------------- the Smokehouse
func _hub_screens() -> void:
	_hub = load("res://scenes/hub.tscn").instantiate()
	add_child(_hub)
	await _frames(6)
	var hub = _hub
	# LOADOUT: the slots, a part, a tank, the loot filter, the loadouts
	hub.show_tab(hub.TAB_LOADOUT)
	await _audit("Loadout", hub)
	var lt: LoadoutTab = hub.loadout_tab
	var exo: Dictionary = GameState.stash[GameState.stash.size() - 1]
	lt._select({"kind": "item", "uid": int(exo["uid"])})
	await _audit("Loadout, an exotic part", hub)
	lt._select({"kind": "item", "uid": int(GameState.stash[GameState.stash.size() - 9]["uid"])})
	await _audit("Loadout, a keystone", hub)
	lt._select({"kind": "tank", "mount": 0})
	await _audit("Loadout, a tank", hub)
	# CRAFT: every page
	hub.show_tab(hub.TAB_CRAFT)
	for p in CraftTab.PAGES:
		hub.craft_tab.show_page(p)
		await _audit("Craft, " + p, hub)
	# REFINE: a part with affixes
	hub.show_tab(hub.TAB_REFINE)
	await _audit("Refine", hub)
	hub.refine_tab.pick(int(GameState.stash[GameState.stash.size() - 20]["uid"]))
	await _audit("Refine, a part", hub)
	# STILLS (PRODUCTION): every spot, map open and shut
	hub.show_tab(hub.TAB_PRODUCTION)
	var pt: ProductionTab = hub.production_tab
	for open in [true, false]:
		pt.set_map_open(open, false)
		var sels := []
		for i in WorldDB.PLOT_COUNT:
			sels.append({"kind": "plot", "i": i})
		for id in ["shed", "yard", "catnip"]:
			sels.append({"kind": "dev", "id": id})
		for k in ["garage", "workbench", "pantry", "overseer", "farm"]:
			sels.append({"kind": k})
		for s in sels:
			pt._select(s)
			await _audit("Stills (%s), %s" % ["map" if open else "list", _sel_text(s)], hub)
	pt.set_map_open(true, false)
	# KITCHEN: dedicated full-width tab, every section
	hub.show_tab(hub.TAB_KITCHEN)
	for sub in KitchenPanel.SUBS:
		hub.kitchen_tab.show_sub(sub)
		await _audit("Kitchen, " + sub, hub)
	# MAP: every destination, and the Gauntlet
	hub.show_tab(hub.TAB_MAP)
	for d in WorldDB.DEST_ORDER:
		hub.map_tab._select(d)
		await _audit("Map, " + String(d), hub)
	hub.map_tab._select("gauntlet")
	await _audit("Map, the Gauntlet", hub)
	# CATS: dedicated full-width tab
	hub.show_tab(hub.TAB_CATS)
	await _audit("Cats", hub)
	# CREW: all 3 subviews (Roster, Kit, Compare)
	hub.show_tab(hub.TAB_CREW)
	await _audit("Crew, roster", hub)
	hub.crew_tab.show_view("kit")
	for e in GameState.crew.slice(0, 2):
		hub.crew_tab.select(int(e["id"]))
		await _audit("Crew, kit %s" % e["name"], hub)
	hub.crew_tab.pick_slot = "line"
	hub.crew_tab.rebuild()
	await _audit("Crew, kit slot picker", hub)
	hub.crew_tab.pick_slot = ""
	hub.crew_tab.show_view("compare")
	await _audit("Crew, compare", hub)
	# SHOWROOM: the shelf, an ad, every style, a custom build with a list open
	hub.show_tab(hub.TAB_SHOWROOM)
	await _audit("Showroom", hub)
	for a in ["bandolier_lard", "grease_bomber", "hellmouth_furnace"]:
		hub.showroom_tab.show_ad(a)
		await _audit("Showroom, " + a, hub)
	var cid: String = GameState.custom_ads[0]["id"] if not GameState.custom_ads.is_empty() else ""
	if cid != "":
		hub.showroom_tab.show_ad(cid)
		await _audit("Showroom, a custom build", hub)
	# the Smokehouse's messages: long ones (a blocked change names every part) wrap and stay up
	for i in 6:
		hub.toast("Kept off: the Steeple Rope (Flicker wears it), the Spire Lance (out with Biscuit), the Forge Stoker (Clawdia wears it). A part is worn by one fighter at a time: take it back in the CREW tab (or LOADOUT, for yours). %d" % i, UITheme.BAD)
	await _audit("The Smokehouse, six long messages", hub)
	# AUTOMATION: both lists, every section
	hub.show_tab(hub.TAB_AUTOMATION)
	for w in ["eb", "crew"]:
		hub.auto_tab.show_list(w)
		for s in AutomationTab.SECTIONS:
			hub.auto_tab.show_section(String(s[0]))
			await _audit("Automation, %s list, %s" % [w, s[0]], hub)
	# v0.9.38: the 8-Ball on (HOLD beside FIGHT), every stop set, a build marked WEAR, the away card, and a
	# notice left on FIGHT
	var G := GameState
	hub.eb_hold = true                       # (held, so no run starts under the audit)
	G.set_eightball(true)
	G.set_eightball_opt("stash_max", 2000)
	G.set_eightball_opt("stash_trim", true)
	G.set_eightball_opt("runs_left", 50)
	G.set_eightball_opt("stop_after", true)
	if not G.orders().is_empty():
		G.set_wear(String(G.orders()[0].get("ad", "")))
	G.away_last = {}
	G.away = {"since": G.now() - 7200.0, "cash0": G.cash - 123456789}
	for i in 12:
		G._away_run({"extracted": i % 4 != 0, "salvage": [1, 2, 3], "filtered": {"n": 17}})
	G.away_touch()
	hub.auto_tab.show_list("eb")
	for s in AutomationTab.SECTIONS:
		hub.auto_tab.show_section(String(s[0]))
		await _audit("Automation with the 8-Ball on and held, %s" % s[0], hub)
	check(hub.find_child("HoldButton", false, false).visible and hub.auto_tab.find_child("AwayCard", true, false) != null, "(HOLD and the away card were on screen for it)")
	hub.eb_hold = false
	G.set_eightball(false)
	G._eb_tell("The Magic 8-Ball stopped: the stash holds 2,345 parts (the limit is 2,000).", UITheme.ACCENT)
	hub._refresh()
	await _audit("A notice on FIGHT", hub)
	G.clear_eb_notice()
	if G.crew_sim != null:
		G.crew_sim.clear_all()


func _sel_text(s: Dictionary) -> String:
	return String(s["kind"]) + (" " + str(s.get("i", s.get("id", ""))) if s.has("i") or s.has("id") else "")


# ----------------------------------------------------------------------- menus
func _menus() -> void:
	var hub = _hub
	hub.open_menu()
	await _audit("Game menu", hub)
	hub.game_menu._open_settings()
	await _audit("Game menu, settings", hub)
	hub.game_menu._back_to_menu()
	hub.game_menu._open_balance()
	await _audit("Game menu, balance", hub)
	hub.game_menu.close()
	for w in ["shop", "truck"]:      # v0.9.36: the Emporium and the new-truck sheet
		hub.game_menu.open_prestige(w)
		await _audit("Game menu, " + w, hub)
		hub.game_menu.close()
	hub.open_status()
	await _audit("The flamethrower sheet", hub)
	hub.game_menu.close()
	hub.open_guide()
	await _frames(2)
	for p in Wiki.pages():
		hub.game_menu.guide.show_page(String(p["id"]))
		await _audit("Guide, " + String(p["id"]), hub)
	hub.game_menu.close()
	hub.queue_free()
	_hub = null
	await _frames(2)


func _main_menu() -> void:
	var mm = load("res://scenes/main_menu.tscn").instantiate()
	add_child(mm)
	await _frames(4)
	await _audit("Main menu", mm)
	mm._open_slots()
	await _audit("Main menu, save slots", mm)
	mm.slots.close()
	mm._show_confirm(true)
	await _audit("Main menu, new game?", mm)
	mm._show_confirm(false)
	mm._open_settings()
	await _audit("Main menu, settings", mm)
	mm.settings_layer.visible = false
	mm.queue_free()
	await _frames(2)


# ----------------------------------------------------------------------- a run
func _run_screens() -> void:
	GameState.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(30)
	await _audit("A run (the HUD)", run)
	run.hud.toggle_pause()
	await _audit("A run, paused", run)
	run.hud.toggle_pause()
	get_tree().paused = false
	RunController.leave_hook = func(): pass
	# a big haul, so the result screen has the most to list
	run.kills = 1234
	run.elite_kills = 56
	for id in RecipeDB.all_ids().slice(0, 12):       # (v0.9.89: materials by name; it listed twelve dropped parts)
		run.named[id] = 40
	for m in run.mats:
		run.mats[m] = 9999.0
	run._finish(true)
	await _frames(4)
	await _audit("A run, the result screen", run)
	get_tree().paused = false
	RunController.leave_hook = Callable()
	run.queue_free()
	await _frames(2)
