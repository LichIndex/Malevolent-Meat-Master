class_name FlamethrowerStatus
extends Control
## Full-screen status sheet for the assembled flamethrower: every part, the
## core stats, each mounted tank, and the behaviors, set bonuses and affix
## totals that are switched on. Opened from the Smokehouse (FLAMETHROWER
## button, Tab or C) and from the pause menu during a run.
##
## The layout lives in scenes/ui/flamethrower_status.tscn and can be edited in
## the 2D editor; this script only fills the containers marked with % names.

signal closed

const DIM := "#a8977c"
const PURPLE := "#c070ff"

@onready var summary: Label = %Summary
@onready var close_button: Button = %CloseButton
@onready var rig_holder: Node2D = %RigHolder
@onready var part_list: VBoxContainer = %PartList
@onready var core_grid: GridContainer = %CoreGrid
@onready var tank_list: VBoxContainer = %TankList
@onready var effect_text: RichTextLabel = %EffectText
@onready var armor_text: RichTextLabel = %ArmorText

var lo := {}
var _rig: GunRig


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("covers_fps")        # v0.6.2: the FPS readout sat on top of the effects column
	theme = UITheme.get_theme()      # the scene's ui_theme.tres is an editor preview
	if get_parent() == get_tree().root:
		open()                       # run on its own (F6 in the editor)
	close_button.pressed.connect(close)
	UITheme.wire_buttons(self)
	# v0.9.97: the three columns share the width. A long value in CORE STATS (the Emporium's lines, on one line)
	# made that column as wide as its text and left EFFECTS & SETS a strip a word wide on a maximized window.
	var stats_col := core_grid.get_parent() as Control
	var fx_col := effect_text.get_parent().get_parent() as Control
	stats_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_col.size_flags_stretch_ratio = 1.0
	fx_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fx_col.size_flags_stretch_ratio = 1.15
	fx_col.custom_minimum_size.x = 340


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
	_fill_parts()
	_fill_core()
	_fill_tanks()
	_fill_effects()
	var tanks: Array = lo["tanks"]
	var effects: int = lo["behavior_ids"].size() + lo["set_lines"].size() + lo.get("lanes", []).size()
	summary.text = "PEAK DPS %d  ·  %d TANK%s  ·  RANGE %d  ·  %d EFFECT%s ON" % [
		int(lo["peak_dps"]), tanks.size(), "" if tanks.size() == 1 else "S", int(lo["range"]),
		effects, "" if effects == 1 else "S"]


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


func _fill_parts() -> void:
	_clear(part_list)
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		part_list.add_child(row)
		var icon := UITheme.icon_rect(ItemDB.SLOT_ICONS[slot], 30)
		icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(icon)
		var lines: Array[String] = []
		if it.is_empty():
			lines.append("[color=%s]%s: EMPTY[/color]" % [DIM, String(ItemDB.SLOT_NAMES[slot]).to_upper()])
		else:
			var sid := GameState.item_set(it)
			var col: Color = GameState.item_color(it)      # v0.6.8: tier colour (sets teal)
			lines.append("[color=#%s]%s[/color]" % [col.to_html(false), GameState.item_name(it).to_upper()])
			var bits: Array[String] = [GameState.item_primary_text(it).to_upper()]
			for a in it.get("affixes", []):
				bits.append("%s %s" % [String(ItemDB.AFFIXES[a["id"]]["label"]).to_upper(), GameState.affix_text(a).to_upper()])
			lines.append("[color=%s]%s[/color]" % [DIM, "  ·  ".join(bits)])
			var arch := GameState.item_archetype(it)
			if not arch.is_empty():
				var key := ItemDB.part_def(it["base"]).has("keystone")
				lines.append("[color=%s]%s %s · %s[/color]" % ["#ff5a2a" if key else "#ffd27a", "KEYSTONE" if key else "LANE",
					String(arch.get("name", "")).to_upper(), GameState.tier_text(it)])
			var bid: String = it.get("behavior", "")
			if bid != "" and ItemDB.BEHAVIORS.has(bid):
				lines.append("[color=%s]* %s[/color]" % [PURPLE, String(ItemDB.BEHAVIORS[bid]["label"]).to_upper()])
		row.add_child(_rich("\n".join(lines)))


func _fill_core() -> void:
	_clear(core_grid)
	var flow_note := "LINE %.0f" % float(lo["base_flow"])
	if float(lo["pressure"]) > 0.0:
		flow_note += " · PUMP +%d%%" % int(round(float(lo["pressure"]) * 100))
	if float(lo["tank_malus"]) > 0.0:
		flow_note += " · TANKS -%d%%" % int(round(float(lo["tank_malus"]) * 100))
	_stat("FLOW", "%.1f UNITS/S" % float(lo["flow"]), UITheme.TEXT, flow_note)
	_stat("CONE / RANGE", "%d° / %d" % [int(lo["cone"]), int(lo["range"])])
	if float(lo.get("near_pct", 0.0)) > 0.0:
		_stat("CLOSE RANGE", "+%d%% DAMAGE" % int(round(float(lo["near_pct"]) * 100)), UITheme.TEXT,
			"STACKS LANDING WITHIN %d OF THE MUZZLE" % int(lo["near_range"]))
	var p0: Dictionary = lo["tanks"][0]
	_stat("PEAK DPS (TANK 1)", str(int(lo["peak_dps"])), UITheme.HOT, "PER TARGET, BEFORE ARMOR AND SHIELDS")
	_stat("HEAT CAP / COOLING", "%d / %d PER S" % [int(lo["heat_cap"]), int(lo["cool"])], UITheme.HOT)
	var heat_rate := float(lo["flow"]) * float(p0["heat"])
	if heat_rate > 0.0:
		_stat("HISSES AFTER", "%.1f S OF FIRE" % minf(float(lo["heat_cap"]) * Balance.HEAT_WARN / heat_rate, Balance.HOLD_MAX_SECONDS * Balance.HEAT_WARN), UITheme.HOT,
			"TANK 1 · FLOW DROPS 30% AT 80% HEAT")
	_stat("HOLDS FIRE", GameState.hold_text(lo), UITheme.HOT,
		"FROM COLD, THEN A %s S LOCKOUT AT 100%% HEAT" % str(snappedf(Balance.LOCKOUT_SECONDS * maxf(1.0, float(lo["behaviors"].get("lock_mult", 1.0))), 0.1)))
	_stat("HP / TEMP HP", "%d / %d" % [Balance.PLAYER_MAX_HP + int(lo.get("bonus_hp", 0)), int(lo["armor_pool"])], UITheme.SHIELD,
		"TEMP HP REGEN %.2f/S" % float(lo["armor_regen"]) if float(lo["armor_pool"]) > 0.0 else "")
	# v0.9.21: the Emporium's lines on this kit, and the stats sitting on a hard cap
	var G := GameState
	if not G.legacy.is_empty():
		var bits := []
		for id in PrestigeDB.ids("gun"):
			if G.shop_level(id) > 0:
				bits.append(PrestigeDB.bonus_text(id, G.shop_level(id)).to_upper())
		_stat("HARRY BERRIES", ("; ".join(PackedStringArray(bits))) if not bits.is_empty() else "NO LINES BOUGHT YET", UITheme.CASH, "THE EMPORIUM'S LINES, ON TOP OF EVERYTHING, INSIDE THE CAPS")
	var capped: Array = lo.get("capped", [])
	if not capped.is_empty():
		var names := []
		for c in capped:
			names.append(String(ItemDB.STATS.get(c, {}).get("label", c)).to_upper())
		_stat("CAPPED", ", ".join(PackedStringArray(names)), UITheme.HOT, "AT THE HARD CAP: MORE OF IT FROM ANY SOURCE DOES NOTHING (LIKE THE 70%% HEAT FLOOR)")


func _fill_tanks() -> void:
	_clear(tank_list)
	var tanks: Array = lo["tanks"]
	for i in tanks.size():
		var p: Dictionary = tanks[i]
		var dps := float(lo["flow"]) * float(p["burn"]) * float(p["dmg"]) / Balance.TICK_INTERVAL
		var fire_s := float(p["capacity"]) / maxf(0.1, float(lo["flow"]))
		var col: Color = p["color"]
		var lines: Array[String] = []
		lines.append("[color=#%s]%d  %s[/color]%s" % [col.to_html(false), i + 1, String(p["name"]).to_upper(),
			"  [color=#%s](TRANSFORMED)[/color]" % ItemDB.EXOTIC_COLOR if p.get("transformed", false) else ""])   # v0.7.8: exotics transform fuels now
		lines.append("CAPACITY %d  ·  REGEN %.1f/S" % [int(p["capacity"]), float(p["regen"])])
		lines.append("EMPTY AFTER %.0f S OF FIRE" % fire_s)
		lines.append("DMG %.2f/TICK  ·  BURN %.1f S" % [float(p["dmg"]), float(p["burn"])])
		lines.append("DPS %d  ·  HEAT %.2f/UNIT" % [int(dps), float(p["heat"])])
		lines.append("[color=%s]HEALTH ×%.1f  SHIELD ×%.1f  ARMOR ×%.1f[/color]" % [
			DIM, float(p["mult_health"]), float(p["mult_shield"]), float(p["mult_armor"])])
		tank_list.add_child(_rich("\n".join(lines)))


func _fill_effects() -> void:
	var lines: Array[String] = []
	# archetype lanes and keystones
	var any_lane := false
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		var arch := GameState.item_archetype(it)
		if arch.is_empty():
			continue
		any_lane = true
		for l in GameState.item_lane_lines(it):
			lines.append(l)
	if any_lane:
		lines.append("")
	# behaviors
	var shown := {}
	for b in lo["behavior_ids"]:
		if shown.has(b) or not ItemDB.BEHAVIORS.has(b):
			continue
		shown[b] = true
		var bd: Dictionary = ItemDB.BEHAVIORS[b]
		var n: int = lo["behavior_ids"].count(b)
		lines.append("[color=%s]* %s%s[/color]" % [PURPLE, String(bd["label"]).to_upper(), "" if n == 1 else " (×%d, STRONGEST COUNTS)" % n])
		lines.append("[color=%s]%s[/color]" % [DIM, String(bd["desc"]).to_upper()])
	if shown.is_empty():
		lines.append("[color=%s]NO BEHAVIORS. RARE PARTS (TUNED AND BETTER) CAN ROLL ONE.[/color]" % DIM)
	# sets
	var counts: Dictionary = lo["set_counts"]
	lines.append("")
	if counts.is_empty():
		lines.append("[color=%s]NO SET PIECES WORN. ELITES AND SET CRATES DROP THEM.[/color]" % DIM)
	for sid in counts:
		if not SetDB.SETS.has(sid):
			continue
		var sd: Dictionary = SetDB.SETS[sid]
		var n: int = counts[sid]
		lines.append("[color=#%s]%s  %d/5[/color]" % [SetDB.set_color(sid).to_html(false), String(sd["name"]).to_upper(), n])
		for tier in [2, 3, 4]:
			var on: bool = n >= tier
			lines.append("[color=%s]%s %d: %s[/color]" % ["#8fe06a" if on else DIM, "ON " if on else "   ", tier,
				String(sd["bonus"][tier]["text"]).to_upper()])
		if SetDB.flare_text(sid) != "":
			var fl := float(lo.get("flare", 0.0)) if Balance.FLARE_SETS.has(sid) else float(lo.get("t5fx", {}).get(Balance.T5FX.get(sid, ""), 0.0))
			var ft := SetDB.flare_text(sid)
			lines.append("[color=%s]%s %s %s%%: %s[/color]" % ["#8fe06a" if fl > 0.0 else DIM, "ON " if fl > 0.0 else "   ", ft.get_slice(":", 0).to_upper(), String.num(fl * 100.0, 1).trim_suffix(".0"), ft.get_slice(": ", 1).to_upper()])
	var lastc := RunHUD.cond_text(GameState.last_run.get("cond", {}))      # v0.9.34: the last run's conditions
	if lastc != "":
		lines.append("[color=%s]LAST RUN, YOUR FUEL: %s[/color]" % [DIM, lastc])
	# affix totals
	var totals := {}
	var rolls := {}
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		for a in it.get("affixes", []):
			totals[a["id"]] = float(totals.get(a["id"], 0.0)) + float(a["value"]) * Balance.AFFIX_SCALE
			rolls[a["id"]] = int(rolls.get(a["id"], 0)) + 1
	lines.append("")
	lines.append("[color=#ffb43b]AFFIX TOTALS[/color]")
	if totals.is_empty():
		lines.append("[color=%s]NONE ROLLED ON THE EQUIPPED PARTS.[/color]" % DIM)
	for id in totals:
		if not ItemDB.AFFIXES.has(id):
			continue
		var ad: Dictionary = ItemDB.AFFIXES[id]
		var who := ""
		if ad.has("fuel"):
			who = " (%s ONLY)" % String(FuelDB.FUELS[ad["fuel"]]["name"]).to_upper()
		lines.append("%s ×%d: %s%s" % [String(ad["label"]).to_upper(), int(rolls[id]),
			GameState.affix_text({"id": id, "value": totals[id]}).to_upper(), who])
	effect_text.text = "\n".join(lines)
	var armor: Dictionary = ItemDB.ARMORS[GameState.armor_id]
	armor_text.text = "[color=#4fe0ff]%s[/color]\n[color=%s]%d TEMP HP · REGEN %.2f/S AFTER %.0f S UNHURT[/color]" % [
		String(armor["name"]).to_upper(), DIM, int(lo["armor_pool"]), float(lo["armor_regen"]), Balance.ARMOR_REGEN_DELAY]


# ------------------------------------------------------------------ helpers
func _stat(label_text: String, value: String, color: Color = UITheme.TEXT, note := "") -> void:
	var l := UITheme.label(label_text, UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	l.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	core_grid.add_child(l)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	core_grid.add_child(v)
	var val := UITheme.label(value, UITheme.SIZE_SMALL, color)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART      # v0.9.97: a long value wraps in its column
	val.custom_minimum_size.x = 150
	v.add_child(val)
	if note != "":
		var nl := UITheme.label(note, 10, UITheme.TEXT_DIM)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(nl)


func _rich(text: String) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.text = text
	return r


func _clear(c: Node) -> void:
	for ch in c.get_children():
		c.remove_child(ch)
		ch.queue_free()


