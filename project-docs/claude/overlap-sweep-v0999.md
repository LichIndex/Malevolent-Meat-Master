# Overlap sweep (v0.9.99)

Two sweeps of sets, keystones, exotics, behaviors, lanes and affixes for effects that do the same job. Nothing has been changed in the game yet. The full lists are tabs in the combinations sheet.

- Sweep 1 (tabs "Overlaps", "Overlaps by build", 282 rows): where the game keeps only the strongest of two.
- Sweep 2 (tabs "Shared sums", "Shared sums by ad", "Shared sums by build", 686 rows on 566 builds): where the game adds effects into one sum or cuts the sum off at a cap, so the second one adds little.

# Sweep 1: the strongest wins

## How the game adds things up
- Set, keystone and behavior mechanics with the same key: `EffectMechanics.merge_max`, so the strongest wins.
- Close-range bonus (`near_pct`): strongest of nozzle and behaviors (game_state ~4377, run.gd 888).
- Slows: strongest wins, capped at 80% (run.gd ~1157–1170).
- Stuns: the longest wins, except Tesla 3 `stun_on_shield_break`, which overwrites (`e.stun = float(...)`, run.gd 1155).
- Damage bonuses add; Marked multiplies.

## Dead in a build
- **Bug:** Tesla 3-piece cuts longer stuns short to 1 s (with Hard Glow, Rocket Vent, Cracked Open, Slip, Storm Line, Static Field): 36 builds. Fix: `maxf`.
- Deep Fryer 3-piece (+150% within 220) does nothing with Feeding Frenzy (+220% within 280) or a Bloom nozzle: 42 builds plus Bloom builds.
- Glacier 3-piece slow (30%) does nothing with a slowing exotic (Fried Stiff, Greased Feed, Slick, Tar Pit, Radiation Sickness). With Glacier or the Freezer, Fried Stiff is nearly dead too.
- Freezer and Hot Plate slows: partly covered by the same exotics.
- Can Opener: half-dead with Fry Basket and Gusher (Clarified and Ferment are already Skip).
- Hellmouth 4 makes Never Dries' reset and Half-Life's duration matter only outside the cone.
- Gatling Drum: Bandolier 3 and 4 do nothing (the set still flies for the mount).
- The Chilling behavior is wasted under Glacier. Freezer's 15% break is wasted with Culling.
- Potluck with Contagion or Glow: the same job twice.

## Same job across pieces (design)
- Five set pairs share one five-piece effect: Bandolier/Moonshine Run, Boiler Room/Hellmouth, Deep Fryer/Grease Fire, Glacier/Slow Cooker, Meltdown/Tesla.
- Long Shot, Second Helping and Fresh Tank have the same shape since v0.9.42 dropped their conditions. The balance.gd comments still describe the old conditions.
- Four five-piece perks are "makes no heat".
- Flare-up and Hot Handle are both "x2 on what is close".

## Name clashes
- "Battered": Deep Fryer 4-piece and the Deep-Fry Crown.
- "Critical Mass": Meltdown 4-piece and the Half-Life Crown.

# Sweep 2: shared sums and caps

Method: the 36 ads' finished lab kits (five T5 set pieces, keystone, exotic, the ad's three affixes on every part, stills at 10) were computed with the caps on and with them lifted (`dev/pile_dump.gd`, `combo/sweep2.py`). Heat sums are worked at 60% heat. The "lands as" figures are arithmetic from the code, not lab flights.

## One cap (`Balance.CAP_*`, game_state ~4347 and ~4430)
- **Burn duration, +200%:** all 36 finished kits sit on the cap and 28 are over it (up to +346% uncapped). Sticky on seven parts is +157% alone. On those kits Hellmouth 3's +20%, Slow Cooker 2's +25%, the Thickener and most of Smoulder add nothing.
- **Fuel regen, +300%:** 26 of 36 over. Saddle Tank (+200%) plus Recycling on seven parts is +399%; a quarter to a third of the regen is thrown away.
- **Tank capacity, +300%:** 29 of 36 over. Saddle Tank builds lose a third to a half of their uncapped tank. Moonshine Run 2's capacity is dead on a Saddle Tank.
- **Stack damage, +350%:** 4 of 36 over (both Hellmouth ads at +487% and +411%, both Grease Fire ads at +372%). On Hellmouth, Potent and the Potency Mixer add nothing.
- Cooling, heat cap, flow, range, cone: no finished kit reaches the cap. The 30% heat floor is not reached either.

## One sum
- **Plain bonuses on every unit** (`flamethrower.unit_bonus`): Fever Grip, Boiler Room 3, Fan, Flash, each set's plain bonus (`set_bonus`), Fixated, Pent-Up, Primed, Dregs, swap bonuses and Searing are added into one bracket. Fever Grip is +300% at 60% heat, so next to it Boiler Room 3's +72% lands as +18%, Tesla's plain +112% as +28%, Dregs' +80% as about +14%. 42 Boiler Room + Fever Grip builds; 378 Fever Grip builds with a set whose plain bonus is +56% or more.
- **Extra damage on a burning mutant** (run.gd `_dot_tick`, `xr.enemy_bonus`, `xr.tick_bonus`): Crispy, Smelter, Dose (+400%), Radiation Sickness, Never Dries (+200%), Hard Glow, Overload, Slick, Opportunist, Critical Mass (Meltdown 4), Slow Cooker 3 and 4 and the Stoker igniter are added into one bracket per mutant. Next to a +400% exotic, Opportunist's +90% lands as +18%, Critical Mass's +50% as +10%, Slow Cooker's +70% as +14%. 50 Meltdown or Slow Cooker builds with a +200% or bigger exotic.
- **Conditional affixes** (Searing; far, close, elite lines): divided by the build's stack damage (`COND_AFFIX_POOLED`). On a +300% build Searing's +38% lands as about +9%.

## Multiplies (not redundant)
Close-range, far, elite, five-piece effects, flare, Marked, Double Distill, Flashpoint, Cracked Open and the exotics' volley multipliers (Redline, Forge Blast, Seasoned Oil, Fry Station, Lance) are each their own multiplier. Pairs from different groups stack fully.

## Dead picks on the lab kits
- 9 of the 36 lab kits wear a behavior that does nothing under Flashpoint (Opportunist x5, Chilling x3, Spreading x2): deep_fryer_lard, grease_napalm, grease_thermite, whole_hog_napalm, whole_hog_thermite, meltdown_hooch, tesla_hooch, bandolier_thermite, last_call_rad. The in-game ads ask for no behaviors, so players are not misled, but those kits' lab figures were flown with six live behaviors.
- Anvil alone measured +0.0 on all 36 ads (it needs Fixated).
- Primed measured +0.2 threat on average: a finished kit fires 100+ units a second, so its 25 units last a quarter of a second. Primed, Pent-Up, Steady Aim, the Accumulator and Glacier 4's Cold Start all share the "stop, then burst" job.

## Cancels found on the way (for the Skip list)
- Gusher (Lard adds no heat) with Fever Grip (18 builds), Boiler Room or Hellmouth (12 builds): with Lard as the only fuel the gun never warms. The synergy tab had these as Weak.
- No-heat five-piece perks with Fever Grip: Bandolier and Moonshine Run (72% of volleys), Potluck (36%), Test Kitchen (30%); Heat Sink holds the gun near half heat. 182 builds; works against, not a skip.

## Files
- `dev/pile_dump.gd/.tscn` (untracked in mmm2), `/home/claude/combo/piles/` (jobs, piles.json, mut_gain.csv), `/home/claude/combo/sweep2.py`.
