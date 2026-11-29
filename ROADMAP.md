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
- **M2 voice foundation, part one** (iterations 36–37, 0.1.5-beta.9–10): the clip
  player, the compiled 400-line script, four character voices and the coverage
  gate. Every spoken line is a bundled clip.

## Now — M1 stability and device truth

1. **Save durability** (B-04): done in beta.6 — verified writes, repair, save
   codes. Remaining: a real kill-during-write test on a device.
2. **Android lifecycle** (B-05): done in beta.6 — pause/flush on hide, audio and
   speech re-armed on show. Remaining: confirm on a phone.
3. **Android flicker** (B-06): reproduce with logcat on the reporting device,
   fix the cause, then replace the global 1.25 pixel ratio with device tiers.
4. **Physical pass**: one Android phone/tablet and one Windows PC through
   `docs/PLAYTEST.md`.

## Next — M2 voice, part two

5. ~~**Shipped voice library** (B-01, B-03)~~ — **done in 0.1.5-beta.9/10.**
   `scripts/voice-script.mjs` compiles the whole spoken surface (400 lines, 44
   families, four character voices) and `tests/voice-coverage.test.js` fails the
   build if any known line lacks a non-empty clip.
6. **Phoneme pack** (B-02): 44 recorded sounds and a CVC word bank. Not baked yet:
   phonemes must be recorded assets, not synthesised words. This is the next gap
   in "fully voiced".
7. **Fallback policy**: installed TTS survives only for a sentence the game has
   never said (today: nothing in normal play). Keep it as the safety net, and keep
   `KNOWN_GAPS` in `scripts/voice-script.mjs` honest.
8. **Listening pass** (needs a person): one pass over all 400 clips, listing every
   mispronounced word. Fixing a line is one text edit and one re-bake.

## Next — M3 non-reading usability

9. Title as a guided demo (B-07).
10. HUD reduction (B-08) and pad art through the shape painter (B-09).
11. Spoken market (B-10).

## Later — M4 to M9

12. Four new activity families and curriculum breadth (`docs/CURRICULUM.md`).
13. World landmarks, vertical routes, creature behaviour and humour.
14. Pip helper-mode co-op, child profiles, grown-up dashboard, accessibility.
15. Art polish and audio mix.
16. Release readiness: signed Android build, store assets, full QA matrix.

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
