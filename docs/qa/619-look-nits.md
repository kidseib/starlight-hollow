# Piece 619 — the three open look nits after 617, and 618 record wording

26 December 2026. Branch `godot-development`, start HEAD = origin `64d1b8f`
(tree clean). No build, `godot/VERSION` stays `godot-alpha.11.75`, Desktop not
touched, no test pin or tolerance changed. Art, stage placement and record only.

## 1. Fixes

### 1.1 The Cove sign in front of the Letterleaf Grove sign (Meadow)

**Cause.** Both signs are the name plates of the six hub arches, built at
runtime by `_add_portal` in `godot/world/adventure/island_runtime.gd` from the
meadow portal table in `godot/world/adventure/content.json` (the "sign table";
its titles are "Pebblecount Cove" and "Letterleaf Grove"). The Cove arch stood
at (-26, 2) and the Grove arch at (-30, -16). From the pond-bridge view
(boot still `170-09`, free camera at (-12.81, 1.61, 7.73)) the near Cove plate
was 14.4 m away and subtended about 43 deg; the far Grove plate was 29.3 m away
and 2.8 deg right of centre, so the Cove plate's right edge touched and covered
the left edge of the Grove plate. Both plates are the 11.28 x 6.94 m wood
frame of the arch sign.

**Fix (placement only).** The Cove arch moved 3.0 m further along its own worn
path, away from the Grove arch: `content.json` meadow portal `cove` at
(-26, -1.501198120117, 2) -> **(-29, -1.42284805297852, 2.23)**, yaw
1.6475682180646746 -> 1.647548. The new y is the hub ground height measured at
(-29, 2.23) (`-1.352848`, from `MeadowWorld.height_at` via the hub scene)
minus the same 0.07 m the old table y used. The worn path in
`godot/world/meadow_world.gd` `PATHS` (line 8) gained one point,
`Vector2(-29, 2.23)`, so the trail still ends at the arch. No hand-placed arch
or prop moved: no other arch, path point, prop, trigger or collision. The
meadow scatter re-rolled by RNG order from the new path point: grass −16,
flowers −17, 26 random outer trees (from the audit's dump comparison). The
arch is an instance of `island-arch.glb` placed from
`content.json`; no GLB changed for this fix.

After: from the same bridge camera the Cove plate is 17.1 m away, its right edge
is about 14 deg left of the Grove plate's left edge (clear gap), and from the
worn path at player eye height near the bridge lantern both plates read in
full, "Pebblecount Cove" and "Letterleaf Grove".

### 1.2 Cove Great Shell ridge arcs: ends now tuck inside the valve

**Cause.** In `buildShellGate` (`src/world/puzzleArt.js`) the six ridge half
arcs are tori at z 0.62 with tube radius 0.05, i.e. z 0.57..0.67. The valve is
an ellipsoid with semi-axes (1.55, 2.0, 0.55), so its skin is at most z 0.55
and much less toward the arc ends (0.29..0.53). The whole arc, and its open
torus ends, therefore floated 2..20 cm in front of the skin; the open pipe ends
read as blunt stubs standing in front of the valve (`619b-cove-arc-close`).

**Approach chosen.** Keep the arc's front-view shape exactly (same R 0.8 / 1.15
/ 1.5, same bulge 0.72, same y rows, same torus, same 140 triangles per arc).
Only where it terminates changed: the last 0.69 rad at each end now bends back
in z by up to 0.62 m (smoothstep) to the valve mid-plane, inside the ellipsoid.
The open end is now hidden inside the valve volume and the visible ridge ends
where it enters the shell skin, so the arc reads as a raised rib growing out of
the valve. The full 360 deg shape and radius were not touched; the vertex
count is unchanged.

Why not other approaches: trimming the arc alone cannot work because the whole
z 0.62 plane is in front of the skin everywhere; sinking the whole arc to the
skin would change its front read and the two valves' seam gap; moving the arcs
in x would change the paired-fan design. Bending only the ends keeps the shape
and removes the floating stubs.

### 1.3 Hollow Word Tree crown: broad soft leaves in overlapping rosettes

**Cause.** 617's `leafClumpGeometry` used 12 `OctahedronGeometry` blades per
clump. An octahedron is two pyramids point-to-point: long, sharp tips, so a
rosette read as a ring of star points with a hollow middle.

**Fix.** Each blade is now a broad, rounded `IcosahedronGeometry(1, 0)` leaf
(20 facets, aspect about 1.3:1 instead of the octahedron needle). Each rosette
is a second, smaller inner ring of 5 lifted leaves (turn 0.45) plus a small
centre bud, 13 leaves per clump: 7 outer drooping broad leaves (w 0.52,
thickness 0.10, length 0.78 x radius, ring offset 0.26), 5 inner lifted leaves
(w 0.40, thickness 0.09, length 0.62 x radius, ring offset 0.10), and the bud
(0.34 x 0.26 x 0.30 x radius). Neighbouring outer leaves overlap, so each
rosette reads as one clump; the inner ring and bud close the centre. Outer
reach 0.925 x radius, so every vertex stays inside the same sphere the 616
clump filled; the clearance to neighbours and the trunk top is now about
0.40 m (was 0.18 m). Same bright green materials (`0x4fae3e` / `0x69c94d`, emissive
`0x1e5a16` x 0.32 / 0.40).

**Triangle count (measured from the dumps, visible meshes).**
- Crown: 617 = 5 clumps x 12 octahedra x 8 tris = **480**;
  619 = 5 clumps x (7 + 5 + 1) icosahedra x 20 tris = **1,300**;
  growth **+820** (limit asked: under about 2,000 for the crown).
- Words zone triangles (15 mm scanner): **253,966 -> 254,786 (+820)**.
- Words puzzle nodes total (visible): **20,900 -> 21,720 (+820)**;
  `Puzzle0Closed` 2,600 -> 4,240 and `Puzzle0Open` 2,640 -> 4,280 from the dump
  (the crown exists in both the closed and open state meshes, 5 x 260 = 1,300
  each, +820 over 617's 480 in each; the other puzzle nodes are unchanged).
- Cove puzzle nodes total: **18,948 -> 18,948** (ridge hooks move vertices
  only; no triangle added).

## 2. Export, determinism and GLB deltas

`node scripts/export-godot-puzzle-stages.mjs godot/build/qa/619-work/glb1` and
again into `glb2` (Node v22.14.0, logs `docs/qa/619/export1.log`,
`export2.log`, hashes `docs/qa/619/glb-hashes.txt`). Every one of the six GLBs
of build 1 is **byte-identical** to build 2. The four untouched zones rebuild
byte-identical to the committed GLBs.

| GLB | before (64d1b8f) | after (619) | delta | build1 vs build2 |
|---|---|---|---|---|
| `cove-puzzles.glb` | 1,375,364 B `d8cc1b78…2ba0c6` | 1,375,984 B `b83ecd01…dd3ddf` | **+620 B** | byte-identical |
| `grove-puzzles.glb` | 2,346,836 B `ae902865…003f6` | same | 0 | byte-identical |
| `hollow-puzzles.glb` | 489,444 B `c3402f8c…61de6` | same | 0 | byte-identical |
| `peaks-puzzles.glb` | 831,152 B `5bcb055f…72150` | same | 0 | byte-identical |
| `words-puzzles.glb` | 2,498,052 B `14675e15…6ebb0` | 2,656,132 B `c18b3d23…8ba0e9` | **+158,080 B** | byte-identical |
| `falls-puzzles.glb` | 3,471,984 B `9eaddbb0…2e6532` | same | 0 | byte-identical |

## 3. Scanner before / after (15 mm, all six zones)

Fresh dump `godot/build/qa/619-work/dump` after one `--headless --import`;
scan `docs/qa/619/scan_after.txt` against `docs/qa/619/scan_before.txt` (copy
of `docs/qa/617/scan_after_all.txt`).

| zone | tris before -> after | surfaces before -> after | coplanar pairs | roof crossing node pairs |
|---|---|---|---|---|
| cove | 214,109 -> 213,113 | 417 -> 414 | 59 -> 59 | **9 -> 9** |
| grove | 332,822 -> 332,822 | 620 -> 620 | 87 -> 86 | **24 -> 24** |
| hollow | 334,540 -> 334,540 | 370 -> 370 | 47 -> 45 | **13 -> 13** |
| peaks | 167,915 -> 167,915 | 353 -> 353 | 64 -> 64 | **1 -> 1** |
| words | 253,966 -> 254,786 | 582 -> 582 | 113 -> 113 | **5 -> 5** |
| falls | 254,290 -> 254,290 | 610 -> 610 | 123 -> 123 | **17 -> 17** |

- Roof node pairs are the same in every zone. The cove tri and surface drift
  (-996 tris, -3 surfaces) is dump-to-dump variance (the audit's cove 212,681
  matches 616 block 3), not moving non-puzzle props; the coplanar pair drift
  (grove -1, hollow -2) is moving non-puzzle props; every puzzle node's
  coplanar and roof rows are unchanged.
- Puzzle-node roof rows after, identical to before:
  - cove `Puzzle0Closed`: 1 row / 0.18 m (pocket-ring coral arm — below the bar);
  - grove `Puzzle0Closed`: 1 row / 0.17 m (bramble leaves — below the bar);
  - falls `Puzzle5Closed`: 2 rows / 0.44 m — the bar, unchanged;
  - every other puzzle node: **0 rows**.
- **No new puzzle-node row appeared, and no puzzle node is above Falls' bar
  (2 / 0.44 m).** The ridge hooks enter the valve but produce no scanner row
  (the tube is 0.1 m thick, below the scanner's 0.15 m crossing length).

## 4. Fast guards (changed tree, logs `docs/qa/619/guards/`)

| probe | mode | checks / fails | exit |
|---|---|---|---|
| `qa_611_windperch` (windperch611) | headless | 40 / 0 (11 s log) | 0 |
| `qa_327_reach` | headless | 128 / 0 (216 s log) | 0 |
| `qa_feel` | windowed 1280x720 | 13 / 0 (40 s) | 0 |
| `qa_579_aim_quest_objects` | windowed 1280x720 | 21 / 0 (29 s) | 0 |
| `qa_579_vines_pointer` | windowed 1280x720 | 12 / 0 (15 s) | 0 |
| `qa_599_closing_card` | windowed 1280x720 | 23 / 0 (21 s) | 0 |
| `qa_599_desktop_menus` | windowed 1280x720 | 23 / 0 (38 s) | 0 |
| `island_hours` | headless | 290 PASS / 0 FAIL, exit 0; Cove pins 407 / 443 green | 0 |
| extra: `qa_490_hub_guard` (hub_clarity) | headless | 39 / 0, exit 0 | 0 |

`island_hours` stayed green at its 616 pins 407 / 443; no pin was touched
(the arch is a runtime scene instance, not an authored mesh count).
`qa_490_hub_guard` extra: Cove arch at (-29.00, -1.42, 2.23), dist 40.15 m,
bearing 46.2 deg (limit 55), ray clear, name plate visible and depth-tested.

## 5. Stills viewed

All 22 PNGs in `docs/qa/619/stills/` (windowed D3D12 1280x720, real GPU, HUD
hidden, `godot/tools/qa/qa_619_stills.gd`; logs `before_final.log`,
`after_final.log`), before (`619b-`) and after (`619a-`) from the same camera
stands. I viewed all of them (downscaled copies; close-ups cropped at full
size).

- `619b-sign-bridge` / `619a-sign-bridge` (the `170-09` free camera, 72 deg):
  before, the huge near "Cove" plate touched and covered the left edge of the
  "Letterleaf Grove" plate; after, the Cove plate sits clear to the left with a
  visible gap and the Grove plate is unobstructed by it. In both, three parts
  of the bridge gate in front still cross the Grove plate: the wooden crossbar
  over "Grove", two hanging bars over "Letterleaf", and the gate post at the
  right edge; the top of the Cove plate ("Pebblecount") is above the frame.
  That is the bridge gate in front of the Grove sign, not the Cove sign, and it
  was not changed here.
- `619b-sign-lantern-player` / `619a-sign-lantern-player` (player eye height
  1.5 m, on the worn path at (-20.4, 2.0) beside the lit bridge lantern,
  looking at the arches): before, the Cove plate filled the top-left and its
  first line was cut by the frame top; after, its right edge moved left by
  about 1.8 m of screen and both lines "Pebblecount / Cove" read in full beside
  the full "Letterleaf / Grove" plate.
- `619b-sign-path-side` / `619a-sign-path-side` (player eye height at
  (-20.0, 0.8) on the path, side approach): before, the Cove plate was larger
  and touched the frame top over "Pebblecount"; after, a clear gap between both
  plates and both full names read. The lit lantern is visible at the right of
  both after shots.
- In the two readable sign stills (`619a-sign-lantern-player` and
  `619a-sign-path-side`) the final "t" of "Pebblecount" touches the plate
  border, and the frame top clips the plate's first line; both full names read.
- `619b-cove-arc-close` / `619a-cove-arc-close` (player eye height close-up,
  left valve): before, the three arc ends are open square-cut pipe stubs
  standing clearly in front of the pale valve skin; after, the stubs are gone
  and each ridge runs back into the shell, ending as a faceted tip where it
  enters the skin. No end floats in front of the valve.
- `619b-cove-ridges-side` / `619a-cove-ridges-side` (side view near the left
  valve, eye local x -2.35): before, the arcs bow out in front of the valve and
  their ends are free; after, the ends curve back and disappear into the
  valve; from the side the ridges now read as attached to the shell.
- `619b-cove-gate-height` / `619a-cove-gate-height` (player height, 6.5 m
  front): before, the six arcs form two mirrored branches with blunt outer
  ends; after, the arcs keep the same paired-fan shape and seam gap (about
  6 cm) and their outer ends tuck into the valves.
- `619b-cove-ridges-height` / `619a-cove-ridges-height` (player height, 3.8 m
  front): before, each arc ends in a cut stub in front of the valve face; after,
  the arcs end on the valve skin as tapered/hooked tips and still stay inside
  their own valve with no crossing.
- `619a-cove-lintel-side` (and the identical `619b-cove-lintel-side`): the
  post top meets the lintel bottom with no gap. The sawtooth edge in this
  close-up is the four hanging cone shells on the lintel and the six-sided
  lintel end seen edge-on; the ridge arcs are about 1.7 m lower and are not in
  this frame. This still did not change in 619 (nothing here was edited).
- `619b-hollow-tree-crown` / `619a-hollow-tree-crown` (player height, 7.5 m):
  before, five rosettes of sharp pointed blades (star-shaped); after, five
  dense rounded green clumps of broad overlapping leaves, centres closed, same
  bright green, same positions and size envelope.
- `619a-hollow-tree-crown-close` (5.6 m, closer on the crown): each clump
  shows broad faceted rounded leaves around the outer ring, the smaller lifted
  inner leaves and the centre bud; no hole shows through and no needle points.
  The leaves are still low-poly (icosahedron facets), not smooth foliage.
- `619b-hollow-tree-height` / `619a-hollow-tree-height` (player height, 12 m):
  before, spiky green star rosettes; after, five chunky green foliage clumps
  reading as a leafy crown on the dark trunk in the warm Hollow light.

**Not fixed / still open after 619 (seen in these stills):**
- In the exact `170-09` bridge-deck camera the Grove plate is still crossed by
  three parts of the bridge gate in front: the wooden crossbar over "Grove",
  two hanging bars over "Letterleaf", and the gate post at the right edge (the
  gate is in front, not the Cove sign). From the player's path near the lantern
  both signs read in full. Moving the gate or the Grove sign was not asked and
  not done.
- The Cove lintel side close-up still shows the hanging cone shells as a
  sawtooth edge under the lintel (by design; not a ridge arc).
- The crown leaves are rounded but still visibly low-poly facets, not soft
  foliage.

## 6. Record wording corrected (only what the work makes true)

- `docs/qa/616-puzzle-rows.md` §33, `617-cove-lintel-side` descriptor: was
  "lintel bottom meets the post top; no usable gap seen." Now states what the
  619 view shows: no gap, and the sawtooth edge is the hanging cone shells and
  the six-sided lintel end, not a ridge arc (the ridges are about 1.7 m lower).
- `docs/qa/618-build-11.106.md` §9, `170-09` descriptor: the boot still's
  "read clean" clause now says the Cove name plate sat in front of the
  Letterleaf Grove plate (fixed in 619), instead of calling it clean.
- `docs/qa/618-build-11.106.md` §2 table, `src/world/puzzleArt.js` row: the
  617 phrase "Cove ridge arcs compressed to stop at the seam" now adds that
  619 bends the arc ends back inside the valve face.
- Note: `docs/qa/618-build-11.106.md` §3 is the gate-suite section and has no
  Cove lintel descriptor in this tree; the only Cove lintel side descriptor is
  in `docs/qa/616-puzzle-rows.md` §33 and was corrected there.

## 7. Not proven

- No person has looked at the 619 stills; only the agent viewed them.
- No hand play test: nobody walked the bridge path or the Cove/Hollow gates
  with a mouse, gamepad or touch.
- The full 124-entry gate was **not** re-run after 619. Only the fast guards
  above plus `qa_490_hub_guard` were run. A full gate is owed on the new HEAD.
- The 170-09 bridge-deck view still does not show the Grove plate in full:
  the bridge gate's crossbar crosses "Grove", two hanging bars cross
  "Letterleaf", and the gate post stands over the right edge; the "both signs
  readable" proof comes from the player-height lantern and path views.
- The moved Cove arch was checked by the hub guard (sightline, bearing, name
  plate, depth, art meshes) and by the stills; no walk-through of the new path
  end was done by hand. The trees/grass scatter re-rolled by RNG order from the
  new path point (grass −16, flowers −17, 26 random outer trees, from the
  audit's dump comparison); empty ground around the arch was confirmed in the
  stills only.
- The arc's middle bulge still stands about 8 cm off the valve skin; only the
  ends enter the shell. The standoff was not re-measured after 619.
- The ridge hooks use the existing 14-segment torus; the entry point into the
  shell is a small faceted wedge, not a modelled fillet. Frame cost was not
  measured after 619 (only the triangle counts above).

## 8. Commits and state

- Branch `godot-development`, start `64d1b8f`; changes: `src/world/puzzleArt.js`,
  `godot/world/adventure/content.json`, `godot/world/meadow_world.gd`,
  `godot/assets/models/{cove,words}-puzzles.glb`,
  `godot/tools/qa/qa_619_stills.gd` (+ `.uid`), `docs/qa/619/` evidence,
  `docs/qa/619-look-nits.md`, the record wording above, `MISSION_STATE.md`.
- `godot/VERSION` unchanged (`godot-alpha.11.75`), Desktop untouched, tree
  clean after commit, HEAD = origin.

## 9. Commands used

Helper scripts, by name: `godot/tools/qa/dump_458_geometry.gd` (geometry dump),
`godot/tools/roof_scan_496.mjs` (15 mm scanner) and
`godot/tools/qa/qa_619_stills.gd` (stills probe).

```
# geometry dump
godot --headless --audio-driver Dummy --path godot \
  --script res://tools/qa/dump_458_geometry.gd -- godot/build/qa/619-work/dump

# scan at 15 mm, all six zones
bun godot/tools/roof_scan_496.mjs godot/build/qa/619-work/dump \
  docs/qa/619/scan_after.txt 15 cove,grove,hollow,peaks,words,falls

# stills, windowed D3D12 1280x720 on the real GPU
godot --path godot --audio-driver Dummy --resolution 1280x720 \
  --script res://tools/qa/qa_619_stills.gd -- docs/qa/619/stills
```

`git status --porcelain` before the 619 edits (start `64d1b8f`): empty (clean).

`git diff --numstat 64d1b8f fe33e3e -- src godot/world godot/tests godot/tools godot/assets`:

```
-        -        godot/assets/models/cove-puzzles.glb
-        -        godot/assets/models/words-puzzles.glb
133      0        godot/tools/qa/qa_619_stills.gd
1        0        godot/tools/qa/qa_619_stills.gd.uid
5        4        godot/world/adventure/content.json
1        1        godot/world/meadow_world.gd
37       11       src/world/puzzleArt.js
```
