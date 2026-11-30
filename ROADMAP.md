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

- **B-12 growth — counting in fives** (iteration 42, beta.24): The Crate Ferry.
  5/10/15 loads groups of five crates onto a raft; a full load lights the
  far-bank lanterns. Numbers reach fifteen; 575 clips, 161 tests, and both CI
  gates root-caused (smoke batching, Windows model cache).

## Done

- Iteration 43: four-chip HUD with bud pips; painter-drawn pad slab and market
  cards; garden posies and market stall merged (897/896/898 draw calls on three
  independent smoke runs); beta.28 published.
- Iteration 44: hub growth merged (worst local frame 806→674, CI 757/753/757 on
  one commit, 143/139 calls of margin); The Twenty Steps counts to twenty;
  spoken counting demonstration for every crossing; beta.31 published.

- Iteration 45: The Whispering Tide Pool at Pebblecount Cove, the third blending
  word and the first digraph (`fish`); 757/760 draw calls (143 under 900), 171
  tests, 593 clips; beta.33 published.

- Iteration 46: The Counting Cairn at Tallybrook Falls — Pip says a number,
  the child finds the stone with the number that comes next, fifteen to twenty;
  755/759 draw calls (145 under 900), 175 tests, 604 clips; beta.35 published
  (beta.34 never existed: its run stopped at the bundle-budget gate, which then
  moved to a measured 1,100 kB).

- Iteration 47: every animal picture pad painted by the game's own brush (eleven
  animals, a new `picture` glyph kind, no emoji font in any animal pad); teen
  numerals lose their counting dots; the Cairn moved onto flat ground with its
  six stones fanned around it. 754/758 draw calls (146 under 900), 181 tests,
  604 clips, bundle 1060.8 kB raw / 283.7 kB gzip; beta.36 published.

## Now — M4 mechanic families

1. **B-09 tail**: the animal half is painted (iteration 47). What remains are
   the non-animal icons — moon, sun, leaf, hat, sock, eyes — and the counting
   groups, plus the cairn stair's contrast at close range. The named next task
   in `HANDOFF.md`.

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
- **No human has listened to the 604 clips.** The Counting Cairn's lines and the
  number words fifteen–twenty are newest, then the tide pool lines and *fish*,
  the Twin Spouts lines, the Hollow Word Tree lines and *cat*, the phoneme
  clips, invented names, letter sounds.
- The boot-and-play CI gate was measuring the scenery batcher, not the game:
  the same build reports ~980 draw calls before batching and ~95 after. Run
  46276587262 attempt 1 failed on that timing and passed on re-run. The gate now
  waits for batching to settle and judges the median of 60 frames; five
  consecutive fresh boots passed (94–98 draw calls).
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
