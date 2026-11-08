# Itemization decisions for v0.9.9

From the itemization survey (62 questions, all answered, sent 2026-11-07). "(rec)" marks where the answer was the recommended option. Everything here is decided; the open questions are listed at the end.

## Standing rule (from the survey's last note)

Never change the rate at which damage ticks (every 0.25 s). Wherever something would make stacks tick faster, give it the equivalent stack damage instead.

## A. Fixated (new part behavior: focus on one fuel)

- Name: **Fixated** (rec).
- It counts whichever fuel you're firing (rec).
- It builds for each second you fire the same fuel (rec), at **+3% stack damage a second, up to +60%** (full in 20 s) (rec).
- Swapping to another fuel resets it to 0 (rec).
- Not firing: **it drains 2% a second** (not kept, as recommended).
- It rolls like the other behaviors: any slot, Mutated quality and up, a 30% chance; Mutagen can mutate it on, and orders can seek it (rec).
- No special rule with reactions (rec).

## B. Pent-Up (new part behavior: not firing)

- Name: **Pent-Up** (rec).
- A charge builds while you're not firing, then boosts the next burst's stack damage (rec): **+20% a second idle, up to +100%** (full in 5 s), spent over the next 30 units (rec).
- Tank swaps don't charge it (rec). It only charges while mutants are on the field (rec).
- It rolls like the other behaviors (rec).

## C. No holding the trigger forever

- At 100% heat: **lockout**. The gun stops and vents to 0 (about 2 s with no firing) (rec).
- Heat cuts stack to **at most 70% less heat** (the recommendation was 50%).
- Fuel is left alone; heat and the lockout are the limit (rec).
- Target: the best-built gun holds fire **about 15 s** from cold (rec).
- Trimmed regardless: the rank III shroud exotics (80% cooler), Frost Napalm (no heat), and Pit Boss's 3-piece (hits vent 30 heat) (rec).
- The lab measures every build's longest hold, and a test fails if one beats the target (rec).
- The flamethrower sheet shows "holds fire about N s" (rec).

## D. Exotics: 147 down to 49 (one per fuel and slot)

- Per slot, one of today's ranks stays, and each fuel keeps its own version of it (rec):

| Slot | Rank kept | Effect (Lard shown) |
|---|---|---|
| Line | III | Kills refill 3 units, an empty tank refills 40% (every 20 s), the first 60 units from full +40%; +30% |
| Nozzle | III | +50% outside the cone, +30% beyond 300 px |
| Chassis | III | The first 80 units from full +100%; refills twice as fast while another tank fires |
| Pump | II | +40% while the gun is above 50% heat |
| Igniter | III | Each fuel's crown |
| Filter | II | At least ×1.0 against health, shields and armor; +25% vs health |
| Shroud | rework | Runs 25% cooler, burning mutants slow 15%, and its stacks deal +25% on slowed mutants |

- Kept as each fuel's own version: LEFTOVERS (Lard line), STICKY RAIN (Napalm nozzle), SPLATTER (Fryer Oil nozzle), SLAG CUTTER (Thermite filter), OVERLOAD (Ion Gel filter), and all seven igniter crowns (rec).
- The Hooch shroud's PRESSURE COOKER goes; it stays only as Boiler Room's 4-piece (rec).
- FROST NAPALM becomes "Napalm runs 50% cooler; slow 15%" (rec).
- The Rad Syrup and Fryer Oil gun-flow extras go (rec).
- One price and unlock for all: **rank III's** (reputation 4, 120 favor, ◆24k, 40 shards, 24 exotic material) (the recommendation was rank II's).
- You choose the lane when you craft it (rec).
- Exotics already in saves turn into the new one for the same fuel and slot. They keep their quality, affixes, behavior and temper, and extra copies refund half their exotic material (rec).

## E. Sets

- Style gap: meet in the middle (rec). The filler 2-piece "+10% burn duration" is replaced on every set that has it (rec).

| Set | Decision | What changes |
|---|---|---|
| Bandolier | rework (rec) | 3-piece: +25% stack damage for 3 s after a swap, with no refill bonus; QUICK DRAW keeps the free swap but refunds nothing |
| Boiler Room | rework (rec) | Stacks +1% for every 2% of heat (up to +50% at full); PRESSURE COOKER stays as the 4-piece and ends in a full vent |
| Cocktail Hour | **rework** (the recommendation was a tweak) | MOLOTOV MIX's bonus grows with the fuels on the mutant: +30% per distinct fuel burning on it (up to +120%) |
| Deep Fryer | tweak (rec) | 2-piece +30% → +40%; BATTERED +3% per stack (up to +120%) |
| Foundry Rig | rework (rec) | The one-fuel set: the 3-piece gives the Fixated bonus without the behavior (and it builds 50% faster with it); 4-piece ANVIL: at full focus, every 10th unit applies 3 stacks; +40% |
| Glacier Works | rework (rec) | The pause set: 2-piece cools 50% faster; 3-piece slows burning mutants 10%; 4-piece COLD START gives the Pent-Up charge without the behavior (twice as fast with it); +40% |
| Grease Fire | tweak (rec) | 3-piece splash 1 → 2 stacks; 4-piece +40% → +60% |
| Hellmouth | tweak (rec) | 2-piece +120% → +150%; the 3-piece's "30% less heat" becomes +30% stack damage |
| Meltdown | rework (rec) | 2-piece: Rad Syrup ages 25% faster, and +20% vs elites; 3-piece: elites +25%; CRITICAL MASS at 80+ stacks |
| Moonshine Run | tweak (rec) | 2-piece capacity +50% → +25%; 3-piece swap burst +60% → +40% flow |
| Pit Boss | rework (rec) | 3-piece no longer cools the gun: each hit the pig takes bursts 2 stacks around him; 2-piece +50%, 4-piece +70% |
| Slow Cooker | rework (rec) | SIMMER: no free units; every 10th unit applies 2 stacks; stacks outside the cone get **+25% stack damage** (the standing rule replaces the "tick 25% faster" wording); +57% stays. The note on it was cut off ("Should …") |
| Steeple Works | rework (rec) | 2-piece +20% beyond 300 px; 3-piece +25% more beyond 300 px; DEADEYE also makes your next unit apply 4 stacks after 2 s not firing |
| Tesla Coilworks | rework (rec) | 2-piece +30% vs shields; the 3-piece stun stays; ARC chains to 3, and chained hits deal +20% |
| Thrift Shop | rework (rec) | 2-piece +1.5 regen/s, only while not firing; 3-piece: the last 25% of a tank deals +40%; LEFTOVERS refills 30% once every 30 s; +100% stays |

## F. Affixes

- Boggy and Recycling **merge** into one regen affix (rec).
- Cooled and Smooth **merge** into one heat affix (the recommendation was to cut Cooled).

## Shipping

- Anything left blank: ask (nothing was left blank).
- Everything ships in v0.9.9. The order is: build it, run the lab, then send the balance report for approval before shipping (rec).

## Open questions

1. Slow Cooker's note was cut off at "Should …".
2. The merged regen affix and the merged heat affix need definitions.
3. The standing tick rule. Burn-off (Napalm's reaction) makes stacks burn out twice as fast at 2.4× damage a tick. Flashpoint (a keystone) lands a stack's whole burn the instant it's applied. Neither changes the 0.25 s tick, but both change when the damage lands. Do they count?
4. The lockout replaces overheat damage, so these lose their cost or their point: Afterburner (cost: overheat damage ×2), Fever Grip (cost: overheat hits HP directly), and PRESSURE COOKER (3 s with no overheat damage).
