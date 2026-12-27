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
