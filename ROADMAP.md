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
- **M2 voice coverage** (iteration 37, beta.14): the whole spoken surface compiled
  and baked, verified inside both shipped packages.
- **M2 phoneme pack + B-11 blending** (iteration 38, beta.15): the 44-sound pack,
  a ten-word CVC bank, and the Sound Arch. 535 clips.
- **B-12 number crossing** (iteration 39, beta.20): The Counting Steps. 552 clips.
- **B-02 growth — second blending gate** (iteration 40, beta.21): The Hollow Word
  Tree in the words wood; three panes light one letter at a time as a child
  rebuilds *cat*, and the door opens onto a lit hollow. 558 clips.
- **B-12 growth — skip counting by twos** (iteration 41, beta.22): The Twin
  Spouts; 2/4/6/8/10 opens five water jets, and a lantern boat sails into the
  pool. 564 clips, 156 tests.

## Now — M4 mechanic families

1. **B-12 growth: a group-of-five crossing** in the falls, reusing the crossing
   mechanism with a `step: 5` field (5, 10, 15).
2. **B-08/B-09**: HUD reduction and pad art through the shape painter, so the
   screen reads as a place rather than a dashboard.
3. **A third blending word** once the two stations have been heard by a human.

## Now — M1 stability and device truth

4. **Android flicker** (B-06): reproduce with logcat on the reporting device,
   fix the cause, then replace the global 1.25 pixel ratio with device tiers.
5. **Physical pass**: one Android phone/tablet and one Windows PC through
   `docs/PLAYTEST.md`, including a listening pass that starts with the Twin
   Spouts lines, the cat gate, the 11 number words and the 43 phoneme clips.

## Next — M3 non-reading usability

6. Title as a guided demo (B-07).
7. Spoken market (B-10).

## Later — M5 to M9

8. Rhythm clap (B-13), air-trace letters (B-14), sun clock (B-15), market maths
   (B-16), measure bridge (B-17).
9. Curriculum breadth (B-18): sets 4–7, sight words, bonds to 20, place value.
10. World landmarks, vertical routes, creature behaviour and humour.
11. Pip helper-mode co-op, child profiles, grown-up dashboard, accessibility.
12. Art polish and audio mix; release readiness (signed build, store assets, QA).

## Known issues (honest, current)

- **No physical playtest of any build.** No child has been observed playing.
- **No human has listened to the 564 clips.** The Twin Spouts lines are newest,
  then the Hollow Word Tree lines and *cat*, the number words, phoneme clips,
  invented names, letter sounds.
- The boot-and-play CI gate failed once (run 46276587262 attempt 1) and passed
  unchanged on re-run. Watch for a pattern.
- Three build-it stations and one counting crossing exist; each family is ready
  for more.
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
