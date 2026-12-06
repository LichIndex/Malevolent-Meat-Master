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
## Malevolent with near-perfect rolls (mean of six seeds 601..606, tools/balance/refit_v0102.py).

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
		"id": "whole_hog_napalm", "product": "Whole Hog Ferment", "arch": "Brawler",
		"tagline": "Every mutant alight sharpens the acid.",
		"pitch": "Paints the whole field alight and grows stronger for every mutant burning at once. This one runs Swamp Napalm and is built around the Swamp-King Altar.",
		"how": [
			"Whole Hog set, five pieces: FRESH GROUND: every unlit mutant you set alight refunds 40 fuel; HEAD COUNT: each burning elite counts as 3 mutants alight, and a burning boss counts as 10; THE DEAD COUNT: a mutant that dies burning keeps counting as alight for 6 s. Five pieces: WHOLE HOG.",
			"Hanging Mist keystone (shroud): Where your flame just swept hangs as a mist for 2 s; unlit mutants that walk into it catch fire with 4 stacks (and trigger Fresh Ground). Takes the shroud slot: no Heatsink or Insulated bonus.",
			"Swamp-King Altar, the exotic (chassis): FERMENT. While 8 or more mutants count as alight, Napalm bites shields and armor as hard as health.",
			"Swamp Napalm clings with one immortal stack and lands double stacks on lit targets. With it, Rendered Lard. Home: The Flesh Farms.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "whole_hog", "dest": "flesh_farms", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["shroud", "mist"], "aff": ["potent", "sticky", "recycling"],
		"lab": 21.50, "lab5": 29.70, "upgrade": {"exotic": "exo_napalm_chassis_3", "gain": 1.90, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Sweep wide across unlit packs and let trailing mist light stragglers for free fuel.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "whole_hog_fryer", "product": "Whole Hog Fry Basket", "arch": "Brawler",
		"tagline": "Wide basket. Cooks the shell too.",
		"pitch": "Paints the whole field alight and grows stronger for every mutant burning at once. This one runs Fryer Oil and is built around the Deep-Fry Throat.",
		"how": [
			"Whole Hog set, five pieces: FRESH GROUND: every unlit mutant you set alight refunds 40 fuel; HEAD COUNT: each burning elite counts as 3 mutants alight, and a burning boss counts as 10; THE DEAD COUNT: a mutant that dies burning keeps counting as alight for 6 s. Five pieces: WHOLE HOG.",
			"Hanging Mist keystone (shroud): Where your flame just swept hangs as a mist for 2 s; unlit mutants that walk into it catch fire with 4 stacks (and trigger Fresh Ground). Takes the shroud slot: no Heatsink or Insulated bonus.",
			"Deep-Fry Throat, the exotic (nozzle): FRY BASKET. The cone is 25% wider, and Fryer Oil bites shields and armor at x1.4.",
			"Fryer Oil rides a kill streak for up to +100% free flow. With it, Swamp Napalm. Home: The Flesh Farms.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "whole_hog", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["shroud", "mist"], "aff": ["potent", "sticky", "pressurized"],
		"lab": 20.20, "lab5": 27.90, "upgrade": {"exotic": "exo_fryer_nozzle_3", "gain": 1.30, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Sweep wide across unlit packs and let trailing mist light stragglers for free fuel.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "deep_fryer_fryer", "product": "Fry Station Seasoned Oil", "arch": "Brawler",
		"tagline": "Ten thousand batches deep and still bubbling.",
		"pitch": "Rides a roaring kill streak for free flow, zero heat, and wide close-range volleys. This one runs Fryer Oil and is built around the Deep-Fry Aorta.",
		"how": [
			"Deep Fryer set, five pieces: BOILING OIL: at a kill streak of 20 or higher, firing makes no heat; DOUBLE BATCH: every kill counts double toward your kill streak; OVERFLOW: your streak's free flow bonus climbs up to +175%. Five pieces: FEEDING TIME.",
			"Feeding Frenzy keystone (nozzle): A kill streak: every kill adds +10% to all your stacks (an elite counts five), up to +250%, on a wide Bloom frame (cone x2, -20% heat). After 6 s without a kill the streak drains, four kills' worth a second.",
			"Deep-Fry Aorta, the exotic (fuel line): SEASONED OIL. Every kill with Fryer Oil adds 6% Fryer damage this run (up to +400%). Fire the tank dry and half the seasoning goes with the old oil.",
			"Fryer Oil rides a kill streak for up to +100% free flow. With it, Rendered Lard. Home: The Flesh Farms.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Carousel chassis (Swaps take 0.1 s), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "deep_fryer", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["potent", "recycling", "sticky"],
		"lab": 31.00, "lab5": 34.90, "upgrade": {"exotic": "exo_fryer_line_3", "gain": 3.70, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep kills rolling inside close range so Boiling Oil holds gun heat at zero.", "channels": [["gun stacks", 72], ["reaction stacks", 23], ["reactions", 5]],
	},
	{
		"id": "deep_fryer_hooch", "product": "Fry Station Flashbang", "arch": "Brawler",
		"tagline": "Every kill is a camera flash.",
		"pitch": "Rides a roaring kill streak for free flow, zero heat, and wide close-range volleys. This one runs Rocket Hooch and is built around the Rocket Crown.",
		"how": [
			"Deep Fryer set, five pieces: BOILING OIL: at a kill streak of 20 or higher, firing makes no heat; DOUBLE BATCH: every kill counts double toward your kill streak; OVERFLOW: your streak's free flow bonus climbs up to +175%. Five pieces: FEEDING TIME.",
			"Feeding Frenzy keystone (nozzle): A kill streak: every kill adds +10% to all your stacks (an elite counts five), up to +250%, on a wide Bloom frame (cone x2, -20% heat). After 6 s without a kill the streak drains, four kills' worth a second.",
			"Rocket Crown, the exotic (igniter): FLASHBANG. A Hooch kill staggers everything within 80 px for 0.15 s and leaves 4 stacks on it.",
			"Rocket Hooch lands half of every stack's total burn immediately on hit. With it, Fryer Oil. Home: The Flesh Farms.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "deep_fryer", "dest": "flesh_farms", "fuels": ["fuel_hooch", "fuel_fryer"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["potent", "recycling", "searing"],
		"lab": 22.70, "lab5": 27.00, "upgrade": {"exotic": "exo_hooch_igniter_3", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep kills rolling inside close range so Boiling Oil holds gun heat at zero.", "channels": [["gun stacks", 58], ["upfront burst", 42]],
	},
	{
		"id": "grease_hooch", "product": "Grease Monkey Fireball", "arch": "Brawler",
		"tagline": "Add kills hurl homing fireballs into the boss.",
		"pitch": "Picks off the weakest link in the cone so Short Fuse and corpse blasts clear the rest. This one runs Rocket Hooch and is built around the Rocket Throat.",
		"how": [
			"Grease Fire set, five pieces: WEAKEST LINK: the mutant in the flame with the least health left takes +150% volley damage; GREASE TRAP: a mutant that dies blasts 30% of its max pools onto everything within 100 px; GREASE FIRE: corpse and Short Fuse blasts reach 200 px. Five pieces: BLASTWAVE.",
			"Short Fuse keystone (igniter): The moment a mutant falls under 50% health, it blasts 25% of its max pools onto everything within blast reach (and triggers a half-strength Blastwave). Takes the igniter slot: no Smoulder burn extension.",
			"Rocket Throat, the exotic (nozzle): FIREBALL. Every kill (and every 60 Hooch units fired) hurls a homing fireball at the toughest mutant in reach: 24% of dead max pools across 175 px plus 16 Hooch stacks.",
			"Rocket Hooch lands half of every stack's total burn immediately on hit. With it, Thermite Slurry. Home: the Smokehouse Outskirts.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "grease", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "short_fuse"], "aff": ["potent", "searing", "recycling"],
		"lab": 28.30, "lab5": 33.60, "upgrade": {"exotic": "exo_hooch_nozzle_3", "gain": 1.40, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Focus the weakest mutant in reach to set off Short Fuse and Grease Fire chains.", "channels": [["blasts", 52], ["the exotic", 26], ["the set", 22]],
	},
	{
		"id": "grease_thermite", "product": "Grease Monkey Smelter", "arch": "Brawler",
		"tagline": "Armor is just fuel you haven't melted.",
		"pitch": "Picks off the weakest link in the cone so Short Fuse and corpse blasts clear the rest. This one runs Thermite Slurry and is built around the Forge-Heart Aorta.",
		"how": [
			"Grease Fire set, five pieces: WEAKEST LINK: the mutant in the flame with the least health left takes +150% volley damage; GREASE TRAP: a mutant that dies blasts 30% of its max pools onto everything within 100 px; GREASE FIRE: corpse and Short Fuse blasts reach 200 px. Five pieces: BLASTWAVE.",
			"Short Fuse keystone (igniter): The moment a mutant falls under 50% health, it blasts 25% of its max pools onto everything within blast reach (and triggers a half-strength Blastwave). Takes the igniter slot: no Smoulder burn extension.",
			"Forge-Heart Aorta, the exotic (fuel line): SMELTER. Two-fuel pairs involving Thermite hit +50% harder, refund +10 fuel, and shave an extra 5% of remaining armor on pop.",
			"Thermite Slurry runs hot, eats armor, and permanently softens shelled targets. With it, Rocket Hooch. Home: the Smokehouse Outskirts.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Carousel chassis (Swaps take 0.1 s), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "grease", "dest": "outskirts", "fuels": ["fuel_thermite", "fuel_hooch"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "short_fuse"], "aff": ["potent", "searing", "recycling"],
		"lab": 28.00, "lab5": 33.60, "upgrade": {"exotic": "exo_thermite_line_3", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Focus the weakest mutant in reach to set off Short Fuse and Grease Fire chains.", "channels": [["blasts", 52], ["the set", 21], ["gun stacks", 15], ["reactions", 12]],
	},
	{
		"id": "oven_mitts_lard", "product": "Oven Mitts Greased Feed", "arch": "Brawler",
		"tagline": "Every four seconds it clears its throat.",
		"pitch": "Fights nose-to-nose inside 200 px with cheap volleys, rising brawl damage, and harmless cooked bites. This one runs Rendered Lard and is built around the Schmaltz Altar.",
		"how": [
			"Oven Mitts set, five pieces: IN THE POCKET: while a mutant stands within 200 px of the muzzle, volleys refund 50% of their fuel; TOE TO TOE: each second a mutant stands within 200 px adds +10% damage (up to +150%); COOKED: a mutant with 30+ stacks deals no contact damage on arrival (every 3 s), and a cooked boss misses 1 bite in 5. Five pieces: HOT HANDLE.",
			"Point-Blank keystone (igniter): +100% stack damage on the front rank (six nearest mutants) or anything within 280 px of the muzzle. Takes the igniter slot, and adds nothing to mutants standing further out.",
			"Schmaltz Altar, the exotic (chassis): GREASED FEED. Every 4 s the feed coughs grease over the cone: 12 Lard stacks, a 0.25 s stun and a 60% slow for 3 s.",
			"Rendered Lard runs cool and cuts fuel cost the longer a burst pours. With it, Fryer Oil. Home: the Rust Flats.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Bloom nozzle (Cone x2, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Vent Cowl shroud (Letting go above 50% heat vents it, burning everything within 120 px).",
		],
		"set": "oven_mitts", "dest": "rust_flats", "fuels": ["fuel_lard", "fuel_fryer"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["igniter", "point_blank"], "aff": ["potent", "sticky", "bulging"],
		"lab": 27.90, "lab5": 33.10, "upgrade": {"exotic": "exo_lard_chassis_3", "gain": 4.00, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Fight inside 200 px so In the Pocket refunds half your fuel and Toe to Toe climbs.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "oven_mitts_rad", "product": "Oven Mitts Radiation Sickness", "arch": "Brawler",
		"tagline": "One dose. It only gets worse for them.",
		"pitch": "Fights nose-to-nose inside 200 px with cheap volleys, rising brawl damage, and harmless cooked bites. This one runs Rad Syrup and is built around the Half-Life Altar.",
		"how": [
			"Oven Mitts set, five pieces: IN THE POCKET: while a mutant stands within 200 px of the muzzle, volleys refund 50% of their fuel; TOE TO TOE: each second a mutant stands within 200 px adds +10% damage (up to +150%); COOKED: a mutant with 30+ stacks deals no contact damage on arrival (every 3 s), and a cooked boss misses 1 bite in 5. Five pieces: HOT HANDLE.",
			"Point-Blank keystone (igniter): +100% stack damage on the front rank (six nearest mutants) or anything within 280 px of the muzzle. Takes the igniter slot, and adds nothing to mutants standing further out.",
			"Half-Life Altar, the exotic (chassis): RADIATION SICKNESS. From its first dose a mutant sickens every 2 s: 12% slower and +48% from everything each time, down to half speed and +200%.",
			"Rad Syrup ages on the target, climbing up to +80% stronger over time. With it, Rendered Lard. Home: the Rust Flats.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Bloom nozzle (Cone x2, -20% heat), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Vent Cowl shroud (Letting go above 50% heat vents it, burning everything within 120 px).",
		],
		"set": "oven_mitts", "dest": "rust_flats", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["igniter", "point_blank"], "aff": ["potent", "sticky", "recycling"],
		"lab": 29.80, "lab5": 36.40, "upgrade": {"exotic": "exo_rad_chassis_3", "gain": 7.20, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Fight inside 200 px so In the Pocket refunds half your fuel and Toe to Toe climbs.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "last_call_hooch", "product": "Last Call Chaser", "arch": "Lancer",
		"tagline": "Every swap pours the first burst on the house.",
		"pitch": "Fires crisp snap bursts after a brief breather so the opening volley lands free and hard. This one runs Rocket Hooch and is built around the Moonshine Sieve.",
		"how": [
			"Last Call set, five pieces: FIRST ROUND: after 1 s without firing, your next 200 units cost no fuel; SNAP SHOT: volleys in the first 1 s of a burst hit +30% harder; CLOSING TIME: Flashpoint and volatile Hooch damage land +30% harder. Five pieces: LAST CALL.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.0 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts). A kill still sets off Toxic, Volatile and Overkill.",
			"Moonshine Sieve, the exotic (filter): CHASER. Two-fuel pairs involving Hooch hit +50% harder; swapping into Hooch after 0.8 s of priming makes your next 45 Hooch units free and +65% stronger.",
			"Rocket Hooch lands half of every stack's total burn immediately on hit. With it, Ion Gel. Home: the Scorched Drive-In.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Carousel chassis (Swaps take 0.1 s), Booster pump (Pressure x1.5, +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "last_call", "dest": "drive_in", "fuels": ["fuel_hooch", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "sticky", "pressurized"],
		"lab": 27.50, "lab5": 32.90, "upgrade": {"exotic": "exo_hooch_filter_2", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Fire 1 s snap bursts, then pause 1 s so First Round and Snap Shot reset.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "last_call_thermite", "product": "Last Call Forge Blast", "arch": "Lancer",
		"tagline": "Hotter is better. Hottest is best.",
		"pitch": "Fires crisp snap bursts after a brief breather so the opening volley lands free and hard. This one runs Thermite Slurry and is built around the Crucible Bellows.",
		"how": [
			"Last Call set, five pieces: FIRST ROUND: after 1 s without firing, your next 200 units cost no fuel; SNAP SHOT: volleys in the first 1 s of a burst hit +30% harder; CLOSING TIME: Flashpoint and volatile Hooch damage land +30% harder. Five pieces: LAST CALL.",
			"Flashpoint keystone (igniter): A stack's whole burn lands the instant it is applied, at 1.4 times its total, and at 2.0 times that on anything close (the six nearest mutants, or within 220 px). Nothing lingers: Spreading, Chilling, Opportunist, Culling and Hellmouth do nothing (burn duration still counts). A kill still sets off Toxic, Volatile and Overkill.",
			"Crucible Bellows, the exotic (pump): FORGE BLAST. The hotter the gun, the harder Thermite hits: up to +200% at full heat. It heats the gun 20% faster.",
			"Thermite Slurry runs hot, eats armor, and permanently softens shelled targets. With it, Rocket Hooch. Home: the Scorched Drive-In.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "last_call", "dest": "drive_in", "fuels": ["fuel_thermite", "fuel_hooch"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "sticky", "cooled"],
		"lab": 27.10, "lab5": 32.40, "upgrade": {"exotic": "exo_thermite_pump_2", "gain": 0.60, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Fire 1 s snap bursts, then pause 1 s so First Round and Snap Shot reset.", "channels": [["Flashpoint", 100]],
	},
	{
		"id": "meltdown_thermite", "product": "Meltdown Lance", "arch": "Lancer",
		"tagline": "Narrow, long, and through the plating.",
		"pitch": "A long barrel with a grudge against anything big or standing beyond the 450 px line. This one runs Thermite Slurry and is built around the Forge-Heart Throat.",
		"how": [
			"Meltdown set, five pieces: BIG GAME: volleys that hit an elite or boss refund 50% of their fuel; MELTDOWN: elites and bosses take +400% volley damage; OVERHORIZON: mutants beyond the long-range line (450 px) take +300% volley damage. Five pieces: PRIME CUT.",
			"Trophy Rack keystone (igniter): Every elite or boss killed this run adds +1.25% damage to all your stacks, up to +300%. Takes the igniter slot: starts every run at +0% until big game falls.",
			"Forge-Heart Throat, the exotic (nozzle): LANCE. The cone narrows to 67% of its width and reaches 40% further; everything in the line takes +60%, and its armor x3.5.",
			"Thermite Slurry runs hot, eats armor, and permanently softens shelled targets. With it, Ion Gel. Home: the Reactor Row.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Lance nozzle (Range x1.2, +40% burn duration), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "meltdown", "dest": "reactor_row", "fuels": ["fuel_thermite", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "trophy_rack"], "aff": ["potent", "searing", "sticky"],
		"lab": 29.70, "lab5": 34.00, "upgrade": {"exotic": "exo_thermite_nozzle_3", "gain": 2.70, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Pick off elites and bosses beyond 450 px to stack permanent Trophy Rack power.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "meltdown_ion", "product": "Meltdown Chain Lightning", "arch": "Lancer",
		"tagline": "It keeps going after you stop aiming.",
		"pitch": "A long barrel with a grudge against anything big or standing beyond the 450 px line. This one runs Ion Gel and is built around the Storm Throat.",
		"how": [
			"Meltdown set, five pieces: BIG GAME: volleys that hit an elite or boss refund 50% of their fuel; MELTDOWN: elites and bosses take +400% volley damage; OVERHORIZON: mutants beyond the long-range line (450 px) take +300% volley damage. Five pieces: PRIME CUT.",
			"Trophy Rack keystone (igniter): Every elite or boss killed this run adds +1.25% damage to all your stacks, up to +300%. Takes the igniter slot: starts every run at +0% until big game falls.",
			"Storm Throat, the exotic (nozzle): CHAIN LIGHTNING. Ion Gel hits its cone +50%, then arcs to 10 more mutants beyond it at x14, each arc 10% weaker. Each mutant an arc reaches is jolted: stunned 0.5 s.",
			"Ion Gel charges while idle and unleashes up to +300% burst damage. With it, Thermite Slurry. Home: the Reactor Row.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Lance nozzle (Range x1.2, +40% burn duration), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "meltdown", "dest": "reactor_row", "fuels": ["fuel_ion", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "trophy_rack"], "aff": ["potent", "searing", "sticky"],
		"lab": 33.30, "lab5": 35.60, "upgrade": {"exotic": "exo_ion_nozzle_3", "gain": 0.50, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Pick off elites and bosses beyond 450 px to stack permanent Trophy Rack power.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "nutcracker_thermite", "product": "Nutcracker Cracked Open", "arch": "Lancer",
		"tagline": "One plate goes and the neighbours crack for good.",
		"pitch": "Cracks shields and plating into chain-reacting shell bursts that refund fuel and temper the gun. This one runs Thermite Slurry and is built around the Crucible Sieve.",
		"how": [
			"Nutcracker set, five pieces: SLAG FEED: hitting shells refunds 45% fuel; breaking a shell refunds 20 fuel (60 elite/boss) and gives 65% refund for 3 s; SHELL BURST: a broken shield or armor blasts 100% of its max pool onto the mutant and everything within 150 px; CRACK: bursts hit 200% across 200 px, trigger at half strength at 50% shell, and chain-break nearby shells. Five pieces: WHITE-HOT.",
			"Can Opener keystone (chassis): Each tank bites both shields and armor at its best shell multiplier (health bite stays untouched). Takes the chassis slot: no Saddle Tank capacity/regen bonus.",
			"Crucible Sieve, the exotic (filter): CRACKED OPEN. Breaking a shell (or taking a boss shell under 50%) stuns within 180 px for 2 s and cracks those mutants open for good: +150% damage from everything.",
			"Thermite Slurry runs hot, eats armor, and permanently softens shelled targets. With it, Ion Gel. Home: the Tank Graveyard.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Lance nozzle (Range x1.2, +40% burn duration), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "nutcracker", "dest": "tank_graveyard", "fuels": ["fuel_thermite", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["chassis", "can_opener"], "aff": ["potent", "searing", "recycling"],
		"lab": 28.00, "lab5": 32.30, "upgrade": {"exotic": "exo_thermite_filter_2", "gain": 1.80, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Aim at shielded or armored targets first to chain Nutcracker bursts and White-Hot temper.", "channels": [["the set", 74], ["gun stacks", 21], ["reactions", 5]],
	},
	{
		"id": "nutcracker_ion", "product": "Nutcracker EMP", "arch": "Lancer",
		"tagline": "Pop one shield and the room hears about it.",
		"pitch": "Cracks shields and plating into chain-reacting shell bursts that refund fuel and temper the gun. This one runs Ion Gel and is built around the Storm Crown.",
		"how": [
			"Nutcracker set, five pieces: SLAG FEED: hitting shells refunds 45% fuel; breaking a shell refunds 20 fuel (60 elite/boss) and gives 65% refund for 3 s; SHELL BURST: a broken shield or armor blasts 100% of its max pool onto the mutant and everything within 150 px; CRACK: bursts hit 200% across 200 px, trigger at half strength at 50% shell, and chain-break nearby shells. Five pieces: WHITE-HOT.",
			"Can Opener keystone (chassis): Each tank bites both shields and armor at its best shell multiplier (health bite stays untouched). Takes the chassis slot: no Saddle Tank capacity/regen bonus.",
			"Storm Crown, the exotic (igniter): EMP. Breaking a shell blasts 65% of that shell's max pool across 320 px onto all pools and stuns for 1.5 s.",
			"Ion Gel charges while idle and unleashes up to +300% burst damage. With it, Thermite Slurry. Home: the Tank Graveyard.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Lance nozzle (Range x1.2, +40% burn duration), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "nutcracker", "dest": "tank_graveyard", "fuels": ["fuel_ion", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["chassis", "can_opener"], "aff": ["potent", "searing", "cooled"],
		"lab": 28.70, "lab5": 31.30, "upgrade": {"exotic": "exo_ion_igniter_3", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Aim at shielded or armored targets first to chain Nutcracker bursts and White-Hot temper.", "channels": [["the set", 66], ["gun stacks", 16], ["the exotic", 11], ["reactions", 7]],
	},
	{
		"id": "tesla_ion", "product": "Coilworks Overload", "arch": "Lancer",
		"tagline": "One shield goes and nobody moves.",
		"pitch": "Cracks shields and arcs high-voltage chains across six nearby mutants, rebounding onto lone bosses. This one runs Ion Gel and is built around the Capacitor Sieve.",
		"how": [
			"Tesla Coilworks set, five pieces: LIVE CONDUIT: volleys hitting a shelled mutant refund 30% fuel, and breaking a shell refunds 12 fuel (36 on elites/bosses); ARC BREAK: breaking a shield stuns for 1 s; ARC: every hit chains to 6 nearby mutants at +100% damage (unspent links arc back onto the target at half strength). Five pieces: LONG SHOT.",
			"Can Opener keystone (chassis): Each tank bites both shields and armor at its best shell multiplier (health bite stays untouched). Takes the chassis slot: no Saddle Tank capacity/regen bonus.",
			"Capacitor Sieve, the exotic (filter): OVERLOAD. Breaking a shell (or taking a boss shell under 50%) stuns within 180 px for 1.5 s and overloads them for 6 s: +120% damage taken.",
			"Ion Gel charges while idle and unleashes up to +300% burst damage. With it, Thermite Slurry. Home: the Glow Crater.",
			"The pieces sit on: Capillary fuel line (+35% stack damage, -20% heat), Lance nozzle (Range x1.2, +40% burn duration), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "tesla", "dest": "glow_crater", "fuels": ["fuel_ion", "fuel_thermite"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["chassis", "can_opener"], "aff": ["potent", "sticky", "recycling"],
		"lab": 32.50, "lab5": 36.60, "upgrade": {"exotic": "exo_ion_filter_2", "gain": 5.00, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Aim at shelled targets at long range so Live Conduit refunds fuel and Arc chains across six mutants.", "channels": [["gun stacks", 50], ["gear stacks", 33], ["reactions", 17]],
	},
	{
		"id": "tesla_hooch", "product": "Coilworks Rocket Line", "arch": "Lancer",
		"tagline": "Delivers to the thickest part of the crowd.",
		"pitch": "Cracks shields and arcs high-voltage chains across six nearby mutants, rebounding onto lone bosses. This one runs Rocket Hooch and is built around the Rocket Aorta.",
		"how": [
			"Tesla Coilworks set, five pieces: LIVE CONDUIT: volleys hitting a shelled mutant refund 30% fuel, and breaking a shell refunds 12 fuel (36 on elites/bosses); ARC BREAK: breaking a shield stuns for 1 s; ARC: every hit chains to 6 nearby mutants at +100% damage (unspent links arc back onto the target at half strength). Five pieces: LONG SHOT.",
			"Can Opener keystone (chassis): Each tank bites both shields and armor at its best shell multiplier (health bite stays untouched). Takes the chassis slot: no Saddle Tank capacity/regen bonus.",
			"Rocket Aorta, the exotic (fuel line): ROCKET LINE. Every 3 s a rocket lands 80 Hooch stacks and a 1 s stun on the thickest knot of mutants in range.",
			"Rocket Hooch lands half of every stack's total burn immediately on hit. With it, Ion Gel. Home: the Glow Crater.",
			"The pieces sit on: Capillary fuel line (+35% stack damage, -20% heat), Lance nozzle (Range x1.2, +40% burn duration), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Catalyst filter (+35% vs shields and armor), Heatsink shroud (Cooling x1.6).",
		],
		"set": "tesla", "dest": "glow_crater", "fuels": ["fuel_hooch", "fuel_ion"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["chassis", "can_opener"], "aff": ["potent", "sticky", "pressurized"],
		"lab": 28.90, "lab5": 33.50, "upgrade": {"exotic": "exo_hooch_line_3", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Aim at shelled targets at long range so Live Conduit refunds fuel and Arc chains across six mutants.", "channels": [["gear stacks", 46], ["reactions", 28], ["gun stacks", 26]],
	},
	{
		"id": "hellmouth_lard", "product": "Hellmouth Gusher", "arch": "Furnace",
		"tagline": "Every hundred stacks, pressurized grease erupts.",
		"pitch": "Holds the stream on one victim until the stacks tower and never go out. This one runs Rendered Lard and is built around the Drippings Bellows.",
		"how": [
			"Hellmouth set, five pieces: DRIP TRAY: every 200 stacks landed on your deepest target refund 20 fuel (up to 75% of the volley's fuel); DIG IN: holding on your deepest target ramps up to +175% extra stacks per unit over 3 s; HELLMOUTH: stacks stop expiring while the mutant stays in the cone. Five pieces: WELL DONE.",
			"Dead Man's Grip keystone (shroud): Once you fire, the trigger stays locked until the tank is dry or the gun reaches 100% heat, adding +40% extra stacks/unit per second held on your deepest target (up to +175%). You cannot let go early: every burst ends empty or locked out.",
			"Drippings Bellows, the exotic (pump): GUSHER. Hitting a mutant carrying 100+ Lard stacks refunds 20% fuel, and every 320 Lard stacks on it erupts 13% of its remaining Lard burn across 175 px onto all pools.",
			"Rendered Lard runs cool and cuts fuel cost the longer a burst pours. With it, Thermite Slurry. Home: the Neon Strip.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Lance nozzle (Range x1.2, +40% burn duration), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "hellmouth", "dest": "neon_strip", "fuels": ["fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["shroud", "dead_mans_grip"], "aff": ["potent", "pressurized", "bulging"],
		"lab": 26.90, "lab5": 31.80, "upgrade": {"exotic": "exo_lard_pump_2", "gain": 2.70, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Commit to your deepest target: once pulled, the trigger holds until empty or full heat.", "channels": [["the exotic", 65], ["gun stacks", 35]],
	},
	{
		"id": "hellmouth_rad", "product": "Hellmouth Dose", "arch": "Furnace",
		"tagline": "It remembers every drop.",
		"pitch": "Holds the stream on one victim until the stacks tower and never go out. This one runs Rad Syrup and is built around the Isotope Bellows.",
		"how": [
			"Hellmouth set, five pieces: DRIP TRAY: every 200 stacks landed on your deepest target refund 20 fuel (up to 75% of the volley's fuel); DIG IN: holding on your deepest target ramps up to +175% extra stacks per unit over 3 s; HELLMOUTH: stacks stop expiring while the mutant stays in the cone. Five pieces: WELL DONE.",
			"Dead Man's Grip keystone (shroud): Once you fire, the trigger stays locked until the tank is dry or the gun reaches 100% heat, adding +40% extra stacks/unit per second held on your deepest target (up to +175%). You cannot let go early: every burst ends empty or locked out.",
			"Isotope Bellows, the exotic (pump): DOSE. Every Rad stack that has ever landed on a mutant raises Rad Syrup's damage on it by 10% (up to +400%).",
			"Rad Syrup ages on the target, climbing up to +80% stronger over time. With it, Rendered Lard. Home: the Neon Strip.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Lance nozzle (Range x1.2, +40% burn duration), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "hellmouth", "dest": "neon_strip", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["shroud", "dead_mans_grip"], "aff": ["potent", "sticky", "bulging"],
		"lab": 23.20, "lab5": 29.60, "upgrade": {"exotic": "exo_rad_pump_2", "gain": 4.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Commit to your deepest target: once pulled, the trigger holds until empty or full heat.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "boiler_room_thermite", "product": "Boiler Room Heat Sink", "arch": "Furnace",
		"tagline": "Past half heat it burns the fever, not the fuel.",
		"pitch": "Runs red-hot on purpose: heat cuts fuel cost, multiplies stacks, and opens a free redline window. This one runs Thermite Slurry and is built around the Forge-Heart Altar.",
		"how": [
			"Boiler Room set, five pieces: STOKED FEED: the hotter the gun, the less fuel a unit costs (up to 60% less at full heat); SUPERHEATED: stacks deal +5% damage per 1% of heat (up to +500% at full heat); PRESSURE COOKER: reaching 100% heat opens 3 s with no lockout and +50% flow before venting (every 45 s). Five pieces: BLOWOFF.",
			"Fever Grip keystone (shroud): +25% stack damage per 5% heat (up to +500% at full heat), and heat cap +40%. A lockout at 100% heat lasts twice as long.",
			"Forge-Heart Altar, the exotic (chassis): HEAT SINK. Above half heat Thermite burns the gun's heat instead of fuel, and hits +50%.",
			"Thermite Slurry runs hot, eats armor, and permanently softens shelled targets. With it, Rocket Hooch. Home: the Smelter Pits.",
			"The pieces sit on: Spool-Up Coil fuel line (Flow climbs from x0.6 to x1.6 over 3 s of held fire), Fan nozzle (Cone x1.5), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "boiler_room", "dest": "smelter_pits", "fuels": ["fuel_thermite", "fuel_hooch"],
		"lanes": {"line": "spool", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "searing", "bulging"],
		"lab": 28.50, "lab5": 31.80, "upgrade": {"exotic": "exo_thermite_chassis_3", "gain": 1.70, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep heat high without locking out early, riding Pressure Cooker at the redline.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "boiler_room_hooch", "product": "Boiler Room Redline", "arch": "Furnace",
		"tagline": "The needle belongs in the red.",
		"pitch": "Runs red-hot on purpose: heat cuts fuel cost, multiplies stacks, and opens a free redline window. This one runs Rocket Hooch and is built around the Moonshine Bellows.",
		"how": [
			"Boiler Room set, five pieces: STOKED FEED: the hotter the gun, the less fuel a unit costs (up to 60% less at full heat); SUPERHEATED: stacks deal +5% damage per 1% of heat (up to +500% at full heat); PRESSURE COOKER: reaching 100% heat opens 3 s with no lockout and +50% flow before venting (every 45 s). Five pieces: BLOWOFF.",
			"Fever Grip keystone (shroud): +25% stack damage per 5% heat (up to +500% at full heat), and heat cap +40%. A lockout at 100% heat lasts twice as long.",
			"Moonshine Bellows, the exotic (pump): REDLINE. Past half heat Hooch hits harder the hotter the gun: +300% at full heat. It heats the gun 25% faster.",
			"Rocket Hooch lands half of every stack's total burn immediately on hit. With it, Thermite Slurry. Home: the Smelter Pits.",
			"The pieces sit on: Spool-Up Coil fuel line (Flow climbs from x0.6 to x1.6 over 3 s of held fire), Fan nozzle (Cone x1.5), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "boiler_room", "dest": "smelter_pits", "fuels": ["fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "spool", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "searing", "recycling"],
		"lab": 26.80, "lab5": 29.40, "upgrade": {"exotic": "exo_hooch_pump_2", "gain": 0.60, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep heat high without locking out early, riding Pressure Cooker at the redline.", "channels": [["gun stacks", 62], ["upfront burst", 38]],
	},
	{
		"id": "hot_plate_napalm", "product": "Hot Plate Glob Launcher", "arch": "Furnace",
		"tagline": "Serving sizes have increased.",
		"pitch": "Lays joined firebreak patches at the tip of the flame that slow and roast everything crossing them. This one runs Swamp Napalm and is built around the Jelly Bellows.",
		"how": [
			"Hot Plate set, five pieces: GRIDDLE: the far end of your flame leaves a burning patch (4 s): 32 stacks a second on mutants in it; SIMMER PLATE: the patch burns 64 stacks a second and slows mutants on it 30%; FIREBREAK: 96 stacks a second, and patches that touch last as long as any one is fed. Five pieces: SEAR.",
			"Fever Grip keystone (shroud): +25% stack damage per 5% heat (up to +500% at full heat), and heat cap +40%. A lockout at 100% heat lasts twice as long.",
			"Jelly Bellows, the exotic (pump): GLOB LAUNCHER. Twice a second one glob lands everything the pump would have sprayed on a 150 px splat, at x3.",
			"Swamp Napalm clings with one immortal stack and lands double stacks on lit targets. With it, Thermite Slurry. Home: the Smelter Pits.",
			"The pieces sit on: Spool-Up Coil fuel line (Flow climbs from x0.6 to x1.6 over 3 s of held fire), Fan nozzle (Cone x1.5), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "hot_plate", "dest": "smelter_pits", "fuels": ["fuel_napalm", "fuel_thermite"],
		"lanes": {"line": "spool", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "sticky", "searing"],
		"lab": 25.60, "lab5": 28.00, "upgrade": {"exotic": "exo_napalm_pump_2", "gain": 0.50, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep Fever Grip hot without locking out while sweeping joined Firebreak patches across the approach.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "hot_plate_rad", "product": "Hot Plate Critical Mass", "arch": "Furnace",
		"tagline": "Sixty stacks and counting down.",
		"pitch": "Lays joined firebreak patches at the tip of the flame that slow and roast everything crossing them. This one runs Rad Syrup and is built around the Half-Life Crown.",
		"how": [
			"Hot Plate set, five pieces: GRIDDLE: the far end of your flame leaves a burning patch (4 s): 32 stacks a second on mutants in it; SIMMER PLATE: the patch burns 64 stacks a second and slows mutants on it 30%; FIREBREAK: 96 stacks a second, and patches that touch last as long as any one is fed. Five pieces: SEAR.",
			"Fever Grip keystone (shroud): +25% stack damage per 5% heat (up to +500% at full heat), and heat cap +40%. A lockout at 100% heat lasts twice as long.",
			"Half-Life Crown, the exotic (igniter): CRITICAL MASS. At 60 Rad stacks a mutant goes critical, once: 100% of what its Rad had left hits everything within 120 px, and each gets 15 stacks.",
			"Rad Syrup ages on the target, climbing up to +80% stronger over time. With it, Thermite Slurry. Home: the Smelter Pits.",
			"The pieces sit on: Spool-Up Coil fuel line (Flow climbs from x0.6 to x1.6 over 3 s of held fire), Fan nozzle (Cone x1.5), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "hot_plate", "dest": "smelter_pits", "fuels": ["fuel_rad", "fuel_thermite"],
		"lanes": {"line": "spool", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "sticky", "searing"],
		"lab": 22.30, "lab5": 26.90, "upgrade": {"exotic": "exo_rad_igniter_3", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep Fever Grip hot without locking out while sweeping joined Firebreak patches across the approach.", "channels": [["gun stacks", 73], ["the exotic", 18], ["set stacks", 9]],
	},
	{
		"id": "glacier_ion", "product": "Glacier Works Pulse", "arch": "Miser",
		"tagline": "Two seconds of nothing, then all of it.",
		"pitch": "Holds fire to bank a full charge, then unloads a supercharged burst while kills refill the cell. This one runs Ion Gel and is built around the Capacitor Bellows.",
		"how": [
			"Glacier Works set, five pieces: COLD BANK: tanks refill twice as fast (+100%) while you aren't firing; RECAPTURE: every kill restores 30% of a full charge; DEEP CELL: a full charge lasts 6 s of firing. Five pieces: OVERCHARGE.",
			"Capacitor keystone (shroud): Doubles your gun's charge bonus, and once triggered fires the entire charge out. The gun refuses to fire until its charge is 100% full.",
			"Capacitor Bellows, the exotic (pump): PULSE. Ion Gel charges for 2 s and fires it all at once in a double cone at +150%, with a half-second stun.",
			"Ion Gel charges while idle and unleashes up to +300% burst damage. With it, Rendered Lard. Home: the Sewer Delta.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Booster pump (Pressure x1.5, +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5).",
		],
		"set": "glacier", "dest": "sewer_delta", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "saddle", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["shroud", "capacitor"], "aff": ["potent", "cooled", "pressurized"],
		"lab": 26.60, "lab5": 34.40, "upgrade": {"exotic": "exo_ion_pump_2", "gain": 3.40, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Wait for a 100% charge, then unload the entire cell in one burst.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "glacier_napalm", "product": "Glacier Works Ferment", "arch": "Miser",
		"tagline": "Every mutant alight sharpens the acid.",
		"pitch": "Holds fire to bank a full charge, then unloads a supercharged burst while kills refill the cell. This one runs Swamp Napalm and is built around the Swamp-King Altar.",
		"how": [
			"Glacier Works set, five pieces: COLD BANK: tanks refill twice as fast (+100%) while you aren't firing; RECAPTURE: every kill restores 30% of a full charge; DEEP CELL: a full charge lasts 6 s of firing. Five pieces: OVERCHARGE.",
			"Double Distill keystone (igniter): Firing a tank for up to 1.0 s charges a handoff: swapping empowers the new tank up to +85% damage for 2.8 s. Staying on one tank past 5 s trims damage by 20% until you swap.",
			"Swamp-King Altar, the exotic (chassis): FERMENT. While 8 or more mutants count as alight, Napalm bites shields and armor as hard as health.",
			"Swamp Napalm clings with one immortal stack and lands double stacks on lit targets. With it, Ion Gel. Home: the Sewer Delta.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Carousel chassis (Swaps take 0.1 s), Booster pump (Pressure x1.5, +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "glacier", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "double_distill"], "aff": ["potent", "sticky", "cooled"],
		"lab": 24.50, "lab5": 28.00, "upgrade": {"exotic": "exo_napalm_chassis_3", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Bank charge on Ion Gel between bursts, then quick-swap with Swamp Napalm for Double Distill and Ferment.", "channels": [["gun stacks", 69], ["reactions", 31]],
	},
	{
		"id": "slow_cooker_rad", "product": "Slow Cooker Half-Life", "arch": "Miser",
		"tagline": "It never quite goes away.",
		"pitch": "Lights them once and lets time do the cooking while chilled crowds crawl toward the truck. This one runs Rad Syrup and is built around the Half-Life Aorta.",
		"how": [
			"Slow Cooker set, five pieces: LOW SIMMER: burning mutants move 25% slower; RIPE: once a mutant's oldest aging stack has burned for 4 s, that fuel hits twice as hard (+100%); SLOW COOK: every fuel ages at +25% damage per second on the mutant, up to +250%. Five pieces: LOW AND SLOW.",
			"Marinade keystone (igniter): Every stack of an aging fuel on a mutant burns as old as the oldest stack on it. Takes the igniter slot: does nothing for fuels that do not age.",
			"Half-Life Aorta, the exotic (fuel line): HALF-LIFE. Rad Syrup burns x4 as long and ages x2 as fast.",
			"Rad Syrup ages on the target, climbing up to +80% stronger over time. With it, Rendered Lard. Home: the Fungal Bog.",
			"The pieces sit on: Capillary fuel line (+35% stack damage, -20% heat), Fan nozzle (Cone x1.5), Carousel chassis (Swaps take 0.1 s), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "slow_cooker", "dest": "fungal_bog", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "marinade"], "aff": ["potent", "sticky", "recycling"],
		"lab": 25.20, "lab5": 27.50, "upgrade": {"exotic": "exo_rad_line_3", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Tag each group once and let Marinade age every stack to full ripeness.", "channels": [["gun stacks", 88], ["reaction stacks", 6], ["reactions", 6]],
	},
	{
		"id": "slow_cooker_lard", "product": "Slow Cooker Clarified", "arch": "Miser",
		"tagline": "Aged Lard gets right under the shell.",
		"pitch": "Lights them once and lets time do the cooking while chilled crowds crawl toward the truck. This one runs Rendered Lard and is built around the Drippings Sieve.",
		"how": [
			"Slow Cooker set, five pieces: LOW SIMMER: burning mutants move 25% slower; RIPE: once a mutant's oldest aging stack has burned for 4 s, that fuel hits twice as hard (+100%); SLOW COOK: every fuel ages at +25% damage per second on the mutant, up to +250%. Five pieces: LOW AND SLOW.",
			"Marinade keystone (igniter): Every stack of an aging fuel on a mutant burns as old as the oldest stack on it. Takes the igniter slot: does nothing for fuels that do not age.",
			"Drippings Sieve, the exotic (filter): CLARIFIED. Once a mutant carries 100 or more Lard stacks, Lard bites its shields and armor as hard as its health.",
			"Rendered Lard runs cool and cuts fuel cost the longer a burst pours. With it, Rad Syrup. Home: the Fungal Bog.",
			"The pieces sit on: Capillary fuel line (+35% stack damage, -20% heat), Fan nozzle (Cone x1.5), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "slow_cooker", "dest": "fungal_bog", "fuels": ["fuel_lard", "fuel_rad"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "marinade"], "aff": ["potent", "sticky", "recycling"],
		"lab": 25.80, "lab5": 28.80, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 0.60, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Tag each group once and let Marinade age every stack to full ripeness.", "channels": [["gun stacks", 100]],
	},
	{
		"id": "potluck_napalm", "product": "Potluck Contagion", "arch": "Miser",
		"tagline": "Shared fire mutates and hops again.",
		"pitch": "Passes burning stacks from neighbour to neighbour across the pack and refunds fuel for every share. This one runs Swamp Napalm and is built around the Swamp-King Throat.",
		"how": [
			"Potluck set, five pieces: PASS THE BOWL: every stack Potluck or Contagion shares onto another mutant refunds 0.2 fuel; FAMILY STYLE: each second every burning mutant copies 25% of its unshared stacks onto the 4 nearest within 100 px; FULL TABLE: Potluck shares across 150 px onto up to 8 nearby mutants each second. Five pieces: STILL HOT.",
			"Carrier Rig keystone (chassis): Every volley also copies 100% of its stacks onto the 3 nearest mutants within 100 px of each mutant hit. Takes the chassis slot: no Saddle Tank +200% capacity/regen or Carousel fast swap.",
			"Swamp-King Throat, the exotic (nozzle): CONTAGION. Mutants carrying shared stacks take +25% burn damage and hop 18% of their stacks each second onto up to 4 neighbours within 155 px.",
			"Swamp Napalm clings with one immortal stack and lands double stacks on lit targets. With it, Rad Syrup. Home: the Bloat Marsh.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "potluck", "dest": "bloat_marsh", "fuels": ["fuel_napalm", "fuel_rad"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["chassis", "carrier"], "aff": ["potent", "sticky", "recycling"],
		"lab": 30.30, "lab5": 35.70, "upgrade": {"exotic": "exo_napalm_nozzle_3", "gain": 2.50, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Spray into tight knots so Carrier Rig and Potluck pass stacks across the crowd.", "channels": [["exotic stacks", 52], ["set stacks", 27], ["reactions", 16], ["gun stacks", 5]],
	},
	{
		"id": "potluck_rad", "product": "Potluck Glow", "arch": "Miser",
		"tagline": "Stand next to the glowing one. Go on.",
		"pitch": "Passes burning stacks from neighbour to neighbour across the pack and refunds fuel for every share. This one runs Rad Syrup and is built around the Glowing Mitt.",
		"how": [
			"Potluck set, five pieces: PASS THE BOWL: every stack Potluck or Contagion shares onto another mutant refunds 0.2 fuel; FAMILY STYLE: each second every burning mutant copies 25% of its unshared stacks onto the 4 nearest within 100 px; FULL TABLE: Potluck shares across 150 px onto up to 8 nearby mutants each second. Five pieces: STILL HOT.",
			"Carrier Rig keystone (chassis): Every volley also copies 100% of its stacks onto the 3 nearest mutants within 100 px of each mutant hit. Takes the chassis slot: no Saddle Tank +200% capacity/regen or Carousel fast swap.",
			"Glowing Mitt, the exotic (shroud): GLOW. Each second a mutant with Rad Syrup on it passes 8 stacks within 90 px; in two-fuel pairs Rad hits +40% harder and irradiated marks age all burns +50% faster.",
			"Rad Syrup ages on the target, climbing up to +80% stronger over time. With it, Swamp Napalm. Home: the Bloat Marsh.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "potluck", "dest": "bloat_marsh", "fuels": ["fuel_rad", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["chassis", "carrier"], "aff": ["potent", "sticky", "cooled"],
		"lab": 29.00, "lab5": 35.00, "upgrade": {"exotic": "exo_rad_shroud_1", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Spray into tight knots so Carrier Rig and Potluck pass stacks across the crowd.", "channels": [["set stacks", 67], ["reactions", 21], ["gun stacks", 12]],
	},
	{
		"id": "freezer_fryer", "product": "Walk-In Freezer Fried Stiff", "arch": "Miser",
		"tagline": "Golden, crisp and not going anywhere.",
		"pitch": "Chills burning mutants to a standstill, freezes them solid, and shatters the wounded. This one runs Fryer Oil and is built around the Batter Mitt.",
		"how": [
			"Walk-In Freezer set, five pieces: DEEP CHILL: burning mutants slow by 9% a second, up to 55%; FLASH FREEZE: at full chill a mutant freezes for 2.5 s, once every 5 s (a boss 1.25 s); SHATTER: a frozen mutant under 20% health breaks at once, and frozen deaths burst 50% max health across 150 px. Five pieces: COLD SNAP.",
			"Cryo Tap keystone (igniter): Volleys on chilled, slowed or stunned mutants refund 40% fuel; freezing refunds 10 fuel; frozen or max-chilled mutants take +35% burn damage and at least x0.55 on shells. Takes the igniter slot: requires chill, slow or freeze to pay off.",
			"Batter Mitt, the exotic (shroud): FRIED STIFF. A mutant Fryer Oil touched in the last 3 s is slowed 60%.",
			"Fryer Oil rides a kill streak for up to +100% free flow. With it, Ion Gel. Home: the Static Fields.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Saddle Tank chassis (One mount with +200% capacity and +200% regen), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "freezer", "dest": "static_fields", "fuels": ["fuel_fryer", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "cryo_tap"], "aff": ["potent", "sticky", "recycling"],
		"lab": 25.00, "lab5": 29.10, "upgrade": {"exotic": "exo_fryer_shroud_1", "gain": 0.50, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep the front rank chilled and frozen for Cryo Tap refunds and Shatter bursts.", "channels": [["gun stacks", 62], ["blasts", 38]],
	},
	{
		"id": "freezer_lard", "product": "Walk-In Freezer Slick", "arch": "Miser",
		"tagline": "Whatever you hit loses its footing and its nerve.",
		"pitch": "Chills burning mutants to a standstill, freezes them solid, and shatters the wounded. This one runs Rendered Lard and is built around the Tallow Mitt.",
		"how": [
			"Walk-In Freezer set, five pieces: DEEP CHILL: burning mutants slow by 9% a second, up to 55%; FLASH FREEZE: at full chill a mutant freezes for 2.5 s, once every 5 s (a boss 1.25 s); SHATTER: a frozen mutant under 20% health breaks at once, and frozen deaths burst 50% max health across 150 px. Five pieces: COLD SNAP.",
			"Cryo Tap keystone (igniter): Volleys on chilled, slowed or stunned mutants refund 40% fuel; freezing refunds 10 fuel; frozen or max-chilled mutants take +35% burn damage and at least x0.55 on shells. Takes the igniter slot: requires chill, slow or freeze to pay off.",
			"Tallow Mitt, the exotic (shroud): SLICK. Two-fuel pairs involving Lard hit +65% harder, refund +10 fuel on pop, and Lard marks slow an extra 12%.",
			"Rendered Lard runs cool and cuts fuel cost the longer a burst pours. With it, Ion Gel. Home: the Static Fields.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Carousel chassis (Swaps take 0.1 s), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "freezer", "dest": "static_fields", "fuels": ["fuel_lard", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "cryo_tap"], "aff": ["potent", "sticky", "bulging"],
		"lab": 31.20, "lab5": 36.00, "upgrade": {"exotic": "exo_lard_shroud_1", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Keep the front rank chilled and frozen for Cryo Tap refunds and Shatter bursts.", "channels": [["blasts", 43], ["gun stacks", 40], ["reaction stacks", 10], ["reactions", 7]],
	},
	{
		"id": "test_kitchen_napalm", "product": "Test Kitchen Seeps Through", "arch": "Juggler",
		"tagline": "Reaction pops drench the neighbours in Napalm.",
		"pitch": "Cycles two fuels rapidly to pop ordered pair reactions that chain across burning crowds. This one runs Swamp Napalm and is built around the Jelly Sieve.",
		"how": [
			"Test Kitchen set, five pieces: EXOTHERMIC: each two-fuel reaction pop refunds 8 fuel (up to 50/s) and sheds 4% heat (up to 12%/s); CATALYST BENCH: reaction pops deal +90% damage, wait 45% less, and track cooldowns per ordered fuel pair; CHAIN REACTION: each reaction pop jumps onto up to 3 burning mutants within 195 px (rebounds onto a lone target). Five pieces: CASCADE.",
			"Reaction Chamber keystone (pump): For 2.5 s after a tank swap, two-fuel reaction pops hit +160% harder and wait 45% less; +15% flow. Only active after swapping tanks; takes the pump slot.",
			"Jelly Sieve, the exotic (filter): SEEPS THROUGH. While 8 or more mutants count as alight, every mutant alight takes 160 free Napalm stacks each second.",
			"Swamp Napalm clings with one immortal stack and lands double stacks on lit targets. With it, Rocket Hooch. Home: The Food Court.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Carousel chassis (Swaps take 0.1 s), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "test_kitchen", "dest": "food_court", "fuels": ["fuel_napalm", "fuel_hooch"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["pump", "reaction_chamber"], "aff": ["catalytic", "potent", "sticky"],
		"lab": 32.40, "lab5": 37.10, "upgrade": {"exotic": "exo_napalm_filter_2", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Alternate tanks every second on burning groups to trigger Reaction Chamber pops.", "channels": [["reactions", 100]],
	},
	{
		"id": "test_kitchen_ion", "product": "Test Kitchen Parallel Circuit", "arch": "Juggler",
		"tagline": "Every reaction pop supercharges the next Ion volley.",
		"pitch": "Cycles two fuels rapidly to pop ordered pair reactions that chain across burning crowds. This one runs Ion Gel and is built around the Storm Altar.",
		"how": [
			"Test Kitchen set, five pieces: EXOTHERMIC: each two-fuel reaction pop refunds 8 fuel (up to 50/s) and sheds 4% heat (up to 12%/s); CATALYST BENCH: reaction pops deal +90% damage, wait 45% less, and track cooldowns per ordered fuel pair; CHAIN REACTION: each reaction pop jumps onto up to 3 burning mutants within 195 px (rebounds onto a lone target). Five pieces: CASCADE.",
			"Reaction Chamber keystone (pump): For 2.5 s after a tank swap, two-fuel reaction pops hit +160% harder and wait 45% less; +15% flow. Only active after swapping tanks; takes the pump slot.",
			"Storm Altar, the exotic (chassis): PARALLEL CIRCUIT. Two-fuel pairs involving Ion Gel hit +40% harder, and your other mounted fuels bite shields at x1.0 or better.",
			"Ion Gel charges while idle and unleashes up to +300% burst damage. With it, Rad Syrup. Home: The Food Court.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Carousel chassis (Swaps take 0.1 s), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "test_kitchen", "dest": "food_court", "fuels": ["fuel_ion", "fuel_rad"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["pump", "reaction_chamber"], "aff": ["catalytic", "potent", "cooled"],
		"lab": 29.70, "lab5": 36.10, "upgrade": {"exotic": "exo_ion_chassis_3", "gain": 0.80, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Alternate tanks every second on burning groups to trigger Reaction Chamber pops.", "channels": [["reactions", 92], ["gun stacks", 8]],
	},
	{
		"id": "bandolier_thermite", "product": "Bandolier Tempered", "arch": "Juggler",
		"tagline": "Every plate it breaks sharpens the next tank.",
		"pitch": "Primes a deep two-fuel mark with one tank, then swaps in zero time to cash in the finisher. This one runs Thermite Slurry and is built around the Slag Mitt.",
		"how": [
			"Bandolier set, five pieces: QUICK DRAW: swaps take 0 s, and for 2 s after a swap volleys refund 55% fuel and shed 45% of their heat; DEEP MARK: two-fuel reaction marks are +85% stronger and last 50% longer; PRIMED MARK: marks scale up to +75% stronger with burning stacks (full at 50) and splash across 145 px. Five pieces: FINISHER.",
			"Double Distill keystone (igniter): Firing a tank for up to 1.0 s charges a handoff: swapping empowers the new tank up to +85% damage for 2.8 s. Staying on one tank past 5 s trims damage by 20% until you swap.",
			"Slag Mitt, the exotic (shroud): TEMPERED. Breaking a shell (or taking a boss shell under 50%) tempers the gun for 4.5 s: all fuels deal +100% damage.",
			"Thermite Slurry runs hot, eats armor, and permanently softens shelled targets. With it, Rocket Hooch. Home: the Scrap Mountain.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Carousel chassis (Swaps take 0.1 s), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "bandolier", "dest": "scrap_mountain", "fuels": ["fuel_thermite", "fuel_hooch"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "double_distill"], "aff": ["potent", "catalytic", "recycling"],
		"lab": 28.80, "lab5": 31.70, "upgrade": {"exotic": "exo_thermite_shroud_1", "gain": 1.30, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Prime for 1 s on your first tank, then instant-swap to cash in Finisher and Double Distill.", "channels": [["gun stacks", 84], ["reactions", 16]],
	},
	{
		"id": "bandolier_fryer", "product": "Bandolier Tenderise", "arch": "Juggler",
		"tagline": "Two-fuel marks open the tough cuts wide.",
		"pitch": "Primes a deep two-fuel mark with one tank, then swaps in zero time to cash in the finisher. This one runs Fryer Oil and is built around the Crackling Sieve.",
		"how": [
			"Bandolier set, five pieces: QUICK DRAW: swaps take 0 s, and for 2 s after a swap volleys refund 55% fuel and shed 45% of their heat; DEEP MARK: two-fuel reaction marks are +85% stronger and last 50% longer; PRIMED MARK: marks scale up to +75% stronger with burning stacks (full at 50) and splash across 145 px. Five pieces: FINISHER.",
			"Double Distill keystone (igniter): Firing a tank for up to 1.0 s charges a handoff: swapping empowers the new tank up to +85% damage for 2.8 s. Staying on one tank past 5 s trims damage by 20% until you swap.",
			"Crackling Sieve, the exotic (filter): TENDERISE. Two-fuel pairs involving Fryer Oil hit +60% harder, and Fryer pops and marks open shields and armor to at least x1.65 from every fuel.",
			"Fryer Oil rides a kill streak for up to +100% free flow. With it, Rocket Hooch. Home: the Scrap Mountain.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Carousel chassis (Swaps take 0.1 s), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "bandolier", "dest": "scrap_mountain", "fuels": ["fuel_fryer", "fuel_hooch"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "double_distill"], "aff": ["potent", "catalytic", "sticky"],
		"lab": 27.60, "lab5": 28.80, "upgrade": {"exotic": "exo_fryer_filter_2", "gain": 0.40, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Prime for 1 s on your first tank, then instant-swap to cash in Finisher and Double Distill.", "channels": [["gun stacks", 84], ["reactions", 11], ["upfront burst", 5]],
	},
	{
		"id": "moonshine_run_lard", "product": "Moonshine Run Grease Bomb", "arch": "Juggler",
		"tagline": "If it moves, light it. If it stops, stand back.",
		"pitch": "Spins every mounted barrel at once through Gatling Drum for nonstop multi-fuel crossfire. This one runs Rendered Lard and is built around the Schmaltz Crown.",
		"how": [
			"Moonshine Run set, five pieces: STILL SPIN: held fire cuts fuel cost up to 30% over 2.5 s; reaction pops refund 6 fuel (45/s) and shed 3% heat (10%/s); CROSSFIRE: each extra fuel burning on a mutant adds +30% damage; reaction pops hit +45% with per-pair waits; FULL RUN: held Gatling fire ramps +35% damage over 2.5 s, and reaction pops chain to 2 burning mutants within 185 px. Five pieces: ONE MORE ROUND.",
			"Gatling Drum keystone (chassis): Each unit fires from every mounted tank at once, triggering two-fuel reactions every 0.7 s, and every tank refills like an idle one. Extra barrels cost 65% fuel and 40% heat each, and every stack lands at 42%.",
			"Schmaltz Crown, the exotic (igniter): GREASE BOMB. A mutant that dies with Lard on it bursts: 2 Lard stacks plus 6% of the Lard it carried on everything around it, more and wider from a big mutant.",
			"Rendered Lard runs cool and cuts fuel cost the longer a burst pours. With it, Rad Syrup and Thermite Slurry. Home: the Scorched Drive-In.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "moonshine_run", "dest": "drive_in", "fuels": ["fuel_lard", "fuel_rad", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "aff": ["catalytic", "potent", "recycling"],
		"lab": 26.80, "lab5": 35.70, "upgrade": {"exotic": "exo_lard_igniter_3", "gain": 0.10, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Hold sustained bursts so every mounted tank fires together and reactions pop on beat.", "channels": [["gun stacks", 87], ["reactions", 13]],
	},
	{
		"id": "moonshine_run_fryer", "product": "Moonshine Run Crispy", "arch": "Juggler",
		"tagline": "Two seconds a side.",
		"pitch": "Spins every mounted barrel at once through Gatling Drum for nonstop multi-fuel crossfire. This one runs Fryer Oil and is built around the Crackling Bellows.",
		"how": [
			"Moonshine Run set, five pieces: STILL SPIN: held fire cuts fuel cost up to 30% over 2.5 s; reaction pops refund 6 fuel (45/s) and shed 3% heat (10%/s); CROSSFIRE: each extra fuel burning on a mutant adds +30% damage; reaction pops hit +45% with per-pair waits; FULL RUN: held Gatling fire ramps +35% damage over 2.5 s, and reaction pops chain to 2 burning mutants within 185 px. Five pieces: ONE MORE ROUND.",
			"Gatling Drum keystone (chassis): Each unit fires from every mounted tank at once, triggering two-fuel reactions every 0.7 s, and every tank refills like an idle one. Extra barrels cost 65% fuel and 40% heat each, and every stack lands at 42%.",
			"Crackling Bellows, the exotic (pump): CRISPY. 1.5 s in the oil and a mutant is crispy: +400% from everything, it shatters under 25% health, and a crispy mutant that dies puts 2 fuel back in the tank.",
			"Fryer Oil rides a kill streak for up to +100% free flow. With it, Rocket Hooch and Ion Gel. Home: the Scorched Drive-In.",
			"The pieces sit on: Gusher fuel line (Flow x1.35), Fan nozzle (Cone x1.5), Siphon pump (The active tank refills at its full idle rate while firing; +10% range), Smoulder igniter (Burn duration x1.6), Distiller filter (Stack damage x1.5), Heatsink shroud (Cooling x1.6).",
		],
		"set": "moonshine_run", "dest": "drive_in", "fuels": ["fuel_fryer", "fuel_hooch", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "aff": ["catalytic", "potent", "cooled"],
		"lab": 32.40, "lab5": 37.40, "upgrade": {"exotic": "exo_fryer_pump_2", "gain": 1.00, "quip": "The exotic is the build. Accept no substitutes."},
		"fire": "Hold sustained bursts so every mounted tank fires together and reactions pop on beat.", "channels": [["gun stacks", 82], ["reactions", 18]],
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
	"arc_lancer": "tesla_hooch", "bandolier_ion": "bandolier_thermite", "bandolier_juggler": "bandolier_thermite", "bandolier_lard": "bandolier_thermite",
	"bandolier_napalm": "bandolier_thermite", "boiler_furnace": "boiler_room_hooch", "boiler_room_fryer": "boiler_room_hooch", "boiler_room_lard": "boiler_room_thermite",
	"boiler_room_rad": "boiler_room_hooch", "cocktail_hour_fryer": "moonshine_run_lard", "cocktail_hour_hooch": "moonshine_run_lard", "cocktail_hour_thermite": "moonshine_run_lard",
	"cocktail_juggler": "moonshine_run_lard", "deep_fryer_lard": "deep_fryer_fryer", "deep_fryer_rad": "deep_fryer_fryer", "deep_fryer_thermite": "deep_fryer_fryer",
	"foundry_fryer": "boiler_room_hooch", "foundry_furnace": "boiler_room_hooch", "foundry_hooch": "boiler_room_thermite", "foundry_rad": "boiler_room_hooch",
	"freezer_ion": "freezer_fryer", "freezer_napalm": "freezer_fryer", "frost_miser": "glacier_napalm", "fry_cook": "deep_fryer_fryer",
	"glacier_rad": "glacier_napalm", "glacier_thermite": "glacier_ion", "grease_bomber": "grease_hooch", "grease_fryer": "grease_hooch",
	"grease_napalm": "grease_hooch", "hellmouth_furnace": "hellmouth_lard", "hellmouth_hooch": "hellmouth_lard", "hellmouth_ion": "hellmouth_lard",
	"hellmouth_napalm": "hellmouth_lard", "hellmouth_thermite": "hellmouth_lard", "hot_plate_thermite": "hot_plate_napalm", "last_call_fryer": "last_call_hooch",
	"last_call_rad": "last_call_hooch", "meltdown_hooch": "meltdown_thermite", "meltdown_lard": "meltdown_thermite", "meltdown_napalm": "meltdown_thermite",
	"meltdown_sniper": "meltdown_thermite", "moonshine_juggler": "moonshine_run_lard", "moonshine_run_napalm": "moonshine_run_lard", "moonshine_run_rad": "moonshine_run_lard",
	"pit_boss_fryer": "grease_hooch", "pit_boss_ion": "grease_hooch", "pit_boss_napalm": "grease_hooch", "pit_boss_ring": "grease_hooch",
	"potluck_fryer": "potluck_napalm", "potluck_hooch": "potluck_napalm", "slow_cooker": "slow_cooker_lard", "slow_cooker_fryer": "slow_cooker_lard",
	"slow_cooker_ion": "slow_cooker_lard", "slow_cooker_thermite": "slow_cooker_rad", "steeple_hooch": "meltdown_thermite", "steeple_ion": "meltdown_ion",
	"steeple_marksman": "meltdown_thermite", "steeple_rad": "meltdown_thermite", "tesla_fryer": "tesla_hooch", "tesla_rad": "tesla_hooch",
	"tesla_thermite": "tesla_hooch", "test_kitchen_fryer": "test_kitchen_napalm", "test_kitchen_rad": "test_kitchen_napalm", "thrift_miser": "slow_cooker_lard",
	"thrift_shop_hooch": "slow_cooker_lard", "thrift_shop_napalm": "slow_cooker_lard", "thrift_shop_rad": "slow_cooker_lard", "whole_hog_thermite": "whole_hog_napalm",
}


## v0.9.32: the tier an ad's lab number is for, and the number: T5 (the "lab5" run) once you can craft
## T5 (best threat 24), else T4.
static func lab_tier(ad: Dictionary) -> int:
	return 5 if ad.has("lab5") and GameState.max_craft_tier() >= 5 else 4


static func lab_value(ad: Dictionary) -> float:
	return float(ad["lab5"]) if lab_tier(ad) == 5 else float(ad.get("lab", 0.0))


static func get_ad(id: String) -> Dictionary:
	if id.begins_with("cat_kit_"):           # v0.12.1: a crew cat's worn / manually tweaked kit spec
		return GameState.cat_kit_ad(id)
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
