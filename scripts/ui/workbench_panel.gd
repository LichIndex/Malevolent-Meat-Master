class_name WorkbenchPanel
extends RefCounted
## The workbench's pages (v0.4). v0.7.7: CRAFT, SETS and BENCH fill the CRAFT tab (CraftTab) and
## REFINE the REFINE tab (RefineTab), which lay these pieces out wide; the Production tab's
## workbench shows the bench and links to them. host = whatever shows them (refresh_panel()).
## Workbench detail panel (v0.4):
##   CRAFT  - archetype lanes by tier (you need the lane's blueprint, and the
##            tier follows your best threat), plus the T0 starter parts.
##   SETS   - set blueprints for Blueprint Shards.
##   REFINE - perfect one part: raise quality, the per-affix reroll ladder
##            (Reroll / Optimize), Mutate the
##            behavior with Mutagen, and Re-forge it into another lane.
##   BENCH  - Workbench upgrades, quality odds, and the lane blueprints you know.

const SUBS := ["CRAFT", "SETS", "REFINE", "BENCH"]
const CRAFT_SLOTS := ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
const RUNG_NAMES := ["SPRINKLES", "+ MATERIALS", "+ FAVOR"]

var sub := "CRAFT"
var craft_slot := "line"
var craft_tier := 0                 # 0 = follow max_craft_tier()
var refine_uid := 0
var host                            # v0.7.7: ProductionTab, CraftTab or RefineTab (anything with refresh_panel())


func build(kit: PanelKit) -> void:
	match sub:
		"CRAFT":
			_craft(kit)
		"SETS":
			_sets(kit)
		"REFINE":
			_refine(kit)
		"BENCH":
			_bench(kit)


func _wallet_line() -> String:
	return "%d chemicals · favor with %d factions" % [int(GameState.mats.get("chem", 0.0)), GameState.favor.keys().filter(func(f): return float(GameState.favor[f]) >= 1.0).size()]


# ----------------------------------------------------------------------- craft
func _craft(kit: PanelKit) -> void:
	var top := GameState.max_craft_tier()
	if craft_tier <= 0 or craft_tier > top:
		craft_tier = top
	kit.header("Workbench", UITheme.ACCENT, "icon_bench", "lv %d · %s" % [int(GameState.upgrades["workbench"]), _wallet_line()])
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 3)
	flow.add_theme_constant_override("v_separation", 3)
	kit.add_child(flow)
	for slot in CRAFT_SLOTS:
		var b := UITheme.button("", ItemDB.SLOT_ICONS[slot])
		b.custom_minimum_size = Vector2(42, 42)
		b.toggle_mode = true
		b.set_pressed_no_signal(slot == craft_slot)
		b.tooltip_text = ItemDB.SLOT_NAMES[slot]
		b.pressed.connect(_pick_slot.bind(slot))
		flow.add_child(b)
	kit.note(String(ItemDB.SLOT_NAMES[craft_slot]).to_upper(), UITheme.ACCENT)
	# tier picker
	var tiers := HBoxContainer.new()
	tiers.add_theme_constant_override("separation", 3)
	kit.add_child(tiers)
	for t in range(1, TierTable.TOP + 1):
		var tb := UITheme.button("T%d" % t)
		tb.toggle_mode = true
		tb.set_pressed_no_signal(t == craft_tier)
		tb.disabled = t > top
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 34)
		tb.tooltip_text = ("Tier %d" % t) if t <= top else "Tier %d unlocks at best threat %d" % [t, int(Balance.TIER_UNLOCK[t])]
		tb.pressed.connect(_pick_tier.bind(t))
		tiers.add_child(tb)
	if top < TierTable.TOP:
		kit.note("T%d UNLOCKS AT BEST THREAT %d." % [top + 1, int(Balance.TIER_UNLOCK[top + 1])])
	# the lanes
	for lane in ItemDB.lanes_for_slot(craft_slot):
		kit.sep()
		lane_card(kit, lane)
	# the starter part
	for base in starters_for(craft_slot):
		kit.sep()
		starter_card(kit, base)


## v0.7.7: one lane at craft_tier, for the CRAFT tab's cards (and the list above).
func lane_card(kit: PanelKit, lane: String) -> void:
	var a: Dictionary = ItemDB.ARCHETYPES[lane]
	var base := ItemDB.lane_part(lane, craft_tier)
	var slot := String(ItemDB.part_def(base).get("slot", craft_slot))
	var sample := {"base": base, "quality": 1, "affixes": [], "behavior": ""}
	var feeds: Array = a.get("feeds", [])
	kit.header(String(ItemDB.part_def(base).get("name", a["name"])), UITheme.TEXT, ItemDB.SLOT_ICONS[slot],
		"%s lane%s" % [a["name"], (" · " + ", ".join(PackedStringArray(feeds))) if not feeds.is_empty() else ""])
	var lines := [GameState.item_primary_text(sample).to_upper()]
	lines.append_array(GameState.item_lane_lines(sample).slice(1))
	kit.text("\n".join(PackedStringArray(lines)))
	if String(a.get("plays_like", "")) != "":
		kit.note(String(a["plays_like"]).to_upper())
	if GameState.lane_blueprints.has(lane):
		kit.action("CRAFT T%d" % craft_tier, GameState.craft_cost(base), _do_craft.bind(base), GameState.can_craft_lane(lane, craft_tier), ItemDB.SLOT_ICONS[slot])
	else:
		kit.note("THE %s LANE IS NOT KNOWN ON THIS SAVE." % String(a["name"]).to_upper(), UITheme.HOT)      # (every lane is known from the start since v0.9.88)


func starters_for(slot: String) -> Array:
	return ItemDB.STARTER_IDS.filter(func(b): return ItemDB.PARTS[b]["slot"] == slot)


func starter_card(kit: PanelKit, base: String) -> void:
	var p: Dictionary = ItemDB.PARTS[base]
	kit.header(p["name"], UITheme.TEXT_DIM, ItemDB.SLOT_ICONS[p["slot"]], "T0 starter · no lane")
	kit.note(GameState.item_primary_text({"base": base, "quality": 1, "affixes": [], "behavior": ""}).to_upper(), UITheme.ACCENT)
	kit.action("CRAFT T0", GameState.craft_cost(base), _do_craft.bind(base), true, ItemDB.SLOT_ICONS[p["slot"]])


func _pick_slot(slot: String) -> void:
	craft_slot = slot
	Sfx.play("ui_click", -10.0)
	host.refresh_panel()


func _pick_tier(t: int) -> void:
	craft_tier = t
	Sfx.play("ui_click", -10.0)
	host.refresh_panel()


func _do_craft(base: String) -> void:
	var it := GameState.craft(base)
	if it.is_empty():
		return
	Sfx.play("craft", -4.0)
	refine_uid = int(it["uid"])
	GameState.notify.emit("Crafted: " + GameState.item_name(it), GameState.item_color(it))


# ----------------------------------------------------------------------- sets
func _owns_piece_of(sid: String) -> bool:
	for it in GameState.stash:
		if GameState.item_set(it) == sid:
			return true
	return false


func _sets(kit: PanelKit) -> void:
	kit.header("Set blueprints", UITheme.SHARDS, "icon_shards",
		"favor with a set's faction buys its blueprints · break down set pieces for more")
	kit.note("A BLUEPRINT COSTS %d FAVOR WITH THE SET'S FACTION (ITS HOME MAP'S; v0.9.26: IT WAS SHARDS) AND LETS YOU CRAFT THAT PIECE FOREVER, ON ITS OWN LANE, AT YOUR BEST TIER (T%d)." % [Balance.SET_BLUEPRINT_COST, GameState.max_craft_tier()], UITheme.TEXT)
	var by_build := {}
	var order := []
	for sid in SetDB.SETS:
		var b := String(SetDB.SETS[sid].get("build", ""))
		if b == "":
			b = "Other"
		if not by_build.has(b):
			by_build[b] = []
			order.append(b)
		by_build[b].append(sid)
	for build_name in order:
		kit.sep()
		kit.note(String(build_name).to_upper() + " SETS", UITheme.ACCENT)
		for sid in by_build[build_name]:
			_set_block(kit, sid)


func _set_block(kit: PanelKit, sid: String) -> void:
	var sd: Dictionary = SetDB.SETS[sid]
	var col := SetDB.set_color(sid)
	# v0.9.89: where its pieces' material comes from (it said where the set dropped; nothing drops a part)
	var home := RecipeDB.set_home(sid)
	var where := "built at the Workbench"
	if home != "":
		where = "built with %s (%s)" % [RecipeDB.mat_name(RecipeDB.place_id(home)), String(WorldDB.DESTINATIONS[home]["name"])]
	kit.header(sd["name"], col, "icon_crate", ("%s · " % FuelDB.FUELS[sd["fuel"]]["name"] if sd["fuel"] != "" and FuelDB.FUELS.has(sd["fuel"]) else "all fuels · ") + where)
	var lines := []
	for tier in [2, 3, 4]:
		lines.append("[color=#a8977c]%d:[/color] %s" % [tier, sd["bonus"][tier]["text"]])
	if SetDB.flare_text(sid) != "":
		lines.append("[color=#ff5a2a]T5:[/color] %s" % SetDB.flare_text(sid))
	if SetDB.piece_text(sid) != "":
		lines.append("[color=#a8977c]PIECES:[/color] %s" % SetDB.piece_text(sid))
	kit.text("\n".join(PackedStringArray(lines)))
	var rare_locked: bool = sd.get("rare", false) and not _owns_piece_of(sid)
	for piece in sd["pieces"]:
		var pd: Dictionary = SetDB.PIECES[piece]
		# v0.9.7: the set's name is in the header above and the page is the blueprints, so a button
		# names the slot (and its price: Shards to learn it, or CRAFT once known); a badge on the right
		# says whether you own one of this piece and its best tier
		var label := String(pd["slot"]).to_upper()          # (short: LINE, NOZZLE, CHASSIS... the card is narrow)
		var row := HBoxContainer.new()
		row.name = "Piece_" + piece
		row.add_theme_constant_override("separation", 4)
		kit.add_child(row)
		if GameState.set_blueprints.has(piece):
			var cb := kit.action("CRAFT " + label, GameState.craft_cost(piece), _craft_set.bind(piece), true, ItemDB.SLOT_ICONS[pd["slot"]])
			cb.tooltip_text = "Build the %s (%s) at T1 for %s. Refine > BUILD THE NEXT TIER raises it a tier at a time.\n%s" % [pd["name"], ItemDB.SLOT_NAMES[pd["slot"]], GameState.cost_text(GameState.craft_cost(piece)), _needs_tip(GameState.craft_cost(piece))]
			cb.reparent(row)
			cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		elif rare_locked:
			var n := UITheme.label(label + ":%s FIRST." % (_reward_source(sid) if _reward_source(sid) != "" else " OWN ONE PIECE OF THE SET"), 14, UITheme.TEXT_DIM)      # v0.9.89: "FIND ONE PIECE OR": nothing drops one
			n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(n)
		else:
			var bb := kit.action(label, GameState.set_blueprint_cost(piece), _buy_bp.bind(piece), true, ItemDB.SLOT_ICONS[pd["slot"]])     # (the page is the blueprints: no "BLUEPRINT")
			bb.tooltip_text = "The %s blueprint, for the %s slot, for %s: craft it forever after." % [pd["name"], ItemDB.SLOT_NAMES[pd["slot"]], GameState.cost_text(GameState.set_blueprint_cost(piece))]
			bb.reparent(row)
			bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(_owned_badge(piece, pd))


## v0.9.7: whether you own the piece, as four tier pips (filled to the best tier you own, in its
## colour) and "T3" (×n when you own more than one); four dim pips when you own none.
func _owned_badge(piece: String, pd: Dictionary) -> HBoxContainer:
	var best := -1
	var n := 0
	for it in GameState.stash:
		if String(it.get("base", "")) == piece:
			n += 1
			best = maxi(best, GameState.item_tier(it))
	var box := HBoxContainer.new()
	box.name = "Owned"
	box.add_theme_constant_override("separation", 2)
	box.custom_minimum_size = Vector2(64, 0)
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	box.set_meta("tier", best)
	box.set_meta("count", n)
	var col := ItemDB.tier_color(best) if best >= 0 else UITheme.TEXT_DIM
	for t in range(1, TierTable.TOP + 1):
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(5, 14)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pip.color = col if best >= t else Color(col, 0.22)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(pip)
	if best >= 0:
		var l := UITheme.label("T%d%s" % [best, "×%d" % n if n > 1 else ""], 13, col)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(l)
		box.tooltip_text = "You own %d %s (best: T%d)." % [n, pd["name"], best]
	else:
		box.tooltip_text = "You don't own a %s." % pd["name"]
	return box


## " OR EARN <FACTION> REP <N>" when a faction reward unlocks this set's blueprints.
func _reward_source(sid: String) -> String:
	for fac in WorldDB.FACTIONS:
		var rewards: Dictionary = WorldDB.FACTIONS[fac]["rewards"]
		for lvl in rewards:
			if rewards[lvl].get("set_blueprint", "") == sid:
				return " EARN %s REP %d" % [String(WorldDB.FACTIONS[fac]["name"]).to_upper(), int(lvl)]
	return ""


func _craft_set(piece: String) -> void:
	var it := GameState.craft_set_piece(piece)
	if it.is_empty():
		return
	Sfx.play("craft", -4.0)
	refine_uid = int(it["uid"])
	GameState.notify.emit("Crafted: " + GameState.item_name(it), SetDB.set_color(GameState.item_set(it)))


func _buy_bp(piece: String) -> void:
	if GameState.buy_set_blueprint(piece):
		Sfx.play("buy", -6.0)


# ----------------------------------------------------------------------- refine
func _refine(kit: PanelKit) -> void:
	var it := GameState.find_item(refine_uid)
	if it.is_empty():
		it = GameState.find_item(int(GameState.equipped.get("line", 0)))
		refine_uid = int(it.get("uid", 0))
	kit.header("Refine", UITheme.ACCENT, "icon_bench", _wallet_line())
	if not it.is_empty():
		_refine_item(kit, it)
	kit.sep()
	kit.note("PICK AN ITEM:", UITheme.ACCENT)
	var items := GameState.stash.duplicate()
	items.sort_custom(_by_slot)
	for x in items:
		var row := ItemRow.make(x, int(x["uid"]) == refine_uid)      # v0.6.8: the shared two-line part row
		row.pressed.connect(_pick_item.bind(x["uid"]))
		kit.add_child(row)


func _refine_item(kit: PanelKit, it: Dictionary) -> void:
	if not refine_head(kit, it):
		return
	refine_quality(kit, it)
	refine_affixes(kit, it)
	kit.sep()
	refine_mutate(kit, it)
	refine_mark(kit, it)
	refine_reforge(kit, it)


## v0.7.7: the refine page in pieces, so the REFINE tab can lay them out in two columns.
## The part's name, tags and lines; false when it's out with the crew (nothing to refine).
func refine_head(kit: PanelKit, it: Dictionary) -> bool:
	var uid := int(it["uid"])
	var col := GameState.item_color(it)
	var tags := []
	if GameState.is_equipped(uid):
		tags.append("EQUIPPED")
	if GameState.in_loadout(uid):
		tags.append("IN A LOADOUT")
	var cat := GameState.crew_of(uid)          # v0.7.0
	if not cat.is_empty():
		tags.append("WORN BY " + String(cat["name"]).to_upper())
	if GameState.is_locked(it):
		tags.append("LOCKED")
	kit.note(GameState.item_name(it).to_upper() + ("  (" + ", ".join(PackedStringArray(tags)) + ")" if not tags.is_empty() else ""), col)
	var lines := [GameState.item_primary_text(it).to_upper()]
	lines.append_array(GameState.item_lane_lines(it))
	if it.get("behavior", "") != "" and ItemDB.BEHAVIORS.has(it["behavior"]):
		lines.append("[color=#c070ff]* %s[/color]" % String(ItemDB.BEHAVIORS[it["behavior"]]["label"]).to_upper())
	kit.text("\n".join(PackedStringArray(lines)))
	if GameState.part_out(uid):
		kit.note("OUT WITH %s ON AN EXPEDITION. REFINE IT WHEN IT'S BACK." % String(cat["name"]).to_upper(), UITheme.ACCENT)
		return false
	return true


func refine_quality(kit: PanelKit, it: Dictionary) -> void:
	var uid := int(it["uid"])
	var tp := GameState.top_plan(it)             # v0.9.81: every step below in one button
	if int(tp["steps"]) > 1:
		var tb := kit.action("BRING TO TOP: %s  (%d STEPS)" % [", ".join(PackedStringArray(tp["what"])), int(tp["steps"])], tp["cost"], _bring_top.bind(uid), true)
		tb.name = "BringTop"
		tb.tooltip_text = "Every step you can pay for, in order: a tier at a time to your Workbench's top, the half-step, quality to Malevolent, then temper to +10. The buttons below do one step each."
	# v0.9.24: power is the tier (and its half-step); rarity is the affix count
	if GameState.can_forge_plus(it):
		var fb := kit.action("FORGE TO %s+  (MAIN STAT x%.2f, HALFWAY TO THE NEXT TIER)" % [GameState.tier_text(it), ItemDB.half_step(GameState.item_slot(it), GameState.item_tier(it))], GameState.plus_cost(it), _forge_plus.bind(uid))
		fb.name = "ForgePlus"
	if GameState.can_forge_up(it):                  # v0.9.34
		# v0.9.88: BUILD THE NEXT TIER: the part goes into the new one (it was FORGE UP, for 90% of a fresh craft)
		var ub := kit.action("BUILD T%d FROM THIS PART  (IT KEEPS ITS AFFIXES, MUTATION, TEMPER AND MARK)" % (GameState.item_tier(it) + 1), GameState.forge_up_cost(it), _forge_up.bind(uid))
		ub.name = "ForgeUp"
		ub.tooltip_text = _needs_tip(GameState.forge_up_cost(it))
	if int(it["quality"]) < 4:
		var nq: Dictionary = ItemDB.QUALITIES[int(it["quality"]) + 1]
		if GameState.quality_up_block(it) != "":
			kit.note("UPGRADE TO %s." % GameState.quality_up_block(it).to_upper(), UITheme.TEXT_DIM)      # v0.9.70
		else:
			kit.action("UPGRADE TO %s  (+1 AFFIX)" % String(nq["name"]).to_upper(), GameState.upgrade_quality_cost(it), _upgrade_q.bind(uid))
	else:
		kit.note("MALEVOLENT: EVERY AFFIX SLOT FILLED.", UITheme.GOOD)


func _bring_top(uid: int) -> void:
	var r := GameState.bring_to_top(uid)
	var n: int = (r["done"] as Array).size()
	if n == 0:
		GameState.blocked("You can't pay for the next step")
		return
	Sfx.play("craft", -4.0)
	GameState.notify.emit("Raised: %d step%s%s" % [n, "" if n == 1 else "s", (", %d left to pay for" % int(r["left"])) if int(r["left"]) > 0 else ""], UITheme.GOOD)


func _forge_up(uid: int) -> void:
	if GameState.forge_up(uid):
		Sfx.play("craft", -4.0)


func _forge_plus(uid: int) -> void:
	if GameState.forge_plus(uid):
		Sfx.play("craft", -4.0)


func refine_affixes(kit: PanelKit, it: Dictionary) -> void:
	var uid := int(it["uid"])
	var affixes: Array = it.get("affixes", [])
	if not affixes.is_empty():
		kit.sep()
		kit.note("AFFIXES: REROLL ONE AT A TIME. THE FIRST YOU TOUCH COSTS SPRINKLES, THE SECOND ADDS MATERIALS, THE THIRD ADDS SHARDS. EACH TRY COSTS 30% MORE (UP TO 2X).", UITheme.TEXT)
	for i in affixes.size():
		var a: Dictionary = affixes[i]
		var ad: Dictionary = ItemDB.AFFIXES.get(a["id"], {})
		if ad.is_empty():
			continue
		var rung := GameState.affix_rung(it, i)
		var cap := GameState.affix_cap(it, i)
		kit.text("[color=#ffb43b]%s[/color]  %s  [color=#a8977c](TOP %s · RUNG %d %s)[/color]" % [
			String(ad["label"]).to_upper(), GameState.affix_text(a).to_upper(),
			GameState.affix_text({"id": a["id"], "value": cap}).to_upper(), rung + 1, RUNG_NAMES[mini(rung, 2)]])
		if GameState.is_great(it, i):
			kit.note("GREATER ROLL: x%s OF ITS TOP." % String.num(Balance.GREAT_MULT, 2), UITheme.GOOD)
		elif GameState.can_set_greater(it, i):         # v0.9.88: Black Ichor sets one (it only dropped)
			var gb := kit.action("SET A GREATER ROLL HERE  (x%s OF ITS TOP%s)" % [String.num(Balance.GREAT_MULT, 2), "; MOVES THE ONE THIS PART HAS" if String(it.get("great", "")) != "" else ""],
				GameState.greater_cost(), _set_greater.bind(uid, i))
			gb.name = "Greater_%d" % i
			gb.tooltip_text = _needs_tip(GameState.greater_cost())
		kit.action("REROLL", GameState.reroll_affix_cost(it, i), _reroll_affix.bind(uid, i))
		_favor_action(kit, it, "REROLL FOR %s FAVOR", false, _favor_reroll.bind(uid, i))
		if GameState.can_optimize(it, i):
			kit.action("OPTIMIZE +10%", GameState.optimize_cost(it, i), _optimize.bind(uid, i))
		else:
			kit.note("AT THE TOP OF ITS RANGE.", UITheme.GOOD)
	if affixes.is_empty() and int(ItemDB.QUALITIES[it["quality"]]["affixes"][1]) == 0:
		kit.note("JUNK AND PLAIN PARTS CARRY NO AFFIXES. UPGRADE QUALITY TO GET SOME.")


## v0.9.88: the mutation is chosen, and asks for its mutant material (it was a roll).
var mutate_pick := ""               # the mutation the picker shows the price of
func refine_mutate(kit: PanelKit, it: Dictionary) -> void:
	var uid := int(it["uid"])
	if not GameState.can_mutate(it):
		kit.note("MUTATION: A STARTER PART (TIER 0) HAS NO SLOT FOR ONE. ANY PART FROM TIER 1 UP HAS ONE, EXOTICS TOO.")
		return
	var choices: Array = GameState.mutations_for(it)
	if not choices.has(mutate_pick):
		mutate_pick = ""
	kit.note("MUTATION: CHOOSE ONE. EACH ASKS FOR 9 OF A MUTANT'S MATERIAL AND CHEMICALS.", UITheme.TEXT)
	var grid := GridContainer.new()
	grid.name = "MutationPicker"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	kit.add_child(grid)
	for kind in RecipeDB.MUTANT_ORDER:
		for id in choices:
			if String(RecipeDB.MUTATION_MUTANT.get(id, "")) != kind:
				continue
			var mat := RecipeDB.mutant_id(kind)
			var b := kit.list_button(String(ItemDB.BEHAVIORS[id]["label"]).to_upper(), "", RecipeDB.color(mat) if GameState.named_count(mat) >= RecipeDB.MUTATION else UITheme.TEXT_DIM,
				_pick_mutation.bind(id), mutate_pick == id, grid)
			b.name = "Mut_" + id
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.tooltip_text = "%s\n%s (you have %d)" % [String(ItemDB.BEHAVIORS[id].get("desc", ItemDB.BEHAVIORS[id].get("description", ""))), GameState.cost_text(RecipeDB.mutation_cost(id)), GameState.named_count(mat)]
	if mutate_pick != "":
		var bd: Dictionary = ItemDB.BEHAVIORS[mutate_pick]
		kit.text("[color=#c070ff]%s[/color]  %s" % [String(bd["label"]).to_upper(), String(bd.get("desc", bd.get("description", "")))])
		var mb := kit.action("MUTATE: " + String(bd["label"]).to_upper(), GameState.mutate_cost(it, mutate_pick), _mutate.bind(uid))
		mb.name = "MutateButton"
		mb.tooltip_text = _needs_tip(GameState.mutate_cost(it, mutate_pick))
		_favor_action(kit, it, "THE SAME FOR %s FAVOR", true, _favor_mutate.bind(uid))


func _pick_mutation(id: String) -> void:
	mutate_pick = "" if mutate_pick == id else id
	Sfx.play("ui_click", -10.0)
	host.refresh_panel()


## What a cost still lacks of the named materials, and where each drops (a button's tooltip).
func _needs_tip(cost: Dictionary) -> String:
	var short: Dictionary = GameState.named_short(cost)
	if short.is_empty():
		return GameState.cost_text(cost)
	var lines := [GameState.cost_text(cost), "", "STILL NEEDED:"]
	for k in short:
		lines.append("%d %s: %s" % [int(short[k]), RecipeDB.mat_name(k), RecipeDB.source(k)])
	return "\n".join(PackedStringArray(lines))


## v0.9.88: a boss's mark, set into a lane part or a set piece with its trophy.
var mark_theme := ""
func refine_mark(kit: PanelKit, it: Dictionary) -> void:
	if not GameState.can_boss_mark(it):
		return
	var uid := int(it["uid"])
	kit.sep()
	var cur := String(it.get("bmark", ""))
	if cur != "":
		kit.note("MARK: %s (%s)" % [BossDB.boss_name(cur).to_upper(), RecipeDB.mark_text(cur).to_upper()], RecipeDB.color(RecipeDB.trophy_id(cur)))
	else:
		kit.note("A BOSS'S MARK: ONE A PART. THE KIT HITS HARDER AGAINST ITS THEME'S POOL; THE SAME BOSS'S MARK COUNTS ONCE.", UITheme.TEXT)
	var row := HBoxContainer.new()
	row.name = "MarkThemes"
	row.add_theme_constant_override("separation", 4)
	kit.add_child(row)
	for th in WorldDB.THEME_ORDER:
		var tb := kit.list_button(String(WorldDB.THEMES[th]["name"]).to_upper(), "", Color(String(WorldDB.THEMES[th]["color"])), _pick_mark_theme.bind(th), mark_theme == th, row)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if mark_theme == "":
		return
	for d in WorldDB.DEST_ORDER:
		if String(WorldDB.DESTINATIONS[d]["theme"]) != mark_theme or d == cur:
			continue
		var cost: Dictionary = GameState.boss_mark_cost(it, d)
		var b := kit.action("MARK: %s  (%s)" % [BossDB.boss_name(d).to_upper(), RecipeDB.mark_text(d).to_upper()], cost, _set_mark.bind(uid, d))
		b.name = "Mark_" + d
		b.tooltip_text = _needs_tip(cost)


func _pick_mark_theme(th: String) -> void:
	mark_theme = "" if mark_theme == th else th
	Sfx.play("ui_click", -10.0)
	host.refresh_panel()


func _set_mark(uid: int, dest: String) -> void:
	if GameState.set_boss_mark(uid, dest):
		Sfx.play("craft", -2.0)
		GameState.notify.emit("Marked: %s (%s)" % [BossDB.boss_name(dest), RecipeDB.mark_text(dest)], UITheme.GOOD)


## v0.8.2: TEMPER (+1 to +10) on Malevolent T4 parts.
func refine_temper(kit: PanelKit, it: Dictionary) -> void:
	var uid := int(it["uid"])
	var lv := GameState.temper_level(it)
	kit.sep()
	var block := GameState.temper_block(it)
	if block != "" and lv < Balance.TEMPER_MAX:
		kit.note("TEMPER (+1 TO +%d, A SMALL LIFT TO THE PART'S STATS AND ROLLS): %s." % [Balance.TEMPER_MAX, block], UITheme.TEXT_DIM)
		return
	if lv >= Balance.TEMPER_MAX:
		kit.note("TEMPERED +%d: STATS AND ROLLS x%.3f. FULLY TEMPERED." % [lv, GameState.temper_mult(it)], UITheme.GOOD)
		return
	kit.note("TEMPERED +%d: STATS AND ROLLS x%.3f. +%d MAKES IT x%.3f. SPRINKLES AND CHEMICALS CLIMB x%.1f A LEVEL." % [lv, GameState.temper_mult(it), lv + 1, GameState.temper_next_mult(it), Balance.TEMPER_CASH_STEP], UITheme.TEXT)
	var b := kit.action("TEMPER TO +%d" % (lv + 1), GameState.temper_cost(it), _temper.bind(uid))
	b.name = "TemperButton"


func _temper(uid: int) -> void:
	if GameState.temper(uid):
		Sfx.play("craft", -2.0)
		GameState.notify.emit("Tempered: " + GameState.item_name(GameState.find_item(uid)), UITheme.GOOD)


func refine_reforge(kit: PanelKit, it: Dictionary) -> void:
	var uid := int(it["uid"])
	var slot := GameState.item_slot(it)
	var here := GameState.item_lane(it)
	if not ItemDB.part_def(it["base"]).has("keystone") and GameState.item_tier(it) >= 1:
		var others := ItemDB.lanes_for_slot(slot).filter(func(l): return l != here)
		if not others.is_empty():
			kit.sep()
			kit.note("RE-FORGE: SAME TIER, QUALITY, AFFIXES AND BEHAVIOR, ANOTHER LANE.", UITheme.TEXT)
			for lane in others:
				var nm := String(ItemDB.ARCHETYPES[lane]["name"]).to_upper()
				if GameState.lane_blueprints.has(lane):
					kit.action("RE-FORGE TO " + nm, GameState.reforge_cost(it), _reforge.bind(uid, lane), GameState.can_reforge(it, lane))
				else:
					kit.note(nm + ": NEEDS ITS LANE BLUEPRINT.")


func _by_slot(a: Dictionary, b: Dictionary) -> bool:
	var sa := ItemDB.SLOTS.find(GameState.item_slot(a))
	var sb := ItemDB.SLOTS.find(GameState.item_slot(b))
	if sa != sb:
		return (99 if sa < 0 else sa) < (99 if sb < 0 else sb)
	return GameState.item_tier(a) > GameState.item_tier(b)


func _pick_item(uid: int) -> void:
	refine_uid = uid
	Sfx.play("ui_click", -10.0)
	host.refresh_panel()


## v0.9.14: the same re-roll for the parked faction's favor (flat, no escalation). Without a faction's
## turf under the truck there's nobody to pay.
func _favor_action(kit: PanelKit, it: Dictionary, label: String, behavior: bool, cb: Callable) -> void:
	var f := GameState.favor_reroll_faction()
	var cost := GameState.favor_reroll_cost(it, behavior)
	var who := String(WorldDB.FACTIONS[f]["name"]).to_upper() if f != "" else "A FACTION'S"
	var b := kit.action(label % who, cost, cb, GameState.can_favor_reroll(it, behavior))
	b.name = "FavorMutate" if behavior else "FavorReroll"
	b.tooltip_text = ("%s has %d favor with you. Park the truck on another turf to spend that faction's." % [WorldDB.FACTIONS[f]["name"], int(GameState.favor.get(f, 0.0))]) if f != "" \
		else "Park the truck on a faction's turf to spend its favor here."


func _favor_reroll(uid: int, i: int) -> void:
	if GameState.favor_reroll_affix(uid, i):
		Sfx.play("craft", -6.0)


func _favor_mutate(uid: int) -> void:
	if mutate_pick != "" and GameState.favor_mutate(uid, mutate_pick):
		Sfx.play("craft", -2.0)
		var it := GameState.find_item(uid)
		GameState.notify.emit("Behavior: " + String(ItemDB.BEHAVIORS[it["behavior"]]["label"]), UITheme.MUTAGEN)


func _set_greater(uid: int, i: int) -> void:
	if GameState.set_greater(uid, i):
		Sfx.play("craft", -2.0)
		GameState.notify.emit("Greater roll set: " + GameState.item_name(GameState.find_item(uid)), UITheme.GOOD)


func _reroll_affix(uid: int, i: int) -> void:
	if GameState.reroll_affix(uid, i):
		Sfx.play("craft", -6.0)


func _optimize(uid: int, i: int) -> void:
	if GameState.optimize(uid, i):
		Sfx.play("craft", -6.0)


func _mutate(uid: int) -> void:
	if mutate_pick != "" and GameState.mutate(uid, mutate_pick):
		Sfx.play("craft", -2.0)
		var it := GameState.find_item(uid)
		GameState.notify.emit("Behavior: " + String(ItemDB.BEHAVIORS[it["behavior"]]["label"]), UITheme.MUTAGEN)


func _reforge(uid: int, lane: String) -> void:
	if GameState.reforge(uid, lane):
		Sfx.play("craft", -2.0)
		GameState.notify.emit("Re-forged: " + GameState.item_name(GameState.find_item(uid)), UITheme.ACCENT)


func _upgrade_q(uid: int) -> void:
	if GameState.upgrade_quality(uid):
		Sfx.play("craft", -2.0)
		var it := GameState.find_item(uid)
		GameState.notify.emit("Upgraded: " + GameState.item_name(it), GameState.item_color(it))


# ----------------------------------------------------------------------- bench
func _bench(kit: PanelKit) -> void:
	bench_upgrades(kit)
	kit.sep()
	bench_blueprints(kit)


## v0.7.7: the bench page in two halves (upgrades and odds; the lane blueprints you know).
func bench_upgrades(kit: PanelKit) -> void:
	kit.header("Workbench upgrades", UITheme.ACCENT, "icon_bench", "better benches roll better parts")
	kit.upgrade_row("workbench")
	kit.sep()
	kit.note("QUALITY ODDS AT THIS LEVEL:", UITheme.ACCENT)
	var lvl := float(GameState.upgrades["workbench"])
	var weights: Array = GameState.craft_weights(lvl)
	var total := 0.0
	for w0 in weights:
		total += float(w0)
	var top := GameState.craft_max_quality()          # v0.9.69: a roll above the best you can craft comes out as that
	for q in range(top + 1, weights.size()):
		weights[top] = float(weights[top]) + float(weights[q])
		weights[q] = 0.0
	for q in weights.size():
		if float(weights[q]) > 0.0:
			kit.stat(ItemDB.QUALITIES[q]["name"], "%.1f%%" % (100.0 * float(weights[q]) / total), ItemDB.quality_color(q))
	if top < weights.size() - 1:
		kit.note("%s PARTS CAN BE CRAFTED ONCE YOUR BEST THREAT IS PAST %d." % [String(ItemDB.QUALITIES[top + 1]["name"]).to_upper(), EndgameDB.INFESTED_FROM], UITheme.TEXT_DIM)


func bench_blueprints(kit: PanelKit) -> void:
	kit.header("Lanes", UITheme.TEXT, "icon_crate", "every lane can be built" if GameState.lane_blueprints.size() >= ItemDB.ARCHETYPES.size() else "%d of %d" % [GameState.lane_blueprints.size(), ItemDB.ARCHETYPES.size()])
	var rows := []
	for slot in CRAFT_SLOTS:
		var names := []
		for lane in ItemDB.lanes_for_slot(slot):
			var known := GameState.lane_blueprints.has(lane)
			names.append(("[color=#8fe06a]%s[/color]" if known else "[color=#6b5f4e]%s[/color]") % String(ItemDB.ARCHETYPES[lane]["name"]).to_upper())
		rows.append("[color=#a8977c]%s:[/color] %s" % [String(ItemDB.SLOT_NAMES[slot]).to_upper(), "  ".join(PackedStringArray(names))])
	kit.text("\n".join(PackedStringArray(rows)))
