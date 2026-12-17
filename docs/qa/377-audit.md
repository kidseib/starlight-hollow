# 377 — Independent audit of the 376 Far gate look pass

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `98b2e8e` (clean), version `godot-alpha.11.67`.
Audited: `docs/qa/376-far-gate-look.md` and the changes in `5d567b2..98b2e8e`
(`3d3a641` art/probes/record, `98b2e8e` docs/suite).
Own probe: `godot/tools/qa/qa_377_far_frame.gd` (non-suite, calls
`_complete()`, committed `c115214` together with the 376 record corrections
so that the suite ran on a clean tree). Own offline helper:
`godot/tools/qa/qa_377_still_diff.gd` (extends `SceneTree`, headless pixel
diff of own old vs new stills; not a QA probe, not in `run_suite.sh`,
committed in the same commit). Own old tree: clean extract of `5d567b2`
(`git archive 5d567b2 godot`) in `/tmp/377/old/godot`, `--headless --import`
exit 0, with the four 376 probes copied in. Own rebuilds: `/tmp/377/rebuild1`,
`/tmp/377/rebuild2` (builder copied under `tools/blender/`). Own logs:
`godot/build/qa/377-audit/` (gitignored build tree: `logs/`, `views-old/`,
`views-new/`, `cycle-old/`, `cycle-new/`, `cycle2-old/`, `cycle2-new/`,
`cycle-analysis.txt`, `cycle2-analysis.txt`) and `/tmp/377/logs/`. No art,
runtime, collider, pickup, find, pin, ceiling, export, seal or version was
changed by this audit.

## Verdicts

| Area | Verdict |
| --- | --- |
| 1. Hashes, mesh, builder, gate unchanged | **PASS** — `far-gate-waystar.glb` **45,268 B**, SHA-256 `6510287540f274a5e320d8779d9eeb057e31119d088e7f7df99fafbeafa5793f`, glTF 2.0 (`Khronos glTF Blender I/O v4.5.48`), 1 scene, 1 node `FarGateWaystar`, 1 mesh `Cone`, 1 primitive, 1 material `FarGateWaystarVertex` (doubleSided, roughness 0.88, metallic 0), attributes POSITION/NORMAL/TEXCOORD_0/COLOR_0, **1,020 vertices, 1,020 colours (11 distinct RGBA), 110 normals, 202 UVs, 520 triangles, 1,560 indices**, 520 unique triangle position multisets (canonical geom sha `332a1d6c…`, index sha `adcb01e8…`); bounds x −0.2700..0.2700, y −0.0600..1.6470, z −0.2700..0.2700, foot radius 0.2700 m, bbox corner radius 0.3818 m, 1.707 m full height. Builder `tools/blender/build_far_gate_waystar.py` **9,548 B**, SHA-256 `2ee2ce4a1d20a21027753071ae9bfbe821ecd64d41cc57f52931a07b092c99f1`; its docstring matches the mesh and code (eight-point star outer 0.25 / inner 0.13 / 0.075 thick, cream inner disc, teal boss, warm centre bead, four point beads, two ribbon tails teal/ochre with gold tips, gold orb finial at 1.647, foot bottom −0.06, 520 tris, 1 surface, 1 colour layer, 1,020 exported verts). Range `5d567b2..98b2e8e`: `3d3a641` 18 files +2,238 lines, `98b2e8e` 3 docs files +26/−12; the only runtime file is `godot/world/meadow_world.gd` +73/−0 (`_build_far_read_376()` plus its call at the end of `_ready()` after `_build_pond_read_374()`); no other asset or script changed; `art_style_smoke.gd`, `render_style.gd`, `run_suite.sh` and `VERSION` diff empty; `godot-alpha.11.67` unchanged. |
| 2. Rebuild determinism claim | **PASS** — two own clean-temp rebuilds on this host (Blender 4.5.3, exit 0; `/tmp/377/logs/rebuild1.log`, `rebuild2.log`) each produced `6510287540f274a5e320d8779d9eeb057e31119d088e7f7df99fafbeafa5793f`, 45,268 B, 520 tris, 1,020 verts, `cmp` identical to the shipped GLB (and to each other). 376's "two clean rebuilds byte-identical" claim is confirmed on this host. No cross-host byte-identity is claimed. |
| 3. Runtime scope, seed, instance data | **PASS** — own `qa_377_far_frame.gd` (**17 checks / 0 failures**, 13 s, 3 runs): `FarGateWaystars` is a direct child of `game.world` (`parent_is_world=true`, parent `@Node3D@78`, last child before it is `MarketFoundDrop`), 0 child nodes, 10 instances, shadow OFF, groups `[]`, no script (`script=null`), no CollisionShape/CollisionObject3D/Area3D/ZapTarget/Light3D in the added subtree; material StandardMaterial3D `vcol=true`, white albedo `(1,1,1,1)`, roughness 0.880, metallic_specular 0.100, rim 0.100/0.400; mesh 1 surface, 1,020 verts, 520 tris, 1,020 colours, bounds as above; runtime prints `FAR_READ_376 waystars=10 seed=0x3761`. **Seed test genuine:** own basis-column extraction (independent of the runtime code) compares with fresh RNG draws from `0x3761`: yaw-first **10/10** (worst error 0.000000), reverse Y-scale-then-yaw **0/10** (worst 2.9673), wrong seed `0x3762` **0/10** (worst 2.6442); 10 distinct yaws; drawn Y scales 0.952–1.060 (inside 0.94–1.06), sc = 1.000/0.960/1.040 column lengths match `(sc, sc*ys, sc)`; 10/10 fixed spots and scales match (origin error 0.00000); own origin la/lc (along, cross relative to the far gate arch): i0 −3.29/1.66, i1 −3.52/−2.49, i2 −4.49/1.77, i3 −4.72/−2.50, i4 −5.70/1.79, i5 −5.93/−2.51, i6 −6.89/1.80, i7 −7.12/−2.39, i8 −8.09/1.87, i9 −8.32/−2.28; ground gap **−0.0894..−0.0619 m** (sunk, no float), origin height error 0.00000 m. |
| 4. Placement, clearances, framing | **PASS WITH NOTE** — own re-run of `qa_376_far_check.gd`: **44 checks / 0 failures** (12 s), every number equal to 376's check log except the nearest collider (1.101 m vs 1.081 m, bobbing pickup box; 0 inside). Own `qa_377_far_frame.gd` independently: real `MeadowWorld.PATHS` all 10,200 vertices min **1.4940 m** (`line3[4]` i1 at (−21.60, −1.51, 0.33)), 0 under 1.25; 0–3 m band 9,960 vertices min **1.5080 m**, 0 under; gateway corridor `la ∈ [−8.0, +2.6]` (gate line −8 m to 2.6 m on the bridge side, just short of the deck far end; all waystar vertices lie la **−8.564..−3.037**, i.e. 3.04–8.56 m beyond the gate line): 8,385 vertices in range, nearest across **1.403 m**, 0 inside; gate post foot centres nearest 2D **3.116 m** (post base radius 0.40 m). Colliders: 231 total, 230 non-terrain (26 of the 230 are layer-0 hidden hub shapes, so the scan is conservative), **0 vertices inside**, nearest **1.0841 m** (own run; 1.081 m and 1.101 m in two other runs) to the `FunPickup35` box (i2, layer 2, idle-bobs in y); engine sphere query at every instance nearest active vertex 10/10 hit at d+0.012 and 10/10 clear at d−0.02 (`fails=[]`). Engine capsule (r 0.35, h 1.2) walked along the far-bank path (72 points with la ≤ −2.9, within 12 m of waystar origins): 20 non-terrain hits, all pre-existing colliders (`ZoneLantern` 9, `@StaticBody3D@846<@Node3D@844>` 11; identical old vs new per dump), **0 hits near waystars**, nearest path vertex to a waystar **1.496 m** (i1), nearest waystar origin to the path centre 1.751 m (i1). Clearances (2D = xz footprint gap, 3D = actual vertex to box): pad bed **18.722 m** 2D (i8); pickup **2D 1.316 m / 3D 1.789 m** (`FunPickup35` base_y −0.32); find **34.511 m** 2D (`MarketFoundDrop`); portal **13.132 m** 2D; `ZoneLantern` box (1.6×1.9×1.6 at −24.537, 0.446, −7.624) **2D 2.390 m / 3D 2.458 m**; `BridgeLantern` box (1.6×1.9×1.6 at −18.600, −0.521, 5.200) **2D 4.378 m / 3D 4.379 m**; `SqueakPuff0` box (1.15×1.25×1.15) **2D 1.489 m / 3D 1.499 m**; hub minimum 1.930 m (puff); `PathLantern5` 4.221 m, `PathLantern6` 5.276 m; spacing between centres min **1.193 m** (i5–i7); bridge lamp 4.565 m (2D, from the 376 check re-run, 44/0). **Forward way / portal / ZoneLantern approach:** the corridor to 2.6 m past the gate line holds 0 vertices inside and nearest across 1.403 m; portal gap 13.132 m and ZoneLantern box 2D 2.390 m / 3D 2.458 m; capsule walk along the far-bank path has 0 waystar hits; waystars block neither the way forward past the gate nor the portal/ZoneLantern approach. Framing: arrival camera (−2.329, 2.293, 19.474), child (−5.500, −0.927, 16.872): 10,200/10,200 vertices and 10/10 instances in frustum, screen rect x 612.5..700.3, y 161.8..202.6 of 1280×720, 16/16 gate targets in frame, **0 blocked**; approach camera (−4.438, 2.023, 16.839), child (−7.625, −1.137, 14.217): 10,200/10,200, 10/10, rect x 602.9..702.0, y 167.9..214.0, 16/16 in frame, **0 blocked**. **Notes:** (1) the 376 record's corridor wording "from 8 m beyond the gate line to far_end 2.6 m" was wrong (the probe range is la −8.0..+2.6, i.e. +2.6 m is on the bridge side, just short of the deck far end la≈2.70) and was corrected; (2) the nearest-collider figure is phase-dependent (1.081–1.101 m; noted in the record); (3) the record labels gate post 3.116 m and pickup 1.316/1.789 m as 2D/3D, but does not label find/portal/pad as 2D footprint gaps — they are 2D xz gaps (far enough that 3D is near-identical); no numeric error. |
| 5. Dump scope, other zones, protected files | **PASS** — own windowed old (`5d567b2` extract) vs new dump (2/0 checks each, 52/53 s): children **493 → 494** (hash `94a40da0827be353` → `e107148efeb7f399`), only added child line `FarGateWaystars\|MultiMeshInstance3D\|0`; MultiMeshes **13 → 14** (hash `8514506c57426cdd` → `c5729e59ac100f3d`), only added `FarGateWaystars\|MultiMeshInstance3D\|inst=10 hash=c483aba6bb3da0ba\|inst=10 hash=ef48bfd9b80f6efa`; all 13 existing MultiMeshes have identical full transform hashes, including the four swaying hanging families frozen at t=0; colliders **231 both**, areas 0 both, 230/231 collider lines identical, the one differing line is the pre-existing idle-bobbing auto-named box (BoxShape3D 1.120×1.120×0.860, parent `@StaticBody3D@2092`, owner `@Node3D@2058`) at xz **(−1.457, 25.626) → (−1.456, 25.626)** (1 mm; own old collider-hash `21e6000c0700f437`, new `668d530b0700f437`; 376's own logs differ 1 mm the other phase, −1.456 vs −1.455) — not a collider change. Pickups `fa5dd4af3021c94e` (40), portals `b3d19569a213654c` (6), named finds `94184cbe9ffe8a53`, story `bfbc5745f1bbcd88` (`landmark=<null>`), 22 hub nodes, lanterns, 7 defs and all six other zones identical. Filtered `AUD376_` state diff = **14 lines** (7 old, 7 new) in both own and 376's logs (376's raw logs differ only in warm-up timing/cache lines). Own scope counts: children 494, MultiMeshes 14, colliders 231, pickups 40, pads 3, pots 3, puffs 2, finds 2, portals 6, stalls 4. Protected files unchanged (`art_style_smoke.gd`, `render_style.gd`, `run_suite.sh`, `VERSION` diff empty in `5d567b2..98b2e8e`). |
| 6. Look / stills / visibility prose | **PASS WITH CORRECTION** — own `qa_376_far_views.gd`: **22 checks / 0 failures** on both trees (20 s each), 7 old + 7 new 1152×648 stills opened at full size plus 3×–4× crops around the waystar rows and the gate. Own table (old → new: mean / structure / colours / near / draws / prims): arrival 0.534/0.135/105/0.387/352/759,827 → 0.535/0.137/106/0.386/353/760,347; approach 0.531/0.120/121/0.687/310/751,181 → 0.529/0.119/121/0.687/311/751,701; mid 0.545/0.116/114/0.651/157/604,065 → 0.545/0.116/114/0.651/158/604,585; far 0.508/0.082/85/0.268/957/1,222,917 → 0.521/0.084/101/0.268/958/1,223,437; through 0.425/0.082/61/0.340/95/580,868 → 0.433/0.096/76/0.340/95/581,244; side-pond 0.506/0.125/152/0.339/747/1,005,901 → 0.506/0.125/151/0.339/748/1,006,421; side-far 0.513/0.092/88/0.467/201/614,071 → 0.516/0.098/94/0.467/201/614,447. Own deltas: mean far +0.013, through +0.008, side-far +0.004 (record: +0.013 / +0.008 / +0.004) — direction and size confirmed; structure far +0.002, through +0.014, side-far +0.006, near-bank ≤ ±0.002; colours far +16, through +15, side-far +6, near-bank ±1; draws/prims +1 draw/+520 prims at arrival, approach, mid, far, side-pond, but **+0 draw/+376 prims at through and side-far** in this run (376's logged run read +1/+520 at through and +3/+1,064 at side-far) — background counter variance; authored 1 draw/520 prims holds. 376's own table matches its logs exactly; own drift ≤0.002 mean, ≤0.001 structure, ≤2 colours, ≤0.006 near. **Visibility (own images):** `far` — both rows of five flank the path, gate fully readable (crest orb/halo/flags/beam, posts, banner, lantern); `through` — all 10 (five left, five right) line the path toward the portal stones / ZoneLantern, path clear between them; `side-far` — **left row of five plus four right-row waystars** (two just behind-left of the child, one just right of the child, one at the right edge partly behind foliage; only the middle right-row waystar is hidden behind the child) = **9 of 10 visible**, portal stones/ZoneLantern/path clear; arrival, approach, mid, side-pond — no waystar distinguishable in full-size stills or crops (old vs new crops of the arrival/approach waystar rect show no marker). Own headless pixel diff confirms large changes only at far (96,171 px changed / 88,707 big ≥0.03), through (31,470 / 27,113) and side-far (17,327 / 14,330, bbox x 324..900, y 263..479), while near-bank diffs are spread over animated water/halos/foliage (arrival 19,666 / 9,898 whole-frame bbox, approach 17,105 / 3,533, mid 15,315 / 1,091, side-pond 38,128 / 2,355), so they cannot by themselves prove occlusion; the crops do. Avenue read: yes — the two converging shoulder rows read as a storybook avenue from gate to portal; they do not crowd the gate (gate silhouette fully readable at far; the near right-row post is large in far/side-far foreground but outside the gate) and leave the path band clear (all-vertex ≥1.494 m, corridor across ≥1.403 m). **Corrections made in `docs/qa/376-far-gate-look.md` (docs only):** (1) **side-far visibility** — record said "left-hand row of five and one right-shoulder waystar"; false (9 of 10 visible, four right-row) — corrected in verdict table and §3; (2) **structure sentence** said "+0.007..+0.014 at the two far-bank stands", contradicting its own table — rewritten to far +0.002, through +0.014, side-far +0.006; (3) corridor wording "gate line −8 m to far_end 2.6 m" (verdict row and §2) — corrected to along-axis la −8.0..+2.6 from the arch point (2.6 m on the bridge side); (4) per-stand draws/prims "every stand adds +1 draw/+520 prims" — qualified as the logged run, with the 377 audit's through/side-far +0/+376 background-variance note; (5) near-bank colour deltas stated as fixed — marked as ±1 run-to-run drift with the own-run values; (6) "45 fps floor held on all 12 run means" (verdict row and §5) — counted correctly as **24 stand means** (12 runs × 2 stands; lowest 45.1 fps); (7) "all 7 before previews (960 wide)" — the before PNGs on disk are 1152×648 (viewed downscaled to 960; the 960-wide preview files were not found on disk; before `far` was viewed full size). |
| 7. Performance and cost | **PASS WITH NOTE** — host state: own `qa_361_vsync_diag.gd` at **08:39:46–08:40:51 UTC** (180 frames/state, 3 checks / 0 failures, 62 s): **host uncapped**, default 94.29 fps (10.605 ms), vsync off windowed 92.42 (10.820), reassert 91.95 (10.875), borderless 98.05 (10.199), exclusive 98.42 (10.160), 1280×720 134.15 (7.454), vsync on 90.14 (11.094), off again 92.55 (10.805); focus true, refresh 120, host CPU 10–43%. Host slower than 376's diag (115.88 default) but not in the 60.5 Hz cap. **376's logs reanalyzed:** 12 runs, 24 samples, all `valid=true capped=false vsync=0 max_fps=0 focused=true refresh=120`, 0 retries, 1 accepted sample per stand/run (attempt 1 only); cache old `imported_files=2154` / new `18112`, shader 279 both; host CPU 2–41%; own re-run of `376/analyze_pairs.cjs` reproduces `godot/build/qa/376-far/analysis.txt` byte-identically (approach +0.953 ms SD 1.483 CI [−0.603, +2.510] floor 2.114, 4/6 slower; through −0.010 ms SD 0.987 CI [−1.046, +1.026] floor 1.407, 4/6 slower; over22 approach 34/153, through 18/12; 45 floor min 45.1; 75 aim 0/6 approach both, 2/6 through both). 376's approach result is outlier-driven: blocks +0.890, **+3.290** (pair 2: new 45.1 fps / 22.15 ms, host CPU 41% before), +1.340, +1.480, −0.510, −0.770; dropping pair 2 the other five average +0.486 ms. **Own paired 6+6, session 1** (08:48:35–08:57:17 UTC, old 5d567b2 extract vs new, warm-ups discarded, interleaved old then new, Low 1080p 150 frames/sample, 12/12 valid, 0 retries, 0 invalid, cache old 2140 / new 18112, shader 279, CPU 6–42%): host settled slow (~31 fps approach, ~44 fps through on both trees). Approach old 31.43 fps (30.8–32.2) / 31.807 ms, new 30.63 (28.0–32.5) / 32.715; paired **+0.908 ms**, SD 1.829, CI [−1.012, +2.828], floor 2.607, 3/6 slower (blocks −0.880, **+3.820**, +2.390, −0.220, +0.670, −0.330; dropping pair 2: five mean +0.326, CI [−1.146, +1.798]). Through old 44.15 fps (42.1–45.2) / 22.658 ms, new 44.17 (42.6–45.8) / 22.657; paired **−0.002 ms**, SD 1.329, CI [−1.397, +1.393], floor 1.894, 3/6 slower (blocks −0.730, +1.350, −1.890, −0.780, +1.350, +0.690). **Own retry, session 2** (08:59:34–09:08:16 UTC): 12/12 valid, 0 retries, cache old 2140 / new 18112, shader 279, CPU 14–65%; host still slow. Approach old 31.12 fps (30.5–32.2) / 32.138 ms, new 30.93 (27.7–32.3) / 32.425; paired **+0.287 ms**, SD 2.018, CI [−1.831, +2.405], floor 2.876, 3/6 slower (blocks **+3.770**, −1.420, +0.420, −0.800, −1.500, +1.250; dropping pair 1: five mean −0.410, CI [−1.795, +0.975]). Through old 43.60 fps (41.4–44.7) / 22.947 ms, new 44.35 (43.0–45.4) / 22.558; paired **−0.388 ms**, SD 1.022, CI [−1.461, +0.685], floor 1.457, 3/6 slower (blocks −0.990, +0.770, +0.110, +0.300, **−2.060**, −0.460). **45 floor:** in own sessions 19/24 (session 1) and 22/24 (session 2) stand means were under 45 fps (lowest 28.0 and 27.7 fps, new approach); the **old** tree also read 31.1–31.4 fps approach and 43.6–44.2 fps through, so this is host state, not the waystar family; 376's own logs do hold ≥45.1 fps on all 24 stand means, confirmed. **75 aim:** 0/6 in all four sets in both own sessions (and 376's 0/6 approach, 2/6 through both). **Cost not proven real** in any of the three sessions: every 95% CI includes zero and every point estimate is below its 80% floor; each positive approach mean is carried by one large positive block (376 pair 2 +3.290; own session 1 pair 2 +3.820; own session 2 pair 1 +3.770). **Authored ledger:** +5,200 tris, +1 draw (10 × 520); own logs show approach +1 draw / +520 prims in 6/6 pairs of both sessions (old 310 / 757,179 → new 311 / 757,699), through varies with background draws (session 1 diffs [376, 376, 664, 520, 664, 520], session 2 [520, 520, 664, 376, 520, 664]; 376's own logs old 93–94 / 582,040–582,184, new 94–96 / 582,560–583,104). |
| 8. Checks and probes | **PASS** — own runs: `qa_376_far_check.gd` **44 checks / 0 failures** (12 s); `qa_376_far_views.gd` **22/0** old and **22/0** new (20 s each); `qa_376_dump.gd` **2/0** both (52/53 s); `qa_376_far_cycle.gd` 14 windowed runs per session, all exit 0 with valid samples; `qa_361_vsync_diag.gd` **3/0** (62 s); own `qa_377_far_frame.gd` **17/0** (13 s, 3 runs); own `qa_377_still_diff.gd` exit 0. All four 376 probes call `_complete()` on their last line (`qa_376_far_check.gd:256`, `qa_376_far_views.gd:135`, `qa_376_far_cycle.gd:151`, `qa_376_dump.gd:256`, after a final `_check(true)`); own probe ends with `_complete()` (`qa_377_far_frame.gd:796`) and uses `_allow_early_exit()` only on its missing-node guard. `grep -n '376\|377' godot/tools/qa/run_suite.sh` has no match (exit 1); `376/analyze_pairs.cjs` is read-only; the still-diff helper is a plain `SceneTree` script (not a QA probe). Seed test is genuine (independent basis-column extraction; reverse and wrong-seed 0/10). |
| 9. Clean-tree suite | **PASS** — own suite on committed clean `c115214` (376 record corrections + the two 377 QA tools; runtime identical to `98b2e8e`): summary `suite run 2026-12-17 09:33:25 UTC`, `commit=c115214f76750032758c403e67b9e97731fcb9ed`, `tree=clean`, **entries=76, pass-lines=3,461, fail-lines=0, exit=0, SUITE PASSED**; own recount 76 logs / 3,461 `^PASS` / 0 `^FAIL` / 76 runner `ok` / 0 `fail`; `version_stamp` 9 PASS / 0 FAIL at `godot-alpha.11.67`; per-log PASS counts identical to the 376 suite logs (`godot/build/qa/376-suite-clean/`). 376's own suite record (`98b2e8e`) rechecked the same way on its logs: 76 entries, 3,461 PASS, 0 FAIL, `tree=clean`, exit 0, `commit=3d3a641f…`, `suite run 2026-12-17 08:33:57 UTC`. |
| 10. Credits and licence | **PASS** — `godot/ASSET_CREDITS.md` (new section "Project-generated Far gate look pass (piece 376)", lines 838–898) and `docs/licence-audit.md` (line 96 row) give source (original project work), Blender 4.5.3, author Starlight Hollow project (kidseib2), MIT licence link, edits, size **45,268 B**, 520 triangles, 1,020 verts, 1 surface, 1 vertex-colour layer, SHA-256 `65102875…`, builder 9,548 B SHA-256 `2ee2ce4a…`, rebuild note (two clean rebuilds byte-identical, same SHA-256, `cmp` clean), bounds x −0.270..0.270 / y −0.060..1.647 / z −0.270..0.270, 0.540 × 1.707 × 0.540 m, foot bottom 0.06 m below origin, foot radius 0.270 m, and the post description (octagonal foot, slate band, upper step, tapered shaft with teal band and gold collar, slate neck, gold eight-point star 0.25/0.13/0.075 with cream disc, teal boss, warm centre bead, four point beads, two ribbon tails teal/ochre with gold tips, gold orb finial; "No light, lantern, collider or arch is built"). All of this matches the GLB, builder and runtime measured here; the runtime paragraph matches (seed `0x3761`, yaw then Y scale 0.94–1.06, 10 fixed spots, origin `height_at - 0.015`, gap −0.0894..−0.0619, material roughness 0.88 / metallic_specular 0.10 / rim 0.10/0.40, shadow off, no collider/Area3D/light/script/ZapTarget) and so does the clearance list (PATHS 1.494 / 1.508, corridor 1.403 over 8,385, gate post feet 2D 3.116, 230 colliders 0 inside nearest 1.081 `FunPickup35`, pad 18.722, pickup 2D 1.316 / 3D 1.789, find 34.511, portal 13.132, `ZoneLantern` 2.390, `BridgeLantern` 4.378, puff 1.489, bridge lamp 4.565, `PathLantern5/6` 4.221, spacing 1.193). No third-party asset added. No credit or licence edit was needed; the corrections were record-only. |

## 1. Files, hashes, mesh, builder, gate unchanged

Own measurements on start HEAD `98b2e8e`:

- `godot/assets/models/far-gate-waystar.glb`: **45,268 B**, SHA-256
  `6510287540f274a5e320d8779d9eeb057e31119d088e7f7df99fafbeafa5793f`;
  glTF 2.0 (`Khronos glTF Blender I/O v4.5.48`), 1 scene, 1 node
  `FarGateWaystar`, 1 mesh `Cone`, 1 primitive, 1 material
  `FarGateWaystarVertex` (doubleSided, roughness 0.88, metallic 0), attributes
  POSITION/NORMAL/TEXCOORD_0/COLOR_0; **1,020 vertices, 1,020 colours (11
  distinct RGBA colours), 110 normals, 202 UVs, 520 triangles (1,560
  indices)**; all 520 triangle position multisets unique (canonical geom sha
  `332a1d6c…`, index sha `adcb01e8…`); bounds x −0.2700..0.2700,
  y −0.0600..1.6470, z −0.2700..0.2700; foot radius 0.2700 m, bbox corner
  radius 0.3818 m, full height 1.707 m. (Own parser output:
  `godot/build/qa/377-audit/logs/parse-shipped.txt`, `parse-r1.txt`.)
- `godot/assets/models/far-gate-waystar.glb.import`: 45 lines, importer
  `scene`, UID `uid://dqyv2phmeudq4`.
- `tools/blender/build_far_gate_waystar.py`: **9,548 B**, SHA-256
  `2ee2ce4a1d20a21027753071ae9bfbe821ecd64d41cc57f52931a07b092c99f1`.
  Its docstring describes an octagonal pale stone foot (radius 0.27), slate
  band, upper step, tapered pale shaft with teal band and gold collar, slate
  neck, gold eight-point star (outer 0.25, inner 0.13, 0.075 thick) with cream
  disc, teal boss, warm centre bead, four point beads, two ribbon tails (teal
  and ochre) with gold tips, gold orb finial at 1.647, foot bottom −0.06,
  520 tris, 1 surface, 1 colour layer, 1,020 exported vertices; every point
  matches the built GLB and the runtime material, so the docstring is
  truthful.
- Commit range `5d567b2..98b2e8e`: `3d3a641` (18 files, +2,238) adds the GLB +
  `.import`, builder, `docs/qa/376-far-gate-look.md`, credits/licence rows,
  4 QA probes (+ `.uid` x4), `376/analyze_pairs.cjs`, `meadow_world.gd`
  (+73/−0) and checkpoint lines; `98b2e8e` (3 files, +26/−12) is docs-only
  (HANDOFF, MISSION_STATE, 376 record suite block). No existing gate piece,
  shared dress, pickup, find, pad, lantern, portal, collider, path or other
  zone asset was modified: the only runtime diff is `_build_far_read_376()`
  appended to `godot/world/meadow_world.gd` and its call at the end of
  `_ready()` after `_build_pond_read_374()`. `godot/tests/art_style_smoke.gd`,
  `godot/world/render_style.gd`, `godot/tools/qa/run_suite.sh` and
  `godot/VERSION` (`godot-alpha.11.67`) diff empty.

## 2. Rebuild determinism (own two clean rebuilds)

Blender 4.5.3, committed builder copied to `/tmp/377/rebuild1/tools/blender/`
and `/tmp/377/rebuild2/tools/blender/`, each writing
`godot/assets/models/far-gate-waystar.glb` in its clean root:

| Run | Bytes | Tris | Verts | SHA-256 |
| --- | ---: | ---: | ---: | --- |
| shipped | 45,268 | 520 | 1,020 | `6510287540f274a5e320d8779d9eeb057e31119d088e7f7df99fafbeafa5793f` |
| own rebuild 1 | 45,268 | 520 | 1,020 | `6510287540f274a5e320d8779d9eeb057e31119d088e7f7df99fafbeafa5793f` |
| own rebuild 2 | 45,268 | 520 | 1,020 | `6510287540f274a5e320d8779d9eeb057e31119d088e7f7df99fafbeafa5793f` |

Both exits 0 and `cmp` clean against the shipped file and against each other.
So 376's claim that its two clean rebuilds were byte-identical is confirmed
here: this builder produces a byte-identical GLB on this host. (This is the
same builder/Blender pair; no cross-host byte-identity is claimed.)

## 3. Runtime, node scope, seed and instances

- Runtime diff: one new function `_build_far_read_376()` and one call at the
  end of `MeadowWorld._ready()`, after `_build_pond_read_374()`; +73 lines,
  0 deletions, no other line of `meadow_world.gd` changed. It builds
  `FarGateWaystars` as a `MultiMeshInstance3D` child of the world node from
  its own RNG seed `0x3761`, 10 fixed spots, yaw first then Y scale
  0.94–1.06, origin `height_at(x, z) - 0.015`, one shared vertex-colour
  StandardMaterial3D per the mesh.
- Own probe (`qa_377_far_frame.gd`, 17/0): `parent_is_world=true` (parent
  `@Node3D@78`), `child_count=0`, `inst=10`, `shadow=0`, `groups=[]`,
  `script=<null>`, no CollisionShape/CollisionObject3D/Area3D/ZapTarget/
  Light3D anywhere in the added subtree, material `vcol=true`, albedo
  `(1,1,1,1)`, roughness 0.880, metallic_specular 0.100, rim 0.100/0.400;
  mesh 1,020 verts, 520 tris, 1,020 colours, 1 surface; runtime prints
  `FAR_READ_376 waystars=10 seed=0x3761` (own check log).
- Seed test is genuine: the probe reads each instance's MultiMesh basis,
  extracts yaw `atan2(-basis.x.z, basis.x.x)`, scale `|basis.x|`, Y scale
  `|basis.y| / |basis.x|` without calling runtime code, then draws fresh
  values from Godot's RNG: yaw-first **10/10** (worst 0.000000), reversed
  Y-scale-then-yaw **0/10** (worst 2.9673), wrong seed `0x3762` **0/10**
  (worst 2.6442). All 10 yaws are distinct; Y scales 0.952–1.060 lie inside
  0.94–1.06; column lengths are `(sc, sc*ys, sc)` with sc in
  {1.000, 0.960, 1.040}.
- 10/10 fixed spots and scales match (origin error 0.00000 m). Own origin
  along/cross (la/lc) relative to the far gate arch: i0 −3.29/1.66,
  i1 −3.52/−2.49, i2 −4.49/1.77, i3 −4.72/−2.50, i4 −5.70/1.79,
  i5 −5.93/−2.51, i6 −6.89/1.80, i7 −7.12/−2.39, i8 −8.09/1.87,
  i9 −8.32/−2.28. Ground gap −0.0894..−0.0619 m (sunk, no float), origin
  height error 0.00000 m.

## 4. Placement, clearances, framing (own measurements)

Own re-run of `qa_376_far_check.gd` on the new tree: **44 checks / 0
failures** (12 s), matching every number in 376's check log except the
nearest collider (1.101 m vs 1.081 m; 0 inside). Own `qa_377_far_frame.gd`
(17/0) measured independently:

- **Real PATHS / walking band**: 8 real `MeadowWorld.PATHS` polylines, all
  10,200 vertices: nearest **1.4940 m**, on `line3[4]` at i1 vertex
  (−21.60, −1.51, 0.33), **0 under 1.25 m**; band vertices (0–3 m above
  origin): 9,960 vertices, nearest **1.5080 m**, 0 under.
- **Gateway corridor**: `la ∈ [−8.0, +2.6]` m from the far gate arch point
  (8 m beyond the gate line to 2.6 m on the bridge side, just short of the
  bridge deck far end at la≈2.70): 8,385 vertices in range, nearest across
  **1.403 m** (0.328 m outside the 1.075 m half-width), **0 inside**. All
  10,200 waystar vertices lie la **−8.564..−3.037** (3.04–8.56 m beyond the
  gate line). Gate post foot centres nearest 2D **3.116 m** (post base
  radius 0.40 m).
- **Colliders**: 231 total, 230 non-terrain scanned (26 of the 230 are
  layer-0 hidden hub shapes at boot, so the scan is conservative); exact
  OBB/cylinder/sphere/capsule test, **0 vertices inside**, nearest
  **1.0841 m** in the probe run (1.0809 m and 1.101 m in the two check runs)
  to the `FunPickup35` box (i2, layer 2), which idles in y, so the gap
  follows its phase. Engine sphere query at each instance's nearest active
  vertex: 10/10 hit at d+0.012, 10/10 clear at d−0.02, `fails=[]`.
- **Engine capsule**: r 0.35, h 1.2 walked along the far-bank path (72 path
  points with la ≤ −2.9 and within 12 m of waystar origins): 20 non-terrain
  hits, all pre-existing colliders (`ZoneLantern` 9,
  `@StaticBody3D@846<@Node3D@844>` 11; identical old vs new in the dump),
  **0 hits near waystars**, nearest path vertex to a waystar **1.496 m**
  (i1), nearest waystar origin to the path centre 1.751 m (i1).
- **Other clearances** (2D = xz footprint gap, 3D = actual vertex to box):
  pad bed **18.722 m** 2D (i8); pickup **2D 1.316 m / 3D 1.789 m**
  (`FunPickup35` base_y −0.32); find **34.511 m** 2D (`MarketFoundDrop`);
  portal **13.132 m** 2D; `ZoneLantern` box (1.6×1.9×1.6 at −24.537, 0.446,
  −7.624) **2D 2.390 m / 3D 2.458 m**; `BridgeLantern` box (1.6×1.9×1.6 at
  −18.600, −0.521, 5.200) **2D 4.378 m / 3D 4.379 m**; `SqueakPuff0` box
  (1.15×1.25×1.15 at −16.330, −0.779, −3.376) **2D 1.489 m / 3D 1.499 m**;
  hub min 1.930 m (puff); `PathLantern5` 4.221 m, `PathLantern6` 5.276 m;
  spacing between centres min **1.193 m** (i5–i7); bridge lamp 4.565 m 2D
  (376 check re-run). The record's "find 34.511 m" and "portal 13.132 m"
  and "pad bed 18.722 m" are 2D xz footprint gaps; "gate post foot centres
  3.116 m" is 2D; pickup and boxes are labelled 2D/3D — all values
  reproduced.
- **Forward way clear**: the corridor past the gate (to la +2.6) holds 0
  vertices inside, nearest across 1.403 m; portal gap 13.132 m; ZoneLantern
  box 2D 2.390 / 3D 2.458 m; capsule along the far-bank path hits 0
  waystars. So the waystars block neither the way forward past the gate nor
  the portal/ZoneLantern approach.
- **Framing**: arrival camera (−2.329, 2.293, 19.474), child (−5.500,
  −0.927, 16.872): 10,200/10,200 vertices and 10/10 instances in frustum,
  screen rect x 612.5..700.3, y 161.8..202.6 of 1280×720, 16/16 gate targets
  in frame, **0 blocked**; approach camera (−4.438, 2.023, 16.839), child
  (−7.625, −1.137, 14.217): 10,200/10,200, 10/10, rect x 602.9..702.0,
  y 167.9..214.0, 16/16 in frame, **0 blocked**.
- **Note (corridor wording)**: the 376 record said the corridor runs "from
  8 m beyond the gate line to far_end 2.6 m"; the probe range is la −8.0 to
  +2.6 relative to the arch point, i.e. +2.6 m is on the bridge side, just
  short of the deck far end (la≈2.70), and all waystars sit 3.04–8.56 m
  beyond the gate line. Wording corrected; numbers unchanged.
- **Note (nearest collider)**: 1.081 m is one phase of the bobbing
  `FunPickup35` box; 1.081–1.101 m across three own runs, 0 inside every
  run; 26 of the 230 scanned shapes are layer-0 hidden hub shapes (the
  nearest box is layer 2).

## 5. State dump (windowed, old vs new)

Old = clean extract of `5d567b2` at `/tmp/377/old/godot` (own
`--headless --import`, exit 0); new = committed tree `c115214` (runtime
identical to `98b2e8e`). Logs:
`godot/build/qa/377-audit/logs/dump-old.log`, `dump-new.log`,
`dump-old.lines`, `dump-new.lines`.

- Filtered `AUD376_` lines: **14 lines differ** (7 old, 7 new): the
  `AUD376_ZONE` children count, `AUD376_WORLD_CHILDREN`, the added
  `AUD376_WORLD_CHILD FarGateWaystars|MultiMeshInstance3D|0`, the
  `AUD376_MULTIMESH` count/hash, the added `AUD376_MM FarGateWaystars…`,
  the `AUD376_NEW` line (missing → present), the `AUD376_COLLIDERS` hash and
  one `AUD376_COL` line. 376's own `AUD376_` logs also differ by exactly 14
  lines (its raw logs differ only in warm-up timing/cache lines).
- Meadow world children **493 → 494**, hash `94a40da0827be353` →
  `e107148efeb7f399`; the only child line added is
  `FarGateWaystars|MultiMeshInstance3D|0`.
- MultiMeshes **13 → 14**, hash `8514506c57426cdd` → `c5729e59ac100f3d`;
  the only new MultiMesh is `FarGateWaystars` (`inst=10`, origin hash
  `c483aba6bb3da0ba`, full transform hash `ef48bfd9b80f6efa`). All 13
  existing MultiMeshes keep identical full transform hashes, including the
  four swaying market hang families frozen at t=0.
- Colliders **231 both**, areas 0 both; 230 of 231 collider lines identical;
  the one differing line is the pre-existing idle-bobbing auto-named box
  (BoxShape3D 1.120×1.120×0.860, parent `@StaticBody3D@2092`, owner
  `@Node3D@2058`) at xz **(−1.457, 25.626) → (−1.456, 25.626)** (1 mm in
  X; own old hash `21e6000c0700f437`, new `668d530b0700f437`; 376's own
  logs differ 1 mm the other phase, −1.456 vs −1.455). Not a collider
  change.
- Pickups hash `fa5dd4af3021c94e` (40), portals `b3d19569a213654c` (6),
  named finds `94184cbe9ffe8a53`, story `bfbc5745f1bbcd88` with
  `landmark=<null>`, 22 hub nodes, lanterns, 7 defs and all six other zones
  identical.
- Own scope counts: children 494, MultiMeshes 14, colliders 231, pickups
  40, pads 3, pots 3, puffs 2, finds 2, portals 6, stalls 4.

## 6. Look, stills and visibility prose

Own `qa_376_far_views.gd`: **22 checks / 0 failures** on both trees (old
20 s, new 20 s); 7 old + 7 new 1152×648 stills opened at full size
(`godot/build/qa/377-audit/views-old/`, `views-new/`), plus crops of the
new stills around the waystar rows and the gate. Own table (old → new:
mean / structure / colours / near / draws / prims):

| Stand | Tree | Mean | Structure | Colours | Near | Draws / prims |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| arrival | old | 0.534 | 0.135 | 105 | 0.387 | 352 / 759,827 |
| arrival | new | 0.535 | 0.137 | 106 | 0.386 | 353 / 760,347 |
| approach | old | 0.531 | 0.120 | 121 | 0.687 | 310 / 751,181 |
| approach | new | 0.529 | 0.119 | 121 | 0.687 | 311 / 751,701 |
| mid | old | 0.545 | 0.116 | 114 | 0.651 | 157 / 604,065 |
| mid | new | 0.545 | 0.116 | 114 | 0.651 | 158 / 604,585 |
| far | old | 0.508 | 0.082 | 85 | 0.268 | 957 / 1,222,917 |
| far | new | 0.521 | 0.084 | 101 | 0.268 | 958 / 1,223,437 |
| through | old | 0.425 | 0.082 | 61 | 0.340 | 95 / 580,868 |
| through | new | 0.433 | 0.096 | 76 | 0.340 | 95 / 581,244 |
| side-pond | old | 0.506 | 0.125 | 152 | 0.339 | 747 / 1,005,901 |
| side-pond | new | 0.506 | 0.125 | 151 | 0.339 | 748 / 1,006,421 |
| side-far | old | 0.513 | 0.092 | 88 | 0.467 | 201 / 614,071 |
| side-far | new | 0.516 | 0.098 | 94 | 0.467 | 201 / 614,447 |

376's logged table matches its logs exactly (`AUD376_VIEWMEASURE` /
`AUD376_STILL` lines in `godot/build/qa/376-views/` and `376-views-before/`):
far .508→.521 / .081→.083 / 86→103; through .425→.433 / .082→.096 /
61→76; side-far .513→.517 / .092→.098 / 87→94; +1 draw/+520 prims each
stand except side-far +3/+1,064. Own numbers drift within ≤0.002 mean,
≤0.001 structure, ≤2 colours, ≤0.006 near. Own deltas: far +0.013 mean /
+0.002 structure / +16 colours; through +0.008 / +0.014 / +15; side-far
+0.004 / +0.006 / +6; near-bank mean within ±0.002, structure +0.002 /
−0.001 / 0 / 0, colours +1 / 0 / 0 / −1. Draws/prims: +1 draw/+520 prims at
arrival, approach, mid, far, side-pond; **+0 draw/+376 prims at through and
side-far** (376's run: +1/+520 through, +3/+1,064 side-far). That is the
same background-object counter variance 376 recorded; the authored ledger
stays 1 draw / 520 primitives.

**Visibility check (own stills):**

- **far**: both rows of five stand in the fore- and mid-ground along the
  path shoulders; the gate stays fully readable at centre (crest orb, halo,
  flags, beam, posts, banner, hanging lantern). Waystar rows flank the
  path; they do not cover the gate silhouette or the path band.
- **through**: all 10 (five left, five right) recede along the path toward
  the portal stones and `ZoneLantern` area; the path between them is clear.
- **side-far**: left row of five, plus **four** right-row waystars — two
  just behind-left of the child, one just right of the child, one at the
  right edge partly behind foreground foliage (only the middle right-row
  waystar is hidden behind the child). **9 of 10 visible**, not six. Portal
  stones, `ZoneLantern` and path remain clear; the pale gate post and lamp
  halo fill the right foreground.
- **arrival, approach, mid, side-pond**: no waystar is distinguishable in
  the old or new stills; crops of the arrival/approach waystar screen rect
  show plain background (the old and new crops are visually the same).
- Own headless pixel diff (old vs new PNG, threshold 0.03 for "big"):
  arrival 19,666 changed / 9,898 big (bbox spans the frame), approach
  17,105 / 3,533, mid 15,315 / 1,091, side-pond 38,128 / 2,355 — spread
  over animated water/halos/foliage, not localized; far 96,171 / 88,707
  (bbox x 133..1151, y 203..647), through 31,470 / 27,113 (bbox x 281..1118,
  y 136..557), side-far 17,327 / 14,330 (bbox x 324..900, y 263..479).
  Because animated elements differ between separate runs, the diff cannot
  prove occlusion at the near-bank stands; the visual crops do.

**Avenue and crowding:** the two converging shoulder rows read as a
deliberate storybook avenue leading from the gate along the far-bank path
to the portal; the pale/slate/teal/gold family matches the gate, with the
ochre ribbons echoing the banner. They do not crowd the gate (gate read
intact at far; near right-row post large in far/side-far foreground but
outside the gate) and do not crowd the path: all-vertex PATHS min 1.494 m,
corridor across min 1.403 m, 0 inside, spacing between centres 1.193 m.
They begin 3.04 m past the gate line and end 8.56 m past it, so the
near-bank stands carry no visible marker.

**Corrections made to `docs/qa/376-far-gate-look.md` (docs only, commit
`c115214`):**

1. **side-far visibility** — verdict table and §3 said "the left-hand row
   of five and one right-shoulder waystar"; false — 9 of 10 visible (five
   left + four right-row: two behind-left of the child, one right of the
   child, one at the right edge partly behind foliage; only the middle
   right-row waystar is behind the child). Rewritten.
2. **Structure sentence** — said "structure +0.007..+0.014 at the two
   far-bank stands", contradicting its own table (far +0.002, through
   +0.014, side-far +0.006). Rewritten with the per-stand values.
3. **Corridor wording** (verdict table and §2) — "gate line −8 m to
   far_end 2.6 m" rewritten to along-axis la −8.0..+2.6 from the arch
   point (2.6 m on the bridge side, just short of the deck far end), with
   the waystar la range −8.564..−3.037.
4. **Per-stand draws/prims** — "Every stand adds +1 draw/+520 prims except
   side-far" qualified as the logged run, with the 377 audit's own through
   and side-far +0 draw/+376 prims (background counter variance); authored
   1 draw/520 prims unchanged.
5. **Near-bank colour deltas** — stated as fixed (+1 at approach/mid, 0 at
   arrival/side-pond); marked as ±1 run-to-run drift with the own-run
   values (arrival 105→106, approach 121→121, mid 114→114, side-pond
   152→151; far 85→101, through 61→76, side-far 88→94).
6. **"45 fps floor held on all 12 run means"** (verdict row and §5) —
   corrected to **24 stand means** (12 runs × 2 stands; lowest 45.1 fps,
   new approach pair 2; old minimum 53.0 fps, new through minimum
   58.1 fps).
7. **"Before previews (960 wide)"** — the before PNGs on disk are 1152×648;
   viewed downscaled to 960 wide (before `far` also full size); the
   960-wide preview files were not found on disk.

## 7. Performance and cost

**Host state first.** Own `qa_361_vsync_diag.gd` ran at
**08:39:46–08:40:51 UTC** (180 frames/state, 3 checks / 0 failures, 62 s;
log `godot/build/qa/377-audit/logs/vsync.log`): the host was **uncapped**,
not in the 60.5 Hz cap state. Default 94.29 fps (10.605 ms), vsync off
windowed 92.42 (10.820), reassert 91.95 (10.875), borderless 98.05
(10.199), exclusive 98.42 (10.160), 1280×720 134.15 (7.454), vsync on
90.14 (11.094), off again 92.55 (10.805); focus true, refresh 120, host CPU
10–43%. Slower than 376's diag (115.88 default, 111.76 off) but uncapped.

**376's own logs reanalyzed.** 12 cycle logs, 24 samples; every sample
`valid=true capped=false vsync=0 max_fps=0 focused=true refresh=120`; 0
retries, 1 accepted sample per stand/run (attempt 1 only); cache
`imported_files` old 2,154 / new 18,112, `user_shader_cache_files` 279
both; host CPU 2–41%. Own re-run of `godot/tools/qa/376/analyze_pairs.cjs`
reproduces `godot/build/qa/376-far/analysis.txt` byte-identically:
approach +0.953 ms (SD 1.483, CI [−0.603, +2.510], 80% floor 2.114, 4/6
slower; blocks +0.890, +3.290, +1.340, +1.480, −0.510, −0.770); through
−0.010 ms (SD 0.987, CI [−1.046, +1.026], floor 1.407, 4/6 slower; blocks
+0.490, −1.750, +1.050, +0.550, +0.010, −0.410); over22 approach old 34 /
new 153 (95 of 153 in new pair 2), through old 18 / new 12; 45 floor min
45.1 fps; 75 aim 0/6 approach both trees, 2/6 through both. The approach
result is outlier-driven: pair 2 (new 45.1 fps / 22.15 ms, +3.290 ms, host
CPU 41% before) carries most of the sum; excluding it the other five
blocks average +0.486 ms. Through pair 2 is −1.750; other five +0.338.

**Own paired 6+6, session 1** (08:48:35–08:57:17 UTC; clean `5d567b2`
extract vs new tree; one discarded warm-up run per tree; pairs old then
new; Low preset, 1920×1080, 150 frames/sample, warm cache; 12/12 valid,
0 retries, 0 invalid; cache old `imported_files=2140` / new `18112`,
shader 279 both; host CPU 6–42%). Host slowed during this window (single
probe run just after, 08:58:52, read 51.7 fps approach / 59.5 fps through;
sustained runs settled at ~31 / ~44 fps on both trees):

| Stand | Tree | fps mean (range) | ms mean (range) | draws / prims |
| --- | --- | --- | --- | --- |
| approach | old | 31.43 (30.8–32.2) | 31.807 (31.04–32.43) | 310 / 757,179 |
| approach | new | 30.63 (28.0–32.5) | 32.715 (30.72–35.74) | 311 / 757,699 |
| through | old | 44.15 (42.1–45.2) | 22.658 (22.12–23.73) | 93–94 / 582,040–582,184 |
| through | new | 44.17 (42.6–45.8) | 22.657 (21.84–23.47) | 94–95 / 582,560–582,704 |

Paired (new − old, ms): approach **+0.908**, SD 1.829, CI [−1.012, +2.828],
floor 2.607, 3/6 slower (blocks −0.880, +3.820, +2.390, −0.220, +0.670,
−0.330; dropping the largest positive block, pair 2 +3.820: five mean
+0.326, CI [−1.146, +1.798]); through **−0.002**, SD 1.329, CI [−1.397,
+1.393], floor 1.894, 3/6 slower (blocks −0.730, +1.350, −1.890, −0.780,
+1.350, +0.690; dropping largest block in either direction, pair 3
−1.890: five mean +0.376, CI [−0.851, +1.603]).

**Own retry, session 2** (08:59:34–09:08:16 UTC; same protocol, same
extract; 12/12 valid, 0 retries, cache old 2140 / new 18112, shader 279,
host CPU 14–65%). Host still slow:

| Stand | Tree | fps mean (range) | ms mean (range) | draws / prims |
| --- | --- | --- | --- | --- |
| approach | old | 31.12 (30.5–32.2) | 32.138 (31.06–32.76) | 310 / 757,179 |
| approach | new | 30.93 (27.7–32.3) | 32.425 (30.95–36.16) | 311 / 757,699 |
| through | old | 43.60 (41.4–44.7) | 22.947 (22.35–24.16) | 93–94 / 582,040–582,184 |
| through | new | 44.35 (43.0–45.4) | 22.558 (22.00–23.26) | 94–95 / 582,560–582,704 |

Paired: approach **+0.287**, SD 2.018, CI [−1.831, +2.405], floor 2.876,
3/6 slower (blocks +3.770, −1.420, +0.420, −0.800, −1.500, +1.250;
dropping pair 1 +3.770: five mean −0.410, CI [−1.795, +0.975]); through
**−0.388**, SD 1.022, CI [−1.461, +0.685], floor 1.457, 3/6 slower
(blocks −0.990, +0.770, +0.110, +0.300, −2.060, −0.460; dropping pair 5
−2.060: five mean −0.054, CI [−0.840, +0.732]).

**45 fps floor and 75 aim.** In own session 1, 19 of 24 stand means were
under 45 fps (lowest 28.0 fps, new approach pair 2); in session 2, 22 of 24
(lowest 27.7 fps, new approach pair 1). The **old** tree also read
31.1–31.4 fps approach and 43.6–44.2 fps through in these sessions, so the
shortfall is host state and not the waystar family. 376's own logs do hold
the 45 fps floor on all 24 stand means (lowest 45.1 fps, new approach pair
2; old minimum 53.0 fps, new through minimum 58.1 fps) — confirmed by
reanalysis. 75 fps aim: 0/6 in all four sets of both own sessions; 376's
logs: 0/6 approach both trees, 2/6 through both trees (not met overall) —
confirmed.

**Is the cost real?** No session proves a real cost: 376's two paired means
and both own sessions' paired means are all inside their 80% floors, every
95% CI includes zero, and every positive approach mean is carried by one
large positive block (376 pair 2 +3.290; own session 1 pair 2 +3.820; own
session 2 pair 1 +3.770). Through is near zero in all three (−0.010,
−0.002, −0.388). Read as "no measurable cost above this host's noise; the
authored addition is +5,200 triangles and +1 draw". Authored ledger
confirmed: own logs show approach +1 draw/+520 prims in 6/6 pairs of both
sessions (old 310 / 757,179 → new 311 / 757,699 every time); through
varies with background draws (own session 1 prims diff [376, 376, 664, 520,
664, 520], session 2 [520, 520, 664, 376, 520, 664]; 376's own logs old
93–94 / 582,040–582,184, new 94–96 / 582,560–583,104).

## 8. Checks and probes

- Own runs: `qa_376_far_check.gd` 44/0 (12 s; log `logs/check.log`);
  `qa_376_far_views.gd` 22/0 old and 22/0 new (20 s each; `logs/views-old.log`,
  `logs/views-new.log`); `qa_376_dump.gd` 2/0 both (52/53 s;
  `logs/dump-old.log`, `logs/dump-new.log`); `qa_376_far_cycle.gd` 14
  windowed runs per session, all exit 0 with valid samples
  (`cycle-old/`, `cycle-new/`, `cycle2-old/`, `cycle2-new/`); own
  `qa_377_far_frame.gd` 17/0 (13 s, 3 runs; `logs/frame.log`); own
  `qa_377_still_diff.gd` exit 0 (`logs/still-diff.log`).
- All four 376 probes call `_complete()` on their last line
  (`qa_376_far_check.gd:256`, `qa_376_far_views.gd:135`,
  `qa_376_far_cycle.gd:151`, `qa_376_dump.gd:256`, the dump after a final
  `_check(true)`). Own probe ends with `_complete()`
  (`qa_377_far_frame.gd:796`) and uses `_allow_early_exit()` only on its
  missing-node guard. `qa_377_still_diff.gd` is a plain `SceneTree` script
  (a pixel-diff helper, not a QA probe; it reads two PNGs and writes diff
  crops only).
- `grep -n '376\|377' godot/tools/qa/run_suite.sh` has no match (exit 1):
  none of these probes is a suite entry. `godot/tools/qa/376/analyze_pairs.cjs`
  is read-only; own analyzers (`analyze_own.cjs`, `analyze_own2.cjs`) live in
  the ignored build tree.
- Seed test is genuine (independent basis-column extraction, reverse and
  wrong-seed controls 0/10).

## 9. Clean-tree suite

Own suite ran on the committed clean tree `c115214` (376 record corrections +
`qa_377_far_frame.gd` + `qa_377_still_diff.gd`; no runtime change), via
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/377-audit/suite-clean`.
Logs: `godot/build/qa/377-audit/suite-clean/`. Summary (`suite-summary.txt`):

```
suite run 2026-12-17 09:33:25 UTC
commit=c115214f76750032758c403e67b9e97731fcb9ed
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Own recount: 76 logs, 3,461 `^PASS`, 0 `^FAIL`; 76 runner `ok`, 0 `fail`;
`version_stamp.log` 9 PASS / 0 FAIL, all at `godot-alpha.11.67`; each log has
the same PASS count as the matching log in the 376 suite
(`godot/build/qa/376-suite-clean/`). 376's own suite record (`98b2e8e`) was
rechecked on its logs: 76 logs, 3,461 PASS, 0 FAIL, 76 runner ok, `tree=clean`,
exit 0, `commit=3d3a641f2660d9645c36c88f00903388f2b1e5a4`, `suite run
2026-12-17 08:33:57 UTC`, SUITE PASSED.

## 10. Credits and licence

`godot/ASSET_CREDITS.md` has a new section "Project-generated Far gate look
pass (piece 376)" (lines 838–898) and `docs/licence-audit.md` has the
matching row (line 96). Both give source (original project work), Blender
4.5.3, author Starlight Hollow project (kidseib2), MIT licence link, edits,
size, triangles, vertices, surface/layer counts, GLB SHA-256, builder size
and SHA-256, the rebuild note, bounds, origin/foot facts, post description,
runtime wiring and clearances. Checked against the GLB, builder and runtime:

- GLB 45,268 B, 520 tris, 1,020 exported verts, 1 surface, 1 vertex-colour
  layer, SHA-256 `65102875…` — matches.
- Builder 9,548 B, Blender 4.5.3, SHA-256 `2ee2ce4a…` — matches.
- Rebuild note "two clean rebuilds byte-identical (`cmp` clean)" — own two
  rebuilds confirm exactly this.
- Bounds x −0.270..0.270, y −0.060..1.647, z −0.270..0.270, 0.540 m wide ×
  1.707 m tall × 0.540 m deep, foot bottom 0.06 m below origin, foot radius
  0.270 m, 1.647 m above origin — matches.
- Post description (octagonal foot, slate band, upper step, tapered shaft
  with teal band and gold collar, slate neck, gold eight-point star
  0.25/0.13/0.075 with cream disc, teal boss, warm centre bead, four point
  beads, two ribbon tails teal/ochre with gold tips, gold orb finial; "No
  light, lantern, collider or arch is built") — matches builder docstring,
  GLB and own node check.
- Runtime paragraph (seed `0x3761`, yaw then Y scale 0.94–1.06, 10 fixed
  spots, origin `height_at - 0.015`, gap −0.0894..−0.0619, roughness 0.88,
  metallic_specular 0.10, rim 0.10/0.40, shadow off, no collider/Area3D/
  light/script/ZapTarget) — matches.
- Clearances (PATHS 1.494 / 1.508, corridor 1.403 over 8,385, gate post
  feet 2D 3.116, 230 colliders 0 inside nearest 1.081 `FunPickup35`, pad
  18.722, pickup 2D 1.316 / 3D 1.789, find 34.511, portal 13.132,
  `ZoneLantern` 2.390, `BridgeLantern` 4.378, puff 1.489, bridge lamp
  4.565, `PathLantern5/6` 4.221, spacing 1.193) — match own measurements
  (nearest collider is bob-phase dependent 1.081–1.101 m; still 0 inside).
- No third-party mesh, texture, font, audio or reference image added.

No credit or licence change was needed; all corrections were in the 376
record only.
