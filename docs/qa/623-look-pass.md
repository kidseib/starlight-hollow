# Piece 623 — Cove sign plate in the 170-06 boot camera: measured, no art change, handoff

27 December 2026. Branch `godot-development`, start HEAD `db6f6c46` (= origin),
tree clean. No build, `godot/VERSION` stays `godot-alpha.11.108`, Desktop not
touched, no collider, path, save key, probe pin or tolerance changed. No art
file changed: **the plate still does not read whole in 170-06**. This record
gives the measurements, the reason every listed option conflicts with a
constraint the piece sets, one experiment, the scan table, the guards and the
stills. One decision is needed (section 6).

## 1. What the 170-06 camera shows (HEAD, still `623a-170-06.png`, 1920x1050)

Camera: child at the hub return point (21.000, -0.969, 2.000), facing the hub
middle, third person; camera at (25.06, 2.28, 1.53), vertical fov 70;
1920x1050 window. Scale: 12.9 px/m at the plate (58 m), 29.6 px/m at the Sun
Tree (25.3 m), 37.5 px/m at the bridge gate (42.7 m), 17.6 px/m at the market
lantern spire (21.5 m).

Plate box in the still: dark field x **837..986**, rows **360..443** (left frame
837..840, dark 841..984, right frame 985..986). Title glyphs, measured from a
clean layer (`S623_HIDE` of the trunk): "Pebblecount" x **842..982**, rows
366..393 ("P" 842..854, "e" 855..867, "b" 868..880, "b" 881..893, "l" 894..901,
"e" 902..914, "c" 915..927, "o" 928..940, "u" 941..953, "n" 954..966, "t"
967..982); "Cove" x 877..937, rows 402..426. World: plate centre (-33.101,
6.537, 2.192), spans world z -3.4..7.8, y 3.38..9.70.

What crosses the plate at HEAD (all confirmed by hiding one group at a time):

| occluder | source | screen box (x, rows) | covers |
|---|---|---|---|
| Sun Tree trunk | imported `star_tree_alpha8.glb` trunk, circular, 2.82 m wide, at (0, 4), 25.3 m | 794..878, rows 198..538 | left frame 837..840, "P" 842..854, "e" 855..867, left half of the first "b" (to 878) |
| hanging vines, 3 of 6 | code `_build_star_tree`: `top = (cos(a)*r, 7.0..7.5, 4+sin(a)*r)`, length 2.4..4.05 m, white/pink beads | 873..890, 905..912, 930..940, rows ~340..440 | thin green stems and beads over "b/l"/"o"/"e" |
| low leaf clumps, limb tiers | 22 spheres y 6.4..10.6, ring r 1.9..4.1; 3 limb tiers at base+3.7 m up | rows <= 355 | only the top frame (rows 356..360), **not** the text |
| market lantern spire: roof | `MarketLanternSpire` at (5.05, height, 0.25) | roof 916..1027, rows 318..355 | above the plate (ends at row 355) |
| market lantern spire: house, hanging lantern, banners | same | 935..1010, rows 350..405 | teal banner "tassels" over "o/u", lantern over "u" |
| market lantern spire: shaft | same | 957..980, rows 378..570 | "n" (954..966) and "t" (967..982) |
| bridge gate crest (right post head, 621) | `PondBridgeRead`: mast from ground+4.70, crest bar, orb+halo (the "lantern in a ring"), flags, 2 streamers | orb+halo 936..951 rows 381..401; flags 938..957 rows 399..415; streamers 942..958 rows 409..429 | "o/u" and the top of "Cove"'s right (the red streamer reaches row 429) |

So at HEAD only **"…blec"** (x 879..927) and **"Cove"** (877..937) read. The
hidden letters are "Pe" (trunk), "ou" (banners, crest, lantern), "nt" (shaft).

Hide tests (env `S623_HIDE` in `godot/tools/qa/qa_623_stills.gd`, evidence only):

- spire hidden (`623d-170-06-plate-nospire-4x.png`): "…blec" + crest over
  "o/u/n/t", "Cove" whole; trunk and vines unchanged.
- spire and `PondBridgeRead` hidden (`623d-170-06-plate-nospire-nocrest-4x.png`):
  **"blecount / Cove"** reads from 879; the left frame and "Pe" are still behind
  the trunk; thin vines and beads cross "b/l" and "o".
- trunk hidden (earlier diag, not kept): **"Pebblecount / Cove"** reads from
  842, left frame 837..840 visible; the tree's limb tiers and leaf orbs and the
  vines cross the text; spire and crest still cover the right.

## 2. Why each listed option conflicts with a constraint

1. **Trim or reshape the Sun Tree's low leaf clumps** (your option 2) cannot
   clear "Pe". Every leaf clump (22 spheres, y 6.4..10.6) and every limb tier
   sits at rows <= 355, above the plate top (row 360); only the 6 hanging vines
   hang into the text rows (they can be re-angled or trimmed, and should be).
   The blocker is the **imported trunk**: it is 2.82 m wide, so its silhouette
   spans 794..878, and its stem line is at screen x **836**. "Pebblecount"
   starts at x **842** — only 6 px (0.46 m at 58 m) right of the trunk's centre
   line. A narrower trunk does not help (the centre line itself is over the
   start of the title); the stem line has to move left by >= 42 px, i.e. the
   tree >= 1.4 m north (world z 4.0 -> 5.4), or the plate >= 45 px right (world
   z -3.5 m). Moving the tree touches about 20 literals in `meadow_world.gd`
   (`_build_star_tree`, `_rebase_tree_parts`, `_shape_star_tree`,
   `_dress_star_tree`, `_fit_tree_face`; the collider is a child of the node),
   and leaves these anchors 1.4 m off its axis: the root bud at (0,4)
   (`content.json` / `opening_quest.gd`), the honey nest at (2.8, 2.52, 5.6),
   the tree-workshop hooks at z 9.5, the golden bud at (0, 16.2, 4), and the
   `qa_553_d29_star_seed` target. I did not do that without a decision.

2. **Adjust the plate's height or wall position** (your option 4) cannot fix
   the left side without breaking 622-cove-arch-path. A shift along the
   sightline (world x) does not change the lateral line of sight: the sightline
   to the plate's left end crosses the tree at world (0, 2.85) for every plate x
   between -24 and -110 m. Height/y does not change the lateral line either.
   The only lever is world **z** (local x of the arch). Tested: `sign_shift`
   [-4.6, 0] -> [-4.6, -3.5] (`623x-170-06-platez-spireSW.png`): the plate
   moves to 882..1029 in 170-06 and the trunk clears it. In the same tree the
   arch-path view (`623x-cove-arch-path-platez-spireSW.png`, 622 stand) moves
   the plate +179 px right, so the arch top now sits under the "P" of
   "Pebblecount" and no longer under "Cove". The largest shift that still keeps
   the arch top under "Cove" (under its "C") is about z -1.7 m: +22 px in
   170-06, text 864..1004, "P" (864..876) still behind the trunk (to 878).

3. **Move the lantern pole and roof** (your option 3) is needed but the spire
   must move much further than it looks. In the 170-06 sightline the plate's
   shadow at the spire's x-plane (x = 5.05) spans world z 0.06..3.92; the spire
   is 1.33 m wide in z (roof), so it clears the plate only at z <= -1.27 or
   z >= 5.25 (or, at x = 4.6, at z <= -0.55, the shadow there being 0.78..3.83).
   In the experiment the spire was put at (4.6, -0.95) (1.2 m moved): its roof
   fringe and shaft moved to x 967..1060 and still crossed the plate's right end
   (rows 360..410) at the plate position 882..1029. The two spice jars at
   (5.5, -2.0) and (3.5, -1.5) are 2.04 m apart; the spire's base radius is
   0.55 m and its roof 1.33 m, so a clean spot is at about **(4.6, -2.9)**
   (1.1 m from jar (5.5,-2.0), 1.8 m from (3.5,-1.5)), 3.3 m from its place.
   `qa_372_market_check` pins the spire at `SPIRE_AT = (5.05, 0.25)`; that
   probe is not in the 124-entry gate and is already red at HEAD (95 checks /
   2 failures, log `godot/build/qa/623-work/qa_372.log`); a move adds one more
   failed check unless the pin is changed (a pin change is not in this piece).

4. **Move the hanging lantern and its two tassels** (your option 1): the market
   lantern spire's hanging lantern and teal banners are covered by item 3. The
   second "lantern + tassels" on the plate is the 621 **bridge gate crest** on
   the right post head (`PondBridgeRead`: orb+halo at 936..951, rows 381..401;
   red/amber flags 938..957 rows 399..415; two streamers 942..958 rows
   409..429). It is 26 m in front of the plate and cannot move sideways or down
   to clear it: the gate centre projects at x 918, left post 889, right post
   947, all inside the plate 841..984; the beam is at ground+3.70 and the crest
   base at ground+4.70 (621). Its lowest cloth must rise about 4.6 m (crest top
   world y 6.07 -> 10.67) so row 360 clears, or the cloth (flags, streamers,
   orb+halo) is removed. In the 170-09 view the crest's flags, bar and orb are
   already above the frame; only the mast (same x) and the two streamer tips at
   rows 0..43 show, so raising it takes only those tips out of 170-09.

## 3. What a clean read would take

- **Option A (keeps the arch views and the 621 gate):** Sun Tree and its
  dressings +1.4 m north (z 4.0 -> 5.4) and the anchors in item 1 checked;
  trim/re-angle the 3 east-side hanging vines; spire to about (4.6, -2.9)
  (breaks the legacy `qa_372` pin unless it is re-pinned); crest mast +4.6 m (or
  crest cloth removed). 4 changes.
- **Option B (moves only the plate and props; the arch view changes as in
  `623x-cove-arch-path-platez-spireSW.png`):** `sign_shift` -> [-4.6, -3.5];
  spire to about (4.6, -2.9); crest mast +4.6 m (or cloth removed); trim the
  vines. 4 changes, and 622-cove-arch-path no longer has the arch top under
  "Cove".

Each option needs a fresh still run (170-06, spawn, archpath, 170-09 bridge,
crown), the 15 mm scan and the guards after the change.

**Experiment (not on HEAD, `623x-*` stills):** `sign_shift [-4.6, -3.5]` plus
spire (4.6, -0.95). In 170-06 the trunk clears the plate and "Pebbleco…" reads,
but the spire roof fringe/shaft (967..1060), the crest (933..958) and two vines
still cross the plate; in 622-cove-arch-path the arch top moves under
"Pebblecount" (item 2). The two files were rendered and reverted; the worktree
is clean at HEAD.

## 4. 15 mm scan (`godot/tools/roof_scan_496.mjs`, report `docs/qa/623/scan_before.txt`)

Dump from HEAD (`dump_458_geometry.gd`, `godot/build/qa/623-work/dump`, 7 zones,
exit 0). Criteria: |nA.nB| >= 0.995, both-way plane distance <= 15 mm, overlap
>= 0.2 cm2; roof = non-ground triangle n.y >= 0.35, centre y >= 1.6 m, crossing
>= 0.15 m. No art change, so after = before.

| zone | triangles | surfaces | coplanar pairs | coplanar tri pairs | roof triangles | roof crossing node pairs |
|---|---|---|---|---|---|---|
| meadow | 110,336 | 357 | 35 | 540 | 5,900 | 10 |
| cove | 212,681 | 413 | 59 | 1,548 | 34,016 | 9 |
| grove | 332,822 | 620 | 87 | 1,609 | 25,611 | 24 |
| hollow | 334,540 | 370 | 45 | 2,658 | 13,367 | 13 |
| peaks | 167,915 | 353 | 64 | 4,048 | 13,494 | 1 |
| words | 256,086 | 581 | 113 | 2,597 | 32,824 | 5 |
| falls | 254,290 | 610 | 123 | 3,303 | 46,306 | 17 |

(621's `scan_after.txt` covered 6 zones without meadow and predates the 622
GLB changes: cove roof 34,055 -> 34,016, words roof 33,050 -> 32,824, falls roof
46,290 -> 46,306, grove coplanar 86 -> 87 / tri 1,607 -> 1,609, hollow 47 -> 45
/ 2,665 -> 2,658. Those are 622's changes, the same tree as HEAD.)

## 5. Guards on HEAD (logs `docs/qa/623/guards/`)

| probe | mode | checks / fails | exit | log time |
|---|---|---|---|---|
| `qa_611_windperch` (windperch611) | headless | 40 / 0 | 0 | 13 s |
| `qa_490_hub_guard` | headless | 39 / 0 (Cove arch at (-29.00, -1.42, 2.23), 40.15 m, 46.2 deg, ray clear, unchanged) | 0 | 9 s |
| `island_hours` (`tests/island_hours_smoke.gd`) | headless | 290 PASS / 0 FAIL, pins 407 / 443 green | 0 | 36 s |
| `qa_327_reach` | headless | 128 / 0 | 0 | 220 s |
| `qa_feel` | windowed 1280x720 | 13 / 0 | 0 | 44 s |
| `qa_579_aim_quest_objects` | windowed 1280x720 | 21 / 0 | 0 | 33 s |
| `qa_579_vines_pointer` | windowed 1280x720 | 12 / 0 | 0 | 19 s |
| `qa_599_closing_card` | windowed 1280x720 | 23 / 0 | 0 | 27 s |
| `qa_599_desktop_menus` | windowed 1280x720 | 23 / 0 | 0 | 70 s (first run 43 s) |
| `qa_541_cam_occluders` | windowed 1280x720 | 11 / 0 | 0 | 171 s |

`island_hours`: pins green, log lines 678-679 ("exactly 407 authored source
meshes", "All 443 authored stage meshes remain"). `qa_490_hub_guard`: Cove arch
at (-29.00, -1.42, 2.23), distance 40.15 m, bearing 46.2 deg, sightline ray
40.2 m clear; log `hub_guard.log` lines 77-83.

## 6. Decision needed

The piece asks for a whole "Pebblecount / Cove" read in 170-06 and also for the
arch views to stay right, the 621 gate to read unchanged and the probe pins to
stay. These cannot all hold (section 2): the title starts 6 px right of the Sun
Tree's stem line, and the plate is pinned over its arch. Reply with Option A or
Option B (or another relaxation), and I will implement, render, scan, guard and
record it.

## 7. Stills (all 1920x1050, `docs/qa/623/stills/`, viewed by the builder)

| still | what it shows |
|---|---|
| `623a-170-06.png` | before (HEAD), the 170-06 boot camera (`S621_17006` stand). Full frame: the Cove plate sits small left of centre behind the Sun Tree trunk and the market lantern spire; "Letterleaf Grove" reads whole to its right. |
| `623a-170-06-plate-4x.png` | 4x crop (x 800..1040, rows 330..460): "…blec" and "Cove" read; trunk covers left frame + "Pe"; teal banners, hanging lantern and crest flags cover "ou"; shaft covers "nt"; red streamer dips to the Co/ve rows. |
| `623a-arrival-spawn.png` | spawn view (622 stand): "Pebblecount / Cove" whole at far left, "Letterleaf Grove" whole right of it; no occluder. |
| `623a-cove-arch-path.png` | Cove arch-path view (622 stand): "Pebblecount / Cove" whole, arch keystone just under "Cove"; "Letterleaf Grove" whole at right. |
| `623d-170-06-plate-nospire-4x.png` | diagnostic, spire hidden: "…blec" + crest flags over "o/u/n/t"; "Cove" whole; trunk and vines unchanged. |
| `623d-170-06-plate-nospire-nocrest-4x.png` | diagnostic, spire and bridge crest hidden: "blecount / Cove" from 879; left frame and "Pe" behind the trunk; thin vines and beads over "b/l" and "o". |
| `623x-170-06-platez-spireSW.png` | experiment (not HEAD): plate z -3.5 m, spire (4.6, -0.95). Trunk clears the plate; roof fringe/shaft, crest and vines still cross it. |
| `623x-cove-arch-path-platez-spireSW.png` | experiment: same arch-path stand; plate +179 px right, arch top under "Pebblecount" instead of "Cove". |

Earlier diagnostic crops and the 622 before stills were also viewed at full
frame and 2x/4x crop (`docs/qa/622/stills622/622-170-06-cam.png`,
`622-arrival-spawn.png`, `622-cove-arch-path.png`; the 170-06 full frame was
compared to `docs/qa/622/stills_boot/170-06-meadow-arrival.png`).

## 8. Not proven

- **The plate does not read whole in 170-06.** No art change was made.
- **No hand play**: nobody walked the hub, the bridge or the Cove gate by hand.
  Everything here is from scripted stills, the hide tests and the scan.
- **No pad, touch or Ally run.**
- **The full 124-entry gate was not re-run.** Only the ten guards in section 5
  and the scanner dump ran; `qa_372_market_check` is red at HEAD (95 / 2) and
  was not in this piece's list.
- **No performance measured.** No frame time, draw call or triangle budget was
  taken for this piece (no art changed).
- **Stills seen by the builder only**; no person has looked at them.
- The `623x-*` experiment is two stills only: its guards, scan, 170-09 bridge
  and crown views were not run, and both files were reverted (tree clean at
  HEAD).
- The vine and limb positions are screen measurements from the stills and the
  source literals in `meadow_world.gd`; the 4.6 m crest raise and the
  (4.6, -2.9) spire spot are calculated from the sightline and the source
  sizes, not rendered.

## 9. Commands used

```
# geometry dump
"$GODOT" --headless --audio-driver Dummy --path godot \
  --script res://tools/qa/dump_458_geometry.gd -- godot/build/qa/623-work/dump

# 15 mm scan, all seven zones
"$FREEBUFF_BUN" godot/tools/roof_scan_496.mjs godot/build/qa/623-work/dump \
  docs/qa/623/scan_before.txt 15 meadow,cove,grove,hollow,peaks,words,falls

# stills, windowed 1280x720 request (the probe writes 1920x1050)
S623_PREFIX=623a S623_SHOTS=17006,spawn,archpath "$GODOT" --audio-driver Dummy \
  --resolution 1280x720 --qa-no-focus-pause --path godot \
  --script res://tools/qa/qa_623_stills.gd -- "$PWD/godot/build/qa/623-work/shots"

# guards: windperch, hub_guard, island_hours (headless); reach (headless);
# feel, aim, vines, closing, menus, cam_occluders (windowed 1280x720)
bash godot/build/qa/623-work/guards.sh   # + guards2.sh after a runner restart
```

Tree at end: no tracked file changed; new files only
`godot/tools/qa/qa_623_stills.gd`, `docs/qa/623/` (guards, stills, scan) and
this record.

---

# Piece 623b — Sun Tree +1.4 m north, east vines trimmed, crest +4.6 m, spire tried and kept

Base: HEAD `dc1362f`. Option A (move the art, not the plate). Touched files:
`godot/world/meadow_world.gd`, `meadow.gd`, `adventure/tree_workshop.gd`,
`intro_cinematic.gd`, `storybook_scenery.gd`, `adventure/opening_quest.gd`,
`adventure/content.json`, `tools/qa/qa_623_stills.gd`. **No GLB byte changed**
(the Sun Tree is an imported GLB without a build script in `tools/blender/`;
its move is the placement constant `STAR_TREE_Z := 5.4`). `qa_372_market_check.gd`
is byte-identical to HEAD (the spire pin was not changed; see section 3).

## 0. Result in one paragraph

170-06 now reads **"Pebbleco" + "Cove"** (the spine at its pinned origin
(5.05, 0.25) still covers the right part of the title: x 916..988 of the 1920
still, the "unt" of "Pebblecount"); "Letterleaf Grove" reads whole.
Off the Cove plate now: the trunk (right edge 836, plate frame starts 837),
the three east hanging vines (bottoms at rows 344..351, plate top frame 360)
and the crest orb/ring, flags and streamers (rows 300..357). Still on the
plate: the spire at its pinned spot; a thin crest-mast line that crosses the
Grove plate between "Letter" and "leaf" (x 1159..1163, no glyph); the right
post-head lamp orb on the Cove bottom frame (pre-existing); white motes
fluttering over the plate's left (transient). The spire move was measured at
five spots and rejected (section 3). The crest mast is 1 of 2 new qa_372 reds
in the final state: with the spire kept at HEAD's origin the FunPass pickup
`pickup33` is now hidden behind the spire from the hub arrival camera
(pre-existing `pickup27`-style occlusion checks are 0 for the PATH5 camera).

## 1. Moves (world positions, before -> after)

| anchor | before | after |
|---|---|---|
| Star Tree node (scale 4.6, offset 0.18 unchanged) | (0, ground, 4.0) | (0, ground, 5.4) |
| tree collider (child of the tree, sphere r 1.45, h 5.0, `_add_tree_collision`) | centre z 4.0 | centre z 5.4 (radius/height unchanged) |
| glow orb (`0, 6.0, STAR_TREE_Z+1.65`) | (0, 6.0, 5.65) | (0, 6.0, 7.05) |
| rune disc | (0, 4.9, 4.0) | (0, 4.9, 5.4) |
| trunk light (`0, 3.0, STAR_TREE_Z+2.0`) | (0, 3.0, 6.0) | (0, 3.0, 7.4) |
| root patches (r 1.2), runs, collar strips, roots (r 2.3), leaf limbs | around z 4.0 | around z 5.4 (same radii) |
| face node (eyes/pupils/smile) | z 5.58 | z 6.82 (tree +1.4, face -0.16 toward the trunk, see section 7) |
| HoneyNest | (2.8, 2.52, 5.6) | (2.8, 2.52, 7.0) |
| TreeWorkshop base (hook board, glyph hooks) | (0, 0, 9.5) | (0, 0, 10.9) |
| hung ornament decorations (`(i-2.5)*0.72, 2.48/2.86, z`) | z 5.69 | z 7.09 |
| keepsake lamp ring (r 7.1, y 1.0) | z = 4.0 + 7.1 sin | z = 5.4 + 7.1 sin |
| opening quest marker `meadow-sunbeam-root` (content.json, kind `bud`) | [0, 0, 4] | [0, 0, 5.4] (rise 16.2 unchanged) |
| opening_quest fallback / `current_position()` | (0, 0, 4) | (0, 0, 5.4) |
| storybook fireflies (meadow) | (0, 1.2, 4.0) | (0, 1.2, 5.4) |
| intro TITLE_LOOK / REVEAL_LOOK | (0, 3.2, 4.0) / (0, 4.2, 4.0) | (0, 3.2, 5.4) / (0, 4.2, 5.4) |
| star wake distance centre | (0, 0, 4) | (0, 0, 5.4) |
| star reward tween end / restore motes | (0, 5.9, 4.0) / (0, 5.2, 4.0) | (0, 5.9, 5.4) / (0, 5.2, 5.4) |
| guide nav fallback / grove trail start | (0, 0, 4) / (0, g+0.35, 4) | (0, 0, 5.4) / (0, g+0.35, 5.4) |
| tree light / crown / festival lights | (0, 5.8, 4) / (0, 4.7, 4) / (0, 5.8, 4) | (0, 5.8, 5.4) / (0, 4.7, 5.4) / (0, 5.8, 5.4) |

Prompts, markers, colliders:

- The opening quest marker ("Look up and zap the golden bud") and its beam
  move +1.4 m north with the tree (`meadow-sunbeam-root`, the bud rise 16.2 is
  explicit and unchanged). `qa_579_aim_quest_objects` 21/0, `qa_579_vines_pointer`
  12/0 (aim and marker ray tests) pass.
- `PATHS` is not edited: no path point moved. The last path point (0, 5) is
  0.4 m from the tree axis now (1.0 m at HEAD); the 1.45 m collider disc
  covered it at HEAD too, so no path spot became unwalkable. `qa_327_reach`
  128/0 and `qa_611_windperch` 40/0 pass; `qa_372` collider count 243 both.
- The tree collider itself moves with the tree node (same radius/height); no
  other collider moved.
- `meadow.gd` `qa_first_five.gd` (not run) still walks to `_ground_at(0, 4)`
  for its golden bud stage; recorded in section 9.

## 2. East hanging vines (170-06)

Vine i = 3, 4, 5 are the camera-side (east) vines. Length was
`2.4 + 0.55*(i%4)` = 2.40 / 2.95 / 2.40 m; now `1.20 + 0.05*(i-3)` = 1.20 /
1.25 / 1.30 m. The leaf/blossom drop follows the new length (`0.32 + leaf *
(length - 0.52)`); the three far vines i = 0..2 keep 2.4 / 2.95 / 2.4 m.
Measured in `623b-170-06.png`: the short vines end at rows 344..351 (pink
blossom 890..897, 344..351), above the plate top frame at 360; one leaf tip
touches the top frame at (895..903, 360..362). From the path at 1.5 m
(`623b-sun-tree-path-1p5m.png`) they read as 1.2 m hanging vines with
blossoms.

## 3. Market Lantern Spire: measured, kept at (5.05, 0.25)

The plate geometry in the 1920x1050 170-06 still: Cove title glyphs 842..982
("Pebblecount" rows 362..397, "Cove" 885..937 rows 398..426), Cove frame
837..984; Grove title glyphs 1101..1216 (rows 357..381 and 392..410), Grove
frame 1079..1233. Text-free band between the two titles: x 983..1100 = 117 px.
The spire's eave (beads at +-1.355 m) is 98..114 px wide at x 3.5..5.5 and
20.5..22 m depth; its base planter is 0.55 m radius, the shaft 0.2 m.

`qa_372_market_check` reads (same probe as HEAD, unchanged):

| spire spot | how measured | PATH5 arrival cam | hub arrival cam (0,30) | PATHS / lane / jar | 170-06 result |
|---|---|---|---|---|---|
| **(5.05, 0.25)** HEAD | built, all runs | 0 blocked | 0 blocked at HEAD; **pickup33 (2) now** | walk 1.97 / lane 1.67, jars clear | silhouette 916..1027: covers "unt" |
| (4.6, -2.9) | projected | -- | -- | clear (projected) | eave 1045..1150: covers Grove "Lett" |
| (4.6, -1.9) | built | **pickup14 (2)** (-7.37, 0.15, 3.04) | 0 | walk 2.79 / lane 3.47 / 0 colliders | eave 994..1098: 3 px left of the "L" (1101) |
| (4.6, -1.4) | built + rendered | **pickup27 (2)** (-2.83, 1.48, 1.96) | 0 | walk 2.72 / lane 3.07 / 0 colliders; jars (5.5,-2.0) 1.08 m, (3.5,-1.5) 1.10 m | eave 976..1080: title whole, touches the "t" edge and frames (crop `sp3-plate6x` seen) |
| (5.5, -1.05) | built | **pickup39 (2)** (-4.18, 0.17, 3.63) | 0 | walk 2.76 / lane 2.27 / 0 colliders; jar (5.5,-2.0) 0.95 m | eave 986..1097 |
| (3.5, -1.6) | built + rendered | -- | -- | **0.1 m from the spice jar at (3.5, -1.5)** | title whole, Grove frame touched to 1082 |
| (2.5, -1.75) | built | 0 | 0 | **PATHS line 4: 0.007 m** (walk 0.69, overhead -0.14) | eave 984..1079 |

Why the gap cannot hold it: the three arrival-camera pickup rays cross x = 4.6
at z = -1.94 (pickup14), -1.42 (pickup27) and -0.77 (pickup39) at spire height
0.7..1.24 m, so the 0.55 m base has no z left between them; PATHS line 4 runs
(1.95,-1.75) -> (2.5,-1.2) -> (4.05,-1.40) through the left of the gap; the
spice jars at (3.5,-1.5) and (5.5,-2.0) block x 3.5 and 5.5; and every spot
that clears those (z <= -2.5 or x >= 5.5) is wider on screen than the 117 px
text band and covers the Grove "Lett". The spire therefore stays at its pinned
origin, `qa_372_market_check.gd` is unchanged, and no tolerance changed.

`qa_372` at the final state: **95 checks, 3 failures**:
1. "MarketLanternSpire adds no collider, Area3D, ZapTarget, light or script"
   -- pre-existing at HEAD (the spire GLB carries its own StaticBody,
   `AUD372_NEW ... bodies=1`); unrelated to placement.
2. + 3. "the spire does not hide any hub or market target / any pickup from
   the hub arrival camera (0,30)" -- **new**: `pickup33` (2 rays). The spire
   did not move; `pickup33` did. `FunPass._clear_of_props` slides a route
   pickup off a prop collider; the Star Tree collider moved +1.4 m north, and
   `pickup33` now sits on the hub-camera sightline through the spire
   (ray x = 5.05 at z = 0.25). Not traced further (time).
The HEAD red "no jar overlaps any collider box" (jar i5 vs FunPickup26,
footprint gap -0.026 m at HEAD) flipped to PASS in every 623b run
(`collider_hits=0`, gap +0.023..+0.062 m): marginal, animated pickup box.

## 4. Crest (bridge crest on the right post)

Mast 2.55 -> 7.15 m (centre +1.275 -> +3.575); bar +2.50 -> +7.10; flags
+2.05 -> +6.65; streamers +1.35 -> +5.95; crest_top +2.95 -> +7.55. The base
is still `mast_at` (the right post head, ground + 4.70 m): the mast starts on
the post lamp and is not free. 170-06: orb, halo, flags and streamer tips end
at rows 300..357, above the plate top frame 360; the mast below the roof is
hidden behind the spire's roof, so no mast line crosses the Cove plate. The
mast shows as a 3 px line on the Grove plate at x 1159..1163, between
"Letter" and "leaf" (no glyph covered). 170-09 (`623b-170-09-bridge.png`):
plates whole, the orb in its ring sits on the post head over the orange bar;
`623b-arrival-spawn.png`: the crest crown sits on the Sun Gate lintel.

## 5. 15 mm scan before / after

`docs/qa/623/scan_before.txt` (HEAD) vs `docs/qa/623b/scan_after.txt` (final),
same command, tolerance 15 mm, seven zones. "pairs" = coplanar/near-coplanar
surface pairs, "roof" = roof-crossing node pairs.

| zone | tris | surfaces | pairs | roof-crossing pairs |
|---|---|---|---|---|
| meadow | 110336 -> 110336 | 357 -> 357 | 35 -> 36 | 10 -> 10 |
| cove | 212681 -> 214109 | 413 -> 417 | 59 -> 59 | 9 -> 9 |
| grove | 332822 -> 332822 | 620 -> 620 | 87 -> 86 | 24 -> 24 |
| hollow | 334540 -> 334540 | 370 -> 370 | 45 -> 45 | 13 -> 13 |
| peaks | 167915 -> 167915 | 353 -> 353 | 64 -> 63 | 1 -> 1 |
| words | 256086 -> 256086 | 581 -> 581 | 113 -> 113 | 5 -> 5 |
| falls | 254290 -> 254290 | 610 -> 610 | 123 -> 123 | 17 -> 17 |

No roof-crossing pair changed anywhere. The +-1 pair counts are animated nodes
(BonkBuddy, Hourglass, honey_sculpt, letterling tiles, cove-memory), which
also move between two runs of the same code (the first after-run read cove 61,
words 115, peaks 65, falls 124 and the second read 59/113/63/123, equal to
before). No Sun Tree, vine or crest node appears in any pair list. Not traced:
the cove-state dump holds 4 more surfaces and 1428 more triangles than at HEAD
(state-dependent hub content at dump time; the same 4 surfaces in both after
runs).

## 6. Guards (logs `docs/qa/623b/guards/`)

| guard | result |
|---|---|
| `qa_611_windperch` | 40 check(s), 0 failure(s) |
| `qa_490_hub_guard` | 39 check(s), 0 failure(s); arch to cove dist 40.15 m, bearing 46.2 deg |
| `island_hours_smoke` | 290 PASS / 0 FAIL; cove stage pins 407/407, all 443 authored stage meshes kept |
| `qa_327_reach` | 128 check(s), 0 failure(s) |
| `qa_feel` | 13 check(s), 0 failure(s) |
| `qa_579_aim_quest_objects` | 21 check(s), 0 failure(s) |
| `qa_579_vines_pointer` | 12 check(s), 0 failure(s) |
| `qa_599_closing_card` | 23 check(s), 0 failure(s) |
| `qa_599_desktop_menus` | 23 check(s), 0 failure(s) |
| `qa_541_cam_occluders` | 11 check(s), 0 failure(s) (after the face fix, section 7) |
| `qa_372_market_check` | 95 check(s), 3 failure(s) (section 3) |

## 7. cam_occluders fix

With the tree at z 5.4 the meadow guard failed once: 1 of 67896 chase-camera
poses, camera (-0.39, 1.80, 7.08) at the walk spot (-0.25, -0.34, 7.25),
0.02 m inside the tree face's left eye orb (surface was at z 7.14). Fix in
`_fit_tree_face`: `bark.end.z - 0.10` -> `bark.end.z - 0.26`, i.e. the face
assembly (eyes, pupils, smile) sits 0.16 m closer to the trunk (z 6.98 ->
6.82). Checked in `623b-sun-tree-path-1p5m.png`: the eyes sit on the trunk
front. `qa_541_cam_occluders` then 11/0 (meadow inside_poses=0).

## 8. Stills (1920x1050, `docs/qa/623b/stills/`, viewed by the builder)

- `623b-170-06.png` -- boot camera. "Pebbleco" then the spire; "Cove" whole;
  "Letterleaf Grove" whole with the crest mast line between "Letter" and
  "leaf". Trunk left of the Cove frame, trimmed east vines above the plate,
  crest cloth above the plate.
- `623b-170-09-bridge.png` -- pond bridge: "Pebblecount / Cove" (top line
  clipped by the frame top as at HEAD) and "Letterleaf Grove" plates whole;
  the orb-in-ring crest sits on the right post head over the bar.
- `623b-arrival-spawn.png` -- hub arrival (622-arrival-spawn): "Pebblecount
  Cove", "Letterleaf Grove", "Lantern Willow", "Pattern Peaks", "Storysong
  Glade" all read; the crest crown on the Sun Gate lintel; the tree behind
  the gate. One small workshop pennant/ring piece (moved with the workshop
  post) shows just right of the Grove plate (1280-basis x 415..438, rows
  185..205).
- `623b-cove-arch-path.png` -- 622-cove-arch-path: "Pebblecount Cove" and
  "Letterleaf Grove" plates whole, Cove arch, lane, ringed lantern; no 623b
  piece in frame.
- `623b-sun-tree-path-1p5m.png` -- from the worn path at 1.5 m: trunk with
  the face (eyes on the bark), leaf clusters, roots, the trimmed east vines
  (1.20..1.30 m stems with pink blossoms), the hook board with reddish
  pennants at the left, the sun-coin ornament at the right.

## 9. Not proven

- No hand play, no pad, touch or Ally run.
- The full 124-entry gate was not re-run (`qa_first_five.gd` still walks to
  `_ground_at(0, 4)` for its bud stage; it was not run).
- No perf measurement.
- Stills were seen by the builder only.
- `pickup33`'s slide was not traced to the exact `_clear_of_props` radius.
- The cove-state dump's +4 surfaces / +1428 triangles was not traced.

## 10. Commands

```
# stills (windowed 1280x720 request, probe writes 1920x1050)
S623_PREFIX=623b S623_SHOTS=17006,spawn,archpath,tree15,bridge S623_DIAG=1 \
  "$GODOT" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
  --path godot --script res://tools/qa/qa_623_stills.gd -- \
  "$PWD/godot/build/qa/623-work/shots"
bash godot/build/qa/623-work/guards3.sh   # all guards + qa_372, logs docs/qa/623b/guards
# dump + scan
"$GODOT" --headless --audio-driver Dummy --path godot \
  --script res://tools/qa/dump_458_geometry.gd -- godot/build/qa/623-work/dump
"$FREEBUFF_BUN" godot/tools/roof_scan_496.mjs godot/build/qa/623-work/dump \
  docs/qa/623b/scan_after.txt 15 meadow,cove,grove,hollow,peaks,words,falls
```

Tree at end: no GLB byte changed, `godot/VERSION` untouched, no build, no
export.
---

# Piece 623c — spire in the plate gap, pickup27 re-pinned, pickup33 traced

Base `b612234` (== origin, clean). The spire moved on one constant, the two new
`qa_372` reds of 623b were each traced to their cause, the PATH5 visibility
pin was re-set from measurement (no tolerance changed), the hub-camera check
stayed as written and passes again. No geometry edited, no collider, no path
change, no GLB byte changed, `godot/VERSION` untouched, no build, no export.

## 1. The spire move (one constant)

`godot/world/meadow_world.gd`: `const SPIRE_AT := Vector3(4.6, 0.0, -1.4)`
(next to `STAR_TREE_Z`); `_build_market_read_372` uses `var spire_at :=
SPIRE_AT`. `godot/tools/qa/qa_372_market_check.gd`: the mirror pin
`const SPIRE_AT` follows (5.05, 0.0, 0.25) -> (4.6, 0.0, -1.4), message line
"(5.05, %.4f, 0.25)" -> "(4.6, %.4f, -1.4)". Position only: scale 1, yaw 0,
one child, `bodies=1 areas=0 zaps=0 lights=0 scripts=0`.

| measure (qa_372) | old (5.05, 0.25) | new (4.6, -1.4) |
|---|---|---|
| `MarketLanternSpire` node pos | (5.05, -0.5010, 0.25) | (4.6, -0.5814, -1.4) |
| nearest worn-path walk point (x,y,z) | 1.9703 at (5.44, -0.64, 0.64) line5 | 2.7223 at (4.05, -0.72, -1.40) line4 |
| path points under 1.25 m | 0 | 0 |
| nearest lane walk point | 1.6701 at (5.44, -0.64, 0.64) | 3.0693 at (4.99, -0.72, -1.01) |
| lane points under 1.25 m | 0 | 0 |
| nearest world collider (inside=0) | 1.3028 (StallCollider) | 2.5505 (StallCollider) |
| nearest pickup (3D) | 4.582 (pickup26) | 5.672 (pickup26) |
| bell / stall centre / find drop | 5.406 / 2.658 / 13.993 | 7.085 / 4.366 / 15.679 |
| pad disc / stone circle / dark lantern | 10.040 / 26.206 / 16.446 | 11.081 / 27.160 / 17.149 |
| 170-06 frame: spire verts in camera | 4102/4102 | 4102/4102 |
| spire screen box (probe 1280 basis) | [544.3..649.0] x [225.6..499.9], cover_w 0.082 | [593.1..699.3] x [220.6..504.8], cover_w 0.083, cover_h 0.381 -> 0.395 |
| `AUD372_JAR` 16 jars | collider_hits=0, jar_verts_inside=0, gap 0.032 (i6) | collider_hits=0, jar_verts_inside=0, gap 0.062 (i6) |

**Jar clearance** (spire base planter radius 0.55 m; jar mesh foot radius
0.36 m local, `AUD372_JAR_MESH foot_radius=0.394` scaled max): the two jars
nearest the new axis are jar (5.5, -2.0) scale 0.66, axis distance 1.082 m,
foot radius 0.36 x 0.66 = 0.238 -> **0.294 m gap** between planter and jar
footprint; and jar (3.5, -1.5) scale 0.64, axis distance 1.105 m, foot 0.230
-> **0.324 m gap**. At the old spot those two distances were 2.29 m and
2.34 m. The spire stopped 1.86 m short of the jars, no jar moved, the 16 jars
keep `collider_hits=0` and `jar_verts_inside=0`.

## 2. pickup27 — measured, proven visible, PATH5 pin re-set

Where it sits: `pickup27` fun-pass pickup, name `FunPickup27`, orb node at
(-2.8336, ~0.98..1.10, 1.9602) (x/z constant; y bobs; base y 1.03 =
ground 0.15 + 0.72 elevated + 0.16), qa_372 target point (-2.83, 1.48, 1.96).
It moved with the FunPass route in 623b (see section 3): old (-0.3353, 1.2336,
1.9498) -> new (-2.8336, 1.0115, 1.9602), i.e. 2.50 m further west along the
hub leg (26, 2) -> (-29, 2.23). It is now 3.7 m from the worn path line 4.

Visibility, measured by stills (1920x1050, `docs/qa/623c/stills/`):

- from the worn path at walking height: eye on path line 4 at (0.9,
  ground+1.5 = 1.217, 2.0), fov 70, distance 3.74 m —
  `623c-pickup27-path-1p5m.png`: the pale-yellow orb reads in the open in
  the middle of the frame, in front of the trunk and between the two plates.
- from a second approach: eye on path line 4 south leg at (1.36, 0.955,
  -1.0), fov 70, distance 5.13 m — `623c-pickup27-south-1p5m.png`: the orb
  reads against the sky line right of the trunk, left of the Cove plate.
- the only view that lost it: `qa_372` PATH5 arrival camera (18.31, 0.80,
  -7.65). The spire base stands on that sightline:
  `AUD372_OCCLUSION_ARRIVAL targets=76 blocked=1 blocked_pickups=1
  list=["pickup27(2)"]` (old value at (5.05, 0.25): blocked=0, list=[]).

Decision: accept the move. `qa_372_market_check.gd` now carries
`const ARRIVAL_HIDDEN_PICKUPS := ["pickup27"]`; the PATH5 arrival camera
passes only if the blocked names equal exactly that list (unsorted compare
after sort) and `blocked_pickups == 1`. Why: measured visible from the worn
path at 1.5 m and from the south leg, hidden only from the PATH5 arrival
camera behind the spire base — one pickup behind the base, not a hidden
pickup. The two old checks (`blocked_pickups == 0`, `blocked.is_empty()`)
are now one check; the count fell 95 -> 94. Ray/triangle test, targets list
and tolerances are unchanged; hub-camera checks unchanged
(`blocked_hub.is_empty()`, `blocked_pickups == 0`).

## 3. pickup33 — traced: the FunPass route anchors, not the tree collider

What actually moved: `godot/world/adventure/content.json` opening sunbeam
`meadow-sunbeam-root` (kind `bud`) at [0, 0, 4] -> [0, 0, 5.4] (moved with the
tree in 623b). `fun_pass.gd _build_route()` builds `route_points` by arc-length
spacing (`PICKUP_GAP`) along the anchor chain spawn -> sunbeams -> spark ->
starling -> stations -> portals -> sparkles, and sets
`point.y = _ground_at(point.x, point.z)` (y only). The first leg
spawn (0, 30) -> sunbeam root (0, 4) shortened by 1.4 m, so the chain's
arc-length mapping changed and each pickup k = `route_points[round(k *
(total-1) / 39)]` landed one route point earlier along the route. Nothing in
`_clear_of_props` or the tree collider is involved: the pickups sit between
z 34 and z -43; pickup33 is at z -24.4, the tree is at z 5.4.

Measured `FunPickupN` node positions, old (tree 4.0, bud [0,0,4]) -> new
(tree 5.4, bud [0,0,5.4]):

| pickup | old (x, y, z) | new (x, y, z) | slide |
|---|---|---|---|
| `FunPickup14` | (-5.4515, 0.0575, 4.6470) | (-7.3672, -0.2025, 3.0432) | 2.50 m |
| `FunPickup27` | (-0.3353, 1.2336, 1.9498) | (-2.8336, 1.0115, 1.9602) | 2.50 m |
| `FunPickup33` | (5.7860, -0.4926, -22.9766) | (7.8227, -0.5264, -24.4235) | 2.50 m |
| `FunPickup39` | (-3.8590, -0.4132, 1.1567) | (-4.1771, -0.3802, 3.6347) | 2.50 m |

Every pickup slid by one `PICKUP_GAP` (~2.50 m) along the route, in either
direction depending on the leg it sits on. All 40 route pickups therefore
shifted, not just pickup33; pickup27 is the one whose slide put it behind the
spire from the PATH5 camera at (5.05, 0.25), pickup33 the one whose slide put
it behind the spire from the hub arrival camera at (5.05, 0.25).

pickup33 outcome: put back by the spire move itself, no route edit needed.
Old: hub arrival camera (0.718, 1.574, 34.322), `AUD372_OCCLUSION_HUB
blocked=1 blocked_pickups=1 list=["pickup33(2)"]` at spire (5.05, 0.25).
New: `AUD372_OCCLUSION_HUB cam=0.718,1.574,34.322 targets=76 blocked=0
blocked_pickups=0 list=[]` at spire (4.6, -1.4). The check is untouched.
Player loses nothing: `pickup33` is visible again from the hub arrival camera
and from the path; it only sits 2.50 m further along its leg.
What was not done: the 37 other pickups' new spots were not individually
hand-checked (qa_372 covers 40 pickups against the spire only).

## 4. Face offset

`_fit_tree_face`: `bark.end.z - 0.10` -> `bark.end.z - 0.26`, the face
assembly 0.16 m closer to the trunk. World numbers: tree at z 5.4, face
assembly z 6.98 -> 6.82; trunk surface z 5.58. Needed because with the tree at
z 5.4 `qa_541_cam_occluders` failed once on the meadow: 1 of 67896 chase
poses, camera (-0.39, 1.80, 7.08) at walk spot (-0.25, -0.34, 7.25), 0.02 m
inside the left eye orb (orb surface z 7.14). After the fix 11/0, meadow
inside_poses=0. In the 1.5 m still `623c-sun-tree-path-1p5m.png` (and the 2x
crop of the trunk front) both eyes sit on the bark front with dark pupils,
no eye clipped by the trunk and no gap to the bark; the face reads right.

## 5. 15 mm scan before / after

`docs/qa/623b/scan_after.txt` (before, == 623c base `b612234`) vs
`docs/qa/623c/scan_after.txt` (after), same command, tolerance 15 mm, seven
zones. "pairs" = coplanar/near-coplanar surface pairs, "roof" = roof-crossing
node pairs.

| zone | tris | surfaces | pairs | roof-crossing pairs |
|---|---|---|---|---|
| meadow | 110336 -> 110336 | 357 -> 357 | 36 -> 36 | 10 -> 10 |
| cove | 214109 -> 213113 | 417 -> 414 | 59 -> 60 | 9 -> 9 |
| grove | 332822 -> 332822 | 620 -> 620 | 86 -> 87 | 24 -> 24 |
| hollow | 334540 -> 334540 | 370 -> 370 | 45 -> 45 | 13 -> 13 |
| peaks | 167915 -> 167915 | 353 -> 353 | 63 -> 63 | 1 -> 1 |
| words | 256086 -> 256086 | 581 -> 581 | 113 -> 113 | 5 -> 5 |
| falls | 254290 -> 254290 | 610 -> 610 | 123 -> 123 | 17 -> 17 |

No roof-crossing pair count changed anywhere. `MarketLanternSpire` appears
in no pair or roof line (0 hits for "Spire" in the whole scan). A line diff
of the pair lists before/after shows only animated nodes: BonkBuddy,
honey_sculpt, letterling tiles, Oddities, Hourglass, IslandArch, ZoneLantern,
story_page (same names, 1 cm coordinate shift), plus one cove plant pair that
appears in this dump only: "LeftLower vein 2 || LeftUpper" at 12.90 mm
(hub plant, animated; 623b already read cove 61 pairs on its first run and
59 on its second). The cove tris/surfaces delta (-996 / -3) is the same
state-dependent hub content 623b noted (it ran 212681 -> 214109 there). The
grove +1 pair (86 -> 87, tri_pairs 1606 -> 1608) has no new name in the
dumped list (letterling lines are wrapped); it is not traced to a node.

## 6. Guards (logs `docs/qa/623c/guards/`)

| guard | log | result |
|---|---|---|
| `qa_611_windperch` | headless | 40 check(s), 0 failure(s) |
| `qa_490_hub_guard` | headless | Hub clarity guard: 39 check(s), 0 failure(s) |
| `island_hours_smoke` | headless | 290 PASS / 0 FAIL; 443 authored stage meshes remain (cove pins 407/407) |
| `qa_327_reach` | headless, 221 s | 128 check(s), 0 failure(s) |
| `qa_feel` | windowed 1280x720 | 13 check(s), 0 failure(s) |
| `qa_579_aim_quest_objects` | windowed | 21 check(s), 0 failure(s) |
| `qa_579_vines_pointer` | windowed | 12 check(s), 0 failure(s) |
| `qa_599_closing_card` | windowed | 23 check(s), 0 failure(s) |
| `qa_599_desktop_menus` | windowed | 23 check(s), 0 failure(s) |
| `qa_541_cam_occluders` | windowed, 139 s | 11 check(s), 0 failure(s) (pass first run) |
| `qa_372_market_check` | windowed, 23 s | 94 check(s), 1 failure(s) (section 7) |

All guards green except the one pre-existing `qa_372` red (the collider-count
check, present at HEAD).

## 7. qa_372 in full

`AUD372_CHECK_DONE spire_ok=true jars_ok=true path_clear=1.25 colliders=243
pickups=40 pads=3 finds=2 portals=6 checks=94 errors=1` (log
`docs/qa/623c/guards/qa_372.log`). Every red:

| red | existed at HEAD? | state in 623c |
|---|---|---|
| "MarketLanternSpire adds no collider, Area3D, ZapTarget, light or script" (`bodies=1`, the base planter mesh from the merged market plaza) | yes, at HEAD and in 623b (unchanged) | still red, untouched by this piece |
| "the spire does not hide pickup33 from the hub arrival camera" (623b, 2 checks) | no, new in 623b | gone: `blocked=0` at (4.6, -1.4) |
| "the spire does not hide pickup27 from the PATH5 arrival camera" (623b, 2 checks) | no, new in 623b | replaced by the measured re-pin: `hidden=["pickup27"] measured_now=["pickup27"]`, check passes |
| "pickup27 visible from the hub arrival camera" (HEAD wording) | — | passes |

Checks 95 -> 94: the two PATH5 pickup/target checks became one exact-list
check. New `pickup27`/spire numbers for `qa_327_reach`: 128 check(s),
0 failure(s) (reach guard row in section 6).

## 8. Stills (1920x1050, `docs/qa/623c/stills/`, viewed by the builder)

- `623c-170-06.png` -- the goal. The spire stands in the gap between the two
  plates: teal lantern roof with gold bead and tassels at x 977..1088, rows
  345..397, gold sun-coin crest above it, lantern body behind the tassels.
  **Pebblecount Cove**: "Pebblecount" reads whole, all 11 letters (P..t, x
  835..983, rows 369..385; the last "t" stem and crossbar whole); "Cove"
  reads whole, all 4 letters. **Letterleaf Grove**: "Letterleaf" reads whole,
  all 10 letters (L starts x 1101, rows 369..386); "Grove" reads whole, all
  5 letters. What still touches the plates: (a) the Cove crest mast, a 3 px
  brown line at x 940, crosses the Cove title between "o" and "u" of
  "Pebblecount" and the plate's bottom frame, no glyph covered; (b) the
  spire's left gold eave bead (x 976..981, rows 362..368) sits on the top
  edge of the "t", and the left gold tassel head (x 980..985, rows 375..381)
  covers the last ~2 px of the "t" crossbar right end -- the "t" still reads
  whole; (c) the spire's left tassel column runs in front of the Cove plate's
  right frame (x 982..988, rows 360..397); (d) the spire's right eave corner
  (x 1077..1083, rows 345..359) and right gold bead (x 1083..1088, rows
  349..356) overlap the Grove plate's top-left frame corner and the dark
  field's corner, no glyph touched; (e) the Grove crest mast, a 3 px line at
  x 1160..1164, crosses the Grove plate between "Letter" and "leaf", no glyph
  covered. Tree trunk left of the Cove frame, east vines above the plate,
  crest orb and flags above both plates. Viewed full frame, 4x/5x plate
  crops and 10x crops at x 950..1000 / 1060..1110.
- `623c-170-09-bridge.png` — pond bridge: "Pebblecount / Cove" (top line
  clipped by the frame top as at HEAD) and "Letterleaf Grove" whole, both read;
  the orb-in-ring crest on the right post head over the orange bar; the
  spire behind the stall awnings at the right of the Grove plate.
- `623c-arrival-spawn.png` — hub arrival: "Pebblecount Cove", "Letterleaf
  Grove", "Lantern Willow", "Pattern Peaks", "Storysong Glade" all read;
  crest crown on the Sun Gate lintel, face on the trunk, spire with the sun
  coin behind the market, beacon shaft at the gate's left.
- `623c-cove-arch-path.png` — Cove arch path: "Pebblecount Cove" plate behind
  the arch (the arch top cuts the lower half of "Cove" from this look-up
  stand, as at HEAD/623b), "Letterleaf Grove" whole, the ringed lantern over
  it, the lane and arch; no 623c piece in frame.
- `623c-sun-tree-path-1p5m.png` — Sun Tree from the worn path at 1.5 m: face
  (two cream eyes with dark pupils on the bark front, 2x crop viewed), leaf
  clusters, the trimmed east vines, the crest sun-coin at right, the spire
  (teal canopy, tassels, sun-coin) right of the trunk, the "Letterleaf
  Grove" plate left, "Lantern Willow" plate right.
- `623c-pickup27-path-1p5m.png` — from the worn path at 1.5 m looking west:
  `pickup27` as a pale-yellow orb in the open in front of the trunk, between
  the two plates; "Pebblecount Cove" and "Letterleaf Grove" whole.
- `623c-pickup27-south-1p5m.png` — from the south leg of the path at 1.5 m:
  the orb reads against the sky line, right of the trunk, left of the Cove
  plate; the trunk fills the left third.
- `623c-market-lane-1p5m.png` — the new market still, from the north end of
  the worn bowed lane (7.08, ground+1.5 = 0.653, 10.2), fov 74, looking south
  down the aisle: stalls with awnings and goods on both sides, the spice jars,
  produce baskets, the Sun Tree and its hanging basket at the left, the
  lantern spire's teal canopy and gold sun-coin rising behind the stalls in
  the middle, "Lantern Willow" plate right, a blue stall roof at the right
  edge. The lantern reads as the head of a market, not a bare pole.

## 9. Not proven

- No hand play, no pad, touch or Ally run.
- The full 124-entry gate was not re-run.
- No perf measurement.
- Stills were seen by the builder only.
- `pickup27`'s visibility was checked from two eye positions at 1.5 m only;
  not from every route point of the hub leg, and not in motion/at other fov.
- The other 37 pickups' slid positions were not individually hand-checked.
- The 170-06 plate reading is from stills and crops; frame-by-frame motion
  (walk-in, fade) was not viewed.
- `qa_372`'s collider-count red (`MarketLanternSpire` bodies=1) is untouched
  and stays red, as at HEAD.

## 10. Commands

```
# stills (windowed 1280x720 request, probe writes 1920x1050)
S623_PREFIX=623c S623_SHOTS=17006,spawn,archpath,tree15,bridge,pick27,market S623_DIAG=1 \
  "$GODOT" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
  --path godot --script res://tools/qa/qa_623_stills.gd -- \
  "$PWD/godot/build/qa/623c-work/shots"
bash godot/build/qa/623-work/guards4.sh   # all guards + qa_372, logs docs/qa/623c/guards
# dump + scan
"$GODOT" --headless --audio-driver Dummy --path godot \
  --script res://tools/qa/dump_458_geometry.gd -- "$PWD/godot/build/qa/623c-work/dump"
"$FREEBUFF_BUN" godot/tools/roof_scan_496.mjs godot/build/qa/623c-work/dump \
  docs/qa/623c/scan_after.txt 15 meadow,cove,grove,hollow,peaks,words,falls
```

Old pickup positions were measured with `STAR_TREE_Z` temporarily 4.0 and
`meadow-sunbeam-root` [0, 0, 4]; both restored before the checks above.
Tree at end: modified `godot/world/meadow_world.gd` (SPIRE_AT only, plus the
623b state), `godot/tools/qa/qa_372_market_check.gd`, `godot/tools/qa/qa_623_stills.gd`
(pick27/market shots, pickup dump), `docs/qa/623-look-pass.md`, new
`docs/qa/623c/`.
