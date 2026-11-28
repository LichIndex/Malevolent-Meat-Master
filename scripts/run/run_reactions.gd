class_name RunReactions
extends RefCounted
## Fuel reaction coordinator & HUD lookup for the 42-cell ordered two-fuel pair grid (`RunArchRules.PAIRS_42`).
## `OF_FUEL` maps each fuel to its base fire-shader signature (`FireSim`).

const OF_FUEL := {
	"fuel_lard": "spatter", "fuel_thermite": "breach", "fuel_ion": "jolt", "fuel_napalm": "burnoff",
	"fuel_hooch": "flashover", "fuel_rad": "fallout", "fuel_fryer": "hot_oil",
}

var run                              # RunController
var counts := {}                     # pair id -> times it went off this run


func _init(r) -> void:
	run = r


func on() -> bool:
	return Balance.TUNE_REACTIONS > 0.0


func fuel_of(key: int) -> String:
	var tanks: Array = run.lo["tanks"]
	return String(tanks[key].get("fuel", "")) if key >= 0 and key < tanks.size() else ""


## Stacks of tank `key` just landed on `e` (from a source that counts).
func landed(e: Enemy, key: int) -> void:
	if run.arch_rules != null:
		run.arch_rules.pair_landed(e, key)
