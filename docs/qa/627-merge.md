# 627 merge into `godot-development`

Date: 27 December 2026. Branch: `godot-development` (start HEAD `fe9412b`, equals `origin/godot-development`).
Merged branch: `627-camera-clear` (local only, no remote), commits `4ea962a`, `76bec42`, `1217936`, `38a9753` on top of `1f0698c`.
Merge commit: this commit (`git log -1 --format=%H`; parents `fe9412b` + `38a9753`; merge base `760ec28`).
`godot/VERSION` untouched (`godot-alpha.11.75`). No check was edited to make the merge pass. The only check diffs in the merge are the two that belong to the branch being merged (`qa_372_market_check.gd` spire body re-pin, `qa_327_reach.gd` HUD prompt wait); they came in as branch content and were not reverted.
Working tree after commit: clean except the three pre-existing untracked `.uid` files (`qa_617_stills.gd.uid`, `qa_623_stills.gd.uid`, `qa_623d_pickups.gd.uid`).

## 1. Conflict resolution

`git merge --no-ff --no-commit 627-camera-clear` reported "Automatic merge went well"; there were no textual conflicts. `git diff HEAD` of the merge adds only 627's 19 files; 625's and 630's main-line content is kept.

`godot/player/explorer.gd` keeps both intents:

- **627** (`_update_chase_camera`): the 0.22 m `_cam_sphere` is tested at the head with `space.intersect_shape(query, 1)` on mask `1 | 128` before `cast_motion`; if it overlaps, `cast_safe = 0.0` (existing fully-blocked path: camera sits at the head, body hides); otherwise the old cast runs.
- **630**: `_chase_started = false` in `_begin_grab`; `if third_person: _update_chase_camera(delta)` on the `grab_state > 0` branch and on the jump-led grab tick; `GROUND_ACCEL := 78.0`, `GROUND_FRICTION := 110.0` unchanged.

How the two fixes interact: 630's calls run `_update_chase_camera` on every grab/pull_up tick in third person, so 627's head-overlap test is active during a grab too. If the head sphere overlaps, `_cam_safe` goes to 0 and the camera takes the blocked path for that tick; when the grab clears it, `_chase_started` reset still makes the camera restart at the new target (`_begin_grab`), and the arm eases out at `CAM_EXTEND_RATE` (3.5). Neither fix removes or reorders the other's code. The merge did not alter any camera constant.

## 2. Smoke on the merged working tree

Logs: `godot/build/qa/627-merge/` (runner `godot/build/qa/run_627_smoke.sh`, untracked build folder).
`GODOT=.toolchain/Godot_v4.7.2-stable_win64_console.exe`. Headless: `--headless --audio-driver Dummy --path godot --script res://tools/qa/<probe>.gd`. Windowed: `--path godot --rendering-driver d3d12 --resolution 1280x720 --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/<probe>.gd`. Boot: `--path godot --rendering-driver d3d12 --resolution 1280x720 --audio-driver Dummy --quit-after 360`.

| probe | mode | checks / failures | exit | notes |
|---|---|---|---|---|
| `qa_627_camera_clear` | headless | 4 / 0 | 0 | 111 s |
| `qa_627b_gaps` | headless | 20 / 0 | 0 | 26 s |
| `qa_372_market_check` | windowed D3D12 | 94 / 0 | 0 | 14 s. A headless run first read 94 / **5** (all `MarketSpiceJars`: 0 of 16 matched, `AUD372_RNG max_err=19.891750`, path/pad/height/base checks); under the dummy renderer `mm.get_instance_transform(i)` returned identity, not the built transforms. Re-run windowed: all 16 jars matched and the re-pinned spire body check passed. The 625 guard log is also a windowed run. `qa_372_market_check` must be run windowed. |
| `qa_327_reach` | headless | 128 / 0 | 0 | 219 s; 126/126 taken |
| `qa_541_cam_occluders` | headless | 11 / 1 | 1 | cove only, see §3 |
| `qa_541_cam_occluders` | headless | 11 / 0 on the 627 branch record | — | branch content, not this tree |
| `qa_third_person` | headless | 53 / 0 | 0 | 29 s |
| `qa_feel` | windowed D3D12 | 13 / 1 | 1 | **RED, new on merge**: `the camera settles a sharp turn in 1617 ms` (repeat 1621 ms; bar < 600 ms), see §4 |
| `qa_629_movement` | headless | `M629 DONE` | 0 | START t90 83 ms, top 6.80 m/s, STOP 67 ms / 0.157 m, M630 stop rows 25/50/75/100 % all reached |
| plain D3D12 windowed boot (`--quit-after 360`) | windowed D3D12 | — | 0 | `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics`, `OPENING_LAMP build id=meadow made=true at=(-9.0, 0.0, 11.0)` |

## 3. `qa_541_cam_occluders` baseline settled

Exactly one check fails on the merged tree:

- **cove**, check `cove: the chase camera enters no solid scenery mesh`: 2 poses inside, 2 spots (`G541 cove spots=3289 poses=78936 ... inside_poses=2 inside_spots=2 meshes=2`). First sample: spot `(-22.75, 0.87, -27.25)`, cam `(-21.90, 4.12, -23.25)`, dist 0.048, mesh `@Node3D@9267/cove-more/@StaticBody3D@9523/@Node3D@9524/@MeshInstance3D@9525` — a `cove-more` prop with no `CameraOccluder` body. This is the same cove-more prop that fails at HEAD; only the auto node ids shift (+7 from the merged bodies): at `af24687` and `fe9412b` it is `@Node3D@9260/cove-more/@StaticBody3D@9516/@Node3D@9517/@MeshInstance3D@9518`.
- **falls** passed on this merged run (`falls spots=3354 poses=80496 scenery_meshes=147 ... inside_poses=0 inside_spots=0 meshes=0`, `head_inside=7 head_touch=12`). The falls failure is intermittent: `falls: the chase camera enters no solid scenery mesh`, `@Node3D@6632/WindColumn/@MeshInstance3D@7641`, 1 pose.

History of the same probe:

| tree | checks / failures | failing checks |
|---|---|---|
| `af24687` (HEAD at 629 start, `godot/build/qa/629/qa_541_HEAD.log`) | 11 / 2 | falls WindColumn (1 pose) + cove cove-more (2 poses) |
| `e1ae699` (629, `godot/build/qa/629/qa_541_cam_occluders.log`) | 11 / 1 | cove |
| `fe9412b` (630, `godot/build/qa/630/qa_541_cam_occluders.log`) | 11 / 2 | falls + cove |
| merged (`godot/build/qa/627-merge/qa_541_cam_occluders.log`) | 11 / 1 | cove |
| `627-camera-clear` branch (`docs/qa/627-camera-clear.md`, not this tree) | 11 / 0 | none |

So the cove check fails on the cove land at `af24687` as well: it is a pre-existing HEAD red, steady on the main line, not caused by this merge. Neither 627 (gate/spire/Cove arch occluders, arch leg foot colliders) nor 629/630 touches `cove-more`. The falls check fails only in some runs (red at `af24687` and `fe9412b`, green at `e1ae699` and on this merged run). The difference from the 627 branch's 11/0 is the main-line tree (625/626/629/630 content), not the merged branch edits.

## 4. `qa_feel` red on merge (not green — merge not pushed)

Merged `qa_feel` (windowed D3D12): 13 checks, 1 failure, exit 1, twice: `FEEL turn settle_ms=1617 err=0.05` and `settle_ms=1621 err=0.05`; check `the camera settles a sharp turn in <600 ms`. All other 12 checks pass, including land settle (178/181 ms), cam dip 0.053 m, squash 0.890, run stop 0.11 m, jump, zap, first/third view.

Cause (diagnosed, not fixed): with 627's head-sphere test active, the `qa_feel` straight run from the spawn `(0.0, -0.75, 30.0)` ends at the story zone lantern (`ZoneLantern`, `world/adventure/zone_lantern.gd`: wooden post `Scenery.column 0.09 r, 1.92 h` + brass cap, no play collider) at `(-0.39, ..., 20.41)`, merged into `SunbeamMeadow/@Node3D@78/StaticBatch_-1_0_2` with a layer-128 `CameraOccluder`. At the turn the head is `(-0.06, 0.48, 20.56)`: the 0.22 m head sphere overlaps the post's occluder, while the wanted camera arm (behind, `+z`) is clear of it. 627's test therefore sets `cast_safe = 0.0` for that tick, the camera snaps to the head, and after the turn it needs ~1.6 s at `CAM_EXTEND_RATE` 3.5 to come back within 5 cm — the probe's loop gives up at 1617/1621 ms.

Controls run this turn:
- same merged world with `explorer.gd` taken from HEAD `fe9412b` (627 block absent): `qa_feel` 13/0, exit 0, `FEEL turn settle_ms=70 err=0.00`, land 163 ms, camera rest 2.44. So the red is caused by 627's head-overlap path, not by 627b colliders, the camera occluders or 630's changes. 630's own record at `fe9412b` is 13/0.
- the route's hit is logged in `godot/build/qa/627-merge/qa_feel_dbg_hits3.log`: `DBG627 hit batch=StaticBatch_-1_0_2 gp=@Node3D@78 srcs=224 near=[[@MeshInstance3D@117, (-0.39, -0.989575, 20.41), (0.18, 1.9, 0.18)], [@MeshInstance3D@118, (-0.402, 0.845, 20.398), (0.20, 0.21, 0.20)]]`.

This needs a design call because a fix is not a merge resolution:
1. give the zone lantern post a play collider (like 627b did for the spire/gate/arch legs) so the child stops at the lantern instead of standing in it — touches `zone_lantern.gd` for every zone and needs `qa_327_reach`/story probes re-run; or
2. refine 627's head-overlap rule so it does not collapse the camera when the head sphere only brushes an object that is not between the wanted camera spot and the head (keep `intersect_shape`, add an arm-clear check) — changes 627's camera path, and `qa_627_camera_clear`'s simulation of the rule would no longer match `explorer.gd` one-to-one.

No option was implemented here. Per "push when green", the merge commit is local only: `origin/godot-development` stays at `fe9412b`, `HEAD != origin`.

## 5. Not proven

- No hand play: nobody played the merged build; the `qa_feel` red was not watched on screen, only read from logs.
- No ROG Ally run.
- Full QA suite was not run; only the nine listed probes and the plain D3D12 boot.
- `qa_541` cove red remains (pre-existing HEAD red); falls is intermittent and was green on the merged run only.
- `qa_627_camera_clear` is a simulation of 627's rule using its own copy in the probe; it does not execute `explorer.gd`'s `_update_chase_camera`.
- `qa_372_market_check` result is from a windowed D3D12 run; its headless 5 failures are a dummy-renderer artifact and were not chased further.
- 627's probe changes (`qa_372` spire re-pin, `qa_327` HUD prompt wait) were merged as branch content and not independently re-reviewed.
- Merge commit was not pushed; the branch commits remain local.

## 6. Follow-up: head-overlap rule rewritten, probe calls the game function

Fix commit: the commit on top of `1502d0b` that carries this section (`git log -1`). No check, bar, tolerance or gameplay check was edited; the rule lives in one function and `qa_627_camera_clear` calls it.

### 6.1 What changed in `explorer.gd`

`Explorer.chase_camera_safe_fraction(space, head, desired, sphere, exclude)` is one static function, called by `_update_chase_camera` and by `qa_627_camera_clear.gd::_settle`. It returns the safe fraction along head -> desired for the 0.22 m sphere on layers 1 | 128:

1. Sphere cast from head to wanted spot as before. If the cast is clear and the wanted spot has room for the sphere, use the full boom (1.0).
2. If the cast is blocked, return the cast fraction (shorten to just before the hit, same 0.22 m clearance as before).
3. If the head sphere overlaps: a sphere cast from a start in contact with concave geometry reports no hit. If the wanted spot has room and the ray from the wanted spot back to the head is clear, the arm behind the head is clear, so use the full boom (1.0).
4. Otherwise walk back from the wanted spot toward the head for the furthest spot where the sphere fits and the line back to the head is clear (48 steps), then extend toward the wanted boom with the same cast. Only when no clear spot exists (camera lands at fraction 0) does the camera collapse to the head and hide the body.

Why the head-only overlap is no longer enough to collapse: a thin post beside the child's head overlaps the 0.22 m sphere, but the arm behind the head is clear. The old rule returned 0 for that tick, collapsed the camera to the head, and the boom then needed ~1.6 s at `CAM_EXTEND_RATE` 3.5 to return — `qa_feel` read 1617/1621 ms. No collider was added to the zone lanterns. The three 627 cases stay fixed: when the wanted spot is inside geometry or the line back to the head crosses the geometry that the head overlaps, no clear spot exists (or the fallback shortens) and the result is still 0.00 for cove-arch and 0.08 for bridge-gate.

### 6.2 Probe change

`godot/tools/qa/qa_627_camera_clear.gd::_settle` no longer keeps its own copy of the rule; it calls `Explorer.chase_camera_safe_fraction(space, head, desired, sphere, [rid])`. All 4 checks and their bars are unchanged.

### 6.3 Stills (retaken, viewed at full size and at 2x crops)

`qa_627_stills.gd --after` was rerun at 1024x576 D3D12 (log `godot/build/qa/627-merge/qa_627_stills_new.log`); the four `docs/qa/627/camera/*-after.png` were replaced with the new shots (`-before.png` unchanged).

| still | STILL627 after | seen at full size and 2x crops |
|---|---|---|
| `627-bridge-gate-after.png` | feet (-19.38561, -1.913877, 4.331795), cam (-19.37812, -0.408211, 4.273256), arm 0.08, body=false | pond and lily pads, timber post at the left edge; no post or beam interior faces |
| `627-market-lane-after.png` | feet (3.789189, -0.548797, -1.4), cam (4.274195, 3.333179, -0.785782), arm 2.55, body=true | exterior of the spire timber/roof, child on the path; no interior faces |
| `627-cove-arch-after.png` | feet (-29.4, -0.902547, -0.15), cam (-29.4, 0.547453, -0.15), arm 0.00, body=false | open meadow, Grove board and next arch; no interior faces |
| `627-cove-arch-stop-after.png` | feet (-29.62, -1.26416, -0.5), cam (-32.42038, 1.941092, -3.325239), arm 4.35, body=true | arch exterior (brick leg, stone base, swirl), child on the ground in front; no interior faces |

Hashes (sha256): bridge-gate `bc036ef6963def4a94f9fbffc04dda78ada78572dccae3b64edb6fcee4c1fd3e`, market-lane `dd70fb03e920a1c40076cb50801dfb13fe635eea2336e6406cff3d80f6daf6cb`, cove-arch `9382db5598e3b75e2943099702b7b6ca99fee5b76b3e17bdd9eb796b033bd2b1`, cove-arch-stop `7f866bcd01f4ff23ab60e2ed1ef39c93aed252332634bbd412d670cbc4dde897`. The market-lane arm differs from the 627-branch still (3.91 -> 2.55) because the merged tree carries 625's spire art/occluder; at that pose the head sphere is free (`head_hits=0`) and a raw cast gives 0.5859, so the old and new rules return the same fraction on this tree (`godot/build/qa/627-merge/tmp_pose.log`). At the other three poses `head_hits` is 0/1/0 and raw cast 0.0186/0.1270/1.0000; the new function returns 0.0186/0.0000/1.0000, the same as the old rule would on this tree.

### 6.4 Smoke on merged tree after the rewrite

Logs: `godot/build/qa/627-merge/` and `godot/build/qa/627-merge/new/`.

| probe | mode | checks / failures | exit | notes |
|---|---|---|---|---|
| `qa_feel` | windowed D3D12 | 13 / 0 | 0 | `FEEL turn settle_ms=55 err=0.00`; land 181 ms; 39 s |
| `qa_627_camera_clear` | headless | 4 / 0 | 0 | 98 s; `behind=0 cam_inside=0 eye_inside=0` all three; `head_contact_poses=0 head_contact_max_arm=0.00` all three (gate 291 spots/32592 poses, market 447/50064, arch 457/51184) |
| `qa_627_stills` | windowed D3D12 | 1 / 0 | 0 | 32 s; four stills as above |
| `qa_327_reach` | headless | 128 / 0 | 0 | 221 s |
| `qa_third_person` | headless | 53 / 0 | 0 | 28 s |
| `qa_541_cam_occluders` | headless | 11 / 1 | 1 | cove only, see 6.5 |
| `qa_541_cam_occluders` | windowed D3D12 | 11 / 0 | 0 | see 6.5 |
| `qa_629_movement` | headless | `M629 DONE` | 0 | probe passes |
| `qa_372_market_check` | windowed D3D12 | 94 / 0 | 0 | 19 s |
| plain D3D12 boot (`--quit-after 360`) | windowed D3D12 | — | 0 | D3D12 AMD Radeon Graphics, `OPENING_LAMP build id=meadow made=true at=(-9.0, 0.0, 11.0)` |

### 6.5 `qa_541` cove: the two modes disagree

Same merged tree, same probe, nothing changed between modes:

- **headless**: 11 checks / 1 failure, exit 1. `cove: the chase camera enters no solid scenery mesh`: `G541 cove spots=3289 poses=78936 scenery_meshes=136 tris=100884 inside_poses=2 inside_spots=2 meshes=2 head_inside=0 head_touch=18`, mesh `@Node3D@9267/cove-more/@StaticBody3D@9523/@Node3D@9524/@MeshInstance3D@9525`. Reproduced three times this turn (73-97 s each).
- **windowed D3D12**: 11 checks / 0 failures, exit 0. `G541 cove spots=3305 poses=79320 scenery_meshes=93 tris=65088 inside_poses=0 inside_spots=0 meshes=0 head_inside=0 head_touch=17`. Reproduced twice (80-82 s each).

The probe's cove scenery pool itself differs by mode (136 meshes / 100884 tris headless vs 93 / 65088 windowed), so the two modes do not test the same mesh set; falls passed in both modes here. I do not call cove fixed or broken: `af24687` and the earlier 629/630 baselines were headless runs, and this is the first windowed run of `qa_541` on the merged tree. Open question: which pool is right, and should the probe read the same pool in both modes.

Machine state: another chat's Godot process was running on a different copy (`C:/Users/error/freebuff/projects/StarlightHollow-626/godot`, `qa_541_cam_occluders.gd`) during the headless runs and the first windowed pair; the machine was not idle. The windowed `qa_541` run immediately after that process ended (process list empty before the run) still read 11/0. The headless run with the other Godot present and the two later headless reruns all read 11/1 with the same pool counts; the pool difference tracks the mode, not the other process. No other job of this chat was running during `qa_541`.

### 6.6 Not proven (follow-up)

- No hand play; no ROG Ally run; full suite not run.
- `qa_541` cove: headless fails, windowed passes; not settled until both modes agree.
- `qa_627_stills` covered only the four scripted poses; no new camera clip was watched in live play.
- The fallback scan is 48 steps along the arm; a clear gap smaller than one step could be missed (then the camera collapses to the head).
- `qa_627_camera_clear` ran headless only; its old check counts/poses changed slightly from the 627 branch record because main-line colliders/art remove some walkable spots.
- Another chat's Godot runs overlapped the machine during part of this work; no shared files or the other copy were touched.

## 7. Follow-up: `qa_541` cove pool matches in both modes, cove red in both

### 7.1 What the pool was and why the modes differed

Before this change `qa_541_cam_occluders` built its cove scenery pool once per sweep from the meshes visible in the live tree at the Cove arrival spot:

- **headless**: 136 meshes / 100,884 tris (11 checks / 1 failure, exit 1).
- **windowed D3D12**: 93 meshes / 65,088 tris (11 checks / 0 failures, exit 0), 43 meshes / 35,796 tris fewer.

Exact cause, in `godot/world/adventure/island_runtime.gd::tick`: only when the display server is not headless, the game calls `lesson.set_focus(explorer.position.distance_to(lesson.position) < 34.0)` for each `LessonStation`. `LessonStation.set_focus(false)` sets the station `visible = false` and clears its `StaticBody3D` collision layers (`set_deferred`). Headless never calls `set_focus`, so every station stays visible and solid; windowed hides every station farther than 34 m from the explorer. At the Cove arrival spot the explorer is at `(0.0, 1.053, 32.0)` in both modes, and windowed hid 6 of the Cove's 8 lesson stations (one is `cove-more`, the failing prop's station). The 43 extra headless meshes were hidden station art (groups `cove-memory`, `cove-more`, `cove-pebbles`, `cove-match`, `cove-take` among them). It was not MultiMesh (the probe does not expand it), not opacity (skip counts nearly equal), and not node-creation order (node ids differ by +79; the common sets match after that shift). Windowed also ran its camera casts with those far stations' bodies non-solid, so its pose set was not the headless world either.

### 7.2 Fix (probe only)

`godot/tools/qa/qa_541_cam_occluders.gd::_sweep`, before building the pool: find every `LessonStation`, call `set_focus(true)` (counted in the new `focus_stations=` field) and apply its saved `focus_layers` collision layers synchronously (`set_focus` uses `set_deferred`). This keeps every station shown and solid for the sweep in both modes. The sweep tests poses across the whole zone; a child standing near a station sees and collides with it, so the pool holds the full station art in both modes. No gameplay file changed; no bar, check or tolerance changed. No mesh needed a placement skip, so no skip line was added; if a mesh could not be placed correctly headless, the probe would skip it in both modes with a logged line. `qa_541` does not expand MultiMesh, so no renderer-dependent mesh is in its pool.

### 7.3 Before and after counts

| cove pool | meshes | tris |
|---|---|---|
| headless before | 136 | 100,884 |
| windowed before | 93 | 65,088 |
| headless after | 136 | 100,884 |
| windowed after | 136 | 100,884 |

After the fix every zone pool matches across modes: hollow 121 / 213,280; meadow 184 / 173,820; grove 106 / 87,842; words 121 / 99,110; falls 147 / 133,436; peaks 109 / 82,762; cove 136 / 100,884.

### 7.4 `qa_541_cam_occluders` after the fix

Logs: `godot/build/qa/627-merge/fixpool2/qa_541_headless.log` and `qa_541_windowed.log`.

| probe | mode | checks / failures | exit | cove |
|---|---|---|---|---|
| `qa_541_cam_occluders` | headless | 11 / 1 | 1 | 136 meshes / 100,884 tris; `inside_poses=2 inside_spots=2 meshes=2 head_inside=0 head_touch=18 pockets=0 focus_stations=0`; spots=3289 poses=78936; 66 s |
| `qa_541_cam_occluders` | windowed D3D12 | 11 / 1 | 1 | 136 meshes / 100,884 tris; `inside_poses=2 inside_spots=2 meshes=2 head_inside=0 head_touch=18 pockets=0 focus_stations=6`; spots=3293 poses=79032; 81 s |

Falls and the other six checks pass in both modes. The two modes now agree on the cove pool, the inside pose count (2), the mesh count (2) and the failing prop. A small pre-existing mode difference remains in standable grid spots (cove 3289 vs 3293, words 3395 vs 3394, peaks 3477 vs 3478; 0 inside poses anywhere else); it was not chased because the inside result is the same.

Failing line, headless:

```
ERROR: FAIL: cove: the chase camera enters no solid scenery mesh (2 poses inside, 2 meshes: @Node3D@9267/cove-more/@StaticBody3D@9523/@Node3D@9524/@MeshInstance3D@9525 x1 [no body parent=@Node3D@9524 grand=@StaticBody3D@9523 kin=["@MeshInstance3D@9525", "@Sprite3D@9526", "@MeshInstance3D@9527"] aabb=(-22.00,4.19,-23.00) size=(1.64)
```

Windowed line is the same with node ids +79: `@Node3D@9346/cove-more/@StaticBody3D@9602/@Node3D@9603/@MeshInstance3D@9604`, kin `["@MeshInstance3D@9604", "@Sprite3D@9605", "@MeshInstance3D@9606"]`.

### 7.5 Failing cove pose, prop and distance (no occluder added)

- Child spot (feet): `(-22.75, 0.87, -27.25)`; head `(-22.75, 2.32, -27.25)`; yaw 0, pitch 0.
- Camera: `(-21.90, 4.12, -23.25)`. This is the full wanted boom `head + (0.85, 1.80, 4.00)` with no cast shortening and no ground clamp, in both modes.
- Prop: the `cove-more` lesson station's own prop (`cove-more` is the Comparing / numbers carry station at `(-22.0, 0.852, -23.0)`). Its `StaticBody3D` child holds two mesh instances (`@MeshInstance3D@9525` and `@MeshInstance3D@9527`) and a `Sprite3D`. AABB centre `(-22.00, 4.19, -23.00)`, size `(1.64, 1.58, 1.04)`, vertical span 3.40 to 4.98 (POOL541 dump: position `(-22.81821, 3.401998, -23.52039)`, size `(1.636421, 1.58, 1.040771)`).
- Distance from camera to prop surface: `0.048 m` to the nearest triangle; camera is inside the prop (parity 5/6 rays), both modes. The probe counts 2 inside poses in 2 spots on that one prop. First sample line (windowed): `G541 FIRST cove sample spot=(-22.75,0.87,-27.25) cam=(-21.90,4.12,-23.25) dist=0.048 mesh=@Node3D@9346/cove-more/@StaticBody3D@9602/@Node3D@9603/@MeshInstance3D@9604`.

### 7.6 `qa_372` windowed-only rule still applies

`qa_372_market_check` still must run windowed D3D12: headless gives 94/5 from the dummy renderer's MultiMesh identity transforms, unrelated to this fix. `qa_541` does not expand MultiMesh and now reads the same pool in both modes; no rendering dependency was added. Other probes were not rerun because only `qa_541_cam_occluders.gd` changed; their results in §6.4 stand.

### 7.7 Not proven

- No hand play; the cove pose and prop were not viewed on screen, only read from probe logs and geometry.
- No ROG Ally run; full suite not run.
- Whether an occluder would clear cove is not measured; Max is measuring it and no occluder was added.
- `qa_541` cove still fails in both modes (exit 1), so the probe is not green.
- The 4 extra windowed spots at cove (and 1-2 in words/peaks) were not chased; inside results match.
