# Piece 463 — independent audit of piece 462 (GLB/runtime flicker fixes)

Date: 19–20 December 2026. Branch `godot-development`. Start HEAD = origin =
`b852fc3d140958832851838b00ddae59eb2b0060` (`462b`, tree clean). Piece 462 is
`5c4b2a0` (code, assets, docs), `327fdaf` (test pin re-baseline + close-up
`.uid`) and `b852fc3` (record `docs/qa/462-glb-flicker.md`).

This audit changed no game code, asset, test, probe or threshold. All runs used
two detached worktrees: `.worktrees/463` at `b852fc3` and `.worktrees/463-old`
at `88af11c` with the new guard copied in. Evidence is in the git-ignored
`godot/build/qa/463/` (own full suite) and `godot/build/qa/463-work/` (own
dump, scan, GLB parse, guard logs, view logs, helper scripts). Both worktrees
were removed after the docs commit. No export was made.

## Verdict

**PASS WITH CORRECTIONS.** Every claimed code, GLB, guard and suite change is
real and the named separations reproduce. Seven documentation corrections are
needed (wrong "average" labels, two misattributed wishing-lantern pairs, an
incomplete residual list, an unmeasured shadow example, missing run-to-run
variance in the scan, and fixed-stand totals). No functional defect was found.

## 1. Diff from `88af11c` to `b852fc3`

`git diff --name-status 88af11c b852fc3` lists 21 files, all claimed or
disclosed in the record:

- 5 rebuilt GLBs: `island-arch.glb`, `lantern-moon-observatory.glb`,
  `cove-lighthouse.glb`, `wishing_lantern.glb`, `quest/treasure_chest.glb`.
- 5 runtime files: `island_runtime.gd` (arch root +4 mm, title layer offsets,
  shadow clearance 0.004 → 0.010), `lesson_station.gd` (SortingHollow fixture
  y 0 → 0.004), `stage_dressing.gd` (plate clustering/separation),
  `render_style.gd` (blob shadow 0.018 → 0.022), `scenery.gd`
  (`cap_bottom = false` on stone slab body).
- 4 builders: `build_cove_lighthouse.py`, `build_quest_models.py`,
  `build_wishing_lantern.py`, `tools/blender/build_w09_setpieces.py`.
- Guard `qa_458_flicker.gd` (422 added lines, 0 deleted), new evidence script
  `qa_462_closeups.gd` + `.uid` (disclosed in §6), test
  `island_hours_smoke.gd` (pin re-baseline, disclosed in §8).
- Docs: `docs/qa/462-glb-flicker.md` (new), `docs/qa/460-zone-puffs-3.md`,
  `godot/ASSET_CREDITS.md` (disclosed corrections/hash updates).

No extra changed file exists. `run_suite.sh` has a 0-line diff. The record
attributes each GLB to the right builder in §2 (arch + observatory builder is
`build_w09_setpieces.py`; lighthouse, wishing lantern and chest use their own
scripts).

## 2. GLBs and own 458 scan

Own GLB parse (old blobs from `88af11c`, new from `b852fc3`; GLB JSON + BIN
accessors):

| GLB | old bytes / sha | new bytes / sha | tris old → new | mesh nodes | min y old → new |
|---|---|---|---|---:|---|
| island-arch | 224,768 / `b1956a39…` | 224,768 / `2c34323f…` | 3,040 → 3,040 | 1 | −0.325 → −0.325 |
| lantern-moon-observatory | 399,872 / `0784b606…` | 399,872 / `aa8b4b5f…` | 5,500 → 5,500 | 1 | −0.19211 → −0.19211 |
| cove-lighthouse | 516,320 / `af579ff7…` | 516,320 / `431a0504…` | 8,112 → 8,112 | 7 | 0.000 → 0.000 |
| wishing_lantern | 196,560 / `23f5ea0a…` | 199,176 / `0afb83a0…` | 9,836 → 9,806 | 13 | 0.000 → 0.000 |
| treasure_chest | 120,064 / `f521e91d…` | 120,068 / `4c706bea…` | 2,016 → 2,016 | 9 | −0.330 → −0.330 |

All hashes and sizes match `ASSET_CREDITS.md`. No mesh node is lost or added in
any of the five. `wishing_lantern` loses exactly 30 triangles: the 32-gon Foot
top cap. Materials, surfaces, animations (0) are unchanged. No collider or
interaction point was edited: the runtime diff changes only art lifts, quad
center offsets and shadow clearance; `stage_dressing.gd` adds no
StaticBody/CollisionShape/Area3D; the arch and SortingHollow lifts are on
visual nodes.

Own scan run: `dump_458_geometry.gd` in the clean `b852fc3` worktree, then
`zfight_scan_458.py` (same defaults: 15 mm, 0.2 cm², |nA·nB| ≥ 0.995).

Named pairs from my scan (all match the record to 0.01 mm):

| pair | own scan after |
|---|---|
| Lighthouse_Cove_stone vs Wet_slate | maxsep 13.56, **142,005.08 cm², min 5.48 mm**, 135 tri |
| Lighthouse_Cove_stone vs Warm_window | maxsep 10.13, **2,169.05 cm², min 5.42 mm**, 24 tri |
| Lighthouse_Cove_stone vs Tide_door | 6.69 mm, 942.22 cm², 4 tri |
| treasure_chest body vs lock | **10.80 mm**, 635.03 cm², 2 tri |
| SortingHollow base vs StaticBatch1 | **4.00 mm**, 1,743.40 cm², 15 tri, 6 stations |
| IslandArch vs Walkable | 4.15 grove, 4.14 peaks, 4.08 words, **4.19 cove**, 4.43 / 4.21 min hollow |
| IslandArch self | **5.95 max / 3.96 min mm**, 1,032.99 cm², 25 tri (grove, cove, hollow) |
| MoonObservatory self | **5.34 mm min**, 5,541.68 cm², 15 tri |
| Wishing lantern | Paper vs StaticBatch1 14.60 max / 8.99 min (84 tri); StaticBatch0 vs StaticBatch1 13.40 mm (16 tri); no Foot row |
| Puzzle slabs | no stage-slab row in any zone; cove Mesh4 vs StaticBatch11 1.95 mm, 1.93 cm² (4 tri) |
| Title panels | no TitleFrame / TitlePlate row in any zone |

Every named pair is above 0.5 mm; the worst named pair is 3.96 mm on the arch's
own surfaces. GLB and runtime visual geometry keep their meshes: for the seven
zones the dump node counts are 483 / 1,591 / 2,302 / 905 / 1,352 / 1,330 / 1,406
(cove has 4 more `Oddities` child meshes than the archived dump, see §6).

Own per-zone summary (after), versus the record's archived `scan_after.txt`:

| zone | tris mine / record | surfaces | cop pairs mine / record | cop tri pairs mine / record | crossings mine / record |
|---|---|---|---|---|---|
| meadow | 81,598 / 81,598 | 236 / 236 | 47 / 44 | 772 / 680 | 48 / 48 |
| grove | 333,462 / 333,462 | 865 / 865 | 188 / 192 | 2,742 / 2,826 | 200 / 198 |
| falls | 260,178 / 260,178 | 801 / 801 | 281 / 281 | 5,629 / 5,629 | 216 / 216 |
| peaks | 165,473 / 165,473 | 396 / 396 | 107 / 108 | 3,384 / 3,385 | 118 / 118 |
| words | 252,638 / 252,638 | 608 / 608 | 225 / 225 | 4,450 / 4,450 | 148 / 148 |
| cove | 215,635 / 214,207 | 418 / 414 | 121 / 118 | 2,498 / 2,414 | 122 / 122 |
| hollow | 323,226 / 323,226 | 393 / 393 | 93 / 92 | 3,095 / 3,088 | 102 / 98 |

The big drops the record reports (grove 346,782 → 333,462; falls
292,428 → 260,178; peaks 180,293 → 165,473; words 260,138 → 252,638; cove
229,147 → 214,207; hollow 328,926 → 323,226) reproduce. The small residual
differences are run-to-run scene variance (see correction 6).

## 3. Guard honesty

Own runs of `qa_458_flicker.gd` (headless, Dummy audio):

- Fixed tree `b852fc3`: **51 checks, 0 failures, exit 0**, 43 s
  (`463-work/probe_new.log`). Check line: `QA qa_458_flicker: 51 check(s),
  0 failure(s), 43 s`. The shadow summary line reads `87 contact shadows
  checked, 0 flat quad(s)` (see §3).
- Observation, not a doc claim: the guard's shadow summary line reads
  `87 contact shadows checked` on my run; the archived `462-work/probe_new.log`
  reads `54` (per zone 2 / 13 / 16 / 12 / 16 / 14 / 14 versus 3 / 8 / 8 / 8 /
  9 / 8 / 10). The 51-check count and 0 failures reproduce.
- Pre-fix worktree `88af11c` with only the new guard copied in: **51 checks,
  22 failures, exit 1**, 22 s (`463-work/probe_old.log`). Failures by class:
  5 puzzle-slab zones (grove, falls, peaks, words, hollow), 6 title layers,
  7 island arch (including meadow), 1 chest, 1 lighthouse, 1 SortingHollow,
  1 wishing lantern = 22. Example lines match the record: `TitleFrame (0.0 mm)
  and TitlePlate (0.0 mm)`, `treasure_chest body vs lock: coplanar faces
  0.00 mm apart over 317.51 cm2`, `Lighthouse_Cove_stone vs Lighthouse_Wet_slate:
  coplanar faces 0.08 mm apart over 5.42 cm2`, `wishing_lantern Foot vs Gilt
  lower rim: coplanar faces 0.00 mm apart over 0.29 cm2`.

`git diff --numstat 88af11c b852fc3 -- godot/tools/qa/qa_458_flicker.gd` is
`422 0`: the diff is additions only, so the 19 original checks are untouched.
The guard's new thresholds (5 mm same-place, 0.5 mm coplanar, 2e-5 m² overlap,
3 mm arch/SortingHollow lift, 15 mm title depth) are new checks, not changes to
old ones. No budget was raised. `island_hours_smoke.gd` changes only two exact
pins (495 → 419 and 573 → 459) and keeps both as exact equality checks; the
record discloses it.

## 4. Own full Windows suite

`qa.ps1 -Out godot/build/qa/463` from the clean `.worktrees/463` at `b852fc3`
(fresh output folder), own `463-work/suite_runner.log`:

```
suite run 2026-12-20 00:34:08 UTC
commit=b852fc3d140958832851838b00ddae59eb2b0060
tree=dirty
entries=91
pass-lines=4443
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Own count over the 91 per-entry logs: 4,443 `PASS` lines, 0 `FAIL` lines.
  This reproduces the record's 91 / 4,443 / 0 / `SUITE PASSED`.
- `tree=dirty` is the known fresh-worktree import effect: Godot's first
  `--import` rewrote 1,019 tracked `.import` files with line-ending-only
  changes. `git diff --numstat` was 0 lines and `git status --porcelain`
  outside `.import` files was empty. No tracked content changed. The record's
  `tree=dirty` note about the untracked record file is plausible but different:
  my run used a fresh worktree and still printed `tree=dirty`.
- `flicker.log`: 51 checks, 0 failures, 42 s, 87 shadows. `island_hours.log`:
  `The Cove stage batches exactly 419 authored source meshes (got 419)` and
  `All 459 authored stage meshes remain after batching (got 459)`. `guard_fixture`
  failed loud as designed (exit 1, 2 failures). All 91 entries passed.

## 5. Fixed-stand draws / primitives / objects (own runs)

`qa_454_views.gd` through `qa.ps1 -Scenario`, windowed, D3D12 `12_0`
(`V454_ENV adapter=AMD Radeon Graphics api=12_0 window=(1280, 720) warm=12`),
AMD Radeon Graphics, 1280×720, forward_plus, HUD hidden. Cache state: fresh
worktree `.godot` import for both trees; per-zone runtime cache is cold on
first zone load each run (fresh save), 12 warm frames before each read; no
cold-GPU/cache-cleared run and no frame-time measurement. Own before = old
worktree `88af11c`; own after = `b852fc3`.

| zone | own before (draws / prims / objects) | own after | record before → after |
|---|---|---|---|
| meadow | 472 / 704,742 / 544 | 472 / 704,742 / 544 | 472 / 704,742 / 544 → 472 / 704,742 / 544 |
| grove | 488 / 802,010 / 602 | 439 / 779,783 / 554 | 486 / 800,762 / 598 → 437 / 778,151 / 549 |
| words | 91 / 705,028 / 107 | 91 / 705,028 / 107 | 91 / 705,028 / 107 → 91 / 705,028 / 107 |
| cove | 139 / 709,602 / 151 | 137 / 707,718 / 149 | 139 / 709,602 / 151 → 137 / 707,718 / 149 |
| falls | 427 / 770,244 / 479 | 368 / 742,950 / 420 | 426 / 769,956 / 478 → 369 / 743,238 / 421 |
| peaks | 331 / 776,410 / 395 | 299 / 761,338 / 363 | 331 / 776,410 / 395 → 299 / 761,338 / 363 |
| hollow | 125 / 220,383 / 129 | 126 / 220,375 / 130 | 125 / 220,383 / 129 → 125 / 220,375 / 129 |

Meadow, words, cove and peaks reproduce to the count. Grove, falls and hollow
differ: my grove delta is −49 / −22,227 / −48 (record −49 / −22,611 / −49); my
falls delta is −59 / −27,294 / −59 (record −57 / −26,718 / −57); my hollow
after is 1 draw and 1 object above my before and matches the record's
primitives (220,375) but not its draws/objects (record 125 / 129). The record's
numbers are not fully reproducible; the direction and rough size of the change
are confirmed. The record does not state this ±1–2 draw / up to 1,632 primitive
/ 5 object spread.

## 6. The seven 461 corrections and remaining rows

461's audit has six numbered corrections (1–6, with 6 optional cosmetic);
correction 1 spans two files, giving seven edits. All seven are present in
`b852fc3`:

1. `godot/ASSET_CREDITS.md:448` — `build_hollow_puffs_460.py` (5,416 B).
   Blob size measured 5,416 B.
2. `docs/qa/460-zone-puffs-3.md:55` — 5,416 B.
3. `docs/qa/460-zone-puffs-3.md:28` — `check_pack.ps1` line 5.
4. `docs/qa/460-zone-puffs-3.md:143` — table header has `State`.
5. `docs/qa/460-zone-puffs-3.md:154–159` — spread note with 461's audit
   numbers and "before/after" wording replaced.
6. `docs/qa/460-zone-puffs-3.md:162–167`, `226–228`, `230–233` — camera is not
   bit-identical; 2.9 mm is inside run drift; "identical" holds only for the
   logged pair.
7. `docs/qa/460-zone-puffs-3.md:237` — "all seven zone builder scripts".

Residual rows: the record's per-zone residual list matches my scan for every
row it names (meadow Scarf 2.52/1.99 and Satchel 2.16 and ZoneLantern 8.00;
grove PopPad0 13,408.56 cm² at 0.02; falls WindPerch 148,995.99 / 129,599.99 at
0.00, WindColumn 69,704.47–69,742.54 at 0.00, LedgeShelf 32,300 at 0.00 and
the 872.44 / 612.74 / 602.75 / 429.71 puzzle-art rows; peaks bridge
`measure-bridge-static2` vs `static4` 3,536.72 at 0.00, art vs bridge 4,762.74 /
3,164.50 at 0.97; words Puzzle4 vs library 22,539.77 at 0.75, StorysongStage
4,232.00 at 0.01, story_page cover 298.83 at 0.00; cove Mesh4 vs StaticBatch11
1.93 at 1.95, SortingHollow rings 12,440.31 at 5.00; hollow StaticBatch26 vs
Walkable 790.80 at 1.05/0.17 and art vs StaticBatch2 64.95 at 2.35).

No row the record calls 0.00 mm is now fixed; none that it calls fixed is still
0.00 mm. No named target pair (slabs, title, arch, lighthouse, chest,
SortingHollow, observatory, wishing lantern) is at 0.00 mm. However the
record's list is not exhaustive; the scan still prints these 0.00–0.01 mm rows
that the record does not name: grove `QuestTarget` unnamed pair 1,019.99 cm² at
0.00 mm (4 tri) at (−0.04, 2.34, 18.13), grove 2.71 and 1.89 cm² pairs; falls
CountingWheel 3 pairs at 1,326.00 cm² / 0.00 mm, LedgeShelf 14,508 cm² at 0.00,
Rotor_Mill_oak vs Rotor_Sawn_paddle 3,219.79 cm² at 0.01. The only
`INSIDE GROUND` flag is words-library at −14.9 mm, as the record says.

## 7. Seam / step at the player's eye, and limits of stills

- Title panels: I inspected `462-work/title-grove.png` (free camera, 1280×720,
  straight on). The three layers align with no visible seam or step. The code
  gives `QuadMesh.center_offset.z` −0.02 and +0.01 to the two `TitleFrame`
  quads and +0.04 to `TitlePlate` (30 mm frame-to-frame, 60/30 mm
  plate-to-frame), and every layer has `no_depth_test = true` with
  `render_priority` 1 (frames), 2 (plate), 4 (label). The depth offsets
  therefore set draw order between the two same-priority frames and do not
  affect the depth test; `BILLBOARD_FIXED_Y` keeps the layers facing the camera
  about Y, so the offset shows only as depth parallax, not as a lateral seam.
  A moving camera, oblique angles and other aspect ratios were not viewed, so
  a shift while turning cannot be excluded from these stills.
- Puzzle slabs: I inspected `462-work/slab-grove.png` (downscaled; free camera
  raised above the stage at about 4 m). The clustered slabs read as a stepped
  round stone base; the 4 mm height and 1.5 % radius separations are not
  visible as a gap or step there. What the stills cannot judge: a 4 mm raised
  slab foot at grass height from a child's eye height, from a low or grazing
  angle, under other lighting, or in motion; the slab foot is where a 4 mm
  step could read as a lip or shadow line. The 18 stills are free-camera
  evidence only, and I viewed 2 of them.
- Runtime fixes not visible in stills: flicker itself is temporal; single
  frames cannot prove it is gone. No frame-time measurement was made.

## 8. What is only claimed or not proven

- Run 1 of 462's suite is verified from archived files:
  `462-work/suite_run1_failed_island_hours.txt` reads `commit=5c4b2a088…,
  tree=dirty, entries=91, pass-lines=4441, fail-lines=2, exit=1, SUITE FAILED:
  1 script(s)`, and `suite_run1.log` shows only `island_hours` failed. Run 2
  ("stopped, no summary") cannot be verified: no run-2 log or summary is kept.
- 462's scan-before numbers were not re-measured by me from `88af11c`; I
  verified the fixed-tree side and the GLB old blobs, and the before rows only
  as archived evidence.
- The 18 close-up stills and the 20 before/after stills were not re-shot; I
  viewed 2 stills. All other stills are unexamined by me.
- No manual playthrough, no live flicker observation, no controller/touch/
  gamepad test, no frame-time or FPS measurement, and no Windows export or
  pack check (none exists for 462).
- Run-to-run scene variance cause is not isolated (cove showed 4 extra
  `Oddities` child meshes in my dump); it is measured, not explained.

## 9. Corrections

1. `docs/qa/462-glb-flicker.md:61`: "5.95 avg / 3.96 min mm" — the scanner
   column is `maxsep`, not an average. Change "avg" to "max" (and same for
   line 67).
2. `docs/qa/462-glb-flicker.md:67`: the 14.60 mm max / 8.99 mm min / 84-tri
   row is `Paper` vs `StaticBatch1`, not `StaticBatch0` vs `StaticBatch1`. The
   nearest `StaticBatch0` vs `StaticBatch1` row is 13.40 mm over 21.01 cm²
   (16 tri). Also "avg" → "max".
3. `docs/qa/462-glb-flicker.md:68`: the 14.40 mm row is `Gilt lower rim` vs
   `Paper`, not `Foot` vs `Gilt lower rim`. No `Foot` row remains.
4. `docs/qa/462-glb-flicker.md:78–88` (§3): the list says "Top remaining rows …
   (all outside the 462 target list)" but omits remaining 0.00–0.01 mm rows in
   `scan_after.txt`: grove `QuestTarget` 1,019.99 cm² at 0.00 mm (4 tri),
   grove 2.71 / 1.89 cm² rows, falls CountingWheel 1,326.00 cm² at 0.00,
   falls LedgeShelf 14,508 cm² at 0.00, falls Rotor_Mill_oak vs
   Rotor_Sawn_paddle 3,219.79 cm² at 0.01. Either name them or say the list is
   the largest rows, not all rows.
5. `docs/qa/462-glb-flicker.md:109–116`: the example "meadow 40.6, words 36.7,
   peaks 2.1" is not in the archived scan (meadow reports 0 shadow nodes before
   and after; only one visible meadow shadow exists); "no longer under any
   mesh" is wrong wording: these shadows still have `support=Walkable` with
   positive gaps (my scan: words Friend1 27.9, Friend0 83.8; peaks Friend1
   13.5, Friend0 73.3 mm). Reword to "positive gap above Walkable". The
   cove Friend2 value is 54.0 mm in my scan, not 56.1 mm (sample variation).
6. `docs/qa/462-glb-flicker.md:16–28` (§1), `125–156` (§5) and §2: add the run-to-run scan variance
   measured here: my scan gives cove 215,635 tris / 418 surfaces / 121 pairs /
   2,498 tri pairs (record 214,207 / 414 / 118 / 2,414), meadow 47 / 772 (44 /
   680), grove 188 / 2,742 (192 / 2,826), peaks 107 / 3,384 (108 / 3,385),
   hollow 93 / 3,095 (92 / 3,088), crossings 200 / 102 (198 / 98); named pair
   separations reproduce to 0.01 mm.
7. `docs/qa/462-glb-flicker.md:176–184` (§6): the fixed-stand table does not
   reproduce for grove, falls and hollow after (own pair: grove 488 / 802,010 /
   602 → 439 / 779,783 / 554; falls 427 / 770,244 / 479 → 368 / 742,950 / 420;
   hollow 125 / 220,383 / 129 → 126 / 220,375 / 130). State the measured
   spreads or replace the table with a repeat-run range.

## 10. Not proven

- 462's run 2 (stopped, no summary).
- 462's scan-before table from my own old-tree dump.
- The 18 close-ups / 20 before-after stills beyond the two I viewed.
- Live flicker absence, seam/step judgment in motion or at child eye height,
  frame time, any exported build, audio, manual play.
