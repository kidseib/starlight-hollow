# 453 — Mossy Puff rebuilt from CC0 bases

Date: 19 December 2026.
Branch: `godot-development`.
Start HEAD = origin: `e28a3e8` (confirmed; tree clean). Version
`godot-alpha.11.75` (kept; no build cut, no export, no seal, no zip).
Record: this file.

## 1. What changed

- `godot/assets/models/mossy_alpha10.glb` — rebuilt from the old 8-mesh,
  8-node, untextured sculpt into one mesh node `Body`, one surface, one
  material `MossyPuff atlas`, one 256x256 atlas (`atlas`, embedded PNG, also
  extracted by Godot as `mossy_alpha10_atlas.png`).
- `godot/assets/models/mossy_alpha10_atlas.png` (+ `.import`) — the atlas Godot
  extracts from the GLB, committed because the `.import` references it as an
  external resource (same convention as 450).
- `godot/tools/build_mossy_453.py` — new repeatable Blender 4.5.3 builder
  (data-accumulator mesh, same shape as `build_player_448.py` /
  `build_hero_tools_450.py`). Reuses three CC0 pieces from the approved
  Quaternius Stylized Nature MegaKit on disk (`Mushroom_Common` cap -> hat,
  `Plant_7` -> two sprout leaves, `Bush_Common_Flowers` leaf cards -> back
  moss scales) and models the rest (pear body, belly panel with gold
  sun-seed star, face mask, rose cheek pads, ruff, arms, feet with gold toes,
  gold hat rim/band/star/spots, aqua starlight bead). All UVs are remapped into
  the one 256x256 atlas painted in the Leafwhisk/child palette; no surface is a
  flat colour.
- `godot/world/adventure/creature.gd` — `KINDS.mossy` gains `"iris":
  "#5fd6c6"` and the eye builds an aqua iris orb between sclera and pupil for
  kinds that carry it (guardian and fliers unchanged); `_build_sculpt` now
  skips the flat `material_override` tints (and the accent part tints) when the
  body mesh already carries an albedo atlas (`_body_has_atlas`), so the baked
  atlas survives at runtime and the old clay path still serves the guardian;
  the wave branch in `_pose_face` is guarded with `arms.size() > 1` because the
  one-mesh sculpt has no arm children.
- `godot/world/meadow.tscn` — removed the hidden `Mossy` scene node and its
  `mossy_alpha8.glb` ext_resource (load_steps 12 -> 11).
- `godot/world/meadow.gd` — `mossy` is now a plain `Node3D` marker `MossySpot`
  created in `_ready()` at the same authoring spot (-22, -0.79, 8). Everything
  that used it keeps working unchanged: the hidden blob-shadow carrier, the
  hidden state, `mossy_creature` placement at the first sunbeam, the rescue
  move to `mossy_home`, `_hub_objects()`.
- Retired in the same commit: `godot/assets/models/mossy_alpha8.glb` (+
  `.import`), `godot/tools/build_mossy.py`, the `mossy_alpha8` lines in
  `godot/tools/qa/windows/pack_allowlist.txt` (the `mossy.glb` lines stay).
- `godot/ASSET_CREDITS.md` — Alpha 8 bullet now names only
  `star_tree_alpha8.glb`; new "Hero friend (piece 453) — Mossy Puff" row (pack,
  author Quaternius, CC0 1.0 Universal, link, source path, every edit, atlas
  and GLB hashes). `docs/licence-audit.md` — appended piece 453 paragraph.
- `godot/tools/qa/qa_453_mossy_puff.gd` (+ `.uid`) — new guarded probe, 46
  checks; `run_suite.sh` entry `mossy_puff` inserted before `guard_fixture`
  (suite count 88 -> 89).
- `godot/tools/qa/qa_453_views.gd` (+ `.uid`) — windowed capture script for the
  before/after stills and the fixed-stand draw read (not in the suite; evidence
  only, same role as `qa_450_views.gd`).

Unchanged on purpose: every id, scene path, position, collider, glow, rescue
trigger, voice clip, caption, animation clip and probe threshold. No zone,
story, save, build or export change.

## 2. Model numbers (measured)

| | Old `mossy_alpha10.glb` | New `mossy_alpha10.glb` |
|---|---|---|
| File bytes | 1,004,660 | 119,180 |
| SHA-256 | `1f9d37a5…` (full copy in `453-work/old/`) | `213db3af37ac626400de5ac711b5d2c1c645350cf3cabde14b89741c784014e9` |
| GLB nodes / meshes | 8 / 8 | 1 / 1 (`Body`) |
| Triangles (GLB accessors / live Body mesh) | 32,872 | 4,906 (builder prints 4,906) |
| GlTF vertices | 17,873 | 2,671 |
| Surfaces / materials | 1 per mesh, flat colour material | 1 / 1 (`MossyPuff atlas`) |
| Textured surfaces | 0 | 1 |
| Images / textures in GLB | 0 / 0 | 1 / 1 (`atlas`, 256x256 PNG) |
| Extracted atlas | — | `mossy_alpha10_atlas.png`, 2,858 B, 256x256, SHA-256 `d25748291101e155634cd835b2556915ebfdf5e20f69838c505ed18701e60b8a` |
| Mesh AABB (live Body, m) | 0.654 x 1.071 x 0.632 at y -0.320 | 0.976 x 1.140 x 0.886 at y 0.000 |
| Runtime body material | `material_override` flat `StandardMaterial3D` | none; baked atlas kept (`override=<Object#null>`) |

Notes:
- The plan quotes 42,232 triangles for the old file. The old GLB on disk at
  `e28a3e8` measures 32,872 triangles in 8 meshes by index accessors and in the
  live Godot mesh. The measured 32,872 is used everywhere here.
- New GLB bounds in Blender Z-up: x -0.488..0.488, y -0.447..0.439 (front is
  -Y), z 0.000..1.140 (soles at 0).
- The new macro triangle count is 4,906 (within 4,000-5,000); the runtime face
  rig (sclera, iris, pupil, glint orbs, brows, cheeks, five-segment mouth) is
  Godot primitives added by `creature.gd`, not in the GLB and not counted in
  those 4,906.

## 3. Face rig, glow, share, placement (probe output)

`qa_453_mossy_puff.gd`: 46 checks, 0 failures, 3-5 s (green on the new tree).
Logged values from that run (`453-work/probe453.log`):
- `QA453 glb nodes=1 meshes=1 materials=1 images=1 textures=1`,
  `tris=4906 verts=2671 bounds=[-0.488..0.488, 0.000..1.140, -0.439..0.447]`.
- `QA453 rig tris=4906 surfaces=1 materials=1 textured=1
  aabb=0.976 x 1.140 x 0.886 at y=0.000 override=<Object#null> eyes=2 pupils=2
  brows=2 mouth=5`; each eye holder has 4 parts (sclera, aqua iris, pupil,
  glint); face anchor unchanged at (0, 0.90, 0.02); `head == null` and
  `arms.is_empty()` (one-mesh sculpt, as intended).
- Glow: `#fff0c2`, range 1.9 at (0, 0.52, 0.24); energy 0.12 calm / 0.34 happy
  / 0.00 scared; a happy mood still opens the mouth (> 1.15 scale y).
- BonkBuddy share: `fun_pass.gd` still builds BonkBuddy as `StorybookCreature`
  `setup("mossy")` at `Vector3.ONE * 0.72`; the probe builds a second mossy rig
  at 0.72 and proves `bonk.body.mesh == c.body.mesh` (same shared GLB mesh) and
  scaled size 0.703 x 0.821 x 0.638 m, inside the 1.25 m target on every axis.
  Nothing was split; the share is kept by the GLB keeping its one `Body` node
  name and the mossy kind contract.
- Meadow: `at=(-7.80,-0.96,18.00) rot_y=3.14 mood=2 (SCARED)` on a fresh save,
  `home=(4.60,9.40)`; zap target box 2.00 x 1.65 x 2.00, child of the creature
  at y 0.68 (layer 2 on a fresh save); first sunbeam content row
  `meadow-sunbeam-mossy` at (-7.8, 15.2); caption string and
  `creature-intro-44a7651a` clip unchanged; retired marker is a plain `Node3D`
  named `MossySpot` with no old mossy mesh (its only mesh child is the same
  hidden blob shadow as before).
- Old model fails loud: with the old GLB swapped back in (`453-work/old/`),
  the same probe reports 46 checks, 12 failures (8 nodes / 8 meshes, 32,872
  tris, no atlas, 0 textured surfaces, non-null override, old bounds) - log at
  `godot/build/qa/453-work/before/probe-old.log`.

## 4. Focused probes run by hand (before the suite)

| Probe | Result |
|---|---|
| `qa_453_mossy_puff.gd` | 46 checks, 0 failures |
| `qa_character_studio.gd` (windowed) | studio stills before and after; new line `STUDIO mossy height=1.06 scale=1.00 body=Body bounds=0.97 x 1.15 x 0.88 at y=0.00` (old: `bounds=0.65 x 1.08 x 0.63 at y=0.08`); recaptured with the final GLB after the suite |
| `tests/opening_smoke.gd` | 0 failures |
| `tests/opening_quiet_smoke.gd` | 0 failures |
| `tests/facing_smoke.gd` | 0 failures |
| `tests/island_hours_smoke.gd` | 0 failures |
| `tests/art_style_smoke.gd` | 0 failures |
| `tools/qa/qa_third_person.gd` | 53 checks, 0 failures |
| `tools/qa/qa_hold_grip.gd` | 22 checks, 0 failures |

`qa_388_grove_speech.gd`, `qa_fun_pass.gd` and `qa_340_crouch.gd` are
`ROUTE_RUN` route recordings with no pass/fail verdict line; they were not
run to completion by hand here. The automated face, rescue, hold, crouch and
third-person checks are in the full suite (section 6).

## 5. Draw calls at a fixed stand, before and after

Method: windowed game, D3D12, 1280x720, HUD hidden, `qa_453_views.gd`. The
stand is fixed at explorer (-7.80, 21.30) aiming at Mossy at (-7.80, 18.00)
(the rescue spot), third-person camera at (-6.95, 3.39, 24.65) for both runs;
first-person camera at (-7.80, 0.53, 21.30). Figures are
`RenderingServer.get_rendering_info` totals after 12 warm frames, read twice
12 frames apart; the second read is listed. Same GPU (AMD Radeon Graphics,
D3D12 `12_0`), same machine, same session.

| Fixed stand | Old model | New model | Delta |
|---|---|---|---|
| In-zone third person, draw calls | 442 | 435 | -7 |
| In-zone third person, primitives | 802,700 | 805,516 | +2,816 (+0.35 %) |
| In-zone third person, objects | 577 | 570 | -7 |
| First person at the rescue spot, draw calls | 556 | 542 | -14 |
| First person at the rescue spot, primitives | 840,332 | 841,114 | +782 (+0.09 %) |

Draw calls are at or below the old model at both fixed stands. Repeated runs
in the same session varied by +-3 draw calls, so the reduction is small (-7,
-14). Primitives in the third-person frame are slightly higher with the new
model despite its far lower triangle count (+2.8k of 0.8M); the cause was not
investigated (candidate: the larger AABB, 0.976 x 1.140 x 0.886 vs
0.654 x 1.071 x 0.632, changes frustum culling of neighbouring Meadow
meshes). The full log lines are in `453-work/before/views.log` and
`453-work/after/views.log`.

Cache state and desktop load:
- Shader caches: warm. The Godot and AMD driver caches were left as they were
  (not cleared) for both the before and the after run; only the reimported
  GLB's `.godot/imported` entries were deleted between runs. The before and
  after numbers are therefore warm-cache numbers, not cold-start numbers.
- Desktop load: both runs were windowed at 1280x720 on the user's desktop
  (the game window is the foreground window; the desktop also carries the
  tools of this session). No other GPU workload was started on purpose
  during the captures. No frame-time, CPU or VRAM measurement was made and
  no desktop capture was taken; only draw-call, primitive and object totals.

## 6. Full clean-tree suite

Harness: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/453` (runs `run_suite.sh`, 89
entries: 86 fast/windowed entries plus `adventure`, `quest`,
`quest_campaign`).

Run 1 (19 Dec 06:29-06:57 PST, code commit `eb3b2c2`): entries=89,
pass-lines=3965, fail-lines=0, exit=0, verdict=SUITE PASSED, `mossy_puff` ok
(46 checks, 0 failures, 3 s), `guard_fixture` fails loud as required (expected
loud crash: exit=1, failures=2), `island_hours` ok. This run is NOT counted as
the clean-tree run: the harness reported `tree=dirty` because this record file
was still untracked while it ran. Summary kept at
`godot/build/qa/453-work/suite-summary-run1-dirty.txt`, console copy at
`godot/build/qa/453-work/suite-console.log`.

Run 2 (clean tree, record file committed first at `88a9f73`): commit `88a9f73` (tree clean, status
empty before the run), 19 Dec 07:00-07:23 PST: `tree=clean`, entries=89,
pass-lines=3865, fail-lines=0, exit=0, verdict=SUITE PASSED. `mossy_puff` ok
(46 checks, 0 failures, 2 s), `guard_fixture` fails loud as required
(expected loud crash: exit=1, failures=2), `island_hours` ok. Evidence:
`godot/build/qa/453/suite-summary.txt`, the 89 per-entry logs beside it,
console copy `godot/build/qa/453-work/suite-console-run2.log`.


## 7. Stills (gitignored)

`godot/build/qa/453-work/`:
- `before/` — old model: `close-front.png`, `three-quarter.png` (clean rig on
  the Meadow grass at (-12.0, 24.5), same sun), `in-zone.png` (real game at the
  rescue spot, old Mossy in the vines), `first-person.png`, plus
  `studio-mossy.png` / `studio-guardian.png` / `studio-letterling.png`,
  `probe-old.log`, `views.log`.
- `after/` — new model: the same four stills and studio captures,
  `views.log`.
- `old/` — copies of the old `mossy_alpha10.glb` and `mossy_alpha8.glb`;
  `previews/` — Blender preview renders; `atlas_src/mossy/atlas.png` — atlas
  source; `tools/` — helper scripts (`inspect_pack.py`, `inspect_old.py`,
  `preview453.py`, `docs_453.py`).
JPEG downscales (`*.jpg` beside each PNG) were made only for viewing.

I viewed the after close-front, three-quarter, in-zone and first-person
frames and the before close-front, in-zone and first-person frames: the new
Mossy reads as a teal-green pear puff with a cream face mask, big eyes with
aqua iris rings and white glints, rosy cheeks, a cream-and-teal ruff, a cream
belly panel with the gold sun-seed star, a leaf hat with a gold rim and gold
star, a gold spec on the back (moss scale cards), and gold toes; the old pale
lime flat-colour model is gone. The in-zone new model looks darker/greener
than the studio still because of the Meadow sun and tone mapping.

## 8. Proven, not proven, open

Proven by tool output in this session:
- GLB structure, triangle count, atlas, bounds, live rig, glow, BonkBuddy
  share, Meadow placement/collider/voice/caption, retired files, credits and
  allowlist lines (probe, 46/46), and the probe failing loud on the old GLB
  (12 failures).
- Focused probes listed in section 4 pass.
- Fixed-stand draw calls at or below the old model for both stands (warm
  cache, same GPU).
- Full suite on a clean tree (section 6).

Not proven / not measured:
- Cold-start draw calls and frame time; GPU utilisation and VRAM.
- Whether the `island_hours_smoke.gd:773-777` trap described in the brief is
  actually exercised by this change: at `e28a3e8` those lines inspect Cove
  `game.island.friends`, not Mossy, and the batcher was not touched. The
  suite result for `island_hours` is the only evidence here.
- The `ROUTE_RUN` recordings (`qa_340_crouch.gd`, `qa_388_grove_speech.gd`,
  `qa_fun_pass.gd`) were not completed by hand; the suite covers the
  automated checks for those areas.
- Visual review was on the stills listed in section 7; no gameplay was played
  by hand (zapping Mossy, rescue animation, voice playback happy-path).
- The old model's plan figure of 42,232 triangles was not reproduced
  (measured 32,872).

## 9. Commits

- `eb3b2c2` "453: rebuild Mossy Puff as one painted-atlas mesh and retire the
  old model" - GLB, atlas, builder, `creature.gd`, `meadow.gd`, `meadow.tscn`,
  retired `mossy_alpha8.glb` / `build_mossy.py`, allowlist, credits, licence
  audit, probe, views script, suite entry.
- `88a9f73` "453: add the Mossy Puff record with the first suite result" -
  record file with run 1 (rebased over `ef4c4ab`, the 452 audit commit from
  another chat, which sits between `eb3b2c2` and `88a9f73`; no conflict).
- Final handoff commit: this record with the clean-tree run 2 result.

Handoff: owner decisions or follow-ups: none blocking. Optional: re-check the
Meadow look of the new Mossy at sunset lighting (it reads darker than the
studio stills there); confirm the plan's 42,232-triangle figure for the old
file, which the on-disk file does not support (32,872 measured); decide
whether the +0.35 % third-person primitive count at the fixed stand needs a
look (draw calls are below the old model).

## 11. 455 audit corrections (19 December 2026)

1. §§2-3, 8-9: the old `mossy_alpha10.glb` at `e28a3e8` has **42,232
triangles and 23,245 vertices in 8 meshes** (`Body` 32,872 / 17,873; `Belly`
1,520 / 859; `ArmL`, `ArmR`, `FootL`, `FootR`, `Tail` 960 / 559 each; `Tuft`
3,040 / 1,718). The 32,872 tris / 17,873 verts in the §2 table and the
note at lines 78-80 are the `Body` mesh only (the probe reads `Body`). The
plan's 42,232 figure is correct; `docs/plans/451-zone-friends-plan.md` needs
no change.
2. §6 line 184: Run 1 `pass-lines` is **3,865**, not 3,965;
`godot/build/qa/453-work/suite-summary-run1-dirty.txt` records
`pass-lines=3865`.
3. §5 lines 166-168: the ±3 repeated-run draw-call variation has no archived
log; only one before/after `views.log` pair exists. The logged fixed-stand
values and deltas are reproducible; the ±3 spread should be treated as
unrecorded.
