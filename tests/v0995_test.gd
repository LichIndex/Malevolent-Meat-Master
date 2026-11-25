extends Node
## v0.9.95: a panel that shows the same thing stays (PanelKit.swap), plans are kept between panels, and a long
## stash list holds rows only for the parts in view.

const TEST_SAVE := "user://v0995_test_save.json"
var passed := 0
var failed := 0
var G
var builds := 0
var clicks := 0
var kit: PanelKit


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _find(n: Node, nm: String) -> Node:
	if n.name == nm:
		return n
	for c in n.get_children():
		var f := _find(c, nm)
		if f != null:
			return f
	return null


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _side(texts: Array, off := false) -> PanelKit:
	var k := PanelKit.new()
	k.name = "Side"
	for t in texts:
		var b := UITheme.button(String(t))
		b.disabled = off
		k.add_child(b)
	k.add_child(UITheme.label("A LINE", 13, UITheme.TEXT))
	return k


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	G.new_game()
	# --- what a panel shows, as one number
	var a := _side(["ONE", "TWO"])
	var b := _side(["ONE", "TWO"])
	check(PanelKit.tree_sig(a) == PanelKit.tree_sig(b), "two panels built alike read alike")
	var c := _side(["ONE", "TWO!"])
	check(PanelKit.tree_sig(a) != PanelKit.tree_sig(c), "a different word on a button reads differently")
	var d := _side(["ONE", "TWO"], true)
	check(PanelKit.tree_sig(a) != PanelKit.tree_sig(d), "a disabled button reads differently")
	(b.get_child(2) as Label).add_theme_color_override("font_color", UITheme.BAD)
	check(PanelKit.tree_sig(a) != PanelKit.tree_sig(b), "a line in another colour reads differently")
	(b.get_child(0) as Button).tooltip_text = "x"
	var e := _side(["ONE", "TWO"])
	(e.get_child(2) as Label).add_theme_color_override("font_color", UITheme.BAD)
	check(PanelKit.tree_sig(e) != PanelKit.tree_sig(b), "and so does a tooltip")
	var bar1 := PixelBar.new()
	bar1.set_values(0.4, 1.0)
	var bar2 := PixelBar.new()
	bar2.set_values(0.5, 1.0)
	check(PanelKit.tree_sig(bar1) != PanelKit.tree_sig(bar2), "a bar at another length reads differently")
	for n in [b, c, d, e, bar1, bar2]:
		n.free()
	# --- swap: the old one stays when the new one shows the same and nothing was committed
	var holder := VBoxContainer.new()
	add_child(holder)
	holder.add_child(a)
	var first := PanelKit.swap(a, _side(["ONE", "TWO"]))
	await _frames()
	check(first != a and first.get_parent() == holder and not is_instance_valid(a), "the first time the new panel goes in (the old one was never weighed)")
	var s0 := PanelKit.stays
	var again := PanelKit.swap(first, _side(["ONE", "TWO"]))
	check(again == first and PanelKit.stays == s0 + 1, "built again the same: the one on screen stays, its buttons untouched")
	var other := PanelKit.swap(first, _side(["ONE", "THREE"]))
	await _frames()
	check(other != first and other.get_parent() == holder and holder.get_child_count() == 1, "built differently: the new one takes its place")
	G._rev += 1
	var after := PanelKit.swap(other, _side(["ONE", "THREE"]))
	await _frames()
	check(after != other, "after a committed change the new one goes in even if it reads the same (its buttons hold the new state)")
	holder.queue_free()

	# --- the Smokehouse
	G.new_game()
	G.cash = 5000000
	for m in G.mats:
		G.mats[m] = float(G.mat_cap())
	G.stats["best_threat"] = 50
	for dd in WorldDB.DESTINATIONS:
		G.best_threat_at[dd] = 50
	G.hire_eightball()
	var ids: Array = BuildAds.ids()
	for i in 3:
		G.order_ad(String(ids[i * 5]))
	while G.stash.size() < 400:
		var it: Dictionary = G.random_set_piece("sewer_delta", 30.0, 1.0) if G.stash.size() % 2 == 0 else G.random_salvage(30.0, 1.0, "sewer_delta")
		if not it.is_empty():
			G.stash.append(it)
	for t in G.TAB_ORDER:
		G.open_tab(String(t))
	G._rev += 1
	var hub = (load("res://scenes/hub.tscn") as PackedScene).instantiate()
	add_child(hub)
	await _frames(4)
	# the 8-Ball tab
	hub.show_tab(hub.TAB_AUTOMATION)
	await _frames(3)
	var at = hub.auto_tab
	at.page = "orders"
	at._rebuild()
	await _frames(2)
	var l0 = at._left
	var r0 = at._right
	check(l0.get_child_count() > 3 and r0.get_child_count() > 3 and l0.get_parent() == at._left_sc, "the 8-Ball tab's two sides are built and in place")
	var card = l0.find_child("GoalBudget", true, false)
	at._rebuild()
	await _frames(2)
	check(at._left == l0 and at._right == r0 and is_instance_valid(card) and card.is_inside_tree(), "drawn again with nothing changed: both sides stay, the very same buttons")
	check(not G._memo_kept.is_empty(), "the plans it worked out are kept for the next panel")
	G.memo_begin()
	check(G._memo.is_empty(), "the hands' own scope never sees what a panel kept")
	G.memo_end()
	check(not G._memo_kept.is_empty(), "and leaves it as it was")
	# the counter sells: the wallet moves, the tab is asked again, nothing it shows changed
	at._left_sc.scroll_vertical = 40
	await _frames(2)
	G.wallet_changed.emit()
	at._rebuild()
	await _frames(2)
	check(at._left == l0 and at._left_sc.scroll_vertical == 40, "the wallet's signal with nothing to show: the side stays, scrolled where it was")
	# a click that changes something
	var g0: Dictionary = G.goals()[0]
	G.hold_goal_at(0, true, "eb")
	at._rebuild()
	await _frames(2)
	check(at._left != l0 and not is_instance_valid(l0) and at._left.get_parent() == at._left_sc, "a goal put on hold: the left side is made anew")
	check(at._left.find_child("GoalHold", true, false) != null and String((at._left.find_child("GoalHold", true, false) as Button).text) == "GO", "and shows it")
	check(G._memo_kept.is_empty() or G._memo_kept_sig != 0, "a committed change throws the kept plans away")
	G.hold_goal_at(0, false, "eb")
	# pages
	at.show_page("instructions")
	await _frames(2)
	check(at._left.find_child("goal_0", true, false) != null, "the INSTRUCTIONS page draws")
	at.show_page("orders")
	await _frames(2)
	check(at._left.find_child("OrderLacks_0", true, false) != null or at._left.find_child("goal_0", true, false) != null, "and ORDERS again")
	# the Showroom
	hub.show_tab(hub.TAB_SHOWROOM)
	await _frames(3)
	var sh = hub.showroom_tab
	sh._rebuild()
	await _frames(2)
	var sl = sh._left
	var sb = sh._body
	var lsc: ScrollContainer = sl.get_parent()
	lsc.scroll_vertical = 60
	await _frames(2)
	sh._rebuild()
	await _frames(2)
	check(sh._left == sl and sh._body == sb, "the Showroom drawn again with nothing changed: the list and the ad stay")
	var other_ad := ""
	for ad in BuildAds.shown(""):
		if String(ad["id"]) != sh.current:
			other_ad = String(ad["id"])
			break
	sh.current = other_ad
	sh._rebuild()
	await _frames(3)
	check(sh._body != sb and sh._body.get_parent() == sh._scroll and sh._body.get_child_count() > 0, "another ad picked: the ad's side is made anew")
	check((sh._left.get_parent() as ScrollContainer).scroll_vertical == 60, "and the list keeps its place (%d)" % (sh._left.get_parent() as ScrollContainer).scroll_vertical)

	# --- a long stash list holds rows only for the parts in view
	hub.show_tab(hub.TAB_LOADOUT)
	await _frames(4)
	var lt = hub.loadout_tab
	var box: VBoxContainer = lt._stash
	var sc: ScrollContainer = box.get_parent()
	var n_rows := 0
	for ch in box.get_children():
		if ch is ItemRow:
			n_rows += 1
	var total: int = lt._rows.count()
	check(total >= 350, "the Loadout's list stands for every part (%d)" % total)
	check(n_rows > 5 and n_rows < 120, "and holds rows only for those in view (%d rows for %d parts)" % [n_rows, total])
	check(box.get_node_or_null("RowsBelow") != null and box.get_node_or_null("RowsAbove") == null, "with an empty space below for the rest")
	var pitch: float = ItemRow.ROW_H + float(box.get_theme_constant("separation"))
	await _frames(2)
	check(absf(box.get_combined_minimum_size().y - (total * pitch - (pitch - ItemRow.ROW_H))) < 2.0, "the list is as tall as every row would make it (%d px)" % int(box.get_combined_minimum_size().y))
	sc.scroll_vertical = int(pitch * 200)
	await _frames(3)
	var w: Array = lt._rows.window()
	check(int(w[0]) > 150 and int(w[0]) <= 200 and int(w[1]) >= 200, "scrolled to the 200th part: the window is there (%s)" % str(w))
	check(box.get_node_or_null("RowsAbove") != null and box.get_node_or_null("RowsBelow") != null, "with space above and below")
	var mid: ItemRow = null
	for ch in box.get_children():
		if ch is ItemRow and ch.global_position.y >= sc.global_position.y and mid == null:
			mid = ch
	check(mid != null and absi(sc.scroll_vertical - int(pitch * 200)) < 3, "rows are under the view and the list has not jumped (%d)" % sc.scroll_vertical)
	if mid != null:
		mid.pressed.emit()
		await _frames(3)
		check(String(lt._sel.get("kind", "")) == "item" and int(lt._sel.get("uid", 0)) > 0, "a row in the middle of the list is picked by a click")
		check(absi(sc.scroll_vertical - int(pitch * 200)) < 3, "and the list stays where it was")
	# Refine too
	hub.show_tab(hub.TAB_REFINE)
	await _frames(4)
	var rt = hub.refine_tab
	var rn := 0
	for ch in rt._list.get_children():
		if ch is ItemRow:
			rn += 1
	check(rt.shown.size() >= 350 and rn > 5 and rn < 120, "Refine's list: %d parts, %d rows" % [rt.shown.size(), rn])
	# a short list is as it was: a row for every part
	while G.stash.size() > 60:
		G.stash.pop_back()
	G._rev += 1
	lt._rebuild()
	await _frames(3)
	n_rows = 0
	for ch in box.get_children():
		if ch is ItemRow:
			n_rows += 1
	check(n_rows == lt._rows.count() and n_rows >= 50 and box.get_node_or_null("RowsBelow") == null and box.get_node_or_null("RowsAbove") == null, "sixty parts: a row each, no spaces (%d)" % n_rows)
	hub.queue_free()
	await _frames(2)
	for p in [TEST_SAVE, TEST_SAVE + ".bak", TEST_SAVE + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("v0995_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
