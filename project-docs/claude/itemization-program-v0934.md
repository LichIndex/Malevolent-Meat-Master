# The itemization build (v0.9.34): decisions and plan

From the survey `survey/item0933` (10 November 2026), after `itemization-audit-v0933`. One build carries all of it (G2). Every number below comes from a lab round and goes to a numbers survey for approval before the build ships.

## Decisions

**By tier**
- T1: set bonuses grow with their pieces' tier. Target: a set worth about +1.5 threat at every tier.
- T2: one new layer a tier, as the rule: T1 lanes and a first affix; T2 sets; T3 behaviors and exotics; T4 keystones, Malevolent parts, Temper; T5 the drop-only layer and each set's T5 effect.
- T3: every set gets a T5-piece effect (the flare-up is the Brawlers').
- T4: FORGE UP raises a part one tier, keeping affixes, behavior and Temper.

**A. Drops**
- A greater roll: one affix above the craftable range, marked on the part. Drop only, at every tier. Rerolling that affix loses it; it can't be made at Refine.
- Boss marks: each map boss drops its own mark, set into a part.
- T5 salvage drops from threat 24, rarely; crafting stays.
- A perfect kit of greater rolls is worth about +0.5 threat.

**B. Conditions**
- Close = the front rank (the mutants nearest the truck), sized so it holds about 40% of the time.
- The long-range line moves out until it holds about 40%.
- The run summary and the flamethrower's status show the share of fuel that met each condition the kit carries.
- Searing stays. The flare-up follows the new close; its chance is re-sized to keep +0.9.

**C. Sets**
- A set piece can be re-forged to any lane; the bonus counts the piece. (Lab round first: the forty builds re-pick lanes.)
- Every set worth +1.2 to +1.8, through its 4-piece mechanics. No 6-piece bonus.

**D. What every build wears**
- The lab's pilot learns to hold heat and bleed; Afterburner, Fever Grip, Backdraft Ring and Blood Line are re-measured before any change.
- Each style gets a keystone that is best on it: a new Lancer keystone, Flashpoint narrowed toward Brawlers. Target: no keystone on more than a third of builds.
- Siphon and Accumulator are lifted to the Booster's level.
- Dead lanes are decided after the free-lane round.
- Power shifts from affixes to sets and keystones: affix ranges down about a third, the field's mean held.
- Bulging, Cooled and Searing are lifted. Any affix still rolls on any slot.

**E. Temper**
- At +10 a part takes a capstone chosen from three.
- Temper's worth is evened out to about +0.7 for every build. It stays at the top (Malevolent, T4 and T5); the button's text is fixed.

**F. Signatures**
- All 49 exotics stay; each is lifted to at least +0.5 on a build made for it.
- Keystone and exotic effects stay fixed; greater rolls and marks go on ordinary parts only. Seven keystones, soon all owned, is fine.

**G.** Old saves keep working: parts are converted on load.

## Order of lab work

The rules that move every build's number come first, so later sizes are measured on the final baseline.

1. Conditions (B): the front rank and the long-range line.
2. Free lanes (C1), then dead lanes (D4) and the pump lanes (D3).
3. The pilot (D1), then keystones (D2).
4. The affix shift (D5, D6) with set scaling and the set band (T1, C2).
5. Each set's T5 effect (T3).
6. Greater rolls, boss marks, T5 drops (A).
7. Temper's evening-out and capstones (E).
8. Exotics' floor (F1).
9. The numbers survey, then the build (with FORGE UP, the condition readout, save conversion).

## Status

- 10 Nov: decisions recorded.
- **Step 1 (conditions) measured.** Tool `tools/balance/item0934.py`, results `item0934_{m,b,c}_*`; lab knobs `Balance.FRONT_N`, `FRONT_SHARE`, `FRONT_UNION`, `FAR_FROM` (lab branch only).
  - Long range: beyond 450 px holds for 40% of landed fuel (350: 69%, 400: 56%, 500: 21%; nothing lands past 600). Moving the line from 300 to 450 changes no build's number: none of the forty carries a long-range bonus that matters.
  - Front rank: the nearest 3 mutants take 20% of landed fuel, 5: 31%, 6: 40%, 8: 46%.
  - **Close as the nearest 6 only: the field loses 0.33 threat** (Misers −0.85, Jugglers −0.44, Brawlers −0.18). With more than six mutants at the truck, only six count.
  - **Close as the nearest 6 or anything within the old distance: +0.01.** The condition holds 2.5 times as often and no build gets stronger.
  - So the old distance was never a weak condition. It holds when mutants are at the truck, which is when a run is decided; extra damage on the nearest mutants while they are still far away doesn't change how deep a build gets. The audit's guess that this explained the Brawler gap was wrong.
  - For the numbers survey: front rank as a union (readable, 40%, no power change) or keep the distances and only add the readout.
- **Step 2 (free lanes) measured.** Tool `tools/balance/free0934.py` (state `results/free0934_state.json`, runs `pool_lanes0_runs.csv`); lab knob `Balance.SET_FREE_LANE` with `builds.SET_ANY_LANE` (a set piece's own "lane" overrides its definition's). 1,020 runs: every build at T5 tries each other lane in each non-keystone slot.
  - 33 of 40 builds change at least one lane; the best single change is worth +0.66 on average.
  - **Freeing lanes makes builds more alike.** Bloom nozzle goes from 23 builds to all 40 (worth +0.92 where it replaces Lance); Lance and Fan end on none. Booster pump stays on 34.
  - What a lane is worth against the one a build wears (mean over the builds that tried it): Siphon −1.85, Flash −1.16, Lance −1.08, Fan −0.82, Accumulator −0.59, Heatsink −0.48, Insulated −0.48, Capillary −0.41; Bloom +0.92, Carousel +0.41. On Slow Cooker, a Miser set, Siphon in place of Booster costs 3.5 threat (flow 456 to 225).
  - So the fixed set lanes were holding variety up: the Lancer sets wear Lance because their pieces do, not because it wins. Lanes have to be balanced within each slot before they are freed.
  - Game branch `work/v0.9.34-items` (mmm-truck) has FORGE UP and the Temper text so far.
- **Step 2b (lane balance) done in the lab.** Tool `tools/balance/lanes0934.py` (ten builds, one slot, lanes under overrides); the settled values live in `tools/balance/rules0934.py` (`apply()` adds them to every later round).
  - Why the weak lanes were weak: stack damage is at its +350% cap on these builds, so Fan's and Flash's "+stack damage" lines did nothing; Siphon and Accumulator gave up all pump pressure; Lance had no damage line at all. More flow on a Fan did nothing either (the tank is the limit).
  - Settled (lab values, for the numbers survey): **Lance** range ×1.2 (was 1.04), +40% burn (15%), cone ×0.4, and +110% beyond 450 px. **Fan** cone ×1.5, +90% on every stack as a plain bonus outside the cap (new mechanic `fan_bonus`), +10% heat. **Accumulator** full pump pressure, +125% flow for the first 3 s of a burst. **Siphon** pressure ×1.2, +10% range, the active tank refills at its full rate while firing. **Flash** half the igniter's burn bonus, −30% burn, +55% on every stack (`flash_bonus`). Bloom and Booster untouched.
  - On the ten test builds the three nozzles land at 27.3 to 27.5, the three pumps at 27.0 to 27.4, the three igniters at 27.9 to 28.2.
  - The pilot learned one thing: a Siphon tank never reads empty, so it now swaps off one below 5% (`lab_bot.gd`, lab branch; port with the build).
  - **The free-lane round again, under these lanes:** nozzle Bloom 25, Lance 11, Fan 4 (was 40, 0, 0); pump Booster 24, Siphon 9, Accumulator 7 (34, 6, 0); igniter Smoulder 10, Stoker 6, Flash 4. Every lane is on some build except Saddle Tank, which the lab's builds can't wear (they carry two or three fuels). Lancers went back to Lance, Misers took Siphon, Jugglers took Accumulator.
  - Not yet measured: the field's new mean (the lifts raise it; step 4 re-centres it).
- **Step 3 (keystones) done in the lab, coarsely.** Tool `tools/balance/keys0934.py` (runs `keys0934_k1` to `k4`); settled values in `rules0934.KEYS`. Careful: `keys0934` itself applies `rules0934`, so with KEYS now in it the plain keystone columns of a new run carry the new sizes.
  - **The matrix** (every keystone on every build, worth against a plain lane part in its slot, under the settled lanes): Gatling Drum +1.74 (Lancers +3.46, Jugglers +2.87), Double Distill +1.02 (Misers +1.91), Flashpoint −0.13, Fever Grip −0.18, Blood Line −0.57, Afterburner −1.01, Backdraft Ring −2.23. Best keystone by build: Gatling 15, Double Distill 15, Flashpoint 10. Once the igniter lanes were lifted, Flashpoint stopped being a default.
  - **Re-sized:** Gatling's stacks ×0.6 (Lancers +1.9, Jugglers +1.2). Flashpoint ×1.4 (was 1.6) and a further ×2.8 to ×3.0 on anything close. Fever Grip +25% a 5% of heat (was 7%).
  - **With those, best keystone by build: Flashpoint 15, Gatling 10, Double Distill 9, Fever Grip 6.** Four keystones share the field and the largest has 38% (it was 50%).
  - **Not achieved: a keystone that is best on its own style.** Flashpoint's close bonus pays every style (Brawlers +0.7, Furnaces and Jugglers +1.7); Fever Grip pays Lancers most (+1.7). In the lab the styles don't differ enough in heat or distance for a simple number to pick one out.
  - **A Lancer keystone, two tries.** Bore Sight (the mutant in your sights takes ×2.5 to ×3.5, the rest half): −0.6 to −1.5; the fight is crowds, not single targets. Long Tom (beyond the long-range line ×3.5, nearer ×0.6): +0.34 on Lancers on average, +0.4 to +2.2 on six of eight, −1.7 and −3.1 on two. It is the best keystone on no build. Usable, not good yet.
  - **Still dead after bigger numbers:** Afterburner (−0.7 at flow ×5.0), Blood Line (−0.5 with blood ×3), Backdraft Ring (−2.2; the pilot can't value not aiming). These need a redesign or a decision to leave them as hand-play keystones; a question for the numbers survey.
- **New direction (10 Nov, in chat): Afterburner, Blood Line and Backdraft Ring are replaced** by keystones that do something different, drawn from scaling the game doesn't use yet.
- **Step 3b (three new keystones) prototyped.** `keys0934.PROTO` (`ff*`, `rc*`, `co*`), run `keys0934_k5`; lab mechanics `streak_per/cap/hold/decay` (run.gd), `pierce` (game_state.gd tank profiles), and a `react_pct` line. Worth against a plain lane part, all forty builds:
  - **Feeding Frenzy** (nozzle, for Backdraft Ring): a kill streak. +10% on every stack a kill (an elite counts five) up to +250%, draining after 2 s without a kill; cone +80%. **+1.17** (Brawlers +1.68, Misers +1.37); never negative. At +5% a kill to +150%: +0.45.
  - **Reaction Chamber** (pump, for Afterburner): +600% reaction power, +20% heat. **+0.77** (Lancers +2.70, Jugglers +1.01, Furnaces −0.98; −3.8 to +5.3 by build). At +300%: +0.06.
  - **Can Opener** (line, for Blood Line): every pool takes the fuel's best multiplier, ×1.3. **+0.66** (Brawlers +1.16; −3.2 to +2.8). At ×1.0 with −15% flow: −0.11.
  - Best keystone by build with these in: Flashpoint 13, Gatling 10, Feeding Frenzy 6, Fever Grip 5, Double Distill 5, Reaction Chamber 1 (measured with the +300% Chamber; at +600% it takes more Lancers). Largest share 33%.
- **Step 4 (the layers) done coarsely.** Tool `tools/balance/layers0934.py` (state `results/item0934_state.json`: free lanes plus each build's best keystone); settled values in `rules0934` (AFF_SCALE, SET_RULES); lab knobs `Balance.SET_TIER_LINES`, `SET_PIECE_BONUS` (a plain `set_bonus` on every stack).
  - **The new baseline** (settled lanes, re-sized keystones, T5): field mean 27.93 (shipped: 26.24), sd 1.65. By style 27.2 to 28.8 (shipped: 24.9 to 28.0). Layers: affixes 4.03, keystone 2.27, set 1.65.
  - Affix ranges ×0.67: the field loses 0.64. An affix override in the job does nothing (the kit carries rolled values); the scale is applied when the kit is made.
  - **Proposed (variant A4):** affix ranges ×0.5 (Bulging, Cooled, Searing kept, so they are lifted relative to the rest), a set's stat lines ×0.3/0.45/0.65/0.85/1.0 by its pieces' tier, and each of a set's four best pieces adds a plain bonus on every stack: 3/5/8/11/14% by tier. Field mean 27.67, sd 1.67. **Set 2.43, keystone about 2.3, affixes about 2.9.**
  - Set worth by tier under A4 (ten builds): T1 2.64, T2 3.25, T3 2.24, T4 1.98, T5 2.43 (before: 3.2, 3.6, 3.1, 1.8, 1.65). Flatter; T2 is still high because the mechanics, not the lines, carry a low-tier set.
  - By set at T5 under A4: Hellmouth 3.55, Grease Fire 3.48, Deep Fryer 3.20, Moonshine Run 2.84, Glacier 2.18, Meltdown 2.17, Slow Cooker 1.96, Boiler Room 1.80, Bandolier 1.65, Tesla 1.51. The band still needs per-set work (three down, three up).
  - The field sits 1.4 threat above the shipped game. Re-centring is a question for the numbers survey (tougher mutants at depth, or accept deeper runs).
- **Step 4b (the set band) done.** `Balance.SET_BONUS_MULT` (lab) sizes each set's per-piece bonus: Hellmouth 0, Grease Fire 0, Deep Fryer 0.3, Moonshine Run 0.6, Glacier 1.2, Meltdown 1.2, Slow Cooker 1.4, Boiler Room 1.6, Bandolier 1.8, Tesla 2.0 (variant A5, run `layers0934_a3`). **Every set lands between 1.75 and 2.55** (mean 2.19; by style 2.04 to 2.29). Field mean 27.42, sd 1.47.
- **Step 5 (a T5 effect for the other eight sets) prototyped.** Lab knobs `Balance.T5FX` (set -> kind), `T5FX_KIND_CHANCE`, `T5FX_MULT`; code in run.gd `_on_units_fired` and compute_loadout. One roll a volley while the kind's condition holds; the volley lands ×2 with a perk:
  - Lancer sets (Meltdown, Tesla) **Long Shot**: what stands beyond the long-range line takes ×2.5. 8% a T5 piece: +0.56.
  - Furnace sets (Boiler Room, Hellmouth) **Blowoff**: above 50% heat, ×2 and the volley makes no heat. 8%: +0.38 (try 10%).
  - Miser sets (Glacier, Slow Cooker) **Second Helping**: tank under half, ×2 and the volley is free. 3%: +0.96 (try 2%).
  - Juggler sets (Bandolier, Moonshine Run) **Fresh Tank**: within 2.5 s of a swap, ×2 and the volley is free. 2%: +0.77 (try 1.5%).
  - The flare-up is worth about +0.6 to Brawlers; with all five in (variant A8, run `layers0934_a5`) the field is 27.95, sd 1.79, and Brawlers are the lowest style (27.1 against 27.2 to 29.5), so the flare-up may want 8%.
- **Step 6 (drops), the lab part.** A greater roll as one affix ×1.5 on every part: +0.31 to +0.33 whichever affix (taking each build's best of three: +0.66, flattered by picking the best of noisy runs). ×2.0: +0.39 to +0.51 (best of three +0.92). So ×1.5 is about the half tier step asked for. Boss marks and T5 drop rates: not in the lab yet.
- **Step 7 (Temper) under the new rules:** +10 on all seven parts is +1.14 (median 0.84; Lancers 2.23, Brawlers 0.69; −0.3 to +3.7). Still uneven; evening out and the capstone not designed in the lab yet.
- **Step 8 (exotics) under the new rules:** the build's exotic upgrade measures −0.16 (23 of 40 negative). Suspect the measurement: the lab's exotic is built without the lane a player would choose, and lane parts were just lifted. Needs its own round before any number is trusted.
- **The numbers survey is answered** (11 Nov; `survey/num0934` at https://claude.ai/artifact/5yvwscRWQtpFvWLiriSzXF): every recommendation taken. A1 union, A2 450, B1 all five lanes, B2 free set lanes, C1 all three re-sizes, C2 all three new keystones, C3 owned old keystones convert, C4 no Lancer keystone, D1 affixes ×0.5, D2 band approved, D3 tiers approved, D4 accept the higher field, D5 one more pass, E1 all four T5 effects, F1 greater ×1.5, F2 5% of salvage and T5 salvage 10% of crates from threat 24, F3 boss marks next build, G1 Temper next build, G2 exotics round first, G3 this build = A to E, greater rolls, FORGE UP, the readout, save conversion.
- **D5 pass and exotics round done** (runs `layers0934_a7`, `a8`; variant A9). Flare-up 8% a T5 piece; Blowoff 10%, Second Helping 2%, Fresh Tank 1.5%, Long Shot 8%; Bandolier's piece bonus ×1.2 (was 1.8), Moonshine Run's ×0.3 (0.6). **Field 27.88, sd 1.54; Brawler 27.90, Furnace 27.71, Juggler 28.61, Lancer 27.23, Miser 27.94.** Exotics built on their lane still measured −0.22; with **+100% on the exotic's fuel's stacks, outside the cap** (`Balance.EXO_BONUS 1.0`): +0.71 mean, median +0.50, 20 of 40 at +0.5 or more, 7 negative (the exotic tested is each build's v0.9.24 pick, not one chosen under the new rules).

## Build spec (v0.9.34), final numbers

Port from the lab branch (`git diff 0ebf8f6 work/reworks-lab -- scripts`), dropping the lab-only counters (`cond`, the `_th` measuring block, LAB_TEMPER) and prototypes not shipping (focus_mult/Bore Sight, long_mult/Long Tom).

- **Close:** the nearest 6 mutants to the muzzle, or within the old distance (Bloom 280, close 220, Battered's range, flare 220). `FRONT_N 6`, union always.
- **Far:** `FAR_FROM 450`.
- **Lanes** (content archetypes): lance primary_mult 1.2, lines burn +0.4, cone −0.6, mechanic far_bonus 1.1. fan lines cone +0.5, heat +0.1 (drawback), mechanic fan_bonus 0.9 (potency line removed). accumulator primary_mult 1.0, accum_bonus 1.25, accum_seconds 3. siphon primary_mult 1.2, line range +0.1, fire_regen 1.0. flash primary_mult 0.5, line burn −0.3, mechanic flash_bonus 0.55 (potency line removed). New mechanics need EffectMechanics schema entries and guide text.
- **Set pieces:** re-forge to any lane allowed (drop the set guard in can_reforge; item_lane honours it["lane"]). Lab bot: swaps off a Siphon tank under 5%.
- **Keystones:** gatling 0.6 (stacks ×0.6). Flashpoint ×1.4 = FLASHPOINT_MULT 1.6 × flashpoint 0.875, flash_close 1.8 (×2.8 more when close). Fever Grip fever 5.0. Double Distill unchanged.
- **New keystones** (real content, replacing the old ids' slots; an owned old one converts on load, keeping affixes, behavior, Temper): Feeding Frenzy (nozzle; streak_per 0.10, streak_cap 2.5, streak_hold 2, streak_decay 4, elite counts 5; line cone +0.8), Reaction Chamber (pump; primary_mult 1.0; lines react_pct +6.0, heat +0.2 drawback), Can Opener (line; pierce 1.3).
- **Affixes:** min and max ×0.5 for potent, pressurized, recycling, sticky, catalytic; bulging, cooled, searing unchanged. Existing parts' rolled values convert ×0.5 on load.
- **Sets:** SET_TIER_LINES [0, .3, .45, .65, .85, 1.0] (mean over the set's four best pieces); SET_PIECE_BONUS [0, .03, .05, .08, .11, .14] per piece (four best, from 2 pieces) × SET_BONUS_MULT {hellmouth 0, grease 0, deep_fryer .3, moonshine_run .3, glacier 1.2, meltdown 1.2, slow_cooker 1.4, boiler_room 1.6, bandolier 1.2, tesla 2.0}.
- **T5 effects:** FLARE_T5 0.08. T5FX {meltdown far, tesla far, boiler_room hot, hellmouth hot, glacier low, slow_cooker low, bandolier swap, moonshine_run swap}; chance a T5 piece far .08, hot .10, low .02, swap .015; ×2 (far: ×2.5 on what's beyond the line). Names: Long Shot, Blowoff, Second Helping, Fresh Tank.
- **Exotics:** EXO_BONUS 1.0.
- **Greater rolls:** one affix ×1.5 of its top roll, marked; 5% of salvaged parts with at least one affix, every tier; drop only; rerolling that affix loses it; Optimize doesn't touch it. Not on keystones or exotics.
- **T5 salvage:** from threat 24, 10% of crates' parts are T5.
- **FORGE UP** (written on `work/v0.9.34-items`), the condition readout (run summary and status), Temper text (written).
- Re-measure the forty ads (T4 and T5) under the shipped rules for the Showroom, with lanes and keystones from `results/item0934_state.json`.
- Not in this build: boss marks, Temper's capstone and evening-out, a Lancer keystone.
- **v0.9.34 is built** (11 Nov) on `work/v0.9.34-items` (mmm-truck, commit 7bcca68, pushed). New test `tests/v0934_test.gd` (78 checks); the full suite is clean apart from the usual two headless-only entries. **Released 11 Nov** (main and `versions/v0.9.34` at 7bcca68; the Windows build succeeded).
- **The final round** (`tools/balance/final0934.py`; `results/final0934_state.json`, `final0934_lab.json`; copies in the game tree at `tools/showroom/ads0934_*.json`). Every keystone on every build under the shipped rules: each of the seven averages +0.5 to +1.2 over a plain lane part. Best keystone by build: Flashpoint 12, Reaction Chamber 10, Feeding Frenzy 7, Fever Grip 4, Gatling Drum 3, Can Opener 2, Double Distill 2.
- **One deviation from the approved numbers: Reaction Chamber ships at +300%, not +600%.** At +600% its ten builds averaged 30.6 at T5 against about 28.5 for every other keystone's; at +300% they average 28.9.
- **The Showroom's numbers:** T4 mean 25.86 (sd 1.21), T5 mean 28.51 (sd 1.86); by style at T5: Brawler 28.84, Furnace 28.78, Juggler 28.89, Lancer 27.82, Miser 28.22. **T5 is now worth +2.65 over T4** (median 2.2; it was about +1.0), more than the two levels accepted in the survey: every set's T5 effect and the tier-scaled piece bonus arrive together at T5. Open question for after real play.
- Ads' exotic upgrades: the v0.9.24 picks, gains re-measured with the +100% exotic bonus before the last keystone re-pick; 32 of 40 advertise one.
- Open for the next build: boss marks, Temper's capstone and evening-out, the size of the T5 step, exotics one by one, a Lancer keystone.
- Note for step 3: the lab's pilot already holds heat for Afterburner and Fever Grip and bleeds for Blood Line (`lab_bot.gd`, adaptive_heat and redline on). The three unused keystones lost the re-pick on their merits, not to the pilot; re-measure by swapping them onto the Furnace builds.
