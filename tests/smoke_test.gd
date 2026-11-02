extends Node
## Headless smoke test: plays a run with an auto-aiming bot, extracts, and
## checks that proceeds were banked. Run with:
##   godot --headless --fixed-fps 60 res://tests/smoke_test.tscn

var run: RunController
var t := 0.0
var next_report := 0.0
var extract_at := 75.0
var start_funds := 0
var done := false

func _ready() -> void:
	GameState.save_path = "user://test_save.json"   # never touch the real save
	GameState.new_game()
	var args := OS.get_cmdline_user_args()
	if "strong" in args:
		# late-game loadout to stress the endless scaling
		for b in ["line_sewer", "tank_tanker", "nozzle_fan"]:
			var it := GameState.make_item(b, 4, [{"id": "sticky", "value": 0.3}, {"id": "potent", "value": 0.2}])
			GameState.stash.append(it)
			GameState.equip(it["uid"])
		GameState.owned_fuels.append("fuel_hooch")
		GameState.fuel_id = "fuel_hooch"
		GameState.owned_armors.append("armor_fridge")
		GameState.armor_id = "armor_fridge"
		GameState.upgrades["still"] = 12
	if "noextract" in args:
		extract_at = 99999.0
	start_funds = GameState.funds
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	var s := GameState.compute_stats()
	print("flow=%.1f cap=%.0f cone=%.0f range=%.0f dmg=%.2f burn=%.2f peak_dps=%.0f" % [s.flow, s.capacity, s.cone, s.range, s.stack_damage, s.burn_duration, s.peak_dps])

var _wall := 0

func _process(delta: float) -> void:
	if done:
		return
	if _wall == 0:
		_wall = Time.get_ticks_msec()
	t += delta
	var p := run.player
	if p and p.alive and run.state <= RunController.State.EXTRACTING:
		# aim at nearest enemy and fire in bursts that respect fuel
		var best: Enemy = null
		var bd := INF
		for e in run.enemies:
			var d := e.position.distance_to(p.position)
			if d < bd:
				bd = d; best = e
		p._mouse_aim = false
		if best:
			var to := (best.position + best.hit_offset) - p.arm_pivot.global_position
			p.aim_deg = clampf(rad_to_deg(to.angle()), Balance.AIM_MIN_DEG, Balance.AIM_MAX_DEG)
			p.arm_pivot.rotation = deg_to_rad(p.aim_deg)
		var in_range := best != null and bd < float(run.stats["range"]) + 150.0
		if in_range and p.thrower.fuel >= 1.0:
			Input.action_press("fire")
		else:
			Input.action_release("fire")
	if t >= next_report:
		next_report += 5.0 if not "strong" in OS.get_cmdline_user_args() else 30.0
		var max_stacks := 0
		for e in run.enemies:
			max_stacks = maxi(max_stacks, e.burn.stack_count)
		print("t=%5.1f state=%d threat=%d enemies=%d kills=%d meat=%d $%d fuel=%.0f hp=%d temp=%.1f max_stacks=%d salvage=%d" % [
			run.elapsed, run.state, run.threat_level, run.enemies.size(), run.kills, run.meat_count,
			run.proceeds, p.thrower.fuel, p.hp, p.temp_hp, max_stacks, run.salvage.size()])
	if run.state == RunController.State.RUNNING and t >= extract_at:
		print("-> calling extraction")
		run.start_extraction()
	if run._finished and not done:
		done = true
		Input.action_release("fire")
		print("wall seconds: ", (Time.get_ticks_msec() - _wall) / 1000.0, " for sim seconds ", t)
		print("RESULT ", GameState.last_run.get("extracted"), " proceeds=", GameState.last_run.get("proceeds"),
			  " funds ", start_funds, " -> ", GameState.funds, " stash=", GameState.stash.size())
		get_tree().create_timer(0.5).timeout.connect(get_tree().quit)
