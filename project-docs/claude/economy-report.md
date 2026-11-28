# Economy report: what piles up (v0.7.12, 2026-11-06)

The full report with its chart is the Claude Docs page "Economy report: what piles up" (https://claude.ai/artifact/Le8rM6oJZQntfaX3SvQcbv). This is its summary.

**Verdict.** Yes, the game needs more sinks. Every resource piles up over a career, and six of them barely get spent: Mutagen 1%, ingredients 2%, exotic materials 4%, shards 12%, favor 18% and Mutant Bits 31% of income.

**Sprinkles.** They only have sinks until the Smokehouse is finished. That was at 5.3 h of play in Brian's career and at 7.5–11.9 h in four simulated ones. After that about ◆100K an hour piles up, with nothing to buy except exotics.

**Brian's main save** (v0.7.8, 64 runs, threat 22) holds:
- ◆251,614;
- 64,255 scrap, 62,133 bits and 36,767 chemicals;
- 14,149 shards and 1,290 Mutagen;
- about 12,000 cuts of meat waiting.

## Data
| Resource | Sims at 15 h: in stock | Share spent | Late income/h | Late spend/h | Hours of late income the useful sinks absorb |
| --- | --- | --- | --- | --- | --- |
| Mutagen | 1,431 | 1% | 119 | 0 | 0.3 |
| Ingredients | 27,303 | 2% | 2,185 | 44 | n/a |
| Exotic materials | 15,251 | 4% | 1,456 | 89 | 0.03 |
| Shards | 8,422 | 12% | 669 | 149 | 4.8 |
| Favor | 7,882 | 18% | 829 | 0 | 0.3 |
| Mutant Bits | 128,610 | 31% | 14,989 | 393 | 2.1 |
| Chemicals | 44,437 | 48% | 7,273 | 947 | 5.9 |
| Sprinkles | ◆372,000* | 72%* | ◆107,685 | ◆0 outside exotics | 10.2 |
| Scrap | 24,298 | 81% | 10,636 | 4,529 | 9.8 |

\* Without a bot loop that re-crafted exotics it had scrapped.

The pile depends on where you farm:
- Sewer Delta (bits ×2): the Napalm career ended with 314K bits.
- Glow Crater (chemicals ×2): the Ion career ended with 136K chemicals.
- Rust Flats (scrap ×2): the Thermite career ended with 78K scrap.

## Sink audit
The audit (`dev/sink_audit.tscn`) priced finishing each part of the game:

| What | Sprinkles | Materials | Other |
| --- | --- | --- | --- |
| Every building | ◆293K | | |
| 7 maxed stills, with expansions | ◆705K (about ◆100K a still) | | |
| One perfected kit (10 parts T4 Malevolent, every affix optimized, one mutation each) | ◆558K | 100.8K scrap, 38.1K chemicals, 29.8K bits | 40 Mutagen |
| Every set blueprint | | | 3,150 shards |
| All 168 exotics | ◆2.35M | | 3,920 shards, 336 of each exotic material, 11,760 favor |

What one build can use comes to about ◆1.1M.

## Why it piles
- Run loot, loot-filter scrapping and crew trips ignore storage caps.
- Building and still material costs are flat and tiny.
- Optimize is the only deep material sink, and it stops at the affix caps.
- Shards come almost entirely from scrapping set pieces, and their sinks are one-time.
- Mutate costs 1–4.
- Brewing barely uses ingredients.
- Exotic materials and favor only buy exotics.
- Meat production outruns the smoker and counter.

## Proposed sinks, ranked
1. **Faction contracts.** Meat, ingredients and Sprinkles for favor, lures, cosmetics or targeted set pieces; repeatable across the 15 v0.8.0 factions.
2. **Tempering +1..+10.** Sprinkles, the slot's material, shards and Mutagen; about +2% per level with diminishing returns, Malevolent T4 only.
3. **Feasts before a run.** Ingredients and cuts for a one-run buff.
4. **Cosmetics.** Showroom paint jobs, flame colours, pig outfits, truck skins.
5. **Mutation lab.** Chosen behaviors, affix locks, exotic infusions; eats Mutagen and exotic materials.
6. **Junk Bazaar trade-ins** at bad rates.
7. **Building levels 11–20.** Also lifts the meat processing cap.

Two faucet fixes:
- Storage caps that apply to run loot, with the overflow auto-sold.
- Shard payouts that taper once the set blueprints are bought.

## Method
- Brian's logs from "Logs for my homedogs":
  - the v0.7.5 career log, 7 h 37 min;
  - the v0.7.11 session log, which carries the v0.7.8 save's state;
  - the v0.7.11 slot-2 career log, 43 min.
- Four 70-run careers on v0.7.12 with `progression_lab spend=full econ=…`, one each for Lard, Thermite, Ion and Napalm, about 15 h of play to threat 25.
- The sink audit above.
- v0.8.0 ships the ledger: the career log's ECONOMY section books every resource by source and sink.
