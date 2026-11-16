class_name RemoteCallRows
extends VBoxContainer
## v0.9.63: when the Shoggoth starts the truck. Five conditions (v0.9.73: the crowd call), each switched on or off; any one
## that is on starts it. Two carry a number set with - and +. The same rows are on the 8-BALL tab
## and on the Shoggoth's panel in a fight; both set GameState.remote_call.

## key, the key of its number ("" = none), text (with %d for the number), tooltip
const ROWS := [
	["any", "", "THE PIG IS HURT AT ALL", "Start the truck the moment the pig loses any HP or any armor heart."],
	["hp", "hp_at", "%d HP OR FEWER REMAIN", "Start the truck when the pig is down to this many HP."],
	["armor", "armor_at", "%d ARMOR HEARTS OR FEWER REMAIN", "Start the truck when the pig's armor is down to this many hearts (the hearts its armor gives; they grow back)."],
	["boss", "", "A BOSS IT CANNOT STOP IN TIME", "Start the truck early in a boss fight, when the boss is going to outlast the pig and the truck can still make it. It remembers how fast each build burns a boss, and judges the next one by that."],
	["crowd", "crowd_at", "%d HEARTS DOWN WITH NO BOSS ABOUT", "Start the truck when the pig is this many hearts (HP and armor) down from full and no boss is on the field: the crowd is winning. A full pig lasts about as long as the truck takes, so this has to come early."],
]
const ON_COLOR := Color(0.75, 1.25, 0.7)

var font := 15
signal changed


func _ready() -> void:
	add_theme_constant_override("separation", 4)
	refresh()


func refresh() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var G := GameState
	for r in ROWS:
		var key: String = r[0]
		var num: String = r[1]
		var on := bool(G.remote_call.get(key, false))
		var row := HBoxContainer.new()
		row.name = "Call_" + key
		row.add_theme_constant_override("separation", 6)
		row.tooltip_text = r[3]
		add_child(row)
		var t := _btn("ON" if on else "OFF", "Toggle", 58.0)
		t.modulate = ON_COLOR if on else Color.WHITE
		t.pressed.connect(func():
			GameState.set_remote_call(key, not on)
			refresh()
			changed.emit())
		row.add_child(t)
		var text: String = r[2]
		if num != "":
			text = text % int(G.remote_call.get(num, 0))
		var l := UITheme.label(text, font, UITheme.TEXT if on else UITheme.TEXT_DIM)
		l.name = "Text"
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(l)
		if num != "":
			for step in [-1, 1]:
				var b := _btn("-" if step < 0 else "+", "Minus" if step < 0 else "Plus", 36.0)
				var lim: Array = GameState.REMOTE_CALL_RANGE[num]
				var cur := int(G.remote_call.get(num, 0))
				b.disabled = (step < 0 and cur <= int(lim[0])) or (step > 0 and cur >= int(lim[1]))
				b.pressed.connect(func():
					GameState.set_remote_call(num, cur + step)
					refresh()
					changed.emit())
				row.add_child(b)


func _btn(text: String, nm: String, w: float) -> Button:
	var b := UITheme.button(text)
	b.name = nm
	b.custom_minimum_size = Vector2(w, 30)
	b.add_theme_font_size_override("font_size", font)
	b.focus_mode = Control.FOCUS_NONE        # Space fires in a fight; it mustn't press these
	return b
