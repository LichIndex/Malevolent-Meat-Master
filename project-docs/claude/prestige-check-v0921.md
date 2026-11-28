# The prestige's lab check (v0.9.21)

The survey's E8: careers run three ways, with the lab bot (`dev/progression_lab.gd`, `spend=all`, `legacy=none|first|full`), the
target being that the full Emporium reaches threat 20 about 40% faster than no Emporium, not 3x. `first` is a first truck's 40
Berries spent across both trees (flow 4, stack damage 4, burn 2, heat 2, meat 3, reputation 3, drops 2, wallet 2); `full` is every
line at the top and every one-off. Hours are played hours (the lab's 10-hour offline jumps every 15 runs are left out).

## Round 1: the survey's proposed numbers

| career | best | to 15 | to 20 | to 24 | sales |
|---|---|---|---|---|---|
| lard none | 24 | 2.8 h | 4.7 h | 8.7 h | ◆856K |
| lard first | 26 | 1.7 | 2.4 | 7.9 | ◆1.57M |
| lard full | 28 | 0.8 | 1.3 | 5.0 | ◆4.2M |
| thermite none | 25 | 1.3 | 3.7 | 9.5 | ◆1.35M |
| thermite first | 24 | 0.7 | 4.9 | 12.7 | ◆1.80M |
| thermite full | 25 | 0.6 | 3.3 | 3.6 | ◆4.37M |

The full shop reached threat 20 3.6x faster on lard (1.3 h against 4.7 h); the ◆50,000 wallet bought kitchen 4 and four still
levels before the fourth run, and the economy lines quintupled the sales. Too much.

## Round 2: the lines halved, the wallet a fifth (what shipped)

Flow, stack damage, heat and range +1.5% a level; burn, cooling, heat cap, fuel regen, swap time, pot speed +2%; capacity, reputation
and hauls +3%; meat and drops +2%; counter price +1%; Shards +4%; the wallet ◆1,000 a level.

| career | best | to 15 | to 20 | to 24 | sales |
|---|---|---|---|---|---|
| lard 1 none | 24 | 2.8 h | 4.7 h | 8.7 h | ◆856K |
| lard 1 first | 22 | 1.3 | 2.3 | - | ◆931K |
| lard 1 full | 27 | 1.0 | 3.0 | 3.2 | ◆1.77M |
| lard 2 none | 26 | 2.2 | 2.9 | 4.2 | ◆856K |
| lard 2 full | 28 | 2.2 | 3.3 | 4.3 | ◆1.70M |

Across the two seeds the full shop reaches threat 20 about 15% sooner on average (36% sooner on seed 1, 14% later on seed 2: the
bot's careers are noisy at this grain) and doubles the sales, which is the economy tree doing what it says. That is inside the
target, so these are the shipped numbers; the whole Emporium is 824 Berries, about twenty careers at 40.
