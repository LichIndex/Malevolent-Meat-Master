# Godot build v0.9.48: the 8-Ball's instructions

Third of the three rebuilds from the filter, orders and 8-Ball survey (answers are in `godot-build-v0.9.46-readme.md`). Branch `versions/v0.9.48`, built from `work/instructions-0948`.

## What was built (survey section C)

| Survey | Built | Where |
|---|---|---|
| C1 FARM instruction | FARM A MAP: runs there until taken off, or for N runs | goal kind `farm` |
| C4 addable goals | Every kind in the add form (17), plus A PART HUNT (N kept parts matching a loot filter rule) and A KEYSTONE by name | `ADD_KINDS`, kinds `hunt`, `key` |
| C2, C3, C7, C8, C9, A8 | Any instruction on the 8-Ball's list carries its own START (PLAN, HIGH, COMFORT, a threat), TRUCK (SAME, AUTO, WHEN HURT, a threat), KIT (a saved loadout, restored after the run) and LOOT filter | `g["set"]`, `_apply_goal_set`, `_restore_goal_kit`, `filter_for` |
| C5 | IN TURN or TOP FIRST; a weight an instruction (x1, x2, x3, x5) | `eightball["mode"]`, `g["weight"]`, `active_goal` |
| C6 | ONLY WHEN: Sprinkles or stash under/over, kit power a quarter up, the instruction above finished (materials are supported in the data, not in the button) | `g["when"]`, `goal_when_blocked` |
| C11 | Runs before a pause, minutes paused, deaths before the threat drops, how far | `EB_NUMS`, `eb_num` |
| C12 | Stops: minutes, any instruction finishes, a keystone/exotic/marked part comes home (next run, N runs and stash size were there) | `_eb_stops`, `bank_run` |
| C13 | A standing instruction for an empty or waiting list | `eightball["fallback"]`, `list_plan` |
| C15, D3 | Programs: save, load, remove; copy and paste as `MMM-PROGRAM:` text (orders left out) | `save_program`, `program_to_text` |
| C16 | THE NEXT RUNS (five), and the log names the instruction | `eightball_preview`, `_auto_log` |
| D4 | Old saves load as they are; new fields default | loader |

## Not built

- **C17 / B16:** a separate 8-BALL tab holding instructions, orders and loot filters. They stay on AUTOMATION, the Showroom and the Loadout tab.
- **C14:** one shared crew list with pinning. Each cat keeps its own list.
- **C9 AUTO / C10:** AUTO kit, and AUTO fuels by map theme.
- **C2:** a feast, fuels or a targeted pick set on one instruction (a feast is accepted in the data but has no button and is untested).
- FARM, hunts and keystones are the 8-Ball's only; cats cannot take them.

## Checks

`tests/v0948_test.gd`: 76 pass. Whole suite run with these results: `v0711_test` fails on its long-standing nozzle check; `v04_test` and `display_test` were not run; everything else passes (v096 and v0924 had a "six kinds to add" check that was updated).
