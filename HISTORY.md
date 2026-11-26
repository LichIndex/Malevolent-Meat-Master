# Malevolent Meat Master: release history

Every release before the ten in README.md, newest first.

## What's new in v0.9.89 (what MY BUILD needs)

The Next Steps Survey, the first of its three parts (E1): what goes, and the screens. The careers and the
amounts (C1), and the score's refit, come next. **Balance:** the Swamp Napalm blueprint moves to threat 3,
and Whole Hog's fourth bonus changes (below). Nothing else in the fight changes.

### What went (A1 to A3, C3)

- **The loot filter and its kin** are out of the menus, the rules, the code and the guide: the filter's rules
  and ready-made filters, the 8-BALL tab's LOOT FILTERS page, the LOOT FILTER row on the Loadout tab, FAILS
  LOOT FILTER, NO ORDER WANTS and FOUND, NOT CRAFTED among the stash's filters, the coloured marks, SCRAP WHAT
  NO ORDER WANTS, the stash limit and its stop, the targeted-loot pick, A PART HUNT, the six-parts-a-kill
  numbers and the drop chances. About 4,300 lines went.
- **SCRAP SHOWN, LOCK SHOWN and UNLOCK SHOWN stay**, with the stash's filters, FIND and MORE.
- **An old save** loads with its filters, saved searches and marks dropped, and says so in one note. Every
  part stays.
- **CRAFT FOR THE ORDERS is gone as a switch**: the 8-Ball always builds for its builds. SPRINKLES LIMIT and
  the switch for each kind of work stay (8-BALL > ORDERS).
- The 8-Ball no longer holds the truck, or raises a run's start, for "parts that drop past threat 21". That
  rule had been dead since rolls became something the hands buy.

### The screens (B1 to B5)

- **The line under the FIGHT button** (B1): where the 8-Ball flies next and what for, as
  `RUST FLATS · 12 BARON'S RIVET FOR THE OVEN MITTS FUEL LINE`. With the 8-Ball off it is where it would fly.
  The FIGHT button is 34 high (was 44) to make room.
- **The result screen** (B2): under MATERIALS, a line for each material MY BUILD's recipes ask for that the
  run brought, as `MY BUILD  BARON'S RIVET +9 (21 OF 98)`, and how many pieces can be built or raised now.
- **The Map** (B3): a green number on every place where something MY BUILD still lacks drops, with the list
  in the pin's tooltip. A place's own material and trophy count, and a theme's mix at every place of the
  theme. A mutant's material drops anywhere, so it marks no place: that is my choice, to keep the marks from
  lighting every pin.
- **CRAFT > KEYSTONES** (B4): a card for each of the seven, the one MY BUILD asks for first: what it does,
  its recipe with what the truck holds toward each line, and BUILD.
- **CRAFT > MATERIALS** (B5): every material (38 named, 7 exotic): how many the truck holds, where it drops,
  and which builds on the 8-Ball's list ask for it. ONLY WHAT MY BUILDS LACK shortens the list.

### The 8-Ball (C2)

- **MY BUILD first, then the next build down the list.** When MY BUILD is finished (every piece in, nothing
  left for the hands to raise, roll or buy), the runs go for the build below it and the hands build its
  pieces. When that one is whole it leaves the list and the one below takes its place. MY BUILD stays on the
  pig throughout. With no build below it, the 8-Ball farms where the meat pays, as before.

### Found on the way

- **Whole Hog's fourth bonus still brought parts home in v0.9.88** (a crate for every boss killed), against
  "no part drops". It now brings one more of the place's trophy for every boss killed. The survey did not ask
  this: say if you want something else there.
- **A new game's CRAFT tab stayed shut until run 12 or threat 8 in v0.9.88.** It waited for a salvaged part,
  and nothing drops one. It now opens at the first run that gets out. REFINE opens at threat 6, where tier 2
  opens, or at the first Mutated part.
- **The stash's condition search and saved views went with the filter editor.** They were built with its rule
  editor, and the survey did not ask about them. FIND and the MORE list cover most of what they did.
- **The Map's panel was cut off on the right** once a place offered a mutator: a heading that did not wrap
  pushed it 54 px past the tab's edge. Seen in v0.9.88; not checked further back. Fixed.
- **A build that names a mutation** sent the 8-Ball to the build's home for "a part with" it. A mutation is
  chosen and paid for now, so that step is the hands'; the runs go for its material.
- The while-you-were-away card counted parts kept and scrapped; it counts materials won and parts built.
- A new game showed the load notes of the save the game had opened with.
- Texts that still spoke of salvage: the CRAFT tab's notes, a set's card (it says what its pieces are built
  with), Hellmouth's blueprints (they come with the Glow Cult's top reputation; "find one piece" is gone), the
  first hour's hints.

### From the lab (D1, D2, D4): reports only, nothing changed in the game

The full report is in the project: `claude/reports-v0989-oven-mitts-hooch-walls`.

- **Oven Mitts (D1).** Both builds hold 47.4 (six seeds). The set is the lift: with two pieces or none they
  hold 28. Its third bonus, COOKED, makes a boss carrying the stacks miss 3 bites in 5. **One number would
  bring them to about 42: a boss misses 1 bite in 5** (41.6: Lard 40.7, Rad 42.4). Not applied: it waits for
  a yes.
- **Boiler Room Hooch (D2).** As it is: 29.8. The best kit found: the Redline pump exotic, Feeding Frenzy in
  place of Fever Grip, Lard beside the Hooch in place of Thermite, a Siphon pump and a Catalyst filter: 34.4.
  Not applied.
- **What kills a finished kit at its wall (D4).** Three answers, by build. Thirty of the 36 die to the crowd,
  not the boss: with no bosses at all they hold 0.1 higher. The four Napalm builds die to the threat-40 boss
  (no bosses: +7.6). Oven Mitts dies when the pile at the truck out-bites its healing (a bite every 3 s: it
  never dies). For the thirty no single change moved the wall far: mutants half as tough +1.4, a bite every
  3 s +1.1, no Infested mutators +2.2.

### Not done

- The unattended careers on v0.9.87 and on this build, and `RecipeDB.SCALE` set from them (C1): next.
- The score's refit on six seeds: after that.
- The Showroom's lab figures were not flown again: nothing in the fight changed but Whole Hog's fourth bonus,
  which adds no damage.

### Under the hood

- `LootRules` is `PartTests` (`scripts/data/part_tests.gd`): the part conditions the stash's MORE list still
  uses. `random_salvage` and its kin stay as part makers for tests and dev tools; nothing in a run calls them.
- `dev/compile_all.tscn` loads every script and counts the ones that fail. `dev/screens_shot.tscn` takes
  screenshots of the new screens (needs a display).
- `tools/balance/bal0989.py`: the lab flights behind the three reports. The lab's runs CSV has a `wall`
  column: the last 30 seconds of a flight.

### Tests

- `tests/v0989_test` (52 checks). Two tests went with what they tested (`v0930_test`, `v0946_test`); about
  forty others lost the sections that tested removed things. The suite's 127 tests pass.
- One check in `v084_test` failed two runs in five on this build: with the hands on, a rich truck's run start
  raises the worn parts, and what those raises rolled decided the check. The test now turns the hands off
  for it. I do not know how long it has been able to fail.
- The deep unattended run was run three times on this build. The first **failed**: one frame of 1,066 ms (the
  hands before run 5). The next two passed: 25 runs, deepest threat 38 and 39, the slowest frame 717 and 797
  ms, none of a second or more. That frame is three things in one: the 8-Ball's run start (160 to 330 ms),
  the kit for the run (70 to 170) and loading the field (140 to 360). I timed the 8-Ball's part and found
  nothing new in it slow; I did not find what made the first run's frame long. v0.9.88's was 715 ms, so the
  margin under a second is thin. The soak now prints the three parts of a slow frame.

## What's new in v0.9.88 (parts are built, materials are hunted)

Two things in one release, as the Follow-up Survey asked (E2): the loot overhaul, as far as it is built,
and the balance work from the Balance, Follow-up and Recipe surveys. **Balance changed a great deal here.**

### Parts are built, materials are hunted

- **No part drops any more**, from anything: mutants, elites, bosses, a cat's trip, a stray at the counter.
  Meat, Scrap, Bits, Chemicals, ingredients and exotic materials drop as before.
- **A run brings named materials** (38 kinds, `scripts/data/recipe_db.gd`):
  - each kind of mutant its own (Creeper Sinew, Drudge Knuckle, Leaker Gland, Platehide Scute, Behemoth Tusk):
    1 kill in 20, 20, 15, 15 and 5;
  - a place's elites that place's material (Sewer Pearl, Baron's Rivet and fourteen more): 0.6 a threat level,
    carried by the next elite you kill, so a run's count does not hang on luck;
  - a place's boss its trophy, every time (bosses come every 5 levels from threat 5);
  - any boss Black Ichor: 1 in 4, 1 in 2 from threat 30, always from threat 40.
  - From threat 30 every one of these drops in twos, from 40 in threes. They are banked like exotic
    materials (death loses the same share), with no cap. The result screen lists them (MATERIALS).
- **The Workbench builds every part.**
  - A lane part is built at T1 and raised a tier at a time: **BUILD T3 FROM THIS PART** (Refine; it was FORGE UP)
    uses the old part up and keeps its affixes, mutation, Temper and mark. T1 and T2 cost what they did; the
    steps to T3, T4 and T5 also ask 3, 6 and 9 of the slot's mutant material.
  - A set piece the same, from its set's home: T1 1 of the home's material, T2 2, T3 3 and 9 of the slot's
    mutant material, T4 6 and 18, T5 3 of the boss's trophy, 9 and 27. Favor still buys the blueprint.
  - **Keystones are built** (they only dropped): 5 trophies and 15 place materials of the keystone's theme,
    45 of its slot's mutant material and 1 Black Ichor.
  - **A mutation is chosen** from a list in Refine (it was a roll) and asks 9 of its mutant material.
  - **A boss's mark** (Refine, one a lane part or set piece): 1 trophy, 3 of the place's material, 9 mutant.
    +10% for the whole kit against that boss's theme's pool, or +4% against all three (Balanced).
  - **A greater roll** is set into one affix for 1 Black Ichor.
  - Scrapping gives back half of the named materials that went into a part. **Every lane can be built from
    the first day** (a lane was learned by scrapping a dropped part of it).
- **A build knows its bill of materials.** A Showroom ad's or MY BUILD's plan lists what it lacks, the
  scarcest first, and the 8-Ball flies where the first one drops. Its craft plan builds lane parts at T1,
  builds the keystone, raises owned parts a tier at a time and names its mutations.
- **The Map's place panel** shows what the place's elites and boss drop, what you hold of each, and what
  the builds on the 8-Ball's list need from there. The featured slot and the salvage lines are off it.
- **The cats bring materials.** (Recipe Survey C2, and "use your discretion" for the strays.)
  - A trip: each hour out 1 of the place's material and 3 mutant materials of the kinds that live there,
    twice that from threat 30. No parts. No trophies or Black Ichor, except a hired Cinder cat's trophies.
  - Hired coats: Blue twice the place's material; Crimson +50% mutant materials; Cyclops +25% meat and mutant
    materials; Cinder the place's trophy, about one every four hours out. Scrounger: +50% of both.
  - Cats hold deeper: 3 threat levels a level of Crew Training (34 at the top; it was 2 and 24). Brave +3.
  - Strays at the counter (weights in `WorldDB.CATS`): Persian Drudge Knuckle 15%; Tabby Platehide Scute 30%;
    Moss Leaker Gland 30%; Six-eyed Creeper Sinew 30%; Sphynx Behemoth Tusk 20%; Siamese the material of
    **the place set on the Map** 25%; Blue the same, double, 35%; Crimson the same, triple, 60%; Spirit that
    place's trophy 40%. A mutant gift is about 2 + best threat / 10, a place gift 1 + best threat / 30
    (half again for a high five of your own, as with every gift).
  - A SALVAGE boost is a **MATERIAL boost**: 2 more of the place's material on the next run you bring home.
  - The Cinder cat offers 5 of the trophy of the place set on the Map, exotic material, or 1 Black Ichor.
- **An old save:** every part stays and can be raised; every lane is known; the 8-Ball's CRAFT FOR THE ORDERS
  comes on once (with no drops an order never moves without it); a note says what changed.
- **Not built yet** (the survey that comes with this release asks about them):
  - the loot filter, ONLY UPGRADES, the drop queue, the stash cap and the featured slot's pick are still in
    the menus and the code with nothing left to do;
  - the FIGHT button does not yet name the material it flies for, and the run summary does not yet say how
    far a run's materials bring MY BUILD;
  - there is no list at the Workbench to build a keystone by hand. Three things build one: an order whose
    build wears it, CRAFT WHAT I CAN, and the 8-Ball's **A KEYSTONE** instruction, which now flies for what
    the keystone's recipe lacks and builds it. **A PART HUNT** has nothing to hunt and says so;
  - **the amounts are a first setting.** No unattended career has been flown with them, so how long a
    finished build takes is not measured (`RecipeDB.SCALE` is the one number that moves them all).
- The guide has a new section, **Starting out > Materials and recipes**, drawn from the game's own tables.
  Many older pages of the guide still describe salvage and the loot filter; that section says it overrules them.

### Balance (Balance Survey, Follow-up Survey, Recipe Survey)

Flown in the lab: the 36 Showroom builds as finished kits, six seeds each, from threat 20.

- **Bosses are even.** A boss is sized from the middle of its place's mutants whatever it is drawn as (one
  drawn as a Behemoth was 21 times one drawn as a Creeper). **A mutator lands three times at most.** One
  build over six seeds now spans 3.4 threat levels; it spanned 5.5.
- **Mutations.** Ten of the sixteen were worth nothing on a finished kit. Now each is worth about a third
  of a level (six seeds): Opportunist +90%, Overkill x6, Deadeye 20, Pent-Up +100% to +300%, Volatile 30%
  and 3%, Steady Aim 36, Primed +180%, Culling 30%, Toxic 7 a tick, Anvil 12. Backfire lands 5 seconds'
  worth of the gun's flow (+0.3). A stack a mutation lands is as strong as one you fire.
- **Flashpoint and kills.** A kill by a Flashpoint volley sets off Toxic, Volatile and Overkill (+0.4 to
  +0.7 on Flashpoint builds; they did nothing there), and Grease Fire's splash (flown: no gain, no loss).
  Flashpoint's text now names what does nothing with it.
- **Feeding Frenzy** sat a level under the plain Bloom nozzle it replaces. It now has Bloom's lines and
  holds its streak 6 s: +2.9 over that nozzle on its three builds.
- **The Jelly Sieve** was the runaway best (51.8). At 15% and +40% its build holds 42.9, under Oven Mitts.
- **Bandolier Thermite** held 29.5. Its new kit (Lance, Flashpoint, Rad and Lard, Bloom and Siphon lanes)
  holds 34.4 and is in the Showroom as Bandolier Lance.
- **The places are levelled** (Recipe Survey C1): Health places 24% / 14% / 13% a level (20 / 12 / 10),
  Armor 12 / 29 / 11 (12 / 28 / 10). Flown: finished Health builds hold 1.5 levels less (38.3 to 36.8),
  Armor builds 0.4 less. By theme now: Armor 37.7, Shield 37.7, Balanced 37.2, Health 36.8.
  - **It bites harder on an unfinished kit:** bare T5 kits at Health places hold 3.4 levels less than
    before on average (from none to 5; two seeds), 32.3 against about 34 for the other themes.
  - A starter kit holds about threat 3 at Sewer Delta (it held 4), one short of the Swamp Napalm still
    blueprint's threat. A T2 line and nozzle reach it.
- **The 36 finished kits now:** mean about 37.3, from 29.9 (Boiler Room Hooch) to 48.1 (Oven Mitts Rad).
  Oven Mitts Rad and Lard are ten levels over the middle; nothing was done about that here.
- **The Showroom's lab figures are flown again** under these rules (every build bare at T4 and T5, two
  seeds): T4 29.3 on average (it was 27.4), T5 33.7 (32.1).
- The chef waits for the smoker: while more sauced meat waits than the smoker gets through in an hour, the
  chef neither sauces nor brews.

### What I had wrong

- I said the first boss comes at threat 20. Bosses come from threat 5; the lab's flights start at 20.
- I said the game told you nowhere that some mutations do nothing with Flashpoint. Its text named two.
- The v0.9.87 balance report mislabelled the Last Call exotics: Last Call Rad wears Radiation Sickness
  (+2.0), Last Call Fryer wears Fried Stiff (+6.8); Dirty Bomb is on Test Kitchen Rad only (+0.1).
- I predicted that levelling would cost a finished Health kit about six levels. Flown, it costs 1.5:
  walls stop finished kits, not pools.

### Not done, and not tested

- **The score ("holds threat N") is not fitted again.** It is v0.9.87's fit, from before every change above.
  Read it as rough until it is refitted on six seeds.
- No unattended career with the new recipes (above). The deep soak ran with them: 25 runs from threat 35,
  1,000 parts and six builds, deepest threat 38, no part dropped, the slowest frame 715 ms (the hands before a
  run), none of a second or more.
- 128 tests pass. One check in `v0984_test` (the hands before a run, under 600 ms) read 1,100 ms when the suite
  ran four tests at once and 250 to 430 ms alone; it now takes the best of three starts.
- The lab's kits wear seven mutations; a mutation's worth is measured on top of that.

## What's new in v0.9.87 (radiance cascades)

F8 of the Issues Survey: the fire's light by radiance cascades proper (LIVE ULTRA). Nothing about damage,
range or the cone changes. And the score is fitted again, on six seeds.

- **How it works.** Near a spot, light from a few directions is enough, and spots must be close together;
  far from it, many directions are needed and spots can be far apart. So the light is kept in four
  cascades. The lowest has a probe every 4 pixels with 4 directions and looks 6 pixels out. Each one above
  has a quarter of the probes, four times the directions, and looks four times further: 16 directions to 30
  pixels, 64 to 126, 256 to 510. Every cascade is about the same size (640 x 360). They are worked out from the
  top down, and each ray that gets through its own stretch takes what lies beyond from the cascade above.
- **What changes on the screen:**
  - The light reaches 510 pixels and fades smoothly. It stopped at 240.
  - It is worked out every 4 pixels. It was every 8.
  - No grain. The twelve rays were turned by a random angle at each spot and then blurred to hide it; the
    cascades have nothing to hide, and that blur pass is gone.
  - A mutant's shadow has a soft edge and runs as far as the light does.
  - A mutant is lit like the ground it stands on (the two lowest cascades see out of a body). It was a
    darker spot.
  - Near the flame the light is a little lower than before and follows the flame's shape; further out it
    is higher. At 100 pixels from the flame it is level with the old light, at 200 about twice it.
- **Checked against a plain march.** The fire probe saves the scene the cascades trace and their result;
  `tools/fire/rc_check.py` marches 256 rays from every fourth probe through the same scene, half a cell at
  a time, by the same rules. The cascades' light is off by 6.5% (root mean square), correlation 0.9990,
  108% of the march's light in total (with half again as many steps along each ray: 4.4% and 104%; the
  game ships the fewer).
- **Cost.** The scene and the two near cascades are worked out every frame, the two far ones every other
  frame, turn about. With nothing burning for three seconds none are. On a software
  renderer LIVE ULTRA took about 16% longer a frame than with the old light (255 ms against 220; with no
  far light at all, 195). So the cascades cost about two and a half times what the twelve rays did.
  **Frame cost on a real graphics chip is not measured**, as with every fire change since v0.9.82.
- **Not judged in motion.** Tuned on stills, like the light before it.
- `FireSim.RC = 0` is v0.9.84's light, untouched. The cascades need `FireSim.SHADOW` on. The probe takes
  `rc=`, `rcc=` (cascades), `rcgain=`, `rcfade=`, `rct0=`, `rcevery=` and `rcdump=`.

### The score, fitted again on six seeds

Found while measuring balance (nothing is rebalanced here; the Balance Survey asks first).

- **A seed is the draw.** It fixes which mutators land when and which mutant each boss is, for every build
  alike. v0.9.86's flights had two seeds, so a build's number carried its home's luck with two draws.
- **And the draw is big.** A boss is one of the place's mutants grown huge, and its size follows that
  mutant: on six seeds the first boss (threat 25) had from 366 thousand to 81 million pools. The same
  finished kit stops over 5.5 threat levels from its lowest seed to its highest on average (Bandolier Napalm
  29.4 to 46.0, Hot Plate Napalm 38.2 to 54.2).
- **A correction to v0.9.86's notes.** They named Bandolier Napalm among the four weakest builds (29.9).
  On six seeds it holds 34.9. The bottom three are Bandolier Thermite (29.0), Boiler Room Hooch (29.9) and
  Nutcracker Thermite (30.1).
- **The new fit:** 2,880 flights (four more seeds of the finished kits, bare and mutated, and of the
  layers). One flight of a finished Showroom build is off by 2.8 levels, most of it the draw; a build's
  six-seed mean is off by 1.7; a build the lab has not flown, 3.7. The two-seed fit read 2.4 because it had
  only two draws to be wrong about.
- The guide's tables of what the lab measured (keystones, sets, exotics) are six-seed figures now:
  Feeding Frenzy +0.2, Gatling Drum +3.7, Jelly Sieve +16.4, Bandolier's five pieces +4.7 (it read +1.5).
- **Two lab knobs, off in the game** (`Balance.BOSS_EVEN`, `Balance.MUTATOR_MAX`): a boss the same size
  whatever mutant it is drawn as, and a mutator landing at most n times a run. They exist so the survey's
  proposals could be flown before being asked; nothing in the game sets them.
- `tools/balance/bal0987.py` is the balance measuring (the ten open items); its results and the report are
  in the project (`balance-report-v0987`).

**Tests:** `tests/v0987_test` (31 checks); the suite's 126 tests pass (`tests/v0983_test` now checks the old
light behind `FireSim.RC = 0`). The deep unattended run passes: 30 game minutes, 22 runs, deepest threat 39, no
frame of a second or more (the slowest 0.6 s, a run coming home). It runs without a screen, so the fire's
cost is not in it.

## What's new in v0.9.86 (the score)

Section C of the One Build survey, built on lab flights of finished, fully mutated kits (E2 of the Issues
Survey). One number for a whole kit, in threat levels, in place of the sheet's "power".

- **A kit holds threat N.** The Loadout tab shows it under the kit's numbers, for the place picked on the
  Map, with where the Shoggoth was last forced home with that build there: "31.8 (flown here: lasted to
  33.5)", or "(not flown here yet)".
- **A part shows +0.4 or -1.2**: what wearing it in place of the part in its slot does to that number. It
  was a share of the sheet's power (+12%), which could not see a set, a keystone, an exotic or a mutation.
- **What it is.** The sheet's power times what the sheet cannot see. A mutation, a keystone and an exotic
  count for what the lab found them worth inside a build: the same kit with it and without. A set counts by
  how many pieces are worn.
- **The scale.** The line from power to threat is the one the game has had since v0.7.0, so a kit with no
  set, keystone, exotic or mutation reads as it always did up to threat 18 (a starter gun: about 6). Deep, the number is
  where the Shoggoth is forced home, not where the pig would die: the two part ways from threat 18 and are
  6.4 levels apart from 28 on.
- **Your truck moves it.** The lab's pig has no legacy hit points and no feast and flew each build at its
  set's home. Each time the Shoggoth is forced home, the place's number moves a third of the way to what
  that mark says (all the way the first time, 15 levels at most); a place with no mark of its own takes the
  others' middle. A part's +0.4 does not change with it. The save keeps it.
- **What goes by it:** the list's rows; EQUIP BEST when no build is marked MINE; the loot filter's MY KIT IS
  STRONGER WITH IT and BEATS WHAT I WEAR; the stash trim (of the lowest parts by tier, quality and temper,
  the ones that do least for the kit go first); the truck's AUTO call; where the 8-Ball starts a build the
  Shoggoth has not flown.
- **IMPROVE AND SWAP** uses it in two places only. Of two copies of a piece at the same level, the one the
  kit holds more with goes on. A build's piece that is behind in level goes on as it is when the kit holds
  more with it (a set's next bonus, say); otherwise it is raised to match or waits, as in v0.9.84.
- **A build the Shoggoth has not flown starts three minutes of threat (6 levels) under the number**, as a
  flown build starts under its mark. COMFORT too. Before, it started at the sheet's own figure, which read
  low enough to be its own margin (a kit that reaches 45 read 21.6).
- An instruction's ONLY WHEN KIT POWER still reads the sheet's power, so a number you set means what it did.
- MOST POWER and BEST FOR THE PLACE: the code behind them is gone (the picker went in v0.9.81).
- The run log's score line and the career log add "set and effects x1.85".

### The lab flights

All 36 Showroom builds as finished kits: five set pieces, the keystone and the exotic, T5, Malevolent, the
half-step, temper +10, top rolls, flown from threat 20 to the pig's death with bosses on, two seeds each.

| Stage | Flights | What it flew |
|---|---|---|
| Finished, no mutations | 72 | the base |
| One mutation | 1,152 | each of the 16 alone on every build |
| Seven mutations | 72 | each build's best seven, one a slot |
| Layers | 360 | the full kit without its set, with three pieces, with four, without the keystone, without the exotic |
| Ladder | 216 | T5 plain, T4 Infested, T3 Mutated |
| The Shoggoth | 108 | three runs in a row with its memory kept, where the 8-Ball would start them |
| A late start | 72 | started ten under where it died |

- **Finished kits die at threat 33.4 with no mutations and 36.6 with seven** (mean of 36). Best: Walk-In
  Freezer Tar Pit 41.5. Weakest: Bandolier Thermite 28.0, Nutcracker Thermite 28.1, Boiler Room Hooch 28.6,
  Bandolier Napalm 29.9, Last Call Rad 32.3.
- **Mutations, one worn alone, in threat levels:** Fixated +1.0, Spreading +0.7, Chilling +0.6, Marked +0.6,
  Dregs +0.3, Overkill +0.3, Deadeye +0.2, Culling +0.2, Toxic +0.2, Opportunist +0.1, Backfire +0.1,
  Primed +0.1, Pent-Up +0.1, Volatile +0.1, Anvil 0.0, Steady Aim -0.1. Each average is good to
  about 0.2 either way, so only the first five are clearly more than nothing. Anvil was flown without the Fixated it needs.
- **Keystones** (the same kit with and without): Gatling Drum +4.0, Fever Grip +2.5, Flashpoint +2.4, Can
  Opener +1.7, Reaction Chamber +0.3, Double Distill +0.1, **Feeding Frenzy 0.0** on all three of its builds.
- **Exotics** run from Jelly Sieve +12.6 and Batter Mitt +6.3 to Forge-Heart Crown 0.0 and Half-Life Throat
  -0.5. The guide has all twenty, and every set at three, four and five pieces.
- **The Shoggoth is forced home 6.4 levels under where the pig dies** (the median of 36 builds); the number
  is on that scale, the scale its marks are on.
- **Starting ten under its death instead of at 20 gets a kit 0.6 deeper.** Where a run starts hardly matters.
- These tables are the input to the balance work that comes next. Nothing was rebalanced here.

### How good the number is

- **The number is off by 2.4 threat levels on the Showroom's finished builds and 3.4 on a build the lab has
  not flown** (root mean square; a line of the sheet's power alone: 3.8). Most kits die at a boss, and bosses
  come every five levels, so where a kit dies moves in steps.
- **A set's weight carries its builds' strength.** A build is its set, and the fit cannot tell "Oven Mitts
  pieces are strong" from "Oven Mitts builds are strong". It tells a Showroom build's level well and one
  more piece's worth roughly: Oven Mitts' five pieces count for 12.3 levels where the lab measured 10.9
  inside the build, Nutcracker's for 1.5 where it measured 2.8.
- **A mutation that measured under nothing counts as nothing** (Culling, Overkill, Primed in the fit).
- **It does not know how you play.** The lab's pilot fires in short bursts and never overheats.
- **It has to be fitted again after any balance change:** `python3 tools/balance/score0986.py fit` from the
  flights, about an hour and a half of flying on this machine for all of them.
- The lab flew a truck with no legacy bonuses and no feast. On your truck the number starts from that and
  moves with the Shoggoth's marks; I have not seen it against your save.

**Tests:** `tests/v0986_test` (42 checks); the suite's 125 tests pass (six older tests say the new start
rule, scale and wording). The deep unattended run passes: 30 game minutes, 19 runs, deepest threat 43, no frame of a
second or more (the slowest 0.48 s, a run coming home).

## What's new in v0.9.85 (the meat pile)

A fix found while looking into whether the meat pile can ever sell. Nothing about what meat is worth, what is
smoked first or what sells changes.

- **A big pile of sauced meat slowed the game down.** Every batch of sauce left a lot of its own, 60 cuts or
  fewer, and lots were never put together: a long career's pile of 260,000 cuts was about 5,000 lots. Each
  time the smoker was loaded (at the start of every run, and every three minutes between runs) all of them
  were sorted, with the price worked out again for each comparison.
- **Sauced cuts of the same meat now share one lot**, and a save's small lots are put together when it loads.
  The smoker's load prices each lot once.

| With a pile of 265,000 sauced cuts | Before | v0.9.85 |
|---|---|---|
| Lots in the pile | 5,217 | 32 |
| One load of the smoker | 616 ms | 0.2 ms |
| The meat's share of saving the game | 53 ms | 1.3 ms |
| Catching up after two hours away | 19.4 s | 0.6 s |

- The same 84 runs through the same kitchen come out the same before and after: 56,440 cuts sold, 1,162,980
  down the hatch, the pile worth 42.79 million either way.
- **The deep unattended run now carries a long career's kitchen**: the chef, the upgrades of the v0.9.83 logs
  and 260,000 sauced cuts in 4,334 lots. v0.9.84's passed without one, which is how this got through.
  - With the kitchen, **v0.9.84 fails**: four frames of over a second in six game minutes, each a run coming
    home.
  - **v0.9.85 passes**: 30 game minutes, 16 runs, deepest threat 42, no frame of a second or more;
    the slowest 0.54 s, the hands before a run.
  - As before it runs without a screen on one machine: it does not measure the fire or your PC.
- The guide says what the smoker gets through: one load a run however long the run, and one every three
  minutes between runs.
- `dev/meat_pile_probe.tscn` is the probe the numbers above come from.

**The report itself** (no game change): in play the pile cannot sell. The pots sauce about 29,800 cuts an hour
and the smoker smokes about 4,800; the pile was 263,000 cuts, worth roughly 60 million Sprinkles, and would take
19 hours parked to empty. What to do about that is a question for the next survey.

**Tests:** `tests/v0985_test` (21 checks).

## What's new in v0.9.84 (the issues survey)

Everything chosen in the issues survey, as one release, tested together. Two of the fixes are stopgaps: **six
parts a kill** and **one copy of each piece**. The next piece of design is drops of materials only, with the
parts crafted, and nothing more is built on part drops or the loot filter until that is settled.

**The freeze**

- **What it was.** Past threat 21 every level adds a mutator, and there are five, so the same one lands again
  and again. Elite Pack multiplied each time: 3 times the elites, then 9, 27, 81. A wave holds elites up to 40%
  and each elite carries the loot of the ones that could not come, so one elite came to stand for thousands.
  Then every part it dropped made the 8-Ball work out its whole keep list again: 54 ms a part with six builds
  on the list and 1,000 parts in the stash. One elite dropped 3,011 parts and the game stood still for a minute.
- **Elite Pack adds:** 3 times, then 5, 7, 9. The other four mutators stack as before.
- **Six parts a kill, at most.** What an elite carried past that comes home as scrap: the materials, Favor
  and Chemicals that scrapping those parts would have paid, worked out from eight sample parts. The feed says
  OVER THE LIMIT: N PARTS AS SCRAP and the result screen has a line for it.
- **A frame's drop work has a limit.** The kill's own part drops at once; an elite's other five and its eight
  samples are made six a frame, so a frame in which many elites fall does no more of this work than any other.
- **The keep list is worked out once a run**, not once a part, and while a haul comes home it is kept up part
  by part.
- **A freeze is logged as one.** The engine stops counting a frame at about 150 ms, so the log read a
  minute's stand-still as a short hitch. Frames are now timed by the wall clock, and one of a second or more
  is a FREEZE line with its length, every time.

**The hands before and after a run**

- The deep run below found a second stall. With six builds on the list and 1,000 parts in the stash, the
  hands took 1.5 s before every run and over a second after it, each a single frame. Each build's plan ranked
  every part twice and looked parts up by walking the stash, 250 times a build; the plans were drawn two or
  three times over; and the run's log line asked the whole list once more.
- Now the hands take about 0.15 s before a run and 0.2 s after one, on the same machine. The plans come to
  the same answers (the tests check the rank of every part and the plan's pick in every slot against the long
  way).

**A deep unattended run, before every release**

- `tools/release/deep_soak.sh`: the 8-Ball picks every run and its hands work between them, the Shoggoth
  drives, every run starts at threat 35 with a mutator for each level skipped, the stash holds 1,000 parts and
  the list six builds. It fails on any frame of a second or more by the wall clock, and on any script error.
- **On v0.9.83 it fails**: 7 frames of a second or more in 4 game minutes, the worst 9.2 s (a haul of 99 parts
  coming home) and 6.9 s in the field.
- **On v0.9.84 it passes**: 30 game minutes, 16 runs, deepest threat 45, no frame of a second or more. The
  slowest was 0.55 s, a run coming home. 392 parts dropped, 300 of them over a kill's limit.
- **What it does not measure.** It runs without a screen, so nothing is drawn: the fire's cost is not in it.
  The pig cannot die and every mutant falls at a touch, so it tests the loot and the hands, not the fight.
  The times are this machine's; yours will differ. A run still starts and ends with one long frame each, 0.3
  to 0.55 s here with the run's own start-up and the result screen in it, while the screen is changing anyway.

**The 8-Ball and MY BUILD**

- **A piece goes on only if it is as good.** IMPROVE AND SWAP put MY BUILD's piece on whatever its level: a T1
  Scavenged set piece replaced a T4 Mutated part and the kit's peak fell from 1,613 DPS to 450 for the night.
  Now a piece goes on over a part you wear only when it is at least as far along (tier, the half-step,
  quality, temper), or when the hands can pay to raise it to match, and then they raise it first. UNDO puts
  both back.
- **Marking a build asks first.** If marking a build as MY BUILD would change your kit, the button lists the
  parts that would go on and wants a second click.
- **MY BUILD: NONE is kept.** It lasted until the game was next started, when the first build on the list
  was marked again.
- **The kit never changes while a run is on.** A cat sent out mid-run let the hands dress you in the field.
- **Exotics are raised** like any other part. One sat at Scavenged for nine hours beside six Malevolent +10
  parts.
- **The 8-Ball says where MY BUILD stands.** With every piece in, its run line names the next step and what
  it costs (it said "Sprinkles and materials to raise it" whatever was left). When nothing more can be raised
  it says MY BUILD IS FINISHED once, on the FIGHT button, and farms where it pays best. MY BUILD stays on the
  list. If the kit lacks something the hands cannot buy, the line says what.
- **Spare copies are left alone.** The hands re-forged every off-lane copy of a set piece; now only the best
  one a slot, and only if it beats what the build already has there.
- With no build marked, each build on the list is finished in turn, as before.

**The 8-Ball's runs**

- **The feast for every run is skipped** while a goal on the list is saving Sprinkles, and whenever it costs
  more than the last run's meat sold for. On a young truck it cost about 3,900 a run when a run brought 3,700.
- **A place no build has flown:** the run starts 10 under the lowest threat your kit has lasted to anywhere
  else. It started at 0, because the START THREAT dial has no room at a place you have never been.
- **Rolls are bought, never farmed, for every build.** No run goes looking for better rolls (New Kitchen's
  read "0 of 5" on five visits to the Food Court). For a build that is not MY BUILD, with CRAFT FOR THE ORDERS
  on, the hands buy what it asks of its own parts in the stash: lane, tier, the half-step, quality, an affix
  it must have, a must's roll.
- The hurt call is as it was.

**The stash**

- **One copy of each piece.** The 8-Ball keeps the best copy of each piece a build on the list names. A worse
  copy it had locked is let go and scrapped when a better one arrives, unless the loot filter its runs use
  would keep that part for a reason of its own. The parts of a build that leaves the list are let go and left.
- **LOCK SHOWN and UNLOCK SHOWN** on the Loadout tab, under SCRAP SHOWN, each with its count. Your own lock,
  on everything the filters show; a lock an order holds is left alone both ways.

**The fire**

- The far light is brighter (0.9 of the gathered light, was 0.6) and is smoothed once more before it is used,
  for the grain. **Judged on stills only.** Radiance cascades are their own piece of work, later.

**Small things**

- The guide says that mutators repeat past threat 21, and what Elite Pack does.
- The log's money lines no longer print Shards and Mutagen, gone since v0.9.26 and always 0.
- "Sauce ready" for one recipe at most once in a quarter of an hour (it was a minute: 118 notes in a session).

**Not in this build**

- **Not changed:** how the other four mutators stack; Sprinkles at depth; the hurt call.
- **Still to settle, in the drops work:** materials at their cap.
- **Reports owed, no game change:** the meat pile; whether an order could have gone for reputation sooner.
- **Not explained:** five runs in the v0.9.83 logs have ten seconds under 60 fps with no loot burst in them,
  and one run started at threat 0 at a place where the best was 40. The new FREEZE lines and the run line's
  reason for its start should show more in the next logs.

**Tests:** `tests/v0984_test` (134 checks). `tools/release/deep_soak.sh` is the deep run; `tools/dev/prof_wrap.py`
times the game's own functions for a look at a slow frame.

## What's new in v0.9.83 (light, shadow and embers)

The next four candidates from the fire rendering study. As before, nothing about damage, range or the cone
changes. Three are on by default; one is a setting, off by default, because measuring it showed a cost.

- **The fire's light reaches further, and mutants block it** (LIVE ULTRA). The light used to be a blur of the
  heat that reached about 40 pixels and passed through everything. Now, past the blur, light is gathered
  along 12 rays out to 240 pixels, and each ray is cut by the mutants it crosses. The ground round a blaze is
  lit in a wide warm pool, and a mutant at the edge of the fire throws a shadow behind it and shades the ones
  it stands in front of.
  - **This is not radiance cascades**, which is what the study named. The light is worked out at 1/8
    resolution (160 x 90: 14,400 pixels), small enough to march the rays outright, at about 550 texture
    reads a light pixel. Cascades are for doing this at full resolution; say if you want that built as its
    own piece.
  - **What you will not see:** a shadow from a mutant standing inside the flame. The fire is all round it,
    so there is nothing to block. Shadows show at the fire's edges and tip.
- **Embers ride the fire's air** (LIVE ULTRA). The air is drawn small (80 x 45) and read back by the game one
  frame in three; an ember in moving air is pulled to its speed, so embers follow the jet and its swirls.
  Sparks still fly their own way, and an ember in still air floats as before.
- **The heat is carried more sharply** (LIVE HIGH and ULTRA). One smooth look-up a frame blurs the flame's
  fine shapes away. The heat is now carried, carried back, and corrected by 70% of half the difference
  (MacCormack), held between the cells it read so it cannot ring. One more pass. The flame's fit to the
  damage cone did not move (solid cover 35% with it on and off, on the T4 fan).
- **HALF AIR GRID** (a new setting beside the fire effects; **off by default**). The fire's air is worked out
  on half the grid, a quarter of the cells for the pressure passes.
  - Measured on a software renderer, frame time fell from about 213 to 138 ms on LIVE HIGH (35% less) and by
    about a quarter on LIVE ULTRA.
  - But a wide flame fills less of its cone: solid cover on the T4 fan fell from 35% to 25%, under the 33%
    the game's own fire probe asks for. A stronger swirl push and a fairer nozzle feed got it from 19% to
    25% and no further. So it ships as a choice for a machine that needs the frames, not as the default.
- **Cost of the three that are on:** LIVE ULTRA took about 12% longer a frame on a software renderer (260 ms
  against 232). **Frame cost on a real graphics chip is not measured**, here or in v0.9.82. The air read-back
  for the embers is the one part that could hitch on some drivers; `FireSim.EMBER_RIDE = 0` turns it off.
- **Not judged:** any of it in motion. Tuned on stills.
- Each has a switch for the lab: `FireSim.SHARP`, `SHADOW`, `FAR_LIGHT`, `EMBER_RIDE`, `FLOW_HALF`. At 0 (or
  9 for the last) nothing extra is built and the look is v0.9.82's. `dev/fire_cone_probe` now prints a frame
  time and the air ahead of the nozzle, and takes `mobs=`, `glow=`, `half=`, `sharp=`, `shadow=`, `far=`,
  `eride=`.

**Tests:** `tests/v0983_test` (51 checks).

## What's new in v0.9.82 (fire that rides the flow)

Two changes to how the live fire is drawn, the first two candidates from the fire rendering study. Nothing
about damage, range or the cone changes: the fire sim is the same, and so is every number that hits a mutant.

- **The fine detail rides the flow.** The wisps and veins in the flame used to be noise that scrolled past in
  place: it moved outward at a fixed speed whatever the fire under it was doing. Now a new pass carries, for
  every cell, where its fire came from, and the renderer looks the noise up there. So the detail travels with
  the fire, stretches into streaks along the jet, curls where the flame billows, trails a swing, and wraps
  round whatever the fire splashes off. (Left alone such a field stretches for ever, so two copies run half a
  turn apart, each starting over every 1.1 seconds, and the renderer fades between them: you never see one
  start over.)
- **The flame is shaded as a body.** The heat is read as a height. The side of each billow that faces the
  gun (and, a little, the sky) burns a band hotter; the far side falls a band cooler. The body reads as rolls
  of flame, not a flat sheet, and a narrow jet gets a lit edge.
- **Where:** LIVE ULTRA and LIVE HIGH (HIGH takes half the shading: its cells are coarser). LIVE LOW and
  CLASSIC are untouched.
- **Cost:** one more pass at the sim's grid (one texture read a cell; the sim already runs 18 passes on
  ULTRA and 25 on HIGH), and five more texture reads a pixel in the renderer. It was judged from pictures taken on a software
  renderer, which says nothing about frame rate: **the frame cost on a real graphics chip is not measured.**
  If the game can't keep up it still steps down a quality by itself, as before.
- **Not judged:** how it looks in motion. Stills (and a debug view of the carried field, which showed the
  streaks and curls following the flow) are what it was tuned on; say if it reads as too busy or crawls.
- `FireSim.RIDE` and `FireSim.RELIEF` set to 0 give the v0.9.81 look exactly (and no extra pass);
  `dev/fire_cone_probe` takes `ride=`, `relief=`, `dsecs=` and a second picture (`shot2=`).

**Tests:** `tests/v0982_test` (23 checks).

## What's new in v0.9.81 (one build, improved in place)

The first of three builds from the One Build survey (`design-decisions-v0981-one-build-survey`). This one is your kit and the hands. The score ("holds threat N") is the second; drops are the third.

### MY BUILD

- **One build on the 8-Ball's list is yours.** It is marked **MINE** on its goal (the mark was WEAR), or MY BUILD in the Showroom. The first build you order is marked for you.
- **The runs go for MY BUILD.** The other builds on the list are a **wish list**: their pieces are locked and kept when they drop, and no runs go for them. With no build marked, the list is worked in turn as before.
- **EQUIP BEST is PUT ON MY BUILD.** One meaning, no picker. With no build marked it still puts on the most power, until the score build replaces that.
- **Gone:** the five-way EQUIP BEST picker, the WEAR mark's name, EQUIP BEST AFTER EACH RUN, and the saved loadout kept for every order (one an older save made stays as a loadout of yours). AUTO KIT on an instruction and your own saved loadouts stay. (AUTO KIT applies only while no build is marked MINE, as it did with WEAR.)

### The hands and your kit: one switch

On the Loadout tab beside EQUIP BEST, and on the 8-BALL tab.

- **OFF:** nothing automatic touches what you wear.
- **IMPROVE IN PLACE:** before and after its runs the 8-Ball raises the parts you wear. It never changes which part is in a slot.
- **IMPROVE AND SWAP:** that, and it puts on MY BUILD's pieces.
- A new truck starts on IMPROVE AND SWAP. A save from before starts OFF, with its WEAR build as MY BUILD (or its first build, with none marked).

**What improving in place does.** The weakest worn part first, a step at a time, up to 16 steps a go, with what is over THE HANDS KEEP:

- a tier, the half-step, a quality, an affix's roll (optimize), temper;
- with MY BUILD marked: a re-forge to the lane the build names, a reroll toward an affix it asks for, and the behaviors it seeks.

Until now the 8-Ball could craft new parts, re-forge, roll behaviors and temper, and nothing else. In the v0.9.79 logs it flew for 12 hours with millions banked while the kit stayed T4 Mutated.

**What swapping does, and does not.** A slot changes only for a better copy of the same piece, for a piece of the build (its keystone, its exotic, a set piece) where you wear none, or where what you wear is off the build's lane. A piece of the build is never traded for a different part. That is the 06:14 case in the logs: a set piece you had re-forged gave way to a tempered part on the order's lane.

- **UNDO.** The hands' last change is one line (THE 8-BALL: ...), and UNDO THE 8-BALL on the Loadout tab puts the kit back as it was and gives back what it cost.
- **No pins** (your answer): the switch is the control.

### BRING TO TOP

- On a part in Refine, and **BRING KIT TO TOP** on the Loadout tab, with the cost shown first.
- Top is your Workbench's top tier, Malevolent, the half-step and temper +10.
- It does what you can pay for; a click is yours, so THE HANDS KEEP does not hold it back. Refine's own buttons stay.

### Orders

- **Rolls are bought, not farmed.** For MY BUILD with the hands on, an order's quality floor, MUST affixes and roll are the hands' work on the parts you wear. No run goes looking for them, and such an order no longer needs threat 21.
- **When every piece is in,** the runs farm where meat pays, for the Sprinkles and materials raising takes. It farmed "better rolls" at the build's home.
- **A lane changed on MY BUILD** is re-forged onto the worn part at the hands' next go.

### What was not done or checked

- **Not flown in the lab.** The logic is covered by `tests/v0981_test` (56 checks) and the full suite; how fast a real career's kit rises, and what it does to the bank, is not measured.
- **"Better" in IMPROVE AND SWAP is an interim ladder** (tier, the half-step, quality, temper, then the affix rolls), until the score build.
- **An old save with several builds on its list:** only MY BUILD gets runs from now on; the others are the wish list. Mark a different one MINE to change which.
- **UNDO covers the last change only**, and is not kept across a restart.
- **A reroll is a gamble:** one a part a go, only toward an affix the build asks for that the part lacks.
- From the survey, still to come: section C (the score, and MOST POWER going) and section E (drops: the movable greater roll, boss marks, fewer parts and more materials).

## What's new in v0.9.80 (orders unstuck)

The three fixes from the v0.9.79 logs that needed no decision. The larger change they came out of (one build, improved in place) is in `design-brief-v0979-itemization-autoequip` and is not built.

- **An order goes and opens the map it needs.** When a step of an order drops at a map that is not open, the 8-Ball skipped the step and farmed "better rolls" at the build's home. In the logs that was 436 of 498 runs, for want of one Reels reputation level to open the Food Court. Now opening that map is the order's next job: the reputation, the best threat or the truck engine it takes, by the same plan an OPEN A MAP goal uses. A still or an exotic the build lacks still comes first, and if the map cannot be opened yet it farms rolls as before.
- **A set piece another order wants is not re-forged.** Two orders that share a set and differ in a lane sent two Bunsen Nozzles to one lane and back in 70 seconds. A piece that another order on the list wants on the lane it has now is left alone.
- **A deep order starts where its parts drop.** An order that asks for Malevolent parts needs threat 21. Starting six under where the build stops, a build that stopped at 20 to 22 never got there, and the fix in play was START: HIGH (355 runs of about a minute). Now such an order starts at 20, a level under where the parts drop, when the build was last forced home at 22 or deeper. When the build stops short of that, the run starts six under as before and the 8-Ball's run line says "short of threat 21, where the order's parts drop".

### What this does not do

- A build that stops at 22 and starts at 20 still gets short runs. It gets them where the parts drop, without START: HIGH's deaths at the dial's top; it does not make the build stronger. Raising the worn parts is what did that, and that is the next build.
- Tested by `tests/v0980_test` (21 checks) and the full suite. None of the three was flown in the lab.

## What's new in v0.9.79 (not busy)

Your find (a tooltip on screen makes the 8-Ball wait), and two things from the v0.9.78 logs.

- **A tooltip no longer holds the 8-Ball.** Its countdown waits while you type or have a drop-down list open. The engine shows a tooltip as a pop-up too, and any pop-up counted: with the pointer resting on anything that has a tooltip (most of the hub), FIGHT read "8-BALL WAITS: YOU'RE BUSY" for as long as it stayed there. Typing, an open list and any other pop-up still hold it. Checked against a real engine tooltip under a display, not only a stand-in.
- **Armor comes out of THE HANDS KEEP.** v0.9.77's armor first waited until you had the price over THE HANDS KEEP, and that is 5,000 on a new truck. In the logs the pig flew 64 runs and 4h25m bare after a new truck, with 694 Sprinkles on hand an hour in and 3,179 at four hours; the poncho (180) was bought once it had 5,180, and the vest (420) 33 runs after that. That rule was my mistake. Now the 8-Ball buys the next armor as soon as you have its price, whatever the hands keep and whatever a list step is saving for.
- **A pig that keeps dying at the same place gets more careful runs each time.** After a death the Shoggoth leaves 1.5 levels under where the pig died for 2 runs, then tries again. In the logs a bare pig at the Sewer Delta died at threat 10 to 11, flew two careful runs, and died again: 14 deaths in runs 50 to 94, eight of them exactly two runs after the last. Now it is 2 careful runs, then 4, 8 and 16 each time it dies there again with that build, until an ordinary run comes home from as deep as it died.

### The v0.9.78 logs (42 minutes and 18 runs; then a new truck, 11h26m and 157 runs)

- No script errors in either.
- First session: 18 runs, none died.
- After the new truck: 135 out, 20 died, 2 abandoned. 19 of the 20 deaths came in the first 97 runs, with no armor or only the poncho; 1 in the 60 runs after.
- Runs lasted a median 3m55s; 3 of 157 were under 90 seconds. The wait between runs was a median 16 s and never over 49 s, so the tooltip hold does not show in these logs (the log does not record it).
- Hitches: 12 in the first session's 18 runs (frames of 130 to 150 ms mid-run, with a 345-part stash), 9 in the second's 157. Not chased down yet.
- Not tested in the lab: the doubled careful runs (tests only).
- Tests: `tests/v0979_test` (16 checks; 18 under a display).

## What's new in v0.9.78 (tiers in order)

- **The Loadout list's tier drop-down is in order, with T4 & BELOW.** It had grown at the end: T0 to T4, T2 & BELOW, T3 & BELOW, T5, T4 & UP, T3 & UP. Now: ANY TIER, T0 to T5, T2 & BELOW, T3 & BELOW, T4 & BELOW, T3 & UP, T4 & UP. T4 & BELOW is everything but T5, which is what SCRAP SHOWN wants.
- **The quality drop-down likewise**, with TUNED & BELOW and MUTATED & BELOW (everything but Malevolent): the five qualities, then & BELOW, then & UP.
- **The Refine tab shows the same tier list.** Its own stopped at T4 (with one range, T3 & T4): a T5 part could only be found under ANY TIER.
- Not changed: a loot filter rule's TIER and QUALITY conditions. Those are chips you tick one by one, not a list.
- Tests: `tests/v0978_test` (20 checks).

### The v0.9.77 logs (4.5 hours, 55 runs on the 8-Ball)

- No script errors. 5 hitches in 55 runs.
- **Armor first worked:** the 8-Ball bought the Fridge-Door Cuirass before its first run and wore it.
- 49 runs out, 6 died (11%; the session before, with no armor, 14 of 48). Runs mostly lasted 3 to 6 minutes and started six under the build's mark (threat 9 at first, 18 by the end).
- All 6 deaths came the same way: the truck was called around threat 26 (a boss it could not stop 3 times, hurt twice, the crowd once) and the pig died in the 30 seconds it takes to come. That is the open item on how late the call is, not the start.
- The order sat at 4 of 5 parts for 38 runs at the Junk Bazaar, then went to the Rust Flats for Rust Barons reputation (the Rocket Throat blueprint) and was done three runs later. Whether it could have gone for the reputation sooner is not looked into yet.

## What's new in v0.9.77 (armor first)

Your call (the 8-Ball should buy armor first), and three hours of v0.9.76 logs: a new truck, then 48 runs on the 8-Ball.

- **The 8-Ball buys armor before anything else.** Before a run it buys the next armor up from the best you own as soon as you can pay for it over THE HANDS KEEP, and puts on the best armor you own. A step at a time: Bottlecap Poncho 180, Hubcap Vest 420, Tire-Rubber Plate 950, Fridge-Door Cuirass 2,200.
  - While the 8-Ball is on and there is armor left to buy, the next one's price is held back from the Overseer and from the 8-Ball's own crafting. The 8-BALL tab says what it is waiting for.
  - In the logs: after the new truck the pig flew 45 runs in Bare Bristles and died in 14 of them. The log shows 441 Sprinkles on hand 48 minutes in (a poncho, or a vest) and 552 at 1h07; they were spent on other things. The armor was bought by hand at the three-hour mark.
  - Not held back: a cash step on the 8-Ball's own list (that is your instruction) and what you buy yourself.
- **An order out for deep parts no longer holds the truck for a build that cannot get there.** Since v0.9.74 an order that asks for Malevolent parts keeps the truck until threat 25 (they drop past 21). It did so whatever the build: the logged pig, forced home around threat 10 every time, died five runs running at threat 11 with the truck set for 25, and the Shoggoth's careful runs after a death were overridden too. Now the truck waits for 25 only with a build that was not last forced home short of 21 and has no death to be careful about there.
- **A new build starts no deeper than the last one lasted.** v0.9.76 started a build the Shoggoth had not flown at the sheet's estimate. That runs low for a finished build but not for a young one, and every part crafted between runs makes a new build: the logged runs went threat 4, 9, 4, 9, and two of the starts at the dial's top died inside 95 seconds. A build with no mark now starts at the estimate or three minutes under the last build's mark there, whichever is lower.

### How v0.9.76's start rule did in the logs

- 48 runs after the new truck: 33 out, 14 died, 1 abandoned. No script errors, no hitches (worst frames are the run's first).
- With a mark, runs started six under it and lasted 3 to 5 minutes, as meant (median of all runs 3m27s; under v0.9.74 it was 51 s).
- 12 of the 14 deaths were not the start's doing: no armor, and the truck held for threat 25 (above). The other 2 are the starts at the dial's top.
- Not measured: how much armor is worth in the lab. The fix follows your call and the 14 deaths.
- Tests: `tests/v0977_test` (25 checks).

## What's new in v0.9.76 (where it lasts)

The decision from the v0.9.74 logs: the 8-Ball starts its runs where the build you wear lasts.

- **Before:** every 8-Ball run started three levels under the best you ever reached at the place, whatever you wore. In the logged session that was threat 32 to 62: bitten at 10 s, the truck called at 21 s, 274 of 296 runs over inside 90 s, 53 deaths.
- **Now:** the Shoggoth remembers, build by build and place by place, the threat it was last forced home at: the pig died, was hurt, or met a boss it could not stop. The next 8-Ball run with that build there starts three minutes of threat (six levels) under that mark, so a run lasts about three minutes before it gets that deep. Never past the dial's top (your best there minus 3).
  - A lower mark is taken at once; a higher one half way. A death marks a level under where the pig died. A run forced home inside a minute never held there at all: its mark goes six further under.
  - A truck called at a threat (AUTO's, yours, a goal's) is no mark: it only says the build lasts that far, and can raise one.
  - A build it has not flown there starts at what the sheet says the kit holds. That estimate runs low for a finished build (it knows nothing of sets, keystones or mutations), which is the safe side: the first run sets the mark.
  - A build that lasts past your best starts at the dial's top, as before.
- **The log says why:** the 8-Ball's run line reads "(starts at threat 35: this build lasts to about threat 41 here)".
- **Your own choices stand.** Your runs start where your dial says. An instruction's START set to a number, COMFORT or HIGH is taken as written: HIGH is the dial's top whatever you wear, which is how every run started before.
- **A cold AUTO truck counts the run's own first boss.** With a build it has never beaten a boss with, AUTO waits four levels past the run's first boss. A run that started on a boss level (20, 25...) meets none there, but was counted as if it did, so it left at 24 and the build never learned. Found by the lab runs below: one build did ten such runs in a row.
- **A v0.9.73 memory loads.** Found by this release's test before it shipped: the new marks would have thrown an error on loading a save without them.

### In the lab (`tools/balance/pilot0976.py`)

Six Showroom builds, ten runs in a row each with the memory kept, a best of 55 at the place. Old rule: T5, truck ONLY WHEN HURT (60 runs). New rule: T4 and T5, ONLY WHEN HURT and AUTO (240 runs).

| | old rule | new rule |
|---|---|---|
| runs over inside 90 s | 100% | 2.5% |
| runs the pig died in | 65% | 8% |
| a run lasts (median) | 41 s | 4 min 5 s |
| kills a run (median) | 0 | 167 |
| parts salvaged a run | 0.2 | 49 |
| where runs start (run 4 on, median) | threat 52 | threat 19 |

- The old rule reproduces the logged loop: every run at 52, every run short.
- **Meat is the one number that does not clearly improve.** Meat banked a minute was 12,800 under the old rule against 7,000 under the new. All of the old rule's came from 2 of its 60 runs (a few kills at threat 52 pay hundreds of thousands); the other 58 banked nothing. The new rule banks on 221 of 240. START: HIGH on an instruction is there for a build you want gambling at the deep end.
- Not tested: builds with a mutation on every slot (the lab's Showroom kits carry none), and play by hand.
- Tests: `tests/v0976_test` (32 checks).

## What's new in v0.9.75 (more fixes from the logs)

From a 7h44m v0.9.74 session's logs (296 runs).

- **v0.9.74 broke the 8-Ball's log line, and this fixes it.** A comment added in the middle of that line hid two of its five arguments, so every 8-Ball run logged "String formatting error" (296 in the session) and the line itself came out as "run %d at %s: %s%s%s". Nothing else was affected: the runs went ahead. The comment is on its own line now.
- **The test runner counts engine errors.** The tests printed that error and passed. `tools/run_tests.sh` now treats a script error or a string formatting error printed during a test as a failure (checked against v0.9.74's file: it fails), and `tests/v0975_test` reads every script for a comment that starts inside a format line's arguments.
- **A dropped frame a minute, gone.** Once a minute the chef cat works out where to park the truck by pricing the pantry at every open place, lot by lot. With 87,000 sauced cuts in the pantry (a few thousand lots, going by the lab's timing) that took about 125 ms: 406 hitches in the session, about one a minute. Lots of one cut, taste and doneness now price together: the same answer, 14 ms for 3,000 lots where it took 170.
- Tests: `tests/v0975_test` (8 checks).

### Found in the same logs, not changed (they need a decision)

- **The 8-Ball starts runs too deep to survive.** It starts three levels under the best ever reached at a place (threat 32 to 62 for most of them). From a cold start there, the first mutant bites at 10 s, the Shoggoth calls the truck at about 21 s, and the run is over in a minute: 274 of the 296 runs lasted under 90 s, with a median of 16 kills and 2 parts of salvage. 53 runs (18%) died before the truck came, each losing 75% of its materials. The one run that started at threat 0 lasted 18m41s, killed 853 and brought 1,178 parts home.
- **The crowd call cannot save a pig that is bitten from the first seconds.** A full pig is 20 hearts, which is 30 s under steady biting, and the truck takes 30 s. Three hearts down is already too late there.
- No keystone was scrapped in this session: every keystone that dropped was kept.

## What's new in v0.9.74 (fixes from the logs)

From a scan of a seven-hour v0.9.72 session's logs (136 runs, no script errors, every run home).

- **An order for Malevolent parts is no longer farmed where they cannot drop.** Salvage tops out at Mutated until a run passes threat 21. The 8-Ball ran such an order 41 times from threat 8 to 11, and 88 times in all at "0 of 5", because an order's runs never pause for want of luck. Now:
  - a run for such an order does not start the truck by threat before 25 (four levels into where the parts drop); ONLY WHEN HURT and AUTO's "while it is winning" are left as they are;
  - two runs in a row that end at threat 21 or under pause the goal, and it says why. A run that went deep and found nothing is still luck, and still never pauses it.
- **No more "One exotic at a time: ... went back to the stash" about a kit nobody wore.** The planner prices kits on paper, some with two exotics on them, and the rule that takes the second one off spoke up each time: 137 times in that session, once a run. On paper it is silent now; putting a second exotic on for real still takes the first off and says so.
- **"Sauce ready" once for pots that finish together**, and for one recipe at most once a minute, with the count ("Sauce ready: Haggler's Hash Rub (8 pots)"). It was one note a pot: 2,082 in the session.
- **The 8-Ball's log line carries the career's run number**, the one the RUN lines use. It showed the 8-Ball's own count, two behind.
- Tests: `tests/v0974_test` (18 checks).

### Not changed

- **The Test Kitchen build that reached threat 45 untouched** is left alone, as asked. For the record: Test Kitchen, the Reaction Chamber keystone, the Jelly Sieve, three fuels and a mutation on every part killed 1.9 quadrillion hp a second on a sheet that says 6,260.
- **The lab tests one mutation at a time; the game is played with one on every part.** The lab's ceilings (38.2 for the best build) are for kits nobody will fly at the top. Flying fully mutated builds is the next lab job.
- **"Keep all keystones scrapped some" (a player's report): not reproduced.** In the run he sent, 24 parts were scrapped and none is a keystone (23 lane parts and a T0 Rusty Bell). Every ready-made filter and MY FILTER keeps every keystone at every quality in a test. The one thing in the game that scraps a keystone without being asked part by part is the Loadout tab's SCRAP SHOWN, which has taken keystones since v0.9.12 whatever the filter says. His session's log counts one error that is not in the part he sent.

## What's new in v0.9.73 (the Shoggoth remembers)

The Shoggoth's play tested against the game as it stands (bosses on one bite clock, the v0.9.70 mutations, Cracked Open, the crawl fix), in the lab: about 4,400 runs (`tools/balance/pilot0973.py`, `tools/balance/replay0973.py`). Its firing habits were already right. **Its truck calls were not: on a finished build AUTO took the pig home ten levels early, with about a tenth of the meat the run could have had.** They are rewritten.

### What was wrong

- **AUTO started the truck two levels under what the sheet says the kit holds.** The sheet counts fuel, heat and the gun's damage; it does not count sets, keystones, exotics or mutations. For a plain kit it is right (it says 17.8 of one, which holds 17.2). For the 36 Showroom builds at T5 it says 14 to 22 and they hold 29 to 36. So a build that holds threat 32 went home at 18.
- **The boss call judged a boss by its first seconds of burning.** A boss has to be judged before it reaches the truck (the truck takes 30 s; a pig with 20 hearts lasts 30 s once something stands at the truck), and by then most bosses are barely dented, lost or not: the stacks that kill it have not built. A boss's pools also differ two hundredfold from one boss to the next. Over 423 boss fights in the replay, the best line that can be drawn through that early rate sorts the fights lost from the fights won 62 times in 100.
- **"5 HP left" came too late.** On the one bite clock, 5 HP is 7.5 s. Of 26 such calls in the replay, 5 got home.
- **A quarter of deaths have no boss in them**: the crowd wears the pig down over about 70 s. Nothing watched for that.

### What it does now

- **It remembers how fast each build burns a boss.** It measures a boss in the build's own terms (each pool over the best fuel the kit carries for it, so a shield is worth four times as much to a kit with nothing that eats shields) and keeps, for each build, how much of that it burned a second, as a multiple of the sheet's damage. A build is its fuels, sets, keystones, mutations and exotics; better rolls of the same build are the same build. It keeps 24 builds, in the save.
- **The boss call** uses that: when the pig has the truck's time plus 14 s left, it leaves if what is left of the boss would take more than 60% of the pig's time. In a run it goes by the last boss it beat; before that, by what it remembers; knowing nothing, by the old rule. Where a fight had a win before it in the same run (177 of them), the remembered rate sorts lost from won 86 times in 100.
- **The crowd call** (new, on, yours to set: 3 hearts): with no boss on the field, it starts the truck when the pig is 3 hearts (HP and armor) down from full.
- **AUTO stays while it is winning.** Once a build has beaten a boss, AUTO has no threat of its own: the two calls above say when to go. A build it knows nothing of keeps the sheet's estimate until it beats a boss; a run that starts deep stays 4 levels past its first boss to find out. With the boss call or the crowd call switched off, AUTO is the sheet's estimate as before.
- **After a death** with the Shoggoth driving, it leaves 1.5 levels under where it died: there, with that build, for the next two runs.
- **A threat goal runs to its target.** The 8-Ball's threat goals used to stop at the sheet's estimate; with both calls on they go to the goal's own threat.
- The TRUCK line says which it is: "AUTO (while it is winning)", "AUTO (about threat 12 here, until this build beats a boss)", "AUTO (at threat 30: it died here)".

### What it is worth

Every kit (the 36 builds at T4 and T5 from threat 16, eight plain kits from threat 0), flown with no truck to see where it dies, then with the Shoggoth and its truck on the same seeds. Seeds the rules were not tuned on.

| | gets home | leaves at threat | meat value kept a run | of what the run could earn |
|---|---|---|---|---|
| v0.9.72 (seeds 911 to 913) | 100% | 16.5 | 4,800 | 8% |
| v0.9.73, a build it has never driven (seeds 921 to 923) | 99% | 24.4 | 29,500 | 60% |
| v0.9.73, once it knows the build (seeds 921 to 923) | 97% | 24.9 | 31,300 | 63% |

The same kits die at threat 27.2 on average with no truck. "Kept" counts a death as a quarter of the haul. The old Shoggoth never died because it left long before anything could go wrong; the new one loses 1 to 3 runs in 100. On the plain kits alone (the early game) it is 100% home either way and 3,300 kept against 2,000.

By the replay's own measure (threat levels gained, a death counting a quarter), a truck call that knew how every boss fight ends scores 84%; the new calls score 83% once they know the build and 75% cold; the old ones 22%, under the 25% of never leaving at all.

**As in a career** (six builds, five runs each in a row from threat 16, the memory kept between them): the first run with a build left at threat 21 to 32; from the second run on most go deeper, some all the way. Deep Fryer Lard, which holds about 36: 21.3, then 31.8, 35.4, 31.9, 35.5. Not every run: Freezer Ion, which holds about 36 too, went 21.3, 23.3, 33.8, 24.4, 32.0 (it left one boss fight early and once for the crowd). Two of the 30 runs died; the one run after a death that reached its cap left 1.5 levels under the death and got home.

### The firing habits: 17 measured, none changed

On the 36 builds at T5 from threat 21 (two seeds) and the eight plain kits (three seeds), one habit changed at a time, in threat held against the pilot as it is:

| Habit | Finished builds | Plain kits |
|---|---|---|
| Panic bursts at 30% of a tank / 60% | +0.1 / -0.2 | 0.0 / 0.0 |
| Reload to 20% / 70% | +0.1 / 0.0 | 0.0 / 0.0 |
| Hold fuel for a boss on its way (60% / full) | +0.1 / +0.05 | 0.0 / 0.0 |
| A boss in reach counts as a panic | +0.2 | -0.2 |
| Elites x2, bosses x6 when choosing the aim | +0.15 | 0.0 |
| A shorter panic distance | +0.1 | -0.1 |
| Resume firing at 60% heat | 0.0 | -0.2 |
| Always push the heat in a panic | -0.2 | -0.15 |
| Never redline | -0.2 | -0.2 |
| Keep the angle unless another is 30% better | -0.1 | -0.05 |
| Ignore fuel reactions when picking a tank | +0.15 | -0.35 |
| Swap tanks for a 20% gain | +0.2 | 0.0 |
| In a long panic, go back to the calm heat cycle (3 s / 8 s) | 0.0 / 0.0 | 0.0 / 0.0 |

The standard error of each is about 0.1; nothing clears it on both benches. This is the third time these habits have come out flat (v0.9.43, v0.9.64).

### Also

- The lab's rows carry what AUTO would do, each boss fight (pools, first damage, when it reached the truck, how it ended) and, on request, the run twice a second.
- `LabBot` keeps the boss fights (`boss_fights`); `ShoggothRemote` files them (`_learn`, `_close`). `GameState`: `shog_mem`, `kit_signature`, `shog_rate`, `shog_learn`, `shog_died`, `shog_cap`, `remote_auto_trigger`.
- Tests: `tests/v0973_test` (45 checks); four older tests updated for the new defaults.

### Not done

- **The sheet's estimate is still ten levels low for a finished build**, and other things still read it: where a "comfort" run starts, what the 8-Ball thinks a kit holds when it plans, the career log's "holds". Only the Shoggoth's truck stopped trusting it.
- The Showroom's lab figures are flown with no truck and are unchanged.
- The crowd call still loses about 1 run in 100 to a crowd that turns too fast.

## What's new in v0.9.72 (five pieces)

**Orders count a set's fifth piece**
- A custom order's **SET PIECES** list stopped at 4. An ad asks for five pieces (the five-piece bonus), so a custom order made from an ad showed no count at all, and picking one could only take it down to 4. The list is now 2, 3, 4 and 5, the 5 says what the five-piece bonus does, and a second set's list goes as far (the two together still never ask for more pieces than the keystone leaves slots).
- **EQUIP BEST** with no order would not drop a set below the bonus it had reached, but it counted bonuses only up to four, so it could trade a fifth piece away for a little power. It now holds five.
- The words that said "up to 4" (the 8-Ball's CRAFT FOR THE ORDERS line, the guide, a tooltip) say what the game does: up to the count the order asks for, 5 for an ad.

**The Showroom, flown again**
- All 36 builds were flown again on the game as it stands: T5 and T4, and at T5 without the exotic, without the keystone, without the set and without the affixes. Three seeds each (601 to 603; it was two), 648 runs, none stuck (`tools/balance/ads0972.py`, `tools/showroom/builds0972.json`, `tools/balance/results/ads0972_fly_runs.csv`).
- Every ad's T4 and T5 lab figure, its exotic's gain and its channels are from these runs.
- T5: mean 32.1, from 26.2 to 36.7 (it was 32.0, 25.0 to 37.0). T4: mean 27.4, from 21.8 to 33.3.
- Nothing in the balance changed since v0.9.70, so most figures moved by 0.3 or less; the third seed is what moved the rest. The builds that moved half a level or more:

| build | was | now | change |
|---|---|---|---|
| oven_mitts_lard | 30.7 | 32.6 | +1.9 |
| potluck_hooch | 28.4 | 29.7 | +1.3 |
| bandolier_thermite | 25.0 | 26.2 | +1.2 |
| slow_cooker_lard | 33.2 | 34.0 | +0.8 |
| freezer_ion | 35.9 | 36.5 | +0.6 |
| nutcracker_ion | 29.4 | 30.0 | +0.6 |
| oven_mitts_rad | 28.8 | 29.3 | +0.5 |
| potluck_fryer | 30.8 | 30.3 | -0.5 |
| deep_fryer_fryer | 34.9 | 34.2 | -0.7 |

- What a part of a finished build is worth, on average, in threat levels held (it was last measured in v0.9.42): the set 6.1, the keystone 4.1, the affixes 4.0, the exotic 3.6.
- Bandolier Thermite is still the weakest ad (26.2). On Oven Mitts Rad the keystone costs the build 2.6 levels: it holds more with a plain part in that slot.
- Tests: `tests/v0972_test` (13 checks).

## Older releases

## What's new in v0.9.71 (the damage meter)

The damage readout is a meter now, the kind a raid has, not a line of text (survey dps0971).

**In the fight**
- A meter sits under the loot readout for the whole fight. One bar for each damage channel, the biggest on top: the top five, and the rest as OTHER. Each channel keeps one colour everywhere.
- A bar's length is that channel's share of the whole fight. The number beside it, and the big figure at the top, are damage a second over the last 5 s.
- The thin white line in each bar is that channel's share of what bosses took, so one look says whether the build that clears the field is also the one hurting the boss.
- **N** flips between all damage and what bosses took. **V** flips between channels and fuels (which tank's fuel did the damage). **M** hides the meter and shows it, and the game remembers. The wave line moves down to sit under the meter.
- The meter is the same when the Shoggoth flies.

**At the end**
- The result screen shows two meters side by side: the whole run, with total damage and the run's average damage a second, and what bosses took. The DAMAGE and ON BOSSES text lines are gone.
- The career log keeps each run's meter: a "damage by run" block under the runs table.

**Under it**
- Damage is now tallied by fuel as well as by channel (`Enemy.tally_fuel`, `Enemy.tally_fuel_boss`). Damage no fuel dealt counts as OTHER.
- `DpsMeter` (`scripts/ui/dps_meter.gd`) only draws; the numbers are the tally the result screen already used.
- Tests: `tests/v0971_test` (25 checks).

## What's new in v0.9.70 (four decisions)

The four things v0.9.69 left waiting, as answered in a survey (`survey/four0970`; brief `claude/design-brief-v0970-four-decisions.md`), and a long night in the lab: about 5,200 runs in `tools/balance/night0970.py`, six seeds for what shipped. The lab also found a way two Showroom builds could bring the game to a crawl, which is fixed.

### A fight that crawled (found, fixed)

**Bandolier Thermite and Potluck Hooch could slow a fight to a crawl** past threat 26, in half the seeds I flew: fights the lab finishes in five seconds ran for over two minutes and had to be cut off. Both have carried Napalm with a second fuel since v0.9.67, and the reactions that copy stacks (Inferno, Spatter) copied a share of a mutant's Napalm onto its neighbours, copies included. Copies of copies grew without end: one mutant carried 273,000 stacks.

- **A stack a reaction or a set has copied is not copied again** (Spatter, Inferno, the Isotope arc; Potluck already worked this way).
- **Stacks that land close together are kept as one lot** (same placer, within 0.1 s), so a long fight no longer tracks tens of thousands of them.
- The slowest of 1,768 fights now takes 21.5 ms of machine time for a second of fight (no drawing); before, 295, and 18 fights were cut off. The ten test builds average 5.2 (5.4 in v0.9.69).

It moves two ads: Freezer Napalm reads 34.8 (was 36.9), and Bandolier Thermite reads 25.0 on the Showroom's two seeds (was 29.4) and 28.2 on four others. Its v0.9.67 fix had leaned on the runaway. **It is the weakest ad again.**

### Mutations: a boss clause each, and seven new ones

| Mutation | New | Threat gained, six seeds, ten builds |
|---|---|---|
| Chilling | a chilled elite or boss bites 20% slower (after a bite that lands) | +0.9 |
| Spreading | (v0.9.69) one jump always lands on the boss | +0.5 on all 36 builds; five gain 1 or more, none loses 1 |
| Toxic | a second cloud forms on the boss; clouds burn 4 stacks (was 2) | +0.4 |
| Marked | a true multiplier, x1.4 (was +25% added to the pile) | +0.4 |
| Overkill | carries, doubled, to the toughest burning mutant within 300 px | +0.35 |
| Volatile | an elite or boss in the blast also loses 0.5% of its own health | +0.2 |
| Pent-Up | with a boss on the field the charge lasts 90 units (was 30) | 0.0 |
| Backfire | (v0.9.69) | +0.05 |
| Fixated | untouched, for scale | +1.1 |
| **Dregs** (new) | the last quarter of a tank hits +80% | +0.6 |
| **Opportunist** (new) | stacks hit +30% on slowed mutants | +0.15 |
| **Anvil** (new) | at full Fixated focus every 10th unit lands 4 stacks | +0.5 on top of Fixated |
| **Primed** (new) | the first 25 units from a full tank hit +60% | 0.0 |
| **Steady Aim** (new) | after 2 s without firing the next unit lands 12 stacks | 0.0 |
| **Culling** (new) | a burning mutant under 10% health dies at once | -0.1 |
| **Deadeye** (new) | the first unit to hit an elite or boss each second lands 4 more stacks | -0.2 |

**The target was about +1, what Fixated is worth. Only Chilling comes close.** The clauses turned five mutations from nothing or a loss into a small gain, and none of them costs a build a point. A second round with every number turned up (four seeds) moved almost none of them, so I shipped the versions that helped a little (Toxic, Marked, Overkill, Dregs, Culling) and left the rest. With bosses off the same mutations are worth more (Fixated +3.8, Deadeye, Dregs and Chilling +1.4), and on T3 and T4 kits less (Chilling +0.8, nothing else over +0.4). The best build with any one mutation holds 38.2, inside the 40 you allowed.

Chilling's first version made Oven Mitts Lard hold 55: slowing every one of a boss's turns stacked with that set's misses. It now slows only after a bite that lands.

### The mechanics nothing gave

- **Seven found a home** as the mutations above (Shatter is Culling, Primer is Primed, Steady aim, Slowed bonus is Opportunist, Deadeye, Anvil, Dregs).
- **Four are deleted**, code and all: Blood Line, the Backdraft Ring, Afterburner, Blood burns hotter.
- **Thirteen are kept and listed as unused** (`EffectMechanics.UNUSED`), with a test that they still work and that nothing gives them.
- None went onto an exotic besides Cracked Open's own change; that part of the answer is not done.

### Cracked Open

A mutant whose armor Thermite breaks is **cracked open for good: it takes 200% more from everything, as a true multiplier**. A boss is cracked open as soon as Thermite has its armor under half. The chain stays (4 links), and each link now shows a spark and the word CRACKED.

On the three kits (six seeds) it holds **30.1 against 28.0 with no exotic**. Forge Blast holds 30.3, Lance 31.0, Tempered 31.6. So it is a real exotic now, level with one of the others and 1 to 1.5 short of the best two. That is not the "level with the others" you asked for; four versions were flown (a boss opened by a jump, at half armor, from the first touch; every mutant at half armor) and none did better without becoming a plain damage bonus.

### Crafting and Refine

- **The Workbench has six more levels, 9 to 14.** Malevolent chance when crafting: 8.5% at level 8 as before, then 14, 22, 32, 44, 58 and **75% at level 14**. The rest shifts from Tuned to Mutated on the way. They cost what second-band levels cost elsewhere (Sprinkles and Scrap, steeply).
- **Refine's step up to Malevolent has the same line as crafting**: your best threat must be past 21, and the panel says so. Parts that are already Malevolent stay so.

### Checks run

- Six seeds for everything that shipped; the whole suite (109 tests) passes.
- Saves made by v0.9.67, v0.9.68 and v0.9.69 load and play a fight; their Malevolent parts and mutations are intact.
- Two unattended careers of 300 runs with the 8-Ball choosing every run and every hand working: no errors.
- Screenshots of the Workbench's bench page and Refine looked at. The "not yet" note on Refine is covered by a test, not seen on a screen.
- All 36 ads flown again; the Showroom's figures are from this build.

## What's new in v0.9.69 (the open items)

Balance and art are parked. This release works through everything else that was open, as answered in a survey (`survey/open0969`; the brief is `claude/design-brief-v0969-open-items.md` in the project). The measurements are in `tools/balance/open0969.py` (about 620 runs) and written up in `claude/reports-v0969-open-items.md`.

### The result screen

- **DAMAGE** now splits burning stacks by who placed them: gun stacks, set stacks, exotic stacks, reaction stacks, gear stacks, spread stacks. At most five channels are named; the rest is OTHER.
- **ON BOSSES**, a second line: what the bosses took, by the same channels.
- A channel and its number no longer part at the end of a line. I looked at the screen with a short, a long and the longest possible line (`dev/result_shot.tscn`); all fit.

### Crafting

**The Workbench crafts nothing above Mutated until your best threat is past 21**, the same line salvage has always had. Crafting had no line at all, so a high Workbench rolled Malevolent parts long before one could drop. It covers parts, set pieces and exotics, and the bench's odds page shows it. Refine's quality-up to Malevolent is **not** gated; that is a question for you.

### Three rules

- **Backfire** goes off when you let go of the trigger at 70% heat or hotter (once every 3 s), not on a lockout, and blasts 12 stacks (was 3). In the lab it is worth 0 to +3 where it cost 3.3.
- **Spreading**: with a boss on the field one of its two jumps always lands on the boss, however far away. On five finished builds it went from -0.1 to +1.5 on average (Hellmouth Napalm +6.2, Freezer Napalm +3.4, the other three -0.3 to -0.9; two seeds).
- **Cracked Open** is the chain reaction the survey chose: a break jumps to the weakest armor in reach and breaks it the same way, up to 4 in a row; a boss's armor loses 15% and stops it. The 30% crack of v0.9.68 is gone. **It still does not reach the other Thermite exotics**: 2, 4 and 8 links all landed within 0.4 of no chain at all on three kits (four seeds). Breaking armor in the crowd does not decide a run. One build wears it, Whole Hog Thermite (I said none did; that was wrong).

The other six mutations are unchanged. The survey asked for a boss clause on each; I stopped at the two the survey spelled out, because each of the rest is a design choice. Proposals are in the reports doc.

### The Showroom

- **New copy**: every set's pitch rewritten against the set as it is now (Meltdown's and Last Call's described rules they no longer have), and new taglines for the 20 exotics the ads use.
- Each ad says **how its damage lands in the lab** ("gun stacks 62%, reactions 38%") and **how to fire it**.
- Growing the pool to about 60 needs the build search, so it waits for balance.

### Cleanup

- **The test that always failed** (v0711) was wrong, not the game: it ordered a build that was retired into another, whose stills and blueprints the 8-Ball rightly goes for before it buys a pick.
- **`tools/run_tests.sh`** runs the suite four at a time with each test in its own user folder. That covers the tests that failed only side by side; one of them also timed real seconds and is now tolerant of a loaded machine. The whole suite passes: 108 ran, none failed.
- 239 lab result files from before v0.9.60 moved to `tools/balance/results/archive/`.
- This README keeps the last ten releases; the rest is in `HISTORY.md`.
- The lab's ledger and channel dial stay in the game's scripts, marked, with a test that they do nothing in a real fight.
- A stale comment said tempering was T4 only (it is T4 and T5).

### What the measurements said (nothing was changed for these)

- **The Saddle Tank** is on 26 of the 36 builds and is level for 19 of them (within 1.5 of a Rack). It costs a lot on five: both Oven Mitts builds (+14), Hellmouth Napalm (+5 on a Rack, +14 on a Carousel), Nutcracker Ion (+4), Deep Fryer Fryer (+4). The cause is one thing: **one mount means no fuel reactions at all**, and those five carry a second fuel that reacts well with the first. It is better than a Rack on two (Freezer Napalm, Hellmouth Hooch).
- **The Carousel at about 70** was that test's own boss rule (a cooked boss missing two bites in three). With the set as shipped it is 44. No bug.
- **The game before T5**, a plain kit with no set, keystone or exotic: the starter gun holds 6.4 and never kills the first boss (it comes at threat 5). T1 holds 9.7, T2 12.0, T3 12.3 to 13.2, T4 14.6 to 17.2, a perfect T4 17.5. The unlock lines are T2 at 6, T3 at 12, T4 at 16, T5 at 24. A plain T2 kit only just reaches T3's line, a plain T3 kit does not reach T4's from a cold start (it does from its usual head start), and nothing plain reaches 24: T5 needs a real build.
- **Three ways of firing** (as now, trigger down whenever heat allows, saving fuel and heat for bosses) held 32.1, 32.1 and 32.1 across all 36 builds; a hotter trigger held 31.8. The time spent firing barely moved (38 to 40%), so the knobs I had did not really change how much it fires: heat, fuel and targets decide that. The Shoggoth learns nothing new from this.
- **Automation** is one tab now (8-BALL: instructions, orders, loot filters, runs, the crew, workshop, kitchen, the Overseer, log). The truck call conditions show in two places (that tab and the fight's TRUCK CALL button) and are the same setting. I found nothing still split, reading the code; I have not played it.

## What's new in v0.9.68 (the mutation audit)

Two fixes left over from v0.9.67, then the audit of Spreading and the stacks gear places (`tools/balance/mut0968.py`, 280 runs; the tables are in `tools/balance/results/mut0968_report.md`).

### Last Call Rad

It was the lowest of the 36 finished builds. It now wears the **Flashpoint** keystone (was the Gatling Drum) and the **Half-Life Altar** exotic (was Critical Mass, which added nothing). Four seeds: 26.5 to **29.3**. On the Showroom's two seeds it holds 29.7, so no finished build is under 28.5 any more. Its haul bonus is untouched.

### Cracked Open: changed, not fixed

Armor Thermite breaks now also **cracks 30% of the armor off everything within 160 px** (half that on a boss). In the lab that is worth +0.2 to +0.9 threat on the three kits that wore it, which is inside the spread between seeds. Nothing else moved it either: a longer or stronger +200%, the bonus kept on bosses for good, more bite on armor under half, a wider or longer stun (about 200 runs, `fix0967.py` round5 and round6; only the last round's table was kept). Two things the lab did show:

- **Its +200% is added to the build's other bonuses, not multiplied.** A finished build already carries a large pile of bonuses there, so the exotic's is a small slice of it.
- **It pays after the armor is gone**, and on Hot Plate's and Bandolier's home maps armor is about nine tenths of the damage dealt.

It needs a new rule, not new numbers. That is a design choice for a survey.

### The mutation audit

Ten finished builds, each flown with one mutation on one part, against the same build without it (two seeds, bosses on):

| Mutation | Threat gained (mean of ten) | Builds moved a point or more | Share of the build's damage it becomes |
|---|---|---|---|
| Fixated | **+1.1** | 3 (Hellmouth Napalm +3.2, Grease Napalm +3.5) | (a multiplier) |
| Chilling | +0.3 | 2 | (a slow) |
| Spreading | -0.1 | 2 | 7.8% |
| Toxic | -0.1 | 0 | 0.8% |
| Volatile | -0.1 | 1 | 5.8% |
| Pent-Up | -0.2 | 1 | (a multiplier) |
| Marked | -0.2 | 2 | (a multiplier) |
| Overkill | -0.4 | 2 | 2.7% |
| Backfire, as the pilot played it | **-3.3** | 4 (Freezer Napalm -15.9) | none |
| Backfire, pilot cooling as usual | 0.0 | 0 | none |

1. **Eight of the nine mutations are worth nothing on a finished build.** Only Fixated pays, and mostly on builds that hold one fuel on the trigger.
2. **Spreading, Volatile and Overkill do move damage** (8%, 6% and 3% of everything dealt) **and it buys no threat.** They land on the crowd, and the crowd is not what ends a run: the boss is. This is the same finding as the channel lab from the other side.
3. **Turning them up does not help.** Toxic and Volatile at five times their strength: -0.2 and +0.2. Spreading at five times copies a dead mutant's whole burn onto two more; the stacks multiply and 12 of 20 runs ground to a halt, so that one is not a number, it is a warning.
4. **Backfire was costing 3.3 threat levels because of how it was flown.** The pilot (the Shoggoth's too) rode the heat into the lockout to set the blast off, and the lockout is worth far more than three stacks. **Fixed: it now cools as usual with Backfire worn**, which makes Backfire worth exactly nothing instead of a loss.
5. **Gear stacks: one build of ten has any.** Tesla Ion's ARC places 44% of its damage as chained stacks. Freezer Napalm deals 44% as blasts. The other eight have no gear stacks at all.

### What is open

- Cracked Open needs a redesign.
- The mutations need a decision: make them matter against bosses, make them matter earlier (they may be worth more on unfinished builds; the audit only flew finished ones), or leave them as flavour.
- Still open from before: multipliers for stack ticks, the Saddle Tank holding single-tank builds back, about 25 orphan mechanics, unused parts drawings, part icons.

## What's new in v0.9.67 (the under performers)

The channel lab named eleven finished builds that fall behind. A survey picked which to fix and how (`survey/fixes0967`: the three stuck at the first boss, the four Lancers, the three others under 29; land them in the middle, aim at bosses, leave the top alone, one release). Every change was sized in the lab first (`tools/balance/fix0967.py`, about 560 runs; tables in `tools/balance/results/fix0967_*_runs.csv`).

### Before and after

Finished (T5) builds, bosses on, flown to the pig's death from threat 16, four seeds:

| Build | Before | After | What changed |
|---|---|---|---|
| Bandolier Thermite | 23.9 | 29.6 | carries Napalm and Hooch (was Hooch and Ion); exotic Spray (was Cracked Open) |
| Oven Mitts Lard | 25.9 | 31.4 | the set (below) |
| Oven Mitts Rad | 27.1 | 29.0 | the set (below) |
| Potluck Hooch | 27.4 | 31.3 | carries Napalm and Thermite (was Lard and Thermite); exotic Rocket Vent (was Redline) |
| Meltdown Ion | 27.9 | 31.7 | the set; exotic Pulse |
| Hot Plate Thermite | 28.4 | 31.2 | exotic Lance (was Cracked Open) |
| Tesla Hooch | 28.6 | 31.9 | the set; exotic Kick |
| Meltdown Hooch | 29.2 | 30.8 | the set |
| Tesla Ion | 29.3 | 31.8 | the set |
| Glacier Thermite | 29.7 | 31.6 | exotic Tempered (was Cracked Open) |

The ten averaged 27.7 and now average 31.0. Across all 36 builds (two seeds) the lowest but one is 28.5, the mean 32.0 and the top still 37.0; no build above the middle was touched.

### The three sets

- **Oven Mitts, COOKED.** It cancelled about 98% of bites, which made the build immortal with bosses off and useless against a boss. Now it cancels **at most one mutant every 3 s**, and **a boss carrying 30 stacks misses three bites in five**. With bosses off the builds now die at threat 32 to 40 (they reached the lab's cap of 100).
- **Meltdown, three pieces.** Besides +25% from every fuel, **every stack the gun lands on an elite or a boss hits twice as hard**. Raising the +25% did nothing in the lab (it is pooled with the build's other conditional bonuses and capped), so the bonus went on the gun's own stacks.
- **Tesla, ARC.** **A link with no mutant to jump to arcs back onto the mutant that was hit, at half strength.** A boss alone at the truck used to waste all six links. On a Flashpoint gun the arc back lands at once, like its volleys.

### The result screen

A **DAMAGE** line says how the run's damage landed: `STACKS 62%   FLASHPOINT 21%   BLASTS 9% ...`, largest first (stacks, Flashpoint, blasts, reactions, exotic, set, gear, overkill).

### The Showroom

Its lab figures were from before the v0.9.63 waves. All 36 builds were flown again at T4 and T5 and without their exotic (start at threat 16, was 20), so the threat held and the exotic's worth on every ad are current.

### What the lab said no to, and what is left

- **A second tank for Oven Mitts Lard** (the survey's pick) was not added: with it the build holds 40 to 50, and 67 on a Carousel. The Saddle Tank is what holds both Oven Mitts builds back; the set change alone lands Lard at 31.4.
- **The arc back does nothing for Tesla Hooch** by itself (28.6 either way); its gain is the Kick exotic.
- **Cracked Open** (Thermite, filter) was the exotic of three of the ten and was the weakest Thermite exotic, or tied for it, in each. The builds moved off it; the exotic itself is unchanged and still weak.
- **Last Call Rad** was measured, not fixed. Flown by the Shoggoth to an extraction at threat 22 it brings home 16 to 19% more meat value than the other two Rad builds (17,500 against 14,600 and 15,100), and it holds 26.0, the lowest of the 36. Last Call Fryer brings home 5% more than Potluck Fryer and 27% less than Deep Fryer Fryer.
- **Not done:** the audit of Spreading and gear stacks, and multipliers for stack ticks (the survey said later).

## What's new in v0.9.66 (the five channels)

The audit said damage lands down a few channels. This lab opens them up (`tools/balance/dmg0966.py`, about 330 runs; every table is in `tools/balance/results/dmg0966_report.md`). The 36 finished Showroom builds, with bosses (as played) and without, two seeds. Lab runs now record:

- **the channel** each point of damage landed down: burning stacks, Flashpoint, blasts, the exotic's own damage, reactions, and two that the first audit missed because they set a pool directly: a **set's own** damage and a **part's own** (executes, a share of a shell);
- for burning stacks, **who placed the stacks**: the gun, gear (vents, bursts, pools, chains), Spreading, the set, the exotic, or a reaction;
- **what the multipliers make** of a stack's tick or a Flashpoint volley;
- **which pool** it came off (shield, armor, health), **what bosses took**, and **what was wasted** past a mutant's death;
- **the dial**: each channel a build uses, doubled, and what that is worth in threat.

### What the channel lab found

1. **Threat held follows bosses killed, almost exactly** (correlation 0.85). The twelve builds that hold 33 or more kill 2.3 of the 3.3 bosses they meet. The eleven that hold under 29 kill 1.2 of 1.9. The three weakest (Bandolier Thermite and both Oven Mitts) kill none: they die to the first boss they meet. Bosses take only 7% of a build's damage, and decide the run.
2. **Doubling a channel is worth about one and a half threat levels**: Flashpoint +1.8, stacks +1.4, reactions +1.2, with a spread of 1 to 2 either way. It is worth far more to a build stuck under a boss: Bandolier Thermite's stacks doubled is +5.3 and Oven Mitts Rad's +9.7, because that is what gets them past it.
3. **Stacks are almost all the gun's.** Of the 24 builds that burn with stacks, 16 place over 95% of them with the gun. Sets place a real share only for Potluck (48 to 56%) and Hot Plate (7 to 14%); a reaction (Spatter) places 44% for Moonshine Run Lard; gear places 8% for Tesla Ion. **No finished build gets stacks from Spreading**, and gear's vents, bursts, pools and chains are nearly absent.
4. **Stacks and Flashpoint scale in opposite ways.** Every Flashpoint build has a x3.0 to x4.8 multiplier on each volley. Fourteen of the 24 stack builds have no multiplier on a tick to speak of (x1.00 to x1.04); nine have x1.09 to x2.4, and Oven Mitts Rad x4.15 (Rad Syrup's aging is x1.5 of that). A stack build's damage comes from how many stacks it places and what each is worth, set before it lands; a Flashpoint build's comes from multipliers at the moment it lands.
5. **The hidden channels are big where they exist.** Hot Plate Napalm deals 88% of its damage as its exotic's own (the first audit showed it as all stacks), and it is the one build that spends most of its damage on bosses: 55%. Nutcracker's set does 60% of Nutcracker Thermite's damage and 26% of Nutcracker Ion's. Thermal shock makes reactions 38% of Bandolier Napalm's damage and 50% of Bandolier Thermite's.
6. **Builds spend their damage on very different pools.** Eight builds put over 85% into armor (both Boiler Rooms, both Nutcrackers, both Bandoliers, Hot Plate Thermite, Oven Mitts Rad). The Teslas, Meltdowns and Freezers put about half into shields. Flashpoint builds put about half into health.
7. **How well a fuel suits what it hits varies more than ten times over.** For each point of raw damage, Tesla Ion takes 3.2 off pools and Oven Mitts Lard 0.28 (lard into armor). Yet this does not predict threat held (correlation -0.06): the Lancers have the best match (2.0 on average) and hold the least (29.3).
8. **Waste is a blast and Flashpoint thing.** Raw damage landing past a mutant's death: 23% for Freezer Ion, 24% for Hellmouth Hooch, about 10% for Flashpoint builds, 4% for stack builds.

### The weaker builds, as the channels show them

| Build | Threat | Bosses killed / met | What the channels say |
|---|---|---|---|
| Bandolier Thermite | 22.9 | 0 / 1 | Half stacks, half reactions, 88% into armor. Spends 21% of its damage on the one boss and loses. Stacks doubled: +5.3. |
| Oven Mitts Rad | 24.8 | 0 / 1 | All gun stacks with the biggest tick multiplier (x4.15); 91% into armor. Stacks doubled: +9.7. |
| Oven Mitts Lard | 25.0 | 0 / 1 | All gun stacks, no multiplier, 78% into armor at 0.28 a point: the worst fuel match there is. Stacks doubled: -0.2. |
| Last Call Rad | 26.0 | 1.5 / 2 | Reactions 54%, stacks 37%, exotic 9%. Each doubled is about +1.2. |
| Meltdown Ion, Tesla Ion | 27.5, 28.3 | 1.5 / 2 | Gun stacks into shields with a good fuel match (2.8, 3.2). Stacks doubled: +3.2 each, the most of any build not stuck at its first boss. |
| Potluck Hooch | 28.1 | 2 / 2 | Reactions 55%; half its stacks are the set's. |
| Hot Plate Thermite | 28.5 | 2 / 2 | All stacks, 94% into armor, a x1.04 tick. |
| Tesla Hooch, Meltdown Hooch, Glacier Thermite | 28.7 to 28.8 | 1.5 / 2.5 | Flashpoint. Doubled: +2.1, +3.1, +4.2. |

Four of these eleven are Lancers (of six Lancers in all).

### The channel lab: every build (sorted by threat held with bosses)

"Off pools per raw" is damage taken off pools for each point of raw damage. "A channel doubled" is threat gained with bosses on.

| Build | Threat held | Bosses killed / met | Damage lands as | Stacks placed by | Multipliers | Shield / armor / health | Off pools per raw | A channel doubled |
|---|---|---|---|---|---|---|---|---|
| deep_fryer_lard | 37.0 | 3.0 / 4.0 | flashpoint 100% |  | volley x3.85 | 2 / 47 / 51 | 1.32 | flashpoint +1.9 |
| freezer_napalm | 36.9 | 2.5 / 3.5 | stacks 54%, blasts 44% | gun only | tick x1.00 | 48 / 22 / 30 | 1.52 | stacks +0.1, blasts -0.9 |
| deep_fryer_fryer | 35.5 | 2.5 / 3.5 | stacks 100% | gun only | tick x1.00 | 3 / 30 / 67 | 0.52 | stacks +0.7 |
| freezer_ion | 35.4 | 2.5 / 3.5 | blasts 59%, stacks 40% | exotic 6% | tick x1.00 | 56 / 17 / 27 | 2.15 | stacks +0.9, blasts +0.7 |
| potluck_fryer | 35.4 | 2.0 / 3.0 | stacks 100% | set 56%, reaction 11% | tick x1.00 | 2 / 37 / 60 | 1.12 | stacks -1.1 |
| hellmouth_hooch | 35.0 | 3.0 / 3.5 | exotic's own 55%, stacks 45% | gun only | tick x1.00 | 11 / 74 / 16 | 0.83 | stacks -0.5, exotic's own +0.2 |
| test_kitchen_fryer | 34.1 | 2.0 / 3.0 | reactions 91%, stacks 9% | gun only | tick x1.00 | 8 / 77 / 16 | 1.18 | stacks +0.1, reactions +0.2 |
| whole_hog_napalm | 33.8 | 2.5 / 3.0 | flashpoint 100% |  | volley x3.75 | 4 / 33 / 63 | 1.11 | flashpoint +2.6 |
| bandolier_napalm | 33.4 | 2.0 / 3.0 | stacks 62%, reactions 38% | gun only | tick x1.00 | 3 / 94 / 3 | 1.20 | stacks +0.2 |
| moonshine_run_lard | 33.4 | 2.0 / 3.0 | stacks 52%, reactions 48% | reaction 44% | tick x1.30 | 20 / 56 / 24 | 1.09 | stacks +0.1, reactions -0.0 |
| hot_plate_napalm | 33.3 | 2.0 / 3.0 | exotic's own 88%, stacks 12% | set 14% | tick x1.09 | 0 / 0 / 100 | 1.01 | stacks -0.1 |
| slow_cooker_lard | 33.2 | 2.0 / 3.0 | flashpoint 100% |  | volley x4.29 | 4 / 24 / 73 | 0.56 | flashpoint +2.3 |
| glacier_napalm | 32.7 | 2.5 / 3.0 | flashpoint 100% |  | volley x3.55 | 2 / 32 / 66 | 1.22 | flashpoint +1.3 |
| nutcracker_thermite | 32.7 | 2.0 / 3.0 | set's own 60%, flashpoint 40% |  | volley x3.04 | 0 / 99 / 1 | 1.52 | flashpoint +0.3 |
| slow_cooker_thermite | 32.6 | 2.0 / 3.0 | flashpoint 100% |  | volley x3.72 | 3 / 29 / 68 | 0.88 | flashpoint +2.1 |
| grease_napalm | 32.5 | 2.0 / 3.0 | flashpoint 100% |  | volley x3.77 | 15 / 68 / 17 | 1.12 | flashpoint +0.3 |
| grease_thermite | 32.2 | 2.0 / 3.0 | flashpoint 100% |  | volley x3.77 | 10 / 69 / 21 | 0.94 | flashpoint +0.4 |
| whole_hog_thermite | 31.9 | 2.0 / 3.0 | flashpoint 100% |  | volley x4.81 | 3 / 27 / 70 | 0.83 | flashpoint +1.6 |
| moonshine_run_rad | 31.1 | 2.0 / 3.0 | reactions 52%, stacks 48% | gun only | tick x2.42 | 15 / 57 / 28 | 1.27 | stacks +1.6, reactions +1.5 |
| boiler_room_lard | 31.1 | 2.0 / 3.0 | stacks 100% | gun only | tick x1.00 | 0 / 98 / 1 | 1.95 | stacks +1.1 |
| hellmouth_napalm | 30.9 | 1.5 / 2.5 | stacks 100% | gun only | tick x1.00 | 15 / 46 / 39 | 0.36 | stacks +2.5 |
| test_kitchen_rad | 30.8 | 2.0 / 3.0 | reactions 91%, stacks 9% | exotic 10% | tick x1.29 | 8 / 66 / 27 | 1.23 | stacks -1.1, reactions +2.0 |
| last_call_fryer | 30.7 | 2.0 / 3.0 | stacks 50%, reactions 50% | gun only | tick x1.00 | 13 / 55 / 31 | 1.23 | stacks +2.0, reactions +1.9 |
| boiler_room_hooch | 29.7 | 2.0 / 2.5 | stacks 75%, exotic's own 25% | gun only | tick x1.00 | 1 / 96 / 3 | 0.98 | stacks +0.8, exotic's own -0.5 |
| nutcracker_ion | 29.6 | 2.0 / 2.0 | stacks 74%, set's own 26% | gun only | tick x1.20 | 1 / 96 / 3 | 2.25 | stacks +2.1 |
| meltdown_hooch | 28.8 | 1.5 / 2.5 | flashpoint 96% |  | volley x3.37 | 49 / 15 / 37 | 0.99 | flashpoint +3.1 |
| glacier_thermite | 28.7 | 1.5 / 2.5 | flashpoint 100% |  | volley x4.79 | 2 / 22 / 76 | 0.85 | flashpoint +4.2 |
| tesla_hooch | 28.7 | 1.5 / 2.5 | flashpoint 97% |  | volley x3.50 | 57 / 9 / 34 | 1.09 | flashpoint +2.1 |
| hot_plate_thermite | 28.5 | 2.0 / 2.0 | stacks 100% | set 7% | tick x1.04 | 1 / 94 / 4 | 1.70 | stacks +0.9 |
| tesla_ion | 28.3 | 1.5 / 2.0 | stacks 83%, exotic's own 17% | gear 8% | tick x1.20 | 53 / 9 / 37 | 3.22 | stacks +3.2, exotic's own +1.0 |
| potluck_hooch | 28.1 | 2.0 / 2.0 | reactions 55%, stacks 45% | set 48%, reaction 11% | tick x1.00 | 2 / 26 / 71 | 0.98 | stacks +1.2, reactions +1.7 |
| meltdown_ion | 27.5 | 1.5 / 2.0 | stacks 100% | gun only | tick x1.72 | 45 / 12 / 43 | 2.77 | stacks +3.2 |
| last_call_rad | 26.0 | 1.5 / 2.0 | reactions 54%, stacks 37%, exotic's own 9% | gun only | tick x1.23 | 16 / 35 / 49 | 1.04 | stacks +1.1, exotic's own +0.0, reactions +1.3 |
| oven_mitts_lard | 25.0 | 0.0 / 1.0 | stacks 100% | gun only | tick x1.00 | 7 / 78 / 16 | 0.28 | stacks -0.2 |
| oven_mitts_rad | 24.8 | 0.0 / 1.0 | stacks 100% | gun only | tick x4.15 | 2 / 91 / 7 | 0.81 | stacks +9.7 |
| bandolier_thermite | 22.9 | 0.0 / 1.0 | stacks 50%, reactions 50% | gun only | tick x1.15 | 2 / 88 / 10 | 1.27 | stacks +5.3, reactions +1.0 |

### Caveats of the channel lab

- Two seeds a build: differences under about 1 threat are noise, and so is most of the dial for a single build (it ranges from -1.1 to +9.7). Read the dial across groups of builds.
- The dial does not reach damage that sets a pool directly (a set's own, a part's own, Thermal shock and some exotics' effects), so those channels were not doubled.
- "Left on a dead mutant" (stacks still burning when it dies) is recorded but not used above.
- Damage shares are over a whole run, so they lean toward the last minutes, when mutants are toughest.

### Changed in the game

Nothing in play. Every stack entry carries a byte saying who placed it, and effects that set a pool directly go through `Enemy.lab_cut`, which in a real fight only sets the pool. `tests/v0966_test.gd`: 12 checks.

## What's new in v0.9.65 (the damage audit)

One lab, about 1,220 runs (`tools/balance/dmg0965.py`; every table is in `tools/balance/results/dmg0965_report.md`). The 36 Showroom builds the lab keeps (18 sets, two each), flown to the pig's death by the Shoggoth's pilot, two seeds:

- **five stages of gear**: T1 and T2 with no set or keystone, T3 and T4 with both, then the finished T5 build with its exotic;
- **the finished build with one thing taken away**: the exotic, the set, the keystone, the affixes, reactions, or all of them;
- **the finished build with +20% fuel damage**;
- each stage **with bosses** (as played) and **without** (so a run measures the build against the waves alone).

Lab runs now record what the mutants took, by how it landed (`Enemy.ledger`).

### What the audit found

1. **With bosses on, every finished build ends in the same place.** They hold 22.9 to 37.0 threat (mean 31, spread 3). Without bosses the same builds hold 26 to 57 (spread 6; Oven Mitts aside, see below). A run ends at the boss it cannot kill, so the bosses at 25, 30 and 35 decide where a finished build stops, more than its damage does.
2. **Damage is worth very little threat.** +20% fuel damage is +0.3 threat on average (inside the noise of two seeds). All of a build's pieces together (bare lanes to finished) are worth 13.5 threat levels and about 25 times the damage. Mutant pools grow geometrically with threat, so damage has to multiply to move a build at all.
3. **The set is the biggest piece, then the rest about equally.** Median threat lost without it: set 5.3, keystone 4.1, exotic 4.0, affixes 3.7, reactions 0. Each of the first four is also about a 60 to 70% cut in damage dealt.
4. **Reactions matter to ten builds.** 24 of the 36 mount one tank, and a reaction needs two fuels. On the ten three-tank builds (all Jugglers) reactions are worth 3.8 threat.
5. **Tier 3 to tier 4 is nearly flat.** T2 to T3 (the set and keystone arrive) is +7 threat; T3 to T4 is +1.8; T4 to finished is +11. A tier and a quality step by themselves buy little: the pieces do.
6. **Jugglers are late.** With set and keystone at T3 they hold 16.6 where the other styles hold 22 to 25, and 18.7 at T4 for 24 to 26. They catch up only as finished builds (33.6 for a field mean of 34.3).
7. **The sheet's DPS does not predict any of this.** It ranks finished builds from 1k to 36k; its correlation with threat held is 0.36. Damage actually dealt per second of fire is 8 to 2,200 times the sheet's figure, because the sheet does not count what sets, keystones, exotics and reactions add.
8. **How damage lands differs by build, not by style.** Eleven builds deal everything as burning stacks, twelve everything as Flashpoint, two (Freezer) partly as blasts, four partly as their exotic's own damage (Hellmouth Hooch 55%), and eight of the ten Jugglers about half as reactions (both Test Kitchen builds 91%).

### Outliers in the audit

- **Oven Mitts never dies to the waves.** Its bonus removes a mutant that reaches the truck with enough stacks on it. With waves of at most four, almost every mutant arrives burning, so about 98% of bites are cancelled and both builds ran to the lab's cap (threat 100) with bosses off. With bosses on they are the second and third weakest (25.0 and 24.8), because a boss is not cancelled. v0.9.63 made this worse by reading the rule at the bite, after the mutant's wait in the fire; this build reads it at arrival again (below), which does not change the result. The set needs a look.
- **Hot Plate Napalm** holds 57 without bosses and 33 with: its exotic alone is worth 29 threat against the waves.
- **Bandolier Napalm** holds 51 without bosses and 33.5 with. Its exotic cancels every other bite from a stuck mutant, which halves the hearts it loses.
- **Bandolier Thermite** is the weakest as played (22.9), and **Last Call Rad** the weakest against the waves (26.1).
- **Nutcracker Thermite** deals the most damage per second of fire (14M, the field's median is 0.8M) and holds an average 33.3: dealing more did not hold more. (I have not traced where that damage goes.)

### The audit's builds (sorted by threat held with bosses)

Threat columns T1 to Finished are without bosses. The last five columns are the threat lost when that piece is taken off the finished build.

| Build | Style | Tanks | T1 | T3 | T4 | Finished | With bosses | Damage a second of fire | Lands as | Set | Exotic | Keystone | Affixes | Reactions |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| deep_fryer_lard | Brawler | lard | 13.3 | 24.3 | 25.6 | 38.3 | 37.0 | 1.9M | flashpoint 100% | -3.4 | -6.9 | -5.3 | -2.9 | +0.0 |
| freezer_napalm | Miser | napalm | 11.7 | 23.1 | 24.5 | 42.7 | 36.9 | 445k | stacks 63%, blasts 37% | -11.8 | -11.8 | -1.4 | -2.7 | +0.0 |
| deep_fryer_fryer | Brawler | fryer | 12.2 | 24.8 | 26.0 | 35.8 | 35.5 | 848k | stacks 100% | -9.8 | -5.5 | -2.7 | -3.5 | +0.0 |
| freezer_ion | Miser | ion | 11.0 | 24.4 | 24.7 | 36.5 | 35.4 | 646k | blasts 63%, stacks 37% | -10.1 | -4.1 | -3.8 | -0.9 | +0.0 |
| potluck_fryer | Juggler | fryer+lard+thermite | 12.0 | 17.1 | 19.1 | 37.2 | 35.4 | 768k | stacks 100% | -12.6 | -10.6 | -4.0 | -11.1 | -3.5 |
| hellmouth_hooch | Furnace | hooch | 13.1 | 27.1 | 28.0 | 34.6 | 35.0 | 1.8M | exotic 55%, stacks 45% | -5.8 | -1.8 | -5.5 | -0.5 | +0.0 |
| test_kitchen_fryer | Juggler | fryer+hooch+thermite | 12.5 | 17.6 | 20.5 | 36.8 | 34.1 | 2.1M | reactions 91%, stacks 9% | -11.2 | -5.6 | -10.8 | -10.2 | -8.4 |
| whole_hog_napalm | Brawler | napalm | 13.9 | 26.3 | 27.9 | 36.4 | 33.8 | 2.0M | flashpoint 100% | -3.7 | -4.7 | -11.3 | -5.9 | +0.0 |
| bandolier_napalm | Juggler | napalm+thermite+ion | 13.0 | 15.9 | 17.2 | 51.2 | 33.5 | 575k | stacks 100% | -23.9 | -23.1 | -15.1 | -11.0 | -6.2 |
| moonshine_run_lard | Juggler | lard+hooch+thermite | 13.2 | 17.8 | 20.3 | 34.6 | 33.4 | 522k | stacks 54%, reactions 46% | -8.0 | -4.5 | -0.3 | -5.1 | -3.1 |
| hot_plate_napalm | Furnace | napalm | 12.1 | 21.7 | 23.3 | 57.3 | 33.3 | 198k | stacks 100% | -12.2 | -29.5 | -7.3 | -5.3 | +0.0 |
| slow_cooker_lard | Miser | lard | 11.5 | 23.1 | 25.7 | 36.8 | 33.2 | 508k | flashpoint 100% | -4.1 | -5.2 | -5.4 | -3.2 | +0.0 |
| glacier_napalm | Miser | napalm | 11.8 | 23.5 | 25.7 | 35.3 | 32.7 | 943k | flashpoint 100% | -5.3 | -3.9 | -7.5 | -4.5 | +0.0 |
| nutcracker_thermite | Lancer | thermite | 12.4 | 22.4 | 24.5 | 33.3 | 32.7 | 14.1M | flashpoint 100% | -5.1 | -4.5 | -4.1 | -3.9 | +0.0 |
| slow_cooker_thermite | Miser | thermite | 10.3 | 21.0 | 23.4 | 36.0 | 32.6 | 604k | flashpoint 100% | -8.3 | -5.6 | -9.9 | -5.4 | +0.0 |
| grease_napalm | Brawler | napalm | 13.9 | 26.9 | 27.1 | 34.1 | 32.5 | 1.9M | flashpoint 100% | -3.1 | -4.1 | -7.2 | -3.3 | +0.0 |
| grease_thermite | Brawler | thermite | 13.4 | 24.1 | 26.1 | 32.6 | 32.2 | 916k | flashpoint 100% | -3.8 | -1.5 | -5.8 | -3.3 | +0.0 |
| whole_hog_thermite | Brawler | thermite | 12.9 | 23.2 | 25.1 | 32.8 | 31.9 | 1.1M | flashpoint 100% | -2.5 | -1.6 | -7.9 | -6.6 | +0.0 |
| moonshine_run_rad | Juggler | rad+hooch+thermite | 11.6 | 17.3 | 19.4 | 31.4 | 31.1 | 327k | reactions 52%, stacks 48% | -10.0 | -1.9 | +0.7 | -5.8 | -2.4 |
| boiler_room_lard | Furnace | lard | 12.1 | 21.3 | 22.1 | 31.0 | 31.1 | 2.9M | stacks 100% | -3.0 | -4.8 | -2.4 | -1.7 | +0.0 |
| hellmouth_napalm | Furnace | napalm | 12.9 | 22.2 | 25.0 | 37.3 | 30.9 | 333k | stacks 100% | -7.5 | -12.4 | -2.7 | -6.7 | +0.0 |
| test_kitchen_rad | Juggler | rad+hooch+thermite | 12.2 | 17.2 | 20.0 | 30.2 | 30.8 | 905k | reactions 91%, stacks 9% | -7.9 | -0.1 | -6.3 | -7.6 | -7.2 |
| last_call_fryer | Juggler | fryer+hooch+thermite | 13.0 | 15.1 | 17.3 | 31.6 | 30.7 | 471k | stacks 51%, reactions 49% | -5.4 | -5.4 | -5.0 | -6.5 | -2.7 |
| boiler_room_hooch | Furnace | hooch | 12.5 | 25.3 | 26.4 | 29.8 | 29.7 | 1.4M | stacks 76%, exotic 24% | -3.5 | -1.1 | -1.9 | -2.8 | +0.0 |
| nutcracker_ion | Lancer | ion | 12.1 | 21.9 | 22.3 | 30.2 | 29.6 | 1.3M | stacks 100% | -3.9 | -2.4 | -4.2 | -1.6 | +0.0 |
| meltdown_hooch | Lancer | hooch | 11.3 | 20.6 | 23.5 | 30.8 | 28.8 | 1.0M | flashpoint 96% | -3.6 | -1.7 | -2.4 | -3.3 | +0.0 |
| glacier_thermite | Miser | thermite | 10.4 | 19.6 | 22.4 | 31.2 | 28.7 | 457k | flashpoint 100% | -5.2 | -1.3 | -5.1 | -4.2 | +0.0 |
| tesla_hooch | Lancer | hooch | 11.4 | 20.8 | 23.7 | 29.5 | 28.7 | 969k | flashpoint 97% | -4.2 | +0.2 | -2.7 | -2.7 | +0.0 |
| hot_plate_thermite | Furnace | thermite | 12.1 | 24.5 | 26.3 | 28.5 | 28.5 | 878k | stacks 100% | -3.6 | +0.5 | -1.2 | -2.6 | +0.0 |
| tesla_ion | Lancer | ion | 11.5 | 22.8 | 24.2 | 30.1 | 28.3 | 985k | stacks 86%, exotic 14% | -6.4 | -1.0 | -4.1 | -3.5 | +0.0 |
| potluck_hooch | Juggler | hooch+lard+thermite | 12.1 | 17.6 | 18.5 | 28.7 | 28.1 | 525k | reactions 56%, stacks 44% | -5.6 | -2.0 | -3.2 | -6.0 | -1.6 |
| meltdown_ion | Lancer | ion | 11.4 | 21.7 | 23.7 | 28.7 | 27.5 | 633k | stacks 100% | -5.0 | -0.2 | -3.3 | -2.1 | +0.0 |
| last_call_rad | Juggler | rad+hooch+thermite | 11.6 | 14.8 | 17.2 | 26.1 | 26.0 | 163k | reactions 55%, stacks 36%, exotic 9% | -3.9 | +0.3 | -0.9 | -5.6 | -2.1 |
| oven_mitts_lard | Brawler | lard | 12.9 | 100.0 | 100.0 | 100.0 | 25.0 | 125k | stacks 100% | -76.1 | +0.0 | +0.0 | +0.0 | +0.0 |
| oven_mitts_rad | Brawler | rad | 11.7 | 100.0 | 100.0 | 100.0 | 24.8 | 205k | stacks 100% | -79.4 | +0.0 | +0.0 | +0.0 | +0.0 |
| bandolier_thermite | Juggler | thermite+hooch+ion | 12.8 | 15.7 | 18.0 | 28.3 | 22.9 | 331k | stacks 58%, reactions 42% | -5.2 | -0.1 | -0.5 | -2.8 | -0.8 |

### Changed in the game

- **Oven Mitts reads a mutant when it reaches the truck**, as it did before v0.9.63's bite clock. v0.9.63 read it at the bite, after the mutant had stood in the fire waiting its turn.
- Nothing else in play changed. Lab runs count damage by source; a real fight counts nothing.
- `tests/v0965_test.gd`: 4 checks.

## What's new in v0.9.64 (the cone's outline; the Shoggoth after the rework)

- **The cone's outline reaches where the cone does.** The dashed outline is drawn on the pig, and since v0.9.63 the pig is drawn at two thirds of the field's scale (to stay pixel for pixel), so the outline stopped at two thirds of the real range. It is drawn 1.5 times bigger now (`Flamethrower.FX`). The same fix for the plain particle flame and its glow (FIRE off). The live fire was already right.
- **The Shoggoth plays fuel reactions.** It used to swap tanks only when one ran dry or another was half again better, so reactions happened by accident. Now a tank counts for more by the share of the mutants in reach it would set a reaction off on, and it may swap for that every 2 s (`LabBot.react_bonus` 3, `react_cd` 2). Measured (`tools/balance/pilot0964.py`):

| Kits | Reactions a minute, before / after | Threat held |
|---|---|---|
| Plain two-tank kits, 7 fuel pairs, T3 and T4 | 15 / 43 | +0.28 (se 0.10) |
| The six Showroom builds with three tanks, T5 | 392 / 421 | +0.33 (se 0.11) |

  Swapping every second or every half second set off more reactions (up to 79 a minute) but held no more threat: a swap is 0.4 s of no fire. A blind rotation every second did no better either. So reactions as they are tuned are worth about a third of a threat level to the Shoggoth, and it now takes that.
- **The Shoggoth leaves a lost boss fight sooner** (`REMOTE_BOSS_MARGIN` 16 s, it was 4). Flown as the game flies it (AUTO truck, the shipped call conditions, the eight ladder kits from threat 0, six seeds): 35 of 48 runs ended on the boss call, and with 4 s of slack 9 of the 48 died, because mutants at the truck bite on the same clock before the boss gets there. With 16 s all 48 got home, at 10.1 threat for 10.9, bringing 30% more meat value a minute.

| Boss call slack | Runs home | Threat reached | Meat value home a minute |
|---|---|---|---|
| 4 s (v0.9.63) | 39 of 48 | 10.9 | 470 |
| 8 s | 44 of 48 | 10.5 | 547 |
| 12 s | 46 of 48 | 10.2 | 588 |
| 16 s (now) | 48 of 48 | 10.1 | 611 |
| boss call off | 24 of 48 | 11.9 | 332 |

- **Measured and left alone** (each within noise of no gain, 96 runs each): judging a mutant by its turn on the bite clock rather than its walk; weighting the next mutant to bite; firing on dying mutants with fuel to spare; a shorter panic distance; counting only live mutants as a panic; banking fuel for a boss; treating a boss in reach as a panic. The HP call at 3, 5 or 7 made no difference (the boss call decides most runs). AUTO's 2-level margin stays.
- The lab can fly the real Shoggoth now (`"remote": true` on a job: truck calls, AUTO threat, the call conditions) and records why it called.
- `tests/v0964_test.gd`: 14 checks.

## What's new in v0.9.63 (the big rework)

One release for the whole brief (`docs/design-brief-v0963.md`; the survey's answers are in the project as `claude/design-decisions-v0963-survey1.md`).

### The fight is laid out for 1920 x 1080

- **The field is 1.5 times bigger on screen** (`Balance.FIELD`). Every distance in a fight (ranges, speeds, radii, lanes) is still measured in the same field units, and the whole field is drawn 1.5 px a unit on a 1920 x 1080 screen: a 451 range reaches 677 px, cone angles are the same, mutants cover 1.5 times the px a second. The numbers on parts and in the HUD read as before (they are field units, and all agree with each other). Sprites are not enlarged: the pig, truck, mutants and effects stay pixel for pixel.
- **The lanes are the bottom third of the screen**: 360 px at 1080 (`ARENA_TOP` 460, it was 400).
- **A smaller window shrinks the whole picture to fit; a bigger screen shows more field** (up to 2560 x 1440; a taller screen than that draws the field bigger instead of smaller and smaller).
- **Backdrops are sized for the 1080 screen** (`RunController.BG_FIT`): drawn at 0.9 of the painting's own size, so its painted ground is as tall as the lanes.
- **The view sits 30 field units left of the field's zero** (it was 140 px): the truck is drawn at the same size on a field 1.5 times bigger, so its roof tanks fit.
- **Fire and smoke fill the screen.** The fire sim covered a fixed 1280 x 720 px, which is why flames and smoke stopped short on a full-size screen. It now covers all of the field the screen shows (`FireSim.arena`, up to 2304 x 960 field units) and is rebuilt when the window changes size.

### The waves: a total rework

The old settings are gone (spawn interval start, decay and floor, pack chance, wave shares, the toughness exponent, the density knob). Five settings replace them, all on the BALANCE menu:

| Setting | Ships at |
|---|---|
| Waves a minute | 10 (one every 6 s, with a lull between) |
| Mutants in a wave at threat 0 | 1 (one more every 2 threat levels) |
| Most mutants in a wave | 4 |
| Toughness gained a threat level | +18% of a mutant's pools, for the first 12 levels (x3.16 from threat 12) |
| Seconds between bites | 1.5 |

- **Never more than 20 ordinary mutants alive.** A wave waits for room. The old game sent up to 3.6 a second and the test bot met 85 alive at once; now 40 a minute is the most, and the most it met was 21.
- **Mutants bite in turn.** A mutant that reaches the truck stands there (it can still be burnt) for half a second, then waits its turn. One bite takes one heart and no two hearts go inside 1.5 s, whoever is biting. Five mutants at the truck used to be five hearts in one instant; now it is five hearts over six seconds, and every one you burn down while it waits is a heart kept. An ordinary mutant is spent by its bite.
- **Bosses share the bite clock**: a heart a turn (it was 3 every 2.5 s). A boss carries half of the waves' new toughness.
- **A run gets harder because mutants get tougher, not because more come.**
- **Crowd multipliers stay inside the caps**: a mutator or the flood rule that would send more than 4 at once brings the next wave sooner instead. **The horn's wave is still the big one**: 8 at once.
- **At most 40% of a wave are elites.** Past that each elite carries the loot of the ones that could not come.

**Income is put back to what it was.** Each ordinary mutant's drops and reputation count for the old crowd it stands in for (`Balance.loot_weight`: the old crowd a second over today's), so a minute at a threat level pays what it did. Measured with the test bot, same kits and seeds, v0.9.62 against this build, on the Outskirts:

| Kit (start threat) | Threat reached, old / new | Raw cuts a minute, new / old | Most alive at once, old / new | Kills a minute, old / new |
|---|---|---|---|---|
| Starter kit (0) | 5.8 / 6.4 | 27 / 24 | 23 / 19 | 21 / 14 |
| Tier 1 (1) | 8.6 / 8.9 | 55 / 54 | 58 / 19 | 42 / 23 |
| Tier 2 (4) | 12.2 / 12.1 | 102 / 142 | 75 / 21 | 98 / 28 |
| Tier 3 (8) | 11.1 / 12.6 | 186 / 170 | 57 / 19 | 115 / 30 |
| Tier 3, better rolls (10) | 15.8 / 15.9 | 222 / 271 | 85 / 21 | 175 / 24 |
| Tier 4 (12) | 16.0 / 16.2 | 266 / 293 | 72 / 21 | 188 / 26 |
| Tier 4, better rolls (15) | 18.9 / 18.1 | 211 / 272 | 77 / 20 | 176 / 20 |
| Tier 4 Malevolent (18) | 19.4 / 20.1 | 139 / 150 | 71 / 19 | 99 / 12 |

The strongest kit for two minutes from each threat (what a minute pays when nearly everything dies):

| Threat | Raw cuts a minute, new / old | Crates a minute, new / old | Scrap a minute, new / old |
|---|---|---|---|
| 0 to 4 | 26 / 23 | 0.7 / 1.0 | 0 / 0 |
| 3 to 7 | 52 / 56 | 2.5 / 3.5 | 9 / 7 |
| 6 to 10 | 124 / 117 | 6.2 / 8.0 | 37 / 40 |
| 9 to 13 | 230 / 234 | 11.7 / 11.3 | 96 / 112 |
| 12 to 16 | 291 / 293 | 13.0 / 11.0 | 165 / 172 |

Loot is lumpier than it was (fewer kills, each worth more), and Chemicals came out lower for the lab's lard-and-thermite kits, which let more shielded mutants through than before. Crew trips are worked out, not fought, and keep the numbers they had.

### The Shoggoth's truck call

Four conditions, each switched on or off; any one that is on starts the truck (the threat setting is as it was):

- the pig is hurt at all (any HP or armor heart lost);
- a number of HP or fewer remain (- and + set it);
- a number of armor hearts or fewer remain (- and + set it);
- a boss it cannot stop in time (the early call from v0.9.43, now with its own switch).

They are on the 8-BALL tab (RUNS) and on a new **TRUCK CALL** button beside the Shoggoth's in a fight.

### EQUIP BEST picks what "best" means

A picker to the right of EQUIP BEST on the Loadout tab: the 8-Ball's order (else the most power, as before), the most power, the best for the place about to be fought (the most power and that place's fuels), a Showroom build, or a saved loadout. It is the one setting: the 8-BALL tab shows the same picker, a build picked here becomes the build the 8-Ball dresses you for, and marking WEAR there moves the picker.

### In the fight

- **No glow on elites and bosses, no shield bubble, no boss head piece.** The elite and boss marks overhead stay.
- **Drops are a three-line feed inside the RAW CUTS window** (newest at the bottom, gone after 5 s): every part and crate that drops, and the Shoggoth's cuts, which count up on one line. Materials and ingredients tick up in the window with no text.
- **A fuel reaction is one line above the lanes**, under the notices, with what it does in smaller text under it and a count when it goes off again (it was a word over every mutant).
- **The deck's rail leaves with the truck.**

### New parts art

Cut from the two sheets in `art_src/parts_v0963/` by `tools/art_v4/parts_v0963.py`, at the size they are drawn, and shown as drawn: steel and rust, no tier or set tint. `docs/parts_v0963_map.png` shows what became what.

- **On the gun:** the Bell, Fan and Shower nozzles (the horn, flat fan and shower head on the stepped barrel), the Pinhole (the stepped barrel alone), the Blower (the rusty barrel with a bigger horn), the Spark, Flare and Arc igniters (the three pilot lines with a tip), the body (the trigger grip), the Turbo pump, and the Cryo, Radiator and Tape shrouds (the lying canisters).
- **In the Loadout picture:** the rack frame for 1 to 4 tanks with the upright tanks standing in it. The roof tanks on the truck in a fight are as they were.
- **Not used yet:** the two plain lines, the ribbed gun canister and the second ribbed canister. The Hand and Bilge pumps and the part icons keep their old art.

### Also

- The fire sim no longer logs drawing errors when it is rebuilt (a quality step down, or now a window resize).
- `tests/v0963_test.gd`: 102 checks.

## What's new in v0.9.62 (roof tanks)

- **The new art is crisp again.** v0.9.61 saved the pig, truck and cat at twice their size on screen and let the game smooth them down to fit, which blurred them, while the gun and the mutants beside them are drawn pixel for pixel. They (and the roof tanks) are now cut at exactly their size on screen with a sharpening pass and hard edges, and drawn pixel for pixel like everything else (`SS = 1` in `tools/art_v4/pig_v0961.py`). The fight backdrops are drawn without mipmaps, which were softening them too.

- **The roof tanks have their own art, one look a fuel**: Fryer Oil's deep-fry drum, Swamp Napalm's bog-gas fermenter, Rendered Lard's tallow drum, Thermite Slurry's crucible furnace, Ion Gel's capacitor stack, Rocket Hooch's copper still, Rad Syrup's glow vat. They are cut from the seven four-tank assemblies in `art_src/tanks_v0962/` by `tools/art_v4/tanks_v0962.py`.
- **How a row is built.** The game racks one to four tanks and each can hold a different fuel, so an assembly is not used whole: from each, its first tank (a full-height slice, rail and all) and its left end (pipes and gauge) are saved. The rig lines the tanks up along the truck's roof rack from beside the pig leftward, each in its fuel's look, and ends the row with the last tank's fuel's left end (`GunRig.ROOF_ROW_RIGHT`, `roof_id`). The loaded tank is lit and the fuel line leaves its top; the rest are dimmed. The old rack, tank and filter sprites are no longer drawn in a fight.
- **The fight's view sits 140 px further left** (`RunController.VIEW_LEFT`) so a full row of four is on screen behind him. Nothing in the fight moved: the pig, the lanes, the spawn line and every range are where they were; you see 140 px less of the far right, where mutants are still off the flame's reach.
- **Previews** (the Loadout tab, FLAMETHROWER STATUS, the main menu) have no truck: the row stands on the ground behind him with the tanks overlapped so four fit (`GunRig.preview`).
- **The truck and the cat are recut from the transparent pictures** (`truck_clear.png`, `cat_*_clear.png` in `art_src/pig_v0961/`) instead of my own flood-cut.

## What's new in v0.9.61 (the new pig)

- **A new pig man, MEAT truck and chef cat**, cut straight from the full-size pictures in `art_src/pig_v0961/` by `tools/art_v4/pig_v0961.py`: the backdrop is flooded away and each picture is scaled down once. No AI redraw (a PixelLab conversion was tried and threw away too much).
- (v0.9.61 saved these sprites at twice their size on screen and drew them at half, smoothed. That blurred them: see v0.9.62.)
- **The pig** stands 133 px tall, as before. Body frames: idle (the holding pose without his far arm), blink (his eye goes dark), hurt, dead (the lying-down picture), stand (spare). His far arm is its own piece and turns to keep its hand on the barrel; it is drawn **behind** his body now (it comes out from behind the apron). The fist at his chest is drawn over the gun's grip.
- **The truck** is the picture with the bare roof rack, 0.40 of its size (the tanks are still the game's own). He stands inside the rear deck's rail, which is drawn again over his feet. The truck is taller than the old one: its tyres run off the bottom of the screen.
- **The cat** is his own sprite in the serving window, in two poses (facing front, looking aside). He breathes, glances about (more often toward the fight), pads along the counter, and ducks under it when the pig is hit. Before, he was cut out of the truck's picture at run time.

## What's new in v0.9.60 (solid ground)

- **The sixteen backdrops are replaced with ground-adjusted ones**: each painting keeps its bottom third (448 of 1344 px) as flat ground, the scenery sits in the upper two thirds. They are drawn at 0.748 (0.846 for the Neon Strip, whose black bars are cut off), which makes the ground 335 px tall on a 720-high screen: it starts at y 385, 15 px above the far lane (the field is y 400 to 700). In v0.9.59 the ground was 157 to 401 px and mutants on the far lane walked in front of the scenery.
- **Mutants keep to the painted ground.** A backdrop says how much flat ground it has (`"ground"` in `data/art_manifest.gd`); the fight puts the far edge of its field no higher than where that ground starts (`run.set_ground`, `run.ground_top`, `run._field_top`), and every wave and boss is placed inside it. With these sixteen the lanes are exactly where they were, so nothing about a fight's balance changes; a future backdrop with less ground would pull the far lane down onto it.

## What's new in v0.9.59 (sixteen places)

- **Every place has its own fight backdrop**, painted for its faction and theme: the Outskirts' highway shoulder, the Junk Bazaar's stalls, the Dead Drive-In's screen, the Food Court's gutted mall, Rust Flats' fort, Scrap Mountain, the Tank Graveyard, the Smelter Pits, Glow Crater, Reactor Row, the Neon Strip, Static Fields, the Sewer Delta, the Flesh Farms, the Fungal Bog and Bloat Marsh. Before, all sixteen shared one wasteland tinted with the place's colour; the tint is gone (the painting carries the colour).
- **How it sits:** each painting (3584 x 1344; `assets/sprites/env/bg_<place>.webp`) is anchored at the screen's bottom-left corner and drawn at its own scale (`data/art_manifest.gd`, 0.72 to 0.84), chosen so its ground is the field. A 1280 x 720 window sees its lower-left part; a bigger window sees more of it to the right and upward; a window taller than the painting scales it up to cover, so there is no flat sky band, and none of them needs the mirrored repeat below about 2580 px wide (3840 at 1440 high).
- **Not exact:** the paintings' ground is thinner than the field on most places, so mutants on the far lane walk in front of the foot of the scenery. The Neon Strip came with black bars, which are cut off. `tools/art_pipeline/backdrops_v0959.py` holds each place's ground line and works out the scales.

## What's new in v0.9.58 (fuel icons)

- **An icon for every fuel**, cut from a new sheet (`art_src/fuels_v0958/sheet.png`, `tools/art_pipeline/fuels_v0958.py`): Rendered Lard's bucket, Fryer Oil's jug, Swamp Napalm's jar, Rocket Hooch's XXX jug, Ion Gel's cell, Rad Syrup's flask, Thermite Slurry's crucible. The plain jerrycan is a tank with no fuel (`FuelDB.icon_of`).
- **Where they show:** the fight HUD's tank rows (in the icon's own colours, a little larger; it was one icon tinted with the fuel's colour), the Loadout tab's TANK buttons, the tank's details and its LOAD buttons, and a still's panel in Production.

## What's new in v0.9.57 (the clear-out)

A check for things left over from older versions of the game, then a bug check.

### Left over from older versions (fixed)

- **Blueprint Shards, Mutagen and Flux** (gone since v0.9.26) were still named in places: scrap totals said "N SHARDS" and "N MUTAGEN" (they say favor and Chemicals now, which is what was paid), a cost in old Shards read "SHARDS", the Kitchen's CONTRACTS tip said Flux, the Map's INFESTED note said Mutagen, and an order's missing behavior said "ROLLS ONE FOR MUTAGEN".
- **"Mutation"** for a part behavior (the word since v0.9.2x is behavior): the workbench's "Mutated: X" notice, "X mutation" on an order, "MUTATED FOR X" in the 8-Ball's craft plan, the Showroom's "Refine > MUTATE", the Refine tab's first-hour hint.
- **Old cat coats** (long-haired, short-haired, hairless, calico, tuxedo, radiant) in the guide, the Production tab's ingredient note and a prestige perk: they name the coats of v0.9.50 now.
- **Cats wearing parts** (gone since v0.9.29): SCRAP SHOWN's tooltip, the 8-Ball's stash-limit and unlock tooltips, the 8-BALL tab's note about ordering "for a cat on the crew", the guide's stash filters ("on the crew") and the new-truck line about cats' "gear and fuel".
- **The guide**: set blueprints "cost 30 Shards", the targeted pick "(60 shards)", "buying a piece's blueprint with shards", how the Blueprint Shards goal plans. All say favor, as the game does. The stash list's filters are described as they are since v0.9.55.
- **Unused numbers** removed: `CAT_SHARDS_MIN/MAX`, `CAT_MUTAGEN`.

### Bugs found and fixed

- **A wide window slowed fights down.** v0.9.56 spawned mutants past the right edge of a wider field and they walked all of it: on a 3440-wide screen the first mutant took about a minute to arrive instead of twenty seconds, and every run brought less. Mutants now **run in** from the edge (`Balance.RUN_IN_SPEED`, 700 px/s) and walk from where a 1280 screen's field starts, so a fight keeps its pace on any window (a few seconds' delay at most).
- **A resize could lay the screen out for an older size.** The notice of a new screen size carried the size from when it was queued; it reads the size when it goes out (`Settings._say_screen`).
- **A place with no backdrop** kept the narrow field on a big screen (`run._fit_view` returned before setting it).
- **Freed panels were still told about resizes** (an engine error a frame after closing the menu's panels; fixed in v0.9.56's last commit).

### Checked and found sound

- About 31,000 random button presses across every tab, the 8-BALL tab's three pages, the menu, guide, settings and balance panels: no script errors; currencies, the stash, equipped parts and filter choices stayed consistent and the save loaded back the same.
- A fight on the auto-pilot while the screen changed size every five seconds between six sizes: no errors.
- The Smokehouse's screens and a fight captured at 1600 x 900; the Loadout tab and the fight looked over by eye, the rest not.
- All 131 effect mechanics are read by the fight; every prestige perk and crew knack is read.

### Found, not changed (your call)

- **About 25 effect mechanics no item grants any more** (Molotov Mix, Anvil, Deadeye, Burning Man, Primer, Blood Line, Afterburner, Leftovers, Dregs, Swap Mix, Hit Burst and others): the fight still has their code, but since the sets, keystones and exotics were rebuilt (v0.9.38 to v0.9.41) nothing gives them. They cost nothing and show nowhere; removing them is a large cut through the fight's code, bringing some back as items is a design choice.
- Dead branches for parts worn by cats (`crew_of` always answers "nobody") and for the Shards and Mutagen header icons are still in the code. Harmless; saves from old versions still convert through the old names.
- The FPS counter (when switched on) sits over the cat counter's COMING row in the Smokehouse.

## What's new in v0.9.56 (show more)

### A bigger window shows more

The game was drawn at 1280 x 720 and stretched to the window, so a bigger window made everything bigger.

- **The window.** The screen the game lays out is the window's pixels divided by **UI SIZE** (Settings: 50% to 200% in quarters, `Settings.ui_scale`), and never smaller than 1280 x 720 (`Settings.layout_size`; in a window too small for the size picked, things shrink to fit). `window/stretch/aspect` is `expand`.
- **The Smokehouse.** The header's right end, GUIDE and MENU and the cat counter keep to the right edge; the tabs take the room (`hub._fit`). Every tab's panes are given their place on the bigger tab by `Fit.apply` (`scripts/ui/fit.gd`): lists and panels get taller and wider, nothing in them gets bigger. The rig's picture, the yard and the map keep their size (`Fit.fix`) and the panes beside or under them take the room.
- **The fight.** The view opens to the right and upward (`run._fit_view`): the ground stays at the bottom and the truck at the left, the backdrop repeats to the right (mirrored) and carries on up as sky, and mutants appear just past the right edge (`Balance.SPAWN_X`), so on a wider screen they come from further off. The HUD keeps to the screen's edges.
- **Menus.** The main menu, save slots, the balance and new-truck panels sit in the middle; the guide grows with the screen.
- **Not done:** the yard and the map do not show more themselves (the panel beside them does); the sky above the backdrop is one flat colour; the Showroom shows a wider ad, not more ads a row.

### Loot filters are their rules

- **Nothing behind the rules.** The panel of switches (quick picks, KEEP THESE TIERS, KEEP THESE QUALITIES, slots, lanes, ALWAYS KEEP) is gone, and so are the setting for "a part no rule matches" and the parts every filter kept whatever it said (a crafted T5, the first copy of a keystone or an exotic). A part no rule matches is kept. To scrap what is left, a filter ends with a rule that scraps anything (`LootRules.scrap_rest`).
- **A new rule goes at the bottom** of the list. A rule under one that takes everything says NEVER REACHED.
- **Older filters do what they did.** A save's MY FILTER switches, every older filter's always-kept parts and its setting for the rest are written out as rules once (`LootRules.sanitize_filter`, filter version 3). The ready-made filters are written the same way.
- **Checks:** `tests/v0956_test.gd`.

### Also

- **Blueprint Shards are gone from the cats.** The currency was folded into favor in v0.9.26, but the Blue and Crimson cats (v0.9.50) still paid it and ADD AN INSTRUCTION (v0.9.51) still offered it as a goal. The Blue cat's second reward is rare ingredients, the Crimson cat's exotic materials, and the goal is off the list.
- **UI SIZE** sits beside WINDOW SIZE in Settings.

## What's new in v0.9.55 (a stash you can search)

A pass over the Loadout tab's stash list. It could show ten kinds of part and filter by tier (to T4), slot and lane; anything else meant opening the loot filter, writing a rule and pressing SHOW.

- **TIER** gains T5, T4 & UP and T3 & UP (T5 parts could not be picked out).
- **QUALITY**: any one, SCAVENGED & BELOW, TUNED & UP, MUTATED & UP.
- **MORE**, one more test from a list: has a behavior, none, an empty behavior slot, each behavior, each affix, an affix rolled in its top quarter, an affix for a loaded fuel, each set, a + part, tempered or not, marked (any, or a colour), in a saved loadout or in none, an order wants it, beats what you wear on its lane, the kit is stronger with it, a spare, found or crafted.
- **FIND**: type any words on a part (name, slot, lane, tier as "t5", quality, affix, behavior, set, mark); all of them must be there.
- **SORT**: by slot (as before), strongest, newest, most tempered, most affixes.
- **A count** ("12 OF 240") and **CLEAR**. SCRAP SHOWN follows every filter, as before.
- **The 8-Ball rolls an order's behavior on its keystone and exotic** (`eightball_craft_plan`), and on those first: they are never traded up, so the behavior stays.
- **Checks:** `tests/v0955_test.gd`.

## What's new in v0.9.54 (behaviors on exotics)

- **Refine > BEHAVIOR works on an exotic.** `can_mutate` refused exotics (a rule from v0.9.24), so an exotic kept whatever behavior it was crafted with, or none. It now rolls or changes one for Chemicals like any part from tier 1 up, and FAVOR re-rolls work too. A worn exotic's behavior already counted.
- The 8-Ball still does not roll behaviors on an order's exotic or keystone by itself.
- **Checks:** `tests/v0954_test.gd`.

## What's new in v0.9.53 (scrap steel and copper)

- **The frames** (four button states, panel, slot, spot, inset, tooltip) are recut from the second frame sheet (`art_src/gui_v0953/frames_and_palette.png`).
- **The palette.** The interface's colours follow the sheet's SCRAP STEEL & COPPER palette: background `141b20`, panel fill `263139`, button surface `39464f`, rust `c4773c`, brass `e4a65f`, text `f2e7d1`, secondary text `aab7be`, positive `79c8a5`, negative `e97d6d` (read off the swatch; its printed code is not legible), disabled `9b7ac8`. `UITheme`'s constants, the tabs, scroll bars, fields, sliders and the bars use them, and the old browns are gone from `scripts/ui`. Colours that mean a thing in the game (Sprinkles, each material, health, armor, shields, heat, the fuels) are unchanged, and so are the painted backgrounds.
- **The counter cat** paces back and forth across the counter (it turns at the edges), sits now and then facing you or turned to a side, and holds its paw up for 0.7 s when high-fived, standing still (0.35 s before, still walking).
- **Checks:** `tests/v0953_test.gd`.

## What's new in v0.9.52 (new icons and frames)

Art only.

- **58 icons** cut from the new sheets (`tools/art_pipeline/icons_v0952.py`, sources and full-size cut-outs in `art_src/icons_v0952`): resources, flamethrower parts, stations, places and the sixteen faction emblems. They are packed at 96 px (they were 32) with mipmaps, and every place that shows one shrinks it smoothly (`UITheme.fit_filter`, icon buttons, the yard's spots, the map's pins).
- **The frames** (four button states, panel, slot, spot, inset, tooltip) and **the cursor** are the new art at the sizes the theme stretches. The stretched strips of each frame are made even, so the art's scratches don't smear into streaks; the corners keep the art. The hover button is green, as drawn.
- A ham on the places sheet had no icon to replace and is kept in `art_src/icons_v0952/native/spare_ham.png`.
- **Checks:** `tests/v0952_test.gd`.

## What's new in v0.9.51 (the 8-BALL tab)

The five things v0.9.48 left out of the 8-Ball survey.

- **The 8-BALL tab.** The AUTOMATION tab is renamed and has three pages (`AutomationTab.show_page`): INSTRUCTIONS (the lists and the hands, as before), ORDERS (every build on order with its settings, what it still lacks, and the crafting switches) and LOOT FILTERS (the filter editor, a `LoadoutTab` with `filters_only`, beside a summary of every filter and who uses it). It replaces the tab rather than adding a ninth.
- **One list for the crew** (`cat_goals(0)`). A goal is any cat's, or pinned to one (`g["pin"]`, `set_goal_pin`). A save's list for every cat becomes the one list: a goal one cat had is pinned to it, a goal several had is any cat's.
- **KIT: AUTO** on an instruction puts on the strongest kit you own (`plan_best_power`) and loads the fuels that suit the map (`fuels_for`: damage times what the fuel does to the layer the map's theme grows), then puts back what you had.
- **FEAST and PICK** on an instruction: its feast is cooked before each of its runs when you have what it takes, and its targeted-loot pick is bought where it fights when you can pay.
- **ONLY WHEN** is a list now and offers each material under a quarter or over three quarters of the Shed's cap.
- **Checks:** `tests/v0951_test.gd`.

## What's new in v0.9.50 (cat high fives, from scratch)

From the cat survey (24 answers). A high five paid a fixed trickle: about 17 Sprinkles at best threat 30, 1 or 2 of a material at any stage.

- **Twelve coats, each with a table** (`WorldDB.CATS[coat]["pays"]`). The two spare cats are coats now (Crimson, Cyclops), and every coat is named after its art: Persian, Tabby, Moss, Six-eyed, Sphynx, Siamese, Blue, Crimson, Veined, Cyclops, Spirit, Cinder. The ids are the old ones, so saves and hired cats carry over.
- **Amounts that keep pace.** A common cat pays about 3% of a run (`Balance.CAT_SHARE`): Sprinkles against what your runs' meat sold for, materials against what they banked, as a moving average of your runs held at its highest (`haul_best`, `cat_unit`). The survey answer was "your best threat"; the game has no model of income by threat, so this measures your runs instead, and like best threat it never drops. Ingredients, favor, Shards and exotic material grow with best threat.
- **By hand pays half again as much** as the machine (`CAT_HAND`).
- **New rewards.** A part (salvage at your best threat, through the loot filter set for PARTS FROM CATS), Blueprint Shards, and boosts for your next run that gets out, up to 5: MEAT (+20% value on its raw meat) and SALVAGE (one more part in its haul).
- **The Cinder cat** offers three: a keystone you don't own, a pile of exotic material, or a random Malevolent part.
- **Rare coats** grow likelier with best threat (x2 at 30, x3 at 60). **A lure a coat**, sold once you have high-fived that coat. **A golden cat** now and then (1 arrival in 40), for a minute, worth ten high fives; the machine leaves it.
- **The High-Five Machine** has three levels (half, three quarters, the full arrival rate) and a shelf: coats you pick are set aside (3) and the line moves on; it stops only when the shelf is full. A click sends a shelved cat to the front to high-five or hire.
- **The reward pops up over the cat.** The crew's knacks follow the coats; Crimson finds more crates, Cyclops more meat and crates.
- **Not in this build:** boosts are shown at the counter and on the result screen, not on the map before a run.
- **Checks:** `tests/v0950_test.gd`.

## What's new in v0.9.49 (the cats, redrawn)

Art only; what a high five pays is unchanged (its rework is next, after a survey).

- **Ten new cats.** Every coat at the counter is cut from the new sheets (`tools/art_pipeline/cats_v0949.py`, sources in `art_src/cats_v0949`): short-haired is the orange tabby, long-haired the white one, calico the Siamese, tuxedo the blue one, glowing the green one, hairless the sphynx, radiant the dark one with lit veins, mutant the six-eyed purple one, hoarder the teal spirit, eldritch the one on fire. Two more (red, and one-eyed black) are packed in `art_src/cats_v0949/spare`, unused.
- **A whole cycle.** Each sheet is eight 128 px frames at the art's own size: sit, high five, sit turned right, two steps right, sit turned left, two steps left. The cat on the counter uses them; it was one frame mirrored.
- The two large sheets (sitting, high five) are kept cut out at full size in `art_src/cats_v0949/native`.
- **Checks:** `tests/v0949_test.gd`.

## What's new in v0.9.48 (the 8-Ball's instructions)

The third of three rebuilds from the survey. The 8-Ball's list held goals it planned by itself; you could not tell it where to fight, how, or when.

- **Three new instructions.** FARM A MAP (runs there until told, or for a number of runs), A PART HUNT (until N kept parts match a loot filter rule: `_loot_came_home`), A KEYSTONE (by name). The add form now also offers materials, favor, a still, an exotic material, one exotic, a blueprint, contracts and Shards.
- **An instruction's own settings** (`g["set"]`, on its card): START (PLAN, HIGH, COMFORT or a threat), TRUCK (SAME, AUTO, WHEN HURT or a threat), KIT (a saved loadout, worn for its runs and taken off after) and LOOT (a loot filter for its runs).
- **The order of work.** IN TURN with a weight an instruction (x1 to x5), or TOP FIRST. ONLY WHEN: Sprinkles or the stash under or over an amount, kit power a quarter up, or the instruction above finished.
- **A standing instruction** (`eightball["fallback"]`) for when the list is empty or everything waits.
- **Stops.** After so many minutes, when any instruction finishes, when a keystone, an exotic or a marked part comes home.
- **The numbers that were fixed** are settings: runs before a pause (2, 3, 5), minutes paused (5, 20, 60), deaths before the threat drops (1, 2, 3), how far (1, 2, 3).
- **Programs.** The whole list saved under a name, loaded back, and copied or pasted as text (`MMM-PROGRAM:`). THE NEXT RUNS shows the next five; the log names the instruction a run was for.
- **Not in this build:** a separate 8-BALL tab holding instructions, orders and filters (they stay on AUTOMATION, the Showroom and the Loadout tab); one shared crew list with pinning; AUTO kit and fuels by map theme; a feast or a targeted pick set on an instruction.
- **Checks:** `tests/v0948_test.gd`.

## What's new in v0.9.47 (orders that ask for rolls)

The second of three rebuilds from the survey. An order's three affixes used to be a last tie-break, and it could ask nothing of a roll, a quality, a + part or a temper level.

- **MUST and NICE.** Each of a custom build's affixes is NICE TO HAVE or A MUST. A slot counts as filled only by a part with every MUST (`part_meets`). A MUST'S ROLL: any, top half, top quarter. QUALITY FLOOR, + PARTS, and TEMPER TO (the 8-Ball tempers the build's parts to that level: `temper_for_order`). Any slot can have its own MUSTs (`slot_aff`) in place of the build's.
- **The plan and the rank.** A new step, PARTS WITH THE ROLLS IT ASKS FOR, farmed at the build's home. Meeting the slot's wants ranks above quality and below tier in `_ad_rank` and `_order_rank`, so the order keeps, wears and locks those parts first. The 8-Ball does not craft for a roll.
- **One part.** ORDER A BETTER ONE OF THESE on a stash part makes a one-slot order (`only`): it wants that slot's lane, and one part meets it.
- **On the order's goal.** STOPS WHEN MET or KEEPS IMPROVING, and SPEND UP TO (a budget in Sprinkles for its crafting, with what it has spent).
- **The Workshop.** A switch for each kind of work done for an order: set pieces, blueprints, lane parts, re-forges, behaviors, the exotic, tempering.
- **Not in this build:** the ORDERS page (it comes with the 8-BALL tab in v0.9.48); a priority between orders beyond list order.
- **Checks:** `tests/v0947_test.gd`.

## What's new in v0.9.46 (the loot filter as rules)

The first of three rebuilds from the filter, orders and 8-Ball survey (55 answers; orders are v0.9.47, the 8-Ball's instructions v0.9.48). The old filter tested tier, quality, slot and lane, and nothing a part rolled.

- **Rules.** A filter is an ordered list of rules; the first a part matches decides. Actions: keep, scrap, keep and lock, keep and mark (five colours, shown on the part and usable as a condition), keep the best N.
- **Conditions.** Tier, quality, slot, lane, +, set (any or named), keystone, exotic, fuel, named affixes (at least 1 to 3 of a list, any roll, top half or top quarter), an affix for a loaded fuel, named behavior, temper, mark; and comparisons: beats what you wear on its lane, beats the best you own on its lane, you own N as good, a saved loadout would take it, an order wants it, the kit is stronger with it. All must hold; NOT turns one round; several values mean any.
- **Better** is tier, then quality, then +, then how many of the rule's affixes the part has (`LootRules.rank`).
- **Filters.** MY FILTER keeps the old panel of switches, which now write rules (marked *), and takes your own rules above them. Named filters are rules only. Your runs, the 8-Ball's runs and the crew's trips each use one (`filter_use`).
- **Orders.** "An order wants it" is an ordinary rule. SCRAP WHAT NO ORDER WANTS is gone as a switch: it is the ready-made filter NO ORDER WANTS, and a save that had the switch on is put on it. Hiring the 8-Ball puts every source on it, as the switch was on by default.
- **Keystones and exotics.** The first copy of each is always kept; extra copies follow the rules (they were all kept).
- **Seeing it.** Counters on every rule, the rule named in the debug log for every scrapped part, REPLAY THE LAST LOOT, the count and list of stash parts a filter would take.
- **The stash.** SHOW: MATCHES THE SEARCH lists parts by a rule's conditions; searches can be saved. A part can be marked by hand.
- **Ready-made:** STARTER, LIGHT, TIER, UPGRADES, NO ORDER WANTS, ENDGAME, and one from any order. COPY AS TEXT and a paste box.
- **Saves.** The old filter loads as MY FILTER's switches and behaves as it did, except for extra keystone copies.
- **Where it lives.** `scripts/data/loot_rules.gd` (the rules, pure), `game_state.gd` (the v0.9.46 section: filters, sources, `loot_take`, replay, search), `loadout_tab.gd` (the editor). `tools/release/bump_version.py` does a version bump.
- **Checks:** `tests/v0946_test.gd`.

## What's new in v0.9.45 (the mutants recast)

Every mutant and boss is redone from three new sheets (2301, 2302, 2303): 43 creatures, which replace the 36 of v0.9.44. The numbers a mutant fights with are untouched.

- **The art's own resolution.** The sheets' true pixel grid is 3.265 px, so each creature is sampled on that grid: no resampling, 96 to 253 px a side (the last set was 96 px). PixelLab animated each at that size, an 8-frame walk; three walks have 7 frames because one bad frame was dropped.
- **A creature a slot.** Rust plate is on the Armor maps, copper and tesla coils on the Shield maps, red flesh on the Health maps, and the fallout and hazmat family on the Balanced maps. In a theme the small leggy one is the fast type, the glowing or leaking one the shielded type, the plated one the armored type and the biggest the giant.
- **Second looks.** 17 slots have one (it was 12), worn by two spawns in five on the roll a spawn already made, so a seeded run spawns the same horde. The Stack and The Skullsquid have a second body, worn by every other map of their theme.
- **New names.** Shambler, Skitter, Glowbag, Scrapper and Tumor Hulk are now **Drudge, Creeper, Leaker, Platehide and Behemoth**, and the meats and place descriptions follow (Drudge Shank, Behemoth Brisket, Leaker Pie). Ids in code and saves are unchanged. Each creature has its own name in the manifest (`"name"`: Fallout Lug, Shellhound, Geiger Ghost, Big Maw and so on); the guide's Mutants page lists who is who. The four boss bodies are The Furnace, The Stack, The Twin Dynamo and The Skullsquid; a map's boss keeps its own name and head piece.
- **Sizes.** A type is about as big on screen as it was (mean widths 104, 77, 118, 130 and 180 px), so hit sizes hold. Nothing is drawn above its own size: the giants and bosses are at x1 (a boss about 210 px wide, where it was 224), the rest between x0.49 and x0.99. A sheet drawn below its own size is drawn with the smooth filter, so on a window bigger than 1280 x 720 its extra detail shows.
- **Where it lives.** `art_src/monsters_v0945/` holds the native cut-outs, the animated sheets, `mapping.json` (type, theme, name, frames, scale), PixelLab's job ids and the cutting tools. `tools/art_pipeline/monsters_v0945.py` builds the game's sheets and their block of `data/art_manifest.gd`. `dev/mutant_lineup.tscn` renders every creature and boss as the game draws them. The v0.9.44 sources and pipeline are removed.
- **Known flaws.** The Stack, Bolted Heap and the Tank Porters barely move. Boiler Mule's porthole pulses dark. A boss's head piece sits on the top of the sheet, which on The Stack is its chimney.
- **Checks:** `tests/v0945_test.gd` (47).

## What's new in v0.9.44 (new mutants)

Every mutant and boss in the game is new art: the 36 creatures of the three hand-drawn sheets, cut out, animated by PixelLab (an 8-frame walk each, 96 px frames) and fitted to the game.

- **A creature a slot.** Each of the five types is a different creature on each kind of map (Balanced, Armor, Shield, Health): 20 creatures. Each theme's boss is one more: 4. A boss still wears its map's piece on its head.
- **A second look.** The other 12 creatures are second looks: twelve slots have one, and two spawns in five wear it. It uses the roll a spawn already made, so a seeded run spawns the same horde as before.
- **Sizes.** A sheet is cropped to its creature and a type's size on screen is the manifest's `scale` (Shambler and Glowbag x1, Skitter x0.75, Scrapper x1.25, Tumor Hulk x1.75, a boss x2.5). On screen they are as wide as the old ones to within a few pixels (88, 68, 92, 113, 157 and 224 px), so hit sizes, health, speed and balance are unchanged. The Skitter is the one that reads differently: it was long and low, now it is a small upright creature.
- **Walks.** Eight frames instead of four, at twice the frame rate, so a step takes as long as it did.
- **Where it lives.** Sources (cut-outs, first frames, the animated sheets, PixelLab's job ids) are in `art_src/monsters_v0944/`. `tools/art_pipeline/monsters_v0944.py` builds the game's sheets and writes their block of `data/art_manifest.gd`; the mapping is at the top of that script.
- **Checks:** `tests/v0944_test.gd`.

## What's new in v0.9.43 (the Shoggoth's logic)

The Shoggoth (and the lab's pilot, which is the same code) was gone over habit by habit: the same builds flown with one thing changed at a time, about 2,900 runs. The lab is `tools/balance/pilot0943.py`.

**Bugs fixed**

- **It twitched.** Ten times a second it picked the knot of mutants that scored best, and between two knots that scored alike it changed its mind 7 times a second. Now it keeps the angle it has unless another scores 15% better: 2 changes a second.
- **In a panic it choked its own gun.** With anything near the truck it pushed past the heat warning (70% flow) and rode the redline (half flow, one armor a second). A boss at the truck is a permanent panic, so a cool gun that vents fast sat pinned at 100% heat at half flow, burning the armor the boss was about to hit. Now it measures how fast your gun heats and vents as it plays and pushes only when that gets more fuel out than the calm cycle. Starter kits kill 0.92 bosses a run in the lab (0.58 before).
- **A hurt setting at full health ended the run at once.** With "start the truck at 10 HP" on a pig with 10 HP, the truck started in the first second. Now the pig has to have lost something.
- **The lab's pilot snapped its aim; the Shoggoth turned.** Both turn the pig at 720 degrees a second now, so the lab measures what you see, and it holds fire while turning if the flame has nothing in it yet.

**New**

- **It starts the truck for a boss it can't stop.** A boss at the truck hits for 3 every 2.5 s and the truck takes 30 s, so a call made when the pig is already hurt is too late. It watches how fast the boss is going down, and if the boss will outlast the pig it starts the truck while the truck can still make it, quietly (no horn wave). This is always on while it drives.

**What it's worth** (the new pilot against the old, same builds and seeds)

| Kits | Threat held | Bosses killed a run |
|---|---|---|
| Starter kits from threat 0 | 9.7 to 10.7 (+1.0) | 0.58 to 0.92 |
| T3 kits from threat 8 | 18.7 to 19.1 (+0.5) | 1.50 to 1.55 |
| Showroom builds at T5 from threat 20 | 29.8 to 30.1 (+0.3) | 0.73 to 0.83 |

**Tried and left alone** (no gain, or a loss): counting elites and bosses for more when choosing where to aim (the boss is in the flame anyway); resuming fire at a higher heat; swapping tanks sooner; smaller reloads; holding fuel back for a boss on its way; bigger panic bursts; never pushing the heat; firing on mutants that are already dying when there is fuel to spare.

**Known rough edges**

- The Showroom's lab figures are from v0.9.42's pilot; the new one holds about 0.3 more on those builds.
- A build that lands its burn all at once (Flashpoint) loses its progress on a boss whose shield refills between bursts (the Static Front mutator). The pilot doesn't plan for that.
- The boss call can't be measured in the lab (the lab never leaves); it is covered by tests.
- Tests: `tests/v0943_test.tscn` (15 checks).

## What's new in v0.9.42 (the balance pass)

Every exotic and every set's five-piece bonus was measured, reworked where it was weak and trimmed where it was strong, and the Showroom's figures were taken again. About 6,500 lab runs. The write-up is `BALANCE_PASS_v0942.md`.

**What the lab found first**

- **Most runs end at a boss.** A finished build dies at about threat 25 to 27 unless it kills the boss that arrives there, and each boss killed is worth about three more levels. Damage on ordinary mutants, a wider cone and more reach moved nothing; damage that reaches elites and bosses, stuns, and fuel for the builds that run dry are what count.
- **v0.9.41's exotics were measured on too kind a bench.** On four finished two-fuel builds a fuel and three seeds, they added 1.6 threat on average, from -0.9 to +5.5. Two did nothing at all (Battered and Parallel Circuit needed the second fuel, which the builds hardly fire); Half-Life, Smelter and Lance cost threat.
- **Most five-piece bonuses did nothing.** Flare-up was worth about 3 threat; Blowoff, Second Helping and Fresh Tank were worth 0 (Second Helping never rolled: Miser builds never run a tank under half; Blowoff's cooling hurt the Furnace builds, which want the heat); the eight sets outside the styles had none.

**The exotics**

- All 49 now add between +0.8 and +2.9 threat on the bench (mean +1.75): every one is within about one level of the mean, inside the two asked for.
- Rebuilt from scratch: **Half-Life** (Rad Syrup burns longer and ages faster), **Smelter** (around the armor Thermite breaks), **Battered** (builds with time in the oil), **Parallel Circuit** (Ion Gel's own bite), **Tenderise** (every fuel).
- Reworked: Lance, Crispy, Seasoned Oil, Fry Station, Radiation Sickness, Hard Glow, Dirty Bomb, Glow, Storm Line, EMP, Chain Lightning, Glob Launcher, Rocket Vent, Greased Feed, Slick, Seeps Through, Tar Pit, Cracked Open. Rules that needed burning stacks now also work on a Flashpoint build.
- Cut: **Grease Bomb** (it was worth +5.5 and ran away on some builds), Critical Mass, Tempered, Rendering.
- On the Showroom's builds, each wearing the exotic that suits it, the exotic adds 3.1 on average (median 2.6).

**The 49 exotics after the pass** (worth: threat levels the exotic adds, the mean of four builds and three seeds; low and high are the weakest and strongest of the four builds)

**Rendered Lard**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Schmaltz Aorta | Rendering | Lard bites armor at x2 and shields at x1. A mutant that dies with Lard on it puts fuel back in the tank, more from a big one. | +2.6 | +1.5 | +3.8 |
| Nozzle | Schmaltz Throat | Slip | The touch of Lard takes a mutant's feet away: stunned 1.5 s, and again every 3 s. | +1.9 | +0.3 | +5.8 |
| Chassis | Schmaltz Altar | Greased Feed | Every 4 s the feed coughs grease over the cone: 12 Lard stacks, a 0.25 s stun and a 60% slow for 3 s. | +2.6 | +0.8 | +4.7 |
| Pump | Drippings Bellows | Gusher | Lard adds no heat, flows +100% and bites shields and armor at x1. | +2.0 | -0.1 | +3.1 |
| Igniter | Schmaltz Crown | Grease Bomb | A mutant that dies with Lard on it bursts: 2 Lard stacks plus 6% of the Lard it carried on everything around it, more and wider from a big mutant. | +2.4 | +0.3 | +3.6 |
| Filter | Drippings Sieve | Clarified | Lard bites shields at x2 and armor at x1. | +1.5 | -0.1 | +3.4 |
| Shroud | Tallow Mitt | Slick | Whatever the gun hits, with any fuel, is slick for 2 s: slowed 50%, and it takes +30% from everything. | +2.4 | +0.5 | +5.1 |

**Swamp Napalm**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Swamp-King Aorta | Never Dries | A new Napalm stack sets the burn of those already there back to full, and each one that lands makes Napalm hit that mutant 3% harder (up to +200%). | +1.2 | +0.1 | +1.9 |
| Nozzle | Swamp-King Throat | Contagion | Each second a burning mutant passes 4 Napalm stacks to every mutant touching it that carries fewer. | +2.1 | +0.2 | +6.5 |
| Chassis | Swamp-King Altar | Ferment | Napalm ferments in the tank into acid: it bites shields and armor at x1.3. | +1.3 | -0.0 | +3.6 |
| Pump | Jelly Bellows | Glob Launcher | Twice a second one glob lands everything the pump would have sprayed on a 150 px splat, at x3, and sticks what it lands on for 0.3 s. | +1.0 | -0.7 | +2.6 |
| Igniter | Swamp-King Crown | Plague | A mutant that dies with Napalm on it passes 100% of its stacks, with the time each has left, to the nearest mutant. | +1.7 | +0.0 | +3.0 |
| Filter | Jelly Sieve | Seeps Through | Under a shield or armor, Napalm burns the health beneath at x1.5. On bare health it hits +80%. | +1.0 | +0.2 | +3.2 |
| Shroud | Bog Mitt | Tar Pit | Napalm slows 6% a stack, up to 55%. A mutant at the cap is stuck: every other hit it throws at the pig does nothing. | +2.4 | -0.2 | +7.1 |

**Thermite Slurry**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Forge-Heart Aorta | Smelter | Thermite hits +100%. Armor it breaks is smelted: 15 fuel back in the tank, 40 stacks on everything within 120 px, and that mutant takes +300% from everything for the rest of its life. | +1.6 | +0.2 | +3.2 |
| Nozzle | Forge-Heart Throat | Lance | The cone narrows to 67% of its width and reaches 40% further; everything in the line takes +60%, and its armor x3.5. | +2.0 | -1.8 | +5.0 |
| Chassis | Forge-Heart Altar | Heat Sink | Above half heat Thermite burns the gun's heat instead of fuel, and hits +50%. | +2.9 | +0.2 | +7.7 |
| Pump | Crucible Bellows | Forge Blast | The hotter the gun, the harder Thermite hits: up to +200% at full heat. It heats the gun 20% faster. | +1.4 | +0.0 | +2.2 |
| Igniter | Forge-Heart Crown | Spray | Armor Thermite breaks sprays 150% of its weight onto the armor of everything within 130 px. | +1.5 | -0.0 | +2.9 |
| Filter | Crucible Sieve | Cracked Open | Armor Thermite breaks stuns everything within 160 px for 2 s, and that mutant takes +200% from everything for 6 s. | +2.5 | -0.3 | +5.7 |
| Shroud | Slag Mitt | Tempered | Each armor Thermite breaks makes the next 160 units of any fuel hit +220%. | +2.7 | -0.1 | +3.9 |

**Ion Gel**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Storm Aorta | Storm Line | Every 3 s the line throws 60 Ion stacks and a 1.5 s stun on everything within 320 px of the muzzle. | +1.5 | -0.0 | +3.8 |
| Nozzle | Storm Throat | Chain Lightning | Ion Gel hits its cone +50%, then arcs to 10 more mutants beyond it at x14, each arc 10% weaker. Each mutant an arc reaches is jolted: stunned 0.5 s. | +1.4 | +0.4 | +2.5 |
| Chassis | Storm Altar | Parallel Circuit | Ion Gel bites armor and health at x1 its bite on shields, and with Ion Gel in a tank your other fuel bites shields at x3 or better. | +1.3 | +0.2 | +1.8 |
| Pump | Capacitor Bellows | Pulse | Ion Gel charges for 2 s and fires it all at once in a double cone at +150%, with a half-second stun. | +1.4 | -1.1 | +2.8 |
| Igniter | Storm Crown | EMP | A shield Ion Gel pops deals 40% of what it held to everything within 150 px, shields first. | +1.4 | +0.2 | +2.6 |
| Filter | Capacitor Sieve | Overload | A shield Ion Gel pops stuns everything within 110 px for 1 s, and that mutant takes +100% from everything for 4 s. | +1.8 | +0.5 | +2.5 |
| Shroud | Static Mitt | Static Field | Every 2.5 s, 35 Ion stacks and a 1.5 s stun on everything within 300 px of the pig. | +1.4 | +1.1 | +1.6 |

**Rocket Hooch**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Rocket Aorta | Rocket Line | Every 3 s a rocket lands 80 Hooch stacks and a 1 s stun on the thickest knot of mutants in range. | +1.4 | -0.1 | +3.5 |
| Nozzle | Rocket Throat | Fireball | A mutant that dies with Hooch on it goes up: x0.75 of what its Hooch had left lands on everything within 90 px. | +0.8 | -0.4 | +3.3 |
| Chassis | Rocket Altar | Kick | Every 50 units of Hooch the tank kicks: everything in the cone takes 36 extra stacks and a 0.4 s stun. | +1.8 | -0.0 | +4.5 |
| Pump | Moonshine Bellows | Redline | Past half heat Hooch hits harder the hotter the gun: +300% at full heat. It heats the gun 25% faster. | +1.4 | +0.1 | +2.4 |
| Igniter | Rocket Crown | Flashbang | A Hooch kill staggers everything within 80 px for 0.15 s and leaves 4 stacks on it. | +1.1 | +0.3 | +2.2 |
| Filter | Moonshine Sieve | Door-Kicker | A shield or armor Hooch breaks blows in: 50 stacks and a stagger on everything within 120 px. | +1.6 | +0.4 | +3.7 |
| Shroud | Mash Mitt | Rocket Vent | An overheat with Hooch loaded doesn't hurt: it is dumped forward as 160 stacks and a 2 s stun on everything in front, and heat drops to 30% (every 5 s). | +1.4 | +0.1 | +3.5 |

**Rad Syrup**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Half-Life Aorta | Half-Life | Rad Syrup burns x4 as long and ages x2 as fast. | +1.9 | +0.3 | +2.6 |
| Nozzle | Half-Life Throat | Dirty Bomb | A mutant that dies with Rad Syrup on it throws 34% of its stacks, at their age, and 110 fresh ones onto each of 3 mutants nearby. | +1.6 | +0.5 | +3.8 |
| Chassis | Half-Life Altar | Radiation Sickness | From its first dose a mutant sickens every 2 s: 12% slower and +48% from everything each time, down to half speed and +200%. | +1.8 | +0.6 | +2.4 |
| Pump | Isotope Bellows | Dose | Every Rad stack that has ever landed on a mutant raises Rad Syrup's damage on it by 10% (up to +400%). | +2.5 | +0.0 | +3.7 |
| Igniter | Half-Life Crown | Critical Mass | At 60 Rad stacks a mutant goes critical, once: 100% of what its Rad had left hits everything within 120 px, and each gets 15 stacks. | +2.1 | +0.1 | +3.4 |
| Filter | Isotope Sieve | Hard Glow | Under half health a mutant with Rad Syrup on it glows hard, once: stunned 2.5 s, +100% from everything for 6 s, and 80 stacks on everything within 120 px. | +1.4 | +0.1 | +2.8 |
| Shroud | Glowing Mitt | Glow | Each second a mutant with Rad Syrup on it passes 8 stacks to every mutant within 90 px that carries fewer. | +1.4 | +0.1 | +2.8 |

**Fryer Oil**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Deep-Fry Aorta | Seasoned Oil | Every kill with Fryer Oil adds 6% Fryer damage this run (up to +400%). Fire the tank dry and half the seasoning goes with the old oil. | +2.1 | +0.5 | +3.1 |
| Nozzle | Deep-Fry Throat | Fry Basket | The cone is 25% wider, and Fryer Oil bites shields and armor at x1.4. | +1.4 | +0.5 | +3.1 |
| Chassis | Deep-Fry Altar | Fry Station | Fryer Oil hits +90%, and +8% more for each raw cut you are carrying (up to +200% in all). | +1.6 | +0.2 | +2.8 |
| Pump | Crackling Bellows | Crispy | 1.5 s in the oil and a mutant is crispy: +400% from everything, it shatters under 25% health, and a crispy mutant that dies puts 2 fuel back in the tank. | +2.4 | +0.7 | +3.2 |
| Igniter | Deep-Fry Crown | Battered | The longer a mutant has been in the oil, the harder Fryer Oil hits it: +50% a second, up to +600%. Fried cuts are worth +50%. | +1.8 | +0.1 | +2.4 |
| Filter | Crackling Sieve | Tenderise | A shield or armor Fryer Oil has touched takes +400% from every fuel. Fryer Oil is +50% on bare health. | +1.5 | +0.2 | +2.5 |
| Shroud | Batter Mitt | Fried Stiff | A mutant Fryer Oil touched in the last 3 s is slowed 60%. | +2.1 | +1.2 | +3.3 |

All 49: mean +1.75, weakest +0.82, strongest +2.91.

**The five-piece bonuses** (worth: threat levels with the bonus on against off, two Showroom builds a set, three seeds)

| Set | Five pieces | Worth |
|---|---|---|
| Grease | Flare-up. Each T5 piece of the five adds 6.6%. A volley landing on something close (the six nearest mutants, or within 220 px) that flares hits x2 and costs no fuel. | +1.7 |
| Deep Fryer | Flare-up. Each T5 piece of the five adds 6.6%. A volley landing on something close (the six nearest mutants, or within 220 px) that flares hits x2 and costs no fuel. | +1.8 |
| Meltdown | Long Shot. Each T5 piece of the five adds 10.8%. A volley that takes it hits x2 and reaches 25% further. | +2.5 |
| Tesla | Long Shot. Each T5 piece of the five adds 10.8%. A volley that takes it hits x2 and reaches 25% further. | +2.3 |
| Boiler Room | Blowoff. Each T5 piece of the five adds 20%. At 50% heat or more, a volley that takes it hits x2 and stuns what it hits for 0.3 s. | +1.8 |
| Hellmouth | Blowoff. Each T5 piece of the five adds 20%. At 50% heat or more, a volley that takes it hits x2 and stuns what it hits for 0.3 s. | +1.5 |
| Glacier | Second Helping. Each T5 piece of the five adds 15.6%. A volley that takes it hits x2 and costs no fuel. | +1.5 |
| Slow Cooker | Second Helping. Each T5 piece of the five adds 15.6%. A volley that takes it hits x2 and costs no fuel. | +2.3 |
| Bandolier | Fresh Tank. Each T5 piece of the five adds 14.4%. A volley that takes it hits x2 and makes no heat. | +2.0 |
| Moonshine Run | Fresh Tank. Each T5 piece of the five adds 14.4%. A volley that takes it hits x2 and makes no heat. | +2.3 |
| Freezer | Cold Snap. Each T5 piece of the five adds 9.6%. A volley that takes it hits x2 on every mutant that is slowed, stunned or frozen and stuns them for 0.02 s. | +2.4 |
| Hot Plate | Sear. Each T5 piece of the five adds 20%. A volley that takes it hits x2 on everything at the far end of your flame (the last 50% of its reach) and stuns them for 0.7 s. | +1.7 |
| Nutcracker | Seam. Each T5 piece of the five adds 20%. A volley that takes it hits x3 on every mutant with a shield or armor still up and stuns them for 0.3 s. | +1.6 |
| Potluck | Heaped Plate. Each T5 piece of the five adds 7.2%. A volley that takes it hits x2 on every mutant already carrying 20 stacks or more and makes no heat. | +2.7 |
| Test Kitchen | Eureka. Each T5 piece of the five adds 6%. A volley that takes it hits x2 on every mutant a reaction went off on in the last 3 s and makes no heat. | +2.2 |
| Oven Mitts | Hot Handle. Each T5 piece of the five adds 20%. A volley that takes it hits x2 on everything close (the six nearest mutants, or within 220 px) and stuns them for 0.3 s. | +2.1 |
| Whole Hog | Prime Cut. Each T5 piece of the five adds 10.8%. A volley that takes it hits x2 on elites and bosses. | +2.7 |
| Last Call | One More Round. Each T5 piece of the five adds 20%. For 15 s after the threat level rises, a volley that takes it hits x2 and makes no heat. | +1.7 |

All 18: mean +2.04, weakest +1.47, strongest +2.74.

**Every set has a five-piece bonus**

- The eight sets outside the styles have one each: Cold Snap, Sear, Seam, Heaped Plate, Eureka, Hot Handle, Prime Cut, One More Round.
- The five old ones were resized or changed: Flare-up 9.6% a piece to 6.6%; Long Shot is the whole volley and reaches further; Blowoff stuns and no longer cools; Second Helping and Fresh Tank have no condition.
- An effect is one line of data now (`Balance.T5FX_DEF`: when it rolls, whom it hits, its perks), and the cards, the HUD and the guide write themselves from it.

**What each part of a build is worth now** (the 36 Showroom builds at T5, three seeds, each run whole and with one part taken away)

| Part | Threat it adds | Share | The target |
|---|---|---|---|
| Set bonuses | 4.9 | 34% | 35% |
| Keystone | 3.2 | 23% | 20% |
| Exotic | 3.1 | 22% | 20% |
| Affixes | 2.9 | 21% | 25% |

**The Showroom**

The same 36 builds, measured again: they average 26.8 at T4 and 30.2 at T5 (26.3 and 27.7 before). Two changed their exotic: the Ion Gel builds of Walk-In Freezer and Nutcracker wear Static Field, where Pulse added nothing.

| Build | Lab T4 | Lab T5 | The exotic adds |
|---|---|---|---|
| Bandolier Tar Pit | 23.3 | 27.2 | +2.5 |
| Bandolier Cracked Open | 23.0 | 26.0 | +1.2 |
| Boiler Room Fireball | 25.0 | 27.2 | +1.3 |
| Boiler Room Rendering | 25.3 | 27.8 | +6.0 |
| Fry Station Rendering | 28.0 | 31.3 | +4.6 |
| Fry Station Fried Stiff | 28.1 | 31.3 | +5.4 |
| Walk-In Freezer Tar Pit | 29.6 | 36.2 | +4.8 |
| Walk-In Freezer Static Field | 29.3 | 37.0 | +5.9 |
| Glacier Works Ferment | 26.6 | 29.2 | +1.8 |
| Glacier Works Cracked Open | 26.5 | 30.2 | +3.7 |
| Grease Monkey Heat Sink | 26.2 | 28.1 | +1.2 |
| Grease Monkey Ferment | 27.5 | 29.4 | +2.6 |
| Hellmouth Fireball | 29.4 | 35.6 | +5.5 |
| Hellmouth Tar Pit | 26.4 | 26.5 | +3.5 |
| Hot Plate Seeps Through | 30.5 | 34.4 | +10.8 |
| Hot Plate Cracked Open | 26.0 | 28.2 | +1.9 |
| Last Call Critical Mass | 23.8 | 26.1 | +0.5 |
| Last Call Fried Stiff | 25.0 | 28.7 | +3.1 |
| Meltdown Overload | 26.7 | 30.9 | +2.6 |
| Meltdown Kick | 25.3 | 28.9 | +1.7 |
| Moonshine Run Radiation Sickness | 24.8 | 28.1 | +1.4 |
| Moonshine Run Slick | 26.2 | 29.0 | +1.6 |
| Nutcracker Lance | 27.4 | 29.0 | +0.9 |
| Nutcracker Static Field | 25.8 | 28.5 | +1.2 |
| Oven Mitts Greased Feed | 28.0 | 30.3 | +1.0 |
| Oven Mitts Radiation Sickness | 27.5 | 30.5 | +1.1 |
| Potluck Redline | 25.8 | 29.1 | +2.0 |
| Potluck Fried Stiff | 28.1 | 33.7 | +5.7 |
| Slow Cooker Heat Sink | 26.8 | 31.1 | +4.3 |
| Slow Cooker Slick | 26.8 | 30.4 | +3.4 |
| Coilworks EMP | 28.6 | 31.7 | +3.1 |
| Coilworks Fireball | 25.3 | 28.7 | +0.7 |
| Test Kitchen Dirty Bomb | 27.1 | 30.5 | +2.0 |
| Test Kitchen Fried Stiff | 28.4 | 33.1 | +4.6 |
| Whole Hog Ferment | 28.2 | 32.8 | +4.0 |
| Whole Hog Cracked Open | 28.6 | 32.1 | +5.1 |

**Known rough edges**

- A bench figure is the mean of 12 runs and moves about 0.7 between sets of seeds. Fireball measured +2.9 on one set and +0.8 on the next.
- An exotic's worth depends on the build. Oven Mitts builds get little from most (they die of an empty tank); stuns are worth far more on Walk-In Freezer builds (+5 to +7); Seeps Through adds +10.8 to the Hot Plate Napalm build.
- A three-fuel Juggler build fires its exotic's fuel a third of the time and gets about a third of the rule. The bench leaves those builds out.
- Napalm on Test Kitchen with a Gatling Drum hangs the lab at threat 30 (too many stacks). It was not fixed.
- Custom orders can still ask for two sets of four and two.
- Tests: `tests/v0942_test.tscn` (41 checks). Five older checks of the replaced five-piece conditions are marked retired.

## What's new in v0.9.41 (the finished build and the 49 exotics)

A finished build is now **five pieces of one set, one keystone and one exotic**. Before, a full set was four pieces, an exotic had to push a set piece out, and the seventh slot held whatever was left. Everything below is sized to that. The lab work is in `EXOTICS_LAB.md` and `STRUCTURE_LAB.md`.

**The structure**

- **Every set has a five-piece bonus:** its T5 effect (Flare-up, Long Shot, Blowoff, Second Helping, Fresh Tank). It used to be a chance for every T5 piece worn. Now it needs five pieces, and each T5 piece among the five adds a fifth of it; five T5 pieces give what six gave. The 2, 3 and 4-piece bonuses are unchanged. The eight sets outside the styles had no T5 effect and have no five-piece bonus yet.
- **A build wears one exotic.** Putting a second one on sends the first back to the stash. A save that wore several keeps the igniter's (or the first found); the rest are in the stash, and the load says which.
- **An exotic is a T5 part** on the lane you choose (it was T4), and it **adds no flat damage** (every exotic used to add +100% to its fuel's stacks). It is its rule.
- **Affixes count for 86% of their roll.** The cards show the new figure. This is the lab's split of a build's power: set bonuses 35%, affixes 25%, keystone 20%, exotic 20% (measured before: 37 / 30 / 19 / 14).

**The 49 exotics, each with a rule of its own**

Before, 34 of the 49 shared their slot's effect word for word apart from the fuel's name. Now every one has its own rule, built on what its fuel is: Napalm spreads and sticks, Thermite works on armor, Ion Gel on shields, Hooch blasts, Rad Syrup builds up, Fryer Oil cooks, Lard greases. The numbers came out of about 4,000 lab runs.

**Rendered Lard**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Schmaltz Aorta | Rendering | Lard bites armor at x2 and shields at x1. A mutant that dies with Lard on it puts fuel back in the tank, more from a big one. |
| Nozzle | Schmaltz Throat | Slip | The touch of Lard takes a mutant's feet away: stunned 1.5 s, and again every 3 s. |
| Chassis | Schmaltz Altar | Greased Feed | Every 5 s the feed coughs grease over the cone: 4 Lard stacks and a 50% slow for 3 s. |
| Pump | Drippings Bellows | Gusher | Lard adds no heat, flows +100% and bites shields and armor at x1. |
| Igniter | Schmaltz Crown | Grease Bomb | A mutant that dies with Lard on it bursts: 3 Lard stacks plus 50% of the Lard it carried on everything around it, more and wider from a big mutant. |
| Filter | Drippings Sieve | Clarified | Lard bites shields at x2 and armor at x1. |
| Shroud | Tallow Mitt | Slick | Whatever the gun hits, with any fuel, is slowed 40% for a second. |

**Swamp Napalm**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Swamp-King Aorta | Never Dries | A new Napalm stack sets the burn of those already there back to full, and each one that lands makes Napalm hit that mutant 3% harder (up to +200%). |
| Nozzle | Swamp-King Throat | Contagion | Each second a burning mutant passes 4 Napalm stacks to every mutant touching it that carries fewer. |
| Chassis | Swamp-King Altar | Ferment | Napalm ferments in the tank into acid: it bites shields and armor at x1.3. |
| Pump | Jelly Bellows | Glob Launcher | Twice a second one glob lands everything the pump would have sprayed on a 150 px splat, at x3. |
| Igniter | Swamp-King Crown | Plague | A mutant that dies with Napalm on it passes 100% of its stacks, with the time each has left, to the nearest mutant. |
| Filter | Jelly Sieve | Seeps Through | Under a shield or armor, Napalm burns the health beneath at x1. |
| Shroud | Bog Mitt | Tar Pit | Napalm slows 4% a stack, up to 40%. A mutant at the cap is stuck: every other hit it throws at the pig does nothing. |

**Thermite Slurry**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Forge-Heart Aorta | Smelter | Thermite bites armor x2.5 as hard. |
| Nozzle | Forge-Heart Throat | Lance | A third of the cone and 40% more reach; armor in the line takes x3.5. |
| Chassis | Forge-Heart Altar | Heat Sink | Above half heat Thermite burns the gun's heat instead of fuel, and hits +50%. |
| Pump | Crucible Bellows | Forge Blast | The hotter the gun, the harder Thermite hits: up to +200% at full heat. It heats the gun 20% faster. |
| Igniter | Forge-Heart Crown | Spray | Armor Thermite breaks sprays 150% of its weight onto the armor of everything within 130 px. |
| Filter | Crucible Sieve | Cracked Open | Armor Thermite breaks stuns everything within 160 px for 2 s, and that mutant takes +100% from everything for 4 s. |
| Shroud | Slag Mitt | Tempered | Each armor Thermite breaks makes the next 160 units of any fuel hit +300%. |

**Ion Gel**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Storm Aorta | Storm Line | Every 4 s the line throws 20 Ion stacks and a 1 s stun on everything within 320 px of the muzzle. |
| Nozzle | Storm Throat | Chain Lightning | Ion Gel hits its cone as always, then arcs to 8 more mutants beyond it at x8, each arc 10% weaker. |
| Chassis | Storm Altar | Parallel Circuit | With Ion Gel in a tank, your other fuel bites shields at x3 or better. |
| Pump | Capacitor Bellows | Pulse | Ion Gel charges for 2 s and fires it all at once in a double cone at +80%, with a half-second stun. |
| Igniter | Storm Crown | EMP | A shield Ion Gel pops deals 20% of what it held to everything within 120 px, shields first. |
| Filter | Capacitor Sieve | Overload | A shield Ion Gel pops stuns everything within 110 px for 1 s, and that mutant takes +100% from everything for 4 s. |
| Shroud | Static Mitt | Static Field | Every 2.5 s, 25 Ion stacks and a 1.5 s stun on everything within 300 px of the pig. |

**Rocket Hooch**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Rocket Aorta | Rocket Line | Every 3 s a rocket lands 60 Hooch stacks and a 1 s stun on the thickest knot of mutants in range. |
| Nozzle | Rocket Throat | Fireball | A mutant that dies with Hooch on it goes up: x0.75 of what its Hooch had left lands on everything within 90 px. |
| Chassis | Rocket Altar | Kick | Every 50 units of Hooch the tank kicks: everything in the cone takes 36 extra stacks and a 0.4 s stun. |
| Pump | Moonshine Bellows | Redline | Past half heat Hooch hits harder the hotter the gun: +300% at full heat. It heats the gun 25% faster. |
| Igniter | Rocket Crown | Flashbang | A Hooch kill staggers everything within 80 px for 0.12 s and leaves 4 stacks on it. |
| Filter | Moonshine Sieve | Door-Kicker | A shield or armor Hooch breaks blows in: 50 stacks and a stagger on everything within 120 px. |
| Shroud | Mash Mitt | Rocket Vent | An overheat with Hooch loaded doesn't hurt: it is dumped forward as 80 stacks on everything in front, and heat drops to 30% (every 8 s). |

**Rad Syrup**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Half-Life Aorta | Half-Life | 75% of the Rad stacks that run out start their burn again, as old as they were. |
| Nozzle | Half-Life Throat | Dirty Bomb | A mutant that dies with Rad Syrup on it throws 34% of its stacks, at their age, onto each of 3 mutants nearby. |
| Chassis | Half-Life Altar | Radiation Sickness | From its first dose a mutant slows 12% every 2 s, down to half speed. |
| Pump | Isotope Bellows | Dose | Every Rad stack that has ever landed on a mutant raises Rad Syrup's damage on it by 10% (up to +400%). |
| Igniter | Half-Life Crown | Critical Mass | At 60 Rad stacks a mutant goes critical, once: 150% of what its Rad had left hits everything within 120 px, and each gets 20 stacks. |
| Filter | Isotope Sieve | Hard Glow | Under half health a mutant with Rad Syrup on it is stunned 2.5 s, once, and puts 40 stacks on everything within 120 px. |
| Shroud | Glowing Mitt | Glow | Each second a mutant with Rad Syrup on it passes 4 stacks to every mutant within 70 px that carries fewer. |

**Fryer Oil**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Deep-Fry Aorta | Seasoned Oil | Every kill with Fryer Oil adds 3% Fryer damage this run (up to +200%). Fire the tank dry and it is fresh oil again. |
| Nozzle | Deep-Fry Throat | Fry Basket | The cone is 25% wider, and Fryer Oil bites shields and armor at x1.4. |
| Chassis | Deep-Fry Altar | Fry Station | +5% Fryer damage for each raw cut you are carrying (up to +150%). |
| Pump | Crackling Bellows | Crispy | 2 s in the oil and a mutant is crispy: +200% from everything, and it shatters under 25% health. |
| Igniter | Deep-Fry Crown | Battered | Each stack of another fuel on a mutant makes Fryer Oil hit it 12% harder (up to +200%). Fried cuts are worth +50%. |
| Filter | Crackling Sieve | Tenderise | A shield or armor with Fryer Oil on it takes +300% from your other fuel. Fryer Oil is +30% on bare health. |
| Shroud | Batter Mitt | Fried Stiff | A mutant Fryer Oil touched in the last 2.5 s is slowed 50%. |

What the lab learned doing it:

- **More damage on one mutant does little; reaching the pack does a lot.** A run ends when the pig is swamped, so spreading fire, hitting shells across a crowd and stopping mutants are what move threat.
- **Stuns are the strongest lever in the game.** A 0.8 s stun on each Hooch kill was worth 8 threat levels and one run never ended. Flashbang's is 0.12 s.
- **A fuel that can't bite shells is left in the tank at depth,** so four of Lard's exotics and one of Fryer Oil's let the fuel bite shields or armor.
- **Sizes are a first fit.** Wearing its exotic adds 2.3 threat to a Showroom build on average, from +0.2 to +9.6. The lab's pilot flies timing rules (Pulse, Redline, Rocket Vent) by simple rules of its own, and four runs a figure is about half a threat level of noise.

**The Showroom, rebuilt from scratch**

The forty old builds are gone. The lab picked 36 new ones: for every set it tried each fuel, then each keystone the set's style feeds, then that fuel's exotics, and kept the two best with different first fuels; then every fuel was given at least four builds. An old save's order for a build that is gone becomes an order for a new build of the same set.

| Build | Style | Set | Fuels | Keystone | Exotic | Lab T4 | Lab T5 | The exotic adds |
|---|---|---|---|---|---|---|---|---|
| Fry Station Fried Stiff | Brawler | Deep Fryer | Fryer Oil, Rendered Lard | Feeding Frenzy | Batter Mitt (Fried Stiff) | 27.5 | 31.2 | +5.1 |
| Fry Station Rendering | Brawler | Deep Fryer | Rendered Lard, Fryer Oil | Flashpoint | Schmaltz Aorta (Rendering) | 29.7 | 34.6 | +7.2 |
| Grease Monkey Ferment | Brawler | Grease Fire | Swamp Napalm, Rocket Hooch | Flashpoint | Swamp-King Altar (Ferment) | 27.1 | 31.2 | +4.3 |
| Grease Monkey Heat Sink | Brawler | Grease Fire | Thermite Slurry, Rocket Hooch | Flashpoint | Forge-Heart Altar (Heat Sink) | 26.1 | 28.8 | +1.8 |
| Oven Mitts Greased Feed | Brawler | Oven Mitts | Rendered Lard, Thermite Slurry | Feeding Frenzy | Schmaltz Altar (Greased Feed) | 27.7 | 27.8 | +0.3 |
| Oven Mitts Radiation Sickness | Brawler | Oven Mitts | Rad Syrup, Thermite Slurry | Feeding Frenzy | Half-Life Altar (Radiation Sickness) | 27.9 | 27.9 | +0.4 |
| Whole Hog Ferment | Brawler | Whole Hog | Swamp Napalm, Rendered Lard | Flashpoint | Swamp-King Altar (Ferment) | 27.7 | 30.6 | +3.6 |
| Whole Hog Cracked Open | Brawler | Whole Hog | Thermite Slurry, Rendered Lard | Flashpoint | Crucible Sieve (Cracked Open) | 27.5 | 27.6 | +0.9 |
| Meltdown Kick | Lancer | Meltdown | Rocket Hooch, Ion Gel | Flashpoint | Rocket Altar (Kick) | 25.1 | 27.2 | +1.1 |
| Meltdown Overload | Lancer | Meltdown | Ion Gel, Rocket Hooch | Can Opener | Capacitor Sieve (Overload) | 26.8 | 27.9 | +2.3 |
| Nutcracker Pulse | Lancer | Nutcracker | Ion Gel, Thermite Slurry | Can Opener | Capacitor Bellows (Pulse) | 25.1 | 25.9 | +1.3 |
| Nutcracker Lance | Lancer | Nutcracker | Thermite Slurry, Rocket Hooch | Flashpoint | Forge-Heart Throat (Lance) | 26.6 | 26.8 | +1.4 |
| Coilworks Fireball | Lancer | Tesla Coilworks | Rocket Hooch, Ion Gel | Flashpoint | Rocket Throat (Fireball) | 25.2 | 26.9 | +0.3 |
| Coilworks EMP | Lancer | Tesla Coilworks | Ion Gel, Rocket Hooch | Can Opener | Storm Crown (EMP) | 26.8 | 30.3 | +3.5 |
| Boiler Room Fireball | Furnace | Boiler Room | Rocket Hooch, Thermite Slurry | Fever Grip | Rocket Throat (Fireball) | 24.5 | 25.2 | +1.5 |
| Boiler Room Rendering | Furnace | Boiler Room | Rendered Lard, Thermite Slurry | Fever Grip | Schmaltz Aorta (Rendering) | 24.9 | 25.7 | +3.9 |
| Hellmouth Fireball | Furnace | Hellmouth | Rocket Hooch, Thermite Slurry | Fever Grip | Rocket Throat (Fireball) | 28.8 | 34.6 | +9.6 |
| Hellmouth Tar Pit | Furnace | Hellmouth | Swamp Napalm, Rocket Hooch | Double Distill | Bog Mitt (Tar Pit) | 25.2 | 25.4 | +2.4 |
| Hot Plate Seeps Through | Furnace | Hot Plate | Swamp Napalm, Thermite Slurry | Fever Grip | Jelly Sieve (Seeps Through) | 27.3 | 27.3 | +5.2 |
| Hot Plate Cracked Open | Furnace | Hot Plate | Thermite Slurry, Rocket Hooch | Fever Grip | Crucible Sieve (Cracked Open) | 25.5 | 25.2 | +0.8 |
| Walk-In Freezer Pulse | Miser | Walk-In Freezer | Ion Gel, Rocket Hooch | Can Opener | Capacitor Bellows (Pulse) | 29.0 | 29.2 | +3.6 |
| Walk-In Freezer Tar Pit | Miser | Walk-In Freezer | Swamp Napalm, Ion Gel | Can Opener | Bog Mitt (Tar Pit) | 27.3 | 28.5 | +3.7 |
| Glacier Works Ferment | Miser | Glacier Works | Swamp Napalm, Rendered Lard | Flashpoint | Swamp-King Altar (Ferment) | 26.7 | 27.9 | +1.8 |
| Glacier Works Cracked Open | Miser | Glacier Works | Thermite Slurry, Rendered Lard | Flashpoint | Crucible Sieve (Cracked Open) | 26.3 | 28.4 | +3.5 |
| Slow Cooker Slick | Miser | Slow Cooker | Rendered Lard, Fryer Oil | Flashpoint | Tallow Mitt (Slick) | 25.4 | 27.2 | +0.9 |
| Slow Cooker Heat Sink | Miser | Slow Cooker | Thermite Slurry, Rendered Lard | Flashpoint | Forge-Heart Altar (Heat Sink) | 27.0 | 27.2 | +1.6 |
| Bandolier Tar Pit | Juggler | Bandolier | Swamp Napalm, Thermite Slurry, Ion Gel | Gatling Drum | Bog Mitt (Tar Pit) | 22.6 | 24.0 | +1.7 |
| Bandolier Cracked Open | Juggler | Bandolier | Thermite Slurry, Rocket Hooch, Ion Gel | Gatling Drum | Crucible Sieve (Cracked Open) | 22.8 | 24.3 | +1.9 |
| Last Call Fried Stiff | Juggler | Last Call | Fryer Oil, Rocket Hooch, Thermite Slurry | Gatling Drum | Batter Mitt (Fried Stiff) | 24.3 | 25.5 | +1.3 |
| Last Call Critical Mass | Juggler | Last Call | Rad Syrup, Rocket Hooch, Thermite Slurry | Gatling Drum | Half-Life Crown (Critical Mass) | 24.1 | 24.6 | +0.6 |
| Moonshine Run Slick | Juggler | Moonshine Run | Rendered Lard, Rocket Hooch, Thermite Slurry | Reaction Chamber | Tallow Mitt (Slick) | 25.4 | 26.3 | +1.5 |
| Moonshine Run Radiation Sickness | Juggler | Moonshine Run | Rad Syrup, Rocket Hooch, Thermite Slurry | Reaction Chamber | Half-Life Altar (Radiation Sickness) | 24.5 | 25.1 | +0.9 |
| Potluck Fried Stiff | Juggler | Potluck | Fryer Oil, Rendered Lard, Thermite Slurry | Gatling Drum | Batter Mitt (Fried Stiff) | 28.1 | 28.1 | +1.8 |
| Potluck Redline | Juggler | Potluck | Rocket Hooch, Rendered Lard, Thermite Slurry | Gatling Drum | Moonshine Bellows (Redline) | 25.6 | 27.0 | +1.1 |
| Test Kitchen Fried Stiff | Juggler | Test Kitchen | Fryer Oil, Rocket Hooch, Thermite Slurry | Gatling Drum | Batter Mitt (Fried Stiff) | 27.6 | 27.6 | +0.8 |
| Test Kitchen Dirty Bomb | Juggler | Test Kitchen | Rad Syrup, Rocket Hooch, Thermite Slurry | Gatling Drum | Half-Life Throat (Dirty Bomb) | 25.4 | 26.9 | +0.7 |

Lab: a robot pig at the build's home map from threat 20, every part Malevolent with near-perfect rolls, two seeds. The 36 average 26.3 at T4 and 27.7 at T5.

**Known rough edges**

- The exotics' sizes vary more than they should (see above). Hellmouth Fireball's +9.6 is the outlier.
- Several exotics pull the same lever with different numbers (bite shells; stun on an event).
- Custom orders can still ask for two sets of four and two; the five-piece bonus needs five of one.
- About 140 checks in older tests looked at the old exotics, the per-piece T5 effect, the old Showroom builds or affixes at full roll. They are marked `retired(...)`: reported, not counted.
- Tests: `tests/v0941_test.tscn` (37 checks).

## What's new in v0.9.40 (new mutants, bosses and marks)

The mutants and bosses are redrawn (PixelLab). Nothing about balance changes: pools, speeds, hit sizes and seeded hordes are as they were in v0.9.39.

- **A different creature on every theme.** Each of the five mutants has its own body on each of the four map themes: 20 sheets. They are mutated flesh wearing whatever junk lies around that kind of place. The roadside (Balanced) ones are the base sheets; the Armor, Shield and Health maps use `enemy_<type>_<theme>`.

| | Balanced (roadside) | Armor (scrapyard) | Shield (glow) | Health (wet) |
|---|---|---|---|---|
| Skitter | `skitter.png` | `skitter_armor.png` | `skitter_shield.png` | `skitter_health.png` |
| Shambler | `shambler.png` | `shambler_armor.png` | `shambler_shield.png` | `shambler_health.png` |
| Glowbag | `glowbag.png` | `glowbag_armor.png` | `glowbag_shield.png` | `glowbag_health.png` |
| Scrapper | `scrapper.png` | `scrapper_armor.png` | `scrapper_shield.png` | `scrapper_health.png` |
| Hulk | `hulk.png` | `hulk_armor.png` | `hulk_shield.png` | `hulk_health.png` |

- **The 20 old cosmetic variants are gone** (hookjaw, potbelly, roadsign and the rest). A place's mutants now all wear its theme. `EnemyDB.pick_art()` still spends one roll, so a seeded run spawns the hordes it did before.
- **Bosses have their own bodies.** A boss used to be a mutant drawn 1.9 times bigger. Now each theme has a boss body (256x256 frames, four-frame walk): The Regular (Balanced), The Wreck (Armor), The Lantern (Shield), The Bloat (Health). Each of the 16 bosses wears its own piece on its head (`boss_pieces/<destination>.png`): Old Gristle's cap, the Haggler King's crown, the Rust Colossus's helmet and so on. Its hit size, speed and pools are unchanged.
- **Marks.** An elite carries a yellow radiation sign dripping slime over its bars; a boss carries a skull in green flames. They bob, and go out when it dies.
- `Art.has_sprite(id)` asks whether a sprite exists without the warning `Art.def()` gives. `BossDB.body_art(dest)` and `BossDB.piece_art(dest)` name a boss's art.
- Not in this build: the flamethrower parts and tanks (the rig's modularity is being worked out first) and new battlefields.
- Tests: `tests/v0940_test.tscn` (43 checks).

## What's new in v0.9.39 (eight sets outside the styles)

A scan of the ten sets found that all of them do one job: more damage to mutants, two sets to a style. This build adds eight sets that belong to no style. Any build can wear them, each does something no other set does, and two add no damage at all. Twelve candidates were prototyped and measured over about 6,200 lab runs (SETS_LAB.md); eight are here, three are held (Pilot Light, Carving Station, Trophy Wall) and one was dropped (One Pot).

**What a second set costs.** A build has six set slots beside its keystone. In the lab, a finished T5 build that gave up 2, 3 or 4 of its own six pieces lost about 0.7, 1.8 or 2.7 threat levels. The six new sets that deal damage were sized to give about that back on the builds they suit, so they are a sideways choice. The other two give back less and pay in what comes home.

| Set | 2 pieces | 3 pieces | 4 pieces | Home |
|---|---|---|---|---|
| **Hot Plate** | The far end of your flame leaves a burning patch (4 s): 32 stacks a second on mutants in it | 64 stacks a second, and mutants on it slow 30% | FIREBREAK: 96 stacks a second, and touching patches last as long as any one is fed | Smelter Pits |
| **Nutcracker** | A broken shield drops Chemicals and broken armor drops Scrap; +40% vs shields and armor | A shell that breaks bursts: 60% of it comes off the same shell of mutants within 120 px | CRACK: 120%, and a shell a burst breaks bursts too | Tank Graveyard |
| **Walk-In Freezer** | Burning mutants slow by 6% a second, up to 40% | At full chill a mutant freezes for 2 s, once every 6 s (a boss 1 s) | SHATTER: a frozen mutant that dies bursts for 25% of its health within 100 px; under 15% health a frozen mutant breaks | Static Fields |
| **Potluck** | A burning mutant passes 5 stacks a second to each mutant touching it | 10 stacks a second, to mutants within 40 px | PATIENT ZERO: the mutant carrying the most stacks shares half of them each second within 150 px | Bloat Marsh |
| **Test Kitchen** | A fuel reaction lands 5% of everything burning on the mutant at once | 14%; reactions wait half as long, each pair of fuels on its own wait | CHAIN REACTION: 23%, and a reaction goes off on the 2 nearest burning mutants too | The Food Court |
| **Oven Mitts** | The pig heals 1 HP each threat level | COOKED: a mutant carrying 30 or more stacks does no damage when it reaches you | SECOND WIND: once a run, a killing hit leaves you at 3 HP with full armor and lights everything near the truck | Rust Flats |
| **Whole Hog** | Every kill drops its materials | Elites and bosses drop their hoard twice (not the meat) | NOSE TO TAIL: getting out brings one more crate for every boss killed, at a better quality | The Flesh Farms |
| **Last Call** | The horn sounds 15 s before the truck (not 10) and its window pays ×4 (not ×3) | The gun makes no heat while the truck is starting | ENCORE: when the truck arrives the horn sounds once more: another wave, another window, another 30 s | Dead Drive-In |

**What the lab measured** (threat added at 2 / 3 / 4 pieces, against the 0.7 / 1.8 / 2.7 they cost)

- **Hot Plate** 0.7 / 1.3 / 2.7. The evenest of the eight: the same on Flashpoint builds as on the rest.
- **Nutcracker** 0.6 / 1.7 / 2.9. Best on Flashpoint builds.
- **Walk-In Freezer** 0.8 / 1.3 / 3.2 with Shatter at 30%. It ships at 25%, which four builds measured about 0.5 lower at four pieces.
- **Potluck** 0.8 / 1.6 / 2.4. Nothing on Flashpoint builds; +7 on one Napalm build.
- **Test Kitchen** 0.9 / 1.9 / 2.8 on builds whose fuels react. Nothing at all on builds whose fuels don't.
- **Oven Mitts** 0.0 / 1.8 / 2.8. A partner set: it starts at three pieces. Nothing on Flashpoint builds.
- **Whole Hog**: in a run that leaves at threat 21, four pieces brought home 3 times the materials, 1.5 times the exotic material and twice the keystones. Two pieces: 2.6 times the materials.
- **Last Call**: two pieces add 16% to a run's meat, Encore 66% (and 23% to the materials). Three of forty Encore runs died, all on the weakest build tried.

**Rules worth knowing**

- **Three sets need something burning.** Cooked, Potluck and Test Kitchen count stacks on a mutant or fuel reactions, so they do nothing under the Flashpoint igniter, which lands a stack's whole burn at once.
- **Spatter is left out of Test Kitchen.** Its wait isn't halved or split by fuel pair and it never chains. Sped up, it doubled a pack's stacks every second without end.
- **A stack Patient Zero shares isn't shared again**, for the same reason.
- **The plain per-piece bonus:** Hot Plate, Whole Hog and Last Call carry it at half Tesla's size and Nutcracker at a quarter. With it, two pieces of Whole Hog or Last Call cost about 0.2 threat and four about 1.9. The other four sets have none.
- **No T5 effect, no style.** The new sets have no shared T5 effect and count toward no style.

**Where they are**

- Pieces drop at each set's home map, which it shares with the set already there. Blueprints cost favor with that map's faction, like every set's.
- Custom builds can ask for them as a first or second set, and the 8-Ball's orders, crafting and loot filter treat them like any set.
- No Showroom ad wears one yet.
- On screen: Hot Plate's patches are drawn in their fuel's colour; FROZEN, SHATTER, CRACK, COOKED, PATIENT ZERO and +HP pop where they happen; SECOND WIND and ENCORE are banners.

**Not checked**

- A robot played every lab run on finished T5 kits, starting at threat 20. Nothing was measured in a first-hour run.
- The sets were sized on builds without exotics or behaviors.
- The new effects were run in a drawn game without errors but not looked at in a window. They use plain circles and text; there is no new art, and the new pieces reuse existing part sprites.
- The Freezer's 25% Shatter was measured on four builds, not all nine.

## What's new in v0.9.38 (the hands, punched up)

An audit of everything automatic (the Magic 8-Ball, the Overseer, the crew's auto-send, the Shoggoth) found twelve bugs and a list of missing controls. This build fixes the bugs and adds the controls chosen in the survey.

**Fixed**

- **Picks and crafting follow the build the run is for.** The list goes round a goal a run, but the targeted-loot pick and the crafting still followed the first build on it. A run for another kind of goal crafts for the first build and buys no pick.
- **Your kit is left alone unless you say otherwise.** With EQUIP BEST off, loot and crafted parts for an order were still put on you. Now one build can be marked **WEAR** (on its goal in AUTOMATION, or WEAR IT in the Showroom) and the 8-Ball dresses you for that build only. With no mark it never touches what you wear: an order's parts are locked and kept in its saved loadout, and the order is done when you own the whole kit. A save with EQUIP BEST on keeps dressing you for the first build until you set or clear a mark.
- **The saving reserve lets go.** When a goal was saving Sprinkles, the Overseer and the chef's contracts held off, and kept holding off after the 8-Ball was switched off or the goal removed.
- **A still goal no longer reads DONE** when the yard expansion it needs is short of materials. It gathers them.
- **Picks don't spend favor a build is saving** for its own exotic or set blueprints.
- **PUT THE 8-BALL AWAY asks first,** unlocks the parts it had locked and removes its orders' saved loadouts.
- **X on a build goal removes its saved loadout,** as CANCEL ORDER does. A spent budget does the same.
- **<> can't list a goal twice.**
- **The same set piece crafted again and again.** A new piece ranked below an older copy that was already on the build's lane, was let go, scrapped and crafted again next run. Set pieces now rank by tier before lane.
- **The first countdown uses the wait you set.** (Found while testing this build.)
- **Stale words** on the 8-Ball's list, HELP THE CREW, CREW FARMS and three guide pages. The chef's button on THE HANDS row opens the Kitchen once the chef is hired. A materials step's bar no longer sits at a third while it counts as done.

**New**

- **HOLD 8-BALL** beside FIGHT stops the countdown; FIGHT is then your own run. While it counts, FIGHT is **GO NOW**. The countdown also waits while you type or have a dropdown open.
- **The wait** between runs: 3, 8, 15 or 30 seconds.
- **Stops** (AUTOMATION, RUNS): after the next run; after 5, 10, 25 or 50 runs; or when the stash passes 300, 500, 1,000 or 2,000 parts. With a stash limit set, **KEEP GOING** scraps the weakest unlocked parts down to the limit instead of stopping (never an exotic, a keystone, or anything worn or locked).
- **A run you start yourself is yours.** With the 8-Ball on but held, or at the Gauntlet, you drive (unless REMOTE CONTROL is on) and the result screen waits for you.
- **A death passes the turn** to the next goal on the list.
- **The Shoggoth starts the truck at 3, 5, 10 or 20 HP.** It was 5, fixed.
- **Held materials.** The Overseer leaves the Scrap, Bits and Chemicals the 8-Ball's current step is waiting for. YARD shows what is held.
- **The Overseer's groups can be put in order** (YARD, the arrows on each group). It buys from the first group first, cheapest first within a group.
- **SCRAP WHAT NO ORDER WANTS spares an upgrade** for the kit you wear: a part on the same lane as the one in that slot that is a higher tier, or the same tier at a higher quality.
- **The log** keeps 200 lines, shows one hand at a time if you ask, and folds the Overseer's purchases into one line a minute.
- **While you were away.** When you come back to the Smokehouse, AUTOMATION shows what the hands did since your last click: runs, deaths, parts kept and scrapped, Sprinkles gained or spent.
- **A meow and a note on FIGHT** when the 8-Ball stops itself, pauses a goal or finishes one. The note stays until you click it.
- **A reputation goal for every faction** works the faction nearest the level until it's there, then the next. It used to go to whichever was furthest behind, a new map every run.

**Not changed, by choice:** the materials and favor amount goals taken out in v0.9.24 stay out, and the Overseer gets no spending cap or never-buy list.

**Not checked:** the new screens passed the automatic layout audit (nothing overlapping or cut off) but were not looked at in a rendered window. The meow is a synthesised sound; say if it doesn't sound like one.

## What's new in v0.9.37 (new flames)

Wide cones and big flows had turned the fire into a flat sheet of one colour. This build changes how a wide flame is drawn. It is on by default; Settings has NEW FLAMES and OLD FLAMES beside FIRE EFFECTS.

- **Licks and rolling gouts.** A cone of 30 degrees or more burns as many licks of flame with darker veins between them, and the fuel leaves in gouts that roll outward. White heat stays at the root and down a thin spine, so the body keeps its fuel's colour. Narrow jets (the starter's included) look as they did.
- **Flow shapes the flame.** A low flow on a wide nozzle is thin and wispy; a high one has fatter licks, bigger gouts closer together and a longer hot core. (Flow did not change the flame's look before.)
- **Multi-fuel kits weave their fuels.** A Gatling kit showed each fuel as one wedge of the cone. Now each lick carries one of the firing fuels in turn, with a seam between neighbours. Fire on the ground, pools and thrown blobs keep the colour of the fuel they are.
- **The licks trail a swing.** Fire further out left the gun earlier, so the flame bends behind a fast turn.
- **Every fuel reaction has its own shape,** drawn in the reacting fuel's colour where it goes off, about two and a half times the old burst's size and lasting 1.3 seconds, up to eight at once: Spatter throws droplets out in a ring, Breach showers sparks upward, Hot oil pops bubbles, Static jolt drops a forked bolt, Burn-off is a tall tongue of flame, Flashover a flash and a racing ring, Fallout slow ripples, Tar dark gobs running down, Inferno a wide ring of fire, Thermal shock a white cross crack. (Isotope arc uses the jolt's bolt.) They replace the plain burst of fire every reaction used to share.
- **A tank swap** lights the new fuel with a brighter first gout.
- **Where it applies.** LIVE HIGH and LIVE ULTRA. LIVE LOW keeps the old flames (its fire is too coarse for licks), and CLASSIC fire is untouched. Nothing about damage, range or cone changes: this is how the fire is drawn.
- **Not measured on a graphics card.** Under a software renderer the new flames cost about 3% more per frame than the old ones. If your frame rate drops, switch to OLD FLAMES and say so.

## What's new in v0.9.36 (nothing in the way)

- **The EMPORIUM button no longer covers the SHOWROOM and AUTOMATION tabs.** Once a truck is sold the button sits on the tab row; it was placed where those two tabs are, so they could not be clicked. It now has its own place right of the tabs, and GUIDE and MENU move over to make room. Before a truck is sold the row is as it was.
- **The layout check looks for anything in the way.** On every screen it audits (126 of them: each tab and its pages, the menus, the guide, a run, a new game, a second truck's first minutes, the Emporium and the new-truck sheet) it now tests everything you click, at fifteen points each, for something else lying on top, and for words that are not its own running across it. The Emporium button was the only case it found.

## What's new in v0.9.35 (auto-equip off, volumes kept)

- **Auto-equip on orders is off by default.** EQUIP BEST AFTER EACH RUN UNTIL MATCHED starts switched off in a new game and when you hire the 8-Ball. A save that had it on keeps it on.
- **Your volumes come with your save.** Every build keeps its own folder, so each new build used to start at the default volume. A save now carries the master and music volumes, and importing a save sets them. A save from before this build has none written in it, so the import reads them from that build's settings file beside it. Loading a save of the build you're in leaves the settings alone.

## What's new in v0.9.34 (the itemization build)

An audit of the game's parts against six things Diablo IV learned about items, then about 8,000 lab runs and three surveys. The decisions are yours throughout; where the lab disagreed with the plan, the notes say so. The full record is `itemization-program-v0934`.

**Lanes**
- Five lanes that no lab build would wear were lifted. They were weak for plain reasons: stack damage sits at its +350% cap on a finished kit, so Fan's and Flash's "+stack damage" did nothing; Siphon and Accumulator gave up all pump pressure; Lance had no damage line.
  - **Lance:** range ×1.2 (was 1.04), +40% burn (15%), and +110% on what stands beyond the long-range line.
  - **Fan:** cone ×1.5, and +90% on every stack as a plain bonus outside the cap.
  - **Accumulator:** full pump pressure, +125% flow for the first 3 s of a burst.
  - **Siphon:** pressure ×1.2, +10% range, and the active tank refills at its full rate while firing.
  - **Flash:** +55% on every stack outside the cap, −30% burn, half an igniter's burn bonus.
- **A set piece can be re-forged to any lane.** The bonus counts the piece; the lane is yours. With the lifted lanes the lab's builds spread out: nozzles Bloom 25, Lance 11, Fan 4 (they were 40, 0, 0 with lanes free and the old numbers); pumps Booster 24, Siphon 9, Accumulator 7.

**Keystones**
- **Three replaced.** Afterburner, Blood Line and Backdraft Ring stayed worth less than a plain lane part whatever their numbers. In their slots:
  - **Feeding Frenzy** (nozzle): a kill streak. +10% on every stack a kill, an elite counting five, up to +250%; it drains after 2 s without a kill. Cone +80%.
  - **Reaction Chamber** (pump): +300% reaction power, +20% heat. (You approved +600%; under the final rules that put its ten builds two levels above everyone else at T5, so it ships at +300%, where they sit level with the field. Say if you want it back.)
  - **Can Opener** (fuel line): shields, armor and health all take your fuel's best multiplier, ×1.3.
  - One you own becomes its replacement and keeps its affixes, behavior and Temper.
- **Three re-sized.** Gatling Drum's stacks land at 60%. Flashpoint lands ×1.4 (was 1.6) and ×2.8 more on anything close. Fever Grip gives +25% a 5% of heat (was 7%). Double Distill is unchanged.
- Not delivered: a keystone that is best on its own style, and a Lancer keystone (two tries failed in the lab).

**Sets, affixes, exotics**
- **Affixes:** Potent, Pressurized, Recycling, Sticky and Catalytic roll half what they did, and the ones on parts you own are halved to match. Bulging, Cooled and Searing keep their size.
- **Sets grow with their pieces.** A set's stat lines scale with its pieces' tier, and from 2 pieces each of your four best adds a plain bonus to every stack by its tier, sized set by set (a set's card gives its numbers). In the lab every set is now worth 1.75 to 2.55 threat at T5 (they were 0.3 to 1.6), and a T5 build's affixes, keystone and set are each worth two to three levels.
- **A T5 effect for every set,** each a chance per T5 piece, rolled once a volley while its condition holds, landing double with a perk: the **flare-up** (Brawler sets, now 8%), **Long Shot** (Lancer sets, 8%: beyond the long-range line ×2.5), **Blowoff** (Furnace sets, 10%: at 50% heat or more, no heat from the volley), **Second Helping** (Miser sets, 2%: tank under half, the volley is free), **Fresh Tank** (Juggler sets, 1.5%: within 2.5 s of a swap, the volley is free).
- **Exotics:** every exotic adds +100% to its own fuel's stacks, outside the cap. In the lab an exotic had fallen behind the lifted lane parts; with this the upgrade is worth +0.7 on average. The 49 were not tuned one by one.

**Drops**
- **Greater rolls.** 5% of salvaged parts with an affix carry one: that affix sits at ×1.5 of its top roll, marked ◆ on the card. Only a drop has one. Optimize can't reach it, and rerolling that affix loses it. Never on a keystone or an exotic. A full kit of them is worth about half a tier step.
- **T5 salvage:** from threat 24, 10% of a crate's parts are T5.

**Close, long range, and what your fuel did**
- **Close** is now the six mutants nearest the muzzle, or anything within the old distance. The lab found the old distance was never weak (it holds when mutants are at the truck, which is when a run is decided), and that the nearest six alone would have cost builds a third of a level; together they hold 2.5 times as often and move no build.
- **Long range** starts at 450 px (it was 300, which four fifths of your fuel met).
- **After a run** the summary says what share of your fuel landed close, at long range, on elites, and was fired hot. The flamethrower's status keeps the last run's.

**Refine**
- **FORGE UP:** a lane part or a set piece goes up one tier and keeps its affixes, behavior, half-step and Temper, for 90% of a fresh craft. Keystones and exotics stay T4.
- Temper's text says T4 and T5.

**The Showroom:** the forty ads were re-picked (lanes and keystones) and re-measured at T4 and T5 under these rules. All seven keystones are on some ad (Flashpoint 12, Reaction Chamber 10, Feeding Frenzy 7, Fever Grip 4, Gatling Drum 3, Can Opener 2, Double Distill 2). The lab's averages: T4 25.9 (it was 25.2), T5 28.5 (26.1), the five styles within 1.1 of each other at T5. **T5 is now worth about 2.6 levels over T4, where it was 1.0:** every set's T5 effect and the tier-scaled piece bonus all arrive at T5. That is more than the two levels you accepted, and worth a look after some real runs. The ads keep their exotic upgrades, with gains measured under the new rules (before the last keystone re-pick).

**Not in this build, by decision:** boss marks, Temper's capstone and its evening-out.

## What's new in v0.9.33 (the flare-up)

The T5 round left Brawlers behind: T5 gear was worth +0.32 threat to them and about +1.0 to every other style. The lab (flare0933, the eight Brawler ads at T4 and T5, three seeds each) found why: at T5 a Brawler's flow nearly doubles but its tank doesn't, so it spends more of the run empty (Fry Cook fires 43% of the time at T4 and 24% at T5). More damage alone barely helped. Your decisions, all as recommended:

- **The flare-up, the game's first crit, on the two Brawler sets.** Every T5 piece of Grease Fire or Deep Fryer you wear adds 6% to the chance. When a volley lands on something within 220 px of the muzzle it rolls once; on a flare, everything that close takes double burn from that volley and the volley costs no fuel. A full T5 kit flares about three close volleys in ten. FLARE pops over what it hits.
- **T5 pieces only.** Pieces below T5 add nothing, so every T4 number stays exactly as it was.
- **What it's worth:** Brawlers now gain +0.89 threat from T5 (damage alone: +0.56; free volleys alone: +0.72). The eight Brawler ads carry new T5 lab numbers; nothing else moves, since no other style's ad wears these sets.
- **Where you see it:** a T5 line on both sets wherever their bonuses are listed (the Workbench, a piece's details, the Showroom, the guide), your chance on the flamethrower's status and on the run's HUD.
- **Left as they are:** one number for both sets (Deep Fryer ads gain +1.09, Grease Fire ads +0.68), and the Grease Bomber, which reaches the same threat at T4 and T5 on every seed for a reason that isn't damage or fuel.

## What's new in v0.9.32 (the fifth tier)

The T5 lab round (balance-report-v0932) found T5 as v0.9.28 built it worth +0.47 threat, half of what T3 to T4 is worth (+0.81). Your decisions, all as recommended:

- **T5 is a full tier step ("T5+").** A T5 line flows 60 a second (T4: 40), a pump adds +55% pressure (35%), an igniter +60% burn (38%), a filter +52% potency (32%), a shroud holds 260 heat and cools 70 a second (200, 50), and a T5 chassis carries ×2.4 tank capacity (×1.6), still with 3 mounts. In the lab that's +0.97 threat over the same build at T4, about one tier step; the forty builds' spread widens a little (sd 1.39 to 1.67). Brawlers gain least (+0.3): their power is the Flashpoint igniter and close-range sets, which a tier doesn't change. That's accepted for now, pending real play.
- **The price stays:** three times a T4 in Sprinkles (◆36,000 a lane part before the craft discount) and 180 of the slot's material. Keystones and exotics stay T4; in a T5 kit a keystone is still worth +1.6 threat and an exotic +0.35.
- **The hands build orders at T5 from best threat 24.** Your order tier is your top craft tier now. CRAFT FOR THE ORDERS makes T5 lane parts, and crafts a build's set pieces again at T5 when you only own them lower (with the blueprint), within THE HANDS KEEP. EQUIP BEST and the order count an order done at T5, and a TOP TIER budget waits for T5. The order's plan says T5 is crafted at the Workbench, and the 8-Ball doesn't farm runs for it (it still farms a lane you're missing below T4). Salvage still stops at T4.
- **The Showroom prints the number for your tier.** Every ad has a T4 and a T5 lab number from the new round (both under today's rules, map rules included; the T4 numbers replace v0.9.24's). Below best threat 24 an ad prints its T4 number and the T5 one after it; from 24 it prints the T5 one. The guide's Showroom table has both.
- v0.9.32 has its own save folder. A v0.9.31 save imports slot by slot.
- Tests: `tests/v0932_test.gd` (26 checks). Dev: `tools/balance/t5lab0932.py`, results in `tools/balance/results/t5lab0932_summary.csv`.

## What's new in v0.9.31 (the second sweep)

More from the bug hunt: a save that crossed every fold at once (Shards, vats, a cat's kit, orders for cats, a v0.9.24-retired set piece) loads clean; two small things it showed.

- The welcome-back note for folded buildings printed the Sprinkles sign twice ("◆◆439,876"); once now.
- The Overseer doesn't buy Crew Training until there is a cat on the crew to train.
- v0.9.31 has its own save folder. A v0.9.30 save imports slot by slot.

## What's new in v0.9.30 (the sweep)

Fixes from the bug hunt over the six mechanics builds (long careers, click sweeps, the layout audit).

- **A crafted T5 part is never loot, so the loot filter leaves it alone.** The filter's tier boxes only go to T4; a T5 part (v0.9.28) failed them and SALVAGE NOW would have scrapped it. T5 parts are kept whatever the filter says, and SCRAP WHAT NO ORDER WANTS keeps them too.
- The debug log's line for a cat sent out names its coat, trait and the Crew Training level (it listed a kit cats no longer wear).
- v0.9.30 has its own save folder. A v0.9.29 save imports slot by slot.

## What's new in v0.9.29 (the cats and the reset)

The mechanics deep dive's F items: cats without kits but with traits, a counter that shows who is coming, and an earlier first New Truck.

- **Cats wear no parts (F1).** A crew cat's strength on its expeditions is three things, none of them a kit: the **Crew Training** building at the cat counter (every cat holds threat 4, +2 a level, to 24 at level 10, about what a full T4 kit held in the lab; the Overseer's cat counter group buys it), its coat's knack, and a **trait** it rolls when hired: Brave (+2 hold), Glutton (+50% meat, −1 hold), Scrounger (+50% salvage crates), Sprinter (short trips get half again the kills), Nightcat (long trips a third more), Plated / Shielded / Wader (+3 hold on the Armor / Shield / Health maps). The hire toast names the trait; the Crew tab's middle column is what makes the cat (knack, trait, training) and its planner uses them. Gone with the kits: the part picker, EQUIP BEST: FREE PARTS, WEAR ITS ORDER, the crew marks and "worn by a cat" scrap blocks, the ON THE CREW filters, and **orders for a cat**: every build order is yours (the Showroom's FOR: button is gone; a cat's list takes materials, reputation and the other trip goals as before). An older save's cats load bare (their parts are in the stash; nothing is lost) with a trait each, and build orders on a cat's list become yours; the welcome-back notes say so.
- **Who is coming (F2).** The cat counter shows the next three coats on their way (COMING: …, rolled ahead), so a Tuxedo or an Eldritch cat coming up is something to wait for (WORTH THE WAIT); switching lures re-rolls them. The High-Five Machine has no off switch any more: the coats it stops at are its one setting (an old save that had it off loads it on).
- **The first New Truck comes early (F3).** Your first new truck is offered from best threat 15 (it was 20) with a smaller purse while you're below 20: 1 Berry per 2 levels past 5 at your best map (5 at 15, 7 at 19) and nothing from the other maps, so the first reset is a decision an hour or two in and the Emporium's first lines get tried. From best threat 20 it pays the full price like any other, and every later truck is offered from 20. Crossing the threshold announces the offer once.
- v0.9.29 has its own save folder. A v0.9.28 save imports slot by slot.
- Tests: `tests/v0929_test.gd` (54 checks); the crew tests of v0.7.0, v0.7.2, v0.8.1, v0.8.2, v0.8.4, v0.9.7, v0.9.11, v0.9.12 and v0.9.17 now check the bare cats.

## What's new in v0.9.28 (the climb)

The mechanics deep dive's E items: a map rule for every theme, rival factions, and a fifth tier.

- **Map rules (E1).** Every theme fights a little differently; the Map tab names a place's rule and the HUD shows it for the run's first 12 seconds, then its name. **Plates** (the Armor maps): armored mutants wear a plate, ×1.5 armor; burning it off stuns them 1.2 s and drops 2 Scrap Metal (× the mutant's loot share), and the word PLATE OFF pops. **Radiation** (the Shield maps): a shield that pops jolts the gun's heat by 8% of its cap (RAD). **Flood** (the Health maps): each wave takes one of three lanes, 14 px either way (50 elsewhere), and a pack runs one mutant bigger. **Two fronts** (the Balanced maps, the Outskirts included): a pack splits between the top and bottom of the field, 30 px in from the edges; a lone mutant takes the edges in turn. The lab (ten Showroom builds, one place a theme, seeds 601-603, from threat 20) has the rules moving a build's hold by under half a level on average (Plates the most, −0.4; Radiation and Flood −0.15; Two fronts ±0), and a single build by up to −0.9 (Slow Cooker under Plates): a map fights differently without re-ranking the builds. Results: `tools/balance/results/themes0928.json`.
- **Rival factions (E2).** Factions pair off within a theme: the Bazaar Hagglers and the Mallrat Gangs; the Rust Barons and the Ironsides; the Tin Monks and the Slag Brothers; the Glow Cult and the Reactor Choir; the Neon Saints and the Storm Callers; the Sewer Kings and the Meat Ranchers; the Spore Mothers and the Gluttons' Court (the Reel Cult stands alone). Reputation earned by fighting on a turf (runs and crew trips, not sales or contracts) costs the rival 34% of it, though a rival never drops below the threshold of the level it holds and its favor is untouched; the result screen's banked run carries the loss. A faction at level 4 sells its rival's exotic blueprints at twice the favor, paid in its own: the Craft tab's blueprint button says who sells and at what price, and a locked exotic says which rival could. The Map tab's place panel names the rival and the rule.
- **A fifth tier (E3).** T5 opens at best threat 24, the same ×1.3 step the tiers take (a T5 line flows 52 to a T4's 40, a T5 shroud holds 240 heat to a T4's 200, a T5 chassis carries ×2.1 tank capacity to a T4's ×1.6, 3 mounts). It is **crafted only**: salvage never rolls past T4; every T5 part is a lane part (named after its T4, "Prime") or a set piece from the Workbench, at three times a T4's Sprinkles and 180 of its slot's material. Its names are gold-red. Keystones and exotics stay T4. The tier table (`content/tiers.tres`) has a fifth column; a table without one derives it.
- v0.9.28 has its own save folder. A v0.9.27 save imports slot by slot.
- Tests: `tests/v0928_test.gd` (83 checks: the rules on sim runs, the rivals, the rival's price, T5's gating and crafting, the Map tab, the guide). Dev: `tools/balance/themes0928.py` (the rules lab).

## What's new in v0.9.27 (the yard)

The mechanics deep dive's D2: eleven buildings where there were nineteen, and a shorter second band.

- **Eleven buildings.** The **Freezer** is the Pantry's first 5 levels (each halves how fast raw meat spoils; the Pantry's panel shows the rate and the raw meat). The **Spice Rack, Sugar Press, Stock Pot and Flavor Overdrive** are the Sauce Kitchen's levels: every 2 kitchen levels let every taste dial reach 1 further (to 3 at level 6), and levels 9 and 10 (its second band) raise the taste ceiling past 5. The **Scrap Sifter, Rendering Vat and Sludge Drip** are one **Salvage Yard** in the yard: +6 of every material an hour a level (+18 past 10), costing all three materials. The Overseer's "kitchen dials" group is gone; its other groups name what they buy.
- **The second band is six levels** (was ten) and asks no Shards (v0.9.26's fold had left a Shards line on every band level, so none could be bought). Smoker, Counter, Catnip and the Yard top at 16; Kitchen, Pantry and Shed at 14; the Bigger Counter at 12.
- **Older saves:** the Salvage Yard takes the highest of your three vats' levels; every Sprinkle you spent on a folded building, and on band levels past the new tops, comes back (the materials don't; the ledger books it as "buildings folded"); the welcome-back notes say what moved.
- A v0.9.24 test still read a temper's cost in Mutagen; it reads Chemicals now.
- v0.9.27 has its own save folder. A v0.9.26 save imports slot by slot.

## What's new in v0.9.26 (the meat)

The mechanics deep dive's third build: a market you can read, meat that banks when it is smoked, and three currencies.

- **A market you can read (D1).** Fit is three bands: a sauce within 1.5 taste points of what a faction wants is **RIGHT** (×1.4), within 3.5 **NEAR** (×1.0), else **WRONG** (×0.7). Fatigue and fads are gone: a faction wants what it wants, and selling it the same thing all day pays the same. The Map's faction panel shows what each wants and which band your sauces land in; the Kitchen says the band as you set the dials. Favourite cuts (×1.25) stay. The chef still brews and parks, but you can beat him by hand.
- **Meat banks when it is smoked (D3).** Smoked meat sells the moment it is smoked, to whoever the truck is parked at: a run's load sells as the truck gets home and the result screen says what it made; the between-runs smoker's loads sell as each finishes. The counter's speed, the drip and the glut are gone (the BALANCE menu's counter-speed knob with them); Serving Counter levels still raise the price.
- **Three currencies (D4): Energy Sprinkles, favor and Harry Berries.** Blueprint Shards fold into favor: a set blueprint costs 100 favor with the set's faction (its home map's), a destination's featured-slot pick 60 with its faction, the third affix re-roll rung favor with the parked faction; breaking a set piece down pays its faction's favor, tuxedo cats pay the parked faction. Mutagen folds into Chemicals, 10 a Mutagen, everywhere it was earned (elites past threat 15, scrapping Mutated and Malevolent parts, radiant cats, crew hauls) or spent (behaviors, tempers). Flux folds into favor, 20 a Flux, from contracts (with the faction) and bosses (with the map's). The top bar shows Sprinkles and the three materials. The Emporium's Shards and Flux lines are **set favor** and **contract favor** (same ids, same levels bought). **An old save's Shards, Mutagen and Flux turn into favor and Chemicals as it loads**, and a Shards goal on its list is dropped.
- **Twelve buildings (D2) was not in this build**; it came in v0.9.27.
- Tests: `tests/v0926_test.gd`.

## What's new in v0.9.25 (the fight)

The mechanics deep dive's second build: the run gets decisions where it had timers.

- **Heat is a choice.** At 100% the gun no longer locks out on its own. Hold the trigger and it **redlines**: it keeps firing at half flow while the heat burns the pig, 1 armor a second, then HP (Afterburner twice as fast, Fever Grip straight to HP; a Pressure Cooker window is its own thing). Let go above 100% and the lockout comes as before (2 s, 4 s with Afterburner or Fever Grip). The heat bar says REDLINE! LET GO TO VENT. The lab's robot rides the redline in a panic while it has armor to burn.
- **Waves are announced, and the swap is the read.** Every wave is planned when its timer is set, and 3 s before it comes the right edge of the screen says what's in it (shielded in blue, armored in orange, flesh in pink) and, when another tank you carry does more to it, which to swap to. A fuel on the wrong pool is now **×0.25** (Lard, Napalm and Fryer Oil on shields or armor, Thermite on shields, Ion Gel on armor; they were ×0.4 to ×0.6), and Lard is **×1.2 against flesh** (it was ×1: with the wrong-pool cut, the starter fuel is the flesh fuel, and a flesh map's boss falls to it before thermite); Rocket Hooch and Rad Syrup stay the generalists.
- **The start gap is 3, and a dial start opens with a warm-up wave.** START THREAT reaches your best at the place minus 3 (was 7), and the first 30 s of a dial start pay **double meat**, so a push run opens with a payoff instead of a slog. The Map says so; the BALANCE menu's default follows.
- **The horn.** 10 s before the truck comes it sounds: a dense wave (three waves' worth) is called and every kill until the truck arrives pays **triple meat**. Press **E a second time** before the horn for a **quiet exit**: no horn, no wave, plain meat. The Shoggoth's runs are loud, except a truck it calls for a hurt pig, which goes quietly. The result carries the shape of the run (loud or quiet, the mutator).
- **A mutator a run, your pick.** From best threat 10 at a place the Map offers one optional mutator for the run (Armored Season, Elite Pack, Heat Wave, Static Front or Swarm) for **+25% drops and meat**; it stays picked until you change it, and the Infested rule past 21 still adds its own on top.
- **Death stays as it is** (B5), as decided. Ideas for when you want to change its nature, none built: (a) a death keeps the extraction rule but costs the *next* run its warm-up wave; (b) a streak counter on the result screen (extractions in a row) that pays nothing but is lost; (c) the truck itself takes damage over a run and a death costs a real-time repair the hands can't skip; (d) a death at the horn (all in, truck already called) keeps the meat earned before the horn: the gamble is only the last 10 s.
- **The forty ads re-picked under the fight.** The lab ran its rounds again on the new rules (affixes, keystone, lanes, exotics, 3,500 runs): 31 ads changed affixes (Sticky and Catalytic earn their place now that the wrong fuel is ×0.25 and reactions matter; Cooled appears), 4 their keystone, 4 a lane. The lab's forty: mean 25.3 threat (25.5 before the fight), 23.1 to 29.0, a tighter spread (sd 1.26, was 1.54); a set is worth 1.0 levels, a keystone 1.7, the affixes 3.0, the exotic 0.5, the behavior 0.4. Keystones in use: Flashpoint 20, Gatling Drum 11 (worth 2.6 now that every tank fires the right fuel), Double Distill 7, Blood Line 2.
- Tests: `tests/v0925_test.gd` (42 checks: the redline on a bare gun, two sim runs from the dial, loud and quiet, the Map's row); `tests/v099_test.gd`'s hold test follows the redline.

## What's new in v0.9.24 (the parts)

The mechanics deep dive's first build: one ladder for power, one for affixes, and fewer layers, each worth more; then the lab's retune of what each layer is worth (the balance report is in the project).

- **One ladder for power: the tier, with a half-step.** Rarity no longer multiplies the main stat (Junk ×0.85 to Malevolent ×1.5 are gone), so a plain T4 always beats a Malevolent T3. Each tier has two rungs: **T3** and **T3+**, the "+" worth half the step to the next tier on the main stat and the lane's benefit lines (×1.25 on a fuel line, less where a tier's step is smaller), shown as a "+" after the pips and in the name. Salvage rolls it from 3 levels past the tier's unlock (certain 6 past), the Workbench by its level (25% at 0, 85% at 8), and Refine's **FORGE TO T+** adds it for a craft and a half. An old save's Mutated and Malevolent parts load with the "+" so the kit you wore doesn't drop.
- **One ladder for affixes: rarity is the affix count.** Scavenged 0, Tuned 1, Mutated 2, Malevolent 3 (a rarer part's roll stronger, as before); Junk is retired and loads as Scavenged. Refine's UPGRADE adds an affix.
- **Eight affixes**, each ×1.5: Potent, Pressurized, Sticky, Recycling, Cooled, Bulging, Catalytic and Searing. The six that aimed at one pool or one condition (Greasy, Molten, Ionized, Point-Blank, Far-Reaching, Headhunting) fold into Potent and Searing on old parts, each value keeping its place in its range; the ads' affix triples follow. The armor maps' Molten lean goes with Molten (the lean stays a lab knob).
- **One behavior layer.** Every part has one behavior slot: Mutated and Malevolent parts roll one 30% of the time, and Refine's **BEHAVIOR** (was MUTATE) rolls or changes one on any part for Mutagen. The word "mutation" is gone from the game; orders seek behaviors.
- **Set pieces have fixed lanes.** A piece's lane is in its definition (the Bandolier harness is a Carousel, the Grease rack too), so a build's set and its lanes agree; dropped and crafted pieces don't roll a lane, set pieces can't be re-forged, and every ad's set pieces fit its lanes in four slots or more (14 ad lanes moved to make that true). The 8-Ball's crafting plans the pieces whose lane is the build's first.
- **Ten sets.** Pit Boss, Steeple Works, Foundry Rig, Thrift Shop and Cocktail Hour are retired, each into the other set of its style, which took its best line (Meltdown: +20% beyond 300 px on the 2-piece; Moonshine Run: swap time −25%; Slow Cooker: idle tank regen). Their pieces, blueprints, reputation rewards and ads (20 of 60) become the survivors' in an old save, and their homes are the survivors' second homes, so every map still has a set to farm. The Showroom stocks 10 of 40.
- **Exotics cost no Blueprint Shards** and half the material (12). **Tempering takes no Flux and no Shards**: Sprinkles and Mutagen climb ×1.5 a level instead (the chef's Flux rule retires with it; Flux stays for the Gauntlet's board).
- **A part score.** Every part row shows what wearing it instead of the worn one does to the kit's power, as one signed number (+12% / −5%), the number the hands and EQUIP BEST use.
- **The hands:** with two or more goals the 8-Ball's list goes round, a goal a run, and an order farming parts never pauses on luck; **CRAFT FOR THE ORDERS** and **SCRAP WHAT NO ORDER WANTS** are on from the hire; **THE HANDS KEEP** is an amount (◆0 to ◆500,000, ◆5,000 by default; it was a share of your cash) and a saving step saves the cost plus it; **ADD A GOAL** offers six kinds (a build, a reputation level, a map, a best threat, one of every exotic, Sprinkles), the rest being steps the planner takes.
- **The retune** (the balance report's decisions). The lab ran the forty ads under the new parts and found the +200% stack-damage cap binding on nearly every build, a set worth 0.6 threat levels, a keystone tier two deep (Flashpoint on 27 of 40, the other five worth nothing against a plain lane part) and exotic picks from v0.9.9 that lost ground. So: the **stack-damage cap is +350%**; **Flashpoint lands ×1.6** (was 1.8); **thermite** is ×0.85 against flesh (was 0.7); and four keystones were redesigned rather than renumbered: **Double Distill** is a ×2 multiplier on every stack, over every stat and cap, for 1.25 fuel a unit; **Afterburner** runs hot (firing never leaves the gun under 50% heat, flow climbs from there to ×1.8 at 100%, hot units make half the heat, no slowdown); **Blood Line**'s blood hits ×2 at a point per 90 units, with +40% flow; **Fever Grip** gives +7% a 5% of heat. Backdraft Ring stays as it is, the keystone for playing by thumb. The **4-piece set mechanics were raised** (the stat lines were no lever: doubling them moved a build 0.1): Grease Fire's kills explode for 6 stacks in a 120 px blast, Battered +8% a stack to +300% (and +150% close), Arc chains to 6 at double, Critical Mass at 30 stacks, Cold Start +60% a second to +200% and a 30% chill, Still Hot every other unit, a Bandolier swap +50%.
- **The Showroom's forty ads re-picked and re-measured** under all of it: 33 changed affixes, 23 their keystone (Flashpoint on 18, Gatling Drum 10, Double Distill 6, Blood Line 3, Fever Grip 2, Afterburner 1), 12 a lane, and every ad's exotic upgrade was chosen again from the one exotic of each of its fuels in every slot (all forty keep one, +0.9 levels on average). The lab's forty: mean 25.5 threat (was 23.1), 22.4 to 28.3; a set is worth 1.1 levels (was 0.5), a keystone 1.3 (0.7), the affixes 3.0 (1.4), the exotic 0.9 (−0.1), the behavior 0.4. Ads whose set counts the stacks on a mutant say so when they wear Flashpoint, which lands them all at once. The lab's robot fires in short bursts, never runs hot and never bleeds, so its numbers undersell Afterburner, Blood Line and Backdraft Ring; the guide says so.
- Tests: `tests/v0924_test.gd` (140 checks); older tests brought up to the new rules.

## What's new in v0.9.23 (the bug hunt)

A bug check of the whole game: two new dev probes, 1,100 automated runs, a click on every button, the test suite, and the fixes for what they found. No script errors anywhere; the real finds were in the 8-Ball's planning.

- **An order works its still or exotic as a goal of its own.** A build's still blueprint is fetched by a run **pushed to the blueprint's threat** (it was a plain farm run that rarely got there); the exotic's reputation, favor and material count as the order's progress, so the order no longer **pauses after two runs** that brought no part while that was being earned (a 300-run career saw one order paused for 16 minutes at a time, forty times over); and the hands **build the still** and **buy and craft the exotic** for it. When the kit is too weak for the blueprint's threat the order farms parts as before.
- **Saving up holds still, and the hands respect it.** A step that needs Energy Sprinkles (a still plot, a still, a bigger Shed, an exotic's craft) used to set its target at the cost plus *today's* reserve, which rose with every Sprinkle earned (28,000 became 57,000 over a career) while the Overseer and the chef spent everything above the reserve, so the step never completed. The target is now the cost plus THE HANDS KEEP's share of it, fixed, and while it's the 8-Ball's step the Overseer, the chef and the 8-Ball's own crafting spend nothing below it. The step says so.
- **An exotic short of Blueprint Shards farms them** (spare set pieces broken down first, then elites) instead of stopping dead with "takes 40 Blueprint Shards".
- **CRAFT off, nothing left to farm:** the order says how many parts the 8-Ball could craft or re-forge for it. (Set pieces roll a random lane, so a build that wants four set pieces and seven lanes usually needs a re-forge or two; with CRAFT on the 8-Ball does them.)
- Dev: `dev/auto_career.gd` plays a fuller fake career (blueprints at their threat, hauls that grow with the threat, bosses and Flux, scrapping, CRAFT on, a New Truck halfway, a save round trip, the cash ledger) and prints the goal that pauses with what the kit still lacks; `dev/ui_sweep.gd` presses every visible button on every tab, the menu and every panel (the ones that leave the Smokehouse skipped) and reports script errors and slow presses.
- Tests: `tests/v0923_test.gd` (22 checks).

## What's new in v0.9.22 (the small hud)

- **The run's stat window has two sizes.** The panel as it was is the big one. **[H]** folds it to the small one: the hearts, the shields, each tank's fuel icon and bar (the active tank's icon bright, the others dimmed) and the heat bar, with every number and word gone; [H] again brings the full panel back, and the choice is remembered in Settings. The big panel's info line names the key.
- **Wide cones burn as one fan.** A cone of 30 degrees or more used to fire 2 to 5 tongues on fixed lanes, which read as prongs with a gap between the nozzle and the body. Now the whole sector is fed at once, blown straight out from the muzzle, with the fuel rolling across the arc as drifting sheets (never a fixed lane) and thinning toward the edges; past the feed the air is steered out radially and let go, so the simulation's billow takes it as one flame. The drawn flame core opens to the cone (up to 60 degrees of half angle). The soot pass is a little lighter so the wider body keeps its yellows. The fire demo's `fan=0` brings the old tongues back for comparison.
- Tests: `tests/v0922_test.gd`.

## What's new in v0.9.21 (a new truck)

The prestige, as the survey settled it, plus the hard caps that keep it honest.

- **NEW TRUCK** (Esc menu), offered from best threat 20. The sheet lists exactly what goes and what stays, with counts, and the **Harry Berries** it pays; type SELL to confirm. It pays 1 Berry a threat level past 10 at your best map, 1 per 2 levels past 10 at every other map, and this week's Gauntlet score's levels past 20 (a 26 / 18 / 14 career pays 22; the same career pays the same every time). Each New Truck is a **Spicy Level** (the slot card shows it).
  - **Stays:** recipes, the lane blueprints you've learned, still blueprints (the stills are rebuilt), the first 5 saved loadouts **as custom orders** (no parts cross: a new truck starts from an empty stash), your custom orders, the cats **bare**, every setting (the loot filter, THE HANDS KEEP, the idle modes, the Shoggoth's truck setting, the every-run feast, the High-Five Machine's coats; the 8-Ball's settings come back when it's hired again), the journal, the milestones, the Gauntlet board, and every tab open.
  - **Goes:** every part, Sprinkles, Shards, Mutagen, Flux, favor, reputation, best threat and map unlocks, set and exotic blueprints, buildings, plots and stills, the meat, the goal lists; the 8-Ball, the chef and the Overseer are hired again (free).
- **The NEEDLESS COMPLEXITY EMPORIUM** (Esc menu; on the top bar once you've sold a truck). Two trees of ten-level lines, a cost that climbs x1.5 a level (most lines start at 1 Berry; the whole shop is about 820), every line a multiplier on top of parts, sets, keystones and feasts, inside the hard caps. The flamethrower: flow +1.5%/level, stack damage +1.5%, burn +2%, heat -1.5%, cooling +2%, heat cap +2%, tank capacity +3%, fuel regen +2%, range +1.5%, swap time -2%, +1 HP. The economy: meat value +2%, counter price +1%, reputation and favor +3%, drops +2%, Shards +4%, pot speed +2%, the chef's cut -0.5 point, crew hauls +3%, Flux +1 every 2 levels, a fuller wallet (◆1,000 a level on a new truck). One-offs for a new truck: the farm (20), the 8-Ball hired and on (10), the chef (15), the Rust Flats open (10), the Shed and Pantry at 2 (15), one more loadout kept (20, three times). **RESPEC** is free once a Spicy Level. The flamethrower sheet shows the lines you own as a HARRY BERRIES line.
- **Hard caps** on the total from every source: flow +150%, stack damage +350% (v0.9.24; was +200%), each conditional stack line +100%, burn +200%, tank capacity +300%, fuel regen +300%, cooling +150%, heat cap +100%, range 2x the nozzle's own, a cone 150 degrees, swap time never under 0.25 s, economy multipliers x3, Flux 10 a contract or boss (the 70% heat floor already existed; the Emporium's heat line counts inside it). The flamethrower sheet and the Loadout tab say **CAPPED** where a stat sits on one.
- **The Eldritch cat** brings keystones you don't own yet; with every keystone in the stash it brings a double haul of exotic material instead.
- Lab: `dev/progression_lab.gd` takes `legacy=none|first|full`; the careers' numbers are in the project (the balance check for this build).
- Tests: `tests/v0921_test.gd` (68 checks).

## What's new in v0.9.20 (the first hour)

The gameplay audit's last build (B15).

- **The tabs open in order with what you've done.** A new game shows LOADOUT and MAP. **CRAFT** opens at your first salvage (a part brought home), **PRODUCTION** at your first raw meat, **REFINE** at your first Mutated (purple) part, **CREW** at your first hire, the **SHOWROOM** at threat 6, and **AUTOMATION** when you hire the Magic 8-Ball. A tab once open stays open (it's in the save), a link into a tab (a Showroom ad's CRAFT link, the Map's AUTOMATION button) opens it for good, and a game with 12 runs or best threat 8 has them all, so an older save loses nothing.
- **The first-hour notes on the hub.** A line beside the tabs says what opens the next tab and what to do ("NEXT: CRAFT, AT YOUR FIRST SALVAGE. FIGHT, GET OUT, BRING IT HOME."), with the guide's first-hour note for that step in its tooltip; it goes once every tab is open. The welcome toast says the same instead of pointing at a tab that isn't there yet.
- **The Map hires the 8-Ball.** With no 8-Ball the Map's automation line reads HIRE THE MAGIC 8-BALL (free) and opens AUTOMATION with it; hired, it's the AUTOMATION button as before.
- Tests: `tests/v0920_test.gd`.

## What's new in v0.9.19 (the flame)

The fire's own build (the audit's Part E), all on LIVE ULTRA; damage, burn stacks and pools are untouched.

- **A drawn flame core (E1).** The jet leaves the gun as one flame: a tapered torch along the aim for the first third of the range (shorter on wide cones), hottest down its spine, cooler to the edges, the edges licking outward with the flow, fading into the simulation's own heat so the hand-off is seamless. The simulation used to feed each tongue a thin line for the first ~80 px and the billow took over past it. The v0.9.15 white root is now a thin spine.
- **Impact (E5).** Where the cone first touches a mutant: a flash on the body and a spray of sparks off the point of impact, back toward the gun and sideways, in the fuel's colours. A mutant carrying 20 or more stacks glows brighter, pulsing.
- **Smoke puffs (E3).** Smoke drawn as pixel-art puffs with edges (chunky discs on a 2 px grid, a lit rim underneath while they're young), rising off burning mutants' shoulders, burning pools, blasts, dying mutants and the end of the jet where the flame burns out, over a thinner simulation wash.
- **Soot (E2).** Heat with no fuel vapour left in it is burnt-out and reads a darker orange, in a band, so the body of the flame has structure that moves with the flow instead of one tone.
- **Rim light (E4).** Mutants within 150 px of the jet, a burning pool or a burning mutant take a thin rim of fire light on the side facing it (a shader on the sprite's silhouette; a mutant's own fire is still its glow).
- The fire demo (`tests/fire_demo.tscn`) has `core=`, `core_len=`, `puffs=`, `soot=` and `rim=` to switch each one, and `look=old` turns them all off with the v0.9.15 look.
- Tests: `tests/v0919_test.gd`.

## What's new in v0.9.18 (the hands, tidied)

The gameplay audit's automation build, plus four things asked for on the way.

- **One sell-to.** The faction the truck is parked with is the one the counter sells to, the smoker loads for and the chef brews for. The smoker's own target picker is gone; the Kitchen's MEAT panel has **SELL TO** buttons that park the truck on a faction's turf, and a contract goal that needs a cut parks the truck with that faction instead of setting a target. Older saves' smoker target is ignored.
- **The chef's one mode switch.** **CHEF MODE: MARKET** (brew what the turf pays most for; the contracts are yours) or **CONTRACTS FIRST** (every open contract first, then the market: what COOK AND DELIVER CONTRACTS did). Ingredient care and the surplus to the Shoggoth are always on; PARKS THE TRUCK keeps its switch. The CHEF panel is three notes instead of five.
- **One idle.** When a list is empty the 8-Ball and the cats have the same two choices: **HELP** (the 8-Ball farms the crew's unmet orders, a cat works the 8-Ball's goal; with nothing to help, the lowest reputation) or **STOP** / STAY HOME. Reputation and blueprints are goals you add. Older saves: REPUTATION, HELP THE CREW and HELP THE 8-BALL become HELP; an EXOTIC BLUEPRINTS idle becomes the new goal below.
- **One of every exotic**, a goal. It works through every exotic part you don't own one of, start to finish: the nearest to crafted first (fewest stages left: reputation, favor, blueprint, exotic material, other materials, Sprinkles), with exotics for the fuels you and the crew have loaded before the rest. Each is run as an exotic goal (farm the reputation and favor, buy the blueprint, farm the material, craft it), then the next; it ends when one of each is in the stash, on you or on a cat.
- **THE HANDS row** at the top of AUTOMATION: every hand's hire and switch in one place: the 8-Ball (hire, on / off), the chef (hire), the Overseer (hire, on / off), the High-Five Machine (on / off once built) and HIRE A CAT. The Map line, the Kitchen's CHEF panel, the eye and the counter still work as shortcuts.
- **Bosses on a beat.** A map boss comes at every threat level a run reaches that is a multiple of 5 (from threat 5 up), with a warning line 10 s before, one at a time; the BALANCE menu's bosses knob scales the beat (x2 = every 2 or 3 levels; 0 = none). They used to come at random.
- **Bosses drop Flux**, 1 + threat / 10 like a contract, so a fighter who never deals can still temper past +5. The result screen shows it; a death loses part of it like the materials.
- **The farm follows the pots.** A harvest is never more than the pots can sauce in a farm interval (the knob is the ceiling), so raw meat no longer piles up for the Shoggoth before kitchen 2.
- **A best-threat goal's target on the Map:** ▲ GOAL n on the START THREAT dial while a goal is pushing there, and the destination panel says where the 8-Ball's next run and each cat's next trip go.
- **Orders from a loadout.** A saved loadout's box has **ORDER THIS BUILD**: a custom order from its parts and fuels, opened in the Showroom to change and ORDER IT.
- **Up to 7 mutations in an order** (one a slot; it was 2).
- **The truck's chef cat moves.** The cat in the serving window is cut out of the truck's art at load and bobs on its feet, looks the other way now and then, and pads a few steps back and forth behind the counter. (The counter cat on the CAT COUNTER panel got the same small life.)
- **An engine start** when you call the truck: the key, the starter labouring and sagging, two coughs, the catch, a rev and the idle. THE ENGINE CATCHES still has its own cue.
- **An ambient score**, two long loops in the spirit of a post-apocalyptic wasteland: slow detuned drones, dissonant swells, sparse struck tones with a long tail, wind and distant thuds ("the wastes" in the Smokehouse and the menu) and the same with a muffled pulse under it ("the burn" in a run), cross-fading between them. Settings has a **MUSIC** slider (0 turns it off). Both are synthesized by `tools/audio/make_audio.py`, like the engine start, so they can be regenerated or replaced.
- Tests: `tests/v0918_test.gd` (64 checks); older tests follow the one idle, the boss beat and the chef's switches.

## What's new in v0.9.17 (one button a job)

The second of the gameplay audit's builds: the same job done from several places becomes one function with several doors. No rule changes.

- **One EQUIP BEST.** `equip_best(who, build)` dresses you or a cat, for a build or for power. The Loadout tab's EQUIP BEST, a Showroom ad's **EQUIP BEST: THIS BUILD** (was PUT IT ON) and the Crew tab's **EQUIP BEST: ITS ORDER** (was WEAR ITS ORDER) and **EQUIP BEST: FREE PARTS** (was BEST FREE PARTS) are all it. A cat with an order dresses for the order either way.
- **One bulk scrap: SCRAP SHOWN.** SCRAP JUNK, the loot filter's SALVAGE NOW and the AUTOMATION tab's SCRAP n NOW are gone. The stash filter gained **NO ORDER WANTS** beside FAILS LOOT FILTER; the loot filter panel's button and the AUTOMATION tab's now **show** those parts in the stash, where SCRAP SHOWN takes them (two presses, as always).
- **Feasts live in the Kitchen.** EVERY RUN is picked on each feast in Kitchen > FEASTS, beside COOK IT; the AUTOMATION tab's KITCHEN shows the pick and points there.
- **One move for whose build it is.** An order's FOR: on the AUTOMATION list is a label; **<>** moves a build to the next list and with it to that list's cat (or to you on the 8-Ball's list), dropping its order loadout as a cat's order keeps none. The Showroom's FOR: before you order stays.

## What's new in v0.9.16 (housekeeping)

The first of the gameplay audit's five builds (the audit is `claude/gameplay-audit-v0915.md` in the project; every recommendation was approved).

- **One reserve.** The chef's contracts respect **THE HANDS KEEP** (AUTOMATION), like the 8-Ball and the Overseer; their own 20% is gone.
- **A material goal buys its Shed.** A Scrap, Bits or Chemicals goal past what the Shed holds farms the Sprinkles for the next Shed level and buys it (within the reserve), instead of waiting on "the Shed is full" for ever.
- **The Serving Counter's levels raise the price.** Each level adds +5% to every cut sold; the counter's speed is fixed (a cut every 0.4 s). Its levels used to sell faster, which bought nothing once the pots, not the counter, set the pace, and the Overseer kept buying them.
- **The loot filter is on from the first run.** A new game keeps upgrades over what you wear, set pieces, Malevolent parts, keystones and exotics, and salvages the rest. Saved filters load as they were; the old keep-everything filter is the blank one (and a **DEFAULT** preset puts the new one back).
- **Guide:** the heat line says what happens at 100% (a 2 s lockout, not damage); THE HANDS KEEP prints its percentages; the counter's levels say what they do.

## What's new in v0.9.15 (the bug sweep)

- **Tooltips stay put.** A panel's rebuild (the High-Five Machine's tick, the kitchen's numbers, the hands' work) used to free the control under the pointer and take its tooltip with it. A rebuild now waits while a tooltip shows, the way it already waits for an open dropdown; the tooltip closes as soon as the pointer moves, so the hold is brief. One fix in PanelKit covers every tab.
- **The chef and Flux.** The chef leaves a faction at the top reputation level alone (v0.9.14) unless the kit you wear needs more Flux for its next temper than you have; then it works that faction's contract too, since contracts are where Flux comes from (the v0.9.14 careers' Flux dried up at 4 to 18).
- **Custom orders have no HOME MAP pick.** A custom build's home is its set's map, or where you fight when it has no set (kept from the save, so a plan doesn't jump maps when you change destination).
- **LIVE ULTRA fire, a look pass:** a white-hot torch root at the nozzle (a cone 18% of the range long, fading out, with a flicker), the hottest band climbing toward white and the coolest edge dropping toward ember-red, the fire's light on the ground stronger (1.1, gain 7.5) with a touch more dim, and darker smoke that brightens where the fire lights it. Every knob is a static on FireSim and a fire_demo argument (`look=old` is the v0.7.5 look).
- **Fixes:** two stray `%` signs in format strings (the chef's PARKS THE TRUCK note and a v0.7.12 test line) that printed engine errors; a crew trip resolved without a cat id (the lab) no longer errors.

## What's new in v0.9.14 (favor re-rolls)

The v0.9.13 confirmation (the report's last section) found the holds back at the target but the income four times the estimate, the chef's contracts taking a third to two thirds of it, and favor piling with nothing to buy. These are the approved changes:

- **Meat is worth 0.3 of its base** (v0.9.13's 1.0 with the ×25 counter earned ◆300K to ◆400K an hour late; this lands near ◆100K, v0.7.12's pace). Meat in any older save is rescaled from the price it was saved at (1.0 before v0.9.10, 0.1 to v0.9.12, 1.0 in v0.9.13).
- **The chef leaves a faction at the top reputation level to you.** Its contract still appears under DEALS; the chef just doesn't brew for it or pay its fee, since the reputation it pays buys nothing more there. (The chef delivered 74 to 122 contracts a career in the lab and spent up to two thirds of all income on them.)
- **Favor re-rolls** (Refine tab): beside REROLL and MUTATE, **REROLL FOR <FACTION> FAVOR** and **MUTATE FOR <FACTION> FAVOR** make the same roll for the favor of the faction whose turf the truck is parked on: 100 × (1 + tier) favor for an affix (a T4 affix: 500), twice that for the behavior (a T4 mutation: 1,000). Flat: no escalation, and they don't make the Sprinkles rerolls any dearer. With the truck parked nowhere there's nobody to pay.

## What's new in v0.9.13 (the balance check)

The check that was pushed to after the v0.9.9 cycle: the Showroom hold lab, an enemy grid and four full-spend careers on v0.9.12 (the report is `BALANCE_REPORT_v0912.md` in the lab branch, and in the project as `claude/balance-report-v0912.md`). The v0.9.10 enemy numbers had cut kills a run to a ninth, every build's hold by 2.4 levels, the spread between builds to a third, and run income to a tenth. These are the approved changes:

- **The enemy numbers.** The waves go back to v0.9.9's (80% of a crowd at threat 0, 60% from threat 12, the missing mutants' pools carried at 0.30; the BALANCE menu's 1.0 is those again) and mutants are as tough as v0.9.9's. Half the crowd stays (density 0.5): in the lab that is the one setting at the survey's hold target (25.2) that keeps half the mutants off the screen.
- **Half the crowd drops the same loot.** Each ordinary mutant's drops and reputation count 1 / (wave share × density), as the waves already did; elites keep their count too. Before, half the mutants dropped half the loot an hour. The crew's trip model agrees (half the kills, twice the loot each), and the crew's hold estimate no longer counts the density (the lab measured it at +0.2 levels).
- **Meat is worth its base again** (×1.0; v0.9.10's ×0.1 was meant to pair with the ×25 counter, but the counter was never the limit: the kitchen's pots are). Meat in a v0.9.10 to v0.9.12 save is rescaled back on load. The counter keeps its ×25. (v0.9.14 settled on ×0.3: see above.)
- **The chef** keeps one hour of saucing in raw meat (the rest feeds the Shoggoth as it comes; before, about eight hours' worth sat rotting at 10% an hour), and pays a contract's fee only when it leaves 20% of your Sprinkles.
- Crafting materials stay at ×5 and favor at ×3.

## What's new in v0.9.12 (contracts every five minutes)

- **Faction contracts come back fast.** A faction's next contract comes **5 minutes** after you deliver the last (it was 4 hours). The BALANCE menu's MARKET group has the number (1 to 240 minutes), and a change applies at once, even to a wait already running. An older save's 4-hour waits convert: a delivery more than 5 minutes ago has its next offer ready.
- **SCRAP SHOWN takes keystones.** The Loadout tab's SCRAP SHOWN now scraps the keystones the list shows (show KEYSTONES to clear them out). Lock one to keep it. Worn, locked and saved-loadout parts and exotics are still never taken. The loot filter, SCRAP JUNK and the 8-Ball still never scrap a keystone.
- **Orders for a cat keep no loadout.** Only your own orders keep an **ORDER: <NAME>** loadout, so a cat's build no longer holds parts back from scrapping. An older save's loadouts for the crew's orders go: those still kept by their order and those a matched order left behind. One you renamed stays, as an ordinary loadout.

## What's new in v0.9.11 (a list for every cat)

- **The heat dial is gone.** It made a farming run's mutants tougher and its loot better in a way the automation fought against. Mutants, loot and growth are now what the threat level says; an older save's dials are ignored.
- **The 8-Ball always starts its runs as high as it can.** Every run it picks starts at the top of the map's START THREAT dial for that destination (your best there minus 7), less a level for each death in a row. The AUTOMATION tab's start choice is gone.
- **Every cat has its own goal list.** The AUTOMATION tab has a list tab for the 8-Ball and one for each cat, named for it. A cat's order goes on its list, each cat works its own list, and **<>** hands a goal to the next list. Letting a cat go takes its list. With no cats hired, the crew's goals wait on one list, and the first cat hired takes them.
  - **Old saves:** the one crew list splits. A cat's order goes to that cat; every other goal goes to every cat.
- **A more careful chef** (Kitchen > CHEF, each switch on at first):
  - **PARKS THE TRUCK.** Once a minute it parks where sales help most: a reputation or favor goal's faction first (sales earn reputation), then wherever the cooked, smoking and sauced meat pays most. It moves for 10% more, and brews for whoever the truck sells to there.
  - **FEEDS THE SURPLUS TO THE SHOGGOTH.** Raw meat past what the pots can sauce before it spoils goes to the Shoggoth Hatch, the least valuable first, instead of rotting.
  - **Ingredient care.** It never brews with a rare ingredient, an open contract's ingredient or what the every-run feast needs. A taste the faction is tired of counts against a brew, so it rotates. When it runs out of ingredients it may use, it says so once.

## What's new in v0.9.10 (the economy defaults)

- **The BALANCE menu's 1.0 moved.** No balance pass came with it; every number below is the new default, and each knob still scales on top of it. (v0.9.13 took the waves, the toughness and the meat price back after the balance check: see above.)
  - **Counter speed:** the truck's counter sells 25 times as fast (a cut every 0.4 s at level 0).
  - **Meat price:** every cut is worth a tenth of what it was. Meat already in an older save's stock is rescaled to match. A sale under a Sprinkle a cut is no longer rounded away: the fractions add up.
  - **Crafting costs:** Scrap Metal, Mutant Bits and Chemicals cost 5 times as much. Energy Sprinkles, Blueprint Shards and Mutagen are unchanged.
  - **Favor price:** an exotic blueprint costs 360 favor (3 times 120).
  - **Enemy density:** half as many mutants. **Enemy toughness:** each twice as tough. The crew's and the Shoggoth's estimate of what a kit holds counts both.
  - **Waves:** a full crowd at threat 0 (was 80%), 35% of one from threat 12 (was 60%), and fewer mutants come tougher at 0.85 (was 0.30).
- **The Mystery Meat Farm,** in the yard's eighth plot. Buy it any time (◆500): it grows **100 raw cuts every 5 minutes**, a random mix of every cut worth what a threat-0 drop is, while you fight and while the game is closed. The BALANCE menu has a **MEAT FARM** group for both numbers.
  - The yard keeps seven still plots, one for each fuel; the third expansion opens the seventh.
  - **Old saves:** a still on the eighth plot moves to an empty plot, levels and all, and a save that had opened the eighth plot gets the farm built there.
- **HELP THE CREW** (AUTOMATION, the 8-Ball's "when its list is empty"): its runs farm the crew's first unmet order. The crew's **HELP THE 8-BALL** already works the 8-Ball's goal or order. Either can be on, or both.
- **The chef cooks and delivers contracts** (Kitchen > CHEF: **COOK AND DELIVER CONTRACTS**, off at first). For every faction's open contract it brews a sauce that meets the taste, sauces that faction's cut with it, keeps those cuts out of the smoker and the contract's ingredient out of its other brews, and delivers the contract (paying its fee) once everything is there.

## What's new in v0.9.9 (itemization)

Two surveys decided this build, part by part. Then the lab measured it and tuned it toward the targets the second survey set: about the same strength overall, the five styles close together, no build far above or below the rest.

- **Nobody holds the trigger forever.**
  - Firing heats the gun at least 1/15 of its heat cap a second, so a hold from cold reaches 100% within 15 s whatever the build.
  - At 100% the gun **locks out**: no firing for 2 s while it vents to 0. Overheating no longer hurts the pig.
  - Heat cuts stack to at most 70% less heat (affixes, sets, exotics, a cold fuel).
  - Pressure Cooker (Boiler Room) still gives its 3 s at 100%, then locks out.
  - Afterburner and Fever Grip pay for their bonus with a lockout twice as long.
  - The Loadout and the flamethrower sheet show how long your gun holds fire.
- **Five new behaviors** (Mutated parts and up, like the others; Mutagen can put them on, orders can seek them):
  - **Fixated:** +8% stack damage for each second you fire one fuel, up to +160%. A swap to another fuel starts it again, and it drains 2% a second while you aren't firing. The HUD shows it.
  - **Pent-Up:** each second you aren't firing with mutants about charges +20%, up to +100%, spent over your next 30 units.
  - **Backfire:** a lockout blasts 3 stacks onto every mutant in the flame.
  - **Marked:** hitting an elite marks it for 5 s; every stack on it deals +25%.
  - **Overkill:** damage past a kill carries to the nearest burning mutant.
  - **Volatile** now blasts 10% of the mutant's max health (a blast's own kills don't explode). **Spreading** carries a fifth of the stacks.
- **Affixes:**
  - Boggy and Recycling are one regen affix (**Recycling**, +10% to +25% fuel regen). Cooled and Smooth are one heat affix (**Cooled**, less heat and more cooling).
  - Four new affixes: **Searing** (stack damage above 50% heat), **Far-Reaching** (beyond 300 px), **Headhunting** (vs elites and bosses), **Point-Blank** (within 220 px). They add to the same stack damage as Potent, so a set's big bonus dilutes them too.
  - **Catalytic** rolls +5% to +12% reaction power (was +15% to +35%). Seven Catalytic parts ran reactions away, up to +10 threat.
- **One exotic per fuel and slot** (49, from 147).
  - Each slot kept one rank's effect, and each fuel kept its signatures. SLAG CUTTER and OVERLOAD moved onto the filter.
  - The shroud is new: 25% cooler, a 15% slow, and +25% on slowed mutants.
  - Frost Napalm runs 50% cooler (not cold). The Hooch shroud's Pressure Cooker and the gun-flow extras are gone.
  - **You choose the lane an exotic is built on when you craft it.**
  - Every blueprint costs what rank III did (reputation level 4, 120 favor).
- **Every set reviewed.** The decisions and every number are in the project's itemization decisions and the balance report. In short:
  - Foundry Rig is the one-fuel set (Fixated without the behavior, then ANVIL).
  - Glacier Works is the pause set (Pent-Up without the behavior).
  - Boiler Room turns heat into damage.
  - Thrift Shop and Slow Cooker lost their free fuel.
  - Pit Boss no longer cools the gun.
  - The filler 2-pieces are gone.
- **Keystones:**
  - Flashpoint lands a stack's whole burn at 1.8 times its total.
  - Fever Grip gives +4% per 5% heat and +40% heat cap.
  - Blood Line costs a point every 60 units and adds +15% flow.
- **The lab's tuning:**
  - Fuel reactions at 60% of their strength.
  - A third tank costs 30% flow.
  - The Carousel's swap bonus is +20%.
  - Rad Syrup deals +6%.
  - The Juggler sets were trimmed and the Furnace sets lifted.
  - The pilot (and the Shoggoth) stays on one fuel for Fixated, and rides the heat into the lockout with Backfire. In the lab, it fires each build with the fuel habit that build plays best.
- **The Showroom's ads** were measured again on this build. 12 builds took new affixes where the lab's re-pick measured better (the other 48 keep theirs).
- **Old saves:**
  - An exotic of a retired rank becomes its fuel and slot's exotic, keeping quality, affixes, behavior, temper and lane. An extra copy is scrapped for half its exotic material. Blueprints and order goals follow.
  - Boggy, Smooth and the old Recycling and Cooled rolls move to the merged affixes at the same place in their range. Catalytic rolls shrink to a third (×0.34).
- Burn duration does count under Flashpoint (a longer burn lands more); the guide said otherwise.

## What's new in v0.9.8 (everything on screen)

- **A layout pass over every screen.** A new check opens all of them on a late-game save and fails if anything reaches past the screen, or past the panel it sits in. It covers every tab, page and kitchen tab, every map and cat, the Showroom with its custom editor, every Automation section, the menus, every guide page, the main menu with its panels, and a run's HUD, pause menu and result screen. It found and fixed:
  - **The cat counter ran off the right edge** when the High-Five Machine's timer made a line too long. The counter's lines now wrap.
  - **Long messages ran off the screen** (a blocked gear change can name several parts). They now wrap, and the message column grows upward from the bottom.
  - **The tab pages ran about 6 px over their frame's edge.** The frame now gives them their full 1000 × 600.
- **The High-Five Machine stops at the cats you keep.** Under its switch at the cat counter, a toggle for every coat picks the ones it stops at. With a kept cat at the front of the line it waits, so you can hire it, and says so once. The counter shows "MACHINE: STOPPED AT THE ..." until you hire it or high-five it yourself. It keeps no coats until you pick some.
- **The LOOT and GUN [TAB] buttons are gone** from the Smokehouse's tab row. The loot filter is its row on the Loadout tab. Tab or C still opens the flamethrower sheet, and so does the menu. GUIDE [F1] and MENU [ESC] take the room.

## What's new in v0.9.7 (fewer moving parts)

Two systems cut, and a round of fixes for things that were hard to find or hard to read.

- **Tank mods are gone.** The tank chassis now gives every tank the capacity the mods did: T1 +30%, T2 +60%, T3 +100%, T4 +160%, times the chassis' quality and temper.
  - **Old saves:** tank mods in the stash are scrapped as the save loads, for what scrapping them paid (Scrap Metal, and Mutagen by quality). A tank-mod exotic also pays back its whole craft (Sprinkles, Blueprint Shards and its exotic material). A tank-mod exotic blueprint pays back its favor. The Smokehouse says what came back.
  - **What went with them:** the three tank-mod lanes, the Shoggoth Bladder keystone and the 21 tank-mod exotics. The seven Showroom builds that wore the Bladder now have no keystone, and every ad was measured again without tank mods. On average an ad holds 0.3 threat less. The builds that leaned on Drip Bottles' refills with Swamp Napalm lost the most: the Napalm Bandolier 5.4, the Napalm Moonshine Run 3.4, Grease and Meltdown on Napalm about 1.8. The best build is still the Lard Bandolier, at 32.2. Three ads lost their exotic upgrade and three their mutation to seek (they no longer added enough in the lab).
- **The recalibration Library is gone.** Rerolling an affix and OPTIMIZE do that job. An old save's Library is ignored.
- **CRAFT WHAT I CAN.** A new button on every Showroom ad and on every order card in AUTOMATION. One click crafts everything the build still lacks that you can make and afford now: set pieces (buying their blueprints with shards), lane parts at your top tier, re-forges onto the build's lanes, the exotic upgrade and the mutations it seeks. It spends freely (no reserve) and locks what it makes.
- **A blocked gear change says why.** A red message names the reason:
  - a part is out with a cat on an expedition, or a cat's kit can't change while it's away;
  - you're wearing the part a cat should get;
  - a fuel's still isn't built, or the chassis has fewer mounts;
  - a part is gone.
  - EQUIP BEST, PUT IT ON and WEAR ITS ORDER also list the parts the build wants that someone else is wearing, and who. A loadout that couldn't put everything on names the slots. The crew's part list says how many parts it isn't showing because someone wears them.
- **Loadout filters:** the list can show only unlocked parts, only exotics, or only keystones.
- **The custom order editor shows what everything does.** Each list (set, pieces, keystone, exotic, home map, lanes, affixes, mutations, fuels) opens a panel with each choice's effect under its name. Long lists have a box at the top: type to filter by name or by effect. WHAT YOUR PICKS DO, under the lists, sums up the keystone, the set bonuses, the exotic and the mutations.
- **Set blueprints:** a piece's button names just its slot and its price (the set's name is in the header above, and the page is the blueprints): CRAFT NOZZLE once you know it, NOZZLE and its Shards to learn it. Tier pips beside it say whether you own one, its best tier, and how many.
- **Two new cats** at the counter:
  - **Hoarder cat:** 1 to 3 of a random exotic material. On the crew, exotic materials drop twice as often on its trips.
  - **Eldritch cat** (the rarest): a keystone. On the crew, it finds keystones twice as often.
- **The High-Five Machine** (a cat counter upgrade, built once): it high-fives the cat at the front by itself, at half the rate cats arrive, offline too. Switch it off at the counter to keep cats in line for hiring.
- **Cleanup:** the whole-part reroll had no button any more; its code is gone.
- **Fixed:** an order's list of what it still lacks could read "4 <null> pieces" instead of naming the set (a helper's name clashed with a built-in one).

## What's new in v0.9.6 (new automation goals)

Three new automation goals, from an audit of what automation can and can't farm.

- **Exotic materials.** Pick one of the seven (each listed with its home map) and how many, from 24 to 1,000. It goes on the 8-Ball's list or the crew's.
  - **Where:** the hands farm the material's home map. It drops there from threat 10, more a drop the deeper the run starts, and the map's boss drops a pile.
  - **If the map is shut:** they open it first.
  - **If the kit is too weak:** a kit (or a crew) that can't reach threat 10 there says so.
- **A new fuel's still** (the 8-Ball's list only: a still blueprint comes from your own run). Pick a fuel you haven't built. It runs at the fuel's blueprint map and pushes to the blueprint's threat, with the Shoggoth starting the truck there. Then the hands build the still, opening two plots first if the yard is full. The map is opened first if it's shut, and Sprinkles are farmed first if they're short.
- **Blueprint Shards**, from 30 to 1,000, on either list.
  - **Spares first:** the hands break down spare set pieces. A spare is a copy of a piece you have as good or better, that nobody wears, no order or loadout wants, and that isn't locked.
  - **Then elites:** they farm the deepest place the kit holds, where elites drop set pieces.
- **An exotic part goal no longer stalls on Sprinkles.** If it's short of them for the craft, it farms them first. If it's short of Blueprint Shards, it says where they come from: breaking down set pieces (Loadout) and tuxedo cats.

## What's new in v0.9.5 (dropdowns that stay open)

- **Dropdown lists no longer close before you can pick.** An open tab rebuilds itself when something changes. The crew and the 8-Ball change something every few seconds, the kitchen every second, and each rebuild shut any dropdown list that was open. Now a tab waits while a list is open and catches up as soon as it shuts. This covers every tab: the Showroom's custom builds, the 8-Ball's goals, the kitchen, the crew, Craft, Refine, the Loadout and the Map.

## What's new in v0.9.4 (fuel reactions)

- **Swap fuels and they react.** When stacks of one fuel land on a mutant that's still burning with another, the burning fuel's reaction goes off. A word pops on the mutant (two at once stack) and the fire shows it.
  - **It takes a swap:** the fuel that lands must differ from the last fuel that landed on that mutant, so holding one fuel never reacts.
  - **Gear counts:** your gear's effects count (Gatling Drum, Still Hot, Vent bursts, set pools and blasts, chains). Part mutations don't, and neither does a reaction's own fire.
  - **Flashpoint** burns a stack out the instant it lands, so it leaves nothing to react with.
- **The seven reactions** (what a mutant burning with each fuel does when another lands):
  - **Lard, Spatter:** copies of 30% of its stacks splash onto the nearest mutant (at most every 2 s on one mutant).
  - **Thermite, Breach:** for 4 s every other fuel hits armor at full strength.
  - **Ion Gel, Static jolt:** a 0.5 s stun, half on a boss, at most every 3 s.
  - **Napalm, Burn-off:** its stacks burn out twice as fast for ×1.2 the damage in all.
  - **Hooch, Flashover:** everything its stacks had left lands at once, ×1.75.
  - **Rad Syrup, Fallout:** for 6 s the arriving fuel's stacks grow with age like Rad Syrup's.
  - **Fryer Oil, Hot oil:** for 4 s every other fuel hits health +50%.
- **Four combos:**
  - **Thermite + Ion, Thermal shock:** shields and armor break together, 20% of what's left. It's capped at 4× the Thermite and Ion burns left on that mutant, and goes off at most every 4 s.
  - **Napalm + Hooch, Inferno:** a flashover throws half the Napalm onto 3 mutants nearby.
  - **Lard + Napalm, Tar:** slowed 30% for 3 s, and every burn on it lasts 0.5 s longer.
  - **Ion + Rad, Isotope arc:** a jolt carries half the aged Rad stacks to the next mutant.
- **Tuned in the lab first.** As built, reactions pushed the best Showroom build from 28 to 36 threat; Tar, Thermal shock and Spatter did most of it. Those three were trimmed (Spatter every 2 s, not every 0.5 s; Thermal shock capped; Tar +0.5 s and 30%, not +1 s and 40%). Swap builds now lead the field by about 3 threat (the best near 31) instead of 8.
- **Reaction power:** a new affix, **Catalytic**, rolls +15% to +35% reaction power on a part (v0.9.9: +5% to +12%). A reaction is as strong as the burning fuel's reaction power; a combo takes the stronger of its two fuels.
- **The quieter reactions are stronger:**
  - Breach lasts 4 s (was 3);
  - Flashover lands ×1.75 (was ×1.25);
  - Fallout lasts 6 s (was 4);
  - Hot oil gives +50% for 4 s (was +35% for 3 s).
- **The Brawler and Furnace sets hit harder:**
  - **Grease** 4: +40% stack damage.
  - **Pit Boss**
    - 2: +40% within 260 px (was +15% within 220);
    - 3: +30% stack damage;
    - 4: +50% stack damage.
  - **Deep Fryer**
    - 2: +30% stack damage;
    - 3: +80% within 220 px (was +40%);
    - 4: BATTERED is +2% a stack, up to +100% (was +1%, up to +60%).
  - **Hellmouth** 2: +120% (was +90%).
  - **Foundry**
    - 2: +25% burn duration (was +10%);
    - 3: +40% stack damage (was +10%);
    - 4: slag pools burn 2 stacks for 1 s, and +40% stack damage.
  - **Boiler Room**
    - 2: heat cap +25% and +20% stack damage;
    - 3: +25% when hot (was +5%);
    - 4: +60% stack damage.
- **Each fuel's fire has its own look** (LIVE HIGH and ULTRA):
  - Lard's black smoke, Thermite's white-hot core, Ion Gel's arcs;
  - Napalm's bog-gas bubbles, Hooch's afterburner jet with shock diamonds;
  - Rad Syrup's sinking flame and fallout motes, Fryer Oil's popping oil.
  - Where two fuels meet the colours blend, and a bright seam flickers on a mutant about to react.
  - Every reaction and combo has its own burst in the fire.
- **The flamethrower wears its fuels** (Settings: **FUEL STYLES**, on by default). Each tank wears its own fuel's look; the gun, the hose and the rack wear the loaded tank's, and change when you swap.
  - Rad Syrup: glowing trefoil windows and slime.
  - Fryer Oil: a fry basket and an oil glass.
  - Rocket Hooch: corks, twine and a still's coil.
  - Ion Gel: insulator stacks, duct tape and lightning.
  - Thermite: slag and molten cracks.
  - Swamp Napalm: murky windows and olive straps.
  - Rendered Lard: congealed fat, cheesecloth and butcher's hooks.
- **The BALANCE menu** has **Fuel reactions** (0 turns them off).
- **The guide** has a new **Fuel reactions** page with every number.
- **The Showroom was measured again** with reactions and the lifted sets. On average the 60 builds hold 0.7 threat more (from no change up to +3.3). The best, the Lard Bandolier, holds 31.7. Every upgrade and mutation was measured again too: 50 ads keep an upgrade and 47 a mutation.

## What's new in v0.9.3 (map bosses)

- **Every place has a boss**, from Old Gristle at the Smokehouse Outskirts and The Rust Colossus at the Rust Flats to The Bloated Matriarch at the Sewer Delta. Now and then one walks into a run.
  - **When:** none come before threat 4. After that, every 10 s with no boss alive there's a chance of one: 2% more for each threat level, up to 25%. Only one is alive at a time, and a banner names it.
  - **What it is:** one of the map's mutants grown huge: almost twice the size, half the speed, and 14 times an elite's pools. It counts as an elite.
- **Its pools follow the map's theme**, so the fuel that answers the map brings it down fastest:
  - health maps: 90% health;
  - armor maps: 72% armor;
  - shield maps: 72% shields;
  - balanced maps: a third each.
- **It hits like a truck.** It doesn't vanish when it reaches you like other mutants do. It stays at the truck and hits for 3 armor or HP every 2.5 s until it dies.
- **Its hoard:** a pile of the map's exotic material, from any threat: 4, plus 1 every 4 threat levels. At a place with no material of its own, it drops a theme-mate's. It also has a 50% chance of a keystone, on top of an elite's drops.
- **The BALANCE menu** has **Boss chance** (0 turns bosses off) and **Boss toughness**.
- **The Showroom's lab numbers were measured again with bosses in the game.** On average the 60 builds hold 0.6 threat less (from +0.6 to -2.0), and the drop is about the same on every kind of map. The exotic upgrades' and mutations' gains were measured again too. An upgrade that no longer adds 0.1, or a mutation that no longer adds 0.2, is no longer advertised: 50 ads keep an upgrade and 47 a mutation.
- The guide's Mutants page lists every boss, its map's theme and what it drops.

## What's new in v0.9.2 (mutations, mixed sets and LOCK ALL)

- **Orders seek mutations.** A mutation is a part behavior: Spreading, Toxic, Chilling or Volatile.
  - **Showroom ads:** each one now seeks the mutation that helped its build most in the lab, when that added 0.2 threat or more. Its box has a MUTATION line, and the guide gives the lab's number.
  - **Custom orders:** pick up to 2 mutations to seek.
  - **One part is enough.** One part of the build carrying a mutation is the whole effect, since mutations don't stack.
  - **The plan:** the order's plan ends with a step for each mutation. PUT IT ON swaps in a part of the build that carries one, even a tier lower. The order isn't done until it's worn.
  - **CRAFT FOR THE ORDER:** with it on, the 8-Ball mutates a worn part of the build for Mutagen, one reroll at a time, until it has the mutation. It uses a Mutated or Malevolent part, never the keystone or the exotic.
- **Mix and match sets.** A custom order picks how many pieces of its set to wear: 2, 3 or 4, each turning on one more bonus. It can also add a **second set** with its own count, such as 4 Grease Fire + 2 Glacier Works.
  - Both counts together fit in the slots the keystone leaves. When they don't, the second set's count gives way first.
  - The 8-Ball farms, crafts, re-forges and puts on pieces of both sets, never taking a slot one set needs for the other.
  - **+ CUSTOM ORDER** from a kit that wears two sets keeps both sets and the mutations you wear.
- **The BALANCE menu:**
  - **LOCK ALL** locks every number. It turns into **UNLOCK ALL** once they're all locked.
  - **Wave numbers, reworded:** the wave numbers now say what they are: *Wave size at threat 0*, *Wave size from threat 12 on* (each a share of a full crowd) and *Fewer mutants, tougher mutants (how much)*. The values haven't changed.

## What's new in v0.9.1 (layout fixes)

- **The Shoggoth button** in a run now sits just under the top-left panel (health, tanks and heat), over the sky. It used to cover the MEAT truck by the pig's feet. With more tanks the panel grows, and the button moves down with it.
- **The FPS counter** in the Smokehouse sits at the bottom right of the middle panel. It used to be on top of the tabs.
- **The guide** fits the screen again. With 16 pages, its page list had grown taller than the screen, which pushed the end of every article off the bottom. The page list now scrolls, and it scrolls to the page you open.

## What's new in v0.9.0 (sixty Showroom ads)

- **The Showroom has 60 ads, up from 15.** They are the balance lab's whole build pool: four builds for every set, twelve for every style.
  - The fifteen older ads are still here, under the same names, but each now has the parts its build had when the lab tested it. Pit Boss Ring of Fire is now **Pit Boss Cage Match**, since its build has no Backdraft Ring.
  - Every lab number is new, measured under the v0.8.9 balance. They run from threat 22.2 to 29.8.
  - Every ad's **exotic upgrade** is the best of its build's three strongest exotics in the lab. It can go in any gun slot but the keystone's, not only the igniter. The ad says which piece it replaces and what it added.
  - Every ad's **HOW IT WORKS** covers its set, its keystone (or none), its fuels and home map, and its parts. Where Flashpoint undoes part of a set (the Hellmouth's 4-piece bonus), the ad says so.
- **Ten ads in stock at a time,** two of each style. **New stock arrives after every run**, home or not. It shows every ad of a style before it shows one again, so a new game and five runs show all 60.
  - An ad on order stays on the list until its order is done.
  - So does the ad you're looking at.
  - Custom orders are always listed.
- The guide's Showroom page lists all 60 ads with their parts and lab numbers.

## What's new in v0.8.9 (the balance pass)

The changes adopted from the balance pass. The lab tried every item in the 60-build pool and in builds made for each group of unused items, then re-tested every change.

- **Exotics:**
  - **Maws:** the burn that jumps to 2 nearby mutants on a death carries a quarter of the stacks, not half. They were the strongest exotics by far: +3.6 threat in a typical build, up to +5.5. Now it's about +1.5.
  - **Feed, Artery and Aorta** (fuel line) each add stack damage: +15%, +20% and +30%. The Aorta also has a primer: the first 60 units from a full tank deal +40%.
  - **Wick** (igniter I): its fuel also hits +20% harder while the gun is above half heat. Hooch's and Thermite's Wicks get +10%.
  - **Mitt** (shroud I): mutants burning with its fuel are also slowed 6%.
  - **Heart** (pump III): swapping to its fuel fires +100% flow for 2 s (was +80%), and its stacks deal +50% (was +35%).
  - **Keg** (tank mod II): elites take +45% (was +30%), and 3 stacks a second land on an elite (was 2).
  - **Fryer Oil and Rad Syrup:** their Feed, Wick and Strainer also raise the gun's flow by 6% while the fuel is loaded. Rad Syrup's Artery raises it 9%, and its Aorta 12%. Rad Syrup's Bellows is now +20% stack damage, +25% more above half heat, and +9% flow.
- **Affixes:**
  - **Greasy** is now +5–12% vs health (was +8–20%).
  - **Molten** is now +10–25% vs armor.
  - **Ionized** is now +20–45% vs shields.
  - Parts you already have keep their place in the new range: a top roll stays a top roll.
  - **Toxic** kills leave a cloud that burns 2 stacks a tick for 2 s, 70 px wide (was 1 stack for a quarter second, 35 px).
- **Keystones:**
  - **Shoggoth Bladder:** 2 units refilled per kill, and half the usual passive regen (was 1 unit and none).
  - **Double Distill:** a unit costs 1.5 fuel and makes 15% more heat (was 2 fuel and 30%).
  - **Afterburner:** flow is ×1.3 above 75% heat (was ×1.6), so it drains the tank less.
  - **Blood Line:** costs 1 armor, then 1 HP, every 30 units (was every 15).

## What's new in v0.8.8 (custom orders)

- **Custom orders.** The Showroom tab has **+ CUSTOM ORDER**, which starts a build of your own from the kit you wear. Each ad has **CUSTOMIZE**, which starts one from that ad. In the editor you pick:
  - its name;
  - a set, or none;
  - a keystone, or none;
  - a lane for every slot;
  - the tank-mod lane;
  - up to 3 affixes;
  - up to 4 fuels (the first is the signature);
  - one exotic, for any gun slot;
  - its home map.

  It checks your stash like an ad does. **ORDER IT** hands it to the Magic 8-Ball, for you or a cat, and the 8-Ball farms, crafts and puts it on just as it does for an ad. **DELETE** throws it away, with its orders. Your builds are listed at the top of the Showroom.
- **Order loadouts.** Every order, for an ad or a build of your own, keeps a saved loadout on the Loadout tab named **ORDER: <NAME>**. It holds the best kit you own for the order right now, which is what the 8-Ball would put on.
  - It updates by itself as parts come in from runs and crew trips, or are crafted or scrapped.
  - You can rename it.
  - When the order is matched, its loadout stays as an ordinary loadout. If you cancel the order, its loadout goes too, unless you renamed it.
  - If you delete it while the order is still on, that order keeps no loadout.
  - Like every saved loadout, its parts are never scrapped.

## What's new in v0.8.7 (the MEAT truck)

- **The pig fights from the roof of his food truck.** The rusty MEAT truck is parked at the left of every run, and the pig stands on the deck at its back. The cat chef minds the serving window below him.
- **His tanks stand on the roof behind him.** Tank 1 is next to him and more tanks fill in to the left. The hose runs from the valve of the loaded tank to the gun, so a tank swap moves it.
- **CALL THE TRUCK is now START THE TRUCK.** **E** still does it, on the same 30 s timer. The engine turns over, puffs smoke from the back and shudders harder as it gets close. It catches 3 s before the end, then the truck drives off with the pig on the roof. The Shoggoth, the 8-Ball, the AUTOMATION tab and the guide all say "start the truck" now.
- **A new pig.** He has a new look and a new death pose. One fist holds the gun's grip at his chest, and his other arm turns with every aim so its fist stays on the barrel. The tanks are tall brass cylinders with a sight glass, painted in their fuel's colour, and every gun part shares one darker style.

## What's new in v0.8.6 (a smoother Smokehouse, a smarter 8-Ball)

- **Part lists are much cheaper to build.** The game font has no "…" character. Every part row whose name was cut short used to search the computer's fonts for one, each time it was laid out (about 1 ms a row). It now ends in three of the font's own dots. At 500 parts:
  - adding rows to a live list is about 4 times faster;
  - rebuilding the Loadout tab dropped from about 66 ms to about 22 ms.
- **Faster sorting and checks:**
  - the stash is sorted on keys worked out once a part, instead of on every comparison;
  - part rows are told apart by a hash of the part, not its JSON;
  - the Showroom reads the stash once for all fifteen ads, instead of once an ad (its rebuild dropped from about 62 ms to about 30 ms);
  - the 8-Ball's planning reuses that read while it plans.
- **Open tabs rebuild at most every 6 seconds for the hands' work** (the Overseer, the 8-Ball, the crew and the tick). A busy Smokehouse changes something every few seconds. Your own clicks still rebuild at once.
- **A materials goal past a full Shed:** the 8-Ball builds the Shed up when it can afford to, and says what it costs when it can't. With the biggest Shed full, the goal counts as done. It used to wait forever.
- **A threat goal past your best:** the 8-Ball calls the truck at the goal's threat, or at what the kit holds if that's lower. AUTO stops two levels under what the kit holds, so those runs could never pass your best. When the kit can't hold more than your best, the goal waits and says it needs more power, instead of spending runs and pausing.
- **New probes for the next pass** (in `dev/`):
  - `perf_check` (planning and saving with a big stash);
  - `ui_profile` (every tab's rebuild);
  - `idle_probe` (an idle hub frame);
  - `run_perf` (frame times deep in a run);
  - `auto_career` (a long career run by the 8-Ball, with checks after every run).
- v0.8.6 has its own save folder. A v0.8.5 save imports slot by slot.

## What came in v0.8.5 (the flamethrower rebuilt to the layout sheet)

- **The pack:** a frame with the tanks fixed in it, a band across each tank that has a tank mod, and the **filter hanging under the frame**.
- **The fuel line** runs from the filter, sags across the belly and rises into the pump.
- **The gun:** the **pump sits on top of the grip** at the back, the **shroud** covers the barrel, the **nozzle**'s barrel runs forward to its mouth, and the **igniter**'s pipe runs under the barrel up to a pilot below the mouth.
- **The style follows the tank count:** **A Compact** (1 tank, rounded and short), **B Heavy** (2, broad and angular), **C Streamlined** (3 or 4 narrow tanks, a tapered handpiece). Every nozzle, pump, shroud, igniter and filter kind has its own shape in each style.
- **Colours:** each part is coloured by its tier (a set piece by its set, an exotic pink), each tank by its fuel.
- **What's next for the art:** these are base shapes, made by a script (`tools/art_v4/rig_parts.py`) that draws them as SVG and pixelates them. A style pass per fuel comes next. **ART_GUIDE.md** explains the pipeline.
- v0.8.5 has its own save folder. A v0.8.4 save imports slot by slot.

## What came in v0.8.4 (one AUTOMATION tab, goal lists for the 8-Ball and the crew)

- **One AUTOMATION tab** holds every automation setting. The Map keeps one 8-Ball line that links to it.
- **Two goal lists**, worked top first: the 8-Ball's (its runs) and the crew's (their trips). Goals:
  - reputation (a faction, or every open faction to a level);
  - favor;
  - opening maps;
  - materials;
  - exotic parts and blueprints;
  - contracts;
  - best threat;
  - Sprinkles;
  - builds.

  Each goal plans back through what it needs, and the hands buy, craft and deliver between runs.
- **Budgets:** until done, a number of runs or minutes, or (for builds) until every part is at your top tier.
- **When runs go badly:** two runs that don't move a goal pause it for 20 minutes; two deaths in a row lower its threat by 1.
- **Settings:**
  - where runs start: your dial, comfortable or push;
  - what an empty list does: the lowest reputation, missing exotic blueprints, or stop;
  - one reserve for every hand;
  - TEMPER WORN PARTS;
  - the weekly Gauntlet.

## What came in v0.8.3 (a smoother Smokehouse, tidier 8-Ball locks)

- Tabs rebuild only while they're open. The kitchen and the till no longer rebuild every tab each second, and a high five only touches the cat counter.
- The 8-Ball marks its locks as its own, keeps the best part for each job in an order, and lets go of parts that turn obsolete. **UNLOCK n LOCKED PARTS NO ORDER USES** clears older locks.

## What came in v0.8.2 (contracts, tempering, feasts, one order list)

- **New sinks:**
  - faction contracts that pay Flux and reputation;
  - tempering, +1 to +10 on Malevolent T4 parts;
  - feasts before a run;
  - a second band of ten levels for nine buildings.
- **Fewer faucets:** storage caps apply to everything (the overflow is sold), and set-piece shards taper as your blueprints fill in.
- **One order list** for the 8-Ball and the crew, where each order names who it's for, and **SCRAP WHAT NO ORDER WANTS**.

## What came in v0.8.1 (crew orders, crew farming, crafting for the order)

- **Orders for the cat crew.** Every Showroom ad has **ORDER FOR THE CREW** (then ADD TO THE CREW QUEUE / CANCEL CREW ORDER). The crew gets its own order and queue, apart from the 8-Ball's; the Map tab lists them with UP, DOWN and X.
- **CREW FARMS TOO** (Map tab, off at first). The 8-Ball sends every idle, rested cat out by itself, every few seconds while the game runs:
  - each cat takes the best free parts first;
  - it goes where the crew's order needs farming next (its plan, like the 8-Ball's), else where the 8-Ball's order does (so the cats farm the same build side by side with the runs), else where the 8-Ball would fight;
  - at the highest threat it's safe at (85% odds or better), for the trip length you pick (15 minutes, 1, 4 or 8 hours).

  Loot an order wants (the crew's or the 8-Ball's) is locked and kept past the loot filter; loot for the 8-Ball's order is put on when it's the best you have. A crew order is done when everything it can farm is in your stash, and the crew's queue moves on.
- **CRAFT FOR THE ORDER** (Map tab, off at first). Before and after each 8-Ball run it crafts what the order lacks:
  1. set pieces up to 4 for the slots the build doesn't fill from its set yet, buying their blueprints with shards;
  2. re-forging the set's pieces that rolled another lane into the build's lane for their slot;
  3. a lane part at your top tier for every slot and the tank mod below it (lanes you know);
  4. the exotic upgrade (its blueprint with favor, then the craft).

  What it makes is locked. It keeps a share of your Sprinkles it never spends (0, 25%, 50% or 75%; 25% at first), makes at most 6 things a go, and with EQUIP BEST AFTER EACH RUN on the kit wears it before the run starts. The Map tab shows what it would craft next; the result screen's 8-BALL ORDER line lists what it made.
- v0.8.1 has its own save folder. A v0.8.0 save imports slot by slot.

## What came in v0.8.0 (sixteen places, twelve new factions, an economy ledger)

- **Sixteen places in four themes**, four places each. A theme sets what its mutants grow fastest, and every place in a theme grows them at the same rates (the same difficulty) with its own mix of mutants:
  - **Balanced** (health, armor and shields alike): the Smokehouse Outskirts, the Junk Bazaar, the Dead Drive-In, the Food Court;
  - **Armor**: Rust Flats, Scrap Mountain, the Tank Graveyard, the Smelter Pits (their salvage leans Molten, like Rust Flats');
  - **Shield**: Glow Crater, Reactor Row, the Neon Strip, the Static Fields;
  - **Health**: Sewer Delta, the Flesh Farms, the Fungal Bog, Bloat Marsh.
- **Twelve new factions**, one for each new place: the Bazaar Hagglers, the Reel Cult, the Mallrat Gangs, the Tin Monks, the Ironsides, the Slag Brothers, the Reactor Choir, the Neon Saints, the Storm Callers, the Meat Ranchers, the Spore Mothers and the Gluttons' Court.
  - Each has its own taste, favourite cut, icon and four reputation rewards: the road to the next place, a recipe of its own (twelve new sauces), a rare ingredient and a set's blueprints.
  - Their turf opens in chains: the Junk Bazaar at best threat 6, then each new place with reputation level 1 of the place before (Scrap Mountain with the Rust Barons at level 2; Reactor Row, the Flesh Farms with the Glow Cult and the Sewer Kings at level 1).
- **Everything has a home.** Every set drops at one place (one set a place), and so does every still blueprint and every exotic material. Moved:
  - the Rocket Hooch still blueprint to the Junk Bazaar, Rad Syrup's to Reactor Row, Fryer Oil's to the Flesh Farms;
  - Thrift Shop, Moonshine Run and Boiler Room off the Outskirts (to the Junk Bazaar, the Dead Drive-In and the Smelter Pits); Bandolier, Cocktail Hour, Pit Boss, Slow Cooker and Steeple, which dropped anywhere, to Scrap Mountain, the Food Court, the Tank Graveyard, the Fungal Bog and the Neon Strip; Meltdown to Reactor Row and Deep Fryer to the Flesh Farms;
  - the seven exotic materials to Bloat Marsh (Tallow Brick), the Fungal Bog (Napalm Amber), the Smelter Pits (Slag Heart), the Static Fields (Ion Crystal), Scrap Mountain (Still Copper), the Neon Strip (Isotope Seed) and the Food Court (Crackling).
- **The map** has smaller pins with short names coloured by theme (the full name is the tooltip), the faction icons, and a THEME and an EXOTIC MATERIAL line on each place's panel. The kitchen's faction lists (sauce fit, the smoker's target) show only factions whose turf is open.
- **The economy ledger.** The game now books every resource earned and spent (Sprinkles, the three materials, shards, Mutagen, favor, the exotic materials and every ingredient), by source (runs, the loot filter, cats, crew trips, vats, sales, the Shoggoth...) and by sink (each building, still levels, crafting, each kind of refine...), plus what storage caps turned away. The career log (DUMP CAREER) has a new **ECONOMY** section with it, and its ECON lines carry shards, Mutagen and meat stock too.
- v0.8.0 has its own save folder. A v0.7.12 save imports slot by slot; its reputation with the three old factions carries over and the twelve new ones start at 0.

## What came in v0.7.12 (equip best, order queues, the Overseer)

- **EQUIP BEST** (top left of the Loadout tab).
  - **With the 8-Ball holding an order,** it puts on the best you have for that ad:
    - its keystone;
    - every other slot on the ad's lane (highest tier first, then a set piece, then quality and the ad's affixes, with power breaking ties);
    - enough of its set's pieces to reach 4 (the cheapest swaps first);
    - its exotic upgrade on the igniter if you own it (unless that would break the set);
    - its fuels in the tanks and the best tank mods on its lane.
  - **Otherwise** it puts on the parts and tank mods that give the most power (the estimate the crew and the Shoggoth use), slot by slot. It keeps a keystone you wear, never drops a set below the bonus it has reached, and leaves your fuels alone.
  - It never takes a part off a cat.
  - Each Showroom ad also has **PUT IT ON** (the same for that ad) and a line saying what of it you already wear.
- **The order's loot.** While the 8-Ball holds an order, new salvage the ad wants is handled on the way home. That's its keystone, its exotic upgrade, its set's pieces, and parts on its lanes from one tier below your top.
  - It's **locked**.
  - It's kept whatever your loot filter says.
  - It's **put on** when it's the best you have for the ad.
- **Auto-equip.** With **EQUIP BEST AFTER EACH RUN** on (the default; on the Map tab, or AUTO-EQUIP on the ad), the whole kit is re-equipped for the ad after every run until you wear all of it. The ad is **matched** once you have:
  - its keystone;
  - every slot on its lane at your top tier;
  - 4 set pieces;
  - its fuels, with its tank mods on every loaded tank.

  The result screen has an **8-BALL ORDER** line.
- **A queue of orders.**
  - With an order in hand, a Showroom ad's button reads **ADD TO THE QUEUE**.
  - When an ad is matched, the next one in the queue takes over.
  - On the Map tab, UP, DOWN and X reorder or drop queued ads; moving one to the top makes it the order.
- **The Overseer:** a big floating eye over the Production yard (THE OVERSEER at the top of the folded list).
  - **Wake it** (no fee) and it **buys Production upgrades**: the cheapest one you can afford first, at most one every 4 s. It never spends the share of your Sprinkles it keeps back: 0%, 25% (the default), 50% or 75%.
  - You choose what it may buy:
    - **stills**: building a still for a blueprint you own, still and tank levels, levels of attachments you've fitted, yard expansions (never a new attachment);
    - **the shack**;
    - **the yard**;
    - **the garage**;
    - **kitchen dials** (off at first);
    - **the cat counter**.
  - Its panel shows what it buys next (or is saving up for), plus how much it has bought and spent.
  - It works while the game runs, runs included (quietly), not while the game is closed. Asleep, its eye is shut; switched off, half-lidded; working, wide open and following the mouse.
- v0.7.12 has its own save folder. A v0.7.11 save imports slot by slot.

## What came in v0.7.11 (orders for the Magic 8-Ball)

- **Every Showroom ad is now an instruction set.** A new **ORDER NOW!** block shows the Magic 8-Ball's plan for that build, step by step. Each step is marked DONE, NEXT (what the 8-Ball farms now), LATER, LOCKED (the place isn't open yet) or YOU (something only you can do in the Smokehouse, such as building a still or crafting).
- **The plan, in order:**
  1. a missing fuel's still blueprint, where it drops (then building the still is yours);
  2. 4 set pieces, at the set's home;
  3. lane parts below your top tier, at the build's home;
  4. the keystone, at the build's home;
  5. the exotic upgrade, if the ad has one: faction favor at that faction's turf, then its exotic material where it drops (then buying the blueprint and crafting are yours).
- With everything in, it farms the build's home for better rolls. A place that isn't open is skipped.
- **ORDER IT** hands the ad to the 8-Ball. It hires the 8-Ball for free if needed, but doesn't switch it on (B or the Map tab does). **CANCEL ORDER** sends it back to the lowest-reputation turf.
- **Targeted loot:** with an order, each run also buys that place's targeted-loot pick (60 shards) for the slot the build needs most. That's the worst lane part below your top tier. It skips the purchase when that slot is already today's featured slot there. Turn it off on the Map tab.
- **LOOT FILTER FOR THIS BUILD** sets the loot filter to keep the build's lanes from one tier below your top up. Set pieces, Malevolent parts and keystones are kept as always. Your filter only changes when you press it.
- **Map tab:** under the 8-Ball it shows the order with SEE THE AD and CANCEL ORDER, the targeted-loot switch, and what it will buy. With no order, it offers ORDER A BUILD IN THE SHOWROOM. The Showroom list marks the ordered ad "8 ·".
- The 8-Ball fights with the loadout you wear; it doesn't equip the build.
- v0.7.11 has its own save folder. **Import:** a v0.7.10 save imports slot by slot (its slot 2 into slot 2, and so on).

## What came in v0.7.10 (three save slots)

- **SAVE SLOTS** on the main menu (it replaces NEW GAME): three games, each in its own save file. Every slot shows what it holds: runs, best threat, Energy Sprinkles, time played, cats, parts and when it was saved (or EMPTY). Each slot has:
  - **PLAY** (CONTINUE on the slot in use): loads it, with its time away counted as at start-up, and goes to the Smokehouse;
  - **NEW GAME**: starts over there (asks first if the slot holds a game);
  - **IMPORT vX**: brings the newest older build's save into that slot (asks first if the slot holds a game; the older save isn't changed);
  - **DELETE**: removes the slot's save, its backup and its career journal (asks first).
- The game opens on the slot you played last (Settings remembers it). The main menu's summary line and the Smokehouse's Esc menu name the slot. Settings and the BALANCE menu are shared by every slot.
- Your v0.7.9 save imports into any slot; while the slot in use has no progress, the main menu also offers IMPORT V0.7.9 SAVE straight away.
- Slot 1 is `meatmaster_v0710_save.json`; slots 2 and 3 are `meatmaster_v0710_save_2.json` and `_3.json`, each with its own `.bak` and career journal. A later build will offer each of these slots to the same slot.
- **Fix:** on the main menu, the GUIDE and BALANCE screens had no size, so their dark backdrop didn't show and clicks went through to the buttons behind them. They now cover the screen.
- v0.7.10 has its own save folder.

## What came in v0.7.9 (the Showroom)

- **A SHOWROOM tab** (after CREW) sells flamethrowers. The ads are tongue-in-cheek; the builds are real: the balance lab's fifteen endgame builds, one for each set, three for each style (Brawler, Lancer, Furnace, Miser, Juggler). Each ad has:
  - a product name, a tagline, a pitch and a starburst with the threat it holds;
  - **HOW IT WORKS**: what the set, keystone, lanes and fuels do together, in plain words;
  - **WHAT'S IN THE BOX**: the lane or keystone for every slot, the tank mods, 4 set pieces, the fuels, the affixes to hunt and the home map, each marked HAVE (with your best tier) or NEED from your stash and stills, with a running "you have N of M";
  - **CLINICALLY PROVEN***: the threat the lab's robot pig held with it (every part T4 Malevolent, from threat 20 at its home map), and for seven of them the exotic upgrade with what it added in the lab;
  - links to the set's blueprints, the signature fuel's exotics, and the guide.
- Filter the ads by style; the list shows how much of each one you already own.
- **The guide** has a new page, **The Showroom (tested builds)**, with every ad, its parts table and its lab numbers (and so does WIKI.md on the download page).
- The tab row has a seventh tab, so its font is a size smaller and the GUIDE, LOOT, GUN and MENU buttons moved right.
- v0.7.9 has its own save folder and imports a v0.7.8 save from the main menu.

## What came in v0.7.8 (exotic parts; sets, affixes and mutations on every fuel)

- **Sets work on every fuel.** The nine sets that were tied to one fuel now give their bonuses to every fuel, and their fuel transformations moved to exotic parts. Grease 2 pieces: +60% stack damage (was Lard +85%); Grease 4: GREASE FIRE, burning kills explode for 2 stacks; Glacier 4: every fuel 40% cooler and burning mutants slow 10%; Meltdown 2: +10% burn duration and aging fuels age 25% faster; Thrift Shop 4: +100% stack damage (was Lard +140%); the others keep their numbers on every fuel.
- **Affixes and mutations on every fuel.** The five fuel-locked affixes got all-fuel stats: **Greasy** +8-20% vs health, **Molten** +8-20% vs armor, **Ionized** +8-20% vs shields, **Boggy** +8-20% fuel regen, **Smooth** +6-15% cooling. Rolls already on your parts (and in the Library) move to the same place in the new range when your save loads (Molten 45% -> 20%, Smooth -40% heat -> +15% cooling). No mutation was tied to a fuel; effects, mutations and sets roll in any slot as before.
- **Exotic parts: 168 of them**, three for every fuel in every slot, on that slot's three lanes at T4. Each **reshapes its fuel wherever it's loaded** (worn, or as the mod on any tank): rank I a modest boost, rank II a mechanic (chains, spreading burns, explosions, pool floors, deadeye...), rank III a big one; every fuel's rank III igniter transforms it (Grease Bomb, Frost Napalm, Molten Slag, Arc Gel, Smuggler's Hooch, Hot Syrup, Batter), and each fuel has a second signature (Leftovers, Sticky Rain, Slag Cutter, Overload, Pressure Cooker, Half-Life, Splatter).
  - **Blueprints** come from the faction that deals in the fuel (Rust Barons: Thermite, Hooch; Glow Cult: Ion Gel, Rad Syrup; Sewer Kings: Lard, Napalm, Fryer Oil), for **favor**: every reputation point also earns a point of favor, and spending it keeps your level. Rank I needs level 2 (30 favor), II level 3 (60), III level 4 (120). Older saves start with favor equal to their reputation.
  - **Crafting** takes Energy Sprinkles (6,000 / 12,000 / 24,000), Blueprint Shards (10 / 20 / 40), the slot's T4 material and the fuel's **exotic material** (6 / 12 / 24), which drops only at one destination from threat 10 (Tallow Brick at the Outskirts; Slag Heart and Still Copper at the Rust Flats; Ion Crystal and Isotope Seed at the Glow Crater; Napalm Amber and Crackling at the Sewer Delta): 1.5% a kill by loot weight, 30% from elites, more deeper in. Crew trips bring them too.
  - Exotics can be refined but not re-forged; SCRAP SHOWN leaves them alone; scrapping one gives half its material back. They show in pink.
  - Where an exotic and a set give the same mechanic, the stronger counts (for Critical Mass, the lower stack count). The gun sheet marks a transformed fuel (TRANSFORMED). In the lab, a fuel's rank III igniter adds up to about 1.7 threat levels to its build (BALANCE_REPORT.md, section 0d).
  - **CRAFT tab > EXOTICS** lists a fuel's 24 (or one slot's three) with their blueprints and crafting; the Map shows each faction's favor; the BALANCE menu has the favor price and a cost slider for each exotic material.
- v0.7.8 has its own save folder and imports a v0.7.7 save from the main menu.

## What came in v0.7.7 (Craft and Refine tabs, the Magic 8-Ball, a BALANCE menu)

- **CRAFT and REFINE tabs.** The Workbench's pages left the narrow Production column.
  - **CRAFT:** PARTS (pick a slot and tier on the left; the slot's lanes and starter part as cards, two to a row), SET BLUEPRINTS (cards by build) and BENCH & LIBRARY.
  - **REFINE:** filters on the left (worn / unworn / on the crew / locked / in a loadout / with a behavior / below Malevolent; slot, lane, tier, quality, an affix it carries or none; a sort; CLEAR) and the part on the right in two columns (its lines, quality, Mutate and Re-forge; its affixes with Reroll, Optimize and Recalibrate). **REFINE THIS PART** in the Loadout tab opens a part there.
  - The tab row has six tabs; GUIDE, LOOT, GUN [TAB] and MENU moved right and got shorter.
- **The Production map folds away.** HIDE MAP turns the yard picture into a short list of the same buildings and widens the panel (SHOW MAP brings it back; remembered). The Production workbench shows the bench itself and links to the new tabs.
- **The Magic 8-Ball** (Map tab, no fee). Switched on (there or with **B** anywhere), it counts down 8 s in the Smokehouse, starts a run at the turf of the faction with the **lowest reputation** with the Shoggoth driving (its truck setting, the place's dials and its fee apply), leaves the result screen by itself after 6 s, and goes again. A death switches it off.
- **Reputation from fighting.** Getting out of a run at a faction's destination earns it 0.03 a mutant killed (elites 3; see the waves below), so a threat-16 run brings home about 84 and all three factions max out in about 15 late runs. Crew trips earn half of that at their turf. Sales still earn it as before. (Brian's logs: 7.6 hours in, the truck had sat on neutral ground and the counter's old stock delayed the Glow Cult's.)
- **The market glut.** When more cooked meat waits than the counter sells in 10 minutes, the crew sells fast enough to bring it down to that in 10 minutes, at (normal speed ÷ glut speed) ^ 0.7 a cut: twice as fast is ×0.62 a cut. It works offline too, so meat never piles up for long. The truck and kitchen say when it's a glut.
- **Fewer, tougher mutants.** Waves come at 80% of the old pace at threat 0, falling to 60% from threat 12 (about a third fewer over a run, most of the cut late). Elites keep their count, so they're a bigger share deeper in. Each mutant is ×(1/share)^0.3 tougher (×1.07 at threat 0, ×1.17 from 12): in the lab ladder (9 kits from starter to endgame, 4 seeds), full make-up (×1.25 to ×1.67) left every kit about a level shallower, because a cone hits fewer mutants at once; 0.3 kept them within 0.15 levels on average (the on-kill Grease Bomber build lost about a level). An ordinary mutant's drops and reputation count for the ones it stands in for (×1.25 to ×1.67), so a run brings home about as much. Crew trips meet the same.
- **START THREAT** (Map tab, beside the heat dial): runs at a destination can start at up to your best threat there minus 7, skipping the easy opening waves (and their drops). The smoker counts survival from the start, the Shoggoth never calls the truck in the first two levels, and FIGHT shows it (`FIGHT: RUST FLATS @6`).
- **The BALANCE menu** (Esc menu and main menu). A slider for each of: enemy density, toughness and speed, elite chance, the early and late wave shares, the toughness make-up, START THREAT's gap, reputation rate, counter speed, meat price, the glut's minutes, and a crafting cost for each currency (Sprinkles, Scrap, Bits, Chemicals, Shards, Mutagen; also set blueprints). **LOCK** (or **Space** over a row, or on the last one touched) freezes a number (RESET and RESET ALL leave it alone). Space also locks and unlocks the selected part in the Loadout and Refine tabs (both have a LOCK [SPACE] button). Saved in `balance.cfg` with this build. The debug log writes the numbers at the start of every session, on every change (`BALANCE  enemy density x0.80, ...`) and with every run; the career journal too. Tougher or denser settings also lower what the crew planner and the Shoggoth's AUTO think a kit holds.
- v0.7.7 has its own save folder and imports a v0.7.6 save from the main menu. (Settings and the BALANCE menu start fresh in every version's folder.)

## What came in v0.7.6 (VSync and a frame limit)

- **VSYNC** (Settings, on by default). On, the game draws one frame per screen refresh, so on a 60 Hz screen the FPS counter sits at 60 however much the machine has to spare. **Off**, it draws as fast as it can (up to the frame limit), so the counter shows what each FIRE EFFECTS setting really costs; the picture may tear while it's off. A graphics driver set to force VSync on overrides it (the debug log says when the window's VSync differs from the setting).
- **FRAME LIMIT** (Settings): NONE (the default), 30, 60, 120, 144, 165 or 240 frames a second. With VSync on, the screen's refresh rate is a limit too. A limit keeps the graphics card cooler and quieter with VSync off.
- **The fire's slow-machine step-down follows the limit:** it steps down below 48 fps as before, or below 80% of a lower limit (so a 30 fps limit doesn't count as slow). The FPS counter's green/amber/red is measured against the limit the same way.
- **The fire keeps real time past 240 fps.** The fire simulation used to treat any frame as at least 1/240 s, so with VSync off on a fast machine it would have run fast; it now steps with the real frame time.
- **A compact Settings panel:** the switches sit two to a row, so everything fits a 720-high screen with the debug-build note showing (it ran past the bottom before).
- **The debug log** records VSync and the frame limit with the settings, and each run's frame summary says how frames were paced (`vsync off, no frame limit`).
- v0.7.6 has its own save folder and imports a v0.7.5 save from the main menu (shown while it has no progress). With no v0.7.5 save it offers v0.7.4, then older ones.

## What came in v0.7.5 (LIVE ULTRA fire, a chef cat)

- **LIVE ULTRA fire, the new default** (Settings > FIRE EFFECTS). Still purely visual: damage comes from the cone and the burn rules exactly as before. On top of LIVE HIGH's simulation:
  - **burning fuel:** the nozzle sprays fuel vapour that catches as it flies, so the jet leaves the nozzle orange and burns hotter along its length, rolling and billowing, then burns out into smoke. Fuels that throw a lot of burning liquid (Napalm gel, Thermite slag, Rad Syrup, Fryer Oil) spray less vapour so they keep their colours;
  - **fire light:** the fire lights the ground, the pig and the mutants in its own colours (a soft glow worked out from the simulation's heat), and the arena dims a touch while a lot is burning. The light fades out over the flame itself so the fire never fogs over;
  - **heat haze** ripples what's behind and above the fire, in whole pixels;
  - **embers and sparks** off the jet, burning mutants, pools and blasts, and a flare as a burning mutant dies (sparks fall; Ion Gel's are blue-white; Fryer Oil spatters);
  - **scorch and coals:** burning puddles, pools, mutants and blasts char the ground and leave glowing coals; the char fades over about a minute;
  - **puddles burn longer**, with flames dancing on them;
  - the flame is drawn at 1 game pixel from a smooth read of the simulation, with fine flickering licks.
  - It costs about 17% more than LIVE HIGH in a software renderer (a GPU should barely notice). If the game can't hold 48 fps it steps down once (ULTRA to HIGH, then HIGH to LOW on a later run), says so, and remembers it.
- **Chef cat** (Production > Kitchen > CHEF): hire one to run the kitchen. No fee up front: it takes **6% of every meat sale** (`Balance.CHEF_CUT`). Whenever a pot is free and there's more raw meat than sauce on the way, it brews the best sauce it can from your recipes and ingredients (every mix tried, taste dials set as close as your dial upgrades reach) for the faction your smoker target names (or where the truck is parked); it sauces raw meat as sauces finish, the best-fitting sauce first. It works while you fight and while the game is closed. The tab shows what it's doing, its next brew and what it has taken; LET THE CHEF GO asks twice.
- **Result screen:** salvage is one line, a count by tier (`28 parts: 9 T4, 14 T3, 5 T2 · 2 set pieces`), instead of every part's name, and the lines scroll past a set height so COPY RUN LOG and BACK always stay on screen. **Enter, Space or E** go back to the Smokehouse (after a moment, so a key still held from the fight doesn't skip it).
- The kitchen's five tabs share the row by label length and never widen the panel.
- v0.7.5 has its own save folder and imports a v0.7.4 save from the main menu (shown while it has no progress). With no v0.7.4 save it offers v0.7.3, then older ones.

## What came in v0.7.4 (the guide)

- **The guide: the whole game explained, in the game.** Press **F1** anywhere, or **GUIDE** in the Smokehouse's tab row, the Esc menu or the main menu. Thirteen pages: Start here (the loop, controls, what you collect, a first hour), Runs, threat and drops, The flamethrower, Parts and loot lanes (tiers, qualities, every lane of every slot with its benefit and drawback, the five builds, affixes, behaviors, keystones), Sets, Fuels and stills, Mutants, Destinations and factions, Meat, sauce and selling, The Smokehouse, Cats and the crew, Endgame, and Saves, settings and logs.
  - It opens on the page for where you are: the Loadout tab opens Parts, Production the Smokehouse, the Map Destinations, the Crew tab Cats; in a run F1 pauses and opens Runs. Page Up and Page Down flip pages; Esc or F1 closes it.
  - **It's written from the game's own data** (`scripts/data/wiki.gd`): every number, name and table comes from Balance, the content files and the data tables, so it can't drift out of date. Change a number and the guide changes with it.
- **The same guide is on the download page** as `WIKI.md`, linked from the landing page. The release workflow has the game write it (`godot --headless --path . -- --write-wiki=<file>`) and publishes it with every build. A copy sits in this repo (`WIKI.md`; a test fails if it's out of date).
- The Smokehouse's tab row makes room for GUIDE (LOOT and FLAMETHROWER moved right a little).
- v0.7.4 has its own save folder and imports a v0.7.3 save from the main menu (shown while it has no progress). With no v0.7.3 save it offers v0.7.2, then older ones.

## What came in v0.7.3 (Shoggoth Remote Control)

- **Shoggoth Remote Control: the pig can play itself.** Hand the Shoggoth the controls and it drives the run: it aims where the flame covers the most urgent mutants, burns only what isn't already done for, vents before the heat warning, picks the tank that does most to what's coming (and swaps when one runs dry), and calls the food truck for you. It's the same pilot the balance lab measures every build with.
  - **Its fee: 1 cut of meat in 5** (20%) of what drops while it drives, counted exactly as the cuts drop (a green SHOGGOTH -1 shows where). Materials, ingredients, salvage, Mutagen and the smoker are untouched, and so is anything that drops while you drive.
  - **R** (or the **SHOGGOTH** button at the bottom left of the run) hands the controls back and forth at any time. Beside the button: how many cuts it has eaten and when it will call the truck.
  - **When it calls the truck:** set on the **Map** tab under the destination, next to its ON/OFF switch. **AUTO** (the default) calls it 2 threat levels under what your kit should hold at that destination and heat dial, by the crew's fitted model; or **ONLY WHEN HURT**; or **AT THREAT 3** and up. Whatever the setting, it calls it when the pig is down to 5 HP. With the switch on, runs start with the Shoggoth driving and the FIGHT button shows it.
  - The result screen says how much of the run it drove and what it ate; the debug log has each hand-over, its truck call and the totals; the career journal and **DUMP CAREER** mark the runs it drove (`out S100` = it drove all of it).
- The v0.7.2 download didn't build at first (a step name in the release workflow broke its YAML); that's fixed and v0.7.2 is up, and a test now checks the workflow file.
- v0.7.3 has its own save folder and imports a v0.7.2 save from the main menu (shown while it has no progress). With no v0.7.2 save it offers v0.7.1, then older ones.

## What came in v0.7.2 (career logs, a stronger loot filter)

- **Career logs.** Every save now keeps a journal of its career beside it (`<save>.career.jsonl`, only ever appended to): each session, every run in numbers (destination, outcome, threat, time, kills, elites, health left, salvage kept and filtered, the kit slot by slot, its peak DPS and power, the money and best threat after), every hub action and crew trip, first-time milestones (first extraction, threat 5/10/15/20/Infested, first T2/T3/T4, Malevolent, set piece, keystone, each destination opened, the crew, sales totals) and an economy snapshot every 10 minutes of play. Play time is counted too.
  - **Settings > DUMP CAREER** turns it, with what the save holds now, into one readable `career_<date>_v0.7.2.log` in the logs folder: the career in numbers, milestones with play time, run number and date, a table of every run, the kit each time it changed, play hour by hour, the crew's trips, the save now (kit, stash by tier and quality, stills, upgrades, blueprints, crew, loot filter) and the whole journal as a timeline.
  - For any save file (a friend's, say): `godot --headless --path . -- --dump-career=<path to the save .json> --out=<folder>`. It reads the journal beside the save if there is one and changes nothing.
  - A save from before v0.7.2 has no history: its log shows what it holds now, with what it had already done listed as "before the journal". Importing a save brings its journal along.
- **A stronger loot filter (auto-salvage).** A **LOOT** button in the Smokehouse's tab row opens it (it lives in the Loadout tab, at the bottom of the slot list). New:
  - quick picks: **NO JUNK** (salvage Junk and Scavenged), **NO LOW TIERS** (also anything below the lowest tier you wear), **UPGRADES** (keep only what beats what you wear);
  - keep these **qualities** and these **slots** (salvage every tank mod, say), on top of tiers and lanes;
  - **ONLY KEEP UPGRADES**: a part is kept only if its tier (then quality) beats the part you wear in that slot (a tank mod: your weakest fitted one);
  - always keep **behaviors** (*), as well as sets, Malevolent and keystones;
  - **SALVAGE THOSE N NOW** cleans the stash by the filter (press twice), never touching what you or the crew wear, locked parts, saved-loadout parts or keystones;
  - the result screen points at it when a run brings home a pile of parts with the filter off. It sorts the crew's salvage too.
- **Crew parts show their cat.** A part a cat wears is marked with that cat's own picture (its coat), and its tip names the cat and says it can't be scrapped. They already couldn't be by any route (one at a time, SCRAP SHOWN, SCRAP JUNK, the loot filter); the part's details now say so.
- **The Windows download is a debug build**, so its log catches every script error too. That costs about 10% more processor time (measured: the same run took 5-15% longer), which can slow a weaker computer a little; the main menu and Settings say so. Run from Godot nothing changes.
- v0.7.2 has its own save folder and imports a v0.7.1 save from the main menu (shown while it has no progress). With no v0.7.1 save it offers v0.7.0, then older ones.

## What came in v0.7.1 (a debug log)

The game now writes down what happens while you play, so a session can be sent in and read afterwards.

- **Where:** every session writes one text file, `mmm_<date>_<time>_v0.7.1.log`, to a **logs** folder next to the game: beside the .exe in the Windows build, in the project folder when you run it from Godot. If that folder can't be written to (the game sits somewhere read-only), it goes to the save folder's `logs` instead. The newest 30 are kept. **Settings > OPEN LOG FOLDER** opens it; the path of today's file is shown under it.
- **Sending a run:** the result screen has **COPY RUN LOG** (and Settings has COPY LAST RUN LOG): it copies just that run's part, ready to paste into a message. Or send the whole file.
- **What's in it:**
  - the header: version, system, graphics card and driver, screen and window, settings, where the save is;
  - loading or importing a save and how long you were away (with the economy when you came back);
  - every hub action: crafting, refining, scrapping, locks, equipping, loadouts, stills and upgrades, the kitchen and smoker, the map, high fives, the crew (hires, kits, trips sent and back with the haul), and every toast;
  - an economy line every 5 minutes in the hub;
  - each run: the destination and your whole kit (every part with tier, quality, lane, affixes and behavior; every tank's numbers; the threat the kit should hold), then a snapshot every 10 seconds (threat, kills, mutants up, health and armor, heat, fuel, how much of the time you fired, damage done, frame rate), then each threat level, mutator, hit taken (by what, and what it cost), overheat, empty tank, elite kill, gear drop and frame hitch, and at the end how it went (firing/cooling/dry share, overheats, hits by mutant, kills by type, frame rate) and what was banked;
  - every engine and script error and warning, with where it came from.
- **On or off:** Settings > DEBUG LOG (on by default). Every line is written to disk as it happens, so a crash keeps everything before it.
- Run from Godot, script errors are logged in full with their backtraces. A Windows build (an exported release) still logs engine errors with the script line that caused them, but Godot leaves out plain script errors (like using something that's null) in release builds.
- v0.7.1 has its own save folder and imports a v0.7.0 save from the main menu (shown while it has no progress). With no v0.7.0 save it offers v0.6.10, then older ones.

## What came in v0.7.0 (the cat crew)

Cats you hire off the counter fight for you while you do something else, even with the game closed.

- **Hire up to three cats.** The cat counter has a **HIRE** button under HIGH FIVE: it takes the cat on the counter onto your crew for 300 Energy Sprinkles (the second costs 2,000, the third 8,000). Each gets a name, and its coat is its knack on expeditions: long-haired +25% meat; short-haired, glowing and mutant +50% Scrap Metal, Chemicals or Mutant Bits; hairless twice the ingredients; calico rare ingredients (1 in 4); tuxedo set pieces twice as often; radiant Mutagen from elites from threat 10 (not 15), twice as often. **LET GO** frees a spot (twice to confirm); its parts stay in your stash.
- **Give them loadouts.** The new **CREW** tab shows the three spots, the selected cat's kit and the expedition planner. Click a slot to pick its part from the parts nobody wears, best first; each one's tooltip says what it does to the threat the cat can hold. Tanks take any fuel you've built (fuel comes from your stills, so everyone can load the same one) and a tank mod. **BEST FREE PARTS** fills every slot where a free part beats what the cat has; **TAKE ALL OFF** empties it. A slot with nothing in it fights bare-pawed, about like a starter part.
- **One fighter per part.** A part (or tank mod) is worn by you or by one cat, never two. Parts a cat wears are marked with a cat in every part list (and **ON THE CREW** in the stash's show filter), and can't be scrapped. Equipping one yourself takes it off a cat that's home. A cat out on an expedition keeps its parts until it's back: nobody can equip, refine or scrap them, and a saved loadout skips them.
- **Timed expeditions.** Pick a destination you've opened, a threat (no deeper than you've been yourself; **SAFE** picks the highest with 85% odds) and **15 minutes, 1, 4 or 8 hours**, then **SEND**. The planner shows the threat the kit holds there, the odds of a clean trip and about how much it'll bring back. Trips run in real time, offline too. When one ends the haul is banked (raw meat to the kitchen, materials, ingredients, Mutagen, and salvage through your loot filter), the Smokehouse toasts it and the CREW tab shows the report. A trip that goes wrong brings back 20–60% of the haul and the cat rests for a quarter of the trip (10 minutes at least); its parts always come home. **RECALL** brings a cat home early with what it has so far. A crew trip doesn't touch your own stats, best threat or smoker.
- **How far a kit holds** comes from the balance lab, not a guess: the kit's power is its peak DPS times how long it can fire before overheating (the shroud), its fuel supply against its flow (stills, mounts, tank mods), its fuel mix (a second fuel for armor and shields) and its reach (the nozzle's range), fitted on 29 lab kits to within 0.4 threat levels (BALANCE_REPORT.md, section 0c). The odds are even at that threat and about 90% two levels under; an easier fight also goes faster. A cat kills about 12 mutants a minute on an even 15-minute trip, less a minute on longer ones (×0.85 an hour, ×0.65 for 4 hours, ×0.5 for 8): a 1-hour trip is roughly one of your own runs' haul early on, a fraction of it later.
- v0.7.0 has its own save folder and imports a v0.6.10 save from the main menu (shown while it has no progress). With no v0.6.10 save it offers v0.6.9, then older ones.

## What came in v0.6.10 (playtest notes: sets, heat, cats, Tab)

- **Sets roll in any slot.** Every set now has a piece for all seven gun slots (45 new pieces, 105 in all), and set pieces drop, and can be crafted, in any of them. The 2, 3 and 4-piece bonuses are unchanged: wear any two, three or four pieces of a set, in whichever slots suit your build, and keep your best lane parts in the rest. A reputation reward that gave a set's blueprints gives the new pieces' too (also for older saves). Tank mods aren't set pieces.
- **Heat you have to manage.** Heat now builds on a curve of the gun's flow and harder, so every gun has to ease off the trigger: a typical kit overheats after **about 5–8 s of solid fire at any tier** (v0.6.9: 52 s for the starter gun, 12–17 s in the early game), hot fuels (Hooch, Thermite, Fryer Oil) after about 3 s, an Insulated shroud after about 10–13 s, and the starter gun after about 13 s. Cooling from full still takes about 3 s (9 s with Insulated). Overheating works as before: at 80% the gun hisses and loses 30% flow, at 100% it burns your armor and then you. The numbers are `Balance.HEAT_GAIN`, `HEAT_FLOW_REF` and `HEAT_FLOW_EXP`; `HEAT_GAIN = 1, HEAT_FLOW_EXP = 0` is the old heat.
- **A cat for every resource**, the rarer ones a little less common:
  | Cat | Brings | Share |
  |---|---|---|
  | Long-haired | Energy Sprinkles | 26% |
  | Short-haired | Scrap Metal (1–2) | 16% |
  | Glowing (new) | Chemicals (1–2) | 14% |
  | Mutant | Mutant Bits (1–2) | 14% |
  | Hairless | a common ingredient | 14% |
  | Calico (new) | a rare ingredient | 7% |
  | Tuxedo (new) | Blueprint Shards (1–2) | 5% |
  | Radiant (new) | Mutagen (1) | 4% |

  The counter says what the front cat brings, and the queue's tooltips name each cat. The Laser Pointer lure now brings all three material cats and the Glowing Fish both ingredient cats. The new cats are recoloured placeholders (ART_GUIDE.md has prompts for real ones).
- **Tab closes the flamethrower sheet.** Tab is also Godot's "move to the next control" key, so once any tab or button had focus, Tab moved the focus instead of opening or closing the sheet. The sheet's key is now handled before that, in the Smokehouse and in runs (but not while you type a loadout name).
- v0.6.10 has its own save folder and imports a v0.6.9 save from the main menu (shown while it has no progress). With no v0.6.9 save it offers v0.6.8, then older ones.

## What came in v0.6.9 (fire that fills the cone)

Damage has always landed in a cone (its width and range are the gun's CONE and RANGE), but the live fire drew one jet whatever the cone, so wide nozzles looked far narrower than they hit. v0.6.9 makes the fire fit the cone better and keeps the fluid look. **Looks only:** damage, the cone and every number are unchanged.

- **Wide nozzles fire several tongues.** A cone of 30° or more fires 2 to 5 tongues of fire fanned across it (about one per 20°: a T1 Fan 3, a T4 Fan 4, a T4 Bloom 5). Each is fed at the nozzle for the first fifth of the range, then only steers the air along its lane for a while, so the tongues part, curl and break up like the old jet and the fluid fills in between them. A fuel's own spread makes its tongues thinner (Thermite) or fatter (Napalm).
- **How much better:** measured with the new cone probe, the solid flame now covers about half of a wide cone instead of a tenth or so:
  | Nozzle, fuel | v0.6.8 | v0.6.9 |
  |---|---|---|
  | Fan T4 (72°), Lard | 12% | 55% |
  | Bloom T4 (99°), Lard | 9% | 66% |
  | Fan T4, Thermite | 5% | 47% |
  | Fan T4, Rocket Hooch | 6% | 45% |
  | Fan T2 (66°), Napalm | 20% | 52% |
  | Bloom T1 (86°), Lard | 13% | 58% |

  and it reaches 100–110% of the range (wide cones used to stop at about 60–90%), with under a tenth of the solid flame outside the cone.
- **Flames die off past the range.** Heat cools fast once it passes the gun's range, so faint fire no longer drifts a third past where damage stops (burning Napalm, Lard and Fryer Oil can still land a little past it).
- **Narrow cones** (the starter bell, Lances, anything under 30°) keep the single jet; only the cut-off past the range is new for them. Backdraft Ring is unchanged. The Gatling Drum on a wide nozzle gives the tongues to its tanks in turn, so each fuel shows its own colours.
- The settings are in `scripts/run/fire_sim.gd` (`TONGUE_*`, `FEED_FRAC`, `STEER_*`, `REACH_*`), and `FireSim.tongues_on = false` brings back the v0.6.8 fire. `dev/fire_cone_probe.tscn` measures any nozzle and fuel against its cone.
- v0.6.9 had its own save folder and imported a v0.6.8 save.

## What came in v0.6.8 (part lists you can read)

Every list of parts (the Loadout tab's equipped slots and stash, the Workbench's Refine list) uses a new two-line row, so names aren't cut off any more. Nothing about balance changed.

- **The name stands alone on the first line**, without the quality word, in a smaller font (16 instead of 20). Every part name in the game fits its row, markers and all; a test checks all 186.
- **Colour means tier now:** T1 white, T2 green, T3 purple, T4 gold, and every set piece a greenish teal (starter T0 parts are grey). The same colours are used for the part's header, the Flamethrower status sheet, crafting and upgrade toasts, and the SALVAGE banner in runs. (Set bonus lines keep each set's own colour.)
- **The second line** gives the quality, in its colour as before (Junk grey, Scavenged cream, Tuned green, Mutated purple, Malevolent red), then the lane, the set and lane, KEYSTONE or STARTER.
- **Tier pips:** four small pips at the bottom right, as many green as the tier.
- **Markers instead of text tags**, at the top right where nothing can push them off: • equipped, * a behavior, a crate for a part in a saved loadout, a padlock for a locked part. Hovering a row spells it all out, with the full name.
- v0.6.8 had its own save folder and imported a v0.6.7 save.

## What came in v0.6.7 (locks, stash filters, a loot filter)

All of it is on the **Loadout** tab. Nothing about balance changed.

- **Lock a part.** Every part's panel has a **LOCK** button next to EQUIP. A locked part can't be scrapped, broken down or mass-scrapped until you unlock it; you can still wear, refine and re-forge it. The stash marks it **[LOCK]**. (Parts in a saved loadout were already protected, **[SAVED]**.)
- **Stash filters.** Four drop-downs over the stash list:
  - **Show:** all parts, **unequipped**, equipped, locked, or **fails loot filter** (what your loot filter would scrap);
  - **Slot** (or set pieces);
  - **Tier:** one tier, or **T2 & below** / **T3 & below**;
  - **Lane:** one lane (the list follows the slot you picked).
- **SCRAP SHOWN (n)** scraps everything the list shows (set pieces break down for shards), with one exception list: never equipped parts, locked parts, parts in a saved loadout or keystones; the count only includes what will really go. Press it once to arm it (**CONFIRM: SCRAP n**, 5 seconds), again to scrap; changing a filter disarms it. So *Unequipped + T1* scraps every spare T1 part, *Unequipped + Nozzle + Fan* every spare Fan nozzle. **SCRAP JUNK** still scraps the plain Junk and Scavenged parts, and now skips locked ones too.
- **The loot filter** (the **LOOT FILTER** entry under LOADOUTS, off by default) decides which salvage comes home as a part:
  - **keep these tiers:** T1 to T4 toggles;
  - **keep these lanes:** pick lanes per slot; a slot with none picked keeps every lane, so you can filter nozzles only, say;
  - tier and lane both have to pass. **Always keep set pieces** and **always keep Malevolent** are on by default, and keystones are always kept.
  - What it doesn't keep is scrapped on the way home: you still get its materials (or shards for a set piece) and Mutagen, it still teaches its lane and fills the Library. During a run it shows as **FILTERED: name** instead of SALVAGE, and the result screen lists it under LOOT FILTER with what it gave. A death loses salvage as always.
  - It only sorts new salvage. To clear what's already in the stash, show **FAILS LOOT FILTER** and press SCRAP SHOWN; the panel says how many stash parts that would be.
- v0.6.7 had its own save folder and imported a v0.6.6 save.

## What came in v0.6.6 (smoking between runs)

Sauced meat no longer waits for a fight. **The smoker keeps smoking between runs, and while the game is closed, at half the in-run speed:** a full batch takes 3:00 in the Smokehouse, against 90 s of survival in a run (`Balance.SMOKER_IDLE_RATE = 0.5`).

- **It loads itself.** When the smoker is empty it fills from the sauced meat, the cuts worth most to its target faction first (the same rule as the start of a run). A done batch goes onto the counter, which sells it as usual, and the next one loads. A batch is a batch: a small one takes the same 3:00 as a full one, and a bigger smoker smokes more cuts in that time.
- **It doesn't top itself up mid-batch.** New sauced meat waits for the next batch. Press **LOAD SMOKER** to add it now: the smoked share of the batch goes onto the counter first and the new load starts raw, so nothing borrows a head start.
- **UNLOAD SMOKER pauses it.** The smoked share goes onto the counter, the rest back to the sauced meat, and the smoker stays off until you load it again. A run still loads it, as a run always loaded an empty smoker.
- **Runs.** Starting a run puts what smoked in the Smokehouse safely onto the counter and tops the smoker up for a fresh batch, which the run smokes at full speed (the hub doesn't smoke during a run). Die and only that batch comes out overcooked; what smoked before the run is safe.
- **Offline.** Closing the game doesn't stop it: catch-up runs through as many batches as the time allows, and the Smokehouse says how many cuts smoked while you were away. Time between runs doesn't stack with a run's own smoking.
- **Where to see it.** The kitchen's MEAT panel and the Food Truck panel show a live bar (`SMOKING: 33% · BATCH DONE IN 02:00`), or why it isn't smoking (empty, or paused). The truck's label in the yard shows the percentage. A toast says when a batch is done.
- **Economy.** This turns sauced meat into sales sooner; it doesn't add meat. The counter's speed is still the cap on what sells (one cut every 10 s at level 0). The career bot's numbers in BALANCE_REPORT.md were not rerun for this (in v0.6.4 careers the smoker was rarely the bottleneck); `SMOKER_IDLE_RATE = 0` switches it off for a comparison.
- v0.6.6 had its own save folder and imported a v0.6.5 save.

## What came in v0.6.5 (the flamethrower's look)

The pig's rig was redesigned from mock-ups and references to real, film and game flamethrowers (the M2 "wand", the *Aliens* M240, Fallout's Flamer). It changes **looks only**: no stat, the muzzle and the flame all stay where they were.

- **The pack rides high on the back, and the frame matches your tanks.** The frame art is picked by how many tanks you carry (strap, 2-bay, 3-bay), and each tank sits in a bay. Before, it came from the chassis lane, so 2 tanks could hang in a 3-bay frame and 3 tanks overflow a 2-bay one. A 4th tank (Rack at T4) steps on past the 3-bay frame until it gets its own art.
- **The hose comes over the shoulder.** A thick ribbed hose, in the Line part's colour, leaves the loaded tank's top, goes over the back of the shoulder, down its front and tucks under the arm into the gun's fuel port. It no longer disappears into the arm or crosses the face, and it jumps to the new tank when you swap.
- **The gun has a body.** A receiver housing sits just past the cuff, with a pressure gauge on the back. The pump hangs under it on braces and the filter sits on top. The barrel runs to the nozzle with the shroud as its jacket, and the igniter is a pilot burner under the nozzle's mouth (it used to sit halfway down a bare pole). The gun and hands move with the arm's firing recoil.
- **Placeholder art:** the receiver, barrel, braces and gauge were drawn for this build. ART_GUIDE.md has their sizes, anchor points and prompts for the real ones (per-tier receivers would make upgrades show).
- v0.6.5 had its own save folder and imported a v0.6.4 save. The mock-ups that led here are on the *Flamethrower Rig Layouts* design canvas.

## What came in v0.6.4 (the Rust Flats climb)

- **Rust Flats salvage leans Molten.** Parts found there (drops, elite drops and set pieces) roll the **Molten** affix three times as often: about 30% of parts instead of 12%. The map panel shows it as **SALVAGE LEANS: MOLTEN x3**. Crafting and Workbench upgrades don't lean, wherever the truck is parked.
- **Why:** the Rust Flats climb was about 2.5 hours behind the Outskirts to threat 22. With the same gear the map is no harder (Foundry Furnace there and Grease Bomber on the Outskirts reach the same threat at every quality). The gap was Molten: Foundry Furnace burns through the Rust Flats' fast-growing armor with Molten on every part, and a climbing kit rolls it on about one part in ten. With the lean, four of six Thermite careers reached threat 22 in 4.6–6.3 hours (Lard on the Outskirts: 5.0–5.5 h; Thermite without the lean: 6.8–8.8 h). BALANCE_REPORT.md section 0b has the numbers.
- **Unchanged on purpose:** map difficulty, every build number (lanes, sets, keystones, fuels), the endgame, crafting, and the Malevolent drop gates (elites from past threat 19, other salvage from past 21).
- **Playing it:** on the Rust Flats, keep found parts with Molten and raise their quality. Molten only helps Thermite, so it's a wasted affix for other fuels.
- **The balance lab** (tools only): the career bot now follows each strategy's endgame build and wears a better part it has grown, careers write their kits out, and `builds.py kits` replays them (BALANCE_LAB.md section 8).
- v0.6.4 had its own save folder and imported a v0.6.3 save.

## What came in v0.6.3 (screen size)

- **The game fills big screens.** Everything is still laid out at 1280 x 720 and scales to fill the window, keeping 16:9 (black bars on other shapes). Text is redrawn at full resolution, so it stays sharp at any size.
- **Fullscreen with F11 or Alt+Enter**, anywhere in the game, or with **FULLSCREEN** in Settings. On a 2560 x 1440 screen that is exactly twice the original size, so every art pixel is a crisp 2 x 2 block.
- **WINDOW SIZE in Settings** for windowed play: 1280 x 720, 1600 x 900, 1920 x 1080, 2560 x 1440, 3200 x 1800 or 3840 x 2160, whichever fit your screen. Whole multiples of 1280 x 720 (2560 x 1440, 3840 x 2160) give the sharpest pixels. You can also drag the window's edges or maximize it; the game scales with it.
- **The first launch opens as big as fits** (1920 x 1080 on a 2560 x 1440 screen, leaving room for the taskbar and title bar) instead of 1280 x 720. Your choice is kept in `settings.cfg`.
- **Running from the Godot editor:** Godot 4.4 and later can run the game inside the editor's Game tab, and then the editor decides its size. Use **F11**, turn embedding off in the Game tab's menu, or play the exported game for a real window.
- v0.6.3 had its own save folder and imported a v0.6.2 save. Gameplay and balance were v0.6.2's, unchanged.

## What came in v0.6.2 (bug fixes)

v0.6.2 has its own save folder and imports a v0.6.1 save from the main menu (shown while it has no progress), so `v0.6.1_rust_flats` and its save are untouched. The balance is v0.6.1's: no tuning numbers changed.

**Saves**
- **Reroll prices no longer climb after a restart.** Every save and load pushed each rerolled affix to the top rung of the reroll ladder (Shards), because the save file stored the "already rerolled" marks as decimals. Saves with the bad marks are repaired when they load.
- **A damaged save is no longer replaced by a new game.** Saves are written to a temporary file and swapped in, and the previous save is kept as `.bak`. If the save can't be read, it is renamed `.unreadable_<time>`, the backup loads instead, and the main menu says so.
- **Closing the game mid-run now counts as abandoning the run**, as the pause menu says: a death, and the smoker batch overcooks. The main menu tells you. Before, it skipped the penalty.
- **The v0.3 import looked in the wrong folder** (a newer build's save folder). Only the tests used it, but the v0.4 test wrote a fake save there and then put it back.

**Workbench and Loadout**
- **Quality upgrades add a proper affix.** Each upgrade added an affix rolled at Malevolent strength whatever the new quality, and sometimes a second copy of one the part already had. Now it is rolled at the new quality and never repeats.
- **The Loadout tab no longer errors** when the selected tank mount goes away (switching to a one-mount loadout or re-forging the chassis). It falls back to the line slot.

**Runs and the Gauntlet**
- **Abandoning during the "EXTRACTED!" exit no longer counts as a death.** The truck already has you, so the haul is banked.
- **Gauntlet runs start cleanly.** Each start threw 4 script errors, and the Gauntlet banners never showed.
- **The Gauntlet is the same for everyone.** It always uses this week's destination with the heat dial at 0. Before, it used your own dial, and a week rolling over between arming and starting mixed two weeks.
- **Disarming the Gauntlet takes you back to where you were headed.** Before, it left you heading for the Gauntlet's destination even if you hadn't unlocked it. A save headed somewhere locked now loads headed for the Outskirts.
- **The result screen shows what was really banked.** Ingredients and smoker counts were rounded differently from the bank (a death could show 1 ingredient and bank 0).
- **Keystones before Infested can no longer be Malevolent.** From threat 15 they are capped at Mutated, like all other salvage before Infested.
- **Chain lightning is faster in big crowds.** The search for chain targets uses a grid now. It used to cost about 8 ms a firing frame with 240 mutants.
- **Mutant speed jitter and Burning Man's rolls come from the run's seed.** This makes the Gauntlet the same for everyone and keeps the lab's comparisons in step.

**Screens**
- **"FIGHT: SMOKEHOUSE OUTSKIRTS" no longer runs into the cat panel** (a bug since v0.5). The button is a little wider, and long names shrink to fit.
- **Big amounts in the Smokehouse's top bar are shortened**, for example 210177 to 210K and ◆98,765 to ◆98.7K. The exact amounts are in the tooltips. Late-game amounts pushed the row under the FIGHT button.
- **The FPS readout hides under the Flamethrower Status sheet**, where it used to sit on top of the effects column. Its tooltip now says where it is.
- **The map's difficulty-curve line gives the combined rate,** for example "THREAT 0-11: EXTRA x1.19 A LEVEL (HEALTH x1.39 IN ALL)". The v0.6 wording ("toughen 19% faster") read as if 19% were the whole rate.

**Reviewed and kept: elite loot.** Elites drop loot as if the threat were 2 levels higher, so their drops turn Infested (T4 only, can be Malevolent) past threat 19, while other salvage does past threat 21. The map now says so. The v0.6 farm timing was tuned with this. In a typical farm run (ending around threat 22–23), a strict "level 22" gate would cut Malevolent drops to about 40% of v0.6.1's and push the 2-hour farm well out. Changing it would be a retune, not a bug fix.

**Checked and clean:** every Workbench price shown matches the price charged; loadouts, build codes, scrap locks, settings and the menus; imports of v0.6, v0.5 and v0.4 saves; the Pressure Cooker and blueprint order; and no node build-up in long runs. Godot's "ObjectDB instances leaked" lines when quitting a headless test were there in v0.5 too and are harmless.

## What came in v0.6.1

- **Rust Flats health grows ×1.12 a level** (v0.6: ×1.13; armor stays ×1.28). Its home build, Foundry Furnace, was the weakest endgame build at ×0.93 of the median and is now ×0.98. Steeple Marksman, the other Rust Flats build, edges up from ×1.15 to ×1.16, so the strongest ÷ weakest spread is ×1.26 (v0.6: ×1.24). All 15 builds stay within ±16% of the median, and 12 within ±10%.
- **The Rust Flats climb didn't measurably change:** Thermite careers reached threat 22 in 5.7 h on average at ×1.12 and 5.6 h at ×1.13 (three seeds each, same bot). Most of v0.6's Rust Flats lag came from the career bot, which kept set pieces it couldn't re-forge (fixed for the lab, see BALANCE_LAB.md section 8).
- **Import your v0.6 save** from the main menu (shown while this build has no progress). v0.6.1 has its own save folder, so `v0.6_balance` and its save are untouched. Everything else is v0.6, below; BALANCE_REPORT.md section 0 has the v0.6.1 numbers.

## What's new in v0.6

- **FPS counter** (Settings → **SHOW FPS**, on by default): frames per second and frame time, top-right in runs and menus, next to the tabs in the Smokehouse. Green at 55+, amber at 30+, red below (since v0.7.6, measured against a lower frame limit).
- **A ~6 hour career to the top tier of gear**, measured by bots that play whole careers from a fresh save on each map with the build made for it (a full T4 kit and threat 22 in **6.0 hours** on average, 4.2–8.1 h across careers; threat 22 alone in 3.9–7.5 h on every map). From threat 22, about **2.4 hours (1.0–4.3 h)** of farming assembles an optimized kit (every slot Malevolent, about 90% of an ideal kit's power).
- **A difficulty curve.** On v0.5 numbers a T1 kit with two tanks could reach threat ~22, so careers were over in 1.5–2 hours and gear tiers barely mattered. Now mutants toughen **19% faster per level up to threat 11** and **10% faster per level after that**, on top of each map's own growth (the map panel says so). Spawns reach full speed by threat ~12 instead of ~19.
- **Tiers follow the curve:** crafting and salvage open **T2 at threat 6, T3 at 12, T4 at 16** (was 3 / 6 / 9).
- **Infested runs start at threat 22** (was 26): T4-only salvage, a mutator per level, and **the only place Malevolent parts drop**, two quality levels better with every Infested level. Before 22, salvage tops out at Mutated; crafting and quality upgrades can still make Malevolent. Gear drops thin out from threat 6 (×0.88 a level) instead of piling up mid-game.
- **The farm is affordable:** the last quality step (Mutated → Malevolent) costs 40% of what it did.
- **Fifteen distinct endgame builds**, one per set, across all five archetypes, seven fuels, four maps and eight keystones, now land within **×1.24 of each other in power, all within ±15% of the median and 12 of 15 within ±10%** (the first measurement on the new curve was ×13.7). The builds and their loadouts are in BALANCE_REPORT.md section 2; they make good starting points for your own.
- **Maps are fairer to the builds made for them.** Glow Crater was much easier for Ion Gel builds and Sewer Delta much harder for Napalm and Fryer builds, and Rust Flats favoured Thermite Lancers: Glow Crater health now grows ×1.18 a level (was 1.12), Sewer Delta health ×1.20 (was 1.24), Rust Flats armor ×1.28 and health ×1.13 (were 1.24 and 1.12; v0.6.1 puts health back to ×1.12).
- **Retuned lanes, keystones and sets** (full list in the report): Lance range ×1.04 (was ×1.15; reach was still king), Bloom +220% close-range damage, Insulated is no longer a trap (heat cap ×1.6, cooling ×0.9, 1 s delay), Stoker caps at +20%, Fever Grip +1% per 4% heat, Backdraft Ring 390 px, Rad Syrup and Thermite Slurry weaker; Meltdown (Critical Mass at 120 stacks), Tesla, Steeple, Foundry, Glacier and Boiler Room (Pressure Cooker once per 45 s) toned down; Grease Fire, Bandolier, Thrift Shop, Slow Cooker, Moonshine Run, Cocktail Hour, Hellmouth and Deep Fryer stronger. Every set bonus text quotes its new numbers.
- **Fixed: Swamp Napalm's still blueprint.** Sewer Delta offered Fryer Oil's blueprint (threat 12) before Napalm's (threat 4), so a Napalm player got nothing there until they extracted from threat 12. The easiest blueprint now comes first (the bug was in v0.4 and v0.5 too).
- **Import your v0.5 save** from the main menu (shown while this version has no progress). Older saves (v0.4, v0.3) still import too. An imported save keeps its gear; the new tiers and curve apply from your next run.

## What came in v0.5

- **Live fire.** Every flame in a run is a fluid simulation running on the graphics chip, in the game's own (Compatibility) renderer:
  - the jet **splashes off mutants and wraps around them**, and **bends like a hose** when you sweep;
  - hot gas rises, smoke builds up and drifts, and swirls stay alive;
  - **fuel that rains out of the stream pools on the ground and keeps burning** (Napalm gel, Lard fat, Thermite slag, Rad Syrup, Fryer Oil);
  - **burning mutants burn**: flames lick up off their bodies, in the colour of the fuel that's on them;
  - burning pools from effects, Vent Cowl and Pit Boss vents, and explosions all feed fire into the sim.
- **Each fuel behaves differently, not just colours differently:** Rocket Hooch is a clean, see-through, fast-rising burn; Rendered Lard sags and throws off black smoke; Swamp Napalm lobs gel that burns for a long time; Thermite Slurry is a long white-hot jet that drips slag; Ion Gel crackles with arcs; Rad Syrup sinks and drips; Fryer Oil spatters and pops.
- **Tank swaps and the Gatling Drum show each fuel side by side.** The sim remembers which tank's fuel is where, so after a swap the old fuel's fire burns out in its own colours, and the Gatling Drum fires a braided stream of every mounted fuel.
- **Lanes and keystones shape the fire:** the jet's reach and spread follow the gun's range and cone (Lance, Fan, Bloom and so on), and **Backdraft Ring** throws a spinning burst of flame spokes all round the pig.
- **Health bars and stack counts are drawn above the fire**, so burning mutants stay readable. The pig is solid to the fire too, so smoke flows round him instead of covering him.
- **FIRE EFFECTS setting** (Settings): **LIVE HIGH** (default; 2 x 2 pixel fire), **LIVE LOW** (chunkier 4 x 4 pixel fire, about a quarter of the work, for slower graphics chips) or **CLASSIC** (the old particle flame). If LIVE HIGH can't hold 48 fps after a few seconds of firing, the game drops to LIVE LOW once, says so, and remembers it.
- **Fire looks are content.** Each fuel file has a **Fire look** group (palette, smoke, liquid, speed, spread, swirl, rise, cooling, drips, pops, crackle). A new fuel with only a **Color** still gets a proper flame built from it. See **CONTENT_GUIDE.md**.
- **Import your v0.4 save** from the main menu (shown while this version has no progress). It loads as it is. If there's no v0.4 save, a v0.3 save can be imported instead, as in v0.4.

The fire is purely visual: damage, burn stacks and pools still come from the cone and the effects exactly as in v0.4, so balance is unchanged.

The fire was chosen from the **fire compare** test project (`fire_compare` next to this folder), which shows a baked-flipbook approach and this live sim side by side.

## What came in v0.4

The core loop is v0.3's: coat the horde in burn stacks, survive the extraction countdown, and run the meat business that pays for everything. v0.4 changed how you build the gun and what you do once it's built.

Art: the HD post-apocalyptic art pack, fitted to the game by `tools/art_pipeline/fit_art.py`. The few new v0.4 sprites are placeholders (see **ART_GUIDE.md**).

**Balance:** the headless balance lab plays seeded runs with bots and long careers with long-play bots. **BALANCE_REPORT.md** has the latest results, **BALANCE_LAB.md** the method.

### The v0.4 changes

- **Archetype lanes replace the linear part ladder.** Every slot (the seven gun parts plus the tank mod) has **three lanes**, each with a benefit and a drawback. Every lane comes at **tiers T1–T4**: the tier sets the baseline numbers, the lane bends them. 24 lanes in all, for example:
  - Fuel line: **Gusher** (flow ×1.35, hotter, empties sooner), **Capillary** (less flow, each drop meaner), **Spool-Up** (flow ramps while you hold the trigger).
  - Nozzle: **Lance** (long reach, narrow), **Fan** (wide), **Bloom** (very wide, big close-range bonus, short).
  - Chassis: **Rack** (+1 mount), **Saddle Tank** (one big tank), **Carousel** (near-instant swaps with a damage rush).

  **Quality multiplies the benefit only**, never the drawback, so a Malevolent part has a stronger upside, not a smaller downside.
- **Lane blueprints.** Every new game knows one lane per slot. You learn the rest by **scrapping a part of that lane**; salvage drops all of them. The Workbench crafts any lane you know at any tier your best threat allows (v0.6: T2 at threat 6, T3 at 12, T4 at 16). **Re-forge** turns a part into another lane of its slot, keeping tier, quality, affixes and behavior.
- **Keystones:** eight rare T4 parts (drops from threat 15, never crafted) that each break one rule at a hard cost. Examples: Blood Line keeps firing on an empty tank by spending your armor and HP; Gatling Drum fires every mounted tank at once; Flashpoint makes a stack's whole burn land instantly.
- **Sets: three per build, 15 in all.** The five builds (Brawler, Lancer, Furnace, Miser, Juggler) each have three sets; the ten new ones have 4-piece rules like Deep Fryer's *Battered*, Meltdown's *Critical Mass*, Boiler Room's *Pressure Cooker* and Bandolier's *Quick Draw*. Set pieces roll a random lane of their slot and scale with the tier they dropped at.
- **Two new fuels.** **Rad Syrup** (Glow Crater, threat 12): its stacks get stronger the longer they burn. **Fryer Oil** (Sewer Delta, threat 12): its kills drop cuts already fried, which skip the smoker and sell for more.
- **Perfecting parts: a per-affix reroll ladder** (Workbench → REFINE). You reroll **one affix at a time**; the others stay.
  - The first affix you touch costs Energy Sprinkles; the second adds materials; the third adds Blueprint Shards.
  - Each try on the same affix costs 30% more, capped at twice the first price.
  - **Optimize** raises an affix 10% of its range toward the top, paid in the slot's material.
  - **Recalibrate** copies the best roll your **Library** has seen for that slot (scrapping records every affix), for twice the reroll price.
  - **Mutate** rerolls or adds a behavior on Mutated and Malevolent parts, paid with **Mutagen**, a new rare resource from elites past threat 15 and from scrapping Mutated (1) and Malevolent (5) parts.
- **The endgame.**
  - **Infested runs:** past threat 21 (v0.6; was 25), salvage is T4 only, and every level adds a **mutator** (Armored Season, Heat Wave, Swarm, Elite Pack, Static Front) along with better quality and more Mutagen. The HUD lists them.
  - **Targeted loot:** each destination features one slot a day (4× drops). For 60 Shards you can pick it yourself.
  - **The weekly Gauntlet** (Map → WEEKLY GAUNTLET): the same seed, destination and three mutators for everyone that week. It starts at threat 20, and the score is the deepest threat, ties broken by time. There's a local board, overall and per fuel; each entry keeps its build code.
- **Loadouts** (Loadout tab → LOADOUTS):
  - unlimited, named, with a note each;
  - save, put on, overwrite, rename, clone, reorder and delete;
  - parts in a saved loadout can't be scrapped;
  - a missing part is flagged;
  - **build codes** (`MMM4:…`) copy a loadout as text, and importing one shows it as a **wishlist** of what you own and what you still need to farm;
  - the Map tab can put a saved loadout on before a run.
- **Up to four tank mounts** (key **4** picks the fourth).
- **Import your v0.3 save** from the main menu (shown when this version has no progress yet). Old parts become their nearest lane part with quality and affixes kept, and you learn the lanes they belong to. The v0.3 save itself is only read.

**Balance in v0.4** (superseded by v0.6's pass, see BALANCE_REPORT_v04.md): lanes within ±1.7 threat levels of a reference kit, keystones −0.9 to +2.2, and gear drops tapering off past threat 18.

**Adding content:** lanes, keystones, fuels, mutators, effects and sets are all resource files you edit in the Inspector. See **CONTENT_GUIDE.md**; **CONTENT_CATALOG.md** lists everything in the game.
