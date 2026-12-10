# 158 — the Rock_1 kit drew nothing

## The real cause

The asset is authored at the wrong size. `assets/nature/Rock_1.glb` (5,516 bytes)
loads as one `ArrayMesh` with **one surface and an AABB of 0.004853 x 0.004667 x
0.008777 m** — the whole rock is about **5 mm across**.

Nothing was missing, hidden, culled or mis-shaded:

| what was checked | what it printed |
|---|---|
| file present | `loaded=true path=res://assets/nature/Rock_1.glb` |
| scene root | `root=Node3D children=1 meshes=1` |
| mesh | `name=Rock_1 surfaces=1 aabb=(0.004853, 0.004667, 0.008777)` |
| visibility and layer | `layers=1 visible=true` |
| material | one surface with the imported material, no shader error in the log |
| freed resource | `after_free valid=true surfaces=1` — the mesh survives the probe being freed |

So every builder that used the kit multiplied a 5 mm rock by a scale of 0.55 and
put a **2.6 mm pebble** in the world. The pixel read says it plainly: with the raw
mesh in open ground in front of a fixed camera, **0 of 2,304 samples change**;
with the mesh at a real size, **31 change** (`qa_rock_kit`, 3 checks, 0 failures).

The scale in the glTF import is not the problem: `nodes/root_scale=1.0`. The
geometry inside the glb is tiny.

## The fix

One place, so every caller gets it:

- `Scenery.rock_mesh(path, target := 0.55)` reads the first mesh, measures it and
  returns an `ArrayMesh` whose vertices are scaled so the longest side is 0.55 m.
  The pond rim (`_build_pond_rim_stones`) and the falls bank (`_rock_mesh()` in
  `island_runtime.gd`) both go through it.
- `_add_scene` in `meadow_world.gd` measures the instantiated asset and, if its
  longest side is under 5 cm, lifts it to a metre before the caller's own scale is
  applied. That covers every loose rock placed by name: the pond ring of 18, the
  nook circle, the gate ring, the mossy boulders.

No new system, no new draw call (the meshes already existed as one MultiMesh or
one scene each), no gameplay, movement, quality default or scene change.

## Which of our built pieces were invisible

| piece | was it on screen | now |
|---|---|---|
| the pond rim stones (`PondRimStones`, 22 instances, meadow) | **no** — 2.6 mm pebbles in the waterline | drawn at 0.30–0.55 m |
| the 18 loose `Rock_1` bank rocks around the pond | **no** | drawn |
| the nook stone circle (9 `Rock_1`) and the mossy boulders (5 `Rock_Moss_1`) | **no**, if those glbs are from the same pack | lifted by the same guard |
| the falls foot row (`_rock_mesh()` in the bank build) | **no** | drawn at 0.55 m |
| the falls steps and the ramp | **yes** — they are `BoxMesh` | unchanged |
| the grove kerb from 157 | **yes** — `BoxMesh` | unchanged |

## Stills — `docs/qa/158-rock-kit/`

| file | what it shows |
|---|---|
| `rock-raw-5mm-nothing.png` | the raw `Rock_1` mesh in open ground: nothing on screen |
| `rock-fixed-0-55m.png` | the same spot, same camera, the fixed mesh: a rock |
| `falls-steps-and-foot.png` | the falls from the chase camera; the steps and ramp draw, and the foot row does not show in this frame |
| `pond-rim-framing-failed.png` | the pond attempt; the camera ended inside the bank, so this frame proves nothing |

**Not proved by a still:** the pond rim and the falls foot row on screen. Both use
the same corrected mesh and the same builder that the fixed-rock still proves, but
I did not get a usable frame of either.

## The machine

Processes at the time of the measurements, top CPU (seconds of CPU time since
start, from `Get-Process`): Freebuff 10,853, Radeon Software 9,184,
msedgewebview2 5,211, Freebuff 4,622, msedgewebview2 3,830, explorer 2,457,
syncthing 1,452, Google Drive 1,032. No Godot process, nothing of ours left over,
and I killed nothing: none of these is our process.

Measured twice in one session, 5,280 frames at Low, meadow, vsync off:

| run | mean fps | frames under 45 | comparable to the 67 fps morning range? |
|---|---|---|---|
| with the rock fix | 55.6 | 53 | **no** |
| with the fix held back (= before) | 56.3 | 121 | **no** |

Both runs are far under the morning's 67 fps, so **the machine is still loaded
and neither number is a perf result**. What the pair does show is that the rock
fix costs nothing measurable: 55.6 against 56.3 fps, inside run-to-run drift, and
the draw calls are the same as before (the meshes already existed; only the
vertex positions changed). No ceiling was raised and none was needed.

Both runs ran in one session from 14:40:19 to 14:46:01. The processes above are
the ones running at that moment, read with `Get-Process` between the two runs.

## Checks

- `qa_rock_kit`: 3 checks, 0 failures.
- `qa_rock_scene_stills`: 3 checks, 0 failures (the stills, not their framing).
- Smoke `qa_third_person`: 46 checks, 0 failures (83 s). `POND_RIM_BUILD spots=22
  mesh=yes` in the same run, so the rim mesh is built with the corrected geometry.

## Not proven

- The perf numbers are only comparable inside this session. If the baseline is far
  under the morning's 67 fps, the machine is still loaded and no perf claim holds.
- The pond rim and the falls foot row are not shown on screen in a still.
- No child or human review. No build: the zip and both build folders were left
  alone during the freeze.
