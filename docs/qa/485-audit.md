# Piece 485 — independent audit of the piece 483 scenery batching change

Date: 20 December 2026 (UTC). Branch `godot-development`, start HEAD = origin =
`384c70ab78d64590b422574f675b4213ac237540` ("483: record the draw and material
cut at the fixed stands and pickup window"), tree clean. Code commit `d202524`
("483: merge static puzzle stages, grove story dressing and loose meadow
primitives"), record commit `384c70a` (adds only `docs/qa/483-perf.md`). Host
`ErrorAlly`; no ROG Ally was used. Read-only on code: no game file, test, check,
limit, build or Desktop item was changed. New files are ignored evidence under
`godot/build/qa/485-audit/` (gate), `godot/build/qa/485-work/` (probe
`slab485.gd`, `glb_tree.js`, runs `after-tp-1`, `after-fp-1`,
`unbatched-tp-1`, `census-1`, `stills-485`, `slab-probe`) and this record.

## Verdicts

| # | Point | Verdict |
|---|---|---|
| 1 | HEAD, commit ids, clean tree, exact changed files | **PASS** |
| 2 | Merged groups are truly static; toggles, collision, hidden sources | **PASS WITH NOTE** |
| 3 | Hidden-source design; node lookups inside merged groups | **PASS WITH NOTE** |
| 4 | Full gate rerun on this tree vs 91 / 4,455 / 0 and flicker | **PASS** |
| 5 | Re-measure the six windows; unbatched switch; draw cut and frame time | **PASS WITH CORRECTION** |
| 6 | 40 m cell batching: extra primitives, missing art at edges, stills | **PASS WITH NOTE** |
| 7 | Flicker and coplanar risk in the merged groups | **PASS WITH CORRECTION** |
| 8 | Desktop build, clone 11.78 and main VERSION untouched | **PASS** |

**Safe to keep:** yes. I found nothing wrongly merged, nothing broken in the
gate, and no new flicker row. Two record statements are too strong or wrong,
and one QA guard lost coverage; details are in sections 5 and 7.

## 1. Repo state and files touched — PASS

- `git pull origin godot-development`: already up to date. `git rev-parse HEAD`
  = `384c70ab78d64590b422574f675b4213ac237540`; `git status --porcelain` empty
  (clean) before this record.
- `git log`: `384c70a` (483 record) ← `d202524` (483 code) ← `812bcbc` (482
  audit).
- Code commit `d202524` changes exactly four files, 92 insertions, 4 deletions
  (`git diff --numstat 812bcbc d202524`):
  - `godot/world/adventure/grove_story.gd` +28 / -0
  - `godot/world/adventure/island_runtime.gd` +9 / -2
  - `godot/world/meadow_world.gd` +31 / -0
  - `godot/world/static_geometry_batch.gd` +24 / -2
- Record commit `384c70a` adds only `docs/qa/483-perf.md` (+267 lines).
- `git diff --name-status 812bcbc 384c70a`: those four modified files plus the
  one added record. No test, QA script, check, limit, version file, toolchain
  file or documentation file outside this record changed. All four code files
  are on the static batching path.

## 2. Read the diff: is every merged group truly static? — PASS WITH NOTE

What the diff does, decision by decision:

- **Puzzle stage art in `island_runtime.gd`** (`_ready`, lines 311–316): the
  old `id == "cove"` gate is removed and `StaticBatch.merge_children(stage_art)`
  now runs for every zone that loads `<id>-puzzles.glb`. I read the six GLB node
  trees (`glb_tree.js`): in `grove`, `falls`, `words`, `peaks`, `cove` and
  `hollow` every `Puzzle*Closed` / `Puzzle*Open` / `Puzzle*Step*` group is a
  direct scene root, so each is its own merge root and each batch node is
  parented inside that toggle group. `IslandRuntime._stage_state`,
  `_step_forward` and `_show_partial` only set `visible` on those group nodes
  (and `collision_layer` on the `WalkSurface` bodies), so the toggle still works
  with or without the batch node. No code anywhere moves, scales or swaps a
  material on a node inside `stage_art`; the only other code touching
  `stage_art` is `_hide_unused_stages` (before the merge), `StageDressing`
  (before the merge) and probes/tests. `measure-bridge-static*` is pinned with
  `static_batch_keep` before `merge_children`; `_mergeable` now refuses that
  meta. Measured build groups: Cove 4/419→43 (old), Hollow 1/49→5, Grove
  3/144→30, Falls 19/969→161, Words 7/131→57, Peaks 5/157→37.
- **Collision bodies**: `merge_group` / `_merge_sources` never removes, hides
  or moves a `StaticBody3D` or `CollisionShape3D`. `WalkSurface` is hidden by
  `_attach_stage` and refused by `_visible_to_group`, so its trimesh collider is
  untouched. `glade_gate` in `grove_story.gd` stays a child of `curtain`; the
  batch node joins it under `curtain`, so the whole curtain (mesh + collider)
  still tweens as before. In `meadow_world.gd` the loose merge only hides
  `MeshInstance3D` nodes; none of the loose merged primitives owns a collider,
  and the batcher refuses a mesh with a visible `Node3D` child anyway.
- **`grove_story.gd` `_batch_static_decoration`**: loops the direct `Node3D`
  children except `StorybookCreature` roots and `glade`, then shallow-merges
  inside `glade`'s non-mesh, non-body children. I checked every animated
  reference in that file: `vine`, `log`, `cap` (`entry.prop`), `treadle` and
  `spring` (the lever base), `curtain` and `star` are whole roots whose
  transform or visibility is tweened/toggled, and the batch node is a child of
  each root, so it follows. `star_shine` is inside `star`, which is a child of
  `pedestal`; `merge_group(pedestal, true)` is shallow, so neither `star` nor
  `star_shine` is touched and the pulse still runs. The guardian and the three
  letterlings are `StorybookCreature` roots and are skipped; the rescue alcoves
  (`base`), levers, arch `frame`, guardian `staff`, vines and moss/prop roots
  contain only static meshes plus lights, and lights stay as children of those
  roots. `ClearingMoss` / `ClearingTufts` are added after an
  `await physics_frame`, i.e. after this function runs; they are untouched and
  the moss is transparent anyway.
- **`meadow_world.gd` loose primitives**: direct `MeshInstance3D` children with
  no script, not in `contact_shadow`, not `ContactShadow*`, no
  `static_batch_keep`, grouped per 40 m cell by `global_position` and merged
  with `merge_sources_into`. I checked everything that animates in the meadow:
  `_process` moves `_bell` and `_bridge_lantern` (both `Node3D` roots, not
  `MeshInstance3D`, handled by the older per-child pass as before), and
  `_pennants`, `_market_lanterns`, `_market_fruit`, `_market_strips`
  (`MultiMeshInstance3D`, not `MeshInstance3D`, never seen by this pass). The
  Stalls, Props, PondBridge, `star_tree_alpha8`, terrain and water are refused
  or skipped. `sky_writer` / later `meadow.gd` additions (`crown`, tree restore
  pieces, `star_reward`, nests, trails) are added to other nodes or after
  `MeadowWorld._ready`, so they are not in this merge. Nothing in the merged
  loose set is toggled, hidden, tweened, picked up, hit or material-swapped at
  runtime.

Notes (not defects in this tree):

1. `merge_sources_into` calls `_merge_sources` directly and does **not** run
   the `_mergeable()` guards (`visible`, `top_level`, `visibility_range*`,
   `is_queued_for_deletion`). `merge_group` filters with `_mergeable` before the
   same function, but the Meadow loose pass filters only script / contact
   shadow / meta. Today no loose direct child is hidden, has a visibility range
   or is `top_level` at batching time (I grepped every `hide()`/`visible=false`
   in `meadow_world.gd`: all are inside the Star Tree GLB subtree, which is not
   a loose direct mesh, or contact shadows). A future hidden or ranged loose
   child would be merged and made visible. This is a latent robustness gap.
2. The record says Star Tree is excluded by name. The `star_tree_alpha8` GLB
   root is indeed excluded from the older per-child pass, but the loose Star
   Tree dressing primitives added directly to `MeadowWorld` by `_build_star_tree`
   / `_shape_star_tree` / `_dress_star_tree` (moss patches, glow orb, rune
   ring, vines, leaves, skirt, bark strips, roots) **are** merged into the cell
   batches. They are static (the canopy change uses the `star_tree` root and
   `meadow.gd`'s separate `crown` node), so this is safe, but the record's
   wording is not literal.

## 3. Hidden-source design and node lookups — PASS WITH NOTE

- Hidden sources are `MeshInstance3D` nodes with `visible = false` (or inherited
  hidden through their toggle group). They cost zero draw calls and no GPU
  work; the measured draw cut in section 5 is the evidence. They still cost a
  small scene-tree traversal, and they keep their mesh data in memory (the
  trade that lets `set_tree_enabled` / probes turn batching off in the same
  world).
- Hidden sources keep their names, transforms and parent paths. Code that looks
  inside a merged group:
  - `godot/world/adventure/island_runtime.gd`: `Puzzle*Closed/Open/Step*`,
    `WalkSurface`, `pocket-static*`, `measure-bridge-static*` (pinned visible);
    the toggle groups themselves are not hidden and the pinned meshes stay
    visible.
  - `godot/world/adventure/grove_story.gd`: only keeps direct references to the
    root nodes (`entries`, `vine`, `prop`, `treadle`, `spring`, `glade`,
    `curtain`, `star`, `star_shine`); those roots stay visible, so tweens and
    collision checks are unchanged.
  - `godot/world/meadow_world.gd`: no post-merge lookup by name; the
    `MarketCord*` / `MarketFlag*` names stay on hidden sources.
  - `godot/tools/qa/qa_318_sign.gd` finds `MarketFlag*` and `MarketCord*` by
    name and reads only `global_position` / `global_basis`; it does not need
    them visible and the gate passes.
  - `godot/tools/qa/qa_458_flicker.gd` finds `*-puzzles`, `Puzzle0Closed`,
    `measure-bridge-static*`, `measure-bridge-static3` and `stage_slab`
    holders. `measure-bridge-static*` is kept visible on purpose. Its generic
    slab check filters on `is_visible_in_tree()` and therefore now skips hidden
    slab sources — see section 7.
  - `godot/tests/adventure_smoke.gd` and `island_hours_smoke.gd` read
    `stage_parts` and `stage_art` metas/counts; both pass in the gate.
  - `godot/tools/qa/qa_464_closeups.gd` / `qa_462_closeups.gd` capture or
    filter `stage_slab` visible nodes; these are QA-only tools, not the suite.
- No game code needs a merged source visible or its name changed.

## 4. Full gate rerun — PASS

Command on the committed tree (`HEAD = 384c70a`, `git status` empty):

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/485-audit
```

`godot/build/qa/485-audit/suite-summary.txt`:

```
suite run 2026-12-20 17:10:41 UTC
commit=384c70ab78d64590b422574f675b4213ac237540
tree=clean
entries=91
pass-lines=4455
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Process exit code 0. Matches 91 / 4,455 / 0 exactly. `flicker.log`: `QA
qa_458_flicker: 63 check(s), 0 failure(s), 51 s`, 63 PASS lines, 0 FAIL lines;
the PASS/FAIL row-name list is identical to 483's own `flicker` log (empty
`diff`). Gate was green, so no single-check rerun was needed.

## 5. Re-measure the six windows — PASS WITH CORRECTION

Same harness: `godot/build/qa/483-work/perf483.gd` (verbatim copy of 481's
probe), run through the Windows runner, `-Scenario
build/qa/483-work/perf483.gd`. Same scenes, cameras, 1280x720, windowed,
`d3d12`, `forward_plus`, low quality, vsync off, focused. Every run: adapter
`AMD Radeon Graphics`, api `12_0`, viewport `1152x648`, screen `1920x1080`;
cache warm (`cold=false`, `imported_files=25632`, `user_shader_cache_files=281`);
static memory 284 MB at start, 331–443 MB in the windows. Host CPU at start:
28% (TP after), 24% (FP after), 24% (unbatched), with windows from 16–50% (the
50% sample was a single before/after host reading, not sustained). This host
was in a faster state than during 483's runs for the two fast TP windows (Grove
and Falls), so fps/ms comparisons are noisy; draw and primitive counts are
stable.

Logs: `godot/build/qa/485-work/after-tp-1/perf483.log`,
`after-fp-1/perf483.log`, `unbatched-tp-1/perf483.log`,
`census-1/census483.log`.

### After state, third person (my run vs 483's after)

| Window | draws (483 after) | prims (483 after) | fps | ms mean | rgpu ms |
|---|---|---|---|---|---|
| Grove | 321 (318) | 736,687 (731,238) | 72.9 | 13.71 | 11.96 |
| Falls | 244 (244) | 717,795 (717,795) | 79.6 | 12.56 | 9.66 |
| Words | 98 (98) | 689,782 (689,782) | 60.5 | 16.52 | 8.31 |
| Peaks | 284 (284) | 723,362 (723,363) | 60.5 | 16.53 | 9.94 |
| Meadow pickup idle | 367 (367) | 683,909 (683,893) | 61.1 | 16.37 | 10.85 |
| Meadow pickup window | 368 (368) | 682,986 (683,010) | 59.9 | 16.70 | 11.41 |

Pickup window: `over22=0`, max 20.29 ms, rcpu 1.28 ms, takes 3 at 0/23/46.
Total draws 321+244+98+284+367+368 = **1,682** (483 after 1,679; 483 before
1,867 → −185, −9.9%). Grove's +3 draws and +5.4k prims are run-to-run
variation of moving/particle content (Grove draws_max 322).

### After state, first person (my run vs 483's after)

| Window | draws (483 after) | prims (483 after) | fps | ms mean | rgpu ms |
|---|---|---|---|---|---|
| Grove | 406 (406) | 798,435 (798,427) | 80.5 | 12.43 | 9.57 |
| Falls | 332 (332) | 788,273 (788,310) | 60.4 | 16.54 | 9.83 |
| Words | 108 (108) | 693,194 (693,196) | 60.5 | 16.53 | 8.17 |
| Peaks | 317 (317) | 763,460 (763,460) | 60.5 | 16.52 | 9.55 |
| Meadow pickup idle | 347 (347) | 672,048 (672,281) | 61.2 | 16.34 | 10.15 |
| Meadow pickup window | 350 (350) | 672,240 (672,523) | 60.0 | 16.68 | 10.54 |

Pickup window: `over22=0`, max 17.61 ms, rcpu 1.10 ms, takes 3 at 0/23/46.
Total draws **1,860** (483 after 1,863; 483 before 2,090 → −230, −11.0%).

### After state with the batcher switched off once (TP)

`STARLIGHT_QA_NO_MERGE=1` set in the shell environment, same runner, `-Env
QA481_MODE=tp` (I verified `STATIC263 merge=off` in the log). Draws: Grove 350
(prims 726,269), Falls 262 (717,642), Words 98 (689,776), Peaks 300 (720,293),
pickup idle 420 (680,344), pickup window 421 (679,493). Total **1,851** draws;
batched 1,682, difference −169 draws (−9.1%). fps/ms/rgpu: Grove 77.8 /
12.85 / 11.15; Falls 60.5 / 16.54 / 10.40; Words 60.5 / 16.52 / 9.24; Peaks
60.4 / 16.54 / 10.64; pickup idle 61.0 / 16.38 / 10.93; pickup window 59.9 /
16.70 / 11.07 (`over22=0`).

**Correction to 483's record:** section 3 of `docs/qa/483-perf.md` says "New
behaviour is off under `STARLIGHT_QA_NO_MERGE=1`, like the rest of the
batcher." That is not true for the puzzle stage-art merge: the new block in
`island_runtime.gd` (lines 311–316) has no environment check, and the unbatched
run still printed `StageStaticBatch zone=grove: 3 group(s) ...`, `falls: 19
groups ...`, `words: 7 ...`, `peaks: 5 ...` (and `cove`/`hollow`). Only the
GroveStory and MeadowWorld additions respect the switch (and the older
per-child batching, which the switch also turns off). So the switch gives a
real **partially** unbatched count: it proves Grove (+29 draws), Meadow (+53
idle, +53 pickup) and the older batches cost draws, while the stage-art merge
stayed on in that run and is not switchable without a code change. The cut
itself is still real: the batched state is 1,682 draws against 483's own clean
before log 1,867 (and 1,860 FP against 2,090).

**Material instances** (independent rerun of `census483.gd`, visible unbatched
material ids / distinct complete states at the same stand):
Grove 289 / 157, Falls 201 / 168, Words 298 / 170, Peaks 168 / 133, Meadow
pickup 246 / 115 — every value matches 483's census after exactly.

**Frame time**: no gain shown. My TP Grove/Falls fps are higher than 483's
(72.9 and 79.6 vs 60.3 and 60.5) because the host was in a faster state; my
unbatched run in the same state was 77.8 and 60.5 and my FP Grove was 80.5 vs
483's 88.0. GPU ms stayed in the same ~8–12 ms band with ±1 ms run-to-run
spread (for example Falls TP 9.66 ms batched vs 10.40 ms partially unbatched,
Grove 11.96 vs 11.15). No fps claim is supported; the draw and material cuts
are.

## 6. 40 m cell batching risk — PASS WITH NOTE

- Primitives rose by up to ~1.3% against 483's before logs: TP Grove +8,144
  (+1.12%), Falls +1,900 (+0.27%), Meadow +2.6k (+0.4%); FP Grove +9,696
  (+1.23%), Falls +6,425 (+0.82%), Meadow +8.4k–8.7k (+1.27%). This is the
  cell-batch bounding-box trade the record already admits (a merged cell draws
  its off-centre pieces while the cell box is inside the frustum).
- Draws at cell level on the whole meadow: `STATIC263 merge=on groups=9
  sources=556 batches=102` (483 before: groups=7, sources=266, batches=38),
  i.e. 290 loose sources folded into 64 cell batch draws; each cell keeps one
  bounding box per material.
- I viewed the two fresh stills myself at 1280x720 (downscaled copies):
  `godot/build/qa/485-work/stills-485/after485_falls.png` and
  `after485_meadow_pickup.png`, and compared them with 483's
  `stills-after2/after_falls.png` and `after_meadow_pickup.png`. Falls shows
  the path, ground, character, Honey, ground props, stall edge and HUD intact;
  Meadow pickup shows the pickup ring, path, fences, posts, market/stall edge,
  flower barrels and HUD intact. No visible prop is missing in either frame;
  the only differences are animation phase (grass blades, pennant/flag frames,
  motes, creature breathing). Both are fixed stands only: I did not walk or fly
  a cell edge, so "nothing disappears at a cell edge anywhere" is not proven by
  these two frames.

## 7. Flicker and coplanar risk — PASS WITH CORRECTION

- Flicker guard in the gate: `63 check(s), 0 failure(s)` — 63 PASS / 0 FAIL,
  same 63 rows as 483's log (no new row, none dropped).
- Pinned Peaks meshes: `island_runtime.gd` finds every `measure-bridge-static*`
  under `stage_art` and sets `static_batch_keep` before `merge_children`;
  `_mergeable()` returns false for that meta, so the meshes stay authored and
  visible. `qa_458_flicker.gd` reads them by name and visibility
  (`_peaks_bridge_line`) and reads `measure-bridge-static3` against the
  `stage_slab` holders' hidden mesh geometry (`_peaks_bridge_slab_line`, which
  does not filter on visibility), so the Peaks bridge checks remain live.
- The merge adds no geometry and moves nothing: `merge_group` /
  `_merge_sources` append the exact vertices, normals, UVs, colours and
  material state at the exact local transform, and the batch node sits in the
  same toggle group. Two source faces that overlapped before still overlap at
  the same depth; merging does not create a new pair. The one within-group
  risk the guard exists for — replacement slabs stacked at the same top plane
  — is now **not checked by the generic slab check** on merged zones:
  `_puzzle_slabs_line` in `qa_458_flicker.gd` collects the `stage_slab`
  children, then skips any that are `not is_visible_in_tree()`. My probe
  `slab485.gd` (scene booted through the same runner) counted per zone:

  | zone | slab holders | slab meshes | visible slab meshes | hidden batch sources | stage batch nodes |
  |---|---|---|---|---|---|
  | grove | 12 | 24 | 0 | 24 | 30 |
  | falls | 43 | 86 | 0 | 86 | 161 |
  | peaks | 18 | 36 | 0 | 36 | 37 |
  | words | 11 | 22 | 2 | 20 | 57 |
  | cove | 19 | 38 | 0 | 38 | 43 |
  | hollow | 7 | 14 | 0 | 14 | 5 |

  So the line "zone X puzzle stage slabs clear of each other" now passes with
  zero slabs compared on Grove, Falls, Peaks, Cove and Hollow, and 2 of 22 on
  Words. Cove was already in that state before 483 (Cove stage art was already
  merged); 483 newly empties it for Grove, Falls, Peaks, Words (mostly) and
  Hollow. The Peaks bridge-vs-`stage_slab` check is unaffected, and no new
  flicker or coplanar failure was found, but a guard that was meant to catch
  stacked slabs is now mostly blind. Fixing it (reading hidden slab geometry
  instead of `is_visible_in_tree()`) is a QA change I did not make under the
  read-only rule.
- **Record correction:** 483's record lists stage-art merges for Grove, Falls,
  Words and Peaks. The code also merges `hollow-puzzles` (1 group, 49 sources
  → 5 draws, verified in the probe and the `StageStaticBatch zone=hollow` log
  line); `cove` was already merged.

## 8. Desktop build, clone and main VERSION — PASS

- `Desktop/StarlightHollow-11.78`: 20 files, 211,381,322 bytes; EXE SHA-256
  `3703c5297d2e3854f68d77475cbace8cb109ad98a1537b995b2c381d2300e647`;
  `Desktop/StarlightHollow-ally-11.78.zip` SHA-256
  `795c7becd8cdb060e6e856f6b15577f5cf6c20120eab2777008e206894b898c2`; Desktop
  has 25 entries. Identical to the 482 audit; last-written times are from
  before 483 (04:54 local, 12:54 UTC).
- Clone `freebuff/projects/starlight-build-11.78`: HEAD
  `534fdad30ffa7932cea97c7e4aa24ab465298786` (same as 482 audit), `git status
  --porcelain` empty, last commit 20 December 04:15 local.
- `godot/VERSION` = `godot-alpha.11.75`; `godot/project.godot`
  `config/version="godot-alpha.11.75"`. Neither commit in 483 touches them.

## What is still not proven (needs the real Ally or a human)

- No run on the ROG Ally or in the slow host state (the 43.8 fps pickup window
  seen in piece 343); no frame-rate gain is proven for either.
- The cell-edge look has two fixed-camera stills only; a walk/flythrough of the
  40 m cell borders and a fresh visual pass over the merged Grove, Falls, Words
  and Peaks stages at child eye height is still a human check.
- The `_puzzle_slabs_line` coverage loss is measured, not fixed; any decision
  to fix the guard belongs to a follow-up code/QA piece, and fixing it could
  reveal the slab pairs the check was written for (though 483's geometry is
  unchanged from the tree that passed the pre-merge check).
- `STARLIGHT_QA_NO_MERGE=1` does not disable the stage-art merge; a clean
  same-build full A/B needs a small environment check in `island_runtime.gd`
  (not changed here).
