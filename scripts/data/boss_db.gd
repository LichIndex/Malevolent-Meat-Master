class_name BossDB
extends RefCounted
## v0.9.3: MAP BOSSES. Now and then a run brings a boss, the more often the deeper you go (one alive
## at a time). It is the map made flesh: on a health map its pools are nearly all health, on an
## armor map armor, on a shield map shields, on a balanced map all three alike, so the fuel that
## answers the map's theme is the one that brings it down. It walks in slowly; at the truck it
## stays and hits like one (Balance.BOSS_HIT every Balance.BOSS_HIT_EVERY s) until it dies. It drops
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


static func boss_name(dest: String) -> String:
	return String(BOSSES.get(dest, {"name": "The Big One"})["name"])


static func color(dest: String) -> Color:
	return Color(WorldDB.THEMES.get(theme_of(dest), {}).get("color", "ffffff"))


## Chance of a boss at each check (every Balance.BOSS_CHECK s with none alive), by threat.
static func chance(threat: float) -> float:
	return clampf((threat - Balance.BOSS_FROM) * Balance.BOSS_CHANCE_PER_THREAT, 0.0, Balance.BOSS_CHANCE_MAX) * Balance.TUNE_BOSSES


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
