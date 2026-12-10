# 143 — The near ground at the spawn: what the numbers say

One goal: the near ground stops being the brightest thing in the spawn frame. The
steps were to be measured one at a time. **Step 1 did not move the number, and
the measurement also named the surface, so the pass stopped there** — steps 2–4
were not built, because a change that cannot move the reading is not worth
stacking.

## Step 1 — relief: built, measured, no effect

`MeadowWorld.relief_at()` adds three soft sines (0.30 + 0.20 + 0.14 m, wavelengths
about 6, 9 and 15 m) and damps them to zero from 2 m to 5.5 m away from the
nearest path centre, so the walked path stays flat. `height_at()` adds it, and
`_normal_at()` differentiates `height_at`, so the normals are the real surface.

| reading | before relief | after relief |
|---|---|---|
| `meadow-01-spawn` near mean (ray mask) | 0.946 / 266 | **0.946 / 266** |
| `meadow-01-spawn` near ÷ sky | 1.78 | **1.81** |
| `meadow-02-market-8m` near | 0.306 | 0.306 |
| `meadow-07-trunk-8m` near | 0.262 | 0.257 |
| ray distance at slab-2 | 3.07 m | 3.15 m |

The distances move, so the geometry changed and the rays meet the new rolls. The
**colour does not move at all**: 0.946 to three decimals. A surface that changes
shape, keeps the same UV, and renders the identical value is not being shaded by
geometry.

## What the surface is

Both a physics ray and a triangle ray at the four slab points reach the same
node, on the same material:

```
MESH_PIXEL (0.50, 0.70) -> /root/SunbeamMeadow/@Node3D@74/Ground  ShaderMaterial  2.91 m
MESH_PIXEL (0.15, 0.80) -> .../Ground  ShaderMaterial  3.15 m
MESH_PIXEL (0.85, 0.75) -> .../Ground  ShaderMaterial  3.65 m
MESH_PIXEL (0.50, 0.45) -> .../Ground  ShaderMaterial  7.65 m
MESH_PIXEL (0.663, 0.354) -> .../Ground  ShaderMaterial 19.74 m   (green pixel)
```

`Ground` carries `meadow_ground.gdshader`. Its textures are real, not missing:
`meadow_ground.png` 2048², mean brightness 0.618; `meadow_detail.png` 2048², mean
0.558. So the flat wash is not a blank texture either.

## The fault is not in the terrain surface

Three measurements rule the terrain out as the cause of the wash:

1. **Shape**: the relief changes the hit distance and not the colour.
2. **UV**: the 142 pass changed the UV scale and the near mean stayed 0.946.
3. **Material**: the textures are real and are the same for the green far ground
   and the pale near ground.

A fourth candidate is open, not claimed: **an unshaded billboard in front of the
ground**. The scene holds 20 `Sprite3D` nodes, all `shaded=false`, and the
lantern builds two by hand: `halo_sprite.pixel_size = 0.15` and
`shaft_sprite.pixel_size = 0.19` on a gradient texture, with `modulate` alpha 0.48
and 0.38 and a warm cream colour. A 512² texture at 0.15 m per pixel is a 77 m
quad; it ignores light (`shaded=false`), has no triangles a mesh ray can see and
no collider a physics ray can see. That is the only shape of object in the scene
that matches all four facts.

The probe written to test it (`qa_glow_test.gd`) measured the wrong camera
(0.232, the same failure mode as the earlier veil run), so it is **not** evidence
either way. It is committed as an unfinished probe, not as a result.

## Result against the target

Target: spawn near ÷ sky at or below 0.85. Actual: **1.81**. Step 1 failed to move
it, the surface is named, and the remaining suspect is a light billboard, not the
terrain. **No `11.33-look` stamp.**

## What should happen next

Hide the two lantern sprites only, at the spawn stand, and read the near mean with
the same mask. If it falls, the fault is the halo's size and depth behaviour, and
the fix is its `pixel_size`, its `no_depth_test` state or a distance limit — one
line in `starlight_lantern.gd`, not a terrain change.

No walking number, ledge geometry, bridge or path was edited; the relief is
damped to zero on the path.

## The relief was reverted

The full suite with the relief in place: **SUITE FAILED: 2 script(s)** —
`first_sixty` and `island_hours`, the second with
`FAIL: The explorer capsule sweeps through the hourglass` (`/tmp/suite-143.log`,
`godot/build/qa/suite-143/island_hours.log`). The relief moves the ground under
props, and the hourglass sweep depends on the exact floor height.

Relief that does not move the number and breaks a test is not worth keeping, so
`godot/world/meadow_world.gd` was restored to its committed state (`git checkout`).
Both tests then pass on their own:

```
first_sixty   exit 0
island_hours  exit 0  PASS: The island exposes the bench target for real-ray checks
```

The game code is therefore unchanged from the green suite in `142` (52/52), and no
look value changed in this pass.
