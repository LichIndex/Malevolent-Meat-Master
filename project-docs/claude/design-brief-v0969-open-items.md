# Design brief v0.9.69: the open items (survey/open0969)

Answered 15 Nov 2026. Balance and art are parked. Everything here ships as **one release** (A2), worked in the order **small and safe first** (A1): result screen, cleanup, design holes, Showroom. If a fix turns out bigger than it looked, **stop and ask** (A3).

Status as of the v0.9.69 release: [x] done, [r] reported (no game change), [ ] not done, [?] waiting on the user.

## B. The result screen's DAMAGE line
- [x] B1 Screenshots of the result screen with short, long and longest lines; fixed a channel parting from its number at a line's end.
- [x] B2 Stacks split by who placed them (gun, set, exotic, reaction, gear, spread). A second line, ON BOSSES.
- [x] B3 Result screen only.

## C. Cracked Open
- [x] C1 The chain reaction is built: a break breaks the weakest armor in reach, 4 in a row; a boss loses 15% and stops it.
- [ ] C2 Target (level with the other Thermite exotics) **not met**: 2, 4 and 8 links all within 0.4 of no chain. Needs a rule that is not about breaking armor.
- [x] C3 The v0.9.68 30% crack is dropped.

## D. Mutations
- [?] D1/D2 A boss clause on each. Built for **Spreading** (one jump always lands on the boss; +1.5 on five builds). Proposals for Toxic, Volatile, Overkill, Chilling, Marked and Pent-Up are in `claude/reports-v0969-open-items.md`, waiting for a yes.
- [x] D3 Fixated left alone.
- [x] D4 Backfire: goes off on letting go at 70% heat or hotter, once every 3 s, 12 stacks. Worth 0 to +3 (was -3.3).
- [x] D5 Spreading runaway: left, as answered.

## E. The Saddle Tank
- [r] E1 Measured on all 26. Level for 19; costs a lot on five (both Oven Mitts, Hellmouth Napalm, Nutcracker Ion, Deep Fryer Fryer) because one mount means no fuel reactions.
- [r] E2 The Carousel at about 70 was a test value of the Oven Mitts boss rule; 44 as shipped. No bug.

## F. The Showroom
- [x] F1 The 29 old kits left alone.
- [ ] F2 Grow the pool to about 60: waits for the build search, so for balance.
- [x] F3 New pitches for all 18 sets, new taglines for the 20 exotics the ads use.
- [x] F4 Each ad shows its damage channels from the lab and how to fire it.

## G. Cleanup
- [?] G1 The 25 orphan mechanics are listed in the reports doc; the user chooses what happens to each.
- [x] G2 Lab code kept in the game's scripts, marked, with a test that it does nothing in a real fight.
- [x] G3 v0711: the test was wrong (it ordered a retired build); fixed.
- [x] G4 `tools/run_tests.sh` gives each test its own user folder; the one real-time check made tolerant.
- [x] G5 Tempering comment fixed; 239 old lab result files archived; README split (last ten releases stay, the rest in HISTORY.md).

## H. Older items and things never measured
- [x] H1 Crafting capped at Mutated until best threat is past 21 (parts, set pieces, exotics). [?] Refine's quality-up to Malevolent is not gated: ask.
- [r] H2 Automation audit: one tab, nothing set in two places.
- [r] H3 The ladder measured: starter 6.4, T1 9.7, T2 12.0, T3 12.3 to 13.2, T4 14.6 to 17.2 against unlock lines 6, 12, 16, 24.
- [r] H4 Three pilots: 32.1, 32.1, 32.1 (and 31.8 hot). No change to the Shoggoth.
- [x] H5 Stack tick multipliers parked.

## Waiting on the user
1. Boss clauses for the other six mutations (proposals in the reports doc).
2. What to do with each of the 25 orphan mechanics.
3. Whether Refine's Mutated-to-Malevolent step should have the same line as crafting.
4. A new direction for Cracked Open, since the chain does not reach the target.

## Still parked
Balance (kit re-search, growing the pool, stack tick multipliers, the Saddle Tank ads, the tier walls), art (rig, glows, boss icons, unused parts drawings, part icons).
