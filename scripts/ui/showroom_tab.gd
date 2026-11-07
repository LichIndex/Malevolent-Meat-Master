class_name ShowroomTab
extends Control
## v0.7.9: the SHOWROOM tab. Advertisements for flamethrowers that are really the lab's fifteen
## endgame builds (BuildAds). Left: a style filter and the ads, each with how much of it you own.
## Right: the ad. A pitch, how it works in plain words, the parts in the box checked against your
## stash, the lab's number and the exotic upgrade, plus links to the set blueprints, the fuel's
## exotics and the guide page.

var hub: Node                        # set by the hub (for its links to Craft and the guide)
var arch := ""                       # the style filter ("" = all)
var current := "grease_bomber"
var _left: PanelKit
var _scroll: ScrollContainer
var _body: VBoxContainer
var _kit: PanelKit                   # deferred rebuilds only


func _ready() -> void:
	var lsc := ScrollContainer.new()
	lsc.position = Vector2(0, 0)
	lsc.size = Vector2(250, 600)
	lsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(lsc)
	_left = PanelKit.new()
	_left.name = "Ads"
	lsc.add_child(_left)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(258, 0)
	_scroll.size = Vector2(740, 600)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_body = VBoxContainer.new()
	_body.name = "Body"
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 8)
	_scroll.add_child(_body)
	_kit = PanelKit.new()
	_kit.visible = false
	add_child(_kit)
	GameState.changed.connect(func(): _kit.request_rebuild(_rebuild))
	_rebuild()


func refresh_panel() -> void:
	_kit.request_rebuild(_rebuild)


## Show one ad (and clear a filter that would hide it).
func show_ad(id: String) -> void:
	var ad := BuildAds.get_ad(id)
	if ad.is_empty():
		return
	current = id
	if arch != "" and ad["arch"] != arch:
		arch = ""
	_scroll.scroll_vertical = 0
	_rebuild()


func set_arch(a: String) -> void:
	arch = a
	var shown := BuildAds.of_arch(a)
	if not shown.is_empty() and not shown.any(func(x): return x["id"] == current):
		current = shown[0]["id"]
		_scroll.scroll_vertical = 0
	_rebuild()


func _rebuild() -> void:
	var keep := _scroll.scroll_vertical
	_build_left()
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()
	_ad(BuildAds.get_ad(current))
	_restore.call_deferred(keep)


func _restore(v: int) -> void:
	_scroll.scroll_vertical = v


func _build_left() -> void:
	_left.clear()
	_left.header("Showroom", UITheme.ACCENT, "icon_flame", "%d flamethrowers, all lab-tested" % BuildAds.ADS.size())
	_left.note("STYLE", UITheme.ACCENT)
	var choices := [""] + BuildAds.ARCH_ORDER
	var row: HBoxContainer = null
	for i in choices.size():
		if i % 3 == 0:
			row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 3)
			_left.add_child(row)
		var a: String = choices[i]
		var b := UITheme.button("ALL" if a == "" else a.to_upper())
		b.name = "arch_" + (a if a != "" else "all")
		b.toggle_mode = true
		b.set_pressed_no_signal(a == arch)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 32)
		b.add_theme_font_size_override("font_size", 13)
		b.clip_text = true
		if a != "":
			b.add_theme_color_override("font_color", BuildAds.arch_color(a))
			b.tooltip_text = "%s: %s" % [a, BuildAds.ARCH_BLURB[a]]
		b.pressed.connect(_pick_arch.bind(a))
		row.add_child(b)
	_left.sep()
	for ad in BuildAds.of_arch(arch):
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 4)
		_left.add_child(r)
		var b := _left.list_button(String(ad["product"]).to_upper(), "", BuildAds.arch_color(ad["arch"]), _pick_ad.bind(ad["id"]), ad["id"] == current, r)
		b.name = "ad_" + ad["id"]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 14)
		b.tooltip_text = "%s (%s): %s" % [ad["product"], ad["arch"], ad["tagline"]]
		var ck := BuildAds.check(ad)
		if not GameState.eightball.is_empty() and String(GameState.eightball.get("ad", "")) == ad["id"]:
			b.text = "8 · " + b.text                 # v0.7.11: on order with the 8-Ball
			b.tooltip_text += " (on order: the Magic 8-Ball farms for it)"
		elif not GameState.eightball.is_empty() and String(GameState.eightball.get("crew_ad", "")) == ad["id"]:
			b.text = "C · " + b.text                 # v0.8.1: the crew's order
			b.tooltip_text += " (the crew's order: the cats farm for it)"
		var own := UITheme.label("%d/%d" % [ck["have"], ck["total"]], 14, UITheme.GOOD if ck["have"] == ck["total"] else UITheme.TEXT_DIM)
		own.name = "own_" + ad["id"]
		own.tooltip_text = "You own %d of the %d things in this box (lanes, keystone, tank mod, 4 set pieces, fuels)." % [ck["have"], ck["total"]]
		own.mouse_filter = Control.MOUSE_FILTER_PASS
		own.custom_minimum_size = Vector2(44, 0)
		own.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		r.add_child(own)


func _pick_arch(a: String) -> void:
	Sfx.play("ui_click", -10.0)
	set_arch(a)


func _pick_ad(id: String) -> void:
	Sfx.play("ui_click", -10.0)
	show_ad(id)


# ----------------------------------------------------------------------- the ad
func _ad(ad: Dictionary) -> void:
	if ad.is_empty():
		return
	var col := BuildAds.arch_color(ad["arch"])
	var frame := PanelContainer.new()
	frame.name = "Ad"
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.07, 0.05, 0.9)
	sb.border_color = col
	sb.set_border_width_all(3)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	frame.add_theme_stylebox_override("panel", sb)
	_body.add_child(frame)
	var k := PanelKit.new()
	k.add_theme_constant_override("separation", 8)
	frame.add_child(k)

	# the banner: style ribbon, product, tagline, and a starburst with the lab's number
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	k.add_child(top)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 2)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(tv)
	var ordered: bool = String(GameState.eightball.get("ad", "")) == ad["id"] and not GameState.eightball.is_empty()
	tv.add_child(_wrap("%s  ·  %s%s" % [String(ad["arch"]).to_upper(), String(BuildAds.ARCH_BLURB[ad["arch"]]).to_upper(),
		"  ·  ON ORDER WITH THE 8-BALL" if ordered else ("  ·  THE CREW'S ORDER" if not GameState.eightball.is_empty() and String(GameState.eightball.get("crew_ad", "")) == ad["id"] else "")], 15, col))
	var title := _wrap(String(ad["product"]).to_upper(), UITheme.SIZE_BIG, UITheme.ACCENT)
	title.name = "Product"
	title.add_theme_constant_override("outline_size", 8)
	title.add_theme_color_override("font_outline_color", UITheme.OUTLINE)
	tv.add_child(title)
	var tag := _wrap("\"%s\"" % String(ad["tagline"]).to_upper(), UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	tag.name = "Tagline"
	tv.add_child(tag)
	var star := Starburst.new()
	star.name = "Starburst"
	star.custom_minimum_size = Vector2(136, 136)
	star.color = col
	star.text = "HOLDS\nTHREAT\n%d*" % int(floor(float(ad["lab"])))
	top.add_child(star)

	var pitch := _wrap(String(ad["pitch"]).to_upper(), UITheme.SIZE_SMALL, UITheme.TEXT)
	pitch.name = "Pitch"
	k.add_child(pitch)

	_head(k, "HOW IT WORKS", col)
	var how := PackedStringArray()
	for line in ad["how"]:
		how.append("[color=#%s]·[/color] %s" % [col.to_html(false), String(line).to_upper()])
	var ht := k.text("\n".join(how))
	ht.name = "How"
	ht.add_theme_font_size_override("normal_font_size", 17)
	ht.add_theme_constant_override("line_separation", 2)

	_box(k, ad, col)

	# clinically proven, and the upgrade
	_head(k, "CLINICALLY PROVEN*", col)
	var lab := _wrap("HELD TO THREAT %.1f AT THE %s IN THE LAB, FROM A START AT THREAT %d." % [float(ad["lab"]), BuildAds.dest_name(ad["dest"]).to_upper(), BuildAds.LAB_START],
		UITheme.SIZE_SMALL, UITheme.TEXT)
	lab.name = "Lab"
	k.add_child(lab)
	var up := BuildAds.upgrade(ad)
	if not up.is_empty():
		_head(k, "NOW AVAILABLE: THE EXOTIC UPGRADE", Color(ItemDB.EXOTIC_COLOR))
		var gain := float(up["gain"])
		var ut := k.text("[color=#%s]%s[/color] (THE EXOTIC %s IGNITER III%s). %s.\n[color=#%s]LAB: %s%.1f THREAT. %s[/color]" % [
			ItemDB.EXOTIC_COLOR, String(up["name"]).to_upper(), BuildAds.fuel_name(up["fuel"]).to_upper(),
			("; THE FUEL BECOMES " + String(up["transform"]).to_upper()) if up["transform"] != "" else "", String(up["text"]).to_upper(),
			UITheme.TEXT_DIM.to_html(false), "+" if gain >= 0.0 else "", gain, String(up["quip"]).to_upper()])
		ut.name = "Upgrade"
		ut.add_theme_font_size_override("normal_font_size", 17)

	_order(k, ad, col)

	# links
	var links := HBoxContainer.new()
	links.add_theme_constant_override("separation", 8)
	k.add_child(links)
	var sbp := UITheme.button("SET BLUEPRINTS")
	sbp.name = "GoSets"
	sbp.tooltip_text = "Craft > Set Blueprints: buy %s blueprints with Blueprint Shards." % BuildAds.set_label(ad)
	sbp.custom_minimum_size = Vector2(0, 38)
	sbp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sbp.add_theme_font_size_override("font_size", 15)
	sbp.pressed.connect(_go_sets)
	links.add_child(sbp)
	var f0: String = ad["fuels"][0]
	var exo := UITheme.button("%s EXOTICS" % BuildAds.fuel_name(f0).to_upper())
	exo.name = "GoExotics"
	exo.tooltip_text = "Craft > Exotics for %s." % BuildAds.fuel_name(f0)
	exo.custom_minimum_size = Vector2(0, 38)
	exo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exo.add_theme_font_size_override("font_size", 15)
	exo.clip_text = true
	exo.pressed.connect(_go_exotics.bind(f0))
	links.add_child(exo)
	var gd := UITheme.button("ALL ADS IN THE GUIDE")
	gd.name = "GoGuide"
	gd.custom_minimum_size = Vector2(0, 38)
	gd.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gd.add_theme_font_size_override("font_size", 15)
	gd.pressed.connect(_go_guide)
	links.add_child(gd)

	var fine := _wrap((BuildAds.FINE_PRINT % BuildAds.LAB_START).to_upper(), 13, UITheme.TEXT_DIM)
	fine.name = "FinePrint"
	k.add_child(fine)
	UITheme.wire_buttons(frame)


## v0.7.11: ORDER NOW. The ad as an instruction set: the Magic 8-Ball's plan for this build (what
## it farms, in order, and what's yours to do in the Smokehouse), ORDER IT / CANCEL ORDER, and a
## loot filter for the build.
func _order(k: PanelKit, ad: Dictionary, col: Color) -> void:
	var ordered: bool = not GameState.eightball.is_empty() and String(GameState.eightball.get("ad", "")) == ad["id"]
	_head(k, "ORDER NOW! THE MAGIC 8-BALL FARMS IT FOR YOU", UITheme.ACCENT)
	var plan := GameState.ad_plan(ad)
	var nxt := GameState.ad_next_step(ad)
	var lines := PackedStringArray()
	for i in plan.size():
		var st: Dictionary = plan[i]
		var tag := ""
		if st["done"]:
			tag = "[color=#%s]DONE[/color]" % UITheme.GOOD.to_html(false)
		elif i == int(nxt["step"]):
			tag = "[color=#%s]NEXT[/color]" % UITheme.ACCENT.to_html(false)
		elif not st["farm"]:
			tag = "[color=#%s]YOU[/color]" % UITheme.TEXT.to_html(false)
		elif WorldDB.DESTINATIONS.has(st["dest"]) and not GameState.dest_unlocked(st["dest"]):
			tag = "[color=#%s]LOCKED[/color]" % UITheme.BAD.to_html(false)
		else:
			tag = "[color=#%s]LATER[/color]" % UITheme.TEXT_DIM.to_html(false)
		lines.append("%s  %s" % [tag, String(st["text"]).to_upper()])
	if int(nxt["step"]) < 0:
		lines.append("[color=#%s]THEN[/color]  %s" % [UITheme.ACCENT.to_html(false), String(nxt["why"]).to_upper()])
	var pt := k.text("\n".join(lines))
	pt.name = "Plan"
	pt.add_theme_font_size_override("normal_font_size", 16)
	var tgt := GameState.ad_target_slot(ad)
	k.add_child(_wrap(("EACH RUN IT GOES WHERE THE NEXT STEP DROPS AND BUYS THAT PLACE'S TARGETED-LOOT PICK FOR THE %s (%d SHARDS, IF IT ISN'T TODAY'S FEATURED SLOT ALREADY). " % [
		String(ItemDB.SLOT_NAMES[tgt]).to_upper(), EndgameDB.TARGET_PICK_SHARDS] if tgt != "" else "EVERY LANE IS IN AT YOUR TOP TIER, SO IT BUYS NO TARGETED-LOOT PICKS. ") +
		"YOUR LOADOUT IS YOURS: IT FIGHTS WITH WHAT YOU WEAR.", 15, UITheme.TEXT_DIM))
	# v0.7.12: what the pig wears against the ad, and PUT IT ON
	var miss := GameState.ad_match_missing(ad)
	var wear := _wrap(("YOU WEAR IT: MATCHED." if miss.is_empty() else "YOU WEAR %s: STILL MISSING %s." % ["MOST OF IT" if miss.size() <= 3 else "PART OF IT",
		", ".join(PackedStringArray(miss)).to_upper()]), 15, UITheme.GOOD if miss.is_empty() else UITheme.TEXT)
	wear.name = "Wear"
	k.add_child(wear)
	var list := GameState.order_list()
	var pos := list.find(ad["id"])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	k.add_child(row)
	var label := "ORDER IT"
	var tip := "Hand this ad to the Magic 8-Ball (hired for free if it isn't yet). Switch it on with B or on the Map tab."
	if pos == 0:
		label = "CANCEL ORDER"
		tip = "Stop farming for this build (the next ad in the queue takes over, or the 8-Ball goes back to the lowest-reputation turf)."
	elif pos > 0:
		label = "TAKE OFF THE QUEUE (#%d)" % (pos + 1)
		tip = "It's number %d in the 8-Ball's queue: farmed once the ones before it are matched." % (pos + 1)
	elif not list.is_empty():
		label = "ADD TO THE QUEUE"
		tip = "The 8-Ball is farming for %s: this one is farmed after the %d ad(s) in its list are matched." % [BuildAds.get_ad(list[0])["product"], list.size()]
	var ob := UITheme.button(label)
	ob.name = "Order"
	ob.custom_minimum_size = Vector2(0, 42)
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.add_theme_font_size_override("font_size", 16)
	ob.clip_text = true
	ob.tooltip_text = tip
	ob.pressed.connect(_on_order.bind(ad["id"]))
	row.add_child(ob)
	var po := UITheme.button("PUT IT ON")
	po.name = "PutOn"
	po.custom_minimum_size = Vector2(0, 42)
	po.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	po.add_theme_font_size_override("font_size", 16)
	po.disabled = miss.is_empty()
	po.tooltip_text = "Equip the best you have for this build now: its keystone, its lanes (highest tier first), 4 of its set's pieces, its exotic upgrade, its fuels and tank mods. Parts on a cat stay there."
	po.pressed.connect(_on_put_on.bind(ad["id"]))
	row.add_child(po)
	# v0.8.1: an order for the cat crew (its own list)
	var clist := GameState.crew_order_list()
	var cpos := clist.find(ad["id"])
	var clabel := "ORDER FOR THE CREW"
	var ctip := "Hand this ad to the cat crew: with CREW FARMS TOO on (Map tab), the 8-Ball sends idle cats to farm for it, side by side with its own runs."
	if cpos == 0:
		clabel = "CANCEL CREW ORDER"
		ctip = "Stop the crew farming for this build (the next ad in the crew's queue takes over)."
	elif cpos > 0:
		clabel = "OFF THE CREW QUEUE (#%d)" % (cpos + 1)
		ctip = "It's number %d in the crew's queue: farmed once the ones before it are done." % (cpos + 1)
	elif not clist.is_empty():
		clabel = "ADD TO THE CREW QUEUE"
		ctip = "The crew is farming for %s: this one comes after the %d ad(s) in its list." % [BuildAds.get_ad(clist[0])["product"], clist.size()]
	var cb := UITheme.button(clabel)
	cb.name = "OrderCrew"
	cb.custom_minimum_size = Vector2(0, 42)
	cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cb.add_theme_font_size_override("font_size", 15)
	cb.clip_text = true
	cb.tooltip_text = ctip
	cb.pressed.connect(_on_order_crew.bind(ad["id"]))
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 8)
	k.add_child(crow)
	crow.add_child(cb)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 8)
	k.add_child(row2)
	row = row2
	var lf := UITheme.button("LOOT FILTER FOR THIS BUILD")
	lf.name = "LootFilter"
	lf.custom_minimum_size = Vector2(0, 42)
	lf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lf.add_theme_font_size_override("font_size", 15)
	lf.clip_text = true
	lf.tooltip_text = "Set the loot filter to keep this build's lanes from T%d up (plus set pieces, Malevolent parts and keystones, as always). Your filter changes only when you press this." % maxi(1, GameState.top_tier() - 1)
	lf.pressed.connect(_on_filter.bind(ad["id"]))
	row.add_child(lf)
	if not GameState.eightball.is_empty():
		var auto: bool = bool(GameState.eightball.get("auto_equip", true))
		var ae := UITheme.button("AUTO-EQUIP: %s" % ("ON" if auto else "OFF"))
		ae.name = "AutoEquip"
		ae.toggle_mode = true
		ae.set_pressed_no_signal(auto)
		ae.custom_minimum_size = Vector2(0, 42)
		ae.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ae.add_theme_font_size_override("font_size", 15)
		ae.tooltip_text = "On: after each run the 8-Ball equips the best you have for its order, until you wear the whole ad. New loot the order wants is always locked, and put on when it's the best for the ad."
		ae.pressed.connect(func():
			GameState.set_eightball_auto_equip(not bool(GameState.eightball.get("auto_equip", true)))
			Sfx.play("ui_click", -8.0)
			_rebuild())
		row.add_child(ae)


func _on_order(id: String) -> void:
	if GameState.order_list().has(id):
		GameState.unqueue(id)
		Sfx.play("ui_click", -6.0)
	else:
		GameState.order_ad(id)
		Sfx.play("buy", -6.0)
	_rebuild()


func _on_order_crew(id: String) -> void:
	if GameState.crew_order_list().has(id):
		GameState.unqueue_crew(id)
		Sfx.play("ui_click", -6.0)
	else:
		GameState.order_crew(id)
		Sfx.play("buy", -6.0)
	_rebuild()


func _on_put_on(id: String) -> void:
	var ad := BuildAds.get_ad(id)
	var on := GameState._apply_plan(GameState.plan_for_ad(ad), "put on " + String(ad["product"]))
	if on.is_empty():
		GameState.notify.emit("Nothing better for the %s in your stash" % ad["product"], UITheme.TEXT_DIM)
	else:
		Sfx.play("craft", -6.0)
		GameState.notify.emit("Put on for the %s: %s" % [ad["product"], ", ".join(PackedStringArray(on))], UITheme.GOOD)


func _on_filter(id: String) -> void:
	if GameState.apply_ad_loot_filter(id):
		Sfx.play("ui_click", -6.0)
		GameState.notify.emit("Loot filter set for the %s: %s" % [BuildAds.get_ad(id)["product"], GameState.loot_filter_text()], UITheme.ACCENT)


## What's in the box: every slot's lane or keystone, the tank mods, the set, the fuels, the affixes
## and the home map, each marked HAVE (with your best tier) or NEED.
func _box(k: PanelKit, ad: Dictionary, col: Color) -> void:
	var ck := BuildAds.check(ad)
	_head(k, "WHAT'S IN THE BOX  ·  YOU HAVE %d OF %d" % [ck["have"], ck["total"]], col)
	var g := GridContainer.new()
	g.name = "Box"
	g.columns = 3
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 3)
	k.add_child(g)
	for l in ck["lines"]:
		var slot: String = l["slot"]
		var sl := HBoxContainer.new()
		sl.add_theme_constant_override("separation", 6)
		sl.add_child(UITheme.icon_rect(ItemDB.SLOT_ICONS[slot], 22))
		sl.add_child(UITheme.label(String(ItemDB.SLOT_NAMES[slot]).to_upper(), 15, UITheme.TEXT_DIM))
		sl.custom_minimum_size = Vector2(200, 0)
		g.add_child(sl)
		var what: String = String(l["name"]).to_upper() + (" (KEYSTONE)" if l["kind"] == "keystone" else " LANE")
		if slot == "tankmod":
			what = (("%s KEYSTONE ON THE FIRST TANK, %s ON THE REST" % [String(l["name"]).to_upper(), BuildAds.lane_name(ad["mod"]).to_upper()])
				if l["kind"] == "keystone" else "%s ON EVERY TANK" % String(l["name"]).to_upper())
		var wl := UITheme.label(what, 15, UITheme.ACCENT if l["kind"] == "keystone" else UITheme.TEXT)
		wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		wl.custom_minimum_size = Vector2(300, 0)
		g.add_child(wl)
		g.add_child(_mark(l["have"], int(l["tier"])))
	# the set
	g.add_child(UITheme.label("SET", 15, UITheme.TEXT_DIM))
	var sw := UITheme.label("%d %s PIECES, IN ANY SLOTS" % [BuildAds.SET_NEEDS, BuildAds.set_label(ad).to_upper()], 15, Color(ItemDB.SET_PIECE_COLOR))
	sw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sw.custom_minimum_size = Vector2(300, 0)
	sw.tooltip_text = "4 pieces turn on all three bonuses. Each piece rolls a lane of its slot: keep the ones on this build's lanes."
	sw.mouse_filter = Control.MOUSE_FILTER_PASS
	g.add_child(sw)
	var s: Dictionary = ck["set"]
	var sm := UITheme.label("%d/%d" % [s["have"], s["need"]], 15, UITheme.GOOD if s["have"] >= s["need"] else UITheme.BAD)
	sm.name = "SetMark"
	g.add_child(sm)
	# the fuels
	for f in ck["fuels"]:
		g.add_child(UITheme.label("FUEL" if f == ck["fuels"][0] else "", 15, UITheme.TEXT_DIM))
		g.add_child(UITheme.label(String(f["name"]).to_upper() + (" (SIGNATURE)" if f == ck["fuels"][0] and ck["fuels"].size() > 1 else ""), 15,
			Color(FuelDB.FUELS[f["id"]]["color"])))
		var fm := UITheme.label("STILL" if f["have"] else "NEED", 15, UITheme.GOOD if f["have"] else UITheme.BAD)
		fm.tooltip_text = "A still for it in Production" if f["have"] else "No still for it yet (Production)"
		fm.mouse_filter = Control.MOUSE_FILTER_PASS
		g.add_child(fm)
	var extra := k.text("[color=#%s]AFFIXES TO HUNT (ON EVERY PART):[/color] %s\n[color=#%s]HOME TURF:[/color] %s" % [
		UITheme.TEXT_DIM.to_html(false), ", ".join(PackedStringArray(BuildAds.affix_names(ad))).to_upper(),
		UITheme.TEXT_DIM.to_html(false), BuildAds.dest_name(ad["dest"]).to_upper()])
	extra.name = "Extras"
	extra.add_theme_font_size_override("normal_font_size", 16)


func _mark(have: bool, tier: int) -> Label:
	var t := ("HAVE" if tier <= 0 else "HAVE T%d" % tier) if have else "NEED"
	var l := UITheme.label(t, 15, UITheme.GOOD if have else UITheme.BAD)
	l.custom_minimum_size = Vector2(90, 0)
	return l


func _head(k: PanelKit, t: String, col: Color) -> void:
	var l := UITheme.label(t, 17, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	k.add_child(l)


func _wrap(t: String, size: int, col: Color) -> Label:
	var l := UITheme.label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


# ----------------------------------------------------------------------- links
func _go_sets() -> void:
	if hub:
		hub.craft_page("SETS")


func _go_exotics(fuel: String) -> void:
	if hub:
		hub.craft_page("EXOTICS", fuel)


func _go_guide() -> void:
	if hub:
		hub.game_menu.open_guide_only("showroom")


## A starburst sticker, the kind every good ad has.
class Starburst extends Control:
	var color := Color("ffc93a")
	var text := ""
	var points := 14

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := UITheme.label(text, 17, Color("1a1012"))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.add_theme_constant_override("outline_size", 0)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		l.name = "Text"
		add_child(l)

	## The star is drawn turned a little; the text stays level (the pixel font blurs when turned).
	func _draw() -> void:
		var c := size / 2.0
		var r1 := minf(size.x, size.y) / 2.0 - 2.0
		var r0 := r1 * 0.8
		var pts := PackedVector2Array()
		for i in points * 2:
			var a := TAU * float(i) / float(points * 2) - PI / 2.0 + 0.12
			pts.append(c + Vector2(cos(a), sin(a)) * (r1 if i % 2 == 0 else r0))
		draw_colored_polygon(pts, color)
		var loop := pts.duplicate()
		loop.append(pts[0])
		draw_polyline(loop, Color("1a1012"), 2.0)
