# 140 — the Meadow's value structure, measured by region

## 1. The mystery Ground mesh

Dump: `docs/qa/140-scene-tree.txt` (2974 lines, from `qa_scene_dump.gd`).

`/root/SunbeamMeadow/@Node3D@74/Ground` is **the world's own terrain** — the
`MeadowWorld.terrain` mesh, built in code with `SurfaceTool` (so `mesh` has no
path) and given `res://world/meadow_ground.gdshader`. It is **not** a second
ground, and it is not unshaded: it uses the meadow ground shader.

The pale slab above it is **not the ground at all**. Proof: setting the shader's
`ALBEDO` to `vec3(0.10, 0.25, 0.10)` left the slab exactly as pale
(`/tmp/lookT.log`, spawn mean 0.714, ground region 0.852), and hiding the
`StarlightLantern` node revealed the real meadow — grass, texture, the Star Tree
(`/tmp/lant1.log`, image `/tmp/l1.png`). So the slab is part of the
**StarlightLantern** object at the spawn, drawn in front of the camera; the rays
pass through it and hit the ground behind (four of five spawn rays hit `Ground`;
the bottom ray hits `StarlightLanternSky` at 29 m).

Which child of the lantern draws it is **not yet found**; the node is large and
built in several parts. The defect is named and the next pass starts from the
lantern, not the ground.

The ground shader carries the intended fix anyway: `ground_tint` now 0.52 and a
large-scale patch from the detail texture, so the world's own terrain is darker
and varied wherever it is seen without the lantern in front.

## 2. The three values and the settings

| step | target mean brightness |
|---|---|
| sky | 0.55 |
| middle distance | 0.50 |
| near shadow | 0.30 and below |

Set in `godot/world/meadow.tscn`:

| setting | before | after |
|---|---|---|
| sky top | (0.26, 0.57, 0.80) | (0.19, 0.42, 0.68) |
| sky horizon | (0.84, 0.88, 0.96) | (0.74, 0.80, 0.92) |
| sun colour | (1.00, 0.89, 0.74) | (1.00, 0.86, 0.66) |
| sun energy | 0.78 | 0.66 |
| ambient colour | (0.94, 0.82, 0.68) | (0.78, 0.86, 0.92) |
| ambient energy | 0.52 | 0.62 |
| ambient sky contribution | 0.42 | 0.55 |
| tonemap exposure | 0.94 | 0.88 |

One warm key (the sun), a cool sky ambient for the fill, no second sun. The
ambient rises so the shadowed foliage lifts; the sky and the exposure drop; the
ground albedo drops so the floor cannot win.

## 3. Region means, before and after

Regions: near ground = bottom 10% of the frame, middle = rows 40–50%, sky = top
8%, each the centre 60% of the width. Before = the `look13` frames in
`docs/qa/frames/`; after = `look16`. Both measured with the same tool
(`regions.ps1`, 120 samples per region).

| frame | ground | middle | sky | ground ÷ sky |
|---|---|---|---|---|
| `meadow-01-spawn` before | 0.850 | 0.752 | 0.560 | 1.52 |
| `meadow-01-spawn` after | 0.850 | 0.738 | 0.556 | 1.53 |
| `meadow-02-market-8m` before | 0.376 | 0.489 | 0.452 | 0.83 |
| `meadow-02-market-8m` after | **0.327** | 0.488 | 0.452 | **0.72** |
| `meadow-03-market-4m` before | 0.356 | 0.472 | 0.362 | 0.98 |
| `meadow-03-market-4m` after | **0.259** | 0.465 | 0.362 | **0.72** |
| `meadow-04-market-counter` before | 0.454 | 0.554 | 0.334 | 1.36 |
| `meadow-04-market-counter` after | 0.449 | 0.554 | 0.334 | 1.34 |
| `meadow-05-ledge-below` before | 0.393 | 0.600 | 0.480 | 0.82 |
| `meadow-05-ledge-below` after | 0.392 | 0.600 | 0.480 | 0.82 |
| `meadow-06-bridge-pond` before | 0.377 | 0.386 | 0.239 | 1.58 |
| `meadow-06-bridge-pond` after | 0.372 | 0.386 | 0.236 | 1.58 |

What the numbers say:

- **Market: fixed.** The floor went from 0.376 to 0.327 at 8 m and from 0.356 to
  0.259 at 4 m; the floor ÷ sky ratio is now 0.72 in both, so the floor is
  clearly darker than the sky. Those are the frames where the ground is visible.
- **Spawn: the region is not ground.** 0.850 is the lantern slab in front of the
  camera, unchanged because it is not lit by the plan at all (it is a pale
  object at the spawn). When the lantern is hidden the same view reads as the
  meadow.
- **Counter and bridge: the region is not ground either.** At the counter the
  bottom 10% is the counter's wood (0.45); at the bridge it is the water and its
  reflections (0.37). The sky is darker there because the frames look down.
- **Ledge: unchanged** (0.39 ground, 0.48 sky).

## 4. What was not done

- The Star Tree trunk's taper, bark variation and root silhouette: not done.
- The canopy lift: the ambient change is in, but the bridge frame's sky and
  canopy are unchanged to two decimals, so the step is not achieved yet.
- The lantern's pale slab child: not found, so not fixed.
