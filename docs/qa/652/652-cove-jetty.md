# 652 - Cove jetty walk collider

Piece 652 on `godot-development` at `4939fb1` (build 11.116 docs). Fixes the last
suite red a player can feel: `qa_356_cove_check` read 90 checks / 1 failure on
every build since the coast pass because the Cove jetty had no walk collider.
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
  child's radius 0.33 m. Result: free centres x [2.82, 6.13] -> the ribbon is
  cut for x **[2.77, 6.46]** over the deck's z span [-55.94, -44.06].
- `_rim_clip()` clips each ribbon segment to that rectangle; the ribbon is
  rebuilt (same 96 lip points, 1 body). Left of 2.77 and right of 6.46 the
  ribbon is unchanged. In the Cove only; the words and falls ribbons never see an
  opening (default empty rect).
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
the far end, looking back along the deck to the land), both 1200x690 (the real
drawing viewport 1152x662 inside the 1200x690 window), HUD hidden, captured by
the walk probe at the two stances. The before-tree captures of the same two
names are in `logs/before-1200-shot/` (child not on the deck).

## What is not proven

- Not run on an exported EXE (no export in this piece) - dev project only.
- The other 123 gate entries were not re-run. `qa_359_scene`, the route probes
  that walk the Cove, and `qa_541_cam_occluders` were read but not run.
- The walk proves the route it took: the land end, the full length, the far end,
  the jump, the step off the +x side and the walk back up the corridor. Other
  step-off points, other headings into the guard corridor, and the strip beside
  the deck at the rim (x 5.18..6.46) were not walked.
- The rim ribbon change is a change to a collider other than the jetty's deck
  (see above); the words and falls ribbons were not walked in this piece.
