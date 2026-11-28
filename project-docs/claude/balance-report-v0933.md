# Balance report: the flare-up (v0.9.33 lab round)

**Shipped in v0.9.33 (10 November 2026).** The decisions were made in the survey artifact (database doc `survey/flare0933`), all as recommended.

## The problem

The T5 round (balance-report-v0932) left Brawlers behind: T5+ gear was worth +0.32 threat to the eight Brawler ads and +0.83 to +1.46 to the other styles. The request was to see whether a critical hit, which the game didn't have, could close the gap as part of the Brawler identity.

## What was run

The eight Brawler ads (Fry Cook, three Deep Fryer builds, four Grease Fire builds) as the game assembles them, at T4 and T5, seeds 601–603, from threat 20 at 30 fps, under v0.9.32's rules. Three rounds, about 400 runs. Tool: `tools/balance/flare0933.py`; results in `tools/balance/results/flare0933_{a,b,c}_*` (lab branch work/reworks-lab).

The prototype: every worn piece of Grease Fire or Deep Fryer adds to a flare chance (a setting for T5 pieces, another for pieces below). Flares only happen on targets within a range of the muzzle.

## Findings

1. **Brawlers at T5 are short of fuel, not damage.** T5 flow is ×1.5 of T4's and Brawlers fire wide and constantly; mean firing uptime falls from 54% at T4 to 42% at T5 (Fry Cook: 43% to 24%). A damage-only crit, rolled per target, does little:

   | Round A: damage only, per target | T5 gain over T4 |
   |---|---|
   | no flare | +0.32 |
   | 3% a piece, ×2 | +0.43 |
   | 5% a piece, ×2 | +0.56 |
   | 8% a piece, ×2 | +0.65 |
   | 5% a piece, ×3 | +0.67 |
   | 5% a piece, ×2, 300 px | +0.57 |

   A bigger hit or a wider range barely moves it. Fry Cook and Grease Bomber gain nothing from damage at all.
2. **Giving fuel back per target breaks in crowds.** Round B refunded the volley for every target that flared: fuel became nearly free in a pack, and Grease Napalm (Blood Line, which wants an empty tank) lost 2 levels. Mean +0.77 to +0.85 with a 3.9-level spread between builds.
3. **One roll a volley works.** Round C: a volley rolls once, when its first target is in range; on a flare everything that close takes ×2 and the volley's fuel goes back.

   | Round C: one roll a volley | T5 gain over T4 |
   |---|---|
   | 4% a T5 piece | +0.81 |
   | 6% a T5 piece | +0.88 |
   | 8% a T5 piece | +0.97 |
   | 6%, damage only | +0.56 |
   | 6%, fuel only | +0.72 |
   | 6%, and 1% a piece below T5 | +0.88 (T4 moves +0.12) |

   Uptime at T5 recovers from 42% to 49% at 6%. The seen flare rate is the pieces' sum (32% of close volleys at 6%).
4. **Per build at 6%** (gain over T4): Deep Fryer Lard +1.62, Grease Fryer +1.10, Deep Fryer Thermite +1.00, Deep Fryer Rad +0.99, Fry Cook +0.76, Grease Napalm +0.70, Grease Hooch +0.60, Grease Bomber +0.30. Deep Fryer ads average +1.09, Grease Fire ads +0.68.
5. **The field.** Brawler T5 mean 25.20 → 25.77 (Furnace 24.91, Lancer 26.16, Miser 26.35, Juggler 27.99). All forty at T5: mean 26.12 → 26.24, sd 1.67 → 1.62. No other style's ad wears either set, so nothing else moves.
6. **Grease Bomber's wall.** It reaches the same threat at T4 and T5 on every seed, with or without flares. Bandolier Napalm shows the same pattern in the T5 round (26.87 at every tier). Whatever stops them isn't damage or fuel. Not investigated.

Three seeds a build: differences of a tenth or two between settings are within noise (at 8% Grease Napalm came out 0.8 below its 6% result).

## Decisions (all as recommended)

- **A1:** double burn and a free volley.
- **A2:** 6% a T5 piece.
- **A3:** T5 pieces only; T4 numbers untouched.
- **B1:** one number for both sets.
- **B2:** Grease Bomber's wall left for now.

## What shipped

`Balance.FLARE_T5 0.06`, `FLARE_LOW 0`, `FLARE_MULT 2.0`, `FLARE_RANGE 220`, `FLARE_REFUND 1.0`, `FLARE_SETS [grease, deep_fryer]`. The eight Brawler ads' T5 lab numbers are T4 plus the round C gain. The flare multiplies after everything else on the volley (Searing, Point-Blank, Flashpoint included); the lab builds carried those, so the numbers above include the interaction.

## Open

- Grease Bomber's and Bandolier Napalm's walls.
- Grease Fire gains less than Deep Fryer.
- The flare-up is the game's only crit and belongs to two sets. If it ever becomes an affix or reaches other styles, re-run the field: a multiplier everyone can stack stops being an identity.
