extends Node2D
## A layout sheet of the flamethrower rig as the game draws it (for style references): the
## assembled rig with four tanks, each slot's part boxed and numbered, and every part variant on
## its own, unpainted (the four greys the recolour shader maps to a tier's or a fuel's colour).
##   godot --path . --rendering-driver opengl3 res://dev/rig_layout.tscn -- /abs/out.png [mode]
## mode: annotated (the default: boxes, numbers, a legend, every variant), clean (the pig, gun and
## tanks alone on a plain ground, no text: an image prompt), gear (the gun and the tank rack
## without the pig, no text: an image prompt).

const W := 1920
const H := 1380
const BIG := 3.5
const SMALL := 2.2
## Where each slot's number goes, from its box's centre (screen px), with a leader line.
const CALLOUT := {
	"line": Vector2(0, -150), "nozzle": Vector2(120, -110), "chassis": Vector2(-150, 60), "pump": Vector2(-60, -150),
	"igniter": Vector2(60, 120), "filter": Vector2(60, 110), "shroud": Vector2(10, -120), "tankmod": Vector2(-150, -40),
	"tank": Vector2(-120, -170), "body": Vector2(-90, 140),
}
const SLOT_COL := {
	"line": Color("6fe06a"), "nozzle": Color("ff8a3a"), "chassis": Color("c58cff"), "pump": Color("4fe0ff"),
	"igniter": Color("ffd23a"), "filter": Color("ff5ac8"), "shroud": Color("f1f1f1"), "tankmod": Color("ff4a4a"),
	"tank": Color("9fb4ff"), "body": Color("b0a090"),
}
const SLOT_NAME := {
	"line": "1 FUEL LINE (the hose)", "nozzle": "2 NOZZLE", "chassis": "3 TANK CHASSIS (the rack)", "pump": "4 PUMP",
	"igniter": "5 IGNITER", "filter": "6 FILTER", "shroud": "7 SHROUD & GRIP", "tankmod": "8 TANK MOD (a band on each tank)",
	"tank": "TANKS (one per fuel, 1-4)", "body": "GUN BODY (receiver and grip)",
}

var out := ""
var mode := "annotated"
var rig: GunRig
var vp: SubViewport                  # the sheet is drawn here, at W x H (the window is the game's 1280 x 720)
var board: Node2D
var overlay: Node2D                  # boxes, callouts and labels, over the sprites
var _boxes: Array = []               # [Rect2 (screen), slot]
var _labels: Array = []              # [pos, text, color, size]


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0] if args.size() > 0 else "user://rig_layout.png"
	mode = args[1] if args.size() > 1 else "annotated"
	vp = SubViewport.new()
	vp.size = Vector2i(W, H) if mode == "annotated" else (Vector2i(1920, 1020) if mode == "styles" else Vector2i(1456, 816))
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	add_child(vp)
	board = Node2D.new()
	vp.add_child(board)
	overlay = Node2D.new()
	overlay.z_index = 100
	overlay.draw.connect(_draw_board)
	vp.add_child(overlay)
	_go.call_deferred()


func _go() -> void:
	var bg := ColorRect.new()
	bg.color = Color("2a2522") if mode == "annotated" else Color("8a8580")
	bg.size = Vector2(vp.size)
	bg.z_index = -10
	board.add_child(bg)
	if mode == "styles":
		await _styles()
		return
	# --- the assembled rig
	var holder := Node2D.new()
	holder.scale = Vector2(BIG, BIG)
	holder.position = Vector2(900, 720)
	if mode != "annotated":
		holder.scale = Vector2(4.5, 4.5) if mode == "clean" else Vector2(3.6, 3.6)
		holder.position = Vector2(860, 690) if mode == "clean" else Vector2(700, 640)
	board.add_child(holder)
	rig = GunRig.new()
	holder.add_child(rig)
	rig.build({"nozzle": {"base": "nozzle_bell"}, "pump": {"base": "pump_hand"}, "igniter": {"base": "igniter_spark"},
		"filter": {"base": "filter_sock"}, "shroud": {"base": "shroud_tape"}, "chassis": {"base": "chassis_strap"}, "line": {"base": "line_hose"}},
		["fuel_lard", "fuel_thermite", "fuel_ion", "fuel_napalm"], ["tankmod_jug", "tankmod_jug", "tankmod_jug", "tankmod_jug"])
	rig.set_aim(0.0)
	for i in 4:
		await get_tree().process_frame
	if mode == "gear":                 # the gun and the tanks alone: no pig, no fists, no hose
		rig.body.visible = false
		rig.forearm.visible = false
		rig.hands.visible = false
		rig.hose.visible = false
	if mode != "annotated":
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png(out)
		print("saved ", out)
		get_tree().quit()
		return
	for slot in ["nozzle", "pump", "igniter", "shroud", "filter"]:
		if rig.part_nodes.has(slot):
			_boxes.append([_rect(rig.part_nodes[slot]), slot])
	_boxes.append([_rect(rig.part_nodes["body"]), "body"])
	_boxes.append([_rect(rig.chassis), "chassis"])
	for t in rig.tank_nodes:
		_boxes.append([_rect(t), "tank"])
	for m in rig.mod_nodes:
		_boxes.append([_rect(m), "tankmod"])
	var hp := PackedVector2Array()
	for p in rig.hose.points:
		hp.append(rig.hose.get_global_transform() * p)
	_boxes.append([_bounds(hp).grow(6.0), "line"])
	_labels.append([Vector2(40, 60), "MALEVOLENT MEAT MASTER: THE FLAMETHROWER RIG (as the game draws it, x3.5)", Color("ffd23a"), 30])
	_labels.append([Vector2(40, 96), "The pig on the MEAT truck's roof: the tanks stand in a rack behind him (tank 1, the loaded one, next to him), a hose runs from the loaded tank's valve to the pump.", Color("e8dcc0"), 18])
	_labels.append([Vector2(40, 120), "Parts are drawn in four greys plus a dark outline; the game recolours the greys to the part's tier (or set, or exotic) colour, and a tank to its fuel's colour.", Color("e8dcc0"), 18])
	var y := 860.0
	for slot in ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud", "tankmod", "tank", "body"]:
		_labels.append([Vector2(60, y), SLOT_NAME[slot] if String(SLOT_NAME[slot]).get_slice(" ", 0).is_valid_int() else ("T " if slot == "tank" else "B ") + String(SLOT_NAME[slot]), SLOT_COL[slot], 22])
		y += 34.0
	# --- every variant on its own, unpainted
	var x0 := 1300.0
	var yy := 185.0
	_labels.append([Vector2(x0, 168), "EVERY PART, UNPAINTED (x2.2)", Color("ffd23a"), 24])
	var rows := [["NOZZLE (by lane: bell, fan, blower, pinhole, shower)", "nozzle", ["bell", "fan", "blower", "pinhole", "shower"]],
		["PUMP (hand, bilge, turbo)", "pump", ["hand", "bilge", "turbo"]],
		["SHROUD (tape, radiator, cryo)", "shroud", ["tape", "radiator", "cryo"]],
		["IGNITER (spark, flare, arc)", "igniter", ["spark", "flare", "arc"]],
		["FILTER (sock, charcoal, centrifuge)", "filter", ["sock", "charcoal", "centrifuge"]]]
	for r in rows:
		yy += 36.0
		_labels.append([Vector2(x0, yy), String(r[0]), SLOT_COL[r[1]], 18])
		yy += 14.0
		var xx := x0
		var row_h := 0.0
		for k in r[2]:
			var id := "rig_%s_%s" % [r[1], k]
			var s := _solo(id, Vector2(xx, yy))
			var rr := _rect(s)
			if rr.end.x > W - 20 and xx > x0:          # wrap onto the next line
				yy += row_h + 10.0
				xx = x0
				row_h = 0.0
				s.position += Vector2(xx, yy) - rr.position
				rr = _rect(s)
			xx = rr.end.x + 20.0
			row_h = maxf(row_h, rr.size.y)
		yy += row_h + 8.0
	yy += 36.0
	_labels.append([Vector2(x0, yy), "GUN BODY, TANK RACK (1-4 tanks), TANK, TANK MOD BAND", SLOT_COL["chassis"], 18])
	yy += 14.0
	var xx2 := x0
	var hrow := 0.0
	for id in ["rig_body", "rig_tank", "rig_mod", "rig_chassis_1", "rig_chassis_2", "rig_chassis_3", "rig_chassis_4"]:
		if Art.def(id).is_empty():
			continue
		var s2 := _solo(id, Vector2(xx2, yy))
		var r2 := _rect(s2)
		if r2.end.x > W - 20 and xx2 > x0:
			yy += hrow + 10.0
			xx2 = x0
			hrow = 0.0
			s2.position += Vector2(xx2, yy) - r2.position
			r2 = _rect(s2)
		xx2 = r2.end.x + 20.0
		hrow = maxf(hrow, r2.size.y)
	overlay.queue_redraw()
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(out)
	print("saved ", out)
	get_tree().quit()


## v0.9.4: every fuel style: a rig of four tanks of each fuel (the gun, hose and rack wear tank 1's
## style), and one of four different fuels, in a 3 x 3 grid with no pig.
func _styles() -> void:
	var sets := [["fuel_lard"], ["fuel_thermite"], ["fuel_ion"], ["fuel_napalm"], ["fuel_hooch"], ["fuel_rad"], ["fuel_fryer"],
		["fuel_rad", "fuel_fryer", "fuel_hooch", "fuel_ion"], ["fuel_thermite", "fuel_napalm", "fuel_lard", "fuel_rad"]]
	for k in sets.size():
		var fuels: Array = sets[k]
		while fuels.size() < 4:
			fuels.append(fuels[0])
		var holder := Node2D.new()
		holder.scale = Vector2(1.95, 1.95)
		holder.position = Vector2(370 + (k % 3) * 640, 300 + (k / 3) * 340)
		board.add_child(holder)
		var r := GunRig.new()
		holder.add_child(r)
		r.build({"nozzle": {"base": "nozzle_bell"}, "pump": {"base": "pump_hand"}, "igniter": {"base": "igniter_flare"},
			"filter": {"base": "filter_sock"}, "shroud": {"base": "shroud_tape"}, "chassis": {"base": "chassis_strap"}, "line": {"base": "line_hose"}},
			fuels, ["tankmod_jug", "", "tankmod_jug", ""])
		r.set_aim(0.0)
		r.arm_pivot.position += Vector2(-20, 0)
		var lbl := Label.new()
		lbl.text = " + ".join(fuels.map(func(f): return FuelDB.FUELS[f]["name"])) if k >= 7 else String(FuelDB.FUELS[fuels[0]]["name"])
		lbl.position = Vector2(20 + (k % 3) * 640, 20 + (k / 3) * 340)
		lbl.add_theme_font_size_override("font_size", 18)
		board.add_child(lbl)
		for i in 2:
			await get_tree().process_frame
		r.body.visible = false
		r.forearm.visible = false
		r.hands.visible = false
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(out)
	print("saved ", out)
	get_tree().quit()


## A part on its own, unpainted, its top-left at `at` (screen), scaled x SMALL.
func _solo(id: String, at: Vector2) -> Sprite2D:
	var s := Art.make_static(id)
	s.scale *= SMALL
	board.add_child(s)
	var r := _rect(s)
	s.position += at - r.position
	return s


func _rect(n: Node2D) -> Rect2:
	if n is Sprite2D:
		var s := n as Sprite2D
		var r := s.get_rect()
		var t := s.get_global_transform()
		return _bounds(PackedVector2Array([t * r.position, t * Vector2(r.end.x, r.position.y), t * r.end, t * Vector2(r.position.x, r.end.y)]))
	return Rect2(n.global_position, Vector2.ONE)


func _bounds(pts: PackedVector2Array) -> Rect2:
	var r := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	return r


func _draw_board() -> void:
	var f := Art.font()
	var n := {}
	for b in _boxes:
		var r: Rect2 = b[0]
		var c: Color = SLOT_COL[b[1]]
		overlay.draw_rect(r, Color(c, 0.9), false, 3.0)
		if n.has(b[1]):
			continue
		n[b[1]] = true
		var num := String(SLOT_NAME[b[1]]).get_slice(" ", 0)
		var tag := num if num.is_valid_int() else ("T" if b[1] == "tank" else "B")
		var lp: Vector2 = r.get_center() + (CALLOUT[b[1]] as Vector2)
		overlay.draw_line(r.get_center(), lp, Color(c, 0.9), 2.0)
		overlay.draw_circle(lp, 18.0, Color("1a1012"))
		overlay.draw_arc(lp, 18.0, 0.0, TAU, 24, c, 3.0)
		overlay.draw_string(f, lp + Vector2(-8, 9), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, c)
	for l in _labels:
		overlay.draw_string_outline(f, l[0], l[1], HORIZONTAL_ALIGNMENT_LEFT, -1, int(l[3]), 6, Color("1a1012"))
		overlay.draw_string(f, l[0], l[1], HORIZONTAL_ALIGNMENT_LEFT, -1, int(l[3]), l[2])
