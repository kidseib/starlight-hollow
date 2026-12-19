# Piece 461 — independent audit of piece 460 (last six zone Puffs, guard for all 20, five 456 corrections)

Date: 19 December 2026. Branch `godot-development`. Start commit and origin
`a83ec4f456047724de42d63c65419a672a0a01af` (`460c`); piece 460 is `36adccb`
(`460b`, code, assets, docs) plus `a83ec4f` (`460c`, record only). The working
tree was clean at the start. This audit made no change to game code, assets,
scenes, probes, suite entries or thresholds. All commands ran in a detached
worktree at `a83ec4f` under `.worktrees/461-audit`; the main tree was only read
(and received copies of the evidence under the gitignored `godot/build/qa/`).
Evidence: `godot/build/qa/461/` (own full suite) and
`godot/build/qa/461-audit/` (own GLB parse, old GLBs from `84f4e07`, own
`qa_454_views.gd` runs `new1`, `new2`, `old1`, own old-GLB probe `old_probe`,
runner logs). The worktree was removed after the docs commit.

## 1. Own full suite

`qa.ps1 -Out build/qa/461` from the fresh detached worktree at `a83ec4f`
(own folder `godot/build/qa/461/`, copied back to the main tree):

```
suite run 2026-12-19 21:02:49 UTC
commit=a83ec4f456047724de42d63c65419a672a0a01af
tree=dirty
entries=91
pass-lines=4411
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- `entries=91`, `pass-lines=4411`, `fail-lines=0`, `exit=0` reproduce the
  record's numbers on `36adccb` (the archived `godot/build/qa/460/suite-summary.txt`
  also reads `tree=clean`, `entries=91`, `pass-lines=4411`, `fail-lines=0`,
  `exit=0`; its 91 logs have 4,411 `PASS` lines and `zone_puffs.log` has 487).
- `tree=dirty` is the known fresh-worktree import effect (same as the piece 459
  audit): Godot's first `--import` rewrote 1,019 existing `.import` files with
  line-ending-only changes. `git diff --numstat` was empty (0 lines added or
  deleted for every file), `git status` listed only those `.import` files, and
  after `git add -u` the worktree was clean at `a83ec4f` (0 entries). No tracked
  content changed. The record's `tree=clean` was measured in the already
  imported main tree and cannot be reproduced in a fresh worktree; nothing in
  the commit changes that.
- Per-entry logs in `godot/build/qa/461/`: `zone_puffs.log` 487 `PASS`, 0
  `FAIL`, `QA qa_454_zone_puffs: 487 check(s), 0 failure(s), 25 s`;
  `flicker.log` 19 checks, 0 failures; `settings_pad_touch.log` 21 checks, 0
  failures; `character_beats`, `island_hours`, `child_model`, `hero_tools` pass;
  `guard_fixture` failed loud as designed (exit 1, 2 failures, `ERROR: FAIL:
  the probe reached its own end`).

## 2. Part A — the five 456 audit corrections

1. `docs/qa/456-zone-puffs-2.md` lines 25–27 and 131 now read four zones
   (Grove, Cove, Falls, Peaks) and 14 Puffs in both places. Proven by reading
   the file at `36adccb`; the word "six" no longer appears in either place (it
   remains only inside the quoted 459 audit appendix, item 1, which says "not
   six zones"). Original table numbers are unchanged (`git diff 84f4e07 36adccb`
   touches only those three text areas).
2. Lines 84–87 now read the Page Puff story is Words-only and tied to Words
   `Friend1`, Peaks Dream Puff has no Page beat, and `character_beats` covers
   the Words Page Puff story and the Peaks Snow beat. Code confirms:
   `island_runtime.gd:3983` `_add_page_story()` returns unless `id == "words"`,
   line 3985 ties it to `Friend1`; `character_beats_smoke.gd` tests the Words
   `PagePuffStory` and the Peaks `CharacterBeat`.
3. Lines 69–77 now list the old-model breakdown. Verified against the archived
   459 dump (`godot/build/qa/459/audit/dump_old.log` lines 122–124): 15 old
   meshes sum to 2,260 triangles; 6 runtime primitives (five 288-tri orbs and
   one 8-tri prism) sum to 1,448; 10 `StaticBatch0..9` nodes (600, 352, 432,
   280, 96, 40, 280, 288, 584, 576) sum to 3,528; 1 `ContactShadow`. That is
   32 mesh nodes, 31 non-shadow surfaces, 7,236 triangles, and 18 materials
   (15 old + 3 primitive). My own parse of the old GLBs from `84f4e07` gives
   2,260 triangles per old Puff. I did not re-run the old runtime dump myself;
   the component split is checked against the archived 459 dump, and the
   totals reproduce in my old-GLB capture (section 6: `mesh_nodes=32 tris=7236
   surfaces=31 materials=18 textured=0`).
4. `godot/ASSET_CREDITS.md` lines 371–372 now read 6,131 B
   (`build_falls_puffs_456.py`) and 5,408 B (`build_peaks_puffs_456.py`).
   Measured `git cat-file -s` of both blobs: 6,131 and 5,408. Worktree files
   (CRLF): 6,240 and 5,501 B. Matches.
5. `check_pack.ps1`: at `84f4e07` the header already read 2,228 (it did not
   need the 459 count correction again); at `36adccb` it reads 2,240. The
   count sits on **line 5**, not line 6 (line 6 is the continuation "zone Puff
   atlases ..."); the 459 audit used the same off-by-one line number.

`docs/licence-audit.md` has the 19 December 2026 piece 460 update naming the
same packs, pieces, licence and builder sizes, and the corrected 456 sizes.
Matches.

## 3. The six new Puffs (own GLB parse)

Parsed with `godot/build/qa/461-audit/glb_audit.py` (GLB JSON + BIN chunks,
accessor POSITION values read from the buffer). Every number matches the
record table:

| Zone   | Friend  | Puff        | Tris  | Verts | W x H x D (m)         | Min y | Material          | Atlas bytes |
|--------|---------|-------------|-------|-------|-----------------------|-------|-------------------|-------------|
| Meadow | Friend1 | BumblePuff  | 2,396 | 1,285 | 1.030 x 1.210 x 0.970 | 0.000 | BumblePuff atlas  | 1,407       |
| Words  | Friend0 | SongPuff    | 3,124 | 1,750 | 1.031 x 1.282 x 0.931 | 0.000 | SongPuff atlas    | 1,369       |
| Words  | Friend1 | PagePuff    | 2,434 | 1,559 | 1.030 x 1.305 x 0.931 | 0.000 | PagePuff atlas    | 1,364       |
| Words  | Friend2 | CommaPuff   | 3,136 | 1,853 | 1.030 x 1.288 x 0.953 | 0.000 | CommaPuff atlas   | 1,373       |
| Hollow | Friend0 | LanternMoth | 2,650 | 1,445 | 1.131 x 1.249 x 0.976 | 0.000 | LanternMoth atlas | 1,416       |
| Hollow | Friend1 | DewdropPuff | 2,778 | 1,647 | 1.030 x 1.290 x 0.967 | 0.000 | DewdropPuff atlas | 1,370       |

- All six are inside 1,800–3,200 triangles (2,396–3,136), 1.030–1.131 m wide,
  1.210–1.305 m tall, origin at the feet (measured min y 0.000000), one mesh,
  one primitive, one material `<Name> atlas` with `baseColorTexture`, one
  embedded 128x128 PNG, 0 animations. GLB counts: meadow 2 nodes (1 root +
  1 `Body`), 1 mesh / 1 material / 1 image / 1 texture; words 6 nodes (3 + 3),
  3 / 3 / 3 / 3; hollow 4 nodes (2 + 2), 2 / 2 / 2 / 2. The JSON node order
  puts each `Body` before its `FriendN` root; every root has one `Body` child
  and no mesh of its own.
- Embedded PNGs are byte-identical to the committed atlases (same SHA-256 and
  byte size for all six). Each atlas is 128x128 RGBA, alpha 255 everywhere,
  16 colour cells.
- Atlas colour cells (sampled at cell centres; Blender rows are bottom-up in
  the PNG): body hues are Bumble h33–43 (golden yellow), Song h23–29 (amber),
  Page h36–42 (cream), Comma h28–31 (warm brown), Lantern Moth h29–34 (warm
  amber), Dewdrop h168–174 (teal-mint); every atlas also has the teal cell
  (h170), cream cell (h46, low saturation) and gold / gold_hi cells (h36/39)
  and the white belly. The species hue plus teal/cream/gold trim holds. (The
  saved PNG values are darker than the builder hex constants, the same shared
  palette behaviour as the 454/456 atlases; no hex value is claimed in the
  record.)
- Files: `meadow-friends.glb` 58,352 B SHA-256 `a15269aa...76b99fe0`;
  `words-friends.glb` 225,176 B `44953e18...8ac41795`; `hollow-friends.glb`
  136,884 B `f163ffc9...d3d23c4` (full hashes match the record).
- Old GLBs from `84f4e07`: 66,552 B `4317cdb1...6c0c6d73`, 166,432 B
  `fa89863b...9cf039f58793`, 116,368 B `94614a50...bad5da287858`; 16 / 48 / 32
  nodes, 15 / 45 / 30 meshes and materials, 0 images, 0 animations, 2,260
  triangles per old Puff. All match the record and the archived
  `460-work/old/` files byte for byte.

### Pack sources and credits

- All six source files exist in the approved packs on this computer:
  `quaternius-stylized-nature-megakit/glTF/{Petal_2,Mushroom_Common,Clover_2,Petal_1,Plant_1_Big}.gltf`
  and `kaykit-character-pack-adventurers/KayKit_Adventurers_2.0_FREE/Assets/gltf/spellbook_open.gltf`.
- Licence files confirm CC0 1.0: Quaternius `License_Standard.txt` ("CC0 1.0
  Universal (CC0 1.0) Public Domain Dedication", "Models by @Quaternius",
  standard FREE tier 68/116); KayKit `License.txt` ("Creative Commons Zero,
  CC0", Kay Lousberg, creation date 22/10/2025). `PACKS-439.txt` records both
  downloads, authors, sources and licence.
- Builder sources match the credits: `Petal_2.gltf` (two calls), `Petal_1.gltf`
  (four calls), `Mushroom_Common.gltf` decimate 0.9, `Clover_2.gltf` two calls
  decimate 0.66, `Plant_1_Big.gltf`, `spellbook_open.gltf`. No KayKit Forest
  piece is referenced. `godot/ASSET_CREDITS.md` has the Zone Puffs (piece 460)
  section with the pack, author, licence links, source paths, edits and every
  model number.
- One wrong number there: `godot/ASSET_CREDITS.md:445` says
  `tools/build_hollow_puffs_460.py` (5,189 B). The committed blob and the
  worktree file are **5,416 B**. Meadow 2,267 B and Words 6,076 B are right.
  The same 5,189 B appears in the record line 55.

## 4. Unchanged IDs, positions, colliders, clips, beats

- `git diff --name-only 84f4e07 a83ec4f` lists only: `docs/licence-audit.md`,
  `docs/qa/456-zone-puffs-2.md`, `docs/qa/460-zone-puffs-3.md`,
  `godot/ASSET_CREDITS.md`, the three friend GLBs, six atlas PNGs + six
  `.import`, three 460 builders, `puffs_454_lib.py`, `qa_454_views.gd`,
  `qa_454_zone_puffs.gd`, `qa_460_closeups.gd` (+ `.uid`), `check_pack.ps1`,
  `pack_allowlist.txt`. No `content.json`, `island_runtime.gd`,
  `character_beat.gd`, `static_geometry_batch.gd`, zone layout, pickup, voice,
  player, tool, Mossy, budget or test file is touched.
- `puffs_454_lib.py` changes only the root name `"Friend%d" % index` to
  `spec["id"]`. All Grove/Cove/Falls/Peaks specs already use `Friend0..N` in
  order (checked in their builders), so their output roots are unchanged.
- `content.json` (in `godot/world/adventure/`) rows equal the probe table:
  Meadow `Friend1` at `[21, -0.6268681149598287, 6]` clip
  `creature-intro-d1fe1d55`; Words `Friend0/1/2` at `[-38, -0.58586..., -20]`,
  `[24, 0.09504..., 26]`, `[6, 0.21959..., -20]` clips
  `64c0c53f` / `17c5f3c7` / `1c3e2802`; Hollow `Friend0/1` at
  `[-15, -0.53121..., -4]`, `[16, -1.21168..., 13]` clips `228580c0` /
  `23a70c56`. All match the record and the probe.
- Idle turn and hop code (`island_runtime.gd` lines 791–792, `friend_hops`,
  `time` bob) is in an untouched file. Colliders (ZapTarget layer 2 box
  2 x 1.7 x 2 at y 0.7; keep-out layer 1 cylinder r 0.78 h 1.5 at y 0.75) are
  asserted per friend by the probe and passed in my suite run.
- Beats: Grove `Friend3` / `grove-bramble-nap` / `story-grove-bramble-nap`;
  Peaks `Friend0` / `peaks-warm-inside` / `story-peaks-warm-inside`; Words Page
  Puff tied to `Friend1` (`page_puff_friend`, `page_story` built). Asserted by
  the probe and the suite's `character_beats` test; both passed in my run.
- Not done by me: a manual play-through of the idle turn, hop, zaps or the
  three beats; these were checked through the probe/suite only, as the record
  itself says.

## 5. Guard — coverage and fail-loud

- `run_suite.sh` is unchanged between `84f4e07` and `a83ec4f` (0-line diff);
  line 103 is the single `zone_puffs` entry before line 105 `guard_fixture`;
  entries stay 91 in my full suite.
- Diff of `qa_454_zone_puffs.gd` adds the Meadow, Words and Hollow `EXPECTED`
  entries and the three zones to `ZONES`, a Words-only Page Puff check, and
  header text. No existing check, threshold or spec row is removed or changed:
  `TRIS` 1,800–3,200, width 0.9–1.3, height 0.85–1.35, min y -0.06..0.02,
  atlas 128, Grove/Cove/Falls/Peaks entries identical. The probe covers all
  20 Puffs (1+4+3+4+3+3+2) and asserts node/mesh/material/image/animation
  counts, `Body` child, one surface, material name, `baseColorTexture`, tris,
  size, min y, atlas 128, runtime position/clip, Body surface and texture,
  extra-mesh count, `static_batch_nodes`, both colliders, the beats and the
  Words Page Puff tie.
- New GLBs (suite run): 487 checks, 0 failures, 25 s.
- Old GLBs swapped in (my own run, old files from `84f4e07`, byte-identical to
  `460-work/old/`, reimported by `qa.ps1`): **exit 1, 421 checks, 30 failures,
  30 `ERROR: FAIL:` lines, 391 `PASS` lines** in 35 s, logged in
  `godot/build/qa/461-audit/old_probe/qa_454_zone_puffs.log`. Failures by zone:
  meadow 6, words 14, hollow 10; none in Grove, Cove, Falls or Peaks (96 / 92 /
  71 / 75 `PASS` lines). Failure lines carry zone and friend names, e.g.
  `meadow GLB has 2 nodes: 1 Friend roots and 1 Body meshes (16)`,
  `meadow Friend1 has only the runtime blob shadow beside Body, no old
  primitives (342 extra meshes)`, `words GLB has 6 nodes: 3 Friend roots and 3
  Body meshes (48)`. New GLBs restored by `git checkout` and hashes checked
  back to the three new values; worktree clean.

This reproduces the record's "487 checks / 0 failures" and "exit 1, 421 checks,
30 failures, 30 `ERROR: FAIL:` lines".

## 6. Fixed-stand capture — own repeat runs

Own windowed runs of `tools/qa/qa_454_views.gd` through `qa.ps1 -Scenario`
(same GPU/API reported by the log: AMD Radeon Graphics, D3D12 `12_0`,
1280x720, 12 warm frames, `warm=12`): `new1` and `new2` on the committed new
GLBs, `old1` with the old `84f4e07` GLBs swapped in. Twenty stills each.

Fixed-stand totals (draws / primitives / objects):

| Zone | 460 before (archived) | own old1 | 460 after (archived) | own new1 | own new2 |
|------|----------------------|----------|----------------------|----------|----------|
| Meadow | 487 / 706,054 / 559 | 487 / 706,054 / 559 | 472 / 704,742 / 544 | 472 / 704,742 / 544 | 472 / 704,742 / 544 |
| Words  | 106 / 705,612 / 122 | 106 / 705,612 / 122 | 91 / 705,028 / 107 | 91 / 705,028 / 107 | 91 / 705,028 / 107 |
| Hollow | 140 / 221,441 / 144 | 140 / 221,441 / 144 | 126 / 220,383 / 130 | 125 / 220,383 / 129 | 125 / 220,383 / 129 |
| Grove  | 486 / 801,242 / 599 | 488 / 802,394 / 603 | 488 / 802,394 / 603 | 488 / 802,406 / 604 | 488 / 802,394 / 603 |
| Cove   | 139 / 709,602 / 151 | 139 / 709,602 / 151 | 139 / 709,602 / 151 | 139 / 709,602 / 151 | 139 / 709,602 / 151 |
| Falls  | 427 / 770,244 / 479 | 427 / 770,244 / 479 | 426 / 769,956 / 478 | 426 / 769,956 / 478 | 426 / 769,956 / 478 |
| Peaks  | 331 / 776,410 / 395 | 331 / 776,410 / 395 | 331 / 776,410 / 395 | 331 / 776,410 / 395 | 331 / 776,410 / 395 |

- Meadow and Words before/after reproduce the record to the count. Hollow
  before reproduces; Hollow after came out 1 draw and 1 object lower than the
  record in both my runs (125 / 220,383 / 129 vs 126 / 220,383 / 130), so my
  Hollow delta is -15 draws / -1,058 primitives / -15 objects vs the record's
  -14 / -1,058 / -14. The rebuilt Puffs' contribution is clear and consistent
  (meadow and words -15 draws / -15 objects; hollow -14 or -15 draws); the
  whole-frame counts are not deterministic at the ±1 draw / ±1 object / ±12
  primitive level. The record's "unchanged zones moved by 0-2 draws, -288 to
  +1,152 primitives and -1 to +4 objects" was one sample: my old1 Grove frame
  equals the archived after numbers (488 / 802,394 / 603), so the +1,152
  primitive move in the record came from an outlying before capture, and my
  old-vs-new spread on the unchanged zones is 0–1 draw, 0–+12 primitives and
  0–+1 objects. The record's caveat that whole-frame numbers include other
  props is right.
- Old-model live read reproduces: `mesh_nodes=32 tris=7236 surfaces=31
  materials=18 textured=0` for each old Meadow/Words/Hollow friend; new model
  read is `mesh_nodes=2`, one surface/material/texture, tris equal to the GLB
  count.

### Camera drift (trying to break the 2.9 mm note)

The record says the camera is identical in Meadow and Words to 4 decimals
between the logged before and after, and differs in Hollow by 2.9 mm. Those
numbers are the log differences (Hollow before (-13.4212, 3.8957, 2.1976) vs
after (-13.4214, 3.8979, 2.1957) = 0.0029 m). But the camera is not stable
between runs with the same GLBs:

- Hollow Friend0 camera: logged before (-13.4212, 3.8957, 2.1976); logged
  after and my `new1`/`new2` (-13.4214, 3.8979, 2.1957); my `old1`
  (-13.4216, 3.9001, 2.1937). `old1` vs the logged before differs by 7.3 mm;
  vs the logged after by 2.9 mm.
- Meadow Friend1: logged before/after (22.6093, 3.1835, 12.4587); my `old1`
  (22.6092, 3.1842, 12.4583) — 0.8 mm off with the same old GLBs.
- Words Friend0: logged after (-36.4158, 3.7340, -13.7559); my `new1`
  (-36.4164, 3.7408, -13.7616) — 8.9 mm off with the same new GLBs; my `new2`
  matched the logged after exactly.
- Grove Friend0: logged after (-14.4265, 4.4186, 34.1520); `new1`
  (-14.4259, 4.4127, 34.1572) — 7.9 mm; `new2` (-14.4263, 4.4167, 34.1537)
  — 2.6 mm.

So the 2.9 mm Hollow difference is inside the general run-to-run camera drift
(0.8–8.9 mm seen here with identical GLBs), and the Meadow/Words identity holds
only for the logged pair, not repeatably. The record's own sentence "the exact
Hollow fixed-stand camera still drifts by 2.9 mm between runs (scene settle)"
is the right description; its before/after framing and "identical" claim
overstate determinism. The stand, look-at, FOV and window are unchanged and
the draw deltas are unaffected.

## 7. What else was checked only as archived evidence

- The six close-up stills and their log in `460-work/closeups/` exist (six
  PNGs, log present); I did not view them or re-shoot them.
- The archived 460 before/after stills exist (20 PNGs each); I did not compare
  their pixels.
- No post-460 EXE exists in `godot/build/`; I did not run `check_pack.ps1`
  against one. The allowlist is structurally valid: 2,240 unique sorted lines,
  12 additions (six `.ctex` and six `.png.import`), and the six `.ctex` names
  equal the fresh-import `.ctex` names in my worktree.
- Voice clips were not re-listened; the probe checks clip ids and shipped
  `.ogg` files.

## 8. Proven, not proven, false

Proven by my own runs and reads:

- Full suite on clean start at `a83ec4f`: 91 entries, 4,411 pass lines, 0 fail
  lines, exit 0, `SUITE PASSED` (printed `tree=dirty` from fresh-worktree
  `.import` line-ending rewrites; content diff 0 lines; clean after `git add -u`).
- All six new GLBs' tris, verts, bounds, min y, node/mesh/material/image/
  animation counts, material names, `baseColorTexture`, embedded 128x128 PNG
  byte-identity with the committed atlases, byte sizes and SHA-256.
- Old GLB byte sizes, hashes and counts; builder sizes for the 456 builders
  (6,131 / 5,408 blob; 6,240 / 5,501 CRLF) and for meadow/words 460 builders
  (2,267 / 6,076).
- Pack source files exist, licence files confirm CC0 1.0, builder pack usage
  matches credits; atlas hues and teal/cream/gold cells hold.
- No code outside the listed files changed; `content.json`,
  `island_runtime.gd`, `character_beat.gd` untouched; probe thresholds
  unchanged; suite list unchanged; allowlist 2,240 unique sorted with the 12
  new rows matching imported `.ctex` names.
- Probe on new GLBs 487/0; on old GLBs exit 1, 421 checks, 30 failures, 30
  `ERROR: FAIL:` lines with zone/friend names, other zones passing.
- Fixed-stand totals reproduce for Meadow and Words, Hollow before exact,
  Hollow after -1 draw/-1 object from the record; old-model live read exact.
- Camera drifts 0.8–8.9 mm between repeated runs with identical GLBs, so the
  2.9 mm Hollow difference is run noise.

Claimed only / not proven by me:

- 460's own `tree=clean` summary (archived file shows it; I could not reproduce
  a clean printed tree in a fresh worktree).
- The 2,260 / 1,448 / 3,528 triangle split (re-derived from the archived 459
  dump, not from my own old-runtime dump; totals reproduce in my old capture).
- The archived before/after/close-up still pixels, audio, manual play of idle
  turn/hop/beats, and any post-456/460 EXE pack validation.

False or inaccurate in the docs:

1. `godot/ASSET_CREDITS.md:445` and `docs/qa/460-zone-puffs-3.md:55`:
   `tools/build_hollow_puffs_460.py` is listed as 5,189 B; it is **5,416 B**
   (blob and worktree).
2. `docs/qa/460-zone-puffs-3.md:158–161`, `222–223`, `229–230`: the camera
   before/after claim. The 2.9 mm Hollow difference is real in the logged pair
   but is run-to-run noise; the camera is not deterministic between runs with
   identical GLBs (0.8–8.9 mm seen), and Meadow/Words were not identical in my
   repeat runs.
3. `docs/qa/460-zone-puffs-3.md:152–157`: the unchanged-zone spread
   "0-2 draws, -288 to +1,152 primitives, -1 to +4 objects" is a single
   before/after sample and did not reproduce; my old capture Grove frame
   matched the archived after numbers (488 / 802,394 / 603), and Hollow after
   is 125 / 220,383 / 129 in both my runs (delta -15 / -1,058 / -15, not -14).
4. `docs/qa/460-zone-puffs-3.md:228`: "shared by all five zone builders" —
   seven builder scripts import `puffs_454_lib.py`
   (`build_grove_puffs_454.py`, `build_cove_puffs_454.py`,
   `build_falls_puffs_456.py`, `build_peaks_puffs_456.py`,
   `build_meadow_puffs_460.py`, `build_words_puffs_460.py`,
   `build_hollow_puffs_460.py`).
5. Minor: `docs/qa/460-zone-puffs-3.md:28` says `check_pack.ps1` line 6 was
   already 2,228; the count is on line 5 (line 6 continues the sentence).
6. Cosmetic: the fixed-stand table header at
   `docs/qa/460-zone-puffs-3.md:143` has an unlabeled column between "Camera"
   and "Draws"; the rows put `before`/`after` in it.

## 9. Corrections

1. `godot/ASSET_CREDITS.md` line 445 and `docs/qa/460-zone-puffs-3.md` line 55:
   change `5,189 B` to `5,416 B` for `godot/tools/build_hollow_puffs_460.py`.
2. `docs/qa/460-zone-puffs-3.md` lines 158–161, 222–223 and 229–230: state that
   the camera is not bit-identical between repeated runs with the same GLBs
   (0.8–8.9 mm seen across all zones in this audit); the 2.9 mm Hollow
   before/after difference is inside that run-to-run drift, and the
   Meadow/Words "identical" line holds only for the logged pair.
3. `docs/qa/460-zone-puffs-3.md` lines 152–157: replace the single-sample
   unchanged-zone spread with the note that whole-frame totals vary run to run
   by up to ~2 draws / ~1,200 primitives / ~4 objects in the archived pair and
   by 0–1 draw / 0–+12 primitives / 0–+1 objects in this audit's pairs; Hollow
   after measured 125 / 220,383 / 129 here (126 / 220,383 / 130 in the record),
   making the Hollow delta -15 draws / -1,058 primitives / -15 objects here.
4. `docs/qa/460-zone-puffs-3.md` line 228: "all five zone builders" -> "all
   seven zone builder scripts" (or "all zone builder scripts").
5. `docs/qa/460-zone-puffs-3.md` line 28: "line 6" -> "line 5" for the
   `check_pack.ps1` header count.
6. Optional cosmetic: label the blank column at line 143 (or drop the blank
   cell from the header).

No functional defect was found in the GLBs, atlases, builders, probe, guard,
allowlist, credits coverage or code isolation.

## 10. Verdict

**PASS WITH CORRECTIONS.** No functional defect. The six models, embedded
atlases, old/new hashes, 456 corrections (values), pack sources and licences,
unchanged content/beats, seven-zone 20-Puff guard (487/0 new, 421 checks /
30 failures / exit 1 old), allowlist and the 91-entry / 4,411-pass / 0-fail
suite reproduce. The corrections are one wrong builder byte size in two files,
one wrong builder count, one off-by-one line number, and the fixed-stand
camera/variance wording, which overstates determinism.
