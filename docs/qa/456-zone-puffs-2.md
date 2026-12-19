# Piece 456 — Falls and Peaks zone Puffs

Date: 19 December 2026. Branch `godot-development`, start commit `022c752`.
Scope: the three Tallybrook Falls Puffs (`falls-friends.glb`) and the three
Pattern Peaks Puffs (`peaks-friends.glb`). The Meadow, Words and Hollow Puffs,
Mossy Puff, the Tally wheel, the Paper Boat, zone geometry, voice lines and
every perf ceiling and budget are untouched. No batcher or island_runtime code
was changed in this piece.

## What changed

- The old 15-mesh, 15-material, untextured Puff ball in both GLBs is replaced by
  a real model per Puff: one mesh (`Body`), one surface, one material
  (`<Name> atlas`), one 128x128 atlas, built in Blender 4.5.3 from Quaternius
  Stylized Nature MegaKit pieces plus modelled geometry
  (`tools/build_falls_puffs_456.py`, `tools/build_peaks_puffs_456.py`, shared
  `tools/puffs_454_lib.py`). The existing `_decorate_friend` skip for a
  textured `Body` and the one-mesh batcher settlement from piece 454 apply to
  these zones with no further change.
- Six 128x128 atlases committed as `falls-friends_<Name>.png` and
  `peaks-friends_<Name>.png` with their `.import` files; pack allowlist rows
  (12 new lines, sorted), `godot/ASSET_CREDITS.md` and `docs/licence-audit.md`
  rows added.
- `tools/qa/qa_454_zone_puffs.gd` (same name, same single line before
  `guard_fixture` in `run_suite.sh`; suite entries stay 90) now covers four
  zones: Grove, Cove, Falls and Peaks (14 Puffs). Its beat check now reads a
  table: Grove
  Bramble beat on `Friend3` (`grove-bramble-nap`), Peaks Snow beat on `Friend0`
  (`peaks-warm-inside`).
- `tools/qa/qa_454_views.gd` (evidence only, not in the suite) extended to
  Falls and Peaks.

## Model numbers (GLB accessors and atlas PNGs, measured)

| Zone  | Puff        | GLB id  | Tris  | Verts | Size W x H x D (m) | Material         | Atlas PNG | PNG bytes |
|-------|-------------|---------|-------|-------|--------------------|------------------|-----------|-----------|
| Falls | Splash Puff | Friend0 | 2,578 | 1,433 | 1.030 x 1.330 x 0.960 | SplashPuff atlas | 128x128   | 1,378 |
| Falls | Pebble Puff | Friend1 | 2,384 | 2,013 | 1.030 x 1.284 x 0.934 | PebblePuff atlas | 128x128   | 1,398 |
| Falls | Mint Puff   | Friend2 | 2,804 | 1,621 | 1.030 x 1.323 x 0.937 | MintPuff atlas   | 128x128   | 1,409 |
| Peaks | Snow Puff   | Friend0 | 3,072 | 2,397 | 1.030 x 1.325 x 0.931 | SnowPuff atlas   | 128x128   | 1,390 |
| Peaks | Star Puff   | Friend1 | 2,209 | 1,217 | 1.030 x 1.327 x 0.933 | StarPuff atlas   | 128x128   | 1,360 |
| Peaks | Dream Puff  | Friend2 | 2,660 | 1,563 | 1.030 x 1.325 x 0.931 | DreamPuff atlas  | 128x128   | 1,398 |

- Budget check: all six inside 1,800-3,200 triangles (lowest 2,209, highest
  3,072). Vertices are glTF POSITION counts.
- Origin at the feet: min y 0.000 for all six (range -0.06..0.02).
- Per GLB: 6 nodes (3 Friend roots, 3 `Body` mesh children named `Body` in the
  file; Godot's importer renames scene duplicates to `Body2`/`Body3`), 3
  meshes, 3 materials, 3 images, 0 animations.
- `falls-friends.glb`: 216,656 B, SHA-256
  `08b884adc38c72e2844198af380c73e79605a204cf2b0e13ee2a9fa66eb85068`.
- `peaks-friends.glb`: 221,180 B, SHA-256
  `da44c46400b2b62e9b78870ecd47fcae221c0d67700c88dedc866d802ed8c55a`.
- Old GLBs (before): 166,464 B (falls) / 166,432 B (peaks), 48 nodes,
  45 meshes, 45 materials, 0 images, 0 animations; 15 meshes per Puff.
- Pack pieces used (Quaternius Stylized Nature MegaKit, CC0): `Plant_1`
  (Splash crown), `Pebble_Round_1`, `Pebble_Round_4` x2, `Pebble_Square_2`
  (Falls Pebble cairn), `Clover_1` x2 (Mint sprigs), `Pine_1` `Leaves_Pine`
  only (Snow frosted pine), `Petal_5` (Star hood), `Flower_3_Single` x2
  (Dream bell-flowers). No KayKit piece is used in this piece.

## Runtime numbers (live nodes, measured by the probe and the capture run)

Per Puff after the rebuild: 2 `MeshInstance3D` nodes under the friend (`Body`
with 1 surface, 1 material, 1 128x128 textured atlas; plus the runtime
`ContactShadow` disc), 0 old primitives, `static_batch_nodes` settled. Live
triangle count equals the GLB count for every Puff (2,578 / 2,384 / 2,804
Falls; 3,072 / 2,209 / 2,660 Peaks).

Before (old GLB, same capture script's live read): 32 mesh nodes, 7,236
triangles, 31 surfaces, 18 materials, 0 textured under each friend. The 32
mesh nodes are 15 old Puff meshes + 6 runtime primitives + 10 batcher
`StaticBatch0..9` nodes + 1 `ContactShadow`; 7,236 triangles = 2,260 (old Puff)
+ 1,448 (five 288-triangle orbs and one 8-triangle prism) + 3,528 (the 10
batched copies). The 18 materials are the 15 old Puff materials plus the 3
primitive materials; the batcher reuses them.

Unchanged and asserted per Puff: content id, `at` position, fact clip
(`creature-intro-7b103cac`, `42857801`, `468f7289` for Falls;
`creature-intro-a214b56f`, `9afea539`, `ce806536` for Peaks, each shipped as
`.ogg`), keep-out `StaticBody3D` layer 1 with `CylinderShape3D` r 0.78, h 1.5 at
y 0.75, `ZapTarget` layer 2 with box 2 x 1.7 x 2 at y 0.7. Peaks keeps its Snow
CharacterBeat tied to `Friend0` with page `peaks-warm-inside` and clip
`story-peaks-warm-inside`; Grove still keeps its Bramble beat on `Friend3`.
The Page Puff story is Words-only and tied to Words `Friend1`; Peaks Dream
Puff has no Page beat. The suite's character_beats test covers the Words Page
Puff story and the Peaks Snow character beat.

## Draws and primitives at a fixed stand

Capture: windowed D3D12 (`api=12_0`), AMD Radeon Graphics, 1280x720, HUD
hidden, third person, 12 warm frames per read, explorer standing 3.0 m in
front of the first Puff of the zone (+0.35 m x offset) and looking at it.
Evidence script `tools/qa/qa_454_views.gd` (not in the suite).

| Zone  | Fixed stand (x, z) | Look-at (x, z) | | Draw calls | Primitives | Objects |
|-------|--------------------|----------------|---|-----------:|-----------:|--------:|
| Falls | (-17.65, 33.00) | (-18.00, 30.00) | before | 413 | 744,439 | 435 |
| Falls | (-17.65, 33.00) | (-18.00, 30.00) | after  | 376 | 739,705 | 396 |
| Peaks | (-15.65, 32.50) | (-16.00, 29.50) | before | 338 | 740,614 | 362 |
| Peaks | (-15.65, 32.50) | (-16.00, 29.50) | after  | 306 | 736,706 | 330 |

- Difference at the fixed stand: Falls -37 draws, -4,734 primitives, -39
  objects; Peaks -32 draws, -3,908 primitives, -32 objects. Whole-frame
  numbers include every other prop in view, so the difference is what the
  three rebuilt Puffs in that zone contribute to the frame, not the Puff alone.
- Cache state: every read is taken after the zone opened, 1.4 s settle and 12
  warm frames with the same warm in-memory pipeline state for before and after.
  No cold-cache, cache-cleared or timed frame measurement was made.
- Per-Puff stands (3.0 m in front of each friend) were also captured and are in
  the evidence logs; their whole-frame draw counts are dominated by what else is
  in view and are not a per-Puff comparison.

## Fail-loud and guard evidence

- Old Falls and Peaks GLBs swapped in (`456-work/old/`), reimported, probe run:
  exit 1, 28 `FAIL` lines (48 GLB nodes, 15 children per friend, no Body
  texture, old primitives). Log: `456-work/probe_old.log`. Grove and Cove still
  pass in the same run on their rebuilt GLBs.
- New GLBs: probe exit 0, 335 checks passed, 0 failed (`456-work/probe456.log`).
- `qa_454_views.gd` before/after stills for all six Puffs:
  `godot/build/qa/456-work/before/` and `after/` (gitignored), plus
  `falls-before-after.jpg` and `peaks-before-after.jpg` contact sheets,
  `previews/sheet-{falls,peaks}.jpg` Blender preview sheets, and the per-Puff
  `previews/{falls,peaks}-FriendN-{front,tq,back}.png` renders.
- Suite: full clean-tree run into `build/qa/456` on commit `615f33cf`
  (`build/qa/456/suite-summary.txt`): `tree=clean`, `entries=90`,
  `pass-lines=4240`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`.
  `zone_puffs.log`: 335 PASS, 0 FAIL. `guard_fixture` failed loud as designed
  (unguarded fixture probe), which the suite expects. Suite entries stay 90:
  the existing `zone_puffs` line now covers four zones and 14 Puffs. Previous green suite
  (piece 454): 90 entries, 4,093 pass lines, 0 failures.
- First full run into `build/qa/456` (same commit `615f33c`, tree clean) ended
  `SUITE FAILED: 1 script(s)`: `settings_pad_touch` (`qa_197_settings.gd`)
  failed one d-pad walk check ("the pad reaches the settings screen a second
  time") in 8 s. A standalone rerun of `qa_197_settings.gd` passed (21 checks,
  0 failures) and the fresh full rerun above passed everywhere. The failed
  run's summary and log are kept in gitignored `456-work/run1_failed/`. That
  probe is the pause/settings pad walk and does not open an island; it is not
  changed by this piece and the flake is not diagnosed here.

## What is not proven

- No frame-time or GPU cost claim: only draw-call, primitive and object counts
  at one fixed stand per zone on one GPU (AMD Radeon Graphics, D3D12). No
  other GPU, resolution or quality setting was measured, and no cold-cache
  run was made.
- The stills are whole-frame third-person captures at about 3 m; fine detail
  (splash crown, cairn, snow cap pine, bell flowers) was checked in Blender
  preview renders and by zooming the stills, not in close-up engine shots.
- Idle turn, hop and the Snow beat interaction were exercised only through the
  existing suite probes that cover friends and character beats; no manual
  play-through was played.
- The Meadow, Words and Hollow friend GLBs still use the old runtime primitives
  path; that path is unchanged and covered only by the existing suite probes.
- Voice lines, facts and any audio were not re-listened; the probe only checks
  the clip ids and that the `.ogg` files ship.

## 459 audit (19 December 2026)

The independent piece 459 audit is in `docs/qa/456-audit.md`. Verdict: **PASS
WITH CORRECTIONS**. No functional defect was found; the models, builders,
probe (335/0 new, 269 checks / 28 failures / exit 1 on the old GLBs), full
suite (90 entries, 4,240 pass lines, 0 fail lines, exit 0), allowlist,
credits/licence coverage and fixed-stand archive all reproduce. Corrections:

1. Lines 25–26 and 126: the probe covers four zones (Grove, Cove, Falls,
   Peaks) and 14 Puffs, not six zones.
2. Line 81: the Page Puff story is Words-only and tied to Words `Friend1`;
   Peaks Dream Puff has no Page beat.
3. Lines 69–72: 32 mesh nodes = 15 old Puff meshes + 6 runtime primitives +
   10 batcher `StaticBatch0..9` nodes + 1 `ContactShadow`; the numbers
   (7,236 triangles, 31 surfaces, 18 materials) are right.
4. `godot/ASSET_CREDITS.md` lines 371–372: builder sizes are 6,131 B (falls)
   and 5,408 B (peaks), not 6,122 B and 5,409 B.
5. `godot/tools/qa/windows/check_pack.ps1` line 6: allowlist has 2,228
   entries, not 2,200; no post-456 EXE exists to validate it.
