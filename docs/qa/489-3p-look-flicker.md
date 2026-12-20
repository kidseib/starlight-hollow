# Piece 489 — third-person mouse-look flicker (bug report: "camera turning with mouse is super flickery in 3rd person on another testers machine")

Date: 20 December 2026. Branch `godot-development`, base `bb0b75f` (clean).
Code commit: `86348c9` ("489: stop third-person mouse-look flicker and chase-boom
snap"). Record commit: the one that adds this file.

Result: found and fixed a real per-frame view flip in third person. `Explorer._look`
wrote the first-person head-turn lead yaw into the camera in third person too,
while the chase camera owns its rotation through `look_at` on each physics tick.
On any rendered frame without a physics tick — a machine drawing faster than the
60 Hz physics rate — the view yawed about 0.21 rad (12 degrees) sideways and
snapped back on the next tick. Reproduced in the Windowed D3D12 build at Falls
(77.9 fps): 138 of 300 rendered frames flipped, max deviation 0.209 rad. After
the fix a 75.7 fps run at the Meadow pickup had 36 physics-less frames and 0
deviations. Also fixed the chase boom snapping back out in four frames after a
post cleared (up to 1.48 m in one frame at an arch); pull-in stays immediate,
push-out eases at 3.5/s and the body hide has hysteresis. New window suite entry
`look_flicker` (15 checks; 4 failures on the old tree).

## 1. Environment

- Host `ErrorAlly`, GPU `AMD Radeon Graphics`, API `12_0`, renderer
  `forward_plus`, driver `d3d12`, window `1280x720`, viewport `1152x648`
  (`canvas_items` stretch), desktop `1920x1080`, quality `low`, MSAA `0`,
  camera `near=0.050`, `far=150.0`, vsync disabled in the probes (reported
  `vsync=0`), window focused.
- Probes ran through `godot/tools/qa/windows/qa.ps1 -Scenario
  build/qa/489-work/<probe>.gd -Out build/qa/489-work/<run>`. Branch logs in
  gitignored `godot/build/qa/489-work/` (`high-before*`, `high-after*`,
  `sweep-before`, `sweep-after`, `guard-old-win2`, `guard-post-win3`).
- Probe scripts (not committed, gitignored): `lookprobe.gd` (per-frame camera
  sampler: forward yaw/pitch, position, boom distance, blocked flag, body
  visibility, 16x12 brightness sample; modes `highfps` and `sweep`) and the
  committed guard `godot/tools/qa/qa_489_look_flicker.gd`.

## 2. What the camera code does (base `bb0b75f`)

- `godot/player/explorer.gd:570-599` `_input`: `InputEventMouseMotion` while the
  mouse is captured (or `qa_look_input`) calls `_look(event.relative * LOOK_STEP)`
  (line 580). Look input arrives as events, at the render-frame rate.
- `explorer.gd:1182-1200` `_look`: rotates the body (`rotate_y`), clamps
  `look_pitch`, and then:
  - line 1188-1189: `if not third_person: camera.rotation.x = look_pitch`
  - line 1191-1192: **unconditional** `camera.rotation.y = camera_lead_yaw`.
  `camera_lead_yaw` is the small (clamp ±0.12 rad) first-person "head turn"
  overshoot. In third person it is meaningless because the chase camera writes
  its own rotation every physics tick.
- `explorer.gd:1429-1481` `_update_chase_camera(delta)` (called at line 937 from
  `_physics_process`): orbit wanted spot = head + `Basis(UP, rotation.y) *
  Basis(RIGHT, clamp(look_pitch, ±0.9)) * (0.85, 1.8, 4.0)`; sphere cast
  (radius 0.22, `explorer.gd:281-282`) from the head to that spot along mask 1
  (`cast_motion`, lines 1443-1451); `target = head + (desired - head) * safe`;
  ground clamp (`_ground_below`); position smoothed `1-exp(-delta*18)` in x/z and
  `30` in y (lines 1457-1461); then `camera.look_at(head + (0, 0.05, 0), UP)`
  (line 1467) unless the camera is within 0.2 m of the head; `camera_distance`
  and `camera_blocked` set at lines 1477-1478; `body.visible = ... and
  camera_distance > CAM_MIN_BODY` (1.1, line 1480).
  The `look_at` orientation has local yaw ≈ -atan2(0.85, 4.0) = -0.209 rad
  relative to the body because the boom sits 0.85 m to the side.
- Order in a Godot iteration: input events → physics ticks if due → render (no
  `_process` in `Explorer`; all camera work is in `_physics_process`). When the
  render rate is at or below 60 Hz, every rendered frame has ≥1 physics tick, so
  `_update_chase_camera` always runs after `_look` and `look_at` hides the bug.
  Faster than 60 Hz (high-refresh display, vsync off, fast GPU in a light view),
  a frame with no physics tick renders after `_look` replaced `camera.rotation.y`
  with `camera_lead_yaw` ≈ 0: the view keeps `look_at`'s pitch but its yaw jumps
  by the -0.209 rad side offset (12 degrees), and the next tick jumps back.
  138 of 300 frames at Falls at 77.9 fps.
- Boom snap: `safe` was applied directly every tick. When a post cleared the
  sphere cast after blocking, `safe` jumped from ~0.14 to 1.0 and the position
  lerp (18/s) caught up in ~4 ticks: sweep at the arch measured 0.95, 0.67 and
  1.48 m in single frames on the way out; grove 0.82 m. The camera also dove to
  0.62 m from the head and `body.visible` toggled at the 1.1 m threshold.

## 3. Defaults a fresh player gets, and the other candidate causes

- `godot/project.godot`: renderer `forward_plus`, Windows driver `d3d12`,
  `anti_aliasing/quality/msaa_3d=1`, `use_debanding=true`; viewport 1152x648,
  window 1280x720 override, stretch `canvas_items`/`expand`.
- `godot/ui/video_quality.gd` + `godot/ui/hud.gd:92,896-897,837`: quality comes
  from settings, default `"low"`, applied at start. `low` = MSAA disabled,
  shadows off, camera far 150 m, window 1280x720. `medium` = MSAA 2x, shadows
  on (max distance 58 m), far 260 m, window 1600x900. `high` = MSAA 4x, shadows
  68 m, far 420 m, window 1920x1080. There is no auto-quality or moving quality
  switch.
- TAA / motion blur: none. No `use_taa`, `motion_blur` or temporal settings in
  `project.godot`, any `.tscn` or game script (searched).
- Render scale / FSR / upscaler: none. No `scaling_3d_scale` / FSR use in game
  code; resolution changes are the window size only. (Tested with a probe-only
  `root.scaling_3d_scale = 0.5` as asked: 47.1 fps, no physics-less frame, no
  artifact observed — the bug is about frame rate relative to 60 Hz physics, not
  pixels.)
- Shadows / cascades: off at the default low setting. At medium/high the one
  `DirectionalLight3D` sun (`Sun`) has fixed 58/68 m max distance and rotates
  with the zone sky, not the camera; no cascade that follows the camera.
- Exposure / glow / bloom / fog: `world/render_style.gd:81-99` turns glow,
  SSAO, SSIL, SDFGI, volumetric fog and fog off and sets a fixed linear
  tonemap/exposure; there is no auto-exposure or glare. The zone `_set_sky`
  only swaps sky/ambient/sun colours on travel.
- Near clip / child model: `explorer.tscn` Camera has no `near` set, so engine
  default 0.05 m; far 310 m overridden to 150 m at low. Body hides under 1.1 m
  boom distance (hysteresis added around that in this piece). In sweeps where
  the camera was never blocked it stayed at 4.47 m.
- Coplanar / alpha flicker rows: the existing `qa_458_flicker` scan is unchanged
  at 63 PASS / 0 FAIL on this tree (section 7); no new overlapping faces or
  alpha fades were added.
- Brightness pops: sampled 192 points per frame during the sweeps. Largest
  frame-to-frame mean-brightness steps were 0.0436 (meadow pickup) / 0.0774
  (grove) before and 0.0374 / 0.0747 after (a 0-1 luminance mean); no consistent
  large pop and no change from the fix. The sweep ran at 31-47 fps because of
  the per-frame image readback, so it exercised the 60 Hz-tick path, not the
  high-fps path.

## 4. Reproduction and before/after numbers

`lookprobe.gd highfps`: windowed 1280x720, vsync off, `Engine.max_fps = 0`,
injects 2 mouse pixels per rendered frame through `Input.parse_input_event`
(real `_input -> _look` path), third person, samples the camera forward yaw and
pitch every rendered frame and whether a physics tick ran since the previous
frame. `expected = 0.0065 rad` per frame; a "bad" frame deviates by > 0.045 rad.

| Run (3rd person) | fps | frames | frames with no physics tick | bad frames (>0.045 rad) | max deviation |
|---|---|---|---|---|---|
| Falls, before (`high-before-falls`) | 77.9 | 300 | 69 | **138** (69 no-tick + 69 next tick) | 0.2090 rad |
| Meadow pickup, before (`high-before`) | 58.8 | 180 | 2 | **4** | 0.2090 rad |
| Meadow pickup, scale 0.5, before (`high-before-s05`) | 47.1 | 240 | 0 | 0 | 0.0000 rad |
| Meadow pickup, after (`high-after-meadow`) | 75.7 | 180 | 36 | **0** | 0.0000 rad |
| Falls, after (`high-after-falls`) | 60.1 | 300 | 0 | 0 | 0.0000 rad |
| Falls, 640x360 window, after (`high-after-falls-640`) | 60.1 | 300 | 0 | 0 | 0.0000 rad |

Falls before rows show the flip pair repeating: `i=1 dyaw=-0.2155 tick=false`,
`i=2 dyaw=+0.2038 tick=true`, then `i=5/6`, `i=10/11`, `i=17/18`, `i=24/25`,
`i=30/31` (the no-tick frame yaws -12.3°, the next tick +11.7° back). After the
fix the Meadow run at 75.7 fps had 36 physics-less frames and none deviated.

`lookprobe.gd sweep`: 420 rendered frames per spot at `max_fps 60`, 6 mouse
pixels per frame (360°), brightness sampled. Before -> after:

| Spot | max cam step m/frame | steps >0.6 m | boom min distance | body hide toggles | bright max step |
|---|---|---|---|---|---|
| Meadow pickup | 0.080 -> 0.078 | 0 -> 0 | 4.36 -> 4.35 | 0 -> 0 | 0.0436 -> 0.0374 |
| Grove | 0.819 -> 0.782 | 3 -> 2 | 2.51 -> 2.50 | 0 -> 0 | 0.0774 -> 0.0747 |
| Falls | 0.072 -> 0.072 | 0 -> 0 | 4.47 -> 4.47 | 0 -> 0 | 0.0201 -> 0.0163 |
| Arch post (Meadow) | **1.480 -> 0.928** | **6 -> 3** | 0.62 -> 0.62 | 2 -> 2 | 0.0238 -> 0.0402 |

At the arch the before rows show the outward snap after the post clears:
`i=64 dpos=0.950 dist 2.07 blocked=false`, `i=65 dpos=0.669`, `i=66
dpos=1.480 dist 4.20`; the after sweep has no outward jump over 0.35 m (guard
measures max extension step 0.15 m/frame). What remains is the instant pull-in
when a post crosses the line of sight (blocked=true), unchanged on purpose so
the camera does not enter geometry. Blocked frames rose (arch 136 -> 224, grove
31 -> 99) because the arm now eases out over ~1 s instead of snapping in 4 ticks.

## 5. The fix (`86348c9`)

`godot/player/explorer.gd` (+31/-4):

1. `_look()`: `camera.rotation.y = camera_lead_yaw` now only runs inside
   `if not third_person:` (new lines 1203-1205). First person keeps the lead
   yaw and pitch exactly as before; third person leaves the camera rotation to
   `_update_chase_camera`'s `look_at`.
2. Chase boom: new `CAM_EXTEND_RATE := 3.5` (line 283), `_cam_safe` (line 74).
   `_update_chase_camera` still shrinks the arm the same tick a cast gets
   shorter (`if not _chase_started or cast_safe < _cam_safe: _cam_safe =
   cast_safe`), but growth toward `cast_safe` eases at 3.5/s (lines 1464-1468).
   `_chase_started == false` (view toggle, spawn, probes that reset it) still
   snaps straight to the cast, so the fully-blocked camera test stays exact.
3. Body visibility hysteresis around `CAM_MIN_BODY` (1.1): show above 1.25 m,
   hide below 0.95 m (new `_body_close`, lines 1501-1507), so a boom sitting on
   the threshold cannot blink the child.

No setting, draw distance, light, asset, save key, voice line, probe threshold
or existing check was weakened or changed.

## 6. Guard: `look_flicker` (new window suite entry)

`godot/tools/qa/qa_489_look_flicker.gd` (+`.uid`), registered in
`godot/tools/qa/run_suite.sh` line 104 as `"look_flicker|window|..."` before
`flicker` (suite entries 91 -> 92). Windowed at 1280x720, vsync off,
`Engine.max_fps = 60`, 15 checks:

- A. In third person a real 2 px mouse step through `_input -> _look` reaches
  the look chain and must leave `camera.rotation.y` alone (old: 0.2094 ->
  -0.0003, FAIL; new: 0.2094 -> 0.2094) and the rendered camera direction before
  the next physics tick must follow the body turn (old: off by 0.2096 rad, FAIL;
  new: 0.0000 rad). First person must still apply the lead yaw (-0.1200 rad,
  PASS both).
- B. 390-frame full turn at Meadow pickup, Grove, Falls and beside an arch post:
  - boom extension must never move the camera more than 0.35 m in one frame
    while the boom is extending. Old tree: Grove 0.51 m/frame, 4 steps over
    0.35 m (FAIL); Arch 0.99 m/frame, 8 steps (FAIL). New tree: 0.10 and 0.15
    m/frame, 0 steps.
  - the view must keep step with the injected mouse (`<= 0.05 rad` jumps):
    max deviation 0.0026 rad, 0 jumps on both trees because in the 60 fps
    windowed sweep every frame has a physics tick (the view flip is check A and
    the high-fps probe).
  - Meadow pickup keeps the full arm (min 4.37 m).

Old tree `bb0b75f` (`guard-old-win2`): exit 1, 15 checks, **4 failures** (two
view checks, Grove boom, Arch boom). New tree (`guard-post-win3` and the suite
run): exit 0, 15 checks, **0 failures**, 51-53 s. The 0.35 m threshold is not
loose: the old tree exceeded it by 0.16-0.64 m and the new tree's worst extension
step is 0.15 m; the view threshold is 0.02 rad against a 0.2096 rad old error.

## 7. Verification

Requested gate: `powershell -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/489-fix`.

`godot/build/qa/489-fix/suite-summary.txt` (run 2026-12-20 19:49:48 UTC):

```
commit=98cf6af48d5f2b20660763e47f3bc6892c1445d2
tree=dirty
entries=92
pass-lines=4470
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Against the 91 / 4,455 / 0 baseline: **entries 92 (+1 = the new `look_flicker`
guard), pass-lines 4,470 (+15 = its 15 PASS lines), fail-lines 0, exit 0,
SUITE PASSED**, 92 ok / 0 FAIL in the console (`look_flicker (0 failures)`,
`flicker (0 failures)`, `guard_fixture` expected loud crash). `flicker.log`: 63
PASS / 0 FAIL, `QA qa_458_flicker: 63 check(s), 0 failure(s), 53 s` — no new
rows.

**Dirty tree and commit field — stated plainly, not hidden.** The suite was
started at about 19:17 UTC on clean tree `86348c9` (the code commit, verified
`git status` empty immediately before launch; first log 19:18 UTC). While it ran, the other chat working in this
checkout (piece 488/490) landed docs-only commit `98cf6af`
(`docs/qa/487-build-11.79.md`, +222 lines; `git diff 86348c9..98cf6af` touches
only that file) and left untracked `qa_490_*` probe files. `qa.ps1` stamps
commit and tree at the END of the run, so the summary reads `commit=98cf6af`,
`tree=dirty` even though every one of the 92 entries ran with our
`godot/player/explorer.gd` and `run_suite.sh` from `86348c9` (HEAD during the
whole run was `86348c9` until the other chat's docs commit landed mid-run).
After the run the same other chat also has in-progress tracked edits in the
worktree (`content.json`, `island_runtime.gd`, `meadow.gd`, `meadow_world.gd`,
`run_suite.sh`) and `docs/qa/490-hub-clarity.md`; those are not mine and were
not touched. No clean-tree re-run was possible while that work sits in the
shared worktree; a focused run of the touched camera area on `86348c9` passed
`qa_third_person` 53 checks / 0 failures before the suite.

## 8. What still needs the tester's machine

- The trigger is a render rate above the 60 Hz physics rate. ErrorAlly at
  1280x720 third person at the Meadow pickup runs ~60 fps and showed the flip
  only on rare slipped frames (2 of 180); at Falls (77.9 fps) it flipped on 46%
  of rendered frames. A tester on a 120/144 Hz display, with vsync off, or on a
  faster GPU in light views would see it far more often. The exact refresh rate
  and GPU of the tester's machine were not available and are not proven here.
- Ask the tester to confirm after this build: mouse-turn in third person in an
  open area and near posts at their normal display refresh rate. If any flicker
  remains, record display refresh rate, quality level, vsync setting, GPU/driver
  and whether the camera is blocked at the time; the remaining known motion is
  the instant pull-in (up to ~0.93 m in one frame) when a post crosses the
  camera line, which is deliberate so the camera never enters geometry.
- No real child/human playtest, no controller/touch check, no Windows export or
  Android run was done in this piece; the graphical evidence is windowed D3D12
  probes on ErrorAlly only.
