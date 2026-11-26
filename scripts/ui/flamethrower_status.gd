class_name FlamethrowerStatus
extends Control
## Full-screen status sheet for the assembled flamethrower. Opened from the Smokehouse (FLAMETHROWER button, Tab
## or C) and from the pause menu during a run: the same sheet in both.
##
## v0.9.99 (the status sheet survey): a rail and cards. The kit stays on the left: the rig, five headline numbers
## and the seven parts, one affix a line with a bar for its roll. Everything else is a card (the set, the exotic,
## the keystone, lanes, behaviors, affix totals, flow and heat, each tank, the Emporium's lines, armor), and the
## cards fill the rest in as many columns as fit: two at 1280 wide, three at 1920, four at 2560. A bigger window
## shows more columns, not bigger text. Names and numbers are in capitals; sentences are in ordinary case.
##
## The scene (scenes/ui/flamethrower_status.tscn) gives the frame, the header and the rig's picture frame; the
## body is built here.

signal closed

const DIM := "#a8977c"
const PURPLE := "#c070ff"
const GREEN := "#8fe06a"
const RED := "#ff6a4a"
const GOLD := "#ffd27a"
const RAIL_W := 400.0            # the kit's rail
const CARD_MIN := 380.0          # a column of cards is at least this wide
const NOTE := 16                 # the size of a sentence under a name

@onready var summary: Label = %Summary
@onready var close_button: Button = %CloseButton
@onready var rig_holder: Node2D = %RigHolder

var lo := {}
var _rig: GunRig
var part_list: VBoxContainer
var heads: GridContainer
var cards_scroll: ScrollContainer
var cols_box: HBoxContainer
var cards: Array = []            # [{"node": PanelContainer, "w": int}] in reading order
var ncols := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("covers_fps")        # v0.6.2: the FPS readout sat on top of the effects column
	theme = UITheme.get_theme()      # the scene's ui_theme.tres is an editor preview
	_build_body()
	if get_parent() == get_tree().root:
		open()                       # run on its own (F6 in the editor)
	close_button.pressed.connect(close)
	UITheme.wire_buttons(self)


## The rail and the cards' area, in place of the scene's three columns.
func _build_body() -> void:
	var columns := $Frame/Layout/Columns as HBoxContainer
	var rig_frame := %RigFrame as Control
	rig_frame.get_parent().remove_child(rig_frame)
	for c in columns.get_children():
		columns.remove_child(c)
		c.queue_free()
	columns.add_theme_constant_override("separation", 14)
	var rail := VBoxContainer.new()
	rail.name = "Rail"
	rail.custom_minimum_size.x = RAIL_W
	rail.add_theme_constant_override("separation", 8)
	columns.add_child(rail)
	rail.add_child(UITheme.label("THE KIT", UITheme.SIZE_SMALL, UITheme.ACCENT))
	rig_frame.custom_minimum_size = Vector2(RAIL_W, 190)
	rail.add_child(rig_frame)
	heads = GridContainer.new()
	heads.name = "Heads"
	heads.columns = 3
	heads.add_theme_constant_override("h_separation", 6)
	heads.add_theme_constant_override("v_separation", 6)
	rail.add_child(heads)
	var ps := ScrollContainer.new()
	ps.name = "PartsScroll"
	ps.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ps.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rail.add_child(ps)
	part_list = VBoxContainer.new()
	part_list.name = "PartList"
	part_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	part_list.add_theme_constant_override("separation", 10)
	ps.add_child(part_list)
	cards_scroll = ScrollContainer.new()
	cards_scroll.name = "CardsScroll"
	cards_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(cards_scroll)
	cols_box = HBoxContainer.new()
	cols_box.name = "Cards"
	cols_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols_box.add_theme_constant_override("separation", 10)
	cards_scroll.add_child(cols_box)
	cards_scroll.resized.connect(_on_resized)


## Shows the sheet. Pass a run's loadout to show exactly what that run uses;
## by default it is worked out from the current save.
func open(loadout: Dictionary = {}) -> void:
	lo = loadout if not loadout.is_empty() else GameState.compute_loadout()
	_fill()
	visible = true
	get_viewport().gui_release_focus()        # v0.6.10: a focused button would eat the next Tab
	Sfx.play("ui_click", -6.0, 0.05)


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## v0.6.10: _input, not _unhandled_input: Tab is also Godot's "next control" key, and when any
## control had focus the GUI used it up before the sheet saw it, so Tab opened the sheet but
## didn't close it. Nothing on the sheet takes typing, so catching it first is safe.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("status"):
		close()
		get_viewport().set_input_as_handled()


# ------------------------------------------------------------------ filling
func _fill() -> void:
	_fill_rig()
	_fill_heads()
	_fill_parts()
	for c in cards:
		if is_instance_valid(c["node"]):
			(c["node"] as Node).free()
	cards = []
	_card_sets()
	_card_exotic()
	_card_keystone()
	_card_lanes()
	_card_behaviors()
	_card_core()
	_card_tanks()
	_card_affixes()
	_card_berries()
	_card_armor()
	ncols = 0
	_lay_cards()
	var tanks: Array = lo["tanks"]
	var effects: int = lo["behavior_ids"].size() + lo["set_lines"].size() + lo.get("lanes", []).size()
	summary.text = "%d TANK%s  ·  %d EFFECT%s ON" % [tanks.size(), "" if tanks.size() == 1 else "S", effects, "" if effects == 1 else "S"]


func _on_resized() -> void:
	if is_visible_in_tree() and columns_for(cards_scroll.size.x) != ncols:
		_lay_cards()


## How many columns of cards fit a width: two at 1280, three at 1920, four at 2560.
static func columns_for(w: float) -> int:
	return clampi(int((w + 10.0) / (CARD_MIN + 10.0)), 1, 4)


## The cards into columns, each into the shortest so far (by its lines), in reading order.
func _lay_cards() -> void:
	var w := cards_scroll.size.x
	if w < 50.0:
		w = get_viewport_rect().size.x - RAIL_W - 70.0
	ncols = columns_for(w)
	for c in cards:
		var n := c["node"] as Node
		if n.get_parent() != null:
			n.get_parent().remove_child(n)
	for c in cols_box.get_children():
		cols_box.remove_child(c)
		c.queue_free()
	var boxes: Array = []
	var load: Array = []
	for i in ncols:
		var v := VBoxContainer.new()
		v.name = "Col%d" % i
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 10)
		cols_box.add_child(v)
		boxes.append(v)
		load.append(0)
	for c in cards:
		var best := 0
		for i in ncols:
			if int(load[i]) < int(load[best]):
				best = i
		(boxes[best] as VBoxContainer).add_child(c["node"])
		load[best] = int(load[best]) + int(c["w"]) + 2


func _fill_rig() -> void:
	if _rig:
		_rig.queue_free()
	_rig = GunRig.new()
	_rig.preview = true
	rig_holder.add_child(_rig)
	var parts := {}
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		if not it.is_empty():
			parts[slot] = {"base": it["base"]}
	var fuels := []
	for prof in lo["tanks"]:
		fuels.append(prof["fuel"])
	_rig.build(parts, fuels)
	_rig.set_aim(deg_to_rad(-12))


## The five numbers at the head of the rail.
func _fill_heads() -> void:
	_clear(heads)
	var p0: Dictionary = lo["tanks"][0]
	var heat_rate := float(lo["flow"]) * float(p0["heat"])
	var hiss := "-"
	if heat_rate > 0.0:
		hiss = "%.0f S" % minf(float(lo["heat_cap"]) * Balance.HEAT_WARN / heat_rate, Balance.HOLD_MAX_SECONDS * Balance.HEAT_WARN)
	var dest := String(GameState.destination)
	var place := String(WorldDB.DESTINATIONS[dest]["name"]) if WorldDB.DESTINATIONS.has(dest) else "the place you are going"
	_head("PeakDps", UITheme.grouped(int(lo["peak_dps"])), "PEAK DPS", "Tank 1, on one target, before armor and shields.")
	_head("Holds", String.num(GameState.holds_for(lo, dest), 1).trim_suffix(".0"), "HOLDS THREAT", "The score: about where this kit is losing at %s. The 8-Ball flies by it." % place)
	_head("Range", str(int(lo["range"])), "RANGE", "A cone of %d degrees." % int(lo["cone"]))
	_head("Hiss", hiss, "TO THE HISS", "Seconds of fire on tank 1 before 80% heat, where flow drops by 30%.")
	_head("TankLasts", "%.0f S" % (float(p0["capacity"]) / maxf(0.1, float(lo["flow"]))), "A TANK", "Seconds of fire a full tank 1 lasts.")


func _head(nm: String, value: String, what: String, tip: String) -> void:
	var pc := PanelContainer.new()
	pc.name = "Head" + nm
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override("panel", _box(Color("1b222b"), Color("3a4250")))
	pc.tooltip_text = tip
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(v)
	var a := UITheme.label(value, UITheme.SIZE_BIG, UITheme.HOT)
	a.name = "Value"
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(a)
	var b := UITheme.label(what, NOTE, UITheme.TEXT_DIM)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	heads.add_child(pc)


## The seven parts: the name, what the part gives, an affix a line with a bar for its roll, its lane, its behavior.
func _fill_parts() -> void:
	_clear(part_list)
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		var row := HBoxContainer.new()
		row.name = "Part_" + String(slot)
		row.add_theme_constant_override("separation", 8)
		part_list.add_child(row)
		var icon := UITheme.icon_rect(ItemDB.SLOT_ICONS[slot], 30)
		icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(icon)
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 1)
		row.add_child(v)
		if it.is_empty():
			v.add_child(_line("%s: EMPTY" % String(ItemDB.SLOT_NAMES[slot]).to_upper(), UITheme.SIZE_SMALL, Color(DIM)))
			continue
		v.add_child(_line(GameState.item_name(it).to_upper(), UITheme.SIZE_SMALL, GameState.item_color(it)))      # v0.6.8: tier colour (sets teal)
		v.add_child(_line(GameState.item_primary_text(it).to_upper(), NOTE, Color(DIM)))
		for a in it.get("affixes", []):
			v.add_child(_affix_row(a, int(it.get("quality", 1))))
		var arch := GameState.item_archetype(it)
		if not arch.is_empty():
			var key := ItemDB.part_def(it["base"]).has("keystone")
			v.add_child(_line("%s %s · %s" % ["KEYSTONE" if key else "LANE", String(arch.get("name", "")).to_upper(), GameState.tier_text(it)], NOTE, Color("#ff5a2a" if key else GOLD)))
		var bid: String = it.get("behavior", "")
		if bid != "" and ItemDB.BEHAVIORS.has(bid):
			v.add_child(_line("* " + String(ItemDB.BEHAVIORS[bid]["label"]).to_upper(), NOTE, Color(PURPLE)))


## One affix: its name and amount, and a bar for how good the roll is (green from 75%, what a build asks for).
func _affix_row(a: Dictionary, quality: int) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var l := _line("%s %s" % [String(ItemDB.AFFIXES[a["id"]]["label"]).to_upper(), GameState.affix_text(a).to_upper()], NOTE, UITheme.TEXT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var pct := clampf(PartTests.roll_pct(a, quality), 0.0, 100.0)
	var bar := PixelBar.new()
	bar.name = "Roll"
	bar.custom_minimum_size = Vector2(54, 8)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.max_value = 100.0
	bar.value = pct
	bar.fill_color = Color(GREEN) if pct >= 75.0 else Color("c9a24a")
	bar.tooltip_text = "This roll is %d%% of the best this quality rolls. A build asks for 75%% and better; Refine raises one." % int(round(pct))
	h.add_child(bar)
	return h


# ------------------------------------------------------------------ the cards
## A card: a name in capitals, then its lines. `rows` are [text, colour, size] or Controls.
func _card(nm: String, title: String, color: Color, rows: Array) -> void:
	var pc := PanelContainer.new()
	pc.name = "Card" + nm
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override("panel", _box(Color("171c23"), Color("3a4250")))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	pc.add_child(v)
	v.add_child(_line(title, UITheme.SIZE_SMALL, color))
	var weight := 2
	for r in rows:
		if r is Control:
			v.add_child(r)
			weight += 1
		else:
			var txt := String(r[0])
			v.add_child(_line(txt, int(r[2]) if (r as Array).size() > 2 else NOTE, r[1] if (r as Array).size() > 1 else UITheme.TEXT))
			weight += 1 + txt.length() / 44
	cards.append({"node": pc, "w": weight})


func _card_sets() -> void:
	var counts: Dictionary = lo["set_counts"]
	if counts.is_empty():
		_card("Set", "NO SET", Color(DIM), [["No set pieces worn. A set's blueprints are bought with its home's favor.", Color(DIM)]])
	for sid in counts:
		if not SetDB.SETS.has(sid):
			continue
		var sd: Dictionary = SetDB.SETS[sid]
		var n: int = counts[sid]
		var rows: Array = []
		for tier in [2, 3, 4]:
			var on: bool = n >= tier
			rows.append(["%s  %d  %s" % ["ON" if on else "  ", tier, _sentence(String(sd["bonus"][tier]["text"]))], Color(GREEN) if on else Color(DIM)])
		if SetDB.flare_text(sid) != "":
			var fl := float(lo.get("flare", 0.0)) if Balance.FLARE_SETS.has(sid) else float(lo.get("t5fx", {}).get(Balance.T5FX.get(sid, ""), 0.0))
			var ft := SetDB.flare_text(sid)
			rows.append(["%s  5  %s %s%%: %s" % ["ON" if fl > 0.0 else "  ", ft.get_slice(":", 0).to_upper(), String.num(fl * 100.0, 1).trim_suffix(".0"), _sentence(ft.get_slice(": ", 1))], Color(GREEN) if fl > 0.0 else Color(DIM)])
		_card("Set_" + String(sid), "%s  %d/5" % [String(sd["name"]).to_upper(), n], SetDB.set_color(sid), rows)


func _worn() -> Array:
	var out := []
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		if not it.is_empty():
			out.append(it)
	return out


func _card_exotic() -> void:
	for it in _worn():
		if GameState.is_exotic(it):
			var ex := ExoticDB.get_exotic(GameState.item_exotic(it))
			_card("Exotic", "EXOTIC · %s" % GameState.item_short_name(it).to_upper(), Color("#" + String(ItemDB.EXOTIC_COLOR).trim_prefix("#")), [
				[String(FuelDB.FUELS[ex["fuel"]]["name"]).to_upper(), Color(DIM)],
				[_sentence(String(ex["bonus"]["text"])), UITheme.TEXT]])


func _card_keystone() -> void:
	for it in _worn():
		var arch := GameState.item_archetype(it)
		if arch.is_empty() or not ItemDB.part_def(it["base"]).has("keystone"):
			continue
		var rows: Array = [[_sentence(String(arch.get("rule", ""))), Color("#ffb43b")]]
		if String(arch.get("cost_text", "")) != "":
			rows.append(["Cost: " + _sentence(String(arch["cost_text"])), Color(RED)])
		_lane_numbers(arch, it, rows)
		_card("Keystone", "KEYSTONE · %s · %s" % [String(arch.get("name", "")).to_upper(), GameState.tier_text(it)], Color("#ff5a2a"), rows)


## The lanes the parts are on: what each gives, what it costs, its numbers on this part.
func _card_lanes() -> void:
	var rows: Array = []
	for it in _worn():
		var arch := GameState.item_archetype(it)
		if arch.is_empty() or ItemDB.part_def(it["base"]).has("keystone"):
			continue
		rows.append(["%s · %s · %s" % [String(arch.get("name", "")).to_upper(), GameState.tier_text(it), String(ItemDB.SLOT_NAMES[ItemDB.part_def(it["base"])["slot"]]).to_upper()], Color(GOLD), UITheme.SIZE_SMALL])
		if String(arch.get("benefit", "")) != "":
			rows.append(["+ " + _sentence(String(arch["benefit"])), Color("#6fd06a")])
		if String(arch.get("drawback", "")) != "":
			rows.append(["- " + _sentence(String(arch["drawback"])), Color(RED)])
		_lane_numbers(arch, it, rows)
	if not rows.is_empty():
		_card("Lanes", "LANES", UITheme.ACCENT, rows)


func _lane_numbers(arch: Dictionary, it: Dictionary, rows: Array) -> void:
	var nums: Array = []
	for l in arch.get("lines", []):
		var sd: Dictionary = ItemDB.STATS.get(l["stat"], {})
		if sd.is_empty():
			continue
		var amt := GameState.lane_amount(l, it)
		nums.append(String(sd["fmt"] % (int(round(amt * 100.0)) if sd["pct"] else (int(amt) if l["stat"] == "mounts_flat" else amt))).replace("+-", "-").to_upper())
	if not nums.is_empty():
		rows.append(["ON THIS ONE: " + ", ".join(PackedStringArray(nums)), Color(DIM)])


func _card_behaviors() -> void:
	var rows: Array = []
	var shown := {}
	for b in lo["behavior_ids"]:
		if shown.has(b) or not ItemDB.BEHAVIORS.has(b):
			continue
		shown[b] = true
		var bd: Dictionary = ItemDB.BEHAVIORS[b]
		var n: int = lo["behavior_ids"].count(b)
		rows.append(["* %s%s" % [String(bd["label"]).to_upper(), "" if n == 1 else " (×%d, THE STRONGEST COUNTS)" % n], Color(PURPLE), UITheme.SIZE_SMALL])
		rows.append([_sentence(String(bd["desc"])), UITheme.TEXT])
	if shown.is_empty():
		rows.append(["None. Parts of Tuned quality and better can carry one.", Color(DIM)])
	_card("Behaviors", "BEHAVIORS", Color(PURPLE), rows)


func _card_core() -> void:
	var rows: Array = []
	var flow_note := "Line %.0f" % float(lo["base_flow"])
	if float(lo["pressure"]) > 0.0:
		flow_note += ", pump +%d%%" % int(round(float(lo["pressure"]) * 100))
	if float(lo["tank_malus"]) > 0.0:
		flow_note += ", tanks -%d%%" % int(round(float(lo["tank_malus"]) * 100))
	rows.append(_pair("FLOW", "%.1f UNITS/S" % float(lo["flow"]), UITheme.TEXT, flow_note + "."))
	rows.append(_pair("CONE / RANGE", "%d° / %d" % [int(lo["cone"]), int(lo["range"])]))
	if float(lo.get("near_pct", 0.0)) > 0.0:
		rows.append(_pair("CLOSE RANGE", "+%d%% DAMAGE" % int(round(float(lo["near_pct"]) * 100)), UITheme.TEXT, "Stacks landing within %d of the muzzle." % int(lo["near_range"])))
	var p0: Dictionary = lo["tanks"][0]
	rows.append(_pair("HEAT CAP / COOLING", "%d / %d PER S" % [int(lo["heat_cap"]), int(lo["cool"])], UITheme.HOT))
	var heat_rate := float(lo["flow"]) * float(p0["heat"])
	if heat_rate > 0.0:
		rows.append(_pair("HISSES AFTER", "%.1f S OF FIRE" % minf(float(lo["heat_cap"]) * Balance.HEAT_WARN / heat_rate, Balance.HOLD_MAX_SECONDS * Balance.HEAT_WARN), UITheme.HOT,
			"Tank 1. Flow drops 30% at 80% heat."))
	rows.append(_pair("HOLDS FIRE", GameState.hold_text(lo), UITheme.HOT,
		"From cold, then a %s s lockout at 100%% heat." % str(snappedf(Balance.LOCKOUT_SECONDS * maxf(1.0, float(lo["behaviors"].get("lock_mult", 1.0))), 0.1))))
	var capped: Array = lo.get("capped", [])
	if not capped.is_empty():
		var names := []
		for c in capped:
			names.append(String(ItemDB.STATS.get(c, {}).get("label", c)).to_upper())
		rows.append(_pair("CAPPED", ", ".join(PackedStringArray(names)), UITheme.HOT, "At the hard cap: more of it from any source does nothing."))
	var lastc := RunHUD.cond_text(GameState.last_run.get("cond", {}))      # v0.9.34: the last run's conditions
	if lastc != "":
		rows.append(["LAST RUN, YOUR FUEL: %s" % lastc, Color(DIM)])
	_card("Core", "FLOW & HEAT", UITheme.ACCENT, rows)


func _card_tanks() -> void:
	var tanks: Array = lo["tanks"]
	for i in tanks.size():
		var p: Dictionary = tanks[i]
		var dps := float(lo["flow"]) * float(p["burn"]) * float(p["dmg"]) / Balance.TICK_INTERVAL
		var fire_s := float(p["capacity"]) / maxf(0.1, float(lo["flow"]))
		var rows: Array = []
		rows.append(_pair("DPS", UITheme.grouped(int(dps)), UITheme.HOT))
		rows.append(_pair("DAMAGE / BURN", "%.2f A TICK  ·  %.1f S" % [float(p["dmg"]), float(p["burn"])]))
		rows.append(_pair("CAPACITY / REGEN", "%d  ·  %.1f/S" % [int(p["capacity"]), float(p["regen"])]))
		rows.append(_pair("EMPTY AFTER", "%.0f S OF FIRE" % fire_s))
		rows.append(_pair("HEAT", "%.2f A UNIT" % float(p["heat"])))
		rows.append(["HEALTH ×%.1f   SHIELD ×%.1f   ARMOR ×%.1f" % [float(p["mult_health"]), float(p["mult_shield"]), float(p["mult_armor"])], Color(DIM)])
		_card("Tank%d" % (i + 1), "TANK %d  ·  %s%s" % [i + 1, String(p["name"]).to_upper(), "  (TRANSFORMED)" if p.get("transformed", false) else ""], p["color"], rows)   # v0.7.8: exotics transform fuels


func _card_affixes() -> void:
	var totals := {}
	var rolls := {}
	for it in _worn():
		for a in it.get("affixes", []):
			totals[a["id"]] = float(totals.get(a["id"], 0.0)) + float(a["value"]) * Balance.AFFIX_SCALE
			rolls[a["id"]] = int(rolls.get(a["id"], 0)) + 1
	var rows: Array = []
	if totals.is_empty():
		rows.append(["None rolled on the parts worn.", Color(DIM)])
	for id in totals:
		if not ItemDB.AFFIXES.has(id):
			continue
		var ad: Dictionary = ItemDB.AFFIXES[id]
		var who := (" (%s only)" % String(FuelDB.FUELS[ad["fuel"]]["name"])) if ad.has("fuel") else ""
		rows.append(_pair("%s ×%d" % [String(ad["label"]).to_upper(), int(rolls[id])], GameState.affix_text({"id": id, "value": totals[id]}).to_upper(), UITheme.TEXT, who.strip_edges()))
	_card("Affixes", "AFFIX TOTALS", UITheme.ACCENT, rows)


## v0.9.21: the Emporium's lines on this kit. v0.9.99: their own card, a line each.
func _card_berries() -> void:
	var G := GameState
	if G.legacy.is_empty():
		return
	var rows: Array = []
	for id in PrestigeDB.ids("gun"):
		if G.shop_level(id) > 0:
			rows.append([PrestigeDB.bonus_text(id, G.shop_level(id)).to_upper(), UITheme.CASH])
	if rows.is_empty():
		rows.append(["No lines bought yet.", Color(DIM)])
	rows.append(["The Emporium's lines, on top of everything, inside the caps.", Color(DIM)])
	_card("Berries", "HARRY BERRIES", UITheme.CASH, rows)


func _card_armor() -> void:
	var armor: Dictionary = ItemDB.ARMORS[GameState.armor_id]
	var rows: Array = [
		_pair("HP / TEMP HP", "%d / %d" % [Balance.PLAYER_MAX_HP + int(lo.get("bonus_hp", 0)), int(lo["armor_pool"])], UITheme.SHIELD),
		["Temp HP comes back at %.2f a second after %.0f s unhurt." % [float(lo["armor_regen"]), Balance.ARMOR_REGEN_DELAY], Color(DIM)]]
	_card("Armor", "ARMOR  ·  %s" % String(armor["name"]).to_upper(), UITheme.SHIELD, rows)


# ------------------------------------------------------------------ helpers
## A sentence in ordinary case: the first letter a capital, a full stop at the end. (The data's own case is kept:
## it is written as sentences, and was only ever shown in capitals.)
static func _sentence(t: String) -> String:
	var s := t.strip_edges()
	if s == "":
		return s
	s = s.substr(0, 1).to_upper() + s.substr(1)
	if not (s.ends_with(".") or s.ends_with("!") or s.ends_with("?") or s.ends_with(")")):
		s += "."
	return s


func _line(text: String, size: int, color: Color) -> Label:
	var l := UITheme.label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = 120
	return l


## A name on the left and its number on the right, with a sentence under them.
func _pair(label_text: String, value: String, color: Color = UITheme.TEXT, note := "") -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	var l := UITheme.label(label_text, NOTE, UITheme.TEXT_DIM)
	l.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(l)
	var val := _line(value, UITheme.SIZE_SMALL, color)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(val)
	if note != "":
		var nl := _line(note, NOTE, UITheme.TEXT_DIM)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v.add_child(nl)
	return v


static func _box(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(2)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 7
	sb.content_margin_bottom = 8
	return sb


func _clear(c: Node) -> void:
	for ch in c.get_children():
		c.remove_child(ch)
		ch.queue_free()
