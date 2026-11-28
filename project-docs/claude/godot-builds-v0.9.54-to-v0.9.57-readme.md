# Malevolent Meat Master: v0.9.54 to v0.9.57

Four builds, each released on GitHub with a Windows build (branches `versions/v0.9.54` to `versions/v0.9.57`).

## v0.9.54: behaviors on exotics

- Exotic parts can be given a behavior at Refine > BEHAVIOR (`can_mutate` no longer excludes them).

## v0.9.55: a stash you can search

- The Loadout tab's stash list filters by tier or quality (one or a range: T5, T4 & UP, TUNED & UP, ...), slot or lane, one more test from a list (a behavior, an affix, a set, tempered, marked, in a saved loadout, an order wants it, beats what you wear, a spare, found not crafted) and words typed into FIND. It sorts by slot, strongest, newest, most tempered or most affixes. CLEAR resets them.
- The 8-Ball's CRAFT FOR THE ORDER rolls an order's behavior onto the keystone or the exotic first.

## v0.9.56: show more

**A bigger window shows more.** The game was drawn at 1280 x 720 and stretched. Now the screen the game lays out is the window's pixels divided by UI SIZE (Settings: 50% to 200% in quarters), never smaller than 1280 x 720.

- Smokehouse: lists and panels get taller and wider; the header's right end, GUIDE, MENU and the cat counter keep to the right edge.
- Fights: the view opens to the right and upward; the HUD keeps to the screen's edges.
- Menus sit in the middle; the guide grows.
- Not done: the yard and the map do not show more themselves (the panel beside them does); the sky above the backdrop is one flat colour; the Showroom shows wider ads, not more per row.

**Loot filters are their rules, and nothing else** (as in Last Epoch).

- No mandatory keeps, no switches, no quick picks, no "the rest" setting. The first rule a part matches decides; a part no rule matches is kept.
- A filter that should scrap what is left ends with a rule with no conditions: SCRAP: ANYTHING.
- New rules are added at the bottom. A rule under one that takes everything is marked NEVER REACHED until moved up.
- Older saves: the old switches, the always-kept parts (keystones, exotics, T5) and the old "rest" setting are written out as rules, so a filter behaves as it did.
- LOOT FILTER FOR THIS BUILD (Showroom) makes a named filter "FOR <build>" and puts your runs and the 8-Ball's on it.
- Blue and Crimson cats no longer pay Blueprint Shards (a currency gone since v0.9.26): rare ingredients and exotic materials instead. The Shards goal is off ADD AN INSTRUCTION.

## v0.9.57: the clear-out

The check for things built around older versions, then a bug check.

### Leftovers fixed

- Blueprint Shards, Mutagen and Flux wording: scrap totals ("N SHARDS", "N MUTAGEN" now favor and Chemicals), old-Shards costs, the Kitchen's CONTRACTS tip, the Map's INFESTED note, an order's missing-behavior line.
- "Mutation" for a part behavior: the workbench notice, order text, the 8-Ball's craft plan, the Showroom tooltip, the Refine hint.
- Old cat coat names in the guide, the Production tab and a prestige perk.
- Cats wearing parts (gone since v0.9.29) in tooltips, the 8-BALL tab and the guide.
- Guide lines about Shards costs; the stash filters described as they are.
- Unused constants removed (`CAT_SHARDS_MIN/MAX`, `CAT_MUTAGEN`).

### Bugs fixed

- A wide window slowed fights: mutants spawned past the wider field's edge and walked all of it (about a minute to arrive on a 3440-wide screen, against twenty seconds). They now run in from the edge at 700 px/s (`Balance.RUN_IN_SPEED`, `Enemy.run_in`) and walk from where a 1280 screen's field starts.
- A resize notice could carry an older size (`Settings._say_screen` reads it when it goes out).
- A place with no backdrop kept the narrow field on a big screen.
- Freed menu panels were still told about resizes (engine errors).

### Checked

- About 31,000 random button presses across every tab and panel: no script errors; state stayed consistent; the save loaded back the same.
- A fight on the auto-pilot while the screen changed between six sizes: no errors.
- All 131 effect mechanics are read by the fight; every prestige perk and crew knack is read.
- Full test suite: passes (known: `v0711` nozzle check; `v066` and `v074` fail only when run in parallel).

### Open, for a decision

- **About 25 effect mechanics no item grants** since the sets, keystones and exotics were rebuilt (v0.9.38 to v0.9.41): shatter (as a mechanic; the Freezer set has its own), primer, vent threshold, pool floor, Blood Line, ring radius, Afterburner, kill refill, battered range, hit vent, Burning Man, elite bonus, Deadeye, hot bonus, Leftovers, Swap Mix, Molotov Mix, inactive regen, fixated (set), Anvil, blood mult, mix bonus, Hit Burst, Dregs, slowed bonus. Their code is still in the fight. Choices: cut them, or bring some back as items.
- Dead branches for parts worn by cats (`crew_of` always empty) and the Shards and Mutagen header icons remain; old saves still convert through the old names.
- The FPS counter, when on, sits over the cat counter's COMING row.
- Fuel icons for the fight HUD: waiting on the art sheet.
