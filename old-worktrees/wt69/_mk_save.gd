extends Node
## Makes a mid-game save with the code it runs in (old releases), for the v0.9.70 load check.
func _ready() -> void:
	var G := GameState
	G.save_path = "user://night_save.json"
	G.slot_base = "user://night_save.json"
	G.new_game()
	G.cash = 500000
	G.mats = {"scrap": 900.0, "bits": 900.0, "chem": 900.0}
	G.stats["best_threat"] = 12
	G.stats["runs"] = 20
	G.upgrades["workbench"] = 8
	var n := 0
	for spec in [["nozzle_fan_t3", 4, "backfire"], ["igniter_stoker_t3", 4, "spread"], ["line_gusher_t3", 3, "toxic"], ["pump_booster_t3", 3, "chill"], ["filter_distiller_t3", 4, "marked"],
			["shroud_vent_t3", 3, "overkill"], ["chassis_rack_t3", 4, "pent_up"], ["key_flashpoint", 4, "volatile"], ["exo_thermite_filter_2", 4, "fixated"], ["glacier_line", 2, ""]]:
		var it := G.make_item(String(spec[0]), int(spec[1]), [{"id": "potent", "value": 0.2}], String(spec[2]))
		G.stash.append(it)
		if n < 7:
			G.equip(it["uid"])
		n += 1
	for i in 6:
		G.craft("nozzle_fan_t2")
	G.order_ad("grease_napalm")
	G.save_game()
	print("SAVED ", ProjectSettings.globalize_path(G.save_path), " stash=", G.stash.size())
	get_tree().quit()
