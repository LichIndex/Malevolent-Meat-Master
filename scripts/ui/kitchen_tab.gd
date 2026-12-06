class_name KitchenTab
extends Control
## v0.12.0: Dedicated full-width KITCHEN tab split out from PRODUCTION (STILLS).
## Left navigation rail: full unclipped section buttons + live meat/pots/smoker/chef summary.
## Right main panel: wide KitchenPanel view for Brewing, Ready Sauces, Meat & Smoker,
## Faction Contracts, Feasts, Chef Cat (+ Gourmet Spice Glaze), and Kitchen/Pantry Upgrades.

const PAGE_TITLES := {
	"BREW": "BREW SAUCES",
	"SAUCES": "READY SAUCES",
	"MEAT": "MEAT & SMOKER",
	"CONTRACTS": "CONTRACTS",
	"FEASTS": "RUN FEASTS",
	"CHEF": "CHEF CAT",
	"UPGRADES": "UPGRADES & PANTRY",
}

var kitchen := KitchenPanel.new()
var hub: Node

var _left_sc: ScrollContainer
var _left: PanelKit
var _right_sc: ScrollContainer
var _panel: PanelKit
var _tickers: Array = []


func _ready() -> void:
	kitchen.host = self

	_left_sc = ScrollContainer.new()
	_left_sc.position = Vector2(0, 0)
	_left_sc.size = Vector2(246, 600)
	_left_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_left_sc)
	_left = PanelKit.new()
	_left.name = "KitchenNav"
	_left.add_theme_constant_override("separation", 5)
	_left_sc.add_child(_left)

	_right_sc = ScrollContainer.new()
	_right_sc.position = Vector2(256, 0)
	_right_sc.size = Vector2(744, 600)
	_right_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_right_sc)
	_panel = PanelKit.new()
	_panel.name = "KitchenBody"
	_panel.watch = self
	_right_sc.add_child(_panel)

	GameState.changed.connect(_on_gs_changed)
	GameState.kitchen_changed.connect(_on_kitchen_changed)
	GameState.wallet_changed.connect(_on_wallet_changed)
	GameState.ticked.connect(_tick)
	_rebuild()


func show_sub(s: String) -> void:
	if KitchenPanel.SUBS.has(s):
		kitchen.sub = s
		if _right_sc != null:
			_right_sc.scroll_vertical = 0
		_rebuild()


func select(sel: Dictionary) -> void:
	if sel.has("sub"):
		show_sub(String(sel["sub"]))
	else:
		_rebuild()


func refresh_panel() -> void:
	_panel.request_rebuild(_rebuild)


func add_ticker(cb: Callable) -> void:
	_tickers.append(cb)


func _on_gs_changed() -> void:
	_panel.request_change(_rebuild)


func _on_kitchen_changed() -> void:
	_panel.request_soft(_rebuild, 0.8)


func _on_wallet_changed() -> void:
	_panel.request_soft(_rebuild, 2.5)


func _tick() -> void:
	if not is_visible_in_tree():
		return
	for cb in _tickers:
		if cb.is_valid():
			cb.call()


func _rebuild() -> void:
	if _left == null or _panel == null:
		return
	var keep := _right_sc.scroll_vertical
	_tickers.clear()
	_build_left()
	_panel.clear()
	kitchen.build(_panel)
	_restore_scroll.call_deferred(keep)


func _restore_scroll(v: int) -> void:
	if _right_sc != null:
		_right_sc.scroll_vertical = v


func _build_left() -> void:
	_left.clear()
	var G := GameState
	_left.header("Sauce Kitchen", UITheme.ACCENT, "icon_kitchen", "lv %d · %d/%d pots" % [int(G.upgrades["kitchen"]), G.pots.size(), G.pot_count()])
	for s in KitchenPanel.SUBS:
		var title := String(PAGE_TITLES.get(s, s))
		if s == "SAUCES" and not G.sauces.is_empty():
			title += " (%d)" % G.sauces.size()
		var b := UITheme.button(title)
		b.name = "sub_" + s
		b.toggle_mode = true
		b.set_pressed_no_signal(s == kitchen.sub)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 38)
		b.add_theme_font_size_override("font_size", 15)
		b.tooltip_text = String(KitchenPanel.SUB_TIPS.get(s, title))
		b.pressed.connect(func():
			Sfx.play("ui_click", -10.0)
			show_sub(s))
		_left.add_child(b)

	_left.sep()
	_left.note("STOCK SUMMARY", UITheme.ACCENT)
	_left.stat("Raw cuts", str(G.raw_count()))
	_left.stat("Sauced cuts", str(G.sauced_count()))
	_left.stat("Smoker", "%d / %d" % [G.smoker_count(), G.smoker_capacity()])
	_left.stat("Counter stock", str(G.cooked_count()))
	_left.stat("Pantry cap", "%d / spice" % G.ing_cap())
	if not G.chef.is_empty():
		_left.stat("Chef " + String(G.chef["name"]), "glaze ON" if G.chef_glaze_on() else "working", UITheme.GOOD)
	else:
		_left.stat("Chef cat", "not hired", UITheme.TEXT_DIM)
	if G.feast != "":
		_left.stat("Next feast", String(WorldDB.FEASTS[G.feast]["name"]), UITheme.GOOD)
	elif G.feast_auto != "":
		_left.stat("Auto feast", String(WorldDB.FEASTS[G.feast_auto]["name"]), UITheme.ACCENT)


func smoker_status(kit: PanelKit) -> void:
	var G := GameState
	if G.smoker.is_empty():
		if G.smoker_hold and G.sauced_count() > 0:
			kit.note("PAUSED (UNLOADED). LOAD IT TO START SMOKING AGAIN; A RUN LOADS IT TOO.", UITheme.TEXT_DIM)
		else:
			kit.note("EMPTY. SAUCED MEAT LOADS ITSELF AND STARTS SMOKING.", UITheme.TEXT_DIM)
	else:
		var bar := kit.bar(0.0, 1.0, UITheme.ACCENT, 12.0)
		var lbl := kit.note("")
		var upd := func():
			bar.set_values(clampf(G.smoker_cook, 0.0, 1.0), 1.0)
			if G.smoker_smoking():
				lbl.text = "SMOKING: %d%% · BATCH DONE IN %s" % [int(G.smoker_cook * 100.0), UITheme.time_text(G.smoker_time_left())]
			else:
				lbl.text = "SMOKING: %d%%" % int(G.smoker_cook * 100.0)
		upd.call()
		add_ticker(upd)
	if Balance.SMOKER_IDLE_RATE > 0.0:
		kit.note("BETWEEN RUNS (AND WITH THE GAME CLOSED) IT SMOKES AT %s SPEED: A FULL BATCH IN %s, AGAINST %d S OF SURVIVAL IN A RUN. DONE CUTS GO ONTO THE COUNTER." % [
			"HALF" if is_equal_approx(Balance.SMOKER_IDLE_RATE, 0.5) else "x%.2f" % Balance.SMOKER_IDLE_RATE,
			UITheme.time_text(G.smoker_idle_time()), int(Balance.COOK_TIME)])
