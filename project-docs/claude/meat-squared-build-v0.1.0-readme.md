# Meat Squared v0.1.0 (the fire-first prototype)

A third-person bullet heaven with the Malevolent Meat Master's flamethrower. A splinter project of
Malevolent Meat Master, started from its v0.9.58 code: the flamethrower, the fuels, the parts and
every stat work as they do there. Godot 4.7, Compatibility renderer.

- Source (private): LichIndex/Meat-Squared. Public releases: LichIndex/Meat-Squared-Into-a-Cube
  (needs the `RELEASES_TOKEN` secret on the source repo before anything is published there).
- Decisions (2026-11-14): Godot over Unity; a 3D world with sprite characters; a fire-first
  prototype as the first build; the same release-per-update routine as the main game.

## What's in v0.1.0

- **The pig runs a 3D field in third person.** WASD to move, the mouse turns the camera, Space jumps.
  The pig and the mutants are the main game's sprites, standing upright and turned to the camera.
- **The main game's flamethrower, unchanged.** The same loadout (flow, cone, range, heat and its
  lockout, tanks, swaps, regen), one burn stack per unit on every mutant in the cone, stacks ticking
  every quarter second through shields, armor and health at the fuel's multipliers.
- **Aim and fire, each automatic or by hand.** T switches the aim (automatic picks the nearest
  mutant in reach; by hand it follows the camera), F switches the trigger (automatic fires when a
  mutant is in the cone; by hand it's the left mouse button).
- **The live fire, in 3D.** The main game's fire simulation runs flat on the ground in a window
  that follows the pig, and is drawn with height: stacked layers, tallest where it burns hottest.
- **A horde.** Mutants spawn in a ring out of reach, faster as the threat climbs, and are moved and
  drawn in batches (one draw per kind of mutant).
- **Your kit comes with you.** On its first start the game copies the Malevolent Meat Master save
  into its own folder (`%APPDATA%\MeatSquared`). The main game's save is only read.

## Not in yet

Fuel reactions, set and exotic rules, keystone effects that act on the field (pools, blasts,
vents), bosses, pickups, level-ups, and the hub. The main game's menus are in the project but
nothing opens them.

## Known rough edges

- The fire's layers show as slices from some angles, and the flame reads flatter in colour than
  in the main game. The fire runs at the LIVE HIGH setting only.
- The fire's window is 32 x 18 m around the pig; a nozzle reaching past about 9 m is clipped front
  and back.
- Mutant speed, spawn rate and the pig's speed are first guesses (`scripts/m2/m2_tune.gd`).
- Checked in a software renderer only (it ran, killed mutants and drew the fire); frame rate on a
  real graphics card with a full horde is untested.

## Where things are

- `scripts/m2/`: Meat Squared's own code. `m2.gd` (the run), `m2_horde.gd` (the mutants),
  `m2_fire_host.gd` and `fire_sim_m2.gd` (the fire), `m2_tune.gd` (its numbers), `m2_boot.gd` (the save copy).
- `shaders/m2/`: the sprite batch, the ground and the fire's layers.
- Everything else is the main game's, as of v0.9.58.

## Reference: what Go Next! taught us (read from its game files, names and text only)

- Runs are clocked per map: bosses at 3:00 and 7:00, a superboss and an "eclipse" at 10:00,
  doubled monster HP and speed at 11:00; beating the superboss unlocks travel but you may stay.
- 40+ auto-firing weapons in 4 slots; 3-card level-ups with long-tail rarities; armor in 4 role
  slots; 100+ stackable items; a per-map crafting forge.
- 14 to 17 map objectives per map paying permanent run bonuses (totems, kill altars, shrine
  trials, anvils), plus risk dials the player opts into (street lamps, boss skulls).
- Movement is the differentiator: bunny hopping, dash charges, slide, dive, wall climbing.
- Tech: batched GPU-instanced enemies with baked animation, central tick managers, multithreaded
  crowd movement on a spatial grid, wave budgets, straggler teleports, kit-built procedural maps.
