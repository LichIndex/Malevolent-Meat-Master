# Malevolent Meat Master v0.9.47: orders that ask for rolls (14 Nov 2026)

Released on branch `versions/v0.9.47` (commit `042a923`), Windows build made by Actions (run succeeded). Work branch `work/orders-0947`. Second of the three rebuilds from the survey (answers listed in `godot-build-v0.9.46-readme.md`).

## What changed

- **Custom build fields** (`_sanitize_custom_ad`, `set_custom_field`): `must` (the affixes of `aff` that are A MUST; the rest stay NICE), `roll` (0, 50, 75), `qmin` (2 to 4), `plus`, `temper`, `slot_aff` ({slot: [affixes]}, a slot's own MUSTs in place of the build's), `only` (an order for that one slot). Field names for `set_custom_field`: `must:<affix>`, `roll`, `qmin`, `plus`, `temper`, `saff:<slot>` (an affix id toggles it on that slot's list; "" clears).
- **`part_meets(it, ad, slot)`**: every MUST present at the roll asked, the quality floor, a + part when asked. Keystones and exotics are never asked anything. `ad_musts`, `ad_has_wants`, `_wants_missing`, `_wants_step`.
- **Rank.** `_ad_rank` adds 50 for a part that meets its slot and 9 a MUST it has (above quality's 10 to 40, below tier's 1000). `_order_rank` puts "meets" between tier and quality. So the order's kit, its locks and its saved loadout prefer those parts.
- **Plan.** `ad_plan` adds a `wants` step, "PARTS WITH THE ROLLS IT ASKS FOR: n OF m", farmed at the build's home. `ad_match_missing` names the affix, quality, + or temper a worn part lacks. The 8-Ball never crafts for a roll.
- **One part.** `order_better_part(uid)` makes a custom build with `only` set and orders it. `ad_wants`, `ad_plan`, `ad_match_missing` and `plan_for_ad` all handle `only`: it wants that slot's lane, its plan is that part, its kit changes that slot.
- **Goal fields.** `keep` (KEEPS IMPROVING: `goal_done` is never true), `cash_cap` and `cash_spent` (`ORDER_BUDGETS`; `_eightball_craft_pass` adds what each craft cost and stops at the cap).
- **Kinds of work.** `eightball["craft_kinds"]` with `CRAFT_KINDS` set, bp, lane, reforge, mutate, exotic, temper; all on at first. `temper_for_order(ad)` runs after `eightball_craft` before an 8-Ball run.
- **UI.** Showroom custom builder: a NICE or MUST picker for each affix, MUST ROLL, QUALITY, + PARTS, TEMPER TO, and a MUST picker a slot. An order's goal card has a second row: STOPS WHEN MET / KEEPS IMPROVING, and the limit with what was spent. Workshop: a grid of switches. A stash part's details: ORDER A BETTER ONE OF THESE.

## Survey answers not built here

- B8 priority between orders: list order is all there is.
- B16 the ORDERS page: belongs to the 8-BALL tab (v0.9.48, C17).
- B17 the card's "where each missing thing drops": the plan's steps already say it; nothing new was added.
- B11 budget covers Sprinkles only, not materials or favor.

## Tests

`tests/v0947_test.gd`: 43 checks. Whole suite passes except the long-standing `v0711` nozzle check (`display_test` and `v04_test` not run, as before). The layout audit caught the builder's new rows overflowing; labels were shortened until it passed (133 screens).
