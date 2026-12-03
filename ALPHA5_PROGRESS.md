# Starlight Hollow — Alpha 5 progress

Updated: 2026-12-01
Branch: `godot-development`
Current published prerelease: `godot-alpha.6`
Next target: `godot-alpha.7`

This file is the resume point. Read it before changing the game. It supersedes
the obsolete cloud-capability evaluation. The mandate is full-game production,
not another vertical slice.

## Standing instructions

- Build the complete game. Do not spend a session only on vegetation,
  landmarks or screenshots.
- Every child-facing objective must be spoken, pictured or demonstrated. Text
  mirrors speech; it never carries the objective alone.
- No failure, timers, loss, ads, accounts, purchases or network during play.
- Keyboard, mouse, touch and gamepad all reach every core action.
- Keep old saves loading and keep `src/engine/save.js` / `AdventureSave` as the
  only save writers.
- Commit and push each validated milestone. Never force-push or merge to
  `main`. Never weaken or skip a regression test.
- Use the existing version-aware Windows/Android release pipeline. CI is the
  Android SDK solution; do not re-investigate a local Android SDK.
- Publish only after substantial, validated playable improvements.

## Current state

The native Godot branch is at Alpha 6 quality: a cohesive opening, voiced
storybook islands, 27 island signs, five Starberries, a postgame return loop,
Windows and Android preview builds, and a broad smoke suite.

### Landmark and story pass completed

- Every non-meadow island now builds a distinct landmark from data:
  `book`, `wheel`, `spire`, `stage`, `lighthouse`, and `moon`.
- The landmark sits at `at: [0, 0, 14]` in each island's content and is scaled
  and oriented for the island spawn view.
- The authored GLB scatter basis was corrected for the imported
  `-90° X` quaternion and `100×` scale. Tree instances now render at a sane
  size.
- Lesson and puzzle clearings were widened to 7.5 m so trees and bushes do not
  occlude station sightlines.
- Chapter titles and spoken `story.intro` / `story.outro` lines were added to
  each island's content. They save in `progress.story` with sanitised ids.
- A return lantern appears on every non-meadow island after the ending. Lighting
  it saves in `progress.return_lights`; the meadow HUD counts lit lanterns.
  Lighting all five triggers the festival lines and permanent festival lights.
- Lantern narration is queued through the meadow's single speech channel, not
  fired twice.

### Movement, tools and feedback

- Jump and landing events now drive distinct sounds and a stronger landing dip.
- The Leafwhisk swings on a zap and emits a small suction-mote burst; the burst
  stops under reduced motion.
- Every `ZapTarget` emits a one-shot spark burst unless reduced motion is on.
- Ambient beds were added per island and duck under speech alongside the music.
- The pond bridge deck and edge rocks now have colliders.

### New shipped voice lines

The working tree adds 15 authored `.ogg` clips (with `.import` metadata):

`story-{grove,falls,peaks,words,cove}-{arrive,complete}`,
`story-lantern`, `story-lantern-progress`, `story-festival`,
`story-festival-thanks`, `story-tree-finale`.

The voice library test reports 571 files, 566 referenced ids, 0 missing after the Alpha 6 landmark lines.

## Verification already run

- `slice_smoke.gd`: 20 pass, 0 failures.
- `movement_smoke.gd`: 12 pass, 0 failures; walk speed, stop, jump arc,
  touch jump hold, camera clamps, tool switch and reduced-motion suction.
- `collision_smoke.gd`: 103 pass, 0 failures; pond rim, scenery solids, curios,
  landmark and sign bases, hidden gates, island boundaries and the return
  lantern across all five islands.
- `adventure_smoke.gd`: 140 pass, 0 failures, including the next-chapter
  teaser, return-lantern checks, the Star Tree ending bloom and save/reload.
- `cinematic_smoke.gd`: 9 pass under Xvfb.
- `voice_library_smoke.gd`: 5 pass; 571 clips.
- `facing`, `lesson_retry`, `music`, `narration`, `opening`, `parent_gate`,
  `progression`: 0 failures each.
- Windows export: native 187.7 MB `.exe`, PE32+, embedded `GDPC` pack at
  45,867,547 and `project.binary` at 90,041,398.
- Android: existing CI `android-preview` job green; downloaded APK verified as
  arm64 with `libgodot_android.so`.
- Screenshot tour: eight 1280×720 PNGs under `/workspace/evidence/alpha5/`,
  including `ending-tree.png`. The Alpha 6 tour keeps the HUD visible and
  captures the ending after the island shots; new images are in
  `/workspace/evidence/alpha6/`.

The full adventure smoke is slow headless; CI uses `--fixed-fps 60`. A local
run needs a generous timeout (about ten minutes).

## Published

`godot-alpha.5` was published on 3 December 2026 from commit `9fbc07e`. The
release carries the Windows ZIP, the Android arm64 APK, eight 1280×720
screenshots (including `ending-tree` and `postgame-lantern`), asset credits and
`SHA256SUMS.txt`; the release job re-downloaded and verified them.

## Alpha 6 published

- Each island landmark is now a zappable wonder with a new recorded line
  (`landmark-grove`, `landmark-falls`, `landmark-peaks`, `landmark-words`,
  `landmark-cove`). A 4.6 m target sits over the landmark; the line repeats no
  sooner than eight seconds. The line uses the existing single speech channel.
- Island ambient light, exposure, contrast, saturation, glow and sun energy were
  tuned down slightly. Sunbeam Meadow keeps its warmer values.
- The screenshot tour now enters play before capture, keeps the HUD and captures
  the ending after the island shots. It is evidence, not a gameplay change.
- `movement_smoke.gd` adds a ground-level meadow walk that must stay on the floor.
- `collision_smoke.gd` adds a landmark target check per island and a real zap that
  must emit `landmark-grove`.
- Voice library now has 571 clips; 566 are referenced, 0 missing.
- `godot-alpha.6` published on 3 December 2026 from commit `3e968b4`; workflow
  run `47008075249` passed prepare, windows-preview, android-preview and
  adventure-alpha-release. Assets: Windows x64 ZIP, Android arm64 APK,
  eight screenshots, checksums and credits.

## Next milestones, in order

1. **Movement, camera and tool feel.** Started: floor snapping, touch jump hold,
   pitch clamps and a movement smoke test are in. Next is camera recovery after
   turns and richer Leafwhisk/blaster feedback.
2. **Comprehensive collisions.** The pond edge, moon landmark and return lantern
   are solid, every curio is solid, and `collision_smoke.gd` audits every island.
   Next is a ground-level walk-through and a final Windows/Android release pass.
3. **Story and ending.** Started: the Star Tree now blooms with five island
   lights and speaks `story-tree-finale`. Next is one continuous spoken arc
   through the five chapters.
4. **Characters and animation.** Give Mossy, Honey and the island friends
   readable idle/turn/react/greet motion. All animation must stop or soften
   under reduced motion.
5. **Distinct island adventures and rewards.** Give each island one unique
   interaction that is not a reskinned sign, plus a discoverable secret and a
   reward that changes the world rather than only the counter.
6. **Continuous music and sound design.** Layer island music, transition between
   islands, duck under speech and give every meaningful event one sound.
7. **Alpha 5 release.** Run the full suite, update `CHANGELOG.md`,
   `HANDOFF.md`, `ROADMAP.md` and `godot/VERSION`, then publish through
   `.github/workflows/godot-playtest.yml` only after the playable improvements
   are validated.

## Known gaps

- No hardware or child playtest has been run for Alpha 5.
- Android release signing and store packaging remain outside this pass.
- Character animation is still procedural; authored rigs would need Blender.
- The adventure smoke suite is long; keep CI's fixed-fps path.
- The working tree at the start of Alpha 5 carried uncommitted landmark work;
  this file and the first Alpha 5 commit preserve it.
