# The recipe table (for review before the loot overhaul is built)

22 November 2026, after v0.9.87. **Nothing here is released.** The first parts are built on a work branch and read every name and number from one table, so your answers change that table and not the work. You asked to read this before the build (E1 of the Follow-up Survey). It turns the answers to the Loot Overhaul Survey and the Follow-up Survey into names, numbers and recipes. The Recipe Survey (`survey/recipes0988`) asks the few things that are new here. The table is made by `tools/loot/recipes.py` from the game's own data, so the game will read the same numbers.

## The short of it

- **48 materials:** the 3 commons, 5 mutant materials, 16 place materials, 16 boss trophies, Black Ichor, and the 7 exotic materials.
- **One ratio everywhere, 1 : 3 : 9.** Every five threat levels a run brings 1 trophy, 3 of the place's material and about 9 mutant materials. A recipe that asks for all three asks in the same ratio.
- **A finished build** (five T5 set pieces, keystone, exotic, five marks, seven mutations) is 25 trophies, 135 place materials and about 420 mutant materials: about 12 runs from threat 20 to 35 by this first setting.
- **It sends you to three or four places:** the set's home, the exotic material's place, a place of the keystone's theme, and the places of the bosses whose marks you want.
- The amounts are a first setting. The unattended careers set the final ones.

## Changed since you first saw this page (22 November, late)

- **Every set piece is built from T1.** The first version had a "lowest tier" for each set (T1 to T3). That was the tier a set first dropped at; it never bound a piece. A finished build's home material is 105, where the page said 90 to 105.
- **A mutation is chosen, not rolled.** Each asks for its own material, so you pick the mutation and pay for it. The survey asks you to confirm.
- **Lane blueprints.** Today a lane is learned by scrapping a dropped part of it. With no drops, the 14 lanes a truck does not start with need another way in. The survey asks.

## Two things I had wrong

1. **The first boss.** The balance report said the first boss comes at threat 20, and B5 of the Loot Overhaul Survey asked whether it should stay there. Bosses come every five levels from threat 5. The lab's flights start at threat 20, so the first boss they meet is at 25, and I wrote the lab's number as the game's. You chose to leave the first boss where it is; I read that as threat 5, which means trophies come from the first run. The survey asks.
2. **Flashpoint.** In the Follow-up Survey I said the game tells you nowhere that some mutations do nothing with Flashpoint. Flashpoint's own text says Spreading and Toxic do nothing. It does not name the other five. You chose that Toxic works on a flash kill; its cloud then leaves fuel burning on a Flashpoint build, which Flashpoint's text said never happens. The text is changed to match. The survey asks you to confirm it for Toxic.

**And one thing found.** Grease Fire's three- and four-piece bonuses splash stacks on "burning kills". Both Grease Fire builds in the Showroom wear Flashpoint, whose kills are not burning kills. By the same rule that silenced the mutations, the set's own bonuses have been doing nothing on those two builds. That has not been flown on its own. The survey asks.

## 1. The materials (48 kinds)

| Family | Kinds | Dropped by |
|---|---|---|
| Commons | 3 | every mutant, as now (Scrap, Bits, Chemicals) |
| Mutant materials | 5 | that kind of mutant, anywhere, at any depth |
| Place materials | 16 | elites at that place |
| Boss trophies | 16 | that place's boss |
| Black Ichor | 1 | bosses, now and then |
| Exotic materials | 7 | as now |

**Mutant materials.** A bigger mutant drops its material more often, so the five come out about even where no kind is favoured.

| Mutant | Material | Drops one time in | Favoured at |
|---|---|---|---|
| Creeper | Creeper Sinew | 20 | The Junk Bazaar, The Food Court, Scrap Mountain, The Neon Strip, Sewer Delta |
| Drudge | Drudge Knuckle | 20 | Dead Drive-In, The Flesh Farms, Fungal Bog |
| Leaker | Leaker Gland | 15 | Dead Drive-In, Smelter Pits, Glow Crater, Reactor Row, The Neon Strip, Static Fields, Fungal Bog |
| Platehide | Platehide Scute | 15 | The Junk Bazaar, Rust Flats, Scrap Mountain, Tank Graveyard, Smelter Pits, Reactor Row, Bloat Marsh |
| Behemoth | Behemoth Tusk | 5 | The Food Court, Tank Graveyard, Static Fields, Sewer Delta, The Flesh Farms, Bloat Marsh |

**Places, their material and their boss's trophy.**

| Place | Theme | Material (elites) | Boss | Trophy |
|---|---|---|---|---|
| Smokehouse Outskirts | Balanced | Smokehouse Ash | Old Gristle | Gristle's Jawbone |
| The Junk Bazaar | Balanced | Bazaar Trinket | The Haggler King | The King's Purse |
| Dead Drive-In | Balanced | Scorched Reel | The Double Feature | The Second Head |
| The Food Court | Balanced | Mall Token | The All-You-Can-Eat | The Bottomless Stomach |
| Rust Flats | Armor | Baron's Rivet | The Rust Colossus | Colossus Rivet |
| Scrap Mountain | Armor | Prayer Gear | The Scrapheap Titan | Titan Bolt |
| Tank Graveyard | Armor | Tread Link | The Iron Hog | The Hog's Snout Plate |
| Smelter Pits | Armor | Pit Clinker | The Slag Golem | Golem Core |
| Glow Crater | Shield | Crater Glass | The Glowing One | The Glowing Femur |
| Reactor Row | Shield | Reactor Rod | The Choirmaster | The Choirmaster's Baton |
| The Neon Strip | Shield | Neon Tube | The Bouncer | The Velvet Rope |
| Static Fields | Shield | Fulgurite | The Storm Caller | The Storm Rod |
| Sewer Delta | Health | Sewer Pearl | The Bloated Matriarch | The Matriarch's Crown |
| The Flesh Farms | Health | Rancher's Brand | The Prize Steer | The Prize Ribbon |
| Fungal Bog | Health | Bog Cap | The Sporemother | The Mother Spore |
| Bloat Marsh | Health | Bloat Bladder | The Big Bloat | The Bloat Cork |

## 2. What a run drops

- **No parts drop**, from anything.
- **Every five threat levels: 1 trophy, 3 of the place's material, about 9 mutant materials.**
  - The trophy is the boss. A boss comes every five levels (5, 10, 15 and on).
  - The place's material: the next elite killed carries one, three times in every five levels.
  - Mutant materials: each kill has the chance in the table above. In a run's first fifteen levels, with fewer mutants, it is about 5 rather than 9 (my estimate from the lab's kill counts).
- **Depth gives more.** From threat 30 every one of these drops is two; from threat 40, three.
- **Black Ichor:** a boss drops one, one time in four; from threat 30 one time in two; from threat 40 every time.
- Scrap, Bits and Chemicals drop as now. Exotic materials as now.

| A run | Trophies | Place material | Mutant materials |
|---|---|---|---|
| From 0 to threat 15 | 3 | 9 | 15 |
| From 20 to threat 30 | 3 | 6 | 18 |
| From 20 to threat 35 | 5 | 12 | 36 |
| From 20 to threat 45 | 11 | 27 | 81 |

## 3. The recipes

A part is built at T1 and raised one tier at a time (the Workbench can do several steps at once, for every step's price). Each step asks that tier's recipe and uses up the part, which keeps its quality, affixes, mutation, temper and mark. Refine no longer raises a tier. Scrapping a built part gives back half of everything that went into it.

**The slot decides the common and the mutant material.**

| Slot | Common | Mutant material |
|---|---|---|
| Line | Bits | Creeper Sinew |
| Nozzle | Bits | Drudge Knuckle |
| Chassis | Scrap | Behemoth Tusk |
| Pump | Scrap | Leaker Gland |
| Igniter | Chemicals | Drudge Knuckle |
| Filter | Chemicals | Creeper Sinew |
| Shroud | Scrap | Platehide Scute |

**Each step.** Sprinkles as now. A set piece also needs its blueprint, bought with favor as now.

| Tier | Common | Lane part | Set piece |
|---|---|---|---|
| T1 | 6 | nothing more | 1 place |
| T2 | 15 | nothing more | 2 place |
| T3 | 35 | 3 mutant | 3 place, 9 mutant |
| T4 | 80 | 6 mutant | 6 place, 18 mutant |
| T5 | 180 | 9 mutant | 3 trophies, 9 place, 27 mutant |

"Place" is the material of the set's home, "trophies" its home's boss's, "mutant" the slot's.

**The rest.**

| To make | It takes |
|---|---|
| A keystone | 5 trophies from bosses of its theme (any mix), 15 place materials from that theme's places (any mix), 45 of its slot's mutant material, 1 Black Ichor |
| An exotic | as now: the faction's blueprint and the exotic material |
| A boss's mark, set into one part | 1 of that boss's trophy, 3 of its place's material, 9 of the part's slot's mutant material |
| A mutation | 9 of its mutant material (below), and Chemicals as now |
| A greater roll, set into one affix | 1 Black Ichor |
| Quality, affixes, temper, lane, the half step | Refine, as now |

**Keystones by theme.**

| Theme | Keystones | Its four bosses |
|---|---|---|
| Balanced | Double Distill, Gatling Drum | Old Gristle, The Haggler King, The Double Feature, The All-You-Can-Eat |
| Armor | Can Opener, Fever Grip | The Rust Colossus, The Scrapheap Titan, The Iron Hog, The Slag Golem |
| Shield | Flashpoint, Reaction Chamber | The Glowing One, The Choirmaster, The Bouncer, The Storm Caller |
| Health | Feeding Frenzy | The Bloated Matriarch, The Prize Steer, The Sporemother, The Big Bloat |

**A boss's mark** goes on a lane part or a set piece, one a part; a second mark on a part replaces the first, and the same boss's mark counts once in a kit.

| The boss's theme | Its mark |
|---|---|
| Balanced | +4% against all three |
| Armor | +10% against armor |
| Shield | +10% against shields |
| Health | +10% against health |

**Mutations.**

| Material | Mutations |
|---|---|
| Creeper Sinew | Opportunist, Steady Aim, Deadeye |
| Drudge Knuckle | Dregs, Primed, Pent-Up |
| Leaker Gland | Toxic, Volatile, Spreading, Chilling |
| Platehide Scute | Anvil, Marked, Backfire |
| Behemoth Tusk | Culling, Overkill, Fixated |

## 4. The sets and where they send you

| Set | Home | Material | Trophy at T5 |
|---|---|---|---|
| Bandolier | Scrap Mountain | Prayer Gear | Titan Bolt |
| Boiler Room | Smelter Pits | Pit Clinker | Golem Core |
| Deep Fryer | The Flesh Farms | Rancher's Brand | The Prize Ribbon |
| Glacier Works | Sewer Delta | Sewer Pearl | The Matriarch's Crown |
| Grease Fire | Smokehouse Outskirts | Smokehouse Ash | Gristle's Jawbone |
| Hellmouth | The Neon Strip * | Neon Tube | The Velvet Rope |
| Hot Plate | Smelter Pits | Pit Clinker | Golem Core |
| Last Call | Dead Drive-In | Scorched Reel | The Second Head |
| Meltdown | Reactor Row | Reactor Rod | The Choirmaster's Baton |
| Moonshine Run | Dead Drive-In | Scorched Reel | The Second Head |
| Nutcracker | Tank Graveyard | Tread Link | The Hog's Snout Plate |
| Oven Mitts | Rust Flats | Baron's Rivet | Colossus Rivet |
| Potluck | Bloat Marsh | Bloat Bladder | The Bloat Cork |
| Slow Cooker | Fungal Bog | Bog Cap | The Mother Spore |
| Tesla Coilworks | Glow Crater | Crater Glass | The Glowing Femur |
| Test Kitchen | The Food Court | Mall Token | The Bottomless Stomach |
| Walk-In Freezer | Static Fields | Fulgurite | The Storm Rod |
| Whole Hog | The Flesh Farms | Rancher's Brand | The Prize Ribbon |

\* Hellmouth has no home today. This gives it one.

## 5. What a finished build costs

Five set pieces at T5, a keystone, an exotic, a mark on each of the five set pieces, a mutation on all seven parts. Quality, affixes and temper are Refine's, as now, and are not counted.

| For | Trophies | Place materials | Mutant materials |
|---|---|---|---|
| The five set pieces, T1 to T5 | 15 (the home's boss) | 105 (the home's) | 270 |
| The keystone | 5 (its theme's bosses) | 15 (its theme's places) | 45 |
| Five marks | 5 (the bosses marked) | 15 (their places) | 45 |
| Seven mutations | | | 63 |

- In all: **25 trophies, 135 place materials, 423 mutant materials**, and one Black Ichor.
- A run from threat 20 to 35 brings 5 trophies, 12 place materials and 36 mutant materials. So that build is about **12 such runs**, split over its places. The trophies are in hand after 5.
- The first two tiers ask for no mutant material and the first four for no trophy, so nothing waits on a boss a new kit cannot beat.
- **These amounts are a first setting.** What a finished build takes in today's game has not been measured. The unattended careers measure both, and one number scales every amount until the two agree. That is reported before release.

## 6. Places levelled

You chose to level the places when the overhaul lands (A3 of the Balance Survey).

- **Measured:** the 36 Showroom builds hold about the same depth whatever the theme of their place (36.5 to 37.4 on six seeds), because each is flown where it was made for.
- **The difference is for a kit away from its place.** By the game's own measure (the mean of the three pools' growth) a Health place's mutants toughen 13.0% a level and the others 15.2% to 15.9%. That is why one kit holds deeper at Sewer Delta than anywhere else.
- **Proposed:** every theme toughens about 15.7% a level, and keeps its lean.

| Theme | Health / armor / shield a level, now | Proposed | Toughness a level, now | Proposed |
|---|---|---|---|---|
| Balanced | 17% / 17% / 17% | 17% / 17% / 17% | 15.7 | 15.7 |
| Armor | 12% / 28% / 10% | 12% / 29% / 11% | 15.2 | 15.7 |
| Shield | 18% / 10% / 24% | 18% / 10% / 24% | 15.9 | 15.9 |
| Health | 20% / 12% / 10% | 24% / 14% / 13% | 13.0 | 15.6 |

- By that measure a kit that holds threat 37 at a Health place today holds about 31 there. At an Armor place it holds about one level less. The others do not change.
- The Health places' builds will need looking at again after this. It is flown before it ships. The survey asks which way to level.

## 7. The crew

- **What a cat brings:** commons, meat and ingredients as now, and each hour of a trip 1 of the place's material and 3 mutant materials (the kinds that place has). No trophies and no Black Ichor: a cat fights no boss.
- Three cats out for eight hours bring 24 place materials and 72 mutant materials, about a sixth of a finished build.
- **Coats and traits that were about parts and crates:**

| Cat | Today | Proposed |
|---|---|---|
| Blue cat (hired) | set pieces twice as often | twice the place's material |
| Crimson cat (hired) | +50% crates | +50% mutant materials |
| Cyclops cat (hired) | +25% meat and crates | +25% meat and mutant materials |
| Cinder cat (hired) | keystones twice as often | one trip in four it brings the place's trophy |
| Scrounger (trait) | +50% crates | +50% place and mutant materials |
| A stray's gift of a part | a part | a pile of the parked place's material |
| A stray's salvage boost | more crates for a while | more place and mutant materials for a while |
| The Cinder cat's offer | a keystone, exotic material or a Malevolent part | five trophies of your choice, exotic material, or one Black Ichor |

- **How deep a cat holds.** Today 4 and 2 more for each level of Crew Training: 24 at the top, where kits hold 30 to 40. Proposed: 3 a level, 34 at the top. Brave goes from +2 to +3. The survey asks.

## 8. Old saves

- Every part you own stays as it is, with its tier, quality, affixes, mutation and temper. Keystones and exotics you own stay.
- A spare part scraps into half of what its recipe asks now, the same as a part you built. A stash full of old T4 and T5 parts will pay for a good share of your next build.
- Blueprints, favor, reputation and exotic materials are untouched.
- The loot filter's rules and orders' keep lists are dropped on load.

## 9. What does not change, and what goes

- **Stays:** every item, tier, quality, affix, set, keystone and exotic; Refine (all but raising a tier); the Workbench; favor and blueprints; the Showroom and the score; the stash, with no cap.
- **Goes:** part drops, the loot filter, ONLY UPGRADES, six parts a kill, the one-copy rule, stash-full scrapping, the drop queue, salvage crates and their tables.
- **The 8-Ball and the Map** as you answered: the Map marks what MY BUILD needs with a list beside it; the 8-Ball flies where the scarcest missing material drops and builds a piece the moment its materials are in.

## 10. What I need from you

The Recipe Survey asks: the first boss; the names; Hellmouth's home; which way to level the places; the crew; Toxic with Flashpoint; Grease Fire; lane blueprints; chosen mutations; and the balance items the lab has finished. After your yes the overhaul is built as one release with the balance work, careers are flown, and the hours are reported before it ships.
