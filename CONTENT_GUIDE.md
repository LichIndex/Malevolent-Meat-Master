# Adding content: effects, sets, lanes, keystones, fuels (and their fire) and mutators

Everything players collect is a **resource file** you edit in Godot's Inspector. You don't need to write code. Drop a new file into the right folder and the game loads it at startup.

```
content/effects/      one .tres per part effect (affix or behavior)
content/sets/         one .tres per set (its pieces and bonuses live inside it)
content/archetypes/   one .tres per archetype lane (v0.4): 3 per slot, each made at tiers T1-T4
content/keystones/    one .tres per keystone (v0.4): rare parts that break one rule
content/fuels/        one .tres per fuel and its still (v0.4)
content/mutators/     one .tres per endgame mutator (v0.4): Infested runs and the Gauntlet
content/tiers.tres    the tier table (v0.4): every slot's baseline numbers at T1-T4, and part costs
```

The game ships with 15 effects, 15 sets, 24 lanes, 8 keystones, 7 fuels and 5 mutators in those folders, so you can open any of them as an example. A folder whose name starts with `_` (for example `content/effects/_drafts/`) is ignored, which is handy for work in progress.

For a full list of what's in the game right now, see **CONTENT_CATALOG.md**.

---

## Add an affix (a number that rolls on parts)

Example: *Scorching*, +10–25% stack damage for Ion Gel only.

1. In the **FileSystem** dock, open `content/effects/`. Right-click it and choose **Create New → Resource…**, then search for **EffectDef** and pick it.
2. Name the file `scorching.tres`. The file name becomes the effect's ID unless you type one in the **Id** field.
3. In the **Inspector**:
   - **Label:** `Scorching`
   - **Kind:** `affix`
   - **Stat:** `potency_pct` (all the dropdown choices are listed under [Stats](#stats))
   - **Roll Min / Roll Max:** `0.10` and `0.25`. Percent stats use fractions, so 0.10 means 10%.
   - **Fuel:** `fuel_ion` (or `all`)
4. Save with **Ctrl+S**. The next time you run the game, Scorching can roll on crafted parts and salvage.

The in-game text is written for you ("Ion Gel: +18% stack damage"). Fill in **Text Format** only if you want different wording; it needs exactly one `%d` for percent stats, or `%.1f` for regen. Write `%%` for a literal percent sign.

**Quicker:** right-click an existing effect, choose **Duplicate…**, give it a new name, and change the fields.

## Add a behavior (a rare mechanic)

Example: *Ball Lightning*: every hit arcs to 3 more mutants.

1. Create an **EffectDef** in `content/effects/` as above, for example `ball_lightning.tres`.
2. Set **Kind** to `behavior`. The Inspector swaps the affix fields for the behavior fields.
3. **Label:** `Ball Lightning`. **Description:** `Every hit arcs to 3 more mutants.` (players read this)
4. Under **Mechanics (0 = off)**, set **Chain** to `3`. You can switch on as many mechanics as you like (see [Mechanics](#mechanics)).
5. **Min Quality:** `3` matches the built-in behaviors, which only roll on Mutated or Malevolent parts. **Roll Weight:** `1` is normal; `0.3` makes it rare.

A part can carry at most one behavior. A behavior rolls on 30% of the parts that meet its minimum quality (`BEHAVIOR_CHANCE` in `balance.gd`).

## Add a set

The easiest way is to **duplicate a set that's close to what you want**:

1. In `content/sets/`, right-click `grease.tres`, choose **Duplicate…** and name the copy, for example `butcher.tres`.
2. Open it. Set **Id** to `butcher`, or clear it to use the file name. Then set **Display Name**, **Color**, **Fuel** (or `all`) and **Drops At** (the destination where its pieces drop most, or `anywhere`).
3. **Pieces:** click each piece to open it.
   - **Clear its Id field.** A duplicated piece keeps the original's ID, and IDs must be unique. With the field blank, the ID is made from the set ID and the piece name (`butcher_cleaver_nozzle`).
   - Pick a **Slot**. The Inspector then shows only that slot's stats: flow for a fuel line, cone and reach for a nozzle, and so on.
   - Pick **Art** from the dropdown (any `part_<slot>_…` sprite in the art manifest). The game tints it with the set colour. Fuel lines are drawn as a hose instead, using **Hose Color** and **Hose Width**.
   - Give each piece a **different slot**, so all of them can be worn together. A set needs 4 slots for its 4-piece bonus to be reachable. Since v0.6.10 every shipped set has a piece for **all seven gun slots** (line, nozzle, chassis, pump, igniter, filter, shroud), so its pieces drop in any slot and players complete it in whichever slots suit their build; give a new set seven pieces too.
4. **Bonus 2 / Bonus 3 / Bonus 4:** each bonus has:
   - **Text:** what players read.
   - **Stat 1 / Stat 2** with an amount: for example `burn_pct`, `0.20`.
   - **Mechanics:** the same building blocks behaviors use.
   - **Fuel transformation** (usually on the 4-piece bonus): **Transform Name** renames the fuel while the bonus is active ("Frost Napalm"), **Transform Color** recolours its flames, and **Heat Mult** scales its heat (0 = runs cold).
5. Save. Pieces start dropping in runs, and the Workbench's **SETS** tab offers blueprints for them (30 Blueprint Shards each; breaking down set pieces gives shards).

To make it from scratch instead: **Create New → Resource… → SetDef**, then add pieces with **Pieces → Add Element → New SetPieceDef**, and bonuses with **Bonus 2 → New SetBonusDef**.

**Rare sets** (the **Rare** checkbox) come from the 5% "rare set" drop roll, and their blueprints stay locked until the player finds a piece. To also unlock a set's blueprints through faction reputation, add `"set_blueprint": "<set id>"` to a reward in `scripts/data/world_db.gd` (see the Glow Cult's level-4 Hellmouth reward).

## Add an archetype lane (v0.4)

A **lane** is a way to build one slot: a benefit with a drawback (Gusher: flow ×1.35, but +15% heat). Every lane is made at four tiers. The tier sets the baseline numbers (from `content/tiers.tres`); the lane bends them. Each slot has 3 lanes today, but any number works.

Example: *Firehose Nozzle*, a nozzle that reaches far and hits hard but runs hot.

1. In `content/archetypes/`, right-click `nozzle_lance.tres` → **Duplicate…** → `nozzle_firehose.tres`. Set **Id** to `firehose`. Always type the id for lanes: a blank id falls back to the file name, which already includes the slot.
2. **Slot:** `nozzle`. **Order:** `4` (lists sort by it; the lowest order in a slot is the lane every new game already knows).
3. **Display Name**, **Feeds** (the builds it suits, e.g. `Lancer`), **Plays Like** (one line), **Benefit** and **Drawback** (what the part card says), and **Tier Names** (the part's name at T1-T4; blank = "Firehose Mk 2").
4. **Primary Mult:** multiplies the slot's main stat (nozzle range, line flow, pump pressure, igniter burn, filter potency, shroud heat cap, tank mod capacity). `1.3` = 30% more; `0` = none of it (Siphon, Coarse Mesh).
5. **Stat lines:** lines **1-2 are benefits** and scale with the part's quality; lines **3-4 are drawbacks** and stay fixed (a Malevolent part has a stronger upside, never a smaller downside). Each line is a [stat](#stats), an **Amount**, and a **Step** added per tier above T1. Example: line 1 `potency_pct` 0.15 step 0.03; line 3 `heat_pct` 0.25.
6. **Mechanics:** a lane can switch on any [mechanic](#mechanics), e.g. Bloom's close-range bonus or Spool-Up's ramp.
7. Chassis only: **Mounts Set** fixes the mount count (Saddle Tank: 1); a `mounts_flat` stat line adds mounts (Rack: +1). Fuel lines: **Hose Color** and **Hose Width**. Other slots: **Art** (any `part_<slot>_…` sprite).

Players learn a lane's **blueprint** by scrapping a part of that lane (salvage drops all lanes). The Workbench crafts it at any tier up to the one their best threat allows (T2 at threat 6, T3 at 12, T4 at 16; `Balance.TIER_UNLOCK`). Saves store parts as `<slot>_<lane>_t<tier>` (`nozzle_firehose_t3`), so don't rename a lane id once players have it.

## Add a keystone (v0.4)

A keystone is a rare T4 part that **breaks one rule, with a hard cost**. It drops from salvage at **Min Threat** and up (more often in Infested runs), is never crafted, and can't be re-forged.

1. Duplicate a file in `content/keystones/`, set **Id**, **Slot**, **Display Name**, **Rule** (what it does) and **Cost Text** (what it costs).
2. Switch on its mechanic under the **Keystone mechanics** group (or any other), and add up to two stat lines (these count as costs: quality doesn't scale them).
3. **Weight** is how often it drops among keystones. **Primary Mult** works as for lanes.

The part id in saves is `key_<id>`.

## Add a fuel (v0.4)

1. Duplicate `content/fuels/fuel_rad.tres`. Set **Id** (`fuel_<name>`; saves store it), **Display Name**, **Order** (list position) and **Description**.
2. **Combat:** base **Dmg** per stack per tick, the **Mult Health / Shield / Armor** multipliers, **Burn** (stack duration multiplier), **Heat** per unit and the flame **Color**.
3. **Still:** **Still Name**, **Tank Name**, **Art Still** and **Art Tank** (sprite ids; add new ones to the art manifest, see ART_GUIDE.md), **Blueprint Dest** and **Blueprint Threat** (where and from which threat the still blueprint drops; blank destination = owned from the start), and the **Still build cost**.
4. **Fuel mechanics** belong to this fuel only: Rad Syrup ages (`age_bonus`), Fryer Oil fries its kills (`fried`). Any other mechanic works too.
5. **Fire look (v0.5)** sets how the fuel's flame looks and moves in the live fire. It's purely visual. Leave it alone and the fuel gets an ordinary flame in its **Color**; tune it to give the fuel a personality:

| Field | What it does | Examples |
|---|---|---|
| **Fire Palette** | flame colours, coolest to hottest (3-6). Empty = built from **Color** | Hooch: deep blue to cream; Thermite: red to white |
| **Fire Opacity** | how much light the flame adds; low = see-through | Hooch 0.75 |
| **Fire Smoke** | smoke colour; alpha = how thick | Lard: near-black, 0.85 |
| **Fire Liquid Color / Hot** | the liquid thrown out with the flame, cool and burning | Napalm: swamp green / pale lime |
| **Fire Speed** | muzzle speed in px/s at the base 500 px range (scaled with the gun's range) | Thermite 1640, Rad 920 |
| **Fire Spread** | jet spread in degrees at the base 24 degree cone (scaled with the gun's cone) | Thermite 12 (needle), Napalm 28 |
| **Fire Swirl / Turbulence** | how much it curls and churns | Ion 0.4 / 112 |
| **Fire Rise** | how fast hot gas rises; negative sinks | Hooch 420, Rad -60 |
| **Fire Cooling** | per second; higher = shorter flame | Thermite 2.76, Rad 1.55 |
| **Fire Drag** | air drag on the jet | |
| **Fire Soot / Smoke Fade** | smoke made as it cools / how fast smoke clears | Lard 1.08 / 0.81 |
| **Fire Liquid / Liquid Pulse** | liquid thrown out (0 = none) and blobs per second | Napalm 1.6 at 3 per second |
| **Fire Liquid Fall / Weight / Burn / Fade** | how fast it drops out, how hard it drags the flame down, how hot it burns, how fast it burns away. Liquid that lands pools and keeps burning | Napalm burns away slowly (0.22) |
| **Fire Pops** | droplets that burst into flame | Fryer Oil 1.0 |
| **Fire Crackle** | electric arcs through the hot part | Ion Gel 1.0 |

Check it in a run, or faster with `tests/fire_demo.tscn` (see README, Tests), for example `-- fuels=fuel_mine,fuel_lard swap=2`.

Fuel-only affixes and set bonuses pick the fuel from the **Fuel** dropdown, which lists every fuel file.

## Add a mutator (v0.4)

Mutators make the endgame harder and richer. Infested runs (past threat 21, `EndgameDB.INFESTED_FROM`) add one per level; the weekly Gauntlet uses three.

1. Duplicate a file in `content/mutators/`. Set **Id**, **Display Name**, **Description** and **Weight**.
2. **Mutants:** extra per-level growth for each pool (`armor_growth` 0.06 turns ×1.24 into ×1.30), **Count Mult**, **Health Mult**, **Elite Mult**, and **Shield Regen Delay** (shields refill after this many seconds unhurt).
3. **Gun:** **Cool Mult** (Heat Wave: 0.7).
4. **Rewards:** **Quality Bonus** (extra salvage quality per mutator) and **Mutagen Mult**.

## The tier table (v0.4)

`content/tiers.tres` holds every slot's baseline at T1-T4: line flow, nozzle range and cone, chassis mounts, pump pressure, igniter burn, filter potency, shroud heat cap and cooling, tank mod capacity, and the Energy Sprinkles **Cost** to craft each tier. Every lane part is built from it at load, so changing a number here re-tunes all three lanes of that slot at once. T0 starter parts stay in `scripts/data/item_db.gd`.

---

## How things combine

- **Stats add up.** Two +10% burn duration sources give +20%.
- **Mechanics don't add up; the strongest wins.** A part with Chill 20% plus a set with Chill 35% gives Chill 35%. Two explosions give the bigger one. Different mechanics all apply together. The Flamethrower status sheet marks a behavior worn twice as "strongest counts".
- **Fuel-limited effects apply only while that fuel is firing.** An Ion Gel affix does nothing when you swap to Lard.
- **Behaviors on parts apply to every fuel.** Set bonuses apply to the set's fuel only, or to every fuel when the set's fuel is `all`.
- **Tank mods count too.** An affix or behavior rolled on a tank mod applies to the tank it is fitted to, and only that tank. A fuel-only affix on a mod does nothing unless the mod sits on that fuel's tank.
- `flow_pct` can't be limited to one fuel, because flow belongs to the whole gun. The loader rejects an affix or bonus that tries.
- **Transform Name** and **Transform Color** only work on sets for one fuel. **Heat Mult** works on any set.
- **Endless burn** (Hellmouth) affects every fuel once any tank has it.
- **Lane and keystone stat lines go to every fuel**, and their mechanics to every tank (a tank mod's lane to its own tank only). They stack with affixes and sets like any other stat.
- A part never rolls the same affix twice. Junk parts get 0 affixes, Scavenged 0–1, Tuned 1, Mutated 2, Malevolent 3. Affix rolls are multiplied by the part's affix strength: Junk ×0.6 up to Malevolent ×1.6.

## IDs and old saves

- **Saves store effect, set, piece, lane, keystone, fuel and mutator IDs.** Don't change an ID after players have the item, or they'll lose it. Changing the label or display name is always safe.
- **Deleting content is safe.** Parts lose an effect that no longer exists, and pieces of a deleted set disappear from the stash.
- IDs may only contain lowercase letters, digits and `_`.
- **v0.3 parts:** the 30 old parts were retired. `ItemDB.RETIRED` maps each old id to its nearest lane part (Artery Line → Gusher T3, Leaf Blower → Bloom T2, ...), so v0.3 saves and old lab jobs still load, keeping quality and affixes.

## Checking your work

- **When you run the game,** any problem with a content file is printed in Godot's **Output** panel as a `Content:` warning, naming the file and saying what's wrong. The broken file is skipped and the game keeps running.
- **`tests/content_test.tscn`** (open it and press **F6**): checks every content file, plus the loader and the Inspector setup.
- **`dev/content_catalog.tscn`** (F6): rewrites **CONTENT_CATALOG.md** with everything in the game, including your new content.
- **Balance knobs** in `scripts/data/balance.gd`:
  - `BEHAVIOR_CHANCE`
  - `RARE_SET_CHANCE`, `HOME_SET_CHANCE` (how set drops pick a set)
  - `SET_BLUEPRINT_COST`, `SHARDS_PER_BREAKDOWN` (Blueprint Shards)
  - `ELITE_SET_CHANCE`, `SET_CRATE_CHANCE`

---

## Field reference

### EffectDef (`content/effects/*.tres`)

| Field | Kinds | Meaning |
|---|---|---|
| Id | both | Saved ID. Blank = file name. |
| Label | both | Name shown in game. |
| Kind | both | `affix` or `behavior`. |
| Roll Weight | both | How often it rolls compared with others of its kind. 1 = normal, 0 = never. |
| Min Quality | both | Lowest quality it can roll on: 0 Junk … 4 Malevolent. |
| Stat | affix | Which number it raises (see [Stats](#stats)). |
| Roll Min / Roll Max | affix | Roll range before quality scaling. Fractions for percent stats. Use negative numbers for `heat_pct` (cooler). |
| Fuel | affix | `all`, or one fuel. |
| Text Format | affix | Optional wording override. |
| Description | behavior | What players read. |
| Mechanics | behavior | See [Mechanics](#mechanics). |

### SetDef (`content/sets/*.tres`)

| Field | Meaning |
|---|---|
| Id | Saved ID. Blank = file name. |
| Display Name | Name shown in game. |
| Color | Text colour and the tint on its pieces. |
| Fuel | Fuel the bonuses apply to, or `all`. |
| Drops At | Home destination: 70% of set-piece drops there come from its home sets. `anywhere` = no home. |
| Rare | From the 5% rare roll only, and blueprints stay locked until a piece is found. |
| Build | The build the set is made for (Brawler, Lancer, Furnace, Miser, Juggler). The Workbench groups sets by it. |
| Pieces | List of SetPieceDef. |
| Bonus 2 / 3 / 4 | SetBonusDef for 2, 3 and 4 pieces worn. |

### SetPieceDef (inside a set)

| Field | Meaning |
|---|---|
| Id | Saved ID. Blank = `<set id>_<name>`. |
| Display Name, Description | Shown in game. |
| Slot | `line`, `nozzle`, `chassis`, `pump`, `igniter`, `filter` or `shroud`. |
| Cost | Energy Sprinkles to craft it once the blueprint is owned. |
| Tier | 0–4: material cost (1/6/15/35/80) and salvage depth. |
| Scales With Tier | On (the default): the piece takes the tier table's baseline at the tier it dropped or was crafted at, and rolls a random lane of its slot, so a set piece is as good as a lane part of its tier. Off: the stats below are used as written. |
| Flow | Fuel line: units per second (the starter hose is 8). |
| Cone, Reach | Nozzle: degrees and pixels. |
| Mounts | Tank chassis: 1–3 tanks. |
| Pressure | Pump: extra flow (0.15 = +15%). |
| Burn Pct | Igniter: extra burn duration. |
| Potency Pct | Filter: extra stack damage. |
| Heat Cap, Cool | Shroud & grip: heat capacity, and heat shed per second. |
| Art | Sprite for the slot (any `part_<slot>_…` manifest entry). |
| Hose Color, Hose Width | Fuel line look. |

### SetBonusDef (inside a set)

| Field | Meaning |
|---|---|
| Text | What players read. |
| Stat 1 / Amount 1, Stat 2 / Amount 2 | Up to two stat bonuses. |
| Mechanics | See [Mechanics](#mechanics). |
| Transform Name | Renames the fuel while active. Blank = no rename. |
| Transform Color | New flame colour. Fully transparent = keep the fuel's colour. |
| Heat Mult | 0 = runs cold, 1 = unchanged, 2 = twice the heat. |

### Stats

| Key | Effect | One fuel only? |
|---|---|---|
| `flow_pct` | More fuel units per second (more stacks, more heat). | No, all fuels only |
| `potency_pct` | Each burn stack hits harder. | Yes |
| `burn_pct` | Stacks last longer. | Yes |
| `capacity_pct` | Bigger tank. | Yes |
| `regen_flat` | Fuel units refilled per second (not a percent). | Yes |
| `heat_pct` | Heat per unit fired. Negative = cooler. | Yes |
| `mult_armor_pct` | More damage against armor. | Yes |
| `mult_shield_pct` | More damage against shields. | Yes |
| `breaker_pct` | More damage against both shields and armor. | Yes |
| `mult_health_pct` | More (or less) damage against health. | Yes |
| `regen_pct` | Multiplies the tank's refill rate. | Yes |
| `cone_pct` | Wider (negative: narrower) cone. | No, all fuels only |
| `range_pct` | Longer (negative: shorter) reach. | No, all fuels only |
| `heat_cap_pct` | More heat before overheating. | No, all fuels only |
| `cool_pct` | Faster (negative: slower) cooling. | No, all fuels only |
| `swap_pct` | Tank swap time (negative = faster). | No, all fuels only |
| `mounts_flat` | Extra tank mounts, up to 4 (not a percent). | No, all fuels only |
| `react_pct` | Stronger fuel reactions: the reaction this fuel sets off when another lands on a mutant burning with it (and its share of a combo). | Yes |

### Mechanics

All mechanics are off at 0.

| Field | What it does | Built-in examples |
|---|---|---|
| Spread Targets / Spread Share | When a burning mutant dies, its burn jumps to N nearby mutants, each getting this share of its stacks. The copied stacks keep the burn time they had left. | Spreading: 2, 0.3 |
| Chill | Burning mutants move slower (0.25 = 25%). | Chilling 0.2, Frost Napalm 0.35 |
| Shatter | Burning mutants below this share of their health die instantly. | Frost Napalm 0.15 |
| Stun On Shield Break | Seconds of stun when the fuel breaks a shield. | Tesla 3-piece: 1.0 |
| Chain | Every hit also coats N nearby mutants. | Arc Gel: 2 |
| Cloud Stacks / Seconds / Radius | Kills leave a burning area that adds N stacks per tick (a tick is 0.25 s). Clouds are strong: a few ticks go a long way. | Toxic: 1 / 0.25 s / 35; Molten Slag: 1 / 0.25 s / 40 |
| Explode Stacks / Radius | Burning kills explode, putting N stacks on mutants nearby. Explosions chain through a horde, so small numbers are plenty. | Volatile: 1 / 60; Grease Bomb: 1 / 60 |
| Endless Burn | Stacks stop expiring while the mutant stays in the cone (all fuels). | Hellmouth 4-piece |

**v0.4 mechanics.** They're grouped in the Inspector (Lane, Keystone, Set and Fuel mechanics) by where the game uses them first, but every content type can switch on any of them. Each field's tooltip in the Inspector says what it does; in short:

| Group | Fields (built-in user) |
|---|---|
| Lane | Spool Max/Min/Seconds (Spool-Up), Accum Bonus/Seconds (Accumulator), Fire Regen (Siphon), Free Unit (Coarse Mesh), Swap Bonus/Seconds (Carousel), Primer Units/Bonus (Primer Cell), Stoker/Stoker Cap (Stoker), Vent Radius/Threshold (Vent Cowl), Near Pct/Range (Bloom), Cool Delay (Insulated), Pool Floor (no built-in user: the tank's fuel deals at least this multiplier against every pool) |
| Keystone | Blood Line, Ring Radius (Backdraft Ring), Gatling, Afterburner, Flashpoint, Fever (Fever Grip), Kill Refill (Shoggoth Bladder), Unit Cost (Double Distill) |
| Set | Kill Cuts, Battered/Cap/Range (Deep Fryer), Hit Vent, Burning Man (Pit Boss), Age Speed, Elite Bonus, Critical Mass (Meltdown), Far Bonus, Deadeye (Steeple Works), Hot Bonus, Pressure Cooker (Boiler Room), Leftovers (Thrift Shop), Outside Bonus, Simmer (Slow Cooker), Swap Mix, Molotov (Cocktail Hour), Inactive Regen, Quick Draw (Bandolier), Swap Flow, Still Hot (Moonshine Run) |
| Fuel | Age Bonus/Cap (Rad Syrup), Fried (Fryer Oil) |

---

### Death-triggered mechanics need small numbers

Spread, Cloud and Explode fire every time a burning mutant dies, and the new stacks kill more mutants, which fire again. The v0.2 numbers (Volatile 8 stacks, Grease Bomb 12, a 3 s Toxic cloud) were worth ×5 to ×31 damage. Test any new one in the balance lab before shipping it (`python3 tools/balance/tune.py sweep`, see BALANCE_LAB.md).

### Close-range nozzles

v0.3's Leaf Blower and Shower Rose bonus is now the **Bloom** lane's `near_pct` / `near_range` mechanic (+80% stack damage within 220 px) and its `heat_pct` −20% benefit line. Any lane, set or keystone can use the same two fields.

## Advanced: a brand-new mechanic or stat

Content files can only combine the mechanics and stats above. A genuinely new rule, such as lifesteal or burning that spreads along the ground, needs a little code:

1. **`scripts/content/effect_mechanics.gd`:** add an `@export` field, add a row to `MECHANICS`, return it from `mechanics()` when it's switched on, and add a phrase for it in `describe()`. It then appears in the Inspector for behaviors and set bonuses alike.
2. **`scripts/run/run.gd`** (hits, ticks, kills) **or `scripts/run/flamethrower.gd`** (flow, fuel, heat, swaps): read it from the fuel profile's `behaviors` dictionary:
   - in `_on_units_fired` (the hit loop) for on-hit effects;
   - in `_dot_tick` for every-tick effects;
   - in `_death_behaviors` for on-kill effects.
3. **A new stat:** add it to `ItemDB.STATS` (`_blank_mods()` in `game_state.gd` picks it up), then use it where `compute_loadout()` builds the gun's or each tank's numbers.

New sprites for set pieces only need an art-manifest entry named `part_<slot>_<name>` (see ART_GUIDE.md); it then shows up in the piece's Art dropdown.
