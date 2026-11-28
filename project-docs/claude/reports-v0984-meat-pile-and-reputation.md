# Two reports after v0.9.84: the meat pile, and an order that waited for reputation

Written 2026-11-22. Both were owed from the issues survey (D3 and G2). Sources: the v0.9.81 and v0.9.83 logs (one truck, 217 runs, 18 hours), the v0.9.77 logs, the code, and a probe that runs the game's own kitchen (`dev/meat_pile_probe.tscn`).

The reports change nothing in how the game plays. One fault found on the way is fixed in v0.9.85 (section 1.5).

## 1. The meat pile (D3)

### 1.1 The answer

- **In play the pile cannot sell. It grows five to six times faster than the smoker empties it.**
- It is only emptied by not bringing meat home: about 19 hours parked, or about 390 runs with nothing new sauced.
- It is worth roughly **60 million Sprinkles** at the counter, give or take a third. The bank at the time was 30.6 million.
- It does not spoil. Only raw meat does.

### 1.2 Where the meat went on this truck

| Where | Cuts | Sprinkles | A cut |
|---|---|---|---|
| Eaten in the field by the Shoggoth (its fee, 1 in 5) | 769,547 | 0 | 0 |
| Down the Shoggoth Hatch, raw | 2,732,745 | about 4.6 million | 1.7 |
| Smoked and sold | 107,379 | 19.1 million | 178 (about 450 in the last half hour) |
| Sauced and waiting (the pile) | 263,434 | not sold | |
| Raw and waiting | 36,192 | not sold | |

Of the cuts that came home, 87% went down the hatch at about a hundredth of what a smoked cut fetches, 3% were smoked, and 8% are the pile.

The truck's Sprinkles came from: meat sales 38%, materials sold past the storage cap 29%, cats 25%, the hatch 9%.

### 1.3 Why

Three stages, each with its own limit, and deep runs outrun two of them.

| Stage | What limits it | On this truck |
|---|---|---|
| A run brings raw cuts | Kills and each mutant's loot weight | Median 1,660 a run in the v0.9.81 session; 18,010 in the v0.9.83 session (threat 38 to 47) |
| The pots sauce it | Pots x 60 cuts a batch, by the Kitchen's level | 8 pots, a batch every 58 s: about 29,800 cuts an hour |
| The chef keeps an hour of raw for the pots | The rest goes down the hatch, the cheapest first | Raw sat at about 35,600 |
| The smoker smokes it | 680 cuts a load at the top level (16). One load a run, done in the first 90 s however long the run; one load every 3 minutes between runs | About 7 runs an hour: about 4,800 cuts an hour |
| The counter sells it | Nothing: smoked meat sells at once | |

- The pile grew from 172,075 to 263,434 in 3 h 19 m: about 27,500 an hour.
- The smoker is at its top level. A level is 40 cuts.
- The chef sauces the dearest raw cuts first and the smoker takes the dearest sauced cuts first. So the pile is the middle: in the probe, 62% ribs, 30% brisket, 9% belly. Drumettes and shanks are never sauced at all at this depth.

### 1.4 What it is worth

The save itself was not read (only the logs are shared). The estimate:

- The probe ran 84 deep runs through the same kitchen (Kitchen 14, Smoker 16, Counter 16, parked at the Junk Bazaar, cuts from threat 36 to 45). Its pile came to 265,020 cuts worth 161 a cut, while a smoker load fetched 307 a cut: the pile is worth about half as much a cut as what is being sold.
- In the real session a load fetched about 450 a cut (2.27 million Sprinkles in the last 31 minutes, seven or eight loads).
- So about 235 a cut, about 62 million for 263,434 cuts.

### 1.5 A fault found on the way: the pile cost time (fixed in v0.9.85)

- Every batch of sauce made its own lot of 60 cuts or fewer, and lots were never put together. The probe's pile of 265,020 cuts was 5,217 lots; only 32 of them differed in anything but their size and freshness.
- Each time the smoker was loaded every lot was sorted, and the price was worked out afresh for each comparison.

| | Before | v0.9.85 |
|---|---|---|
| Lots in the pile | 5,217 | 32 |
| One load of the smoker | 616 ms | 0.2 ms |
| Saving the game (the meat's share) | 53 ms | 1.3 ms |
| Catching up after two hours away | 19.4 s | 0.6 s |

- **The deep run of v0.9.84 missed this**, because its truck had no kitchen. With a long career's kitchen and pile added, v0.9.84 fails it (four frames of over a second in six game minutes, each a run coming home). v0.9.85 passes.
- The probe's outcome is the same before and after to the Sprinkle or two: 56,440 cuts sold, 1,162,980 down the hatch, the pile worth 42,793,874 against 42,793,854.

### 1.6 What could be done about the pile itself (not decided, nothing built)

Each of these changes how many Sprinkles a deep run makes, which the issues survey left as it is (A5). They go into the next survey.

1. **Leave it.** The pile is a reserve that only empties when you stop. It no longer costs time.
2. **The smoker keeps going through a run:** a load every 90 s, where now it is one load a run. A six-minute run would smoke four loads. Meat income in runs goes up about four times.
3. **The chef stops saucing** when the pile is more than the smoker can get through in a set time. Ingredients are saved; more raw meat goes down the hatch.
4. **Sell the pile wholesale:** a button, at a share of the counter price.
5. **A bigger smoker:** more levels, or a size that follows your best threat.

## 2. Could the order have gone for reputation sooner? (G2)

### 2.1 The answer

**Yes: about three hours sooner. Nothing was in its way but the order of the plan's steps.** That step order has since changed (v0.9.84), so this exact wait cannot happen now. A milder form of it remains for keystones.

### 2.2 What happened (v0.9.77 logs, 17 November)

- Runs 61 to 110 (50 runs, 3 h 50 m) all went to the Junk Bazaar for "parts with the rolls it asks for". The count went 0, 1, 2, then stood at **4 of 5 for 38 runs** (11:54 to 14:50).
- When the fifth came, the order went to the Rust Flats for Rust Barons reputation, 34 of 400, for the Rocket Throat's blueprint. **Three runs and 21 minutes** later it had the level, bought the blueprint for 360 favor and crafted the exotic.
- The Rust Flats was open the whole time (the order went there without opening anything), and the kit reached threat 22 to 26 there.

### 2.3 Why it waited

- An order's plan was a fixed list: stills, set pieces, lane parts, **rolls**, keystone, **exotic**, mutations. The 8-Ball works the first step that is not done.
- Rolls were a chance drop with no end in sight. The exotic's reputation was certain work of a known length. The list put the chance step first.

### 2.4 What the three hours cost

- Less than it looks. The exotic was crafted and **not worn**: the build wore five Hellmouth pieces by then, one of them in the nozzle slot, and the plan does not put an exotic on where that would break the set. The last two runs of the session were flown with the same kit (peak DPS 9,904, then 9,919).
- So the reputation trip was owed by the plan but did not make the kit stronger that day.

### 2.5 Where this stands now

- **Rolls are never farmed** (v0.9.84): the hands buy them. The step that held the order for 38 runs is skipped.
- The list is now: stills, set pieces, lane parts, **keystone**, **exotic**, mutations. A keystone is still a chance drop, and still ahead of the exotic's certain work. A keystone drops anywhere from its threat, so runs for the exotic's reputation could find it as well as runs at the build's home.
- **Suggestion, not built:** take the exotic's step before the keystone's. It belongs with the loot overhaul, which redraws these steps anyway (with materials-only drops a build's plan becomes a list of materials and where each drops).

## 3. Two loose ends from the v0.9.83 logs

- **Run 196 started at threat 0** at the Sewer Delta, where the best was 40. Explained: it was not an 8-Ball run. It was started by hand nine seconds after the game opened, with the Map's START THREAT dial at 0. (It is also the run in which the hands dressed the pig 87 seconds in, fixed in v0.9.84.)
- **Five runs with ten seconds under 60 fps and no loot burst.** Still open. In the worst of them (35 fps at threat 38) no part dropped in those ten seconds, so it is not loot. Every one is at threat 34 to 44 with about 20 mutants up and frames up to the old logger's ceiling. It will be measured when the lab flies fully mutated kits at depth for the score.
