# 347 — The bridge as a crossing: a mouth, a drop, and a gate worth reaching

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD: `ca2a155` (good build `godot-alpha.11.67`; 346 landed and pushed)  
Code: `godot/world/meadow_world.gd` (`_bridge_read`), `tools/blender/build_pond_bridge.py`,
`godot/assets/models/meadow-pond-bridge.glb`. No version bump, no export, no seal
folder touched.

> **349 follow-up (16 December 2026):** piece 349 closed the 348 audit findings:
> it removed the duplicate 334 entry posts, moved the far-gate still stand,
> trimmed the GLB bevels (12,568 → 7,704 triangles), corrected the arch wording
> and re-measured the bridge cost with host load in the log. The stills in §2 are
> the 347 after tree; the current bridge stills are in `build/qa/349-views` and
> the 349 record is `docs/qa/349-bridge-cleanup.md`.

## 1. What changed

### 1.1 The authored bridge body (`build_pond_bridge.py`, GLB)

- Replaced the solid stone parapet walls with an **open stone balustrade**: a low
  dark curb, seven eight-sided balusters a side, a pale top rail, and a tall dark end
  post with a copper orb at each corner. The water and the drop now show through
  the sides instead of a flat wall.
- Added a **stone threshold** at both deck ends, a **dark soffit** under the deck,
  a **light keystone** against the existing medium-stone arch ring (the voussoir
  stones keep their original `BridgeStone` material; only the keystone changed
  from dark to light), and the keystone medallion and star on **both** faces (it
  was on one side only). *(348 audit correction: this record first said "dark
  arch ring"; the ring material did not change.)*
- Added the **far-side lantern posts** and a stone bracket under every lantern
  post, so all four corners are framed and no lantern floats beside the deck.
- Rebuilt GLB: **12,568 triangles, 7 surfaces, 774,376 bytes**, SHA-256
  `bf61d35ececba0821fb7a169d9e8719640d739831bb641dea4f4b00609aa850e`
  (349 rebuilt the GLB at 7,704 triangles and 453,340 bytes by trimming bevel
  segments; see §4 and the 349 record).
  Builder SHA-256 `2ef2cf84ebd8dfcc77f731d0228eb93783d15e6c1d0d8165baf55b44512460c3`.
- **The deck collider is untouched**: box `8.2 x 0.18 x 3.36` at
  `PondBridgeFrame.CENTRE + (0, -0.08, 0)`, with the same two ramp shapes. No
  walk surface, take rule, reach, crouch, save, story line, input or portal rule
  was edited.

### 1.2 The near-bank mouth (`meadow_world.gd::_bridge_read`)

- Two tall timber posts on stone feet at 6.95 m along the bridge, 2.45 m either
  side of the line (outside the 2.15 m walk corridor), each with a warm lantern
  and a cap.
- A sagging rope between them at 3.18 m with **seven cloth flags** in the stall
  palette, and a **stone threshold slab** 4.60 x 0.55 m across the path at ground
  level. The posts add no collider and do not narrow the path.
- The mouth is now a readable frame from the near bank: two lit posts, a line of
  cloth, and a stone lip before the deck.

### 1.3 The far gate (`meadow_world.gd::_bridge_read`)

- Gate posts raised from 3.70 m to **4.35 m**, with a larger base; the beam is at
  **4.25 m** above the far bank and 6.20 m wide.
- Banner enlarged to **4.40 x 1.15 m** with a 4.20 x 0.20 m cream band.
- Crest mast raised to 2.55 m above the beam; the crossbar is 2.20 m wide, the
  flags are **0.66 x 0.90 m**, two long streamers hang below them, and the crest
  orb (0.24 m) sits **7.15 m above the far bank** with a warm halo and a finial
  (the probe prints 7.15 m above `height_at(arch_point())`, whose ground point is
  0.4 m beyond the gate line; the code places the orb 7.20 m above the ground at
  the gate line. 348 audit note).
- The gate still stands on the same line, with the same posts at 2.45 m either
  side of the path. No portal, lock, travel target or story rule changed.

### 1.4 Batching and cost

- The new runtime dressing is in `PondBridgeRead`: **77 meshes merged into 7
  draws** (was 51 into 7). The authored GLB is still 7 surfaces, so the bridge
  body adds no draw call.
- No new per-frame allocation: the threshold flags are static, the rope is
  static, and the gate pieces are static. No new light, no fog or exposure
  change, no new shader.

## 2. Stills opened

All stills are 1280x720 with the HUD hidden. Four use the child's own
third-person camera; `347-side` uses a free `Camera3D` at 2.2 m above the
near-bank ground, not the child's camera (348 audit correction). Before is
`ca2a155`; after is this tree.

| Stand | Before | After |
| --- | --- | --- |
| `347-near-bank` | `godot/build/qa/347-before-views/347-near-bank.png` | `godot/build/qa/347-after-views/347-near-bank.png` |
| `347-mid-span` | `godot/build/qa/347-before-views/347-mid-span.png` | `godot/build/qa/347-after-views/347-mid-span.png` |
| `347-looking-back` | `godot/build/qa/347-before-views/347-looking-back.png` | `godot/build/qa/347-after-views/347-looking-back.png` |
| `347-far-gate` | `godot/build/qa/347-before-views/347-far-gate.png` | `godot/build/qa/347-after-views/347-far-gate.png` |
| `347-side` | `godot/build/qa/347-before-views/347-side.png` | `godot/build/qa/347-after-views/347-side.png` |

Packed `170` framing, 1920x1050, opened before and after:

| Still | Before | After |
| --- | --- | --- |
| `170-09-bridge-lantern-lit` | `godot/build/qa/347-before-packed/170-09-bridge-lantern-lit.png` | `godot/build/qa/347-after-packed/170-09-bridge-lantern-lit.png` |

I opened all five 1280 pairs and the packed `170-09` pair. I did not open the
other eight packed stills: the bridge is only in `170-09`, and the sun wheel,
market and Words frames were not changed by this pass.

### What each still now says

- **Near bank — the mouth reads.** Before: the bridge was a small pale wedge
  behind a clutter of entry posts, a bright pickup orb and the opening-quest
  vine; nothing framed the way on. After: two tall lit posts stand either side
  of the path, a line of red/cream/amber flags crosses between them, and a stone
  threshold lies across the ground before the deck. The bridge and the far gate
  crest sit inside that frame. Caveat: the bright pickup orb and the big vine are
  still in the foreground; they are gameplay objects and were not moved.
- **Mid-span — the crossing now has water under it.** Before: the solid parapet
  walls hid the pond and the deck read as a flat pale walkway. After: the open
  balustrade shows water on both sides through the gaps, the dark curb and pale
  top rail read as a rail, and the far gate's taller banner, crest flags and orb
  stand above the deck. Caveat: the story vines still crowd the gate's lower
  half; the crest and orb are the parts that clear them.
- **Looking back — the bridge is a place, not a corridor.** Before: solid
  parapets and a flat deck, with the near bank hidden behind them. After: the
  open rails show the water and the near bank, the threshold flags are visible
  at the far end, and the market beyond reads as the place you came from.
  Caveat: the near bank is busy with market props and pickups; the bridge mouth
  is clear but not isolated.
- **Far gate — the gate is bigger, but this stand is under it.** Before: the
  camera sat under the old banner and the gate read as a large orange board.
  After: the posts are taller, the beam is higher, and the banner is wider, but
  the camera is still under the banner, so the crest is above the frame. This
  stand shows the gate's underside and the bridge behind it; the **mid-span**
  still is the one that shows the crest, flags and orb as the destination.
- **Side — the arch and the water read from outside.** Before: a pale slab with
  a solid parapet, sitting on bright water. After: the open balustrade, the dark
  curb, the dark soffit and the four lantern posts read as a stone bridge; the
  water is visible through the rails and under the deck. Caveat: the bridge is
  low over the pond (deck about 0.36 m above the water), so the drop is a pond
  drop, not a gorge. The arch ring is partly hidden by the deck from this bank
  height.
- **Packed `170-09` — the play view agrees.** Before: solid parapets, flat pale
  deck, gate banner with small flags. After: open rails with water on both
  sides, a taller gate, larger crest flags and a clear orb above the banner.
  Caveat: a bright pickup orb and the story vines sit in front of the gate; the
  crest and orb are the parts that read.

## 3. Checks and suite totals

- `qa_347_bridge_views.gd`: **21 checks, 0 failures** after. The same probe on
  the before tree reports **19 checks, 3 expected failures** because the threshold
  group, `BridgeCrestOrb` and `BridgeGateBeam` do not exist there; the before
  stills are still valid. Five 1280x720 stills; threshold group 22 pieces; crest
  orb 7.15 m above the far bank; gate beam 4.20 m above the far bank; deck
  collider unchanged.
- `qa_347_bridge_perf.gd`: **4 checks, 0 failures** (two stands, 180 frames each).
- `qa_337_bridge.gd`: **14 checks, 0 failures**; visible authored mesh 1, hidden
  0, 7 surfaces, extents along 13.12 m, across 4.76 m, height 6.09 m; deck
  collider unchanged.
- `qa_334_places.gd`: **10 checks, 0 failures**; `PondBridgeRead` exists,
  `deck_chevron` 10 arms, `bridge_arch` 52 pieces.
- `qa_bridge_capture.gd`: **6 checks, 0 failures**; visible 1, hidden 0,
  surfaces 7, span 11.91 m, no placeholder plank.
- `qa_bridge_cross.gd`: **8 checks, 0 failures**. The child walks from +7.0 m to
  −6.0 m, 76 frames on the deck, `y_min -1.61`, lateral 0.03 m, deck step 0.10 m,
  camera crown jump 0.04 m, no fall. The walking is proven, not assumed.
- Full suite (`tools/qa/run_suite.sh`, 75 entries, run on the working tree before
  the record commits): **entries=75, pass-lines=3459, fail-lines=0, exit=0,
  verdict=SUITE PASSED** (`suite-summary.txt`, `commit=ca2a155…`, `tree=dirty`).
  Recounted from the 75 logs: **75 logs, 3,459 `^PASS`, 0 `^FAIL`**. Inside it:
  `art_style` **44/0**, `game_feel` **43/0**, `bridge_cross` **8/0**,
  `reachability` **128 PASS / 0 FAIL** with `REACH327_SUMMARY taken=126/126
  failures=0`. `qa_340_crouch` **94/0** (separate scenario, `build/qa/347-crouch`).
- **348 audit note:** that suite ran on a dirty tree at `ca2a155`. The same suite
  re-run on the clean committed tree `7622b29` gave `entries=75 pass-lines=3459
  fail-lines=0 exit=0 verdict=SUITE PASSED tree=clean` at 2026-12-16 01:28:19 UTC.

## 4. Performance

`qa_347_bridge_perf.gd`, Low preset, 1920x1080 window / 1152x648 viewport,
vsync off, warm cache. The probe logs host CPU load (Windows processor counter
through PowerShell) and static memory before and after each stand's frame
sample, inside the QA log itself (`QA347_HOST`).

**348 audit (16 December 2026).** The original 347 pair was not load-matched and
could not support "no measurable frame cost". A matched re-run put that untrimmed
347 tree 2–3 fps (3–5%) lower at both stands, with +5,240 primitives and
unchanged draw calls (see `docs/qa/348-audit.md`).

**349 trim and matched re-measure (16 December 2026).** Piece 349 trimmed the
authored GLB's box bevels from two segments to one (12,568 → 7,704 triangles,
774,376 → 453,340 bytes; same seven surfaces). In-frame primitives are now
**below** the pre-347 tree at both stands: near bank **753,731** against 754,459
(−728) and mid-span **603,307** against 604,107 (−800), replacing the old
+5,240; draw calls stay **308 / 155**. Four interleaved matched runs of
`ca2a155` (before) and this tree (after) were made in the order before-a,
after-a, after-b, before-b, after-c, before-c, before-d, after-d, with the same
probe, engine and preset. All runs were warm: before `cold=false
imported_files=2098 user_shader_cache_files=269`; after `cold=false
imported_files=16910 user_shader_cache_files=269` (the before tree is an
extracted copy, so its file count is smaller; the shader cache count is equal).
Each row's host load is the before → after reading written in that log at the
stand.

| Run | Tree | Host near before → after | Host mid before → after | near fps | mid fps | prims near / mid |
| --- | --- | --- | --- | ---: | ---: | --- |
| before-a | `ca2a155` | 29% → 18% | 18% → 19% | 59.4 | 61.0 | 754,459 / 604,107 |
| after-a | 349 | 12% → 13% | 23% → 21% | 56.0 | 56.9 | 753,731 / 603,307 |
| after-b | 349 | 16% → 22% | 15% → 19% | 53.5 | 58.1 | 753,731 / 603,307 |
| before-b | `ca2a155` | 20% → 16% | 13% → 17% | 54.2 | 56.1 | 754,459 / 604,107 |
| after-c | 349 | 14% → 21% | 31% → 21% | 60.5 | 61.0 | 753,731 / 603,307 |
| before-c | `ca2a155` | 21% → 15% | 21% → 17% | 55.8 | 59.4 | 754,459 / 604,107 |
| before-d | `ca2a155` | 29% → 14% | 11% → 23% | 53.4 | 59.6 | 754,459 / 604,107 |
| after-d | 349 | 29% → 19% | 12% → 20% | 56.2 | 58.2 | 753,731 / 603,307 |

- Means: **before 55.7 near / 59.0 mid fps; after 56.6 near / 58.6 mid fps.**
  The after means are +0.9 fps near and −0.5 fps mid against before, inside the
  53.4–61.0 fps run-to-run spread on a host whose stand readings moved between
  11% and 31% (one run-start sample in before-b logged 40%; 350 audit note).
  The old untrimmed tree's matched after mean was 54.7 / 53.5 fps; the trimmed
  tree is above that, but host conditions differed, so this is not a
  controlled before/after-349 comparison. The trim recovered the primitive cost
  and no 3–5% frame cost is visible in these means; I cannot prove a zero cost
  from eight runs (see §6).
- The **45 fps floor is met** in every run at both stands (lowest mean 53.4 fps,
  max mean frame time 18.72 ms). `over22` was 2 in every stand except after-b
  near (8) and before-d near (7).
- Draw calls are unchanged: near bank **308**, mid-span **155**. Primitives are
  728 below the pre-347 tree near bank and 800 below mid-span. The GLB is 7,704
  triangles against 9,056 before and 12,568 in the untrimmed 347 tree.
- No new per-frame allocation and no new light. `PondBridgeRead` is 77 meshes
  into 7 draws; the GLB is 7 surfaces.

## 5. Credits and licences

- `godot/ASSET_CREDITS.md`: appended **Project-generated bridge crossing pass
  (piece 347)** with the GLB hash, builder hash, covered parts, author
  (Starlight Hollow project / kidseib2), licence MIT and the project licence
  link.
- `docs/licence-audit.md`: added a matching row to the asset table.
- No third-party mesh, texture, font, audio clip or reference image was added.
  The bridge's stone, timber, copper, moss and glow materials and the stall
  cloth palette are existing project work.

## 6. What I could not prove

- A seven-year-old's actual read. Every judgement is an adult looking at the
  opened 1280 and packed 1920 stills; there is no child playtest.
- That the bridge feels like a high drop. It is a low stone bridge over a shallow
  pond (deck about 0.36 m above the water); the open rails and the water below
  read, but the drop is modest. I did not raise the deck or change the walk
  surface.
- That the far gate crest reads from the far-gate stand in this 347 pass: that
  camera sat under the banner and the crest was above the frame. **349 closed
  this**: the stand moved 6.5 m beyond the gate aiming at the crest, and the
  re-shot still shows the crest mast, flags, halo and orb (see
  `docs/qa/349-bridge-cleanup.md`).
- That the story vines no longer crowd the gate. They are existing gameplay
  objects and were not moved; the taller crest and orb clear them, but the lower
  gate is still partly behind leaves.
- That the near-bank pickup orb and vine do not compete with the mouth. They are
  gameplay objects and were not moved.
- A zero frame cost. The 349 matched eight-run pairs have equal means inside
  run-to-run noise (after +0.9 fps near, −0.5 fps mid), not proof of zero cost,
  and only two stands were sampled.
- That no floating or intersecting piece can be seen from an angle outside the
  five stills. The checks cover the fixed stands, the collider and the walk.
- No export or sealed build was made; the version stays `godot-alpha.11.67`.
