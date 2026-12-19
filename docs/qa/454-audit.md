# Piece 457 — independent audit of piece 454 (Grove and Cove Puffs)

Date: 19 December 2026. Branch `godot-development`. Audited commit `022c752`
(`454c`), whose code and assets are `90dec68` (`454b`) plus `2b7a223` (`454a`);
`814904b` (piece 455) sits between `90dec68` and `022c752` and changes docs
only. Base before piece 454: `7566e70`. Origin was `022c752` when the audit
started and advanced to `615f33c` (piece 456) while it ran; this audit covers
piece 454 only.

This audit was docs-only. No game code, asset, probe, suite entry, threshold,
build or export was changed. All checks were made in a detached worktree at
`022c752` under `godot/build/qa/457-work/tree` with its own fresh Godot import
cache; the worktree was removed after the docs commit. The main tree was not
edited. Evidence is kept in `godot/build/qa/457/` (suite logs and summary) and
`godot/build/qa/457/audit/` (own probe, builder, GLB parse, negative-control
and pack-check logs).

## 1. Probe cleanups (claim 1)

Source diff of `2b7a223` and the suite logs both agree.

- `tests/movement_smoke.gd`: the only change is the Starbolt comment, now
  `(3,442 triangles; printed by qa_450_hero_tools.gd)`. The budget
  (`blaster_tris >= 3000 and <= 4500`) is unchanged. Own run: exit 0, 17 PASS,
  0 FAIL, log line `PASS: The Starbolt ships its full model (3442 triangles)`.
- `tools/qa/qa_448_child_model.gd`: own run: 33 checks, 0 failures, exit 0,
  3 s. The log prints `QA448 clips=18 missing=[]`,
  `QA448 tool_gap blaster=0.0400 whisk=0.0400 worst=0.0400`, and
  `QA448 views fp_body_visible=false fp_active=true fp_view_model_meshes=3`,
  with the skin present and the skinned body visible again in third person.
  The old single `minf` gap check (a bad tool could be hidden by a good one)
  became one check per tool plus a `maxf` worst-gap check, an exact 18-clip
  check was added, and the skin/view checks were added. No threshold changed
  (0.08 m, 10,000-15,000 tris, 256 px atlas, 1.60-1.85 m) and no check was
  dropped (the eye-camera conditions were reworded and moved, not weakened).
- `tools/qa/qa_450_hero_tools.gd`: own run: 91 checks, 0 failures, exit 0,
  4 s. It checks the first-person view models are children of the eye camera,
  the home positions (`fp_home blaster=(0.400,-0.340,-0.840)
  whisk=(0.520,-0.410,-0.790)`), the mesh counts (held blaster 1, held whisk
  2; first-person blaster 1, first-person whisk 2), the muzzle
  (`fp_muzzle=(0.000,0.005,-0.710)`), the projected screen box
  (`fp_screen Starbolt view=1152x1152 lo=(848,719) hi=(1127,1170)
  span=278x451 behind=0 points=439`; Leafwhisk `span=855x802 behind=0
  points=790`), and the swap back to third person (0 first-person meshes,
  1 held mesh, 3,442 tris equal to the first-person model). All old checks and
  budgets are kept; only the call became `await` and the checks were added.

No guard was weakened by `2b7a223`; the probes were strengthened. The suite
also reran both probes: `child_model` 33 checks and `hero_tools` 91 checks,
both 0 failures.

## 2. The eight rebuilt Puffs (claim 2), measured not quoted

Own parse of the committed GLBs (Blender's Python, `audit/parse_glb.py`):

| Zone  | Friend  | Puff          | Tris  | Verts | W x H x D (m)       | Min y | Atlas bytes |
|-------|---------|---------------|-------|-------|---------------------|-------|-------------|
| Grove | Friend0 | LeafPuff      | 2,582 | 1,594 | 1.062 x 1.283 x 0.933 | 0.000 | 1,345 |
| Grove | Friend1 | FuzzlePuff    | 2,394 | 1,278 | 1.030 x 1.211 x 1.049 | 0.000 | 1,385 |
| Grove | Friend2 | VioletPuff    | 2,468 | 1,438 | 1.048 x 1.227 x 1.019 | -0.000 | 1,428 |
| Grove | Friend3 | BramblePuff   | 2,890 | 1,601 | 1.118 x 1.267 x 0.915 | 0.000 | 1,371 |
| Cove  | Friend0 | PebblePuff    | 2,459 | 2,260 | 1.030 x 1.187 x 0.935 | 0.000 | 1,375 |
| Cove  | Friend1 | ShellPuff     | 3,138 | 1,831 | 1.030 x 1.274 x 1.085 | 0.000 | 1,386 |
| Cove  | Friend2 | BubblePuff    | 2,868 | 1,959 | 1.082 x 1.337 x 0.953 | 0.000 | 1,301 |
| Cove  | Friend3 | TidepoolPuff  | 3,168 | 2,326 | 1.030 x 1.225 x 0.915 | 0.000 | 1,423 |

- `grove-friends.glb`: 261,556 B, SHA-256
  `2e89d82fe04c7775da2ac1bfdf396051c80dbc9dad11d0ad9cfab32f1da9db2c`, 8
  nodes (4 `FriendN` roots, 4 `Body` mesh nodes), 1 mesh per friend, 1
  surface, 1 material named `<Name> atlas` with `baseColorTexture`, 1
  128x128 PNG image per friend, 0 animations. Every value matches the record
  table.
- `cove-friends.glb`: 348,196 B, SHA-256
  `b1c293495b38c8a98c02b7a39b2643455735d16fdfcb40455bcc7439151717f5`, same
  structure: 8 nodes, 4 meshes, 4 materials, 4 images, 0 animations.
- Each embedded atlas PNG is byte-identical to the committed
  `*-friends_<Name>.png` (same SHA-256, same byte size).
- Old GLBs (`2b7a223`, also matching `454-work/old/`): grove 216,492 B
  SHA-256 `931e1094c1ed86fa78b5dd0044355eb841a270f777a61d702af95e96393a4ffe`;
  cove 216,452 B SHA-256
  `395df107334b4741946cb28ee03eaa071bd59e94d68a3850b2cfa018c5dc8a84`. Each
  has 64 nodes, 60 meshes, 60 materials, 0 textures, 0 images, 0 animations:
  **15 meshes and 15 materials per Puff, 0 textures**. This matches the task
  claim and the record; the record's byte sizes for the two files are swapped
  (correction 1).
- Engine read (probe log `zone_puffs.log`): per friend the runtime prints the
  GLB triangle and vertex counts, `textures=1`, `extra_meshes=1` (the
  `ContactShadow` disc) and `meta=true`. Runtime triangle counts equal the GLB
  counts for all eight. The archived capture run (`views_after.log`) prints
  `V454_MODEL ... mesh_nodes=2 tris=<same> surfaces=1 materials=1 textured=1`
  for all eight, and old-model `mesh_nodes=32 tris=7236 surfaces=31
  materials=18 textured=0` for all eight.

## 3. Builders (claim 3)

`godot/tools/puffs_454_lib.py`, `build_grove_puffs_454.py` and
`build_cove_puffs_454.py` exist and match the files at `022c752`. To avoid
touching the worktree while the suite ran, the exact committed tool files were
copied into a temporary tree and run with Blender 4.5.3:

- `blender.exe -b -P build_grove_puffs_454.py -- --out-dir .../out-grove`:
  exit 0; rebuilt GLB SHA-256 `2e89d82f...` equals the shipped GLB byte for
  byte; extracted `atlas_src/grove/*.png` hashes equal the committed atlases.
- `blender.exe -b -P build_cove_puffs_454.py -- --out-dir .../out-cove`: exit
  0; rebuilt GLB SHA-256 `b1c29349...` equals the shipped GLB byte for byte;
  extracted `atlas_src/cove/*.png` hashes equal the committed atlases.
- Builder logs print the same triangle counts as the GLB (`2,582 / 2,394 /
  2,468 / 2,890` and `2,459 / 3,138 / 2,868 / 3,168`). Builder pre-export
  vertex counts are higher than glTF POSITION counts (exporter dedup); the
  record's "Vertices are glTF POSITION counts" is correct.
- Pack inputs used by the builders: 12 Quaternius Stylized Nature MegaKit
  files (`Flower_4_Single`, `Fern_1`, `Petal_1`, `Petal_3`, `Petal_4`,
  `Plant_7`, `Bush_Common` decimated 0.25, `Pebble_Round_1`, `Pebble_Round_2`,
  `Pebble_Round_3`, `Pebble_Square_1`, `Mushroom_Laetiporus` decimated 0.16),
  KayKit Forest Nature Pack `Tree_Bare_1_A_Color1.fbx` (actually at
  `Assets/fbx/Tree_Bare_1_A_Color1.fbx`), and KayKit Adventurers
  `shield_round.gltf` and `smokebomb.gltf`. All exist in the approved CC0
  packs on disk.

## 4. Atlases, allowlist, credits and licence rows (claim 4)

- The eight 128x128 atlases and their `.import` files are committed at
  `90dec68`; fresh import in the worktree generated all eight matching
  `.ctex` files in `.godot/imported`.
- `godot/tools/qa/windows/pack_allowlist.txt` has 2,216 lines (was 2,200),
  with no duplicate lines. Each of the 8 new `.import` paths and each of the
  8 new `.ctex` paths appears exactly once, and the `.ctex` hash names match
  the `.import` `dest_files` and the files the fresh import produced.
- No post-454 executable exists, so `check_pack.ps1` cannot validate the new
  allowlist against a pack. Run on the newest pre-454 EXE
  (`godot/build/windows-11.75-final/StarlightHollow.exe`) with the worktree
  allowlist: exit 2, `entries=2200 allowlist=2216 unexpected=8 missing=24`,
  because that EXE predates pieces 448, 450, 453 and 454. The allowlist is
  structurally valid, but not pack-validated.
- `godot/ASSET_CREDITS.md` has a Zone Puffs (piece 454) section listing every
  reused pack piece, authors, licence, source pack path, edits and per-Puff
  attribution. `docs/licence-audit.md` has the 19 December 2026 piece 454
  update listing the same pieces. Pack `License.txt` / `License_Standard.txt`
  files confirm CC0 1.0 for Quaternius, KayKit Forest Nature Pack 1.0 and
  KayKit Adventurers 2.0.
- Minor doc errors: the credits file gives the KayKit Forest piece path as
  `fbx/Tree_Bare_1_A_Color1.fbx` under the pack root, but the file is under
  `Assets/fbx/` (correction 2); `check_pack.ps1` still says the allowlist has
  2,200 entries (correction 3).

## 5. Code changes and other-zone effect (claim 5)

- `island_runtime._decorate_friend` now first scans direct `MeshInstance3D`
  children of the friend. It returns before making the six loose primitives
  only when a direct child's name starts with `Body`, its mesh has at least one
  surface, and surface 0 has a `BaseMaterial3D` material with a non-null
  `albedo_texture`. In the tree at `022c752`, only grove and cove friends meet
  this: the other five `*-friends.glb` files have 0 textures, 0 textured
  materials and 0 mesh nodes named `Body*` (old untextured 15-mesh Puffs:
  falls 45 meshes, peaks 45, words 45, meadow 15, hollow 30). Mossy Puff is
  loaded through `world/adventure/creature.gd`
  (`preload("res://assets/models/mossy_alpha10.glb")`), not through
  `island_runtime._add_friends`, so this function is not used for it. The
  probe confirms `extra_meshes=1` for all eight rebuilt Puffs and the six old
  primitives still appear for the old GLB in the negative control.
- `static_geometry_batch.gd`: contact shadows are now skipped when building
  the source list, by the `contact_shadow` group or a `ContactShadow` name
  prefix (`render_style.blob_shadow` sets both and uses a `ShaderMaterial`
  override). They were already rejected later by the `ShaderMaterial` check;
  the change makes "never batch contact shadows" explicit. The new
  single-source branch sets `static_batch_nodes=[]` and
  `static_batch_sources=[]` when exactly one mergeable source exists and no
  other `MeshInstance3D` besides contact shadows; it adds no batch node, hides
  no mesh and changes no visibility.
- Other zones: the contact-shadow rule applies everywhere, but shadows could
  not merge before either; the one-mesh settlement adds an empty metadata
  marker to any matching group in any zone, with no draw, mesh or visibility
  change. The only readers of `static_batch_nodes` / `static_batch_sources`
  in the tree are `static_geometry_batch.gd`, `tests/island_hours_smoke.gd`
  and `tools/qa/qa_454_zone_puffs.gd`; the smoke test counts only Cove
  lessons/friends/beachcomber. No other-zone behaviour change was found, and
  the full suite on `022c752` passed.
- `tests/island_hours_smoke.gd`: the old two-source fixture (parent mesh with
  visible child, shader mesh, transparent mesh) is unchanged. The new check
  sits inside the `if zone == "cove"` block and adds a single-mesh fixture and
  a mixed fixture. Own suite log: `PASS: A parent with a visible child is not
  merged (got 2 sources)`, `PASS: Shader, transparent and parent-with-child
  props stay authored`, `PASS: A single-mesh group is settled as already
  batched without a batch node (sources=0 meta=true children=1 visible=true)`,
  `PASS: A group with one mergeable mesh and a shader piece is not settled
  (meta=false)`, `PASS: Every Cove friend keeps its animated root and batches
  its pieces (got 4 of 4)`; `Island hours smoke: 0 failure(s)`.
- Verdict on guards: none weakened. `qa_448` replaced a weakest-of-two `minf`
  check with per-tool and worst-of-two `maxf` checks and added checks;
  `qa_450` kept all old checks; `movement_smoke` changed a comment only;
  `island_hours_smoke` kept the old fixture and added checks; the batcher
  change adds an explicit exclusion and a metadata marker without hiding
  anything new.

## 6. Probe `qa_454_zone_puffs.gd` (claim 6)

- New tree: suite log `zone_puffs.log` has 188 `PASS` lines, 0 `FAIL` lines
  and `QA qa_454_zone_puffs: 188 check(s), 0 failure(s), 11 s`; suite summary
  entry `ok zone_puffs (0 failures)`. The archived `probe454.log` has the same
  188 checks, 0 failures.
- Old GLBs swapped in (the two old hashes above, reimported in the worktree,
  then the new GLBs restored and hashes checked): own run exit 1, 100 checks,
  64 `PASS`, 36 failure(s), 11 s. The 36 `ERROR: FAIL:` lines are identical
  after sorting to the archived `454-work/probe_old.log` lines. The record's
  "36 FAIL lines" means these 36 `ERROR: FAIL:` lines; the probe prints
  failures with `ERROR: FAIL:`.
- `run_suite.sh` line 103 has `zone_puffs` immediately before line 104
  `guard_fixture`.

## 7. Contract, beats, voice (claim 7)

- `content.json` is not in the piece 454 diff (`7566e70..022c752` minus the
  piece 455 docs commit). The probe passes, per Puff, the content id/at/fact
  clip checks, the shipped `.ogg` file check, the keep-out collider (layer 1,
  cylinder r 0.78, h 1.5 at y 0.75), the zap target (layer 2, box
  2 x 1.7 x 2 at y 0.7), four friends per zone and `friends_by_id` count 4.
  Positions match the authored x/z and y stays within the idle-bob/hop band
  (probe allows 0.78 m); no new position value was introduced.
- Idle turn and hop code in `island_runtime.gd` (friend hop/bob lines around
  725-726) is unchanged; the only change in that file in piece 454 is
  `_decorate_friend`. The 454 probe does not separately measure idle turn or
  hop motion; the record already says no manual play-through was played.
- Bramble beat: `character_beat.gd` is unchanged; its spec ties Grove to
  `Friend3` with pages `grove-bramble-nap` / `story-grove-bramble-nap`. Probe
  passes `Grove keeps its Bramble beat tied to Friend3`, `Grove still builds
  its Bramble CharacterBeat prop`, and `the Bramble beat ids are unchanged`.
  The Snow beat is the Peaks beat (`Friend0`, `peaks-warm-inside`) and the
  Page Puff story is Words-only (`Friend1`, `_add_page_story` returns unless
  `id == "words"`). Piece 454 changed neither those GLBs nor those scripts or
  content rows; the suite `island_hours` passes 0 failures. None of the eight
  rebuilt Puffs carries a Snow or Page beat.
- Voice lines: no voice or content file changed. The probe checks the eight
  fact clip ids and `.ogg` existence; audio was not re-listened (same as the
  record's "not proven" note).

## 8. Fixed-stand numbers: what reproduces (claim 8)

Archived `godot/build/qa/454-work/views_before.log` and `views_after.log`
contain exactly:

```
V454_ENV adapter=AMD Radeon Graphics api=12_0 window=(1280, 720) warm=12
V454_FIXED grove stand=(-15.65,31.00) look_at=(-16.00,28.00) draws=365 prims=734335 objects=420
V454_FIXED cove stand=(-25.65,9.00) look_at=(-26.00,6.00) draws=146 prims=696523 objects=158
V454_FIXED grove stand=(-15.65,31.00) look_at=(-16.00,28.00) draws=336 prims=730093 objects=391
V454_FIXED cove stand=(-25.65,9.00) look_at=(-26.00,6.00) draws=132 prims=695814 objects=144
```

The table values and differences reproduce exactly from those lines: Grove
-29 draws, -4,242 primitives, -29 objects; Cove -14 draws, -709 primitives,
-14 objects. The stands match `qa_454_views.gd` (friend x + 0.35, z + 3.0;
Grove Friend0 at (-16, 28), Cove Friend0 at (-26, 6)). The archived
`454-work/old/` and `new/` hashes equal the old (`2b7a223`) and shipped new
GLBs, and `before/` and `after/` each hold 8 stills.

Not reproducible: an independent rerun of the windowed capture (this audit did
not rerun it), any run-to-run variance or repeat samples (only one before and
one after log exist), cold-cache or timed frames, and any other GPU,
resolution or quality setting. The per-Puff stands exist in the logs (8
`V454_STILL` lines each) but, as the record says, they are not a per-Puff
comparison.

## 9. Full suite (claim 9)

Own run from the clean detached worktree at `022c752` with
`qa.ps1 -Godot ...\.toolchain\Godot_v4.7.2-stable_win64_console.exe -Out
...\godot\build\qa\457`:

```
suite run 2026-12-19 17:02:19 UTC
commit=022c7528a262752b5fec0fdcc2a335943a32a243
tree=clean
entries=90
pass-lines=4093
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`driver.log` ends `SUITE_DRIVER_EXIT=0`; `suite_ps_exit=0`. Per-entry logs and
`suite-summary.txt` are in `godot/build/qa/457/`. `zone_puffs` is `ok (0
failures)` (188 PASS, 0 FAIL); `guard_fixture` is `ok (expected loud crash:
exit=1 failures=2)`; `island_hours` is `ok (0 failures)` with the new
single-mesh/mixed checks passing; `child_model` 33 checks, `hero_tools` 91
checks, `movement` 0 failures.

Tree state note: the worktree was clean at `022c752` before the run. Godot's
import inside `qa.ps1` rewrote 1,007 existing `.import` files (line-ending
stat-only; `git diff --numstat` showed 0 changed lines). Before the suite
ended, `git add -u` in that throwaway worktree refreshed the index, leaving
zero content diff and `tree=clean` in the summary (same method as the piece
455 audit). No tracked content was changed by the audit.

## 10. Proven, not proven, false

Proven by files and own commands:

- All model, vertex, triangle, size, origin, atlas, material, animation and
  old-GLB structure numbers in the record table, except the swapped old byte
  sizes (correction 1).
- Builders exist, run with Blender 4.5.3 and rebuild both GLBs byte-identical;
  extracted atlases equal the committed PNGs.
- Eight atlases and `.import` files committed; allowlist entries match fresh
  import cache names with no duplicates; credits and licence rows cover every
  reused pack piece, all CC0.
- Code-change behaviour, guard checks and no weakened guard; the skip and
  batcher changes affect only intended behaviour and no other zone's current
  models; full suite 90 entries, 4,093 pass lines, 0 fail lines, exit 0.
- `qa_448` 33/0, `qa_450` 91/0, movement 0 failures, `qa_454_zone_puffs`
  188/0 on the new tree and 36 failures/exit 1 on the old GLBs with failing
  lines identical to the archive.
- Fixed-stand numbers reproduce from the archived logs; arithmetic and stands
  match.

Claimed but not proven here:

- An independent windowed draw rerun, repeat variance, cold-cache or
  frame-time measurement; only the archived single before/after logs exist.
- Pack validation of the updated allowlist by `check_pack.ps1`; no post-454
  EXE exists.
- Re-listened voice lines, hand-played idle turn/hop/greet, or visual review
  of the stills and preview sheets.
- Other zones' beat flows by hand; only the suite's automated probes ran.

False or wrong in the record/docs:

- The old GLB byte sizes are swapped in `docs/qa/454-zone-puffs.md` line 56.
- The credits path for the KayKit Forest piece omits `Assets/`.
- `check_pack.ps1`'s allowlist count comment is stale after the +16 lines.

## 11. Corrections to `docs/qa/454-zone-puffs.md`

Appended as §11 there:

1. Model numbers, old GLBs line: byte sizes are swapped. Old
   `grove-friends.glb` is 216,492 B (SHA-256 `931e1094...`) and old
   `cove-friends.glb` is 216,452 B (SHA-256 `395df107...`), matching the
   plan table; both are 15 meshes / 15 materials / 0 textures per Puff.
2. `godot/ASSET_CREDITS.md` KayKit Forest row: the piece path is
   `Assets/fbx/Tree_Bare_1_A_Color1.fbx` under the pack root, not
   `fbx/Tree_Bare_1_A_Color1.fbx`.
3. `godot/tools/qa/windows/check_pack.ps1` header still describes the
   allowlist as 2,200 entries; it is 2,216 after this piece, and no post-454
   EXE exists yet to validate it against a pack.

## 12. Verdict

**PASS WITH CORRECTIONS.** No functional defect found. All eight models,
builders, probes, allowlist, credits/licence coverage, code changes, beats,
voice ids and the full clean-tree suite pass. Only the swapped old-GLB byte
sizes in the record and two minor doc paths/counts need correction.
