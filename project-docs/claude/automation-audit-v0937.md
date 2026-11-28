# Automation audit, v0.9.37

What was looked at: the Magic 8-Ball (goal lists, planner, runs, picks, crafting, equipping, budgets, pauses), the crew's auto-send, the Overseer, the chef's place in it, the Shoggoth's driving rules, the AUTOMATION tab and the guide's automation pages.

How: reading the code, a dozen targeted probes on prepared saves, and two soaks of the real loop (the 8-Ball starts a run, the Shoggoth plays it, the result screen leaves by itself, the hands work at home): 20 runs and 17 runs, 37 in all, with checks between runs.

The soaks found no crash, no goal listed twice, no worn part missing from the stash and no resource below zero. Nothing here is changed in the game yet; the survey decides what is.

## Bugs (each reproduced unless marked)

| # | What happens | How it was seen |
|---|---|---|
| 1 | **Picks and crafting follow the first order, not the order the run is for.** Since v0.9.24 the list goes round a goal a run, but the targeted-loot pick, CRAFT FOR THE ORDERS and the after-run equip still use the first build on the list. | Probe: the run worked Frost Miser at Sewer Delta; the pick and six crafts were for Lardolier. Soak run 18: "Frost Miser ... featuring pump (bought the nozzle pick)". |
| 2 | **EQUIP BEST off still changes your kit.** With the switch off, new loot and newly crafted parts for the order are still put on. | Probe: switch off, one run home: five worn parts changed. (The switch's tooltip says so; v0.9.35 turned it off by default expecting the kit to be left alone.) |
| 3 | **The saving reserve sticks.** When a goal is saving Sprinkles for a cost, the Overseer and the chef's contracts hold off. Switch the 8-Ball off or remove the goal and they keep holding off until the 8-Ball is on again or the game restarts. | Probe: goal removed, 8-Ball off, 20,000 Sprinkles: the Overseer still bought nothing. |
| 4 | **A still goal says DONE and stops.** With no free plot and a yard expansion you can pay in Sprinkles but not in materials, the goal's status reads "done" and it never moves. | Probe: 0 Scrap, expansion costs 400 Sprinkles + 15 Scrap: status "done", the list treats it as waiting. |
| 5 | **Picks spend the favor the order is saving.** A pick costs 60 favor with the place's faction every run, including the faction whose favor the order's own exotic or set blueprint needs. | Probe: 100 favor with the Sewer Kings, the exotic needs 360: the run's start spent 60 of it on a pick. |
| 6 | **PUT THE 8-BALL AWAY is one click with no confirm.** It deletes every goal on every list. The parts it had locked stay locked, and the UNLOCK button doesn't find them. | Probe: two goals gone, six parts still locked, "locked parts no order uses" counted 0. |
| 7 | **X on a build goal leaves its loadout behind.** CANCEL ORDER in the Showroom removes the order's saved loadout; X on the same goal in AUTOMATION (and a spent budget) keeps it, relabelled as if the order had been matched. | Probe: both paths side by side. |
| 8 | **<> can list a goal twice.** Handing a goal to a list that already has the same goal makes a duplicate. | Probe. |
| 9 | **The same set piece crafted again and again** (not yet pinned down). In the first soak the 8-Ball crafted six Grease Guns over eight runs for one order while Sprinkles were tight. It did not happen in the second soak or in four attempts to stage it. Suspect: a new piece it can't afford to re-forge ranks below an older copy already on the build's lane, is let go and scrapped, and is crafted again next run. | Soak 1, runs 9 to 16. |
| 10 | **The log loses the 8-Ball's lines.** The log keeps 40 lines for every hand. The Overseer bought 80 upgrades in 20 runs, one line each. | Soak 1: most of the last 40 lines were the Overseer's. |
| 11 | **Stale words.** The 8-Ball's list says TOP FIRST (it goes round since v0.9.24). HELP THE CREW, the CREW FARMS tooltip and three guide paragraphs describe builds for cats and cats wearing parts (gone in v0.9.29). KITCHEN and YARD say to hire the chef and the Overseer elsewhere, though THE HANDS row above hires both. | Reading. |
| 12 | Small: the chef's button on THE HANDS row does nothing once the chef is hired. A materials step past the biggest Shed shows its bar at a third while it counts as done. | Reading, probe. |

## Behaviour to decide (works as written; may not be what you want)

- **The countdown only waits for the menu.** Eight seconds after you're back, the run starts, even while you are typing a custom order's name, picking its parts, or reading a tab.
- **A run you start yourself while the 8-Ball is on** is driven by the Shoggoth, and its result screen leaves by itself after 6 seconds.
- **With an order on the list, SCRAP WHAT NO ORDER WANTS scraps everything else**, your own runs' loot included, even a clear upgrade for the kit you wear. It has been on by default since v0.9.24.
- **The Gauntlet armed by hand** stops the 8-Ball's countdown without saying why.
- **A death doesn't pass the turn.** After a death the same goal runs again; the turn only moves on after a run that got out.
- **A reputation goal for every faction** goes to whichever is furthest behind, so with several level it visits a new map each run at start threat 0. Those runs took about 6 minutes in the soak against 90 seconds at a map with a best threat.

## Functions that aren't there

1. **Stop conditions:** stop after this run, after a number of runs, when a goal finishes, or when the stash passes a size.
2. **Countdown controls:** GO NOW and HOLD on the countdown, and a choice of delay.
3. **While you were away:** one summary of what the hands did since you last looked (runs, deaths, parts kept and scrapped, goals moved, Sprinkles spent).
4. **Which order you wear:** pick the build the 8-Ball dresses you for, or none.
5. **A materials reserve:** THE HANDS KEEP covers Sprinkles only. The Overseer spends Scrap, Bits and Chemicals a goal is waiting for.
6. **Log filters:** one hand at a time, and a longer history.
7. **Overseer priorities:** it buys the cheapest thing first. No order of groups, no "never buy this", no spending cap.
8. **The Shoggoth's nerve:** it starts the truck at 5 HP, fixed.
9. **Goals taken out in v0.9.24:** a materials amount, a favor amount. They exist as steps but can't be added.
10. **A sound or flash** when the 8-Ball stops itself, pauses a goal or finishes one.
11. **Crafting for every order,** not the first only (goes with bug 1).
12. **Scrap that spares upgrades** for the kit you wear.

## Not covered

The chef's brewing and contract logic was read but not probed. The High-Five Machine and the feast cooked before every run were not tested. The crew's trips were not soaked (no cats in the soak save). Nothing was measured on a real save of yours.
