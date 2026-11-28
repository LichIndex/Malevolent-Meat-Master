# Malevolent Meat Master v0.9.42 — build notes

Release: branch `versions/v0.9.42` (commit 1769a29) in LichIndex/Malevolent-Meat-Master; GitHub Actions builds the Windows release. Development branch: `work/dev-0942`.

The full write-up, with every exotic's and every set's figures, is `claude/balance-pass-v0942.md` (`BALANCE_PASS_v0942.md` in the repo).

## What shipped

- **Exotics:** all 49 measured on a bench of four finished two-fuel builds and three seeds, then reworked or trimmed. Bench worth now +0.8 to +2.9 threat, mean +1.75. Rebuilt from scratch: Half-Life, Smelter, Battered, Parallel Circuit, Tenderise. Cut: Grease Bomb, Critical Mass, Tempered, Rendering.
- **Five-piece bonuses:** all eighteen sets have one, each worth +1.5 to +2.7. Eight new (Cold Snap, Sear, Seam, Heaped Plate, Eureka, Hot Handle, Prime Cut, One More Round). Blowoff, Second Helping, Fresh Tank and Long Shot changed; Flare-up resized. Effects are data in `Balance.T5FX_DEF`.
- **Showroom:** the same 36 builds measured again (T4 26.8, T5 30.2). The Ion Gel builds of Walk-In Freezer and Nutcracker wear Static Field.
- **Power split measured:** set bonuses 34%, keystone 23%, exotic 22%, affixes 21% (target 35/20/20/25).
- Save: `meatmaster_v0942_save.json`; a v0.9.41 save is offered for import.

## Lab finding to keep

Most runs end at a boss (about threat 25 to 27). Damage on ordinary mutants, cone width and reach move nothing; damage on elites and bosses, stuns, and fuel for builds that run dry are what count.

## Tests

- `tests/v0942_test.tscn`: 41 checks, all pass.
- Full suite passes except one check in `v0711_test` ("nozzles drop x4 there today"), which also fails on v0.9.41.
- Five older checks of the replaced five-piece conditions are marked retired.

## Rough edges

- A bench mean (12 runs) moves about 0.7 between seed sets.
- Exotic worth is build-dependent: little on Oven Mitts builds; stuns are worth +5 to +7 on Walk-In Freezer builds; Seeps Through adds +10.8 on Hot Plate Napalm.
- Juggler (three-fuel) builds get about a third of an exotic's rule; the bench leaves them out.
- Napalm on Test Kitchen with a Gatling Drum hangs the lab at threat 30; not fixed.
- Custom orders still allow two sets of four and two.
- Parked, not started: rig/flamethrower parts art, tanks wiring, battlefields, Smokehouse stand.
