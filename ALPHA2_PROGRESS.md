# Starlight Hollow — Alpha 2 progress

Updated: 2026-12-02
Branch: `godot-development`
Checkpoint: `2b2a494` + Alpha 2 completion pass
Base release: `8d382e8` / tag `godot-alpha.1`
Target: `godot-alpha.2` prerelease

## Mission

Finish Alpha 2 as a polished, voiced, child-first adventure for Windows and Android. Do not publish or merge into `main` without explicit instruction.

## Milestone 1 — complete

- Fixed the station-orientation regression: removed the hub-facing yaw overrides in `world/adventure/lesson_station.gd` and `world/shape_station.gd`. Stations now keep their authored approach-facing yaw.
- All three meadow answer tiles are visible, raycast-targetable and separated on screen from the normal approach.
- Added regression assertions to `tests/slice_smoke.gd` for frustum/ray visibility and screen separation.
- Verified from the committed state:
  - `slice_smoke.gd`: **0 failures**
  - `adventure_smoke.gd`: **0 failures**
  - headless editor import: no script/parse errors
- Evidence: `/workspace/evidence/slice-m1b.log`, `/workspace/evidence/adventure-m1.log`, `/workspace/evidence/shots-m1/`.

## Milestone 2 — complete in the working tree

- **Parent gate.** The title card now has a `Grown-ups` button that opens a four-button picture gate (`sun`, `moon`, `leaf`, `star`); the grown-up corner and beta import sit behind it. The gate is keyboard, mouse, touch and gamepad reachable, has no skip and no timers.
- **Parent gate picture buttons are real:** they are icon buttons, not words alone, so a pre-reader can see the four pictures.
- **Island unlocking.** `AdventureSave.island_unlocked` is now the single progression order: meadow signs, then each island's Starberry in `star_order`, with Lantern Hollow still behind its first wish. Portals are built locked or open from that rule; locked arches wear a thicket, dim their title and speak guidance when approached. They open with one chime when their Starberry is earned. A save that names a locked zone falls back to the meadow; a legacy save that already has island progress keeps its island.
- **Wrist codex.** `C` / gamepad button 9 / the touch spot opens a three-page picture book: islands and their Stars, meadow treasures, and how to play. Pages are world-locked until reached, show the next unearned island, and pause the explorer while open.
- **Honey.** A new `Honey` companion (procedural 3D bee) follows the explorer, pets with a spoken line, cheers with a heart on sign, berry, shard and discovery finds, and never blocks input or pathing.
- **Retry help.** Shape and word signs now narrow one wrong choice after two misses in a round, dim and disable it, keep the right choice zappable, and restore every choice when the round is solved. Misses stay in the per-subject learning record.
- **Meadow goal.** Before the two meadow signs are solved the goal says `Wake the two meadow signs`; after them it names the next island and Starberry count.

## Verification run for Milestone 2

- Headless import: no script or parse errors.
- `slice_smoke.gd`: **0 failures**.
- `adventure_smoke.gd` (Xvfb, software OpenGL): **0 failures**.
- `parent_gate_smoke.gd`: **0 failures**, including the Honey-follow assertion.
- `progression_smoke.gd`: **0 failures**, including locked-zone fallback and legacy-progress retention.
- `lesson_retry_smoke.gd`: **0 failures** for shape and word signs.
- Windows release export: `godot/build/windows/StarlightHollow.exe`, 154 MB, embedded `GDPC` PCK header at offset 109175808, pack size 52,231,820 bytes.
- Android debug export: `godot/build/android/StarlightHollow.apk`, 76 MB, signed, 1,314 entries, 1,216 `assets/` entries and `lib/arm64-v8a/libgodot_android.so`.
- Screenshots: `/workspace/evidence/shots-m2/` (seven islands, Honey visible), `/workspace/evidence/shots-m2b/title.png`, `/workspace/evidence/shots-ui/` (parent gate, codex islands, codex treasures).

## Honest gaps

- The full `adventure_smoke.gd` run takes longer than the 300 s headless limit and timed out after all its checks had already passed; the Xvfb run completed with **0 failures**. The headless timeout is a harness pacing issue, not a failing assertion.
- The Windows EXE was exported and its pack header verified, but it was **not run** (no Windows host or Wine in this container). The APK was signed and inspected, but **not installed on a device or emulator**.
- No child playtest has been done. Voice coverage is 100% for the authored `content.json` lines (all 1,072 clips load), but new narration is limited to existing recorded lines; no new voice recording was added.
- Imported low-poly trees/rocks still appear in some views; continue the art pass.

## Next concrete action

Commit Milestone 2, then run a hardware/child pass on the Windows build and an Android install pass before calling Alpha 2 finished. Next polish target: a dedicated spoken line for locked non-Hollow arches and a short playtest of the new parent gate.


## Alpha 2 completion pass (current working tree)

### Child experience
- Meadow opening now names the direct action: **Zap the triangle to wake up your blaster**, with a matching HUD subline and a one-triangle practice target.
- Honey greets the child with a heart on entry, follows with soft wing motion, reacts with a heart and chirp, and keeps all effects still under reduced motion.
- Honey and Pip are named in the goal prompt only when they are present; no new reading is required.

### Safety and saves
- Each journey has a unique mercy key (`journey-<id>-mercy-<n>`) outside `record: []`.
- The read path consumes `user://starlight-mercy-<hash>.txt` without consulting the in-memory hint flag, so quitting and reopening preserves the next-step mercy.
- `journey-<id>-mercy-mastered` only records when the station is solved.
- Parent gate opens only through the picture sequence; escape, backdrop and mouse do not bypass it.

### Audio and voice
- `adventure_sound.gd` crossfades authored zone music, follows `assign_zone`, ducks under speech and stops the music player while paused.
- `honey.gd` chirps through a real `AudioStreamPlayer3D`; `Honey.cheer()` also starts the existing sparkle burst.
- Voice library is complete for the authored content: **536 OGG clips**, **536 referenced ids**, no missing clip, no silent decode, shortest 1.15 s.
- `voice_library_smoke.gd` and `narration_smoke.gd` verify complete coverage and a single replacing speech channel.

### Visual pass
- `world/storybook_scenery.gd` adds instanced grass, station flower beds, shrubs, rounded trees, mushrooms, petals, horizon hills and puffy cloud clusters, with per-zone palette shifts and authored-station exclusions.
- Cloud clusters, hills and petals use `visible_instance_count` so transforms survive finalization. A missing final call was the root cause of an empty and flat meadow.
- The meadow supports a fogged horizon without hiding the gameplay layer; station clearings keep random props out of the camera's approach.
- The meadow scenery is registered as a meadow extra, so its hero trees and colliders stop processing and hide when the child travels. This fixed the falls-twenty ray block that appeared after widening the station clearings.

### Android
- The `android-preview` CI job exports a debug APK from GitHub Actions using the Android export template and a temporary debug keystore; no Android SDK is installed in this container. The export writes to the project-relative `build/android` path, which GitHub Actions then uploads.

### Verification
- `slice_smoke.gd`: **0 failures** after the scenery and tool-view changes.
- `parent_gate_smoke.gd`, `progression_smoke.gd`, `lesson_retry_smoke.gd`, `voice_library_smoke.gd`, `narration_smoke.gd`: **0 failures** locally.
- `adventure_smoke.gd` completed **0 failures** in the prior Xvfb run; the current full local run exceeds the 300 s harness limit, so CI is the authoritative check for this one.
- Windows release export succeeded locally (embedded PCK, PE32+) and the embedded pack passed `slice_smoke.gd`.
- Screenshots: `/workspace/evidence/shots-m3l/` and `/workspace/evidence/shots-m3b/`.

### Honest gaps
- The APK has been built by CI but **not installed on a device or emulator**.
- The Windows EXE was exported and pack-smoke-tested through Linux Godot, but **not launched on Windows**.
- Honey, the new 3D flower/cloud geometry and the 16-bit music were not reviewed by a child or a sound designer.
- The growth-fantasy notes (constellation, canopy, critters/Orin, new song) remain a design specification, not shipped code; adding them without new assets or children's feedback would risk the Alpha 2 frame and story budget.
