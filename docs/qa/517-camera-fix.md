# Piece 517 — D1: the child's camera stays current after Play from the title

Date: 21 December 2026, UTC clock. Branch `godot-development`, start HEAD = origin
`f52823a` (516, 11.83 build record). Code commit `095d916`. No export, no build stamp:
the Desktop folders are untouched and Desktop 11.82 still has D1 until 11.84.

## Right now, in one screen

- **Cause (proven by probe and code):** `meadow.gd` `_enter()` starts the cold open on
  the title only when `not progress.opening_ready()`. With a save that has three
  sunbeams, the cold open is skipped, so the **title camera** made current by
  `intro_cinematic.gd` `title_shot()` (line 86) is still the current camera when
  `_begin_play()` calls `_warm_hidden_views()`. That function saved
  `previous_camera := get_viewport().get_camera_3d()` (line ~665) — the title camera —
  and set it current again at the end (line ~1090) instead of the child's camera. The
  child's camera never became current: the picture stayed on the wide title shot, the
  child walked unseen off the title camera and mouse look turned an unseen camera.
- **Not Grove-specific:** the 514 record said a Meadow relaunch was normal; that was
  because the 15:31 and 15:40 relaunches had 1 of 3 and 2 of 3 sunbeams, so they played
  the cold open again (`cinematic.play()` → `finish()` set the title camera
  `current=false`, and the warm-up then saved the child's camera). With an opening-ready
  save the probe fails the same way in **Meadow**, Grove, Peaks and Cove (table below).
  This corrects the "specific to Grove" note in `docs/qa/514-playtest-11.82.md`.
- **Pause path:** `_pause()` only sets the child inactive and shows the card; "Keep
  exploring" emits `entered` → `_enter()` → `_begin_play()`, which (because `entered`
  is already true and the warm-up has run) only calls `explorer.set_active(true)`. It
  never touches the camera, so it cannot repair a wrong camera. Before the fix the probe
  shows `RESUME ... active_cam=title`; after the fix `RESUME ... active_cam=child`.
- **Fix (small):** `intro_cinematic.release_title_camera()` sets the title camera
  `current = false`; `_warm_hidden_views()` calls it when the cinematic exists and is not
  playing, then makes `explorer.camera.current = true` before it saves `previous_camera`.
  The warm-up now saves and restores the child's camera in every Play path. No warm-up
  work, timing or perf number was changed.
- **Proof:** new windowed probe `godot/tools/qa/qa_517_camera.gd` — before the fix 18 of
  36 checks failed in each of the four lands (shown camera = title, camera moved 0.00 m
  while the child walked 6.87 m, look turned the child's yaw 0.408 rad but the shown
  view 0.000 rad); after the fix 36 of 36 checks pass in each of the four lands.
- **Suite:** full suite on `095d916` (tree clean), finished 18:52:49 UTC: `SUITE PASSED`, entries=98, pass-lines=4624, fail-lines=0, exit=0. A second full run was started on the final commit after this record was committed; its result is in the final reply.

## 1. Paths checked for a non-child camera

| Where | What it does | Verdict |
| --- | --- | --- |
| `godot/player/explorer.tscn` line 24 | the child's `Camera3D` has `current = true` at scene load | the child camera is the designed default |
| `godot/world/intro_cinematic.gd` `setup()` → `title_shot()` (line 86) | `camera.make_current()` on the title camera | title camera is current before Play |
| `intro_cinematic.gd` `play()` (line 115) | `camera.make_current()` for the cold open | only when the cold open plays |
| `intro_cinematic.gd` `finish()` (line 176) | `camera.current = false` and `finished.emit()` → `_begin_play()` | cold open path hands over with no title camera current |
| `meadow.gd` `_warm_hidden_views()` (line ~665, ~1090–1092) | saves `get_viewport().get_camera_3d()` and restores it after the warm-up; `warm_camera.current = true/false` in between | **the fault:** saves the title camera when Play skipped the cold open |
| `meadow.gd` `_pause()` / `_enter()` / `_begin_play()` | pause sets the child inactive; "Keep exploring" → `_enter()` → `_begin_play()` → `set_active(true)`; no camera assignment | cannot leave or repair a camera; `set_active()` only sets mouse mode and body visibility |
| `godot/world/first_draw_warm.gd` line 79 | `warm_camera.current = true` | only runs with `STARLIGHT_QA_FIRST_DRAW_WARM=1` (QA switch, not play) |
| `godot/world/adventure/island_runtime.gd` line 706 | `camera.current = true` | a `Camera3D` inside a `SubViewport` for the Words far warm, not the main viewport |
| `meadow.gd` `_enter()` lines 560–570 | cold open starts only when `not progress.opening_ready()` | why a save with three sunbeams reaches the warm-up with the title camera current |

No other `Camera3D.current`, `make_current()` or viewport camera override exists in
`godot/player`, `godot/ui` or non-QA `godot/world` (grep over `.gd`).

## 2. The fix (`095d916`)

`godot/world/intro_cinematic.gd`, new method before `play()`:

```gdscript
## 517: puts the title camera down when Play starts without the cold open, so it
## cannot be the camera the warm-up restores at the handoff to control.
func release_title_camera() -> void:
	if is_instance_valid(camera):
		camera.current = false
```

`godot/world/meadow.gd`, in `_warm_hidden_views()` just before
`var previous_camera := get_viewport().get_camera_3d()`:

```gdscript
	if is_instance_valid(cinematic) and not cinematic.playing:
		cinematic.release_title_camera()
	if is_instance_valid(explorer) and is_instance_valid(explorer.camera):
		explorer.camera.current = true
	var previous_camera := get_viewport().get_camera_3d()
```

Why this shape:

- On the skipped-cold-open path the title camera is taken down and the child camera is
  made current before `previous_camera` is read, so the existing restore at the end
  (`previous_camera.current = true`) restores the child's camera.
- On the cold-open path `finish()` has already set the title camera
  `current = false`; `release_title_camera()` is a harmless repeat and the explicit
  `explorer.camera.current = true` is the camera the old restore already chose. The intro
  cinematic itself, its camera and its title/title-card behaviour are not changed.
- The swap happens in the same frame the opaque warm-up veil is added and before the
  first rendered frame, so no title-to-world flash frame is introduced.
- The pause card and "Keep exploring" are not touched.

## 3. Probe — `godot/tools/qa/qa_517_camera.gd`

Extends `tools/qa/qa_base.gd`, run windowed through
`qa.ps1 -Scenario tools/qa/qa_517_camera.gd` (D3D12, 1280x720 on the real GPU, AMD
Radeon Graphics). Per run:

- `STARLIGHT_QA_SAVE_BASE` points to a fresh scratch folder under
  `build/qa/517/run-<before|after>-<land>/save` (never the real `user://` data); the
  probe copies the fixture to `<base>-0.json` before the game boots.
- Fixture: the save from the 514 walk (all three sunbeams in `discoveries`, so
  `opening_ready()` is true), with `zone` set to the tested land and
  `lantern_ways = ["peaks","cove","grove"]` so each land loads and stays loaded.
  Fixtures are in `build/qa/517/fixtures/` (gitignored).
- It reads the title camera, clicks the real Play button, waits until `entered` and the
  warm-up are done, then checks:
  - the game loaded in the requested land and `opening_ready()` is true (cold open
    skipped), the title camera is current before Play and the cold open is not playing;
  - after Play the viewport's active camera (`get_viewport().get_camera_3d()`) is
    `explorer.camera`, `explorer.camera.current` is true, the title camera is not current,
    the child is active;
  - a look input (`InputEventMouseMotion` `relative=(±140/…,0)` through
    `Input.parse_input_event`, standard QA route; `Input.mouse_mode` was `CAPTURED`, 2)
    turns the child's yaw and the shown camera's forward vector;
  - `W` held 1.0 s then 0.6 s moves the child, the shown camera moves with it and stays
    at chase distance (< 9 m);
  - Escape opens the pause card, Enter on "Keep exploring" closes it, the child is back
    in control and the shown camera is still the child's; look and walk are repeated
    after the pause.
- One screenshot is saved per run from the same viewport:
  `godot/build/qa/517-after-<land>/p517-<land>-after-play.png` (before-fix shots in
  `godot/build/qa/517-before-*/`; downscaled copies in `build/qa/517/previews/`).
- Probe has 36 checks per run and the completion guard; a SCRIPT ERROR fails the run.

### Before the fix (code at `f52823a` / start HEAD)

Every land: `FAIL qa_517_camera (exit=1, 18 failure(s))`, 36 checks.

| Land | Active camera after Play | Child walk (1.0 s) | Camera move | Look yaw delta / shown-view delta | Pause → resume active camera |
| --- | --- | --- | --- | --- | --- |
| meadow | title | (0,-0.75,30.00) → (2.74,-1.01,23.70), 6.87 m | 0.00 m | 0.4082 rad / **0.0000 rad** | title |
| grove | title | (0,-0.08,32.00) → (2.74,-0.08,25.70), 6.87 m | 0.00 m | 0.4082 rad / **0.0000 rad** | title |
| peaks | title | (0,-0.97,32.00) → (2.74,-0.95,25.70), 6.87 m | 0.00 m | 0.4082 rad / **0.0000 rad** | title |
| cove | title | (0,1.05,32.00) → (2.70,1.03,25.80), 6.76 m | 0.00 m | 0.4082 rad / **0.0000 rad** | title |

The before-fix screenshots show the wide title shot with the child already walked off
it (`before-*.png`): `active_cam=title`, `child_active=true`, `warmup_running=false`.

### After the fix (code at `095d916`)

Every land: `SCENARIOS PASSED`, `QA qa_517_camera: 36 check(s), 0 failure(s)`, 9–12 s.

| Land | Active camera after Play | Child walk (1.0 s) | Camera move | Look yaw delta / shown-view delta | Pause → resume active camera | Checks |
| --- | --- | --- | --- | --- | --- | --- |
| meadow | child | (0,-0.75,30.00) → (2.74,-1.01,23.70), 6.87 m | 6.87 m (gap 5.22 m) | 0.4082 / 0.4066 rad | child | 36 / 0 |
| grove | child | (0,-0.08,32.00) → (2.74,-0.08,25.70), 6.87 m | 6.87 m (gap 5.22 m) | 0.4082 / 0.4066 rad | child | 36 / 0 |
| peaks | child | (0,-0.97,32.00) → (2.70,-0.95,25.80), 6.76 m | 6.76 m (gap 5.22 m) | 0.4082 / 0.4066 rad | child | 36 / 0 |
| cove | child | (0,1.05,32.00) → (2.74,1.03,25.70), 6.87 m | 6.87 m (gap 5.22 m) | 0.4082 / 0.4066 rad | child | 36 / 0 |

Second walk leg and post-resume look/walk also passed in all four lands (for example
grove post-resume walk 3.93 m, camera 3.01 m, gap 5.09 m; meadow 4.16 m child and camera
4.16 m, gap 5.22 m). The after-fix screenshots (`after-*.png`) show the child from
behind in third person in each land: Meadow hub, Letterleaf Grove, Pattern Peaks, and
Pebblecount Cove.

### Focused checks before the suite

| Check | Result |
| --- | --- |
| `tests/opening_smoke.gd` (headless, after the fix) | `Opening smoke: 0 failure(s)`, exit 0 |
| `tools/qa/qa_494_loading_splash.gd` (windowed, title/splash/warm-up path, after the fix) | `QA qa_494_loading_splash: 23 check(s), 0 failure(s), 10 s`, `ok` |

## 4. Full suite

Command, from the repo root: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/517-suite`
(output `godot/build/qa/517-suite/`; console `build/qa/517/suite1-console.log`).

Suite run 1 — on code commit `095d916` (tree clean), started 18:22 UTC, finished 18:52:49 UTC:

```
suite run 2026-12-21 18:52:49 UTC
commit=095d91629add57a9707391d2498d9046eff5f1c9
tree=clean
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

98 `ok`, 0 `FAIL` (the only non-zero process is `guard_fixture (expected loud crash: exit=1 failures=2)`, as designed); `loading_splash`, `flicker`, `aim_491`, `first_guide`, `adventure`, `quest`, `quest_campaign` all ok; the counts equal the 515 baseline (98 / 4,624 / 0 / exit 0).

Suite run 2 — the same command on the final commit (this record's docs commit) after it was committed and pushed, with a fresh `-Out build/qa/517-suite2` (output `godot/build/qa/517-suite2/`, console `build/qa/517/suite2-console.log`). The record was already committed when that run started, so its result is in the final reply, not in this file.

## 5. Proven, claimed, not proven

**Proven (measured on this machine, windowed D3D12, probe with injected input):**

- Before the fix, with an opening-ready save, Play from the title leaves the title
  camera as the active camera in Meadow, Grove, Peaks and Cove: the child walks (6.76–6.87
  m in 1.0 s), the shown camera moves 0.00 m, look turns the child's yaw 0.408 rad and the
  shown view 0.000 rad, and pause + "Keep exploring" still leaves the title camera active.
- After the fix, in all four lands, the active camera after Play is the child's camera;
  it is flagged current, the title camera is not; the shown camera follows the child
  (same 6.76–6.87 m in 1.0 s, gap 5.22 m), and look turns the child's yaw (0.4082 rad)
  and the shown view (0.4066 rad); pause + "Keep exploring" keeps the child's camera and
  look and walk still work after it.
- `loading_splash` (23 checks) and `opening_smoke` pass with the change.
- Full suite on the committed tree `095d916`: `SUITE PASSED`, entries=98, pass-lines=4624, fail-lines=0, exit=0, `tree=clean` (run 1). The second run after the final commit is reported in the final reply.

**Claimed from the code, not measured separately:** the cold-open Play path is unchanged
in behaviour (its `finish()` already set the title camera down, and the explicit
`explorer.camera.current = true` is the camera the old restore chose); the fix covers
every land because they all go through `_warm_hidden_views()`; the 514 Meadow relaunches
at 1 of 3 and 2 of 3 were normal because the cold open played.

**Not proven:**

- No human played this by hand. The probe injects input events (`Input.parse_input_event`,
  the QA route used by the suite); it is not a real OS keyboard/mouse session with a
  focused window.
- No exported Windows build was made or booted in this piece (not allowed); Desktop 11.82
  still has D1, and the next stamp (11.84) still has to be built and walked.
- No perf or frame time was measured. No warm-up work or timer was changed, but that is
  reasoning, not a measurement.
- Touch and gamepad were not tested.
- The first-person view toggle (`V`) was not tested around this fix (the same camera
  object is used; not measured).
- The probe's fixtures were made by editing `zone` and adding `lantern_ways` to a copy of
  the 514 walk save; they were not saves reached by walking in this piece.

## 6. Next step

1. Build 11.84 (later piece) with `095d916`, then repeat the 514 walk from a save in
   Letterleaf Grove: relaunch, Play, check the chase camera, and continue through the six
   lands, the water rule and the ending.
2. Then the kidseib2 ranking write-up.
