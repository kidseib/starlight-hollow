# Roadmap

Ordered by what most helps a five-to-seven-year-old play on their own. Milestones
and their acceptance criteria live in `PLAN.md`; item detail in
`docs/BACKLOG.md`. Updated at the end of every iteration.

## Done

- **M0 — Truth and tooling** (iteration 34): master plan, audit, engine and voice
  ADRs, standards, automated release pipeline, measured baselines.
- 0.1.0 → 0.1.5-beta.3: the seven places, 29 signs, six world gates, 13
  keepsakes, garden → arbor → moon phases, hub growth, workshop, market,
  Starberry quest, four input paths, calm motion, Lantern Hollow, batched
  scenery, Android build.
- **M1 save and lifecycle** (iteration 35): verified writes, save codes,
  Android pause/resume.
- **M1 voice pipeline** (iteration 36): Kokoro baked offline, clip player, CI bake.
- **M2 voice coverage** (iteration 37, beta.14): 476 lines / 45 families compiled
  and baked, verified inside both shipped packages; coverage test fails the build
  on a missing, stale or empty line.
- **M2 phoneme pack + B-11 blending** (iteration 38, beta.15): the 44-sound pack,
  a ten-word CVC bank, and the Sound Arch — a build-it gate where a child hears
  `/sss/ /uh/ /nnn/`, zaps the sound stones in order and fills the arch, which
  then lifts a sky shelf. 535 clips shipped and verified in the APK and inside
  the Windows asar; 144 tests.

## Now — M4 mechanic families

1. **B-12 number crossing**: stones that rise as a child counts and places
   groups; the number counterpart of the Sound Arch, using the same `sequence`
   machinery and spoken steps.
2. **More blending gates** (content, not engine): the pack and bank already
   cover `cat map dog pig hen bug net ram fox`; each new arch adds lines and
   clips through the same pipeline.
3. **B-02 growth**: extend beyond 44 sounds / three-sound words once the
   listening pass confirms the first pack.

## Now — M1 stability and device truth

4. **Android flicker** (B-06): reproduce with logcat on the reporting device,
   fix the cause, then replace the global 1.25 pixel ratio with device tiers.
5. **Physical pass**: one Android phone/tablet and one Windows PC through
   `docs/PLAYTEST.md`, including a listening pass that starts with the 43
   phoneme clips.

## Next — M3 non-reading usability

6. Title as a guided demo (B-07).
7. HUD reduction (B-08) and pad art through the shape painter (B-09).
8. Spoken market (B-10).

## Later — M5 to M9

9. Rhythm clap (B-13), air-trace letters (B-14), sun clock (B-15), market maths
   (B-16), measure bridge (B-17).
10. Curriculum breadth (B-18): sets 4–7, sight words, bonds to 20, place value.
11. World landmarks, vertical routes, creature behaviour and humour.
12. Pip helper-mode co-op, child profiles, grown-up dashboard, accessibility.
13. Art polish and audio mix; release readiness (signed build, store assets, QA).

## Known issues (honest, current)

- **No physical playtest of any build.** No child has been observed playing.
- **No human has listened to the 535 clips**, and the 43 phoneme clips are the
  riskiest audio in the game: invented names (Pip, Momo, Starberry, Leafwhisk),
  the grove letter sounds and the number stations all need an ear pass. The
  pipeline proves clips exist and decode, not that they sound right.
- Only one blending gate exists (word `sun`); the pack is complete but most of it
  is not yet used by a gate.
- `v0.1.5-beta.11`'s Windows package shipped with no clips (Windows path bug in
  the bake, hidden by `continue-on-error`). Fixed in beta.14 and now gated; do
  not hand out beta.11 for Windows. The release is left in place pending the
  user's decision.
- The Windows beta is unsigned; SmartScreen warns on first launch.
- The Android APK is debug-signed and sideload-only.
- Controller support exists in code and has never been tested on hardware.
- The cloud browser used for automated checks is a virtualised desktop GPU; its
  frame rate is not evidence of phone performance.
- `docs/GAME_DESIGN.md` §9 still lists gaps from before the Android build; treat
  `PLAN.md` and this file as current (tracked as B-30).
