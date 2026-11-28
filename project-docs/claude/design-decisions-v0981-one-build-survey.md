# One Build survey: the answers (20 November 2026)

Survey artifact "One Build Survey" (database doc `survey/item0980`), 30 of 30 answered, after `design-brief-v0979-itemization-autoequip`. The two free-text questions (E8, F3) were left blank.

## A. Your build

- A1: **several builds on the 8-Ball's list, one marked as mine** (orders stay; the WEAR mark becomes MY BUILD). Not the recommendation (one build at a time).
- A2: **three levels**: OFF, IMPROVE IN PLACE, IMPROVE AND SWAP.
- A3: a new truck starts on **IMPROVE AND SWAP**. Not the recommendation (IMPROVE IN PLACE).
- A4: **no pins**: the switch is enough. Not the recommendation (a pin on a slot filled by hand).
- A5: EQUIP BEST becomes **PUT ON MY BUILD**, no picker.
- A6: these go: the five-way picker, the WEAR mark, a saved loadout for every order, EQUIP BEST AFTER EACH RUN. AUTO KIT on an instruction and saved loadouts stay.
- A7: a change by the hands is **one line with UNDO**.

## B. Improving in place

- B1: the hands may do **all eight**: forge up, the half-step, quality, the behaviors MY BUILD names, temper, optimize, reroll toward an affix MY BUILD names, re-forge to MY BUILD's lane.
- B2: **the weakest slot first**, until it catches up. Not the recommendation (the cheapest step first).
- B3: it may spend **anything over THE HANDS KEEP**.
- B4: BRING TO TOP **on each part, and one for the kit**.
- B5: top is the Workbench's top tier, Malevolent, the half-step **and temper +10**. Not the recommendation (temper left out).
- B6: **keep Refine's eight buttons**, with BRING TO TOP added.

## C. One score (the second build)

- C1: **"holds threat N"** for a kit and "+0.4" for a part, fitted to lab runs so sets, keystones, behaviors and temper count.
- C2: used on stash rows, the kit's header, the loot filter's ONLY UPGRADES, the stash trim and IMPROVE AND SWAP's choice. Not in the drop feed.
- C3: MOST POWER and BEST FOR THE PLACE **go**.

## D. Orders

- D1: an order is **"get me MY BUILD"**: find the pieces, then raise them.
- D2: roll and MUST conditions are **things the hands buy**.
- D3: with MY BUILD complete, **farm what raising it takes** (Sprinkles, materials, temper).
- D4: other builds are a **wish list**: pieces kept, never put on.
- D5: a lane changed on MY BUILD: **the worn part is re-forged in place**.

## E. Drops (the third build)

- E1: a drop **carries something moved onto the worn part**, and **fewer parts drop, each worth a look**.
- E2: only a drop has **the greater roll, made movable**, and **a boss's mark** (each boss its own, set into one part).
- E3: it moves by **scrapping the dropped part onto the worn part in the same slot**.
- E4: **fewer parts, more materials**.
- E5: a drop worth stopping for **about one a run**. Not the recommendation (one every few runs).
- E6: from **deep threat and bosses**.
- E7: the drop feed shows **only what is worth a look, with a sound**.

## F. Order of work

- F1: **MY BUILD, the switch and improving in place first; then the score; then drops.**
- F2: an old save: its WEAR build becomes MY BUILD (with none, what is worn); **the switch starts OFF**.

## What v0.9.81 built, and how it read the answers

- Sections A, B and D, and F2. Sections C and E are the next two builds.
- A1 with D4: the runs go for MY BUILD; the other builds on the list are the wish list and get no runs. With no build marked the list is worked in turn as before.
- F2 with A1: an old save with no WEAR build takes its first build on the list as MY BUILD (A1 chose a marked build over "what I am wearing"). The switch is OFF, so nothing is raised or put on. One thing does change on load: with several builds on the list, only MY BUILD gets runs from then on (D4).
- C3 is the score build's: until then EQUIP BEST with no build marked still puts on the most power.
- "Better" in IMPROVE AND SWAP is a ladder (tier, half-step, quality, temper, affix rolls) until the score exists.
