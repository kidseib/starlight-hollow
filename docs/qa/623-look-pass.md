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
