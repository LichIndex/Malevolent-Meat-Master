extends Node
## v0.6.8 dev tool: how well the live fire fills the damage cone. Fires one nozzle and fuel
## straight ahead with no mutants about, averages the sim's heat over a second and a half,
## and compares it with the cone the damage uses (run.gd _on_units_fired). Needs a display.
##   godot --path . --fixed-fps 60 res://dev/fire_cone_probe.tscn -- nozzle=nozzle_fan_t4 fuel=fuel_lard shot=/abs/f.png
## Prints one PROBE line: cone and range, how much of the cone the flame covers (by area,
## at a faint and a solid heat), how much flame spills outside it, how far it reaches, and
## the flame's half-width at 25/50/75/100% of the range against the cone's.

var nozzle := "nozzle_bell"
var fuel := "fuel_lard"
var shot := ""
var mobs := 0                        # stand this many mutants in the fire (to see the light's shadows)
var _mobs: Array = []
var mob_y := 30.0
var mob_x := 130.0
var glow := ""                       # save the light texture here
var rcdump := ""                     # v0.9.87: save the cascades' scene and their light as raw floats here (a check against a plain march)
var shot2 := ""                      # a second picture, a tenth of a second after the first (to see what moved)
var tag := ""
var sim_q := 2
var check := false                   # fail (exit 1) unless the fire fits the cone (see _report)
var run: RunController
var _t := 0.0
var _samples := 0
var _tick0 := 0                      # wall clock at the start of the sampling span, and the frames in it
var _frames := 0
var _acc := {}                       # Vector2i(r_step, a_step) -> summed heat
const WARM := 1.5                    # seconds of firing before sampling
const SPAN := 1.5                    # seconds of sampling
const R_STEP := 8.0
const A_STEP := 1.0                  # degrees


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.split("=")
		match kv[0]:
			"nozzle": nozzle = kv[1]
			"fuel": fuel = kv[1]
			"shot": shot = kv[1]
			"tag": tag = kv[1]
			"tongues": FireSim.tongues_on = kv[1] == "1"
			"fill": FireSim.TONGUE_FILL = float(kv[1])
			"steer": FireSim.STEER_FRAC = float(kv[1])
			"mix": FireSim.STEER_MIX = float(kv[1])
			"feed": FireSim.FEED_FRAC = float(kv[1])
			"cut": FireSim.REACH_CUT = float(kv[1])
			"cutrate": FireSim.REACH_COOL = float(kv[1])
			"q": sim_q = int(kv[1])
			"half": pass
			"shadow": FireSim.SHADOW = float(kv[1])
			"far": FireSim.FAR_LIGHT = float(kv[1])
			"rc": FireSim.RC = int(kv[1])
			"rcgain": FireSim.RC_GAIN = float(kv[1])
			"rcc": FireSim.RC_CASCADES = int(kv[1])
			"rcfade": FireSim.RC_FADE = float(kv[1])
			"rct0": FireSim.RC_T0 = float(kv[1])
			"rcevery": FireSim.RC_EVERY_FROM = int(kv[1])
			"rcdump": rcdump = kv[1]
			"moby": mob_y = float(kv[1])
			"mobx": mob_x = float(kv[1])
			"glow": glow = kv[1]
			"eride": FireSim.EMBER_RIDE = float(kv[1])
			"mobs": mobs = int(kv[1])
			"sharp": FireSim.SHARP = float(kv[1])
			"hvort": FireSim.HALF_VORT = float(kv[1])
			"ride": FireSim.RIDE = float(kv[1])
			"relief": FireSim.RELIEF = float(kv[1])
			"dsecs": FireSim.DETAIL_SECS = float(kv[1])
			"shot2": shot2 = kv[1]
			"check": check = true
	Settings.fire_quality = sim_q
	FireSim.auto_quality = false
	GameState.save_path = "user://fire_probe_save.json"
	GameState.new_game()
	var g := GameState
	g.plots[0] = {"open": true, "fuel": fuel, "level": 2, "tank_level": 1, "attach": [null, null, null, null]}
	var n := g.make_item(nozzle, 2, [])
	g.stash.append(n)
	g.equip(n["uid"])
	g.set_tank_fuel(0, fuel)
	RunController.sim_start_threat = 1.0
	g.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	run.player._mouse_aim = false
	for i in mobs:
		var e := Enemy.new()
		e.setup(EnemyDB.TYPES.keys()[i % EnemyDB.TYPES.size()], {"health": 1.17, "armor": 1.17, "shield": 1.17}, 10.0, 0.0, false, "", null)
		for pl in Enemy.POOLS:
			e.max_pools[pl] = 1.0e12
			e.pools[pl] = 1.0e12
		e.target = e.position
		e.position = run.player.muzzle_position() + Vector2(mob_x + 75.0 * i, mob_y + 26.0 * (i % 3))
		e.target = e.position + Vector2(-3000, 0)
		run.world.add_child(e)
		run.enemies.append(e)
		_mobs.append([e, e.position])


func _process(delta: float) -> void:
	if run == null or run.player == null:
		return
	_t += delta
	run._spawn_timer = 999.0
	var p := run.player
	var ft := p.thrower
	p.hp = Balance.PLAYER_MAX_HP
	ft.heat = 0.0
	ft.fuel[0] = float(ft.tanks[0]["capacity"])
	ft.bot_trigger = 1
	p.aim_deg = 0.0
	for m in _mobs:
		if is_instance_valid(m[0]):
			m[0].position = m[1]
			for pl in Enemy.POOLS:
				m[0].pools[pl] = 1.0e12
	if _t > WARM and _t < WARM + SPAN:
		if _tick0 == 0:
			_tick0 = Time.get_ticks_usec()
		_frames += 1
	if _t > WARM and _t < WARM + SPAN and Engine.get_process_frames() % 6 == 0:
		_sample()
	if shot != "" and _t >= WARM + SPAN * 0.5:
		get_viewport().get_texture().get_image().save_png(shot)
		shot = ""
	if glow != "" and _t >= WARM + SPAN * 0.5 and run.fire_sim._glow_vp:
		# the fire's light on its own (and what blocks it), blown up 4 times
		var gi: Image = run.fire_sim._glow_tex().get_image()
		gi.convert(Image.FORMAT_RGB8)
		gi.resize(gi.get_width() * 4, gi.get_height() * 4, Image.INTERPOLATE_NEAREST)
		gi.save_png(glow)
		if run.fire_sim._vis_vp:
			var oi: Image = run.fire_sim._vis_vp.get_texture().get_image()
			oi.convert(Image.FORMAT_RGBA8)
			oi.save_png(glow.replace(".png", "_occ.png"))
		glow = ""
	if rcdump != "" and _t >= WARM + SPAN * 0.5 and not run.fire_sim._rc_vps.is_empty():
		# the scene the cascades trace (RGB light, A solid) and cascade 0 (four blocks of probes), as 32-bit floats
		for pair in [["scene", run.fire_sim._rc_vps[0]], ["c0", run.fire_sim._rc_vps[-1]]]:
			var im: Image = (pair[1] as SubViewport).get_texture().get_image()
			im.convert(Image.FORMAT_RGBAF)
			var fa := FileAccess.open("%s_%s_%dx%d.f32" % [rcdump, pair[0], im.get_width(), im.get_height()], FileAccess.WRITE)
			fa.store_buffer(im.get_data())
			fa.close()
		rcdump = ""
	if shot2 != "" and _t >= WARM + SPAN * 0.5 + 0.1:
		get_viewport().get_texture().get_image().save_png(shot2)
		shot2 = ""
	if _t >= WARM + SPAN:
		_report()
		if not check:
			get_tree().quit()
		set_process(false)


func _sample() -> void:
	var fs := run.fire_sim
	var dye := fs._dye_vp.get_texture().get_image()
	var mz := run.player.muzzle_position()
	var aim := run.player.aim_radians()
	var reach := run.player.thrower.range_px
	var span := maxf(45.0, run.player.thrower.cone_deg * 0.75)
	_samples += 1
	var rs := int(reach * 1.3 / R_STEP)
	var aspan := int(span / A_STEP)
	for ri in range(1, rs + 1):
		for ai in range(-aspan, aspan + 1):
			var w := mz + Vector2.from_angle(aim + deg_to_rad(ai * A_STEP)) * (ri * R_STEP)
			var c := Vector2i(w / fs.cell_px)
			var h := 0.0
			if c.x >= 0 and c.y >= 0 and c.x < fs.grid.x and c.y < fs.grid.y:
				h = dye.get_pixelv(c).r
			var key := Vector2i(ri, ai)
			_acc[key] = float(_acc.get(key, 0.0)) + h


func _report() -> void:
	var ft := run.player.thrower
	var half := ft.cone_deg * 0.5
	var reach := ft.range_px
	var out := {}
	for thr in [0.12, 0.35]:
		var in_area := 0.0
		var in_hot := 0.0
		var out_hot := 0.0
		var far := 0.0
		for key in _acc:
			var r: float = key.x * R_STEP
			var a: float = absf(key.y * A_STEP)
			var h: float = _acc[key] / maxf(1.0, _samples)
			var inside := a <= half and r <= reach
			if inside:
				in_area += r
				if h >= thr:
					in_hot += r
			elif h >= thr:
				out_hot += r
			if h >= thr and a <= maxf(half, 6.0):
				far = maxf(far, r)
		out[thr] = [in_hot / maxf(1.0, in_area), out_hot / maxf(1.0, in_hot + out_hot), far / reach]
	var widths := []
	for frac in [0.25, 0.5, 0.75, 1.0]:
		var ri := int(round(reach * frac / R_STEP))
		var w := 0.0
		for key in _acc:
			if key.x == ri and _acc[key] / maxf(1.0, _samples) >= 0.12:
				w = maxf(w, absf(key.y * A_STEP))
		widths.append(w)
	var mz := run.player.muzzle_position()
	# (wall time a frame over the span: on a software renderer this follows the pixels drawn, so it compares
	# one set-up with another; it is not what a graphics chip would take)
	print("PROBE TIME %s q=%d step=%d %.1f ms a frame over %d frames" % [tag, sim_q, run.fire_sim.flow_step if run.fire_sim else 0, (Time.get_ticks_usec() - _tick0) / 1000.0 / maxf(1.0, _frames), _frames])
	if run.fire_sim.embers:
		var em: FireEmbers = run.fire_sim.embers
		print("PROBE AIR %s ahead of the nozzle (80, 160, 240 px): %s %s %s | above it: %s | embers %d" % [tag, em.air_at(mz + Vector2(80, 0)).round(), em.air_at(mz + Vector2(160, 0)).round(), em.air_at(mz + Vector2(240, 0)).round(), em.air_at(mz + Vector2(0, -150)).round(), em.count])
	print("PROBE %s nozzle=%s fuel=%s muzzle=%.0f,%.0f cone=%.0f range=%.0f samples=%d | faint(>=0.12): cover %.0f%% spill %.0f%% reach %.0f%% | solid(>=0.35): cover %.0f%% spill %.0f%% reach %.0f%% | half-width at 25/50/75/100%%: %s vs %.1f" % [
		tag, nozzle, fuel, mz.x, mz.y, ft.cone_deg, reach, _samples,
		100.0 * out[0.12][0], 100.0 * out[0.12][1], 100.0 * out[0.12][2],
		100.0 * out[0.35][0], 100.0 * out[0.35][1], 100.0 * out[0.35][2],
		str(widths), half])
	if check:
		# v0.6.9 targets: a wide cone's solid flame covers at least a third of it (today's: 5-12%),
		# hardly spills out of it and reaches 85-115% of the range; no solid flame past 115%
		# (faint heat isn't checked: Napalm, Lard and Fryer Oil throw burning liquid past the range)
		var ok: bool = out[0.35][2] <= 1.15
		if ft.cone_deg >= FireSim.TONGUE_FROM:
			ok = ok and out[0.35][0] >= 0.33 and out[0.35][1] <= 0.15 and out[0.35][2] >= 0.85
		print("PROBE CHECK %s" % ("ok" if ok else "FAIL"))
		get_tree().quit(0 if ok else 1)
		return
