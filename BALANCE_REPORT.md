# Balance report (2 November 2026)

**Short answer: yes.** Three behaviors, and the two sets built on the same mechanics, are far stronger than everything else in the game.

- **The outliers.** Spreading, Toxic and Volatile, and the Grease Fire and Foundry Rig 4-piece bonuses, are each worth **×3 to ×30 damage**. A good affix roll is worth about ×1.15.
- **They stack.** Two of them together reach ×10 to ×130. All four behaviors on one gun reach about ×430.
- **The next tier.** Long-range nozzles are worth ×2–2.75 over the Fan Spreader, and the wide ones only ×0.25–0.4. Rocket Hooch out-burns every specialist fuel on its home turf.
- **Dead stats.** About a third of the stats a part can roll do nothing for a one-tank gun: heat, flow, tank capacity, and "vs shields/armour" on the fuel that already wins there.

A tested set of number changes (`tools/balance/proposals/proposal_v2.json`) brings the behaviors, Grease Fire, Greasy and the fuels back inside budget. Foundry Rig 4pc and the nozzles need one more round. It is **not applied**; that is your call.

**Long play.** In the current game no strategy runs away from the others: 10 of 14 careers reached threat 20 in 1.25 to 2 hours. But every career that took off had picked up a death-triggered behavior by run 5 to 10.

**How it was tested.** About 2,400 lab runs and 14 long-play careers (210 runs). The method and how to repeat it are in **BALANCE_LAB.md**. All numbers below come from `tools/balance/results/`.

The same report, with interactive charts, is a shareable doc: https://claude.ai/artifact/U3WcyWQDnWcaVv4Af8fpoK

## How to read the numbers

- **Threat reached:** a bot plays the run with no extraction until the pig dies. Six paired seeds per test.
- **×N damage:** threat converted to an equivalent damage multiplier. The calibration gave the reference build pure damage boosts from ×1.5 to ×16. In this game, **2.9 threat levels ≈ ×2 damage**, and the relationship stays straight all the way to ×16.
- **The reference build:** Tuned Firehose / Fan Spreader / Strap Frame / Bilge / Road Flare / Charcoal / Radiator, one tank, still 5 / tank 4, Tire-Rubber Plate. On Rendered Lard at the Outskirts it reaches **threat 9.9** (about 5 minutes).

![Every effect alone on the reference build](tools/balance/results/charts/effects.png)

## 1. Death-triggered effects are broken

**Spreading, Toxic and Volatile are worth ×3.5 to ×20 each.** Their budget is about ×1.25–2.0, so they are 5–10 times over it. Chilling, the fourth behavior, is fine at ×1.2–1.4.

| Behavior (one part) | Lard | Napalm | Thermite | Ion | Hooch |
|---|---|---|---|---|---|
| Spreading | ×14.5 | ×8.7 | ×19.3 | ×19.7 | ×13.7 |
| Toxic | ×6.9 | ×3.6 | ×9.8 | ×10.7 | ×11.5 |
| Volatile | ×5.9 | ×3.5 | ×8.0 | ×8.1 | ×10.1 |
| Chilling | ×1.4 | ×1.4 | ×1.2 | ×1.2 | ×1.3 |

They multiply each other. On lard:

| Pair | Value |
|---|---|
| Chilling + Volatile | ×9.8 |
| Toxic + Volatile | ×13 |
| Chilling + Spreading | ×25 |
| Spreading + Volatile | ×44 |
| Spreading + Toxic | ×130 |
| All four | ×430 |

The all-four build reaches threat 35 on average, against 9.9 for the reference.

**Why:** these effects put burn stacks on mutants without spending fuel, and their output grows with how many mutants are packed together.

- A one-tank gun is fuel-starved: it fires about 11 units a second. A dense late horde makes kills, and with them free stacks, far faster than that.
- **Spreading:** a dying mutant passes half of its stacks to each of 2 neighbours with a **fresh full duration**. Nothing caps it, so stacks never die out in a crowd.
- **Toxic clouds** last 3 s and up to 40 can overlap.

**Same mechanics, same problem:**

- **Foundry Rig 4pc (Molten Slag):** death clouds at 2 stacks/tick, ×31.
- **Grease Fire 4pc (Grease Bomb):** explosions of 12 stacks, ×18.
- **Grease Fire 3pc (splash 4):** ×5.1.

## 2. Range is the only nozzle stat that matters

| Nozzle | Cone / range | vs Fan (lard) | vs Fan (hooch) |
|---|---|---|---|
| Pinhole Jet (tier 0) | 12° / 640 | **×2.75** | ×2.44 |
| Rusty Bell (tier 0) | 24° / 500 | **×2.09** | ×2.05 |
| Fan Spreader (reference) | 40° / 380 | ×1 | ×1 |
| Leaf Blower Horn (tier 2) | 62° / 280 | ×0.39 | ×0.33 |
| Shower Rose (tier 3) | 90° / 210 | ×0.37 | ×0.24 |

Mutants walk at the pig in a column, so range means more seconds of burning before they arrive.

- **Width barely matters.** With every nozzle set to the same range (575), the Fan, Bell, Blower and Shower land within 2 threat levels of each other. The wide ones are slightly *worse*.
- **Not a bot artefact.** A bot that also tries cone edges for its aim scored the same.
- **The upgrade path runs backwards.** The two most expensive nozzles are the worst, and the starter Bell is the second best.
- **It inflates set values too.** Set pieces that carry a long nozzle look stronger than they are: Foundry Spout 580, Glacier Bell 470, Hellmouth Maw 450.

## 3. Fuels and destinations

Threat reached by the reference build on each fuel, with the equivalent multiplier against lard at the same place:

| Fuel | Outskirts | Rust Flats | Glow Crater | Sewer Delta |
|---|---|---|---|---|
| Rendered Lard | 9.9 | 9.1 | 9.7 | 8.6 |
| Swamp Napalm | 10.0 (×1.0) | 10.5 (×1.4) | 9.2 (×0.9) | **10.1 (×1.4)** |
| Thermite Slurry | 9.0 (×0.8) | **11.9 (×2.0)** | 9.7 (×1.0) | 8.0 (×0.9) |
| Ion Gel | 9.3 (×0.9) | 9.1 (×1.0) | **11.6 (×1.6)** | 7.6 (×0.8) |
| Rocket Hooch | 11.9 (×1.6) | 11.9 (×1.9) | 12.7 (×2.1) | 10.4 (×1.6) |

- **Specialists:** Thermite and Ion do their jobs at home.
- **Napalm** is the weakest specialist. It is a slow damage-over-time fuel, and the Sewer Delta's fast Skitters reach the pig before the burn finishes. A damage boost on napalm is only worth half of what it is on other fuels (×2 damage gave +1.9 threat against about +3.3 elsewhere).
- **Rocket Hooch** (1.7 damage, 1.1× against everything) **beats or ties every specialist on its home turf**:
  - Glow Crater: 12.7 against Ion's 11.6;
  - Sewer Delta: 10.4 against Napalm's 10.1;
  - Rust Flats: 11.9, a tie with Thermite.

  It unlocks late, but once you have it the other stills are only for multi-tank builds.

## 4. Stats that do nothing

Values are per **Malevolent average roll**. Three rolls were stacked on three parts, and the result is divided per roll. Budget: ×1.05–1.20 per roll.

| Affix | One tank | Three tanks | Why |
|---|---|---|---|
| Greasy (lard damage, +24–56%) | **×1.35** | ×1.16 | Twice Potent's roll size, on the starting fuel. Too strong. |
| Sticky, Potent, Recycling | ×1.10–1.19 | ×1.11–1.16 (Recycling ×1.0) | The healthy middle. Recycling is the best all-fuel roll on one tank, because the gun is regen-starved. |
| Pressurized (flow) | ×0.96–1.06 | ×1.08 | One tank is limited by regen, not flow. |
| Bulging (capacity) | ×0.94–0.99 | ×0.99 | Same reason. |
| Cooled, Smooth (heat) | **exactly ×1.00** | ×1.07–1.08 | One tank runs dry before heat ever matters. |
| Molten (thermite vs armour) | ×0.99 | ×0.98 | Thermite already deals 2.0× to armour, so it's the health layer that stops it. |
| Ionized (ion vs shields) | ×1.02 | n/a | Same: Ion already deals 2.2× to shields. |
| Boggy (napalm burn time) | ×0.99 | n/a | Longer burns don't help against fast mutants. |

The same pattern shows up in parts and still attachments on one tank:

- **Fuel lines:** past the Firehose they add nothing. Mutant Aorta is ×1.11 and the $13,000 Sewer Main ×1.03, neither significant.
- **Pumps:** Hand ×0.91, Turbo ×0.98.
- **Shrouds** (heat): exactly ×1.00.
- **Cool Runner** attachment: exactly ×1.00.
- **What does pay:** damage (Potency Mixer ×1.46 for two slots at level 3), burn time (Gel Thickener ×1.32, Arc Lighter ×1.23) and regen (Drip Feeder ×1.35).

**A three-tank gun is a different game.** With a Triple Cradle and hooch, thermite and lard, the reference reaches threat **14.2** instead of 9.9. Heat starts to bind (17% of the run is spent venting), so Cooled and Smooth come alive.

## 5. Sets

Values are for the whole package (the pieces replace reference parts) on the set's own fuel at its home destination. Budgets: 2pc ×1.1–1.4, 3pc ×1.25–1.8, 4pc ×1.6–3.0.

| Set | 2pc | 3pc | 4pc | Note |
|---|---|---|---|---|
| Foundry Rig | ×0.90 | ×1.12 | **×31** | The 2/3pc "vs armour" bonuses do nothing on thermite. The 4pc slag clouds are broken. |
| Grease Fire | ×1.65 | **×5.1** | **×18** | Explosions (see §1). |
| Glacier Works | ×1.83 | ×2.40 | ×3.04 | Slightly high, mostly from the Glacier Bell's range. |
| Hellmouth | ×1.87 | ×2.31 | ×1.8–2.8 | In budget on every fuel. |
| Tesla Coilworks | ×1.13 | ×1.26 | ×1.68 | A little weak. The 2pc "vs shields" does nothing on ion. |

## 6. Combinations inside full builds

**With the recommended changes applied, no combination of effects is out of line.** Tank count and nozzle range decide most of the result.

The test: 100 random late-game builds, two seeds each, with the proposal applied.

- Parts were Tuned to Malevolent, with real affix and behavior rolls.
- Half of the builds chased a set (2–4 pieces).
- Each had 1–3 tanks of different fuels, at a random destination.

They reached threat 8 to 31. A regression on what they are made of explains 85% of the spread (`results/sample_coef.csv`):

| In a full build | Equivalent damage (95% interval) |
|---|---|
| Each extra tank mounted | ×1.94 (1.57–2.40) |
| +20% nozzle range | ×1.41 (1.12–1.78) |
| Double the cone width | ×0.96 (0.79–1.18) |
| Volatile / Toxic / Chilling / Spreading (proposal values) | ×1.83 / ×1.47 / ×1.40 / ×1.24 |
| Thermite / Hooch / Napalm / Ion mounted | ×1.59 / ×1.54 / ×1.20 / ×0.85 |
| Each set piece worn | ×1.19 |
| A Potent / Recycling / Sticky roll | ×1.22 / ×1.20 / ×1.16 |
| Fighting at the Sewer Delta (vs the Glow Crater) | ×0.29 |

**Why extra tanks matter so much:** inactive tanks refill while the active one fires, so three tanks nearly triple a fuel-starved gun's output.

![Random builds, reached vs predicted](tools/balance/results/charts/sample.png)

Three builds beat their prediction by more than 3 threat levels and held it over five seeds. Taking them apart showed no hidden synergy (`results/synergy.csv`): removing any one piece costs 1 to 2 threat levels, an ordinary amount.

| Build | Threat | Above prediction | Remove one piece |
|---|---|---|---|
| One Ion tank, Tesla Coilworks 4pc, Toxic, Rusty Bell (Glow Crater) | 28.2 | +5.5 | no Toxic −1.5, no Tesla set −1.3, Fan instead of Bell −0.8 |
| Thermite + Napalm, Chilling + Spreading + Toxic (Rust Flats) | 29.4 | +3.9 | no Chilling −1.8 |
| Hooch + Thermite, Volatile + two Chilling parts (Rust Flats) | 27.7 | +3.6 | no Chilling −1.1 |

- **The Ion build:** its surplus is the model's, not the parts'. The regression underrates a lone Ion tank at the Glow Crater, its home turf.
- **Chilling:** it does a little more next to death-triggered effects (×1.3–1.5) than on its own, still inside its budget.

## 7. Long play

**In the current game no build strategy runs away with long play.** 10 of 14 careers reached threat 20 in 1.25 to 2 hours of play, all within 1.3× of the median pace.

Seven strategies each played two 15-run careers from a fresh save:

- Lard and Grease Fire;
- Thermite and Foundry Rig;
- Ion and Tesla Coilworks;
- Napalm and Glacier Works;
- Hooch and Hellmouth;
- three tanks;
- a min-maxer.

Every career made its own hub decisions: stills, crafting, gear, upgrades, sauces, cats and where to drive (`dev/progression_lab.gd`).

![Careers](tools/balance/results/charts/careers.png)

| Strategy | Threat 20 reached (hours, seed 1 / seed 2) | Best threat after 15 runs |
|---|---|---|
| Hooch + Hellmouth | 1.25 / stalled | 28 / 6 |
| Thermite + Foundry Rig | 1.43 / 1.42 | 32 / 31 |
| Lard + Grease Fire | 1.48 / stalled | 27 / 6 |
| Min-maxer | 1.58 / 1.97 | 28 / 24 |
| Three tanks | 1.60 / not reached | 29 / 15 |
| Ion + Tesla Coilworks | 1.70 / stalled | 31 / 6 |
| Napalm + Glacier Works | 1.83 / 1.90 | 21 / 25 |

- **Strategies converge.** Every career that took off had a Spreading, Toxic or Volatile part equipped by run 5 to 10, whatever its plan. From then on its push target rose about two threat levels a run. Napalm is the slowest, mostly because it fights at the Sewer Delta.
- **The early game is luck-driven.** Three careers shared an unlucky opening (seed 2) with no early set pieces.
  - They stayed at threat 6 for all 15 runs and died 6 times each.
  - At that stage meat sales pay about $84 a run, too little to craft the next part.
  - Every death loses the run's meat and salvage.
- **Salvage swamps the meat business.**
  - Careers ended with up to $660,000, of which only $5,000 to $72,000 came from meat sales. The rest is scrapped salvage.
  - In the lab, a run to threat 20 drops about 200 crates and 1,600 cuts of meat. The smoker cooks at most 120 cuts a run, while every crate can be scrapped for cash.

These careers ran on the current numbers. After applying the proposal, re-run `python3 tools/balance/careers.py 15 2` (about 40 minutes) to see the new pacing.

## 8. Recommended changes (tested, not applied)

Every row was re-measured with the change applied in memory, on the same six seeds (`results/` and `tune.py try proposals/proposal_v2.json`). Nothing in the game has been changed.

| Change | Now → proposed | Before | After |
|---|---|---|---|
| Spreading | 50% of stacks → 15% | ×8.7–19.7 | ×1.22–1.77 |
| Toxic | 3 s cloud, r 70 → 0.5 s, r 40 | ×3.6–11.5 | ×1.41–1.72 |
| Volatile | 8 stacks, r 80 → 2 stacks, r 60 | ×3.5–10.1 | ×1.44–1.95 |
| Behavior pairs | (follows from the three above) | ×9.8–130 | ×1.92–2.55 |
| Grease Fire 3pc / 4pc | splash 4 → 1 (r 60); bomb 12 (r 110) → 2 (r 70); Grease Gun range 430 → 400 | ×5.1 / ×18 | ×1.45 / ×2.52 |
| Foundry Rig 2pc / 3pc | +25% vs armour → +15% stack damage, each | ×0.90 / ×1.12 | ×1.05 / ×1.19 |
| Foundry Rig 4pc | slag 2/tick, 3 s, r 60 → 1/tick, 0.5 s, r 45; Foundry Spout range 580 → 440 | ×31 | **×3.9, still high** |
| Greasy | +15–35% → +10–25% lard damage | ×1.35 a roll | ×1.20 a roll |
| Nozzle ranges | Pinhole 640 → 520, Bell 500 → 440, Blower 280 → 420, Shower 210 → 400; Glacier Bell 470 → 420, Hellmouth Maw 450 → 420 | ×0.24–2.75 | **×0.56–2.19, still wide** |
| Rocket Hooch | damage 1.7 → 1.4 | ×1.6–2.1 vs lard | ×1.2–1.6, no longer beats Thermite or Napalm at home |
| Swamp Napalm | damage 0.85 → 1.0 | | +0.7 threat at the Sewer Delta (×1.17) |

**Needs more than a number:**

- **Nozzles.** Narrowing the range gap helps, but a wide cone is worth nothing on its own. The wide nozzles stay weak at any similar range. Give them a reason to exist, for example bonus stack damage near the pig or less heat per unit.
- **Spreading.** Even at 15%, inherited stacks get a fresh full duration. Letting them keep their remaining time is the structural fix, and it would allow a higher share.
- **Foundry Rig 4pc.** Take the Spout to 400 or make the slag a single tick, then re-test.

**Design gaps worth a decision:**

- **Dead stats.** Most affix slots on a one-tank gun do nothing. Options:
  - make heat and flow matter with one tank (higher heat per unit);
  - let fuel-line tiers add regen;
  - retarget Molten, Ionized and Boggy at their fuel's weak layer.
- **Late-game cash.** At high threat, scrapping salvage outearns the meat business many times over. Options: cap or slow salvage at high threat, scale the smoker, or pay less for scrap.

To apply the proposal, run `python3 tools/balance/tune.py apply tools/balance/proposals/proposal_v2.json` for the affix and behavior numbers. Then edit by hand:

- the set bonuses, in the Inspector;
- the nozzle ranges, in `item_db.gd` and the set files;
- the two fuel damage values, in `fuel_db.gd`.

Then re-run the suite, and handle the two things `apply` can't:

- `tests/content_test.gd` pins Volatile at 8 stacks, so update that check;
- Toxic's description still says "3 s" (the tool prints every description it can't fix).

## 9. Bugs and oddities found

- **Affixes and behaviors on tank mods do nothing.**
  - Tank mods roll affixes and behaviors like any part, and the Loadout shows them.
  - But `compute_loadout()` only reads the seven part slots, so those rolls never reach a tank.
  - Suggested fix: in the per-tank loop, add the mounted mod's affixes to that tank's fuel (`f`) and merge its behavior into that tank's `pb`.
  - Note: this adds power. Tank mods that roll Spreading or Toxic would make section 1 worse until those are fixed.
- **Same mechanics never stack.** Behaviors and set bonuses merge by taking the maximum of each mechanic. Toxic plus Molten Slag gives one cloud at the higher value, not two. That may be intended, but the tooltip doesn't say so.
