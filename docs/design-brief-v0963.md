# v0.9.63: the big rework (one release)

The full brief, word for word, is in the claude.ai project as `claude/design-brief-v0963-big-rework.md`.
Survey: "The Big Rework Survey" (artifact fd75dffa-92fe-4f05-ba95-f3455a16d7eb, answers at db path survey/rework0963).

Items and status (15 Nov 2026):

1. New parts graphics (art_src/parts_v0963/sheet_gun.png, sheet_rack.png) ............ waiting on survey F
2. No elite/boss glow, shield bubble, boss head piece; overhead marks stay ........... DONE (Enemy.SHOW_*)
3. Drops and the Shoggoth's -1 as a 3-line feed in the RAW CUTS window ............... DONE (hud.feed)
4. A reaction as one line under the notices with what it does ........................ DONE (hud.reaction, RunReactions.SAYS)
5. Shoggoth truck call: hurt at all / HP <= X / shield <= X, each on-off, +/- ......... waiting on survey C
6. EQUIP BEST selector to its right; it overrides the choice made elsewhere .......... waiting on survey D
7. The deck's rail leaves with the truck ............................................. DONE (run._process)
8. 1920 x 1080 native: re-tune range, cone, field and every 1280 x 720 choice ........ waiting on survey A
9. Wave density total rework, then income put back ................................... waiting on survey B
10. Fire and smoke fit the fight area on a full screen (FireSim.ARENA is 1280 x 720) .. with item 8

All of it ships as ONE tested release. Nothing is pushed to versions/ until every item is in.
