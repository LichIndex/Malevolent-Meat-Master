@tool
class_name EffectDef
extends EffectMechanics
## One part effect, saved as res://content/effects/<id>.tres.
##   affix    : a number that rolls on parts (e.g. +12% burn duration),
##              optionally only for one fuel. Up to 3 per part, by quality.
##   behavior : a rare new mechanic, built from the Mechanics fields.
##              At most one per part.
## The inspector hides the fields that don't apply to the chosen kind.
## NOTE: field defaults are part of the file format. Godot leaves values equal
## to the default out of .tres files, so changing a default below changes every
## content file that relied on it. Add new fields freely; don't change defaults.

## Saved in player saves: don't rename it after players have the effect. Empty = the file name.
@export var id: String = ""
## Name shown in game, e.g. "Sticky".
@export var label: String = ""
## affix = rolls a number. behavior = a rare mechanic (one per part at most).
@export_enum("affix", "behavior") var kind: String = "affix":
	set(v):
		kind = v
		notify_property_list_changed()
## How often it rolls compared with the others of its kind. 1 = normal, 0 = never.
@export_range(0.0, 10.0, 0.1) var roll_weight: float = 1.0
## Lowest part quality it can roll on: 0 Junk, 1 Scavenged, 2 Tuned, 3 Mutated, 4 Malevolent.
@export_range(0, 4) var min_quality: int = 0

@export_group("Affix")
## The number this affix raises. See CONTENT_GUIDE.md for what each one does.
@export var stat: String = "burn_pct"
## Lowest roll before quality scaling. Percent stats use fractions (0.10 = 10%).
@export var roll_min: float = 0.05
## Highest roll before quality scaling. Use negative numbers for heat_pct (cooler).
@export var roll_max: float = 0.15
## Only boosts this fuel when it is fired. "all" = every fuel.
@export var fuel: String = "all"
## Optional text override, e.g. "Napalm: +%d%% burn duration". Use %d for percent stats, %.1f for regen. Empty = automatic.
@export var text_format: String = ""

@export_group("Behavior")
## What players read on the part.
@export_multiline var description: String = ""

const _AFFIX_ONLY := ["stat", "roll_min", "roll_max", "fuel", "text_format", "Affix"]
const _BEHAVIOR_ONLY := ["description", "Behavior", "Mechanics (0 = off)"]


func _validate_property(p: Dictionary) -> void:
	var n: String = p["name"]
	if n == "stat":
		p["hint"] = PROPERTY_HINT_ENUM
		p["hint_string"] = ",".join(PackedStringArray(ItemDB.STATS.keys()))
	elif n == "fuel":
		p["hint"] = PROPERTY_HINT_ENUM
		p["hint_string"] = ",".join(PackedStringArray(["all"] + FuelDB.ORDER))
	var hide := false
	if kind == "affix":
		hide = n in _BEHAVIOR_ONLY or EffectMechanics.MECHANICS.has(n)
	else:
		hide = n in _AFFIX_ONLY
	if hide:
		p["usage"] = PROPERTY_USAGE_NO_EDITOR if (int(p["usage"]) & PROPERTY_USAGE_STORAGE) else 0
