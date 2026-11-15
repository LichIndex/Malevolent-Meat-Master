class_name BossDB
extends RefCounted
## v0.9.3: MAP BOSSES. Now and then a run brings a boss, the more often the deeper you go (one alive
## at a time). It is the map made flesh: on a health map its pools are nearly all health, on an
## armor map armor, on a shield map shields, on a balanced map all three alike, so the fuel that
## answers the map's theme is the one that brings it down. It walks in slowly; at the truck it
## stays and hits like one (v0.9.63: a heart a turn on the bite clock, Balance.BITE_EVERY) until it dies. It drops
## a pile of the map's exotic material (a theme-mate's, where the map has none) and maybe a keystone.

## The share of a boss's pools in each, by the map's theme (Enemy.POOLS order: shield, armor, health).
const THEME_POOLS := {
	"health":   {"shield": 0.03, "armor": 0.07, "health": 0.90},
	"armor":    {"shield": 0.03, "armor": 0.72, "health": 0.25},
	"shield":   {"shield": 0.72, "armor": 0.03, "health": 0.25},
	"balanced": {"shield": 0.33, "armor": 0.33, "health": 0.34},
}
## How to beat it, for the banner and the guide.
const THEME_HINT := {
	"health": "a mountain of flesh: bring fuel that's strong against health",
	"armor": "plated head to toe: bring fuel that eats armor",
	"shield": "wrapped in shields: bring fuel that pops them",
	"balanced": "health, armor and shields alike: bring a fuel for each",
}

## Each place's boss (its name and the line on its banner).
const BOSSES := {
	"outskirts":      {"name": "Old Gristle", "line": "The Smokehouse's oldest regular"},
	"junk_bazaar":    {"name": "The Haggler King", "line": "Everything's for sale but him"},
	"drive_in":       {"name": "The Double Feature", "line": "Two heads, no intermission"},
	"food_court":     {"name": "The All-You-Can-Eat", "line": "It ate the food court"},
	"rust_flats":     {"name": "The Rust Colossus", "line": "A walking scrapyard"},
	"scrap_mountain": {"name": "The Scrapheap Titan", "line": "Bolted together from a mountain"},
	"tank_graveyard": {"name": "The Iron Hog", "line": "Wears a tank. Literally"},
	"smelter_pits":   {"name": "The Slag Golem", "line": "Cooled on the outside only"},
	"glow_crater":    {"name": "The Glowing One", "line": "You can see its bones from here"},
	"reactor_row":    {"name": "The Choirmaster", "line": "Its hum holds the shields up"},
	"neon_strip":     {"name": "The Bouncer", "line": "Not on the list"},
	"static_fields":  {"name": "The Storm Caller", "line": "Wrapped in its own weather"},
	"sewer_delta":    {"name": "The Bloated Matriarch", "line": "Mother of the sewers"},
	"flesh_farms":    {"name": "The Prize Steer", "line": "First prize at the mutant fair"},
	"fungal_bog":     {"name": "The Sporemother", "line": "More mushroom than mutant"},
	"bloat_marsh":    {"name": "The Big Bloat", "line": "Don't pop it near the truck"},
}


static func theme_of(dest: String) -> String:
	return String(WorldDB.DESTINATIONS.get(dest, {}).get("theme", "balanced"))


## v0.9.40: the art a place's boss wears: its theme's body ("boss_<theme>") and its own head piece
## ("bosspiece_<destination>"). v0.9.45: the bodies are The Furnace (Balanced), The Stack (Armor), The
## Twin Dynamo (Shield) and The Skullsquid (Health); a theme with a second body ("boss_<theme>_alt")
## gives it to every other one of its maps, so a map's boss always looks the same.
static func body_art(dest: String) -> String:
	var th := theme_of(dest)
	var art := "boss_%s" % th
	if preload("res://data/art_manifest.gd").SPRITES.has(art + "_alt"):
		var n := 0
		for d in WorldDB.DESTINATIONS:
			if d == dest:
				break
			if theme_of(d) == th:
				n += 1
		if n % 2 == 1:
			return art + "_alt"
	return art


static func piece_art(dest: String) -> String:
	return "bosspiece_%s" % dest


static func boss_name(dest: String) -> String:
	return String(BOSSES.get(dest, {"name": "The Big One"})["name"])


static func color(dest: String) -> Color:
	return Color(WorldDB.THEMES.get(theme_of(dest), {}).get("color", "ffffff"))


## v0.9.18: how many threat levels apart the bosses come (the "bosses" knob scales it; 0 = never).
static func every() -> int:
	if Balance.TUNE_BOSSES <= 0.0:
		return 0
	return maxi(1, int(round(float(Balance.BOSS_EVERY) / Balance.TUNE_BOSSES)))


## v0.9.18: the first boss beat after threat level `after` (0 = none): a multiple of every(), BOSS_FROM up.
static func next_beat(after: int) -> int:
	var ev := every()
	if ev <= 0:
		return 0
	var lvl := (int(floor(float(after) / float(ev))) + 1) * ev
	while lvl < int(Balance.BOSS_FROM):
		lvl += ev
	return lvl


## v0.9.18: the Flux a boss drops, like a contract at that threat.
static func flux(threat_level: int) -> int:
	return 1 + int(threat_level / 10.0)


## The exotic materials a boss here drops: the map's own, else its theme-mates'.
static func materials(dest: String) -> Array:
	var own := ExoticDB.materials_at(dest)
	if not own.is_empty():
		return own
	var out := []
	var th := theme_of(dest)
	for m in ExoticDB.MAT_ORDER:
		if theme_of(String(ExoticDB.MATERIALS[m]["dest"])) == th:
			out.append(m)
	return out


## How many of it a boss drops at a threat.
static func material_count(threat_level: int) -> int:
	return Balance.BOSS_MATERIALS + int(floor(threat_level / 4.0))
