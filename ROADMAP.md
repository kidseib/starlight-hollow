# Roadmap

Ordered by what most helps a five-to-seven-year-old play on their own. Milestones
and their acceptance criteria live in `PLAN.md`; item detail in
`docs/BACKLOG.md`. Updated at the end of every iteration.

## Done

- **M0 — Truth and tooling** (iteration 34, 29 Nov 2026): master plan, audit,
  engine and voice ADRs, standards, automated release pipeline, measured
  baselines.
- 0.1.0 → 0.1.5-beta.3: the seven places, 29 signs, six world gates, 13
  keepsakes, garden → arbor → moon phases, hub growth, workshop, market,
  Starberry quest, four input paths, calm motion, Lantern Hollow, batched
  scenery, Android build.
- **M1 save and lifecycle** (iteration 35): verified writes, save codes,
  Android pause/resume.
- **M1 voice pipeline** (iteration 36): Kokoro baked offline, clip player, CI bake.

## Now — M1 stability and device truth

1. **Android flicker** (B-06): reproduce with logcat on the reporting device,
   fix the cause, then replace the global 1.25 pixel ratio with device tiers.
2. **Physical pass**: one Android phone/tablet and one Windows PC through
   `docs/PLAYTEST.md`.

## Now — M2 voice coverage

3. ~~**Shipped voice library** (B-01, B-03)~~ — **done in 0.1.5-beta.9/10.**
   `scripts/voice-script.mjs` and `scripts/voice-extras.mjs` compile the whole
   spoken surface (476 lines, 45 families, four character voices) and
   `tests/voice-coverage.test.js` fails the build if any known line lacks a
   non-empty clip.
4. **Phoneme pack** (B-02): 44 recorded sounds and a CVC word bank. Not baked yet:
   phonemes must be recorded assets, not synthesised words. This is the next gap
   in "fully voiced".
5. **Fallback policy**: installed TTS survives only for a sentence the game has
   never said (today: nothing in normal play). Keep it as the safety net, and keep
   `KNOWN_GAPS` in `scripts/voice-script.mjs` honest.

## Next — M3 non-reading usability

6. Title as a guided demo (B-07).
7. HUD reduction (B-08) and pad art through the shape painter (B-09).
8. Spoken market (B-10).

## Later — M4 to M9

9. Four new activity families and curriculum breadth (`docs/CURRICULUM.md`).
10. World landmarks, vertical routes, creature behaviour and humour.
11. Pip helper-mode co-op, child profiles, grown-up dashboard, accessibility.
12. Art polish and audio mix.
13. Release readiness: signed Android build, store assets, full QA matrix.

## Known issues (honest, current)

- **No physical playtest of any build.** No child has been observed playing.
- The Windows beta is unsigned; SmartScreen warns on first launch.
- Every line in the compiled script ships as a baked clip; a device with no
  offline voice is silent only for a sentence the game has never said before
  (none in normal play). **No human has listened to the clips yet** — invented
  names, letter sounds and numbers need a listening pass.
- The Android APK is debug-signed and sideload-only.
- Controller support exists in code and has never been tested on hardware.
- The cloud browser used for automated checks is a virtualised desktop GPU; its
  frame rate is not evidence of phone performance.
- `docs/GAME_DESIGN.md` §9 still lists gaps from before the Android build; treat
  `PLAN.md` and this file as current (tracked as B-30).
