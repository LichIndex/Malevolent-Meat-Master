# Archetype design data and survey builders

Not game code. These files were used to run the play-archetype project after v0.9.99.

- `data*.py`, `lab*.json`, `xlsx*.py`, `archetypes*.xlsx`: the rubric (archetypes, kits, retool ledger) and the workbooks built from it.
- `survey*/`: one folder a survey. `sections.py` holds the questions, `build.py` writes `index.html`, a self-contained page that stores answers in the artifact database under `survey/archetypesN`.
- `survey*_doc.md`: sources of the early decision docs. The decisions themselves are in the claude.ai Project (`claude/design-decisions-v0999-archetype-survey-*.md`).

`tools/shell/` holds the helper scripts used alongside: `compile2.sh` (compile every script), `t2.sh <name>` (one test), `tn2.sh <names...>` (many tests). They assume the repo at `/home/claude/mmm2` and Godot at `~/godot/Godot_v4.7.2-stable_linux.x86_64`; change those two paths to use them elsewhere.
