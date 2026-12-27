# Piece 624d — `godot-alpha.11.110` NOT SHIPPED: the gate is red (`bridge_cross`)

27 December 2026 UTC. Branch `godot-development`, start HEAD
`497fe4ee5c8481e15e8bbae0c908733237532d36` (tree clean, HEAD == origin).
`godot/VERSION` in the main repo stayed `godot-alpha.11.75` before and after
(the stamp existed only in the export clone). No game file was changed in this
piece; this was a build turn only. Evidence: `docs/qa/624d/`.

**STATUS: NOT BUILT, NOT DELIVERED — the gate on the stamped tree is red.**
Rule of the routine (624c): if the gate or the seal is not green, stop and
record what failed instead of shipping. The 124-entry gate exited **1**
(`SUITE FAILED: 1 script(s)`): **`bridge_cross` fails, 8 checks / 1 failure** —
`ERROR: FAIL: The camera does not jump over the crown (0.73 m)` (bar
`cam_jump < 0.12`). No export, no PACK check, no boots, no stills, no sealed
probes, no seal, no ally zip. The Desktop is unchanged:
`StarlightHollow-11.109-2026-12-26` and ally zips 11.94–11.109; 11.109 was
**not** moved to `build/old-builds/`.

## 1. Clone, stamp and pre-import

- Fresh local clone `C:\Users\error\freebuff\build\starlight-build-11.110`,
  `git -c core.autocrlf=false -c core.eol=lf clone --shared -b
  godot-development`, HEAD **`497fe4ee5c8481e15e8bbae0c908733237532d36`**,
  `godot/VERSION` = `godot-alpha.11.75`, status empty
  (`docs/qa/624d/logs/clone.log`, `clone-head.txt`, `clone-state-before.txt`).
- Local stamp commit (not pushed): **`1513b501baf5ebe13a5c388d47620657910d15ac`**
  (`logs/stamp-sha.txt`) = `497fe4e` + `godot/VERSION` = `godot-alpha.11.110`
  and `godot/project.godot` `config/version="godot-alpha.11.110"`. Two files,
  two lines (`logs/stamp-stat.txt`, `logs/stamp.diff`: 2 files changed,
  2 insertions(+), 2 deletions(-)).
- Pre-import `--headless --path godot --import` in the clone, exit 0
  (`logs/preimport.log`); first attempt was cut at 83 % by the command
  timeout, re-run to completion (exit 0, 12:29:26–12:30:04 UTC); then
  `git reset --hard HEAD`.
- Four untracked import artifacts were generated and removed, and added to the
  clone's `.git/info/exclude`: `qa_617_stills.gd.uid`,
  `qa_623_stills.gd.uid`, `qa_623d_pickups.gd.uid`,
  `qa_629_movement.gd.uid` (`logs/clone-untracked.txt`).
  `git status --porcelain` in the clone: empty before the gate
  (`logs/gate-status-before.txt`, 0 B).

## 2. Gate suite (stamped tree `1513b50`) — RED

One run, `qa.ps1 -Godot <main toolchain 4.7.2 console> -Out
build/qa/624d-gate` in the clone, 12:30:17–13:15:20 UTC (45 min 3 s;
`logs/gate-start-utc.txt`, `logs/gate-end-utc.txt`, `logs/gate-console.log`).
All 124 per-test logs + summary kept in `docs/qa/624d/gate/` (125 files):

```
suite run 2026-12-27 13:15:20 UTC
commit=1513b501baf5ebe13a5c388d47620657910d15ac
tree=dirty
entries=124
pass-lines=5073
fail-lines=0
exit=1
verdict=SUITE FAILED: 1 script(s)
```

| run | commit | entries | pass lines | fail lines | exit | verdict |
|---|---|---|---|---|---|---|
| Gate in clone | `1513b501` | 124 | 5,073 | 0 (see note) | **1** | **SUITE FAILED: 1 script(s)** |
| `qa_bridge_cross` rerun 1 (headless, same tree) | `1513b501` | 8 checks | 7 PASS | 1 | **1** | `cam_jump=0.73` |
| `qa_bridge_cross` rerun 2 | `1513b501` | 8 checks | 7 PASS | 1 | **1** | `cam_jump=0.73` |
| `qa_bridge_cross` rerun 3 | `1513b501` | 8 checks | 7 PASS | 1 | **1** | `cam_jump=0.73` |

Console summary: 123 entries `ok`, 1 entry `FAIL bridge_cross (exit=1
failures=1 error-lines=0)`, `gate-exit=1`. Counts recounted from the 124 kept
logs: 124 `*.log` files, **5,073 `^PASS` lines, 0 `^FAIL` lines** — the
failing check is printed by `qa_base._check` as `ERROR: FAIL: …` (through
`push_error`), not as a line starting with `FAIL`, so `fail-lines=0`; the
runner still failed the entry on its exit code 1 and its `1 failure(s)`
summary line.

ERROR lines: 16 logs with `^ERROR` lines, 11 exit-time `resources still in
use at exit` leak logs, 16 logs with the `ObjectDB instances were leaked at
exit` WARNING; `SCRIPT ERROR` only in `guard_fixture` (deliberate).
(11.109 gate: 16 / 12 / 19.)

**The five expected red probes are not in the gate list** and were not run:
they are sealed-EXE probes, and no 11.110 EXE was built. Not run: every
sealed probe, including `qa_372_market_check` (windowed) and the stills.

### What the gate did pass

- `version_stamp`: 9 PASS / 0 failures (`godot-alpha.11.110`).
- `first_sixty`: `FIRST_SIXTY: seconds=59.86 frames=3591 reached=40/40
  interactions=33 per_minute=33.1 max_gap=4.3`, 0 failures.
- `third_person`: 53 checks / 0 failures.
- `quest_campaign`: 0 failures.
- `exit_audio`: 3 checks / 0 failures.
- 123 of 124 entries `ok`.

### `tree=dirty` in the summary — harness cause, not a code edit

The clone's local git config inherited `core.autocrlf=true`. The runner's
own `--import` step rewrote **1,024 tracked `*.import` files** to LF, and
`git status --porcelain` then listed them as ` M`
(`logs/gate-status-after.txt`, 66,077 B; `git diff` on them is empty because
the change is a line-ending mismatch). No tracked file's content changed.
After the gate the clone was set to `core.autocrlf=false`, `core.eol=lf` and
`git reset --hard HEAD`: `git status --porcelain` is empty
(`logs/gate-status-after-fix.txt`, 0 B), and the three `bridge_cross` reruns
were then made on that clean tree with the same result (0.73 m every time).
`git status --porcelain -- godot/` in the main repo was not touched.

## 3. The failure: `bridge_cross`

Gate log: `docs/qa/624d/gate/bridge_cross.log`.

```
CROSS along_start=7.0 along_end=-6.1 frames_on=76 y_min=-1.62 y_max=-1.26 lateral=0.02 step=0.10 cam_jump=0.73 fell=false
PASS: The walk starts before the near end (7.0 m)
PASS: The child reaches the far side by walking (-6.1 m)
PASS: The child never falls through the deck (y_min -1.62)
PASS: The deck carries the child for most of the crossing (76 frames)
PASS: He never walks past the parapet rail (0.02 m)
PASS: The deck step stays small (0.10 m)
ERROR: FAIL: The camera does not jump over the crown (0.73 m)
QA qa_bridge_cross: 8 check(s), 1 failure(s), 14 s
```

- **Check:** `qa_bridge_cross.gd:113` — `_check(cam_jump < 0.12, "The camera
  does not jump over the crown (%.2f m)")`. `cam_jump` is the largest
  frame-to-frame change of the chase camera's world y during the scripted
  walk across the pond bridge at the Meadow hub.
- **11.109 was green here:** `docs/qa/624c/gate/bridge_cross.log` reads
  `cam_jump=0.04`, 8 checks / 0 failures. Same probe, same bar.
- **Where the jump is** (scratch copy of the probe with one extra print per
  physics tick, `docs/qa/624d/rerun/bc_diag.log`):
  - tick 118 of the crossing walk, child at (-16.75792, -1.603796, 2.836659),
    along -5.99 m (at the far bank, beside the far gate): camera y 1.661 →
    0.934 (**-0.726 m in one tick**), camera arm 3.21 m;
  - tick 119, child at (-16.82629, -1.624221, 2.75123): 0.934 → 0.486
    (-0.449 m), arm 2.33 m;
  - also smaller drops while walking in at the near-bank threshold posts
    (ticks 22–24: -0.273, -0.160, -0.089 m; arm 3.95 → 3.58 → 3.31 m), which
    stay under the 0.12 m bar on their own only after the first tick.
- **Reproduced:** 3 of 3 standalone reruns on the clean stamped tree, same
  numbers (`docs/qa/624d/rerun/bc1.log`, `bc2.log`, `bc3.log`). Not a load
  or timing flake in these runs.
- **Where it came from (not fixed, not proven to the line):** since 11.109
  (`a43c515..497fe4e`) the 627 camera work changed the chase-camera arm rule
  and the bridge gate occluders: `4ea962a` (chase camera clears the bridge
  gate, the market spire and the Cove arch — every mesh of
  `PondBridgeRead/` and `BridgeArchLantern/` got a layer-128 camera occluder),
  `76bec42` (play colliders for the market spire, the arch leg bases and the
  four bridge posts), `598abca` (`Explorer.chase_camera_safe_fraction`). In
  the 11.109 tree the far gate was not fully in the camera-occluder pool and
  the probe read 0.04 m. The 0.73 m drop has the shape of the arm shortening
  at once on the new occluder while the boom's 1.8 m rise scales with the arm
  length ("pull in at once, ease back out"). **No cause was confirmed and no
  game file was changed in this piece** (build turn only). It needs a fix
  piece on the editor tree, or an explicit user decision to ship with this
  regression.

## 4. What went in since 11.109 — what a player would notice

1. The chase camera no longer shows the inside of the market lantern spire,
   the bridge gate posts or the Cove arch. It also clears the Falls ledge
   pull-up, where the camera used to sit inside the rock for half a second.
2. The child can no longer walk into the market spire, the arch leg bases or
   the four bridge posts. Their stone bases are solid now, and every lane,
   bridge and arch path still passes.
3. The camera no longer sits inside a lesson station's own sign in any zone
   (it was 5 cm inside the Cove sign).
4. The camera stays behind the child when a thin post passes the head,
   instead of snapping to the head for 1.6 seconds.
5. Walking starts in 83 ms instead of 117, a short jump tap no longer floats
   higher than a full hold, and the stop is 67 ms over 0.16 m instead of
   117 ms over 0.32 m.
6. The hit and miss sounds are softer, as asked.

These six items were **not** put in a build. The gate met item 1 and item 2
at the pond bridge: `bridge_cross` is red there (section 3).

### Commits and files in the range (`a43c515..497fe4e`)

`a43c515` is the 11.109 docs commit on `godot-development`; `497fe4e` is the
start HEAD of this piece.

- Commits (newest first): `497fe4e` 541 station occluders, `6225a95` 541 pool
  in both modes, `598abca` chase-camera head-overlap rewrite, `1502d0b` merge
  627-camera-clear, `fe9412b` 630 cleaner stop, `38a9753` 627c qa_327 wait,
  `1217936` 627c qa_372 spire re-pin, `76bec42` 627b play colliders,
  `e1ae699` 629 tighter run and jump, `4ea962a` 627 chase camera clear,
  `af24687` 628 softer sounds, `1f0698c` merge 626-gl-fallback, `a4b2ab3` 625
  look pass, `760ec28` 626 GL fallback boot cap.
- `102 files changed, 9633 insertions(+), 157 deletions(-)` across the range
  (code, tools, docs and evidence). Non-docs files: `godot/player/explorer.gd`,
  `godot/world/meadow_world.gd`, `godot/world/adventure/island_runtime.gd`,
  `godot/world/adventure/lesson_station.gd`,
  `godot/world/adventure/adventure_sound.gd`,
  `godot/world/route_lure.gd`, `godot/world/qa_draw_groups.gd`,
  `godot/world/qa_294_start.gd`, `godot/assets/models/market-lantern-spire.glb`,
  `godot/assets/models/words-puzzles.glb`,
  `godot/tools/audio/render_628_clips.mjs`,
  `src/world/puzzleArt.js`, `tools/blender/build_market_lantern.py`,
  `MISSION_STATE.md`, and the QA probes `qa_327_reach.gd`,
  `qa_372_market_check.gd`, `qa_492_hit_miss_guard.gd`, `qa_541_cam_occluders.gd`,
  `qa_feel.gd` plus new probes `qa_625_stills.gd`, `qa_627_camera_clear.gd`,
  `qa_627_stills.gd`, `qa_627b_gaps.gd`, `qa_629_movement.gd` (each with its
  `.uid`).
- `godot/tools/qa/run_suite.sh` unchanged: 124 entries.
  `godot/tools/qa/windows/pack_allowlist.txt` unchanged: 2,250 rows.
  Two GLB files changed (`market-lantern-spire.glb` in 625,
  `words-puzzles.glb`); triangle counts were not measured in this piece.

## 5. Files, bytes, hashes, stills

| item | value |
|---|---|
| Export / PACK | not run (gate red) |
| EXE size and SHA-256 | none (no EXE built) |
| Seal file count / bytes | none (no seal made) |
| Ally zip size and SHA-256 | none (no zip made) |
| Stills | none |
| Desktop | unchanged: `StarlightHollow-11.109-2026-12-26` + ally zips 11.94–11.109 |

Clone-only stamp commit: `1513b501baf5ebe13a5c388d47620657910d15ac`
(not pushed; clone deleted after this record). Main repo `godot/VERSION`
remains `godot-alpha.11.75`.

## 6. Known reds

The five expected reds (`qa_first_fifteen` 21/7, `qa_opening_loop` 7/2,
`qa_331_perf` 7/1, `qa_331_stills` 24/1, `qa_356_cove_check` 90/1) are
sealed-EXE probes. **They were not run** in this piece because the gate
stopped the build before export. `qa_372_market_check` was not run either.
No count is claimed for any of them here.

Gate red, new on this tree: **`bridge_cross` 8 checks / 1 failure**
(`cam_jump=0.73 m`, bar 0.12 m; 11.109 gate: 8 / 0, `cam_jump=0.04`).

## 7. Not proven

- No 11.110 build exists, so nothing about a shipped 11.110 is proven.
- The cause of the `bridge_cross` camera drop was not confirmed to a line of
  code and was not fixed.
- No hand play, no ROG Ally run, no real gamepad or touch screen used by a
  person, no sound checked by ear.
- No full 124-entry gate pass on this tree; no export, boots, sealed probes,
  stills or seal on this tree.
- Triangle counts of the two changed GLB files were not measured here.
- The `qa_541` follow-up commit `497fe4e` is in this tree but its own green
  probes were not re-run in this piece; only the gate ran.

## 8. State

- Main repo, `godot-development`: start `497fe4e` (no game code changed),
  then this record, `docs/qa/624d/` (`gate/` 124 logs + summary, `logs/`,
  `rerun/` 4 logs) and the `MISSION_STATE.md` / `HANDOFF.md` checkpoint
  lines, committed and pushed (docs only). HEAD = origin after the push; tree
  clean.
- Clone `C:\Users\error\freebuff\build\starlight-build-11.110` and scratch
  `C:\Users\error\freebuff\build\qa\624d` deleted after this record; no
  StarlightHollow or Godot process left running.
- `godot/VERSION` in the main repo remains `godot-alpha.11.75`.
- Desktop: `StarlightHollow-11.110-2026-12-27` is **not** present; the
  Desktop still holds `StarlightHollow-11.109-2026-12-26` and ally zips
  11.94–11.109; `build/old-builds/` holds 11.103–11.108 folders.

## 9. Next step

1. Fix the bridge-crossing chase camera on the editor tree (the arm shortens
   and the camera drops 0.73 m in one tick at the far gate of the pond bridge,
   child at (-16.76, -1.60, 2.84)), and re-run `qa_bridge_cross` (8/0) plus
   the camera probes (`qa_627_camera_clear`, `qa_541_cam_occluders`,
   `qa_feel`, `qa_372_market_check` windowed).
2. Then rebuild 11.110 from the new HEAD with this same routine.
