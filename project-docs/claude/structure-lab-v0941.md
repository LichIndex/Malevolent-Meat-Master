# The finished build: five set pieces, a keystone and an exotic (v0.9.40 lab)

**The new structure measures +1.8 threat over today's finished build** (29.9 against 28.1 over twelve Showroom builds). Nothing here is in the game yet; it is on the branch `work/exotics-lab-0940`.

## The structure

- A rig has seven slots. A finished build is **five pieces of one set, one keystone and one exotic**.
- Today a finished build is six set pieces and a keystone, and an exotic had to push a set piece out.
- **Each set's T5 effect is now its five-piece bonus.** Today every T5 piece of a set adds a chance (Flare-up, Long Shot, Blowoff, Second Helping, Fresh Tank). Now the effect needs five pieces worn, and each T5 piece among the five adds a fifth of it. Five T5 pieces give what six gave before (each piece's share is x1.2).
- The 2, 3 and 4-piece bonuses and the plain bonus from a set's four best pieces are unchanged.
- The eight sets outside the styles have no T5 effect today and so have no five-piece bonus yet.

## What each part of a build is worth

Twelve builds at T5 Malevolent, two seeds each, run whole and with one thing taken away (192 runs). Each build wore its first fuel's exotic with the best-measured rule. A figure is the threat lost when that thing is removed; about ±0.7 for one build, ±0.3 for the mean.
| Build | Today (6 set + keystone) | New (5 set + keystone + exotic) | Exotic worn | Exotic | Keystone | Set bonuses | Affixes | T5 over T4 |
|---|---|---|---|---|---|---|---|---|
| arc_lancer | 27.8 | 31.5 | Capacitor Sieve | +3.7 | +3.0 | +5.5 | +6.1 | +3.1 |
| boiler_furnace | 27.2 | 28.8 | Rocket Aorta | +1.6 | +1.7 | +3.1 | +2.7 | +1.9 |
| deep_fryer_lard | 30.2 | 31.9 | Schmaltz Aorta | +1.7 | +3.4 | +5.5 | +1.8 | +1.9 |
| fry_cook | 31.2 | 32.1 | Crackling Bellows | +1.0 | +4.2 | +7.4 | +4.5 | +4.2 |
| glacier_thermite | 23.9 | 25.3 | Forge-Heart Crown | +1.4 | +0.7 | +1.8 | +1.5 | +0.6 |
| grease_bomber | 27.0 | 31.1 | Schmaltz Aorta | +4.1 | +4.9 | +4.0 | +4.1 | +4.0 |
| hellmouth_furnace | 30.8 | 32.6 | Rocket Aorta | +1.8 | +5.5 | +6.9 | +5.4 | +5.6 |
| hellmouth_ion | 27.8 | 34.6 | Capacitor Sieve | +6.9 | +3.5 | +11.3 | +8.9 | +10.3 |
| meltdown_napalm | 28.7 | 28.0 | Bog Mitt | -0.7 | +0.2 | +1.4 | -0.1 | +0.4 |
| moonshine_run_fryer | 26.4 | 27.4 | Deep-Fry Throat | +1.0 | +1.8 | +2.1 | +3.1 | +1.1 |
| slow_cooker | 29.2 | 27.4 | Bog Mitt | -1.8 | -2.4 | +2.7 | +4.3 | -0.2 |
| tesla_rad | 26.6 | 27.9 | Half-Life Throat | +1.2 | +4.0 | +6.5 | +6.2 | +3.2 |
| **Mean** | **28.1** | **29.9** | | **+1.83** | **+2.54** | **+4.85** | **+4.04** | **+3.01** |

- **Set bonuses** means the five pieces swapped for plain T5 parts of the same lanes. **Affixes** means every affix removed (the same as dropping every part to Common). **T5 over T4** is every part one tier down.
- As shares of what the four build choices add together: **set bonuses 37%, affixes 30%, keystone 19%, exotic 14%.**
- The figures overlap (they add to more than a build gains over a bare kit), because the pieces multiply each other.
- Base parts are not in the shares: a kit of bare T1 parts cannot start a run at threat 20, so its worth can't be read on the same scale.

## Things this showed

- Two builds lose threat with their exotic (meltdown_napalm, slow_cooker: Tar pit), and slow_cooker also does better without its keystone. Those need a look before any build ships.
- hellmouth_ion gains 6.9 from Overload alone: that rule is oversized.

## Not done

- The Showroom's forty builds still describe six set pieces; each needs an exotic and a re-measured figure.
- The one-exotic limit (`Balance.EXOTIC_MAX`) is declared, not enforced.
- No tests, guide text or save handling for the new structure.

## Files

- `scripts/autoload/game_state.gd` (`compute_loadout`), `scripts/data/balance.gd` (`SET_FIVE`, `SET_FIVE_SCALE`), `scripts/data/set_db.gd` (the wording).
- `tools/balance/struct0940.py`; results in `tools/balance/results/struct0940_s1_*`.

## As shipped in v0.9.41

- The five-piece bonus, one exotic a build (equip, load and the loadout's sums), exotics at T5 with no flat bonus, and affixes at 86% of their roll are in the game.
- **Split A** (set bonuses 35%, affixes 25%, keystone 20%, exotic 20%) was the target. Affixes were cut 14% to reach their share; keystones were left alone (19% measured against 20%); the exotics were raised (see `EXOTICS_LAB.md`).
- **The Showroom** was rebuilt from scratch: 36 builds, two for every set, every fuel leading at least four (`tools/showroom/build_search.py`, about 900 runs). They average 26.3 at T4 and 27.7 at T5.
- Not re-measured after the last changes: the four-way split itself on the new builds.

