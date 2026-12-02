# Starlight Hollow — Alpha 2 progress

Updated: 2026-12-02
Branch: `godot-development`
Checkpoint: Milestone 2 working tree on top of `fb98fc5`
Base release: `8d382e8` / tag `godot-alpha.1`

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
