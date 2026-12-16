# 359 — Independent audit of the 358 Cove fix

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `9541e49` (clean), version `godot-alpha.11.67`.  
Audited record: `docs/qa/358-cove-fix.md`; earlier records `docs/qa/357-audit.md`
and `docs/qa/356-cove.md`.  
No version bump, export, seal, art-direction change or prop move. All numbers
below are from this audit's own runs; 358's numbers are quoted only as claims to
test.

**Method.** Tracked audit probes: `godot/tools/qa/qa_359_scene.gd`,
`qa_359_look.gd`, `qa_359_sea_cycle.gd`, `qa_359_vsync_diag.gd`; fixtures
`qa_359_fixture_guarded.gd`, `qa_359_fixture_unguarded.gd`,
`qa_359_fixture_check_fail.gd`, `qa_359_fixture_early_exit.gd`; design and
analyzers under `godot/tools/qa/359/`.

Three clean `git archive` extracts: **B** `f2750c8` (pre-356),
**C** `aa4f0a9` (356 after; its game tree is identical to the 357 audit commit
`01c2ffc`, which differs only by `docs/qa/357-audit.md`), and **A** `9541e49`
(358 HEAD). Each extract received the same warm `.godot` cache from the audit's
own clean suite (21,084 cache files, 17,190 imported, 274 user shader-cache
files) and the same `qa_base.gd`, perf, views and positions probes copied from
HEAD. Every timing run logged `cold=false`, the same cache counts and one cache
variant; host CPU load/memory was logged at run start and around each stand.

The host is an **ASUS ROG Ally RC71L** (AMD Radeon Graphics, driver
32.0.32015.14001, 1920×1080 at 120 Hz, AC connected, Windows power scheme
"Silent", Armoury Crate and Radeon Software running). Engine Godot 4.7.2
forward_plus/d3d12, Low preset, 1920×1080 window / 1152×648 viewport.

## Verdicts

| # | Claim | Verdict |
| --- | --- | --- |
| 1 | Sea cost recovered; residual +0.258 ms; sea on/off near zero | **PASS WITH CORRECTION** — residual is real and repeatable, but our clean run measures **+0.345 ms** (not +0.258); sea on/off is near zero (**−0.038 ms**), old shader **+0.620 ms** |
| 2 | Unshaded, cull_disabled, one sine, small glint | **PASS WITH CORRECTION** — technical claims true; fog and tonemap/exposure still apply; depth/back-face fine; ramp reads; the sea is visibly darker/flatter than 356 (red 13–24%, green 7–9% lower), so "a few percent darker" is understated |
| 3 | Arrival/harbour record corrected, art not; sea reads only from shore/strands | **PASS WITH CORRECTION** — correcting the record is the right call and no art change is needed, but "sea is not in frame" / "no sea visible" is false: thin sea slivers are in frame at both arrival (433 px, 0.05%) and harbour (4,304 px, 0.47%) |
| 4 | Positions probe fixed; completion guard now fails crashed probes | **FAIL** — positions fix works (11/0, exit 0, 199 lines, 0-line diff), but the guard is **opt-in only**; a generic crashed probe still prints 0 failures, exits 0 and the runner reports `ok` |
| 5 | Shadow check covers MultiMeshInstance3D, 9 nodes, all off | **PASS WITH NOTE** — true of the live scene (3 mesh + 6 multimesh); the check only reads `cast_shadow`, renders no shadow map and does not test Medium/High presets |
| 6 | Lighthouse and GLB rebuild wording; assets unchanged | **PASS WITH CORRECTION** — GLB wording and untouched assets confirmed; 356's lighthouse sentence had rounded 7.74/3.37 and wrongly named "jetty lamp/posts" (real tallest new prop is CoveNetPoles); corrected here |
| 7 | Nothing else moved | **PASS** — positions/RNG/children diff 0 across B/C/A; content and runtime blobs unchanged except a comment and the sea shader; all 107 GLBs unchanged; exposure/fog pins unchanged |
| 8 | Clean suite 75/3459/0; reachability 128/0 | **PASS** — own clean suite on committed `9541e49`: 75 entries, 3,459 PASS, 0 FAIL, exit 0, tree clean; reachability is 128 checks = 120 pickups + 6 finds + boot + summary |
| 9 | 60.5 Hz present cap unexplained | **PASS WITH CORRECTION** — logged honestly, cause still unknown; the host is the target ROG Ally and the cap hits default vsync and all probes intermittently, so it **can** touch the child's build on this device while active |

---

## 1. Shore cost, residual and sea-on/off

**Pre-registered design** (`godot/tools/qa/359/DESIGN.txt`; run copy in ignored
`godot/build/qa/359-perf/`, written 11:58:11Z before any timing run): 4 discarded warm-ups A,B,B,A; 6 paired blocks
AB/BA/AB/BA/AB/BA; paired A−B ms; t(0.975,5)=2.570582; 80% floor
1.4248×SD; cap rule declared before runs (fps 60.0–61.0, ms 16.20–17.00,
max ≤18.0 invalidates a run and repeats its slot/order; checks, script errors,
vsync/max_fps and equal cache also invalid).

**Original P1 as pre-registered was uninformative.** It had 6/6 blocks valid
by the cap/checks/cache rule and 0 capped runs, but two blocks contained clear
host-interference outliers that the pre-registered cap rule did not exclude:
slot 3 (B arrival 73.4 fps, A arrival 79.2 fps, B shore 80.6 fps) and slot 6
(B shore 46.4 fps, mean 21.55 ms, max 31.47 ms, over22=70; B arrival max
30.96 ms). As pre-registered P1 shore A−B was **−2.615 ms** (SD 5.302,
CI [−8.179, 2.949], floor 7.555, 3/6), uninformative. No run was dropped
post hoc from that formal result.

**Addendum 1** (declared 12:42:30Z, before replication): a block is invalid if
either run has any stand with `fps_mean < 80.0` or `over22 > 5` or
`ms_max > 22.0`, in addition to the cap/checks/cache rules; repeat slot/order.
The formal P1 replication (**P1s**) and formal P2 (**P2s**, original P2 aborted
before any measured block by an audit script edit) used this rule. Both had
exactly one cache variant and no capped runs in accepted blocks.

### P1s — A `9541e49` (358) vs B `f2750c8` (pre-356)

| Stand | B fps / ms | A fps / ms | Paired A−B ms (95% CI) | SD / 80% floor | A slower | fps change |
| --- | --- | --- | --- | --- | ---: | --- |
| arrival | 98.20 / 10.185 | 96.02 / 10.415 | **+0.230 [0.166, 0.294]** | 0.061 / 0.087 | 6/6 | −2.18 (−2.22%) |
| shore | 123.77 / 8.080 | 118.73 / 8.425 | **+0.345 [0.176, 0.514]** | 0.161 / 0.229 | 6/6 | −5.03 (−4.07%) |

Shore blocks: +0.440, +0.280, +0.170, +0.430, +0.570, +0.180 ms. Host start
12–31%, per-stand CPU 7–40% (no correlation with the sign of the difference);
draws 79→86, prims 664,430→673,030 at shore. Arrival draws 389–390→398–399,
prims 802,204–803,632→811,858–813,286.

### P2s — A `9541e49` (358) vs C `aa4f0a9` (356 after)

One attempt excluded by the addendum rule: slot 1 attempt 1 A ran 46.0/45.9
fps at both stands; slot 1 attempt 2 was valid; all other blocks valid first
try.

| Stand | C fps / ms | A fps / ms | Paired A−C ms (95% CI) | SD / 80% floor | A slower | fps change |
| --- | --- | --- | --- | --- | ---: | --- |
| arrival | 96.50 / 10.362 | 96.72 / 10.338 | **−0.023 [−0.159, 0.112]** | 0.129 / 0.184 | 2/6 | +0.22 (+0.22%) |
| shore | 111.67 / 8.953 | 120.37 / 8.310 | **−0.643 [−0.719, −0.568]** | 0.072 / 0.102 | 0/6 | +8.70 (+7.79%) |

Shore blocks: −0.670, −0.740, −0.580, −0.660, −0.540, −0.670 ms. Both builds
had 86 draws / 673,030 prims at shore. Arrival C 96.50 fps vs A 96.72 is no
change within noise.

### Cycling attribution (A extract, one process, shore)

Six valid permutation rounds first try (0 rejects, 0 invalid samples; 24
samples including warm-ups), fixed probe with p95/max printed in ms and the
same host-interference rule (Addendum 2, 13:14:00Z).

| Mode | fps mean | ms mean (range) |
| --- | --- | --- |
| N = exact 356 lit shader | 113.20 | 8.837 (8.77–8.93) |
| C = 358 unshaded shader | 121.67 | 8.217 (8.17–8.26) |
| H = sea node hidden | 121.18 | 8.255 (8.19–8.32) |

| Pair (positive = first slower) | Mean ms [95% CI] | SD / floor | Count |
| --- | --- | --- | --- |
| N − C | **+0.620 [0.545, 0.695]** | 0.072 / 0.102 | 6/6 |
| C − H | **−0.038 [−0.066, −0.011]** | 0.026 / 0.038 | 0/6 |
| N − H | **+0.582 [0.489, 0.675]** | 0.089 / 0.126 | 6/6 |

### Plain answers

- **Is the surviving residual real and repeatable?** Yes. P1s gives **+0.345 ms**
  (95% CI 0.176–0.514), 6/6 blocks, above its 0.229 ms 80% floor. It is larger
  than 358's +0.258 ms (whose CI 0.044–0.472 sat below its 0.291 ms floor), but
  the sign, 6/6 consistency and magnitude are the same story. The residual is
  real in our run and is the rest of the 356 pass (one extra draw call for the
  coast pass plus the eight props), not the lit sea shader.
- **Is sea on/off now near zero?** Yes. C−H is **−0.038 ms** (new sea is 0.038 ms
  faster than hidden, 6/6; 95% CI −0.066 to −0.011). That is near zero, well
  below the old shader's cost. The old shader cost N−C is **+0.620 ms**, and
  N−H is +0.582 ms. P2s independently measures 358 vs 356 at **−0.643 ms**, so
  the 356 pass's shader cost is recovered; 358's 0.630 ms recovery and 0.000 ms
  C−H are confirmed in magnitude (our C−H is 0.038 ms, not exactly 0.000).
- **Recovered fraction.** Our paired numbers put the 356 drop at
  0.643 + 0.345 = **0.988 ms**; 358 recovers **0.643 ms (65%)**, leaving
  +0.345 ms. 357's 0.888 ms was on the earlier run; the story is unchanged.
- **Detection floor.** P1s shore 0.229 ms (80% power), P2s shore 0.102 ms,
  cycle N−C 0.102 ms, C−H 0.038 ms. The 0.258 ms claimed by 358 was below its
  own 0.291 ms floor, so 358 could not formally resolve its residual; our run
  can and resolves it at +0.345 ms.
- **Arrival.** P1s shows +0.230 ms vs pre-356 (6/6), P2s shows −0.023 ms vs 356
  after: the arrival cost arrived with the 356 pass and is unaffected by the
  358 shader. 358's arrival +0.222 ms did not repeat in our P2s (no change).

## 2. Shader audit

**Facts from the live scene** (`qa_359_scene.gd`, 23/0): `CoveSea` at y =
−1.5000, 672 vertices / 672 triangles, AABB 500×500 m; material `ShaderMaterial`
on `res://world/cove_sea.gdshader` (SHA-256 `3ebda8b6…`); code contains
`unshaded`, `cull_disabled`, one `sin(`, one `smoothstep`, no
`depth_draw_never` / `depth_test_disabled`, no `fog_disabled`, no blend, no
`ALPHA`, no `discard`. `AUD359_SEA … unshaded=true cull_disabled=true
depth_mode=false fog_disabled=false blend=false alpha_code=false discard_code=false
sin_count=1 smoothstep_count=1`.

**Depth and culling.** Default opaque depth write/test stays on; the sea is
occluded by terrain (arrival/harbour show only slivers; terrain in front is
never overwritten by sea). `cull_disabled` produces no visible back-face
artefact in any of the five stands; the camera is above the flat ring; no holes
or underside faces are visible.

**Fog and tonemap/exposure.** Same-process frozen stills at the three sea stands
(`qa_359_look.gd` 35/0; animation baseline 0 px at arrival, shore, strand-east
and strand-west, and 96 px / 0.01% at harbour in the final run; threshold sum
|ΔRGB| > 24):

| Stand | Band | cur RGB | old356 RGB | cur no-fog changed / mean Δ | old no-fog changed / mean Δ | cur exposure 1.50 changed / mean Δ | old exposure changed / mean Δ |
| --- | --- | --- | --- | --- | --- | --- | --- |
| shore | near | 188.1, 248.3, 237.1 | 195.9, 254.3, 227.9 | 0 / 0.0 | 0 / 0.0 | 100% / 21.9 | 100% / 23.6 |
| shore | mid | 105.9, 218.6, 216.5 | 125.1, 235.1, 216.1 | 0 / 0.0 | 0 / 0.0 | 100% / 31.3 | 100% / 29.0 |
| shore | far | 75.4, 153.5, 184.2 | 110.1, 178.3, 193.0 | 57.0% / 17.3 | 28.9% / 11.2 | 100% / 30.9 | 100% / 34.8 |
| strand-east | near | 122.5, 227.5, 219.5 | 136.1, 241.2, 216.4 | 0 / 0.0 | 0 / 0.0 | 100% / 30.3 | 100% / 27.7 |
| strand-east | mid | 85.2, 200.1, 208.5 | 112.8, 218.1, 210.6 | 0.1% / 8.3 | 0 / 0.0 | 100% / 33.1 | 100% / 32.6 |
| strand-east | far | 76.6, 145.3, 179.5 | 111.5, 168.5, 186.8 | 74.7% / 17.1 | 34.2% / 11.7 | 100% / 30.2 | 100% / 34.5 |
| strand-west | near | 166.8, 242.4, 232.2 | 181.5, 250.9, 230.2 | 0 / 0.0 | 0 / 0.0 | 100% / 24.1 | 100% / 22.6 |
| strand-west | mid | 88.6, 204.6, 210.0 | 117.1, 222.1, 211.9 | 0 / 0.0 | 0 / 0.0 | 100% / 33.2 | 100% / 32.5 |
| strand-west | far | 76.2, 146.2, 180.5 | 113.1, 169.9, 188.1 | 75.5% / 16.4 | 31.9% / 11.0 | 100% / 30.3 | 100% / 34.8 |

So `unshaded` **still receives distance fog and the same tonemap/exposure**:
fog changes only the far band (near/mid 0%, far 57–75% of sea pixels; old356
far 29–34%), and exposure 1.50 changes 100% of sea pixels with similar mean
deltas for current (21.9–33.2) and old356 (22.6–34.8). The far sea does not pop
or read flat at the horizon; it receives more visible fog change than old356
because its base is darker. No fog/exposure regression.

**Colour ramp.** Sea-pixel masks (current vs hidden, frozen stills): shore
125,779 px (13.65%), strand-east 77,607 (8.42%), strand-west 99,120 (10.76%).
Band means show pale foam near (shore 188,248,237; strand-east 122,228,220;
strand-west 167,242,232), bright shallow turquoise mid (106,219,217; 85,200,209;
89,205,210), teal-to-deep blue far (75,154,184; 77,145,180; 76,146,181).
Pixel classes present: shore foam 52,888 / shallow 72,770 / deep 53,877;
strand-east 2,396 / 75,135 / 55,268; strand-west 17,466 / 81,593 / 66,371.
The ramp still reads as required.

**Look vs 356.** Current sea mean RGB vs old356: shore 128.8,210.0,214.6 vs
148.3,225.0,213.6; strand-east 89.6,184.3,199.4 vs 117.2,203.4,202.4;
strand-west 101.3,188.4,202.5 vs 130.2,206.5,206.0. That is red **13–24%**
lower, green **7–9%** lower, blue within 1.7% either way (shore 0.5% higher;
east/west 1.5–1.7% lower); 92,832 (73.8%), 67,843 (87.4%) and 81,410 (82.1%)
of sea pixels changed >24 (mean abs 17.9–21.4). Side by side
the 358 sea is darker and flatter (one ripple direction, no specular glints;
old had crossed ripples and brighter shallow water). It still reads as pale
foam, bright turquoise and deep blue and keeps fog/exposure, so this is a
**modest tone/flatness regression, not a broken or flat-horizon look**. 358's
"a few percent darker in red/green" is understated.

Separate fresh-process views stills (11/0 each) change as expected but include
animation/run noise: before→after356 arrival 6,685 px (0.73%), harbour 17,266
(1.87%), shore 150,902 (16.37%), strand-east 80,698 (8.76%), strand-west
104,270 (11.31%); after356→after358 arrival 2,247 (0.24%), harbour 6,297
(0.68%), shore 93,175 (10.11%), strand-east 69,165 (7.50%), strand-west 83,483
(9.06%). The frozen same-process masks above are the authoritative sea isolation.

## 3. Arrival and harbour: record corrected, art not

Frozen sea masks (current vs hidden; animation baseline 0 px at arrival, shore,
strand-east and strand-west; 96 px / 0.01% at harbour in the final frozen run,
non-sea noise spread across the frame):

| Stand | Sea pixels | % frame | bbox (1280×720) | What is in frame |
| --- | ---: | ---: | --- | --- |
| arrival | 433 | 0.05% | 1021,372..1271,379 | thin 8-px-high sliver low on the east side |
| harbour | 4,304 clean (4,390 with noise) | 0.47% (0.48%) | 148,109..1233,135 sea-only | thin 27-px-high distant horizon strip |
| shore | 125,779 | 13.65% | 0,45..1279,352 | sea bands + foam line |
| strand-east | 77,607 | 8.42% | 82,17..1279,246 | sea bands + foam |
| strand-west | 99,120 | 10.76% | 5,53..1106,215 | sea bands + foam |

The harbour animation baseline noise did not exist in the earlier clean frozen
run (which measured 0 px baseline, 4,304 px sea and bbox 148,109..1233,135);
the final stills' raw hide-sea diff is 4,390 px (0.48%), which includes that
non-sea animation noise. The clean run put the sea sliver in a thin horizon
strip at x 148–1233, y 109–135; the final stills' raw bbox spans the frame only
because of the noise.

There is **no sea band, foam line or coast behind the lighthouse** at arrival
(confirmed by own stills), and the arrival still reads as sky, hills, lighthouse
and small lower harbour pieces. But the record is not exactly "sea is not in
frame": a thin sliver is visible at arrival and a thin distant strip at harbour.
358 contradicts itself: section 7 says harbour shows "thin distant sea slivers",
while section 9 says "No sea visible at the arrival or harbour stand"; 356
section 2 says "the sea is not in frame" at both. Own stills confirm slivers at
both; "the sea reads as coast only from shore and both strand stands" is
defensible (0.05% and 0.47% are not a reading sea band), "not in frame" is not
literal.

**Recommendation.** Correcting the record was the right call for the child
rather than raising water or reshaping the rise (would risk existing props,
stations, walk lines and heights, and is new art direction). Keep the art. Fix
the wording to "no sea band/coast behind the lighthouse; a thin sliver remains
at arrival (0.05%) and a thin distant horizon strip at harbour (0.47%)". If a
future pass wants a real coast vista at arrival, that is a deliberate new art
direction, not a 358 fix.

## 4. Positions probe and completion guard

**Old crash.** In `01c2ffc`, line 121 was
`var secret := island.secrets[i] as Node3D`; `island.secrets` is a `Dictionary`,
so index `0` raised `SCRIPT ERROR: Invalid access to property or key '0' on a
base object of type 'Dictionary'.` at line 121. The old log ends
`QA qa_356_cove_positions: 3 check(s), 0 failure(s)` and exit 0 after 169
`POS356_*` lines.

**Fixed probe.** Own runs on clean extracts B, C and A: **11 checks / 0
failures, exit 0, 199 `POS356_*` lines** each. Diff of B vs C and C vs A is
**0 lines**; the first 169 lines diff **0** against the old good extract. New
lines cover 3 secrets, 1 find at `(14.0000, 0.8310, 6.0000)` untaken, 3 curios,
1 portal at `(0.4557, 46)`, lantern `(1.0054, 36)` point `(0.4557, 36)`
lit=false, 8 stations, 4 friends, beachcomber, landmark and shard; `POS356_ZONE
zone=cove children=47 rng_state=-2905092805382076337` is unchanged. Cove has no
`fun_pass` stream, so no pickups print there. Numbers are real, not zeros.

**Guard.** `qa_base._run()` calls `_scenario_completed()` after `await
_scenario()`; the default returns `true`, and only
`qa_356_cove_positions.gd` overrides it (completion flag set on its last line).
Own throwing fixtures:

| Fixture | Behaviour | Result |
| --- | --- | --- |
| guarded (overrides hook) | script error at line 18 | `ERROR: FAIL: the probe reached its own end…`, 3 checks / 1 failure, **exit 1**, runner FAIL |
| unguarded (no override) | script error at line 11 | 2 checks / **0 failures**, **exit 0**, runner **`ok`** |
| explicit failed check | `_check(false, …)` | 3 checks / 1 failure, exit 1, runner FAIL |
| intentional early exit | returns early on purpose | 2 checks / 0 failures, exit 0, runner ok |

So the guard works only when a probe opts in (the positions probe does), and it
does not break early-exit probes. A generic crashed probe **still** reads as
clean/pass in the suite summary. 358's private proof probe opted in, so it did
not test the generic case; the record's "A crashed probe no longer reads as
clean" is too strong. The suite is still 75/3459/0 with the hook in place.
**Verdict: positions PASS; guard FAIL as stated.**

## 5. Shadow check

Live scene (`qa_359_scene.gd` 23/0; `qa_356_cove_check.gd` 90/0, exit 0):
`COVE356_SHADOW geometry_nodes=9 mesh_nodes=3 multimesh_nodes=6
all_shadow_off=true`. The 9 nodes are `CoveSea` (Node3D + 1 MeshInstance3D),
`CoveRowboat` (1), `CoveJetty` (1) = 3 mesh; `CoveRockShelves` (22),
`CoveSeaRocks` (29), `CoveStrandDriftwood` (11), `CoveStrandWeed` (11),
`CoveStrandShells` (11), `CoveNetPoles` (4) = 6 MultiMeshInstance3D. Every
geometry node has `cast_shadow == SHADOW_CASTING_SETTING_OFF`; the claim is true
of the actual scene.

**Cannot see:** it reads the `cast_shadow` property only; it does not render a
shadow map or check shadow pixels. It runs at Low where
`VideoQuality.SHADOWS["low"] = false`; Medium/High enable directional shadows
(`SHADOWS["medium"]/["high"] = true`), and the check does not test those
presets or light `shadow_enabled` state. It does not check pre-existing Cove
props, terrain, other casters, blob/decals, or whether a shadow is visible from
the child's camera; it also does not check individual MultiMesh instance
shadow flags (the node property covers all instances).

## 6. Wording fixes and assets

**Lighthouse.** 358 record §5 gives exact 7.737586 m vs 3.3725 m (margin
4.37 m rounded) and says pre-existing sky, portal-title and beacon-beam meshes
reach higher. Our scene measurements: lighthouse at `(0, 0.562336, 14)` (foot
0.562336, terrain 0.562336), **top 7.737586 m**, above-foot 7.175250 m; tallest
new prop **CoveNetPoles top 3.372500 m**, margin **4.365086 m** (4.37 m
rounded). Pre-existing taller meshes: `HourStars` 47.9560 (hidden), sky-static
hills e.g. `sky-static5` 35.0765 (hidden) / visible `sky-static4` 24.5443,
`TitleFrame` 11.8857 and `TitlePlate` 11.5757 (visible), and the landmark beacon
beam `…/@MeshInstance3D@3242` **13.630336 m** (hidden while
`beacon_active=false`); 270 pre-existing geometry nodes have AABB tops above
the lighthouse (including unnamed hidden star meshes at 52.50 and 48.50 m). 356's lighthouse sentence had rounded 7.74/3.37 and wrongly
said "(jetty lamp/posts)" as the tallest new thing (real: CoveNetPoles); fixed
in this audit's record commit to include the exact values and the correct prop.

**GLB rebuild wording.** 356's rebuild paragraph now says only `cove-sea.glb`
matches byte for byte and the other eight differ in index order and tiny UVs
(max UV delta 1.79e-7) while geometry, vertex attributes, triangle sets,
winding, sizes and triangle counts match. Confirmed by the record wording;
not re-rebuilt here.

**Assets.** `check_glb.cjs` on HEAD: all nine Cove GLBs have matching SHA-256,
triangle count, bytes, credits row and 356-doc row; total **5,814 triangles /
496,908 bytes**; builder SHA-256 `e1fb6f68…`; shader SHA-256 `3ebda8b6…`.
All **107** `.glb` blobs under `godot/` are byte-identical between `01c2ffc`
and HEAD (including the nine Cove GLBs). `godot/ASSET_CREDITS.md` changed only
the shader hash note; `docs/licence-audit.md` is unchanged. `godot/VERSION`
unchanged. **Verdict: PASS WITH CORRECTION** (exact wording fixed; claims true).

## 7. Nothing else moved

`git diff --name-status 01c2ffc..HEAD` lists only: `HANDOFF.md`,
`MISSION_STATE.md`, `docs/qa/356-cove.md`, `docs/qa/358-cove-fix.md`,
`godot/ASSET_CREDITS.md`, the four QA probes, `island_runtime.gd` and
`cove_sea.gdshader`. Game runtime files changed are only the comment in
`island_runtime.gd` (lines 3065–3069) and the sea shader; `content.json`,
`storybook_scenery.gd`, `art_style_smoke.gd`, `VERSION` and
`docs/licence-audit.md` have identical blobs.

Live positions on B/C/A are line-for-line identical (199 lines, 0 diff):
`children=47`, RNG `-2905092805382076337`, sea-glass find
`(14.0000, 0.8310, 6.0000)` untaken, lantern point `(0.0000, 0.4557, 36.0000)`
lit=false, portal `(0.0000, 0.4557, 46.0000)`, lighthouse `(0, 14)`, all
secrets/curios/stations/friends/beachcomber/shard/trail rings/cloud puffs.
`aa4f0a9` and `01c2ffc` differ only in `docs/qa/357-audit.md`, so C is the
`01c2ffc` game tree. `content.json` (all pickup/find/trail/portal definitions)
is byte-identical. `art_style_smoke.gd` pins unchanged: `LOOK_EXPOSURE_GL 0.86`,
`LOOK_EXPOSURE_FORWARD 0.96`, `LOOK_FOG_GL 0.0010`, `LOOK_FOG_FORWARD 0.0015`,
`EXPOSURE <= 1.05`. Live Cove environment: fog true, density 0.0005700,
fog_sky 0.100, exposure 0.9600, ambient 0.5600. **Verdict: PASS.**

## 8. Clean-tree suite and reachability

Own suite on committed clean `9541e49` (started before any audit file was
added; tree stayed clean):
`godot/build/qa/359-suite/suite-summary.txt`: `commit=9541e49…`, `tree=clean`,
`entries=75`, `pass-lines=3459`, `fail-lines=0`, `exit=0`, `verdict=SUITE
PASSED`; 75 logs, 3,459 `^PASS`, 0 `^FAIL`, 0 logs with `SCRIPT ERROR`.
Subtotals: `art_style` 44/0, `game_feel` 43/0, `bridge_cross` 8/0,
`ground_sites` 50/0, `version_stamp` 9/0; `reachability` 128 checks / 0
failures; separate `qa_356_cove_check` 90/0 exit 0 and `qa_340_crouch` 94/0
exit 0.

**Reachability truth:** 128 checks = **120 pickups** (3 zones × 40) + **6
finds** = **126 items** (`REACH327_TABLE rows=126`, `REACH327_SUMMARY
taken=126/126 failures=0`) + 1 boot check ("Play button leaves the title
screen") + 1 summary check (`PASS: REACH327 summary: 126/126 taken, 0
failures`). So 126 items and 128 checks are both correct; the brief's 126/126
is the item count, the gate's 128 is item checks plus two non-item checks.
**Verdict: PASS.**

## 9. The 60.5 Hz present cap on the ROG Ally host

Three fresh-process vsync diagnostics on the A extract (after358), shore stand,
120 frames per state, `max_fps=0`, `focused=true`, refresh reported 120, mode 0
windowed 1920×1080:

| Run | default (vsync=1) | off (vsync=0) | off_reassert (vsync=0) | on (vsync=1) |
| --- | --- | --- | --- | --- |
| 1 | 60.9 fps / 16.43 ms | 60.8 / 16.44 | 60.8 / 16.44 | 60.8 / 16.45 |
| 2 | 60.9 / 16.43 | 60.8 / 16.44 | 60.8 / 16.44 | 60.9 / 16.43 |
| 3 | **119.3 / 8.38** | **119.8 / 8.35** | **120.0 / 8.33** | **116.2 / 8.60** |

In capped run 2 (printed in ms after the probe label fix) p95 was 16.94–17.12 ms
and max 17.01–17.50 ms; run 1 showed the same 60.8–60.9 fps / 16.43–16.45 ms
with p95/max printed in seconds before that fix (0.02 s). Run 3 p95 was
10.40–11.54 ms, max 13.85–15.79 ms. The same cap hit the ordinary perf probe
when active (arrival 60.5 fps / 16.53 ms, shore 60.6 / 16.51) and the first
cycling attempt (N/C 60.8–60.9, one H 72.5); it was absent in P1s/P2s accepted
blocks (shore 111–125 fps) and cycle2 (113–122 fps). Host CPU was 14–34% in
both capped and uncapped samples, so it is not simple CPU load. 358's logs
show the same intermittent 60.5 on both builds; capped and uncapped logs both
print `vsync=0 max_fps=0 focused=true screen_refresh=120`.

**What it is not:** project/export settings carry no vsync or max_fps override;
the game requests nothing at 60.8; default `vsync=1` runs at 119.3 fps when the
state is clear; the cap hits both 356 and 358 builds and does not correlate
with the shader or with `vsync=0`. It is ambient host/device present-path
state whose trigger was not identified.

**Can it touch the child's build?** This host **is** the target class: ASUS ROG
Ally RC71L, AMD Radeon Graphics, 1920×1080 120 Hz, Armoury Crate and Radeon
Software running, AC connected, "Silent" power scheme. The child's build opens
the same windowed 1920×1080 mode; if the cap state is active on the device, the
child would present at ~60.5 fps rather than 110–120 (still above the 45 fps
floor, but it hides the 120 Hz headroom). So it **can** affect the child's
build on this ROG Ally while active; it is not proven to be only a QA
measurement artefact. Equally, it is not a 358 regression and is intermittent;
a real on-device play test with active input and other Armoury Crate/Radeon
modes is needed to settle whether it occurs during play. Cause remains open.

---

## Could not prove

- No child or human playtest; no numeric readability score. Look is an adult's
  read of frozen 1280×720 stills.
- No GPU timer, profiler frame split, Medium/High preset, cold cache or other
  hardware. Perf is one host, Low preset, warm cache, two stands, 180 frames
  per stand; cycle is one process, shore, 120 frames per sample.
- No shadow-map render; shadow check reads `cast_shadow` only.
- No export/packed build/seal; no audio listened to. No version bump.
- 60.5 Hz cap cause not identified; no on-device active-input test. It affected
  three audit runs and 358's runs, then cleared without intervention.

## Top two fixes for the next pass

1. **Make the completion guard universal.** A generic crashed probe still
   exits 0 and the runner says `ok`. Make `_scenario_completed()` default false
   (or require each probe to set a completion stamp), have intentional
   early-exit probes explicitly declare it, and add an unguarded-throw fixture
   to the suite so this cannot regress silently.
2. **Pin down the 60.5 Hz cap on the ROG Ally.** It hits the target device and
   even default vsync while active. Test the child's window mode with active
   input, check Armoury Crate/AMD Radeon frame-cap or power features, and
   record the trigger; it can hide half the 120 Hz headroom. (Record wording
   for the thin sea slivers and the real darker/flatter tone is a smaller,
   already-corrected item.)
