# Piece 624e — bridge-crossing chase camera fixed (`bridge_cross` 8/0, `cam_jump=0.04`)

27 December 2026. Branch `godot-development`, start HEAD `333ea4b`
(= `origin/godot-development`, tree clean except the 3 pre-existing untracked
`.uid` files, left alone). `godot/VERSION` untouched (`godot-alpha.11.75`).
Logs: `godot/build/qa/624e/`. Camera only: `godot/player/explorer.gd` and the
camera-occluder setup in `godot/world/adventure/island_runtime.gd`. No check,
bar, gameplay, place, art or export changed.

## 1. Cause, to the line

Two separate causes, both measured with an instrumented copy of
`chase_camera_safe_fraction` on the HEAD tree (`diag2.log`, `diag3.log`).

### 1a. Far gate: the reed camera occluder closes around the head (0.73 m)

- File: `godot/player/explorer.gd`, `chase_camera_safe_fraction`, the
  `else` branch (head sphere already overlaps something), lines 1936–1938 at
  `333ea4b`.
- At tick 118 of the bridge walk the child's head is inside a
  `ReedCameraOccluder` cylinder at the far bank:
  `head=(-16.75792,-0.153796,2.836659) desired=(-13.595,1.646204,5.42865)`,
  `headhits=["@Node3D@78/ReedCameraOccluder"]`, wanted spot free
  (`deshits=[]`).
- The reed clump is a layer-128 camera-only cylinder the child can walk
  through. The ray from the wanted spot to the head therefore crosses the reed
  wall around the head: `sight=ReedCameraOccluder`.
- The rule fell to the 48-step fallback. Every sample on the arm failed the
  sphere test or the same sight ray (the head is inside the reed), so
  `CAMDIAG fallback clear_f=0.000` and `cast_safe` went 1.0 → 0.0 in one tick.
  `_update_chase_camera` pulls in at once: camera y 1.640 → 0.914 across that
  tick (0.726 m), `cam_jump=0.73` in `before.log`.
- On 11.109 the cast from contact returned no hit and the arm stayed at full
  boom; `598abca`'s head-overlap rewrite created this path.

### 1b. Near bank: the new occluder on the threshold bunting (0.27 m)

- File: `godot/world/adventure/island_runtime.gd`,
  `_add_camera_occluders_541`, the 627 loop over `PondBridgeRead/StaticBatch*`
  (added by `4ea962a`), lines 2500–2524 at `333ea4b`.
- After fixing 1a alone `cam_jump` was still **0.27** (`after1.log`), at tick 22
  of the walk: `cast=0.586` in one tick from 1.000, camera y
  1.879 → 1.606 (−0.273), then −0.160, −0.089 (`diag2.log`, `diag3.log`).
- The cast sphere hits `PondBridgeRead/StaticBatch5` at
  `(-8.27, 1.13, 12.64)` and `StaticBatch3` at `(-8.10, 1.91, 12.31)`: the
  rope and cloth flags of the near-bank threshold mouth (`BridgeThreshold347`),
  which hang 1.2–1.6 m above the child's head on the path every crossing.
- The `PondBridgeRead` batches merge by material across the whole group, so
  `StaticBatch3` (rope), `StaticBatch5` (cream flags + far-gate band) and
  `StaticBatch6` (amber flags + far-gate banner) hold both far-gate and
  near-bank meshes (`dump624e.log`). Occluding "every opaque batch" therefore
  put occluders on the near-bank bunting that 11.109 never had (11.109 read
  0.04 m).

## 2. Change (2 camera files, 71 insertions, 7 deletions)

1. `godot/player/explorer.gd` — `chase_camera_safe_fraction`:
   when the head sphere overlaps, the wanted spot is free and the sight ray's
   hit is the same body **and same shape index** whose shape contains the head
   centre (new helper `_head_inside_hit`, a point query at the head), that wall
   is around the head, not an obstacle between camera and child. A second ray
   from the head outward ignores the shape that holds the head and reports the
   next obstacle; the full boom is kept only when that outward ray is empty.
   A gate post beyond a reed still shortens the arm (this is what keeps the
   627 far-gate poses at behind=0). Head sphere brushing a thin post beside the
   head is unchanged (the 598abca thin-post rule and `qa_feel` settle).
2. `godot/world/adventure/island_runtime.gd` — the 627 far-gate occluders are
   attached to the far gate's **authored source meshes** (children of
   `PondBridgeRead`, not `StaticBatch*`, outside `BridgeThreshold347/`, within
   6 m of `arch_point()`), not to the mixed `StaticBatch` nodes. The merge
   hides the sources and never frees them; a layer-128 body does not need the
   mesh to draw. The near-bank threshold rope/flags and the low shoulder
   posts/ropes get no 627 occluder again (as in 11.109). The
   `BridgeArchLantern` part is unchanged; `StaticBatch0` and `StaticBatch6`
   stay in `MEADOW_CAMERA_OCCLUDERS_541` (unchanged, as in 11.109).

No bar or check edited. No play collider, mesh, place, layer 1/2, or gameplay
script changed.

## 3. Before / after (same probe, same bars)

| probe | at `333ea4b` (before) | after 624e |
|---|---|---|
| `qa_bridge_cross` headless | **8 checks / 1 failure**, exit 1, `cam_jump=0.73` (`before.log`) | **8 / 0**, exit 0, `cam_jump=0.04`, 3 runs (`after3_bridge.log`, `bridge_run2.log`, `bridge_run3.log`, 14 s each) |
| `qa_627_camera_clear` headless | not re-run at `333ea4b` this turn (last record 4/0, `docs/qa/627-merge.md`) | **4 / 0**, exit 0 (`after3_627.log`, 112 s) |
| `qa_627b_gaps` headless | not re-run at `333ea4b` this turn | **20 / 0**, exit 0, 26 s (`after3_627b.log`) |
| `qa_541_cam_occluders` headless | not re-run at `333ea4b` this turn | **11 / 0**, exit 0, 73 s (`qa_541_cam_occluders.log`) |
| `qa_feel` windowed D3D12 | not re-run at `333ea4b` this turn | **13 / 0**, exit 0, 38 s, turn settle 67 ms, land 170 ms (`qa_feel.log`) |

`qa_bridge_cross` after values: `along_start=7.0 along_end=-6.1 frames_on=76
y_min=-1.62 y_max=-1.26 lateral=0.02 step=0.10 cam_jump=0.04 fell=false`;
all 8 checks PASS, including the child never passing into a post or spire base
(`lateral=0.02`, `qa_627b_gaps` walks the gate and threshold 20/0).

## 4. Probe counts after

- `qa_627_camera_clear` (`after3_627.log`):
  - `bridge_gate`: meshes 9, tris 5,352, spots 291, poses 32,592, blocked
    13,857, **behind=0 cam_inside=0 eye_inside=0**, head_contact_poses=0.
  - `market_lane`: 1 mesh, spots 447, poses 50,064, behind=0 cam_inside=0
    eye_inside=0, head_contact_poses=0.
  - `cove_arch`: 1 mesh, spots 457, poses 51,184, behind=0 cam_inside=0
    eye_inside=0, head_contact_poses=0.
- `qa_627b_gaps`: `G627B_DONE checks=20 errors=0`.
- `qa_541_cam_occluders` (`qa_541_cam_occluders.log`): 11 checks / 0 failures.
  Every zone: `inside_poses=0 inside_spots=0` (hollow 121 meshes, meadow 184,
  grove 106, words 121, falls 147, peaks 109, cove 136 meshes / 100,884 tris;
  pools match the `6225a95` record). D18 spots, camera distance to the named
  mesh: hollow rim west 0.226, rim east 0.539, Moon Observatory wall 0.223,
  outer batch 0.527, all `odd<=1`, `blocked=true`.
- `qa_feel` windowed D3D12: `FEEL turn settle_ms=67 err=0.00`, land
  `settle_ms=170`, `cam_dip=0.053`.

## 5. Not changed / left

- Far-gate occluder bodies now sit on the far-gate authored source meshes
  instead of on the visible `StaticBatch` nodes; `qa_627_camera_clear`'s
  diagnostic `D627 ... POOL` lines show `occ=false` for the mixed batches
  (the check does not read that flag). `StaticBatch0`/`StaticBatch6` keep their
  541 occluders.
- The child in `qa_bridge_cross` still ends at `along=-6.1` (unchanged from
  HEAD; the walk stops there as before).
- `godot/VERSION` stays `godot-alpha.11.75`; no 11.110 stamp or build was made
  here.

## 6. Not proven

- No hand play, no ROG Ally, no real pad or touch run, nothing watched live on
  screen; the 0.04 m camera path was read from the probe log, not watched.
- No windowed D3D12 run of `qa_bridge_cross`, `qa_627_camera_clear`,
  `qa_627b_gaps` or `qa_541_cam_occluders` this turn (headless only, except
  `qa_feel`).
- Full suite, `qa_372_market_check`, `qa_327_reach`, `qa_third_person`,
  `qa_627_stills` and the rest of the suite were not run this turn.
- The reed occluder test relies on a point query at the head centre and Godot's
  ray from inside a convex shape reporting the next body only (measured at the
  far-gate and gate-post poses in `pose624e.log`).
