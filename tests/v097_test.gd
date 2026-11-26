extends Node
## v0.9.7 checks (fewer moving parts): the build's identity; tank mods gone (no slot, lanes,
## keystone, exotics or ad lanes; the chassis gives the capacity; an old save's tank mods are scrapped
## for what they cost, with a note); the recalibration Library gone; CRAFT WHAT I CAN; a warning,
## with the reason, whenever a gear change is blocked; the Loadout's unlocked, exotic and keystone
## filters; the custom order editor's pickers (what each choice does, a filter); set blueprint rows
## (the slot, and a badge for the piece you own and its tier); the Hoarder and Eldritch cats and the
## High-Five Machine; the guide.
##   godot --headless --path . res://tests/v097_test.tscn

const TEST_SAVE := "user://v097_test_save.json"

var passed := 0
var failed := 0
var _toasts: Array = []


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
	GameState.autosave = true                # (the save checks read the file)
	GameState.notify.connect(func(t, _c): _toasts.append(String(t)))
	await _frames(1)
	_identity()
	_no_tank_mods()
	_chassis_capacity()
	_old_save()
	_no_library()
	_craft_what_i_can()
	_blocked()
	_held()
	_cats()
	_machine()
	await _loadout_filters()
	await _editor()
	await _set_rows()
	_guide()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.7 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _give(base: String, q := 2, tier := 0) -> Dictionary:
	var it := GameState.make_item(base, q, [])
	if tier > 0:
		GameState._shape_set_piece(it, tier)
	GameState.stash.append(it)
	return it


func _toasted(part: String) -> bool:
	return _toasts.any(func(t): return String(t).contains(part))


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.6")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v096_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.6 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


# ----------------------------------------------------------------------- tank mods
func _no_tank_mods() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	check(not ItemDB.SLOT_NAMES.has("tankmod") and ItemDB.lanes_for_slot("tankmod").is_empty() and not ItemDB.STARTER_IDS.has("tankmod_jug"), "no tank-mod slot, lanes or starter")
	check(not ItemDB.PARTS.keys().any(func(b): return String(ItemDB.PARTS[b].get("slot", "")) == "tankmod"), "no tank-mod parts")
	check(not ItemDB.KEYSTONES.has("shoggoth_bladder") and ItemDB.KEYSTONES.size() == 7, "no Shoggoth Bladder (7 keystones)")
	check(not ExoticDB.SLOTS.has("tankmod") and ExoticDB.all_ids().size() == 49 and not ExoticDB.all_ids().any(func(x): return String(x).contains("tankmod")), "49 exotics (v0.9.9: one per fuel and slot), none for a tank")
	check(not BuildAds.all().any(func(a): return a.has("mod") or BuildAds.key_slot(a) == "tankmod"), "no ad has a tank mod or a tank keystone")
	check(G.tanks.all(func(t): return (t as Dictionary).keys() == ["fuel"]), "a tank is just its fuel")
	check(not G.has_method("set_tank_mod") and not G.has_method("crew_set_mod") and not GunRig.new().has_method("kit_mods"), "nothing fits a tank mod")


func _chassis_capacity() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var cap0: float = G.compute_loadout()["tanks"][0]["capacity"]
	check(is_zero_approx(float(G.compute_loadout()["rack_capacity"])), "the starter strap adds no capacity")
	var ch := _give("chassis_saddle_t4", 2)
	G.equip(int(ch["uid"]))
	var lo := G.compute_loadout()
	var want := float(Balance.CHASSIS_CAPACITY[4]) * G.qmult(ch) * G.temper_mult(ch)
	check(is_equal_approx(float(lo["rack_capacity"]), want), "a T4 chassis gives every tank +%d%% capacity (x its quality) (%.2f)" % [int(Balance.CHASSIS_CAPACITY[4] * 100), float(lo["rack_capacity"])])
	check(float(lo["tanks"][0]["capacity"]) > cap0 * 2.0, "so the tank holds far more (%d vs %d)" % [int(lo["tanks"][0]["capacity"]), int(cap0)])


func _old_save() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	var nu := int(d["next_uid"])
	(d["stash"] as Array).append({"uid": nu, "base": "tankmod_jerrycan_t3", "quality": 3, "affixes": [], "behavior": ""})
	(d["stash"] as Array).append({"uid": nu + 1, "base": "key_shoggoth_bladder", "quality": 4, "affixes": [], "behavior": ""})
	(d["stash"] as Array).append({"uid": nu + 2, "base": "exo_lard_tankmod_2", "quality": 2, "affixes": [], "behavior": ""})
	d["next_uid"] = nu + 3
	d["tanks"] = [{"fuel": "fuel_lard", "mod": nu}]
	d["exotic_blueprints"] = ["exo_ion_tankmod_1", "exo_lard_igniter_3"]
	d["library"] = {"line": {"sticky": 0.3}}
	var before := {"scrap": float(d["mats"]["scrap"]), "mutagen": int(d.get("mutagen", 0)), "cash": int(d["cash"]), "shards": int(d.get("shards", 0)),
		"tallow": int(d.get("exo_mats", {}).get("exo_tallow", 0)), "glow": float(d.get("favor", {}).get("glow", 0.0)), "chem": float(d["mats"].get("chem", 0.0)),
		"favor": 0.0}
	for fk in d.get("favor", {}):
		before["favor"] += float(d["favor"][fk])
	var f := FileAccess.open("user://v097_old_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	check(G._load_file("user://v097_old_save.json"), "an older save with tank mods loads")
	check(G.find_item(nu).is_empty() and G.find_item(nu + 1).is_empty() and G.find_item(nu + 2).is_empty(), "its tank mods are gone from the stash")
	check(G.tanks.size() >= 1 and not G.tanks[0].has("mod") and G.tanks[0]["fuel"] == "fuel_lard", "its tanks keep their fuels")
	check(float(G.mats["scrap"]) > before["scrap"] + 15.0, "they're scrapped for Scrap Metal (+%d)" % int(float(G.mats["scrap"]) - before["scrap"]))
	var mg_want: int = before["mutagen"] + int(EndgameDB.MUTAGEN_SCRAP[3]) + int(EndgameDB.MUTAGEN_SCRAP[4]) + int(EndgameDB.MUTAGEN_SCRAP[2])
	check(G.mutagen == 0 and float(G.mats["chem"]) >= before["chem"] + float(mg_want * Balance.MUTAGEN_CHEM) - 0.001, "and Mutagen, by quality, as Chemicals (v0.9.26)")
	var favor_now := 0.0
	for fk in G.favor:
		favor_now += float(G.favor[fk])
	check(G.cash == before["cash"] + int(ExoticDB.OLD_RANK_CASH[2]) and G.shards == 0 and favor_now >= before["favor"] + before["shards"] + int(ExoticDB.OLD_RANK_SHARDS[2]) - 0.001
		and int(G.exo_mats["exo_tallow"]) == before["tallow"] + int(ExoticDB.OLD_RANK_MAT[2]), "the tank-mod exotic pays its whole craft back (Sprinkles, its Shards as favor, Tallow Bricks; at its old price)")
	check(is_equal_approx(float(G.favor["glow"]), before["glow"] + float(ExoticDB.OLD_RANK_FAVOR[1]) * Balance.EXOTIC_FAVOR_TUNE)
		and G.exotic_blueprints == ["exo_lard_igniter_3"], "a tank-mod exotic's blueprint pays its favor back; the others stay")
	check(G.load_notes.size() == 2 and String(G.load_notes[0]).begins_with("Tank mods are gone: 3 scrapped and 1 exotic blueprint refunded") and String(G.load_notes[1]).begins_with("Three currencies now"), "and the Smokehouse says so, and that the currencies folded (%s)" % str(G.load_notes))
	check(G.retired_tank_mod_tier("tankmod_primer_t2") == 2 and G.retired_tank_mod_tier("tankmod_jug") == 0 and G.retired_tank_mod_tier("line_gusher_t2") == -1, "(tank-mod ids and their tiers)")
	G.save_path = TEST_SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://v097_old_save.json"))


func _no_library() -> void:
	var G := GameState
	check(not ("library" in G) and not G.has_method("recalibrate") and not G.has_method("library_for"), "no Library and no recalibrating")
	var wb := WorkbenchPanel.new()
	check(not ("recal_index" in wb) and wb.has_method("bench_blueprints"), "the BENCH page keeps the blueprints")
	G.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	check(not d.has("library"), "and saves have none")


# ----------------------------------------------------------------------- CRAFT WHAT I CAN
func _craft_what_i_can() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.stats["best_threat"] = 30
	G.cash = 10000000
	G.upgrades["shed"] = 18
	for m in G.mats:
		G.mats[m] = 5000.0
	for fk in WorldDB.FACTIONS:
		G.favor[fk] = 2000.0                      # (v0.9.26: set blueprints cost favor)
	var ad := BuildAds.get_ad("grease_bomber")
	for slot in ItemDB.SLOTS:
		if not G.lane_blueprints.has(String(ad["lanes"][slot])):
			G.lane_blueprints.append(String(ad["lanes"][slot]))
	var steps := G.craft_for_ad_steps(ad)
	check(steps > G.EIGHTBALL_CRAFTS_PER_GO, "a build missing most things has more to craft than one 8-Ball go (%d steps)" % steps)
	var n0 := G.stash.size()
	var made := G.craft_for_ad(ad)
	check(made.size() > G.EIGHTBALL_CRAFTS_PER_GO and G.stash.size() > n0, "CRAFT WHAT I CAN makes all of it at once (%d things)" % made.size())
	check(G.eightball_craft_plan(ad).all(func(st): return String(st["kind"]) in ["raise", "mutate"]), "and what is left is raising what it built (v0.9.88: %d steps)" % G.craft_for_ad_steps(ad))


# ----------------------------------------------------------------------- blocked changes
func _blocked() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	_toasts.clear()
	G.equip(987654)
	check(_toasted("that part is gone"), "equipping a part that's gone says so")
	G.set_tank_fuel(0, "fuel_ion")
	check(_toasted("build its still first"), "loading a fuel with no still says to build it")
	G.set_tank_fuel(3, "fuel_lard")
	check(_toasted("your chassis has 1 mount"), "loading a mount you don't have says how many you have")
	G.cash = 100000
	G.cat_queue = ["long"]
	var e := G.hire_cat()
	var mine := int(G.equipped["nozzle"])
	_toasts.clear()
	check(not G.crew_assign(int(e["id"]), mine) and _toasts.is_empty(), "v0.9.29: cats wear no parts; giving one a part does nothing, quietly")
	var lance := _give("nozzle_lance_t1", 2)
	G.crew_send(int(e["id"]), "outskirts", 1, 15)
	_toasts.clear()
	G.equip(int(lance["uid"]))
	check(int(G.equipped["nozzle"]) == int(lance["uid"]) and _toasts.is_empty(), "a part is never out with a cat: equipping it just works")
	G.crew_recall(int(e["id"]))
	G.crew.clear()


func _held() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.stats["best_threat"] = 30
	G.cash = 100000
	var ad := BuildAds.get_ad("grease_bomber")
	var nz := String(ad["lanes"]["nozzle"])
	var good := _give("nozzle_%s_t4" % nz, 3)
	G.cat_queue = ["long"]
	var e := G.hire_cat()
	G.crew_assign(int(e["id"]), int(good["uid"]))
	var h := G.ad_parts_held(ad, 0)
	check(h.is_empty(), "v0.9.29: no cat holds a part, so nothing is kept off (%s)" % str(h))
	G.order_ad("grease_bomber")
	var r := G.equip_best()
	check(String(r.get("held", "")) == "" and int(G.equipped["nozzle"]) == int(good["uid"]), "EQUIP BEST takes the build's best nozzle, nothing kept off")
	G.crew_send(int(e["id"]), "outskirts", 1, 15)
	check(G.ad_parts_held(ad, 0).is_empty(), "out on a trip, still nothing held")
	G.crew_recall(int(e["id"]))
	G.crew.clear()
	G.eightball = {}


# ----------------------------------------------------------------------- cats
func _cats() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	check(WorldDB.CATS.has("hoarder") and WorldDB.CATS.has("eldritch") and WorldDB.CREW_PERKS.has("hoarder") and WorldDB.CREW_PERKS.has("eldritch"), "two new cats, with knacks")
	check(ResourceLoader.exists("res://assets/sprites/cats/cat_hoarder.png") and ResourceLoader.exists("res://assets/sprites/cats/cat_eldritch.png") and Art.def("cat_eldritch").size() > 0, "and their pictures")
	check(float(WorldDB.CATS["eldritch"]["weight"]) < float(WorldDB.CATS["radiant"]["weight"]), "the Eldritch cat is the rarest")
	var em0 := 0
	for m in G.exo_mats:
		em0 += int(G.exo_mats[m])
	G.cat_queue = ["hoarder"]
	var r := G.high_five("exomat", true)
	var em1 := 0
	for m in G.exo_mats:
		em1 += int(G.exo_mats[m])
	check(r["kind"] == "exomat" and em1 - em0 == int(r["amount"]) and int(r["amount"]) >= Balance.CAT_EXO_MIN, "a Spirit cat (the Hoarder) brings %s" % r["text"])
	G.cat_queue = ["eldritch"]
	var n := G.stash.size()
	var ich0 := G.named_count(RecipeDB.RARE)
	r = G.high_five("ichor")                    # (v0.9.88: it offers trophies, exotic material or Black Ichor; a keystone is built)
	check(r["kind"] == "named" and G.stash.size() == n and G.named_count(RecipeDB.RARE) == ich0 + 1, "a Cinder cat (the Eldritch) brings Black Ichor, and no part (%s)" % r.get("text", ""))
	check(G.cat_reward_name("hoarder") == "EXOTIC MATERIAL / A TROPHY" and G.cat_reward_name("eldritch") == "PICK OF THREE", "the counter names what they bring")


func _machine() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var fived := []
	var cb := func(res): fived.append(res)
	G.cat_fived.connect(cb)
	G.cat_queue = ["long", "long", "long", "long"]
	G.cat_acc = 0.0
	G._tick_systems(G.cat_interval() * 2.5, G.now())
	check(G.cat_queue.size() >= 4 and fived.is_empty(), "without the High-Five Machine, cats wait")
	G.upgrades["five_machine"] = 1
	G.cat_queue = ["long", "long", "long", "long"]
	G.cat_acc = 0.0
	G.five_acc = 0.0
	G._tick_systems(G.cat_interval() / Balance.FIVE_MACHINE_RATE + 0.01, G.now())
	check(fived.size() == 1 and bool(fived[0].get("machine", false)) and String(fived[0]["kind"]) in ["cash", "boost", "named"], "the machine high-fives one cat per two that arrive (%d)" % fived.size())      # (v0.9.88: a Persian can bring Drudge Knuckle)
	G.set_five_machine(false)
	check(G.five_on and G.five_machine_running(), "v0.9.29: it has no off switch (the coats it stops at are its setting)")
	G.save_game()
	G._reset_state()
	G.load_game()
	check(G.five_on and int(G.upgrades["five_machine"]) == 1, "it's saved")
	G.cat_fived.disconnect(cb)


# ----------------------------------------------------------------------- the Loadout's filters
func _loadout_filters() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	var tab: LoadoutTab = hub.loadout_tab
	var key := _give("key_can_opener", 3)
	var exo := _give("exo_lard_igniter_3", 3)
	var locked := _give("nozzle_fan_t2", 2)
	G.set_locked(int(locked["uid"]), true)
	for k in ["unlocked", "exotic", "keystone"]:
		check(tab._show_ids.has(k), "the Loadout can show %s parts" % k)
	tab._show_i = tab._show_ids.find("keystone")
	check(tab._item_matches_filter(key) and not tab._item_matches_filter(exo), "KEYSTONES: keystones only")
	tab._show_i = tab._show_ids.find("exotic")
	check(tab._item_matches_filter(exo) and not tab._item_matches_filter(key), "EXOTICS: exotics only")
	tab._show_i = tab._show_ids.find("unlocked")
	check(not tab._item_matches_filter(locked) and tab._item_matches_filter(key), "UNLOCKED: everything not locked")
	tab._show_i = 0
	hub.queue_free()
	await _frames(2)


# ----------------------------------------------------------------------- the custom order editor
func _editor() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var tab := ShowroomTab.new()
	tab.size = Vector2(1000, 600)
	add_child(tab)
	await _frames(1)
	var id := G.new_custom_ad("grease_bomber")
	tab.show_ad(id)
	await _frames(2)
	var kp := tab.find_child("CustomKey", true, false) as SearchPicker
	check(kp != null and kp.get_item_count() == ItemDB.KEYSTONES.size() + 1, "the keystone list is a SearchPicker with every keystone")
	var bl := 1 + ItemDB.KEYSTONES.keys().find("can_opener")
	check(String(kp.choices[bl]["desc"]).contains(String(ItemDB.KEYSTONES["can_opener"]["rule"]).trim_suffix(".")) and kp.tooltip_text.contains("%s slot" % ItemDB.SLOT_NAMES[BuildAds.key_slot(BuildAds.get_ad("grease_bomber"))]), "each keystone shows what it does (and the chosen one's tip)")
	kp.open()
	await _frames(1)
	check(kp.is_open() and kp.shown().size() == kp.get_item_count() and PanelKit.popup_open(kp), "the list opens with every choice, and holds the tab's rebuilds")
	kp.set_filter("chamber")
	check(kp.shown().size() == 1 and String(kp.choices[int(kp.shown()[0])]["text"]).begins_with("REACTION CHAMBER"), "typing filters the list")
	kp.set_filter("hit")
	check(kp.shown().size() >= 1 and kp.shown().size() < kp.get_item_count(), "by what a choice does, too (%d match \"hit\")" % kp.shown().size())
	var ab := 1 + ItemDB.KEYSTONES.keys().find("reaction_chamber")
	(kp._list.get_node("Choice%d" % ab) as Button).pressed.emit()
	check(not kp.is_open() and kp.selected == ab, "picking a row closes the list")
	await _frames(2)
	check(BuildAds.key_id(G.custom_ad(id)) == "reaction_chamber", "and sets it")
	var ex := tab.find_child("CustomExotic", true, false) as SearchPicker
	check(ex != null and ex.get_item_count() > 6 and String(ex.choices[1]["desc"]) != "", "the exotic list says what each exotic does")
	var af := tab.find_child("CustomAff0", true, false) as SearchPicker
	check(af != null and String(af.choices[1]["desc"]).contains("up to"), "and each affix its range")
	check(tab.find_child("PicksDo", true, false) != null and (tab.find_child("PicksDo", true, false) as RichTextLabel).get_parsed_text().contains("REACTION CHAMBER"), "WHAT YOUR PICKS DO lists the keystone's rule")
	G.delete_custom_ad(id)
	tab.queue_free()
	await _frames(2)


# ----------------------------------------------------------------------- set blueprints
func _set_rows() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	var pid: String = SetDB.SETS["grease"]["pieces"][0]
	G.set_blueprints.append(pid)
	_give(pid, 2, 3)
	_give(pid, 2, 2)
	hub.show_tab(hub.TAB_CRAFT)
	hub.craft_tab.show_page("SETS")
	await _frames(3)
	var row := hub.craft_tab.find_child("Piece_" + pid, true, false) as HBoxContainer
	check(row != null, "a row for each set piece")
	var b: Button = null
	for c in row.get_children():
		if c is Button:
			b = c
	var slot_name := String(SetDB.PIECES[pid]["slot"]).to_upper()
	check(b != null and b.text.begins_with("CRAFT " + slot_name) and not b.text.contains("GREASE"), "its button names the slot, not the set (%s)" % (b.text if b else ""))
	var badge := row.find_child("Owned", true, false)
	check(badge != null and int(badge.get_meta("tier")) == 3 and int(badge.get_meta("count")) == 2 and badge.tooltip_text.contains("You own 2"), "a badge says you own it, its best tier and how many")
	var other: String = SetDB.SETS["grease"]["pieces"][1]
	var ob: Node = hub.craft_tab.find_child("Piece_" + other, true, false)
	check(ob != null and int(ob.find_child("Owned", true, false).get_meta("tier")) == -1, "and shows a piece you don't own as empty")
	var bb: Button = null
	for c in ob.get_children():
		if c is Button:
			bb = c
	var oslot := String(SetDB.PIECES[other]["slot"]).to_upper()
	check(bb != null and bb.text.begins_with(oslot) and not bb.text.contains("BLUEPRINT") and bb.text.contains("FAVOR"), "a blueprint to buy names its slot and price, not \"BLUEPRINT\" (%s)" % (bb.text if bb else ""))
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(not md.contains("Tank Mod") and not md.contains("tank mod,") and not md.contains("Recalibrat"), "the guide has no tank mods and no recalibrating")
	check(md.contains("High-Five Machine") and md.contains("Spirit cat") and md.contains("Cinder cat"), "it has the new cats and the High-Five Machine")
	check(md.contains("then the chassis (T1"), "and says the chassis gives the capacity")
