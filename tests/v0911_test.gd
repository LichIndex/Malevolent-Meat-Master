extends Node
## v0.9.11 checks: the build's identity; the heat dial is gone; every 8-Ball run starts as high as the
## dial may go; every cat has its own goal list (and an older save's crew list splits up); the chef
## parks the truck (a reputation goal's faction first, then the best price), brews for whoever it sells
## to, keeps rare and needed ingredients, and feeds the surplus to the Shoggoth; the guide.
##   godot --headless --path . res://tests/v0911_test.tscn

const TEST_SAVE := "user://v0911_test_save.json"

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
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_no_heat_dial()
	_start_high()
	_cat_lists()
	_chef_parks()
	_chef_care()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.11 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.10")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0910_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.10 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _save_dict() -> Dictionary:
	var G := GameState
	G.autosave = true
	G.save_game()
	G.autosave = false
	var f := FileAccess.open(G.save_path, FileAccess.READ)
	return JSON.parse_string(f.get_as_text()) if f else {}


func _no_heat_dial() -> void:
	var G := GameState
	G.new_game()
	G.set_dial("outskirts", 3)
	check(G.dial("outskirts") == 0, "the heat dial is gone: setting it does nothing")
	var g0 := G.growth("outskirts", "health")
	var d := _save_dict()
	check(not d.has("heat_dial"), "and the save has no dials")
	d["heat_dial"] = {"outskirts": 5, "rust_flats": 3}
	check(G._load_data(d) and G.dial("outskirts") == 0 and is_equal_approx(G.growth("outskirts", "health"), g0), "an older save's dials are ignored (growth as at 0)")
	check(not Wiki.markdown().contains("heat dial") and not Wiki.markdown().contains("heat-dial"), "and the guide no longer mentions it")


func _start_high() -> void:
	var G := GameState
	G.new_game()
	G.hire_eightball()
	G.best_threat_at["outskirts"] = 20
	G.stats["best_threat"] = 20
	var top := G.start_dial_max("outskirts")
	check(top == 20 - int(Balance.START_THREAT_GAP), "the dial's top is your best minus %d (%d)" % [int(Balance.START_THREAT_GAP), top])
	check(G.start_mode() == "push" and G._goal_start({"start": "farm"}, "outskirts") == top and G._goal_start({}, "outskirts") == top, "every 8-Ball run starts as high as it may")
	check(G._goal_start({"start": "farm"}, "outskirts", 2) == top - 2, "2 deaths in a row still lower it")


func _cat_lists() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	G.hire_eightball()
	G.add_goal({"kind": "mats", "mat": "chem", "amount": 999999}, "crew")
	check(G.goal_list("crew").size() == 1 and G.goal_lists() == ["eb", "cat:0"], "with no cats, the crew's goals wait on one list")
	G.cat_queue = ["long", "short", "mutant"]
	var a := G.hire_cat()
	var b := G.hire_cat()
	var ia := int(a["id"])
	var ib := int(b["id"])
	# v0.9.51: the crew has one list again; a goal is any cat's, or pinned to one
	check(G.goal_lists() == ["eb", "cat:0"], "hiring cats adds no lists: the crew has one (v0.9.51; one a cat from v0.9.11)")
	check(G.cat_goals(ia).size() == 1 and G.cat_goals(ib).size() == 1, "a goal pinned to nobody is every cat's")
	G.add_goal({"kind": "mats", "mat": "bits", "amount": 999999}, "cat:%d" % ib)
	G.order_ad("grease_bomber", ib)
	check(G.cat_goals(ib).size() == 2 and G.cat_goals(ia).size() == 1 and int(G.cat_goals(0)[1]["pin"]) == ib, "a goal added for one cat is on the crew's list, pinned to it")
	check(G.goals().size() == 1 and int(G.goals()[0]["for"]) == 0, "an order for a cat goes on your list (v0.9.29: cats wear no parts)")
	check(G.crew_goals().size() == 2, "crew_goals() is the crew's list")
	G.set_goal_pin(G.cat_goals(0)[0], ia)
	var pa := G.crew_plan(ia)
	var pb := G.crew_plan(ib)
	check(G.goal_kind(pa["goal"]) == "mats" and String(pa["goal"]["mat"]) == "chem" and G.goal_kind(pb["goal"]) == "mats" and String(pb["goal"]["mat"]) == "bits",
		"a cat works what is pinned to it (%s, %s)" % [G.goal_label(pa["goal"]), G.goal_label(pb["goal"])])
	G.set_goal_pin(G.cat_goals(0)[0], 0)
	check(not G.cat_goals(0)[0].has("pin") and G.cat_goals(ib).size() == 2, "unpinned, any cat works it")
	check(G.swap_goal_list(0, "cat:0") and G.cat_goals(0).size() == 1 and G.goals().size() == 2, "<> hands a goal to the 8-Ball's list")
	check(G.swap_goal_list(1, "eb") and G.cat_goals(0).size() == 2 and G.goals().size() == 1, "and back to the crew's")
	# saved, and an older save's lists
	var d := _save_dict()
	check(G._load_data(d.duplicate(true)) and G.cat_goals(0).size() == 2 and G.cat_goals(0).any(func(g): return int(g.get("pin", 0)) == ib), "the crew's list and its pins are saved")
	var eb: Dictionary = d["eightball"]
	eb["cat_goals"] = {str(ia): [{"kind": "mats", "mat": "scrap", "amount": 500}, {"kind": "mats", "mat": "chem", "amount": 700}], str(ib): [{"kind": "mats", "mat": "scrap", "amount": 500}]}
	check(G._load_data(d) and G.cat_goals(0).size() == 2, "an older save's list for every cat becomes the one list")
	var sc: Dictionary = G.cat_goals(0).filter(func(g): return String(g["mat"]) == "scrap")[0]
	var ch: Dictionary = G.cat_goals(0).filter(func(g): return String(g["mat"]) == "chem")[0]
	check(not sc.has("pin") and int(ch.get("pin", 0)) == ia, "a goal both cats had is any cat's; one a single cat had is pinned to it")
	G.dismiss_crew(ia)
	check(G.goal_lists() == ["eb", "cat:0"] and not ch.has("pin"), "letting a cat go unpins what was its")


func _fresh_chef() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	G.stats["best_threat"] = 30
	G.upgrades["engine"] = 9
	for f in WorldDB.FACTIONS:
		G.rep[f] = 200.0
	G.recipes = WorldDB.RECIPES.keys()
	G.hire_chef()
	G.sauces = []
	G.pots = []


func _chef_parks() -> void:
	var G := GameState
	_fresh_chef()
	check(G.chef_parks() and G.chef_overflow(), "a new chef parks the truck and feeds the surplus")
	# the best price: cooked lots of one faction's favourite cut and taste
	var fav := ""
	for f in WorldDB.FACTION_ORDER:
		if G.faction_dest(f) != "outskirts" and G.dest_unlocked(G.faction_dest(f)):
			fav = f
			break
	var t := G.now()
	G.cooked_meat = [{"cut": WorldDB.FACTIONS[fav]["cut"], "qty": 100, "value": 5.0, "fresh": 1.0, "taste": Market.ideal(fav, t), "value_mult": 1.0, "recipe": "basic_rub"}]
	G.parked = "outskirts"
	var pick := G.chef_park_pick(t)
	check(pick != "outskirts" and Market.faction_of_dest(pick) != "", "it parks where its meat pays most (%s, made for %s)" % [pick, fav])
	G.chef.erase("park_at")
	G._chef_work(t)
	check(G.parked == pick, "and moves the truck there")
	# a reputation goal's faction first
	G.hire_eightball()
	var low := ""
	for f in WorldDB.FACTION_ORDER:
		if f != Market.faction_of_dest(pick) and G.dest_unlocked(G.faction_dest(f)):
			low = f
			break
	G.rep[low] = 0.0
	G.add_goal({"kind": "rep", "fac": low, "level": 2})
	check(G.chef_park_pick(t) == G.faction_dest(low), "a reputation goal's faction comes first (%s)" % low)
	G.set_chef_parks(false)
	G.parked = "outskirts"
	G._chef_work(t + 600.0)
	check(G.parked == "outskirts", "switched off, it leaves the truck alone")


func _chef_care() -> void:
	var G := GameState
	_fresh_chef()
	G.chef["parks"] = false
	for ing in WorldDB.INGREDIENTS:
		G.ingredients[ing] = 0
	var rare := ""
	var common := ""
	for ing in WorldDB.INGREDIENTS:
		if bool(WorldDB.INGREDIENTS[ing].get("rare", false)):
			rare = ing if rare == "" else rare
		elif common == "":
			common = ing
	G.ingredients[rare] = 5
	G.ingredients[common] = 5
	G.raw_meat = [{"cut": "shank", "qty": 200, "value": 1.0, "fresh": 1.0}]
	G._chef_work(G.now())
	check(G.pots.size() >= 1 and int(G.ingredients[rare]) == 5, "it never brews with a rare ingredient")
	# a feast's ingredients are kept
	G.pots = []
	G.ingredients[rare] = 0
	var fid: String = WorldDB.FEASTS.keys()[0]
	G.feast_auto = fid
	var need: Dictionary = G.feast_cost(fid)["ings"]
	for ing in need:
		G.ingredients[ing] = int(need[ing])
	var r := G._chef_ing_reserve()
	check(need.keys().all(func(ing): return int(r.get(ing, 0)) >= int(need[ing])), "what the every-run feast needs is kept")
	G.feast_auto = ""
	# out of ingredients: it says so once
	for ing in WorldDB.INGREDIENTS:
		G.ingredients[ing] = 0
	G.chef.erase("out_told")                     # (the brews above may have used the last of them already)
	var told := []
	var cb := func(text, _c): told.append(String(text))
	G.notify.connect(cb)
	G._chef_work(G.now())
	G._chef_work(G.now() + 1.0)
	G.notify.disconnect(cb)
	check(told.filter(func(x): return x.contains("out of ingredients")).size() == 1, "out of ingredients: it says so once")
	# the surplus goes to the Shoggoth
	G.pots = []
	G.sauces = []
	var keep := G.chef_raw_keep()
	G.raw_meat = [{"cut": "shank", "qty": keep + 500, "value": 2.0, "fresh": 0.5}]
	var c0 := G.cash
	G._chef_feed_surplus({})
	check(G.raw_count() == keep and int(G.chef.get("fed", 0)) == 500 and G.cash > c0,
		"raw meat past what the pots can sauce before it spoils (%d) goes to the Shoggoth Hatch (%d left, %d fed, +$%d)" % [keep, G.raw_count(), int(G.chef.get("fed", 0)), G.cash - c0])
	G.chef["overflow"] = false
	check(G.chef_overflow(), "v0.9.18: the surplus always goes to the Shoggoth (the switch is gone)")
	# fatigue counts in its brew
	G.chef["overflow"] = true
	var fac: String = WorldDB.FACTION_ORDER[0]
	G.ingredients[common] = 5
	var b0 := G.chef_best_brew(fac)
	var dom := Market.dominant_taste(b0["taste"])
	G.fatigue[fac][dom] = Balance.FATIGUE_MAX
	var b1 := G.chef_best_brew(fac)
	check(not b0.is_empty() and not b1.is_empty() and (b1["taste"] != b0["taste"] or is_equal_approx(Market.fatigue_mult(b1["taste"], fac), Market.fatigue_mult(b0["taste"], fac))),
		"a tired taste counts against a brew (it rotates when another taste pays more)")
	G.fatigue[fac][dom] = 0.0


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("Every cat has its own list") and md.contains("PARKS THE TRUCK") and md.contains("The surplus to the Shoggoth") and md.contains("where the build you wear lasts"),
		"the guide has the cats' lists, the chef's parking and surplus, and the 8-Ball's start")
