# 364 — Peaks zone look pass

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `0446cb8` (clean), version `godot-alpha.11.67`.  
Earlier records: `docs/qa/346-world-read.md` (rank: Grove, Cove, Words, Falls,
**Peaks**), `docs/qa/362-words-look.md`, `docs/qa/363-audit.md`,
`docs/qa/351-zone-read.md`.  
No version bump, export, seal, art-style ceiling, fog, exposure or pin moved.
No pickup, find, trail, portal, collider, story line, walk line or RNG draw
order changed. Positions, the tin bell cairn find at (-14, -14), reachability
and Grove/other-zone dumps are identical. `godot/tests/art_style_smoke.gd` was
not touched.

## Verdicts

| Item | Result |
| --- | --- |
| One aimable landmark from the walking line | **In.** `peaks-summit-crown.glb`: twin snow-capped slate mountain ranges framing the existing pattern spire at (0, ground, 14), scaled 0.90, measured 20.72 m wide × 10.76 m tall × 7.70 m deep, real top 10.236 m (the taller left peak; the right peak top is 9.960 m). From the 1152×648 arrival camera the actual highest mesh vertices unproject to (765.8, 178.3) right and (525.4, 194.4) left (365 correction: the first numbers (754.1, 172.9) and (541.2, 190.9) came from nominal constants that are not mesh vertices), both inside the frame with wide margin. |
| One Peaks-only prop/surface family | **In.** `PeaksStarCrystals`: 16 faceted five-crystal clusters (pink, lilac, ice-blue, cream) on snow/stone collars, one vertex-colour mesh (336 tris, 1.34 m wide × 1.84 m tall, top 1.77 m above origin) in one MultiMesh, placed from its own RNG seed `0x3641`; no collider, light, script, shadow or ZapTarget. |
| One duplicated signature removed | **Gone.** `PeaksDressKerb`: the 29 pale cream cube kerb instances (the shared edge-block family) are no longer built; the kerb RNG loop is kept so later Peaks dress draws identically. |
| Look measure before/after | Colours up at all five stands (+16 arrival, +2 gate, +3 far, +6 east, +3 west); structure flat except gate +0.009 and far −0.002; mean down 0.010 arrival, 0.060 gate, 0.009 east, 0.009 west, flat far. Stills opened: the twin slate peaks, gold pattern diamonds and snow caps read at a glance from arrival, gate, far, east and west; the kerb line is gone and the path reads clean. |
| Cost before/after | Paired 6 + 6 warm Low 1080p runs on the same probe: new minus old **+0.017 ms** arrival [95% CI −0.579, +0.613], **+0.450 ms** gate [+0.069, +0.831]; 1/6 pairs slower arrival, 6/6 gate. 45 fps floor held in all 12 runs (min 64.6 fps new arrival); 75 fps aim **not met** on the new tree (0/6 both stands; old gate 1/6). Draws +1 arrival / +2 gate; renderer primitives +1,396 arrival / +1,744 gate (authored net +6,436 tris, +1 draw). |
| Clean-tree suite | See "Clean-tree suite" at the end. |
| Other zones / pins / ceilings / version | Untouched: only the Peaks blocks of `island_runtime.gd` changed, plus new art, builder, probes and records. |

## 1. What changed

- `godot/assets/models/peaks-summit-crown.glb` — new GLB built from our own
  `tools/blender/build_peaks_summit.py` (Blender 4.5.3, primitives only),
  1,408 triangles, 1 surface, 1 vertex-colour layer, 112,832 bytes, SHA-256
  `56f0f44e3c6f400256c4c7e79d8eb0a6e357e5a8da73fdb9e8c8729c75296aed`;
  builder SHA-256
  `c1f951316c4cb3f45325c92a6fac7fe227694aa4682b04cdc240e33ac09ffa99`.
  Measured bounds x −11.616..11.404, y −0.070..11.883, z −5.383..3.173
  (23.02 m wide, 11.95 m tall, 8.56 m deep at scale 1.0). Six slate peaks
  (two main, two outer shoulders, two rear spurs), snow caps and drifts at the
  outer feet, pink crystal veins and pairs of gold pattern diamonds on the main
  front faces, an open   central corridor for the north walk. Front faces +z, origin at ground centre.
  A 365 rebuild reproduces every vertex attribute and the 1,408 triangles, but
  the index order differs (190 of 4,224 values), so the crown GLB hash is not
  byte-reproducible (rebuilt `4357ff0b…`).
- `godot/assets/models/peaks-star-crystal.glb` — new GLB built by the same
  builder: one faceted five-crystal cluster (pink, lilac, ice-blue, cream) on a
  snow and stone collar, 336 triangles, 1 surface, 1 vertex-colour layer,
  27,836 bytes, SHA-256
  `bb6f42da7bec92787fd9f2d077dfac90fd03928514f84969fe2e6dbf8f4ec2d9`.
  Measured bounds 1.34 m wide × 1.84 m tall × 1.32 m deep (top 1.77 m above
  the origin; corrected in 365 — the first wording said 1.38 × 1.77 m). The
  builder's docstring says "about 1.8 m tall and 1.4 m wide"; it does not
  mention 1.77 m. A 365 rebuild with the committed builder reproduces this
  GLB byte for byte.
- `godot/world/adventure/island_runtime.gd` (`PEAKS_CROWN_SCALE := 0.90`,
  `_add_peaks_read_364`, called from the Peaks block of `_ready()` after
  `_add_peaks_dress`): crown at `(0, ground_at(0, 14), 14)` =
  `(0, -0.4588, 14)`, scale 0.90, rotation 0, one shared vertex-colour material
  (white albedo, vertex colour as albedo, roughness 0.88, rim 0.10),
  `cast_shadow` off for both new geometry nodes. `PeaksStarCrystals` is one
  MultiMesh of 16 clusters at
  `[-4.2,31.2,1.10], [4.4,31.0,1.15], [-4.0,28.2,0.95], [5.0,26.6,0.90],
  [-12.8,29.0,1.00], [12.0,27.0,0.95], [-4.6,22.6,0.85], [3.2,22.5,0.80],
  [-8.8,20.6,0.95], [10.8,19.4,1.00], [-12.6,5.6,0.95], [12.8,0.4,0.90],
  [-18.5,-1.5,1.00], [17.5,-3.0,0.95], [-8.6,-13.2,0.90], [7.6,-19.5,0.90]`
  (x, z, scale) from its own RNG seed `0x3641`.
  Prints `PEAKS_READ_364 crown=true scale=0.90 crystals=16 kerb_removed=29`.
- Duplicated signature removed in `_add_peaks_dress`: `PeaksDressKerb` (29 pale
  cream cube instances, `BoxMesh`, 348 authored triangles) is no longer built;
  the RNG loop still runs its draws, so `PeaksDress` keeps 6 families
  (`Snow`, `Shards`, `Boulders`, `Grass`, `Blooms`, `Posts`) and the scenery
  RNG ends at the same state `1439757779517835236`. The print changed to
  `PEAKS_DRESS ... kerb=0 kerb_removed=29 ...`.
- Untouched: `PeaksSpire` (12 meshes), `SpireVane`, `SpireHead`, `SpirePlinth`,
  `SpireShaft`, landmark at (0, 14), its ray target and wonder line
  `["landmark-peaks", "This spire remembers every pattern the mountain ever made."]`,
  pattern board at (0, 18), pads, stations, puzzles, gate, lanterns, pickups,
  find at (-14, -14), friends, portal, spawn and walk lines.
- Credits: `godot/ASSET_CREDITS.md` new section "Project-generated Peaks read
  pass (piece 364)"; `docs/licence-audit.md` new row next to the Words row.
- Probes (not suite entries; every probe calls `_complete()` on its last line):
  `godot/tools/qa/qa_364_peaks_views.gd`, `qa_364_peaks_cycle.gd`,
  `qa_364_dump.gd`, `qa_364_peaks_check.gd`; analyzer
  `godot/tools/qa/364/analyze_pairs.cjs`.

## 2. Look measure (32×18 structure / colour metric)

Same metric as the earlier zone look passes: a 32×18 grid of sampled points
over the saved 1152×648 still — **mean** luminance, **structure** (spread of
those points), **colours** (distinct 4-bit colours), **near** (near-band share).

### Five fixed stands (`godot/tools/qa/qa_364_peaks_views.gd`, `AUD364_*`)

Run windowed before the art on `0446cb8`
(`godot/build/qa/364-before-views/`) and after on the same stands
(`godot/build/qa/364-after-views/`); both 11 checks / 0 failures. Copy of the
logs under `godot/build/qa/364-peaks/views-before.log` and `views-after.log`.

| Stand | Before mean / structure / colours / near | After mean / structure / colours / near | Δ colours |
| --- | --- | --- | ---: |
| arrival (0, 30) | 0.519 / 0.121 / 79 / 0.399 | 0.509 / 0.122 / 95 / 0.399 | +16 |
| gate (0, 21) | 0.525 / 0.117 / 75 / 0.449 | 0.465 / 0.126 / 77 / 0.456 | +2 |
| far (8, −16) | 0.517 / 0.135 / 55 / 0.408 | 0.518 / 0.133 / 58 / 0.438 | +3 |
| east (12, 4) | 0.492 / 0.146 / 67 / 0.351 | 0.481 / 0.147 / 73 / 0.351 | +6 |
| west (−16, 6) | 0.497 / 0.134 / 68 / 0.377 | 0.488 / 0.136 / 71 / 0.377 | +3 |

Renderer counts at the same stands (`AUD364_STILL`): arrival 421 draws /
800,497 prims → 422 / 801,893; gate 317 / 788,716 → 318 / 790,460; far 475 /
799,414 → 476 / 800,810; east 383 / 796,591 → 384 / 797,987; west 460 /
809,233 → 461 / 810,629. `AUD364_DRESS` nodes/pieces: 7 / 634 → 6 / 605.

Reading the numbers: colours rise at every stand, most at arrival (+16) where
the crown's slate, snow, gold and pink fill the frame. Structure is flat
(within 0.002) at four stands and rises 0.009 at the gate, where the twin
peaks add large light-and-dark masses on both sides of the spire. Mean
luminance falls slightly (0.060 at the gate) because the two dark slate ranges
replace open sky and the pale kerb cubes are gone; at arrival structure and
near band are unchanged while colours rise, so the change is a bigger readable
silhouette and not added clutter. At the far stand the near band rises 0.408 →
0.438 as the crown fills more of the view around the portal sign.

### Stills opened (same stands, before and after)

I opened all five before and all five after previews (before previews
`before-*.jpg`, after previews `preview-*.jpg` under
`godot/build/qa/364-peaks/`; full stills in the two view folders).

- **Arrival (0, 30):** the twin snow-capped slate ranges now frame the lit
  pattern spire on the centre line, gold diamond pairs on both inner faces,
  pink veins and crystal drifts at their feet, the Peaks-only cyan/pink star
  clusters on the flanks. The old pale cream kerb line along both sides of the
  path is gone; the arrival path reads clean and the child has one clear
  landmark to walk toward. **Reads as a mountain pass at a glance.**
- **Gate (0, 21):** the two peaks fill the frame left and right of the spire,
  gold diamonds at eye level, snow tips above, the pattern gate arch and the
  child still clear in the middle. Strong, simple silhouette. **Reads.**
- **Far (8, −16):** looking back south from the north trail, the twin peaks
  and spire rise above the Sunbeam Meadow sign; the sign hides the lower
  spire but both snow-capped ranges stay visible around it. Distinct from the
  meadow trees. **Reads.**
- **East (12, 4):** from the east arm the crown stands behind the spire with
  both snow tips and gold diamonds visible; a cyan star cluster sits in the
  right foreground. **Reads.**
- **West (−16, 6):** the rear range and tall snow peak rise behind a pine and
  the spire; a cyan star-crystal cluster stands beside the child in the
  foreground, reading as a distinct cool-cyan facet family against the zone's
  existing pink crystals. **Reads.**
- **Star-crystal family note:** at arrival distance 14 of the 16 clusters are
  small accents (the crown carries the landmark read); the two spots at
  (−4.2, 31.2) and (4.4, 31.0) sit about 1.2 m ahead of and beside the arrival
  stand and read as large foreground clusters at the frame edges (365 note —
  they are not tiny accents, though the crown still dominates). They read
  clearest at the west and east flanks and along the trails. The
  family is distinct by its five-shard star silhouette, snow collar and
  cyan/lilac/cream palette; it adds no collision and nothing sits on the worn
  way.

## 3. Checks (`godot/tools/qa/qa_364_peaks_check.gd`, not a suite entry)

Run windowed in `godot/build/qa/364-peaks-check/`: **43 checks, 0 failures,
13 s**, calls `_complete()`; log copied to
`godot/build/qa/364-peaks/qa_364_peaks_check.log`.

- New nodes exist: `PeaksSummitCrown` (Node3D) and `PeaksStarCrystals`
  (MultiMeshInstance3D, 16 instances).
- Crown: one mesh node, one surface, vertex colours present, runtime material,
  positioned at ground (0, −0.4588, 14) with landmark base, scaled 0.90,
  measured 20.72 m wide × 10.76 m tall × 7.70 m deep, origin at spire ground
  (0.0000 m).
- Star crystals: one surface, vertex colours present, measured 1.34 m wide ×
  1.84 m tall (top 1.77 m above origin; the check's own PASS line said 1.34 ×
  1.84), all 16 instances stand at their fixed spots and scales;
  per-instance colours off (vertex colours used).
- `PeaksDressKerb` is gone; `PeaksDress` keeps 6 families and no kerb.
- Both new nodes add 0 colliders, 0 ZapTargets, 0 lights, 0 scripts; both new
  geometry nodes have `cast_shadow` off.
- Spire untouched: landmark at (0, 14), `PeaksSpire` 12 meshes, `SpireVane`
  present, three collision bodies `SpireHead`, `SpirePlinth`, `SpireShaft`
  owned by the landmark, ray target present and wonder line identical; zone
  keeps 5 stations, 2 puzzles, 3 finds, 3 friends, 1 portal; find at
  (−14, −14); island keeps 93 colliders (count and hash unchanged).
- Star crystals: all clear of the worn way (|x| ≥ 3.0 m between z 8 and 35),
  nearest to any beat, find, pad or spawn 2.33 m (lantern, needs 2.0), no
  overlap with any collider on 32 sphere probes (radius 0.35 m at 0.4 and
  1.0 m above ground; 0 hits).
- Arrival frame: at the real chase camera (cam (1, 0, 34), 1152×648), the
  check's two nominal peak points unproject to (754.1, 172.9) and (541.2,
  190.9). 365 measured the actual highest mesh vertices: right (765.8, 178.3)
  and left (525.4, 194.4) — both inside the frustum and inside the frame with
  wide margin (the nominal points are not mesh vertices; nearest vertices are
  0.62 m and 0.98 m away).
- Real input: holding W from (0, 30) walks the child toward the gate
  z 30.00 → below 26.5 (over 3.5 m) with no new obstruction.

### State dump (`godot/tools/qa/qa_364_dump.gd`, headless, not a suite entry)

Old tree = clean extract of `0446cb8` under the temp folder
(`git archive 0446cb8 godot`) with its own `--headless --import`; new tree =
this workspace. Logs `godot/build/qa/364-peaks/dump-old.log` and `dump-new.log`;
the `AUD364`/`PEAKS` diff is `dump-diff.txt` (23 lines). Auto-generated
`@MultiMeshInstance3D@...` layer names are normalised to `@auto` in both dumps
so node-ID shifts do not mask real state.

- Peaks direct children 31 → 33 (`PeaksSummitCrown`, `PeaksStarCrystals`
  added); child hash changes only because of those two; `PeaksDress` children
  7 → 6 (`PeaksDressKerb` removed, 29 instances); the other six dress
  MultiMeshes have identical hashes, counts and colours.
- Peaks scenery RNG state `1439757779517835236` identical; scenery layer count
  and hash identical (`0b8249f4d02053a1`).
- 93 colliders, hash `f3d5c1cbe52dc8a7` identical (same shapes, same XZ, only
  idle-bob Y as before). Landmark: same position, scale 1.35, 12 spire meshes,
  vane, three bodies, target and wonder line. Definitions: 5 stations, 2
  puzzles, 3 secrets, 3 friends, 1 portal, hashes identical; story hash
  `f4a6da5a83762563` identical; pickups `none` identical; find
  `(-14.0000, -0.5444, -14.0000)` identical; named find/secret nodes count 2
  hash `8f128b45d31e8d9f` identical.
- Every other zone identical old vs new: cove children 41, rng
  −2905092805382076337, child_hash `b7e2be46cafb197d`, layers
  `12772d84a61f48a9`; falls 51, 2702439616473644390, `524fdc0332b46660`,
  `290489bcbb1fce25`; grove 39, 3496584422768266163, `9e45fe60f47e625c`,
  layers `3b9e1e607eb0dac3`, pickups `40:05351789103b3adc`; hollow 26,
  7254021588329108805, `869c4c1955c92692`, `d815ec1c49c9c6d5`; meadow 21,
  `f5d6fedf16c7961e`, pickups `40:fa5dd4af3021c94e`; words 39,
  −5881320315561459617, `3f77aaefc653a172`, `7038b2ec0274ca7d`, pickups
  `40:d98910d543d90041`. Full log diff outside `AUD364`/`PEAKS` is only
  timing/memory print noise.

## 4. Cost: Peaks frame time before/after (paired probe)

Probe: `godot/tools/qa/qa_364_peaks_cycle.gd` (same file, identical SHA-256,
copied into the old extract; not a suite entry; calls `_complete()`).
Analyzer: `godot/tools/qa/364/analyze_pairs.cjs`.

Protocol: old tree = clean extract of `0446cb8` under the temp folder
(`git archive 0446cb8 godot`) with its own `--headless --import`; new tree =
this working tree. One fresh windowed process per run, Low preset, 1920×1080,
HUD hidden, Peaks at its own hour (`hour_start`), third-person chase camera at
two stands on the arrival walking line (`arrival` child at (0, 32), `gate` at
(0, 21), both aiming at `stage_base + 3.6` at (0, 14)), 150 frames per sample
after a discarded warm-up sample, `Engine.max_fps = 0` and vsync disabled
re-asserted before each sample. Order interleaved, with one discarded warm-up
run per tree first: old-1, new-1, new-2, old-2, old-3, new-3, new-4, old-4,
old-5, new-5, new-6, old-6. A sample is valid only if uncapped, `vsync=0`,
`max_fps=0`, 150 frames recorded; the 60.5 Hz cap signature is the
361-documented one (fps 60.0–61.0, ms 16.20–17.00, max ≤ 18.0 ms) and is
retried in the same slot up to 6 attempts. **0 retries were needed; all 12
runs valid; 24 samples focused `true`, refresh 120 Hz.**

Host state recorded per sample: Windows host CPU load 15–35% (`host_cpu`,
before/after each sample), process static memory 336–338 MB. Cache (printed
once per run, `AUD364_CYCLE_CACHE cold=false`): `user_shader_cache_files=279`
on both trees (same `user://` shader cache); `imported_files=2122` on the old
extract (fresh clean import of `0446cb8`) and `imported_files=17642` on the
workspace tree (accumulated cache, which holds many stale imports from earlier
pieces). The old tree ran warm too (one discarded warm-up run before old-1).
As in 362, this differs only in workspace clutter, not in content.

### Results (6 pairs per stand; logs `godot/build/qa/364-peaks/cycle-*.log`, analysis `analysis.txt`)

| Stand | Tree | fps mean (range) | ms mean (range) | p95 range ms | max max ms | draws / prims |
| --- | --- | --- | --- | --- | --- | --- |
| arrival (0, 32) | old | 69.37 (67.7–71.3) | 14.425 (14.030–14.770) | 16.30–18.35 | 23.57 | 436 / 807,909 |
| arrival (0, 32) | new | 69.33 (64.6–71.9) | 14.442 (13.920–15.470) | 16.56–17.61 | 22.89 | 437 / 809,305 |
| gate (0, 21) | old | 73.23 (69.8–75.2) | 13.670 (13.300–14.330) | 15.81–17.01 | 22.37 | 352 / 798,028 |
| gate (0, 21) | new | 70.83 (69.2–72.9) | 14.120 (13.710–14.460) | 16.13–17.06 | 23.53 | 354 / 799,772 |

Paired differences (new − old, ms; positive = new slower):

| Stand | Blocks (ms) | Mean | SD | 95% CI (t₅) | 80% floor | New slower |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| arrival | −0.190, −0.110, −0.160, −0.480, +1.140, −0.100 | **+0.017** | 0.568 | [−0.579, +0.613] | 0.809 | 1/6 |
| gate | +0.340, +0.610, +0.780, +0.880, +0.030, +0.060 | **+0.450** | 0.363 | [+0.069, +0.831] | 0.518 | 6/6 |

**What the cost is.** Authored triangle ledger: crown +1,408, star crystals
16 × 336 = +5,376, pale cube kerb removed 29 × 12 = −348, net **+6,436
triangles** and **+1 draw** (crown +1, crystals +1, kerb −1). The renderer's
`TOTAL_PRIMITIVES_IN_FRAME` counter reads **+1,396 arrival** (807,909 →
809,305) and **+1,744 gate** (798,028 → 799,772), with draws +1 arrival
(436 → 437) and +2 gate (352 → 354). Those counter deltas match the counter's
MultiMesh convention, which counts a MultiMesh's mesh triangles once per draw
and not per instance: 1,408 + 336 − 348 = 1,396 at arrival (all 29 kerb cubes
in view) and 1,408 + 336 = 1,744 at the gate (kerb off-frame). At the five
view stands the deltas are +1,396 at arrival/far/east/west and +1,744 at gate.

At the gate the new tree is slower in **6 of 6 pairs**, paired mean
**+0.450 ms** with 95% CI [+0.069, +0.831] — a small cost that is
statistically detectable in this pairing (CI excludes zero, 6/6 slower) but
lies **below** the session's 80% floor of 0.518 ms (365 correction: the first
wording called it "above the session resolution (80% floor 0.518 ms)"; 0.450
is below 0.518). Mean about 3% of a 60 fps frame, consistent with the crown
mesh and crystal MultiMesh filling the gate frame (two extra draws there). At arrival the paired mean is **+0.017 ms** with CI
[−0.579, +0.613] and 1/6 pairs slower: at or below the measurable resolution
of this session (80% floor 0.809 ms); only pair 5 (new 64.6 fps) is a clear
outlier. Neither stand puts Peaks near the 45 fps floor.

**Floors and aim.** 45 fps floor (22.22 ms): **held in all 12 runs**, lowest
mean 64.6 fps (new arrival, pair 5); `over22` = 0–1 frames per 150 per sample
(2 old + 4 new frames arrival, 3 old + 6 new frames gate; max 22.37–23.57 ms
old, 22.89–23.53 ms new), so there are no constant spikes. 75 fps aim
(13.33 ms): **not met on either tree in this session for arrival** (old 0/6,
new 0/6; best old 71.3, new 71.9) and **not met on the new tree at the gate**
(old 1/6 — pair 3 at 75.2 fps — new 0/6, best new 72.9). The paired session
sat at 64.6–75.2 fps with 15–35% host load, so the 75 aim cannot be claimed;
all 12 means stayed comfortably above the 45 floor.

## 5. Not proven / not touched

- No child or human playtest, no audio listening.
- No CI run (Windows only, as for the earlier look passes).
- No cold-cache timing; both trees were warm.
- 75 fps aim not met on the new tree in this session (see above).
- Independent audit of 364 not done in this chat.
- 365 rebuilt with the committed builder: the star-crystal GLB is
  byte-identical (`bb6f42da…`); the crown GLB has identical vertices, colours
  and 1,408 triangles but 190 of 4,224 index values differ in order, so its
  hash is not byte-reproducible (rebuilt `4357ff0b…` vs `56f0f44e…`).
- Renderer primitive counts undercount MultiMesh instances; the authored
  triangle ledger (+6,436 net) is stated separately from the counter deltas.
- No packed/exported build was made; version stays `godot-alpha.11.67`, the
  11.63 seal/zip is untouched.

## 365 audit note (16 December 2026)

The independent audit is `docs/qa/365-audit.md`. Own fresh runs confirmed the
crown (hash, size, placement, one mesh/surface, vertex colours, no shadow,
collider, ZapTarget, light or script, untouched spire), the crystal family
(16 spots matched, nearest 2.332 m, 32 unfiltered probes 0 hits), the kerb
removal with identical dress placements and historical RNG state, identical
colliders (shape and XZ), pickups, find, definitions and other zones, and the
check/views numbers. Corrections made here: crystal bounds are 1.34 m wide ×
1.84 m tall (not 1.38 × 1.77); actual peak-top vertices unproject to (765.8,
178.3) right and (525.4, 194.4) left (the first numbers came from nominal
constants, not mesh vertices); the gate cost 0.450 ms is below, not above, the
80% floor 0.518 ms. Own paired rerun (old extract 0446cb8 vs this tree):
arrival old 70.92 fps / 14.168 ms vs new 73.80 / 13.560, −0.608 ms [CI −1.709,
+0.492] 2/6 slower; gate old 77.00 / 13.000 vs new 75.20 / 13.302, +0.302 ms
[−0.066, +0.669] 5/6 slower; 0 retries, all 12 valid, 45 fps floor held (min
62.4 fps); the host was uncapped (vsync diag 115.7 fps default) and neither
session was in the 60.5 Hz cap. The gate cost reproduces in sign and size
(5/6 slower) but is below the 80% floor in both sessions (own mean 0.302 <
0.499); the 75 fps aim depends on host state (own session: new arrival 2/6,
gate 3/6 at or above 75 fps).

## 6. Clean-tree suite

Run on the committed clean tree `d1c3fbe` with the brief's exact command
(`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1
-Out build/qa/364-peaks-suite`); log and summary copied under
`godot/build/qa/364-peaks/suite-summary.txt`. This piece added **no suite entry**
(its four probes are non-suite and all call `_complete()`), so the totals are
unchanged from the baseline:

```
suite run 2026-12-16 20:07:34 UTC
commit=d1c3fbefe38ee91c06b4f46cdc76cd17801dccc2
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Recounted from the 76 logs: 3,461 `^PASS` lines, 0 `^FAIL` lines,
`SUITE_EXIT=0`. Sub-gates in this run: `version_stamp` 9 PASS / 0 FAIL,
`third_person` 53/0, `reachability` 128/0 (`REACH327_SUMMARY taken=126/126
failures=0`), `bridge_cross` 8/0, `ground_sites` 50/0.
