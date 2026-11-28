# Malevolent Meat Master v0.9.80: orders unstuck

Released 2026-11-20. Source: the v0.9.79 logs and `design-brief-v0979-itemization-autoequip` (section 6). The user agreed to "one build, improved in place" as the direction; drops being meaningless is to be taken up after.

The three fixes from the v0.9.79 logs that needed no decision. The larger change they came out of (one build, improved in place) is in `design-brief-v0979-itemization-autoequip` and is not built.

- **An order goes and opens the map it needs.** When a step of an order drops at a map that is not open, the 8-Ball skipped the step and farmed "better rolls" at the build's home. In the logs that was 436 of 498 runs, for want of one Reels reputation level to open the Food Court. Now opening that map is the order's next job: the reputation, the best threat or the truck engine it takes, by the same plan an OPEN A MAP goal uses. A still or an exotic the build lacks still comes first, and if the map cannot be opened yet it farms rolls as before.
- **A set piece another order wants is not re-forged.** Two orders that share a set and differ in a lane sent two Bunsen Nozzles to one lane and back in 70 seconds. A piece that another order on the list wants on the lane it has now is left alone.
- **A deep order starts where its parts drop.** An order that asks for Malevolent parts needs threat 21. Starting six under where the build stops, a build that stopped at 20 to 22 never got there, and the fix in play was START: HIGH (355 runs of about a minute). Now such an order starts at 20, a level under where the parts drop, when the build was last forced home at 22 or deeper. When the build stops short of that, the run starts six under as before and the 8-Ball's run line says "short of threat 21, where the order's parts drop".

### What this does not do

- A build that stops at 22 and starts at 20 still gets short runs. It gets them where the parts drop, without START: HIGH's deaths at the dial's top; it does not make the build stronger. Raising the worn parts is what did that, and that is the next build.
- Tested by `tests/v0980_test` (21 checks) and the full suite. None of the three was flown in the lab.
