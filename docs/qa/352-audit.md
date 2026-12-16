# 352 audit — independent audit of piece 351 (Grove weakest-zone pass)

Audit date: 16 December 2026. Repo `StarlightHollow`, branch `godot-development`,
start HEAD = origin = `166ced6b6b2538a1b096e1a56a7dbe86f6677912`, tree clean,
version `godot-alpha.11.67` (`godot/VERSION`, no diff).

Audit only: this file is the only tracked addition. No art, game, probe, suite,
version, export or seal change. All private probes, extracted trees and logs
used here are in temp or in ignored `godot/build/qa/` folders.

## Verdicts

| # | Claim | Verdict |
| --- | --- | --- |
| 1 | Scope: only the Grove changed, and only the four listed things; no pickup/story/portal/gameplay change; nothing blocks a walk line; nothing hides a pickup | **Partly proven** — Grove-only is true and pickups/story/portal/gameplay are unchanged, but the change list is incomplete: skipping the two shared layers also re-rolled the Grove's random trees (and their colliders), both ridge/horizon rings and all 56 cloud puffs, which the record does not mention; one pickup (index 15) now sits 0.25 m from a re-rolled tree trunk |
| 2 | Landmark asset: file, sha256, triangles, builder, credits and licence rows | **Proven** — with a bit-reproducibility note: rebuilding the committed builder gives identical size, JSON and counts but not a byte-identical hash |
| 3 | Suite and the count that moved: 3,456 → 3,459 explained by three removed layer checks and three real new checks; full suite on clean `166ced6` | **Proven** — `qa_ground_sites.gd` diff is +21 lines only, the three removed checks are the layers that are gone, the three added checks run on the real new nodes, my own suite run gives 75 / 3,459 / 0 / exit 0 / SUITE PASSED |
| 4 | Zone claim: nine ranked stands, one still per zone, 1280×720, from the named stands; Grove before/after opened | **Proven** — all 9 survey stills and 6 Grove view stills exist at 1280×720 from the named stands/looks; my own read agrees the Grove now reads as its own place, with the arrival crowding and quill-tip crop the record already admits |
| 5 | Perf: matched interleaved pairs, warm cache, Low, host 8–34%, prims/draws, `imported_files` 2104 vs 17012 | **Partly proven** — the counter is the `.godot/imported` cache file count (tree property, not game content; within-tree constant and shader cache equal, so the workloads are comparable) and prims/draws reproduce, but my own matched quad shows ~6% slower mean frame time at both stands after 351, not "inside noise"; host noise overlaps that, so I cannot confirm the "inside noise" verdict either |
| 6 | No bump, no export, no seal, tree clean, HEAD = origin, no fog/exposure ceiling raised | **Proven** |

## What I ran (commands and logs)

All commands ran from the repo root unless noted; `qa.ps1` runs from `godot`
(`-Out` is relative to `godot`).

| Run | Command | Logs / output |
| --- | --- | --- |
| Full suite on clean `166ced6` | `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/352-suite` | `godot/build/qa/352-suite/` (75 logs, `suite-summary.txt`) |
| Private audit probe (current tree) | `... qa.ps1 -Scenario build/qa/352-probe/audit352_probe.gd -Out build/qa/352-probe` | `godot/build/qa/352-probe/audit352_probe.log` (23 checks, 0 failures, 26 s); `C:/Users/error/AppData/Local/Temp/352/probe-current.txt` |
| Same probe on clean `1ba5ffe` extract | from `C:/Users/error/AppData/Local/Temp/351-head/godot`: `... -Scenario build/qa/352-probe/audit352_probe.gd -Out C:\Users\error\AppData\Local\Temp\352\probe-before -Godot <console exe>` | `C:/Users/error/AppData/Local/Temp/352/probe-before/audit352_probe.log` (11 checks, 5 expected failures for absent 351 nodes); `probe-before.txt` |
| Grove pickup reach | `.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --audio-driver Dummy --qa-no-focus-pause --path godot --script res://tools/qa/qa_327_reach.gd -- C:/Users/error/AppData/Local/Temp/352/reach-grove --zone=grove` | `C:/Users/error/AppData/Local/Temp/352/reach-grove/console.txt`, `327-reach.csv` |
| Crouch probe | `... qa.ps1 -Scenario tools/qa/qa_340_crouch.gd -Out build/qa/352-crouch` | `godot/build/qa/352-crouch/qa_340_crouch.log` |
| Own matched perf quad | `bash C:/Users/error/AppData/Local/Temp/352/perf/run_perf.sh` (same `qa_351_grove_perf.gd` in both trees, order before-a, after-a, after-b, before-b) | `C:/Users/error/AppData/Local/Temp/352/perf/{before-a,after-a,after-b,before-b}.log`, `progress.txt` |
| Blender rebuild x2 | copied `tools/blender/build_grove_shrine.py` to `Temp/352/blender-rebuild[2]/tools/blender/` with an empty `godot/assets/models/`; `.toolchain/blender-4.5.3-windows-x64/blender.exe --background --python tools/blender/build_grove_shrine.py` | `Temp/352/blender-rebuild*/blender.log`, hashes compared below |
| Static checks | `git diff 1ba5ffe 166ced6`, `git log`, `grep`, `sed`, `sha256sum`, PowerShell `System.Drawing` for still sizes | this file |

Before tree: `C:/Users/error/AppData/Local/Temp/351-head/godot` is a git extract
of `1ba5ffe` with only `qa_351_grove_perf.gd`/`qa_351_grove_views.gd` (+ `.uid`)
and my probe copied in; normalized diff against `1ba5ffe` was empty.

## 1. Scope — partly proven

**What the diff says.** `1ba5ffe..166ced6` is 22 files, 1,569+/4−. Game code
changes are only `godot/world/adventure/island_runtime.gd` (+106/−1) and
`godot/world/storybook_scenery.gd` (+8/−3). The other files are the two GLBs
and their `.import`, four new `qa_351_*` probes (+ `.uid`), the 351 Blender
builder, `qa_ground_sites.gd` (+21), `docs/licence-audit.md`,
`godot/ASSET_CREDITS.md`, `docs/qa/351-zone-read.md`, `CHANGELOG.md`,
`HANDOFF.md`, `MISSION_STATE.md`. `content.json`, `quests.json`,
`grove_story.gd`, `fun_pass.gd`, player/movement/crouch/save/input code and
`qa_draw_groups.gd`/`meadow.gd` are untouched.

**Grove only, and the four listed changes exist.**
- `_add_grove_read_351()` is called only in the `if id == "grove":` branch.
- Shrine (`AUDIT352_*` lines in `probe-current.txt`): position
  `(-5.000, -0.105, 1.000)`, yaw `0.1599`, scale `1.280`, 1 mesh node / 1
  surface, 0 colliders, 0 ZapTargets, 0 lights, 0 scripts; local AABB
  `(-2.75, -1.29, -2.08)`–`(2.67, 8.39, 2.08)`, height above foot `10.74 m`,
  foot gap `0.000 m`, facing dot `1.0000`.
- 11 `GroveStorycaps` instances, one MultiMesh/one surface, no collider or
  ZapTarget, positions match the 351 log.
- 18 `GroveEdges` instances; material albedo `(0.2333, 0.3943, 0.3308)`
  = `#31594d` lerp `#4f7a62` by 0.35 (delta 0.0000); old cream was
  `(0.7275, 0.6023, 0.4245)`.
- Grove scenery layers: 13 before (`tiny_mush_layers=2`, `petals=1`) → 10 after
  (`tiny_mush_layers=0`, `petals=0`); the same probe in `words` reads 13 layers
  with one tiny-mushroom pair (2 mesh layers) and one petal layer, so other
  zones keep them.

**Unreported consequence — shared RNG re-roll in the Grove.** In
`storybook_scenery.gd` one `rng` instance is seeded from `hash(zone_id)` and
used in build order across `_build_grass`, `_build_flowers`, `_build_shrubs`,
`_build_rocks`, `_build_mushrooms`, `_build_trees`, `_build_petals`,
`_build_horizon`, `_build_clouds`. Calling `_build_mushrooms()` and
`_build_petals()` only when `zone_id != "grove"` changes the RNG state that
`_build_trees()`, `_build_horizon()` and `_build_clouds()` consume. My
before/after probe proves it in the same run pair:

| Grove layer (before order → after order) | Before count / sum x,z | After count / sum x,z |
| --- | --- | --- |
| grass (0→0) | 16,000 / −892,728, −122,493 | identical |
| flowers stems+caps (1,2→1,2) | 1,200+1,200 / −466,363, −283,297 | identical |
| shrubs (3→3) | 32 / 1,065, 15,163 | identical |
| rocks (4→4) | 44 / −6,240, −2,466 | identical |
| trees ring A (7→5) | 12 / 5,069, 2,348 | 12 / 8,469, 4,219 |
| trees ring B (8→6) | 8 / −2,155, −1,025 | 8 / −17,600, 14,961 |
| ridge ring 24 (10→7) | 24 / 2,294, 3,717 | 24 / −4,151, −3,117 |
| ridge ring 20 (11→8) | 20 / −3,515, −1,751 | 20 / −1,348, 2,933 |
| clouds (12→9) | 56 / 17,991, −21,950 | 56 / 163,285, 78,276 |

Colliders: 33 Grove scenery bodies before and after (20 tree cylinders + 13
rock spheres); 0 rock spheres moved; **16 of the 20 tree trunks moved**, 4
arch-frame trees at `(±5.2…5.9, 25…)` and `(±7.0…7.4, 16…)` unchanged. So the
Grove's "only these four things changed" list is not complete: random trees,
ridge rings and clouds were also re-rolled. That is still Grove-only, but the
record never says it and the tree colliders were affected.

**Pickups, portal, story.**
- All 40 Grove pickup base positions and `taken` states are identical before
  and after (`diff` of `AUDIT352_PICKUP` lines is empty).
- Grove portal count 1 (definition 1) both sides; no portal code or content
  touched.
- Letters quest: `kind=letters items=3` both sides; no quest/story file
  touched.
- Pickup clearance probe (0.55 m sphere at 0.4 m and 0.9 m above ground at
  each pickup's xz, physics layer 1 minus terrain and `Explorer`): 4 blocked
  before, **5 blocked after**. The new one is index 15 at
  `(-19.58, -12.16)`: its sphere touches a re-rolled tree trunk (cylinder
  r = 0.40 at `(-18.94, -12.10)`, 0.65 m in xz from the pickup, trunk surface
  0.25 m from the pickup's vertical line). The other four were already so
  before: index 0 (`Friend0` at `(-10, 28)`), index 8 (tree at `(5.4, -14.5)`),
  index 28 (old landmark book colliders at `(14, -2)`), index 33 (arch tree at
  `(5.2, 25)`). The new art itself adds no collider.
- Grove pickup reach check, my own run: `REACH327_SUMMARY taken=40/40
  failures=0`, `QA qa_327_reach: 42 check(s), 0 failure(s)`, exit 0. In the
  full suite: `REACH327_SUMMARY taken=126/126 failures=0`.

**Walk lines.**
- Collider sweeps (line sampled every ~0.4 m, sphere 0.55 m at 0.4 and 0.9 m):
  identical blocker counts and labels before and after for all four lines:
  spawn→arch `0/30`, arch→straight centre `3/31` (same prop at `(0, 14)`
  `@Node3D@3952/@StaticBody3D@3980`), mid→shrine approach `0/23`,
  straight spawn→trail 3 `8/103` (same `(0, 14)` prop and `Curio2` at
  `(2, 2)`). The straight `x=0` arch→centre cut is not the ribbon (the ribbon
  bows east) and its blocker is exactly the same before and after, so it is
  neither new nor a 351 regression.
- Real-input walks (the probe's child walked with real input events):
  spawn `(0, 31.5)` → arch `(0, 19.2)`: reached, 109 frames, y −0.08…0.05 m,
  step ≤ 0.08 m, stuck 0, fell false, 0 colliders. Mid stand `(2.8, 11)` →
  shrine approach `(-2.54, 4.15)`: reached, 75 frames, stuck 0, fell false,
  0 colliders. The straight `x=0` cut stalls at `z=14.46` on the same
  pre-existing prop, identical before and after.
- Crouch: my own separate run, `QA qa_340_crouch: 94 check(s), 0 failure(s)`,
  94 PASS, 0 FAIL, exit 0 (`godot/build/qa/352-crouch/`).
- Input/movement/save/take code: not in the diff; the new shrine/caps nodes add
  no script, signal, tick handler or collider, so nothing new can consume input
  or move the player.

**Verdict: partly proven.** Pickups, story, portal, gameplay code, pickup
reach, crouch and walk lines are proven unchanged/clear. The scope statement
is not complete (16 tree colliders, 2 ridge rings, 56 clouds re-rolled in the
Grove without being reported) and one pickup (index 15) is now within a
trunk's clearance sphere; "nothing hides a pickup" is therefore not proven for
that pickup (see "could not prove").

## 2. Landmark asset — proven

Measured with `sha256sum`, PowerShell `Get-FileHash`/sizes, a GLB chunk parser
(`Temp/352/glbdiff.js`, Node v22.14.0) and `blender --version`:

| File | Bytes | sha256 | Mesh | Tris | Materials | Credits |
| --- | ---: | --- | --- | ---: | ---: | --- |
| `godot/assets/models/grove-storybook-shrine.glb` | 190,796 | `194dd5fc95bcc92981a41039919d7ed8ea9c04a014f1f7db63ee952419bb086c` | 1 node, 4,400 verts, 1 primitive, 1 material (`GroveShrineVertex`), 6,720 indices | 2,240 | 1 | matches |
| `godot/assets/models/grove-storycap.glb` | 80,244 | `2ae8bf3c18d840af549ba494ab50f3828f817c9ee84e603a5cf9df3f78c2d009` | 1 node, 1,844 verts, 1 primitive, 1 material (`GroveStorycapVertex`), 2,580 indices | 860 | 1 | matches |

- Builder: `tools/blender/build_grove_shrine.py`, 18,798 bytes, sha256
  `376a6be2aa1ed4fc29f7d4b68fbe67aed6505afb1ce809843fe6d9bfb1844588`. It
  builds both models from Blender primitives (book, sun/moon pages, teal
  lines, ribbon, quill, inkpot, dais; violet cap, spots, stem, skirt, gills,
  foot leaves) with no third-party mesh, texture, font, audio or image.
  Toolchain: `.toolchain/blender-4.5.3-windows-x64/blender.exe` = Blender
  4.5.3 LTS (build date 2025-09-09), exporter `Khronos glTF Blender I/O
  v4.5.48`, as recorded.
- Credits: `godot/ASSET_CREDITS.md` lines 390–420 ("Project-generated Grove
  read pass (piece 351)") give for each GLB the source (original project
  work, Blender 4.5.3, built by the script, with script sha256), triangle
  count, bytes, sha256, surface/vertex-colour layer, covered parts, author
  "Starlight Hollow project (kidseib2)", licence MIT with the GitHub licence
  link, runtime use, and "no third-party mesh, texture, font, audio clip or
  reference image". `docs/licence-audit.md:88` (§2b) has the matching row with
  author, "project-owned, MIT", status fine, and the file list. No asset
  exists without a licence row.
- Rebuild check: two clean temp rebuilds of the committed script exited 0 and
  wrote the same byte sizes (190,796 / 80,244). JSON chunks are byte-identical
  to the committed files (same accessors, node/material names, 2,240 / 860
  tris). The binary chunks are **not** byte-identical: rebuild 1 differs from
  the committed GLB in 764 bytes (shrine) and 932 bytes (storycap), rebuild 2
  differs from both the committed GLB and rebuild 1 (hashes
  `35a6a2cc…`/`c1458ded…` vs `c55ed1e8…`/`95b3b8af…` vs committed
  `194dd5fc…`/`2ae8bf3c…`). The differences are triangle-index order and a few
  1-ULP vertex values; `join_all()` joins `bpy.context.selected_objects[0]`
  into a new object per run, which makes the build non-deterministic. So the
  committed files are structurally consistent with the builder and their
  hashes match every record, but the build is not bit-reproducible.

**Verdict: proven** (file, sha256, triangle count, builder, credits rows and
licence row all verified; bit-reproducibility caveat above).

## 3. Suite and the count that moved — proven

- `git diff 1ba5ffe 166ced6 -- godot/tools/qa/qa_ground_sites.gd` = **+21 lines
  only**, all in `_grove_sites`: a comment and three checks —
  `GroveStorycaps` via `_mesh_audit`, `GroveEdges` via `_mesh_audit`, and
  `GroveStorybookShrine` foot gap `abs(foot_gap) <= 0.06`. Each `if
  is_instance_valid(...)` has an `else` that records `_check(false, "...:
  present")`, so a missing node fails instead of skipping. `_mesh_audit`
  samples up to 800 instances, measures each instance origin minus
  `GroundProbe.height`, counts those more than 0.5 m proud, prints
  `SITE ... instances=N proud=P worst=W` and fails if any is proud.
- Check-count move, proven from the saved logs:
  - `350-suite/ground_sites.log` 50 PASS → `351-suite/ground_sites.log` 47
    PASS (the 351 first-run summary says `commit=b3ec1d2…`): the three missing
    checks are exactly
    the two 22-instance mushroom layers (`@MultiMeshInstance3D@3995`,
    `@3996`, "0 of 22") and the 180-instance petal layer (`@4047`, "0 of
    180"). The other five removed-looking lines are the same layers with
    shifted node names after the two nodes disappeared (`@4021→@4019`,
    `@4038→@4036`, `@4048→@4045`, `@4049→@4046`, `@4050→@4047`; counts 12, 8,
    24, 20, 56 unchanged). Nothing else changed.
  - `351-suite/ground_sites.log` 47 PASS → `351-suite2/ground_sites.log` 50
    PASS adds exactly the three new checks: `C GroveStorycaps: no instance
    sits proud (0 of 11)`, `C GroveEdges: no instance sits proud (0 of 18)`,
    `C GroveStorybookShrine: foot sits on ground (0.000 m)`. `qa.ps1` is not
    in the diff, `run_suite.sh`, `qa_base.gd`, `qa.ps1` and all other probes
    are unchanged in `1ba5ffe..166ced6`; no check was loosened, skipped or
    turned into a no-op. The three removed checks are gone only because their
    layers are gone, and the added checks exercise the real new nodes.
  - My own `352-suite/ground_sites.log` has the same three PASS lines
    (0 of 11, 0 of 18, 0.000 m) and 50/0.
- My full suite run on clean `166ced6`:
  `godot/build/qa/352-suite/suite-summary.txt`:
  `suite run 2026-12-16 05:16:36 UTC`, `commit=166ced6b6b2538a1b096e1a56a7dbe86f6677912`,
  `tree=clean`, `entries=75`, `pass-lines=3459`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`. Recount of 75 logs: 3,459 `PASS` lines, 0 `FAIL`
  lines. Subtotals: `art_style` 44/0, `game_feel` 43/0, `reachability` 128
  PASS lines / 0 FAIL (`REACH327_SUMMARY taken=126/126 failures=0`, it also
  holds two non-pickup PASS lines), `bridge_cross` 8/0, `version_stamp` 9/0,
  `ground_sites` 50/0. `qa_340_crouch` is not a suite entry; my separate run
  reads 94/0 (`godot/build/qa/352-crouch/`).
- Record label note: §6 says "The first suite run on `1bee9f0` read 3,456 pass
  lines", but the saved `godot/build/qa/351-suite/suite-summary.txt` says
  `commit=b3ec1d2…` (the record-doc commit, which is before `5070146` added
  the +3 checks); the count 3,456 is consistent (50 − 3 checks). The second
  summary says `commit=5070146…`, matching the record.

**Verdict: proven.**

## 4. The zone claim — proven

- Stills exist and are 1280×720 (PowerShell `System.Drawing`):
  `godot/build/qa/351-zone-reads/` (9 survey stills `351-01-meadow.png` …
  `351-09-far-gate.png`) and `351-zone-reads-after/` (same nine);
  `godot/build/qa/351-before-grove-views/` and `351-after-grove-views/`
  (`351-grove-main.png`, `-mid.png`, `-shrine.png`); all 1280×720.
- Stands match the record: `qa_351_zone_reads.gd` log lines give the child
  stand/camera/look for each of the nine; `qa_351_grove_views.gd` uses the
  three Grove stands from the record (`(0, ground+0.12, 30)` look
  `(0, ground+2.4, 0)`; `(2.8, ground+0.12, 11)` look `(-5, ground+3.4, 1)`;
  `(-8.8, ground+0.12, 6.6)` look `(-5, ground+3.0, 1)`), and the logged
  draws/prims match the record table (671/862,760→671/859,670; 491/806,238→
  490/804,592; 403/787,942→407/789,066).
- My own look at the before/after pair (opened full stills and top/centre
  crops; crops in `C:/Users/error/AppData/Local/Temp/352/view/`):
  - **Before (arrival):** pale cream blocks along the trail, bare green field,
    gold keyhole ring and green guardian fill the centre; no Grove landmark.
  - **After (arrival):** blocks are deep moss green, violet caps appear near
    the arch and left of the ring, and the open storybook with standing cream
    quill is left of centre behind the gold ring and guardian; the ring,
    guardian and arch overlap part of the book. The quill feather tip is
    inside the frame but only ~8 px below the top edge (my frame probe: tip
    projects to viewport y = 6.8 of 648, AABB top y = 19.6; in frame).
  - **After (mid):** clean hero view — giant open book with sun page (left,
    purple ring) and moon page (right, gold), teal rules, red ribbon, dark
    shaft with cream quill and green rib, indigo inkpot, mossy dais, 2–3 violet
    caps at left; the quill's feather tip is cropped at the frame top (tip
    projects above the viewport top, in_frustum=false; the record says 66.6 px
    above, my probe's tip point at `(2.16, 8.28, 0.70)` local projects to
    y = −123 in 1152×648, same direction).
  - **After (close):** shrine fills the frame, two violet caps at left, mossy
    stones in front, old book in the right background, quill top cropped.
- Judgement: **the Grove now reads as its own place** — a single giant
  storybook-and-quill silhouette and a violet cap family no other zone has,
  plus mossy trail stones instead of the shared cream blocks. The "own place"
  verdict is not overclaimed; the record's own caveats stand: the arrival
  frame is partly crowded by the ring/guardian/arch, the mid frame is the
  clean hero view, the quill tip is fully in frame only at arrival (~8 px
  margin) and cropped mid/close, and the violet caps read small from the
  arrival stand. This is one adult's hand read of stills, not a child test.
- Record accuracy note: §1 says the dais is "2.74 m from the nearest trail
  centre (0.94 m beyond the 1.8 m trail ribbon edge)". The ribbon half-width
  in `island_paths.gd` is `HALF_WIDTH + sin(t*7)*0.12` = 1.13–1.37 m (outer
  lane alpha 0, solid lanes at 0.70 of that); `FEATHER = 0.55` is declared
  but unused in the file, so there is no 1.8 m ribbon edge. The dais edge
  (2.62 m radius) is 2.74 m from the nearest trail centre, i.e. at least
  ~1.37 m beyond the geometric ribbon edge. The 4.07/2.74/0.92 m numbers
  themselves are correct as dais-edge clearances (centre distances 6.69/
  5.36/3.54 m, my probe matches).

**Verdict: proven** (stills, sizes, stands and my own read agree; the
ribbon-width wording in the record is wrong but the clearance conclusion is
not).

## 5. Perf — partly proven

**351's own logs verified.** The 8 logs in `godot/build/qa/351-perf-match/`
match the record table run for run (fps, draws, prims, over22, host
before→after, static memory 350 vs 351–352 MB), all 8 exited 0 with 3 PASS /
0 FAIL each, and the recomputed means equal the record: main 55.35 → 54.55 fps,
approach 62.70 → 63.83 fps, prims 868,440 → 865,586 and 807,580 → 806,438.

**What `imported_files` is.** In `qa_351_grove_perf.gd` it is
`_dir_count("res://.godot/imported")`: the number of files in the local
Godot import cache folder, not game content and not a count of loaded
resources. Current project cache: 17,032 files (8,751 `.md5`, 7,280 `.ctex`,
853 `.oggvorbisstr`, 100 `.scn`, 44 `.sample`, 3 `.fontdata`, 1 `.tmp`);
17,012 at the 351 runs; the 20-file growth came from my own runs/imports.
The extracted `1ba5ffe` copy has 2,104 (1,052 `.md5`, 853
`.oggvorbisstr`, 99 `.ctex`, 96 `.scn`, 3 `.fontdata`, 1 `.sample`) because
it is a fresh git extract without the project's accumulated build/QA import
cache. It is a tree property: in my four runs it is 2104/2104 in the before
tree and 17032/17032 in the after tree; `user_shader_cache_files=270` and the
user dir are identical in all four. The counter does not affect the rendered
frame or the 180-frame timing window, so the before/after comparison is still
comparable despite the 2104 vs 17012 gap.

**My own matched quad** (same probe, Low, 1920×1080 window / 1152×648
viewport, vsync off, warm, 180 frames per stand, order before-a, after-a,
after-b, before-b; `Temp/352/perf/`):

| Run | Tree | Start host | Main host before→after | Main fps | Main ms mean / p95 / max | Main over22 | Main draws / prims | Approach host before→after | Approach fps | Approach ms mean / p95 / max | Approach over22 | Approach draws / prims |
| --- | --- | ---: | --- | ---: | --- | ---: | --- | --- | ---: | --- | ---: | --- |
| before-a | `1ba5ffe` | 16% | 24→36% | 53.3 | 18.76 / 21.16 / 29.86 | 3 | 671 / 868,356 | 12→20% | 60.5 | 16.54 / 18.58 / 25.18 | 2 | 489 / 807,796 |
| after-a | 351 | 16% | 19→21% | 49.8 | 20.06 / 23.03 / 29.29 | 23 | 671 / 865,586 | 10→10% | 57.2 | 17.48 / 20.67 / 26.11 | 2 | 489 / 806,438 |
| after-b | 351 | 26% | 24→21% | 50.4 | 19.83 / 22.51 / 29.49 | 14 | 671 / 865,586 | 19→19% | 59.6 | 16.79 / 18.87 / 24.35 | 2 | 489 / 806,438 |
| before-b | `1ba5ffe` | 21% | 15→12% | 53.4 | 18.71 / 20.87 / 29.31 | 2 | 671 / 868,116 | 23→23% | 64.5 | 15.49 / 17.22 / 24.40 | 2 | 489 / 807,796 |

- Means: main before mean 53.35 fps (18.74 ms) → after 50.10 fps (19.95 ms):
  −3.25 fps (−6.1%), +1.21 ms (+6.5%); p95 21.02 → 22.77 ms. Approach before
  62.50 fps (16.02 ms) → after 58.40 fps (17.14 ms): −4.10 fps (−6.6%),
  +1.12 ms (+7.0%); p95 17.90 → 19.77 ms. Frames over 22.2 ms: main 3,2 → 23,14;
  approach 2,2 → 2,2. Host load 10–36% during the stands (run start 16–26%).
- Counters reproduce: draws are flat at 671 main and 489 approach in all
  four runs; prims after are identical in both runs (865,586 / 806,438) and
  before are 868,356 and 868,116 main (240 frustum-cull difference between my
  two before runs) and 807,796 approach, so main falls by 2,770/2,530
  (−0.32/−0.29%) and approach by 1,358 (−0.17%), same order as 351's
  −2,854/−1,142. Static memory 350 vs 351–352 MB as recorded. The close-detail
  403 → 407 draws figure is from 351's still log; I did not re-shoot that
  still and did not re-measure it.
- Result: on this run the after tree is consistently ~6% slower in mean frame
  time at both stands, and the pattern is not explained by the logged host
  CPU (after-run host readings were not higher), although the two before
  approach runs themselves differ by 6.6% (60.5 vs 64.5 fps) and the before
  main prims differ by 240, so host noise is real and a small cost cannot be
  cleanly separated from it on this machine. I cannot confirm 351's "inside
  noise" verdict; I can confirm the deterministic counters and the protocol.

**Verdict: partly proven.** Counter meaning/comparability and prims/draws are
proven; the frame-time "inside noise" conclusion is not reproduced (my own
matched pair shows ~6% slower mean frame time after on both stands, with host
noise of comparable size).

## 6. No bump, no export, no seal, clean, HEAD = origin, no fog/exposure — proven

- `godot/VERSION` = `godot-alpha.11.67`; `git diff 1ba5ffe 166ced6 --
  godot/VERSION godot/project.godot godot/export_presets.cfg` is empty.
- No export or seal change: the seal folder `godot/build/windows-11.67-final`
  predates the 351 work (local mtime Dec 15 14:36 vs 351 QA console logs
  20:06–20:52); `git diff --name-status 1ba5ffe 166ced6` has no build/seal or
  export file; only QA logs under ignored `godot/build/`.
- Tree clean: `git status --porcelain` empty before this doc; HEAD =
  `origin/godot-development` = `166ced6b6b2538a1b096e1a56a7dbe86f6677912`.
- No fog/exposure ceiling raised: the only game-code changes are
  `island_runtime.gd` (Grove-only `_add_grove_read_351`, edge-stone colour
  line) and `storybook_scenery.gd` (guard around the two skipped builders);
  `git diff 1ba5ffe 166ced6 -- godot/world godot/shaders godot/scenes` has no
  `fog`, `exposure`, `glow`, `tonemap` or `apply_hour` code change (the only
  grep hit is the word "glowing" in a doc comment); the new art adds no
  light, and `hour`/Environment code is untouched.

**Verdict: proven.**

## Record accuracy notes (not fixed here)

1. §1 trail wording: "0.94 m beyond the 1.8 m trail ribbon edge" — there is
   no 1.8 m ribbon; half-width is 1.13–1.37 m (`FEATHER = 0.55` is unused).
   Dais edge is ≥ ~1.37 m beyond the geometric ribbon edge.
2. The scope list in the record does not mention the shared-RNG re-roll of Grove trees
   (16 of 20 tree colliders moved), ridge rings and clouds caused by skipping
   the mushroom/petal builders, nor the new tree trunk 0.25 m from pickup 15.
3. §6 "first suite run on `1bee9f0`": the saved summary says
   `commit=b3ec1d2…` (count 3,456 is still consistent).

## Carry-forward tidy items from the 350 audit (reported only)

- `godot/world/meadow_world.gd:1529-1531` stale comment ("...only the two
  posts collide, at 2.20 m either side of the line...") is still present.
  351 did not touch `meadow_world.gd` (`git diff 1ba5ffe 166ced6` empty for
  it).
- `godot/world/qa_draw_groups.gd:79` (`surface_get_format`) is still present;
  351 did not touch `qa_draw_groups.gd`. My windowed runs still print 12
  `SCRIPT ERROR` lines per run from `_variant_key` (`_warm_hidden_views`):
  12 in `godot/build/qa/352-crouch/qa_340_crouch.log` and 12 in
  `godot/build/qa/352-probe/audit352_probe.log`.
- Host-load wording: `HANDOFF.md:1` and `MISSION_STATE.md:1` now carry the
  351 checkpoint wording "host load 8–34%"; the old "host load 11–31%" is
  gone from `HANDOFF.md` and survives only at `MISSION_STATE.md:3` (the
  previous 349 checkpoint). 351 did not fix it; the line-1 wording is merely
  superseded by the 351 checkpoint.

## Could not prove

- No child or human playtest: the "reads as its own place" judgement is one
  adult's hand read of 1280×720 stills (plus my crops), with no
  comprehension test, eye tracking or numeric readability score.
- No pixel-level occlusion/line-of-sight check per pickup. Pickup index 15
  now has a re-rolled tree trunk 0.25 m from its base (probe clearance sphere
  hits it); I did not photograph that spot, so whether the trunk visibly
  hides or overlaps the pickup is not proven either way. No other pickup's
  clear status changed, and pickup reach itself is proven 40/40.
- Perf: one host, two stands, Low preset, warm cache only; no cold cache, high
  preset, second machine, profiler frame breakdown or GPU timing. Host load
  varied 10–36% and before-run spread was similar to the ~6% after-run
  difference, so a small true frame cost cannot be separated from host noise;
  the close-detail 403 → 407 draws was not re-measured by me.
- No profiler allocation trace; "no per-frame work" rests on inspection (the
  new code runs once at island build; no tick/signal/input handler added).
- Full real-input traversal of the whole Grove trail network was not done:
  real-input walks cover spawn→arch and mid→shrine approach; the straight
  `x=0` arch→centre cut is blocked by a pre-existing prop at `(0, 14)` both
  before and after; the rest of the trail is covered only by the project's
  reachability probe (126/126) and Grove pickup reach (40/40).
- Bit-exact rebuild of either GLB from the committed builder: not
  reproducible (same sizes, JSON, accessors and counts; binary differs in
  index order / 1-ULP values between runs).
- Fog/exposure checked only by diff/grep and the absence of added lights, not
  by a runtime luminance measurement.
- No export, packed build or seal was made or tested.
