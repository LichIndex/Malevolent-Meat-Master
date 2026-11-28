# Malevolent Meat Master — Workspace Rules

- **Engine:** Godot 4.7.2 stable (GDScript only). Local executable is in `C:\Game Dev\Godot` (prefer the `_console.exe` binary for headless runs). Always set `$env:GODOT` before running Python lab scripts.
- **Branches & Releases:**
  - Feature and lab work happens on dedicated branches (e.g. `lab/archetypes`), verified with `res://dev/compile_all.tscn` and headless tests before merging to `main`.
  - Windows releases are tagged and shipped by bumping the version (`tools/release/bump_version.py`), regenerating `WIKI.md` (`-- --write-wiki=WIKI.md`) and `CONTENT_CATALOG.md` (`res://dev/content_catalog.tscn`), building/boot-testing locally via `tools/release/windows_release.py`, merging to `main`, and pushing a `versions/vX.Y.Z` branch to `origin` (which triggers `.github/workflows/windows-release.yml` to publish to `https://github.com/LichIndex/MMM-Malevolent-Meat-Master`).
- **Architecture Rule:** Do not add new archetype rules directly to `scripts/run/run.gd`. Keep archetype combat rules modular in `scripts/run/run_arch_rules.gd`, `scripts/run/run_set_rules.gd`, and `scripts/run/run_exotic_rules.gd`.
- **Lab Discipline:**
  - Every kit targets Threat 35 at `junk_bazaar` (also checked at `sewer_delta` and `rust_flats`).
  - `tools/balance/labcore.py` caches results by stage name—always use a new stage name after code changes.
  - Add unit tests in `tests/` for every new mechanic or subsystem.
