extends Node
## v0.6.6 checks (no display needed): the build's identity and the smoker that keeps smoking
## between runs (and while the game is closed) at half the in-run speed.
##   godot --headless --path . res://tests/v066_test.tscn

const TEST_SAVE := "user://v066_test_save.json"

var passed := 0
var failed := 0
var _toasts := []


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	var G := GameState
	G.save_path = TEST_SAVE
	G.notify.connect(func(text, _c): _toasts.append(String(text)))
	var keep_sell := Balance.TUNE_SELL
	Balance.TUNE_SELL = 1.0 / 25.0           # (v0.9.10: the counter at its old pace, which these checks were written for)
	_identity()
	_rate()
	_hub_smoking()
	_batches()
	_rounding()
	_top_up()
	_unload_pauses()
	_runs()
	_death()
	_offline()
	_save_fields()
	_switch_off()
	await _panels()
	_cleanup()
	Balance.TUNE_SELL = keep_sell
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()):
			DirAccess.remove_absolute(dir.path_join(f))


func _lot(cut: String, n: int, value := 7.0) -> Dictionary:
	return {"cut": cut, "qty": n, "value": value, "fresh": 1.0, "taste": [1.0, 0.0, 1.0], "value_mult": 1.0, "recipe": "basic_rub"}


func _fresh(sauced: Array) -> void:
	var G := GameState
	G.new_game()
	G.sauced_meat = sauced
	_toasts.clear()


func _skip(sec: float) -> void:
	GameState.time_offset += sec
	GameState.advance_time()


## cuts the smoker has finished: on the counter or already sold off it
func _made() -> int:
	return GameState.cooked_count() + int(GameState.stats["cuts_sold"])


func _over() -> int:
	var n := 0
	for l in GameState.cooked_meat:
		if l.get("over", false):
			n += int(l["qty"])
	return n


func _identity() -> void:
	# (v0.6.7 runs these checks too: whichever build this is keeps its own folder and file)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v066", "MalevolentMeatMaster_v067", "MalevolentMeatMaster_v068", "MalevolentMeatMaster_v069", "MalevolentMeatMaster_v0610", "MalevolentMeatMaster_v070", "MalevolentMeatMaster_v071", "MalevolentMeatMaster_v072", "MalevolentMeatMaster_v073", "MalevolentMeatMaster_v074", "MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.6.5", "v0.6.6", "v0.6.7", "v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


func _rate() -> void:
	var G := GameState
	check(is_equal_approx(Balance.SMOKER_IDLE_RATE, 0.5) and is_equal_approx(Balance.COOK_TIME, 90.0), "the smoker smokes at half speed between runs (a run still takes 90 s of survival)")
	check(is_equal_approx(G.smoker_idle_time(), 180.0), "so a full batch takes 180 s between runs (%.0f s)" % G.smoker_idle_time())


func _hub_smoking() -> void:
	var G := GameState
	_fresh([_lot("ribs", 40)])
	check(G.smoker_capacity() == 40 and G.smoker.is_empty(), "(a new save: a 40-cut smoker, empty)")
	_skip(1.0)
	check(G.smoker_count() == 40 and G.sauced_count() == 0 and G.smoker_smoking(), "between runs the smoker loads itself from the sauced meat and starts smoking")
	_skip(89.0)
	check(absf(G.smoker_cook - 0.5) < 0.01, "after 90 s the batch is half smoked (%.3f)" % G.smoker_cook)
	check(_made() == 0 and G.smoker_count() == 40, "and nothing comes out mid-batch")
	check(absf(G.smoker_time_left() - 90.0) < 2.0, "with about 90 s left (%.1f)" % G.smoker_time_left())
	_skip(90.5)
	check(_made() == 40 and G.smoker.is_empty() and G.smoker_cook == 0.0, "after 180 s the whole batch is on the counter (%d cuts)" % _made())
	var ok := false
	for t in _toasts:
		if t.contains("Smoker: 40 cuts smoked"):
			ok = true
	check(ok, "and a toast says so (%s)" % str(_toasts))
	check(G.cooked_meat.is_empty() and int(G.stats["cuts_sold"]) == 40, "hub-smoked cuts sell the moment they are smoked (v0.9.26; %d sold)" % int(G.stats["cuts_sold"]))


func _batches() -> void:
	var G := GameState
	_fresh([_lot("ribs", 100)])
	_skip(1.0)
	_skip(360.0)
	check(_made() == 80 and G.smoker_count() == 20 and G.sauced_count() == 0, "batch after batch: 40 + 40 in 6 minutes, then the last 20 load (%d made, %d in)" % [_made(), G.smoker_count()])
	_skip(185.0)
	check(_made() == 100 and G.smoker.is_empty() and G.sauced_meat.is_empty(), "a short last batch takes as long as a full one, then the smoker sits empty")
	G.new_game()
	G.upgrades["smoker"] = 2
	G.sauced_meat = [_lot("ribs", 300)]
	_skip(1.0)
	check(G.smoker_count() == 120, "a bigger smoker loads a bigger batch (%d) in the same 180 s" % G.smoker_count())


func _rounding() -> void:
	var G := GameState
	_fresh([])
	G.smoker = [_lot("ribs", 3), _lot("belly", 3), _lot("ribs", 3), _lot("belly", 3)]
	G.smoker_cook = 0.5
	var n := G.settle_smoker()
	check(n == 6 and G.cooked_count() == 6 and G.smoker_count() == 6 and G.smoker_cook == 0.0,
		"settling rounds over the whole batch, not lot by lot (12 cuts at 50%% give %d, not 4)" % n)


func _top_up() -> void:
	var G := GameState
	_fresh([_lot("ribs", 20)])
	_skip(1.0)
	_skip(89.0)
	G.sauced_meat.append(_lot("belly", 30))
	_skip(5.0)
	check(G.smoker_count() == 20, "the hub doesn't top up a batch that's already smoking")
	var cook := G.smoker_cook
	var n := G.load_smoker()
	check(n == 30 and G.smoker_count() == 40 and G.smoker_cook == 0.0 and G.cooked_count() == int(floor(20 * cook + 0.0001)),
		"loading on top of a part-smoked batch puts its smoked share on the counter first, and the new load starts raw (%d on the counter)" % G.cooked_count())


func _unload_pauses() -> void:
	var G := GameState
	_fresh([_lot("ribs", 40)])
	_skip(1.0)
	_skip(89.0)
	G.unload_smoker()
	check(G.smoker.is_empty() and G.cooked_count() == 20 and G.sauced_count() == 20 and G.smoker_hold,
		"UNLOAD puts the smoked half on the counter and the rest back with the sauced meat")
	_skip(400.0)
	check(G.smoker.is_empty() and G.sauced_count() == 20, "and pauses the smoker: it doesn't reload itself")
	G.load_smoker()
	check(not G.smoker_hold and G.smoker_count() == 20, "LOAD SMOKER starts it again")
	_skip(181.0)
	check(_made() == 40, "and it smokes the rest (%d)" % _made())


func _bank(frac: float, extracted := true) -> void:
	GameState.bank_run({"extracted": extracted, "threat": 5, "time": 300.0, "kills": 50, "dest": "outskirts",
		"raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "cook_frac": frac})


func _runs() -> void:
	var G := GameState
	_fresh([_lot("ribs", 60)])
	_skip(1.0)
	_skip(89.0)
	G.prepare_run()
	check(G.cooked_count() == 20 and G.smoker_count() == 40 and G.sauced_count() == 0 and G.smoker_cook == 0.0,
		"starting a run puts what smoked in the hub on the counter and tops the smoker up for a fresh batch")
	_skip(300.0)
	check(G.smoker_cook == 0.0 and G.smoker_count() == 40, "during a run the hub doesn't smoke (the run does, at full speed)")
	_bank(1.0)
	check(G.cooked_count() + int(G.stats["cuts_sold"]) == 60 and G.smoker.is_empty() and G.smoker_cook == 0.0, "an extraction banks the run's batch as before")
	_fresh([_lot("ribs", 40)])
	G.prepare_run()
	_bank(0.5)
	check(int(G.last_run.get("smoker_cooked", 0)) == 20 and G.cooked_count() == 0 and G.sauced_count() == 20, "a short run still cooks its share (20 of 40), sold on the way home (v0.9.26)")
	_skip(1.0)
	check(G.smoker_count() == 20 and G.sauced_count() == 0 and G.smoker_smoking(), "and back in the hub the rest goes straight back in to smoke")
	G.unload_smoker()
	G.prepare_run()
	check(G.smoker_count() == 20 and not G.smoker_hold, "a run loads a paused smoker, as a run always loaded an empty one")
	_bank(1.0)


func _death() -> void:
	var G := GameState
	_fresh([_lot("ribs", 40)])
	_skip(1.0)
	_skip(89.0)
	G.prepare_run()
	_bank(0.3, false)
	check(_over() == 0 and G.cooked_count() == 0 and G.smoker.is_empty() and G.smoker_cook == 0.0 and int(G.stats["cuts_sold"]) == 40 and int(G.last_run.get("sold", 0)) > 0,
		"die and the run's batch overcooks and sells for less at once; what smoked before the run sold at full price (v0.9.26; %d sold)" % int(G.stats["cuts_sold"]))


func _offline() -> void:
	var G := GameState
	_fresh([_lot("ribs", 200)])
	G.last_tick = G.now() - 3600.0
	G.save_game()
	check(G.load_game(), "(the test save loads)")
	G.advance_time()
	check(_made() == 200 and G.sauced_meat.is_empty() and G.smoker.is_empty(), "an hour with the game closed smokes all 200 cuts (5 batches) and the counter sells them (%d made)" % _made())
	check(G._smoked_cuts == 200, "the catch-up counts them for the welcome-back toast (%d)" % G._smoked_cuts)
	_fresh([_lot("ribs", 200)])
	G.last_tick = G.now() - 400.0
	G.save_game()
	G.load_game()
	G.advance_time()
	check(_made() == 80 and G.smoker_count() == 40 and absf(G.smoker_cook - 40.0 / 180.0) < 0.02, "400 s away: two batches done and the third 22%% smoked (%.2f)" % G.smoker_cook)


func _save_fields() -> void:
	var G := GameState
	_fresh([_lot("ribs", 40)])
	_skip(1.0)
	_skip(44.0)
	var cook := G.smoker_cook
	G.save_game()
	G.load_game()
	check(absf(G.smoker_cook - cook) < 0.001 and G.smoker_count() == 40, "a part-smoked batch saves and loads (%.2f)" % G.smoker_cook)
	G.unload_smoker()
	G.save_game()
	G.load_game()
	check(G.smoker_hold, "a paused smoker stays paused")
	# an older save has neither key
	G.load_smoker()
	G.smoker_cook = 0.4
	G.save_game()
	var f := FileAccess.open(TEST_SAVE, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	d.erase("smoker_cook")
	d.erase("smoker_hold")
	f = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	check(G.smoker_cook == 0.0 and not G.smoker_hold and G.smoker_count() > 0, "an older save loads with its batch raw and the smoker on")
	# the game closed mid-run (v0.6.2): still a death and an overcooked load
	G.prepare_run()
	G.smoker_cook = 0.0
	G.save_game()
	G.load_game()
	check(G.run_cut_off and G.smoker.is_empty() and G.smoker_cook == 0.0 and _over() > 0, "a run cut off by closing the game still overcooks the load")


func _switch_off() -> void:
	var G := GameState
	Balance.SMOKER_IDLE_RATE = 0.0
	_fresh([_lot("ribs", 40)])
	_skip(600.0)
	check(G.smoker.is_empty() and G.sauced_count() == 40 and _made() == 0, "at rate 0 the smoker sits idle between runs, as before v0.6.6 (the lab's off switch)")
	G.prepare_run()
	check(G.smoker_count() == 40, "and a run still loads it")
	_bank(1.0)
	Balance.apply_rules({"SMOKER_IDLE_RATE": 0.25})
	check(is_equal_approx(G.smoker_idle_time(), 360.0), "career rules files can set the rate (x0.25: 360 s a batch)")
	Balance.SMOKER_IDLE_RATE = 0.5


func _labels(n: Node, out: Array) -> void:
	if n is Label:
		out.append((n as Label).text.to_upper())
	elif n is Button:
		out.append((n as Button).text.to_upper())
	for c in n.get_children():
		_labels(c, out)


func _text(n: Node) -> String:
	var t := []
	_labels(n, t)
	return " | ".join(PackedStringArray(t))


func _smoking_line(n: Node) -> String:
	var t := []
	_labels(n, t)
	for s in t:
		if String(s).begins_with("SMOKING:"):
			return s
	return ""


func _panels() -> void:
	var G := GameState
	_fresh([_lot("ribs", 60)])
	_skip(1.0)
	_skip(59.0)
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	for i in 3:
		await get_tree().process_frame
	var pt: ProductionTab = hub.production_tab
	hub.show_tab(hub.TAB_PRODUCTION)
	pt.kitchen.sub = "MEAT"
	pt.select({"kind": "kitchen"})
	await get_tree().process_frame
	var j := _text(pt)
	check(_smoking_line(pt).begins_with("SMOKING: 33%") and (j.contains("BATCH DONE IN 02:00") or j.contains("BATCH DONE IN 01:59")), "the kitchen's MEAT panel shows the batch smoking (%s)" % _smoking_line(pt))
	check(j.contains("HALF SPEED") and j.contains("03:00"), "and says it smokes at half speed between runs, a batch in 3:00")
	check(j.contains("FOOD TRUCK\nSMOKER 40/40 · 33%"), "the truck's label shows the smoker's progress")
	_skip(30.0)
	G.ticked.emit()
	var pct_now := int(_smoking_line(pt).trim_prefix("SMOKING: ").split("%")[0])
	# v0.9.69: 50% after the skip, plus whatever real time the machine took (it read 52% on a loaded one)
	check(pct_now >= 50 and pct_now <= 55, "the bar and line tick along (%s)" % _smoking_line(pt))
	pt.select({"kind": "garage"})
	await get_tree().process_frame
	j = _text(pt)
	check(_smoking_line(pt) != "" and j.contains("HALF SPEED") and j.contains("SAFE ON THE COUNTER"), "the food truck panel shows it too, and what a death costs")
	G.unload_smoker()
	await get_tree().process_frame
	await get_tree().process_frame
	check(_text(pt).contains("PAUSED (UNLOADED)"), "an unloaded smoker says it's paused")
	pt.kitchen.sub = "SAUCES"
	pt.select({"kind": "kitchen"})
	await get_tree().process_frame
	check(_text(pt).contains("THE SMOKER LOADS ITSELF"), "the sauces panel no longer says to load the smoker before a run")
	hub.queue_free()
	await get_tree().process_frame
