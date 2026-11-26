extends Node
## v0.6.9 checks (no display needed): the build's identity and the tongue fan that makes the
## live fire fill wide cones. How well it fills them is measured on a display by
## dev/fire_cone_probe.tscn (-- check), and tests/fire_demo.tscn (-- check nozzle=...) runs it.
##   godot --headless --path . res://tests/v069_test.tscn

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	_identity()
	_fan()
	_fuels()
	_wiring()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	# (v0.6.10 runs these checks too: whichever build this is keeps its own folder and file)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v069", "MalevolentMeatMaster_v0610", "MalevolentMeatMaster_v070", "MalevolentMeatMaster_v071", "MalevolentMeatMaster_v072", "MalevolentMeatMaster_v073", "MalevolentMeatMaster_v074", "MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


func _fan() -> void:
	check(FireSim.tongues_on, "tongues are on")
	var want := {12.0: 1, 18.0: 1, 24.0: 1, 29.0: 1, 36.0: 2, 48.0: 2, 63.0: 3, 72.0: 4, 86.0: 4, 99.0: 5, 140.0: 5}
	var ok := true
	var got := {}
	for c in want:
		var n := int(FireSim.tongue_setup(c)["n"])
		got[c] = n
		if n != want[c]:
			ok = false
	check(ok, "narrow cones (the starter bell, Lances) keep the single jet; wider ones fire 2-5 tongues %s" % str(got))
	var inside := true
	var even := true
	for c in [36.0, 63.0, 72.0, 99.0]:
		var tg := FireSim.tongue_setup(c)
		var half := deg_to_rad(c) * 0.5
		var n := int(tg["n"])
		if float(tg["span"]) + float(tg["half"]) > half + 1e-4:
			inside = false
		# the tongues sit at the middles of equal slices of the cone
		if absf(float(tg["span"]) - half * (1.0 - 1.0 / n)) > 1e-4:
			even = false
	check(inside, "every tongue fans out inside its cone")
	check(even, "and the tongues share the cone evenly")
	var fan := FireSim.tongue_setup(72.0)
	var stp := 2.0 * float(fan["span"]) / (int(fan["n"]) - 1)
	check(2.0 * float(fan["half"]) < stp, "they leave gaps between them (they part, then the fluid fills in)")


func _fuels() -> void:
	var lard := FireSim.tongue_setup(72.0, float(FuelDB.FUELS["fuel_lard"]["fire"]["cone"]))
	var therm := FireSim.tongue_setup(72.0, float(FuelDB.FUELS["fuel_thermite"]["fire"]["cone"]))
	var nap := FireSim.tongue_setup(72.0, float(FuelDB.FUELS["fuel_napalm"]["fire"]["cone"]))
	check(float(therm["half"]) < float(lard["half"]) and float(nap["half"]) > float(lard["half"]) and int(therm["n"]) == int(lard["n"]),
		"a fuel's own spread makes its tongues thinner (Thermite) or fatter (Napalm), not fewer")
	var silly := FireSim.tongue_setup(72.0, 200.0)
	check(float(silly["span"]) + float(silly["half"]) <= deg_to_rad(36.0) + 1e-4, "even a very wide fuel spread stays inside the cone")


func _wiring() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/run/fire_sim.gd")
	check(src.contains("\"tongues\": int(tg[\"n\"])") and src.contains("if tongues_on and not ring else {\"n\": 1"), "the sim feeds the tongue fan, and Backdraft Ring keeps its ring")
	var common := FileAccess.get_file_as_string("res://shaders/fire/fire_common.gdshaderinc")
	check(common.contains("uniform int tongues") and common.contains("int tongue_at(") and common.contains("if (tongues > 1)"), "the shared shader code picks a tongue for each cell")
	var adv := FileAccess.get_file_as_string("res://shaders/fire/fire_flow_advect.gdshader")
	check(adv.contains("air_only && tongues > 1") and adv.contains("steer_mix"), "past the nozzle a tongue only steers the air (the fluid keeps its swirls)")
	var dye := FileAccess.get_file_as_string("res://shaders/fire/fire_dye.gdshader")
	check(dye.contains("reach_cells") and dye.contains("reach_cool"), "heat past the range dies off fast")
	check(FireSim.REACH_CUT >= 1.0 and FireSim.REACH_COOL > 0.0, "(from the range itself, not before it)")
	check(ResourceLoader.exists("res://dev/fire_cone_probe.tscn") and FileAccess.get_file_as_string("res://tests/fire_demo.gd").contains("\"nozzle\": nozzle = kv[1]"),
		"the cone probe exists and the fire demo can fit any nozzle")
