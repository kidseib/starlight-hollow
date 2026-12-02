# Starlight Hollow — Alpha 2 progress

Updated: 2026-12-01
Branch: `godot-development`
Checkpoint: `c667128` (Milestone 1)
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

## Earlier Alpha 2 work retained

- Camera-facing station details, market jars, workshop hooks and shelf labels.
- `world/storybook_scenery.gd` deterministic grass, flowers, shrubs, rocks, mushrooms, rounded trees and fireflies.
- Grounded trail lanterns and Puff character details.
- Windows/Android export path already proven in evaluation; builds must be regenerated after gameplay changes.

## Known issues / next

- Milestone 2 not started: parent gate, island unlocking, wrist codex, Honey companion, progression polish.
- Imported low-poly trees/rocks still appear in some views; continue art pass.
- No fresh Windows/Android build after Milestone 1 yet.
- Voice/accessibility audit not started.
- Extreme side angles can still hide a tile behind a nearer tile; normal approach and targeting are covered by the new smoke assertions.

## Next concrete action

Implement Milestone 2: parent gate and island unlocking, save migration, wrist codex, Honey companion, then run both smoke suites and capture screenshots before committing.

## Checks to rerun after each change

```bash
/workspace/tools/Godot_v4.7.2-stable_linux.x86_64 --headless --path godot --editor --quit
LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s '-screen 0 1280x720x24' /workspace/tools/Godot_v4.7.2-stable_linux.x86_64 --path godot --audio-driver Dummy --resolution 1280x720 --script res://tests/slice_smoke.gd
LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s '-screen 0 1280x720x24' /workspace/tools/Godot_v4.7.2-stable_linux.x86_64 --path godot --audio-driver Dummy --resolution 1280x720 --script res://tests/adventure_smoke.gd
```
