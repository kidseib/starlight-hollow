# 146 — The bridge canopy step, measured

The old number: at (-16, -1, 22), eye 1.45 m, under `CommonTree_2`, the near
canopy read 0.409 and the middle 0.325 with the sky at 0.519. Near leaves looked
brighter than the leaves behind them. That was the box mask, and the box mask
counts air.

## What the split says

`tools/qa/qa_canopy_step.gd` shoots the same frame twice at that stand, once with
every tree hidden. A band pixel that changes is a leaf; a band pixel that stays is
whatever the canopy let through. Same stand, same 32×18 grid, same 6 m / 30 m
bands. Final run, `/tmp/canopystep9.log`:

| band | mean | leaf pixels | through the holes | hole share |
|---|---|---|---|---|
| near | 0.372 | **0.217** (78 px) | 0.458 (140 px) | **64%** |
| middle | 0.389 | **0.254** (42 px) | 0.474 (66 px) | 61% |
| sky | ~0.52 | — | — | — |

The **near leaf pixels are darker than the middle leaf pixels** (0.217 vs 0.254).
Hiding the near tree raises the frame mean, so its leaves are darker than what
they cover. The near band's brightness comes from what shows through the crown,
not from bright leaves.

Caveat, measured: the split uses a pixel-difference threshold of 0.012 (summed
RGB). Thin and anti-aliased edges flip class with tiny light changes, so the leaf
count moved 111 → 78 and the near leaf mean 0.243 → 0.217 between two runs of the
same tree. The ordering (near < middle) held in every run, but the exact values
are not stable to ±0.03. A mesh-triangle hit test would remove that noise.

## Why it is not the material or the sun

- Every leaf surface is the same material: `StandardMaterial3D` named `Green`,
  albedo (0.2933, 0.3839, 0.2424), **metallic 0.40**, roughness 0.42, cull back,
  no texture, no vertex colour, `unshaded=false`. 15 unique leaf materials, all
  metallic 0.40 / roughness 0.42. Near and middle cards share them.
- Turned to metallic 0.0 and roughness 0.95 on the live materials: near leaf
  pixels 0.217 → 0.236, middle 0.254 → 0.259. A further 18% albedo darkening
  moves near to 0.204 and middle to 0.219 — it darkens both bands, so it cannot
  make the step.
- One main directional light at run time: direction (0.73, -0.31, -0.61),
  pitch −18°, yaw 130°, energy 0.78, **shadows off**. The leaf surface's 590
  triangles have 94 up, 116 down and 380 side normals, so the cards point every
  way; there is no near set "facing the sun" whose brightness differs.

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

The suite is headless and never fires `frame_post_draw`, so this probe is a
windowed tool, not a suite entry. A headless guard needs the mesh-triangle hole
share; that is the next pass.

## Frame rate

Two `Engine.get_frames_per_second()` samples from the windowed run read 56.0 and
8.0. The second is clearly wrong (the window was obscured), and neither is a
sustained test. **The 45 fps floor was not confirmed this turn.**
