@tool
class_name SetDef
extends Resource
## A Diablo-style set, saved as res://content/sets/<id>.tres. It holds its
## pieces and its 2/3/4-piece bonuses, so everything about a set lives in
## one file. Duplicate an existing set file to start a new one.
## NOTE: field defaults are part of the file format. Godot leaves values equal
## to the default out of .tres files, so changing a default below changes every
## content file that relied on it. Add new fields freely; don't change defaults.

## Saved in player saves: don't rename it after players own pieces. Empty = the file name.
@export var id: String = ""
## Name shown in game, e.g. "Glacier Works".
@export var display_name: String = ""
## Colour of the set's text, and the tint on its pieces' sprites.
@export var color: Color = Color(1, 1, 1)
## The fuel the bonuses apply to. "all" = every fuel.
@export var fuel: String = "all"
## Where pieces drop most often. "anywhere" = no home destination.
@export var drops_at: String = "anywhere"
## Rare sets drop much less often, and their blueprints stay locked until a piece is found.
@export var rare: bool = false
## Which build the set is made for (Brawler, Lancer, Furnace, Miser, Juggler, or your own).
@export var build: String = ""
## The pieces. Give each a different slot so all of them can be worn at once.
@export var pieces: Array[SetPieceDef] = []
## Bonus with 2 pieces worn (mild).
@export var bonus_2: SetBonusDef
## Bonus with 3 pieces worn (moderate).
@export var bonus_3: SetBonusDef
## Bonus with 4 pieces worn (huge: usually a fuel transformation).
@export var bonus_4: SetBonusDef


func _validate_property(p: Dictionary) -> void:
	if p["name"] == "fuel":
		p["hint"] = PROPERTY_HINT_ENUM
		p["hint_string"] = ",".join(PackedStringArray(["all"] + FuelDB.ORDER))
	elif p["name"] == "drops_at":
		p["hint"] = PROPERTY_HINT_ENUM
		p["hint_string"] = ",".join(PackedStringArray(["anywhere"] + WorldDB.DEST_ORDER))
