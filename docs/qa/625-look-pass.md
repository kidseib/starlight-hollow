# Piece 625 — look pass: clean sign plates, gate crest, crown slit

Start HEAD `a43c515` (clean), branch `godot-development`. No build, no export,
`godot/VERSION` stays `godot-alpha.11.75`, Desktop untouched.
Record: this file. Stills: `docs/qa/625/stills/` (1920x1050 full frames and
2x/4x crops). Guard logs: `docs/qa/625/guards/`. Scan reports:
`docs/qa/625/scan_before.txt`, `docs/qa/625/scan_after.txt`.
Evidence probe: `godot/tools/qa/qa_625_stills.gd` (stills + ray/diag prints;
not in the suite).

## 1. `170-06` boot view: plates, spire, beacon, gate mast

Before (`docs/qa/625/stills/625-before-170-06.png`): the tall single-post gate
mast and its flags crossed the Cove plate between "o" and "u"; the market
lantern spire's star disc, gold bead and tassels touched the last "t" of
"Pebblecount" and stood in front of the Cove right frame and on the Grove
top-left frame; the zone beacon pole crossed the Grove plate between "Letter"
and "leaf".

After (`docs/qa/625/stills/final-170-06.png`): both plates are whole and clean.
The gate stands between them with two matching gold ring halos, the slimmed
spire sits in the gap between the two plates, and the beacon orb rises above
the Grove plate with its pole hidden behind it.

| item | change | numbers |
|---|---|---|
| spire | `tools/blender/build_market_lantern.py` slimmed: roof 1.30→1.02, mid 0.92→0.74, high 0.50→0.42, eave beads 1.26→0.96, cords/drops 1.16→0.90, banners x 0.84→0.66 / bz 0.88→0.69, star disc 0.66→0.58, ring 0.48→0.42, boss 0.27→0.24, core 0.12→0.11, rays r 0.84→0.74, tip 1.08→0.95; GLB rebuilt | `market-lantern-spire.glb` 177,844 B, 2068 tris, 1 surface (counts unchanged: `qa_372` prints the same verts/tris/bb); HEAD `947afdde…` → now `77aaec4f…` |
| spire in frame | after: left eave gold bead x 990..994, tassel drops x 990..994, Cove plate outer frame ends x 988.5 → bead/drops clear by 1.5..4 px; left eave corner tip still grazes the plate's outer brown frame border by ~1..2 px at y≈360..364 (see Not proven); right eave bead x 1068..1074, Grove plate outer frame starts x 1076 → 2 px clear | probe rays at (985,380) and (1080,352) (the old star/bead hits) now hit the plates, not the spire |
| beacon | `route_lure.gd`: `BEACON_HEIGHT` 9.5→11.0, new `BEACON_BEHIND := 1.3` and `_beacon_base()` = arch + 1.3 m through the gate plane; used by `_build_beacon`, `_choose_crest`, `want_from`, `beacon_point()`; pole now behind the Grove plate | probe rays (1160,380), (1162,380), (1170,380) hit the Grove `TitlePlate` at (-29.37, 7.76, -16.04); before they hit the beacon pole |
| gate crest | `meadow_world.gd::_bridge_read`: the 621/623b 7.15 m single-post mast (mast, crossbar, 2 flags, 2 streamers, orb, halo, finial) on the right post head is removed; each post head now has ONE identical gold halo ring (`Scenery.ring(body, 0.42, 0.045, head_at, warm)`, groups `bridge_arch` + `bridge_crest`); `post_height` 4.35→4.05; beam centre ground+3.70→ground+3.52. Banner, cords, lanterns, tails unchanged. No collider or path added or moved | ring outer top = ground+4.515 = world y 2.885, 0.16 m below the Cove plate bottom frame (world y 3.045). `qa_327_reach` 128/0, `qa_490_hub_guard` 39/0 |

Reads as: two name plates on a clean sky band, a slim lantern spire standing in
the gap between them, and a bridge gate with a gold halo on each post.

## 2. `170-09` bridge-deck boot view

- **Beam crossed the Grove plate bottom margin.** `_bridge_read` beam centre
  ground+3.70 → ground+3.52. Pixel columns x=900..1100 of
  `final-170-09-bridge.png` vs `625-before-170-09-bridge.png`:
  before — Grove plate dark field ends row 261, beam wood starts row 262 (the
  beam covered the plate's bottom frame rows 272..279 and 10 px of its field);
  after — dark field ends row 271, frame rows 272..279, background rows
  280..281, beam wood from row 282. 2 rows clear at 1920x1050; the beam no
  longer touches the plate (`625-after-170-09-plate-beam-2x.png`).
- **Cove plate cut by the frame top.** Framing only, no art moved: in
  `final-170-09-bridge.png` the Cove plate's first visible row (row 0) is
  already the clipped "Pebblecount" text line; its top frame lies above row 0.
  Row 20 dark field runs x 80..630, right frame edge ≈ x 640..660, left frame
  ≈ x 60..80. Identical before and after (same camera, same pixels).
  Recorded as framing of this probe camera; the plate is whole in `170-06`,
  the Cove close-up and the Cove arch view.
- The gate now reads as one gate (both posts haloed, no tall mast on one post).
  `625-after-170-09-left-ring-3x.png`, `-right-ring-3x.png`.

Reads as: the Letterleaf Grove plate whole with a clear margin to the beam,
the two post-head halo rings at both sides, the Cove plate clipped at the
top-left corner by the camera framing only.

## 3. Gate crest

One matching gold ring halo per post head (see item 1). `qa_327_reach` 128/0
and `qa_490_hub_guard` 39/0 confirm no collider or path change.

## 4. Cove close-up

- **Pine in front of the frame.** `meadow_world.gd::_plant_trees` entry
  `[-32.0, 10.0, "pine", 1.7, 0.5]` → `[-32.0, 20.0, "pine", 1.7, 0.5]`
  (same tree, scale, yaw). After (`final-sign-cove-plate.png`): the pine is
  gone from the close-up, "Pebblecount / Cove" is whole and unclipped.
- **Gate post in front of the frame — BLOCKED, no art change.** The post that
  crosses the Cove plate's bottom-right corner and the words of the Grove
  plate behind it is the **Cove portal arch** (`island-arch/IslandArch`, pos
  (-28.84, -1.30, 4.27), aabb y -1.74..3.92, z -0.48..4.94, ≈11 m from the
  close-up eye; the 622 record called it a gate post). It is the path gate:
  it cannot be trimmed without breaking the gate, `qa_490_hub_guard` pins the
  six arches' sightlines and cone, and the sign plate is pinned. Nothing was
  moved. Decision needed from the user: move the close-up stand, shift the
  sign, or accept. See `625-after-cove-closeup-arch-2x.png`.

Reads as: the Cove plate whole with the Grove plate behind it, crossed at
lower-left by the tan portal arch post.

## 5. Hollow Word Tree crown

Before (`625-before-hollow-tree-crown.png`, `-close.png`): V notches between
the five main clumps at 7.5 m; one thin sky slit (~6..10 px) through the ring
at the close-up left edge just above the trunk top.

First attempt (rejected, not shipped): five outer clumps r=1.15 at ring 3.35
plus a filler. The outer clumps are under 1.0 m tall and 1.6..9.0 m wide, so
`StageDressing` took them for round floor plates and replaced them with stone
slabs (brown blobs on the crown) and the words scan gained 2 roof-crossing
pairs (`StaticBatch4 || StaticBatch5/6`). Reverted.

Shipped (`src/world/puzzleArt.js::buildHollowWordTree`, all `crownMat`, one
static batch): main clumps big 1.65→1.78, small 1.35→1.47 (centres 3.18 m
apart, radii sum 3.25 m vs 3.00 m before → big and small clumps now meet),
bridges 1.5→1.65, plus ONE central filler clump r=1.75 at y 8.25 (260 tris;
above the 1.3 size that would make it a floor plate). Crown 2,600 → 2,860
tris. `words-puzzles.glb` HEAD `2f28e547…` → `72b83262…`; export run twice
gives the same bytes; only words changed.
After (`final-hollow-tree-crown.png`, `-close.png`,
`625-after-crown-close-left-2x.png`, `625-after-crown-75m-top-1x.png`):
one green solid silhouette; the close-up left edge has no sky slit; at 7.5 m
the crown's top grass-green row moves from row 14 (before) to row 4 — a
4 px sky margin above the crown, not cut by the frame.

## 6. 15 mm scan (`roof_scan_496.mjs`), before vs after

Dump command: `dump_458_geometry.gd` → `godot/build/qa/625-work/dump_after_final`
(absolute path; a relative path is resolved under `godot/` and writes nothing).
`scan_before.txt` was dumped at the start of the pass BEFORE `--import`
refreshed a stale `.godot/imported` cache; `scan_after.txt` is from the final
tree after `--import` of the current models.

```
zone    tris before→after   surfaces  coplanar_pairs  coplanar_tri_pairs  roof_tris      roof_crossing_node_pairs
meadow  110336 → 110336      357→357   36→36           546→543             5900→5900      10→10
cove    212681 → 213113      413→414   59→59           1548→1548           33012→34031     9→9
grove   332822 → 332822      620→620   88→87           1621→1609           25365→25142    24→24
hollow  334540 → 334540      370→370   45→45           2658→2658           13367→13367    13→13
peaks   167915 → 167915      353→353   66→63           4050→4044           13494→13494     1→1
words   256086 → 256346      581→581   115→117         2614→2622           32645→33680     5→5
falls   254290 → 254290      610→610   125→124         3314→3305           47349→47265    17→17
```

What changed:
- **words**: +260 tris = the filler crown clump (13 leaves x 20 tris); +2
  coplanar pairs / +8 tri pairs = the filler's leaf planes inside the crown;
  roof-crossing node pairs unchanged at 5 (no new `StaticBatch` pair).
- **meadow**: spire slimmed (same tris) — 3 fewer coplanar tri pairs; beacon
  and moved pine change no count.
- **cove, grove, peaks, falls, (meadow partly)**: no 625 art edit in these
  zones; the small deltas are the `--import` cache refresh (cove +432 tris /
  +1 surface / +1019 roof tris and the coplanar counts of grove -12, peaks
  -6, falls -9 tri pairs differ from the stale-cache before dump).
- **No new roof-crossing node pair in any zone.**

## 7. Guards (`docs/qa/625/guards/summary.txt`)

| guard | result | status |
|---|---|---|
| `qa_611_windperch` | 40 check / 0 fail | green, unchanged |
| `qa_490_hub_guard` | 39 / 0 | green, unchanged |
| `island_hours_smoke` | 290 / 0 | green, unchanged |
| `qa_327_reach` | 128 / 0 | green, unchanged (no-collider / no-path rule holds) |
| `qa_feel` | 13 / 0 | green, unchanged |
| `qa_579_aim_quest_objects` | 21 / 0 | green, unchanged |
| `qa_579_vines_pointer` | 12 / 0 | green, unchanged |
| `qa_599_closing_card` | 23 / 0 | green, unchanged |
| `qa_599_desktop_menus` | 23 / 0 | green, unchanged |
| `qa_541_cam_occluders` | 11 / 0 | **first run 11 / 7: NEW red, probe side effect, re-pinned** — see below |
| `qa_372_market_check` | 94 / 1 | **red, known HEAD red** (`MarketLanternSpire adds no collider, Area3D, ZapTarget, light or script`), unchanged |
| `qa_553_d29_star_seed` | 19 / 0 | green, unchanged |
| `qa_623d_pickups` | 1 / 0 | green, unchanged |
| `qa_meadow_route` | 39 / 0 | green, unchanged |

`qa_541_cam_occluders`: the first run failed 7 zone checks on the hub
flying hub/sky decor (`@Node3D@974/…`, `@Node3D@1236/…`, aabb y 3..5 m). Cause:
the probe excludes those decor containers by auto-generated node name
(`@Node3D@981/`, `@Node3D@1243/`, `@Node3D@1977/`), and the 625 gate crest
replaced the 9-node single-post mast with 2 ring halos, so every later auto
name shifted by -7. Re-pinned in `qa_541_cam_occluders.gd::OUT_OF_SCOPE`,
old → new: `@Node3D@981/` → `@Node3D@974/`, `@Node3D@1243/` →
`@Node3D@1236/`, `@Node3D@1977/` → `@Node3D@1970/` (same decor, same
out-of-scope class). Re-run: 11 / 0, camera pool identical to 624b
(hollow 91 meshes / 106,094 tris, cove 93 / 65,088, words 93 / 62,606 = +260
crown tris; 0 poses inside in every zone).

Pinned tests (plate, spire, Sun Tree, pickups): no probe edited to pass.
`qa_372` prints unchanged spire verts/tris/bb; the known red is unchanged.

## 8. Stills (`docs/qa/625/stills/`, 1920x1050)

Before: `625-before-170-06.png`, `-170-09-bridge.png`, `-sign-cove-plate.png`,
`-cove-arch-path.png`, `-arrival-spawn.png`, `-hollow-tree-crown.png`,
`-hollow-tree-crown-close.png`.

After (full frames, `S625_PREFIX=final` default shots):
- `final-170-06.png` — two clean name plates, slim lantern spire in the gap,
  gate with a gold ring halo on each post, beacon orb above the Grove plate.
- `final-170-09-bridge.png` — Grove plate whole, beam below its frame (2 rows
  clear), both post halo rings, Cove plate clipped at top-left by framing only.
- `final-sign-cove-plate.png` — Cove plate whole, pine gone, portal arch post
  still crossing the lower-left corner and the Grove plate behind (blocked
  item 4).
- `final-cove-arch-path.png` — Cove arch from the worn path at 1.5 m: plates
  whole, portal arch at left, beacon halo behind.
- `final-arrival-spawn.png` — hub arrival: plates whole, Sun Tree centre, sky clear.
- `final-hollow-tree-crown.png`, `final-hollow-tree-crown-close.png` — crown
  one green mass, no slit, 4 px sky margin at the top.

Crops: `625-after-170-06-spire-gap-2x.png`, `-spire-cove-edge-4x.png`,
`-spire-grove-edge-4x.png`, `-gate-halos-4x.png`,
`625-after-170-09-plate-beam-2x.png`, `-left-ring-3x.png`, `-right-ring-3x.png`,
`625-after-cove-closeup-arch-2x.png`, `625-after-crown-close-left-2x.png`,
`625-after-crown-75m-top-1x.png`.

## 9. Commands used

```
# export the puzzle stages (deterministic; words only) and reimport (required)
.toolchain/node/node-v22.14.0-win-x64/node.exe scripts/export-godot-puzzle-stages.mjs godot/assets/models
$GODOT --headless --audio-driver Dummy --path godot --import
# spire
.toolchain/blender-4.5.3-windows-x64/blender.exe --background --python tools/blender/build_market_lantern.py
# stills (windowed 1280x720 request; probe writes 1920x1050)
S625_PREFIX=final $GODOT --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
  --path godot --script res://tools/qa/qa_625_stills.gd -- "C:/.../godot/build/qa/625-work/final"
# geometry dump + scan (absolute paths)
$GODOT --headless --audio-driver Dummy --path godot --script res://tools/qa/dump_458_geometry.gd -- "$PWD/godot/build/qa/625-work/dump_after_final"
"$FREEBUFF_BUN" godot/tools/roof_scan_496.mjs "$PWD/godot/build/qa/625-work/dump_after_final" \
  "$PWD/docs/qa/625/scan_after.txt" 15 meadow,cove,grove,hollow,peaks,words,falls
# guards
bash godot/build/qa/625-work/guards.sh
```

## 10. Not proven

- **True clean-HEAD cache baseline scan not run.** `scan_before.txt` came from a
  stale `.godot/imported` cache, so the cove/grove/peaks/falls (and part of
  meadow) coplanar/roof deltas above are attributed to the reimport, not
  isolated against a clean worktree of `a43c515` with a fresh import.
- **Spire GLB bytes are not reproducible** by the Blender rebuild
  (pre-existing exporter non-determinism, `docs/licence-audit.md` row 372);
  counts are unchanged (1 mesh, 1 surface, 2068 tris) and `qa_372` passes its
  geometry checks. Current file sha256 `77aaec4f…` (HEAD `947afdde…`).
- **Spire left eave corner tip** grazes the Cove plate's outer brown frame
  border by ~1..2 px at 1920x1050 (bead, tassel drops and text clear).
- **Item 4 portal arch post** still crosses the Cove close-up frame corner and
  the Grove plate behind it; no art changed, needs a user decision.
- `qa_372` known red (`MarketLanternSpire` collider rule) is confirmed
  unchanged only; not fixed here.
- Guard runs were on the live tree with `--qa-no-focus-pause`; only the stills
  listed above were viewed, no other resolutions or manual play.
- Other untracked `.uid` files present at session start (`qa_617_stills.gd.uid`,
  `qa_623_stills.gd.uid`, `qa_623d_pickups.gd.uid`) were left untracked.
