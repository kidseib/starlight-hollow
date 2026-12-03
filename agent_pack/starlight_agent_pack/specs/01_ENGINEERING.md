# Engineering implementation playbook
This is implementation guidance, not pre-tested drop-in code. Inspect current project before selecting interfaces. Keep GDScript and existing APIs where possible. Do not add a framework when a small service solves the problem.

## Portable storage contract
Godot docs: https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html and https://docs.godotengine.org/en/stable/classes/class_os.html. Default `user://` is shared per project, not per EXE. For exported Windows only, resolve `OS.get_executable_path().get_base_dir().path_join("data")`; do not change current directory as a substitute. For editor/headless tests accept an injected temporary root; for Android and other platforms preserve standard `user://` behavior. Use absolute normalized paths and create directories before loading. Use `DirAccess.make_dir_recursive_absolute` and check error; test actual write permissions. Do not use editor binary directory for editor runs. Avoid auto fallback. A read-only installation should prompt to move to a writable folder, or an explicit temporary no-save session. Windows shortcuts should behave exactly as direct launch.

Proposed `StoragePaths` (autoload/service or equivalent): initialize before AdventureSave, settings, dev console, audio, UI. `root`, `save_base(profile)`, `settings_path(profile)`, `log_path()`, `screenshot_path()`, `cache_path()`, `legacy_candidates()`, `ensure_writable()`. Reject path traversal and unknown profiles, sanitize import filenames; avoid user-controlled absolute paths except deliberate import/export file picker. `profile=normal|dev` names distinct. `-- --dev` user argument or local opt-in config for debug mode. Optional isolated test root only explicit in tests. Do not globally assume changing a ProjectSettings value after startup relocates `user://` or engine logs. If necessary configure engine file logging off for portable preview, provide application logs; use launcher command-line log path only if necessary and tested. Audit any custom engine caches; note OS shader cache/crash artifacts that cannot be guaranteed portable. `res://` remains immutable inside PCK. Do not confuse Godot editor self-contained mode with exported game portability.

Suggested layout:
```
StarlightHollow.exe
 data/
   saves/normal/...two-slot files...
   saves/dev/...two-slot files...
   settings/normal.cfg
   settings/dev.cfg
   logs/session-...log
   screenshots/
   cache/
```
Preserve actual `_slot_path` naming/schema and use existing `AdventureSave` validator/atomic writes, not a second writer. Migrate old version 1 saves with existing sanitization, not by trusting arbitrary JSON. Import explicit file/folder chooser, bounded size and fields, copy to staging, validate revisions/schema, preview summary, backup destination, transactional replacement only on confirm. Never alter source legacy directory. Reset progress archives old saves and clears both slots so recovery cannot resurrect old campaign. New Game confirmation if existing progress. Save errors visible to grown-up, no false success. Include settings in portability audit, but import progress/settings separately and only with permission.

### Portable tests
A/B separate roots: write progress to A; B has default new campaign + settings. Move A to C; verify same data. Launch from unrelated CWD. Launch fresh D beside different alpha binary; no global import. Legacy import explicit; corrupt latest slot restores previous valid slot; both invalid shows recovery options without losing files. Unwritable root: fail clearly, no shared save. Dev commands modify dev profile only. Test same-directory upgrade preserves old schema. Linux CI tests injected root; real Windows user verifies actual EXE behavior. Do not claim native runtime if CI only inspected PE/PCK.

## Developer console and tools
Consider LimboConsole (MIT) before implementing parser/UI from scratch; inspect version, license, API, runtime export inclusion. Or implement typed local command registry with name, args, description, mutating flag and handler. No arbitrary GDScript eval, shell execution, network listener or file commands outside approved local roots. Console UI is a CanvasLayer, pause-safe, processes while game paused, keyboard focus; release mouse when open, restore prior capture/pause when closed. Consume backtick and console input before gameplay, suppress camera/movement/interaction until close. Developer-mode opt-in, no child-facing menu shortcut in normal mode. Include debug shortcut file or instructions in release notes; engine `--` separator for user arguments if needed.

| Command (suggested syntax) | Required behavior |
|---|---|
| help / help NAME | Explain commands, arguments, current mode and defaults |
| status / position / savepath | Build/tag, zone, XYZ, camera yaw/pitch, state, active profile/root |
| teleport ZONE [spawn] | Resolve valid zone from catalog, use normal load/unload path, safe spawn. Reject invalid IDs. |
| unlockall / story EVENT | Dev-only progression changes using validated game APIs, not raw JSON edits |
| noclip on/off / fly on/off / respawn | Restore original player masks, velocity and safe position when exiting; no normal save changes |
| collision on/off | Display actual collision shapes/layers and identify overlaps; include static bodies and intentional boundaries |
| triggers on/off | Display active Area3D and interaction target volumes with source labels; distinguish inactive/active |
| inspect | Raycast targeted collider, node path, script, owner, transforms, visibility, layers/mask, shape, active state, zone and associated narration |
| quest list/status/reset ID | Use dev-only quest state APIs; reset reward/progress coherently, no duplicate reward exploitation in normal game |
| reload / newgame | Clear transient state, reload scene; newgame only dev profile by default |
| audio debug / history / stop / replay | Display playing/queued source ID, reason and cue; stop/clear reliably; optional replay of last valid cue |
| lighting preset / shadows off/on | Runtime inspection; defaults restored and don't accidentally persist to normal settings |
| fps / stats | FPS, frame time, physics/process, draw calls/objects if available; report unsupported monitors honestly |
| screenshot / report | Write local diagnostic files, no upload by default |

Provide clickable debug panel for common tasks: zone dropdown, teleport, safe respawn, collision/trigger toggle, inspect result, quest selector, audio log, performance, fresh dev save, screenshot/report. Keyboard history and tab autocomplete useful but secondary to actual diagnostic quality. `SceneTree.debug_collisions_hint` alone may not produce all needed runtime overlays in release exports; verify in preview, build explicit mesh/wire overlays or use compatible optional Debug Draw 3D if practical. Do not require native addon if it complicates cross-platform exports. Keep overlay out of default camera. Label distinct layers (world solids, interaction rays, triggers, invisible boundary, inactive collider anomaly). Capture ray origin, direction, hit point and normal, and player overlapping collider. Report local paths only; no token/env dumps, account details or upload without permission.

## Lifecycle audit
Inspect `meadow.gd`, `island_runtime.gd`, `island_quest.gd`, station scripts, `opening_quest.gd`, `meadow_world.gd`, `RenderStyle`, existing save/audio/interaction systems. Search `.visible`, `hide()`, `.queue_free()`, `collision_layer`, `collision_mask`, `disabled`, `monitoring`, `monitorable`, `set_deferred`, `narrated`, `connect`, `user://` and dynamically created nodes. Identify each logical object's visual root, static bodies, interaction targets, Area3D triggers, timers, animations, signal connections and audio. Maintain an explicit active state and original collision masks. Set physics changes deferred when required by physics callback. Disable appropriate shape/layer/monitoring, input targeting and timers on deactivation; don't blindly disable intended world boundaries or all processing on essential nodes. On reactivation restore correct initial mask, not a guessed magic value. On removal disconnect or let safe ownership free connections, cancel pending async callbacks and queue speech by source token. Validate island travel removes old runtime subtree and transient data without losing persistent progress.

Audit hidden hub components first: legacy Meadow ground, Pip, optional garden/market/workshop/sun-clock and stations, hidden trails, tree reward stages, off-island colliders and duplicated scenery. These are suspects, not proven causes. Use inspector reports from real playtest. If blocked by invisible collider, collect exact pos, camera and ray, node and active flags; fix ownership, then reproduce original route. Make manual walking tour of spawn, paths, bridge, pond edge, tree, stations, portals, quest destinations and safe exit. Walk and jump using player input, not teleport-only checks. Include collisions on visible substantial objects; leave small decorative plants non-solid intentionally.

## Audio lifecycle
One narration owner/channel; each entry carries cue ID, caption, source zone/object ID, reason, priority, enqueue time and generation token. Queue only from valid active source. For same repeatable target debounce; explicit replay allowed. When zone or quest stage changes, cancel stale pending entries by source, prevent old signal callbacks using generation token or valid weak ref. Decide deliberately whether current story line completes or fades out on zone exit; don't cut important lines arbitrarily. Stop/flush on reset/newgame/teleport; music/ambience switch without double playback. Record debug event statuses `queued`, `playing`, `completed`, `cancelled`, `rejected` and reason. Missing audio falls back to matching caption and optional spoken substitute only if valid. Check voice asset text and current art meaning, not just file exists. Don't trigger stale praise from retired signs. Test rapid travel, same interaction repeated, hidden quest stage, completed quest reload, pause/resume and reduced motion. Ensure `audio stop` does not corrupt quest progression. Duck music during speech; use music/ambience/SFX/voice buses and sensible controls.

## Performance and maintenance
Existing project has large meadow/runtime scripts. Extract small cohesive helpers only when a change would otherwise compound complexity; no wholesale rewrite or engine switch. Avoid per-frame full scene scans; register debug sources when active, use on-demand stats and overlays. Use pooled/instanced foliage where useful, shared materials and appropriately sized textures. Preserve shader/render compatibility. Baseline frame timing with profiler on target real Windows system when possible; cloud software GL is visual/functional test, not hardware benchmark. Avoid claiming device FPS. Record p95 frame time and slow areas; investigate spikes before optimizing everything.
