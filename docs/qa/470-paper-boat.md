# Piece 470 — the two Paper Boat finds rebuilt as one authored GLB

Branch `godot-development`. Start HEAD = origin = `cbce5eb` (piece 469 audit),
tree clean. No export was made. All numbers below are measured in this piece
unless named as the plan or the prior record; no frame-time, FPS or "looks
better" claim is made beyond what the stills show.

Tooling: `godot/tools/build_paper_boat.py` (Blender 4.5.3 builder),
evidence-only `godot/tools/qa/qa_470_boat_views.gd` (+ `.uid`; fixed-stand
stills and draws/prims/objects, not in the suite), the flicker guard
`godot/tools/qa/qa_458_flicker.gd`, `qa_second_run.gd` (pickup walk),
`qa_find_line.gd` (find caption), plus the headless `tests/island_hours_smoke.gd`,
`tests/quest_smoke.gd` and `tests/hollow_chapter_smoke.gd`. Evidence lives under
the git-ignored `godot/build/qa/470-work/` (`before/`, `after/`, `probes/`,
`oldprobes/`, `atlas_src/`, `island_hours.log`, `quest_smoke.log`,
`hollow_chapter.log`, `glb_measure.py`, `old_boat_probe.py`, `crop*.py`, the
`cbce5eb` still log in `before/qa_470_boat_views.log`) and the full suite in
`godot/build/qa/470`. The `cbce5eb` before run used a detached worktree
`.worktrees/470-old`, removed after; its probe and guard logs were copied into
`470-work/oldprobes/`.

## 1. What existed before (start HEAD `cbce5eb`)

Read first: `docs/plans/451-zone-friends-plan.md` §3.4, the two find entries in
`godot/world/adventure/content.json`, and `_add_discovery` in
`godot/world/adventure/island_runtime.gd`.

- **Two finds, one `"boat"` trophy.** `words-paper-boat` ("Paper Boat") at
  `[5.6, 0.12, 28.9]`, colour integer 16434263 (`#FAC457`), reward 10,
  `second_run: true` (skipped until the Words star is earned), found line
  `secret-words-paper-boat` "A paper boat in the tall grass. Somebody wrote a
  wish on the sail.". `hollow-paper-boat` ("Moon Paper Boat") at
  `[30, -1.344, 22]`, colour integer 11071712 (`#A8F0E0`), reward 12, found line
  `hollow-found-boat` "A Moon Paper Boat! Someone folded it from a page of
  moonlight and set it sailing on the grass.". Both have `gate: null`.
- **Runtime builder.** `island_runtime.gd` `_add_discovery` (line 4169 at
  `cbce5eb`) creates one `Node3D` treasure at `spec.at + Vector3.UP * 0.68`
  and, for `match spec.trophy: "boat"` (lines 4213-4227), builds **5 engine
  primitives in 3 materials**:
  - `Scenery.box` hull 0.72×0.12×0.30 at (0, −0.08, 0), `rotation.z 0.04`;
  - `Scenery.box` port 0.64×0.11×0.06 at (0, 0.01, 0.14), `rotation.x −0.24`;
  - `Scenery.box` starboard 0.64×0.11×0.06 at (0, 0.01, −0.14), `rotation.x 0.24`;
    the three boxes share one `StandardMaterial3D` (`shiny`, roughness 0.40,
    tinted by `spec.color`: warm gold for Words, pale mint for Hollow);
  - `Scenery.column` mast radius 0.026, height 0.54 at (0.02, 0.28, 0), material
    `#b3855a`;
  - `PrismMesh` sail 0.38×0.46×0.035 at (0.20, 0.34, 0), `rotation.z −0.12`,
    material `#fff4de`, roughness 0.24.
  No GLB, no `ZapTarget`, no `StaticBody3D`, no collider, no light.
- **How the child collects it.** In `_tick`, every frame each `secrets` entry
  spins (`treasure.rotation.y += delta * 0.48` unless `fixed_front`), visibility
  follows `HourRules.visible_at`, and when the explorer is within **1.85 m** of
  `treasure.position` the node is hidden and freed, the key is erased and
  `discovery_found.emit(key)` fires, which pays the reward, writes the save key
  and speaks the found line. No button, prompt or marker is involved.
- **Callers and pins.** `tests/island_hours_smoke.gd:773-777` tests
  `StaticBatch.merge_group` on a synthetic single-mesh fixture; finds are not
  sent through `merge_group` (that call is only for friends and curios), so the
  single-mesh caution in the 451 plan does not apply to the find node. No probe
  pinned the old boat mesh, triangle or material count; `qa_second_run.gd`,
  `qa_find_line.gd`, `qa_443_words_landmarks.gd`, `qa_362_words_check.gd` and
  `tests/hollow_chapter_smoke.gd` check ids, positions, captions and pickup,
  not geometry. Nothing needed re-baselining.

## 2. What exists now

### 2.1 The authored GLB

`godot/assets/models/paper-boat.glb`, built with Blender 4.5.3 by
`godot/tools/build_paper_boat.py`. Original project work (MIT); **no CC0 pack
base is used** — no third-party mesh, texture or reference image is included.
The builder reuses the project's own `tools/puffs_454_lib.py` helpers (atlas
painter, mesh accumulator, exporter).

- **One GLB, two roots of the same shape.** `PaperBoat` (Words ordinary warm
  paper) and `MoonPaperBoat` (Hollow moonlit recolour: cooler pale-blue paper
  tones, near-white pale rim/creases, pale lantern). Geometry is identical for
  both; only the palette cells differ. Each root has one mesh `Body`, one
  surface, one material, one painted 128×128 atlas.
- **Modelled parts** (one mesh per boat): folded paper hull with pointed bow
  and stern and upturned tips, 13 stations, outer and inner paper sheets with a
  folded lip, rolled pale gunwale tubes, keel and chine crease tubes, two small
  bow/stern tuck folds, a V-folded triangle sail with a pale centre ridge and
  pale edge creases, three short ink wish strokes and a gold wish star on the
  sail, a short mast stub with a gold bead, a small side arm and a hanging
  lantern (gold frame and base, bright glass, four thin ribs). Flat facets for
  crisp paper creases. **No Light3D** and no collider.
- **Measured GLB** (`glb_measure.py` on the file):
  | | before | after |
  |---|---|---|
  | file | runtime primitives, no GLB | `paper-boat.glb` |
  | bytes | — | 274,936 |
  | SHA-256 | — | `e5caea44e26a2bd0c504a866855e91b6de7ad013534e439141ddc75e0959143d` |
  | nodes | — | 4 (`PaperBoat`→`Body`, `MoonPaperBoat`→`Body`) |
  | meshes / primitives | 5 `MeshInstance3D` per find | 2 / 2 (one per boat) |
  | materials | 3 per find (shiny, mast, sail) | 2 (`PaperBoat atlas`, `MoonPaperBoat atlas`) |
  | images | 0 | 2 (each 128×128) |
  | triangles | 188 per find in-engine | 3,236 total = 1,618 per boat |
  | position vertices | — | 8,124 total (1,567 Blender source verts per boat) |
  | animations / skins / cameras / lights | 0 | 0 / 0 / 0 / 0 |
  | model bounds (Blender) | hull 0.72 long; sail top +0.57 above the find origin; runtime union AABB at capture 0.720 × 0.745 × 0.729 | x −0.4296..0.4296, y −0.1935..0.1935, z −0.1146..0.5874 (0.859 × 0.387 × 0.702 m) |

  Atlas PNGs Godot extracts beside the GLB on import:
  `paper-boat_PaperBoat.png` 1,401 bytes, SHA-256
  `20c5e0735b393c0d72cd838167eb85ce9486de65de3945c1ddc43db04a506535`;
  `paper-boat_MoonPaperBoat.png` 1,388 bytes, SHA-256
  `e4fe03ce6080a9de3960545ad05db5c02e3781cc2e304d8c1ba897b75eb373a0`.
  Builder `tools/build_paper_boat.py` is 11,487 bytes, SHA-256
  `70c8d51bf12cb84e760a0512c35edfeb4533132e17a0a2ec328f3866b94e306a`.

### 2.2 Runtime change

`island_runtime.gd` `_add_discovery`, `"boat"` branch only: loads
`res://assets/models/paper-boat.glb`, takes the root named `MoonPaperBoat` in
the Hollow and `PaperBoat` elsewhere, detaches it from the scene wrapper and
adds it under the existing `treasure` node at local zero. Everything else is
unchanged: the same `treasure` `Node3D` at `spec.at + UP * 0.68`, the same spin,
the same 1.85 m proximity pickup, the same free and save write, the same ids,
save keys, pickup positions, respawn and quest hooks; no collider, prompt,
glyph target or light was added or moved; the Words second-run gating
(`second_run: true`) is not touched and `spec.color` stays in `content.json`
unused by the boat. The child's own `player/paper_sail.gd` is untouched.

### 2.3 Docs

`godot/ASSET_CREDITS.md` has a new "Project-generated Paper Boat finds (piece
470)" section with sizes, SHA-256 hashes and counts and states that no pack base
is used; the earlier Hollow chapter line that called the paper boat an authored
code shape now points to that section.

## 3. Evidence

### 3.1 Stills (`godot/build/qa/470-work/before|after/`)

Fixed stand, fixed camera, windowed 1280×720, HUD hidden, 12 warm frames,
`qa.ps1 -Scenario tools/qa/qa_470_boat_views.gd` run on a detached worktree at
`cbce5eb` (before) and on this tree (after). Four stills each: `words-tp.png`,
`words-fp.png`, `hollow-tp.png`, `hollow-fp.png`. Stands: Words boat
(5.60, 0.80, 28.90), stand (3.55, 0.22, 30.50), aim (5.60, 0.86, 28.90), TP cam
(1.4861, 4.5761, 33.1926), FP cam (3.5511, 1.6390, 30.5007); Hollow boat
(30.00, −0.66, 22.00), stand (27.90, −1.04, 20.46), aim (30.00, −0.60, 22.00),
TP cam (24.9221, 3.5383, 19.3303), FP cam (27.9033, 0.3790, 20.4625).

The stills were viewed (13 crops/zooms): the old find is a flat box with a
stick mast and a flat triangle; the new find is a folded hull with pointed ends
and a pale rim, a creased sail with visible ink strokes, a mast and a small
hanging lantern. In the Hollow first-person still the moonlit boat reads as mid-blue
paper with a lighter rim and pale ink strokes against the dark ground (the
palette is pale, but the Hollow night light darkens it: hull pixels about RGB
25,49,97 to 102,122,175); in the Words stills the warm zone light tints the
cream paper orange-brown. In
the Words first-person still tall grass blades cross in front of the boat.
This is a description of the stills only, not a play judgement.

### 3.2 Fixed-stand reads (`qa_470_boat_views.gd`)

GPU AMD Radeon Graphics, D3D12 12_0, window 1280×720, `forward_plus`, warm 12,
HUD hidden, `import_dir=true`, fresh temp save per run, runtime zone cache cold
per zone visit. Neutral = same stand and camera with the find hidden; reads are
draws / primitives / objects.

| view | before `cbce5eb` | after | change |
|---|---|---|---|
| Words neutral TP | 397 / 819,766 / 470 | 397 / 819,766 / 470 | identical |
| Words boat TP | 401 / 819,714 / 475 | 398 / 821,144 / 471 | −3 draws, +1,430 prims, −4 objects |
| Words boat FP | 291 / 769,786 / 325 | 288 / 771,216 / 321 | −3 draws, +1,430 prims, −4 objects |
| Hollow neutral TP | 37 / 197,833 / 37 | 37 / 197,833 / 37 | identical |
| Hollow boat TP | 41 / 198,021 / 42 | 38 / 199,451 / 38 | −3 draws, +1,430 prims, −4 objects |
| Hollow boat FP | 40 / 184,515 / 41 | 37 / 185,945 / 37 | −3 draws, +1,430 prims, −4 objects |

The +1,430 primitives per view is the difference between the before and after
boat reads in the same view = the new boat (1,618 triangles) minus the old one
(188 triangles). The Hollow reads are exact against the neutral read (197,833):
+188 before, +1,618 after. In Words TP the neutral read is 819,766 in both
runs; the before boat TP read is 52 below it and the after boat TP read is
1,378 above it (jitter of 240 primitives around the +1,430), so in Words only
the same-view before-to-after change and the identical neutral reads are read
as evidence (471 audit §6).

### 3.3 Runtime node read

Before (`cbce5eb`): both finds 5 `MeshInstance3D` children, 5 surfaces, 188
triangles (my probe reports 0 mesh-attached materials because the old
primitives carry `material_override`; the source creates 3 materials), union
AABB size at capture (0.720, 0.745, 0.729) while spinning. After: both finds
one child root (`PaperBoat` in Words, `MoonPaperBoat` in Hollow), 1 mesh,
1 surface, 1,618 triangles, 1 material, 1 textured surface.

### 3.4 Focused probes

`qa_second_run.gd` (walk-up pickup of `words-paper-boat` and the other two
second-run finds), `qa_find_line.gd` and the flicker guard `qa_458_flicker.gd`
were run through `qa.ps1` on this tree and on `cbce5eb`; the headless smoke
tests were run on this tree (`island_hours_smoke.gd`: 290 PASS / 0 FAIL, exit
0; `quest_smoke.gd`: 78 PASS / 0 FAIL, exit 0; `hollow_chapter_smoke.gd`:
62 PASS / 0 FAIL, exit 0 — collects `hollow-paper-boat` at its authored spot
and after reload). Results are in §6.2.

## 4. What is left

- The boat is still a spinning, proximity-only find; no prompt, collider or
  light was added by design.
- `qa_470_boat_views.gd` is evidence-only and not in the suite; it has no guard
  on the boat shape or counts.
- The two find `spec.color` values remain in `content.json` but are no longer
  read by the boat branch (they stay for save/content compatibility).

## 5. What is not proven

- No human, child, controller, touch or real Windows export playtest was run.
  No export was made.
- No frame time or FPS was measured; draws/primitives/objects are renderer
  counters at one stand, not timing.
- No real-time motion was watched; the stills are single frames and the probe
  does not record the spin or the pickup animation.
- The stills are at two fixed stands only, in D3D12 windowed 1280×720 on the
  AMD Radeon Graphics; other angles, times of day and the Hollow dark lantern
  state were not photographed beyond these stands.

## 6. Suite and focused probes

### 6.1 Full Windows suite

`qa.ps1 -Out build/qa/470` on committed clean tree
`ba25e7808b930efc678b9917996fc0a37bcc0491`, log
`godot/build/qa/470-suite.log`, summary `godot/build/qa/470/suite-summary.txt`:

- suite run 2026-12-20 05:07:05 UTC
- `commit=ba25e7808b930efc678b9917996fc0a37bcc0491`
- `tree=clean`
- `entries=91` (91 `ok` lines, 0 `FAIL` lines)
- `pass-lines=4455`
- `fail-lines=0`
- `exit=0`
- `verdict=SUITE PASSED`
- only expected crash: `guard_fixture (expected loud crash: exit=1 failures=2)`.
  Relevant entries: `hollow_chapter (0 failures)`, `island_hours (0 failures)`,
  `flicker (0 failures)`, `words_lines (0 failures)`, `zone_puffs (0 failures)`,
  `quest (0 failures)`, `quest_campaign (0 failures)`. The first log line is the
  environment probe "Unable to open Android 'build-tools' directory." (no export
  was made).

### 6.2 Focused checks, this tree and `cbce5eb`

| check | this tree (`ba25e78`) | `cbce5eb` |
|---|---|---|
| `tests/island_hours_smoke.gd` (headless) | 290 PASS / 0 FAIL, exit 0 | 290 PASS / 0 FAIL, exit 0 |
| `tests/quest_smoke.gd` (headless) | 78 PASS / 0 FAIL, exit 0 | 78 PASS / 0 FAIL, exit 0 |
| `tests/hollow_chapter_smoke.gd` (headless) | 62 PASS / 0 FAIL, exit 0 | not run |
| `qa_second_run.gd` | 25 checks, 1 failure, exit 1, 72 s | 25 checks, 1 failure, exit 1, 73 s |
| `qa_find_line.gd` | 28 checks, 3 failures, exit 1, 40 s | 28 checks, 3 failures, exit 1, 40 s |
| `qa_458_flicker.gd` | 63 checks, 0 failures, exit 0, 61 s | 63 checks, 0 failures, exit 0, 60 s |

- `island_hours_smoke` includes the `StaticBatch.merge_group` single-mesh
  fixture checks at lines 773-777 and both authored-wheel pins; all pass. The
  451-plan pitfall does not apply: the find is not sent through `merge_group`
  and is one mesh under its own root.
- `qa_second_run`: on both trees `SECOND_RUN zone=words find=words-paper-boat
  from_gap=4.1 walked=true walk_s=0.5 paid=true` — the child walks into the
  rebuilt Words boat and it pays. The single failure on both trees is the
  probe-end check `the probe reached its own end (no script error aborted it)`,
  pre-existing on `cbce5eb`.
- `qa_find_line`: on both trees `FIND zone=words busy=opening-lantern-words.ogg`
  and `FIND zone=words walked=true paid=true
  path=opening-lantern-words.ogg`. The boat is walked into and pays, but the
  busy opening lantern line keeps the voice channel and the HUD caption, so the
  same 3 checks fail on both trees: "words: the find's clip reaches the voice
  channel", "words: the find's caption reaches the HUD", "the probe reached its
  own end". These are pre-existing on `cbce5eb`, not caused by piece 470.
- `hollow_chapter_smoke`: finds `hollow-paper-boat` at its authored spot
  (`explorer` placed 0.9 m from the treasure) and keeps it after a disk reload;
  0 failures.
- `qa_458_flicker`: 63/0 exit 0 on both trees. The guard has no named pair check
  for the boat (it is one mesh, no coplanar pair); the whole-zone duplicate-prop,
  contact-shadow, slab, arch, chest and named-node checks pass in Words and
  Hollow with the new GLB.

Logs: this tree `godot/build/qa/470-work/probes/` and the headless logs in
`470-work/`; `cbce5eb` copy in `godot/build/qa/470-work/oldprobes/`.
