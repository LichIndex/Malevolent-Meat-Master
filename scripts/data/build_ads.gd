class_name BuildAds
extends RefCounted
## v0.7.9: the SHOWROOM. Advertisements for flamethrowers that are really the balance lab's endgame
## builds, each with a plain account of how it works and the parts that make it. The jokes are the
## ads'; the parts, the lab numbers and the upgrades are real.
## v0.9.0: sixty ads, the lab's build pool (four for every set: tools/balance/pool_builds.py), written
## here by tools/showroom/make_ads.py (the copy is in tools/showroom/ad_copy.py). The Showroom stocks
## two of each style at a time (GameState.showroom), new stock after every run.
##
## A build: an archetype, a set (4 pieces turn on all its bonuses; the lab wore it in every slot
## that isn't the keystone's), a lane for every slot, a keystone (slot, id) or none, fuels (the first
## is the signature), three affixes on every part and a home map. (v0.9.7: tank mods are gone; the
## seven builds that wore the Shoggoth Bladder keystone on a tank have no keystone now.)
##
## lab: the threat a robot pig held at the build's home map, starting at 20, wearing every part at T4
## Malevolent with affixes at 90% of their range, under the v0.8.9 balance (mean of 3 seeds,
## tools/balance/results/ad_pool_a089.json; v0.9.3: measured again with map bosses in the game,
## tools/showroom/ad_relab_b093.json, which also re-measured the upgrade's and the mutation's gains; v0.9.4: again
## with fuel reactions and the lifted sets, tools/showroom/ad_relab_b094.json; v0.9.7: again with no tank mods,
## tools/showroom/ad_relab_b097.json; v0.9.9: again with the itemization rework, tools/showroom/ad_pool_a099.json,
## ad_mut_m099.json and ad_relab_b099.json, and 12 builds took re-picked affixes where those measured better,
## tools/showroom/aff_pick_f099.json). upgrade: the best of the build's three strongest exotics
## in the lab's screen (any gun slot but its keystone's), in place of that slot's piece, and what it
## added (seeds 601-602); an exotic that added less than 0.1 isn't advertised.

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
const SET_NEEDS := 4                 # pieces that turn on all three bonuses
const LAB_START := 20                # the lab runs start at this threat
const FINE_PRINT := "*Lab results: a robot pig wearing every part at T4 Malevolent with near-perfect rolls, starting at threat %d at the build's home map, bosses, fuel reactions and all. Your results may vary. Not a toy. Do not refuel near open flame. Do not taste the Lard. Mutants were harmed in the making of this advertisement."

const ADS := [
	{
		"id": "fry_cook", "product": "Fry Cook Deluxe", "arch": "Brawler",
		"tagline": "Whatever it kills comes out crispy.",
		"pitch": "Ten thousand batches deep and still bubbling. Get up close, get them battered, and sell the leftovers by the crate. Ask about our family-size tank!",
		"how": [
			"Deep Fryer set: kills drop more raw meat and +40% stack damage, +80% within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take 3% more (up to +120%).",
			"No keystone: the lab wore Deep Fryer in all seven slots.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Sewer Delta.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "deep_fryer", "dest": "sewer_delta", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": [], "aff": ["recycling", "sticky", "greasy"],
		"lab": 26.79, "upgrade": {"exotic": "exo_lard_shroud_1", "gain": 0.71, "quip": "Extra crispy, at no extra charge."},
		"mut": ["volatile"], "mut_gain": 1.24,
	},
	{
		"id": "pit_boss_ring", "product": "Pit Boss Cage Match", "arch": "Brawler",
		"tagline": "Step into the cage. Bring three fuels.",
		"pitch": "The more of them crowd in, the meaner you get. Three fuels on the rack: one for flesh, one for armor, one for shields. Nobody leaves the cage.",
		"how": [
			"Pit Boss set: +70% stack damage within 260 px, every hit you take bursts 2 stacks around you (and +30% stack damage), and with 4 pieces BURNING MAN: with 10 or more mutants close, +30% flow and 30% less damage taken, and +70% stack damage.",
			"No keystone: the lab wore Pit Boss in all seven slots.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite for armor and Ion Gel for shields. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "pit_boss", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_thermite", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": [], "aff": ["potent", "sticky", "recycling"],
		"lab": 25.74, "upgrade": {"exotic": "exo_thermite_shroud_1", "gain": 1.35, "quip": "Sold out at every pit fight in the wasteland."},
		"mut": ["chill"], "mut_gain": 1.76,
	},
	{
		"id": "grease_napalm", "product": "Swamp Grease Deluxe", "arch": "Brawler",
		"tagline": "Burns forever. Then explodes.",
		"pitch": "Bog-gas gel that clings for days, in a gun that makes every kill go off. Fill it up, wade in, and let the swamp do the talking.",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash 2 stacks nearby, and with 4 pieces they explode for 2 stacks in a wide blast and stacks deal +60% more. One kill lights the next.",
			"No keystone: the lab wore Grease Fire in all seven slots.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Sewer Delta.",
			"Lance nozzle (a narrow needle with longer burns), Gusher line (+35% flow) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "grease", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": [], "aff": ["potent", "greasy", "molten"],
		"lab": 25.45, "upgrade": {"exotic": "exo_napalm_shroud_1", "gain": 1.35, "quip": "Smells exactly like you'd think."},
		"mut": ["toxic"], "mut_gain": 1.47,
	},
	{
		"id": "deep_fryer_rad", "product": "Glow-Fry Combo", "arch": "Brawler",
		"tagline": "Glows in the fryer. Glows in the dark.",
		"pitch": "Rad Syrup gets worse the longer it clings, and in a fryer it clings forever. Two-for-one at the Junk Bazaar, while supplies last.",
		"how": [
			"Deep Fryer set: kills drop more raw meat and +40% stack damage, +80% within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take 3% more (up to +120%).",
			"Blood Line keystone: +15% flow, and with the tank empty it keeps firing, paid for in armor, then HP (a point every 60 units). Watch the bar.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Junk Bazaar.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "deep_fryer", "dest": "junk_bazaar", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["line", "blood_line"], "aff": ["potent", "recycling", "sticky"],
		"lab": 25.28, "upgrade": {"exotic": "exo_rad_igniter_3", "gain": 0.76, "quip": "Our lawyers say 'mild glow' is fine."},
		"mut": ["chill"], "mut_gain": 0.94,
	},
	{
		"id": "pit_boss_ion", "product": "Static Shock Pit", "arch": "Brawler",
		"tagline": "Shields down, gloves off.",
		"pitch": "Ion Gel pops shields like soap bubbles, and the Pit Boss makes you meaner every time they crowd in. Built for the Static Fields; works anywhere with a crowd.",
		"how": [
			"Pit Boss set: +70% stack damage within 260 px, every hit you take bursts 2 stacks around you (and +30% stack damage), and with 4 pieces BURNING MAN: with 10 or more mutants close, +30% flow and 30% less damage taken, and +70% stack damage.",
			"Blood Line keystone: +15% flow, and with the tank empty it keeps firing, paid for in armor, then HP (a point every 60 units). Watch the bar.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Static Fields.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "pit_boss", "dest": "static_fields", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "siphon", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["line", "blood_line"], "aff": ["greasy", "ionized", "sticky"],
		"lab": 24.81, "upgrade": {"exotic": "exo_ion_shroud_1", "gain": 0.63, "quip": "Now with 30% more crackle."},
		"mut": ["volatile"], "mut_gain": 0.60,
	},
	{
		"id": "grease_fryer", "product": "Greasy Spoon Special", "arch": "Brawler",
		"tagline": "Fried, splashed and exploded. In that order.",
		"pitch": "Breakfast all day, for everyone within eighty pixels. Fryer Oil does the frying, the Grease Fire does the rest, and you never stop to refuel.",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash 2 stacks nearby, and with 4 pieces they explode for 2 stacks in a wide blast and stacks deal +60% more. One kill lights the next.",
			"Blood Line keystone: +15% flow, and with the tank empty it keeps firing, paid for in armor, then HP (a point every 60 units). Watch the bar.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Bloat Marsh.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "grease", "dest": "bloat_marsh", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "insulated"},
		"key": ["line", "blood_line"], "aff": ["potent", "greasy", "sticky"],
		"lab": 24.18, "upgrade": {"exotic": "exo_lard_shroud_1", "gain": 1.59, "quip": "Comes with a side of shrapnel."},
		"mut": ["spread"], "mut_gain": 1.76,
	},
	{
		"id": "pit_boss_napalm", "product": "Bog Brawler", "arch": "Brawler",
		"tagline": "Hugs that stick.",
		"pitch": "Swamp Napalm burns forever on meat, so get close and stay close. The Pit Boss loves a crowd, and so does the bog.",
		"how": [
			"Pit Boss set: +70% stack damage within 260 px, every hit you take bursts 2 stacks around you (and +30% stack damage), and with 4 pieces BURNING MAN: with 10 or more mutants close, +30% flow and 30% less damage taken, and +70% stack damage.",
			"Blood Line keystone: +15% flow, and with the tank empty it keeps firing, paid for in armor, then HP (a point every 60 units). Watch the bar.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Food Court.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "pit_boss", "dest": "food_court", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "insulated"},
		"key": ["line", "blood_line"], "aff": ["potent", "recycling", "sticky"],
		"lab": 24.02, "upgrade": {"exotic": "exo_napalm_shroud_1", "gain": 1.11, "quip": "Stickier than ever. Do not touch."},
		"mut": ["fixated"], "mut_gain": 1.18,
	},
	{
		"id": "grease_bomber", "product": "Grease Bomber 3000", "arch": "Brawler",
		"tagline": "Every kill goes off. So does the next one.",
		"pitch": "Tired of mutants that die quietly? The Grease Bomber turns every kill into a party favor for everyone standing nearby. Neighbors hate it! (The neighbors are mutants.)",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash 2 stacks nearby, and with 4 pieces they explode for 2 stacks in a wide blast and stacks deal +60% more. One kill lights the next.",
			"Blood Line keystone: +15% flow, and with the tank empty it keeps firing, paid for in armor, then HP (a point every 60 units). Watch the bar.",
			"Rendered Lard runs cool and sticks to flesh. With it, Rocket Hooch for the big ones. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Coarse Mesh (one unit in five free) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "grease", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_hooch"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "mesh", "shroud": "vent"},
		"key": ["line", "blood_line"], "aff": ["greasy", "potent", "recycling"],
		"lab": 23.85, "upgrade": {"exotic": "exo_hooch_igniter_3", "gain": 0.68, "quip": "Now with an even bigger mess!"},
		"mut": ["chill"], "mut_gain": 0.69,
	},
	{
		"id": "deep_fryer_lard", "product": "Lard Lad Fry Station", "arch": "Brawler",
		"tagline": "If it moves, batter it.",
		"pitch": "The classic. Lard for the meat, Thermite for the tin cans, and a fry basket that never lets the oil go cold.",
		"how": [
			"Deep Fryer set: kills drop more raw meat and +40% stack damage, +80% within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take 3% more (up to +120%).",
			"Blood Line keystone: +15% flow, and with the tank empty it keeps firing, paid for in armor, then HP (a point every 60 units). Watch the bar.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite for armor. Home: the Smokehouse Outskirts.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "deep_fryer", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "insulated"},
		"key": ["line", "blood_line"], "aff": ["potent", "pressurized", "sticky"],
		"lab": 23.76, "upgrade": {"exotic": "exo_thermite_shroud_1", "gain": 1.29, "quip": "Now in super-size."},
		"mut": ["chill"], "mut_gain": 1.50,
	},
	{
		"id": "grease_hooch", "product": "Food Court Fireball", "arch": "Brawler",
		"tagline": "Table for one? Table for everyone.",
		"pitch": "Rocket Hooch hits hard on anything, and the Grease Fire makes every kill splash. Stay cool, stay close, and tip your server.",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash 2 stacks nearby, and with 4 pieces they explode for 2 stacks in a wide blast and stacks deal +60% more. One kill lights the next.",
			"No keystone: the lab wore Grease Fire in all seven slots.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh. Home: the Food Court.",
			"Bloom nozzle (twice the cone, +220% up close), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "grease", "dest": "food_court", "fuels": ["fuel_hooch", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "carousel", "pump": "siphon", "igniter": "stoker", "filter": "distiller", "shroud": "insulated"},
		"key": [], "aff": ["molten", "pressurized", "sticky"],
		"lab": 23.60, "upgrade": {"exotic": "exo_hooch_igniter_3", "gain": 1.59, "quip": "Chef's kiss. Chef's eyebrows not included."},
		"mut": ["toxic"], "mut_gain": 1.17,
	},
	{
		"id": "pit_boss_fryer", "product": "Drive-In Brawler", "arch": "Brawler",
		"tagline": "Dinner and a fight. Mostly the fight.",
		"pitch": "Pull up, roll down the window, and cook everything that comes near the car. Every kill is a fried cut for the road.",
		"how": [
			"Pit Boss set: +70% stack damage within 260 px, every hit you take bursts 2 stacks around you (and +30% stack damage), and with 4 pieces BURNING MAN: with 10 or more mutants close, +30% flow and 30% less damage taken, and +70% stack damage.",
			"Blood Line keystone: +15% flow, and with the tank empty it keeps firing, paid for in armor, then HP (a point every 60 units). Watch the bar.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Dead Drive-In.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "pit_boss", "dest": "drive_in", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "insulated"},
		"key": ["line", "blood_line"], "aff": ["pressurized", "sticky", "potent"],
		"lab": 23.29, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 1.45, "quip": "Popcorn sold separately."},
		"mut": ["fixated"], "mut_gain": 1.67,
	},
	{
		"id": "deep_fryer_thermite", "product": "Armor Fritter", "arch": "Brawler",
		"tagline": "Deep-fries tanks. Yes, the metal ones.",
		"pitch": "Thermite eats through plating like it owes money, and the fryer makes sure what's inside comes out golden. The Tank Graveyard has never smelled better.",
		"how": [
			"Deep Fryer set: kills drop more raw meat and +40% stack damage, +80% within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take 3% more (up to +120%).",
			"Blood Line keystone: +15% flow, and with the tank empty it keeps firing, paid for in armor, then HP (a point every 60 units). Watch the bar.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Tank Graveyard.",
			"Lance nozzle (a narrow needle with longer burns) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "deep_fryer", "dest": "tank_graveyard", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["line", "blood_line"], "aff": ["potent", "molten", "pressurized"],
		"lab": 23.00, "upgrade": {"exotic": "exo_thermite_shroud_1", "gain": 0.59, "quip": "Batter sticks to steel now. Science!"},
		"mut": ["toxic"], "mut_gain": 0.96,
	},
	{
		"id": "meltdown_napalm", "product": "Critical Bog", "arch": "Lancer",
		"tagline": "Everything at once, all the time.",
		"pitch": "Every tank fires at once, and the bog gel never lets go. Past a hundred and twenty stacks, everything takes half again. Ask about our bulk discount.",
		"how": [
			"Meltdown set: Rad Syrup ages faster and +20% vs elites and bosses, +25% more on them, and with 4 pieces CRITICAL MASS: a mutant carrying 80+ stacks of one fuel takes +50% from every burn.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Fungal Bog.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst).",
		],
		"set": "meltdown", "dest": "fungal_bog", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "aff": ["greasy", "recycling", "catalytic"],
		"lab": 28.46, "upgrade": {"exotic": "exo_lard_line_3", "gain": 0.91, "quip": "Somehow even more critical."},
		"mut": ["volatile"], "mut_gain": 1.23,
	},
	{
		"id": "arc_lancer", "product": "Arc Lancer Pro", "arch": "Lancer",
		"tagline": "One spark. Three mutants. Zero shields.",
		"pitch": "Professional-grade lightning in a convenient gel. Point it at the shiny one and watch the sparks find its friends.",
		"how": [
			"Tesla Coilworks set: +30% vs shields, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 3 nearby mutants, and chained stacks deal +20%.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Glow Crater.",
			"Bloom nozzle (twice the cone, +220% up close), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst).",
		],
		"set": "tesla", "dest": "glow_crater", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "aff": ["pressurized", "sticky", "recycling"],
		"lab": 26.60, "upgrade": {"exotic": "exo_ion_shroud_1", "gain": 1.72, "quip": "Even more sparks, for even more friends."},
		"mut": ["marked"], "mut_gain": 2.65,
	},
	{
		"id": "meltdown_sniper", "product": "Meltdown Sniper", "arch": "Lancer",
		"tagline": "Named for range. Built for hugs.",
		"pitch": "Marketing named it before Engineering finished it: it's a close-range gun now. Rad Syrup's whole burn lands the instant it hits, the stacks pile past a hundred and twenty, and then everything takes half again.",
		"how": [
			"Meltdown set: Rad Syrup ages faster and +20% vs elites and bosses, +25% more on them, and with 4 pieces CRITICAL MASS: a mutant carrying 80+ stacks of one fuel takes +50% from every burn.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Ion Gel for shields. Home: the Glow Crater.",
			"Bloom nozzle (twice the cone, +220% up close) and Gusher line (+35% flow).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "meltdown", "dest": "glow_crater", "fuels": ["fuel_rad", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "sticky", "recycling"],
		"lab": 26.41, "upgrade": {"exotic": "exo_rad_line_3", "gain": 1.42, "quip": "Half-life? More like whole-life."},
		"mut": ["marked"], "mut_gain": 1.26,
	},
	{
		"id": "meltdown_lard", "product": "Lard Reactor", "arch": "Lancer",
		"tagline": "Splits the atom. And the meat.",
		"pitch": "Two tanks, one trigger: Lard and Napalm fire together and pile the stacks high. Critical mass is just a matter of time.",
		"how": [
			"Meltdown set: Rad Syrup ages faster and +20% vs elites and bosses, +25% more on them, and with 4 pieces CRITICAL MASS: a mutant carrying 80+ stacks of one fuel takes +50% from every burn.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Rendered Lard runs cool and sticks to flesh. With it, Napalm for long burns. Home: the Bloat Marsh.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Heatsink shroud (sheds heat 60% faster).",
		],
		"set": "meltdown", "dest": "bloat_marsh", "fuels": ["fuel_lard", "fuel_napalm"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "aff": ["potent", "greasy", "molten"],
		"lab": 26.03, "upgrade": {"exotic": "exo_napalm_nozzle_3", "gain": 1.10, "quip": "Now in the fission flavor."},
		"mut": ["toxic"], "mut_gain": 1.04,
	},
	{
		"id": "tesla_fryer", "product": "Electric Fryer", "arch": "Lancer",
		"tagline": "Zapped, then crisped.",
		"pitch": "Lightning chains it, the fryer finishes it, and every burn lands the moment it hits. The Flesh Farms supply the meat.",
		"how": [
			"Tesla Coilworks set: +30% vs shields, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 3 nearby mutants, and chained stacks deal +20%.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Flesh Farms.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Accumulator pump (a strong first burst), Distiller filter (stack damage x1.5) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount).",
		],
		"set": "tesla", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "greasy", "sticky"],
		"lab": 25.69, "upgrade": {"exotic": "exo_lard_pump_2", "gain": 0.19, "quip": "Now cooks in half the time. Do not lick."},
		"mut": ["toxic"], "mut_gain": 0.45,
	},
	{
		"id": "steeple_rad", "product": "Steeple Glowscope", "arch": "Lancer",
		"tagline": "Elites first. Questions never.",
		"pitch": "Rad Syrup on every elite, two stacks at a time, from both tanks at once. They get worse the longer they live. They don't live long.",
		"how": [
			"Steeple Works set: +20% beyond 300 px, +25% more out there, and with 4 pieces DEADEYE: the first unit to hit an elite each second applies 2 stacks, and after a 2 s pause your next unit applies 4.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Sewer Delta.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst).",
		],
		"set": "steeple", "dest": "sewer_delta", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "aff": ["potent", "greasy", "recycling"],
		"lab": 25.66, "upgrade": {"exotic": "exo_rad_igniter_3", "gain": 0.51, "quip": "Sees through walls. Allegedly."},
		"mut": ["fixated"], "mut_gain": 1.37,
	},
	{
		"id": "meltdown_ion", "product": "Reactor Row Rifle", "arch": "Lancer",
		"tagline": "Pops shields from the next postcode.",
		"pitch": "Ion Gel on a long, narrow beam, and every burn lands the instant it hits. Reactor Row has never been so quiet.",
		"how": [
			"Meltdown set: Rad Syrup ages faster and +20% vs elites and bosses, +25% more on them, and with 4 pieces CRITICAL MASS: a mutant carrying 80+ stacks of one fuel takes +50% from every burn.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: Reactor Row.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Accumulator pump (a strong first burst), Distiller filter (stack damage x1.5) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount).",
		],
		"set": "meltdown", "dest": "reactor_row", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "greasy", "sticky"],
		"lab": 24.91, "upgrade": {"exotic": "exo_ion_line_3", "gain": 0.50, "quip": "Ships with a complimentary geiger counter."},
	},
	{
		"id": "steeple_hooch", "product": "Bell Tower Bootlegger", "arch": "Lancer",
		"tagline": "Rings the bell on every elite.",
		"pitch": "Rocket Hooch hits everything hard, Thermite handles the plating, and the Steeple picks out the big ones. Made in a bathtub on Rust Flats.",
		"how": [
			"Steeple Works set: +20% beyond 300 px, +25% more out there, and with 4 pieces DEADEYE: the first unit to hit an elite each second applies 2 stacks, and after a 2 s pause your next unit applies 4.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Thermite for armor. Home: the Rust Flats.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst).",
		],
		"set": "steeple", "dest": "rust_flats", "fuels": ["fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "aff": ["potent", "molten", "sticky"],
		"lab": 24.07, "upgrade": {"exotic": "exo_hooch_line_3", "gain": 0.53, "quip": "Now 200 proof."},
		"mut": ["toxic"], "mut_gain": 0.53,
	},
	{
		"id": "tesla_thermite", "product": "Smelter Spark", "arch": "Lancer",
		"tagline": "Melts the plating. Then the lights.",
		"pitch": "Thermite for the armor, lightning for everything standing next to it. Built in the Smelter Pits by people who got tired of scraping.",
		"how": [
			"Tesla Coilworks set: +30% vs shields, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 3 nearby mutants, and chained stacks deal +20%.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Smelter Pits.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst).",
		],
		"set": "tesla", "dest": "smelter_pits", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "aff": ["recycling", "molten", "sticky"],
		"lab": 23.96, "upgrade": {"exotic": "exo_thermite_shroud_1", "gain": 0.45, "quip": "Shockingly molten."},
		"mut": ["fixated"], "mut_gain": 0.83,
	},
	{
		"id": "tesla_rad", "product": "Glow Coil 9000", "arch": "Lancer",
		"tagline": "One glow to rule the crater.",
		"pitch": "Rad Syrup and Ion Gel in one coil: the shields pop, the syrup lands all at once, and the sparks carry it to the next one.",
		"how": [
			"Tesla Coilworks set: +30% vs shields, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 3 nearby mutants, and chained stacks deal +20%.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Ion Gel for shields. Home: the Glow Crater.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount).",
		],
		"set": "tesla", "dest": "glow_crater", "fuels": ["fuel_rad", "fuel_ion"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "greasy", "sticky"],
		"lab": 23.75, "upgrade": {"exotic": "exo_ion_line_3", "gain": 0.68, "quip": "Glows nine thousand percent more. Probably."},
		"mut": ["toxic"], "mut_gain": 0.58,
	},
	{
		"id": "steeple_marksman", "product": "Steeple Marksman", "arch": "Lancer",
		"tagline": "Picks the big one. Every time.",
		"pitch": "From the bell tower, every elite is a target and every second counts. Keep the gun warm and the big ones fall first.",
		"how": [
			"Steeple Works set: +20% beyond 300 px, +25% more out there, and with 4 pieces DEADEYE: the first unit to hit an elite each second applies 2 stacks, and after a 2 s pause your next unit applies 4.",
			"Fever Grip keystone: +4% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Rust Flats.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Rack (+1 tank mount).",
		],
		"set": "steeple", "dest": "rust_flats", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["shroud", "fever_grip"], "aff": ["molten", "potent", "recycling"],
		"lab": 23.52, "upgrade": {"exotic": "exo_thermite_nozzle_3", "gain": 0.46, "quip": "Now rings the bell twice."},
		"mut": ["fixated"], "mut_gain": 0.85,
	},
	{
		"id": "steeple_ion", "product": "Neon Deadeye", "arch": "Lancer",
		"tagline": "Shoots the lights out.",
		"pitch": "Long reach, shields gone, and every burn lands the moment it hits. Built for the Neon Strip's shiny regulars.",
		"how": [
			"Steeple Works set: +20% beyond 300 px, +25% more out there, and with 4 pieces DEADEYE: the first unit to hit an elite each second applies 2 stacks, and after a 2 s pause your next unit applies 4.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Neon Strip.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Accumulator pump (a strong first burst), Distiller filter (stack damage x1.5) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount).",
		],
		"set": "steeple", "dest": "neon_strip", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "greasy", "sticky"],
		"lab": 23.49, "upgrade": {"exotic": "exo_ion_filter_2", "gain": 1.07, "quip": "Brighter than the sign outside."},
		"mut": ["marked"], "mut_gain": 1.06,
	},
	{
		"id": "hellmouth_furnace", "product": "Hellmouth Home Edition", "arch": "Furnace",
		"tagline": "Hold the trigger. The Hellmouth does the rest.",
		"pitch": "The rare one, now available for the home! Every fuel hits +120% harder and runs cooler, Flashpoint lands each burn the instant it hits, and the Spool-Up Coil rewards a long, steady hold.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +220% stack damage and +30% more. (Its 4-piece does nothing with Flashpoint; the damage is what the lab wore it for.)",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Thermite for armor. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns) and Spool-Up Coil (flow climbs to x1.6 as you hold).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "hellmouth", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["sticky", "recycling", "molten"],
		"lab": 28.02, "upgrade": {"exotic": "exo_thermite_filter_2", "gain": 0.90, "quip": "The Hellmouth is now even hungrier."},
		"mut": ["fixated"], "mut_gain": 0.69,
	},
	{
		"id": "boiler_furnace", "product": "Boiler Room Pressure Cooker", "arch": "Furnace",
		"tagline": "Whistles when it's ready.",
		"pitch": "Build the heat, hit a hundred percent, and the Pressure Cooker turns it into three seconds of free fire. Then do it again.",
		"how": [
			"Boiler Room set: a bigger heat cap and +35% stack damage, then heat is damage (+1.2% for every 1% of heat), and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents (once every 45 s), and +60% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns) and Spool-Up Coil (flow climbs to x1.6 as you hold).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "boiler_room", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "sticky", "recycling"],
		"lab": 26.58, "upgrade": {"exotic": "exo_hooch_nozzle_3", "gain": 0.26, "quip": "Now with a louder whistle."},
		"mut": ["fixated"], "mut_gain": 0.27,
	},
	{
		"id": "hellmouth_napalm", "product": "Hellmouth Food Court Edition", "arch": "Furnace",
		"tagline": "Served hot, all day.",
		"pitch": "Swamp Napalm hits meat hard, the Hellmouth makes it +120% harder, and Flashpoint lands every burn the instant it hits. The Food Court is closed for cleaning.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +220% stack damage and +30% more. (Its 4-piece does nothing with Flashpoint; the damage is what the lab wore it for.)",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Food Court.",
			"Lance nozzle (a narrow needle with longer burns) and Spool-Up Coil (flow climbs to x1.6 as you hold).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "hellmouth", "dest": "food_court", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "aff": ["molten", "sticky", "searing"],
		"lab": 26.52, "upgrade": {"exotic": "exo_napalm_filter_2", "gain": 1.27, "quip": "All-you-can-burn."},
		"mut": ["fixated"], "mut_gain": 0.83,
	},
	{
		"id": "boiler_room_rad", "product": "Reactor Kettle", "arch": "Furnace",
		"tagline": "Whistles in the glow.",
		"pitch": "Rad Syrup and Ion Gel on the boil: shields pop, burns land at once, and the pressure valve does the rest. Built for the Glow Crater.",
		"how": [
			"Boiler Room set: a bigger heat cap and +35% stack damage, then heat is damage (+1.2% for every 1% of heat), and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents (once every 45 s), and +60% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Ion Gel for shields. Home: the Glow Crater.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "boiler_room", "dest": "glow_crater", "fuels": ["fuel_rad", "fuel_ion"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "aff": ["greasy", "recycling", "sticky"],
		"lab": 26.03, "upgrade": {"exotic": "exo_ion_chassis_3", "gain": 0.98, "quip": "The whistle now glows too."},
		"mut": ["marked"], "mut_gain": 0.31,
	},
	{
		"id": "hellmouth_ion", "product": "Storm Throat", "arch": "Furnace",
		"tagline": "Hold the trigger. Hold it.",
		"pitch": "The coil spins up, the shields go down, and the hotter it runs the harder it bites. Built for the Static Fields' worst weather.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +220% stack damage, longer burns and +30% more, and with 4 pieces stacks stop expiring while the mutant stays in the cone.",
			"Fever Grip keystone: +4% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Static Fields.",
			"Lance nozzle (a narrow needle with longer burns), Spool-Up Coil (flow climbs to x1.6 as you hold) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "hellmouth", "dest": "static_fields", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "carousel", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "greasy", "recycling"],
		"lab": 25.21, "upgrade": {"exotic": "exo_ion_pump_2", "gain": 0.28, "quip": "Now with a thunder sound effect."},
		"mut": ["chill"], "mut_gain": 0.54,
	},
	{
		"id": "foundry_hooch", "product": "Still Life", "arch": "Furnace",
		"tagline": "Pours hot, burns hotter.",
		"pitch": "A copper still bolted to a furnace: Rocket Hooch hits everything, every burn lands at once, and the heat never quite catches up.",
		"how": [
			"Foundry Rig set: +25% burn duration, FOCUS (stay on one fuel: +5% a second, up to +100%), and with 4 pieces ANVIL: at full focus every 10th unit applies 3 stacks, and +200% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "foundry", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "aff": ["sticky", "recycling", "cooled"],
		"lab": 25.06, "upgrade": {"exotic": "exo_hooch_chassis_3", "gain": 0.74, "quip": "Distilled one more time, for luck."},
		"mut": ["fixated"], "mut_gain": 0.87,
	},
	{
		"id": "boiler_room_lard", "product": "Pot Boiler", "arch": "Furnace",
		"tagline": "Lard, pressure, regret (theirs).",
		"pitch": "Cheap fuel, a big boiler and no patience. Every burn lands at once, and when the gauge hits the red, it pours.",
		"how": [
			"Boiler Room set: a bigger heat cap and +35% stack damage, then heat is damage (+1.2% for every 1% of heat), and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents (once every 45 s), and +60% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite for armor. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "boiler_room", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_thermite"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "aff": ["recycling", "potent", "sticky"],
		"lab": 24.35, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 1.05, "quip": "Now boils over twice as fast."},
		"mut": ["fixated"], "mut_gain": 1.03,
	},
	{
		"id": "foundry_fryer", "product": "Forge Fryer", "arch": "Furnace",
		"tagline": "Cast iron, extra crispy.",
		"pitch": "The fryer is a forge now. Every burn lands the moment it hits, kills leave slag on the floor, and the meat comes out fried.",
		"how": [
			"Foundry Rig set: +25% burn duration, FOCUS (stay on one fuel: +5% a second, up to +100%), and with 4 pieces ANVIL: at full focus every 10th unit applies 3 stacks, and +200% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.8 times its total. Nothing lingers, but a longer burn lands more.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Junk Bazaar.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "foundry", "dest": "junk_bazaar", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "sticky", "cooled"],
		"lab": 24.18, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 0.58, "quip": "Seasoned like a cast-iron pan."},
		"mut": ["fixated"], "mut_gain": 0.71,
	},
	{
		"id": "foundry_furnace", "product": "Foundry Furnace", "arch": "Furnace",
		"tagline": "Runs hot. Stays hot. Melts everything.",
		"pitch": "Fire the furnace and keep it fed. The hotter it runs, the harder it hits, and Thermite takes the plating off everything in front of it.",
		"how": [
			"Foundry Rig set: +25% burn duration, FOCUS (stay on one fuel: +5% a second, up to +100%), and with 4 pieces ANVIL: at full focus every 10th unit applies 3 stacks, and +200% stack damage.",
			"Fever Grip keystone: +4% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Rust Flats.",
			"Lance nozzle (a narrow needle with longer burns), Gusher line (+35% flow) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Rack (+1 tank mount).",
		],
		"set": "foundry", "dest": "rust_flats", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["recycling", "molten", "sticky"],
		"lab": 24.11, "upgrade": {"exotic": "exo_thermite_line_3", "gain": 1.92, "quip": "Now hotter. Yes, that's possible."},
		"mut": ["toxic"], "mut_gain": 1.24,
	},
	{
		"id": "boiler_room_fryer", "product": "Pressure Fryer", "arch": "Furnace",
		"tagline": "Fifteen PSI of crispy.",
		"pitch": "Seal the lid, crank the heat, and fry under pressure. The hotter it runs, the harder it hits, and the Flesh Farms supply the batter.",
		"how": [
			"Boiler Room set: a bigger heat cap and +35% stack damage, then heat is damage (+1.2% for every 1% of heat), and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents (once every 45 s), and +60% stack damage.",
			"Fever Grip keystone: +4% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Flesh Farms.",
			"Lance nozzle (a narrow needle with longer burns), Spool-Up Coil (flow climbs to x1.6 as you hold) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires) and Distiller filter (stack damage x1.5). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "boiler_room", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "greasy", "cooled"],
		"lab": 23.70, "upgrade": {"exotic": "exo_lard_nozzle_3", "gain": 0.67, "quip": "Now rated to twenty PSI."},
		"mut": ["toxic"], "mut_gain": 1.66,
	},
	{
		"id": "hellmouth_thermite", "product": "Mountain Mouth", "arch": "Furnace",
		"tagline": "Swallows the scrap pile.",
		"pitch": "Thermite into the Hellmouth: armor melts, burns never stop while they stay in the cone, and Scrap Mountain gets a little smaller every run.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +220% stack damage, longer burns and +30% more, and with 4 pieces stacks stop expiring while the mutant stays in the cone.",
			"No keystone: the lab wore Hellmouth in all seven slots.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: Scrap Mountain.",
			"Lance nozzle (a narrow needle with longer burns), Spool-Up Coil (flow climbs to x1.6 as you hold) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "hellmouth", "dest": "scrap_mountain", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "carousel", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": [], "aff": ["potent", "molten", "recycling"],
		"lab": 23.04, "upgrade": {"exotic": "exo_thermite_igniter_3", "gain": 1.27, "quip": "Now with extra teeth."},
		"mut": ["fixated"], "mut_gain": 1.75,
	},
	{
		"id": "foundry_rad", "product": "Isotope Forge", "arch": "Furnace",
		"tagline": "Runs hot. Glows hotter.",
		"pitch": "Rad Syrup in a furnace built to run hot: the warmer the gun, the harder every stack hits, and the syrup just keeps getting worse.",
		"how": [
			"Foundry Rig set: +25% burn duration, FOCUS (stay on one fuel: +5% a second, up to +100%), and with 4 pieces ANVIL: at full focus every 10th unit applies 3 stacks, and +200% stack damage.",
			"Fever Grip keystone: +4% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Dead Drive-In.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "foundry", "dest": "drive_in", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "carousel", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "greasy", "recycling"],
		"lab": 22.79, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 2.16, "quip": "Glows in a pleasant forge orange."},
		"mut": ["chill"], "mut_gain": 0.22,
	},
	{
		"id": "slow_cooker", "product": "Slow Cooker", "arch": "Miser",
		"tagline": "Set it and forget it.",
		"pitch": "Put it on, walk away, come back to dinner. Stacks build up on everything outside the cone, and every fifth drop is on the house.",
		"how": [
			"Slow Cooker set: +25% burn duration, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 10th unit applies 2 stacks, outside the cone they deal +25% more, and all fuels deal +57%.",
			"Double Distill keystone: +130% stack damage, for 1.5 fuel a unit and a little more heat.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Sewer Delta.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "slow_cooker", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "mesh", "shroud": "vent"},
		"key": ["filter", "double_distill"], "aff": ["recycling", "catalytic", "sticky"],
		"lab": 28.59, "upgrade": {"exotic": "exo_lard_chassis_3", "gain": 0.77, "quip": "Now with a timer that goes ding."},
		"mut": ["volatile"], "mut_gain": 1.32,
	},
	{
		"id": "slow_cooker_lard", "product": "Sunday Roast", "arch": "Miser",
		"tagline": "Low and slow. Mostly slow for them.",
		"pitch": "Lard and Napalm, a wide bloom and every fifth drop on the house. Stacks pile up on everything outside the cone. The Sewer Delta's favorite recipe.",
		"how": [
			"Slow Cooker set: +25% burn duration, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 10th unit applies 2 stacks, outside the cone they deal +25% more, and all fuels deal +57%.",
			"No keystone: the lab wore Slow Cooker in all seven slots.",
			"Rendered Lard runs cool and sticks to flesh. With it, Napalm for long burns. Home: the Sewer Delta.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Coarse Mesh (one unit in five free) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "slow_cooker", "dest": "sewer_delta", "fuels": ["fuel_lard", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "mesh", "shroud": "vent"},
		"key": [], "aff": ["recycling", "greasy", "molten"],
		"lab": 27.49, "upgrade": {"exotic": "exo_napalm_filter_2", "gain": 0.36, "quip": "Grandma's secret: more Napalm."},
		"mut": ["volatile"], "mut_gain": 2.37,
	},
	{
		"id": "thrift_shop_napalm", "product": "Bargain Bog", "arch": "Miser",
		"tagline": "Burns forever. Costs nothing.",
		"pitch": "Swamp Napalm that lasts forever, every fifth unit free, and a distill that doubles the bite. The best deal in the Bloat Marsh, maybe anywhere.",
		"how": [
			"Thrift Shop set: tanks refill faster while you aren't firing, the last quarter of a tank hits 40% harder, and with 4 pieces LEFTOVERS: an empty tank refills 30% at once (every 30 s), and +100% stack damage.",
			"Double Distill keystone: +130% stack damage, for 1.5 fuel a unit and a little more heat.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Bloat Marsh.",
			"Lance nozzle (a narrow needle with longer burns), Gusher line (+35% flow) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "thrift_shop", "dest": "bloat_marsh", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "mesh", "shroud": "vent"},
		"key": ["filter", "double_distill"], "aff": ["sticky", "catalytic", "recycling"],
		"lab": 26.77, "upgrade": {"exotic": "exo_napalm_shroud_1", "gain": 0.96, "quip": "Clearance price, premium burn."},
		"mut": ["volatile"], "mut_gain": 2.61,
	},
	{
		"id": "frost_miser", "product": "Frost Miser", "arch": "Miser",
		"tagline": "Pennies per mutant. Ice in its veins.",
		"pitch": "Why burn money when you can burn mutants? Cool, cheap and patient, with a filter that doubles the bite of every drop.",
		"how": [
			"Glacier Works set: the gun cools 50% faster, burning mutants slow down, and with 4 pieces COLD START: every pause charges your next burst (+20% a second, up to +100%), and +40% stack damage.",
			"Double Distill keystone: +130% stack damage, for 1.5 fuel a unit and a little more heat.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Sewer Delta.",
			"Bloom nozzle (twice the cone, +220% up close), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "glacier", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "mesh", "shroud": "vent"},
		"key": ["filter", "double_distill"], "aff": ["recycling", "potent", "greasy"],
		"lab": 26.71, "upgrade": {"exotic": "exo_napalm_nozzle_3", "gain": 0.19, "quip": "Still frosty, now with a bigger bite."},
		"mut": ["volatile"], "mut_gain": 1.32,
	},
	{
		"id": "thrift_shop_hooch", "product": "Bathtub Special", "arch": "Miser",
		"tagline": "Free refills. Some restrictions apply.",
		"pitch": "Rocket Hooch from the bathtub and Thermite for the plating, with one unit in five on the house and an empty tank that tops itself back up. Hit hard, never run dry.",
		"how": [
			"Thrift Shop set: tanks refill faster while you aren't firing, the last quarter of a tank hits 40% harder, and with 4 pieces LEFTOVERS: an empty tank refills 30% at once (every 30 s), and +100% stack damage.",
			"No keystone: the lab wore Thrift Shop in all seven slots.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Thermite for armor. Home: the Smelter Pits.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "thrift_shop", "dest": "smelter_pits", "fuels": ["fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": [], "aff": ["potent", "molten", "sticky"],
		"lab": 24.97, "upgrade": {"exotic": "exo_hooch_igniter_3", "gain": 0.66, "quip": "Now with a bigger bathtub."},
		"mut": ["toxic"], "mut_gain": 0.76,
	},
	{
		"id": "glacier_thermite", "product": "Cold Forge", "arch": "Miser",
		"tagline": "Freezes the tank. Melts the armor.",
		"pitch": "Thermite strips the plating, the glacier slows everything down, and the warmer the grip the harder it hits. Built for the Tank Graveyard.",
		"how": [
			"Glacier Works set: the gun cools 50% faster, burning mutants slow down, and with 4 pieces COLD START: every pause charges your next burst (+20% a second, up to +100%), and +40% stack damage.",
			"Fever Grip keystone: +4% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Tank Graveyard.",
			"Bloom nozzle (twice the cone, +220% up close), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Rack (+1 tank mount).",
		],
		"set": "glacier", "dest": "tank_graveyard", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "molten", "sticky"],
		"lab": 23.93, "upgrade": {"exotic": "exo_thermite_line_3", "gain": 0.92, "quip": "Now forged at absolute zero."},
		"mut": ["toxic"], "mut_gain": 0.69,
	},
	{
		"id": "slow_cooker_ion", "product": "Neon Simmer", "arch": "Miser",
		"tagline": "Simmers shields.",
		"pitch": "Ion Gel on a slow simmer: a wide cone and long burns. The Neon Strip's shields go soft by the second.",
		"how": [
			"Slow Cooker set: +25% burn duration, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 10th unit applies 2 stacks, outside the cone they deal +25% more, and all fuels deal +57%.",
			"No keystone: the lab wore Slow Cooker in all seven slots.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Neon Strip.",
			"Fan nozzle (a wide cone, +35% stack damage), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Coarse Mesh (one unit in five free) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "slow_cooker", "dest": "neon_strip", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "mesh", "shroud": "vent"},
		"key": [], "aff": ["potent", "recycling", "greasy"],
		"lab": 23.12, "upgrade": {"exotic": "exo_ion_filter_2", "gain": 0.90, "quip": "Now simmers in neon pink."},
		"mut": ["toxic"], "mut_gain": 1.48,
	},
	{
		"id": "thrift_shop_rad", "product": "Secondhand Isotope", "arch": "Miser",
		"tagline": "Pre-owned. Still glowing.",
		"pitch": "Somebody's old reactor fuel in a somebody's old gun. Wide cone, long burns, and every fifth drop free. The Junk Bazaar threw in the gloves.",
		"how": [
			"Thrift Shop set: tanks refill faster while you aren't firing, the last quarter of a tank hits 40% harder, and with 4 pieces LEFTOVERS: an empty tank refills 30% at once (every 30 s), and +100% stack damage.",
			"No keystone: the lab wore Thrift Shop in all seven slots.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Junk Bazaar.",
			"Fan nozzle (a wide cone, +35% stack damage), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Coarse Mesh (one unit in five free) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount).",
		],
		"set": "thrift_shop", "dest": "junk_bazaar", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": [], "aff": ["potent", "pressurized", "greasy"],
		"lab": 22.80, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 1.49, "quip": "Previous owner's glow included."},
	},
	{
		"id": "glacier_rad", "product": "Glacier Glow", "arch": "Miser",
		"tagline": "Slow, cold and radioactive.",
		"pitch": "Rad Syrup clings longer when nothing can run. The glacier slows them, the syrup gets worse, and the warm grip makes every stack meaner.",
		"how": [
			"Glacier Works set: the gun cools 50% faster, burning mutants slow down, and with 4 pieces COLD START: every pause charges your next burst (+20% a second, up to +100%), and +40% stack damage.",
			"Fever Grip keystone: +4% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Fungal Bog.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires) and Coarse Mesh (one unit in five free). Tanks: a Rack (+1 tank mount).",
		],
		"set": "glacier", "dest": "fungal_bog", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "greasy", "sticky"],
		"lab": 22.74, "upgrade": {"exotic": "exo_lard_nozzle_3", "gain": 0.17, "quip": "Glows a refreshing blue."},
		"mut": ["fixated"], "mut_gain": 0.91,
	},
	{
		"id": "thrift_miser", "product": "Thrift Shop Special", "arch": "Miser",
		"tagline": "One tank. One trigger. No refunds.",
		"pitch": "Everything in this gun was somebody else's, and now it's yours. One big tank of Lard that refills itself, and a filter that makes every drop count twice.",
		"how": [
			"Thrift Shop set: tanks refill faster while you aren't firing, the last quarter of a tank hits 40% harder, and with 4 pieces LEFTOVERS: an empty tank refills 30% at once (every 30 s), and +100% stack damage.",
			"Double Distill keystone: +130% stack damage, for 1.5 fuel a unit and a little more heat.",
			"Rendered Lard runs cool and sticks to flesh. One fuel, nothing else. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires) and Heatsink shroud (sheds heat 60% faster). Tanks: a Saddle Tank (one mount, triple the capacity and regen).",
		],
		"set": "thrift_shop", "dest": "outskirts", "fuels": ["fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["filter", "double_distill"], "aff": ["greasy", "molten", "pressurized"],
		"lab": 22.70, "upgrade": {"exotic": "exo_lard_shroud_1", "gain": 0.86, "quip": "Lightly used. Heavily lethal."},
		"mut": ["fixated"], "mut_gain": 0.87,
	},
	{
		"id": "glacier_ion", "product": "Ice Capacitor", "arch": "Miser",
		"tagline": "Cold. Collected. Crackling.",
		"pitch": "Ion Gel on ice: a wide cone, a cool head, a tank that refills while it fires and a distill that doubles the bite. Reactor Row's shields don't stand a chance.",
		"how": [
			"Glacier Works set: the gun cools 50% faster, burning mutants slow down, and with 4 pieces COLD START: every pause charges your next burst (+20% a second, up to +100%), and +40% stack damage.",
			"Double Distill keystone: +130% stack damage, for 1.5 fuel a unit and a little more heat.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: Reactor Row.",
			"Fan nozzle (a wide cone, +35% stack damage), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount).",
		],
		"set": "glacier", "dest": "reactor_row", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["filter", "double_distill"], "aff": ["potent", "ionized", "greasy"],
		"lab": 22.67, "upgrade": {"exotic": "exo_lard_igniter_3", "gain": 1.11, "quip": "Colder. Cracklier."},
		"mut": ["toxic"], "mut_gain": 1.88,
	},
	{
		"id": "slow_cooker_fryer", "product": "Crock-Pot Fryer", "arch": "Miser",
		"tagline": "Set it, forget it, sell it.",
		"pitch": "Long, slow burns from a wide cone and a tank that refills while it fires. Comes back as fried cuts.",
		"how": [
			"Slow Cooker set: +25% burn duration, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 10th unit applies 2 stacks, outside the cone they deal +25% more, and all fuels deal +57%.",
			"No keystone: the lab wore Slow Cooker in all seven slots.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Dead Drive-In.",
			"Fan nozzle (a wide cone, +35% stack damage), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires), Coarse Mesh (one unit in five free) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount).",
		],
		"set": "slow_cooker", "dest": "drive_in", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": [], "aff": ["potent", "pressurized", "sticky"],
		"lab": 22.58, "upgrade": {"exotic": "exo_fryer_shroud_1", "gain": 0.32, "quip": "Keeps warm for up to eight hours."},
		"mut": ["toxic"], "mut_gain": 0.69,
	},
	{
		"id": "bandolier_juggler", "product": "The Bandolier", "arch": "Juggler",
		"tagline": "Four fuels. Fastest draw in the wasteland.",
		"pitch": "Four tanks across your chest and a hand that never stops. Swap twice in a second and the second swap is instant and pays you back. There's a fuel for everything out there.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), +15% stack damage for 3 s after a swap, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant.",
			"No keystone: the lab wore Bandolier in all seven slots.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh, Ion Gel for shields and Napalm for long burns. Home: the Smokehouse Outskirts.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "bandolier", "dest": "outskirts", "fuels": ["fuel_thermite", "fuel_lard", "fuel_ion", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": [], "aff": ["pressurized", "catalytic", "sticky"],
		"lab": 29.31, "upgrade": {"exotic": "exo_lard_line_3", "gain": 0.54, "quip": "Draws even faster. Holster sold separately."},
		"mut": ["volatile"], "mut_gain": 1.14,
	},
	{
		"id": "cocktail_juggler", "product": "Cocktail Hour", "arch": "Juggler",
		"tagline": "Shaken, stirred, and set on fire.",
		"pitch": "Every swap leaves a pool of the last fuel burning on the floor, and every tank fires at once. Ion for shields, Lard for flesh, Thermite for plating.",
		"how": [
			"Cocktail Hour set: swaps take half the time, each different fuel you swap to adds +5% (up to +15%), and with 4 pieces MOLOTOV MIX: each swap leaves a pool of the last fuel, and stacks deal +5% for every fuel burning on the mutant.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh and Thermite for armor. Home: the Glow Crater.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst).",
		],
		"set": "cocktail_hour", "dest": "glow_crater", "fuels": ["fuel_ion", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "aff": ["pressurized", "sticky", "ionized"],
		"lab": 27.85, "upgrade": {"exotic": "exo_lard_shroud_1", "gain": 4.35, "quip": "Now comes with a little umbrella."},
		"mut": ["chill"], "mut_gain": 4.52,
	},
	{
		"id": "moonshine_juggler", "product": "Moonshine Run Express", "arch": "Juggler",
		"tagline": "Three stills. One trigger. No speed limit.",
		"pitch": "Swap fast and every drop drags the last fuel along with it. Hooch hits hard, Lard handles flesh and Thermite handles plating.",
		"how": [
			"Moonshine Run set: tanks +25% capacity, swapping fires +25% flow for 2 s, and with 4 pieces STILL HOT: every fourth unit also applies a stack of the fuel fired before it, and +30% stack damage.",
			"No keystone: the lab wore Moonshine Run in all seven slots.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh and Thermite for armor. Home: the Smokehouse Outskirts.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "moonshine_run", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": [], "aff": ["recycling", "sticky", "potent"],
		"lab": 27.17, "upgrade": {"exotic": "exo_hooch_shroud_1", "gain": 0.43, "quip": "Now with a fourth still in the trunk."},
		"mut": ["volatile"], "mut_gain": 0.88,
	},
	{
		"id": "moonshine_run_fryer", "product": "Fryer Run", "arch": "Juggler",
		"tagline": "Every swap a fresh batch.",
		"pitch": "Fryer Oil, Lard and Napalm on a carousel: every drop drags the last fuel along. Comes back as fried cuts.",
		"how": [
			"Moonshine Run set: tanks +25% capacity, swapping fires +25% flow for 2 s, and with 4 pieces STILL HOT: every fourth unit also applies a stack of the fuel fired before it, and +30% stack damage.",
			"No keystone: the lab wore Moonshine Run in all seven slots.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh and Napalm for long burns. Home: the Flesh Farms.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "moonshine_run", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_lard", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": [], "aff": ["potent", "greasy", "sticky"],
		"lab": 26.93, "upgrade": {"exotic": "exo_fryer_shroud_1", "gain": 1.25, "quip": "Now with a drive-through window."},
		"mut": ["toxic"], "mut_gain": 1.29,
	},
	{
		"id": "cocktail_hour_hooch", "product": "Last Call", "arch": "Juggler",
		"tagline": "Every swap's a round.",
		"pitch": "Rocket Hooch, Lard and Thermite: swap fast, leave pools of fire, and the Hooch hits hard on everything. The Drive-In's last show of the night.",
		"how": [
			"Cocktail Hour set: swaps take half the time, each different fuel you swap to adds +5% (up to +15%), and with 4 pieces MOLOTOV MIX: each swap leaves a pool of the last fuel, and stacks deal +5% for every fuel burning on the mutant.",
			"No keystone: the lab wore Cocktail Hour in all seven slots.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh and Thermite for armor. Home: the Dead Drive-In.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "cocktail_hour", "dest": "drive_in", "fuels": ["fuel_hooch", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": [], "aff": ["potent", "pressurized", "sticky"],
		"lab": 25.95, "upgrade": {"exotic": "exo_lard_shroud_1", "gain": 1.58, "quip": "One more for the road."},
		"mut": ["spread"], "mut_gain": 1.65,
	},
	{
		"id": "moonshine_run_lard", "product": "Three-Still Special", "arch": "Juggler",
		"tagline": "Three fuels, one trigger.",
		"pitch": "Lard, Thermite and Ion Gel on a carousel: every drop drags the last fuel along, and a fast swap fires a burst. The Food Court's busiest stall.",
		"how": [
			"Moonshine Run set: tanks +25% capacity, swapping fires +25% flow for 2 s, and with 4 pieces STILL HOT: every fourth unit also applies a stack of the fuel fired before it, and +30% stack damage.",
			"No keystone: the lab wore Moonshine Run in all seven slots.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite for armor and Ion Gel for shields. Home: the Food Court.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "moonshine_run", "dest": "food_court", "fuels": ["fuel_lard", "fuel_thermite", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": [], "aff": ["sticky", "searing", "potent"],
		"lab": 25.92, "upgrade": {"exotic": "exo_lard_shroud_1", "gain": 1.67, "quip": "Comes with a commemorative mug."},
		"mut": ["chill"], "mut_gain": 1.96,
	},
	{
		"id": "bandolier_napalm", "product": "Bog Bandolier", "arch": "Juggler",
		"tagline": "Quick draws from a sticky holster.",
		"pitch": "Napalm, Lard and Thermite in a quick-draw harness, and Blood Line keeps it firing when they all run dry. The Fungal Bog never saw it coming.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), +15% stack damage for 3 s after a swap, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant.",
			"Blood Line keystone: +15% flow, and with the tank empty it keeps firing, paid for in armor, then HP (a point every 60 units). Watch the bar.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh and Thermite for armor. Home: the Fungal Bog.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "bandolier", "dest": "fungal_bog", "fuels": ["fuel_napalm", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": ["line", "blood_line"], "aff": ["pressurized", "greasy", "sticky"],
		"lab": 25.70, "upgrade": {"exotic": "exo_napalm_nozzle_3", "gain": 0.51, "quip": "Holster now 40% stickier."},
		"mut": ["volatile"], "mut_gain": 1.08,
	},
	{
		"id": "bandolier_lard", "product": "Lardolier", "arch": "Juggler",
		"tagline": "The fastest draw in the marsh.",
		"pitch": "Lard, Napalm and Thermite across your chest, a swap within a second for free, and a bloom that cooks everything close. It's mostly Lard, and it's very good.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), +15% stack damage for 3 s after a swap, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant.",
			"No keystone: the lab wore Bandolier in all seven slots.",
			"Rendered Lard runs cool and sticks to flesh. With it, Napalm for long burns and Thermite for armor. Home: the Bloat Marsh.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "bandolier", "dest": "bloat_marsh", "fuels": ["fuel_lard", "fuel_napalm", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": [], "aff": ["pressurized", "greasy", "sticky"],
		"lab": 25.60, "upgrade": {"exotic": "exo_napalm_line_3", "gain": 2.42, "quip": "Now 10% more Lard. Somehow."},
		"mut": ["volatile"], "mut_gain": 2.34,
	},
	{
		"id": "cocktail_hour_fryer", "product": "Fry-Up Cocktail", "arch": "Juggler",
		"tagline": "Pools of oil, pools of fire.",
		"pitch": "Fryer Oil, Lard and Thermite in the shaker: every swap leaves a burning pool. Comes back as fried cuts.",
		"how": [
			"Cocktail Hour set: swaps take half the time, each different fuel you swap to adds +5% (up to +15%), and with 4 pieces MOLOTOV MIX: each swap leaves a pool of the last fuel, and stacks deal +5% for every fuel burning on the mutant.",
			"No keystone: the lab wore Cocktail Hour in all seven slots.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh and Thermite for armor. Home: the Junk Bazaar.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "cocktail_hour", "dest": "junk_bazaar", "fuels": ["fuel_fryer", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": [], "aff": ["greasy", "recycling", "sticky"],
		"lab": 25.51, "upgrade": {"exotic": "exo_fryer_shroud_1", "gain": 0.47, "quip": "Garnished with a fried olive."},
		"mut": ["chill"], "mut_gain": 0.92,
	},
	{
		"id": "bandolier_ion", "product": "Static Bandolier", "arch": "Juggler",
		"tagline": "Quick draw, quicker shields-down.",
		"pitch": "Ion Gel first, Lard and Thermite behind it, and a swap within a second is free. Built for the Static Fields' quick draws.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), +15% stack damage for 3 s after a swap, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant.",
			"No keystone: the lab wore Bandolier in all seven slots.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh and Thermite for armor. Home: the Static Fields.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "bandolier", "dest": "static_fields", "fuels": ["fuel_ion", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": [], "aff": ["recycling", "sticky", "greasy"],
		"lab": 25.16, "upgrade": {"exotic": "exo_ion_shroud_1", "gain": 0.65, "quip": "Quick-draw certified. Twice."},
		"mut": ["toxic"], "mut_gain": 0.72,
	},
	{
		"id": "moonshine_run_napalm", "product": "Bog Run", "arch": "Juggler",
		"tagline": "Runs on swamp and spite.",
		"pitch": "Napalm, Lard and Thermite on the run, a burst on every swap, and Blood Line keeps it firing when the tanks are dry. Pay in armor, then in blood.",
		"how": [
			"Moonshine Run set: tanks +25% capacity, swapping fires +25% flow for 2 s, and with 4 pieces STILL HOT: every fourth unit also applies a stack of the fuel fired before it, and +30% stack damage.",
			"Blood Line keystone: +15% flow, and with the tank empty it keeps firing, paid for in armor, then HP (a point every 60 units). Watch the bar.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh and Thermite for armor. Home: the Smokehouse Outskirts.",
			"Fan nozzle (a wide cone, +35% stack damage) and Flash igniter (+50% stack damage, shorter burns).",
			"Accumulator pump (a strong first burst), Catalyst filter (+35% vs shields and armor) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "moonshine_run", "dest": "outskirts", "fuels": ["fuel_napalm", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["line", "blood_line"], "aff": ["potent", "pressurized", "sticky"],
		"lab": 24.77, "upgrade": {"exotic": "exo_napalm_nozzle_3", "gain": 1.23, "quip": "Now runs on spite alone."},
		"mut": ["toxic"], "mut_gain": 2.19,
	},
	{
		"id": "cocktail_hour_thermite", "product": "Rust Belt Cocktail", "arch": "Juggler",
		"tagline": "Shaken, then melted.",
		"pitch": "Thermite first for Rust Flats' plating, Lard and Ion behind it, and every swap leaves a burning pool. Mix well, serve hot.",
		"how": [
			"Cocktail Hour set: swaps take half the time, each different fuel you swap to adds +5% (up to +15%), and with 4 pieces MOLOTOV MIX: each swap leaves a pool of the last fuel, and stacks deal +5% for every fuel burning on the mutant.",
			"No keystone: the lab wore Cocktail Hour in all seven slots.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh and Ion Gel for shields. Home: the Rust Flats.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "cocktail_hour", "dest": "rust_flats", "fuels": ["fuel_thermite", "fuel_lard", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": [], "aff": ["potent", "molten", "sticky"],
		"lab": 24.21, "upgrade": {"exotic": "exo_thermite_shroud_1", "gain": 0.43, "quip": "Served on the rocks. The rocks are on fire."},
		"mut": ["chill"], "mut_gain": 0.48,
	},
]


static func all() -> Array:
	return ADS


static func get_ad(id: String) -> Dictionary:
	if id.begins_with("custom_"):            # v0.8.8: a build you composed yourself
		return GameState.custom_ad(id)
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
