class_name OverseerEye
extends Control
## The Overseer: a floating eldritch eye watching over the Smokehouse yard.
## Rendered as a smooth anti-aliased painterly procedural illustration (2x supersampled with
## linear filtering, spherical sclera shading, molten radial iris, branching veins, and swaying
## tendrils). Asleep (lid shut, dim) until hired; half-lidded while off; wide open while watching.

signal clicked

const TEX_W := 88
const TEX_H := 52
const VIEW_W := 132.0
const VIEW_H := 78.0

var state := "asleep"                # asleep / off / on
var _img: Image
var _tex: ImageTexture
var _rect: TextureRect
var _t := 0.0
var _blink := 0.0                    # > 0 while blinking
var _next_blink := 2.5
var _key := ""
var _veins := []                     # Array of [Vector2, radius]


func _ready() -> void:
	custom_minimum_size = Vector2(VIEW_W, VIEW_H + 18.0)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_img = Image.create(TEX_W, TEX_H, false, Image.FORMAT_RGBA8)
	_tex = ImageTexture.create_from_image(_img)
	_rect = TextureRect.new()
	_rect.texture = _tex
	_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_rect.size = Vector2(VIEW_W, VIEW_H)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	var cx := TEX_W * 0.5
	var cy := TEX_H * 0.5 - 6.0
	for i in 6:
		var side := -1.0 if i % 2 == 0 else 1.0
		var p := Vector2(cx + side * (29.0 + rng.randf_range(0.0, 5.0)), cy + rng.randf_range(-7.0, 7.0))
		var dir := Vector2(-side, rng.randf_range(-0.35, 0.35)).normalized()
		for step in rng.randi_range(9, 14):
			_veins.append(p)
			dir = (dir + Vector2(0.0, rng.randf_range(-0.42, 0.42))).normalized()
			p += dir * 1.15
	_redraw()


func _process(delta: float) -> void:
	_t += delta
	_rect.position.y = sin(_t * 1.7) * 5.5 + 6.0
	if state != "asleep":
		_next_blink -= delta
		if _next_blink <= 0.0:
			_blink = 0.16
			_next_blink = randf_range(2.6, 6.2)
	if _blink > 0.0:
		_blink -= delta
	_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit()
		accept_event()


func _open() -> float:
	if _blink > 0.0:
		return 0.07
	match state:
		"on":
			return 1.0
		"off":
			return 0.48
	return 0.05


func _redraw() -> void:
	var look := Vector2.ZERO
	if state != "asleep" and is_inside_tree():
		var d := get_global_mouse_position() - (global_position + size * 0.5)
		look = d.normalized() * minf(1.0, d.length() / 160.0)
	var open := _open()
	var lx := snappedf(look.x * 13.5, 0.5)
	var ly := snappedf(look.y * 5.5 * open, 0.5)
	var sway_step := int(floor(_t * 8.0))
	var key := "%s|%.1f|%.1f|%.2f|%d" % [state, lx, ly, open, sway_step]
	if key == _key:
		return
	_key = key
	_img.fill(Color(0, 0, 0, 0))

	var cx := TEX_W * 0.5
	var cy := TEX_H * 0.5 - 6.0
	var a := 37.5
	var bf := 19.2
	var b := 17.6 * open + 1.1
	var dim := 0.58 if state == "asleep" else (0.86 if state == "off" else 1.0)
	var outline := Color("0c1115")
	var sclera_base := Color("f4ead6")
	var sclera_edge := Color("ccb59b")
	var lid_hi := Color("843857")
	var lid_mid := Color("62253f")
	var lid_lo := Color("3b1326")
	var iris_rim := Color("591008")
	var iris_mid := Color("c83212") if state == "on" else Color("9e4b22")
	var iris_hot := Color("ffae2b") if state == "on" else Color("d98845")
	var phase := float(sway_step) * 0.38

	# 1. Smooth tapered tendrils swaying beneath the eye
	for k in 5:
		var x_base := cx - 22.0 + float(k) * 11.0
		var y_end := TEX_H - (2 if k % 2 == 1 else 0)
		for y in range(int(cy + 9.0), y_end):
			var t_len := float(y - (cy + 9.0)) / maxf(1.0, float(y_end - (cy + 9.0)))
			var wave := sin(float(y) * 0.28 + float(k) * 1.35 + phase) * (1.2 + 2.2 * t_len)
			var xc := x_base + wave
			var half_w := lerpf(2.3, 0.75, t_len)
			for x in range(max(0, int(xc - half_w - 1.5)), min(TEX_W, int(xc + half_w + 2.5))):
				var d := absf(float(x) - xc)
				if d > half_w + 1.1:
					continue
				var aa := 1.0 if d <= half_w + 0.5 else 0.0
				if aa <= 0.0:
					continue
				var core := snappedf(clampf(1.0 - d / maxf(0.5, half_w), 0.0, 1.0), 0.5)
				var tc := lid_lo.lerp(lid_hi, core * (1.0 - 0.45 * t_len))
				if d >= half_w - 0.45:
					tc = outline
				tc = Color(tc.r * dim, tc.g * dim, tc.b * dim, 1.0)
				_img.set_pixel(x, y, tc)

	# 2. Almond eye body, sculpted eyelids, spherical sclera, and iris (Crunch-Ink pixel clusters)
	var ic := Vector2(cx + lx, cy + ly)
	var y_min := maxi(0, int(cy - bf - 3.0))
	var y_max := mini(TEX_H, int(cy + bf + 4.0))
	for y in range(y_min, y_max):
		var dy_raw := float(y) - cy
		var dyf := dy_raw / bf
		for x in range(2, TEX_W - 2):
			var dx := (float(x) - cx) / a
			var vf := pow(absf(dx), 1.65) + dyf * dyf
			if vf > 1.12:
				continue
			var is_outer_ink := vf >= 0.96

			var dy_open := dy_raw / maxf(1.1, b)
			var v_lens := pow(absf(dx), 1.65) + dy_open * dy_open
			var col: Color

			if v_lens < 1.04:
				var sph := snappedf(clampf(dx * dx * 0.65 + (dy_raw / bf) * (dy_raw / bf) * 0.85, 0.0, 1.0), 0.5)
				var sc := sclera_base.lerp(sclera_edge, sph)
				if dy_raw < -b * 0.45:
					sc = sc.darkened(0.20)

				if open > 0.18:
					var ir_d := Vector2(float(x) - ic.x, float(y) - ic.y).length()
					if ir_d < 13.4:
						var r_norm := clampf(ir_d / 13.0, 0.0, 1.0)
						var ic_col := iris_hot if r_norm < 0.42 else (iris_mid if r_norm < 0.78 else iris_rim)
						if ir_d >= 12.1:
							ic_col = outline
						var px_slit := absf(float(x) - ic.x) / 2.2
						var py_slit := absf(float(y) - ic.y) / 9.6
						if px_slit + py_slit * py_slit < 1.05:
							ic_col = outline
						if Vector2(float(x) - (ic.x - 4.0), float(y) - (ic.y - 4.0)).length() < 2.1:
							ic_col = Color("fffaf0")
						sc = ic_col

				col = outline if v_lens >= 0.90 else sc
			else:
				var v_norm := (dy_raw / bf) * 0.5 + 0.5
				var skin := lid_hi if v_norm < 0.36 else (lid_mid if v_norm < 0.72 else lid_lo)
				col = outline if v_lens < 1.14 else skin

			col = outline if is_outer_ink else Color(col.r * dim, col.g * dim, col.b * dim, 1.0)
			col.a = 1.0
			_img.set_pixel(x, y, col)

	# 3. Soft bloodshot veins over sclera when open
	if open > 0.3:
		var v_col := Color(0.78 * dim, 0.22 * dim, 0.22 * dim, 1.0)
		for p in _veins:
			var vx := int(round(p.x))
			var vy := int(round(p.y))
			if vx < 2 or vx >= TEX_W - 2 or vy < 2 or vy >= TEX_H - 2:
				continue
			var dx := (float(vx) - cx) / a
			var dy_o := (float(vy) - cy) / maxf(1.1, b)
			if pow(absf(dx), 1.65) + dy_o * dy_o < 0.86 and Vector2(vx - ic.x, vy - ic.y).length() > 14.2:
				var cur := _img.get_pixel(vx, vy)
				_img.set_pixel(vx, vy, cur.lerp(v_col, 0.55))

	# 4. Closed-eye lashes when asleep / blinking
	if open < 0.2:
		for k in range(-3, 4):
			var lx0 := cx + float(k) * 9.5
			for s in 6:
				var t_s := float(s) / 5.0
				var px_f := lx0 + float(k) * t_s * 1.8
				var py_f := cy + 1.5 + t_s * 4.5
				var px_i := int(round(px_f))
				var py_i := int(round(py_f))
				if px_i >= 0 and px_i < TEX_W and py_i >= 0 and py_i < TEX_H:
					var cur := _img.get_pixel(px_i, py_i)
					_img.set_pixel(px_i, py_i, cur.lerp(outline, 0.85 * (1.0 - t_s * 0.35)))

	_tex.update(_img)
