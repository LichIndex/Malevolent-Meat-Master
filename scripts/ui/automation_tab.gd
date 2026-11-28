class_name AutomationTab
extends Control
## v0.8.4: every automation setting in one place.
##   Left: the goal lists, the 8-Ball's and the crew's, each worked round in turn, with ADD GOAL.
##   Right: one reserve for every hand, then the hands: RUNS (the 8-Ball and the Shoggoth), CREW,
##   WORKSHOP (crafting, equipping, tempering, scrapping), KITCHEN (the chef and feasts), YARD (the
##   Overseer) and the LOG. Hands are still hired where they live: the chef in the Kitchen, the
##   Overseer in the yard, the 8-Ball here (or on the Map). High fives are yours (or, v0.9.7, the
##   High-Five Machine's, at the cat counter).

const COL_W := 490.0
const RIGHT_X := 504.0
const H := 600.0
const SECTIONS := [["runs", "RUNS"], ["crew", "CREW"], ["workshop", "WORKSHOP"], ["kitchen", "KITCHEN"], ["yard", "YARD"], ["log", "LOG"]]
const SMALL := 14

var hub: Node
var which := "eb"                    # the list shown on the left
var section := "runs"
var log_who := ""                # v0.9.38: the LOG's filter ("", EIGHTBALL, OVERSEER, CHEF)
## v0.9.51: this is the 8-BALL tab. Three pages: INSTRUCTIONS (the lists and the hands, as before),
## ORDERS (the builds on order and the crafting done for them) and FILTERS (the loot filter editor).
const PAGES := [["instructions", "INSTRUCTIONS"], ["orders", "ORDERS"], ["filters", "LOOT FILTERS"]]
const PAGE_Y := 32.0
var page := "instructions"
var _pages: HBoxContainer
var _filters: LoadoutTab
var _left_sc: ScrollContainer
var _right_sc: ScrollContainer
var _left: PanelKit
var _right: PanelKit
var _form := {"kind": "rep", "fac": "", "level": 1, "amount": 100, "dest": "", "mat": "scrap", "fuel": "", "slot": "nozzle",
	"rank": 1, "count": 1, "threat": 0, "cash": 1000000, "xmat": "", "xamount": 50, "sfuel": "", "shards": 100}


func _ready() -> void:
	_pages = HBoxContainer.new()
	_pages.name = "Pages"
	_pages.size = Vector2(RIGHT_X + COL_W, 28)
	_pages.add_theme_constant_override("separation", 4)
	add_child(_pages)
	for pg in PAGES:
		var pb := _btn(String(pg[1]), "Page_" + String(pg[0]), show_page.bind(String(pg[0])), 0, page == pg[0], true)
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.custom_minimum_size = Vector2(0, 28)
		_pages.add_child(pb)
	_left_sc = ScrollContainer.new()
	_left_sc.position = Vector2(0, PAGE_Y)
	_left_sc.size = Vector2(COL_W, H - PAGE_Y)
	_left_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_left_sc)
	_left = PanelKit.new()
	_left.name = "Goals"
	_left_sc.add_child(_left)
	_right_sc = ScrollContainer.new()
	_right_sc.position = Vector2(RIGHT_X, PAGE_Y)
	_right_sc.size = Vector2(COL_W, H - PAGE_Y)
	_right_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_right_sc)
	_right = PanelKit.new()
	_right.name = "Hands"
	_right_sc.add_child(_right)
	_left.watch = self
	_right.watch = self
	GameState.changed.connect(_request)
	GameState.wallet_changed.connect(_request_soft)
	GameState.kitchen_changed.connect(_request_soft)
	_rebuild()


func _request() -> void:
	_left.request_change(_rebuild)     # v0.8.6: the hands' changes at most every few seconds


func _request_soft() -> void:
	_left.request_soft(_rebuild, 3.0)


## Show a list ("eb", or a cat's: "cat:<id>"; "crew" = the first cat's) on the left.
func show_list(w: String) -> void:
	which = ("cat:%d" % GameState.list_cat(w)) if GameState.is_cat_list(w) else "eb"
	_left_sc.scroll_vertical = 0
	_rebuild()


## Show a section of the hands on the right (runs, crew, workshop, kitchen, yard, log).
func show_section(s: String) -> void:
	section = s
	_right_sc.scroll_vertical = 0
	_rebuild()


## Show a page of the tab (instructions, orders, filters).
func show_page(p: String) -> void:
	page = p if PAGES.any(func(x): return x[0] == p) else "instructions"
	_left_sc.scroll_vertical = 0
	_right_sc.scroll_vertical = 0
	_rebuild()


func _rebuild() -> void:
	var kl := _left_sc.scroll_vertical
	var kr := _right_sc.scroll_vertical
	_left.clear()
	_right.clear()
	for b in _pages.get_children():
		(b as Button).set_pressed_no_signal(b.name == "Page_" + page)
	if page == "filters" and _filters == null and not GameState.eightball.is_empty():
		_filters = LoadoutTab.new()
		_filters.name = "FilterEditor"
		_filters.filters_only = true
		_filters.position = Vector2(0, PAGE_Y)
		_filters.size = Vector2(COL_W, H - PAGE_Y)
		add_child(_filters)
		Fit.again(self)                           # v0.9.56: it takes its place on a bigger screen too
	if _filters != null:
		_filters.visible = page == "filters"
	_left_sc.visible = page != "filters" or _filters == null
	GameState.memo_begin()                    # v0.8.6: each goal is planned once per rebuild
	match page if not GameState.eightball.is_empty() else "instructions":
		"orders":
			_orders_side()
			_hands_row(_right)
			_right.sep()
			_workshop(_right)
		"filters":
			_filters_side()
		_:
			_goals_side()
			_hands_side()
	GameState.memo_end()
	_restore.call_deferred(kl, kr)


func _restore(a: int, b: int) -> void:
	_left_sc.scroll_vertical = a
	_right_sc.scroll_vertical = b


# ======================================================================= v0.9.51: ORDERS and FILTERS
## Every build on order: its card (what it waits for, its budget, WEAR, CRAFT), what it still lacks,
## and the way to order another.
func _orders_side() -> void:
	var G := GameState
	var kit := _left
	kit.header("Orders", UITheme.ACCENT, "icon_flame", "builds the 8-Ball farms, crafts and keeps a loadout for")
	which = "eb"
	var list := G.goals()
	var active: Dictionary = G.eightball_next()["goal"]
	var n := 0
	for i in list.size():
		if G.goal_kind(list[i]) != "gear":
			continue
		n += 1
		_goal_card(kit, i, list[i], active)
		var ad := BuildAds.get_ad(String(list[i]["ad"]))
		var lacks: Array = G.ad_match_missing(ad) if not ad.is_empty() else []
		var ml := _small(kit, ("STILL LACKS: " + ", ".join(PackedStringArray(lacks.map(func(x): return str(x)))).to_upper()) if not lacks.is_empty() else "YOU OWN THE WHOLE KIT.", UITheme.TEXT_DIM if not lacks.is_empty() else UITheme.GOOD)
		ml.name = "OrderLacks_%d" % i
		kit.sep()
	if n == 0:
		_small(kit, "NO BUILDS ON ORDER. PICK AN AD IN THE SHOWROOM (OR + CUSTOM ORDER FOR ONE OF YOUR OWN) AND PRESS ORDER IT. ORDER A BETTER ONE OF THESE ON A STASH PART ORDERS ONE SLOT.", UITheme.TEXT_DIM)
	var sb := kit.action("ORDER A BUILD IN THE SHOWROOM", {}, func():
		if hub:
			hub.show_tab(hub.TAB_SHOWROOM), true, "icon_flame")
	sb.name = "GoShowroomOrders"
	_small(kit, "ORDERS TAKE THEIR TURN WITH THE OTHER INSTRUCTIONS (INSTRUCTIONS PAGE: THE ORDER OF WORK). THE SWITCHES FOR WHAT THE 8-BALL CRAFTS FOR THEM ARE ON THE RIGHT.", UITheme.TEXT_DIM)


## Beside the filter editor: every filter, who uses it and what it says.
func _filters_side() -> void:
	var G := GameState
	var kit := _right
	kit.header("Your filters", UITheme.ACCENT, "icon_crate", "what decides which parts come home")
	for src in G.LOOT_SOURCES:
		_small(kit, "%s: %s" % [String(G.LOOT_SOURCE_NAMES[src]), String(G.filter_for(src).get("name", "?")).to_upper()], UITheme.TEXT).name = "Uses_" + src
	var own := 0
	for g in G.goals():
		var fn := String((g.get("set", {}) as Dictionary).get("filter", ""))
		if fn != "":
			own += 1
			_small(kit, "%s: %s" % [G.goal_label(g).to_upper(), fn.to_upper()], UITheme.TEXT)
	if own == 0:
		_small(kit, "NO INSTRUCTION HAS A FILTER OF ITS OWN (SET ONE WITH LOOT: ON AN INSTRUCTION'S CARD).", UITheme.TEXT_DIM)
	for f in G.all_filters():
		kit.sep()
		_small(kit, String(f.get("name", "")).to_upper(), UITheme.ACCENT)
		var t := _small(kit, LootRules.filter_text(f).to_upper(), UITheme.TEXT_DIM)
		t.add_theme_font_size_override("font_size", 13)
	kit.sep()
	_small(kit, "THE SAME EDITOR IS ON THE LOADOUT TAB (LOOT FILTER), BESIDE YOUR STASH.", UITheme.TEXT_DIM)


# ======================================================================= small builders
func _btn(t: String, nm: String, cb: Callable, w := 0.0, on := false, toggle := false) -> Button:
	var b := UITheme.button(t)
	b.name = nm
	b.custom_minimum_size = Vector2(w, 30)
	b.add_theme_font_size_override("font_size", SMALL)
	b.clip_text = w > 0.0                     # (a button sized by its text keeps it)
	if toggle:
		b.toggle_mode = true
		b.set_pressed_no_signal(on)
	b.pressed.connect(func():
		Sfx.play("ui_click", -8.0)
		cb.call())
	return b


## A switch row: a label (wrapping) and an ON/OFF button.
func _switch(kit: PanelKit, row_name: String, text: String, on: bool, cb: Callable, tip := "") -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = row_name
	row.add_theme_constant_override("separation", 4)
	kit.add_child(row)
	var l := UITheme.label(text, 15, UITheme.TEXT if on else UITheme.TEXT_DIM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.tooltip_text = tip
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(l)
	var b := _btn("ON" if on else "OFF", row_name + "Toggle", cb, 64, on, true)
	b.tooltip_text = tip
	row.add_child(b)
	return row


## A row of choices, one pressed: [[value, label, tip?], ...].
func _choices(kit: PanelKit, row_name: String, prefix: String, opts: Array, cur: String, cb: Callable) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.name = row_name
	flow.add_theme_constant_override("h_separation", 3)
	flow.add_theme_constant_override("v_separation", 3)
	kit.add_child(flow)
	for o in opts:
		var v := String(o[0])
		var b := _btn(String(o[1]), prefix + v, cb.bind(v), 0, v == cur, true)
		if o.size() > 2:
			b.tooltip_text = String(o[2])
		flow.add_child(b)
	return flow


## A note in the tab's smaller print.
func _small(kit: PanelKit, t: String, color: Color = UITheme.TEXT_DIM) -> Label:
	var l := kit.note(t, color)
	l.add_theme_font_size_override("font_size", 15)
	return l


func _option(nm: String, items: Array, selected: int, cb: Callable) -> OptionButton:
	var ob := OptionButton.new()
	ob.name = nm
	ob.focus_mode = Control.FOCUS_NONE
	ob.clip_text = true
	ob.fit_to_longest_item = false
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.add_theme_font_size_override("font_size", SMALL)
	for it in items:
		ob.add_item(String(it).to_upper())
	ob.select(clampi(selected, 0, maxi(0, items.size() - 1)))
	ob.item_selected.connect(cb)
	return ob


# ======================================================================= left: the goal lists
func _goals_side() -> void:
	var G := GameState
	var kit := _left
	if G.eightball.is_empty():
		kit.header("Automation", UITheme.ACCENT, "icon_shoggoth", "goals for the 8-Ball and the crew")
		_small(kit, "THE MAGIC 8-BALL WORKS LISTS OF GOALS FOR YOU: REPUTATION, OPENING MAPS, MATERIALS, EXOTICS, CONTRACTS, THREAT, SPRINKLES AND BUILDS FROM THE SHOWROOM. IT RUNS THE PIG WITH THE SHOGGOTH DRIVING, AND SENDS THE CREW OUT FOR THEIR OWN LIST. NO FEE; THE SHOGGOTH TAKES ITS 1 CUT OF MEAT IN %d." % int(round(1.0 / Balance.REMOTE_TAX)), UITheme.TEXT)
		var hb := kit.action("HIRE THE MAGIC 8-BALL", {}, func():
			G.hire_eightball()
			Sfx.play("buy", -6.0), true, "icon_shoggoth")
		hb.name = "HireEightBall"
		return
	# the 8-Ball: on/off and what it does next
	var on := G.eightball_on()
	_switch(kit, "EightBall", "MAGIC 8-BALL [B]", on, func(): G.set_eightball(not G.eightball_on()),
		"On: Shoggoth runs one after another for its list (B does the same anywhere).")
	var en := G.eightball_next()
	var p: Dictionary = en["plan"]
	var nxt := _small(kit, ("NEXT: %s. %s." % [String(WorldDB.DESTINATIONS.get(en["dest"], {}).get("name", "?")).to_upper(), String(en["reason"]).to_upper()]) if not p.is_empty() or not en["goal"].is_empty()
		else "NEXT: NOTHING. " + String(en["reason"]).to_upper() + ".", UITheme.ACCENT if on else UITheme.TEXT)
	nxt.name = "EightBallNext"
	var cf := bool(G.eightball.get("crew_farm", false))
	if not cf:
		_small(kit, "THE CREW: CREW FARMS IS OFF (RIGHT: CREW).", UITheme.TEXT_DIM).name = "CrewNext"
	else:
		var lines := []
		for e in G.crew:                             # v0.9.11: each cat works its own list
			var cp := G.crew_plan(int(e["id"]))
			lines.append("%s: %s, %s" % [String(e["name"]).to_upper(), String(WorldDB.DESTINATIONS.get(cp.get("dest", ""), {}).get("name", "STAYING HOME")).to_upper(),
				String(cp.get("why", "nothing to do")).to_upper()])
		_small(kit, ("THE CREW: " + ". ".join(PackedStringArray(lines)) + ".") if not lines.is_empty() else "THE CREW: NO CATS YET.", UITheme.TEXT).name = "CrewNext"
	# which list (v0.9.11: the 8-Ball's and one for every cat)
	if G.is_cat_list(which) and G.goal_lists().find(which) < 0:
		which = "eb"
	var tabs := HBoxContainer.new()
	tabs.name = "ListTabs"
	tabs.add_theme_constant_override("separation", 4)
	kit.add_child(tabs)
	for w in G.goal_lists():
		var n := G.goal_list(w).size()
		var e := G.find_crew(G.list_cat(w)) if G.is_cat_list(w) else {}
		var nm := "8-BALL" if w == "eb" else (String(e["name"]).to_upper() if not e.is_empty() else "THE CREW")
		var b := _btn("%s (%d)" % [nm, n], "List_" + w.replace(":", "_"), show_list.bind(w), 0, which == w, true)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.tooltip_text = "The 8-Ball's list: its runs work it." if w == "eb" else ("%s's list: its trips work it." % String(e.get("name", "The crew")))
		tabs.add_child(b)
	var list := G.goal_list(which)
	_small(kit, ("ROUND IN TURN, A GOAL A RUN (A DEATH PASSES THE TURN TOO). A GOAL THAT CAN'T MOVE NOW IS SKIPPED. 2 RUNS IN A ROW THAT DON'T MOVE IT PAUSE IT FOR %d MINUTES; 2 DEATHS IN A ROW LOWER ITS THREAT BY 1." % int(Balance.GOAL_PAUSE / 60.0)) if which == "eb"
		else "THE CREW'S ONE LIST: EVERY CAT'S TRIPS WORK IT, ROUND IN TURN (WITH CREW FARMS ON). PIN A GOAL TO ONE CAT AND ONLY THAT CAT WORKS IT. 2 TRIPS IN A ROW THAT GO WRONG PAUSE A GOAL. TRIPS DON'T RAISE YOUR BEST THREAT.", UITheme.TEXT_DIM)
	if list.is_empty():
		var e := String(G.eightball.get("idle", "help")) if which == "eb" else String(G.eightball.get("crew_idle", "help"))
		_small(kit, "EMPTY. %s" % _idle_text(which, e), UITheme.TEXT_DIM)
	var active: Dictionary = en["goal"] if which == "eb" else G.active_goal(which)
	for i in list.size():
		_goal_card(kit, i, list[i], active)
	kit.sep()
	_add_form(kit)


func _idle_text(w: String, mode: String) -> String:
	if mode == "stop":
		return ("THE 8-BALL STOPS" if w == "eb" else "THE CATS STAY HOME") + " (RIGHT: %s)." % ("RUNS" if w == "eb" else "CREW")
	if w == "eb":
		return "IT FARMS THE CREW'S UNMET ORDERS, OTHERWISE WHERE REPUTATION IS LOWEST (RIGHT: RUNS)."
	return "IT HELPS THE 8-BALL WITH ITS GOAL, OTHERWISE WHERE REPUTATION IS LOWEST (RIGHT: CREW)."


func _goal_color(g: Dictionary) -> Color:
	match GameState.goal_kind(g):
		"gear":
			return BuildAds.arch_color(BuildAds.get_ad(String(g.get("ad", ""))).get("arch", ""))
		"rep", "favor", "contract":
			var f := String(g.get("fac", ""))
			return Color(WorldDB.FACTIONS[f]["color"]) if WorldDB.FACTIONS.has(f) else UITheme.ACCENT
		"exo", "bp", "exo_all":
			return Color(ItemDB.EXOTIC_COLOR)
		"exomat":
			return Color(String(ExoticDB.MATERIALS.get(String(g.get("mat", "")), {}).get("color", "ff5ac8")))
		"cash":
			return UITheme.CASH
		"shards":
			return UITheme.SHARDS
		"still":
			return FuelDB.color_of(String(g.get("fuel", "")))
		"threat":
			return UITheme.HOT
	return UITheme.ACCENT


func _goal_card(kit: PanelKit, i: int, g: Dictionary, active: Dictionary) -> void:
	var G := GameState
	var list := G.goal_list(which)
	var paused := G.goal_paused(g)
	var status := G.goal_status(g, which)
	var is_active := is_same(active, g)
	var box := VBoxContainer.new()
	box.name = "goal_%d" % i
	box.add_theme_constant_override("separation", 2)
	kit.add_child(box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	box.add_child(row)
	var col := _goal_color(g)
	var l := UITheme.label("%s%d. %s" % ["▶ " if is_active else "", i + 1, G.goal_label(g).to_upper()], 15, col if not paused else UITheme.TEXT_DIM)
	l.name = "GoalLabel"
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(l)
	var up := _btn("▲", "GoalUp", func(): G.move_goal_at(i, -1, which), 30)
	up.disabled = i == 0
	up.tooltip_text = "Move it up the list."
	row.add_child(up)
	var dn := _btn("▼", "GoalDown", func(): G.move_goal_at(i, 1, which), 30)
	dn.disabled = i == list.size() - 1
	dn.tooltip_text = "Move it down the list."
	row.add_child(dn)
	var sw := _btn("<>", "GoalSwap", func(): G.swap_goal_list(i, which), 34)
	sw.disabled = G.goal_lists().size() < 2 or (which == "eb" and not G.crew_can(G.goal_kind(g)))
	sw.tooltip_text = "Hand it to the next list (the 8-Ball's, then each cat's)."
	row.add_child(sw)
	var held := bool(g.get("hold", false)) or paused
	var hb := _btn("GO" if held else "II", "GoalHold", func(): G.hold_goal_at(i, not held, which), 42)
	hb.tooltip_text = "Resume it now (a pause after failures and a threat cut after deaths end too)." if held else "Pause it: the list skips it until you resume it."
	row.add_child(hb)
	var xb := _btn("X", "GoalX", func(): G.remove_goal_at(i, which), 30)
	xb.tooltip_text = "Take it off the list."
	row.add_child(xb)
	var st := UITheme.label(status.to_upper(), 13, UITheme.BAD if paused or status.begins_with("waiting") else (UITheme.TEXT if is_active else UITheme.TEXT_DIM))
	st.name = "GoalStatus"
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(st)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 4)
	box.add_child(row2)
	var pb := PixelBar.new()
	pb.custom_minimum_size = Vector2(0, 10)
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pb.fill_color = col
	pb.set_values(G.goal_progress(g), 1.0)
	row2.add_child(pb)
	var adj := G.goal_adj(g)
	if adj > 0:
		var al := UITheme.label("THREAT -%d" % adj, 13, UITheme.BAD)
		al.tooltip_text = "After deaths in a row its runs start and start the truck this much lower, until the kit's power is up %d%%." % int(round((Balance.GOAL_RESUME_POWER - 1.0) * 100.0))
		al.mouse_filter = Control.MOUSE_FILTER_PASS
		row2.add_child(al)
	var bb := _btn("BUDGET: " + G.goal_budget_text(g).to_upper(), "GoalBudget", func(): G.cycle_goal_budget(i, which), 0)
	bb.tooltip_text = "How long it works this goal: until it's done, a number of runs (trips for the crew), minutes of runs, or (a build) until every part it wears is at your top tier. Press to go round them."
	row2.add_child(bb)
	if G.goal_kind(g) == "gear":
		# (v0.9.17's FOR: label went in v0.9.29: cats wear no parts, so every build is yours)
		if which == "eb" and int(g.get("for", 0)) == 0:        # v0.9.38: the one build the 8-Ball dresses you for
			var worn := G.is_wear_order(g)
			var hold := {}                               # (the button, for its own handler)
			var wb := _btn("MINE: ON" if worn else "MINE", "GoalWear", func():
				# v0.9.84: marking a build that would change the kit shows what would change and asks first
				var b: Button = hold["b"]
				var would: Array = [] if G.is_wear_order(g) else G.my_build_would_change(String(g["ad"]))
				if not would.is_empty() and not b.has_meta("armed"):
					b.set_meta("armed", true)
					b.set_pressed_no_signal(false)
					b.text = "PUT ON %d PART%s? CLICK AGAIN" % [would.size(), "" if would.size() == 1 else "S"]
					b.add_theme_color_override("font_color", UITheme.HOT)
					G.notify.emit("Marking it as MY BUILD puts on: %s. Click MINE again to go ahead (UNDO is on the Loadout tab)." % ", ".join(PackedStringArray(would)), UITheme.HOT)
					return
				G.set_wear("" if G.is_wear_order(g) else String(g["ad"]))
				Sfx.play("ui_click", -8.0), 0, worn, true)
			hold["b"] = wb
			wb.tooltip_text = "MY BUILD: the one build that is yours. The 8-Ball's runs go for it, the hands raise and dress you by it (as far as HANDS allows, below and on the Loadout tab), and EQUIP BEST puts it on. The other builds on the list are a wish list: their pieces are kept when they drop."
			row2.add_child(wb)
		var see := _btn("AD", "GoalAd", func():
			if hub:
				hub.showroom_ad(String(g["ad"])), 40)
		see.tooltip_text = "See the ad in the Showroom."
		row2.add_child(see)
		var gad := BuildAds.get_ad(String(g["ad"]))            # v0.9.7: CRAFT WHAT I CAN, from the list too
		var gfor := int(g.get("for", 0))
		var n_craft := G.craft_for_ad_steps(gad, gfor)
		var cr := _btn("CRAFT (%d)" % n_craft if n_craft > 0 else "CRAFT", "GoalCraft", func():
			var made := G.craft_for_ad(gad, gfor)
			Sfx.play("craft" if not made.is_empty() else "ui_click", -6.0)
			G.notify.emit(("Crafted for the %s: %s" % [gad["product"], ", ".join(PackedStringArray(made))]) if not made.is_empty() else "Nothing you can craft for the %s right now" % gad["product"],
				UITheme.GOOD if not made.is_empty() else UITheme.TEXT_DIM), 0)
		cr.disabled = n_craft == 0
		cr.tooltip_text = "CRAFT WHAT I CAN: everything this build still lacks that you can make and afford now (set pieces, lane parts, re-forges, the exotic upgrade, behaviors). Spends freely, no reserve."
		row2.add_child(cr)
		# v0.9.47: STOP WHEN MET or KEEP IMPROVING, and the order's budget
		var keep := bool(g.get("keep", false))
		var kb := _btn("KEEPS IMPROVING" if keep else "STOPS WHEN MET", "GoalKeep", func(): G.set_order_keep(String(g["ad"]), not bool(g.get("keep", false))), 0, keep, true)
		kb.tooltip_text = "STOPS WHEN MET: the order leaves the list when you own its whole kit with everything it asks for. KEEPS IMPROVING: it stays and trades up."
		var row3 := HBoxContainer.new()
		row3.name = "GoalOrderRow"
		row3.add_theme_constant_override("separation", 4)
		row2.get_parent().add_child(row3)
		kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kb.clip_text = true
		row3.add_child(kb)
		var caps: Array = G.ORDER_BUDGETS
		var cap := int(g.get("cash_cap", 0))
		var cb := _btn(("LIMIT %s, SPENT %s" % [UITheme.money(cap), UITheme.money(int(g.get("cash_spent", 0)))]) if cap > 0 else ("NO LIMIT, SPENT %s" % UITheme.money(int(g.get("cash_spent", 0)))), "GoalCash", func():
			G.set_order_cash_cap(String(g["ad"]), caps[(caps.find(int(g.get("cash_cap", 0))) + 1) % caps.size()]), 0)
		cb.tooltip_text = "The most Sprinkles the 8-Ball's crafting may spend on this order. When it is used up it only farms."
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.clip_text = true
		row3.add_child(cb)
	if which == "eb":
		_goal_settings(box, i, g)
	elif G.crew.size() > 0:                      # v0.9.51: the crew's one list; a goal is any cat's or pinned to one
		var ids := [0] + G.crew.map(func(e): return int(e["id"]))
		var pin := int(g.get("pin", 0))
		var pe := G.find_crew(pin)
		var pb2 := _cycle("GoalPin", "PINNED TO %s" % String(pe["name"]).to_upper() if not pe.is_empty() else "ANY CAT WORKS IT", ids, pin if not pe.is_empty() else 0, func(v): G.set_goal_pin(g, int(v)),
			"Who works this goal: any cat with nothing pinned to do, or one cat only. Press to go round the crew.")
		box.add_child(pb2)


## v0.9.48: an instruction's own settings. Each button goes round its choices.
const WHENS := [[], [{"k": "cash", "op": "<", "v": 100000}], [{"k": "cash", "op": "<", "v": 1000000}], [{"k": "cash", "op": ">", "v": 1000000}], [{"k": "cash", "op": ">", "v": 10000000}],
	[{"k": "stash", "op": "<", "v": 100}], [{"k": "stash", "op": "<", "v": 200}], [{"k": "power", "op": ">", "v": 0}], [{"k": "after", "v": ""}]]


func _cycle(nm: String, text: String, opts: Array, cur, cb: Callable, tip: String) -> Button:
	var b := _btn(text, nm, func(): cb.call(opts[(maxi(0, opts.find(cur)) + 1) % opts.size()]), 0)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = true
	b.tooltip_text = tip
	return b


func _goal_settings(box: VBoxContainer, i: int, g: Dictionary) -> void:
	var G := GameState
	var st: Dictionary = g.get("set", {})
	var ra := HBoxContainer.new()
	ra.name = "GoalSetRow"
	ra.add_theme_constant_override("separation", 3)
	box.add_child(ra)
	var top := G.start_dial_max(G.destination)
	var s_cur := str(st.get("start", ""))
	var s_opts := ["", "high", "comfort"] + [5, 10, 15, 20, 30, 40].filter(func(n): return n <= maxi(5, top)).map(func(n): return str(n))
	ra.add_child(_cycle("SetStart", "START: " + ("PLAN" if s_cur == "" else s_cur.to_upper()), s_opts, s_cur, func(v): G.set_goal_setting(g, "start", v),
		"Where this instruction's runs start. PLAN: where the build you wear lasts. HIGH: as high as the map's dial goes, whatever you wear. COMFORT: two under what your kit holds. Or a threat (capped by the dial)."))
	var t_cur := int(st.get("truck", -2))
	var t_txt := "SAME" if t_cur == -2 else ("AUTO" if t_cur == -1 else ("WHEN HURT" if t_cur == 0 else "AT %d" % t_cur))
	ra.add_child(_cycle("SetTruck", "TRUCK: " + t_txt, [-2, -1, 0, 10, 20, 30, 40, 50], t_cur, func(v): G.set_goal_setting(g, "truck", v),
		"When this instruction's runs call the truck. SAME: the Shoggoth's setting. AUTO, only WHEN HURT, or at a threat."))
	var w := int(g.get("weight", 1))
	var wb := _cycle("SetWeight", "x%d" % w, [1, 2, 3, 5], w, func(v): G.set_goal_weight(g, v), "Its weight: how many turns in a row it takes when the list goes IN TURN.")
	wb.size_flags_horizontal = Control.SIZE_SHRINK_END
	wb.custom_minimum_size.x = 40
	ra.add_child(wb)
	var rb := HBoxContainer.new()
	rb.name = "GoalSetRow2"
	rb.add_theme_constant_override("separation", 3)
	box.add_child(rb)
	var los := ["", G.AUTO_KIT] + G.loadouts.map(func(l): return str(l.get("name", "")))
	var l_cur := str(st.get("loadout", ""))
	rb.add_child(_cycle("SetLoadout", "KIT: " + ("AS WORN" if l_cur == "" else l_cur.to_upper()), los, l_cur, func(v): G.set_goal_setting(g, "loadout", v),
		"What to wear for this instruction's runs; what you wore before goes back on after. AUTO: the strongest kit you own, and the fuels that do most to what grows fastest on the map. Or a saved loadout. Not used while a build is marked WEAR."))
	var fls := [""] + G.all_filters().map(func(f): return str(f.get("name", "")))
	var f_cur := str(st.get("filter", ""))
	rb.add_child(_cycle("SetFilter", "LOOT: " + ("SAME" if f_cur == "" else f_cur.to_upper()), fls, f_cur, func(v): G.set_goal_setting(g, "filter", v),
		"The loot filter this instruction's runs use. SAME: the one set for the 8-Ball's runs on the Loadout tab."))
	# v0.9.51: a feast and a targeted pick of its own
	var rc := HBoxContainer.new()
	rc.name = "GoalSetRow3"
	rc.add_theme_constant_override("separation", 3)
	box.add_child(rc)
	var fe_cur := str(st.get("feast", ""))
	rc.add_child(_cycle("SetFeast", "FEAST: " + ("NONE" if fe_cur == "" else str(WorldDB.FEASTS[fe_cur]["name"]).to_upper()), [""] + WorldDB.FEAST_ORDER, fe_cur, func(v): G.set_goal_setting(g, "feast", v),
		"A feast cooked before each of this instruction's runs, when you have the cut and ingredients."))
	var pk_cur := str(st.get("pick", ""))
	rc.add_child(_cycle("SetPick", "PICK: " + ("NONE" if pk_cur == "" else str(ItemDB.SLOT_NAMES.get(pk_cur, pk_cur)).to_upper()), [""] + ItemDB.SLOTS, pk_cur, func(v): G.set_goal_setting(g, "pick", v),
		"The targeted-loot pick bought where this instruction fights (%d favor with the place's faction), unless that slot is today's featured one there." % EndgameDB.TARGET_PICK_SHARDS))
	# ONLY WHEN (v0.9.51: materials too; a list, not a button to go round)
	var whs: Array = WHENS.map(func(c): return c.duplicate(true))
	whs[7][0]["v"] = int(ceil(float(G.kit_factors(G.compute_loadout())["sheet"]) * 1.25))      # (v0.9.86: the sheet's own power, as before the score)
	var prev: Dictionary = G.goals()[i - 1] if i > 0 else {}
	if prev.is_empty():
		whs.pop_back()
	else:
		whs[8][0]["v"] = G._goal_key(prev)
	for m in WorldDB.MAT_ORDER:
		whs.append([{"k": "mat:" + m, "op": "<", "v": int(G.mat_cap() * 0.25)}])
		whs.append([{"k": "mat:" + m, "op": ">", "v": int(G.mat_cap() * 0.75)}])
	var cur_w: Array = g.get("when", [])
	var at := 0
	for k in whs.size():
		if not cur_w.is_empty() and not (whs[k] as Array).is_empty() and str(whs[k][0]["k"]) == str(cur_w[0]["k"]) and str(whs[k][0].get("op", "")) == str(cur_w[0].get("op", "")) and (str(cur_w[0]["k"]) in ["after", "power"] or str(cur_w[0]["k"]).begins_with("mat:") or float(whs[k][0]["v"]) == float(cur_w[0]["v"])):
			at = k
	if not cur_w.is_empty() and at > 0:
		whs[at] = cur_w                              # (show the amount it was set with)
	var names := whs.map(func(c): return "ONLY WHEN: " + ("ALWAYS" if (c as Array).is_empty() else G._when_text(c[0]).to_upper()))
	var ob := _option("SetWhen", names, at, func(idx): G.set_goal_when(g, whs[idx]))
	ob.tooltip_text = "A condition it waits for: Sprinkles, the stash or a material under or over an amount, kit power a quarter above today's, or the instruction above it finished."
	box.add_child(ob)


# ----------------------------------------------------------------------- ADD GOAL
## v0.9.24 (the deep dive's G4): six kinds you add; the rest (favor, a still, materials, exotic materials,
## Shards, one exotic, a blueprint, contracts) stay as steps the planner takes on the way to these.
const ADD_KINDS := ["gear", "farm", "hunt", "key", "rep", "unlock", "threat", "exo_all", "cash", "mats", "favor", "still", "exomat", "exo", "bp", "contract"]      # v0.9.48: every kind


func _add_form(kit: PanelKit) -> void:
	var G := GameState
	_small(kit, "ADD A GOAL TO %s LIST" % G.list_name(which).to_upper(), UITheme.ACCENT)
	var kinds := ADD_KINDS.filter(func(k): return which == "eb" or G.crew_can(k))
	var names := kinds.map(func(k): return "A build (from the Showroom)" if k == "gear" else String(G.GOAL_KIND_NAMES[k]))
	if not kinds.has(_form["kind"]):
		_form["kind"] = "gear"
	kit.add_child(_option("GoalKind", names, kinds.find(_form["kind"]), func(idx):
		_form["kind"] = kinds[idx]
		_rebuild()))
	var row := HBoxContainer.new()
	row.name = "GoalTarget"
	row.add_theme_constant_override("separation", 4)
	kit.add_child(row)
	var facs: Array = WorldDB.FACTION_ORDER
	match String(_form["kind"]):
		"rep":
			var opts := [""] + facs
			row.add_child(_option("GoalFac", opts.map(func(f): return "every open faction" if f == "" else String(WorldDB.FACTIONS[f]["name"])), opts.find(_form["fac"]), func(idx): _form["fac"] = opts[idx]))
			var lv := range(1, Balance.REP_LEVELS.size() + 1)
			row.add_child(_option("GoalLevel", lv.map(func(n): return "level %d" % n), int(_form["level"]) - 1, func(idx): _form["level"] = idx + 1))
		"favor":
			if String(_form["fac"]) == "":
				_form["fac"] = facs[0]
			row.add_child(_option("GoalFac", facs.map(func(f): return String(WorldDB.FACTIONS[f]["name"])), facs.find(_form["fac"]), func(idx): _form["fac"] = facs[idx]))
			var am := [50, 100, 200, 500, 1000]
			row.add_child(_option("GoalAmount", am.map(func(n): return "%d favor" % n), maxi(0, am.find(int(_form["amount"]))), func(idx): _form["amount"] = am[idx]))
		"unlock":
			var opts := [""] + WorldDB.DEST_ORDER.filter(func(d): return not G.dest_unlocked(d))
			row.add_child(_option("GoalDest", opts.map(func(d): return "every map" if d == "" else String(WorldDB.DESTINATIONS[d]["name"])), maxi(0, opts.find(_form["dest"])), func(idx): _form["dest"] = opts[idx]))
		"mats":
			var ms: Array = WorldDB.MAT_ORDER
			row.add_child(_option("GoalMat", ms.map(func(m): return String(WorldDB.MATERIALS[m]["name"])), maxi(0, ms.find(_form["mat"])), func(idx): _form["mat"] = ms[idx]))
			var am := [1000, 5000, 10000, 25000, 50000, 100000].filter(func(n): return n <= G.mat_cap())
			if am.is_empty():
				am = [G.mat_cap()]
			row.add_child(_option("GoalAmount", am.map(func(n): return UITheme.grouped(n)), maxi(0, am.find(int(_form["amount"]))), func(idx): _form["amount"] = am[idx]))
			if not am.has(int(_form["amount"])):
				_form["amount"] = am[0]
		"still":                                          # v0.9.6: a new fuel's still
			var sf: Array = FuelDB.ORDER.filter(func(f): return not G.fuel_built(f) and not (FuelDB.FUELS[f].get("blueprint", {}) as Dictionary).is_empty())
			if sf.is_empty():
				_small(kit, "EVERY FUEL'S STILL IS BUILT.", UITheme.GOOD)
				return
			if not sf.has(String(_form["sfuel"])):
				_form["sfuel"] = sf[0]
			row.add_child(_option("GoalFuel", sf.map(func(f): return "%s (%s)" % [FuelDB.FUELS[f]["name"], WorldDB.DESTINATIONS[FuelDB.FUELS[f]["blueprint"]["dest"]]["name"]]),
				sf.find(_form["sfuel"]), func(idx):
					_form["sfuel"] = sf[idx]
					_rebuild()))
			var sbp: Dictionary = FuelDB.FUELS[_form["sfuel"]]["blueprint"]
			_small(kit, "%s: ITS BLUEPRINT COMES FROM REACHING THREAT %d AT %s AND GETTING OUT%s; THEN THE HANDS BUILD THE STILL (OPENING A PLOT IF THE YARD IS FULL)." % [
				String(FuelDB.FUELS[_form["sfuel"]]["name"]).to_upper(), int(sbp["threat"]), String(WorldDB.DESTINATIONS[sbp["dest"]]["name"]).to_upper(),
				" (BLUEPRINT OWNED)" if G.still_blueprints.has(_form["sfuel"]) else ""], UITheme.TEXT_DIM)
		"shards":                                         # v0.9.6
			var sam := [30, 100, 250, 500, 1000]
			row.add_child(_option("GoalAmount", sam.map(func(n): return "%d shards" % n), maxi(0, sam.find(int(_form["shards"]))), func(idx): _form["shards"] = sam[idx]))
			_small(kit, "HAVE %d. THE HANDS BREAK DOWN SPARE SET PIECES (A COPY OF ONE YOU HAVE AS GOOD OR BETTER, THAT NOBODY WEARS, NO ORDER OR LOADOUT WANTS AND ISN'T LOCKED), THEN FARM ELITES FOR MORE." % G.shards, UITheme.TEXT_DIM)
		"exomat":                                         # v0.9.6: stockpile an exotic material
			var xs: Array = ExoticDB.MAT_ORDER
			if not xs.has(String(_form["xmat"])):
				_form["xmat"] = xs[0]
			row.add_child(_option("GoalExoMat", xs.map(func(m): return "%s (%s)" % [ExoticDB.MATERIALS[m]["name"], WorldDB.DESTINATIONS[ExoticDB.MATERIALS[m]["dest"]]["name"]]),
				xs.find(_form["xmat"]), func(idx):
					_form["xmat"] = xs[idx]
					_rebuild()))
			var xam := [24, 50, 100, 250, 500, 1000]
			row.add_child(_option("GoalAmount", xam.map(func(n): return "%d" % n), maxi(0, xam.find(int(_form["xamount"]))), func(idx): _form["xamount"] = xam[idx]))
			var xm: Dictionary = ExoticDB.MATERIALS[_form["xmat"]]
			_small(kit, "%s DROPS AT %s FROM THREAT %d (MORE A DROP THE DEEPER YOU START), AND ITS BOSS DROPS A PILE. HAVE %d. AN EXOTIC PART TAKES %d." % [
				String(xm["name"]).to_upper(), String(WorldDB.DESTINATIONS[xm["dest"]]["name"]).to_upper(), ExoticDB.DROP_FROM, int(G.exo_mats.get(_form["xmat"], 0)),
				int(ExoticDB.RANK_MAT[3])], Color(String(xm["color"])))
		"exo_all":                                        # v0.9.18
			var nx := G.next_exotic_to_make()
			var owned := G._exo_owned_ids().size()
			if nx == "":
				_small(kit, "YOU OWN ONE OF EVERY EXOTIC ALREADY.", UITheme.TEXT_DIM)
			else:
				_small(kit, "ONE OF EVERY EXOTIC, START TO FINISH (%d OF %d OWNED): THE NEAREST TO CRAFTED FIRST, EXOTICS FOR THE FUELS YOU AND THE CREW HAVE LOADED BEFORE THE REST. NEXT: THE %s (REPUTATION, FAVOR, BLUEPRINT, MATERIALS, THEN THE CRAFT)." % [
					owned, ExoticDB.all_ids().size(), String(ExoticDB.get_exotic(nx)["name"]).to_upper()], UITheme.TEXT_DIM)
		"exo", "bp":
			if String(_form["fuel"]) == "" or not FuelDB.FUELS.has(_form["fuel"]):
				_form["fuel"] = String(G.tanks[0]["fuel"]) if not G.tanks.is_empty() and String(G.tanks[0]["fuel"]) != "" else String(FuelDB.ORDER[0])
			var fuels: Array = FuelDB.ORDER.filter(func(f): return ExoticDB.FUEL_WORDS.has(f))
			row.add_child(_option("GoalFuel", fuels.map(func(f): return String(FuelDB.FUELS[f]["name"])), maxi(0, fuels.find(_form["fuel"])), func(idx):
				_form["fuel"] = fuels[idx]
				_rebuild()))
			var slots: Array = ExoticDB.SLOTS
			row.add_child(_option("GoalSlot", slots.map(func(s): return String(ItemDB.SLOT_NAMES.get(s, s))), maxi(0, slots.find(_form["slot"])), func(idx):
				_form["slot"] = slots[idx]
				_rebuild()))
			var x := ExoticDB.get_exotic(ExoticDB.id_for(String(_form["fuel"]), String(_form["slot"])))   # v0.9.9: one per fuel and slot
			if not x.is_empty():
				_small(kit, "%s (%s, REPUTATION LEVEL %d)%s" % [String(x["name"]).to_upper(), String(WorldDB.FACTIONS[x["faction"]]["name"]).to_upper(), int(ExoticDB.RANK_LEVEL[int(x["rank"])]),
					"  ·  BLUEPRINT OWNED" if G.exotic_blueprints.has(x["id"]) else ""], Color(ItemDB.EXOTIC_COLOR))
		"contract":
			var opts := [""] + facs
			row.add_child(_option("GoalFac", opts.map(func(f): return "every faction" if f == "" else String(WorldDB.FACTIONS[f]["name"])), maxi(0, opts.find(_form["fac"])), func(idx): _form["fac"] = opts[idx]))
			var cn := [1, 3, 5, 10, 0]
			row.add_child(_option("GoalCount", cn.map(func(n): return "keep going" if n == 0 else "%d contract%s" % [n, "" if n == 1 else "s"]), maxi(0, cn.find(int(_form["count"]))), func(idx): _form["count"] = cn[idx]))
		"threat":
			var best := int(G.stats.get("best_threat", 0))
			var steps := [1, 2, 3, 5, 10].map(func(n): return best + n)
			if not steps.has(int(_form["threat"])):
				_form["threat"] = steps[0]
			row.add_child(_option("GoalThreat", steps.map(func(n): return "threat %d" % n), maxi(0, steps.find(int(_form["threat"]))), func(idx): _form["threat"] = steps[idx]))
			var opts := [""] + WorldDB.DEST_ORDER.filter(func(d): return G.dest_unlocked(d))
			row.add_child(_option("GoalDest", opts.map(func(d): return "anywhere" if d == "" else String(WorldDB.DESTINATIONS[d]["name"])), maxi(0, opts.find(_form["dest"])), func(idx): _form["dest"] = opts[idx]))
		"cash":
			var am := [100000, 500000, 1000000, 5000000, 10000000, 50000000]
			row.add_child(_option("GoalAmount", am.map(func(n): return UITheme.money(n)), maxi(0, am.find(int(_form["cash"]))), func(idx): _form["cash"] = am[idx]))
		"farm":
			var fo: Array = WorldDB.DEST_ORDER.filter(func(d): return G.dest_unlocked(d))
			if not fo.has(String(_form["dest"])):
				_form["dest"] = G.destination if fo.has(G.destination) else (fo[0] if not fo.is_empty() else "")
			row.add_child(_option("GoalDest", fo.map(func(d): return String(WorldDB.DESTINATIONS[d]["name"])), maxi(0, fo.find(_form["dest"])), func(idx): _form["dest"] = fo[idx]))
			var rn := [0, 5, 10, 25, 50]
			row.add_child(_option("GoalRuns", rn.map(func(n): return "until told" if n == 0 else "%d runs" % n), maxi(0, rn.find(int(_form.get("runs", 0)))), func(idx): _form["runs"] = rn[idx]))
			_small(kit, "RUNS AT THAT MAP, NOTHING ELSE. SET ITS START, TRUCK CALL, KIT AND LOOT FILTER ON ITS CARD ONCE IT IS ON THE LIST.", UITheme.TEXT_DIM)
		"hunt":
			var hf: Array = G.all_filters()
			var fi := clampi(int(_form.get("hfilter", 0)), 0, hf.size() - 1)
			var rules: Array = LootRules.rules_of(hf[fi]).filter(func(r): return not (r.get("conds", []) as Array).is_empty())
			row.add_child(_option("HuntFilter", hf.map(func(f): return String(f.get("name", ""))), fi, func(idx):
				_form["hfilter"] = idx
				_form["hrule"] = 0
				_rebuild()))
			var hn := [1, 2, 3, 5, 10, 25]
			row.add_child(_option("GoalCount", hn.map(func(n): return "%d part%s" % [n, "" if n == 1 else "s"]), maxi(0, hn.find(int(_form.get("hcount", 1)))), func(idx): _form["hcount"] = hn[idx]))
			if rules.is_empty():
				_small(kit, "THAT FILTER HAS NO RULE WITH A CONDITION. WRITE ONE ON THE LOADOUT TAB (LOOT FILTER), THEN HUNT FOR WHAT IT MATCHES.", UITheme.BAD)
				return
			var ri := clampi(int(_form.get("hrule", 0)), 0, rules.size() - 1)
			kit.add_child(_option("HuntRule", rules.map(func(r): return LootRules.rule_text(r).substr(0, 60)), ri, func(idx): _form["hrule"] = idx))
			_form["hconds"] = rules[ri]["conds"]
			_small(kit, "RUNS YOUR DEEPEST MAP UNTIL THAT MANY PARTS THE RULE MATCHES HAVE COME HOME AND BEEN KEPT.", UITheme.TEXT_DIM)
		"key":
			var ks: Array = ItemDB.KEYSTONES.keys()
			if not ks.has(String(_form.get("key", ""))):
				_form["key"] = ks[0]
			row.add_child(_option("GoalKey", ks.map(func(k): return "%s (%s)" % [ItemDB.KEYSTONES[k]["name"], ItemDB.SLOT_NAMES.get(ItemDB.KEYSTONES[k]["slot"], "")]), ks.find(_form["key"]), func(idx): _form["key"] = ks[idx]))
		"gear":
			_small(kit, "BUILDS ARE ORDERED IN THE SHOWROOM: PICK AN AD (OR + CUSTOM ORDER FOR ONE OF YOUR OWN), AND PRESS ORDER. IT GOES ON THE 8-BALL'S LIST. EVERY ORDER KEEPS A LOADOUT OF ITS BEST KIT ON THE LOADOUT TAB.", UITheme.TEXT_DIM)
			var sb := kit.action("ORDER A BUILD IN THE SHOWROOM", {}, func():
				if hub:
					hub.show_tab(hub.TAB_SHOWROOM), true, "icon_flame")
			sb.name = "GoShowroom"
			return
	var add := kit.action("ADD TO %s LIST" % GameState.list_name(which).to_upper(), {}, _add_goal, true)
	add.name = "GoalAdd"
	if which == "eb":
		var fb: Dictionary = G.eightball.get("fallback", {}) if G.eightball.get("fallback", {}) is Dictionary else {}
		var sb2 := _btn("MAKE IT THE STANDING INSTRUCTION" if fb.is_empty() else "STANDING: %s (CLEAR)" % G.goal_label(fb).to_upper(), "GoalFallback", func():
			if not (G.eightball.get("fallback", {}) as Dictionary).is_empty():
				G.set_fallback({})
			elif not G.set_fallback(_form_goal()):
				G.notify.emit("That can't be the standing instruction", UITheme.BAD), 0)
		sb2.tooltip_text = "The standing instruction: what the 8-Ball does when its list is empty or every instruction waits, before FARM REPUTATION or STOP."
		kit.add_child(sb2)


func _form_goal() -> Dictionary:
	var f := _form
	match String(f["kind"]):
		"rep": return {"kind": "rep", "fac": f["fac"], "level": f["level"]}
		"favor": return {"kind": "favor", "fac": f["fac"], "amount": f["amount"]}
		"unlock": return {"kind": "unlock", "dest": f["dest"]}
		"mats": return {"kind": "mats", "mat": f["mat"], "amount": f["amount"]}
		"exomat": return {"kind": "exomat", "mat": f["xmat"], "amount": f["xamount"]}
		"shards": return {"kind": "shards", "amount": f["shards"]}
		"exo_all": return {"kind": "exo_all"}
		"still": return {"kind": "still", "fuel": f["sfuel"]}
		"exo", "bp": return {"kind": f["kind"], "exo": ExoticDB.id_for(String(f["fuel"]), String(f["slot"])), "count": 1}
		"contract": return {"kind": "contract", "fac": f["fac"], "count": f["count"]}
		"threat": return {"kind": "threat", "threat": f["threat"], "dest": f["dest"] if GameState.dest_unlocked(String(f["dest"])) or String(f["dest"]) == "" else ""}
		"cash": return {"kind": "cash", "amount": f["cash"]}
		"farm":
			var fg := {"kind": "farm", "dest": f["dest"]}
			if int(f.get("runs", 0)) > 0:
				fg["budget"] = "runs"
				fg["budget_n"] = int(f["runs"])
			return fg
		"hunt": return {"kind": "hunt", "conds": f.get("hconds", []), "count": f.get("hcount", 1)}
		"key": return {"kind": "key", "key": f.get("key", "")}
	return {}


func _add_goal() -> void:
	if GameState.add_goal(_form_goal(), which):
		Sfx.play("buy", -8.0)
	else:
		GameState.notify.emit("That goal can't go on this list", UITheme.BAD)


# ======================================================================= right: the hands
func _hands_side() -> void:
	var G := GameState
	var kit := _right
	_hands_row(kit)                                   # v0.9.18 (C4): every hand's hire and switch in one row
	# one reserve for everything
	var rrow := HBoxContainer.new()
	rrow.name = "Reserve"
	rrow.add_theme_constant_override("separation", 3)
	kit.add_child(rrow)
	var rl := UITheme.label("THE HANDS KEEP", 15, UITheme.CASH)
	rl.tooltip_text = "One reserve for every hand: the Energy Sprinkles the 8-Ball (crafting, blueprints, the truck engine, tempering), the Overseer and the chef's contracts never spend into (v0.9.24: an amount; it was a share of your cash)."
	rl.mouse_filter = Control.MOUSE_FILTER_PASS
	rrow.add_child(rl)
	for n in Balance.KEEP_AMOUNTS:
		var short := ("◆%dK" % (int(n) / 1000)) if int(n) >= 1000 else ("◆%d" % int(n))
		var b := _btn(short, "keep_%d" % int(n), func(): G.set_keep_cash(int(n)), 0, G.keep_cash == int(n), true)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.tooltip_text = rl.tooltip_text
		rrow.add_child(b)
	if G.saving_for > 0 or not G.hold_mats.is_empty():       # v0.9.38: what the 8-Ball's next step holds back
		var held := []
		if G.saving_for > 0:
			held.append(UITheme.money(float(G.saving_for)))
		for m in G.hold_mats:
			held.append("%d %s" % [int(ceil(float(G.hold_mats[m]))), String(WorldDB.MATERIALS[m]["name"]).to_upper()])
		_small(kit, "HELD FOR THE 8-BALL'S NEXT STEP (THE OVERSEER LEAVES IT): %s." % ", ".join(PackedStringArray(held)), UITheme.CASH).name = "HeldLine"
	if G.eb_armor_floor() > 0:                                # v0.9.77: armor first
		var an: Dictionary = ItemDB.ARMORS[G.eb_armor_next()]
		_small(kit, "ARMOR FIRST: THE 8-BALL BUYS THE %s (%s) BEFORE ITS NEXT RUN ONCE YOU HAVE IT, OUT OF THE HANDS KEEP TOO." % [String(an["name"]).to_upper(), UITheme.money(float(an["cost"]))], UITheme.CASH).name = "ArmorLine"
	_away_card(kit)
	var tabs := HFlowContainer.new()
	tabs.name = "Sections"
	tabs.add_theme_constant_override("h_separation", 3)
	tabs.add_theme_constant_override("v_separation", 3)
	kit.add_child(tabs)
	for s in SECTIONS:
		var b := _btn(String(s[1]), "Section_" + String(s[0]), show_section.bind(String(s[0])), 0, section == s[0], true)
		tabs.add_child(b)
	kit.sep()
	match section:
		"runs": _runs(kit)
		"crew": _crew(kit)
		"workshop": _workshop(kit)
		"kitchen": _kitchen(kit)
		"yard": _yard(kit)
		"log": _log(kit)


## v0.9.18: the HANDS row: the 8-Ball, the chef, the Overseer, the High-Five Machine and the crew, each
## hired or switched here (the Map line, the Kitchen's CHEF panel, the eye and the cat counter still work).
func _hands_row(kit: PanelKit) -> void:
	var G := GameState
	_small(kit, "THE HANDS", UITheme.ACCENT)
	var row := HFlowContainer.new()
	row.name = "Hands"
	row.add_theme_constant_override("h_separation", 3)
	row.add_theme_constant_override("v_separation", 3)
	kit.add_child(row)
	# the 8-Ball
	var eb_hired := not G.eightball.is_empty()
	var eb_cb := func():
		if G.eightball.is_empty():
			G.hire_eightball()
			Sfx.play("buy", -6.0)
		else:
			G.set_eightball(not G.eightball_on())
	var eb := _btn("8-BALL: %s" % ("ON" if G.eightball_on() else ("OFF" if eb_hired else "HIRE")), "Hand_eb", eb_cb, 0, G.eightball_on(), true)
	eb.tooltip_text = "The Magic 8-Ball schedules Shoggoth runs for its goal list and sends the crew. Free. Click: hire it, or switch it on and off."
	row.add_child(eb)
	# the chef
	var ch_cb := func():
		if G.chef.is_empty():
			G.hire_chef()
			Sfx.play("buy", -6.0)
		elif hub:                                   # v0.9.38: hired, the button opens its panel (it did nothing)
			hub.show_tab(hub.TAB_PRODUCTION)
			hub.production_tab.select({"kind": "kitchen"})
	var ch := _btn("CHEF: %s" % ("WORKING" if not G.chef.is_empty() else "HIRE"), "Hand_chef", ch_cb, 0, not G.chef.is_empty(), true)
	ch.tooltip_text = ("Chef %s runs the kitchen for %d%% of meat sales. Click: its mode and parking, in Kitchen > CHEF." % [String(G.chef.get("name", "")), int(round(G.chef_cut() * 100.0))]) if not G.chef.is_empty() \
		else "A chef cat brews, sauces and (in CONTRACTS FIRST) delivers contracts, for %d%% of meat sales. No fee up front. Click to hire one." % int(round(G.chef_cut() * 100.0))
	row.add_child(ch)
	# the Overseer
	var ov_hired := not G.overseer.is_empty()
	var ov_cb := func():
		if G.overseer.is_empty():
			G.hire_overseer()
			Sfx.play("buy", -6.0)
		else:
			G.set_overseer(not G.overseer_on())
	var ov := _btn("OVERSEER: %s" % ("ON" if G.overseer_on() else ("OFF" if ov_hired else "HIRE")), "Hand_overseer", ov_cb, 0, G.overseer_on(), true)
	ov.tooltip_text = "The Overseer buys Production upgrades, cheapest first, within what the hands keep (its groups are under YARD). Free. Click: hire it, or switch it on and off."
	row.add_child(ov)
	# the High-Five Machine
	var built := int(G.upgrades.get("five_machine", 0)) >= 1
	var fm := _btn("HIGH-FIVE MACHINE: %s" % ("ON" if built else "NOT BUILT"), "Hand_five", func(): pass, 0, built, true)
	fm.disabled = true
	fm.tooltip_text = "The High-Five Machine high-fives the cat on the counter by itself, once built (Production > CATS). v0.9.29: it has no off switch; the coats it stops at, set at the counter, are its one setting."
	row.add_child(fm)
	# the crew
	var hc := G.crew_hire_cost()
	var can_cat := not G.cat_queue.is_empty() and G.crew.size() < Balance.CREW_MAX and G.cash >= int(hc.get("cash", 0))
	var cat_cb := func():
		if not G.hire_cat().is_empty():
			Sfx.play("buy", -6.0)
	var cat := _btn(("HIRE A CAT (%s)" % UITheme.money(float(hc.get("cash", 0)))) if G.crew.size() < Balance.CREW_MAX else "CREW: %d / %d" % [G.crew.size(), Balance.CREW_MAX], "Hand_cat", cat_cb)
	cat.disabled = not can_cat
	cat.tooltip_text = "Hires the next cat in the counter's line (%d waiting) into the crew (%d of %d). Each cat works its own goal list." % [G.cat_queue.size(), G.crew.size(), Balance.CREW_MAX]
	row.add_child(cat)
	kit.sep()


## v0.9.38: what the hands did while you weren't touching the Smokehouse (the last stretch that ended at
## a click or a key). Not saved; GOT IT clears it.
func _away_card(kit: PanelKit) -> void:
	var G := GameState
	var a: Dictionary = G.away_last
	if a.is_empty() or int(a.get("runs", 0)) <= 0:
		return
	var box := VBoxContainer.new()
	box.name = "AwayCard"
	box.add_theme_constant_override("separation", 1)
	kit.add_child(box)
	var mins := maxf(0.0, float(a.get("until", G.now())) - float(a.get("since", G.now())))
	var head := HBoxContainer.new()
	box.add_child(head)
	var hl := UITheme.label("WHILE YOU WERE AWAY (%s)" % UITheme.time_text(mins).to_upper(), 15, UITheme.ACCENT)
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hl)
	var ok := _btn("GOT IT", "AwayOk", func():
		G.away_last = {}
		_rebuild(), 70)
	head.add_child(ok)
	var runs := int(a.get("runs", 0))
	var deaths := int(a.get("deaths", 0))
	var lines := ["%d RUN%s, %s." % [runs, "" if runs == 1 else "S", ("%d DEATH%s" % [deaths, "" if deaths == 1 else "S"]) if deaths > 0 else "NO DEATHS"],
		"PARTS: %d KEPT, %d SCRAPPED ON THE WAY HOME, %d CRAFTED." % [int(a.get("kept", 0)), int(a.get("scrapped", 0)), int(a.get("crafted", 0))]]
	var d := int(a.get("cash1", G.cash)) - int(a.get("cash0", G.cash))
	lines.append("ENERGY SPRINKLES: %s%s%s." % ["+" if d >= 0 else "-", UITheme.money(absf(float(d))),
		(" (THE OVERSEER SPENT %s ON %d UPGRADES)" % [UITheme.money(float(int(a.get("bought_cash", 0)))), int(a.get("bought", 0))]) if int(a.get("bought", 0)) > 0 else ""])
	var goals: Array = a.get("goals", [])
	if not goals.is_empty():
		lines.append("FINISHED: %s." % ", ".join(PackedStringArray(goals.map(func(x): return String(x).to_upper()))))
	var waiting := []
	for w in G.goal_lists():
		for g in G.goal_list(w):
			var st := G.goal_status(g, w)
			if G.goal_paused(g) or st.begins_with("waiting"):
				waiting.append("%s (%s)" % [G.goal_label(g).to_upper(), st.to_upper().substr(0, 70)])
	if not waiting.is_empty():
		lines.append("WAITING ON YOU: %s." % "; ".join(PackedStringArray(waiting.slice(0, 3))))
	for ln in lines:
		var l := UITheme.label(String(ln), SMALL, UITheme.TEXT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(l)
	kit.sep()


func _no_eightball(kit: PanelKit) -> bool:
	if GameState.eightball.is_empty():
		_small(kit, "HIRE THE MAGIC 8-BALL (LEFT) FIRST.", UITheme.TEXT_DIM)
		return true
	return false


# ----------------------------------------------------------------------- RUNS
func _runs(kit: PanelKit) -> void:
	var G := GameState
	kit.header("Runs", UITheme.ACCENT, "icon_shoggoth", "the 8-Ball and the Shoggoth")
	# the Shoggoth drives (your runs too); the 8-Ball's runs always have it driving
	var ron := G.remote_on
	var r := _switch(kit, "RemoteRow", "SHOGGOTH REMOTE CONTROL (YOUR RUNS)", ron, func(): G.set_remote(not G.remote_on),
		"Start your own runs with the Shoggoth driving the pig. It eats 1 cut of meat in %d while it drives. The 8-Ball's runs always have it driving; [R] in a run hands the controls back and forth." % int(round(1.0 / Balance.REMOTE_TAX)))
	(r.get_node("RemoteRowToggle") as Button).name = "RemoteToggle"
	var trow := HBoxContainer.new()
	trow.name = "RemoteTruckRow"
	kit.add_child(trow)
	var tl := UITheme.label("TRUCK: " + G.remote_truck_text(G.destination), 15, RunHUD.REMOTE_COLOR)
	tl.name = "RemoteTruck"
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	trow.add_child(tl)
	var ch := G.remote_truck_choices()
	var at := ch.find(G.remote_truck)
	for step in [-1, 1]:
		var sb := _btn("-" if step < 0 else "+", "Truck%s" % ("Minus" if step < 0 else "Plus"), func(): G.cycle_remote_truck(step), 40)
		sb.disabled = (step < 0 and at <= 0) or (step > 0 and at >= ch.size() - 1)
		trow.add_child(sb)
	_small(kit, "THE SHOGGOTH AIMS, BURNS, VENTS AND SWAPS TANKS. IT STARTS THE TRUCK AT THAT THREAT, OR WHEN ANY OF THESE THAT IS ON HAPPENS:", UITheme.TEXT_DIM)
	var calls := RemoteCallRows.new()                    # v0.9.63: four conditions, each on or off (it was one HP number)
	calls.name = "RemoteCalls"
	kit.add_child(calls)
	if _no_eightball(kit):
		return
	var eb := G.eightball
	kit.sep()
	_small(kit, "WHERE ITS RUNS START", UITheme.ACCENT)
	_small(kit, "WHERE THE BUILD YOU WEAR LASTS: %d MINUTES OF THREAT UNDER WHERE THE SHOGGOTH WAS LAST FORCED HOME WITH IT THERE (A BUILD IT HAS NOT FLOWN THERE: THE SHEET'S ESTIMATE), AND NEVER PAST YOUR BEST THERE MINUS %d. 2 DEATHS IN A ROW LOWER A GOAL'S START AND TRUCK BY 1 UNTIL THE KIT'S POWER IS UP %d%%." % [int(round(Balance.EB_HOLD_SECS / 60.0)), int(Balance.START_THREAT_GAP), int(round((Balance.GOAL_RESUME_POWER - 1.0) * 100.0))], UITheme.TEXT)
	_small(kit, "WHEN ITS LIST IS EMPTY (OR EVERY GOAL WAITS)", UITheme.ACCENT)
	_choices(kit, "IdleMode", "idle_", [["help", "FARM REPUTATION", "The turf of the open faction with the lowest reputation. Reputation, favor and exotics are goals you add above."],
		["stop", "STOP", "Switch itself off."]], String(eb.get("idle", "help")), func(v): G.set_eightball_idle(v))
	var ad := G.eightball_ad()
	var o := G.eightball_order()
	var tgt = G._owner_call(int(o.get("for", 0)), func(): return G.ad_target_slot(ad)) if not ad.is_empty() else ""
	tgt = String(tgt) if tgt != null else ""
	var picks := bool(eb.get("picks", true))
	_switch(kit, "EightBallPicks", ("TARGETED LOOT: BUYS THE %s PICK (%d FAVOR WITH THE PLACE'S FACTION) WHERE IT FIGHTS FOR A BUILD" % [String(ItemDB.SLOT_NAMES[tgt]).to_upper(), EndgameDB.TARGET_PICK_SHARDS]) if tgt != ""
		else "TARGETED LOOT PICKS FOR ITS BUILDS (%d FAVOR WITH THE PLACE'S FACTION)" % EndgameDB.TARGET_PICK_SHARDS, picks, func(): G.set_eightball_picks(not bool(G.eightball.get("picks", true))),
		"On: on a run for a build it buys the targeted-loot pick for the slot the build needs (unless it's today's featured slot there already). Picks bought: %d." % int(eb.get("bought", 0)))
	var gw := bool(eb.get("gauntlet", false))
	_switch(kit, "EightBallGauntlet", "THE WEEKLY GAUNTLET: ITS FIRST RUN EACH WEEK" + ("" if G.can_run_gauntlet() else " (REACH THREAT %d FIRST)" % EndgameDB.GAUNTLET_START_THREAT), gw,
		func(): G.set_eightball_gauntlet(not bool(G.eightball.get("gauntlet", false))), "On: once a week, the 8-Ball's first run is this week's Gauntlet (your score goes on the board).")
	# v0.9.38: the wait, and when it stops
	_small(kit, "WAIT BEFORE A RUN (IT ALSO WAITS WHILE YOU TYPE OR HAVE A LIST OPEN; HOLD 8-BALL, TOP OF THE SCREEN, HOLDS IT; FIGHT IS GO NOW)", UITheme.TEXT_DIM)
	_choices(kit, "EbDelay", "delay_", G.EB_DELAYS.map(func(d): return [str(d), "%d S" % d]), str(int(eb.get("delay", 8))), func(v: String): G.set_eightball_opt("delay", int(v)))
	_switch(kit, "EbStopAfter", "STOP AFTER THE NEXT RUN", bool(eb.get("stop_after", false)), func(): G.set_eightball_opt("stop_after", not bool(G.eightball.get("stop_after", false))),
		"On: the 8-Ball switches itself off when its next run is home. (B during a run does the same.)")
	_small(kit, "STOP AFTER THIS MANY RUNS" + ((" (%d LEFT)" % int(eb.get("runs_left", 0))) if int(eb.get("runs_left", 0)) > 0 else ""), UITheme.TEXT_DIM)
	_choices(kit, "EbRuns", "runs_", G.EB_RUNS.map(func(n): return [str(n), "OFF" if n == 0 else str(n)]), str(int(eb.get("runs_left", 0))) if G.EB_RUNS.has(int(eb.get("runs_left", 0))) else "",
		func(v: String): G.set_eightball_opt("runs_left", int(v)))
	_small(kit, "STOP WHEN THE STASH PASSES THIS MANY PARTS (YOU HAVE %d)" % G.stash.size(), UITheme.TEXT_DIM)
	_choices(kit, "EbStash", "stash_", G.EB_STASH.map(func(n): return [str(n), "OFF" if n == 0 else str(n)]), str(int(eb.get("stash_max", 0))), func(v: String): G.set_eightball_opt("stash_max", int(v)))
	if int(eb.get("stash_max", 0)) > 0:
		_switch(kit, "EbStashTrim", "KEEP GOING INSTEAD: SCRAP THE WEAKEST UNLOCKED PARTS DOWN TO THE LIMIT", bool(eb.get("stash_trim", false)), func(): G.set_eightball_opt("stash_trim", not bool(G.eightball.get("stash_trim", false))),
			"On: past the limit, before and after its runs, the 8-Ball scraps the weakest parts (lowest tier, then quality, then temper) until the stash is at the limit. Never a worn part, one in a loadout, a locked part, a keystone or an exotic. If nothing is left to scrap, it stops.")
	# v0.9.48: more stops, the order of work, the numbers that were fixed, programs, what comes next
	_small(kit, "STOP AFTER THIS MANY MINUTES", UITheme.TEXT_DIM)
	_choices(kit, "EbMins", "mins_", [0, 15, 30, 60, 120].map(func(n): return [str(n), "OFF" if n == 0 else str(n)]), str(int(eb.get("stop_mins", 0))), func(v: String): G.set_eightball_opt("stop_mins", int(v)))
	_switch(kit, "EbStopGoal", "STOP WHEN ANY INSTRUCTION FINISHES", bool(eb.get("stop_goal", false)), func(): G.set_eightball_opt("stop_goal", not bool(G.eightball.get("stop_goal", false))))
	_switch(kit, "EbStopDrop", "STOP WHEN A KEYSTONE, AN EXOTIC OR A MARKED PART COMES HOME", bool(eb.get("stop_drop", false)), func(): G.set_eightball_opt("stop_drop", not bool(G.eightball.get("stop_drop", false))))
	kit.sep()
	_small(kit, "THE ORDER OF WORK", UITheme.ACCENT)
	_choices(kit, "EbMode", "mode_", [["turn", "IN TURN", "A run for each instruction in turn; a weight gives one more turns."], ["top", "TOP FIRST", "Always the highest instruction that can move."]],
		String(eb.get("mode", "turn")), func(v: String): G.set_eightball_opt("mode", v))
	_small(kit, "WHEN RUNS GO WRONG", UITheme.ACCENT)
	for spec in [["fail_runs", "RUNS WITH NO PROGRESS BEFORE A PAUSE", ""], ["fail_pause_min", "MINUTES PAUSED", " MIN"], ["death_runs", "DEATHS IN A ROW BEFORE THE THREAT DROPS", ""], ["death_drop", "HOW FAR IT DROPS", ""]]:
		_small(kit, String(spec[1]), UITheme.TEXT_DIM)
		var key := String(spec[0])
		_choices(kit, "Eb_" + key, key + "_", (G.EB_NUMS[key][1] as Array).map(func(n): return [str(n), str(n) + String(spec[2])]), str(G.eb_num(key)), func(v: String): G.set_eightball_opt(key, int(v)))
	kit.sep()
	_small(kit, "THE NEXT RUNS, AS THE LIST STANDS", UITheme.ACCENT)
	var pv := G.eightball_preview(5)
	if pv.is_empty():
		_small(kit, "NOTHING TO DO.", UITheme.TEXT_DIM)
	for k in pv.size():
		_small(kit, "%d. %s: %s (%s)" % [k + 1, String(WorldDB.DESTINATIONS[pv[k]["dest"]]["name"]).to_upper(), String(pv[k]["label"]).to_upper(), String(pv[k]["why"]).to_upper()], UITheme.TEXT if k == 0 else UITheme.TEXT_DIM).name = "Preview_%d" % k
	kit.sep()
	_small(kit, "PROGRAMS: THE WHOLE LIST, SAVED UNDER A NAME", UITheme.ACCENT)
	var prow := HBoxContainer.new()
	prow.name = "ProgramRow"
	kit.add_child(prow)
	var pe := LineEdit.new()
	pe.name = "ProgramName"
	pe.placeholder_text = "NAME"
	pe.max_length = 24
	pe.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pe.add_theme_font_size_override("font_size", SMALL)
	prow.add_child(pe)
	prow.add_child(_btn("SAVE", "ProgramSave", func():
		G.save_program(pe.text if pe.text.strip_edges() != "" else "PROGRAM %d" % ((G.eightball.get("programs", []) as Array).size() + 1)), 60))
	prow.add_child(_btn("COPY", "ProgramCopy", func():
		DisplayServer.clipboard_set(G.program_to_text())
		G.notify.emit("The list is on the clipboard as text (orders are left out)", UITheme.GOOD), 60))
	prow.add_child(_btn("PASTE", "ProgramPaste", func():
		var n := G.program_from_text(DisplayServer.clipboard_get())
		G.notify.emit(("Added %d instructions from the clipboard" % n) if n >= 0 else "The clipboard holds no program", UITheme.GOOD if n >= 0 else UITheme.BAD), 60))
	for pr in (eb.get("programs", []) if eb.get("programs", []) is Array else []):
		var r2 := HBoxContainer.new()
		kit.add_child(r2)
		var nm := String(pr["name"])
		var lb := _btn("LOAD %s (%d)" % [nm, (pr.get("goals", []) as Array).size()], "Program_" + nm.replace(" ", "_"), func(): G.load_program(nm), 0)
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lb.clip_text = true
		lb.tooltip_text = "Replaces the 8-Ball's list with this program."
		r2.add_child(lb)
		r2.add_child(_btn("X", "ProgramX_" + nm.replace(" ", "_"), func(): G.remove_program(nm), 30))
	_small(kit, "ITS RUNS START WITH THE SHOGGOTH DRIVING AND LEAVE THE RESULT SCREEN BY THEMSELVES. A RUN YOU START YOURSELF (8-BALL OFF OR HELD) IS YOURS. RUNS SO FAR: %d." % int(eb.get("runs", 0)), UITheme.TEXT_DIM)
	var pb := UITheme.button("PUT THE 8-BALL AWAY")
	pb.name = "PutEightBallAway"
	pb.custom_minimum_size = Vector2(0, 30)
	pb.add_theme_font_size_override("font_size", SMALL)
	pb.tooltip_text = "Puts the 8-Ball away: every goal on every list goes, the parts it locked are unlocked and its orders' saved loadouts are removed. It asks first."
	pb.pressed.connect(func():
		if not pb.has_meta("armed"):                 # v0.9.38: it asks first (one click deleted every list)
			pb.set_meta("armed", true)
			pb.text = "CONFIRM: DELETE ALL %d GOALS AND PUT IT AWAY" % G.goal_lists().reduce(func(n, w): return n + G.goal_list(w).size(), 0)
			pb.add_theme_color_override("font_color", UITheme.BAD)
			return
		G.let_eightball_go()
		Sfx.play("ui_click", -8.0))
	kit.add_child(pb)


# ----------------------------------------------------------------------- CREW
func _crew(kit: PanelKit) -> void:
	var G := GameState
	kit.header("The crew", UITheme.ACCENT, "icon_cat", "each cat's trips for its own list")
	if _no_eightball(kit):
		return
	var eb := G.eightball
	var on := bool(eb.get("crew_farm", false))
	_switch(kit, "CrewFarm", "CREW FARMS: EVERY IDLE, RESTED CAT GOES OUT BY ITSELF", on, func(): G.set_crew_farm(not bool(G.eightball.get("crew_farm", false))),
		"On: the 8-Ball sends every idle, rested cat out at the highest threat it's safe at (cats wear no parts: their level and coat decide it), each for its own list. Cats sent so far: %d." % int(eb.get("crew_sent", 0)))
	var mins := HBoxContainer.new()
	mins.name = "CrewMinutes"
	mins.add_theme_constant_override("separation", 3)
	kit.add_child(mins)
	mins.add_child(UITheme.label("TRIPS", 14, UITheme.TEXT_DIM))
	for m in Balance.CREW_TRIP_MINUTES:
		var mb := _btn(("%dM" % m) if m < 60 else ("%dH" % (m / 60)), "crew_min_%d" % m, func(): G.set_crew_minutes(m), 0, int(eb.get("crew_minutes", 60)) == m, true)
		mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mins.add_child(mb)
	_small(kit, "WHEN A CAT'S LIST IS EMPTY (OR EVERY GOAL WAITS)", UITheme.ACCENT)
	_choices(kit, "CrewIdle", "crew_idle_", [["help", "HELP THE 8-BALL", "Work the 8-Ball's current goal or order (where a trip can), else the turf of the open faction with the lowest reputation."],
		["stop", "STAY HOME"]], String(eb.get("crew_idle", "help")), func(v): G.set_crew_idle(v))
	var away := 0
	for e in G.crew:
		away += 1 if G.crew_away(e) else 0
	_small(kit, ("CATS: %d OUT, %d HOME." % [away, G.crew.size() - away]) if not G.crew.is_empty() else "NO CATS YET: HIRE THEM AT THE CAT COUNTER.", UITheme.TEXT_DIM)
	for e in G.crew:                                 # v0.9.11: each cat's next trip, from its own list
		var cp := G.crew_plan(int(e["id"]))
		_small(kit, ("%s'S NEXT TRIP: %s, %s." % [String(e["name"]).to_upper(), String(WorldDB.DESTINATIONS[cp["dest"]]["name"]).to_upper(), String(cp.get("why", "")).to_upper()])
			if WorldDB.DESTINATIONS.has(String(cp.get("dest", ""))) else "%s'S NEXT TRIP: NONE (IT STAYS HOME)." % String(e["name"]).to_upper(), UITheme.TEXT if on else UITheme.TEXT_DIM)


# ----------------------------------------------------------------------- WORKSHOP
func _workshop(kit: PanelKit) -> void:
	var G := GameState
	kit.header("Workshop", UITheme.ACCENT, "icon_bench", "crafting, equipping and the stash")
	var n := G.stash.size()
	var sl := _small(kit, "STASH: %d PARTS%s" % [n, ("  ·  PAST %d THE SMOKEHOUSE SLOWS DOWN: SCRAP WHAT YOU DON'T NEED" % Balance.STASH_WARN) if n > Balance.STASH_WARN else ""],
		UITheme.BAD if n > Balance.STASH_WARN else UITheme.TEXT)
	sl.name = "StashCount"
	if _no_eightball(kit):
		return
	var eb := G.eightball
	var ad := G.eightball_ad()
	var plan := G.eightball_craft_plan(ad)
	var names := plan.map(func(st): return String(st["label"]).to_upper())
	var txt := "CRAFT FOR THE ORDERS"
	if ad.is_empty():
		txt += ": NO ORDER ON THE 8-BALL'S LIST"
	elif names.is_empty():
		txt += ": NOTHING IT CAN CRAFT NOW"
	else:
		txt += ": " + ", ".join(PackedStringArray(names.slice(0, 4))) + (" +%d MORE" % (names.size() - 4) if names.size() > 4 else "")
	_switch(kit, "EightBallCraft", txt, bool(eb.get("craft", false)), func(): G.set_eightball_craft(not bool(G.eightball.get("craft", false))),
		"On: before and after each 8-Ball run it crafts what the 8-Ball's first order lacks: set pieces up to the count the order asks for, 5 for an ad (buying their blueprints with the set's faction's favor), a lane part at your top tier for each slot below it (lanes you know), and the exotic upgrade. Crafted so far: %d." % int(eb.get("crafted", 0)))
	# v0.9.47: a switch for each kind of work it does for an order
	var kg := GridContainer.new()
	kg.columns = 2
	kg.name = "CraftKinds"
	kg.add_theme_constant_override("h_separation", 4)
	kg.add_theme_constant_override("v_separation", 4)
	kit.add_child(kg)
	for kind in G.CRAFT_KINDS:
		var kon: bool = G.craft_kind_on(kind)
		var kbtn := _btn(("%s: ON" if kon else "%s: OFF") % String(G.CRAFT_KIND_NAMES[kind]), "CraftKind_" + String(kind), func(): G.set_craft_kind(kind, not G.craft_kind_on(kind)), 0, kon, true)
		kbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kbtn.clip_text = true
		kbtn.add_theme_font_size_override("font_size", 13)
		kg.add_child(kbtn)
	# v0.9.81: MY BUILD (the mark was WEAR) and the one switch for what the hands may do to the kit
	var wo := G.wear_order()
	var wl := _small(kit, ("MY BUILD: %s. THE RUNS GO FOR IT; THE OTHER BUILDS ARE A WISH LIST." % String(BuildAds.get_ad(String(wo["ad"])).get("product", "")).to_upper()) if not wo.is_empty()
		else "NO BUILD IS MINE: MARK ONE (MINE, ON THE BUILD'S GOAL). THE FIRST BUILD YOU ORDER IS MARKED FOR YOU.", UITheme.TEXT if not wo.is_empty() else UITheme.TEXT_DIM)
	wl.name = "EightBallWear"
	var erow := HBoxContainer.new()
	erow.name = "KitHandsRow"
	kit.add_child(erow)
	erow.add_child(UITheme.label("THE HANDS AND YOUR KIT:", 15, UITheme.TEXT))
	var ep := _option("KitHands", G.KIT_HANDS.map(func(m): return String(G.KIT_HANDS_NAMES[m])), maxi(0, G.KIT_HANDS.find(G.kit_hands)), func(i: int): G.set_kit_hands(String(G.KIT_HANDS[i])))
	ep.tooltip_text = LoadoutTab.KIT_HANDS_TIP
	erow.add_child(ep)
	_small(kit, "IMPROVED IN PLACE SO FAR: %d STEPS." % int(eb.get("improved", 0)), UITheme.TEXT_DIM).name = "KitImproved"
	_switch(kit, "EightBallTemper", "TEMPER WORN PARTS (LEAST TEMPERED FIRST, BEFORE EACH RUN)", bool(eb.get("temper", false)), func(): G.set_eightball_temper(not bool(G.eightball.get("temper", false))),
		"On: before each 8-Ball run it tempers the Malevolent T4 and T5 parts you wear, the least tempered first, while it can pay without going under the reserve. Tempered so far: %d." % int(eb.get("tempered", 0)))
	# v0.9.46: SCRAP WHAT NO ORDER WANTS is a ready-made loot filter (NO ORDER WANTS); this is a shortcut that
	# puts your runs, the 8-Ball's and the crew's on it, or back on MY FILTER. The Loadout tab edits filters.
	var sc := str(G.filter_for("eb").get("made", "")) == "noorder"
	var srow := _switch(kit, "ScrapUnwanted", "LOOT FILTER: NO ORDER WANTS" if sc else "LOOT FILTER: %s" % str(G.filter_for("eb")["name"]), sc, func(): G.set_scrap_unwanted(str(G.filter_for("eb").get("made", "")) != "noorder"),
		"On: every source of loot uses the ready-made filter NO ORDER WANTS: what an order wants is kept (the order locks it), an upgrade on the lane you wear is kept, and while an order is on the list the rest is scrapped. Off: MY FILTER. Pick a filter for each source, and edit them, on the Loadout tab (LOOT FILTER).")
	(srow.get_node("ScrapUnwantedToggle") as Button).name = "ScrapUnwantedToggle"
	# v0.9.17: scrapping by hand is one thing, SCRAP SHOWN on the Loadout tab: this shows them there
	var n_now := G.unwanted_parts().size()
	var sn := _btn("SHOW THE %d IN THE STASH" % n_now, "ScrapUnwantedNow", func():
		if hub:
			hub.show_tab(hub.TAB_LOADOUT)
			hub.loadout_tab.show_filter("unwanted"), 0)
	sn.disabled = n_now == 0
	sn.tooltip_text = "Shows the %d parts in your stash no order wants on the Loadout tab (NO ORDER WANTS), where SCRAP SHOWN takes them (never worn, locked, loadout parts or exotics)." % n_now
	srow.add_child(sn)
	srow.move_child(sn, 1)
	var old_locks := G.old_order_locks().size()
	if old_locks > 0:
		var ub := UITheme.button("UNLOCK %d LOCKED PARTS NO ORDER USES" % old_locks)
		ub.name = "UnlockOldLocks"
		ub.custom_minimum_size = Vector2(0, 30)
		ub.add_theme_font_size_override("font_size", SMALL)
		ub.tooltip_text = "Locked parts no order uses (not worn, not in a saved loadout, not keystones or exotics).\nParts locked before v0.8.3 don't say whether you or the 8-Ball locked them, so this asks first: it unlocks yours too."
		ub.pressed.connect(func():
			if not ub.has_meta("armed"):
				ub.set_meta("armed", true)
				ub.text = "CONFIRM: UNLOCK %d (YOURS TOO)" % old_locks
				ub.add_theme_color_override("font_color", UITheme.BAD)
				return
			var k := G.unlock_old_order_locks()
			Sfx.play("ui_click", -8.0)
			G.notify.emit("Unlocked %d parts no order uses" % k, UITheme.ACCENT))
		kit.add_child(ub)
	_small(kit, "LOOT FILTERS ARE EDITED ON THE LOADOUT TAB: YOUR RUNS, THE 8-BALL'S AND THE CREW'S TRIPS CAN EACH USE THEIR OWN.", UITheme.TEXT_DIM)


# ----------------------------------------------------------------------- KITCHEN
func _kitchen(kit: PanelKit) -> void:
	var G := GameState
	kit.header("Kitchen", UITheme.ACCENT, "icon_kitchen", "the chef cat, feasts and the counter")
	if G.chef.is_empty():
		_small(kit, "NO CHEF YET. HIRE ONE WITH THE CHEF BUTTON ABOVE (THE HANDS), OR IN THE KITCHEN: IT BREWS AND SAUCES FOR YOU FOR %d%% OF MEAT SALES." % int(round(G.chef_cut() * 100.0)), UITheme.TEXT_DIM)
		var gk := kit.action("GO TO THE KITCHEN", {}, func():
			if hub:
				hub.show_tab(hub.TAB_PRODUCTION)
				hub.production_tab.select({"kind": "kitchen"}), true, "icon_cat")
		gk.name = "GoKitchen"
	else:
		var fac := G.target_faction()
		kit.stat("Chef " + String(G.chef["name"]), G.chef_status().to_lower(), UITheme.GOOD)
		kit.stat("Cooks for", "the neutral market" if fac == "" else String(WorldDB.FACTIONS[fac]["name"]), UITheme.ACCENT)
		_small(kit, "IT COOKS FOR THE SMOKER'S TARGET (KITCHEN > MEAT LOCKER) OR WHERE THE TRUCK IS PARKED. A CONTRACT GOAL POINTS IT AT THAT FACTION BY ITSELF.", UITheme.TEXT_DIM)
	kit.sep()
	# v0.9.17: EVERY RUN is picked in the Kitchen's FEASTS panel; here it's shown
	kit.stat("Feast every run", "none" if G.feast_auto == "" else String(WorldDB.FEASTS[G.feast_auto]["name"]).to_lower(), UITheme.GOOD if G.feast_auto != "" else UITheme.TEXT_DIM)
	if G.feast_auto != "":
		var miss := G.feast_missing(G.feast_auto)
		_small(kit, ("STILL NEEDS " + ", ".join(PackedStringArray(miss)) + ".") if not miss.is_empty() else "READY TO COOK.", UITheme.TEXT_DIM if not miss.is_empty() else UITheme.GOOD)
	var gf := kit.action("PICK IT IN THE KITCHEN (FEASTS)", {}, func():
		if hub:
			hub.show_tab(hub.TAB_PRODUCTION)
			hub.production_tab.select({"kind": "kitchen"})
			hub.production_tab.kitchen.sub = "FEASTS"
			hub.production_tab.select({"kind": "kitchen"}), true)
	gf.name = "GoFeasts"
	kit.sep()
	_small(kit, "THE COUNTER: CATS COME TO THE TRUCK AND THE STOCK SELLS BY ITSELF. HIGH FIVES ARE YOURS, OR THE HIGH-FIVE MACHINE'S (BUILT AT THE CAT COUNTER): %s." % ("ON" if GameState.five_machine_running() else ("OFF" if int(GameState.upgrades.get("five_machine", 0)) >= 1 else "NOT BUILT")), UITheme.TEXT_DIM)


# ----------------------------------------------------------------------- YARD
func _yard(kit: PanelKit) -> void:
	var G := GameState
	var o := G.overseer
	kit.header("The Overseer", UITheme.ACCENT, "", "it buys Production upgrades")
	if o.is_empty():
		_small(kit, "ASLEEP ABOVE THE YARD. HIRE IT WITH THE OVERSEER BUTTON ABOVE (THE HANDS), OR CLICK THE EYE ON THE PRODUCTION TAB: NO FEE. IT BUYS PRODUCTION UPGRADES FOR YOU, ONE EVERY %d S AT MOST, NEVER TOUCHING WHAT THE HANDS KEEP." % int(Balance.OVERSEER_EVERY), UITheme.TEXT_DIM)
		var gy := kit.action("GO TO THE YARD", {}, func():
			if hub:
				hub.show_tab(hub.TAB_PRODUCTION)
				hub.production_tab.select({"kind": "overseer"}), true)
		gy.name = "GoYard"
		return
	var on := G.overseer_on()
	var r := _switch(kit, "OverseerOnRow", "WATCHING" if on else "SWITCHED OFF", on, func(): G.set_overseer(not G.overseer_on()))
	(r.get_node("OverseerOnRowToggle") as Button).name = "OverseerToggle"
	var nx := G.overseer_next()
	var nl := _small(kit, "", UITheme.ACCENT)
	nl.name = "OverseerNext"
	if not nx.is_empty():
		nl.text = "NEXT: %s  ·  %s" % [String(nx["label"]).to_upper(), G.cost_text(nx["cost"])]
	else:
		var opts := G.overseer_options()
		nl.text = ("SAVING UP FOR %s  ·  %s" % [String(opts[0]["label"]).to_upper(), G.cost_text(opts[0]["cost"])]) if not opts.is_empty() else "NOTHING LEFT TO BUY IN ITS GROUPS."
	_small(kit, "WHAT IT MAY BUY", UITheme.TEXT_DIM)
	var ord := G.overseer_order()                    # v0.9.38: it works its groups in this order (cheapest first within one)
	for ci in ord.size():
		var c := String(ord[ci])
		var cur := bool(o["cats"].get(c, false))
		var row := _switch(kit, "cat_" + c, "%d. %s" % [ci + 1, String(G.OVERSEER_CAT_NAMES[c]).to_upper()], cur, func(): G.set_overseer_cat(c, not bool(G.overseer["cats"].get(c, false))))
		(row.get_node("cat_%sToggle" % c) as Button).name = "Toggle"
		var cu := _btn("▲", "CatUp", func(): G.move_overseer_cat(c, -1), 30)
		cu.disabled = ci == 0
		cu.tooltip_text = "Buy from this group earlier."
		row.add_child(cu)
		row.move_child(cu, 1)
		var cd := _btn("▼", "CatDown", func(): G.move_overseer_cat(c, 1), 30)
		cd.disabled = ci == ord.size() - 1
		cd.tooltip_text = "Buy from this group later."
		row.add_child(cd)
		row.move_child(cd, 2)
	_small(kit, "IT BUYS FROM ITS GROUPS IN THIS ORDER, THE CHEAPEST THING FIRST WITHIN A GROUP. IT LEAVES THE MATERIALS THE 8-BALL'S NEXT STEP IS WAITING ON.", UITheme.TEXT_DIM)
	_small(kit, "NEW STILL ATTACHMENTS ARE YOUR CHOICE: IT ONLY LEVELS ONES YOU'VE FITTED. IT WORKS WHILE THE GAME RUNS, NOT WHILE IT'S CLOSED.", UITheme.TEXT_DIM)
	kit.stat("Bought", "%d upgrades" % int(o.get("bought", 0)))
	kit.stat("Spent", UITheme.money(int(o.get("spent", 0))), UITheme.CASH)
	var db := kit.action("CLOSE THE EYE (DISMISS IT)", {}, func():
		G.dismiss_overseer()
		Sfx.play("ui_click", -8.0), true)
	db.name = "DismissOverseer"


# ----------------------------------------------------------------------- LOG
func _log(kit: PanelKit) -> void:
	var G := GameState
	kit.header("Log", UITheme.ACCENT, "", "what the hands did, newest first")
	# v0.9.38: one hand at a time; 200 lines kept (40); the Overseer's purchases fold into a line a minute
	_choices(kit, "LogWho", "who_", [["", "ALL"], ["EIGHTBALL", "8-BALL"], ["OVERSEER", "OVERSEER"], ["CHEF", "CHEF"]], log_who, func(v: String):
		log_who = v
		_rebuild())
	if G.auto_log.is_empty():
		_small(kit, "NOTHING YET.", UITheme.TEXT_DIM)
	var t := G.now()
	var n := 0
	for i in range(G.auto_log.size() - 1, -1, -1):
		var e: Dictionary = G.auto_log[i]
		if log_who != "" and String(e["who"]) != log_who:
			continue
		var who := String({"EIGHTBALL": "8-BALL", "OVERSEER": "OVERSEER", "CHEF": "CHEF"}.get(String(e["who"]), String(e["who"])))
		var l := _small(kit, "%s AGO · %s: %s" % [UITheme.time_text(maxf(0.0, t - float(e["t"]))).to_upper(), who, String(e["text"]).to_upper()], UITheme.TEXT if n < 5 else UITheme.TEXT_DIM)
		l.add_theme_font_size_override("font_size", 14)
		n += 1
		if n >= 40:
			break
