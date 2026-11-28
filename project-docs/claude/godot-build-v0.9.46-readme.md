# Malevolent Meat Master v0.9.46: the loot filter as rules (14 Nov 2026)

Released on branch `versions/v0.9.46` (commit `c26c6b1`), Windows build made by Actions (run succeeded). Work branch `work/filter-0946`. First of three rebuilds from the "Filter, Orders and 8-Ball Survey" (55 of 55 answered, submitted; answers in the artifact db at `survey/filters0945`, audit in `filter-orders-8ball-audit-v0945.md`). Orders are to be v0.9.47, the 8-Ball's instructions v0.9.48 (Brian chose three builds, D5).

## The survey's answers

Every recommendation was taken, with two differences in section A: "where it dropped" was left out of the conditions (A2), and temper was added (A3). The answers for B, C and D, which the next two builds work from:

- **B orders:** B1 build-wide wants with a slot able to override; B2 each wanted affix is MUST or NICE; B3 roll level ANY, TOP HALF or TOP QUARTER; B4 one quality floor for the build; B5 can ask for + parts and for a temper level; B6 top tier by itself; B7 each order is STOP WHEN MET or KEEP IMPROVING; B8 orders have a priority and the higher takes the better part; B9 locked and put in the order's loadout, as today; B10 a switch for each kind of work; B11 an optional budget on each order; B12 start from an ad, the custom builder, a saved loadout, "what I wear but better", or one stash part; B13 single-part orders, yes; B14 no alternatives inside an order; B15 the WEAR mark as today; B16 an ORDERS page inside the 8-Ball's own tab; B17 the card shows what is missing by slot, where it drops or how it is made, and what it has spent.
- **C instructions:** C1 planned goals plus a FARM instruction; C2 FARM sets map, start threat, truck call, loadout, fuels, feast, loot filter, pick and budget; C3 any goal can carry the same settings; C4 addable goals: build, reputation, open a map, best threat, every exotic, Sprinkles, materials, favor, a still, an exotic material, one exotic, an exotic blueprint, contracts, a part hunt, a named keystone; C5 IN TURN or TOP FIRST for the list, and a weight on a goal; C6 "only when" conditions: Sprinkles or a material above or below an amount, another instruction finished, kit power, stash size; C7 start threat on each instruction (HIGH, COMFORT or a number); C8 the global truck call with an override; C9 an instruction names a loadout or AUTO; C10 AUTO loads the best fuels for the map's theme; C11 the failure numbers become settings; C12 stops: next run, n runs, stash size, any instruction finished, minutes, a notable drop; C13 a standing fallback instruction; C14 one crew list with cats able to be pinned; C15 saved programs; C16 a "why this run" line, a preview of the next five runs, the log tagged by instruction; C17 an 8-BALL tab holding instructions, orders and loot filters.
- **D shared:** D1 one set of conditions for filter rules, the stash search, an order's slot and a part hunt; D2 dropdowns and chips only; D3 copy and paste as text; D4 convert existing saves; D5 three builds.

## What v0.9.46 changed

- `scripts/data/loot_rules.gd` (new, pure): filters, rules, conditions, `rank` (tier, quality, +, wanted affixes), `decide`, words, copy and paste, ready-made filters.
- `game_state.gd`, the v0.9.46 section: `loot_rules_mine`, `loot_filters_more`, `filter_use` (mine, eb, crew), `loot_decide`, `loot_take` (applies lock, mark and keep-the-best-N, counts hits, logs the rule), `replay_last_loot`, `fails_filter`, `filter_from_ad`, the stash search and views, `set_mark`. `loot_keeps(it, f, source)` still answers; with a panel dict it judges by that panel's rules.
- MY FILTER = the old `loot_filter` switches (they write rules, shown marked *) plus your own rules above them. Named filters are rules only; a ready-made one with switches is written out as rules when added.
- SCRAP WHAT NO ORDER WANTS: the eightball flag is always false now. `set_scrap_unwanted(on)` puts all three sources on the ready-made NO ORDER WANTS filter or back on MY FILTER; hiring the 8-Ball does the same; a save with the flag on is converted on load. NO ORDER WANTS has its own starter rules for when no order is listed (it does not fall back to MY FILTER).
- An "order wants it" rule keeps, it does not lock: the order's own code locks with `eb_lock`, so the 8-Ball can still let go of obsolete parts.
- First copy of a keystone or exotic always kept; extras follow the rules. A crafted T5 is always kept.
- Loadout tab: the LOOT FILTER panel is the editor (filter picker, a filter a source, rule list with UP, DOWN, EDIT, OFF, X, the rule editor with chips, ready-made list, rename, delete, copy, paste, replay, counters, stash search). SHOW list gains MATCHES THE SEARCH. A part's details have a MARK picker. AUTOMATION's switch is a shortcut labelled LOOT FILTER.
- `tools/release/bump_version.py OLD NEW "FOOTER" "description"` does the version bump (project.godot, save names, OLD_SAVES, menu footer, every test's version lists). The v0.9.45 and v0.9.46 tests check identity as "this build or later", so they need no edit at the next bump.

## Tests

`tests/v0946_test.gd`: 73 checks. Whole suite passes except the long-standing `v0711` nozzle check; `display_test` needs a real window and `v04_test` (a long simulation) does not finish inside this workspace's time limit, so neither was run. Four older checks were updated for the switch becoming a filter (v082, v0924, v0928) and the v0.9.45 identity check.

## Notes for the next builds

- Run tests with a clean `~/.local/share/MalevolentMeatMaster_v0*`; run doubtful failures alone (v066, v074 and v0921 fail only when run in parallel).
- The details panel on the Loadout tab is a narrow scroll area; the editor is long. The survey's C17 moves filters to the 8-BALL tab in v0.9.48, which is the moment to give the editor more room.
- Not done from section A: a filter picked on an 8-Ball instruction (comes with instructions in v0.9.48).
