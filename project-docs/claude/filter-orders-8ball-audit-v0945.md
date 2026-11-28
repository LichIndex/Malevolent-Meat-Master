# Loot filter, orders and 8-Ball instructions: audit before the redo (v0.9.45, 14 Nov 2026)

Brian asked to scrap how these three work and redo them, starting with an exhaustive survey. This is what the code does today and where the survey is. Nothing in the game has changed.

**Survey:** "Filter, Orders and 8-Ball Survey", https://claude.ai/artifact/VrP6wCgfyybo7ZkQaAvQfX (slug `e9a4f2c0-5e21-44f5-b5a0-9ec3a02b57ae`). 55 choice questions and 4 free-text ones in four sections (A filter 17, B orders 18, C 8-Ball 18, D shared 6). Answers are in the artifact db at `survey/filters0945` (`answers`, `submitted`, `answered`, `total`). Status when this was written: not started.

Brian's message ended with "also" and was cut off; D6 asks for the rest.

## The loot filter today (`game_state.gd`, `loot_keeps`)

- One filter: `{on, tiers, qualities, slots, lanes, upgrades, keep_sets, keep_mal, keep_beh}`. Presets: light, tier, upgrades, default, and one written from a Showroom ad.
- Order of the test: SCRAP WHAT NO ORDER WANTS on with any order listed replaces the filter (keeps keystones, exotics, T5, what an order wants, and a part that beats the worn one on its lane). Otherwise: off keeps all; keystones, T5, order-wanted always kept (exotics too); then the three blanket switches (sets, Malevolent, any behavior); then tier, quality, slot, only-upgrades, lane.
- `is_upgrade` compares tier then quality against the worn part in that slot and ignores the lane. `beats_worn` (used by the order scrap) does check the lane.
- Cannot test: a named affix (Bulging, Catalytic, Cooled, Potent, Pressurized, Recycling, Searing, Sticky), affix count or roll strength, a named behavior (nine), a named set (18), the + half-step, temper, or whether a better copy is already owned. Only action: keep or scrap.
- The stash list has separate filters (a show list of nine, tier, slot, lane) and cannot search by affix, behavior or set.

## Orders today

- An order is an ad or a custom build: set and piece count (optional second set), keystone, a lane a slot, up to 3 affixes (`aff`), up to 4 fuels, one exotic, up to 7 behaviors (`mut`).
- `ad_wants`: its keystone, its exotic, a piece of a set it needs, or a part on its lane for that slot, from one tier under the top. Affixes are not part of the test.
- `_ad_rank`: lane 100000, tier x1000, set piece 100, quality x10, a sought behavior 5, each of the ad's affixes 1. So affixes are the last tie-break.
- No per-slot affix, roll strength, quality floor, + or temper. Done when the whole kit is owned at top tier.
- One CRAFT FOR THE ORDERS switch (at most 6 things a go); the only spending limit is THE HANDS KEEP.

## The 8-Ball's instructions today

- `GOAL_KINDS`: gear, rep, favor, unlock, still, mats, exomat, shards, exo, exo_all, bp, contract, threat, cash. Six can be added by hand (build, reputation, open a map, best threat, one of every exotic, Sprinkles); the rest are planner steps.
- No plain "farm this map at this threat" instruction. A goal carries a budget and a pause, nothing about loadout, fuels, feast, filter or truck call.
- The list goes round in turn, a goal a run. `start_mode()` always returns "push" (best minus 3). The truck call is one global Shoggoth setting.
- Kit: only the build marked WEAR is put on.
- Stops: after the next run, after n runs, stash over a size. Two runs without progress pause a goal 20 minutes; two deaths lower its threat by 1. Empty list: HELP or STOP. Each cat has its own list.
