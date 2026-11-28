# Malevolent Meat Master v0.9.71: the damage meter

Released 2026-11-16. Branch `work/dps0971`, tag branch `versions/v0.9.71`. Survey: `survey/dps0971`.

## What was asked

"Let's do the damage reads like a DPS meter from WoW. Readouts in text are not great. A DPS meter that is visible under the loot readout which runs through the fight and then also pumps out at the end."

## The survey's answers

| Question | Answer |
|---|---|
| A1 layout | Bars, with the boss's share marked by a thin white line; ALL and BOSS tabs |
| A2 what the bars are | Channels; a key flips to fuels |
| A3 what the numbers mean | Not answered; the recommendation was used: bar = share of the whole fight, number = damage a second over the last 5 s |
| A4 boss damage | ALL and BOSS tabs; a key flips |
| A5 how many bars | Top five and OTHER |
| A6 hiding it | A key shows and hides it; the game remembers. Not hidden by the small HUD |
| B1 at the end | Two meters side by side: the whole run, and on bosses |
| B2 the text lines | Dropped |
| B3 end figures | Total damage and average damage a second |
| B4 where it lives | The fight, the result screen, and the career journal keeps each run's meter |
| C1 colours | One fixed colour for each channel |
| C2 Shoggoth | The same meter when the Shoggoth flies |

## What shipped

**In the fight.** A panel under the loot readout. One bar a channel, biggest on top, top five and OTHER. Bar length is the channel's share of the whole fight. The number on each bar and the figure at the top right are damage a second over the last 5 s (sampled every 0.25 s). A thin white line in each bar is that channel's share of what bosses took. The wave line moves down to sit under the meter.

**Keys.** M hides and shows (kept in settings, `video/dps_meter`). N flips ALL and BOSS. V flips channels and fuels. All three are actions (`meter`, `meter_tab`, `meter_view`).

**At the end.** Two meters on the result screen: DAMAGE (total and average damage a second) and ON BOSSES (total). The two text lines are gone. A run with no boss damage shows one meter.

**The journal.** Each RUN entry carries `dmg` and `dmg_boss` (channel to whole percent, channels under 1% left out). The career log writes a "damage by run" block under the runs table.

## Code

- `scripts/ui/dps_meter.gd`: `DpsMeter`, a Control that only draws. `rows_for(tally, look, mark, rate)`, `short(v)`, `CHANNELS` (name and colour for each channel).
- `scripts/run/enemy.gd`: `tally_fuel`, `tally_fuel_boss`, `Enemy.fuel` (set by the caller before `apply_burn`, cleared after). Damage with no fuel set counts as `other`.
- `scripts/run/run.gd`: sets `Enemy.fuel` for the gun's tick and Flashpoint; `fuel_look()`; the result carries `fuels`, `fuels_boss`, `fuel_look`.
- `scripts/run/run_effects.gd`, `run_reactions.gd`: blasts and flashover name their fuel.
- `scripts/run/hud.gd`: `update_meter`, `meter_flip`, `fill_result_meters`.
- `scripts/autoload/game_state.gd`: `meter_shares`; `scripts/data/career_log.gd`: `meter_line`.
- `dev/result_shot.gd` also saves `meter_all.png`, `meter_boss.png`, `meter_fuels.png`.

## Colours

GUN STACKS orange, SET STACKS teal, EXOTIC STACKS yellow, REACTION STACKS violet, GEAR STACKS grey blue, SPREAD STACKS green, FLASHPOINT pale yellow, BLASTS red, REACTIONS magenta, EXOTIC gold, SET cyan, GEAR grey, OVERKILL brown, OTHER slate.

## Limits

- The fuel view counts only damage whose caller names a fuel: the gun's stacks, Flashpoint, blasts and flashover. Other sources (sets, exotics, gear, most reactions) show as OTHER there.
- `RunHUD.channel_text` is still in the code (older tests use it) but nothing on screen calls it.
- The journal keeps shares, not totals.

## Tests

`tests/v0971_test` (25 checks). Full suite: 110 tests ran, 0 bad lines.

## Open items carried over

Bandolier Thermite (weakest ad), weak mutations, Cracked Open short of par, orphan mechanics not placed on exotics, the Showroom pool of 60 and the kit re-search (parked with balance), art (parked).
