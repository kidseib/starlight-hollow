# 652 - Cove jetty walk collider

Piece 652 on `godot-development` at `4939fb1` (build 11.116 docs). Fixes
the Cove jetty, which had no walk collider. `qa_356_cove_check` is not a gate
entry: it is a windowed probe in `scripts/probes.sh`. It read 90 checks / 1
failure on every build since the coast pass, but that red was not the missing
walk collider: it was `CoveJetty adds no collision body` failing on the
pre-existing `CameraOccluder` body (layer 128), so the probe would have stayed
red with no walk body, and it did not assert the walk collider. The probe's
`CoveJetty` check is now a strict whitelist (one `CoveJettyDeck` box on layer 1
plus the camera occluder); see the probe edit section.
VERSION is not bumped; nothing is exported; the change is in the dev project
only.

## What was wrong (probe first, before any edit)

`docs/qa/652/logs/before-qa_356.log` / `-stderr.log` (windowed 1200x690, dev
project):

- `QA qa_356_cove_check: 90 check(s), 1 failure(s), 30 s`, exit 1.
- The one FAIL: `ERROR: FAIL: CoveJetty adds no collision body` at
  `tools/qa/qa_356_cove_check.gd:127`.
- The jetty's only body was already `CameraOccluder` (StaticBody3D, layer 128,
  ConcavePolygonShape3D, the mesh's own triangles, camera query only). No layer-1
  body: the child walked through the boards.

`docs/qa/652/logs/before-walk-1200x690.log` (same script as the proof run, on the
pristine tree): jetty bodies 1 (`CameraOccluder`), island collision objects 282,
shapes 333; stances: land_end feet 0.165 (above deck -0.145), mid -0.933, far
end -0.968, `stood_on_jetty=false` at all three, 14 checks / 8 failures. The
child sank through the deck and was then held on the shore slope by `RimWall`.

## The deck body (read from the jetty's own mesh)

`world/adventure/island_runtime.gd`, `_add_cove_read_356()` and new
`_add_cove_jetty_deck()`:

- The jetty is still the same `cove-jetty.glb` at the same place, yaw and scale
  (`(4.0, 0.45, -50.0)`, PI * 0.5, 1.0), same material, same shadow setting.
  Nothing moved, resized or restyled.
- `_add_cove_jetty_deck()` reads the loaded `ArrayMesh`: every triangle whose
  normal points up (`n.y > 0.9`) is grouped by height in 1 cm steps; the level
  with the largest upward area is the deck top, and the faces at that level give
  the footprint. No deck number is typed in.
- Result on this mesh: 2,160 triangles, deck top at local y -0.14 (24.92 m2 of
  upward faces), world top **0.310**, world x **[2.82, 5.18]**, world z
  **[-55.94, -44.06]** -> 11.88 m long, 2.36 m wide, **1.810 m above the sea**
  (sea y -1.500).
- One `StaticBody3D` named `CoveJettyDeck` (layer 1, mask 0) is added under the
  jetty node, with one `CollisionShape3D` holding one `BoxShape3D`
  11.88 x 0.30 x 2.36 m. Its top face sits exactly on the deck plane (0.310) and
  its footprint is the deck faces' own extent (0.005 m print rounding only).
- Posts and the small raised deck fixtures (corner posts, the lamp, the low
  seat) get no collider: the deck box alone carries the child (the brief allows
  the posts only if the deck cannot carry her; it can).
- Child mask is 17 (layer 1 + BANK_LAYER 16), so layer 1 is the walk layer, same
  as the sea guard and the terrain.

## The second blocker found on the walk: the rim ribbon (extra change, flagged)

With only the deck body the child could stand at the land end but was stopped
3.2 m in, at z -47.24: the first walk run that had the deck body printed
`WALK_DBG t=60..660 pos=(3.43, 0.331, -47.24) ... slide=RimWall/RimWall_col
n=(-0.62, -0.00, 0.78)` and ended 2.81 m short of the middle (that log was
overwritten by the later passing run; the lines are quoted from its console
output, not shipped as a file). The `RimWall` is the invisible 96-heading lip
ribbon every rim-wall zone gets at boot, 5 m above and 6 m below the lip,
layer 1. The plateau-rim sea guard (`CoveSeaEdgeGuard`,
piece 508) already has "a gap on the jetty line"; the rim ribbon did not.

Change made, in the same file: `_open_cove_rim_over_jetty()` runs after the sea
guard is built and cuts the ribbon over that same free corridor:

- The corridor is measured from the sea guard's own shapes: from the deck box's
  x edges outward, the child's centre must clear every guard box grown by the
  child's radius 0.33 m. Result: free centres about x **[3.16, 6.40]** (2.82 is
  the scan start `last := from_x`, not a free centre; guard box 12's grown end
  is x 3.16) -> the ribbon is cut for x **[2.77, 6.46]** over the deck's z span
  [-55.94, -44.06] (left edge deck x 2.82 minus 0.05, right edge 6.13 plus the
  child radius 0.33).
- `_rim_clip()` clips each ribbon segment to that rectangle; the ribbon is
  rebuilt (same 96 lip points, 1 body). Left of 2.77 and right of 6.46 the
  ribbon is unchanged. In the Cove only; the words and falls ribbons never see an
  opening (default empty rect).
- Known nit: the rebuilt ribbon mesh keeps 192 unused duplicate vertices per
  zone from the old pre-span vertex buffer. They are not in any collision
  triangle, so they have no collision effect.
- Side effect, stated plainly: the strip beside the deck on its +x side
  (x 5.18..6.46 at the rim) is now passable, which is the strip the sea guard
  already leaves free; the walk uses it to come back out of the water. This is a
  change to a collider other than the jetty's deck - the one place this piece
  departs from "do not change any other collider".

## The probe edit (same count, one text)

`tools/qa/qa_356_cove_check.gd:127`: for `CoveJetty` the check now reads
`CoveJetty carries one deck collider and no other collision body`: exactly one
`CoveJettyDeck` StaticBody3D on layer 1 with one box shape, and its only other
body the pre-existing camera occluder (layer 128, meta `camera_occluder`). The
other eight coast nodes keep "adds no collision body". Check count stays 90.

## qa_356 before and after

| | checks | failures | exit | log |
|---|---|---|---|---|
| before (HEAD 4939fb1) | 90 | 1 (`CoveJetty adds no collision body`) | 1 | `logs/before-qa_356.log` |
| after | 90 | 0 | 0 | `logs/after-qa_356-1200x690.log` |

After run: `QA qa_356_cove_check: 90 check(s), 0 failure(s), 29 s`, window
1200x690, dev project.

## Hand-walk, both sizes

Script `scripts/qa_652_jetty_walk.gd` (copy run from `godot/build/qa/652-work/`,
untracked); driver `scripts/smoke-652.sh`; logs `logs/walk-1200x690.log`,
`logs/walk-1280x720.log`. It reads the deck from the mesh itself (same
largest-upward-level rule), takes the land end from the Cove ground grid, and
walks with real keys (`_turn_to` + W, SPACE jump). Every stance prints the
child's feet height (capsule bottom = origin - 0.02, read from the body shape)
above the visible deck top 0.310 and whether she stood on the deck rect.

1200x690: `WALK_VIEW viewport=1152x662 root=1200x690 window=1200x690`,
18 checks / 0 failures, 40 s, exit 0.

1280x720: `WALK_VIEW viewport=1152x648 root=1280x720 window=1280x720`,
18 checks / 0 failures, 44 s, exit 0.

The two runs print the same numbers (stance position to 0.01 m):

| stance | feet y | above deck top | stood on jetty | floor under her |
|---|---|---|---|---|
| shore approach (3.95, -41.87) | 0.608 | +0.298 | no (on the shore) | Walkable@0.605 |
| land end (3.99, -44.82) | 0.311 | **+0.001** | yes | CoveJettyDeck@0.310 |
| mid (4.00, -49.95) | 0.311 | **+0.001** | yes | CoveJettyDeck@0.310 |
| far end (4.01, -55.08) | 0.311 | **+0.001** | yes | CoveJettyDeck@0.310 |
| jump at the far end | takeoff 0.311, apex 1.457, landed 0.310 | apex **+1.147**, landed **-0.000** | yes (landed on the deck) | CoveJettyDeck@0.310 |
| back at the step-off point (4.00, -49.16) | 0.310 | -0.000 | yes | CoveJettyDeck@0.310 |
| stepped off the +x side into the water (7.57, -49.20) | -2.400 | -2.710 | no | Walkable@-2.4; **0.900 m below the sea surface (-1.500)** |
| back on deck (4.00, -44.95) | 0.311 | **+0.001** | yes | CoveJettyDeck@0.310 |

Walk route: shore -> land end -> mid -> far end -> jump -> back along the deck
to z -49.16 -> off the +x side into the water -> walk to the guard corridor ->
up the shore slope beside the deck -> round to the land end -> back onto the
deck. The jump takes off from 0.311 and lands at 0.310 on the deck. The walk
log also prints the floor profile along the jetty line (deck body from z -45 to
-55 at 0.310; terrain from -41 to -44 and -56 on).

## Smoke (dev project, `scripts/smoke-652.sh`)

| entry | result | log |
|---|---|---|
| windowed boot (1200x690, 900 frames) | exit 0, 47 lines, 0 ERROR lines, `START_WINDOW skipped=qa window=1200x690` | `logs/windowed-boot.log` |
| headless boot (900 frames) | exit 0, 45 lines, 0 ERROR lines | `logs/headless-boot.log` |
| `hit_miss` (`qa_492_hit_miss_guard`) | 36 checks / 0 failures, exit 0 | `logs/headless-qa_492_hit_miss_guard.log` |
| `third_person` (`qa_third_person`, headless) | 54 checks / 0 failures, 54 PASS lines, 31 s, exit 0 | `logs/headless-qa_third_person.log` |
| `island_hours` (`island_hours_smoke`, headless) | 290 PASS lines, "0 failure(s)", 32 s, exit 0 | `logs/headless-island_hours_smoke.log` |

stderr, as observed and not fixed (both pre-existing at 11.116):
`hit_miss`: `WARNING: 10 ObjectDB instances were leaked at exit` beside `ERROR: 2
resources still in use at exit`; `island_hours`: 3 `ERROR: LandmarkArt` authoring
lines. `third_person` stderr is empty.

## Collider and draw cost, before and after

| | before | after |
|---|---|---|
| bodies under `CoveJetty` | 1 (`CameraOccluder`, layer 128, concave mesh) | 2: `CameraOccluder` + `CoveJettyDeck` (layer 1, one BoxShape3D 11.88 x 0.30 x 2.36 m) |
| shapes under `CoveJetty` | 1 | 2 |
| island CollisionObject3D | 282 | 283 |
| island CollisionShape3D | 333 | 334 |
| jetty reveal: meshes / surfaces / verts / tris | 1 / 1 `CoveJettyVertex` / 4,282 / 2,160, shadows off | same (mesh, material and shadow untouched) |
| frame at the land-end stance | 71 draw calls, 384,261 primitives, 81 objects | 67 draw calls, 56,760 primitives, 77 objects (far end after: 60 / 50,260 / 71) |

The new collider is a StaticBody3D + BoxShape3D: it draws nothing, so the
collider's own draw cost is 0. The frame figures are not a like-for-like pair:
on the before tree the child was not standing on the deck (feet 0.165, camera
0.15 m lower) and she was stopped at the rim ribbon, so the before run never
took a far-end reading on the deck.

## Stills

`stills/jetty-land-end.png` (child at the land end, camera behind her on the
shore, the deck running out to the sea) and `stills/jetty-far-end.png` (child at
the far end, looking out to sea: the deck ends about 1 m ahead of her and the
pale headland fills the background; no shore, deck length or jetty post is in
view), both 1200x690 (the real drawing viewport 1152x662 inside the 1200x690
window), HUD hidden, captured by the walk probe at the two stances. The walk
script's turn to the land before the far-end capture did not take effect; the
walk log's next debug line after the capture reads `yaw=0.010 want=3.140`. The
before-tree captures of the same two names are in `logs/before-1200-shot/`
(child not on the deck).

## Water below the jetty and the way back

The general out-of-bounds reset (`y < -18` or radius > 56.956 m for the Cove)
returns the child to the Cove spawn in about 1 s, so walking off the jetty is
always recoverable; the seabed below z -52 is 56 deg, steeper than her 52 deg
climb.

## What is not proven

- Not run on an exported EXE in 652 (no export in this piece) - dev project
  only.
- The other 120 gate entries were not re-run in 652 or 652b. The full gate has
  125 entries; 5 of them were re-run in 652b (`qa_327_reach` reachability,
  `qa_493_zone_flow` zone_flow, `tests/zone_lift_smoke.gd` zone_lift,
  `qa_445_look_cuts_3` look_cuts_3, `qa_238_secrets` finds); the other 120 were
  not. `qa_541_cam_occluders`, `qa_359_scene` and `qa_356_cove_check` are not
  gate entries: they are in `scripts/probes.sh` only. All three were run in 652
  or 652b (see the 652b table).
- The walk proves the route it took: the land end, the full length, the far end,
  the jump, the step off the +x side and the walk back up the corridor. Other
  step-off points, other headings into the guard corridor, and the strip beside
  the deck at the rim (x 5.18..6.46) were not walked.
- The rim ribbon change is a change to a collider other than the jetty's deck
  (see above); the words and falls ribbons were not walked in this piece.

## 652b - corridor proof, strip walk and the probes that touch the Cove

`d0b3edf` is pushed to `origin/godot-development` (`4939fb1..d0b3edf`). No game
file changed in 652b; VERSION stays `godot-alpha.11.116`; no export.

### Probes run after the ribbon cut

Driver `scripts/probes-652b.sh`, logs `logs/p2-*.log`, dev project at `d0b3edf`.

| probe | how | checks / result | exit | time |
|---|---|---|---|---|
| `qa_359_scene` (AUD359, direct) | windowed 1200x690 | 24 checks, 1 failure (see below) | 1 | 14 s |
| `qa_541_cam_occluders` | headless | 11 checks / 0 failures (cove: 0 poses inside) | 0 | 71 s |
| `qa_327_reach` (gate: reachability) | headless | 128 checks / 0 failures | 0 | 220 s |
| `qa_493_zone_flow` (gate: zone_flow) | headless | 7 checks / 0 failures | 0 | 13 s |
| `tests/zone_lift_smoke.gd` (gate: zone_lift) | headless | "Zone lift smoke: 0 failure(s)" | 0 | 13 s |
| `qa_445_look_cuts_3` (gate: look_cuts_3, goes to the Cove) | windowed 1200x690 | 28 checks / 0 failures | 0 | 19 s |
| `qa_238_secrets` (gate: finds, windowed) | windowed 1200x690 | 83 checks / 0 failures | 0 | 112 s |
| `qa_652b_corridor` (new, this piece) | windowed 1200x690 | 4 checks / 0 failures | 0 | 84 s |

`qa_359_scene` (TE 359 audit probe, not a gate entry): the one failure is
`ERROR: FAIL: the probe reached its own end (no script error aborted it)`
(`qa_base.gd:159`, the completion guard). `qa_359_scene.gd` contains no
`_complete()` call at all (old pre-360 audit probe), so the guard fails on any
scene. Its 23 real checks pass and the log ends `AUD359_SCENE_DONE`, with the
scene facts unchanged: `CoveJetty exists`, `CoveJetty geometry cast_shadow is
off`, `lighthouse taller than every new prop`, `new props below lighthouse`
(new top 3.2806 at CoveNetPoles, margin 4.59). Not caused by the ribbon; not
fixed here (the ribbon is not implicated, and the brief says fix the ribbon,
not the probe).

The other numbers match the 11.116 gate run (reachability 128/0, zone_flow 7/0,
look_cuts_3 28/0, finds 83/0): no count changed because of the ribbon.

### Rim ribbons in `island_runtime.gd` (every place that builds or cuts one)

- `RIM_WALL_ZONES := ["words", "falls", "cove"]` (line 1265). Built in
  `_ready` for those three zones only, from the zone's `Walkable` mesh, by
  `_build_rim_wall()` (line 1289; call at lines 341-342). One body `RimWall`,
  layer 1, 96 lip headings.
- The 652 cut: `rim_opening` (line 1286, a `Rect2`, default empty), `_rim_clip()`
  (line 1391) clips each ribbon quad to it inside the quad loop (line 1348). With
  an empty opening `_rim_clip` returns the whole segment `[0, 1]`.
- The opening is set only in `_open_cove_rim_over_jetty()` (lines 4370-4406),
  called at the end of `_add_cove_read_356()`, which runs for the Cove only; it
  then rebuilds the Cove ribbon.
- No other file builds a rim ribbon; `world/qa_219_entry.gd` only reads
  `rim_outline`.

**words and falls also build the ribbon; their shape did not change**: the
opening is never set for them (empty rect), so every segment is emitted whole
with the same two endpoints, the same 96 lip points and the same flat triangles.

### Corridor proof (`scripts/qa_652b_corridor.gd`, `logs/p2-corridor.log`)

Window 1200x690, viewport 1152x662. Opening x [2.77, 6.46], z [-55.94, -44.06];
capsule radius 0.33 -> **passable centres x [3.10, 6.13]** (conservative at both
ends; the free corridor is about [3.16, 6.40], see the 652 section).

Rim lip outline points near the jetty (island XZ): #72 (0.00, -47.00) kept,
#73 (3.14, -47.90) **CUT**, #74 (6.00, -45.61) **CUT**, #75 (9.36, -47.08)
kept, #76 (11.90, -44.43) kept. The rim line is diagonal under the jetty (z
-47.90 at x 3.14 to -45.61 at x 6.00); the ribbon survives left of x 2.77 and
right of x 6.46 (at the cut edge, z -45.81). `to_rim` = metres landward (+) or
seaward (-) of that line at the end x. Each push holds W straight at the rim
for 2.5-6 s with real keys.

| push | start (x, z) | end (x, y, z) | feet y | above sea | to rim | crossed | stopped by |
|---|---|---|---|---|---|---|---|
| land x 2.70 | (2.64, -42.00) | (2.65, 0.544, -42.94) | 0.524 | +2.02 | +4.81 | no | CoveSeaEdgeGuard (box 12) |
| land x 2.85 | (2.87, -42.01) | (2.87, 0.535, -42.96) | 0.515 | +2.02 | +4.86 | no | CoveSeaEdgeGuard (box 12) |
| land x 6.40 | (6.25, -42.00) | (6.38, -2.947, -49.94) | -2.967 | **-1.47** | -4.16 | **yes** | in open water |
| land x 6.52 | (6.26, -42.02) | (6.38, -0.001, -45.47) | -0.021 | +1.48 | +0.30 | no | **RimWall** n=(-0.24, 0.00, 0.97) |
| water x 2.70 | (2.76, -49.31) | (2.49, -0.967, -48.06) | -0.987 | +0.51 | -0.34 | no | **RimWall** n=(-0.27, 0.00, -0.96) |
| water x 2.85 | (2.81, -49.28) | (2.84, -1.470, -48.80) | -1.490 | +0.01 | -0.98 | no | Walkable + **CoveJettyDeck** n=(0,-1,0): wedged under the deck slab (capsule top 0.010 = box underside) |
| water x 6.40 | (6.40, -49.34) | (6.37, 0.282, -44.01) | 0.262 | +1.76 | +1.76 | **yes** | up the strip onto the shore |
| water x 6.52 | (6.53, -49.29) | (6.41, -0.187, -46.15) | -0.207 | +1.29 | -0.37 | no | capsule (r 0.33) on the ribbon right of the cut at (6.54, -45.85), 0.327 m; last recorded slide collider = Walkable |
| strip x 5.95 shore -> water | (5.95, -42.04) | (5.95, -2.865, -49.92) | -2.885 | **-1.39** | -4.27 | **yes** | PASS |
| strip x 5.95 water -> shore | (5.95, -49.92) | (5.96, 0.531, -41.95) | 0.511 | +2.01 | +3.70 | **yes** | PASS |
| water x 6.05 -> shore | (6.06, -49.28) | (6.06, 0.524, -41.97) | 0.504 | +2.00 | +3.66 | **yes** | shore |

Notes on the raw x values asked for:

- On the land side at z -42 the child could not stand at x 6.40 or 6.52: the
  walk there ended at x 6.25 and 6.26 (the guard box 14 and the shore), so those
  two pushes started 0.14-0.26 m left of the asked x and steered toward it.
- x 2.70 and 2.85 (land side) are sealed by the sea guard's box 12 before the
  ribbon: that box's grown end is x 3.16, so the sea guard's jetty-line corridor
  for the child's centre is x [3.16, 6.13], and on the deck the left edge adds
  x >= 3.15. Left of the cut the ribbon itself stops her from the water side
  (x 2.70, RimWall).
- x 2.85 from the water is under the deck (deck x 2.82..5.18): the ribbon is
  cut away there (x 2.77..6.46) but the deck box's underside is the ceiling;
  she is wedged at feet -1.490 (capsule top 0.010) 0.98 m seaward of the rim.
- x 6.40 (centre) is 0.06 m inside the cut edge, inside the capsule-radius
  margin of the ribbon right of it: from the land side she slid left into the
  open span (centre <= 6.13) and reached open water; from the water side she did
  the same and reached the shore. x 6.52 (centre) is 0.06 m right of the cut
  edge: the land-side push stopped on RimWall.
- **Can she reach open water through the corridor, and where does she end up?**
  Yes. Land side at x 6.25..6.40 she ends at (6.38, -2.947, -49.94), feet
  2.967 m below datum = 1.467 m below the sea surface; the strip centre
  x 5.95 ends at (5.95, -2.865, -49.92), 1.385 m below the sea surface. That is
  open water beside and under the seaward deck; z -49.9 is 6 m in from the
  land end.

### The strip beside the deck (x 5.18..6.46) at both ends

- Strip centre x 5.95: shore (5.95, 0.523, -42.04) -> water (5.95, -2.865,
  -49.92, feet 1.385 below the sea) -> shore (5.96, 0.531, -41.95). She climbs
  out and walks in at both ends (2 PASS checks). x 6.05 and 6.40 from the water
  also reach the shore (table).
- Height of the ground along the strip (Cove grid, x 5.95): z -43: 0.35, -44:
  0.25, -45: -0.12, -46: -0.50, -47: -0.87, -48: -1.25, -49: -2.51, -50: -3.77:
  one continuous strand slope, no step or ledge; the waterline (ground -1.50)
  lies between z -48 and z -49.
- Right of the strip: from the shore at (5.99, -42.09) the child walks to
  (7.56, -0.055, -45.49), 0.79 m landward of the ribbon line (-46.29 there).
  That strand was already reachable before 652 (the sea guard's jetty-line
  corridor at the plateau rim is from piece 508; the 652 before-walk stood on
  the strand at (3.24, -47.39)). Not new. Seaward of the ribbon at x > 6.46 she
  still cannot go (water x 6.52).
- Left of the strip: from the shore the deck's land end at 0.31 (`CoveJettyDeck`
  floor at (4.64, 0.330, -46.19)).
- The one newly reachable place is the strip's own strand slope (capsule centre
  x 5.51..6.13: deck side + 0.33 on the left, guard/ribbon on the right) from
  the shore down into the water and back. No plateau, rim or ledge beyond it is
  reachable that was not reachable before.

### Still not proven

- Only the push lines above were walked; no sweep of the whole rim.
- The water-side x 6.52 stop is read from the capsule-to-ribbon distance
  (0.327 m) and the 6 s without crossing; the last recorded slide collider is
  the terrain, not RimWall. The ribbon's solidity right of the cut is recorded
  directly by the land-side x 6.52 push (RimWall).
- The terrain collision mesh deviates from the Cove ground grid in places by up
  to ~0.3 m (feet heights vs grid heights at the strip); the grid numbers above
  are the Cove's own data, not the collision surface.
- `qa_359_scene`'s completion-guard FAIL is unfixed (the probe has no
  `_complete()`); its 23 scene checks pass.
- The words and falls ribbons were not walked; their shape claim is the code
  path only (empty opening).
- No exported EXE run; the other gate entries were not re-run (only the probes
  in the table above).

## 652c - `qa_359_scene` now calls `_complete()`

Probe-only fix; no game file, no `qa_base.gd` change, no guard change, no
VERSION change, no export.

- `godot/tools/qa/qa_359_scene.gd`: added `_complete()` after the last check
  (`new props below lighthouse`) and the `AUD359_SCENE_DONE` print, where the
  checks are done; added `_allow_early_exit()` in the early-return branch
  (`not await _go("cove")`, the same pattern as `qa_238_secrets.gd`). No check
  was touched.
- Re-run windowed 1200x690, same command as 652b:
  `logs/p2-qa_359_scene.log`, `logs/p2-qa_359_scene-stderr.log` (0 bytes).
  **Exit 0; `QA qa_359_scene: 23 check(s), 0 failure(s), 15 s`**; 23 PASS lines,
  0 FAIL lines; ends `AUD359_SCENE_DONE`.
- Why 23 and not 24: in the 652b run the completion guard added a check only
  when it failed (24 = 23 real checks + 1 guard FAIL). With `_complete()` the
  guard adds no check, so the probe reports its 23 real checks. No 24th check
  exists to pass.
- Same numbers as 652b: `AUD359_NODE name=CoveNetPoles class=MultiMeshInstance3D
  children=0 geometry=1 shadow_off=true instances=3`, `AUD359_NODE name=CoveJetty
  class=Node3D children=2 geometry=1 shadow_off=true instances=`, `AUD359_SEA
  y=-1.5000 verts=672 tris=672 ...`, `AUD359_NEWTOP max=3.280625
  name=CoveNetPoles margin=4.591961`. The 23 PASS lines and every AUD359 line
  are identical to the 652b log except one pre-existing tall mesh
  (`AUD359_TALLER_ITEM i=7 name=@MeshInstance3D@2126 top=40.1303 -> 40.1354`,
  not a Cove node) and run timings. The 652b log is kept as
  `logs/p2-qa_359_scene-before.log`.
- Search for the same missing call: `docs/qa` holds 13 probes that extend
  `qa_base`; all 13 already call `_complete()`, so none is affected. In
  `godot/tools/qa` (outside `docs/qa`) 169 non-gate probes that extend `qa_base`
  have no `_complete()` call (old audit, still and capture probes), for example
  `qa_331_stills` and `qa_331_perf` (both ran in 654's probes list and each
  showed the guard FAIL: 23 PASS + 1 guard, and 6 PASS + 1 guard), and 6 guard
  fixtures (`qa_359_fixture_check_fail`, `qa_359_fixture_early_exit`,
  `qa_359_fixture_guarded`, `qa_359_fixture_unguarded`,
  `qa_360_fixture_early_exit`, `qa_361_fixture_allow_then_crash`) test the guard
  or the early-exit opt-out and have no `_complete()`. All 125 gate entries in `run_suite.sh`
  that extend `qa_base` call `_complete()` (or do not extend `qa_base`). Not
  fixed here; listed only.

