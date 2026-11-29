class_name FireSim
extends Node2D
## FireSim 2.0: Clean-slate 2x2 Crunch-Ink fluid fire, obstacle-wake & shield-bow-shock solver,
## integrated fuel-vapour combustion, 3:1 perspective road-plane ground simulation (with footstep
## splashes & crisp 1-cell hazard rims), and 4-cascade Radiance Cascades bounce lighting.
## Purely visual: damage, burn stacks and pools come from RunController's cone and rules.

const ARENA := Vector2(1280, 720)
const ARENA_MAX := Vector2(2304, 960)
var arena := ARENA
var oy := 0.0

const SLOTS := 4
const BASE_RANGE := 500.0
const BASE_CONE := 24.0
const BURST_LIFE := 0.16
const SLEEP_AFTER := 5.0

static var auto_quality := true
static var tongues_on := true
const FAN_FROM := 30.0
const TONGUE_FROM := 30.0
const TONGUE_DEG := 20.0
static var TONGUE_FILL := 0.30
static var FEED_FRAC := 0.46
static var STEER_FRAC := 0.92
static var STEER_MIX := 0.46
static var REACH_CUT := 0.98
static var REACH_COOL := 18.0

# Combustion, Crunch-Ink render, and Radiance Cascade lighting parameters
const LIGHT_PX := 8.0
static var BURN_RATE := 5.0
static var IGNITE := Vector2(0.10, 0.40)
static var PILOT := 0.62
static var HEAT_GAIN := 0.55
static var VAPOUR_FADE := 2.5
static var LINGER := 2.5
static var LIGHT_STRENGTH := 0.56
static var DIM_MAX := 0.16
static var TORCH_LEN_FRAC := 0.18
static var TORCH_HALF_DEG := 11.0
static var TONE := 1.0
static var SMOKE_LIT := 1.2
static var SMOKE_DARK := 0.70
static var LIGHT_GAIN := 4.8
static var RIDE := 1.0
static var DETAIL_SECS := 1.1
static var RELIEF := 1.0
static var SHARP := 0.70
static var SHADOW := 0.85
static var FAR_LIGHT := 0.90
static var FAR_PX := 240.0
static var EMBER_RIDE := 5.0
static var RC := 1
const RC_PX := 4.0
static var RC_CASCADES := 4
static var RC_T0 := 1.5
const RC_STEPS := [2, 4, 8, 16, 16, 16]
static var RC_GAIN := 0.25
static var RC_IDLE_AFTER := 3.0
static var RC_EVERY_FROM := 2
static var RC_FADE := 40.0
static var EMBER_EVERY := 3
const EMBER_VMAX := 1000.0
const EMBER_CELLS := 8
static var HALF_VORT := 1.8
static var CORE_LEN_FRAC := 0.32
static var CORE_GAIN := 0.90
static var PUFFS := 1.0
static var SOOT := 0.55
static var RIM := 1.0
static var ENEMY_VEIL := 0.18
const RIM_RANGE := 150.0

# Impulses & Reactions
const RX_LIFE := 1.25
const RX_SIZE := 2.2
const RX_MAX := 8
const REACT_KIND := {
	"spatter": 1, "breach": 7, "hot_oil": 9, "jolt": 2, "burnoff": 3,
	"flashover": 4, "fallout": 5, "tar": 6, "inferno": 10, "shock": 8, "arc": 2,
}
const REACTION_RADIUS := {
	"spatter": 26.0, "breach": 34.0, "jolt": 30.0, "burnoff": 58.0, "flashover": 64.0, "fallout": 30.0,
	"hot_oil": 30.0, "shock": 60.0, "inferno": 72.0, "tar": 40.0, "arc": 34.0,
}
const REACT_IMPULSE_KIND := {
	"spatter": 0, "breach": 2, "jolt": 3, "burnoff": 2, "flashover": 0, "fallout": 4,
	"hot_oil": 0, "shock": 3, "inferno": 0, "tar": 5, "arc": 3,
}

# Runtime state
var run: RunController
var quality := 3                       # 3 = LIVE ULTRA, 2 = LIVE HIGH, 1 = LIVE LOW
var ultra := false
var flow_step := 1                     # 1 on ULTRA/LOW, 2 on HIGH (quarter-cost Jacobi pressure solve)
var cell_px := 2.0
var grid := Vector2i(640, 360)
var asleep := false

# Clean-slate FireSim 2.0 SubViewports & Materials
var _vis_vp: SubViewport               # Unified Obstacle, Sprite Normal, Shield Bow-Shock & Burn-Halo pass (_obs_vp)
var _obs_vp: SubViewport               # Alias to _vis_vp
var _vis_draw: Node2D
var _obs_mat: ShaderMaterial
var _impulse_vp: SubViewport           # World velocity/heat/droplet impulse buffer
var _impulse_draw: Node2D
var _impulse_mat: ShaderMaterial
var _quad_tex: ImageTexture            # 2x2 white texture so draw_texture_rect supplies [0..1] UVs to stamp shaders

var _flow_vp: SubViewport
var _dye_vp: SubViewport               # Unified Airborne Heat/Smoke/Droplets/Vapour pass (_air_vp)
var _tint_vp: SubViewport              # Un-normalized per-slot fuel concentration pass
var _detail_vp: SubViewport
var _hat_vp: SubViewport
var _adv: ShaderMaterial
var _div: ShaderMaterial
var _jac: ShaderMaterial
var _grad: ShaderMaterial
var _dye: ShaderMaterial
var _tint: ShaderMaterial
var _detail: ShaderMaterial
var _hat: ShaderMaterial

var _scorch_vp: SubViewport            # Unified 3:1 Road-Plane Ground Sim (_ground_vp, active on LOW/HIGH/ULTRA)
var _scorch: ShaderMaterial
var _scorch_stamp: Node2D
var _ground_stamp_mat: ShaderMaterial
var _scorch_view: TextureRect
var _scorch_view_mat: ShaderMaterial

var _render: TextureRect
var _render_mat: ShaderMaterial

# Bounce Lighting, Radiance Cascades, Haze & Particles
var _light_vp: SubViewport
var _light: ShaderMaterial
var _glow_vp: SubViewport
var _glow2_vp: SubViewport
var _glow_mat: ShaderMaterial
var _rc_vps: Array = []
var _rc_scene: ShaderMaterial
var _rc_final: ShaderMaterial
var _rc_frame := 0
var _rc_queued: Array = []
var _rc_idle := 0.0
var _rc_cleared := false
var _light_mul: TextureRect
var _light_add: TextureRect
var _light_mul_mat: ShaderMaterial
var _light_add_mat: ShaderMaterial
var _ember_vp: SubViewport
var _ember_n := 0
var _haze_copy: BackBufferCopy
var _haze: ColorRect
var _haze_mat: ShaderMaterial
var embers: FireEmbers
var puffs: FirePuffs

var _recipes: Array = []
var _smoke_cols: Array = []
var _ember_cols: Array = []
var _fuel_fx: Array = []
var _bursts: Array = []                # {pos, radius, t, slot}
var _impulses: Array = []              # {pos, radius, kind, angle, vel, heat, slot, t, dur}
var _rx: Array = []                    # {pos, r, t, kind, col}
var _stamps: Array = []                # [world_pos, radii, char, coal, slot, wetness]
var _footprints: Array = []            # {pos, radii, slot, t, dur}
var _step_cd := {}                     # mutant instance_id -> [cooldown, side_sign, wet_left, wet_slot]
var _burning_last := {}
var _aim_hist: Array = []
var _swap_old := -1
var _swap_seen := -1
var _front_r := -1.0
var _react_t := 9.0
var _swap_imp_cd := 0.0
var stream_profile := Vector4.ZERO     # Stage 2: x = Lance, y = Mist, z = Cryo, w = Redline
var _pulses: Array = []                # Stage 2: {r, aim, half, pow, speed, reach}
var _was_firing := false
var _pulse_cd := 0.0
var _last_rx_pop_t := -99.0            # Stage 3: `< 0.35 s` crowd-cascade anti-clutter throttle timestamp
var last_rx_throttle := 1.0            # Telemetry for tests (`1.0` primary, `0.45` throttled repeat)
var _detail_seen := -1
var _reset := 2
var _idle := 0.0
var _t := 0.0
var _fps_t := 0.0
var _fps_frames := 0
var _fps_checked := false
var _fire_t := 0.0
var _glow := 0.0
var _ember_acc := {}
var _erng := RandomNumberGenerator.new()


func _cell(p: Vector2) -> Vector2:
	return Vector2(p.x, p.y + oy) / cell_px


static func arena_for(view: Vector2) -> Vector2:
	var a := view.clamp(ARENA, ARENA_MAX)
	return Vector2(ceilf(a.x / 8.0) * 8.0, ceilf(a.y / 8.0) * 8.0)


static func rc_reach() -> float:
	return RC_T0 * (pow(4.0, RC_CASCADES) - 1.0) / 3.0 * RC_PX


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


static func tongue_setup(cone_deg: float, fuel_spread := 24.0) -> Dictionary:
	if cone_deg < TONGUE_FROM:
		return {"n": 1, "span": 0.0, "half": 0.1}
	var n := clampi(roundi(cone_deg / TONGUE_DEG), 2, 5)
	var half := deg_to_rad(minf(cone_deg, 150.0)) * 0.5
	var slice := half / n
	return {"n": n, "span": half - slice, "half": slice * TONGUE_FILL * clampf(fuel_spread / 24.0, 0.5, 1.3)}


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
	var qimg := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	qimg.fill(Color.WHITE)
	_quad_tex = ImageTexture.create_from_image(qimg)
	reload_recipes()
	_build()
	run.player.thrower.vented.connect(func(_spent: float, radius: float):
		var origin := run.player.position + Vector2(0, -50)
		add_burst(origin, radius, run.player.thrower.active)
		add_impulse(origin, radius * 1.15, 0, 0.0, 1.25, 1.15, run.player.thrower.active, 0.22))
	if quality >= 2:
		for g in [false, true]:
			var fx := FuelFx.new()
			fx.name = "FuelFxGlow" if g else "FuelFxSmoke"
			fx.setup(run, self, g)
			fx.z_as_relative = false
			fx.z_index = 7
			run.add_child.call_deferred(fx)
			_fuel_fx.append(fx)


## Re-reads mounted tank recipes (used on _ready and by fire_sandbox when live-swapping fuels).
func reload_recipes() -> void:
	_recipes.clear()
	_ember_cols.clear()
	var tanks: Array = run.player.thrower.tanks
	for i in SLOTS:
		var fid := str(tanks[i]["fuel"]) if i < tanks.size() else ""
		_recipes.append(recipe(fid))
	for i in SLOTS:
		var pal: Array = _recipes[i]["palette"]
		var n := pal.size()
		_ember_cols.append([Color(str(pal[n - 1])), Color(str(pal[clampi(n - 2, 0, n - 1)])), Color(str(pal[clampi(n - 3, 0, n - 1)]))])
	if _render_mat != null:
		_apply_looks()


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


func add_impulse(world_pos: Vector2, radius: float, kind := 0, angle := 0.0, vel_str := 1.0, heat_str := 1.0, slot := 0, dur := 0.16) -> void:
	_impulses.append({
		"pos": world_pos, "radius": maxf(12.0, radius), "kind": clampi(kind, 0, 6),
		"angle": angle, "vel": vel_str, "heat": heat_str, "slot": clampi(slot, 0, SLOTS - 1),
		"t": 0.0, "dur": maxf(0.04, dur),
	})
	if _impulses.size() > 36:
		_impulses.pop_front()


func add_burst(world_pos: Vector2, radius: float, slot: int) -> void:
	var sl := clampi(slot, 0, SLOTS - 1)
	_bursts.append({"pos": world_pos, "radius": radius, "t": 0.0, "slot": sl})
	add_impulse(world_pos, radius * 1.1, 0, 0.0, 1.0, 1.0, sl, BURST_LIFE)


## Stage 2: Computes live stream personality weights (x=Lance, y=Mist, z=Cryo, w=Redline) while Fuel keeps Material & Palette.
func compute_stream_profile(ft: Flamethrower) -> Vector4:
	if ft == null:
		return Vector4.ZERO
	var t5: Dictionary = run.lo.get("t5fx", {}) if run != null else {}
	# 1. Lance / Sniper focal needle & tip-sear (Rusty Bell is 24 deg; Lance T1..T4 are 9.6..18.4 deg!)
	var lance := clampf((23.5 - ft.cone_deg) / 5.0, 0.0, 1.0)
	var nz_it := GameState.find_item(int(GameState.equipped.get("nozzle", 0)))
	if not nz_it.is_empty() and String(ItemDB.part_def(String(nz_it.get("base", ""))).get("lane", "")) == "lance":
		lance = 1.0
	if ft.mech("far_bonus") > 0.0 or float(t5.get("sear", 0.0)) > 0.0 or float(t5.get("far", 0.0)) > 0.0:
		lance = maxf(lance, 0.88)
	elif ft.mech("deadeye") > 0.0 or ft.mech("deadeye_pause") > 0.0:
		lance = maxf(lance, 0.58)
	# 2. Mist / Atomizer suspended aerosol cloud
	var mist := 0.95 if ft.mech("mist") > 0.0 else 0.0
	if ft.cone_deg >= 52.0 and ft.cone_deg < 359.0:
		mist = maxf(mist, clampf((ft.cone_deg - 52.0) / 36.0, 0.0, 0.72))
	# 3. Cryo / Endothermic frost-fire rim & ice crystals
	var cryo := 0.0
	if (run != null and run.set_rules != null and run.set_rules.on("fz_chill")) or ft.mech("wd_chill_fuel") > 0.0:
		cryo = 1.0
	elif ft.mech("chg_regen") > 0.0:
		cryo = 0.78
	elif ft.mech("chill") > 0.0:
		cryo = 0.62
	# 4. Redliner / Boiler overpressure roar
	var heat_share := ft.heat / maxf(1.0, ft.heat_cap)
	var boiler := ft.mech("hot_fuel") > 0.0 or ft.mech("heat_damage") > 0.0 or ft.mech("pressure_cooker") > 0.0 or ft.mech("fever") > 0.0
	var redline := 0.0
	if ft.cooker_open():
		redline = 1.0
	elif boiler:
		redline = clampf((heat_share - 0.55) / 0.35, 0.0, 1.0)
	else:
		redline = clampf((heat_share - 0.72) / 0.25, 0.0, 0.92)
	return Vector4(lance, mist, cryo, redline)


## Stage 2: Launches a travelling shock-pulse bow-wave down the active cone (Flashpoint, Capacitor, Last Call).
func launch_pulse(power := 1.0, speed_mult := 1.0) -> void:
	if run == null or run.player == null:
		return
	var ft: Flamethrower = run.player.thrower
	var aim_now := run.player.aim_radians()
	var mz := run.player.muzzle_position()
	var half_a := deg_to_rad(minf(ft.cone_deg, 150.0)) * 0.5
	var reach_c := maxf(80.0, ft.range_px / cell_px)
	_pulses.append({
		"r": 6.0, "aim": aim_now, "half": maxf(0.14, half_a),
		"pow": clampf(power, 0.2, 1.35),
		"speed": (860.0 * speed_mult) / cell_px,
		"reach": reach_c * 1.04,
	})
	while _pulses.size() > 4:
		_pulses.pop_front()
	add_impulse(mz + Vector2.from_angle(aim_now) * 44.0, maxf(34.0, ft.range_px * 0.14), 1, aim_now, 1.25 * power, 1.10 * power, mini(ft.active, SLOTS - 1), 0.14)


func reaction(world_pos: Vector2, id: String, slot: int, height: float, pair_id := "", fa := "", ka := -1) -> void:
	var sl := clampi(slot, 0, SLOTS - 1)
	var fb_str := String(run.lo["tanks"][sl].get("fuel", "")) if run and sl < run.lo["tanks"].size() else ""
	var fa_str := fa
	if fa_str == "" and ka >= 0 and run and ka < run.lo["tanks"].size():
		fa_str = String(run.lo["tanks"][ka].get("fuel", ""))
	var spec := ReactionVisualDB.pair_spec(pair_id if pair_id != "" else id, fa_str, fb_str, id)
	var col_b: Color = spec["col_b"]
	var col_a: Color = spec["col_a"] if fa_str != "" else col_b

	# Stage 3 Crowd-Cascade Throttle: 100% primary drama, 45% flash/particle scale on rapid `< 0.35 s` repeats!
	var throttled := (_t - _last_rx_pop_t) < ReactionVisualDB.CROWD_THROTTLE_WINDOW
	var scale_k := ReactionVisualDB.CROWD_THROTTLE_SCALE if throttled else 1.0
	_last_rx_pop_t = _t
	last_rx_throttle = scale_k

	var scale_h := clampf(height / 90.0, 0.8, 1.8)
	var base_r := float(spec["radius"]) * scale_h
	var imp_k := int(spec["imp_kind"])
	var aim_r := run.player.aim_radians() if run and run.player else 0.0
	var aim_vec := Vector2.from_angle(aim_r)
	# Full physical fluid motion is preserved even during crowd cascades!
	add_burst(world_pos, base_r * 0.85 * (0.75 + 0.25 * scale_k), sl)
	add_impulse(world_pos, base_r * 1.45, imp_k, aim_r, float(spec["imp_vel"]), float(spec["imp_heat"]) * (0.7 + 0.3 * scale_k), sl, 0.24)
	_stamps.append([world_pos + Vector2(0, height * 0.42), Vector2(base_r * 0.95, base_r * 0.34), 0.36 * scale_k, float(spec["scar_coal"]) * (0.65 + 0.35 * scale_k), sl, float(spec["scar_wet"])])
	if quality < 2:
		return
	_rx.append({
		"pos": world_pos, "r": base_r * RX_SIZE * (0.80 + 0.20 * scale_k), "t": 0.0,
		"kind": int(spec["rx_kind"]), "col": col_b, "col2": col_a, "dir": aim_vec, "scale": scale_k,
	})
	while _rx.size() > RX_MAX:
		_rx.pop_front()
	for fx in _fuel_fx:
		fx.reaction_pair(world_pos, spec, height, aim_vec, scale_k)


func reaction_link(from_pos: Vector2, to_pos: Vector2, id: String, slot: int, pair_id := "", fa := "") -> void:
	var sl := clampi(slot, 0, SLOTS - 1)
	var fb_str := String(run.lo["tanks"][sl].get("fuel", "")) if run and sl < run.lo["tanks"].size() else ""
	var spec := ReactionVisualDB.pair_spec(pair_id if pair_id != "" else id, fa, fb_str, id)
	var base_r := float(spec["radius"]) * 0.58
	add_impulse(to_pos, base_r * 1.15, int(spec["imp_kind"]), (to_pos - from_pos).angle(), 0.85, 0.78, sl, 0.16)
	if quality < 2:
		return
	var link_kind := String(spec["link"]) if pair_id != "" else id
	var col_a: Color = spec["col_a"]
	var col_b: Color = spec["col_b"]
	for fx in _fuel_fx:
		fx.reaction_link_spec(from_pos, to_pos, link_kind, col_a, col_b)


func _slot_color(slot: int) -> Color:
	var tanks: Array = run.lo["tanks"]
	return Color(tanks[slot]["color"]) if slot >= 0 and slot < tanks.size() else Color.WHITE


# ------------------------------------------------------------------ building FireSim 2.0
func _build() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	if is_instance_valid(_scorch_view):
		if _scorch_view.get_parent():
			_scorch_view.get_parent().remove_child(_scorch_view)
		_scorch_view.queue_free()
		_scorch_view = null
	_light = null
	_light_vp = null
	_glow_vp = null
	_glow2_vp = null
	_glow_mat = null
	_rc_vps.clear()
	_rc_scene = null
	_rc_final = null
	_detail = null
	_detail_vp = null
	_hat = null
	_hat_vp = null
	_ember_vp = null
	_haze_copy = null
	_haze = null
	_light_mul = null
	_light_add = null

	# 1. Unified Obstacle, Sprite Silhouette, Shield Bow-Shock & Burn-Halo Pass (_vis_vp / _obs_vp)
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
	_obs_mat = ShaderMaterial.new()
	_obs_mat.shader = load("res://shaders/fire/fire_obs_stamp.gdshader")
	_vis_draw.material = _obs_mat
	_vis_draw.draw.connect(_draw_obs)
	_vis_vp.add_child(_vis_draw)
	_obs_vp = _vis_vp

	# 2. World Impulse Pass (_impulse_vp)
	_impulse_vp = SubViewport.new()
	_impulse_vp.size = grid
	_impulse_vp.transparent_bg = true
	_impulse_vp.disable_3d = true
	_impulse_vp.use_hdr_2d = true
	_impulse_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	_impulse_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_impulse_vp)
	_impulse_vp.canvas_transform = Transform2D(Vector2(1.0 / cell_px, 0), Vector2(0, 1.0 / cell_px), Vector2(0, oy / cell_px))
	_impulse_draw = Node2D.new()
	_impulse_mat = ShaderMaterial.new()
	_impulse_mat.shader = load("res://shaders/fire/fire_impulse.gdshader")
	_impulse_mat.set_shader_parameter("imp_vmax", 260.0 / cell_px * 2.0)
	_impulse_draw.material = _impulse_mat
	_impulse_draw.draw.connect(_draw_impulses)
	_impulse_vp.add_child(_impulse_draw)

	# 3. Airborne Fluid & Integrated Vapour Combustion Passes
	flow_step = 2 if quality == 2 else 1
	_flow_vp = _sim_vp(grid / flow_step)
	if quality >= 2 and SHARP > 0.0:
		_hat_vp = _sim_vp()
	_dye_vp = _sim_vp()
	_tint_vp = _sim_vp()
	_adv = _pass(_flow_vp, "res://shaders/fire/fire_flow_advect.gdshader", false)
	_div = _pass(_flow_vp, "res://shaders/fire/fire_flow_div.gdshader", true)
	_jac = ShaderMaterial.new()
	_jac.shader = load("res://shaders/fire/fire_flow_jacobi.gdshader")
	for i in (16 if quality == 2 else 12):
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

	_adv.set_shader_parameter("dye_tex", _dye_vp.get_texture())
	_adv.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_adv.set_shader_parameter("imp_tex", _impulse_vp.get_texture())
	_dye.set_shader_parameter("flow_tex", _flow_vp.get_texture())
	_dye.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_dye.set_shader_parameter("imp_tex", _impulse_vp.get_texture())
	_tint.set_shader_parameter("flow_tex", _flow_vp.get_texture())
	for m in _all_mats():
		m.set_shader_parameter("grid", Vector2(grid))
		m.set_shader_parameter("cell_px", cell_px)
		m.set_shader_parameter("fs", float(flow_step))
		m.set_shader_parameter("mask_tex", _vis_vp.get_texture())
	_adv.set_shader_parameter("half_vort", HALF_VORT if flow_step > 1 else 1.0)

	# 4. Unified 3:1 Road-Plane Ground Simulation (active across LIVE LOW, HIGH, and ULTRA!)
	_build_ground_sim()

	# 5. Bounce Lighting & Radiance Cascades (HIGH gets fast bounce glow; ULTRA gets 4-cascade RC + shadows)
	if quality >= 2:
		_build_lighting()

	# 6. 2x2 Crunch-Ink Flame Renderer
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
	_render_mat.set_shader_parameter("detail", 1.0 if quality >= 2 else 0.0)
	_render_mat.set_shader_parameter("ride", RIDE if _detail else 0.0)
	_render_mat.set_shader_parameter("relief", (RELIEF if ultra else RELIEF * 0.5) if quality >= 2 else 0.0)
	if _detail:
		_render_mat.set_shader_parameter("ride_tex", _detail_vp.get_texture())
	_render_mat.set_shader_parameter("dye_lin", _dye_vp.get_texture())
	_render_mat.set_shader_parameter("tone", TONE if quality >= 2 else 0.35)
	_render_mat.set_shader_parameter("smoke_dark", SMOKE_DARK)
	_render_mat.set_shader_parameter("soot", SOOT)
	if _light_vp != null:
		_render_mat.set_shader_parameter("light_tex", _glow_tex())
		_render_mat.set_shader_parameter("smoke_lit", SMOKE_LIT)
	else:
		_render_mat.set_shader_parameter("smoke_lit", 0.0)

	# 7. Over-Flame Embers, Smoke Puffs & Heat Haze
	if quality >= 2:
		_build_over_fx()
	_reset = 2
	asleep = false


func _build_ground_sim() -> void:
	_scorch_vp = SubViewport.new()
	_scorch_vp.size = grid
	_scorch_vp.use_hdr_2d = true
	_scorch_vp.transparent_bg = true
	_scorch_vp.disable_3d = true
	_scorch_vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_scorch_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	_scorch_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_scorch_vp)
	var sr := ColorRect.new()
	sr.size = Vector2(grid)
	_scorch = ShaderMaterial.new()
	_scorch.shader = load("res://shaders/fire/fire_scorch.gdshader")
	_scorch.set_shader_parameter("dye_tex", _dye_vp.get_texture())
	_scorch.set_shader_parameter("mask_tex", _vis_vp.get_texture())
	_scorch.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_scorch.set_shader_parameter("grid", Vector2(grid))
	_scorch.set_shader_parameter("cell_px", cell_px)
	sr.material = _scorch
	_scorch_vp.add_child(sr)

	var bcopy := BackBufferCopy.new()
	bcopy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_scorch_vp.add_child(bcopy)
	_scorch_stamp = Node2D.new()
	_scorch_stamp.scale = Vector2.ONE / cell_px
	_scorch_stamp.position = Vector2(0, oy / cell_px)
	_ground_stamp_mat = ShaderMaterial.new()
	_ground_stamp_mat.shader = load("res://shaders/fire/fire_ground_stamp.gdshader")
	_ground_stamp_mat.set_shader_parameter("grid", Vector2(grid))
	_scorch_stamp.material = _ground_stamp_mat
	_scorch_stamp.draw.connect(_draw_ground_stamps)
	_scorch_vp.add_child(_scorch_stamp)

	_scorch_view_mat = ShaderMaterial.new()
	_scorch_view_mat.shader = load("res://shaders/fire/fire_scorch_view.gdshader")
	_scorch_view_mat.set_shader_parameter("grid", Vector2(grid))
	_scorch_view = _layer(_scorch_vp.get_texture(), _scorch_view_mat, false)
	_scorch_view.name = "FireScorch"
	remove_child(_scorch_view)
	run.add_child(_scorch_view)
	run.move_child(_scorch_view, run.decals.get_index())


func _build_lighting() -> void:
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
	_glow_mat.set_shader_parameter("occ_tex", _vis_vp.get_texture())
	_glow_mat.set_shader_parameter("shadow", SHADOW if ultra else 0.0)
	_glow_mat.set_shader_parameter("far", (FAR_LIGHT if RC <= 0 else 0.0) if ultra else 0.0)
	_glow_mat.set_shader_parameter("far_px", FAR_PX / LIGHT_PX)
	if ultra and RC > 0:
		_build_cascades()
	if ultra and EMBER_RIDE > 0.0:
		_ember_vp = _small_vp(Vector2i(maxi(1, grid.x / EMBER_CELLS), maxi(1, grid.y / EMBER_CELLS)))
		_ember_vp.use_hdr_2d = false
		var em := _small_pass(_ember_vp, "res://shaders/fire/fire_flow_small.gdshader")
		em.set_shader_parameter("flow_tex", _flow_vp.get_texture())
		em.set_shader_parameter("vmax", EMBER_VMAX / cell_px)
	_light_mul_mat = _view_mat(0)
	_light_add_mat = _view_mat(1)
	_light_add_mat.set_shader_parameter("dye_tex", _dye_vp.get_texture())
	_light_add_mat.set_shader_parameter("vis_tex", _vis_vp.get_texture())
	_light_mul = _layer(_glow_tex(), _light_mul_mat, true)
	_light_mul.name = "FireDim"
	_light_add = _layer(_glow_tex(), _light_add_mat, true)
	_light_add.name = "FireLight"


func _build_over_fx() -> void:
	puffs = FirePuffs.new()
	add_child(puffs)
	embers = FireEmbers.new()
	add_child(embers)
	if ultra:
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


func _build_cascades() -> void:
	var ssize := Vector2i(int(arena.x / RC_PX), int(arena.y / RC_PX))
	var scene_vp := _small_vp(ssize)
	scene_vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	_rc_scene = _small_pass(scene_vp, "res://shaders/fire/fire_rc_scene.gdshader")
	_rc_scene.set_shader_parameter("dye_tex", _dye_vp.get_texture())
	_rc_scene.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_rc_scene.set_shader_parameter("occ_tex", _vis_vp.get_texture())
	_rc_scene.set_shader_parameter("has_occ", 1.0 if SHADOW > 0.0 else 0.0)
	_rc_scene.set_shader_parameter("dye_grid", Vector2(grid))
	_rc_scene.set_shader_parameter("out_size", Vector2(ssize))
	_rc_vps.append(scene_vp)
	var sh: Shader = load("res://shaders/fire/fire_rc_cascade.gdshader")
	var upper: SubViewport = null
	var upper_probes := Vector2.ZERO
	var upper_side := 1
	for k in RC_CASCADES:
		var c := RC_CASCADES - 1 - k
		var step_c := 1 << c
		var side := 2 << c
		var probes := Vector2(maxi(1, ssize.x / step_c), maxi(1, ssize.y / step_c))
		var vp := _small_vp(Vector2i(int(probes.x) * side, int(probes.y) * side))
		var r := ColorRect.new()
		r.size = Vector2(vp.size)
		var m := ShaderMaterial.new()
		m.shader = sh
		r.material = m
		vp.add_child(r)
		m.set_shader_parameter("scene_tex", scene_vp.get_texture())
		m.set_shader_parameter("scene_size", Vector2(ssize))
		m.set_shader_parameter("probes", probes)
		m.set_shader_parameter("side", side)
		m.set_shader_parameter("spacing", float(step_c))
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


func _glow_tex() -> Texture2D:
	return (_glow2_vp if _glow2_vp else _glow_vp).get_texture()


func _small_vp(size: Vector2i) -> SubViewport:
	var v := SubViewport.new()
	v.size = size
	v.use_hdr_2d = true
	v.transparent_bg = true
	v.disable_3d = true
	v.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(v)
	return v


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
	return [_adv, _div, _jac, _grad, _dye, _tint] + ([_detail] if _detail else []) + ([_hat] if _hat else [])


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
		smoke.append(Vector4(sm[0], sm[1], sm[2], float(sm[3]) * (0.7 if quality >= 2 and PUFFS > 0.0 else 1.0)))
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
		_scorch.set_shader_parameter("fall4", _slot_vec("fall", 1.0 / cell_px))
		_scorch.set_shader_parameter("cohesion4", _slot_vec("cohesion"))
		_scorch.set_shader_parameter("linger4", _slot_vec("linger", LINGER / 2.5))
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


# ------------------------------------------------------------------ per frame
func _process(delta: float) -> void:
	var dt := clampf(delta, 0.0005, 1.0 / 30.0)
	_t += dt
	var ft: Flamethrower = run.player.thrower
	var live_bursts: Array = []
	for b in _bursts:
		b["t"] += dt
		if b["t"] < BURST_LIFE:
			live_bursts.append(b)
	_bursts = live_bursts

	var live_imp: Array = []
	for imp in _impulses:
		imp["t"] = float(imp["t"]) + dt
		if float(imp["t"]) < float(imp["dur"]):
			live_imp.append(imp)
	_impulses = live_imp

	var live_fp: Array = []
	for fp in _footprints:
		fp["t"] = float(fp["t"]) + dt
		if float(fp["t"]) < float(fp["dur"]):
			live_fp.append(fp)
	_footprints = live_fp

	var live_pl: Array = []
	for pl in _pulses:
		pl["r"] = float(pl["r"]) + float(pl["speed"]) * dt
		if float(pl["r"]) < float(pl["reach"]):
			live_pl.append(pl)
	_pulses = live_pl

	for b in run.effects.bursts:
		if not b.has("fire_seen"):
			b["fire_seen"] = true
			add_burst(b["pos"], float(b["radius"]), ft.active)

	var burning := false
	for e in run.enemies:
		if not e.dead and not e.burns.is_empty():
			burning = true
			break
	var has_patches := run.set_rules != null and not run.set_rules.patches.is_empty()
	var has_mist := not run._mist.is_empty()
	var busy := ft.firing or burning or not run.effects.areas.is_empty() or has_patches or has_mist or not _bursts.is_empty() or not _impulses.is_empty() or not _pulses.is_empty() or _swap_old >= 0
	_idle = 0.0 if busy else _idle + dt
	var sleep := _idle > SLEEP_AFTER
	if sleep != asleep:
		asleep = sleep
		_render.visible = not sleep
		if _light_mul:
			_light_mul.visible = not sleep
		if _light_add:
			_light_add.visible = not sleep
		if _haze:
			_haze.visible = not sleep
		if not sleep:
			_reset = 2

	_ground_and_fx_frame(dt, ft)
	if asleep:
		return

	_check_speed(dt, ft)
	_feed(dt, ft)
	if ultra:
		_read_air()
	_vis_draw.queue_redraw()
	_impulse_draw.queue_redraw()

	var vps := [_vis_vp, _impulse_vp, _flow_vp]
	if _hat:
		vps.append(_hat_vp)
	vps += [_dye_vp, _tint_vp]
	if _detail:
		vps.append(_detail_vp)
	if _light_vp:
		vps += [_light_vp, _glow_vp]
		if ultra and not _rc_vps.is_empty():
			_rc_frame += 1
			_rc_queued.clear()
			if _rc_idle < RC_IDLE_AFTER:
				for i in _rc_vps.size():
					var c := RC_CASCADES - i
					if i == 0 or c < RC_EVERY_FROM or (_rc_frame + c) % 2 == 0:
						vps.append(_rc_vps[i])
						_rc_queued.append(i)
			if _glow2_vp and (_rc_final == null or _rc_idle < RC_IDLE_AFTER or not _rc_cleared):
				vps.append(_glow2_vp)
				_rc_cleared = _rc_final != null and _rc_idle >= RC_IDLE_AFTER
		if _ember_vp:
			vps.append(_ember_vp)
	for v in vps:
		v.render_target_update_mode = SubViewport.UPDATE_ONCE


func _ground_and_fx_frame(dt: float, ft: Flamethrower) -> void:
	var r_on := 1.0 if _reset > 0 else 0.0
	_scorch.set_shader_parameter("dt", dt)
	_scorch.set_shader_parameter("t", _t)
	_scorch.set_shader_parameter("reset", r_on)
	_scorch.set_shader_parameter("feed", 0.0 if asleep else 1.0)
	_scorch.set_shader_parameter("active_slot", mini(ft.active, SLOTS - 1))

	# Feed up to 8 active gameplay ground hazards analytically into _scorch & _scorch_view (overlap-proof!)
	var hpos := PackedVector4Array()
	var hdat := PackedVector4Array()
	hpos.resize(8)
	hdat.resize(8)
	var hi := 0
	if run.set_rules != null and not run.set_rules.patches.is_empty():
		var pr: float = run.set_rules.v("hp_radius", 80.0)
		var life_hp: float = maxf(0.01, run.set_rules.v("hp_seconds", 4.0))
		for p in run.set_rules.patches:
			if hi >= 8:
				break
			var pk := clampf((float(p["until"]) - run.clock) / life_hp, 0.0, 1.0)
			if pk <= 0.01:
				continue
			var sl := clampi(int(p["key"]), 0, SLOTS - 1)
			var pos_hp: Vector2 = p["pos"]
			hpos[hi] = Vector4(pos_hp.x / cell_px, (pos_hp.y + oy) / cell_px, pr / cell_px, (pr * 0.35) / cell_px)
			hdat[hi] = Vector4(0.60 + 0.38 * pk, 0.72 * pk, 1.0 + (float(sl) + 0.5) / 4.0, 1.0)
			hi += 1
	for a in run.effects.areas:
		if hi >= 8:
			break
		var life_a := maxf(0.01, float(a["until"]) - float(a["born"]))
		var ak := clampf((float(a["until"]) - run.clock) / life_a, 0.0, 1.0)
		if ak <= 0.01:
			continue
		var asl := clampi(int(a["key"]), 0, SLOTS - 1)
		var ar := float(a["radius"])
		var pos_a: Vector2 = a["pos"]
		hpos[hi] = Vector4(pos_a.x / cell_px, (pos_a.y + oy) / cell_px, ar / cell_px, (ar * 0.35) / cell_px)
		hdat[hi] = Vector4(0.56 + 0.40 * ak, 0.78 * ak, 1.0 + (float(asl) + 0.5) / 4.0, 1.0)
		hi += 1
	_scorch.set_shader_parameter("haz_pos", hpos)
	_scorch.set_shader_parameter("haz_dat", hdat)
	_scorch_view_mat.set_shader_parameter("haz_pos", hpos)
	_scorch_view_mat.set_shader_parameter("haz_dat", hdat)

	var live := run.state <= RunController.State.EXTRACTING
	var now_burning := {}
	for e in run.enemies:
		if e.dead:
			continue
		# Footstep interaction with active ground hazards & wet road pools
		_step_enemy_ground(e, dt, ft, live)
		if e.burns.is_empty():
			continue
		var bv := burn_view(e)
		if bv.x < 0.05:
			continue
		var h := e.height
		var chest := e.position + Vector2(0, -h * 0.47)
		now_burning[e.get_instance_id()] = [chest, e.position, bv.x, int(bv.y), h]
		_stamps.append([e.position, Vector2(h * 0.22, h * 0.075), 0.006 * bv.x, 0.34 * bv.x, int(bv.y), 0.18 * bv.x])
		if embers != null:
			var col: Array = _ember_cols[int(bv.y)]
			for i in _owed("e%d" % e.get_instance_id(), 18.0 * bv.x, dt):
				embers.emit(chest + Vector2(_erng.randf_range(-0.22, 0.22) * h, _erng.randf_range(-0.42, 0.4) * h),
					Vector2(_erng.randf_range(-25, 25), -_erng.randf_range(40, 110)), _erng.randf_range(0.6, 1.5), _erng.randf_range(1.0, 2.4),
					-30.0, col[0], col[2])
			for i in _owed("pe%d" % e.get_instance_id(), 2.2 * bv.x * PUFFS, dt):
				_puff(chest + Vector2(_erng.randf_range(-0.2, 0.2) * h, -h * 0.35), Vector2(_erng.randf_range(-10, 10), -_erng.randf_range(20, 40)),
					_erng.randf_range(1.4, 2.4), _erng.randf_range(5.0, 8.0) + h * 0.06, int(bv.y))

	if RIM > 0.0 and quality >= 2:
		_update_rim_lights(ft, live, now_burning)

	for id in _burning_last:
		if now_burning.has(id):
			continue
		_ember_acc.erase("e%d" % id)
		var o := instance_from_id(id)
		if o == null or not is_instance_valid(o) or not (o is Enemy) or (o as Enemy).dead:
			var v: Array = _burning_last[id]
			var hh: float = v[4]
			_stamps.append([v[1], Vector2(hh * 0.38, hh * 0.13), 0.48, 1.0, int(v[3]), 0.55])
			if embers != null:
				var col: Array = _ember_cols[int(v[3])]
				for i in 16:
					embers.emit(v[0] + Vector2(_erng.randf_range(-0.25, 0.25) * hh, _erng.randf_range(-0.3, 0.3) * hh),
						Vector2(_erng.randf_range(-70, 70), -_erng.randf_range(60, 170)), _erng.randf_range(0.7, 1.6), _erng.randf_range(1.0, 2.6), -20.0, col[0], col[2])
				for i in 10:
					embers.emit(v[0], Vector2.from_angle(_erng.randf_range(-PI, 0.0)) * _erng.randf_range(150, 320), _erng.randf_range(0.25, 0.6), 1.0, 380.0, Color(1, 0.95, 0.8), col[1], true)
				for i in int(4.0 * PUFFS):
					_puff(v[0] + Vector2(_erng.randf_range(-0.3, 0.3) * hh, -hh * 0.2), Vector2(_erng.randf_range(-30, 30), -_erng.randf_range(30, 70)),
						_erng.randf_range(1.8, 2.8), _erng.randf_range(9.0, 14.0), int(v[3]))
	_burning_last = now_burning

	for b in _bursts:
		if b.has("sparked"):
			continue
		b["sparked"] = true
		var bslot := int(b["slot"])
		var rad: float = b["radius"]
		_stamps.append([b["pos"] + Vector2(0, 20), Vector2(rad * 0.85, rad * 0.30), 0.34, 0.85, bslot, 0.25])
		if embers != null:
			var col: Array = _ember_cols[bslot]
			for i in clampi(int(rad * 0.3), 12, 50):
				embers.emit(b["pos"], Vector2.from_angle(_erng.randf() * TAU) * _erng.randf_range(120, 420), _erng.randf_range(0.3, 0.8), 1.0, 320.0, Color(1, 0.95, 0.75), col[1], true)
			for i in int(clampf(rad * 0.08, 3.0, 8.0) * PUFFS):
				var q := Vector2.from_angle(_erng.randf() * TAU)
				_puff(b["pos"] + q * rad * 0.4, q * _erng.randf_range(40, 90) + Vector2(0, -30), _erng.randf_range(1.5, 2.5), _erng.randf_range(8.0, 13.0), bslot)

	if embers != null:
		_emit_area_and_jet_particles(dt, ft, live)

	_scorch_stamp.queue_redraw()
	_scorch_vp.render_target_update_mode = SubViewport.UPDATE_ONCE

	if _light_vp != null:
		var has_patches := run.set_rules != null and not run.set_rules.patches.is_empty()
		var amount := (0.75 if ft.firing else 0.0) + 0.05 * now_burning.size() + 0.12 * run.effects.areas.size() + (0.12 if has_patches else 0.0)
		_glow = move_toward(_glow, clampf(amount, 0.0, 1.0), dt * (2.5 if amount > _glow else 0.8))
		var fl := 1.0 + 0.09 * sin(_t * 23.0) + 0.06 * sin(_t * 37.0 + 1.3) + 0.04 * sin(_t * 61.0)
		_glow_mat.set_shader_parameter("flicker", fl)
		_light.set_shader_parameter("active_slot", mini(ft.active, SLOTS - 1))
		if _rc_scene:
			_rc_scene.set_shader_parameter("active_slot", mini(ft.active, SLOTS - 1))
			_rc_final.set_shader_parameter("flicker", fl)
			_rc_idle = 0.0 if amount > 0.0 or _glow > 0.0 else _rc_idle + dt
			_rc_final.set_shader_parameter("gain", RC_GAIN if _rc_idle < RC_IDLE_AFTER else 0.0)
		_light_add_mat.set_shader_parameter("strength", LIGHT_STRENGTH)
		_light_mul_mat.set_shader_parameter("dim", DIM_MAX * _glow)
		if _haze_mat != null and is_inside_tree():
			var sc := get_viewport().get_final_transform().get_scale()
			var win := Vector2(get_window().size) if get_window() else arena
			_haze_mat.set_shader_parameter("game_px_uv", sc / win.max(Vector2.ONE))


func _step_enemy_ground(e: Enemy, dt: float, ft: Flamethrower, live: bool) -> void:
	if e.stun > 0.0 or e.speed <= 1.0 or e.at_truck:
		return
	var eid := e.get_instance_id()
	var st: Array = _step_cd.get(eid, [0.0, 1.0, 0, 0])
	st[0] = float(st[0]) - dt
	if float(st[0]) > 0.0:
		_step_cd[eid] = st
		return
	st[0] = clampf(22.0 / maxf(e.speed, 25.0), 0.16, 0.42)
	st[1] = -float(st[1])

	var in_pool := false
	var pool_slot := mini(ft.active, SLOTS - 1)
	if run.set_rules != null:
		var pr: float = run.set_rules.v("hp_radius", 80.0)
		for p in run.set_rules.patches:
			if e.position.distance_to(p["pos"]) <= pr:
				in_pool = true
				pool_slot = clampi(int(p["key"]), 0, SLOTS - 1)
				break
	if not in_pool:
		for a in run.effects.areas:
			if e.position.distance_to(a["pos"]) <= float(a["radius"]):
				in_pool = true
				pool_slot = clampi(int(a["key"]), 0, SLOTS - 1)
				break
	if not in_pool and live and ft.firing and e.position.y > 250.0 and run.player != null:
		var mz := run.player.muzzle_position()
		var d := mz.distance_to(e.position)
		if d < ft.range_px * 0.95:
			var reg := int(_recipes[pool_slot].get("regime", 0))
			if reg in [0, 1, 5, 6] and absf(wrapf((e.position - mz).angle() - run.player.aim_radians(), -PI, PI)) <= deg_to_rad(minf(ft.cone_deg, 150.0) * 0.55):
				in_pool = true

	if in_pool:
		st[2] = 3
		st[3] = pool_slot
		# Part the pool underfoot and kick a small splash impulse!
		_stamps.append([e.position, Vector2(e.radius * 0.55, e.radius * 0.22), -1.0, 0.0, pool_slot, 0.0])
		add_impulse(e.position + Vector2(0, -6), maxf(14.0, e.radius * 0.65), 6, 0.0, 0.65, 0.45, pool_slot, 0.12)
		if embers != null and _ember_cols.size() > pool_slot:
			var col: Array = _ember_cols[pool_slot]
			for k in 3:
				embers.emit(e.position + Vector2(_erng.randf_range(-8, 8), -2),
					Vector2(_erng.randf_range(-65, 65), -_erng.randf_range(55, 130)),
					_erng.randf_range(0.18, 0.38), 2.0, 380.0, col[0], col[1], true)
	elif int(st[2]) > 0:
		# Track 2-3 fading 3:1 perspective footprints out of the puddle!
		st[2] = int(st[2]) - 1
		var fslot := int(st[3])
		var foot_pos := e.position + Vector2(-6.0, float(st[1]) * 4.5)
		_footprints.append({"pos": foot_pos, "radii": Vector2(clampf(e.radius * 0.28, 5.0, 11.0), clampf(e.radius * 0.11, 2.2, 4.2)), "slot": fslot, "t": 0.0, "dur": 1.6})
	_step_cd[eid] = st


func _update_rim_lights(ft: Flamethrower, live: bool, now_burning: Dictionary) -> void:
	var lights := []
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
				continue
			var k2 := (1.0 - maxf(0.0, dd - e.radius) / RIM_RANGE) * float(l[1])
			if k2 > best:
				best = k2
				toward = to / dd
				best_col = l[2]
		e.set_rim(toward, clampf(best, 0.0, 1.0) * RIM * fl0, best_col)


func _emit_area_and_jet_particles(dt: float, ft: Flamethrower, live: bool) -> void:
	for a in run.effects.areas:
		var aslot := clampi(int(a["key"]), 0, SLOTS - 1)
		var col: Array = _ember_cols[aslot]
		var ar: float = a["radius"]
		for i in _owed("a%d" % int(a.get("id", 0)) if a.has("id") else "a", ar * 0.20, dt):
			var q := Vector2.from_angle(_erng.randf() * TAU) * sqrt(_erng.randf())
			embers.emit(a["pos"] + Vector2(q.x * ar * 0.85, q.y * ar * 0.34), Vector2(_erng.randf_range(-20, 20), -_erng.randf_range(30, 90)),
				_erng.randf_range(0.5, 1.3), _erng.randf_range(1.0, 2.2), -30.0, col[0], col[2])
		for i in _owed("pa%d" % int(a.get("id", 0)) if a.has("id") else "pa", ar * 0.03 * PUFFS, dt):
			var q := Vector2.from_angle(_erng.randf() * TAU) * sqrt(_erng.randf())
			_puff(a["pos"] + Vector2(q.x * ar * 0.8, q.y * ar * 0.32 - 6.0), Vector2(_erng.randf_range(-8, 8), -_erng.randf_range(15, 35)),
				_erng.randf_range(1.6, 2.6), _erng.randf_range(6.0, 11.0), aslot)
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
		# Stage 2 particle accents: Cryo frost crystals, Lance focal tip-sear sparks, and Redliner shroud blowback
		if stream_profile.z > 0.20:
			for i in _owed("cryo", 38.0 * stream_profile.z, dt):
				var ang_c := aim + _erng.randf_range(-half, half) * 1.05
				var pos_c := mz + Vector2.from_angle(ang_c) * _erng.randf_range(0.22, 0.96) * ft.range_px
				embers.emit(pos_c, Vector2.from_angle(ang_c) * _erng.randf_range(25, 95) + Vector2(0, _erng.randf_range(-35, 25)),
					_erng.randf_range(0.45, 0.95), 2.0, 18.0, Color(0.84, 0.98, 1.0), Color(0.22, 0.65, 0.92))
		if stream_profile.x > 0.25 and not ring:
			for i in _owed("sear", 42.0 * stream_profile.x, dt):
				var d_s := _erng.randf_range(0.60, 0.98) * ft.range_px
				var pos_s := mz + Vector2.from_angle(aim + _erng.randf_range(-half * 0.45, half * 0.45)) * d_s
				var v_s := Vector2.from_angle(aim + _erng.randf_range(-0.9, 0.9)) * _erng.randf_range(160, 420)
				embers.emit(pos_s, v_s, _erng.randf_range(0.14, 0.32), 2.0, 180.0, Color(1.0, 0.99, 0.90), col[0], true)
		if stream_profile.w > 0.30:
			var vent_pos := mz - Vector2.from_angle(aim) * 18.0 + Vector2(0, -6)
			var vent_rate := (95.0 if ft.cooker_open() else 52.0) * stream_profile.w
			for i in _owed("redvent", vent_rate, dt):
				var back_a := aim + PI + _erng.randf_range(-1.15, 0.65)
				embers.emit(vent_pos, Vector2.from_angle(back_a) * _erng.randf_range(120, 310) + Vector2(0, -_erng.randf_range(40, 130)),
					_erng.randf_range(0.14, 0.34), 2.0, -40.0, Color(1.0, 0.98, 0.88), col[0], true)
			for i in _owed("predvent", 5.5 * PUFFS * stream_profile.w, dt):
				_puff(vent_pos + Vector2(_erng.randf_range(-4, 4), -4), Vector2(-_erng.randf_range(20, 55), -_erng.randf_range(45, 95)),
					_erng.randf_range(0.65, 1.15), _erng.randf_range(5.0, 9.0), slot)
	# Stage 2 Hanging Mist keystone: keep swept 2s mist wedges visibly shimmering in mid-air even after aiming away!
	if live and not run._mist.is_empty():
		var m_rate := 24.0 * clampf(float(run._mist.size()), 1.0, 4.0)
		for i in _owed("hmist", m_rate, dt):
			var z: Array = run._mist[_erng.randi() % run._mist.size()]
			var m_org: Vector2 = z[1]
			var m_aim := float(z[2])
			var m_half := float(z[3])
			var m_reach := float(z[4])
			var m_slot := clampi(int(z[5]), 0, SLOTS - 1)
			var m_col: Array = _ember_cols[m_slot]
			var ang_m := m_aim + _erng.randf_range(-m_half, m_half)
			var pos_m := m_org + Vector2.from_angle(ang_m) * _erng.randf_range(0.18, 0.95) * m_reach
			embers.emit(pos_m, Vector2(_erng.randf_range(-18, 18), _erng.randf_range(-24, 14)),
				_erng.randf_range(0.55, 1.10), 2.0, -8.0, m_col[0].lerp(Color.WHITE, 0.35), m_col[1])
		for i in _owed("hmist_imp", 4.5, dt):
			var z2: Array = run._mist[_erng.randi() % run._mist.size()]
			var pos_m2: Vector2 = (z2[1] as Vector2) + Vector2.from_angle(float(z2[2])) * (float(z2[4]) * _erng.randf_range(0.35, 0.82))
			add_impulse(pos_m2, 38.0, 5, 0.0, 0.35, 0.28, clampi(int(z2[5]), 0, SLOTS - 1), 0.22)


func _owed(key: String, rate: float, dt: float) -> int:
	var acc: float = float(_ember_acc.get(key, 0.0)) + rate * dt
	var n := int(acc)
	_ember_acc[key] = acc - n
	return n


func _draw_obs() -> void:
	# 1. Burning mutant halos (A = 0.0 so halo doesn't clip fire, G = burn level, B = slot)
	for e in run.enemies:
		if e.dead:
			continue
		var bv := burn_view(e)
		if bv.x > 0.02:
			var h := e.height
			var sa := (bv.y + 0.5) / SLOTS
			var r_halo := Vector2(h * 0.25, h * 0.48)
			var c_halo := e.position + Vector2(0, -h * 0.50)
			_ellipse(_vis_draw, c_halo, r_halo, Color(0.0, bv.x, sa, 0.0))
	_vis_draw.draw_set_transform_matrix(Transform2D.IDENTITY)
	# 2. Active energy-shield bubbles & bow-shock rims (R = 0.35 interior, R = 1.0 outer arc, A = 0.0)
	var mz := run.player.muzzle_position() if run.player != null else Vector2(180, 460)
	for e in run.enemies:
		if e.dead or float(e.pools.get("shield", 0.0)) <= 0.0:
			continue
		var bc := e.position + e.hit_offset
		var br := maxf(e.radius * 1.05, e.height * 0.54)
		_vis_draw.draw_circle(bc, br * 0.92, Color(0.35, 0.0, 0.0, 0.0))
		var toward_gun := (mz - bc).angle()
		_vis_draw.draw_arc(bc, br, toward_gun - 1.35, toward_gun + 1.35, 20, Color(1.0, 0.0, 0.0, 0.0), maxf(cell_px * 2.2, 4.5))
	# 3. Exact animated enemy sprite silhouettes (A = 1.0 -> parts fire, deflects wakes & casts RC shadows)
	for e in run.enemies:
		if not e.dead:
			var bv2 := burn_view(e)
			var sa2 := (bv2.y + 0.5) / SLOTS
			var sh_in := 0.35 if float(e.pools.get("shield", 0.0)) > 0.0 else 0.0
			e.draw_silhouette(_vis_draw, Color(sh_in, bv2.x, sa2, 1.0))
	# 4. Pig silhouette (A = 0.78 -> parts fire & deflects smoke, below 0.88 shadow threshold)
	if run.player != null and run.player.alive:
		_ellipse(_vis_draw, run.player.position + Vector2(0, -45), Vector2(20, 44), Color(0.0, 0.0, 0.125, 0.78))
	_vis_draw.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_impulses() -> void:
	if _quad_tex == null:
		return
	for imp in _impulses:
		var k := 1.0 - clampf(float(imp["t"]) / float(imp["dur"]), 0.0, 1.0)
		var r := float(imp["radius"])
		var pos: Vector2 = imp["pos"]
		var ang_u := fposmod(float(imp["angle"]) + PI, TAU) / TAU
		var col := Color(float(imp["kind"]) / 8.0, ang_u, float(imp["vel"]) * k, float(imp["heat"]) * k)
		_impulse_draw.draw_texture_rect(_quad_tex, Rect2(pos - Vector2(r, r), Vector2(r * 2.0, r * 2.0)), false, col)


func _draw_ground_stamps() -> void:
	if _quad_tex == null:
		return
	# 1. Fading 3:1 mutant footprints tracked out of wet pools
	for fp in _footprints:
		var fk := 1.0 - clampf(float(fp["t"]) / float(fp["dur"]), 0.0, 1.0)
		var fr: Vector2 = fp["radii"]
		var fpos: Vector2 = fp["pos"]
		var fsl := clampi(int(fp["slot"]), 0, SLOTS - 1)
		_scorch_stamp.draw_texture_rect(_quad_tex, Rect2(fpos - fr, fr * 2.0), false,
			Color(0.18 * fk, 0.35 * fk, (float(fsl) + 0.5) / 4.0, 0.55 * fk))

	# 3. One-shot scorch, reaction craters, and footstep pool-parting wakes
	for st in _stamps:
		var spos: Vector2 = st[0]
		var sradii: Vector2 = st[1]
		var ch_d := float(st[2])
		var co_d := float(st[3])
		var ssl := clampi(int(st[4]) if st.size() > 4 else 0, 0, SLOTS - 1)
		var wet_d := float(st[5]) if st.size() > 5 else 0.25
		_scorch_stamp.draw_texture_rect(_quad_tex, Rect2(spos - sradii, sradii * 2.0), false,
			Color(ch_d, co_d, (float(ssl) + 0.5) / 4.0, wet_d))
	_stamps.clear()


func _feed(dt: float, ft: Flamethrower) -> void:
	var tanks: Array = ft.tanks
	var gatling := ft.mech("gatling") > 0.0
	var slots: Array = []
	if ft.firing and not tanks.is_empty():
		if gatling:
			for i in mini(SLOTS, tanks.size()):
				var sec_min := (ft.mech("gt_cost_share", 1.0) if ft.mech("gt_cost_share") > 0.0 else 1.0) * 0.5
				if float(ft.fuel[i]) >= sec_min or i == ft.active:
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

	var flow_k := clampf(log(maxf(ft.flow, 1.0) / 8.0) / log(16.0), 0.0, 1.0) if not ring and ft.cone_deg >= FAN_FROM else 0.5
	var tg := tongue_setup(ft.cone_deg, float(_recipes[mini(ft.active, SLOTS - 1)]["cone"])) if tongues_on and not ring else {"n": 1, "span": 0.0, "half": 0.1}
	var r_on := 1.0 if _reset > 0 else 0.0
	_reset = maxi(0, _reset - 1)

	stream_profile = compute_stream_profile(ft)
	if _scorch_view_mat:
		_scorch_view_mat.set_shader_parameter("cryo_rime", stream_profile.z)

	# Stage 2 Flashpoint / Capacitor / Last Call Shock-Pulse Triggers
	var firing_now := not slots.is_empty()
	_pulse_cd = maxf(0.0, _pulse_cd - dt)
	if firing_now and not _was_firing:
		if ft.mech("flashpoint") > 0.0:
			launch_pulse(1.08, 1.15)
			_pulse_cd = 0.26
		elif ft.charge >= 0.22 or ft.mech("cap_gate") > 0.0:
			launch_pulse(clampf(0.75 + 0.50 * ft.charge, 0.75, 1.25), 1.12)
			_pulse_cd = 0.30
		elif ft.mech("opener") > 0.0 or ft.mech("front") > 0.0 or ft._lastcall_str > 0.0:
			launch_pulse(0.95, 1.05)
			_pulse_cd = 0.35
	elif firing_now and _pulse_cd <= 0.0:
		if ft.mech("flashpoint") > 0.0:
			launch_pulse(0.92, 1.15)
			_pulse_cd = 0.27
		elif ft.mech("cap_gate") > 0.0 and ft.charge > 0.15:
			launch_pulse(0.88, 1.10)
			_pulse_cd = 0.32
	_was_firing = firing_now

	var common := {
		"dt": dt, "t": t, "reset": r_on, "firing": 1 if firing_now else 0, "mode": 1 if ring else 0,
		"muzzle": _cell(mz_world), "aim": run.player.aim_radians(), "ring_c": ring_c,
		"ring_r0": 64.0 / cell_px, "lead": lead,
		"tongues": int(tg["n"]), "tongue_span": float(tg["span"]), "tongue_half": float(tg["half"]),
		"flow_k": flow_k, "braid_feed": 1 if gatling and slots.size() > 1 else 0,
		"fan": 1 if tongues_on and not ring and ft.cone_deg >= FAN_FROM else 0, "fan_style": 3, "fan_half": deg_to_rad(minf(ft.cone_deg, 150.0)) * 0.5,
		"steer_len": ft.range_px * STEER_FRAC / cell_px, "steer_mix": STEER_MIX, "tongue_feed": ft.range_px * FEED_FRAC / cell_px,
		"reach_cells": ft.range_px * REACH_CUT / cell_px if tongues_on and not ring else 0.0, "reach_cool": REACH_COOL, "nozzle_r": maxf(1.1, 4.4 / cell_px), "wob": wob, "puff": puff,
		"n_stripes": maxi(1, slots.size()), "stripe_slot": stripe_slot, "stripe_speed": stripe_speed,
		"stripe_half": stripe_half, "bursts": bursts, "n_bursts": mini(4, _bursts.size()), "burst_slot": burst_slot,
		"combust": 1.0, "burn_rate": BURN_RATE, "ignite_lo": IGNITE.x, "ignite_hi": IGNITE.y,
		"regime4": _slot_vec("regime"), "burn_rate4": _slot_vec("burn_rate", BURN_RATE / 5.0),
		"stream_p": stream_profile,
	}
	for m in _all_mats():
		for k in common:
			m.set_shader_parameter(k, common[k])

	if _detail:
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

	if _swap_seen != ft.active and not gatling:
		if _swap_seen >= 0:
			_swap_old = mini(_swap_seen, SLOTS - 1)
			_front_r = -1.0
			_swap_imp_cd = 0.0
		_swap_seen = ft.active
	if _swap_old >= 0:
		if _front_r < 0.0 and not slots.is_empty():
			_front_r = 0.0
			_react_t = 0.0
			_swap_imp_cd = 0.04
			var sw_pos := mz_world + Vector2.from_angle(run.player.aim_radians()) * 28.0
			add_burst(sw_pos, 30.0, mini(ft.active, SLOTS - 1))
			add_impulse(sw_pos, 48.0, 1, run.player.aim_radians(), 1.35, 1.15, mini(ft.active, SLOTS - 1), 0.16)
		elif _front_r >= 0.0:
			_front_r += stripe_speed[0] * 0.80 * dt
			_react_t += dt
			_swap_imp_cd -= dt
			if _swap_imp_cd <= 0.0 and _front_r < ft.range_px * 0.96 / cell_px:
				_swap_imp_cd = 0.055
				var aim_sw := run.player.aim_radians()
				var wf_pos := mz_world + Vector2.from_angle(aim_sw) * (_front_r * cell_px)
				var new_sl := mini(ft.active, SLOTS - 1)
				add_impulse(wf_pos, maxf(32.0, _front_r * cell_px * 0.20), 1, aim_sw, 0.95, 1.05, new_sl, 0.12)
				if embers != null and _ember_cols.size() >= SLOTS:
					var c_old: Color = _ember_cols[_swap_old][0]
					var c_new: Color = _ember_cols[new_sl][0]
					for si in 5:
						var sang := aim_sw + _erng.randf_range(-0.42, 0.42)
						embers.emit(wf_pos + Vector2(_erng.randf_range(-8, 8), _erng.randf_range(-10, 10)),
							Vector2.from_angle(sang + _erng.randf_range(-0.9, 0.9)) * _erng.randf_range(140, 360),
							_erng.randf_range(0.16, 0.36), 2.0, 220.0, Color(1.0, 0.98, 0.86), c_old.lerp(c_new, 0.5), true)
			if _front_r > ft.range_px * 1.16 / cell_px:
				_swap_old = -1
				_front_r = -1.0
	var reach_c := ft.range_px / cell_px
	_render_mat.set_shader_parameter("front_r", _front_r if _swap_old >= 0 else -1.0)
	_render_mat.set_shader_parameter("front_gain", clampf(1.3 - _front_r / maxf(reach_c, 1.0), 0.0, 1.0) if _front_r >= 0.0 else 0.0)
	_render_mat.set_shader_parameter("react_t", _react_t)
	_dye.set_shader_parameter("swap_r", _front_r if _swap_old >= 0 else -1.0)
	_dye.set_shader_parameter("flash_mode", 1.0 if ft.mech("flashpoint") > 0.0 else 0.0)
	if _swap_old >= 0:
		var of: String = String(run.lo["tanks"][_swap_old].get("fuel", "")) if _swap_old < run.lo["tanks"].size() else ""
		_render_mat.set_shader_parameter("react_kind", int(REACT_KIND.get(String(RunReactions.OF_FUEL.get(of, "")), 3)))
		var rc := _slot_color(_swap_old)
		_render_mat.set_shader_parameter("react_col", Vector3(rc.r, rc.g, rc.b))
		_render_mat.set_shader_parameter("old_slot", _swap_old)

	var rx := PackedVector4Array()
	var rxk := PackedFloat32Array()
	var rxc := PackedVector3Array()
	var rxc2 := PackedVector3Array()
	var rxd := PackedVector2Array()
	var rxs := PackedFloat32Array()
	for q in RX_MAX:
		if q < _rx.size():
			var e: Dictionary = _rx[q]
			e["t"] = float(e["t"]) + dt
			var pp: Vector2 = _cell(e["pos"])
			rx.append(Vector4(pp.x, pp.y, float(e["r"]) / cell_px, minf(1.0, float(e["t"]) / RX_LIFE)))
			rxk.append(float(e["kind"]))
			var cc: Color = e["col"]
			var cc2: Color = e.get("col2", cc)
			rxc.append(Vector3(cc.r, cc.g, cc.b))
			rxc2.append(Vector3(cc2.r, cc2.g, cc2.b))
			rxd.append(e.get("dir", Vector2.RIGHT))
			rxs.append(float(e.get("scale", 1.0)))
		else:
			rx.append(Vector4(-1000, -1000, 0, 1))
			rxk.append(0.0)
			rxc.append(Vector3.ONE)
			rxc2.append(Vector3.ONE)
			rxd.append(Vector2.RIGHT)
			rxs.append(1.0)
	_rx = _rx.filter(func(e): return float(e["t"]) < RX_LIFE)
	_render_mat.set_shader_parameter("rx", rx)
	_render_mat.set_shader_parameter("rx_kind", rxk)
	_render_mat.set_shader_parameter("rx_col", rxc)
	_render_mat.set_shader_parameter("rx_col2", rxc2)
	_render_mat.set_shader_parameter("rx_dir", rxd)
	_render_mat.set_shader_parameter("rx_scale", rxs)
	_render_mat.set_shader_parameter("gout", 1.0)
	_render_mat.set_shader_parameter("sim_t", t)
	_render_mat.set_shader_parameter("lick", 1.0 if not ring and ft.cone_deg >= FAN_FROM else 0.0)
	_render_mat.set_shader_parameter("flow_k", flow_k)
	_render_mat.set_shader_parameter("lane_fuel", 1.0 if slots.size() > 1 else 0.0)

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
	_render_mat.set_shader_parameter("torch_pos", _cell(mz_world))
	_render_mat.set_shader_parameter("torch_dir", Vector2.from_angle(aim_now))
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
	var rich := Vector4.ONE
	for s in SLOTS:
		blob[s] = _blob(_recipes[s], t)
		var reg_i := int(_recipes[s].get("regime", 0))
		rich[s] = 0.92 if reg_i == 4 else (0.52 if (reg_i == 1 or reg_i == 5) else clampf(1.02 - 0.35 * float(_recipes[s].get("mass", 0.0)), 0.45, 0.92))
	_dye.set_shader_parameter("blob4", blob)
	_dye.set_shader_parameter("rich4", rich)
	_dye.set_shader_parameter("vapour_fade4", _slot_vec("vapour_fade", VAPOUR_FADE / 2.5))
	_dye.set_shader_parameter("pilot", PILOT)
	_dye.set_shader_parameter("heat_gain", HEAT_GAIN)

	var p_arr := PackedVector4Array()
	for pi in 4:
		if pi < _pulses.size():
			var pl: Dictionary = _pulses[pi]
			var fade_p := 1.0 - smoothstep(0.68, 1.0, float(pl["r"]) / maxf(float(pl["reach"]), 1.0))
			p_arr.append(Vector4(float(pl["r"]), float(pl["aim"]), float(pl["half"]), float(pl["pow"]) * fade_p))
		else:
			p_arr.append(Vector4.ZERO)
	_render_mat.set_shader_parameter("pulses", p_arr)
	_render_mat.set_shader_parameter("stream_p", stream_profile)
	_render_mat.set_shader_parameter("gatling_spin", 1.0 + 0.75 * clampf(ft.held_seconds() / 2.2, 0.0, 1.0))

	_render_mat.set_shader_parameter("active_slot", active)
	var on_torch := ft.firing and not ring and quality >= 2
	var red_boost := 1.0 + 0.75 * stream_profile.w
	_render_mat.set_shader_parameter("torch_len", (TORCH_LEN_FRAC * red_boost * ft.range_px / cell_px) if on_torch else 0.0)
	if on_torch:
		_render_mat.set_shader_parameter("torch_half", deg_to_rad(maxf(TORCH_HALF_DEG, ft.cone_deg * 0.25)))
	var core_on := on_torch and CORE_GAIN > 0.0
	_render_mat.set_shader_parameter("core_len", (CORE_LEN_FRAC * red_boost * (0.7 + 0.6 * flow_k) * ft.range_px / cell_px * clampf(30.0 / maxf(ft.cone_deg, 1.0), 0.7, 1.35)) if core_on else 0.0)
	if core_on:
		_render_mat.set_shader_parameter("core_half", deg_to_rad(clampf(ft.cone_deg * 0.5, 4.0, 13.0)))
		_render_mat.set_shader_parameter("core_gain", CORE_GAIN * (1.0 + 0.45 * stream_profile.w))


func _puff(at: Vector2, vel: Vector2, life: float, size: float, slot: int) -> void:
	if puffs == null or _smoke_cols.size() <= slot or _smoke_cols[slot] == null:
		return
	var c: Color = _smoke_cols[slot]
	puffs.emit(at, vel, life * 1.2, size * 1.5, c.lerp(Color(0.46, 0.42, 0.4), 0.45))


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


func _check_speed(dt: float, ft: Flamethrower) -> void:
	if not auto_quality or _fps_checked or quality <= 1 or not ft.firing:
		return
	_fps_t += dt
	if _fps_t < 1.0:
		return
	_fps_frames += 1
	if _fps_t < 2.5:
		return
	_fps_checked = true
	if _fps_frames / (_fps_t - 1.0) < 40.0:
		var q := quality - 1
		Settings.set_value("fire_quality", q)
		setup(run, q)
		_build()
