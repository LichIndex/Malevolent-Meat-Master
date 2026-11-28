# v0.9.88 working notes (balance release) — written 22 Nov, ~18:30

Branch work/balance0988, uncommitted on 87f0b60. Version NOT bumped yet.

## In code already (tests/v0988_test.gd, 17 checks passing)
- Balance.BOSS_EVEN = 1, Balance.MUTATOR_MAX = 3 (game rules now)
- Anvil 12 stacks (content/effects/anvil.tres)
- chef waits for the smoker (smoker_hour, chef_pile_full)
- wiki lines for the three
- NEW since: Balance.LANDED_FULL := 0 (lab-only switch), run.gd landed_dmg(tank), run_effects add_area(..., mut)
  -> Backfire's cone blast and Toxic's clouds use landed_dmg. Default 0 = no change. No test yet.

## Lab results (in tools/balance/results/, copied from /tmp/mmmlab)
bal0988_full6 / look: in the Follow-up Survey (section D).
bal0988_muts (36 builds x seeds 601,602; "none" baseline dies at 34.3):
  as is: fixated 1.29, spread .82, marked .78, dregs .77, chill .36, pent_up .14, opportunist .12, volatile .11,
  cull .07, overkill .06, primed .03, toxic .03, deadeye -.02, backfire -.07, steady -.07 (sem ~.15)
  x3: dregs 1.29, opportunist .52, overkill .40, steady .39, toxic .28, primed .25, deadeye .25, cull .24,
  pent_up .18, volatile .16, backfire -.13.  Anvil(12)+Fixated over Fixated: +.63
bal0988_tuned: toxic 20 -> .46; cull .4 -> .37; deadeye 20 -> .36; pent_up 1.0/cap 3.0 -> .36;
  primed 50 units +180% -> .25; volatile .3/.03 -> .28; backfire 120 -> -.15; chill + opportunist(.9) -> 1.66
bal0988_landed (LANDED_FULL=1): backfire 12 -> -.11, 36 -> -.12; toxic 4 -> .24, 8 -> .62
bal0988_six (RUNNING, started ~18:30, 1656 flights): the proposed numbers on seeds 603-606 + toxic 6 full on six.
  `python3 tools/balance/bal0988.py six_table` (in /tmp/mmmlab with GODOT set) prints six-seed gains.

## Findings
- Flashpoint: whole burn lands at once, no stacks. A flash kill has empty `counts` in run.gd _on_enemy_killed ->
  _death_behaviors does nothing; overkill needs counts. Spread, Opportunist, Culling, Toxic, Volatile, Overkill
  flew EXACTLY the same on 10 of 13 Flashpoint builds; Chilling on 7. (deep_fryer_lard, meltdown_hooch,
  tesla_hooch are Flashpoint builds where they did act.)
- Opportunist acts on 14 of 36 builds (mean +1.3 at +90%, hellmouth_napalm +6.8), nothing on 22.
- Backfire: goes off at most once a vent (>=70% heat on letting go, 3 s cd); 10 builds never vent (cooling 0.00);
  its stacks ~1% of damage at 120. Steady/Deadeye/Anvil add to the volley's count at full dmg; Backfire and
  Toxic land bare prof["dmg"] stacks.
- unit_bonus is an additive pool (set_bonus, exo_bonus, fixated, pent, primed, dregs...), so +X% mutations
  are diluted on finished kits.
- Boss damage is only ~1.7% of a run's damage.

## Follow-up Survey (slug 613de968-b460-440c-a2d0-a798d31e3c95, doc survey/follow0988), 23 questions now
Section M added 22 Nov (M1 six that get there, M2 Culling, M3 Primed+Volatile, M4 Backfire, M5 landed stack
strength, M6 Flashpoint). Builder /home/claude/survey_follow0988/build.py. NOT answered as of 18:20.

## Still to do for v0.9.88
- read survey answers; apply mutation numbers per M1-M6 (content/effects/*.tres + descriptions + wiki + tests)
- D1-D5 items; E2 says when it ships
- balance notes doc must correct: Last Call exotics (Radiation Sickness +2.0, Fried Stiff +6.8; Dirty Bomb is on
  Test Kitchen Rad only, +0.1) — claude/balance-report-v0987.md section 2 has it wrong
- bump 0.9.87 -> 0.9.88, README section, move v0.9.78 section to HISTORY ("Everything before v0.9.79"),
  wiki regen, full suite idle, deep soak 30 min, project doc, squash on 87f0b60, push, verify
- then refit the score on six seeds under the new rules (C4)

## Update 19:40 — six seeds done (bal0988_six, 216 pairs each, sem ~.09; "none" dies at 34.0)
opportunist .9 -> .41 | overkill 6 -> .39 | toxic 20 bare -> .38 | toxic 6 full -> .33 | deadeye 20 -> .33 |
pent_up 1.0/3.0 -> .32 | volatile .3/.03 -> .29 | steady 36 -> .27 | primed +180% -> .26 | cull .3 -> .20
Non-Flashpoint builds only: toxic .56, overkill .51, opportunist .64, volatile .38, cull .28 (Flashpoint ~0).
Opportunist acts on 14 builds (+1.05 there, max +4.3 hellmouth_napalm). Inert on all six seeds on 9 flash builds
(toxic, overkill, cull; volatile 10).
Survey section M rewritten for six seeds: M1 third-or-half, M2 Culling, M3 Backfire, M4 landed stack strength,
M5 Flashpoint. 22 questions. Published version 1795404633-b52e. Still unanswered at 19:30.
Full suite green on the uncommitted tree (127 tests; v0984 guide check updated; v0988 has 19 checks).

## Update 20:05 — Follow-up Survey answered (all rec except D3 level, E2 with)
E2: balance release is HELD, ships with the loot overhaul. E1: recipe table page + short survey first (published, see loot notes).
Done in code since (uncommitted, work/balance0988):
- mutation numbers (opportunist .9, overkill 6, deadeye 20, pent_up 1.0/3.0, volatile .3/.03, steady 36, primed 1.8, cull .3, toxic 7) + texts
- Balance.LANDED_FULL = 1 (game rule), Balance.FLASH_KILLS = 1 (Toxic/Volatile/Overkill on a flash kill; enemy.flash_key/flash_t; _death_behaviors(.., flashed))
- backfire_secs mechanic (stacks = secs x gun flow); content still backfire = 12 (number not chosen: 3 s -> +.15 two seeds; 5 s flying)
- Flashpoint cost_text; exotic_table Jelly Sieve x_seep .15 / x_seep_health .4 (NOT synced to /tmp/mmmlab; final level must be re-flown at the end
  against the then-next-best build, because raised mutations change every full kit: full kits wear 7 mutations incl. the raised ones)
- tests NOT yet updated for these (v0969 backfire==12, v0970 etc. may fail) ; wiki not regenerated
FOUND: bosses come every 5 levels from threat 5 (BOSS_FROM 4), not 20 (lab flights start at 20). Told the user in the recipe page/survey A1.
FOUND: Grease Fire's 3/4-piece "burning kills" splashes are dead on its two Flashpoint Showroom builds (survey A3).
Lab queue now: flash (Toxic 7 / Volatile / Overkill with flash kills, six seeds) -> backfire2 (5 s six seeds, 3 s four more).
TODO lab: full6b baseline under new mutations; level test (Balance.DEST_GROWTH override); Feeding Frenzy rework (+2.5 target over plain T5 nozzle);
Cracked Open new rules (for a yes); Bandolier Thermite kit search; final: re-fly 36, tune Sieve, report.

## Update ~21:40 — lab results + overhaul compartment 1 started
flash (six seeds, new rules): overkill x6 +0.54 (Flashpoint builds +0.58), toxic 7 full +0.43 (+0.42), volatile 30/3 +0.50 (+0.72).
backfire by flow (two seeds): 1 s +0.01, 2 s +0.07, 3 s +0.15; 5 s six seeds flying (backfire2). Shares 5-26% of damage on venting builds.
sieve (six seeds, mixed baselines!): 1.5/.8 51.8; 1.0/.8 48.4; .5/.8 46.9; .25/.4 44.5; .2/.4 45.2; .15/.4 44.4. In code now: .15/.4 (retune at the end).
Lab queue: backfire2 -> frenzy -> crack2 -> bando_a..d (tools/balance/bal0988.py; outputs /tmp/b88_<stage>.out; results in /tmp/mmmlab/tools/balance/results/, copy back!).
Lab copy /tmp/mmmlab does NOT have: Jelly Sieve nerf, RecipeDB/named/drops code (loot overhaul). Sync only between queue runs.

OVERHAUL (docs/LOOT_OVERHAUL_BUILD.md has the plan + checklist):
- scripts/data/recipe_db.gd (RecipeDB) written: ids mut_<type>, plc_<dest>, tro_<dest>, "ichor"; pools "tro@<theme>", "plc@<theme>".
- GameState.named + add_named/named_count/_take_named/named_short; can_afford/pay know named + pools; saved/loaded; bank_run banks result["named"].
- run.gd: named, _place_due, _drop_named(e, center, weight), _win_named; result "named"; Balance.PART_DROPS := 0 gates salvage + boss keystone.
- hud.gd result screen: MATERIALS line.
- tests/v0988_loot_test.gd: 29 checks pass. FULL SUITE NOT RUN since these changes (PART_DROPS=0 will break old drop/filter/order tests).
- Cost model decided: each tier step = that tier's commons + cash (as a fresh craft of that tier) + named step; fresh build at tier N = sum of steps
  from the lowest tier; "build next tier" = today's forge_up moved to the Workbench with the step cost.
Recipe page + survey published (see loot notes). Follow-up decisions doc published.

## Update ~22:30
Backfire: 3 s +0.19, 5 s +0.31 on six seeds -> content/effects/backfire.tres: backfire_secs = 5.0 (v0969 test updated). M3 said report before it ships.
OVERHAUL compartment 2 core is in game_state.gd (tests/v0988_loot_test.gd: 67 checks pass):
  _tier_cost(base) [old craft_cost], step_cost(lane, tier, set_id), build_cost(lane, tier, set_id, from), craft_cost(base) [recipe],
  recipe_named(it), keystone_cost/can_craft_keystone/craft_keystone, can_boss_mark/boss_mark_cost/set_boss_mark/worn_marks (item field "bmark";
  "mark" was already the loot filter's tag), greater_cost/can_set_greater/set_greater, set_piece_cost(piece, tier)/craft_set_piece(piece, tier:=1),
  forge_up_cost = step_cost (BUILD NEXT TIER), mutate_cost(it, behavior)/mutations_for(it)/mutate(uid, behavior), scrap returns half named
  (_scrap_gains out["named"]), cost_text names materials, compute_loadout adds marks to g["mult_<pool>_pct"].
  DECISION: every set piece starts at T1 (the piece def's tier never bound a piece's tier) -> the page's "lowest tier" column is wrong: fix in the page.
NOT DONE in compartment 2: UI (Workbench: BUILD NEXT TIER text, set piece craft text, keystone crafting list; Refine: mutation picker, boss mark, greater roll),
  wiki text, the 8-Ball's craft steps (craft_for_ad uses craft_cost), FULL SUITE not run yet (expect many old tests to fail: drops, filter, forge-up costs, mutate).

## Update ~23:15 — lab queue finished; WIP committed + pushed (cd1ac70 on work/balance0988)
Feeding Frenzy (3 builds, six seeds): plain T5 Bloom 42.3; as it was 41.3; Bloom lines + streak hold 6 s 45.1 (+2.9) -> IN CODE
  (content/keystones/feeding_frenzy.tres: cone_pct 1.0, heat_pct -0.2, near_pct 2.2, near_range 280; Balance.STREAK_HOLD 6.0).
Cracked Open: ten rules (boss at once, all armored at touch, stun x2, wider, more links): none > +0.4 (two seeds). As is 34.6, Lance 36.1. Left as is (survey D3).
Bandolier Thermite: as is 29.5 (six seeds). Best: exo_thermite_nozzle_3 (Lance) + key flashpoint + fuels thermite/rad/lard: 31.9; + pump siphon 33.0;
  + nozzle bloom 33.1; both lanes: 34.65 (six seeds, from the log: commas in a label broke the CSV). NOT YET APPLIED to BuildAds (survey D4; ads are
  generated by tools/showroom/make_ads.py — the ads' "how" text also quotes mutation/keystone/exotic texts that changed: regenerate before release).
Recipe Survey now has section D (D1 Feeding Frenzy, D2 Backfire, D3 Cracked Open, D4 Bandolier kit, D5 lane blueprints, D6 chosen mutation): 17 questions,
  version 1795410730-927e, unanswered at 23:10. Recipe page updated (sets from T1; "nothing is released").
Full suite at cd1ac70: 128 tests, failing only: v0932 (8-Ball crafts a T4 set piece again at T5 -> should RAISE it), v081 (8-Ball craft plan),
  v0984 (drop queue / six parts a kill: feature goes in compartment 4). Old tests got G.grant_named(100000) after new_game().
UI done: refine page has mutation picker (wb.mutate_pick, buttons "Mut_<id>", "MutateButton"), boss marks (wb.mark_theme, "Mark_<dest>"),
  greater roll buttons ("Greater_<i>"), BUILD T<n> FROM THIS PART (name still "ForgeUp").
NEXT: compartment 3 (bill of materials: needs for a build; Map marks + list; 8-Ball flies where the scarcest missing material drops, raises parts instead
  of re-crafting; FIGHT button line; run summary "how far"); then 4 (remove loot filter etc.), 5 crew, 6 places, 7 old saves, 8 guide/ads/tests/careers.

## Update 00:15 (23 Nov) — end of the turn's work; pushed 8e455a8 on work/balance0988 (NOT a release)
Compartment 3 started: ad_bill / ad_needs / need_dest / needs_by_place; ad_plan has "material" steps (scarcest first) and set/lanes/keystone are
"farm": false; ad_next_step returns "open" (unlock) when a scarcer material's place is locked; eightball_craft_plan: "lane" builds at T1, "key" builds
the keystone, "raise" (last) = forge_up one tier, "mutate" names the mutation; CRAFT_KINDS has key and raise.
tests/v0988_loot_test.gd: 78 checks pass. Full suite: 128 tests; failing: v0984 x9 (drop queue; goes in compartment 4), v0980 x1 (precondition: no ad
with a plannable unlock + empty sub; revisit).
docs/LOOT_OVERHAUL_BUILD.md has the checklist. Recipe Survey (17 q) unanswered at 23:10.
TODO next turn: read survey (db_get a7b4e239-..., survey/recipes0988) -> apply answers to RecipeDB/content; finish compartment 3 (Map marks+list in
scripts/ui/map_tab.gd, FIGHT button line, run summary "how far", 8-Ball builds by default, targeted-loot picks removal), then 4-8; BuildAds regen
(tools/showroom/make_ads.py) incl. Bandolier Thermite kit (Lance exo_thermite_nozzle_3, key flashpoint, fuels thermite/rad/lard, lanes nozzle bloom,
pump siphon); Jelly Sieve final level; places levelled flights (Balance.DEST_GROWTH override); careers (dev/auto_career) before/after; release 0.9.88.

## Update 23 Nov ~05:45 — v0.9.88 RELEASED (commit 1e202df on work/balance0988 = versions/v0.9.88; tag on the public repo)
Recipe Survey answers (all rec) applied: A3 grease splash on flash kills (Balance.FLASH_SPLASH), D5 every lane known, C2 crew + strays on
materials, C1 places levelled (WorldDB), D4 Bandolier Lance in the Showroom (tools/showroom/builds0988.json, make_ads.py default).
Lab (bal0988.py: final6, grease, level, sieve2, bt_ad, lab_all, lab_lev; results copied to tools/balance/results/):
  final6 (pre-levelling): mean 37.8, 30.8..48.0; themes armor 38.2 balanced 37.2 health 38.3 shield 37.7.
  level: health -1.48 (36.8), armor -0.44 (37.7). oven_mitts_rad 48.1, oven_mitts_lard 46.6, hot_plate_napalm 42.9, boiler_room_hooch 29.9.
  grease splash: -0.13 / +0.03. sieve2: .05 -> 40.8, .10 -> 43.1, .15/.4 (game) 44.4, .25 -> 47.2. Kept .15/.4.
  lab figures (bare, 2 seeds, levelled): T4 29.3, T5 33.7; bare T5 by theme: balanced 34.4, armor 34.3, shield 33.9, health 32.3.
Also built: Map place panel (_materials_here), 8-Ball A KEYSTONE instruction farms + builds (key_craft), hunt blocked, old-save migration
(_pre_overhaul: craft on once + load note), ad_bill/ad_needs memoized per _rev, guide section Wiki._materials().
Docs: claude/godot-build-v0.9.88-readme.md, claude/design-decisions-v0988-recipe-survey.md. docs/LOOT_OVERHAUL_BUILD.md updated (in repo).
FOUND: the container only runs background processes while a tool call is executing -> wait with a foreground sleep/poll loop.
FOUND: `pgrep -f "pattern"` inside `sh -c 'while pgrep -f ...'` matches itself -> never ends. Poll for the "exit N" line instead.
FOUND: v0984's 600 ms check reads 1,100 ms under 4 parallel tests, 250-430 alone -> now best of three starts.

NEXT STEPS SURVEY published: slug a039be1d-ae98-4a37-a91b-de2cd3f5e5de, doc survey/rest0988, version 1795441309-8959,
builder /home/claude/survey_rest0988/build.py. 16 questions + text: A1-A3 what goes, B1-B5 screens, C1-C3 amounts/8-Ball,
D1-D4 lab (Oven Mitts, weakest builds, levelling side effects, walls report), E1 order, E2 text. UNANSWERED.
NOT DONE: score refit (v0.9.87's fit is in the game), unattended careers / RecipeDB.SCALE, compartment 4 (what goes), the screens.

## v0.9.89 released (23 Nov): commit 3e195f0 on versions/v0.9.89, work branch work/removal0989
- Next Steps Survey part 1 done: A1-A3, C3 (filter out), B1-B5 (screens), C2 (next build), D3 (Napalm bp threat 3).
- Lab reports D1/D2/D4 in the project (claude/reports-v0989-oven-mitts-hooch-walls); nothing applied.
  Waiting on the user: D1 number (om_boss 0.6 -> 0.2 = 41.6), Whole Hog 4 conversion (trophy a boss), BRH kit.
- NEXT (E1 order): C1 careers on v0.9.87 (87f0b60) and the new build -> RecipeDB.SCALE (report before release);
  then the score's refit on six seeds (score0986.py base/muts/full/layers/ladder, fit, export).
- Tools: /home/claude/tools/tn.sh name... (tests 4 at a time, 240 s each; use halves /tmp/half1.txt /tmp/half2.txt),
  dev/screens_shot.tscn under xvfb-run, dev/compile_all.tscn, tools/balance/bal0989.py (walls, walls2, om, om2, ks_*).
- Deep soak is near its limit: 717/797 ms pass, one 1,066 ms fail (cause not found). GODOT env must be set.
- tools/run_tests.sh hangs to 900 s on a runtime script error: prefer tn.sh.

## 2026-11-23: test careers on v0.9.89 (report in the project: claude/careers-report-v0989.md)
- Tool (UNCOMMITTED in the repo working tree, branch work/removal0989, on top of 3e195f0): dev/career_lab.gd/.tscn, dev/career_probe.gd/.tscn,
  tools/careers/ (an.py, final.py, run.sh, j2.txt, j3.txt; they read /tmp/car/<OUT>). Ship with the next release (README Project layout entry, .uid via --import).
  career_lab args: build seed hours out events [keep truck help cats crew next checkin stopdone save snap load then].
  Run data copied to /home/claude/notes/careers0989/ (b1 = two 30 h Oven Mitts careers; b2 = the eight builds, v_help, v_truck6, second; three end saves).
- Findings (all in the report): 0-4 h nothing (cold AUTO leaves before the first boss; 790 of 1,027 pre-boss runs flown for boss drops or an
  unreachable blueprint threat; first Sprinkles to armor, the 5,000 reserve, the Overseer and quality on starter parts); 4-13 h well paced;
  T5 gate at threat 24 holds weak builds up to 7 h; tempering 9.52 M is the only late sink; nothing left at 16-24 h; piles of Sprinkles,
  favor, named materials (bill ~570 a build vs 2,400 an hour).
- Bugs found, NOT fixed (for a survey): eightball_craft_plan puts a set piece in the exotic's slot (7 of 8 careers never wore the exotic);
  craft_exotic builds on the exotic's own lane, not the build's; ad_match_missing counts the second fuel on one-tank (saddle) builds, so 26 of 36
  builds are never finished and the wish list never takes over; kit_signature changes with every piece, so the Shoggoth goes cold again;
  raise_step's "lane" step re-forges another build's set pieces when MY BUILD changes.
- Ten proposals listed in the report's section 6. Nothing applied. Next: a survey (with the three open v0.9.89 questions: Oven Mitts om_boss 0.2,
  Whole Hog 4, Boiler Room Hooch kit), then the fixes as one tested release, then the careers again to compare.

## 2026-11-23 (evening): Career Progression Survey published
- Artifact "Career Progression Survey (after v0.9.89)": slug 18e7f245-a796-44d8-b78d-20ae03b8a49b, url https://claude.ai/artifact/45NzkSqMJHXsS3sNCsKLNW,
  db doc `survey/careers0989` (fields answers{qid:{pick|picks,note}}, submitted, updated, answered, total). 22 choice questions + G2 text.
  Source: /home/claude/notes/survey_careers0989/ (sections.py, build.py -> index.html). db test doc written and deleted.
- Sections: A pace (A1 total hours, A2 first boss), B start (B1 first Sprinkles, B2 quality on starter parts, B3 keystone's slot,
  B4 Shoggoth memory by build, B5 8-Ball only flies for what runs can reach, B6 Chemicals), C middle (C1 T5 gate 22, C2 exotic's slot),
  D late (D1 tempering spread, D2 named amounts at T4/T5/exotic, D3 favor buys materials), E finish (E1 what finished means,
  E2 on finish [many], E3 Showroom count + Berries, E4 second build leaves the first alone, E5 fly New Truck careers),
  F left over (F1 Oven Mitts om_boss 0.2, F2 Whole Hog 4, F3 Boiler Room Hooch kit), G order (G1 two releases) + G2 text.
- New facts found for it (project doc claude/careers-report-v0989-addendum.md): prestige exists (New Truck from threat 15 first / 20, Berries for depth,
  Emporium 824); careers reach threat 15 at 4.7-7.6 h; Berries at h8 6-28, h16 20-33, end 23-37 (Freezer 64/67); Chemicals 21-190 in first 4 h;
  Smokehouse bought out h 11-17; storage overflow is SOLD (0.25 a unit), not wasted (corrected in the addendum).
- When the user says done: db_get survey/careers0989, write claude/design-decisions-v0989-career-progression-survey.md, then plan the release(s).

## 2026-11-23 18:50: survey answered (all 22 = the recommended), "build as needed. both releases"
- Decisions doc written: claude/design-decisions-v0989-career-progression-survey.md.
- Reading taken: G1's two releases. Release 1 = v0.9.90 (B1-B5, C2, E1, E2, E4, F1-F3) shipped, careers flown again; release 2 = v0.9.91
  (C1, D1-D3, A2/B6 numbers) built, numbers BROUGHT FOR A YES before they go in (the survey's promise + standing rule). Then E5 New Truck careers, E3.
- Branch work/careers0990 (from work/removal0989 = 3e195f0), with the uncommitted career lab files.
- v0.9.90 progress (game_state.gd, uncommitted): build_xslot/build_sets_fill/build_slot_piece_owned/build_role/STANDIN_STEPS; craft plan (xslot free,
  no raise of replaced parts, kslot stand-in, exotic on build's lane); first_tier_cash/first_tier_floor/first_tier_still/eightball_still/_armor_waits;
  build_raise_step in improve_kit + my_build_status (pieces to build first); ad_next_step waits (step_out_of_reach, truck_meets_boss, _waits_text);
  _depth_plan; ad_match_missing (exotic required, fuels by tanks); _plan_set_swaps xslot last; kit_signature "b:fuels|sets|key" + _shog_kin + _shog_migrate;
  _build_finished (stats.finished, stats.build_since, milestone finished_<id>, finished_cards, loadout). TODO: hub card, F1, F3, tests, wiki, README, careers.
- 19:xx careers batch on the v0.9.90 code launched: /tmp/car/j4.txt -> /tmp/car/b3 (8 builds, 26 h, stopdone=0). Before = /tmp/car/b2 (and notes/careers0989/b2).
  tests/v0990_test.gd passes (69). Patched: v0939 v0967 v0972 v0973 v0976 v0977 v0979 v0981 v0984 v0989 v081. Still to do: wiki text + regen, README, bump, suite, soak.

## v0.9.90 state at ~20:15 (release 1 of 2)
- Code done + bumped to 0.9.90 (bump_version ran; footer "THE ROAD TO A FINISHED BUILD"). Wiki text edited + WIKI.md/CONTENT_CATALOG regenerated ONCE
  (regen again at the end). F1 om_boss 0.2 (+ text); F3 tools/showroom/builds0990.json -> make_ads -> "Boiler Room Redline" (lab 33.0, lab5 34.4, gain 1.4).
- README section drafted in /home/claude/notes/readme_v0990.md with @@CAREERS@@ and @@TESTS@@ placeholders: insert at README top (after title para),
  retitle line 1 (v0.9.90 (the road to a finished build; v0.9.89 what MY BUILD needs; ...), move "## What's new in v0.9.80" section to HISTORY.md,
  "Everything before v0.9.81 is in", Project layout entries (dev/career_lab.tscn, dev/career_probe.tscn, tools/careers/, tools/showroom/builds0990.json),
  tests list entry for v0990_test (69 checks).
- Careers on the new code: /tmp/car/j4.txt -> /tmp/car/b3 (relaunched 20:05 after the first_tier_cash cache fix; ~65 min). Before = /tmp/car/b2.
  Compare with OUT=b3 python3 /tmp/car/an.py table ... and final.py (set os.environ OUT).
- Seen in a 9 h Oven Mitts flight on the new code: first boss ~0.7-1.0 h (was 3.7), 5 pieces 1.4 h (4.6), keystone 2.0 h, exotic WORN 3.8 h,
  T2 4.1, T3 6.8, T4 8.6 h. Between 4.2 and 6.8 h the kit's next tier step (3,200) was starved by the Overseer (it buys every 4 s down to the
  5,000 floor; the 8-Ball only spends at the hub): this is B1's other option ("MY BUILD's next step saved for at every tier"), NOT chosen: bring as evidence in release 2.
  The exotic's cash is saved for by the "exo" sub-goal (hands spend nothing meanwhile, ~0.9 h).
- After careers: full suite (tn.sh halves), deep soak 30 min (GODOT env), README, regen wiki+catalog, --import, commit, push versions/v0.9.90, check Actions + public tag,
  project doc claude/godot-build-v0.9.90-readme.md (README section) + careers after-report.
- Release 2 plan (numbers for a yes): C1 TIER_UNLOCK[5]=22 + line; D1 temper caps by tier (T2 4, T3 6, T4 8, T5 10; keystone by top tier; no Malevolent gate?) + cost table
  (~3 M a build, most in the T5 band); D2 T4/T5/exotic amounts x2-3 with place materials and trophies; D3 favor shop prices (trophy ~1,000, place ~200);
  A2 first boss at 0.5 h (T1 price or boss pools); B6 Chemicals (find the shortfall). Then E5 New Truck careers, E3 Showroom count + Berries.

## 2026-11-23 late: v0.9.90 after-flights (b3) found two holes, fixed, re-flying as b4
- b3 (first 4 careers on v0.9.90 code): om_away finished 16.6 h, grease 17.6, glacier 18.8; tesla_ion WORSE (5 pieces 9.9 h, keystone never):
  (1) hunted keystone's armor trophies at rust flats 7.5 h (110 runs, boss never killed) while set pieces lacked 1 Crater Glass each;
  (2) from 11 h on "waiting on the first boss (the truck leaves before it)" for 15 h with a T5 kit: death cap at rust flats never lapsed.
- Fixes in main (WIP commit amended): first pieces first (_ad_bill 4th element, _ad_needs "first" sort); dry boss runs (DRY_RUNS 3, DRY_HOLD 1.5,
  eightball["dry"], boss_out_of_reach, need_dest picks another place); shog death memory keeps the kit's hold (4th element), cap rises with the score.
  Tests: v0990 now 89 checks; v0979 patched.
- b4 = all 8 on final code: /tmp/car/b4, jobs /tmp/car/j5.txt (tesla first). b3 = diagnostics only (4 complete careers, old code).
- Worktree /home/claude/mmm2 (work/pace0991) reset onto main WIP + r2 logic patch (/tmp/r2_logic.patch): C1 t5 22, D1 temper caps/table, D2 SET_STEP/EXOTIC,
  D3 favor buy (buy_named, eightball_favor_buy), savestep (next_step_cash, Overseer floor), SHOWROOM_RUNS, TIER1_CASH_MULT; lab `tune=` knobs + klevel/ktemper/named_favor columns.
  run2.sh = launcher for the worktree. size.py = sizing tables.
- Evidence for savestep: tier opens vs worn (b3): om_away T4 open 3.0 h worn 8.8; deep_fryer T5 open 2.7 worn 7.0; Overseer buys to the keep every 4 s.

## b4 v3 launched (final release-1 code, commit WIP amended). Further fixes after b4 v1/v2 + quick flights q1-q5 (last_call_rad, freezer_ion had a 5.5 h hole):
- first tier's commons held from the Overseer/quality (first_tier_mats, first_tier_holds; overseer_affords + improve_kit check)
- every locked place's unlock is tried (ad_next_step "opens", _unlock_goals), not the first alone
- truck engine: farmed + held, paid out of the reserve like the first tier (_engine_floor)
- threat push flown despite the sheet's doubt until 3 dry pushes (push_out_of_reach, eightball["dry_push"])
- set blueprint favor is a goal, first (_set_favor_goal)
- dry bar is the kit's (max hold over dry places + 1.5), not per place
- shog death cap rises with the kit's score (died[dest][3] = hold at death)
- harness: player's still attachments obey overseer_affords
- q5: last_call first boss 1.3 h (was 6.1), 5 pieces 1.6 h; freezer 1.8/2.0 h (was 4.9/-)
- v0990 test: 106 checks. Must re-run whole suite. dev/_p.* probe removed.
- Release-2 notes: exotic's 24,000 saved before T2's 1,200 steps ("hands spend nothing meanwhile") -> T2 late (freezer T2 not by 6 h); Overseer starves tier steps.
- B6 finding: commons drop by pool (armor->Scrap, shield->Chem, neither->Bits); under threat 5 nearly all Bits: Last Call 2 h: chem 10, scrap 118, bits ~4,900.
  Worktree knob PLAIN_DROP [scrap share, chem share] (tune=plain:0.33,0.33), own rng stream.

## v0.9.90 SHIPPED (2026-11-24 ~07:25Z): commit 5895404 on work/careers0990, pushed versions/v0.9.90, Actions success, public tag v0.9.90.
- Project docs: claude/godot-build-v0.9.90-readme.md, claude/careers-report-v0990.md. Career data: /home/claude/notes/careers0990/b4 (final flight), /tmp/car/b2 = before.
- Suite 128 pass (v0990: 106 checks). Soak OK 702 ms (first 931 ms -> build_slot_piece_owned cached per state, eightball_craft_plan memo wrapper).
- Final b4 table: first boss 0.9-1.8 (3.3-5.8); 5 pieces 1.0-2.0; exotic worn 8/8 (2.9-6.0); T5 6.6-14.1; finished 8/8 11.7-21.1.
  Worse: Grease keystone 9.6, deaths 24, best 29 (36); Freezer keystone 9.7, best 37 (42).
## Release 2 (v0.9.91) in progress: worktree /home/claude/mmm2 = 5895404 + /home/claude/notes/r2_logic.patch (staged, not committed).
- Knobs (career_lab tune=): t5, set4, set5, exo, tcost, tcap, fplace, ftrophy, savestep, showroom, t1, plain, exotier.
- Flights: /tmp/car/r2 from j6.txt (r2_om, r2_boiler, r2_tesla, r2_lastcall with tcost table + plain 0.33/0.33 + exotier 3 + savestep on; r2n_om, r2n_boiler with savestep:0, exotier 0).
  Then j7.txt (A2 shorts 2 h: showroom:5, and showroom:5;t1:0.6) into /tmp/car/a2.
- Then: survey artifact "Pace numbers" (copy /home/claude/survey builder), numbers for a yes; NOTHING of release 2 ships before the yes.
- After the yes: UI (favor buy on Map place panel, temper text), tests, wiki, README, release v0.9.91. Then E5 New Truck careers, E3.

## r2 flight iterations (worktree, nothing shipped)
- r2_old: savestep + exotier 3, tempers at end (old order): om T2 2.2 T3 3.7 T4 5.7, T5 ~8.5; boiler T5 7.5. Shed cap blocked T5 steps 2 h (900 Bits vs cap 600-750).
- r2_old2: + temper before tier when cheaper, table [300,400,600,800,2000,3000,8000,12000,100000,160000]: tempers spread (kt 24 at 4 h) but tiers ~1 h later.
- r2_old3: + Shed first (eightball_shed, next_step_cash reserves shed cash): om WORSE (T5 12.1): savestep reserved the keystone's +9 temper (100k) while runs earned 20k -> Smokehouse frozen (ups 13-17 from h5.5 to h13).
- r2 (current): + SAVE_STEP_RUNS 3 (a step is reserved only if <= 3 x haul_avg["sold"]). Knob saveruns.
- b4 om per-run earnings: 1h 331, 2h 523, 3h 1.7k, 4h 2k, 5h 6.3k, 6h 9.1k, 7h 11.5k, 8h 14.4k, 9h 17.9k, 10h 39.5k, 12h 68.5k; upgrades 13 at 4h, 102 at 8h, 149 at 12h.
- Shed: cap 150 + 150/level; T4 step asks 400 of a common, T5 900, temper +n asks 60n.
- Survey plan (8 questions): Showroom runs; T1 price; plain drops; next step saved for (R runs); exotic after tier 3; temper table; T4/T5/exotic amounts; favor prices. Builder at /home/claude/survey2 (build.py constants set; sections.py to write). KEY mmm-pace0991-survey-v1, DOC survey/pace0991.

## 2026-11-24: release 2 numbers flown; survey out; WAITING FOR THE USER'S ANSWERS (nothing of v0.9.91 ships before)
- Survey artifact "The Pace Numbers (before v0.9.91)": slug fafae65f-7e32-4f60-939c-a3d80bd71fc9, https://claude.ai/artifact/XzYPfJrSqtxF7D1p1n9zc8, db doc survey/pace0991. Builder /home/claude/survey2 (copy in notes/survey_pace0991).
  Questions: A1 first boss (rec: Showroom 5 runs + T1 x0.6), A2 plain drops (rec even thirds), B1 saving (rec none), C1 temper table (rec flown), C2 amounts (rec flown), C3 favor (rec 200/1000).
- Project doc: claude/pace-flights-v0991.md. Flight data: /home/claude/notes/pace0991/{r2,r6,a2}.
- Worktree /home/claude/mmm2 (branch work/pace0991) = v0.9.90 commit 5895404 + staged logic (patch notes/r2_logic.patch): knobs in Balance:
  TIER_UNLOCK[5]=22, TEMPER_TIER_CAP, TEMPER_CASH_TABLE, SET_STEP 4/5, RecipeDB.EXOTIC, FAVOR_PLACE/TROPHY, SAVE_NEXT_STEP(+SAVE_STEP_RUNS), EXOTIC_AFTER_TIER,
  SHOWROOM_RUNS, TIER1_CASH_MULT, PLAIN_DROP, FIRST_BOSS_POOLS; raise_step temper order; eightball_favor_buy; eightball_shed; C1 status line.
- After answers: set defaults per answers (SAVE_NEXT_STEP false if "none"; make eightball_shed independent of savestep), UI (Map place panel favor buy; temper block text; Refine),
  tests v0991, wiki, README, catalog, full suite, soak, release v0.9.91. Then E5 New Truck careers, then E3.
- Also noted: my_build_status done text still says "farming where it pays best" while the plan flies for depth (fix wording in v0.9.91).

## v0.9.91 SHIPPED: commit b6853c5 on work/pace0991 (worktree /home/claude/mmm2 is now the current tree), pushed versions/v0.9.91, Actions success.
- Survey answers all recommended (A1 both, A2 even, B1 none, C1/C2/C3 flown). Docs: claude/godot-build-v0.9.91-readme.md, claude/pace-flights-v0991.md.
- Final flight /home/claude/notes/pace0991/f1: finished om 13.1, boiler 12.4, tesla 11.0, lastcall not by 18. Suite 129, soak 692 ms.
- NEXT: E5 New Truck careers (three trucks each: sold at first offer, hour 8, finish), then E3 (Showroom FINISHED N OF 36 + stamp + Berries number for a yes). Score refit / Showroom lab figures still owed.
- Use tools t2.sh / tn2.sh / compile2.sh / run2.sh (worktree) from now on.

## v0.9.92 SHIPPED (worktree mmm2, branch work/pace0991): Showroom FINISHED count/star/stamp (E3 minus Berries); New Truck careers (E5) in README + claude/godot-build-v0.9.92-readme.md. Data notes/trucks0992/t1.
- Berries/h: first offer 3.7-5.1, h8 2.8-3.2, finish 2.4-2.7. ASKED USER: Berries for a first finish, recommend 15 (alternatives 10, 25). Not in until yes.
- Still owed: score refit / Showroom lab figures.
Wed Nov 25 08:54:52 PST 2026 v0.9.93 d3967dd + v0.9.94 released from /home/claude/mmm2 work/pace0991; FINISH_BERRIES 15; PanelKit bg hold; gui assessment doc in project (options A-D, B recommended, not started)
Wed Nov 25 14:34:31 PST 2026 v0.9.95 released (GUI: swap/tree_sig, keep memo, virtual rows). Score refit lab running in /home/claude/mmm_lab (detached worktree at v0.9.94 + balance_lab fix), log /tmp/lab95.out, script /tmp/lab95.sh; old results in /home/claude/notes/score0995_old. Next: v0.9.96 = refit (copy score_fit.gd, results csv, tests/data/v0986_kits.json), Showroom lab5 figures.
Wed Nov 25 17:28:01 PST 2026 v0.9.96 released (score refit + lab figures; careers s96old/s96new in notes/score0996: best threat at h10 1-3 lower, flagged to user). GUI: in-place updates for clicks and planner stash index NOT done (need talk). Nothing else owed.
Thu Nov 26 05:41:54 PST 2026 v0.9.97 released (hands first, overseer stills, catch-up freeze, status stopgap). Status sheet survey artifact slug 0ff4e25f-da20-4088-8f8d-43b724dc4f3f, db doc survey/status0998, builder /home/claude/survey3. Open: away cap (user's call), 8-Ball after New Truck, status sheet rework after survey, GUI in-place rework.
Thu Nov 26 12:31:08 PST 2026 v0.9.98 released (away cap 8h for five machine, 8-Ball waits for a build). Status sheet survey still unanswered (slug 0ff4e25f..., doc survey/status0998).
Thu Nov 26 12:51:40 PST 2026 v0.9.99 released (status sheet rail+cards from survey; B1 mixed case NOT possible: gristle.ttf has no lowercase; offered second font candidates). Screens via xvfb-run + opengl3 work: dev/status_shot.tscn.
