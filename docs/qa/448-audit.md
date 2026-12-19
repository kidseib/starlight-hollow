# 449 — Independent confirming audit of piece 448: the rebuilt player child model

Date: 19 December 2026.
Branch: `godot-development`.
Start HEAD = origin: `c96a273` (448 code `acc6a31` on `d2cbd1b`, 447 audit docs
`ad7de5d`, 448 docs `c96a273`), version `godot-alpha.11.75`.
Audit scope: read-only review of piece 448. No game code, probe, asset,
threshold or configuration was changed; only docs changed (this file, §11
appended to `docs/qa/448-child-model.md`, `HANDOFF.md`, `MISSION_STATE.md`).

**Verdict: PASS WITH CORRECTIONS.** The model swap, rig and clip identity, the
guarded probe, the confirming clean-tree suite, the focused character and
animation probes, and the after-side draws are verified. No functional defect
was found. The 448 record has wrong numbers and one unsupported claim (old GLB
size and hash, vertex count, an "Icosphere" helper, arm swing and glide reach,
the first-person draw attribution), and the new probe's wording is slightly
stronger than its code; these are listed in section 8 and appended as §11 of
the 448 record.

**Working-tree note.** Another chat was working on the next piece in the main
tree during this audit (piece 450 commits `9a8f816` and `1a78346` landed and
were pushed). Nothing in the main tree was touched for the audit: the
confirming suite, probes, views and old-model probe ran in a separate git
worktree at `c96a273` (`godot/build/qa/449-work/clean`, own import cache) and a
second scratch worktree at `d2cbd1b` (`godot/build/qa/449-work/old`). Logs are
in gitignored `godot/build/qa/449/` and `godot/build/qa/449-work/`. Both
scratch worktrees were removed after the audit.

## 1. Scope checked

- 448 code commit `acc6a31` touches 13 files only: `godot/assets/models/player.glb`,
  `player_player448_atlas.png` (+ `.import`), deleted `player_Explorer palette.png`
  (+ its `.import` renamed to the new atlas `.import`), `godot/tools/build_player_448.py`,
  `godot/tools/qa/qa_448_child_model.gd` (+ `.uid`), `godot/tools/qa/qa_448_views.gd`
  (+ `.uid`), `godot/tools/qa/run_suite.sh` (one added entry), `godot/ASSET_CREDITS.md`,
  `docs/licence-audit.md`, `docs/qa/448-child-model.md`.
- 448 docs commit `c96a273` touches `HANDOFF.md`, `MISSION_STATE.md` and
  `docs/qa/448-child-model.md` only.
- No zone, story, save key, game/player script, `explorer.gd`, `explorer.tscn`,
  build, export or version change: `godot/VERSION` is `godot-alpha.11.75` on
  both sides of the 448 commits.
- Main tree note: `pack_allowlist.txt` changed in the main tree only after the
  audit target, in piece 450 (`9a8f816`); the audit checks `c96a273`.

## 2. Confirming clean-tree suite (`c96a273`)

`godot/build/qa/449/suite-summary.txt`:

```
suite run 2026-12-19 12:56:25 UTC
commit=c96a273d343feac5cc1d34cbf55d5bbce6232cec
tree=clean
entries=87
pass-lines=3758
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Console copy `godot/build/qa/449-work/suite-console.log`: 87 `ok` lines, 0
  `FAIL` lines; `guard_fixture` is the expected loud crash (exit 1, 2
  failures); `child_model` is green (`QA qa_448_child_model: 25 check(s), 0
  failure(s), 4 s`).
- The counts are identical to 448's archived run on `ad7de5d` (`godot/build/qa/448/suite-summary.txt`:
  87 / 3,758 / 0, exit 0). The doc commit moved no count.
- Worktree status was 0 lines after the run; the `.import` line-ending rewrite
  seen after the editor import was restored before the suite started.

## 3. Model, rig and asset checks

- New GLB: 891,496 B, SHA-256
  `c6c783d333d8dfe4453d1e4557fd796b30d5efed96af30eaed2c98a82972d7cd`, matching
  `godot/ASSET_CREDITS.md`. Builder SHA-256
  `3a6ed04d764344724da6b1bf27eb422676d197ba65925aa8435a1a251149257d` also
  matches. Atlas PNG: 12,925 B, 512×512.
- GLB structure (`glb_inspect.js`): 24 nodes, 1 mesh `PlayerBody`, 1 primitive,
  1 material `Explorer atlas` (double-sided, roughness 0.86, metallic 0), 1
  texture, 1 embedded image `player448_atlas`, 18 animations, skin 22 joints.
  POSITION accessor: 7,965 vertices, 10,420 triangles; bounds Y 0.004 to 1.814.
- In engine (scratch read-only script on the audit worktree): 1 surface, 7,965
  vertices (`ARRAY_VERTEX`), 31,260 indices (10,420 triangles), bone indices and
  weights present, `StandardMaterial3D` with a 512×512 albedo texture, AABB Y
  0.0040 to 1.8140, 1 mesh node, `skin != null`.
- Height 1.814 m; the builder's body/head transform tops out at about 1.65 m
  and the cap pom adds to 1.814 m. Soles at 0.004 m (probe limit ±0.02 m).
- Old GLB at `d2cbd1b`: 580,160 B, SHA-256
  `73d2174a32a846215a35f76ec274a7b26b619c8068e0e0e238faf5e76497e48e`;
  2,807 vertices, 5,326 triangles, 64×64 `Explorer palette`, height 1.653 m,
  soles 0.000 m, 22 joints, 18 clips. (The record's 272,176 B and `b4931808…`
  are wrong; `b4931808…` is the hash of the earlier 485,152 B blob at `79c3df1`.)
- Rig and clips identical to the old GLB: node names, transforms and children
  equal; 22 joint names and order equal; inverse-bind-matrix hash equal
  (`0b29a6177cfd323d`); all 18 animation names equal with 66 channels each and
  every channel's sampler input and output buffers byte-identical to the old
  GLB.
- Rebuild, not the pack mesh with a new texture: the pack `Rogue.glb` has 7
  meshes (7,562 triangles total), 23 joints, no animation and height 2.178 m.
  The new GLB has 1 merged mesh of 10,420 triangles = 7,562 reshaped pack
  triangles + 2,858 added hero-piece triangles; 1,543 of 7,965 vertices use the
  new custom swatches (UV u ≥ 0.75, max 0.938); 22 game bones; no pack file is
  tracked in the repository.

## 4. Guarded probe `qa_448_child_model.gd`

- 25 runtime checks; `_complete()` is last on the normal path and on the
  early-return path when the mesh is missing.
- New model (in suite and focused): 25 checks, 0 failures, exit 0, 3–7 s.
- Old-tree reproduction: scratch worktree at `d2cbd1b` with only the new probe
  and its `.uid` copied in (`godot/build/qa/449-work/probe-old.log`): 25
  checks, 2 failures, exit 1 — atlas 64×64 below 256, and 5,326 triangles below
  10,000. This matches 448's archived `probe448-before.log` and the record.
- Checks present: mesh present with a mesh resource, 1 surface, material
  non-null, albedo texture present and square ≥ 256 px, 10,000–15,000
  triangles, height 1.60–1.85 m, soles within ±0.02 m, 22 bones with all exact
  names (count == 22), all 18 clip names present, idle/run/fall/glide looping,
  idle playing in third person, both hand sockets, held tool bone on `hand.R`,
  Starbolt and Leafwhisk attached, sail bound to `hand.L`, grip within 0.08 m.
- Where the code is slightly weaker than the wording (no current failure):
  (a) "the 18 exact clip names" checks that every named clip exists but does
  not assert the clip list has exactly 18 entries; (b) the grip check takes the
  minimum gap over the two tools, so one tool could be off-palm if the other
  were in the palm (the 435 probe does check the worst over both tools in every
  state); (c) "one visible skinned mesh" picks the first `MeshInstance3D` under
  the body and checks its mesh, without asserting `skin != null` or visibility
  (the current model is skinned and has one mesh node). Worth tightening in a
  later pass; not a defect of the new model.

## 5. Focused character and animation probes (blind, on `c96a273`)

All ran on the audit worktree; logs in `godot/build/qa/449-work/focused/`.
Each exited 0 with 0 failures:

| Probe | Result | Note |
| --- | --- | --- |
| `qa_435_animations` | 41 checks, 0 failures | headless, 27 s |
| `qa_third_person` | 53 checks, 0 failures | headless, 27 s |
| `qa_ledge_beat` | 16 checks, 0 failures | headless, 16 s |
| `qa_237_glide` | 53 checks, 0 failures | headless, 22 s |
| `qa_wind_lift` | 25 checks, 0 failures | headless, 16 s |
| `qa_hold_grip` | 22 checks, 0 failures | headless, 9 s |
| `qa_hold_wrist` | 15 checks, 0 failures | headless, 15 s |
| `qa_hold_stills` | 7 checks, 0 failures | windowed 1280×720, 24 s |
| `qa_340_crouch` | 94 checks, 0 failures | windowed 1280×720, 37 s |
| `qa_448_child_model` | 25 checks, 0 failures | headless, 7 s |

Fresh 435 readings on the new model: run arm swing 75.0°, jump reach 0.535 m,
glide reach 0.612 m, grip worst 0.0400 m over both tools and every state,
crouch blaster gap 0.0400 m, muzzle gaps 0.000 m for both tools, grab hang
0.267 s of a 0.267 s clip (`GRAB_MIN_HANG` 0.28 in `explorer.gd`; the check
minimum is 0.25 s). The arm swing and reach probes sample physics frames of a
clip that is byte-identical to the old one, so the small shifts against the old
model's 435 record (74.9°, 0.534 m, 0.612 m) and between runs are sampling
jitter, not rig changes. 448's own `focused/435.log` shows 75.0° and 0.612 m;
the record's 75.5° and 0.613 m match neither that log nor this rerun.

## 6. Draws after-side re-measure and stills

Fresh windowed D3D12 1280×720 run on the clean worktree, `qa_448_views.gd`,
HUD hidden, 12 warm frames, same stands as 448 (`godot/build/qa/449-work/views-after.log`):

- Meadow arrival, fixed stand: 896 draws, 1,112,658 primitives, 1,157 objects
  (second read identical). Matches 448's recorded after value exactly.
- First person at the Meadow stand: 793 draws, 990,019 primitives, camera
  `(0.00, 0.44, 23.04)`. Matches 448's recorded after value exactly.
- Hollow mid: 159 draws, 280,591 primitives, camera `(-0.85, 2.39, 9.97)`.
  Matches 448's recorded after value exactly.

No after-side measure disagrees with the record by more than a draw or two
(difference 0). The before side is from the archived log only
(`godot/build/qa/448-work/before.log`): 896 / 1,107,564; 800 / 991,587; 159 /
275,497. The before side was not recaptured. Third-person deltas are +5,094
primitives at both stands, exactly the 10,420 − 5,326 triangle increase, with
draws and objects unchanged. Qualification: the archived `after.log` records
the first-person still as 800 draws / 991,587 primitives at camera z 23.15,
because that shot walks forward for 0.6 s and the camera lands slightly
differently; the 793 / 990,019 value (reproduced here at z 23.04) is therefore
a camera-position difference, not a model cost — the player body is hidden in
first person.

Stills: `godot/build/qa/448-work/after/` and `before/` each hold the six named
PNGs (all 1280×720; sampled mean luminance 91–172, s.d. 33–65, not blank or
black). Seen on the after side: the front and three-quarter close-ups show a
small kid with a cream/teal knitted cap, long auburn hair, teal tunic with
belt, bracers, diagonal satchel strap and leather satchel, scarf and a glowing
lantern charm on the left hip; the arrival and Hollow frames show the same
child from behind at chase distance with the teal cape and star badge readable,
and the first-person frame shows the teal/cream sleeve and held tool at lower
right.

## 7. Credits, licence and cleanup

- `godot/ASSET_CREDITS.md` and `docs/licence-audit.md` carry the base pack
  (KayKit Adventurers Character Pack 2.0 (FREE), `Rogue.glb` and
  `rogue_texture.png`), author Kay Lousberg with both links, licence CC0 1.0
  with the licence link and pack `License.txt` (checked: creation date
  22/10/2025, CC0 text present), the new and old hashes, and every edit
  (turn, arm pose, proportions, analytic weights, palette rebuild, added
  pieces). No pack files are tracked. Corrections to two lines are in §8.
- `pack_allowlist.txt` gap is real at `c96a273`:
  - line 637: `.godot/imported/player.glb-ae1edf01baaba8d1685741a4f60c906f.scn`
  - line 638: `.godot/imported/player_Explorer palette.png-5d65b928bcd82474bfc94ded3061edc0.ctex`
  - line 1940: `assets/models/player.glb.import`
  - line 1941: `assets/models/player_Explorer palette.png.import`

  The old palette entries remain and `player_player448_atlas.png` /
  `.import` / its `.ctex` are not listed. Open item for the next build pass
  (later main-tree commit `9a8f816` updates it; not part of the 448 tree).
- The old 64×64 palette is no longer referenced by the player scene, the GLB
  import or any runtime script: `explorer.tscn` loads `res://assets/models/player.glb`;
  `player.glb.import` lists only the GLB and its imported scene; the embedded
  image is `player448_atlas`. The only remaining "Explorer palette" strings are
  material names in the historical `tools/build_player.py` builder, not a
  load path. No code path can load a missing texture.
- `godot/tools/qa/qa_player_body_still.gd` is still tracked, not in the suite,
  and expects the old baseline (20 bones, under 6,000 triangles, height
  1.55–1.72 m, soles within 0.005 m); it would fail on the new model and was
  already stale before 448. Open item, not a 448 defect (later main-tree commit
  `9a8f816` retires it).

## 8. Corrections to the 448 record

1. §4 table and `ASSET_CREDITS.md`: old GLB size and SHA-256 are wrong. The
   pre-448 GLB at `d2cbd1b` (`e3fbd3f`) is 580,160 B, SHA-256
   `73d2174a32a846215a35f76ec274a7b26b619c8068e0e0e238faf5e76497e48e`.
   `b4931808…` is the 485,152 B blob at `79c3df1`; `272,176 B` matches no blob
   in the model's history.
2. §4 table and `ASSET_CREDITS.md`: "8,083 vertices" is Blender's pre-export
   mesh count (`build4.log` `PLAYER_STATS`); the exported GLB and the in-engine
   surface both have 7,965 vertices.
3. §4 table, §4 prose and §8: the "80-triangle Icosphere helper mesh" and "the
   old stray Icosphere draw is gone" are unsupported. Both the old and new
   GLBs have 24 nodes, one mesh (`PlayerBody`), one primitive, one material and
   one texture; the old GLB is 2,807 vertices / 5,326 triangles. The archived
   before and after logs both show 1,157 objects and 896 draws at the arrival
   stand, and 159 draws at Hollow mid; no draw disappeared.
4. §6: run arm swing is 75.0° and glide reach is 0.612 m, not 75.5° and
   0.613 m. Both match 448's own `focused/435.log` and this audit's rerun.
   Jump reach 0.535 m is correct (the old model measured 0.534 m).
5. §4: the first-person after figure 793 / 990,019 is real but is not in the
   archived `after.log`, which records 800 / 991,587 at camera z 23.15. The
   793 / 990,019 rerun has camera z 23.04 because the 0.6 s forward walk lands
   slightly differently; the body is hidden in first person, so the 7-draw /
   1,568-primitive difference is camera position, not model cost. Do not show
   it as a model draw saving.
6. §5: the probe does not assert the clip list has exactly 18 entries, takes
   the minimum grip gap over the two tools rather than the worst, and does not
   assert the picked body mesh is skinned or visible. The current model passes
   all of these, and 435 checks the worst grip over both tools; a later pass
   should tighten the probe.
7. §10 and the records: the archived suite counts are correct (87 / 3,758 / 0
   on `ad7de5d`) and are reproduced exactly on `c96a273` at 12:56:25 UTC.

## 9. Open items

- `pack_allowlist.txt` (lines above) needs the new atlas entries and the old
  palette entries removed in the next build/export pass.
- Retire or update `qa_player_body_still.gd` (old 20-bone / <6k-triangle
  baseline).
- Tighten `qa_448_child_model.gd`: assert clip count == 18, use the worst grip
  over both tools, assert the body mesh is skinned/visible.
- No Windows export or build was cut in 448; the shipped build still contains
  the old model until the next build pass.

## 10. Proved and not proved

Proved: file scope of both 448 commits; clean-tree suite on `c96a273`; model
structure in GLB and in engine; rig and 18 clips byte-identical to the old GLB;
rebuild from the pack (7,562 reshaped pack triangles + 2,858 added triangles,
custom swatches, 22 game bones, no pack files tracked); probe 25/0 on the new
model and 25/2 exit 1 on the old tree; all ten focused probes with the claimed
counts; fresh 435 attachment and aim values; after-side draws matching the
record; stills exist and are not blank; credits and licence entries; allowlist
gap; stale still probe; old palette not loaded.

Not proved: the Windows export pack and its boot; draw counts on other stands,
resolutions or GPUs; the before side was not recaptured (archived log only);
visual judgement at every zone, weather and lighting state; hardware FPS;
controller, touch or child playtest. The six after stills were looked at, not
every frame of motion.
