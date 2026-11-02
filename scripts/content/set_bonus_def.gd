@tool
class_name SetBonusDef
extends EffectMechanics
## One set bonus tier (2, 3 or 4 pieces worn). It can raise up to two stats,
## switch on mechanics, and (usually on the 4-piece bonus) transform the
## set's fuel: rename it, recolour it and change its heat.
## Stats and mechanics apply to the set's fuel only, or to every fuel when
## the set's fuel is "all".
## NOTE: field defaults are part of the file format. Godot leaves values equal
## to the default out of .tres files, so changing a default below changes every
## content file that relied on it. Add new fields freely; don't change defaults.

## What players read, e.g. "Napalm burns 20% longer".
@export_multiline var text: String = ""

@export_group("Stat bonuses")
## First stat to raise. "none" = no stat.
@export var stat_1: String = "none"
## Amount. Percent stats use fractions (0.20 = +20%).
@export var amount_1: float = 0.0
## Second stat to raise. "none" = no stat.
@export var stat_2: String = "none"
@export var amount_2: float = 0.0

@export_group("Fuel transformation")
## While this bonus is active the fuel is shown under this name, e.g. "Frost Napalm". Empty = no rename.
@export var transform_name: String = ""
## New colour for the flames and HUD. Leave fully transparent to keep the fuel's colour.
@export var transform_color: Color = Color(0, 0, 0, 0)
## Multiplies the fuel's heat per unit: 0 = runs cold, 1 = unchanged, 2 = twice as hot.
@export_range(0.0, 3.0, 0.05) var heat_mult: float = 1.0


func _validate_property(p: Dictionary) -> void:
	if p["name"] in ["stat_1", "stat_2"]:
		p["hint"] = PROPERTY_HINT_ENUM
		p["hint_string"] = ",".join(PackedStringArray(["none"] + ItemDB.STATS.keys()))


func stats() -> Dictionary:
	var s := {}
	if stat_1 != "none" and stat_1 != "" and amount_1 != 0.0:
		s[stat_1] = float(s.get(stat_1, 0.0)) + amount_1
	if stat_2 != "none" and stat_2 != "" and amount_2 != 0.0:
		s[stat_2] = float(s.get(stat_2, 0.0)) + amount_2
	return s


func has_transform() -> bool:
	return transform_name != "" or transform_color.a > 0.0 or not is_equal_approx(heat_mult, 1.0)
