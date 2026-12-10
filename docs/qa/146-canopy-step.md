# 146 — The bridge canopy step, measured

The old number: at (-16, -1, 22), eye 1.45 m, under `CommonTree_2`, the near
canopy read 0.409 and the middle 0.325 with the sky at 0.519. Near leaves looked
brighter than the leaves behind them. That was the box mask, and the box mask
counts air.

## What the split says

`tools/qa/qa_canopy_step.gd` shoots the same frame twice at that stand, once with
every tree hidden. A band pixel that changes is a leaf; a band pixel that stays is
sky seen through the crown. Same stand, same 32×18 grid, same 6 m / 30 m bands.

| band | mean | leaf pixels | sky in the holes | hole share |
|---|---|---|---|---|
| near | 0.372 | **0.243** (111 px) | 0.506 (107 px) | **49%** |
| middle | 0.386 | **0.269** (59 px) | 0.529 (49 px) | 45% |
| sky | 0.52 | — | — | — |

The near band is 0.243 × 0.51 + 0.506 × 0.49 = 0.372. Half of it is not the tree.
The **near leaf pixels are already darker than the middle leaf pixels**
(0.243 vs 0.269). Hiding the near tree raises the frame mean (0.414 → 0.451), so
its leaves are darker than what they cover. The old 0.409 was the sky in the
crown, not bright leaves.

## Why it is not the material or the sun

- Every leaf surface is the same material: `StandardMaterial3D` named `Green`,
  albedo (0.2933, 0.3839, 0.2424), **metallic 0.40**, roughness 0.42, cull back,
  no texture, no vertex colour, `unshaded=false`. 15 unique leaf materials, all
  metallic 0.40 / roughness 0.42. Near and middle cards share them, so no
  material value can differ between the two bands.
- Turned to metallic 0.0 and roughness 0.95 on the live materials: near leaf
  pixels 0.243 → 0.236, middle 0.269 → 0.259. A 0.007 change. A further 18%
  albedo darkening moves near to 0.215 and middle to 0.219 — it darkens both
  bands, so it cannot make the step.
- One main directional light at run time: direction (0.73, -0.31, -0.61),
  pitch −18°, yaw 130°, energy 0.78, **shadows off**. The leaf surface's 590
  triangles have 94 up, 116 down and 380 side normals, so the cards point every
  way; there is no near set "facing the sun".

## The fix attempt that failed

The cause is the crown's holes, so the first fix was an occluder inside it: a
dark ellipsoid at the crown centre, shared mesh and material, shadow casting
off.

- At 68% of the crown width the tree became a dark ball: near band 0.146.
- At 30% the step held (near 0.334 < middle 0.377), but the still shows a black
  egg inside the leaves, poking through the crown at its edge.

Reverted. `meadow_world.gd` is unchanged from `fa86d61`. No material, light or
dress change is shipped.

## What is needed

Filling the holes honestly needs denser leaf cards in the kit tree (a second
inner card shell using the same leaf shapes, or a denser leaf surface), not an
occluder. That is an art change to `CommonTree_2` and its siblings, and it needs
a before/after still review at 1280×720 before it ships.

## Probe

`tools/qa/qa_canopy_step.gd` is windowed only: it reads rendered frames and
headless never fires `frame_post_draw`, so it is not a suite entry. It is the
measurement to re-run after any art change:

```
Godot_v4.7.2-stable_win64_console.exe --audio-driver Dummy --path godot \
  --resolution 1280x720 --script res://tools/qa/qa_canopy_step.gd -- /tmp/canopy
```

8 checks, 0 failures, 54 s. It asserts both bands hold at least 40 real leaf
pixels and that near leaf pixels are darker than middle leaf pixels. It also
prints the material experiments.

## Frame rate

`Engine.get_frames_per_second()` after that 54 s windowed run at 1280×720 on this
machine: **56.0**. That is a smoke reading from the measurement run, not the
project's perf route, and no gameplay or rendering code changed.
