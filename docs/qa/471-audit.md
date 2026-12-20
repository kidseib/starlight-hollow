# Piece 471 — independent audit of piece 470 (the Paper Boat find rebuild)

Branch `godot-development`. Start HEAD = origin = `9007482` (tree clean;
`git pull --ff-only` said already up to date). Piece 470 is two commits:
`ba25e7808b930efc678b9917996fc0a37bcc0491` (code, GLB, credits, probe,
runtime) and `9007482` (docs on top). All numbers below were measured by this
audit on the files and by its own runs; nothing was taken from the 470 record
or from chat. Evidence: `godot/build/qa/471/` (`focused/`, `after/`,
`oldprobes/`, own full suite), `godot/build/qa/471-work/` (`glb_measure.py`,
`rebuild/`, `stills/`, `test_owner.gd`). A detached worktree
`.worktrees/471-old` at `cbce5eb` was used for the old-tree probe runs and
removed afterwards. No export was made. No game code, asset, test or pin was
changed by this audit.

## Verdict

**PASS WITH CORRECTIONS.** The GLB is real and reproduces byte for byte from
its builder; the two roots are the same geometry with different materials and
there is no light node; the runtime diff is one hunk in the `"boat"` branch and
leaves ids, save keys, positions, spin, the 1.85 m pickup, respawn and the
Words second-run gate unchanged; `player/paper_sail.gd` is untouched; every
focused check passes or fails exactly as it does on `cbce5eb`; the clean-tree
suite is green. Four statements in the 470 record are inaccurate (one wrong
comparison, two rounded/wrong bounds cells, one overstated still
description) and are fixed here. One new Godot warning appears in every zone
build (an owner inconsistency on the detached boat root); it is not a
functional defect and the game code was not changed (see §3.4).

## 1. Diff `1931a17..ba25e78` and `9007482`

- `git diff --stat 1931a17..ba25e78` = **13 files, +931 / −21**. That range
  contains piece 469's commit `cbce5eb` before 470 starts: 2 of the 13 files
  belong to piece 469 and not to 470 — `docs/qa/466-tally-wheel.md` (+7/−5)
  and `docs/qa/469-audit.md` (+298/−0).
- The real 470 code commit `cbce5eb..ba25e78` = **11 files, +626 / −16**:
  `godot/ASSET_CREDITS.md` (+37/−4), `godot/assets/models/paper-boat.glb`
  (binary, 274,936 B), `godot/world/adventure/island_runtime.gd` (+14/−12),
  `godot/tools/build_paper_boat.py` (+274), `godot/tools/qa/qa_470_boat_views.gd`
  (+169), `godot/tools/qa/qa_470_boat_views.gd.uid` (+1), and five import/atlas
  files (below).
- `ba25e78..9007482` (docs) = **4 files, +278 / −0**: `CHANGELOG.md` (+1),
  `HANDOFF.md` (+2), `MISSION_STATE.md` (+2), `docs/qa/470-paper-boat.md`
  (+273).
- Files changed by 470 that the claim text does not name: the Godot import
  sidecars and extracted atlases `godot/assets/models/paper-boat.glb.import`,
  `paper-boat_PaperBoat.png` (+ `.png.import`), `paper-boat_MoonPaperBoat.png`
  (+ `.png.import`), and the evidence probe `godot/tools/qa/qa_470_boat_views.gd`
  (+ `.uid`). The 470 record itself describes the probe and the two atlas PNGs
  in §2.1 and §2.3; they are real and expected. No other file is touched.
- `godot/world/adventure/content.json`, `godot/player/paper_sail.gd` and every
  other game file have 0-byte diff across `1931a17..9007482`.

## 2. GLB measured independently (`471-work/glb_measure.py`)

Parsed header, JSON chunk and BIN chunk directly and re-read every POSITION
accessor from the binary data.

| | before (cbce5eb) | after (`paper-boat.glb`) |
|---|---|---|
| file | no GLB; 5 `MeshInstance3D` per find built in code | 274,936 bytes |
| SHA-256 | — | `e5caea44e26a2bd0c504a866855e91b6de7ad013534e439141ddc75e0959143d` |
| nodes | 5 mesh nodes per find (runtime log) | 4: `PaperBoat`→`Body` (mesh 0), `MoonPaperBoat`→`Body` (mesh 1) |
| meshes / primitives | 5 / 5 per find | 2 / 2 (each mesh has 1 primitive, mode 4 triangles) |
| materials | 3 per find (`shiny`, mast `#b3855a`, sail `#fff4de`) | 2: `PaperBoat atlas`, `MoonPaperBoat atlas` (both doubleSided, metallic 0, roughness 0.72, textures 0/1) |
| images | 0 | 2, each 128×128 PNG embedded: `PaperBoat` 1,401 B `20c5e073…a506535`, `MoonPaperBoat` 1,388 B `e4fe03ce…75eb373a0` |
| animations / skins / cameras / lights | 0 | 0 / 0 / 0 / 0 (`explicit extensionsUsed` absent; no `KHR_lights_punctual` anywhere; no light node) |
| triangles | 188 per find (3 boxes 12×3 + cylinder 144 + prism 8) | 1,618 per root, **3,236 total** |
| position vertices (GLB) | — | 4,062 per root, **8,124 total** |
| Blender source verts | — | 1,567 per boat (builder print; see rebuild below) |
| bounds (GLB Y-up) | union AABB at capture ≈ 0.720 × 0.745 × 0.729 (spin) | x −0.429602..0.429602, y −0.114608..0.587350, z −0.1935..0.1935 |
| bounds (Blender axes) | hull 0.72 × 0.12 × 0.30 | x 0.859 × y 0.387 × z 0.702 m (edges −0.4296..0.4296, −0.1935..0.1935, −0.1146..0.5874) |

- **Same shape, different materials:** mesh 0 and mesh 1 have byte-identical
  POSITION, NORMAL, TEXCOORD_0 and index buffers and identical accessor
  min/max; only the material index differs (0 vs 1). This confirms "two roots
  of the same shape".
- **No light node:** all 4 nodes carry no `extensions`; top-level `extensions`
  is absent; `paper-boat.glb.import` adds no physics/collision.
- **Rebuild:** a copy of `godot/tools/build_paper_boat.py` and
  `godot/tools/puffs_454_lib.py` in an empty temp tree under
  `471-work/rebuild/` was run with the project's Blender 4.5.3 (`-b`). It
  printed per boat `BOAT470 <name> tris=1618 verts=1567 bounds=[-0.430..0.430,
  -0.193..0.193, -0.115..0.587]`, and produced a GLB with the **same SHA-256**
  `e5caea44…59143d` and size 274,936. Builder: 11,487 bytes, SHA-256
  `70c8d51bf12cb84e760a0512c35edfeb4533132e17a0a2ec328f3866b94e306a` (matches
  the record and credits).
- **No CC0 pack base:** `build_paper_boat.py` imports only the pure helpers
  `palette, make_atlas, Mesh, bounds, finish_object, make_material,
  export_glb` from `puffs_454_lib.py`; the rebuild above worked with no pack
  path present in the temp tree.
- The two extracted sidecar PNGs beside the GLB are byte-identical to the
  embedded images (`paper-boat_PaperBoat.png` 1,401 B `20c5e073…a506535`,
  `paper-boat_MoonPaperBoat.png` 1,388 B `e4fe03ce…75eb373a0`).

## 3. Runtime code and pickup path

- `git diff cbce5eb..ba25e78 -- godot/world/adventure/island_runtime.gd` is
  one hunk in `_add_discovery`, `"boat"` branch (lines 4213–4229): the old 5
  primitive builders are replaced by `load("res://assets/models/paper-boat.glb")`,
  `instantiate()`, `find_child("MoonPaperBoat" if id == "hollow" else "PaperBoat")`,
  `scene.remove_child(model)`, `model.position = Vector3.ZERO`,
  `treasure.add_child(model)`, `scene.queue_free()`.
- `treasure` is still `Node3D` at `AdventureContent.vec(spec.at) + Vector3.UP *
  0.68` (line 4173) for all finds; the boat branch does not move it. Measured
  find positions: Words `(5.60, 0.80, 28.90)` (`0.12 + 0.68`), Hollow
  `(30.00, −0.66, 22.00)` (`−1.344 + 0.68 = −0.664`) — identical in the
  `cbce5eb` and `9007482` probe logs.
- Unchanged in the diff (re-read at `9007482`): `content.json` (ids, `at`,
  `color`, `trophy`, `reward`, `second_run`, `found`, `gate`), secrets
  registration, the second-run gate `if bool(spec.get("second_run", false)) and
  not checkpoint.stars.has(id): continue` (lines 349–350), spin `0.48 rad/s`
  and `HourRules.visible_at` (lines 877–881), pickup `< 1.85 m` with hide,
  `queue_free`, `secrets.erase`, `secret_specs.erase`, `discovery_found.emit`
  (lines 882–891). There is no prompt, collider, glyph target or light for this
  find before or after.
- `godot/player/paper_sail.gd`: 0-byte diff across `1931a17..9007482`; the
  second-run-only Words boat there is untouched.
- New resource loads: only the `load(...)` inside the `"boat"` branch. The
  instantiated wrapper `scene` keeps the unused sibling root and is freed with
  `queue_free()`; no other new `load`/`preload`/resource was added.
- Runtime reads (my rerun of `qa_470_boat_views.gd` on `9007482`,
  `471/after/qa_470_boat_views.log`): Words `meshes=1 surfaces=1 tris=1618
  materials=1 textured_surfaces=1 children=["PaperBoat"]`; Hollow the same with
  `children=["MoonPaperBoat"]`. Old tree (`470-work/before`, cbce5eb):
  `meshes=5 surfaces=5 tris=188 materials=0 textured_surfaces=0` (the old
  primitives use `material_override`), both finds.

### 3.4 Finding (not a record error, no game code changed)

Every zone build on the new tree prints one engine warning for each boat find:
`WARNING: Adding 'PaperBoat' as child to '@Node3D@…' will make owner
'paper-boat' inconsistent. Consider unsetting the owner beforehand.`
(from `island_runtime.gd:4226`), and the same for `MoonPaperBoat`. It is in
`470-work/after/qa_470_boat_views.log`, in the 470 suite logs (adventure,
arrival_view, art_style, flicker, hollow_chapter, island_hours, look_cuts_3,
quest, quest_campaign, reachability and others) and in my runs
(`471/focused/hollow_chapter_smoke.log:51`). Cause: the detached child keeps
`owner` = the instantiated scene root. `471-work/test_owner.gd` shows Godot
clears the owner to null after `scene.queue_free()` (no dangling owner; the
model stays in the tree and still draws), so this is log noise, not a
functional defect. If wanted later, the one-line fix is `model.owner = null`
before `treasure.add_child(model)`. This audit did not edit game code.

## 4. Focused checks (own tree `9007482`, old tree `cbce5eb`)

Run on the clean tree `9007482` into `godot/build/qa/471/focused/`; old-tree
runs in `godot/build/qa/471/oldprobes/` (detached worktree, same probe
scripts; `qa_second_run.gd` and `qa_find_line.gd` are identical in both
trees).

| check | this tree `9007482` | `cbce5eb` |
|---|---|---|
| `tests/island_hours_smoke.gd` (headless) | 290 PASS / 0 FAIL, exit 0 | not rerun |
| `tests/quest_smoke.gd` (headless) | 78 PASS / 0 FAIL, exit 0 | not rerun |
| `tests/hollow_chapter_smoke.gd` (headless) | 62 PASS / 0 FAIL, exit 0; `PASS: The Hollow chapter builds hollow-paper-boat`, `PASS: The player finds hollow-paper-boat at its authored spot` | not rerun |
| `qa_458_flicker.gd` | 63 checks, 0 failures, exit 0, 59 s | 63 checks, 0 failures, exit 0, 61 s |
| `qa_second_run.gd` | 25 checks, 1 failure, exit 1, 72 s | 25 checks, 1 failure, exit 1, 73 s |
| `qa_find_line.gd` | 28 checks, 3 failures, exit 1, 40 s | 28 checks, 3 failures, exit 1, 41 s |

- Failures on `9007482` and `cbce5eb` are identical in count and text.
  `qa_second_run`: only `ERROR: FAIL: the probe reached its own end (no script
  error aborted it)`; on both trees `SECOND_RUN zone=words
  find=words-paper-boat from_gap=4.1 walked=true walk_s=0.5 paid=true`.
  `qa_find_line`: the same three on both trees — `words: the find's clip
  reaches the voice channel`, `words: the find's caption reaches the HUD`,
  `the probe reached its own end`; on both trees `FIND zone=words
  busy=opening-lantern-words.ogg walked=true paid=true
  path=opening-lantern-words.ogg`. All are pre-existing on `cbce5eb`.
- No check was loosened, deleted or edited.

## 5. Full Windows suite

`qa.ps1 -Out build/qa/471` on the committed clean tree
`de9b56e874951f732d8122e7050ad5fc29c55f27` (this audit's record commit; the
follow-up docs commit after it only edits this file), log
`godot/build/qa/471-suite.log`, summary `godot/build/qa/471/suite-summary.txt`:

- suite run 2026-12-20 05:55:27 UTC
- `commit=de9b56e874951f732d8122e7050ad5fc29c55f27`
- `tree=clean`
- `entries=91` (91 `ok` lines, 0 `FAIL` lines)
- `pass-lines=4455` (baseline 4,455, unchanged)
- `fail-lines=0`
- `exit=0`
- `verdict=SUITE PASSED`
- only expected crash: `guard_fixture (expected loud crash: exit=1
  failures=2)`. Relevant entries: `hollow_chapter (0 failures)`,
  `island_hours (0 failures)`, `flicker (0 failures)`, `quest (0 failures)`,
  `quest_campaign (0 failures)`, `adventure (0 failures)`. The first log line
  is the environment probe "Unable to open Android 'build-tools' directory."
  (no export was made). The owner warning in §3.4 appears in the suite logs
  (12 suite logs contain `owner 'paper-boat'`: adventure, arrival_view,
  art_style, flicker, hollow_chapter, island_hours, look_cuts_3, quest,
  quest_campaign, reachability, w09_setpieces, zone_puffs).

## 6. Claims 470 did not prove itself

### 6.1 No probe pinned the old boat geometry

`grep -rn` over `godot/tools/qa` and `godot/tests` for `paper-boat`, `"boat"`,
`'boat'`, `188`, `PrismMesh` and `trophy.*boat` finds only: `qa_second_run.gd:23`
(id), `qa_find_line.gd:13` (id/caption word), `qa_443_words_landmarks.gd:125,
162, 286` (line text and find id), `tests/hollow_chapter_smoke.gd:13` (find
id), `tests/island_hours_smoke.gd:773–782` (generic `StaticBatch.merge_group`
single-mesh fixture, not the boat). The `PrismMesh` check in
`qa_362_words_check.gd:70` is for the bunting flags, not the boat. `188`
matches only unrelated probes (`qa_188_words_warm.gd`, `qa_366_falls_check.gd`
collider count). `qa_470_boat_views.gd` is evidence-only, not in the suite,
and logs `V470_BOAT_RUNTIME` without asserting mesh, triangle or material
counts (its only check is the base `_complete()` guard). Confirmed: no probe
pinned the old count.

### 6.2 Stills

`470-work/before/` (files stamped 20:23) and `470-work/after/` (20:24) each
hold `words-tp.png`, `words-fp.png`, `hollow-tp.png`, `hollow-fp.png`. I
viewed all eight (downscaled and cropped to `471-work/stills/`). Before: flat
box hull with a stick mast and a flat triangle sail, light grey-blue in
Hollow. After: folded hull with pointed ends and a pale rim, creased sail, a
mast and a small hanging lantern, orange-brown in the Words dusk light and
mid-blue in the Hollow night light. They are genuinely before and after. The
stands in the logs are 2.60 m from each boat (`words` stand (3.55, 0.22, 30.50)
vs boat (5.60, 0.80, 28.90) = 2.60 m; `hollow` (27.90, −1.04, 20.46) vs
(30.00, −0.66, 22.00) = 2.60 m), the first-person cameras are 2.73 m and
2.80 m from the boats and the third-person cameras are the chase camera behind
the child. They are the child's stand distance, not a close-up. The camera and
stand values in the record match `V470_STAND` / `V470_STILL` exactly.

### 6.3 Draw and primitive arithmetic

| view | before draws/prims/objects | after | change |
|---|---|---|---|
| Words neutral TP | 397 / 819,766 / 470 | 397 / 819,766 / 470 | identical |
| Words boat TP | 401 / 819,714 / 475 | 398 / 821,144 / 471 | −3 / +1,430 / −4 |
| Words boat FP | 291 / 769,786 / 325 | 288 / 771,216 / 321 | −3 / +1,430 / −4 |
| Hollow neutral TP | 37 / 197,833 / 37 | 37 / 197,833 / 37 | identical |
| Hollow boat TP | 41 / 198,021 / 42 | 38 / 199,451 / 38 | −3 / +1,430 / −4 |
| Hollow boat FP | 40 / 184,515 / 41 | 37 / 185,945 / 37 | −3 / +1,430 / −4 |

All six rows reproduce exactly in my rerun on `9007482`. `+1,430 = 1,618 −
188` in every view. `−4 objects = 5 MeshInstance3D → 1`. Draws go `−3` because
the old boat adds 4 draws over its neutral read and the new one adds 1 (the
record only claims the −3 change, not that the old boat drew 5). Against the
neutral read the Hollow values are exact: +188 before and +1,618 after
(197,833 + 188 = 198,021; 197,833 + 1,618 = 199,451). In Words TP the neutral
read 819,766 is not exact: the before boat TP read is 52 lower (819,714) and
the after boat TP read is 1,378 higher (821,144), 240 primitives of scene
jitter around +1,430. Only the same-view before-to-after change and the
identical neutral reads are usable as evidence, which is what the corrected
§3.2 note says.

## 7. `ASSET_CREDITS.md` against the measured GLB

Every number in the "Project-generated Paper Boat finds (piece 470)" section
matches this audit's measurement: builder 11,487 B / `70c8d5…b94e306a`; GLB
274,936 B / `e5caea44…e0959143d`; 4 nodes, 2 meshes, 2 primitives, 2
materials, 2 images, 8,124 GLB position vertices, 0 animations, 0 skins, 0
cameras, 0 lights; each root 1 mesh `Body`, 1 surface, 1 material, one 128×128
atlas, 1,618 triangles / 1,567 Blender source vertices; both roots 3,236
triangles; the two sidecar PNG sizes and hashes; no Light3D, no collider; the
old 5 primitives (3 boxes, 1 mast column, 1 PrismMesh sail; 3 materials)
replacement statement. The earlier Hollow-chapter line now points to this
section. No mismatch found.

## 8. `docs/qa/470-paper-boat.md` numbers that do not reproduce

Everything else in the record matches my measurements: the content.json find
entries (positions, colour integers `#FAC457` and `#A8F0E0`, rewards 10/12,
`second_run` only on Words, found lines), the old builder description, the
GLB table (size, hash, nodes, meshes, materials, images, triangles, 8,124
position vertices, 1,567 source verts, 0 animations/lights), the sidecar PNG
sizes and hashes, the builder size and hash, the §3.2 (stand) and §3.3
(runtime) reads, the §6.2 table for this tree and its `cbce5eb` column, and
the 470 suite summary (`commit=ba25e78…`, `tree=clean`, 91 entries, 4,455
pass lines, 0 fail, exit 0, SUITE PASSED — `470/suite-summary.txt`).

Inaccurate statements (all fixed in `docs/qa/470-paper-boat.md` in this
audit):

1. §3.2 note: "The Words neutral TP primitives are 52 higher than its boat TP
   value in both runs". False for the after run: the neutral read 819,766 is
   52 higher than the before boat read (819,714) but 1,378 lower than the
   after boat read (821,144). Fix applied: state the exact Hollow deltas
   (+188 / +1,618) and that in Words TP only the same-view before-to-after
   change and identical neutral reads are evidence (jitter ±240 around
   +1,430).
2. §2.1 bounds cell after column: "0.860 × 0.386 × 0.702 m". Measured from
   the accessor data: x 0.859204, y 0.3870, z 0.701958 (Blender axes). Fix
   applied: `x −0.4296..0.4296, y −0.1935..0.1935, z −0.1146..0.5874 (0.859 ×
   0.387 × 0.702 m)`.
3. §2.1 bounds cell before column: "hull 0.72 long, 0.57 tall (mast/sail)".
   The hull is 0.72 × 0.12 × 0.30; 0.57 is the sail top above the find origin
   and the old runtime union AABB at capture measured 0.720 × 0.745 × 0.729.
   Fix applied: `hull 0.72 long; sail top +0.57 above the find origin; runtime
   union AABB at capture 0.720 × 0.745 × 0.729`.
4. §3.1 Hollow still description: "reads as pale blue paper with a near-white
   rim". The palette is pale, but the rendered still is mid-to-dark blue: the
   boat pixels in `after/hollow-fp.png` are about RGB (25,49,97) on the hull
   to (102,122,175) on the lighter sail/rim, lighter than the ground but not
   near-white. Fix applied: "mid-blue paper with a lighter rim and pale ink
   strokes against the dark ground (the palette is pale, but the Hollow night
   light darkens it: hull pixels about RGB 25,49,97 to 102,122,175)".

## 9. Corrections applied to the 470 record

Only `docs/qa/470-paper-boat.md` is edited by this audit (the four fixes in
§8). `godot/ASSET_CREDITS.md` needed no change. No pin was wrong. No game
code, GLB, probe, test or suite list was changed.

## 10. Not proven / limits of this audit

- No export, no packaged-build run, no human, child, controller or touch
  playtest, no frame time or FPS measured, no real-time motion watched; the
  stills are single frames from one GPU (AMD Radeon Graphics, D3D12 12_0,
  1280×720, forward_plus), two stands per zone. Other angles, times of day and
  the Hollow dark-lantern state were not photographed.
- The old-tree headless smoke values (`cbce5eb`: 290 and 78 PASS) were not
  rerun by this audit; only the current tree was run (290/78/62 PASS). The
  windowed old-tree numbers for `qa_second_run`, `qa_find_line` and
  `qa_458_flicker` were rerun on `cbce5eb` and match the record.
- The record's "13 crops/zooms" count was not reproduced; the crop scripts
  exist in `470-work/`.
- The 451 plan §3.4 was not re-read; the callers/pins check relied on the grep
  in §6.1 and the smoke fixture lines.
- Whether a child reads the new boat better than the old one is not tested
  here; the audit only confirms the shape changed as described and the
  counters, pickups and saves behave the same.
