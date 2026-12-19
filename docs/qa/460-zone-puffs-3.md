# Piece 460 — the last six zone Puffs, guard for all 20, and the five piece 456 audit corrections

Date: 19 December 2026. Branch `godot-development`, start commit `84f4e07`
(`458d`), HEAD = origin = `84f4e07`, tree clean. The baseline full suite in the
piece 458 record is 91 entries / 4,259 pass lines / 0 failures (not re-run
before the edits). No build or export was made.

## Part A — five audit corrections (text only)

1. `docs/qa/456-zone-puffs-2.md`: "covers six zones" / "covers six zones:
   Grove, Cove, Falls and Peaks" now reads four zones (Grove, Cove, Falls,
   Peaks) and 14 Puffs, in both places (What changed, and the Fail-loud and
   guard evidence section).
2. `docs/qa/456-zone-puffs-2.md`: "Peaks Dream Puff's browser (Words) Page
   beat" now reads that the Page Puff story is Words-only and tied to Words
   `Friend1`; Peaks Dream Puff has no Page beat, and the suite's
   character_beats test covers the Words Page Puff story and the Peaks Snow
   character beat.
3. `docs/qa/456-zone-puffs-2.md`: the old-model explanation now lists the
   full breakdown: 32 mesh nodes = 15 old Puff meshes + 6 runtime primitives +
   10 batcher `StaticBatch0..9` nodes + 1 `ContactShadow`; 7,236 triangles =
   2,260 + 1,448 + 3,528; 18 materials = 15 old + 3 primitive. No number in
   the original table changed.
4. `godot/ASSET_CREDITS.md`: builder sizes for piece 456 now read
   `tools/build_falls_puffs_456.py` (6,131 B) and
   `tools/build_peaks_puffs_456.py` (5,408 B). Measured `git cat-file -s` of
   the tracked blobs; the CRLF worktree files are 6,240 B and 5,501 B.
5. `godot/tools/qa/windows/check_pack.ps1` line 5 was already 2,228 after
   piece 458, so audit correction 5 needed no edit there. Part B adds 12
   allowlist rows, so that same header was then updated to 2,240 entries.

## Part B — the last six zone Puffs

All 20 zone friends are now one-mesh atlas models. The new six:

- Sunbeam Meadow: `Friend1` Bumble Puff (`BumblePuff`), the only Meadow friend.
- Storysong Words: `Friend0` Song Puff (`SongPuff`), `Friend1` Page Puff
  (`PagePuff`) and `Friend2` Comma Puff (`CommaPuff`).
- Lantern Hollow: `Friend0` Lantern Moth (`LanternMoth`) and `Friend1` Dewdrop
  Puff (`DewdropPuff`).

IDs, positions, content facts/clips, keep-out colliders, ZapTarget boxes, the
idle turn and hop, and the Grove Bramble, Peaks Snow and Words Page beats are
unchanged. `content.json`, `island_runtime.gd`, `character_beat.gd`,
`static_geometry_batch.gd`, zone layout, pickups, the Tally wheel, the Paper
Boat, the player model, hero tools and Mossy were not edited. No voice line
was added. `tools/puffs_454_lib.py` now names each Friend root from the spec's
`id` instead of the loop index (needed for Meadow `Friend1`; every other
family's id already equaled `Friend<index>`, so their builders produce the
same names).

Builders (Blender 4.5.3, `tools/puffs_454_lib.py`):
`tools/build_meadow_puffs_460.py` (2,267 B),
`tools/build_words_puffs_460.py` (6,076 B) and
`tools/build_hollow_puffs_460.py` (5,416 B), all project-owned (MIT).

### Model numbers (GLB accessors, measured)

| Zone   | Friend  | Puff       | Tris  | Verts | Size W x H x D (m)    | Min y | Material          | Atlas PNG bytes |
|--------|---------|------------|-------|-------|-----------------------|-------|-------------------|-----------------|
| Meadow | Friend1 | BumblePuff | 2,396 | 1,285 | 1.030 x 1.210 x 0.970 | 0.000 | BumblePuff atlas  | 1,407           |
| Words  | Friend0 | SongPuff   | 3,124 | 1,750 | 1.031 x 1.282 x 0.931 | 0.000 | SongPuff atlas    | 1,369           |
| Words  | Friend1 | PagePuff   | 2,434 | 1,559 | 1.030 x 1.305 x 0.931 | 0.000 | PagePuff atlas    | 1,364           |
| Words  | Friend2 | CommaPuff  | 3,136 | 1,853 | 1.030 x 1.288 x 0.953 | 0.000 | CommaPuff atlas   | 1,373           |
| Hollow | Friend0 | LanternMoth| 2,650 | 1,445 | 1.131 x 1.249 x 0.976 | 0.000 | LanternMoth atlas | 1,416           |
| Hollow | Friend1 | DewdropPuff| 2,778 | 1,647 | 1.030 x 1.290 x 0.967 | 0.000 | DewdropPuff atlas | 1,370           |

- All six are inside the 1,800-3,200 triangle range (lowest 2,396, highest
  3,136), 0.9-1.3 m wide, 0.85-1.35 m tall, origin at the feet (min y 0.000),
  one mesh, one primitive/surface, one material `<Name> atlas` with
  `baseColorTexture`, one embedded 128x128 PNG, 0 animations.
- Each GLB: meadow 2 nodes (1 Friend1 root + 1 `Body`), 1 mesh / 1 material /
  1 image / 1 texture; words 6 nodes (3 roots + 3 `Body`), 3 / 3 / 3 / 3;
  hollow 4 nodes (2 roots + 2 `Body`), 2 / 2 / 2 / 2.
- Embedded PNGs equal the committed atlases (bytes 1,407 / 1,369 / 1,364 /
  1,373 / 1,416 / 1,370).

### GLB files, old vs new

| GLB | Old bytes | Old SHA-256 | New bytes | New SHA-256 |
|-----|-----------|-------------|-----------|-------------|
| `meadow-friends.glb` | 66,552 | `4317cdb14724016dcd114bb946782345df96bd698d5dd2de80aac9f76c0c6d73` | 58,352 | `a15269aa53143b42dd2820e0c8aef70dea2fc0e5d66456383567557176b99fe0` |
| `words-friends.glb` | 166,432 | `fa89863b31e53d938c1d8724b10ba734a80980c7c940819a55679cf039f58793` | 225,176 | `44953e188ece1810b4a1b047e50443d6995a9fdb0665b5b0414a1ada8ac41795` |
| `hollow-friends.glb` | 116,368 | `94614a5057da749d7ce1a67825cfad1c3473afdeb4cb78098b9dbad5da287858` | 136,884 | `f163ffc9e0809d1ab24f31893605d647357415a4a3d00216e4b602f63d3d23c4` |

Old GLBs: 16 / 48 / 32 nodes, 15 / 45 / 30 meshes and materials, 0 images, 0
animations (15 meshes per old Puff).

### Pack pieces and credits

Quaternius Stylized Nature MegaKit (CC0 1.0 Universal, Quaternius):
`Petal_2.gltf` (Bumble Puff wings, x2), `Mushroom_Common.gltf` (Song Puff cap,
decimate 0.9), `Clover_2.gltf` (Comma Puff sprigs, x2, decimate 0.66),
`Petal_1.gltf` (Lantern Moth wings, x4), `Plant_1_Big.gltf` (Dewdrop Puff
leaf cap). KayKit Adventurers Character Pack 2.0 FREE (CC0 1.0, Kay Lousberg):
`spellbook_open.gltf` (Page Puff book). No KayKit Forest piece is used in this
piece. `godot/ASSET_CREDITS.md` has a new Zone Puffs (piece 460) section with
authors, licence links, source paths, edits and every number above;
`docs/licence-audit.md` has the matching 19 December 2026 piece 460 update.

Allowlist `godot/tools/qa/windows/pack_allowlist.txt`: 2,228 -> 2,240 lines
(+12: six `.ctex` paths and six `.png.import` paths), still unique and sorted.
No post-460 executable exists; `check_pack.ps1` was not run against one.

## Part C — guard

`tools/qa/qa_454_zone_puffs.gd` (same single suite line `zone_puffs` before
`guard_fixture`; suite entries stay 91) now covers all seven zones and 20
Puffs. It adds the three zone entries with exact content positions and fact
clips, and a Words-only check that `page_puff_friend` is Words `Friend1` and
the `PagePuffStory` stand is built. The beat table is still true to
`character_beat.gd`: Grove `Friend3` / `grove-bramble-nap` /
`story-grove-bramble-nap`, Peaks `Friend0` / `peaks-warm-inside` /
`story-peaks-warm-inside`. No existing check was removed or weakened, and no
threshold or budget changed (`TRIS` 1,800-3,200, width 0.9-1.3, height
0.85-1.35, min y -0.06..0.02, atlas 128). The single-mesh batcher settlement
(`static_batch_nodes`, `island_hours_smoke.gd` 773-777) is untouched and the
probe still asserts it per friend.

- New GLBs: **487 checks, 0 failures, exit 0** in 33 s
  (`godot/build/qa/460-work/probe_new/qa_454_zone_puffs.log`).
- Old GLBs from `460-work/old/` swapped in, reimported: **exit 1, 421 checks,
  30 failures, 30 `ERROR: FAIL:` lines** in 34 s
  (`460-work/probe_old/qa_454_zone_puffs.log`). The new zones fail with names
  in the line, e.g. `ERROR: FAIL: meadow GLB has 2 nodes: 1 Friend roots and 1
  Body meshes (16)`, `ERROR: FAIL: words GLB has 6 nodes: 3 Friend roots and 3
  Body meshes (48)`, `ERROR: FAIL: hollow Friend0 ...`. Grove, Cove, Falls and
  Peaks still pass in the same run on the new GLBs. New GLBs restored after
  the test (hashes above) and reimported.

## Fixed stand before/after (windowed)

Capture `tools/qa/qa_454_views.gd` (evidence only, not in the suite; updated
for all seven zones): windowed D3D12 `api=12_0`, AMD Radeon Graphics,
1280x720, HUD hidden, third person, forward_plus, 1.4 s settle, 12 warm
frames, the chase camera stepped with fixed 1/60 s delta until settled and the
explorer body frozen during the read. Stand = friend x + 0.35, z + 3.0; the
ground height is terrain-layer only. Cache state: warm in-memory pipeline
state after the zone opened and 12 warm frames; no cold-cache, cache-cleared
or timed frame measurement. Logs: `460-work/before/qa_454_views.log` (old GLBs)
and `460-work/after/qa_454_views.log` (new GLBs); 20 stills each.

| Zone | Stand (x, z) | Look-at (x, z) | Camera before / after | State | Draws | Primitives | Objects |
|------|--------------|----------------|-----------------------|---|------:|-----------:|--------:|
| Meadow | (21.35, 9.00) | (21.00, 6.00) | (22.6093, 3.1835, 12.4587) / identical | before | 487 | 706,054 | 559 |
| Meadow | | | | after | 472 | 704,742 | 544 |
| Words | (-37.65, -17.00) | (-38.00, -20.00) | (-36.4158, 3.7340, -13.7559) / identical | before | 106 | 705,612 | 122 |
| Words | | | | after | 91 | 705,028 | 107 |
| Hollow | (-14.65, -1.00) | (-15.00, -4.00) | (-13.4212, 3.8957, 2.1976) / (-13.4214, 3.8979, 2.1957) | before | 140 | 221,441 | 144 |
| Hollow | | | | after | 126 | 220,383 | 130 |

- Difference: Meadow -15 draws, -1,312 primitives, -15 objects; Words -15,
  -584, -15; Hollow -14, -1,058, -14. Whole-frame totals are not stable run
  to run: in the archived pair the unchanged zones moved by up to ~2 draws /
  ~1,200 primitives / ~4 objects, and in piece 461's audit pairs by 0-1 draw /
  0-+12 primitives / 0-+1 objects (zone state variation). In that audit's
  pairs Hollow after measured 125 draws / 220,383 primitives / 129 objects
  (126 / 220,383 / 130 in this record), which makes the Hollow delta -15
  draws / -1,058 primitives / -15 objects there. Whole-frame numbers include
  every other prop in view, so the difference is what the rebuilt Puffs in
  that zone contribute, not the Puff alone.
- The camera is not bit-identical between repeated runs with the same GLBs:
  piece 461's audit saw 0.8-8.9 mm of drift across all zones. The "identical"
  entries for Meadow and Words hold only for this logged pair (to the logged 4
  decimals). In the logged pair Hollow's camera differs by 0.0002 m in x,
  0.0022 m in y and 0.0019 m in z (2.9 mm), which is inside that run-to-run
  drift; the stand, look-at, FOV (70) and window are the same.

## Close-up stills

`tools/qa/qa_460_closeups.gd` (evidence only): windowed D3D12 `api=12_0`,
AMD Radeon Graphics, 1280x720, HUD hidden, first person, forward_plus, 12
warm frames, stand 2.15 m in front of each Puff (+0.22 m x), aim at
`friend.position + (0, 0.66, 0)`. Six PNGs in
`godot/build/qa/460-work/closeups/`:
`closeup-meadow-Friend1.png`, `closeup-words-Friend0.png`,
`closeup-words-Friend1.png`, `closeup-words-Friend2.png`,
`closeup-hollow-Friend0.png`, `closeup-hollow-Friend1.png`. Log:
`closeups/qa_460_closeups.log`.

## Suite

Full Windows suite via `godot/tools/qa/windows/qa.ps1 -Out godot/build/qa/460`
on the committed tree at `36adccbf1c00d276132cb2ff54b3845bae62b4f8` (`460b`):

```
suite run 2026-12-19 20:30:47 UTC
commit=36adccbf1c00d276132cb2ff54b3845bae62b4f8
tree=clean
entries=91
pass-lines=4411
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Entries stay 91: `zone_puffs` was extended in place; `qa_460_closeups.gd` is
  evidence only and is not in the suite. Pass lines 4,259 -> 4,411 (+152 = the
  extra checks of the seven-zone probe, 487 vs 335).
- `zone_puffs.log`: 487 PASS, 0 FAIL, 25 s. `flicker.log`: 19 checks, 0
  failures, 22 s. `settings_pad_touch.log`: 21 checks, 0 failures, 9 s.
  `character_beats`, `island_hours`, `child_model` and `hero_tools` pass.
  `guard_fixture.log` failed loud as designed (exit 1, 2 failures), which the
  suite expects.
- Logs: `godot/build/qa/460/` (91 entry logs and `suite-summary.txt`), runner
  output copied to `godot/build/qa/460-work/suite.log`.
- The suite ran on `36adccb`; this record and its commit come after it, so
  HEAD moves one docs-only commit ahead of the suite commit.

## What is not proven

- No frame-time or GPU cost claim was made or measured; only draw-call,
  primitive and object counts at one fixed stand per changed zone on one GPU
  (AMD Radeon Graphics, D3D12, 1280x720). No other GPU, resolution, quality
  setting or cold-cache run was measured.
- No post-460 executable exists; the pack allowlist was not validated against
  an exported build.
- Voice lines, fact clips and any audio were not re-listened; the probe checks
  the clip ids and that the `.ogg` files ship.
- Idle turn, hop, zaps and the Bramble, Snow and Page beats were exercised
  only through the suite probes; no manual play-through was played.
- The six close-up stills were looked at by the author only; no human review
  was done. The rebuilt models were not checked in Blender preview renders
  this piece (only the engine close-ups).
- The fixed-stand whole-frame totals in the first capture session differed
  from the logged session (the camera is not deterministic between runs;
  piece 461's audit saw 0.8-8.9 mm of drift across all zones with the same
  GLBs); only the logged pair is recorded, and the per-zone deltas were the
  same in both.
- The camera is not bit-identical between repeated runs with the same GLBs
  (0.8-8.9 mm across all zones in piece 461's audit). The Hollow fixed-stand
  2.9 mm before/after difference is inside that run-to-run drift.

## Handoff

- All 20 zone Puffs are one-mesh atlas models; Meadow, Words and Hollow are
  done in this piece. `puffs_454_lib.py` is shared by all seven zone builder
  scripts.
- Open: no post-460 EXE pack validation; the exact Hollow fixed-stand camera
  still drifts by 2.9 mm between runs (scene settle).
- Evidence: `godot/build/qa/460/` (suite logs and summary) and
  `godot/build/qa/460-work/` (old/new GLBs, builder logs, atlas sources,
  probe_new, probe_old, before/after capture logs and 20 stills each,
  closeups/ six PNGs, import logs, record draft).
