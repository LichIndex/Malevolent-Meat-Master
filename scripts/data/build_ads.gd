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
## that isn't the keystone's), a lane for every slot, a keystone (slot, id) or none, a tank-mod
## lane, fuels (the first is the signature), three affixes on every part and a home map.
##
## lab: the threat a robot pig held at the build's home map, starting at 20, wearing every part at T4
## Malevolent with affixes at 90% of their range, under the v0.8.9 balance (mean of 3 seeds,
## tools/balance/results/ad_pool_a089.json). upgrade: the best of the build's three strongest exotics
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
const FINE_PRINT := "*Lab results: a robot pig wearing every part at T4 Malevolent with near-perfect rolls, starting at threat %d at the build's home map. Your results may vary. Not a toy. Do not refuel near open flame. Do not taste the Lard. Mutants were harmed in the making of this advertisement."

const ADS := [
	{
		"id": "fry_cook", "product": "Fry Cook Deluxe", "arch": "Brawler",
		"tagline": "Whatever it kills comes out crispy.",
		"pitch": "Ten thousand batches deep and still bubbling. Get up close, get them battered, and sell the leftovers by the crate. Ask about our family-size tank!",
		"how": [
			"Deep Fryer set: kills drop more raw meat, +40% stack damage within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take more (up to +60%).",
			"No keystone: the lab wore Deep Fryer in all seven slots.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Sewer Delta.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "deep_fryer", "dest": "sewer_delta", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": [], "mod": "drip", "aff": ["boggy", "sticky", "greasy"],
		"lab": 26.08, "upgrade": {"exotic": "exo_fryer_nozzle_2", "gain": 1.01, "quip": "Extra crispy, at no extra charge."},
		"mut": ["spread"], "mut_gain": 1.63,
	},
	{
		"id": "pit_boss_ring", "product": "Pit Boss Cage Match", "arch": "Brawler",
		"tagline": "Step into the cage. Bring three fuels.",
		"pitch": "The more of them crowd in, the meaner you get. Three fuels on the rack: one for flesh, one for armor, one for shields. Nobody leaves the cage.",
		"how": [
			"Pit Boss set: more stack damage close in, every hit you take vents heat as a burst around you, and with 4 pieces BURNING MAN: with 10 or more mutants close, +30% flow and 30% less damage taken.",
			"No keystone: the lab wore Pit Boss in all seven slots.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite for armor and Ion Gel for shields. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "pit_boss", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_thermite", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": [], "mod": "primer", "aff": ["potent", "sticky", "recycling"],
		"lab": 25.74, "upgrade": {"exotic": "exo_lard_shroud_3", "gain": 0.97, "quip": "Sold out at every pit fight in the wasteland."},
		"mut": ["chill"], "mut_gain": 1.11,
	},
	{
		"id": "grease_napalm", "product": "Swamp Grease Deluxe", "arch": "Brawler",
		"tagline": "Burns forever. Then explodes.",
		"pitch": "Bog-gas gel that clings for days, in a gun that makes every kill go off. Fill it up, wade in, and let the swamp do the talking.",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash a stack nearby, and with 4 pieces they explode for 2 stacks in a wide blast. One kill lights the next.",
			"No keystone: the lab wore Grease Fire in all seven slots.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Sewer Delta.",
			"Lance nozzle (a narrow needle with longer burns), Gusher line (+35% flow) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "grease", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": [], "mod": "drip", "aff": ["potent", "greasy", "molten"],
		"lab": 25.73, "upgrade": {"exotic": "exo_napalm_shroud_3", "gain": 1.72, "quip": "Smells exactly like you'd think."},
		"mut": ["toxic"], "mut_gain": 1.86,
	},
	{
		"id": "grease_bomber", "product": "Grease Bomber 3000", "arch": "Brawler",
		"tagline": "Every kill goes off. So does the next one.",
		"pitch": "Tired of mutants that die quietly? The Grease Bomber turns every kill into a party favor for everyone standing nearby. Neighbors hate it! (The neighbors are mutants.)",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash a stack nearby, and with 4 pieces they explode for 2 stacks in a wide blast. One kill lights the next.",
			"Blood Line keystone: with the tank empty it keeps firing at full flow, paid for in armor, then HP. Watch the bar.",
			"Rendered Lard runs cool and sticks to flesh. With it, Rocket Hooch for the big ones. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Coarse Mesh (one unit in five free) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount) and Jerrycans (+40% capacity).",
		],
		"set": "grease", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_hooch"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "mesh", "shroud": "vent"},
		"key": ["line", "blood_line"], "mod": "jerrycan", "aff": ["greasy", "potent", "recycling"],
		"lab": 24.79, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 0.59, "quip": "Now with an even bigger mess!"},
		"mut": ["chill"], "mut_gain": 0.54,
	},
	{
		"id": "pit_boss_ion", "product": "Static Shock Pit", "arch": "Brawler",
		"tagline": "Shields down, gloves off.",
		"pitch": "Ion Gel pops shields like soap bubbles, and the Pit Boss makes you meaner every time they crowd in. Built for the Static Fields; works anywhere with a crowd.",
		"how": [
			"Pit Boss set: more stack damage close in, every hit you take vents heat as a burst around you, and with 4 pieces BURNING MAN: with 10 or more mutants close, +30% flow and 30% less damage taken.",
			"Blood Line keystone: with the tank empty it keeps firing at full flow, paid for in armor, then HP. Watch the bar.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Static Fields.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount) and Jerrycans (+40% capacity).",
		],
		"set": "pit_boss", "dest": "static_fields", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "siphon", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["line", "blood_line"], "mod": "jerrycan", "aff": ["greasy", "ionized", "sticky"],
		"lab": 24.43, "upgrade": {"exotic": "exo_lard_nozzle_1", "gain": 0.45, "quip": "Now with 30% more crackle."},
		"mut": ["chill"], "mut_gain": 0.73,
	},
	{
		"id": "grease_fryer", "product": "Greasy Spoon Special", "arch": "Brawler",
		"tagline": "Fried, splashed and exploded. In that order.",
		"pitch": "Breakfast all day, for everyone within eighty pixels. Fryer Oil does the frying, the Grease Fire does the rest, and you never stop to refuel.",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash a stack nearby, and with 4 pieces they explode for 2 stacks in a wide blast. One kill lights the next.",
			"Blood Line keystone: with the tank empty it keeps firing at full flow, paid for in armor, then HP. Watch the bar.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Bloat Marsh.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "grease", "dest": "bloat_marsh", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "insulated"},
		"key": ["line", "blood_line"], "mod": "drip", "aff": ["potent", "greasy", "sticky"],
		"lab": 24.12, "upgrade": {"exotic": "exo_lard_nozzle_3", "gain": 0.80, "quip": "Comes with a side of shrapnel."},
		"mut": ["toxic"], "mut_gain": 1.21,
	},
	{
		"id": "grease_hooch", "product": "Food Court Fireball", "arch": "Brawler",
		"tagline": "Table for one? Table for everyone.",
		"pitch": "Rocket Hooch hits hard on anything, and the Grease Fire makes every kill splash. Stay cool, stay close, and tip your server.",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash a stack nearby, and with 4 pieces they explode for 2 stacks in a wide blast. One kill lights the next.",
			"No keystone: the lab wore Grease Fire in all seven slots.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh. Home: the Food Court.",
			"Bloom nozzle (twice the cone, +220% up close), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "grease", "dest": "food_court", "fuels": ["fuel_hooch", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "carousel", "pump": "siphon", "igniter": "stoker", "filter": "distiller", "shroud": "insulated"},
		"key": [], "mod": "drip", "aff": ["molten", "pressurized", "sticky"],
		"lab": 24.05, "upgrade": {"exotic": "exo_lard_shroud_3", "gain": 2.06, "quip": "Chef's kiss. Chef's eyebrows not included."},
		"mut": ["spread"], "mut_gain": 1.53,
	},
	{
		"id": "pit_boss_napalm", "product": "Bog Brawler", "arch": "Brawler",
		"tagline": "Hugs that stick.",
		"pitch": "Swamp Napalm burns forever on meat, so get close and stay close. The Pit Boss loves a crowd, and so does the bog.",
		"how": [
			"Pit Boss set: more stack damage close in, every hit you take vents heat as a burst around you, and with 4 pieces BURNING MAN: with 10 or more mutants close, +30% flow and 30% less damage taken.",
			"Blood Line keystone: with the tank empty it keeps firing at full flow, paid for in armor, then HP. Watch the bar.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Food Court.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "pit_boss", "dest": "food_court", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "insulated"},
		"key": ["line", "blood_line"], "mod": "drip", "aff": ["potent", "boggy", "sticky"],
		"lab": 23.70, "upgrade": {"exotic": "exo_napalm_shroud_3", "gain": 1.59, "quip": "Stickier than ever. Do not touch."},
		"mut": ["chill"], "mut_gain": 1.05,
	},
	{
		"id": "deep_fryer_lard", "product": "Lard Lad Fry Station", "arch": "Brawler",
		"tagline": "If it moves, batter it.",
		"pitch": "The classic. Lard for the meat, Thermite for the tin cans, and a fry basket that never lets the oil go cold.",
		"how": [
			"Deep Fryer set: kills drop more raw meat, +40% stack damage within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take more (up to +60%).",
			"Blood Line keystone: with the tank empty it keeps firing at full flow, paid for in armor, then HP. Watch the bar.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite for armor. Home: the Smokehouse Outskirts.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount) and Jerrycans (+40% capacity).",
		],
		"set": "deep_fryer", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "insulated"},
		"key": ["line", "blood_line"], "mod": "jerrycan", "aff": ["potent", "pressurized", "sticky"],
		"lab": 23.23, "upgrade": {"exotic": "exo_lard_nozzle_2", "gain": 1.04, "quip": "Now in super-size."},
		"mut": ["chill"], "mut_gain": 0.69,
	},
	{
		"id": "deep_fryer_thermite", "product": "Armor Fritter", "arch": "Brawler",
		"tagline": "Deep-fries tanks. Yes, the metal ones.",
		"pitch": "Thermite eats through plating like it owes money, and the fryer makes sure what's inside comes out golden. The Tank Graveyard has never smelled better.",
		"how": [
			"Deep Fryer set: kills drop more raw meat, +40% stack damage within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take more (up to +60%).",
			"Blood Line keystone: with the tank empty it keeps firing at full flow, paid for in armor, then HP. Watch the bar.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Tank Graveyard.",
			"Lance nozzle (a narrow needle with longer burns) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount) and Jerrycans (+40% capacity).",
		],
		"set": "deep_fryer", "dest": "tank_graveyard", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["line", "blood_line"], "mod": "jerrycan", "aff": ["potent", "molten", "pressurized"],
		"lab": 23.10, "upgrade": {"exotic": "exo_lard_shroud_1", "gain": 0.50, "quip": "Batter sticks to steel now. Science!"},
		"mut": ["toxic"], "mut_gain": 1.17,
	},
	{
		"id": "pit_boss_fryer", "product": "Drive-In Brawler", "arch": "Brawler",
		"tagline": "Dinner and a fight. Mostly the fight.",
		"pitch": "Pull up, roll down the window, and cook everything that comes near the car. Every kill is a fried cut for the road.",
		"how": [
			"Pit Boss set: more stack damage close in, every hit you take vents heat as a burst around you, and with 4 pieces BURNING MAN: with 10 or more mutants close, +30% flow and 30% less damage taken.",
			"Blood Line keystone: with the tank empty it keeps firing at full flow, paid for in armor, then HP. Watch the bar.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Dead Drive-In.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "pit_boss", "dest": "drive_in", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "insulated"},
		"key": ["line", "blood_line"], "mod": "drip", "aff": ["potent", "recycling", "sticky"],
		"lab": 22.80, "upgrade": {"exotic": "exo_lard_shroud_3", "gain": 1.70, "quip": "Popcorn sold separately."},
		"mut": ["toxic"], "mut_gain": 0.69,
	},
	{
		"id": "deep_fryer_rad", "product": "Glow-Fry Combo", "arch": "Brawler",
		"tagline": "Glows in the fryer. Glows in the dark.",
		"pitch": "Rad Syrup gets worse the longer it clings, and in a fryer it clings forever. Two-for-one at the Junk Bazaar, while supplies last.",
		"how": [
			"Deep Fryer set: kills drop more raw meat, +40% stack damage within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take more (up to +60%).",
			"Blood Line keystone: with the tank empty it keeps firing at full flow, paid for in armor, then HP. Watch the bar.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Junk Bazaar.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount) and Jerrycans (+40% capacity).",
		],
		"set": "deep_fryer", "dest": "junk_bazaar", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["line", "blood_line"], "mod": "jerrycan", "aff": ["potent", "boggy", "recycling"],
		"lab": 22.20, "upgrade": {"exotic": "exo_rad_igniter_3", "gain": 1.57, "quip": "Our lawyers say 'mild glow' is fine."},
		"mut": ["chill"], "mut_gain": 1.12,
	},
	{
		"id": "meltdown_napalm", "product": "Critical Bog", "arch": "Lancer",
		"tagline": "Everything at once, all the time.",
		"pitch": "Every tank fires at once, and the bog gel never lets go. Past a hundred and twenty stacks, everything takes half again. Ask about our bulk discount.",
		"how": [
			"Meltdown set: longer burns (and Rad Syrup ages faster), elites take +10% from every fuel, and with 4 pieces CRITICAL MASS: a mutant carrying 120+ stacks of one fuel takes +50% from every burn.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Fungal Bog.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: Drip Bottles (small tanks that refill fast).",
		],
		"set": "meltdown", "dest": "fungal_bog", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "mod": "drip", "aff": ["molten", "greasy", "pressurized"],
		"lab": 29.19, "upgrade": {"exotic": "exo_napalm_shroud_3", "gain": 1.47, "quip": "Somehow even more critical."},
		"mut": ["toxic"], "mut_gain": 2.08,
	},
	{
		"id": "meltdown_lard", "product": "Lard Reactor", "arch": "Lancer",
		"tagline": "Splits the atom. And the meat.",
		"pitch": "Two tanks, one trigger: Lard and Napalm fire together and pile the stacks high. Critical mass is just a matter of time.",
		"how": [
			"Meltdown set: longer burns (and Rad Syrup ages faster), elites take +10% from every fuel, and with 4 pieces CRITICAL MASS: a mutant carrying 120+ stacks of one fuel takes +50% from every burn.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Rendered Lard runs cool and sticks to flesh. With it, Napalm for long burns. Home: the Bloat Marsh.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Heatsink shroud (sheds heat 60% faster). Tanks: Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "meltdown", "dest": "bloat_marsh", "fuels": ["fuel_lard", "fuel_napalm"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "mod": "primer", "aff": ["potent", "greasy", "molten"],
		"lab": 26.26, "upgrade": {"exotic": "exo_lard_shroud_3", "gain": 2.53, "quip": "Now in the fission flavor."},
		"mut": ["toxic"], "mut_gain": 3.31,
	},
	{
		"id": "steeple_rad", "product": "Steeple Glowscope", "arch": "Lancer",
		"tagline": "Elites first. Questions never.",
		"pitch": "Rad Syrup on every elite, two stacks at a time, from both tanks at once. They get worse the longer they live. They don't live long.",
		"how": [
			"Steeple Works set: longer burns, more damage beyond 300 px, and with 4 pieces DEADEYE: the first unit to hit an elite each second applies 2 stacks.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Sewer Delta.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "steeple", "dest": "sewer_delta", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "mod": "primer", "aff": ["potent", "greasy", "boggy"],
		"lab": 26.26, "upgrade": {"exotic": "exo_rad_igniter_3", "gain": 0.69, "quip": "Sees through walls. Allegedly."},
		"mut": ["chill"], "mut_gain": 0.72,
	},
	{
		"id": "arc_lancer", "product": "Arc Lancer Pro", "arch": "Lancer",
		"tagline": "One spark. Three mutants. Zero shields.",
		"pitch": "Professional-grade lightning in a convenient gel. Point it at the shiny one and watch the sparks find its friends.",
		"how": [
			"Tesla Coilworks set: longer burns, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 2 nearby mutants.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Glow Crater.",
			"Bloom nozzle (twice the cone, +220% up close), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "tesla", "dest": "glow_crater", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "mod": "primer", "aff": ["pressurized", "sticky", "recycling"],
		"lab": 25.93, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 1.53, "quip": "Even more sparks, for even more friends."},
		"mut": ["spread"], "mut_gain": 1.24,
	},
	{
		"id": "tesla_thermite", "product": "Smelter Spark", "arch": "Lancer",
		"tagline": "Melts the plating. Then the lights.",
		"pitch": "Thermite for the armor, lightning for everything standing next to it. Built in the Smelter Pits by people who got tired of scraping.",
		"how": [
			"Tesla Coilworks set: longer burns, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 2 nearby mutants.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Smelter Pits.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "tesla", "dest": "smelter_pits", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "mod": "primer", "aff": ["boggy", "molten", "sticky"],
		"lab": 25.53, "upgrade": {"exotic": "exo_thermite_shroud_3", "gain": 0.74, "quip": "Shockingly molten."},
		"mut": ["chill"], "mut_gain": 0.69,
	},
	{
		"id": "tesla_fryer", "product": "Electric Fryer", "arch": "Lancer",
		"tagline": "Zapped, then crisped.",
		"pitch": "Lightning chains it, the fryer finishes it, and every burn lands the moment it hits. The Flesh Farms supply the meat.",
		"how": [
			"Tesla Coilworks set: longer burns, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 2 nearby mutants.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Flesh Farms.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Accumulator pump (a strong first burst), Distiller filter (stack damage x1.5) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "tesla", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "mod": "primer", "aff": ["potent", "greasy", "sticky"],
		"lab": 25.29, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 0.48, "quip": "Now cooks in half the time. Do not lick."},
		"mut": ["toxic"], "mut_gain": 0.80,
	},
	{
		"id": "steeple_hooch", "product": "Bell Tower Bootlegger", "arch": "Lancer",
		"tagline": "Rings the bell on every elite.",
		"pitch": "Rocket Hooch hits everything hard, Thermite handles the plating, and the Steeple picks out the big ones. Made in a bathtub on Rust Flats.",
		"how": [
			"Steeple Works set: longer burns, more damage beyond 300 px, and with 4 pieces DEADEYE: the first unit to hit an elite each second applies 2 stacks.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Thermite for armor. Home: the Rust Flats.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: Jerrycans (+40% capacity).",
		],
		"set": "steeple", "dest": "rust_flats", "fuels": ["fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "mod": "jerrycan", "aff": ["potent", "molten", "sticky"],
		"lab": 25.18, "upgrade": {"exotic": "exo_thermite_shroud_3", "gain": 0.42, "quip": "Now 200 proof."},
		"mut": ["toxic"], "mut_gain": 0.52,
	},
	{
		"id": "tesla_rad", "product": "Glow Coil 9000", "arch": "Lancer",
		"tagline": "One glow to rule the crater.",
		"pitch": "Rad Syrup and Ion Gel in one coil: the shields pop, the syrup lands all at once, and the sparks carry it to the next one.",
		"how": [
			"Tesla Coilworks set: longer burns, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 2 nearby mutants.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Ion Gel for shields. Home: the Glow Crater.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "tesla", "dest": "glow_crater", "fuels": ["fuel_rad", "fuel_ion"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "mod": "primer", "aff": ["potent", "greasy", "sticky"],
		"lab": 24.10, "upgrade": {"exotic": "exo_ion_line_3", "gain": 0.46, "quip": "Glows nine thousand percent more. Probably."},
		"mut": ["toxic"], "mut_gain": 0.58,
	},
	{
		"id": "steeple_ion", "product": "Neon Deadeye", "arch": "Lancer",
		"tagline": "Shoots the lights out.",
		"pitch": "Long reach, shields gone, and every burn lands the moment it hits. Built for the Neon Strip's shiny regulars.",
		"how": [
			"Steeple Works set: longer burns, more damage beyond 300 px, and with 4 pieces DEADEYE: the first unit to hit an elite each second applies 2 stacks.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Neon Strip.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Accumulator pump (a strong first burst), Distiller filter (stack damage x1.5) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "steeple", "dest": "neon_strip", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "mod": "primer", "aff": ["potent", "greasy", "sticky"],
		"lab": 23.91, "upgrade": {"exotic": "exo_lard_chassis_2", "gain": 0.57, "quip": "Brighter than the sign outside."},
	},
	{
		"id": "meltdown_ion", "product": "Reactor Row Rifle", "arch": "Lancer",
		"tagline": "Pops shields from the next postcode.",
		"pitch": "Ion Gel on a long, narrow beam, and every burn lands the instant it hits. Reactor Row has never been so quiet.",
		"how": [
			"Meltdown set: longer burns (and Rad Syrup ages faster), elites take +10% from every fuel, and with 4 pieces CRITICAL MASS: a mutant carrying 120+ stacks of one fuel takes +50% from every burn.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: Reactor Row.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Accumulator pump (a strong first burst), Distiller filter (stack damage x1.5) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "meltdown", "dest": "reactor_row", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "mod": "primer", "aff": ["potent", "greasy", "sticky"],
		"lab": 23.76, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 0.85, "quip": "Ships with a complimentary geiger counter."},
	},
	{
		"id": "steeple_marksman", "product": "Steeple Marksman", "arch": "Lancer",
		"tagline": "Picks the big one. Every time.",
		"pitch": "From the bell tower, every elite is a target and every second counts. Keep the gun warm and the big ones fall first.",
		"how": [
			"Steeple Works set: longer burns, more damage beyond 300 px, and with 4 pieces DEADEYE: the first unit to hit an elite each second applies 2 stacks.",
			"Fever Grip keystone: +1% stack damage for every 4% heat. Keep it warm, but overheating skips your armor.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Rust Flats.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Rack (+1 tank mount) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "steeple", "dest": "rust_flats", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["shroud", "fever_grip"], "mod": "primer", "aff": ["molten", "potent", "recycling"],
		"lab": 23.44, "upgrade": {"exotic": "exo_thermite_igniter_3", "gain": 0.54, "quip": "Now rings the bell twice."},
		"mut": ["toxic"], "mut_gain": 0.84,
	},
	{
		"id": "meltdown_sniper", "product": "Meltdown Sniper", "arch": "Lancer",
		"tagline": "Named for range. Built for hugs.",
		"pitch": "Marketing named it before Engineering finished it: it's a close-range gun now. Rad Syrup's whole burn lands the instant it hits, the stacks pile past a hundred and twenty, and then everything takes half again.",
		"how": [
			"Meltdown set: longer burns (and Rad Syrup ages faster), elites take +10% from every fuel, and with 4 pieces CRITICAL MASS: a mutant carrying 120+ stacks of one fuel takes +50% from every burn.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Ion Gel for shields. Home: the Glow Crater.",
			"Bloom nozzle (twice the cone, +220% up close) and Gusher line (+35% flow).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "meltdown", "dest": "glow_crater", "fuels": ["fuel_rad", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "mod": "primer", "aff": ["potent", "sticky", "recycling"],
		"lab": 23.35, "upgrade": {"exotic": "exo_ion_chassis_3", "gain": 1.26, "quip": "Half-life? More like whole-life."},
	},
	{
		"id": "hellmouth_napalm", "product": "Hellmouth Food Court Edition", "arch": "Furnace",
		"tagline": "Served hot, all day.",
		"pitch": "Swamp Napalm hits meat hard, the Hellmouth makes it +90% harder, and Flashpoint lands every burn the instant it hits. The Food Court is closed for cleaning.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +90% stack damage and 30% less heat. (Its 4-piece does nothing with Flashpoint; the +90% is what the lab wore it for.)",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Food Court.",
			"Lance nozzle (a narrow needle with longer burns) and Spool-Up Coil (flow climbs to x1.6 as you hold).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "hellmouth", "dest": "food_court", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "mod": "drip", "aff": ["potent", "sticky", "boggy"],
		"lab": 25.56, "upgrade": {"exotic": "exo_napalm_filter_2", "gain": 1.38, "quip": "All-you-can-burn."},
	},
	{
		"id": "hellmouth_furnace", "product": "Hellmouth Home Edition", "arch": "Furnace",
		"tagline": "Hold the trigger. The Hellmouth does the rest.",
		"pitch": "The rare one, now available for the home! Every fuel hits +90% harder and runs cooler, Flashpoint lands each burn the instant it hits, and the Spool-Up Coil rewards a long, steady hold.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +90% stack damage and 30% less heat. (Its 4-piece does nothing with Flashpoint; the +90% is what the lab wore it for.)",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Thermite for armor. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns) and Spool-Up Coil (flow climbs to x1.6 as you hold).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "hellmouth", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "mod": "primer", "aff": ["potent", "sticky", "recycling"],
		"lab": 25.54, "upgrade": {"exotic": "exo_thermite_chassis_3", "gain": 1.08, "quip": "The Hellmouth is now even hungrier."},
	},
	{
		"id": "hellmouth_ion", "product": "Storm Throat", "arch": "Furnace",
		"tagline": "Hold the trigger. Hold it.",
		"pitch": "The coil spins up, the shields go down, and the hotter it runs the harder it bites. Built for the Static Fields' worst weather.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +90% stack damage, longer burns and 30% less heat, and with 4 pieces stacks stop expiring while the mutant stays in the cone.",
			"Fever Grip keystone: +1% stack damage for every 4% heat. Keep it warm, but overheating skips your armor.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Static Fields.",
			"Lance nozzle (a narrow needle with longer burns), Spool-Up Coil (flow climbs to x1.6 as you hold) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "hellmouth", "dest": "static_fields", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "carousel", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "mod": "drip", "aff": ["potent", "greasy", "boggy"],
		"lab": 25.15, "upgrade": {"exotic": "exo_ion_nozzle_3", "gain": 1.26, "quip": "Now with a thunder sound effect."},
		"mut": ["toxic"], "mut_gain": 1.27,
	},
	{
		"id": "boiler_furnace", "product": "Boiler Room Pressure Cooker", "arch": "Furnace",
		"tagline": "Whistles when it's ready.",
		"pitch": "Build the heat, hit a hundred percent, and the Pressure Cooker turns it into three seconds of free fire. Then do it again.",
		"how": [
			"Boiler Room set: a bigger heat cap, more damage above half heat, and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s with no overheat damage and +50% flow, then the heat drops to zero (once every 45 s).",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns) and Spool-Up Coil (flow climbs to x1.6 as you hold).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount) and Jerrycans (+40% capacity).",
		],
		"set": "boiler_room", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "mod": "jerrycan", "aff": ["potent", "sticky", "recycling"],
		"lab": 24.38, "upgrade": {"exotic": "exo_hooch_shroud_1", "gain": 0.74, "quip": "Now with a louder whistle."},
	},
	{
		"id": "boiler_room_fryer", "product": "Pressure Fryer", "arch": "Furnace",
		"tagline": "Fifteen PSI of crispy.",
		"pitch": "Seal the lid, crank the heat, and fry under pressure. The hotter it runs, the harder it hits, and the Flesh Farms supply the batter.",
		"how": [
			"Boiler Room set: a bigger heat cap, more damage above half heat, and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s with no overheat damage and +50% flow, then the heat drops to zero (once every 45 s).",
			"Fever Grip keystone: +1% stack damage for every 4% heat. Keep it warm, but overheating skips your armor.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Flesh Farms.",
			"Lance nozzle (a narrow needle with longer burns), Spool-Up Coil (flow climbs to x1.6 as you hold) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires) and Distiller filter (stack damage x1.5). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "boiler_room", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "mod": "drip", "aff": ["potent", "greasy", "cooled"],
		"lab": 24.33, "upgrade": {"exotic": "exo_fryer_line_3", "gain": 0.90, "quip": "Now rated to twenty PSI."},
		"mut": ["toxic"], "mut_gain": 1.24,
	},
	{
		"id": "foundry_hooch", "product": "Still Life", "arch": "Furnace",
		"tagline": "Pours hot, burns hotter.",
		"pitch": "A copper still bolted to a furnace: Rocket Hooch hits everything, every burn lands at once, and the heat never quite catches up.",
		"how": [
			"Foundry Rig set: longer burns, +10% stack damage, and with 4 pieces SLAG POOLS: kills leave a brief burning pool.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount) and Jerrycans (+40% capacity).",
		],
		"set": "foundry", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "mod": "jerrycan", "aff": ["sticky", "boggy", "cooled"],
		"lab": 24.10, "upgrade": {"exotic": "exo_hooch_pump_1", "gain": 1.43, "quip": "Distilled one more time, for luck."},
	},
	{
		"id": "foundry_fryer", "product": "Forge Fryer", "arch": "Furnace",
		"tagline": "Cast iron, extra crispy.",
		"pitch": "The fryer is a forge now. Every burn lands the moment it hits, kills leave slag on the floor, and the meat comes out fried.",
		"how": [
			"Foundry Rig set: longer burns, +10% stack damage, and with 4 pieces SLAG POOLS: kills leave a brief burning pool.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Junk Bazaar.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "foundry", "dest": "junk_bazaar", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "mod": "drip", "aff": ["potent", "sticky", "cooled"],
		"lab": 23.98, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 1.49, "quip": "Seasoned like a cast-iron pan."},
	},
	{
		"id": "hellmouth_thermite", "product": "Mountain Mouth", "arch": "Furnace",
		"tagline": "Swallows the scrap pile.",
		"pitch": "Thermite into the Hellmouth: armor melts, burns never stop while they stay in the cone, and Scrap Mountain gets a little smaller every run.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +90% stack damage, longer burns and 30% less heat, and with 4 pieces stacks stop expiring while the mutant stays in the cone.",
			"No keystone: the lab wore Hellmouth in all seven slots.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: Scrap Mountain.",
			"Lance nozzle (a narrow needle with longer burns), Spool-Up Coil (flow climbs to x1.6 as you hold) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Jerrycans (+40% capacity).",
		],
		"set": "hellmouth", "dest": "scrap_mountain", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "carousel", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": [], "mod": "jerrycan", "aff": ["potent", "molten", "boggy"],
		"lab": 23.92, "upgrade": {"exotic": "exo_lard_shroud_3", "gain": 2.63, "quip": "Now with extra teeth."},
		"mut": ["spread"], "mut_gain": 1.28,
	},
	{
		"id": "foundry_rad", "product": "Isotope Forge", "arch": "Furnace",
		"tagline": "Runs hot. Glows hotter.",
		"pitch": "Rad Syrup in a furnace built to run hot: the warmer the gun, the harder every stack hits, and the syrup just keeps getting worse.",
		"how": [
			"Foundry Rig set: longer burns, +10% stack damage, and with 4 pieces SLAG POOLS: kills leave a brief burning pool.",
			"Fever Grip keystone: +1% stack damage for every 4% heat. Keep it warm, but overheating skips your armor.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Dead Drive-In.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Jerrycans (+40% capacity).",
		],
		"set": "foundry", "dest": "drive_in", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "carousel", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "mod": "jerrycan", "aff": ["potent", "greasy", "boggy"],
		"lab": 23.41, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 1.22, "quip": "Glows in a pleasant forge orange."},
		"mut": ["toxic"], "mut_gain": 0.66,
	},
	{
		"id": "foundry_furnace", "product": "Foundry Furnace", "arch": "Furnace",
		"tagline": "Runs hot. Stays hot. Melts everything.",
		"pitch": "Fire the furnace and keep it fed. The hotter it runs, the harder it hits, and Thermite takes the plating off everything in front of it.",
		"how": [
			"Foundry Rig set: longer burns, +10% stack damage, and with 4 pieces SLAG POOLS: kills leave a brief burning pool.",
			"Fever Grip keystone: +1% stack damage for every 4% heat. Keep it warm, but overheating skips your armor.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Rust Flats.",
			"Lance nozzle (a narrow needle with longer burns), Gusher line (+35% flow) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Rack (+1 tank mount) and Jerrycans (+40% capacity).",
		],
		"set": "foundry", "dest": "rust_flats", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "mod": "jerrycan", "aff": ["molten", "potent", "pressurized"],
		"lab": 23.30, "upgrade": {"exotic": "exo_thermite_chassis_2", "gain": 1.17, "quip": "Now hotter. Yes, that's possible."},
		"mut": ["toxic"], "mut_gain": 0.78,
	},
	{
		"id": "boiler_room_lard", "product": "Pot Boiler", "arch": "Furnace",
		"tagline": "Lard, pressure, regret (theirs).",
		"pitch": "Cheap fuel, a big boiler and no patience. Every burn lands at once, and when the gauge hits the red, it pours.",
		"how": [
			"Boiler Room set: a bigger heat cap, more damage above half heat, and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s with no overheat damage and +50% flow, then the heat drops to zero (once every 45 s).",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite for armor. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Siphon pump (refills the tank while it fires), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Jerrycans (+40% capacity).",
		],
		"set": "boiler_room", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_thermite"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "mod": "jerrycan", "aff": ["recycling", "boggy", "sticky"],
		"lab": 22.72, "upgrade": {"exotic": "exo_lard_pump_1", "gain": 1.36, "quip": "Now boils over twice as fast."},
	},
	{
		"id": "boiler_room_rad", "product": "Reactor Kettle", "arch": "Furnace",
		"tagline": "Whistles in the glow.",
		"pitch": "Rad Syrup and Ion Gel on the boil: shields pop, burns land at once, and the pressure valve does the rest. Built for the Glow Crater.",
		"how": [
			"Boiler Room set: a bigger heat cap, more damage above half heat, and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s with no overheat damage and +50% flow, then the heat drops to zero (once every 45 s).",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. Nothing lingers, so longer burns do nothing here.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Ion Gel for shields. Home: the Glow Crater.",
			"Lance nozzle (a narrow needle with longer burns) and Capillary line (fewer, meaner, cooler drops).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount) and Jerrycans (+40% capacity).",
		],
		"set": "boiler_room", "dest": "glow_crater", "fuels": ["fuel_rad", "fuel_ion"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "mod": "jerrycan", "aff": ["potent", "ionized", "cooled"],
		"lab": 22.55, "upgrade": {"exotic": "exo_ion_chassis_3", "gain": 0.62, "quip": "The whistle now glows too."},
	},
	{
		"id": "thrift_shop_napalm", "product": "Bargain Bog", "arch": "Miser",
		"tagline": "Burns forever. Costs nothing.",
		"pitch": "Swamp Napalm that lasts forever, every fifth unit free, and a distill that doubles the bite. The best deal in the Bloat Marsh, maybe anywhere.",
		"how": [
			"Thrift Shop set: faster regen, one unit in five free, and with 4 pieces LEFTOVERS: an empty tank refills 40% at once (every 20 s), and +100% stack damage.",
			"Double Distill keystone: +130% stack damage, for 1.5 fuel a unit and a little more heat.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Bloat Marsh.",
			"Lance nozzle (a narrow needle with longer burns), Gusher line (+35% flow) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "thrift_shop", "dest": "bloat_marsh", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "mesh", "shroud": "vent"},
		"key": ["filter", "double_distill"], "mod": "drip", "aff": ["boggy", "greasy", "molten"],
		"lab": 27.74, "upgrade": {"exotic": "exo_napalm_shroud_3", "gain": 1.42, "quip": "Clearance price, premium burn."},
		"mut": ["toxic"], "mut_gain": 2.49,
	},
	{
		"id": "slow_cooker_lard", "product": "Sunday Roast", "arch": "Miser",
		"tagline": "Low and slow. Mostly slow for them.",
		"pitch": "Lard and Napalm, a wide bloom and every fifth drop on the house. Stacks pile up on everything outside the cone. The Sewer Delta's favorite recipe.",
		"how": [
			"Slow Cooker set: +25% burn duration, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 5th unit is free, every 10th applies 2 stacks, and all fuels deal +57%.",
			"No keystone: the lab wore Slow Cooker in all seven slots.",
			"Rendered Lard runs cool and sticks to flesh. With it, Napalm for long burns. Home: the Sewer Delta.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Coarse Mesh (one unit in five free) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "slow_cooker", "dest": "sewer_delta", "fuels": ["fuel_lard", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "mesh", "shroud": "vent"},
		"key": [], "mod": "drip", "aff": ["boggy", "greasy", "molten"],
		"lab": 26.29, "upgrade": {"exotic": "exo_napalm_filter_1", "gain": 1.21, "quip": "Grandma's secret: more Napalm."},
		"mut": ["spread"], "mut_gain": 2.20,
	},
	{
		"id": "slow_cooker", "product": "Slow Cooker", "arch": "Miser",
		"tagline": "Set it and forget it.",
		"pitch": "Put it on, walk away, come back to dinner. Stacks build up on everything outside the cone, and every fifth drop is on the house.",
		"how": [
			"Slow Cooker set: +25% burn duration, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 5th unit is free, every 10th applies 2 stacks, and all fuels deal +57%.",
			"Double Distill keystone: +130% stack damage, for 1.5 fuel a unit and a little more heat.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Sewer Delta.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "slow_cooker", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "mesh", "shroud": "vent"},
		"key": ["filter", "double_distill"], "mod": "drip", "aff": ["potent", "boggy", "recycling"],
		"lab": 26.18, "upgrade": {"exotic": "exo_napalm_shroud_3", "gain": 1.45, "quip": "Now with a timer that goes ding."},
		"mut": ["spread"], "mut_gain": 1.88,
	},
	{
		"id": "frost_miser", "product": "Frost Miser", "arch": "Miser",
		"tagline": "Pennies per mutant. Ice in its veins.",
		"pitch": "Why burn money when you can burn mutants? Cool, cheap and patient, with a filter that doubles the bite of every drop.",
		"how": [
			"Glacier Works set: longer burns, burning mutants slow down, and with 4 pieces GLACIER: every fuel runs 40% cooler.",
			"Double Distill keystone: +130% stack damage, for 1.5 fuel a unit and a little more heat.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Sewer Delta.",
			"Bloom nozzle (twice the cone, +220% up close), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "glacier", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "mesh", "shroud": "vent"},
		"key": ["filter", "double_distill"], "mod": "primer", "aff": ["boggy", "potent", "greasy"],
		"lab": 25.60, "upgrade": {"exotic": "exo_lard_chassis_3", "gain": 1.10, "quip": "Still frosty, now with a bigger bite."},
		"mut": ["toxic"], "mut_gain": 1.60,
	},
	{
		"id": "thrift_shop_hooch", "product": "Bathtub Special", "arch": "Miser",
		"tagline": "Free refills. Some restrictions apply.",
		"pitch": "Rocket Hooch from the bathtub, Thermite for the plating, and a Shoggoth Bladder that refills on every kill. Hit hard, kill often, never run dry.",
		"how": [
			"Thrift Shop set: faster regen, one unit in five free, and with 4 pieces LEFTOVERS: an empty tank refills 40% at once (every 20 s), and +100% stack damage.",
			"Shoggoth Bladder keystone on the first tank: every kill its fuel makes refills 2 units.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Thermite for armor. Home: the Smelter Pits.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "thrift_shop", "dest": "smelter_pits", "fuels": ["fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["tankmod", "shoggoth_bladder"], "mod": "drip", "aff": ["potent", "molten", "sticky"],
		"lab": 25.53, "upgrade": {"exotic": "exo_hooch_igniter_3", "gain": 1.19, "quip": "Now with a bigger bathtub."},
		"mut": ["chill"], "mut_gain": 0.71,
	},
	{
		"id": "glacier_thermite", "product": "Cold Forge", "arch": "Miser",
		"tagline": "Freezes the tank. Melts the armor.",
		"pitch": "Thermite strips the plating, the glacier slows everything down, and the warmer the grip the harder it hits. Built for the Tank Graveyard.",
		"how": [
			"Glacier Works set: longer burns, burning mutants slow down, and with 4 pieces GLACIER: every fuel runs 40% cooler.",
			"Fever Grip keystone: +1% stack damage for every 4% heat. Keep it warm, but overheating skips your armor.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Tank Graveyard.",
			"Bloom nozzle (twice the cone, +220% up close), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Rack (+1 tank mount) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "glacier", "dest": "tank_graveyard", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["shroud", "fever_grip"], "mod": "drip", "aff": ["potent", "molten", "sticky"],
		"lab": 24.65, "upgrade": {"exotic": "exo_thermite_line_3", "gain": 0.48, "quip": "Now forged at absolute zero."},
		"mut": ["toxic"], "mut_gain": 0.62,
	},
	{
		"id": "thrift_miser", "product": "Thrift Shop Special", "arch": "Miser",
		"tagline": "One tank. One trigger. No refunds.",
		"pitch": "Everything in this gun was somebody else's, and now it's yours. One big tank of Lard that refills itself, and a filter that makes every drop count twice.",
		"how": [
			"Thrift Shop set: faster regen, one unit in five free, and with 4 pieces LEFTOVERS: an empty tank refills 40% at once (every 20 s), and +100% stack damage.",
			"Double Distill keystone: +130% stack damage, for 1.5 fuel a unit and a little more heat.",
			"Rendered Lard runs cool and sticks to flesh. One fuel, nothing else. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires) and Heatsink shroud (sheds heat 60% faster). Tanks: a Saddle Tank (one mount, triple the capacity and regen) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "thrift_shop", "dest": "outskirts", "fuels": ["fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["filter", "double_distill"], "mod": "primer", "aff": ["greasy", "molten", "recycling"],
		"lab": 24.34, "upgrade": {"exotic": "exo_lard_shroud_3", "gain": 1.55, "quip": "Lightly used. Heavily lethal."},
		"mut": ["spread"], "mut_gain": 0.92,
	},
	{
		"id": "slow_cooker_ion", "product": "Neon Simmer", "arch": "Miser",
		"tagline": "Simmers shields.",
		"pitch": "Ion Gel on a slow simmer: a wide cone, long burns and a Shoggoth that refills on every kill. The Neon Strip's shields go soft by the second.",
		"how": [
			"Slow Cooker set: +25% burn duration, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 5th unit is free, every 10th applies 2 stacks, and all fuels deal +57%.",
			"Shoggoth Bladder keystone on the first tank: every kill its fuel makes refills 2 units.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Neon Strip.",
			"Fan nozzle (a wide cone, +35% stack damage), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Coarse Mesh (one unit in five free) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "slow_cooker", "dest": "neon_strip", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "mesh", "shroud": "vent"},
		"key": ["tankmod", "shoggoth_bladder"], "mod": "drip", "aff": ["potent", "boggy", "greasy"],
		"lab": 24.19, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 0.87, "quip": "Now simmers in neon pink."},
		"mut": ["toxic"], "mut_gain": 1.49,
	},
	{
		"id": "glacier_rad", "product": "Glacier Glow", "arch": "Miser",
		"tagline": "Slow, cold and radioactive.",
		"pitch": "Rad Syrup clings longer when nothing can run. The glacier slows them, the syrup gets worse, and the warm grip makes every stack meaner.",
		"how": [
			"Glacier Works set: longer burns, burning mutants slow down, and with 4 pieces GLACIER: every fuel runs 40% cooler.",
			"Fever Grip keystone: +1% stack damage for every 4% heat. Keep it warm, but overheating skips your armor.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Fungal Bog.",
			"Lance nozzle (a narrow needle with longer burns), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires) and Coarse Mesh (one unit in five free). Tanks: a Rack (+1 tank mount) and Jerrycans (+40% capacity).",
		],
		"set": "glacier", "dest": "fungal_bog", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["shroud", "fever_grip"], "mod": "jerrycan", "aff": ["potent", "greasy", "sticky"],
		"lab": 23.94, "upgrade": {"exotic": "exo_lard_line_3", "gain": 0.64, "quip": "Glows a refreshing blue."},
		"mut": ["spread"], "mut_gain": 0.39,
	},
	{
		"id": "glacier_ion", "product": "Ice Capacitor", "arch": "Miser",
		"tagline": "Cold. Collected. Crackling.",
		"pitch": "Ion Gel on ice: a wide cone, a cool head, a tank that refills while it fires and a distill that doubles the bite. Reactor Row's shields don't stand a chance.",
		"how": [
			"Glacier Works set: longer burns, burning mutants slow down, and with 4 pieces GLACIER: every fuel runs 40% cooler.",
			"Double Distill keystone: +130% stack damage, for 1.5 fuel a unit and a little more heat.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: Reactor Row.",
			"Fan nozzle (a wide cone, +35% stack damage), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "glacier", "dest": "reactor_row", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["filter", "double_distill"], "mod": "drip", "aff": ["potent", "ionized", "greasy"],
		"lab": 23.90, "upgrade": {"exotic": "exo_lard_nozzle_3", "gain": 1.22, "quip": "Colder. Cracklier."},
		"mut": ["toxic"], "mut_gain": 1.76,
	},
	{
		"id": "thrift_shop_rad", "product": "Secondhand Isotope", "arch": "Miser",
		"tagline": "Pre-owned. Still glowing.",
		"pitch": "Somebody's old reactor fuel in a somebody's old gun. Wide cone, long burns, and every fifth drop free. The Junk Bazaar threw in the gloves.",
		"how": [
			"Thrift Shop set: faster regen, one unit in five free, and with 4 pieces LEFTOVERS: an empty tank refills 40% at once (every 20 s), and +100% stack damage.",
			"No keystone: the lab wore Thrift Shop in all seven slots.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Junk Bazaar.",
			"Fan nozzle (a wide cone, +35% stack damage), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Coarse Mesh (one unit in five free) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "thrift_shop", "dest": "junk_bazaar", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": [], "mod": "drip", "aff": ["potent", "pressurized", "greasy"],
		"lab": 23.41, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 1.40, "quip": "Previous owner's glow included."},
		"mut": ["toxic"], "mut_gain": 1.06,
	},
	{
		"id": "slow_cooker_fryer", "product": "Crock-Pot Fryer", "arch": "Miser",
		"tagline": "Set it, forget it, sell it.",
		"pitch": "Long, slow burns from a wide cone, a tank that refills while it fires, and a Shoggoth that refills it on every kill. Comes back as fried cuts.",
		"how": [
			"Slow Cooker set: +25% burn duration, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 5th unit is free, every 10th applies 2 stacks, and all fuels deal +57%.",
			"Shoggoth Bladder keystone on the first tank: every kill its fuel makes refills 2 units.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Dead Drive-In.",
			"Fan nozzle (a wide cone, +35% stack damage), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank while it fires), Coarse Mesh (one unit in five free) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount).",
		],
		"set": "slow_cooker", "dest": "drive_in", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["tankmod", "shoggoth_bladder"], "mod": "drip", "aff": ["potent", "pressurized", "sticky"],
		"lab": 22.94, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 1.15, "quip": "Keeps warm for up to eight hours."},
		"mut": ["spread"], "mut_gain": 1.22,
	},
	{
		"id": "bandolier_lard", "product": "Lardolier", "arch": "Juggler",
		"tagline": "The fastest draw in the marsh.",
		"pitch": "Lard, Napalm and Thermite across your chest, a swap within a second for free, and a bloom that cooks everything close. It's mostly Lard, and it's very good.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), idle tanks refill much faster, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant and refunds 10 units.",
			"No keystone: the lab wore Bandolier in all seven slots.",
			"Rendered Lard runs cool and sticks to flesh. With it, Napalm for long burns and Thermite for armor. Home: the Bloat Marsh.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "bandolier", "dest": "bloat_marsh", "fuels": ["fuel_lard", "fuel_napalm", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": [], "mod": "drip", "aff": ["pressurized", "greasy", "sticky"],
		"lab": 29.81, "upgrade": {"exotic": "exo_napalm_nozzle_2", "gain": 0.66, "quip": "Now 10% more Lard. Somehow."},
		"mut": ["spread"], "mut_gain": 2.42,
	},
	{
		"id": "bandolier_napalm", "product": "Bog Bandolier", "arch": "Juggler",
		"tagline": "Quick draws from a sticky holster.",
		"pitch": "Napalm, Lard and Thermite in a quick-draw harness, and Blood Line keeps it firing when they all run dry. The Fungal Bog never saw it coming.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), idle tanks refill much faster, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant and refunds 10 units.",
			"Blood Line keystone: with the tank empty it keeps firing at full flow, paid for in armor, then HP. Watch the bar.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh and Thermite for armor. Home: the Fungal Bog.",
			"Bloom nozzle (twice the cone, +220% up close) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "bandolier", "dest": "fungal_bog", "fuels": ["fuel_napalm", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": ["line", "blood_line"], "mod": "drip", "aff": ["pressurized", "greasy", "sticky"],
		"lab": 28.28, "upgrade": {"exotic": "exo_napalm_nozzle_2", "gain": 1.34, "quip": "Holster now 40% stickier."},
		"mut": ["spread"], "mut_gain": 2.19,
	},
	{
		"id": "moonshine_juggler", "product": "Moonshine Run Express", "arch": "Juggler",
		"tagline": "Three stills. One trigger. No speed limit.",
		"pitch": "Swap fast and every drop drags the last fuel along with it. Hooch hits hard, Lard handles flesh, Thermite handles plating, and the Shoggoth refills on every kill.",
		"how": [
			"Moonshine Run set: tanks +50% capacity, swapping fires +60% flow for 2 s, and with 4 pieces STILL HOT: every unit also applies a stack of the fuel fired before it, and +60% stack damage.",
			"Shoggoth Bladder keystone on the first tank: every kill its fuel makes refills 2 units.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh and Thermite for armor. Home: the Smokehouse Outskirts.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit harder right after).",
		],
		"set": "moonshine_run", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": ["tankmod", "shoggoth_bladder"], "mod": "primer", "aff": ["boggy", "sticky", "recycling"],
		"lab": 27.76, "upgrade": {"exotic": "exo_thermite_shroud_3", "gain": 1.90, "quip": "Now with a fourth still in the trunk."},
		"mut": ["spread"], "mut_gain": 2.35,
	},
	{
		"id": "bandolier_juggler", "product": "The Bandolier", "arch": "Juggler",
		"tagline": "Four fuels. Fastest draw in the wasteland.",
		"pitch": "Four tanks across your chest and a hand that never stops. Swap twice in a second and the second swap is instant and pays you back. There's a fuel for everything out there.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), idle tanks refill much faster, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant and refunds 10 units.",
			"Shoggoth Bladder keystone on the first tank: every kill its fuel makes refills 2 units.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh, Ion Gel for shields and Napalm for long burns. Home: the Smokehouse Outskirts.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "bandolier", "dest": "outskirts", "fuels": ["fuel_thermite", "fuel_lard", "fuel_ion", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["tankmod", "shoggoth_bladder"], "mod": "drip", "aff": ["pressurized", "sticky", "molten"],
		"lab": 27.60, "upgrade": {"exotic": "exo_napalm_nozzle_2", "gain": 0.56, "quip": "Draws even faster. Holster sold separately."},
		"mut": ["chill"], "mut_gain": 1.85,
	},
	{
		"id": "moonshine_run_fryer", "product": "Fryer Run", "arch": "Juggler",
		"tagline": "Every swap a fresh batch.",
		"pitch": "Fryer Oil, Lard and Napalm on a carousel: every drop drags the last fuel along and every kill refills the Shoggoth. Comes back as fried cuts.",
		"how": [
			"Moonshine Run set: tanks +50% capacity, swapping fires +60% flow for 2 s, and with 4 pieces STILL HOT: every unit also applies a stack of the fuel fired before it, and +60% stack damage.",
			"Shoggoth Bladder keystone on the first tank: every kill its fuel makes refills 2 units.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh and Napalm for long burns. Home: the Flesh Farms.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit harder right after).",
		],
		"set": "moonshine_run", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_lard", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["tankmod", "shoggoth_bladder"], "mod": "drip", "aff": ["potent", "greasy", "sticky"],
		"lab": 27.49, "upgrade": {"exotic": "exo_napalm_igniter_3", "gain": 1.98, "quip": "Now with a drive-through window."},
		"mut": ["spread"], "mut_gain": 1.65,
	},
	{
		"id": "bandolier_ion", "product": "Static Bandolier", "arch": "Juggler",
		"tagline": "Quick draw, quicker shields-down.",
		"pitch": "Ion Gel first, Lard and Thermite behind it, and a swap within a second is free. Built for the Static Fields' quick draws.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), idle tanks refill much faster, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant and refunds 10 units.",
			"No keystone: the lab wore Bandolier in all seven slots.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh and Thermite for armor. Home: the Static Fields.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "bandolier", "dest": "static_fields", "fuels": ["fuel_ion", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": [], "mod": "primer", "aff": ["greasy", "pressurized", "sticky"],
		"lab": 27.28, "upgrade": {"exotic": "exo_ion_nozzle_2", "gain": 0.56, "quip": "Quick-draw certified. Twice."},
		"mut": ["spread"], "mut_gain": 1.57,
	},
	{
		"id": "moonshine_run_lard", "product": "Three-Still Special", "arch": "Juggler",
		"tagline": "Three fuels, one trigger.",
		"pitch": "Lard, Thermite and Ion Gel on a carousel: every drop drags the last fuel along, and a fast swap fires a burst. The Food Court's busiest stall.",
		"how": [
			"Moonshine Run set: tanks +50% capacity, swapping fires +60% flow for 2 s, and with 4 pieces STILL HOT: every unit also applies a stack of the fuel fired before it, and +60% stack damage.",
			"No keystone: the lab wore Moonshine Run in all seven slots.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite for armor and Ion Gel for shields. Home: the Food Court.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "moonshine_run", "dest": "food_court", "fuels": ["fuel_lard", "fuel_thermite", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": [], "mod": "drip", "aff": ["potent", "pressurized", "sticky"],
		"lab": 26.92, "upgrade": {"exotic": "exo_thermite_nozzle_2", "gain": 0.29, "quip": "Comes with a commemorative mug."},
		"mut": ["spread"], "mut_gain": 1.75,
	},
	{
		"id": "cocktail_hour_fryer", "product": "Fry-Up Cocktail", "arch": "Juggler",
		"tagline": "Pools of oil, pools of fire.",
		"pitch": "Fryer Oil, Lard and Thermite in the shaker: every swap leaves a burning pool, and the Shoggoth refills on every kill. Comes back as fried cuts.",
		"how": [
			"Cocktail Hour set: swaps take half the time, each different fuel you swap to adds +10% (up to +30%), and with 4 pieces MOLOTOV MIX: each swap leaves a pool of the last fuel, and all fuels deal +120%.",
			"Shoggoth Bladder keystone on the first tank: every kill its fuel makes refills 2 units.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh and Thermite for armor. Home: the Junk Bazaar.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit harder right after).",
		],
		"set": "cocktail_hour", "dest": "junk_bazaar", "fuels": ["fuel_fryer", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": ["tankmod", "shoggoth_bladder"], "mod": "drip", "aff": ["greasy", "boggy", "sticky"],
		"lab": 26.51, "upgrade": {"exotic": "exo_thermite_shroud_3", "gain": 1.14, "quip": "Garnished with a fried olive."},
		"mut": ["spread"], "mut_gain": 1.34,
	},
	{
		"id": "cocktail_hour_hooch", "product": "Last Call", "arch": "Juggler",
		"tagline": "Every swap's a round.",
		"pitch": "Rocket Hooch, Lard and Thermite: swap fast, leave pools of fire, and the Hooch hits hard on everything. The Drive-In's last show of the night.",
		"how": [
			"Cocktail Hour set: swaps take half the time, each different fuel you swap to adds +10% (up to +30%), and with 4 pieces MOLOTOV MIX: each swap leaves a pool of the last fuel, and all fuels deal +120%.",
			"No keystone: the lab wore Cocktail Hour in all seven slots.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh and Thermite for armor. Home: the Dead Drive-In.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "cocktail_hour", "dest": "drive_in", "fuels": ["fuel_hooch", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": [], "mod": "primer", "aff": ["potent", "pressurized", "sticky"],
		"lab": 26.31, "upgrade": {"exotic": "exo_hooch_nozzle_2", "gain": 0.36, "quip": "One more for the road."},
		"mut": ["spread"], "mut_gain": 1.59,
	},
	{
		"id": "moonshine_run_napalm", "product": "Bog Run", "arch": "Juggler",
		"tagline": "Runs on swamp and spite.",
		"pitch": "Napalm, Lard and Thermite on the run, a burst on every swap, and Blood Line keeps it firing when the tanks are dry. Pay in armor, then in blood.",
		"how": [
			"Moonshine Run set: tanks +50% capacity, swapping fires +60% flow for 2 s, and with 4 pieces STILL HOT: every unit also applies a stack of the fuel fired before it, and +60% stack damage.",
			"Blood Line keystone: with the tank empty it keeps firing at full flow, paid for in armor, then HP. Watch the bar.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh and Thermite for armor. Home: the Smokehouse Outskirts.",
			"Fan nozzle (a wide cone, +35% stack damage) and Flash igniter (+50% stack damage, shorter burns).",
			"Accumulator pump (a strong first burst), Catalyst filter (+35% vs shields and armor) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Drip Bottles (small tanks that refill fast).",
		],
		"set": "moonshine_run", "dest": "outskirts", "fuels": ["fuel_napalm", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["line", "blood_line"], "mod": "drip", "aff": ["potent", "pressurized", "sticky"],
		"lab": 26.08, "upgrade": {"exotic": "exo_lard_nozzle_2", "gain": 0.88, "quip": "Now runs on spite alone."},
		"mut": ["spread"], "mut_gain": 0.88,
	},
	{
		"id": "cocktail_juggler", "product": "Cocktail Hour", "arch": "Juggler",
		"tagline": "Shaken, stirred, and set on fire.",
		"pitch": "Every swap leaves a pool of the last fuel burning on the floor, and every tank fires at once. Ion for shields, Lard for flesh, Thermite for plating.",
		"how": [
			"Cocktail Hour set: swaps take half the time, each different fuel you swap to adds +10% (up to +30%), and with 4 pieces MOLOTOV MIX: each swap leaves a pool of the last fuel, and all fuels deal +120%.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, so mind the gauge.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh and Thermite for armor. Home: the Glow Crater.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "cocktail_hour", "dest": "glow_crater", "fuels": ["fuel_ion", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "mod": "primer", "aff": ["pressurized", "sticky", "ionized"],
		"lab": 25.93, "upgrade": {"exotic": "exo_ion_nozzle_2", "gain": 2.42, "quip": "Now comes with a little umbrella."},
		"mut": ["spread"], "mut_gain": 3.58,
	},
	{
		"id": "cocktail_hour_thermite", "product": "Rust Belt Cocktail", "arch": "Juggler",
		"tagline": "Shaken, then melted.",
		"pitch": "Thermite first for Rust Flats' plating, Lard and Ion behind it, and every swap leaves a burning pool. Mix well, serve hot.",
		"how": [
			"Cocktail Hour set: swaps take half the time, each different fuel you swap to adds +10% (up to +30%), and with 4 pieces MOLOTOV MIX: each swap leaves a pool of the last fuel, and all fuels deal +120%.",
			"No keystone: the lab wore Cocktail Hour in all seven slots.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh and Ion Gel for shields. Home: the Rust Flats.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+50% stack damage, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit harder right after) and Primer Cells (the first 25 units from a full tank hit +60% harder).",
		],
		"set": "cocktail_hour", "dest": "rust_flats", "fuels": ["fuel_thermite", "fuel_lard", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": [], "mod": "primer", "aff": ["potent", "molten", "sticky"],
		"lab": 25.24, "upgrade": {"exotic": "exo_lard_shroud_3", "gain": 0.48, "quip": "Served on the rocks. The rocks are on fire."},
		"mut": ["spread"], "mut_gain": 0.49,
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


static func set_name(sid: String) -> String:
	return String(SetDB.SETS.get(sid, {}).get("name", sid))


## v0.9.2: "4 Grease Fire + 2 Glacier Works", or the one set's name, or "No set".
static func sets_label(ad: Dictionary) -> String:
	var w := set_wants(ad)
	if w.size() < 2:
		return set_label(ad)
	return " + ".join(PackedStringArray(w.map(func(x): return "%d %s" % [int(x[1]), set_name(x[0])])))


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


## What one slot holds: {slot, kind ("lane" | "keystone"), id, name}. "tankmod" is the tank mods.
static func slot_part(ad: Dictionary, slot: String) -> Dictionary:
	if slot == key_slot(ad):
		return {"slot": slot, "kind": "keystone", "id": key_id(ad), "name": keystone_name(key_id(ad))}
	var lane: String = ad["mod"] if slot == "tankmod" else String(ad["lanes"].get(slot, ""))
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
	for slot in ItemDB.SLOTS + ["tankmod"]:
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
		sets.append({"id": String(w[0]), "name": set_name(String(w[0])), "have": sh, "need": n})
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
	for slot in ItemDB.SLOTS + ["tankmod"]:
		var sp := slot_part(ad, slot)
		bits.append("%s %s%s" % [ItemDB.SLOT_NAMES.get(slot, "Tank mod"), sp["name"], " (keystone)" if sp["kind"] == "keystone" else ""])
	return ", ".join(bits)
