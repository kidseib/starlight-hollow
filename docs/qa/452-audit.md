# 452 — independent audit of piece 450 (hero tools: Starbolt and Leafwhisk)

Date: 19 December 2026.
Branch: `godot-development`.
Base for the audited range: `c96a273` (448 record). HEAD audited: `e28a3e8`
(450 final record commit). Audit worktree: detached at `e28a3e8`; the main
tree stayed untouched. `origin/godot-development` advanced to `eb3b2c2`
(piece 453, Mossy Puff) while this audit ran; that commit is after the
audited HEAD and is not part of 450.

No game code, probe, asset, threshold, build or export was changed by this
audit. Only this document and the §11 correction note appended to
`docs/qa/450-hero-tools.md` are committed.

Verdict: **PASS WITH CORRECTIONS**. No functional defect was found in the
game. The two models, the probe, the movement guard, the cleanup, the credits
and licence rows, all focused probes and the clean-tree suite were verified;
the record has a small set of wrong or over-broad numbers/claims, corrected in
`docs/qa/450-hero-tools.md` §11.

## 1. Commits and scope

450 commits in the audited range:

- `9a8f816` cleanup: deleted `peaks-summit-crown.glb` + `.import`,
  `build_grove_storybook.py`, `qa_player_body_still.gd` + `.uid`; changed
  `godot/ASSET_CREDITS.md` and `pack_allowlist.txt`.
- `1a78346` hero props + probe + credits + docs: `blaster.glb`,
  `leafwhisk.glb`, the two 450 atlas PNGs + `.import`, `build_hero_tools_450.py`,
  `qa_450_hero_tools.gd` (+ `.uid`), `qa_450_views.gd` (+ `.uid`),
  `run_suite.sh` (+1 entry), `pack_allowlist.txt` (+4 lines),
  `docs/licence-audit.md`, `godot/ASSET_CREDITS.md`, `docs/qa/450-hero-tools.md`.
- `a8b3514`: `godot/tests/movement_smoke.gd` guard + record update.
- `e28a3e8`: `docs/qa/450-hero-tools.md`, `HANDOFF.md`, `MISSION_STATE.md`.

Full diff `c96a273..e28a3e8`: 27 files. All files changed by the four 450
commits are within the piece's scope (above). The only other files in the
range are other pieces' docs: `docs/qa/448-audit.md` and
`docs/qa/448-child-model.md` §11 (`b9ebcf3`, 449 audit; also touched
`HANDOFF.md`, `MISSION_STATE.md`, `ASSET_CREDITS.md`), and
`docs/plans/451-zone-friends-plan.md` (`a2473b4`, 451). Nothing unexpected in
the 450 commits. `explorer.gd`, `explorer.tscn`, `qa_base.gd`, scenes, zones,
systems and thresholds are unchanged across `c96a273..e28a3e8`.

## 2. Model measurements (GLB and engine)

Own GLB parse (binary JSON chunk, node/mesh/primitive/accessor counts) and
own engine reads (`qa_450_hero_tools.gd`, `qa_450_views.gd` on the clean tree):

| measure | Starbolt GLB | Starbolt engine | Leafwhisk GLB | Leafwhisk engine |
|---|---|---|---|---|
| file size | 100,540 B | - | 113,980 B | - |
| SHA-256 | `3aa36a715a335026df727acc220735677f20463573a40c96e7718470d6e70cf2` | - | `cc4ed09e25dcda0a1c65348879b0eb6b6c2b239c7c3132d549b0daca76041319` | - |
| mesh pieces | 1 (`StarBlaster`) | 1 | 2 (`Leafwhisk`, `IntakeFan`) | 2 |
| triangles | 3,442 | 3,442 | 4,306 (body 3,766 + fan 540) | 4,306 |
| vertices | 2,194 | - | 2,421 (body 2,039 + fan 382) | - |
| surfaces | 1 | 1 | 2 | 2 |
| materials | 1 (`Starbolt atlas`) | 1 | 1 (`Leafwhisk atlas`) | 1 |
| atlas | 1 image `450_atlas`, 512x512 | 1, 512x512 | 1 image `450_atlas`, 512x512 | 1, 512x512 |
| bounds (min..max) | x -0.204..0.204, y -0.384..0.289, z -0.656..0.230 | x -0.204..0.204, y -0.384..0.289, z -0.656..0.230 | x -0.250..0.250, y -0.412..0.373, z -0.493..0.271 | x -0.250..0.250, y -0.412..0.373, z -0.493..0.271 |
| size (w x h x l) | 0.408 x 0.673 x 0.886 m | same | 0.499 x 0.785 x 0.764 m | same |

Atlas PNGs: `blaster_450_atlas.png` 8,253 B, SHA-256
`8ed042410fb4eea01cac1d8ca294c1f563c703c370e493ffeb8b98acceeabd68`;
`leafwhisk_450_atlas.png` 8,430 B, SHA-256
`ac5f52f43674ac45b9748368cd341239b77ea3484dc4bd5fd9737aa0a4f8fccf`.
Both are 512x512 RGBA and byte-identical to the PNG embedded in the GLB
(image `450_atlas`), so "extracted from the GLB" is accurate. Fresh import in
the clean worktree produced the allowlisted `.ctex` names
`blaster_450_atlas.png-0c3dacd0...ctex` and `leafwhisk_450_atlas.png-...ctex`
and the unchanged `.scn` names for both GLBs.

Old models at `c96a273` (own parse): Starbolt 36,164 B, SHA-256
`fd2dc6b7bc53a71bb7a376f8038f34d83a0c57ea055dca405fcc839230435e47`,
8 meshes / 8 surfaces / 3 materials / no texture, 912 tris, 675 vertices;
Leafwhisk 71,180 B, SHA-256
`7f5a28380a1cccd19ca7444e7a8cabfd0cdfa9bcedc145020d5887fbbe82bcd0`,
12 meshes / 12 surfaces / 7 materials / no texture, 2,104 tris, 1,369
vertices. These match the record's before row.

### Pivots and transforms

The new GLBs have identity node transforms: `StarBlaster` root at the origin;
`Leafwhisk` root at the origin with child `IntakeFan` at the origin. Engine
mesh bounds above equal the GLB bounds because the new nodes are identity.
Grip points (0, -0.17, 0) for the blaster and (0, -0.16, 0) for the whisk are
inside the bounds (probe gaps 0.030 m and 0.026 m to the nearest vertex; the
probe's bounds/contains checks pass). Muzzle/bore min z is -0.656 (-0.6558),
fan reach min z is -0.493 (-0.4928).

The old GLBs were not identity under the hood: the old `StarBlaster` root
carried a matrix with scale ~0.86 and a ~2.29 deg yaw; the old `Leafwhisk` root
had scale 0.8; the old `IntakeFan` had translation (0, 0.01, -0.235) and the
old child meshes carried their own transforms. The 450 rebuild bakes those
node transforms into geometry, so both root pivots still sit at (0, 0, 0),
but the old node matrices are gone and the `IntakeFan` pivot moved to the
origin. The record's "before" height x length figures are mesh-local AABBs
from `mesh.get_aabb()` (ignoring those node matrices); only the Leafwhisk row
is marked "(raw bounds)". The explorer attachment offsets (`explorer.gd`
lines 455-456), held scales (0.62 and 0.52) and bone `hand.R` are unchanged,
so the runtime placement contract still means the same thing. The new
`IntakeFan` still spins by `explorer.gd`'s `fan.rotate_z(...)` around local Z.

## 3. Contract, ids, paths, guard and probe

- `blaster.glb.import` (uid `uid://di5if0vyf0xdh`) and
  `leafwhisk.glb.import` (uid `uid://ct71m2n6wfj71`) are unchanged across the
  range; both GLBs still expose the named `StarBlaster` mesh and the
  `Leafwhisk` / `IntakeFan` nodes under the same holders (`Blaster`,
  `HeldBlaster`, `HeldWhisk`, first-person whisk), as the probe and
  `movement_smoke.gd` confirm. The structure under them changed as intended
  (8 blaster meshes -> 1 mesh node; 12 whisk meshes -> 2 mesh nodes).
  `explorer.gd`, `explorer.tscn` and `qa_base.gd` are byte-identical to
  `c96a273`.
- `tests/movement_smoke.gd`: the guard now finds the named `StarBlaster`
  `MeshInstance3D` and counts its index triples, requiring 3,000-4,500
  triangles (not "any single mesh under a budget", and the old 8-mesh count is
  gone). It prints `PASS: The Starbolt ships its full model (3442 triangles)`.
  The code comment `~4,114` engine triangles is wrong: engine count is 3,442
  in both the probe and the smoke log. The record's 3,442 is right.
- `qa_450_hero_tools.gd` exists (244 lines + `.uid`), is in `run_suite.sh`
  at line 101 immediately before `guard_fixture` (line 102); suite entries
  87 -> 88. Own run: 61 checks, 0 failures (standalone 4 s, suite log 3 s),
  exit 0. Checked claims: held Starbolt one mesh/surface/material/atlas 512,
  3,442 tris, mouth z -0.656, bore gap 0.021 m, spark gap 0.054 m, grip
  inside bounds and 0.030 m from a vertex; held Leafwhisk two mesh pieces,
  one material/atlas 512, 4,306 tris, fan node present, brush gap 0.057 m,
  grip 0.026 m; first-person muzzle at (0, 0.005, -0.710); view/tool swap
  visibility; SCRIPT ERROR guard is in `qa_base.gd` (lines 28-39, 115-120)
  and fails the probe; view-swap checks pass.
- First-person coverage is lighter than the "held and first-person" wording
  in §5: the first-person path re-checks mesh pieces, surfaces, atlas
  presence/square 512, first-person Leafwhisk total triangle range,
  `IntakeFan` presence and the muzzle local position, but does not separately
  assert first-person one-material uniqueness or exact blaster triangle
  equality. The held checks assert those. All current values pass.
- Old-tree negative control: own run of the same probe on a clean `c96a273`
  worktree with the old models: exit 1, 95 checks, 40 failures. Observed
  failures include 8/12 mesh pieces, no albedo atlas on every old surface,
  old triangles (first blaster mesh 308, whisk 2,104, 7 materials), blaster
  mouth z -0.146, spark gap 0.564 m, whisk brush z -0.340 / gap 0.210 m. The
  record's 95/40 and failure examples are correct.

## 4. Cleanup, allowlist and credits

Cleanup is done on disk and in the index: no
`godot/assets/models/peaks-summit-crown.glb` or `.import`, no
`godot/tools/build_grove_storybook.py`, no
`godot/tools/qa/qa_player_body_still.gd` or `.uid`, no old
`player_Explorer palette.png` / `.import`, and no references in code, scenes,
tests or tools. `pack_allowlist.txt` has no lines for those; the old
`peaks-summit-crown` lines were old lines 586 and 1937 (confirmed), the old
palette cache/import lines (old lines 638 and 1941) were replaced one-for-one
by `player_player448_atlas.png` entries, and the four new 450 atlas entries
(2 `.ctex` + 2 `.import`) are present. A fresh import in the clean worktree
generated exactly the allowlisted new cache names and no peaks-summit cache.
The new atlases and their `.import` files are present. The record's allowlist
line counts are wrong: the file is 2,198 lines at `c96a273` and 2,200 lines
at `e28a3e8`, not 2,197 -> 2,201 (net +2: +4 new lines, -2 removed lines).
`ASSET_CREDITS.md` has no peaks-summit-crown or build_grove_storybook bullets;
`grove-storybook-shrine.glb` is a different surviving asset.

Credits/licence rows (`godot/ASSET_CREDITS.md` lines 138-192 and
`docs/licence-audit.md` tail) are correct:

- Starbolt: KayKit Adventurers Character Pack 2.0 (FREE), `mug_empty.gltf`
  and `smokebomb.gltf`, author Kay Lousberg, links
  `https://www.kaylousberg.com/` and
  `https://kaylousberg.itch.io/kaykit-adventurers` (both HTTP 200), licence
  CC0 1.0 from the pack `License.txt` creation date 22 October 2025, the
  stated pack source paths exist, every edit and the new hash/size are
  listed, and the pre-450 original SHA-256 `fd2dc6b7...` is recorded.
- Leafwhisk: Quaternius Stylized Nature MegaKit Standard FREE tier,
  `Mushroom_Common.gltf` and `Fern_1.gltf`, author Quaternius (@Quaternius),
  links `https://quaternius.com/` and
  `https://quaternius.itch.io/stylized-nature-megakit` (both HTTP 200),
  licence CC0 1.0 Universal, pack source paths exist, edits and new
  hash/size listed.
- No pack files are committed; only the rebuilt GLBs and project-painted
  atlases ship. `docs/licence-audit.md` records the same authors, bases,
  licences and cleanup.

## 5. Own full clean-tree suite run

Command (from the clean `e28a3e8` worktree):

`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Godot <main>/.toolchain/Godot_v4.7.2-stable_win64_console.exe -Out <main>/godot/build/qa/452`

Result (`suite-summary.txt`): suite run `2026-12-19 14:27:54 UTC`,
`commit=e28a3e8b8d3ca1100913990f26df88f353e1d24c`, `tree=clean`,
`entries=88`, `pass-lines=3819`, `fail-lines=0`, `exit=0`,
`verdict=SUITE PASSED`. Per-entry logs: `godot/build/qa/452/*.log`;
console copy and audit copies under `godot/build/qa/452/audit/`.
`hero_tools` is green (61 checks, 0 failures, 3 s), `guard_fixture` fails
loud as expected (exit 1, 2 failures), `movement` is green with the 3,442
triangle guard. These counts match the record's §9 (which ran on `a8b3514`
with the same 88 entries); the docs/record commits after it moved no count.

## 6. Own focused probe reruns

Headless direct runs on the clean `e28a3e8` worktree (all exit 0):

| probe | result | time |
|---|---|---|
| `qa_435_animations` | 41 checks, 0 failures | 27 s |
| `qa_third_person` | 53 checks, 0 failures | 24 s |
| `qa_ledge_beat` | 16 checks, 0 failures | 15 s |
| `qa_237_glide` | 53 checks, 0 failures | 21 s |
| `qa_wind_lift` | 25 checks, 0 failures | 14 s |
| `qa_hold_grip` | 22 checks, 0 failures | 6 s |
| `qa_hold_wrist` | 15 checks, 0 failures | 14 s |
| `qa_448_child_model` | 25 checks, 0 failures | 3 s |
| `qa_450_hero_tools` | 61 checks, 0 failures | 4 s (suite 3 s) |
| `tests/movement_smoke.gd` | 0 failures; guard 3,442 triangles | - |
| `tests/movement_feel_smoke.gd` | 0 failures | - |
| `qa_hold_stills` (windowed) | 7 checks, 0 failures | 63 s |
| `qa_340_crouch` (windowed) | 94 checks, 0 failures | 59 s |

`qa_435_animations` key values in the suite run vs the standalone rerun:
run arm swing 75.1 deg / 74.2 deg; jump reach 0.535 m / 0.534 m; glide reach
0.612 m / 0.612 m; grip worst 0.0400 m; third-person muzzle gaps 0.000 m;
crouch skew 1.000; grab hang 0.267 s. Archived 450 logs have 75.1/0.534/0.613
(`probe435.log`) and 75.0/0.535/0.612 (`focused/animations.log`), so the
record's "75.1 deg / 0.534 m / 0.612 m" is a mix of runs; these values are
run-dependent, not fixed constants. All pass thresholds.

Windowed `qa_450_views.gd` reruns, own values (D3D12 1280x720, same stand):

| measure | old c96a273 | new e28a3e8 | delta |
|---|---|---|---|
| STILL arrival Starbolt | 897 draws / 1,112,874 prims / 1,158 objs | 890 / 1,115,404 / 1,151 | -7 draws / +2,530 prims / -7 objs |
| FIXED arrival Starbolt | 897 / 1,112,874 / 1,158 | 890 / 1,115,404 / 1,151 | -7 / +2,530 / -7 |
| STILL arrival Leafwhisk | 843 / 1,100,060 / 1,095 | 832 / 1,101,102 / 1,084 | -11 / +1,042 / -11 |
| FIXED arrival Leafwhisk | 842 / 1,099,660 / 1,094 | 831 / 1,100,702 / 1,083 | -11 / +1,042 / -11 |
| first-person Starbolt | 900 draws / 1,021,455 prims | 891 / 1,023,409 | -9 / +1,954 |
| first-person Leafwhisk | 902 / 1,021,399 | 890 / 1,023,601 | -12 / +2,202 |

The absolute stand counts differ by one draw (and 200-400 prims) from the
record's archived logs on both old and new sides (e.g. record 896/889 for
Starbolt vs this run 897/890), but the deltas reproduce exactly (-7 for
Starbolt, -11 fixed Leafwhisk) and the two Leafwhisk reads again differ by
one draw in the same run. Record §3's "+1,426" Leafwhisk prim rise is the
one wrong derived number: it subtracts before FIXED prims (1,099,276) from
after STILL prims (1,100,702). Same-read deltas are +1,042 in its own
archived logs and in this rerun. First-person after prims match the record
exactly (1,023,409 and 1,023,601); after draws in this run are 891/890 vs
record 892/891 (one-draw baseline variation).

## 7. Corrections to `docs/qa/450-hero-tools.md`

All are written into §11 of that file; line numbers are from `e28a3e8`:

1. Line 43: allowlist counts `2,197 -> 2,201` are wrong; actual `2,198 ->
   2,200`.
2. Lines 118-120: both "before" height x length figures are mesh-local AABBs
   ignoring old node matrices (only Leafwhisk row marked raw); old root
   matrices and `IntakeFan` offset were baked away; root pivots remain at
   origin, `IntakeFan` pivot moved to origin.
3. Line 140: Leafwhisk prim rise is `+1,042` same-read, not `+1,426` (mixed
   STILL/FIXED read).
4. Lines 165-171: first-person checks are a subset of the held checks listed
   under "held and first-person"; first-person does not separately assert
   one-material uniqueness or exact blaster triangles.
5. Line 189: `qa_435_animations` arm swing / jump reach / glide reach are
   run-dependent and the record mixes runs; suite 75.1/0.535/0.612,
   standalone 74.2/0.534/0.612, archived logs 75.1/0.534/0.613 and
   75.0/0.535/0.612.

Not record errors, but observations: `tests/movement_smoke.gd` comment
mentions "~4,114" engine triangles (actual 3,442); the guard's numeric range
is 3,000-4,500 around the real 3,442, named mesh.

## 8. Proved and not proved

Proved: both rebuilt GLBs' real counts, bounds, pivots, hashes, atlases
(embedded and byte-identical external PNGs) and engine reads; unchanged
import UIDs, node names/paths, bone, seat offsets and explorer code; tightened
`StarBlaster` guard; `qa_450_hero_tools` placement, 61/0 run and 95/40
exit-1 old-tree failure; cleanup on disk/index/allowlist/credits; credit and
licence rows with live links and pack source files; out-of-scope diff
attribution; own clean-tree suite (88/3819/0/exit 0 at 14:27:54 UTC on
`e28a3e8`); all named focused probes and windowed probes; own before/after
draw reruns.

Not proved: visual quality/judgement beyond the archived stills (the stills
exist under `godot/build/qa/450-work/`, but this audit did not review images);
rebuild reproducibility (the Blender builder was not re-run); the cause of
the one-draw/one-object stand variation; draw counts on other stands,
resolutions or GPUs; hardware FPS; first-person/mid-action visual framing;
the Windows export pack or shipped build (no build/export/zip was cut in
450, so the shipped build still carries the old props until the next build
pass); controller/touch/child playtest.

## 9. Verdict

**PASS WITH CORRECTIONS** — no functional defect in the game. The record's
core measurements, model/probe/guard/cleanup/credits claims and suite result
are sound; the corrections are the allowlist line counts, the Leafwhisk prim
delta, two over-broad/run-mixed record statements, and the raw-bounds /
pivot-transform clarification.

## 10. Owner follow-up

- The corrections are appended in `docs/qa/450-hero-tools.md` §11; merge that
  docs commit (rebased on current `origin/godot-development`, which now has
  piece 453).
- Optional later hygiene: fix the `~4,114` comment in
  `godot/tests/movement_smoke.gd`; consider strongly checking first-person
  material/triangle equality in `qa_450_hero_tools.gd`.
- No assets, probes, thresholds or builds were changed by this audit.
