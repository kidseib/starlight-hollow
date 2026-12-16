# 348 — Independent audit of 347 (the bridge crossing pass)

Date: 16 December 2026  
Branch: `godot-development`  
Audited tree: HEAD = origin = `7622b29f872e42e80ea222060bf2a05191d8220d`, clean,
version `godot-alpha.11.67` (no bump, no export, no seal folder).  
Base before 347: `ca2a155`. 347 commits: `ba617b1`, `b238309`, `d4ab5be`, `7622b29`.  
Scope: audit only. No game, art, tool, test or bar was changed. Only the record
docs changed: this file added, and factual corrections inside `docs/qa/347-bridge.md`
(each marked "348 audit correction" / "348 audit note").  
**Result for 348: PASS, with findings.** No gameplay regression was found (walk,
collider, deck step, suite, version and licence all stand). The findings are record
errors, one overstated performance conclusion, one weak stand, near-bank post
clutter, and one pre-existing QA script error.

## 1. What I checked first: state and diff

Commands:

- `git rev-parse HEAD`, `git rev-parse origin/godot-development`,
  `git status --porcelain`: both `7622b29f872e42e80ea222060bf2a05191d8220d`,
  working tree empty.
- `cat godot/VERSION` → `godot-alpha.11.67`; `godot/project.godot` line 6 →
  `config/version="godot-alpha.11.67"`;
  `git diff ca2a155..7622b29 -- godot/VERSION godot/project.godot` is empty.
- `git log --oneline -8`: `7622b29`, `d4ab5be`, `b238309`, `ba617b1`, `ca2a155`,
  `e0fd748`, `fa5e771`, `718a932`.
- `git diff --name-status ca2a155..7622b29`: 13 files only:
  - `CHANGELOG.md`, `HANDOFF.md`, `MISSION_STATE.md`, `docs/qa/347-bridge.md`,
    `docs/licence-audit.md`, `godot/ASSET_CREDITS.md` (record docs);
  - `godot/assets/models/meadow-pond-bridge.glb`,
    `tools/blender/build_pond_bridge.py` (art);
  - `godot/world/meadow_world.gd` (layout/dressing);
  - `godot/tools/qa/qa_347_bridge_views.gd` (+`.uid`),
    `godot/tools/qa/qa_347_bridge_perf.gd` (+`.uid`) (QA tools).
- `git diff -U0 ca2a155..7622b29 -- godot/world/meadow_world.gd | grep '^@@'`:
  every hunk sits in `_bridge_read` (lines 1548–1679). No hunk touches
  `_build_pond_bridge`, the deck collider, the ramps, take rules, reach, crouch,
  saves, story lines, input, portal rules or movement numbers. The builder diff
  touches only the keystone/medallion, the parapet→balustrade block, the deck-end
  thresholds, the soffit, the lantern corners and its comments.
- `ls -lt godot/build`, `find godot/build -maxdepth 1 -newermt 2026-12-16`:
  nothing in `godot/build` was created or changed by 347; `windows-11.67-final`
  is untouched (15 December 14:36). No version bump, export or seal happened.

Note: the diff is inside the allowed areas (art, layout, dressing, QA tools,
records). The only behaviour change a player can meet is visual dressing in
`_bridge_read`.

## 2. Commands I ran and their real totals

1. **Full suite on the clean committed tree** (no worktree edits, no changes):
   `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/348-suite`
   - `godot/build/qa/348-suite/suite-summary.txt`:
     `suite run 2026-12-16 01:28:19 UTC`, `commit=7622b29f872e42e80ea222060bf2a05191d8220d`,
     `tree=clean`, `entries=75`, `pass-lines=3459`, `fail-lines=0`, `exit=0`,
     `verdict=SUITE PASSED`.
   - My own recount from the logs: 75 `*.log`, 3,459 `^PASS`, 0 `^FAIL`.
   - Named entries: `art_style` 44/0, `game_feel` 43/0, `bridge_cross` 8/0,
     `reachability` 128 PASS / 0 FAIL with
     `REACH327_SUMMARY taken=126/126 failures=0`, `version_stamp` 9/0.
   - `bridge_cross.log`: `CROSS along_start=7.0 along_end=-6.0 frames_on=76
     y_min=-1.61 y_max=-1.26 lateral=0.03 step=0.10 cam_jump=0.04 fell=false`.
2. **GLB count** (node script reading the GLB JSON chunk, not the builder):
   `{"meshes":1,"primitives":7,"materials":7,"triangles":12568,"nodes":1}`
   with materials `BridgeStoneLight, BridgeStoneDark, BridgeStone, BridgeCopper,
   BridgeGlow, BridgeTimber, BridgeMoss`. Before at `ca2a155`:
   `{"meshes":1,"primitives":7,"materials":7,"triangles":9056}`.
   `sha256sum` of the new GLB
   `bf61d35ececba0821fb7a169d9e8719640d739831bb641dea4f4b00609aa850e`,
   size 774,376 bytes; builder SHA-256
   `2ef2cf84ebd8dfcc77f731d0228eb93783d15e6c1d0d8165baf55b44512460c3`,
   16,412 bytes. Before GLB 582,584 bytes.
3. **My own audit probe** (temporary, in gitignored `godot/build/qa/348-probe/`,
   not committed): `qa.ps1 -Scenario build/qa/348-probe/audit348_probe.gd -Out build/qa/348-probe`
   → `QA audit348_probe: 17 check(s), 0 failure(s)` (visible window, 19 s).
   Same probe on an extracted `ca2a155` copy (temp, `git archive`): mesh count
   and walks compared below.
4. **Matched perf re-run** (temp copy of `ca2a155` extracted with `git archive`,
   the same `qa_347_bridge_perf.gd` copied into it, both trees imported, warm
   cache, Low, 1920×1080 window, host CPU sampled 3× before/after each run and
   written into each log): order before, after, after, before (`run_perf.ps1` in
   temp). Totals in §6.
5. **Log and still checks**: `grep`/`cat` on the 347 logs and my own logs;
   images downscaled to temporary JPGs (project files untouched) and opened.

## 3. The eight claims of 347

| # | Claim | Verdict | Evidence |
| --- | --- | --- | --- |
| 1 | Bridge body rebuilt: open balustrade, dark soffit, dark arch ring with light keystone, thresholds both ends, 12,568 tris, 7 surfaces | **Partly proven** | GLB parses to 12,568 triangles, 7 primitives/materials, 774,376 bytes, hash matches; builder has curb, 7 eight-sided balusters a side, top rail, tall end posts, 4 corner lanterns with brackets, thresholds at ±4.12 m, soffit boxes, dark curb material `BridgeStoneDark`, medallions and stars on both faces (single face before). **But the arch ring is not dark**: the voussoirs keep the original medium `BridgeStone` material (unchanged in the diff); only the keystone changed from `BridgeStoneDark` to `BridgeStoneLight` (builder lines 217–232). Record and credits say "dark arch ring" — wrong. |
| 2 | Near bank: 2 tall lit posts, sagging rope with 7 flags, stone slab; posts outside corridor, no collider | **Proven** | `meadow_world.gd` 1548–1593: posts at `along 6.95`, `across ±2.45`, base radius 0.18 → inner edge 2.27 m > 2.15 m corridor; rope at 3.18 m sag 0.24 (lowest 2.94 m), flags at t = 1/8…7/8, three colours; slab 4.60 × 0.08 × 0.55 rotated across the path. Probe: 22 threshold pieces, all `MeshInstance3D`, 0 `CollisionObject3D` under `BridgeThreshold347` and under `PondBridgeRead`; no collision body sits at the post spots; a child walked the post line (`along 7.60 → 6.19` across 2.45) straight through the `6.95` spot without stopping or falling. |
| 3 | Far gate: posts 4.35 m, beam 4.25 m, banner 4.40 × 1.15 m, bigger flags, streamers, halo, finial, orb 7.15 m | **Proven** (height reference note) | `meadow_world.gd` 1603–1684: `post_height 4.35`, beam size 6.20 × 0.34 × 0.34 at `ground + 4.25`, banner 4.40 × 1.15 at `ground + 3.55`, band 4.20 × 0.20, mast 2.55 at `ground + 4.25`, bar 2.20, flags 0.66 × 0.90, streamers 0.18 × 1.10, orb 0.24 at `mast_at + 2.95`, halo radius 0.55, finial 0.55; gate line (`arch = far_end - 0.4 - 2.6`) unchanged; posts at ±2.45; no portal/travel/story edit in the diff. Probe log (347): crest `above=7.15` and beam `above=4.20` are measured from `height_at(arch_point())`, whose ground point is 0.4 m beyond the gate line (`arch_point()` returns 7.5 m from centre; `_bridge_read` builds the gate at 7.1 m). The code places the orb 7.20 m and the beam 4.25 m above the ground at the gate line. Numbers agree once the reference point is named. |
| 4 | Deck collider and ramps unchanged; walk surface unchanged | **Proven** | `git diff` shows no change in `_build_pond_bridge`; the collider stays box 8.2 × 0.18 × 3.36 at `CENTRE + (0, -0.08, 0)` with ramp boxes 2.45 × 0.20 × 3.30 at `±5.30` and rotation `∓atan2(0.42, 2.25)`. Probe body list shows `PondBridgeDeck` with exactly those three shapes. My walks on `ca2a155` and on `7622b29` gave the same along/lateral/step numbers. |
| 5 | Suite 75 / 3,459 / 0 / exit 0 / SUITE PASSED; components 44/0, 43/0, 8/0, 128/0, 126/126, 94/0, 21/0, 4/0, 14/0, 10/0, 6/0 | **Proven** | Clean-tree re-run (mine): 75 / 3,459 / 0 / exit 0 / SUITE PASSED, `tree=clean`, `7622b29`, 2026-12-16 01:28:19 UTC; `art_style` 44, `game_feel` 43, `bridge_cross` 8, `reachability` 128 PASS with `taken=126/126 failures=0`. The separate 347 logs match the rest: `347-after-views` 21/0 (22 threshold pieces, crest 7.15 m, beam 4.20 m, deck collider unchanged), `347-before-views` 19 checks / 3 expected failures, `347-after-perf2` 4/0, `347-qa_337_bridge` 14/0 (visible 1, hidden 0, 7 surfaces, along 13.12 m, across 4.76 m, height 6.09 m), `347-qa_334_places` 10/0 (`StaticGeometryBatch: PondBridgeRead 77 meshes -> 7 draw(s)`, chevrons 10 arms, `bridge_arch=52`), `347-qa_bridge_capture` 6/0 (span 11.91 m), `347-crouch` 94/0. Caveat recorded by 347 itself and confirmed: its own suite ran at `ca2a155` on a dirty tree (`tree=dirty`); my clean-tree re-run closes that. |
| 6 | `bridge_cross` walking: +7.0 → −6.0, 76 frames, y_min −1.61, lateral 0.03, step 0.10, cam jump 0.04, no fall | **Proven** | My clean suite run printed exactly that line. My own probe with real input: straight +7.00 → −6.07 (75 on-deck frames, y_min −1.63, lateral 0.03, max step 0.05, no fall, no stuck), reverse −6.00 → +6.04 (75 frames, y_min −1.62, lateral 0.03, step 0.06), off-centre walks at −1.25 m and +1.25 m both cross to −6.07 with lateral 0.03 and no fall. No free ride: the deck is static, the threshold slab has no collider, `y_max` stays −1.26 (the crown). |
| 7 | Perf pair (Low, 1080p, warm): 51.0/52.4 at host 17%/17% vs 55.9/55.2 at 39%/27%; draws 308/155 unchanged; prims +~5.2k; "no measurable frame cost" | **Partly proven** | Raw logs confirm the fps and lines: `347-before-perf2` 51.0 / 52.4 (`cold=false imported_files=16846 shader=269`, draws 308 / 155, prims 754,459 / 604,107), `347-after-perf2` 55.9 / 55.2 (`imported_files=16828 shader=269`, draws 308 / 155, prims 759,699 / 609,275), second runs 49.7 / 52.1 and 55.2 / 56.1. Host load and memory figures are not in any log. **The conclusion "no measurable frame cost" does not hold under a matched re-run**: my interleaved before/after pair on the same host puts after about 2–3 fps lower at both stands (see §6). Draws unchanged and prims +5,240 are confirmed. |
| 8 | Licence rows for every new asset in `godot/ASSET_CREDITS.md` and `docs/licence-audit.md` | **Proven** (one wording error) | Both rows exist: `godot/ASSET_CREDITS.md` 363–383 "Project-generated bridge crossing pass (piece 347)" with GLB hash, builder hash, covered parts, author, MIT and licence link; `docs/licence-audit.md` line 87 matching row. Both hashes match the files. No other binary or third-party file was added in `ca2a155..7622b29` (only the GLB; runtime pieces use existing project materials). Wording error: `godot/ASSET_CREDITS.md:373` repeats "the dark arch ring" (§8 finding 2). |

## 4. Stills I opened and what they show

I opened all five after stills at 1280×720, the packed `170-09` after still, and
the before stills for comparison (downscaled copies in temp; project files not
touched).

- **`347-near-bank` (after)** — the child stands on the path facing the bridge.
  Two tall brown timber posts with warm glowing orbs stand either side of the
  way; a sagging rope carries seven red/cream/amber cloth flags across the path
  at about head height; a pale stone slab lies flat across the ground before the
  deck. Behind it are the deck chevrons, open pale rails and the far gate with
  banner and flags. The foreground is still busy: a bright pickup orb and vine
  leaves at left, the tan creature bottom right, and the old 334 entry posts with
  their own lanterns stand only ~0.1 m beside the new posts, so there are two
  pairs of tall lit posts. Before: a pale wedge behind side posts, no cross rope
  or slab. **Reads as a framed mouth — yes**, with clutter.
- **`347-mid-span` (after)** — standing on the crown looking at the far gate.
  Open balustrade: dark low curb, pale top rail, pale balusters, with cyan pond
  water visible through the gaps on both sides; two black hanging lanterns on
  the inner timber handrail; pale deck with red chevron. Far gate: pale posts
  with lamps, amber banner with cream band, two large flags (amber/red) with two
  long streamers (red/amber), a warm orb with halo ring and finial above the
  banner, clear of the story vines that still cover the lower gate. Before:
  solid pale parapets hid the water. **Water under the crossing reads — yes.
  Height does not**: the pond sits just under the deck.
- **`347-looking-back` (after)** — standing on the crown looking to the near bank:
  open rails with water visible on both sides, deck chevrons, the near-bank flag
  line at the far end of the deck and the market canopy/stalls beyond. Reads as a
  place to come from rather than a corridor; the market is busy with props and
  lights. Before: solid parapets hid the water and the near bank. **Supported.**
- **`347-far-gate` (after)** — the camera stands under the gate: the underside of
  the orange banner and cream band fill the top of the frame, pale gate posts
  edge left and right, the big glowing arch lantern is large in the centre, and
  the bridge deck with a red chevron runs away to the near bank. **No crest, no
  flags, no orb are in the frame.** This still does not show the gate as a
  landmark; the record admits this and points to mid-span. **Supported by
  mid-span, not by its own stand.**
- **`347-side` (after)** — a free camera 2.2 m above the near-bank ground: the
  stone bridge from outside over cyan water, with open balustrade (curb,
  balusters, top rail), four corner lantern posts with orbs, stone plinth, timber
  handrail, ramp and dark curb. The far gate banner, flags, crest orb with halo
  and the golden lantern tower stand behind it. **The arch ring and keystone are
  not visible from this height** — the deck side hides the underside; only the
  pale side and ramp show. Before: a solid parapet wall over the same water.
  "The arch reads from outside" is **not** supported by this still; the open
  rails and water read.
- **Packed `170-09` (after, 1920×1050, viewed downscaled)** — the child on the
  deck facing the far gate: open rails with water visible both sides, taller pale
  gate posts with lamps, amber banner, large amber/red flags and long streamers,
  crest orb with halo above the banner; vines and a bright pickup orb in front of
  the lower gate. Before packed `170-09`: solid parapets, smaller flags above the
  banner. The play view agrees with the 1280 mid-span.

**The three read claims:**

1. **The approach reads as a framed mouth — supported** (near-bank and packed
   stills: lit posts either side, flag line across, slab on the ground, bridge and
   far gate inside the frame). Caveats: clutter from the pickup orb/vine and the
   two pairs of tall posts.
2. **The crossing reads as height with water under it — partly supported.**
   Water under and beside the deck reads clearly in mid-span, looking-back, side
   and packed stills. "Height" does not read: the bridge is low over the pond
   (the record itself says the deck is about 0.36 m above the water).
3. **The far gate pays off from mid-span — supported.** The tall banner, big
   flags, streamers, crest orb and halo read above the foreground vines from the
   crown (mid-span, looking-back, packed). The dedicated `347-far-gate` stand
   sits under the banner and shows the underside, not the gate.

## 5. Walk, collider and step findings

- `bridge_cross` in my clean suite run: `along_start=7.0 along_end=-6.0
  frames_on=76 y_min=-1.61 y_max=-1.26 lateral=0.03 step=0.10 cam_jump=0.04
  fell=false`, 8 checks, 0 failures.
- My own probe (17 checks, 0 failures) with real `forward` input:

| Walk | Start along (across) | End along | On-deck frames | y_min | lateral | max step/frame | fell | stuck |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| straight | +7.00 (0.00) | −6.07 | 75 | −1.63 | 0.03 | 0.05 | false | 0 |
| reverse | −6.00 (0.00) | +6.04 | 75 | −1.62 | 0.03 | 0.06 | false | 0 |
| off-centre | +7.00 (−1.25) | −6.07 | 75 | −1.63 | 0.03 | 0.05 | false | 0 |
| off-centre | +7.00 (+1.25) | −6.07 | 75 | −1.62 | 0.03 | 0.05 | false | 0 |
| post line | +7.60 (+2.45) | +6.19 | 0 | −1.16 | 0.00 | 0.01 | false | 0 |

- **Deck step cannot trip the walk**: `bridge_cross` reports a 0.10 m deck step,
  the highest single-frame height change across near→far, far→near and both
  off-centre walks is 0.06 m, and no walk stalls. The threshold slab is
  0.08 m thick visual dressing with no collider (probe: ground at the slab
  −1.36, slab top −1.28, no collision shape under `BridgeThreshold347`); the
  child walks at ground level over it.
- **Near-bank posts are outside the walk corridor and carry no collider**:
  across ±2.45 m, base radius 0.18 m → inner edge 2.27 m > 2.15 m corridor; the
  threshold node holds 22 `MeshInstance3D` pieces and 0 `CollisionObject3D`;
  `PondBridgeRead` holds 0 `CollisionObject3D`; the nearest collision bodies
  around the bridge are `PondBridgeDeck` (deck plus its two ramp shapes), pond
  rim cylinders, rocks and unrelated props. A child walking straight along the
  post line passed the post spot at `along 6.95` without stopping.
- **Mesh batching**: `PondBridgeRead` holds 84 `MeshInstance3D` nodes at runtime:
  77 source meshes plus the 7 `StaticBatch0..6` draw meshes (the before tree:
  51 source + 7 batches = 58). The `qa_334_places` log prints
  `StaticGeometryBatch: PondBridgeRead 77 meshes -> 7 draw(s)`. The record's
  "77 meshes into 7 draws (was 51 into 7)" is accurate.
- No new light, shader or fog/exposure change in the diff; `_process` is not
  changed by 347.

## 6. Performance verdict

**347's own pair is not load-matched.** Raw logs:

| Log | fps near / mid | cache | draws near / mid | prims near / mid |
| --- | --- | --- | --- | --- |
| `347-before-perf2` | 51.0 / 52.4 | `cold=false imported_files=16846 shader=269` | 308 / 155 | 754,459 / 604,107 |
| `347-after-perf2` | 55.9 / 55.2 | `cold=false imported_files=16828 shader=269` | 308 / 155 | 759,699 / 609,275 |
| `347-before-perf` | 49.7 / 52.1 | `cold=false imported_files=16810 shader=269` | 308 / 155 | 754,459 / 604,107 |
| `347-after-perf` | 55.2 / 56.1 | `cold=false imported_files=16810 shader=269` | 308 / 155 | 759,699 / 609,275 |

The host-load figures in the record (17%/17% vs 39%/27%) and the memory figures
are not in any log file. A pair where the after run had higher load and higher
fps cannot rule out a cost, but it cannot prove zero either.

**Matched interleaved re-run (mine, 16 December 2026).** Before = extracted
`ca2a155`, after = clean `7622b29`; same probe, same engine, Low, 1920×1080
window / 1152×648 viewport, vsync off, warm cache, order before → after → after
→ before; host CPU sampled three times before and after each run and written to
the log. `over22=0` in every stand of every run.

| Run | Tree | Host CPU before→after | near-bank fps | mid-span fps | ms_max near / mid |
| --- | --- | --- | ---: | ---: | ---: |
| before-1 | `ca2a155` | 14% → 21% | 57.8 | 57.7 | 19.80 / 19.80 |
| after-1 | `7622b29` | 18% → 28% | 54.2 | 53.0 | 21.98 / 21.21 |
| after-2 | `7622b29` | 32% → 24% | 55.1 | 54.0 | 20.71 / 21.17 |
| before-2 | `ca2a155` | 25% → 22% | 55.2 | 55.2 | 20.49 / 20.61 |

- Before: near 56.5 fps mean (57.8, 55.2), mid 56.45 (57.7, 55.2). After: near
  54.65 (54.2, 55.1), mid 53.5 (53.0, 54.0). The after tree is about **2–3 fps
  lower** at both stands (about 3–5%), and every after run is below its paired
  before run.
- Every run stays above the 45 fps floor (worst mean ms 18.85) and `over22=0`.
- Draw calls are unchanged at 308 / 155; primitives rise by 5,240 at both stands
  (near 754,459 → 759,699; mid 604,107 → 609,275). The GLB grows from 9,056 to
  12,568 triangles (+3,512).
- Cache lines: after `cold=false imported_files=16882 shader=269`; before (my
  extracted copy) `imported_files=2098 shader=269`, `cold=false`; shader cache
  count is the same 269 in both.

**Verdict:** the recorded fps numbers and draw/prims lines are real, but the
claim "no measurable frame cost" is **not supported**. A matched re-run shows a
small cost of about 2–3 fps (3–5%) at both stands, still comfortably above the
45 fps floor. The record's §4 is annotated with this correction; the claim itself
needs to be dropped from the next checkpoint.

**Pre-existing script error found in the perf logs (not caused by 347):** every
windowed perf run, before and after, ends with 12 `SCRIPT ERROR: Invalid call.
Nonexistent function 'surface_get_format' in base 'CylinderMesh'.` at
`res://world/qa_draw_groups.gd:79` (`_variant_key`), called from
`variant_report` line 66 and `meadow.gd:751 _warm_hidden_views`. The same error
is in `godot/build/qa/346-suite/finds.log`. The perf probe still reports 4/0 and
exit 0, because `qa.ps1` only checks `ERROR` lines for `close_clean`. See §8.

## 7. Licence verdict

- `godot/ASSET_CREDITS.md` lines 363–383 add "Project-generated bridge crossing
  pass (piece 347)": GLB path, Blender 4.5.3, 7 surfaces, 12,568 triangles,
  774,376 bytes, SHA-256 `bf61d35e…` (matches), builder SHA-256 `2ef2cf84…`
  (matches), covered parts, runtime dressing in `meadow_world.gd::_bridge_read`,
  author Starlight Hollow project (kidseib2), MIT with licence link.
- `docs/licence-audit.md` line 87 adds the matching table row with the same
  covered parts, licence "project-owned, MIT", status "fine" and source files.
- Every new asset has a row: the only binary changed is
  `meadow-pond-bridge.glb` (rebuilt project work, credited); all new runtime
  pieces are project `Scenery` primitives and existing materials in project code.
  No third-party mesh, texture, font, audio or image was added.
- Error in the row: `godot/ASSET_CREDITS.md:373` says "the dark arch ring". The
  voussoirs keep `BridgeStone`; only the keystone became `BridgeStoneLight`.
  Fix the wording (this audit does not edit `godot/` files).

## 8. Findings (not fixed here)

1. **Perf conclusion overstated.** `docs/qa/347-bridge.md` §4 ("no measurable
   frame cost"; lines 163–166 as written, now annotated). A matched re-run shows
   after ~2–3 fps slower at both stands. Fix: record the small cost and keep the
   45 fps floor statement; or trim the added primitives (5,240) and re-measure.
   Any future claimed-matched perf pair should write host load into the log.
2. **"Dark arch ring" is wrong.** `tools/blender/build_pond_bridge.py` lines
   217–224: voussoirs keep `stone`; keystone is `stone_light`. Same wording in
   `docs/qa/347-bridge.md` line 19 (corrected here) and
   `godot/ASSET_CREDITS.md:373` and `docs/licence-audit.md:87` ("dark arch/soffit") —
   neither `godot/` file is edited here; reword both to "light keystone over the
   existing stone arch ring".
3. **Side still camera described wrongly** in `docs/qa/347-bridge.md` line 64:
   `347-side` is a free camera at 2.2 m above near-bank ground, not the child's
   third-person camera. Corrected in the 347 record.
4. **Orb/beam height reference point** (`docs/qa/347-bridge.md` line 49): probe
   values 7.15 m and 4.20 m are measured from `height_at(arch_point())`, whose
   ground point is 0.4 m beyond the gate line; the code places the orb 7.20 m and
   the beam 4.25 m above the gate-line ground. Corrected in the 347 record.
5. **`347-far-gate` stand does not frame the gate** (`godot/tools/qa/qa_347_bridge_views.gd`
   line 8 comment and line 100 `_play_shot`): the child is placed at the far ramp foot and the camera sits
   under the banner, so the crest is out of frame. The record admits this. Fix
   for a later pass: move that stand back up the path (a few metres beyond the
   arch) and aim at the crest so a still shows the gate as a destination.
6. **Near-bank double posts.** `godot/world/meadow_world.gd` lines 1738–1755
   (334 entry posts, 2.72 m tall, along 7.05, across ±2.55) still stand beside
   the new 347 threshold posts (along 6.95, across ±2.45, 3.30 m tall). The
   near-bank still shows two pairs of tall lit posts 0.1 m apart. Fix: remove or
   lower the old 334 pair, or move the new pair clear of it.
7. **Pre-existing QA script error** at `godot/world/qa_draw_groups.gd:79`:
   `_variant_key` calls `item.mesh.surface_get_format(0)` on primitive meshes
   (`CylinderMesh`, `BoxMesh` etc.) during `meadow.gd:751 _warm_hidden_views`;
   12 `SCRIPT ERROR` lines in every windowed perf run, before and after, and in
   346 logs. Fix: guard for `ArrayMesh` (or skip non-`ArrayMesh` primitives) in
   `_variant_key`. Not a 347 regression, but it pollutes every windowed QA log.
8. **Pre-existing stale comment** at `godot/world/meadow_world.gd:1529`: it says
   "only the two posts collide, at 2.20 m either side of the line". My probe of
   collision bodies beside the bridge found no gate-post collider (only
   `PondBridgeDeck` with its two ramp shapes, pond rim cylinders, rocks and
   unrelated props). Fix: correct the comment or add the collider it describes;
   not changed by 347.

## 9. What I could not prove

- A child's or any human's read of the bridge. Every still judgement is an adult
  looking at opened images.
- That the GLB rebuilds byte-identically from the builder: I did not run Blender;
  I verified the committed GLB's counts, materials and hashes and read the
  builder diff.
- Packed-build behaviour: I did not export or seal; the packed `170-09` still was
  opened from the 347 artifact, not regenerated by me.
- The separate probes `qa_340_crouch`, `qa_347_bridge_views`, `qa_337_bridge`,
  `qa_334_places`, `qa_bridge_capture` were read from their 347 logs, not re-run
  by me on the clean tree (I re-ran the full suite and `qa_347_bridge_perf`).
- No audio, controller/touch/Ally or plain double-click check; none of those
  paths changed in the diff.
- "No new per-frame allocation": verified only by diff (no `_process`, light,
  shader, fog or exposure change), not by a profiler.
- Floating or intersecting pieces outside the six stills: not checked from other
  angles. The arch ring and keystone are not visible in any of the six stills, so
  their look is unverified visually.
- The 347 host-load and memory figures: not in any log, so unverifiable.
- Legal review: the licence verdict is a document and hash check, not legal
  advice.
- No independent audit of 347 exists other than this one; no audit of 348.

## 10. Record changes and commit

- Added `docs/qa/348-audit.md` (this file).
- Corrected `docs/qa/347-bridge.md`: balusters described as eight-sided; keystone
  vs arch-ring material; orb-height reference point; `347-side` camera
  description; clean-tree suite note; §4 perf correction note.
- No game, art, tool, test, bar, version, export or seal file was changed.
