# 450 — Hero tools phase 2: the Starbolt and Leafwhisk rebuilt from CC0 bases

Date: 19 December 2026.
Branch: `godot-development`.
Start HEAD = origin: `c96a273` (confirmed; tree clean). Version
`godot-alpha.11.75` (kept; no build cut, no export, no seal, no zip).
Record: this file.

No zone, story, save, game-code, build or export change. `godot/player/explorer.gd`,
`explorer.tscn`, `qa_base.gd` and every threshold are unchanged. Another chat
audits 448 in its own worktree; this chat is the only writer of the main tree.

## 1. What changed

Part 1, the hero props:
- `godot/assets/models/blaster.glb` (+ `.import`) — rebuilt Starbolt.
- `godot/assets/models/leafwhisk.glb` (+ `.import`) — rebuilt Leafwhisk.
- `godot/assets/models/blaster_450_atlas.png` (+ `.import`) and
  `leafwhisk_450_atlas.png` (+ `.import`) — the 512x512 atlases Godot extracts
  from each GLB on import (`450_atlas`), committed because the `.import` files
  reference them as external resources (same convention as 448).
- `godot/tools/build_hero_tools_450.py` — new Blender 4.5.3 builder for both
  props in one run (data-accumulator mesh build, as in `build_player_448.py`).
- `godot/tools/qa/qa_450_hero_tools.gd` (+ `.uid`) — new guarded probe,
  61 checks (section 5).
- `godot/tools/qa/qa_450_views.gd` (+ `.uid`) — windowed capture script for
  stills and fixed-stand draws (not in the suite; evidence only).
- `godot/tools/qa/run_suite.sh` — one new entry `hero_tools` before
  `guard_fixture`; suite count 87 -> 88.
- `godot/tests/movement_smoke.gd` — the old "Starbolt ships its full model"
  guard counted `>= 8` mesh nodes (the old 8-mesh prop); updated to find the
  single named `StarBlaster` mesh and require 3,000-4,500 engine triangles
  (3,442 counted). Same check intent (the full prop is present), not loosened;
  the boot visibility, tool-switch and pause checks are unchanged.
- `godot/tools/qa/windows/pack_allowlist.txt` — four new lines (the two atlas
  `.ctex` cache names and the two `assets/models/*_450_atlas.png.import`);
  the old `blaster.glb` / `leafwhisk.glb` `.scn` and `.import` lines stay valid
  (same paths).

Part 2, the cleanup (commit `9a8f816`, done first):
- Allowlist: the old `player_Explorer palette.png` entries were replaced by
  `player_player448_atlas.png` (the 448 tree now also keeps the two new 450
  atlas lines above; allowlist 2,197 -> 2,201 lines with the 450 additions).
- `godot/assets/models/peaks-summit-crown.glb` (+ `.import` and cached
  `.godot/imported/peaks-summit-crown.glb-*`) removed after `grep` showed no
  references in code/scenes/probes; its two allowlist lines (586, 1937) and its
  `ASSET_CREDITS.md` bullet were removed.
- `godot/tools/build_grove_storybook.py` deleted (it still wrote the deleted
  `grove-storybook.glb`), with its credit bullet in `ASSET_CREDITS.md`.
- `godot/tools/qa/qa_player_body_still.gd` (+ `.uid`) deleted rather than
  updated: `qa_448_child_model` and `qa_448_views` replace it and cover the new
  body baseline; it was branch-only and not in the suite.

## 2. Bases and edits

Both props were reshaped to the Starlight Hollow style in Blender 4.5.3, not
exported as they come. Only the edited result ships; pack files are not
committed.

### Starbolt (`blaster.glb`)
- Base pack: KayKit Adventurers Character Pack 2.0 (FREE), CC0 1.0, Kay
  Lousberg, <https://kaylousberg.itch.io/kaykit-adventurers> (`License.txt`
  creation date 22 October 2025). Source in the approved pack:
  `C:\Users\error\freebuff\tools\cc0\kaykit-character-pack-adventurers\KayKit_Adventurers_2.0_FREE\Assets\gltf\mug_empty.gltf`
  and `smokebomb.gltf`.
- Edits: both base meshes triangulated, vertex colours dropped, UVs remapped
  into one new 512x512 atlas and repainted in the game palette (teal lacquer,
  brass, dark wood, cream, aqua starlight); mug reshaped into the housing with
  its brass hoops, smokebomb chamber into the glass starlight core on top.
  Modelled new: brass muzzle bell with dark bore and aqua glow ring, lantern
  brass cage and bail ring around the glass orb, gold star finial and star
  badges, teal leaf fins, wooden grip with leather wrap, trigger guard, rear
  cap. One mesh `StarBlaster`, one surface, one material `Starbolt atlas`.
- Muzzle contract kept: bore face at glTF z -0.656 on the axis y 0.005 (the
  runtime ring sits at z -0.655, the spark at blaster-local (0, 0.005, -0.71));
  grip point (0, -0.17, 0) lies inside the handle.
- Result: **3,442 triangles, 2,194 vertices, 1 mesh, 1 surface, 1 material,
  1 atlas 512x512**, file 100,540 bytes, SHA-256
  `3aa36a715a335026df727acc220735677f20463573a40c96e7718470d6e70cf2`;
  bounds x -0.204..0.204, y -0.384..0.289, z -0.656..0.230 (0.41 wide,
  0.67 tall, 0.89 long).

### Leafwhisk (`leafwhisk.glb`)
- Base pack: Quaternius Stylized Nature MegaKit, Standard FREE tier, CC0 1.0
  Universal, Quaternius (@Quaternius, <https://quaternius.com/>),
  <https://quaternius.itch.io/stylized-nature-megakit>. Source in the approved
  pack: `C:\Users\error\freebuff\tools\cc0\quaternius-stylized-nature-megakit\glTF\Mushroom_Common.gltf`
  and `Fern_1.gltf`.
- Edits: both bases triangulated and vertex colours dropped; mushroom cap
  scaled, rotated and cut into the leaf hat; fern fronds reshaped into two leaf
  ears and a five-blade intake fan; UVs remapped into one new 512x512 atlas and
  repainted in the game palette. Modelled new: round teal body, cream face
  mask and belly, big soft dark eyes with aqua iris, white glints and brows,
  gold beak and smile, rosy cheeks, cream/teal fur ruff, tail tufts, paws with
  gold toes, twig stem grip with teal wrap and gold bead, gold forehead star,
  cap gold rim and spots, chest aqua starlight bead. Root `Leafwhisk` + child
  `IntakeFan` (separate node so `explorer.gd` can spin it; same atlas and
  material), one material `Leafwhisk atlas`.
- Brush point kept: fan reaches glTF z -0.493, runtime particles emit at
  whisk-local (0, 0, -0.55); grip point (0, -0.16, 0) lies inside the twig
  stem.
- Result: **4,306 triangles (body 3,766 + fan 540), 2,421 vertices, 2 mesh
  nodes, 1 material, 1 atlas 512x512**, file 113,980 bytes, SHA-256
  `cc4ed09e25dcda0a1c65348879b0eb6b6c2b239c7c3132d549b0daca76041319`;
  bounds x -0.250..0.250, y -0.412..0.373, z -0.493..0.271 (0.50 wide,
  0.79 tall, 0.76 long).

## 3. Measured numbers before and after

Before = tracked models at `c96a273` (saved in `godot/build/qa/450-work/old/`),
re-imported and captured the same way. After = new models. Engine stats come
from `qa_450_views.gd` on the live nodes (windowed D3D12, 1280x720,
`--audio-driver Dummy`, `--qa-no-focus-pause`); fixed stand = Meadow arrival,
child at (0, 28), third person, HUD hidden, 12 warm frames.

| prop | state | meshes | tris | surfaces | materials | atlas | height x length |
|---|---|---|---|---|---|---|---|
| Starbolt | before | 8 | 912 | 8 | 3 | none | 0.44 x 0.29 m |
| Starbolt | after | 1 | 3,442 | 1 | 1 | 1 x 512x512 | 0.67 x 0.89 m |
| Leafwhisk | before | 12 | 2,104 | 12 | 7 | none | 2.20 x 0.68 m (raw bounds) |
| Leafwhisk | after | 2 (body + IntakeFan) | 4,306 | 2 | 1 | 1 x 512x512 | 0.79 x 0.76 m |

Fixed-stand draws at the Meadow arrival (same run, windowed):

| held tool | state | draws | prims | objects |
|---|---|---|---|---|
| Starbolt | before | 896 | 1,112,658 | 1,157 |
| Starbolt | after | 889 | 1,115,188 | 1,150 |
| Leafwhisk | before | 841 | 1,099,276 | 1,093 |
| Leafwhisk | after | 831 (first read) / 830 (re-read) | 1,100,702 | 1,083 (first) / 1,082 (re-read) |

Triple-budget verdict: draws at the fixed stand went down for both props —
Starbolt 896 -> 889 (-7, from 8 meshes/3 materials to 1/1), Leafwhisk
841 -> 831/830 (-10/-11, from 12 meshes/7 materials to 2 nodes with 1
material). The two Leafwhisk reads differ by one draw in the same run (a glow
mote/blink in the stand); both are below the before count. No second surface or
atlas was added; Leafwhisk's second surface is only the `IntakeFan` node sharing
the same single material and atlas (required for the spin in `explorer.gd`).
Prims rose with the triangle counts (Starbolt +2,530 = 3,442 - 912 exactly;
Leafwhisk +1,426 observed at the stand). First-person frames after:
Starbolt 892 draws / 1,023,409 prims, Leafwhisk 891 draws / 1,023,601 prims.
Old first-person/arrival frames are in `before/` for comparison.

## 4. Stills (gitignored, `godot/build/qa/450-work/`)

- Engine stills, after: `after/arrival-blaster.png`, `after/arrival-whisk.png`
  (arrival frame each), `after/in-hand-3p-blaster.png`,
  `after/in-hand-3p-whisk.png` (in hand, third person close-up),
  `after/first-person-blaster.png`, `after/first-person-whisk.png` (one
  first-person frame with each held).
- Engine stills, before: the same six names in `before/`.
- Blender close-ups (preview renders of the built GLBs):
  `shots450/blaster-{three-quarter,side,front,top}.png` and
  `shots450/leafwhisk-{three-quarter,side,front,top}.png`; contact sheets
  `blaster_new_sheet.jpg`, `leafwhisk_new_sheet.jpg`.
- Downscaled JPEG copies of the engine stills: `view/`.
- Logs: `before.log`, `after.log`, `probe450.log`, `probe450-before.log`,
  `focused/*.log`, `build.log`, `import.log`, `suite-summary.txt`.

## 5. Probe `qa_450_hero_tools` (new, guarded)

61 checks, 0 failures, 3 s, headless. Entry `hero_tools` added before
`guard_fixture` in `run_suite.sh`; suite entries **87 -> 88**. It never
loosens an existing check; it guards the new props:
- held and first-person Starbolt: 1 mesh, 1 surface, 1 material, albedo atlas
  square 512x512, 3,442 triangles (range 1,500-4,000), mouth at glTF z -0.656,
  bore centred on the shot axis, runtime muzzle spark within 0.08 m of the
  modelled mouth (0.054 m), grip point inside the model bounds;
- held and first-person Leafwhisk: body + `IntakeFan` (2 mesh pieces), 1
  material, albedo atlas square 512x512, 4,306 triangles (range 2,000-5,000),
  fan present, fan mouth near the brush point, grip point inside the model
  bounds;
- first-person muzzle spark at blaster-local (0, 0.005, -0.71) and gap 0.000 m
  to the camera muzzle point;
- view swap: first person shows only the held view model, the tool switch
  swaps which one shows, third person shows only the held tool in hand and
  switches back (explorer active through the swap);
- no engine SCRIPT ERROR printed during the probe (checked as a failure).

Proved guard on the old props: the same probe on the `c96a273` models fails
loud — 95 checks, 40 failures (8/12 mesh pieces, no albedo atlas, old
triangles 912/2,104, mouth z -0.146, spark 0.564 m from the mouth, etc.).

## 6. Focused probes on the new models

All green, headless unless noted:
- `qa_435_animations`: 41 checks, 0 failures (bones 22, clips 18, tool grip
  worst 0.0400 m from `hand.R`, third-person muzzle gaps 0.000 m, tools rigid,
  run arm 75.1 deg, jump reach 0.534 m, glide reach 0.612 m, `GRAB_MIN_HANG`
  0.28, crouch skew 1.000, both views).
- `qa_third_person`: 53 checks, 0 failures.
- `qa_ledge_beat`: 16 checks, 0 failures.
- `qa_237_glide`: 53 checks, 0 failures.
- `qa_wind_lift`: 25 checks, 0 failures.
- `qa_hold_grip`: 22 checks, 0 failures.
- `qa_hold_wrist`: 15 checks, 0 failures.
- `qa_448_child_model`: 25 checks, 0 failures.
- `qa_450_hero_tools`: 61 checks, 0 failures.
- `tests/movement_smoke.gd`: 0 failures (movement smoke, including the updated
  Starbolt full-model guard: 1 named mesh, 3,442 triangles).
- `tests/movement_feel_smoke.gd`: green in the suite.
- `qa_hold_stills` (windowed): 7 checks, 0 failures.
- `qa_340_crouch` (windowed): 94 checks, 0 failures.

## 7. What is not proven

- Visual judgement beyond the stills listed in section 4: the props were
  looked at in Blender close-ups, at the Meadow arrival, in a third-person
  close-up and in one first-person frame each; other zones, weather, lighting
  and angles were not looked at. In first person the Leafwhisk shows its cap,
  gold rim and fur from behind and sits large in the lower right (the runtime
  has no first-person scale for it); its face reads in the close-ups and in
  third person.
- First-person and mid-action (jump, glide, crouch, grab) visual framing of the
  props was not inspected frame by frame; those states are covered only by the
  numeric probes above.
- The runtime particle emitters for the Leafwhisk fan and the blaster muzzle
  spark are procedural and unchanged; the models only match their positions.
- Draw counts are one stand, one resolution, one GPU (D3D12, 1280x720) on this
  machine; no other stands or GPUs were measured. The Leafwhisk stand read
  varied by one draw between two reads.
- The old models had no atlas; the new atlases are 512x512 each. No build,
  export or zip was cut, so the shipped build still has the old props until the
  next build pass.

## 8. Commits

- Cleanup: `9a8f816` "450 cleanup: update the pack allowlist, drop
  peaks-summit-crown, retire the Grove storybook builder and the stale player
  still probe".
- Hero models + probe + docs: `1a78346` "450: rebuild the Starbolt and
  Leafwhisk as hero props from CC0 bases".
- Movement smoke baseline: `a8b3514` "450: update the movement smoke blaster
  guard to the single-mesh hero model" (on top of the 449 audit docs commit
  `b9ebcf3` by the audit chat).
- Suite result / handoff follow-up: this commit.

## 9. Full clean-tree suite

`qa.ps1 -Out build/qa/450` on the tree at `a8b3514` (tree clean; the 449 audit
docs commit `b9ebcf3` sits on top of the 450 code commit `1a78346` and before
`a8b3514`): entries=88, pass-lines=3819, fail-lines=0, exit=0, verdict=SUITE PASSED.
Evidence: `godot/build/qa/450/suite-summary.txt`, the 88 per-entry logs beside
it, console copy `godot/build/qa/450-work/suite-console-2.log`, and a copy at
`godot/build/qa/450-work/suite-summary.txt`. The new `hero_tools` entry is
green in the suite (61 checks, 0 failures, 3 s); `guard_fixture` fails loud as
required (2 expected failures); `movement` is green with the updated Starbolt
guard.

The first clean-tree attempt on `1a78346` (same 88 entries, pass-lines 3,818)
had one failure: `tests/movement_smoke.gd` still expected the old 8-mesh
Starbolt ("ships its full model" counted >= 8 mesh nodes). The guard was
updated to the single named `StarBlaster` mesh and its triangle budget
(`a8b3514`), verified alone (0 failures, 3,442 triangles) and then in the full
re-run above. The failed run's summary is kept at
`godot/build/qa/450-work/suite-summary-failed-movement.txt`.

## 11. 452 audit corrections (19 December 2026)

Independent audit `docs/qa/452-audit.md` at `e28a3e8`, verdict PASS WITH
CORRECTIONS. The models, probe, guard, cleanup, credits, focused probes and
clean-tree suite verified; no functional defect found. Corrections to this
record:

1. §1 line 43: the allowlist had 2,198 lines at `c96a273` and has 2,200 at
   `e28a3e8`, not 2,197 -> 2,201. Net change is +2 (+4 new 450 atlas lines,
   -2 peaks-summit-crown lines; the two old palette lines were replaced
   one-for-one). The removed peaks-summit-crown lines were old lines 586 and
   1937 as stated.
2. §3 lines 118-120: both "before" height x length figures are mesh-local
   AABB unions from `qa_450_views.gd` (it unions `mesh.get_aabb()`), ignoring
   old GLB node matrices; only the Leafwhisk row was marked raw. The old
   `StarBlaster` root carried scale ~0.86 and ~2.29 deg yaw; the old
   `Leafwhisk` root had scale 0.8; the old `IntakeFan` had translation
   (0, 0.01, -0.235). The 450 GLBs bake those transforms into geometry and
   use identity nodes, so the after bounds are both mesh-local and
   model-space. Both root pivots stay at (0, 0, 0); the new `IntakeFan`
   pivot is at the origin. Explorer.gd attachment offsets and scales are
   unchanged.
3. §3 line 140: the Leafwhisk primitive rise at the same fixed-stand read is
   +1,042, not +1,426. The 1,426 subtracts before FIXED prims (1,099,276)
   from after first STILL prims (1,100,702); same-read logs give +1,042
   (FIXED 1,099,276 -> 1,100,318; STILL 1,099,660 -> 1,100,702), and the
   audit rerun also measured +1,042.
4. §5 lines 165-171: the full list under "held and first-person" is
   asserted across both paths but not twice. The held path asserts one
   material/one atlas/square 512/triangles, mouth, bore, spark and grip; the
   first-person path re-checks mesh pieces, surfaces, atlas presence/square,
   first-person Leafwhisk total triangle range, `IntakeFan` presence and the
   muzzle local (0, 0.005, -0.71), but does not separately assert
   first-person one-material uniqueness or exact blaster triangle equality.
   All current properties pass; tighten in a later pass.
5. §6 line 189: `qa_435_animations` arm swing / jump reach / glide reach are
   run-dependent and the record mixes runs. Archived `probe435.log`:
   75.1 deg / 0.534 m / 0.613 m; archived `focused/animations.log`:
   75.0 / 0.535 / 0.612; this audit's suite run: 75.1 / 0.535 / 0.612;
   standalone rerun: 74.2 / 0.534 / 0.612. Report one run or a range
   (~74-75 deg, 0.534-0.535 m, glide 0.612-0.613 m); all pass thresholds.
