# Malevolent Meat Master — Workspace Rules

- **Engine:** Godot 4.7.2 stable (GDScript only). Local executable is in `C:\Game Dev\Godot` (prefer the `_console.exe` binary for headless runs). Always set `$env:GODOT` before running Python lab scripts.
- **Active Branch:** `lab/archetypes`. Never touch `main` or `versions/v*` branches.
- **Current Phase:** Finish the Archetype Lab before migrating anything into `content/*.tres`, UI text, or `WIKI.md`.
- **Architecture Rule:** Do not add more archetype code to `scripts/run/run.gd` (already 2,600+ lines). Put all new archetype rules for Breaker, Reactor, and Combo into a dedicated `scripts/run/run_arch_rules.gd` helper class.
- **Lab Discipline:**
  - Every kit targets Threat 35 at `junk_bazaar` (also checked at `sewer_delta` and `rust_flats`).
  - `tools/balance/labcore.py` caches results by stage name—always use a new stage name after code changes.
  - Keep all new rules inert unless activated by lab overrides, and add unit tests for every new mechanic.
  - Commit cleanly to `lab/archetypes` after each verified milestone.
- **Completed Fixes:** Charger's FPS-dependent `charge` drain, `streak_cool` sentinel cleanup, and Detonator `_boom_q` DPS-meter tracking are already committed.
- **Remaining Lab Work:**
  1. Design and fly **Breaker**, **Reactor**, and **Combo** (including the 42-cell two-fuel pair grid).
  2. Close open pieces: Stacker's Gusher, Flash's behavior/pilot, Detonator's 5-piece/exotic, Spreader's Contagion, Warden's keystone, Gatling Drum's home, and the Kick stun-lock fix (`x_kick_rest`).
  3. Clean up dead lab mechanics and migrate all 15 kits into `content/*.tres`.
