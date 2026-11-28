# Play archetypes: survey 13 decisions, and the Crowd family sized (after v0.9.99)

Lab only. Nothing here is released, committed or pushed. All numbers are working numbers for review. Levels held at the balanced place (Junk Bazaar), the health place (Sewer Delta) and the armor place (Rust Flats). Four seeds unless it says two. A difference under one level means nothing on four seeds, under a level and a half on two.

## Survey 13: what was chosen

| Question | Choice |
| --- | --- |
| A1 The Detonator's engine | A death blasts a share of the dead mutant's full health into what stands near it |
| A2 The health place | Look for a piece that carries it there |
| B1 The Spreader's engine | Every burning mutant shares part of its stacks each second with its nearest neighbours |
| B2 Potluck's 2-piece | Stacks that move put fuel back |
| B3 Patient Zero and Heaped Plate | Redraft both and fly the candidates |

Also chosen in chat after survey 12: the Frenzy's heat part moves to Deep Fryer's 2-piece (see the lab round doc).

## The Detonator, sized

Grease on Hooch (goes up at half the burn), keystone on the igniter, today's pilot, no working exotic.

| Blast | Balanced | Health | Armor |
| --- | --- | --- | --- |
| 100% of the dead mutant's full health | 35.7 | 36.0 | 28.0 |
| 75% | 35.6 | 35.8 | 27.8 |
| 50% | 34.6 | 35.5 | 27.6 |

Working numbers: Grease 2 First Kill `weakest` 3.0 (the mutant with the least health left in the flame takes the volley +300%); 3 the blast `boom_hp` 0.75, `boom_r` 100; 4 `boom_r` 200; keystone Short Fuse `boom_half` 0.5 (a mutant blasts once, half its full health, when it falls under half health). What a blast kills blasts too, a tick later.

Each piece against the kit without it (balanced, health): First Kill 1.1, 4.9; the blast 3.8, 1.8; its reach 2.5, 1.4; Short Fuse 1.8, 3.8.

Flown on the way (two seeds, on a kit with the blast at 100% and no first-kill piece, 33.5 and 28.1): First Kill at +100% 0.7, 1.7, at +300% 2.6, 5.9; Short Fuse at 25% 1.6, 2.9, at 50% 1.7, 3.7; a kill puts 3 fuel back -0.6, 0.3; a blast finishes what it leaves under 20% or 35% of its health -0.3, -0.7 and 0.2, 0.2; each link of a chain blasts half again as hard 0.9, -0.4; an elite's blast three times the size 1.7, -0.7. Exotics: Fireball 0.8, -0.6 (and -0.1, 0.0 on the sized kit); Flashbang 0.2, -0.7; Door-Kicker -0.9, -1.7; Kick 7.7, 12.1 (the kit then holds 41.2 and 40.2).

Open: the five-piece (Grease has none) and an exotic.

## The Spreader, sized

Potluck on Napalm (a mutant already alight takes two stacks from every unit), Plague on the igniter, today's pilot.

| Share a second | Balanced | Health | Armor |
| --- | --- | --- | --- |
| 25% | 34.6 | 35.9 | 27.6 |
| 35% | 35.1 | 36.3 | 27.8 |
| 40% | 35.7 | 36.3 | 27.9 |
| 50% | 36.0 | 36.3 | 28.2 |
| 25%, no exotic | 33.9 | 35.7 | 27.9 |

Working numbers: Potluck 2 `pk_fuel` 0.2 (a unit of fuel back for every five stacks that move); 3 `pk_share` 0.35 to the 4 nearest within 100 px, a shared stack is not shared again; 4 reach `pk_share_r` 150, `pk_share_n` 8; five `pk_hot` 1.0 (shared stacks hit twice as hard); keystone Carrier `carrier` 1.0, `carrier_n` 3, `carrier_r` 100 (a volley's stacks also land on the 3 nearest mutants); Plague as today.

Each piece against the kit without it, on the 25% kit with no exotic: fuel 4.0, 4.9; reach 1.4, -0.1; shared stacks twice as hard 1.4, 0.5; Carrier 2.0, 1.4.

Exotics on a smaller kit (two seeds): Ferment 5.3, 2.4 (the Blanket's); Plague 3.3, 2.8; Never Dries 1.9, 2.5; Contagion 0.3, 0.2. Heaped Plate as today 0.2, 0.7. Carrier at 50% to the 2 nearest 1.2, 1.3.

Not settled: with Plague on the igniter, Carrier flew as a set line (the lab rode it in the 4-piece), not as a keystone part. On another slot a keystone costs its lane, and that cost has not been flown for this kit.

## Kick

Every 50 units of Hooch, everything in the cone takes 36 extra stacks and a 0.4 second stun. Its worth follows flow: nothing on the Furnace (13 units a second), 7.7 and 12.1 on the Detonator (about 40 units a second, a kick nearly every second). The Hunter was sized with it.

## Lab notes

- Engine, inert in shipped content: `boom_exec`, `boom_chain`, `boom_half`, `weakest`, `carrier` (`scripts/run/run.gd`), `pk_hot` (`scripts/run/run_set_rules.gd`).
- Tests: `tests/arch_state_test` 24 checks (blast, Short Fuse, First Kill, Carrier; the sharing has no check yet). `tests/v0966_test` counts the places that add stacks and name themselves: 19 with the sharing (it was 18). Full suite: 141 of 143 pass; `display` and `v04` are the old failures.
- Flights: `tools/balance/arch_crowd.py`, stages fourth to sixth.
- The branch `lab/archetypes` is not committed and not pushed.

## Asked in survey 14

- A1, A2: the Detonator's four rules; its five-piece and exotic (recommended: draft and fly candidates).
- B1, B2: the Spreader's five rules; its exotics on Napalm.
- C1: Kick (recommended: a floor between kicks, sized in the lab).
- D1: the next family (recommended: Ground).
