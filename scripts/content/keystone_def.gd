@tool
class_name KeystoneDef
extends EffectMechanics
## One keystone, saved as res://content/keystones/<id>.tres: a rare T4 part
## for one slot that breaks one rule of the game, with a hard cost. Keystones
## only drop (from min_threat), never crafted. The part has the slot's T4
## baseline stats plus the lines and mechanics below. See CONTENT_GUIDE.md.
## NOTE: field defaults are part of the file format. Godot leaves values equal
## to the default out of .tres files, so changing a default below changes every
## content file that relied on it. Add new fields freely; don't change defaults.

## Saved in player saves (part id "key_<id>"). Empty = the file name.
@export var id: String = ""
@export var slot: String = "line"
@export var display_name: String = ""
## The rule it breaks, and what it costs, as players read them.
@export_multiline var rule: String = ""
@export_multiline var cost_text: String = ""
@export var feeds: PackedStringArray = PackedStringArray()
@export var art: String = ""
@export var hose_color: Color = Color(0.7, 0.1, 0.1)
## Lowest threat it drops at.
@export_range(0, 60) var min_threat: int = 15
## Drop weight among keystones.
@export_range(0.0, 10.0, 0.1) var weight: float = 1.0

@export_group("Numbers")
## Multiplies the slot's main stat.
@export_range(0.0, 3.0, 0.05) var primary_mult: float = 1.0
@export var stat_1: String = "none"
@export var amount_1: float = 0.0
@export var stat_2: String = "none"
@export var amount_2: float = 0.0


func _validate_property(p: Dictionary) -> void:
	if p["name"] in ["stat_1", "stat_2"]:
		p["hint"] = PROPERTY_HINT_ENUM
		p["hint_string"] = ",".join(PackedStringArray(["none"] + ItemDB.STATS.keys()))
	elif p["name"] == "slot":
		p["hint"] = PROPERTY_HINT_ENUM
		p["hint_string"] = ",".join(PackedStringArray(ItemDB.SLOTS + ["tankmod"]))


func lines() -> Array:
	var out := []
	for i in [1, 2]:
		var st: String = get("stat_%d" % i)
		var a: float = get("amount_%d" % i)
		if st != "none" and st != "" and a != 0.0:
			out.append({"stat": st, "amount": a, "step": 0.0, "benefit": false})
	return out
