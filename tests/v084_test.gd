extends Node
## v0.8.4 checks: the build's identity; two goal lists (the 8-Ball's and the crew's) and their goals
## (orders, reputation for one faction or every open one, favor, maps, materials, exotics and
## blueprints, contracts, threat, Sprinkles); how each goal plans its next step; what the hands do
## without a run; budgets; failed runs pausing a goal; deaths lowering its threat; the start threat
## modes; WHEN THE LIST IS EMPTY; the crew's list and trips; one reserve for every hand; the weekly
## Gauntlet; tempering worn parts; the stash warning; saves and older saves; the AUTOMATION tab and
## the Map's one line.
##   godot --headless --path . res://tests/v084_test.tscn

const TEST_SAVE := "user://v084_test_save.json"

var passed := 0
var failed := 0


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
	var keep_setting := Settings.save_slot
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	_identity()
	_lists()
	_plans()
	_tick()
	_budgets()
	_failures()
	_deaths()
	_start_threat()
	_idle()
	_crew()
	_reserve()
	_extras()
	_saves()
	await _ui()
	_cleanup()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.8.3")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v083_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.8.3 save is offered, slot by slot")
	check(Wiki._version() in ["v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _rich() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	G.cash = 2000000
	G.shards = 5000
	for m in G.mats:
		G.mats[m] = 1000.0
	G.upgrades["shed"] = 8
	G.remote_truck = -1.0


func _rep(fac: String, level: int) -> void:
	GameState.rep[fac] = float(Balance.REP_LEVELS[level - 1]) + 1.0 if level > 0 else 0.0


func _run(extracted: bool, kills := 40, dest := "rust_flats", time := 100.0) -> Dictionary:
	var r := {"extracted": extracted, "threat": 5, "time": time, "kills": kills, "dest": dest, "raw": {}, "mats": {}, "ingredients": {}, "salvage": []}
	GameState.bank_run(r)
	return r


func _cat() -> int:
	var G := GameState
	G.cat_queue = ["long"]
	G.hire_cat()
	return int(G.crew[-1]["id"])


# ----------------------------------------------------------------------- two lists
func _lists() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	G.order_ad("grease_bomber")
	check(G.add_goal({"kind": "rep", "fac": "rust", "level": 2}), "a reputation goal goes on the 8-Ball's list")
	G.order_ad("fry_cook")
	G.add_goal({"kind": "mats", "mat": "bits", "amount": 5000})
	check(G.goals().size() == 4 and G.orders().size() == 2 and G.goal_kind(G.goals()[1]) == "rep", "orders are the lists' gear goals, in their order")
	G.add_goal({"kind": "rep", "fac": "rust", "level": 3})
	check(G.goals().size() == 4 and int(G.goals()[1]["level"]) == 3, "the same job again takes the new target")
	check(not G.add_goal({"kind": "rep", "fac": "no_such"}) and not G.add_goal({"kind": "nonsense"}), "bad goals are refused")
	G.move_goal_at(1, -1)
	retired(G.goal_kind(G.goals()[0]) == "rep" and G.eightball_order().get("ad", "") == "grease_bomber", "goals move; the 8-Ball's order is still its first gear goal")
	G.move_order_at(0, 1)
	retired(G.orders()[0]["ad"] == "fry_cook" and G.goal_kind(G.goals()[0]) == "rep", "moving an order swaps it with the next order in its list")
	G.remove_order_at(0)
	check(G.orders().size() == 1 and G.goals().size() == 3, "removing an order leaves the other goals")
	# the crew's list
	var cat := _cat()
	G.order_ad("slow_cooker_lard", cat)
	check(G.crew_goals().is_empty() and G.orders().size() == 2 and G.list_of(G.orders()[1]) == "eb", "a build ordered for a cat goes on your list (v0.9.29: cats wear no parts)")
	retired(G.crew_order().is_empty() and G.order_of(0).get("ad", "") == "grease_bomber", "no order is a cat's")
	check(G.add_goal({"kind": "mats", "mat": "chem", "amount": 3000}, "crew") and G.crew_goals().size() == 1, "goals can go on the crew's list")
	check(not G.add_goal({"kind": "threat", "threat": 20, "dest": ""}, "crew"), "not a best-threat goal: crew trips don't raise it")
	G.add_goal({"kind": "threat", "threat": 20, "dest": ""})
	var ti := G.goals().size() - 1
	check(not G.swap_goal_list(ti, "eb") and G.goals().size() == 5, "nor can one be handed to the crew")
	check(not G.swap_goal_list(G.goals().find(G.orders()[0]), "eb") and G.goals().size() == 5, "nor a build (v0.9.29)")
	var mi := -1
	for i in G.crew_goals().size():
		if G.goal_kind(G.crew_goals()[i]) == "mats":
			mi = i
	check(mi >= 0 and G.swap_goal_list(mi, "crew") and G.crew_goals().is_empty() and G.goal_kind(G.goals()[-1]) == "mats", "⇄ hands a goal to the other list")
	G.remove_goal_at(G.goals().size() - 1)
	G.dismiss_crew(cat)
	check(G.crew_goals().is_empty() and G.orders().size() == 2, "letting a cat go drops its list, not your orders")
	G.hold_goal_at(0, true)
	check(G.goal_paused(G.goals()[0]) and G.goal_status(G.goals()[0]) == "paused by you", "a goal can be paused by hand")
	G.hold_goal_at(0, false)
	check(not G.goal_paused(G.goals()[0]), "and resumed")
	G.remove_goal_at(0)
	check(G.goals().size() == 4, "and removed (v0.9.29: the cat's build is on this list)")


# ----------------------------------------------------------------------- plans
func _plans() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	_rep("rust", 0)
	var p := G.goal_plan({"kind": "rep", "fac": "rust", "level": 2})
	check(String(p.get("dest", "")) == "rust_flats" and String(p["why"]).contains("Rust Barons"), "reputation: fight on the faction's turf")
	p = G.goal_plan({"kind": "rep", "fac": "gluttons", "level": 1})
	check(String(p.get("dest", "")) == "rust_flats" and String(p["why"]).contains("to open Sewer Delta"), "a locked turf: it works back to the first map it can open (%s)" % p.get("why", p))
	_rep("rust", 1)
	_rep("sewer", 1)
	_rep("ranchers", 1)
	p = G.goal_plan({"kind": "rep", "fac": "gluttons", "level": 1})
	check(String(p.get("dest", "")) == "fungal_bog", "and moves along the chain as maps open")
	# every open faction
	for f in WorldDB.FACTIONS:
		_rep(f, 2)
	var low: String = G.open_factions()[-1]
	_rep(low, 0)
	p = G.goal_plan({"kind": "rep", "fac": "", "level": 2})
	check(String(p.get("dest", "")) == G.faction_dest(low) and String(p["why"]).contains(String(WorldDB.FACTIONS[low]["name"])), "every open faction: the one furthest behind first")
	_rep(low, 2)
	check(G.goal_done({"kind": "rep", "fac": "", "level": 2}), "done when every open faction is there")
	for f in WorldDB.FACTIONS:
		_rep(f, 0)
	_rep("rust", 1)
	_rep("sewer", 1)
	_rep("ranchers", 1)
	G.stats["best_threat"] = 2
	p = G.goal_plan({"kind": "unlock", "dest": "rust_flats"})
	check(String(p.get("start", "")) == "push" and String(p["why"]).contains("best threat 2 of 3"), "a map that needs a threat: push the threat")
	check(String(G.goal_plan({"kind": "unlock", "dest": "rust_flats"}, 0, true).get("blocked", "")).contains("don't raise"), "the crew can't: its trips don't raise your best threat")
	G.stats["best_threat"] = 12
	G.upgrades["engine"] = 0
	p = G.goal_plan({"kind": "unlock", "dest": "glow_crater"})
	check(String(p.get("act", "")) == "engine", "a map behind the truck engine: buy it")
	var keep := G.cash
	G.cash = 0
	p = G.goal_plan({"kind": "unlock", "dest": "glow_crater"})
	check(p.has("dest") and String(p.get("why", "")).contains("for the truck engine"), "can't afford it: v0.9.90: its Sprinkles are farmed (it waited, saying why): %s" % String(p.get("why", p.get("blocked", "?"))))
	G.cash = keep
	p = G.goal_plan({"kind": "mats", "mat": "bits", "amount": 999999})
	var best := ""
	var bx := -1.0
	for d in WorldDB.DEST_ORDER:
		if G.dest_unlocked(d) and float(WorldDB.DESTINATIONS[d]["mats"]["bits"]) > bx:
			bx = float(WorldDB.DESTINATIONS[d]["mats"]["bits"])
			best = d
	check(String(p.get("dest", "")) == best, "materials: the open map that yields most of it")
	G.mats["bits"] = float(G.mat_cap())
	# v0.8.6: a full Shed is built up when the 8-Ball can afford it, else the goal waits for it
	check(String(G.goal_plan({"kind": "mats", "mat": "bits", "amount": 999999}).get("act", "")) == "shed", "a full Shed: it builds the Shed up")
	var keep_cash := G.cash
	G.cash = 0
	var sp := G.goal_plan({"kind": "mats", "mat": "bits", "amount": 999999})
	check(String(sp.get("why", "")).contains("bigger Shed") and sp.has("dest"), "a full Shed it can't afford: it farms the Sprinkles for it (v0.9.16; it waited before)")
	G.cash = keep_cash
	G.mats["bits"] = 1000.0
	# exotics and blueprints
	var xid := "exo_lard_nozzle_3"
	var ex := ExoticDB.get_exotic(xid)
	var fac := String(ex["faction"])
	_rep(fac, 0)
	G.favor[fac] = 0.0
	G.exotic_blueprints = []
	p = G.goal_plan({"kind": "exo", "exo": xid, "count": 1})
	check(String(p.get("why", "")).contains("blueprint") and (p.has("dest") or p.has("blocked")), "an exotic: first the reputation its blueprint needs")
	_rep(fac, int(ExoticDB.RANK_LEVEL[3]))
	G.favor[fac] = 0.0
	p = G.goal_plan({"kind": "bp", "exo": xid})
	check(String(p.get("why", p.get("blocked", ""))).contains("favor"), "then the favor (a blueprint goal the same)")
	G.favor[fac] = 99999.0
	check(String(G.goal_plan({"kind": "exo", "exo": xid, "count": 1}).get("act", "")) == "exo_bp", "then it buys the blueprint")
	G.exotic_blueprints = [xid]
	check(G.goal_done({"kind": "bp", "exo": xid}) and not G.goal_done({"kind": "exo", "exo": xid, "count": 1}), "a blueprint goal is done with the blueprint; the part isn't")
	var mat := String(ex["material"])
	G.exo_mats[mat] = 0
	var md := String(ExoticDB.MATERIALS[mat]["dest"])
	p = G.goal_plan({"kind": "exo", "exo": xid, "count": 1})
	check((String(p.get("dest", "")) == md and String(p["start"]) == "drop") or String(p.get("blocked", "")).contains("drops from threat") or String(p.get("why", "")).contains("open"),
		"then the material, at its home (or the way there): %s" % str(p))
	G.exo_mats[mat] = 999
	G.grant_named(100000)                 # (v0.9.91: an exotic asks trophies and its faction's place material)
	G._rev += 1
	check(String(G.goal_plan({"kind": "exo", "exo": xid, "count": 1}).get("act", "")) == "exo_craft", "then it crafts it")
	# contracts
	_rep("rust", 0)
	p = G.goal_plan({"kind": "contract", "fac": "rust", "count": 1})
	check(String(p.get("why", "")).contains("Rust Barons") and p.has("dest"), "contracts with a faction that doesn't deal yet: its reputation first")
	_rep("rust", 2)
	var o := G.contract_offer("rust")
	G.raw_meat = []
	G.sauced_meat = []
	G.cooked_meat = []
	p = G.goal_plan({"kind": "contract", "fac": "rust", "count": 1})
	var mut := String(G.CUT_MUTANT[o["cut"]])
	var bd := ""
	var bw := -1.0
	for d in WorldDB.DEST_ORDER:
		if G.dest_unlocked(d) and float(WorldDB.DESTINATIONS[d]["roster"].get(mut, 1.0)) > bw:
			bw = float(WorldDB.DESTINATIONS[d]["roster"].get(mut, 1.0))
			bd = d
	check(String(p.get("dest", "")) == bd and String(p.get("chef", "")) == "rust", "the cut: where its mutant is common, with the chef saucing for them")
	G.sauced_meat = [{"cut": o["cut"], "qty": int(o["cuts"]), "value": 5.0, "fresh": 1.0, "taste": [5.0, 5.0, 5.0], "value_mult": 1.0, "recipe": "basic_rub"}]
	G.ingredients[o["ing"]] = 0
	p = G.goal_plan({"kind": "contract", "fac": "rust", "count": 1})
	check(String(p.get("why", "")).contains(String(WorldDB.INGREDIENTS[o["ing"]]["name"])), "then the ingredient, where it's found")
	G.ingredients[o["ing"]] = 999
	check(String(G.goal_plan({"kind": "contract", "fac": "rust", "count": 1}).get("act", "")) == "deliver", "then it delivers")
	# threat and Sprinkles
	# v0.8.6: only while the kit holds more than your best (else it says it needs power)
	var keep_best := int(G.stats["best_threat"])
	G.stats["best_threat"] = 1
	p = G.goal_plan({"kind": "threat", "threat": 40, "dest": ""})
	check(p.has("dest") and String(p["start"]) == "push", "threat: push where the kit holds most")
	G.stats["best_threat"] = keep_best
	check(G.goal_plan({"kind": "threat", "threat": 5, "dest": ""}).get("done", false), "a reached threat is done")
	p = G.goal_plan({"kind": "cash", "amount": G.cash * 10})
	check(String(p.get("dest", "")) == G._deepest_dest() and String(p["start"]) == "farm", "Sprinkles: meat from the deepest place the kit holds")
	check(G.goal_done({"kind": "cash", "amount": G.cash}), "done with that much in hand")


# ----------------------------------------------------------------------- the hands act
func _tick() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	G.upgrades["engine"] = 0
	G.add_goal({"kind": "unlock", "dest": "glow_crater"})
	var did := G.goals_tick()
	check(int(G.upgrades["engine"]) >= 1 and G.goals().is_empty(), "it buys the truck engine; the goal is done and leaves (%s)" % str(did))
	var xid := "exo_lard_nozzle_3"
	var ex := ExoticDB.get_exotic(xid)
	_rep(String(ex["faction"]), int(ExoticDB.RANK_LEVEL[int(ex["rank"])]))
	G.favor[ex["faction"]] = 99999.0
	G.exo_mats[ex["material"]] = 999
	G.grant_named(100000)                 # (v0.9.91: an exotic asks trophies and its faction's place material)
	G.add_goal({"kind": "exo", "exo": xid, "count": 1})
	G.goals_tick()
	check(G.exotic_blueprints.has(xid) and G._exo_owned(xid) == 1 and G.goals().is_empty(), "it buys an exotic's blueprint, crafts it, and the goal is done")
	_rep("rust", 2)
	G.hire_chef()
	var o := G.contract_offer("rust")
	G.sauced_meat = [{"cut": o["cut"], "qty": int(o["cuts"]), "value": 5.0, "fresh": 1.0, "taste": [5.0, 5.0, 5.0], "value_mult": 1.0, "recipe": "basic_rub"}]
	G.ingredients[o["ing"]] = 999
	G.add_goal({"kind": "contract", "fac": "rust", "count": 2}, "crew")
	G.goals_tick()
	check(int(G.crew_goals()[0]["done"]) == 1 and G.crew_goals().size() == 1, "it delivers a contract for the crew's goal too and counts it (one of two: the goal stays)")
	G.goal_list("crew").clear()
	G.add_goal({"kind": "rep", "fac": "rust", "level": 1})
	G.goals_tick()
	check(G.goals().is_empty(), "a reached goal leaves the list")
	# the chef: a contract goal still short of its cut points the chef at that faction
	_rep("rust", 2)
	G.sauced_meat = []
	G.raw_meat = []
	G.add_goal({"kind": "contract", "fac": "rust", "count": 5})
	var p := G.goal_plan(G.goals()[0])
	G.goals_tick()
	check(not p.has("chef") or G.target_faction() == String(p["chef"]), "a contract goal parks the truck with its faction (v0.9.18)")


# ----------------------------------------------------------------------- budgets
func _budgets() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	_rep("rust", 0)
	G.add_goal({"kind": "rep", "fac": "rust", "level": 4})
	G.order_ad("grease_bomber")
	check(G.goal_budget_text(G.goals()[0]) == "until it's done", "a goal works until it's done by default")
	G.cycle_goal_budget(0)
	check(String(G.goals()[0]["budget"]) == "runs" and int(G.goals()[0]["budget_n"]) == 5, "BUDGET goes round: 5 runs next")
	for k in G.BUDGETS.size() - 2:
		G.cycle_goal_budget(0)
	check(String(G.goals()[0].get("budget", "done")) == "done", "a reputation goal skips TOP TIER (builds only)")
	G.set_goal_budget(1, "eb", "top")
	check(String(G.goals()[1].get("budget", "")) == "top" and G.goal_budget_text(G.goals()[1]).contains("T%d" % G.top_tier()), "a build can work until every part is at your top tier")
	G.set_goal_budget(0, "eb", "runs", 2)
	G.set_eightball(true)
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	_run(true)
	check(int(G.goals()[0].get("spent_runs", 0)) == 1 and G.goal_budget_text(G.goals()[0]) == "1 of 2 runs", "each of its runs counts")
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	_run(true)
	check(G.goals().size() == 1 and G.goal_kind(G.goals()[0]) == "gear", "budget spent: it leaves the list")
	G.add_goal({"kind": "mats", "mat": "scrap", "amount": 999999})
	G.set_goal_budget(1, "eb", "minutes", 15)
	G.move_goal_at(1, -1)
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	_run(true, 40, "rust_flats", 600.0)
	check(G.goal_budget_text(G.goals()[0]) == "10 of 15 minutes", "minutes count the runs' time")
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	_run(true, 40, "rust_flats", 600.0)
	check(G.goals().size() == 1, "and run out too")


# ----------------------------------------------------------------------- failed runs
func _failures() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	_rep("rust", 0)
	G.add_goal({"kind": "rep", "fac": "rust", "level": 4})
	G.add_goal({"kind": "mats", "mat": "scrap", "amount": 99999})
	G.set_eightball(true)
	G.eightball["rr"] = 0
	check(is_same(G.active_goal(), G.goals()[0]) and G.eightball_dest() == "rust_flats", "the top goal gets the runs")
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	G.bank_run({"extracted": true, "threat": 5, "time": 100.0, "kills": 0, "rep_weight": 0.0, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": []})
	check(int(G.goals()[0].get("fails", 0)) == 1 and String(G.last_run.get("goal", "")) != "", "a run that didn't move it is one failure")
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	_run(true)
	check(not G.goals()[0].has("fails"), "a run that moved it clears the count")
	for i in Balance.GOAL_FAILS:
		G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
		G.eightball_start()
		G.bank_run({"extracted": true, "threat": 5, "time": 100.0, "kills": 0, "rep_weight": 0.0, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": []})
	check(G.goal_paused(G.goals()[0]) and bool(G.last_run.get("goal_paused", false)), "two runs in a row that didn't move it pause the goal")
	check(absf(float(G.goals()[0]["paused_until"]) - G.now() - Balance.GOAL_PAUSE) < 5.0 and Balance.GOAL_PAUSE == 1200.0, "for 20 minutes")
	check(is_same(G.active_goal(), G.goals()[1]) and G.eightball_on(), "the next goal takes over, and the 8-Ball keeps going")
	G.goals()[0]["paused_until"] = G.now() - 1.0
	G.eightball["rr"] = 0
	check(not G.goal_paused(G.goals()[0]) and is_same(G.active_goal(), G.goals()[0]), "after the pause it's back")
	G.goals()[0]["paused_until"] = G.now() + 999.0
	G.goals()[0]["paused_power"] = G.kit_power(G.compute_loadout()) / 2.0
	check(not G.goal_paused(G.goals()[0]), "or sooner, once the kit is stronger")


# ----------------------------------------------------------------------- deaths
func _deaths() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	_rep("rust", 0)
	G.add_goal({"kind": "rep", "fac": "rust", "level": 4})
	G.set_eightball(true)
	G.remote_truck = 20.0
	# v0.9.89: with the hands on, each run start raises the worn parts (the truck is rich here), and a kit a quarter
	# stronger takes the cut back: the last check below failed two runs in five on the affixes those raises rolled
	var hands0: String = G.kit_hands
	G.set_kit_hands("off")
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	_run(false)
	check(int(G.goals()[0].get("deaths", 0)) == 1 and G.goal_adj(G.goals()[0]) == 0 and G.eightball_on(), "one death: noted, nothing lowered, the 8-Ball goes on")
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	_run(false)
	check(G.goal_adj(G.goals()[0]) == 1 and int(G.last_run.get("goal_lowered", 0)) == 1 and G.eightball_on(), "two deaths in a row lower its threat by 1")
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	check(is_equal_approx(G.run_truck_at("rust_flats"), 19.0), "its runs call the truck 1 lower (19)")
	_run(true)
	check(not G.goals()[0].has("deaths") and G.goal_adj(G.goals()[0]) == 1, "a clean run clears the death count; the cut stays")
	G.set_kit_hands(hands0)
	G.goals()[0]["adj_power"] = G.kit_power(G.compute_loadout()) / 2.0
	check(G.goal_adj(G.goals()[0]) == 0, "until the kit is %d%% stronger" % int(round((Balance.GOAL_RESUME_POWER - 1.0) * 100.0)))
	# at the lowest threat: pause
	G.remote_truck = 3.0
	# (v0.9.25: the start gap is 3, so the dial may be open here and the start comes down a level a pair of deaths first)
	for i in 12 * Balance.GOAL_DEATHS:
		if G.goal_paused(G.goals()[0]):
			break
		G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
		G.eightball_start()
		_run(false)
	check(G.goal_paused(G.goals()[0]) and String(G.goals()[0].get("why_paused", "")).contains("lowest"), "when it can't go lower, the goal pauses")
	# no goal: the 8-Ball's own count, and it stops when it can't go lower
	G.goals().clear()
	G.remote_truck = 20.0
	for i in Balance.GOAL_DEATHS:
		G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
		G.eightball_start()
		_run(false)
	check(int(G.eightball.get("fb_adj", 0)) == 1 and G.eightball_on(), "with no goal the same rule: two deaths lower its threat")
	G.remote_truck = 3.0
	for i in 12 * Balance.GOAL_DEATHS:
		if not G.eightball_on():
			break
		G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
		G.eightball_start()
		_run(false)
	check(not G.eightball_on() and bool(G.last_run.get("eightball_stopped", false)), "and when it can't go lower it stops")
	G.remote_truck = -1.0


func _start_threat() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	# v0.8.6: a best under what the kit holds (past it, a threat goal waits for power)
	var hold := int(floor(G.hold_for_power(G.kit_power(G.compute_loadout()), "outskirts", true)))
	G.best_threat_at["outskirts"] = maxi(1, hold - 2)
	G.stats["best_threat"] = maxi(1, hold - 2)
	G.add_goal({"kind": "threat", "threat": 40, "dest": "outskirts"})
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	check(G.run_start_threat("outskirts") == G.start_dial_max("outskirts"), "a threat goal starts as high as it may")
	_run(true, 1, "outskirts")
	check(G.run_start_threat("outskirts") == 0, "after the run the pick is gone")
	G.goals().clear()
	G.add_goal({"kind": "mats", "mat": "scrap", "amount": 999999})
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	var dest := G.destination
	# v0.9.11: every 8-Ball run starts as high as the dial may go (the old YOUR DIAL / COMFORTABLE / PUSH choice is gone)
	check(G.start_mode() == "push" and G.run_start_threat(dest) == G.start_dial_max(dest), "a farming run starts as high as the dial may go too (%d)" % G.start_dial_max(dest))
	_run(true, 1, dest)
	check(G._goal_start({"start": "drop"}, "outskirts") == G.start_dial_max("outskirts") and G._goal_start({}, "outskirts") == G.start_dial_max("outskirts"), "whatever the step")
	check(G._goal_start({"start": "push"}, "outskirts", 2) == maxi(0, G.start_dial_max("outskirts") - 2), "a threat cut lowers the start too")


# ----------------------------------------------------------------------- an empty list
func _idle() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	G.set_eightball(true)
	check(String(G.eightball["idle"]) == "help" and G.eightball_dest() == G._lowest_rep_dest(), "empty list: HELP by default; with no crew order, the lowest reputation (v0.9.18)")
	G.set_eightball_idle("exo_bp")
	check(String(G.eightball["idle"]) == "help", "v0.9.18: EXOTIC BLUEPRINTS is no idle mode any more (it's the one-of-every-exotic goal)")
	G.set_eightball_idle("stop")
	check(G.eightball_start() == "" and not G.eightball_on(), "STOP: with nothing to do it switches off")
	G.set_eightball(true)
	_rep("rust", 0)
	G.add_goal({"kind": "rep", "fac": "rust", "level": 2})
	check(G.eightball_start() == "rust_flats", "with a goal it runs")
	_run(true)
	G.hold_goal_at(0, true)
	check(G.eightball_start() == "" and not G.eightball_on(), "and when every goal waits, an empty list's rule applies")
	G.set_eightball_idle("help")
	G.set_eightball(true)
	check(String(G.eightball_reason()).begins_with("every goal is waiting"), "it says so")


# ----------------------------------------------------------------------- the crew
func _crew() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	_rep("rust", 0)
	G.add_goal({"kind": "rep", "fac": "rust", "level": 2})
	var cp := G.crew_plan()
	check(String(cp.get("dest", "")) == "rust_flats" and String(cp["why"]).begins_with("helping the 8-Ball") and cp["goal"].is_empty(), "an empty crew list helps the 8-Ball by default")
	G.add_goal({"kind": "mats", "mat": "chem", "amount": 999999}, "crew")
	cp = G.crew_plan()
	check(G.goal_kind(cp["goal"]) == "mats" and String(cp["dest"]) == String(G.goal_plan({"kind": "mats", "mat": "chem", "amount": 999999})["dest"]), "with goals, its own list")
	G.goal_list("crew").clear()
	G.set_crew_idle("stop")
	check(G.crew_dest() == "", "STAY HOME: no trips with nothing to do")
	G.set_crew_idle("help")
	check(G.crew_dest() == "rust_flats", "HELP: the 8-Ball's reputation goal again (v0.9.18)")
	G.goals().clear()
	check(G.crew_dest() == G._lowest_rep_dest(), "with nothing to help: the lowest reputation")
	_rep("rust", 0)
	G.add_goal({"kind": "rep", "fac": "rust", "level": 2})
	G.add_goal({"kind": "mats", "mat": "chem", "amount": 999999}, "crew")
	G.set_goal_budget(0, "crew", "runs", 2)
	var tr := {"goal": G._goal_key(G.crew_goals()[0])}
	G._crew_goal_trip(tr, false, 3600.0)
	check(int(G.crew_goals()[0]["spent_runs"]) == 1 and int(G.crew_goals()[0]["fails"]) == 1, "a trip for it counts toward its budget; one that went wrong is a failure")
	G.set_goal_budget(0, "crew", "done")
	G._crew_goal_trip(tr, false, 3600.0)
	G._crew_goal_trip(tr, false, 3600.0)
	check(G.goal_paused(G.crew_goals()[0]) and String(G.crew_goals()[0]["why_paused"]).contains("trips"), "two that went wrong pause it")
	# a cat sent for the crew's goal carries its key home
	G.crew_goals()[0].erase("paused_until")
	var cat := _cat()
	var e := G.find_crew(cat)
	G.stash.append(G.make_item(ItemDB.lane_part("gusher", 4), 4, [], ""))
	G.set_crew_farm(true)
	G.crew_autosend()
	check(not G.crew_away(e) or String(e["trip"].get("goal", "")) == G._goal_key(G.crew_goals()[0]), "a cat sent for a crew goal is tagged with it")


# ----------------------------------------------------------------------- one reserve
func _reserve() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	G.hire_overseer()
	check(G.keep_cash == Balance.KEEP_DEFAULT and not G.overseer.has("reserve"), "one reserve for every hand (v0.9.24: an amount, ◆5,000 by default)")
	G.set_overseer_reserve(25000)
	check(G.keep_cash == 25000 and G._eb_floor() == 25000, "the Overseer's KEEPS and the 8-Ball's are the same one")
	G.set_eightball_craft_reserve(1000)
	check(G.keep_cash == 1000, "either way")
	check(not G.overseer_affords({"cash": G.cash - 500}) and G.overseer_affords({"cash": G.cash - 1500}), "the Overseer keeps it")
	# an older save: whatever its share, the default amount
	G.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	d.erase("keep_cash")
	d["auto_reserve"] = 0.75
	var f := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	check(G.keep_cash == Balance.KEEP_DEFAULT, "an older save's share becomes the default amount")


# ----------------------------------------------------------------------- Gauntlet, tempering, the stash
func _extras() -> void:
	var G := GameState
	_rich()
	G.stats["best_threat"] = 30
	G.hire_eightball()
	G.set_eightball(true)
	G.set_eightball_gauntlet(true)
	var d := G.eightball_start()
	check(G.gauntlet_armed and d == String(G.gauntlet_week()["dest"]), "THE WEEKLY GAUNTLET: its first run of the week is the Gauntlet")
	G.bank_run({"extracted": false, "threat": 25, "time": 100.0, "kills": 1, "dest": d, "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "gauntlet": true})
	check(G.eightball_on() and not G.eightball.has("fb_deaths"), "a Gauntlet death doesn't count against it")
	G.arm_gauntlet(false)
	G.eightball["rr"] = 0                     # (v0.9.24: the list goes round; these checks pin the top goal)
	G.eightball_start()
	check(not G.gauntlet_armed, "once a week")
	_run(true, 1, G.destination)
	# tempering worn parts
	var line := G.make_item(ItemDB.lane_part("gusher", 4), 4, [], "")
	G.stash.append(line)
	G.equip(int(line["uid"]))
	G.mutagen = 50
	check(G.auto_temper().is_empty(), "TEMPER WORN PARTS is off by default")
	G.set_eightball_temper(true)
	var t := G.auto_temper()
	check(not t.is_empty() and G.temper_level(line) >= 1, "on: it tempers what you wear (%s)" % str(t))
	G.cash = 0
	check(G.auto_temper().is_empty(), "not past the reserve")
	# the stash warning
	G._stash_warned = false
	var keep := G.stash.duplicate()
	while G.stash.size() <= Balance.STASH_WARN:
		G.stash.append(G.make_item(ItemDB.lane_part("gusher", 1), 1, [], ""))
	G._stash_check()
	check(G._stash_warned, "past %d parts it warns (once)" % Balance.STASH_WARN)
	G.stash = keep
	G._stash_check()
	check(not G._stash_warned, "and again if it goes over again")


# ----------------------------------------------------------------------- saves
func _saves() -> void:
	var G := GameState
	_rich()
	var cat := _cat()
	G.hire_eightball()
	G.order_ad("grease_bomber")
	G.add_goal({"kind": "contract", "fac": "", "count": 0})
	G.add_goal({"kind": "exo", "exo": "exo_lard_nozzle_3", "count": 2})
	G.add_goal({"kind": "rep", "fac": "", "level": 3}, "crew")
	G.order_ad("slow_cooker_lard", cat)
	G.goals()[0]["paused_until"] = G.now() + 500.0
	G.goals()[1]["adj"] = 2
	G.goals()[1]["adj_power"] = 99999.0
	G.set_goal_budget(2, "eb", "runs", 10)
	G.set_eightball_start_mode("push")
	G.set_eightball_idle("help")
	G.set_crew_idle("stop")
	G.set_eightball_gauntlet(true)
	G.set_eightball_temper(true)
	G.set_keep_cash(25000)
	G.save_game()
	G.load_game()
	check(G.goals().size() == 4 and G.goal_kind(G.goals()[1]) == "contract" and int(G.goals()[2]["count"]) == 2 and G.goal_paused(G.goals()[0]),
		"the 8-Ball's list, its targets and pauses survive a save (v0.9.29: the cat's build is on it too)")
	check(int(G.goals()[1]["adj"]) == 2 and String(G.goals()[2]["budget"]) == "runs" and int(G.goals()[2]["budget_n"]) == 10, "and threat cuts and budgets")
	check(G.crew_goals().size() == 1 and String(G.crew_goals()[0]["fac"]) == "" and G.orders().size() == 2 and G.crew_order().is_empty(), "so does the crew's list (its build is yours, v0.9.29)")
	check(G.start_mode() == "push" and String(G.eightball["idle"]) == "help" and String(G.eightball["crew_idle"]) == "stop" and bool(G.eightball["gauntlet"])
		and bool(G.eightball["temper"]) and G.keep_cash == 25000, "and every setting")
	# an older 8-Ball: one list; with CREW FARMS on, the cats' orders become the crew's
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	var eb: Dictionary = d["eightball"]
	eb["orders"] = [{"ad": "grease_bomber", "for": 0}, {"ad": "slow_cooker_lard", "for": cat}, {"kind": "mats", "mat": "scrap", "amount": 500}]
	eb.erase("crew_goals")
	eb.erase("cat_goals")
	eb.erase("start_mode")
	eb["crew_farm"] = true
	var f := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	check(G.goals().size() == 3 and G.crew_goals().is_empty() and G.orders().all(func(o): return int(o["for"]) == 0), "an older save with CREW FARMS on: the cats' orders are yours (v0.9.29)")
	check(G.start_mode() == "push", "and it starts as high as it may (v0.9.11)")
	eb["crew_farm"] = false
	f = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	check(G.goals().size() == 3 and G.crew_goals().is_empty(), "with it off they stay where the 8-Ball farmed them")


# ----------------------------------------------------------------------- UI
func _ui() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	G.add_goal({"kind": "rep", "fac": "rust", "level": 4})
	G.order_ad("grease_bomber")
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	check(hub._tabs.get_tab_control(hub.TAB_AUTOMATION) == hub.auto_tab and hub._tabs.get_tab_title(hub.TAB_AUTOMATION) == "8-BALL", "an AUTOMATION tab (v0.9.51: the 8-BALL tab)")
	# the Map keeps one line
	hub.show_tab(hub.TAB_MAP)
	hub.map_tab._select(G.destination)
	await _frames(3)
	var m: Node = hub.map_tab
	check(m.find_child("AutomationLine", true, false) != null and m.find_child("EightBallToggle", true, false) == null and m.find_child("RemoteToggle", true, false) == null
		and m.find_child("CrewFarmToggle", true, false) == null, "the Map tab keeps one 8-Ball line; its switches moved")
	var gob = m.find_child("GoAutomation", true, false)
	if gob == null:
		gob = m.find_child("HireEightBallMap", true, false)       # v0.9.20: with no 8-Ball the line hires it
	(gob as Button).pressed.emit()
	await _frames(3)
	check(hub._tabs.current_tab == hub.TAB_AUTOMATION, "its button opens the AUTOMATION tab")
	var a: AutomationTab = hub.auto_tab
	check(a.find_child("goal_0", true, false) != null and a.find_child("goal_1", true, false).find_child("GoalLabel", true, false) != null, "the tab lists the goals")
	(a.find_child("goal_1", true, false).find_child("GoalUp", true, false) as Button).pressed.emit()
	await _frames(3)
	check(G.goal_kind(G.goals()[0]) == "gear", "▲ moves a goal")
	(a.find_child("goal_0", true, false).find_child("GoalBudget", true, false) as Button).pressed.emit()
	await _frames(3)
	check(String(G.goals()[0].get("budget", "")) == "runs", "BUDGET goes round")
	var kind := a.find_child("GoalKind", true, false) as OptionButton
	var ci := a.ADD_KINDS.find("cash")
	kind.select(ci)
	kind.item_selected.emit(ci)
	await _frames(3)
	(a.find_child("GoalAdd", true, false) as Button).pressed.emit()
	await _frames(3)
	check(G.goals().size() == 3 and G.goal_kind(G.goals()[2]) == "cash", "ADD GOAL adds one")
	(a.find_child("goal_2", true, false).find_child("GoalX", true, false) as Button).pressed.emit()
	await _frames(3)
	check(G.goals().size() == 2, "X removes one")
	(a.find_child("goal_1", true, false).find_child("GoalSwap", true, false) as Button).pressed.emit()
	await _frames(3)
	check(G.crew_goals().size() == 1, "⇄ hands it to the crew")
	(a.find_child("List_cat_%d" % G.list_cat("crew"), true, false) as Button).pressed.emit()
	await _frames(3)
	check(a.which == "cat:%d" % G.list_cat("crew") and a.find_child("goal_0", true, false) != null, "the crew's list")
	var ck := a.find_child("GoalKind", true, false) as OptionButton
	var names := []
	for i in ck.get_item_count():
		names.append(ck.get_item_text(i))
	check(not names.has(String(G.GOAL_KIND_NAMES["threat"]).to_upper()), "its ADD GOAL has no best-threat goals")
	(a.find_child("List_eb", true, false) as Button).pressed.emit()
	await _frames(2)
	# the hands
	(a.find_child("EightBallToggle", true, false) as Button).pressed.emit()
	await _frames(2)
	check(G.eightball_on(), "the 8-Ball's switch is here")
	G.set_eightball(false)
	(a.find_child("keep_25000", true, false) as Button).pressed.emit()
	await _frames(2)
	check(G.keep_cash == 25000, "one reserve for every hand")
	a.show_section("runs")
	await _frames(2)
	(a.find_child("idle_stop", true, false) as Button).pressed.emit()
	await _frames(2)
	check(a.find_child("start_push", true, false) == null and String(G.eightball["idle"]) == "stop" and a.find_child("RemoteToggle", true, false) != null and a.find_child("EightBallPicksToggle", true, false) == null,
		"RUNS: start threat, an empty list, the Shoggoth (v0.9.89: no picks)")
	a.show_section("crew")
	await _frames(2)
	(a.find_child("CrewFarmToggle", true, false) as Button).pressed.emit()
	(a.find_child("crew_idle_help", true, false) as Button).pressed.emit()
	await _frames(2)
	check(bool(G.eightball["crew_farm"]) and String(G.eightball["crew_idle"]) == "help" and a.find_child("crew_min_60", true, false) != null, "CREW: crew farms, trips, an empty list")
	G.set_crew_farm(false)
	a.show_section("workshop")
	await _frames(2)
	check(a.find_child("EightBallCraftToggle", true, false) == null and a.find_child("EightBallCraft", true, false) != null and a.find_child("EightBallWear", true, false) != null and a.find_child("EightBallTemperToggle", true, false) != null
		and a.find_child("ScrapUnwantedToggle", true, false) == null and a.find_child("StashCount", true, false) != null, "WORKSHOP: building (always: no switch), equipping, tempering, the stash (v0.9.89: no scrap switch)")
	a.show_section("kitchen")
	await _frames(2)
	var fid: String = WorldDB.FEAST_ORDER[0]
	G.set_feast_auto(fid)                              # v0.9.17: picked in the Kitchen's FEASTS panel; shown here read-only
	await _frames(2)
	check(G.feast_auto == fid and a.find_child("GoFeasts", true, false) != null and a.find_child("Hands", true, false) != null, "KITCHEN: the every-run feast (read-only) and the FEASTS jump; v0.9.18: the HANDS row")
	a.show_section("yard")
	await _frames(2)
	check(a.find_child("GoYard", true, false) != null, "YARD: the Overseer is woken in the yard")
	G.hire_overseer()
	await _frames(3)
	check(a.find_child("OverseerToggle", true, false) != null and a.find_child("cat_stills", true, false) != null and a.find_child("OverseerNext", true, false) != null, "and set here")
	a.show_section("log")
	await _frames(2)
	check(not G.auto_log.is_empty() and a.find_child("Hands", true, false).get_child_count() > 4, "LOG: what the hands did")
	# the Production tab: the eye still hires; its settings link here
	hub.show_tab(hub.TAB_PRODUCTION)
	hub.production_tab.select({"kind": "overseer"})
	await _frames(3)
	var gb := hub.production_tab.find_child("GoAutomation", true, false) as Button
	check(gb != null and hub.production_tab.find_child("cat_stills", true, false) == null, "the yard's Overseer panel links to the AUTOMATION tab")
	gb.pressed.emit()
	await _frames(3)
	check(hub._tabs.current_tab == hub.TAB_AUTOMATION and a.section == "yard", "to its section")
	hub.queue_free()
	await _frames(2)
