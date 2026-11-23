extends Node
## Content pipeline test: the shipped effects and sets load cleanly, the
## validator catches broken files, the inspector shows the right fields, and
## a brand-new effect and set written to disk show up in the game.
##   godot --headless --path . res://tests/content_test.tscn

var fails := 0
var passes := 0
const TMP_EFFECT := "res://content/effects/zz_test_frostbite.tres"
const TMP_BEHAVIOR := "res://content/effects/zz_test_lightning.tres"
const TMP_SET := "res://content/sets/zz_test_butcher.tres"


func check(cond: bool, msg: String) -> void:
	if cond:
		passes += 1
	else:
		fails += 1
	print(("PASS " if cond else "FAIL ") + msg)


func _ready() -> void:
	GameState.save_path = "user://test_save.json"
	GameState.new_game()
	GameState.rng.seed = 99
	var C = Content

	# ------------------------------------------------------------------ shipped content
	print(C.report())
	check(C.problems.is_empty(), "shipped content has no problems")
	check(ItemDB.AFFIXES.size() == 8 and ItemDB.BEHAVIORS.size() == 16, "8 affixes + 16 behaviors loaded (v0.9.24: six affixes retired; v0.9.70: seven mutations added)")
	check(SetDB.SETS.size() == 18 and SetDB.PIECES.size() == 126, "18 sets + 126 pieces loaded (v0.9.39: eight outside the styles; v0.9.24: five retired; v0.6.10: a piece for every slot)")
	var st: Dictionary = ItemDB.AFFIXES["sticky"]
	check(is_equal_approx(st["min"], 0.06) and is_equal_approx(st["max"], 0.15) and st["fmt"] == "+%d%% burn duration", "sticky matches the table (v0.9.34: half of v0.9.24's)")
	check(not ItemDB.AFFIXES.has("greasy") and ItemDB.AFFIXES.has("potent") and not ItemDB.AFFIXES["potent"].has("fuel"), "greasy is gone (v0.9.24); potent works on every fuel")
	check(not ItemDB.AFFIXES["sticky"].has("fuel"), "sticky applies to every fuel")
	check(is_equal_approx(float(ItemDB.BEHAVIORS["volatile"]["mechanics"]["explode_pct"]), 0.3) and not ItemDB.BEHAVIORS["volatile"]["mechanics"].has("explode_stacks"), "volatile explodes for 30% of max health (v0.9.9: 10%; v0.9.88: 30%)")
	check(int(ItemDB.BEHAVIORS["spread"]["mechanics"]["spread_targets"]) == 2, "spread jumps to 2 mutants")
	check(int(ItemDB.BEHAVIORS["spread"]["min_quality"]) == 3, "behaviors need Mutated quality")
	var grease: Dictionary = SetDB.SETS["grease"]
	check(int(grease["bonus"][4]["mechanics"]["explode_stacks"]) == 6 and is_equal_approx(grease["bonus"][4]["mechanics"]["explode_radius"], 120.0), "GREASE FIRE (the 4-piece): 6 stacks, radius 120 (v0.9.24; 2 and 60 before)")
	check(not grease["bonus"][4].has("transform") and ExoticDB.get_exotic("exo_lard_igniter_3")["bonus"]["transform"]["name"] == "Grease Bomb", "Grease Bomb moved from the set to the lard rank III igniter (v0.7.8)")
	check(SetDB.SETS["hellmouth"]["bonus"][4]["mechanics"].has("endless_burn") and SetDB.SETS["hellmouth"]["rare"], "Hellmouth 4-piece = endless burn, rare")
	check(SetDB.SETS["glacier"]["dest"] == "sewer_delta" and SetDB.SETS["hellmouth"]["dest"] == "", "set homes come from the set files")
	var gl: Dictionary = SetDB.PIECES["glacier_line"]
	check(is_equal_approx(gl["flow"], 14.0) and gl["hose"] == "9fe8ff" and gl["set"] == "glacier", "glacier line keeps flow 14 and its hose colour")
	check(SetDB.sets_at("smelter_pits") == ["boiler_room", "hot_plate"] and SetDB.sets_at("rust_flats") == ["oven_mitts", "boiler_room"] and SetDB.rare_sets() == ["hellmouth"], "sets_at / rare_sets (v0.9.24: the Foundry Rig is retired, the Boiler Room drops at the Rust Flats too)")
	check(SetDB.retired_piece("foundry_cradle") == "boiler_room_chassis" and SetDB.retired_piece("pit_boss_pump") == "grease_pump" and SetDB.retired_piece("grease_pump") == "", "a retired set's piece maps to its survivor's piece of the slot")
	for pid in SetDB.PIECES:
		var pl := String(SetDB.PIECES[pid].get("lane", ""))
		if not ItemDB.ARCHETYPES.has(pl) or ItemDB.ARCHETYPES[pl]["slot"] != SetDB.PIECES[pid]["slot"]:
			check(false, "every set piece has a fixed lane of its slot (%s: '%s')" % [pid, pl])
			break
	check(SetDB.PIECES["bandolier_chassis"]["lane"] == "carousel", "set piece lanes are fixed (the Bandolier harness is a Carousel)")

	# ------------------------------------------------------------------ validator catches mistakes
	C.problems = PackedStringArray()
	var bad := EffectDef.new()
	bad.id = "Bad Id!"
	check(C.effect_entry(bad, "res://x/bad.tres").is_empty() and C.problems.size() == 1, "rejects an id with spaces/capitals")
	var bad2 := EffectDef.new()
	bad2.stat = "nonsense"
	check(C.effect_entry(bad2, "res://x/bad2.tres").is_empty(), "rejects an unknown stat")
	var bad3 := EffectDef.new()
	bad3.stat = "flow_pct"
	bad3.fuel = "fuel_ion"
	check(C.effect_entry(bad3, "res://x/bad3.tres").is_empty(), "rejects per-fuel flow (it can't work)")
	var bad4 := EffectDef.new()
	bad4.kind = "behavior"
	check(C.effect_entry(bad4, "res://x/bad4.tres").is_empty(), "rejects a behavior with no mechanics")
	var fmt := EffectDef.new()
	fmt.text_format = "broken text with no number"
	var fe: Dictionary = C.effect_entry(fmt, "res://x/fmt.tres")
	check(not fe.is_empty() and fe["fmt"] == ItemDB.STATS["burn_pct"]["fmt"], "a bad text_format falls back to automatic text")
	var swapped := EffectDef.new()
	swapped.roll_min = 0.3
	swapped.roll_max = 0.1
	var se: Dictionary = C.effect_entry(swapped, "res://x/swap.tres")
	check(se["min"] < se["max"], "roll_min/roll_max get swapped when reversed")
	var thin := SetDef.new()
	thin.id = "thin"
	var p1 := SetPieceDef.new()
	p1.display_name = "Thin Line"
	var p2 := SetPieceDef.new()
	p2.display_name = "Other Line"
	thin.pieces = [p1, p2]
	C.problems = PackedStringArray()
	var te: Dictionary = C.set_entry(thin, "res://x/thin.tres", {}, {})
	var joined := "\n".join(C.problems)
	check(not te.is_empty() and te["pieces"] == ["thin_thin_line", "thin_other_line"], "piece ids default to <set>_<name>")
	check(joined.contains("share the line slot") and joined.contains("4-piece bonus can never activate") and joined.contains("no 2-piece bonus"),
		"warns about shared slots, missing 4-piece reach and missing bonuses")

	# ------------------------------------------------------------------ inspector shows the right fields
	var e := EffectDef.new()
	check(_visible(e, "stat") and not _visible(e, "chill") and not _visible(e, "description"), "affix shows affix fields, hides mechanics")
	check(_hint(e, "stat").contains("burn_pct") and _hint(e, "fuel").begins_with("all,fuel_lard"), "stat and fuel are dropdowns")
	e.kind = "behavior"
	check(not _visible(e, "stat") and _visible(e, "chill") and _visible(e, "description"), "behavior shows mechanics, hides affix fields")
	var p := SetPieceDef.new()
	p.slot = "nozzle"
	check(_visible(p, "reach") and _visible(p, "art") and not _visible(p, "flow") and _hint(p, "art").contains("part_nozzle_fan"), "nozzle piece shows cone/reach/art only")
	p.slot = "line"
	check(_visible(p, "flow") and _visible(p, "hose_color") and not _visible(p, "art"), "line piece shows flow and hose")
	var s := SetDef.new()
	check(_hint(s, "drops_at").contains("rust_flats") and _hint(s, "fuel").contains("fuel_napalm"), "set fuel/home are dropdowns")

	# ------------------------------------------------------------------ a new effect + set on disk
	var nf := EffectDef.new()
	nf.label = "Frostbitten"
	nf.stat = "mult_armor_pct"
	nf.fuel = "fuel_napalm"
	nf.roll_min = 0.3
	nf.roll_max = 0.5
	nf.roll_weight = 1000.0
	ResourceSaver.save(nf, TMP_EFFECT)
	var nb := EffectDef.new()
	nb.label = "Ball Lightning"
	nb.kind = "behavior"
	nb.min_quality = 0
	nb.roll_weight = 1000.0
	nb.chain = 3
	nb.description = "Every hit arcs to 3 more mutants."
	ResourceSaver.save(nb, TMP_BEHAVIOR)
	var ns := SetDef.new()
	ns.display_name = "Butcher's Kit"
	ns.color = Color("ff66aa")
	ns.fuel = "fuel_lard"
	ns.drops_at = "outskirts"
	var slots := ["line", "nozzle", "igniter", "filter"]
	var pieces: Array[SetPieceDef] = []
	for sl in slots:
		var sp := SetPieceDef.new()
		sp.display_name = "Butcher " + sl.capitalize()
		sp.slot = sl
		if sl != "line":
			sp.art = SetPieceDef.art_choices(sl)[0]
		pieces.append(sp)
	ns.pieces = pieces
	for tier in [2, 3, 4]:
		var bd := SetBonusDef.new()
		bd.text = "tier %d" % tier
		bd.stat_1 = "potency_pct"
		bd.amount_1 = 0.1
		if tier == 4:
			bd.transform_name = "Butcher's Lard"
			bd.transform_color = Color("ff66aa")
			bd.heat_mult = 0.5
			bd.explode_stacks = 20
			bd.explode_radius = 150.0
		ns.set("bonus_%d" % tier, bd)
	ResourceSaver.save(ns, TMP_SET)
	C.load_all()
	check(C.problems.is_empty(), "new content files load with no problems (%s)" % "; ".join(C.problems))
	check(ItemDB.AFFIXES.has("zz_test_frostbite") and ItemDB.AFFIXES["zz_test_frostbite"]["fmt"] == "Swamp Napalm: +%d%% vs armor", "new affix: id from file name, automatic fuel text")
	check(ItemDB.BEHAVIORS.has("zz_test_lightning"), "new behavior loaded")
	check(SetDB.SETS.has("zz_test_butcher") and SetDB.PIECES.has("zz_test_butcher_butcher_nozzle"), "new set + pieces loaded")
	var rolled := GameState.roll_affixes(4)
	check(rolled.size() == 3 and rolled[0]["id"] == "zz_test_frostbite", "roll weight makes the new affix dominate")
	var picks := {}
	for i in 40:
		picks[GameState.roll_behavior(0, 1.0)] = true
	check(picks.has("zz_test_lightning") and not picks.has("spread"), "min_quality 0 lets it roll on low parts; built-ins stay Mutated+")
	# equip the new behavior and the full new set
	var it := GameState.make_item("line_gusher_t1", 2, [], "zz_test_lightning")
	GameState.stash.append(it)
	GameState.equip(it["uid"])
	check(int(GameState.compute_loadout()["tanks"][0]["behaviors"].get("chain", 0)) == 3, "equipped behavior gives its mechanics to the fuel")
	# (v0.9.24: a set piece has a fixed lane, so the lanes' heat lines apply too; the transform is checked
	# against the same kit one piece short)
	var last_uid := 0
	var n_on := 0
	for pid in SetDB.SETS["zz_test_butcher"]["pieces"]:
		var sp_it := GameState.make_item(pid, 2, [])
		GameState.stash.append(sp_it)
		if n_on < 4:
			if n_on == 3:
				last_uid = int(sp_it["uid"])
			else:
				GameState.equip(sp_it["uid"])
			n_on += 1
	var lo3 := GameState.compute_loadout()
	GameState.equip(last_uid)
	var lo := GameState.compute_loadout()
	var lard: Dictionary = lo["tanks"][0]
	check(lard["name"] == "Butcher's Lard" and lard["heat"] < float(lo3["tanks"][0]["heat"]) * 0.8, "4-piece transform renames lard and cuts its heat (x%.2f against three pieces)" % (float(lard["heat"]) / float(lo3["tanks"][0]["heat"])))
	check(int(lard["behaviors"]["explode_stacks"]) == 20 and int(lard["behaviors"].get("chain", 0)) == 0, "set mechanics apply; the line's behavior left with the line")
	var homes := {}
	for i in 60:
		var drop := GameState.random_set_piece("outskirts", 3.0)
		homes[GameState.item_set(drop)] = int(homes.get(GameState.item_set(drop), 0)) + 1
	check(int(homes.get("zz_test_butcher", 0)) > 10, "the new set drops at its home destination (%s)" % str(homes))
	# a save holding the new content survives a reload, and loses it cleanly once the files are gone
	GameState.save_game()
	DirAccess.remove_absolute(TMP_EFFECT)
	DirAccess.remove_absolute(TMP_BEHAVIOR)
	DirAccess.remove_absolute(TMP_SET)
	C.load_all()
	check(GameState.load_game(), "save still loads after the new content is deleted")
	var survivors := 0
	for x in GameState.stash:
		if String(x["base"]).begins_with("zz_test_butcher"):
			survivors += 1
	check(survivors == 0 and C.problems.is_empty(), "pieces of a deleted set are dropped from the save, content clean again")

	print("\n%d passed, %d failed" % [passes, fails])
	get_tree().quit(1 if fails > 0 else 0)


## lard's heat per unit before the gun's flow curve (v0.6.10: times GameState.heat_curve(flow))
func _base_heat() -> float:
	var fd: Dictionary = FuelDB.FUELS["fuel_lard"]
	return float(fd["heat"]) * Balance.HEAT_PER_UNIT_SCALE


func _prop(o: Object, n: String) -> Dictionary:
	for p in o.get_property_list():
		if p["name"] == n:
			return p
	return {}


func _visible(o: Object, n: String) -> bool:
	return (int(_prop(o, n).get("usage", 0)) & PROPERTY_USAGE_EDITOR) != 0


func _hint(o: Object, n: String) -> String:
	return String(_prop(o, n).get("hint_string", ""))
