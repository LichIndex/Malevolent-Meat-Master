## What's new in v0.9.90 (the road to a finished build)

The first of the two releases the Career Progression Survey asked for: what was broken, and the start. Eight
test careers on v0.9.89, left alone from a fresh save, had four hours where nothing happened, and seven of the
eight built their build's exotic and never wore it. The same eight were flown again on this build; the table is
below. The second release is the pace: tier 5's gate, tempering, the amounts and favor, with every number
brought back for a yes first.

The decisions are in the project: `claude/design-decisions-v0989-career-progression-survey`. The careers:
`claude/careers-report-v0989` and its addendum.

### The start (B1 to B5)

- **The first two armors, then MY BUILD's first tier (B1).** While tier 1 set pieces or plain parts of MY BUILD
  wait on Sprinkles alone (their materials and blueprint are in hand), the hands pay for them first, out of THE
  HANDS KEEP too. So does the still for the build's fuel, once its blueprint is in. The third and fourth armor,
  the reserve and the Overseer come after. It was: four armors (◆3,750), then the ◆5,000 reserve, then the
  Overseer every four seconds. At hour 2 of the old careers no kit had changed.
- **No work on a part the build will replace (B2).** With a build marked MINE, IMPROVE AND SWAP raises only what
  is the build's: its set pieces, its keystone, its exotic, and a plain part holding a slot until that slot's
  piece is built (a stand-in, which gets its tier and quality and nothing else). The starter kit gets nothing.
  The plan no longer raises a plain part beside the set piece that wears its slot: six plain parts used to be
  taken to tier 5 next to the five set pieces. IMPROVE IN PLACE, which never changes a part, works as before.
- **A plain part in the keystone's slot (B3).** The plan builds a tier 1 part of the build's lane for the
  keystone's slot and wears it until the keystone is built. The slot kept its starter part, and the keystone
  asks for boss kills.
- **The Shoggoth remembers by build (B4).** A build is its fuels, its sets (two pieces on or more) and its
  keystone. Another set piece, a tier, a mutation or the exotic is the same build, and a build with its keystone
  newly on starts from what the Shoggoth knew of it without. It was the exact kit, so each new piece sent the
  truck back to leaving two levels under the sheet's estimate. A save's old memory is kept under the new keys.
- **Only what a run can reach (B5).** The 8-Ball does not fly for a boss's trophy or Black Ichor while the
  Shoggoth's truck leaves before the first boss, nor for a still blueprint's threat the kit does not hold. It
  flies for the next thing a run can bring, or for Sprinkles, and its line ends WAITING ON and what it put off.
  790 of the 1,027 runs the old careers flew before their first boss kill were for one or the other.

### The exotic and the finish (C2, E1, E2, E4)

- **The exotic's slot (C2).** A Showroom build is five set pieces, a keystone and an exotic, one slot each. The
  hands keep the exotic's slot free of set pieces, hold it with a plain part until the exotic is built, build
  the exotic on the build's own lane, wear it, and raise and temper it with the rest. A set piece an old save
  has in the exotic's slot stays on until the piece for the free slot is built and raised.
- **What finished means (E1).** Five set pieces, the keystone and the exotic, every part at its top tier,
  Malevolent and +10, with as many of the build's fuels loaded as its chassis has tanks. The exotic was an
  extra. A second fuel was asked of every build: 26 of the 36 sit on the one-tank Saddle chassis and name two,
  so they were never finished and the wish list never took over. A one-tank build's plan no longer sends a run
  for its second fuel's still blueprint.
- **When MY BUILD is finished (E2).** A card on the Smokehouse says so, with the hours since it became MY BUILD
  and your best threat. The journal keeps a milestone (`finished_<build>`, kept across trucks). The 8-Ball works
  the next build on the list; with none below it, it flies the finished build for depth at the place where
  your best threat is highest. It farmed where meat paid best.
- **Another build's pieces (E4).** A set piece, keystone or exotic that is not MY BUILD's is left as it is: no
  re-forge, no raise. A second build used to re-forge the first one's pieces to its own lanes. The finished
  kit is kept as a loadout (the order's own while the order is on the list).
- The 8-Ball's line names a piece still to be built: NEXT, BUILD and what it costs. It said "every piece is in"
  with none built, whenever no run could bring anything.

### Left over from v0.9.89 (F1 to F3)

- **Oven Mitts (F1):** a boss carrying COOKED stacks misses one bite in five. It was three. In the lab both
  builds hold 41.6 (they held 47.4, ten levels over the rest).
- **Whole Hog's fourth bonus (F2)** stays: one more of the place's trophy for each boss killed.
- **Boiler Room Hooch (F3)** has the kit the search found, and is sold as **Boiler Room Redline**: "The needle
  belongs in the red." Moonshine Bellows (the pump exotic, REDLINE) for Rocket Throat, Feeding Frenzy on the
  nozzle for Fever Grip on the shroud, Lard beside the Hooch, a Siphon pump, a Catalyst filter. It holds 34.4
  in the lab (29.8 before), 33.0 without its exotic. An order for it now asks for the new kit.

@@CAREERS@@

### Not done

- The second release: tier 5 at threat 22 (C1), tempering spread over the tiers (D1), tier 4, tier 5 and the
  exotic asking real amounts (D2), favor buying materials (D3), and the numbers for the first boss at half an
  hour (A2) and for Chemicals (B6). Each number comes back for a yes before it goes in.
- The New Truck careers (E5), and after them the Showroom's count and its Berries (E3).
- The Showroom's lab figures for the two Oven Mitts builds are the old ones. The score's refit is still owed.

### Under the hood

- `dev/career_lab.tscn`: a career from a fresh save with real runs, the visuals off and the game's own hands.
  It writes a row a run and a line an event. `dev/career_probe.tscn` loads a save a career left and prints
  what the hands see. `tools/careers/` has the launcher and the tables.
- `GameState.build_role` says what a part is to a build (piece, stand-in, or not the build's);
  `build_raise_step` is what the hands do to it next. `first_tier_cash` is the bill the reserve steps aside
  for; it is worked out every 20 seconds of the game's clock at most, since the Overseer asks every four.
- `tools/balance/bal0989.py ks_e`: the new Boiler Room kit without its exotic, six seeds.

### Tests

@@TESTS@@
