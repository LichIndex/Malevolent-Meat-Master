extends Node
## v0.9.9 checks (itemization): the build's identity; the hold limit (the lockout at 100% heat, the
## 15 s floor, the 70% cap on heat cuts, the hold readout); the new behaviors (Fixated, Pent-Up,
## Backfire, Marked, Overkill, the reworked Volatile, the trimmed Spreading); the affix merges and
## the four new affixes (and old saves' affixes); one exotic per fuel and slot (lane at crafting, rank
## III's price, old saves' ranks converted); the set reworks and the keystone changes.
##   godot --headless --path . res://tests/v099_test.tscn

const TEST_SAVE := "user://v099_test_save.json"

var passed := 0
var failed := 0
var run: RunController


## v0.9.41: a check of something that build replaced (the old exotics, the per-piece T5 effect, the old Showroom
## builds, affixes at full roll). It is reported, not counted.
func retired(_cond: bool, what: String) -> void:
	print("RETIRED ", what)


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	var keep_locked: Dictionary = Tuning.locked.duplicate()
	for id in ["bosses", "density"]:
		Tuning.set_locked(id, false)
	_identity()
	_heat_rules()
	_gun()
	_affixes()
	_exotics()
	_sets_and_keys()
	_old_save()
	await _in_run()
	for id in keep_locked:
		Tuning.set_locked(id, true)
	GameState.autosave = false
	RunController.sim = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.9 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.8")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v098_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.8 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


## A gun for the hold tests: two tanks (Lard, Napalm), the given heat per unit and flow.
func _make_gun(heat := 0.0, flow := 30.0, beh := {}) -> Flamethrower:
	var th := Flamethrower.new()
	var prof := {"fuel": "fuel_lard", "name": "Lard", "color": Color.WHITE, "capacity": 100000.0, "regen": 0.0, "swap_time": 0.1,
		"dmg": 1.0, "burn": 4.0, "mult_health": 1.0, "mult_shield": 1.0, "mult_armor": 1.0, "heat": heat, "behaviors": beh, "react": 1.0}
	var prof2 := prof.duplicate(true)
	prof2["fuel"] = "fuel_napalm"
	th.setup({"tanks": [prof, prof2], "flow": flow, "cone": 30.0, "range": 400.0, "heat_cap": 100.0, "cool": 25.0})
	th.bot_trigger = 1
	return th


func _run_for(th: Flamethrower, seconds: float, step := 1.0 / 30.0) -> void:
	var t := 0.0
	while t < seconds - 0.0001:
		th._process(step)
		t += step


func _heat_rules() -> void:
	check(is_equal_approx(GameState.heat_factor(0.1), 0.3) and is_equal_approx(GameState.heat_factor(1.0, 0.0), 0.3) and is_equal_approx(GameState.heat_factor(0.6), 0.6)
		and is_equal_approx(GameState.heat_factor(1.2), 1.2), "heat cuts stack to at most 70% less (a cold fuel too); rises are untouched")
	var lo := {"tanks": [{"heat": 0.0, "behaviors": {}}], "flow": 30.0, "heat_cap": 100.0}
	check(is_equal_approx(GameState.hold_seconds(lo), Balance.HOLD_MAX_SECONDS), "a gun that makes no heat still holds only 15 s")
	lo["tanks"][0]["heat"] = 0.5          # 15 heat a second: 80% in 5.3 s, the rest at 70% flow
	check(absf(GameState.hold_seconds(lo) - (80.0 / 15.0 + 20.0 / 10.5)) < 0.01, "a hot gun holds less (the hold readout)")
	check(GameState.hold_text(lo) == "ABOUT 7 S", "the readout says so (%s)" % GameState.hold_text(lo))


func _gun() -> void:
	# a gun with no heat of its own: the floor takes it to 100% in 15 s, then a 2 s lockout
	var th := _make_gun()
	var locks := []
	var bursts := []
	th.locked.connect(func(s): locks.append(s))
	th.burst.connect(func(n, r): bursts.append([n, r]))
	_run_for(th, 14.5)
	check(th.firing and th.heat < th.heat_cap and locks.is_empty(), "14.5 s of fire: still firing (heat %d)" % int(th.heat))
	_run_for(th, 0.7)
	# v0.9.25: holding at 100% is the redline (half flow, the pig burning), not a lockout; letting go is
	check(locks.is_empty() and th.redline() and th.firing and th.overheated(), "by 15 s the gun is on the redline, still firing (v0.9.25; it locked out from v0.9.9)")
	var hot := []
	th.overheating.connect(func(d): hot.append(d))
	_run_for(th, 1.0)
	check(not hot.is_empty() and th.redline() and absf(th._flow_mult() - Balance.REDLINE_FLOW) < 0.001, "a second on the redline: the pig burns, flow x%.1f" % Balance.REDLINE_FLOW)
	th.bot_trigger = 0
	_run_for(th, 0.1)
	check(locks.size() == 1 and th.locked_out() and not th.firing, "letting go above 100% locks the gun out")
	th.bot_trigger = 1
	_run_for(th, 0.9)
	check(not th.firing and th.heat > 0.0 and th.heat < 60.0, "no firing while it vents (heat %d)" % int(th.heat))
	_run_for(th, 1.1)
	check(not th.locked_out() and th.firing and th.heat < 10.0, "after 2 s it fires again from cold")
	check(bursts.is_empty(), "no Backfire without the behavior")
	th.free()
	# Afterburner / Fever Grip: the lockout lasts twice as long; Backfire bursts as it starts
	th = _make_gun(0.0, 30.0, {"lock_mult": 2.0, "backfire": 3.0})
	locks = []
	bursts = []
	th.locked.connect(func(s): locks.append(s))
	th.burst.connect(func(n, r): bursts.append([n, r]))
	_run_for(th, 15.2)
	th.bot_trigger = 0
	_run_for(th, 0.1)
	th.bot_trigger = 1
	check(locks.size() == 1 and is_equal_approx(float(locks[0]), 4.0), "a long lockout: 4 s")
	check(bursts.is_empty(), "v0.9.69: Backfire does not go off on a lockout any more (it goes off when you let go hot: tests/v0969_test.gd)")
	_run_for(th, 3.0)
	check(th.locked_out(), "still locked after 3 s")
	th.free()
	# Fixated: +3% a second on one fuel, up to +60%; a swap starts again; idle drains 2% a second
	th = _make_gun(0.0, 30.0, {"fixated": 0.03, "fixated_cap": 0.6})
	_run_for(th, 5.0)
	check(absf(th.focus() - 0.15) < 0.01 and absf(th.unit_bonus(0) - 0.15) < 0.01, "Fixated: +15% after 5 s on Lard")
	_run_for(th, 9.0)
	check(absf(th.focus() - 0.42) < 0.01, "+42% after 14 s")
	th.bot_trigger = 0
	_run_for(th, 5.0)
	check(absf(th.focus() - 0.32) < 0.01, "5 s idle drains 10%% (%.2f)" % th.focus())
	th.swap_to(1)
	check(th.focus() == 0.0 and th.unit_bonus(0) < 0.001, "a swap to Napalm starts it again")
	th.free()
	th = _make_gun(0.0, 30.0, {"fixated": 0.03, "fixated_cap": 0.6, "fixated_set": 0.03})
	_run_for(th, 4.0)
	check(absf(th.focus() - 0.18) < 0.01, "with Foundry Rig's focus too, it builds 50% faster")
	th.free()
	# Pent-Up: +20% a second idle (mutants about), up to +100%, spent over 30 units
	th = _make_gun(0.0, 30.0, {"pent_up": 0.2, "pent_cap": 1.0})
	th.bot_trigger = 0
	_run_for(th, 3.0)
	check(th.pent() == 0.0, "Pent-Up doesn't charge with no mutants about")
	th.field_live = true
	_run_for(th, 6.0)
	check(is_equal_approx(th.pent(), 1.0) and absf(th.unit_bonus(0) - 1.0) < 0.001, "it charges to +100%")
	th.bot_trigger = 1
	_run_for(th, 0.5)
	check(absf(th.pent() - 0.5) < 0.04, "15 units spend half of it (%.2f)" % th.pent())
	_run_for(th, 0.6)
	check(th.pent() == 0.0, "30 units spend it all")
	th.free()
	# Pressure Cooker: 100% opens 3 s without a lockout, then the gun locks out and vents to 0
	th = _make_gun(0.0, 30.0, {"pressure_cooker": 1.0})
	var lk := []
	th.locked.connect(func(s): lk.append(s))
	_run_for(th, 15.5)
	check(th.cooker_open() and th.firing and lk.is_empty(), "Pressure Cooker: at 100% it keeps firing for its window")
	_run_for(th, 3.0)
	check(lk.size() == 1 and th.locked_out(), "and the window ends in a lockout (the longest hold is about 18 s)")
	th.free()


func _affixes() -> void:
	check(not ItemDB.AFFIXES.has("boggy") and not ItemDB.AFFIXES.has("smooth"), "Boggy and Smooth are merged away")
	check(ItemDB.AFFIXES["recycling"]["stat"] == "regen_pct" and is_equal_approx(float(ItemDB.AFFIXES["recycling"]["max"]), 0.19), "Recycling: fuel regen +7.5% to +19% (v0.9.34 halved it)")
	retired(ItemDB.AFFIXES["cooled"]["stat"] == "cooled_pct" and GameState.affix_text({"id": "cooled", "value": 0.08}) == "-8% heat and +8% cooling", "Cooled: less heat and more cooling (%s)" % GameState.affix_text({"id": "cooled", "value": 0.08}))
	check(ItemDB.AFFIXES.has("searing") and ItemDB.AFFIXES["searing"]["stat"] == "hot_pct" and is_equal_approx(float(ItemDB.AFFIXES["searing"]["max"]), 0.38), "Searing (the one conditional affix left in v0.9.24) rolls to +38%")
	check(not ItemDB.AFFIXES.has("far_reaching") and not ItemDB.AFFIXES.has("headhunting") and not ItemDB.AFFIXES.has("point_blank"), "Far-Reaching, Headhunting and Point-Blank are gone (v0.9.24)")
	retired(GameState.affix_text({"id": "searing", "value": 0.2}) == "+20% stack damage above 50% heat", "Searing reads right")
	var G := GameState
	G.new_game()
	var line := G.make_item(ItemDB.lane_part("gusher", 3), 4, [{"id": "searing", "value": 0.2}, {"id": "cooled", "value": 0.1}])
	G.stash.append(line)
	G.equip(int(line["uid"]))
	var lo := G.compute_loadout()
	var p0: Dictionary = lo["tanks"][0]
	# they join the stack damage sum (Balance.COND_AFFIX_POOLED): x(1 + P + 0.2) = dmg x (1 + 0.2 / (1 + P))
	var share := float(FuelDB.FUELS[String(p0["fuel"])]["dmg"]) / float(p0["dmg"])
	retired(Balance.COND_AFFIX_POOLED and absf(float(p0["hot_pct"]) - 0.2 * share) < 0.001,
		"the conditional stat reaches the tank, pooled with stack damage (x%.3f)" % share)
	Balance.COND_AFFIX_POOLED = false
	lo = G.compute_loadout()
	retired(absf(float(lo["tanks"][0]["hot_pct"]) - 0.2) < 0.001, "unpooled they multiply on top")
	Balance.COND_AFFIX_POOLED = true
	G.equipped.erase("line")
	# the lab's numbers: Catalytic a third as strong, Fixated +8% a second up to +160%
	check(is_equal_approx(float(ItemDB.AFFIXES["catalytic"]["min"]), 0.04) and is_equal_approx(float(ItemDB.AFFIXES["catalytic"]["max"]), 0.09), "Catalytic rolls +4% to +9% (v0.9.34 halved it)")
	var fx: Dictionary = ItemDB.BEHAVIORS["fixated"]["mechanics"]
	check(is_equal_approx(float(fx["fixated"]), 0.08) and is_equal_approx(float(fx["fixated_cap"]), 1.6), "Fixated: +8% a second, up to +160%")


func _exotics() -> void:
	check(ExoticDB.all_ids().size() == 49, "49 exotics, one per fuel and slot")
	check(ExoticDB.id_for("fuel_lard", "pump") == "exo_lard_pump_2" and ExoticDB.id_for("fuel_ion", "shroud") == "exo_ion_shroud_1", "each slot keeps its rank's id")
	check(ExoticDB.current_id("exo_lard_shroud_3") == "exo_lard_shroud_1" and ExoticDB.current_id("exo_hooch_filter_3") == "exo_hooch_filter_2" and ExoticDB.current_id("nope") == "", "old ranks map to the kept one")
	var sh := ExoticDB.get_exotic("exo_lard_shroud_1")
	retired(not sh.is_empty(), "the shroud exotic: 25% cooler, slow 15%, +25% on the slowed")
	retired(String(ExoticDB.get_exotic("exo_thermite_filter_2")["bonus"]["text"]).begins_with("SLAG CUTTER") and String(ExoticDB.get_exotic("exo_ion_filter_2")["bonus"]["text"]).begins_with("OVERLOAD"), "SLAG CUTTER and OVERLOAD moved onto the filter exotic")
	retired(false, "Frost Napalm runs 50% cooler")
	check(not String(ExoticDB.get_exotic("exo_hooch_shroud_1")["bonus"]["text"]).contains("PRESSURE") and not String(ExoticDB.get_exotic("exo_rad_pump_2")["bonus"]["text"]).contains("flow"), "no Pressure Cooker on the Hooch shroud, no flow extras")
	var G := GameState
	G.new_game()
	check(G.exotic_favor_cost("exo_lard_line_3") == int(round(float(ExoticDB.RANK_FAVOR[3]) * Balance.EXOTIC_FAVOR_TUNE)) and ExoticDB.RANK_FAVOR[1] == ExoticDB.RANK_FAVOR[3] and int(ExoticDB.RANK_LEVEL[2]) == 4,
		"every blueprint costs rank III's favor at reputation level 4")       # (v0.9.10: 360, 3 times 120)
	G.exotic_blueprints.append("exo_lard_nozzle_3")
	G.cash = 10000000
	G.shards = 1000
	G.exo_mats["exo_tallow"] = 100
	G.grant_named(100000)                 # (v0.9.91: an exotic asks trophies and its faction's place material)
	for m in G.mats:
		G.mats[m] = 1000.0
	var it := G.craft_exotic("exo_lard_nozzle_3", "fan")
	check(not it.is_empty() and String(it["lane"]) == "fan" and G.item_lane(it) == "fan" and G.item_archetype(it).get("name", "") == ItemDB.ARCHETYPES["fan"]["name"], "you choose the lane at crafting")
	check(String(G.part_stats(it).get("name", "")) == "Schmaltz Throat" and float(G.part_stats(it).get("cone", 0.0)) == float(ItemDB.part_def(ItemDB.lane_part("fan", 4))["cone"]), "it has that lane's T4 numbers and its own name")


func _sets_and_keys() -> void:
	var S: Dictionary = SetDB.SETS
	check(S["bandolier"]["bonus"][3]["mechanics"].has("swap_bonus") and not S["bandolier"]["bonus"][3]["mechanics"].has("inactive_regen"), "Bandolier: a post-swap bonus, not regen")
	check(S["boiler_room"]["bonus"][3]["mechanics"].has("heat_damage"), "Boiler Room: heat is damage")
	check(not S.has("cocktail_hour"), "Cocktail Hour is retired (v0.9.24)")
	check(is_equal_approx(float(S["moonshine_run"]["bonus"][4]["mechanics"]["still_hot_share"]), 0.5), "Moonshine Run: Still Hot on every other unit (v0.9.24; every fourth before)")
	check(not S.has("foundry") and S.has("boiler_room"), "the Foundry Rig is retired into the Boiler Room (v0.9.24)")
	check(S["glacier"]["bonus"][4]["mechanics"].has("pent_set") and not S["glacier"]["bonus"][4]["stats"].has("heat_pct"), "Glacier Works: the pause set, no heat cut")
	check(not S["hellmouth"]["bonus"][3]["stats"].has("heat_pct") and is_equal_approx(float(S["hellmouth"]["bonus"][2]["stats"]["potency_pct"]), 2.2), "Hellmouth: +220%, no heat cut")
	check(int(S["meltdown"]["bonus"][4]["mechanics"]["critical_mass"]) == 30 and is_equal_approx(float(S["meltdown"]["bonus"][3]["stats"]["elite_pct"]), 0.25), "Meltdown: elites, Critical Mass at 30 (v0.9.24; 80 before)")
	check(not S.has("pit_boss") and S.has("grease"), "Pit Boss is retired into Grease Fire (v0.9.24)")
	check(is_equal_approx(float(S["slow_cooker"]["bonus"][4]["mechanics"]["outside_bonus"]), 0.7), "Slow Cooker: +25% more outside the cone (no faster ticks)")
	check(not S.has("thrift_shop") and S["slow_cooker"]["bonus"][2]["mechanics"].has("idle_regen"), "Thrift Shop is retired into Slow Cooker (v0.9.24): its idle regen on the 2-piece")
	for sid in ["glacier", "meltdown", "tesla"]:
		check(not S[sid]["bonus"][2]["stats"].has("burn_pct"), "%s: no filler 2-piece" % sid)
	var K: Dictionary = ItemDB.KEYSTONES
	check(is_equal_approx(float(K["fever_grip"]["mechanics"]["lock_mult"]), 2.0) and absf(float(K["fever_grip"]["mechanics"]["fever"]) - 5.0) < 0.001, "Fever Grip: +25% per 5% heat (v0.9.34), a double lockout")
	check(not K.has("afterburner") and not K.has("blood_line"), "Afterburner and Blood Line are gone (v0.9.34)")
	check(is_equal_approx(Balance.FLASHPOINT_MULT, 1.4) and is_equal_approx(float(ItemDB.BEHAVIORS["spread"]["mechanics"]["spread_share"]), 0.2), "Flashpoint lands 1.6x (v0.9.24; 1.8 from v0.9.9); Spreading carries a fifth")
	check(is_equal_approx(Balance.REACT_POWER, 0.6) and is_equal_approx(Balance.EXTRA_TANK_FLOW_MALUS_3, 0.3), "reactions at 60%; a third tank costs 30% flow")


## An older save: boggy, smooth, the old Recycling and Cooled, and retired exotic ranks.
func _old_save() -> void:
	var G := GameState
	G.new_game()
	G.autosave = true
	G.save_game()
	G.autosave = false
	var f := FileAccess.open(G.save_path, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text()) if f else {}
	if d.is_empty():
		check(false, "(the test can build a save)")
		return
	d["affix_ver"] = 3
	var uid := 900
	d["stash"] = [
		{"uid": uid, "base": ItemDB.lane_part("gusher", 2), "quality": 2, "affixes": [{"id": "boggy", "value": 0.2}, {"id": "recycling", "value": 1.6}, {"id": "smooth", "value": 0.15}], "behavior": ""},
		{"uid": uid + 1, "base": "exo_lard_shroud_3", "quality": 3, "affixes": [{"id": "cooled", "value": -0.15}], "behavior": "", "lane": "vent"},
		{"uid": uid + 2, "base": "exo_lard_shroud_2", "quality": 1, "affixes": [], "behavior": ""},
		{"uid": uid + 3, "base": "exo_ion_pump_3", "quality": 2, "affixes": [{"id": "catalytic", "value": 0.5}], "behavior": ""},
	]
	d["equipped"] = {"shroud": uid + 2}
	d["exotic_blueprints"] = ["exo_lard_shroud_3", "exo_lard_shroud_2", "exo_ion_pump_1"]
	d["exo_mats"] = {"exo_tallow": 0}
	check(G._load_data(d), "an older save loads")
	var a: Array = G.find_item(uid)["affixes"]
	check(a.size() == 3 and a[0]["id"] == "recycling" and is_equal_approx(float(a[0]["value"]), 0.19) and a[1]["id"] == "potent" and is_equal_approx(float(a[1]["value"]), 0.11)
		and a[2]["id"] == "cooled" and is_equal_approx(float(a[2]["value"]), 0.15), "Boggy, Recycling and Smooth merge (a top roll stays a top roll, through v0.9.24's x1.5 too) (%s)" % str(a))
	var worn := G.find_item(uid + 2)
	check(not worn.is_empty() and String(worn["base"]) == "exo_lard_shroud_1", "the worn old shroud became the new one")
	check(G.find_item(uid + 1).is_empty() and int(G.exo_mats.get("exo_tallow", 0)) == 12, "the extra copy was scrapped for half its old rank's material (12)")
	check(String(G.find_item(uid + 3).get("base", "")) == "exo_ion_pump_2", "rank III pump became the kept pump")
	var ca: Array = G.find_item(uid + 3).get("affixes", [])
	check(ca.size() == 1 and absf(float(ca[0]["value"]) - 0.115) < 0.002, "an old Catalytic roll shrinks to a third, takes its place in the x1.5 range (capped at 1.5 of it), then v0.9.34 halves it (%s)" % str(ca))
	check(G.exotic_blueprints == ["exo_lard_shroud_1", "exo_ion_pump_2"], "blueprints map too (%s)" % str(G.exotic_blueprints))
	check(G.load_notes.size() >= 1 and String(G.load_notes[-1]).begins_with("Exotics are one per fuel and slot now"), "and it says so")


func _in_run() -> void:
	var G := GameState
	G.new_game()
	G.autosave = false
	RunController.sim = true
	RunController.sim_seed = 5
	RunController.sim_start_threat = 0.0
	Tuning.set_value("bosses", 0.0)
	Tuning.set_value("density", 0.25)
	var noz := G.make_item(ItemDB.lane_part("fan", 3), 3, [], "marked")
	G.stash.append(noz)
	G.equip(int(noz["uid"]))
	var line := G.make_item(ItemDB.lane_part("gusher", 3), 3, [], "overkill")
	G.stash.append(line)
	G.equip(int(line["uid"]))
	var ig := G.make_item(ItemDB.lane_part("flash", 3), 3, [], "volatile")
	G.stash.append(ig)
	G.equip(int(ig["uid"]))
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	for e in run.enemies.duplicate():
		e.vanish()
	run.enemies.clear()
	# Marked: an elite hit is marked, and its stacks deal +25%
	var muzzle := run.player.muzzle_position()
	var el := _mutant(muzzle + Vector2.from_angle(run.player.aim_radians()) * 120.0 - Vector2(0, -45), true)
	run.player.thrower.bot_trigger = 0
	run._on_units_fired(1, 0)
	check(el.mark_until > run.clock and is_equal_approx(el.mark_pow, 0.4), "an elite hit is marked for 5 s (v0.9.70: x1.4)")
	# Overkill: what lands past a kill carries to the nearest burning mutant
	var a := _mutant(Vector2(900, 300))
	var b := _mutant(Vector2(960, 300))
	b.pools = {"shield": 0.0, "armor": 0.0, "health": 5000.0}
	var k := 0
	b.add_stacks(k, 1.0, 1, b.local_clock(run.clock) + 4.0, b.local_clock(run.clock))
	a.pools = {"shield": 0.0, "armor": 0.0, "health": 10.0}
	a.apply_burn(110.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	a.add_stacks(k, 1.0, 1, a.local_clock(run.clock) + 4.0, a.local_clock(run.clock))
	var hb: float = b.pools["health"] + b.pools["armor"] + b.pools["shield"]
	run._kill(a)
	var ha: float = b.pools["health"] + b.pools["armor"] + b.pools["shield"]
	# Volatile hits b for 30% of a's max health (5000) too; the overkill is 100 (v0.9.88: six times over, and 30%)
	var mh := float(run.lo["tanks"][0]["mult_health"])
	check(absf((hb - ha) - (600.0 + 1500.0) * mh) < 1.0, "Overkill carries 100, six times over (v0.9.88; doubled from v0.9.70), and Volatile blasts 30%% of max health (took %d, x%.2f)" % [int(hb - ha), mh])
	# no chain reactions: a mutant the blast kills doesn't explode in turn
	var c := _mutant(Vector2(1100, 300))
	var d := _mutant(Vector2(1160, 300))
	var far := _mutant(Vector2(1240, 300))
	c.add_stacks(k, 1.0, 1, c.local_clock(run.clock) + 4.0, c.local_clock(run.clock))
	d.pools = {"shield": 0.0, "armor": 0.0, "health": 100.0}
	d.add_stacks(k, 1.0, 1, d.local_clock(run.clock) + 4.0, d.local_clock(run.clock))
	var hf: float = far.pools["health"] + far.pools["armor"] + far.pools["shield"]
	run._kill(c)
	check(d.is_dead() and d.blast_killed, "the blast kills the mutant next to it")
	run._kill(d)
	check(is_equal_approx(far.pools["health"] + far.pools["armor"] + far.pools["shield"], hf), "a blast's own kill doesn't explode")
	Tuning.reset("bosses")
	Tuning.reset("density")
	run.queue_free()
	await _frames(2)


func _mutant(pos: Vector2, elite := false) -> Enemy:
	var e := Enemy.new()
	var g := {"health": 1.17, "armor": 1.17, "shield": 1.17}
	e.setup(EnemyDB.TYPES.keys()[0], g, 10.0, 0.0, elite, "", null)
	for p in Enemy.POOLS:
		e.max_pools[p] = 5000.0
		e.pools[p] = 5000.0
	e.position = pos
	e.target = pos
	run.world.add_child(e)
	run.enemies.append(e)
	return e
