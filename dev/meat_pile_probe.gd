extends Node
## v0.9.85: the meat pile after a long deep session, as the game's own kitchen makes it (for the report on
## whether the pile can ever sell). A truck with the v0.9.83 logs' kitchen (Kitchen 14, Smoker 16, Counter 16,
## the chef, parked at the Junk Bazaar) is given a deep run's cuts (18,010, threat 36 to 45) again and again,
## with the kitchen working in real time and the smoker cooking one load a run, until 263,000 cuts are sauced.
## Prints what was sold, what went down the hatch, what the pile is worth at the counter, and what the pile
## costs in time (a load of the smoker, a save, two hours away).
##   godot --headless --path . res://dev/meat_pile_probe.tscn
func ms(f: Callable) -> float:
	var t0 := Time.get_ticks_usec()
	f.call()
	return (Time.get_ticks_usec() - t0) / 1000.0

func _ready() -> void:
	var G := GameState
	G.save_path = "user://meat_pile_probe.json"
	G.slot_base = "user://meat_pile_probe.json"
	G.autosave = false
	G.new_game()
	G.cash = 30000000
	G.stats["best_threat"] = 47
	for k in [["kitchen", 14], ["smoker", 16], ["counter", 16], ["pantry", 14]]:
		G.upgrades[k[0]] = k[1]
	G.hire_chef() if G.has_method("hire_chef") else null
	G.parked = "junk_bazaar"
	print("MEAT chef ", not G.chef.is_empty(), " pots ", G.pot_count(), " brew ", snappedf(G.brew_time(), 0.1), " s; smoker ", G.smoker_capacity(), "; raw kept ", G.chef_raw_keep(), "; parked for ", G.target_faction())
	var mix := {"drumettes": 0.37, "shank": 0.24, "belly": 0.15, "ribs": 0.15, "brisket": 0.09}
	var per_run := 18010
	var runs := 0
	var hatch0 := int(G.chef.get("fed", 0))
	var sold0 := int(G.stats["cuts_sold"])
	var cash0: int = G.cash
	while G.sauced_count() < 263000 and runs < 400:
		runs += 1
		for th in range(36, 46):
			for c in mix:
				var v := snappedf(float(WorldDB.CUTS[c]["base"]) * Balance.MEAT_VALUE_BASE * (1.0 + Balance.MEAT_VALUE_PER_THREAT * th), 0.001)
				G.raw_meat.append({"cut": c, "qty": int(per_run * float(mix[c]) / 10.0), "value": v, "fresh": 1.0})
		# a run of eight minutes: the smoker cooks one load in it, the kitchen works in real time
		# as prepare_run does: the smoker is loaded; in the run the kitchen works but the smoker cooks one load
		if G.smoker_count() < G.smoker_capacity():
			G._fill_smoker()
		G.in_run = true
		for i in 8:
			G.time_offset += 60.0
			G.advance_time()
		G.in_run = false
		G.smoker_cook = 1.0
		G.settle_smoker()
		G.time_offset += 20.0                  # the hands, the countdown
		G.advance_time()
		if runs % 20 == 0:
			print("MEAT run %d: raw %d in %d lots, sauced %d in %d lots, smoker %d, sold %d, hatch %d, cash +%d" % [runs, G._count(G.raw_meat), G.raw_meat.size(), G.sauced_count(), G.sauced_meat.size(),
				G.smoker_count(), int(G.stats["cuts_sold"]) - sold0, int(G.chef.get("fed", 0)) - hatch0, G.cash - cash0])
	print("MEAT after %d runs (%.1f h): raw %d in %d lots, sauced %d in %d lots; sold %d cuts; hatch %d cuts; cash +%d" % [runs, runs * 8.0 / 60.0, G._count(G.raw_meat), G.raw_meat.size(),
		G.sauced_count(), G.sauced_meat.size(), int(G.stats["cuts_sold"]) - sold0, int(G.chef.get("fed", 0)) - hatch0, G.cash - cash0])
	var fac: String = G.target_faction()
	var t: float = G.now()
	var worth := 0.0
	var by := {}
	for l in G.sauced_meat:
		var p := Market.unit_price(l, fac, t) * int(l["qty"])
		worth += p
		by[l["cut"]] = [int(by.get(l["cut"], [0, 0.0])[0]) + int(l["qty"]), float(by.get(l["cut"], [0, 0.0])[1]) + p]
	print("MEAT the pile is worth %d Sprinkles at the counter now (%.0f a cut)" % [int(worth), worth / maxf(1.0, G.sauced_count())])
	for c in by:
		print("MEAT    %s: %d cuts, %.0f a cut" % [c, by[c][0], by[c][1] / by[c][0]])
	var sv := 0.0
	for l in G.smoker:
		sv += Market.unit_price(l, fac, t) * int(l["qty"])
	print("MEAT a smoker load now: %d cuts, %.0f a cut" % [G.smoker_count(), sv / maxf(1.0, G.smoker_count())])
	# what the pile costs in time
	G.time_offset += 1.0
	print("MEAT one second's tick: %.1f ms" % ms(func(): G.advance_time()))
	G.time_offset += 1.0
	print("MEAT one second's tick: %.1f ms" % ms(func(): G.advance_time()))
	print("MEAT load the smoker (settle and fill): %.1f ms" % ms(func(): G._fill_smoker()))
	G.autosave = true
	print("MEAT save the game: %.1f ms" % ms(func(): G.save_game()))
	var f := FileAccess.open(ProjectSettings.globalize_path("user://meat_pile_probe.json"), FileAccess.READ)
	print("MEAT the save file: %.1f MB" % (f.get_length() / 1048576.0))
	f.close()
	print("MEAT load the game: %.1f ms" % ms(func(): G.load_game()))
	G.autosave = false
	print("MEAT lots: raw %d, sauced %d" % [G.raw_meat.size(), G.sauced_meat.size()])
	G.time_offset += 2.0 * 3600.0
	print("MEAT back after two hours away: the catch-up takes %.0f ms (sauced now %d in %d lots)" % [ms(func(): G.advance_time()), G.sauced_count(), G.sauced_meat.size()])
	var keys := {}
	for l in G.sauced_meat:
		keys["%s|%.3f|%s|%.3f|%s" % [l["cut"], float(l["value"]), str(l.get("recipe", "")), float(l.get("value_mult", 1.0)), str(l.get("taste", []))]] = true
	print("MEAT sauced lots that differ in anything but their size and freshness: %d" % keys.size())
	for p in ["user://meat_pile_probe.json", "user://meat_pile_probe.json.bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	get_tree().quit()
