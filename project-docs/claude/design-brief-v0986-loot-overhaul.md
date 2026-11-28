# Design brief: parts are built, materials are hunted (the loot acquisition overhaul)

Written 22 November 2026, at v0.9.86, from the note on H5 of the Issues Survey. **Nothing here is built.** This brief sets out the proposal and its open choices; the survey "Loot Overhaul Survey" (`survey/loot0986`) asks them; the build follows the answers.

The note, in full: "The Loot filters and the rest are just too convoluted. We need to investigate a different loot acquisition system. The items would all remain the same but instead we would have enemies only drop materials which would be crafting materials for the different items, like how Monster Hunter works. There is little reason to go to specific maps at this stage."

## 1. What the logs say

- **One place.** Of 217 logged runs on the v0.9.81 to v0.9.83 truck, 184 were at Sewer Delta. Junk Bazaar had 11, Food Court 10, Rust Flats 7, the other twelve places 1 or 2 each.
- **Nearly every part is thrown away.** 9,493 parts dropped in the nine-hour session; the loot filter scrapped 4,533 and the stash-full rule 5,382. The v0.9.83 session dropped 28,137.
- **A lot of the game exists to throw them away.** The loot filter and its rules, ONLY UPGRADES, the stash cap and its trim, SCRAP SHOWN, LOCK SHOWN and UNLOCK SHOWN, orders as keep lists, six parts a kill, one copy of each piece, the drop queue and its frame budget, the drop feed.
- **Materials are already most of it.** 29% of the truck's income is materials sold past the cap (4,950 each). Parts that get scrapped become materials anyway.

## 2. How each thing is got today

| Thing | Today |
|---|---|
| Lane parts, T1 to T4 | Drops; or built at the Workbench for Sprinkles and the slot's common material (6, 15, 35, 80) |
| Lane parts, T5 | Built (180 of the slot's material) or raised at Refine |
| Set pieces | 5% of drops at the set's home; or a blueprint bought with the faction's favor, then built |
| Keystones | Drops only: 0.15% to 0.4% from threat 15, and boss hoards |
| Exotics | Built: the faction's blueprint (reputation and favor) and the exotic material from its one place |
| Quality and affixes | Rolled on the drop or the build; Refine raises quality, rerolls and optimizes |
| Greater rolls | Drops only |
| Mutations, temper, tier, the half step, lane | Refine (Chemicals, Sprinkles, materials) |

Exotics already work the way the note asks. The proposal makes everything else work like exotics.

## 3. The proposal

1. **Mutants drop no parts.** They drop materials: Scrap, Bits and Chemicals as now, and named materials that say where they came from.
2. **Every part is built** at the Workbench from a recipe. The items, their tiers, qualities, affixes, sets, keystones and exotics stay as they are.
3. **A named material comes from one kind of mutant, one place or one boss**, so a recipe is a reason to go somewhere.
4. **The stash holds only what you built.** The loot filter, the trim and the rest of section 1's list go.
5. **The 8-Ball reads a build as a bill of materials** and flies where the scarcest missing material drops.

## 4. The materials (three sizes to choose from)

| Family | Dropped by | Few (about 20) | Medium (about 36) | Many (about 65) |
|---|---|---|---|---|
| Commons | every mutant | 3 | 3 | 3 |
| Mutant materials | each of the five kinds (Creeper, Drudge, Leaker, Platehide, Behemoth) | 5 | 5 | 15 (three grades by depth) |
| Place materials | elites at that place | 4 (one a theme) | 16 (one a place) | 16 |
| Boss trophies | that place's boss | 1 | 4 (one a theme) | 16 (one a boss) |
| Exotic materials | as now | 7 | 7 | 7 |
| Rare | deep threat and bosses | 0 | 1 | about 8 |

**Recommended: medium.** Sixteen place materials are what make sixteen places matter; trophies by theme keep the boss hunt from being sixteen separate grinds. Ten of the 36 exist today.

## 5. The recipes (recommended shape; amounts are set later with the unattended career)

| To build | It takes |
|---|---|
| Lane part, T1 and T2 | Sprinkles and the slot's common, as now |
| Lane part, T3 to T5 | The same, and a mutant material (which one is a survey question: by lane, by slot or by tier) |
| Set piece | Commons and the material of the set's home; at T5 a boss trophy too |
| Keystone | Boss trophies of its theme and the rare material |
| Exotic | As now |
| Greater roll | The rare material, set into one affix of a part you own (the One Build survey's "made movable") |
| Boss mark | A trophy, set into one part (One Build survey; could wait) |
| Quality, affixes, mutation, temper, tier | Refine as now; whether any of these should ask for named materials is in the survey |

**The roll.** Two honest ways to build: the part comes out as today (quality in the bench's band, affixes rolled, Refine fixes it), or you choose everything and pay for exactly that. The first keeps Refine and changes least. The second is closer to Monster Hunter and makes materials the only cost. Recommended: the first.

## 6. Why go to a place

Each place would give five things, three of them its own:

| What | Whose |
|---|---|
| Its two common mutant kinds' materials | shared with other places that have those kinds |
| Its place material | its own |
| Its boss's trophy | its theme's (medium) or its own (many) |
| Its faction's favor and market | its own, as now |
| Its exotic material, where it has one | its own, as now |

The Map would show what each place drops and mark what MY BUILD still needs from it. The eighteen sets each have one home, so a build names one or two places for its set, one for its exotic and a theme for its keystone.

## 7. What goes away, and what stays

- **Goes:** part drops; the loot filter and every rule in it; ONLY UPGRADES; the stash cap and trim; SCRAP SHOWN; orders as keep lists; six parts a kill and its pay-out; the one-copy rule; the drop queue; the part lines in the drop feed; salvage tier and quality tables.
- **Stays:** the stash (small), locks, the hands and MY BUILD, the Showroom, the score, Refine, the Workbench, favor and reputation, exotic materials.
- **Changes:** an order becomes "build this"; the 8-Ball's plan names materials and places; the drop feed shows only the rare material, with a sound.

## 8. The economy

- **Caps.** Commons are capped by the Storage Shed and sold past it (29% of income). Named materials could be uncapped, capped, or capped high. D2 of the Issues Survey (materials at the cap) is settled here.
- **Scrapping** a built part: what comes back is a survey question.
- **The crew.** Cats bring home 45% of today's materials. Whether they bring a place's named material too decides how much of the hunt is yours.
- **Trading up.** A poor-rate swap of one named material for another at the yard would stop a hard wall; it also weakens the reason to go to a place.

## 9. Old saves

Recommended: every part you own stays; nothing is taken. Spare parts can be scrapped into the new materials at a fair rate so the first hours after the change are not empty-handed.

## 10. Risks

- **The loot burst is gone.** A screen of drops was a reward, even if nearly all of it was scrapped. The rare material and a boss's trophy pile have to carry that.
- **A grind wall.** A recipe priced wrong is a wall the old drops never were. Amounts must be set from unattended careers, not guessed.
- **Bookkeeping.** 36 materials is more to read than three. The 8-Ball and a needs list on the Map have to do the reading.

## 11. Compartments (how it can be built)

1. Materials and drops: the new materials exist and drop; part drops switch off.
2. Recipes and the Workbench.
3. The 8-Ball's bill of materials and the Map's needs.
4. Taking out the loot filter, trim and the rest.
5. The rare material, greater rolls made movable, boss marks.

One release or several is a survey question. Until the answers are in, no more work goes into the loot filter, the stash trim or part drops. The score, balance and the fire do not depend on any of this.

## 12. What the survey asks (about 45 questions)

A the core (do parts drop at all; one switch or two); B the materials (size, grades, who drops them, depth); C the recipes (lane parts, sets, keystones, the roll, affixes, greater rolls, boss marks, Refine); D places (what is exclusive, the Map, rotating bounties); E the 8-Ball and the hands; F what goes away (filter, stash, scrapping, the feed); G the economy (caps, overflow income, cats, trading up, pace); H old saves, the order of the build, and two smaller items left from the reports (keystone before exotic in a plan; the meat pile is asked in the balance survey instead).
