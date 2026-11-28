# Log scan: v0.9.96 session of 25 to 26 November 2026

Files: `mmm_2026-11-25_19-16-15_v0.9.96.log` (56,124 lines) and `career_2026-11-26_04-36-12_v0.9.96.log`.
The session: the v0.9.89 save imported, a New Truck at once (Spicy Level 7), then 9h15m and 121 runs on a
custom build ("Whatever from nothing": Meltdown set, Reaction Chamber keystone, Half-Life Throat exotic), flown
by the 8-Ball. No script errors anywhere in the log. It ended with the kit at T5 Malevolent +10 (the keystone
at T4), best threat 32, affix rolls still to raise.

## 1. The Overseer starved MY BUILD for about four hours (the main finding)

- Runs 47 to 97 (23:05 to 02:37) sat at threat 20 to 23. The 8-Ball's line read "every piece is in: next,
  ... a tier (◆3,200 ...); farming for it" and later "(◆12,000 ...)".
- Each run banked ◆50,000 to ◆80,000. The Overseer buys every four seconds and spent it down to THE HANDS
  KEEP (◆25,000, set at 23:05) before the next run; the feast took a little more. The hands went into nearly
  every run with ◆20,000 to ◆28,000, under keep plus the step's price, so they bought nothing and the 8-Ball
  flew for Sprinkles again.
- In those three and a half hours the Overseer spent ◆1,438,611. The hands made 16 tempers and tier steps.
  A ◆3,200 step (Meltdown Hazmat to T3) waited two hours.
- About ◆146,000 of the Overseer's spending went on stills and tanks for the three fuels the build does not
  use (Fryer Oil, Rendered Lard, Ion Gel).
- It ended when the Overseer ran out of things to buy: threat went 23 to 32 in the last two hours.
- Raising THE HANDS KEEP does not help: it is a floor both spenders respect, not money set aside for the
  hands. The hands need keep plus the price; the Overseer leaves exactly keep.
- This is the trade-off of the Pace Numbers survey (B1): saving for the next step shipped off in v0.9.91
  because in lab careers it froze the Smokehouse and finished builds later. In this real career, with the
  Smokehouse far cheaper relative to income (Spicy Level 7), the other side of it showed.

Options (none applied; they change the pace):

| | What | Effect |
|---|---|---|
| A | The hands spend first after each banking, the Overseer after | A step one haul can pay is never starved; costs the Smokehouse little. A step dearer than one haul still waits |
| B | A plus: the Overseer leaves the next step's price when a few runs pay for it (the v0.9.91 switch, `SAVE_NEXT_STEP`) | Nothing starves; the Smokehouse grows slower mid-career, as flown in v0.9.91 |
| C | The Overseer skips stills and tanks of fuels MY BUILD does not use until the build is finished | Frees about a tenth of its spending; goes with A or B |
| D | Leave it | As now |

Recommended: A and C, then fly careers before deciding on B.

## 2. Loading after 39 hours away froze for 2 minutes 18 seconds and paid ◆20.3 million

- On import the game caught up 39h07m of away time. The High-Five Machine high-fived 32,870 cats, each one
  logged and signalled: 19:16:16 to 19:18:34 with the window standing still.
- Those high fives paid ◆20,309,712 (8,159 of them paid Sprinkles) plus materials; the save had ◆44,235.
  The whole nine-hour career that followed earned ◆6.0 million.
- Two separate things: the freeze is a bug (a catch-up should not log and signal each high five); the size of
  the payout is a design question (there is no cap on time away for the machine).

## 3. Smaller things

- **The 8-Ball flew a run 62 seconds after the New Truck**, 12 seconds after the last Emporium purchase,
  before a build was chosen. It was abandoned after one second and the 8-Ball switched off by hand.
- **The career log counts an abandoned run as "died"** (4 died; 3 deaths in the log).
- **Leftovers in the career log**: the RUNS table's "parts 0/0" column and its note "kept/salvaged by the loot
  filter"; BY HOUR's "parts kept" and "salvaged" columns.
- **MILESTONES** lists old trucks' milestones with their old dates and play times, out of order (threat 40 at
  18h56m, then threat 21 at 25h37m), and nothing from this truck past what was already there.
- **Wording**: "tempered Tuned Smoulder Wick +1 +1" (the level twice); "improved in place: Mutated Reaction
  Chamber +4 to Mutated" (the new quality in the old name); "sales +-4,514,720 since last"; "kit eldritch, ,
  training 10"; the build's settings logged under the build's name ("Whatever from nothing for You: start = 5").
- **Reactor Rods early**: runs 26 to 43 (1h20m) were for 92 Reactor Rods at about five a run, with 17 bought
  one at a time for favor. That is v0.9.91's recipe working as set; noted as the first slow stretch.

## 4. What looked right

- No script errors, no crash. One freeze of 1.1 s in a run and eight frames of 360 to 700 ms in nine hours.
- 116 of 120 runs extracted; the Shoggoth left 86 times "losing to the crowd" and 29 times at a boss it could
  not beat. Three deaths, all at Glow Crater near threat 22.
- The score after the refit read two to three levels under what the runs reached (holds 20 against 20 to 23;
  29 against 30 to 32).
- The build went from nothing to T5 Malevolent +10 in about nine hours; the lab's careers took over twenty
  (this truck had 726 Berries of Emporium behind it).
