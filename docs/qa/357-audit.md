# 357 audit — independent audit of piece 356 (Cove zone pass)

Audit date: 16 December 2026. Repo `StarlightHollow`, branch `godot-development`,
start HEAD = origin = `aa4f0a976a41cac64e1827ecca6492e8d9e11421`, tree clean,
version `godot-alpha.11.67`.

Audit only: this file is the only tracked addition. No art, game, probe, gate,
version, export or seal changed, and `cove_sea.gdshader` was not edited. Private
probes, clean extracts, caches and logs are in ignored `godot/build/qa/357-*`
folders and `C:/Users/error/AppData/Local/Temp/357/` (below, `Temp` means
`C:/Users/error/AppData/Local/Temp`).

## Verdicts

| # | Claim under audit | Verdict |
| --- | --- | --- |
| 1 | Ten stills: the Cove gains a visible coast and reads as its own place; the record's after-still descriptions and "lighthouse tallest thing" | **Partly proven** — shore and both strand stills show turquoise/foam sea, shelves, rocks and strand props; harbour shows rowboat and net poles but the sea itself is hidden behind the rise; arrival is almost unchanged (0.92% pixels) and shows **no sea band**. The record's "sea band fills the horizon behind the lighthouse" is false. The lighthouse is taller than every new prop, but not literally taller than every existing mesh |
| 2 | Nine GLBs are genuine, match credits/licence, and rebuild from the builder | **Partly proven** — all 9 files exist, hashes/sizes/triangles match credits and the licence row, totals 5,814 triangles / 496,908 bytes, and Blender rebuilds give identical geometry, vertex attributes, triangle sets and winding; but only `cove-sea.glb` matches byte-for-byte. The other 8 hashes differ because Blender repeats are non-deterministic in index order and tiny UV values |
| 3 | The Cove position diff from clean extracts is 169 lines each and empty | **Proven**, with a probe defect — both saved 356 logs have 169 `POS356` lines and diff 0; my corrected 214-line probe across clean extracts also diffs 0 at 6 decimals apart from four friend Y idle-bob samples (X/Z identical). But `qa_356_cove_positions.gd:121` crashes on `island.secrets` and section 4 never runs, yet the log reports 3 checks / 0 failures / exit 0 |
| 4 | Sea shader is opaque, writes depth and has no transparency; the shore slowdown has a stated cause | **Proven** — shader is opaque spatial with no blend/depth/alpha modes and no discard; attribution shows the sea ring causes the drop (hiding sea saves 0.662 ms, 95% CI 0.258–1.067 ms, 4/4 runs), mostly its material/shader (0.412 ms versus a standard material, 4/4 runs) plus its one draw and 672 triangles. The other 8 new nodes show no detectable cost |
| 5 | Matched perf pair: shore drop of −7.62 fps (−6.39%) is real; arrival unchanged; 45 fps floor met | **Partly proven** — the drop is real and 6/6 paired blocks agree, and every frame stays under the 45 fps floor. But my clean, equal-cache paired run finds a larger shore drop: 118.23 → 106.95 fps (−11.28 fps, −9.5%, +0.888 ms, 95% CI 0.724–1.053 ms). Arrival shows no detectable change. Shore is still safely above 75 fps (worst run 105.6 fps) |
| 6 | Clean `aa4f0a9` full suite, gates and change scope; lighthouse position/height | **Proven** — my own clean suite on `aa4f0a9` is 75 entries / 3,459 PASS / 0 FAIL / exit 0 / SUITE PASSED; own Cove check 90/0 and crouch 94/0; changed files are only the 356 art, shader, runtime placement, probes, credits/licence and record files; version, content/story, gates, export and seal are untouched; lighthouse is at `(0, 14)`, foot 0.562336, top 7.737586 (7.74) |
| 7 | Full clean-tree suite was run on `b9849ef` and says 75 / 3,459 / 0 | **Proven from saved logs and commit timing** — `godot/build/qa/356-suite2/suite-summary.txt` has `commit=b9849ef`, `tree=clean`, 75 entries, 3,459 pass lines, 0 fail lines, exit 0; 75 logs recounted 3,459 `^PASS` / 0 `^FAIL`. Not rerun by me on `b9849ef`; my own clean rerun is on `aa4f0a9` |

## Commands, setup and logs

| Run | Command | Logs / output |
| --- | --- | --- |
| Clean source extracts | `git archive f2750c8` → `Temp/357/before`, `git archive aa4f0a9` → `Temp/357/after`; each gets the same copy of the project's warm `godot/.godot` after my clean suite (17,160 imported files; 271-file user shader cache) | `Temp/357/{before,after}/godot` |
| Full suite on clean `aa4f0a9` | `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/357-suite` | `godot/build/qa/357-suite/` (75 logs, `suite-summary.txt`); console `Temp/357/suite-console.log` |
| Own Cove check gate | `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/357-cove-check -Scenario tools/qa/qa_356_cove_check.gd` | `godot/build/qa/357-cove-check/qa_356_cove_check.log`; console `Temp/357/cove-check-console.log` |
| Own crouch gate | same with `-Out build/qa/357-crouch -Scenario tools/qa/qa_340_crouch.gd` | `godot/build/qa/357-crouch/qa_340_crouch.log`; console `Temp/357/crouch-console.log` |
| Private position probe, before / after | direct engine call with `STARLIGHT_QA_GRABBER=0 <Godot> --path <extract>/godot --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --script res://build/qa/357-probe/audit357_cove.gd -- <out-dir>` from each extract | `Temp/357/pos-before.log`, `pos-after.log`, `pos-after2.log`, `pos-*.lines`, `pos.diff`; probe copy `godot/build/qa/357-probe/audit357_cove.gd` |
| Own main perf block | `bash Temp/357/perf/run_perf.sh` (4 discarded warm-ups + 12 measured runs, direct engine call with the same scenario flags as `qa.ps1`) | `Temp/357/perf/{DESIGN.txt,progress_main.txt,m??-*.log,analysis.txt}` |
| Own shore attribution | `bash Temp/357/perf/run_attr.sh` (one discarded warm-up `a00-N` + 16 measured runs, 4×4 Latin square, runtime-only toggles) | `Temp/357/perf/{DESIGN.txt,progress_attr.txt,a??-*.log,analysis.txt}`; probe `Temp/357/after/godot/build/qa/357-probe/audit357_attr.gd` |
| GLB checks and rebuilds | Node GLB parser scripts under `Temp/357/{check_credits,compare_glb,compare_orient,outline_models}.js`; Blender 4.5.3 headless rebuild in `Temp/357/rebuild` and `rebuild2` with `tools/blender/build_cove_coast.py` | `Temp/357/rebuild.log`, `rebuild2.log`, `original.sha`, `rebuilt.sha`; comparison outputs cited below |
| Stills and pixel diffs | opened all ten 1280×720 stills as downscaled copies and crops in `Temp/357/view/`; counted changed pixels against before | `Temp/357/view/`; originals `godot/build/qa/356-cove/stills/` |

**Perf design fixed before any timing run.** `Temp/357/perf/DESIGN.txt` was
written at 2026-12-16 09:21 UTC (01:21 local), before the first timing run at
09:42:37 UTC. Main test: B = clean `f2750c8`, A = clean `aa4f0a9`, same warm
cache, 4 discarded warm-ups in order A,B,B,A, then 6 paired blocks in order
AB/BA/AB/BA/AB/BA (6 measured runs per build; each build first in 3 blocks and
second in 3). Primary analysis is the paired within-block difference A−B, 95%
t CI with t(0.975,5) = 2.570582, and an 80%-power detection floor of
1.4248 × SD at alpha 0.05 two-sided. A slower verdict requires the CI to
exclude zero in the slower direction and consistent block signs. The probe
(`qa_356_cove_perf.gd`, sha256
`897212bc2af7aa330ae6ebd01f61a7e913fb379ea3cfed8fc30badd9b10608f8`) is
identical in both extracts; it uses the Low preset, 1920×1080 window /
1152×648 viewport, vsync off, 180 measured frames per stand. Attribution design
was fixed in the same file before launch: after build only, separate probe,
modes N normal / S sea with a standard material / H sea hidden / P the 8
non-sea new nodes hidden, one discarded warm-up `a00-N`, then 4 rounds of the
4×4 Latin square (a01–a16), paired within round with t(0.975,3) = 3.182446 and
80% floor 2.0802 × SD.

## 1. Ten stills — partly proven

All ten stills were opened and read (downscaled copies and crops). Before:
every stand is a pale field with blue-violet frames and haze, with no water.
After:

| Still | Changed pixels / 921,600 | What the after still actually shows |
| --- | ---: | --- |
| `356-cove-arrival` | 8,497 (0.92%) | Almost the same pale frame as before. The small rowboat/net-pole details low on the east side are the only clear change. **No sea band, foam line or coast is visible behind the lighthouse.** |
| `356-cove-harbour` | 20,305 (2.2%) | Rowboat and net poles are visible beside the lighthouse and give a harbour silhouette; the sea itself is hidden behind the rise at this stand. |
| `356-cove-shore` | 151,716 (16.5%) | Turquoise/foam water bands, jetty and coast read clearly. A large pre-existing pale mint landform remains in the centre of the frame. |
| `356-cove-strand-east` | 82,171 (8.9%) | Turquoise/foam sea at the rim, rock shelves, sea rocks and strand props; coast reads. |
| `356-cove-strand-west` | 104,414 (11.3%) | Same family: sea at the rim, rock shelves, sea rocks and strand props; coast reads. |

So the sea and strand art is real and visible from the shore and both strand
stands. The record's arrival description ("A turquoise-to-teal sea band fills
the horizon behind the lighthouse, with a pale foam line at the plateau edge
... the jetty low on the north shore") is **false** for the saved arrival still:
pixel difference is under 1%, and a crop of the horizon shows no sea or foam.
"Harbour skyline" is supported by the rowboat and net poles, not by visible
water. This is still one adult's read of 1280×720 frames, not a child playtest
or a numeric readability score.

## 2. GLBs, credits, licence and rebuild — partly proven

- All 9 GLBs exist in `godot/assets/models/` at the sizes and sha256 recorded
  in `docs/qa/356-cove.md` and `godot/ASSET_CREDITS.md`; total is **5,814
  triangles, 496,908 bytes**. Each has 1 scene node, 1 mesh, 1 primitive,
  1 material and `COLOR_0`; none has images, textures, animations, skins,
  cameras, lights or extensions. Builder sha256
  `e1fb6f68…` and shader sha256 `669463e1…` match the record and credits.
- `check_credits.js` passes all 9 rows, the total line, author/licence line
  (Starlight Hollow project (kidseib2), MIT) and the matching row in
  `docs/licence-audit.md`.
- Blender 4.5.3 headless rebuild exits 0 twice and produces the same file sizes
  and triangle counts. For all 9, JSON/accessors, materials and nodes are
  identical; `POSITION`, `NORMAL` and `COLOR_0` are identical in the same
  vertex order; the oriented triangle sets and winding match with 0 mismatches.
  The only differences are triangle index order and tiny UV noise (maximum
  delta ≤ 1.788e-7; no textures reference UVs).
- **Byte hashes do not rebuild for 8 of 9 files.** Only `cove-sea.glb` has the
  same sha256 as the committed file. The other 8 differ from the committed
  file, and a second independent rebuild also differs from the first for those
  8. So "rebuilt exactly" is false at file-hash level, while the geometry and
  colours are reproducible.

## 3. Position diff — proven, with a probe defect

356's own saved position logs (`Temp/356/before-out/positions/run.log` and
`godot/build/qa/356-positions-after/qa_356_cove_positions.log`) each contain
169 `POS356_*` lines: zone/layer list, 16 trees, 2 ridge rings with 44
instances, and 56 clouds. `diff` is empty; `rng_state=-2905092805382076337` and
`children=47` match on both sides.

My own probe (`audit357_cove.gd`, identical copies in both clean extracts) ran
cleanly on before and after (`exit 0`, 4 checks / 0 failures, no script error)
and prints 214 `AUD357_POS_*` lines covering the same scenery stream plus
pickups, find, secrets, curios, portal, lantern, lessons, friends,
beachcomber, landmark and 16 definition keys. The diff is **0 lines** except
four friend Y values; their X/Z are identical, their definition `at` values are
identical, and a second after run repeats the same Y values. Those Y values
come from the existing idle bob in `island_runtime.gd:_process` line 653:
`friend.position.y = float(definition.friends[i].at[1]) + 0.07 *
absf(sin(time * 2.2 + i)) + 0.7 * sin(PI * friend_hops[i])`, sampled at a
slightly different animation phase; excluding those 4 animated Y lines the
diff is 0.

**Defect in 356's position probe:** `qa_356_cove_positions.gd:121` does
`island.secrets[i]` where `island.secrets` is a `Dictionary`, and both saved
logs end with `SCRIPT ERROR: Invalid access to property or key '0' on a base
object of type 'Dictionary'` at line 121. Section 4 (pickups, secrets, find,
curios, portal, lantern, stations, friends, beachcomber, landmark, shard) never
runs. The probe still reports `3 check(s), 0 failure(s)` and exits 0. The
169-line diff and the scenery counters are valid, and my corrected probe
covers the missing objects (find at `(14, 6)` untaken, lantern at `(0, 36)`
dark, story lines unchanged), but the 356 probe's 3/0 result must not be read
as proof that section 4 ran.

## 4. Sea shader and shore slowdown cause — proven

`godot/world/cove_sea.gdshader` is `shader_type spatial` with
`render_mode cull_disabled, diffuse_burley, specular_schlick_ggx`. It has no
`blend_*` mode, no `depth_draw_*` or depth-test override, no `ALPHA`, and no
`discard`; it writes opaque colour/depth. The fragment stage samples vertex
colour and does three `sin` terms plus a `smoothstep` glint. So transparency,
alpha sorting and depth-blend are not the cause.

Attribution (after build only, shore stand, 180 frames, Low preset; all 16
measured runs exit 0 with 4 checks / 0 failures and the same cache
`cold=false/17160/271`; no frame over 22.2 ms):

| Mode | Runs fps | Mean fps / ms | Draws | Prims |
| --- | --- | --- | ---: | ---: |
| N normal | 111.3, 106.4, 107.0, 110.8 | 108.875 / 9.190 | 86 | 673,030 |
| S sea standard material | 111.5, 113.4, 114.0, 117.0 | 113.975 / 8.777 | 86 | 673,030 |
| H sea hidden | 115.5, 114.8, 119.1, 119.9 | 117.325 / 8.527 | 85 | 672,358 |
| P 8 non-sea nodes hidden | 112.9, 110.7, 110.7, 99.7 | 108.500 / 9.238 | 80 | 665,102 |

Paired within round (positive ms = first-named mode slower; 4 pairs, t3 95% CI,
80% floor):

| Pair | Mean ms diff | SD | 95% CI | Floor80 | First slower | Mean fps diff |
| --- | ---: | ---: | --- | ---: | ---: | ---: |
| N−S (shader vs standard material) | 0.412 | 0.267 | [−0.012, 0.837] | 0.555 | 4/4 | −5.100 |
| N−H (full sea) | 0.662 | 0.254 | [0.258, 1.067] | 0.529 | 4/4 | −8.450 |
| N−P (other 8 new nodes) | −0.047 | 0.649 | [−1.080, 0.985] | 1.350 | 3/4 | +0.375 |
| H−P (sea hidden vs props hidden) | −0.710 | 0.679 | [−1.790, 0.370] | 1.412 | 0/4 | +8.825 |

The full sea ring accounts for about 0.66 ms of the 0.89 ms main shore drop,
with a 95% CI above zero and 4/4 paired signs. Replacing only the sea material
with an opaque `StandardMaterial3D` (same geometry, vertex colours and
primitive count) recovers about 0.41 ms, 4/4 signs, with the 95% CI just
touching zero (−0.012 ms) and an 80% floor of 0.555 ms — consistent with, but
not strictly separated from, noise at 4 runs. The other 8 new nodes have no
detectable cost; mode P hides all 8 but only 6 are in the shore frustum, and
the mode is noisy (one run 99.7 fps), with a 1.35 ms floor. The remaining
~0.23 ms of the main drop is not resolved by this attribution. Cause: the sea
ring's shaded pixel cost plus its one draw / 672 triangles, **not**
transparency or blending and not the harbour/strand prop geometry.

## 5. Matched perf pair — partly proven, shore drop larger than recorded

Main measured runs (all 12 exit 0 with 3 checks / 0 failures; all runs including
warm-ups logged the same cache `cold=false imported_files=17160
user_shader_cache_files=271`, same user dir; `over22=0` in every stand sample):

| Run | Build | Block | Start host | Arrival host (before>after) | Arrival fps / ms | Arrival draws | Shore host (before>after) | Shore fps / ms | Shore draws |
| --- | --- | --- | ---: | --- | --- | ---: | --- | --- | ---: |
| m01-A | A | b1 | 23% | 18>10% | 92.5 / 10.81 | 398 | 18>20% | 106.4 / 9.39 | 86 |
| m02-B | B | b1 | 38% | 34>37% | 91.6 / 10.92 | 389 | 26>15% | 116.8 / 8.56 | 79 |
| m03-B | B | b2 | 41% | 34>42% | 92.3 / 10.83 | 389 | 37>35% | 118.5 / 8.44 | 79 |
| m04-A | A | b2 | 30% | 22>23% | 88.4 / 11.31 | 398 | 20>23% | 105.6 / 9.47 | 86 |
| m05-A | A | b3 | 26% | 13>37% | 92.6 / 10.80 | 398 | 17>22% | 108.8 / 9.19 | 86 |
| m06-B | B | b3 | 19% | 19>25% | 91.0 / 10.99 | 389 | 33>23% | 121.7 / 8.22 | 79 |
| m07-B | B | b4 | 17% | 37>29% | 91.6 / 10.92 | 389 | 21>29% | 118.1 / 8.47 | 79 |
| m08-A | A | b4 | 22% | 12>13% | 92.1 / 10.86 | 398 | 16>4% | 107.5 / 9.30 | 86 |
| m09-A | A | b5 | 18% | 23>22% | 90.1 / 11.10 | 398 | 13>8% | 107.0 / 9.35 | 86 |
| m10-B | B | b5 | 39% | 19>22% | 91.9 / 10.88 | 390 | 8>22% | 114.7 / 8.72 | 79 |
| m11-B | B | b6 | 30% | 32>35% | 92.8 / 10.77 | 389 | 37>33% | 119.6 / 8.36 | 79 |
| m12-A | A | b6 | 48% | 32>23% | 90.1 / 11.09 | 398 | 23>25% | 106.4 / 9.40 | 86 |

Warm-ups and measured runs together logged host CPU load 4–48%; no run was
dropped and the two builds differ only by the 356 change on these extracts.

**Means and paired tests.** Arrival: B 91.867 fps / 10.885 ms, A 90.967 fps /
10.995 ms; A−B mean +0.110 ms, SD 0.268, 95% CI [−0.172, 0.392], floor80
0.383 ms (fps mean −0.900, CI [−3.223, 1.423], floor80 3.154), A slower in 3/6
blocks — **no detectable arrival change**. Shore: B 118.233 fps / 8.462 ms, A
106.950 fps / 9.350 ms; A−B mean +0.888 ms, SD 0.157, 95% CI **[0.724,
1.053]**, floor80 0.224 ms (fps mean −11.283, SD 2.144, CI [−13.534, −9.033],
floor80 3.055), A slower in **6/6** blocks — **real shore drop**.

**Absolute margin.** Shore after: 6-run mean 106.95 fps (9.350 ms), range
105.6–108.8 fps, worst run 105.6 fps = **30.6 fps above 75 fps** (mean 3.983 ms
below the 13.333 ms 75 fps budget), mean 61.95 fps above the 45 fps floor;
`over22=0`. Arrival after: mean 90.97 fps, range 88.4–92.6 fps, worst run still
13.4 fps above 75. So the shore drop is real but the shore is safely above
75 fps on this host and stand. Draws at shore are 79 before → 86 after (+7),
prims 664,430 → 673,030 (+8,600); arrival draws 389–390 → 398, prims
802,204–803,632 → 811,858 (+~9,000). My own 356 saved-log replay
(`Temp/357/check356perf.js`) reproduces 356's arithmetic: before arrival 96.12
(93–98.1) / 10.41 and shore 119.23 (114.9–123.3) / 8.39; after arrival 95.63
(93.1–97.1) / 10.46 and shore 111.62 (110.7–112.8) / 8.96. The clean
equal-cache paired test differs in absolute level and drop size (both builds
about 4–5 fps below 356's arrival; after shore about 5 fps below 356's after),
so the record's exact −7.62 fps does not reproduce, while its direction and
the reality of the shore cost do. Only one machine, one preset and two stands
were tested.

## 6. Clean `aa4f0a9` suite, own gates, scope and scene integrity — proven

- **Own clean full suite** on `aa4f0a9`
  (`godot/build/qa/357-suite/suite-summary.txt`, run 2026-12-16 09:33:09 UTC):
  `commit=aa4f0a976a41cac64e1827ecca6492e8d9e11421`, `tree=clean`,
  `entries=75`, `pass-lines=3459`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`; 75 logs recounted 3,459 `^PASS`, 0 `^FAIL`;
  background exit code 0. Subtotals: `art_style` 44/0, `game_feel` 43/0,
  `reachability` 128 PASS / 0 FAIL with `REACH327_SUMMARY taken=126/126
  failures=0`, `bridge_cross` 8/0, `ground_sites` 50/0, `version_stamp` 9/0.
- **Own Cove check** on clean `aa4f0a9`: **90 PASS / 0 FAIL, exit 0**, log
  `godot/build/qa/357-cove-check/qa_356_cove_check.log`.
- **Own crouch gate** on clean `aa4f0a9`: **94 PASS / 0 FAIL, exit 0**, log
  `godot/build/qa/357-crouch/qa_340_crouch.log`.
- **Scope.** `git diff f2750c8..aa4f0a9` touches only the 9 GLBs + `.import`,
  the 4 new 356 probe pairs, `tools/blender/build_cove_coast.py`,
  `godot/world/cove_sea.gdshader`, `island_runtime.gd`, credits/licence and
  record files. `godot/VERSION` remains `godot-alpha.11.67`; `project.godot`,
  `content.json`, `island_paths.gd`, `island_definition.gd`, `adventure_content.gd`,
  `storybook_scenery.gd`, `export_presets.cfg`, `run_suite.sh`, `qa.ps1` and
  `qa_base.gd` have empty diffs. No existing probe changed; `run_suite.sh` has
  75 entries and no 356 probe is a suite entry. No export or seal is in the
  diff; the newest seal, `godot/build/windows-11.67-final`, has mtime
  2026-12-15 14:36:33 −0800, before 356. No fog/exposure/light/hour code
  changed; the only added line matching fog/exposure is a shader comment
  saying it never changes them.
- **Scene facts.** All 9 new nodes exist: `CoveSea`, `CoveRockShelves` (22),
  `CoveSeaRocks` (29), `CoveStrandDriftwood` (11), `CoveStrandWeed` (11),
  `CoveStrandShells` (11), `CoveRowboat`, `CoveNetPoles` (4), `CoveJetty`.
  Each has 1 surface, vertex colours on all vertices, `shadow_off=true`,
  scripts=0, collision=0, ZapTarget=0, lights=0, particles=0. Whole-island
  counts are unchanged for collisions 92, ZapTargets 47, lights 6 and
  particles 12; mesh instances go 1469 → 1472 and MultiMeshes 91 → 97 (the
  three mesh nodes and six MultiMesh nodes added). Terrain `rng_state` and
  scenery children 47 match.
- **Lighthouse.** Before and after: position `(0, 0.562336, 14)`, terrain y
  0.562336, top y **7.737586** above datum (7.74 m), 7.175250 above its foot;
  unchanged. Tallest new prop is `CoveNetPoles` top **3.372500**, margin
  **4.365086 m** below the lighthouse top. Wording caveat: a literal scene
  mesh scan also finds pre-existing meshes above 7.74 m — `HourStars` 47.96,
  sky-static hills 19.5–24.5, the billboarded portal title frame/plate
  11.6–11.9 m, and landmark-group meshes up to 13.63 m (the beacon beam is
  hidden while unlit) — all present before 356. So "lighthouse tallest thing"
  is true among solid ground landmarks and all new props, not literally every
  mesh in the scene. Also, 356's check helper `_mesh_nodes()` collects only
  `MeshInstance3D`, so its "casts no shadow" checks are vacuous for the six
  `MultiMeshInstance3D` nodes; the runtime sets `cast_shadow` OFF and my probe
  confirms `shadow_off=true` for all nine.
- **356 clean-suite claim on `b9849ef`.** `godot/build/qa/356-suite2/suite-summary.txt`
  reports run 2026-12-16 09:09:14 UTC, `commit=b9849ef5cc514dd6661f98006676fb5a9ca5a6c8`,
  `tree=clean`, 75 entries, 3,459 pass lines, 0 fail lines, exit 0, SUITE
  PASSED; 75 logs recount 3,459 PASS / 0 FAIL. The suite's earliest log is
  00:48:46 local; `b9849ef` was committed at 00:48:23 local; `aa4f0a9` was
  committed at 01:09:52 local, after the suite finished (01:09:14 local), and
  `b9849ef..aa4f0a9` changes only record files. The earlier suite1 on
  `e05d8b7` has `tree=dirty` from record writing, with 75/3,459/0 as recorded.

## Could not prove

- No child or human playtest and no numeric readability score: the visual
  read is one adult's read of ten 1280×720 stills. The arrival still does not
  show the sea, so the claim that the Cove reads as its own place from arrival
  is not proven.
- Visual read covers only the five saved stands; no pixel-level occlusion,
  line-of-sight or other camera-angle check was run. "Harbour reads as skyline"
  rests on rowboat/net-pole silhouettes and a 2.2% pixel change.
- GLB rebuild: exact byte-for-byte reproducibility is false for 8/9 files
  because Blender's output order and tiny UV values are non-deterministic;
  geometry/attributes/triangle sets/winding match. I did not re-import the
  rebuilt GLBs into Godot or render them; checks are offline file comparisons.
- Main perf covers one host, Low preset, warm cache, two stands and 6 runs per
  build (80% floor 0.224 ms / 3.05 fps at shore, 0.383 ms / 3.15 fps at
  arrival). It has no cold cache, high preset, GPU timing, profiler split or
  target-laptop/hardware FPS. Absolute FPS and the size of the shore drop differ
  from 356's saved runs; I cannot attribute that shift between host load, cache
  content or other time-varying host factors, though the paired design controls
  the A/B difference.
- Attribution covers one build and one shore stand with runtime toggles only
  (no source edit). N−S CI includes zero by 0.012 ms at 4 runs, so the shader
  share is directional rather than strictly 95%-significant; S replaces the
  shader plus its roughness/specular/emission response, so ripple math versus
  material parameters is not separated. Mode P is noisy (one 99.7 fps run) and
  two of its eight nodes are outside the shore frustum; zero cost of the other
  8 nodes is not proven, only no detectable effect at a 1.35 ms floor. No GPU
  timer or per-pass frame breakdown was taken.
- The four friend Y values differ between builds deterministically in the
  sample; X/Z and definition `at` match and the diff excluding animated Y is
  zero. I did not log the exact animation `time`, so I cannot state the phase
  offset, only that it is the existing idle bob/hop animation and not a move.
- "Tallest thing" is proven only against all nine new props and as a solid
  ground landmark; I did not classify every pre-existing tall mesh's
  visibility, and literal higher sky, billboard title and beacon-beam meshes
  exist. The lighthouse's own height/position are proven.
- No export, packed build or seal was tested, by audit-only brief. No audio was
  added or listened to. The `b9849ef` clean suite is proven from its saved logs
  and commit timeline, not re-executed on `b9849ef` by me (my rerun is on
  `aa4f0a9`). No other-zone runtime probe was run; scope checks are static diffs
  showing shared scenery/content files unchanged.

## What the next fix pass should do

1. **Make the arrival stand tell the truth.** Either make the sea/foam band
   genuinely visible from `(0, ground+0.12, 30)` looking at
   `(0, ground+2.4, 14)` (lower or open the rise, move/raise the sea band or
   foam edge, or add a visible coastal horizon behind the lighthouse), or
   correct the 356 record so it does not claim a sea band fills the arrival
   horizon. Re-shoot arrival and harbour and compare pixel diffs; keep the
   shore/strand reads that already work. Also reword "tallest thing" to
   "tallest new/ground prop, 4.37 m below the lighthouse" unless the sky,
   title billboard and beacon-beam meshes are explicitly excluded.
2. **Fix `qa_356_cove_positions.gd`.** Change the `island.secrets` iteration
   from dictionary indexing to dictionary keys/values (or remove the broken
   section), make script errors fail the probe, and rerun on both clean trees
   so section 4 really prints and passes. Until then, do not cite its 3/0 as
   full coverage of Cove objects.
3. **Fix the vacuous shadow check in `qa_356_cove_check.gd`.** Make
   `_mesh_nodes()`/the shadow assertion also inspect `MultiMeshInstance3D`
   nodes (or check `cast_shadow` directly on every new node) so the "no shadow"
   claim covers all nine objects and cannot silently skip the six MultiMeshes.
4. **Reduce the sea ring's shore cost, then re-measure with the paired design.**
   The measured cost is the sea ring's shaded fill on a large screen area plus
   its draw/672 triangles, not transparency and not the other props. Try a
   cheaper sea material/shader (fewer per-pixel `sin` terms, or a cheaper
   standard/unshaded-plus-vertex-colour approach, or reduce the sea's screen
   coverage at the shore while keeping the colour bands) and verify with the
   same pre-registered paired shore/arrival block and attribution modes. Report
   the clean equal-cache drop rather than relying on 356's −7.62 fps figure;
   the current shore pass is safe above 75 fps (worst 105.6 fps, 30.6 fps
   margin) but the drop is real and larger than recorded.
5. **Re-run and update the record claims that do not match evidence:** arrival
   sea band (false), "harbour sea behind" (hidden at its stand), "tallest
   thing" scope, and "rebuilds" wording. State that 8/9 GLBs are
   geometry-reproducible but not byte-reproducible from Blender as it stands;
   if exact hashes are required, make the builder export a deterministic index
   order and UV values, rebuild all nine, then refresh credits hashes/rows.
6. **Keep the clean gates.** The clean `aa4f0a9` suite (75 / 3,459 / 0), Cove
   check (90/0) and crouch gate (94/0) pass, and the shared scenery/content,
   version, export and seal scope is unchanged. Add the 356 probes as a
   documented gate or keep them out of the suite deliberately, but fix the two
   probe defects above before using them as regression evidence.
