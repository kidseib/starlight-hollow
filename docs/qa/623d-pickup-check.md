# Piece 623d — check of all 40 meadow FunPass pickups after the bud move

Started from HEAD `0e6fbc4` (docs-only commit on top of `89fc80e`, == origin,
clean). Nothing built, no export, `godot/VERSION` and the Desktop untouched.

**Answer in one line:** 40 pickups, 39 passed at HEAD, 1 failed (`FunPickup28`,
hidden behind a birch crown because `_clear_of_props` slid it off its route),
1 fixed by `ROUTE_NUDGE := {28: 2.0}` in `fun_pass.gd`; after the fix 40/40
pass all four checks. `pickup27` and `pickup33` from 623c are unchanged.

Probe: `godot/tools/qa/qa_623d_pickups.gd` (new, evidence only, not in the
suite). Windowed run, 1280x720. It boots the real meadow and for each of the
40 `fun_pass.pickups` measures:

- **FLOOR** — first physics hit straight down below the pickup (`floor y`,
  collider name) and the pickup foot (`base.y - 0.88`) against that floor.
  Pass = the floor is `GroundCollision` (the terrain body) and the foot gap is
  0.000 for walk-in pickups, +0.720 for the 8 elevated ones (the intended
  `point.y += 0.72` aim-float) or -0.450 for the crouch-only one.
- **CLEAR** — nearest layer-1 body (the explorer's walking mask) to the orb
  centre, by sphere queries in 0.05 m steps up to 0.65 m. Layer 2 is excluded:
  it holds the pickup's own `ZapTarget` box (a StaticBody3D at the orb centre)
  and is not a walking obstacle. Pass = the distance is at least the ring
  radius (0.28 small / 0.44 big; orb radius 0.20 / 0.34).
- **REACH** — nearest spot where the explorer capsule (r 0.33, height 1.5)
  stands free on the first floor hit below it: 0.14 m rings, 24 directions.
  Pass = under 1.45 m, the walk-in pickup radius (`fun_pass.gd` line 196).
- **SEE** — a camera on the route polyline 3.0 m before the pickup's nearest
  route point, 1.5 m above the floor there, fov 70, looking at the orb. Two
  frames are rendered: the orb visible and the orb node hidden
  (`node.visible = false`, which hides its batched child). Changed pixels
  inside the orb's projected disc, divided by twice the disc (the orb bobs
  between the frames, so the diff holds the orb at A plus the orb at B), give
  the visible share of the orb. Pass = 25 % or more of the orb visible.
  Pickups under 25 % are re-measured at 1.5 m and 0.6 m before their nearest
  route point.

Details that apply to the table: `base` is the orb centre at rest
(`ground + 0.88` walking, `+ 1.60` elevated, `+ 0.43` crouch). Viewport
coordinates were mapped to pixels by the texture / viewport ratio: the window
texture is 1280x720 and the camera viewport is 1152x648.

## 1. Every pickup, before and after

There are **40** FunPass pickups in the meadow (`MEADOW_PICKUPS = 40`,
`MAX_INTERACTIONS_PER_ZONE = 40`), `route_points = 40`, `PICKUP_GAP = 12.0 m`.
The bud move `meadow-sunbeam-root` [0, 0, 4] -> [0, 0, 5.4] landed in
`b612234` (623b), the parent of 623c. **So the state before the bud move is
`dc1362f`, the parent of `b612234`**, not `b612234` itself. Both are listed:
`dc1362f` (before the bud move), `b612234` (= HEAD before this piece's nudge;
623c changed no anchor or pickup), and HEAD (after the 623d nudge).
Positions are `FunPickupN` node positions (`item.base`, orb centre at rest),
measured with the whole tree at `dc1362f` (`content.json` + `meadow_world.gd`
from that commit, then restored) and at HEAD.

| pickup | before the bud move (dc1362f) x, y, z | at b612234 / HEAD-pre-nudge x, y, z | at HEAD (89fc80e + 623d) x, y, z | slide dc1362f -> HEAD (2D) |
|---|---|---|---|---|
| `FunPickup0` | (-5.25, -0.03, 19.54) | (-5.25, -0.03, 19.54) | (-5.25, -0.03, 19.54) | 0.00 m |
| `FunPickup1` | (-0.68, 0.05, 13.97) | (-0.68, 0.05, 13.97) | (-0.68, 0.05, 13.97) | 0.00 m |
| `FunPickup2` | (2.90, 1.11, 8.47) | (2.54, 1.11, 8.71) | (2.54, 1.11, 8.71) | 0.43 m |
| `FunPickup3` | (-2.71, 0.13, 10.47) | (-3.23, 0.01, 12.93) | (-3.23, 0.01, 12.93) | 2.51 m |
| `FunPickup4` | (-5.24, -0.01, 22.23) | (-5.99, 0.04, 24.61) | (-5.99, 0.04, 24.61) | 2.50 m |
| `FunPickup5` | (0.23, -0.09, 17.84) | (2.04, -0.08, 16.12) | (2.04, -0.08, 16.12) | 2.50 m |
| `FunPickup6` | (9.21, -0.04, 9.90) | (12.66, -0.06, 6.42) | (12.66, -0.06, 6.42) | 4.90 m |
| `FunPickup7` | (15.57, 0.62, 2.58) | (13.43, 0.66, 3.85) | (13.43, 0.66, 3.85) | 2.50 m |
| `FunPickup8` | (6.37, 0.13, 9.02) | (4.22, 0.17, 10.29) | (4.22, 0.17, 10.29) | 2.50 m |
| `FunPickup9` | (-4.78, -0.07, 14.82) | (-6.93, -0.14, 16.10) | (-6.93, -0.14, 16.10) | 2.50 m |
| `FunPickup10` | (-7.37, -0.04, 20.45) | (-8.26, -0.07, 20.16) | (-8.26, -0.07, 20.16) | 0.93 m |
| `FunPickup11` | (0.77, -0.13, 19.84) | (3.27, -0.18, 19.84) | (3.27, -0.18, 19.84) | 2.50 m |
| `FunPickup12` | (16.71, 0.63, 21.18) | (9.03, 0.58, 16.20) | (9.03, 0.58, 16.20) | 9.15 m |
| `FunPickup13` | (3.29, 0.09, 12.03) | (1.38, 0.27, 10.43) | (1.38, 0.27, 10.43) | 2.50 m |
| `FunPickup14` | (-5.45, -0.05, 4.65) | (-7.37, -0.30, 3.04) | (-7.37, -0.30, 3.04) | 2.50 m |
| `FunPickup15` | (-14.98, -0.27, -3.38) | (-16.90, -0.30, -4.98) | (-16.90, -0.30, -4.98) | 2.50 m |
| `FunPickup16` | (-23.34, -0.33, -10.76) | (-25.25, -0.22, -12.36) | (-25.25, -0.22, -12.36) | 2.50 m |
| `FunPickup17` | (-26.34, 0.76, -21.85) | (-25.54, 0.75, -20.47) | (-25.54, 0.75, -20.47) | 1.59 m |
| `FunPickup18` | (-17.70, 0.03, -26.38) | (-15.81, -0.01, -28.01) | (-15.81, -0.01, -28.01) | 2.50 m |
| `FunPickup19` | (-8.91, 0.18, -34.55) | (-7.02, 0.39, -36.19) | (-7.02, 0.39, -36.19) | 2.50 m |
| `FunPickup20` | (3.01, 1.01, -39.57) | (3.05, 1.02, -39.62) | (3.05, 1.02, -39.62) | 0.06 m |
| `FunPickup21` | (8.76, -0.10, -34.05) | (10.64, -0.36, -32.41) | (10.64, -0.36, -32.41) | 2.50 m |
| `FunPickup22` | (18.70, 0.53, -25.87) | (20.58, 0.59, -24.23) | (20.58, 0.59, -24.23) | 2.50 m |
| `FunPickup23` | (27.04, 0.13, -18.65) | (27.00, 0.12, -18.61) | (27.00, 0.12, -18.61) | 0.05 m |
| `FunPickup24` | (28.48, 0.40, -7.36) | (27.93, 0.32, -4.92) | (27.93, 0.32, -4.92) | 2.50 m |
| `FunPickup25` | (21.87, -0.11, 1.89) | (20.62, -0.11, 1.86) | (20.62, -0.11, 1.86) | 1.25 m |
| `FunPickup26` | (12.16, -0.01, 2.22) | (9.66, 0.12, 2.23) | (9.66, 0.12, 2.23) | 2.50 m |
| `FunPickup27` | (-0.34, 1.26, 1.95) | (-2.83, 1.03, 1.96) | (-2.83, 1.03, 1.96) | 2.50 m |
| `FunPickup28` | (-12.03, -0.70, 2.32) | (-14.53, -0.55, 0.73) | (-16.52, -0.82, 2.29) | 4.50 m |
| `FunPickup29` | (-24.83, -0.58, 2.05) | (-25.08, -0.57, 2.11) | (-25.08, -0.57, 2.11) | 0.25 m |
| `FunPickup30` | (-22.55, -0.49, -1.81) | (-20.52, -0.42, -3.25) | (-20.52, -0.42, -3.25) | 2.50 m |
| `FunPickup31` | (-13.48, -0.18, -9.08) | (-11.44, -0.13, -10.52) | (-11.44, -0.13, -10.52) | 2.50 m |
| `FunPickup32` | (-3.41, 0.58, -15.71) | (-1.37, 0.53, -17.15) | (-1.37, 0.53, -17.15) | 2.50 m |
| `FunPickup33` | (5.79, -0.42, -22.98) | (7.82, -0.46, -24.42) | (7.82, -0.46, -24.42) | 2.50 m |
| `FunPickup34` | (16.66, -0.35, -29.61) | (18.69, -0.25, -31.05) | (18.69, -0.25, -31.05) | 2.50 m |
| `FunPickup35` | (17.13, -0.19, -33.11) | (14.70, -0.33, -32.54) | (14.70, -0.33, -32.54) | 2.50 m |
| `FunPickup36` | (5.81, -0.38, -30.09) | (3.37, -0.30, -29.53) | (3.37, -0.30, -29.53) | 2.50 m |
| `FunPickup37` | (-0.69, 0.53, -22.65) | (-1.01, 0.53, -20.17) | (-1.01, 0.53, -20.17) | 2.50 m |
| `FunPickup38` | (-1.27, -0.21, -10.43) | (-1.58, -0.19, -7.95) | (-1.58, -0.19, -7.95) | 2.50 m |
| `FunPickup39` | (-3.86, -0.31, 1.16) | (-4.18, -0.28, 3.63) | (-4.18, -0.28, 3.63) | 2.50 m |

Slide summary: 28 pickups slid exactly 2.50 m from the anchor change: the
chain spawn -> mossy -> trail -> root -> spark lost 1.17 m on trail -> root
and 1.33 m on root -> spark, 2.50 m in all, so every route point after the
root moved 2.50 m back along the chain. Pickups 0 and 1 sit before the root
on the chain and did not move (0.00 m). The rest combine the 2.50 m shift
with the per-pickup shoulder, station, prop-clear and portal-clear steps:
2 = 0.43, 6 = 4.90 (also cleared off a prop), 10 = 0.93, 12 = 9.15 (station
shoulder plus the shift), 17 = 1.59, 20 = 0.06, 23 = 0.05, 25 = 1.25,
29 = 0.25, and 28 = 4.50 to its final spot (2.97 from the shift and its
1.66 m prop-clear slide, plus the 2.0 m 623d nudge).

## 2. The four checks at HEAD, after the fix

| pickup | kind | floor y | foot gap | orb above floor | nearest collider to orb centre | reach (m) | see (%) | FLOOR | CLEAR | REACH | SEE |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `FunPickup0` | walk-in, big | -0.912 | -0.000 | 0.88 | none within 0.65 m | 0.98 | 71.2 | pass | pass | pass | pass |
| `FunPickup1` | walk-in | -0.834 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 65.1 | pass | pass | pass | pass |
| `FunPickup2` | elevated | -0.493 | +0.720 | 1.60 | none within 0.65 m | 0.84 | 65.3 | pass | pass | pass | pass |
| `FunPickup3` | walk-in | -0.865 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 65.2 | pass | pass | pass | pass |
| `FunPickup4` | walk-in | -0.844 | -0.000 | 0.88 | 0.35 m ([TrunkBody]) | 0.84 | 57.6 | pass | pass | pass | pass |
| `FunPickup5` | walk-in | -0.960 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 63.7 | pass | pass | pass | pass |
| `FunPickup6` | walk-in, big | -0.940 | -0.000 | 0.88 | none within 0.65 m | 0.98 | 60.0 | pass | pass | pass | pass |
| `FunPickup7` | elevated | -0.944 | +0.720 | 1.60 | none within 0.65 m | 0.84 | 65.0 | pass | pass | pass | pass |
| `FunPickup8` | walk-in | -0.706 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 65.8 | pass | pass | pass | pass |
| `FunPickup9` | walk-in | -1.025 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 65.2 | pass | pass | pass | pass |
| `FunPickup10` | walk-in | -0.947 | -0.000 | 0.88 | 0.60 m ([@StaticBody3D@796]) | 0.84 | 65.0 | pass | pass | pass | pass |
| `FunPickup11` | walk-in | -1.062 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 70.5 | pass | pass | pass | pass |
| `FunPickup12` | elevated, big | -1.024 | +0.720 | 1.60 | none within 0.65 m | 0.98 | 68.0 | pass | pass | pass | pass |
| `FunPickup13` | walk-in | -0.612 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 66.2 | pass | pass | pass | pass |
| `FunPickup14` | walk-in | -1.184 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 64.9 | pass | pass | pass | pass |
| `FunPickup15` | walk-in | -1.176 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 65.1 | pass | pass | pass | pass |
| `FunPickup16` | walk-in | -1.100 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 46.7 | pass | pass | pass | pass |
| `FunPickup17` | elevated | -0.849 | +0.720 | 1.60 | none within 0.65 m | 0.84 | 65.2 | pass | pass | pass | pass |
| `FunPickup18` | walk-in, big | -0.885 | -0.000 | 0.88 | none within 0.65 m | 0.98 | 71.8 | pass | pass | pass | pass |
| `FunPickup19` | walk-in | -0.489 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 69.8 | pass | pass | pass | pass |
| `FunPickup20` | walk-in | 0.141 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 70.0 | pass | pass | pass | pass |
| `FunPickup21` | walk-in | -1.239 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 65.3 | pass | pass | pass | pass |
| `FunPickup22` | elevated | -1.014 | +0.720 | 1.60 | none within 0.65 m | 0.84 | 63.2 | pass | pass | pass | pass |
| `FunPickup23` | walk-in | -0.757 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 65.3 | pass | pass | pass | pass |
| `FunPickup24` | walk-in, big | -0.559 | -0.000 | 0.88 | none within 0.65 m | 0.98 | 71.3 | pass | pass | pass | pass |
| `FunPickup25` | walk-in | -0.994 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 70.6 | pass | pass | pass | pass |
| `FunPickup26` | walk-in | -0.765 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 38.6 | pass | pass | pass | pass |
| `FunPickup27` | elevated | -0.571 | +0.720 | 1.60 | none within 0.65 m | 0.84 | 66.6 | pass | pass | pass | pass |
| `FunPickup28` | walk-in | -1.698 | -0.000 | 0.88 | 0.55 m ([@StaticBody3D@408]) | 0.98 | 32.3 | pass | pass | pass | pass |
| `FunPickup29` | walk-in | -1.454 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 62.4 | pass | pass | pass | pass |
| `FunPickup30` | walk-in, big | -1.305 | -0.000 | 0.88 | none within 0.65 m | 0.98 | 65.8 | pass | pass | pass | pass |
| `FunPickup31` | walk-in | -1.007 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 65.0 | pass | pass | pass | pass |
| `FunPickup32` | elevated | -1.073 | +0.720 | 1.60 | none within 0.65 m | 0.84 | 64.2 | pass | pass | pass | pass |
| `FunPickup33` | walk-in | -1.339 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 72.8 | pass | pass | pass | pass |
| `FunPickup34` | walk-in | -1.130 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 64.9 | pass | pass | pass | pass |
| `FunPickup35` | walk-in | -1.212 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 73.1 | pass | pass | pass | pass |
| `FunPickup36` | walk-in, big | -1.184 | -0.000 | 0.88 | none within 0.65 m | 0.98 | 71.5 | pass | pass | pass | pass |
| `FunPickup37` | elevated | -1.070 | +0.720 | 1.60 | none within 0.65 m | 0.84 | 65.4 | pass | pass | pass | pass |
| `FunPickup38` | walk-in | -1.071 | -0.000 | 0.88 | none within 0.65 m | 0.84 | 65.3 | pass | pass | pass | pass |
| `FunPickup39` | crouch | -0.710 | -0.450 | 0.43 | 0.45 m ([GroundCollision]) | 1.12 | 61.4 | pass | pass | pass | pass |

Failures at HEAD before the 623d fix: **1 of 40 — `FunPickup28`**: SEE 0.0 %
from the route 3 m before (3.0 % at 1.5 m, 70.7 % at 0.6 m). It sat at
(-14.532, -0.554, 0.730), 1.60 m off its route point (-14.875, 2.330): the
route point is on the pond's edge guard (`PondEdgeGuard`), `_clear_of_props`
slid it 1.66 m south, and it landed under a birch crown with the trunk next
to it — hidden from the route until the child is almost on top of it (and
take by walk-in at 1.45 m). It was also a miss before the bud move: at
(-12.027, -0.698, 2.320) it sat at the pond rim (`PondRim23`, 0.35 m) and
read SEE 10.7 %. So this is an old weak spot made worse by the slide.

For reference, the same four checks at `dc1362f` (before the bud move) fail
on 4 of 40: pickup 3 (SEE 18.8 %, `@StaticBody3D@170` at 0.30 m), pickup 5
(SEE 0.0 %), pickup 6 (CLEAR 0.35 m < ring 0.38 m), pickup 28 (SEE 10.7 %).
The bud move fixed 3, 5 and 6 and broke none; pickup 28 stayed broken and
got worse.

Values close to a limit (all pass): pickup 4 — `TrunkBody` 0.35 m from the
orb centre (orb 0.20, ring 0.28: 0.07 m spare), SEE 57.5 %; pickup 10 — a
StaticBody3D 0.60 m, SEE 65.0 %; pickup 26 — SEE 38.6 % (grass in front);
pickup 39 — the crouch orb sits 0.43 m above the floor, `GroundCollision` at
0.45 m (0.02 above the orb's own 0.27 vertical semi-axis: it grazes the
grass, intended), REACH 1.12 m; pickup 28 after the fix — `@StaticBody3D@408`
(bridge end) 0.55 m, SEE 32.3 %.

## 3. The fix

`godot/world/fun_pass.gd`:

- `const ROUTE_NUDGE := {28: 2.0}` — pickup index -> metres along the route
  (+ toward the next route point), meadow only (`zone_id == "meadow"`).
- `_along_route(i, metres)` — a route point moved along the route's own
  polyline, on terrain height.
- applied in `_build_pickups` right after `var point := route_points[i]`,
  before the station / bridge / shoulder / clear-of-props / clear-of-portals
  steps, so every existing rule still runs on the nudged point.

Old and new position of `FunPickup28`:

| | x, y, z (orb centre) | note |
|---|---|---|
| before the bud move (dc1362f) | (-12.027, -0.698, 2.320) | pond rim, SEE 10.7 % |
| at b612234 / HEAD before the fix | (-14.532, -0.554, 0.730) | 1.60 m off its route, in a birch crown, SEE 0.0 % |
| after the fix (HEAD) | (-16.525, -0.818, 2.286) | +2.0 m along its route; floor GroundCollision, foot gap 0.000, nearest collider 0.55 m, reach 0.98 m, SEE 32.3 % |

Why +2.0: the route scan (`S623D_SCAN`) from -4.5 m to +4.25 m in 0.25-0.5 m
steps tested a marker orb at every candidate (save the scan text in
`godot/build/qa/623d-work/scan28c.log`). On the pond side, the nearest
candidate that passes is +2.0 m along the route (the scan reads +1.75 m at
94 %, +2.0 m at 98 % for the static marker; the live orb bobbing from the
bridge deck eye gives 32 % — both pass); before the pond (-4.5 .. -3.0 m) the
candidates pass too but are 5.1-6.6 m from the old spot. Along the bridge
beyond +2.0 m the rim stones (`PondRim20`, `@StaticBody3D@408`) are closer
than the ring. The nudge moves no bud, anchor, tree, junction or other
pickup; `route_points` is unchanged.

## 4. Collection probes

- `qa_327_reach`: **128 check(s), 0 failure(s)** after the fix (walks every
  FunPass pickup, walks into walk-in ones, aims at elevated ones, crouches
  for the crouch one; log `docs/qa/623d/guards/reach.log`). Not edited.
- `qa_372_market_check`: **94 check(s), 1 failure(s)** — the same single red
  as at HEAD (`MarketLanternSpire adds no collider...`, `bodies=1`); PATH5
  hidden list `["pickup27"]` and hub arrival blocked 0 unchanged. Not edited.
- `qa_623d_pickups.gd` is the new pickup-specific probe (section 2 table).
- No probe was edited to pass.

## 5. Scan findings from 623c (now traced)

- **grove +1 pair** (86 -> 87, triangle pairs 1606 -> 1608): animated
  `grove-letter-n/s/u` letterlings. The 9.48 mm pair `letter_tile ||
  tile_front` appears on `grove-letter-n` in the 623b dump (1) and on
  `grove-letter-s` in the 623c dump (1); the letterlings sway, so the pair
  count reads 86 or 87 with the wiggle phase. All other grove line changes
  are the same animated nodes (letterling, honey_sculpt, Oddities, BonkBuddy)
  shifted by 1 cm in sample coordinates. State difference, no geometry.
- **cove -996 triangles, -3 surfaces**: the hub oddity (`IslandOddities`,
  node path `Oddities/@Node3D@9226/@MeshInstance3D@9227..9232`, the hub
  contraption that the cove-state dump holds). Per-node diff of
  `cove.json` between the 623b dump and the 623c dump: -192, -216, -288,
  -288, -12 triangles and -1 surface on three of those six meshes; no other
  node changed. The oddity's parts show or hide with its state, so the cove
  dump's triangle count depends on the state at dump time. No 623 piece.

## 6. Guards (logs `docs/qa/623d/guards/`)

| guard | mode | result |
|---|---|---|
| `qa_611_windperch` | headless, 14 s | 40 check(s), 0 failure(s) |
| `qa_490_hub_guard` | headless, 6 s | 39 check(s), 0 failure(s) |
| `island_hours_smoke` | headless, 29 s | 290 PASS / 0 FAIL; pins 407/443 (443 authored stage meshes remain, got 443) |
| `qa_327_reach` | headless, 223 s | 128 check(s), 0 failure(s) |
| `qa_feel` | windowed 1280x720, 49 s | 13 check(s), 0 failure(s) |
| `qa_579_aim_quest_objects` | windowed, 38 s | 21 check(s), 0 failure(s) |
| `qa_579_vines_pointer` | windowed, 23 s | 12 check(s), 0 failure(s) |
| `qa_599_closing_card` | windowed, 29 s | 23 check(s), 0 failure(s) |
| `qa_599_desktop_menus` | windowed, 47 s | 23 check(s), 0 failure(s) |
| `qa_541_cam_occluders` | windowed, 149 s | 11 check(s), 0 failure(s) |
| `qa_372_market_check` | windowed, 23 s | 94 check(s), 1 failure(s) |

Every red: `qa_372` "MarketLanternSpire adds no collider, Area3D, ZapTarget,
light or script" (`bodies=1`) — **existed at HEAD**, not new, unchanged.
`qa_372` state after the nudge: `AUD372_OCCLUSION_ARRIVAL targets=76 blocked=1
list=["pickup27(2)"]` (re-pin holds), `AUD372_OCCLUSION_HUB blocked=0`,
`pickups=40`. All other guards green; none moved from HEAD.

## 7. Not proven

- No hand play, no pad, touch or Ally run.
- The full 124-entry gate was not re-run.
- No perf measurement.
- The pickups were checked in the meadow only (the other four zones have none
  of the 623b/c changes; their FunPass pickups are not part of this table).
- SEE is a frozen two-frame render from one eye on the route per pickup at
  fov 70, not motion.
- REACH samples 0.14 m rings at 24 directions; a standable spot between the
  samples is not tested.
- CLEAR excludes layer 2 (zap targets), and tests colliders only; decorative
  meshes without colliders are only covered by the SEE render.
- `qa_372`'s collider-count red (`MarketLanternSpire` bodies=1) is untouched
  and stays red, as at HEAD.

## 8. Commands

```
# pickup table at HEAD (windowed); S623D_TAG labels the lines
S623D_TAG=head "$GODOT" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --path godot --script res://tools/qa/qa_623d_pickups.gd -- <out dir>
# before the bud move: the dc1362f content.json and meadow_world.gd, then restored
git show dc1362f:godot/world/adventure/content.json > godot/world/adventure/content.json
git show dc1362f:godot/world/meadow_world.gd > godot/world/meadow_world.gd
S623D_TAG=before "$GODOT" ... --script res://tools/qa/qa_623d_pickups.gd -- <out dir>
git checkout -- godot/world/adventure/content.json godot/world/meadow_world.gd
# route scan for pickup 28
S623D_SCAN="28:-4.5:-2.5:0.5;28:1.5:4.25:0.25" "$GODOT" ... --script res://tools/qa/qa_623d_pickups.gd
bash godot/build/qa/623d-work/guards5.sh   # all guards + qa_372, logs docs/qa/623d/guards
```

Files: `godot/world/fun_pass.gd` (`ROUTE_NUDGE`, `_along_route`),
`godot/tools/qa/qa_623d_pickups.gd` (new probe), `docs/qa/623d-pickup-check.md`,
`docs/qa/623d/` (guard logs).
