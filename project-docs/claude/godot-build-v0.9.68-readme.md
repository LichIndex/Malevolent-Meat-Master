# Godot build v0.9.68: Last Call Rad, Cracked Open and the mutation audit

Two fixes left over from v0.9.67, then the audit of Spreading and the stacks gear places (`tools/balance/mut0968.py`, 280 runs; the tables are in `tools/balance/results/mut0968_report.md`).

### Last Call Rad

It was the lowest of the 36 finished builds. It now wears the **Flashpoint** keystone (was the Gatling Drum) and the **Half-Life Altar** exotic (was Critical Mass, which added nothing). Four seeds: 26.5 to **29.3**. On the Showroom's two seeds it holds 29.7, so no finished build is under 28.5 any more. Its haul bonus is untouched.

### Cracked Open: changed, not fixed

Armor Thermite breaks now also **cracks 30% of the armor off everything within 160 px** (half that on a boss). In the lab that is worth +0.2 to +0.9 threat on the three kits that wore it, which is inside the spread between seeds. Nothing else moved it either: a longer or stronger +200%, the bonus kept on bosses for good, more bite on armor under half, a wider or longer stun (about 200 runs, `fix0967.py` round5 and round6; only the last round's table was kept). Two things the lab did show:

- **Its +200% is added to the build's other bonuses, not multiplied.** A finished build already carries a large pile of bonuses there, so the exotic's is a small slice of it.
- **It pays after the armor is gone**, and on Hot Plate's and Bandolier's home maps armor is about nine tenths of the damage dealt.

It needs a new rule, not new numbers. That is a design choice for a survey.

### The mutation audit

Ten finished builds, each flown with one mutation on one part, against the same build without it (two seeds, bosses on):

| Mutation | Threat gained (mean of ten) | Builds moved a point or more | Share of the build's damage it becomes |
|---|---|---|---|
| Fixated | **+1.1** | 3 (Hellmouth Napalm +3.2, Grease Napalm +3.5) | (a multiplier) |
| Chilling | +0.3 | 2 | (a slow) |
| Spreading | -0.1 | 2 | 7.8% |
| Toxic | -0.1 | 0 | 0.8% |
| Volatile | -0.1 | 1 | 5.8% |
| Pent-Up | -0.2 | 1 | (a multiplier) |
| Marked | -0.2 | 2 | (a multiplier) |
| Overkill | -0.4 | 2 | 2.7% |
| Backfire, as the pilot played it | **-3.3** | 4 (Freezer Napalm -15.9) | none |
| Backfire, pilot cooling as usual | 0.0 | 0 | none |

1. **Eight of the nine mutations are worth nothing on a finished build.** Only Fixated pays, and mostly on builds that hold one fuel on the trigger.
2. **Spreading, Volatile and Overkill do move damage** (8%, 6% and 3% of everything dealt) **and it buys no threat.** They land on the crowd, and the crowd is not what ends a run: the boss is. This is the same finding as the channel lab from the other side.
3. **Turning them up does not help.** Toxic and Volatile at five times their strength: -0.2 and +0.2. Spreading at five times copies a dead mutant's whole burn onto two more; the stacks multiply and 12 of 20 runs ground to a halt, so that one is not a number, it is a warning.
4. **Backfire was costing 3.3 threat levels because of how it was flown.** The pilot (the Shoggoth's too) rode the heat into the lockout to set the blast off, and the lockout is worth far more than three stacks. **Fixed: it now cools as usual with Backfire worn**, which makes Backfire worth exactly nothing instead of a loss.
5. **Gear stacks: one build of ten has any.** Tesla Ion's ARC places 44% of its damage as chained stacks. Freezer Napalm deals 44% as blasts. The other eight have no gear stacks at all.

### What is open

- Cracked Open needs a redesign.
- The mutations need a decision: make them matter against bosses, make them matter earlier (they may be worth more on unfinished builds; the audit only flew finished ones), or leave them as flavour.
- Still open from before: multipliers for stack ticks, the Saddle Tank holding single-tank builds back, about 25 orphan mechanics, unused parts drawings, part icons.

## Where things are

- Lab: `tools/balance/fix0967.py` (round5, round6, confirm2, `refresh ID`), `tools/balance/mut0968.py` (run, backfire, report).
- Showroom builds: `tools/showroom/builds0968.json` (`python3 tools/showroom/make_ads.py builds0968.json`).
- Cracked Open: `x_crackstun_cut` in `run_exotic_rules.gd` `shell_broke`; numbers in `tools/balance/results/bal0942_final_numbers.json`, words in `tools/exotics/make_table.py` (which writes `scripts/data/exotic_table.gd`).
- The pilot: `LabBot.ride_backfire` is now false.
- Tests: `tests/v0968_test.gd` (6 checks).
