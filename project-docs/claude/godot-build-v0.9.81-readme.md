# Malevolent Meat Master v0.9.81: one build, improved in place

Released 2026-11-20. Source: the One Build survey (30 answers, `design-decisions-v0981-one-build-survey`) and `design-brief-v0979-itemization-autoequip`.

The first of three builds from the One Build survey (`design-decisions-v0981-one-build-survey`). This one is your kit and the hands. The score ("holds threat N") is the second; drops are the third.

### MY BUILD

- **One build on the 8-Ball's list is yours.** It is marked **MINE** on its goal (the mark was WEAR), or MY BUILD in the Showroom. The first build you order is marked for you.
- **The runs go for MY BUILD.** The other builds on the list are a **wish list**: their pieces are locked and kept when they drop, and no runs go for them. With no build marked, the list is worked in turn as before.
- **EQUIP BEST is PUT ON MY BUILD.** One meaning, no picker. With no build marked it still puts on the most power, until the score build replaces that.
- **Gone:** the five-way EQUIP BEST picker, the WEAR mark's name, EQUIP BEST AFTER EACH RUN, and the saved loadout kept for every order (one an older save made stays as a loadout of yours). AUTO KIT on an instruction and your own saved loadouts stay. (AUTO KIT applies only while no build is marked MINE, as it did with WEAR.)

### The hands and your kit: one switch

On the Loadout tab beside EQUIP BEST, and on the 8-BALL tab.

- **OFF:** nothing automatic touches what you wear.
- **IMPROVE IN PLACE:** before and after its runs the 8-Ball raises the parts you wear. It never changes which part is in a slot.
- **IMPROVE AND SWAP:** that, and it puts on MY BUILD's pieces.
- A new truck starts on IMPROVE AND SWAP. A save from before starts OFF, with its WEAR build as MY BUILD (or its first build, with none marked).

**What improving in place does.** The weakest worn part first, a step at a time, up to 16 steps a go, with what is over THE HANDS KEEP:

- a tier, the half-step, a quality, an affix's roll (optimize), temper;
- with MY BUILD marked: a re-forge to the lane the build names, a reroll toward an affix it asks for, and the behaviors it seeks.

Until now the 8-Ball could craft new parts, re-forge, roll behaviors and temper, and nothing else. In the v0.9.79 logs it flew for 12 hours with millions banked while the kit stayed T4 Mutated.

**What swapping does, and does not.** A slot changes only for a better copy of the same piece, for a piece of the build (its keystone, its exotic, a set piece) where you wear none, or where what you wear is off the build's lane. A piece of the build is never traded for a different part. That is the 06:14 case in the logs: a set piece you had re-forged gave way to a tempered part on the order's lane.

- **UNDO.** The hands' last change is one line (THE 8-BALL: ...), and UNDO THE 8-BALL on the Loadout tab puts the kit back as it was and gives back what it cost.
- **No pins** (your answer): the switch is the control.

### BRING TO TOP

- On a part in Refine, and **BRING KIT TO TOP** on the Loadout tab, with the cost shown first.
- Top is your Workbench's top tier, Malevolent, the half-step and temper +10.
- It does what you can pay for; a click is yours, so THE HANDS KEEP does not hold it back. Refine's own buttons stay.

### Orders

- **Rolls are bought, not farmed.** For MY BUILD with the hands on, an order's quality floor, MUST affixes and roll are the hands' work on the parts you wear. No run goes looking for them, and such an order no longer needs threat 21.
- **When every piece is in,** the runs farm where meat pays, for the Sprinkles and materials raising takes. It farmed "better rolls" at the build's home.
- **A lane changed on MY BUILD** is re-forged onto the worn part at the hands' next go.

### What was not done or checked

- **Not flown in the lab.** The logic is covered by `tests/v0981_test` (56 checks) and the full suite; how fast a real career's kit rises, and what it does to the bank, is not measured.
- **"Better" in IMPROVE AND SWAP is an interim ladder** (tier, the half-step, quality, temper, then the affix rolls), until the score build.
- **An old save with several builds on its list:** only MY BUILD gets runs from now on; the others are the wish list. Mark a different one MINE to change which.
- **UNDO covers the last change only**, and is not kept across a restart.
- **A reroll is a gamble:** one a part a go, only toward an affix the build asks for that the part lacks.
- From the survey, still to come: section C (the score, and MOST POWER going) and section E (drops: the movable greater roll, boss marks, fewer parts and more materials).
