# 363 — Independent audit of piece 362 (Words zone look pass)

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `c7d6e0e` (clean), version `godot-alpha.11.67`.  
Audited commits: `6c0d2aa` (Words art), `88c109e` (probes), `005d591`
(record + checkpoints), `c7d6e0e` (clean-suite note).  
Audited record: `docs/qa/362-words-look.md`.  
No art was added, removed or moved, no prop, pickup, find, trail, portal or
collider was moved, no ceiling, fog, exposure or pin changed, no version bump,
export or seal. All numbers below are from this audit's own runs; 362's numbers
are quoted only as claims to test.

**Method.** Old tree = clean extract of `72a8633` (`git archive 72a8633 godot`
into a temp folder, its own `--headless --import`, 2,120 imported files); new
tree = committed `c7d6e0e` (17,618 imported files in the workspace cache;
`user_shader_cache_files=279` both). Own probes added under `godot/tools/qa/`:
`qa_363_dump.gd` (static state dump of Words, Grove and every zone, diffed line
for line) and `qa_363_frame.gd` (arch AABB, actual crest unproject, triangle
counts, pole distances, 24 unfiltered sphere probes). The 362 probes ran
unchanged. Host: ASUS ROG Ally RC71L, AMD Radeon Graphics, 1920×1080 panel,
120 Hz, AC connected. Logs under ignored `godot/build/qa/363-*`,
`C:/Users/error/AppData/Local/Temp/363-audit/` and `/tmp/363-old`.

## Verdicts

| # | Claim | Verdict |
| --- | --- | --- |
| 1 | Blender arch, placement, size, shadows, credits | **PASS WITH CORRECTION** — GLB SHA-256, 272,000 B, 3,152 tris, 1 surface, one vertex-colour layer, builder SHA-256, placement (0, ground, 14), scale 0.80, foot 0.000 m, `cast_shadow` off, no collider/script and untouched stage all verified. Measured size is **8.36 m wide × 8.60 m tall** (not 8.66 m; 8.66 is the nominal `CREST_TOP` 10.82 × 0.8). Credits and the runtime comment say **8.28 m wide** — wrong; credits corrected here. Real crest top sits at y = 12.9 px in the 1152×648 arrival canvas (nominal top y = 11.0 px), inside the frustum. A rebuild from the builder reproduces every vertex attribute but not the index order, so the GLB byte hash is not reproducible (`1b7c50fe…` vs tracked `7e3329a2…`). |
| 2 | Words-only bunting family | **PASS WITH NOTE** — 6 poles, 75 rope segments, 68 prism flags, 6 gold knobs in four MultiMeshes, no collider, light, script or ZapTarget; poles clear of the worn way (`|x|` ≥ 4.4 m); nearest to any station/puzzle/friend/find/portal **2.385 m** (`secret:words-paper-boat`); **24** sphere probes (radius 0.38 m at 0.5/1.0/1.7/2.6 m) against all colliders with no name filter = **0 hits**. The check probe's PASS text says "16 probes" (its loop runs 24); the record's "24 probes" is correct. |
| 3 | Duplicated kerb removed, nothing else moved | **PASS** — old `WordsDressKerb` 30 + `WordsTrailKerb` 175 `BoxMesh` nodes are gone; new `WordsDressPebbles` 30 + `WordsTrailPebbles` 175 `SphereMesh 10×5` with per-instance colours sit on the **identical origins** (origin hashes `f4e1bd63…` and `2b9c9bf0…` match old/new) and the same RNG draw order; all 18 unchanged WordsDress children are byte-identical old/new; Words keeps 39 direct children; colliders 154 both, same shapes and XZ, only idle-bob Y phase differs; pickups, definitions, story, find (18, 22), Grove and all other zones unchanged. |
| 4 | Look measured and stills opened | **PASS WITH CORRECTION** — own fresh old/new stills reproduce mean/structure/near to 3 decimals and colours within ±1–2 (the still is animated, not deterministic); own structure deltas ≤ 0.004, colours +15/+24/−2/−3/+1 on the five stands; stills opened: arch, bunting and pebbles read from the walking line, arch scale looks right from arrival. The far-stand record wording overstates the back crest: the Sunbeam Meadow sign covers most of it (only ray tips peek above), corrected. No ceiling/fog/exposure pin changed. |
| 5 | Paired cost | **PASS WITH NOTE** — 362's logs match its record, and its 12 runs are **not** the 361 60.5 Hz cap. Own paired 6+6: N−C arrival **+0.820 ms** [95% CI −0.831, +2.471], floor 2.242; arch **+0.492 ms** [−1.690, +2.674], floor 2.963; 5/6 pairs slower on both stands, 0 retries, 45 fps floor held in all 12. Host variance is huge (old 53.2–83.5 fps, new 59.1–64.1 fps), so the magnitude is not resolvable at 80% power; the sign matches 362. +5 draws / +31,392 prims is accounted to the triangle: arch 3,152 + bunting 6,100 + pebble net 22,140. |
| 6 | Checks, suite numbers, credits | **PASS WITH NOTE** — own runs: check 60/0, views 11/0, look 4/0, cycle 6/0; all four probes end `_complete()`. Own clean-tree suite on `c7d6e0e`: **tree=clean, 76 entries, 3,461 PASS, 0 `^FAIL`, exit 0, SUITE PASSED**; sub-gates match. Numbers in the 362 record match its logs and mine (apart from the corrections above). Credits/licence rows are complete; credits numbers corrected here. |

---

## 1. The arch

**File, builder and rebuild.** `godot/assets/models/words-storysong-arch.glb`:
272,000 bytes, SHA-256
`7e3329a2dadda3f567613a6bf086814cc2c31ac1e3260f250fa8f2e17f77182b`; builder
`tools/blender/build_words_theatre.py` SHA-256
`d843a78e036bba30520f17d1eeafaaca5a790999900bbe5c6c0b45d8d051fcd9`; both match
the record and credits. GLB JSON: 1 node, 1 mesh, 1 primitive, 1 material, 1
surface, 6,294 vertices, 9,456 indices = **3,152 triangles**, attributes
POSITION/NORMAL/TEXCOORD_0/COLOR_0, raw bounds 10.450 × 10.744 × 3.200 m, top
10.744355 m. Ran the builder with `.toolchain/blender-4.5.3-windows-x64` into a
temp folder: exit 0, `TRIANGLES 3152`, `SURFACES 1`, `COLORS 1`, 272,000 bytes,
identical JSON; POSITION, NORMAL, TEXCOORD_0 and COLOR_0 accessors are
numerically identical; **indices differ** (1,226 of 9,456 values, max 173), so
the rebuilt GLB SHA-256 is `1b7c50fea3931325a585ac869e95368e5cb0f21c0c2747d6317e68f064c3d877`,
not the tracked hash. The builder is geometrically reproducible, not
byte-reproducible (Blender `join`/export index order). Not a content defect.

**Placement and size (own `qa_363_frame.gd`).** `_add_words_read_362` adds the
arch at `(0, base, 14)` with `base = _ground_at(0, 14)`, scale `(0.8, 0.8, 0.8)`,
one shared vertex-colour material, `cast_shadow` off on its mesh. Runtime AABB
`(-4.18, -0.030312, 12.84)..(4.18, 8.565173, 15.4)` = **8.36 m wide × 8.5955 m
tall × 2.56 m deep**; foot from the stage base **0.0000 m**. So 362's "8.36 m
wide" is right, "8.66 m tall" is the nominal `CREST_TOP 10.82 × 0.8`; the real
crest top is 8.60 m. `ASSET_CREDITS.md` says "8.28 m wide, 8.66 m tall" and the
runtime comment says "spans 8.28 m" — both wrong on width; credits corrected in
this audit, the runtime comment is noted here (code left untouched).

**Frame.** Own check run: cam `(1, 3, 34)`, canvas 1152×648, nominal top
unprojects to `(663.0, 11.0)`; the real GLB top unprojects to **`(662.9, 12.9)`**,
inside the camera frustum in both cases. Margin at 1280×720 is about 14 px. That
is a thin top margin (about 1.8% of frame height): any upward camera pitch or
aspect change above arrival would crop the crest, as it already does at the
closer gate stand `(0, 21)`.

**Untouched:** stage `(0, 14)`, 11 stage meshes, `StagePennant`, four stage
collision bodies, ray target and wonder line unchanged in the own dump
(`StagePostL/R` at ±2.903, 0.340×3.500×0.340 colliders identical); the arch adds
no collider, ZapTarget, light or script.

## 2. Bunting

Own `WORDS_READ_362 arch=true poles=6 ropes=75 flags=68 pebbles=205` (same as
362). Frame probe: `WordsBuntingPoles` 6 × 96 tris, `WordsBuntingKnobs` 6 × 80,
`WordsBuntingRopes` 75 × 60, `WordsBuntingFlags` 68 × 8 (PrismMesh, per-instance
colours), each one `MultiMeshInstance3D`, no child scripts; knobs use an emissive
gold material. The check probe finds 0 colliders, 0 ZapTargets, 0 lights on all
7 new nodes and `cast_shadow` off on all 7 geometry nodes.

Poles `(±4.4, 23)`, `(±7.6, 27.4/27.6)`, `(±6.2, 16.6)` all stand with `|x|` ≥ 3.0
between z 8 and 35. Own nearest distances to every definition point: 2.385 m
(`secret:words-paper-boat`, pole (7.6, 27.6)), 2.900 m (`words-mask`), 3.770 m
(`words-gate-pebble`). Own unfiltered `intersect_shape` of a 0.38 m sphere at
24 positions (6 poles × heights 0.5, 1.0, 1.7, 2.6 m, collision mask 1): **0
hits**. The 362 check's PASS line prints "(hits 0, 16 probes)" although its loop
runs 24; the record correctly says 24.

## 3. Removed kerb, pebbles and nothing else moved

Own dump, old `72a8633` vs new `c7d6e0e`:

- `WordsDressKerb` (30, `BoxMesh`, no colours) and `WordsTrailKerb` (175,
  `BoxMesh`) are gone; `WordsDressPebbles` (30, `SphereMesh` 10×5, colours) and
  `WordsTrailPebbles` (175, same) exist. **Origin hashes are identical**:
  `f4e1bd63ee8d9bc8` (30 dress stones) and `2b9c9bf0c3678ca1` (175 trail stones)
  on both trees, so every pebble sits where its cube sat; the full-transform
  hash differs only because the basis changed from cube size to flattened sphere
  scale. The 18 other WordsDress children (`bushes`, `boulders`, `straw`, …) have
  identical full lines old/new, so every later RNG draw in both dress builders is
  unchanged.
- Island: 39 direct children on both trees; only `WordsDress` differs
  (60→66 nodes, 16→20 MultiMeshes). Landmark hash text differs only because the
  wind pennant is animated; position, 54 nodes, 11 stage meshes, target and
  wonder line are equal. Definitions (6 stations, 5 puzzles, 5 finds, 3
  friends, 1 portal), story hash, `wonder` and 40 pickup bases are identical.
  Find node at `(18.000, 0.001, 22.000)` and its body at `(17.807, 0.001,
  22.504)` are identical.
- Colliders: 154 both. Shape, X and Z are identical for all 154. Only Y differs,
  for 40 `FunPickup*` colliders and 23 other idle-bobbing bodies (`LooseStone*`,
  `Friend0/1/2`, `words-page-*`, `BonkBuddy`, one prop at (1.76, 27.1)); those
  differences are 0.02–0.13 m vertical bob phase, not movement. One `WordsDress`
  subtree is the only changed node in Words.
- Other zones and Grove: `git diff 72a8633..c7d6e0e` changes only `island_runtime.gd`
  Words functions (`_add_words_dress`, `_add_words_trails`, new
  `_add_words_read_362`, called only inside `if id == "words"`). Own dump: Grove
  scenery 52 children, `rng_state=3496584422768266163`, layer hash
  `466a82e9ac4006ff` and 40 pickup-base hash both identical; all other zones have
  the same child count, the same scenery `rng_state` and the same pickup hash.
  (Subtree text hashes of animated scenes differ between runs, as they contain
  wind/pickup motion and auto-generated node IDs; auto-ID names shift after
  Words gains 6 nodes, so the other-zone child-hash test in the first dump was
  not usable and was rerun with auto IDs normalised — see §7.)
- Own check run: 60/0 in 14 s, `WORDS_READ_362` counts, real W input walks
  z 30.00 → 24.90 (5.1 m) through the gate, docked forward walk unchanged.

## 4. Look measure and opened stills

Own fresh runs of `qa_362_words_views.gd` (old and new) and `qa_362_words_look.gd`
(old and new), same control files, 1280×720:

| Stand (views) | Old own mean/str/col/near | New own mean/str/col/near | 362 record before → after |
| --- | --- | --- | --- |
| arrival | 0.412/0.176/101/0.301 | 0.401/0.172/116/0.301 | 0.412/0.176/102/0.301 → 0.401/0.172/117/0.301 |
| gate | 0.446/0.134/72/0.388 | 0.441/0.133/96/0.388 | 0.446/0.135/73/0.388 → 0.441/0.131/95/0.388 |
| far | 0.398/0.137/48/0.346 | 0.395/0.135/46/0.346 | 0.398/0.137/48/0.346 → 0.395/0.135/45/0.346 |
| east | 0.435/0.156/85/0.430 | 0.428/0.153/82/0.430 | 0.435/0.157/88/0.430 → 0.427/0.152/84/0.430 |
| west | 0.454/0.142/98/0.373 | 0.447/0.140/99/0.373 | 0.454/0.142/96/0.373 → 0.447/0.140/98/0.373 |

| Stand (look) | Old own | New own | 362 record before → after |
| --- | --- | --- | --- |
| A-arrival | 0.351/0.169/88/0.314 | 0.345/0.165/95/0.292 | 0.351/0.170/90/0.314 → 0.345/0.164/94/0.292 |
| B-flank | 0.393/0.207/87/0.284 | 0.382/0.206/89/0.244 | 0.392/0.207/87/0.284 → 0.382/0.206/90/0.244 |
| C-stones | 0.447/0.227/103/0.370 | 0.441/0.226/110/0.351 | 0.445/0.226/101/0.370 → 0.442/0.226/112/0.351 |

Mean, structure and near reproduce within 0.001–0.002; colours differ by ±1–3
between processes because grass/leaves/pennant animate between captures (own
old arrival colours 101 vs 362's 102; gate 72 vs 73). The direction and
magnitude of the look change is confirmed: structure flat (own largest
|Δstructure| 0.004, record ±0.007 on 7 of 8 stands), colours up where the new art
is in frame (+15 arrival, +24 gate, +7 C-stones on own run), down slightly at
far/east where the pale cube scatter left. Renderer counts match the record
exactly at arrival/gate/far/east (575/884,429; 490/860,763; 531/869,028;
535/867,011), west 512/860,796 vs 511/860,396 (one 400-prim prop culling at a
frame boundary); old own counts match 362 at arrival/gate/far/east (570/853,037;
485/832,611; 526/837,636; 530/835,619) and west 507/829,404 vs 506/829,004.

**Opened stills (own, before and after).** Own frozen stills from the runs
(`/tmp/363-audit/views-old`, `godot/build/qa/363-audit/views-new`) were
downscaled and opened: arrival old and new, gate old and new, east, west, far.

- **Arrival:** the theatre arch stands on the centre line behind the existing
  wooden gate, crest near the top of frame: gold sun with twelve rays and cream
  crescent, twin coral towers with teal stepped roofs and gold pole pennants,
  coral beam, scalloped cream/coral valance, teal hanging banners with gold
  diamonds. Bunting strings run from the arch towers out to six poles across
  the sky, flags clearly visible. Round pastel pebbles (coral/cream/teal/mauve)
  line both trail edges where pale cubes sat before. The arch reads as one
  clear landmark; scale looks right (about two-thirds of the frame width at the
  horizon, neither toy nor wall).
- **Gate:** the theatre face fills the frame with valance, banners, stage inside
  the opening and bunting across the top and sides; the crest is cropped by the
  top edge at this closer stand. No visible clipping through the gate posts.
- **Far:** looking back south, the Sunbeam Meadow sign sits in front of the
  arch's back; roof steps and tower tops, bunting line and pebbles read, but
  **the sign hides most of the back crest — only the tips of the rays peek above
  it**. The record's "shows its sun crest above the Sunbeam Meadow sign" is
  overstated and corrected.
- **East / west:** from the flanks the arch reads as a tall coral tower group
  with teal step roofs, crest silhouette, bunting strings and pebbles; the back
  of the arch is a darker block but clearly the theatre, distinct from trees and
  glade. No clipping.
- **What could be worse:** the existing gate's top beam crosses the lower part
  of the arch face at arrival; it already crossed the stage before, and the
  crest/valance/banners stay clear above it, so the wonder line and story stage
  are still visible. No collider or collision change, so no new blocking; the
  walk check passes. Flicker/aliasing of the thin rope/flag geometry was not
  measured (single frames cannot show it); no alpha/blend materials are used.
- **Pins:** `git diff 72a8633..c7d6e0e` touches no `render_style.gd`,
  `art_style_smoke.gd`, environment or ceiling file; suite `art_style` 44/0.

## 5. Cost and host state

**362's own logs verified.** All six old and six new 362 cycle logs exist;
analyzer output reproduces the record (arrival old 62.05 fps / 16.122 ms, new
60.70 / 16.475, +0.353 ms [−0.037, +0.744], floor 0.530, 5/6; arch old 62.38 /
16.032, new 61.52 / 16.263, +0.232 [−0.229, +0.692], floor 0.625, 5/6; 0
retries, 24 valid samples; host CPU 15–41%, memory 347–349 MB; cache old 2,120 /
new 17,552, shader 279; arrival/suite numbers match). The early single runs in
`362-cycle-test` (76.6 / 73.6 fps) and `362-cycle-test2` (62.0 / 64.9 fps) also
exist as the record says.

**Was 362 in the Radeon Chill 60/60 cap?** **No.** The 361 capped signature is
60.54–60.57 fps / 16.509–16.518 ms with a tight peak (p95 16.95–17.07 ms, max
17.14–17.78 ms, `over22 = 0`, histogram 144/180 in 16.0–16.8 ms). 362's 24
samples read 58.9–64.1 fps, p95 17.5–19.9 ms, max 23.2–28.4 ms, `over22` 1–3,
and 0 retries. That is an ordinary heavy-frame profile around 60–64 fps, not the
flat limiter. Own `qa_361_vsync_diag.gd` at 18:50 UTC (just before the own
cycle) read **109.77 fps default, 109.91 off, 112.08 reassert, 123.84 borderless
fullscreen, 126.16 exclusive** — the host is uncapped now. The 75 fps aim cannot
be judged in the 60.5 Hz cap (every mode pinned to 60.5) **or** in a ~60 fps
host/render state (362's session); it can only be judged in a session where the
tree itself clears 75, as one own old-tree run did.

**Own paired rerun** (same probe file copied into the clean old extract, same
order old-1, new-1, new-2, old-2, old-3, new-3, new-4, old-4, old-5, new-5,
new-6, old-6; Low 1080p, 150 frames/sample, warm cache, `cold=false
imported_files=2120` old / `17618` new, `user_shader_cache_files=279` both,
vsync=0, max_fps=0, focused=true, refresh=120 in every sample; host CPU 9–39%,
static memory 347–349 MB; **0 retries, all 12 runs valid**):

| Stand | Tree | fps mean (range) | ms mean (range) | p95 range ms | max max ms | draws / prims |
| --- | --- | --- | --- | --- | --- | --- |
| arrival (0, 32) | old | 65.92 (56.5–83.5) | 15.383 (11.98–17.71) | 14.76–21.22 | 25.49 | 570–571 / 858,007–858,411 |
| arrival (0, 32) | new | 61.77 (59.5–63.3) | 16.203 (15.79–16.82) | 17.97–19.83 | 24.69 | 576 / 889,803 |
| arch (0, 21) | old | 65.37 (53.2–81.6) | 15.538 (12.25–18.79) | 15.20–21.19 | 25.80 | 464–465 / 829,815–830,215 |
| arch (0, 21) | new | 62.45 (59.1–64.1) | 16.030 (15.60–16.92) | 17.64–19.86 | 27.13 | 469–470 / 857,967–858,367 |

| Stand | Blocks new − old (ms) | Mean | SD | 95% CI (t₅) | 80% floor | New slower |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| arrival | +3.810, −0.890, +0.690, +0.510, +0.550, +0.250 | **+0.820** | 1.573 | [−0.831, +2.471] | 2.242 | 5/6 |
| arch | +3.350, −3.050, +0.870, +1.290, +0.250, +0.240 | **+0.492** | 2.079 | [−1.690, +2.674] | 2.963 | 5/6 |

**Reading the cost.** Own session: new stays 59.1–64.1 fps in every run while
old swings 53.2–83.5 fps (old-1 was the only run above the 75 aim: 83.5 / 81.6
fps; old-2 fell to 56.5 / 53.2 fps with the new tree faster in the same pair,
−0.890 / −3.050 ms). That host variance (the same old tree varying by 30 fps
within the session) makes the paired mean uncertain: both 95% intervals include
zero and both are below the 80% power floor, so the penalty is **not measurable
at 80% power in this session**, though 5/6 pairs are slower on both stands and
the mean is positive, the same sign as 362. 362's +0.353 / +0.232 ms came from
a session where the old tree sat ~62 fps throughout; own old tree sat ~65.9 fps
mean with 11.98–18.79 ms range. Both sessions agree that new is ~60–62 fps here.
45 fps floor (22.22 ms): held in all 12 own runs, lowest mean 59.1 fps (new
arch); `over22` = 1–5 frames per 150 (old 13/14, new 12/12 across 6 runs).
75 fps aim: `0/6` new runs on both stands in both sessions; `1/6` old own run
(83.5/81.6). Not met on the new tree in either session.

**What the cost is.** Own frame probe counts the exact triangles:
arch `WordsStoryArch` 3,152 (one mesh child); bunting poles 6×96 = 576, knobs
6×80 = 480, ropes 75×60 = 4,500, flags 68×8 = 544 (6,100 total); pebbles
30+175 = 205 × 120 = 24,600, versus old kerb 205 boxes × 12 = 2,460 (net
+22,140). Total added = 3,152 + 6,100 + 24,600 = 33,852 tris; net +31,392 =
33,852 − 2,460, **exactly the observed primitives delta** (858,411 → 889,803
arrival; 829,815 → 858,367 arch). Draws +5 = the arch (1) + four bunting
MultiMeshes; the two pebble MultiMeshes replace the two kerb MultiMeshes, net 0.
So the cost is fully explained by the new geometry (+5 draws, +31,392 tris);
there is no hidden material, script, light or per-frame job (all new nodes have
no script, `_add_words_read_362` builds once). At ~60 fps the new tree is 31 fps
above the 45 floor, so the floor is safe; the added art does lower the fast-state
frame rate (old 83.5 → new 63.3 fps in own pair 1, +3.81 ms) and makes the 75
aim less reachable, but the paired magnitude is not statistically resolved.

## 6. Checks, probes and suite

Own runs on committed `c7d6e0e` with the four 362 probes unchanged:
`qa_362_words_check` **60/0, 14 s** (own log reproduces `top_at=(663.0, 11.0)`,
nearest pole 2.39 m, walk 30.00 → 24.90, `WORDS_READ_362 arch=true poles=6
ropes=75 flags=68 pebbles=205`); `qa_362_words_views` **11/0, 21 s** (old and
new); `qa_362_words_look` **4/0, 22 s** (old and new); `qa_362_words_cycle`
**6/0, ~28 s** each of 12 runs. All four probes end `_scenario()` with
`_complete()`; none is a suite entry. None should be added to the suite: the
suite's list covers the headless regression gate (with a few windowed entries);
zone look/perf probes (`qa_356_cove_check`, `qa_360_look`, `qa_340_crouch`,
these four) run separately, are 20–30 s each windowed and the cycle needs an
old-tree extract and analyzer; the universal `_complete()` guard already fails
them loud when run directly. The suite's required list is not meant to include
zone look probes, and silently adding them would change the gate.

Own suite on clean committed `c7d6e0e` (second run, no audit probes in the
tree): `suite run 2026-12-16 18:49:32 UTC commit=c7d6e0e… tree=clean entries=76
pass-lines=3461 fail-lines=0 exit=0 verdict=SUITE PASSED`; recounted 76 logs,
3,461 `^PASS`, 0 `^FAIL`; only `guard_fixture.log` has a designed `SCRIPT
ERROR`; `third_person` 53/0, `reachability` 128/0 (`REACH327_SUMMARY
taken=126/126 failures=0`), `bridge_cross` 8/0, `ground_sites` 50/0,
`art_style` 44/0, `game_feel` 43/0, `version_stamp` 9/0, `guard_fixture` ok
(exit 1, 1 failure expected). (A first attempt logged `tree=dirty` because two
untracked audit probes existed at summary time; it was discarded and rerun
clean.)

362's own suite claim is backed by its log directory `godot/build/qa/362-words-room/`:
suite run 2026-12-16 18:03:15 UTC, commit `005d591`, `tree=clean`, 76/3,461/0,
exit 0, `SUITE PASSED`, same sub-gates. The only commits after `005d591` are
`docs/qa/362-words-look.md`, `MISSION_STATE.md` and `HANDOFF.md`, so that gate
ran on the same code as `c7d6e0e`.

**Credits / licence.** `godot/ASSET_CREDITS.md` "Project-generated Words read
pass (piece 362)" has source (project work, Blender 4.5.3, primitives only),
author (Starlight Hollow project, kidseib2), MIT licence with link, GLB and
builder SHA-256, byte/tri/surface counts, covered parts, no third-party
material. `docs/licence-audit.md` row 90 has item, author, licence, verdict
`fine`, and all references. One number is wrong and corrected in this audit:
"8.28 m wide, 8.66 m tall" → 8.36 m wide, 8.60 m tall (8.66 m nominal).

## 7. Other-zone child-name rerun

The first dump's whole-subtree hashes of animated scenes differed between runs
because wind/pickup children move and auto-generated node names (`@Node3D@NNNN`)
shift when Words gains 6 nodes; the dump was rerun with auto-generated names
normalised for the per-zone child list. See Addendum below for the result.

## Addendum — other-zone normalised check

`qa_363_dump.gd` rerun on old and new with auto IDs normalised (`@auto`):
**old and new `AUD363_OTHER` lines are identical (diff 0 lines)** for cove (41
children, rng −2905092805382076337, child_hash b7e2be46cafb197d), falls (51,
2702439616473644390, 524fdc0332b46660), grove (39, 3496584422768266163,
9e45fe60f47e625c, 40 pickups 05351789103b3adc), hollow (26,
7254021588329108805, 869c4c1955c92692), meadow (21, rng none,
f5d6fedf16c7961e, 40 pickups fa5dd4af3021c94e) and peaks (31,
1439757779517835236, 0b00f4e353b44b99): same child names (normalised), classes,
child counts, rng states and pickup hashes. No node moved or changed in any
other zone.

## Could not prove

- No child or human playtest, no audio listen, no controller/touch hardware.
- Look numbers come from stills with animated foliage; colours vary ±1–3
  between processes; structure/mean/near are stable to 0.002.
- Flicker/aliasing of thin bunting geometry was not measured; single frames
  cannot show it, and the arch/gate overlap is a composition judgement.
- Only Words, Grove and other-zone static state were dumped; no other zone was
  re-rendered in this audit.
- Cost: one host, one warm cache, a session with large old-tree variance
  (53.2–83.5 fps); paired CI includes zero; no GPU timer, no cold cache, no
  other preset; 75 fps aim not reached by the new tree in either session.
- Builder rebuild is not byte-identical (index order only); GLB hash is the
  tracked artifact's hash, not a reproducible hash.
- No export, packed build, seal or CI run. No version bump. Runtime code was
  not edited; the `8.28 m` code comment remains.

## What the next fix should do (if anything fails)

1. **Correct the written numbers** (done here): credits and record height/width
   and the far-stand crest wording; optionally fix the `spans 8.28 m` comment in
   `island_runtime.gd` next time that file is edited, and the check probe's
   `"16 probes"` text to use the counted 24 (or a variable) next time probes are
   touched.
2. **Cost/75 aim:** the new Words art is at ~60–62 fps here, above the 45 floor
   but below the 75 aim in both sessions. If the 75 aim matters, measure with a
   paired run whose old tree is stable above 75 (own old hit 83.5 fps in one
   run), or trim the +22,140 pebble triangles (e.g. lower-ring SphereMesh or
   fewer trail pebbles) and re-measure; do not read the 362 +0.35 ms as proof
   the art is free.
3. **No art revert needed:** own runs confirm the claims and nothing else moved.
