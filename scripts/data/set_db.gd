class_name SetDB
extends RefCounted
## Sets and set pieces. They are content files in res://content/sets/ (see
## CONTENT_GUIDE.md); the Content autoload loads them into these tables:
##   SETS[id]   = {name, fuel ("" = all), color, dest ("" = anywhere), rare,
##                 pieces: [piece ids], bonus: {2|3|4: {text, stats, mechanics, transform?}}}
##   PIECES[id] = a part entry like ItemDB.PARTS, plus "set".
## 2 pieces = mild, 3 = moderate, 4 = huge (usually a fuel transformation).

static var SETS: Dictionary = {}
static var PIECES: Dictionary = {}


static func set_color(set_id: String) -> Color:
	return Color(SETS[set_id]["color"]) if SETS.has(set_id) else Color.WHITE


## Sets whose pieces drop most at a destination.
static func sets_at(dest: String) -> Array:
	var out := []
	for id in SETS:
		if SETS[id]["dest"] == dest and not SETS[id]["rare"]:
			out.append(id)
	return out


static func rare_sets() -> Array:
	var out := []
	for id in SETS:
		if SETS[id]["rare"]:
			out.append(id)
	return out


static func common_sets() -> Array:
	var out := []
	for id in SETS:
		if not SETS[id]["rare"]:
			out.append(id)
	return out
