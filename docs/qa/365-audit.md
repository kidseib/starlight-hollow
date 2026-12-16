# 365 — Independent audit of piece 364 (Peaks zone look pass)

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `cc3a2f3` (clean), version `godot-alpha.11.67`.  
Audited commits: `c0d45fb` (Peaks art, builder, credits, runtime, licence),
`08b1aaa` (probes + analyzer), `d1c3fbe` (record + checkpoints), `cc3a2f3`
(clean-suite note). Audited record: `docs/qa/364-peaks-look.md`.  
No art was added, removed or moved, no prop, pickup, find, trail, portal or
collider was moved, no ceiling, fog, exposure or pin changed, no version bump,
export or seal. All numbers below are from this audit's own runs; 364's numbers
are quoted only as claims to test.

**Method.** Old tree = clean extract of `0446cb8` (`git archive 0446cb8 godot`
into a temp folder, its own `--headless --import`, 2,122 imported files; the
363 audit probes are in that tree because they were committed before 364). New
tree = committed `cc3a2f3`. Own probes added under `godot/tools/qa/`:
`qa_365_frame.gd` (windowed: node facts, crown AABB, actual top vertices and
unprojection, crystal spots, distances, 32 unfiltered sphere probes, dress
counts) and `qa_365_dump.gd` (static state of Peaks, PeaksDress MultiMeshes,
new nodes, colliders, landmark, definitions, story, pickups, finds, named
nodes, scenery layers and every other zone; run headless and windowed). The
364 probes and analyzer ran unchanged. Host: ASUS ROG Ally RC71L, AMD Radeon
Graphics, 1920×1080 panel, 120 Hz, AC connected. Logs under ignored
`godot/build/qa/365-audit/` and `C:/Users/error/AppData/Local/Temp/365-audit/`,
old tree in `C:/Users/error/AppData/Local/Temp/365-old/godot`. Own GLB/builder
check scripts in `/tmp/365_glb.cjs`, `/tmp/365_tops.cjs`; temp rebuild in
`/tmp/365-build/`.

## Verdicts

| # | Claim | Verdict |
| --- | --- | --- |
| 1 | Summit crown GLB, placement, size, peak tops, shadows, spire untouched | **PASS WITH CORRECTION** — `peaks-summit-crown.glb` SHA-256 `56f0f44e…`, 112,832 B, 1,408 tris, 1 surface, 1 vertex-colour layer, 2,576 verts, 4,224 indices, raw bounds 23.02 × 11.95 × 8.56 m, builder SHA-256 `c1f95131…`. Placed at `(0, -0.4588, 14)`, scale 0.90, foot from landmark `0.0000 m`, runtime AABB **20.72 m wide × 10.76 m tall × 7.70 m deep**, world top 10.236 m, one mesh node/one surface/vertex colours/runtime material, `cast_shadow` off, 0 collider, ZapTarget, light or script; spire keeps 12 meshes, vane, 3 named bodies, ray target and wonder line. **Correction:** the claimed peak-top screen points `(754.1, 172.9)` and `(541.2, 190.9)` are unprojections of nominal constants that are **not vertices of the mesh**. The actual highest vertices unproject to **`(765.8, 178.3)` (right, +x)** and **`(525.4, 194.4)` (left, −x)**: deltas +11.7/+5.4 px and −15.8/+3.5 px. Both real peaks are still well inside the frame and the frustum. The "real top 10.236 m" is the taller −x peak; the +x peak top is 9.960 m. Rebuild: every POSITION and COLOR value and the 1,408 triangles match, 190 of 4,224 index values differ in order (same sorted list), rebuilt hash `4357ff0b…` (not byte-identical). |
| 2 | Peaks-only star-crystal family | **PASS WITH CORRECTION** — `peaks-star-crystal.glb` SHA-256 `bb6f42da…`, 27,836 B, 336 tris, 1 surface, 1 vertex-colour layer; one rebuild is **byte-identical**. Measured bounds are **1.34 m wide × 1.84 m tall × 1.32 m deep (top 1.77 m above origin)**, not the claimed 1.38 × 1.77 (364's own check PASS line already printed "1.34 m wide and 1.84 m tall"). 16 clusters in one MultiMesh `PeaksStarCrystals` (5,376 authored tris), one surface, vertex colours, `use_colors=false`, `cast_shadow` off, 0 collider, ZapTarget, light or script. Own windowed probe: all 16 instances stand at the listed spots/scales; nearest to any beat/pad/find/portal/spawn **2.332 m** (lantern, spot (−4.0, 28.2)); **32 unfiltered sphere probes** (radius 0.35 m at 0.4 and 1.0 m) = **0 hits**. The record/credits sentence "builder's size note was corrected to the measured 1.77 m" is **false**: the committed builder docstring says "about 1.8 m tall and 1.4 m wide" and has one commit. The 364 dump's MultiMesh transform hashes were read headless and are dummy identity hashes (see §3); own windowed dump gives real values. |
| 3 | Kerb removed, dress/RNG/colliders/pickups/find/definitions/other zones identical | **PASS** — old `PeaksDressKerb` (29 `BoxMesh` instances) gone; `PeaksDress` 7→6 children (605 pieces); the six remaining families have **identical origin and full-transform hashes** old vs new in own windowed dump; scenery RNG `1439757779517835236` identical; Peaks children 31→33 (only `PeaksSummitCrown` and `PeaksStarCrystals` added); 93 colliders, shape+XZ hash `d3bc6e123f5c4a55` identical (only idle-bob Y differs); landmark 12 meshes/20,376 tris/vane/bodies/target/wonder identical; definitions, story `f4a6da5a83762563`, no pickups, find `(-14.0000, -0.5444, -14.0000)`, named nodes `8f128b45d31e8d9f` and scenery layers `0b8249f4d02053a1` identical; cove, falls, grove, hollow, meadow, words identical in own dump. `art_style_smoke.gd`, `content.json`, render/environment/pin files not in the diff. |
| 4 | Look measure and opened stills | **PASS WITH CORRECTION** — own old/new stills reproduce mean/structure/near to 0.002–0.003 and colours within ±1–2 (animated foliage); direction confirmed: colours +15/+3/+1/+5/+3 on arrival/gate/far/east/west (record +16/+2/+3/+6/+3), mean down at arrival (−0.009), gate (−0.060), east (−0.008), west (−0.009), up at far (+0.002); structure +0.002/+0.010/0.000/+0.004/+0.002. Renderer counts match the record exactly at all five stands. Own previews of all ten stills opened: arrival and gate **read clearly as Peaks** (twin slate snow-capped peaks with gold diamonds framing the spire; pale kerb rows gone; path clean); far, east, west also read. **Correction:** at arrival the record calls all 16 clusters "small accents"; in fact the two spots at (−4.2, 31.2) and (4.4, 31.0) sit about 1.2 m ahead of/beside the arrival stand and read as large foreground clusters at the frame edges (the crown still dominates). |
| 5 | Paired cost, floors, 75 aim, host state | **PASS WITH NOTE** — 364's 12 logs reproduce its table exactly (own rerun of its analyzer). 364's session was **not** in the 361 60.5 Hz cap: 64.6–75.2 fps, p95 15.3–18.4 ms, max 21.1–23.6 ms, `over22` 0–1 per sample, host CPU 15–35%, memory 336–338 MB, cache 2,122/17,642, shader 279; 0 retries, 12 valid, focused `true`, refresh 120. Own paired 6+6 (old `0446cb8` vs new `cc3a2f3`, same probe, warm, Low 1080p, 0 retries, all 12 valid, host CPU 6–37%, memory 336–338 MB, cache 2,122/17,682, shader 279, host uncapped): **arrival** old 70.92 fps / 14.168 ms vs new 73.80 / 13.560, N−O **−0.608 ms** [CI −1.709, +0.492], floor 1.495, 2/6 slower; **gate** old 77.00 / 13.000 vs new 75.20 / 13.302, **+0.302 ms** [−0.066, +0.669], floor 0.499, 5/6 slower. 45 fps floor held in all 12 own runs (min 62.4 fps, old arrival); 0–2 frames over 22 ms per 150 (own: arrival 3 old + 3 new, gate 0 + 0). So the gate cost **reproduces in sign and size** (+0.30 vs +0.45 ms, 5/6 and 6/6 slower), but both means lie **below** the 80% floor (own 0.302 < 0.499; 364's 0.450 < 0.518) and own CI includes zero; 364's wording "above the session resolution (80% floor 0.518 ms)" is wrong. Arrival shows no cost in either session. 75 fps aim: host-dependent; 364 new 0/6 both stands; own faster session new arrival 2/6 (76.0, 75.2), gate 3/6 (77.4, 75.8, 75.5). Neither session capped or ~60 fps. Ledger confirmed: +6,784 tris added (1,408 + 5,376), −348 kerb = **+6,436 net**; renderer prims +1,396 arrival / +1,744 gate; draws +1 arrival / +2 gate in the cycle (views: +1 draw at every stand) — all accounted by crown mesh + crystal MultiMesh − kerb draw. |
| 6 | Checks, probes, suite numbers, credits/licence | **PASS WITH NOTE** — own runs: `qa_364_peaks_check` **43/0, 13 s** (reproduces `AUD364_CHECK` and `AUD364_CHECK_DONE`, walk 30.00→24.90); `qa_364_peaks_views` **11/0, 20 s** each tree; `qa_364_peaks_cycle` **0 failures** each of 12 own runs; own probes 2/0 each. All four 364 probes end `_complete()` and are not suite entries (`run_suite.sh` unchanged). 364 suite logs verified: 76 logs, 3,461 `^PASS`, 0 `^FAIL`, `version_stamp` 9/0, `third_person` 53/0, `reachability` 128/0, `bridge_cross` 8/0, `ground_sites` 50/0, `art_style` 44/0, summary `2026-12-16 20:07:34 UTC commit=d1c3fbe… tree=clean entries=76 pass-lines=3461 fail-lines=0 exit=0 verdict=SUITE PASSED`. Own clean suite on the final committed tree: see §7. Credits and licence rows are complete; crystal bounds and builder note corrected here. |

---

## 1. The crown

**File, builder, rebuild.** `godot/assets/models/peaks-summit-crown.glb`:
112,832 bytes, SHA-256
`56f0f44e3c6f400256c4c7e79d8eb0a6e357e5a8da73fdb9e8c8729c75296aed`;
builder `tools/blender/build_peaks_summit.py` SHA-256
`c1f951316c4cb3f45325c92a6fac7fe227694aa4682b04cdc240e33ac09ffa99`; both
match the record and credits. Own GLB parse: 1 node `PeaksSummitCrown`,
1 mesh, 1 primitive, 1 material (`PeaksSummitVertex`), 2,576 vertices,
4,224 indices = **1,408 triangles**, attributes
POSITION/NORMAL/TEXCOORD_0/COLOR_0 (COLOR_0 on all 2,576 vertices), raw bounds
x −11.6159..11.404, y −0.070..11.883, z −5.3830..3.1731 =
**23.0199 × 11.953 × 8.556 m**. Ran the committed builder with Blender 4.5.3
into a temp folder (`/tmp/365-build`): exit 0, `TRIANGLES 1408`, `SURFACES 1`,
`COLORS 1`, 112,832 bytes, identical JSON shell; **POSITION and COLOR_0
identical**; **190 of 4,224 index values differ** (max difference 106; the
sorted index list is identical), so the rebuilt SHA-256 is
`4357ff0bb270099a2ccc52f970d48b962fbbe461280b7463b3e9052fa488d423`, not the
tracked hash. Not a content defect: crown rebuild is geometrically
reproducible, not byte-reproducible. The same builder also rebuilt
`peaks-star-crystal.glb` **byte-identically** (`bb6f42da…`).

**Placement and size (own `qa_365_frame.gd` and `qa_365_dump.gd`).**
`_add_peaks_read_364` sets `crown_at.y = _ground_at(0, 14)` at build time and
adds `PeaksSummitCrown` at `(0, -0.458771, 14)` with scale `(0.9, 0.9, 0.9)`
and rotation 0. Runtime AABB `(-10.45431, -0.52177, 9.155334)..(10.26357,
10.23593, 16.85575)` = **20.71788 × 10.7577 × 7.700414 m**; world top
**10.23593 m** (the −x peak); foot from the landmark **0.0000 m** (landmark y
−0.4587). One child `MeshInstance3D`, one surface, vertex colours present,
`material_override` set, `cast_shadow` off (`SHADOW_CASTING_SETTING_OFF`), 0
colliders, 0 ZapTargets, 0 lights, 0 scripts. Own runtime print:
`PEAKS_READ_364 crown=true scale=0.90 crystals=16 kerb_removed=29`;
`PEAKS_DRESS clumps=481 snow=15 shards=51 boulders=15 kerb=0 kerb_removed=29
blooms=38 posts=5`.

**Real peak tops and the arrival frame.** The 364 check probe unprojects two
hand constants, `CROWN_RIGHT_PEAK = (5.58, 11.883, -0.27)` and
`CROWN_LEFT_PEAK = (-5.445, 11.883, -0.09)`, scaled 0.90 around `(0, 14)`.
Neither point is a vertex of the GLB: the nearest mesh vertices are 0.618 m and
0.982 m away, and the +x mesh nothing reaches y = 11.883 (the only 11.883
vertices are at x ≈ −6.39..−6.49). Own probe found the actual highest vertices
of the runtime mesh (2,576 vertices, world space) and unprojected them in the
same arrival chase camera (child at (0, 30), cam printed `(0.85, -0.27,
34.32)` rounds to the check's `(1, 0, 34)`; own nominal points reproduce the
check's pixels exactly, so the camera state is the same):

| Point | World position (m) | Screen px (1152×648) | Inside frame/frustum |
| --- | --- | --- | --- |
| Check "right" (nominal) | (5.022, 10.236, 13.757) | (754.1, 172.9) | yes |
| Check "left" (nominal) | (−4.901, 10.236, 13.919) | (541.2, 190.9) | yes |
| **Actual +x peak top** | (5.5165, 9.9605, 13.6849) | **(765.8, 178.3)** | yes |
| **Actual −x peak top** | (−5.7708, 10.2359, 13.7105) | **(525.4, 194.4)** | yes |

Delta actual minus check: right **+11.7 / +5.4 px**, left **−15.8 / +3.5 px**.
Both real peaks are inside the frame with wide margin (right 386 px from the
right edge, left 525 px from the left edge, tops 178–194 px below the top
edge), so the claim "inside the frame with wide margin" still holds; the
quoted pixel coordinates and the implication that both tops are at the same
height (10.236 m) do not. The "real top 10.236 m" is the taller −x peak; the
+x peak top is 9.960 m. Both are inside the camera frustum. Own check run also
reproduces `AUD364_CHECK cam=(1.0, 0.0, 34.0) view=(1152.0, 648.0)
right_top=(754.1, 172.9) left_top=(541.2, 190.9) crown_bb=(20.72, 10.76, 7.7)`.

Note on aim: the check's `_aim_at` calls `_ground_at(0, 14)`, which after the
spire colliders exist returns 7.8505 (it hits the `SpireHead` cylinder), so the
look target is y = 11.45; crown placement itself ran in `_ready()` before the
colliders were registered and used the terrain value −0.4588 (the landmark's
y). The check's crown checks correctly use the landmark y; this only explains
the (0.85, −0.27, 34.32) camera.

**Untouched:** spire landmark at `(0, -0.4588, 14)`, scale 1.35,
`PeaksSpire` 12 meshes / 20,376 tris, `SpireVane` present, three named bodies
`SpireHead`, `SpirePlinth`, `SpireShaft` owned by the landmark, ray target
present and wonder line `["landmark-peaks", "This spire remembers every pattern
the mountain ever made."]` identical. Own frame probe: no collider, ZapTarget,
light or script on either new node.

## 2. Star-crystal family

**File, size, rebuild.** `godot/assets/models/peaks-star-crystal.glb`: 27,836
bytes, SHA-256 `bb6f42da7bec92787fd9f2d077dfac90fd03928514f84969fe2e6dbf8f4ec2d9`;
1 node `PeaksStarCrystal`, 1 mesh, 1 primitive, 1 material
(`PeaksStarCrystalVertex`), 612 vertices, 1,008 indices = **336 triangles**,
POSITION/NORMAL/TEXCOORD_0/COLOR_0. Raw bounds x −0.6894..0.6499,
y −0.0705..1.7727, z −0.6694..0.6500 = **1.3393 × 1.8432 × 1.3194 m**; the
top vertex is 1.7727 m above the origin. The record's and credits' "measured
bounds 1.38 m wide × 1.77 m tall" are wrong; 364's own check log line reads
`PASS: star crystal cluster measures 1.34 m wide and 1.84 m tall`. Own rebuild
with the committed builder is **byte-identical** (`bb6f42da…`). The record and
credits sentence "the builder's size note for the cluster was corrected to the
measured 1.77 m after the build (docstring only; the GLBs were not rebuilt)"
is not supported: the committed docstring says "about 1.8 m tall and 1.4 m
wide", contains no 1.77, and the builder has a single commit (`c0d45fb`).
Corrected in both files.

**Runtime.** `PeaksStarCrystals` is one `MultiMeshInstance3D` (16 instances) in
the island root, one surface, vertex colours present, `use_colors=false`,
`cast_shadow` off, 0 colliders, 0 ZapTargets, 0 lights, 0 scripts; authored
triangles 16 × 336 = **5,376**. The spots are the fixed 16-entry list in
`_add_peaks_read_364`; RNG seed `0x3641` sets each yaw and vertical scale
(sy 0.77–1.19), y = `_dress_ground - 0.02` (−1.0064 at (−4.2, 31.2) up to
−0.4146 at (−18.5, −1.5)). Own windowed dump prints all 16 transforms
(`AUD365_SPOT`), and own windowed frame probe matched **16/16** spots and
scales. Nearest distances to every definition point plus the eight extra beats
(pads, pattern board, lantern, character beat, hourglass, spawn):
**2.332 m** (lantern, spot (−4.0, 28.2)), then 2.778 m (pad-sun), 2.786 m
(hourglass), 2.973 m (friend:Friend0), 3.202 m (hourglass). All spots keep
|x| ≥ 3.0 m for z 8..35. Own unfiltered `intersect_shape` of a 0.35 m sphere
at 32 positions (16 spots × heights 0.4 and 1.0 m, collision mask 1, explorer
excluded, **no name filter**): **0 hits**.

## 3. Kerb removal and nothing else moved

Own **windowed** dump, old `0446cb8` vs new `cc3a2f3` (the key diff is 43
lines, all expected Peaks lines):

- Old: Peaks 31 direct children; `PeaksDress` 7 children = Snow 15, Shards 51,
  Boulders 15, Grass 481, **Kerb 29**, Blooms 38, Posts 5 (634 pieces). Kerb
  origin hash `72ba913b1cb85cb2`, full hash `36350690b8ed2097`, `BoxMesh`,
  `use_colors=false`.
- New: Peaks **33** children (`PeaksSummitCrown` Node3D 1 child,
  `PeaksStarCrystals` MultiMeshInstance3D); `PeaksDress` **6** children (605
  pieces: Snow 15, Shards 51, Boulders 15, Grass 481, Blooms 38, Posts 5).
  The six remaining families have **identical origin hashes and identical
  full-transform hashes** old vs new (e.g. Snow `fd3436e04c7a367c` /
  `e0054033d7a83315`, Shards `ee358e96ada7281d` / `7e93a93c021b52be`,
  Boulders `334cdeecae42bccb` / `ec0c797e47b4ebdc`, Grass `9f1437dd668f1311`
  / `a7174ea6cbc678d2`, Blooms `53ed1dac81138013` / `e3265f790859e3a9`,
  Posts `60e0b3fda851f637` / `daf955d3cc147044`), so later dress draws are
  unchanged. Scenery RNG `1439757779517835236` and layer hash
  `0b8249f4d02053a1` identical; child hash changes only from
  `0b00f4e353b44b99` to `f0d11de71e01ab3b` because of the two new nodes.
- Colliders: 93 both, shape+XZ hash `d3bc6e123f5c4a55` identical old/new;
  full hash differs between runs only by idle-bob Y (windowed old
  `2a5cbfb634a63921` vs new `04a69c6e34a63921`; headless run
  `8a0e6185f83745bf` vs `b2c15ec6f83745bf`).
- Landmark: pos `(0, -0.4588, 14)`, scale 1.35, 12 spire meshes / 20,376 tris,
  vane present, static bodies in the subtree `@StaticBody3D@3067` (auto name),
  `SpireHead`, `SpirePlinth`, `SpireShaft`, target present, wonder line
  identical. Definitions full-JSON hashes unchanged; story
  `f4a6da5a83762563`; pickups none; find `Find` at `(-14.0000, -0.5444,
  -14.0000)`; named find/secret nodes count 2 hash `8f128b45d31e8d9f`;
  scenery 53 children, RNG and layer hash identical.
- Other zones (own windowed dump): cove 41 children, rng
  −2905092805382076337, child hash `b7e2be46cafb197d`, layers
  `12772d84a61f48a9`; falls 51, 2702439616473644390, `524fdc0332b46660`,
  `290489bcbb1fce25`; grove 39, 3496584422768266163, `9e45fe60f47e625c`,
  layers `3b9e1e607eb0dac3`, pickups 40:`05351789103b3adc`; hollow 26,
  7254021588329108805, `869c4c1955c92692`, `d815ec1c49c9c6d5`; meadow 21,
  `-`, `f5d6fedf16c7961e`, pickups 40:`fa5dd4af3021c94e`; words 39,
  −5881320315561459617, `3f77aaefc653a172`, `7038b2ec0274ca7d`, pickups
  40:`d98910d543d90041`. All identical old vs new (and to the 363 audit).
- `git diff --stat 0446cb8..cc3a2f3` touches only: the two records, credits,
  licence row, two GLBs and imports, builder, four probes and analyzer,
  `island_runtime.gd` (Peaks block), `MISSION_STATE.md`, `HANDOFF.md`. No
  `art_style_smoke.gd`, `content.json`, render-style, environment, ceiling or
  pin file changed.

**Headless dump limitation (not a content defect).** A headless run of own dump
shows every MultiMesh instance transform as identity (the dummy renderer does
not keep the buffer): `AUD365_SPOT` all zeros, and `PeaksStarCrystals` hashes
`6ddd705b60316d6f` / `2c2e1d5b225b58ef`. The 364 dump was headless, so its
`AUD364_DRESS_CHILD ... hash=` lines and its `AUD364_NEW` hash for the crystals
are dummy identity hashes: they do **not** by themselves prove that the dress
placements or crystal spots match. Counts, classes, names, RNG state and the
code diff do, and the own **windowed** dump and windowed frame probe above do:
all six remaining dress families are byte-identical in transform and all 16
crystals are at the listed spots. Own headless `AUD365_SPOT` lines are ignored
for this audit; only the windowed ones are evidence.

## 4. Look measure and opened stills

Own fresh runs of `qa_364_peaks_views.gd` (old and new; 11 checks / 0 failures,
20 s each), same probe unchanged, 1152×648:

| Stand | Old own mean/str/col/near | New own mean/str/col/near | 364 record before → after |
| --- | --- | --- | --- |
| arrival (0, 30) | 0.518/0.120/79/0.399 | 0.509/0.122/94/0.399 | 0.519/0.121/79/0.399 → 0.509/0.122/95/0.399 |
| gate (0, 21) | 0.525/0.116/74/0.449 | 0.465/0.126/77/0.456 | 0.525/0.117/75/0.449 → 0.465/0.126/77/0.456 |
| far (8, −16) | 0.515/0.132/56/0.408 | 0.517/0.132/57/0.438 | 0.517/0.135/55/0.408 → 0.518/0.133/58/0.438 |
| east (12, 4) | 0.491/0.145/69/0.351 | 0.483/0.149/74/0.351 | 0.492/0.146/67/0.351 → 0.481/0.147/73/0.351 |
| west (−16, 6) | 0.497/0.134/68/0.377 | 0.488/0.136/71/0.377 | 0.497/0.134/68/0.377 → 0.488/0.136/71/0.377 |

Mean, structure and near reproduce within 0.002–0.003; colours differ ±1–2
between processes because grass, leaves and flowers animate between captures
(own old arrival 79 vs 79, east 69 vs 67, new arrival 94 vs 95, far 57 vs 58).
Own deltas: mean −0.009 / −0.060 / +0.002 / −0.008 / −0.009; structure +0.002 /
+0.010 / 0.000 / +0.004 / +0.002; colours +15 / +3 / +1 / +5 / +3; near 0.000 /
+0.007 / +0.030 / 0.000 / 0.000. The direction and size of the look change in
the record are confirmed.

Renderer counts at the same stands match the record **exactly**: old 421 /
800,497, 317 / 788,716, 475 / 799,414, 383 / 796,591, 460 / 809,233; new 422 /
801,893, 318 / 790,460, 476 / 800,810, 384 / 797,987, 461 / 810,629. Deltas:
+1 draw at every stand; +1,396 prims at arrival/far/east/west and +1,744 at
gate. `AUD364_DRESS` 7 / 634 → 6 / 605. (At the cycle's gate camera the draws
are 352 → 354, +2, with the same +1,744 prims; see §5.)

**Opened stills.** Own frozen stills from the two runs (all ten downscaled and
opened: `arrival`, `gate`, `far`, `east`, `west`, old and new):

- **Arrival:** old shows the spire on a bare dusk sky, thin pink crystal spikes
  and a line of pale cream cube kerb stones along both sides of the path; new
  shows two dark slate snow-capped peaks with pairs of gold diamonds flanking
  the spire, pink/white foot drifts, the kerb rows gone, and two large faceted
  pink/lilac/ice star-crystal clusters in the near foreground at the left and
  right frame edges. The twin peaks read as a mountain pass at a glance and
  the spire stays the centre landmark. Scale looks right (peaks about half the
  frame height, neither toy nor wall).
- **Gate:** old spire and sky; new both peaks fill the frame left and right of
  the spire, gold diamonds at eye level, snow tips above, the pattern gate arch
  and the child clear in the middle. Strong, simple silhouette. **Reads.**
- **Far:** old sign and spire only; new the twin peaks and snow tips show
  above and around the Sunbeam Meadow sign and behind the spire; the sign
  hides the lower part. **Reads.**
- **East:** old spire and sign, no peaks; new the crown stands behind the
  spire with snow tips and gold diamonds and a crystal cluster sits at the
  right foreground edge. **Reads.**
- **West:** old spire, pine and sign; new a tall snow peak and rear range rise
  behind the pine/spire, and a star-crystal cluster stands beside the child in
  the foreground. **Reads** as a distinct cool cyan/cream/pink facet family
  against the zone's existing crystals.
- **Star-crystal note (correction):** the record says "at arrival distance the
  16 clusters are small accents rather than dominant masses". That holds for
  14 of them; the two spots at (−4.2, 31.2) and (4.4, 31.0) are 1.2 m in front
  of / beside the arrival stand (child z 30) and appear as large foreground
  clusters at the frame edges. The crown still carries the landmark read, so
  this is a wording fix, not an art defect.
- **What could be worse:** no clipping, no new obstruction, path clean; the
  gate arch crosses in front of the lower peaks as expected and leaves the
  child and spire clear. Flicker/aliasing of the faceted crystals on thin snow
  tips was not measured (single frames cannot show it); no alpha/blend
  material is added.
- **Pins:** `art_style_smoke.gd` and all ceiling/fog/exposure files are not in
  the diff; own suite `art_style` 44/0.

## 5. Cost, floors and host state

**364's own logs verified.** Reran its analyzer on its 12 logs: every number
in the record's table and paired table reproduces (arrival old 69.37 fps /
14.425 ms, new 69.33 / 14.442, +0.017 ms [−0.579, +0.613], floor 0.809, 1/6
slower; gate old 73.23 / 13.670, new 70.83 / 14.120, +0.450 ms [+0.069,
+0.831], floor 0.518, 6/6 slower; 0 retries, 12 valid, 24 samples focused
`true` refresh 120; host CPU 15–35%, memory 336–338 MB; cache 2,122 old /
17,642 new, shader 279). **Not the 361 cap:** the samples run 64.6–75.2 fps
with p95 15.3–18.4 ms, max 21.1–23.6 ms and `over22` 0–1 per sample, not a
flat 60.54–60.57 fps / 16.51 ms limiter. That session sat in an ordinary
64–75 fps uncapped host state. One wording error in the record (corrected):
"+0.450 ms ... above the session resolution (80% floor 0.518 ms)" — 0.450 is
**below** 0.518, even though the CI excludes zero and 6/6 pairs are slower.
Also "one extra 1,408-triangle mesh and one extra MultiMesh draw filling the
frame" — at the gate there are two extra draws (crown mesh + crystal
MultiMesh), as the record's own table shows (352 → 354).

**Host state now.** Own `qa_361_vsync_diag.gd` at 20:20 UTC, just before the
cycle: default 115.72 fps (8.642 ms, p95 11.04, max 14.06), vsync off 111.91,
reassert 113.46, borderless fullscreen 119.73, exclusive 126.50, windowed
1280×720 188.32 — the host is uncapped. Both sessions are uncapped; neither is
in the Radeon Chill 60.5 Hz cap or in a ~60 fps state.

**Own paired rerun** (same `qa_364_peaks_cycle.gd` copied into the clean old
extract; same protocol: one discarded warm-up run per tree, then old-1, new-1,
new-2, old-2, old-3, new-3, new-4, old-4, old-5, new-5, new-6, old-6; Low
1080p, 150 frames per sample, warm cache, `vsync=0`, `max_fps=0`, focused
`true`, refresh 120 in every sample; **0 retries, all 12 runs valid**; host
CPU 6–37%, memory 336–338 MB; cache `cold=false` old 2,122 imported / new
17,682 imported, shader 279 both):

| Stand | Tree | fps mean (range) | ms mean (range) | p95 range ms | max max ms | draws / prims |
| --- | --- | --- | --- | --- | --- | --- |
| arrival (0, 32) | old | 70.92 (62.4–76.2) | 14.168 (13.12–16.03) | 15.66–18.04 | 23.54 | 436 / 807,909 |
| arrival (0, 32) | new | 73.80 (69.7–76.0) | 13.560 (13.16–14.35) | 15.41–16.91 | 22.54 | 437 / 809,305 |
| gate (0, 21) | old | 77.00 (71.8–79.1) | 13.000 (12.64–13.93) | 15.27–16.76 | 22.02 | 352 / 798,028 |
| gate (0, 21) | new | 75.20 (73.7–77.4) | 13.302 (12.92–13.58) | 15.66–16.59 | 22.15 | 354 / 799,772 |

| Stand | New − old blocks (ms) | Mean | SD | 95% CI (t₅) | 80% floor | New slower |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| arrival | −0.330, −0.440, +0.180, −0.980, +0.420, −2.500 | **−0.608** | 1.049 | [−1.709, +0.492] | 1.495 | 2/6 |
| gate | −0.350, +0.480, +0.220, +0.600, +0.550, +0.310 | **+0.302** | 0.350 | [−0.066, +0.669] | 0.499 | 5/6 |

**Is the gate +0.450 ms real?** The sign and size reproduce: 364 got +0.450 ms
with 6/6 slower and CI [+0.069, +0.831]; own got +0.302 ms with 5/6 slower
(only pair 1 was faster, old gate 71.8 vs new 73.7) and CI [−0.066, +0.669].
So a small real gate cost of about +0.3–0.45 ms (≈2–3% of a 60 fps frame) is
supported by both sessions, and it is consistent with the added geometry. But
neither session resolves it above its 80% floor (0.450 < 0.518; 0.302 <
0.499), and own CI includes zero; 364's CI excluded zero only because its
session was tighter. It is fair to call it "a small cost, below the 80% floor,
probably real". At arrival there is no detectable cost: 364 +0.017 ms (1/6),
own −0.608 ms (2/6, CI includes zero); the new tree was faster in the own
session, which is host drift (old-6 arrival fell to 62.4 fps).

**Floors and aim.** 45 fps floor (22.22 ms): held in all 12 own runs, lowest
mean 62.4 fps (old arrival); new minima 69.7 fps arrival, 73.7 gate. `over22`
frames per 150: own arrival 3 old + 3 new (pair 6 old had 2), gate 0 + 0;
max 20.36–23.54 ms. 364's 12 runs also held the floor (min 64.6 fps). 75 fps
aim (13.33 ms): host-dependent, not a stable property. In the 364 session the
new tree reached it 0/6 at both stands (old arrival 0/6, old gate 1/6 at
75.2 fps). In the own faster session the new tree reached ≥75 fps 2/6 at
arrival (76.0, 75.2) and 3/6 at gate (77.4, 75.8, 75.5); old reached 2/6 and
5/6. Neither session is the 60.5 Hz cap or a ~60 fps state, so the 75 aim
cannot be judged as "met" or "not met" from these two runs; the new tree is
comfortably above the 45 floor.

**What the cost is.** Own frame probe: `PeaksSummitCrown` 1 mesh, 1,408 tris;
`PeaksStarCrystals` 336 × 16 = 5,376; added **6,784** authored tris; old
`PeaksDressKerb` 29 cubes × 12 = 348 removed → **net +6,436 authored triangles**,
exactly the record's ledger. Renderer `TOTAL_PRIMITIVES_IN_FRAME` deltas match
the counter convention (a MultiMesh's mesh triangles counted once per draw, not
per instance): arrival/far/east/west **+1,396** = 1,408 + 336 − 348; gate
**+1,744** = 1,408 + 336 (kerb out of view). Draws: cycle arrival +1
(436 → 437: crown + crystal − kerb), cycle gate +2 (352 → 354: kerb not drawn
there); views show +1 draw at every stand (e.g. gate 317 → 318 with +1,744
prims — a different gate camera lets one more extra draw/cull change appear).
No hidden light, material, script or per-frame job is added (both nodes have
0 scripts; `_add_peaks_read_364` runs once in `_ready`).

## 6. Checks, probes, credits and licence

Own runs on committed `cc3a2f3` with the 364 probes unchanged:
`qa_364_peaks_check` **43/0, 13 s** — reproduces `AUD364_CHECK cam=(1.0, 0.0,
34.0) view=(1152.0, 648.0) right_top=(754.1, 172.9) left_top=(541.2, 190.9)
crown_bb=(20.72, 10.76, 7.7)`, `star crystal cluster measures 1.34 m wide and
1.84 m tall`, nearest 2.33 m (lantern), 0 hits on 32 probes, walk z 30.00 →
24.90; `qa_364_peaks_views` **11/0, 20 s** (old and new);
`qa_364_peaks_cycle` **0 failures** on each of 12 own runs; own `qa_365_frame`
and `qa_365_dump` **2/0** each (windowed and headless). All four 364 probes
end `_complete()` on their last line and are not suite entries
(`tools/qa/run_suite.sh` unchanged in the diff; no `qa_364` listed). As in 363
they should not be added silently: they are windowed look/perf probes, and the
cycle needs an old-tree extract plus analyzer.

**364's own clean suite** is back-level and matches: 76 logs, 3,461 `^PASS`,
0 `^FAIL`, `version_stamp` 9/0, `third_person` 53/0, `reachability` 128/0
(`REACH327_SUMMARY taken=126/126 failures=0`), `bridge_cross` 8/0,
`ground_sites` 50/0, `art_style` 44/0; summary file
`godot/build/qa/364-peaks/suite-summary.txt`: `suite run 2026-12-16 20:07:34
UTC commit=d1c3fbefe38ee91c06b4f46cdc76cd17801dccc2 tree=clean entries=76
pass-lines=3461 fail-lines=0 exit=0 verdict=SUITE PASSED`. Commits after
`d1c3fbe` (`cc3a2f3`) change only records/checkpoints.

**Credits / licence.** `godot/ASSET_CREDITS.md` "Project-generated Peaks read
pass (piece 364)" has original-work source (Blender 4.5.3, primitives only),
author (Starlight Hollow project, kidseib2), MIT licence and link, both GLB
SHA-256, byte/tri/surface counts, covered parts, kerb removal, unchanged
existing work and no third-party material. `docs/licence-audit.md` row 91 has
item, author, licence, verdict `fine` and references to credits, both GLBs,
builder and runtime. Numbers corrected in this audit: crystal bounds
1.38 × 1.77 → **1.34 × 1.84 m (top 1.77 m above origin)**; the builder
docstring note; and the crown/peak wording in the 364 record (plus §5 cost
wording and §4 far/star-crystal note).

## 7. Clean-tree suite

Run on the clean committed tree `2fcdfa8` (probes and this record committed;
`git status` empty before start and at summary time), with the brief's command
`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1
-Out build/qa/365-audit/suite-clean`; log and summary under
`godot/build/qa/365-audit/suite-clean/`:

```
suite run 2026-12-16 20:59:06 UTC
commit=2fcdfa80a895a3df24bb1875bf0e334f12606f28
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Recounted from the 76 logs: 3,461 `^PASS` lines, 0 `^FAIL` lines, script exit
0. Sub-gates in this run: `version_stamp` 9 PASS / 0 FAIL, `third_person`
53/0, `reachability` 128/0 (`REACH327_SUMMARY taken=126/126 failures=0`),
`bridge_cross` 8/0, `ground_sites` 50/0, `art_style` 44/0, `game_feel` 43/0.
The only log with a `SCRIPT ERROR` is the designed `guard_fixture.log` (1
expected failure, exit 1). Totals are unchanged from the 364 baseline, as
expected: this audit added no suite entry. The final docs-only commit after
this suite changes only `docs/qa/364-peaks-look.md` wording (line wrap) and this
section.

## Could not prove

- No child or human playtest, no audio listening, no controller/touch hardware.
- Look numbers come from stills with animated foliage; colours vary ±1–2
  between processes; structure/mean/near are stable to 0.003.
- Flicker/aliasing of thin snow tips / faceted crystals was not measured;
  single frames cannot show it. The "reads as Peaks" judgement is a
  composition judgement from ten stills.
- Only a single host (ASUS ROG Ally), one warm-cache state, one preset (Low
  1080p), 150 frames per sample. No GPU timer, no cold cache, no other preset.
- The gate cost is below the 80% floor in both sessions; own CI includes zero.
- The 75 fps aim is host-dependent: 364's session put new below 75 at both
  stands (0/6), own faster session put new above 75 in 2/6 arrival and 3/6 gate
  runs; it cannot be claimed as met or not met from these sessions.
- Builder rebuild: crystal GLB byte-identical; crown GLB geometrically
  identical but index order differs (not byte-reproducible).
- Headless MultiMesh instance transforms read back as identity; only the
  windowed probes verify placements. 364's dump did not verify placements.
- No export, packed build, seal or CI run; version stays `godot-alpha.11.67`.

## What the next fix should do (if anything fails)

1. **Written corrections (done here):** 364 record and credits crystal bounds,
   builder note, real peak-top pixels, the "above the session resolution"
   wording, gate draw wording, and the arrival star-crystal note.
2. **Check probe constants (optional, code untouched here):** replace the
   hand-typed `CROWN_RIGHT_PEAK` / `CROWN_LEFT_PEAK` constants with the actual
   highest mesh vertices (or compute them from the GLB arrays) so the pixel
   check names real peaks; the pass/fail result would not change (both actual
   peaks are inside the frame with wide margins). Note the −x peak is the
   taller one (10.236 m) and the +x peak top is 9.960 m.
3. **Cost/75 aim:** no art rollback needed. The gate cost is small (~0.3–0.45
   ms) and below the 80% floor in both sessions; the 45 floor holds. If the
   75 fps aim matters, measure on a host state where the old tree is stable
   above 75 fps (own old gate 71.8–79.1, arrival 62.4–76.2) rather than
   declaring it met or not met from a drifting session.
4. **No art, prop, pickup, find, collider, ceiling, pin or runtime change** is
   needed on this evidence.
