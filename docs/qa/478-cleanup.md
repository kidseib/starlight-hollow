# Piece 478 — three cleanups: storage scratch folder, keeper comment, PaperBoat owner warning

Date: 20 December 2026. Branch `godot-development`, start HEAD = origin
`24c221330d1ebe8d68c0e79d544e9402eec8a067`, tree clean. Code commit for the
three fixes: `329f4886c6795cccaaf7d2c87eeff9ff0905b77f`. No game behaviour,
asset, position, id, save key, voice or number changed. Every check below ran on
the user's Windows machine with the portable Godot 4.7.2 console EXE.

## 1. Flaky test `godot/tests/storage_paths_smoke.gd`

**Before:** line 4 was `var base := "user://storage-paths-%d" %
Time.get_ticks_usec()`. That is engine start time, not a unique id, and the test
never deleted the folder (its old end line called `DirAccess.remove_absolute` on
a non-empty folder, which leaves it in place). The 477 audit saw 4 of 34 checks
fail in a suite run because the run reused leftover folder
`user://storage-paths-201577/` from 11 December 2026. 575 such folders were left
in the user data folder.

**After:**

- lines 8–9: `const SCRATCH_MARKER := "storage-paths-smoke-478"` and
  `var base := "user://%s-pid%d" % [SCRATCH_MARKER, OS.get_process_id()]`.
  A fixed marker plus the process id cannot collide with another run.
- line 21: `_run()` empties any leftover `base` before it starts (guards a
  reused process id).
- line 119: the test removes `base` at the end.
- lines 16–17: `func _finalize()` calls `_remove_tree(base)`, so the folder is
  removed on an early quit too.
- lines 124–138: new recursive helper `_remove_tree(path)` removes files and
  sub-folders.

Two back-to-back headless runs on the fixed tree
(`godot/build/qa/478-work/storage_1.log`, `storage_2.log`):

| Run | Result | PASS | FAIL | Exit | Tail line |
|---|---|---|---|---|---|
| 1 | pass | 34 | 0 | 0 | `Storage paths smoke: 0 failure(s)` |
| 2 | pass | 34 | 0 | 0 | `Storage paths smoke: 0 failure(s)` |

Each log has one `ERROR` line, `Could not create directory:
.../readonly-install/data/saves` — that is the test's own deliberate unwritable
install simulation, unchanged. After both runs, 0 folders named
`storage-paths-smoke-478-*` remain in the Godot user data folder. In the full
suite run, `storage_paths` passed with 34 PASS, 0 FAIL lines.

## 2. Stale comment `godot/world/adventure/zone_lantern.gd:58`

- **Before:** `## 474: optional visual-only keeper beside the lantern (Meadow only today).`
- **After:** `## 474: optional visual-only keeper beside the story lantern in Meadow, Grove and Hollow.`

Comment text only. No code line in `zone_lantern.gd` changed.

## 3. Repeated warning "will make owner ... inconsistent" for PaperBoat

**Before:** every zone build printed one engine warning per boat find, for
example in `godot/build/qa/470-work/island_hours.log:676`:
`WARNING: Adding 'MoonPaperBoat' as child to '@Node3D@10819' will make owner
'paper-boat' inconsistent. Consider unsetting the owner beforehand.`
The 471 audit found it in 12 suite logs. Cause: the detached model kept
`owner` = the instantiated scene root.

**After:** `godot/world/adventure/island_runtime.gd:4268` sets
`model.owner = null` immediately before `treasure.add_child(model)` (with a
two-line comment at lines 4266–4267). Nothing else in the boat branch changed:
same `PaperBoat` / `MoonPaperBoat` selection, same `position = Vector3.ZERO`,
same find node, position, spin and pickup code.

Fresh zone build logs on the fixed tree (`godot/build/qa/478-work/`):

| Log | Runs | PASS | FAIL | Owner warnings |
|---|---|---|---|---|
| `island_hours.log` (`tests/island_hours_smoke.gd`) | exit 0 | 290 | 0 | 0 |
| `hollow_chapter.log` (`tests/hollow_chapter_smoke.gd`) | exit 0 | 62 | 0 | 0 |

`hollow_chapter` printed `PASS: The Hollow chapter builds hollow-paper-boat`
and `PASS: The player finds hollow-paper-boat at its authored spot`.
All 91 suite logs in `godot/build/qa/478-cleanup/` contain 0 lines with
`will make owner inconsistent`.

Own headless probe on the fixed tree (`godot/build/qa/478-work/boat_probe.gd`,
log `boat_probe.log`, exit 0, `BOAT_PROBE_DONE errors=0`; not in the suite),
after setting the Words and Hollow stars so the second-run Words boat appears:

| Check | Words | Hollow |
|---|---|---|
| Zone builds | PASS | PASS |
| Find exists | PASS `words-paper-boat` | PASS `hollow-paper-boat` |
| Find position (unchanged from 471 audit) | (5.600, 0.800, 28.900) | (30.000, -0.664, 22.000) |
| Model under the find | PASS `PaperBoat` | PASS `MoonPaperBoat` |
| Model `owner` is null | PASS | PASS |
| Spin in 30 physics frames at 60 fps | 0.2400 rad (0.48 rad/s) PASS | 0.2400 rad (0.48 rad/s) PASS |
| Not picked up at 1.86 m | PASS | PASS |
| Picked up at 0.90 m | PASS | PASS |
| Find leaves the live `secrets` map | PASS | PASS |
| Save key survives a disk reload | PASS | PASS |

The 1.85 m pickup rule (`island_runtime.gd:900`), the 0.48 rad/s spin
(`island_runtime.gd:899`) and the save ids are unchanged; the probe confirms the
same rule still holds on both boats.

## 4. Full suite

`powershell -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/478-cleanup` on the clean committed
tree at `329f4886c6795cccaaf7d2c87eeff9ff0905b77f` (log
`godot/build/qa/478-work/suite.out`, summary
`godot/build/qa/478-cleanup/suite-summary.txt`):

- suite run 2026-12-20 12:11:48 UTC
- `commit=329f4886c6795cccaaf7d2c87eeff9ff0905b77f`
- `tree=clean`
- `entries=91` (91 `ok` lines, 0 `FAIL` lines)
- `pass-lines=4455`
- `fail-lines=0`
- `exit=0`
- `verdict=SUITE PASSED`
- only expected crash: `guard_fixture (expected loud crash: exit=1 failures=2)`;
  `storage_paths` 34 PASS / 0 FAIL; `adventure`, `quest`, `quest_campaign` all
  0 failures.

Counts match the 91 / 4,455 / 0 baseline exactly, and no pre-existing red entry
appeared, so no test needed a direct rerun. This record was added in a
docs-only commit after the suite.

## What is not proven

- No export, no Windows player run, and no human, child, controller, gamepad or
  touch playtest.
- The 1.85 m and spin checks come from a synthetic headless probe that moves the
  explorer directly, not from a walked route.
- The 575 old `user://storage-paths-*` folders from earlier runs were left in
  place; only the new scratch folder is cleaned up.
