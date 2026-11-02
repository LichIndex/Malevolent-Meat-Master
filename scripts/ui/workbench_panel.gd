class_name WorkbenchPanel
extends RefCounted
## Workbench detail panel inside the Production tab: craft parts, buy set
## blueprints with Energy Sprinkles, and refine (reroll / upgrade) items.

const SUBS := ["CRAFT", "SETS", "REFINE", "BENCH"]
const CRAFT_SLOTS := ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud", "tankmod"]

var sub := "CRAFT"
var craft_slot := "line"
var refine_uid := 0
var host: ProductionTab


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


# ----------------------------------------------------------------------- craft
func _craft(kit: PanelKit) -> void:
	kit.header("Workbench", UITheme.ACCENT, "icon_bench", "lv %d · every craft rolls quality + affixes" % int(GameState.upgrades["workbench"]))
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
	for base in ItemDB.parts_for_slot(craft_slot):
		var p: Dictionary = ItemDB.PARTS[base]
		var sample := {"base": base, "quality": 1, "affixes": [], "behavior": ""}
		kit.sep()
		kit.note(String(p["name"]).to_upper(), UITheme.TEXT)
		kit.note(GameState.item_primary_text(sample).to_upper(), UITheme.ACCENT)
		kit.note(String(p.get("desc", "")).to_upper())
		kit.action("CRAFT", GameState.craft_cost(base), _do_craft.bind(base), true, ItemDB.SLOT_ICONS[craft_slot])


func _pick_slot(slot: String) -> void:
	craft_slot = slot
	Sfx.play("ui_click", -10.0)
	host.refresh_panel()


func _do_craft(base: String) -> void:
	var it := GameState.craft(base)
	if it.is_empty():
		return
	Sfx.play("craft", -4.0)
	refine_uid = int(it["uid"])
	GameState.notify.emit("Crafted: " + GameState.item_name(it), ItemDB.quality_color(it["quality"]))


# ----------------------------------------------------------------------- sets
func _owns_piece_of(sid: String) -> bool:
	for it in GameState.stash:
		if GameState.item_set(it) == sid:
			return true
	return false


func _sets(kit: PanelKit) -> void:
	kit.header("Set blueprints", Color("9cff4f"), "icon_sprinkles",
		"%d energy sprinkles · break down set pieces for more" % GameState.sprinkles)
	kit.note("A BLUEPRINT COSTS %d SPRINKLES AND LETS YOU CRAFT THAT PIECE FOREVER, SO EVERY SET CAN BE FINISHED." % Balance.SET_BLUEPRINT_COST, UITheme.TEXT)
	for sid in SetDB.SETS:
		var sd: Dictionary = SetDB.SETS[sid]
		var col := SetDB.set_color(sid)
		kit.sep()
		var where := ""
		if sd.get("dest", "") != "":
			where = "drops at " + String(WorldDB.DESTINATIONS[sd["dest"]]["name"])
		else:
			where = "rare drop anywhere"
		kit.header(sd["name"], col, "icon_crate", ("%s · " % FuelDB.FUELS[sd["fuel"]]["name"] if sd["fuel"] != "" else "all fuels · ") + where)
		var lines := []
		for tier in [2, 3, 4]:
			lines.append("[color=#a8977c]%d:[/color] %s" % [tier, sd["bonus"][tier]["text"]])
		kit.text("\n".join(PackedStringArray(lines)))
		var rare_locked: bool = sd.get("rare", false) and not _owns_piece_of(sid)
		for piece in sd["pieces"]:
			var pd: Dictionary = SetDB.PIECES[piece]
			var label := String(pd["name"]).to_upper()
			if GameState.set_blueprints.has(piece):
				kit.action("CRAFT " + label, GameState.craft_cost(piece), _craft_set.bind(piece), true, ItemDB.SLOT_ICONS[pd["slot"]])
			elif rare_locked:
				kit.note(label + " (%s): FIND ONE PIECE%s FIRST." % [String(ItemDB.SLOT_NAMES[pd["slot"]]).to_upper(), _reward_source(sid)])
			else:
				var bb := kit.action("BLUEPRINT " + label, {"sprinkles": Balance.SET_BLUEPRINT_COST}, _buy_bp.bind(piece), true, ItemDB.SLOT_ICONS[pd["slot"]])
				bb.tooltip_text = "%s for the %s slot" % [pd["name"], ItemDB.SLOT_NAMES[pd["slot"]]]


## " OR EARN <FACTION> REP <N>" when a faction reward unlocks this set's blueprints.
func _reward_source(sid: String) -> String:
	for fac in WorldDB.FACTIONS:
		var rewards: Dictionary = WorldDB.FACTIONS[fac]["rewards"]
		for lvl in rewards:
			if rewards[lvl].get("set_blueprint", "") == sid:
				return " OR EARN %s REP %d" % [String(WorldDB.FACTIONS[fac]["name"]).to_upper(), int(lvl)]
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
	kit.header("Refine", UITheme.ACCENT, "icon_bench", "reroll affixes or raise quality")
	if not it.is_empty():
		var sid := GameState.item_set(it)
		var col := SetDB.set_color(sid) if sid != "" else ItemDB.quality_color(it["quality"])
		kit.note(GameState.item_name(it).to_upper() + ("  (EQUIPPED)" if GameState.is_equipped(it["uid"]) else ""), col)
		var lines := [GameState.item_primary_text(it)]
		for a in it.get("affixes", []):
			lines.append("[color=#ffb43b]%s:[/color] %s" % [String(ItemDB.AFFIXES[a["id"]]["label"]).to_upper(), GameState.affix_text(a)])
		if it.get("behavior", "") != "":
			lines.append("[color=#c070ff]* %s[/color]" % String(ItemDB.BEHAVIORS[it["behavior"]]["label"]).to_upper())
		kit.text("\n".join(PackedStringArray(lines)))
		var maxed := int(it["quality"]) >= 4
		kit.action("REROLL AFFIXES", GameState.reroll_cost(it), _reroll.bind(it["uid"]), int(ItemDB.QUALITIES[it["quality"]]["affixes"][1]) > 0)
		if not maxed:
			var nq: Dictionary = ItemDB.QUALITIES[int(it["quality"]) + 1]
			kit.action("UPGRADE TO " + String(nq["name"]).to_upper(), GameState.upgrade_quality_cost(it), _upgrade_q.bind(it["uid"]))
		else:
			kit.note("ALREADY THE BEST QUALITY.", UITheme.GOOD)
	kit.sep()
	kit.note("PICK AN ITEM:", UITheme.ACCENT)
	var items := GameState.stash.duplicate()
	items.sort_custom(_by_slot)
	for x in items:
		var sid2 := GameState.item_set(x)
		var c2 := SetDB.set_color(sid2) if sid2 != "" else ItemDB.quality_color(x["quality"])
		var t := ("• " if GameState.is_equipped(x["uid"]) else "") + GameState.item_name(x)
		kit.list_button(t, ItemDB.SLOT_ICONS.get(GameState.item_slot(x), "icon_line"), c2, _pick_item.bind(x["uid"]), int(x["uid"]) == refine_uid)


func _by_slot(a: Dictionary, b: Dictionary) -> bool:
	var sa := ItemDB.SLOTS.find(GameState.item_slot(a))
	var sb := ItemDB.SLOTS.find(GameState.item_slot(b))
	return (99 if sa < 0 else sa) < (99 if sb < 0 else sb)


func _pick_item(uid: int) -> void:
	refine_uid = uid
	Sfx.play("ui_click", -10.0)
	host.refresh_panel()


func _reroll(uid: int) -> void:
	if GameState.reroll(uid):
		Sfx.play("craft", -6.0)


func _upgrade_q(uid: int) -> void:
	if GameState.upgrade_quality(uid):
		Sfx.play("craft", -2.0)
		var it := GameState.find_item(uid)
		GameState.notify.emit("Upgraded: " + GameState.item_name(it), ItemDB.quality_color(it["quality"]))


# ----------------------------------------------------------------------- bench
func _bench(kit: PanelKit) -> void:
	kit.header("Workbench upgrades", UITheme.ACCENT, "icon_bench", "better benches roll better parts")
	kit.upgrade_row("workbench")
	kit.sep()
	kit.note("QUALITY ODDS AT THIS LEVEL:", UITheme.ACCENT)
	var lvl := float(GameState.upgrades["workbench"])
	var weights := []
	var total := 0.0
	for qd in ItemDB.QUALITIES:
		var w := maxf(0.0, float(qd["weight"]) + float(qd["shift"]) * lvl)
		weights.append(w)
		total += w
	for q in weights.size():
		if float(weights[q]) > 0.0:
			kit.stat(ItemDB.QUALITIES[q]["name"], "%.1f%%" % (100.0 * float(weights[q]) / total), ItemDB.quality_color(q))
