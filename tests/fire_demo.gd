extends Node
## v0.5 live fire: a real run with a scripted pig, for checks and recordings
## (needs a display, e.g. xvfb-run). The pig can't die, never runs dry and
## sweeps its aim; tanks swap on a timer.
##   godot --path . res://tests/fire_demo.tscn -- check
##   godot --path . res://tests/fire_demo.tscn --write-movie out.avi --fixed-fps 60 --quit-after 900 -- fuels=fuel_lard,fuel_napalm threat=8
## Args: fuels=a,b,c  key=<keystone base, e.g. key_gatling_drum>  nozzle=<base>  threat=N  swap=seconds
##       quality=0|1|2|3  aim=sweep|still|up  check  shot=<png> at=<seconds>
##       pulse=on,off (seconds: fire in bursts, so fire can linger)  shots=<dir> every=<seconds>  seed=N

var fuels: Array = ["fuel_lard", "fuel_napalm"]
var keystone := ""
var nozzle := ""                     # v0.6.9: e.g. nozzle_fan_t4 (wide cones fire tongues)
var threat := 8.0
var swap_every := 0.0
var quality := 2
var aim_mode := "sweep"
var check := false
var shot := ""
var shot_at := 4.0
var caption := ""
var flow := 0.0                      # fire-style study: the gun's flow, units a second (0 = the kit's own)
var movie_from := 0.0
var stage := 0                       # stage=N: N mutants held in the flame (they don't move or die), so reactions can be watched
var _held: Array = []
var frames_dir := ""                 # frames=<dir>: every other frame from movie_from on, as PNGs
var _frame := 0
var pulse := Vector2.ZERO            # v0.7.5: fire for x s, stop for y s
var shots_dir := ""
var shots_every := 0.0
var _next_shot := 0.0
var run: RunController
var _t := 0.0
var _swap_t := 0.0
var _fails := 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.split("=")
		match kv[0]:
			"fuels": fuels = Array(kv[1].split(","))
			"key": keystone = kv[1]
			"nozzle": nozzle = kv[1]
			"threat": threat = float(kv[1])
			"swap": swap_every = float(kv[1])
			"quality": quality = int(kv[1])
			"aim": aim_mode = kv[1]
			"check": check = true
			"shot": shot = kv[1]
			"at": shot_at = float(kv[1])
			"caption": caption = kv[1].replace("_", " ")
			"pulse":
				var pv: PackedStringArray = kv[1].split(",")
				pulse = Vector2(float(pv[0]), float(pv[1]))
			"shots": shots_dir = kv[1]
			"every": shots_every = float(kv[1])
			"seed":
				RunController.sim_seed = int(kv[1])
				RunController.demo_seed = int(kv[1])
			# v0.7.5 LIVE ULTRA tuning
			"gain": FireSim.HEAT_GAIN = float(kv[1])
			"pilot": FireSim.PILOT = float(kv[1])
			"burn": FireSim.BURN_RATE = float(kv[1])
			"vfade": FireSim.VAPOUR_FADE = float(kv[1])
			"light": FireSim.LIGHT_STRENGTH = float(kv[1])
			# v0.9.15 look pass: look=old is the v0.7.5 look; each knob on its own too
			"look":
				if kv[1] == "old":
					FireSim.TONE = 0.0
					FireSim.SMOKE_LIT = 0.0
					FireSim.SMOKE_DARK = 1.0
					FireSim.TORCH_LEN_FRAC = 0.0
					FireSim.LIGHT_STRENGTH = 0.8
					FireSim.LIGHT_GAIN = 6.0
					FireSim.DIM_MAX = 0.14
					FireSim.CORE_GAIN = 0.0
					FireSim.PUFFS = 0.0
					FireSim.SOOT = 0.0
					FireSim.RIM = 0.0
			"tone": FireSim.TONE = float(kv[1])
			"torch": FireSim.TORCH_LEN_FRAC = float(kv[1])
			"smoke_lit": FireSim.SMOKE_LIT = float(kv[1])
			"smoke_dark": FireSim.SMOKE_DARK = float(kv[1])
			"lgain": FireSim.LIGHT_GAIN = float(kv[1])
			"style": FireSim.STYLE = int(kv[1])
			"flow":
				flow = float(kv[1])
				FireSim.FLOW_LOOK = 1.0
			"gunflow": flow = float(kv[1])         # the gun's flow without the flow look (for a like-for-like "today")
			"braid": FireSim.BRAID = int(kv[1])
			"stage": stage = int(kv[1])
			"movie_from": movie_from = float(kv[1])
			"frames": frames_dir = kv[1]
			"core": FireSim.CORE_GAIN = float(kv[1])          # v0.9.19: 0 = no flame core
			"core_len": FireSim.CORE_LEN_FRAC = float(kv[1])
			"puffs": FireSim.PUFFS = float(kv[1])             # v0.9.19: 0 = no smoke puffs
			"soot": FireSim.SOOT = float(kv[1])
			"hud": Settings.hud_small = (kv[1] == "small")     # v0.9.22
			"fan": FireSim.FAN = float(kv[1]) > 0.0           # v0.9.22: 0 = the old tongues
			"rim": FireSim.RIM = float(kv[1])
	Settings.fire_quality = quality
	FireSim.auto_quality = false
	GameState.save_path = "user://fire_demo_save.json"
	GameState.new_game()
	_loadout()
	RunController.sim_start_threat = threat
	GameState.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	run.player._mouse_aim = false
	if caption != "":
		var layer := CanvasLayer.new()
		layer.layer = 50
		add_child(layer)
		var l := Label.new()
		l.text = caption
		l.add_theme_font_override("font", Art.font())
		l.add_theme_font_size_override("font_size", 30)
		l.add_theme_color_override("font_color", Color("f3e6cf"))
		l.add_theme_color_override("font_outline_color", Color("1a1012"))
		l.add_theme_constant_override("outline_size", 10)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, 628)
		l.size = Vector2(1280, 40)
		layer.add_child(l)


func _loadout() -> void:
	var g := GameState
	for i in g.plots.size():
		if i < fuels.size():
			g.plots[i] = {"open": true, "fuel": fuels[i], "level": 2, "tank_level": 1, "attach": [null, null, null, null]}
	var ch := g.make_item("chassis_rack_t4", 2, [])
	g.stash.append(ch)
	g.equip(ch["uid"])
	if nozzle != "":
		var nz := g.make_item(nozzle, 2, [])
		g.stash.append(nz)
		g.equip(nz["uid"])
	if keystone != "":
		var k := g.make_item(keystone, 2, [])
		g.stash.append(k)
		g.equip(k["uid"])
	for i in g.tanks.size():
		if i < fuels.size():
			g.set_tank_fuel(i, fuels[i])
	var got := []
	for t in g.tanks:
		got.append(t["fuel"])
	print("fire_demo tanks: ", got, "  keystone: ", keystone)


func _process(delta: float) -> void:
	if run == null or run.player == null:
		return
	_t += delta
	var p := run.player
	var ft := p.thrower
	p.hp = Balance.PLAYER_MAX_HP
	p.temp_hp = p.temp_max
	ft.heat = 0.0
	for i in ft.tanks.size():
		ft.fuel[i] = float(ft.tanks[i]["capacity"])
	ft.bot_trigger = 1
	if stage > 0:
		_hold()
	if flow > 0.0:
		ft.flow = flow
	if frames_dir != "" and _t >= movie_from:
		_frame += 1
		if _frame % 2 == 0:
			get_viewport().get_texture().get_image().save_jpg(frames_dir.path_join("f%04d.jpg" % (_frame / 2)), 0.9)
	if pulse.x > 0.0 and fmod(_t, pulse.x + pulse.y) > pulse.x:
		ft.bot_trigger = 0
	if shots_dir != "" and shots_every > 0.0 and _t >= _next_shot:
		_next_shot += shots_every
		get_viewport().get_texture().get_image().save_png(shots_dir.path_join("demo_%05.1f.png" % _t))
	match aim_mode:
		"sweep":
			var seg := fmod(_t, 5.0)
			var a := 6.0 + 10.0 * sin(_t * 0.9)
			if seg > 3.0 and seg < 4.0:
				a -= 34.0 * sin(PI * (seg - 3.0))
			p.aim_deg = a
		"up":
			p.aim_deg = -20.0
		_:
			p.aim_deg = 4.0
	if swap_every > 0.0 and ft.tanks.size() > 1:
		_swap_t += delta
		if _swap_t >= swap_every:
			_swap_t = 0.0
			ft.swap_to((ft.active + 1) % ft.tanks.size())
	if shot != "" and _t >= shot_at:
		get_viewport().get_texture().get_image().save_png(shot)
		print("fire_demo shot ", shot)
		shot = ""
		if not check:
			get_tree().quit()
	if check and _t >= 2.7:
		_run_checks()
		set_process(false)
		get_tree().quit(1 if _fails > 0 else 0)


## The staged mutants: spawned once, then kept where they stand, alive, every frame.
func _hold() -> void:
	var mz := run.player.muzzle_position()
	var dir := Vector2.from_angle(deg_to_rad(4.0))
	if _held.is_empty() and _t > 0.3:
		for i in stage:
			run.next_wave = [{"type": "shambler", "elite": false}]
			var before := run.enemies.size()
			run._spawn_wave()
			if run.enemies.size() > before:
				_held.append(run.enemies[before])
	for i in _held.size():
		var e: Enemy = _held[i]
		if not is_instance_valid(e):
			continue
		e.max_pools["health"] = 1.0e7
		e.pools["health"] = 1.0e7
		e.position = mz + dir.rotated(deg_to_rad([-14.0, 12.0, -2.0, 20.0][i % 4])) * (300.0 + 60.0 * i) - e.hit_offset


func _ok(cond: bool, what: String) -> void:
	if cond:
		print("  ok   ", what)
	else:
		print("  FAIL ", what)
		_fails += 1


func _run_checks() -> void:
	print("fire_demo checks (quality %d, fuels %s, keystone '%s')" % [quality, fuels, keystone])
	var fs := run.fire_sim
	if quality == 0:
		_ok(fs == null and not RunController.live_fire, "CLASSIC: no fire sim")
		_ok(run.player.thrower._flames != null, "CLASSIC: particle flame is there")
		return
	_ok(fs != null and RunController.live_fire, "live fire is on")
	if fs == null:
		return
	_ok(not fs.asleep, "sim awake while firing")
	_ok(run.player.thrower._flames == null, "no particle flame under live fire")
	var cell := fs.cell_px
	_ok(fs.grid == Vector2i(int(1280 / cell), int(720 / cell)), "grid covers the arena (%s)" % fs.grid)
	var dye := fs._dye_vp.get_texture().get_image()
	var mz := run.player.muzzle_position()
	var dir := Vector2.RIGHT.rotated(run.player.aim_radians())
	var hot := 0.0
	var far := 0.0
	var rng := run.player.thrower.range_px
	for k in range(1, 80):
		for da in [-0.3, -0.15, 0.0, 0.15, 0.3]:
			var w := mz + dir.rotated(da) * k * 6.0
			var c := Vector2i(w / cell)
			if c.x < 0 or c.y < 0 or c.x >= fs.grid.x or c.y >= fs.grid.y:
				continue
			var h := dye.get_pixelv(c).r
			if k * 6.0 < 30.0:
				hot = maxf(hot, h)
			if k * 6.0 > rng * 0.6 and k * 6.0 < rng * 1.1:
				far = maxf(far, h)
	if run.player.thrower.cone_deg >= 359.0:
		hot = 0.0
		var rc := run.player.position + Vector2(0, -50)
		for a in 48:
			for rr in [70.0, 76.0, 82.0]:
				var c := Vector2i((rc + Vector2.from_angle(TAU * a / 48.0) * rr) / cell)
				if c.x >= 0 and c.y >= 0 and c.x < fs.grid.x and c.y < fs.grid.y:
					hot = maxf(hot, dye.get_pixelv(c).r)
		_ok(hot > 0.8, "Backdraft Ring: heat all round the pig (%.2f)" % hot)
	else:
		_ok(hot > (0.55 if quality >= 3 else 0.8), "heat at the nozzle (%.2f)" % hot)
	if run.player.thrower.cone_deg >= 359.0:
		var reach := 0.0
		var rc2 := run.player.position + Vector2(0, -50)
		for a in 36:
			for k in range(10, 60):
				var c := Vector2i((rc2 + Vector2.from_angle(TAU * a / 36.0) * k * 8.0) / cell)
				if c.x >= 0 and c.y >= 0 and c.x < fs.grid.x and c.y < fs.grid.y and dye.get_pixelv(c).r > 0.3:
					reach = maxf(reach, k * 8.0)
		_ok(reach > rng * 0.35, "Backdraft Ring: flames burst out %.0f px" % reach)
	else:
		_ok(far > 0.3, "flame reaches 60-110%% of the range (%.2f)" % far)
	var finite := true
	for y in range(0, fs.grid.y, 7):
		for x in range(0, fs.grid.x, 7):
			var px := dye.get_pixel(x, y)
			if is_nan(px.r) or is_inf(px.r) or px.r > 4.0 or is_nan(px.g) or px.g > 50.0:
				finite = false
	_ok(finite, "dye values stay finite")
	var flow := fs._flow_vp.get_texture().get_image()
	var vmax := 0.0
	for y in range(0, fs.grid.y, 5):
		for x in range(0, fs.grid.x, 5):
			var v := flow.get_pixel(x, y)
			if is_nan(v.r) or is_nan(v.g):
				vmax = INF
				break
			vmax = maxf(vmax, Vector2(v.r, v.g).length())
	_ok(vmax < 5000.0, "air speeds stay sane (max %.0f cells/s)" % vmax)
	var mask := fs._mask_vp.get_texture().get_image()
	var bodies := 0
	var alive := 0
	for e in run.enemies:
		var c := Vector2i((e.position + Vector2(0, -e.height * 0.47)) / cell)
		if e.dead or c.x < 0 or c.y < 0 or c.x >= fs.grid.x or c.y >= fs.grid.y:
			continue
		alive += 1
		if mask.get_pixelv(c).r > 0.5:
			bodies += 1
	_ok(alive == 0 or bodies >= alive * 0.8, "mutants are in the mask (%d of %d)" % [bodies, alive])
	var shown := 0
	for e in run.enemies:
		if e._flames and e._flames.visible:
			shown += 1
	_ok(shown == 0, "old burn sprites hidden on mutants")
	var tint := fs._tint_vp.get_texture().get_image()
	var c0 := Vector2i((mz + dir * 20.0) / cell)
	var tw := tint.get_pixelv(c0)
	_ok(absf(tw.r + tw.g + tw.b + tw.a - 1.0) < 0.05, "fuel mix at the nozzle adds up to 1 (%s)" % tw)
	if quality >= 3:
		_ultra_checks(fs, mz, dir, cell)


## v0.7.5 LIVE ULTRA: every layer is there and has something in it.
func _ultra_checks(fs: FireSim, mz: Vector2, dir: Vector2, cell: float) -> void:
	_ok(fs.ultra and fs._fuel_vp and fs._light_vp and fs._glow_vp and fs._scorch_vp and fs.embers and fs._haze, "LIVE ULTRA: every layer is built")
	var fuel := fs._fuel_vp.get_texture().get_image()
	var fmax := 0.0
	for k in range(1, 40):
		var c := Vector2i((mz + dir * k * 6.0) / cell)
		if c.x >= 0 and c.y >= 0 and c.x < fs.grid.x and c.y < fs.grid.y:
			fmax = maxf(fmax, fuel.get_pixelv(c).r)
	_ok(fmax > 0.3, "LIVE ULTRA: fuel vapour along the jet (%.2f)" % fmax)
	var glow := fs._glow_vp.get_texture().get_image()
	var gmax := 0.0
	for y in glow.get_height():
		for x in glow.get_width():
			gmax = maxf(gmax, glow.get_pixel(x, y).a)
	_ok(gmax > 0.2, "LIVE ULTRA: the fire throws light (%.2f)" % gmax)
	_ok(fs.embers.count > 5, "LIVE ULTRA: embers in the air (%d)" % fs.embers.count)
	_ok(fs._scorch_view.get_parent() == run and fs._scorch_view.get_index() < run.decals.get_index() and fs._scorch_view.get_index() > run.background.get_index(),
		"LIVE ULTRA: the scorch sits on the ground (over the backdrop, under the mutants)")
	_ok(fs._light_add.visible and fs._light_mul.visible and fs._haze.visible, "LIVE ULTRA: light, dim and haze showing while it burns")
	print("fire_demo checks done: %d failed" % _fails)
