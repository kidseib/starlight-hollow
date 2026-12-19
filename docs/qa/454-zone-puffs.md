# Piece 454 — Grove and Cove zone Puffs

Date: 19 December 2026. Branch `godot-development`. Scope: the four Letterleaf
Grove Puffs (`grove-friends.glb`) and the four Pebblecount Cove Puffs
(`cove-friends.glb`). The other twelve Puffs, Mossy Puff, the Tally wheel, the
Paper Boat, zone geometry, voice lines and every perf ceiling are untouched.

## What changed

- The old 15-mesh, 15-material, untextured Puff ball in both GLBs is replaced by
  a real model per Puff: one mesh (`Body`), one surface, one material
  (`<Name> atlas`), one 128x128 atlas, built in Blender 4.5.3 from CC0 pack
  pieces plus modelled geometry (`tools/puffs_454_lib.py`,
  `tools/build_grove_puffs_454.py`, `tools/build_cove_puffs_454.py`).
- `island_runtime._decorate_friend` skips the six old loose primitives (mouth,
  cheeks, shoes, tuft) when the friend carries a textured `Body` mesh, and
  keeps the old path for every other zone.
- `static_geometry_batch.gd`: runtime `ContactShadow` discs never batch, and a
  group whose only authored mesh is one mergeable mesh is settled as
  "already batched" (`static_batch_nodes` = `[]`, no batch node, no visibility
  change). `tests/island_hours_smoke.gd` gains a guarded check for the
  one-mesh settlement and for a mixed group that must not settle; the existing
  guard fixture (two sources, shader and transparent props left alone) is
  unchanged.
- New guarded probe `tools/qa/qa_454_zone_puffs.gd`, placed before
  `guard_fixture` in `tools/qa/run_suite.sh`.
- A1: `tests/movement_smoke.gd` Starbolt comment now reads 3,442 (no budget
  changed). A2: `tools/qa/qa_450_hero_tools.gd` first-person assertions
  tightened (61 -> 91 checks). A3: `tools/qa/qa_448_child_model.gd` asserts
  exactly 18 clips, per-tool and worst-over-both grip gap, and skinned visible
  body in both views (25 -> 33 checks).

## Model numbers (GLB accessors and atlas PNGs, measured)

| Zone  | Puff          | GLB id  | Tris  | Verts | Size W x H x D (m) | Material          | Atlas PNG | PNG bytes |
|-------|---------------|---------|-------|-------|--------------------|-------------------|-----------|-----------|
| Grove | Leaf Puff     | Friend0 | 2,582 | 1,594 | 1.062 x 1.283 x 0.933 | LeafPuff atlas    | 128x128   | 1,345 |
| Grove | Fuzzle Puff   | Friend1 | 2,394 | 1,278 | 1.030 x 1.211 x 1.049 | FuzzlePuff atlas  | 128x128   | 1,385 |
| Grove | Violet Puff   | Friend2 | 2,468 | 1,438 | 1.048 x 1.227 x 1.019 | VioletPuff atlas  | 128x128   | 1,428 |
| Grove | Bramble Puff  | Friend3 | 2,890 | 1,601 | 1.118 x 1.267 x 0.915 | BramblePuff atlas | 128x128   | 1,371 |
| Cove  | Pebble Puff   | Friend0 | 2,459 | 2,260 | 1.030 x 1.187 x 0.935 | PebblePuff atlas  | 128x128   | 1,375 |
| Cove  | Shell Puff    | Friend1 | 3,138 | 1,831 | 1.030 x 1.274 x 1.085 | ShellPuff atlas   | 128x128   | 1,386 |
| Cove  | Bubble Puff   | Friend2 | 2,868 | 1,959 | 1.082 x 1.337 x 0.953 | BubblePuff atlas  | 128x128   | 1,301 |
| Cove  | Tidepool Puff | Friend3 | 3,168 | 2,326 | 1.030 x 1.225 x 0.915 | TidepoolPuff atlas | 128x128  | 1,423 |

- Budget check: all eight inside 1,800-3,200 triangles (lowest 2,394, highest
  3,168). Vertices are glTF POSITION counts.
- Origin at the feet: min y 0.000 for all eight (range -0.06..0.02).
- Per GLB: 8 nodes (4 Friend roots, 4 `Body` mesh children named `Body` in the
  file; Godot's importer renames scene duplicates to `Body2..4`), 4 meshes,
  4 materials, 4 images, 0 animations.
- `grove-friends.glb`: 261,556 B, SHA-256
  `2e89d82fe04c7775da2ac1bfdf396051c80dbc9dad11d0ad9cfab32f1da9db2c`.
- `cove-friends.glb`: 348,196 B, SHA-256
  `b1c293495b38c8a98c02b7a39b2643455735d16fdfcb40455bcc7439151717f5`.
- Old GLBs (before): 216,492 B (grove) / 216,452 B (cove), 64 nodes,
  60 meshes, 60 materials, 0 images, 0 animations; 15 meshes per Puff.

## Runtime numbers (live nodes, measured by the probe and the capture run)

Per Puff after the rebuild: 2 `MeshInstance3D` nodes under the friend (`Body`
with 1 surface, 1 material, 1 128x128 textured atlas; plus the runtime
`ContactShadow` disc), 0 old primitives, `static_batch_nodes` settled.
Live triangle count equals the GLB count for every Puff (2,582 / 2,394 / 2,468 /
2,890 Grove; 2,459 / 3,138 / 2,868 / 3,168 Cove).

Before (old GLB, same probe's live read): 32 mesh nodes, 7,236 triangles,
31 surfaces, 18 materials, 0 textured under each friend (the old 15-mesh Puff
plus the six runtime primitives, their materials and the shadow disc).

Unchanged and asserted per Puff: content id, `at` position, fact clip
(`creature-intro-df8afb45`, `afaab6a1`, `678e40c5`, `7297db9c` for Grove;
`58c3d549`, `8ff3cd8d`, `6a950aed`, `de96d91b` for Cove, each shipped as
`.ogg`), keep-out `StaticBody3D` layer 1 with `CylinderShape3D` r 0.78, h 1.5 at
y 0.75, `ZapTarget` layer 2 with box 2 x 1.7 x 2 at y 0.7, and the Grove Bramble
beat stays tied to `Friend3` (beat ids `grove-bramble-nap` /
`story-grove-bramble-nap` present in `character_beat.gd`).

## Draws and primitives at a fixed stand

Capture: windowed D3D12 (`api=12_0`), AMD Radeon Graphics, 1280x720, HUD
hidden, third person, 12 warm frames per read, explorer standing 3.0 m in
front of the first Puff of the zone (+0.35 m x offset) and looking at it.
Evidence script `tools/qa/qa_454_views.gd` (not in the suite).

| Zone  | Fixed stand (x, z) | Look-at (x, z) | | Draw calls | Primitives | Objects |
|-------|--------------------|----------------|---|-----------:|-----------:|--------:|
| Grove | (-15.65, 31.00) | (-16.00, 28.00) | before | 365 | 734,335 | 420 |
| Grove | (-15.65, 31.00) | (-16.00, 28.00) | after  | 336 | 730,093 | 391 |
| Cove  | (-25.65, 9.00)  | (-26.00, 6.00)  | before | 146 | 696,523 | 158 |
| Cove  | (-25.65, 9.00)  | (-26.00, 6.00)  | after  | 132 | 695,814 | 144 |

- Difference at the fixed stand: Grove -29 draws, -4,242 primitives,
  -29 objects; Cove -14 draws, -709 primitives, -14 objects. Whole-frame
  numbers include every other prop in view, so the difference is what the four
  rebuilt Puffs in that zone contribute to the frame, not the Puff alone.
- Cache state: every read is taken after the zone opened, 1.4 s settle and 12
  warm frames with the same warm in-memory pipeline state for before and after.
  No cold-cache, cache-cleared or timed frame measurement was made.
- Per-Puff stands (3.0 m in front of each friend) were also captured and are in
  the evidence logs; their whole-frame draw counts are dominated by what else is
  in view and are not a per-Puff comparison.

## Fail-loud and guard evidence

- Old GLBs swapped in (`454-work/old/`), reimported, probe run:
  exit 1, 36 `FAIL` lines (64 GLB nodes, 15 children per friend, no Body
  texture, old primitives, etc.). Log: `454-work/probe_old.log`.
- New GLBs: probe exit 0, 188 checks passed, 0 failed (`454-work/probe454.log`).
- `qa_454_views.gd` before/after stills for all eight Puffs:
  `godot/build/qa/454-work/before/` and `after/` (gitignored), plus
  `grove-before-after.jpg` and `cove-before-after.jpg` contact sheets and
  Blender preview sheets in `previews/`.
- Suite: full clean-tree run into `build/qa/454` on commit `90dec68`
  (`build/qa/454/suite-summary.txt`): `tree=clean`, `entries=90`,
  `pass-lines=4093`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`.
  `zone_puffs.log`: 188 PASS, 0 FAIL. `guard_fixture` failed loud as designed
  (unguarded fixture probe), which the suite expects. Previous green suite
  (piece 453): 89 entries, 3,865 pass lines, 0 failures.

## What is not proven

- No frame-time or GPU cost claim: only draw-call, primitive and object counts
  at one fixed stand per zone on one GPU (AMD Radeon Graphics, D3D12). No
  other GPU, resolution or quality setting was measured, and no cold-cache
  run was made.
- The stills are whole-frame third-person captures at about 3 m; fine detail
  (petal hood, shell ridges, small dots) was checked only in Blender preview
  renders and by zooming the stills, not in close-up engine shots.
- Idle turn, hop and the greet beat were exercised only through the existing
  suite probes that cover friends; no manual play-through was played.
- The other five zone friend GLBs (`meadow`, `falls`, `peaks`, `words`,
  `hollow`) still use the old runtime primitives path; that path is unchanged
  and covered only by the existing suite probes for those zones.
- Voice lines, facts and any audio were not re-listened; the probe only checks
  the clip ids and that the `.ogg` files ship.

## 11. 457 audit corrections (19 December 2026)

1. Model numbers, old GLBs line: the byte sizes are swapped. Old
   `grove-friends.glb` is 216,492 B (SHA-256 `931e1094...`) and old
   `cove-friends.glb` is 216,452 B (SHA-256 `395df107...`), matching the plan
   table; both are 15 meshes / 15 materials / 0 textures per Puff.
2. `godot/ASSET_CREDITS.md` KayKit Forest row: the piece path is
   `Assets/fbx/Tree_Bare_1_A_Color1.fbx` under the pack root, not
   `fbx/Tree_Bare_1_A_Color1.fbx`.
3. `godot/tools/qa/windows/check_pack.ps1` header still describes the
   allowlist as 2,200 entries; it is 2,216 after this piece, and no post-454
   EXE exists yet to validate it against a pack.
