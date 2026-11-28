# Is the GUI built the most efficient way? (v0.9.94)

Short answer: no. It is the quickest way to *write*, and it has been patched well enough to play, but it is
not the cheapest to run, and it is the root of the interrupted-click bugs fixed in v0.9.94.

## How it is built now

- 12,150 lines in `scripts/ui`, almost all of it code that makes nodes (`PanelKit.note/stat/action/header`).
  Three scenes only (`hub`, `game_menu`, `settings_panel`).
- Every tab listens to `GameState.changed` and **draws itself again from scratch**: free the children, make
  them anew.
- What a panel shows is worked out **inside the draw** (a build's plan, what it lacks, costs, the score).
- Patches added over time: no redraw while hidden (v0.8.3), at most one every 6 s for the hands' work
  (v0.8.6), a row cache for the stash lists (v0.8.3), a wait for open lists and tooltips (v0.9.5, v0.9.15),
  scroll kept by hand in each tab, and now a wait for held buttons and typing (v0.9.94).

## Measured (`dev/ui_cost.tscn`, 1,000 parts in the stash, six builds on the list)

The Smokehouse holds 37,686 nodes.

| Tab | Nodes | One redraw | Made again |
|---|---|---|---|
| LOADOUT | 18,340 | 58 ms | 1% |
| REFINE | 18,163 | 42 ms | 0% |
| 8-BALL | 324 | 345 ms | 98% |
| SHOWROOM | 153 | 110 ms | 96% |
| MAP | 104 | 73 ms | 61% |
| CRAFT | 74 | 17 ms | 92% |
| PRODUCTION | 106 | 8 ms | 26% |
| CREW | 24 | 4 ms | 58% |

A frame at 60 a second is 16.7 ms.

## What the numbers say

1. **The cost is not the nodes, it is the thinking.** The 8-BALL tab makes 324 nodes and takes 345 ms: nearly
   all of it is planning six builds while drawing. SHOWROOM and MAP are the same story. Making 324 nodes is
   about 2 ms.
2. **The stash lists hold every row.** 1,000 parts are 18,000 nodes in LOADOUT and 18,000 more in REFINE, of
   which about 25 rows are on screen. The row cache means they are not made again (1%, 0%), but walking 1,000
   rows to check them is still 40 to 60 ms, and the layout and memory are paid for 36,000 nodes.
3. **Throwing nodes away is what interrupts the player.** A freed button loses a click, a freed field loses
   its text, focus, hover and tooltips go. Each of those has needed its own guard. A panel that updated in
   place would need none of them.

## What "most efficient" would be

- **Keep the nodes, change their values.** Build a panel once; on a change set texts, colours, disabled and
  visible. Only lists whose length changes add or remove rows.
- **Work things out once per change, not once per draw.** A plan per build cached on `GameState._rev` (some of
  this exists as the memo), read by every panel that shows it.
- **Draw only the rows on screen.** A virtual list: about 30 row nodes reused as you scroll, whatever the
  stash holds.
- Scenes (`.tscn`) for the fixed layout are tidier to edit by hand but do not change the cost; the three
  points above do.

## Options

| Option | Work | What it buys |
|---|---|---|
| A. Leave it | none | Plays fine today; each new panel keeps needing the guards |
| B. Fix the three hot spots | medium, three releases | 8-BALL's plans cached (345 ms to roughly 10), a virtual stash list (36,000 nodes to about 100), SHOWROOM and MAP read cached figures |
| C. Update in place, tab by tab | large, one tab a release | Removes the interruption bugs at the root, on top of B |
| D. Rewrite the GUI as scenes | very large | Little that C does not give; not recommended |

Recommended: **B first** (it is where the measured time is), then **C for the tabs you live in** (8-BALL,
LOADOUT), and leave the small tabs as they are. Nothing here is started: it is a rework to talk through first.
