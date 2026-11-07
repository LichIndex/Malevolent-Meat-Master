class_name OverseerEye
extends Control
## v0.7.12: the Overseer, a big floating eye over the yard. Drawn in code as pixel art: a small
## image, redrawn when the eye looks somewhere else, blinks or its tendrils sway, and scaled up with
## nearest filtering like the rest of the art. It bobs, follows the mouse and blinks now and then.
## Asleep (lid shut, dim) until hired; half-lidded while switched off; wide open while it works.

signal clicked

const W := 44
const H := 26
const PX := 3

var state := "asleep"                # asleep / off / on
var _img: Image
var _tex: ImageTexture
var _rect: TextureRect
var _t := 0.0
var _blink := 0.0                    # > 0 while blinking
var _next_blink := 2.5
var _key := ""
var _veins := []                     # fixed vein pixels [Vector2i]


func _ready() -> void:
	custom_minimum_size = Vector2(W, H + 6) * PX
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_img = Image.create(W, H, false, Image.FORMAT_RGBA8)
	_tex = ImageTexture.create_from_image(_img)
	_rect = TextureRect.new()
	_rect.texture = _tex
	_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_rect.size = Vector2(W, H) * PX
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	for i in 5:                       # five veins creeping in from the corners of the eye
		var side := -1 if i % 2 == 0 else 1
		var p := Vector2i(W / 2 + side * (14 + rng.randi_range(0, 3)), H / 2 - 4 + rng.randi_range(0, 8))
		for step in rng.randi_range(3, 5):
			_veins.append(p)
			p += Vector2i(-side, rng.randi_range(-1, 1))
	_redraw()


func _process(delta: float) -> void:
	_t += delta
	_rect.position.y = round(sin(_t * 1.7) * 2.0) * PX + PX * 2
	if state != "asleep":
		_next_blink -= delta
		if _next_blink <= 0.0:
			_blink = 0.18
			_next_blink = randf_range(2.5, 6.0)
	if _blink > 0.0:
		_blink -= delta
	_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit()
		accept_event()


## How open the lid is (0 shut, 1 wide).
func _open() -> float:
	if _blink > 0.0:
		return 0.08
	match state:
		"on":
			return 1.0
		"off":
			return 0.5
	return 0.06


func _redraw() -> void:
	var look := Vector2.ZERO
	if state != "asleep" and is_inside_tree():
		var d := get_global_mouse_position() - (global_position + size / 2.0)
		look = d.normalized() * minf(1.0, d.length() / 160.0)
	var open := _open()
	var lx := int(round(look.x * 7.0))
	var ly := int(round(look.y * 3.0 * open))
	var sway := int(floor(_t * 4.0)) % 4
	var key := "%s|%d|%d|%.2f|%d" % [state, lx, ly, open, sway]
	if key == _key:
		return
	_key = key
	_img.fill(Color(0, 0, 0, 0))
	var cx := W / 2
	var cy := H / 2 - 3
	var a := 19.0
	var b := 9.0 * open + 0.6
	var outline := Color("2a0d10")
	var dim := 0.55 if state == "asleep" else (0.85 if state == "off" else 1.0)
	var sclera := Color("f4e7c6") * dim
	sclera.a = 1.0
	var iris_out := Color("b0230f")
	var iris_in := Color("ff8a1a") if state == "on" else Color("c86a2a")
	# tendrils hanging below, swaying
	for k in 4:
		var x0 := cx - 12 + k * 8
		for y in range(cy + 5, H):
			var off := int(round(sin(float(y) * 0.7 + float(k) * 1.3 + float(sway) * 0.8) * 1.2))
			var px := x0 + off
			if px >= 0 and px < W:
				_img.set_pixel(px, y, Color("5a2238") * dim if y < H - 1 else Color("3a1426"))
	# the whole eye: an almond (|x/a|^1.6 + |y/bf|^2 <= 1); inside it the lens shows as far as the
	# lids are open (|y| <= b) and the rest is lid skin
	var bf := 9.6
	var lid := Color("6a2a44") * dim
	lid.a = 1.0
	var lid_dark := Color("43182c")
	for y in H:
		for x in W:
			var dx := float(x - cx) / a
			var dyf := float(y - cy) / bf
			var vf := pow(absf(dx), 1.6) + dyf * dyf
			if vf > 1.0 + 0.11:
				continue
			if vf > 1.0:
				_img.set_pixel(x, y, outline)
				continue
			var dy := float(y - cy) / maxf(0.6, b)
			var v := pow(absf(dx), 1.6) + dy * dy
			if v <= 1.0:
				_img.set_pixel(x, y, sclera)
			elif v <= 1.0 + 0.6 / maxf(0.6, b):
				_img.set_pixel(x, y, lid_dark)            # the lids' edge
			else:
				_img.set_pixel(x, y, lid if (y + x) % 7 != 0 else lid_dark)
	# lashes when it's shut
	if open < 0.2:
		for k in range(-3, 4):
			var lxp := cx + k * 5
			var ly0 := cy + 1
			for d in 3:
				var py := ly0 + d
				var pxk := lxp + (k * d) / 3
				if pxk >= 0 and pxk < W and py < H:
					_img.set_pixel(pxk, py, outline)
	# veins
	if open > 0.3:
		for p in _veins:
			if p.x >= 0 and p.x < W and p.y >= 0 and p.y < H and _img.get_pixelv(p).is_equal_approx(sclera):
				_img.set_pixelv(p, Color("c2403a") * dim)
	# the iris and pupil, clipped to the lens
	if open > 0.2:
		var ic := Vector2i(cx + lx, cy + ly)
		for y in range(ic.y - 7, ic.y + 8):
			for x in range(ic.x - 7, ic.x + 8):
				if x < 0 or x >= W or y < 0 or y >= H:
					continue
				var r := Vector2(x - ic.x, y - ic.y).length()
				var dx := float(x - cx) / a
				var dy := float(y - cy) / maxf(0.6, b)
				if pow(absf(dx), 1.6) + dy * dy > 0.92:
					continue
				var c := Color(0, 0, 0, 0)
				if r <= 2.2 or (absf(x - ic.x) <= 1 and absf(y - ic.y) <= 5 and r <= 5.5):
					c = Color("120608")                      # a slit pupil
				elif r <= 4.5:
					c = iris_in
				elif r <= 6.6:
					c = iris_out
				if c.a > 0.0:
					_img.set_pixel(x, y, c * Color(dim, dim, dim, 1.0))
		var hl := ic + Vector2i(-2, -2)
		if hl.x >= 0 and hl.y >= 0 and hl.x < W and hl.y < H and _img.get_pixelv(hl).a > 0.0:
			_img.set_pixelv(hl, Color("fff8e8"))
	_tex.update(_img)
