class_name EnemyDB
extends RefCounted
## Wasteland mutants. v0.9.45: the five types are named after the new cast (they were Shambler, Skitter,
## Glowbag, Scrapper and Tumor Hulk); the ids, pools, speeds and drops are what they were.
## Pools are at threat 0; each destination grows health,
## armor and shields at its own rate. Materials come from the pools a mutant
## carries: armor -> Scrap Metal, shield -> Chemicals, health-only -> Mutant Bits.

const TYPES := {
	"shambler": {"name": "Drudge", "art": "enemy_shambler", "cut": "shank",
				 "health": 40.0, "shield": 0.0, "armor": 0.0,
				 "speed": 46.0, "radius": 30.0, "min_threat": 0, "weight": 10.0},
	"skitter":  {"name": "Creeper", "art": "enemy_skitter", "cut": "drumettes",
				 "health": 16.0, "shield": 0.0, "armor": 0.0,
				 "speed": 105.0, "radius": 24.0, "min_threat": 1, "weight": 4.0},
	"glowbag":  {"name": "Leaker", "art": "enemy_glowbag", "cut": "belly",
				 "health": 30.0, "shield": 45.0, "armor": 0.0,
				 "speed": 40.0, "radius": 34.0, "min_threat": 2, "weight": 3.5},
	"scrapper": {"name": "Platehide", "art": "enemy_scrapper", "cut": "ribs",
				 "health": 35.0, "shield": 0.0, "armor": 70.0,
				 "speed": 34.0, "radius": 40.0, "min_threat": 3, "weight": 3.0},
	"hulk":     {"name": "Behemoth", "art": "enemy_hulk", "cut": "brisket",
				 "health": 260.0, "shield": 0.0, "armor": 80.0,
				 "speed": 24.0, "radius": 60.0, "min_threat": 6, "weight": 1.2},
}


## Spawn weights at a (fractional) threat, with a destination's roster lean.
static func weights_at(threat: float, lean: Dictionary = {}) -> Dictionary:
	var w := {}
	for id in TYPES:
		var t: Dictionary = TYPES[id]
		var min_t := float(t["min_threat"])
		var lean_mult := float(lean.get(id, 1.0))
		if lean_mult > 1.0:
			min_t = maxf(0.0, min_t - Balance.ROSTER_LEAN_THREAT_SHIFT)
		var since := threat - min_t
		if since < 0.0:
			continue
		var ramp := clampf((since + 0.5) / 2.0, 0.0, 1.0)
		var weight: float = t["weight"] * ramp * lean_mult
		if id == "shambler":
			weight *= maxf(0.45, 1.0 - threat * 0.04)
		w[id] = weight
	return w


static func pick(threat: float, rng: RandomNumberGenerator, lean: Dictionary = {}) -> String:
	var w := weights_at(threat, lean)
	var total := 0.0
	for id in w:
		total += w[id]
	var r := rng.randf() * total
	for id in w:
		r -= w[id]
		if r <= 0.0:
			return id
	return "shambler"


## v0.9.40: the art a mutant of this type wears on a map of this theme (WorldDB.THEMES). The Balanced
## maps wear the type's own ("enemy_shambler"), the rest "<art>_<theme>" ("enemy_shambler_armor");
## a theme with no sheet of its own falls back to the type's. Add a creature by adding a manifest
## entry; no code change needed. (It was a random pick among cosmetic variants, retired with v0.9.40.)
static func art_for(id: String, theme: String = "balanced") -> String:
	var base: String = TYPES[id]["art"]
	if theme == "" or theme == "balanced":
		return base
	var themed := "%s_%s" % [base, theme]
	var sprites: Dictionary = preload("res://data/art_manifest.gd").SPRITES
	return themed if sprites.has(themed) else base


## The art for a spawn. It draws once from `rng` (as the old variant pick did, so every seeded run and
## lab run rolls the same hordes), and v0.9.44 uses that roll: where the slot has a second look
## ("<art>_alt" in the manifest), two spawns in five wear it. Looks only; the stats are the type's.
const ALT_ROLL := 3                 # of the roll's 0..4: this and above wear the second look

static func pick_art(id: String, rng: RandomNumberGenerator, theme: String = "balanced") -> String:
	var roll := rng.randi_range(0, 4)
	var art := art_for(id, theme)
	if roll >= ALT_ROLL:
		var alt := art + "_alt"
		if preload("res://data/art_manifest.gd").SPRITES.has(alt):
			return alt
	return art


## v0.9.44: every sheet a type can wear on a theme's maps (its creature, then the second look if any).
static func looks_of(id: String, theme: String = "balanced") -> Array:
	var art := art_for(id, theme)
	var out := [art]
	if preload("res://data/art_manifest.gd").SPRITES.has(art + "_alt"):
		out.append(art + "_alt")
	return out


## v0.9.45: what a sheet's creature is called ("Fallout Lug", "Shellhound"): the manifest's "name", or the type's.
static func creature_name(art: String, id: String = "") -> String:
	var d: Dictionary = preload("res://data/art_manifest.gd").SPRITES.get(art, {})
	if d.has("name"):
		return String(d["name"])
	return String(TYPES[id]["name"]) if TYPES.has(id) else ""


## v0.9.91 (B6): a kill's common drop, by a roll from 0 to 1: a plain mutant's is Scrap or Chemicals a share of the
## time (Balance.PLAIN_DROP), Bits the rest; anything else drops by its pools as before.
static func drop_of(id: String, roll: float) -> Array:
	var out := material_of(id)
	if out.size() == 1 and String(out[0]) == "bits":
		if roll < float(Balance.PLAIN_DROP[0]):
			return ["scrap"]
		if roll < float(Balance.PLAIN_DROP[0]) + float(Balance.PLAIN_DROP[1]):
			return ["chem"]
	return out


static func plain_split() -> bool:
	return float(Balance.PLAIN_DROP[0]) + float(Balance.PLAIN_DROP[1]) > 0.0


static func material_of(id: String) -> Array:
	var t: Dictionary = TYPES[id]
	var out := []
	if t["armor"] > 0.0:
		out.append("scrap")
	if t["shield"] > 0.0:
		out.append("chem")
	if out.is_empty() or t["health"] >= 200.0:
		out.append("bits")
	return out
