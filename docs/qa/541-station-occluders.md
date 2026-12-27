# 541: chase camera clears lesson station props (layer-128 occluders)

Date: 27 December 2026. Branch: `godot-development`, start HEAD `6225a95` (= origin). Code commit: the commit carrying this file (`git log -1`).
`godot/VERSION` untouched (`godot-alpha.11.75`). No check, probe, bar or tolerance was edited.
Logs and the throwaway diagnostic: `godot/build/qa/541-station/` (untracked build folder).

## 1. Cause

`qa_541_cam_occluders` failed on the Cove with the camera inside the `cove-more` and `cove-tide` lesson station sign boards.

- The Cove runs `_batch_cove_actor_static()` (shallow `StaticBatch.merge_group(lesson, true, moving)`) before `_batch_static_art()`. The shallow pass merges only the direct children of a station and marks the lesson `static_batch_nodes`, so the later full pass skips it.
- The sign board disc (`Scenery.orb(center_card, 0.79, ...)` with `scale.z = 0.33`, 1.58 m across x ~0.52 m thick, 288 tris) and the `SortingHollow` base stay live meshes under the station, outside `StaticBatch*`.
- `_add_camera_occluders_541` gave layer-128 occluders only to `StaticBatch*`, named paths and groups. The live station props had none. Their play bodies are the layer-1 base cylinder (r 2.35, h 0.30) and the layer-2 `ZapTarget`s (aim only), so the chase cast (mask 1 | 128) never saw the boards.
- In the other zones the full `merge_group(lesson, false, moving)` bakes the board into `StaticBatch*`, which already had a layer-128 occluder. That is why only the Cove failed.

## 2. Change (2 files)

- `godot/world/adventure/island_runtime.gd`
  - New `static func _is_station_prop_solid_541(mi)`: the 541 scenery rule (`_is_scenery_solid_541`: opaque, own mesh box at least 1.2 m across and 0.25 m tall), and not a `static_batch_source`, a `ContactShadow` or `contact_shadow`. A thin vertical ring (hidden practice ring, SortingHollow lip, 0.10 m thick) is rejected.
  - `_add_camera_occluders_541()` now loops over `lessons` (every zone) and calls `attach_camera_occluder` on each solid station mesh. It runs after the merges and on the same refresh cycle (4 frames and 0.5 s later).
- `godot/world/adventure/lesson_station.gd`
  - `set_focus(active)` keeps a `camera_occluder` body on layer 128 while the station shows and 0 while hidden, set at once (not deferred) so a same-frame layer reader sees the same value. A hidden station (more than 34 m away, or the Meadow before the opening opens) does not pull the camera in around an unseen prop.

No art, size, place, layer-1 collision, layer-2 `ZapTarget` or camera constant changed.

## 3. Coverage (diagnostic, headless)

Solid station props per zone (the rule in §2) and those with a layer-128 occluder after the change:

| zone | stations | solid props | with layer-128 occluder |
|---|---|---|---|
| hollow | 7 | 48 | 48 |
| meadow | 1 | 4 | 4 |
| grove | 7 | 28 | 28 |
| words | 11 | 44 | 44 |
| falls | 11 | 44 | 44 |
| peaks | 7 | 34 | 34 |
| cove | 8 | 51 | 51 |

## 4. `qa_541_cam_occluders` on the final tree (quiet machine)

| probe | mode | checks / failures | exit | time | cove line |
|---|---|---|---|---|---|
| `qa_541_cam_occluders` | headless | 11 / 0 | 0 | 67 s | `cove spots=3289 poses=78936 scenery_meshes=136 tris=100884 inside_poses=0 inside_spots=0 meshes=0 head_inside=0 head_touch=19 pockets=0 focus_stations=0` |
| `qa_541_cam_occluders` | windowed D3D12 | 11 / 0 | 0 | 89 s | `cove spots=3293 poses=79032 scenery_meshes=136 tris=100884 inside_poses=0 inside_spots=0 meshes=0 head_inside=0 head_touch=19 pockets=0 focus_stations=6` |

Windowed log: `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics`.
Both modes: all seven zone checks pass, four D18 spots pass.

Pools match in both modes and equal the HEAD baseline (627-merge §7.3):

| zone | meshes | tris |
|---|---|---|
| hollow | 121 | 213,280 |
| meadow | 184 | 173,820 |
| grove | 106 | 87,842 |
| words | 121 | 99,110 |
| falls | 147 | 133,436 |
| peaks | 109 | 82,762 |
| cove | 136 | 100,884 |

Pockets (own occluder present, boom enters through an opening; the probe skips them and the check passes): words 6 (`words-story/StaticBatch0`, `StaticBatch5`), peaks 2 (`peaks-memory4/StaticBatch0`, `StaticBatch5`), same as HEAD.
Cove `head_touch` (poses whose head is within 0.24 m of a mesh; skipped before the inside count) went 18 to 19. It is not a failure count.

## 5. The station poses (diagnostic; before = `6225a95`, after = this tree)

Probe-style cast (0.22 m sphere, mask 1 | 128, ground clamp) and the live `Explorer.chase_camera_safe_fraction` give the same numbers at all three poses.

| pose | before | after |
|---|---|---|
| `cove-more`: feet (-22.75, 0.872, -27.25), yaw 0, pitch 0, head (-22.75, 2.322, -27.25) | arm 4.468 m, cam (-21.90, 4.12, -23.25), inside the station sign board disc, 0.049 m to surface, 6/6 inside rays | arm 4.163 m, cam (-21.96, 4.00, -23.52), 0.234 m from the card, 0/6 inside rays; nearest other mesh 0.450 m (`cove-more/StaticBatch1`), then 0.579 m (`StaticBatch2`) |
| `cove-tide`: feet (-9.25, 1.024, -25.75), yaw PI, pitch 0, head (-9.25, 2.474, -25.75) | arm 4.468 m, cam (-10.10, 4.27, -29.75), inside the station sign board disc, 0.005 m to surface, 6/6 inside rays | arm 3.744 m, cam (-9.96, 3.98, -29.10), 0.233 m from the card, 0/6 inside rays; nearest other mesh 1.204 m (`cove-tide/StaticBatch1`) |
| another zone, `falls-count` (station at (-17.00, 0.45, 17.00)): child at station-local (0.85, 4.0) facing away so the wanted boom ends at the board | arm 3.953 m, cam (-16.54, 3.47, 17.08), 0.225 m from `falls-count/StaticBatch0` (already occluded by 541), 0 inside | unchanged: arm 3.953 m, cam (-16.54, 3.47, 17.08), 0.225 m, 0 inside |

The full seven-zone sweep in §4 is the "nothing else newly broken" check for all stations in all zones: 0 inside poses everywhere in both modes.

## 6. Reading-distance camera arm (live chase camera, third person)

Child stands in front of the station at station-local +z (`lesson.to_global((0, 0, gap))`), facing the station, pitch 0, arm settled 1.8 s. Gap 5.5 m is the game's own station approach stand point (`qa_full_campaign._approach_lesson` offset `(0, 0, 5.5)`).

| zone | station | gap | arm before | arm after | blocked after |
|---|---|---|---|---|---|
| cove | `cove-more` | 5.5 m | 4.468 m | 4.468 m | false |
| cove | `cove-more` | 3.0 m | 4.468 m | 4.468 m | false |
| cove | `cove-tide` | 5.5 m | 4.468 m | 4.468 m | false |
| cove | `cove-tide` | 3.0 m | 4.468 m | 4.468 m | false |
| falls | `falls-count` | 5.5 m / 3.0 m | 4.468 m | 4.468 m | false |
| falls | `falls-add` | 5.5 m / 3.0 m | 4.468 m | 4.468 m | false |

No reading arm drops below 1.2 m; all stay at the full 4.468 m boom.

## 7. Smoke on the final tree

| probe | mode | checks / failures | exit | notes |
|---|---|---|---|---|
| `qa_627_camera_clear` | headless | 4 / 0 | 0 | 90 s; `behind=0 cam_inside=0 eye_inside=0` and `head_contact_poses=0 head_contact_max_arm=0.00` at all three: bridge_gate 291 spots / 32,592 poses, market_lane 447 / 50,064, cove_arch 457 / 51,184 |
| `qa_feel` | windowed D3D12 | 13 / 0 | 0 | 24 s; `FEEL turn settle_ms=58 err=0.00` (bar < 600 ms), land settle 181 ms |
| `qa_327_reach` | headless | 128 / 0 | 0 | 217 s; `taken=126/126` |
| `qa_372_market_check` | windowed D3D12 | 94 / 0 | 0 | 15 s |
| `qa_third_person` | headless | 53 / 0 | 0 | 28 s |
| plain D3D12 boot (`--quit-after 360`, 1280x720, Dummy audio) | windowed D3D12 | — | 0 | `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics`; `OPENING_LAMP build id=meadow made=true at=(-9.0, 0.0, 11.0)` |

## 8. Not proven

- No hand play: nobody walked up to a station or watched the camera at a board. The poses and arms are from the probes and the diagnostic only.
- No still was taken or viewed for this piece.
- No ROG Ally run. No hardware frame-rate measurement.
- The full QA suite was not run; only the probes listed here.
- The standable-spot counts still differ by 1 to 4 poses between modes (cove 3289 headless vs 3293 windowed, words 3395 vs 3394, peaks 3477 vs 3478), as before this piece. Poses follow the casts, so the occluder changes some; spots come from the layer-1 capsule query and are unchanged. The inside result matches (0 everywhere).
- The runtime `ContactShadow` discs and the hidden practice rings carry no occluder. They are not solid props and the sweep does not test them.
- `qa_541` cove `head_touch` (skipped poses near a mesh) moved 18 to 19; not chased.
