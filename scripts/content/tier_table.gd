@tool
class_name TierTable
extends Resource
## Each gun slot's baseline numbers at T1, T2, T3 and T4, saved as
## res://content/tiers.tres. Every archetype lane multiplies these, so a
## balance change to a whole tier is one edit here. T0 starters are in item_db.gd.
## NOTE: field defaults are part of the file format. Don't change defaults.

@export var line_flow: PackedFloat32Array = PackedFloat32Array([12, 18, 27, 40])
@export var nozzle_range: PackedFloat32Array = PackedFloat32Array([380, 395, 410, 425])
@export var nozzle_cone: PackedFloat32Array = PackedFloat32Array([40, 42, 44, 46])
@export var chassis_mounts: PackedInt32Array = PackedInt32Array([1, 2, 2, 3])
@export var pump_pressure: PackedFloat32Array = PackedFloat32Array([0.12, 0.18, 0.25, 0.35])
@export var igniter_burn: PackedFloat32Array = PackedFloat32Array([0.15, 0.20, 0.28, 0.38])
@export var filter_potency: PackedFloat32Array = PackedFloat32Array([0.12, 0.18, 0.24, 0.32])
@export var shroud_heat_cap: PackedFloat32Array = PackedFloat32Array([130, 150, 170, 200])
@export var shroud_cool: PackedFloat32Array = PackedFloat32Array([32, 36, 42, 50])
@export var tankmod_capacity: PackedFloat32Array = PackedFloat32Array([0.30, 0.60, 1.00, 1.60])
## Cash cost to craft a part of each tier.
@export var cost: PackedInt32Array = PackedInt32Array([450, 1200, 3200, 12000])


## The baseline part entry for a slot at a tier (1-4), in the shape of ItemDB.PARTS.
func baseline(slot: String, tier: int) -> Dictionary:
	var i := clampi(tier, 1, 4) - 1
	var d := {"slot": slot, "tier": i + 1, "cost": int(cost[i])}
	match slot:
		"line": d["flow"] = float(line_flow[i])
		"nozzle":
			d["range"] = float(nozzle_range[i])
			d["cone"] = float(nozzle_cone[i])
		"chassis": d["mounts"] = int(chassis_mounts[i])
		"pump": d["pressure"] = float(pump_pressure[i])
		"igniter": d["burn_pct"] = float(igniter_burn[i])
		"filter": d["potency_pct"] = float(filter_potency[i])
		"shroud":
			d["heat_cap"] = float(shroud_heat_cap[i])
			d["cool"] = float(shroud_cool[i])
		"tankmod": d["capacity_pct"] = float(tankmod_capacity[i])
	return d
