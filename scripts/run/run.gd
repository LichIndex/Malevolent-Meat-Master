class_name RunController
extends Node2D
## One trip to a destination. Mutants grow health/armor/shields at the
## destination's rates. Kills drop raw meat, materials, ingredients and the
## named materials the Workbench builds with (v0.9.88: no parts); the truck's smoker
## cooks last run's sauced meat while you survive.

enum State { RUNNING, EXTRACTING, EXTRACTED, DEAD }

## Balance lab switches (dev/balance_lab.tscn). With `sim` on, everything that is
## only for eyes and ears is skipped (particles, numbers, banners, sounds,
## decals, shake, the result screen) and the run is seeded, so a headless
## bot can play many runs quickly and repeatably. Combat rules are unchanged.
static var sim := false
var eb_run := false                    # v0.9.38: the 8-Ball started this run (its Shoggoth drives; the result screen leaves by itself)
static var sim_seed := 0
static var demo_seed := 0            # v0.7.5: recordings seed a visible run so two of them match
## Lab/test only: start the run at this threat (Infested mutators included, as if
## the levels had been climbed). 0 = a normal run from threat 0.
static var sim_start_threat := 0.0
## v0.9.25, lab/test only: the mutator a run takes as chosen (MUTATOR_PICK_BONUS).
static var sim_mutator := ""
## v0.5: set at the start of each run. On = the live fire sim (FireSim) draws
## the flame; off (Settings: CLASSIC, or the balance lab) = the old particles.
static var live_fire := false

@onready var background: Sprite2D = $Background
@onready var decals: Node2D = $Decals
@onready var world: Node2D = $World
@onready var fx: Node2D = $FX
@onready var numbers: DamageNumbers = $Numbers
@onready var camera: Camera2D = $Camera2D
@onready var hud: RunHUD = $HUD

var state := State.RUNNING
var lo := {}
var dest_id := "outskirts"
var dest := {}
var dial := 0
var growth := {}
var player: Player
var effects: RunEffects
var fire_sim: FireSim
var enemies: Array[Enemy] = []
var rng := RandomNumberGenerator.new()
var plain_rng := RandomNumberGenerator.new()
## v0.6: spawns and Infested mutators draw from their own generators, so two
## builds on the same seed meet the same horde (the lab compares builds on
## common seeds). Loot and everything else stay on rng.
var spawn_rng := RandomNumberGenerator.new()
var jitter_rng := RandomNumberGenerator.new()   # v0.6.2: mutant speed jitter and wobble
var mut_rng := RandomNumberGenerator.new()
var flare_rng := RandomNumberGenerator.new()  # flare-up rolls (their own, so nothing else shifts)
var flares := 0                               # units that flared this run
var flare_tries := 0                          # units that could have (landed in range)
var t5fx_n := 0
var bosses_seen := 0                          # v0.9.43: bosses that came (the lab reads it beside the bosses killed)
var level_t := -99.0                          # v0.9.42: when the threat level last rose (One More Round)
var cond := {"vol": 0, "hot": 0, "land": 0, "close": 0, "far": 0, "elite": 0}   # v0.9.34: how much of the fuel met each condition (the run summary shows them)
var boss_rng := RandomNumberGenerator.new()   # v0.9.3: map bosses (their own rolls, so the waves stay as they were)
var boss: Enemy = null                        # the boss alive, if any
var boss_kills := 0
var reactions: RunReactions                   # v0.9.4: fuel reactions
var set_rules: RunSetRules                    # v0.9.39: the rules of the sets outside the styles
var xr: RunExoticRules                        # LAB (exotics0940): the reworked exotics' rules
var arch_rules: RunArchRules                  # LAB (archetypes): Breaker, Reactor, and Combo rules
var contacts := 0                             # v0.9.39: mutants that reached the pig (tests and the lab read it)
var lab_state := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]      # LAB: ticks, streak sum, ticks at the flow cap, heat share sum, firing ticks, heat share sum while firing
var _age_credit := {}                         # LAB ("age_pass"): mutant instance id -> seconds of age passed on to it
var age_passed := 0
var _trophies := 0                            # LAB ("trophy"): elites and bosses killed this run
var _rad_age := [0.12, 0.8]                   # Fallout: Rad Syrup's aging (per second, cap)
var _boss_beat := 0                           # v0.9.18: the threat level the next boss comes at (0 = none)
var _boss_warned := false                     # its warning line has shown
var flux_won := 0                             # v0.9.18: Flux from bosses

var elapsed := 0.0
var start_elapsed := 0.0             # v0.7.7: where the clock started (a START THREAT dial run)
var start_threat := 0                # v0.7.7: the dial's threat for this run (0 = from the start)
var clock := 0.0
var threat := 0.0
var threat_level := 0
var extract_timer := 0.0
var kills := 0
var elite_kills := 0                 # v0.7.2: for the career journal
var rep_weight := 0.0                 # v0.7.7: kills by their loot weight (the turf's reputation)
var raw := {}                        # "cut@value" -> [qty, value]
var mats := {"scrap": 0.0, "bits": 0.0, "chem": 0.0}
var ings := {}
var exo := {}                        # v0.7.8: exotic materials (at their own destinations)
var named := {}                      # v0.9.88: named materials won this run (RecipeDB ids -> count)
var _place_due := -1.0               # v0.9.88: the threat at which the next elite killed carries the place's material
var blueprint := ""
var bp_info := {}
var smoker_total := 0
var fried := {}                      # "cut@value" -> [qty, value]: Fryer Oil cuts, already cooked
var mutagen := 0
# v0.4 endgame: Infested levels (past EndgameDB.INFESTED_FROM) and the weekly Gauntlet add mutators
var mutators: Array = []
var chosen_mutator := ""              # v0.9.25: the mutator the Map offered and the player took (MUTATOR_PICK_BONUS)
var extract_quiet := false            # v0.9.25: E a second time before the horn: a quiet exit (plain meat, no horn wave)
var horned := false                   # the horn has sounded: the last HOT_WINDOW s, triple meat
var gauntlet := false
var rule := ""                        # v0.9.28: the map's theme rule (WorldDB.rule_of; "" in none)
var plates_broken := 0                # Plates burned off this run
var rad_jolts := 0                    # Radiation jolts taken this run
var _front := 0                       # Two fronts: which edge the next lone mutant takes
var _count_mult := 1.0
var _health_mult := 1.0
var _elite_mult := 1.0
var _shield_regen := 0.0

var _spawn_timer := 1.2
var _wave_owed := 1.0                 # v0.9.63: the crowd the next gap owes (a multiplier past the cap comes sooner, not bigger)
var _ord_weight := 1.0                # v0.9.63: what an ordinary mutant's loot counts for (Balance.loot_weight, and the elites' share of the wave)
var _elite_weight := 1.0              # v0.9.63: what an elite's loot counts for when ELITE_SHARE_MAX holds their number down
var _pile: Array[Enemy] = []          # v0.9.63: mutants standing at the truck, in the order they came: they bite in turn
var _bite_t := 0.0                    # seconds until the next bite may land (Balance.BITE_EVERY after each)
var next_wave: Array = []              # v0.9.25: the wave coming, planned when the timer is set: [{type, elite}]
var _hud_ready := false
var _early_banner: Array = []
var _tick_acc := 0.0
var _shake := 0.0
var truck: Sprite2D                  # v0.8.7: the MEAT truck, parked under the pig (null in the lab)
var _engine_t := 0.0                 # v0.8.7: smoke puffs while the engine starts
var _engine_caught := false
var _truck_off := Vector2.ZERO       # the truck sprite's own offset (its origin), shudder added on top
var truck_cat: Sprite2D = null       # the chef cat in the serving window (v0.9.61: his own sprite, two poses)
var truck_rail: Sprite2D = null      # v0.9.61: the deck's rail, drawn over the pig's feet
var _rail_off := Vector2.ZERO
var _cat_t := 0.0
var _cat_walk := 0                   # -1 / 0 / 1
var _cat_x := 0.0                    # screen px from his spot
var _cat_decide := 2.0
var _cat_duck := 0.0                 # s left of ducking under the counter (the pig was just hit)
var _cat_win := Vector2.ZERO         # the window he shows in, in the truck's px
var _cat_down := 0.0                 # 0 up .. 1 fully down
const CAT_RANGE := 16.0              # how far he pads either side of his spot (screen px)
const CAT_DUCK := 34.0               # how far down he ducks (screen px)
var _finished := false
var _add_mat: CanvasItemMaterial
var run_log: RunLog                  # v0.7.1: this run's part of the debug log (null when it's off)
var remote: ShoggothRemote           # v0.7.3: Shoggoth Remote Control (null in the balance lab)


## v0.9.56: the fight shows more on a bigger screen. The ground stays at the bottom and the truck at the
## left; the view opens to the right and upward. The backdrop repeats to the right (every other copy
## mirrored, so the joins match) and its top row carries on up as sky. Mutants appear just past the
## right edge, wherever that is.
var _bg_more: Array = []
var _sky: ColorRect
var _bg_scale := 1.0                  # the backdrop's scale in field units (v0.9.63: its manifest scale x BG_FIT)
var _field_top := 400.0              # v0.9.60: the far edge of the field here (Balance.ARENA_TOP, or lower where a backdrop has less ground)
var _bg_ground := 0.0                # px of flat ground along the backdrop's bottom (0: it does not say)
## v0.9.63: a backdrop's manifest scale was picked for a 720-tall screen. On the 1080 screen the
## painting is drawn at 0.9 of its own size (0.6 field units a px), so its painted ground is as
## tall as the lanes (the bottom third) and nearly all of the painting shows.
const BG_FIT := 0.8
const VIEW_LEFT := 30.0             # v0.9.62: px of the world left of x 0 that the view takes in
const GROUND_FEET := 8.0             # px of painted ground kept above the far lane
var _shog_took := 0                  # v0.9.63: cuts the Shoggoth took while its feed line is still showing (one line, counting up)
var _view := Vector2(1280, 720)       # v0.9.63: how much of the field the screen shows (field units)
var field_scale := 1.0               # v0.9.63: screen px a field unit (Balance.FIELD on a 1920 x 1080 screen or bigger)
var _bg_own := false                 # this place has its own backdrop (not the old shared wasteland)


func _fit_view(s: Vector2) -> void:
	if not is_inside_tree():
		return
	# v0.9.63: the field is drawn Balance.FIELD times bigger than its own units on the native
	# 1920 x 1080 screen; a smaller screen draws it smaller so the whole field still shows; a bigger
	# one shows more of it. Everything below is in field units.
	field_scale = Balance.FIELD * minf(1.0, minf(s.x / Balance.NATIVE.x, s.y / Balance.NATIVE.y))
	if s.y > Balance.NATIVE_MOST.y:      # past 1440 tall (4K) the field grows with the screen instead of showing a postage stamp
		field_scale = Balance.FIELD * s.y / Balance.NATIVE_MOST.y
	scale = Vector2.ONE * field_scale
	if numbers != null:
		numbers.field = Balance.FIELD
		numbers.scale = Vector2.ONE / Balance.FIELD
	var w := maxf(1280.0, s.x / field_scale)
	var h := maxf(720.0, s.y / field_scale)
	# v0.9.62: the view sits VIEW_LEFT px further left than the field's own zero, so the roof tanks
	# behind the pig are on screen. Nothing in the fight moves: only what is looked at.
	camera.position = Vector2(-VIEW_LEFT, 720.0 - h)
	_view = Vector2(w, h)
	if fire_sim != null:                 # v0.9.63: the fire and smoke cover all of the field the screen shows
		fire_sim.fit(Vector2(w - VIEW_LEFT, h))
	Balance.SPAWN_X = maxf(Balance.SPAWN_X_BASE, w - VIEW_LEFT + 130.0)
	if background == null or background.texture == null:     # (v0.9.57: a place with no backdrop still gets the wider field)
		return
	# v0.9.59: the backdrop sits with its bottom-left corner at the screen's, at its own scale; a
	# screen taller than it scales it up to cover, so there is no flat sky above a place's painting.
	var sc := _bg_scale
	if _bg_own:
		sc = maxf(_bg_scale, h / float(background.texture.get_height()))
	background.scale = Vector2.ONE * sc
	var tw := float(background.texture.get_width()) * sc
	var th := float(background.texture.get_height()) * sc
	background.position = Vector2(-VIEW_LEFT, 720.0 - th)
	var need := int(ceil(w / tw)) - 1
	while _bg_more.size() < need:
		var b := Sprite2D.new()
		b.texture = background.texture
		b.centered = false
		b.modulate = background.modulate
		b.texture_filter = background.texture_filter
		b.z_index = background.z_index
		b.flip_h = _bg_more.size() % 2 == 0
		background.get_parent().add_child(b)
		background.get_parent().move_child(b, background.get_index() + 1)
		_bg_more.append(b)
	for i in _bg_more.size():
		_bg_more[i].scale = background.scale
		_bg_more[i].position = background.position + Vector2(tw * (i + 1) - (i + 1), 0)
	if h > th + 0.5:
		if _sky == null:
			_sky = ColorRect.new()
			_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_sky.z_index = background.z_index
			var img := background.texture.get_image()
			if img.is_compressed():
				img.decompress()
			var c := Color(0, 0, 0)
			var n := 0
			for x in range(0, img.get_width(), 16):
				c += img.get_pixel(x, 0)
				n += 1
			_sky.color = Color(c.r / n, c.g / n, c.b / n) * background.modulate
			_sky.color.a = 1.0
			background.get_parent().add_child(_sky)
			background.get_parent().move_child(_sky, background.get_index())
		_sky.position = Vector2(-VIEW_LEFT, 720.0 - h)
		_sky.size = Vector2(tw * (_bg_more.size() + 1), h - th + 2.0)
	if _sky != null:
		_sky.visible = h > th + 0.5



## v0.9.60: the screen y where this place's painted ground starts, at the backdrop's own scale (a
## taller screen scales the backdrop up, which only adds ground). 0 where the backdrop does not say.
func ground_top() -> float:
	return 720.0 - _bg_ground * _bg_scale if _bg_ground > 0.0 else 0.0


## Says how many px of flat ground the backdrop has along its bottom (at the painting's own size)
## and puts the field's far edge on it.
func set_ground(px: float) -> void:
	_bg_ground = maxf(0.0, px)
	_field_top = Balance.ARENA_TOP
	if _bg_ground > 0.0:
		_field_top = minf(Balance.ARENA_BOTTOM - 120.0, maxf(Balance.ARENA_TOP, ground_top() + GROUND_FEET))


func _exit_tree() -> void:
	Balance.SPAWN_X = Balance.SPAWN_X_BASE


func _ready() -> void:
	Enemy.tally = {}                 # v0.9.67: the run's damage by channel
	Enemy.tally_boss = {}
	Enemy.tally_fuel = {}
	Enemy.tally_fuel_boss = {}
	if sim:
		rng.seed = sim_seed
		seed(sim_seed)               # cosmetic randomness (v0.6.2: enemy jitter has its own jitter_rng)
	elif demo_seed != 0:
		rng.seed = demo_seed
		seed(demo_seed)
	else:
		rng.randomize()
	if not sim:                      # v0.9.63: things on the field keep their own size (see _own_size)
		for holder in [world, fx, decals]:
			holder.child_entered_tree.connect(_own_size)
	spawn_rng.seed = rng.seed ^ 0x5eed5
	plain_rng.seed = rng.seed ^ 0x91a1b6       # v0.9.91 (B6): its own stream, so the fight's rolls are the ones they were
	mut_rng.seed = rng.seed ^ 0x3a7a7
	boss_rng.seed = rng.seed ^ 0xb0557
	flare_rng.seed = rng.seed ^ 0xf1a4e
	# v0.6.2: mutant speed jitter and wobble, seeded like the global generator they used
	# (so lab runs keep v0.6.1's hordes), but no longer shared with Burning Man or unseeded
	jitter_rng.seed = rng.seed
	lo = GameState.compute_loadout()
	reactions = RunReactions.new(self)
	set_rules = RunSetRules.new(self)
	xr = RunExoticRules.new(self)
	arch_rules = RunArchRules.new(self)
	var rm: Dictionary = FuelDB.FUELS.get("fuel_rad", {}).get("mechanics", {})
	_rad_age = [float(rm.get("age_bonus", 0.12)), float(rm.get("age_cap", 0.8))]
	for t0 in lo["tanks"]:               # LAB candidate ("long_barrel", "long_narrow"): the flame reaches that much further and is that much narrower
		if t0["behaviors"].has("long_barrel"):
			lo["range"] = float(lo["range"]) * (1.0 + float(t0["behaviors"]["long_barrel"]))
			lo["cone"] = float(lo["cone"]) * (1.0 - float(t0["behaviors"].get("long_narrow", 0.0)))
			break
	gauntlet = GameState.gauntlet_armed
	if not gauntlet:
		GameState.apply_feast(lo)          # v0.8.2: the feast eaten before this run
	# v0.6.2: a Gauntlet run is this week's place with the dial at 0, the same for everyone
	# (it used your destination, stale if the week rolled over, and your own heat dial)
	dest_id = String(GameState.gauntlet_week()["dest"]) if gauntlet else GameState.destination
	dest = WorldDB.DESTINATIONS[dest_id]
	dial = 0                                     # (v0.9.11: the heat dial is gone)
	rule = WorldDB.rule_of(dest_id)              # v0.9.28: the theme's rule
	for p in Enemy.POOLS:
		growth[p] = GameState.growth(dest_id, p)
	bp_info = GameState.blueprint_for_dest(dest_id)
	smoker_total = GameState.smoker_count()
	_add_mat = CanvasItemMaterial.new()
	_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	# v0.9.59: every place has its own backdrop, scaled so its ground is the field (_fit_view places it).
	# (Before: one wasteland for all sixteen, tinted with the place's colour.)
	var bg_id := "bg_" + dest_id
	var own := Art.has_sprite(bg_id)
	if not own:
		bg_id = "bg_wasteland"
	background.texture = Art.texture(bg_id)
	background.centered = false
	_bg_scale = Art.scale_of(bg_id) * BG_FIT
	_bg_own = own
	# v0.9.60: mutants keep to the painted ground. A backdrop says how much flat ground it has; the
	# far edge of the field is never above where that ground starts (plus a little, for their feet).
	# Every backdrop made so far has ground for the whole field, so the lanes are where they were.
	set_ground(float(Art.def(bg_id).get("ground", 0)) if own else 0.0)
	if own:
		background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR     # (drawn a little smaller than painted; v0.9.62: without mipmaps, which softened it)
	background.modulate = Color.WHITE if own else Color(dest["tint"])
	Settings.screen_resized.connect(_fit_view)       # v0.9.56: a bigger screen shows more of the field
	_fit_view(Settings.screen_size())

	effects = RunEffects.new()
	effects.run = self
	add_child(effects)
	move_child(effects, fx.get_index())

	live_fire = not sim and Settings.fire_quality > 0
	if not sim:
		# v0.8.7: the truck is parked from the start, the pig on its roof (its deck point is
		# where he stands), his tanks in their rack behind him
		truck = Art.make_static("meat_truck")
		truck.name = "MeatTruck"
		truck.position = Balance.PLAYER_POS
		_truck_off = truck.offset
		world.add_child(truck)
		_add_truck_cat()
	player = Player.new()
	player.position = Balance.PLAYER_POS
	player.setup(lo)
	player.death_save = set_rules.death_save        # v0.9.39: Oven Mitts' Second Wind
	player.rng.seed = rng.seed ^ 0xb0b5      # v0.6.2: Burning Man rolls on the run's seed
	world.add_child(player)
	if truck != null and Art.has_sprite("meat_truck_rail"):
		# v0.9.61: he stands inside the deck's rail: the rail is drawn again over his feet
		truck_rail = Art.make_static("meat_truck_rail")
		truck_rail.name = "TruckRail"
		truck_rail.position = truck.position
		_rail_off = truck_rail.offset
		world.add_child(truck_rail)
	player.thrower.units_fired.connect(_on_units_fired)
	if xr.any:
		player.thrower.xr = xr
		player.thrower.ran_dry.connect(func(): xr.on_dry(player.thrower))
	player.thrower.ran_dry.connect(func(): _banner("OUT OF FUEL!", UITheme.BAD, 0.8))
	player.thrower.swapped.connect(func(i): _banner(String(lo["tanks"][i]["name"]).to_upper(), lo["tanks"][i]["color"], 0.6))
	player.died.connect(_on_player_died)
	player.damaged.connect(_on_player_damaged)
	player.heat_damaged.connect(_on_heat_damaged)
	player.thrower.vented.connect(_on_vented)
	player.thrower.swap_pool.connect(_on_swap_pool)
	player.thrower.locked.connect(_on_locked)                  # v0.9.9: the hold limit
	player.thrower.burst.connect(_on_burst)                    # v0.9.9: Backfire, the Pit Boss set
	if live_fire:
		fire_sim = FireSim.new()
		fire_sim.setup(self, Settings.fire_quality)
		fire_sim.fit(Vector2(_view.x - VIEW_LEFT, _view.y))
		add_child(fire_sim)
		move_child(fire_sim, fx.get_index())
	if gauntlet:
		_start_gauntlet()
	elif sim_start_threat > 0.0:
		elapsed = sim_start_threat * Balance.THREAT_INTERVAL
		threat = sim_start_threat
		threat_level = int(threat)
		for lvl in range(EndgameDB.INFESTED_FROM + 1, threat_level + 1):
			_add_mutator(_pick_mutator())
	elif GameState.run_start_threat(dest_id) > 0:                    # (v0.9.25: a sim run with the dial set takes it too, for the tests)
		# v0.7.7: the map's START THREAT dial skips the opening waves (the smoker still needs
		# COOK_TIME of survival: it counts from here). v0.8.4: an 8-Ball run may pick it itself.
		start_threat = GameState.run_start_threat(dest_id)
		elapsed = float(start_threat) * Balance.THREAT_INTERVAL
		start_elapsed = elapsed
		threat = float(start_threat)
		threat_level = start_threat
		for lvl in range(EndgameDB.INFESTED_FROM + 1, threat_level + 1):
			_add_mutator(_pick_mutator())
		_early_banner = ["%s · STARTING AT THREAT %d · WARM-UP WAVE: DOUBLE MEAT FOR %d S" % [String(dest["name"]).to_upper(), start_threat, int(Balance.THREAT_INTERVAL)], UITheme.HOT, 2.4]
	# v0.9.25: the mutator the Map offered for this run (from best threat MUTATOR_PICK_FROM here): +25% drops and meat
	if not gauntlet and GameState.mutator_offered(dest_id) and GameState.run_mutator != "" and EndgameDB.MUTATORS.has(GameState.run_mutator):
		chosen_mutator = GameState.run_mutator
		_add_mutator(chosen_mutator, true)
	elif sim and sim_mutator != "" and EndgameDB.MUTATORS.has(sim_mutator):
		chosen_mutator = sim_mutator
		_add_mutator(chosen_mutator, true)
	_boss_beat = BossDB.next_beat(threat_level)      # v0.9.18: the first boss beat past where the run starts

	if sim:
		hud.visible = false
		hud.process_mode = Node.PROCESS_MODE_DISABLED
		numbers.process_mode = Node.PROCESS_MODE_DISABLED
		return
	hud.setup(self)
	_hud_ready = true
	if DebugLog.enabled:
		run_log = RunLog.new()
		add_child(run_log)
		run_log.setup(self)
	remote = ShoggothRemote.new()
	add_child(remote)
	eb_run = GameState._eb_run and GameState.eightball_on()
	remote.setup(self, GameState.remote_on or eb_run)     # v0.7.7: the 8-Ball's runs are Shoggoth runs (v0.9.38: a run you start yourself is yours)
	remote.toggled.connect(hud.on_remote_toggled)
	if _early_banner.is_empty():
		_banner(String(dest["name"]).to_upper(), UITheme.ACCENT, 1.6)
	else:
		_banner(_early_banner[0], _early_banner[1], _early_banner[2])
	if rule != "" and not sim:
		var th: Dictionary = WorldDB.THEMES[String(dest.get("theme", "balanced"))]
		hud.rule_line(String(th["rule_name"]).to_upper(), String(th["rule_desc"]).to_upper(), Color(th["color"]))


## v0.9.63: whatever is put on the field is drawn at its own size, not enlarged with the field
## (the field's root is scaled; each thing on it is scaled back). The fire and the backdrop are the
## field itself and are not.
func _own_size(n: Node) -> void:
	if n is Node2D and not n.has_meta("field"):
		(n as Node2D).scale /= Balance.FIELD
	elif n is Control:
		(n as Control).scale /= Balance.FIELD


## A point on the screen (the HUD's px) as a place on the field.
func field_at(screen: Vector2) -> Vector2:
	return to_local(get_canvas_transform().affine_inverse() * screen)


func _process(delta: float) -> void:
	if not sim:
		_update_shake(delta)
	if truck_rail != null and truck != null:            # v0.9.63: the deck's rail goes wherever the truck goes (it stayed behind when the truck left)
		truck_rail.position = truck.position
		truck_rail.offset = _rail_off + (truck.offset - _truck_off)
		truck_rail.modulate = truck.modulate
		truck_rail.visible = truck.visible
	match state:
		State.RUNNING, State.EXTRACTING:
			_combat(delta)
		State.DEAD:
			for e in enemies:
				e.advance(delta * 0.5, clock, false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("extract") and state == State.RUNNING:
		start_extraction()
	elif event.is_action_pressed("extract") and state == State.EXTRACTING:
		quiet_exit()
	elif event.is_action_pressed("remote") and remote and (state == State.RUNNING or state == State.EXTRACTING):
		remote.toggle()


func cook_frac() -> float:
	return clampf((elapsed - start_elapsed) / Balance.COOK_TIME, 0.0, 1.0)


func _banner(text: String, color: Color, duration: float) -> void:
	if sim:
		return
	if not _hud_ready:              # v0.6.2: the Gauntlet set-up banners came before the HUD existed (4 errors a start)
		_early_banner = [text, color, duration]
		return
	hud.banner(text, color, duration)


func _sfx(id: String, volume_db := 0.0, pitch_jitter := 0.08, min_gap := 0.03) -> void:
	if not sim:
		Sfx.play(id, volume_db, pitch_jitter, min_gap)


func _num(pos: Vector2, text: String, color: Color, size := 20, life := 0.8, rise := 40.0) -> void:
	if not sim:
		numbers.add(pos, text, color, size, life, rise)


## v0.9.63: a line for the HUD's feed (what dropped, what the Shoggoth took): it was floating text
## over the field.
## `key`: lines with the same key replace each other (the Shoggoth's running total).
func _feed(text: String, color: Color = Color.WHITE, key := "") -> void:
	if not sim and _hud_ready:
		hud.feed(text, color, key)


func raw_count() -> int:
	var n := 0
	for k in raw:
		n += int(raw[k][0])
	return n


## v0.9.42: a five-piece effect's condition on the volley (Balance.T5FX_DEF "when").
func _fx_when(when: String, th, tank: int) -> bool:
	match when:
		"hot":
			return th.heat >= th.heat_cap * 0.5
		"cool":
			return th.heat < th.heat_cap * 0.5
		"low":
			return float(th.fuel[tank]) < float(th.tanks[tank]["capacity"]) * 0.5
		"swap":
			return th._clock - th._last_swap <= Balance.T5FX_SWAP_WINDOW
		"round":
			return clock - level_t <= Balance.T5FX_ROUND_WINDOW
		"streak":                      # LAB (archetypes, the Frenzy): the kill streak at Balance.T5FX_STREAK or more
			return streak_now(Balance.STREAK_HOLD, Balance.STREAK_DECAY) >= Balance.T5FX_STREAK
	return true


## v0.9.42: does this mutant fit a five-piece effect's target? (Balance.T5FX_DEF "target".)
func _fx_fits(e: Enemy, target: String, dist: float, reach: float, is_front: bool) -> bool:
	match target:
		"far":
			return dist >= Balance.FAR_FROM
		"cold":
			return e.slow > 0.0 or e.stun > 0.0
		"sear":
			return dist >= reach * Balance.T5FX_SEAR_FROM
		"seam":
			return float(e.pools["shield"]) > 0.0 or float(e.pools["armor"]) > 0.0
		"plate":
			return e.stack_count() >= Balance.T5FX_PLATE_STACKS
		"eureka":
			for rid in e.react_t:
				if clock - float(e.react_t[rid]) <= Balance.T5FX_EUREKA_WINDOW:
					return true
			return false
		"close":
			return is_front or dist <= 220.0 + e.radius
		"elite":
			return e.elite
	return true


# ======================================================================= combat loop
func _combat(delta: float) -> void:
	elapsed += delta
	clock += delta
	threat = elapsed / Balance.THREAT_INTERVAL
	if int(threat) > threat_level:
		threat_level = int(threat)
		level_t = clock
		set_rules.level_up()
		_banner("THREAT LEVEL %d" % threat_level, UITheme.HOT, 1.4)
		_sfx("threat_up", -2.0, 0.0)
		if threat_level > EndgameDB.INFESTED_FROM and not gauntlet:
			_add_mutator(_pick_mutator())
		if not bp_info.is_empty() and blueprint == "" and threat_level >= int(bp_info["threat"]):
			blueprint = bp_info["fuel"]
			_banner("STILL BLUEPRINT: " + String(FuelDB.FUELS[blueprint]["name"]).to_upper(), UITheme.GOOD, 2.5)
			_sfx("crate", 0.0, 0.0)

	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_wave()
		# v0.9.63: a wave, then a lull. A crowd multiplier that would send more than WAVE_CAP at once
		# (a mutator, the flood rule) brings the next wave sooner instead: `_wave_owed` is how many
		# times the usual number of mutants the next gap owes.
		var interval := 60.0 / maxf(0.5, Balance.WAVES_PER_MIN) / maxf(1.0, _wave_owed)
		_wave_owed = 1.0
		_spawn_timer = interval * spawn_rng.randf_range(0.85, 1.15)
		next_wave = _plan_wave()                                       # v0.9.25: the HUD reads it WAVE_WARN s ahead

	# v0.9.18: a map boss on a beat: every BossDB.every() threat levels, a warning BOSS_WARN s before
	if state == State.RUNNING and _boss_beat > 0:
		if not _boss_warned and threat >= float(_boss_beat) - Balance.BOSS_WARN / Balance.THREAT_INTERVAL:
			_boss_warned = true
			_banner("%s IS COMING" % BossDB.boss_name(dest_id).to_upper(), BossDB.color(dest_id), 2.5)
			_sfx("threat_up", -4.0, -0.3)
		if threat_level >= _boss_beat and (boss == null or boss.dead):
			_spawn_boss()
			_boss_beat = BossDB.next_beat(_boss_beat)
			_boss_warned = false

	_tick_acc += delta
	while _tick_acc >= Balance.TICK_INTERVAL:
		_tick_acc -= Balance.TICK_INTERVAL
		_dot_tick(clock - _tick_acc)

	set_rules.frame(delta)
	if xr.any:
		xr.frame(delta)
	var hell: bool = lo.get("hellmouth", false)
	var cooked: Array[Enemy] = []
	for e in enemies:
		_rule_events(e)                       # v0.9.28: plates off, shields popped
		if e.advance(delta, clock, hell):
			# v0.9.63: a mutant at the truck waits its turn (it can still be burnt); see _bites
			if not e.at_truck:
				# v0.9.65: Oven Mitts reads a mutant the moment it arrives, as it did before the bite clock.
				# (Read at its bite, after its wait in the fire, nearly every one was "cooked": lab dmg0965.)
				if not e.boss and set_rules.contact(e):
					cooked.append(e)
					continue
				e.at_truck = true
				e.bite_wait = Balance.BITE_WINDUP
				_pile.append(e)
			e.bite_wait = maxf(0.0, e.bite_wait - delta)
	for e in cooked:
		enemies.erase(e)
		contacts += 1
		e.vanish()
	_bites(delta)

	if state == State.EXTRACTING:
		extract_timer -= delta
		_engine(delta)
		if not horned and not extract_quiet and extract_timer <= set_rules.hot_window(Balance.HOT_WINDOW):
			_horn()                                   # v0.9.25: the last HOT_WINDOW s: all in
		if extract_timer <= 0.0:
			if set_rules.encore():                # v0.9.39: Last Call: the horn again, another 30 s
				extract_timer = Balance.EXTRACTION_TIME
				horned = false
			else:
				_extraction_complete()
	_truck_cat_idle(delta)


## v0.9.28 (E1): what a theme's rule does to a mutant the moment it pops a shield or loses its plate.
func _rule_events(e: Enemy) -> void:
	if xr.any:
		if e.shield_event:
			xr.shell_broke(e, "shield")
		if e.armor_event:
			xr.shell_broke(e, "armor")
	if set_rules.any:
		if e.shield_event:
			set_rules.shell_broke(e, "shield")
		if e.armor_event:
			set_rules.shell_broke(e, "armor")
	if arch_rules.any:
		arch_rules.rule_events(e)
	e.armor_event = false
	if e.shield_event:
		e.shield_event = false
		if rule == "radiation" and player != null and player.hp > 0:
			var th := player.thrower
			th.heat = minf(th.heat_cap, th.heat + th.heat_cap * Balance.RULE_RAD_HEAT)
			rad_jolts += 1
			_num(e.position + Vector2(0, -e.height - 10), "RAD", UITheme.SHIELD, 18, 0.7, 30.0)
	if e.plate_event:
		e.plate_event = false
		e.stun = maxf(e.stun, Balance.RULE_PLATE_STUN)
		mats["scrap"] += Balance.RULE_PLATE_SCRAP * e.loot_mult
		plates_broken += 1
		_num(e.position + Vector2(0, -e.height - 10), "PLATE OFF", UITheme.ARMOR, 18, 0.8, 34.0)
		if run_log:
			run_log._ev("RULE", "plate off: %s at threat %d" % [e.type_id, threat_level])


## v0.9.25: the make-up of the next wave (its count, types and elites), rolled when the spawn timer is
## set so the HUD can announce it WAVE_WARN s ahead; _spawn_wave spawns what was planned.
func _plan_wave(mult := 1.0, horn := false) -> Array:
	# v0.9.63: a wave is Balance.wave_size(threat) mutants. A crowd multiplier (a mutator, the flood
	# rule, the horn) raises it only as far as the cap (the horn's own, bigger cap); what is left over
	# brings the next wave sooner (_wave_owed).
	var base := Balance.wave_size(threat)
	var want := float(base) * _count_mult * (1.0 if horn else mult)
	if rule == "flood":
		want += float(Balance.RULE_FLOOD_EXTRA)
	var cap := Balance.HORN_WAVE if horn else Balance.WAVE_CAP
	if horn:
		want = maxf(want, float(Balance.HORN_WAVE))
	var count := clampi(int(floor(want)) + (1 if spawn_rng.randf() < want - floor(want) else 0), 1, cap)
	if not horn:
		_wave_owed = maxf(1.0, want / float(count))
	# v0.9.63: as many elites a minute as the old crowds had, as far as ELITE_SHARE_MAX of a wave; past
	# that each elite carries the others' loot (its loot weight)
	var elite_want := (Balance.ELITE_CHANCE_BASE + Balance.ELITE_CHANCE_PER_THREAT * threat) * _elite_mult * Balance.TUNE_ELITES \
			* Balance.legacy_rate(threat) / Balance.wave_rate(threat)
	var elite_chance := minf(Balance.ELITE_SHARE_MAX, elite_want)
	_elite_weight = maxf(1.0, elite_want / maxf(0.001, elite_chance))
	# ordinary mutants give up more of a wave to elites than the old crowds did: each one left counts for that too
	var elite_old := minf(0.95, (Balance.ELITE_CHANCE_BASE + Balance.ELITE_CHANCE_PER_THREAT * threat) * _elite_mult * Balance.TUNE_ELITES / Balance.crew_share(threat))
	_ord_weight = Balance.loot_weight(threat) * (1.0 - elite_old) / (1.0 - elite_chance)
	var plan := []
	for i in count:
		var type_id := EnemyDB.pick(threat, spawn_rng, dest["roster"])
		plan.append({"type": type_id, "elite": spawn_rng.randf() < elite_chance})
	return plan


## v0.9.25: the planned wave by the pool that matters: {"flesh": n, "shield": n, "armor": n}.
func next_wave_pools() -> Dictionary:
	var out := {"flesh": 0, "shield": 0, "armor": 0}
	for w in next_wave:
		var t: Dictionary = EnemyDB.TYPES[w["type"]]
		if float(t["shield"]) > 0.0:
			out["shield"] += 1
		elif float(t["armor"]) > 0.0:
			out["armor"] += 1
		else:
			out["flesh"] += 1
	return out


## Seconds until the planned wave.
func wave_in() -> float:
	return maxf(0.0, _spawn_timer)


func _spawn_wave(force := false) -> void:
	var plan: Array = next_wave if not next_wave.is_empty() else _plan_wave()
	next_wave = []
	# v0.9.63: never more than ALIVE_CAP ordinary mutants alive: a wave sends what there is room for
	# (the horn's wave may go over by its own size)
	var room := Balance.ALIVE_CAP - _alive_ordinary() + (Balance.HORN_WAVE if force else 0)
	if room <= 0 or enemies.size() >= Balance.MAX_ENEMIES:
		return
	if plan.size() > room:
		plan = plan.slice(0, room)
	var speed_mult := minf(Balance.SPEED_GROWTH_CAP, 1.0 + Balance.SPEED_GROWTH_PER_THREAT * threat)
	var tough := Balance.wave_tough(threat) * Balance.toughness()
	speed_mult *= Balance.TUNE_SPEED
	var base_y := spawn_rng.randf_range(_field_top, Balance.ARENA_BOTTOM)
	var spread := 50.0
	var tspread := 36.0
	if rule == "flood":                         # v0.9.28: one lane a wave, tight
		base_y = [_field_top + 40.0, (_field_top + Balance.ARENA_BOTTOM) * 0.5, Balance.ARENA_BOTTOM - 40.0][spawn_rng.randi_range(0, 2)]
		spread = Balance.RULE_FLOOD_SPREAD
		tspread = 10.0
	for i in plan.size():
		var e := Enemy.new()
		var type_id: String = plan[i]["type"]
		e.setup(type_id, growth, threat, speed_mult, bool(plan[i]["elite"]), EnemyDB.pick_art(type_id, spawn_rng, BossDB.theme_of(dest_id)), jitter_rng)
		if rule == "plates" and e.max_pools["armor"] > 0.0:     # v0.9.28: a plate on every armored mutant
			e.plate = true
			e.max_pools["armor"] *= Balance.RULE_PLATE_ARMOR
			e.pools["armor"] = e.max_pools["armor"]
		if _health_mult != 1.0:
			e.max_pools["health"] *= _health_mult
			e.pools["health"] = e.max_pools["health"]
		if tough != 1.0:
			for p in Enemy.POOLS:
				e.max_pools[p] *= tough
				e.pools[p] = e.max_pools[p]
		e.loot_mult = _elite_weight if e.elite else _ord_weight                    # v0.9.63: what its drops and reputation count for
		var y := clampf(base_y + spawn_rng.randf_range(-spread, spread), _field_top, Balance.ARENA_BOTTOM)
		if rule == "two_fronts":                # v0.9.28: high and low at once (a lone mutant takes turns)
			var side := (i % 2) if plan.size() > 1 else _front
			if plan.size() == 1:
				_front = 1 - _front
			y = (_field_top + Balance.RULE_FRONT_INSET if side == 0 else Balance.ARENA_BOTTOM - Balance.RULE_FRONT_INSET) + spawn_rng.randf_range(-12.0, 12.0)
		e.position = Vector2(Balance.SPAWN_X + spawn_rng.randf_range(0, 40) + i * 28.0, y)
		e.run_in = Balance.SPAWN_X - Balance.SPAWN_X_BASE     # v0.9.57: a wide screen's extra ground is covered at a run
		e.target = Balance.ENEMY_TARGET + Vector2(e.radius * 0.6 + spawn_rng.randf_range(0, 20), spawn_rng.randf_range(-tspread, tspread))
		world.add_child(e)
		enemies.append(e)


## v0.9.4: a fuel reaction went off on `e` (RunReactions): its word and its colour in the fire.
func reaction_fx(e: Enemy, id: String, key: int) -> void:
	if sim:
		return
	var col: Color = lo["tanks"][key]["color"] if key >= 0 and key < lo["tanks"].size() else Color.WHITE
	# v0.9.63: one line for the whole field under the notices, with what it does (it was a word
	# floating over every mutant it went off on)
	if _hud_ready:
		hud.reaction(id, String(RunReactions.NAMES.get(id, id.to_upper())), String(RunReactions.SAYS.get(id, "")), col.lightened(0.25))
	if fire_sim:
		fire_sim.reaction(e.position + e.hit_offset, id, key, e.height)


## v0.9.4: a reaction carried something from `a` to `b` (Spatter, Inferno, Isotope arc).
func reaction_link(a: Enemy, b: Enemy, id: String, key: int) -> void:
	if sim or not fire_sim:
		return
	fire_sim.reaction_link(a.position + a.hit_offset, b.position + b.hit_offset, id, key)


## v0.9.3: the map's boss: one of the map's mutants, grown huge, its pools BOSS_POOL_MULT times an
## elite's, shared out by the map's theme (BossDB).
func _spawn_boss() -> void:
	var e := Enemy.new()
	var type_id := EnemyDB.pick(threat, boss_rng, dest["roster"])
	var speed_mult := minf(Balance.SPEED_GROWTH_CAP, 1.0 + Balance.SPEED_GROWTH_PER_THREAT * threat) * Balance.TUNE_SPEED
	var th := BossDB.theme_of(dest_id)
	e.setup(type_id, growth, threat, speed_mult, true, EnemyDB.pick_art(type_id, boss_rng, th), boss_rng)
	if Balance.BOSS_EVEN > 0:
		# v0.9.88: a boss the same size whatever mutant it was drawn as: the middle (geometric mean) of what the
		# place's mutants would make at this threat, by how often each comes (Balance.BOSS_EVEN).
		var w: Dictionary = EnemyDB.weights_at(threat, dest["roster"])
		var lg := 0.0
		var ws := 0.0
		var own := 0.0
		for id in w:
			var tot := 0.0
			for p in Enemy.POOLS:
				tot += float(EnemyDB.TYPES[id][p]) * pow(float(growth[p]), threat)
			lg += float(w[id]) * log(maxf(tot, 0.0001))
			ws += float(w[id])
			if id == type_id:
				own = tot
		if ws > 0.0 and own > 0.0:
			for p in Enemy.POOLS:
				e.max_pools[p] *= exp(lg / ws) / own
				e.pools[p] = e.max_pools[p]
	var tough := sqrt(Balance.wave_tough(threat)) * Balance.toughness() * _health_mult      # (v0.9.63: a boss takes half the waves' new toughness: it bites softer now too)
	# v0.9.40: it wears its theme's boss body and its map's head piece (BossDB)
	e.make_boss(BossDB.boss_name(dest_id), BossDB.color(dest_id), BossDB.THEME_POOLS[th], Balance.BOSS_POOL_MULT * Balance.TUNE_BOSS_TOUGH * tough, BossDB.body_art(dest_id), BossDB.piece_art(dest_id))
	e.position = Vector2(Balance.SPAWN_X + 30.0, (_field_top + Balance.ARENA_BOTTOM) * 0.5 + boss_rng.randf_range(-40, 40))
	e.run_in = Balance.SPAWN_X - Balance.SPAWN_X_BASE
	e.target = Balance.ENEMY_TARGET + Vector2(e.radius * 0.6 + 10.0, boss_rng.randf_range(-20, 20))
	world.add_child(e)
	enemies.append(e)
	boss = e
	bosses_seen += 1
	DebugLog.detail("boss: %s at threat %.1f (shield %d, armor %d, health %d)" % [e.boss_name, threat, int(e.max_pools["shield"]), int(e.max_pools["armor"]), int(e.max_pools["health"])])
	_banner("BOSS: %s" % e.boss_name.to_upper(), e.boss_color, 3.0)
	_sfx("crate", 2.0, 0.0)


## v0.9.63: ordinary mutants not counting bosses (what ALIVE_CAP counts).
func _alive_ordinary() -> int:
	var n := 0
	for e in enemies:
		if not e.boss and not e.dead:
			n += 1
	return n


## v0.9.63: the bite clock. Mutants at the truck bite one at a time, the one that has waited
## longest first, never sooner than Balance.BITE_EVERY after the last heart went. An ordinary
## mutant is spent by its bite; a boss stays and takes its turn again.
## v0.9.71: fuel id -> [NAME, colour html] for the tanks on the gun (the meter's fuel view).
func fuel_look() -> Dictionary:
	var out := {"other": ["OTHER", DpsMeter.OTHER_COLOR]}
	for p in lo["tanks"]:
		out[String(p.get("fuel", ""))] = [String(p.get("name", "?")).to_upper(), (p["color"] as Color).to_html(false)]
	return out


func _bites(delta: float) -> void:
	if player != null and player.thrower != null:          # v0.9.70: Pent-Up lasts longer with a boss on the field
		player.thrower.boss_about = boss != null and is_instance_valid(boss) and not boss.dead
	_bite_t = maxf(0.0, _bite_t - delta)
	var i := 0
	while i < _pile.size():                     # the dead, the freed and the pushed-back leave the pile
		var e: Enemy = _pile[i]
		if not is_instance_valid(e) or e.dead or not e.at_truck or not enemies.has(e):
			_pile.remove_at(i)
		else:
			i += 1
	if _bite_t > 0.0 or player == null or not player.alive:
		return
	for e in _pile:
		if e.stun > 0.0 or e.bite_wait > 0.0:
			continue
		_bite_t = Balance.BITE_EVERY
		# v0.9.70: Chilling: after a chilled elite or boss lands a bite, the next bite waits that much longer
		# (only a bite that lands: with Oven Mitts' misses on top, slowing every turn made that build hold 55)
		var chilled: bool = e.elite and e.chill_bite > 0.0 and e.chill_bite_until > clock
		if e.boss:
			contacts += 1
			if set_rules.boss_misses(e):             # v0.9.67: Oven Mitts: a cooked boss misses some of its turns
				return
			if chilled:
				_bite_t = Balance.BITE_EVERY / maxf(0.2, 1.0 - e.chill_bite)
			if not sim:
				_shake = 22.0
			player.take_hit(Balance.BOSS_HIT)
		else:
			var h0: int = player.hp + int(player.temp_hp)
			_on_contact(e)
			if chilled and player.hp + int(player.temp_hp) < h0:
				_bite_t = Balance.BITE_EVERY / maxf(0.2, 1.0 - e.chill_bite)
		return


## Seconds until a mutant at the truck may bite (0: the next one to arrive does at once, after its wind-up).
func bite_in() -> float:
	return _bite_t


## One propellant unit = one stack of the ACTIVE tank's fuel on every mutant in the cone.
func _on_units_fired(units: int, tank: int) -> void:
	var prof: Dictionary = lo["tanks"][tank]
	var beh: Dictionary = prof["behaviors"]
	var origin := player.muzzle_position()
	var aim := player.aim_radians()
	var half := deg_to_rad(float(lo["cone"]) * 0.5)
	var reach: float = lo["range"]
	var base := float(prof["dmg"]) * (1.0 + player.thrower.unit_bonus(tank))
	var sm := float(beh.get("stack_mult", 0.0))                                         # v0.9.24: Double Distill, over everything
	if sm > 0.0:
		base *= sm
	base *= player.thrower.focus_mult(tank)                                             # LAB (archetypes): Fixated as its own multiplier
	# LAB (archetypes, the Burst family). Inert without these mechanics.
	#   "go_up": that share of a stack's whole burn lands at once as well. "fresh_hit", "fresh_s": a mutant the flame has not touched for
	#   fresh_s seconds takes the volley that much harder. "exec": a volley that leaves a mutant that is not an elite under that share of
	#   its health kills it. "encore", "encore_s": for encore_s seconds after a kill, volleys hit that much harder.
	#   "chg_bite": while the gun holds any charge the fuel bites every pool at its best bite. "chg_kill": a kill gives that much charge back.
	base *= player.thrower.burst_mult(tank)
	var bu_enc := float(beh.get("encore", 0.0))
	if bu_enc > 0.0 and clock - _last_kill_t <= float(beh.get("encore_s", 1.0)):
		base *= 1.0 + bu_enc
	var bu_go := float(beh.get("go_up", 0.0))
	var bu_x := 1.0 + float(beh.get("flash_x", 0.0))      # "flash_x": what lands at once lands that much more
	var bu_fresh := float(beh.get("fresh_hit", 0.0))
	var bu_fresh_s := float(beh.get("fresh_s", 1.0))
	var bu_exec := float(beh.get("exec", 0.0))
	var bu_low := float(beh.get("low_hit", 0.0))
	var bu_efuel := float(beh.get("elite_fuel", 0.0))
	var bu_efuel_done := false
	var bu_bite := beh.has("chg_bite") and player.thrower.charge > 0.0
	# LAB (archetypes, the Stacker's kit): rules about the one mutant you stay on. Inert without these mechanics.
	var stk_dig := float(beh.get("dig_in", 0.0))
	var stk_grip := float(beh.get("grip", 0.0))
	var stk_anvil := int(beh.get("anvil_top", 0))
	var stk_banked := float(beh.get("banked", 0.0))
	var stk_drip := float(beh.get("drip", 0.0))
	var stk_on := (stk_dig > 0.0 or stk_grip > 0.0 or stk_anvil > 0 or stk_banked > 0.0 or stk_drip > 0.0 or beh.has("carry") or beh.has("splash")) and not beh.has("flashpoint")
	# LAB (archetypes, the Blanket's kit): rules about how many mutants are alight. Inert without these mechanics.
	var blk_on := _blk_rules() and not beh.has("flashpoint")
	var blk_lit := []
	if blk_on:
		var arc := float(beh.get("sprinkler", 0.0))
		if arc > 0.0:
			aim += deg_to_rad(arc * 0.5) * sin(TAU * clock / maxf(0.2, float(beh.get("sprinkler_s", 2.0))))
		var crowd_b := float(beh.get("crowd", 0.0))
		if crowd_b > 0.0 and _blk_last_hits >= int(beh.get("crowd_n", 5)):
			base *= 1.0 + crowd_b
	var hit_dmg := PackedFloat32Array()
	var near_pct := maxf(float(beh.get("near_pct", 0.0)), float(lo.get("near_pct", 0.0)))
	var near_reach := maxf(float(beh.get("near_range", 0.0)) if beh.has("near_pct") else 0.0, float(lo.get("near_range", 0.0)))
	var far := float(beh.get("far_bonus", 0.0)) + float(prof.get("far_pct", 0.0))      # v0.9.9: + Far-Reaching, Steeple Works
	var close := float(prof.get("close_pct", 0.0))                                     # v0.9.9: Point-Blank
	var mix := float(beh.get("mix_bonus", 0.0))                                         # v0.9.9: Cocktail Hour's Molotov Mix
	var mark := float(beh.get("marked", 0.0))                                           # v0.9.9: Marked
	var bat := float(beh.get("battered", 0.0))
	var bat_cap := float(beh.get("battered_cap", 0.4))
	var bat_range := float(beh.get("battered_range", 220.0))
	var elite_b := float(beh.get("elite_bonus", 0.0)) + float(prof.get("elite_pct", 0.0))   # v0.9.9: + Headhunting, Meltdown
	var dead_n := int(beh.get("deadeye", 0))
	var flash := beh.has("flashpoint")
	var burn := float(prof["burn"])
	var fx: Dictionary = lo.get("t5fx", {})                     # v0.9.34: the T5 effects of the other styles
	var fx_on: Array = []                  # the five-piece effects this volley took (Balance.T5FX_DEF entries)
	var th := player.thrower
	var only = null                        # LAB (exotics0940): a rule's own targets (null: the cone)
	xr.fired[tank] = int(xr.fired.get(tank, 0)) + units
	if xr.any:
		half = xr.half(tank, half)
		reach = xr.reach(tank, reach)
		burn = xr.burn(tank, burn)
		base *= xr.volley_mult(tank, units)
		only = xr.targets(tank, units, origin, aim, half, reach)
		if only != null:
			if only.is_empty():
				return
			if xr.units_override() > 0:
				units = xr.units_override()
	for kind in fx:                                     # v0.9.42: one roll a kind, while its condition holds
		var fd: Dictionary = Balance.T5FX_DEF.get(kind, {})
		if fd.is_empty() or not _fx_when(String(fd.get("when", "")), th, tank):
			continue
		if flare_rng.randf() >= float(fx[kind]):
			continue
		fx_on.append(fd)
		t5fx_n += 1
		if fd.has("noheat"):
			th.heat = maxf(0.0, th.heat - float(prof["heat"]) * units)
		if fd.has("free"):
			th.refill(tank, units)
		if only == null:
			half *= float(fd.get("wide", 1.0))
			reach *= float(fd.get("reach", 1.0))
	var flare := float(lo.get("flare", 0.0))
	var flared := false                    # this volley flared (one roll a volley, made at its first close target)
	var flare_rolled := false
	cond["vol"] += units
	# v0.9.34: close is the front rank (the FRONT_N mutants nearest the muzzle) or anything within the old distance
	var _ds := PackedFloat32Array()
	for e0 in enemies:
		if not e0.dead:
			_ds.append(((e0.position + e0.hit_offset) - origin).length() - e0.radius)
	_ds.sort()
	var front_th := (_ds[mini(_ds.size(), Balance.FRONT_N) - 1] if _ds.size() > 0 and Balance.FRONT_N > 0 else -1.0)
	if player.thrower.heat >= player.thrower.heat_cap * 0.5:
		cond["hot"] += units
	# LAB (archetypes, the Hunter's keystone candidates). Inert without these mechanics.
	#   "standoff": with nothing within standoff_px of the muzzle the gun hits that much harder. "trophy": that much harder for every elite
	#   or boss killed this run, up to trophy_cap. "furthest": the furthest mutant in the flame takes the volley that much harder.
	#   "elite_far": elites and bosses count as far off at any range.
	var rg_stand := float(beh.get("standoff", 0.0))
	if rg_stand > 0.0 and (_ds.is_empty() or _ds[0] > float(beh.get("standoff_px", 250.0))):
		base *= 1.0 + rg_stand
	# LAB (archetypes, the Brawler). "brawl": the gun hits that much harder for every second a mutant has stood within brawl_r px of the muzzle,
	# up to brawl_cap; it drains twice as fast with none there. "close_fuel": with a mutant that close, that share of a volley's fuel comes back.
	var bw := float(beh.get("brawl", 0.0))
	var bw_close := not _ds.is_empty() and _ds[0] <= float(beh.get("brawl_r", 200.0))
	if bw > 0.0:
		var bdt := clampf(clock - _brawl_t, 0.0, 1.0)
		_brawl_t = clock
		_brawl = clampf(_brawl + (bw if bw_close else -2.0 * bw) * bdt, 0.0, float(beh.get("brawl_cap", 3.0)))
		base *= 1.0 + _brawl
		brawl_sum += _brawl
		brawl_n += 1
	if bw_close and beh.has("close_fuel"):
		player.thrower.refill(tank, units * float(beh["close_fuel"]))
	var rg_trophy := float(beh.get("trophy", 0.0))
	if rg_trophy > 0.0:
		base *= 1.0 + minf(float(beh.get("trophy_cap", 2.0)), rg_trophy * _trophies)
	# LAB candidate (the Detonator's first kill): "weakest": the mutant in the flame with the least health left takes the volley that much harder
	var cw_weak := float(beh.get("weakest", 0.0))
	var cw_e: Enemy = null
	if cw_weak > 0.0 and only == null:
		var least := INF
		for e2 in enemies:
			if e2.dead:
				continue
			var to2 := (e2.position + e2.hit_offset) - origin
			var d2 := to2.length()
			if d2 > reach + e2.radius:
				continue
			if d2 > e2.radius and absf(wrapf(to2.angle() - aim, -PI, PI)) > half + atan2(e2.radius, d2):
				continue
			var hl := _hp_left(e2)
			if hl < least:
				least = hl
				cw_e = e2
	var rg_efar := beh.has("elite_far")
	var rg_furthest := float(beh.get("furthest", 0.0))
	var rg_far_e: Enemy = null
	if rg_furthest > 0.0 and only == null:
		var far_d := -1.0
		for e1 in enemies:
			if e1.dead:
				continue
			var to1 := (e1.position + e1.hit_offset) - origin
			var d1 := to1.length()
			if d1 > reach + e1.radius or d1 <= far_d:
				continue
			if d1 > e1.radius and absf(wrapf(to1.angle() - aim, -PI, PI)) > half + atan2(e1.radius, d1):
				continue
			far_d = d1
			rg_far_e = e1
	if float(beh.get("gatling", 0.0)) > 0.0 and float(beh.get("gatling_mult", 0.0)) > 0.0:
		base *= float(beh["gatling_mult"])                              # v0.9.34: the Gatling Drum's stacks land smaller
	var sp := float(beh.get("streak_per", 0.0))                # v0.9.34: Feeding Frenzy
	if sp > 0.0:
		base *= 1.0 + minf(float(beh.get("streak_cap", 1.5)), sp * streak_now(Balance.STREAK_HOLD, Balance.STREAK_DECAY))
	var hits := []
	for e in enemies:
		if e.dead:
			continue
		var to := (e.position + e.hit_offset) - origin
		var dist := to.length()
		if only != null:
			if not only.has(e):
				continue
		else:
			if dist > reach + e.radius:
				continue
			var off := absf(wrapf(to.angle() - aim, -PI, PI))
			if dist > e.radius and off > half + atan2(e.radius, dist):
				continue
		var is_front := Balance.FRONT_N > 0 and dist - e.radius <= front_th + 0.01
		cond["land"] += units
		if is_front or dist <= 220.0 + e.radius:
			cond["close"] += units
		if dist >= Balance.FAR_FROM:
			cond["far"] += units
		if e.elite:
			cond["elite"] += units
		var dmg := base
		if only != null:
			dmg *= float(only[e])
		if xr.any:
			dmg *= xr.hit_mult(e, tank)
		if arch_rules.any:
			dmg *= arch_rules.hit_mult(e, tank)
		if near_pct > 0.0 and (is_front or (dist <= near_reach + e.radius)):
			dmg *= 1.0 + near_pct
		if far > 0.0 and (dist >= Balance.FAR_FROM or (rg_efar and e.elite)):
			dmg *= 1.0 + far
		if rg_far_e == e:
			dmg *= 1.0 + rg_furthest
		if cw_e == e:
			dmg *= 1.0 + cw_weak
		if close > 0.0 and (is_front or (dist <= 220.0 + e.radius)):
			dmg *= 1.0 + close
		if mix > 0.0:
			var nf := 1                              # the fuel landing, and every other fuel burning on it
			for k in e.burns:
				if int(k) != tank and e.burns[k].stack_count > 0:
					nf += 1
			dmg *= 1.0 + mix * mini(4, nf)
		if mark > 0.0 and e.elite:
			e.mark_until = clock + 5.0
			e.mark_pow = maxf(e.mark_pow, mark)
		if bu_fresh > 0.0 and clock - e.last_hit > bu_fresh_s:
			dmg *= 1.0 + bu_fresh
		if bu_low > 0.0 and _hp_share(e) < 0.5:          # LAB candidate ("low_hit"): a mutant under half its health takes the volley that much harder
			dmg *= 1.0 + bu_low
		if bu_efuel > 0.0 and e.elite and not bu_efuel_done:      # LAB candidate ("elite_fuel"): a volley that lands on an elite or a boss gives that share of its fuel back
			bu_efuel_done = true
			player.thrower.refill(tank, units * bu_efuel)
		if bat > 0.0 and (is_front or (dist <= bat_range + e.radius)):
			dmg *= 1.0 + minf(bat_cap, bat * e.stack_count())
		if elite_b > 0.0 and e.elite:
			dmg *= 1.0 + elite_b
		for fd2 in fx_on:
			if _fx_fits(e, String(fd2.get("target", "")), dist, reach, is_front) or (rg_efar and e.elite and String(fd2.get("target", "")) == "far"):
				dmg *= float(fd2.get("mult", Balance.T5FX_MULT)) * (float(fd2.get("elite_mult", 1.0)) if e.elite else 1.0)
				if fd2.has("stun"):
					e.stun = maxf(e.stun, float(fd2["stun"]) * (0.5 if e.boss else 1.0))
				if fd2.has("slow"):
					e.shove_until = clock + float(fd2.get("slow_s", 1.5))
					e.shove_pow = float(fd2["slow"])
		if flare > 0.0 and (is_front or (dist <= Balance.FLARE_RANGE + e.radius)):      # flare-up: a close volley may land double
			if not flare_rolled:
				flare_rolled = true
				flare_tries += 1
				flared = flare_rng.randf() < flare
				if flared:
					flares += 1
			if flared:
				dmg *= Balance.FLARE_MULT
				if not sim and clock - e.flare_t > 0.25:
					e.flare_t = clock
					_num(e.position + Vector2(0, -e.height - 6), "FLARE", UITheme.HOT, 18, 0.5, 26.0)
		if blk_on:
			blk_lit.append(e.stack_count() > 0)
		var n := units
		if dead_n > 0 and e.elite and clock - e.deadeye_t >= 1.0:
			n += dead_n
			e.deadeye_t = clock
		if flash:                     # Flashpoint: the whole burn lands now, nothing lingers
			var ticks := maxf(1.0, floorf(burn / Balance.TICK_INTERVAL))
			var fm := Balance.FLASHPOINT_MULT * ((1.0 + e.mark_pow) if e.mark_until > clock else 1.0)   # v0.9.9: x1.3
			if is_front or dist <= 220.0 + e.radius:
				fm *= 1.0 + float(beh.get("flash_close", 0.0))               # ...and what it adds up close
			var fmults := {"health": prof["mult_health"], "shield": prof["mult_shield"], "armor": prof["mult_armor"]}
			fm *= (1.0 + bu_go) * bu_x              # LAB: Hooch goes up: on top of a burn that already lands whole
			if bu_bite:
				var top0 := maxf(float(fmults["health"]), maxf(float(fmults["shield"]), float(fmults["armor"])))
				fmults = {"health": top0, "shield": top0, "armor": top0}
			if xr.any:                        # LAB (exotics0940): the rules read a flashed volley as they read a tick
				fm *= 1.0 + xr.enemy_bonus(e, clock) + xr.tick_bonus(e, tank, clock)
				xr.tick_mults(e, tank, fmults, clock)
				xr.landed(e, tank, n, e.local_clock(clock), burn)
			if arch_rules.any:
				arch_rules.tick_mults(e, tank, fmults, clock)
			if sim:
				Enemy.ledger["flash_base"] = float(Enemy.ledger.get("flash_base", 0.0)) + dmg * n * ticks
				Enemy.ledger["flash_final"] = float(Enemy.ledger.get("flash_final", 0.0)) + dmg * n * ticks * fm
			Enemy.src = "flash"
			Enemy.fuel = String(prof.get("fuel", ""))
			e.flash_key = tank
			e.flash_t = clock
			e.apply_burn(dmg * n * ticks * fm, fmults)
			e.last_damage = clock
			if bu_exec > 0.0 and not e.elite and not e.dead and _hp_share(e) < bu_exec:
				e.apply_burn(_hp_left(e) + 1.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})      # just enough: nothing is left over to carry on
		else:
			var lc := e.local_clock(clock)
			if xr.any:
				if not xr.land(e, tank, dmg, n, burn):
					e.add_stacks(tank, dmg, n, lc + burn, xr.born(tank, lc))
					reactions.landed(e, tank)
					xr.landed(e, tank, n, lc, burn)
			else:
				e.add_stacks(tank, dmg, n, lc + burn, lc)
				if beh.has("carrier"):         # LAB candidate (the Spreader): that share of a volley's stacks also lands on the carrier_n nearest within carrier_r
					var cn := int(round(n * float(beh["carrier"])))
					if cn > 0:
						for o_c in effects._nearest(e.position, int(beh.get("carrier_n", 2.0)), float(beh.get("carrier_r", 100.0)), {e: true}):
							var lc_c: float = o_c.local_clock(clock)
							o_c.add_stacks(tank, dmg, cn, lc_c + burn, lc_c)
				reactions.landed(e, tank)              # v0.9.4: a different fuel on a burning mutant reacts
			if bu_go > 0.0:                         # LAB: Hooch goes up: a share of the whole burn lands at once as well
				var gm := {"health": prof["mult_health"], "shield": prof["mult_shield"], "armor": prof["mult_armor"]}
				Enemy.src = "go_up"
				Enemy.fuel = String(prof.get("fuel", ""))
				e.apply_burn(dmg * n * maxf(1.0, floorf(burn / Balance.TICK_INTERVAL)) * bu_go * bu_x, gm)
				e.last_damage = clock
			if bu_exec > 0.0 and not e.elite and not e.dead and _hp_share(e) < bu_exec:
				e.apply_burn(_hp_left(e) + 1.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})      # just enough: nothing is left over to carry on
		if clock - e.last_hit > 0.35:
			_impact(e, tank, origin)               # v0.9.19 (E5): the cone first touching it: a splash
		e.last_hit = clock
		hits.append(e)
		if stk_on:
			hit_dmg.append(dmg)
	if flared and Balance.FLARE_REFUND > 0.0:       # a flare gives fuel back (once a volley)
		player.thrower.refill(tank, units * Balance.FLARE_REFUND)
	if blk_on:
		_blanket_volley(hits, blk_lit, tank, units, base, burn, beh, origin, aim, half, reach)
	if stk_on and not hits.is_empty():
		_stacker_volley(hits, hit_dmg, tank, units, burn, beh, stk_dig, stk_grip, stk_anvil, stk_banked, stk_drip)
	var links := int(prof["behaviors"].get("chain", 0))
	if links > 0 and not hits.is_empty():
		effects.chain(hits, tank, units, links)
	set_rules.after_volley(tank, origin, aim, reach)
	if xr.any:
		xr.after_volley(tank, hits, units)
	if arch_rules.any:
		arch_rules.after_volley(tank, hits, units)


## LAB (archetypes, the Stacker's kit): the mutant in the flame carrying the most stacks is the one you are on.
##   Dig In ("dig_in", "dig_in_s"): the longer you stay on it, the more stacks each unit lands on it (x(1 + dig_in) at dig_in_s).
##   Dead Man's Grip ("grip", "grip_cap"): more stacks a unit the longer the burst has run.
##   Anvil ("anvil_top"): every tenth unit lands that many stacks on it.
##   Banked Fire ("banked", "banked_cap"): the gun makes less heat for every 100 stacks it carries.
##   Drip Tray ("drip", "drip_fuel"): every `drip` stacks landed on it put drip_fuel back in the tank.
var _stk_id := 0                 # the instance id of the mutant you are on
var _stk_carry := 0              # LAB ("carry"): stacks waiting for the next mutant
var _stk_carry_share := 0.0
var _stk_carry_cap := 1200.0
# LAB (archetypes, the Blanket's kit): rules about how many mutants are alight. Inert without these mechanics.
#   Clings ("clings", the fuel's): a mutant's last stack of the fuel does not run out.
#   Fresh Ground ("fresh"): a volley that lights a mutant that was not alight gives that share of its fuel back.
#     ("fresh_fuel": every mutant lit that was not alight, by the flame or by Catching or Seeps Through, puts that much fuel back.)
#   Catching ("catching", "catch_deg", "catch_reach"): each volley also lights that many mutants just outside the flame.
#   The Dead Count ("dead_count"): a mutant that dies alight counts as alight for that many seconds.
#   Whole Hog (the five-piece, Balance.WHOLE_HOG_*): every mutant alight makes every burn hit harder.
#   Sprinkler ("sprinkler", "sprinkler_s"): the flame swings across that many degrees, there and back in sprinkler_s seconds.
#   Ferment ("ferment_n"): with that many alight the fuel bites shells as it bites health.
#   Seeps Through ("seep", "seep_n", "seep_r"): fuel landing on a mutant already alight also lands, at that share, on the nearest one that is not.
#   Kindling ("kindling"): a mutant catching for the first time takes that many extra stacks.
#   Crowd-Pleaser ("crowd", "crowd_n"): a volley hits harder when the last one touched crowd_n mutants or more.
#   Mist ("mist", "mist_s"): where the flame was hangs for mist_s seconds; a mutant not alight that is in it takes `mist` stacks.
#   Head Count ("heads", "heads_boss"): an elite alight counts as `heads` mutants and a boss as heads_boss.
#   Candidates (survey 6, C4), each flown before it is offered:
#   "cling_fuel": every mutant alight trickles that much fuel a second back into the fuel's tank.
#   "cling_hold": while that many mutants are alight the fuel's stacks do not run out.
#   "glob_light", "glob_s", "glob_r": every glob_s seconds of fire a glob lands on the thickest knot of mutants not alight, anywhere, with glob_light stacks each.
#   "roast", "roast_n": while roast_n mutants are alight, each mutant alight takes `roast` stacks a second with no fuel spent.
const BLK_KEYS := ["clings", "fresh", "fresh_fuel", "catching", "dead_count", "sprinkler", "ferment_n", "seep", "kindling", "crowd", "mist", "heads",
		"cling_fuel", "cling_hold", "glob_light", "roast", "cling_more"]
var _blk_tank := -1              # the tank that carries the rules above
var _blk_base := 0.0             # the damage of one of its stacks at the last volley
var _blk_burn := 0.0
var _blk_glob_t := 0.0
var _blk_roast_t := 0.0
var _blk_heads := 0
var _blk_heads_boss := 0
var _mist := []                  # [until, origin, aim, half, reach, tank, damage a stack, burn, stacks, fuel back]
var alight_n := 0                # mutants alight now (the dead that still count among them)
var _dead_alight := PackedFloat64Array()
var _blk_dead := 0.0
var _blk_state := -1             # -1 not looked yet, 0 no Blanket rule in this gun, 1 some
var _blk_last_hits := 0
var blk_peak := 0                # the lab reads these four
var blk_sum := 0.0
var blk_ticks := 0
var blk_free := 0.0
var blk_caught := 0


func _blk_rules() -> bool:
	if _blk_state < 0:
		_blk_state = 0
		for t in lo["tanks"]:
			for k in BLK_KEYS:
				if t["behaviors"].has(k):
					_blk_state = 1
			_blk_dead = maxf(_blk_dead, float(t["behaviors"].get("dead_count", 0.0)))
			_blk_heads = maxi(_blk_heads, int(t["behaviors"].get("heads", 0)))
			_blk_heads_boss = maxi(_blk_heads_boss, int(t["behaviors"].get("heads_boss", 0)))
		for i in lo["tanks"].size():
			for k in ["cling_fuel", "cling_hold", "glob_light", "roast"]:
				if lo["tanks"][i]["behaviors"].has(k):
					_blk_tank = i
	return _blk_state == 1


## Mist: a mutant not alight that stands where the flame was a moment ago catches.
func _mist_tick(t: float) -> void:
	var live := []
	for z in _mist:
		if float(z[0]) > t:
			live.append(z)
	_mist = live
	if live.is_empty():
		return
	for e in enemies:
		if e.dead or e.stack_count() > 0:
			continue
		for z in live:
			var to: Vector2 = (e.position + e.hit_offset) - z[1]
			var d := to.length()
			if d > float(z[4]) + e.radius:
				continue
			if d > e.radius and absf(wrapf(to.angle() - float(z[2]), -PI, PI)) > float(z[3]) + atan2(e.radius, d):
				continue
			var lc := e.local_clock(clock)
			e.add_stacks(int(z[5]), float(z[6]), int(z[8]), lc + float(z[7]), lc)
			e.set_meta("blk_lit", true)
			blk_caught += int(z[8])
			if float(z[9]) > 0.0:
				player.thrower.refill(int(z[5]), float(z[9]))
				blk_free += float(z[9])
			break


func _count_alight(t: float) -> void:
	if not _mist.is_empty():
		_mist_tick(t)
	var n := 0
	for e in enemies:
		if not e.dead and e.stack_count() > 0:
			n += 1
			if _blk_heads > 1 and e.elite:
				n += (_blk_heads_boss if e.boss and _blk_heads_boss > 1 else _blk_heads) - 1
	var keep := PackedFloat64Array()
	for x in _dead_alight:
		if x > t:
			keep.append(x)
	_dead_alight = keep
	alight_n = n + keep.size()
	blk_peak = maxi(blk_peak, alight_n)
	blk_sum += alight_n
	blk_ticks += 1
	if _blk_tank >= 0:
		var cb: Dictionary = lo["tanks"][_blk_tank]["behaviors"]
		var cf := float(cb.get("cling_fuel", 0.0))
		if cf > 0.0 and alight_n > 0 and player != null:
			player.thrower.refill(_blk_tank, cf * alight_n * Balance.TICK_INTERVAL)
			blk_free += cf * alight_n * Balance.TICK_INTERVAL
		var roast := int(cb.get("roast", 0))
		if roast > 0 and _blk_base > 0.0 and alight_n >= int(cb.get("roast_n", 1)) and t - _blk_roast_t >= 1.0:
			_blk_roast_t = t
			for e2 in enemies:
				if e2.dead or e2.stack_count() <= 0:
					continue
				var lc2 := e2.local_clock(clock)
				e2.add_stacks(_blk_tank, _blk_base, roast, lc2 + _blk_burn, lc2)
				blk_caught += roast


## The Blanket's rules after a volley has landed. `lit` holds, for each mutant hit, whether it was alight before.
func _blanket_volley(hits: Array, lit: Array, tank: int, units: int, base: float, burn: float, beh: Dictionary, origin: Vector2, aim: float, half: float, reach: float) -> void:
	var fresh := float(beh.get("fresh", 0.0))
	var new_n := 0
	var kind := int(beh.get("kindling", 0))
	for i in hits.size():
		var e: Enemy = hits[i]
		if not lit[i]:
			new_n += 1
		if kind > 0 and not e.has_meta("blk_lit"):
			var lc0 := e.local_clock(clock)
			e.add_stacks(tank, base, kind, lc0 + burn, lc0)
			blk_caught += kind
		e.set_meta("blk_lit", true)
	if fresh > 0.0 and new_n > 0:
		player.thrower.refill(tank, units * fresh)
		blk_free += units * fresh
	var catching := int(beh.get("catching", 0))
	if catching > 0:
		var deg := deg_to_rad(float(beh.get("catch_deg", 20.0)))
		var far := reach * (1.0 + float(beh.get("catch_reach", 0.25)))
		var cand := []
		for e2 in enemies:
			if e2.dead or e2.stack_count() > 0 or hits.has(e2):
				continue
			var to := (e2.position + e2.hit_offset) - origin
			var d := to.length()
			if d > far + e2.radius:
				continue
			var off := absf(wrapf(to.angle() - aim, -PI, PI))
			if off > half + deg + atan2(e2.radius, maxf(1.0, d)):
				continue
			cand.append([off + maxf(0.0, d - reach) / maxf(1.0, reach), e2])
		cand.sort_custom(func(a, b): return a[0] < b[0])
		for j in mini(catching, cand.size()):
			var c: Enemy = cand[j][1]
			var lc := c.local_clock(clock)
			c.add_stacks(tank, base, units, lc + burn, lc)
			c.set_meta("blk_lit", true)
			blk_caught += units
			new_n += 1
	var seep := float(beh.get("seep", 0.0))
	if seep > 0.0:
		var left := int(beh.get("seep_n", 3))
		var r := float(beh.get("seep_r", 200.0))
		var n := maxi(1, int(round(units * seep)))
		var taken := []
		for i2 in hits.size():
			if left <= 0:
				break
			if not lit[i2]:
				continue
			var src: Enemy = hits[i2]
			var best: Enemy = null
			var bd := r
			for e3 in enemies:
				if e3.dead or e3.stack_count() > 0 or taken.has(e3):
					continue
				var d3 := e3.position.distance_to(src.position)
				if d3 <= bd:
					bd = d3
					best = e3
			if best != null:
				var lc3 := best.local_clock(clock)
				best.add_stacks(tank, base, n, lc3 + burn, lc3)
				best.set_meta("blk_lit", true)
				taken.append(best)
				blk_caught += n
				left -= 1
				new_n += 1
	var mist := int(beh.get("mist", 0))
	if mist > 0:
		var until := clock + float(beh.get("mist_s", 2.0))
		if not _mist.is_empty() and absf(wrapf(float(_mist[-1][2]) - aim, -PI, PI)) < deg_to_rad(4.0) and until - float(_mist[-1][0]) < 0.3:
			_mist[-1][0] = until            # the flame has not moved: the same mist, a little longer
		else:
			_mist.append([until, origin, aim, half, reach, tank, base, burn, mist, float(beh.get("fresh_fuel", 0.0))])
	_blk_base = base
	_blk_burn = burn
	var more := float(beh.get("cling_more", 0.0))      # LAB candidate: a mutant already alight takes that many more stacks a unit
	if more > 0.0:
		var mn := maxi(1, int(round(units * more)))
		for i7 in hits.size():
			if lit[i7]:
				var h7: Enemy = hits[i7]
				var lc7 := h7.local_clock(clock)
				h7.add_stacks(tank, base, mn, lc7 + burn, lc7)
				blk_caught += mn
	var gl := int(beh.get("glob_light", 0))
	if gl > 0 and clock - _blk_glob_t >= float(beh.get("glob_s", 0.5)):
		_blk_glob_t = clock
		var gr := float(beh.get("glob_r", 150.0))
		var dark := []
		for e4 in enemies:
			if not e4.dead and e4.stack_count() <= 0:
				dark.append(e4)
		var best_c: Enemy = null
		var best_k := 0
		for c4 in dark:
			var k4 := 0
			for o4 in dark:
				if o4.position.distance_to(c4.position) <= gr:
					k4 += 1
			if k4 > best_k:
				best_k = k4
				best_c = c4
		if best_c != null:
			for o5 in dark:
				if o5.position.distance_to(best_c.position) <= gr:
					var lc5: float = o5.local_clock(clock)
					o5.add_stacks(tank, base, gl, lc5 + burn, lc5)
					o5.set_meta("blk_lit", true)
					blk_caught += gl
					new_n += 1
	var per := float(beh.get("fresh_fuel", 0.0))
	if per > 0.0 and new_n > 0:
		player.thrower.refill(tank, new_n * per)
		blk_free += new_n * per
	_blk_last_hits = hits.size()

var _stk_t := 0.0                # seconds on it
var _stk_last := -99.0
var _stk_acc := 0.0              # extra stacks owed (fractions carry)
var _stk_anvil_n := 0
var _stk_drip_n := 0.0
var stk_extra := 0               # extra stacks landed this run (the lab reads it)
var stk_peak := 0                # the most stacks one mutant has carried


## LAB ("dig_keep"): true when the mutant you were on is dead or gone.
func _stk_killed() -> bool:
	if _stk_id == 0:
		return false
	var o: Object = instance_from_id(_stk_id)
	return o == null or not is_instance_valid(o) or (o is Enemy and (o as Enemy).dead)


func _stacker_volley(hits: Array, hit_dmg: PackedFloat32Array, tank: int, units: int, burn: float, beh: Dictionary,
		dig: float, grip: float, anvil: int, banked: float, drip: float) -> void:
	var ti := 0
	var most := -1
	for i in hits.size():
		var n: int = hits[i].stack_count()
		if n > most:
			most = n
			ti = i
	var te: Enemy = hits[ti]
	var id := te.get_instance_id()
	if id == _stk_id and clock - _stk_last <= 0.6:
		_stk_t += clock - _stk_last
	elif beh.has("dig_keep") and clock - _stk_last <= 0.6 and _stk_killed():
		_stk_t += clock - _stk_last      # LAB: a kill keeps the time; only looking away from a living mutant starts it again
	else:
		_stk_t = 0.0
	# LAB ("carry", "carry_cap"): the mutant you were on died: a share of the stacks it carried lands on the next one you hold on
	_stk_carry_share = float(beh.get("carry", 0.0))
	_stk_carry_cap = float(beh.get("carry_cap", 1200.0))
	if _stk_carry > 0 and id != _stk_id and ti < hit_dmg.size():
		var lcc := te.local_clock(clock)
		te.add_stacks(tank, hit_dmg[ti], _stk_carry, lcc + burn, lcc)
		stk_extra += _stk_carry
		_stk_carry = 0
	# LAB candidate ("splash", "splash_r"): the volley also lands on that many mutants nearest the one you hold
	var sp := int(beh.get("splash", 0))
	if sp > 0 and ti < hit_dmg.size():
		var sr := float(beh.get("splash_r", 200.0))
		var near := []
		for e6 in enemies:
			if e6 == te or e6.dead:
				continue
			var d6 := e6.position.distance_to(te.position)
			if d6 <= sr:
				near.append([d6, e6])
		near.sort_custom(func(a, b): return a[0] < b[0])
		for j6 in mini(sp, near.size()):
			var n6: Enemy = near[j6][1]
			var lc6 := n6.local_clock(clock)
			n6.add_stacks(tank, hit_dmg[ti], units, lc6 + burn, lc6)
			stk_extra += units
	_stk_id = id
	_stk_last = clock
	var mult := 1.0
	if dig > 0.0:
		mult *= 1.0 + dig * clampf(_stk_t / maxf(0.1, float(beh.get("dig_in_s", 6.0))), 0.0, 1.0)
	if grip > 0.0:
		mult *= 1.0 + minf(float(beh.get("grip_cap", 1.0)), grip * player.thrower.held_seconds())
	_stk_acc += units * (mult - 1.0)
	if anvil > 0:
		_stk_anvil_n += units
		while _stk_anvil_n >= 10:
			_stk_anvil_n -= 10
			_stk_acc += anvil
	var ex := int(_stk_acc)
	_stk_acc -= ex
	if ex > 0 and ti < hit_dmg.size():
		var lc := te.local_clock(clock)
		te.add_stacks(tank, hit_dmg[ti], ex, lc + burn, lc)
		stk_extra += ex
	stk_peak = maxi(stk_peak, te.stack_count())
	if banked > 0.0:
		player.thrower.heat_relief = minf(float(beh.get("banked_cap", 0.5)), banked * te.stack_count() / 100.0)
	if drip > 0.0:
		var give := float(units + ex) / drip * float(beh.get("drip_fuel", 1.0))
		var cap := float(beh.get("drip_cap", 0.0))          # the ceiling: never more than this share of the fuel the volley spent
		if cap > 0.0:
			give = minf(give, units * cap * player.thrower._pour_cost())
		player.thrower.refill(tank, give)


## v0.9.19 (E5): where the cone first touches a mutant: a short flash on the body and a spray of sparks
## off the point of impact, back toward the gun and sideways (LIVE ULTRA's embers; the flash on every
## quality). Impacts so far are counted for the career journal.
var impacts := 0


func _impact(e: Enemy, tank: int, origin: Vector2) -> void:
	impacts += 1
	e.flash_hit(0.1)
	if fire_sim == null or fire_sim.embers == null or sim:
		return
	var body := e.position + e.hit_offset
	var dir := (body - origin).normalized()
	var at := body - dir * e.radius * 0.7
	fire_sim.impact_sparks(at, dir, tank, e.height)


## Global tick: every live stack of every fuel deals its damage once.
func _dot_tick(t: float) -> void:
	var dying: Array[Enemy] = []
	var tanks: Array = lo["tanks"]
	var stoker := float(lo["behaviors"].get("stoker", 0.0))
	var stoker_cap := float(lo["behaviors"].get("stoker_cap", 0.6))
	var well_done := minf(1.0, float(lo.get("t5fx", {}).get("welldone", 0.0)))
	var whole := minf(1.0, float(lo.get("t5fx", {}).get("wholehog", 0.0)))     # LAB (archetypes): the Blanket
	var wh := 1.0
	if _blk_rules() or whole > 0.0:
		_count_alight(t)
		wh = 1.0 + minf(Balance.WHOLE_HOG_CAP, Balance.WHOLE_HOG_PER * alight_n) * whole
	var muzzle := player.muzzle_position()
	var crowd := 0
	for e in enemies:
		if e.dead:
			continue
		var lc := e.local_clock(t)
		var slow := 0.0
		var shatter := 0.0
		if muzzle.distance_to(e.position + e.hit_offset) <= 220.0:
			crowd += 1
		# per-mutant multipliers: Stoker (stack count), Critical Mass (one fuel's stacks), Slow Cooker (outside the cone)
		var total := e.stack_count()
		var mult := 1.0
		if stoker > 0.0 and total > 10:
			mult += minf(stoker_cap, stoker * (total - 10))
		for key in e.burns:
			var cm := int(tanks[key]["behaviors"].get("critical_mass", 0))
			if cm > 0 and e.burns[key].stack_count >= cm:
				mult += 0.5
				break
		var outside := t - e.last_hit > 0.3
		if xr.any:
			mult += xr.enemy_bonus(e, t)
		var wd := 1.0                    # LAB (archetypes): Well Done: every WELL_DONE_STEP stacks on it is a step, and each step multiplies
		if well_done > 0.0 and total >= Balance.WELL_DONE_STEP:
			wd = pow(1.0 + Balance.WELL_DONE_MULT * well_done, float(mini(Balance.WELL_DONE_STEPS, total / Balance.WELL_DONE_STEP)))
		for key in e.burns:              # LAB candidate ("deep_n", "deep_mult"): from deep_n stacks of the fuel on it, they hit deep_mult times as hard
			var dbh: Dictionary = tanks[key]["behaviors"]
			if dbh.has("deep_n") and e.burns[key].stack_count >= int(dbh["deep_n"]):
				wd *= float(dbh.get("deep_mult", 1.0))
				break
		for key in e.burns:
			var b: BurnStacks = e.burns[key]
			if xr.any:
				xr.pre_prune(e, key, b, lc)
			if tanks[key]["behaviors"].has("clings"):                  # LAB (archetypes): Napalm clings: its last stack stays
				b.prune_cling(lc, float(tanks[key]["burn"]))
			# LAB candidate ("outside_hold"): the fuel's stacks do not run out while the mutant is outside the flame
			if not (tanks[key]["behaviors"].has("cling_hold") and alight_n >= int(tanks[key]["behaviors"]["cling_hold"])) \
					and not (outside and tanks[key]["behaviors"].has("outside_hold")):
				b.prune(lc)
			if b.stack_count <= 0:
				continue
			var prof: Dictionary = tanks[key]
			var beh: Dictionary = prof["behaviors"]
			var raw_dmg := b.damage_sum
			if beh.has("age_bonus"):
				# LAB (archetypes, the Slow Burn). "age_start": stacks start that many seconds old. "age_pass": a mutant that dies passes its age on
				# (see _kill). "age_oldest": everything on the mutant burns as old as its oldest stack. "ripe": from ripe_s seconds old the fuel hits
				# that much harder. "age_slow": the mutant walks that much slower a second its oldest stack has burned, up to age_slow_cap.
				var a_rate := float(beh["age_bonus"]) * (1.0 + float(beh.get("age_speed", 0.0)))
				var a_cap := float(beh.get("age_cap", 1.5))
				var a_off := float(beh.get("age_start", 0.0)) + (float(_age_credit.get(e.get_instance_id(), 0.0)) if beh.has("age_pass") else 0.0)
				if beh.has("age_oldest"):
					raw_dmg = b.damage_sum * (1.0 + minf(a_cap, a_rate * (b.oldest_age(lc) + a_off)))
				else:
					raw_dmg = b.aged_damage(lc, a_rate, a_cap, a_off)
				if beh.has("ripe") or beh.has("age_slow"):
					var a_old := b.oldest_age(lc) + a_off
					if beh.has("ripe") and a_old >= float(beh.get("ripe_s", 4.0)):
						raw_dmg *= 1.0 + float(beh["ripe"])
					if beh.has("age_slow"):
						slow = maxf(slow, minf(float(beh.get("age_slow_cap", 0.6)), float(beh["age_slow"]) * a_old))
			elif float(e.fallout.get(key, -99.0)) > t:            # v0.9.4: Fallout: it ages like Rad Syrup
				raw_dmg = b.aged_damage(lc, _rad_age[0], _rad_age[1])
			var m := mult
			if outside:
				m += float(beh.get("outside_bonus", 0.0))
			if e.slow > 0.0:                                      # v0.9.9: the shroud exotic: more on the slowed
				m += float(beh.get("slowed_bonus", 0.0))
			var pre_mult := raw_dmg
			if xr.any:
				m += xr.tick_bonus(e, key, t)
			raw_dmg *= m
			if e.mark_until > t:                                  # v0.9.70: Marked multiplies after everything else
				raw_dmg *= 1.0 + e.mark_pow                       # (it was added to the pile of other bonuses, and vanished in it)
			raw_dmg *= wd
			raw_dmg *= wh
			if arch_rules.any:
				raw_dmg *= arch_rules.tick_enemy_mult(e, key, t)
			if raw_dmg > 0.0001:
				e.last_damage = t
				var mults := {"health": prof["mult_health"], "shield": prof["mult_shield"], "armor": prof["mult_armor"]}
				if e.breach_until > t and String(prof.get("fuel", "")) != "fuel_thermite":      # v0.9.4: Breach
					mults["armor"] = maxf(float(mults["armor"]), Balance.BREACH_MULT)
				if e.hot_oil_until > t and String(prof.get("fuel", "")) != "fuel_fryer":         # v0.9.4: Hot oil
					mults["health"] = float(mults["health"]) * (1.0 + Balance.HOT_OIL_BONUS * e.hot_oil_pow)
				if xr.any:
					xr.tick_mults(e, key, mults, t)
				if arch_rules.any:
					arch_rules.tick_mults(e, key, mults, t)
				if beh.has("clar2") and b.stack_count >= int(beh["clar2"]):      # LAB (archetypes): Clarified: enough of this fuel on it and it bites the shells as it bites health
					mults["shield"] = maxf(float(mults["shield"]), float(mults["health"]))
					mults["armor"] = maxf(float(mults["armor"]), float(mults["health"]))
				if beh.has("chg_bite") and player != null and player.thrower.charge > 0.0:      # LAB: charged, the fuel bites every pool at its best bite
					var top1 := maxf(float(mults["health"]), maxf(float(mults["shield"]), float(mults["armor"])))
					mults["shield"] = top1
					mults["armor"] = top1
					mults["health"] = top1
				if beh.has("ferment_n") and alight_n >= int(beh["ferment_n"]):   # LAB (archetypes): Ferment: enough mutants alight and this fuel bites the shells as it bites health
					mults["shield"] = maxf(float(mults["shield"]), float(mults["health"]))
					mults["armor"] = maxf(float(mults["armor"]), float(mults["health"]))
				if sim:                               # LAB (dmg0966): the stacks' own damage, what the multipliers made of it, and whose stacks
					Enemy.ledger["tick_base"] = float(Enemy.ledger.get("tick_base", 0.0)) + b.damage_sum
					Enemy.ledger["tick_aged"] = float(Enemy.ledger.get("tick_aged", 0.0)) + pre_mult
					Enemy.ledger["tick_final"] = float(Enemy.ledger.get("tick_final", 0.0)) + raw_dmg
					Enemy.split = b.src_split()
				elif b.mixed:                         # v0.9.69: the result screen says whose stacks burned (a gun-only burn needs no count)
					Enemy.split = b.src_split()
				Enemy.fuel = String(prof.get("fuel", ""))          # v0.9.71: the meter's fuel view
				if xr.any and xr.direct(e, key, raw_dmg, b, t, b.damage_sum / maxf(0.0001, pre_mult)):
					pass
				elif e.apply_burn(raw_dmg, mults) and beh.has("stun_on_shield_break"):
					e.stun = float(beh["stun_on_shield_break"])
				Enemy.fuel = ""
			if beh.has("chill"):
				slow = maxf(slow, float(beh["chill"]))
				if e.elite and float(beh.get("chill_bite", 0.0)) > 0.0:      # v0.9.70: a chilled elite or boss bites slower
					e.chill_bite = float(beh["chill_bite"])
					e.chill_bite_until = clock + 1.0
			if beh.has("shatter"):
				shatter = maxf(shatter, float(beh["shatter"]))
		if e.tar_until > t:                                     # v0.9.4: Tar
			slow = maxf(slow, Balance.TAR_SLOW * minf(1.0, e.tar_pow))
		if xr.any:
			slow = maxf(slow, xr.enemy_tick(e, t, lc))
		if e.shove_until > t:                                      # v0.9.42: Hot Handle's shove
			slow = maxf(slow, e.shove_pow)
		e.slow = maxf(slow, set_rules.slow_of(e, t)) if set_rules.any else slow
		if set_rules.any:
			set_rules.execute(e, t)
		if arch_rules.any:
			arch_rules.enemy_tick(e, t)
		if _shield_regen > 0.0 and e.max_pools["shield"] > 0.0 and e.pools["shield"] < e.max_pools["shield"] and t - e.last_damage >= _shield_regen:
			e.pools["shield"] = e.max_pools["shield"]        # Static Front
		if shatter > 0.0 and e.health_frac() < shatter and e.pools["health"] > 0.0:
			e.lab_cut("health", 0.0, "gear")
			_num(e.position + e.hit_offset, "SHATTER", Color("9fe8ff"), 20, 0.7)
		e.num_timer += Balance.TICK_INTERVAL
		if e.num_timer >= 0.5:
			e.num_timer = 0.0
			if e.num_acc >= 0.5 and Settings.damage_numbers:
				var col: Color = Enemy.POOL_COLORS[e.num_pool].lightened(0.2)
				_num(e.position + e.hit_offset + Vector2(0, -10), str(int(round(e.num_acc))), col, 20, 0.7)
			e.num_acc = 0.0
		if e.is_dead():
			dying.append(e)
	player.thrower.crowd = crowd
	player.thrower.frenzy_streak = streak_now(Balance.STREAK_HOLD, Balance.STREAK_DECAY)
	var bh := player.thrower.mech("boom_half")     # LAB candidate: a mutant blasts once, that share of its full health, when it falls under half
	if bh > 0.0:
		for e3 in enemies:
			if e3.dead or _halved.has(e3.get_instance_id()) or float(e3.pools["health"]) > float(e3.max_pools["health"]) * 0.5:
				continue
			_halved[e3.get_instance_id()] = true
			_boom_q.append([e3.position, (float(e3.max_pools["health"]) + float(e3.max_pools["shield"]) + float(e3.max_pools["armor"])) * bh,
				player.thrower.mech("boom_r", 100.0), 0, 0.0])
	if sim:                      # LAB (archetypes, the State family): how the streak and the heat sat over the run
		var th_s: Flamethrower = player.thrower
		var hs := th_s.heat / maxf(1.0, th_s.heat_cap)
		lab_state[0] += 1.0
		lab_state[1] += th_s.frenzy_streak
		lab_state[2] += 1.0 if (th_s.mech("frenzy") > 0.0 and th_s.frenzy_bonus() >= th_s.mech("frenzy_cap", 1.0) - 0.001) else 0.0
		lab_state[3] += hs
		if th_s.firing:
			lab_state[4] += 1.0
			lab_state[5] += hs
	player.thrower.field_live = enemies.size() > dying.size()  # v0.9.9: Pent-Up charges only with mutants about
	# LAB (archetypes, the Detonator): last tick's blasts land now, so a chain runs a tick at a time
	if not _boom_q.is_empty():
		var q := _boom_q
		_boom_q = []
		for bq in q:
			for o in enemies:
				if o.dead or dying.has(o) or o.position.distance_to(bq[0]) > float(bq[2]) + o.radius:
					continue
				Enemy.src = "blast"
				o.apply_burn(float(bq[1]), {"health": 1.0, "shield": 1.0, "armor": 1.0})
				boom_hits += 1
				# "boom_exec": a blast finishes a mutant it leaves under that share of its health (not a boss)
				if not o.is_dead() and float(bq[4]) > 0.0 and not o.boss and float(o.pools["health"]) <= float(o.max_pools["health"]) * float(bq[4]):
					o.apply_burn(_hp_left(o) + 1.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
				if o.is_dead():
					dying.append(o)
					_boom_gen[o.get_instance_id()] = int(bq[3]) + 1
	for e in dying:
		if arch_rules.any:
			arch_rules.before_kill(e)
		if _stk_carry_share > 0.0 and e.get_instance_id() == _stk_id:
			_stk_carry = int(minf(_stk_carry_cap, e.stack_count() * _stk_carry_share))
		if _blk_dead > 0.0 and e.stack_count() > 0:                # LAB (archetypes): The Dead Count: it died alight and goes on counting
			_dead_alight.append(t + _blk_dead)
		_kill(e)
	effects.tick()
	set_rules.tick(t)
	if xr.any:
		xr.tick(t)


## v0.9.34: Feeding Frenzy's kill streak: a kill adds one (an elite five); after streak_hold seconds
## without a kill it drains streak_decay a second.
var streak := 0.0
var streak_t := -99.0
var streak_peak := 0.0


## LAB candidates (the Frenzy): "streak_leak": the streak loses that share of itself every second, from its last kill on.
## "streak_floor": it never reads below that.
var _stk_leak := -1.0
var _stk_floor := 0.0
func streak_now(hold: float, decay: float) -> float:
	if _stk_leak < 0.0:
		var th0 = player.thrower if player != null else null
		if th0 == null or th0.tanks.is_empty():
			return maxf(0.0, streak - maxf(0.0, clock - streak_t - hold) * decay)
		_stk_leak = th0.mech("streak_leak")
		_stk_floor = th0.mech("streak_floor")
	var v := streak
	if _stk_leak > 0.0:
		v *= exp(-_stk_leak * maxf(0.0, clock - streak_t))
	return maxf(_stk_floor, v - maxf(0.0, clock - streak_t - hold) * decay)


var _last_kill_t := -99.0


func _hp_left(e: Enemy) -> float:
	var a := 0.0
	for p in Enemy.POOLS:
		a += float(e.pools[p])
	return a


func _hp_share(e: Enemy) -> float:
	var a := 0.0
	var b := 0.0
	for p in Enemy.POOLS:
		a += float(e.pools[p])
		b += float(e.max_pools[p])
	return a / maxf(1.0, b)


var _brawl := 0.0                    # LAB ("brawl"): the Brawler's bonus right now
var _brawl_t := 0.0
var brawl_sum := 0.0
var brawl_n := 0
var _halved := {}                    # LAB ("boom_half"): mutants that have already blasted at half health
var _boom_gen := {}                  # LAB: mutant instance id -> the link of the chain that killed it
var _boom_q := []                    # LAB ("boom_hp"): [where, damage, reach] blasts waiting for the next tick
var boom_hits := 0
func _kill(e: Enemy) -> void:
	kills += 1
	_last_kill_t = clock
	if player != null and player.thrower != null and player.thrower.mech("boom_hp") > 0.0:
		# LAB candidate: a mutant that dies blasts that share of its full health into everything within boom_r; "boom_fuel" puts fuel back a kill
		var th_b: Flamethrower = player.thrower
		var hp_all := float(e.max_pools["health"]) + float(e.max_pools["shield"]) + float(e.max_pools["armor"])
		var gen := int(_boom_gen.get(e.get_instance_id(), 0))      # "boom_chain": every link of a chain blasts that much harder than the last
		_boom_gen.erase(e.get_instance_id())
		_boom_q.append([e.position, hp_all * th_b.mech("boom_hp") * (th_b.mech("boom_elite", 1.0) if e.elite else 1.0) * pow(1.0 + th_b.mech("boom_chain"), gen),
			th_b.mech("boom_r", 100.0), gen, th_b.mech("boom_exec")])
		if th_b.mech("boom_fuel") > 0.0:
			th_b.refill(th_b.active, th_b.mech("boom_fuel"))
	if e.elite:
		_trophies += 1
	for akey in e.burns:                 # LAB candidate ("age_pass"): the age of what burned on it passes to the nearest mutant within age_pass_r px
		var abeh: Dictionary = lo["tanks"][akey]["behaviors"]
		if not abeh.has("age_pass"):
			continue
		var age: float = (e.burns[akey].oldest_age(e.local_clock(clock)) + float(_age_credit.get(e.get_instance_id(), 0.0))) * float(abeh["age_pass"])
		var near: Enemy = null
		var near_d := float(abeh.get("age_pass_r", 250.0))
		for o in enemies:
			if o != e and not o.dead and o.position.distance_to(e.position) <= near_d:
				near_d = o.position.distance_to(e.position)
				near = o
		if near != null and age > 0.0:
			_age_credit[near.get_instance_id()] = maxf(float(_age_credit.get(near.get_instance_id(), 0.0)), age)
			age_passed += 1
	_age_credit.erase(e.get_instance_id())
	if player != null and player.thrower != null and player.thrower.mech("kill_fuel") > 0.0:      # LAB candidate: a kill puts that much fuel back
		player.thrower.refill(player.thrower.active, player.thrower.mech("kill_fuel"))
	if player != null and player.thrower != null and player.thrower.mech("chg_kill") > 0.0:
		player.thrower.charge = minf(1.0, player.thrower.charge + player.thrower.mech("chg_kill"))
	# LAB candidates: "streak_x": a kill counts that much more toward the streak. "kill_vent": a kill vents that share of the heat cap.
	var th_k = player.thrower if player != null else null
	streak = streak_now(Balance.STREAK_HOLD, Balance.STREAK_DECAY) + (5.0 if e.elite else 1.0) * (1.0 + (th_k.mech("streak_x") if th_k != null else 0.0))
	if th_k != null and th_k.mech("kill_vent") > 0.0:
		th_k.heat = maxf(0.0, th_k.heat - th_k.heat_cap * th_k.mech("kill_vent"))
	streak_t = clock
	streak_peak = maxf(streak_peak, streak)
	rep_weight += Balance.REP_ELITE_KILLS * e.loot_mult if e.elite else e.loot_mult      # v0.7.7: the turf's reputation
	if e.elite:
		elite_kills += 1
	if e.boss:
		boss_kills += 1
		if e == boss:
			boss = null
		_banner("%s IS DOWN!" % e.boss_name.to_upper(), e.boss_color, 2.5)
		flux_won += BossDB.flux(threat_level)                                # v0.9.18: Flux, like a contract
	enemies.erase(e)
	var center := e.position + e.hit_offset
	var counts := {}
	for key in e.burns:
		if e.burns[key].stack_count > 0:
			counts[key] = e.burns[key].stack_count
	# v0.9.88 (Follow-up Survey M5): a kill is a kill. A mutant Flashpoint killed has no fuel on it, so its
	# death set nothing off. Toxic, Volatile and Overkill now take the flash's tank for the killer's.
	var flashed := e.flash_key if counts.is_empty() and Balance.FLASH_KILLS > 0 and clock - e.flash_t <= 0.25 else -1
	_death_behaviors(e, counts, center, flashed)
	set_rules.on_kill(e, center)
	if xr.any:
		xr.on_kill(e, counts, center)
	if arch_rules.any:
		arch_rules.on_kill(e, counts, center)
	var killer := -1
	var most := 0
	for key in counts:
		if int(counts[key]) > most:
			most = int(counts[key])
			killer = int(key)
		var kr := float(lo["tanks"][key]["behaviors"].get("kill_refill", 0.0))
		if kr > 0.0:
			player.thrower.refill(int(key), kr)
	if not sim:
		_death_fx(e.position, center, e.height)
	e.die()
	_sfx("enemy_die", -8.0, 0.2, 0.05)
	_drop_loot(e, center, killer)
	if run_log:
		run_log.kill(e)


## flashed: the tank whose Flashpoint volley made the kill, when the mutant died with no fuel on it (-1: not so).
func _death_behaviors(e: Enemy, counts: Dictionary, center: Vector2, flashed := -1) -> void:
	var tanks: Array = lo["tanks"]
	var spread_done := false
	var volatile_done := false
	var keys: Array = counts.keys()
	var by_flash := keys.is_empty() and flashed >= 0 and flashed < tanks.size()
	if by_flash:
		keys = [flashed]
	for key in keys:
		var prof: Dictionary = tanks[key]
		var beh: Dictionary = prof["behaviors"]
		# mechanics come from content (EffectMechanics); see CONTENT_GUIDE.md
		if int(beh.get("spread_targets", 0)) > 0 and not spread_done and not by_flash:      # (Spreading passes the fuel on it: there is none)
			effects.spread(e, counts, float(beh.get("spread_share", 0.5)), int(beh["spread_targets"]), 160.0)
			spread_done = true
		if int(beh.get("cloud_stacks", 0)) > 0:
			effects.add_area(e.position, float(beh.get("cloud_radius", 70.0)), key, int(beh["cloud_stacks"]),
				float(beh.get("cloud_seconds", 3.0)), prof["color"], false, true)
			# v0.9.70: with a boss on the field a second cloud forms on it (one cloud at a time: a new one moves it)
			if float(beh.get("cloud_boss", 0.0)) > 0.0 and boss != null and is_instance_valid(boss) and not boss.dead and boss != e:
				effects.boss_area(boss, maxf(float(beh.get("cloud_radius", 70.0)), boss.radius + 10.0), key, int(beh["cloud_stacks"]),
					float(beh.get("cloud_seconds", 3.0)), prof["color"])
		if int(beh.get("explode_stacks", 0)) > 0 and (not by_flash or Balance.FLASH_SPLASH > 0):      # v0.9.88 (Recipe Survey A3): Grease Fire's splash goes off on a flash kill too
			effects.explode(center, float(beh.get("explode_radius", 80.0)), key, int(beh["explode_stacks"]), prof["color"])
		if float(beh.get("explode_pct", 0.0)) > 0.0 and not volatile_done and not e.blast_killed:      # v0.9.9: Volatile (no chains)
			effects.blast(center, float(beh.get("explode_pct_radius", 80.0)), key, float(e.max_pools["health"]) * float(beh["explode_pct"]), prof["color"],
				float(beh.get("explode_big", 0.0)))
			volatile_done = true
	# v0.9.9: Overkill: what landed past the kill carries to the nearest burning mutant
	var ok := float(lo["behaviors"].get("overkill", 0.0))
	if ok > 0.0 and e.overkill_raw > 0.0 and not keys.is_empty():
		# v0.9.70: to the toughest burning mutant within 300 px, boss or not (it went to the nearest, so it stayed in the crowd)
		# v0.9.88: after a flash kill nothing is burning, so it goes to the toughest mutant within 300 px
		var best: Enemy = null
		var bd := 0.0
		for o in enemies:
			if o.dead or o == e or (o.stack_count() <= 0 and not by_flash) or center.distance_to(o.position + o.hit_offset) > 300.0 + o.radius:
				continue
			var left := float(o.pools["health"]) + float(o.pools["armor"]) + float(o.pools["shield"])
			if left > bd:
				bd = left
				best = o
		if best:
			var k0: int = keys[0]
			var p0: Dictionary = tanks[k0]
			Enemy.src = "overkill"
			best.apply_burn(e.overkill_raw * ok, {"health": p0["mult_health"], "shield": p0["mult_shield"], "armor": p0["mult_armor"]})
			best.last_damage = clock


## v0.9.25: what a kill's meat is worth now: the warm-up wave (a dial start's first level), the horn's
## window (the last HOT_WINDOW s before the truck, unless the exit is quiet) and a chosen mutator.
func meat_mult() -> float:
	var m := 1.0
	if start_threat > 0 and elapsed - start_elapsed < Balance.THREAT_INTERVAL:
		m *= Balance.WARMUP_MEAT
	if horned and state == State.EXTRACTING:
		m *= set_rules.hot_meat(Balance.HOT_MEAT)
	if chosen_mutator != "":
		m *= 1.0 + Balance.MUTATOR_PICK_BONUS
	return m


## Whether the warm-up wave is on (for the HUD).
func warmup() -> bool:
	return start_threat > 0 and elapsed - start_elapsed < Balance.THREAT_INTERVAL and state == State.RUNNING


var _hoarding := false


## v0.9.88, the loot overhaul: what a kill gives of the named materials (RecipeDB). Every five threat levels:
## the boss's trophy, three of the place's material from elites, and about nine mutant materials.
##  - a mutant's own material: one time in RecipeDB.DROP_ONE_IN (times `weight`: its loot weight and the run's
##    drop bonus);
##  - the place's material: the next elite killed carries one, RecipeDB.PLACE_PER_LEVEL times a level;
##  - a boss: its trophy, and now and then Black Ichor.
## From threat 30 each drop is two, from 40 three (RecipeDB.DEPTH).
func _drop_named(e: Enemy, center: Vector2, weight: float) -> void:
	var n := RecipeDB.depth_mult(threat_level)
	if RecipeDB.DROP_ONE_IN.has(e.type_id):
		var chance := weight / float(RecipeDB.DROP_ONE_IN[e.type_id])
		var got := int(floor(chance)) + (1 if rng.randf() < chance - floor(chance) else 0)
		if got > 0:
			_win_named(RecipeDB.mutant_id(e.type_id), got * n)
	if e.elite and not e.boss:
		if _place_due < 0.0:
			_place_due = floorf(threat) + 1.0 / RecipeDB.PLACE_PER_LEVEL
		if threat >= _place_due:
			_place_due += 1.0 / RecipeDB.PLACE_PER_LEVEL
			_win_named(RecipeDB.place_id(dest_id), n)
	if e.boss and not _hoarding:
		if threat_level >= RecipeDB.TROPHY_FROM:
			var tid := RecipeDB.trophy_id(dest_id)
			_win_named(tid, n)
			_feed("TROPHY: %s%s" % [RecipeDB.mat_name(tid).to_upper(), " x%d" % n if n > 1 else ""], RecipeDB.color(tid), "trophy")
			_num(center + Vector2(0, 80), "+%d %s" % [n, RecipeDB.mat_name(tid).to_upper()], RecipeDB.color(tid), 24, 1.6, 25.0)
			_sfx("crate", -2.0, 0.0)
		var one_in := RecipeDB.ichor_one_in(threat_level)
		if one_in > 0 and rng.randf() < 1.0 / float(one_in):
			_win_named(RecipeDB.RARE, 1)
			_feed(RecipeDB.RARE_NAME.to_upper(), RecipeDB.color(RecipeDB.RARE), "ichor")
			_banner(RecipeDB.RARE_NAME.to_upper(), RecipeDB.color(RecipeDB.RARE), 2.0)
			_sfx("extract_success", -4.0, 0.0)


func _win_named(id: String, n: int) -> void:
	named[id] = int(named.get(id, 0)) + n


func _drop_loot(e: Enemy, center: Vector2, killer := -1) -> void:
	var drops_mult := 1.0 if chosen_mutator == "" else 1.0 + Balance.MUTATOR_PICK_BONUS      # v0.9.25: the chosen mutator's bonus
	var kb: Dictionary = lo["tanks"][killer]["behaviors"] if killer >= 0 and killer < lo["tanks"].size() else {}
	# meat (Fryer Oil kills come out already fried and skip the smoker)
	var lm := e.loot_mult                      # v0.7.7: fewer, tougher mutants drop more each
	var meat_chance := Balance.MEAT_DROP_CHANCE * (1.0 + float(kb.get("kill_cuts", 0.0))) * lm
	if e.elite or rng.randf() < meat_chance:
		var cut: String = e.cut
		var value: float = float(WorldDB.CUTS[cut]["base"]) * Balance.MEAT_VALUE_BASE * (1.0 + Balance.MEAT_VALUE_PER_THREAT * threat_level) * meat_mult()
		var qty := 1
		if e.elite:                              # v0.9.63: an elite's two cuts, times its loot weight
			var want := 2.0 * lm
			qty = int(floor(want)) + (1 if rng.randf() < want - floor(want) else 0)
		elif meat_chance > 1.0:
			var extra := meat_chance - 1.0
			qty += int(floor(extra)) + (1 if rng.randf() < extra - floor(extra) else 0)
		if remote and remote.on:                 # v0.7.3: the Shoggoth's fee, one cut in five
			var kept := remote.tax(qty)
			if kept < qty:
				if sim or not _hud_ready or not hud.feed_has("shog"):
					_shog_took = 0                   # the line faded: start counting again
				_shog_took += qty - kept
				_feed("SHOGGOTH -%d" % _shog_took, Color("8fe06a"), "shog")
			qty = kept
		var fr := float(kb.get("fried", 0.0))
		if fr > 0.0:
			value = snappedf(value * (1.0 + fr), 0.01)
			var fkey := "%s@%.2f" % [cut, value]
			if not fried.has(fkey):
				fried[fkey] = [0, value]
			fried[fkey][0] = int(fried[fkey][0]) + qty
		else:
			value = snappedf(value, 0.01)
			var key := "%s@%.2f" % [cut, value]
			if not raw.has(key):
				raw[key] = [0, value]
			raw[key][0] = int(raw[key][0]) + qty
		_fly_pickup("pickup_meat", int(WorldDB.CUTS[cut]["frame"]), center)
	# Mutagen from elites past threat 15
	var taper := GameState.gear_taper(threat)
	if e.elite and threat_level >= 15 and rng.randf() < EndgameDB.MUTAGEN_ELITE_CHANCE * _mutagen_mult() * taper * lm:
		mutagen += 1
	# materials, by the pools the mutant carried
	for m in (EnemyDB.drop_of(e.type_id, plain_rng.randf()) if EnemyDB.plain_split() else EnemyDB.material_of(e.type_id)):      # v0.9.91 (B6)
		var chance := Balance.MAT_DROP_CHANCE * float(dest["mats"].get(m, 1.0)) * lm * drops_mult
		if e.elite or set_rules.on("wh_mats") or rng.randf() < chance:
			var amount := (1.0 + floorf(threat_level / 6.0)) * (3.0 * lm if e.elite else 1.0) * (lm if set_rules.on("wh_mats") and not e.elite else 1.0)
			if not e.elite and not set_rules.on("wh_mats") and chance > 1.0:
				amount *= chance                     # v0.9.63: a chance past certain is that many times the material
			mats[m] += amount
			pass                                 # (v0.9.63: materials tick up in the RAW CUTS window; no text)
	# ingredients
	var ing_chance := Balance.INGREDIENT_DROP_CHANCE * (2.0 if e.elite else 1.0) * lm * drops_mult
	for i in int(floor(ing_chance)) + (1 if rng.randf() < ing_chance - floor(ing_chance) else 0):      # (v0.9.63: past certain, more than one)
		var ing := _pick_weighted(dest["ingredients"])
		ings[ing] = int(ings.get(ing, 0)) + 1
	# v0.7.8: exotic materials, each at its own destination, from threat ExoticDB.DROP_FROM
	if threat_level >= ExoticDB.DROP_FROM:
		for xm in ExoticDB.materials_at(dest_id):
			if rng.randf() < (ExoticDB.ELITE_CHANCE * lm if e.elite else ExoticDB.DROP_CHANCE * lm):
				var xn := 1 + int(floor((threat_level - ExoticDB.DROP_FROM) / 5.0))
				exo[xm] = int(exo.get(xm, 0)) + xn
				_num(center + Vector2(0, 40), "+%d %s" % [xn, String(ExoticDB.MATERIALS[xm]["name"]).to_upper()], Color(ExoticDB.MATERIALS[xm]["color"]), 20, 1.1, 25.0)
	_drop_named(e, center, lm * drops_mult)
	# v0.9.3: a boss's hoard: a pile of the map's exotic material (from any threat)
	if e.boss:
		var mats := BossDB.materials(dest_id)
		if not mats.is_empty():
			var xm: String = mats[rng.randi() % mats.size()]
			var xn := BossDB.material_count(threat_level)
			exo[xm] = int(exo.get(xm, 0)) + xn
			_num(center + Vector2(0, 60), "+%d %s" % [xn, String(ExoticDB.MATERIALS[xm]["name"]).to_upper()], Color(ExoticDB.MATERIALS[xm]["color"]), 24, 1.6, 25.0)
	# v0.9.39 (Whole Hog 3): an elite's or a boss's second hoard: its materials, exotic material and Chemicals again
	if set_rules.on("wh_hoard") and e.elite and not _hoarding:
		_hoarding = true
		set_rules._count("hoard")
		var raw0 := raw.duplicate(true)
		var fried0 := fried.duplicate(true)
		_drop_loot(e, center, killer)
		raw = raw0                                   # (the hoard is gear and materials; the meat isn't doubled)
		fried = fried0
		_hoarding = false


func _pick_weighted(w: Dictionary) -> String:
	var total := 0.0
	for k in w:
		total += float(w[k])
	var r := rng.randf() * total
	for k in w:
		r -= float(w[k])
		if r <= 0.0:
			return k
	return w.keys()[0]


func _on_contact(e: Enemy) -> void:
	if xr.any and xr.bounce(e):
		e.at_truck = false                           # pushed back: it walks in again
		return
	enemies.erase(e)
	_pile.erase(e)
	contacts += 1
	if xr.any and xr.contact(e):                     # (v0.9.65: Oven Mitts is read when it arrives, above)
		e.vanish()
		return
	if sim:
		e.vanish()
		player.take_hit(Balance.CONTACT_DAMAGE)
		return
	var splat := Art.make_static("fx_splat")
	splat.position = e.position + Vector2(-10, -e.height * 0.4)
	fx.add_child(splat)
	var tw := splat.create_tween()
	tw.tween_property(splat, "modulate:a", 0.0, 0.5)
	tw.tween_callback(splat.queue_free)
	e.vanish()
	var hp0 := player.hp
	var armor0 := player.temp_hp
	player.take_hit(Balance.CONTACT_DAMAGE)
	if run_log:
		run_log.contact(e, hp0, armor0)


func _on_player_damaged(soaked: bool) -> void:
	cat_duck()                                   # v0.9.61: the cat ducks under the counter
	player.thrower.hit_vent()
	if sim:
		return
	_shake = 14.0 if not soaked else 7.0
	_sfx("armor_hit" if soaked else "hurt", -2.0, 0.1, 0.0)
	hud.flash_damage(soaked)


func _on_heat_damaged(soaked: bool) -> void:
	if sim:
		return
	_shake = 8.0
	_sfx("armor_hit" if soaked else "hurt", -4.0, 0.1, 0.0)
	hud.flash_damage(soaked)
	_banner("OVERHEATING!", UITheme.BAD, 0.6)


# ======================================================================= v0.4 mechanics the gun hands over
## Vent Cowl / Pit Boss: the gun dumps heat as a burst that burns everything near the pig.
func _on_vented(heat_spent: float, radius: float) -> void:
	var stacks := int(heat_spent / 10.0)
	if stacks <= 0:
		return
	var tank := player.thrower.active
	var prof: Dictionary = lo["tanks"][tank]
	var center := player.position + Vector2(0, -40)
	for e in enemies:
		if e.dead or center.distance_to(e.position + e.hit_offset) > radius + e.radius:
			continue
		var lc := e.local_clock(clock)
		BurnStacks.src = BurnStacks.SRC_GEAR
		e.add_stacks(tank, float(prof["dmg"]), stacks, lc + float(prof["burn"]), lc)
		reactions.landed(e, tank)
		e.last_hit = clock
	if not sim:
		_banner("VENT!", prof["color"], 0.5)


## v0.9.9: the gun hit 100% heat and locked out.
func _on_locked(seconds: float) -> void:
	if run_log and run_log.has_method("lockout"):
		run_log.lockout(seconds)
	if not sim:
		_banner("LOCKED OUT!", UITheme.BAD, minf(1.2, seconds))


## v0.9.9: a burst of the active fuel's stacks around the pig (Backfire on a lockout, Pit Boss on a hit).
## What one stack is worth when a mutation lands it (Backfire, Toxic). Bare: the tank's own damage. With
## Balance.LANDED_FULL (the lab, v0.9.88) it is what a stack fired at this moment is worth before the
## target's own multipliers: the kit's standing bonuses and Double Distill.
func landed_dmg(tank: int) -> float:
	var prof: Dictionary = lo["tanks"][tank]
	var d := float(prof["dmg"])
	if Balance.LANDED_FULL > 0:
		d *= 1.0 + player.thrower.unit_bonus(tank)
		var sm := float(prof["behaviors"].get("stack_mult", 0.0))
		if sm > 0.0:
			d *= sm
	return d


func _on_burst(stacks: int, radius: float) -> void:
	if stacks <= 0 or lo["tanks"].is_empty():
		return
	var tank := player.thrower.active
	var prof: Dictionary = lo["tanks"][tank]
	var center := player.position + Vector2(0, -40)
	var cone := radius >= 200.0                # v0.9.9: Backfire blows out down the flame: every mutant in the cone
	var origin := player.muzzle_position()
	var aim := player.aim_radians()
	var half := deg_to_rad(float(lo["cone"]) * 0.5)
	var reach: float = lo["range"]
	for e in enemies:
		if e.dead:
			continue
		if cone:
			var to := (e.position + e.hit_offset) - origin
			var dist := to.length()
			if dist > reach + e.radius or (dist > e.radius and absf(wrapf(to.angle() - aim, -PI, PI)) > half + atan2(e.radius, dist)):
				continue
		elif center.distance_to(e.position + e.hit_offset) > radius + e.radius:
			continue
		var lc := e.local_clock(clock)
		BurnStacks.src = BurnStacks.SRC_GEAR
		e.add_stacks(tank, landed_dmg(tank) if cone else float(prof["dmg"]), stacks, lc + float(prof["burn"]), lc)
		if radius < 200.0:                     # the Pit Boss set is gear and sets off reactions; Backfire (a mutation) doesn't
			reactions.landed(e, tank)
		e.last_hit = clock
	if not sim:
		_banner("BACKFIRE!" if radius >= 200.0 else "BURST!", prof["color"], 0.5)


## Molotov Mix: the tank you swapped away from leaves a burning pool where the flame was.
func _on_swap_pool(tank: int) -> void:
	var prof: Dictionary = lo["tanks"][tank]
	var pos := player.muzzle_position() + Vector2.from_angle(player.aim_radians()) * float(lo["range"]) * 0.5
	effects.add_area(pos, 120.0, tank, 1, 2.0, prof["color"], true)      # (v0.9.4: a gear pool: it can set off reactions)


# ======================================================================= v0.4 endgame: mutators
func _pick_mutator() -> String:
	var ids := EndgameDB.MUTATORS.keys()
	if ids.is_empty():
		return ""
	var unused := ids.filter(func(id): return not mutators.has(id))
	var pool: Array = unused if not unused.is_empty() else ids
	if Balance.MUTATOR_MAX > 0 and unused.is_empty():
		# v0.9.88: a mutator lands at most Balance.MUTATOR_MAX times a run; when all have, none lands.
		pool = ids.filter(func(id): return mutators.count(id) < Balance.MUTATOR_MAX)
		if pool.is_empty():
			return ""
	var w := {}
	for id in pool:
		w[id] = float(EndgameDB.MUTATORS[id]["weight"])
	var total := 0.0
	for k in w:
		total += float(w[k])
	var r := mut_rng.randf() * total
	for k in w:
		r -= float(w[k])
		if r <= 0.0:
			return k
	return w.keys()[-1]


func _add_mutator(id: String, chosen := false) -> void:
	if id == "" or not EndgameDB.MUTATORS.has(id):
		return
	var m: Dictionary = EndgameDB.MUTATORS[id]
	mutators.append(id)
	for p in growth:
		growth[p] = float(growth[p]) + float(m["growth"].get(p, 0.0))
	_count_mult *= float(m["count_mult"])
	_health_mult *= float(m["health_mult"])
	# v0.9.84: a mutator's elites add, they do not multiply: Elite Pack is 3 times, then 5, 7, 9 (it was 3, 9,
	# 27, 81..., and every elite's loot with it)
	_elite_mult += float(m["elite_mult"]) - 1.0
	_shield_regen = maxf(_shield_regen, float(m["shield_regen_delay"]))
	player.thrower.cool *= float(m["cool_mult"])
	if chosen:
		_banner("%s: +%d%% DROPS AND MEAT" % [String(m["name"]).to_upper(), int(round(Balance.MUTATOR_PICK_BONUS * 100.0))], Color("c070ff"), 2.4)
	else:
		_banner("INFESTED: " + String(m["name"]).to_upper(), Color("c070ff"), 2.0)


func _mutagen_mult() -> float:
	var m := 1.0
	for id in mutators:
		m *= float(EndgameDB.MUTATORS[id]["mutagen_mult"])
	return m


## The weekly Gauntlet: this week's seed, destination and mutators, starting at threat 20.
func _start_gauntlet() -> void:
	var g: Dictionary = GameState.gauntlet_week()
	rng.seed = int(g["seed"])
	spawn_rng.seed = rng.seed ^ 0x5eed5
	plain_rng.seed = rng.seed ^ 0x91a1b6       # v0.9.91 (B6): its own stream, so the fight's rolls are the ones they were
	mut_rng.seed = rng.seed ^ 0x3a7a7
	boss_rng.seed = rng.seed ^ 0xb0557
	flare_rng.seed = rng.seed ^ 0xf1a4e
	jitter_rng.seed = rng.seed
	if player:
		player.rng.seed = rng.seed ^ 0xb0b5
	elapsed = EndgameDB.GAUNTLET_START_THREAT * Balance.THREAT_INTERVAL
	threat = elapsed / Balance.THREAT_INTERVAL
	threat_level = int(threat)
	for id in g["mutators"]:
		_add_mutator(id)
	_banner("GAUNTLET: WEEK %d" % int(g["week"]), Color("c070ff"), 2.4)


# ======================================================================= extraction / end
func start_extraction() -> void:
	if state != State.RUNNING:
		return
	state = State.EXTRACTING
	extract_timer = Balance.EXTRACTION_TIME
	_engine_t = 0.0
	_engine_caught = false
	_sfx("extract_start", 0.0, 0.0)
	_banner("STARTING THE TRUCK - SURVIVE!", UITheme.ACCENT, 2.0)


## v0.9.25: E a second time before the horn: the truck comes quietly (plain meat, no horn wave).
func quiet_exit() -> void:
	if state != State.EXTRACTING or horned or extract_quiet:
		return
	extract_quiet = true
	_banner("QUIET EXIT: NO HORN, PLAIN MEAT", UITheme.TEXT_DIM, 1.6)


## v0.9.25: the horn: HOT_WINDOW s before the truck it calls a dense wave, and until the truck comes every
## kill pays HOT_MEAT meat. The 8-Ball's runs take it (the Shoggoth never presses E twice).
func _horn() -> void:
	horned = true
	_sfx("threat_up", 0.0, -0.4)
	_banner("THE HORN! ALL IN: X%d MEAT FOR %d S" % [int(Balance.HOT_MEAT), int(Balance.HOT_WINDOW)], UITheme.HOT, 2.2)
	next_wave = _plan_wave(Balance.HOT_WAVE_MULT, true)
	_spawn_wave(true)
	_spawn_timer = maxf(_spawn_timer, 1.0)
	next_wave = _plan_wave()


## v0.9.61: the chef cat is his own sprite behind the serving counter (he used to be cut out of the
## truck's picture): two poses, facing front and looking aside. He breathes, glances about, pads
## along the counter and ducks under it when the pig is hit.
func _add_truck_cat() -> void:
	if truck == null or not Art.has_sprite("truck_cat"):
		return
	truck_cat = Sprite2D.new()
	truck_cat.name = "TruckCat"
	truck_cat.texture = Art.frame_texture("truck_cat", 0)
	truck_cat.centered = false
	truck_cat.offset = -Art.origin_of("truck_cat")
	# (a child of the truck, which is drawn at half its art's size: so is he, in the art's own px)
	truck_cat.scale = Vector2.ONE * (Art.scale_of("truck_cat") / Art.scale_of("meat_truck"))
	truck_cat.position = _cat_spot()
	# only what is above the counter shows: he ducks behind it
	var clip := Control.new()
	clip.name = "CatWindow"
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sill := _cat_spot()
	var k := 1.0 / Art.scale_of("meat_truck")
	_cat_win = sill + Vector2(-70.0, -90.0) * k
	clip.position = _cat_win
	clip.size = Vector2(140.0, 90.0) * k
	truck.add_child(clip)
	clip.add_child(truck_cat)
	truck_cat.position = Vector2(70.0, 90.0) * k
	_cat_decide = 1.5 + rng.randf() * 2.0


## The cat's spot (his paws on the sill), in the truck's own px from its origin.
func _cat_spot() -> Vector2:
	return Art.point("meat_truck", "sill") / Art.scale_of("meat_truck")


func cat_duck(secs: float = 1.2) -> void:
	_cat_duck = maxf(_cat_duck, secs)


func _truck_cat_idle(delta: float) -> void:
	if truck_rail != null and truck != null:
		truck_rail.position = truck.position
		truck_rail.offset = _rail_off + (truck.offset - _truck_off)
	if truck_cat == null:
		return
	(truck_cat.get_parent() as Control).position = _cat_win + (truck.offset - _truck_off)     # (he shudders with the truck)
	_cat_t += delta
	_cat_decide -= delta
	_cat_duck = maxf(0.0, _cat_duck - delta)
	_cat_down = move_toward(_cat_down, 1.0 if _cat_duck > 0.0 else 0.0, delta * (7.0 if _cat_duck > 0.0 else 2.5))
	if _cat_decide <= 0.0 and _cat_duck <= 0.0:
		var k := rng.randf()
		if _cat_walk != 0 or k < 0.4:
			_cat_walk = 0                                              # sits, facing front
			_cat_look(0, false)
			_cat_decide = rng.randf_range(1.5, 5.0)
		elif k < 0.75:
			_cat_look(1, rng.randf() < 0.65)                           # glances aside (more often at the fight)
			_cat_decide = rng.randf_range(1.0, 3.0)
		else:
			_cat_walk = 1 if rng.randf() < 0.5 else -1
			if absf(_cat_x + _cat_walk * 6.0) > CAT_RANGE:
				_cat_walk = -_cat_walk
			_cat_look(1, _cat_walk > 0)
			_cat_decide = rng.randf_range(0.5, 1.6)
	if _cat_walk != 0 and _cat_duck <= 0.0:
		_cat_x = clampf(_cat_x + _cat_walk * 9.0 * delta, -CAT_RANGE, CAT_RANGE)
		if absf(_cat_x) >= CAT_RANGE:
			_cat_walk = 0
			_cat_look(0, false)
	var bob := (absf(sin(_cat_t * 9.0)) * 1.5) if _cat_walk != 0 else 0.0
	var k2 := 1.0 / Art.scale_of("meat_truck")
	truck_cat.position = Vector2(70.0 + _cat_x, 90.0 - bob + _cat_down * CAT_DUCK) * k2
	# breathing: he swells a little, from the sill up
	var breath := 1.0 + sin(_cat_t * 2.2) * 0.018
	var base := Art.scale_of("truck_cat") / Art.scale_of("meat_truck")
	truck_cat.scale = Vector2(base * (2.0 - breath), base * breath)


## Which way the cat looks: frame 0 faces front, frame 1 looks aside (drawn looking left; flipped it
## looks right, toward the fight).
func _cat_look(frame: int, right: bool) -> void:
	truck_cat.texture = Art.frame_texture("truck_cat", frame)
	truck_cat.flip_h = right and frame == 1


## v0.8.7: the engine turning over while you hold on: puffs from low on the truck's back, the truck
## shuddering, both quicker as it gets closer; it catches 3 s before it can go.
func _engine(delta: float) -> void:
	if sim or truck == null:
		return
	var left := clampf(extract_timer / Balance.EXTRACTION_TIME, 0.0, 1.0)
	_engine_t -= delta
	if _engine_t <= 0.0:
		_engine_t = lerpf(0.18, 1.1, left) * rng.randf_range(0.7, 1.3)
		_puff(truck.position + Art.point("meat_truck", "exhaust"), 1.0 - left)
		truck.offset = _truck_off + Vector2(0, -rng.randf_range(0.0, lerpf(2.0, 0.6, left)))
		var tw := truck.create_tween()
		tw.tween_property(truck, "offset", _truck_off, 0.12)
	if extract_timer <= 3.2 and not _engine_caught:
		_engine_caught = true
		_sfx("extract_success", -4.0, 0.0)
		_banner("THE ENGINE CATCHES!", UITheme.GOOD, 1.6)


func _puff(at: Vector2, strength: float) -> void:
	var s := Art.make_static("fx_smoke")
	s.position = at
	s.z_index = 2
	s.modulate = Color(0.5, 0.47, 0.45, lerpf(0.85, 1.0, strength))
	s.scale *= lerpf(2.4, 3.6, strength)          # the smoke sprite is 10 px: a puff is 24-36 px
	fx.add_child(s)
	var tw := s.create_tween()
	tw.set_parallel(true)
	tw.tween_property(s, "position", at + Vector2(rng.randf_range(8, 34), rng.randf_range(-60, -36)), 1.4)
	tw.tween_property(s, "scale", s.scale * 2.2, 1.4)
	tw.tween_property(s, "modulate:a", 0.0, 1.4)
	tw.chain().tween_callback(s.queue_free)


func _extraction_complete() -> void:
	state = State.EXTRACTED
	if set_rules.on("wh_tail"):              # v0.9.39 (Whole Hog 4): v0.9.89: one more of the place's trophy for every boss killed (it was a crate)
		for i in boss_kills:
			_win_named(RecipeDB.trophy_id(dest_id), 1)
			set_rules._count("tail")
	player.thrower.stop()
	if sim:
		_finish(true)
		return
	_banner("EXTRACTED!", UITheme.GOOD, 2.0)
	# v0.8.7: the truck pulls away left with the pig and his tanks on the roof
	var tw := create_tween()
	tw.set_parallel(true)
	var go := -Balance.PLAYER_POS.x - 520.0
	if truck:
		tw.tween_property(truck, "position:x", truck.position.x + go, 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(player, "position:x", player.position.x + go, 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func(): _finish(true))


func _on_player_died() -> void:
	if state == State.EXTRACTED or state == State.DEAD:
		return
	state = State.DEAD
	if sim:
		_finish(false)
		return
	_shake = 22.0
	_sfx("death", 0.0, 0.0)
	_banner("ROASTED", UITheme.BAD, 2.5)
	get_tree().create_timer(1.8).timeout.connect(func(): _finish(false))


func abandon() -> void:
	if _finished:
		return
	player.thrower.stop()
	if state == State.EXTRACTED:     # v0.6.2: the truck already has you; quitting the exit animation keeps the haul
		_finish(true)
		return
	state = State.DEAD
	_finish(false)


func _finish(extracted: bool) -> void:
	if _finished:
		return
	_finished = true
	if not sim:
		Sfx.set_flame(false)
	var result := {
		"extracted": extracted, "time": elapsed - start_elapsed, "threat": threat_level, "kills": kills, "dest": dest_id,
		"cond": cond.duplicate(),                                                                             # v0.9.34
		"start_threat": start_threat, "eightball": GameState.eightball_on() and eb_run,                                  # v0.7.7
		"raw": raw.duplicate(true), "raw_count": raw_count(), "mats": mats.duplicate(), "ingredients": ings.duplicate(),
		"blueprint": blueprint, "cook_frac": cook_frac(), "smoker_total": smoker_total,
		"fried": fried.duplicate(true), "mutagen": mutagen, "mutators": mutators.duplicate(), "gauntlet": gauntlet,
		"fuel_units": player.thrower.units_by_fuel(), "loadout_code": GameState.build_code(),
		"dial": dial, "threat_f": threat, "elites": elite_kills, "bosses": boss_kills, "channels": Enemy.tally.duplicate(), "channels_boss": Enemy.tally_boss.duplicate(), "fuels": Enemy.tally_fuel.duplicate(), "fuels_boss": Enemy.tally_fuel_boss.duplicate(), "fuel_look": fuel_look(), "reactions": reactions.counts.duplicate() if reactions else {}, "hp_left": player.hp if player else 0,     # v0.7.2: the career journal
		"remote_share": remote.share() if remote else 0.0, "remote_eaten": remote.eaten if remote else 0,         # v0.7.3
		"remote_called": remote.called if remote else "",
		"rep_weight": rep_weight,                                                                          # v0.7.7
		"exo_mats": exo.duplicate(), "named": named.duplicate(),                                                                       # v0.7.8
		"flux": flux_won,                                                                                  # v0.9.18: from bosses
		"mutator": chosen_mutator, "quiet": extract_quiet, "horned": horned,                              # v0.9.25: the run's shape
	}
	GameState.bank_run(result)
	if run_log:
		run_log.finish(extracted)
	if not sim:
		hud.show_result(GameState.last_run)


## v0.7.5: tests set this to see the result screen's keys leave without changing scene.
static var leave_hook := Callable()


func return_to_hub() -> void:
	get_tree().paused = false
	if leave_hook.is_valid():
		leave_hook.call()
		return
	get_tree().change_scene_to_file("res://scenes/hub.tscn")


# ======================================================================= fx
func _death_fx(feet: Vector2, center: Vector2, h: float) -> void:
	var burst := CPUParticles2D.new()
	burst.texture = Art.texture("fx_ash")
	burst.amount = 18
	burst.lifetime = 0.9
	burst.one_shot = true
	burst.explosiveness = 0.9
	burst.direction = Vector2.UP
	burst.spread = 70.0
	burst.initial_velocity_min = 60.0
	burst.initial_velocity_max = 150.0
	burst.gravity = Vector2(0, 160)
	burst.scale_amount_min = 2.0
	burst.scale_amount_max = 4.0
	burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	burst.emission_rect_extents = Vector2(h * 0.2, h * 0.3)
	burst.position = center
	fx.add_child(burst)
	burst.emitting = true
	var embers := CPUParticles2D.new()
	embers.texture = Art.texture("fx_ember")
	embers.material = _add_mat
	embers.amount = 14
	embers.lifetime = 0.8
	embers.one_shot = true
	embers.explosiveness = 0.8
	embers.direction = Vector2.UP
	embers.spread = 50.0
	embers.initial_velocity_min = 80.0
	embers.initial_velocity_max = 200.0
	embers.gravity = Vector2(0, -40)
	embers.scale_amount_min = 2.0
	embers.scale_amount_max = 3.0
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.9, 0.5, 1.0))
	g.set_color(1, Color(1.0, 0.25, 0.05, 0.0))
	embers.color_ramp = g
	embers.position = center
	fx.add_child(embers)
	embers.emitting = true
	get_tree().create_timer(1.5).timeout.connect(burst.queue_free)
	get_tree().create_timer(1.5).timeout.connect(embers.queue_free)
	var scorch := Art.make_static("fx_scorch")
	scorch.position = feet
	scorch.scale *= clampf(h / 90.0, 0.7, 2.0)
	decals.add_child(scorch)
	if decals.get_child_count() > 50:
		decals.get_child(0).queue_free()
	var tw := scorch.create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(scorch, "modulate:a", 0.0, 3.0)
	tw.tween_callback(scorch.queue_free)


func _fly_pickup(art_id: String, frame: int, from: Vector2) -> void:
	if sim:
		return
	var s := Art.make_static(art_id, frame)
	s.position = from
	s.z_index = 25
	fx.add_child(s)
	var dest_pos := field_at(hud.loot_anchor())       # (v0.9.63: the HUD's px to the field)
	var up := from + Vector2(rng.randf_range(-30, 30), -50)
	var tw := s.create_tween()
	tw.tween_property(s, "position", up, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "position", dest_pos, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(s, "scale", s.scale * 0.6, 0.55)
	tw.tween_callback(_pickup_arrived.bind(s))


func _pickup_arrived(s: Node) -> void:
	s.queue_free()
	hud.pulse_loot()
	_sfx("meat_sold", -14.0, 0.1, 0.06)


func _update_shake(delta: float) -> void:
	if not Settings.screen_shake:
		_shake = 0.0
	if _shake > 0.0:
		_shake = move_toward(_shake, 0.0, delta * 40.0)
		camera.offset = Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * _shake
	else:
		camera.offset = Vector2.ZERO
