class_name ShowroomTab
extends Control
## v0.7.9: the SHOWROOM tab. Advertisements for flamethrowers that are really the lab's fifteen
## endgame builds (BuildAds). Left: a style filter and the ads, each with how much of it you own.
## Right: the ad. A pitch, how it works in plain words, the parts in the box checked against your
## stash, the lab's number and the exotic upgrade, plus links to the set blueprints, the fuel's
## exotics and the guide page.
## v0.8.8: CUSTOM ORDERS. Builds you compose yourself (from the kit you wear, or CUSTOMIZE on an
## ad), listed at the top on the left; the right side edits one and orders it like an ad.
## v0.9.0: sixty ads, ten in stock at a time (two of each style), new stock after every run. Ads on
## order stay listed, and so does the one you're looking at.

var hub: Node                        # set by the hub (for its links to Craft and the guide)
var arch := ""                       # the style filter ("" = all)
var current := ""                    # (the first ad in stock)
var order_for := 0                   # v0.8.2: who ORDER and PUT IT ON are for (0 = you, else a crew id)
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
	_left = _new_left()
	lsc.add_child(_left)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(258, 0)
	_scroll.size = Vector2(740, 600)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_body = _new_body()
	_scroll.add_child(_body)
	_kit = PanelKit.new()
	_kit.visible = false
	add_child(_kit)
	_kit.watch = self                  # v0.8.3: rebuild only while this tab is open
	GameState.changed.connect(func(): _kit.request_change(_rebuild))
	_rebuild()


func _new_left() -> PanelKit:
	var k := PanelKit.new()
	k.name = "Ads"
	return k


func _new_body() -> VBoxContainer:
	var b := VBoxContainer.new()
	b.name = "Body"
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_constant_override("separation", 8)
	return b


func refresh_panel() -> void:
	_kit.request_rebuild(_rebuild)


## Show one ad (and clear a filter that would hide it).
func show_ad(id: String) -> void:
	var ad := BuildAds.get_ad(id)
	if ad.is_empty():
		return
	current = id
	if arch != "" and ad["arch"] != arch and not bool(ad.get("custom", false)):
		arch = ""
	_scroll.scroll_vertical = 0
	_rebuild()


func set_arch(a: String) -> void:
	arch = a
	var shown := BuildAds.shown(a)
	if not shown.is_empty() and not shown.any(func(x): return x["id"] == current):
		current = shown[0]["id"]
		_scroll.scroll_vertical = 0
	_rebuild()


func _rebuild() -> void:
	var keep := _scroll.scroll_vertical
	GameState.memo_begin(true)                  # v0.8.6: plans and stash reads shared across the page
	if BuildAds.get_ad(current).is_empty():
		current = String(BuildAds.shown("")[0]["id"])     # (a custom build that was thrown away)
	# v0.9.95: the list and the ad are built outside the scene and put in only if they show something else
	var old_left := _left
	var old_body := _body
	var lsc := old_left.get_parent() as ScrollContainer
	var keep_l := lsc.scroll_vertical
	_left = _new_left()
	_body = _new_body()
	_build_left()
	var cur := BuildAds.get_ad(current)
	if bool(cur.get("custom", false)):
		_custom(cur)
	else:
		_ad(cur)
	GameState.memo_end()
	_left = PanelKit.swap(old_left, _left)
	_body = PanelKit.swap(old_body, _body)
	_restore.call_deferred(keep, keep_l)


func _restore(v: int, l := -1) -> void:
	_scroll.scroll_vertical = v
	if l >= 0 and is_instance_valid(_left) and _left.get_parent() is ScrollContainer:
		(_left.get_parent() as ScrollContainer).scroll_vertical = l


func _build_left() -> void:
	_left.header("Showroom", UITheme.ACCENT, "icon_flame", "%d of %d in stock, new every run" % [GameState.showroom.size(), BuildAds.ADS.size()])
	var fc := _left.note("FINISHED %d OF %d" % [GameState.builds_finished(), BuildAds.ADS.size()], UITheme.GOOD if GameState.builds_finished() > 0 else UITheme.TEXT_DIM)      # v0.9.92 (E3)
	if fc:
		fc.name = "FinishedCount"
		fc.tooltip_text = "Builds you have finished, on this truck or any before it: five set pieces, the keystone and the exotic worn, every part at tier 5, Malevolent and +10."
	var sum := BuildAds.stash_summary()          # v0.8.6: the stash read once for the whole list
	# v0.8.8: your own builds
	var nb := UITheme.button("+ CUSTOM ORDER")
	nb.name = "NewCustom"
	nb.custom_minimum_size = Vector2(0, 34)
	nb.add_theme_font_size_override("font_size", 14)
	nb.add_theme_color_override("font_color", BuildAds.arch_color("Custom"))
	nb.tooltip_text = "Compose a build of your own, starting from the kit you wear now: a set (or none), a keystone, a lane for every slot, affixes, fuels and an exotic. Order it like an ad: the 8-Ball farms, crafts and puts it on. (CUSTOMIZE on an ad starts one from that ad.)"
	nb.pressed.connect(_on_new_custom.bind(""))
	_left.add_child(nb)
	for ad in GameState.custom_ads:
		_ad_row(ad, sum)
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
	for ad in BuildAds.shown(arch, current):
		_ad_row(ad, sum)


## One ad (or custom build) in the list: its name, on order or not, and how much of it you own.
func _ad_row(ad: Dictionary, sum: Dictionary) -> void:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 4)
	_left.add_child(r)
	var b := _left.list_button(String(ad["product"]).to_upper(), "", BuildAds.arch_color(ad["arch"]), _pick_ad.bind(ad["id"]), ad["id"] == current, r)
	b.name = "ad_" + ad["id"]
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 14)
	b.tooltip_text = "%s (%s): %s" % [ad["product"], ad["arch"], ad["tagline"]]
	var ck := BuildAds.check(ad, sum)
	if GameState.order_index(ad["id"], 0) >= 0:
		b.text = "8 · " + b.text                 # v0.7.11: on order with the 8-Ball (for you)
		b.tooltip_text += " (on order: the Magic 8-Ball works for it)"
	elif GameState.order_index(ad["id"]) >= 0:
		b.text = "C · " + b.text                 # v0.8.2: on order for a cat
		b.tooltip_text += " (on order for a cat on the crew)"
	if not GameState.build_finished_ever(ad["id"]).is_empty():
		b.text = "★ " + b.text                   # v0.9.92 (E3): finished, on this truck or one before
		b.tooltip_text += " (FINISHED)"
	var own := UITheme.label("%d/%d" % [ck["have"], ck["total"]], 14, UITheme.GOOD if ck["have"] == ck["total"] else UITheme.TEXT_DIM)
	own.name = "own_" + ad["id"]
	own.tooltip_text = "You own %d of the %d things in this box (lanes, keystone, 4 set pieces, fuels)." % [ck["have"], ck["total"]]
	if bool(ad.get("custom", false)):
		b.tooltip_text = "%s: your own build (custom order)" % ad["product"]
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
	sb.bg_color = Color(0.078, 0.106, 0.125, 0.9)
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
	var oi := GameState.order_index(ad["id"])
	var on_order := ""
	if oi >= 0:
		on_order = "  ·  ON ORDER (#%d) FOR %s" % [oi + 1, GameState.order_for_name(int(GameState.orders()[oi]["for"]))]
	tv.add_child(_wrap("%s  ·  %s%s" % [String(ad["arch"]).to_upper(), String(BuildAds.ARCH_BLURB[ad["arch"]]).to_upper(), on_order], 15, col))
	var title := _wrap(String(ad["product"]).to_upper(), UITheme.SIZE_BIG, UITheme.ACCENT)
	title.name = "Product"
	title.add_theme_constant_override("outline_size", 8)
	title.add_theme_color_override("font_outline_color", UITheme.OUTLINE)
	tv.add_child(title)
	var tag := _wrap("\"%s\"" % String(ad["tagline"]).to_upper(), UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	tag.name = "Tagline"
	tv.add_child(tag)
	var fin: Dictionary = GameState.build_finished_ever(ad["id"])
	if not fin.is_empty():                       # v0.9.92 (E3): the stamp
		var stamp := _wrap("★ FINISHED  ·  BEST THREAT %d  ·  RUN %d" % [int(fin.get("best", 0)), int(fin.get("runs", 0))], 15, UITheme.GOOD)
		stamp.name = "FinishedStamp"
		tv.add_child(stamp)
	var star := Starburst.new()
	star.name = "Starburst"
	star.custom_minimum_size = Vector2(136, 136)
	star.color = col
	star.text = "HOLDS\nTHREAT\n%d*" % int(floor(BuildAds.lab_value(ad)))       # v0.9.32: at your top craft tier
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
	var lt := BuildAds.lab_tier(ad)
	var lab := _wrap("HELD TO THREAT %.1f AT T%d AT THE %s IN THE LAB, FROM A START AT THREAT %d.%s" % [BuildAds.lab_value(ad), lt, BuildAds.dest_name(ad["dest"]).to_upper(), BuildAds.LAB_START,
		(" AT T5: %.1f (CRAFTED FROM BEST THREAT %d)." % [float(ad["lab5"]), int(Balance.TIER_UNLOCK[5])]) if lt == 4 and ad.has("lab5") else ""],
		UITheme.SIZE_SMALL, UITheme.TEXT)
	lab.name = "Lab"
	k.add_child(lab)
	# v0.9.69: how its damage lands in the lab, and how to fire it
	var ch_text := BuildAds.channels_text(ad)
	if ch_text != "":
		var chl := _wrap("ITS DAMAGE IN THE LAB: %s." % ch_text.to_upper(), UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
		chl.name = "Channels"
		k.add_child(chl)
	if String(ad.get("fire", "")) != "":
		var fl := _wrap("HOW TO FIRE IT: %s" % String(ad["fire"]).to_upper(), UITheme.SIZE_SMALL, UITheme.TEXT)
		fl.name = "Fire"
		k.add_child(fl)
	var up := BuildAds.upgrade(ad)
	if not up.is_empty():
		_head(k, "THE EXOTIC" if not bool(ad.get("custom", false)) else "THE EXOTIC UPGRADE", Color(ItemDB.EXOTIC_COLOR))
		var gain := float(up["gain"])
		var ut := k.text("[color=#%s]%s[/color] (%s, IN THE %s SLOT%s). %s.\n[color=#%s]LAB: %s%.1f THREAT. %s[/color]" % [
			ItemDB.EXOTIC_COLOR, String(up["name"]).to_upper(), BuildAds.upgrade_kind(up).to_upper(), String(ItemDB.SLOT_NAMES[up["slot"]]).to_upper(),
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
	sbp.tooltip_text = "Craft > Set Blueprints: buy %s blueprints with its faction's favor." % BuildAds.set_label(ad)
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
	var cz := UITheme.button("CUSTOMIZE")
	cz.name = "Customize"
	cz.tooltip_text = "Start a custom order from this ad: change any lane, the set, the keystone, the affixes, the fuels or the exotic, then order it."
	cz.custom_minimum_size = Vector2(0, 38)
	cz.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cz.add_theme_font_size_override("font_size", 15)
	cz.add_theme_color_override("font_color", BuildAds.arch_color("Custom"))
	cz.pressed.connect(_on_new_custom.bind(String(ad["id"])))
	links.add_child(cz)
	var gd := UITheme.button("ALL ADS IN THE GUIDE")
	gd.name = "GoGuide"
	gd.custom_minimum_size = Vector2(0, 38)
	gd.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gd.add_theme_font_size_override("font_size", 15)
	gd.pressed.connect(_go_guide)
	links.add_child(gd)

	var fine := _wrap((BuildAds.FINE_PRINT % ["T5" if GameState.max_craft_tier() >= 5 else "T4", BuildAds.LAB_START]).to_upper(), 13, UITheme.TEXT_DIM)
	fine.name = "FinePrint"
	k.add_child(fine)
	UITheme.wire_buttons(frame)


## v0.7.11: ORDER NOW. The ad as an instruction set: the Magic 8-Ball's plan for this build (what
## it farms, in order, and what's yours to do in the Smokehouse) and ORDER IT / CANCEL ORDER.
func _order(k: PanelKit, ad: Dictionary, col: Color) -> void:
	if order_for > 0 and GameState.find_crew(order_for).is_empty():
		order_for = 0
	_head(k, "ORDER NOW! THE MAGIC 8-BALL FARMS IT FOR YOU (OR A CAT)", UITheme.ACCENT)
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
	k.add_child(_wrap("EACH RUN IT GOES WHERE THE SCARCEST MATERIAL THE BUILD LACKS DROPS, AND BUILDS A PIECE WHEN ITS MATERIALS ARE IN. YOUR LOADOUT IS YOURS: IT FIGHTS WITH WHAT YOU WEAR.", 15, UITheme.TEXT_DIM))
	# v0.7.12: what the pig (v0.8.2: or the chosen cat) wears against the ad, and PUT IT ON
	var who := GameState.order_for_name(order_for)
	var miss := GameState.order_missing({"ad": ad["id"], "for": order_for})
	var wear := _wrap((("%s WEARS IT: MATCHED." % who) if miss.is_empty() else "%s WEAR%s %s: STILL MISSING %s." % [who, "" if order_for <= 0 else "S", "MOST OF IT" if miss.size() <= 3 else "PART OF IT",
		", ".join(PackedStringArray(miss)).to_upper()]), 15, UITheme.GOOD if miss.is_empty() else UITheme.TEXT)
	wear.name = "Wear"
	k.add_child(wear)
	var list := GameState.order_list()
	var pos := GameState.order_index(ad["id"], order_for)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	k.add_child(row)
	# (v0.8.2's FOR: you / a cat went in v0.9.29: cats wear no parts, so every order is yours)
	order_for = 0
	var label := "ORDER IT" if order_for <= 0 else "ORDER IT FOR %s" % who
	var tip := "Hand this ad to the Magic 8-Ball for %s (hired for free if it isn't yet). Switch it on with B or on the Map tab." % who.to_lower()
	if pos == 0:
		label = "CANCEL ORDER"
		tip = "Stop farming for this build (the next order on the list takes over, or the 8-Ball goes back to the lowest-reputation turf)."
	elif pos > 0:
		label = "TAKE OFF THE LIST (#%d)" % (pos + 1)
		tip = "It's number %d on the 8-Ball's list: farmed once the ones before it are matched." % (pos + 1)
	elif not list.is_empty():
		label = "ADD TO THE LIST" if order_for <= 0 else "ADD TO THE LIST FOR %s" % who
		tip = "The 8-Ball is farming for %s: this one comes after the %d order(s) on its list." % [BuildAds.get_ad(list[0])["product"], list.size()]
	var ob := UITheme.button(label)
	ob.name = "Order"
	ob.custom_minimum_size = Vector2(0, 42)
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.add_theme_font_size_override("font_size", 16)
	ob.clip_text = true
	ob.tooltip_text = tip
	ob.pressed.connect(_on_order.bind(ad["id"]))
	row.add_child(ob)
	var po := UITheme.button("EQUIP BEST: THIS BUILD")      # v0.9.17: the one EQUIP BEST
	po.name = "PutOn"
	po.custom_minimum_size = Vector2(0, 42)
	po.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	po.add_theme_font_size_override("font_size", 16)
	po.disabled = miss.is_empty()
	po.disabled = miss.is_empty() or (order_for > 0 and GameState.crew_away(GameState.find_crew(order_for)))
	po.tooltip_text = "Equip the best you have for this build on %s now: its keystone, its lanes (highest tier first), 4 of its set's pieces, its exotic upgrade and its fuels. Parts someone else wears stay on them." % who.to_lower()
	po.pressed.connect(_on_put_on.bind(ad["id"]))
	row.add_child(po)
	# v0.9.7: one click crafts everything the build lacks that you can make and afford now
	var steps := GameState.craft_for_ad_steps(ad, order_for)
	var cb := UITheme.button("CRAFT WHAT I CAN" + (" (%d)" % steps if steps > 0 else ""))
	cb.name = "CraftWhatICan"
	cb.custom_minimum_size = Vector2(0, 42)
	cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cb.add_theme_font_size_override("font_size", 16)
	cb.clip_text = true
	cb.disabled = steps == 0 or (order_for > 0 and GameState.crew_away(GameState.find_crew(order_for)))
	cb.tooltip_text = "Craft everything this build still lacks for %s that you can make and afford now: set pieces (buying their blueprints with the set's faction's favor), lane parts at your top tier, re-forging set pieces onto the build's lanes, the exotic upgrade and the mutations it seeks. It spends freely (no reserve) and locks what it makes." % who.to_lower()
	cb.pressed.connect(_on_craft.bind(ad["id"]))
	row.add_child(cb)
	if pos >= 0:                                 # v0.8.8: the order's loadout
		var li := GameState.order_loadout_index({"ad": ad["id"], "for": order_for})
		var lt := "AN ORDER FOR A CAT KEEPS NO LOADOUT." if order_for > 0 \
			else ("ITS LOADOUT, KEPT UP TO DATE WITH THE BEST YOU OWN FOR IT: \"%s\" (LOADOUT TAB)." % String(GameState.loadouts[li]["name"]).to_upper()) if li >= 0 \
			else "IT KEEPS NO LOADOUT (YOU DELETED IT)." if bool(GameState.orders()[pos].get("loadout_off", false)) \
			else "ITS LOADOUT APPEARS ON THE LOADOUT TAB IN A MOMENT."
		var lw := _wrap(lt, 15, UITheme.TEXT_DIM)
		lw.name = "OrderLoadout"
		k.add_child(lw)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 8)
	k.add_child(row2)
	row = row2
	if not GameState.eightball.is_empty():
		# v0.9.38: WEAR marks this build (once ordered) as the one the 8-Ball dresses you for; AUTO-EQUIP is gone
		var on_order: bool = GameState.orders().any(func(o): return String(o.get("ad", "")) == String(ad["id"]) and int(o.get("for", 0)) == 0)
		var auto: bool = on_order and GameState.is_wear_order({"ad": String(ad["id"]), "for": 0})
		var ae := UITheme.button("MY BUILD: %s" % ("ON" if auto else "OFF"))
		ae.name = "AutoEquip"
		ae.disabled = not on_order
		ae.toggle_mode = true
		ae.set_pressed_no_signal(auto)
		ae.custom_minimum_size = Vector2(0, 42)
		ae.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ae.add_theme_font_size_override("font_size", 15)
		ae.tooltip_text = "On: this is MY BUILD (one at a time; order it first). The 8-Ball's runs go for it and the hands raise and dress you by it, as far as HANDS on the Loadout tab allows. Off: it is on the wish list: its pieces are kept when they drop."
		ae.pressed.connect(func():
			# v0.9.84: marking a build that would change the kit shows what would change and asks first
			var mine := GameState.is_wear_order({"ad": String(ad["id"]), "for": 0})
			var would: Array = [] if mine else GameState.my_build_would_change(String(ad["id"]))
			if not would.is_empty() and not ae.has_meta("armed"):
				ae.set_meta("armed", true)
				ae.text = "PUT ON %d PART%s? CLICK AGAIN" % [would.size(), "" if would.size() == 1 else "S"]
				ae.add_theme_color_override("font_color", UITheme.HOT)
				GameState.notify.emit("Marking it as MY BUILD puts on: %s. Click again to go ahead (UNDO is on the Loadout tab)." % ", ".join(PackedStringArray(would)), UITheme.HOT)
				return
			GameState.set_wear("" if mine else String(ad["id"]))
			Sfx.play("ui_click", -8.0)
			_rebuild())
		row.add_child(ae)


func _on_order(id: String) -> void:
	var i := GameState.order_index(id, order_for)
	if i >= 0:
		GameState.remove_order_at(i)
		Sfx.play("ui_click", -6.0)
	else:
		GameState.order_ad(id, order_for)
		Sfx.play("buy", -6.0)
	_rebuild()


func _on_put_on(id: String) -> void:
	var ad := BuildAds.get_ad(id)
	var cat := GameState.find_crew(order_for)
	if not cat.is_empty() and GameState.crew_away(cat):
		GameState.blocked("Can't put it on %s: it's out on an expedition." % cat["name"])
		return
	var r := GameState.equip_best(order_for, ad)
	var on: Array = r["on"]
	if on.is_empty():
		GameState.notify.emit("Nothing better for the %s in your stash" % ad["product"], UITheme.TEXT_DIM)
	else:
		Sfx.play("craft", -6.0)
		GameState.notify.emit("Put on for the %s: %s" % [ad["product"], ", ".join(PackedStringArray(on))], UITheme.GOOD)
	if String(r.get("held", "")) != "":               # v0.9.7: what someone else's wearing kept off
		GameState.blocked(String(r["held"]))


func _on_craft(id: String) -> void:
	var ad := BuildAds.get_ad(id)
	var made := GameState.craft_for_ad(ad, order_for)
	if made.is_empty():
		GameState.notify.emit("Nothing you can craft for the %s right now (short of Sprinkles, materials or favor?)" % ad["product"], UITheme.TEXT_DIM)
	else:
		Sfx.play("craft", -6.0)
		GameState.notify.emit("Crafted for the %s: %s" % [ad["product"], ", ".join(PackedStringArray(made))], UITheme.GOOD)
	_rebuild()


# ----------------------------------------------------------------------- v0.8.8: custom orders
func _on_new_custom(from_id: String) -> void:
	var id := GameState.new_custom_ad(from_id)
	Sfx.play("buy", -8.0)
	show_ad(id)


## A custom build: its name, what it wants (pick from lists), what's in the box and ORDER IT.
func _custom(ad: Dictionary) -> void:
	var col := BuildAds.arch_color("Custom")
	var id := String(ad["id"])
	var frame := PanelContainer.new()
	frame.name = "Custom"
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.078, 0.106, 0.125, 0.9)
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
	var oi := GameState.order_index(id)
	_title(k, "CUSTOM ORDER%s" % (("  ·  ON ORDER (#%d) FOR %s" % [oi + 1, GameState.order_for_name(int(GameState.orders()[oi]["for"]))]) if oi >= 0 else ""), col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	k.add_child(top)
	var ne := UITheme.line_edit("NAME YOUR BUILD", String(ad["product"]), GameState.CUSTOM_NAME_MAX)
	ne.name = "CustomName"
	ne.add_theme_font_size_override("font_size", 20)
	ne.text_submitted.connect(func(t): _set_field(id, "product", t))
	ne.focus_exited.connect(func():
		if is_instance_valid(ne) and ne.text != String(ad["product"]):
			_set_field(id, "product", ne.text))
	top.add_child(ne)
	var db := UITheme.button("DELETE")
	db.name = "DeleteCustom"
	db.custom_minimum_size = Vector2(110, 34)
	db.add_theme_font_size_override("font_size", 15)
	db.tooltip_text = "Throw this build away, and every order for it (their loadouts stay on the Loadout tab)."
	db.pressed.connect(func():
		GameState.delete_custom_ad(id)
		Sfx.play("ui_click", -6.0)
		current = String(BuildAds.shown("")[0]["id"])
		_rebuild())
	top.add_child(db)
	k.add_child(_wrap("PICK WHAT YOU WANT. THE 8-BALL FARMS, CRAFTS AND PUTS IT ON LIKE ANY AD; HOW WELL IT FIGHTS IS UP TO YOU.", 15, UITheme.TEXT_DIM))

	var g := GridContainer.new()
	g.name = "Spec"
	g.columns = 4
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 4)
	k.add_child(g)
	# the set, the keystone, the exotic, the home map (v0.9.7: every list shows what each choice
	# does, and the long ones filter as you type)
	var sets := [""] + SetDB.SETS.keys()
	_pick(g, "SET", "CustomSet", sets.map(func(x): return "NO SET" if x == "" else String(SetDB.SETS[x]["name"])), sets.find(String(ad["set"])),
		func(i): _set_field(id, "set", sets[i]), "", sets.map(_set_desc))
	# v0.9.2: how many pieces of it, and a second set to mix in
	var counts := range(2, BuildAds.SET_NEEDS + 1)          # v0.9.72: up to the five-piece bonus (it stopped at 4)
	if BuildAds.has_set(ad):
		var sd: Dictionary = SetDB.SETS.get(String(ad["set"]), {})
		_pick(g, "SET PIECES", "CustomSetN", counts.map(func(n): return "%d (UP TO THE %d-PIECE BONUS)" % [n, n]), counts.find(int(ad.get("set_n", BuildAds.SET_NEEDS))),
			func(i): _set_field(id, "set_n", counts[i]), "How many pieces of the set to wear: 2, 3, 4 and 5 pieces each turn on one more of its bonuses.",
			counts.map(func(n): return _bonus_desc(String(ad["set"]), n)))
		var sets2 := [""] + SetDB.SETS.keys().filter(func(x): return x != String(ad["set"]))
		_pick(g, "SECOND SET", "CustomSet2", sets2.map(func(x): return "NONE" if x == "" else String(SetDB.SETS[x]["name"])), sets2.find(String(ad.get("set2", ""))),
			func(i): _set_field(id, "set2", sets2[i]), "Mix and match: a second set's 2- or 3-piece bonus beside the first set's. Both counts together can't be more than the slots the keystone leaves.",
			sets2.map(_set_desc))
		if String(ad.get("set2", "")) != "":
			var sd2: Dictionary = SetDB.SETS.get(String(ad["set2"]), {})
			_pick(g, "SECOND SET PIECES", "CustomSet2N", counts.map(func(n): return "%d" % n), counts.find(int(ad.get("set2_n", 2))),
				func(i): _set_field(id, "set2_n", counts[i]), "", counts.map(func(n): return _bonus_desc(String(ad["set2"]), n)))
	var keys := [""] + ItemDB.KEYSTONES.keys()
	_pick(g, "KEYSTONE", "CustomKey", keys.map(func(x): return "NONE" if x == "" else "%s (%s)" % [ItemDB.KEYSTONES[x]["name"], ItemDB.SLOT_NAMES[ItemDB.KEYSTONES[x]["slot"]]]),
		keys.find(BuildAds.key_id(ad)), func(i): _set_field(id, "key", keys[i]), "", keys.map(_key_desc))
	var cur_x := String(ad["upgrade"].get("exotic", ""))
	var exos := [""]
	for f in ad["fuels"]:
		for x in ExoticDB.for_fuel(f):        # v0.9.9: one exotic per fuel and slot
			exos.append(x)
	if cur_x != "" and not exos.has(cur_x):
		exos.insert(1, cur_x)
	_pick(g, "EXOTIC", "CustomExotic", exos.map(func(x):
		if x == "":
			return "NONE"
		var e := ExoticDB.get_exotic(x)
		return "%s (%s)" % [e.get("name", x), ItemDB.SLOT_NAMES.get(e.get("slot", ""), "")]), exos.find(cur_x),
		func(i): _set_field(id, "exotic", exos[i]), "", exos.map(_exo_desc))
	# (v0.9.15: no HOME MAP pick: a custom build's home is its set's map, or where you fight when it has no set)
	# a lane for every slot
	for slot in ItemDB.SLOTS:
		var lanes: Array = ItemDB.lanes_for_slot(slot)
		var cur: String = String(ad["lanes"][slot])
		var key_here: bool = slot == BuildAds.key_slot(ad)
		var nm: String = String(ItemDB.SLOT_NAMES.get(slot, slot))
		_pick(g, nm + (" *" if key_here else ""), "CustomLane_" + slot, lanes.map(func(l): return BuildAds.lane_name(l)), lanes.find(cur),
			func(i): _set_field(id, "lane:" + slot, lanes[i]),
			"The keystone takes this slot; the lane is for a part if you swap it out." if key_here else "", lanes.map(_lane_desc))
	# affixes and fuels
	var affs := [""] + ItemDB.AFFIXES.keys()
	for i in GameState.CUSTOM_MAX_AFFIXES:
		var cur: String = String(ad["aff"][i]) if i < ad["aff"].size() else ""
		_pick(g, "AFFIX %d" % (i + 1), "CustomAff%d" % i, affs.map(func(a): return "NONE" if a == "" else String(ItemDB.AFFIXES[a]["label"])), affs.find(cur),
			func(j): _set_field(id, "aff:%d" % i, affs[j]), "", affs.map(_aff_desc))
	# v0.9.47: what the order asks of a part
	for a in ad["aff"]:
		var is_must: bool = (ad.get("must", []) as Array).has(a)
		_pick(g, String(ItemDB.AFFIXES[a]["label"]).to_upper().left(11), "CustomMust_" + String(a), ["NICE TO HAVE", "A MUST"], 1 if is_must else 0,
			func(j): _set_field(id, "must:" + String(a), "true" if j == 1 else "false"),
			"A MUST: a slot only counts as filled by a part that has this affix. NICE TO HAVE: it only breaks ties.", [])
	var rolls := [0, 50, 75]
	_pick(g, "MUST ROLL", "CustomRoll", ["ANY ROLL", "TOP HALF", "TOP QUARTER"], maxi(0, rolls.find(int(ad.get("roll", 0)))),
		func(j): _set_field(id, "roll", rolls[j]), "How well a MUST affix has to have rolled, within its range.", [])
	var qfl := [0, 2, 3, 4]
	_pick(g, "QUALITY", "CustomQmin", ["ANY", "TUNED", "MUTATED", "MALEVOLENT"], maxi(0, qfl.find(int(ad.get("qmin", 0)))),
		func(j): _set_field(id, "qmin", qfl[j]), "The lowest quality a part may be to fill a slot. Tuned has 1 affix, Mutated 2, Malevolent 3.", [])
	_pick(g, "+ PARTS", "CustomPlus", ["NOT ASKED", "ASKED FOR"], 1 if bool(ad.get("plus", false)) else 0,
		func(j): _set_field(id, "plus", "true" if j == 1 else "false"), "Asked for: only a + part (the half-step) fills a slot.", [])
	var tl := range(0, Balance.TEMPER_MAX + 1)
	_pick(g, "TEMPER TO", "CustomTemper", tl.map(func(t): return "NOT ASKED" if t == 0 else "+%d" % t), clampi(int(ad.get("temper", 0)), 0, Balance.TEMPER_MAX),
		func(j): _set_field(id, "temper", tl[j]), "The 8-Ball tempers this build's parts up to this level (the least tempered first), while it can pay without going under the reserve.", [])
	if String(ad.get("only", "")) == "":
		var saffs := [""] + ItemDB.AFFIXES.keys()
		for slot in ItemDB.SLOTS:
			var own: Array = (ad.get("slot_aff", {}) as Dictionary).get(slot, [])
			var own_txt := "THE BUILD'S MUSTS" if own.is_empty() else "MUST: " + ", ".join(PackedStringArray(own.map(func(a): return String(ItemDB.AFFIXES[a]["label"]).to_upper()))) + " (PICK TO CLEAR)"
			_pick(g, String(ItemDB.SLOT_NAMES.get(slot, slot)).to_upper().get_slice(" ", 0).left(7) + " MUST",
				"CustomSaff_" + slot, saffs.map(func(a): return own_txt if a == "" else (("TAKE OFF " if own.has(a) else "ADD ") + String(ItemDB.AFFIXES[a]["label"]).to_upper())), 0,
				func(j): _set_field(id, "saff:" + slot, saffs[j]),
				"This slot's own MUST affixes, in place of the build's (up to 3).", [])
	# v0.9.2: mutations to seek
	var mutl := [""] + ItemDB.BEHAVIORS.keys()
	for i in GameState.CUSTOM_MAX_MUTATIONS:
		var cur: String = String(ad.get("mut", [])[i]) if i < (ad.get("mut", []) as Array).size() else ""
		_pick(g, "BEHAVIOR %d" % (i + 1), "CustomMut%d" % i, mutl.map(func(m): return "NONE" if m == "" else BuildAds.mutation_name(m).to_upper()), mutl.find(cur),
			func(j): _set_field(id, "mut:%d" % i, mutl[j]),
			"A part behavior to seek on any part of the build (one of each is all a kit uses). Mutated and Malevolent parts roll them; Refine > BEHAVIOR rolls or changes one on any part for Chemicals, and CRAFT FOR THE ORDER does that for you.",
			mutl.map(func(m): return "" if m == "" else String(ItemDB.BEHAVIORS[m].get("desc", ""))))
	for i in GameState.CUSTOM_MAX_FUELS:
		var fuels: Array = FuelDB.FUELS.keys() if i == 0 else [""] + FuelDB.FUELS.keys()     # (the first can't be none)
		var cur: String = String(ad["fuels"][i]) if i < ad["fuels"].size() else ""
		_pick(g, "FUEL %d" % (i + 1) + (" (SIGNATURE)" if i == 0 else ""), "CustomFuel%d" % i,
			fuels.map(func(f): return "NONE" if f == "" else String(FuelDB.FUELS[f]["name"])), fuels.find(cur),
			func(j): _set_field(id, "fuel:%d" % i, fuels[j]), "", fuels.map(func(f): return "" if f == "" else String(FuelDB.FUELS[f].get("desc", ""))))
	_picks_do(k, ad)

	_box(k, ad, col)
	_order(k, ad, col)
	UITheme.wire_buttons(frame)


func _title(k: PanelKit, t: String, col: Color) -> void:
	var l := UITheme.label(t, UITheme.SIZE_BIG, col)
	l.name = "CustomTitle"
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", UITheme.OUTLINE)
	k.add_child(l)


## A label and a list to pick from, two grid cells. v0.9.7: a SearchPicker: every choice shows
## what it does (descs, one per item), and a long list filters as you type.
func _pick(g: GridContainer, label: String, nm: String, items: Array, selected: int, cb: Callable, tip := "", descs: Array = []) -> SearchPicker:
	var l := UITheme.label(label.to_upper(), 15, UITheme.TEXT_DIM)
	l.custom_minimum_size = Vector2(110, 0)
	if tip != "":
		l.tooltip_text = tip
		l.mouse_filter = Control.MOUSE_FILTER_PASS
	g.add_child(l)
	var ob := SearchPicker.new()
	ob.name = nm
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.custom_minimum_size = Vector2(200, 32)
	ob.add_theme_font_size_override("font_size", 14)
	for n in items.size():
		ob.add_choice(String(items[n]).to_upper(), String(descs[n]) if n < descs.size() else "")
	ob.select(clampi(selected, 0, maxi(0, items.size() - 1)))
	if tip != "" and ob.tooltip_text == "":
		ob.tooltip_text = tip
	ob.item_selected.connect(cb)
	g.add_child(ob)
	return ob


## v0.9.72: what a set's n-piece bonus does (the five-piece one is the set's T5 line).
static func _bonus_desc(sid: String, n: int) -> String:
	var sd: Dictionary = SetDB.SETS.get(sid, {})
	if n >= 5:
		return SetDB.flare_text(sid)
	return String(sd.get("bonus", {}).get(n, {}).get("text", ""))


## v0.9.7: what each kind of choice does, for the pickers.
static func _set_desc(sid: String) -> String:
	if sid == "" or not SetDB.SETS.has(sid):
		return "No set: every slot wears a lane part."
	var sd: Dictionary = SetDB.SETS[sid]
	var where := ("Drops at %s" % WorldDB.DESTINATIONS[sd["dest"]]["name"]) if String(sd.get("dest", "")) != "" else "A rare drop anywhere"
	var bits := []
	for n in [2, 3, 4]:
		bits.append("%d: %s" % [n, sd["bonus"][n]["text"]])
	if SetDB.flare_text(sid) != "":
		bits.append("T5: %s" % SetDB.flare_text(sid))
	if SetDB.piece_text(sid) != "":
		bits.append("Pieces: %s" % SetDB.piece_text(sid))
	return "%s. %s" % [where, "  ".join(PackedStringArray(bits))]


static func _key_desc(kid: String) -> String:
	if kid == "" or not ItemDB.KEYSTONES.has(kid):
		return "No keystone: every slot wears a lane part or set piece."
	var kd: Dictionary = ItemDB.KEYSTONES[kid]
	var cost := String(kd.get("cost_text", ""))
	return "%s slot. %s.%s" % [ItemDB.SLOT_NAMES[kd["slot"]], String(kd["rule"]).trim_suffix("."), (" The cost: %s." % cost.trim_suffix(".")) if cost != "" else ""]


static func _exo_desc(x: String) -> String:
	if x == "":
		return "No exotic upgrade."
	var e := ExoticDB.get_exotic(x)
	if e.is_empty():
		return ""
	var tf := String(e["bonus"].get("transform", {}).get("name", ""))
	var t := String(e["bonus"]["text"]).strip_edges()
	return (t if t.ends_with(".") else t + ".") + ((" Turns it into %s." % tf) if tf != "" else "")


static func _lane_desc(lane: String) -> String:
	var a: Dictionary = ItemDB.ARCHETYPES.get(lane, {})
	if a.is_empty():
		return ""
	return "%s. ▲ %s  ▼ %s" % [String(a.get("plays_like", "")), a["benefit"], a["drawback"]]


static func _aff_desc(aid: String) -> String:
	if aid == "" or not ItemDB.AFFIXES.has(aid):
		return ""
	var a: Dictionary = ItemDB.AFFIXES[aid]
	return "%s, up to %s (on a Tuned part; higher qualities roll more)" % [GameState.affix_text({"id": aid, "value": float(a["min"])}), GameState.affix_text({"id": aid, "value": float(a["max"])})]


## Under the pickers: the rules your picks bring, in a few lines.
func _picks_do(k: PanelKit, ad: Dictionary) -> void:
	var lines := []
	if BuildAds.key_id(ad) != "":
		lines.append("[color=#ff5a2a]%s:[/color] %s" % [BuildAds.keystone_name(BuildAds.key_id(ad)).to_upper(), _key_desc(BuildAds.key_id(ad))])
	for w in BuildAds.set_wants(ad):
		var sd: Dictionary = SetDB.SETS.get(String(w[0]), {})
		for n in range(2, mini(int(w[1]), 4) + 1):          # (the five-piece bonus is the set's T5 line, below)
			lines.append("[color=#%s]%s %d:[/color] %s" % [ItemDB.SET_PIECE_COLOR, String(sd.get("name", "")).to_upper(), n, sd["bonus"][n]["text"]])
		if SetDB.flare_text(String(w[0])) != "":
			lines.append("[color=#%s]%s T5:[/color] %s" % [ItemDB.SET_PIECE_COLOR, String(sd.get("name", "")).to_upper(), SetDB.flare_text(String(w[0]))])
	var x := String(ad.get("upgrade", {}).get("exotic", ""))
	if x != "":
		lines.append("[color=#%s]%s:[/color] %s" % [ItemDB.EXOTIC_COLOR, String(ExoticDB.get_exotic(x).get("name", x)).to_upper(), _exo_desc(x)])
	for m in BuildAds.mutations(ad):
		lines.append("[color=#c070ff]%s:[/color] %s" % [BuildAds.mutation_name(m).to_upper(), ItemDB.BEHAVIORS.get(m, {}).get("desc", "")])
	if lines.is_empty():
		return
	_head(k, "WHAT YOUR PICKS DO", BuildAds.arch_color("Custom"))
	var rt := RichTextLabel.new()
	rt.name = "PicksDo"
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.add_theme_font_size_override("normal_font_size", 14)
	rt.text = "\n".join(PackedStringArray(lines))
	k.add_child(rt)


func _set_field(id: String, field: String, value) -> void:
	if GameState.set_custom_field(id, field, value):
		Sfx.play("ui_click", -10.0)


## What's in the box: every slot's lane or keystone, the set, the fuels, the affixes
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
		var wl := UITheme.label(what, 15, UITheme.ACCENT if l["kind"] == "keystone" else UITheme.TEXT)
		wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		wl.custom_minimum_size = Vector2(300, 0)
		g.add_child(wl)
		g.add_child(_mark(l["have"], int(l["tier"])))
	# the set (v0.8.8: a custom build may have none; v0.9.2: or two, mixed)
	var sets: Array = ck["sets"]
	if sets.is_empty():
		sets = [{"id": "", "name": "", "have": 0, "need": 0}]
	for si in sets.size():
		var st: Dictionary = sets[si]
		g.add_child(UITheme.label("SET" if si == 0 else "", 15, UITheme.TEXT_DIM))
		var sw := UITheme.label(("%d %s PIECES, IN ANY SLOTS" % [int(st["need"]), String(st["name"]).to_upper()]) if String(st["id"]) != "" else "NO SET", 15, Color(ItemDB.SET_PIECE_COLOR))
		sw.name = "SetLine%d" % si
		sw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sw.custom_minimum_size = Vector2(300, 0)
		sw.tooltip_text = "2, 3, 4 and 5 pieces each turn on one more of the set's bonuses. Each piece rolls a lane of its slot: keep the ones on this build's lanes."
		sw.mouse_filter = Control.MOUSE_FILTER_PASS
		g.add_child(sw)
		var sm := UITheme.label("%d/%d" % [int(st["have"]), int(st["need"])] if String(st["id"]) != "" else "", 15, UITheme.GOOD if int(st["have"]) >= int(st["need"]) else UITheme.BAD)
		sm.name = "SetMark" if si == 0 else "SetMark%d" % si
		g.add_child(sm)
	# v0.9.2: the mutations it seeks
	for mi in (ck["muts"] as Array).size():
		var m: Dictionary = ck["muts"][mi]
		g.add_child(UITheme.label("BEHAVIOR" if mi == 0 else "", 15, UITheme.TEXT_DIM))
		var gain := float(ad.get("mut_gain", 0.0))
		var mw := UITheme.label("%s, ON ANY PART OF THE BUILD%s" % [String(m["name"]).to_upper(), ("  (LAB: %+.1f)" % gain) if gain != 0.0 and mi == 0 else ""], 15, Color("c070ff"))
		mw.name = "MutLine%d" % mi
		mw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mw.custom_minimum_size = Vector2(300, 0)
		mw.tooltip_text = "%s: %s. One part with it is the whole effect (they don't stack). Mutated and Malevolent parts roll one; Refine > BEHAVIOR rolls or changes one on any part for Chemicals." % [String(m["name"]), String(ItemDB.BEHAVIORS[m["id"]].get("desc", ""))]
		mw.mouse_filter = Control.MOUSE_FILTER_PASS
		g.add_child(mw)
		g.add_child(_mark(bool(m["have"]), 0))
	var up := BuildAds.upgrade(ad)
	if not up.is_empty():     # v0.8.8: a custom build's exotic; v0.9.41: every build has one
		g.add_child(UITheme.label("EXOTIC", 15, UITheme.TEXT_DIM))
		var xw := UITheme.label("%s (%s)" % [String(up["name"]).to_upper(), String(ItemDB.SLOT_NAMES[up["slot"]]).to_upper()], 15, Color(ItemDB.EXOTIC_COLOR))
		xw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		xw.custom_minimum_size = Vector2(300, 0)
		xw.tooltip_text = String(up["text"])
		xw.mouse_filter = Control.MOUSE_FILTER_PASS
		g.add_child(xw)
		var xh := GameState.stash.any(func(it): return String(it.get("base", "")) == String(up["id"]) and GameState.available_to_owner(it))
		g.add_child(_mark(xh, 0))
	# the fuels
	for f in ck["fuels"]:
		g.add_child(UITheme.label("FUEL" if f == ck["fuels"][0] else "", 15, UITheme.TEXT_DIM))
		g.add_child(UITheme.label(String(f["name"]).to_upper() + (" (SIGNATURE)" if f == ck["fuels"][0] and ck["fuels"].size() > 1 else ""), 15,
			Color(FuelDB.FUELS[f["id"]]["color"])))
		var fm := UITheme.label("STILL" if f["have"] else "NEED", 15, UITheme.GOOD if f["have"] else UITheme.BAD)
		fm.tooltip_text = "A still for it in Production" if f["have"] else "No still for it yet (Production)"
		fm.mouse_filter = Control.MOUSE_FILTER_PASS
		g.add_child(fm)
	var extra := k.text("[color=#%s]AFFIXES IT ASKS FOR (ON EVERY PART):[/color] %s\n[color=#%s]HOME TURF:[/color] %s" % [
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
		var l := UITheme.label(text, 17, Color("0c1115"))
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
		draw_polyline(loop, Color("0c1115"), 2.0)
