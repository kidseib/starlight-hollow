# Starlight Hollow — Alpha 5 progress

Updated: 2026-12-01
Branch: `godot-development`
Current published prerelease: `godot-alpha.4`
Next target: `godot-alpha.5`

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

The native Godot branch is at Alpha 4 quality: a cohesive opening, voiced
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

The voice library test reports 566 files, 560 referenced ids, 0 missing.

## Verification already run

- `slice_smoke.gd`: 20 pass, 0 failures.
- `adventure_smoke.gd`: 138 pass, 0 failures, including the return-lantern
  checks and save/reload.
- `cinematic_smoke.gd`: 9 pass under Xvfb.
- `voice_library_smoke.gd`: 5 pass; 566 clips.
- `facing`, `lesson_retry`, `music`, `narration`, `opening`, `parent_gate`,
  `progression`: 0 failures each.
- Windows export: native `.exe` with embedded `GDPC` pack and `project.binary`.
- Android: existing CI `android-preview` job green; downloaded APK verified as
  arm64 with `libgodot_android.so`.
- Screenshot tour: seven 1280×720 PNGs under `/workspace/evidence/alpha5/`.

The full adventure smoke is slow headless; CI uses `--fixed-fps 60`. A local
run needs a generous timeout (about ten minutes).

## Next milestones, in order

1. **Movement, camera and tool feel.** Reduce input latency, improve camera
   recovery after turns, make the Leafwhisk and blaster feel magical on every
   input, and add tests for the feel-critical values.
2. **Comprehensive collisions.** Every authored tree, rock, station, gate,
   lantern, water edge and island boundary needs a real collider. Add a test
   that walks each island and checks the player cannot leave the playable area.
3. **Story and ending.** Connect the five island chapters into one spoken arc,
   make the Star Tree ending a real scene, and keep the return-lantern postgame
   meaningful. Ensure every line has a shipped clip.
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
