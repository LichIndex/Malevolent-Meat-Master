# Godot build v0.9.87: radiance cascades, and the score on six seeds

Released 22 November 2026. F8 of the Issues Survey (the fire's light by radiance cascades proper), plus a second fit of the score after the balance measuring showed how much of a build's figure was the draw. Nothing is rebalanced.

## Radiance cascades (LIVE ULTRA)

- **The light is kept in four cascades.** Cascade 0: a probe every 4 pixels, 4 directions, rays 6 pixels long. Each one above: a quarter of the probes, four times the directions, rays four times longer (16 directions to 30 pixels, 64 to 126, 256 to 510). Each is about 640 x 360 texels. Worked out top down; a ray that gets through its own stretch takes what lies beyond from the cascade above (the four directions that fan out from its own, read between the probes round it).
- **On the screen:** the light reaches 510 pixels (was 240) and fades smoothly; it is worked out every 4 pixels (was 8); there is no grain and no smoothing pass; a mutant's shadow is soft-edged and as long as the light; a mutant is lit like the ground it stands on (was a darker spot).
- **Brightness against the old light:** a little lower at the flame (0.71 against 0.84 of full), level at 100 pixels, about twice at 200, and present past 240 where the old light was nothing.
- **Checked against a plain march** (`tools/fire/rc_check.py`): 256 rays from every fourth probe through the same scene by the same rules. Off by 6.5% (rms), correlation 0.9990, 108% of the march's light. With half again as many steps a ray: 4.4% and 104%.
- **Cost:** the scene and cascades 0 and 1 every frame; cascades 2 and 3 every other frame, turn about; none after three seconds with nothing burning. On a software renderer LIVE ULTRA took 255 ms a frame against 220 with the old light (195 with no far light): the cascades cost about two and a half times what the twelve rays did. **Not measured on a real graphics chip. Not judged in motion.**
- `FireSim.RC = 0` is v0.9.84's light, untouched. Needs `FireSim.SHADOW` on.

Where: `shaders/fire/fire_rc_scene.gdshader`, `fire_rc_cascade.gdshader`, `fire_rc_final.gdshader`; `FireSim._build_cascades`, `rc_reach`, `RC`, `RC_PX`, `RC_CASCADES`, `RC_T0`, `RC_STEPS`, `RC_GAIN`, `RC_FADE`, `RC_EVERY_FROM`, `RC_IDLE_AFTER`. The probe (`dev/fire_cone_probe`) takes `rc=`, `rcc=`, `rcgain=`, `rcfade=`, `rct0=`, `rcevery=`, `rcdump=`.

## The score, fitted again on six seeds

- A seed fixes which mutators land when and which mutant each boss is, for every build alike. v0.9.86's fit had two.
- On six seeds the first boss had from 366 thousand to 81 million pools, and the same finished kit stops over 5.5 levels from its lowest seed to its highest on average.
- **Correction:** v0.9.86's notes named Bandolier Napalm among the four weakest (29.9). On six seeds it holds 34.9. The bottom three on six seeds are Bandolier Thermite (29.0), Boiler Room Hooch (29.9) and Nutcracker Thermite (30.1).
- **The fit:** 2,880 flights. One flight of a finished Showroom build is off by 2.8 levels; a build's six-seed mean by 1.7; a build left out, 3.7. The game's own number for eight exported kits: off by 1.4 on average, 3.1 at worst.
- The guide's measured tables are six-seed figures: keystones Gatling Drum +3.7, Flashpoint +2.9, Can Opener +2.5, Fever Grip +1.7, Double Distill +0.9, Feeding Frenzy +0.2, Reaction Chamber -0.1; Jelly Sieve +16.4; Bandolier's five pieces +4.7 (read +1.5 on two seeds).
- Tool: `tools/balance/score0986.py more` (the four more seeds), then `fit` and `export`.

## Lab knobs and the balance tool

- `Balance.BOSS_EVEN` and `Balance.MUTATOR_MAX`: for measuring only, off in the game, tested to be off.
- `tools/balance/bal0987.py`: the ten open balance items measured with lab overrides. The report is `claude/balance-report-v0987.md`; the questions are in the Balance Survey.

## Checks

- `tests/v0987_test` (31 checks): what is built for the cascades and how they are laid out, the switches, the two lab knobs. `tests/v0983_test` now checks the old light behind `FireSim.RC = 0`.
- The suite's 126 tests pass. Deep unattended run: 30 game minutes, 22 runs, deepest threat 39, no frame of a second or more (slowest 0.6 s). It runs without a screen, so the fire's cost is not in it.
- The cascades were looked at as stills from the fire probe on a software renderer (the light alone, and the whole frame).

## Open

- The Balance Survey (`survey/balance0987`) and the Loot Overhaul Survey (`survey/loot0986`) are waiting for answers.
- After any balance change the score must be fitted again.
