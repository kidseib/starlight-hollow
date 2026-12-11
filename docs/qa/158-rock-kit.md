# 158 — the Rock_1 kit drew nothing

## The real cause

The asset is authored at the wrong size in mesh space. The three nature rocks all
measure a few millimetres, measured as loaded (`qa_rock_sizes`, `ROCK_FILE` lines):

| file | bytes | meshes / surfaces | AABB in mesh space (m) | longest side |
|---|---|---|---|---|
| `Rock_1.glb` | 5,516 | 1 / 1 | 0.0049 x 0.0047 x 0.0088 | **0.0088 m** |
| `Rock_4.glb` | 8,884 | 1 / 1 | 0.0074 x 0.0125 x 0.0078 | **0.0125 m** |
| `Rock_Moss_1.glb` | 6,560 | 1 / 2 | 0.0049 x 0.0047 x 0.0095 | **0.0095 m** |

All three are tiny: 9 to 13 mm across. **But each glb's own root node carries a
x100 scale**, and the printed node scale in the probe shows it: `node_scale=62.66`
with `child_scale=6266`. So a scene placed at scale 0.55 already draws 0.48 m —
those rocks were never invisible.

Nothing was missing, hidden, culled or mis-shaded:

| what was checked | what it printed |
|---|---|
| file present | `loaded=true path=res://assets/nature/Rock_1.glb` |
| scene root | `root=Node3D children=1 meshes=1` |
| mesh | `name=Rock_1 surfaces=1 aabb=(0.004853, 0.004667, 0.008777)` |
| visibility and layer | `layers=1 visible=true` |
| material | one surface with the imported material, no shader error in the log |
| freed resource | `after_free valid=true surfaces=1` — the mesh survives the probe being freed |

The defect is only in the **MultiMesh** path: a MultiMesh uses the mesh alone and
ignores the root node's scale, so the pond rim and the falls foot row drew a
**2.6 mm pebble** at instance scale 0.55. The pixel read says it plainly: with the
raw mesh in open ground in front of a fixed camera, **0 of 2,304 samples change**;
with the mesh at a real size, **31 change** (`qa_rock_kit`, 3 checks, 0 failures).

The scale in the glTF import is not the problem: `nodes/root_scale=1.0`. The
geometry inside the glb is tiny.

## The fix

One place, so every caller gets it:

- `Scenery.rock_mesh(path, target := 0.55)` reads the first mesh, measures it and
  returns an `ArrayMesh` whose vertices are scaled so the longest side is 0.55 m.
  The pond rim (`_build_pond_rim_stones`) and the falls bank (`_rock_mesh()` in
  `island_runtime.gd`) both go through it.
- `_add_scene` in `meadow_world.gd` now measures the node **in the tree**, after
  its own scale, and lifts only what still draws smaller than 5 cm to 0.55 m.
  Measuring the mesh instead was a regression I made and then fixed: it saw the
  9 mm mesh, ignored the x100 root scale and drew **55 m boulders**. The probe
  caught it (`ROCK_GUARD ... longest=55.000`) and the corrected guard draws
  0.483 m (`Rock_1`), 0.688 m (`Rock_4`) and 0.523 m (`Rock_Moss_1`). **The guard
does not fire for any of the three rocks**, and it must not: they are already a
  real size once the root scale is counted.

No new system, no new draw call (the meshes already existed as one MultiMesh or
one scene each), no gameplay, movement, quality default or scene change.

## Which of our built pieces were invisible

| piece | was it on screen | now |
|---|---|---|
| the pond rim stones (`PondRimStones`, 22 instances, meadow) | **no** — 2.6 mm pebbles in the waterline | drawn at 0.30–0.55 m |
| the falls foot row (`FallsRidgeFoot`, 10 instances) | **no** | drawn at 0.46–0.62 m |
| the 18 loose `Rock_1` bank rocks around the pond | **yes** — the root scale made them 0.48 m | unchanged |
| the nook stone circle (9 `Rock_1`) and the gate ring (7 `Rock_4`) | **yes** | unchanged |
| the mossy boulders (5 `Rock_Moss_1`) | **yes** | unchanged |
| the falls steps and the ramp | **yes** — they are `BoxMesh` | unchanged |
| the grove kerb from 157 | **yes** — `BoxMesh` | unchanged |

The first version of this note said the loose rocks and the nook circle were
invisible. **That was wrong**: they draw from a scene root that carries the scale,
and only the two MultiMesh rings were missing.

## Stills — `docs/qa/158-rock-kit/`

| file | what it shows |
|---|---|
| `rock-raw-5mm-nothing.png` | the raw `Rock_1` mesh in open ground: nothing on screen |
| `rock-fixed-0-55m.png` | the same spot, same camera, the fixed mesh: a rock |
| `falls-steps-and-foot.png` | the falls from the chase camera; the steps and ramp draw |
| `pond-rim-chase.png` | **the view that matters**: the child on the south bank, the real chase camera looking down at the rim |
| `pond-rim-chase-east.png` | the same from the east bank |
| `pond-rim-wide.png` | straight down on the pond from 24 m, with the rim ring on |
| `pond-rim-low.png` | the pond from 13 m, looking across the water |
| `falls-foot-row-wide.png` | down on the ridge foot from 9 m |
| `falls-foot-row-low.png` | the foot row from 2 m above the path |

Each of the four wide stills has a matching `-off` frame in
`build/qa/158-wide2/`, taken with the stones hidden, and the change is counted:

| still | samples that change when the stones are hidden |
|---|---|
| `pond-rim-wide` | 26 of 2,304 (1.13 %) |
| `pond-rim-low` | 21 of 2,304 (0.91 %) |
| `falls-foot-row-wide` | 15 of 2,304 (0.65 %) |
| `falls-foot-row-low` | 15 of 2,304 (0.65 %) |

So both rings are drawn. The counts are small because 0.5 m stones seen from 9 to
24 m cover little of the frame; the pond's lily pads also crowd its edge.

## The machine

Processes at the time of the measurements, top CPU (seconds of CPU time since
start, from `Get-Process`): Freebuff 10,853, Radeon Software 9,184,
msedgewebview2 5,211, Freebuff 4,622, msedgewebview2 3,830, explorer 2,457,
syncthing 1,452, Google Drive 1,032. No Godot process, nothing of ours left over,
and I killed nothing: none of these is our process.

Measured twice in one session, 5,280 frames at Low, meadow, vsync off:

## Do the now-visible stones sit on the ground?

Measured from the built `MultiMesh` instance transforms against the terrain
height under each stone (`qa_rock_sizes`, `LEVELS` lines). Positive = floats
above the ground, negative = sunk below it.

| built piece | instances | worst float | worst sink |
|---|---|---|---|
| pond rim (`PondRimStones`) | 22 | **+0.213 m** at (-14.4, 13.8) | −0.060 m at (-21.8, 11.7) |
| pond rim, after the drop to the ground | 22 | **−0.077 m** (nothing floats) | −0.156 m at (-21.8, 11.7) |
| falls foot row (`FallsRidgeFoot`) | 10 | +0.056 m at (-7.8, 27.4) | −0.042 m at (-5.4, 27.0) |
| grove stones (`GroveEdges`, box mesh) | 18 | +0.064 m at (-9.1, 23.9) | −0.086 m at (-4.6, 29.2) |

**Worst case was a pond rim stone floating 0.21 m above the bank.** The rim stones
sat at `WATER_LEVEL + 0.24` while the bank rises away from the water, so the
stones on the high side hung in the air. The foot row and the grove stones are
within 6–9 cm, which reads as stones bedded in grass.

**Fixed:** each rim stone now sits on the ground under it, sunk 0.05 m
(`height_at` per stone). After the drop the worst float is **−0.077 m** — that is,
the highest stone's underside is 7.7 cm below the ground, so **no stone floats** —
and the deepest is **−0.156 m** at (-21.8, 11.7). Eight of the 22 stones stand
where the ground is below the waterline; those keep their foot at
`WATER_LEVEL − 0.05` instead of going under the water (`POND_RIM_GROUND
stones=22 clamped_to_water=8`).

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
- `qa_rock_sizes`: 3 checks, 0 failures (sizes, guard, ground levels).
- `qa_pond_chase`: 6 checks, 0 failures (the two chase stills).
- `qa_rock_wide_stills`: 7 checks, 0 failures (four stills, four toggles).
- Smoke `qa_third_person`: 46 checks, 0 failures (71 s, after the corrected guard).
  `POND_RIM_BUILD spots=22 mesh=yes` in the same run.

## Not proven

- The perf numbers are only comparable inside this session. If the baseline is far
  under the morning's 67 fps, the machine is still loaded and no perf claim holds.
- The falls foot row is not shown on screen in a still. The pond rim is, in
  `pond-rim-chase.png` and `pond-rim-chase-east.png`.
- No child or human review. No build: the zip and both build folders were left
  alone during the freeze.
