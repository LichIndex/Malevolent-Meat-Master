# Sets: what the ten do, and what new ones could do (v0.9.38)

A scan of every set in the game against everything else a run contains, then twelve candidate sets, each built around something no set does today. Nothing here is in the game. No numbers are proposed; a candidate that goes ahead gets its numbers from the lab.

## 1. The ten sets by what they do

Every set has seven pieces, bonuses at 2, 3 and 4 pieces, a per-piece plain bonus that grows with tier, and a T5 effect shared with the other set of its style.

| Set | Style | 2 pieces | 3 pieces | 4 pieces | What it rewards |
|---|---|---|---|---|---|
| Deep Fryer | Brawler | +25% raw meat from kills; +40% stack damage | +150% within 220 px | Battered: +8% a stack on close mutants, to +300% | Standing in the crowd |
| Grease Fire | Brawler | +60% stack damage | Burning kills splash 2 stacks | Kills explode for 6 stacks, 120 px | Chain kills in a pack |
| Meltdown | Lancer | Aging 25% faster, +20% vs elites, +20% far | +25% vs elites and bosses | Critical Mass: 30+ stacks of one fuel, +50% from every burn | One big target |
| Tesla Coilworks | Lancer | +30% vs shields | Shield break stuns 1 s | Arc: hits chain to 6, chained stacks +100% | Shielded crowds |
| Boiler Room | Furnace | Heat cap +25%, +35% stack damage | +1.2% per 1% heat | Pressure Cooker: 3 s without lockout at 100%, +50% flow | Riding the heat bar |
| Hellmouth (rare) | Furnace | +220% stack damage | +20% burn, +30% stack damage | Stacks don't expire in the cone | Holding the flame on |
| Glacier Works | Miser | Cools 50% faster | Burning mutants slowed 30% | Cold Start: idle time charges the next burst, to +200% | Short bursts with rests |
| Slow Cooker | Miser | +25% burn; tanks refill while idle | Stacks outside the cone +45% | Simmer: every 10th unit doubles; outside the cone +70% | Lighting and looking away |
| Bandolier | Juggler | +1 tank mount | Swap: +50% for 3 s | Quick Draw: a second swap within 1 s is free | Swapping often |
| Moonshine Run | Juggler | +25% capacity, swaps 25% faster | Swap: +25% flow for 2 s | Still Hot: every other unit also lands the last fuel | Two fuels on one target |

## 2. What the scan found

1. **Every set pays out in damage to mutants.** Thirty bonus lines, and twenty-nine of them are more damage, more stacks, or the heat, fuel and swap room to deliver them. The one exception is Deep Fryer's +25% raw meat.
2. **Seven of the ten carry a flat stack-damage line.** The v0.9.24 lab doubled those lines and builds moved 0.1 of a threat level. They read as content and do nothing a filter doesn't.
3. **Sets come in style pairs.** Five styles, two sets each, and each pair shares its T5 effect. A new set made the same way is a third Brawler or a third Miser set. That is how the game reached fifteen sets, and v0.9.24 retired five of them because each duplicated its style-mate.
4. **Things a run has that no set touches:**
   - **Fuel reactions.** Seven reactions and four combos. One keystone (Reaction Chamber) and one affix (Catalytic) raise their power. No set.
   - **The pig.** 10 HP, an armor pool, 1 damage per mutant that arrives. No set changes how much punishment a build takes.
   - **Armor.** Shields have Tesla. Health has most of the others. Armor has Thermite and nothing else.
   - **Fire that stays.** Pools, clouds and thrown blobs exist (one exotic, one behavior). No set is about the ground.
   - **Killing blows.** Nothing finishes a wounded mutant; every set adds damage from the top of the health bar.
   - **The run's shape.** The boss beat every five threat levels, the horn's ×3 meat window, the 30 s wait for the truck. No set cares what minute it is.
   - **What a run brings home.** Salvage, materials, exotic material, keystones, favor. One meat line on one set.
   - **Hard control.** A 30% slow (Glacier 3) and a 1 s stun on shield break (Tesla 3) are all there is.
   - **A second source of fire.** Everything comes from the muzzle.
5. **Two sets can be worn together** (4 + 3 or 4 + 2 in seven slots, less a keystone). Today both are damage sets, so the second one is just a smaller multiplier. A set whose point arrives at 3 pieces and isn't damage would make the second set a real choice.
6. **Flashpoint is the trap.** It lands a stack's whole burn at once, so any bonus that counts stacks on a mutant, or needs something still burning, does nothing under it. Twelve of forty ads wear it. Each candidate below says whether it survives Flashpoint.
7. **Code left from retired content.** Eighteen set and keystone mechanics still have code and no content using them (shatter, hit-vent, burning man, dregs, leftovers, molotov, kill refill, the ring nozzle and others). Some candidates could reuse them; they would need re-testing, since nothing has exercised them since v0.9.24 or v0.9.34.

## 3. Rules for a new set, drawn from the scan

- **It sits outside the five styles.** Any build can wear it. No shared T5 effect with an existing pair; it gets its own or none.
- **Its 4-piece bonus changes a rule.** A bonus that reads "+X% when Y" is a multiplier, and the game has thirty.
- **No flat stack-damage line.** The 2-piece is the first taste of the set's own function.
- **It says what it costs.** A new set's pieces displace pieces of the build's own set (corrected after the lab round: since v0.9.34 a set piece sits on the build's lane, so no lane part is lost). Giving up 2, 3 or 4 of a build's six set slots costs 0.7, 1.8 or 2.7 threat; see sets-lab-v0938. A utility set will measure lower on threat and must be judged on what it is for.

## 4. Twelve candidates

Names are placeholders. "Flashpoint" says whether the set still works under that keystone.

### Most distinct

**1. Test Kitchen (reactions).** Damage comes from reactions instead of stacks.
- 2: reactions can go off on one mutant twice as often.
- 3: a reaction's wait is per fuel pair, so three fuels on one mutant chain three reactions.
- 4: **Chain Reaction.** A reaction on one mutant sets the same reaction off on the nearest burning mutants.
- Differs from Reaction Chamber (which makes one reaction four times as strong): this makes them frequent and wide. Worn together they are the reaction build.
- Flashpoint: dead (nothing left burning to react). Engine: reactions exist; the spread is new.

**2. Hot Plate (fire on the ground).** The pig doesn't move, so the ground between the spawn edge and the truck is the fight. This set paints it.
- 2: fuel that hits nothing leaves a burning patch where it lands.
- 3: mutants crossing a patch pick up its stacks and are slowed while on it.
- 4: **Firebreak.** Patches that touch join into one fire that lasts as long as any part of it is fed.
- Rewards sweeping the cone ahead of a wave. The only set where missing is the plan.
- Flashpoint: works (patches apply stacks as hits). Engine: pools exist; patches from missed fuel and merging are new.

**3. Oven Mitts (survival).** The first set that makes the pig harder to kill.
- 2: the armor pool starts refilling after 1 s without a hit (2 s today).
- 3: a mutant carrying enough stacks when it reaches you does no damage. It arrives cooked.
- 4: **Flare-back.** A hit that would damage the pig instead throws a ring of your fuel around the truck (once every so many seconds).
- Designed as the 3-piece partner to a damage set: its second line is the point.
- Flashpoint: line 3 dies (no stacks carried); lines 2 and 4 work. Engine: all new, small.

**4. Carving Station (finishing).** Damage from the bottom of the health bar.
- 2: burning mutants under 25% health take double.
- 3: a kill passes its unspent burn to the nearest wounded mutant.
- 4: **Carve.** A burning mutant under 12% health dies on the spot (bosses under 4%), and its cut is always dropped.
- Shortens exactly the part of a fight the other sets leave long: Tumor Hulks and bosses. Pairs with a shell-breaker.
- Flashpoint: works. Engine: Overkill's carry exists; the execute is new.

**5. Whole Hog (the haul).** A set with no damage on it at all.
- 2: every kill drops its materials.
- 3: elites and bosses drop a second hoard (exotic material, Chemicals, a crate).
- 4: **Nose to Tail.** A run that gets out brings one extra crate for every boss killed, a tier above the run's salvage.
- Creates a farm kit and a push kit. Worn at a map the build outgears. Needs a ruling on how it meets the gear thin-out past threat 6.
- Flashpoint: works. Engine: drop tables exist.

**6. Last Call (the exit).** Built around the horn and the truck.
- 2: the horn's meat window pays ×4 (×3 today).
- 3: while the engine is catching, the gun makes no heat.
- 4: **Encore.** The horn can be sounded a second time: another wave, another window, another 30 s.
- A risk-for-meat set. Nothing else in the game makes the last minute a choice.
- Flashpoint: works. Engine: the horn and the window exist; a second horn is new.

### Distinct, with a caveat

**7. Trophy Wall (the boss beat).** Power that is earned during the run.
- 2: each elite killed this run adds a little to every stack until you leave.
- 3: each boss killed adds a lot.
- 4: **Open Season.** Bosses come every four threat levels instead of five.
- Starts a run weaker than any other set and ends it stronger. Caveat: it is a multiplier in the end, though one you have to live long enough to collect. Flashpoint: works.

**8. Pilot Light (a second fire).** Fire that doesn't come from the muzzle.
- 2: when you stop firing, a small flame keeps burning at the muzzle for 2 s at no cost.
- 3: every so many seconds a brazier lands at the foot of the cone and burns your loaded fuel.
- 4: **Standing Order.** Braziers fire when you fire, each with a share of your flow.
- Caveat: the most engine work of the twelve (a second emitter in the fire sim, on every fire quality), and it overlaps Slow Cooker's idea of fire working while you look away. Flashpoint: works.

**9. Potluck (contagion).** Burning mutants light each other.
- 2: a burning mutant passes a stack a second to any mutant touching it.
- 3: passed stacks count as landing, so they set off reactions.
- 4: **Patient Zero.** The mutant carrying the most stacks shares a part of them with everything near it every second.
- Rewards packing a crowd tight and feeding one of them. Caveat: sits near Tesla's chain, Spreading and Lard's Spatter; the difference is that it needs no aim and no death. Flashpoint: dead.

### Fills a gap, less new

**10. Nutcracker (shells).** Breaking a shield or armor pool bursts for a share of that pool onto the same pool of mutants nearby, and drops its material. Armor's missing set. Caveat: it is Tesla's shape (break, then something happens) pointed at armor.

**11. One Pot (one fuel).** Bonuses for each mount left empty, ending with the single fuel hitting every pool at its second-best multiplier. The opposite of the Juggler sets. Caveat: Can Opener and Fixated already stand here.

**12. Walk-In Freezer (hard control).** Slows stack into a freeze; a frozen mutant that dies shatters onto others. Caveat: an extension of Glacier Works' third line, and Glacier may be the better home for it.

## 5. Not proposed, and why

- **A third set for any style.** Finding 3.
- **A glass-cannon set** (no armor, more damage). A multiplier with a penalty.
- **A set for the Smokehouse** (cats, smoker, chef). Sets are worn on the gun; home bonuses belong to the yard and the Emporium.
- **A pig-health-as-fuel set.** Blood Line was this as a keystone and was cut in v0.9.34 for being worth less than a plain part on every build.
- **A movement set.** The pig stands at the truck.

## 6. Not covered

No candidate has been built or measured. Whether Whole Hog, Last Call and Oven Mitts are worth four slots is a question threat numbers can't answer alone; they need a measure of their own (haul per minute, deaths per run). Drop homes, blueprints, piece lanes and Showroom ads are left for later, as asked.
