# Starlight Hollow — Alpha 2 progress

Updated: 2026-12-01 21:50 UTC
Branch: `godot-development` (the working tree was briefly switched to local `alpha2-openhands`; no second-agent file edits found, only that checkout in reflog)
Base: `8d382e8` / tag `godot-alpha.1`

## Mission

Continue the Alpha 2 handoff: finish visual polish, educational progression and gameplay, then verify native Windows and Android builds and leave a source handoff. Do not push or publish until explicitly instructed.

## Completed and verified in this session

- Screenshot harness: `/tmp/alpha2_shots.gd`, output under `/workspace/evidence/`.
- Baseline and after captures: `alpha2-before/`, `alpha2-p0/`, `alpha2-p0e/` (and intermediate runs).
- Sign/tile readability: answer tiles and the central sign now face the camera individually; station yaw is fixed toward the hub at spawn. Whole-station yaw was tried and reverted because it moved zap targets during the automated test.
- `world/adventure/lesson_station.gd`: per-target `_face()`, `center_target`, hub-facing station yaw, answer-tile layout retained.
- `world/shape_station.gd`: per-pad and signpost `_face()`, `pad_nodes`, hub-facing station yaw.
- `world/adventure/moon_market.gd`: jars and tray face the camera.
- `world/adventure/tree_workshop.gd`: hooks face the camera; shelf and lanterns are ground-snapped; shelf label uses `FaceCamera` and a board.
- `world/face_camera.gd`: reusable camera-facing helper.
- `world/storybook_scenery.gd`: new deterministic scenery layer — soft instanced grass, flowers, shrubs, rocks, mushrooms, rounded trees with collision, fireflies; hides the imported flat scatter meshes that caused spikes/floaters.
- Puffs: added eyes/cheeks/mouth/feet/tuft and a keep-out cylinder in `island_runtime.gd`; friends face the player with a stable yaw formula.
- Trail lanterns: ground raycast plus stone footing in `meadow.gd`.
- Tests: `slice_smoke.gd` 0 failures; `adventure_smoke.gd` 0 failures (log: `/workspace/evidence/adventure-smoke-p0g.log`).
- Parse check: headless editor import has no script/parse errors.

## Known issues / honest limits

- The extreme 65-degree side screenshot (`03-sign-oblique`) still hides two answer tiles behind the nearest tile. Front and normal approach views show all three. A dynamic off-axis station turn was tried and reverted because it broke `words-animals` in the smoke suite by moving zap targets.
- The imported low-poly tree/rock meshes remain in some views; the new scenery layer adds rounded replacements but does not delete every original.
- No Windows/Android build has been produced in this session yet.
- No audio/voice generation or verification has been run in this session.

## Next concrete action

Capture a fresh post-cleanup screenshot set, then start the parent gate: gate the meadow arches to the five islands plus tree, with spoken locked-arch lines, HUD progress, and save migration tests. After that: zero-copy wrist codex and Honey companion.

## Checks to rerun after each change

```bash
/workspace/tools/Godot_v4.7.2-stable_linux.x86_64 --headless --path godot --editor --quit
LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s '-screen 0 1280x720x24' /workspace/tools/Godot_v4.7.2-stable_linux.x86_64 --path godot --audio-driver Dummy --resolution 1280x720 --script res://tests/slice_smoke.gd
LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s '-screen 0 1280x720x24' /workspace/tools/Godot_v4.7.2-stable_linux.x86_64 --path godot --audio-driver Dummy --resolution 1280x720 --script res://tests/adventure_smoke.gd
```
