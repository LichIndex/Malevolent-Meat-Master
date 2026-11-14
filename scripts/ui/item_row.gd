class_name ItemRow
extends Button
## v0.6.8: one row per part, in every part list (the Loadout tab's slots and stash, the
## Workbench's Refine list). Two lines so nothing important is cut off:
##   [slot icon]  PART NAME (tier colour; set pieces teal)          [markers]
##                QUALITY · lane / set / keystone                    [tier pips]
## The quality word moved off the name to the second line; the tier is four pips; the old
## text tags are small fixed markers: • equipped, * behavior, crate = in a saved loadout,
## padlock = locked (v0.7.0: cat = worn by a cat on the crew). The tooltip spells it all out.

const CREW_PX := 22                  # v0.7.2: the wearing cat's own picture
const NAME_SIZE := 16
const SUB_SIZE := 14
const ROW_H := 46.0
const PIP := 6.0

var item_uid := 0
var crew_id := 0                     # v0.7.2: the crew cat wearing this part (0 = none)
var name_label: Label
var quality_label: Label
var sub_label: Label
var pips: HBoxContainer
var marks: HBoxContainer


## A row for a part. opts: "equipped_mark" (default true) shows • on parts you wear,
## "crew_mark" (default true) the cat on parts a crew cat wears.
static func make(it: Dictionary, pressed := false, opts := {}) -> ItemRow:
	var r := ItemRow.new()
	r._build(it, pressed, opts)
	return r


## A row for an empty slot (the Loadout tab's slot list).
static func empty(slot: String, pressed := false) -> ItemRow:
	var r := ItemRow.new()
	r._build({}, pressed, {"slot": slot})
	return r


func _build(it: Dictionary, pressed: bool, opts: Dictionary) -> void:
	focus_mode = Control.FOCUS_NONE
	toggle_mode = true
	set_pressed_no_signal(pressed)
	text = ""
	custom_minimum_size = Vector2(0, ROW_H)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip_contents = true
	mouse_entered.connect(func(): Sfx.play("ui_click", -18.0, 0.2, 0.05))
	var slot: String = GameState.item_slot(it) if not it.is_empty() else String(opts.get("slot", ""))
	item_uid = int(it.get("uid", 0))

	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right"]:
		m.add_theme_constant_override("margin_" + side, 6)
	for side in ["top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 3)
	add_child(m)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 6)
	m.add_child(h)
	var icon := UITheme.icon_rect(ItemDB.SLOT_ICONS.get(slot, "icon_line"), 28)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(icon)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)

	var l1 := HBoxContainer.new()
	l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l1.add_theme_constant_override("separation", 3)
	v.add_child(l1)
	name_label = _label(NAME_SIZE, GameState.item_color(it))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l1.add_child(name_label)
	marks = HBoxContainer.new()
	marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marks.add_theme_constant_override("separation", 3)
	l1.add_child(marks)

	var l2 := HBoxContainer.new()
	l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l2.add_theme_constant_override("separation", 0)
	v.add_child(l2)
	quality_label = _label(SUB_SIZE, UITheme.TEXT_DIM)
	quality_label.clip_text = false            # the quality word always shows in full; the rest can trim
	quality_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	l2.add_child(quality_label)
	sub_label = _label(SUB_SIZE, UITheme.TEXT_DIM)
	sub_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l2.add_child(sub_label)
	pips = HBoxContainer.new()
	pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pips.add_theme_constant_override("separation", 2)
	pips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l2.add_child(pips)

	if it.is_empty():
		name_label.text = "EMPTY"
		name_label.add_theme_color_override("font_color", UITheme.TEXT_DIM)
		sub_label.text = String(ItemDB.SLOT_NAMES.get(slot, slot)).to_upper() + " SLOT"
		tooltip_text = "%s: nothing equipped" % ItemDB.SLOT_NAMES.get(slot, slot)
		return

	var tier := GameState.item_tier(it)
	var q := clampi(int(it.get("quality", 1)), 0, ItemDB.QUALITIES.size() - 1)
	name_label.text = GameState.item_short_name(it).to_upper()
	quality_label.text = String(ItemDB.QUALITIES[q]["name"]).to_upper()
	quality_label.add_theme_color_override("font_color", ItemDB.quality_color(q))
	sub_label.text = "  ·  " + _detail(it)
	for i in 4:
		var p := ColorRect.new()
		p.custom_minimum_size = Vector2(PIP, PIP)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.color = Color(ItemDB.PIP_ON) if i < tier else Color(ItemDB.PIP_OFF)
		p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pips.add_child(p)
	if GameState.item_plus(it):                 # v0.9.24: the half-step, a "+" after the pips
		var pl := _label(SUB_SIZE, Color(ItemDB.PIP_ON))
		pl.text = "+"
		pips.add_child(pl)
	if bool(opts.get("score", true)):           # v0.9.24: the part's worth against the worn one, one number
		var st := GameState.part_score_text(it)
		if st != "":
			var sl := _label(SUB_SIZE, UITheme.GOOD if st.begins_with("+") else UITheme.BAD)
			sl.text = st
			sl.custom_minimum_size = Vector2(36, 0)
			sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			sl.tooltip_text = "Kit power with this part in its slot instead of the worn one (the number the hands and EQUIP BEST use)."
			sl.mouse_filter = Control.MOUSE_FILTER_PASS
			pips.add_child(sl)

	var uid := item_uid
	var said := []
	if bool(opts.get("equipped_mark", true)) and GameState.is_equipped(uid):
		_mark_text("equipped", "•", UITheme.ACCENT)
		said.append("Equipped")
	var cat := GameState.crew_of(uid)          # v0.7.0: worn by a cat on the crew
	if not cat.is_empty() and bool(opts.get("crew_mark", true)):
		# v0.7.2: the marker is that cat (its coat), so you can tell whose it is at a glance
		_mark_icon("crew", String(WorldDB.CATS.get(cat["coat"], {}).get("art", "icon_cat")), CREW_PX)
		crew_id = int(cat["id"])
		said.append(("Out with %s on an expedition (can't be scrapped)" if GameState.crew_away(cat) else "Worn by %s (crew; can't be scrapped)") % cat["name"])
	if String(it.get("behavior", "")) != "":
		_mark_text("behavior", "*", UITheme.MUTAGEN)
		said.append("Behavior: %s" % ItemDB.BEHAVIORS.get(it["behavior"], {}).get("label", it["behavior"]))
	if GameState.in_loadout(uid):
		_mark_icon("saved", "icon_crate")
		said.append("In a saved loadout")
	if GameState.is_locked(it):
		_mark_icon("locked", "icon_lock")
		said.append("Locked")
	if LootRules.MARKS.has(String(it.get("mark", ""))):       # v0.9.46: a filter rule's mark
		_mark_text("tag", "■", Color(String(LootRules.MARKS[String(it["mark"])])))
		said.append("Marked %s" % String(it["mark"]))
	var tip := "%s\n%s · %s · %s" % [GameState.item_name(it), ItemDB.SLOT_NAMES.get(slot, slot), GameState.tier_text(it), _detail(it).capitalize()]
	if not said.is_empty():
		tip += "\n" + " · ".join(PackedStringArray(said))
	tooltip_text = tip


## The second line after the quality: the lane, the set (and its lane) or KEYSTONE.
func _detail(it: Dictionary) -> String:
	var p := ItemDB.part_def(it.get("base", ""))
	if p.has("keystone"):
		return "KEYSTONE"
	var lane := GameState.item_lane(it)
	var lane_name := String(ItemDB.ARCHETYPES[lane]["name"]).to_upper() if ItemDB.ARCHETYPES.has(lane) else ""
	var sid := GameState.item_set(it)
	if sid != "":
		var sn := String(SetDB.SETS[sid]["name"]).to_upper() if SetDB.SETS.has(sid) else "SET"
		return sn + (" · " + lane_name if lane_name != "" else "")
	if lane_name != "":
		return lane_name
	return "STARTER" if GameState.item_tier(it) == 0 else String(ItemDB.SLOT_NAMES.get(p.get("slot", ""), "")).to_upper()


func _label(size_px: int, col: Color) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.custom_minimum_size = Vector2(0, 0)
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", UITheme.OUTLINE)
	l.add_theme_constant_override("outline_size", 4)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


func _mark_text(id: String, glyph: String, col: Color) -> void:
	var l := _label(NAME_SIZE, col)
	l.clip_text = false
	l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	l.text = glyph
	l.name = "mark_" + id
	marks.add_child(l)


func _mark_icon(id: String, art: String, px := 16) -> void:
	var r := UITheme.icon_rect(art, px)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.name = "mark_" + id
	marks.add_child(r)


## The markers shown, by id: equipped, crew, behavior, saved, locked.
func marker_ids() -> Array:
	var out := []
	for c in marks.get_children():
		out.append(String(c.name).trim_prefix("mark_"))
	return out


func pips_filled() -> int:
	var n := 0
	for c in pips.get_children():
		if c is ColorRect and (c as ColorRect).color == Color(ItemDB.PIP_ON):
			n += 1
	return n
