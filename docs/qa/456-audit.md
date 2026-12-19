# Piece 459 — independent audit of piece 456 (Falls and Peaks zone Puffs)

Date: 19 December 2026. Branch `godot-development`. Audited commit `4ae9138`
(`456d`), origin `godot-development`. Piece 456 is `615f33c` (`456b`, code,
assets and docs) plus `e315bf2` (`456c`) and `4ae9138` (`456d`), both docs only.
Base before piece 456: `022c752`. The piece 457 audit commit `ea985a3` sits
between `615f33c` and `e315bf2` and changes `docs/qa/454-*` only. Origin was
still `4ae9138` when the audit started and when it ended, so piece 458 had not
pushed anything.

This audit was docs-only. No game code, asset, probe, suite entry, threshold or
record number was changed. All checks were made in a detached worktree at
`4ae9138` under `godot/build/qa/459-work/tree` with its own fresh Godot import
cache; the worktree was removed after the docs commit. The main tree was not
edited. Evidence is kept in `godot/build/qa/459/` (suite logs and summary) and
`godot/build/qa/459/audit/` (own GLB parse, builder logs, old/new probe logs and
drivers, old-GLB friend dump, standalone settings logs, check-pack log).

## 1. Probe and suite

- `godot/tools/qa/run_suite.sh` line 103 has
  `"zone_puffs||tools/qa/qa_454_zone_puffs.gd"` immediately before line 104
  `"guard_fixture||tools/qa/qa_360_fixture_unguarded.gd"`; that is the only
  `zone_puffs` line in the suite list.
- Own full suite run from the clean detached worktree at `4ae9138` with
  `qa.ps1 -Godot ...\.toolchain\Godot_v4.7.2-stable_win64_console.exe -Out
  ...\godot\build\qa\459`:

```
suite run 2026-12-19 18:14:57 UTC
commit=4ae91384657b9ef94817df0239097e2244eb1a95
tree=dirty
entries=90
pass-lines=4240
fail-lines=0
exit=0
verdict=SUITE PASSED
```

  `pass-lines=4240` and `fail-lines=0` reproduce the record. `entries=90`
  reproduces. `tree=dirty` is Godot's import rewriting 1,013 existing
  `.import` files with line-ending stat changes only: `git diff --numstat` was
  0 lines and `git add -u` left the worktree clean at `4ae9138` (same effect
  noted in the piece 457 audit, where `git add -u` was done before the suite
  ended so the summary printed `tree=clean`). No tracked content changed.
- Per-entry logs in `godot/build/qa/459/`: `zone_puffs.log` has 335 `PASS`
  lines, 0 `FAIL` lines and `QA qa_454_zone_puffs: 335 check(s), 0 failure(s),
  22 s`; `settings_pad_touch.log` 21 checks, 0 failures; `guard_fixture.log`
  failed loud as the suite expects (4 checks, 2 failures, engine SCRIPT ERROR);
  `character_beats.log` "Character beats smoke: 0 failure(s)";
  `island_hours.log` "Island hours smoke: 0 failure(s)"; `child_model` 33/0;
  `hero_tools` 91/0; `movement` 0 failures. `driver.log` ends with suite exit
  0.

## 2. Guard (old and new GLBs)

- Old GLBs swapped back in from `022c752` (byte-identical to the archived
  `456-work/old/`): `falls-friends.glb` 166,464 B SHA-256
  `68e3da3614736b9b8ff7c52f27f706997270bd73e888507b7e6b5ef142093daf`,
  `peaks-friends.glb` 166,432 B SHA-256
  `15eef49dcd19d49b4849e2dd21e5cc8b1f9d8385da5a4856ca1131dfeb3011af`.
  Reimport with Godot headless editor: exit 0. Probe through `qa.ps1
  -Scenario tools/qa/qa_454_zone_puffs.gd`: **exit 1, 269 checks, 28
  failures, 28 `ERROR: FAIL:` lines** in 28 s. The sorted 28 failing lines are
  identical to the archived `456-work/probe_old.log`. Grove and Cove still
  pass in the same run. This reproduces the record's "exit 1, 28 FAIL lines".
- New GLBs restored (`git checkout`): `falls-friends.glb` 216,656 B SHA-256
  `08b884adc38c72e2844198af380c73e79605a204cf2b0e13ee2a9fa66eb85068`,
  `peaks-friends.glb` 221,180 B SHA-256
  `da44c46400b2b62e9b78870ecd47fcae221c0d67700c88dedc866d802ed8c55a`.
  Reimport exit 0. Probe: **exit 0, 335 checks, 0 failures** in 30 s. This
  reproduces the record's 335/0.

## 3. Models (own GLB parse, not quoted)

Parsed with Blender 4.5.3's bundled Python (`audit/parse_glb.py`). Every value
matches the record table:

| Zone  | Friend  | Puff       | Tris  | Verts | W x H x D (m)         | Min y | Material          | Atlas bytes |
|-------|---------|------------|-------|-------|-----------------------|-------|-------------------|-------------|
| Falls | Friend0 | SplashPuff | 2,578 | 1,433 | 1.030 x 1.330 x 0.960 | 0.000 | SplashPuff atlas  | 1,378       |
| Falls | Friend1 | PebblePuff | 2,384 | 2,013 | 1.030 x 1.284 x 0.934 | 0.000 | PebblePuff atlas  | 1,398       |
| Falls | Friend2 | MintPuff   | 2,804 | 1,621 | 1.030 x 1.323 x 0.937 | 0.000 | MintPuff atlas    | 1,409       |
| Peaks | Friend0 | SnowPuff   | 3,072 | 2,397 | 1.030 x 1.325 x 0.931 | 0.000 | SnowPuff atlas    | 1,390       |
| Peaks | Friend1 | StarPuff   | 2,209 | 1,217 | 1.030 x 1.327 x 0.933 | 0.000 | StarPuff atlas    | 1,360       |
| Peaks | Friend2 | DreamPuff  | 2,660 | 1,563 | 1.030 x 1.325 x 0.931 | 0.000 | DreamPuff atlas   | 1,398       |

- Each GLB: 6 nodes (3 `FriendN` roots, 3 `Body` mesh children), 3 meshes,
  3 materials, 3 images, 3 textures, 0 animations, 1 scene. Each Puff: 1 mesh,
  1 primitive (1 surface), 1 material `<Name> atlas` with `baseColorTexture`,
  1 embedded 128x128 PNG, origin at the feet (min y 0.000).
- The six embedded PNGs are byte-identical to the committed
  `falls-friends_<Name>.png` / `peaks-friends_<Name>.png` (same SHA-256 and
  byte size: 1,378 / 1,398 / 1,409 / 1,390 / 1,360 / 1,398).
- Old GLBs: 48 nodes total (3 Friend roots + 45 mesh children, 15 per Puff),
  45 meshes, 45 materials, 0 images, 0 textures, 0 animations; 6,780 triangles
  total (2,260 per Puff). So each old Puff was 15 meshes / 15 materials /
  0 textures, as the record says. Byte sizes 166,464 B (falls) / 166,432 B
  (peaks) are correct.
- Before (old GLB) live read: the archived `456-work/views_before.log` has
  `V454_MODEL … mesh_nodes=32 tris=7236 surfaces=31 materials=18 textured=0`
  for all six Falls/Peaks Puffs, and my own dump of the old-GLB runtime
  (`audit/dump_old.log`) shows the same 32 mesh nodes, 31 non-shadow surfaces
  and 7,236 triangles per friend. The record's numbers are right, but its
  parenthetical explanation is incomplete (correction 3): the 32 nodes are
  15 old GLB meshes + 6 runtime primitives + **10 batcher `StaticBatch0..9`
  nodes** + 1 `ContactShadow`. The triangle total is 2,260 (old Puff) + 1,448
  (five 288-tri orbs and an 8-tri prism) + 3,528 (the 10 batched copies) =
  7,236. The 18 materials are the 15 old Puff materials plus the 3 primitive
  materials; the batcher reuses them.
- After (new GLB): each friend has 2 mesh nodes (`Body` + `ContactShadow`),
  1 surface, 1 material, 1 textured 128x128 atlas, and live tris equal the GLB
  count for all six Puffs. `metadata static_batch_nodes` is present; no batch
  node is created for one-mesh groups.

## 4. Builders

Committed builders copied to a temp tree and run with Blender 4.5.3 LTS
(`.toolchain/blender-4.5.3-windows-x64/blender.exe`), with `--out-dir` in temp
so the worktree was not touched:

- `build_falls_puffs_456.py`: exit 0, `PUFF454_DONE falls 3`. Rebuilt GLB
  SHA-256 `08b884ad…` equals the shipped GLB byte for byte. Extracted
  `atlas_src/falls/{SplashPuff,PebblePuff,MintPuff}.png` SHA-256 equal the
  committed `falls-friends_*.png`.
- `build_peaks_puffs_456.py`: exit 0, `PUFF454_DONE peaks 3`. Rebuilt GLB
  SHA-256 `da44c464…` equals the shipped GLB byte for byte. Extracted
  `atlas_src/peaks/{SnowPuff,StarPuff,DreamPuff}.png` SHA-256 equal the
  committed `peaks-friends_*.png`.
- Builder logs print the record's triangle counts (2,578 / 2,384 / 2,804 and
  3,072 / 2,209 / 2,660); pre-export vertex counts are higher than glTF
  POSITION counts (exporter dedup), so the record's "Vertices are glTF
  POSITION counts" is correct.
- Pack inputs: only the 8 Quaternius Stylized Nature MegaKit files named in
  the record exist in the approved pack (`Plant_1`, `Pebble_Round_1`,
  `Pebble_Round_4`, `Pebble_Square_2`, `Clover_1`, `Pine_1` with material
  `Leaves_Pine`, `Petal_5`, `Flower_3_Single`); `Pebble_Round_4`,
  `Clover_1` and `Flower_3_Single` are each placed twice as stated. No KayKit
  piece is referenced by either builder. `License_Standard.txt` in the pack
  confirms CC0 1.0 Universal, models by @Quaternius.

## 5. Atlases, allowlist, credits, licence

- The six atlases and their six `.import` files are committed in `615f33c`.
  The fresh worktree import produced six `.ctex` files whose hash names equal
  the `.import` `path=` values and the allowlist `.ctex` rows.
- `godot/tools/qa/windows/pack_allowlist.txt` has 2,228 lines (2,216 after
  piece 454; +12), 2,228 unique lines, no duplicates. The six `.import` paths
  and six `.ctex` paths each appear exactly once.
- `godot/ASSET_CREDITS.md` has a Zone Puffs (piece 456) section with pack name,
  author (Quaternius, with links), CC0 1.0 Universal licence, source path, all
  8 pieces, every edit, per-Puff attribution and hashes. `docs/licence-audit.md`
  has the 19 December 2026 piece 456 update naming the same pieces and
  Quaternius/CC0 1.0. The pack licence file confirms CC0 1.0.
- Doc errors found: the credits builder byte sizes are wrong (correction 4);
  `check_pack.ps1`'s header count is stale (correction 5).
- No post-456 executable exists. `check_pack.ps1` on the newest EXE
  (`godot/build/windows-11.75-final/StarlightHollow.exe`, which predates pieces
  448, 450, 453, 454 and 456) with the new allowlist: exit 2, `entries=2200
  allowlist=2228 unexpected=8 missing=36 forbidden=0`. The allowlist is
  structurally valid but is not pack-validated against a post-456 build.

## 6. Code, contracts and guards

- `git diff --name-only 022c752 615f33c` lists only: `docs/licence-audit.md`,
  `docs/qa/456-zone-puffs-2.md`, `godot/ASSET_CREDITS.md`, the two friend GLBs,
  six atlas PNGs + six `.import`, the two builders, `qa_454_views.gd`,
  `qa_454_zone_puffs.gd` and `pack_allowlist.txt`. No `island_runtime.gd`,
  `static_geometry_batch.gd`, `render_style.gd`, `content.json`,
  `character_beat.gd`, voice file, `godot/tests/` file, other Puff GLB or
  budget was changed. `456c` and `456d` change the 456 doc only.
- `qa_454_zone_puffs.gd` diff: adds the Falls and Peaks entries to `EXPECTED`,
  derives node/mesh/material/image/friend counts from the spec instead of the
  hard-coded 4 (Grove and Cove keep the same counts), and replaces the
  Grove-only beat check with a `BEATS` table check. No check was dropped:
  Grove keeps the friend tie, prop, and id checks and gains a page/zone check;
  Peaks gains all four. No threshold changed (`TRIS_MIN` 1800, `TRIS_MAX`
  3200, width 0.9–1.3, height 0.85–1.35, min y -0.06..0.02, atlas 128).
  `qa_454_views.gd` is evidence only and is not in the suite list.
- Beat table matches the real content: `character_beat.gd` `BEATS` has Grove
  `friend: Friend3`, page `grove-bramble-nap`, clip `story-grove-bramble-nap`;
  Peaks `friend: Friend0`, page `peaks-warm-inside`, clip
  `story-peaks-warm-inside`. `content.json` Grove has `Friend3` and Peaks has
  `Friend0` at `(-16, -0.5989, 29.5)` (Snow Puff). The probe passes both beat
  checks in the suite.
- Content: Falls has `Friend0/1/2` with the record's `at` values and fact clips
  `creature-intro-7b103cac`, `creature-intro-42857801`,
  `creature-intro-468f7289`; Peaks has `Friend0/1/2` with the record's `at`
  values and clips `creature-intro-a214b56f`, `creature-intro-9afea539`,
  `creature-intro-ce806536`. All six `.ogg` files ship. Probe passes positions,
  clips, keep-out collider (layer 1, r 0.78, h 1.5 at y 0.75) and zap target
  (layer 2, box 2 x 1.7 x 2 at y 0.7) for all six.
- Page beat: the record says "Peaks Dream Puff's browser (Words) Page beat"
  (correction 2). `island_runtime._add_page_story` returns unless `id ==
  "words"` and ties `PagePuffStory` to Words `Friend1`; Peaks Dream Puff has
  no Page beat. `character_beats_smoke.gd` covers the Words Page Puff story
  and the Peaks Snow CharacterBeat, and passed.

## 7. Fixed-stand numbers

The archived `godot/build/qa/456-work/views_before.log` and `views_after.log`
contain exactly:

```
V454_ENV adapter=AMD Radeon Graphics api=12_0 window=(1280, 720) warm=12
V454_FIXED falls stand=(-17.65,33.00) look_at=(-18.00,30.00) draws=413 prims=744439 objects=435
V454_FIXED peaks stand=(-15.65,32.50) look_at=(-16.00,29.50) draws=338 prims=740614 objects=362
V454_FIXED falls stand=(-17.65,33.00) look_at=(-18.00,30.00) draws=376 prims=739705 objects=396
V454_FIXED peaks stand=(-15.65,32.50) look_at=(-16.00,29.50) draws=306 prims=736706 objects=330
```

The record's table reproduces: Falls 413/744,439/435 → 376/739,705/396
(-37 draws, -4,734 primitives, -39 objects); Peaks 338/740,614/362 →
306/736,706/330 (-32, -3,908, -32). The stands match `qa_454_views.gd`
(friend x + 0.35, z + 3.0) and the script's 1.4 s settle, 12 warm frames and
1280x720 windowed D3D12 settings. `before/` and `after/` each hold 14 stills
(the 8 Grove/Cove stills plus the 6 Falls/Peaks stills); the contact sheets and
the 18 preview PNGs and 2 preview sheets exist as listed. Archived
`old/`/`new/` hashes equal the old and shipped GLBs.

Not reproducible by this audit: an independent windowed draw rerun (the
capture was not rerun), repeat/variance samples, cold-cache or timed frames,
another GPU or resolution. Only one before and one after log exist.

## 8. `settings_pad_touch` flake

- Own full suite: `settings_pad_touch` passed (21 checks, 0 failures, 9 s).
- Four standalone `qa.ps1 -Scenario tools/qa/qa_197_settings.gd` runs in the
  worktree: all exit 0, each 21 checks, 0 failures (22 s each).
- The flake did not reproduce in this audit's runs. It remains an observed
  flake in the archived first run at `615f33c` (`456-work/run1_failed/`: 16
  checks, 2 failures — the d-pad check and the "probe reached its own end"
  wrapper), with the archived standalone rerun passing 21/0. Not diagnosed.

## 9. Proven, not proven, wrong

Proven by files and own commands:

- Suite: 90 entries, 4,240 pass lines, 0 fail lines, exit 0, `SUITE PASSED`;
  `zone_puffs` 335/0. Probe sits at line 103 of `run_suite.sh` before
  `guard_fixture`.
- Guard: old GLBs give exit 1, 269 checks, 28 failures, 28 `ERROR: FAIL:`
  lines identical to the archive; restored new GLBs give exit 0, 335 checks,
  0 failures.
- Every model number in the table, the per-GLB counts, min y, atlas bytes,
  embedded-PNG equality, old-GLB 15/15/0 per Puff, old sizes and hashes.
- Builders rebuild both GLBs byte-identical to the shipped files and extract
  the committed atlases; pack inputs exist; licence is CC0 1.0.
- Six atlases and `.import` files committed; allowlist 2,228 lines with no
  duplicates and all 12 new rows present; credits and licence rows cover every
  pack piece.
- No code outside the piece changed; no guard weakened or check dropped; beat
  table matches `character_beat.gd` and content.
- Archived fixed-stand numbers, stands and differences reproduce.
- `settings_pad_touch` passed in the full suite and in 4 standalone runs.

Claimed but not proven here:

- An independent windowed draw/primitive/object capture (not rerun).
- Pack validation against a post-456 executable (none exists; the newest
  11.75 EXE predates pieces 448–456 and is refused with exit 2).
- Re-listened voice lines, hand-played idle turn/hop/greet or Snow beat, or a
  human look at the stills, contact sheets and Blender previews.
- `settings_pad_touch` root cause; the flake is not diagnosed.

Wrong in the record or docs:

- "six zones" (two places) where the probe covers four zones and 14 Puffs.
- Page beat attributed to Peaks Dream Puff instead of Words Friend1.
- The old-model explanation omits the 10 batcher nodes.
- Credits builder byte sizes; `check_pack.ps1` allowlist count comment.

## 10. Corrections

1. `docs/qa/456-zone-puffs-2.md` lines 25–26 and line 126: "now covers six
   zones: Grove, Cove, Falls and Peaks" / "now covers six zones" is wrong. The
   probe covers four zones (Grove, Cove, Falls, Peaks) and 14 Puffs (4 + 4 + 3
   + 3).
2. `docs/qa/456-zone-puffs-2.md` line 81: "Peaks Dream Puff's browser (Words)
   Page beat" is wrong. The Page Puff story (`_add_page_story`) exists only in
   the Words zone and is tied to Words `Friend1`; Peaks `Friend2` Dream Puff
   has no Page beat. The Words Page Puff story and the Peaks Snow beat are the
   beats `character_beats_smoke.gd` covers.
3. `docs/qa/456-zone-puffs-2.md` lines 69–72: "the old 15-mesh Puff plus the
   six runtime primitives, their materials and the shadow disc" is an
   incomplete explanation of 32 mesh nodes. The exact breakdown is 15 old Puff
   meshes + 6 runtime primitives (five 288-triangle orbs and one 8-triangle
   prism, 1,448 triangles) + 10 batcher `StaticBatch0..9` nodes (3,528
   triangles) + 1 `ContactShadow` = 32 mesh nodes, 31 non-shadow surfaces,
   7,236 triangles, 18 materials. The numbers themselves are right.
4. `godot/ASSET_CREDITS.md` lines 371–372: the builder sizes are wrong. Actual
   blob and file sizes are `godot/tools/build_falls_puffs_456.py` 6,131 B (not
   6,122 B) and `godot/tools/build_peaks_puffs_456.py` 5,408 B (not 5,409 B).
5. `godot/tools/qa/windows/check_pack.ps1` line 6: the header says the
   allowlist has 2,200 entries; it now has 2,228 entries (pre-existing stale
   comment, +12 from piece 456). No post-456 EXE exists to validate it.

## 11. Verdict

**PASS WITH CORRECTIONS.** No functional defect found. The six models,
builders, probe, guard, allowlist, credits/licence coverage, code isolation,
beat table and full clean-content suite reproduce; the record's model, build,
guard and fixed-stand numbers are right. Corrections are wording/doc errors
plus one missing term in the old-model node breakdown.
