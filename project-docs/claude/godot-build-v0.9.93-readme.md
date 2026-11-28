## What's new in v0.9.93 (paid in Berries)

One number you approved, and a pass over the panels and the guide for what the old mechanics left behind.

### A finished build pays Harry Berries

- **The first time you ever finish a build it pays 15 Harry Berries**, there and then. Once a build, across
  every truck: finishing it again on a later truck pays nothing, a different build pays again.
- The **MY BUILD IS FINISHED** card names them, and the journal's line does.
- **The Emporium opens with your first Berries.** It opened with the first truck sold; a build finished before
  any truck is sold opens it too, at Spicy Level 0. The first New Truck is still the first (its early purse and
  its threat are unchanged), and the Berries cross with the truck's own.
- For scale: the New Truck careers of v0.9.92 paid 2.4 to 5.1 Berries an hour, and a build took 20 hours or
  more to finish. The number is `Balance.FINISH_BERRIES`.

### What the old mechanics left behind

Text that described something the game no longer does. Nothing about play changes.

- **Tempering.** The 8-Ball's TEMPER WORN PARTS switch and the guide said it tempers "the Malevolent T4 and T5
  parts". Since v0.9.91 it tempers any quality, as far as each part's tier holds.
- **Dropped parts.** The guide still had an order "farming parts", "waiting on part luck", a plan step farming
  "parts with the rolls it asks for", a death losing "the run's meat and parts", and a greater roll that comes
  from "drops only" (Refine sets one for Black Ichor). An ad's AFFIXES TO HUNT is AFFIXES IT ASKS FOR, and an
  order that KEEPS IMPROVING no longer "trades up": the hands keep raising its parts.
- **Shards, Mutagen and Flux.** A boss "drops Flux" (it pays favor), a contract "pays Flux", the third reroll
  "adds Shards" (favor), the hard caps listed Shards and Flux, a high five paid "Blueprint Shards", and the
  8-Ball's goals listed them.
- **Cats and parts.** The idle HELP "farms a build for a cat" and the Crew tab's EQUIP BEST buttons were
  described; cats have worn no parts since v0.9.29.
- **Recipes.** A set blueprint lets you build the piece "at your best tier": it is built at tier 1 and raised.
  An exotic's recipe in the guide lacked the trophies and turf material of v0.9.91. A custom build's set count
  read "2, 3 or 4" (it is 2 to 5). FORGE UP had its own entry beside BUILD THE NEXT TIER, which replaced it.
- **What a plain mutant drops.** The resource table said Mutant Bits come from "mutants with only health";
  since v0.9.91 those drop Bits, Scrap or Chemicals at even odds.
- The guide is 265 thousand characters and much of it is written as history ("it was X before"). This pass
  went after what reads as a rule and is not one any more; it did not rewrite the history.

### Tests

- `tests/v0993_test` (36 checks): the 15 Berries, once a build and across a New Truck, the Emporium before a
  truck is sold, the card's line, and the phrases above gone from the guide and the panels. The suite's 131
  tests pass.
- The deep unattended run passed: 25 runs, deepest threat 39, the slowest frame 732 ms, none of a second or
  more. Its first pass caught a broken format string in the guide's exotic recipe (a line of this release),
  fixed before this one.

