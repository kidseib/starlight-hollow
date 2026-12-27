# Piece 632 — look pass: 170-09 framing, Cove close-up stand, 625 items re-checked

Start HEAD `088468e` (= origin, `godot-development`, clean except the three old
untracked `.uid` files `qa_617_stills`, `qa_623_stills`, `qa_623d_pickups`, left
untouched). No build, no `godot/VERSION` change (`godot-alpha.11.75`), no game
art or model changed in the end. Record: this file. Stills:
`docs/qa/632/stills/` (before/after full frames at 1920x1050 and 2x crops).
Guard logs: `docs/qa/632/guards/`. Scan report:
`godot/build/qa/632-work/scan15.json`. Evidence probe:
`godot/tools/qa/qa_632_stills.gd` (stills + number prints; not in the suite).

What changed in the tree, in total: the 170-09 boot-still camera in
`godot/world/qa_170_build.gd` (7.8 → 9.8 m, same fov 72 and aim), the new
evidence probe `godot/tools/qa/qa_632_stills.gd`, this record and the
`MISSION_STATE.md` checkpoint. Everything else below is a re-check of what 625
already shipped on HEAD, or an offer declined on purpose.

## 1. `170-09`: beam on the Grove plate, Cove plate cut by the frame top

**Beam.** Already fixed on HEAD by 625 (beam centre ground+3.52). Column
x=1000 of `632-before-170-09-bridge.png` (the 7.8 m stand): dark field ends
row 271, frame rows 272..279, background rows 280..281, beam wood from 282 —
2 rows clear, the beam does not touch the plate. With the 2 m step back (below)
the same column reads: field ends 316, frame 317..324, background 325..333
(9 rows), beam from 334. No art moved this pass.

**Cove plate top cut.** Framing of the 170-09 boot still, not art; the plate is
fixed and billboarded at world y 6.537 and cannot drop 0.75 m without leaving
its arch. Fix: `qa_170_build.gd` gate_view steps back 2.0 m along the deck
(7.8 → 9.8 m), same fov 72, same 2.9 m above her feet, same aim ground+1.1;
she stays on the planks, head to feet. No sign, plate or pickup moved.

| number (probe, 1920x1050) | before (7.8 m) | after (9.8 m) |
|---|---|---|
| Cove plate box (11.88 x 6.32 m) | x 85.3..652.1, y **-62.9..238.6** (top 63 px out) | x 205.2..694.2, y **33.3..293.5** (33 px margin) |
| Grove plate box | x 840.8..1165.4, y 94.0..266.7 | x 851.3..1147.1, y 156.3..313.7 |
| Grove frame → beam gap at x=1000 | 2 rows (280..281) | 9 rows (325..333) |
| child on the stand (head / feet) | (825.6, 714.5) / (834.2, 874.9) | (870.2, 622.9) / (873.4, 739.3) |
| camera | (-12.81, 1.61, 7.73) | (-11.56, 1.61, 9.29) |

Seen in `632-before-170-09-bridge.png` vs `632-after-170-09-bridge.png`,
`632-*-170-09-cove-top-2x.png`, `632-*-170-09-grove-beam-2x.png`: after, the
Cove plate's top frame and the whole "Pebblecount / Cove" line are inside the
frame with sky above; the Grove plate is whole; both post-head halo rings, the
gate, lit lantern and the child on the deck are in frame. The boot still only
changes on the next build; this record's after still is the same camera
rendered from the current tree by the evidence probe.

## 2. Gate crest asymmetric on the right post only

Already fixed on HEAD by 625: the single-post mast is gone; each post head has
one identical gold halo ring (`Scenery.ring(body, 0.42, 0.045, head_at, warm)`,
groups `bridge_arch` + `bridge_crest`), `post_height` 4.05. Re-checked in
`632-before-170-09-bridge.png` and `632-after-170-09-bridge.png`: two equal
rings, one per post head, left and right. No change this pass.

## 3. `170-06` close-up: pine and gate post across the Cove plate

- **Pine.** Already fixed on HEAD by 625 (`_plant_trees` entry `[-32,10]` →
  `[-32,20]`). The close-up (`632-before-sign-cove-plate.png`,
  `632-after-sign-cove-plate.png`) shows no pine on the plate border; the
  left border of "Pebblecount / Cove" is clean.
- **Gate post.** The post that crossed the Cove plate's lower-right corner is
  the Cove portal arch (`island-arch/IslandArch`), the path gate itself; 625
  recorded it as blocked (cannot be trimmed, pinned by `qa_490_hub_guard`, the
  plate is pinned). Offer declined: no sign, plate or pickup moved. Instead the
  **close-up review stand** was re-aimed — a review lens, not a sign or a
  path: eye at plate + (4.5, 0, 11.0) → plate + (1.5, 0, 10.5) m, same eye
  height 1.5 m, same target plate − 0.4 m, same fov 60. Numbers: eye
  (-28.601, 0.312, 13.192) → (-31.601, 0.321, 12.692); Cove plate box
  x 556.5..1361.9, y 286.4..714.9 → x 519.7..1398.7, y 265.2..732.9.
  In `632-after-sign-cove-plate.png` / `632-after-cove-close-2x.png` the arch
  bracket now sits to the lower right of the Cove plate, not across it; the
  plate is whole and unclipped. The Grove plate **behind** is still partly
  overlapped by the arch bracket and its lamp — background of this close-up,
  not something the gate can avoid. The real player views on the path
  (`632-*-cove-arch-path.png`) were already clear.

## 4. Hollow Word Tree crown: one flat green, two thin sky slits, edge notches

Already addressed on HEAD by 625 (`src/world/puzzleArt.js::buildHollowWordTree`:
main clumps 1.78 / 1.47, bridges 1.65, one central filler r=1.75; one
`crownMat` 0x5cc041, emissive 0x1e5a16 0.36; crown 2,860 tris; `words-puzzles.glb`
`72b83262…`). Re-checked in `632-before/after-hollow-tree-crown.png`,
`-close.png`, `632-after-crown-2x.png`: the crown reads as one solid green
leafy mass; no sky slit passes through it at 7.5 m (probe: crown top row 3.8,
a 3.8 px sky margin above the crown) or at 5.6 m close-up at the sampled
crop; the only bright line inside is a lit green leaf edge, not sky. Rest of
the item, declined with reasons:

- **Single green** is deliberate: two colour materials made a new
  roof-crossing batch pair in the 621 scan; one `crownMat` / one static batch
  keeps the crown at 5 roof-crossing node pairs (words). A vertex-colour
  two-tone was not attempted this pass.
- **Edge notches / fuller skirt tried and reverted.** Five small skirt clumps
  (r=1.05 at ring 3.25, y 7.75, same `crownMat`) were exported and rendered:
  being under 1.0 m tall and 1.6..9.0 m wide, `StageDressing` replaced every
  one with a round stone slab floating over the crown (brown lampshades in the
  intermediate render) — the same trap 625 hit at r=1.15. Reverted;
  `puzzleArt.js` and `words-puzzles.glb` are back to their HEAD bytes
  (`72b83262…`), and the reverted model was re-imported before the after
  stills. Bigger skirt clumps would change the outline/top that 625 fitted to a
  3.8 px margin; not pushed further.

## 5. `170-06` frame touches: distant keystone and Sun Tree crest

Offered fix **declined, no art changed**. `632-before/after-170-06.png` and
`632-after-170-06-top-2x.png` show the two touches at the top edge of the real
arrival chase camera (hub return point, child (21, -1, 2), fov 70):

- **Distant keystone** = the Starlight Lantern landmark far across the island
  (plain orange egg in an open cage with rings, `starlight_lantern.gd`): its
  cage top is cut by row 0 (x ≈ 1370..1470). It is the horizon landmark; its
  height/place is pinned across zones, and shrinking it would break the
  landmark read the whole island is built around. Not touched.
- **Sun Tree crest** = the hub tree's crown (scale 4.6 at (0, 0, 5.4)),
  cut by row 0 around x ≈ 620..1040 (probe ray at (700, 8) hits
  `star_tree_alpha8/canopy_4`). The tree was moved and re-fitted in 623b; its
  collider, honey-nest anchors, quest hooks and the star-seed target follow
  it. Scaling or lowering it to buy top-edge margin would move a pinned hub
  landmark and its gameplay anchors — declined.
- 170-06 is the real gameplay camera, not a review lens; no camera cheat in the still was used to hide the cut. **634g note:** the evidence frame `632-after-170-06.png` is the real chase camera (fov 70) at the arrival stand with the aim on hub centre, but not the exact boot pose: its camera is at `(25.06, 2.28, 1.53)` (`docs/qa/632/after.log`), while the 11.110 build still logged `camera=(25, 2, 1)` (`docs/qa/624f/logs/window.log`), about 0.5 m further back and 0.28 m higher from a different settle path. The top-edge touches are on the real camera; do not call this frame the exact boot still. Unchanged from HEAD: both plates whole
  and clean (Grove box x 1075.0..1237.5, y 350.3..436.8; Cove box
  x 833.2..988.3, y 360.5..443.0).

## 6. Exporter determinism

`export-godot-puzzle-stages.mjs` run twice into separate dirs on the final
tree: byte-identical (`diff -rq` empty), and all six `<zone>-puzzles.glb` are
byte-identical to the committed `godot/assets/models/` files (words
`72b83262…`). The intermediate skirt attempt was also run twice: same bytes,
only `words-puzzles.glb` differed from HEAD; reverted. No model change ships
in 632. `--import` was re-run after each model swap; its `.import` churn was
reverted where the GLB is unchanged.

## 7. 15 mm scan (`roof_scan_496.mjs`) on the 632 tree

Dump: `dump_458_geometry.gd -- godot/build/qa/632-work/dump` (1 check, 0
failures). Scan: `roof_scan_496.mjs <dump> scan15.json 15
meadow,cove,grove,hollow,peaks,words,falls`. Art is unchanged from HEAD, so
this is also the HEAD table for this pass (626–631 changed no art).

```
zone    tris     surfaces  coplanar_pairs  coplanar_tri_pairs  roof_triangles  roof_crossing_node_pairs
meadow  110336   357       36              546                 5900            10
cove    213113   414       59              1548                34013           9
grove   332822   620       85              1604                25036           24
hollow  334540   370       45              2658                13367           13
peaks   167915   353       65              4046                13494           1
words   256346   581       113             2597                33503           5
falls   254290   610       125             3305                47079           18
```

No new roof-crossing node pair against 625's final table (meadow 10, cove 9,
grove 24, hollow 13, peaks 1, words 5, falls 17→18, falls being the one zone
whose count already moves by ±1 between dumps with its animated spouts; no
falls art changed). Small roof_triangles/coplanar differences vs 625's table
(cove 34031→34013, grove 25142→25036, words 33680→33503, falls 47265→47079)
are from later passes' dumps differing in animated-node poses/caches, not from
632 (no art edit).

## 8. Guards (`docs/qa/632/guards/summary.txt`, 14 fast guards + `island_hours`)

| guard | result | status |
|---|---|---|
| `qa_611_windperch` | 40 / 0 exit 0 | green, same as 625 |
| `qa_490_hub_guard` | 39 / 0 exit 0 | green, same as 625 |
| `island_hours_smoke` | 290 / 0 exit 0 | green, same as 625 |
| `qa_327_reach` | 128 / 0 exit 0 | green, same as 625 (no collider/path change) |
| `qa_feel` (windowed) | 13 / 0 exit 0 | green, same as 625 |
| `qa_579_aim_quest_objects` | 21 / 0 exit 0 | green, same as 625 |
| `qa_579_vines_pointer` | 12 / 0 exit 0 | green, same as 625 |
| `qa_599_closing_card` | 23 / 0 exit 0 | green, same as 625 |
| `qa_599_desktop_menus` | 23 / 0 exit 0 | green, same as 625 |
| `qa_541_cam_occluders` | 11 / 0 exit 0 | green, same as 625 (cove 136 meshes / 100,884 tris, all zones 0 poses inside) |
| `qa_372_market_check` | **94 / 1 exit 1** in the batch; **94 / 0 exit 0** on immediate rerun | **flaky known red, see below** |
| `qa_553_d29_star_seed` | 19 / 0 exit 0 | green, same as 625 |
| `qa_623d_pickups` | 1 / 0 exit 0 | green, same as 625 |
| `qa_meadow_route` | 39 / 0 exit 0 | green, same as 625 |

`qa_372_market_check` this pass: the guard-batch run failed ONE check, and it
was not 625's red: `no jar overlaps or puts a vertex inside any collider box
(nearest footprint gap -0.01 m at instance 6, 0 vertices inside)`
(`collider_foot_min=-0.006`), while the `MarketLanternSpire` check passed that
run with `bodies=2` (`qa_372.log` lines 106-108: `AUD372_NEW
MarketLanternSpire bodies=2`, `PASS: MarketLanternSpire has exactly two
bodies…`). The `bodies=0` line in that log belongs to `MarketSpiceJars`
(`AUD372_NEW MarketSpiceJars bodies=0`), which has no body. An immediate
rerun on the same tree (`docs/qa/632/guards/qa_372_rerun.log`) read **94 / 0
exit 0**: `collider_foot_min=0.003`, `MarketLanternSpire bodies=2` (the
play-footprint cylinder + camera occluder checks both pass). Across recent
runs the same probe read bodies=1 (625) and 2 (632 batch, 632 rerun), and
jar foot gap +0.032, +0.023, +0.026, +0.024, +0.017, −0.006, +0.003 m — the
probe's collider attribution / foot-gap sample varies run to run. No art or
collider changed in 632 (no model bytes changed), so this is reported as a
flaky probe red on HEAD, not fixed and not hidden; the check and its bar
were not touched.

No test, pin or bar was edited or lowered this pass.

## 9. Stills (`docs/qa/632/stills/`, 1920x1050)

Before and after, same probe `qa_632_stills.gd`, prefix `before` / `after`,
env `S632_17009=7.8,2.9,72,1.1` / default `9.8,2.9,72,1.1`,
`S632_COVE=4.5,11.0,60,-0.4` / default `1.5,10.5,60,-0.4`:
- `632-{before,after}-170-06.png`
- `632-{before,after}-170-09-bridge.png`
- `632-{before,after}-cove-arch-path.png`
- `632-{before,after}-sign-cove-plate.png`
- `632-{before,after}-arrival-spawn.png`
- `632-{before,after}-hollow-tree-crown.png`
- `632-{before,after}-hollow-tree-crown-close.png`

2x crops (from the same after/before frames): `632-before/after-170-09-cove-top-2x.png`,
`632-before/after-170-09-grove-beam-2x.png`, `632-before/after-cove-close-2x.png`,
`632-before/after-crown-2x.png`, `632-after-170-06-top-2x.png`.

**What was looked at, honestly (agent only, no person yet):** every before and
after full frame was opened at 1200x656 (0.625x) and the decisive regions were
opened as 1x–2x full-resolution crops: 170-09 Cove plate top and Grove
plate/beam gap (before and after, 2x), the 170-09 centre (child on deck, 1.1x),
170-06 top strip (2x, and the earlier 624f frame's top at 1.5–2x), the Cove
close-up full frame and its bottom-right arch corner at 1.5x and 2x
(crop downscaled to 1012 wide for viewing), and the crown at 7.5 m (2x) and
close-up (1x crop). The 5.6 m crown-close before/after frames were opened
downscaled only. The other stills (cove-arch-path, arrival-spawn) were opened
downscaled only. No video, no manual play.

## 10. Still open

- **Item 5** (`170-06` top-edge touches: distant Starlight Lantern cage and
  Sun Tree crown) — declined, no art change; needs a framing/art decision
  outside a look pass if it is to change.
- **Item 3** Grove plate behind the Cove close-up is partly hidden by the Cove
  arch bracket; the Cove plate itself is clean. The arch is the path gate and
  stays.
- **Item 4** crown remains one green (scan-driven) with leaf-point silhouette;
  a two-tone would need a vertex-colour test or a different batching plan.
- **170-09 boot still itself** only changes on the next build (`qa_170_build.gd`
  is the build pack's still script); the 632 after still is the same camera
  from the current tree. Launching the build to prove the pack still was out of
  scope (no build this pass).
- `qa_372_market_check` known red unchanged.
- 625's open notes that remain: spire GLB bytes not reproducible, spire left
  eave corner tip grazing the Cove plate outer frame border by ~1–2 px.

## 11. Not proven

- **No person has seen the stills yet** (agent-only viewing, as listed above).
- No hand play, no ROG Ally, no real pad or touch run, nothing watched live on
  screen; no performance measurement.
- Full 124-entry gate not re-run; only the 14 fast guards plus
  `island_hours` listed in section 8.
- `qa_170_build.gd` camera change was not exercised by an exported-build run
  (no build); the 632 evidence probe replicates its stand with the same
  numbers.
- The 170-09 framing change is a review/boot-still framing change only; the
  actual arrival/gameplay cameras were not touched.

## 12. Commands used

```
# evidence probe, before (old stands) and after (new stands)
S632_PREFIX=before S632_SHOTS=17009,coveclose S632_17009=7.8,2.9,72,1.1 S632_COVE=4.5,11.0,60,-0.4 \
  $GODOT --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
  --path godot --script res://tools/qa/qa_632_stills.gd -- "$PWD/godot/build/qa/632/before2"
S632_PREFIX=after $GODOT --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
  --path godot --script res://tools/qa/qa_632_stills.gd -- "$PWD/godot/build/qa/632/after"
# exporter, twice, byte compare
.toolchain/node/node-v22.14.0-win-x64/node.exe scripts/export-godot-puzzle-stages.mjs godot/build/qa/632/exp-a
.toolchain/node/node-v22.14.0-win-x64/node.exe scripts/export-godot-puzzle-stages.mjs godot/build/qa/632/exp-b
$GODOT --headless --audio-driver Dummy --path godot --import
# geometry dump + scan
$GODOT --headless --audio-driver Dummy --path godot --script res://tools/qa/dump_458_geometry.gd -- "$PWD/godot/build/qa/632-work/dump"
"$FREEBUFF_BUN" godot/tools/roof_scan_496.mjs "$PWD/godot/build/qa/632-work/dump" "$PWD/godot/build/qa/632-work/scan15.json" 15 meadow,cove,grove,hollow,peaks,words,falls
# guards
bash godot/build/qa/632-work/guards.sh
```
