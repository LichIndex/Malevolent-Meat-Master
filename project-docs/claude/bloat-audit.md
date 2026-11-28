# Bloat audit (v0.9.7)

Every system the guide covers, checked for mechanics that do another system's job, currencies that exist for one purchase, and choices that rarely matter. Tank mods and the recalibration Library are already cut in v0.9.7, so they aren't listed.

Nothing here is changed yet. Pick what to cut and it goes into the next build, with save migration and a lab check where balance moves.

## How to read it
- **Overlap:** the job it shares with another system.
- **Cut:** what goes, and what (if anything) takes its place.
- **Cost:** the work, the save migration and the balance risk. Low, medium or high.

## Cut first (overlap is clear, cost is low)

### 1. Flux
- **What it is:** a currency from faction contracts.
- **Overlap:** its only use is tempering past +5.
- **Cut:** contracts pay Sprinkles and reputation only. Tempering +6 to +10 costs more Mutagen instead.
- **Cost:** low. An old save's Flux turns into Mutagen.

### 2. Favor
- **What it is:** a second number per faction. Every reputation point also earns a point of favor, which buys exotic blueprints and contract re-rolls.
- **Overlap:** it shadows reputation one for one. There are 15 factions, so that's 15 extra numbers.
- **Cut:** blueprints cost Sprinkles and need the reputation level (as now). Contract re-rolls cost Sprinkles.
- **Cost:** low to medium. The automation goal for favor goes, and saved favor is refunded as Sprinkles.

### 3. Whole-part reroll (done in v0.9.7)
- **What it was:** a reroll of all of a part's affixes at once.
- **Finding:** it had no button left; rerolling one affix and OPTIMIZE replaced it. The code was still there.
- **Done:** removed in v0.9.7. Nothing changes for players.

### 4. The targeted-loot pick
- **What it is:** pay Shards to make one slot drop four times as often at a map today.
- **Overlap:** an order steers farming by itself, and the loot filter decides what's kept. The pick is a third lever on drops.
- **Cut:** the daily featured slot stays as flavour; the paid pick goes.
- **Cost:** low. The 8-Ball's "buy the pick" step goes with it.

### 5. Order loadouts
- **What they are:** every order keeps a saved loadout of the best kit you own for it, kept up to date.
- **Overlap:** EQUIP BEST and PUT IT ON already put that kit on in one click. The auto-made loadouts crowd the loadout list.
- **Cut:** saved loadouts are only the ones you save.
- **Cost:** low. Old order loadouts are deleted on load.

### 6. Lures
- **What they are:** three items that make one group of cats come three times as often.
- **Overlap:** they're a small side choice on a side toy. The High-Five Machine and the new cats make the counter busier anyway.
- **Cut:** remove them, or fold them into one Catnip setting.
- **Cost:** low.

## Worth a decision (bigger wins, more work)

### 7. Two threat dials
- **What they are:** the heat dial per map (mutators and loot) and START THREAT (where a run begins).
- **Overlap:** both answer "how hard is this run?"
- **Cut:** one dial per map: the start threat. Each step up adds the heat dial's loot bonus.
- **Cost:** medium. The 8-Ball's threat logic and the lab's runs read both.

### 8. Fifteen factions
- **What they are:** one per map (minus the home map). Each has its own reputation, favor, recipe, rewards, tastes and fads.
- **Overlap:** the four map themes (balanced, armor, shield, health) already group the maps.
- **Cut:** four or five factions, one per theme, each owning three or four maps.
- **Cost:** high. Content, saves, contracts, the 8-Ball's reputation goals and the guide all change. The biggest single cut in mechanics-to-learn.

### 9. The kitchen's taste system
- **What it is:** three taste axes on every sauce, three dial upgrades plus Flavor Overdrive, fads every four hours, per-faction tastes, market fatigue, and a glut price drop.
- **Overlap:** fatigue and glut both lower prices when you sell a lot. The dials and fads add a puzzle on top of picking a recipe.
- **Cut:** a recipe's value is its value. Drop the taste dials, fads and fatigue, and keep one glut rule.
- **Cost:** medium. Five kitchen upgrades go and are refunded. Recipes keep their ingredients.

### 10. Six ways to put gear on
- **What they are:** EQUIP, EQUIP BEST, PUT IT ON (Showroom), WEAR ITS ORDER (crew), BEST FREE PARTS (crew) and saved loadouts.
- **Overlap:** EQUIP BEST with an order and PUT IT ON do the same thing. So do WEAR ITS ORDER and BEST FREE PARTS for a cat.
- **Cut:** one EQUIP BEST everywhere (for the order if there is one, else by power). Keep EQUIP and saved loadouts.
- **Cost:** low to medium, UI only.

### 11. Three upgrade tracks per still
- **What they are:** still level, tank level, and four attachment sub-slots with their own levels. Plots and expansions sit on top.
- **Overlap:** they all mean more fuel, or fuel that refills faster.
- **Cut:** one still level that raises regen and capacity together. Attachments become a single "tuning" choice per still.
- **Cost:** medium. The lab's fuel numbers need a re-check.

### 12. Seven refine actions
- **What they are:** upgrade quality, reroll an affix, OPTIMIZE, MUTATE, re-forge, temper, and lock.
- **Overlap:** temper and upgrade quality are both "make this part a bit better for a lot of resources".
- **Cut:** fold tempering into quality: Malevolent +1 to +10 as one more step of the same button.
- **Cost:** medium. Tempered parts keep their level.

## Leave alone (they carry the game)
- Sets, keystones, exotics and fuel reactions: these are the build choices.
- The Showroom: it's the map through the build space.
- Orders and the 8-Ball's goals: the main automation. But the goal list has 13 kinds; review it after the cuts above (favor, the targeted pick and Flux each remove a goal or a step).
- Crew expeditions: a separate loop that feeds the same loot.

## Suggested order
1. **One small build:** Flux, favor, the targeted pick, order loadouts and lures (1, 2, 4, 5, 6). These are mostly deletions with refunds.
2. **Then one at a time,** each with a lab check: one threat dial (7), the kitchen (9) and still upgrades (11).
3. **Factions last (8).** It touches the most, and it's easiest after the others are gone.
