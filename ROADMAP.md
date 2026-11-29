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
  then lifts a sky shelf. 535 clips shipped and verified in both packages.
- **B-12 number crossing** (iteration 39, beta.20): The Counting Steps at
  Tallybrook Falls. Only the next number is accepted, each count raises a real
  stone that can be walked on, every count is spoken, and the station
  demonstrates the count after the instruction. 11 baked number words; 552 clips
  shipped and verified in the APK and inside the Windows asar; 149 tests.

## Now — M4 mechanic families

1. **B-02 growth: a second blending gate** (word `cat`) from the existing pack and
   bank; give it its own mechanism rather than a copied arch.
2. **More number gates**: skip counting by twos, a group-of-five crossing, and a
   count-then-choose gate that reuses `numbers.js`.
3. **B-08/B-09**: HUD reduction and pad art through the shape painter, so the
   screen reads as a place rather than a dashboard.

## Now — M1 stability and device truth

4. **Android flicker** (B-06): reproduce with logcat on the reporting device,
   fix the cause, then replace the global 1.25 pixel ratio with device tiers.
5. **Physical pass**: one Android phone/tablet and one Windows PC through
   `docs/PLAYTEST.md`, including a listening pass that starts with the 11 number
   words and the 43 phoneme clips.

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
- **No human has listened to the 552 clips.** Number words are the newest and
  unverified ("three" and "zero" first), then the phoneme clips, then the
  invented names (Pip, Momo, Starberry, Leafwhisk) and letter sounds.
- One blending gate and one counting gate exist; both packs are ready for more.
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
