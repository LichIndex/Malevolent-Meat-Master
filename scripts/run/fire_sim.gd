class_name FireSim
extends Node2D
## Live fire (v0.5): a small fluid simulation draws every flame in a run.
## Purely visual: damage, burn stacks and pools still come from the cone and
## the effects exactly as before.
##
## The grid covers the arena (1280 x 720) at 2 x 2 game pixels a cell (LIVE
## HIGH) or 4 x 4 (LIVE LOW). Each frame, in the Compatibility renderer:
##   mask: mutant bodies (fire slows hard inside them), burning mutants and
##         burning pools, drawn as ellipses
##   flow: move the air, push it (heat rises, liquid drags it down, swirls,
##         turbulence, the nozzle and blasts), then pressure passes so it
##         swirls instead of piling up
##   dye:  heat, smoke, liquid in the air and puddles on the ground
##   tint: which tank's fuel is where, so swaps and the Gatling Drum show
##         each fuel's own colour and behaviour
## Each fuel's look comes from its content file (FuelDef "Fire look" fields,
## FuelDB.FUELS[id]["fire"]). The sim sleeps when nothing is burning.
##
## v0.7.5 LIVE ULTRA (quality 3, the LIVE HIGH grid plus, all still visual only):
##   fuel: the nozzle sprays fuel vapour that burns where the air is hot enough (combustion),
##         so the jet rolls and billows into fireballs and burns out into smoke
##   light: the fire lights the arena in its own colours (a wide gather of the heat at 1/8
##         resolution, added in soft bands), and dims it a touch while a lot is burning
##   haze: hot air ripples what's behind and above the fire
##   scorch: burning puddles, pools, mutants and blasts char the ground and leave glowing coals
##         (kept frame to frame, fading over a minute); puddles burn longer, with flames on them
##   embers: FireEmbers, sparks and embers off the jet, bodies, pools and blasts
##   render: the flame is drawn at 1 game pixel from a smooth read of the sim, with fine licks

const ARENA := Vector2(1280, 720)     # the least the sim covers: the field as a 1920 x 1080 screen shows it
const ARENA_MAX := Vector2(2304, 960) # the most (a 3440 x 1440 screen): past this the cost is not worth it
## v0.9.63: what this fight's sim covers, in field units: the whole of the field the screen
## shows. It grows up and to the right from the field's bottom-left corner, so `oy` is how far
## its top sits above the field's own y 0.
var arena := ARENA
var oy := 0.0
const SLOTS := 4
const BASE_RANGE := 500.0
const BASE_CONE := 24.0
const BURST_LIFE := 0.14
const SLEEP_AFTER := 5.0
## Off for recordings and test runs (a software renderer is always slow).
static var auto_quality := true
## v0.6.9: wide nozzles fire several tongues fanned across their cone so the fire fills it.
## Off = the v0.5-v0.6.8 single jet (and no cut-off past the range).
static var tongues_on := true
## Fire-style study (dev): how a wide cone is drawn. 0 = today's fan. 1 = braided jets (many thin tongues, each
## like the starter's jet). 2 = streaked fan (the fan fed as thin radial streaks with gaps). 3 = rolling gouts
## (the fan fed in waves that travel outward). 4 = today's fan with licks and veins drawn into it by the renderer.
## 5 = rolling gouts + licks. 6 = one big flame: hot spine, fuel-coloured body, dark ragged rim (a tone gradient
## across the fan, with licks only at the rim and tips).
static var STYLE := 7                   # v0.9.37: 7 = the new flames (licks and rolling gouts; Settings.flame_style), 0 = the classic fan
var _aim_hist: Array = []
var _rx: Array = []                    # fire-style study: reactions showing in the fire {pos, r, t, kind, col}
const RX_LIFE := 1.3                    # v0.9.37: a reaction's shape stays this long
const RX_SIZE := 2.4                    # ...and is this many times the old burst's radius
const RX_MAX := 8
var _swap_old := -1                    # fire-style study: a tank swap under way (the tank left, or -1)
var _swap_seen := -1
var _front_r := -1.0                   # cells the new fuel has run since it lit
var _react_t := 9.0
const REACT_KIND := {"spatter": 1, "breach": 7, "hot_oil": 9, "jolt": 2, "burnoff": 3, "flashover": 4, "fallout": 5, "tar": 6, "inferno": 10, "shock": 8, "arc": 2}
static var FLOW_LOOK := 1.0            # fire-style study: 1 = the gun's flow shapes the flame (0 = it doesn't, as today)
static var BRAID := 2                  # fire-style study: 1 = a multi-fuel fan sprays thin woven bands of each fuel
static var FAN := true                 # v0.9.22: wide cones burn as one continuous fan (false = the v0.6.9 tongues)
const FAN_FROM := 30.0                 # cone degrees: narrower cones keep the single jet
const TONGUE_FROM := 30.0              # cone degrees: narrower cones keep the single jet
const TONGUE_DEG := 20.0               # one tongue per this many degrees of cone (2 to 5)
static var TONGUE_FILL := 0.3          # each tongue's spread, as a share of its slice of the cone
static var FEED_FRAC := 0.46           # how far out the cone core is actively fed (share of the range)
static var STEER_FRAC := 0.92          # how far the pressurized cone steers the air (share of the range)
static var STEER_MIX := 0.46           # how hard (per frame)
static var REACH_CUT := 0.98           # heat past this share of the range dies off fast...
static var REACH_COOL := 18.0          # ...this fast (per second, on top of the fuel's own cooling)

const LIGHT_PX := 8.0                  # LIVE ULTRA: the light is worked out at 1/8 resolution
## LIVE ULTRA combustion, tuned by eye (the shader comments say what each does).
static var BURN_RATE := 5.0
static var IGNITE := Vector2(0.1, 0.4)
static var PILOT := 0.6
static var HEAT_GAIN := 0.5
static var VAPOUR_FADE := 2.5
static var LINGER := 2.5
static var LIGHT_STRENGTH := 1.1       # v0.9.15: 0.8 before (the fire barely lit the ground)
static var DIM_MAX := 0.16
## v0.9.15 LIVE ULTRA look pass: the torch root (a white-hot cone at the nozzle, this share of the range
## long), the tonal range (0 = the v0.7.5 look), how much the fire's light colours the smoke, and the
## smoke's darkness. Each is a static so the lab and the fire demo can switch them.
static var TORCH_LEN_FRAC := 0.18
static var TORCH_HALF_DEG := 11.0
static var TONE := 1.0
static var SMOKE_LIT := 1.2
static var SMOKE_DARK := 0.7
static var LIGHT_GAIN := 7.5           # fire_glow's gain (6 before)
## v0.9.19 (E1): the drawn flame core: its reach (share of the range) and heat (0 = off, the v0.9.15 look).
## v0.9.82: detail that rides the flow, and the flame shaded as a body. RIDE = how much of the flame's
## fine detail is carried on the air (0 = off: the v0.9.81 look, no extra pass), DETAIL_SECS = how long a
## layer of it runs before it starts over, RELIEF = how strongly the billows are shaded (0 = flat).
static var RIDE := 1.0
static var DETAIL_SECS := 1.1
static var RELIEF := 1.0
## v0.9.83: the flow on a grid half the dye's (a quarter of the cells for the pressure passes). FLOW_HALF is
## the lowest quality that takes it (2 = LIVE HIGH and ULTRA, 3 = ULTRA only, 9 = none).
## v0.9.83: the sharper carry for the heat (0 = off: the plain carry and no extra pass). LIVE HIGH and ULTRA.
static var SHARP := 0.7
## v0.9.83 (LIVE ULTRA): SHADOW = how much a mutant's body cuts the fire's light behind it (0 = the
## plain blur and no extra pass); EMBER_RIDE = how hard the air carries an ember (per second; 0 = off, and
## nothing is read back); EMBER_EVERY = the air is read back for the embers once in this many frames.
static var SHADOW := 0.85
static var FAR_LIGHT := 0.9            # the light gathered along rays past the blur (0 = none); v0.9.84: was 0.6 ("could be brighter")
static var FAR_PX := 240.0             # game pixels: how far it reaches
static var EMBER_RIDE := 5.0
## v0.9.87 (LIVE ULTRA): the fire's light by radiance cascades (shaders/fire/fire_rc_cascade.gdshader says how).
## RC = 0 is v0.9.84's light: the blur, and twelve rays a light pixel at 1/8 resolution with their grain smoothed.
## With RC on the light is worked out every RC_PX game pixels (half the old spacing each way), with no grain to
## smooth, and it reaches RC_T0 x (4^RC_CASCADES - 1) / 3 scene cells: 510 game pixels with four cascades.
## It needs SHADOW on (the bodies are part of the scene the light is traced through).
static var RC := 1
const RC_PX := 4.0                     # game pixels a scene cell: cascade 0's probes are this far apart
static var RC_CASCADES := 4
static var RC_T0 := 1.5                # cascade 0's rays are this many scene cells long; each cascade's are four times the one below
const RC_STEPS := [2, 4, 8, 16, 16, 16]    # steps along a ray, by cascade (a step of 0.75, 1.5, 3 and 6 scene cells)
static var RC_GAIN := 0.4              # the light's strength (fire_rc_final)
static var RC_IDLE_AFTER := 3.0        # seconds with nothing burning before the cascades stop being worked out
static var RC_EVERY_FROM := 2          # cascades from this one up are worked out every other frame (99 = every frame)
static var RC_FADE := 40.0             # scene cells over which the air takes the light (160 game pixels)
static var EMBER_EVERY := 3
const EMBER_VMAX := 1000.0             # cells a second: the top speed the read-back picture holds
const EMBER_CELLS := 8                 # sim cells to one pixel of that picture
static var FLOW_HALF := 9
static var HALF_VORT := 1.8
static var CORE_LEN_FRAC := 0.32
static var CORE_GAIN := 0.9

var run: RunController
var quality := 2                       # 3 = LIVE ULTRA, 2 = LIVE HIGH, 1 = LIVE LOW
var ultra := false
var flow_step := 1                       # v0.9.83: dye cells per flow cell (2 = the flow runs at half the grid)
var cell_px := 2.0
var grid := Vector2i(640, 360)
var asleep := false
var _mask_vp: SubViewport
var _vis_vp: SubViewport                 # v0.10.2: pixel-accurate enemy sprite silhouettes so fire never obscures enemies
var _vis_draw: Node2D
var _flow_vp: SubViewport
var _dye_vp: SubViewport
var _tint_vp: SubViewport
var _detail_vp: SubViewport              # v0.9.82: where each bit of fire came from (fire_detail.gdshader); LIVE HIGH and ULTRA
var _mask_draw: Node2D
var _adv: ShaderMaterial
var _div: ShaderMaterial
var _jac: ShaderMaterial
var _grad: ShaderMaterial
var _dye: ShaderMaterial
var _tint: ShaderMaterial
var _detail: ShaderMaterial
var _hat_vp: SubViewport                 # v0.9.83: the heat carried one step (fire_dye_hat.gdshader), for the sharper carry
var _hat: ShaderMaterial
var _occ_vp: SubViewport                 # v0.9.83: the mutants' shapes, for the light's shadows
var _occ_draw: Node2D
var _ember_vp: SubViewport               # v0.9.83: the air, small and 8-bit, read back for the embers
var _ember_n := 0
var _detail_seen := -1                   # the last half-turn of the detail clock a layer began on
var _render: TextureRect
var _render_mat: ShaderMaterial
var _mask_mat: ShaderMaterial
var _recipes: Array = []               # per tank slot
var _fuel_fx: Array = []               # v0.9.4: FuelFx layers (smoke, glow)
var _bursts: Array = []                # {pos, radius, t, slot}
var _reset := 2
var _idle := 0.0
var _t := 0.0
var _fps_t := 0.0
var _fps_frames := 0
var _fps_checked := false
var _fire_t := 0.0                      # seconds since the trigger went down
# LIVE ULTRA
var _fuel_vp: SubViewport
var _fuel: ShaderMaterial
var _light_vp: SubViewport
var _light: ShaderMaterial
var _glow_vp: SubViewport
var _glow2_vp: SubViewport               # v0.9.84: the light, smoothed (the far light's grain); v0.9.87: or the cascades' sum
var _rc_vps: Array = []                  # v0.9.87: the scene and the cascades, in the order they are worked out
var _rc_scene: ShaderMaterial
var _rc_final: ShaderMaterial
var _rc_frame := 0
var _rc_queued: Array = []               # which of _rc_vps were put up to be drawn this frame
var _rc_idle := 0.0                      # seconds with nothing burning and the light's dim gone
var _rc_cleared := false                 # the sum has been drawn dark since
var _glow_mat: ShaderMaterial
var _light_mul: TextureRect
var _light_add: TextureRect
var _light_mul_mat: ShaderMaterial
var _light_add_mat: ShaderMaterial
var _scorch_vp: SubViewport
var _scorch: ShaderMaterial
var _scorch_stamp: Node2D
var _scorch_view: TextureRect
var _scorch_view_mat: ShaderMaterial
var _haze_copy: BackBufferCopy
var _haze: ColorRect
var _haze_mat: ShaderMaterial
var embers: FireEmbers
var puffs: FirePuffs                    # v0.9.19 (E3): smoke puffs, under the embers
var _smoke_cols: Array = []             # per tank slot: the fuel's smoke colour
static var PUFFS := 1.0                 # v0.9.19: how many puffs (0 = none, the sim's wash alone)
static var SOOT := 0.55                 # v0.9.19 (E2): how dark burnt-out heat reads (0 = off)
static var RIM := 1.0                   # v0.9.19 (E4): the fire's rim light on nearby sprites (0 = off)
static var ENEMY_VEIL := 0.18           # v0.10.2: share of flame opacity/glare kept over enemy silhouettes (rest parts around them)
const RIM_RANGE := 150.0
var _stamps: Array = []                 # [world pos, radii, char, coal] drawn into the scorch this frame
var _burning_last := {}                 # mutant instance id -> [chest, feet, level, slot, height]
var _glow := 0.0                        # how much is burning, smoothed (the dim)
var _ember_acc := {}                    # fractional embers owed, by source
var _erng := RandomNumberGenerator.new()
var _scorch_reset := 2
var _ember_cols: Array = []             # per tank slot: [hottest, hot, dark] colours


## A place on the field as a place on the grid (cells).
func _cell(p: Vector2) -> Vector2:
	return Vector2(p.x, p.y + oy) / cell_px


## The sim's size for a view of the field `view` units big (whole 8s, inside ARENA..ARENA_MAX).
static func arena_for(view: Vector2) -> Vector2:
	var a := view.clamp(ARENA, ARENA_MAX)
	return Vector2(ceilf(a.x / 8.0) * 8.0, ceilf(a.y / 8.0) * 8.0)


## The screen changed: cover the field it shows now (rebuilds the sim only if its size changes).
func fit(view: Vector2) -> void:
	var a := arena_for(view)
	if a == arena:
		return
	arena = a
	oy = arena.y - ARENA.y
	grid = Vector2i(int(arena.x / cell_px), int(arena.y / cell_px))
	if is_inside_tree() and _render != null:
		embers = null
		puffs = null
		_build()


func setup(r: RunController, q: int) -> void:
	run = r
	quality = clampi(q, 1, 3)
	ultra = quality >= 3
	cell_px = 2.0 if quality >= 2 else 4.0
	grid = Vector2i(int(arena.x / cell_px), int(arena.y / cell_px))


func _ready() -> void:
	z_index = 6
	_recipes.clear()
	var tanks: Array = run.player.thrower.tanks
	for i in SLOTS:
		var fid := str(tanks[i]["fuel"]) if i < tanks.size() else ""
		_recipes.append(recipe(fid))
	_build()
	for i in SLOTS:
		var pal: Array = _recipes[i]["palette"]
		var n := pal.size()
		_ember_cols.append([Color(str(pal[n - 1])), Color(str(pal[clampi(n - 2, 0, n - 1)])), Color(str(pal[clampi(n - 3, 0, n - 1)]))])
	run.player.thrower.vented.connect(func(_spent: float, radius: float):
		add_burst(run.player.position + Vector2(0, -50), radius, run.player.thrower.active))
	# v0.9.4: the fuels' signatures and the reactions' looks, over the fire (LIVE HIGH and ULTRA)
	if quality >= 2:
		for g in [false, true]:
			var fx := FuelFx.new()
			fx.name = "FuelFxGlow" if g else "FuelFxSmoke"
			fx.setup(run, self, g)
			fx.z_as_relative = false
			fx.z_index = 7
			run.add_child.call_deferred(fx)        # (on the run: the sim's _build() frees its own children)
			_fuel_fx.append(fx)


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		var run_staying := is_instance_valid(run) and run.is_inside_tree() and not run.is_queued_for_deletion()
		if is_instance_valid(_scorch_view) and (_scorch_view.get_parent() == null or run_staying):
			_scorch_view.queue_free()
		for fx in _fuel_fx:
			if is_instance_valid(fx) and (fx.get_parent() == null or run_staying):
				fx.queue_free()
	elif what == NOTIFICATION_PREDELETE:
		if is_instance_valid(_scorch_view) and _scorch_view.get_parent() == null:
			_scorch_view.free()
		_scorch_view = null
		for fx in _fuel_fx:
			if is_instance_valid(fx) and fx.get_parent() == null:
				fx.free()
		_fuel_fx.clear()


## A fuel's fire recipe, with every field filled in.
static func recipe(fuel_id: String) -> Dictionary:
	var r: Dictionary = FuelDef.new().fire_recipe()
	if FuelDB.FUELS.has(fuel_id):
		var f: Dictionary = FuelDB.FUELS[fuel_id]
		if f.has("fire"):
			r.merge(f["fire"], true)
		elif f.has("color"):
			var d := FuelDef.new()
			d.color = Color(f["color"])
			r = d.fire_recipe()
	return r


func add_burst(world_pos: Vector2, radius: float, slot: int) -> void:
	_bursts.append({"pos": world_pos, "radius": radius, "t": 0.0, "slot": clampi(slot, 0, SLOTS - 1)})


## v0.9.4: a fuel reaction in the fire (LIVE HIGH and ULTRA only): a burst of the reacting fuel's
## fire on the mutant, sized by the reaction. (The fuels' own reaction looks come with the fire
## flavour work: claude/fire-flavour-spec.md.)
const REACTION_RADIUS := {"spatter": 26.0, "breach": 34.0, "jolt": 30.0, "burnoff": 58.0, "flashover": 64.0, "fallout": 30.0,
	"hot_oil": 30.0, "shock": 60.0, "inferno": 72.0, "tar": 40.0, "arc": 34.0}


func reaction(world_pos: Vector2, id: String, slot: int, height: float) -> void:
	if quality < 2:
		return
	if STYLE < 4:
		add_burst(world_pos, float(REACTION_RADIUS.get(id, 30.0)) * clampf(height / 90.0, 0.8, 1.8), slot)
	var col := _slot_color(slot)
	_rx.append({"pos": world_pos, "r": float(REACTION_RADIUS.get(id, 30.0)) * clampf(height / 90.0, 0.8, 1.8) * RX_SIZE, "t": 0.0, "kind": int(REACT_KIND.get(id, 3)), "col": col})
	while _rx.size() > RX_MAX:
		_rx.pop_front()
	for fx in _fuel_fx:
		fx.reaction(world_pos, id, col, height)


func reaction_link(from_pos: Vector2, to_pos: Vector2, id: String, slot: int) -> void:
	if quality < 2:
		return
	add_burst(to_pos, float(REACTION_RADIUS.get(id, 30.0)) * 0.6, slot)
	_rx.append({"pos": to_pos, "r": float(REACTION_RADIUS.get(id, 30.0)) * RX_SIZE * 0.6, "t": 0.0, "kind": int(REACT_KIND.get(id, 2 if id == "arc" else 3)), "col": _slot_color(slot)})
	while _rx.size() > RX_MAX:
		_rx.pop_front()
	for fx in _fuel_fx:
		fx.reaction_link(from_pos, to_pos, id, _slot_color(slot))


func _slot_color(slot: int) -> Color:
	var tanks: Array = run.lo["tanks"]
	return Color(tanks[slot]["color"]) if slot >= 0 and slot < tanks.size() else Color.WHITE


# ------------------------------------------------------------------ building
func _build() -> void:
	for c in get_children():
		remove_child(c)              # (v0.9.63: out of the tree at once, so an old layer never draws again on its way out)
		c.queue_free()
	if _scorch_view:
		if _scorch_view.get_parent():
			_scorch_view.get_parent().remove_child(_scorch_view)
		_scorch_view.queue_free()
		_scorch_view = null
	_fuel = null
	_light = null
	_detail = null
	_detail_vp = null
	_hat = null
	_hat_vp = null
	_mask_vp = SubViewport.new()
	_mask_vp.size = grid
	_mask_vp.transparent_bg = true
	_mask_vp.disable_3d = true
	_mask_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	_mask_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_mask_vp)
	_mask_vp.canvas_transform = Transform2D(Vector2(1.0 / cell_px, 0), Vector2(0, 1.0 / cell_px), Vector2(0, oy / cell_px))
	_mask_draw = Node2D.new()
	_mask_mat = ShaderMaterial.new()
	_mask_mat.shader = load("res://shaders/fire/fire_mask.gdshader")
	_mask_draw.material = _mask_mat
	_mask_draw.draw.connect(_draw_mask)
	_mask_vp.add_child(_mask_draw)

	_vis_vp = SubViewport.new()
	_vis_vp.size = grid
	_vis_vp.transparent_bg = true
	_vis_vp.disable_3d = true
	_vis_vp.use_hdr_2d = false
	_vis_vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_vis_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	_vis_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vis_vp)
	_vis_vp.canvas_transform = Transform2D(Vector2(1.0 / cell_px, 0), Vector2(0, 1.0 / cell_px), Vector2(0, oy / cell_px))
	_vis_draw = Node2D.new()
	_vis_draw.draw.connect(_draw_vis)
	_vis_vp.add_child(_vis_draw)

	flow_step = 2 if quality >= FLOW_HALF and quality >= 2 else 1
	_flow_vp = _sim_vp(grid / flow_step)
	if quality >= 2 and SHARP > 0.0:
		_hat_vp = _sim_vp()              # (before the dye in the tree: it reads the dye as the dye pass is about to)
	_dye_vp = _sim_vp()
	_tint_vp = _sim_vp()
	_adv = _pass(_flow_vp, "res://shaders/fire/fire_flow_advect.gdshader", false)
	_div = _pass(_flow_vp, "res://shaders/fire/fire_flow_div.gdshader", true)
	_jac = ShaderMaterial.new()
	_jac.shader = load("res://shaders/fire/fire_flow_jacobi.gdshader")
	for i in (20 if quality == 2 else 12):
		_pass(_flow_vp, "", true, _jac)
	_grad = _pass(_flow_vp, "res://shaders/fire/fire_flow_grad.gdshader", true)
	_dye = _pass(_dye_vp, "res://shaders/fire/fire_dye.gdshader", false)
	_tint = _pass(_tint_vp, "res://shaders/fire/fire_tint.gdshader", false)
	if _hat_vp:
		_hat = _pass(_hat_vp, "res://shaders/fire/fire_dye_hat.gdshader", false)
		_hat.set_shader_parameter("dye_tex", _dye_vp.get_texture())
		_hat.set_shader_parameter("flow_tex", _flow_vp.get_texture())
		_dye.set_shader_parameter("hat_tex", _hat_vp.get_texture())
	_dye.set_shader_parameter("sharp", SHARP if _hat else 0.0)
	if quality >= 2 and RIDE > 0.0:
		_detail_vp = _sim_vp()
		_detail = _pass(_detail_vp, "res://shaders/fire/fire_detail.gdshader", false)
		_detail.set_shader_parameter("flow_tex", _flow_vp.get_texture())
	if ultra:
		_fuel_vp = _sim_vp()
		_fuel = _pass(_fuel_vp, "res://shaders/fire/fire_fuel.gdshader", false)
		_fuel.set_shader_parameter("flow_tex", _flow_vp.get_texture())
		_fuel.set_shader_parameter("dye_tex", _dye_vp.get_texture())
		_fuel.set_shader_parameter("tint_tex", _tint_vp.get_texture())
		_dye.set_shader_parameter("fuel_tex", _fuel_vp.get_texture())
	_adv.set_shader_parameter("dye_tex", _dye_vp.get_texture())
	_adv.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_dye.set_shader_parameter("flow_tex", _flow_vp.get_texture())
	_dye.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_tint.set_shader_parameter("flow_tex", _flow_vp.get_texture())
	for m in _all_mats():
		m.set_shader_parameter("grid", Vector2(grid))
		m.set_shader_parameter("cell_px", cell_px)
		m.set_shader_parameter("fs", float(flow_step))
		m.set_shader_parameter("mask_tex", _mask_vp.get_texture())
	_adv.set_shader_parameter("half_vort", HALF_VORT if flow_step > 1 else 1.0)

	if ultra:
		_build_ultra_under()
	_render = TextureRect.new()
	_render.texture = _dye_vp.get_texture()
	_render.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_render.stretch_mode = TextureRect.STRETCH_SCALE
	_render.size = arena
	_render.position = Vector2(0, -oy)
	_render.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_render.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_render_mat = ShaderMaterial.new()
	_render_mat.shader = load("res://shaders/fire/fire_render.gdshader")
	_render_mat.set_shader_parameter("grid", Vector2(grid))
	_render_mat.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_render_mat.set_shader_parameter("vis_tex", _vis_vp.get_texture())
	_render_mat.set_shader_parameter("enemy_veil", ENEMY_VEIL)
	_apply_looks()
	_render.material = _render_mat
	add_child(_render)
	_render_mat.set_shader_parameter("detail", 1.0 if ultra else 0.0)
	_render_mat.set_shader_parameter("ride", RIDE if _detail else 0.0)
	_render_mat.set_shader_parameter("relief", (RELIEF if ultra else RELIEF * 0.5) if quality >= 2 else 0.0)      # (LIVE HIGH's coarser cells take half)
	if _detail:
		_render_mat.set_shader_parameter("ride_tex", _detail_vp.get_texture())
	_render_mat.set_shader_parameter("dye_lin", _dye_vp.get_texture())
	_render_mat.set_shader_parameter("tone", TONE if ultra else 0.0)             # v0.9.15: the look pass is ULTRA's
	_render_mat.set_shader_parameter("smoke_dark", SMOKE_DARK if ultra else 1.0)
	if ultra:
		_render_mat.set_shader_parameter("light_tex", _glow_tex())     # v0.9.15: lit smoke
		_render_mat.set_shader_parameter("fuel_tex", _fuel_vp.get_texture())      # v0.9.19: soot
		_render_mat.set_shader_parameter("soot", SOOT)
		_render_mat.set_shader_parameter("smoke_lit", SMOKE_LIT)
	if ultra:
		_build_ultra_over()
	_reset = 2
	asleep = false


# ------------------------------------------------------------------ LIVE ULTRA layers
## Under the flame: the light worked out at 1/8 resolution, the dim and the coloured light,
## and the scorch (its own viewport, drawn on the ground under the mutants).
func _build_ultra_under() -> void:
	var lsize := Vector2i(int(arena.x / LIGHT_PX), int(arena.y / LIGHT_PX))
	_light_vp = _small_vp(lsize)
	_light = _small_pass(_light_vp, "res://shaders/fire/fire_light.gdshader")
	_light.set_shader_parameter("dye_tex", _dye_vp.get_texture())
	_light.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_light.set_shader_parameter("dye_grid", Vector2(grid))
	_light.set_shader_parameter("out_size", Vector2(lsize))
	_glow_vp = _small_vp(lsize)
	_glow_mat = _small_pass(_glow_vp, "res://shaders/fire/fire_glow.gdshader")
	_glow_mat.set_shader_parameter("light_tex", _light_vp.get_texture())
	_glow_mat.set_shader_parameter("size", Vector2(lsize))
	_glow_mat.set_shader_parameter("gain", LIGHT_GAIN)
	_occ_vp = null
	if SHADOW > 0.0:
		# the mutants' shapes at twice the light's resolution (4 game pixels), cleared and redrawn each frame
		_occ_vp = _small_vp(lsize * 2)
		_occ_vp.use_hdr_2d = false
		_occ_vp.canvas_transform = Transform2D(Vector2(2.0 / LIGHT_PX, 0), Vector2(0, 2.0 / LIGHT_PX), Vector2(0, oy * 2.0 / LIGHT_PX))
		_occ_draw = Node2D.new()
		var om := ShaderMaterial.new()
		om.shader = load("res://shaders/fire/fire_occ.gdshader")
		_occ_draw.material = om
		_occ_draw.draw.connect(_draw_occ)
		_occ_vp.add_child(_occ_draw)
		_glow_mat.set_shader_parameter("occ_tex", _occ_vp.get_texture())
	_glow_mat.set_shader_parameter("shadow", SHADOW if _occ_vp else 0.0)
	_glow_mat.set_shader_parameter("far", FAR_LIGHT if _occ_vp else 0.0)
	_glow2_vp = null
	_rc_vps = []
	_rc_scene = null
	_rc_final = null
	if _occ_vp and RC > 0:
		_build_cascades()
	elif _occ_vp and FAR_LIGHT > 0.0:
		_glow2_vp = _small_vp(lsize)
		var sm := _small_pass(_glow2_vp, "res://shaders/fire/fire_glow_smooth.gdshader")
		sm.set_shader_parameter("glow_tex", _glow_vp.get_texture())
		sm.set_shader_parameter("size", Vector2(lsize))
	_glow_mat.set_shader_parameter("far_px", FAR_PX / LIGHT_PX)
	_ember_vp = null
	if EMBER_RIDE > 0.0:
		_ember_vp = _small_vp(Vector2i(maxi(1, grid.x / EMBER_CELLS), maxi(1, grid.y / EMBER_CELLS)))
		_ember_vp.use_hdr_2d = false
		_ember_vp.transparent_bg = false
		var em := _small_pass(_ember_vp, "res://shaders/fire/fire_flow_small.gdshader")
		em.set_shader_parameter("flow_tex", _flow_vp.get_texture())
		em.set_shader_parameter("vmax", EMBER_VMAX)
	_light_mul_mat = _view_mat(0)
	_light_add_mat = _view_mat(1)
	_light_add_mat.set_shader_parameter("dye_tex", _dye_vp.get_texture())
	_light_add_mat.set_shader_parameter("vis_tex", _vis_vp.get_texture())
	_light_mul = _layer(_glow_tex(), _light_mul_mat, true)
	_light_mul.name = "FireDim"
	_light_add = _layer(_glow_tex(), _light_add_mat, true)
	_light_add.name = "FireLight"
	# scorch: grid-sized, kept frame to frame
	_scorch_vp = SubViewport.new()
	_scorch_vp.size = grid
	_scorch_vp.use_hdr_2d = true
	_scorch_vp.transparent_bg = true
	_scorch_vp.disable_3d = true
	_scorch_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	_scorch_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_scorch_vp)
	var sr := ColorRect.new()
	sr.size = Vector2(grid)
	_scorch = ShaderMaterial.new()
	_scorch.shader = load("res://shaders/fire/fire_scorch.gdshader")
	_scorch.set_shader_parameter("dye_tex", _dye_vp.get_texture())
	_scorch.set_shader_parameter("mask_tex", _mask_vp.get_texture())
	_scorch.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_scorch.set_shader_parameter("grid", Vector2(grid))
	sr.material = _scorch
	_scorch_vp.add_child(sr)
	_scorch_stamp = Node2D.new()
	_scorch_stamp.scale = Vector2.ONE / cell_px
	_scorch_stamp.position = Vector2(0, oy / cell_px)
	var am := CanvasItemMaterial.new()
	am.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_scorch_stamp.material = am
	_scorch_stamp.draw.connect(_draw_stamps)
	_scorch_vp.add_child(_scorch_stamp)
	_scorch_view_mat = ShaderMaterial.new()
	_scorch_view_mat.shader = load("res://shaders/fire/fire_scorch_view.gdshader")
	_scorch_view = _layer(_scorch_vp.get_texture(), _scorch_view_mat, false)
	_scorch_view.name = "FireScorch"
	remove_child(_scorch_view)
	run.add_child(_scorch_view)
	run.move_child(_scorch_view, run.decals.get_index())    # on the ground: over the backdrop, under the mutants


## Over the flame: embers and sparks, then the heat haze (a copy of the screen, rippled).
func _build_ultra_over() -> void:
	puffs = FirePuffs.new()
	add_child(puffs)
	embers = FireEmbers.new()
	add_child(embers)
	_haze_copy = BackBufferCopy.new()
	_haze_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_haze_copy.z_index = 1
	add_child(_haze_copy)
	_haze = ColorRect.new()
	_haze.name = "FireHaze"
	_haze.size = arena
	_haze.position = Vector2(0, -oy)
	_haze.z_index = 1
	_haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_haze_mat = ShaderMaterial.new()
	_haze_mat.shader = load("res://shaders/fire/fire_haze.gdshader")
	_haze_mat.set_shader_parameter("light_tex", _glow_tex())
	_haze.material = _haze_mat
	add_child(_haze)


func _small_vp(size: Vector2i) -> SubViewport:
	var v := SubViewport.new()
	v.size = size
	v.use_hdr_2d = true
	v.transparent_bg = true
	v.disable_3d = true
	v.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(v)
	return v


## v0.9.87: the fire's light by radiance cascades. The scene (what glows, what is solid) at RC_PX game pixels a
## cell, then the cascades from the top down, each reading the one above, then their sum where the smoothed
## light was. The blur (fire_glow) still runs for its A channel, the heat haze's and the dim's mask; its rays do not.
func _build_cascades() -> void:
	_glow_mat.set_shader_parameter("far", 0.0)
	var ssize := Vector2i(int(ceil(arena.x / RC_PX)), int(ceil(arena.y / RC_PX)))
	var svp := _small_vp(ssize)
	_rc_scene = _small_pass(svp, "res://shaders/fire/fire_rc_scene.gdshader")
	_rc_scene.set_shader_parameter("dye_tex", _dye_vp.get_texture())
	_rc_scene.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_rc_scene.set_shader_parameter("occ_tex", _occ_vp.get_texture())
	_rc_scene.set_shader_parameter("dye_grid", Vector2(grid))
	_rc_scene.set_shader_parameter("out_size", Vector2(ssize))
	_rc_vps.append(svp)
	var upper: SubViewport = null
	var upper_probes := Vector2.ZERO
	var upper_side := 0.0
	for c in range(RC_CASCADES - 1, -1, -1):
		var spacing := pow(2.0, c)
		var probes := Vector2(ceil(ssize.x / spacing), ceil(ssize.y / spacing))
		var side := pow(2.0, c + 1)
		var vp := _small_vp(Vector2i(probes * side))
		var m := _small_pass(vp, "res://shaders/fire/fire_rc_cascade.gdshader")
		m.set_shader_parameter("scene_tex", svp.get_texture())
		m.set_shader_parameter("scene_size", Vector2(ssize))
		m.set_shader_parameter("probes", probes)
		m.set_shader_parameter("side", side)
		m.set_shader_parameter("spacing", spacing)
		m.set_shader_parameter("t0", RC_T0 * (pow(4.0, c) - 1.0) / 3.0)
		m.set_shader_parameter("t1", RC_T0 * (pow(4.0, c + 1) - 1.0) / 3.0)
		m.set_shader_parameter("steps", int(RC_STEPS[mini(c, RC_STEPS.size() - 1)]))
		m.set_shader_parameter("fade", RC_FADE)
		m.set_shader_parameter("shadow", SHADOW)
		m.set_shader_parameter("self_skip", 1.0 if c <= 1 else 0.0)
		m.set_shader_parameter("has_upper", 1.0 if upper else 0.0)
		if upper:
			m.set_shader_parameter("upper_tex", upper.get_texture())
			m.set_shader_parameter("upper_probes", upper_probes)
			m.set_shader_parameter("upper_side", upper_side)
		_rc_vps.append(vp)
		upper = vp
		upper_probes = probes
		upper_side = side
	_glow2_vp = _small_vp(ssize)
	_rc_final = _small_pass(_glow2_vp, "res://shaders/fire/fire_rc_final.gdshader")
	_rc_final.set_shader_parameter("c0_tex", upper.get_texture())
	_rc_final.set_shader_parameter("glow_tex", _glow_vp.get_texture())
	_rc_final.set_shader_parameter("probes", Vector2(ssize))
	_rc_final.set_shader_parameter("gain", RC_GAIN)


## How far the cascades' light reaches, in game pixels.
static func rc_reach() -> float:
	return RC_T0 * (pow(4.0, RC_CASCADES) - 1.0) / 3.0 * RC_PX


## The fire's light as the layers read it: the cascades' sum, or the blur smoothed when the far light is on.
func _glow_tex() -> Texture2D:
	return (_glow2_vp if _glow2_vp else _glow_vp).get_texture()


func _small_pass(v: SubViewport, path: String) -> ShaderMaterial:
	var r := ColorRect.new()
	r.size = Vector2(v.size)
	var m := ShaderMaterial.new()
	m.shader = load(path)
	r.material = m
	v.add_child(r)
	return m


func _view_mat(mode: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fire/fire_light_dim.gdshader" if mode == 0 else "res://shaders/fire/fire_light_add.gdshader")
	return m


func _layer(tex: Texture2D, mat: Material, smooth: bool) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.size = arena
	r.position = Vector2(0, -oy)
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if smooth else CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = mat
	add_child(r)
	return r


func _sim_vp(size := Vector2i.ZERO) -> SubViewport:
	var v := SubViewport.new()
	v.size = size if size != Vector2i.ZERO else grid
	v.use_hdr_2d = true
	v.transparent_bg = true
	v.disable_3d = true
	v.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(v)
	return v


func _pass(v: SubViewport, path: String, copy_first: bool, mat: ShaderMaterial = null) -> ShaderMaterial:
	if copy_first:
		var b := BackBufferCopy.new()
		b.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
		v.add_child(b)
	var r := ColorRect.new()
	r.size = Vector2(v.size)
	var m := mat
	if m == null:
		m = ShaderMaterial.new()
		m.shader = load(path)
	r.material = m
	v.add_child(r)
	return m


func _all_mats() -> Array:
	return [_adv, _div, _jac, _grad, _dye, _tint] + ([_fuel] if _fuel else []) + ([_detail] if _detail else []) + ([_hat] if _hat else [])


## Palettes (one row per tank slot) and the per-slot colours for the render pass.
func _apply_looks() -> void:
	var w := 64
	var img := Image.create(w, SLOTS, false, Image.FORMAT_RGBA8)
	var smoke := []
	var gel := []
	var gel_hot := []
	var opac := Vector4.ZERO
	var crack := Vector4.ZERO
	var core := Vector4.ZERO
	var reg4 := Vector4.ZERO
	var pops4 := Vector4.ZERO
	var scorch_cols := []
	for s in SLOTS:
		var r: Dictionary = _recipes[s]
		var pal: Array = r["palette"]
		for x in w:
			var i := clampi(int(float(x) / w * pal.size()), 0, pal.size() - 1)
			img.set_pixel(x, s, Color(str(pal[i])))
		var sm: Array = r["smoke"]
		smoke.append(Vector4(sm[0], sm[1], sm[2], float(sm[3]) * (0.7 if ultra and PUFFS > 0.0 else 1.0)))
		if _smoke_cols.size() <= s:
			_smoke_cols.resize(SLOTS)
		_smoke_cols[s] = Color(float(sm[0]), float(sm[1]), float(sm[2]))
		var g := Color(str(r["gel"]))
		var gh := Color(str(r["gel_hot"]))
		gel.append(Vector4(g.r, g.g, g.b, 1.0))
		gel_hot.append(Vector4(gh.r, gh.g, gh.b, 1.0))
		opac[s] = float(r["opacity"])
		crack[s] = float(r["crackle"])
		core[s] = float(r.get("core", 0.0))
		reg4[s] = float(r.get("regime", 0))
		pops4[s] = float(r.get("pops", 0.0))
		var sc: Array = r.get("scorch", [1.0, 0.55, 0.15, 1.0])
		scorch_cols.append(Vector4(float(sc[0]), float(sc[1]), float(sc[2]), float(sc[3])))
	_render_mat.set_shader_parameter("palettes", ImageTexture.create_from_image(img))
	_render_mat.set_shader_parameter("core4", core if quality >= 2 else Vector4.ZERO)
	_render_mat.set_shader_parameter("regime4", reg4)
	_render_mat.set_shader_parameter("pops4", pops4)
	_render_mat.set_shader_parameter("blend_pow", 2.0 if quality >= 2 else 6.0)
	_render_mat.set_shader_parameter("seam", 0.8 if quality >= 2 else 0.0)
	_render_mat.set_shader_parameter("smoke4", PackedVector4Array(smoke))
	_render_mat.set_shader_parameter("gel4", PackedVector4Array(gel))
	_render_mat.set_shader_parameter("gel_hot4", PackedVector4Array(gel_hot))
	_render_mat.set_shader_parameter("opacity4", opac)
	_render_mat.set_shader_parameter("crackle4", crack)
	if _scorch:
		_scorch.set_shader_parameter("regime4", reg4)
	if _scorch_view_mat:
		_scorch_view_mat.set_shader_parameter("regime4", reg4)
		_scorch_view_mat.set_shader_parameter("scorch_col4", PackedVector4Array(scorch_cols))
	if _light:
		var lc := []
		for s in SLOTS:
			var pal: Array = _recipes[s]["palette"]
			var c := Color(str(pal[clampi(pal.size() - 2, 0, pal.size() - 1)]))
			lc.append(Vector4(c.r, c.g, c.b, 1.0))
		_light.set_shader_parameter("light4", PackedVector4Array(lc))
		if _rc_scene:
			_rc_scene.set_shader_parameter("light4", PackedVector4Array(lc))


func _slot_vec(key: String, scale := 1.0) -> Vector4:
	var v := Vector4.ZERO
	for s in SLOTS:
		v[s] = float(_recipes[s][key]) * scale
	return v


func _blob(r: Dictionary, t: float) -> float:
	var hz := float(r["blob_hz"])
	var mass := float(r["mass"])
	if hz <= 0.0 or mass <= 0.0:
		return 0.0
	var coh := float(r.get("cohesion", 0.0))
	if coh >= 0.65:
		return mass * (0.38 + 0.62 * pow(0.5 + 0.5 * sin(TAU * hz * t), 2.8))
	return mass * pow(0.5 + 0.5 * sin(TAU * hz * t), 4.8)


## Heat level 0..1 and which tank's fuel dominates on a mutant.
static func burn_view(e: Enemy) -> Vector2:
	var stacks := 0
	var best := 0
	var best_n := -1
	for k in e.burns:
		var n: int = e.burns[k].stack_count
		stacks += n
		if n > best_n:
			best_n = n
			best = int(k)
	return Vector2(clampf(log(1.0 + stacks) / log(60.0), 0.0, 1.0), clampi(best, 0, SLOTS - 1))


# ------------------------------------------------------------------ per frame
func _process(delta: float) -> void:
	var dt := clampf(delta, 0.0005, 1.0 / 30.0)      # v0.7.6: VSync off can run far past 240 fps; the fire keeps real time
	_t += dt
	var ft: Flamethrower = run.player.thrower
	var live_bursts: Array = []
	for b in _bursts:
		b["t"] += dt
		if b["t"] < BURST_LIFE:
			live_bursts.append(b)
	_bursts = live_bursts
	for b in run.effects.bursts:
		if not b.has("fire_seen"):
			b["fire_seen"] = true
			add_burst(b["pos"], float(b["radius"]), ft.active)
	var burning := false
	for e in run.enemies:
		if not e.dead and not e.burns.is_empty():
			burning = true
			break
	var busy := ft.firing or burning or not run.effects.areas.is_empty() or not _bursts.is_empty()
	_idle = 0.0 if busy else _idle + dt
	var sleep := _idle > SLEEP_AFTER
	if sleep != asleep:
		asleep = sleep
		_render.visible = not sleep
		if ultra:
			for n in [_light_mul, _light_add, _haze]:
				n.visible = not sleep
		if not sleep:
			_reset = 2
	if ultra:
		_ultra_frame(dt, ft)            # the scorch keeps fading and embers keep flying while the sim sleeps
	if asleep:
		return
	_check_speed(dt, ft)
	_feed(dt, ft)
	if ultra:
		_read_air()
	_mask_draw.queue_redraw()
	_vis_draw.queue_redraw()
	var vps := [_mask_vp, _vis_vp, _flow_vp, _dye_vp, _tint_vp]
	if _detail:
		vps.append(_detail_vp)
	if _hat:
		vps.append(_hat_vp)
	if ultra:
		vps += [_fuel_vp, _light_vp, _glow_vp]
		# the cascades: the scene and the two lowest every frame; the higher ones (far light, which changes slowly, and
		# most of the steps) every other frame, turn about
		# With nothing burning for RC_IDLE_AFTER seconds none of them are worked out (the sum was cleared then).
		_rc_frame += 1
		_rc_queued.clear()
		if _rc_idle < RC_IDLE_AFTER:
			for i in _rc_vps.size():
				var c := RC_CASCADES - i             # (0 is the scene, then the top cascade down to cascade 0)
				if i == 0 or c < RC_EVERY_FROM or (_rc_frame + c) % 2 == 0:
					vps.append(_rc_vps[i])
					_rc_queued.append(i)
		if _glow2_vp and (_rc_final == null or _rc_idle < RC_IDLE_AFTER or not _rc_cleared):
			vps.append(_glow2_vp)
			_rc_cleared = _rc_final != null and _rc_idle >= RC_IDLE_AFTER
		if _occ_vp:
			_occ_draw.queue_redraw()
			vps.append(_occ_vp)
		if _ember_vp:
			vps.append(_ember_vp)
	for v in vps:
		v.render_target_update_mode = SubViewport.UPDATE_ONCE


# ------------------------------------------------------------------ LIVE ULTRA, per frame
func _ultra_frame(dt: float, ft: Flamethrower) -> void:
	var live := not asleep
	_scorch.set_shader_parameter("dt", dt)
	_scorch.set_shader_parameter("feed", 1.0 if live else 0.0)
	_scorch.set_shader_parameter("reset", 1.0 if _scorch_reset > 0 else 0.0)
	_scorch_reset = maxi(0, _scorch_reset - 1)
	# burning mutants: char and hot coals where they walk, embers off them, and a flare as they die
	var now_burning := {}
	for e in run.enemies:
		if e.dead or e.burns.is_empty():
			continue
		var bv := burn_view(e)
		if bv.x < 0.05:
			continue
		var h := e.height
		var chest := e.position + Vector2(0, -h * 0.47)
		now_burning[e.get_instance_id()] = [chest, e.position, bv.x, int(bv.y), h]
		_stamps.append([e.position, Vector2(h * 0.2, h * 0.06), 0.004 * bv.x, 0.3 * bv.x])
		var col: Array = _ember_cols[int(bv.y)]
		for i in _owed("e%d" % e.get_instance_id(), 18.0 * bv.x, dt):
			embers.emit(chest + Vector2(_erng.randf_range(-0.22, 0.22) * h, _erng.randf_range(-0.42, 0.4) * h),
				Vector2(_erng.randf_range(-25, 25), -_erng.randf_range(40, 110)), _erng.randf_range(0.6, 1.5), _erng.randf_range(1.0, 2.4),
				-30.0, col[0], col[2])
		for i in _owed("pe%d" % e.get_instance_id(), 2.2 * bv.x * PUFFS, dt):      # v0.9.19: smoke off its shoulders
			_puff(chest + Vector2(_erng.randf_range(-0.2, 0.2) * h, -h * 0.35), Vector2(_erng.randf_range(-10, 10), -_erng.randf_range(20, 40)),
				_erng.randf_range(1.4, 2.4), _erng.randf_range(5.0, 8.0) + h * 0.06, int(bv.y))
	# v0.9.19 (E4): the fire's rim light on the mutants near it: the jet (while firing), burning pools and
	# burning mutants are the lights; each mutant takes the nearest within RIM_RANGE, from its direction
	if RIM > 0.0:
		var lights := []                        # [pos, strength, color, is_jet]
		var act_slot := mini(ft.active, SLOTS - 1)
		var jet_col: Color = _ember_cols[act_slot][0] if act_slot < _ember_cols.size() else Color(1.0, 0.62, 0.28)
		if live and ft.firing and ft.cone_deg < 359.0:
			var mz0 := run.player.muzzle_position()
			var dir0 := Vector2.from_angle(run.player.aim_radians())
			for k in 5:
				lights.append([mz0 + dir0 * ft.range_px * (0.1 + 0.2 * k), 1.15 - 0.12 * k, jet_col, true])
		for a in run.effects.areas:
			var ak := clampi(int(a["key"]), 0, SLOTS - 1)
			var acol: Color = _ember_cols[ak][0] if ak < _ember_cols.size() else jet_col
			lights.append([a["pos"], 0.8, acol, false])
		for id in now_burning:
			var bk := clampi(int(now_burning[id][3]), 0, SLOTS - 1)
			var bcol: Color = _ember_cols[bk][0] if bk < _ember_cols.size() else jet_col
			lights.append([now_burning[id][0], 0.5 + 0.5 * float(now_burning[id][2]), bcol, false])
		var fl0 := 0.85 + 0.15 * sin(_t * 19.0)
		for e in run.enemies:
			if e.dead:
				continue
			var body := e.position + e.hit_offset
			var best := 0.0
			var toward := Vector2.ZERO
			var best_col := jet_col
			for l in lights:
				var to: Vector2 = l[0] - body
				var dd := to.length()
				if dd < 1.0 or dd > RIM_RANGE + e.radius:
					continue
				if not bool(l[3]) and now_burning.has(e.get_instance_id()) and dd < e.radius * 1.2:
					continue                    # (its own fire is the glow sprite's job; the jet still rims it!)
				var k2 := (1.0 - maxf(0.0, dd - e.radius) / RIM_RANGE) * float(l[1])
				if k2 > best:
					best = k2
					toward = to / dd
					best_col = l[2]
			e.set_rim(toward, clampf(best, 0.0, 1.0) * RIM * fl0, best_col)
	for id in _burning_last:
		if now_burning.has(id):
			continue
		_ember_acc.erase("e%d" % id)
		var o := instance_from_id(id)
		if o == null or not is_instance_valid(o) or not (o is Enemy) or (o as Enemy).dead:
			var v: Array = _burning_last[id]
			var col: Array = _ember_cols[int(v[3])]
			var hh: float = v[4]
			_stamps.append([v[1], Vector2(hh * 0.34, hh * 0.1), 0.45, 1.0])
			for i in 16:
				embers.emit(v[0] + Vector2(_erng.randf_range(-0.25, 0.25) * hh, _erng.randf_range(-0.3, 0.3) * hh),
					Vector2(_erng.randf_range(-70, 70), -_erng.randf_range(60, 170)), _erng.randf_range(0.7, 1.6), _erng.randf_range(1.0, 2.6), -20.0, col[0], col[2])
			for i in 10:
				embers.emit(v[0], Vector2.from_angle(_erng.randf_range(-PI, 0.0)) * _erng.randf_range(150, 320), _erng.randf_range(0.25, 0.6), 1.0, 380.0, Color(1, 0.95, 0.8), col[1], true)
			for i in int(4.0 * PUFFS):                                                  # v0.9.19: a last gout of smoke
				_puff(v[0] + Vector2(_erng.randf_range(-0.3, 0.3) * hh, -hh * 0.2), Vector2(_erng.randf_range(-30, 30), -_erng.randf_range(30, 70)),
					_erng.randf_range(1.8, 2.8), _erng.randf_range(9.0, 14.0), int(v[3]))
	_burning_last = now_burning
	# blasts: a shower of sparks and a scorch ring
	for b in _bursts:
		if b.has("sparked"):
			continue
		b["sparked"] = true
		var col: Array = _ember_cols[int(b["slot"])]
		var rad: float = b["radius"]
		_stamps.append([b["pos"] + Vector2(0, 20), Vector2(rad * 0.8, rad * 0.28), 0.3, 0.8])
		for i in clampi(int(rad * 0.3), 12, 50):
			embers.emit(b["pos"], Vector2.from_angle(_erng.randf() * TAU) * _erng.randf_range(120, 420), _erng.randf_range(0.3, 0.8), 1.0, 320.0, Color(1, 0.95, 0.75), col[1], true)
		for i in int(clampf(rad * 0.08, 3.0, 8.0) * PUFFS):                              # v0.9.19: the blast's smoke ring
			var q := Vector2.from_angle(_erng.randf() * TAU)
			_puff(b["pos"] + q * rad * 0.4, q * _erng.randf_range(40, 90) + Vector2(0, -30), _erng.randf_range(1.5, 2.5), _erng.randf_range(8.0, 13.0), int(b["slot"]))
	# burning pools
	for a in run.effects.areas:
		var col: Array = _ember_cols[clampi(int(a["key"]), 0, SLOTS - 1)]
		var ar: float = a["radius"]
		for i in _owed("a%d" % int(a.get("id", 0)) if a.has("id") else "a", ar * 0.22, dt):
			var q := Vector2.from_angle(_erng.randf() * TAU) * sqrt(_erng.randf())
			embers.emit(a["pos"] + Vector2(q.x * ar * 0.85, q.y * ar * 0.4), Vector2(_erng.randf_range(-20, 20), -_erng.randf_range(30, 90)),
				_erng.randf_range(0.5, 1.3), _erng.randf_range(1.0, 2.2), -30.0, col[0], col[2])
		for i in _owed("pa%d" % int(a.get("id", 0)) if a.has("id") else "pa", ar * 0.035 * PUFFS, dt):   # v0.9.19: smoke off the pool
			var q := Vector2.from_angle(_erng.randf() * TAU) * sqrt(_erng.randf())
			_puff(a["pos"] + Vector2(q.x * ar * 0.8, q.y * ar * 0.35 - 6.0), Vector2(_erng.randf_range(-8, 8), -_erng.randf_range(15, 35)),
				_erng.randf_range(1.6, 2.6), _erng.randf_range(6.0, 11.0), clampi(int(a["key"]), 0, SLOTS - 1))
	# the jet: regime-distinct embers, sparks, falling fallout droplets, and smoke puffs
	if live and ft.firing:
		var slot := mini(ft.active, SLOTS - 1)
		var r: Dictionary = _recipes[slot]
		var reg := int(r.get("regime", 0))
		var col: Array = _ember_cols[slot]
		var mz := run.player.muzzle_position()
		var aim := run.player.aim_radians()
		var ring := ft.cone_deg >= 359.0
		var half := deg_to_rad(minf(ft.cone_deg, 150.0)) * 0.5
		var mass := clampf(float(r.get("mass", 0.0)), 0.0, 1.5)
		var crack := float(r.get("crackle", 0.0))
		var pops := float(r.get("pops", 0.0))
		var ember_rate := 80.0 if reg == 2 else (32.0 if reg == 4 else (52.0 if reg == 5 else 65.0))
		var ember_grav := 150.0 if reg == 5 else (110.0 if reg == 1 else (90.0 if reg == 2 else (-10.0 if reg == 3 else -65.0)))
		for i in _owed("jet", ember_rate * clampf(ft.range_px / BASE_RANGE, 0.6, 1.6), dt):
			var ang := _erng.randf() * TAU if ring else aim + _erng.randf_range(-half, half)
			var along := _erng.randf_range(0.12, 0.96) * ft.range_px
			var from := (run.player.position + Vector2(0, -50)) if ring else mz
			var up_v := _erng.randf_range(15, 55) if (reg == 5 or reg == 1) else -_erng.randf_range(65, 165)
			embers.emit(from + Vector2.from_angle(ang) * along + Vector2(0, -_erng.randf_range(0, 14)), Vector2.from_angle(ang) * _erng.randf_range(40, 190) + Vector2(0, up_v),
				_erng.randf_range(0.6, 1.45), _erng.randf_range(2.0, 3.2 if reg == 1 or reg == 5 else 2.6), ember_grav, col[0], col[2])
		var spark_rate := 85.0 if reg == 2 else (28.0 * (1.0 + 2.0 * crack + mass * 0.6 + pops))
		for i in _owed("spark", spark_rate, dt):
			var ang2 := _erng.randf() * TAU if ring else aim + _erng.randf_range(-half, half) * (0.45 if reg == 4 or reg == 2 else 0.78)
			var c0 := Color(0.85, 0.96, 1.0) if (crack > 0.0 or reg == 4) else Color(1.0, 0.97, 0.84)
			var sp_v := _erng.randf_range(520, 980) if (reg == 2 or reg == 4) else _erng.randf_range(340, 720)
			embers.emit(mz + Vector2.from_angle(ang2) * _erng.randf_range(4, 34), Vector2.from_angle(ang2) * sp_v,
				_erng.randf_range(0.12, 0.34), 1.0, 140.0 + 240.0 * mass / 1.5, c0, col[1], true)
		# Smoke puffs: rich on Grease (0) and Gel (1), moderate on Mist (6), minimal/none on clean Plasma (3) & Jet (4)
		var sm_a := float(r.get("smoke", [0, 0, 0, 0.35])[3])
		var puff_mult := 1.85 if reg == 0 else (1.15 if reg == 1 else (0.0 if (reg == 3 or reg == 4) else 0.55))
		for i in _owed("pjet", 7.5 * PUFFS * puff_mult * (0.4 + 0.8 * sm_a), dt):
			var ang4 := _erng.randf() * TAU if ring else aim + _erng.randf_range(-half, half) * 0.82
			var along4 := _erng.randf_range(0.58 if reg == 0 else 0.72, 1.06) * ft.range_px
			var from4 := (run.player.position + Vector2(0, -50)) if ring else mz
			_puff(from4 + Vector2.from_angle(ang4) * along4 + Vector2(0, -_erng.randf_range(0, 16)), Vector2.from_angle(ang4) * _erng.randf_range(25, 75) + Vector2(0, -_erng.randf_range(16, 42)),
				_erng.randf_range(1.4, 2.5), _erng.randf_range(8.0, 15.0 if reg == 0 else 12.0), slot)
		if pops > 0.0:
			for i in _owed("pop", 28.0 * pops, dt):
				var ang3 := aim + _erng.randf_range(-half, half)
				embers.emit(mz + Vector2.from_angle(ang3) * _erng.randf_range(0.18, 0.85) * ft.range_px,
					Vector2(_erng.randf_range(-110, 110), -_erng.randf_range(90, 220)), _erng.randf_range(0.35, 0.75), 2.0, 440.0, col[0], col[1])
	_scorch.set_shader_parameter("active_slot", mini(ft.active, SLOTS - 1))
	_scorch_stamp.queue_redraw()
	_scorch_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	# the light: flicker, and dim the arena a touch the more is burning
	var amount := (0.75 if ft.firing else 0.0) + 0.05 * now_burning.size() + 0.12 * run.effects.areas.size()
	_glow = move_toward(_glow, clampf(amount, 0.0, 1.0), dt * (2.5 if amount > _glow else 0.8))
	var t := _t
	var fl := 1.0 + 0.09 * sin(t * 23.0) + 0.06 * sin(t * 37.0 + 1.3) + 0.04 * sin(t * 61.0)
	_glow_mat.set_shader_parameter("flicker", fl)
	_light.set_shader_parameter("active_slot", mini(ft.active, SLOTS - 1))
	if _rc_scene:
		_rc_scene.set_shader_parameter("active_slot", mini(ft.active, SLOTS - 1))
		_rc_final.set_shader_parameter("flicker", fl)
		_rc_idle = 0.0 if amount > 0.0 or _glow > 0.0 else _rc_idle + dt
		_rc_final.set_shader_parameter("gain", RC_GAIN if _rc_idle < RC_IDLE_AFTER else 0.0)
	_light_add_mat.set_shader_parameter("strength", LIGHT_STRENGTH)
	_light_mul_mat.set_shader_parameter("dim", DIM_MAX * _glow)
	# one game pixel in screen UV (the screen is the window, scaled by the stretch)
	var sc := get_viewport().get_final_transform().get_scale()
	var win := Vector2(get_window().size) if get_window() else arena
	_haze_mat.set_shader_parameter("game_px_uv", sc / win.max(Vector2.ONE))


## Whole embers owed this frame at a rate (per second), keeping the fraction for next time.
func _owed(key: String, rate: float, dt: float) -> int:
	var acc: float = float(_ember_acc.get(key, 0.0)) + rate * dt
	var n := int(acc)
	_ember_acc[key] = acc - n
	return n


func _draw_stamps() -> void:
	for st in _stamps:
		_scorch_stamp.draw_set_transform(st[0], 0.0, st[1])
		_scorch_stamp.draw_circle(Vector2.ZERO, 1.0, Color(float(st[2]), float(st[3]), 0.0, 1.0))
	_scorch_stamp.draw_set_transform_matrix(Transform2D.IDENTITY)
	_stamps.clear()


func _feed(dt: float, ft: Flamethrower) -> void:
	var tanks: Array = ft.tanks
	var gatling := ft.mech("gatling") > 0.0
	var slots: Array = []
	if ft.firing and not tanks.is_empty():
		if gatling:
			for i in mini(SLOTS, tanks.size()):
				if float(ft.fuel[i]) >= 1.0 or i == ft.active:
					slots.append(i)
		else:
			slots.append(mini(ft.active, SLOTS - 1))
	var ring := ft.cone_deg >= 359.0
	var range_k := ft.range_px / BASE_RANGE
	var cone_k := clampf(ft.cone_deg / BASE_CONE, 0.3, 3.0)
	var stripe_slot := Vector4.ZERO
	var stripe_speed := Vector4.ONE * 100.0
	var stripe_half := Vector4.ONE * 0.1
	for k in slots.size():
		var r: Dictionary = _recipes[slots[k]]
		stripe_slot[k] = float(slots[k])
		stripe_speed[k] = float(r["speed"]) * range_k * (1.4 if ring else 1.0) / cell_px
		stripe_half[k] = minf(1.2, deg_to_rad(float(r["cone"])) * 0.5 * (1.0 if ring else cone_k))
	var mz_world := run.player.muzzle_position()
	var ring_c := _cell(run.player.position + Vector2(0, -50))
	var t := _t
	var wob := 0.25 * sin(TAU * 2.3 * t) + 0.15 * sin(TAU * 5.1 * t + 1.3)
	_fire_t = _fire_t + dt if not slots.is_empty() else 0.0
	# when the trigger goes down the jet shoots out as a column (so it doesn't punch a round
	# bubble into still air), then lets go and breaks up on its own
	var lead := 0.0
	if not ring and not slots.is_empty():
		var vmax := 0.0
		for k in slots.size():
			vmax = maxf(vmax, stripe_speed[k])
		var reach := ft.range_px * 0.55 / cell_px
		if _fire_t < 0.35:
			lead = minf(reach, vmax * _fire_t * 0.9)
		elif _fire_t < 0.6:
			lead = minf(reach, vmax * 0.35 * 0.9) * (1.0 - (_fire_t - 0.35) / 0.25)
	var puff := 1.0 + 0.12 * sin(TAU * 3.7 * t) + 0.06 * sin(TAU * 9.0 * t)
	var bursts := PackedVector4Array()
	var burst_slot := Vector4.ZERO
	for i in mini(4, _bursts.size()):
		var b: Dictionary = _bursts[i]
		var p: Vector2 = _cell(b["pos"])
		bursts.append(Vector4(p.x, p.y, float(b["radius"]) / cell_px, 1.0 - float(b["t"]) / BURST_LIFE))
		burst_slot[i] = float(b["slot"])
	while bursts.size() < 4:
		bursts.append(Vector4(-1000, -1000, 0, 0))
	# v0.6.9: the tongue fan for wide cones
	# fire-style study: 8 units a second (the Garden Hose) is 0, 128 (a T5 line on a strong pump) is 1
	# (a narrow cone keeps the single jet exactly as it was: the starter's look doesn't change)
	var flow_k := clampf(log(maxf(ft.flow, 1.0) / 8.0) / log(16.0), 0.0, 1.0) if FLOW_LOOK > 0.0 and STYLE >= 4 and not ring and ft.cone_deg >= FAN_FROM else 0.5
	var tg := tongue_setup(ft.cone_deg, float(_recipes[mini(ft.active, SLOTS - 1)]["cone"])) if tongues_on and not ring else {"n": 1, "span": 0.0, "half": 0.1}
	var r_on := 1.0 if _reset > 0 else 0.0
	_reset = maxi(0, _reset - 1)
	var common := {
		"dt": dt, "t": t, "reset": r_on, "firing": 1 if not slots.is_empty() else 0, "mode": 1 if ring else 0,
		"muzzle": _cell(mz_world), "aim": run.player.aim_radians(), "ring_c": ring_c,
		"ring_r0": 64.0 / cell_px, "lead": lead,
		"tongues": int(tg["n"]), "tongue_span": float(tg["span"]), "tongue_half": float(tg["half"]),
		"flow_k": flow_k, "braid_feed": 1 if BRAID == 1 else 0,
		"fan": 1 if FAN and STYLE != 1 and tongues_on and not ring and ft.cone_deg >= FAN_FROM else 0, "fan_style": 3 if STYLE == 5 or STYLE == 7 else STYLE, "fan_half": deg_to_rad(minf(ft.cone_deg, 150.0)) * 0.5,
		"steer_len": ft.range_px * (0.38 if STYLE == 1 else STEER_FRAC) / cell_px, "steer_mix": STEER_MIX, "tongue_feed": ft.range_px * (0.05 if STYLE == 1 else FEED_FRAC) / cell_px,
		"reach_cells": ft.range_px * REACH_CUT / cell_px if tongues_on and not ring else 0.0, "reach_cool": REACH_COOL, "nozzle_r": maxf(1.1, 4.4 / cell_px), "wob": wob, "puff": puff,
		"n_stripes": maxi(1, slots.size()), "stripe_slot": stripe_slot, "stripe_speed": stripe_speed,
		"stripe_half": stripe_half, "bursts": bursts, "n_bursts": mini(4, _bursts.size()), "burst_slot": burst_slot,
		"combust": 1.0 if ultra else 0.0, "burn_rate": BURN_RATE, "ignite_lo": IGNITE.x, "ignite_hi": IGNITE.y,
		"regime4": _slot_vec("regime"), "burn_rate4": _slot_vec("burn_rate", BURN_RATE / 5.0),
	}
	for m in _all_mats():
		for k in common:
			m.set_shader_parameter(k, common[k])
	if _detail:
		# the two layers of carried detail start over in turn, half a turn apart; each is shown most at the
		# middle of its run and not at all as it starts over
		var ph := t / DETAIL_SECS
		var half := int(floor(ph * 2.0))
		var begin := Vector2.ZERO
		if half != _detail_seen:
			_detail_seen = half
			if half % 2 == 0:
				begin.x = 1.0
			else:
				begin.y = 1.0
		_detail.set_shader_parameter("begin", begin)
		var fa := fposmod(ph, 1.0)
		var wa := 1.0 - absf(2.0 * fa - 1.0)
		_render_mat.set_shader_parameter("ride_w", Vector2(wa, 1.0 - wa))
	# a tank swap: once the new fuel lights, its front runs out at the jet's speed; the old fuel's reaction shows where it is overrun
	if _swap_seen != ft.active and not gatling:
		if _swap_seen >= 0:
			_swap_old = mini(_swap_seen, SLOTS - 1)
			_front_r = -1.0
		_swap_seen = ft.active
	if _swap_old >= 0 and STYLE >= 4:
		if _front_r < 0.0 and not slots.is_empty():
			_front_r = 0.0
			_react_t = 0.0
			add_burst(mz_world + Vector2.from_angle(run.player.aim_radians()) * 26.0, 24.0, mini(ft.active, SLOTS - 1))
		elif _front_r >= 0.0:
			_front_r += stripe_speed[0] * 0.8 * dt
			_react_t += dt
			if _front_r > ft.range_px * 1.25 / cell_px:
				_swap_old = -1
				_front_r = -1.0
	var reach_c := ft.range_px / cell_px
	_render_mat.set_shader_parameter("front_r", _front_r if _swap_old >= 0 else -1.0)
	_render_mat.set_shader_parameter("front_gain", clampf(1.3 - _front_r / maxf(reach_c, 1.0), 0.0, 1.0) if _front_r >= 0.0 else 0.0)
	_render_mat.set_shader_parameter("react_t", _react_t)
	if _swap_old >= 0:
		var of: String = String(run.lo["tanks"][_swap_old].get("fuel", "")) if _swap_old < run.lo["tanks"].size() else ""
		_render_mat.set_shader_parameter("react_kind", int(REACT_KIND.get(String(RunReactions.OF_FUEL.get(of, "")), 3)))
		var rc := _slot_color(_swap_old)
		_render_mat.set_shader_parameter("react_col", Vector3(rc.r, rc.g, rc.b))
		_render_mat.set_shader_parameter("old_slot", _swap_old)
	var rx := PackedVector4Array()
	var rxk := PackedFloat32Array()
	var rxc := PackedVector3Array()
	for q in RX_MAX:
		if q < _rx.size() and STYLE >= 4:
			var e: Dictionary = _rx[q]
			e["t"] = float(e["t"]) + dt
			var pp: Vector2 = _cell(e["pos"])
			rx.append(Vector4(pp.x, pp.y, float(e["r"]) / cell_px, minf(1.0, float(e["t"]) / RX_LIFE)))
			rxk.append(float(e["kind"]))
			var cc: Color = e["col"]
			rxc.append(Vector3(cc.r, cc.g, cc.b))
		else:
			rx.append(Vector4(-1000, -1000, 0, 1))
			rxk.append(0.0)
			rxc.append(Vector3.ONE)
	_rx = _rx.filter(func(e): return float(e["t"]) < RX_LIFE)
	_render_mat.set_shader_parameter("rx", rx)
	_render_mat.set_shader_parameter("rx_kind", rxk)
	_render_mat.set_shader_parameter("rx_col", rxc)
	_render_mat.set_shader_parameter("gout", 1.0 if STYLE == 5 or STYLE == 7 else 0.0)
	_render_mat.set_shader_parameter("sim_t", t)
	_render_mat.set_shader_parameter("lick", (1.0 if STYLE == 4 or STYLE == 5 or STYLE == 7 else (2.0 if STYLE == 6 else 0.0)) if not ring and ft.cone_deg >= FAN_FROM else 0.0)
	_render_mat.set_shader_parameter("flow_k", flow_k)
	_render_mat.set_shader_parameter("lane_fuel", 1.0 if BRAID > 0 and slots.size() > 1 else 0.0)        # BRAID 2 = woven by the renderer only (the sim sprays wedges, as today)
	# the aim a moment ago (fire at the end of the range left the gun about half a second back)
	var aim_now := run.player.aim_radians()
	_aim_hist.push_front([t, aim_now])
	while _aim_hist.size() > 2 and t - float(_aim_hist[_aim_hist.size() - 1][0]) > 0.9:
		_aim_hist.pop_back()
	var lag4 := Vector4.ZERO
	for q in 4:
		var back := 0.5 * float(q + 1) / 3.0
		for hh in _aim_hist:
			lag4[q] = angle_difference(float(hh[1]), aim_now)
			if t - float(hh[0]) >= back:
				break
	_render_mat.set_shader_parameter("lick_lag", lag4)
	_render_mat.set_shader_parameter("lane_n", maxi(1, slots.size()))
	_render_mat.set_shader_parameter("lane_slots", stripe_slot)
	_render_mat.set_shader_parameter("lick_reach", ft.range_px / cell_px)
	if STYLE >= 4:
		# (the licks are drawn about the nozzle on every LIVE quality, not only ULTRA, which sets these for its torch)
		_render_mat.set_shader_parameter("torch_pos", _cell(mz_world))
		_render_mat.set_shader_parameter("torch_dir", Vector2.from_angle(run.player.aim_radians()))
	_render_mat.set_shader_parameter("lick_half", deg_to_rad(minf(ft.cone_deg, 150.0)) * 0.5)
	var active := mini(ft.active, SLOTS - 1)
	_adv.set_shader_parameter("active_slot", active)
	_adv.set_shader_parameter("buoy4", _slot_vec("buoy", 1.0 / cell_px))
	_adv.set_shader_parameter("weight4", _slot_vec("weight", 1.0 / cell_px))
	_adv.set_shader_parameter("vort4", _slot_vec("vort", 2.0 / cell_px))
	_adv.set_shader_parameter("noise4", _slot_vec("noise", 8.0 / cell_px))
	_adv.set_shader_parameter("drag4", _slot_vec("drag"))
	_adv.set_shader_parameter("pops4", _slot_vec("pops"))
	_dye.set_shader_parameter("active_slot", active)
	_dye.set_shader_parameter("ground_drop", (run.player.position.y - mz_world.y) / cell_px)
	_dye.set_shader_parameter("cool4", _slot_vec("cool"))
	_dye.set_shader_parameter("soot4", _slot_vec("soot"))
	_dye.set_shader_parameter("smoke_fade4", _slot_vec("smoke_decay"))
	_dye.set_shader_parameter("liquid_fade4", _slot_vec("mass_decay"))
	_dye.set_shader_parameter("liquid_burn4", _slot_vec("mass_burn"))
	_dye.set_shader_parameter("fall4", _slot_vec("fall", 1.0 / cell_px))
	_dye.set_shader_parameter("pops4", _slot_vec("pops"))
	_dye.set_shader_parameter("linger4", _slot_vec("linger", LINGER / 2.5))
	_dye.set_shader_parameter("cohesion4", _slot_vec("cohesion"))
	var blob := Vector4.ZERO
	for s in SLOTS:
		blob[s] = _blob(_recipes[s], t)
	_dye.set_shader_parameter("blob4", blob)
	_dye.set_shader_parameter("pilot", PILOT)
	_dye.set_shader_parameter("heat_gain", HEAT_GAIN)
	if _fuel:
		var rich := Vector4.ONE
		for i in SLOTS:
			var reg_i := int(_recipes[i].get("regime", 0))
			rich[i] = 0.92 if reg_i == 4 else (0.52 if (reg_i == 1 or reg_i == 5) else clampf(1.02 - 0.35 * float(_recipes[i].get("mass", 0.0)), 0.45, 0.92))
		_fuel.set_shader_parameter("active_slot", active)
		_fuel.set_shader_parameter("rich4", rich)
		_fuel.set_shader_parameter("vapour_fade4", _slot_vec("vapour_fade", VAPOUR_FADE / 2.5))
	_render_mat.set_shader_parameter("active_slot", active)
	# v0.9.15: the torch root follows the nozzle (off between bursts and on ring nozzles)
	if ultra:
		var on := ft.firing and ft.cone_deg < 359.0
		_render_mat.set_shader_parameter("torch_len", (TORCH_LEN_FRAC * ft.range_px / cell_px) if on else 0.0)
		if on:
			_render_mat.set_shader_parameter("torch_pos", _cell(run.player.muzzle_position()))
			_render_mat.set_shader_parameter("torch_dir", Vector2.from_angle(run.player.aim_radians()))
			_render_mat.set_shader_parameter("torch_half", deg_to_rad(maxf(TORCH_HALF_DEG, ft.cone_deg * 0.25)))
		# v0.9.19: the flame core: as long as CORE_LEN_FRAC of the range (shorter for wide cones, which fan into
		# tongues sooner), as wide as the cone, capped so a fan nozzle keeps a torch at its root
		var core_on := on and CORE_GAIN > 0.0
		_render_mat.set_shader_parameter("core_len", (CORE_LEN_FRAC * (0.7 + 0.6 * flow_k) * ft.range_px / cell_px * clampf(30.0 / maxf(ft.cone_deg, 1.0), 0.7 if FAN else 0.55, 1.0)) if core_on else 0.0)
		if core_on:
			_render_mat.set_shader_parameter("core_half", deg_to_rad(clampf(ft.cone_deg * 0.5, 5.0, (60.0 if FAN else 32.0) if STYLE < 4 else 13.0)))
			_render_mat.set_shader_parameter("core_gain", CORE_GAIN)


## v0.9.19 (E3): one smoke puff in a fuel's smoke colour (nothing without the puff layer).
func _puff(at: Vector2, vel: Vector2, life: float, size: float, slot: int) -> void:
	if puffs == null or _smoke_cols.size() <= slot or _smoke_cols[slot] == null:
		return
	var c: Color = _smoke_cols[slot]
	puffs.emit(at, vel, life * 1.2, size * 1.5, c.lerp(Color(0.46, 0.42, 0.4), 0.45))     # (greyer and lighter than the wash)


## v0.9.19 (E5): the splash where the cone first touches a mutant: a dozen sparks off the point of impact,
## most back toward the gun and to the sides (the fuel's own colours), and a few embers that fall.
func impact_sparks(at: Vector2, dir: Vector2, slot: int, height: float) -> void:
	if embers == null or _ember_cols.size() < SLOTS:
		return
	var col: Array = _ember_cols[clampi(slot, 0, SLOTS - 1)]
	var back := -dir
	var n := 10 + int(height / 30.0)
	for i in n:
		var ang := back.angle() + _erng.randf_range(-1.3, 1.3)
		var sp := _erng.randf_range(90.0, 260.0)
		embers.emit(at + Vector2(_erng.randf_range(-4, 4), _erng.randf_range(-6, 6)), Vector2.from_angle(ang) * sp,
			_erng.randf_range(0.18, 0.45), _erng.randf_range(1.0, 2.0), 260.0, col[0], col[1], true)
	for i in 3:
		embers.emit(at, Vector2(_erng.randf_range(-40, 40), -_erng.randf_range(30, 90)), _erng.randf_range(0.5, 1.1), _erng.randf_range(1.4, 2.4), -20.0, col[1], col[2])


## v0.6.9: how many tongues a cone fires and how they fan: n, span (the outer tongues' angle
## off the aim, radians) and half (each tongue's spread). A fuel's own fire spread (24 = an
## ordinary flame) makes its tongues fatter or thinner.
static func tongue_setup(cone_deg: float, fuel_spread := 24.0) -> Dictionary:
	if cone_deg < TONGUE_FROM:
		return {"n": 1, "span": 0.0, "half": 0.1}
	var n := clampi(roundi(cone_deg / TONGUE_DEG), 2, 5)
	var half := deg_to_rad(minf(cone_deg, 150.0)) * 0.5
	if STYLE == 1:                       # braided jets: one thin tongue per 11 degrees, up to nine
		n = clampi(roundi(cone_deg / 16.0), 3, 7)
		var sl := half / n
		return {"n": n, "span": half - sl, "half": sl * 0.34 * clampf(fuel_spread / 24.0, 0.5, 1.3)}
	var slice := half / n
	return {"n": n, "span": half - slice, "half": slice * TONGUE_FILL * clampf(fuel_spread / 24.0, 0.5, 1.3)}


## Mutants, burning halos and pools, drawn in world pixels into the mask.
func _draw_mask() -> void:
	var n := _mask_draw
	for a in run.effects.areas:
		var slot := clampi(int(a["key"]), 0, SLOTS - 1)
		_ellipse(n, a["pos"], Vector2(float(a["radius"]) * 0.9, float(a["radius"]) * 0.45), Color(0, 0, 1, (slot + 0.5) / SLOTS))
	var bodies: Array = []
	for e in run.enemies:
		if e.dead:
			continue
		var h := e.height
		var c := e.position + Vector2(0, -h * 0.47)
		var bv := burn_view(e)
		var sa := (bv.y + 0.5) / SLOTS
		if bv.x > 0.02:
			_ellipse(n, c + Vector2(0, -h * 0.06), Vector2(h * 0.24, h * 0.46), Color(0, bv.x, 0, sa))
		bodies.append([c, Vector2(h * 0.17, h * 0.38), Color(1, bv.x, 0, sa)])
	# the pig: fire and smoke flow round him instead of sitting on him
	if run.player != null and run.player.alive:
		bodies.append([run.player.position + Vector2(0, -62), Vector2(30, 58), Color(1, 0, 0, 0.125)])
	for b in bodies:
		_ellipse(n, b[0], b[1], b[2])
	n.draw_set_transform_matrix(Transform2D.IDENTITY)


## v0.9.83: what casts a shadow in the fire's light: each living mutant's body, an upright ellipse (a flat
## footprint at the feet was tried first and cast almost nothing). The pig and the truck cast none.
func _draw_occ() -> void:
	for e in run.enemies:
		if e.dead:
			continue
		_ellipse(_occ_draw, e.position + Vector2(0, -e.height * 0.42), Vector2(e.height * 0.17, e.height * 0.4), Color.WHITE)
	_occ_draw.draw_set_transform_matrix(Transform2D.IDENTITY)


## v0.10.2: draws exact animated enemy silhouettes (plus the pig) into _vis_vp so fire_render.gdshader
## parts the flame around them instead of obscuring their pixel art.
func _draw_vis() -> void:
	for e in run.enemies:
		if not e.dead:
			e.draw_silhouette(_vis_draw)
	if run.player != null and run.player.alive:
		_ellipse(_vis_draw, run.player.position + Vector2(0, -45), Vector2(20, 44), Color.WHITE)
	_vis_draw.draw_set_transform_matrix(Transform2D.IDENTITY)


## v0.9.83: the air, read back small for the embers (the picture drawn last frame, so the graphics chip has
## finished it). Every EMBER_EVERY frames; the embers keep the last one in between.
func _read_air() -> void:
	if _ember_vp == null or embers == null or DisplayServer.get_name() == "headless":
		return
	_ember_n += 1
	if _ember_n % maxi(1, EMBER_EVERY) != 0 or embers.count == 0:
		return
	var img := _ember_vp.get_texture().get_image()
	if img == null or img.is_empty():
		return
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	embers.set_air(img.get_data(), img.get_width(), img.get_height(), EMBER_CELLS * cell_px, oy, EMBER_VMAX * 2.0 * cell_px / 255.0, EMBER_RIDE)


func _ellipse(n: Node2D, c: Vector2, r: Vector2, col: Color) -> void:
	n.draw_set_transform(c, 0.0, r)
	n.draw_circle(Vector2.ZERO, 1.0, col)


## LIVE ULTRA or HIGH that can't keep up drops a step (ULTRA to HIGH, HIGH to LOW) once a run,
## and remembers it.
func _check_speed(dt: float, ft: Flamethrower) -> void:
	if _fps_checked or quality < 2 or not ft.firing or not auto_quality or Engine.get_write_movie_path() != "":
		return
	_fps_t += dt
	_fps_frames += 1
	if _fps_t < 4.0:
		return
	_fps_checked = true
	var fps := Engine.get_frames_per_second()
	if fps > 0.0 and fps < Settings.slow_fps():      # v0.7.6: 48, or 80% of a lower frame limit
		step_down()


## One step down (ULTRA to HIGH, HIGH to LOW), rebuilt at once and remembered in Settings.
func step_down() -> void:
	if quality <= 1:
		return
	quality -= 1
	ultra = quality >= 3
	cell_px = 2.0 if quality >= 2 else 4.0
	grid = Vector2i(int(arena.x / cell_px), int(arena.y / cell_px))
	embers = null                        # (freed with the other layers by _build)
	puffs = null
	_build()
	Settings.set_value("fire_quality", quality)
	run.hud.banner("FIRE EFFECTS: %s (SEE SETTINGS)" % ("LIVE HIGH" if quality == 2 else "LIVE LOW"), UITheme.ACCENT, 2.0)
