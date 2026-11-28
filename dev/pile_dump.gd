extends Node
## (dev) the overlap sweep: every ad's finished kit, its loadout with the caps on and with them lifted.
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var jobs: Array = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	ExoticDB.ensure()
	var lab = load("res://dev/balance_lab.gd").new()
	var caps := ["CAP_FLOW_PCT", "CAP_POTENCY_PCT", "CAP_COND_PCT", "CAP_BURN_PCT", "CAP_CAPACITY_PCT", "CAP_REGEN_PCT", "CAP_COOL_PCT", "CAP_HEAT_CAP_PCT", "CAP_RANGE_MULT", "CAP_CONE_DEG"]
	var out := []
	for j in jobs:
		lab._setup_state(j)
		var lo: Dictionary = GameState.compute_loadout()
		var keep := [Balance.CAP_FLOW_PCT, Balance.CAP_POTENCY_PCT, Balance.CAP_COND_PCT, Balance.CAP_BURN_PCT, Balance.CAP_CAPACITY_PCT, Balance.CAP_REGEN_PCT, Balance.CAP_COOL_PCT, Balance.CAP_HEAT_CAP_PCT, Balance.CAP_RANGE_MULT, Balance.CAP_CONE_DEG]
		Balance.CAP_FLOW_PCT = 999.0; Balance.CAP_POTENCY_PCT = 999.0; Balance.CAP_COND_PCT = 999.0; Balance.CAP_BURN_PCT = 999.0; Balance.CAP_CAPACITY_PCT = 999.0
		Balance.CAP_REGEN_PCT = 999.0; Balance.CAP_COOL_PCT = 999.0; Balance.CAP_HEAT_CAP_PCT = 999.0; Balance.CAP_RANGE_MULT = 999.0; Balance.CAP_CONE_DEG = 9999.0
		var raw: Dictionary = GameState.compute_loadout()
		Balance.CAP_FLOW_PCT = keep[0]; Balance.CAP_POTENCY_PCT = keep[1]; Balance.CAP_COND_PCT = keep[2]; Balance.CAP_BURN_PCT = keep[3]; Balance.CAP_CAPACITY_PCT = keep[4]
		Balance.CAP_REGEN_PCT = keep[5]; Balance.CAP_COOL_PCT = keep[6]; Balance.CAP_HEAT_CAP_PCT = keep[7]; Balance.CAP_RANGE_MULT = keep[8]; Balance.CAP_CONE_DEG = keep[9]
		var row := {"ad": j["ad"], "set": j["set"], "key": j["key"], "exo": j["exo"], "arch": j["arch"], "muts": j["muts"], "lanes": j["lanes"], "fuels": j["fuels"], "aff": j["aff"],
			"capped": lo["capped"], "beh": lo["behaviors"], "t5fx": lo["t5fx"], "flare": lo["flare"], "near_pct": lo["near_pct"], "near_range": lo["near_range"],
			"heat_cap": [lo["heat_cap"], raw["heat_cap"]], "cool": [lo["cool"], raw["cool"]], "cone": [lo["cone"], raw["cone"]], "range": [lo["range"], raw["range"]], "flow": [lo["flow"], raw["flow"]],
			"set_lines": lo["set_lines"], "exotic_lines": lo["exotic_lines"], "tanks": []}
		for i in lo["tanks"].size():
			var a: Dictionary = lo["tanks"][i]
			var b: Dictionary = raw["tanks"][i]
			var fd: Dictionary = FuelDB.FUELS[a["fuel"]]
			row["tanks"].append({"fuel": a["fuel"], "dmg": [a["dmg"], b["dmg"], fd["dmg"]], "burn": [a["burn"], b["burn"], Balance.BASE_BURN_DURATION * float(fd["burn"])],
				"capacity": [a["capacity"], b["capacity"]], "regen": [a["regen"], b["regen"]], "heat": [a["heat"], float(fd["heat"]) * Balance.HEAT_PER_UNIT_SCALE], "swap": a["swap_time"],
				"hot": [a["hot_pct"], b["hot_pct"]], "far": [a["far_pct"], b["far_pct"]], "elite": [a["elite_pct"], b["elite_pct"]], "close": [a["close_pct"], b["close_pct"]],
				"mult": [a["mult_health"], a["mult_shield"], a["mult_armor"]], "react": a["react"], "beh": a["behaviors"]})
		row["prim"] = {}
		for slot in ItemDB.SLOTS:
			var it: Dictionary = GameState.find_item(int(GameState.equipped.get(slot, 0)))
			var arch: Dictionary = GameState.item_archetype(it)
			var affs := {}
			for af in it.get("affixes", []):
				affs[af["id"]] = float(af["value"]) * GameState.temper_mult(it) * Balance.AFFIX_SCALE
			row["prim"][slot] = {"base": it.get("base", ""), "primary": GameState.item_primary(it), "pmult": float(arch.get("primary_mult", 1.0)), "lane": arch.get("name", ""), "aff": affs, "beh": it.get("behavior", ""), "temper": GameState.temper_mult(it)}
		out.append(row)
	var fh := FileAccess.open(args[1], FileAccess.WRITE)
	fh.store_string(JSON.stringify(out))
	fh.close()
	get_tree().quit()
