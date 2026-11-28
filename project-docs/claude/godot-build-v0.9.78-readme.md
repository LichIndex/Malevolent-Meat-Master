# Malevolent Meat Master v0.9.78: tiers in order

Released 2026-11-17. Source: the user's request (the Loadout list's tier drop-down, a T4 and below option) and the v0.9.77 logs (mmm_2026-11-17_10-57-23, career_2026-11-17_15-25-38).

- **The Loadout list's tier drop-down is in order, with T4 & BELOW.** It had grown at the end: T0 to T4, T2 & BELOW, T3 & BELOW, T5, T4 & UP, T3 & UP. Now: ANY TIER, T0 to T5, T2 & BELOW, T3 & BELOW, T4 & BELOW, T3 & UP, T4 & UP. T4 & BELOW is everything but T5, which is what SCRAP SHOWN wants.
- **The quality drop-down likewise**, with TUNED & BELOW and MUTATED & BELOW (everything but Malevolent): the five qualities, then & BELOW, then & UP.
- **The Refine tab shows the same tier list.** Its own stopped at T4 (with one range, T3 & T4): a T5 part could only be found under ANY TIER.
- Not changed: a loot filter rule's TIER and QUALITY conditions. Those are chips you tick one by one, not a list.
- Tests: `tests/v0978_test` (20 checks).

### The v0.9.77 logs (4.5 hours, 55 runs on the 8-Ball)

- No script errors. 5 hitches in 55 runs.
- **Armor first worked:** the 8-Ball bought the Fridge-Door Cuirass before its first run and wore it.
- 49 runs out, 6 died (11%; the session before, with no armor, 14 of 48). Runs mostly lasted 3 to 6 minutes and started six under the build's mark (threat 9 at first, 18 by the end).
- All 6 deaths came the same way: the truck was called around threat 26 (a boss it could not stop 3 times, hurt twice, the crowd once) and the pig died in the 30 seconds it takes to come. That is the open item on how late the call is, not the start.
- The order sat at 4 of 5 parts for 38 runs at the Junk Bazaar, then went to the Rust Flats for Rust Barons reputation (the Rocket Throat blueprint) and was done three runs later. Whether it could have gone for the reputation sooner is not looked into yet.
