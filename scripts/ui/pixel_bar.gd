class_name PixelBar
extends Control
## Chunky segmented bar used for fuel, armour regen and enemy-style meters.

@export var max_value := 100.0
@export var value := 100.0
@export var fill_color := Color("ff8a1f")
@export var back_color := Color("141b20")
@export var segments := 0          # 0 = smooth
@export var flash := false         # blink (e.g. out of fuel)
var ghost := -1.0                  # trailing value (damage preview)
var _t := 0.0


## v0.9.95: what it shows, for PanelKit.tree_sig.
func panel_sig() -> Array:
	return [snappedf(value, 0.001), snappedf(max_value, 0.001), fill_color, segments, flash]


func set_values(v: float, m: float) -> void:
	value = v
	max_value = maxf(m, 0.0001)
	queue_redraw()


func _process(delta: float) -> void:
	if flash:
		_t += delta
		queue_redraw()


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color("0c1115"))
	var inner := r.grow(-3)
	draw_rect(inner, back_color)
	var frac := clampf(value / max_value, 0.0, 1.0)
	var c := fill_color
	if flash and int(_t * 6.0) % 2 == 0:
		c = Color("ff3a2a")
	var fill := Rect2(inner.position, Vector2(inner.size.x * frac, inner.size.y))
	draw_rect(fill, c)
	# top highlight + bottom shade for a little volume
	if fill.size.x > 0:
		draw_rect(Rect2(fill.position, Vector2(fill.size.x, 3)), c.lightened(0.3))
		draw_rect(Rect2(fill.position + Vector2(0, fill.size.y - 3), Vector2(fill.size.x, 3)), c.darkened(0.35))
	if segments > 1:
		var step := inner.size.x / segments
		for i in range(1, segments):
			var x := inner.position.x + step * i
			draw_rect(Rect2(x - 1, inner.position.y, 2, inner.size.y), Color("0c1115"))
