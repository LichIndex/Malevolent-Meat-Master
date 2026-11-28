# Design decisions: the Recipe Survey (v0.9.88)

Answered 23 November 2026. Sixteen questions, every answer the recommended option. All of it is in v0.9.88.

| | Question | Answer | In v0.9.88 |
|---|---|---|---|
| A1 | The first boss | Bosses stay from threat 5, each with its trophy | As built |
| A2 | Toxic with Flashpoint | Toxic works on a flash kill; Flashpoint's text says what does nothing with it | As built |
| A3 | Grease Fire's own bonuses | The splash goes off on a flash kill too | Built. Flown: no gain, no loss (six seeds, its two Flashpoint builds: -0.13 and +0.03) |
| B1 | The names | Build with these | As built (`RecipeDB`) |
| B2 | Who asks for what | As in the table | As built |
| B3 | Hellmouth's home | The Neon Strip | As built |
| B4 | Depth gives more | Two from threat 30, three from 40 | As built |
| B5 | Black Ichor | About one a deep run (1 boss in 4; in 2 from 30; always from 40) | As built |
| C1 | Which way to level the places | Health places come up to the others, Armor a little | Built and flown (below) |
| C2 | The crew | All of it as proposed | Built (below) |
| D1 | Feeding Frenzy | Ship as measured, +2.9 | As built |
| D2 | Backfire | 5 seconds' worth | As built |
| D3 | Cracked Open | Leave it | Left |
| D4 | Bandolier Thermite's new kit | Put it in the Showroom | In, as Bandolier Lance |
| D5 | Lane blueprints | Every lane known from the start | Built, old saves too |
| D6 | A mutation is chosen | A choice, as built | As built |

With the answers came one instruction in chat: "Change the cats drops so they can drop materials for the new
recipes, use your discretion for how much and what each of them drop, we can tune later."

## C1, flown

Health places 24% / 14% / 13% a level (they were 20 / 12 / 10). Armor 12 / 29 / 11 (12 / 28 / 10).

- Finished kits, six seeds: Health builds 38.3 to 36.8 (-1.5). Armor builds 38.2 to 37.7 (-0.4).
- By theme now: Armor 37.7, Shield 37.7, Balanced 37.2, Health 36.8.
- I had predicted about six levels for a finished Health kit, from the pools' growth. It is 1.5: walls stop
  finished kits, not pools.
- **Unfinished kits lose more.** Bare T5 kits (no mutations, two seeds) at Health places: 3.4 levels less on
  average, from none to 5. Bare T5 by theme now: Balanced 34.4, Armor 34.3, Shield 33.9, Health 32.3.
- A starter kit holds about threat 3 at Sewer Delta (it held 4), one short of the Swamp Napalm still
  blueprint's threat 4. A T2 line and nozzle reach it.

## C2 and the cats, as built

- **A trip:** each hour out, 1 of the place's material and 3 mutant materials of the kinds that live there.
  Twice that from threat 30. No parts. No trophies or Black Ichor.
- **Hired coats:** Blue twice the place's material. Crimson +50% mutant materials. Cyclops +25% meat and
  mutant materials. Cinder the place's trophy, about one every four hours out (I wrote "one trip in four"
  in the survey; by the hour it cannot be farmed with short trips). Scrounger +50% of both.
- **How deep:** 3 threat levels a level of Crew Training, 34 at the top (2 and 24). Brave +3 (+2).
- **Strays** (my discretion; one line of a coat's table is drawn by weight):

| Coat | Its table now |
|---|---|
| Persian | Sprinkles 70, meat boost 15, Drudge Knuckle 15 |
| Tabby | Scrap Metal 55, Platehide Scute 30, Sprinkles 15 |
| Moss | Chemicals 55, Leaker Gland 30, an ingredient 15 |
| Six-eyed | Mutant Bits 55, Creeper Sinew 30, Scrap Metal 15 |
| Sphynx | an ingredient 55, a rare ingredient 25, Behemoth Tusk 20 (half the amount) |
| Siamese | a rare ingredient 45, favor 30, the place's material 25 |
| Blue | favor x2 40, the place's material x2 35, a rare ingredient x2 25 |
| Crimson | the place's material x3 60, exotic material x2 40 |
| Veined | Chemicals x4 50, a MATERIAL boost 50 |
| Cyclops | a MATERIAL boost 60, exotic material 40 |
| Spirit | exotic material x2 60, the place's trophy 40 |
| Cinder | your pick: 5 of the place's trophy, exotic material, or 1 Black Ichor |

  - "The place" is the one set on the Map.
  - Amounts: a mutant material about 2 + best threat / 10. A place's material 1 + best threat / 30. A trophy
    1 + best threat / 60. Half again for a high five of your own, ten times for a golden cat, as with every gift.
  - A MATERIAL boost (it was a SALVAGE boost): 2 more of the place's material on the next run brought home.
