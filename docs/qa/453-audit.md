# 455 — independent audit of piece 453 (Mossy Puff rebuild)

Date: 19 December 2026.
Branch: `godot-development`.
Audited HEAD: `7566e70` (453 final record commit). Range base: `e28a3e8`.
Audit worktree: detached at `7566e70` under `godot/build/qa/455-work/tree`
(removed after the docs commit); the main tree was left untouched. Origin
advanced to `90dec68` (pieces 454a/454b) while this audit ran; those commits
are after the audited HEAD and are not part of 453.

No game code, asset, probe, suite entry, threshold, build or export was changed
by this audit. Only this document and the §11 correction note appended to
`docs/qa/453-mossy-puff.md` are committed. Evidence is kept in
`godot/build/qa/455/` and `godot/build/qa/455/audit/` (gitignored).

Verdict: **PASS WITH CORRECTIONS**. No functional defect was found in the
game: the rebuilt GLB, builder, runtime contract, retired files, probe and
clean-tree suite all hold. Two record-keeping numbers are wrong (the old
file's total triangle/vertex count and Run 1's pass-line count), and one
recorded draw-call variation has no supporting log; they are corrected in
`docs/qa/453-mossy-puff.md` §11.

## 1. Commits and scope

453's code commit is `eb3b2c2` (18 files): GLB, atlas + `.import`, builder,
`creature.gd`, `meadow.gd`, `meadow.tscn`, probe + `.uid`, views script +
`.uid`, `run_suite.sh` (+1), allowlist (2 lines replaced), `ASSET_CREDITS.md`,
`docs/licence-audit.md`, and the retired alpha 8 files. `88a9f73` adds the
record; `7566e70` updates it with Run 2. `ef4c4ab` (452 audit docs) sits in
the range from another piece. Nothing unexpected is in `eb3b2c2`; no other
game code, content id, save key, probe threshold or export artifact changed.

## 2. GLB, engine read and builder

Own parse of the GLB JSON chunk (`audit/parse.log`) and own engine probe runs
(`audit/probe-new.log`, `audit/probe-old.log`, suite `mossy_puff.log`):

| measure | Old at `e28a3e8` | New at `7566e70` |
|---|---|---|
| File bytes | 1,004,660 | 119,180 |
| SHA-256 | `1f9d37a548d018e7417314c10e0871e66bcf9d03144c271f129c78cd63309cbb` | `213db3af37ac626400de5ac711b5d2c1c645350cf3cabde14b89741c784014e9` |
| Nodes / meshes | 8 / 8 | 1 / 1 (`Body`) |
| Triangles | **42,232 total** in 8 meshes; `Body` is 32,872 | 4,906 (GLB accessors and live `Body` mesh) |
| Vertices | **23,245 total**; `Body` is 17,873 | 2,671 (GLB accessor; builder pre-export prints 2,753) |
| Materials / images / textures | 1 / 0 / 0 | 1 (`MossyPuff atlas`) / 1 / 1 |
| Atlas | — | embedded PNG `atlas`, 2,858 B, 256x256, SHA-256 `d25748291101e155634cd835b2556915ebfdf5e20f69838c505ed18701e60b8a` |
| Live Body AABB | 0.654 x 1.071 x 0.632 at y -0.320 | 0.976 x 1.140 x 0.886 at y 0.000 |

Old per-mesh breakdown: `Body` 32,872 tris / 17,873 verts; `Belly` 1,520 /
859; `ArmL`, `ArmR`, `FootL`, `FootR`, `Tail` 960 / 559 each (4,800 / 2,795);
`Tuft` 3,040 / 1,718; totals 42,232 tris / 23,245 verts. The old `Body` mesh
sits at node translation y 0.4 with local bounds min y -0.320; the whole old
model's world AABB is about 0.904 x 1.176 x 0.784 m. The record's table row
"Triangles (GLB accessors / live Body mesh) | 32,872" and "GlTF vertices |
17,873" are `Body`-only figures, not the old GLB total; the note at lines
78-80 is wrong (see §11 correction 1).

New GLB parse: one `Body` node, one mesh, one primitive, one material
`MossyPuff atlas` with `baseColorTexture`, image `atlas` 256x256; accessor
bounds x -0.488..0.488, y 0.000..1.140, z -0.439..0.447 (0.976 x 1.140 x
0.886 m); soles at y 0.000. The committed `mossy_alpha10_atlas.png` is
2,858 B, 256x256 and byte-identical (same SHA-256) to the PNG embedded in the
GLB. A fresh import in the worktree generated the allowlisted cache names
`mossy_alpha10.glb-563ddafe...scn` and
`mossy_alpha10_atlas.png-ee8c04c6...ctex`; no `mossy_alpha8` cache appeared.

Builder rerun: ran `blender.exe -b -P godot/tools/build_mossy_453.py` in the
worktree (`audit/builder.log`). Exit 0; it printed `MOSSY453_STATS tris=4906
verts=2753 bounds=[-0.488..0.488, -0.447..0.439, 0.000..1.140]` (Blender
Z-up; front is -Y) and exported a byte-identical GLB, SHA-256 `213db3af...`.
The builder uses the three named Quaternius pack pieces (`Mushroom_Common.gltf`
cap, `Plant_7.gltf` leaves, `Bush_Common_Flowers.gltf` `Leaves_NormalTree`
cards); all three source files exist in the approved CC0 pack on disk, whose
`License_Standard.txt` states CC0 1.0 Universal / @Quaternius.
`ASSET_CREDITS.md` (piece 453 entry) and `docs/licence-audit.md` name the
pack, author, licence, source path, all three reused pieces and every edit,
plus both hashes; they cover the reused pieces.

## 3. Contract, ids, paths, rig, glow, placement, share

Source diff and own probe (46 checks, 0 failures, exit 0; `audit/probe-new.log`)
agree with the record:

- `content.json` is unchanged; every id/path remains (`meadow-sunbeam-mossy`,
  `creature-intro-44a7651a`, `mossy-home`, the caption string, the first
  sunbeam row at (-7.8, 15.2)). `creature.gd` still maps kind `mossy` to
  `res://assets/models/mossy_alpha10.glb`.
- `creature.gd`: `KINDS.mossy` gains only `"iris": "#5fd6c6"`; each eye has
  four parts (sclera, iris, pupil, glint), 2 eyes/pupils/brows and a
  five-segment mouth; face anchor (0, 0.90, 0.02) unchanged; the one-mesh
  sculpt has no `head` or arm children and `_pose_face` guards the wave with
  `arms.size() > 1`. `_body_has_atlas` keeps the baked atlas and skips the
  flat overrides; the guardian has no atlas, so its clay path is unchanged.
- Live rig: `Body` mesh 4,906 tris, 1 surface, 1 material with one 256x256
  albedo atlas, `material_override == null`; AABB 0.976 x 1.140 x 0.886 at
  y 0.000.
- Glow: `#fff0c2`, range 1.9 at (0, 0.52, 0.24); energies 0.12 calm / 0.34
  happy / 0.00 scared; happy mood still opens the mouth (1.25 y scale).
- Meadow: `mossy` is a plain `Node3D` marker `MossySpot` created in `_ready`
  at the old authoring spot (-22, -0.79, 8) with the hidden blob shadow; it is
  not a `MeshInstance3D` and carries no old mossy mesh. `meadow.tscn` has no
  `Mossy` node or `mossy_alpha8` ext_resource (load_steps 12 -> 11).
- `mossy_creature` setup/placement/rotation/mood, rescue trigger, `mossy_home`
  (4.60, ground, 9.40), `_hub_objects()`, `mossy-home`, caption and
  `MOSSY_FACT` are unchanged in source; probe reports at
  (-7.80, -0.96, 18.00), rot_y 3.14, mood 2 (`SCARED`), home (4.60, 9.40),
  zap target box 2.00 x 1.65 x 2.00 as a child of the creature at y 0.68
  (layer 2 in the probe run), `MossySpot` marker, voice clip shipped and
  catalog-loaded, caption exact.
- BonkBuddy share: `fun_pass.gd` still calls `setup("mossy")` and
  `scale = Vector3.ONE * 0.72`; the probe's second mossy rig shares
  `body.mesh` with Mossy and measures 0.703 x 0.821 x 0.638 m, inside the
  1.25 m target on every axis.

## 4. Retirement and allowlist

In `eb3b2c2`: `godot/assets/models/mossy_alpha8.glb` (181,312 B) and its
`.import` are deleted; `godot/tools/build_mossy.py` is deleted; `meadow.tscn`
removes the hidden `Mossy` instance and `mossy_alpha8` ext_resource; the
allowlist replaces the alpha 8 imported `.scn` and `.import` lines with
`mossy_alpha10_atlas.png` `.ctex` and `.import` lines (line count stays
2,200; `mossy.glb` lines stay; no duplicates). No active code, asset, scene or
allowlist reference to `mossy_alpha8.glb` / `tools/build_mossy.py` remains
(only comments, the probe's retirement checks, credits/licence prose and
historical records/plans).

`check_pack.ps1` runs here, but the newest exported EXE is
`godot/build/windows-11.75-final/StarlightHollow.exe`, which predates 450 and
453; against the 453 allowlist it refuses with 8 unexpected and 8 missing
entries (old alpha 8 plus 448/450 items on one side, new 448/450/453 atlas
entries on the other; `audit/check_pack-pre453.log`). No post-453 EXE was
built (453 cut no build; this audit cut none), so the new allowlist has not
been checked against a packed EXE. Its new cache names do match a fresh
import.

## 5. Probe and negative control

`qa_453_mossy_puff.gd` has 46 `_check` calls; `run_suite.sh` has
`mossy_puff` immediately before `guard_fixture` (lines 102-103), and the
suite reads 89 entries. Own new run: `46 check(s), 0 failure(s), 3 s`, exit
0. Own old-model control: replaced the worktree GLB with the old file from
`e28a3e8`, removed the old `.scn`/`.md5` cache for the GLB and reimported;
the same probe reports `46 check(s), 12 failure(s), 3 s`, exit 1, with the
same 12 failed checks as `453-work/before/probe-old.log` (one mesh node, one
surface, one material, embedded atlas, atlas sampling, GLB triangle range,
soles y=0, live material/atlas, override, live triangle range, live height,
extra body-part nodes). The probe reads `meshes[0]`/the `Body` mesh, which is
why it prints 32,872 for the old file; the old file as a whole has 42,232
(see §2 and correction 1).

## 6. Full clean-tree suite

Harness: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Godot ...\.toolchain\Godot_v4.7.2-stable_win64_console.exe
-Out ...\godot\build\qa\455` from the clean worktree at `7566e70`.

Own result (`godot/build/qa/455/suite-summary.txt`):

```
suite run 2026-12-19 16:04:00 UTC
commit=7566e700b64ea344d30d36d523b9c6113fb14943
tree=clean
entries=89
pass-lines=3865
fail-lines=0
exit=0
verdict=SUITE PASSED
```

All 89 per-entry logs are beside the summary; the console copy ends
`suite_ps_exit=0`. `mossy_puff` is `ok (0 failures)` (46 checks, 0 failures,
4 s in the suite log); `guard_fixture` is `ok (expected loud crash: exit=1
failures=2)`; `island_hours` is `ok (0 failures)` and prints "Every Cove
friend keeps its animated root and batches its pieces (got 4 of 4)".
No functional failure occurred. This matches record Run 2 (`88a9f73`) except
that the audit ran on `7566e70`; Run 1's summary file records
`pass-lines=3865`, not the record's 3,965 (correction 2).

## 7. Fixed-stand draws: what reproduces

Archived `godot/build/qa/453-work/before/views.log` and `after/views.log`
(lines 68-70, 72-74) contain exactly the values in the record's §5 table:

- Third person: old draws 442, prims 802,700, objects 577; new draws 435,
  prims 805,516, objects 570 -> draws -7, objects -7, prims +2,816
  (+0.3508 %, reported +0.35 %).
- First person: old draws 556, prims 840,332; new draws 542, prims 841,114
  -> draws -14, prims +782 (+0.0931 %, reported +0.09 %).
- Both logs show the fixed stand coordinates and AMD Radeon Graphics D3D12
  adapter; the code in `qa_453_views.gd` sets that stand and hides the HUD.
  The archived numbers and percentages reproduce exactly.

Not reproducible from the stored evidence: the claim that repeated runs in
the same session varied by ±3 draw calls. Only one before/after `views.log`
pair is under `453-work`; no repeat-run log exists there. These are also
453's logs, not an independent re-measurement by this audit (no windowed
capture was rerun while 454 used the main tree). The candidate cause for the
small primitive rise (+2.8k of 0.8M) remains explicitly a candidate, not a
measurement.

## 8. Old triangle count and the plan figure

The old `mossy_alpha10.glb` at `e28a3e8` in git measures **42,232 triangles
and 23,245 vertices** across its 8 meshes; the plan's breakdown (`Body`
32,872 + `Belly` 1,520 + five 960-tri limbs + `Tuft` 3,040) is exact. The
plan's 42,232 is right. `docs/plans/451-zone-friends-plan.md` needs no number
correction and was not edited. The record's 32,872 is only the `Body` slice
that the probe and live `Body` rig read; its statement that the old file
"measures 32,872 triangles in 8 meshes by index accessors" is false
(correction 1). `ASSET_CREDITS.md` and the builder docstring already use
42,232 consistently.

## 9. The `island_hours_smoke.gd:773-777` trap

At `7566e70`, lines 773-777 sit inside the `if zone == "cove"` block
(line 627) and loop over `game.island.friends`, asserting each Cove zone
friend has `static_batch_nodes` meta ("Every Cove friend ... got 4 of 4").
Mossy is the Meadow's `mossy_creature` from `meadow.gd`, not one of
`IslandRuntime.friends`; `StaticGeometryBatch.merge_group` returns early
below two sources; 453 did not touch the batcher or the Cove friends. The
trap is **not exercised** for Mossy by this change. The green `island_hours`
entry proves only that the four Cove friends still batch as before; it does
not protect or test the rebuilt Mossy. The plan predicted the same assertion
would need re-baselining when zone Puffs become one-mesh (done later in 454,
after this audited HEAD).

## 10. ROUTE_RUN items

`qa_340_crouch.gd`, `qa_388_grove_speech.gd` and `qa_fun_pass.gd` are not in
`run_suite.sh` and are route recordings without a pass/fail verdict line;
453 did not complete them by hand (the archived focused log shows crouch
timed out, exit 124). The record's "not completed by hand" is accurate.
Automated nearby coverage in the full suite is: `opening` (three vines,
holding the Leafwhisk frees Mossy, zappable after rescue, first sunbeam),
`mossy_puff` (face rig, glow, share, placement), `third_person`, `animations`
(crouch blend and held tool), `hint_prompt` and `look_cuts` (Meadow crouch
pickup), and `first_sixty`/`game_feel` (fun pass). That is not a substitute
for playing those routes or watching the rescue/voice by hand.

## 11. Proven, not proven

Proven by this audit's files/commands:
- New GLB structure, 4,906 engine triangles, 256x256 embedded atlas, hash,
  bounds; builder rerun reproduces the same GLB byte-for-byte; reused pack
  pieces exist and are credited/licenced; contract/id/path/collider/glow/
  rescue/caption/voice/mossy_home/face-rig/BonkBuddy/MossySpot checks pass;
  old alpha 8 files and active references are retired; fresh import names
  match the 2,200-line allowlist.
- Probe 46/0 new, 46/12 old with exit 1; 46 checks and placement before
  `guard_fixture`; own clean-tree suite 89 entries, 3,865 pass lines, 0 fail
  lines, exit 0, `SUITE PASSED` on `7566e70`.
- Old GLB totals 42,232 tris / 23,245 verts; plan 42,232 is correct.
- Fixed-stand table values and percentage arithmetic reproduce from the
  archived logs; `island_hours` lines 773-777 do not cover Mossy.

Not proven / not measured here:
- Cold-start or current live draw calls, frame time, GPU/VRAM; the fixed-stand
  numbers are 453's archived logs; the ±3 repeated-run spread has no log.
- A post-453 packed EXE for `check_pack.ps1` (no build cut).
- Hand-played rescue animation, voice happy path, `ROUTE_RUN` recordings, or
  independent visual review of the stills; windowed studio not rerun.
- Any effect of the later 454 commits on 453's allowlist/suite; they are
  after the audited HEAD.

## 12. Corrections to `docs/qa/453-mossy-puff.md`

Appended as §11 there:

1. Old `mossy_alpha10.glb` is 42,232 tris / 23,245 verts in 8 meshes; 32,872
   tris / 17,873 verts is `Body` only. Correct §2 rows 68-69 and note 78-80,
   §3 line 115, §8 lines 249-250 and handoff 265-266; the plan's 42,232 is
   correct and needs no change.
2. §6 line 184: Run 1 `pass-lines` is 3,865 (not 3,965); the archived
   `suite-summary-run1-dirty.txt` says 3,865.
3. §5 lines 166-168: the ±3 repeated-run draw variation has no archived log;
   only one before/after pair exists. The logged reductions/deltas remain
   reproducible; mark the ±3 as unrecorded.

## 13. Verdict

**PASS WITH CORRECTIONS.** No functional defect found. The rebuilt model,
builder, runtime contract, retirement, probe (including negative control) and
clean-tree suite pass; only the recorded old-file triangle/vertex totals and
Run 1 pass-line count need correction, plus the unsupported ±3 draw-variation
note.
