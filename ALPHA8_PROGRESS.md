# ALPHA8_PROGRESS

## Current checkpoint / task
Alpha 8.1 — portable Windows data and developer tools. The answer-tile collision
regression is fixed and validated; the existing Alpha 8 work is being checkpointed
before the next portability pass.

- Branch: `godot-development`
- Latest published baseline: `godot-alpha.7` (`7cd1b3c`)
- Worktree HEAD at this checkpoint: `07f716a`
- Safe commit: pending the first Alpha 8 checkpoint commit (this file is written
  in the same commit)
- Active task: finish portable-root injection, permission handling and explicit
  legacy import tests.

## Completed changes and evidence
- `meadow._set_hub_active` and `MeadowWorld.set_active` restore `ZapTarget`
  bodies to collision layer 2 instead of a guessed layer 1.
- `slice_smoke`: **0 failures**, including all three answer-tile visibility and
  targeting checks.
- `hub_lifecycle_smoke`: **0 failures**, including new checks that answer tiles
  keep layer 2 at home and after returning from every island.
- Full smoke suite (slice, movement, collision, voice library, narration,
  storage paths, hub lifecycle, narration lifecycle, developer console, opening,
  progression, adventure, quest, quest campaign): **0 failures**.
- Existing Alpha 8 work preserved: portable `StoragePaths`, save profiles,
  developer console, narration lifecycle log, quest wheel, audio migration,
  simplified rendering baseline and Star Tree clusters.

## Known defects / blockers
- `StoragePaths` has no test-root injection and silently falls back to `user://`
  when the portable `data/` directory is not writable. This violates the
  portable contract and needs a clear error/no-save path.
- `StoragePaths.prepare()` currently calls `migrate_legacy()` automatically.
  Legacy adoption must be explicit, not silent.
- Developer console lacks several required commands: trigger labels, inspect
  details, quest reset, audio replay, lighting defaults and report export.
- The ground still reads flat in some island captures; the cause of the
  turquoise stripes/ripples has not yet been isolated.
- Blender 4.3.2 segfaults headless. A bounded alternative-tooling attempt is
  still required before treating authored mesh production as blocked.
- No Windows or Android hardware run; no child or listening playtest.

## Next exact action
Add an explicit `StoragePaths.configure_test_root(root, profile)` and a
`StoragePaths.portable_error`/`ensure_writable()` result that `Meadow` surfaces
instead of silently using `user://`. Extend `storage_paths_smoke` with isolated
A/B roots, relocation, unrelated CWD, read-only root, separate normal/dev
settings, corrupt slots and an explicit legacy-import check. Then audit every
`user://` use in `godot/` and finish the developer-console command set.

## Focused tests / full-suite status
- Focused: `slice_smoke`, `hub_lifecycle_smoke` — pass.
- Full suite: 14 smoke scripts — pass at this checkpoint.
- Windows export: not rebuilt since the collision fix; rebuild at the Alpha 8
  gate, not after every edit.

## Human validation still needed
- Windows portable install beside the EXE, moved folder, shortcut with unrelated
  CWD, read-only folder and two independent installs.
- Developer console in an exported Windows preview: input focus, pause restore,
  teleport, collision/trigger overlays, inspect, audio history and quest reset.
- Actual child comprehension, listening pass and art judgement at 1280×720.
