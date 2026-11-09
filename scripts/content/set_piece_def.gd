@tool
class_name SetPieceDef
extends Resource
## One set piece: a flamethrower part for one slot that belongs to a set.
## The inspector only shows the stat fields that matter for the chosen slot.
## NOTE: field defaults are part of the file format. Godot leaves values equal
## to the default out of .tres files, so changing a default below changes every
## content file that relied on it. Add new fields freely; don't change defaults.

## Saved in player saves: don't rename it after players own the piece. Empty = "<set id>_<name>".
@export var id: String = ""
## Name shown in game, e.g. "Glacier Bell".
@export var display_name: String = ""
## Which flamethrower slot this piece fills.
@export var slot: String = "line":
	set(v):
		slot = v
		notify_property_list_changed()
## Flavour text shown on the part.
@export_multiline var description: String = ""
## Cash cost to craft the piece once its blueprint is owned.
@export_range(0, 100000, 50) var cost: int = 1000
## 0-4. Sets the material cost (1/6/15/35/80) and how deep salvage it can appear in.
@export_range(0, 4) var tier: int = 2
## v0.9.24: the lane the piece is (fixed per piece; it used to roll a random lane of its slot). "" = the
## slot's first lane.
@export var lane: String = ""
## v0.4: when on, the piece's numbers come from the tier table at the tier it
## dropped (or was crafted) at, and the piece rolls a random archetype lane of
## its slot. Turn off to use the stats below exactly as written.
@export var scales_with_tier: bool = true

@export_group("Stats")
## Fuel line: fuel units per second (starter hose 8, best line 40).
@export var flow: float = 14.0
## Nozzle: cone width in degrees (12 narrow to 90 wide).
@export var cone: float = 30.0
## Nozzle: reach in pixels (wide cones should reach less far).
@export var reach: float = 470.0
## Tank chassis: tank mounts, 1-3.
@export_range(1, 3) var mounts: int = 2
## Pump: extra flow as a fraction (0.15 = +15%).
@export var pressure: float = 0.15
## Igniter: extra burn duration as a fraction (0.18 = +18%).
@export var burn_pct: float = 0.18
## Filter: extra stack damage as a fraction (0.14 = +14%).
@export var potency_pct: float = 0.14
## Shroud & grip: heat capacity (starter 100).
@export var heat_cap: float = 150.0
## Shroud & grip: heat shed per second (starter 25).
@export var cool: float = 36.0

@export_group("Look")
## Sprite drawn on the pig (tinted with the set colour). Lines are drawn as a hose instead.
@export var art: String = ""
## Fuel line only: hose colour.
@export var hose_color: Color = Color(1, 1, 1)
## Fuel line only: hose thickness in pixels.
@export_range(1.0, 10.0, 0.5) var hose_width: float = 4.0

const SLOT_FIELDS := {
	"line": ["flow", "hose_color", "hose_width"],
	"nozzle": ["cone", "reach", "art"],
	"chassis": ["mounts", "art"],
	"pump": ["pressure", "art"],
	"igniter": ["burn_pct", "art"],
	"filter": ["potency_pct", "art"],
	"shroud": ["heat_cap", "cool", "art"],
}
const _ALL_FIELDS := ["flow", "cone", "reach", "mounts", "pressure", "burn_pct", "potency_pct", "heat_cap", "cool", "art", "hose_color", "hose_width"]


func _validate_property(p: Dictionary) -> void:
	var n: String = p["name"]
	if n == "slot":
		p["hint"] = PROPERTY_HINT_ENUM
		p["hint_string"] = ",".join(PackedStringArray(ItemDB.SLOTS))
	elif n == "art":
		p["hint"] = PROPERTY_HINT_ENUM
		p["hint_string"] = ",".join(PackedStringArray(art_choices(slot)))
	if n in _ALL_FIELDS and not (n in SLOT_FIELDS.get(slot, [])):
		p["usage"] = PROPERTY_USAGE_NO_EDITOR


## Part sprites from the art manifest that fit a slot (part_<slot>_*).
static func art_choices(for_slot: String) -> Array:
	var out := []
	var sprites: Dictionary = preload("res://data/art_manifest.gd").SPRITES
	for sprite_id in sprites:
		if String(sprite_id).begins_with("part_" + for_slot + "_"):
			out.append(sprite_id)
	out.sort()
	return out


## The piece in the same shape as ItemDB.PARTS entries.
func to_part(set_id: String) -> Dictionary:
	var d := {"slot": slot, "set": set_id, "name": display_name, "cost": cost, "tier": tier, "desc": description,
			"scales": scales_with_tier, "lane": lane}
	match slot:
		"line":
			d["flow"] = flow
			d["hose"] = hose_color.to_html(false)
			d["hose_w"] = hose_width
		"nozzle":
			d["cone"] = cone
			d["range"] = reach
		"chassis":
			d["mounts"] = mounts
		"pump":
			d["pressure"] = pressure
		"igniter":
			d["burn_pct"] = burn_pct
		"filter":
			d["potency_pct"] = potency_pct
		"shroud":
			d["heat_cap"] = heat_cap
			d["cool"] = cool
	if slot != "line":
		d["art"] = art
	return d
