# 448 — Hero model phase 1: the player child rebuilt from the CC0 KayKit Rogue

Date: 19 December 2026.
Branch: `godot-development`.
Start HEAD = origin: `d2cbd1b` (446 audit docs on top of 445; the task brief
expected `7853b27`, the 445 code commit; `git log` shows `d2cbd1b` is the
current origin tip and the tree was clean). Version `godot-alpha.11.75`.
Record: this file.

No version bump, no build, no export/seal/zip, no zone change, no new system.
`godot/player/explorer.gd`, `explorer.tscn` and the game code are unchanged.

## 1. What changed

- `godot/assets/models/player.glb` — rebuilt hero child body.
- `godot/tools/build_player_448.py` — new Blender 4.5.3 builder.
- `godot/assets/models/player_player448_atlas.png` (+ `.import`) — the 512×512
  atlas that Godot extracts from the GLB on import (same convention as the old
  `player_Explorer palette.png`). It is committed because `player.glb.import`
  references it as an external resource.
- `godot/assets/models/player_Explorer palette.png` (+ `.import`) — deleted;
  the old 64×64 palette was only used by the old GLB.
- `godot/tools/qa/qa_448_child_model.gd` (+ `.uid`) — new guarded probe
  (section 5).
- `godot/tools/qa/qa_448_views.gd` (+ `.uid`) — windowed capture script for
  the stills and fixed-stand draws (not in the suite; evidence only).
- `godot/tools/qa/run_suite.sh` — one new entry `child_model` before
  `guard_fixture`; suite count 86 → 87.
- `godot/ASSET_CREDITS.md`, `docs/licence-audit.md` — base pack, author,
  licence, link and every edit logged.

## 2. The base

- Pack: KayKit Adventurers Character Pack 2.0 (FREE), CC0 1.0.
- Source: `C:\Users\error\freebuff\tools\cc0\kaykit-character-pack-adventurers\KayKit_Adventurers_2.0_FREE\Characters\gltf\Rogue.glb`
  + `Rogue` texture sheet (1024×1024, 8 × 4 swatch grid, 128×256 cells).
- Author: Kay Lousberg, <https://www.kaylousberg.com/>,
  <https://kaylousberg.itch.io/kaykit-adventurers>.
- Licence: CC0 1.0 (`License.txt` in the pack, creation date 22 October 2025).
  The pack files are not committed and the GLB is not shipped as it comes.
- Base chosen over `Ranger.glb` because the Rogue has a clean-shaven young
  face, long auburn hair, a plain tunic, belt, bracers and boots (no moustache,
  no quiver). The old v1 Ranger attempt was discarded before this build.

## 3. The edits (`godot/tools/build_player_448.py`)

Shape and rig:

- Turned the base 180° to face forward (KayKit faces −Y).
- T-pose arms rotated 81° down each side to the game's arm-down rest pose.
- Proportions remapped onto the game's 22-bone add-on rig: overall height
  2.18 m → 1.65 m body (1.81 m to the top of the cap pom); head scaled 0.40;
  torso, arm, leg and cape pieces scaled to the game limbs.
- Pack armature and weights discarded; the mesh is weighted analytically to
  the 22 game bones with the old builder's exact thresholds (`w_body`,
  `w_cape`, `w_arm`, `w_leg`, head/hips/chest = 1.0).
- Rig and all 18 clips (nine played + nine `*_hold` twins) are copied verbatim
  from the original `build_player.py` tail; bone names unchanged.

Surface and palette:

- Pack swatch grid recoloured with numpy to the Starlight Hollow palette (sea
  teal, cream, sun gold, warm leather, auburn hair, warm skin) and downsampled
  to 384×384 into the bottom-left of one 512×512 atlas (UV scale 0.75); 16
  custom swatches fill the right strip (2 × 8 cells of 64 px).
- One material `Explorer atlas`, one surface, one atlas; backface culling off
  (double sided), roughness 0.86, metallic 0.

Added modelled hero pieces (all project geometry, UV-mapped into the same
atlas, merged into the one mesh):

- Cream knitted lantern-keeper cap with teal folded band, front gold star,
  gold pom, teal ear flaps with gold beads.
- Cream scarf tail with gold tip hanging at the chest.
- Dark-leather diagonal strap and a leather satchel with dark flap and gold
  buckle on the right hip.
- Small buttoned belt purse, belt with gold buckle.
- Four gold collar/clasp beads with a chain at the chest.
- Left-hip hanging lantern charm: brass ring, cap, glowing glass hex prism,
  four cage bars, foot and bead.
- Gold hem trim on the cape and a two-sided gold five-point star on the cape
  back.

## 4. Measured numbers (before → after)

| Measure | Before (`d2cbd1b`) | After |
| --- | --- | --- |
| Body triangles (in-engine mesh) | 5,326 | 10,420 |
| GLB extra helper mesh | 80-triangle Icosphere not in `PlayerBody` | none |
| Vertices | — | 8,083 |
| Surfaces | 1 | 1 |
| Materials | 1 (`Explorer palette`) | 1 (`Explorer atlas`) |
| Albedo texture | 64×64 | 512×512 |
| Atlas count | 1 | 1 |
| Bones | 22 | 22 (exact names) |
| Clips | 18 | 18 (exact names) |
| Mesh height (AABB) | 1.653 m | 1.814 m (1.65 m body + cap pom) |
| Soles at origin | 0.000 m | 0.004 m |
| GLB size | 272,176 B | 891,496 B |
| GLB SHA-256 | `b4931808…73d92` | `c6c783d3…2d7cd` |

Fixed stand, windowed D3D12 1280×720, third person, HUD hidden, 12 warm
frames, Meadow arrival stand child `(0, 28)` aim `(0, 14)`, `qa_448_views.gd`:

| Read | Before | After |
| --- | --- | --- |
| Draw calls (`V448_FIXED meadow-arrival`) | 896 | 896 |
| Primitives in frame | 1,107,564 | 1,112,658 (+5,094) |
| Objects in frame | 1,157 | 1,157 |

The second read in the same stand was identical in both runs. First person at
the Meadow stand: 800 draws / 991,587 prims before, 793 / 990,019 after.
Mid-zone (Hollow, child `(0, 14)`): 159 draws / 275,497 prims before, 159 /
280,591 after. Primitives rise by 5,094 (the extra 5,094 triangles), draw
calls do not change (one material, one surface before and after, and the old
stray 80-tri Icosphere draw is gone).

## 5. New guarded probe

`godot/tools/qa/qa_448_child_model.gd` (entry `child_model` in
`run_suite.sh`, before `guard_fixture`; suite 86 → 87 entries). 25 checks:
one skinned mesh with no extra mesh pieces besides the held tools, one
surface, one material, one albedo atlas ≥ 256 px square, 10,000–15,000
triangles, height 1.60–1.85 m, soles at origin ±0.02 m, the 22 exact bone
names, the 18 exact clip names, idle/run/fall/glide loops, idle playing in
third person, both hand sockets, the held tool bone on `hand.R`, the Starbolt
and Leafwhisk attached, the sail bound to `hand.L`, and the held-tool grip
within 0.08 m of `hand.R`. `_complete()` is last on both paths.

- On the new model: 25 checks, 0 failures (exit 0).
- On the old model (`d2cbd1b` restored for the run): 25 checks, 2 failures
  (atlas 64×64 < 256, body 5,326 triangles < 10,000), exit 1. The probe
  rejects the old body for the right reasons.

No existing check was loosened or changed.

## 6. Probes

Focused runs on the new model (headless unless noted):

| Probe | Result |
| --- | --- |
| `qa_435_animations` | 41 checks, 0 failures |
| `qa_third_person` | 53 checks, 0 failures |
| `qa_ledge_beat` | 16 checks, 0 failures |
| `qa_237_glide` | 53 checks, 0 failures |
| `qa_wind_lift` | 25 checks, 0 failures |
| `qa_hold_grip` | 22 checks, 0 failures |
| `qa_hold_wrist` | 15 checks, 0 failures |
| `qa_hold_stills` (windowed 1280×720, stills into `build/qa/448-work/hold-stills/`) | 7 checks, 0 failures |
| `qa_340_crouch` (windowed 1280×720) | 94 checks, 0 failures |
| `qa_448_child_model` | 25 checks, 0 failures |

435 readings on the new rig: run arm swing 75.5°, jump reach 0.535 m, glide
reach 0.613 m, grip gap 0.0400 m on both tools in every state, crouch blaster
gap 0.0400 m, muzzle gaps 0.000 m for blaster and whisk, grab hang 0.267 s,
glide sail present. `qa_hold_stills` hangs if run headless; it needs the
windowed scenario mode used here.

Full clean-tree suite into `build/qa/448`: see section 10.

## 7. Stills

All in the gitignored `godot/build/qa/448-work/`; windowed D3D12 1280×720,
HUD hidden, 12 warm frames:

- After: `after/closeup-front.png`, `after/closeup-three-quarter.png`,
  `after/closeup-back.png`, `after/meadow-arrival.png` (third person arrival),
  `after/hollow-mid.png` (third person mid-zone), `after/first-person.png`
  (first person with the held tool up).
- Before: the same six names under `before/`.
- Extra evidence: `shots448/` Blender studio renders, `player448_atlas.png`,
  `player448-new.glb` (copy of the shipped GLB), `focused/*.log`,
  `probe448*.log`, `before.log`, `after.log`, `hold-stills/`.

What the child looks like now: a small kid lantern-keeper with a cream knitted
cap (teal folded band, front gold star, gold pom, ear flaps with gold beads),
long auburn hair, warm skin, a teal tunic with gold/orange trim, dark leather
strap and satchel on the right hip, belt with gold buckle and lantern charm
hanging at the left, bracers and dark boots, a teal cape with a cream lining,
gold hem trim and a gold star on the back, and a cream scarf tail at the
chest. In third person at chase distance the cap, teal tunic, satchel and
lantern read as distinct shapes and colours. In first person the cream/teal
sleeve and the held tool sit at the lower right.

## 8. What could not be done / is not proven

- The old stray Icosphere helper that was in the old GLB is gone; the body
  triangle count is the in-engine `PlayerBody` surface count (5,326).
- The old `godot/tools/qa/qa_player_body_still.gd` (branch-only, not in the
  suite) expects the old baseline (20 bones, < 6k tris) and was already stale
  before 448; it was not edited and was not run.
- `godot/tools/qa/windows/pack_allowlist.txt` still lists the old
  `player_Explorer palette.png` entries and does not list
  `player_player448_atlas.png`. Updating it belongs to the next export/build
  pass; no build or export was cut here, and `check_pack.ps1` is not part of
  the suite.
- `qa_340_crouch` and `qa_hold_stills` need a windowed run; headless runs
  hang or fail by design.
- Visual judgement of the new model at every zone, weather and lighting state
  is not proven; only the Meadow arrival, Meadow close-ups, one first-person
  frame and one Hollow mid-zone frame were looked at.
- The fixed-stand draw count is one stand at one resolution on this machine
  (D3D12, 1280×720); other stands and GPUs were not measured.
- No build, export, zip or version change: the shipped build still contains
  the old model until the next build pass.

## 9. Commits

- Code + docs commit: see `git log` on `godot-development` (message
  "448: rebuild the player child as a hero character from the CC0 KayKit
  Rogue").
- Docs follow-up (suite result + handoff): the commit after `ad7de5d` on
  `godot-development`.

## 10. Full clean-tree suite

`qa.ps1 -Out build/qa/448` on the tree at `ad7de5d` (447 audit docs on top of
the 448 code commit `acc6a31`; tree clean): entries=87, pass-lines=3,758,
fail-lines=0, exit=0, verdict=SUITE PASSED. Evidence: `godot/build/qa/448/
suite-summary.txt`, the 87 per-entry logs beside it, and console copy
`godot/build/qa/448-work/suite-console.log`. `guard_fixture` fails loud as
required (2 expected failures); every other entry is green, including the new
`child_model` (25 checks, 0 failures, 3 s). A copy of the summary is saved at
`godot/build/qa/448-work/suite-summary.txt`.

## 11. 449 audit corrections (19 December 2026)

Independent confirming audit `docs/qa/448-audit.md` at `c96a273`, verdict PASS
WITH CORRECTIONS. The model, rig identity, probe, suite and probes verified;
these record/credit slips are corrected here:

1. §4 table: old GLB size and SHA-256 were wrong. The pre-448 GLB at `d2cbd1b`
   (`e3fbd3f`) is 580,160 B, SHA-256 `73d2174a32a846215a35f76ec274a7b26b619c8068e0e0e238faf5e76497e48e`.
   `b4931808…` is the earlier 485,152 B blob at `79c3df1`; `272,176 B` matches
   no blob in the model's history. The same stale old hash in
   `godot/ASSET_CREDITS.md` is corrected by the audit note there.
2. §4 table: "8,083 vertices" is Blender's pre-export count (`build4.log`
   `PLAYER_STATS`); the exported GLB and the in-engine surface both have 7,965
   vertices.
3. §4 table, §4 prose and §8: the "80-triangle Icosphere helper mesh" / "the
   old stray 80-tri Icosphere draw is gone" is unsupported. Old and new GLBs
   each have 24 nodes, one mesh (`PlayerBody`), one primitive, one material and
   one texture; the old GLB is 2,807 vertices / 5,326 triangles. Archived
   before and after logs both show 1,157 objects and 896 draws at the arrival
   stand, and 159 draws at Hollow mid; no draw disappeared.
4. §6: run arm swing is 75.0° and glide reach is 0.612 m, not 75.5° and
   0.613 m; both match `focused/435.log` and the audit rerun. Jump reach
   0.535 m is correct.
5. §4: the first-person after figure 793 / 990,019 is real but not in the
   archived `after.log` (800 / 991,587 at camera z 23.15). It was rerun at
   camera z 23.04 after the 0.6 s forward walk landed differently; the body is
   hidden in first person, so the 7-draw / 1,568-primitive difference is camera
   position, not model cost.
6. §5: the probe checks all 18 clip names exist but does not assert the clip
   list has exactly 18 entries; the grip check takes the minimum over both
   tools, not the worst (435 checks the worst); it does not assert the body
   mesh is skinned or visible. The current model passes all of these; tighten
   in a later pass.
7. §7 and credits: `pack_allowlist.txt` at `c96a273` still lists the old
   palette entries (lines 637–638, 1940–1941) and not the new atlas; the
   stale `qa_player_body_still.gd` still expects the old 20-bone / <6k-triangle
   baseline. Both are open cleanup items, not defects of 448.
8. §4/§10: the archived suite counts (87 entries, 3,758 pass, 0 fail, exit 0 on
   `ad7de5d`) are correct and were reproduced exactly on `c96a273` at
   12:56:25 UTC; the doc commit moved no count.
