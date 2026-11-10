@tool
class_name TierTable
extends Resource
## Each gun slot's baseline numbers at T1, T2, T3, T4 and (v0.9.28) T5, saved as
## res://content/tiers.tres. Every archetype lane multiplies these, so a
## balance change to a whole tier is one edit here. T0 starters are in item_db.gd.
## NOTE: field defaults are part of the file format. Don't change defaults.

## v0.9.32: T5 is "T5+", the lab's stronger column (worth about one tier step, as T3 to T4 is)
@export var line_flow: PackedFloat32Array = PackedFloat32Array([12, 18, 27, 40, 60])
@export var nozzle_range: PackedFloat32Array = PackedFloat32Array([380, 395, 410, 425, 440])
@export var nozzle_cone: PackedFloat32Array = PackedFloat32Array([40, 42, 44, 46, 48])
@export var chassis_mounts: PackedInt32Array = PackedInt32Array([1, 2, 2, 3, 3])
@export var pump_pressure: PackedFloat32Array = PackedFloat32Array([0.12, 0.18, 0.25, 0.35, 0.55])
@export var igniter_burn: PackedFloat32Array = PackedFloat32Array([0.15, 0.20, 0.28, 0.38, 0.60])
@export var filter_potency: PackedFloat32Array = PackedFloat32Array([0.12, 0.18, 0.24, 0.32, 0.52])
@export var shroud_heat_cap: PackedFloat32Array = PackedFloat32Array([130, 150, 170, 200, 260])
@export var shroud_cool: PackedFloat32Array = PackedFloat32Array([32, 36, 42, 50, 70])
## Cash cost to craft a part of each tier.
@export var cost: PackedInt32Array = PackedInt32Array([450, 1200, 3200, 12000, 36000])

## v0.9.28: the top tier, and the step a table short of it takes past its last column (T5 = T4 x this).
const TOP := 5
const T5_STEP := 1.3


## A column of a table at tier index i (0-based), the last column x T5_STEP^k past the table's end.
static func _col(arr, i: int) -> float:
	var n: int = arr.size()
	if i < n:
		return float(arr[i])
	return float(arr[n - 1]) * pow(T5_STEP, i - n + 1)


## The baseline part entry for a slot at a tier (1-5), in the shape of ItemDB.PARTS.
func baseline(slot: String, tier: int) -> Dictionary:
	var i := clampi(tier, 1, TOP) - 1
	var d := {"slot": slot, "tier": i + 1, "cost": int(round(_col(cost, i) * (3.0 / T5_STEP if i >= cost.size() else 1.0)))}
	match slot:
		"line": d["flow"] = _col(line_flow, i)
		"nozzle":
			d["range"] = float(nozzle_range[i]) if i < nozzle_range.size() else float(nozzle_range[-1]) + 15.0 * (i - nozzle_range.size() + 1)
			d["cone"] = float(nozzle_cone[i]) if i < nozzle_cone.size() else float(nozzle_cone[-1]) + 2.0 * (i - nozzle_cone.size() + 1)
		"chassis": d["mounts"] = int(chassis_mounts[i]) if i < chassis_mounts.size() else int(chassis_mounts[-1])
		"pump": d["pressure"] = _col(pump_pressure, i)
		"igniter": d["burn_pct"] = _col(igniter_burn, i)
		"filter": d["potency_pct"] = _col(filter_potency, i)
		"shroud":
			d["heat_cap"] = _col(shroud_heat_cap, i)
			d["cool"] = _col(shroud_cool, i)
	return d
