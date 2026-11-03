extends Node
## Quick v0.4 sanity check: content report, a lane loadout's numbers.
##   godot --headless --path . -s res://dev/checks/v04_check.gd

func _ready() -> void:
	var content = Content
	print(content.report())
	var gs = GameState
	gs.save_path = "user://v04_check.json"
	gs.new_game()
	print("starter loadout flow=%.1f cone=%.1f range=%.1f heat_cap=%.1f" % [gs.compute_loadout()["flow"], gs.compute_loadout()["cone"], gs.compute_loadout()["range"], gs.compute_loadout()["heat_cap"]])
	for base in ["line_gusher_t3", "nozzle_bloom_t3", "chassis_rack_t3", "pump_booster_t3", "igniter_flash_t3", "filter_distiller_t3", "shroud_vent_t3"]:
		var it = gs.make_item(base, 3, [])
		gs.stash.append(it)
		gs.equip(it["uid"])
	var lo: Dictionary = gs.compute_loadout()
	print("lane loadout flow=%.1f cone=%.1f range=%.1f heat_cap=%.1f cool=%.1f mounts=%d lanes=%s" % [lo["flow"], lo["cone"], lo["range"], lo["heat_cap"], lo["cool"], gs.mount_count(), str(lo["lanes"])])
	var p0: Dictionary = lo["tanks"][0]
	print("tank0 dmg=%.2f burn=%.2f heat=%.2f cap=%.0f regen=%.1f swap=%.2f beh=%s" % [p0["dmg"], p0["burn"], p0["heat"], p0["capacity"], p0["regen"], p0["swap_time"], str(p0["behaviors"])])
	_more(gs)
	get_tree().quit()


func _more(gs) -> void:
	var i: int = gs.save_loadout("Test rig", "a note")
	print("loadout tag: ", gs.loadout_tag(gs.loadouts[i]), " missing=", gs.loadout_missing(i))
	var code: String = gs.build_code()
	print("code len ", code.length(), " wishlist rows ", gs.wishlist(code).size())
	var it = gs.make_item("filter_catalyst_t2", 3, [{"id": "potent", "value": 0.1}, {"id": "sticky", "value": 0.1}])
	gs.stash.append(it)
	print("rung costs: ", gs.reroll_affix_cost(it, 0), " | ", gs.optimize_cost(it, 1), " | mutate ", gs.mutate_cost(it))
	gs.cash = 100000
	for m in gs.mats:
		gs.mats[m] = 10000.0
	gs.shards = 1000
	gs.mutagen = 20
	print("reroll ok ", gs.reroll_affix(it["uid"], 0), " -> 2nd affix cost ", gs.reroll_affix_cost(it, 1))
	print("optimize ok ", gs.optimize(it["uid"], 1), " value ", it["affixes"][1])
	print("mutate ok ", gs.mutate(it["uid"]), " behavior ", it["behavior"])
	print("salvage tiers t2 ", gs.salvage_tiers(2.0), " t10 ", gs.salvage_tiers(10.0), " t30 ", gs.salvage_tiers(30.0))
	var k = gs.random_keystone(20)
	print("keystone ", gs.item_name(k), " arch ", gs.item_archetype(k).get("name", ""))
	var sp = gs.random_set_piece("outskirts", 20.0)
	print("set piece ", gs.item_name(sp), " lane ", gs.item_lane(sp), " tier ", gs.item_tier(sp), " primary ", gs.item_primary(sp))
	print("gauntlet ", gs.gauntlet_week())
	print("featured ", gs.featured_slot("outskirts"))
