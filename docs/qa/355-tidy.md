# 355 — tidy pass: five small stale and wrong things fixed

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD: `22ab368` (audit record only, origin equal), tree clean, version
`godot-alpha.11.67`.  
Commits: `65dbf3d` (item 1), `355f9ce` (item 2), `4af7bd4` (item 3),
`472f7e5` (item 4), `e287d3c` (item 5), then this record commit on top.

No version bump, no export, no seal folder touched. No art, game value, gate,
fog or exposure ceiling, pickup, story, input or movement change. The only
game-tree code change is `godot/world/qa_draw_groups.gd`, a measurement-only
helper that play never loads. `godot/VERSION` is still `godot-alpha.11.67`;
`godot/project.godot` and the earlier audit records
(`docs/qa/351-zone-read.md`, `docs/qa/352-audit.md`, `docs/qa/354-audit.md`)
are byte-unchanged across `22ab368..e287d3c`.

## 1. Wrong sentence in the 353 record — fixed

**What was wrong.** `docs/qa/353-grove-fix.md` §1 said the Grove's mushroom and
petal builders "make every random draw exactly as before and then return before
creating any node or material". That is inexact: the 354 audit (record accuracy
note 1) read the code and found the builders still create temporary resources
before the discard return.

**What the code does** (`godot/world/storybook_scenery.gd`):

- `_build_mushrooms()` creates the cylinder and sphere meshes, a 22-instance
  stem `MultiMesh` and a 22-instance cap `MultiMesh`, fills all transforms and
  colours, then `if _discard_layers: return` before `MultiMeshInstance3D.new()`,
  the material assignments and `add_child()`.
- `_build_petals()` creates a `PlaneMesh`, one `StandardMaterial3D`, and a
  180-instance petal `MultiMesh`, fills them, then `if _discard_layers: return`
  before `MultiMeshInstance3D.new()`, `node.material_override = surface` and
  `add_child()`.

**What changed.** Only the wording of that one sentence in
`docs/qa/353-grove-fix.md`: it now says the builders make every random draw
exactly as before, still create their temporary meshes and `MultiMesh`
resources (and `_build_petals()` one `StandardMaterial3D`), then return before
creating or attaching any node or attaching any material; those temporary
resources are dropped and freed on return. The Grove adds no attached
tiny-mushroom or petal nodes or materials. Every number in the record is
unchanged.

## 2. Stale comment in `godot/world/meadow_world.gd` — fixed

**What was wrong.** The comment above `arch_point()` (old lines 1526–1530, the
last part on 1529–1531) was written in 228 (`1652d07`) and still described the
old far bank: "a timber arch over the path through it … only the two posts
collide, at 2.20 m either side of the line". The 334/347/337 code below it
builds something else.

**What the code builds** (`_bridge_read`):

- five pale stone slabs stepping out of the far deck
  (`far_end - along * (0.80 + 0.74 * i)`, `i` 0–4, `Scenery.column` stone);
- a gate at `arch = far_end - along * 2.6` with two pale stone posts at
  `across * (±2.45)` m, 4.35 m tall, each with a base and warm lamp orb, a
  stone beam `BridgeGateBeam` at ground + 4.25 m, an ochre banner with a cream
  band, a timber crest mast with two flags, two streamers, a warm crest orb
  named `BridgeCrestOrb` with a halo ring and a finial;
- the warm lantern `BridgeArchLantern` at ground + 3.45 m, hung under the beam,
  with an `OmniLight3D` `BridgeArchLight` at ground + 2.55 m and a warm ground
  pool;
- no collider on any gate piece: the only bridge body is `PondBridgeDeck`,
  which carries the deck and two ramp shapes owned by `_build_pond_bridge()`.

**What changed.** Comment only, no code line: the old far-bank paragraph now
names the five pale stone slabs, the two pale stone posts at 2.45 m either
side, the stone beam, banner, crest and warm lantern hung under the beam, and
says the gate adds no collider while only the deck body collides. The
`arch_point()` owner note and the function are unchanged.

## 3. Pre-existing `SCRIPT ERROR` in `qa_draw_groups.gd:79` — fixed

**Cause.** `godot/world/qa_draw_groups.gd` `_variant_key()` read
`item.mesh.surface_get_format(0)` for every facing mesh with a surface. That
method exists on `ArrayMesh`, not on the primitive mesh classes, so a
`CylinderMesh` made Godot print, 12 times in a windowed run:

```text
SCRIPT ERROR: Invalid call. Nonexistent function 'surface_get_format' in base 'CylinderMesh'.
```

The call comes from `Meadow._warm_hidden_views()` (`godot/world/meadow.gd:725`),
which calls `QaDrawGroups.variant_report(self, warm_camera)` for the two warm
turn poses; six facing `CylinderMesh` instances per pose give 2 × 6 = 12 lines.
This was present before 355 and is not caused by current work.

**Fix.** In `_variant_key()`, read the surface format only when
`item.mesh is ArrayMesh`; a primitive mesh keeps format 0. No log is
suppressed, no reporting is removed: `variant_report()` still runs and prints
its `PERF warm turn_pose … variants=… keys=…` line, and `ArrayMesh` keys carry
the same `:fmt<N>` suffix as before.

**Before/after evidence** (one windowed `qa_340_crouch` run each, same
scenario, windowed `qa.ps1`, logs in gitignored `godot/build/qa/`):

| Run | Tree | Log | Result | `SCRIPT ERROR` lines |
| --- | --- | --- | --- | ---: |
| Before | clean `22ab368` | `godot/build/qa/355-before/qa_340_crouch.log` | `QA qa_340_crouch: 94 check(s), 0 failure(s), 35 s`, exit 0 | **12** |
| After | clean `e287d3c` | `godot/build/qa/355-after/qa_340_crouch.log` | `QA qa_340_crouch: 94 check(s), 0 failure(s), 35 s`, exit 0 | **0** |

Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/355-before -Scenario
tools/qa/qa_340_crouch.gd` (same with `-Out build/qa/355-after` after the
fix). The full suite's 75 logs on `e287d3c` also hold 0 `SCRIPT ERROR` lines
and 0 `surface_get_format` lines.

## 4. Stale host number in `MISSION_STATE.md` — fixed

**What was wrong.** The 349 checkpoint in `MISSION_STATE.md` (line 5; reported
as line 3) said "zero frame cost (8 runs, host load 11–31%)". The eight 349
perf logs hold 40 host CPU readings: run-start plus before/after each of two
stands for before-a..d and after-a..d. Their real range is **11–40%**: the
11% low appears three times, and the single 40% reading is the before-b
run-start in `godot/build/qa/349-before-b/qa_347_bridge_perf.log`. The 349
record itself already noted the 40% run-start sample
(`docs/qa/349-bridge-cleanup.md` §4, "one run-start sample, before-b, logged
40%").

**What changed.** Docs only: the 349 checkpoint line now reads "8 runs, host
load 11–40% across the run-start and stand readings in the eight `QA347_HOST`
logs; the 40% is the before-b run-start, `docs/qa/349-bridge-cleanup.md` §4".
It names where the number came from. No other number on the line changed.

## 5. Build checklist gaps — fixed

**What was wrong.** `docs/BUILD-CHECKLIST.md` said "The guard counts the logs;
it does not read them, so a full forged folder still passes", and rule 6 said
only "`version_stamp.log` in the folder — present and 0 `FAIL`". Both missed
what `build.ps1`'s `Assert-Gate` actually reads today:

- it counts the gate folder's `*.log` files against `entries=` **and** sums
  their `^PASS` lines, which must equal `pass-lines=` and be greater than zero
  (since 332);
- it reads `version_stamp.log`: its `^FAIL` count must be 0 **and** its last
  `Version stamp smoke: N failure(s)` line must exist with `0` failure(s)
  (since 315, `8610b8b`).

**What changed.** Docs only, two places in `docs/BUILD-CHECKLIST.md`:

- Rule 6 now reads: `version_stamp.log` in the folder: its `^FAIL` lines and
  its last `Version stamp smoke: N failure(s)` line → present, 0 `FAIL`, and
  the smoke line reads `0 failure(s)` — 315.
- The forged-folder rule now says the guard counts the logs, reads their
  `^PASS` lines against `pass-lines=` (since 332), and reads
  `version_stamp.log`'s `^FAIL` lines and `Version stamp smoke: N failure(s)`
  line; it does not read the other logs' contents, so a full forged folder
  that matches those lines still passes.

No guard code changed. Left for another piece, out of this brief:
`docs/qa/315-guard-holes.md` still says "The logs are counted, not read … 
`pass-lines=` is still an unverified string", which the 332 pass-line read has
since superseded.

## Checks and suite totals

- Windowed `qa_340_crouch` before/after: 94 checks / 0 failures / exit 0 both
  times; `SCRIPT ERROR` 12 → 0 (table in §3).
- Full suite on clean committed tree `e287d3c` (`godot/tools/qa/windows/qa.ps1
  -Out build/qa/355-suite`, no `-Scenario`): `suite-summary.txt` in
  `godot/build/qa/355-suite/` reads

  ```text
  suite run 2026-12-16 07:53:10 UTC
  commit=e287d3cf8a1b96e8330dbe9291cf896e49c2eac2
  tree=clean
  entries=75
  pass-lines=3459
  fail-lines=0
  exit=0
  verdict=SUITE PASSED
  ```

  Background process exit 0. Recount of the 75 `*.log` files: **75 logs,
  3,459 `^PASS`, 0 `^FAIL`**, 0 `SCRIPT ERROR` lines. Subtotals: `art_style`
  44/0, `game_feel` 43/0, `reachability` 128 PASS / 0 FAIL with
  `REACH327_SUMMARY taken=126/126 failures=0`, `bridge_cross` 8/0
  (`CROSS along_start=7.0 along_end=-6.0 frames_on=76 y_min=-1.61 y_max=-1.26
  lateral=0.03 step=0.10 cam_jump=0.04 fell=false`), `ground_sites` 50/0,
  `version_stamp` 9/0 (`Version stamp smoke: 0 failure(s)`).
- Suite counts did not change from 353/354: 75 entries and 3,459 pass lines.
- `qa_340_crouch` is not a suite entry; it was run separately as `-Scenario`
  (94/0 in both runs).

## Could not prove

- No child or human read of any change; this is a text, comment and helper
  fix, not a visual or playtest change.
- Item 3 is proven on one windowed scenario (`qa_340_crouch`) before and after,
  plus 0 `SCRIPT ERROR` lines across the 75 after-suite logs. No other
  windowed scenario was re-shot for before/after counts, and the suite logs
  do not exercise every windowed path.
- Item 4's range comes from the 40 host readings already saved in the 349 logs;
  no new 349 perf runs were made. The readings span run-start and stand samples
  and one host; they are not a claim about another machine.
- No guard refusal was re-run for item 5 (no guard code changed); the checklist
  wording was checked against `godot/tools/qa/windows/build.ps1` lines 80–120
  and commit `8610b8b`.
- No export, packed build, seal or version bump was made, by brief.
