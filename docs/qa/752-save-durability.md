# Piece 752 - a hard kill inside the 1.5 s save delay keeps the roll stand seat flag

Branch `godot-development`, start HEAD = origin `af20d8f` (piece 751), tracked tree clean. No VERSION bump, no export, no build, no Desktop change, no gameplay change, no new input or UI, no test bar or tolerance edited, no prop or collider moved.

- Product commit `0adcf0f`: `godot/world/adventure/adventure_save.gd` (+81 / -2), `godot/world/roll_stand.gd` (+16 / -4). Two files, 99 insertions, 6 deletions.
- Before tree: `git archive af20d8f godot` at `/c/Users/error/freebuff/build/752-before`, headless import finished (`logs/before-import.log`, ends with `[ DONE ]`); the exit 0 and 115 s come from the run output, not from a committed log. Before and after logs come from the same probe (`docs/qa/752/scripts/{qa_752.gd,drv_752.gd,wri_752.gd}`), copied into `<tree>/godot/tools/qa/` for the run and removed after (`probe-752.sh`).
- Result: **hard kill at 12 ms, 750 ms and 1450 ms after the seat keeps the flag on the before tree it is lost at all three; on `0adcf0f` it is kept at all three and the next boot loads it and the Grove stand comes back seated, ring lit, gate open.** A kill while the save file is being written leaves the complete earlier save or the complete new one, never a broken slot, on both trees (before and after). `qa_roll_stand`: 116 checks, 0 failures on both trees, six runs.

## 1. What was found (measured, not taken from the brief)

- Where the save is triggered: the roll stand's `_seat()` (`godot/world/roll_stand.gd`) sets `save.story[flag] = true` and calls `save.write_delayed(1.5)` (`AdventureSave`, `godot/world/adventure/adventure_save.gd`). The only caller of `write_delayed` in the tree is this seat (`roll_stand.gd:686` before). The other save triggers (`write()`) are unchanged: purchases, legacy import, `_reload_fresh` in probes, and the close path (`_flush_pending_save()` in `meadow.gd` and `developer_console.gd::_quit_after_audio`, piece 693).
- The delay: 1.5 s, a `SceneTree.create_timer(1.5).timeout` await inside `write_delayed(delay = 1.5)`. A later request replaces a pending one (serial counter). `write_pending()` is true during the delay; the window close and the developer console quit flush it (693).
- How the file is written before: two slot files `<base>-0.json`, `<base>-1.json`, version 1 JSON, alternating by `revision % 2`. `write()` opens `<dest>.tmp`, stores the whole checkpoint, flushes, checks the error, closes, then `DirAccess.rename_absolute(temp, dest)` (atomic replace on the same volume) and only then advances `checkpoint`. A load reads both slots, keeps the highest valid `revision` (1..1000000, integer). A leftover `.tmp` is never read.
- What a hard kill did before (measured): `OS.kill` (TerminateProcess) sends no notification, so the `NOTIFICATION_WM_CLOSE_REQUEST` flush of 693 never runs. Inside the 1.5 s delay nothing is on disk: the slots hold revisions 1 and 2 written at boot, `roll=false`, no journal; the next boot loads `story=2`, `roll=false`, the stand is not homed and the ring stays dark. This is the 693 record's own stated gap ("an OS kill inside the 1.5 s delay still loses the one flag").
- Measured write costs on this machine (`logs/bench-752.log`, `bench-752b.log`, `bench-752c.log`, headless): full `write()` 1.86 ms mean (min 1.09, max 2.94; 793-byte save); the same raw without `flush()` 1.32 ms mean; `rename` alone 0.97 ms median (mean 1.08 ms); `open(READ_WRITE)` + append + `flush` + close 6.0 ms median (mean 6.63 ms); first append to a fresh file 0.087-0.254 ms; append to an already open file 0.02 ms. The 690d comment's "~5.5 ms" was from the seat frame of another machine; here it is ~1.9 ms but the seat still must not open, close or rename.

## 2. What changed (one cause, the route taken, and why)

Cause: the seat's flag existed only in memory for 1.5 s. Nothing on disk carried it until the delayed full write, and a hard kill removes the process before the timer fires.

Fix: the seat records its flag **immediately** in a small companion journal, `<base>-seat.jsonl` (one JSON line per seat: `{"story":"roll-grove","version":1}`), by appending one line to a file handle opened when the roll stand is built. The 1.5 s delayed full write and its triggers stay exactly as before (the file write still happens 1.5 s later, still no open/close/rename on the sit frame). On the next load the journal is merged into `story` (known ids only, same whitelist as a slot), and once a full `write()` lands on a slot the journal file is removed (the flags are in the slot from then on).

- Why not write the slot immediately: that would move the whole checkpoint write (open, 793 bytes, flush, close, rename) onto the sit frame and would break the 693 "early" close check (it asserts the flag is not yet in a slot 0.2 s after the seat). The journal keeps both the 1.5 s write timing and every existing probe.
- Why not change the stone/no... this piece has no collider; no gameplay value changed.
- Save format: the two slot files are unchanged (version 1, same keys, same shape, same load order). The journal is an added companion file with its own tiny `{"version":1,"story":id}` line format. An old save without the journal loads exactly as before (its `_merge_story_journal` finds no file and does nothing); a journal of only unknown ids, torn lines or garbage adds nothing. The journal line is appended with `flush()`, which pushes it to the OS: a process kill keeps it. A power cut inside the delay is not covered by the journal (no `fsync`), only by the full write with its own flush at 1.5 s.
- `_init` change (line 87): the early `if latest.is_empty(): return` is gone, so a first-ever save (no slot yet) still merges the journal; with an empty `latest` every field defaults exactly as before.

Scope of the code (`0adcf0f`):
- `godot/world/adventure/adventure_save.gd`: `_merge_story_journal(story_ids)` in `_init` (line 154); journal block lines 240-319 (`_journal_file`, `_journal_path`, `prepare_story_journal`, `write_story_now`, `_clear_story_journal`, `_merge_story_journal`); `_clear_story_journal()` in `write()` after a successful rename (line 349).
- `godot/world/roll_stand.gd`: `_ready` opens the journal handle when the stand is not yet homed (lines 227-230); `_seat` calls `save.write_story_now(flag)` when present (lines 685-694), then `write_delayed(1.5)` as before.
- Not touched: `godot/VERSION`, any zone content, the save slot format, the 1.5 s delay, the close path, `qa_roll_stand.gd`, any test, any bar.

## 3. Kill test (probe `qa_752.gd seat` child, driven by `drv_752.gd kill`; `logs/before-kill.log`, `after-kill.log`)

Method: a real game boot (headless) goes to the Grove and calls the roll stand's `seat` (the same `_seat()` that `tick()` calls at the ring). The child writes a sidecar with the seat time and keeps running; the driver kills the process (`OS.kill`) at the chosen time after the seat, reads the save files from disk, makes a fresh `AdventureSave` read, then boots the real game again in a new process (the "next boot"), goes to the Grove and reports the loaded flag and the stand's state. Times are the wall clock shared by both processes; `kill_after_seat_ms` is measured at the kill.

| Point | Tree | Killed after seat | Disk after kill: slots / journal | Fresh read | Next boot (game): flag, stand, exit |
|---|---|---|---|---|---|
| right after the sit | before `af20d8f` | 12 ms | slots rev 2, rev 1, `roll=false`; no journal | `roll=false` | flag **false**, homed false, lit false, exit 0 |
| mid delay (750 ms) | before | 750 ms | same | `roll=false` | flag **false**, homed false, lit false, exit 0 |
| just before the write (1450 ms) | before | 1452 ms | same | `roll=false` | flag **false**, homed false, lit false, exit 0 |
| after the write (1750 ms, control) | before | 1750 ms | slot 1 rev 3 `roll=true`; no journal | `roll=true` | flag true, homed true, lit true, exit 0 |
| right after the sit | after `0adcf0f` | 12 ms | slots rev 2, rev 1, `roll=false`; **journal 35 B, 1 line, `["roll-grove"]`** | `checkpoint=2 story=3 roll=true` | flag **true**, homed true, lit true, exit 0 |
| mid delay (750 ms) | after | 751 ms | same | `roll=true` | flag **true**, homed true, lit true, exit 0 |
| just before the write (1450 ms) | after | 1450 ms | same | `roll=true` | flag **true**, homed true, lit true, exit 0 |
| after the write (1750 ms, control) | after | 1752 ms | slot 1 rev 3 `roll=true`; journal removed | `roll=true` | flag true, homed true, lit true, exit 0 |

At the seat frame itself the journal already holds the line in the after tree: `journal_at_seat=true journal_at_seat_text=[{"story":"roll-grove","version":1}]` (the sidecar is written after `_seat()` returns). In the before tree `journal_at_seat=false` at all four points. On the next boot of every after point the flag comes from the journal (the slots still carry rev 2 without the flag at the kill; the new boot's own write merges it into a slot and removes the journal: `journal=false` at boot end, slots rev 3/rev 4 with `roll=true`).

The one window left: a kill inside the append itself (the ~0.1-0.25 ms of one 35-byte write in `_seat`) would leave the line unwritten; the flag was never durable at that instant. The kill test's "right after the sit" point is 12 ms after the seat (the seat frame plus the sidecar write).

## 4. Corrupt-save test: kill while the save is being written (`drv_752.gd corrupt`, `wri_752.gd`; `logs/before-corrupt.log`, `after-corrupt.log`)

Method: a writer child (`AdventureSave` only, no game) writes the save in a loop, each revision adding one known story id, and logs every completed write. The driver polls for a slot temp file (`<base>-N.json.tmp`) and kills the process the moment it exists, i.e. after `write()` opened the temp and before the rename. It then reads the disk, makes a fresh read, and boots the real game in a new process to show what it loads and that it does not crash. 8 kills per tree.

| Tree | Runs | Kill sent with temp present | State left on disk after the kill (slot 0 | slot 1; temp) | Fresh read of the disk | Game boot |
|---|---|---|---|---|---|
| before `af20d8f` | 8 | 8 / 8 | run 0: rev 6 | absent; tmp 875 B; run 1: absent | rev 1; tmp 796 B; run 2: rev 6 | rev 7; none; run 3: absent | rev 1; tmp 0 B; run 4: absent | rev 1; none; run 5: rev 2 | rev 1; tmp 812 B; run 6: absent | rev 1; tmp 796 B; run 7: rev 4 | absent; tmp 844 B | checkpoint 6, 1, 7, 1, 1, 2, 1, 4 with `story == checkpoint`, `roll=true`, no invalid slot | 8 / 8 exit 0, 3 checks 0 failures, 0 script errors |
| after `0adcf0f` | 8 | 8 / 8 | run 0: rev 2 | rev 1; none; run 1: rev 2 | absent; none; run 2: absent | rev 1; tmp 796 B; run 3: absent | rev 1; none; run 4: rev 2 | rev 1; tmp 812 B; run 5: absent | rev 1; tmp 796 B; run 6: absent | rev 1; tmp 796 B; run 7: absent | rev 1; tmp 796 B | checkpoint 2, 3, 1, 1, 2, 1, 1, 1 with `story == checkpoint`, `roll=true`, no invalid slot | 8 / 8 exit 0, 3 checks 0 failures, 0 script errors |

What the test shows: in 16 of 16 runs the temp file existed when the driver sent the kill (a kill inside a `write()` call, after the temp was opened and before the rename); after the kill a temp file was still on disk in 11 of 16 (before 6, after 5), including a 0-byte temp (before run 3) and an 812 B temp ahead of the last complete revision; in the other runs the kill landed after the rename (a complete new slot) or between two writes. The disk never held a partial slot: every slot file present parsed as version 1 JSON with `story == checkpoint` and `roll=true`, and the fresh read took the newest complete slot (the earlier save or the complete new one). A leftover `.tmp` is ignored by the loader and replaced by the next write; the next game boot loads a complete save and exits 0 with no script error. The slot temp-then-rename scheme and the two-slot alternation were not changed by this piece. What is not shown: a kill between the `store_string` bytes of the same file (the file is ~800 B, a few microseconds); the kills landed while the temp existed and in every case the slot stayed untouched until the rename.

## 5. Existing save and seat probes

Named probes run on the working tree (`0adcf0f`), headless:
- `godot/tests/storage_recovery_smoke.gd`: 0 failure(s), exit 0 (corrupt slot falls back, both slots corrupt start fresh, hostile revisions ignored, legacy import keeps progress, settings round trip).
- `godot/tests/old_save_smoke.gd`: 0 failure(s), exit 0 (version 1 old saves load).
- `godot/tests/bridge_lantern_save_smoke.gd`: 0 failure(s), exit 0.
- `godot/tests/storage_paths_smoke.gd`: 0 failure(s), exit 0.
- They also ran inside the full suite (section 8): `suite/storage_recovery.log`, `old_save.log`, `bridge_lantern.log`, `storage_paths.log`.

`qa_roll_stand` (windowed, the suite's own command line, `STARLIGHT_QA_GRABBER=0`, 1280x720, run alone on the GPU; `docs/qa/752/scripts/roll-cost-752.sh`; `logs/roll-stand-before-1..3.log`, `roll-stand-after-1..3.log`):

| Run | Exit | Checks | `frames_seat` (COST688) | `over_22_2` |
|---|---|---|---|---|
| before 1 | 0 | 116, 0 failures | before_mean 16.55, **lit_frame 16.84**, after_mean 16.67, p95 17.07, max 17.42 | 0 |
| before 2 | 0 | 116, 0 failures | 16.56, **16.92**, 16.68, p95 17.09, max 17.44 | 0 |
| before 3 | 0 | 116, 0 failures | 16.56, **16.91**, 16.70, p95 17.20, max 17.64 | 0 |
| after 1 | 0 | 116, 0 failures | 16.56, **18.07**, 16.67, p95 17.12, max 18.07 | 0 |
| after 2 | 0 | 116, 0 failures | 16.54, **17.29**, 16.68, p95 17.15, max 17.79 | 0 |
| after 3 | 0 | 116, 0 failures | 16.54, **18.50**, 16.69, p95 17.29, max 18.50 | 0 |
| after, suite entry (alone, `suite/roll_stand.log`, 163 s) | 0 | 116, 0 failures | 16.54, **17.41**, 16.67, p95 17.14, max 17.54 | 0 |
| after, stop-pass run alone on `0adcf0f` (`roll-stand-stop-1.log`, 153 s) | 0 | 116, 0 failures | 16.53, **17.63**, 16.68, p95 17.12, max 17.63 | 0 |

All eight runs pass: 116 checks, 0 failures, `p95 <= 22.2`, `over_22_2 = 0` (the bars of 690c are untouched). The 693 close-path checks inside each run pass as before: the "early" child still closes inside the 1.5 s delay with `pending=true`, the flag not yet in a slot, and the flag on disk after the close; "late", "idle" and "devquit" unchanged.

### Sit frame cost

- The seat call itself (`_seat()`, time from `Time.get_ticks_usec()` around it in the seat child, headless, 4 samples per tree): before 0.221 / 0.182 / 0.238 / 0.216 ms (mean 0.214); after 0.316 / 0.516 / 0.452 / 0.584 ms (mean 0.467). Delta **+0.25 ms mean**.
- The sit frame in the game (COST688 `lit_frame_ms`, windowed, table above): before 16.84 / 16.92 / 16.91 (mean 16.89); after 18.07 / 17.29 / 18.50 (mean 17.95, made with other checks on the machine), plus two after runs made alone: the suite entry 17.41 and the stop-pass run 17.63. Delta **+0.52 to +0.74 ms against the alone runs**, up to **+1.59 ms** against the loaded runs. p95 17.1-17.3, `over_22_2 = 0` in all eight runs.
- Honest reading: **the sit frame is not free and the delta is larger than the before-run spread (0.08 ms).** The added work is the one journal line append (`flush()` is one write syscall to the file in the user data folder; the bench measures 0.12-0.25 ms for the first line of a fresh file and 0.02 ms later, the in-game seat call +0.25 ms). The windowed `lit_frame` shows a larger delta than the headless call measurement. The three after windowed runs were made while other headless checks ran on the same machine (the bench and three save smoke boots); the two alone runs give 17.41 and 17.63 (+0.52 and +0.74 ms). The frame stays inside the bar (0 frames over 22.2 ms, max 18.50 ms), the window mean after the seat is unchanged (16.67-16.69 vs 16.67-16.70).
- Plain line: the brief asked for no frame-time cost on the sit, and that was not met. The independent audit (`docs/qa/752-audit.md`, sections 3 and 6) measured the headless seat call 0.187 -> 0.448 ms, and the windowed lit frame 16.30-17.20 -> 17.47-18.46 ms; the ranges do not overlap. The project lead accepts this cost because the frame stays inside the 22.2 ms bar with 0 frames over. The product is not changed to remove it.
- The other half of the requirement is met by construction: the full checkpoint write (the 1.9-5.5 ms open/store/close/rename) is still 1.5 s later on the timer; the sit frame does no open, close or rename.

Not done that could remove the remaining cost: the journal line is written on the sit frame by design (a thread or a pre-extended file was not tried; a 0.5-1.6 ms windowed delta stays, see section 9).

## 6. Focused smoke (`docs/qa/752/scripts/focused-752.sh`, `logs/focused-*.log`)

- `tests/slice_smoke.gd`: exit 0, **20 PASS, 0 FAIL**.
- `tools/qa/qa_445_look_cuts_3.gd`: exit 0, **28 checks, 0 failures**, `QA445 hollow materials instances=195 keys=173`.

## 7. Pins and draws (`probe_731.gd` mode world, windowed 1280x720 D3D12, merge on; `logs/before-world.log`, `after-world.log`; same capture window as 750: `image=1422x800 logical=1152x648`)

| | 11.130 numbers | before (af20d8f) | after (0adcf0f) |
|---|---|---|---|
| bodies | 199 | 199 | **199** |
| camera occluders | 122 | 122 | **122** |
| lights | 9 | 9 | **9** |
| shadow casters | 306 (277 / 6 / 6 / 17) | 306 (277 / 6 / 6 / 17) | **306 (277 / 6 / 6 / 17)** |
| moon solids | 6 | 6 | **6** |
| dress batches | 3 (bodies/lights/shadow 0/0/0) | 3 (0/0/0) | **3 (0/0/0)** |
| draws dress on: arrival / mid / observatory / wishing / path | 374 / 161 / 214 / 275 / 393 | 374 / 161 / 216 / 275 / 393 | **374 / 161 / 214 / 275.8 / 393** |
| draws dress off | 371 / 158 / 211 / 273 / 390 | 371 / 158 / 213 / 273 / 390 | **371 / 158 / 211 / 273 / 390** |
| tris dress on | 414701 / 465915 / 414701 / 465915 / 455923 | same | **414701 / 465915 / 414701 / 466491 / 455923** |

No node, mesh, material, light, shadow caster, body or shape is added: the change is code in two scripts and no resource. `observatory` reads 216 in this before run and 214 in this after run (and 214 in 750's after run, 216 in 750's before): a 2-draw run-to-run variation of the session's ambient life; `wishing` reads 275.0 before and 275.8 after (the 11.130 number is 275), and after is `tris=466491` (before 465915), nodes 363 (before 361), instances 4438 (before 4436), prims 296412 (before 295932). Reported as measured; the pins are identical.

## 8. Full suite (clean tracked tree at `0adcf0f`, `godot/tools/qa/run_suite.sh`)

`QA_LOG_DIR=docs/qa/752/suite GODOT=<toolchain godot> bash godot/tools/qa/run_suite.sh` - the same runner and the full list as 737 and 750, no `-Fast`, no threshold touched. Summary written 2027-01-02 10:19:58 UTC (`logs/suite-summary.txt`, written by the suite runner). The start time 2027-01-02 09:25:01 UTC and the wall time 3297 s (54 min 57 s) come only from the hand-written `logs/suite-start.txt` and cannot be re-proven from the repo (git does not keep file mtimes).

```
suite run 2027-01-02 10:19:58 UTC
commit=0adcf0fdb83be4f9989d10a4941429883375fa7b
tree=dirty
entries=128
pass-lines=5426
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- `entries=128`, `pass-lines=5426`, `fail-lines=0`, `exit=0`, `SUITE PASSED` (same 128 entries and the same 5426 pass lines as the 750 suite).
- `commit=0adcf0f` is the product fix; `tree=dirty` is the suite's own marker that untracked files exist (editor `*.uid` files and earlier untracked `docs/qa/66x..74x` folders that were in the tree before this piece): tracked dirty before and after: 0.
- The suite's own entries for this piece: `roll_stand.log` 116 checks 0 failures (lit_frame 17.41, included in section 5), `storage_recovery.log`, `old_save.log`, `bridge_lantern.log`, `storage_paths.log` all `0 failure(s)`.
- Evidence: `docs/qa/752/suite/*.log` (128 logs) and `docs/qa/752/suite/suite-summary.txt` (copy in `docs/qa/752/logs/`).

## 8b. Stopped at (end of the 752 pass)

Done and committed:
- Product fix in `0adcf0f` (two files: `godot/world/adventure/adventure_save.gd`, `godot/world/roll_stand.gd`). It is complete and correct as tested: seat journal written on the sit frame, merged on load, cleared by the next full write, slot format and 1.5 s timer unchanged.
- Kill test before/after (4 points each), corrupt-write test before/after (8 kills each), bench, focused smoke (slice 20 PASS 0 FAIL; `qa_445_look_cuts_3` 28 checks 0 failures), windowed `qa_roll_stand` before 3 runs and after 3 runs (116 checks, 0 failures each), pins/draws before/after (world probe), full suite (section 8: 128 entries, 5426 pass lines, 0 fail, exit 0).
- In the closing pass on `0adcf0f`: the four save smoke probes re-run (all exit 0, 0 failures, `logs/stop-*.log`) and one more alone windowed `qa_roll_stand` run (116 checks, 0 failures, `logs/roll-stand-stop-1.log`, lit_frame 17.63).
- Pushed: product `0adcf0f` and this docs commit to `origin/godot-development`; HEAD = origin, tracked tree clean.

Not done / open:
- The sit-frame cost: +0.52 to +0.74 ms on the two alone windowed after runs (before mean 16.89), +1.06 ms on three after runs made while other headless checks ran, +0.25 ms on the headless seat call. It is above the before-run spread (0.08 ms). The frame stays inside the bar (0 frames over 22.2 ms). This misses the brief's "the write must not cost frame time on the sit" as measured; it is reported, not fixed.
- Only two after windowed runs were made alone on the GPU (suite entry and stop-pass run); before has three. The first three after runs had background load.
- The after `roll_stand` runs in the suite and the stop pass were made with the docs untracked; the product files are identical to `0adcf0f`.

Not run:
- No power-cut test. No windowed or real Task Manager kill (all kills are headless `OS.kill` from a driver). No human play test. No kill inside the 0.1-0.25 ms journal append itself. No Windows export, no build, no VERSION bump, no Desktop change (not part of this piece).

Exact next step for the next pass:
- If the frame cost must meet the brief strictly: move the journal append off the sit frame (for example a worker thread that appends the 35-byte line, or a pre-extended journal file written blank at prepare), then re-run `roll-cost-752.sh` (before untouched, after alone on the GPU, 3 runs) and the kill and corrupt probes on the new tree, and compare `lit_frame_ms` against before 16.84 / 16.92 / 16.91. If the measured +0.5-0.7 ms is accepted, the piece is complete: update `MISSION_STATE.md` / `HANDOFF.md` if the next pass needs it, and move on.

## 9. What is not proven

- **The sit frame is not the same as before: +0.52 ms on one alone windowed after run (suite), +1.06 ms mean on three after runs made while other headless checks ran, +0.25 ms on the headless seat call.** The frame stays inside the bar (0 frames over 22.2 ms).
- **Only two after windowed runs were made alone on the GPU** (the suite entry 17.41 and the stop-pass run 17.63); before has three alone runs.
- **A kill inside the journal append itself** (~0.1-0.25 ms on the sit frame) still loses the flag: the line was being written. The kill test's earliest point is 12 ms after the seat.
- **A power cut inside the delay** is not covered by the journal (it flushes to the OS, not to the disk; Godot's `FileAccess.flush()` is `fflush`). The full write at 1.5 s flushes too and is the same as before; power-loss durability of the slot write is unchanged by this piece.
- **The corrupt-write kills landed while the slot temp file existed** (16 of 16), including a 0-byte temp; a kill in the middle of the ~800-byte `store_string` (a few microseconds) was not hit, and the rename itself was not interrupted by a timer. The scheme (temp, close, rename, two slots) is the before scheme, unchanged.
- **Kill tests are headless** (`OS.kill` = TerminateProcess from a driver process); no Task Manager, no real crash, no windowed kill.
- **A third-party interaction** such as antivirus opening the journal is not tested.
- **The journal file appears in the save folder** only when a not-yet-seated roll stand is built (it is created empty then, gets lines when seated, and is removed by the next full write); a save folder that never visits a roll stand never has one. `qa_base._cleanup_saves()` does not remove it, so probe folders can hold an empty `-seat.jsonl`; no game code or test reads it as a slot.
- **No human play test**; the seat in the probes is the stand's own `_seat()` call and the real walk-in seat of `qa_roll_stand` (8 windowed runs).

## 10. Logs (all under `docs/qa/752/logs/`)

`bench-752.log`, `bench-752b.log`, `bench-752c.log`, `before-import.log`, `before-kill.log`, `after-kill.log`, `before-corrupt.log`, `after-corrupt.log`, `roll-stand-before-1..3.log` + `roll-stand-before-summary.txt`, `roll-stand-after-1..3.log` + `roll-stand-after-summary.txt`, `focused-slice.log`, `focused-look_cuts_3.log`, `focused-summary.txt`, `before-world.log`, `after-world.log`, and the suite logs that are committed: `suite-start.txt` (hand-written), `suite-summary.txt` (written by the suite runner) and `docs/qa/752/suite/*.log` (`suite-exit.txt` and `suite-console.log` are not in the repo). Scripts: `docs/qa/752/scripts/{qa_752.gd,drv_752.gd,wri_752.gd,probe-752.sh,roll-cost-752.sh,focused-752.sh,bench_752.gd}`.
