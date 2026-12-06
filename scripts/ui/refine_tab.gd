class_name RefineTab
extends Control
## v0.7.7: the REFINE tab (it used to be a page of the Workbench in the Production tab).
## Left: filters and the parts they let through. Right, in two columns: the picked part (its
## lines, quality upgrade, Mutate, Re-forge) and its affixes (Reroll, Optimize).
## The actions are WorkbenchPanel's; the filters are this tab's own and are kept while you
## switch tabs.

const SHOW := ["ALL PARTS", "EQUIPPED", "UNEQUIPPED", "DUPLICATES (KEEP BEST)", "LOCKED", "IN A LOADOUT", "HAS A BEHAVIOR", "CAN UPGRADE"]
const SHOW_IDS := ["all", "equipped", "unequipped", "duplicates", "locked", "loadout", "behavior", "upgradable"]
const SLOT_IDS := ["", "line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud", "set"]
const TIER_SETS := LoadoutTab.TIER_SETS       # v0.9.78: the Loadout tab's list (this one stopped at T4, with T3 & T4)
const TIER_NAMES := LoadoutTab.TIER_NAMES
const SORTS := ["SORT: SLOT", "SORT: TIER", "SORT: QUALITY", "SORT: NEWEST"]

var wb := WorkbenchPanel.new()
var show_i := 0
var slot_i := 0
var tier_i := 0
var quality_i := 0                   # 0 = any, then quality + 1
var lane_f := ""
var affix_f := ""                    # "" = any, "-" = no affixes
var sort_i := 0

var _show: OptionButton
var _slot: OptionButton
var _tier: OptionButton
var _quality: OptionButton
var _lane: OptionButton
var _affix: OptionButton
var _sort: OptionButton
var _lane_ids: Array = [""]
var _affix_ids: Array = [""]
var _count: Label
var _list: VBoxContainer
var _rows := RowCache.new()          # v0.8.3
var _list_scroll: ScrollContainer
var _part: PanelKit
var _affixes: PanelKit
var _part_scroll: ScrollContainer
var _affix_scroll: ScrollContainer
var _kit: PanelKit                   # deferred rebuilds only
var shown: Array = []                # uids the list shows, in order (tests read it)


func _ready() -> void:
	wb.host = self
	wb.sub = "REFINE"
	var left := VBoxContainer.new()
	left.position = Vector2(0, 0)
	left.size = Vector2(330, 600)
	left.add_theme_constant_override("separation", 4)
	add_child(left)
	_show = _dropdown(SHOW, "Which parts to list. CAN UPGRADE: below Malevolent quality.")
	_show.item_selected.connect(func(i): show_i = i; _refresh_list())
	_tier = _dropdown(TIER_NAMES, "One tier, a tier and everything below it, or a tier and everything above it.")
	_tier.item_selected.connect(func(i): tier_i = i; _refresh_list())
	left.add_child(_row([_show, _tier], [1.3, 1.0]))
	var slot_names := []
	for f in SLOT_IDS:
		slot_names.append("ALL SLOTS" if f == "" else ("SET PIECES" if f == "set" else String(ItemDB.SLOT_NAMES[f]).to_upper()))
	_slot = _dropdown(slot_names, "One slot, or only set pieces.")
	_slot.item_selected.connect(func(i):
		slot_i = i
		lane_f = ""
		_fill_lanes()
		_refresh_list())
	_lane = _dropdown(["ANY LANE"], "One lane (follows the slot).")
	_lane.item_selected.connect(func(i): lane_f = _lane_ids[i]; _refresh_list())
	left.add_child(_row([_slot, _lane], [1.0, 1.0]))
	var qn := ["ANY QUALITY"]
	for q in ItemDB.QUALITIES:
		qn.append(String(q["name"]).to_upper())
	_quality = _dropdown(qn, "One quality.")
	_quality.item_selected.connect(func(i): quality_i = i; _refresh_list())
	_affix = _dropdown(["ANY AFFIX"], "Parts carrying this affix (or none at all).")
	_affix.item_selected.connect(func(i): affix_f = _affix_ids[i]; _refresh_list())
	left.add_child(_row([_quality, _affix], [1.0, 1.0]))
	_sort = _dropdown(SORTS, "How the list is ordered.")
	_sort.item_selected.connect(func(i): sort_i = i; _refresh_list())
	var reset := UITheme.button("CLEAR")
	reset.name = "ClearFilters"
	reset.custom_minimum_size = Vector2(0, 34)
	reset.add_theme_font_size_override("font_size", 15)
	reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset.tooltip_text = "Show every part again."
	reset.pressed.connect(clear_filters)
	left.add_child(_row([_sort, reset], [1.3, 0.7]))
	_count = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	left.add_child(_count)
	_list_scroll = ScrollContainer.new()
	_list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(_list_scroll)
	_list = VBoxContainer.new()
	_list.name = "Parts"
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 3)
	_list_scroll.add_child(_list)

	_part_scroll = _column(Vector2(340, 0), 328)
	_part = PanelKit.new()
	_part.name = "Part"
	_part_scroll.add_child(_part)
	_affix_scroll = _column(Vector2(676, 0), 322)
	_affixes = PanelKit.new()
	_affixes.name = "Affixes"
	_affix_scroll.add_child(_affixes)

	_fill_lanes()
	_fill_affixes()
	_kit = PanelKit.new()
	_kit.visible = false
	add_child(_kit)
	_kit.watch = self                  # v0.8.3: rebuild only while this tab is open
	GameState.changed.connect(_on_gs_changed)
	GameState.wallet_changed.connect(_on_wallet_changed)    # v0.8.3: prices
	_rebuild()


func _on_gs_changed() -> void:
	_kit.request_change(_rebuild)


func _on_wallet_changed() -> void:
	_kit.request_soft(_rebuild, 3.0)


func _column(at: Vector2, w: float) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.position = at
	sc.size = Vector2(w, 600)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
	return sc


func _row(items: Array, ratios: Array) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 3)
	for i in items.size():
		(items[i] as Control).size_flags_stretch_ratio = float(ratios[i])
		h.add_child(items[i])
	return h


func _dropdown(items: Array, tip: String) -> OptionButton:
	var o := OptionButton.new()
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.focus_mode = Control.FOCUS_NONE
	o.fit_to_longest_item = false
	o.clip_text = true
	o.custom_minimum_size = Vector2(0, 34)
	o.add_theme_font_size_override("font_size", 15)
	o.tooltip_text = tip
	for t in items:
		o.add_item(String(t))
	return o


func refresh_panel() -> void:
	_kit.request_rebuild(_rebuild)


func _rebuild() -> void:
	_refresh_list()
	_refresh_details()


## Opens on a part (from elsewhere, e.g. the Loadout tab), clearing filters that would hide it.
func pick(uid: int) -> void:
	var it := GameState.find_item(uid)
	if it.is_empty():
		return
	if not matches(it):
		clear_filters()
	wb.refine_uid = uid
	_rebuild()


func clear_filters() -> void:
	show_i = 0
	slot_i = 0
	tier_i = 0
	quality_i = 0
	lane_f = ""
	affix_f = ""
	_show.select(0)
	_slot.select(0)
	_tier.select(0)
	_quality.select(0)
	_fill_lanes()
	_fill_affixes()
	_refresh_list()


func _fill_lanes() -> void:
	var f: String = SLOT_IDS[slot_i]
	_lane_ids = [""]
	var names := ["ANY LANE"]
	var slots: Array = [f] if f != "" and f != "set" else ItemDB.SLOTS
	for slot in slots:
		for l in ItemDB.lanes_for_slot(slot):
			_lane_ids.append(l)
			names.append(String(ItemDB.ARCHETYPES[l]["name"]).to_upper())
	_lane.clear()
	for t in names:
		_lane.add_item(t)
	var i := maxi(0, _lane_ids.find(lane_f))
	lane_f = _lane_ids[i]
	_lane.select(i)


func _fill_affixes() -> void:
	_affix_ids = ["", "-"]
	var names := ["ANY AFFIX", "NO AFFIXES"]
	var ids := ItemDB.AFFIXES.keys()
	ids.sort_custom(func(a, b): return String(ItemDB.AFFIXES[a]["label"]) < String(ItemDB.AFFIXES[b]["label"]))
	for id in ids:
		_affix_ids.append(id)
		names.append(String(ItemDB.AFFIXES[id]["label"]).to_upper())
	_affix.clear()
	for t in names:
		_affix.add_item(t)
	var i := maxi(0, _affix_ids.find(affix_f))
	affix_f = _affix_ids[i]
	_affix.select(i)


## True when a part passes every filter.
func matches(it: Dictionary) -> bool:
	var uid := int(it["uid"])
	match SHOW_IDS[show_i]:
		"equipped":
			if not GameState.is_equipped(uid):
				return false
		"unequipped":
			if GameState.is_equipped(uid):
				return false
		"duplicates":
			if not PartTests.is_duplicate_worse(it):
				return false
		"locked":
			if not GameState.is_locked(it):
				return false
		"loadout":
			if not GameState.in_loadout(uid):
				return false
		"behavior":
			if String(it.get("behavior", "")) == "":
				return false
		"upgradable":
			if int(it["quality"]) >= 4:
				return false
	var f: String = SLOT_IDS[slot_i]
	if f == "set" and GameState.item_set(it) == "":
		return false
	if f != "" and f != "set" and GameState.item_slot(it) != f:
		return false
	var ts: Array = TIER_SETS[tier_i]
	if not ts.is_empty() and not ts.has(GameState.item_tier(it)):
		return false
	if quality_i > 0 and int(it["quality"]) != quality_i - 1:
		return false
	if lane_f != "" and GameState.item_lane(it) != lane_f:
		return false
	var affs: Array = it.get("affixes", [])
	if affix_f == "-" and not affs.is_empty():
		return false
	if affix_f != "" and affix_f != "-" and not affs.any(func(a): return String(a["id"]) == affix_f):
		return false
	return true


func _sorter(a: Dictionary, b: Dictionary) -> bool:
	match sort_i:
		1:
			if GameState.item_tier(a) != GameState.item_tier(b):
				return GameState.item_tier(a) > GameState.item_tier(b)
		2:
			if int(a["quality"]) != int(b["quality"]):
				return int(a["quality"]) > int(b["quality"])
		3:
			return int(a["uid"]) > int(b["uid"])
	return wb._by_slot(a, b)


func _refresh_list() -> void:
	var items := GameState.stash.duplicate()
	items.sort_custom(_sorter)
	shown = []
	var rows := []
	for it in items:
		if not matches(it):
			continue
		shown.append(int(it["uid"]))
		rows.append(it)
	_rows.fill(_list, rows, int(wb.refine_uid), _pick)      # v0.8.3: rows kept between rebuilds
	_count.text = "%d OF %d PARTS" % [shown.size(), GameState.stash.size()]
	if shown.is_empty():
		var l := UITheme.label("NO PART MATCHES THESE FILTERS." if not GameState.stash.is_empty() else "NO PARTS YET.", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_list.add_child(l)


func _pick(uid: int) -> void:
	wb.refine_uid = uid
	Sfx.play("ui_click", -10.0)
	_rebuild()


func _refresh_details() -> void:
	var keep_a := _part_scroll.scroll_vertical
	var keep_b := _affix_scroll.scroll_vertical
	_part.clear()
	_affixes.clear()
	var it := GameState.find_item(wb.refine_uid)
	if it.is_empty():
		wb.refine_uid = 0
		_part.header("Refine", UITheme.ACCENT, "icon_bench", wb._wallet_line())
		_part.note("PICK A PART ON THE LEFT. THE FILTERS NARROW THE LIST: SLOT, LANE, TIER, QUALITY, AN AFFIX IT CARRIES, OR WHETHER IT'S EQUIPPED, LOCKED OR IN A LOADOUT.", UITheme.TEXT)
		return
	_part.header("Refine", UITheme.ACCENT, "icon_bench", wb._wallet_line())
	var headed := wb.refine_head(_part, it)
	# v0.7.7: lock or unlock it here too (Space does the same)
	var locked := GameState.is_locked(it)
	var lk := _part.action(("UNLOCK" if locked else "LOCK") + "  [SPACE]", {}, _toggle_lock)
	lk.name = "LockButton"
	lk.tooltip_text = "A locked part can't be scrapped, broken down or mass-scrapped. You can still wear, refine and re-forge it. Space does the same."
	if headed:
		wb.refine_quality(_part, it)
		_part.sep()
		wb.refine_mutate(_part, it)
		wb.refine_mark(_part, it)            # v0.9.88: a boss's mark
		wb.refine_temper(_part, it)          # v0.8.2
		wb.refine_reforge(_part, it)
		_affixes.header("Affixes", UITheme.ACCENT, "icon_shards", "%d on this part" % (it.get("affixes", []) as Array).size())
		wb.refine_affixes(_affixes, it)
		_affixes.sep()
		_affixes.header("Anvil & Calibration", UITheme.ACCENT, "icon_bench", "unlock +15 temper & higher roll floors")
		_affixes.upgrade_row("anvil")
		_affixes.upgrade_row("calibration")
	_restore.call_deferred(keep_a, keep_b)


func _toggle_lock() -> void:
	var it := GameState.find_item(wb.refine_uid)
	if it.is_empty():
		return
	GameState.set_locked(wb.refine_uid, not GameState.is_locked(it))
	Sfx.play("ui_click", -6.0)


## v0.7.7: Space locks or unlocks the part being refined.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or wb.refine_uid == 0:
		return
	if not (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE):
		return
	var it := GameState.find_item(wb.refine_uid)
	if it.is_empty():
		return
	GameState.set_locked(wb.refine_uid, not GameState.is_locked(it))
	Sfx.play("ui_click", -6.0)
	get_viewport().set_input_as_handled()


func _restore(a: int, b: int) -> void:
	_part_scroll.scroll_vertical = a
	_affix_scroll.scroll_vertical = b
