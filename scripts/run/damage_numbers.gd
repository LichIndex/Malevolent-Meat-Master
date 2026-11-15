class_name DamageNumbers
extends Node2D
## Floating numbers drawn in one pass (cheap even with a huge horde).

const MAX_ITEMS := 160

var _items: Array = []
var field := 1.0                     # v0.9.63: positions are in field units; the text is drawn at its own size (this node is scaled 1 / field)


func _ready() -> void:
	z_index = 20


func add(pos: Vector2, text: String, color: Color, size := 20, life := 0.8, rise := 40.0) -> void:
	if _items.size() >= MAX_ITEMS:
		_items.pop_front()
	_items.append({"pos": pos + Vector2(randf_range(-8, 8), 0), "text": text, "color": color,
				   "size": size, "life": life, "t": 0.0, "rise": rise})


func _process(delta: float) -> void:
	if _items.is_empty():
		return
	var keep: Array = []
	for it in _items:
		it["t"] += delta
		var p: Vector2 = it["pos"]
		p.y -= it["rise"] * delta
		it["pos"] = p
		if it["t"] < it["life"]:
			keep.append(it)
	_items = keep
	queue_redraw()


func _draw() -> void:
	var f := Art.font()
	for it in _items:
		var k: float = it["t"] / it["life"]
		var a := 1.0 if k < 0.6 else 1.0 - (k - 0.6) / 0.4
		var c: Color = it["color"]
		c.a = a
		var pos: Vector2 = it["pos"] * field
		var w := f.get_string_size(it["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, it["size"]).x
		pos.x -= w * 0.5
		draw_string_outline(f, pos, it["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, it["size"], 6, Color(0.1, 0.06, 0.07, a))
		draw_string(f, pos, it["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, it["size"], c)
