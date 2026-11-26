class_name BuildAds
extends RefCounted
## The SHOWROOM (v0.7.9). Advertisements for flamethrowers that are really the balance lab's finished builds,
## each with a plain account of how it works and the parts that make it.
##
## v0.9.41: rebuilt from scratch for the finished build: FIVE pieces of one set, ONE keystone and ONE exotic.
## The lab picked them (tools/showroom/build_search.py: for every set, each fuel, then each keystone its style
## feeds, then that fuel's exotics; the two best with different first fuels) and tools/showroom/make_ads.py
## wrote them here. The Showroom stocks two of each style at a time (GameState.showroom), new stock every run.
##
## A build: a style, a set (five pieces, on the build's own lanes), a lane for every slot, a keystone (slot, id)
## or none, its exotic ("upgrade": {exotic, gain}: the gain is the lab's, against the same build with a plain
## part in that slot), fuels (the first is the signature), three affixes on every part and a home map.
##
## lab / lab5: the threat a robot pig held at the build's home map from a start at 16, every part at T4 / T5
## Malevolent with near-perfect rolls (mean of seeds 601, 602 and 603, tools/showroom/builds0972.json: every build
## flown again in v0.9.72 on the game as it stood, tools/balance/ads0972.py).

const ARCH_ORDER := ["Brawler", "Lancer", "Furnace", "Miser", "Juggler"]
const ARCH_COLOR := {
	"Brawler": "ff6a2a", "Lancer": "4fe0ff", "Furnace": "ffc93a", "Miser": "8fe06a", "Juggler": "d08cff",
	"Custom": "ffb0d8",                  # v0.8.8: your own builds
}
const ARCH_BLURB := {
	"Brawler": "up close and in the crowd",
	"Lancer": "long reach, one target at a time",
	"Furnace": "runs hot and holds the trigger",
	"Miser": "cheap fuel, long burns, cool head",
	"Juggler": "many tanks, many swaps",
	"Custom": "built to your own spec",
}
const SET_NEEDS := 5                 # v0.9.41: pieces that turn on every bonus, the five-piece one included (it was 4)
const LAB_START := 16                # the lab runs start at this threat
const FINE_PRINT := "*Lab results: a robot pig wearing five set pieces, the keystone and the exotic, every part at %s Malevolent with near-perfect rolls, starting at threat %d at the build's home map, bosses, fuel reactions and all. Your results may vary. Not a toy. Do not refuel near open flame. Do not taste the Lard. Mutants were harmed in the making of this advertisement."

const ADS := [
	{
		"id": "deep_fryer_fryer", "product": "Fry Station Fried Stiff", "arch": "Brawler",
		"tagline": "Golden, crisp and not going anywhere.",
		"pitch": "Works at arm's length and nowhere else. The closer they get, the worse it goes for them, and the meat sells itself. This one runs Fryer Oil and is built around the Batter Mitt.",
		"how": [
			"Deep Fryer set, five pieces: Kills drop +25% raw meat; +40% stack damage; +150% stack damage within 220 px; BATTERED: mutants within 220 px take +8% per stack on them (up to +300%). Five pieces: the FLARE-UP, a chance for a close volley to hit harder and cost no fuel.",
			"Feeding Frenzy keystone (nozzle): A kill streak: every kill adds +10% to all your stacks (an elite counts five), up to +250%. A Bloom nozzle under it: cone x2, +220% stack damage within 280 px, -20% heat. After 6 s without a kill the streak drains, four kills' worth a second.",
			"Batter Mitt, the exotic (shroud): FRIED STIFF. A mutant Fryer Oil touched in the last 3 s is slowed 60%.",
			"Fryer Oil's kills come out fried and sell for more. With it, Rendered Lard. Home: the The Flesh Farms.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Vent Cowl shroud (Letting go above 50% heat vents it, burning everything within 120 px).",
		],
		"set": "deep_fryer", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["potent", "recycling", "sticky"],
		"lab": 31.10, "lab5": 34.90, "upgrade": {"exotic": "exo_fryer_shroud_1", "gain": 5.20, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep the kills coming inside 280 px. Six seconds without one and the streak drains. Let them come inside 280 px first.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "deep_fryer_lard", "product": "Fry Station Rendering", "arch": "Brawler",
		"tagline": "The big ones fill the tank back up.",
		"pitch": "Works at arm's length and nowhere else. The closer they get, the worse it goes for them, and the meat sells itself. This one runs Rendered Lard and is built around the Schmaltz Aorta.",
		"how": [
			"Deep Fryer set, five pieces: Kills drop +25% raw meat; +40% stack damage; +150% stack damage within 220 px; BATTERED: mutants within 220 px take +8% per stack on them (up to +300%). Five pieces: the FLARE-UP, a chance for a close volley to hit harder and cost no fuel.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Schmaltz Aorta, the exotic (fuel line): RENDERING. Lard bites armor at x2 and shields at x1. A mutant that dies with Lard on it puts fuel back in the tank, more from a big one.",
			"Rendered Lard runs cool and sticks to flesh. With it, Fryer Oil. Home: the The Flesh Farms.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Bloom nozzle (Cone x2, +220% stack damage within 280 px, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Distiller filter (Stack damage x1.5), Vent Cowl shroud (Letting go above 50% heat vents it, burning everything within 120 px).",
		],
		"set": "deep_fryer", "dest": "flesh_farms", "fuels": ["fuel_lard", "fuel_fryer"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 29.70, "lab5": 34.20, "upgrade": {"exotic": "exo_lard_line_3", "gain": 2.00, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest. Let them come inside 280 px first.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "grease_napalm", "product": "Grease Monkey Ferment", "arch": "Brawler",
		"tagline": "Aged in the tank until it eats plating.",
		"pitch": "One goes up, and the blast lights the ones beside it. Sold to people who like a crowd. This one runs Swamp Napalm and is built around the Swamp-King Altar.",
		"how": [
			"Grease Fire set, five pieces: Stacks +60% damage; Kills splash 2 stacks nearby; GREASE FIRE: kills explode for 6 stacks in a wide blast; +60% stack damage. Five pieces: the FLARE-UP, a chance for a close volley to hit harder and cost no fuel.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Swamp-King Altar, the exotic (chassis): FERMENT. Napalm ferments in the tank into acid: it bites shields and armor at x1.3.",
			"Swamp Napalm sticks, spreads and burns the longest. With it, Rocket Hooch. Home: the Smokehouse Outskirts.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Bloom nozzle (Cone x2, +220% stack damage within 280 px, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Distiller filter (Stack damage x1.5), Vent Cowl shroud (Letting go above 50% heat vents it, burning everything within 120 px).",
		],
		"set": "grease", "dest": "outskirts", "fuels": ["fuel_napalm", "fuel_hooch"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 31.80, "lab5": 35.40, "upgrade": {"exotic": "exo_napalm_chassis_3", "gain": 1.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest. Let them come inside 280 px first.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "grease_thermite", "product": "Grease Monkey Heat Sink", "arch": "Brawler",
		"tagline": "Past half heat it burns the fever, not the fuel.",
		"pitch": "One goes up, and the blast lights the ones beside it. Sold to people who like a crowd. This one runs Thermite Slurry and is built around the Forge-Heart Altar.",
		"how": [
			"Grease Fire set, five pieces: Stacks +60% damage; Kills splash 2 stacks nearby; GREASE FIRE: kills explode for 6 stacks in a wide blast; +60% stack damage. Five pieces: the FLARE-UP, a chance for a close volley to hit harder and cost no fuel.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Forge-Heart Altar, the exotic (chassis): HEAT SINK. Above half heat Thermite burns the gun's heat instead of fuel, and hits +50%.",
			"Thermite Slurry runs hot and eats armor. With it, Rocket Hooch. Home: the Smokehouse Outskirts.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Bloom nozzle (Cone x2, +220% stack damage within 280 px, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Distiller filter (Stack damage x1.5), Vent Cowl shroud (Letting go above 50% heat vents it, burning everything within 120 px).",
		],
		"set": "grease", "dest": "outskirts", "fuels": ["fuel_thermite", "fuel_hooch"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 28.70, "lab5": 32.90, "upgrade": {"exotic": "exo_thermite_chassis_3", "gain": 0.80, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest. Let them come inside 280 px first.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "oven_mitts_lard", "product": "Oven Mitts Greased Feed", "arch": "Brawler",
		"tagline": "Every four seconds it clears its throat.",
		"pitch": "For when they reach you anyway. The well-done ones cannot bite, and one killing blow a run does not count. This one runs Rendered Lard and is built around the Schmaltz Altar.",
		"how": [
			"Oven Mitts set, five pieces: The pig heals 1 HP each time the threat level rises; COOKED: a mutant carrying 30 or more stacks does no damage when it reaches you, at most one every 3 s. A boss carrying them misses one bite in five; SECOND WIND: once a run, a hit that would kill you leaves you at 3 HP with full armor and lights everything near the truck.",
			"Feeding Frenzy keystone (nozzle): A kill streak: every kill adds +10% to all your stacks (an elite counts five), up to +250%. A Bloom nozzle under it: cone x2, +220% stack damage within 280 px, -20% heat. After 6 s without a kill the streak drains, four kills' worth a second.",
			"Schmaltz Altar, the exotic (chassis): GREASED FEED. Every 4 s the feed coughs grease over the cone: 12 Lard stacks, a 0.25 s stun and a 60% slow for 3 s.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite Slurry. Home: the Rust Flats.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Vent Cowl shroud (Letting go above 50% heat vents it, burning everything within 120 px).",
		],
		"set": "oven_mitts", "dest": "rust_flats", "fuels": ["fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["potent", "recycling", "sticky"],
		"lab": 29.10, "lab5": 33.70, "upgrade": {"exotic": "exo_lard_chassis_3", "gain": 3.90, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep the kills coming inside 280 px. Six seconds without one and the streak drains. Let them come inside 280 px first.", "channels": [["gun stacks", 97]],
	},
	{
		"id": "oven_mitts_rad", "product": "Oven Mitts Radiation Sickness", "arch": "Brawler",
		"tagline": "One dose. It only gets worse for them.",
		"pitch": "For when they reach you anyway. The well-done ones cannot bite, and one killing blow a run does not count. This one runs Rad Syrup and is built around the Half-Life Altar.",
		"how": [
			"Oven Mitts set, five pieces: The pig heals 1 HP each time the threat level rises; COOKED: a mutant carrying 30 or more stacks does no damage when it reaches you, at most one every 3 s. A boss carrying them misses one bite in five; SECOND WIND: once a run, a hit that would kill you leaves you at 3 HP with full armor and lights everything near the truck.",
			"Feeding Frenzy keystone (nozzle): A kill streak: every kill adds +10% to all your stacks (an elite counts five), up to +250%. A Bloom nozzle under it: cone x2, +220% stack damage within 280 px, -20% heat. After 6 s without a kill the streak drains, four kills' worth a second.",
			"Half-Life Altar, the exotic (chassis): RADIATION SICKNESS. From its first dose a mutant sickens every 2 s: 12% slower and +48% from everything each time, down to half speed and +200%.",
			"Rad Syrup hits harder the longer it clings. With it, Thermite Slurry. Home: the Rust Flats.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Vent Cowl shroud (Letting go above 50% heat vents it, burning everything within 120 px).",
		],
		"set": "oven_mitts", "dest": "rust_flats", "fuels": ["fuel_rad", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["potent", "recycling", "sticky"],
		"lab": 30.40, "lab5": 36.90, "upgrade": {"exotic": "exo_rad_chassis_3", "gain": 5.20, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep the kills coming inside 280 px. Six seconds without one and the streak drains. Let them come inside 280 px first.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "whole_hog_napalm", "product": "Whole Hog Ferment", "arch": "Brawler",
		"tagline": "Aged in the tank until it eats plating.",
		"pitch": "Every kill drops its materials and every boss pays twice. It fights for the haul. This one runs Swamp Napalm and is built around the Swamp-King Altar.",
		"how": [
			"Whole Hog set, five pieces: Every kill drops its materials; Elites and bosses drop their hoard twice (not the meat); NOSE TO TAIL: a run that gets out brings one more of the place's trophy for every boss killed.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Swamp-King Altar, the exotic (chassis): FERMENT. Napalm ferments in the tank into acid: it bites shields and armor at x1.3.",
			"Swamp Napalm sticks, spreads and burns the longest. With it, Rendered Lard. Home: the The Flesh Farms.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Bloom nozzle (Cone x2, +220% stack damage within 280 px, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Distiller filter (Stack damage x1.5), Vent Cowl shroud (Letting go above 50% heat vents it, burning everything within 120 px).",
		],
		"set": "whole_hog", "dest": "flesh_farms", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 30.20, "lab5": 32.50, "upgrade": {"exotic": "exo_napalm_chassis_3", "gain": 0.80, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest. Let them come inside 280 px first.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "whole_hog_thermite", "product": "Whole Hog Cracked Open", "arch": "Brawler",
		"tagline": "One plate goes and the rest follow.",
		"pitch": "Every kill drops its materials and every boss pays twice. It fights for the haul. This one runs Thermite Slurry and is built around the Crucible Sieve.",
		"how": [
			"Whole Hog set, five pieces: Every kill drops its materials; Elites and bosses drop their hoard twice (not the meat); NOSE TO TAIL: a run that gets out brings one more of the place's trophy for every boss killed.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Crucible Sieve, the exotic (filter): CRACKED OPEN. Armor Thermite breaks stuns everything within 160 px for 2 s, and that mutant is cracked open for good: it takes 200% more from everything, after every other bonus. A boss is cracked open as soon as Thermite has its armor under 50%. The break jumps: the weakest armor within reach breaks the same way, up to 4 in a row (a boss's armor loses 15% instead, and stops it).",
			"Thermite Slurry runs hot and eats armor. With it, Rendered Lard. Home: the The Flesh Farms.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Bloom nozzle (Cone x2, +220% stack damage within 280 px, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Distiller filter (Stack damage x1.5), Vent Cowl shroud (Letting go above 50% heat vents it, burning everything within 120 px).",
		],
		"set": "whole_hog", "dest": "flesh_farms", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 27.20, "lab5": 29.50, "upgrade": {"exotic": "exo_thermite_filter_2", "gain": 0.80, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest. Let them come inside 280 px first.", "channels": [["Flashpoint", 87], ["the exotic", 13]],
	},
	{
		"id": "meltdown_hooch", "product": "Meltdown Kick", "arch": "Lancer",
		"tagline": "Fifty units in, the tank has an opinion.",
		"pitch": "A long barrel with a grudge against anything big. Elites and bosses get the gun's full attention, twice over. This one runs Rocket Hooch and is built around the Rocket Altar.",
		"how": [
			"Meltdown set, five pieces: Aging fuels (Rad Syrup) age 25% faster, +20% vs elites and bosses, and +20% stack damage beyond 300 px; Elites and bosses take +25% more from every fuel, and every stack the gun lands on them hits twice as hard; CRITICAL MASS: a mutant carrying 30+ stacks of one fuel takes +50% from every burn. Five pieces: LONG SHOT.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Rocket Altar, the exotic (chassis): KICK. Every 50 units of Hooch the tank kicks: everything in the cone takes 36 extra stacks and a 0.4 s stun.",
			"Rocket Hooch burns hot, short and against everything. With it, Ion Gel. Home: the Reactor Row.",
			"The pieces sit on: Capillary fuel line (+35% stack damage, -20% heat), Lance nozzle (Range x1.2, +40% burn duration, and +110% on what stands beyond the long-range line (450 px)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "meltdown", "dest": "reactor_row", "fuels": ["fuel_hooch", "fuel_ion"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "saddle", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 29.30, "lab5": 32.50, "upgrade": {"exotic": "exo_hooch_chassis_3", "gain": 2.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest. Stand off: it pays beyond 450 px.", "channels": [["Flashpoint", 97]],
	},
	{
		"id": "meltdown_ion", "product": "Meltdown Pulse", "arch": "Lancer",
		"tagline": "Two seconds of nothing, then all of it.",
		"pitch": "A long barrel with a grudge against anything big. Elites and bosses get the gun's full attention, twice over. This one runs Ion Gel and is built around the Capacitor Bellows.",
		"how": [
			"Meltdown set, five pieces: Aging fuels (Rad Syrup) age 25% faster, +20% vs elites and bosses, and +20% stack damage beyond 300 px; Elites and bosses take +25% more from every fuel, and every stack the gun lands on them hits twice as hard; CRITICAL MASS: a mutant carrying 30+ stacks of one fuel takes +50% from every burn. Five pieces: LONG SHOT.",
			"Can Opener keystone (fuel line): Shields, armor and health all take your fuel's best multiplier, and 30% more: whatever the fuel is good against, it is good against everything. It takes the fuel line's slot: no line lane's benefit.",
			"Capacitor Bellows, the exotic (pump): PULSE. Ion Gel charges for 2 s and fires it all at once in a double cone at +150%, with a half-second stun.",
			"Ion Gel pops shields. With it, Rocket Hooch. Home: the Reactor Row.",
			"The pieces sit on: Lance nozzle (Range x1.2, +40% burn duration, and +110% on what stands beyond the long-range line (450 px)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Stoker igniter (Each stack on a mutant past its 10th adds +0.8% to all its stacks (up to +20%)), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "meltdown", "dest": "reactor_row", "fuels": ["fuel_ion", "fuel_hooch"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "saddle", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["line", "can_opener"], "aff": ["potent", "recycling", "sticky"],
		"lab": 32.00, "lab5": 34.20, "upgrade": {"exotic": "exo_ion_pump_2", "gain": 1.60, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Hold the flame on one target until it drops. Stacks pile up, and the fuel bites every pool alike. Stand off: it pays beyond 450 px.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "nutcracker_ion", "product": "Nutcracker Static Field", "arch": "Lancer",
		"tagline": "Personal space, enforced every two and a half seconds.",
		"pitch": "Break one shell and the ones next to it crack. Break those and it keeps going. This one runs Ion Gel and is built around the Static Mitt.",
		"how": [
			"Nutcracker set, five pieces: A broken shield drops Chemicals and broken armor drops Scrap; +40% vs shields and armor; A shell that breaks bursts: 60% of it comes off the same shell of mutants within 120 px; CRACK: the burst is 120%, and a shell a burst breaks bursts too.",
			"Can Opener keystone (fuel line): Shields, armor and health all take your fuel's best multiplier, and 30% more: whatever the fuel is good against, it is good against everything. It takes the fuel line's slot: no line lane's benefit.",
			"Static Mitt, the exotic (shroud): STATIC FIELD. Every 2.5 s, 35 Ion stacks and a 1.5 s stun on everything within 300 px of the pig.",
			"Ion Gel pops shields. With it, Thermite Slurry. Home: the Tank Graveyard.",
			"The pieces sit on: Lance nozzle (Range x1.2, +40% burn duration, and +110% on what stands beyond the long-range line (450 px)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Stoker igniter (Each stack on a mutant past its 10th adds +0.8% to all its stacks (up to +20%)), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "nutcracker", "dest": "tank_graveyard", "fuels": ["fuel_ion", "fuel_thermite"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "saddle", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["line", "can_opener"], "aff": ["potent", "recycling", "sticky"],
		"lab": 27.10, "lab5": 31.00, "upgrade": {"exotic": "exo_ion_shroud_1", "gain": 2.40, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Hold the flame on one target until it drops. Stacks pile up, and the fuel bites every pool alike. Stand off: it pays beyond 450 px.", "channels": [["gun stacks", 65], ["the set", 33]],
	},
	{
		"id": "nutcracker_thermite", "product": "Nutcracker Lance", "arch": "Lancer",
		"tagline": "Narrow, long, and through the plating.",
		"pitch": "Break one shell and the ones next to it crack. Break those and it keeps going. This one runs Thermite Slurry and is built around the Forge-Heart Throat.",
		"how": [
			"Nutcracker set, five pieces: A broken shield drops Chemicals and broken armor drops Scrap; +40% vs shields and armor; A shell that breaks bursts: 60% of it comes off the same shell of mutants within 120 px; CRACK: the burst is 120%, and a shell a burst breaks bursts too.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Forge-Heart Throat, the exotic (nozzle): LANCE. The cone narrows to 67% of its width and reaches 40% further; everything in the line takes +60%, and its armor x3.5.",
			"Thermite Slurry runs hot and eats armor. With it, Rocket Hooch. Home: the Tank Graveyard.",
			"The pieces sit on: Capillary fuel line (+35% stack damage, -20% heat), Lance nozzle (Range x1.2, +40% burn duration, and +110% on what stands beyond the long-range line (450 px)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "nutcracker", "dest": "tank_graveyard", "fuels": ["fuel_thermite", "fuel_hooch"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "saddle", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 28.40, "lab5": 32.70, "upgrade": {"exotic": "exo_thermite_nozzle_3", "gain": 3.80, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest. Stand off: it pays beyond 450 px.", "channels": [["the set", 57], ["Flashpoint", 43]],
	},
	{
		"id": "tesla_hooch", "product": "Coilworks Kick", "arch": "Lancer",
		"tagline": "Fifty units in, the tank has an opinion.",
		"pitch": "One hit, seven mutants. And when there is only one left standing, the arc comes back for it. This one runs Rocket Hooch and is built around the Rocket Altar.",
		"how": [
			"Tesla Coilworks set, five pieces: +30% vs shields; Breaking a shield stuns for 1 s; ARC: every hit chains to 6 nearby mutants, and chained stacks deal +100%. A link with no mutant to jump to arcs back onto the one that was hit, at half strength. Five pieces: LONG SHOT.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Rocket Altar, the exotic (chassis): KICK. Every 50 units of Hooch the tank kicks: everything in the cone takes 36 extra stacks and a 0.4 s stun.",
			"Rocket Hooch burns hot, short and against everything. With it, Ion Gel. Home: the Glow Crater.",
			"The pieces sit on: Capillary fuel line (+35% stack damage, -20% heat), Lance nozzle (Range x1.2, +40% burn duration, and +110% on what stands beyond the long-range line (450 px)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "tesla", "dest": "glow_crater", "fuels": ["fuel_hooch", "fuel_ion"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "saddle", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 31.40, "lab5": 33.30, "upgrade": {"exotic": "exo_hooch_chassis_3", "gain": 1.60, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest. Stand off: it pays beyond 450 px.", "channels": [["Flashpoint", 97]],
	},
	{
		"id": "tesla_ion", "product": "Coilworks EMP", "arch": "Lancer",
		"tagline": "Pop one shield and the room hears about it.",
		"pitch": "One hit, seven mutants. And when there is only one left standing, the arc comes back for it. This one runs Ion Gel and is built around the Storm Crown.",
		"how": [
			"Tesla Coilworks set, five pieces: +30% vs shields; Breaking a shield stuns for 1 s; ARC: every hit chains to 6 nearby mutants, and chained stacks deal +100%. A link with no mutant to jump to arcs back onto the one that was hit, at half strength. Five pieces: LONG SHOT.",
			"Can Opener keystone (fuel line): Shields, armor and health all take your fuel's best multiplier, and 30% more: whatever the fuel is good against, it is good against everything. It takes the fuel line's slot: no line lane's benefit.",
			"Storm Crown, the exotic (igniter): EMP. A shield Ion Gel pops deals 40% of what it held to everything within 150 px, shields first.",
			"Ion Gel pops shields. With it, Rocket Hooch. Home: the Glow Crater.",
			"The pieces sit on: Lance nozzle (Range x1.2, +40% burn duration, and +110% on what stands beyond the long-range line (450 px)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Stoker igniter (Each stack on a mutant past its 10th adds +0.8% to all its stacks (up to +20%)), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "tesla", "dest": "glow_crater", "fuels": ["fuel_ion", "fuel_hooch"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "saddle", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["line", "can_opener"], "aff": ["potent", "recycling", "sticky"],
		"lab": 31.00, "lab5": 33.50, "upgrade": {"exotic": "exo_ion_igniter_3", "gain": 1.00, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Hold the flame on one target until it drops. Stacks pile up, and the fuel bites every pool alike. Stand off: it pays beyond 450 px.", "channels": [["gear stacks", 43], ["gun stacks", 41], ["the exotic", 16]],
	},
	{
		"id": "boiler_room_hooch", "product": "Boiler Room Redline", "arch": "Furnace",
		"tagline": "The needle belongs in the red.",
		"pitch": "The hotter it runs the harder it hits, and at the top of the gauge it gets three seconds the warranty does not mention. This one runs Rocket Hooch and is built around the Moonshine Bellows.",
		"how": [
			"Boiler Room set, five pieces: Heat cap +25%, +35% stack damage; Stacks +1.2% for every 1% of heat (up to +120% at full heat); PRESSURE COOKER: reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents to 0 (once per 45 s); +60% stack damage. Five pieces: BLOWOFF.",
			"Feeding Frenzy keystone (nozzle): A kill streak: every kill adds +10% to all your stacks (an elite counts five), up to +250%. A Bloom nozzle under it: cone x2, +220% stack damage within 280 px, -20% heat. After 6 s without a kill the streak drains, four kills' worth a second.",
			"Moonshine Bellows, the exotic (pump): REDLINE. Past half heat Hooch hits harder the hotter the gun: +300% at full heat. It heats the gun 25% faster.",
			"Rocket Hooch burns hot, short and against everything. With it, Rendered Lard. Home: the Smelter Pits.",
			"The pieces sit on: Spool-Up Coil fuel line (Flow climbs from x0.6 to x1.6 over 3 s of held fire), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Catalyst filter (+35% vs shields and armor), Insulated shroud (Heat cap x1.6).",
		],
		"set": "boiler_room", "dest": "smelter_pits", "fuels": ["fuel_hooch", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "catalyst", "shroud": "insulated"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["potent", "recycling", "sticky"],
		"lab": 28.50, "lab5": 32.90, "upgrade": {"exotic": "exo_hooch_pump_2", "gain": 1.50, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep the kills coming inside 280 px. Six seconds without one and the streak drains. Let them come inside 280 px first.", "channels": [["gun stacks", 95], ["spread stacks", 5]],
	},
	{
		"id": "boiler_room_lard", "product": "Boiler Room Rendering", "arch": "Furnace",
		"tagline": "The big ones fill the tank back up.",
		"pitch": "The hotter it runs the harder it hits, and at the top of the gauge it gets three seconds the warranty does not mention. This one runs Rendered Lard and is built around the Schmaltz Aorta.",
		"how": [
			"Boiler Room set, five pieces: Heat cap +25%, +35% stack damage; Stacks +1.2% for every 1% of heat (up to +120% at full heat); PRESSURE COOKER: reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents to 0 (once per 45 s); +60% stack damage. Five pieces: BLOWOFF.",
			"Fever Grip keystone (shroud): +25% stack damage per 5% heat, and heat cap +40%. A lockout at 100% heat lasts twice as long.",
			"Schmaltz Aorta, the exotic (fuel line): RENDERING. Lard bites armor at x2 and shields at x1. A mutant that dies with Lard on it puts fuel back in the tank, more from a big one.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite Slurry. Home: the Smelter Pits.",
			"The pieces sit on: Spool-Up Coil fuel line (Flow climbs from x0.6 to x1.6 over 3 s of held fire), Bloom nozzle (Cone x2, +220% stack damage within 280 px, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "boiler_room", "dest": "smelter_pits", "fuels": ["fuel_lard", "fuel_thermite"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "recycling", "sticky"],
		"lab": 28.60, "lab5": 31.10, "upgrade": {"exotic": "exo_lard_line_3", "gain": 8.00, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Run it hot and never to the top. Damage climbs with the heat, and a lockout lasts twice as long. Let them come inside 280 px first.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "hellmouth_hooch", "product": "Hellmouth Fireball", "arch": "Furnace",
		"tagline": "The dead ones do the rest.",
		"pitch": "Found, not made. Nothing it lights goes out while you keep it in the flame. This one runs Rocket Hooch and is built around the Rocket Throat.",
		"how": [
			"Hellmouth set, five pieces: All fuels +220% stack damage; All fuels +20% burn duration and +30% stack damage; HELLMOUTH: stacks stop expiring while the mutant stays in the cone. Five pieces: BLOWOFF.",
			"Fever Grip keystone (shroud): +25% stack damage per 5% heat, and heat cap +40%. A lockout at 100% heat lasts twice as long.",
			"Rocket Throat, the exotic (nozzle): FIREBALL. A mutant that dies with Hooch on it goes up: x0.75 of what its Hooch had left lands on everything within 90 px.",
			"Rocket Hooch burns hot, short and against everything. With it, Thermite Slurry. Home: the The Junk Bazaar.",
			"The pieces sit on: Spool-Up Coil fuel line (Flow climbs from x0.6 to x1.6 over 3 s of held fire), Bloom nozzle (Cone x2, +220% stack damage within 280 px, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "hellmouth", "dest": "junk_bazaar", "fuels": ["fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "recycling", "sticky"],
		"lab": 30.80, "lab5": 34.90, "upgrade": {"exotic": "exo_hooch_nozzle_3", "gain": 0.80, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Run it hot and never to the top. Damage climbs with the heat, and a lockout lasts twice as long. Let them come inside 280 px first.", "channels": [["the exotic", 56], ["gun stacks", 44]],
	},
	{
		"id": "hellmouth_napalm", "product": "Hellmouth Tar Pit", "arch": "Furnace",
		"tagline": "Stuck fast, and swinging at nothing.",
		"pitch": "Found, not made. Nothing it lights goes out while you keep it in the flame. This one runs Swamp Napalm and is built around the Bog Mitt.",
		"how": [
			"Hellmouth set, five pieces: All fuels +220% stack damage; All fuels +20% burn duration and +30% stack damage; HELLMOUTH: stacks stop expiring while the mutant stays in the cone. Five pieces: BLOWOFF.",
			"Double Distill keystone (filter): Every stack hits x2.0: a multiplier, over every stat and cap. Each unit costs 1.25 fuel and makes 15% more heat.",
			"Bog Mitt, the exotic (shroud): TAR PIT. Napalm slows 6% a stack, up to 55%. A mutant at the cap is stuck: every other hit it throws at the pig does nothing.",
			"Swamp Napalm sticks, spreads and burns the longest. With it, Rocket Hooch. Home: the The Junk Bazaar.",
			"The pieces sit on: Spool-Up Coil fuel line (Flow climbs from x0.6 to x1.6 over 3 s of held fire), Bloom nozzle (Cone x2, +220% stack damage within 280 px, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Smoulder igniter (Burn duration x1.6), Insulated shroud (Heat cap x1.6).",
		],
		"set": "hellmouth", "dest": "junk_bazaar", "fuels": ["fuel_napalm", "fuel_hooch"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["filter", "double_distill"], "aff": ["potent", "recycling", "sticky"],
		"lab": 29.60, "lab5": 30.80, "upgrade": {"exotic": "exo_napalm_shroud_1", "gain": 14.00, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Hold the flame and watch the tank. Every stack hits double and every unit costs a quarter more. Let them come inside 280 px first.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "hot_plate_napalm", "product": "Hot Plate Seeps Through", "arch": "Furnace",
		"tagline": "Burns what is under the shell first.",
		"pitch": "Leaves the ground burning where your flame ends, and keeps it burning for as long as you feed it. This one runs Swamp Napalm and is built around the Jelly Sieve.",
		"how": [
			"Hot Plate set, five pieces: The far end of your flame leaves a burning patch (4 s): 32 stacks a second on mutants in it; The patch burns 64 stacks a second and slows mutants on it 30%; FIREBREAK: 96 stacks a second, and patches that touch last as long as any one is fed.",
			"Fever Grip keystone (shroud): +25% stack damage per 5% heat, and heat cap +40%. A lockout at 100% heat lasts twice as long.",
			"Jelly Sieve, the exotic (filter): SEEPS THROUGH. Under a shield or armor, Napalm also burns the health beneath, at 15% of its strength. On bare health it hits +40%.",
			"Swamp Napalm sticks, spreads and burns the longest. With it, Thermite Slurry. Home: the Smelter Pits.",
			"The pieces sit on: Spool-Up Coil fuel line (Flow climbs from x0.6 to x1.6 over 3 s of held fire), Bloom nozzle (Cone x2, +220% stack damage within 280 px, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "hot_plate", "dest": "smelter_pits", "fuels": ["fuel_napalm", "fuel_thermite"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "recycling", "sticky"],
		"lab": 29.90, "lab5": 33.50, "upgrade": {"exotic": "exo_napalm_filter_2", "gain": 14.20, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Run it hot and never to the top. Damage climbs with the heat, and a lockout lasts twice as long. Let them come inside 280 px first.", "channels": [["the exotic", 87], ["gun stacks", 11]],
	},
	{
		"id": "hot_plate_thermite", "product": "Hot Plate Lance", "arch": "Furnace",
		"tagline": "Narrow, long, and through the plating.",
		"pitch": "Leaves the ground burning where your flame ends, and keeps it burning for as long as you feed it. This one runs Thermite Slurry and is built around the Forge-Heart Throat.",
		"how": [
			"Hot Plate set, five pieces: The far end of your flame leaves a burning patch (4 s): 32 stacks a second on mutants in it; The patch burns 64 stacks a second and slows mutants on it 30%; FIREBREAK: 96 stacks a second, and patches that touch last as long as any one is fed.",
			"Fever Grip keystone (shroud): +25% stack damage per 5% heat, and heat cap +40%. A lockout at 100% heat lasts twice as long.",
			"Forge-Heart Throat, the exotic (nozzle): LANCE. The cone narrows to 67% of its width and reaches 40% further; everything in the line takes +60%, and its armor x3.5.",
			"Thermite Slurry runs hot and eats armor. With it, Rocket Hooch. Home: the Smelter Pits.",
			"The pieces sit on: Spool-Up Coil fuel line (Flow climbs from x0.6 to x1.6 over 3 s of held fire), Bloom nozzle (Cone x2, +220% stack damage within 280 px, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "hot_plate", "dest": "smelter_pits", "fuels": ["fuel_thermite", "fuel_hooch"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "recycling", "sticky"],
		"lab": 28.50, "lab5": 31.30, "upgrade": {"exotic": "exo_thermite_nozzle_3", "gain": 3.50, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Run it hot and never to the top. Damage climbs with the heat, and a lockout lasts twice as long. Let them come inside 280 px first.", "channels": [["gun stacks", 94], ["set stacks", 6]],
	},
	{
		"id": "freezer_ion", "product": "Walk-In Freezer Static Field", "arch": "Miser",
		"tagline": "Personal space, enforced every two and a half seconds.",
		"pitch": "They slow, they stop, and the ones that die frozen take a piece of the neighbours with them. This one runs Ion Gel and is built around the Static Mitt.",
		"how": [
			"Walk-In Freezer set, five pieces: Burning mutants slow by 6% a second, up to 40%; At full chill a mutant freezes for 2 s, once every 6 s (a boss 1 s); SHATTER: a frozen mutant that dies bursts for 25% of its health onto mutants within 100 px; a frozen mutant under 15% health breaks.",
			"Can Opener keystone (fuel line): Shields, armor and health all take your fuel's best multiplier, and 30% more: whatever the fuel is good against, it is good against everything. It takes the fuel line's slot: no line lane's benefit.",
			"Static Mitt, the exotic (shroud): STATIC FIELD. Every 2.5 s, 35 Ion stacks and a 1.5 s stun on everything within 300 px of the pig.",
			"Ion Gel pops shields. With it, Rocket Hooch. Home: the Static Fields.",
			"The pieces sit on: Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Coarse Mesh filter (20% of units cost no fuel), Heatsink shroud (Cooling x1.6).",
		],
		"set": "freezer", "dest": "static_fields", "fuels": ["fuel_ion", "fuel_hooch"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["line", "can_opener"], "aff": ["potent", "recycling", "sticky"],
		"lab": 32.80, "lab5": 35.20, "upgrade": {"exotic": "exo_ion_shroud_1", "gain": 1.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Hold the flame on one target until it drops. Stacks pile up, and the fuel bites every pool alike.", "channels": [["blasts", 65], ["gun stacks", 31]],
	},
	{
		"id": "freezer_napalm", "product": "Walk-In Freezer Tar Pit", "arch": "Miser",
		"tagline": "Stuck fast, and swinging at nothing.",
		"pitch": "They slow, they stop, and the ones that die frozen take a piece of the neighbours with them. This one runs Swamp Napalm and is built around the Bog Mitt.",
		"how": [
			"Walk-In Freezer set, five pieces: Burning mutants slow by 6% a second, up to 40%; At full chill a mutant freezes for 2 s, once every 6 s (a boss 1 s); SHATTER: a frozen mutant that dies bursts for 25% of its health onto mutants within 100 px; a frozen mutant under 15% health breaks.",
			"Can Opener keystone (fuel line): Shields, armor and health all take your fuel's best multiplier, and 30% more: whatever the fuel is good against, it is good against everything. It takes the fuel line's slot: no line lane's benefit.",
			"Bog Mitt, the exotic (shroud): TAR PIT. Napalm slows 6% a stack, up to 55%. A mutant at the cap is stuck: every other hit it throws at the pig does nothing.",
			"Swamp Napalm sticks, spreads and burns the longest. With it, Ion Gel. Home: the Static Fields.",
			"The pieces sit on: Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Coarse Mesh filter (20% of units cost no fuel), Heatsink shroud (Cooling x1.6).",
		],
		"set": "freezer", "dest": "static_fields", "fuels": ["fuel_napalm", "fuel_ion"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["line", "can_opener"], "aff": ["potent", "recycling", "sticky"],
		"lab": 30.10, "lab5": 34.10, "upgrade": {"exotic": "exo_napalm_shroud_1", "gain": 3.20, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Hold the flame on one target until it drops. Stacks pile up, and the fuel bites every pool alike.", "channels": [["gun stacks", 52], ["blasts", 46]],
	},
	{
		"id": "glacier_napalm", "product": "Glacier Works Ferment", "arch": "Miser",
		"tagline": "Aged in the tank until it eats plating.",
		"pitch": "Cools in half the time and hits hardest after a rest. For the patient. This one runs Swamp Napalm and is built around the Swamp-King Altar.",
		"how": [
			"Glacier Works set, five pieces: The gun cools 50% faster; Burning mutants slow 30%; COLD START: Pent-Up without the behavior (+60% a second idle, up to +200%), twice as fast with it; +40% stack damage. Five pieces: SECOND HELPING.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Swamp-King Altar, the exotic (chassis): FERMENT. Napalm ferments in the tank into acid: it bites shields and armor at x1.3.",
			"Swamp Napalm sticks, spreads and burns the longest. With it, Rendered Lard. Home: the Sewer Delta.",
			"The pieces sit on: Capillary fuel line (+35% stack damage, -20% heat), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Coarse Mesh filter (20% of units cost no fuel), Heatsink shroud (Cooling x1.6).",
		],
		"set": "glacier", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 27.70, "lab5": 32.20, "upgrade": {"exotic": "exo_napalm_chassis_3", "gain": 1.70, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "glacier_thermite", "product": "Glacier Works Tempered", "arch": "Miser",
		"tagline": "Every plate it breaks sharpens the next tank.",
		"pitch": "Cools in half the time and hits hardest after a rest. For the patient. This one runs Thermite Slurry and is built around the Slag Mitt.",
		"how": [
			"Glacier Works set, five pieces: The gun cools 50% faster; Burning mutants slow 30%; COLD START: Pent-Up without the behavior (+60% a second idle, up to +200%), twice as fast with it; +40% stack damage. Five pieces: SECOND HELPING.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Slag Mitt, the exotic (shroud): TEMPERED. Each armor Thermite breaks makes the next 160 units of any fuel hit +220%.",
			"Thermite Slurry runs hot and eats armor. With it, Rendered Lard. Home: the Sewer Delta.",
			"The pieces sit on: Capillary fuel line (+35% stack damage, -20% heat), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Coarse Mesh filter (20% of units cost no fuel), Heatsink shroud (Cooling x1.6).",
		],
		"set": "glacier", "dest": "sewer_delta", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 27.30, "lab5": 31.10, "upgrade": {"exotic": "exo_thermite_shroud_1", "gain": 1.30, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "slow_cooker_lard", "product": "Slow Cooker Slick", "arch": "Miser",
		"tagline": "Whatever you hit loses its footing and its nerve.",
		"pitch": "Paint them once and look away. It does its best work on whatever you are not aiming at. This one runs Rendered Lard and is built around the Tallow Mitt.",
		"how": [
			"Slow Cooker set, five pieces: +25% burn duration; tanks regen +1.5 units/s while you aren't firing; Stacks on mutants outside the cone deal +45% damage; SIMMER: every 10th unit applies 2 stacks, and stacks outside the cone deal +25% more; all fuels +57% stack damage. Five pieces: SECOND HELPING.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Tallow Mitt, the exotic (shroud): SLICK. Whatever the gun hits, with any fuel, is slick for 2 s: slowed 50%, and it takes +30% from everything.",
			"Rendered Lard runs cool and sticks to flesh. With it, Fryer Oil. Home: the Fungal Bog.",
			"The pieces sit on: Capillary fuel line (+35% stack damage, -20% heat), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Coarse Mesh filter (20% of units cost no fuel), Heatsink shroud (Cooling x1.6).",
		],
		"set": "slow_cooker", "dest": "fungal_bog", "fuels": ["fuel_lard", "fuel_fryer"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 28.20, "lab5": 32.60, "upgrade": {"exotic": "exo_lard_shroud_1", "gain": 1.70, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "slow_cooker_thermite", "product": "Slow Cooker Heat Sink", "arch": "Miser",
		"tagline": "Past half heat it burns the fever, not the fuel.",
		"pitch": "Paint them once and look away. It does its best work on whatever you are not aiming at. This one runs Thermite Slurry and is built around the Forge-Heart Altar.",
		"how": [
			"Slow Cooker set, five pieces: +25% burn duration; tanks regen +1.5 units/s while you aren't firing; Stacks on mutants outside the cone deal +45% damage; SIMMER: every 10th unit applies 2 stacks, and stacks outside the cone deal +25% more; all fuels +57% stack damage. Five pieces: SECOND HELPING.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Forge-Heart Altar, the exotic (chassis): HEAT SINK. Above half heat Thermite burns the gun's heat instead of fuel, and hits +50%.",
			"Thermite Slurry runs hot and eats armor. With it, Rendered Lard. Home: the Fungal Bog.",
			"The pieces sit on: Capillary fuel line (+35% stack damage, -20% heat), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Coarse Mesh filter (20% of units cost no fuel), Heatsink shroud (Cooling x1.6).",
		],
		"set": "slow_cooker", "dest": "fungal_bog", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 27.10, "lab5": 31.70, "upgrade": {"exotic": "exo_thermite_chassis_3", "gain": 1.60, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "bandolier_napalm", "product": "Bandolier Tar Pit", "arch": "Juggler",
		"tagline": "Stuck fast, and swinging at nothing.",
		"pitch": "A fourth tank and no time lost changing between them. Every swap hits harder than the last shot did. This one runs Swamp Napalm and is built around the Bog Mitt.",
		"how": [
			"Bandolier set, five pieces: +1 tank mount on any chassis (up to 4); Swapping tanks gives +50% stack damage for 3 s; QUICK DRAW: a swap within 1 s of the last costs no swap time. Five pieces: FRESH TANK.",
			"Gatling Drum keystone (chassis): Each unit fires from every mounted tank at once, each applying its own fuel's stack, and every tank refills like an idle one. Drains every tank together, each unit makes double heat, and every stack lands at 60%.",
			"Bog Mitt, the exotic (shroud): TAR PIT. Napalm slows 6% a stack, up to 55%. A mutant at the cap is stuck: every other hit it throws at the pig does nothing.",
			"Swamp Napalm sticks, spreads and burns the longest. With it, Thermite Slurry and Ion Gel. Home: the Scrap Mountain.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Flash igniter (+55% on every stack (a plain bonus, outside the stack damage cap)), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "bandolier", "dest": "scrap_mountain", "fuels": ["fuel_napalm", "fuel_thermite", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "aff": ["potent", "recycling", "sticky"],
		"lab": 26.90, "lab5": 36.70, "upgrade": {"exotic": "exo_napalm_shroud_1", "gain": 11.80, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Every tank fires at once and the gun heats twice as fast. Fire in bursts and let it cool between them.", "channels": [["gun stacks", 63], ["reactions", 37]],
	},
	{
		"id": "bandolier_thermite", "product": "Bandolier Lance", "arch": "Juggler",
		"tagline": "Narrow, long, and through the plating.",
		"pitch": "A fourth tank and no time lost changing between them. Every swap hits harder than the last shot did. This one runs Thermite Slurry and is built around the Forge-Heart Throat.",
		"how": [
			"Bandolier set, five pieces: +1 tank mount on any chassis (up to 4); Swapping tanks gives +50% stack damage for 3 s; QUICK DRAW: a swap within 1 s of the last costs no swap time. Five pieces: FRESH TANK.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Forge-Heart Throat, the exotic (nozzle): LANCE. The cone narrows to 67% of its width and reaches 40% further; everything in the line takes +60%, and its armor x3.5.",
			"Thermite Slurry runs hot and eats armor. With it, Rad Syrup and Rendered Lard. Home: the Scrap Mountain.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Bloom nozzle (Cone x2, +220% stack damage within 280 px, -20% heat), Rack chassis (+1 tank mount), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "bandolier", "dest": "scrap_mountain", "fuels": ["fuel_thermite", "fuel_rad", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "siphon", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 29.80, "lab5": 32.10, "upgrade": {"exotic": "exo_thermite_nozzle_3", "gain": 3.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest. Let them come inside 280 px first.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "last_call_fryer", "product": "Last Call Fried Stiff", "arch": "Juggler",
		"tagline": "Golden, crisp and not going anywhere.",
		"pitch": "Earns its keep in the last half minute. A longer horn, a cold gun while the engine turns over, and then the horn again. This one runs Fryer Oil and is built around the Batter Mitt.",
		"how": [
			"Last Call set, five pieces: The horn sounds 15 s before the truck (not 10), and kills in its window pay x4 (not x3); The gun makes no heat while the truck is starting; ENCORE: when the truck arrives the horn sounds once more: another wave, another window, another 30 s.",
			"Gatling Drum keystone (chassis): Each unit fires from every mounted tank at once, each applying its own fuel's stack, and every tank refills like an idle one. Drains every tank together, each unit makes double heat, and every stack lands at 60%.",
			"Batter Mitt, the exotic (shroud): FRIED STIFF. A mutant Fryer Oil touched in the last 3 s is slowed 60%.",
			"Fryer Oil's kills come out fried and sell for more. With it, Rocket Hooch and Thermite Slurry. Home: the Dead Drive-In.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Flash igniter (+55% on every stack (a plain bonus, outside the stack damage cap)), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "last_call", "dest": "drive_in", "fuels": ["fuel_fryer", "fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "aff": ["potent", "recycling", "sticky"],
		"lab": 27.50, "lab5": 32.70, "upgrade": {"exotic": "exo_fryer_shroud_1", "gain": 2.80, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Every tank fires at once and the gun heats twice as fast. Fire in bursts and let it cool between them.", "channels": [["reactions", 50], ["gun stacks", 50]],
	},
	{
		"id": "last_call_rad", "product": "Last Call Radiation Sickness", "arch": "Juggler",
		"tagline": "One dose. It only gets worse for them.",
		"pitch": "Earns its keep in the last half minute. A longer horn, a cold gun while the engine turns over, and then the horn again. This one runs Rad Syrup and is built around the Half-Life Altar.",
		"how": [
			"Last Call set, five pieces: The horn sounds 15 s before the truck (not 10), and kills in its window pay x4 (not x3); The gun makes no heat while the truck is starting; ENCORE: when the truck arrives the horn sounds once more: another wave, another window, another 30 s.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.8 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts: a longer burn lands more). A kill still sets off Toxic, Volatile and Overkill.",
			"Half-Life Altar, the exotic (chassis): RADIATION SICKNESS. From its first dose a mutant sickens every 2 s: 12% slower and +48% from everything each time, down to half speed and +200%.",
			"Rad Syrup hits harder the longer it clings. With it, Rocket Hooch and Thermite Slurry. Home: the Dead Drive-In.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Rack chassis (+1 tank mount), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "last_call", "dest": "drive_in", "fuels": ["fuel_rad", "fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 27.10, "lab5": 31.80, "upgrade": {"exotic": "exo_rad_chassis_3", "gain": 0.30, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "moonshine_run_lard", "product": "Moonshine Run Slick", "arch": "Juggler",
		"tagline": "Whatever you hit loses its footing and its nerve.",
		"pitch": "Bigger tanks, faster hands, and every second shot carries a taste of the fuel before it. This one runs Rendered Lard and is built around the Tallow Mitt.",
		"how": [
			"Moonshine Run set, five pieces: Tanks +25% capacity, swap time -25%; Swapping tanks fires +25% flow for 2 s; STILL HOT: every other unit also applies a stack of the fuel fired before it; +30% stack damage. Five pieces: FRESH TANK.",
			"Reaction Chamber keystone (pump): Fuel reactions hit four times as hard: +300% reaction power. +20% heat, and a plain pump's pressure where a Booster would give more.",
			"Tallow Mitt, the exotic (shroud): SLICK. Whatever the gun hits, with any fuel, is slick for 2 s: slowed 50%, and it takes +30% from everything.",
			"Rendered Lard runs cool and sticks to flesh. With it, Rocket Hooch and Thermite Slurry. Home: the Dead Drive-In.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Rack chassis (+1 tank mount), Flash igniter (+55% on every stack (a plain bonus, outside the stack damage cap)), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "moonshine_run", "dest": "drive_in", "fuels": ["fuel_lard", "fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["pump", "reaction_chamber"], "aff": ["potent", "recycling", "sticky"],
		"lab": 28.90, "lab5": 36.90, "upgrade": {"exotic": "exo_lard_shroud_1", "gain": 2.00, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep changing tanks on the same mutants. The reactions are the damage.", "channels": [["reactions", 53], ["gun stacks", 36], ["reaction stacks", 11]],
	},
	{
		"id": "moonshine_run_rad", "product": "Moonshine Run Radiation Sickness", "arch": "Juggler",
		"tagline": "One dose. It only gets worse for them.",
		"pitch": "Bigger tanks, faster hands, and every second shot carries a taste of the fuel before it. This one runs Rad Syrup and is built around the Half-Life Altar.",
		"how": [
			"Moonshine Run set, five pieces: Tanks +25% capacity, swap time -25%; Swapping tanks fires +25% flow for 2 s; STILL HOT: every other unit also applies a stack of the fuel fired before it; +30% stack damage. Five pieces: FRESH TANK.",
			"Reaction Chamber keystone (pump): Fuel reactions hit four times as hard: +300% reaction power. +20% heat, and a plain pump's pressure where a Booster would give more.",
			"Half-Life Altar, the exotic (chassis): RADIATION SICKNESS. From its first dose a mutant sickens every 2 s: 12% slower and +48% from everything each time, down to half speed and +200%.",
			"Rad Syrup hits harder the longer it clings. With it, Rocket Hooch and Thermite Slurry. Home: the Dead Drive-In.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Rack chassis (+1 tank mount), Flash igniter (+55% on every stack (a plain bonus, outside the stack damage cap)), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "moonshine_run", "dest": "drive_in", "fuels": ["fuel_rad", "fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["pump", "reaction_chamber"], "aff": ["potent", "recycling", "sticky"],
		"lab": 26.00, "lab5": 34.70, "upgrade": {"exotic": "exo_rad_chassis_3", "gain": 1.00, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep changing tanks on the same mutants. The reactions are the damage.", "channels": [["reactions", 58], ["gun stacks", 42]],
	},
	{
		"id": "potluck_fryer", "product": "Potluck Fried Stiff", "arch": "Juggler",
		"tagline": "Golden, crisp and not going anywhere.",
		"pitch": "Light one and it passes the plate. The hungriest mutant in the yard feeds everything near it. This one runs Fryer Oil and is built around the Batter Mitt.",
		"how": [
			"Potluck set, five pieces: A burning mutant passes 5 stacks a second to each mutant touching it; 10 stacks a second, to mutants within 40 px; PATIENT ZERO: the mutant carrying the most stacks shares half of them each second with everything within 150 px (a shared stack isn't shared again).",
			"Gatling Drum keystone (chassis): Each unit fires from every mounted tank at once, each applying its own fuel's stack, and every tank refills like an idle one. Drains every tank together, each unit makes double heat, and every stack lands at 60%.",
			"Batter Mitt, the exotic (shroud): FRIED STIFF. A mutant Fryer Oil touched in the last 3 s is slowed 60%.",
			"Fryer Oil's kills come out fried and sell for more. With it, Rendered Lard and Thermite Slurry. Home: the Bloat Marsh.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Flash igniter (+55% on every stack (a plain bonus, outside the stack damage cap)), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "potluck", "dest": "bloat_marsh", "fuels": ["fuel_fryer", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "aff": ["potent", "recycling", "sticky"],
		"lab": 28.20, "lab5": 31.00, "upgrade": {"exotic": "exo_fryer_shroud_1", "gain": 4.40, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Every tank fires at once and the gun heats twice as fast. Fire in bursts and let it cool between them.", "channels": [["set stacks", 59], ["gun stacks", 37]],
	},
	{
		"id": "potluck_hooch", "product": "Potluck Rocket Vent", "arch": "Juggler",
		"tagline": "Overheat forward.",
		"pitch": "Light one and it passes the plate. The hungriest mutant in the yard feeds everything near it. This one runs Rocket Hooch and is built around the Mash Mitt.",
		"how": [
			"Potluck set, five pieces: A burning mutant passes 5 stacks a second to each mutant touching it; 10 stacks a second, to mutants within 40 px; PATIENT ZERO: the mutant carrying the most stacks shares half of them each second with everything within 150 px (a shared stack isn't shared again).",
			"Gatling Drum keystone (chassis): Each unit fires from every mounted tank at once, each applying its own fuel's stack, and every tank refills like an idle one. Drains every tank together, each unit makes double heat, and every stack lands at 60%.",
			"Mash Mitt, the exotic (shroud): ROCKET VENT. An overheat with Hooch loaded doesn't hurt: it is dumped forward as 160 stacks and a 2 s stun on everything in front, and heat drops to 30% (every 5 s).",
			"Rocket Hooch burns hot, short and against everything. With it, Swamp Napalm and Thermite Slurry. Home: the Bloat Marsh.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Flash igniter (+55% on every stack (a plain bonus, outside the stack damage cap)), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "potluck", "dest": "bloat_marsh", "fuels": ["fuel_hooch", "fuel_napalm", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "aff": ["potent", "recycling", "sticky"],
		"lab": 27.10, "lab5": 30.00, "upgrade": {"exotic": "exo_hooch_shroud_1", "gain": 1.90, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Every tank fires at once and the gun heats twice as fast. Fire in bursts and let it cool between them.", "channels": [["reaction stacks", 40], ["set stacks", 27], ["reactions", 16], ["gun stacks", 16]],
	},
	{
		"id": "test_kitchen_fryer", "product": "Test Kitchen Fried Stiff", "arch": "Juggler",
		"tagline": "Golden, crisp and not going anywhere.",
		"pitch": "Two fuels on one mutant is an experiment. This set publishes the results on the two beside it. This one runs Fryer Oil and is built around the Batter Mitt.",
		"how": [
			"Test Kitchen set, five pieces: A fuel reaction lands 5% of everything burning on the mutant at once; 14%; reactions wait half as long, and each pair of fuels has its own wait (never Spatter); CHAIN REACTION: 23%, and a reaction goes off on the 2 nearest burning mutants too (never Spatter).",
			"Gatling Drum keystone (chassis): Each unit fires from every mounted tank at once, each applying its own fuel's stack, and every tank refills like an idle one. Drains every tank together, each unit makes double heat, and every stack lands at 60%.",
			"Batter Mitt, the exotic (shroud): FRIED STIFF. A mutant Fryer Oil touched in the last 3 s is slowed 60%.",
			"Fryer Oil's kills come out fried and sell for more. With it, Rocket Hooch and Thermite Slurry. Home: the The Food Court.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Flash igniter (+55% on every stack (a plain bonus, outside the stack damage cap)), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "test_kitchen", "dest": "food_court", "fuels": ["fuel_fryer", "fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "aff": ["potent", "recycling", "sticky"],
		"lab": 31.00, "lab5": 37.20, "upgrade": {"exotic": "exo_fryer_shroud_1", "gain": 2.60, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Every tank fires at once and the gun heats twice as fast. Fire in bursts and let it cool between them.", "channels": [["reactions", 91], ["gun stacks", 9]],
	},
	{
		"id": "test_kitchen_rad", "product": "Test Kitchen Dirty Bomb", "arch": "Juggler",
		"tagline": "Leaves everything it had to three neighbours.",
		"pitch": "Two fuels on one mutant is an experiment. This set publishes the results on the two beside it. This one runs Rad Syrup and is built around the Half-Life Throat.",
		"how": [
			"Test Kitchen set, five pieces: A fuel reaction lands 5% of everything burning on the mutant at once; 14%; reactions wait half as long, and each pair of fuels has its own wait (never Spatter); CHAIN REACTION: 23%, and a reaction goes off on the 2 nearest burning mutants too (never Spatter).",
			"Gatling Drum keystone (chassis): Each unit fires from every mounted tank at once, each applying its own fuel's stack, and every tank refills like an idle one. Drains every tank together, each unit makes double heat, and every stack lands at 60%.",
			"Half-Life Throat, the exotic (nozzle): DIRTY BOMB. A mutant that dies with Rad Syrup on it throws 34% of its stacks, at their age, and 110 fresh ones onto each of 3 mutants nearby.",
			"Rad Syrup hits harder the longer it clings. With it, Rocket Hooch and Thermite Slurry. Home: the The Food Court.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5, and +90% on every stack (a plain bonus, outside the stack damage cap)), Accumulator pump (Stores pressure while idle; the first 3 s of a burst fire up to +125% flow), Flash igniter (+55% on every stack (a plain bonus, outside the stack damage cap)), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "test_kitchen", "dest": "food_court", "fuels": ["fuel_rad", "fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "aff": ["potent", "recycling", "sticky"],
		"lab": 27.10, "lab5": 33.80, "upgrade": {"exotic": "exo_rad_nozzle_3", "gain": 0.40, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Every tank fires at once and the gun heats twice as fast. Fire in bursts and let it cool between them.", "channels": [["reactions", 91], ["gun stacks", 8]],
	},
]


static func all() -> Array:
	return ADS


## v0.9.69: "gun stacks 71%, blasts 22%, reactions 7%": the share of the build's lab damage down each channel
## (the ad's "channels": [[name, percent], ...], largest first). "" for a build with none measured.
static func channels_text(ad: Dictionary) -> String:
	var parts := PackedStringArray()
	for c in ad.get("channels", []):
		parts.append("%s %d%%" % [String(c[0]), int(c[1])])
	return ", ".join(parts)


## v0.9.41: every build from before the Showroom was rebuilt (and the five retired sets' builds before those),
## each to a new build of the same set (the same first fuel where there is one), so an old save's orders keep a build.
const RETIRED_ADS := {
	"arc_lancer": "tesla_hooch", "bandolier_ion": "bandolier_napalm", "bandolier_juggler": "bandolier_napalm", "bandolier_lard": "bandolier_napalm",
	"boiler_furnace": "boiler_room_hooch", "boiler_room_fryer": "boiler_room_hooch", "boiler_room_rad": "boiler_room_hooch", "cocktail_hour_fryer": "moonshine_run_lard",
	"cocktail_hour_hooch": "moonshine_run_lard", "cocktail_hour_thermite": "moonshine_run_lard", "cocktail_juggler": "moonshine_run_lard", "deep_fryer_rad": "deep_fryer_fryer",
	"deep_fryer_thermite": "deep_fryer_fryer", "foundry_fryer": "boiler_room_hooch", "foundry_furnace": "boiler_room_hooch", "foundry_hooch": "boiler_room_lard",
	"foundry_rad": "boiler_room_hooch", "frost_miser": "glacier_napalm", "fry_cook": "deep_fryer_fryer", "glacier_ion": "glacier_napalm",
	"glacier_rad": "glacier_napalm", "grease_bomber": "grease_napalm", "grease_fryer": "grease_napalm", "grease_hooch": "grease_napalm",
	"hellmouth_furnace": "hellmouth_hooch", "hellmouth_ion": "hellmouth_hooch", "hellmouth_thermite": "hellmouth_hooch", "meltdown_lard": "meltdown_hooch",
	"meltdown_napalm": "meltdown_hooch", "meltdown_sniper": "meltdown_hooch", "moonshine_juggler": "moonshine_run_lard", "moonshine_run_fryer": "moonshine_run_lard",
	"moonshine_run_napalm": "moonshine_run_lard", "pit_boss_fryer": "grease_napalm", "pit_boss_ion": "grease_napalm", "pit_boss_napalm": "grease_napalm",
	"pit_boss_ring": "grease_napalm", "slow_cooker": "slow_cooker_lard", "slow_cooker_fryer": "slow_cooker_lard", "slow_cooker_ion": "slow_cooker_lard",
	"steeple_hooch": "meltdown_hooch", "steeple_ion": "meltdown_ion", "steeple_marksman": "meltdown_hooch", "steeple_rad": "meltdown_hooch",
	"tesla_fryer": "tesla_hooch", "tesla_rad": "tesla_hooch", "tesla_thermite": "tesla_hooch", "thrift_miser": "slow_cooker_lard",
	"thrift_shop_hooch": "slow_cooker_lard", "thrift_shop_napalm": "slow_cooker_lard", "thrift_shop_rad": "slow_cooker_lard",
}


## v0.9.32: the tier an ad's lab number is for, and the number: T5 (the "lab5" run) once you can craft
## T5 (best threat 24), else T4.
static func lab_tier(ad: Dictionary) -> int:
	return 5 if ad.has("lab5") and GameState.max_craft_tier() >= 5 else 4


static func lab_value(ad: Dictionary) -> float:
	return float(ad["lab5"]) if lab_tier(ad) == 5 else float(ad.get("lab", 0.0))


static func get_ad(id: String) -> Dictionary:
	if id.begins_with("custom_"):            # v0.8.8: a build you composed yourself
		return GameState.custom_ad(id)
	if RETIRED_ADS.has(id):
		id = RETIRED_ADS[id]
	for a in ADS:
		if a["id"] == id:
			return a
	return {}


## v0.9.0: the ads the Showroom lists now, of one style ("" = all): its stock, every ad on order (for
## anyone), and `extra` (the one you're looking at), in catalogue order.
static func shown(arch: String, extra := "") -> Array:
	var stock: Array = GameState.showroom
	return ADS.filter(func(a): return ((arch == "" or a["arch"] == arch)
		and (stock.has(a["id"]) or a["id"] == extra or GameState.order_index(a["id"]) >= 0)))


static func ids() -> Array:
	var out := []
	for a in ADS:
		out.append(a["id"])
	return out


## Ads of one archetype ("" = all), in catalogue order.
static func of_arch(arch: String) -> Array:
	if arch == "":
		return ADS
	return ADS.filter(func(a): return a["arch"] == arch)


static func arch_color(arch: String) -> Color:
	return Color(ARCH_COLOR.get(arch, "f1e6cc"))


static func key_slot(ad: Dictionary) -> String:
	return String(ad["key"][0]) if ad["key"].size() == 2 else ""


static func key_id(ad: Dictionary) -> String:
	return String(ad["key"][1]) if ad["key"].size() == 2 else ""


static func set_label(ad: Dictionary) -> String:
	if String(ad["set"]) == "":
		return "No set"                      # v0.8.8: a custom build may have none
	return String(SetDB.SETS.get(ad["set"], {}).get("name", ad["set"]))


## v0.8.8: whether the build wants a set (a custom build may not).
static func has_set(ad: Dictionary) -> bool:
	return String(ad.get("set", "")) != ""


## v0.9.2: the sets a build wants and how many pieces of each: [[set id, pieces], ...]. An ad wants
## SET_NEEDS of its one set; a custom build may mix two (its second set: "set2", "set2_n").
static func set_wants(ad: Dictionary) -> Array:
	var out := []
	if has_set(ad):
		out.append([String(ad["set"]), clampi(int(ad.get("set_n", SET_NEEDS)), 2, SET_NEEDS)])
	var s2 := String(ad.get("set2", ""))
	if s2 != "" and s2 != String(ad.get("set", "")):
		out.append([s2, clampi(int(ad.get("set2_n", 2)), 2, SET_NEEDS)])
	return out


## v0.9.2: pieces of a set the build wants (0: not one of its sets).
static func set_need(ad: Dictionary, sid: String) -> int:
	for w in set_wants(ad):
		if String(w[0]) == sid and sid != "":
			return int(w[1])
	return 0


static func set_title(sid: String) -> String:          # (v0.9.7: was set_name, which BuildAds.set_name() called as Resource.set_name)
	return String(SetDB.SETS.get(sid, {}).get("name", sid))


## v0.9.2: "4 Grease Fire + 2 Glacier Works", or the one set's name, or "No set".
static func sets_label(ad: Dictionary) -> String:
	var w := set_wants(ad)
	if w.size() < 2:
		return set_label(ad)
	return " + ".join(PackedStringArray(w.map(func(x): return "%d %s" % [int(x[1]), set_title(x[0])])))


## v0.9.2: the mutations (part behaviors) the build seeks, each once anywhere in the kit (they
## don't stack): ["spread", ...].
static func mutations(ad: Dictionary) -> Array:
	var out := []
	for m in ad.get("mut", []):
		if ItemDB.BEHAVIORS.has(String(m)) and not out.has(String(m)):
			out.append(String(m))
	return out


static func mutation_name(m: String) -> String:
	return String(ItemDB.BEHAVIORS.get(m, {}).get("label", m))


static func lane_name(lane: String) -> String:
	return String(ItemDB.ARCHETYPES.get(lane, {}).get("name", lane))


static func keystone_name(kid: String) -> String:
	return String(ItemDB.KEYSTONES.get(kid, {}).get("name", kid))


static func fuel_name(fid: String) -> String:
	return String(FuelDB.FUELS.get(fid, {}).get("name", fid))


static func dest_name(d: String) -> String:
	return String(WorldDB.DESTINATIONS.get(d, {}).get("name", d))


static func affix_names(ad: Dictionary) -> Array:
	var out := []
	for a in ad["aff"]:
		out.append(String(ItemDB.AFFIXES.get(a, {}).get("label", a)))
	return out


## What one slot holds: {slot, kind ("lane" | "keystone"), id, name}.
static func slot_part(ad: Dictionary, slot: String) -> Dictionary:
	if slot == key_slot(ad):
		return {"slot": slot, "kind": "keystone", "id": key_id(ad), "name": keystone_name(key_id(ad))}
	var lane: String = String(ad["lanes"].get(slot, ""))
	return {"slot": slot, "kind": "lane", "id": lane, "name": lane_name(lane)}


## The upgrade's exotic: {id, name, transform, text, gain, quip}, or {}.
static func upgrade(ad: Dictionary) -> Dictionary:
	var u: Dictionary = ad.get("upgrade", {})
	if u.is_empty():
		return {}
	var ex := ExoticDB.get_exotic(u["exotic"])
	if ex.is_empty():
		return {}
	var tf: Dictionary = ex["bonus"].get("transform", {})
	return {"id": u["exotic"], "name": ex["name"], "transform": String(tf.get("name", "")), "text": String(ex["bonus"]["text"]),
		"gain": float(u.get("gain", 0.0)), "quip": String(u.get("quip", "")), "fuel": ex["fuel"], "slot": ex["slot"],
		"rank": int(ex.get("rank", 0))}


## v0.9.0: "the exotic Lard igniter III": what an upgrade is, in a few words.
static func upgrade_kind(up: Dictionary) -> String:
	return "the exotic %s %s %s" % [fuel_name(up["fuel"]), String(ItemDB.SLOT_NAMES.get(up["slot"], up["slot"])).to_lower(),
		["", "I", "II", "III"][clampi(int(up.get("rank", 0)), 0, 3)]]


## What the stash holds, for check(): the best tier owned on each slot/lane, the keystones, and the
## slots each set has a piece in. Counts only what the current owner could wear (an order for a cat).
static func stash_summary() -> Dictionary:
	var best := {}                     # "slot/lane" -> best tier owned
	var keys := {}
	var sets := {}                     # set id -> {slot: true}
	var behs := {}                     # v0.9.2: behavior -> {"slot/lane" | "set:<id>" | "key:<id>" | "exo:<id>": true}
	for it in GameState.stash:
		if not GameState.available_to_owner(it):      # v0.8.2: an order for a cat counts what it could wear
			continue
		var base := String(it.get("base", ""))
		var p := ItemDB.part_def(base)
		var slot := String(p.get("slot", ""))
		var kid := String(p.get("keystone", ""))
		var bid := String(it.get("behavior", ""))
		if bid != "" and not behs.has(bid):
			behs[bid] = {}
		if kid != "":
			keys[kid] = true
			if bid != "":
				behs[bid]["key:" + kid] = true
		if base.begins_with("exo_") and bid != "":
			behs[bid]["exo:" + base] = true
		var lane := GameState.item_lane(it)
		if lane != "":
			var k := slot + "/" + lane
			best[k] = maxi(int(best.get(k, 0)), GameState.item_tier(it))
			if bid != "":
				behs[bid][k] = true
		var sid := String(p.get("set", ""))
		if sid != "":
			if not sets.has(sid):
				sets[sid] = {}
			sets[sid][slot] = true
			if bid != "":
				behs[bid]["set:" + sid] = true
	return {"best": best, "keys": keys, "sets": sets, "behs": behs}


## The parts list checked against what you own (the stash, worn parts included).
## Returns {"lines": [{slot, kind, id, name, have, tier}], "set": {have, need}, "fuels": [{id, name, have}],
##          "have": n, "total": m}. v0.9.2: "sets": [{id, name, have, need}] (every set it wants; "set"
##          is the first), "muts": [{id, name, have}] (a part on the build, owned, with that mutation). A lane counts when you own a part of that slot on that lane (any tier;
## "tier" is the best one); the set counts its pieces in different slots, up to SET_NEEDS.
## v0.8.6: pass `sum` (stash_summary()) when checking many ads against the same stash: the stash is
## read once instead of once an ad (the Showroom's list of 15 ads, ~20 ms at 500 parts, was).
static func check(ad: Dictionary, sum: Dictionary = {}) -> Dictionary:
	if sum.is_empty():
		sum = GameState.ad_summary()
	var best: Dictionary = sum["best"]
	var keys: Dictionary = sum["keys"]
	var lines := []
	var have := 0
	for slot in ItemDB.SLOTS:
		var sp := slot_part(ad, slot)
		if sp["kind"] == "keystone":
			sp["have"] = keys.has(sp["id"])
			sp["tier"] = 0
		else:
			var t := int(best.get(slot + "/" + String(sp["id"]), 0))
			sp["have"] = t > 0
			sp["tier"] = t
		if sp["have"]:
			have += 1
		lines.append(sp)
	var sets := []
	for w in set_wants(ad):                  # v0.9.2: one set, or two
		var n := int(w[1])
		var sh := mini(((sum["sets"] as Dictionary).get(String(w[0]), {}) as Dictionary).size(), n)
		sets.append({"id": String(w[0]), "name": set_title(String(w[0])), "have": sh, "need": n})
		if sh >= n:
			have += 1
	var muts := []
	var behs: Dictionary = sum.get("behs", {})
	for m in mutations(ad):                  # v0.9.2: on any part that belongs to the build
		var where: Dictionary = behs.get(m, {})
		var mh := false
		for l in lines:
			if where.has(("key:" + String(l["id"])) if l["kind"] == "keystone" else (String(l["slot"]) + "/" + String(l["id"]))):
				mh = true
		for w in set_wants(ad):
			if where.has("set:" + String(w[0])):
				mh = true
		var up: Dictionary = ad.get("upgrade", {})
		if where.has("exo:" + String(up.get("exotic", ""))):
			mh = true
		muts.append({"id": m, "name": mutation_name(m), "have": mh})
		if mh:
			have += 1
	var fuels := []
	for f in ad["fuels"]:
		var fh := GameState.fuel_built(f)
		fuels.append({"id": f, "name": fuel_name(f), "have": fh})
		if fh:
			have += 1
	return {"lines": lines, "set": sets[0] if not sets.is_empty() else {"have": 0, "need": 0}, "sets": sets, "muts": muts, "fuels": fuels, "have": have,
		"total": lines.size() + sets.size() + muts.size() + fuels.size()}


## A one-line spec, for logs and the guide.
static func spec_text(ad: Dictionary) -> String:
	var bits := PackedStringArray()
	for slot in ItemDB.SLOTS:
		var sp := slot_part(ad, slot)
		bits.append("%s %s%s" % [ItemDB.SLOT_NAMES.get(slot, slot), sp["name"], " (keystone)" if sp["kind"] == "keystone" else ""])
	return ", ".join(bits)
