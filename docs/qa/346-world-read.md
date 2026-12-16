# 346 — World read: a market you can sell from, a legible arch sign, and a solid lantern column

Date: 15 December 2026  
Branch: `godot-development`  
Start HEAD: `3c983be` (good build `godot-alpha.11.67`, audited PASS at `3c983be`)  
Code: market `godot/world/meadow_world.gd`; sign `godot/world/adventure/island_runtime.gd`;
lantern `godot/world/adventure/starlight_lantern.gd`. No version bump, no export,
no seal folder touched.

## 1. What changed

### 1.1 The market (`meadow_world.gd`)

- `_market_read` no longer covers each stall with the two blank `cloth_base`
  apron/upper panels that made the stalls read as orange boards. The stall's own
  counter, shelves, striped awning and timber are left visible.
- Each stall now has a **striped cloth counter skirt** hanging from the counter
  rail to the ground on the customer-facing side (both faces on the round blue
  pavilion), built from the existing `MarketValance` MultiMesh: seven alternating
  stall-cloth and cream strips per face with alternating lengths, so the hem is
  scalloped. 35 strips in total, one draw.
- **Goods on the counter**: two wooden trays per stall on the real counter top
  (y = 0.95 m), each with a rim and a 10-orb pile in the stall's own palette
  (orange, gold, red, green, cream) in two layers; plus a ground basket of the
  same produce at the outer corner of each ordinary stall and both corners of the
  pavilion. The ground basket that landed under the 170-08 child stand was moved
  to the outer corners. The old floating trays at local z ±1.14 m and the old
  hanging-bunch loop in `_market_focal` were removed; `_market_focal` now only
  builds the focal canopy, rope lanterns and the ground goods at the way in.
- **Cloth that hangs**: nine alternating cloth/cream eave strips per stall, two
  long side ribbons per stall, one warm paper lantern per side, and two hanging
  fruit bunches per stall. They are appended to the existing swaying MultiMeshes
  (`MarketHangingLanterns` 17, `MarketHangingFruit` 16, `MarketHangingStrips` 56);
  no new per-frame pass or allocation.
- **One clear way through**: a worked-earth lane of 25 overlapping flat discs
  (two earth colours, no collider, no shader, no light) runs from the south path
  at (6.95, 1.35) between the stall row and the blue pavilion, past the focal
  canopy to (6.98, 10.85). The crate stack that stood in the middle of the open
  square at (8.44, 5.24) was moved beside the first stall at (4.58, 4.86), with a
  crate-top produce display.
- The **market bell** was a straight pale cylinder that filled the 170-08
  foreground as a blank cream slab. It is now a flared bronze cylinder with a
  dark rim and a clapper hanging clear below it; position, posts, beam and
  `ring_bell()` are unchanged.
- All new static market pieces sit under `MarketRead346` (168 meshes merged by
  `StaticGeometryBatch` into 12 draws) and carry the `market_read` group. Stall
  nodes, `VillageStalls.STALLS`/`PROPS`, colliders and the `market_focal` group
  were not moved or resized.

### 1.2 The pads sign label (`island_runtime.gd::_add_portal`)

- Title kept as `"Sunbeam\nMeadow"` (words unchanged), `font_size` 60 → 66,
  `pixel_size` 0.026 → 0.0274 (em 1.56 → 1.808 m, about +16%); title raised to
  y 8.68 m and pushed to z 0.62 m; ink `#fff3d9` → `#fff8e6`, outline
  `#140f0c` → `#0d0907`, outline size still 15.
- The dark plate grew from 9.2 × 5.45 m at y 7.53 m to 10.66 × 6.32 m at y 7.96 m,
  scaled from the same bottom anchor (bottom edge still just above the arch at
  ~4.80 m). Behind it are two new billboarded, unshaded, no-depth-test frame
  layers: a wood `#6e4f33` outer frame (11.28 × 6.94 m, priority 1.2) and a cream
  `#efdfbd` inner rule (10.98 × 6.64 m, priority 1.5). The dark plate stays the
  top opaque layer at priority 2 and the label at priority 4.
- No portal rule, travel target, lock state or standalone title is changed.

### 1.3 The Starlight lantern column (`starlight_lantern.gd`)

- Replaced the 42 m pale `beacon` cone (which ran from the ground through the
  hanging body and washed to cream) with a solid amber pylon under the high sky
  lantern: stepped stone foot drum and pedestal, a bright gold base collar, a
  slightly tapered glowing amber shaft with three bronze bands and four bronze
  ribs, a flared bronze capital, a gold flare, a glowing head orb, a dark roof
  cap and a finial with a small gold tip. The head top is at world y ≈ 15.5 m,
  inside the packed 170-04/05 frame; the foot reaches world y 0 and overlaps the
  existing Words plinth (world y ≈ 0.75 m).
- The shaft uses its own solid-glow materials (`_solid_glow`, amber `#e09032` /
  `#ffb23e` with emission) instead of the shared cream-shifting `Scenery.material`,
  and still swaps dark/lit in `_apply_lit`. The static pylon parts are in
  `LanternColumn346` (19 meshes merged by `StaticGeometryBatch` into 3 draws).
- The translucent `beam` is now only a slim link from the pylon top (world
  y ≈ 15.3 m) to the hanging body bottom (world y ≈ 28 m); `upper_beam`, the sky
  body/ribs/halo, `SKY`, `DEST`, the plinth, interactions, story beats and the
  opening route are unchanged.

### 1.4 Evidence probes, credits, records

- New probes (kept): `godot/tools/qa/qa_346_views.gd` (three fixed 1280×720
  views, 7 checks) and `godot/tools/qa/qa_346_packed.gd` (the 170 framing at
  1920×1050, 9 stills + 2 checks; the 38 inner build checks pass). Temporary
  ground probe removed before commit.
- `godot/ASSET_CREDITS.md`: appended **Project-generated world-read pass
  (piece 346)** — source files, author (Starlight Hollow project / kidseib2),
  licence MIT and link. `docs/licence-audit.md`: added a matching row to the
  asset table. No third-party asset was added.

## 2. Before/after stills opened

1280×720, all six opened (downscaled JPEG previews of the PNGs):

| View | Before | After |
| --- | --- | --- |
| `346-pads-sign` | `godot/build/qa/346-before-views/346-pads-sign.png` | `godot/build/qa/346-after-views/346-pads-sign.png` |
| `346-market-close` | `godot/build/qa/346-before-views/346-market-close.png` | `godot/build/qa/346-after-views/346-market-close.png` |
| `346-lantern-column` | `godot/build/qa/346-before-views/346-lantern-column.png` | `godot/build/qa/346-after-views/346-lantern-column.png` |

Packed `170` framing, 1920×1050, opened before and after:

| Still | Before | After |
| --- | --- | --- |
| `170-01-meadow-pads-sign` | `godot/build/qa/346-before-packed/170-01-meadow-pads-sign.png` | `godot/build/qa/346-after-packed/170-01-meadow-pads-sign.png` |
| `170-04-words-dusk` | `godot/build/qa/346-before-packed/170-04-words-dusk.png` | `godot/build/qa/346-after-packed/170-04-words-dusk.png` |
| `170-05-words-night` | `godot/build/qa/346-before-packed/170-05-words-night.png` | `godot/build/qa/346-after-packed/170-05-words-night.png` |
| `170-06-meadow-arrival` | `godot/build/qa/346-before-packed/170-06-meadow-arrival.png` | `godot/build/qa/346-after-packed/170-06-meadow-arrival.png` |
| `170-07-market-path` | `godot/build/qa/346-before-packed/170-07-market-path.png` | `godot/build/qa/346-after-packed/170-07-market-path.png` |
| `170-08-market-close` | `godot/build/qa/346-before-packed/170-08-market-close.png` | `godot/build/qa/346-after-packed/170-08-market-close.png` |

(The other packed stills, `170-02`, `170-03` and `170-09`, were written by the
same run but not opened: the sun wheel and bridge were not changed by this pass.)

## 3. Does each now read right?

- **Market — reads as a market now, with one foreground caveat.** In both
  `170-08` (after) and the 1280 close view the stalls read as counters you could
  stand behind: striped cloth skirts over the counter faces, timber posts and
  awnings visible above, two trays of piled produce on each counter, produce
  baskets at their feet, cloth fringe and lanterns hanging from the eaves, and
  the blue pavilion on the right with its own striped skirt and pottery. The
  worked-earth lane is visible from the south approach (`170-07`) and curves
  between the counter row and the pavilion in `170-08`; the crate stack and
  barrel now sit beside the first stall instead of in the middle. The market
  bell is a flared bronze shape with a rim and clapper, not the blank cream slab.
  Caveat, not hidden: in `170-08` the foreground bell and its post are still
  large in the upper-left and cover part of the red stall, and the lane patches
  are deliberately low flat discs, so at close range they read as worn patches
  rather than a paved road. I judge the frame as reading as a place where people
  sell things; I cannot prove a child reads the bell as a bell at that distance.
- **Pads sign — clearly readable; the "faintest thing" premise was not true in
  the baseline stills.** The before 1280 and packed `170-01` frames already
  showed the cream text on its dark plate as crisp and legible. What changed is
  real but modest: em +16%, brighter ink and darker rim, and a wood/cream frame
  behind the same dark field, so the sign now reads as a painted arch sign
  rather than a floating dark rectangle. Measured from the three `qa_318_sign`
  stands after the change: line height **35 / 29 / 30 px** (bar ≥ 24; 323 was
  31 / 25 / 26), every one of the 13 letters **≥ 10.17:1** (worst 10.17 / 10.22
  / 10.19; bar 7.0), plate field behind the glyphs 100% plate, **0 foreign
  pixels** on the plate, and margins now L44/R46/T22/B54, L33/R32/T17/B45 and
  L35/R33/T19/B46 px (bar ≥ 6; 323 top margins were 10 / 9 / 9). The words are
  unchanged and the plate is scaled as a sign panel, not a full-width banner.
- **Lantern column — reads as a tall solid glowing tower with a clear top and
  base in the packed Words frames; in the Meadow arrival frame the lower half is
  behind the foreground pine.** In `170-04` (dusk) and `170-05` (night) the
  column now has a clear silhouette: a gold head orb under a dark roof cap and
  finial, a ribbed and banded amber shaft, a bright gold base collar on a dark
  pedestal, and only a slim translucent beam above it to the sky lantern. The
  before pale wedge with no top and no base is gone. In the 1280 Words view it
  reads as the same small striped tower above the gate; in `170-06` from the
  meadow arrival the pine tree in front hides the lower shaft and pedestal, so
  only the glowing head and upper shaft peek out above the branches. The top is
  visible in all three Words/meadow frames where the destination is in view; the
  full base is only visible in the Words frames, and I will not claim a clear
  base in `170-06`.

## 4. Checks and suite totals

- `qa_318_sign.gd`: **30 checks, 0 failures** (unchanged bar, see measurements
  above).
- `qa_village_stalls.gd`: **18 checks, 0 failures** (stalls 4, props 8, colliders
  4/4, clearances unchanged, frame worst 17.14 ms vs bar 22 ms).
- `qa_334_places.gd`: **10 checks, 0 failures**; `qa_228_places.gd`: **11 checks,
  0 failures**.
- `qa_346_views.gd`: **7 checks, 0 failures**; `qa_346_packed.gd`: **2 checks +
  38 inner build checks, 0 failures**.
- `qa_340_crouch.gd`: **94 checks, 0 failures** (unchanged).
- Full suite (`tools/qa/run_suite.sh`, Windows engine, 75 entries, run on the
  working tree before the record commits): `entries=75`, `pass-lines=3459`,
  `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`. Recounted from the 75 logs:
  **75 logs, 3,459 `^PASS` lines, 0 `^FAIL` lines** (`suite-summary.txt`,
  `commit=3c983be…`, `tree=dirty`). Inside it: `art_style` **44 PASS / 0 FAIL**
  (log and `Art style smoke: 0 failure(s)`), `bridge_cross` **8 checks, 0
  failures**, `reachability` **`REACH327_SUMMARY taken=126/126 failures=0`**.

## 5. Performance

- Market close 1280 view: before **215 draw calls / 617,906 primitives**, after
  **207 draw calls / 626,486 primitives** — 8 fewer draws, about 8.6k more
  primitives (most of the new geometry is merged: `MarketRead346` is 168 meshes
  → 12 draws; `LanternColumn346` is 19 meshes → 3 draws). No new per-frame
  allocation: the new cloth fringe, lanterns and fruit bunches append to the
  existing three swaying MultiMeshes, and the lane/frames are static.
- `qa_331_perf.gd` (1920×1080 requested / 1152×648 viewport, Low, vsync off,
  **6 checks, 0 failures**), matched before/after by stashing only the three
  changed source files and restoring them afterwards:

  | Phase | Before (11.67) | After run 1 | After run 2 | After run 3 |
  | --- | --- | --- | --- | --- |
  | idle | 49.1 fps | 47.4 | 52.5 | 46.4 |
  | pickups | 46.9 fps | 45.3 | 50.0 | 45.2 |
  | relight | 71.7 fps | 67.7 | 73.1 | 68.0 |

  The 45 fps floor is met in every phase of every after run (lowest pickup mean
  45.2 fps). The matched single-run drops (1.6–4.0 fps) are **inside the
  run-to-run spread** measured by repeating the after run three times (about 6
  fps idle, 5 fps pickups), so this run does not prove a frame-time cost from
  the art; it also cannot rule out a small one below that noise. The market
  close view's draw calls went **down** 8 (215 → 207) with +8,576 primitives,
  and all new static geometry is merged into 12 + 3 draws.

## 6. Credits and licences

- `godot/ASSET_CREDITS.md`: appended **Project-generated world-read pass
  (piece 346)** with all covered parts, source paths, author (Starlight Hollow
  project / kidseib2), licence (MIT, copyright 2026 kidseib2) and the project
  licence link.
- `docs/licence-audit.md`: added one row for the piece 346 project-generated
  work under the asset-rows table. No third-party asset was used or added; no
  licence text changed.

## 7. What I could not prove

- A seven-year-old's actual read. Every judgement here is an adult looking at
  the opened 1280 and packed 1920 stills; there is no child playtest.
- That the baseline sign was the "faintest thing in frame": it was legible in
  the opened 1280 and packed `170-01` stills and measured 31/25/26 px line
  height with ≥ 9.8:1 letters in 323. The 346 sign change is an improvement, not
  a repair of an illegible sign.
- That the lantern column base is visible from the Meadow arrival (`170-06`):
  the foreground pine hides the lower shaft and pedestal; only the head and
  upper shaft show above the branches there. The full column reads in the Words
  frames `170-04` / `170-05`.
- That the 1280 `qa_346_views` Words camera is pixel-identical to the packed
  `170-04` camera: the manual view settles with the chase camera at y = 4 m,
  while the packed run logs y = 3 m. Both were shot and opened; the packed `170`
  framing is the one used for the final lantern read.
- A frame cost below this machine's run-to-run noise: the matched
  `qa_331_perf.gd` pair overlaps the three after repeats, and the lowest pickup
  mean (45.2 fps) has only 0.2 fps of headroom above the 45 floor. No
  driver-level shader-compile measurement was made for the new materials.
- That no floating piece can be seen at some angle or distance outside the
  opened stills; checks cover footprints, colliders, reachability, and the
  fixed views only.
