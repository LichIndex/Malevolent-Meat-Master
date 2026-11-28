# Malevolent Meat Master v0.9.76: where it lasts

Released 2026-11-17. The decision taken from the v0.9.74 logs (option 1: start where the build survives).

The decision from the v0.9.74 logs: the 8-Ball starts its runs where the build you wear lasts.

- **Before:** every 8-Ball run started three levels under the best you ever reached at the place, whatever you wore. In the logged session that was threat 32 to 62: bitten at 10 s, the truck called at 21 s, 274 of 296 runs over inside 90 s, 53 deaths.
- **Now:** the Shoggoth remembers, build by build and place by place, the threat it was last forced home at: the pig died, was hurt, or met a boss it could not stop. The next 8-Ball run with that build there starts three minutes of threat (six levels) under that mark, so a run lasts about three minutes before it gets that deep. Never past the dial's top (your best there minus 3).
  - A lower mark is taken at once; a higher one half way. A death marks a level under where the pig died. A run forced home inside a minute never held there at all: its mark goes six further under.
  - A truck called at a threat (AUTO's, yours, a goal's) is no mark: it only says the build lasts that far, and can raise one.
  - A build it has not flown there starts at what the sheet says the kit holds. That estimate runs low for a finished build (it knows nothing of sets, keystones or mutations), which is the safe side: the first run sets the mark.
  - A build that lasts past your best starts at the dial's top, as before.
- **The log says why:** the 8-Ball's run line reads "(starts at threat 35: this build lasts to about threat 41 here)".
- **Your own choices stand.** Your runs start where your dial says. An instruction's START set to a number, COMFORT or HIGH is taken as written: HIGH is the dial's top whatever you wear, which is how every run started before.
- **A cold AUTO truck counts the run's own first boss.** With a build it has never beaten a boss with, AUTO waits four levels past the run's first boss. A run that started on a boss level (20, 25...) meets none there, but was counted as if it did, so it left at 24 and the build never learned. Found by the lab runs below: one build did ten such runs in a row.
- **A v0.9.73 memory loads.** Found by this release's test before it shipped: the new marks would have thrown an error on loading a save without them.

### In the lab (`tools/balance/pilot0976.py`)

Six Showroom builds, ten runs in a row each with the memory kept, a best of 55 at the place. Old rule: T5, truck ONLY WHEN HURT (60 runs). New rule: T4 and T5, ONLY WHEN HURT and AUTO (240 runs).

| | old rule | new rule |
|---|---|---|
| runs over inside 90 s | 100% | 2.5% |
| runs the pig died in | 65% | 8% |
| a run lasts (median) | 41 s | 4 min 5 s |
| kills a run (median) | 0 | 167 |
| parts salvaged a run | 0.2 | 49 |
| where runs start (run 4 on, median) | threat 52 | threat 19 |

- The old rule reproduces the logged loop: every run at 52, every run short.
- **Meat is the one number that does not clearly improve.** Meat banked a minute was 12,800 under the old rule against 7,000 under the new. All of the old rule's came from 2 of its 60 runs (a few kills at threat 52 pay hundreds of thousands); the other 58 banked nothing. The new rule banks on 221 of 240. START: HIGH on an instruction is there for a build you want gambling at the deep end.
- Not tested: builds with a mutation on every slot (the lab's Showroom kits carry none), and play by hand.
- Tests: `tests/v0976_test` (32 checks).

## Still open

- The crowd call (3 hearts down) is late for a pig bitten from the first seconds. Starting where the build lasts makes that rare, not impossible.
- The sheet's estimate still runs about 10 levels low for finished builds. It now also sets a new build's first 8-Ball start (the safe side), besides COMFORT starts and the career log.
- The lab should fly builds with a mutation on every slot (the user's direction); these runs did not.
- SCRAP SHOWN takes keystones by design; the player's keystone report was not reproduced and waits on his full log.
