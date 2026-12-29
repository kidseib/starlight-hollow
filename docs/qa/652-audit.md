# 653 - audit of the Cove jetty fix (652, 652b, 652c) before the next build

Read-only audit of `godot-development` at `5b6c657` (clean tree apart from the
pre-existing untracked `godot/tools/qa/qa_*.gd.uid`). The work audited is
`d0b3edf` (deck collider, rim cut, 652 record), `736102e` (652b probe, driver,
logs) and `5b6c657` (652c, `qa_359_scene` completion guard) after `4939fb1`
(build 11.116 docs). Record: `docs/qa/652/652-cove-jetty.md`.

Method: code and diff reading, the committed logs, one clean clone at
`5b6c657` (`C:/Users/error/freebuff/build/653-clone`, since deleted) with my
own runs of `qa_359_scene`, `qa_356_cove_check`, `qa_rim_wall` and the
committed walk driver, plus one new probe run on top of the walk driver
(`qa_653_edges.gd`, a copy of `docs/qa/652/scripts/qa_652_jetty_walk.gd` in
the clone's untracked `build/qa/653-work/`). No game file, probe or doc in the
repo was changed except this file. No export.

## 1. The deck body is on the visible deck

Read from `godot/world/adventure/island_runtime.gd`: `_add_cove_jetty_deck()`
(lines 4295-4360) and `_add_cove_read_356()` (line 4533).

- The jetty node is unchanged: `cove-jetty.glb` at `(4.0, 0.45, -50.0)`, yaw
  `PI * 0.5`, scale 1.0, same material and shadow setting.
- The function reads the loaded `ArrayMesh` surface 0: triangles whose cross
  product points up (`cross.y / |cross| > 0.9`) are grouped by mean vertex
  height in 1 cm steps; the level with the largest upward area is the deck.
  The box top is that level, the box footprint is those faces' min/max x and
  z. No deck number is typed in.
- Probe result (my clone run and High's log agree):
  `COVE_JETTY_652 deck_top=-0.140 local_x=[-5.94, 5.94] local_z=[-1.18, 1.18]
  area=24.92`; `WALK_DECK ... world_top=0.310 world_x=[2.82, 5.18]
  world_z=[-55.94, -44.06] length=11.88 width=2.36`;
  `WALK_COLLIDER_BOX shape=Box size=(11.880, 0.300, 2.360)
  world_centre=(4.000, 0.160, -50.000) world_top=0.310 ... layer=1 mask=0`.

| | value |
|---|---|
| body | one `StaticBody3D` `CoveJettyDeck` under `CoveJetty`, layer 1, mask 0, one `CollisionShape3D` with one `BoxShape3D` |
| top | world y 0.310 = mesh upward-face level (local -0.140 + 0.45) |
| footprint | x [2.82, 5.18] (2.36 m wide), z [-55.94, -44.06] (11.88 m long), the top faces' own extent |
| land end | z -44.06; the shore terrain there is 0.331 (ray), the deck top is 0.310, a 2 cm step down |
| far end | z -55.94; the seabed under it is about -12 m (ray at z -56 is -12.038) |
| height above the sea | 0.310 - (-1.500) = 1.810 m; box underside at 0.010 |
| slab | 0.30 m thick (`JETTY_DECK_THICKNESS`) |

Stance, from the walk (my clean-clone run, 18 checks / 0 failures, exit 0):
land end `(3.99, -44.82)` feet 0.311, +0.001 above the deck top; mid
`(4.00, -49.95)` feet 0.311, +0.001; far end `(4.01, -55.08)` feet 0.311,
+0.001; floor under her at all three is `CoveJetty/CoveJettyDeck@0.310`. She
does not stand in the air and does not sink into the boards at any of the
three points. The jump takes off at 0.311, apex 1.457 (+1.147), lands 0.310.

Posts and raised fixtures: the corner posts, the lamp and the low seat have
no body. None is needed for the deck to carry the child (the brief allows
posts only if the deck cannot carry her; it can). They stand at the deck
edges; the centre line the child walks is clear. Side effect, not a defect:
she can overlap a post or the lamp if she hugs the deck edge.

## 2. The rim cut is confined to the Cove and the jetty corridor

`_build_rim_wall()` (1269-1400), `_rim_clip()` (1403-1437), `rim_opening`
(1286, default `Rect2()`), `_open_cove_rim_over_jetty()` (4369-4406), called
at the end of `_add_cove_read_356()` only.

- `_rim_clip(p, q)` returns the whole segment `[[0.0, 1.0]]` when the opening
  is empty or the segment misses it; otherwise it clips the segment to the
  rectangle and returns the outside pieces (0, 1 or 2 spans).
- The opening is set only by `_open_cove_rim_over_jetty()`: `Rect2` at
  x [2.77, 6.46], z [-55.94, -44.06] (deck x [2.82, 5.18] minus 0.05 on the
  left; the right edge is the guard scan's free right centre 6.13 plus the
  child radius 0.33). The Cove ribbon is then removed and rebuilt from the
  same `Walkable` mesh; `RIM_WALL island=cove ... lip=96 points=96 walls=1`
  again.
- The rim line near the jetty runs #72 (0.00, -47.00) -> #73 (3.14, -47.90)
  -> #74 (6.00, -45.61) -> #75 (9.36, -47.08). Only the parts of those
  segments inside the rectangle are removed: the ribbon is gone over x
  [2.77, 6.46] along that line (z about -47.8 at x 2.77 to -45.8 at x 6.46).
  Points #72 and #75 and every other point keep their positions; the cut ends
  are interpolated points on the two crossing segments with lerped heights.
- The cut against the sea guard's opening: the guard boxes already skip the
  jetty direction (`absf(wrapf(mid + PI * 0.5, ...)) > 0.06`). The guard's
  free centre corridor on the jetty line is x [3.16, ~6.40] (652b pushes: land
  x 2.70 and 2.85 stopped on guard box 12 at z -42.94/-42.96; land x 6.40
  crossed; the record's 3.16 is the box-12 grown end). The ribbon cut is never
  wider than the guard in practice: the left passable edge is the guard at
  3.16 (the ribbon cut alone would allow 3.10), and the right cut edge 6.46
  lets the centre pass at about 6.38-6.40 (652b land x 6.40 ended x 6.38 in
  open water; land x 6.52 stopped on `RimWall`, water x 6.52 stopped 0.327 m
  from the ribbon right of the cut, water x 2.70 stopped on `RimWall` left of
  the cut). No place where the child could slip through beyond the corridor
  the guard already left open.
- Seam: the kept ribbon pieces join the adjacent uncut segments at the same
  lip points and heights; the clip produces at most one straight end at each
  cut edge (x 2.77 and 6.46), which is the opening. No hole in the ribbon at
  either edge.
- Other zones: `RIM_WALL_ZONES = ["words", "falls", "cove"]`. The opening is
  empty for words and falls, so `_rim_clip` returns each segment whole and the
  new code emits `a = p`, `b = q`, `ha = hp`, `hb = hq` with the same indices
  and winding as the old code. Collision triangles for words and falls are
  identical; their vertices did not move. (The rebuilt mesh keeps the old
  2 x 96 vertex buffer ahead of the per-span vertices, so 192 vertices per
  zone are unused; no collision effect.) The Words ribbon was re-checked at
  `5b6c657`: `qa_rim_wall` 22 checks / 0 failures, exit 0, 53 s (16 headings,
  no heading leaves the ground or takes a rescue-sized step). The Falls ribbon
  was not walked; its claim rests on the shared empty-opening code path.

## 3. Water: no reset, no swim state; the out-of-bounds reset is the way out

Read: `godot/player/explorer.gd` has no water test, swim state, drowning or
water reset; `CoveSea` is a visual `MeshInstance3D` with no body. The only
safety net is the general one in `godot/world/meadow.gd:2241`:

    if explorer.position.y < -18 or Vector2(explorer.position.x, explorer.position.z).length() > float(island.definition.radius) * 0.982:
        explorer.global_transform = spawn

The Cove radius is 58 (`content.json`), so the reset ring is 56.956 m from the
world origin (at x 4, z -56.8) or y < -18. The Cove spawn is `[0, 1.033, 32]`.
The developer console's `respawn` exists only in developer mode, not normal
play.

New probe run (my one added run, in the clean clone, on top of the committed
walk driver; real keys; the second test starts with the driver placing her on
the shore at `(4.0, 0.70, -42.0)`):

| test | result |
|---|---|
| down the strip past the deck (x 5.95, target z -60) | feet -6.117 at z -54.63 at t=120 (4.6 m under the sea), then the radius reset fired to the Cove spawn `[0, 1.033, 32]`; at t=180 she was at `(0.31, 1.054, 27.55)` walking on from the spawn; the 10 s walk ended at `(4.46, 0.657, -16.04)` on the plateau (out of the water) |
| off the far end of the deck (far end z -55.08, target z -60) | at t=60 she was already at `(0.21, 1.054, 27.66)` by the Cove spawn: the reset fired within about 1 s of walking off the end |
| walk from there back to the strip shore (target x 5.95, z -42, 12 s) | ok, 228 frames: reached (5.94, 0.567, -41.59), feet 0.547, above sea +2.047 |
| side off the deck at z -49.2 (652 walk) | water at `(7.57, -2.400, -49.20)`, 0.90 m under the sea; walked back to the strip and climbed out to the shore |

Peer back from the seabed: at z -56 the ray floor is -12.038 and the rim
slope from z -52 to -56 is about 1.5 m vertical per 1 m (56.3 deg, Cove grid),
above the child's `floor_max_angle` of 52 deg (`explorer.gd:396`). She cannot
walk back up the deep face. She is not left with no way back: walking about
1 m further seaward from the foot crosses the 56.956 m ring and the reset
returns her to the Cove spawn (proved above). But the reset is the only way
out of the deep water; there is no hint, and a player who only pushes
landward at the foot of the face stays under the sea. The shallow water
(z about -47 to -52) is walkable out through the strip at x 5.51..6.13
(proved at x 5.95, 6.05, 6.40).

Plain answer: no water reset, no swim state, no drowning; a child who walks
off the jetty always has a way out, but in the deep part (off the far end or
off the side below z about -52) that way is the out-of-bounds teleport to the
Cove spawn about 1 m further out to sea, not a walk back; if she keeps pushing
landward she can stay underwater with no hint.

## 4. What moved in the probes and the game

Diff `4939fb1..5b6c657`, three non-doc files:

- `godot/world/adventure/island_runtime.gd` (218 lines): new
  `_add_cove_jetty_deck()`, `JETTY_DECK_THICKNESS = 0.30`, new
  `_open_cove_rim_over_jetty()`, new `_cove_guard_free_x()`, new `rim_opening`
  and `_rim_clip()`, the segment loop in `_build_rim_wall()` and the call
  `_open_cove_rim_over_jetty(jetty)` at the end of `_add_cove_read_356()`.
  No existing constant, guard box, ribbon height (`RIM_ABOVE` 5.0,
  `RIM_DEPTH` 6.0, `RIM_HEADINGS` 96) or other zone changed.
- `godot/tools/qa/qa_356_cove_check.gd` (19 lines): the `CoveJetty` branch of
  the "adds no collision body" check. Old text: no `CollisionObject3D` under
  the node at all. New text: `CoveJetty carries one deck collider and no
  other collision body` - exactly one `CoveJettyDeck` `StaticBody3D` on layer
  1 with exactly one `CollisionShape3D` holding a `BoxShape3D`, and every
  other body only if it has meta `camera_occluder` and layer 128. The other 8
  coast nodes keep the old check. Count stayed 90 (89 PASS + 1 FAIL before,
  90 PASS after). It is stricter than the old check about what may be there
  (name, class, layer, one box) and it now admits the camera occluder the old
  check forbade; the old check could never pass for a walked jetty.
- `godot/tools/qa/qa_359_scene.gd` (2 lines): `_complete()` after the last
  check and `AUD359_SCENE_DONE`; `_allow_early_exit()` in the early return
  branch (`not await _go("cove")`). No check, threshold, ceiling or sample
  changed; no `qa_base.gd` or guard change. The guard in `qa_base.gd:158-160`
  still fails any probe that reaches its end without `_complete()`; adding
  the call only satisfies it, so a script error before that line still leaves
  the stamp false and adds the FAIL. The 23 PASS lines are identical between
  `logs/p2-qa_359_scene-before.log` and `logs/p2-qa_359_scene.log` (only one
  pre-existing tall mesh line differs, `top=40.1303` vs `40.1354`, not a Cove
  node).
- Gate membership: neither `qa_359_scene` nor `qa_356_cove_check` is in the
  125-entry `godot/tools/qa/run_suite.sh`; `qa_356_cove_check` is a windowed
  probe in `scripts/probes.sh` line 87. No threshold, ceiling or sample moved
  in the game or in either probe.

## 5. My own runs from a clean clone at `5b6c657`

Clone `git clone --no-hardlinks --single-branch -b godot-development` from
the repo, HEAD `5b6c657c7523b34b32d00b9130ccfce4d5ae5be5`, working tree clean;
Godot 4.7.2 console, `--windowed --rendering-driver d3d12 --resolution
1200x690 --position 0,0 --audio-driver Dummy --qa-no-focus-pause`, first
`--headless --import` (fresh clone has no `.godot` cache).

| run | checks | failures | exit | notes |
|---|---|---|---|---|
| `qa_359_scene` | **23** | **0** | **0** | 15 s, stderr 0 B, 23 `^PASS`, `AUD359_SCENE_DONE` |
| `qa_356_cove_check` | **90** | **0** | **0** | 28 s, stderr 0 B, 90 `^PASS`, `PASS: CoveJetty carries one deck collider and no other collision body` |
| `qa_rim_wall` (extra, Words) | 22 | 0 | 0 | 53 s, `RIM_WALL island=words ... lip=96 points=96 walls=1` |
| `qa_652_jetty_walk` (committed) | 18 | 0 | 0 | 40 s, same stills as `docs/qa/652/stills/` |
| my `qa_653_edges` (new, walk driver copy) | 21 | 1 | 1 | 93 s; two added checks; the one FAIL is my second check's straight return walk hitting `Friend2` on the plateau after the reset, not water (see 3); all `AUD653` lines quoted above |

Logs of these runs are in `C:/Users/error/freebuff/build/653-logs/` (outside
the repo, deleted with the clone).

## 6. Push and stills

- `git ls-remote origin refs/heads/godot-development` is
  `5b6c657c7523b34b32d00b9130ccfce4d5ae5be5`; `origin/godot-development`
  contains `5b6c657`; local HEAD is `5b6c657`; `git status --porcelain` shows
  only the pre-existing untracked `.uid` files. `4939fb1..5b6c657` is on
  origin.
- `docs/qa/652/stills/jetty-land-end.png`, 1200x690: the child stands on the
  deck at the shore end, feet on the boards, back to the camera; the shore
  grass and the land-end posts are in the foreground, the deck runs out to
  the sea, a small flying companion is ahead, the pale fogged headland is
  across the water and the sea on both sides.
- `docs/qa/652/stills/jetty-far-end.png`, 1200x690: the child stands on the
  deck at the far end, seen from behind; the deck ends about 1 m ahead of her,
  the sea is on both sides and the pale headland fills the background. It is
  the view out to sea, not the view back to the land: no shore, deck length or
  jetty posts are in view. My clean-clone run of the committed walk driver
  produced the same view, and the walk log's next debug line after the capture
  reads `yaw=0.010 want=3.140`, so the script's `_turn_to(land_z)` before the
  capture did not turn her. The 1280x720 copies in the untracked
  `build/qa/652-work/shots-1280/` show the same two views.

## 7. Shipped build

- `git diff --stat 4939fb1..5b6c657 -- . ':(exclude)docs'`:
  `godot/world/adventure/island_runtime.gd` (game), `godot/tools/qa/
  qa_356_cove_check.gd` and `godot/tools/qa/qa_359_scene.gd` (tools/qa).
  No other game file, `VERSION`, `project.godot` or `content.json` changed.
- Build 11.116 on the Desktop (`StarlightHollow-11.116-2026-12-28`) is
  untouched: `sha256sum -c SHA256SUMS` is 50/50 OK, exit 0; `StarlightHollow.
  exe` is 208,629,072 B, SHA-256 `b089ada4df20908f7d148981a395a09bf27fdd025
  cb2540606cae69bf96b1034` (the 11.116 hash); file times are 14:58-15:15,
  before this work (15:40-16:12); the stamp copy in `build/` has the same EXE
  hash; the 11.116 ally zip is 15:16 and is still on the Desktop.

## Doc errors in `docs/qa/652/652-cove-jetty.md`

1. Stills caption: `jetty-far-end.png` is called "child at the far end, looking
   back along the deck to the land". It shows the far end looking out to sea
   (the headland); the turn to the land before the capture did not take effect
   (walk log `yaw=0.010` after the capture).
2. "the last suite red a player can feel: `qa_356_cove_check`": that probe is
   not in the 125-entry gate (`run_suite.sh`); it is a windowed probe in
   `scripts/probes.sh`. Its 90/1 red was `CoveJetty adds no collision body`
   failing on the pre-existing `CameraOccluder` body, so it would have stayed
   red with no walk body; the probe did not assert the walk collider.
3. "What is not proven: the other 123 gate entries were not re-run" (652
   section): five gate entries were re-run in 652b (reachability, zone_flow,
   zone_lift, look_cuts_3, finds), so 120 were not; `qa_541_cam_occluders`,
   `qa_359_scene` and `qa_356_cove_check` are not gate entries. The same
   paragraph's "read but not run" for `qa_359_scene`, the Cove route probes
   and `qa_541` is superseded by 652b.
4. "Result: free centres x [2.82, 6.13]" (The second blocker): 2.82 is where
   the scan started (`last := from_x`), not a free centre; guard box 12's
   grown end is x 3.16 (as the 652b section states). The corridor is about
   [3.16, 6.40]; the corridor probe walked land x 6.40 through at x 6.38, so
   "passable centres x [3.10, 6.13]" is conservative at both ends.
5. Nit: the rebuilt ribbon mesh keeps 192 unused duplicate vertices from the
   old pre-span loop (no collision effect).

## GO / NO-GO

**GO** for the next build.

What holds:
- The deck body is read from the mesh, its top is the deck plane (0.310), its
  footprint is the deck's own, 1.81 m above the sea; the child stands on the
  boards at the land end, mid and far end (+0.001 m) and lands on them after
  a jump; no post needed a body.
- The rim cut is one hole in the Cove ribbon over x [2.77, 6.46] where the rim
  line crosses the deck's footprint; it is not wider than the sea guard's
  own corridor; no seam hole and no slip-through beyond the corridor; words
  and falls use the unchanged empty-opening path (Words re-checked, 22/0).
- No check, threshold or ceiling was weakened: `qa_356_cove_check` is still
  90 checks (jetty assertion now a strict whitelist), `qa_359_scene` still 23
  real checks and still not a gate entry, its completion guard still fails a
  crash. My clean-clone runs at `5b6c657`: `qa_356_cove_check` 90/0 exit 0 and
  `qa_359_scene` 23/0 exit 0.
- The push is on origin, `4939fb1..5b6c657` is real, and Desktop build 11.116
  is untouched (50/50 hashes OK).
- Water: there is no water reset and no swim state, but the general
  out-of-bounds reset (`y < -18` or radius > 56.956 m for the Cove) returns
  the child to the Cove spawn within about 1 s when she goes off the far end
  or down past the strip; she is not left with no way back.

Build note, not a blocker: the deep water below the deck (z about -52 to -56)
is a 56 deg seabed face, steeper than the child's 52 deg floor limit, so she
cannot walk back up it; a player who only pushes landward at the foot stays
underwater with no hint until she walks about 1 m further out to sea to the
reset ring. A follow-up could stop the child at the seaward edge or bring the
reset inside the jetty line.

What I could not check:
- An exported EXE run of 652 (no export in the piece; the Desktop 11.116 EXE
  predates it).
- The Falls ribbon by walk (only the shared code path and the Words ribbon
  run).
- The visuals by eye beyond the two committed stills and my clone re-run;
  no person has played the jetty.
- The other 120 gate entries were not re-run (only the 5 in 652b and my 5
  runs above), and the 1280x720 walk was not repeated in my clone (High's
  1280x720 log was read; its stance lines match 1200x690 exactly).
- Whether the out-of-bounds reset is reached from every point of the deep
  side (only z -60 pushes at x 5.95 and x 4 were walked).
