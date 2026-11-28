# Fuel reactions: lab report (v0.9.4, for approval)

Fuel reactions are built and tested (see `fuel-reactions-spec.md`). This report shows what they do to the game's builds and proposes a tuning. Nothing ships until it's approved.

## How it was measured
- **Builds:** all 59 Showroom builds that carry two or more fuels, with map bosses on. The 60th build has only one fuel.
- **Measure:** how far each build holds, in threat. Seeds 601 and 602.
- **Four ways of playing each build:**
  - reactions off (the v0.9.3 baseline);
  - reactions on, with the bot swapping as usual (when another tank is clearly better, or the loaded one runs dry);
  - reactions on, with the bot rotating tanks every second (a player leaning into reactions);
  - reactions off while rotating (what rotating costs on its own).
- **Gain:** a build's gain below is the better of the two "on" ways, minus "off".
- **Lab files:** in the lab branch, `tools/balance/rx_lab.py` (rounds r1, r2, r3) and `tools/balance/rx_ablate.py` (round a1).

## Round 1: reactions as built
The reactions are a very big damage source:

| | As built |
|---|---|
| Best build | 28.1 → **35.9** threat |
| Builds that gain 2+ threat | 18 of 59 |
| Builds that gain 1+ threat | 23 of 59 |
| Average gain | +1.5 |

Average gain by archetype:

| Archetype | Gain |
|---|---|
| Juggler | +3.7 |
| Brawler | +1.3 |
| Lancer | +1.3 |
| Miser | +0.9 |
| Furnace | +0.3 |

Some builds gain nothing:
- The **12 Flashpoint builds:** a Flashpoint stack burns out the instant it lands, so nothing is left burning to react with.
- **Builds whose fuels have only weak reactions.**

## Which reactions carry it
To find out, each reaction was switched off on its own on the 17 builds that gained most. The threat each build lost is that reaction's worth:

| Reaction | Average worth | Most on one build |
|---|---|---|
| Thermal shock (Thermite + Ion) | 3.6 | 4.9 |
| Tar (Lard + Napalm) | 3.2 | 6.7 |
| Spatter (Lard) | 1.8 | 4.9 |
| Static jolt (Ion) | 0.9 | 1.2 |
| Burn-off (Napalm) | 0.4 | 1.8 |
| Breach (Thermite) | 0.3 | 0.8 |
| Flashover (Hooch) | 0.2 | 0.2 |
| Hot oil (Fryer) | 0.1 | 0.2 |

Three reactions run away, each for its own reason:
- **Thermal shock** takes 20% of whatever shields and armor are left, every 4 s. Because it's a share of the pools, it never falls off as mutants get tougher.
- **Spatter** copies 30% of the Lard stacks onto the next mutant rather than moving them. It can do that every half second, so on a crowd it nearly doubles Lard.
- **Tar** adds a full second to every burn on the mutant, of every fuel, and slows it 40%. With Lard and Napalm both loaded it's on almost all the time.

The other five stay modest. The two combos not in the table hardly came up: Inferno has no build in the pool, and Isotope arc went off about 4 times a run.

## The proposal: trim the three, keep the rest
| Reaction | Now | Proposed |
|---|---|---|
| Spatter | every 0.5 s per mutant | every **2 s** per mutant |
| Thermal shock | 20% of the shields and armor left | still 20%, but at most **4×** the damage the Thermite and Ion burns have left on that mutant, so it grows with your build, not with the mutant's pools |
| Tar | burns +1 s, slowed 40% | burns **+0.5 s**, slowed **30%** |

Before and after for the builds that gained most:

| Build | Off | Gain as built | Gain trimmed |
|---|---|---|---|
| Grease (Napalm) | 24.8 | +8.3 | +3.3 |
| Bandolier (Lard) | 28.1 | +7.8 | +3.2 |
| Bandolier (Ion) | 27.1 | +6.9 | +3.0 |
| Meltdown (Napalm) | 27.5 | +6.4 | +2.1 |
| Cocktail Juggler | 25.8 | +6.3 | +1.5 |
| Moonshine Run (Fryer) | 27.1 | +5.5 | +1.9 |
| Bandolier (Napalm) | 27.7 | +4.4 | +3.3 |

How the trims were measured:
- **Round r2** measured the trims on every build, with Thermal shock capped at 2×.
- That cap cut the Thermite + Ion builds too far: Bandolier (Ion) fell to +1.3.
- **Round r3** measured those six builds again at 4×. Bandolier (Ion) came back to +3.0.
- So 4× is the proposal. Its numbers come from r2 plus r3.

Trimmed, the best build holds about **31** threat, against 28 for the best build without reactions. Swap builds lead the field by about 3 threat instead of 8, and reactions are still the strongest thing in the game.

## Lifting everything else (to workshop)
Per the tuning rule ("bring the rest in line rather than nerf reactions into the dirt"), these are the ways to raise the builds that can't react, or barely can. Any mix can be built and measured next:

1. **Flashpoint scorch:** a Flashpoint hit leaves a short scorch (about 1.5 s) that counts as that fuel burning, so swapping onto a scorched mutant sets off its reaction. Flashpoint builds (12 of them, about 23 threat) get swap play and keep their instant burn.
2. **Same-fuel reactions on a new keystone ("Overcook"):** a fuel landing on a mutant that has burned with it for a few seconds sets off its own reaction, at reduced power. One-fuel and Furnace builds get reactions without swapping.
3. **Raise the weakest archetypes:** Furnace (23.4 average, off) and Brawler (24.0) get stronger lane stats until they sit about 1 threat under Juggler (26.8). A plain number lift, measured in the lab.
4. **Buff the quiet reactions:** Hot oil, Flashover, Fallout and Breach (0.3 or less each) get stronger, so more fuel pairs are worth swapping, not just Lard, Napalm, Thermite and Ion.

## Gear
The Catalytic affix is in: +15% to +35% reaction power on a part (Tuned ×1.0, Malevolent ×1.6). Each reaction's strength follows the burning fuel's reaction power, and a combo takes the stronger of its two fuels. It isn't in the lab builds yet, so the numbers above are without it.

## Outcome (v0.9.4)
**Approved and shipped:** the three trims, as proposed.

**Two lifts were chosen:** raise the weak styles, and buff the quiet reactions. Both were measured on all 60 builds (lab: `tools/balance/lift_lab.py`):
- **Lane buffs (l1, l2) lifted the wrong builds.** The Showroom's five styles are groups of sets, and parts are shared between them.
  - The Bloom nozzle, Booster pump and Vent Cowl are the Brawler style's parts, but the top Bandolier builds (Juggler style) use them too. Buffing those parts made the Bandolier builds 4 to 5 threat stronger.
  - The Brawler and Furnace builds gained under half a threat.
  - None of the lane buffs shipped.
- **Set buffs (l3) went in instead.** Only Brawler and Furnace builds wear these sets: Grease, Pit Boss, Deep Fryer, Hellmouth, Foundry and Boiler Room, each up to +60% stack damage.
  - Brawler and Furnace builds each gained about +0.3 threat, and no other build changed.
- **The quiet reactions were buffed:** Breach 4 s, Flashover ×1.75, Fallout 6 s, Hot oil +50% for 4 s. Each adds a little.
- **The gap is still large:**
  - Against the Juggler style, Brawler is about 3.3 threat behind and Furnace about 4.5.
  - Most of those builds die within a minute of the lab's threat-22 start.
  - Their damage per second is often a tenth of the top builds', so stat bumps can't close it. Closing it means changing how those builds work, in a balance pass of its own.

**The Showroom was measured again (b094).** On average the 60 builds hold 0.7 threat more (from no change up to +3.3), and the best (the Lard Bandolier) holds 31.7.
