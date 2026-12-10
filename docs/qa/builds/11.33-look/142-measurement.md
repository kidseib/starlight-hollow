# 142 — Measurement pass: two probes, the slab by ray, regions by ray

No look value changed in this pass. No game code changed: the pass touched only
`godot/tools/qa/*.gd` and `docs/qa/`.

## 1. The two probes: same value, different camera — and the 0.228 explained

`godot/tools/qa/qa_camera_parity.gd` runs the paths in one window at the spawn,
aimed at (-5, -1, 21), and saves one PNG per path. Run `/tmp/parity2.log`.

| path | order | near-ground mean | camera at capture |
|---|---|---|---|
| A (1st) | `qa_look._shot` | 0.852 | y 0.652, rot (-0.2996, 0.5071), **fov 69.31** |
| B | child-probe order, short settle | 0.852 | y 0.670, rot (-0.2996, 0.5071), fov 70.00 |
| C | child order, long settle + ensure | 0.852 | y 0.670, fov 70.00 |
| A (2nd) | same as A | 0.852 | y 0.717, fov 70.00 |

**The 0.228 was the `FirstViewWarmupVeil`.** The child probe waited 2.5 s; the
veil is a #111321 card up for 14–16 s. Its "meadow" was the dark card. With the
same readiness wait the child probe reads `CHILD ready waited=1448` and
**0.852**, the same as the look probe.

**The camera is not identical between paths.** Between the first and the last
capture the explorer's camera rig moves the eye from y 0.652 to 0.717 and the fov
from 69.31 to 70.00, because the rig smooths toward its head target across the
20 settled frames; each path leaves it in a slightly different state.

**Byte diff (1920×1010, 7,756,800 bytes):**

| pair | differing bytes | first pixel | delta |
|---|---|---|---|
| A vs B | 1,918,441 | (0, 0) | 0.216/0.259/0.192 vs 0.196/0.231/0.165 |
| A vs C | 1,926,759 | (0, 0) | same |
| B vs C | 186,460 | (130, 0) | blue 0.294 vs 0.298 |
| **control A vs A (repeat)** | **2,340,944** | (0, 0) | 0.216 vs 0.176 |

The control is the answer to the stop-condition: **the same path run twice
differs more than two different paths do.** Byte identity cannot be used to
judge a camera path in this renderer. The region values agree exactly (0.852 in
all four), and the transform gap is 0.065 m of eye height and 0.7° of fov, from
the rig's smoothing. A future capture can hold the camera for the capture frame
(set it after the settle and capture on the next drawn frame, with no physics
tick between); this pass did not build that.

## 2. The slab pixel rays

Four points on the pale card in the 0.852 spawn frame, unprojected and cast
(`/tmp/rays3.log`):

| point | uv | hit | material | distance |
|---|---|---|---|---|
| slab-1 | 0.50, 0.70 | `/root/SunbeamMeadow/@Node3D@74/Ground` | **ShaderMaterial** | 2.91 m |
| slab-2 | 0.15, 0.80 | `Ground` | ShaderMaterial | 3.07 m |
| slab-3 | 0.85, 0.75 | `Ground` | ShaderMaterial | 3.65 m |
| slab-4 (top edge) | 0.50, 0.45 | `Ground` | ShaderMaterial | 7.64 m |
| **grass-found** | 0.663, 0.354 | `Ground` | ShaderMaterial | **19.68 m** |

The physics ray meets the terrain collider, and the terrain body's sibling
`Ground` carries `meadow_ground.gdshader`. The grass point found by scanning for a
green pixel whose ray meets the terrain at 19.68 m has rgb (0.33, 0.37, 0.14);
the slab patch is **flat pale yellow**. So the slab **is the terrain surface and
its shader**, not a stray mesh and not a lantern child.

Why the surface is flat there: the terrain builds its UVs as 0..1 across the
whole 96 m map, so one texture tile spans the entire map and the near ground
samples one texel. The far ground at 19.68 m is green because the same texture
varies across metres — not because the geometry differs.

An experiment with world-scale UVs (`Vector2(wx, wz) * 0.16`) was run and
**reverted**: the spawn near mean stayed 0.946 to three decimals, so either the
tiling did not reach the shader or the flat wash is in the texture's near texels.
That is the next thing to test, and it is a shader/UV question, not a light one.

Visibility evidence, now valid: hiding `StarlightLanternSky` clears the card, but
hiding any of its 28 children, or any leaf mesh inside `NextReturnLanterns`, moves
the region by **+0.000**. So the card is not a child of that group; it is the
ground, and the whole-group hiding test was confounded by something else in the
group (its removal changes the picture in another way). The record does not claim
more than the rays show.

## 3. Regions from rays

`godot/tools/qa/qa_ray_regions.gd`, 32×18 rays per frame, 400 m, layer 1, all rows
from one run (`/tmp/rays3.log`):

- **no hit → sky**, so an awning can never be counted as sky;
- a hit on a collider whose path names the terrain within 6 m → near ground, past
  6 m → far ground;
- anything else → scenery.

| frame | near | far | sky | scenery | near ÷ sky |
|---|---|---|---|---|---|
| `meadow-01-spawn` | 0.946 / 266 | 0.577 / 120 | 0.532 / 148 | 0.346 / 42 | 1.78 |
| `meadow-02-market-8m` | 0.306 / 68 | 0.330 / 71 | 0.325 / 245 | 0.442 / 192 | 0.94 |
| `meadow-03-market-4m` | 0.248 / 54 | 0.312 / 82 | 0.339 / 225 | 0.414 / 215 | 0.73 |
| `meadow-04-market-counter` | 0.247 / 22 | 0.389 / 71 | 0.528 / 175 | 0.440 / 308 | 0.47 |
| `meadow-06-bridge-pond` | 0.380 / 30 | 0.404 / 129 | 0.305 / 311 | 0.307 / 106 | 1.25 |
| `meadow-07-trunk-8m` | 0.262 / 42 | 0.323 / 76 | 0.477 / 330 | 0.378 / 128 | 0.55 |
| `meadow-05-ledge-below` | none / 0 | none / 0 | 0.566 / 329 | 0.421 / 247 | 0.00 |

Every Meadow frame has real sky pixels; the ledge frame has **no** near or far
ground rays, so it prints zero and cannot carry a floor ratio.

Reading: the floor is darker than the sky at 4 m, the counter and the trunk
(0.73, 0.47, 0.55); about level at 8 m (0.94); brighter at the bridge (1.25),
where the "sky" is the bright water-side horizon. At the spawn the near ground is
1.78× the sky: the flat shader wash is the reason.

## 4. The trunk stand

`meadow-07-trunk-8m` stands at (0, 12) and looks at (0, 3.2, 4). The ray from the
eye to the trunk's aim point reports **no hit** (`MASK_TRUNK ... trunk_hit=sky`),
so the physical distance is given by the stand geometry: **8.38 m** eye to aim
point (straight line). The trunk body has no collider on that line, so the ray
does not prove the distance; the frame shows the foot flare, roots and bark
strips, and the earlier 2.2 m stand is why the market frame photographed a wall.

## 5. Not proven

- Byte-identical capture: impossible to use as a gate here (control A/A differs in
  2.34 M bytes). The camera also drifts 0.065 m and 0.7° across paths. Fix named,
  not built.
- Why the UV tiling did not change the near mean: not measured.
- The trunk distance by ray: the ray missed, so the number is geometry.
- No further look claim is made from any band; the ray ratios above stand on
  their own.
