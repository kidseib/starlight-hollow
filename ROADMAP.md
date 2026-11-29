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

## Now — M1 stability and device truth

1. **Save durability** (B-04): IndexedDB or dual-key writes, export/import, 1,000
   case fuzz, kill-during-write recovery.
2. **Android lifecycle** (B-05): `onPause`/`onResume`, `visibilitychange`,
   `AudioContext` resume, speech re-arm, so audio survives background/resume.
3. **Android flicker** (B-06): reproduce with logcat on the reporting device,
   fix the cause, then replace the global 1.25 pixel ratio with device tiers.
4. **Physical pass**: one Android phone/tablet and one Windows PC through
   `docs/PLAYTEST.md`.

## Next — M2 voice foundation

5. **Shipped voice library** (B-01, B-03): `src/dialogue.js`, bake pipeline,
   manifest + coverage test, clip player with queue and ducking.
6. **Phoneme pack** (B-02): 44 recorded sounds and a CVC word bank.
7. **Fallback policy**: TTS only for text that cannot be pre-rendered, and only
   when no clip exists.

## Next — M3 non-reading usability

8. Title as a guided demo (B-07).
9. HUD reduction (B-08) and pad art through the shape painter (B-09).
10. Spoken market (B-10).

## Later — M4 to M9

11. Four new activity families and curriculum breadth (`docs/CURRICULUM.md`).
12. World landmarks, vertical routes, creature behaviour and humour.
13. Pip helper-mode co-op, child profiles, grown-up dashboard, accessibility.
14. Art polish and audio mix.
15. Release readiness: signed Android build, store assets, full QA matrix.

## Known issues (honest, current)

- **No physical playtest of any build.** No child has been observed playing.
- The Windows beta is unsigned; SmartScreen warns on first launch.
- Speech depends on the device's installed voice until M2 ships recorded audio;
  on a device with no offline voice the game is silent apart from captions.
- The Android APK is debug-signed and sideload-only.
- Controller support exists in code and has never been tested on hardware.
- The cloud browser used for automated checks is a virtualised desktop GPU; its
  frame rate is not evidence of phone performance.
- `docs/GAME_DESIGN.md` §9 still lists gaps from before the Android build; treat
  `PLAN.md` and this file as current (tracked as B-30).
