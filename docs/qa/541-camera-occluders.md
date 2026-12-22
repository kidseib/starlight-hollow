# Piece 541 — every other place the chase camera can enter solid scenery, and camera-only occluders for the meshes the sweep proves

Date: 22 December 2026. Branch `godot-development`, start HEAD `7ac9042` (pulled, tree clean). Code + probe commit **`436b268`**. No build and no export in this piece. `godot/VERSION` stays `godot-alpha.11.75`.

## 1. Result in one paragraph

`qa_541_cam_occluders` walks 7 zones (hollow, meadow, grove, words, falls, peaks, cove) with the chase camera's own rules. On the old code the settled camera ends up **inside a solid scenery mesh** in **314 poses at 257 spots across 75 meshes**. On the new code it enters **0** (11 checks, 0 failures; old code: 11 checks, 11 failures). All four D18 spots are clear: before the fix the camera sat 0.002–0.061 m from / inside the hollow rim batches and the Moon Observatory with the full 4.47 m arm; after it is blocked and pulled in (arm 3.07–3.93 m). **D18's cause is the same class as D27**: visual-only scenery with no collider the chase cast can read. D18 is not called closed: it still needs a hand walk.

## 2. What the sweep found

### Sweep design (`godot/tools/qa/qa_541_cam_occluders.gd`, `qa_541`)

- Per zone: a 1.5 m ground grid inside the zone's bounds, 8 yaws, pitches `0, -0.5, -0.9` (the chase camera's own range). Each pose replicates `explorer._update_chase_camera`: head = feet + 1.45, wanted offset (0.85, 1.8, 4.0), sphere radius 0.22, mask `1 | 128` (ground + camera occluders), ground clamp +0.35, settled over several frames.
- Pool = visible opaque meshes (no transparent surface, alpha ≥ 0.92) at least 1.2 m across and 0.25 m tall, minus scatter trees and plants (`RootNode/`, `Plant_`, `Tree_`, `Willow`, `Birch`, `Pine`, `CommonTree`), the flying hub/sky decor (`@Node3D@981/`, `@Node3D@1243/`, `@Node3D@1977/`, `StarlightLanternSky`), the Star Tree crown that changes with progress (`star_tree_alpha8/`), `MeadowReturnLantern`, `ShapeStation`, `Oddities/`, `FirstSparkSapling`, `curio`, `Friends`/`friends`/`Friend`, `/Body`, and the wheel sluice (`MillSluice/`, see §6).
- "Inside" = the settled camera is within 0.05 m of the mesh **and** a 6-ray parity test against the mesh's own triangles is odd on ≥ 5 of 6 rays.
- Poses where the child's **head** is inside the mesh (`head_inside`) or the head sphere starts in contact with it within 0.24 m (`head_touch`) are excluded from the "entered" count and counted separately: a concave `cast_motion` that starts in contact reports no hit, and a play-collider fix is out of scope.

### Inventory (stages 1–2, scratch `godot/build/qa/541/inventory.gd`)

| Zone | Solid opaque meshes in scope | Layer-128 occluder bodies before 541 |
| --- | --- | --- |
| hollow | 173 | 0 |
| meadow | 556 | 15 (12 reed boxes, 3 pond bridge) |
| grove | 236 | 0 |
| words | 240 | 0 |
| falls | 272 | 1 (`FallsCascadeCameraOccluder`, piece 540) |
| peaks | 175 | 0 |
| cove | 169 | 0 |
| **Total** | **1,821** | **16** |

**1,805 of the 1,821 lacked an occluder.** The only existing ones were Meadow's reeds and pond bridge and the 540 Falls cascade.

### Old-code sweep (same probe, `island_runtime.gd` at `7ac9042`, stashed and restored) — `docs/qa/541/qa_541_cam_occluders-old.log`

| Zone | Poses walked | Inside poses | Inside spots | Meshes entered |
| --- | --- | --- | --- | --- |
| hollow | 52,488 | 149 | 127 | 11 |
| meadow | 67,848 | 31 | 29 | 21 |
| grove | 84,000 | 31 | 29 | 11 |
| words | 81,816 | 43 | 34 | 15 |
| falls | 81,000 | 11 | 11 | 5 |
| peaks | 83,664 | 46 | 24 | 10 |
| cove | 79,368 | 3 | 3 | 2 |
| **Total** | **530,184** | **314** | **257** | **75** |

Sample meshes named by the old run: `hollow/StaticBatch*` (rim hills and outer batches), `lantern-moon-observatory/MoonObservatory`, `island-arch/IslandArch` in every zone, `falls` = `FallsTwinCascade` (already covered by 540's occluder; counted "inside" here because the old probe snapshot before attaching — see note below), `WindColumn`, `FallsWheel/Frame_Mill_oak`, `words-story`, `words-puzzles/.../StaticBatch*`, `falls-puzzles/.../StaticBatch*`, `falls-count/StaticBatch*`, `PeaksSpire`, `CoveJetty`, `cove-add`, `MeadowSunGate`, `MarketLanternSpire`, `star_tree_alpha8/trunk`, `MarketFocal334/StaticBatch*`, `PondBridgeRead/StaticBatch*`, `VillageStall*`, `QuestTarget` pillars, `StorysongStage`, `GroveStorybookShrine`.

(Note on falls: the old-code run counts 11 inside poses including the 540 cascade occluder's cases, because the 540 `FallsCascadeCameraOccluder` is built by `_add_falls_read_366`, not by 541; the ones the 540 probe already handles are the `head_touch`/`head_inside` class at the cascade foot.)

### D18 spots — before and after (`G541 SPOT` lines)

| D18 spot | Mesh | Old: cam dist / parity odd rays / blocked / arm | New: cam dist / parity odd rays / blocked / arm |
| --- | --- | --- | --- |
| hollow rim west, yaw 0, pitch 0, (-30.25, -1.52, 22.25) | `hollow/StaticBatch3` | 0.044 m / 0 of 6 / false / 4.47 | 0.226 m / 0 of 6 / **true** / 3.40 |
| hollow rim east, yaw 5.5, pitch -0.9, (17.75, -1.34, 14.75) | `hollow/StaticBatch2` | 0.002 m / 6 of 6 (inside) / false / 4.47 | 0.539 m / 0 of 6 / **true** / 3.33 |
| Moon Observatory wall, yaw 5.5, pitch -0.5, (13.25, -1.52, 20.75) | `MoonObservatory` | 0.004 m / 6 of 6 (inside) / false / 4.47 | 0.223 m / 1 of 6 / **true** / 3.07 |
| hollow outer batch, yaw 0, pitch 0, (20.75, -1.53, 20.75) | `hollow/StaticBatch1` | 0.061 m / 1 of 6 / false / 4.47 | 0.527 m / 0 of 6 / **true** / 3.93 |

**What the spots showed before:** the settled chase camera was at / inside the rim hill batches and the Moon Observatory (`dist` 0.002–0.061 m, 6 of 6 parity rays odd at two spots), `blocked = false`, full 4.47 m arm — the flat rim-hill frame of D18.
**After:** the sphere cast hits the mesh's own-triangle occluder on layer 128 and pulls the arm in (3.07–3.93 m); the camera stops 0.22–0.54 m clear of the mesh.

## 3. The change (`godot/world/adventure/island_runtime.gd` only)

- `static func attach_camera_occluder(mi)`: builds a `ConcavePolygonShape3D` from the mesh's own local triangles (all surfaces, `backface_collision = true`) and parents a `StaticBody3D` named `CameraOccluder` to the mesh: `collision_layer = 128`, `collision_mask = 0`, meta `camera_occluder`. Nothing else reads that layer (the chase cast mask is `1 | 128`). If a guard already exists and the mesh has changed triangle count since, the shape is rebuilt from the triangles it draws now. Play collision, layers other than 128, mesh transforms and the camera code are untouched.
- `static func _is_scenery_solid_541(mi)`: the sweep's pool rule (opaque, alpha ≥ 0.92, ≥ 1.2 m across, ≥ 0.25 m tall).
- `const CAMERA_OCCLUDERS_541`: per zone, exact named paths and group names of the built structures the sweep flagged — hollow: `QuestTarget`, `lantern-moon-observatory`, `MoonOrbits`, `island-arch`; grove: `GroveStorybookShrine/GroveStorybookShrine`, `QuestTarget`, `island-arch`; words: `WordsDress/WordsStoryArch/WordsStoryArch`, the 4 `story-tree-static*` leaves, `QuestTarget`, `StorysongStage`, `island-arch`; falls: `QuestTarget`, `FallsWheel`, `WindColumn`, `island-arch`; peaks: `QuestTarget`, `PeaksSpire`, `island-arch` plus the solid scenery under the island's unnamed art groups (the wind ring); cove: `QuestTarget`, `CoveJetty`, `cove-add`, `island-arch`; meadow: `QuestTarget`, `island-arch`. Plus every solid `StaticBatch*` mesh under the island (the zone's merged scenery and puzzle stage art) and, in the Meadow world, `MEADOW_CAMERA_OCCLUDERS_541` (sun gate, market lantern spire, Star Tree trunk, `MarketFocal334/StaticBatch*`, `PondBridgeRead/StaticBatch*`, pond bridge), the `VillageStall*` booths and every solid `StaticBatch_*` chunk. `StaticBatch` numbers and `@Node3D@NNNN` names change between runs, so only stable names are used.
- `_add_camera_occluders_541()` + `_refresh_camera_occluders_541()`: called deferred at the end of `_batch_static_art()` (after the merge pass), then again over the next 4 frames and once 0.5 s later, so a batch another deferred pass touches late (`words-story/StaticBatch*` grows from 528 to 1,584 triangles after its first merge) gets its shape rebuilt.
- Stage state: `_stage_state` attaches occluders lazily to newly shown stage meshes and syncs their layer (128 when shown, 0 when hidden); `_hide_unused_stages` zeroes the occluder layer of unused puzzle stage art, so hidden stage art cannot pull the camera.

Not touched: `explorer._update_chase_camera` and its defaults (arm, offset, smoothing), `meadow.gd`, content, prompt order, water notes, answer order, wishes, D8/D9, `godot/VERSION`, any art or fog card, any play collider or layer other than 128.

## 4. Checks on the new code — `docs/qa/541/qa_541_cam_occluders-new.log`

| Zone | Poses | Inside poses | Meshes entered | Pockets (open, §6) | head_inside | head_touch |
| --- | --- | --- | --- | --- | --- | --- |
| hollow | 52,488 | **0** | 0 | 0 | 0 | 10 |
| meadow | 67,848 | **0** | 0 | 0 | 4 | 7 |
| grove | 84,000 | **0** | 0 | 0 | 0 | 6 |
| words | 81,816 | **0** | 0 | 6 (2 meshes) | 2 | 11 |
| falls | 81,000 | **0** | 0 | 0 | 6 | 13 |
| peaks | 83,664 | **0** | 0 | 0 | 0 | 5 |
| cove | 79,368 | **0** | 0 | 0 | 4 | 9 |

- Probe `qa_541_cam_occluders`: **old code 11 checks / 11 failures / exit 1; new code 11 checks / 0 failures / exit 0** (7 zone checks + 4 D18 spot checks; 89–91 s per run).
- Older probes on the new code (logs in `docs/qa/541/`):

| Probe | Result | Log |
| --- | --- | --- |
| `qa_536_stone_words` | 36 checks, 0 failures, exit 0 | `older-qa_536_stone_words.log` |
| `qa_537_sluice_aim` | 26 checks, 0 failures, exit 0 | `older-qa_537_sluice_aim.log` |
| `qa_538_wheel_done` | 25 checks, 0 failures, exit 0 | `older-qa_538_wheel_done.log` |
| `qa_540_prompt_order` | 24 checks, 0 failures, exit 0 | `older-qa_540_prompt_order.log` |
| `qa_540_cascade_cam` | 46 checks, 0 failures, exit 0 | `older-qa_540_cascade_cam.log` |

- `qa_540_cascade_cam` first ran 46/4 on a broad `MillSluice` attach (§6); with `MillSluice` out of the set it is 46/0 (the D27 deck keeps the full arm, and the owner-accepted D27 side effects are unchanged).
- **Full suite run #1 on the clean `436b268` code** (summary commit `b6f5d4e`, the record draft; `docs/qa/541/suite-summary-run1.txt`): `entries=98`, `pass-lines=4619`, `fail-lines=4`, `exit=1`, `verdict=SUITE FAILED: 4 script(s)` (the by-design crashing `guard_fixture` log is identical to 540's and is not counted). Note the suite list is fixed in `run_suite.sh`; the new probe `qa_541_cam_occluders` is not one of the 98 entries and was run separately (above).
- The 4 failing scripts were all caused by the new camera occluders. Each was fixed, then re-run on its own on the fixed tree, headless, the way the suite runs it:

| Script | Run 1 | Cause | Fix | Re-run |
| --- | --- | --- | --- | --- |
| `collision_audit` | 349 failures (`HIDDEN COLLIDER .../CameraOccluder` — occluders under hidden stage art and hidden batch sources) | audit flags any hidden `StaticBody3D`; layer 128 is not play collision | `godot/tests/collision_audit.gd` `_audit_body`: skip bodies with meta `camera_occluder` | **0 failures, exit 0** (`rerun-collision_audit.log`) |
| `island_hours` | 1 failure: Cove stage batches 355 instead of 419 sources | `static_geometry_batch.gd` refused to merge a mesh with a visible child; the occluder body is a visible `Node3D` child | `godot/world/static_geometry_batch.gd`: the "visible child blocks merge" loop skips children with meta `camera_occluder` | **290 PASS, 0 FAIL, exit 0** (`rerun-island_hours.log`) |
| `look_cuts` | 1 failure: meadow arrival sight line hit `CameraOccluder on_tree=false` | `_sight_line` ray used the default all-layers mask and hit a camera occluder on the Sun Gate | `godot/tools/qa/qa_441_look_cuts.gd` `_sight_line`: mask out layer 128 (bit 7) | **37 checks, 0 failures, exit 0** (`rerun-look_cuts.log`) |
| `quest_pad_body` | 3 failures: pads activated on arrival at Peaks | not reproduced: 4 headless re-runs on the new code (before and after the fixes) all read `0 failure(s)`; no occluder body is on the pads' layer-1 mask | none (treated as a suite-run flake, unproven) | **0 failures, exit 0** (`rerun-quest_pad_body.log`) |

- **A second full suite run on the final tree was not done** (the hard stop arrived). The final tree therefore has no single green full-suite summary of its own; the evidence is run 1 plus the four individual re-runs above.

## 5. What is not proven

- **D18 is not closed by this piece.** The probe reproduces four spots and shows them clear, but calling D18 closed needs a hand walk of Lantern Hollow's rim and the Observatory in the real game; **no hand walk of this tree was done**.
- **No still / no look at the frame.** Nothing was viewed by eye in 541; the D18 frames were not captured before or after (the 541 probe reads geometry and camera state only).
- **No pad, no touch, nothing heard by ear.**
- **No new frame rate number.** Each occluder is a static concave body on layer 128 that only the chase sphere cast queries; no perf measurement was taken in 541 and no perf bar is claimed.
- **7-inch screen not tested.** Layout, HUD and text were not part of this change and not looked at.
- **Nothing built, nothing exported.** No build or export in this piece; `godot/VERSION` unchanged (`godot-alpha.11.75`).
- The sweep's grid is 1.5 m with 8 yaws and 3 pitches: spots between grid points, intermediate yaws/pitches, and motion paths (the camera gliding from one pose to the next) are not exhaustively sampled. It is a dense sample, not a proof over every reachable pose.

## 6. Open findings from this piece (not fixed, stated reasons)

1. **Pockets — 6 poses in 2 meshes (`words-story/StaticBatch0`, `words-story/StaticBatch5`, the Storysong Stage ring).** The mesh carries its own-triangle occluder (layer 128, triangle count matches the mesh), yet the boom reaches the camera inside the stage ring through an opening in the shell without touching a triangle. An occluder made of the mesh's own triangles cannot stop a boom that passes through a gap; closing this needs a filler shape (not the agreed pattern) or a follow-logic change (forbidden here). Printed per zone as `G541 POCKET`.
2. **`MillSluice` left out (Falls).** The sluice timbers stand right behind the cascade-foot deck. With `MillSluice` in the occluder set, `qa_540_cascade_cam` failed 4 checks: at the D27 deck spots (6.8, 14.0 / 13.0 / 12.0) the arm shortened to 1.06 / 1.92 / 3.18 m instead of the full arm (≥ 3.4 m) that piece 540 proved and the owner accepted. The earlier wide sweep flagged 2 inside poses in 2 sluice meshes (at the sluice trough); `MillSluice/` is therefore out of the probe's scope and gets no occluder — a known gap between the sluice mechanism and the accepted D27 deck view, recorded here.
3. **Other scripts that read physics layers.** Any ray or audit that uses the default all-layer mask (like `qa_441_look_cuts` did) now also sees layer-128 camera occluders; `collision_audit` and `qa_441_look_cuts` were taught to skip layer 128 / camera-occluder bodies in this piece. Other probes in the suite passed run 1 unchanged.
4. **Head-inside / head-touch poses (16 head_inside, 61 head_touch across the 7 zones).** Cases where the child's own head is inside or within 0.22–0.24 m of a solid mesh (cascade slate overhang, Cove jetty, stage rings etc.). A concave `cast_motion` that starts in contact reports no hit, so no camera occluder can help; this needs a start-overlap check or play-collider work, out of scope in 541.
5. **Star Tree crown** (`star_tree_alpha8/canopy_*`, `lobe_*`) is out of the scenery pool: the crown changes as the game opens and is foliage like the scatter trees. The trunk is in scope and has an occluder.

## 7. Files

- Changed: `godot/world/adventure/island_runtime.gd` (+172 lines: `attach_camera_occluder`, `_is_scenery_solid_541`, `CAMERA_OCCLUDERS_541`, `MEADOW_CAMERA_OCCLUDERS_541`, `_add_camera_occluders_541`, `_refresh_camera_occluders_541`, call in `_batch_static_art`, stage-state hooks).
- Follow-up fixes found by the full suite: `godot/world/static_geometry_batch.gd` (3 lines: a camera-occluder child does not block a merge), `godot/tests/collision_audit.gd` (skip camera-occluder bodies), `godot/tools/qa/qa_441_look_cuts.gd` (`_sight_line` masks out layer 128).
- New: `godot/tools/qa/qa_541_cam_occluders.gd` (+ `.uid`), logs `docs/qa/541/*.log`.
- Not changed: `meadow.gd`, `explorer.gd`, content files, `godot/VERSION`, any art/scene/import file.
