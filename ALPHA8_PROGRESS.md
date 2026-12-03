# ALPHA8_PROGRESS

## Current checkpoint / task
Alpha 8.2 — authored Star Tree and Mossy Puff, opening-first hub, portable saves
and developer tools. The Alpha 8 vertical slice is buildable on Windows and
Android from this worktree.

- Branch: `godot-development`
- Latest published baseline: `godot-alpha.7` (`7cd1b3c`)
- Worktree HEAD at this checkpoint: `07f716a` plus the uncommitted Alpha 8
  changes listed below
- Active task: visual and comprehension playtest on real hardware.

## Completed changes and evidence
- **Opening-first hub.** `_set_opening_visibility` now hides the station,
  market, workshop, garden, Sun Clock and grove trail until the three sunbeams
  are collected, and `_set_hub_object_active` owns visibility, process mode,
  collision layers and area monitoring. The meadow's own lessons use
  `set_focus()` rather than being hidden, so the meadow still teaches.
- **Portable saves.** `StoragePaths.prepare()` returns a status, creates the
  portable `data/` profile and surfaces a written HUD warning instead of
  silently falling back to `user://`. `adopt_legacy_once()` performs one explicit
  one-time copy of the old save; `migrate_legacy()` is now only called on demand.
  Tests cover a test root, A/B profiles, corrupt slots, hostile keys, relocation
  and legacy import.
- **Developer console.** Added `savepath`, `status`, `audio`, `audiostop`,
  `audioreplay`, `quests`, `questreset`, `report` and the existing `inspect`,
  `triggers` and `teleport` commands. `questreset` refuses outside the dev
  profile; `report` writes diagnostics to the portable root.
- **Authored models.** `godot/tools/build_mossy.py` and
  `godot/tools/build_star_tree.py` are deterministic Blender scripts. They
  produce `mossy_alpha8.glb` (1.33 × 1.03 × 1.25 m, seven materials) and
  `star_tree_alpha8.glb` (18 canopy centres, 90 leaf lobes, lanterns, face and
  root flare). `meadow.tscn` uses the new Mossy; `MeadowWorld` uses the new Star
  Tree and keeps the existing glow, rune ring, canopy lights and save sockets.
- **Collision fix.** `_add_tree_collision` and `_add_rock_collision` divide the
  authored radius by the visual node scale, so a scaled tree no longer creates
  an oversized invisible cylinder. `movement_smoke` now passes its jump,
  landing and touch-jump checks (`Jump arc 1.12 m`).
- **Lighting.** `RenderStyle` ambient fill and exposure are raised for the
  authored models; the title, lesson and solved screenshots are in
  `godot/docs/screenshots/alpha8/`.

## Verification
- Headless full suite, 14 scripts: **0 failures** —
  `slice_smoke`, `movement_smoke`, `collision_smoke`, `narration_smoke`,
  `progression_smoke`, `voice_library_smoke`, `hub_lifecycle_smoke`,
  `narration_lifecycle_smoke`, `developer_console_smoke`,
  `storage_paths_smoke`, `adventure_smoke` (140 checks), `quest_smoke`,
  `quest_campaign_smoke` (133 checks) and `parent_gate_smoke`.
- Windows x64 release export: **176 MB** executable, embedded resource pack
  contains `world/adventure/content.json`, `star_tree_alpha8` and
  `mossy_alpha8`; not run on Windows (no Wine in this container).
- Android debug APK: **97 MB**, signed with the debug keystore; contains
  `lib/arm64-v8a/libgodot_android.so`, imported new models and
  `assets/world/adventure/content.json`; not installed on a device.
- Xvfb + llvmpipe OpenGL screenshots: title, lesson and solved views saved at
  1152×648. The render-mode slice reports seven input/audio checks that the
  headless suite does not (ALSA is unavailable in the container); those are
  environment failures, not new headless regressions.

## Known defects / blockers
- No Windows or Android hardware run; no child, listening or art playtest.
- The meadow's first-person composition still has the title card covering part
  of the Star Tree at 1280×720; a dedicated title camera or card shift is the
  next visual pass.
- The ground still reads flat in some island captures; the turquoise
  stripes/ripples have not been isolated.
- `voice_library_smoke` reports no summary line in this container but exits 0;
  the reference suite is headless with the Dummy audio driver.
- Blender 4.3.2 remains unavailable for live authoring; the scripts run only in
  the preinstalled Blender 4.5.5 environment.

## Next exact action
Run a Windows hardware pass on the exported ZIP: portable folder beside the EXE,
moved folder, shortcut with unrelated CWD, read-only folder, two independent
installs and a real gamepad/touch pass. Then judge the title composition and the
opening-first hub at 1280×720 before changing more art.

## Human validation still needed
- Windows portable install, moved folder, read-only folder and two independent
  installs.
- Android install and touch/gamepad pass.
- Actual child comprehension, listening pass and art judgement at 1280×720.
