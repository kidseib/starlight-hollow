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

The next narrowing: hiding the whole `StarlightLanternSky` group (28 children)
clears the slab and shows the meadow with the Star Tree (`/tmp/sky1.log`, image
`/tmp/s1.png`), so the pale slab is one of that group's meshes, and the bottom
ray names `@MeshInstance3D@1867`. The exact child is not yet found, so nothing
in the game was changed for it.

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

These are the **look16** numbers (one light step older than §6). Range and colour counts (whole frame) are from `/tmp/look13.log` (before) and
`/tmp/look16.log` (after); the after frames are committed in
`docs/qa/frames/after/`. The region tool is `godot/tools/qa/windows/regions.ps1`.

| frame | range before→after | colours before→after | ground | middle | sky | ground ÷ sky |
|---|---|---|---|---|---|---|
| `meadow-01-spawn` | 0.857→0.858 | 141→143 | before 0.850 / 0.752 / 0.560 | 1.52 | after **0.850 / 0.738 / 0.556** | 1.53 |
| `meadow-02-market-8m` | 0.896→0.896 | 113→118 | before 0.376 / 0.489 / 0.452 | 0.83 | after **0.327 / 0.488 / 0.452** | **0.72** |
| `meadow-03-market-4m` | 0.900→0.900 | 123→128 | before 0.356 / 0.472 / 0.362 | 0.98 | after **0.259 / 0.465 / 0.362** | **0.72** |
| `meadow-04-market-counter` | 0.842→0.850 | 121→124 | before 0.454 / 0.554 / 0.334 | 1.36 | after **0.449 / 0.554 / 0.334** | 1.34 |
| `meadow-05-ledge-below` | 0.814→0.832 | 118→118 | before 0.393 / 0.600 / 0.480 | 0.82 | after **0.392 / 0.600 / 0.480** | 0.82 |
| `meadow-06-bridge-pond` | 0.839→0.851 | 117→119 | before 0.377 / 0.386 / 0.239 | 1.58 | after **0.372 / 0.386 / 0.236** | 1.58 |

What the numbers say:

- **Market: fixed.** The floor went from 0.376 to 0.327 at 8 m and from 0.356 to
  0.259 at 4 m; the floor ÷ sky ratio is now 0.72 in both, so the near floor is
  clearly darker than the far region. Caveat: the probes' top ray at 0.82 of the
  frame already hits `Ground` at 3.5 m in these frames, so the top 8% is more
  likely the far hillside than open sky. The honest claim is therefore **the
  near floor is darker than the far ground**, not "darker than the sky".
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

## 5. The child table (docs/qa/141-lantern-children.md)

The child probe was aimed at the defective frame (camera at eye height, look
point (-5, -1, 21)) and hides each of the 28 children in turn. **The experiment
is inconclusive:** every child moves the near-ground region by 0.000 and the
baseline is 0.228, while the look probe reads 0.852 at the same stand. The two
probes do not produce the same picture (the look probe waits on the view veil and
20 drawn frames), so the table cannot name the slab. Defect 1 is **not resolved**
and nothing in the game was changed for it.

## 6. The sky measurement, corrected

The sky band is now placed from the camera, not guessed: the horizon row is the
screen row of a far point at eye height, and the band is the 10% strip just above
it. Every `LOOK` line prints `horizon=` and `skyrect=` so the rectangle can be
checked by eye.

Computed by `_horizon_row` (a far point at eye height) and read with `_region`
on the look18 frames, the current build. The values are **above-horizon bands**,
not proven sky (§6 caveat).

| frame | horizon row | band rect (x, y, w, h) | band | ground | ratio |
|---|---|---|---|---|---|
| `meadow-01-spawn` | 0.296 | 0.20, 0.17, 0.60, 0.10 | 0.513 | 0.852 | 1.66 |
| `meadow-02-market-8m` | 0.500 | 0.20, 0.37, 0.60, 0.10 | 0.425 | 0.352 | 0.83 |
| `meadow-03-market-4m` | 0.479 | 0.20, 0.35, 0.60, 0.10 | 0.461 | 0.311 | 0.67 |
| `meadow-04-market-counter` | 0.495 | 0.20, 0.36, 0.60, 0.10 | 0.576 | 0.451 | 0.78 |
| `meadow-06-bridge-pond` | 0.568 | 0.20, 0.44, 0.60, 0.10 | 0.368 | 0.377 | 1.02 |
| `meadow-05-ledge-below` | 0.566 | 0.20, 0.44, 0.60, 0.10 | 0.581 | 0.394 | 0.68 |

**No frame in this set proves a ground-to-sky ratio.** At the bridge the strip
above the horizon is canopy. At the market the strip at 8 m is the red awning and
the brown roof, at 4 m the orange awning, and at the counter the canopy and the
white card. The project point only says the band is above the horizon, not that
nothing stands in front of it. A band must be proven by a ray that misses every
object in it before it can carry the word sky; that is the next measurement, and
no ratio above is claimed as sky.

The near-ground and middle rectangles are fixed: ground (0.20, 0.88, 0.60, 0.10)
and middle (0.20, 0.40, 0.60, 0.10); the probe prints them with the band.

## 7. The pond canopy and the Star Tree trunk

- **Canopy: not achieved.** The bridge's middle (near foliage) is 0.386 and its
  measured band above the horizon is 0.368 — but that band is leaves, so the
  "three steps" cannot be shown in this frame. Lifting the shadow side more would
  need the band to be real sky, which this stand does not have.
- **Trunk: partly done.** The Star Tree gains a foot flare, four bark strips of
  different values and five roots (`_dress_star_tree`). They sit below the eye in
  the 8 m frame, and that frame's left half is the trunk at **2.2 m from the
  camera** (the stand is beside the tree), so no dress can clear the frame there.
  The trunk's silhouette is improved for views that see its foot.

## 8. Stamp

**No `11.33-look` stamp.** Defect 1 (the pale slab) is unresolved and defect 3
(the canopy against a real sky) is not measurable at its stand. Per the brief, a
look build is stamped only when all four land.
