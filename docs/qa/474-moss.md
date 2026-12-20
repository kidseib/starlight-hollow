# Piece 474 — Moss given a real presence: the Moss keeper beside the Meadow lantern

Branch `godot-development`. Start HEAD = origin = `135c695` (piece 473 allowlist
fix), tree clean. No export was made. All numbers below are measured in this
piece unless named as the plan or a prior record; no frame-time, FPS or look
claim is made beyond what the stills show.

**Which friend came next.** `docs/plans/451-zone-friends-plan.md` turn order:
1 Mossy Puff (done, piece 453), 2 Tally wheel (done, piece 466), 3-9 the 20
zone Puffs (done, pieces 454, 456, 460), Paper Boat finds (done, piece 470),
10 Eater (owner-gated; not built). The plan's §4.5 Moss entry says voice only
and "do not add a body unless the owner asks"; the owner has now asked for a
visual presence. Moss is the only unfinished non-gated friend in the plan.

Tooling: `godot/tools/build_moss_keeper.py` (Blender 4.5.3 builder),
evidence-only `godot/tools/qa/qa_474_moss_views.gd` (+ `.uid`; fixed-stand
stills and draws/prims/objects, not in the suite), the flicker guard
`godot/tools/qa/qa_458_flicker.gd`, `godot/tools/qa/qa_175_story.gd` (story
lantern lines, the closest thing to a voice probe), plus the headless
`tests/island_hours_smoke.gd`, `tests/quest_smoke.gd` and
`tests/opening_smoke.gd`. Evidence lives under the git-ignored
`godot/build/qa/474-work/` (`before/`, `after/`, `atlas_src/MossKeeper.png`,
`glb_measure.py`) and `godot/build/qa/474/focused/`; the full suite is in
`godot/build/qa/474`. The `135c695` before run used a detached worktree
`.worktrees/474-old`, removed after; the before and old-tree probe logs are in
`godot/build/qa/474-work/before/` and `godot/build/qa/474/focused/story-old/`.

## 1. What existed before (start HEAD `135c695`)

Read first: `docs/plans/451-zone-friends-plan.md` §3.6 and §4.5,
`docs/VOICE.md` (Moss table), `godot/world/adventure/island_runtime.gd`
`ZONE_LANTERNS`, `godot/world/adventure/zone_lantern.gd`, and the opening
timeline / `godot/world/intro_cinematic.gd`.

- **No body, file, position or interaction.** Moss had no model file, no mesh,
  no material, no triangles, no size, no scene position, no collider, no
  prompt, no `ZapTarget`, no glyph target, no respawn and no quest hook and no
  save key of her own. `_add_zone_lantern` built the lantern post with
  primitives only; there was nothing beside it.
- **Voice only, 12 clips in `am_fenrir`** (`docs/VOICE.md` speaker table;
  pieces 175/177): six opening clips `story-open-one` … `story-open-five` and
  `story-first-wick`, and six zone-lantern lines `moss-light-meadow`,
  `moss-leave-meadow`, `moss-light-grove`, `moss-leave-grove`,
  `moss-light-hollow`, `moss-leave-hollow` (`island_runtime.gd:84-90, 114-119`).
  The `docs/VOICE.md` table lists 11 rows (it omits `moss-leave-hollow`, which
  is in `preload.txt` and `ZONE_LANTERNS`); that pre-existing doc gap is not
  changed here.
- **How the child reaches her.** There is no target or prompt: her clips play
  from the opening timeline (`content.json` opening `cinematic` and `intro`)
  and from lighting the Meadow, Grove and Hollow story lanterns (or leaving a
  lit Meadow/Grove/Hollow). `qa_175_story.gd` pins the 7 lanterns, the 19
  story clips, ≤ 12 words, the Meadow owner relight line (`20 PASS / 1 FAIL`,
  the failure is the pre-existing probe-end check; see §3.4).
- **Glyph target.** Moss has none of her own. The word `moss` is glyph 35: the
  correct choice among three in the Grove `grove-bramble` carry puzzle
  (puzzle at `[31.6137, 0.3397, 14.0505]`, success line "Moss! You read the
  word, and the bramble curled away. The path is open!") and one distractor
  choice in the Hollow `hollow-moon-word` step puzzle at `[-18, -1.362, 28]`.
  Both are left exactly as they are.
- **Still at the child's distance before.** None exists because there was no
  object. The before stills (§3.1) show the Meadow's dark story lantern alone
  on the arrival path at the spot the keeper now occupies. Measured lantern
  position: `(-24.54, -1.27, -7.62)`.
- **No probe pinned the old state.** No test or probe checked any Moss mesh,
  triangle, material, node count or node name; no re-baseline was needed and no
  check was weakened.

## 2. What changed

### 2.1 `godot/assets/models/moss-keeper.glb` (new)

Original project work built in Blender 4.5.3 from
`godot/tools/build_moss_keeper.py` (10,772 bytes, SHA-256
`4b823e6dd19c203ab8c55b8b3113ff901fba9d54ad860c18dc160826e82179d2`), reusing
the `tools/puffs_454_lib.py` mesh/atlas helpers. No CC0 pack piece is used and
no texture comes from outside the project; the atlas is painted in the script.

- One root `MossKeeper`, one mesh `Body`, one surface, one material
  (`MossKeeper atlas`), one 128×128 atlas, 0 animations, 0 skins, 0 cameras,
  0 lights.
- **2,470 triangles** / 1,430 Blender source vertices (1,423 GLB position
  vertices, 7,410 indices); bounds x −0.375..0.375, y −0.343..0.343,
  z 0.000..1.150 m; origin at the feet, front +Z; 63,240 bytes; SHA-256
  `54c3440c60c93924b8c7a17b923994f9fd8ae137bfaf6a40013b491f4b23312d`.
- Atlas extracted by Godot on import:
  `assets/models/moss-keeper_MossKeeper.png` (1,450 bytes, SHA-256
  `0d6a3eeb647dd5727e5d6b3a2f100d31207930b482c1c969e6759a4c7dab492d`).
- Shape: a small moss-cloaked lantern-keeper sprite, 1.15 m tall, 0.75 × 0.69 m
  footprint: bell skirt and torso in moss greens with eight ragged hem leaves
  and six shoulder moss scales, a cream front robe panel with a gold sun-star
  and five rays, a pale head with a brighter cream face plate, two long moss
  strands with gold end beads, an open teal leaf hood with a drooping return
  tip and gold bead, a gold face rim and a gold brow star; two large ink eyes
  with cream whites and glints, gentle brows, rosy cheeks and a soft smile; two
  moss sleeves and cream mitten hands holding a small warm paper lantern at the
  chest (bright painted atlas glass, gold cap, base, rings, ribs and star
  cut-out); two moss feet with gold toes. The lantern is paint only: no light
  is added.

### 2.2 Runtime change

- `godot/world/adventure/island_runtime.gd`: one new `const MOSS_KEEPER :=
  preload("res://assets/models/moss-keeper.glb")`; in `_add_zone_lantern`,
  after `add_child(zone_lantern)`, only when `id == "meadow"`, a `MossKeeper`
  root is instantiated under the `ZoneLantern` at local
  `side * 1.15 + toward_child * 0.35` (derived from the same arrival approach
  the lantern itself uses) and turned to face the approach; its node and home
  position are passed to the lantern. Nothing else in the runtime changed: no
  existing position, id, save key, prompt, glyph target, collider, `ZapTarget`,
  respawn, quest hook or voice trigger was moved, added or edited, and all 12
  Moss clips stay as they are.
- `godot/world/adventure/zone_lantern.gd`: two new visual fields
  (`moss_keeper`, `moss_home`) and, at the top of `tick()` before the lit
  branch, a cheap idle on that node: side sway `sin(clock * 1.15) * 0.035` rad
  and breath rise `sin(clock * 1.8 + 0.4) * 0.012` m, both zeroed while the
  explorer has `reduced_motion`. No new material, mesh, draw, light, particle
  or timer.
- `godot/tools/qa/windows/pack_allowlist.txt`: the four new rows added in
  sorted order in the same commit as the asset — imported
  `moss-keeper.glb-2c186562540df93bb59683296b5e11c0.scn` and
  `moss-keeper_MossKeeper.png-b01a95c4be074f9c7e55d1b237d00d4c.ctex` (before
  the `moss-leave-grove` row), and `assets/models/moss-keeper.glb.import` and
  `assets/models/moss-keeper_MossKeeper.png.import` (before `mossy.glb.import`).

### 2.3 Credits and docs

`godot/ASSET_CREDITS.md` has a new "Project-generated Moss keeper presence
(piece 474)" section with the builder, sizes, hashes, counts, modelled parts
and the placement/visual-only statement; `docs/qa/474-moss.md`, `MISSION_STATE.md`,
`HANDOFF.md` and `CHANGELOG.md` are updated.

## 3. Evidence

### 3.1 Stills (`godot/build/qa/474-work/before|after/`)

Fixed stand, fixed camera, windowed 1280×720, HUD hidden, 12 warm frames,
`qa.ps1 -Scenario tools/qa/qa_474_moss_views.gd` on a detached worktree at
`135c695` (before) and on this tree (after). Four stills each: `moss-tp.png`
(child stand 2.5 m along the keeper's facing), `moss-fp.png` (first person at
the same spot), `moss-approach-tp.png` (4.2 m back along the approach),
`moss-side-tp.png` (2.5 m at 0.75 rad off the facing); the after run adds
`moss-neutral-tp.png` with the keeper hidden. Positions: lantern
`(-24.54, -1.27, -7.62)`, keeper spot `(-23.77, -1.22, -8.55)` (runtime
keeper global `(-23.77, -1.28, -8.55)` at capture, within the breath bob and
the ground probe), aim `(-23.77, -0.66, -8.55)`. Cameras: TP
`(-28.6360, 3.5906, -11.2232)`, FP `(-25.7460, 0.3541, -10.0706)`, approach
`(-30.3941, 3.0912, -12.5771)`, side `(-29.1890, 3.5163, -7.1814)`.

The stills were viewed (before/after full frames and crops). Before: the
Meadow arrival path with the dark story lantern post and no figure beside it.
After: the moss keeper stands beside the lantern post on the arrival side of
the path: a green hood with a drooping point and gold star, a cream face with
two big dark eyes and rosy cheeks, a moss cloak with pale leaf points at the
hem, and a bright orange-gold lantern held at the chest; the gold-toed feet
show under the hem. She reads as a small cloaked keeper at 2.5 m and at 4.2 m
and is clearly distinct from the round green Mossy Puff. The first-person crop
shows the face and lantern clearly; the side view keeps the hood tip and
lantern silhouette. This describes single stills only; the sway and breath
were not watched live.

### 3.2 Fixed-stand reads (`qa_474_moss_views.gd`)

GPU AMD Radeon Graphics, D3D12 12_0, window 1280×720, `forward_plus`, warm 12,
HUD hidden, `import_dir=true`, fresh temp save per run, runtime zone cache
cold. Neutral = the same stand and camera with the keeper hidden (after tree
only). Reads are draws / primitives / objects.

| view | before `135c695` | after | change |
|---|---|---|---|
| moss TP (2.5 m) | 856 / 1,124,392 / 1,168 | 855 / 1,124,846 / 1,159 | −1 / +454 / −9 |
| moss FP | 804 / 1,091,190 / 1,097 | 791 / 1,090,776 / 1,084 | −13 / −414 / −13 |
| moss approach TP (4.2 m) | 889 / 1,234,872 / 1,209 | 889 / 1,236,942 / 1,209 | 0 / +2,070 / 0 |
| moss side TP (0.75 rad off) | 524 / 727,351 / 621 | 526 / 831,197 / 623 | +2 / +103,846 / +2 |
| neutral TP (keeper hidden) | — | 854 / 1,121,128 / 1,158 | vs after TP: +1 / +3,718 / +1 |

The clean same-frame signal is the after-tree neutral-to-shown pair in the TP
view: **+1 draw, +1 object** for the visible keeper, which matches the one
mesh / one material in the node read. The primitives counter is noisy at this
stand: the visible keeper pair shows +3,718 primitives, not the 2,470-triangle
mesh, and the side view shows +103,846 primitives at identical printed camera
coordinates with only +2 draws. That side-view jump cannot come from a
2,470-triangle mesh and is reported as renderer-counter/frustum variance, not
as a model cost. The TP camera position also differs slightly between before
and after because the after aim point follows the bobbing keeper. No frame
time or FPS was measured.

### 3.3 GLB and runtime node read

Old (`135c695`): no model file, 0 bytes, no sha256 (nothing to hash), 0 nodes,
0 meshes, 0 primitives, 0 materials, 0 images, 0 triangles, 0 vertices.
Runtime read: `present=false meshes=0 surfaces=0 tris=0 materials=0
textured_surfaces=0`.

New: `glb_measure.py` on `moss-keeper.glb` — bytes 63,240, SHA-256
`54c3440c60c93924b8c7a17b923994f9fd8ae137bfaf6a40013b491f4b23312d`; 2 nodes
(`Body`, `MossKeeper`), 1 mesh, 1 primitive, 1 material (`MossKeeper atlas`),
1 image, 1 texture, 0 animations, 0 skins, 0 cameras, no lights extension;
1,423 GLB position vertices, 7,410 indices, 2,470 triangles. Blender printed
2,470 tris / 1,430 source verts / bounds `[-0.375..0.375, -0.343..0.343,
0.000..1.150]`. Runtime read: `present=true root=MossKeeper meshes=1
surfaces=1 tris=2470 materials=1 textured_surfaces=1 children=["MossKeeper"]
bounds_size=(1.018,1.167,1.035) at=(-23.77,-1.28,-8.55)`; the AABB is the
rotated world box of the 0.750 × 0.686 × 1.150 m model. No collider,
`ZapTarget` or light exists under it.

### 3.4 Focused probes

| check | tree | result |
|---|---|---|
| `qa_458_flicker.gd` | after | 63 PASS / 0 FAIL, exit 0, 63 s |
| `qa_175_story.gd` | before `135c695` | 20 PASS / 1 FAIL, exit 1, 12 s |
| `qa_175_story.gd` | after | 20 PASS / 1 FAIL, exit 1, 12 s |
| `tests/island_hours_smoke.gd` (headless) | after | 290 PASS / 0 FAIL, exit 0 |
| `tests/quest_smoke.gd` (headless, `--fixed-fps 60`) | after | 78 PASS / 0 FAIL, exit 0 |
| `tests/opening_smoke.gd` (headless) | after | 48 PASS / 0 FAIL, exit 0 |

`qa_175_story.gd` fails the same one check on both trees — `the probe reached
its own end (no script error aborted it)`, the known probe-end pattern also
seen in the 470 record. All voice checks pass on both trees: 7 story lanterns,
19 story clips load, lines ≤ 12 words, the Meadow owner speaks on relight, the
leaving line plays once. There is no pickup or find probe for Moss because she
has no find or pickup; `qa_175_story` covers her voice triggers and
`qa_458_flicker` covers the new Meadow mesh (no duplicated overlapping prop, no
new coplanar pair, contact shadows still conformed). Logs:
`godot/build/qa/474/focused/`.

## 4. What is left

- `qa_474_moss_views.gd` is evidence-only and not in the suite; no new guarded
  probe was added, so the suite entry and pass-line baselines stay at 91 /
  4,455.
- The keeper stands in the Meadow only. Moss also speaks in the Grove and
  Hollow; no presence was added there (the same choice as Tally's Peaks lines
  in 466, where Tally's body is the Falls wheel only).
- The placement and facing beside the lantern were chosen from the arrival
  approach without an owner aesthetic pass; they can be moved with one vector
  in `_add_zone_lantern`.
- The 12 Moss clips are untouched, as are the `grove-bramble` and
  `hollow-moon-word` glyph choices.

## 5. What is not proven

- No human, child, controller, touch or Windows export playtest was run. No
  export was made.
- No frame time or FPS was measured; draws/primitives/objects are renderer
  counters at fixed stands, not timing.
- No real-time motion was watched. The stills are single frames; the sway and
  breath rise and the reduced-motion hold are read from the code and were not
  recorded.
- The stills are at one Meadow stand in D3D12 windowed 1280×720 on the AMD
  Radeon Graphics at the opening hour only; other hours, the lit-lantern state
  and other angles were not photographed.

## 6. Suite and commits

### 6.1 Run A (code commit `67f54a3`)

`qa.ps1 -Out build/qa/474` on commit
`67f54a35633d6abbf3ffc0aefe884f599b4a6c15`, log saved as
`godot/build/qa/474-runA-suite.log`, summary as
`godot/build/qa/474-runA-summary.txt`:

- suite run 2026-12-20 08:31:33 UTC
- `commit=67f54a35633d6abbf3ffc0aefe884f599b4a6c15`
- `entries=91` (91 `ok` lines, 0 `FAIL` lines)
- `pass-lines=4455`
- `fail-lines=0`
- `exit=0`
- `verdict=SUITE PASSED`
- `tree=dirty`: the only change was this untracked record file
  `docs/qa/474-moss.md`, written while the suite was running. No tracked file
  was modified; the code and assets the suite ran on are exactly commit
  `67f54a3`.
- only expected crash: `guard_fixture (expected loud crash: exit=1
  failures=2)`. Relevant entries: `island_hours (0 failures)`, `opening (0
  failures)`, `mossy_puff (0 failures)`, `zone_puffs (0 failures)`, `flicker (0
  failures)`, `quest (0 failures)`, `quest_campaign (0 failures)`.

### 6.2 Confirming clean-tree run on the docs commit `3f0ce73`

`qa.ps1 -Out build/qa/474` re-run on committed clean tree
`3f0ce737cc09befd48c57017b02cd9c0dd0d9f9b` (the docs commit that adds this
record), log `godot/build/qa/474-suite.log`, summary
`godot/build/qa/474/suite-summary.txt`:

- suite run 2026-12-20 09:00:40 UTC
- `commit=3f0ce737cc09befd48c57017b02cd9c0dd0d9f9b`
- `tree=clean`
- `entries=91` (91 `ok` lines, 0 `FAIL` lines)
- `pass-lines=4455`
- `fail-lines=0`
- `exit=0`
- `verdict=SUITE PASSED`
- only expected crash: `guard_fixture (expected loud crash: exit=1
  failures=2)`; `flicker (0 failures)`, `mossy_puff (0 failures)`, `zone_puffs
  (0 failures)`, `quest (0 failures)`, `quest_campaign (0 failures)`.

Both runs match the 91-entry / 4,455-pass-line baseline exactly. The tree was
clean during the confirming run; this section is added in one final docs-only
commit after it (as piece 470 did with its docs commit).
