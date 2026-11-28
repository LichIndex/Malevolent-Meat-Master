# Loot overhaul brief: outline (notes to self, written 22 Nov while the score lab ran)

User's words (H5): items all stay the same; enemies drop only crafting materials for the items, like Monster Hunter;
little reason to go to specific maps now; super detailed follow-up survey welcome; compartmentalize from current work.

Facts gathered (v0.9.85):
- Runs by place on the v0.9.81-83 truck: sewer_delta 184 of 217, junk_bazaar 11, food_court 10, rust_flats 7, others 1-2.
- 9,493 drops in the 9-hour session; filter scrapped 4,533; stash-full rule scrapped 5,382. v0.9.83: 28,137 drops.
- Income: meat 38%, materials sold past the cap 29%, cats 25%, hatch 9%. Mats cap 4,950; "capped" 14.8M scrap, 27.7M bits, 14.0M chem lost/sold.
- Today's acquisition: drops (salvage T1-T4; 5% set pieces; keystones 0.15-0.4% from threat 15, boss hoards); craft lane parts T1-T5
  (Sprinkles + slot material 6/15/35/80/180; scrap = chassis/pump/shroud, bits = line/nozzle, chem = igniter/filter); set blueprints for favor;
  exotics = faction blueprint (rep level + favor) + exotic material (one place each, from threat 10); Refine buys tier, half-step, quality,
  lane, affix reroll, optimize, mutate (Chemicals), temper. Only drops give: keystones, greater rolls.
- 16 places, 4 themes (growth), 2 common mutant types each of 5 (Creeper/drumettes, Drudge/shank, Leaker/belly, Platehide/ribs, Behemoth/brisket),
  15 factions (favor, rep rewards), each set one home, each still blueprint one place, each exotic material one place, a boss per map every 5 levels from 20.
- 18 sets, 7 keystones, 16 mutations (lab v0.9.86: only fixated, chill, marked, spread, dregs are worth anything on finished builds), 8 affixes, 7 fuels.
- One Build survey E answers (on hold, fold in): greater roll made movable; a boss's mark (each boss its own, set into one part); fewer parts more
  materials; a drop worth stopping for about one a run, from deep threat and bosses; feed shows only what is worth a look, with a sound.
- Reports: keystone step sits before exotic step in an order's plan (fix in overhaul); meat pile options (5) need a survey question.

Brief sections: 1 what the logs show; 2 what exists today (table: thing, how you get it now); 3 the proposal (materials-only);
4 material families (common, mutant, place, boss trophy, depth grade, exotic, rare); 5 recipes (lane part, set piece, keystone, exotic,
quality, affix, mutation, temper, greater roll, boss mark); 6 why go to a map; 7 what goes away (loot filter, stash dump, trim, orders as
keep lists, six-parts cap, one-copy rule, featured slot, scrapping economy); 8 the 8-Ball (bill of materials, where it drops); 9 the rare drop;
10 economy (caps, overflow income 29%, sinks); 11 old saves; 12 crafting: deterministic or rolled; 13 crew cats, Salvage Yard; 14 UI (materials
tab, needs tracker, map shows drops); 15 build order / compartments; 16 questions for the survey (about 40).

## Design thoughts (22 Nov, 11:25)
Title idea: "Parts are built, materials are hunted".
Material families to offer: (1) common 3 as now; (2) mutant parts, one per mutant kind (Creeper, Drudge, Leaker, Platehide, Behemoth), maybe in
grades by threat band (T1 0+, T2 6+, T3 12+, T4 16+, T5 24+); (3) place material, one per place (16), from elites there, for the set whose home
it is; (4) boss trophy per map boss (16) for keystones, T5 set pieces, temper, boss marks; (5) exotic materials (7, unchanged); (6) rare:
perfect core (greater roll, set into an affix), mutation catalysts, Malevolent ichor from threat 21+.
Sizes to offer in the survey: few (~12), medium (~30), many (~60). Recommend medium with the 8-Ball and a needs tracker doing the bookkeeping.
Recipes: lane part = Sprinkles + slot's common + (T3 up) a mutant part; set piece = home place material (+ boss trophy at T5); keystone = boss
trophies + rare; exotic as now; quality: Malevolent needs an Infested-depth material; affix: pick it and pay its material, or keep reroll; mutation:
a catalyst each; temper: trophies; greater roll and boss mark: rare materials applied directly (no part to scrap onto).
Crafting: deterministic (pick everything, pay) vs rolled then refined (as now, only inputs change). Ask.
Map worth: two common mutants' parts + place material + boss trophy + favor + exotic material/still. Map tab shows what each place drops and what
MY BUILD still needs from it. 8-Ball: build = bill of materials; next missing material -> where it drops -> go.
Goes away: part drops, loot filter (all rules/UI), stash cap/trim/SCRAP SHOWN/LOCK SHOWN (mostly), orders as keep lists, featured slot, six parts
a kill, one copy rule, salvage quality/tier tables, scrapping loop. Stash = parts you built.
Economy: caps per material, overflow income (29% now), Salvage Yard, cats bring the place's materials (cats give 45% of mats now).
Old saves: keep parts; spare parts scrap into new materials. Build in compartments: drops+materials; recipes+craft UI; 8-Ball planning+Map needs;
remove filter machinery; rare drops. Risk: loses the loot-explosion feel; rare drops keep some.
Also ask in that survey or the balance one: meat pile options (leave / smoker keeps going in a run / chef stops saucing / sell wholesale /
bigger smoker); keystone step before exotic.
loot survey: slug bb516dbe-d845-4eb5-8f92-511fc7f015ca doc survey/loot0986 url https://claude.ai/artifact/Q8b8X2kuhFrNQJ8EPPT9tm ; brief claude/design-brief-v0986-loot-overhaul.md (published 22 Nov 11:45)
balance survey: slug 28de6f8a-69c3-44df-8701-de38acac56f2 doc survey/balance0987 url https://claude.ai/artifact/63hyqxXsftqUmmNysjUdFX ; report claude/balance-report-v0987.md (published 22 Nov 15:14)
follow-up survey: slug 613de968-b460-440c-a2d0-a798d31e3c95 doc survey/follow0988 url https://claude.ai/artifact/D1TN9udapkqfZnJvdtLug8 (published 22 Nov 16:02); decisions doc claude/design-decisions-v0987-balance-and-loot-surveys.md
recipe survey: slug a7b4e239-a509-420d-8d27-782ef482cade doc survey/recipes0988 url https://claude.ai/artifact/Mi8VRcPAmxAEsgDSEkhyfK (published 22 Nov 20:05); page claude/recipe-table-v0988-loot-overhaul.md (copy /home/claude/notes/recipe_table_v0988.md); builder /home/claude/survey_recipes0988/build.py; generator tools/loot/recipes.py (+ dev/recipe_dump)
follow-up answers: claude/design-decisions-v0988-follow-up-survey.md (E2: balance ships WITH the overhaul; E1: recipe page + survey first)
