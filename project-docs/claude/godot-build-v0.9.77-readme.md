# Malevolent Meat Master v0.9.77: armor first

Released 2026-11-17. Source: the user's call that the 8-Ball should buy armor first, and the v0.9.76 logs (mmm_2026-11-17_07-05-32, career_2026-11-17_10-11-23).

Your call (the 8-Ball should buy armor first), and three hours of v0.9.76 logs: a new truck, then 48 runs on the 8-Ball.

- **The 8-Ball buys armor before anything else.** Before a run it buys the next armor up from the best you own as soon as you can pay for it over THE HANDS KEEP, and puts on the best armor you own. A step at a time: Bottlecap Poncho 180, Hubcap Vest 420, Tire-Rubber Plate 950, Fridge-Door Cuirass 2,200.
  - While the 8-Ball is on and there is armor left to buy, the next one's price is held back from the Overseer and from the 8-Ball's own crafting. The 8-BALL tab says what it is waiting for.
  - In the logs: after the new truck the pig flew 45 runs in Bare Bristles and died in 14 of them. The log shows 441 Sprinkles on hand 48 minutes in (a poncho, or a vest) and 552 at 1h07; they were spent on other things. The armor was bought by hand at the three-hour mark.
  - Not held back: a cash step on the 8-Ball's own list (that is your instruction) and what you buy yourself.
- **An order out for deep parts no longer holds the truck for a build that cannot get there.** Since v0.9.74 an order that asks for Malevolent parts keeps the truck until threat 25 (they drop past 21). It did so whatever the build: the logged pig, forced home around threat 10 every time, died five runs running at threat 11 with the truck set for 25, and the Shoggoth's careful runs after a death were overridden too. Now the truck waits for 25 only with a build that was not last forced home short of 21 and has no death to be careful about there.
- **A new build starts no deeper than the last one lasted.** v0.9.76 started a build the Shoggoth had not flown at the sheet's estimate. That runs low for a finished build but not for a young one, and every part crafted between runs makes a new build: the logged runs went threat 4, 9, 4, 9, and two of the starts at the dial's top died inside 95 seconds. A build with no mark now starts at the estimate or three minutes under the last build's mark there, whichever is lower.

### How v0.9.76's start rule did in the logs

- 48 runs after the new truck: 33 out, 14 died, 1 abandoned. No script errors, no hitches (worst frames are the run's first).
- With a mark, runs started six under it and lasted 3 to 5 minutes, as meant (median of all runs 3m27s; under v0.9.74 it was 51 s).
- 12 of the 14 deaths were not the start's doing: no armor, and the truck held for threat 25 (above). The other 2 are the starts at the dial's top.
- Not measured: how much armor is worth in the lab. The fix follows your call and the 14 deaths.
- Tests: `tests/v0977_test` (25 checks).

## Still open

- A pig with no armor is called home at 5 HP, which is 7.5 s of steady biting against a 30 s truck. Armor first makes the case rare; the hurt call itself is unchanged.
- The lab has not measured what each armor step is worth, and has not flown builds with a mutation on every slot.
- SCRAP SHOWN takes keystones by design; the player's keystone report waits on his full log.
