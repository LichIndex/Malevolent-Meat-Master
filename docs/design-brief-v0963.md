# v0.9.63: the big rework (one release)

The full brief, word for word, is in the claude.ai project as `claude/design-brief-v0963-big-rework.md`.
Survey: "The Big Rework Survey" (artifact fd75dffa-92fe-4f05-ba95-f3455a16d7eb, answers at db path survey/rework0963).

Items and status (released as v0.9.63):

1. New parts graphics ................................. DONE (tools/art_v4/parts_v0963.py, docs/parts_v0963_map.png; shown as drawn)
2. No elite/boss glow, shield bubble, boss head piece .. DONE (Enemy.SHOW_*)
3. Drops and the Shoggoth's cuts as a 3-line feed ....... DONE (hud.feed: parts, crates, the Shoggoth's cuts only)
4. A reaction as one line with what it does ............. DONE (hud.reaction, RunReactions.SAYS)
5. Shoggoth truck call: four on/off conditions, +/- ..... DONE (GameState.remote_call, RemoteCallRows)
6. EQUIP BEST picker, the one setting .................... DONE (GameState.equip_mode)
7. The deck's rail leaves with the truck ................. DONE
8. 1920 x 1080 native ..................................... DONE (Balance.FIELD 1.5, lanes 360 px, BG_FIT)
9. Wave density total rework, income put back ............ DONE (five settings; Balance.loot_weight; lab tables in the README)
10. Fire and smoke fit the fight area ..................... DONE (FireSim.arena)

Left for later: the two plain lines, the ribbed gun canister and the second ribbed canister have no part yet;
the Hand and Bilge pumps and the part icons keep their old art.
