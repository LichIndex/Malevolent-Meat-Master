extends Node
## Recipes, named materials, crew hauls, and crafting checks:
## - 38 named materials (mutant, place, trophy, Black Ichor), run drops, and banking
## - Lane, set, keystone, and exotic step recipes, BUILD NEXT TIER, and Showroom bills
## - Cat crew hauls, stray gifts, legacy save migration, and Map material readouts
##   godot --headless --path . res://tests/recipes_loot_test.tscn

const TEST_SAVE := "user://recipes_loot_test_save.json"
var passed := 0
var failed := 0
var G


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _run(dest: String, start := 0.0) -> RunController:
	Settings.fire_quality = 0
	FireSim.auto_quality = false
	G.destination = dest
	G.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	RunController.sim = true
	if start > 0.0:
		run.sim_start_threat = start
	add_child(run)
	for i in 3:
		await get_tree().process_frame
	return run


## A mutant of this kind as a run makes them, not added to the field.
func _mutant(run: RunController, kind: String, elite := false) -> Enemy:
	var e: Enemy = load("res://scripts/run/enemy.gd").new()
	e.type_id = kind
	e.cut = String(EnemyDB.TYPES[kind]["cut"])
	e.elite = elite
	e.loot_mult = 1.0
	return e


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	var q0: int = Settings.fire_quality
	var auto0: bool = FireSim.auto_quality
	var sim0: bool = RunController.sim
	G.new_game()

	# ---- the materials
	var ids: Array = RecipeDB.all_ids()
	var names := {}
	for id in ids:
		names[RecipeDB.mat_name(id)] = true
	check(ids.size() == 38 and names.size() == 38 and not names.has(""), "38 named materials, each with its own name (5 mutant, 16 place, 16 trophy, %s)" % RecipeDB.RARE_NAME)
	check(RecipeDB.has("mut_hulk") and RecipeDB.has("plc_sewer_delta") and RecipeDB.has("tro_sewer_delta") and RecipeDB.has(RecipeDB.RARE)
		and not RecipeDB.has("scrap") and not RecipeDB.has("mut_dragon") and not RecipeDB.has("exo_slag"), "an id is a mutant's, a place's, a boss's or the rare one")
	check(RecipeDB.family("mut_hulk") == "mutant" and RecipeDB.family("plc_outskirts") == "place" and RecipeDB.family("tro_outskirts") == "trophy" and RecipeDB.family(RecipeDB.RARE) == "rare", "each knows its family")
	var pool: Array = RecipeDB.pool_ids("tro@armor")
	check(RecipeDB.is_pool("tro@armor") and pool.size() == 4 and pool.has("tro_rust_flats") and pool.has("tro_smelter_pits") and not RecipeDB.is_pool("tro@nowhere"),
		"\"tro@armor\" is any of the four Armor bosses' trophies")
	check(RecipeDB.source("plc_sewer_delta").contains("Sewer Delta") and RecipeDB.source("tro_sewer_delta").contains("Bloated Matriarch") and RecipeDB.source("mut_scrapper").contains("Platehide"),
		"and where it comes from (%s)" % RecipeDB.source("mut_scrapper"))
	check(RecipeDB.depth_mult(10) == 1 and RecipeDB.depth_mult(30) == 2 and RecipeDB.depth_mult(39) == 2 and RecipeDB.depth_mult(40) == 3, "depth gives more: one, two from threat 30, three from 40")
	check(RecipeDB.ichor_one_in(5) == 4 and RecipeDB.ichor_one_in(30) == 2 and RecipeDB.ichor_one_in(45) == 1, "a boss drops %s one time in four, in two from 30, always from 40" % RecipeDB.RARE_NAME)

	# ---- the truck's store, and costs
	check(G.named.is_empty() and G.named_count("mut_hulk") == 0, "a new truck holds none")
	G.add_named("mut_hulk", 12, "test")
	G.add_named("tro_rust_flats", 2, "test")
	G.add_named("tro_smelter_pits", 5, "test")
	G.add_named("not_a_material", 9, "test")
	check(G.named_count("mut_hulk") == 12 and G.named_count("tro@armor") == 7 and not G.named.has("not_a_material"), "materials are added and counted; a theme's trophies count together (7)")
	check(G.can_afford({"mut_hulk": 12}) and not G.can_afford({"mut_hulk": 13}) and G.can_afford({"tro@armor": 7}) and not G.can_afford({"tro@armor": 8}) and not G.can_afford({"plc_outskirts": 1}),
		"a cost can name them, and any mix of a theme's")
	check(G.named_short({"mut_hulk": 20, "tro@armor": 4, "plc_outskirts": 3, "cash": 5}) == {"mut_hulk": 8, "plc_outskirts": 3}, "what a cost still lacks: 8 tusks and 3 of the Outskirts' material")
	check(G.pay({"mut_hulk": 5, "tro@armor": 4}, "test") and G.named_count("mut_hulk") == 7 and int(G.named.get("tro_smelter_pits", 0)) == 2 and int(G.named.get("tro_rust_flats", 0)) == 1,
		"paying takes them; a mix comes from whichever you hold most of (Golem Cores 5 to 2, then a Colossus Rivet)")
	check(not G.pay({"mut_hulk": 8}, "test") and G.named_count("mut_hulk") == 7, "and nothing is taken when it cannot be paid in full")
	G.autosave = true
	G.save_game()
	G.autosave = false
	G.named = {}
	G.load_game()
	check(G.named_count("mut_hulk") == 7 and G.named_count("tro@armor") == 3, "the store is saved with the truck")

	# ---- what a run drops
	var run: RunController = await _run("rust_flats")
	check(not ("salvage" in run) and not ("_drop_queue" in run), "nothing drops a part: a run has no salvage and no drop queue")
	run.rng.seed = 11
	run.threat = 12.0
	run.threat_level = 12
	var hulk := _mutant(run, "hulk")
	for i in 1000:
		run._drop_named(hulk, Vector2.ZERO, 1.0)
	var tusks := int(run.named.get("mut_hulk", 0))
	check(tusks > 150 and tusks < 250 and run.named.size() == 1, "a Behemoth drops its tusk about one time in five (%d in 1000 kills), and nothing else" % tusks)
	run.named.clear()
	var drudge := _mutant(run, "shambler")
	for i in 1000:
		run._drop_named(drudge, Vector2.ZERO, 1.0)
	var kn := int(run.named.get("mut_shambler", 0))
	check(kn > 25 and kn < 80, "a Drudge about one time in twenty (%d in 1000)" % kn)
	run.named.clear()
	for i in 1000:
		run._drop_named(drudge, Vector2.ZERO, 2.5)
	check(int(run.named.get("mut_shambler", 0)) > kn * 1.8, "a mutant that counts for more drops more (%d at 2.5 times the weight)" % int(run.named.get("mut_shambler", 0)))
	# the place's material: the next elite, 0.6 times a level
	run.named.clear()
	run._place_due = -1.0
	var elite := _mutant(run, "scrapper", true)
	run.rng.seed = 12
	var got := []
	for lvl10 in range(120, 171):                     # threat 12.0 to 17.0 in tenths, three elites a tenth
		run.threat = lvl10 / 10.0
		run.threat_level = int(run.threat)
		for k in 3:
			run._drop_named(elite, Vector2.ZERO, 1.0)
		got.append(int(run.named.get("plc_rust_flats", 0)))
	check(int(run.named.get("plc_rust_flats", 0)) == 3 and got[0] == 0, "over five threat levels the elites carry three of the place's material (Baron's Rivet: %d)" % int(run.named.get("plc_rust_flats", 0)))
	check(not run.named.has("tro_rust_flats") and not run.named.has(RecipeDB.RARE), "an elite carries no trophy")
	# a long gap with no elite is made up by the next ones
	run.threat = 22.5
	run.threat_level = 22
	for k in 5:
		run._drop_named(elite, Vector2.ZERO, 1.0)
	check(int(run.named.get("plc_rust_flats", 0)) == 6, "levels with no elite are made up by the next elites (three more by threat 22)")
	# the boss
	run.named.clear()
	run.threat = 25.0
	run.threat_level = 25
	run._spawn_boss()
	var boss: Enemy = run.boss
	run._drop_named(boss, Vector2.ZERO, 1.0)
	check(int(run.named.get("tro_rust_flats", 0)) == 1 and not run.named.has("plc_rust_flats"), "the boss drops its trophy (Colossus Rivet), and no place material of its own")
	run.named.clear()
	run.threat = 31.0
	run.threat_level = 31
	run._drop_named(boss, Vector2.ZERO, 1.0)
	run._place_due = 0.0
	run._drop_named(elite, Vector2.ZERO, 1.0)
	check(int(run.named.get("tro_rust_flats", 0)) == 2 and int(run.named.get("plc_rust_flats", 0)) == 2, "from threat 30 every drop is two")
	run.named.clear()
	run.threat = 41.0
	run.threat_level = 41
	var ichor := 0
	for i in 20:
		run._drop_named(boss, Vector2.ZERO, 1.0)
	ichor = int(run.named.get(RecipeDB.RARE, 0))
	check(int(run.named.get("tro_rust_flats", 0)) == 60 and ichor == 20, "from 40 three, and %s every time" % RecipeDB.RARE_NAME)
	run.named.clear()
	run.threat = 10.0
	run.threat_level = 10
	for i in 400:
		run._drop_named(boss, Vector2.ZERO, 1.0)
	ichor = int(run.named.get(RecipeDB.RARE, 0))
	check(ichor > 60 and ichor < 140, "under threat 30 a boss drops it about one time in four (%d of 400)" % ichor)
	# the run's result carries them, and no parts
	run.named = {"mut_hulk": 9, "plc_rust_flats": 3, "tro_rust_flats": 1}
	var stash_before_kills: int = G.stash.size()
	run.rng.seed = 13
	for i in 300:
		run._drop_loot(elite, Vector2.ZERO, 0)
	check(G.stash.size() == stash_before_kills, "three hundred elite kills drop no part")
	run.queue_free()
	await get_tree().process_frame

	# ---- banking
	var before: int = G.named_count("mut_hulk")
	G.bank_run({"extracted": true, "threat": 12, "time": 300.0, "kills": 80, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [],
		"named": {"mut_hulk": 9, "plc_rust_flats": 3, "tro_rust_flats": 1}})
	check(G.named_count("mut_hulk") == before + 9 and G.named_count("plc_rust_flats") == 3 and (G.last_run.get("named_banked", {}) as Dictionary).size() == 3, "a run that comes home banks them all")
	before = G.named_count("mut_hulk")
	G.bank_run({"extracted": false, "threat": 10, "time": 100.0, "kills": 10, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [],
		"named": {"mut_hulk": 100}})
	var lost: float = G.last_run.get("lost_share", 0.0)
	check(lost > 0.0 and G.named_count("mut_hulk") == before + int(floor(100.0 * (1.0 - lost))), "a death loses the same share of them as of the commons (%d%% at threat 10)" % int(lost * 100.0))

	await _recipes()
	_bill()
	_crew()
	await _rest()

	Settings.fire_quality = q0
	FireSim.auto_quality = auto0
	RunController.sim = sim0
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nrecipes_loot_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _rich() -> void:
	G.cash = 500_000_000
	for m in G.mats:
		G.mats[m] = 4000.0
	G.stats["best_threat"] = 40
	G.upgrades["workbench"] = 14
	for l in ItemDB.ARCHETYPES:
		if not G.lane_blueprints.has(l):
			G.lane_blueprints.append(l)


func _named_of(cost: Dictionary) -> Dictionary:
	var out := {}
	for k in cost:
		if RecipeDB.has(k) or RecipeDB.is_pool(k):
			out[k] = int(cost[k])
	return out


## Compartment 2: what each thing asks for, and building it.
func _recipes() -> void:
	G.new_game()
	_rich()
	# ---- a lane part
	var c2: Dictionary = G.step_cost("fan", 2)
	var c3: Dictionary = G.step_cost("fan", 3)
	var old3: Dictionary = G._tier_cost("nozzle_fan_t3")
	check(_named_of(c2).is_empty() and _named_of(c3) == {"mut_shambler": 3} and int(c3["cash"]) == int(old3["cash"]) and int(c3["bits"]) == int(old3["bits"]),
		"a step to T3 of a nozzle asks what a T3 nozzle always cost, and 3 Drudge Knuckles; T2 asks no named material")
	var c5: Dictionary = G.craft_cost("nozzle_fan_t5")
	var bits := 0
	for t in range(1, 6):
		bits += int(G._tier_cost("nozzle_fan_t%d" % t)["bits"])
	check(_named_of(c5) == {"mut_shambler": 18} and int(c5["bits"]) == bits, "built fresh at T5 it asks every step: 18 Knuckles (3, 6 and 9) and %d Bits" % bits)
	check(_named_of(G.step_cost("rack", 4)) == {"mut_hulk": 6} and _named_of(G.step_cost("vent", 5)) == {"mut_scrapper": 9} and _named_of(G.step_cost("booster", 3)) == {"mut_glowbag": 3}
		and _named_of(G.step_cost("gusher", 3)) == {"mut_skitter": 3}, "the slot decides the mutant: a chassis Tusks, a shroud Scutes, a pump Glands, a line Sinew")
	check(G.craft_lane("fan", 3).is_empty(), "with no Knuckles a T3 nozzle cannot be built")
	G.add_named("mut_shambler", 100, "test")
	var noz: Dictionary = G.craft_lane("fan", 3)
	check(not noz.is_empty() and G.item_tier(noz) == 3 and G.named_count("mut_shambler") == 97, "with them it can (3 spent)")
	# ---- build the next tier: the part is kept, with what was done to it
	var aff0: Array = (noz["affixes"] as Array).duplicate(true)
	noz["temper"] = 2
	var uid: int = noz["uid"]
	check(_named_of(G.forge_up_cost(noz)) == {"mut_shambler": 6} and G.can_forge_up(noz), "BUILD NEXT TIER asks the T4 step: 6 Knuckles")
	check(G.forge_up(uid) and G.item_tier(G.find_item(uid)) == 4 and G.find_item(uid)["affixes"] == aff0 and int(G.find_item(uid)["temper"]) == 2 and G.named_count("mut_shambler") == 91,
		"the part goes up a tier and keeps its affixes and temper")
	# ---- a set piece
	var piece := "oven_mitts_nozzle"
	var s1: Dictionary = _named_of(G.set_piece_cost(piece, 1))
	var s5: Dictionary = _named_of(G.set_piece_cost(piece, 5))
	check(s1 == {"plc_rust_flats": 1} and s5 == {"tro_rust_flats": 6, "plc_rust_flats": 33, "mut_shambler": 54},
		"an Oven Mitts nozzle: 1 of Rust Flats' material at T1; to T5 in all 6 Colossus Rivets, 33 Baron's Rivets, 54 Knuckles")
	check(_named_of(G.step_cost("bloom", 4, "oven_mitts")) == {"tro_rust_flats": 1, "plc_rust_flats": 9, "mut_shambler": 18} and _named_of(G.step_cost("bloom", 5, "oven_mitts")) == {"tro_rust_flats": 5, "plc_rust_flats": 18, "mut_shambler": 27},
		"set steps: T4 asks 1, 9 and 18; T5 asks 5, 18 and 27")
	check(RecipeDB.set_home("hellmouth") == "neon_strip" and _named_of(G.step_cost("lance", 1, "hellmouth")) == {"plc_neon_strip": 1}, "Hellmouth has a home: the Neon Strip")
	G.set_blueprints.append(piece)
	check(G.craft_set_piece(piece).is_empty(), "with no Baron's Rivet the piece cannot be built")
	G.add_named("plc_rust_flats", 42, "test")
	G.add_named("tro_rust_flats", 8, "test")
	var sp: Dictionary = G.craft_set_piece(piece)
	check(not sp.is_empty() and G.item_tier(sp) == 1 and G.named_count("plc_rust_flats") == 41, "with one it is built, at T1")
	var sid: int = sp["uid"]
	for t in 4:
		G.forge_up(sid)
	check(G.item_tier(G.find_item(sid)) == 5 and G.named_count("plc_rust_flats") == 9 and G.named_count("tro_rust_flats") == 2 and G.named_count("mut_shambler") == 91 - 54,
		"raised to T5 a tier at a time: 33 Baron's Rivets, 6 Colossus Rivets and 54 Knuckles in all")
	check(not G.can_forge_up(G.find_item(sid)), "T5 is the top")
	# ---- a keystone is built
	var kc: Dictionary = G.keystone_cost("flashpoint")
	check(_named_of(kc) == {"tro@shield": 5, "plc@shield": 15, "mut_shambler": 45, RecipeDB.RARE: 1} and G.craft_cost("key_flashpoint") == kc,
		"Flashpoint: 5 Shield trophies, 15 Shield place materials, 45 Knuckles (an igniter) and 1 %s" % RecipeDB.RARE_NAME)
	check(not G.can_craft_keystone("flashpoint") and G.craft_keystone("flashpoint").is_empty(), "not without them")
	G.add_named("tro_glow_crater", 2, "test")
	G.add_named("tro_neon_strip", 3, "test")
	G.add_named("plc_static_fields", 15, "test")
	G.add_named("mut_shambler", 60, "test")
	G.add_named(RecipeDB.RARE, 3, "test")
	var key: Dictionary = G.craft_keystone("flashpoint")
	check(not key.is_empty() and ItemDB.part_def(key["base"]).get("keystone", "") == "flashpoint" and G.named_count("tro@shield") == 0 and G.named_count(RecipeDB.RARE) == 2,
		"trophies of any Shield bosses will do (2 and 3 of two of them)")
	# ---- a mutation is chosen
	noz["quality"] = 4
	noz["behavior"] = ""
	var mc: Dictionary = G.mutate_cost(noz, "fixated")
	check(_named_of(mc) == {"mut_hulk": 9} and float(mc.get("chem", 0.0)) > 0.0, "Fixated asks 9 Behemoth Tusks and Chemicals")
	check(not G.mutate(uid, "fixated"), "not without the Tusks")
	G.add_named("mut_hulk", 20, "test")
	check(G.mutate(uid, "fixated") and String(G.find_item(uid)["behavior"]) == "fixated" and G.named_count("mut_hulk") == 11, "with them the part takes the mutation named")
	check(not G.mutations_for(G.find_item(uid)).has("fixated") and G.mutations_for(G.find_item(uid)).size() == ItemDB.BEHAVIORS.size() - 1, "it can take any other next")
	# ---- a boss's mark
	G.equip(uid)
	var lo0: Dictionary = G.compute_loadout()
	var a0: float = float(lo0["tanks"][0]["mult_armor"])
	var h0: float = float(lo0["tanks"][0]["mult_health"])
	check(_named_of(G.boss_mark_cost(G.find_item(uid), "rust_flats")) == {"tro_rust_flats": 1, "plc_rust_flats": 3, "mut_shambler": 9}, "The Rust Colossus's mark on a nozzle: its trophy, 3 Baron's Rivets, 9 Knuckles")
	check(G.set_boss_mark(uid, "rust_flats") and String(G.find_item(uid)["bmark"]) == "rust_flats", "the mark is set into the part")
	var lo1: Dictionary = G.compute_loadout()
	check(is_equal_approx(float(lo1["tanks"][0]["mult_armor"]) / a0, 1.0 + 0.10 / (a0 / float(lo0["tanks"][0]["mult_armor"]))) or float(lo1["tanks"][0]["mult_armor"]) > a0 * 1.02,
		"an Armor boss's mark: the kit hits harder against armor (x%.2f to x%.2f)" % [a0, float(lo1["tanks"][0]["mult_armor"])])
	check(is_equal_approx(float(lo1["tanks"][0]["mult_health"]), h0), "and no harder against health")
	check(not G.can_boss_mark(key) and not G.can_boss_mark(G.find_item(uid), "rust_flats") and G.can_boss_mark(G.find_item(uid), "sewer_delta"), "a keystone takes no mark; a part takes another boss's in its place")
	G.equip(sid) if G.item_slot(G.find_item(sid)) != "nozzle" else null
	var line: Dictionary = G.craft_lane("gusher", 2)
	G.equip(line["uid"])
	line["bmark"] = "rust_flats"
	var lo2: Dictionary = G.compute_loadout()
	check(is_equal_approx(float(lo2["tanks"][0]["mult_armor"]), float(lo1["tanks"][0]["mult_armor"])), "the same boss's mark on two parts counts once")
	line["bmark"] = "outskirts"
	var lo3: Dictionary = G.compute_loadout()
	check(float(lo3["tanks"][0]["mult_health"]) > h0 and float(lo3["tanks"][0]["mult_armor"]) > float(lo1["tanks"][0]["mult_armor"]), "a Balanced boss's mark counts against all three (%s)" % RecipeDB.mark_text("outskirts"))
	check(G.worn_marks().size() == 2, "the kit wears two marks")
	# ---- a greater roll is set with Black Ichor
	var it: Dictionary = G.find_item(uid)
	if (it["affixes"] as Array).size() < 2:
		it["affixes"] = [{"id": "potent", "value": 0.02}, {"id": "sticky", "value": 0.02}]
		it["quality"] = 3
	it.erase("great")
	var cap0: float = G.affix_cap(it, 0)
	check(G.greater_cost() == {RecipeDB.RARE: 1} and G.can_set_greater(it, 0), "a greater roll costs 1 %s" % RecipeDB.RARE_NAME)
	check(G.set_greater(uid, 0) and G.is_great(it, 0) and is_equal_approx(float(it["affixes"][0]["value"]), snappedf(cap0 * Balance.GREAT_MULT, 0.001)) and G.named_count(RecipeDB.RARE) == 1,
		"it is set into the affix chosen, at x%s of its top roll" % String.num(Balance.GREAT_MULT, 2))
	check(G.set_greater(uid, 1) and G.is_great(it, 1) and not G.is_great(it, 0) and float(it["affixes"][0]["value"]) <= cap0 + 0.0005 and G.named_count(RecipeDB.RARE) == 0,
		"a second one moves it: the first affix falls back to its top roll")
	check(not G.set_greater(uid, 0), "with no %s left, nothing" % RecipeDB.RARE_NAME)
	check(not G.can_set_greater(key, 0), "a keystone takes no greater roll")
	# ---- scrapping returns half
	G.unequip("nozzle") if G.has_method("unequip") else null
	var rn: Dictionary = G.recipe_named(G.find_item(sid))
	check(rn == {"tro_rust_flats": 6, "plc_rust_flats": 33, "mut_shambler": 54}, "what went into the T5 set piece: 6, 33 and 54")
	var pl0: int = G.named_count("plc_rust_flats")
	var tr0: int = G.named_count("tro_rust_flats")
	var kn0: int = G.named_count("mut_shambler")
	G.find_item(sid).erase("locked")
	G.scrap(sid)
	check(G.find_item(sid).is_empty() and G.named_count("plc_rust_flats") == pl0 + 16 and G.named_count("tro_rust_flats") == tr0 + 3 and G.named_count("mut_shambler") == kn0 + 27,
		"scrapped, it gives half back: 16 Baron's Rivets, 3 Colossus Rivets, 27 Knuckles")
	var krn: Dictionary = G.recipe_named(key)
	var ktro := 0
	for k in krn:
		if String(k).begins_with("tro_"):
			ktro += int(krn[k])
	check(ktro == 5 and int(krn.get(RecipeDB.RARE, 0)) == 1 and int(krn.get("mut_shambler", 0)) == 45, "a keystone's trophies are counted shared round its theme's four bosses")
	check(G.cost_text({"cash": 5, "mut_hulk": 9, "tro@shield": 5, RecipeDB.RARE: 1}).contains("9 BEHEMOTH TUSK") and G.cost_text({"tro@shield": 5}).contains("5 SHIELD TROPHIES") and G.cost_text({RecipeDB.RARE: 1}).contains("1 BLACK ICHOR"),
		"a cost reads its materials by name (%s)" % G.cost_text({"mut_hulk": 9, "tro@shield": 5, RecipeDB.RARE: 1}))


## Compartment 3: a build's bill of materials, what it lacks and where that drops, and the plan the 8-Ball flies by.
func _bill() -> void:
	G.new_game()
	_rich()
	G.stats["best_threat"] = 30
	var ad: Dictionary = BuildAds.get_ad("oven_mitts_rad")
	var top: int = G.order_tier()
	var bill: Dictionary = G.ad_bill(ad)
	# five Oven Mitts pieces from nothing to the order's tier, the Feeding Frenzy keystone, and its mutations
	var per: Dictionary = {"tro": 0, "plc": 0}
	for t in range(1, top + 1):
		per["tro"] += int(RecipeDB.SET_STEP[t][0])
		per["plc"] += int(RecipeDB.SET_STEP[t][1])
	check(top == 5 and int(bill["tro_rust_flats"][0]) == 5 * per["tro"] and int(bill["plc_rust_flats"][0]) == 5 * per["plc"],
		"a new truck's Oven Mitts build asks %d Colossus Rivets and %d Baron's Rivets for its five pieces" % [5 * per["tro"], 5 * per["plc"]])
	var k_tro := int(RecipeDB.KEYSTONE[0]) + int(RecipeDB.KEYSTONE_T5_STEP[0])
	var k_plc := int(RecipeDB.KEYSTONE[1]) + int(RecipeDB.KEYSTONE_T5_STEP[1])
	check(int(bill["tro@health"][0]) == k_tro and int(bill["plc@health"][0]) == k_plc and int(bill[RecipeDB.RARE][0]) == 1 and String(bill["tro@health"][1]).contains("Point-Blank"),
		"and for the Point-Blank keystone (built at T4 + forged to T5) %d Health trophies, %d Health place materials and 1 %s" % [k_tro, k_plc, RecipeDB.RARE_NAME])
	var needs: Array = G.ad_needs(ad)
	var ids := needs.map(func(n): return String(n["id"]))
	check(needs.size() == bill.size() and ids.has("plc_rust_flats") and float(needs[0]["runs"]) >= float(needs[needs.size() - 1]["runs"]), "with nothing in the truck it lacks all of it, the scarcest first (%s)" % String(needs[0]["name"]))
	var pl: Dictionary = needs.filter(func(n): return String(n["id"]) == "plc_rust_flats")[0]
	check(pl["places"] == ["rust_flats"] and int(pl["short"]) == 5 * per["plc"] and String(pl["for"]).contains("Oven Mitts"), "Baron's Rivets come from Rust Flats, for the Oven Mitts pieces")
	# what the truck holds counts; a theme's mix takes what the single needs leave
	G.add_named("plc_rust_flats", 5 * per["plc"], "test")
	G.add_named("tro_sewer_delta", 3, "test")
	needs = G.ad_needs(ad)
	ids = needs.map(func(n): return String(n["id"]))
	var kt: Dictionary = needs.filter(func(n): return String(n["id"]) == "tro@health")[0]
	check(not ids.has("plc_rust_flats") and int(kt["have"]) == 3 and int(kt["short"]) == k_tro - 3,
		"what the truck holds is counted: no Baron's Rivets left to find, and %d Health trophies left of %d" % [k_tro - 3, k_tro])
	# the plan names the material and the place, and the 8-Ball flies there
	var plan: Array = G.ad_plan(ad)
	var mats: Array = plan.filter(func(st): return String(st["kind"]) == "material")
	check(mats.size() == needs.size() and not plan.any(func(st): return String(st["kind"]) in ["set", "lanes", "keystone"] and bool(st["farm"])), "the plan's runs are for materials; pieces, parts and the keystone are built")
	for d in WorldDB.DEST_ORDER:
		if not G.dest_unlocked(d):
			G.unlocked_dests.append(d) if "unlocked_dests" in G else null
	check(String(mats[0]["mat"]) == String(needs[0]["id"]) and String(mats[0]["text"]).contains(String(needs[0]["name"]).to_upper()) and String(mats[0]["text"]).contains(str(int(needs[0]["short"]))),
		"the first of them is the scarcest, with its count, what it is for and where (%s)" % String(mats[0]["text"]))
	# a piece owned at T3 leaves only the steps above it
	var piece := "oven_mitts_line"
	var it: Dictionary = G.make_item(piece, 3, [], "")
	it["tier"] = 3
	G.stash.append(it)
	var bill2: Dictionary = G.ad_bill(ad)
	var saved := int(bill["mut_skitter"][0]) - int(bill2["mut_skitter"][0])
	check(saved == int(RecipeDB.SET_STEP[3][2]) and int(bill["plc_rust_flats"][0]) - int(bill2["plc_rust_flats"][0]) == 6, "a piece owned at T3 takes its first three steps off the bill (9 Sinew, 6 Baron's Rivets)")
	# the 8-Ball builds the keystone when its materials are in
	G.grant_named(1000)
	G.set_eightball(true) if G.has_method("set_eightball") else null
	var cp: Array = G.eightball_craft_plan(ad)
	check(cp.any(func(s2): return String(s2["kind"]) == "key") and cp.any(func(s2): return String(s2["kind"]) == "raise" and int(s2["id"]) == int(it["uid"])), "the 8-Ball's plan builds the keystone and raises the T3 piece")
	var made: Array = G.craft_for_ad(ad)
	check(G.stash.any(func(x): return String(ItemDB.part_def(x["base"]).get("keystone", "")) == String(BuildAds.key_id(ad))) and G.item_tier(G.find_item(int(it["uid"]))) > 3,
		"CRAFT WHAT I CAN builds it and raises the piece (%d things)" % made.size())
	check(G.needs_by_place() is Dictionary, "the needs of every build on the list are kept by place")


func _five(coat: String, pick := "") -> Dictionary:
	G.cat_queue = [coat]
	return G.high_five(pick)


## Compartment 5: the cats. A trip brings named materials by the hour and no parts; a stray's gift is a material.
func _crew() -> void:
	G.new_game()
	_rich()
	# every lane can be built from the first day (Recipe Survey D5)
	var fresh: Array = G._starter_lanes()
	check(fresh.size() == ItemDB.ARCHETYPES.size() and ItemDB.ARCHETYPES.keys().all(func(l): return fresh.has(l)), "every lane is known from the start (%d)" % fresh.size())
	# how deep a cat holds: 3 a level of Crew Training, 34 at the top; Brave 3 more
	G.upgrades["crew"] = int(WorldDB.UPGRADES["crew"]["max"])
	var plain := {"trait": "", "coat": "long"}
	check(is_equal_approx(G.crew_hold(plain, "outskirts"), 34.0) and is_equal_approx(G.crew_hold({"trait": "brave", "coat": "long"}, "outskirts"), 37.0),
		"a cat holds threat 34 at the top of Crew Training, a Brave one 37 (%.0f, %.0f)" % [G.crew_hold(plain, "outskirts"), G.crew_hold({"trait": "brave", "coat": "long"}, "outskirts")])
	# a trip's haul: by the hour, the place's material and its mutants', no parts
	var r := RandomNumberGenerator.new()
	r.seed = 88
	var h: Dictionary = G.crew_haul("long", "rust_flats", 20, 2000, r, "", 8.0)
	var nm: Dictionary = h["named"]
	var muts := 0
	for k in nm:
		if String(k).begins_with("mut_"):
			muts += int(nm[k])
	check(not h.has("salvage"), "a cat brings no parts home")
	check(int(nm.get("plc_rust_flats", 0)) == 8 and muts == 24 and not nm.has("tro_rust_flats") and not nm.has(RecipeDB.RARE),
		"eight hours at Rust Flats: 8 Baron's Rivets and 24 mutant materials, no trophy, no Black Ichor (%s)" % str(nm))
	check(nm.keys().all(func(k): return not String(k).begins_with("mut_") or EnemyDB.TYPES.has(String(k).trim_prefix("mut_"))), "the mutant materials are of mutants that live there")
	# depth: twice from threat 30
	var deep: Dictionary = G.crew_named_rates("long", 30, 8.0)
	check(is_equal_approx(float(deep["place"]), 16.0) and is_equal_approx(float(deep["mutant"]), 48.0), "from threat 30 a trip brings twice as much")
	# coats and traits
	var blue: Dictionary = G.crew_named_rates("tuxedo", 20, 8.0)
	var red: Dictionary = G.crew_named_rates("red", 20, 8.0)
	var scr: Dictionary = G.crew_named_rates("long", 20, 8.0, "scrounger")
	var cin: Dictionary = G.crew_named_rates("eldritch", 20, 8.0)
	check(is_equal_approx(float(blue["place"]), 16.0) and is_equal_approx(float(red["mutant"]), 36.0), "a Blue cat brings twice the place's material, a Crimson one half again the mutant materials")
	check(is_equal_approx(float(scr["place"]), 12.0) and is_equal_approx(float(scr["mutant"]), 36.0), "a Scrounger brings half again of both")
	check(is_equal_approx(float(cin["trophy"]), 2.0) and is_equal_approx(float(G.crew_named_rates("long", 20, 8.0)["trophy"]), 0.0), "a hired Cinder cat brings a trophy about every four hours out; no other cat does")
	r.seed = 89
	var hc: Dictionary = G.crew_haul("eldritch", "rust_flats", 20, 2000, r, "", 8.0)
	check(int(hc["named"].get("tro_rust_flats", 0)) == 2, "its eight hours at Rust Flats: 2 of the Baron's trophy")
	# banking a haul
	var before: int = G.named_count("plc_rust_flats")
	var rep: Dictionary = G._bank_crew_haul(h, 20)
	check(G.named_count("plc_rust_flats") == before + 8 and int(rep["named"].get("plc_rust_flats", 0)) == 8 and (rep["kept"] as Array).is_empty(), "the haul's materials go to the truck and into the report")
	check(G.crew_report_text(rep).contains("8 %s" % RecipeDB.mat_name("plc_rust_flats")) and G.crew_report_brief(rep).contains("32 materials"), "the report names them (%s)" % G.crew_report_brief(rep))
	# a short trip: a fraction is a chance of one
	var got := 0
	for i in 200:
		r.seed = 1000 + i
		got += int(G.crew_haul("long", "rust_flats", 20, 100, r, "", 0.25)["named"].get("plc_rust_flats", 0))
	check(got > 25 and got < 80, "a quarter-hour trip brings the place's material about one time in four (%d of 200)" % got)

	# strays: no coat brings a part; each of the common coats brings its own mutant material
	G.stats["best_threat"] = 30
	G.destination = "sewer_delta"
	var kinds := {}
	for c in WorldDB.CATS:
		for pay in WorldDB.CATS[c]["pays"]:
			kinds[String(pay[0])] = true
	check(not kinds.has("part") and kinds.has("mutant") and kinds.has("place") and kinds.has("trophy"), "no coat's table has a part; mutant, place and trophy materials are in")
	var parts0: int = G.stash.size()
	var b0: int = G.named_count("mut_scrapper")
	var res := _five("short", "mutant")
	check(String(res.get("kind", "")) == "named" and String(res.get("id", "")) == "mut_scrapper" and G.named_count("mut_scrapper") == b0 + int(res["amount"]) and int(res["amount"]) >= 5,
		"a Tabby can bring Platehide Scute (%s)" % String(res.get("text", "")))
	b0 = G.named_count("plc_sewer_delta")
	res = _five("red", "place")
	check(String(res.get("id", "")) == "plc_sewer_delta" and G.named_count("plc_sewer_delta") == b0 + int(res["amount"]) and int(res["amount"]) >= 6,
		"a Crimson cat brings the material of the place set on the Map (%s)" % String(res.get("text", "")))
	b0 = G.named_count("tro_sewer_delta")
	res = _five("hoarder", "trophy")
	check(String(res.get("id", "")) == "tro_sewer_delta" and G.named_count("tro_sewer_delta") == b0 + int(res["amount"]) and int(res["amount"]) >= 1, "a Spirit cat can bring that place's trophy (%s)" % String(res.get("text", "")))
	# the Cinder cat's offer
	check(WorldDB.CAT_CHOICES == ["trophies", "exopile", "ichor"], "the Cinder cat offers five trophies, exotic material or Black Ichor")
	b0 = G.named_count("tro_sewer_delta")
	res = _five("eldritch", "trophies")
	check(G.named_count("tro_sewer_delta") == b0 + 5, "FIVE TROPHIES: five of the trophy of the place set on the Map (%s)" % String(res.get("text", "")))
	b0 = G.named_count(RecipeDB.RARE)
	res = _five("eldritch", "ichor")
	check(G.named_count(RecipeDB.RARE) == b0 + 1, "BLACK ICHOR: one")
	res = _five("eldritch", "exopile")
	check(String(res.get("kind", "")) == "exomat", "EXOTIC MATERIAL as before")
	check(G.stash.size() == parts0, "none of it put a part in the stash")
	check(G.cat_reward_name("short").contains("PLATEHIDE SCUTE") and G.cat_reward_name("red").contains("PLACE'S MATERIAL"), "a coat's label names what it brings (%s)" % G.cat_reward_name("short"))
	# a MATERIAL boost: more of the place's material on the next run brought home
	G.run_boosts = {"meat": 0, "salvage": 0}
	check(G.add_run_boost("salvage") and G.run_boosts_text().contains("+%d of the place's material" % Balance.CAT_BOOST_PLACE), "a boost a cat brings is for the place's material (%s)" % G.run_boosts_text())
	b0 = G.named_count("plc_sewer_delta")
	var result := {"extracted": true, "dest": "sewer_delta", "threat": 10, "kills": 5, "time": 60.0, "raw": {}, "mats": {}, "ingredients": {}, "named": {}}
	G.bank_run(result)
	check(G.named_count("plc_sewer_delta") >= b0 + Balance.CAT_BOOST_PLACE and int(G.run_boosts["salvage"]) == 0, "it is spent on the run you bring home: +%d Sewer Pearl" % Balance.CAT_BOOST_PLACE)


func _labels(n: Node) -> String:
	var out := PackedStringArray()
	for l in n.find_children("*", "Label", true, false):
		out.append((l as Label).text)
	for l in n.find_children("*", "RichTextLabel", true, false):
		out.append((l as RichTextLabel).get_parsed_text())
	return "\n".join(out)


## The rest of the release: the places levelled, an old save's first load, the Map's place panel, Grease Fire's
## splash on a flash kill.
func _rest() -> void:
	# the places levelled (Recipe Survey C1): every theme toughens about 15.7% a level
	var mean := {}
	for d in WorldDB.DEST_ORDER:
		var g: Dictionary = WorldDB.DESTINATIONS[d]["growth"]
		var th := String(WorldDB.DESTINATIONS[d]["theme"])
		mean[th] = exp((log(float(g["health"])) + log(float(g["armor"])) + log(float(g["shield"]))) / 3.0) - 1.0
	check(absf(float(mean["health"]) - float(mean["balanced"])) < 0.012 and absf(float(mean["armor"]) - float(mean["balanced"])) < 0.012 and absf(float(mean["shield"]) - float(mean["balanced"])) < 0.012,
		"the four themes toughen at about the same rate (health %.1f%%, armor %.1f%%, shield %.1f%%, balanced %.1f%% a level)" % [float(mean["health"]) * 100.0, float(mean["armor"]) * 100.0, float(mean["shield"]) * 100.0, float(mean["balanced"]) * 100.0])
	var hg: Dictionary = WorldDB.DESTINATIONS["sewer_delta"]["growth"]
	check(float(hg["health"]) > float(hg["armor"]) and float(hg["health"]) > float(hg["shield"]) and is_equal_approx(float(hg["health"]), 1.24), "and each keeps its lean (Sewer Delta: health x1.24)")
	check(Balance.FLASH_SPLASH == 1 and String(SetDB.SETS["grease"]["bonus"][4]["text"] if SetDB.SETS["grease"]["bonus"].has(4) else SetDB.SETS["grease"]["bonus"]["4"]["text"]).contains("blasts"), "Grease Fire's splash goes off on any kill, a flash kill too")

	# an old save's first load: the 8-Ball builds, and a note says what changed
	G.new_game()
	G.hire_eightball()
	G.autosave = true
	G.save_game()
	G.autosave = false
	var path := ProjectSettings.globalize_path(TEST_SAVE)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	d.erase("named")
	d["lane_blueprints"] = ["gusher"]
	d["loot_rules"] = {"mine": [], "more": [], "use": {}}      # (as a save from before v0.9.89 holds them)
	d["eightball"]["orders"].append({"kind": "hunt", "conds": [{"k": "tier", "v": [4]}], "count": 2})
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	check(G.load_notes.any(func(n): return String(n).contains("No part drops any more")) and G.load_notes.any(func(n): return String(n).contains("The loot filter is gone")),
		"a save from before: one note says no part drops, one that the loot filter and its rules are gone")
	check(G.lane_blueprints.size() == ItemDB.ARCHETYPES.size(), "and it knows every lane")
	check(not G.goals().any(func(g): return String(g.get("kind", "")) == "hunt") and not G.eightball.has("craft") and not G.eightball.has("stash_max"), "its part hunt is dropped, and the 8-Ball has no craft switch or stash stop")
	G.autosave = true
	G.save_game()
	G.autosave = false
	var d2: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	check(not d2.has("loot_rules") and not d2.has("loot_filter") and not d2.has("target_pick"), "and the save it writes holds no filter")
	G.load_game()
	check(not G.load_notes.any(func(n): return String(n).contains("No part drops any more") or String(n).contains("The loot filter is gone")), "neither note is said again")

	# the 8-Ball's A KEYSTONE instruction: it farms what the recipe lacks, then the hands build it; a part hunt is blocked
	G.new_game()
	_rich()
	for dd0 in WorldDB.DEST_ORDER:
		G.best_threat_at[dd0] = 30
	G.upgrades["engine"] = int(WorldDB.UPGRADES["engine"]["max"])
	for fc0 in WorldDB.FACTIONS:
		G.rep[fc0] = float(Balance.REP_LEVELS[Balance.REP_LEVELS.size() - 1])
	G.hire_eightball()
	check(G.add_goal({"kind": "key", "key": "flashpoint"}), "A KEYSTONE goes on the 8-Ball's list")
	var kg: Dictionary = G.goals()[0]
	var kp: Dictionary = G.goal_plan(kg)
	var shield_places: Array = WorldDB.DEST_ORDER.filter(func(x): return String(WorldDB.DESTINATIONS[x]["theme"]) == "shield")
	check(kp.has("dest") and String(kp.get("why", "")).contains("for the Flashpoint keystone") and (shield_places.has(String(kp["dest"])) or String(kp.get("why", "")).contains("Drudge Knuckle") or String(kp.get("why", "")).contains(RecipeDB.RARE_NAME)),
		"with nothing in the truck it flies for what the recipe lacks (%s, at %s)" % [String(kp.get("why", "")), String(kp.get("dest", ""))])
	G.grant_named(1000)
	kp = G.goal_plan(kg)
	check(String(kp.get("act", "")) == "key_craft", "with the materials in, the plan is to build it (%s)" % String(kp.get("why", "")))
	var said: String = G._goal_act(kp)
	check(said.begins_with("built ") and G.stash.any(func(x): return String(ItemDB.part_def(x["base"]).get("keystone", "")) == "flashpoint") and G.goal_done(kg) if G.has_method("goal_done") else G._owns_keystone("flashpoint"),
		"and the hands build it (%s)" % said)
	check(not G.add_goal({"kind": "hunt", "count": 3, "conds": [PartTests.cond("tier", [4])]}), "a part hunt is no longer an instruction")

	# the Map's place panel: what drops here, what the truck holds, what the builds on the list need from here
	G.new_game()
	_rich()
	for dd in WorldDB.DEST_ORDER:
		G.best_threat_at[dd] = 30
	G.upgrades["engine"] = int(WorldDB.UPGRADES["engine"]["max"])
	for fc in WorldDB.FACTIONS:
		G.rep[fc] = float(Balance.REP_LEVELS[Balance.REP_LEVELS.size() - 1])
	G.hire_eightball()
	var ad := BuildAds.get_ad("oven_mitts_rad")
	G.order_ad("oven_mitts_rad")
	G.add_named("plc_rust_flats", 7, "test")
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	for i in 3:
		await get_tree().process_frame
	hub.show_tab(hub.TAB_MAP)
	for i in 2:
		await get_tree().process_frame
	hub.map_tab._select(String(ad["dest"]))
	for i in 2:
		await get_tree().process_frame
	var text := _labels(hub.map_tab)
	var pm := RecipeDB.mat_name(RecipeDB.place_id(String(ad["dest"])))
	check(text.contains("ELITES DROP") and text.contains(pm.to_upper()) and text.contains("(YOU HOLD %d)" % G.named_count(RecipeDB.place_id(String(ad["dest"])))) and text.contains("THE BOSS DROPS")
		and text.contains(RecipeDB.mat_name(RecipeDB.trophy_id(String(ad["dest"]))).to_upper()),
		"the Map's place panel names the place's material, its trophy and what you hold (%s)" % pm)
	check(text.contains("NEEDED: ") and text.contains(pm.to_upper()), "and what the builds on the 8-Ball's list need from there")
	check(not text.contains("FEATURED TODAY") and not text.contains("SALVAGE IS T4 ONLY"), "the featured slot and the salvage lines are gone from it")
	hub.queue_free()
	for i in 2:
		await get_tree().process_frame
