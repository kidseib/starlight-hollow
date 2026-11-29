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
- **M2 voice coverage** (iteration 37, released as 0.1.5-beta.14): the whole
  spoken surface is compiled and baked — 476 lines / 45 families, 2,177 s of
  Ogg Opus, 6,013 kB — and both shipped packages were opened after publishing to
  confirm 476 clips inside each, 76 of them call-site lines that previously fell
  back to the device voice. The coverage test fails the build on a missing,
  stale or empty line; the Windows job refuses to pack a package without clips.

## Now — M4 first mechanic: blending (B-11)

1. **Phoneme clips (B-02)** — 44 isolated letter sounds and a CVC word bank,
   registered like any other line. Accuracy before art: a wrong phoneme teaches
   a wrong sound, and blending cannot be built on letter names.
2. **B-11 sound painting** — hear `/m/ /a/ /p/`, place the three sounds in order,
   watch the painted arch light as the word forms; wrong order wobbles the paint
   and Pip replays the sounds. No reading required, replayable on demand.
3. **Proof** — unit tests for the sound→tile mapping and gate state, a
   prerelease through the pipeline, and the clips confirmed in the shipped APK
   and Windows package.

## Now — M1 stability and device truth

4. **Android flicker** (B-06): reproduce with logcat on the reporting device,
   fix the cause, then replace the global 1.25 pixel ratio with device tiers.
5. **Physical pass**: one Android phone/tablet and one Windows PC through
   `docs/PLAYTEST.md`, including a listening pass on the 476 clips.

## Next — M3 non-reading usability

6. Title as a guided demo (B-07).
7. HUD reduction (B-08) and pad art through the shape painter (B-09).
8. Spoken market (B-10).

## Later — M5 to M9

9. Further activity families and curriculum breadth (`docs/CURRICULUM.md`).
10. World landmarks, vertical routes, creature behaviour and humour.
11. Pip helper-mode co-op, child profiles, grown-up dashboard, accessibility.
12. Art polish and audio mix.
13. Release readiness: signed Android build, store assets, full QA matrix.

## Known issues (honest, current)

- **No physical playtest of any build.** No child has been observed playing.
- **No human has listened to the 476 clips.** Invented names (Pip, Momo,
  Starberry, Leafwhisk), the letter sounds in the grove and the number stations
  need an ear pass; the pipeline proves the clips exist and decode, not that they
  sound right.
- `v0.1.5-beta.11`'s Windows package shipped with no clips at all (Windows path
  bug in the bake, hidden by `continue-on-error`). Fixed in beta.14, and the job
  now hard-fails on an empty `dist/voice`; do not hand out beta.11 for Windows.
- The Windows beta is unsigned; SmartScreen warns on first launch.
- The Android APK is debug-signed and sideload-only.
- Controller support exists in code and has never been tested on hardware.
- The cloud browser used for automated checks is a virtualised desktop GPU; its
  frame rate is not evidence of phone performance.
- `docs/GAME_DESIGN.md` §9 still lists gaps from before the Android build; treat
  `PLAN.md` and this file as current (tracked as B-30).
