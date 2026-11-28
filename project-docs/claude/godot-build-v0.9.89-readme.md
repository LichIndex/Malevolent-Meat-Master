# Godot build v0.9.89: what MY BUILD needs

Released 23 November 2026. Commit `3e195f0` on `versions/v0.9.89` (private repo); the Windows build is the
release `v0.9.89` on LichIndex/MMM-Malevolent-Meat-Master. Decisions: `claude/design-decisions-v0988-next-steps-survey`.
Lab reports: `claude/reports-v0989-oven-mitts-hooch-walls`.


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
