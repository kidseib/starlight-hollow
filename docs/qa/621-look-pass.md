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
   New screen: beam 172..198, banner 200..277, lantern globe 262..331. The beam
   now sits below "Grove" (150) with a 22 px gap and across the plate's bottom
   margin only; the opening is still 3.7 m over the gate ground (the child's
   walking clearance stays; the lantern bottom is 1.6 m above gate ground).
2. **Crest moved to the right post.** The whole crest assembly (mast, crest
   bar, orb, halo, finial, two flags, two streamers) moved from the gate
   centre to the right post head: `mast_at` `(arch.x, ground + 4.25, arch.z)`
   -> `(arch.x, ground + 4.70, arch.z) + across * 2.65` (base on top of the
   right post's lamp orb). In 170-09 its streamers now end at y 43 .. above
   (out of frame): 9 px above the plate frame top (52); the mast rises at
   x ~817, right of the plate (782); the flags, crest bar and orb are above the
   frame. From the near bank the gate keeps its crest, just on one post.
3. **Posts widened**: far-gate half-spacing `2.45 -> 2.65 m` (posts, stone
   bases, head lamps; 5.30 m opening, was 4.90 m), so the right lamp and post
   start at x ~795, clear of the plate's right edge (782) by ~13 px; the left
   post moves 13 px left and stays clear of the Cove plate.

After (621a-bridge): both lines read in full, "Letterleaf" and "Grove", with
the plate's left, top and right frame edges visible; the beam crosses the
plate's bottom margin (below "Grove") only.

## 2. 170-06 meadow arrival: Cove plate crossed by a pole

**Cause.** At the arrival chase camera (0.85, 2.50, 34.0, fov 70) the Cove
plate at (-29, 2.23) sat at 1280-PNG x 854..1267 - (measured on the 1920x1050
11.107 still, crop x 878..1011 at full res) directly behind the market lantern
pole (x 949..984, a tall pole with a teal pyramid top), which covered the
middle-right of "Pebblecount" and "Cove". The pole is a prop; it was not
moved.

**Fix (only the plate).** `godot/world/adventure/content.json` meadow portal
`cove` gained `"sign_shift": [-4.6, 0]`, and `island_runtime.gd::_add_portal`
now reads an optional `sign_shift` ([dx, dz] in world metres, rotated into
the arch's local frame) and adds it to the positions of the title label, the
dark plate and both title frame quads. The Cove sign stack moves **4.6 m
world -x** (toward the west, screen left in this view): at 41.5 m that is
about 80 px at 1920x1050. Nothing else moves: the arch, portal position, yaw,
travel point, worn path, scatter and collider stay as they are. The plate
still overlaps its own arch (it spans arch -10.5 .. +0.8 m).

Why the plate and not the arch: moving the arch 4.5 m further out would move
the portal travel point, the worn path in `meadow_world.gd` `PATHS` and the
scatter, and would push the arch's bearing from the load-in eye from 46.2 deg
to about 50.8 deg (limit 55 deg, `qa_490_hub_guard`); the plate offset touches
none of those.

After (621a-arrival): "Pebblecount / Cove" reads in full at the far left, with
no pole over it; "Letterleaf / Grove", "Lantern Hollow", "Pattern Peaks" and
"Storysong Glade" read as before.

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
gap **-0.2 .. +0.2 cm** (sits on the skin). The front read is untouched: all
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
side (about 8.5 px at the 17.4 m Cove view), so the final "t" of "Pebblecount"
no longer touches the border (621a-sign-cove-plate, 621a-sign-lantern-player,
621a-sign-path-side). The 619 "touching the border" was the dark field edge,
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

Before = the recorded 11.107 / 619-after numbers in `docs/qa/619-look-nits.md`
(the 620 record gives the GLB hashes and crown count, not a scan table). After
= own dump `godot/build/qa/621-work/dump` and scan `docs/qa/621/scan_after.txt`.

| zone | tris before -> after | surfaces | coplanar pairs | roof crossing node pairs |
|---|---|---|---|---|
| cove | 213,113 -> 212,681 | 417 -> 413 | 59 -> 59 | **9 -> 9** |
| grove | 332,822 -> 332,822 | 620 -> 620 | 87 -> 86 | **24 -> 24** |
| hollow | 334,540 -> 334,540 | 370 -> 370 | 47 -> 47 | **13 -> 13** |
| peaks | 167,915 -> 167,915 | 353 -> 353 | 64 -> 64 | **1 -> 1** |
| words | 254,786 -> 256,086 | 582 -> 581 | 113 -> 113 | **5 -> 5** |
| falls | 254,290 -> 254,290 | 610 -> 610 | 123 -> 123 | **17 -> 17** |

- **No new puzzle-node row.** Puzzle-node roof rows are the same as 619: cove
  `Puzzle0Closed` 1 row / 0.18 m; grove `Puzzle0Closed` 1 / 0.17 m; falls
  `Puzzle5Closed` 2 / 0.44 m (the bar, unchanged); every other puzzle node 0.
- Words: +1,300 tris is the crown; roof pairs back to 5 after the single-green
  change (first build showed the 6th row, section 3).
- Cove tri drop -432 and surfaces -3 are non-puzzle geometry (scatter and
  props); the cove puzzle nodes are 18,948 tris before and after.
- Grove coplanar pairs 87 -> 86 and words surfaces 582 -> 581 are non-puzzle
  drift (no grove or other words art changed).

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
suite; 621a files, windowed D3D12 1280x720, real GPU, HUD hidden; logs
`docs/qa/621/after.log`, `after_m.log`, exit 0, 1 check / 0 failures). Before:
`621b-arrival.png` and `621b-bridge.png` are the 11.107 boot stills `170-06`
and `170-09` (copied read-only from the Desktop build); the other `621b-*`
stills are the 619 before-stills from `docs/qa/619/stills/619b-*` (11.107
code). All 24 files are in `docs/qa/621/stills/`. I viewed every after still
and the before stills (downscaled copies at 800x450; close-ups at full size
for the text check).

- `621b-arrival` (11.107 170-06) -> `621a-arrival` (same chase camera (0.85,
  2.50, 34.0), fov 70): before, the lantern pole stood through the Cove plate
  at centre-left; after, "Pebblecount / Cove" stands at the far left, whole
  and clear, the pole is right of it. **Reads right.**
- `621b-bridge` (11.107 170-09) -> `621a-bridge` (same free camera, fov 72):
  before, the beam crossed "Grove", the mast crossed "Letterleaf" and the
  streamers crossed "Letterleaf" and the left border; after, "Letterleaf /
  Grove" reads in full with all four letters of "Grove" clear, the beam is
  below it, the crest rises from the right post outside the plate, and the
  right post and lamp are clear of the plate edge. The Cove plate is still cut
  by the frame top at top-left (camera framing, not the sign). **Reads right.**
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
  before still at this stand): "Pebblecount / Cove" whole; the final "t" has a
  clear dark gap before the cream rule and wood frame (about 28 px, 1280
  PNG); a pine tree overlaps the plate's left border in this close-up, the
  left margin of the text is clear in the two player-height stills.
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
  sky gap in the silhouette; the crown is a darker single green than the old
  light-green clumps. **Reads right (colour a little darker).**
- `621b-hollow-tree-crown-close` -> `621a-hollow-tree-crown-close` (5.6 m): the
  bridging leaves fill the spaces between the five rosettes; faceted
  low-poly leaves, no hole through the mass.
- `621b-hollow-tree-height` -> `621a-hollow-tree-height` (12 m): the crown now
  reads as one broad green crown on the dark trunk from further back.
- `621b-cove-gate-height` -> `621a-cove-gate-height` (player height, 6.5 m):
  full gate front, lintel seated on the posts, arcs flush on the valves.

## 10. Still open after 621

- In the 170-09 view the beam still crosses the bottom margin of the Grove
  plate below "Grove" (the plate's bottom border), and the Cove plate's first
  line is still cut by the frame top at top-left. Neither stops a name
  reading.
- The far-bank gate is now asymmetric: its crest sits on the right post only
  (it was centred). No collider or path changed; the gate is scenery.
- The Cove plate now sits 4.6 m left of its arch (still over the arch's left
  half). It is no longer centred over the arch in views from the hub side.
- The crown is one green, so the two-tone depth of the 619 crown is gone, and
  the bridging clumps overlap the five rosettes inside one mesh batch.
- `621a-sign-cove-plate` has a pine in front of the plate's left border.
- The 619-before stills used the old sign stands; the 621 after stands are
  re-aimed, so the player-height comparisons are not pixel-identical cameras.

## 11. Not proven

- **No person saw the 621 stills.** Only the agent viewed them.
- **No hand play** of 621: nobody walked the bridge deck, the Meadow path or
  the Cove/Hollow gates by hand. The bridge gate change was seen only in
  scripted stills and `qa_327_reach`, `qa_490_hub_guard`.
- **No full gate suite run.** The 124-entry gate was **not** re-run after 621;
  only the fast guards in section 8. A full gate is owed on the new HEAD.
- **Frame-top clip** of the first line at player height is a camera-framing
  matter and is not proven resolved for the in-game chase camera; the 621
  stills only show re-aimed stands where both full names fit.
- **The 170-09 boot still of an exported build** was not retaken (no build in
  this piece); the after proof is the 1280x720 still from the same camera code,
  not a 1920x1050 boot capture.
- **Origins of two scan drifts** (cove -432 tris / -3 surfaces, grove coplanar
  87 -> 86, words surfaces 582 -> 581) are not investigated; puzzle-node
  totals are equal except words +1,300 (crown). Cove puzzle nodes 18,948 tris
  both dumps.
- **The two-tone crown loss** (single green) is an art trade-off made for the
  scanner rule; not judged by a person.
- **Gate look from the near bank / market** with the crest on one post was not
  captured in a still; only the 170-09 camera and the player-path stills were.
- **No perf or frame-time measurement** after 621; only triangle counts.

## 12. Commits and state

Branch `godot-development`, start `ae36a4c`. Files: `src/world/puzzleArt.js`,
`godot/world/meadow_world.gd`, `godot/world/adventure/island_runtime.gd`,
`godot/world/adventure/content.json`,
`godot/assets/models/{cove,words}-puzzles.glb`,
`godot/tools/qa/qa_621_stills.gd` (+ generated `.uid`), `docs/qa/621/`,
`docs/qa/621-look-pass.md`, wording fixes in `MISSION_STATE.md`,
`docs/qa/616-puzzle-rows.md` §33, `docs/qa/620-build-11.107.md` §9.
`godot/VERSION` unchanged; Desktop untouched. HEAD = origin, tree clean.
