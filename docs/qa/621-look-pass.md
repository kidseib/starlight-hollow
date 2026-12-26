# Piece 621 — the next look pass: five recorded look items

26 December 2026. Branch `godot-development`, start HEAD = origin `ae36a4c`
(tree clean; 11.107 delivered and audited GO, left as it is). No build, no
`godot/VERSION` change (`godot-alpha.11.75`), Desktop not touched (the 11.107
boot stills were read only), no test pin, tolerance or perf ceiling changed.
Art, stage dressing, sign plumbing and record only.

Pixel numbers below are **1280x720 PNG pixels** unless marked "1152 space"
(the engine's 1152x648 viewport, x1.111 to the PNG).

## 1. Bridge gate covers the Letterleaf Grove sign (170-09)

**Cause (measured in the 170-09 camera, eye (-12.81, 1.61, 7.73), 1280 PNG).**
The Grove plate frame sits at x 563..782, y 52..198; its glyph lines are
"Letterleaf" y 70..98 and "Grove" y 122..150. The far-bank bridge gate of
`godot/world/meadow_world.gd::_bridge_read` stood in front:
- beam (world y 2.62, 6.20 m wide): screen y 137..163, across the whole plate
  and over the lower half of "Grove";
- central crest mast (world x -17.44): screen x 587..600, from the top of the
  frame down across "Letterleaf" (between "Le" and "tterleaf");
- left streamer: x 555..575, right streamer: x 707..725, both down to y ~88,
  over "Letterleaf" (the right one over the "a/f");
- banner top at y 165 (below "Grove" but across the plate's bottom border);
- right post head lamp / post at x 783..854 / 800..830, touching the plate's
  right border (782).

**Fix (all in `_bridge_read`, far-bank gate only).** No prop was moved to make
room. The gate adds no collider (its own comment: "The gate adds no collider;
only the deck body collides"), so no collider, path, trigger or walk clearance
changed; the gate posts stay outside the 2.15 m corridor. Three changes:
1. **Beam and banner lowered 0.55 m**: beam centre `ground + 4.25 -> ground +
   3.70`, banner `ground + 3.55 -> ground + 3.00`, the lantern pivot `ground +
   3.45 -> ground + 2.90` with its cord lengthened 0.30 -> 0.95 m so it still
   reaches the beam, and the gate light `ground + 2.55 -> ground + 2.00`.
   New screen (`621a-bridge`, same camera, 1280x720): beam rows 180..206 (was
   137..163), banner rows 207..280 (top under the beam; cream band 235..250),
   hanging lantern globe rows 268..326 (was 262..331). The beam top sits about
   32 px below the bottom of "Grove" (148) and crosses the plate's bottom
   frame (y 178) only. World clearances over the gate ground: beam centre
   3.70 m (bottom 3.53 m), banner bottom 2.43 m (centre 3.00 m), lantern globe
   bottom 1.78 m (centre 2.22 m, radius 0.44 m; was 2.33 m before the drop).
   No collider changed. No hand walk under the lowered gate was made, and the
   chase-camera clearance under the 2.43 m banner and the 1.78 m lantern was
   not measured (section 11).
2. **Crest moved to the right post.** The whole crest assembly (mast, crest
   bar, orb, halo, finial, two flags, two streamers) moved from the gate
   centre to the right post head: `mast_at` `(arch.x, ground + 4.25, arch.z)`
   -> `(arch.x, ground + 4.70, arch.z) + across * 2.65` (base on top of the
   right post's lamp orb). In 170-09 its streamers now end at y 43 .. above
   (out of frame): 9 px above the plate frame top (52); the mast rises at
   x ~817, right of the plate (782); the flags, crest bar and orb are above the
   frame. From the near bank the gate keeps its crest, just on one post.
3. **Posts widened**: far-gate half-spacing `2.45 -> 2.65 m` (posts, stone
   bases, head lamps; 5.30 m opening, was 4.90 m). The wider plate
   (section 5) now spans x 556..784 (frame outer edges); the far right post
   (x ~814..857) and its lamp stand clear of that edge, and the left post
   moves away from the Cove plate.

After (621a-bridge): both lines read in full, "Letterleaf" and "Grove", with
the plate's left, top and right frame edges visible; the beam crosses the
plate's bottom margin (below "Grove") only.

## 2. 170-06 meadow arrival: Cove plate crossed by a pole

**Two cameras are involved; the 621a-arrival still and the 170-06 boot still
are not the same view.**
- The **spawn chase camera** (`621a-arrival.png`, retaken as `621c-arrival.png`):
  child (0, -0.75, 30.0), camera (0.85, 2.50, 34.0), fov 70, 1280x720.
- The **`170-06` boot camera** (`godot/world/qa_170_build.gd`): the child at
  the hub return point (21, -1, 2) facing the hub middle, third-person chase
  camera, fov 70, 1920x1050. Retaken on the 621 tree as `621c-170-06.png`
  (window 1920x1050; child (21.0, -0.969, 2.0), camera (25.06, 2.28, 1.53),
  fov 70.0, yaw 1.4758 - the same stand as the boot log child=(21,-1,2)).

**Cause (in the 170-06 camera, 1920x1050).** The Cove plate sits at
x≈878..994 behind the Sun Tree trunk and its low leaves on the left and the
market lantern pole on the right: `621b-arrival.png` (11.107 boot still,
`170-06-meadow-arrival.png`) shows "Pebblecount" only as "…blec…" with the
lantern in the middle of "Cove". The pole is a prop; it was not moved.

**Fix (only the plate).** `godot/world/adventure/content.json` meadow portal
`cove` gained `"sign_shift": [-4.6, 0]`, and `island_runtime.gd::_add_portal`
now reads an optional `sign_shift` ([dx, dz] in world metres, rotated into
the arch's local frame) and adds it to the positions of the title label, the
dark plate and both title frame quads. The Cove sign stack moves **4.6 m
world -x**. Nothing else moves: the arch, portal position, yaw, travel point,
worn path, scatter and collider stay as they are.

Plate and arch: the plate centre is now 4.10 m left of the arch centre (plate
world x -33.10 against arch x -29.00); with its 11.26 m dark field it spans
arch -9.7 .. +1.5 m, so it still overlaps the arch's right (east) side by
1.5 m.

Why the plate and not the arch: moving the arch 4.5 m further out would move
the portal travel point, the worn path in `meadow_world.gd` `PATHS` and the
scatter, and would push the arch's bearing from the load-in eye from 46.2 deg
to about 50.8 deg (limit 55 deg, `qa_490_hub_guard`); the plate offset touches
none of those.

**What the shift does in each camera.**
- **Spawn chase camera:** the plate is seen obliquely at the far left, 43.4 m
  away before and 46.5 m after. The shift moves it about 55 px left in the
  1280x720 still (computed from the camera numbers; about 80 px at
  1920x1050). In `621a-arrival.png` and `621c-arrival.png` "Pebblecount /
  Cove" reads in full at the far left, with no pole over it; the market
  lantern pole is right of the plate, and "Letterleaf / Grove", "Lantern
  Hollow", "Pattern Peaks" and "Storysong Glade" read as before. **This is
  proven.**
- **`170-06` boot camera:** the camera looks almost along the shift line
  (from (25.06, 2.28, 1.53) toward the hub middle), so the shift moves the
  plate only about 2 px sideways on screen and puts it 4.6 m farther away.
  **It does not clear the pole in this view.** In `621c-170-06.png` (viewed)
  the Sun Tree trunk and low leaves cover the plate's left border and the
  "Pe" start of "Pebblecount" (up to x≈882); the pole's hanging lantern
  (x≈920..932) and two teal tassels (x≈932..936 and 944..948) cross the middle
  of "Pebblecount"; the pole column and roof (x≈958..978) cross its right
  end. "Cove" reads whole (x≈886..924) with the lantern just right of the
  "e". **Still open (section 10).**

## 3. Hollow Word Tree crown: one crown, not five clumps

**Cause.** 619's five rosettes (big radius 1.65 at ring 2.4, small 1.35 at
2.95) were clear of each other: nearest bounding spheres 3.176 m apart with
0.18 m of empty air, so from the path they read as five clumps with gaps.

**Fix (`src/world/puzzleArt.js::buildHollowWordTree`).** Five bridging clumps
at the angles between the five clumps (`(i + 0.5) / 5` turns), radius 1.5 m,
ring radius 2.2 m, height 8.18 m (alternating +0.06), so each overlaps both
neighbours (centre 1.43 m from a big clump; radii 1.5 + 1.65). Each is the
same `leafClumpGeometry` rosette (13 broad icosahedron leaves, 20 tris each =
260 tris), low-poly facets, so the crown is now ten rosettes = **2,600
triangles, growth +1,300** this pass (limit about 3,000).

**One material, and why.** The first build kept the two 619 greens (big
0x4fae3e, small 0x69c94d) and used them on the bridging clumps; the 15 mm scan
then showed a **new words roof-crossing row**: words roof pairs 5 -> 6, the new
row `StaticBatch4 [words-puzzles/Puzzle0Closed] || StaticBatch5
[words-puzzles/Puzzle0Closed]`, 41 crossings, max 0.61 m, at (-16.42, 7.80,
-29.86) - the bridging leaves meeting the clumps in the other colour batch.
Since overlapping clumps cannot be closed without contact, all ten clumps now
use one mid bright green `0x5cc041` with the same slight emissive
`0x1e5a16` at 0.36 (was two shades at 0.32 / 0.40), i.e. one static batch; the
row went back to 5 pairs. The look costs the two-tone depth: the crown is
slightly less bright than the old light-green clumps and less varied than the
two-tone.

Triangle counts (dump, visible):
- crown 1,300 -> **2,600** (+1,300);
- words puzzle nodes 21,720 -> **23,020** (+1,300), `Puzzle0Closed` 2,120 ->
  3,420 (+1,300), every other words puzzle node equal;
- words zone (scanner) 254,786 -> **256,086** (+1,300).

## 4. Cove ridge arc mid-bulge

**Cause and exact numbers.** Each ridge is a torus (R 0.8 / 1.15 / 1.5, tube
0.05) in the valve face at centre plane z 0.62, so its inner surface was at
z 0.57. The valve is the ellipsoid semi-axes (1.55, 2.0, 0.55); at the three
arc apexes (relative dx, dy from the valve centre and skin z):
- R 0.8 (dx -0.678, dy -0.20): skin z 0.4915 -> gap **7.9 cm**;
- R 1.15 (dx -0.690, dy 0.00): skin z 0.4925 -> gap **7.8 cm**;
- R 1.5 (dx -0.697, dy +0.20): skin z 0.4882 -> gap **8.2 cm**.

**Fix (`buildShellGate`).** The arc's centre plane moves in by 0.08 m:
`ridge.position` z `0.62 -> 0.54`, and the 619 end bend `0.62 * sm -> 0.54 *
sm`, so the ends still end at z 0 (valve mid-plane, inside the ellipsoid).
After: inner surface at the apex z **0.49** against skin 0.4882..0.4925 ->
gap **-0.25 .. +0.18 cm** (touches the skin or sits up to 2.5 mm inside it:
-0.15 cm at R 0.8, -0.25 cm at R 1.15, +0.18 cm at R 1.5). The front read is untouched: all
x/y vertex positions are identical (apex toward the seam still at x 0.072 /
0.060 / 0.053 with the 0.05 tube, outer edge within 0.03 m of the seam; seam
gap unchanged). Same torus, 140 triangles per arc, no vertex change. Cove
puzzle nodes 18,948 tris before and after.

## 5. Plate margins and the frame-top clip

**Fix (plate, not text or world place).** In `island_runtime.gd::_add_portal`
the sign stack is widened by 0.60 m at the same heights: wood frame 11.28 ->
11.88 m, cream rule 10.98 -> 11.58 m, dark field 10.66 -> 11.26 m. Font
(`font_size 66`, `pixel_size 0.0274`), line heights and the sign's world
position are unchanged. The glyph block keeps 0.30 m more margin on each
side (measured: about 15 px of dark field between the final "t" and the cream
rule in the `621a-sign-cove-plate` close-up at 11 m; about 11 px at the
12.7 m player-height stand), so the final "t" of "Pebblecount" no longer
touches the border (`621a-sign-cove-plate`, `621a-sign-lantern-player`,
`621a-sign-path-side`). The 619 "touching the border" was the dark field edge,
not the cream rule.

**Frame-top clip: a camera-framing matter.** In the 619 `sign-lantern-player`
and `sign-path-side` stills the plate's first line was cut by the top of the
frame because the fixed stand aimed 5.0-5.2 m above eye height from 1.5 m eye
height at 17 m: the plate centre was above the frame. The sign itself is not
clipped by anything in the world. The 621 stands are re-aimed (same player eye
height 1.5 m on the worn path, same fov 76-72) and frame both full plates.
A still cannot settle what a player sees while walking: the in-game chase
camera's height and pitch change with ground and distance, so whether the
first line is on screen at every spot of the walk is a camera question, not a
sign question, and no still proves it.

## 6. GLBs, determinism

`node scripts/export-godot-puzzle-stages.mjs godot/build/qa/621-work/glb1`
and again into `glb2`; exit 0 both (`docs/qa/621/export1.log`,
`export2.log`). All six GLBs of build 1 are **byte-identical** to build 2.

| GLB | before (ae36a4c / 11.107) | after (621) | delta |
|---|---|---|---|
| `cove-puzzles.glb` | 1,375,984 B `b83ecd01...dd3ddf` | 1,375,988 B `4b26952f...cdf939b` | **+4 B** |
| `words-puzzles.glb` | 2,656,132 B `c18b3d23...8ba0e9` | 2,913,140 B `2f28e547...a74dc429` | **+257,008 B** |
| grove / hollow / peaks / falls | 2,346,836 / 489,444 / 831,152 / 3,471,984 B | same, same sha256 | 0 |

## 7. Scanner (15 mm, six zones)

Both sides come from kept dumps: **before** = `godot/build/qa/619-work/dump`
with scan summary `godot/build/qa/619-work/scan_after.txt` (the 11.107 baseline
619 left, the tree 621 started from); **after** = `godot/build/qa/621-work/dump`
and `docs/qa/621/scan_after.txt`. The earlier version of this table quoted
616/617-work numbers (cove 417 surfaces, grove 87 pairs, hollow 47 pairs); the
values below are the kept 619 and 621 dumps.

| zone | tris before -> after | surfaces | coplanar pairs | coplanar tri pairs | roof crossing node pairs |
|---|---|---|---|---|---|
| cove | 213,113 -> 212,681 | **414 -> 413** | 59 -> 59 | 1,548 -> 1,548 | **9 -> 9** |
| grove | 332,822 -> 332,822 | 620 -> 620 | **86 -> 86** | 1,608 -> 1,607 | **24 -> 24** |
| hollow | 334,540 -> 334,540 | 370 -> 370 | **45 -> 47** | 2,658 -> 2,665 | **13 -> 13** |
| peaks | 167,915 -> 167,915 | 353 -> 353 | 64 -> 64 | 4,048 -> 4,048 | **1 -> 1** |
| words | 254,786 -> 256,086 | **582 -> 581** | 113 -> 113 | 2,597 -> 2,597 | **5 -> 5** |
| falls | 254,290 -> 254,290 | 610 -> 610 | 123 -> 123 | 3,303 -> 3,303 | **17 -> 17** |

- **No new puzzle-node row.** Puzzle-node roof rows are the same as 619: cove
  `Puzzle0Closed` 1 row / 0.18 m; grove `Puzzle0Closed` 1 / 0.17 m; falls
  `Puzzle5Closed` 2 / 0.44 m (the bar, unchanged); every other puzzle node 0.
- **Words, surfaces 582 -> 581:** the one-material merge in
  `words-puzzles/Puzzle0Closed` (6 -> 5 surfaces) - the five bridging clumps
  and the five rosettes now share one surface. Words tris +1,300 is the crown;
  roof pairs stayed 5 (the first, two-green build showed the 6th row, section 3).
- **Hollow, coplanar pairs 45 -> 47 (+2), tri pairs 2,658 -> 2,665 (+7):** new
  near-coplanar leaf faces where the bridging clumps overlap the five rosettes
  (one crown, one material; not a roof row - hollow roof pairs stay 13).
- **Cove, tris -432, surfaces 414 -> 413, tri pairs unchanged:** non-puzzle
  geometry (scatter and props); the cove puzzle nodes are 18,948 tris before
  and after. Not traced further.
- **Grove:** no grove art changed; coplanar pairs 86 both sides, roof pairs 24
  both, one coplanar triangle pair fewer (1,608 -> 1,607).

## 8. Guards (changed tree, logs `docs/qa/621/guards/`)

| probe | mode | checks / fails | exit | log time |
|---|---|---|---|---|
| `qa_611_windperch` (windperch611) | headless | 40 / 0 | 0 | 10 s |
| `qa_490_hub_guard` | headless | 39 / 0 (Cove arch at (-29.00, -1.42, 2.23), unchanged) | 0 | 5 s |
| `island_hours` (`tests/island_hours_smoke.gd`) | headless | 290 PASS / 0 FAIL, pins 407 / 443 green | 0 | 26 s |
| `qa_327_reach` | headless | 128 / 0 | 0 | 216 s |
| `qa_feel` | windowed 1280x720 | 13 / 0 | 0 | 40 s |
| `qa_579_aim_quest_objects` | windowed 1280x720 | 21 / 0 | 0 | 29 s |
| `qa_579_vines_pointer` | windowed 1280x720 | 12 / 0 | 0 | 15 s |
| `qa_599_closing_card` | windowed 1280x720 | 23 / 0 | 0 | 22 s |
| `qa_599_desktop_menus` | windowed 1280x720 | 23 / 0 | 0 | 38 s |
| `qa_541_cam_occluders` | windowed 1280x720 | 11 / 0 | 0 | 81 s |

`qa_541_cam_occluders` is 11 / 0 here (616 recorded 11 / 1 pre-existing debt on
its own tree; this run is the changed tree and has 0 failures).

No test pin, tolerance or ceiling was changed. `island_hours` stayed green at
the 616 pins: Cove authored stage meshes **407 / 443** (log lines 678-679);
no Cove or words mesh count changed by design (the crown change is inside the
words puzzle GLB, the Cove GLB keeps its triangle count).

## 9. Stills viewed

After stills: `godot/tools/qa/qa_621_stills.gd` (new, evidence only, not in the
suite; windowed D3D12, real GPU, HUD hidden; logs `docs/qa/621/after.log`,
`after_m.log`, `after_17006.log`, `after_621c.log`, exit 0, 1 check /
0 failures). Before: `621b-arrival.png` and `621b-bridge.png` are the 11.107
boot stills `170-06` and `170-09` (copied read-only from the Desktop build);
the other `621b-*` stills are the 619 before-stills from
`docs/qa/619/stills/619b-*` (11.107 code). `docs/qa/621/stills/` holds **25
files**: 12 `621a-*` (1280x720), 2 `621c-*` and 11 `621b-*`. The `621c-*`
pair is new in 621b: `621c-170-06.png` (the `170-06` boot camera, 1920x1050,
child (21,-1,2) at the hub return point, `S621_17006=1` in the script's shot
list) and `621c-cove-gate-height.png` (the 619 `cove-gate-height` stand, now
in the script's shot list). I viewed every after still and the before stills
used below (downscaled copies; full-size crops with grids for the gate rows
and the close-up gap).

- `621b-arrival` (11.107 `170-06` boot camera, child (21,-1,2), 1920x1050) ->
  `621c-170-06` (same camera, retaken on the 621 tree at 1920x1050): before,
  "Pebblecount" reads only as "…blec…" with the lantern in the middle of
  "Cove"; after, the Sun Tree trunk and low leaves still cover the plate's
  left border and the "Pe", the pole's hanging lantern and teal tassels cross
  the middle of "Pebblecount", the pole column and roof cross its right end;
  "Cove" reads whole. **The pole is not cleared in the 170-06 view: earlier
  claim withdrawn.**
- `621a-arrival` / `621c-arrival` (spawn chase camera, child (0,-0.75,30.0),
  camera (0.85,2.50,34.0), fov 70, 1280x720): "Pebblecount / Cove" reads in
  full at the far left, the market lantern pole is right of it, the other
  four plates read as before. **Reads right in the spawn camera only.**
- `621b-bridge` (11.107 170-09) -> `621a-bridge` (same free camera, fov 72):
  before, the beam crossed "Grove", the mast crossed "Letterleaf" and the
  streamers crossed "Letterleaf" and the left border; after, "Letterleaf /
  Grove" reads in full, the beam top (row 180) sits 32 px below "Grove" and
  crosses the plate's bottom frame only, banner rows 207..280, lantern globe
  rows 268..326, the crest rises from the right post right of the plate, and
  the right post and lamp clear the plate edge (x 784). The Cove plate is still
  cut by the frame top at top-left (camera framing, not the sign). **Reads
  right.**
- `621b-sign-lantern-player` (619 stand, old plate) -> `621a-sign-lantern-player`
  (player eye 1.5 m on the worn path at (-20.4, 2.0), re-aimed to (-31.2,
  +4.7, -6.3), fov 76): before, "Pebblecount" filled the left top and its
  first line was cut by the frame top; after, both full plates read
  ("Pebblecount / Cove" left over its arch, "Letterleaf / Grove" right) with
  margins at both ends and nothing clipped by the frame; the hanging lantern
  is at centre. **Reads right.**
- `621b-sign-path-side` (619 stand) -> `621a-sign-path-side` (player eye at
  (-20.0, 0.8), fov 76): same result, both full names with clear margins, no
  frame-top clip. **Reads right.**
- `621a-sign-cove-plate` (close, eye at plate + (4.5, 0, 11.0), fov 60, no
  before still at this stand): "Pebblecount / Cove" whole; the final "t" has
  about 15 px of dark field before the cream rule and wood frame (1280 PNG).
  A pine tree overlaps the plate's left border and the start of the "P" in
  this close-up; the left margin of the text is clear in the two
  player-height stills. In the background of the same still the Grove plate
  is crossed by the bridge gate's right post and crest lamp.
- `621a-sign-grove-plate` (close, fov 60): "Letterleaf / Grove" whole, clear
  margins both sides; no gate in front (that is the 621 bridge fix seen from
  the other side). **Reads right.**
- `621b-cove-arc-close` -> `621a-cove-arc-close` (same 619 stand, left valve,
  eye height 1.55 m): before, the ribs stood off the shell; after, the ribs
  lie on the valve surface along their length, with the 619 hooked tips still
  at the top of the seam; no gap shows between the mid-bulge and the skin.
  **Reads right.**
- `621b-cove-ridges-side` -> `621a-cove-ridges-side` (side at the left valve):
  the ribs lie flat on the shell edge; no standoff seen from the side. The
  stand is very close to the valve so the frame is mostly shell.
- `621b-cove-ridges-height` -> `621a-cove-ridges-height` (player height,
  3.8 m): six arcs in two mirrored fans still on their own valves, seam gap
  kept, ribs now flush on the skin. **Reads right.**
- `621b-hollow-tree-crown` -> `621a-hollow-tree-crown` (player height, 7.5 m,
  from the path): before, five separate rounded clumps with dark sky gaps
  between them; after, one continuous leafy mass across the trunk top with no
  sky gap across the trunk; the crown is a darker single green than the old
  light-green clumps. A thin sky slit still shows at the left edge of the
  silhouette (x≈428..448, y≈247..260 in the 1280x720 still; about 20 px wide
  at its widest, narrowing down), and small V-shaped notches show at the
  silhouette edge where individual leaves meet. **Reads right (colour a little
  darker).**
- `621b-hollow-tree-crown-close` -> `621a-hollow-tree-crown-close` (5.6 m): the
  bridging leaves fill the spaces between the five rosettes, faceted low-poly
  leaves; a thin sky slit about 6-10 px wide (x≈502..520, y≈222..238 in the
  1280 still) still shows at the join just right of centre, under the upper
  mass, and the crown edge has small notches.
- `621b-hollow-tree-height` -> `621a-hollow-tree-height` (12 m): the crown now
  reads as one broad green crown on the dark trunk from further back.
- `621b-cove-gate-height` (619 still, 11.107 code) -> `621a-cove-gate-height`,
  retaken as `621c-cove-gate-height.png` (the 619 6.5 m player-height front
  stand, fov 58): two pillars, lintel with its four hanging cone shells and
  top orb, both valve discs; the six ridge arcs in two mirrored fans lie on
  the valves with pointed ends at the top, seam line kept. **Reads right.**

## 10. Still open after 621

- **`170-06` Cove plate occlusion (still open).** In the `170-06` boot camera
  (child (21,-1,2), 1920x1050; `621c-170-06.png`) "Pebblecount" does not read
  whole: the Sun Tree trunk and low leaves cover the plate's left border and
  the "Pe" (up to x≈882), the pole's hanging lantern (x≈920..932) and two
  teal tassels (x≈932..936, 944..948) cross its middle, and the pole column
  and roof (x≈958..978) cover its right end; "Cove" reads whole (x≈886..924).
  The 4.6 m shift moves the plate only about 2 px sideways in this view (the
  camera looks along the shift line), so it does not clear the pole. Only the
  spawn chase camera view (`621a-arrival.png` / `621c-arrival.png`) reads
  "Pebblecount / Cove" in full.
- In the 170-09 view the beam still crosses the bottom margin of the Grove
  plate below "Grove" (the plate's bottom frame), and the Cove plate's first
  line is still cut by the frame top at top-left. Neither stops a name
  reading.
- The far-bank gate is now asymmetric: its crest sits on the right post only
  (it was centred), with the crest base on the right post's lamp orb. No
  collider or path changed; the gate is scenery.
- The Cove plate now sits 4.10 m left of its arch centre (world x -33.10
  against arch -29.00; it was 0.50 m right before). It still overlaps the
  arch's right (east) side by 1.5 m, so the archway is under the plate's right
  end.
- The crown is one green, so the two-tone depth of the 619 crown is gone, and
  the bridging clumps overlap the five rosettes inside one mesh batch. A thin
  sky slit still shows: at the left edge of the silhouette in
  `621a-hollow-tree-crown` (7.5 m, x≈428..448, y≈247..260, up to about 20 px
  wide at one end) and at the join just right of centre in
  `621a-hollow-tree-crown-close` (5.6 m, x≈502..520, y≈222..238, about 6-10 px
  wide). Both stills also show small edge notches where leaves meet.
- `621a-sign-cove-plate` has a pine in front of the plate's left border and
  the start of the "P", and the bridge gate's right post and crest lamp cross
  the Grove plate in the background of that close-up.
- The 619-before stills used the old sign stands; the 621 after stands are
  re-aimed, so the player-height comparisons are not pixel-identical cameras.

## 11. Not proven

- **No person saw the 621 / 621b stills.** Only the agent viewed them.
- **No hand play** of 621: nobody walked the bridge deck, the Meadow path or
  the Cove/Hollow gates by hand. The bridge gate change was seen only in
  scripted stills and `qa_327_reach`, `qa_490_hub_guard`.
- **No hand walk under the lowered bridge gate**, and the **chase-camera
  clearance under the 2.43 m banner and the 1.78 m lantern was not measured**
  (world heights are from the source constants; the camera was not driven
  under the gate).
- **No full gate suite run.** The 124-entry gate was **not** re-run after 621;
  only the fast guards in section 8. A full gate is owed on the new HEAD.
- **Frame-top clip** of the first line at player height is a camera-framing
  matter and is not proven resolved for the in-game chase camera; the 621
  stills only show re-aimed stands where both full names fit.
- **No boot capture of an exported build** was retaken (no build in this
  piece): `621c-170-06.png` is the 170-06 camera reproduced by the 621 stills
  script at the boot still's stand (child (21.0, -0.969, 2.0), camera (25.06,
  2.28, 1.53), fov 70, yaw 1.4758; window 1920x1050), not a boot still; the
  170-09 proof is `621a-bridge.png` from the same camera code, not a 1920x1050
  boot capture.
- **Cove non-puzzle drift** (tris -432, surfaces 414 -> 413) is not traced
  further; puzzle-node totals are equal except words +1,300 (crown). The words
  surface 582 -> 581 is the `Puzzle0Closed` one-material merge and hollow
  coplanar 45 -> 47 is the overlapping crown clumps (section 7).
- **The two-tone crown loss** (single green) is an art trade-off made for the
  scanner rule; not judged by a person.
- **Gate look from the near bank / market** with the crest on one post was not
  captured in a still; only the 170-09 camera and the player-path stills were.
- **No perf or frame-time measurement** after 621; only triangle counts.

## 12. Commits and state

Branch `godot-development`, start `ae36a4c`. Piece 621 commit `88aee86`:
`src/world/puzzleArt.js`, `godot/world/meadow_world.gd`,
`godot/world/adventure/island_runtime.gd`, `godot/world/adventure/content.json`,
`godot/assets/models/{cove,words}-puzzles.glb`,
`godot/tools/qa/qa_621_stills.gd` (+ generated `.uid`), `docs/qa/621/`,
`docs/qa/621-look-pass.md`, wording fixes in `MISSION_STATE.md`,
`docs/qa/616-puzzle-rows.md` §33, `docs/qa/620-build-11.107.md` §9.
`godot/VERSION` unchanged; Desktop untouched.

Piece 621b (record correction, docs and stills only; no game geometry, GLB,
pin or tolerance change): `docs/qa/621-look-pass.md` sections 1, 2, 4, 5, 7, 9,
10, 11 and 12; `docs/qa/620-build-11.107.md` §9 and §11;
`docs/qa/616-puzzle-rows.md` §33 (the 621 note moved after "stills are the
before."); `MISSION_STATE.md`; `godot/tools/qa/qa_621_stills.gd` (`170-06`
camera step behind `S621_17006=1` at 1920x1050, and `cove-gate-height` added
to the shot list, so a later pass can repeat both); new stills
`docs/qa/621/stills/621c-170-06.png` and `621c-cove-gate-height.png`; logs
`docs/qa/621/after_17006.log` and `after_621c.log`. HEAD = origin, tree clean.
