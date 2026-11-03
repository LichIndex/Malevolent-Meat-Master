@tool
class_name ArchetypeDef
extends EffectMechanics
## One archetype lane of one gun slot, saved as res://content/archetypes/<id>.tres.
## A lane runs from T1 to T4: the tier table gives each slot's baseline stat per
## tier, and the lane multiplies it (primary_mult), adds up to four stat lines
## and can switch on mechanics. Lines 1-2 are the benefit (quality scales them),
## lines 3-4 the drawback (fixed). Adding a file adds a lane: no code needed.
## NOTE: field defaults are part of the file format. Godot leaves values equal
## to the default out of .tres files, so changing a default below changes every
## content file that relied on it. Add new fields freely; don't change defaults.

## Saved in player saves (part ids are "<slot>_<id>_t<tier>"). Empty = the file name.
@export var id: String = ""
## Which gun slot: line, nozzle, chassis, pump, igniter, filter, shroud, tankmod.
@export var slot: String = "line"
## Sort order within the slot (lists, the Workbench). The lowest is the lane
## every new game already has the blueprint for.
@export var order: int = 0
## Lane name shown in game, e.g. "Gusher".
@export var display_name: String = ""
## Builds this lane pulls toward (Brawler, Lancer, Furnace, Miser, Juggler...).
@export var feeds: PackedStringArray = PackedStringArray()
## One line on how it plays, e.g. "Big bore, big bursts".
@export var plays_like: String = ""
## The benefit and drawback lines on the part card.
@export_multiline var benefit: String = ""
@export_multiline var drawback: String = ""
## The part's name at T1, T2, T3 and T4.
@export var tier_names: PackedStringArray = PackedStringArray(["", "", "", ""])
## Sprite drawn on the pig (part_<slot>_*). Fuel lines draw a hose instead.
@export var art: String = ""
## Fuel line only: hose colour and width.
@export var hose_color: Color = Color(0.6, 0.6, 0.6)
@export_range(1.0, 10.0, 0.5) var hose_width: float = 4.0

@export_group("Numbers")
## Multiplies the slot's main stat (flow, range, pressure, burn, stack damage, heat cap, tank capacity).
@export_range(0.0, 3.0, 0.05) var primary_mult: float = 1.0
## Chassis only: fixes the mount count (0 = use the tier's baseline).
@export_range(0, 4) var mounts_set: int = 0
## Benefit line 1 (scaled by quality). "none" = no line.
@export var stat_1: String = "none"
@export var amount_1: float = 0.0
## Added per tier above T1.
@export var step_1: float = 0.0
## Benefit line 2 (scaled by quality).
@export var stat_2: String = "none"
@export var amount_2: float = 0.0
@export var step_2: float = 0.0
## Drawback line 1 (fixed).
@export var stat_3: String = "none"
@export var amount_3: float = 0.0
@export var step_3: float = 0.0
## Drawback line 2 (fixed).
@export var stat_4: String = "none"
@export var amount_4: float = 0.0
@export var step_4: float = 0.0


func _validate_property(p: Dictionary) -> void:
	if p["name"] in ["stat_1", "stat_2", "stat_3", "stat_4"]:
		p["hint"] = PROPERTY_HINT_ENUM
		p["hint_string"] = ",".join(PackedStringArray(["none"] + ItemDB.STATS.keys()))
	elif p["name"] == "slot":
		p["hint"] = PROPERTY_HINT_ENUM
		p["hint_string"] = ",".join(PackedStringArray(ItemDB.SLOTS + ["tankmod"]))


func lines() -> Array:
	var out := []
	for i in [1, 2, 3, 4]:
		var st: String = get("stat_%d" % i)
		var a: float = get("amount_%d" % i)
		if st != "none" and st != "" and (a != 0.0 or float(get("step_%d" % i)) != 0.0):
			out.append({"stat": st, "amount": a, "step": float(get("step_%d" % i)), "benefit": i <= 2})
	return out
