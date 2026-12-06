class_name WorldDB
extends RefCounted
## Destinations, factions, meat cuts, ingredients, recipes, facility devices
## and cats. Everything here is plain data: adding a destination, recipe or
## ingredient is one new table entry.

# ======================================================================= materials
const MATERIALS := {
	"scrap": {"name": "Scrap Metal", "icon": "icon_scrap", "color": "b5bcc4"},
	"bits":  {"name": "Mutant Bits", "icon": "icon_bits", "color": "e08aa5"},
	"chem":  {"name": "Chemicals", "icon": "icon_chem", "color": "9cff4f"},
}
const MAT_ORDER := ["scrap", "bits", "chem"]

# ======================================================================= destinations
## growth = per-threat multiplier for each defense pool. roster = spawn weight
## multipliers (favoured types also appear earlier). mats = material drop bias.
## ingredients = drop weights (a faction's favourite ingredients are rarer on its own turf).
## unlock: {} free | {"threat": n} best threat anywhere | {"engine": n} truck engine level |
##         {"rep": [faction, level]}
## short (v0.8.0) = the map pin's label. theme (v0.8.0) = balanced / armor / shield / health (THEMES).
## affix_lean (v0.6.4, optional) = affix -> weight multiplier for parts salvaged here (v0.9.88: nothing is salvaged; only a part made for a test or a dev tool rolls by it)
## (drops, elite drops and set pieces; crafting and upgrades don't care where you fight).
const DESTINATIONS := {
	"outskirts": {
		"name": "Smokehouse Outskirts", "short": "OUTSKIRTS", "faction": "", "theme": "balanced", "unlock": {},
		"growth": {"health": 1.17, "armor": 1.17, "shield": 1.17},
		"roster": {}, "mats": {"scrap": 1.0, "bits": 1.0, "chem": 1.0},
		"ingredients": {"rad_pepper": 2, "glow_honey": 2, "bone_marrow": 2, "rust_salt": 1, "sludge_molasses": 1, "mushroom_mash": 1},
		"map_pos": Vector2(300, 320), "tint": "ffffff",
		"desc": "Home turf. Balanced mutants, a neutral market that pays a flat 0.9x."},
	"rust_flats": {
		"name": "Rust Flats", "short": "RUST FLATS", "faction": "rust", "theme": "armor", "unlock": {"threat": 3},
		"growth": {"health": 1.12, "armor": 1.29, "shield": 1.11},
		"roster": {"scrapper": 2.0}, "mats": {"scrap": 2.0, "bits": 0.7, "chem": 0.7},
		"ingredients": {"rad_pepper": 1, "rust_salt": 1, "glow_honey": 3, "sludge_molasses": 3, "bone_marrow": 3, "mushroom_mash": 3},
		"map_pos": Vector2(120, 150), "tint": "ffcfa8",
		"desc": "Rust Barons turf. Armor piles up fast; Platehide country. Their scrap comes out of the furnace still glowing."},
	"glow_crater": {
		"name": "Glow Crater", "short": "GLOW CRATER", "faction": "glow", "theme": "shield", "unlock": {"engine": 1},
		"growth": {"health": 1.18, "armor": 1.10, "shield": 1.24},
		"roster": {"glowbag": 2.0}, "mats": {"scrap": 0.7, "bits": 0.7, "chem": 2.0},
		"ingredients": {"glow_honey": 1, "sludge_molasses": 1, "rad_pepper": 3, "rust_salt": 3, "bone_marrow": 3, "mushroom_mash": 3},
		"map_pos": Vector2(470, 130), "tint": "c8ffb0",
		"desc": "Glow Cult turf. Shields everywhere; bring Ion Gel."},
	"sewer_delta": {
		"name": "Sewer Delta", "short": "SEWER DELTA", "faction": "sewer", "theme": "health", "unlock": {"rep": ["rust", 1]},
		"growth": {"health": 1.24, "armor": 1.14, "shield": 1.13},
		"roster": {"hulk": 1.8, "skitter": 1.5}, "mats": {"scrap": 0.7, "bits": 2.0, "chem": 0.7},
		"ingredients": {"bone_marrow": 1, "mushroom_mash": 1, "rad_pepper": 3, "rust_salt": 3, "glow_honey": 3, "sludge_molasses": 3},
		"map_pos": Vector2(460, 460), "tint": "b8c4ff",
		"desc": "Sewer Kings turf. Meat-heavy mutants grow huge."},
	# v0.8.0: twelve more places, three for each theme, each the turf of its own faction. A theme's
	# places share its growth (same difficulty) and material bias; each has its own mutant mix.
	"junk_bazaar": {
		"name": "The Junk Bazaar", "short": "JUNK BAZAAR", "faction": "hagglers", "theme": "balanced", "unlock": {"threat": 6},
		"growth": {"health": 1.17, "armor": 1.17, "shield": 1.17},
		"roster": {"skitter": 1.8, "scrapper": 1.3}, "mats": {"scrap": 1.0, "bits": 1.0, "chem": 1.0},
		"ingredients": {"rad_pepper": 2, "glow_honey": 2, "bone_marrow": 2, "rust_salt": 1, "sludge_molasses": 1, "mushroom_mash": 1},
		"map_pos": Vector2(110, 300), "tint": "ffe8b0",
		"desc": "Bazaar Hagglers turf. A swap meet under tarps; creepers steal from the stalls."},
	"drive_in": {
		"name": "Dead Drive-In", "short": "DRIVE-IN", "faction": "reels", "theme": "balanced", "unlock": {"rep": ["hagglers", 1]},
		"growth": {"health": 1.17, "armor": 1.17, "shield": 1.17},
		"roster": {"shambler": 1.6, "glowbag": 1.4}, "mats": {"scrap": 1.0, "bits": 1.0, "chem": 1.0},
		"ingredients": {"rad_pepper": 2, "glow_honey": 2, "bone_marrow": 2, "rust_salt": 1, "sludge_molasses": 1, "mushroom_mash": 1},
		"map_pos": Vector2(130, 420), "tint": "e0c0ff",
		"desc": "Reel Cult turf. The last film still loops; drudges shuffle in for the late show."},
	"food_court": {
		"name": "The Food Court", "short": "FOOD COURT", "faction": "mallrats", "theme": "balanced", "unlock": {"rep": ["reels", 1]},
		"growth": {"health": 1.17, "armor": 1.17, "shield": 1.17},
		"roster": {"hulk": 1.5, "skitter": 1.4}, "mats": {"scrap": 1.0, "bits": 1.0, "chem": 1.0},
		"ingredients": {"rad_pepper": 2, "glow_honey": 2, "bone_marrow": 2, "rust_salt": 1, "sludge_molasses": 1, "mushroom_mash": 1},
		"map_pos": Vector2(270, 470), "tint": "ffc8dc",
		"desc": "Mallrat Gangs turf. A gutted mall; behemoths nest in the fry pits."},
	"scrap_mountain": {
		"name": "Scrap Mountain", "short": "SCRAP MOUNTAIN", "faction": "tinkers", "theme": "armor", "unlock": {"rep": ["rust", 2]},
		"growth": {"health": 1.12, "armor": 1.29, "shield": 1.11},
		"roster": {"scrapper": 1.6, "skitter": 1.6}, "mats": {"scrap": 2.0, "bits": 0.7, "chem": 0.7},
		"ingredients": {"rad_pepper": 1, "rust_salt": 1, "glow_honey": 3, "sludge_molasses": 3, "bone_marrow": 3, "mushroom_mash": 3},
		"map_pos": Vector2(90, 70), "tint": "e0d4c4",
		"desc": "Tin Monks turf. A peak of crushed cars; platehides and creepers climb it in swarms."},
	"tank_graveyard": {
		"name": "Tank Graveyard", "short": "TANK GRAVEYARD", "faction": "ironsides", "theme": "armor", "unlock": {"rep": ["tinkers", 1]},
		"growth": {"health": 1.12, "armor": 1.29, "shield": 1.11},
		"roster": {"scrapper": 1.5, "hulk": 1.6}, "mats": {"scrap": 2.0, "bits": 0.7, "chem": 0.7},
		"ingredients": {"rad_pepper": 1, "rust_salt": 1, "glow_honey": 3, "sludge_molasses": 3, "bone_marrow": 3, "mushroom_mash": 3},
		"map_pos": Vector2(270, 120), "tint": "c8d0dc",
		"desc": "Ironsides turf. Rusted tanks in rows; behemoths wear the turrets."},
	"smelter_pits": {
		"name": "Smelter Pits", "short": "SMELTER PITS", "faction": "slaggers", "theme": "armor", "unlock": {"rep": ["ironsides", 1]},
		"growth": {"health": 1.12, "armor": 1.29, "shield": 1.11},
		"roster": {"scrapper": 1.8, "glowbag": 1.4}, "mats": {"scrap": 2.0, "bits": 0.7, "chem": 0.7},
		"ingredients": {"rad_pepper": 1, "rust_salt": 1, "glow_honey": 3, "sludge_molasses": 3, "bone_marrow": 3, "mushroom_mash": 3},
		"map_pos": Vector2(200, 220), "tint": "ffb890",
		"desc": "Slag Brothers turf. Open furnaces; the platehides come out glowing hot."},
	"reactor_row": {
		"name": "Reactor Row", "short": "REACTOR ROW", "faction": "choir", "theme": "shield", "unlock": {"rep": ["glow", 1]},
		"growth": {"health": 1.18, "armor": 1.10, "shield": 1.24},
		"roster": {"glowbag": 1.6, "scrapper": 1.4}, "mats": {"scrap": 0.7, "bits": 0.7, "chem": 2.0},
		"ingredients": {"glow_honey": 1, "sludge_molasses": 1, "rad_pepper": 3, "rust_salt": 3, "bone_marrow": 3, "mushroom_mash": 3},
		"map_pos": Vector2(510, 50), "tint": "b0fff0",
		"desc": "Reactor Choir turf. Cooling towers hum hymns; leakers drift between them."},
	"neon_strip": {
		"name": "The Neon Strip", "short": "NEON STRIP", "faction": "neon", "theme": "shield", "unlock": {"rep": ["choir", 1]},
		"growth": {"health": 1.18, "armor": 1.10, "shield": 1.24},
		"roster": {"glowbag": 1.7, "skitter": 1.6}, "mats": {"scrap": 0.7, "bits": 0.7, "chem": 2.0},
		"ingredients": {"glow_honey": 1, "sludge_molasses": 1, "rad_pepper": 3, "rust_salt": 3, "bone_marrow": 3, "mushroom_mash": 3},
		"map_pos": Vector2(385, 175), "tint": "ffb8f0",
		"desc": "Neon Saints turf. Casino signs that never went dark; creepers under every one."},
	"static_fields": {
		"name": "Static Fields", "short": "STATIC FIELDS", "faction": "storm", "theme": "shield", "unlock": {"rep": ["neon", 1]},
		"growth": {"health": 1.18, "armor": 1.10, "shield": 1.24},
		"roster": {"glowbag": 1.5, "hulk": 1.5}, "mats": {"scrap": 0.7, "bits": 0.7, "chem": 2.0},
		"ingredients": {"glow_honey": 1, "sludge_molasses": 1, "rad_pepper": 3, "rust_salt": 3, "bone_marrow": 3, "mushroom_mash": 3},
		"map_pos": Vector2(555, 215), "tint": "c8d4ff",
		"desc": "Storm Callers turf. Lightning rods to the horizon; shielded behemoths walk through the strikes."},
	"flesh_farms": {
		"name": "The Flesh Farms", "short": "FLESH FARMS", "faction": "ranchers", "theme": "health", "unlock": {"rep": ["sewer", 1]},
		"growth": {"health": 1.24, "armor": 1.14, "shield": 1.13},
		"roster": {"hulk": 1.6, "shambler": 1.6}, "mats": {"scrap": 0.7, "bits": 2.0, "chem": 0.7},
		"ingredients": {"bone_marrow": 1, "mushroom_mash": 1, "rad_pepper": 3, "rust_salt": 3, "glow_honey": 3, "sludge_molasses": 3},
		"map_pos": Vector2(540, 370), "tint": "ffc0b8",
		"desc": "Meat Ranchers turf. Pens of mutant cattle that got loose; the behemoths are the bulls."},
	"fungal_bog": {
		"name": "Fungal Bog", "short": "FUNGAL BOG", "faction": "spores", "theme": "health", "unlock": {"rep": ["ranchers", 1]},
		"growth": {"health": 1.24, "armor": 1.14, "shield": 1.13},
		"roster": {"shambler": 1.8, "glowbag": 1.3}, "mats": {"scrap": 0.7, "bits": 2.0, "chem": 0.7},
		"ingredients": {"bone_marrow": 1, "mushroom_mash": 1, "rad_pepper": 3, "rust_salt": 3, "glow_honey": 3, "sludge_molasses": 3},
		"map_pos": Vector2(395, 405), "tint": "d8e0a8",
		"desc": "Spore Mothers turf. Knee-deep mushrooms; drudges sprout from the mud."},
	"bloat_marsh": {
		"name": "Bloat Marsh", "short": "BLOAT MARSH", "faction": "gluttons", "theme": "health", "unlock": {"rep": ["spores", 1]},
		"growth": {"health": 1.24, "armor": 1.14, "shield": 1.13},
		"roster": {"hulk": 2.0, "scrapper": 1.3}, "mats": {"scrap": 0.7, "bits": 2.0, "chem": 0.7},
		"ingredients": {"bone_marrow": 1, "mushroom_mash": 1, "rad_pepper": 3, "rust_salt": 3, "glow_honey": 3, "sludge_molasses": 3},
		"map_pos": Vector2(520, 520), "tint": "c8e090",
		"desc": "Gluttons' Court turf. A swamp of rendered fat; the biggest behemoths wallow here."},
}
## v0.8.0: the order places are listed in: by theme (balanced, armor, shield, health), the old
## place first, then the new ones in the order they open.
const DEST_ORDER := ["outskirts", "junk_bazaar", "drive_in", "food_court",
	"rust_flats", "scrap_mountain", "tank_graveyard", "smelter_pits",
	"glow_crater", "reactor_row", "neon_strip", "static_fields",
	"sewer_delta", "flesh_farms", "fungal_bog", "bloat_marsh"]
## v0.8.0: the four themes: what a place's mutants grow most (its growth), in map order.
## v0.9.28: each theme has one rule of its own in the run (RunController applies it; Balance.RULE_*).
const THEMES := {
	"balanced": {"name": "Balanced", "desc": "Health, armor and shields grow alike.", "color": "e8d8b0",
				 "rule": "two_fronts", "rule_name": "Two fronts", "rule_desc": "Waves come high and low at once: half a pack along the top of the field, half along the bottom."},
	"armor":    {"name": "Armor", "desc": "Armor grows fastest: bring something that melts plates.", "color": "e0904a",
				 "rule": "plates", "rule_name": "Plates", "rule_desc": "Armored mutants wear a plate (+50% armor). Burning it off stuns them for a moment and drops Scrap Metal."},
	"shield":   {"name": "Shield", "desc": "Shields grow fastest: bring something that pops them.", "color": "6ae0ff",
				 "rule": "radiation", "rule_name": "Radiation", "rule_desc": "A shield that pops leaks radiation: the gun's heat jumps 8% of its cap."},
	"health":   {"name": "Health", "desc": "Raw health grows fastest: big meaty mutants.", "color": "ff6a6a",
				 "rule": "flood", "rule_name": "Flood", "rule_desc": "The field floods but for one lane a wave: packs funnel into it, a mutant bigger."},
}


## v0.9.28 (E2): rival factions, in pairs within a theme. Kills on one's turf cost the other a share of
## the reputation (Balance.RIVAL_REP_SHARE; never a level), and a faction at level 4 sells its rival's
## exotic blueprints at RIVAL_EXOTIC_MULT x the favor. The Reel Cult has no rival.
const RIVALS := {
	"hagglers": "mallrats", "mallrats": "hagglers",
	"rust": "ironsides", "ironsides": "rust",
	"tinkers": "slaggers", "slaggers": "tinkers",
	"glow": "choir", "choir": "glow",
	"neon": "storm", "storm": "neon",
	"sewer": "ranchers", "ranchers": "sewer",
	"spores": "gluttons", "gluttons": "spores",
}


static func rival_of(fac: String) -> String:
	return String(RIVALS.get(fac, ""))


## v0.9.28: a theme's run rule, by destination.
static func rule_of(dest: String) -> String:
	var th := String(DESTINATIONS.get(dest, {}).get("theme", "balanced"))
	return String(THEMES.get(th, {}).get("rule", ""))
const THEME_ORDER := ["balanced", "armor", "shield", "health"]

# ======================================================================= factions
## ideal = ideal taste levels [spicy, sweet, savory]. rewards by reputation level.
const FACTIONS := {
	"rust": {
		"name": "Rust Barons", "who": "Scrap warlords", "ideal": [4, 1, 3], "cut": "ribs", "color": "e0904a",
		"rewards": {
			1: {"unlock_dest": "sewer_delta", "text": "Shows you the road into the Sewer Delta"},
			2: {"recipe": "brimstone_rub", "text": "Recipe: Baron's Brimstone Rub"},
			3: {"rare": "glowberry_syrup", "text": "Sells Glowberry Syrup (the Glow Cult loves it)"},
			4: {"set_blueprint": "boiler_room", "text": "Boiler Room blueprints"},
		}},
	"glow": {
		"name": "Glow Cult", "who": "Radioactive zealots", "ideal": [1, 4, 2], "cut": "belly", "color": "9cff4f",
		"rewards": {
			1: {"recipe": "halo_glaze", "text": "Recipe: Halo Honey Glaze"},
			2: {"rare": "marrow_butter", "text": "Sells Marrow Butter (the Sewer Kings love it)"},
			3: {"set_blueprint": "tesla", "text": "Tesla Coilworks blueprints"},
			4: {"set_blueprint": "hellmouth", "text": "Hellmouth blueprints"},
		}},
	"sewer": {
		"name": "Sewer Kings", "who": "Underground mutant royalty", "ideal": [2, 1, 5], "cut": "brisket", "color": "8aa0ff",
		"rewards": {
			1: {"recipe": "royal_gravy", "text": "Recipe: Royal Marrow Gravy"},
			2: {"rare": "ghost_chili_paste", "text": "Sells Ghost Chili Paste (the Rust Barons love it)"},
			3: {"set_blueprint": "glacier", "text": "Glacier Works blueprints"},
			4: {"set_blueprint": "grease", "text": "Grease Fire blueprints"},
		}},
	# v0.8.0: a faction for every new place
	"hagglers": {
		"name": "Bazaar Hagglers", "who": "Swap-meet traders", "ideal": [3, 3, 2], "cut": "shank", "color": "e8c86a",
		"rewards": {
			1: {"unlock_dest": "drive_in", "text": "Shows you the way to the Dead Drive-In"},
			2: {"recipe": "haggle_hash", "text": "Recipe: Haggler's Hash Rub"},
			3: {"rare": "marrow_butter", "text": "Sells Marrow Butter"},
			4: {"set_blueprint": "slow_cooker", "text": "Slow Cooker blueprints"},
		}},
	"reels": {
		"name": "Reel Cult", "who": "Film-loop preachers", "ideal": [1, 4, 3], "cut": "drumettes", "color": "d08ae8",
		"rewards": {
			1: {"unlock_dest": "food_court", "text": "Shows you the way to the Food Court"},
			2: {"recipe": "popcorn_glaze", "text": "Recipe: Buttered Popcorn Glaze"},
			3: {"rare": "glowberry_syrup", "text": "Sells Glowberry Syrup"},
			4: {"set_blueprint": "moonshine_run", "text": "Moonshine Run blueprints"},
		}},
	"mallrats": {
		"name": "Mallrat Gangs", "who": "Escalator raiders", "ideal": [3, 2, 4], "cut": "belly", "color": "ff8ab0",
		"rewards": {
			1: {"recipe": "teriyaki_drip", "text": "Recipe: Food Court Teriyaki"},
			2: {"rare": "ghost_chili_paste", "text": "Sells Ghost Chili Paste"},
			3: {"rare": "glowberry_syrup", "text": "Sells Glowberry Syrup"},
			4: {"set_blueprint": "moonshine_run", "text": "Moonshine Run blueprints"},
		}},
	"tinkers": {
		"name": "Tin Monks", "who": "Junk-welding hermits", "ideal": [3, 1, 4], "cut": "ribs", "color": "c0b0a0",
		"rewards": {
			1: {"unlock_dest": "tank_graveyard", "text": "Shows you the way to the Tank Graveyard"},
			2: {"recipe": "solder_rub", "text": "Recipe: Solder Salt Rub"},
			3: {"rare": "marrow_butter", "text": "Sells Marrow Butter"},
			4: {"set_blueprint": "bandolier", "text": "Bandolier blueprints"},
		}},
	"ironsides": {
		"name": "The Ironsides", "who": "Tread-riding road warriors", "ideal": [5, 1, 2], "cut": "brisket", "color": "98a4b8",
		"rewards": {
			1: {"unlock_dest": "smelter_pits", "text": "Shows you the way to the Smelter Pits"},
			2: {"recipe": "diesel_dust", "text": "Recipe: Diesel Pepper Dust"},
			3: {"rare": "ghost_chili_paste", "text": "Sells Ghost Chili Paste"},
			4: {"set_blueprint": "grease", "text": "Grease Fire blueprints"},
		}},
	"slaggers": {
		"name": "Slag Brothers", "who": "Furnace-stoking cultists", "ideal": [4, 2, 3], "cut": "ribs", "color": "ff7a3a",
		"rewards": {
			1: {"recipe": "slag_sear", "text": "Recipe: Slag Sear"},
			2: {"rare": "ghost_chili_paste", "text": "Sells Ghost Chili Paste"},
			3: {"rare": "marrow_butter", "text": "Sells Marrow Butter"},
			4: {"set_blueprint": "boiler_room", "text": "Boiler Room blueprints"},
		}},
	"choir": {
		"name": "Reactor Choir", "who": "Hymn-singing technicians", "ideal": [1, 5, 1], "cut": "belly", "color": "6affd8",
		"rewards": {
			1: {"unlock_dest": "neon_strip", "text": "Shows you the way to the Neon Strip"},
			2: {"recipe": "hymn_honey", "text": "Recipe: Hymnal Honey"},
			3: {"rare": "glowberry_syrup", "text": "Sells Glowberry Syrup"},
			4: {"set_blueprint": "meltdown", "text": "Meltdown blueprints"},
		}},
	"neon": {
		"name": "Neon Saints", "who": "Casino ghouls", "ideal": [2, 4, 3], "cut": "drumettes", "color": "ff5ae0",
		"rewards": {
			1: {"unlock_dest": "static_fields", "text": "Shows you the way to the Static Fields"},
			2: {"recipe": "neon_candy", "text": "Recipe: Neon Candy Glaze"},
			3: {"rare": "glowberry_syrup", "text": "Sells Glowberry Syrup"},
			4: {"set_blueprint": "meltdown", "text": "Meltdown blueprints"},
		}},
	"storm": {
		"name": "Storm Callers", "who": "Lightning-rod nomads", "ideal": [4, 3, 1], "cut": "shank", "color": "a8b8ff",
		"rewards": {
			1: {"recipe": "ozone_rub", "text": "Recipe: Ozone Rub"},
			2: {"rare": "ghost_chili_paste", "text": "Sells Ghost Chili Paste"},
			3: {"rare": "glowberry_syrup", "text": "Sells Glowberry Syrup"},
			4: {"set_blueprint": "tesla", "text": "Tesla Coilworks blueprints"},
		}},
	"ranchers": {
		"name": "Meat Ranchers", "who": "Mutant cattle barons", "ideal": [2, 2, 5], "cut": "brisket", "color": "e05a5a",
		"rewards": {
			1: {"unlock_dest": "fungal_bog", "text": "Shows you the way to the Fungal Bog"},
			2: {"recipe": "rancher_gravy", "text": "Recipe: Rancher's Red-Eye Gravy"},
			3: {"rare": "marrow_butter", "text": "Sells Marrow Butter"},
			4: {"set_blueprint": "deep_fryer", "text": "Deep Fryer blueprints"},
		}},
	"spores": {
		"name": "Spore Mothers", "who": "Mushroom matriarchs", "ideal": [1, 3, 4], "cut": "shank", "color": "c8b07a",
		"rewards": {
			1: {"unlock_dest": "bloat_marsh", "text": "Shows you the way to Bloat Marsh"},
			2: {"recipe": "spore_butter", "text": "Recipe: Spore Butter Baste"},
			3: {"rare": "marrow_butter", "text": "Sells Marrow Butter"},
			4: {"set_blueprint": "slow_cooker", "text": "Slow Cooker blueprints"},
		}},
	"gluttons": {
		"name": "Gluttons' Court", "who": "Swollen swamp nobles", "ideal": [3, 4, 3], "cut": "brisket", "color": "b0d050",
		"rewards": {
			1: {"recipe": "glutton_glaze", "text": "Recipe: Gluttony Glaze"},
			2: {"rare": "glowberry_syrup", "text": "Sells Glowberry Syrup"},
			3: {"rare": "marrow_butter", "text": "Sells Marrow Butter"},
			4: {"set_blueprint": "grease", "text": "Grease Fire blueprints"},
		}},
}
## v0.8.0: in map order (the Outskirts are neutral ground).
const FACTION_ORDER := ["hagglers", "reels", "mallrats", "rust", "tinkers", "ironsides", "slaggers",
	"glow", "choir", "neon", "storm", "sewer", "ranchers", "spores", "gluttons"]

# ======================================================================= meat cuts
const CUTS := {
	"drumettes": {"name": "Creeper Drumettes", "base": 2.0, "frame": 0},
	"shank":     {"name": "Drudge Shank", "base": 4.0, "frame": 0},
	"belly":     {"name": "Leaker Belly", "base": 6.0, "frame": 2},
	"ribs":      {"name": "Platehide Ribs", "base": 7.0, "frame": 1},
	"brisket":   {"name": "Behemoth Brisket", "base": 18.0, "frame": 2},
}

# ======================================================================= ingredients
## taste = [spicy, sweet, savory]. rare ones are sold by a faction and suit another.
const INGREDIENTS := {
	"rad_pepper":        {"name": "Rad Pepper", "taste": [2, 0, 0], "color": "ff4a2a"},
	"rust_salt":         {"name": "Rust Salt", "taste": [1, 0, 1], "color": "c06a35"},
	"glow_honey":        {"name": "Glow Honey", "taste": [1, 2, 0], "color": "d8ff60"},
	"sludge_molasses":   {"name": "Sludge Molasses", "taste": [0, 2, 1], "color": "6a4a20"},
	"bone_marrow":       {"name": "Bone Marrow", "taste": [0, 0, 2], "color": "e6dcc0"},
	"mushroom_mash":     {"name": "Mushroom Mash", "taste": [0, 1, 2], "color": "9a8a70"},
	"glowberry_syrup":   {"name": "Glowberry Syrup", "taste": [0, 4, 1], "color": "b0ff40", "rare": true, "price": 120},
	"marrow_butter":     {"name": "Marrow Butter", "taste": [1, 0, 4], "color": "fff0c0", "rare": true, "price": 120},
	"ghost_chili_paste": {"name": "Ghost Chili Paste", "taste": [4, 0, 2], "color": "ff2050", "rare": true, "price": 120},
}
const COMMON_INGREDIENTS := ["rad_pepper", "rust_salt", "glow_honey", "sludge_molasses", "bone_marrow", "mushroom_mash"]

# ======================================================================= v0.8.2: feasts
## Cooked in the Kitchen before a run from that run's cuts (raw, sauced or on the counter), two common
## ingredients and Energy Sprinkles; the buff lasts one run (not the Gauntlet). Amounts grow with your
## best threat (GameState.feast_cost). buff: dmg (every fuel's stack damage), armor (the armor pool),
## cool (heat built per unit, as a cut), rep (the turf's reputation from the run).
const FEASTS := {
	"firebelly_chili": {"name": "Firebelly Chili", "cut": "ribs", "ings": ["rad_pepper", "rust_salt"], "buff": "dmg", "amount": 0.10,
		"text": "+10% stack damage for the run"},
	"hulk_roast":      {"name": "Behemoth Roast", "cut": "brisket", "ings": ["bone_marrow", "mushroom_mash"], "buff": "armor", "amount": 0.25,
		"text": "+25% armor for the run"},
	"frost_shanks":    {"name": "Frosted Shanks", "cut": "shank", "ings": ["glow_honey", "rust_salt"], "buff": "cool", "amount": 0.15,
		"text": "15% less heat for the run"},
	"glowbag_pie":     {"name": "Leaker Pie", "cut": "belly", "ings": ["glow_honey", "sludge_molasses"], "buff": "rep", "amount": 0.5,
		"text": "+50% reputation from the run"},
}
const FEAST_ORDER := ["firebelly_chili", "hulk_roast", "frost_shanks", "glowbag_pie"]

# ======================================================================= recipes
## base taste + ingredient slots. A batch uses one of each slotted ingredient.
const RECIPES := {
	"basic_rub":      {"name": "Basic Rub", "base": [1, 0, 1], "slots": 2, "value": 1.0, "starter": true},
	"backyard_glaze": {"name": "Backyard Glaze", "base": [0, 1, 0], "slots": 2, "value": 1.0, "starter": true},
	"brimstone_rub":  {"name": "Baron's Brimstone Rub", "base": [2, 0, 1], "slots": 3, "value": 1.1},
	"halo_glaze":     {"name": "Halo Honey Glaze", "base": [0, 2, 1], "slots": 3, "value": 1.1},
	"royal_gravy":    {"name": "Royal Marrow Gravy", "base": [1, 0, 2], "slots": 3, "value": 1.1},
	# v0.8.0: one more recipe from each new faction
	"haggle_hash":    {"name": "Haggler's Hash Rub", "base": [1, 1, 1], "slots": 3, "value": 1.1},
	"popcorn_glaze":  {"name": "Buttered Popcorn Glaze", "base": [0, 2, 2], "slots": 3, "value": 1.1},
	"teriyaki_drip":  {"name": "Food Court Teriyaki", "base": [1, 1, 2], "slots": 3, "value": 1.1},
	"solder_rub":     {"name": "Solder Salt Rub", "base": [1, 0, 3], "slots": 3, "value": 1.1},
	"diesel_dust":    {"name": "Diesel Pepper Dust", "base": [3, 0, 1], "slots": 3, "value": 1.1},
	"slag_sear":      {"name": "Slag Sear", "base": [2, 1, 1], "slots": 3, "value": 1.1},
	"hymn_honey":     {"name": "Hymnal Honey", "base": [0, 3, 0], "slots": 3, "value": 1.1},
	"neon_candy":     {"name": "Neon Candy Glaze", "base": [1, 2, 1], "slots": 3, "value": 1.1},
	"ozone_rub":      {"name": "Ozone Rub", "base": [2, 1, 0], "slots": 3, "value": 1.1},
	"rancher_gravy":  {"name": "Rancher's Red-Eye Gravy", "base": [1, 1, 3], "slots": 3, "value": 1.1},
	"spore_butter":   {"name": "Spore Butter Baste", "base": [0, 1, 3], "slots": 3, "value": 1.1},
	"glutton_glaze":  {"name": "Gluttony Glaze", "base": [1, 2, 2], "slots": 3, "value": 1.1},
}

# ======================================================================= facility
## Expansions reveal still plots in pairs.
const EXPANSIONS := [
	{"plots": [2, 3], "cost": {"cash": 400, "scrap": 15}},
	{"plots": [4, 5], "cost": {"cash": 2000, "scrap": 50, "chem": 25}},
	{"plots": [6], "cost": {"cash": 7000, "scrap": 140, "chem": 70, "bits": 70}},     # (v0.9.10: the 8th plot is the Mystery Meat Farm)
]
const PLOT_COUNT := 7                  # v0.9.10: seven still plots (one for each fuel); the eighth is the Mystery Meat Farm
const OPEN_PLOTS_AT_START := 2

## Generic levelled upgrades. cost: {"cash": [base, growth], material: per-level amount}.
## Level 0 = not built for devices whose min is 0.
const UPGRADES := {
	"workbench":  {"name": "Workbench", "where": "shack", "max": 8, "icon": "icon_bench",
				   "desc": "Crafted parts roll higher qualities. Levels 9 to 14 climb to a 75% chance of Malevolent.", "cost": {"cash": [250, 1.7], "scrap": 5}, "band": "scrap"},
	# v0.9.27: the Spice Rack, Sugar Press, Stock Pot and Flavor Overdrive folded into the kitchen's levels
	"kitchen":    {"name": "Sauce Kitchen", "where": "shack", "max": 8, "icon": "icon_kitchen",
				   "desc": "More brewing pots (1 + level/2), faster brews, and the taste dials reach 1 further every 2 levels (to 3). Levels 9 and 10 raise the taste ceiling past 5.", "cost": {"cash": [250, 1.6], "bits": 6, "chem": 3}, "band": "bits"},
	# v0.9.27: the Freezer folded into the Pantry
	"pantry":     {"name": "Pantry", "where": "shack", "max": 8, "icon": "icon_pantry",
				   "desc": "+20 ingredient storage per type per level (+50 a level past 8), and each of the first 5 levels halves how fast raw meat spoils.", "cost": {"cash": [200, 1.6], "bits": 4, "chem": 2}, "band": "bits"},
	"shed":       {"name": "Storage Shed", "where": "yard", "max": 8, "icon": "icon_shed",
				   "desc": "+350 storage per material per level (+2,500 a level in levels 9-14, +15,000 a level in deep vault levels 15-24).", "cost": {"cash": [200, 1.55], "scrap": 8}, "band": "scrap", "deep": 10},
	# v0.9.27: the Scrap Sifter, Rendering Vat and Sludge Drip folded into one Salvage Yard
	"yard":       {"name": "Salvage Yard", "where": "yard", "max": 10, "icon": "icon_scrap",
				   "desc": "Sifts, renders and drips +6 of every material per hour per level (+18 a level past 10).", "cost": {"cash": [700, 1.5], "scrap": 5, "bits": 5, "chem": 5}, "band": ["scrap", "bits", "chem"]},
	"catnip":     {"name": "Catnip Plant", "where": "yard", "max": 10, "icon": "icon_catnip",
				   "desc": "Cats arrive 25% faster per level.", "cost": {"cash": [100, 1.55], "bits": 3}, "band": "bits"},
	"smoker":     {"name": "Smoker", "where": "garage", "max": 10, "icon": "icon_smoker",
				   "desc": "+40 cuts cooked per run per level.", "cost": {"cash": [250, 1.55], "scrap": 6}, "band": "scrap"},
	"engine":     {"name": "Engine", "where": "garage", "max": 5, "icon": "icon_wagon",
				   "desc": "Range: reach farther destinations.", "cost": {"cash": [500, 2.2], "scrap": 20}},
	"counter":    {"name": "Serving Counter", "where": "garage", "max": 10, "icon": "icon_counter",
				   "desc": "Every cut sells for 5% more per level.", "cost": {"cash": [200, 1.55], "bits": 5}, "band": "bits"},
	# v0.12.0: late-game Workbench, Truck/Armor Bay, and Crew non-combat upgrades
	"anvil":        {"name": "Master Anvil", "where": "shack", "max": 5, "icon": "icon_bench",
				     "desc": "Unlocks +1 extra Temper ceiling per level on Tier 5 parts (up to +15).", "cost": {"cash": [150000, 2.2], "scrap": 150, "chem": 100}},
	"calibration":  {"name": "Precision Calibration", "where": "shack", "max": 8, "icon": "icon_filter",
				     "desc": "Raises minimum rolled affix floor by +5% per level (up to 40% of range) and adds +1% per Optimize step.", "cost": {"cash": [8000, 1.85], "chem": 25, "scrap": 20}},
	"plating":      {"name": "Reinforced Plating", "where": "garage", "max": 10, "icon": "icon_armor",
				     "desc": "+1.0 Armor pool and +0.10/s Armor regen per level on the truck roof.", "cost": {"cash": [4000, 1.75], "scrap": 25}, "band": "scrap"},
	"vitality":     {"name": "Mutant Heart Conditioning", "where": "garage", "max": 8, "icon": "icon_meat",
				     "desc": "+1 maximum Pig HP per level (from 10 up to 18 hearts).", "cost": {"cash": [12000, 2.0], "bits": 40, "chem": 20}},
	"winch":        {"name": "Turbo Extraction Winch", "where": "garage", "max": 10, "icon": "icon_wagon",
				     "desc": "Extraction truck arrives 3.5% faster per level (up to 35% faster).", "cost": {"cash": [5000, 1.75], "scrap": 30, "chem": 15}},
	"crew":         {"name": "Crew Training", "where": "cats", "max": 10, "icon": "icon_cat",
				     "desc": "Boosts crew run hauls by +5%, speeds between-run turnaround by 6%, and lowers crew Shoggoth meat tax per level (combat stats stay 1:1 with yours).", "cost": {"cash": [1200, 1.7], "bits": 10, "scrap": 8}, "band": "bits"},
	"cat_queue":    {"name": "Bigger Counter", "where": "cats", "max": 6, "icon": "icon_cat",
				     "desc": "+5 cats can wait in line per level.", "cost": {"cash": [150, 1.6], "scrap": 3}, "band": "scrap"},
	# v0.9.7: high-fives the cat on the counter by itself, at half the rate cats arrive
	"five_machine": {"name": "High-Five Machine", "where": "cats", "max": 3, "icon": "icon_cat",
				     "desc": "A spring-loaded paw high-fives the cat on the counter by itself (offline too): at half the rate cats arrive, three quarters at level 2, as fast as they come at level 3. Its high fives pay the plain amount; yours pay half again as much. Coats you pick are set aside on a shelf for you.",
				     "cost": {"cash": [3000, 4.0], "scrap": 40, "bits": 20}},
}

## v0.9.27: buildings folded away. A save that had them gets their Sprinkles back (the materials are
## spent); the three vats' levels become the Salvage Yard's (the highest of the three).
const RETIRED_UPGRADES := {
	"freezer":      {"name": "Freezer", "cost": {"cash": [300, 1.7], "scrap": 8, "chem": 4}, "max": 5, "into": "pantry"},
	"vat_scrap":    {"name": "Scrap Sifter", "cost": {"cash": [300, 1.5], "scrap": 6}, "max": 10, "band": "scrap", "into": "yard"},
	"vat_bits":     {"name": "Rendering Vat", "cost": {"cash": [300, 1.5], "bits": 6}, "max": 10, "band": "bits", "into": "yard"},
	"vat_chem":     {"name": "Sludge Drip", "cost": {"cash": [300, 1.5], "chem": 6}, "max": 10, "band": "chem", "into": "yard"},
	"taste_spicy":  {"name": "Spice Rack", "cost": {"cash": [300, 1.9], "chem": 5}, "max": 3, "into": "kitchen"},
	"taste_sweet":  {"name": "Sugar Press", "cost": {"cash": [300, 1.9], "bits": 5}, "max": 3, "into": "kitchen"},
	"taste_savory": {"name": "Stock Pot", "cost": {"cash": [300, 1.9], "scrap": 5}, "max": 3, "into": "kitchen"},
	"cap_breaker":  {"name": "Flavor Overdrive", "cost": {"cash": [4000, 3.0], "chem": 40}, "max": 2, "into": "kitchen"},
}

## v0.8.2: the second band. A building with "band" (its material, or a list of them) goes BAND_LEVELS
## past its max (v0.9.27: six levels, was ten; no Shards). Level max+k-1 -> max+k costs the last
## first-band level's Sprinkles x BAND_CASH_MULT x BAND_CASH_STEP^(k-1), plus BAND_MAT_PER_LEVEL x k
## of each of its materials.
const BAND_LEVELS := 6
const BAND_CASH_MULT := 2.0
const BAND_CASH_STEP := 1.25
const BAND_MAT_PER_LEVEL := 60


static func upgrade_top(id: String) -> int:
	var u: Dictionary = UPGRADES[id]
	return int(u["max"]) + (BAND_LEVELS if u.has("band") else 0) + int(u.get("deep", 0))


## Cost of the third deep band (levels past max + BAND_LEVELS).
static func deep_cost(id: String, level: int) -> Dictionary:
	var u: Dictionary = UPGRADES[id]
	var base_top := int(u["max"]) + (BAND_LEVELS if u.has("band") else 0)
	var k := maxi(1, level - base_top + 1)
	var out := {"cash": int(round(120000.0 * pow(1.6, k - 1)))}
	for m in band_mats(id):
		out[String(m)] = 500 * k
	return out


## The materials a building's second band asks for.
static func band_mats(id: String) -> Array:
	var b = UPGRADES[id].get("band", null)
	if b == null:
		return []
	return b.duplicate() if b is Array else [String(b)]


## The cost of the next level from `level` (>= max) in the second band.
static func band_cost(id: String, level: int) -> Dictionary:
	var u: Dictionary = UPGRADES[id]
	var mx := int(u["max"])
	var k := level - mx + 1
	var last: Dictionary = cost_at(u["cost"], mx - 1)
	var out := {"cash": int(round(float(last.get("cash", 0)) * BAND_CASH_MULT * pow(BAND_CASH_STEP, k - 1)))}
	for m in band_mats(id):
		out[String(m)] = BAND_MAT_PER_LEVEL * k
	return out


## v0.9.50: every coat has a small table of what it pays, drawn from by weight:
##   pays: [[kind, weight, {…}]] with kinds cash, mat (mat, x), ingredient, rare_ingredient, favor, shards,
##   exomat, boost (boost: meat | salvage) and choice (the rarest cat: you pick one of three).
## v0.9.88: no cat brings a part. New kinds: mutant (type: whose material), place (the material of the place
## set on the Map), trophy (that place's) and ichor. A salvage boost is now a MATERIAL boost.
## "rare" coats grow likelier with your best threat (Balance.CAT_RARE_*). The ids are the old coats', so
## saves, hired cats and the crew's knacks carry over; the names are the new art's.
const CATS := {
	"long":     {"name": "Persian cat", "weight": 26.0, "group": "long", "art": "cat_long",
		"pays": [["cash", 70, {}], ["boost", 15, {"boost": "meat"}], ["mutant", 15, {"type": "shambler"}]]},
	"short":    {"name": "Tabby cat", "weight": 16.0, "group": "short", "art": "cat_short",
		"pays": [["mat", 55, {"mat": "scrap"}], ["mutant", 30, {"type": "scrapper"}], ["cash", 15, {}]]},
	"glow":     {"name": "Moss cat", "weight": 14.0, "group": "short", "art": "cat_glow",
		"pays": [["mat", 55, {"mat": "chem"}], ["mutant", 30, {"type": "glowbag"}], ["ingredient", 15, {}]]},
	"mutant":   {"name": "Six-eyed cat", "weight": 14.0, "group": "short", "art": "cat_mutant",
		"pays": [["mat", 55, {"mat": "bits"}], ["mutant", 30, {"type": "skitter"}], ["mat", 15, {"mat": "scrap"}]]},
	"hairless": {"name": "Sphynx cat", "weight": 14.0, "group": "odd", "art": "cat_hairless",
		"pays": [["ingredient", 55, {}], ["rare_ingredient", 25, {}], ["mutant", 20, {"type": "hulk", "x": 0.5}]]},
	"calico":   {"name": "Siamese cat", "weight": 7.0, "group": "odd", "art": "cat_calico",
		"pays": [["rare_ingredient", 45, {}], ["favor", 30, {}], ["place", 25, {}]]},
	"tuxedo":   {"name": "Blue cat", "weight": 5.0, "group": "rare", "rare": true, "art": "cat_tuxedo",
		"pays": [["favor", 40, {"x": 2.0}], ["place", 35, {"x": 2.0}], ["rare_ingredient", 25, {"x": 2.0}]]},
	"red":      {"name": "Crimson cat", "weight": 5.0, "group": "rare", "rare": true, "art": "cat_red",
		"pays": [["place", 60, {"x": 3.0}], ["exomat", 40, {"x": 2.0}]]},
	"radiant":  {"name": "Veined cat", "weight": 4.0, "group": "rare", "rare": true, "art": "cat_radiant",
		"pays": [["mat", 50, {"mat": "chem", "x": 4.0}], ["boost", 50, {"boost": "salvage"}]]},
	"cyclops":  {"name": "Cyclops cat", "weight": 4.0, "group": "rare", "rare": true, "art": "cat_cyclops",
		"pays": [["boost", 60, {"boost": "salvage"}], ["exomat", 40, {}]]},
	"hoarder":  {"name": "Spirit cat", "weight": 3.0, "group": "rare", "rare": true, "art": "cat_hoarder",
		"pays": [["exomat", 60, {"x": 2.0}], ["trophy", 40, {}]]},
	"eldritch": {"name": "Cinder cat", "weight": 1.0, "group": "rare", "rare": true, "art": "cat_eldritch",
		"pays": [["choice", 100, {}]]},
}
## The Cinder cat's three offers (v0.9.88: five trophies of the place set on the Map, exotic material, or one
## Black Ichor; it was a keystone, exotic material or a Malevolent part).
const CAT_CHOICES := ["trophies", "exopile", "ichor"]
const CAT_CHOICE_NAMES := {"trophies": "FIVE TROPHIES", "exopile": "EXOTIC MATERIAL", "ichor": "BLACK ICHOR"}
const CAT_CHOICE_TROPHIES := 5

## Cat lures (v0.9.50: one a coat, sold once you have met that coat): owned once, then pick one to be active.
static var LURES := _lures()


static func _lures() -> Dictionary:
	var names := {"long": "Brushed Yarn", "short": "Laser Pointer", "hairless": "Glowing Fish"}
	var out := {}
	for c in CATS:
		out["lure_" + c] = {"name": names.get(c, "%s lure" % String(CATS[c]["name"]).trim_suffix(" cat")), "coat": c, "cost": {"cash": 250},
			"desc": "%ss show up 3x as often." % CATS[c]["name"]}
	return out

## v0.7.0: a hired cat's coat is its knack on expeditions.
## text: the full line (tooltips, the planner); short: the crew card.
const CREW_PERKS := {
	"long":     {"text": "Brings home 25% more meat", "short": "+25% meat", "meat": 0.25},
	"short":    {"text": "+50% Scrap Metal", "short": "+50% Scrap Metal", "mat": "scrap", "mat_bonus": 0.5},
	"glow":     {"text": "+50% Chemicals", "short": "+50% Chemicals", "mat": "chem", "mat_bonus": 0.5},
	"mutant":   {"text": "+50% Mutant Bits", "short": "+50% Mutant Bits", "mat": "bits", "mat_bonus": 0.5},
	"hairless": {"text": "Twice the sauce ingredients", "short": "2x ingredients", "ingredients": 1.0},
	"calico":   {"text": "1 in 4 ingredients it finds is a rare one", "short": "Rare ingredients", "rare_share": 0.25},
	"tuxedo":   {"text": "Brings twice the place's material", "short": "2x place material", "place": 1.0},
	"radiant":  {"text": "Elite Chemicals from threat 10 (not 15), twice as often", "short": "Chemicals from threat 10", "mutagen_from": 10, "mutagen": 1.0},
	"hoarder":  {"text": "Exotic materials drop twice as often on its trips", "short": "2x exotic materials", "exo": 1.0},
	"eldritch": {"text": "Brings the place's trophy: about one every four hours out", "short": "Trophies", "trophy": 0.25},
	# v0.9.50: the two new coats
	"red":      {"text": "Brings 50% more mutant materials", "short": "+50% mutant materials", "mutants": 0.5},
	"cyclops":  {"text": "25% more meat and 25% more mutant materials", "short": "+25% meat and mutant materials", "meat": 0.25, "mutants": 0.25},
}

## v0.9.29 (F1): a cat rolls one trait when it's hired; with its coat's knack, it's what makes cats differ.
##   hold: threat levels it holds more (or fewer); hold_theme: more on that theme's maps;
##   meat / named: more meat / more place and mutant materials on its trips; pace_short / pace_long: faster 15- and 60-minute / 4- and 8-hour trips.
const CREW_TRAITS := {
	"brave":     {"name": "Brave",     "text": "+15% haul across all run drops", "haul": 0.15, "hold": 3.0},
	"glutton":   {"name": "Glutton",   "text": "Brings home 50% more raw meat", "meat": 0.50, "hold": -1.0},
	"scrounger": {"name": "Scrounger", "text": "Brings 50% more place and mutant materials", "named": 0.50},
	"sprinter":  {"name": "Sprinter",  "text": "Halves rest time between off-screen runs", "rest_mult": 0.50, "pace_short": 1.5},
	"nightcat":  {"name": "Nightcat",  "text": "Halves the Shoggoth's meat tax on its runs", "tax_mult": 0.50, "pace_long": 1.34},
	"plated":    {"name": "Plated",    "text": "+35% haul on Armor destinations", "theme_haul": "armor", "theme_bonus": 0.35, "hold_theme": "armor", "hold_bonus": 3.0},
	"shielded":  {"name": "Shielded",  "text": "+35% haul on Shield destinations", "theme_haul": "shield", "theme_bonus": 0.35, "hold_theme": "shield", "hold_bonus": 3.0},
	"wader":     {"name": "Wader",     "text": "+35% haul on Health destinations", "theme_haul": "health", "theme_bonus": 0.35, "hold_theme": "health", "hold_bonus": 3.0},
}
const TRAIT_ORDER := ["brave", "glutton", "scrounger", "sprinter", "nightcat", "plated", "shielded", "wader"]

const CREW_NAMES := ["Whiskers", "Mittens", "Biscuit", "Cinder", "Soot", "Ember", "Gristle", "Marrow",
	"Smudge", "Clawdia", "Pickles", "Rusty", "Chonk", "Sizzle", "Brisket", "Tater", "Ash", "Mr. Bones",
	"Sarge", "Nugget", "Scorch", "Paws", "Tinder", "Jerky", "Mopsy", "Grill Sergeant", "Baron", "Flicker"]


## cost at a given current level: cash grows geometrically, materials linearly.
static func cost_at(cost: Dictionary, level: int) -> Dictionary:
	var out := {}
	for k in cost:
		var v = cost[k]
		if v is Array:
			out[k] = int(round(float(v[0]) * pow(float(v[1]), level)))
		else:
			out[k] = int(round(float(v) * (level + 1)))
	return out
