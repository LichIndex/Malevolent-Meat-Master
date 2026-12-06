class_name LoadoutTab
extends Control
## Equip the seven flamethrower parts, load fuels into the
## chassis mounts, pick armour. The preview shows the assembled pig.
## v0.4: saved loadouts (unlimited, named, with notes and build codes);
## parts in a saved loadout are locked from scrapping.
## v0.6.7: part locks, stash filters (show / slot / tier / lane), SCRAP SHOWN. (v0.9.89: the loot filter is gone.)

var _rig: GunRig
var _rig_holder: Node2D
var _slots: PanelKit
var _stash: VBoxContainer
var _rows := RowCache.new()          # v0.8.3
var _filter: OptionButton
var _details: PanelKit
var _dsc: ScrollContainer
var _stats: PanelKit
var _sel := {"kind": "slot", "slot": "line"}
var _filter_ids := ["", "line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud", "set"]
var _filter_i := 0
var _show: OptionButton              # v0.6.7: all / unequipped / equipped / locked
var _show_ids := ["all", "unequipped", "equipped", "duplicates", "locked", "unlocked", "exotic", "keystone"]
var _show_i := 0
var _tier: OptionButton
# v0.9.78: in order (single tiers, then & BELOW, then & UP), with T4 & BELOW. The list had grown at the end:
# T0-T4, T2 & BELOW, T3 & BELOW, T5, T4 & UP, T3 & UP. The Refine tab shows the same list (it had no T5).
const TIER_SETS := [[], [0], [1], [2], [3], [4], [5], [0, 1, 2], [0, 1, 2, 3], [0, 1, 2, 3, 4], [3, 4, 5], [4, 5]]
const TIER_NAMES := ["ANY TIER", "T0", "T1", "T2", "T3", "T4", "T5", "T2 & BELOW", "T3 & BELOW", "T4 & BELOW", "T3 & UP", "T4 & UP"]
## v0.9.55: the list's quality filter (the qualities shown), one more test picked from a list (_more_opts),
## a box to find a part by any word on it, and how the list is ordered.
const QUAL_SETS := [[], [0], [1], [2], [3], [4], [0, 1], [0, 1, 2], [0, 1, 2, 3], [2, 3, 4], [3, 4]]      # v0.9.78: in order, + TUNED & BELOW, MUTATED & BELOW
const QUAL_NAMES := ["ANY QUALITY", "JUNK", "SCAVENGED", "TUNED", "MUTATED", "MALEVOLENT", "SCAVENGED & BELOW", "TUNED & BELOW", "MUTATED & BELOW", "TUNED & UP", "MUTATED & UP"]
const SORTS := [["slot", "SORT: BY SLOT"], ["rank", "SORT: STRONGEST"], ["new", "SORT: NEWEST"], ["temper", "SORT: MOST TEMPERED"], ["affix", "SORT: MOST AFFIXES"]]
var _qual: OptionButton
var _more: OptionButton
var _find: LineEdit
var _sort: OptionButton
var _count: Label
var _qual_i := 0
var _more_i := 0
var _more_opts := []                  # [[label, token or conds]]
var _find_text := ""
var _sort_i := 0
var _tier_i := 0
var _lane: OptionButton
var _lane_ids := [""]
var _lane_f := ""
var _mass: Button
var _mass_uids := []                 # what SCRAP SHOWN would take (the list minus protected parts)
var _lock_uids := []                 # v0.9.84: what LOCK SHOWN would lock (shown, and not locked by you or an order)
var _unlock_uids := []               # what UNLOCK SHOWN would unlock (shown, and locked by you)
var _lock_all: Button
var _unlock_all: Button
var _mass_armed_at := -100000        # ticks of the first press; a second within 5 s scraps
var _mass_timer: Timer               # puts the button back when the 5 s run out
var _kit: PanelKit                   # used only for deferred rebuilds
var _lo_sel := -1                    # selected saved loadout
var _lo_confirm := -1                # loadout waiting for a second DELETE press
var _lo_confirm_name := ""           # v0.9.94: and its name when SURE? was shown
var _import_code := ""               # a pasted build code being shown as a wishlist
var _best: Button                    # v0.7.12: EQUIP BEST
var _best_for: Label
var _best_pick: OptionButton          # v0.9.81: what the hands may do to the kit (it was v0.9.63's EQUIP BEST picker)
var _top: Button                      # BRING KIT TO TOP
var _undo: Button                     # the hands' last change, undone
const KIT_HANDS_TIP := "What the 8-Ball may do to the kit you wear. OFF: nothing automatic touches it. IMPROVE IN PLACE: it raises the parts you wear (a tier, the half-step, quality, an affix's roll, temper), the weakest first, with what is over THE HANDS KEEP; it never changes which part is in a slot. IMPROVE AND SWAP: that, and it puts on MY BUILD's pieces and a better copy of a piece you wear. It works before and after the 8-Ball's runs."


func _ready() -> void:
	var frame := Panel.new()
	frame.position = Vector2(0, 0)
	frame.size = Vector2(320, 228)
	frame.add_theme_stylebox_override("panel", UITheme.tex_box("ui_inset", 4, 4))
	add_child(frame)
	Fit.fix(frame)                       # v0.9.56: the rig's picture keeps its size on a bigger screen
	frame.clip_contents = true
	_rig_holder = Node2D.new()
	_rig_holder.position = Vector2(140, 206)
	frame.add_child(_rig_holder)
	# v0.7.12: EQUIP BEST (for the 8-Ball's order if there is one, else by power)
	_best = UITheme.button("EQUIP BEST")      # v0.9.17: the one EQUIP BEST (PUT IT ON, WEAR ITS ORDER and BEST FREE PARTS are it too)
	_best.name = "EquipBest"
	_best.position = Vector2(6, 6)
	_best.size = Vector2(150, 32)
	_best.add_theme_font_size_override("font_size", 15)
	_best.pressed.connect(_equip_best)
	frame.add_child(_best)
	# v0.9.81: what the hands may do to the kit, to its right (the five-way picker of v0.9.63 is gone: EQUIP BEST
	# puts on MY BUILD, the build marked MINE on the 8-Ball's list)
	_best_pick = OptionButton.new()
	_best_pick.name = "KitHands"
	_best_pick.position = Vector2(160, 6)
	_best_pick.size = Vector2(158, 32)
	_best_pick.clip_text = true
	_best_pick.fit_to_longest_item = false
	_best_pick.focus_mode = Control.FOCUS_NONE
	_best_pick.add_theme_font_size_override("font_size", 13)
	_best_pick.tooltip_text = KIT_HANDS_TIP
	for id in GameState.KIT_HANDS:
		_best_pick.add_item("HANDS: " + String(GameState.KIT_HANDS_NAMES[id]))
	_best_pick.item_selected.connect(func(i: int):
		if i >= 0 and i < GameState.KIT_HANDS.size():
			GameState.set_kit_hands(String(GameState.KIT_HANDS[i])))
	frame.add_child(_best_pick)
	_top = UITheme.button("BRING KIT TO TOP")
	_top.name = "KitTop"
	_top.position = Vector2(6, 60)
	_top.size = Vector2(150, 26)
	_top.add_theme_font_size_override("font_size", 13)
	_top.pressed.connect(_kit_top)
	frame.add_child(_top)
	_undo = UITheme.button("UNDO")
	_undo.name = "KitUndo"
	_undo.position = Vector2(160, 60)
	_undo.size = Vector2(158, 26)
	_undo.clip_text = true
	_undo.add_theme_font_size_override("font_size", 13)
	_undo.pressed.connect(func():
		if GameState.kit_undo_apply():
			Sfx.play("ui_click", -6.0)
			GameState.notify.emit("Put back as it was", UITheme.GOOD))
	frame.add_child(_undo)
	_best_for = UITheme.label("", 13, UITheme.ACCENT)
	_best_for.name = "EquipBestFor"
	_best_for.position = Vector2(8, 40)
	_best_for.size = Vector2(300, 18)
	_best_for.clip_text = true
	frame.add_child(_best_for)

	var slot_scroll := ScrollContainer.new()
	slot_scroll.position = Vector2(0, 236)
	slot_scroll.size = Vector2(320, 364)         # v0.9.8: 364 (was 368: it ran past the page)
	slot_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(slot_scroll)
	_slots = PanelKit.new()
	_slots.add_theme_constant_override("separation", 3)
	slot_scroll.add_child(_slots)

	var mid := VBoxContainer.new()
	mid.position = Vector2(328, 0)
	mid.size = Vector2(296, 596)
	mid.add_theme_constant_override("separation", 6)
	add_child(mid)
	var mh := HBoxContainer.new()
	mh.add_theme_constant_override("separation", 3)
	mid.add_child(mh)
	_show = _dropdown(["ALL PARTS", "UNEQUIPPED", "EQUIPPED", "DUPLICATES (KEEP BEST)", "LOCKED", "UNLOCKED", "EXOTICS", "KEYSTONES"], 1.4)
	_show.tooltip_text = "Which parts the list shows. DUPLICATES (KEEP BEST): every duplicate item excluding your single highest-tier / best copy of each item. Clean the stash with SCRAP SHOWN."
	_show.item_selected.connect(func(i):
		_show_i = i
		_disarm()
		_refresh_stash())
	mh.add_child(_show)
	_tier = _dropdown(TIER_NAMES, 1.0)
	_tier.tooltip_text = "Show one tier, a tier and everything below it, or a tier and everything above it."
	_tier.item_selected.connect(func(i):
		_tier_i = i
		_disarm()
		_refresh_stash())
	mh.add_child(_tier)
	var mh2 := HBoxContainer.new()
	mh2.add_theme_constant_override("separation", 3)
	mid.add_child(mh2)
	var slot_names := []
	for f in _filter_ids:
		slot_names.append("ALL SLOTS" if f == "" else ("SET PIECES" if f == "set" else String(ItemDB.SLOT_NAMES[f]).to_upper()))
	_filter = _dropdown(slot_names, 1.0)
	_filter.item_selected.connect(func(i):
		_filter_i = i
		_lane_f = ""
		_disarm()
		_refresh_lane_options()
		_refresh_stash())
	mh2.add_child(_filter)
	_lane = _dropdown(["ANY LANE"], 1.0)
	_lane.item_selected.connect(func(i):
		_lane_f = _lane_ids[i]
		_disarm()
		_refresh_stash())
	mh2.add_child(_lane)
	_refresh_lane_options()
	# v0.9.55: quality, one more test, a search box and the order of the list
	var mh3 := HBoxContainer.new()
	mh3.add_theme_constant_override("separation", 3)
	mid.add_child(mh3)
	_qual = _dropdown(QUAL_NAMES, 1.0)
	_qual.name = "StashQuality"
	_qual.item_selected.connect(func(i):
		_qual_i = i
		_disarm()
		_refresh_stash())
	mh3.add_child(_qual)
	_more_opts = _build_more()
	_more = _dropdown(_more_opts.map(func(o): return String(o[0])), 1.3)
	_more.name = "StashMore"
	_more.tooltip_text = "One more test: a behavior, an affix, a set, a + part, tempered, in a saved loadout, wanted by an order, better than what you wear, or a copy you could spare."
	_more.item_selected.connect(func(i):
		_more_i = i
		_disarm()
		_refresh_stash())
	mh3.add_child(_more)
	var mh4 := HBoxContainer.new()
	mh4.add_theme_constant_override("separation", 3)
	mid.add_child(mh4)
	_find = LineEdit.new()
	_find.name = "StashFind"
	_find.placeholder_text = "FIND: A NAME, AFFIX, BEHAVIOR OR SET"
	_find.clear_button_enabled = true
	_find.custom_minimum_size = Vector2(0, 34)
	_find.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_find.size_flags_stretch_ratio = 1.3
	_find.add_theme_font_size_override("font_size", 14)
	_find.text_changed.connect(func(t):
		_find_text = String(t).strip_edges().to_lower()
		_disarm()
		_refresh_stash())
	mh4.add_child(_find)
	_sort = _dropdown(SORTS.map(func(x): return String(x[1])), 1.0)
	_sort.name = "StashSort"
	_sort.item_selected.connect(func(i):
		_sort_i = i
		_refresh_stash())
	mh4.add_child(_sort)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mid.add_child(sc)
	_stash = VBoxContainer.new()
	_stash.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stash.add_theme_constant_override("separation", 3)
	sc.add_child(_stash)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 3)
	mid.add_child(bottom)
	_mass = UITheme.button("SCRAP SHOWN")
	_mass.tooltip_text = "Scraps (or breaks down) every part the list shows, except parts you wear, locked parts, parts in a saved loadout and exotics. Keystones go too (lock one to keep it). Press twice."
	_mass.clip_text = true
	_mass.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_mass.custom_minimum_size = Vector2(0, 36)
	_mass.add_theme_font_size_override("font_size", 16)
	_mass.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mass.size_flags_stretch_ratio = 1.5
	_mass.pressed.connect(_mass_scrap)
	bottom.add_child(_mass)
	# v0.9.84: your own lock on everything the list shows, and off again
	_lock_all = UITheme.button("LOCK SHOWN")
	_lock_all.name = "LockShown"
	_lock_all.tooltip_text = "Locks every part the list shows that is not locked yet. A locked part can't be scrapped or broken down. A lock an order holds is left alone."
	_unlock_all = UITheme.button("UNLOCK SHOWN")
	_unlock_all.name = "UnlockShown"
	_unlock_all.tooltip_text = "Takes your lock off every part the list shows. A lock an order holds is left alone (the 8-Ball lets go of it when no build needs the part)."
	var bottom2 := HBoxContainer.new()           # (a row of their own: the list's column is under 300 px wide)
	bottom2.add_theme_constant_override("separation", 3)
	mid.add_child(bottom2)
	for lb: Button in [_lock_all, _unlock_all]:
		lb.clip_text = true
		lb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lb.custom_minimum_size = Vector2(0, 30)
		lb.add_theme_font_size_override("font_size", 13)
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottom2.add_child(lb)
	_lock_all.pressed.connect(func():
		GameState.set_locked_many(_lock_uids, true)
		Sfx.play("ui_click", -6.0))
	_unlock_all.pressed.connect(func():
		GameState.set_locked_many(_unlock_uids, false)
		Sfx.play("ui_click", -6.0))
	var clr := UITheme.button("CLEAR")
	clr.name = "StashClear"
	clr.tooltip_text = "Back to every part: clears every filter of the list."
	clr.custom_minimum_size = Vector2(0, 36)
	clr.add_theme_font_size_override("font_size", 14)
	clr.pressed.connect(clear_stash_filters)
	bottom.add_child(clr)
	_count = UITheme.label("", 13, UITheme.TEXT_DIM)
	_count.name = "StashCount"
	_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_count.clip_text = true
	bottom.add_child(_count)
	_mass_timer = Timer.new()
	_mass_timer.one_shot = true
	_mass_timer.timeout.connect(_refresh_mass)
	add_child(_mass_timer)
	# (v0.9.17: SCRAP JUNK is gone: show JUNK quality in the filters and press SCRAP SHOWN)

	var dsc := ScrollContainer.new()
	dsc.position = Vector2(632, 0)
	dsc.size = Vector2(366, 372)
	dsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(dsc)
	_dsc = dsc
	_details = PanelKit.new()
	dsc.add_child(_details)
	var ssc := ScrollContainer.new()
	ssc.position = Vector2(632, 380)
	ssc.size = Vector2(366, 216)
	ssc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(ssc)
	_stats = PanelKit.new()
	_stats.add_theme_constant_override("separation", 1)
	ssc.add_child(_stats)

	_kit = PanelKit.new()
	_kit.visible = false
	add_child(_kit)
	_kit.watch = self                  # v0.8.3: rebuild only while this tab is open
	GameState.changed.connect(_on_gs_changed)
	_rebuild()


func _on_gs_changed() -> void:
	_kit.request_change(_rebuild)


func _rebuild() -> void:
	_build_rig()
	_refresh_slots()
	_refresh_stash()
	_refresh_details()
	_refresh_stats()


func _build_rig() -> void:
	var ad := BuildAds.get_ad(String(GameState.order_of(0).get("ad", "")))     # v0.8.2: the first order for you
	if _best:
		ad = GameState.my_build()                 # v0.9.81
		_best_for.text = ("MY BUILD: %s" % String(ad["product"]).to_upper()) if not ad.is_empty() else "NO BUILD IS MINE (8-BALL TAB: MINE)"
		_best.text = "PUT ON MY BUILD" if not ad.is_empty() else "EQUIP BEST"
		_best_pick.select(maxi(0, GameState.KIT_HANDS.find(GameState.kit_hands)))
		_best.tooltip_text = ("Put on the best you have for MY BUILD (%s): its keystone, its lanes (highest tier first), its set's pieces, its exotic upgrade and its fuels." % ad["product"]) if not ad.is_empty() \
			else "No build is marked MINE, so this puts on the parts that give the kit the most power. Order a build (Showroom) and it becomes MY BUILD."
		var tp := GameState.kit_top_plan()
		_top.disabled = int(tp["steps"]) == 0
		_top.tooltip_text = ("Raise every part you wear to the top: your Workbench's top tier, Malevolent, the half-step and temper +10. %d steps, %s in all. It does what you can pay for, the weakest part first." % [int(tp["steps"]), GameState.cost_text(tp["cost"])]) if int(tp["steps"]) > 0 \
			else "Every part you wear is at the top."
		_undo.visible = GameState.kit_undo_text() != ""
		_undo.text = "UNDO THE 8-BALL"
		_undo.tooltip_text = GameState.kit_undo_text() + ". Press to put the kit back as it was and get back what it cost."
	if _rig:
		_rig.queue_free()
	_rig = GunRig.new()
	_rig.preview = true
	_rig_holder.add_child(_rig)
	var parts := {}
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		if not it.is_empty():
			parts[slot] = {"base": it["base"]}
	var fuels := []
	for t in GameState.tanks:
		if String(t["fuel"]) != "":              # v0.8.5: the mounts that carry a fuel (as the run draws them)
			fuels.append(t["fuel"])
	_rig.build(parts, fuels)
	_rig.set_aim(deg_to_rad(-12))


func _kit_top() -> void:
	var tp := GameState.kit_top_plan()
	if int(tp["steps"]) == 0:
		return
	var r := GameState.bring_kit_to_top()
	var n: int = (r["done"] as Array).size()
	if n == 0:
		GameState.blocked("You can't pay for the next step (%s in all)" % GameState.cost_text(tp["cost"]))
		return
	Sfx.play("craft", -4.0)
	GameState.notify.emit("Raised the kit: %d step%s%s" % [n, "" if n == 1 else "s", (", %d left to pay for" % int(r["left"])) if int(r["left"]) > 0 else ": every part is at the top"], UITheme.GOOD)


func _equip_best() -> void:
	var r := GameState.equip_best()
	var on: Array = r["on"]
	if on.is_empty():
		GameState.notify.emit("Already wearing the best you have%s" % ((" for the " + String(r["ad"])) if String(r["ad"]) != "" else ""), UITheme.TEXT_DIM)
		Sfx.play("ui_click", -8.0)
	else:
		Sfx.play("craft", -6.0)
		var gain := GameState.hold_for_power(float(r["after"]), GameState.destination, true) - GameState.hold_for_power(float(r["before"]), GameState.destination, true)
		GameState.notify.emit("Equipped %s (holds threat %+.1f)" % [", ".join(PackedStringArray(on)), gain], UITheme.GOOD)      # v0.9.86: the score (it said power x1.06)
	if String(r.get("held", "")) != "":          # v0.9.7: say what someone else's wearing kept off
		GameState.blocked(String(r["held"]))


func _select(sel: Dictionary) -> void:
	_sel = sel
	if sel["kind"] == "slot" and _filter_ids.has(sel["slot"]) and _filter_ids.find(sel["slot"]) != _filter_i:
		_filter_i = _filter_ids.find(sel["slot"])
		_filter.select(_filter_i)
		_disarm()
		_refresh_lane_options()
	_refresh_slots()
	_refresh_stash()
	_refresh_details()


func _is_sel(sel: Dictionary) -> bool:
	if sel["kind"] != _sel["kind"]:
		return false
	for k in sel:
		if sel[k] != _sel.get(k):
			return false
	return true


func _refresh_slots() -> void:
	_slots.clear()
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		var sel := {"kind": "slot", "slot": slot}
		# v0.6.8: two-line part rows (name in its tier colour, quality and lane below, tier pips)
		var b := ItemRow.empty(slot, _is_sel(sel)) if it.is_empty() else ItemRow.make(it, _is_sel(sel), {"equipped_mark": false})
		b.pressed.connect(_select.bind(sel))
		_slots.add_child(b)
	for i in GameState.tanks.size():
		var t: Dictionary = GameState.tanks[i]
		var fuel: String = t["fuel"]
		var label := "TANK %d: %s" % [i + 1, "(EMPTY)" if fuel == "" else String(FuelDB.FUELS[fuel]["name"])]
		var sel := {"kind": "tank", "mount": i}
		var b := _slots.list_button(label, FuelDB.icon_of(fuel), FuelDB.color_of(fuel) if fuel != "" else UITheme.TEXT_DIM, _select.bind(sel), _is_sel(sel))
		b.tooltip_text = "Tank mount %d" % (i + 1)
	var asel := {"kind": "armor"}
	_slots.list_button("ARMOR: " + String(ItemDB.ARMORS[GameState.armor_id]["name"]), "icon_armor", UITheme.TEXT, _select.bind(asel), _is_sel(asel))
	var lsel := {"kind": "loadouts"}
	var lb := _slots.list_button("LOADOUTS (%d SAVED)" % GameState.loadouts.size(), "icon_crate", UITheme.ACCENT, _select.bind(lsel), _is_sel(lsel))
	lb.tooltip_text = "Save, name and swap whole builds. No limit."


func _dropdown(items: Array, ratio: float) -> OptionButton:
	var o := OptionButton.new()
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.size_flags_stretch_ratio = ratio
	o.focus_mode = Control.FOCUS_NONE
	o.fit_to_longest_item = false
	o.clip_text = true
	o.custom_minimum_size = Vector2(0, 34)
	o.add_theme_font_size_override("font_size", 16)
	for t in items:
		o.add_item(String(t))
	return o


## The lane list follows the slot filter: that slot's lanes, or every lane.
func _refresh_lane_options() -> void:
	var f: String = _filter_ids[_filter_i]
	_lane_ids = [""]
	var names := ["ANY LANE"]
	var slots: Array = [f] if f != "" and f != "set" else ItemDB.SLOTS
	for slot in slots:
		for l in ItemDB.lanes_for_slot(slot):
			_lane_ids.append(l)
			var nm := String(ItemDB.ARCHETYPES[l]["name"]).to_upper()
			names.append(nm)
	_lane.clear()
	for t in names:
		_lane.add_item(t)
	var i := maxi(0, _lane_ids.find(_lane_f))
	_lane_f = _lane_ids[i]
	_lane.select(i)


## v0.9.55: the MORE list: [label, test]. A test is a word this tab knows, or a list of part conditions.
func _build_more() -> Array:
	var out := [["ANYTHING ELSE", ""], ["HAS A BEHAVIOR", "beh_any"], ["NO BEHAVIOR", "beh_none"], ["HAS AN EMPTY BEHAVIOR SLOT", "beh_empty"]]
	for b in ItemDB.BEHAVIORS:
		out.append(["BEHAVIOR: " + String(ItemDB.BEHAVIORS[b]["label"]).to_upper(), [PartTests.cond("beh", [b])]])
	for a in ItemDB.AFFIXES:
		out.append(["AFFIX: " + String(ItemDB.AFFIXES[a]["label"]).to_upper(), [PartTests.cond("affix", {"ids": [a], "n": 1, "roll": 0})]])
	out.append(["AN AFFIX ROLLED IN ITS TOP QUARTER", "roll_top"])
	out.append(["AN AFFIX FOR A LOADED FUEL", [PartTests.cond("affuel")]])
	for sid in SetDB.SETS:
		out.append(["SET: " + String(SetDB.SETS[sid]["name"]).to_upper(), [PartTests.cond("set", [sid])]])
	out.append(["A + PART", [PartTests.cond("plus")]])
	out.append(["TEMPERED", [PartTests.cond("temper", 1)]])
	out.append(["NOT TEMPERED", [PartTests.cond("temper", 1, true)]])
	out.append(["IN A SAVED LOADOUT", "loadout_in"])
	out.append(["IN NO SAVED LOADOUT", "loadout_out"])
	out.append(["AN ORDER WANTS IT", [PartTests.cond("order")]])
	out.append(["BEATS WHAT I WEAR ON ITS LANE", [PartTests.cond("wornlane")]])
	out.append(["MY KIT IS STRONGER WITH IT", [PartTests.cond("power")]])
	out.append(["DUPLICATES (KEEP BEST)", [PartTests.cond("dup_worse")]])
	return out


func _more_matches(it: Dictionary) -> bool:
	var t = _more_opts[_more_i][1]
	if t is Array:
		return PartTests.rule_matches({"conds": t}, it)
	var beh := String(it.get("behavior", ""))
	match String(t):
		"beh_any": return beh != ""
		"beh_none": return beh == ""
		"beh_empty": return beh == "" and GameState.can_mutate(it)
		"loadout_in": return GameState.in_loadout(int(it["uid"]))
		"loadout_out": return not GameState.in_loadout(int(it["uid"]))
		"roll_top": return (it.get("affixes", []) as Array).any(func(a): return PartTests.roll_pct(a, int(it["quality"])) >= 75.0) if (it.get("affixes", []) as Array).size() > 0 else false
	return true


## Every word a part can be found by: its name, slot, lane, quality, affixes, behavior and set.
func _find_words(it: Dictionary) -> String:
	var G := GameState
	var w := [G.item_name(it), String(ItemDB.SLOT_NAMES.get(G.item_slot(it), "")), "t%d" % G.item_tier(it), String(ItemDB.QUALITIES[clampi(int(it["quality"]), 0, 4)]["name"])]
	var lane := G.item_lane(it)
	if ItemDB.ARCHETYPES.has(lane):
		w.append(String(ItemDB.ARCHETYPES[lane]["name"]))
	for a in it.get("affixes", []):
		w.append(String(ItemDB.AFFIXES[a["id"]]["label"]))
	if ItemDB.BEHAVIORS.has(String(it.get("behavior", ""))):
		w.append(String(ItemDB.BEHAVIORS[it["behavior"]]["label"]))
	if SetDB.SETS.has(G.item_set(it)):
		w.append(String(SetDB.SETS[G.item_set(it)]["name"]))
	return " ".join(PackedStringArray(w)).to_lower()


func clear_stash_filters() -> void:
	_show_i = 0
	_tier_i = 0
	_filter_i = 0
	_lane_f = ""
	_qual_i = 0
	_more_i = 0
	_find_text = ""
	_show.select(0)
	_tier.select(0)
	_filter.select(0)
	_qual.select(0)
	_more.select(0)
	_find.text = ""
	_refresh_lane_options()
	_disarm()
	_refresh_stash()


func _item_matches_filter(it: Dictionary) -> bool:
	var qs: Array = QUAL_SETS[_qual_i]
	if not qs.is_empty() and not qs.has(clampi(int(it["quality"]), 0, 4)):
		return false
	if _more_i > 0 and not _more_matches(it):
		return false
	if _find_text != "":
		var words := _find_words(it)
		for part in _find_text.split(" ", false):
			if not words.contains(part):
				return false
	var f: String = _filter_ids[_filter_i]
	if f == "set" and GameState.item_set(it) == "":
		return false
	if f != "" and f != "set" and GameState.item_slot(it) != f:
		return false
	var uid := int(it["uid"])
	match _show_ids[_show_i]:
		"unequipped":
			if GameState.is_equipped(uid):
				return false
		"equipped":
			if not GameState.is_equipped(uid):
				return false
		"duplicates":
			if not PartTests.is_duplicate_worse(it):
				return false
		"locked":
			if not GameState.is_locked(it):
				return false
		"unlocked":
			if GameState.is_locked(it):
				return false
		"exotic":
			if not GameState.is_exotic(it):
				return false
		"keystone":
			if not ItemDB.part_def(String(it.get("base", ""))).has("keystone"):
				return false
	var ts: Array = TIER_SETS[_tier_i]
	if not ts.is_empty() and not ts.has(GameState.item_tier(it)):
		return false
	if _lane_f != "" and GameState.item_lane(it) != _lane_f:
		return false
	return true


func _refresh_stash() -> void:
	var items := sorted_stash(GameState.stash)
	match String(SORTS[_sort_i][0]):                 # v0.9.55
		"rank":
			items.sort_custom(func(a, b): return PartTests.rank(a, []) > PartTests.rank(b, []))
		"new":
			items.sort_custom(func(a, b): return int(a["uid"]) > int(b["uid"]))
		"temper":
			items.sort_custom(func(a, b): return GameState.temper_level(a) > GameState.temper_level(b))
		"affix":
			items.sort_custom(func(a, b): return (a.get("affixes", []) as Array).size() > (b.get("affixes", []) as Array).size())
	var shown := 0
	_mass_uids = []
	_lock_uids = []
	_unlock_uids = []
	var rows := []
	for it in items:
		if not _item_matches_filter(it):
			continue
		if GameState.shown_scrap_ok(it):            # v0.9.12: keystones too
			_mass_uids.append(int(it["uid"]))
		if not bool(it.get("eb_lock", false)):       # v0.9.84
			if GameState.is_locked(it):
				_unlock_uids.append(int(it["uid"]))
			else:
				_lock_uids.append(int(it["uid"]))
		rows.append(it)
		shown += 1
	# v0.8.3: rows are kept between rebuilds; only changed parts get a new one
	var sel_uid := int(_sel.get("uid", 0)) if _sel.get("kind", "") == "item" else 0
	_rows.fill(_stash, rows, sel_uid, func(uid: int): _select({"kind": "item", "uid": uid}))
	if _count:
		_count.text = "%d OF %d" % [shown, GameState.stash.size()]
	if shown == 0:
		var empty := GameState.stash.is_empty()
		var l := UITheme.label("NOTHING HERE YET. BUILD PARTS ON THE CRAFT TAB." if empty else "NO PART MATCHES THESE FILTERS.", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_stash.add_child(l)
	_refresh_mass()


func _armed() -> bool:
	return Time.get_ticks_msec() - _mass_armed_at < 5000


func _disarm() -> void:
	_mass_armed_at = -100000


func _refresh_mass() -> void:
	var n := _mass_uids.size()
	_mass.disabled = n == 0
	if _armed() and n > 0:
		_mass.text = "CONFIRM: SCRAP %d" % n
		_mass.add_theme_color_override("font_color", UITheme.BAD)
	else:
		_mass.text = "SCRAP SHOWN (%d)" % n
		_mass.remove_theme_color_override("font_color")
	if _lock_all:
		_lock_all.text = "LOCK SHOWN (%d)" % _lock_uids.size()
		_lock_all.disabled = _lock_uids.is_empty()
		_unlock_all.text = "UNLOCK SHOWN (%d)" % _unlock_uids.size()
		_unlock_all.disabled = _unlock_uids.is_empty()


## v0.6.7: the first press arms it (5 s), the second scraps everything the list shows that
## may go: never equipped, locked or loadout parts, nor exotics (v0.9.12: keystones may go).
func _mass_scrap() -> void:
	if _mass_uids.is_empty():
		return
	if not _armed():
		_mass_armed_at = Time.get_ticks_msec()
		_refresh_mass()
		_mass_timer.start(5.1)
		return
	_disarm()
	var sum := GameState.scrap_many(_mass_uids.duplicate(), true)
	Sfx.play("buy", -6.0)
	GameState.notify.emit("Scrapped %d part%s for %s" % [int(sum["n"]), "" if int(sum["n"]) == 1 else "s", GameState.gains_text(sum).to_lower()], UITheme.ARMOR)
	_rebuild()


## v0.8.6: the stash in list order (slot, then tier, quality and lane value, best first). The keys
## are worked out once a part, not twice a comparison (a few hundred parts sorted in ~4 ms, was ~25).
static func sorted_stash(stash: Array) -> Array:
	var keyed := []
	for it in stash:
		var si := ItemDB.SLOTS.find(GameState.item_slot(it))
		keyed.append([99 if si == -1 else si, -GameState.item_tier(it), -int(it["quality"]), -GameState.item_primary_lane(it), it])
	keyed.sort_custom(func(a, b):
		for k in 4:
			if a[k] != b[k]:
				return a[k] < b[k]
		return false)
	var out := []
	for e in keyed:
		out.append(e[4])
	return out


func _sort_items(a: Dictionary, b: Dictionary) -> bool:
	var sa := ItemDB.SLOTS.find(GameState.item_slot(a))
	var sb := ItemDB.SLOTS.find(GameState.item_slot(b))
	if sa == -1:
		sa = 99
	if sb == -1:
		sb = 99
	if sa != sb:
		return sa < sb
	if GameState.item_tier(a) != GameState.item_tier(b):
		return GameState.item_tier(a) > GameState.item_tier(b)
	if int(a["quality"]) != int(b["quality"]):
		return int(a["quality"]) > int(b["quality"])
	return GameState.item_primary_lane(a) > GameState.item_primary_lane(b)


# ======================================================================= details
func _refresh_details() -> void:
	_details.clear()
	match _sel["kind"]:
		"slot":
			_item_details(GameState.find_item(int(GameState.equipped.get(_sel["slot"], 0))))
		"item":
			var it := GameState.find_item(int(_sel["uid"]))
			if it.is_empty():
				_sel = {"kind": "slot", "slot": "line"}
				_refresh_details()
				return
			_item_details(it)
		"tank":
			if int(_sel["mount"]) >= GameState.tanks.size():   # v0.6.2: that mount went away (loadout swap, re-forge)
				_sel = {"kind": "slot", "slot": "line"}
				_refresh_details()
				return
			_tank_details(int(_sel["mount"]))
		"armor":
			_armor_details()
		"loadouts":
			_loadouts_details()


func _item_details(it: Dictionary) -> void:
	if it.is_empty():
		_details.note("EMPTY SLOT")
		return
	var p := ItemDB.part_def(it["base"])
	var slot: String = p["slot"]
	var sid: String = p.get("set", "")
	var q: Dictionary = ItemDB.QUALITIES[it["quality"]]
	var ptier := GameState.item_tier(it)
	_details.header(GameState.item_name(it), GameState.item_color(it),
		ItemDB.SLOT_ICONS[slot], ("%s · %s · %s (%d affix%s)" % [ItemDB.SLOT_NAMES[slot], GameState.tier_text(it), q["name"], (it["affixes"] as Array).size(), "" if (it["affixes"] as Array).size() == 1 else "es"]) if ptier >= 0 else "")
	var lines := [GameState.item_primary_text(it)]
	var eq_uid := int(GameState.equipped.get(slot, 0))
	if ItemDB.SLOTS.has(slot) and eq_uid != it["uid"]:
		var eq := GameState.find_item(eq_uid)
		if not eq.is_empty():
			var d := GameState.item_primary_lane(it) - GameState.item_primary_lane(eq)
			if absf(d) > 0.001:
				lines.append("[color=%s]%s %s vs equipped[/color]" % ["#8fe06a" if d > 0 else "#ff4a3a", "▲" if d > 0 else "▼",
					("%.2f" % absf(d)) if absf(d) < 1.0 else ("%.1f" % absf(d))])
	lines.append_array(GameState.item_lane_lines(it))
	for a in it.get("affixes", []):
		var great := String(it.get("great", "")) == String(a["id"])       # v0.9.34
		lines.append("[color=#ffb43b]%s:[/color] %s%s" % [String(ItemDB.AFFIXES[a["id"]]["label"]).to_upper(), GameState.affix_text(a),
			"  [color=#ffe08a]◆ GREATER ROLL (SET IN REFINE FOR BLACK ICHOR; A REROLL LOSES IT)[/color]" if great else ""])
	if it.get("behavior", "") != "" and ItemDB.BEHAVIORS.has(it["behavior"]):
		var bd: Dictionary = ItemDB.BEHAVIORS[it["behavior"]]
		lines.append("[color=#c070ff]* %s:[/color] %s" % [String(bd["label"]).to_upper(), bd["desc"]])
	if sid != "":
		var sd: Dictionary = SetDB.SETS[sid]
		var owned := _set_pieces_equipped(sid)
		lines.append("")
		lines.append("[color=#%s]SET: %s (%d/5 equipped)[/color]" % [SetDB.set_color(sid).to_html(false), String(sd["name"]).to_upper(), owned])
		for tier in [2, 3, 4]:
			var on: bool = owned >= tier
			lines.append("[color=%s]%d: %s[/color]" % ["#8fe06a" if on else "#a8977c", tier, sd["bonus"][tier]["text"]])
		if SetDB.flare_text(sid) != "":
			lines.append("[color=%s]T5: %s[/color]" % ["#8fe06a" if GameState.item_tier(it) >= 5 else "#a8977c", SetDB.flare_text(sid)])
	lines.append("")
	lines.append("[color=#a8977c]%s[/color]" % p.get("desc", ""))
	_details.text("\n".join(PackedStringArray(lines)))
	var equipped := GameState.is_equipped(it["uid"])
	var cat := GameState.crew_of(int(it["uid"]))     # v0.7.0: worn by a cat on the crew
	var cat_away := not cat.is_empty() and GameState.crew_away(cat)
	if not cat.is_empty():
		_details.note(("OUT WITH %s ON AN EXPEDITION. IT'S BACK WHEN THE TRIP ENDS." if cat_away else "WORN BY %s (CREW TAB). EQUIPPING IT TAKES IT OFF THEM.") % String(cat["name"]).to_upper()
			+ " A PART A CAT WEARS CAN'T BE SCRAPPED.", UITheme.ACCENT)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	_details.add_child(row)
	if not equipped:
		var eb := UITheme.button("EQUIP" if cat.is_empty() else ("OUT WITH " + String(cat["name"]).to_upper() if cat_away else "TAKE FROM " + String(cat["name"]).to_upper()))
		eb.disabled = false                   # v0.9.7: pressing it says why when it can't (out on a trip)
		if cat_away:
			eb.tooltip_text = "Out with %s on an expedition until the trip ends (CREW tab: RECALL brings it home now)." % cat["name"]
		eb.clip_text = true
		eb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		eb.custom_minimum_size = Vector2(0, 38)
		eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		eb.size_flags_stretch_ratio = 1.6
		eb.pressed.connect(_equip.bind(it["uid"]))
		row.add_child(eb)
	var user_lock := GameState.is_locked(it)
	var lk := UITheme.button(("UNLOCK" if user_lock else "LOCK") + "  [SPACE]")
	lk.name = "LockButton"
	lk.custom_minimum_size = Vector2(0, 38)
	lk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lk.clip_text = true
	lk.tooltip_text = "A locked part can't be scrapped, broken down or mass-scrapped. You can still wear, refine and re-forge it. Space does the same."
	lk.pressed.connect(_toggle_lock.bind(int(it["uid"])))
	row.add_child(lk)
	if ItemDB.SLOTS.has(GameState.item_slot(it)) and not GameState._is_keystone(it) and not GameState.is_exotic(it):   # v0.9.47: an order for one part
		var ob := _details.action("ORDER A BETTER ONE OF THESE", {}, func():
			var oid := GameState.order_better_part(int(it["uid"]))
			if oid != "":
				GameState.notify.emit("Ordered: the 8-Ball farms a better one. Set what it must have in the Showroom (CUSTOM).", UITheme.ACCENT))
		ob.name = "OrderBetter"
		ob.tooltip_text = "An order for this one slot: a part on this lane at your top tier. The affixes this part has become its wants; mark them MUST, and set a roll or a quality floor, in the Showroom's custom builder."
	var locked := GameState.in_loadout(int(it["uid"]))
	if not cat.is_empty():
		pass                          # (said above: a part on the crew can't be scrapped)
	elif user_lock and not equipped:
		_details.note("LOCKED: IT CAN'T BE SCRAPPED OR BROKEN DOWN UNTIL YOU UNLOCK IT.", UITheme.ACCENT)
	elif not equipped and not locked:
		var extra := ""
		var lane := GameState.item_lane(it)
		if lane != "" and not GameState.lane_blueprints.has(lane):
			extra += ", LEARN %s LANE" % String(ItemDB.ARCHETYPES[lane]["name"]).to_upper()
		var mg := int(EndgameDB.MUTAGEN_SCRAP[clampi(int(it["quality"]), 0, 4)])
		if mg > 0:
			extra += ", +%d CHEM" % (mg * Balance.MUTAGEN_CHEM)
		if sid != "":
			_details.action("BREAK DOWN  +%d FAVOR%s" % [GameState.shard_value(it), extra], {}, _scrap.bind(it["uid"]))
		else:
			_details.action("SCRAP  +" + GameState.scrap_text(it) + extra, {}, _scrap.bind(it["uid"]))
	elif locked and not equipped:
		_details.note("IN A SAVED LOADOUT, SO IT CAN'T BE SCRAPPED. EDIT OR DELETE THAT LOADOUT FIRST.", UITheme.ACCENT)
	else:
		_details.note("EQUIPPED, SO IT CAN'T BE SCRAPPED.")
	# v0.7.7: refining has its own tab
	var rb := _details.action("REFINE THIS PART", {}, _refine.bind(int(it["uid"])), true, "icon_bench")
	rb.name = "RefineThis"


func _set_pieces_equipped(sid: String) -> int:
	var n := 0
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		if GameState.item_set(it) == sid:
			n += 1
	return n


func _tank_details(mount: int) -> void:
	var t: Dictionary = GameState.tanks[mount]
	var fuel: String = t["fuel"]
	_details.header("Tank mount %d" % (mount + 1), FuelDB.color_of(fuel) if fuel != "" else UITheme.TEXT_DIM, FuelDB.icon_of(fuel),
		"empty" if fuel == "" else String(FuelDB.FUELS[fuel]["tank"]))
	var lo := GameState.compute_loadout()
	for prof in lo["tanks"]:
		if prof["fuel"] == fuel:
			_details.stat("Fuel", prof["name"], prof["color"])
			_details.stat("Capacity", "%d units" % int(prof["capacity"]))
			_details.stat("Regen", "%.1f/s" % prof["regen"])
			_details.stat("Stack damage", "%.2f / tick" % prof["dmg"])
			_details.stat("Burn", "%.1f s" % prof["burn"])
			_details.stat("Heat per unit", "%.2f" % prof["heat"])
			_details.stat("vs H / S / A", "x%.2f / x%.2f / x%.2f" % [prof["mult_health"], prof["mult_shield"], prof["mult_armor"]])
	_details.sep()
	_details.note("LOAD A FUEL (ONE TANK PER BUILT STILL):", UITheme.ACCENT)
	for fid in GameState.built_fuels():
		if fid == fuel:
			continue
		_details.action("LOAD " + String(FuelDB.FUELS[fid]["name"]).to_upper(), {}, _load_fuel.bind(mount, fid), true, FuelDB.icon_of(fid))
	if mount > 0 and fuel != "":
		_details.action("EMPTY THIS MOUNT", {}, _load_fuel.bind(mount, ""))
	if GameState.built_fuels().size() <= 1:
		_details.note("BUILD MORE STILLS IN PRODUCTION TO UNLOCK FUELS. EXTRA MOUNTS COME FROM THE CHASSIS (HIGHER TIERS, THE RACK LANE).")


func _armor_details() -> void:
	_details.header("Armor", UITheme.SHIELD, "icon_armor", "one piece worn · caps: 10 temp HP, 2/s regen")
	for id in ItemDB.ARMORS:
		var a: Dictionary = ItemDB.ARMORS[id]
		var owned := GameState.owned_armors.has(id)
		var label := "%s  (%d HP @ %.2f/S)" % [String(a["name"]).to_upper(), int(a["pool"]), a["regen"]]
		if id == GameState.armor_id:
			_details.note("WORN: " + label, UITheme.GOOD)
		elif owned:
			_details.action("WEAR " + label, {}, _armor.bind(id))
		else:
			_details.action("BUY " + label, {"cash": int(a["cost"])}, _armor.bind(id))
	_details.sep()
	_details.header("Truck & Armor Bay", UITheme.ACCENT, "icon_wagon", "applies to You & all Crew cats")
	_details.upgrade_row("plating")
	_details.upgrade_row("vitality")
	_details.upgrade_row("winch")


# ======================================================================= loadouts
func _loadouts_details() -> void:
	_details.header("Loadouts", UITheme.ACCENT, "icon_crate", "%d saved · no limit · saved parts can't be scrapped" % GameState.loadouts.size())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	_details.add_child(row)
	var name_edit := UITheme.line_edit("NAME THIS BUILD")
	row.add_child(name_edit)
	var save := UITheme.button("SAVE GUN")
	save.custom_minimum_size = Vector2(0, 34)
	save.pressed.connect(func(): _save_loadout(name_edit.text))
	name_edit.text_submitted.connect(func(t): _save_loadout(t))
	row.add_child(save)
	for i in GameState.loadouts.size():
		var l: Dictionary = GameState.loadouts[i]
		var missing := GameState.loadout_missing(i)
		var t := "%s · %s" % [l["name"], GameState.loadout_tag(l)]
		if not missing.is_empty():
			t += " · MISSING %d" % missing.size()
		_details.list_button(t, "icon_crate", UITheme.BAD if not missing.is_empty() else UITheme.TEXT, _pick_loadout.bind(i), i == _lo_sel)
		if i == _lo_sel:
			_loadout_controls(i)
	if GameState.loadouts.is_empty():
		_details.note("NOTHING SAVED YET. NAME THE GUN YOU HAVE ON AND PRESS SAVE GUN.")
	_details.sep()
	_import_block()


func _loadout_controls(i: int) -> void:
	var l: Dictionary = GameState.loadouts[i]
	var box := PanelKit.new()
	box.add_theme_constant_override("separation", 3)
	_details.add_child(box)
	var lines := []
	for slot in ItemDB.SLOTS:
		if not l["parts"].has(slot):
			continue
		var it := GameState.find_item(int(l["parts"][slot]))
		var nm := "[color=#ff4a3a]MISSING[/color]" if it.is_empty() else GameState.item_name(it).to_upper() + ((" " + GameState.tier_text(it)) if GameState.item_tier(it) > 0 else "")
		lines.append("[color=#a8977c]%s:[/color] %s" % [String(ItemDB.SLOT_NAMES[slot]).to_upper(), nm])
	for j in l["tanks"].size():
		var tk: Dictionary = l["tanks"][j]
		var fuel := "(EMPTY)" if tk["fuel"] == "" or not FuelDB.FUELS.has(tk["fuel"]) else String(FuelDB.FUELS[tk["fuel"]]["name"]).to_upper()
		lines.append("[color=#a8977c]TANK %d:[/color] %s" % [j + 1, fuel])
	lines.append("[color=#a8977c]ARMOR:[/color] %s" % String(ItemDB.ARMORS.get(l["armor"], {"name": "?"})["name"]).to_upper())
	if String(l.get("note", "")) != "":
		lines.append("[color=#ffb43b]NOTE:[/color] " + String(l["note"]))
	box.text("\n".join(PackedStringArray(lines)))
	box.action("PUT THIS ON THE GUN", {}, _apply_loadout.bind(i), true, "icon_crate")
	box.action("SAVE CURRENT GUN OVER IT", {}, _overwrite_loadout.bind(i))
	var ob := box.action("ORDER THIS BUILD", {}, _order_loadout.bind(i), true, "icon_shoggoth")   # v0.9.18
	ob.name = "OrderLoadout"
	ob.tooltip_text = "Makes a custom order from this loadout (its lanes, set, keystone, affixes, behaviors, exotic and fuels) in the Showroom, where you can change it and ORDER IT for the 8-Ball."
	var r1 := HBoxContainer.new()
	r1.add_theme_constant_override("separation", 4)
	box.add_child(r1)
	var rn := UITheme.line_edit("NEW NAME", l["name"])
	r1.add_child(rn)
	var rb := UITheme.button("RENAME")
	rb.custom_minimum_size = Vector2(0, 34)
	rb.pressed.connect(func(): _rename_loadout(i, rn.text))
	rn.text_submitted.connect(func(t): _rename_loadout(i, t))
	r1.add_child(rb)
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 4)
	box.add_child(r2)
	var ne := UITheme.line_edit("NOTE (WHAT IT'S FOR)", l.get("note", ""), 120)
	r2.add_child(ne)
	var nb := UITheme.button("NOTE")
	nb.custom_minimum_size = Vector2(0, 34)
	nb.pressed.connect(func(): _note_loadout(i, ne.text))
	ne.text_submitted.connect(func(t): _note_loadout(i, t))
	r2.add_child(nb)
	var r3 := HBoxContainer.new()
	r3.add_theme_constant_override("separation", 4)
	box.add_child(r3)
	for spec in [["UP", _move_loadout.bind(i, -1), i > 0], ["DOWN", _move_loadout.bind(i, 1), i < GameState.loadouts.size() - 1],
			["CLONE", _duplicate_loadout.bind(i), true], [("SURE?" if _lo_confirm == i and _lo_confirm_name == String(l.get("name", "")) else "DELETE"), _delete_loadout.bind(i), true]]:
		var b := UITheme.button(spec[0])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 34)
		b.disabled = not spec[2]
		b.pressed.connect(spec[1])
		if spec[0] == "SURE?":
			b.add_theme_color_override("font_color", UITheme.BAD)
		r3.add_child(b)
	var code := GameState.build_code(l)
	var r4 := HBoxContainer.new()
	r4.add_theme_constant_override("separation", 4)
	box.add_child(r4)
	var ce := UITheme.line_edit("", code, 0)
	ce.editable = true
	ce.select_all_on_focus = true
	r4.add_child(ce)
	var cb := UITheme.button("COPY CODE")
	cb.custom_minimum_size = Vector2(0, 34)
	cb.pressed.connect(func(): _copy_code(code))
	r4.add_child(cb)
	box.sep()


func _import_block() -> void:
	_details.note("IMPORT A BUILD CODE: SEE WHAT IT ASKS FOR, AND SAVE IT AS A LOADOUT FROM YOUR BEST MATCHING PARTS.", UITheme.TEXT)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	_details.add_child(row)
	var e := UITheme.line_edit("PASTE MMM4: CODE", _import_code, 0)
	e.select_all_on_focus = true
	row.add_child(e)
	var rb := UITheme.button("READ")
	rb.custom_minimum_size = Vector2(0, 34)
	rb.pressed.connect(func(): _read_code(e.text))
	e.text_submitted.connect(func(t): _read_code(t))
	row.add_child(rb)
	if _import_code == "":
		return
	var rows := GameState.wishlist(_import_code)
	if rows.is_empty():
		_details.note("THAT ISN'T A v0.4 BUILD CODE.", UITheme.BAD)
		return
	var lines := []
	for r in rows:
		var want := "%s %s" % [String(ItemDB.QUALITIES[clampi(int(r["quality"]), 0, 4)]["name"]), r["want"]]
		var aff := []
		for a in r["affixes"]:
			if ItemDB.AFFIXES.has(String(a[0])):
				aff.append(GameState.affix_text({"id": String(a[0]), "value": float(a[1])}))
		var have: Dictionary = r["have"]
		lines.append("[color=#a8977c]%s:[/color] %s%s\n   [color=%s]%s[/color]" % [String(ItemDB.SLOT_NAMES[r["slot"]]).to_upper(), want.to_upper(),
			(" (" + ", ".join(PackedStringArray(aff)).to_upper() + ")") if not aff.is_empty() else "",
			"#8fe06a" if not have.is_empty() else "#ff4a3a",
			("HAVE: " + GameState.item_name(have).to_upper() + " " + GameState.tier_text(have)) if not have.is_empty() else "NOT OWNED YET: FARM IT"])
	_details.text("\n".join(PackedStringArray(lines)))
	_details.action("SAVE AS LOADOUT", {}, _import_loadout)


func _pick_loadout(i: int) -> void:
	_lo_sel = -1 if _lo_sel == i else i
	_lo_confirm = -1
	Sfx.play("ui_click", -10.0)
	_refresh_details()


func _save_loadout(nm: String) -> void:
	_lo_sel = GameState.save_loadout(nm)
	Sfx.play("craft", -8.0)
	GameState.notify.emit("Loadout saved: " + String(GameState.loadouts[_lo_sel]["name"]), UITheme.GOOD)


func _apply_loadout(i: int) -> void:
	var missing := GameState.apply_loadout(i)
	Sfx.play("craft", -6.0)
	if missing.is_empty():
		GameState.notify.emit("Loadout on: " + String(GameState.loadouts[i]["name"]), UITheme.GOOD)
	else:
		GameState.blocked("Loadout on, but not its %s: %s (kept what was equipped there)" % [", ".join(PackedStringArray(missing.map(func(s): return String(ItemDB.SLOT_NAMES.get(s, s)).to_lower()))),
			"gone, or out with the crew" if missing.size() > 1 else "it's gone, or out with the crew"])


## v0.9.18: a custom order from a saved loadout, opened in the Showroom.
func _order_loadout(i: int) -> void:
	var id := GameState.new_custom_ad_from_loadout(i)
	if id == "":
		return
	Sfx.play("buy", -8.0)
	var n: Node = get_parent()
	while n != null and not n.has_method("showroom_ad"):
		n = n.get_parent()
	if n != null:
		n.showroom_ad(id)


func _overwrite_loadout(i: int) -> void:
	GameState.overwrite_loadout(i)
	Sfx.play("craft", -8.0)
	GameState.notify.emit("Loadout updated: " + String(GameState.loadouts[i]["name"]), UITheme.GOOD)


func _rename_loadout(i: int, nm: String) -> void:
	GameState.rename_loadout(i, nm)


func _note_loadout(i: int, t: String) -> void:
	GameState.set_loadout_note(i, t.strip_edges())


func _move_loadout(i: int, step: int) -> void:
	_lo_sel = GameState.move_loadout(i, step)


func _duplicate_loadout(i: int) -> void:
	_lo_sel = GameState.duplicate_loadout(i)


func _delete_loadout(i: int) -> void:
	# v0.9.94: SURE? is for the loadout it was pressed on. The hands save and drop loadouts (an order's, a finished
	# build's): if the one in this place is another one now, the second press asks again and deletes nothing.
	var nm := String(GameState.loadouts[i].get("name", "")) if i >= 0 and i < GameState.loadouts.size() else ""
	if _lo_confirm != i or _lo_confirm_name != nm:
		_lo_confirm = i
		_lo_confirm_name = nm
		_refresh_details()
		return
	_lo_confirm = -1
	_lo_sel = -1
	GameState.delete_loadout(i)


func _copy_code(code: String) -> void:
	DisplayServer.clipboard_set(code)
	GameState.notify.emit("Build code copied", UITheme.GOOD)


func _read_code(code: String) -> void:
	_import_code = code.strip_edges()
	_refresh_details()


func _import_loadout() -> void:
	var i := GameState.import_code(_import_code)
	if i >= 0:
		_lo_sel = i
		_import_code = ""
		GameState.notify.emit("Imported as a loadout", UITheme.GOOD)


# ======================================================================= stats
func _refresh_stats() -> void:
	_stats.clear()
	var lo := GameState.compute_loadout()
	_stats.stat("Flow" + ("" if lo["tank_malus"] <= 0.0 else " (-%d%% extra tanks)" % int(lo["tank_malus"] * 100)), "%.1f units/s" % lo["flow"])
	_stats.stat("Cone / range", "%d° / %d" % [int(lo["cone"]), int(lo["range"])])
	_stats.stat("Heat cap / cooling", "%d / %d/s" % [int(lo["heat_cap"]), int(lo["cool"])], UITheme.HOT)
	_stats.stat("Holds fire", GameState.hold_text(lo).to_lower(), UITheme.HOT)      # v0.9.9: the hold limit
	_stats.stat("Peak DPS per target (tank 1)", str(int(lo["peak_dps"])), UITheme.HOT)
	# v0.9.86: the score. One number for the whole kit, at the place picked on the Map; and where the Shoggoth
	# was last forced home with this build there, when it has flown it.
	_stats.stat("Holds threat", GameState.kit_holds_text(), UITheme.GOOD)
	_stats.stat("HP / temp HP", "%d / %d" % [Balance.PLAYER_MAX_HP + int(lo.get("bonus_hp", 0)), int(lo["armor_pool"])], UITheme.SHIELD)
	if not (lo.get("capped", []) as Array).is_empty():                  # v0.9.21
		_stats.stat("Capped", ", ".join(PackedStringArray((lo["capped"] as Array).map(func(c): return String(ItemDB.STATS.get(c, {}).get("label", c))))), UITheme.HOT)
	for prof in lo["tanks"]:
		_stats.stat(prof["name"], "%d cap  %.1f/s" % [int(prof["capacity"]), prof["regen"]], prof["color"])
	if not lo.get("lanes", []).is_empty():
		_stats.note("LANES: " + ", ".join(PackedStringArray(lo["lanes"])).to_upper(), UITheme.ACCENT)
	for b in lo["behavior_ids"]:
		if ItemDB.BEHAVIORS.has(b):
			_stats.stat("* " + String(ItemDB.BEHAVIORS[b]["label"]), "active", Color("c070ff"))
	for line in lo["set_lines"]:
		_stats.note(line, Color("9fe8ff"))


# ======================================================================= actions
func _equip(uid: int) -> void:
	GameState.equip(uid)
	Sfx.play("craft", -10.0, 0.1)


func _scrap(uid: int) -> void:
	var it := GameState.find_item(uid)
	var is_set := GameState.item_set(it) != ""
	var got := "" if it.is_empty() or is_set else GameState.scrap_text(it)
	var v := GameState.scrap(uid)
	Sfx.play("buy", -6.0)
	_sel = {"kind": "slot", "slot": "line"}
	if v > 0:
		if is_set:
			GameState.notify.emit("Broken down for %d favor with %s" % [v, WorldDB.FACTIONS[GameState.set_faction(GameState.item_set(it))]["name"] if GameState.set_faction(GameState.item_set(it)) != "" else "nobody"], UITheme.SHARDS)
		else:
			GameState.notify.emit("Scrapped for " + got.to_lower(), UITheme.ARMOR)


## v0.9.17: show the stash through one of the show filters (every bulk scrap is SCRAP SHOWN).
func show_filter(id: String) -> void:
	var i := _show_ids.find(id)
	if i < 0:
		return
	_show.select(i)
	_show.item_selected.emit(i)


func _refine(uid: int) -> void:
	var n: Node = get_parent()
	while n != null and not n.has_method("refine"):
		n = n.get_parent()
	if n != null:
		n.refine(uid)


## v0.7.7: Space locks or unlocks the selected part (not while typing a loadout name).
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or _sel.get("kind", "") != "item":
		return
	if not (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE):
		return
	var f := get_viewport().gui_get_focus_owner()
	if f is LineEdit or f is TextEdit or get_viewport().gui_get_hovered_control() is LineEdit:
		return
	if GameState.find_item(int(_sel["uid"])).is_empty():
		return
	_toggle_lock(int(_sel["uid"]))
	get_viewport().set_input_as_handled()


func _toggle_lock(uid: int) -> void:
	var it := GameState.find_item(uid)
	GameState.set_locked(uid, not GameState.is_locked(it))
	Sfx.play("ui_click", -6.0)


func _load_fuel(mount: int, fid: String) -> void:
	GameState.set_tank_fuel(mount, fid)
	Sfx.play("craft", -10.0)


func _armor(id: String) -> void:
	if GameState.buy_or_select_armor(id):
		Sfx.play("buy", -6.0)
