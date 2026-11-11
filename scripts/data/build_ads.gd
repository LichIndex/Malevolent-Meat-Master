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
const FINE_PRINT := "*Lab results: a robot pig wearing every part at %s Malevolent (keystone and exotic at T4) with near-perfect rolls, starting at threat %d at the build's home map, bosses, fuel reactions and all. Your results may vary. Not a toy. Do not refuel near open flame. Do not taste the Lard. Mutants were harmed in the making of this advertisement."

const ADS := [
	{
		"id": "deep_fryer_lard", "product": "Lard Lad Fry Station", "arch": "Brawler",
		"tagline": "If it moves, batter it.",
		"pitch": "The classic. Lard for the meat, Thermite for the tin cans, and a fry basket that never lets the oil go cold.",
		"how": [
			"Deep Fryer set: kills drop more raw meat and +40% stack damage, +150% within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take 8% more (up to +300%).",
			"Feeding Frenzy keystone: every kill adds +10% to all your stacks, an elite counting five, up to +250%. Stop killing for 2 s and it drains.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite for armor. Home: the Smokehouse Outskirts.",
			"Gusher line (+35% flow) and Flash igniter (+55% on every stack, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "deep_fryer", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["potent", "recycling", "sticky"],
		"lab": 27.39, "lab5": 31.48, "upgrade": {"exotic": "exo_lard_chassis_3", "gain": 0.23, "quip": "Now in super-size."},
	},
	{
		"id": "fry_cook", "product": "Fry Cook Deluxe", "arch": "Brawler",
		"tagline": "Whatever it kills comes out crispy.",
		"pitch": "Ten thousand batches deep and still bubbling. Get up close, get them battered, and sell the leftovers by the crate. Ask about our family-size tank!",
		"how": [
			"Deep Fryer set: kills drop more raw meat and +40% stack damage, +150% within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take 8% more (up to +300%).",
			"Feeding Frenzy keystone: every kill adds +10% to all your stacks, an elite counting five, up to +250%. Stop killing for 2 s and it drains.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Sewer Delta.",
			"Gusher line (+35% flow) and Flash igniter (+55% on every stack, shorter burns).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "deep_fryer", "dest": "sewer_delta", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["recycling", "pressurized", "potent"],
		"lab": 27.30, "lab5": 31.98, "upgrade": {"exotic": "exo_lard_chassis_3", "gain": 1.95, "quip": "Extra crispy, at no extra charge."},
	},
	{
		"id": "grease_hooch", "product": "Food Court Fireball", "arch": "Brawler",
		"tagline": "Table for one? Table for everyone.",
		"pitch": "Rocket Hooch hits hard on anything, and the Grease Fire makes every kill splash. Stay cool, stay close, and tip your server.",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash 2 stacks nearby, and with 4 pieces they explode for 6 stacks in a wide blast and stacks deal +60% more. One kill lights the next.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh. Home: the Food Court.",
			"Bloom nozzle (twice the cone, +220% up close) and Gusher line (+35% flow).",
			"Siphon pump (refills the tank at full rate while it fires), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "grease", "dest": "food_court", "fuels": ["fuel_hooch", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "siphon", "igniter": "stoker", "filter": "catalyst", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "searing", "sticky"],
		"lab": 26.43, "lab5": 28.82, "upgrade": {"exotic": "exo_lard_nozzle_3", "gain": 1.07, "quip": "Chef's kiss. Chef's eyebrows not included."},
	},
	{
		"id": "grease_bomber", "product": "Grease Bomber 3000", "arch": "Brawler",
		"tagline": "Every kill goes off. So does the next one.",
		"pitch": "Tired of mutants that die quietly? The Grease Bomber turns every kill into a party favor for everyone standing nearby. Neighbors hate it! (The neighbors are mutants.)",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash 2 stacks nearby, and with 4 pieces they explode for 6 stacks in a wide blast and stacks deal +60% more. One kill lights the next.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Rendered Lard runs cool and sticks to flesh. With it, Rocket Hooch for the big ones. Home: the Smokehouse Outskirts.",
			"Bloom nozzle (twice the cone, +220% up close) and Spool-Up Coil (flow climbs to x1.6 as you hold).",
			"Booster pump (+50% pressure), Coarse Mesh (one unit in five free) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "grease", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_hooch"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "smoulder", "filter": "mesh", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "pressurized"],
		"lab": 26.14, "lab5": 27.53, "upgrade": {"exotic": "exo_hooch_nozzle_3", "gain": 2.83, "quip": "Now with an even bigger mess!"},
	},
	{
		"id": "deep_fryer_rad", "product": "Glow-Fry Combo", "arch": "Brawler",
		"tagline": "Glows in the fryer. Glows in the dark.",
		"pitch": "Rad Syrup gets worse the longer it clings, and in a fryer it clings forever. Two-for-one at the Junk Bazaar, while supplies last.",
		"how": [
			"Deep Fryer set: kills drop more raw meat and +40% stack damage, +150% within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take 8% more (up to +300%).",
			"Feeding Frenzy keystone: every kill adds +10% to all your stacks, an elite counting five, up to +250%. Stop killing for 2 s and it drains.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Junk Bazaar.",
			"Spool-Up Coil (flow climbs to x1.6 as you hold) and Flash igniter (+55% on every stack, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "deep_fryer", "dest": "junk_bazaar", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["potent", "recycling", "sticky"],
		"lab": 25.77, "lab5": 28.72, "upgrade": {"exotic": "exo_lard_chassis_3", "gain": 0.30, "quip": "Our lawyers say 'mild glow' is fine."},
	},
	{
		"id": "grease_fryer", "product": "Greasy Spoon Special", "arch": "Brawler",
		"tagline": "Fried, splashed and exploded. In that order.",
		"pitch": "Breakfast all day, for everyone within eighty pixels. Fryer Oil does the frying, the Grease Fire does the rest, and you never stop to refuel.",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash 2 stacks nearby, and with 4 pieces they explode for 6 stacks in a wide blast and stacks deal +60% more. One kill lights the next.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Bloat Marsh.",
			"Bloom nozzle (twice the cone, +220% up close) and Gusher line (+35% flow).",
			"Siphon pump (refills the tank at full rate while it fires), Coarse Mesh (one unit in five free) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "grease", "dest": "bloat_marsh", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "siphon", "igniter": "flash", "filter": "mesh", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "sticky", "pressurized"],
		"lab": 25.62, "lab5": 28.54, "upgrade": {"exotic": "exo_lard_nozzle_3", "gain": 0.49, "quip": "Comes with a side of shrapnel."},
	},
	{
		"id": "grease_napalm", "product": "Swamp Grease Deluxe", "arch": "Brawler",
		"tagline": "Burns forever. Then explodes.",
		"pitch": "Bog-gas gel that clings for days, in a gun that makes every kill go off. Fill it up, wade in, and let the swamp do the talking.",
		"how": [
			"Grease Fire set: +60% stack damage, burning kills splash 2 stacks nearby, and with 4 pieces they explode for 6 stacks in a wide blast and stacks deal +60% more. One kill lights the next.",
			"Reaction Chamber keystone: fuel reactions hit four times as hard. A little more heat, and a plain pump's pressure.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Sewer Delta.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Smoulder igniter (burns last 60% longer).",
			"Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "grease", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["pump", "reaction_chamber"], "aff": ["potent", "catalytic", "pressurized"],
		"lab": 25.29, "lab5": 27.43, "upgrade": {"exotic": "exo_napalm_nozzle_3", "gain": 1.04, "quip": "Smells exactly like you'd think."},
		"mut": ["toxic"], "mut_gain": 0.47,
	},
	{
		"id": "deep_fryer_thermite", "product": "Armor Fritter", "arch": "Brawler",
		"tagline": "Deep-fries tanks. Yes, the metal ones.",
		"pitch": "Thermite eats through plating like it owes money, and the fryer makes sure what's inside comes out golden. The Tank Graveyard has never smelled better.",
		"how": [
			"Deep Fryer set: kills drop more raw meat and +40% stack damage, +150% within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take 8% more (up to +300%).",
			"Feeding Frenzy keystone: every kill adds +10% to all your stacks, an elite counting five, up to +250%. Stop killing for 2 s and it drains.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Tank Graveyard.",
			"Gusher line (+35% flow) and Flash igniter (+55% on every stack, shorter burns).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "deep_fryer", "dest": "tank_graveyard", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "insulated"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["potent", "searing", "recycling"],
		"lab": 25.27, "lab5": 26.23, "upgrade": {},
		"mut": ["chill"], "mut_gain": 0.43,
	},
	{
		"id": "arc_lancer", "product": "Arc Lancer Pro", "arch": "Lancer",
		"tagline": "One spark. Three mutants. Zero shields.",
		"pitch": "Professional-grade lightning in a convenient gel. Point it at the shiny one and watch the sparks find its friends.",
		"how": [
			"Tesla Coilworks set: +30% vs shields, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 6 nearby mutants, and chained stacks deal double.",
			"Can Opener keystone: shields, armor and health all take your fuel's best multiplier, and 30% more.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Glow Crater.",
			"Lance nozzle (a narrow needle that hits harder past 450 px) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "tesla", "dest": "glow_crater", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["line", "can_opener"], "aff": ["pressurized", "potent", "recycling"],
		"lab": 26.73, "lab5": 28.92, "upgrade": {"exotic": "exo_lard_filter_2", "gain": 0.43, "quip": "Even more sparks, for even more friends."},
		"mut": ["chill"], "mut_gain": 0.94,
	},
	{
		"id": "meltdown_napalm", "product": "Critical Bog", "arch": "Lancer",
		"tagline": "Everything at once, all the time.",
		"pitch": "Every tank fires at once, and the bog gel never lets go. Past a hundred and twenty stacks, everything takes half again. Ask about our bulk discount.",
		"how": [
			"Meltdown set: Rad Syrup ages faster, +20% vs elites and bosses and +20% beyond 300 px, +25% more on elites, and with 4 pieces CRITICAL MASS: a mutant carrying 30+ stacks of one fuel takes +50% from every burn.",
			"Reaction Chamber keystone: fuel reactions hit four times as hard. A little more heat, and a plain pump's pressure.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Fungal Bog.",
			"Lance nozzle (a narrow needle that hits harder past 450 px), Gusher line (+35% flow) and Stoker igniter (big targets take more the more they carry).",
			"Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "meltdown", "dest": "fungal_bog", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "catalyst", "shroud": "vent"},
		"key": ["pump", "reaction_chamber"], "aff": ["potent", "recycling", "catalytic"],
		"lab": 25.37, "lab5": 31.87, "upgrade": {"exotic": "exo_napalm_line_3", "gain": 1.13, "quip": "Somehow even more critical."},
		"mut": ["spread"], "mut_gain": 0.90,
	},
	{
		"id": "tesla_rad", "product": "Glow Coil 9000", "arch": "Lancer",
		"tagline": "One glow to rule the crater.",
		"pitch": "Rad Syrup and Ion Gel in one coil: the shields pop, the syrup lands all at once, and the sparks carry it to the next one.",
		"how": [
			"Tesla Coilworks set: +30% vs shields, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 6 nearby mutants, and chained stacks deal double.",
			"Reaction Chamber keystone: fuel reactions hit four times as hard. A little more heat, and a plain pump's pressure.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Ion Gel for shields. Home: the Glow Crater.",
			"Lance nozzle (a narrow needle that hits harder past 450 px), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "tesla", "dest": "glow_crater", "fuels": ["fuel_rad", "fuel_ion"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["pump", "reaction_chamber"], "aff": ["potent", "catalytic", "pressurized"],
		"lab": 25.25, "lab5": 26.21, "upgrade": {"exotic": "exo_ion_nozzle_3", "gain": 0.10, "quip": "Glows nine thousand percent more. Probably."},
		"mut": ["toxic"], "mut_gain": 0.40,
	},
	{
		"id": "tesla_fryer", "product": "Electric Fryer", "arch": "Lancer",
		"tagline": "Zapped, then crisped.",
		"pitch": "Lightning chains it, the fryer finishes it, and every burn lands the moment it hits. The Flesh Farms supply the meat.",
		"how": [
			"Tesla Coilworks set: +30% vs shields, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 6 nearby mutants, and chained stacks deal double.",
			"Fever Grip keystone: +25% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Flesh Farms.",
			"Lance nozzle (a narrow needle that hits harder past 450 px), Capillary line (fewer, meaner, cooler drops) and Flash igniter (+55% on every stack, shorter burns).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Rack (+1 tank mount).",
		],
		"set": "tesla", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["shroud", "fever_grip"], "aff": ["potent", "sticky", "pressurized"],
		"lab": 25.12, "lab5": 26.13, "upgrade": {"exotic": "exo_lard_nozzle_3", "gain": 0.26, "quip": "Now cooks in half the time. Do not lick."},
		"mut": ["toxic"], "mut_gain": 0.68,
	},
	{
		"id": "meltdown_ion", "product": "Reactor Row Rifle", "arch": "Lancer",
		"tagline": "Pops shields from the next postcode.",
		"pitch": "Ion Gel on a long, narrow beam, and every burn lands the instant it hits. Reactor Row has never been so quiet.",
		"how": [
			"Meltdown set: Rad Syrup ages faster, +20% vs elites and bosses and +20% beyond 300 px, +25% more on elites, and with 4 pieces CRITICAL MASS: a mutant carrying 30+ stacks of one fuel takes +50% from every burn.",
			"Reaction Chamber keystone: fuel reactions hit four times as hard. A little more heat, and a plain pump's pressure.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: Reactor Row.",
			"Lance nozzle (a narrow needle that hits harder past 450 px), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "meltdown", "dest": "reactor_row", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "catalyst", "shroud": "vent"},
		"key": ["pump", "reaction_chamber"], "aff": ["potent", "catalytic", "pressurized"],
		"lab": 25.04, "lab5": 26.53, "upgrade": {"exotic": "exo_ion_nozzle_3", "gain": 0.72, "quip": "Ships with a complimentary geiger counter."},
	},
	{
		"id": "meltdown_lard", "product": "Lard Reactor", "arch": "Lancer",
		"tagline": "Splits the atom. And the meat.",
		"pitch": "Two tanks, one trigger: Lard and Napalm fire together and pile the stacks high. Critical mass is just a matter of time.",
		"how": [
			"Meltdown set: Rad Syrup ages faster, +20% vs elites and bosses and +20% beyond 300 px, +25% more on elites, and with 4 pieces CRITICAL MASS: a mutant carrying 30+ stacks of one fuel takes +50% from every burn.",
			"Reaction Chamber keystone: fuel reactions hit four times as hard. A little more heat, and a plain pump's pressure.",
			"Rendered Lard runs cool and sticks to flesh. With it, Napalm for long burns. Home: the Bloat Marsh.",
			"Lance nozzle (a narrow needle that hits harder past 450 px), Gusher line (+35% flow) and Stoker igniter (big targets take more the more they carry).",
			"Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "meltdown", "dest": "bloat_marsh", "fuels": ["fuel_lard", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["pump", "reaction_chamber"], "aff": ["sticky", "catalytic", "recycling"],
		"lab": 24.96, "lab5": 30.58, "upgrade": {},
		"mut": ["toxic"], "mut_gain": 0.80,
	},
	{
		"id": "meltdown_sniper", "product": "Meltdown Sniper", "arch": "Lancer",
		"tagline": "Named for range. Built for hugs.",
		"pitch": "Marketing named it before Engineering finished it: it's a close-range gun now. Rad Syrup's whole burn lands the instant it hits, the stacks pile past a hundred and twenty, and then everything takes half again.",
		"how": [
			"Meltdown set: Rad Syrup ages faster, +20% vs elites and bosses and +20% beyond 300 px, +25% more on elites, and with 4 pieces CRITICAL MASS: a mutant carrying 30+ stacks of one fuel takes +50% from every burn.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, and each stack lands at 60%.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Ion Gel for shields. Home: the Glow Crater.",
			"Lance nozzle (a narrow needle that hits harder past 450 px), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst).",
		],
		"set": "meltdown", "dest": "glow_crater", "fuels": ["fuel_rad", "fuel_ion"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "aff": ["potent", "pressurized", "catalytic"],
		"lab": 24.59, "lab5": 28.05, "upgrade": {"exotic": "exo_ion_nozzle_3", "gain": 1.29, "quip": "Half-life? More like whole-life."},
	},
	{
		"id": "tesla_thermite", "product": "Smelter Spark", "arch": "Lancer",
		"tagline": "Melts the plating. Then the lights.",
		"pitch": "Thermite for the armor, lightning for everything standing next to it. Built in the Smelter Pits by people who got tired of scraping.",
		"how": [
			"Tesla Coilworks set: +30% vs shields, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 6 nearby mutants, and chained stacks deal double.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, and each stack lands at 60%.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Smelter Pits.",
			"Bloom nozzle (twice the cone, +220% up close), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst).",
		],
		"set": "tesla", "dest": "smelter_pits", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "aff": ["potent", "pressurized", "sticky"],
		"lab": 23.16, "lab5": 24.23, "upgrade": {"exotic": "exo_thermite_nozzle_3", "gain": 0.25, "quip": "Shockingly molten."},
		"mut": ["chill"], "mut_gain": 0.41,
	},
	{
		"id": "boiler_room_lard", "product": "Pot Boiler", "arch": "Furnace",
		"tagline": "Lard, pressure, regret (theirs).",
		"pitch": "Cheap fuel, a big boiler and no patience. Every burn lands at once, and when the gauge hits the red, it pours.",
		"how": [
			"Boiler Room set: a bigger heat cap and +35% stack damage, then heat is damage (+1.2% for every 1% of heat), and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents (once every 45 s), and +60% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite for armor. Home: the Smokehouse Outskirts.",
			"Bloom nozzle (twice the cone, +220% up close) and Spool-Up Coil (flow climbs to x1.6 as you hold).",
			"Siphon pump (refills the tank at full rate while it fires), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "boiler_room", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_thermite"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "aff": ["sticky", "potent", "pressurized"],
		"lab": 27.17, "lab5": 27.79, "upgrade": {},
	},
	{
		"id": "boiler_room_fryer", "product": "Pressure Fryer", "arch": "Furnace",
		"tagline": "Fifteen PSI of crispy.",
		"pitch": "Seal the lid, crank the heat, and fry under pressure. The hotter it runs, the harder it hits, and the Flesh Farms supply the batter.",
		"how": [
			"Boiler Room set: a bigger heat cap and +35% stack damage, then heat is damage (+1.2% for every 1% of heat), and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents (once every 45 s), and +60% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Flesh Farms.",
			"Bloom nozzle (twice the cone, +220% up close) and Spool-Up Coil (flow climbs to x1.6 as you hold).",
			"Siphon pump (refills the tank at full rate while it fires), Coarse Mesh (one unit in five free) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "boiler_room", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "sticky", "pressurized"],
		"lab": 26.80, "lab5": 29.75, "upgrade": {},
	},
	{
		"id": "hellmouth_furnace", "product": "Hellmouth Home Edition", "arch": "Furnace",
		"tagline": "Hold the trigger. The Hellmouth does the rest.",
		"pitch": "The rare one, now available for the home! Every fuel hits +120% harder and runs cooler, Fever Grip pays more the hotter it runs, and the Spool-Up Coil rewards a long, steady hold.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +220% stack damage, longer burns and +30% more, and with 4 pieces stacks stop expiring while the mutant stays in the cone.",
			"Fever Grip keystone: +25% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Thermite for armor. Home: the Smokehouse Outskirts.",
			"Bloom nozzle (twice the cone, +220% up close), Spool-Up Coil (flow climbs to x1.6 as you hold) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure) and Catalyst filter (+35% vs shields and armor). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "hellmouth", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "carousel", "pump": "booster", "igniter": "smoulder", "filter": "catalyst", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["sticky", "recycling", "pressurized"],
		"lab": 26.65, "lab5": 32.03, "upgrade": {"exotic": "exo_hooch_nozzle_3", "gain": 2.94, "quip": "The Hellmouth is now even hungrier."},
		"mut": ["marked"], "mut_gain": 0.51,
	},
	{
		"id": "boiler_room_rad", "product": "Reactor Kettle", "arch": "Furnace",
		"tagline": "Whistles in the glow.",
		"pitch": "Rad Syrup and Ion Gel on the boil: shields pop, burns land at once, and the pressure valve does the rest. Built for the Glow Crater.",
		"how": [
			"Boiler Room set: a bigger heat cap and +35% stack damage, then heat is damage (+1.2% for every 1% of heat), and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents (once every 45 s), and +60% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Ion Gel for shields. Home: the Glow Crater.",
			"Bloom nozzle (twice the cone, +220% up close) and Gusher line (+35% flow).",
			"Booster pump (+50% pressure), Coarse Mesh (one unit in five free) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "boiler_room", "dest": "glow_crater", "fuels": ["fuel_rad", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "mesh", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 26.35, "lab5": 27.90, "upgrade": {"exotic": "exo_ion_chassis_3", "gain": 0.87, "quip": "The whistle now glows too."},
		"mut": ["marked"], "mut_gain": 0.85,
	},
	{
		"id": "boiler_furnace", "product": "Boiler Room Pressure Cooker", "arch": "Furnace",
		"tagline": "Whistles when it's ready.",
		"pitch": "Build the heat, hit a hundred percent, and the Pressure Cooker turns it into three seconds of free fire. Then do it again.",
		"how": [
			"Boiler Room set: a bigger heat cap and +35% stack damage, then heat is damage (+1.2% for every 1% of heat), and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents (once every 45 s), and +60% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh. Home: the Smokehouse Outskirts.",
			"Lance nozzle (a narrow needle that hits harder past 450 px) and Spool-Up Coil (flow climbs to x1.6 as you hold).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "boiler_room", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "sticky", "recycling"],
		"lab": 26.01, "lab5": 28.03, "upgrade": {},
		"mut": ["marked"], "mut_gain": 0.56,
	},
	{
		"id": "hellmouth_napalm", "product": "Hellmouth Food Court Edition", "arch": "Furnace",
		"tagline": "Served hot, all day.",
		"pitch": "Swamp Napalm hits meat hard, the Hellmouth makes it +120% harder, and Fever Grip pays more the hotter it runs. The Food Court is closed for cleaning.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +220% stack damage, longer burns and +30% more, and with 4 pieces stacks stop expiring while the mutant stays in the cone.",
			"Fever Grip keystone: +25% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Food Court.",
			"Lance nozzle (a narrow needle that hits harder past 450 px), Spool-Up Coil (flow climbs to x1.6 as you hold) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Rack (+1 tank mount).",
		],
		"set": "hellmouth", "dest": "food_court", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["shroud", "fever_grip"], "aff": ["pressurized", "sticky", "recycling"],
		"lab": 25.54, "lab5": 28.64, "upgrade": {},
		"mut": ["marked"], "mut_gain": 0.37,
	},
	{
		"id": "hellmouth_thermite", "product": "Mountain Mouth", "arch": "Furnace",
		"tagline": "Swallows the scrap pile.",
		"pitch": "Thermite into the Hellmouth: armor melts, burns never stop while they stay in the cone, and Scrap Mountain gets a little smaller every run.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +220% stack damage, longer burns and +30% more, and with 4 pieces stacks stop expiring while the mutant stays in the cone.",
			"Fever Grip keystone: +25% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: Scrap Mountain.",
			"Lance nozzle (a narrow needle that hits harder past 450 px), Gusher line (+35% flow) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Distiller filter (stack damage x1.5). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "hellmouth", "dest": "scrap_mountain", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "carousel", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["shroud", "fever_grip"], "aff": ["recycling", "searing", "catalytic"],
		"lab": 24.33, "lab5": 26.50, "upgrade": {"exotic": "exo_thermite_line_3", "gain": 0.63, "quip": "Now with extra teeth."},
		"mut": ["chill"], "mut_gain": 0.23,
	},
	{
		"id": "hellmouth_ion", "product": "Storm Throat", "arch": "Furnace",
		"tagline": "Hold the trigger. Hold it.",
		"pitch": "The coil spins up, the shields go down, and the hotter it runs the harder it bites. Built for the Static Fields' worst weather.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +220% stack damage, longer burns and +30% more, and with 4 pieces stacks stop expiring while the mutant stays in the cone.",
			"Reaction Chamber keystone: fuel reactions hit four times as hard. A little more heat, and a plain pump's pressure.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Static Fields.",
			"Lance nozzle (a narrow needle that hits harder past 450 px), Gusher line (+35% flow) and Stoker igniter (big targets take more the more they carry).",
			"Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "hellmouth", "dest": "static_fields", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"},
		"key": ["pump", "reaction_chamber"], "aff": ["potent", "recycling", "catalytic"],
		"lab": 23.45, "lab5": 29.63, "upgrade": {"exotic": "exo_ion_line_3", "gain": 2.04, "quip": "Now with a thunder sound effect."},
	},
	{
		"id": "slow_cooker", "product": "Slow Cooker", "arch": "Miser",
		"tagline": "Set it and forget it.",
		"pitch": "Put it on, walk away, come back to dinner. Stacks build up on everything outside the cone, and every fifth drop is on the house.",
		"how": [
			"Slow Cooker set: +25% burn duration and idle tanks regen 1.5 units/s, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 10th unit applies 2 stacks, outside the cone they deal +25% more, and all fuels deal +57%.",
			"Reaction Chamber keystone: fuel reactions hit four times as hard. A little more heat, and a plain pump's pressure.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Sewer Delta.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Smoulder igniter (burns last 60% longer).",
			"Coarse Mesh (one unit in five free) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "slow_cooker", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "vent"},
		"key": ["pump", "reaction_chamber"], "aff": ["recycling", "potent", "pressurized"],
		"lab": 28.40, "lab5": 29.77, "upgrade": {"exotic": "exo_lard_chassis_3", "gain": 1.12, "quip": "Now with a timer that goes ding."},
		"mut": ["volatile"], "mut_gain": 0.64,
	},
	{
		"id": "slow_cooker_ion", "product": "Neon Simmer", "arch": "Miser",
		"tagline": "Simmers shields.",
		"pitch": "Ion Gel on a slow simmer: a wide cone and long burns. The Neon Strip's shields go soft by the second.",
		"how": [
			"Slow Cooker set: +25% burn duration and idle tanks regen 1.5 units/s, and with 4 pieces SIMMER: every 10th unit applies 2 stacks and all fuels deal +57%. (Its outside-the-cone bonuses count lingering stacks, so they do nothing with Flashpoint.)",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: the Neon Strip.",
			"Bloom nozzle (twice the cone, +220% up close) and Spool-Up Coil (flow climbs to x1.6 as you hold).",
			"Siphon pump (refills the tank at full rate while it fires), Coarse Mesh (one unit in five free) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "slow_cooker", "dest": "neon_strip", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "bloom", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "pressurized"],
		"lab": 26.73, "lab5": 29.12, "upgrade": {"exotic": "exo_ion_filter_2", "gain": 2.15, "quip": "Now simmers in neon pink."},
	},
	{
		"id": "glacier_rad", "product": "Glacier Glow", "arch": "Miser",
		"tagline": "Slow, cold and radioactive.",
		"pitch": "Rad Syrup clings longer when nothing can run. The glacier slows them, the syrup gets worse, and the warm grip makes every stack meaner.",
		"how": [
			"Glacier Works set: the gun cools 50% faster, burning mutants slow 30%, and with 4 pieces COLD START: every pause charges your next burst (+60% a second, up to +200%), and +40% stack damage.",
			"Double Distill keystone: every stack hits twice as hard, a multiplier over every stat and cap, for 1.25 fuel a unit and a little more heat.",
			"Rad Syrup hits softly at first, but its stacks grow the longer they cling. With it, Lard for flesh. Home: the Fungal Bog.",
			"Bloom nozzle (twice the cone, +220% up close), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank at full rate while it fires) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "glacier", "dest": "fungal_bog", "fuels": ["fuel_rad", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "vent"},
		"key": ["filter", "double_distill"], "aff": ["potent", "recycling", "pressurized"],
		"lab": 25.99, "lab5": 29.07, "upgrade": {"exotic": "exo_lard_chassis_3", "gain": 0.41, "quip": "Glows a refreshing blue."},
		"mut": ["volatile"], "mut_gain": 0.48,
	},
	{
		"id": "slow_cooker_fryer", "product": "Crock-Pot Fryer", "arch": "Miser",
		"tagline": "Set it, forget it, sell it.",
		"pitch": "Long, slow burns from a wide cone and a tank that refills while it fires. Comes back as fried cuts.",
		"how": [
			"Slow Cooker set: +25% burn duration and idle tanks regen 1.5 units/s, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 10th unit applies 2 stacks, outside the cone they deal +25% more, and all fuels deal +57%.",
			"Can Opener keystone: shields, armor and health all take your fuel's best multiplier, and 30% more.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh. Home: the Dead Drive-In.",
			"Bloom nozzle (twice the cone, +220% up close) and Smoulder igniter (burns last 60% longer).",
			"Siphon pump (refills the tank at full rate while it fires), Coarse Mesh (one unit in five free) and Heatsink shroud (sheds heat 60% faster). Tanks: a Rack (+1 tank mount).",
		],
		"set": "slow_cooker", "dest": "drive_in", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["line", "can_opener"], "aff": ["potent", "pressurized", "sticky"],
		"lab": 25.93, "lab5": 26.80, "upgrade": {"exotic": "exo_lard_pump_2", "gain": 0.51, "quip": "Keeps warm for up to eight hours."},
	},
	{
		"id": "slow_cooker_lard", "product": "Sunday Roast", "arch": "Miser",
		"tagline": "Low and slow. Mostly slow for them.",
		"pitch": "Lard and Napalm, a wide bloom and every fifth drop on the house. Stacks pile up on everything outside the cone. The Sewer Delta's favorite recipe.",
		"how": [
			"Slow Cooker set: +25% burn duration and idle tanks regen 1.5 units/s, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 10th unit applies 2 stacks, outside the cone they deal +25% more, and all fuels deal +57%.",
			"Feeding Frenzy keystone: every kill adds +10% to all your stacks, an elite counting five, up to +250%. Stop killing for 2 s and it drains.",
			"Rendered Lard runs cool and sticks to flesh. With it, Napalm for long burns. Home: the Sewer Delta.",
			"Gusher line (+35% flow) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Coarse Mesh (one unit in five free) and Vent Cowl (let go above half heat for a burst). Tanks: a Rack (+1 tank mount).",
		],
		"set": "slow_cooker", "dest": "sewer_delta", "fuels": ["fuel_lard", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "mesh", "shroud": "vent"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["recycling", "potent", "catalytic"],
		"lab": 25.64, "lab5": 29.76, "upgrade": {"exotic": "exo_napalm_chassis_3", "gain": 3.31, "quip": "Grandma's secret: more Napalm."},
		"mut": ["volatile"], "mut_gain": 1.09,
	},
	{
		"id": "frost_miser", "product": "Frost Miser", "arch": "Miser",
		"tagline": "Pennies per mutant. Ice in its veins.",
		"pitch": "Why burn money when you can burn mutants? Cool, cheap and patient, with a filter that doubles the bite of every drop.",
		"how": [
			"Glacier Works set: the gun cools 50% faster, burning mutants slow 30%, and with 4 pieces COLD START: every pause charges your next burst (+60% a second, up to +200%), and +40% stack damage.",
			"Double Distill keystone: every stack hits twice as hard, a multiplier over every stat and cap, for 1.25 fuel a unit and a little more heat.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh. Home: the Sewer Delta.",
			"Fan nozzle (a wide cone, +90% on every stack), Capillary line (fewer, meaner, cooler drops) and Stoker igniter (big targets take more the more they carry).",
			"Booster pump (+50% pressure) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "glacier", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "carousel", "pump": "booster", "igniter": "stoker", "filter": "mesh", "shroud": "vent"},
		"key": ["filter", "double_distill"], "aff": ["recycling", "sticky", "catalytic"],
		"lab": 25.44, "lab5": 27.74, "upgrade": {"exotic": "exo_lard_chassis_3", "gain": 0.70, "quip": "Still frosty, now with a bigger bite."},
		"mut": ["volatile"], "mut_gain": 1.11,
	},
	{
		"id": "glacier_ion", "product": "Ice Capacitor", "arch": "Miser",
		"tagline": "Cold. Collected. Crackling.",
		"pitch": "Ion Gel on ice: a wide cone, a cool head, a tank that refills while it fires and a distill that doubles the bite. Reactor Row's shields don't stand a chance.",
		"how": [
			"Glacier Works set: the gun cools 50% faster, burning mutants slow 30%, and with 4 pieces COLD START: every pause charges your next burst (+60% a second, up to +200%), and +40% stack damage.",
			"Reaction Chamber keystone: fuel reactions hit four times as hard. A little more heat, and a plain pump's pressure.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh. Home: Reactor Row.",
			"Bloom nozzle (twice the cone, +220% up close), Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Coarse Mesh (one unit in five free) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "glacier", "dest": "reactor_row", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "bloom", "chassis": "carousel", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "vent"},
		"key": ["pump", "reaction_chamber"], "aff": ["recycling", "potent", "pressurized"],
		"lab": 24.42, "lab5": 29.38, "upgrade": {"exotic": "exo_lard_chassis_3", "gain": 0.66, "quip": "Colder. Cracklier."},
		"mut": ["toxic"], "mut_gain": 0.29,
	},
	{
		"id": "glacier_thermite", "product": "Cold Forge", "arch": "Miser",
		"tagline": "Freezes the tank. Melts the armor.",
		"pitch": "Thermite strips the plating, the glacier slows everything down, and the warmer the grip the harder it hits. Built for the Tank Graveyard.",
		"how": [
			"Glacier Works set: the gun cools 50% faster, burning mutants slow 30%, and with 4 pieces COLD START: every pause charges your next burst (+60% a second, up to +200%), and +40% stack damage.",
			"Feeding Frenzy keystone: every kill adds +10% to all your stacks, an elite counting five, up to +250%. Stop killing for 2 s and it drains.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh. Home: the Tank Graveyard.",
			"Capillary line (fewer, meaner, cooler drops) and Smoulder igniter (burns last 60% longer).",
			"Booster pump (+50% pressure), Distiller filter (stack damage x1.5) and Insulated shroud (holds 60% more heat). Tanks: a Rack (+1 tank mount).",
		],
		"set": "glacier", "dest": "tank_graveyard", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["potent", "pressurized", "sticky"],
		"lab": 23.56, "lab5": 24.10, "upgrade": {"exotic": "exo_thermite_igniter_3", "gain": 0.24, "quip": "Now forged at absolute zero."},
		"mut": ["toxic"], "mut_gain": 0.36,
	},
	{
		"id": "bandolier_juggler", "product": "The Bandolier", "arch": "Juggler",
		"tagline": "Four fuels. Fastest draw in the wasteland.",
		"pitch": "Four tanks across your chest and a hand that never stops. Swap twice in a second and the second swap is instant and pays you back. There's a fuel for everything out there.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), +50% stack damage for 3 s after a swap, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, and each stack lands at 60%.",
			"Thermite Slurry eats armor: double damage on plating. With it, Lard for flesh, Ion Gel for shields and Napalm for long burns. Home: the Smokehouse Outskirts.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+55% on every stack, shorter burns).",
			"Accumulator pump (a strong first three seconds), Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst).",
		],
		"set": "bandolier", "dest": "outskirts", "fuels": ["fuel_thermite", "fuel_lard", "fuel_ion", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "accumulator", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["chassis", "gatling_drum"], "aff": ["catalytic", "sticky", "cooled"],
		"lab": 28.11, "lab5": 30.29, "upgrade": {"exotic": "exo_thermite_igniter_3", "gain": 0.36, "quip": "Draws even faster. Holster sold separately."},
	},
	{
		"id": "moonshine_run_napalm", "product": "Bog Run", "arch": "Juggler",
		"tagline": "Runs on swamp and spite.",
		"pitch": "Napalm, Lard and Thermite on the run, a burst on every swap, and Flashpoint lands every burn the instant it hits. Closer is better.",
		"how": [
			"Moonshine Run set: tanks +25% capacity and swaps 25% faster, swapping fires +25% flow for 2 s, and with 4 pieces STILL HOT: every other unit also applies a stack of the fuel fired before it, and +30% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh and Thermite for armor. Home: the Smokehouse Outskirts.",
			"Bloom nozzle (twice the cone, +220% up close) and Gusher line (+35% flow).",
			"Accumulator pump (a strong first three seconds), Catalyst filter (+35% vs shields and armor) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "moonshine_run", "dest": "outskirts", "fuels": ["fuel_napalm", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["potent", "recycling", "sticky"],
		"lab": 27.55, "lab5": 29.33, "upgrade": {"exotic": "exo_napalm_chassis_3", "gain": 0.33, "quip": "Now runs on spite alone."},
	},
	{
		"id": "moonshine_run_lard", "product": "Three-Still Special", "arch": "Juggler",
		"tagline": "Three fuels, one trigger.",
		"pitch": "Lard, Thermite and Ion Gel on a carousel: every drop drags the last fuel along, and a fast swap fires a burst. The Food Court's busiest stall.",
		"how": [
			"Moonshine Run set: tanks +25% capacity and swaps 25% faster, swapping fires +25% flow for 2 s, and with 4 pieces STILL HOT: every other unit also applies a stack of the fuel fired before it, and +30% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Rendered Lard runs cool and sticks to flesh. With it, Thermite for armor and Ion Gel for shields. Home: the Food Court.",
			"Bloom nozzle (twice the cone, +220% up close) and Gusher line (+35% flow).",
			"Accumulator pump (a strong first three seconds), Catalyst filter (+35% vs shields and armor) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "moonshine_run", "dest": "food_court", "fuels": ["fuel_lard", "fuel_thermite", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["igniter", "flashpoint"], "aff": ["sticky", "recycling", "potent"],
		"lab": 26.99, "lab5": 29.02, "upgrade": {},
	},
	{
		"id": "bandolier_ion", "product": "Static Bandolier", "arch": "Juggler",
		"tagline": "Quick draw, quicker shields-down.",
		"pitch": "Ion Gel first, Lard and Thermite behind it, and a swap within a second is free. Built for the Static Fields' quick draws.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), +50% stack damage for 3 s after a swap, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Ion Gel pops shields: more than double damage on them. With it, Lard for flesh and Thermite for armor. Home: the Static Fields.",
			"Bloom nozzle (twice the cone, +220% up close) and Gusher line (+35% flow).",
			"Accumulator pump (a strong first three seconds), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "bandolier", "dest": "static_fields", "fuels": ["fuel_ion", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["recycling", "pressurized", "potent"],
		"lab": 26.74, "lab5": 30.03, "upgrade": {"exotic": "exo_ion_filter_2", "gain": 1.22, "quip": "Quick-draw certified. Twice."},
	},
	{
		"id": "bandolier_napalm", "product": "Bog Bandolier", "arch": "Juggler",
		"tagline": "Quick draws from a sticky holster.",
		"pitch": "Napalm, Lard and Thermite in a quick-draw harness, and Feeding Frenzy pays for every kill. The Fungal Bog never saw it coming.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), +50% stack damage for 3 s after a swap, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant.",
			"Feeding Frenzy keystone: every kill adds +10% to all your stacks, an elite counting five, up to +250%. Stop killing for 2 s and it drains.",
			"Swamp Napalm burns longest of any fuel, and hardest on meat. With it, Lard for flesh and Thermite for armor. Home: the Fungal Bog.",
			"Capillary line (fewer, meaner, cooler drops) and Flash igniter (+55% on every stack, shorter burns).",
			"Accumulator pump (a strong first three seconds), Catalyst filter (+35% vs shields and armor) and Heatsink shroud (sheds heat 60% faster). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "bandolier", "dest": "fungal_bog", "fuels": ["fuel_napalm", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "carousel", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["nozzle", "feeding_frenzy"], "aff": ["pressurized", "potent", "sticky"],
		"lab": 26.37, "lab5": 27.69, "upgrade": {"exotic": "exo_napalm_filter_2", "gain": 1.28, "quip": "Holster now 40% stickier."},
	},
	{
		"id": "moonshine_run_fryer", "product": "Fryer Run", "arch": "Juggler",
		"tagline": "Every swap a fresh batch.",
		"pitch": "Fryer Oil, Lard and Napalm on a carousel: every drop drags the last fuel along. Comes back as fried cuts.",
		"how": [
			"Moonshine Run set: tanks +25% capacity and swaps 25% faster, swapping fires +25% flow for 2 s, and with 4 pieces STILL HOT: every other unit also applies a stack of the fuel fired before it, and +30% stack damage.",
			"Reaction Chamber keystone: fuel reactions hit four times as hard. A little more heat, and a plain pump's pressure.",
			"Fryer Oil's kills drop fried cuts, which sell for more. With it, Lard for flesh and Napalm for long burns. Home: the Flesh Farms.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Smoulder igniter (burns last 60% longer).",
			"Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "moonshine_run", "dest": "flesh_farms", "fuels": ["fuel_fryer", "fuel_lard", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "accumulator", "igniter": "smoulder", "filter": "catalyst", "shroud": "vent"},
		"key": ["pump", "reaction_chamber"], "aff": ["pressurized", "cooled", "catalytic"],
		"lab": 26.18, "lab5": 27.51, "upgrade": {"exotic": "exo_napalm_igniter_3", "gain": 0.31, "quip": "Now with a drive-through window."},
		"mut": ["spread"], "mut_gain": 0.54,
	},
	{
		"id": "moonshine_juggler", "product": "Moonshine Run Express", "arch": "Juggler",
		"tagline": "Three stills. One trigger. No speed limit.",
		"pitch": "Swap fast and every drop drags the last fuel along with it. Hooch hits hard, Lard handles flesh and Thermite handles plating.",
		"how": [
			"Moonshine Run set: tanks +25% capacity and swaps 25% faster, swapping fires +25% flow for 2 s, and with 4 pieces STILL HOT: every other unit also applies a stack of the fuel fired before it, and +30% stack damage.",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
			"Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short. With it, Lard for flesh and Thermite for armor. Home: the Smokehouse Outskirts.",
			"Fan nozzle (a wide cone, +90% on every stack) and Gusher line (+35% flow).",
			"Booster pump (+50% pressure), Catalyst filter (+35% vs shields and armor) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "moonshine_run", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "booster", "igniter": "flash", "filter": "catalyst", "shroud": "vent"},
		"key": ["igniter", "flashpoint"], "aff": ["recycling", "sticky", "potent"],
		"lab": 26.07, "lab5": 27.63, "upgrade": {},
	},
	{
		"id": "bandolier_lard", "product": "Lardolier", "arch": "Juggler",
		"tagline": "The fastest draw in the marsh.",
		"pitch": "Lard, Napalm and Thermite across your chest, a swap within a second for free, and a bloom that cooks everything close. It's mostly Lard, and it's very good.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), +50% stack damage for 3 s after a swap, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant.",
			"Reaction Chamber keystone: fuel reactions hit four times as hard. A little more heat, and a plain pump's pressure.",
			"Rendered Lard runs cool and sticks to flesh. With it, Napalm for long burns and Thermite for armor. Home: the Bloat Marsh.",
			"Bloom nozzle (twice the cone, +220% up close), Gusher line (+35% flow) and Flash igniter (+55% on every stack, shorter burns).",
			"Distiller filter (stack damage x1.5) and Vent Cowl (let go above half heat for a burst). Tanks: a Carousel (0.1 s swaps that hit 20% harder right after).",
		],
		"set": "bandolier", "dest": "bloat_marsh", "fuels": ["fuel_lard", "fuel_napalm", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "carousel", "pump": "accumulator", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["pump", "reaction_chamber"], "aff": ["sticky", "cooled", "catalytic"],
		"lab": 24.40, "lab5": 29.64, "upgrade": {"exotic": "exo_napalm_igniter_3", "gain": 0.81, "quip": "Now 10% more Lard. Somehow."},
		"mut": ["volatile"], "mut_gain": 1.48,
	},
]


static func all() -> Array:
	return ADS


## v0.9.24: the twenty ads of the five retired sets, each to the surviving set's ad with the same (or the
## nearest) signature fuel, so an old save's orders and loadouts keep a build.
const RETIRED_ADS := {
	"pit_boss_ring": "grease_bomber", "pit_boss_ion": "grease_napalm", "pit_boss_napalm": "grease_napalm", "pit_boss_fryer": "grease_fryer",
	"steeple_rad": "meltdown_sniper", "steeple_hooch": "meltdown_lard", "steeple_marksman": "meltdown_napalm", "steeple_ion": "meltdown_ion",
	"foundry_hooch": "boiler_room_lard", "foundry_fryer": "boiler_room_fryer", "foundry_furnace": "boiler_furnace", "foundry_rad": "boiler_room_rad",
	"thrift_shop_napalm": "slow_cooker_ion", "thrift_shop_hooch": "slow_cooker_fryer", "thrift_shop_rad": "slow_cooker", "thrift_miser": "slow_cooker_lard",
	"cocktail_juggler": "moonshine_juggler", "cocktail_hour_hooch": "moonshine_run_lard", "cocktail_hour_fryer": "moonshine_run_fryer", "cocktail_hour_thermite": "moonshine_run_napalm"}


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
